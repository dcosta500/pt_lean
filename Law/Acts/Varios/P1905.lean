import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1905: DL 140/2013, DL 146/2014, DL 26-A/2014, DL 121/2015, DL 246/2015, DL 19/2017

## Articles formalized
* DL 140/2013 [corpo] 15-A: consultants of the Agência, I. P. (at most four, qualifications, three-year renewable
  commission capped by the MFF in force at designation, exclusivity and its compatible activities, suspension of
  career deadlines, no overtime pay, pay up to level 70 of the TRU).
* DL 146/2014 [corpo] 4, 5, 10, 16, 18, 21: paid municipal parking concessions (publication ≥ 30 days before
  execution, communication to ANSR/GNR/PSP ≥ 30 days before, 10-day report of a fiscal worker's dismissal,
  equiparação request (parecer < 90 days old + worker consent), identification card (5 years, renewal by the end
  of the penultimate semester, return, block on new cards), ANSR proof deadline in [10, 30] days, entry into force).
* DL 26-A/2014 [corpo] 6, 8, 9, 14, 15: «Fatura da Sorte» (annual prize ceiling of 10 000 000 € incl. taxes,
  at most 60 draws a year, draw cut-off, buyer communication window, one-year eligibility, anonymity and name
  publication, fraud suspension ≤ 180 days and its effect, retention/destruction of personal data).
* DL 121/2015 [decreto] 8, 11, 12, 21, 23: certification of traditional craft productions (binding CCCPAT
  opinion in 60 days with tacit approval, composition, first meeting, registration request and 10-day provisional
  order, 20-day opposition and 45-day agreement window, transitional regime, entry into force).
* DL 246/2015 [decreto] 4: experimental application of the Tabela Nacional de Funcionalidade.
* DL 19/2017 [corpo] 2, 5, 6, 9: VAT exemption for goods carried out of the EU by travellers (50 € floor,
  excluded private transport goods, verification and 150-day fallback liquidation, caução, transitional option).

## Triaged
* DL 140/2013 [corpo] 23 (superseded: one-year transitional procurement rule, spent), DL 121/2015 [decreto] 20
  (reference-only: the coima frame is the RJCE's).

## Modelling choices and readings
* Day periods are counted on `Date.toDays` numbers: "até N dias antes de X" means `t + N ≤ X`; "no prazo de N
  dias" after an event `e` means `t ≤ e + N`. No business-day or holiday adjustment unless the text says "úteis"
  (DL 26-A/2014 art. 9 n.º 5: the count of business days since the claim is an input).
* Month-level rules (DL 26-A/2014 art. 8, 14, 15; DL 246/2015 art. 4) use month indices `y*12 + (m-1)`;
  "até ao final do segundo mês anterior ao do sorteio" = communication month + 2 ≤ draw month; "no prazo de um ano
  após o termo do mês da sua emissão" = communication month ≤ issue month + 12.
* DL 146/2014 art. 16 n.º 1: 5 years = 10 semesters; the penultimate semester ends 54 months
  after issue. The request is an act, so that end passes from a Sunday or holiday to the next
  working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); the validity of the card
  does not move. The other reading: the end of the semester does not move either. Municipal holidays
  are not in the calendar.
* Months and years are added with `Law.Prazos.addMonths`: where the target month has no
  corresponding day, the period ends on its last day (Código Civil, art. 279 c)).
* DL 146/2014 art. 21 and DL 121/2015 art. 23: "N dias após a publicação" = publication date + N calendar days
  (publication dates from the DR header shown by the DB: 2014-10-09 and 2015-06-30).
* DL 121/2015 art. 8 n.º 3: an opinion issued after day 60 does not undo the tacit approval (literal).
  Art. 11 n.º 3 gives no trigger for its 10 days; read as counted from the CCCPAT opinion (or tacit approval).
