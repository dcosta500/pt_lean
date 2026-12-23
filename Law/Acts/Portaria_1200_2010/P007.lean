import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1200/2010 — official industrial-property agents: recognition of EU professionals and
# the aptitude test (Regulamento, anexo I), batch 007

## Articles formalized
* [decreto] art. 7 (procedure after a request under secção I: 15-day acknowledgement, 30 days to supply missing
  documents, 30-day decision period, tacit approval, contact with the EU origin authorities, aptitude test after
  approval).
* [decreto] art. 9 (request for recognition for establishment: documents, 2-of-10-years route for professionals
  from a Member State that does not regulate the activity, 500 € fee on pain of rejection).
* [decreto] art. 10 (same procedure as art. 7 for the recognition request; contact with the authorities of the
  State of establishment on doubts).
* [decreto] art. 11 (free provision of services: prior declaration on the first trip, temporary/occasional character
  as a judgment input, 2-of-10-years route).
* [decreto] art. 12 (documents accompanying the declaration, substitution of the establishment certificate by proof
  of experience, one-year validity, renewal without documents if nothing changed).
* [anexo] art. 2 (written + oral test, final mark = arithmetic mean, annual test unless fewer than 10 requests,
  requests approved by 31 October sit in December).
* [anexo] art. 3 (three-member jury, quorum = all members, two-year term of the designated agent).
* [anexo] art. 5 (at least six months' notice of the test, application period of at least 30 days).
* [anexo] art. 9 (admission to the oral test with at least 10 out of 20 in the written test).
* [anexo] art. 13 (investiture within the three months following approval).

## Modelling choices and readings
* Marks are in hundredths of a valor (0–2000); the final mark (mean of two marks) is kept exact in thousandths
  (`5 * (written + oral)`), since the text does not round.
* "Prazo de N dias" is counted as calendar days with `Date.addDays`; months with `addMonths` (day clamped to the
  end of the target month); years with `addYears` (a 29 February start is not normalised).
* Arts. 7 / 10 n.º 2 and n.º 3: n.º 2 says the requester is told of "o prazo de 30 dias previsto para que seja
  proferida decisão" and that silence within "o referido prazo" means tacit approval; n.º 3 starts that period
  when all documents are delivered. Main reading: tacit approval runs from complete documents (n.º 3). The
  alternative "from receipt" reading is encoded and `tacit_readings_differ` shows the cases where they part;
  `receipt_reading_preempts_missing_docs` shows why n.º 3 must govern (under the receipt reading tacit approval
  could arrive before the 30-day window to supply missing documents, opened up to 15 days after receipt, closes).
  This is resolved by n.º 3 and is a note, not a finding.
* Art. 9 n.º 5: "pagamento da quantia de (euro) 500" read as at least 500 €.
* The "2 anos no decurso dos 10 anos anteriores" experience is an input in months (≥ 24). Art. 9 n.º 3 requires
  full-time exercise ("a tempo inteiro"); arts. 11 n.º 3 / 12 n.º 2 do not say so. Kept as written: the
  services route takes months of exercise without a full-time qualifier (note; the difference may well be a
  drafting variance).
* Art. 11 n.º 2 (temporary and occasional, "avaliado caso a caso") is a Bool input.
* Anexo art. 2 n.º 3 vs n.º 4: n.º 4 says those approved by 31 October "realizam a prova de aptidão durante o
  mês de dezembro", while n.º 3 cancels the yearly test with fewer than 10 requests. Read n.º 4 as subject to the
  "salvo" of n.º 3 (`n4_assigns_but_n3_cancels` shows the case). The regulation does not say when such
  candidates sit instead, nor when those approved after 31 October sit (note).
* Anexo art. 5 n.º 1 with art. 2 n.º 4: a December test needs a notice published by June, i.e. before the
  31 October cut-off for approval of requests (`december_notice_before_cutoff`). Coherent (the date is fixed
  first, candidates join until 31 October), but it means the n.º 3 count is unknown when the test is announced.
* Anexo art. 5 n.º 1: the notice is published on the INPI portal and in the DR; both publications must meet the
  six-month notice.
* Anexo art. 9: there is no pass mark for the final classification in the regulation (arts. 1–13 read):
  `admission_cliff` shows a candidate with 9,99 in the written test is excluded even if the mean with any oral
  mark would exceed that of an admitted candidate.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Left out
* "Preferencialmente" electronic submission and the forms of anexo II (non-binding), the translation that INPI
  "pode exigir" (discretionary), the jury's competences (anexo art. 3 n.ºs 4–5, organisational).
-/

namespace Law.Acts.Portaria_1200_2010.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y' := t.y + total / 12
  let m' := total % 12 + 1
  ⟨y', m', min t.d (Date.daysInMonth y' m')⟩

/-- Add `k` calendar years (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## [decreto] arts. 7 and 10 — procedure after the request -/

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 1 (vigor 1900-01-01). INPI acknowledges receipt within 15 days. -/
def ackDeadline (submitted : Date) : Date := submitted.addDays 15

/-- Source: Portaria 1200/2010 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Same 15-day acknowledgement for the recognition request. -/
def ackDeadlineRecognition (submitted : Date) : Date := ackDeadline submitted

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Missing documents are due 30 days after INPI's request. -/
def missingDocsDeadline (inpiRequest : Date) : Date := inpiRequest.addDays 30

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Decision due 30 days after all documents are delivered. -/
def decisionDeadline (docsComplete : Date) : Date := docsComplete.addDays 30

/-- Facts of one request (arts. 7 / 10). -/
structure Proc where
  received : Date
  docsComplete : Date
  /-- Date of the express decision, if any. -/
  decision : Option Date
  deriving Repr

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Tacit approval ("presume deferido")
when no decision is taken within the 30-day period, counted (n.º 3) from complete documents. -/
def tacitlyApproved (p : Proc) (today : Date) : Bool :=
  let dl := decisionDeadline p.docsComplete
  decide (dl < today) &&
    (match p.decision with
     | none => true
     | some d => decide (dl < d))

/-- Source: Portaria 1200/2010 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Same tacit approval for the recognition request (deadline n.º 3). -/
def tacitlyApprovedRecognition (p : Proc) (today : Date) : Bool := tacitlyApproved p today

/-- Alternative reading of n.º 2: the 30 days run from receipt of the request. -/
def tacitlyApprovedFromReceipt (p : Proc) (today : Date) : Bool :=
  let dl := p.received.addDays 30
  decide (dl < today) &&
    (match p.decision with
     | none => true
     | some d => decide (dl < d))

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 4 (vigor 1900-01-01). INPI must contact the origin
authorities when the requester comes from another EU Member State and doubts remain. -/
def mustContactOrigin (fromOtherEUState doubts : Bool) : Bool := fromOtherEUState && doubts

/-- Source: Portaria 1200/2010 [decreto] art. 10 n.º 4 (vigor 1900-01-01). On any doubt INPI must contact the
authorities of the State where the professional is established. -/
def mustContactEstablishment (doubts : Bool) : Bool := doubts

/-- Source: Portaria 1200/2010 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Aptitude-test procedures start once
the request is approved (expressly or tacitly). Also art. 10 n.º 5. -/
def aptitudeTestStarts (expresslyApproved tacit : Bool) : Bool := expresslyApproved || tacit

/-- Source: Portaria 1200/2010 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Same consequence after approval of the recognition request. -/
def aptitudeTestStartsRecognition (expresslyApproved tacit : Bool) : Bool :=
  aptitudeTestStarts expresslyApproved tacit

/-- The two readings of the tacit-approval period differ whenever documents are completed after receipt:
e.g. received 1 Jan, documents complete 20 Jan, no decision, checked on 5 Feb. -/
theorem tacit_readings_differ :
    let p : Proc := ⟨⟨2025, 1, 1⟩, ⟨2025, 1, 20⟩, none⟩
    tacitlyApprovedFromReceipt p ⟨2025, 2, 5⟩ = true ∧ tacitlyApproved p ⟨2025, 2, 5⟩ = false := by
  decide

/-- Under the receipt reading, tacit approval (day 31) can precede the end of the window for supplying
missing documents (INPI asks on day 15, documents due on day 45). -/
theorem receipt_reading_preempts_missing_docs :
    let r : Date := ⟨2025, 1, 1⟩
    r.addDays 30 < missingDocsDeadline (ackDeadline r) := by
  decide


/-! ## [decreto] art. 9 — request for recognition (establishment) -/

/-- Source: Portaria 1200/2010 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Fee for the recognition request: 500 €. -/
def recognitionFee : Cents := 50000

/-- Two years (in months) within the previous ten (arts. 9 n.º 3, 11 n.º 3, 12 n.º 2). -/
def minExperienceMonths : Nat := 24

structure RecognitionRequest where
  nationalityProof : Bool
  trainingTitles : Bool
  noCriminalRecordProof : Bool
  /-- The home Member State does not regulate the activity (n.º 3 route). -/
  homeUnregulated : Bool
  /-- Months of full-time exercise as agent within the previous 10 years. -/
  fullTimeMonthsLast10y : Nat
  /-- Some means of proof of that exercise is attached. -/
  experienceProof : Bool
  feePaid : Cents
  deriving Repr

/-- Source: Portaria 1200/2010 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Documents a)–c); under n.º 3 (home
State does not regulate) also proof of at least 2 years of full-time exercise in the previous 10. -/
def recognitionDocsComplete (r : RecognitionRequest) : Bool :=
  r.nationalityProof && r.trainingTitles && r.noCriminalRecordProof &&
    (!r.homeUnregulated || (r.experienceProof && decide (minExperienceMonths ≤ r.fullTimeMonthsLast10y)))

