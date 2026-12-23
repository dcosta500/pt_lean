import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2026: Portaria 1092/2000 (agro-research projects, AGRO), Portaria 632/2001 (irrigation, COTR),
# Portaria 1215/2002 (rural electrification, AGRIS), Portaria 313/2004 (SCML games mediators),
# Portaria 586/2004 (holiday camps: rooms), Portaria 1386/2004 (legal-aid fees: trainees)

## Articles formalized
* Portaria 1092/2000 [anexo] art. 4 (access conditions, maximum duration 3 years), art. 6 (non-repayable aid 75 %,
  increasable up to 100 % by the call), art. 13 (contract within 60 days of approval; optional guarantees).
* Portaria 632/2001 [anexo] arts. 6 and 10 (aid 100 % of eligible expenses), art. 11 (eligible expenses: vehicles only
  if indispensable, leased and at most 20 % of the maximum eligible for infrastructure and equipment; no pay of public
  administration staff; COTR running costs up to 10 % of the total), art. 15 (aid 100 % / 50 % / 75 %), art. 16
  (eligible expenses of chapter III secção II: infrastructure only for experimental units or the information system;
  vehicles as in art. 11; general expenses up to 10 %), art. 22 (contract within 30 days of notification), art. 25
  (execution must start within 1 year of the contract; extension of the conclusion period).
* Portaria 1215/2002 [anexo] art. 6 (aid 100 %), art. 7 (eligible expenses; EDP internal costs up to 10 % of the other
  eligible expenses; only expenses after the application, studies also in the 6 months before), art. 13 (contract
  within 30 days of the communication), art. 14 (obligations; keep the holding 5 years from the contract), art. 15
  (start 6 months, conclusion 1 year after the contract; extension), art. 16 (first instalment only after 25 % of the
  eligible investment; last payment for art. 3 applicants conditioned on three documents; contractual advances).