* DL 26-A/2014 art. 9 n.º 5: an opt-out after the 5 business days is read as not preventing publication.
  Art. 15 n.º 1-2: destruction within 6 months after the (possibly litigation-extended) retention end.
* DL 19/2017 art. 2 n.º 1: "inferior a 50 €" excludes values below 50 €; exactly 50 € qualifies. The art. 1
  conditions of the exemption are a `Bool` input, except the transport deadline (art. 1 n.º 1, read from the DB and
  defined locally) used to compare with the 150 days of art. 5 n.º 5.

## Findings
None.

## Notes (not findings)
* DL 146/2014 art. 16 n.º 4 says the returned card "integra a comunicação referida no n.º 1 do artigo 5.º" (the
  contract communication made before execution); the communication it can accompany is the dismissal report of
  art. 5 n.º 2, whose 10-day deadline the same paragraph borrows. Drafting slip; the deadline is unaffected.
  The 10 days of art. 5 n.º 2 run from the end of the employment contract; for a worker who stops supervising but
  stays employed (art. 16 n.º 3) no starting point is given (`returnOverdue` takes the trigger as an input).
* DL 246/2015 art. 4 n.º 3 refers to "a comissão prevista no artigo anterior"; art. 3 (read from the DB) creates
  no commission, the commission is the one of n.º 2. Slip with no effect.
* DL 19/2017: `transport_deadline_before_150_days` shows (for sales in 2017–2026) that the art. 1 transport deadline
  always falls before the 150-day mark of art. 5 n.º 5, so the fallback never fires while transport is still open.
* DL 26-A/2014 art. 14 n.º 3 deems archived invoices communicated in the archiving month and declares them
  eligible, which can be more than one year after the month of issue (art. 8 n.º 7); n.º 3 is the special rule.

## Left out
DL 140/2013 art. 15-A n.º 2-3, 11 (competence, IP ownership); DL 146/2014 art. 4 n.º 2 publication
venues; DL 121/2015 art. 8 n.º 5-6, 8-9 (procedure, expenses).
-/

namespace Law.Acts.Varios.P1905

open Law
open Law.Prazos (addMonths)

/-! ## Helpers -/

/-- Month index `y*12 + (m-1)` of a date. -/
def monthIdx (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-! ## DL 140/2013 art. 15-A — consultants of the Agência, I. P. -/

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 1 (vigor 2023-10-05). Maximum number of specialised consultants. -/
def maxConsultants : Nat := 4

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 1 (vigor 2023-10-05). Qualifications of a candidate consultant. -/
structure Candidate where
  /-- a) doctor, master or graduate in one of the listed areas -/
  degreeInListedArea : Bool
  /-- b) university teacher, researcher or person of recognised merit in European funds -/
  academicOrMerit : Bool

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 1 (vigor 2023-10-05). A designation is possible only if fewer than
four consultants are in office and the candidate meets a) or b). -/
def canDesignate (inOffice : Nat) (c : Candidate) : Bool :=
  inOffice < maxConsultants && (c.degreeInListedArea || c.academicOrMerit)

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 4 (vigor 2023-10-05). End of the commission after `renewals`
renewals: three years per period, but never beyond the end of the MFF in force at designation (day numbers). -/
def commissionEnd (designation : Date) (renewals : Nat) (mffEnd : Nat) : Nat :=
  min (addMonths designation (12 * 3 * (renewals + 1))).toDays mffEnd

theorem commissionEnd_le_mff (d : Date) (k mff : Nat) : commissionEnd d k mff ≤ mff := by
  unfold commissionEnd; omega

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 6 e 7 (vigor 2023-10-05). Outside activities of a consultant. -/
inductive Activity
  | artisticOrCopyright   -- n.º 7 a)
  | conferencesTraining   -- n.º 7 b)
  | higherEducation       -- n.º 7 c)
  | otherProfessional     -- any other professional activity, public or private, paid or not
  deriving DecidableEq, Repr

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 5 a 7 (vigor 2023-10-05). Whether an outside activity is allowed:
under exclusivity only the n.º 7 activities; otherwise allowed subject to the impartiality rules (input). -/
def activityAllowed (exclusive : Bool) (impartialityOk : Bool) (a : Activity) : Bool :=
  impartialityOk && (!exclusive || a != .otherProfessional)