/-- Source: Portaria 1200/2010 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Non-payment of the 500 € leads to rejection. -/
def rejectedForFee (r : RecognitionRequest) : Bool := decide (r.feePaid < recognitionFee)

/-- Source: Portaria 1200/2010 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The unregulated-State route needs
full-time exercise: 23 months is not enough even with full documents and fee. -/
theorem unregulated_needs_24_months :
    recognitionDocsComplete ⟨true, true, true, true, 23, true, 50000⟩ = false ∧
    recognitionDocsComplete ⟨true, true, true, true, 24, true, 50000⟩ = true := by decide

/-! ## [decreto] arts. 11 and 12 — free provision of services -/

/-- Source: Portaria 1200/2010 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A professional established in another
Member State providing temporary and occasional services (n.º 2: judged case by case, input) must make a prior
written declaration on the first trip to Portugal. -/
def priorDeclarationRequired (establishedInOtherMS temporaryOccasional firstTrip : Bool) : Bool :=
  establishedInOtherMS && temporaryOccasional && firstTrip

/-- Source: Portaria 1200/2010 [decreto] art. 11 n.º 3 (vigor 1900-01-01). If the State of establishment does not
regulate the activity, services may be provided only after at least 2 years of exercise in the last 10. -/
def mayProvideServices (homeRegulates : Bool) (monthsLast10y : Nat) : Bool :=
  homeRegulates || decide (minExperienceMonths ≤ monthsLast10y)

