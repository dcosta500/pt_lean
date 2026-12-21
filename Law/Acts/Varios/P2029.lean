import Law.Common

/-!
# Varios batch 2029: Portaria 223/2015 (pharmacy invoicing), Portaria 71/2016 (vineyard storm aid),
# Portaria 288/2016 (court administrators' course), Portaria 287/2016 (Lanifícios pensioners),
# Portaria 147/2016 (hospital referral networks), Portaria 37/2016 (social games revenue, health 2016),
# Portaria 148-A/2016 (tobacco data and fees), Portaria 154/2016 (notified prices of medicines)

## Articles formalized
* Portaria 223/2015 art. 8 (suspension and 60-day correction; dispatch of discrepancies on day 25 or up to five
  working days later; no return of partly reimbursed prescriptions with total error below 0,50 €; credit/debit notes by
  day 10 of the following month, signed copy back by day 10 of the 2nd following month; 40-day complaint window and
  tacit acceptance; 90-day summary after which the invoice is definitively accepted; 60-day correction of returned
  prescriptions), art. 10 (lost prescriptions paid after 90 days from notice; whose records prevail on e-system
  failure).
* Portaria 71/2016 art. 2 (eligibility, exclusions, expenses eligible after validation or after 48 h notice), art. 4
  (application window 15-30 April 2016, decision by 30 June 2016), art. 4-A (payment request by 30 June 2018), art. 5
  (no minimum parcel area; grouped applications at least 3 ha).
* Portaria 288/2016 art. 2 (admission requirements at the application deadline), art. 5 (phased selection: celerity,
  urgency or at least 75 admitted; option until the methods start), art. 8 (0-20 scale in hundredths, interview levels
  20/16/12/8/4, exclusion below 9,5, tie-breakers), art. 11 (indemnity and bar after unjustified withdrawal; 3-year
  appointment window).
* Portaria 287/2016 art. 2 (100 % reimbursement of PVP for the Lanifícios fund contributors up to 1984).
* Portaria 147/2016 art. 2 (180-day proposal deadline, 30-working-day consultation, five-year revision, earlier
  revision when justified).
* Portaria 37/2016 art. 2 (2016 split 55/28/17 and DGS sub-split; the sub-split adds up to 17 %).
* Portaria 148-A/2016 art. 6 (non-confidential information thresholds), art. 7 (annual fees, halved under 10 products;
  non-payment = non-submission; inflation indexation as a parameter).