theorem exclusive_blocks_only_other (a : Activity) :
    activityAllowed true true a = false ↔ a = .otherProfessional := by
  cases a <;> decide

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 8 (vigor 2023-10-05). Days counted towards a teaching/research
career deadline or a temporary office: service at the Agency under exclusivity suspends the count. -/
def careerDaysCounted (elapsed agencyDays : Nat) (exclusive : Bool) : Nat :=
  if exclusive then elapsed - agencyDays else elapsed

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 10 (vigor 2023-10-05). Overtime pay of a consultant (exempt from
working hours): always zero. -/
def overtimePay (_hours : Nat) : Cents := 0

/-- Source: DL 140/2013 [corpo] art. 15-A n.º 12 (vigor 2023-10-05). Pay may be fixed up to level 70 of the TRU. -/
def payLevelAllowed (level : Nat) : Bool := level ≤ 70

/-! ## DL 146/2014 — paid parking concessions -/

/-- Source: DL 146/2014 [corpo] art. 4 n.º 1 e 3 (vigor 1900-01-01). Full publication of the concession contract
(or of an amendment) in the Boletim Municipal and the municipal website at least 30 days before execution starts. -/
def publicationTimely (boletim website execStart : Nat) : Bool :=
  boletim + 30 ≤ execStart && website + 30 ≤ execStart

/-- Source: DL 146/2014 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Mandatory contents of the extract by edital. -/
structure Extract where
  parties : Bool
  objectAndZone : Bool
  term : Bool
  remuneration : Bool
  boletimAndWebsiteRef : Bool

/-- Source: DL 146/2014 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The extract contains a) to e). -/
def extractComplete (e : Extract) : Bool :=
  e.parties && e.objectAndZone && e.term && e.remuneration && e.boletimAndWebsiteRef

/-- Source: DL 146/2014 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Notice of the contract (and amendments) to ANSR,
GNR and PSP at least 30 days before execution starts. -/
def noticeTimely (ansr gnr psp execStart : Nat) : Bool :=
  ansr + 30 ≤ execStart && gnr + 30 ≤ execStart && psp + 30 ≤ execStart

/-- Source: DL 146/2014 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Report to ANSR of the end of a fiscal worker's
employment contract, with its cause, within at most 10 days. -/
def dismissalReportTimely (contractEnd report : Nat) (causeStated : Bool) : Bool :=
  report ≤ contractEnd + 10 && causeStated

/-- Source: DL 146/2014 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The concessionaire answers for damage caused by
its failure to comply with these duties. -/
def concessionaireLiable (breach damage : Bool) : Bool := breach && damage

/-- Source: DL 146/2014 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The equiparação request is duly instructed iff
the municipal opinion was issued less than 90 days before and the worker's consent is attached. -/
def requestInstructed (opinionDay filingDay : Nat) (workerConsent : Bool) : Bool :=
  opinionDay ≤ filingDay && filingDay < opinionDay + 90 && workerConsent

/-- Source: DL 146/2014 [corpo] art. 10 n.º 4 (vigor 1900-01-01). The procedure ends with the card or with
notice of the refusal. -/
inductive EquiparacaoEnd
  | cardIssued
  | refusalNotified
  deriving DecidableEq, Repr

/-- Source: DL 146/2014 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Expiry of the identification card: 5 years. -/
def cardExpiry (issue : Date) : Date := addMonths issue 60