theorem mayProvide_mono (h : Bool) {a b : Nat} (hab : a ≤ b) :
    mayProvideServices h a = true → mayProvideServices h b = true := by
  unfold mayProvideServices minExperienceMonths
  cases h
  · simp only [Bool.false_or, decide_eq_true_eq]; omega
  · simp

structure Declaration where
  nationalityProof : Bool
  trainingTitles : Bool
  establishmentCertificate : Bool
  homeUnregulated : Bool
  experienceProof : Bool
  monthsLast10y : Nat
  deriving Repr

/-- Source: Portaria 1200/2010 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Documents a)–c); under n.º 2 (art. 11
n.º 3 case) the establishment certificate c) is replaced by proof of 2 years' exercise in the previous 10. -/
def declarationDocsComplete (d : Declaration) : Bool :=
  d.nationalityProof && d.trainingTitles &&
    (if d.homeUnregulated then d.experienceProof && decide (minExperienceMonths ≤ d.monthsLast10y)
     else d.establishmentCertificate)

/-- Source: Portaria 1200/2010 [decreto] art. 12 n.º 5 (vigor 1900-01-01). The declaration is valid for one year. -/
def declarationValid (filed today : Date) : Bool :=
  decide (filed ≤ today) && decide (today < addYears filed 1)

/-- Source: Portaria 1200/2010 [decreto] art. 12 n.º 5 (vigor 1900-01-01). On renewal the documents are
dispensed unless the attested situations changed. -/
def renewalNeedsDocuments (situationChanged : Bool) : Bool := situationChanged

/-- Source: Portaria 1200/2010 [decreto] art. 12 n.º 6 (vigor 1900-01-01). On doubts about any document INPI
must contact the authorities of the State of establishment. -/
def mustContactOnDocDoubts (doubts : Bool) : Bool := doubts

/-! ## [anexo] art. 2 — the aptitude test -/

/-- Source: Portaria 1200/2010 [anexo] art. 2 n.º 2 (vigor 2013-07-26). Final mark = arithmetic mean of the
written and oral marks (each in hundredths of a valor, 0–2000), exact, in thousandths of a valor. -/
def finalMarkThousandths (written oral : Nat) : Nat := 5 * (written + oral)

/-- Source: Portaria 1200/2010 [anexo] art. 2 n.º 3 (vigor 2013-07-26). The test is held yearly unless fewer
than 10 requests to sit it were filed. -/
def testHeld (requests : Nat) : Bool := decide (10 ≤ requests)