* Portaria 154/2016 art. 2 (notified price: 20-day notice, effect on the 1st of the following month, 30-day opposition,
  tacit acceptance, parallel imports excluded), art. 4 (additional variation ≤ min(10 % PVP, 2,50 €)), art. 5 (margins
  20 % / 8 % on the variation), art. 6-A (sell-off 30 / 60 days), art. 9 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`); grades in hundredths of a valor; areas in m².
* Day periods are continuous calendar days (`Date.addDays`); periods in working days or "five working days after the
  25th" take the end date as an input, since holidays are outside the text.
* «prazo de três/cinco anos a contar da data» ends on the same calendar day k years later (`addYears`); a 29 February
  start would give an invalid date and is not treated.
* Portaria 288/2016 art. 5 n.º 2 «designadamente»: urgency and ≥ 75 admitted are examples of celerity reasons; other
  celerity reasons are a judgment input.
* Portaria 154/2016 art. 2 n.º 3 «o primeiro dia do mês seguinte» is modelled as the month after the
  communication; for the other reading see Findings.

## Findings
* `effect_before_opposition_deadline`, `notified_price_in_force_before_tacit_acceptance` (depend on
  the reading): by Portaria 154/2016 art. 2 n.º 3 the notified PVP is communicated «com a
  antecedência mínima de 20 dias, devendo a sua produção de efeitos coincidir com o primeiro dia do
  mês seguinte». By n.º 4 INFARMED can oppose it «no prazo de 30 dias, a contar da comunicação»,
  «mantendo-se, neste caso, o PVP máximo», and by n.º 6 it is only after that silence that
  «considera-se como tacitamente aceite o preço notificado». If «mês seguinte» is the month after
  the communication, the price takes effect 20 to 31 days after it, so (unless it is made on the 1st
  of a 31-day month) while INFARMED can still oppose it, and an opposition undoes a price already in
  force. If it is the month after the tacit acceptance, the price only takes effect when it can no
  longer be opposed, and the defect disappears. The 20 days are a minimum and fit both. No paragraph
  says which.

## Notes (not findings)
* Portaria 223/2015 art. 8 n.º 1 jumps from c) to e) (no d)); n.º 4 d) is a rule (no return below 0,50 €), not a
  document. Drafting slips with no effect.
* Portaria 223/2015 art. 8: the credit/debit notes of n.º 5 are due by day 10 of the following month, before the
  40-day complaint window of n.º 7 closes (`credit_notes_before_complaint_window_ends`); the act does not say how a later
  successful complaint is settled. Left as a note.
* Portaria 288/2016 art. 8 n.º 3, 5: the interview levels Reduzido (8) and Insuficiente (4) are always eliminatory, so
  only Elevado, Bom and Suficiente pass (`interview_passes_iff`).
* Portaria 154/2016 art. 4: the 2,50 € ceiling binds from a PVP above 25 € (`variation_cap_binds_above_25`).
* Portaria 37/2016 is limited by its text to «no ano de 2016»; formalized because its table is complete and checkable.

## Left out
Portaria 223/2015 art. 8 n.º 1 (checks performed), art. 10 n.º 3, 4 c)-d), 5 (procedural); Portaria 71/2016 art. 4
n.º 2 c) (form of notice); Portaria 288/2016 art. 5 n.º 2 e)-f), n.º 4 (publication); Portaria 147/2016 art. 2 n.º 1-4,
7-8 (composition, content of proposals); Portaria 148-A/2016 art. 6 n.º 1, 2 f) (studies), art. 7 n.º 4 (payee);
Portaria 154/2016 art. 6-A n.º 3.
-/

namespace Law.Acts.Varios.P2029

open Law

/-- Same calendar day `k` years later (end of a period of `k` years counted from `d`). -/
def addYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Day `day` of the month after `d`'s month. -/
def dayOfNextMonth (d : Date) (day : Nat) : Date :=
  if d.m = 12 then ⟨d.y + 1, 1, day⟩ else ⟨d.y, d.m + 1, day⟩

/-- Day `day` of the second month after `d`'s month. -/
def dayOfSecondMonth (d : Date) (day : Nat) : Date :=
  dayOfNextMonth (dayOfNextMonth d 1) day

/-! ## Portaria 223/2015 -/

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 2-3 (vigor 1900-01-01). A monthly invoice failing any requirement is suspended; the pharmacy may correct and resubmit it within 60 days of being informed. -/
def suspendedInvoiceCorrectedInTime (informed resubmitted : Date) : Bool :=
  decide (resubmitted ≤ informed.addDays 60)

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The CCF sends the discrepancy documents on day 25 of the month or within the five following working days (the last of those days is an input). -/
def discrepancyDispatchOnTime (monthDay25 fifthWorkingDayAfter sent : Date) : Bool :=
  decide (monthDay25 ≤ sent) && decide (sent ≤ fifthWorkingDayAfter)

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 4 d) (vigor 1900-01-01). Prescriptions partly reimbursed by the SNS whose total error is below 0,50 € are not returned to the pharmacy. -/
def prescriptionReturned (hasDiscrepancy partlyReimbursedBySns : Bool) (totalError : Cents) : Bool :=
  hasDiscrepancy && !(partlyReimbursedBySns && decide (totalError.natAbs < 50))

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Credit/debit notes for discrepancies go to the CCF with the monthly invoice by day 10 of the month after the dispatch. -/
def creditNotesDeadline (dispatch : Date) : Date := dayOfNextMonth dispatch 10

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 6 (vigor 1900-01-01). The CCF returns a signed copy of the notes by day 10 of the 2nd month after (counted from the month the notes are due). -/
def signedCopyDeadline (dispatch : Date) : Date := dayOfSecondMonth dispatch 10

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 7-8 (vigor 1900-01-01). A complaint on the official form within 40 days of the dispatch; otherwise the rectification is deemed accepted by the pharmacy. -/
def rectificationAccepted (dispatch : Date) (complaintOnForm : Option Date) (today : Date) : Bool :=
  match complaintOnForm with
  | some c => !decide (c ≤ dispatch.addDays 40) && decide (dispatch.addDays 40 < today)
  | none => decide (dispatch.addDays 40 < today)

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 9 (vigor 1900-01-01). If no rectification summary is sent within 90 days of the invoice submission deadline, the invoice is definitively accepted. -/
def invoiceDefinitivelyAccepted (submissionDeadline : Date) (summarySent : Option Date) (today : Date) : Bool :=
  let lim := submissionDeadline.addDays 90
  match summarySent with
  | some s => !decide (s ≤ lim) && decide (lim < today)
  | none => decide (lim < today)

/-- Source: Portaria 223/2015 [corpo] art. 8 n.º 10 (vigor 1900-01-01). Discrepancies in returned or electronically made-available prescriptions must be corrected within 60 days. -/
def returnedPrescriptionCorrectedInTime (returned corrected : Date) : Bool :=
  decide (corrected ≤ returned.addDays 60)

/-- With dispatch on day 25 (or later in the month), the credit notes are due before the complaint window closes. -/
theorem credit_notes_before_complaint_window_ends :
    creditNotesDeadline ⟨2025, 3, 25⟩ < (⟨2025, 3, 25⟩ : Date).addDays 40 := by decide

/-- Source: Portaria 223/2015 [corpo] art. 10 n.º 1-2 (vigor 1900-01-01). Lost paper prescriptions (in the carrier's premises or in transport) are paid after 90 days of the loss notice, on the pharmacy's quadruplicate summaries and invoices. -/
def lostPrescriptionsPayable (noticeOfLoss today : Date) (presentsQuadruplicates : Bool) : Bool :=
  presentsQuadruplicates && decide (noticeOfLoss.addDays 90 ≤ today)

inductive SystemFailure | ministry | pharmacy
  deriving DecidableEq, Repr

/-- Source: Portaria 223/2015 [corpo] art. 10 n.º 4 a)-b) (vigor 1900-01-01). On failure of the Ministry's systems the pharmacy's e-invoice is accepted; on failure of the pharmacy's system the Ministry's records prevail. Returns true when the pharmacy's records prevail. -/
def pharmacyRecordsPrevail : SystemFailure → Bool
  | .ministry => true
  | .pharmacy => false

/-! ## Portaria 71/2016 -/

/-- Source: Portaria 71/2016 [decreto] art. 2 n.º 1-3 (vigor 1900-01-01). Vineyard parcel eligible: in the art. 1 parishes, registered in SIVV, damage declared at DRAPN by 2 March 2016 and confirmed in the DRAPN report; earlier restructuring aid does not exclude it; abandoned planted area excluded. -/
def parcelEligible (inListedParish registeredSivv : Bool) (damageDeclared : Option Date)
    (confirmedInReport _priorRestructuringAid abandoned : Bool) : Bool :=
  inListedParish && registeredSivv && confirmedInReport && !abandoned &&
    match damageDeclared with
    | some d => decide (d ≤ ⟨2016, 3, 2⟩)
    | none => false

/-- Source: Portaria 71/2016 [decreto] art. 2 n.º 3 b) (vigor 1900-01-01). Compensation for loss of revenue from restructuring is not covered by this support. -/
def lossOfRevenueCompensationCovered : Bool := false

/-- Source: Portaria 71/2016 [decreto] art. 2 n.º 4-5 (vigor 1900-01-01). Expenses are eligible after DRAPN validation, or earlier if the start of works was notified to DRAPN at least 48 hours in advance (times in hours). -/
def expenseEligible (validatedAt : Option Nat) (startNoticeAt : Option Nat) (worksStart expenseAt : Nat) : Bool :=
  (match validatedAt with | some v => decide (v ≤ expenseAt) | none => false) ||
  (match startNoticeAt with | some n => decide (n + 48 ≤ worksStart) && decide (worksStart ≤ expenseAt) | none => false)

/-- Source: Portaria 71/2016 [decreto] art. 4 n.º 2 a)-b) (vigor 1900-01-01). Applications from 15 to 30 April 2016, online at IFAP; decided by 30 June 2016. -/
def applicationInWindow (submitted : Date) (online : Bool) : Bool :=
  online && decide ((⟨2016, 4, 15⟩ : Date) ≤ submitted) && decide (submitted ≤ ⟨2016, 4, 30⟩)

/-- Source: Portaria 71/2016 [decreto] art. 4 n.º 2 b) (vigor 1900-01-01). Decision on time. -/
def decisionOnTime (decided : Date) : Bool := decide (decided ≤ ⟨2016, 6, 30⟩)

/-- Source: Portaria 71/2016 [decreto] art. 4 n.º 1 (vigor 1900-01-01). List of potential beneficiaries published within 15 working days of entry into force (last day an input). -/
def beneficiaryListOnTime (fifteenthWorkingDay published : Date) : Bool := decide (published ≤ fifteenthWorkingDay)

/-- Source: Portaria 71/2016 [decreto] art. 4-A (vigor 2017-10-17). Payment request filed by 30 June 2018. -/
def paymentRequestOnTime (filed : Date) : Bool := decide (filed ≤ ⟨2018, 6, 30⟩)

/-- Source: Portaria 71/2016 [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). No minimum parcel area; a grouped application must restructure at least 3 ha (areas in m²). -/
def areaOk (grouped : Bool) (areaToRestructureM2 : Nat) : Bool :=
  !grouped || decide (30000 ≤ areaToRestructureM2)

/-! ## Portaria 288/2016 -/

inductive ServiceGrade | muitoBom | other
  deriving DecidableEq, Repr

/-- Source: Portaria 288/2016 [corpo] art. 2 n.º 1-2 (vigor 1900-01-01). Admission, assessed at the application deadline: secretário de justiça rated Muito Bom; or 15 years of effective service, last rating Muito Bom and a higher degree in one of the listed areas. -/
def courseAdmissible (secretarioJustica : Bool) (lastGrade : ServiceGrade) (yearsAtDeadline : Nat)
    (degreeInListedArea : Bool) : Bool :=
  lastGrade == .muitoBom && (secretarioJustica || (decide (15 ≤ yearsAtDeadline) && degreeInListedArea))

/-- Source: Portaria 288/2016 [corpo] art. 5 n.º 2-3 (vigor 2017-12-13). The director-general may phase the methods for celerity (e.g. urgency or at least 75 admitted), if chosen before the methods start. -/
def phasingAllowed (otherCelerityReason urgent : Bool) (admitted : Nat) (chosenBeforeStart : Bool) : Bool :=
  chosenBeforeStart && (otherCelerityReason || urgent || decide (75 ≤ admitted))

/-- Source: Portaria 288/2016 [corpo] art. 5 n.º 3 (vigor 2017-12-13). A phasing chosen after the call was published must itself be published (DR 2nd series and DGAJ site) with reasons. -/
def phasingNeedsNotice (chosenAfterPublication : Bool) : Bool := chosenAfterPublication

inductive InterviewLevel | elevado | bom | suficiente | reduzido | insuficiente
  deriving DecidableEq, Repr

/-- Source: Portaria 288/2016 [corpo] art. 8 n.º 3 (vigor 2017-12-13). Interview levels and their grades (hundredths of a valor). -/
def interviewGrade : InterviewLevel → Nat
  | .elevado => 2000 | .bom => 1600 | .suficiente => 1200 | .reduzido => 800 | .insuficiente => 400

/-- Source: Portaria 288/2016 [corpo] art. 8 n.º 1 (vigor 2017-12-13). Curricular grade: arithmetic mean of the items (each 0-20 in hundredths), kept exact as (sum, count). -/
def curricularPasses (items : List Nat) : Bool :=
  !items.isEmpty && decide (950 * items.length ≤ items.foldl (· + ·) 0)

/-- Source: Portaria 288/2016 [corpo] art. 8 n.º 4-5 (vigor 2017-12-13). Each method is eliminatory: below 9,5 in one method excludes, and the next method is not applied. -/
def methodPasses (gradeHundredths : Nat) : Bool := decide (950 ≤ gradeHundredths)

/-- Source: Portaria 288/2016 [corpo] art. 8 n.º 4-5 (vigor 2017-12-13). Admitted after both methods. -/
def selectionPasses (curricularItems : List Nat) (interview : Option InterviewLevel) : Bool :=
  curricularPasses curricularItems &&
    match interview with
    | some l => methodPasses (interviewGrade l)
    | none => false

theorem interview_passes_iff (l : InterviewLevel) :
    methodPasses (interviewGrade l) = true ↔ l = .elevado ∨ l = .bom ∨ l = .suficiente := by
  cases l <;> decide

structure Candidate where
  categoryRank : Nat
  careerSeniorityDays : Nat
  categorySeniorityDays : Nat
  ageDays : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 288/2016 [corpo] art. 8 n.º 2 (vigor 2017-12-13). Tie-breakers in turn: higher category, career seniority, category seniority, older age. True if `a` ranks before `b`. -/
def tieBreakBefore (a b : Candidate) : Bool :=
  if a.categoryRank ≠ b.categoryRank then decide (a.categoryRank > b.categoryRank)
  else if a.careerSeniorityDays ≠ b.careerSeniorityDays then decide (a.careerSeniorityDays > b.careerSeniorityDays)
  else if a.categorySeniorityDays ≠ b.categorySeniorityDays then
    decide (a.categorySeniorityDays > b.categorySeniorityDays)
  else decide (a.ageDays > b.ageDays)

theorem tie_break_asymmetric (a b : Candidate) :
    tieBreakBefore a b = true → tieBreakBefore b a = false := by
  unfold tieBreakBefore
  by_cases h1 : a.categoryRank = b.categoryRank <;>
  by_cases h2 : a.careerSeniorityDays = b.careerSeniorityDays <;>
  by_cases h3 : a.categorySeniorityDays = b.categorySeniorityDays <;>
  simp_all [eq_comm] <;> omega

/-- Source: Portaria 288/2016 [corpo] art. 11 n.º 1 (vigor 2017-12-13). Unjustified withdrawal: indemnity equal to the course expenses and bar from the next procedure for the same course. -/
def withdrawalConsequence (unjustified : Bool) (courseExpenses : Cents) : Cents × Bool :=
  if unjustified then (courseExpenses, true) else (0, false)

/-- Source: Portaria 288/2016 [corpo] art. 11 n.º 2 (vigor 2017-12-13). A course graduate may be appointed administrador judiciário (any comarca) within three years of approval. -/
def appointmentWindowOk (approval appointment : Date) : Bool :=
  decide (approval ≤ appointment) && decide (appointment ≤ addYears approval 3)

/-! ## Portaria 287/2016 -/

/-- Source: Portaria 287/2016 [corpo] art. 2 n.º 1 (vigor 2018-06-01). State reimbursement rate (milli-percent) of the PVP of reimbursed medicines: 100 % for current and future pensioners who contributed up to 1984 to the Lanifícios special fund; otherwise the general regime (input). -/
def lanificiosReimbursementRate (contributedToLanificiosFundUntil1984 : Bool) (generalRate : Rate) : Rate :=
  if contributedToLanificiosFundUntil1984 then 100000 else generalRate

/-- Source: Portaria 287/2016 [corpo] art. 2 n.º 1 (vigor 2018-06-01). The beneficiary pays nothing on a reimbursed medicine. -/
theorem lanificios_pays_nothing (pvp : Cents) (g : Rate) :
    scaled pvp 100000 - scaled pvp (lanificiosReimbursementRate true g) = 0 := by
  simp [lanificiosReimbursementRate]

/-! ## Portaria 147/2016 -/

/-- Source: Portaria 147/2016 [decreto] art. 2 n.º 5 (vigor 2022-01-01). RRH proposals concluded and submitted within 180 days of publication of the despacho creating the technical group. -/
def proposalOnTime (despachoPublished submitted : Date) : Bool :=
  decide (submitted ≤ despachoPublished.addDays 180)

/-- Source: Portaria 147/2016 [decreto] art. 2 n.º 6 (vigor 2022-01-01). Public consultation on the SNS portal for 30 working days (end computed outside, given holidays). -/
def consultationLongEnough (workingDaysOpen : Nat) : Bool := decide (30 ≤ workingDaysOpen)

/-- Source: Portaria 147/2016 [decreto] art. 2 n.º 9-10 (vigor 2022-01-01). RRH are revised every five years from approval; earlier when the fit of services to needs justifies it. -/
def revisionPermitted (approval revision : Date) (justifiedByNeeds : Bool) : Bool :=
  decide (approval ≤ revision) && (justifiedByNeeds || decide (addYears approval 5 ≤ revision))

/-- Source: Portaria 147/2016 [decreto] art. 2 n.º 9 (vigor 2022-01-01). Revision due date. -/
def revisionDue (approval : Date) : Date := addYears approval 5

/-! ## Portaria 37/2016 -/

inductive Health2016 | acss | addictions | dgsHiv | dgsMental | dgsOnco | dgsTobacco | dgsDiabetes
  | dgsCardio | dgsResp | dgsInfection | dgsNutrition
  deriving DecidableEq, Repr

/-- Source: Portaria 37/2016 [corpo] art. 2 (vigor 2016-07-19). Share (milli-percent) of the social games net results allocated to the Ministry of Health in 2016. -/
def share2016 : Health2016 → Rate
  | .acss => 55000 | .addictions => 28000 | .dgsHiv => 8000 | .dgsMental => 3500 | .dgsOnco => 1000
  | .dgsTobacco => 1000 | .dgsDiabetes => 1000 | .dgsCardio => 500 | .dgsResp => 500
  | .dgsInfection => 500 | .dgsNutrition => 1000

/-- Source: Portaria 37/2016 [corpo] art. 2 c) (vigor 2016-07-19). DGS total. -/
def dgsShare2016 : Rate := 17000

def dgsAreas : List Health2016 :=
  [.dgsHiv, .dgsMental, .dgsOnco, .dgsTobacco, .dgsDiabetes, .dgsCardio, .dgsResp, .dgsInfection, .dgsNutrition]

/-- The nine DGS sub-shares add up exactly to the 17 % of c), and the whole split to 100 %. -/
theorem split_2016_consistent :
    (dgsAreas.map share2016).foldl (· + ·) 0 = dgsShare2016 ∧
    share2016 .acss + share2016 .addictions + dgsShare2016 = 100000 := by decide

/-! ## Portaria 148-A/2016 -/

inductive TobaccoKind | cigarettes | rollYourOwn | cigarillos | cigars | pipe | waterPipe | other
  | eCigaretteLiquid
  deriving DecidableEq, Repr

inductive IngredientRole | additiveNotFlavour | nonAdditive | flavour
  deriving DecidableEq, Repr

/-- Source: Portaria 148-A/2016 [decreto] art. 6 n.º 2 a)-e) (vigor 1900-01-01). Information that cannot be treated as confidential (share of unit weight / final liquid in milli-percent): non-flavour additives always; non-additive ingredients above 0,5 %; individual flavours above 0,1 % in cigarettes and roll-your-own, above 0,5 % in other tobacco products; e-liquid ingredients above 0,1 %. -/
def notConfidential (k : TobaccoKind) (r : IngredientRole) (share : Rate) : Bool :=
  match k, r with
  | .eCigaretteLiquid, _ => decide (100 < share)
  | _, .additiveNotFlavour => true
  | _, .nonAdditive => decide (500 < share)
  | .cigarettes, .flavour | .rollYourOwn, .flavour => decide (100 < share)
  | _, .flavour => decide (500 < share)

/-- Source: Portaria 148-A/2016 [decreto] art. 7 n.º 1-3 (vigor 2016-10-25). Fixed annual fee (cents, before inflation indexation): 2500/2000/2000/1000/1000/1000/250 € for tobacco, 1000 € for e-cigarettes and refills; halved when fewer than 10 notifiable products are placed on the market in the year. -/
def annualFee (k : TobaccoKind) (productsInYear : Nat) : Cents :=
  let base : Cents := match k with
    | .cigarettes => 250000 | .rollYourOwn => 200000 | .cigarillos => 200000 | .cigars => 100000
    | .pipe => 100000 | .waterPipe => 100000 | .other => 25000 | .eCigaretteLiquid => 100000
  if productsInYear < 10 then base / 2 else base

/-- Source: Portaria 148-A/2016 [decreto] art. 7 n.º 6 (vigor 2016-10-25). Automatic update by the INE inflation coefficient (milli-percent, parameter). -/
def indexedFeeScaled (fee : Cents) (inflationCoefficient : Rate) : Int := scaled fee inflationCoefficient

/-- Source: Portaria 148-A/2016 [decreto] art. 7 n.º 5 (vigor 2016-10-25). Non-payment of the fee counts as not submitting the information. -/
def informationDeemedSubmitted (submitted feePaid : Bool) : Bool := submitted && feePaid

/-- Halving keeps the fee exact in cents for every category. -/
theorem halved_fee_exact (k : TobaccoKind) : 2 * annualFee k 0 = annualFee k 10 := by
  cases k <;> decide

/-! ## Portaria 154/2016 -/

/-- Source: Portaria 154/2016 [corpo] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 2016-05-27). -/
def entryIntoForce : Date := (⟨2016, 5, 27⟩ : Date).addDays 30

/-- Source: Portaria 154/2016 [corpo] art. 2 n.º 1, 7 (vigor 1900-01-01). Notified prices may apply to prescription-only medicines not reimbursed or not reimbursable, never to parallel imports. -/
def notifiedRegimeApplicable (prescriptionOnly reimbursed parallelImport : Bool) : Bool :=
  prescriptionOnly && !reimbursed && !parallelImport

/-- Source: Portaria 154/2016 [corpo] art. 2 n.º 3 (vigor 1900-01-01). The notified PVP takes effect
on the first day of the «mês seguinte», read as the month after the communication, which must be at
least 20 days earlier. -/
def notifiedEffectDate (communication : Date) : Date := dayOfNextMonth communication 1

/-- Source: Portaria 154/2016 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Minimum 20-day notice before the effect date. -/
def noticeOk (communication : Date) : Bool :=
  decide (communication.addDays 20 ≤ notifiedEffectDate communication)

/-- Source: Portaria 154/2016 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Last day for an INFARMED opposition (30 days from the communication). -/
def oppositionDeadline (communication : Date) : Date := communication.addDays 30

/-- Source: Portaria 154/2016 [corpo] art. 2 n.º 4-6 (vigor 1900-01-01). Applicable PVP: the notified one, unless INFARMED opposed within 30 days for deviation from the art. 4 variation (then the approved maximum stays); silence for 30 days is tacit acceptance. -/
def applicablePvp (maxPvp notifiedPvp : Cents) (communication : Date) (opposition : Option Date) : Cents :=
  match opposition with
  | some o => if o ≤ oppositionDeadline communication then maxPvp else notifiedPvp
  | none => notifiedPvp

/-- Finding (depends on the reading): if «mês seguinte» is the month after the communication, for a
month of length `L` (≤ 31) and communication on day `d ≥ 2` the effect comes `L - d + 1` days later,
never after the last day INFARMED has to oppose (30 days). There is no defect if it is the month
after the tacit acceptance. -/
theorem effect_before_opposition_deadline (L d : Nat) (hL : L ≤ 31) (hd : 2 ≤ d) (hdL : d ≤ L) :
    L - d + 1 ≤ 30 := by omega

/-- Finding (depends on the reading, as the previous one): communicated 5 March 2025 (27 days'
notice), the price is in force from 1 April 2025, while INFARMED may still oppose until 4 April
2025. -/
theorem notified_price_in_force_before_tacit_acceptance :
    noticeOk ⟨2025, 3, 5⟩ = true ∧
    notifiedEffectDate ⟨2025, 3, 5⟩ < oppositionDeadline ⟨2025, 3, 5⟩ ∧
    applicablePvp 1000 1100 ⟨2025, 3, 5⟩ (some ⟨2025, 4, 3⟩) = 1000 := by decide

/-- Source: Portaria 154/2016 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Annual additional variation allowed: at most 10 % of the maximum PVP in force, capped at 2,50 € per year. -/
def maxVariation (maxPvp : Cents) : Cents := min (maxPvp / 10) 250

/-- Source: Portaria 154/2016 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Variation within limits. -/
def variationOk (maxPvp variation : Cents) : Bool := decide (10 * variation ≤ maxPvp) && decide (variation ≤ 250)

/-- The 2,50 € ceiling is what binds exactly when the maximum PVP is at least 25 €. -/
theorem variation_cap_binds_above_25 (p : Cents) : maxVariation p = 250 ↔ 2500 ≤ p := by
  unfold maxVariation Cents at *
  rw [Int.min_def]
  split <;> constructor <;> intro <;> omega

/-- Source: Portaria 154/2016 [corpo] art. 5 (vigor 1900-01-01). Distribution margins on the additional variation (excluding VAT): pharmacies 20 %, wholesalers 8 % (10⁻⁵ cent). -/
def marginOnVariationScaled (variation : Cents) (pharmacy : Bool) : Int :=
  scaled variation (if pharmacy then 20000 else 8000)

/-- Source: Portaria 154/2016 [corpo] art. 6-A n.º 1-2 (vigor 2016-11-16). Stock marked with the old price on the eve of the new price may be sold at it for 30 days (wholesalers) or 60 days (pharmacies) from the new price's entry into force. -/
def oldPriceSaleAllowed (pharmacy : Bool) (newPriceStart sale : Date) : Bool :=
  decide (sale < newPriceStart) || decide (sale ≤ newPriceStart.addDays (if pharmacy then 60 else 30))

end Law.Acts.Varios.P2029