/-- Source: DL 146/2014 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Renewal must be requested by the end of the
penultimate semester of validity (the 9th of 10 semesters, ending 54 months after issue). -/
def renewalTimely (issue request : Date) : Bool :=
  request.key ≤ (Law.Prazos.passaFim (addMonths issue 54)).key

theorem renewal_deadline_before_expiry :
    renewalTimely ⟨2024, 3, 15⟩ ⟨2028, 9, 15⟩ = true ∧ renewalTimely ⟨2024, 3, 15⟩ ⟨2028, 9, 16⟩ = false ∧
    cardExpiry ⟨2024, 3, 15⟩ = ⟨2029, 3, 15⟩ := by decide +kernel

/-- 54 months after 1 October 2024 is Easter Sunday, 1 April 2029; the card still expires on
1 October 2029. -/
example : renewalTimely ⟨2024, 10, 1⟩ ⟨2029, 4, 2⟩ = true ∧
    renewalTimely ⟨2024, 10, 1⟩ ⟨2029, 4, 3⟩ = false ∧
    cardExpiry ⟨2024, 10, 1⟩ = ⟨2029, 10, 1⟩ := by
  decide +kernel

/-- From 29 February 2024 and from 31 August 2024: the absent day is the last of February. -/
example : cardExpiry ⟨2024, 2, 29⟩ = ⟨2029, 2, 28⟩ ∧
    commissionEnd ⟨2024, 2, 29⟩ 0 (Date.toDays ⟨2034, 1, 1⟩) = Date.toDays ⟨2027, 2, 28⟩ ∧
    renewalTimely ⟨2024, 8, 31⟩ ⟨2029, 2, 28⟩ = true ∧
    renewalTimely ⟨2024, 8, 31⟩ ⟨2029, 3, 1⟩ = false := by decide +kernel

/-- Source: DL 146/2014 [corpo] art. 16 n.º 3 e 4 (vigor 1900-01-01). A card of a departing worker is overdue
when not returned to ANSR within the 10 days of art. 5 n.º 2 (counted from `trigger`). -/
def returnOverdue (trigger today : Nat) (returned : Bool) : Bool := !returned && trigger + 10 < today

/-- Source: DL 146/2014 [corpo] art. 16 n.º 5 (vigor 1900-01-01). New cards for the concessionaire's workers can be
issued only if no card is overdue. Each departure is (trigger day, returned?). -/
def canIssueNewCards (departures : List (Nat × Bool)) (today : Nat) : Bool :=
  departures.all fun p => !returnOverdue p.1 today p.2

theorem one_overdue_blocks (ds : List (Nat × Bool)) (t today : Nat) (h : t + 10 < today) :
    canIssueNewCards ((t, false) :: ds) today = false := by
  simp [canIssueNewCards, returnOverdue, h]

/-- Source: DL 146/2014 [corpo] art. 18 (vigor 1900-01-01). The deadline set by ANSR for proof of compliance must be
between 10 and 30 days. -/
def proofDeadlineValid (k : Nat) : Bool := 10 ≤ k && k ≤ 30

/-- Source: DL 146/2014 [corpo] art. 21 (vigor 1900-01-01). Entry into force: 60 days after publication
(DR of 2014-10-09). -/
def dl146EntryIntoForce : Date := Date.addDays ⟨2014, 10, 9⟩ 60

example : dl146EntryIntoForce = ⟨2014, 12, 8⟩ := by decide

/-! ## DL 26-A/2014 — «Fatura da Sorte» -/

/-- Source: DL 26-A/2014 [corpo] art. 6 n.º 2 (vigor 2016-04-01). Annual prize ceiling: 10 000 000 € (cents). -/
def annualPrizeCeiling : Cents := 1000000000

/-- Source: DL 26-A/2014 [corpo] art. 6 n.º 2 (vigor 2016-04-01). The year's prizes plus the tax charges on them in
the year of delivery may not exceed the ceiling. -/
def prizeBudgetOk (prizes taxCharges : Cents) : Bool := prizes + taxCharges ≤ annualPrizeCeiling