/-- Source: Portaria 1200/2010 [anexo] art. 2 n.º 4 (vigor 2013-07-26). Requests approved by 31 October sit the
test in December (of that year); otherwise the text assigns no month (`none`). -/
def decemberSittingYear (approved : Date) : Option Nat :=
  if approved ≤ (⟨approved.y, 10, 31⟩ : Date) then some approved.y else none

/-- Main reading: n.º 4 applies only when the yearly test is held (n.º 3). -/
def sitsInDecember (approved : Date) (requests : Nat) : Option Nat :=
  if testHeld requests then decemberSittingYear approved else none

/-- n.º 4 read alone assigns a December sitting that n.º 3 cancels when there are 9 requests. -/
theorem n4_assigns_but_n3_cancels :
    decemberSittingYear ⟨2025, 9, 15⟩ = some 2025 ∧ sitsInDecember ⟨2025, 9, 15⟩ 9 = none := by decide

/-- The mean is bounded by the two marks. -/
theorem final_between (w o : Nat) (h : w ≤ o) :
    10 * w ≤ finalMarkThousandths w o ∧ finalMarkThousandths w o ≤ 10 * o := by
  unfold finalMarkThousandths; omega

/-! ## [anexo] art. 3 — jury -/

/-- Source: Portaria 1200/2010 [anexo] art. 3 n.º 3 (vigor 2013-07-26). The jury (president of INPI's board,
the director of Marks and Patents, one designated agent — n.º 1) may act only with all members present. -/
def juryQuorum (presidentPresent directorPresent agentPresent : Bool) : Bool :=
  presidentPresent && directorPresent && agentPresent

/-- Source: Portaria 1200/2010 [anexo] art. 3 n.º 2 (vigor 2013-07-26). The designated agent serves for 2 consecutive years. -/
def agentInOffice (appointed today : Date) : Bool :=
  decide (appointed ≤ today) && decide (today < addYears appointed 2)

/-! ## [anexo] art. 5 — scheduling -/

/-- Source: Portaria 1200/2010 [anexo] art. 5 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The test is announced at least six months ahead, on the
INPI portal and in the DR (both publications must meet the notice). -/
def noticeOk (portalPub drPub test : Date) : Bool :=
  decide (portalPub ≤ mesesAntes test 6) && decide (drPub ≤ mesesAntes test 6)

/-- Published on 31 August for a test on 28 February: the last day was 28 August. -/
example : noticeOk ⟨2025, 8, 31⟩ ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Portaria 1200/2010 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The application period lasts at least 30 days. -/
def applicationPeriodOk (opens closes : Date) : Bool := decide (opens.addDays 30 ≤ closes)

/-- A December test announced with six months' notice is necessarily announced before the 31 October
cut-off of anexo art. 2 n.º 4. -/
theorem december_notice_before_cutoff (pub : Date) (y dd : Nat) (hdd : dd ≤ 31)
    (h : pub ≤ mesesAntes ⟨y, 12, dd⟩ 6) : pub < (⟨y, 10, 31⟩ : Date) := by
  have h' : pub.key ≤ (mesesAntes ⟨y, 12, dd⟩ 6).key := h
  show pub.key < (⟨y, 10, 31⟩ : Date).key
  simp only [mesesAntes, Date.key] at h' ⊢
  omega

/-! ## [anexo] art. 9 — admission to the oral test -/

/-- Source: Portaria 1200/2010 [anexo] art. 9 (vigor 1900-01-01). Admitted to the oral test with at least 10 out
of 20 in the written test. -/
def admittedToOral (written : Nat) : Bool := decide (1000 ≤ written)

/-- Cliff: 9,99 in the written test excludes the candidate even though a mean with oral 20 (14,995) would beat
that of an admitted candidate with 10 and 10 (10,0); the regulation has no final pass mark. -/
theorem admission_cliff :
    admittedToOral 999 = false ∧ admittedToOral 1000 = true ∧
    finalMarkThousandths 1000 1000 < finalMarkThousandths 999 2000 := by decide

/-- Every admitted candidate's final mark is at least 5 valores (oral 0). -/
theorem admitted_final_ge_5 (w o : Nat) (h : admittedToOral w = true) :
    5000 ≤ finalMarkThousandths w o := by
  unfold admittedToOral at h; unfold finalMarkThousandths
  have h' : 1000 ≤ w := of_decide_eq_true h
  omega

/-! ## [anexo] art. 13 — investiture -/

/-- Source: Portaria 1200/2010 [anexo] art. 13 (vigor 1900-01-01). Investiture before INPI's president within the
three months following approval in the examination. -/
def investitureInTime (approved investiture : Date) : Bool :=
  decide (approved ≤ investiture) && decide (investiture ≤ addMonths approved 3)

end Law.Acts.Portaria_1200_2010.P007