* Portaria 313/2004 [anexo] art. 3 (mediator requirements; no criminal record for offences in the last 2 years;
  extra requirements for internet assistance), art. 6 (identification of prize winners from 2 000 € to below 5 000 €),
  art. 7 (communications 30 consecutive days ahead or within 2 days after; closure for more than 2 consecutive days
  needs authorisation), art. 8 (remuneration tables sent at least 10 days before application), art. 9 (suspension at
  most 6 months, extendable while other bodies must act; effects from communication; suspended mediators may not
  register bets), art. 10 (grounds for extinction, grave behaviours, 15 days' notice for discretionary extinction).
* Portaria 586/2004 [corpo] art. 12 (rooms: at most 12 children up to 12 years, 8 above; 2,50 / 3,50 m² each).
* Portaria 1386/2004 [decreto] art. 2 (fees per annexed table; trainees two thirds).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`, 1 % = 1000). Areas in hundredths of m².
* Day periods counted as calendar days (`Date.addDays`); months and years on the calendar (same day number).
* «Ser majoradas até 100 %» (P1092 art. 6): the rate fixed by the call is an input, valid when in [75 %, 100 %].
* P632 art. 11 n.º 2 / art. 16 n.º 4 «só são elegíveis ... desde que ... não excedam 20 %» read as all-or-nothing
  (vehicles above the limit are not eligible at all), unlike n.º 4 / n.º 5 «apenas são elegíveis até ao limite de
  10 %», read as a cap. `vehicles_cliff` shows the cliff. The 10 % is of the *total* eligible, which includes the
  capped item itself: the largest admissible amount is a ninth of the other eligible expenses
  (`cotrCap_tenth_of_total`, `cotrCap_maximal`). Community-law limits are a `Bool` input.
* P632 art. 15: a) is applied first (a business association in partnership with the COTR gets 100 %); the text
  does not rank a) and b) for that case (`art15_overlap`), a note, not a finding: a) names partnerships expressly.
* P632 art. 22 / P1215 art. 13: the period runs from the notification to both the applicant and the IFADAP, read as
  from the later of the two.
* P632 art. 25 n.º 2 allows extending the period «para a conclusão das obras», but art. 25 fixes no conclusion
  period (only the approved calendar); modelled as a discretionary extension of the approved conclusion date. Note.
* P1215 art. 7 n.º 3 «nos seis meses anteriores»: anterior to the application (the only reference date in the
  sentence).
* P313 art. 3 n.º 1 d): an offence disqualifies when committed less than 2 calendar years before the assessment date.
* P313 art. 7 n.º 3: foreseeable events must be communicated at least 30 consecutive days ahead; unforeseeable ones
  within 2 days after. The closure trigger «mais de dois dias consecutivos» is the same threshold as the grave
  behaviour in art. 10 n.º 2 e) (`closure_thresholds_agree`).
* P313 art. 9 n.º 6 / n.º 7: n.º 7 is read as an absolute ban that a written authorisation under n.º 6 cannot lift
  (`suspended_never_registers`).
* P313 art. 10 n.º 1 g) and n.º 2 g) repeat the same ground (failure to meet commercial targets): a redundancy, note.
  N.º 1 makes the mediator's own initiative also depend on the listed situations; read as written (note only).
* P313 art. 6 n.º 1 g): prizes of 5 000 € or more fall outside the mediator's identification duty (paid under other
  rules not in this batch); not a finding.
* P586 art. 12 c): the text does not say which limit applies to a room mixing children up to 12 and above; such rooms
  are given the stricter older-group limits (an assumption, note).
* P1386 art. 2 n.º 2: two thirds kept exact, in thirds of a cent. The annexed table itself is outside this article.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
* P1092 art. 4 n.º 2 (powers of the project head), P632 art. 25 n.º 2 and P1215 art. 15 n.º 3 grounds for extension
  (judgment inputs), P313 art. 6 n.º 2-6 and art. 7 n.º 1-2, 5-11 (duties without a decidable condition, kept as
  documentation only), P313 art. 10 n.º 5-7, 9 (procedure / discretion).
-/

namespace Law.Acts.Varios.P2026

open Law
open Law.Prazos (mesesAntes)

/-- Same day number `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Same calendar day `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-! ## Portaria 1092/2000 -/

/-- Source: Portaria 1092/2000 [anexo] art. 4 n.º 1 (vigor 2002-03-20). Access conditions: integrated programming, demonstration component, thematic area of the call, project head linked to a beneficiary, and duration of at most three years (36 months); other call conditions are an input. -/
def p1092Access (integrated demonstration thematicArea headLinked otherCallConditions : Bool)
    (durationMonths : Nat) : Bool :=
  integrated && demonstration && thematicArea && headLinked && otherCallConditions && durationMonths ≤ 36

/-- Source: Portaria 1092/2000 [anexo] art. 6 (vigor 1900-01-01). Aid rate fixed by the call: 75 % of eligible expenses, increasable up to 100 %. -/
def p1092RateValid (r : Rate) : Bool := 75000 ≤ r && r ≤ 100000

/-- Source: Portaria 1092/2000 [anexo] art. 6 (vigor 1900-01-01). Non-repayable aid, in 10⁻⁵ cent: eligible expenses times the call's rate (75 % when the call sets no increase). -/
def p1092Aid (eligible : Cents) (callRate : Option Rate) : Int :=
  match callRate with
  | some r => if p1092RateValid r then scaled eligible r else scaled eligible 75000
  | none => scaled eligible 75000

theorem p1092Aid_bounds (e : Cents) (r : Option Rate) (he : 0 ≤ e) :
    scaled e 75000 ≤ p1092Aid e r ∧ p1092Aid e r ≤ scaled e 100000 := by
  unfold p1092Aid p1092RateValid scaled
  unfold Cents at *
  cases r with
  | none => constructor <;> simp only [] <;> omega
  | some r =>
    simp only []
    split
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      constructor
      · exact Int.mul_le_mul_of_nonneg_left h.1 he
      · exact Int.mul_le_mul_of_nonneg_left h.2 he
    · constructor <;> omega

/-- Source: Portaria 1092/2000 [anexo] art. 13 (vigor 1900-01-01). n.º 1 the aid contract is concluded within 60 days of approval of the application; n.º 2 guarantees may be required (input, no condition). -/
def p1092ContractOnTime (approval contract : Date) : Bool :=
  decide (approval ≤ contract) && decide (contract ≤ approval.addDays 60)

/-! ## Portaria 632/2001 -/

/-- Source: Portaria 632/2001 [anexo] art. 6 (vigor 1900-01-01). Chapter II aid: non-repayable, 100 % of eligible expenses. -/
def p632AidChII (eligible : Cents) : Cents := eligible

/-- Source: Portaria 632/2001 [anexo] art. 10 (vigor 1900-01-01). Chapter III secção I aid: non-repayable, 100 % of eligible expenses. -/
def p632AidChIIIs1 (eligible : Cents) : Cents := eligible

/-- Vehicle expenses (P632 art. 11 n.º 2 / art. 16 n.º 4): eligible in full only when indispensable, under leasing
and not above 20 % of the maximum eligible for infrastructure and equipment; otherwise nothing. -/
def vehiclesEligible (vehicles maxInfraEligible : Cents) (indispensable leasing : Bool) : Cents :=
  if indispensable && leasing && decide (5 * vehicles ≤ maxInfraEligible) then vehicles else 0

/-- Largest amount `c'` of a capped item with `c' ≤ 10 % (others + c')`, i.e. `9 c' ≤ others`, in whole cents. -/
def tenthOfTotalCap (item others : Cents) : Cents := min item (others / 9)

theorem cotrCap_tenth_of_total (c o : Cents) :
    10 * tenthOfTotalCap c o ≤ o + tenthOfTotalCap c o := by
  unfold tenthOfTotalCap; unfold Cents at *; omega

theorem cotrCap_maximal (c o : Cents) (hc : tenthOfTotalCap c o < c) :
    10 * (tenthOfTotalCap c o + 1) > o + (tenthOfTotalCap c o + 1) := by
  unfold tenthOfTotalCap at *; unfold Cents at *; omega

/-- Expense items of P632 chapter III secção I (art. 11 n.º 1 a)-e)). `publicAdminPay` is the part of `staff` paid to
public administration personnel. -/
structure P632Exp11 where
  studies : Cents
  infra : Cents
  vehicles : Cents
  staff : Cents
  staffContractedForProject : Bool
  publicAdminPay : Cents
  travelInCooperation : Cents
  cotrRunning : Cents

/-- Source: Portaria 632/2001 [anexo] art. 11 (vigor 1900-01-01). Total eligible: n.º 1 items; n.º 2 vehicles all-or-nothing (indispensable, leasing, ≤ 20 % of the maximum eligible for infrastructure and equipment); n.º 3 pay of public administration staff excluded; n.º 4 COTR running costs up to 10 % of the total eligible and within Community limits (input). -/
def p632Eligible11 (x : P632Exp11) (maxInfraEligible : Cents) (vehIndispensable vehLeasing withinEU : Bool) :
    Cents :=
  let staff := if x.staffContractedForProject then x.staff - x.publicAdminPay else 0
  let others := x.studies + x.infra + vehiclesEligible x.vehicles maxInfraEligible vehIndispensable vehLeasing
    + staff + x.travelInCooperation
  others + (if withinEU then tenthOfTotalCap x.cotrRunning others else 0)

/-- The vehicle cliff: at exactly 20 % the vehicles count in full, one cent more and they count for nothing. -/
theorem vehicles_cliff :
    vehiclesEligible 200000 1000000 true true = 200000 ∧
    vehiclesEligible 200001 1000000 true true = 0 := by decide

/-- Source: Portaria 632/2001 [anexo] art. 15 (vigor 2002-09-01). Chapter III secção II aid rate: a) 100 % for projects of the COTR or in partnership with it; b) 50 % for business associations of agricultural production, processing and marketing; c) 75 % otherwise. -/
def p632Rate15 (byOrWithCotr businessAssociation : Bool) : Rate :=
  if byOrWithCotr then 100000 else if businessAssociation then 50000 else 75000

/-- Alternative ranking (b before a) for the overlap case: the text does not say which prevails. -/
def p632Rate15bFirst (byOrWithCotr businessAssociation : Bool) : Rate :=
  if businessAssociation then 50000 else if byOrWithCotr then 100000 else 75000

theorem art15_overlap (a b : Bool) :
    p632Rate15 a b ≠ p632Rate15bFirst a b ↔ (a = true ∧ b = true) := by
  cases a <;> cases b <;> decide

/-- Expense items of P632 chapter III secção II (art. 16 n.º 1 a)-g)). -/
structure P632Exp16 where
  studies : Cents
  infra : Cents
  vehicles : Cents
  staff : Cents
  staffContractedForProject : Bool
  publicAdminPay : Cents
  travel : Cents
  general : Cents
  materials : Cents
  demonstration : Cents

/-- Source: Portaria 632/2001 [anexo] art. 16 (vigor 2002-09-01). Total eligible: n.º 2 infrastructure and equipment only when tied to experimental units or the information system and indispensable; n.º 3 public administration pay excluded; n.º 4 vehicles as in art. 11 n.º 2 (all-or-nothing, 20 %); n.º 5 general expenses up to 10 % of the total eligible and within Community limits (input). -/
def p632Eligible16 (x : P632Exp16) (infraTiedAndIndispensable : Bool) (maxInfraEligible : Cents)
    (vehIndispensable vehLeasing withinEU : Bool) : Cents :=
  let infra := if infraTiedAndIndispensable then x.infra else 0
  let veh := if infraTiedAndIndispensable then
    vehiclesEligible x.vehicles maxInfraEligible vehIndispensable vehLeasing else 0
  let staff := if x.staffContractedForProject then x.staff - x.publicAdminPay else 0
  let others := x.studies + infra + veh + staff + x.travel + x.materials + x.demonstration
  others + (if withinEU then tenthOfTotalCap x.general others else 0)

/-- Source: Portaria 632/2001 [anexo] art. 22 (vigor 1900-01-01). n.º 2 contract within 30 days of the notification of the approval to the applicant and to the IFADAP (from the later of the two); n.º 3 guarantees optional. -/
def p632ContractOnTime (notifApplicant notifIfadap contract : Date) : Bool :=
  let start := later notifApplicant notifIfadap
  decide (start ≤ contract) && decide (contract ≤ start.addDays 30)

/-- Source: Portaria 632/2001 [anexo] art. 25 (vigor 1900-01-01). n.º 1 physical execution must start within one year of signing the aid contract; n.º 2 the manager may extend the conclusion period when justified and delays are not directly imputable to the beneficiary (inputs). -/
def p632StartOnTime (contract physicalStart : Date) : Bool :=
  decide (physicalStart ≤ addYears contract 1)

/-- Source: Portaria 632/2001 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Extension of the conclusion period: exceptional, justified, delays not directly imputable to the beneficiary. -/
def p632ExtensionPossible (justified delayImputableToBeneficiary : Bool) : Bool :=
  justified && !delayImputableToBeneficiary

/-! ## Portaria 1215/2002 -/

/-- Source: Portaria 1215/2002 [anexo] art. 6 (vigor 1900-01-01). Aid: non-repayable, 100 % of eligible expenses. -/
def p1215Aid (eligible : Cents) : Cents := eligible

inductive P1215Item | studies | networks | substations | supervision
  deriving DecidableEq, Repr

/-- Source: Portaria 1215/2002 [anexo] art. 7 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Only expenses made after the application are eligible,
except studies and projects (n.º 1 a)), also eligible in the six months before. -/
def p1215TimingEligible (k : P1215Item) (application spent : Date) : Bool :=
  decide (application < spent) || (k == .studies && decide (mesesAntes application 6 ≤ spent))

/-- Source: Portaria 1215/2002 [anexo] art. 7 (vigor 1900-01-01). Total eligible: n.º 1 items (timing per n.º 3 applied upstream); n.º 2 for EDP applications, internal costs up to 10 % of the other eligible expenses and within Community limits (input). -/
def p1215Eligible (others internal : Cents) (byEDP withinEU : Bool) : Cents :=
  others + (if byEDP && withinEU then min internal (others / 10) else 0)

theorem p1215_internal_cap (o i : Cents) (b w : Bool) (ho : 0 ≤ o) :
    10 * (p1215Eligible o i b w - o) ≤ o := by
  unfold p1215Eligible; unfold Cents at *; split <;> omega

/-- For an application of 31 August, the window of the studies opens on 28 February. -/
theorem p1215_study_window :
    p1215TimingEligible .studies ⟨2003, 6, 1⟩ ⟨2002, 12, 1⟩ = true ∧
    p1215TimingEligible .networks ⟨2003, 6, 1⟩ ⟨2002, 12, 1⟩ = false ∧
    p1215TimingEligible .studies ⟨2003, 6, 1⟩ ⟨2002, 11, 30⟩ = false ∧
    p1215TimingEligible .studies ⟨2003, 8, 31⟩ ⟨2003, 2, 28⟩ = true ∧
    p1215TimingEligible .studies ⟨2003, 8, 31⟩ ⟨2003, 2, 27⟩ = false := by decide

/-- Source: Portaria 1215/2002 [anexo] art. 13 (vigor 2003-09-28). Contract within 30 days of the communication of the approval to the applicant and to the IFADAP (from the later of the two). -/
def p1215ContractOnTime (commApplicant commIfadap contract : Date) : Bool :=
  let start := later commApplicant commIfadap
  decide (start ≤ contract) && decide (contract ≤ start.addDays 30)

/-- Source: Portaria 1215/2002 [anexo] art. 14 (vigor 1900-01-01). n.º 1 execute per the approved project; n.º 2 art. 3 applicants also: a) hand the work to EDP Distribuição, b) do EDP's additional works at own cost, c) keep the holding or unit at least five years from the contract. -/
def p1215ObligationsMet (asApproved : Bool) (underArt3 handedToEDP extraWorksDone : Bool)
    (contract keptUntil : Date) : Bool :=
  asApproved && (!underArt3 || (handedToEDP && extraWorksDone && decide (addYears contract 5 ≤ keptUntil)))

/-- Source: Portaria 1215/2002 [anexo] art. 15 (vigor 2006-01-24). n.º 2 works start within six months and are concluded within one year of the aid contract; n.º 3 the AGRIS coordinator may extend them in justified cases (extension dates as inputs). -/
def p1215WorksOnTime (contract start finish : Date) (extStart extFinish : Option Date) : Bool :=
  decide (start ≤ (extStart.getD (addMonths contract 6))) &&
  decide (finish ≤ (extFinish.getD (addMonths contract 12)))

theorem p1215_start_before_finish (t : Date) :
    addMonths t 6 < addMonths t 12 := by
  show (addMonths t 6).key < (addMonths t 12).key
  unfold addMonths Date.key; simp only []
  omega

/-- Source: Portaria 1215/2002 [anexo] art. 16 (vigor 2003-09-28). n.º 3 first instalment only after at least 25 % of the eligible investment is realised (n.º 5 contractual advances are a separate mechanism, input); n.º 4 for art. 3 applicants the last payment needs the DGE approval report, EDP's receipt and the operating contract. -/
def p1215PaymentAllowed (isFirst isLast underArt3 : Bool) (realised eligible : Cents) (contractualAdvance : Bool)
    (dgeReport edpReceipt operatingContract : Bool) : Bool :=
  (!isFirst || contractualAdvance || decide (4 * realised ≥ eligible)) &&
  (!(isLast && underArt3) || (dgeReport && edpReceipt && operatingContract))

/-! ## Portaria 313/2004 -/

/-- Source: Portaria 313/2004 [anexo] art. 3 (vigor 2022-01-20). n.º 1 minimum requirements: a) establishment open to the public, b) good repute, c) no tax / social security debts, d) no criminal record for an offence committed in the last two years, e)-j) bank account, bond, insurance, staff, separate telephone, organisation; n.º 2 internet assistance also needs fixed IP and e-mail, a dedicated computer and the specified printer. -/
def p313Requirements (openToPublic repute noDebts : Bool) (offences : List Date) (assessment : Date)
    (bankAccount bond insurance staff phone organisation : Bool)
    (internetAssistance fixedIpEmail dedicatedComputer printer : Bool) : Bool :=
  openToPublic && repute && noDebts && offences.all (fun o => decide (addYears o 2 ≤ assessment)) &&
  bankAccount && bond && insurance && staff && phone && organisation &&
  (!internetAssistance || (fixedIpEmail && dedicatedComputer && printer))

/-- Source: Portaria 313/2004 [anexo] art. 6 n.º 1 g) (vigor 2022-01-20). The mediator collects and checks the identity of winners of prizes of 2 000 € or more and below 5 000 €. -/
def p313MustIdentify (prize : Cents) : Bool := 200000 ≤ prize && prize < 500000

inductive P313Event | statutesOrManagement | insolvency | changeOfTrade | changeOfHolder | closure (days : Nat)
  deriving DecidableEq, Repr

/-- Whether an event triggers the communication duty of art. 7 n.º 3 (closure only beyond two consecutive days). -/
def p313Reportable : P313Event → Bool
  | .closure d => 2 < d
  | _ => true

/-- Source: Portaria 313/2004 [anexo] art. 7 n.º 3 (vigor 2022-01-20). Written communication to DJSCML at least 30 consecutive days ahead when foreseeable, otherwise within 2 days after the event; a) statutes / management, b) insolvency, c) change of trade, d) change of holder or operator, e) closure for more than two consecutive days (which n.º 4 also subjects to authorisation). -/
def p313CommunicationOnTime (e : P313Event) (foreseeable : Bool) (event comm : Date) : Bool :=
  !p313Reportable e ||
    (if foreseeable then decide (comm.addDays 30 ≤ event)
     else decide (comm ≤ event.addDays 2))

/-- Source: Portaria 313/2004 [anexo] art. 7 n.º 4 (vigor 2022-01-20). A closure for more than two consecutive days needs DJSCML authorisation. -/
def p313ClosureNeedsAuthorisation (days : Nat) : Bool := 2 < days

/-- Source: Portaria 313/2004 [anexo] art. 8 (vigor 2022-01-20). n.º 1-2 the mediator is paid by the players a percentage of the stake per the DJSCML tables, which apply only if public and sent at least 10 days before the date of application. -/
def p313TableApplicable (sent application : Date) (published : Bool) : Bool :=
  published && decide (sent.addDays 10 ≤ application)

/-- Source: Portaria 313/2004 [anexo] art. 9 n.º 1 and n.º 4 (vigor 2022-01-20). Suspension for at most six months, graded by gravity; extendable while the decision depends on acts of other bodies (judicial, police, inspection) until they are done. -/
def p313SuspensionLawful (months : Nat) (dependsOnOtherBodies : Bool) : Bool :=
  months ≤ 6 || dependsOnOtherBodies

/-- Source: Portaria 313/2004 [anexo] art. 9 n.º 2 (vigor 2022-01-20). The suspension takes effect from its communication to the mediator or, if absent, to whoever runs the mediation at the establishment (n.º 3: in doubt, whoever holds the SCML terminal). -/
def p313SuspensionInEffect (communication d : Date) : Bool := decide (communication ≤ d)

inductive P313Act | registerBets | sellOtherGames | otherAct
  deriving DecidableEq, Repr

/-- Source: Portaria 313/2004 [anexo] art. 9 n.º 6 and n.º 7 (vigor 2022-01-20). A suspended mediator may only do acts expressly authorised in writing, and never register bets or sell other games. -/
def p313SuspendedMay (a : P313Act) (authorisedInWriting : Bool) : Bool :=
  match a with
  | .registerBets | .sellOtherGames => false
  | .otherAct => authorisedInWriting

theorem suspended_never_registers (w : Bool) :
    p313SuspendedMay .registerBets w = false ∧ p313SuspendedMay .sellOtherGames w = false := by
  cases w <;> decide

/-- Grave behaviours listed in art. 10 n.º 2 a)-j) and n.º 3. -/
inductive P313Grave
  | lateDeposit | overcharge | lotteryPriceOffFace | refusesGuaranteeTopUp
  | unauthorisedClosure (days : Nat) | noCooperation | missedTargets | unauthorisedChange
  | noIdentification | extraCharge | harmToThirdParties
  deriving DecidableEq, Repr

/-- Source: Portaria 313/2004 [anexo] art. 10 n.º 2 and n.º 3 (vigor 2022-01-20). Behaviours deemed grave; temporary closure only when beyond two consecutive days without prior authorisation (e)). -/
def p313IsGrave (g : P313Grave) (authorised : Bool) : Bool :=
  match g with
  | .unauthorisedClosure d => 2 < d && !authorised
  | _ => true

/-- Source: Portaria 313/2004 [anexo] art. 10 n.º 1 (vigor 2022-01-20). Extinction by the mediator or DJSCML when one of a)-g) occurs: a) grave or repeated breach or gross negligence, b) unauthorised changes of the premises, c) illicit use, d) selling similar games, e) conviction / harm to reputation, f) death, incapacity, insolvency or cessation, g) missed commercial targets. -/
def p313ExtinctionGround (graveBreach repeatedBreach grossNegligence unauthorisedChange illicitUse similarGames
    convictionOrHarm deathIncapacityInsolvency missedTargets : Bool) : Bool :=
  graveBreach || repeatedBreach || grossNegligence || unauthorisedChange || illicitUse || similarGames ||
  convictionOrHarm || deathIncapacityInsolvency || missedTargets

/-- Source: Portaria 313/2004 [anexo] art. 10 n.º 8 (vigor 2022-01-20). Discretionary extinction for commercial, moral or social reasons, with 15 days' prior notice and no compensation; n.º 4 cessation for the lotteries takes effect from its communication. -/
def p313DiscretionaryExtinctionEffective (justified : Bool) (notice effective : Date) : Bool :=
  justified && decide (notice.addDays 15 ≤ effective)

/-- The closure that must be communicated and authorised (art. 7 n.º 3 e), n.º 4) is exactly the closure that is
grave when unauthorised (art. 10 n.º 2 e)). -/
theorem closure_thresholds_agree (d : Nat) :
    p313Reportable (.closure d) = p313ClosureNeedsAuthorisation d ∧
    p313IsGrave (.unauthorisedClosure d) false = p313ClosureNeedsAuthorisation d := by
  simp [p313Reportable, p313ClosureNeedsAuthorisation, p313IsGrave]

/-! ## Portaria 586/2004 -/

/-- Source: Portaria 586/2004 [corpo] art. 12 (vigor 1900-01-01). Room for participants: a) separated by sex, individual beds or bunks and lockers, b) safe furniture (inputs); c) at most 12 children up to 12 years (2,50 m² each) or 8 above 12 (3,50 m² each). Area in hundredths of m²; a room with any participant over 12 gets the older-group limits (assumption). -/
def p586RoomOk (separatedBySex bedsLockers safeFurniture : Bool) (ages : List Nat) (area : Nat) : Bool :=
  let older := ages.any (fun a => 12 < a)
  let cap := if older then 8 else 12
  let per := if older then 350 else 250
  separatedBySex && bedsLockers && safeFurniture && ages.length ≤ cap && ages.length * per ≤ area

/-- A full room of younger children needs 30 m², a full room of older ones 28 m²: the smaller cap for older
participants more than offsets their larger per-head area. -/
theorem p586_full_rooms :
    p586RoomOk true true true (List.replicate 12 10) 3000 = true ∧
    p586RoomOk true true true (List.replicate 12 10) 2999 = false ∧
    p586RoomOk true true true (List.replicate 8 14) 2800 = true ∧
    p586RoomOk true true true (List.replicate 9 14) 10000 = false := by decide

/-! ## Portaria 1386/2004 -/

/-- Source: Portaria 1386/2004 [decreto] art. 2 (vigor 2008-03-01). n.º 1 lawyers' legal-aid fees are the annexed table values; n.º 2 trainee lawyers get two thirds of them. In thirds of a cent. -/
def p1386FeeX3 (tableFee : Cents) (trainee : Bool) : Int :=
  if trainee then 2 * tableFee else 3 * tableFee

theorem trainee_less (t : Cents) (ht : 0 < t) : p1386FeeX3 t true < p1386FeeX3 t false := by
  show 2 * t < 3 * t; unfold Cents at *; omega

end Law.Acts.Varios.P2026