theorem taxes_reduce_prize_room (p t : Cents) (h : prizeBudgetOk p t = true) :
    p ≤ annualPrizeCeiling - t := by
  simp only [prizeBudgetOk, annualPrizeCeiling, decide_eq_true_eq] at h
  unfold annualPrizeCeiling Cents at *; omega

/-- Source: DL 26-A/2014 [corpo] art. 8 n.º 1 (vigor 1900-01-01). At most 60 draws per year. -/
def drawsOk (n : Nat) : Bool := n ≤ 60

/-- Source: DL 26-A/2014 [corpo] art. 8 n.º 2 (vigor 1900-01-01). An invoice enters a draw iff it was communicated
by the end of the second month before the draw's month (month indices). -/
def inDraw (commMonth drawMonth : Nat) : Bool := commMonth + 2 ≤ drawMonth

/-- Source: DL 26-A/2014 [corpo] art. 8 n.º 3 (vigor 1900-01-01). A buyer (natural person with NIF on the invoice,
purchase in national territory) may communicate it iff the issuer did not validly do so, by the end of the 2nd month
after issue. -/
def buyerMayCommunicate (issuerCommunicated nifOnInvoice : Bool) (issueMonth commMonth : Nat) : Bool :=
  !issuerCommunicated && nifOnInvoice && issueMonth ≤ commMonth && commMonth ≤ issueMonth + 2

/-- Source: DL 26-A/2014 [corpo] art. 8 n.º 7 (vigor 1900-01-01). Only invoices communicated within one year after
the end of their month of issue are eligible. -/
def eligibleComm (issueMonth commMonth : Nat) : Bool := commMonth ≤ issueMonth + 12

theorem buyer_comm_eligible (ic nif : Bool) (i c : Nat) (h : buyerMayCommunicate ic nif i c = true) :
    eligibleComm i c = true := by
  simp [buyerMayCommunicate, eligibleComm] at *; omega

/-- Art. 8 n.º 2 e 7: latest month of a first draw for an eligible
invoice: 14 months after the month of issue. -/
theorem latest_first_draw (i c : Nat) (h : eligibleComm i c = true) : ∃ d, inDraw c d = true ∧ d ≤ i + 14 := by
  refine ⟨c + 2, ?_, ?_⟩ <;> simp [inDraw, eligibleComm] at * <;> omega

/-- Source: DL 26-A/2014 [corpo] art. 9 n.º 1 (vigor 2016-04-01). The published list of winning coupons names the
buyer (resp. issuer) only with that person's express authorisation. -/
def nameOnCouponList (authorised : Bool) : Bool := authorised

/-- Source: DL 26-A/2014 [corpo] art. 9 n.º 5 (vigor 2016-04-01). After a claim AT publishes the winner's name,
unless the winner opts out on the Portal within five business days after the claim (`optOut` = business days
elapsed at the declaration). -/
def winnerNamePublished (optOut : Option Nat) : Bool :=
  match optOut with
  | none => true
  | some k => decide (5 < k)

/-- Source: DL 26-A/2014 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Suspension of coupons on serious indications of
fraud: at most 180 days. -/
def suspensionValid (days : Nat) : Bool := days ≤ 180

/-- Source: DL 26-A/2014 [corpo] art. 14 n.º 3 e 4 (vigor 1900-01-01). Fate of suspended invoices. -/
inductive SuspensionOutcome
  | eligibleCommunicatedIn (month : Nat)  -- archived: eligible, deemed communicated in the archiving month
  | excluded                              -- criminal inquiry opened for the invoice
  | notArchived                           -- fraud proven within the period: n.º 3 does not apply
  deriving DecidableEq, Repr

/-- Source: DL 26-A/2014 [corpo] art. 14 n.º 3 e 4 (vigor 1900-01-01). Unproven indications or the 180 days
exceeded lead to archiving, the invoices becoming eligible as communicated in the archiving month, except those
for which a criminal inquiry is opened. -/
def suspensionOutcome (criminalInquiry proven : Bool) (daysElapsed archiveMonth : Nat) : SuspensionOutcome :=
  if criminalInquiry then .excluded
  else if !proven || 180 < daysElapsed then .eligibleCommunicatedIn archiveMonth
  else .notArchived

theorem overrun_forces_archive (p : Bool) (d m : Nat) (h : 180 < d) :
    suspensionOutcome false p d m = .eligibleCommunicatedIn m := by
  cases p <;> simp [suspensionOutcome, h]

/-- Source: DL 26-A/2014 [corpo] art. 15 n.º 1 e 2 (vigor 1900-01-01). Last month of retention of a natural
person's invoice data: 6 months after the end of the art. 8 n.º 7 period, extended to the end of a complaint or
judicial process that ends later. -/
def retentionEnd (issueMonth : Nat) (processEnd : Option Nat) : Nat :=
  let base := issueMonth + 12 + 6
  match processEnd with
  | none => base
  | some e => max base e

/-- Source: DL 26-A/2014 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Destruction deadline: six months after the
retention period. -/
def destructionDeadline (issueMonth : Nat) (processEnd : Option Nat) : Nat :=
  retentionEnd issueMonth processEnd + 6

theorem destruction_within_two_years (i : Nat) : destructionDeadline i none = i + 24 := by
  simp [destructionDeadline, retentionEnd]

/-! ## DL 121/2015 — traditional craft productions -/

/-- Source: DL 121/2015 [decreto] art. 23 (vigor 1900-01-01). Entry into force: 30 days after publication
(DR of 2015-06-30). -/
def dl121EntryIntoForce : Date := Date.addDays ⟨2015, 6, 30⟩ 30

example : dl121EntryIntoForce = ⟨2015, 7, 30⟩ := by decide

/-- Source: DL 121/2015 [decreto] art. 8 n.º 1 a 3 (vigor 1900-01-01). Result of the binding CCCPAT opinion. -/
inductive OpinionResult
  | favourable
  | unfavourable
  | tacitApproval
  deriving DecidableEq, Repr

/-- Source: DL 121/2015 [decreto] art. 8 n.º 2 e 3 (vigor 1900-01-01). The opinion is due within 60 days of the
registration request; if not issued in time the registration request is deemed granted. `opinion` = (day issued,
favourable?). -/
def opinionResult (requestDay : Nat) (opinion : Option (Nat × Bool)) : OpinionResult :=
  match opinion with
  | none => .tacitApproval
  | some (d, fav) => if requestDay + 60 < d then .tacitApproval else if fav then .favourable else .unfavourable

theorem late_opinion_is_tacit (r d : Nat) (fav : Bool) (h : r + 60 < d) :
    opinionResult r (some (d, fav)) = .tacitApproval := by
  simp [opinionResult, h]

/-- Source: DL 121/2015 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Number of member entities of the CCCPAT
(a) to k), one representative each, IEFP presiding). -/
def cccpatMembers : Nat := 11

/-- Source: DL 121/2015 [decreto] art. 8 n.º 7 (vigor 1900-01-01). The first ordinary meeting (which approves the
internal rules) must take place within 60 days of entry into force. -/
def firstMeetingDeadline : Date := Date.addDays dl121EntryIntoForce 60

example : firstMeetingDeadline = ⟨2015, 9, 28⟩ := by decide +kernel

/-- Source: DL 121/2015 [decreto] art. 11 n.º 1 e 5 (vigor 1900-01-01). Documents of the registration request;
each counts as supplied when attached or, with consent, already held by the Administration. -/
structure RegistrationRequest where
  specification : Bool
  certidaoCodeOrStatutes : Bool
  curriculum : Bool

/-- Source: DL 121/2015 [decreto] art. 11 n.º 1 e 5 (vigor 1900-01-01). The request is duly instructed. -/
def requestComplete (r : RegistrationRequest) : Bool :=
  r.specification && r.certidaoCodeOrStatutes && r.curriculum

/-- Source: DL 121/2015 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Provisional order and publication of the
summary within 10 days (counted from the CCCPAT opinion or tacit approval), only on a non-negative opinion. -/
def provisionalOrderTimely (opinionDay orderDay : Nat) (r : OpinionResult) : Bool :=
  r != .unfavourable && orderDay ≤ opinionDay + 10

/-- Source: DL 121/2015 [decreto] art. 12 n.º 1 e 2 (vigor 1900-01-01). An opposition is admissible iff filed by a
person with standing within 20 days of the publication; otherwise it is dismissed in limine. -/
def oppositionAdmissible (publication filing : Nat) (standing : Bool) : Bool :=
  standing && publication ≤ filing && filing ≤ publication + 20

/-- Source: DL 121/2015 [decreto] art. 12 n.º 4 e 5 (vigor 1900-01-01). After the invitation the parties have 45
days from notification to send a signed agreement; otherwise IEFP decides definitively. Returns `true` when
IEFP must decide. -/
def iefpDecides (notification : Nat) (agreementSent : Option Nat) : Bool :=
  match agreementSent with
  | none => true
  | some d => decide (notification + 45 < d)

/-- Source: DL 121/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Existing certification bodies may request
registration in the RNPATC within six months of entry into force. -/
def transitionalRequestTimely (request : Date) : Bool :=
  request.key ≤ (addMonths dl121EntryIntoForce 6).key

example : transitionalRequestTimely ⟨2016, 1, 30⟩ = true ∧ transitionalRequestTimely ⟨2016, 1, 31⟩ = false := by
  decide

/-- Source: DL 121/2015 [decreto] art. 21 n.º 3 e 4 (vigor 1900-01-01). Automatic integration in the RNPATC:
PPART pilot productions with an INPI geographical indication obtained before entry into force, or certificates
granted under DL 204/96 before entry into force. -/
def automaticIntegration (ppartPilot inpiGIBeforeEntry dl204CertBeforeEntry : Bool) : Bool :=
  (ppartPilot && inpiGIBeforeEntry) || dl204CertBeforeEntry

/-- Source: DL 121/2015 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Portaria 605/96 applies until the portaria of
art. 3 n.º 2 enters into force. -/
def portaria605Applies (newPortariaInForce : Bool) : Bool := !newPortariaInForce

/-! ## DL 246/2015 art. 4 — Tabela Nacional de Funcionalidade -/

/-- Source: DL 246/2015 [decreto] art. 4 n.º 1 (vigor 2016-03-18). The TNF is applied experimentally for six
months, as a complementary assessment, with no effect on the medical certification of permanent incapacity,
dependence or disability. Returns whether the TNF result may ground a certification: never. -/
def tnfCertifies (_monthsSinceStart : Nat) : Bool := false

/-- Source: DL 246/2015 [decreto] art. 4 n.º 1 e 2 (vigor 2016-03-18). Whether the experimental application is
running, `m` months after its start. -/
def tnfExperimental (m : Nat) : Bool := m < 6

/-- Source: DL 246/2015 [decreto] art. 4 n.º 2 e 3 (vigor 2016-03-18). The commission's reports (on the TNF and on
the special invalidity regime) are due three months after the end of the experimental application: month index. -/
def tnfReportDeadline (startMonth : Nat) : Nat := startMonth + 6 + 3

/-! ## DL 19/2017 — VAT exemption for travellers -/

/-- Source: DL 19/2017 [corpo] art. 2 n.º 1 e 2 (vigor 2018-01-01). The exemption applies iff the art. 1 conditions
hold, the invoice value net of VAT is at least 50 € and the goods are not equipment or supplies for private
boats, tourist aircraft or other private means of transport. -/
def exemptionApplies (art1Conditions : Bool) (netValue : Cents) (privateTransportGoods : Bool) : Bool :=
  art1Conditions && decide (5000 ≤ netValue) && !privateTransportGoods

theorem fifty_euro_cliff :
    exemptionApplies true 4999 false = false ∧ exemptionApplies true 5000 false = true := by decide

/-- Source: DL 19/2017 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Transport deadline: the goods must leave the EU in
personal luggage by the end of the third month after the sale (last day of that month). -/
def transportDeadline (sale : Date) : Date :=
  let i := sale.y * 12 + (sale.m - 1) + 3
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 19/2017 [corpo] art. 5 n.º 4 (vigor 2018-01-01). If AT reports that the exemption conditions are not
met in declarative period `p`, the seller must liquidate the VAT by the end of period `p + 1`. -/
def liquidationPeriodOnNotice (noticePeriod : Nat) : Nat := noticePeriod + 1

/-- Source: DL 19/2017 [corpo] art. 5 n.º 5 (vigor 2018-01-01). If 150 days after the sale the seller has no proof
of exit, it liquidates by the end of the period following the one in which the 150 days end (`periodOf` maps a day
to its declarative period). `none` when the proof is held by then. -/
def fallbackLiquidationPeriod (periodOf : Nat → Nat) (saleDay : Nat) (proofDay : Option Nat) : Option Nat :=
  match proofDay with
  | some p => if p ≤ saleDay + 150 then none else some (periodOf (saleDay + 150) + 1)
  | none => some (periodOf (saleDay + 150) + 1)

/-- Art. 1 n.º 1 vs art. 5 n.º 5: for every sale from 2017 to 2026 the art. 1
transport deadline ends before the 150-day mark. -/
theorem transport_deadline_before_150_days :
    (List.range 3652).all (fun n =>
      let s := Date.ofDays (Date.toDays ⟨2017, 1, 1⟩ + n)
      decide (Date.toDays (transportDeadline s) < Date.toDays s + 150)) = true := by
  decide +kernel

/-- Source: DL 19/2017 [corpo] art. 6 (vigor 1900-01-01). The caução the seller may require is at most the VAT
that would be due without the exemption. -/
def cautionAllowed (caution hypotheticalVat : Cents) : Bool := 0 ≤ caution && caution ≤ hypotheticalVat

/-- Source: DL 19/2017 [corpo] art. 6 (vigor 1900-01-01). Amount to give back: the caução minus only the costs of
the refund. -/
def cautionRefund (caution refundCosts : Cents) : Cents := caution - refundCosts

/-- Source: DL 19/2017 [corpo] art. 6 (vigor 1900-01-01). Refund due within 15 days of the AT communication
(art. 5 n.º 1) or of the receipt of the stamped documents (art. 5 n.º 2). -/
def cautionRefundTimely (communicationOrReceipt refund : Nat) : Bool := refund ≤ communicationOrReceipt + 15

theorem refund_nonneg (c k : Cents) (h : k ≤ c) : 0 ≤ cautionRefund c k := by
  unfold cautionRefund Cents at *; omega

/-- Source: DL 19/2017 [corpo] art. 9 n.º 1 e 2 (vigor 2018-01-01). Until 31 Dec 2017 (or a later date set by
portaria) sellers may follow the DL 295/87 procedure, dispensed from the art. 3 communication. -/
def oldProcedureAvailable (transmission : Date) (extendedTo : Option Date) : Bool :=
  let limit := extendedTo.getD ⟨2017, 12, 31⟩
  decide (transmission.key ≤ limit.key)

example : oldProcedureAvailable ⟨2017, 12, 31⟩ none = true ∧ oldProcedureAvailable ⟨2018, 1, 1⟩ none = false := by
  decide

end Law.Acts.Varios.P1905
