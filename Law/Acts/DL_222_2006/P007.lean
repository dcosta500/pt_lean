import Law.Common

/-!
# Decreto-Lei n.º 222/2006 (Fundo Europeu para os Refugiados, FER), batch 007

## Articles formalized
* [corpo] 15: annual projects as the rule, multiannual projects of at most three years, start date indicated by the
  holder, end tied to the annual national programme, single FER execution phase.
* [corpo] 21: TA must be returned within 15 days of the notification of the approval, else the approval lapses
  (unless força maior recognised by the gestor); start delayed by more than 60 days also makes it lapse.
* [corpo] 22: FER finances 75 % of the approved eligible amount; the rest is borne by the holder or, in case of
  relevant national interest in asylum matters, by the SEF budget.
* [corpo] 23: payment schedule per project year (15 % pre-financing, reimbursements up to 85 %, remaining 15 % after
  the annual balance), the regularised-situation precondition for any payment, annual accounts.
* [corpo] 25: PPS deadline of 45 days from the end of the annual period / the closing of the multiannual project.
* [corpo] 31: suspension grounds a)-h) (with the b) exception and the 30-day communication period of h)), the
  regularisation period of at most 90 days and revocation if the situation persists.
* [corpo] 32: revocation grounds a)-o) (60-day thresholds of d) and l)) and the two-year bank-guarantee requirement
  after revocation on grounds f) or j).
* [corpo] 33: revision of a PPS decision within five years of the balance decision (or of its payment), or within the
  longer document-conservation period indicated to the holder.
* [corpo] 34: restitution by set-off first, otherwise notice with 30 days to repay, interest from the end of that
  period, except on revocation (interest from the notification of the decision); the certidão of n.º 3.
* [corpo] 37: the portaria is due within 60 days after the publication of the decree-law.

## Modelling choices and readings
* Money in cents; percentages via `Law.scaled` (units of 10⁻⁵ cent), never rounded (the text does not say how).
* Periods ("15 dias", "60 dias", "45 dias", "30 dias", "90 dias") are counted as elapsed days given as `Nat` inputs;
  the text does not say whether they are calendar or working days, and the module does not decide it.
* Judgment facts (força maior, gestor accepting a justification, "interesse nacional relevante", "objectivos
  essenciais", ...) are `Bool` inputs.
* 15 n.º 1-2: an annual project lasts 12 months, a multiannual one more than 12 and at most 36 months
  ("duração máxima de três anos").
* 23 n.º 1: read cumulatively, the 85 % limit of b) includes the 15 % pre-financing of a), so a) + b) + c) is at most
  100 % of the annual FER amount (`schedule_total_cumulative`). Read additively (b) on top of a)), the three tranches
  could reach 115 % (`schedule_total_additive_exceeds`), which "o restante valor de 15 %" excludes; the cumulative
  reading is adopted. Not a finding.
* 33: the five-year period is compared by calendar date (same month and day five years later); the reference date is
  the payment of the balance when there is one, otherwise the balance decision.
* 37: the publication date 2006-11-10 is taken from the DB header of the decree-law (Diário da República n.º 217/2006).

## Notes (not findings)
* 23 n.º 1 b) refers reimbursement to "artigos 31.º e 32.º", which deal with suspension and revocation; the
  reference is evidently to the reimbursement rules elsewhere (the portaria of art. 37), and read literally it removes
  no rule (reimbursement remains capped at 85 %).
* 31 f) / 32 h) / 32 l) overlap on an unregularised tax/social-security situation: suspension first, revocation if it
  persists or endangers the activities; 31 n.º 2 (revocation when the 90-day period expires) is mirrored by 32 i).

## Findings
None.

## Left out
* 23 n.º 3 and 25 n.º 1-2 (electronic form, annual rendering of accounts) carry no computable condition beyond the
  deadlines encoded.
-/

namespace Law.Acts.DL_222_2006.P007

open Law

/-! ### Art. 15 — project duration -/

inductive ProjectKind | annual | multiannual
  deriving DecidableEq, Repr

/-- Source: DL 222/2006 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Maximum duration of a multiannual project: three years (in months). -/
def maxMultiannualMonths : Nat := 36

/-- Source: DL 222/2006 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Annual projects last one year; multiannual ones more than a year and (n.º 2) at most three years; n.º 5: the project must fit in a single FER execution phase. -/
def durationAdmissible (k : ProjectKind) (months : Nat) (withinSinglePhase : Bool) : Bool :=
  withinSinglePhase &&
  match k with
  | .annual => months == 12
  | .multiannual => 12 < months && months ≤ maxMultiannualMonths

/-- Source: DL 222/2006 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Duration counts from the effective start date indicated by the holder; the end (n.º 4) is the one of the annual national programme, an input. -/
structure ProjectTerm where
  indicatedStart : Date
  programmeEnd : Date

/-- Source: DL 222/2006 [corpo] art. 15 n.º 4 (vigor 1900-01-01). The project's annual term coincides with the national programme's. -/
def projectEnd (t : ProjectTerm) : Date := t.programmeEnd

theorem multiannual_le_three_years (m : Nat) (p : Bool) :
    durationAdmissible .multiannual m p = true → m ≤ 36 := by
  unfold durationAdmissible maxMultiannualMonths
  cases p <;> simp

theorem split_phase_never_admissible (k : ProjectKind) (m : Nat) :
    durationAdmissible k m false = false := by
  simp [durationAdmissible]

/-! ### Art. 21 — termo de aceitação -/

/-- Source: DL 222/2006 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Days to return the TA after notification of the approval. -/
def taReturnDays : Nat := 15

/-- Source: DL 222/2006 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Maximum delay of the project start after the notification of the gestor's decision. -/
def maxStartDelayDays : Nat := 60

structure ApprovalFacts where
  /-- TA returned with the required elements -/
  taReturnedComplete : Bool
  /-- days between notification and the return of the TA (if returned) -/
  daysToReturnTA : Nat
  /-- força maior recognised in a reasoned despacho by the gestor -/
  forceMajeureRecognised : Bool
  /-- days between notification and the start of the project (or elapsed so far) -/
  daysToStart : Nat

/-- Source: DL 222/2006 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Lapse for failure to return the TA in 15 days, unless força maior recognised; n.º 4: lapse if the start is delayed by more than 60 days. -/
def approvalLapses (f : ApprovalFacts) : Bool :=
  let taFailure := !(f.taReturnedComplete && decide (f.daysToReturnTA ≤ taReturnDays))
  (taFailure && !f.forceMajeureRecognised) || decide (f.daysToStart > maxStartDelayDays)

/-- Força maior saves only the TA lapse, never the late-start lapse of n.º 4. -/
theorem force_majeure_does_not_cover_late_start (f : ApprovalFacts) (h : f.daysToStart > 60) :
    approvalLapses f = true := by
  simp [approvalLapses, maxStartDelayDays, h]

/-! ### Art. 22 — amount -/

/-- Source: DL 222/2006 [corpo] art. 22 n.º 1 (vigor 1900-01-01). FER share: 75 % (milli-percent). -/
def ferRate : Rate := 75000

/-- Source: DL 222/2006 [corpo] art. 22 n.º 1 (vigor 1900-01-01). FER financing of the approved eligible amount (10⁻⁵ cent). -/
def ferShare (eligible : Cents) : Int := scaled eligible ferRate

inductive RemainderPayer | holder | sefBudget
  deriving DecidableEq, Repr

/-- Source: DL 222/2006 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The remaining cost (25 %) is borne by the holder, or by the SEF budget in case of relevant national interest in asylum (a judgment input, which only permits it). -/
def remainderPayer (relevantNationalAsylumInterest sefDecidesToBear : Bool) : RemainderPayer :=
  if relevantNationalAsylumInterest && sefDecidesToBear then .sefBudget else .holder

/-- Source: DL 222/2006 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Remaining share of the cost (10⁻⁵ cent). -/
def remainderShare (eligible : Cents) : Int := scaled eligible (100000 - ferRate)

theorem shares_cover_cost (e : Cents) : ferShare e + remainderShare e = e * 100000 := by
  unfold ferShare remainderShare scaled ferRate
  simp only [Cents] at *
  omega

/-! ### Art. 23 — payments -/

/-- Source: DL 222/2006 [corpo] art. 23 n.º 1 a) (vigor 1900-01-01). Pre-financing: 15 % of the annual FER amount. -/
def prefinRate : Rate := 15000
/-- Source: DL 222/2006 [corpo] art. 23 n.º 1 b) (vigor 1900-01-01). Reimbursements up to 85 % of the FER amount. -/
def reimbCapRate : Rate := 85000
/-- Source: DL 222/2006 [corpo] art. 23 n.º 1 c) (vigor 1900-01-01). Remaining 15 % after approval of the annual balance. -/
def balanceRate : Rate := 15000

/-- Source: DL 222/2006 [corpo] art. 23 n.º 2 (vigor 1900-01-01). No payment without regularised tax, social-security and (if applicable) INSCOOP situation and no FER debts. -/
def paymentAllowed (taxOk ssOk inscoopOk noFerDebts : Bool) : Bool :=
  taxOk && ssOk && inscoopOk && noFerDebts

structure YearFacts where
  /-- annual amount financed by the FER (cents) -/
  annualFer : Cents
  /-- start date communicated to the gestor -/
  startCommunicated : Bool
  /-- expenses incurred and paid, presented for reimbursement (cents) -/
  paidExpenses : Cents
  /-- annual balance approved -/
  balanceApproved : Bool
  /-- 23 n.º 2 precondition -/
  regularised : Bool

/-- Source: DL 222/2006 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Amount payable for one project year under the cumulative reading (10⁻⁵ cent): pre-financing after the start is communicated; reimbursements up to the 85 % cap including the pre-financing; the remaining 15 % after the balance. Nothing if n.º 2 fails. -/
def payableInYear (f : YearFacts) : Int :=
  if !f.regularised then 0 else
  let pre := if f.startCommunicated then scaled f.annualFer prefinRate else 0
  let cap := scaled f.annualFer reimbCapRate
  let reimb := max 0 (min (f.paidExpenses * 100000) cap - pre)
  let bal := if f.balanceApproved then scaled f.annualFer balanceRate else 0
  pre + reimb + bal

theorem payable_le_annual (f : YearFacts) (h : 0 ≤ f.annualFer) :
    payableInYear f ≤ f.annualFer * 100000 := by
  unfold payableInYear scaled prefinRate reimbCapRate balanceRate
  simp only [Cents] at *
  split
  · omega
  · split <;> split <;> omega

/-- Cumulative reading: the three tranches total exactly 100 %. -/
theorem schedule_total_cumulative : reimbCapRate + balanceRate = 100000 := by decide

/-- Additive reading (b) on top of a)) would allow 115 %. -/
theorem schedule_total_additive_exceeds : prefinRate + reimbCapRate + balanceRate = 115000 := by decide

theorem no_payment_unless_regularised (f : YearFacts) (h : f.regularised = false) :
    payableInYear f = 0 := by
  simp [payableInYear, h]

/-! ### Art. 25 — PPS deadline -/

/-- Source: DL 222/2006 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Days to submit the annual / final PPS. -/
def ppsDays : Nat := 45

/-- Source: DL 222/2006 [corpo] art. 25 n.º 3 (vigor 1900-01-01). PPS deadline: 45 days from the end of the annual period (annual PPS) or from the closing of the multiannual project (final PPS). -/
def ppsDeadline (trigger : Date) : Date := trigger.addDays ppsDays

/-- Source: DL 222/2006 [corpo] art. 25 n.º 3 (vigor 1900-01-01). PPS submitted in time. -/
def ppsTimely (trigger submitted : Date) : Bool := decide (submitted ≤ ppsDeadline trigger)

/-! ### Art. 31 — suspension -/

structure SuspensionFacts where
  /-- a) missing or seriously deficient accounting/technical files -/
  deficientFiles : Bool
  /-- b) requested elements not sent in time -/
  elementsNotSent : Bool
  /-- b) gestor accepted the justification -/
  justificationAccepted : Bool
  /-- c) no specific bank account, or not used -/
  noSpecificAccount : Bool
  /-- d) debts to the recipients of the project activities -/
  debtsToRecipients : Bool
  /-- e) lack of transparency/rigour in a final control or audit report -/
  auditLackOfRigour : Bool
  /-- f) supervening unregularised tax/SS/FER restitution/INSCOOP situation -/
  unregularised : Bool
  /-- g) breach of information and publicity rules -/
  publicityBreach : Bool
  /-- h) change of domicile or of the specific account -/
  changed : Bool
  /-- h) days until it was communicated to the gestor (`none` = never) -/
  daysToCommunicate : Option Nat

/-- Source: DL 222/2006 [corpo] art. 31 n.º 1 h) (vigor 1900-01-01). Days to communicate a change of domicile or bank account. -/
def changeCommunicationDays : Nat := 30

/-- Source: DL 222/2006 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Grounds a)-h) for suspending payments until regularisation or decision. -/
def suspensionGround (f : SuspensionFacts) : Bool :=
  f.deficientFiles
  || (f.elementsNotSent && !f.justificationAccepted)
  || f.noSpecificAccount
  || f.debtsToRecipients
  || f.auditLackOfRigour
  || f.unregularised
  || f.publicityBreach
  || (f.changed && match f.daysToCommunicate with
                   | none => true
                   | some d => decide (d > changeCommunicationDays))

/-- Source: DL 222/2006 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Maximum regularisation period granted. -/
def maxRegularisationDays : Nat := 90

/-- Source: DL 222/2006 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The period granted must not exceed 90 days. -/
def regularisationPeriodValid (granted : Nat) : Bool := decide (granted ≤ maxRegularisationDays)

/-- Source: DL 222/2006 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Revocation when the situation persists at the end of the period granted. -/
def revokedAfterPeriod (granted daysElapsed : Nat) (persists : Bool) : Bool :=
  persists && decide (daysElapsed ≥ granted)

/-! ### Art. 32 — revocation -/

structure RevocationFacts where
  objectivesNotMet : Bool                -- a)
  changesNotCommunicatedOrRejected : Bool -- b)
  formsLate : Bool                        -- c)
  lateJustificationAccepted : Bool        -- c) exception
  unauthorisedInterruption : Bool         -- d)
  interruptionDays : Nat                  -- d)
  rulesBreachFound : Bool                 -- e)
  overlappingPublicFunding : Bool         -- f)
  falseStatements : Bool                  -- g)
  unregularisedEndangering : Bool         -- h)
  deficienciesNotRegularised : Bool       -- i) (art. 31 n.º 2 period expired)
  refusedControl : Bool                   -- j)
  unregularisedAfterNotice : Bool         -- l) situation not regularised
  daysSinceRegularisationNotice : Nat     -- l)
  inaccurateStatements : Bool             -- m)
  noExpenseAccounting : Bool              -- n)
  noSpecificAccountAtBalance : Bool       -- o)

/-- Source: DL 222/2006 [corpo] art. 32 n.º 1 d) (vigor 1900-01-01). Unauthorised interruption threshold; also the 60 days of l). -/
def revocationDays : Nat := 60

/-- Source: DL 222/2006 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Grounds a)-o) for revoking the approval decision. -/
def revocationGround (f : RevocationFacts) : Bool :=
  f.objectivesNotMet
  || f.changesNotCommunicatedOrRejected
  || (f.formsLate && !f.lateJustificationAccepted)
  || (f.unauthorisedInterruption && decide (f.interruptionDays > revocationDays))
  || f.rulesBreachFound
  || f.overlappingPublicFunding
  || f.falseStatements
  || f.unregularisedEndangering
  || f.deficienciesNotRegularised
  || f.refusedControl
  || (f.unregularisedAfterNotice && decide (f.daysSinceRegularisationNotice > revocationDays))
  || f.inaccurateStatements
  || f.noExpenseAccounting
  || f.noSpecificAccountAtBalance

/-- Source: DL 222/2006 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Years after revocation on grounds f) or j) during which new FER support requires a bank guarantee. -/
def guaranteeYears : Nat := 2

/-- Source: DL 222/2006 [corpo] art. 32 n.º 2 (vigor 1900-01-01). New FER support after revocation on f) or j) within the two following years needs a bank guarantee. -/
def newSupportNeedsGuarantee (revokedOnFOrJ : Bool) (revocation application : Date) : Bool :=
  revokedOnFOrJ && decide (application < ⟨revocation.y + guaranteeYears, revocation.m, revocation.d⟩)

/-! ### Art. 33 — revision of the balance decision -/

/-- Source: DL 222/2006 [corpo] art. 33 (vigor 1900-01-01). Base revision period in years. -/
def revisionYears : Nat := 5

/-- Source: DL 222/2006 [corpo] art. 33 (vigor 1900-01-01). A PPS decision may be revised within five years of the balance decision or of its payment (if any), or within a longer conservation period indicated to the holder. -/
def revisable (balanceDecision : Date) (payment : Option Date) (conservationYears : Option Nat)
    (revision : Date) : Bool :=
  let ref := payment.getD balanceDecision
  let yrs := max revisionYears (conservationYears.getD 0)
  decide (revision ≤ ⟨ref.y + yrs, ref.m, ref.d⟩)

private theorem shift_le (ref r : Date) (a z : Nat) (hz : z ≤ a)
    (h : r ≤ (⟨ref.y + z, ref.m, ref.d⟩ : Date)) : r ≤ (⟨ref.y + a, ref.m, ref.d⟩ : Date) := by
  change Date.key r ≤ Date.key _ at h
  change Date.key r ≤ Date.key _
  simp only [Date.key] at *
  have : (ref.y + z) * 10000 ≤ (ref.y + a) * 10000 := Nat.mul_le_mul_right _ (by omega)
  omega

/-- A longer conservation period indicated to the holder can only extend the revision window. -/
theorem longer_conservation_extends (b r : Date) (p : Option Date) (c : Nat) :
    revisable b p none r = true → revisable b p (some c) r = true := by
  simp only [revisable, decide_eq_true_eq]
  exact shift_le _ r _ _ (by unfold revisionYears; simp; omega)

/-! ### Art. 34 — restitutions -/

/-- Source: DL 222/2006 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Restitution is due on withdrawal, on revocation (whatever its cause), or on undue or unjustified receipt. -/
def restitutionDue (withdrawal revoked undueOrUnjustified : Bool) : Bool :=
  withdrawal || revoked || undueOrUnjustified

/-- Source: DL 222/2006 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Days to repay after notification when set-off is impossible. -/
def repaymentDays : Nat := 30

inductive RestitutionMode | setOff | notice
  deriving DecidableEq, Repr

/-- Source: DL 222/2006 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Restitution by set-off against credits already established under the FER when they exist; otherwise (n.º 2) by notice after hearing the beneficiary. -/
def restitutionMode (ferCreditsAvailable : Bool) : RestitutionMode :=
  if ferCreditsAvailable then .setOff else .notice

/-- Source: DL 222/2006 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Voluntary repayment deadline: 30 days from the notification to repay. -/
def voluntaryDeadline (restitutionNotice : Date) : Date := restitutionNotice.addDays repaymentDays

/-- Source: DL 222/2006 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Interest (at the rate for tax debts, a parameter) runs after the 30 days, except on revocation, where it runs from the notification of the revocation decision. -/
def interestStart (revoked : Bool) (restitutionNotice revocationNotice : Date) : Date :=
  if revoked then revocationNotice else voluntaryDeadline restitutionNotice

/-- Source: DL 222/2006 [corpo] art. 34 n.º 3 (vigor 1900-01-01). The certidão sent to the tax office states the voluntary-repayment deadline, or the date of the revocation decision. -/
def certidaoDate (revoked : Bool) (restitutionNotice revocationDecision : Date) : Date :=
  if revoked then revocationDecision else voluntaryDeadline restitutionNotice

/-- Source: DL 222/2006 [corpo] art. 34 n.º 3 (vigor 1900-01-01). A certidão is issued when restitution is not made within the period. -/
def certidaoIssued (repaid : Option Date) (restitutionNotice : Date) : Bool :=
  match repaid with
  | none => true
  | some d => decide (voluntaryDeadline restitutionNotice < d)

/-! ### Art. 37 — regulation deadline -/

/-- Source: DL 222/2006 [corpo] art. 37 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 217/2006, 2006-11-10, from the DB header). -/
def publication : Date := ⟨2006, 11, 10⟩

/-- Source: DL 222/2006 [corpo] art. 37 (vigor 1900-01-01). The portaria of the Minister of Internal Administration is due within 60 days after publication. -/
def portariaDeadline : Date := publication.addDays 60

theorem portaria_deadline_value : portariaDeadline = ⟨2007, 1, 9⟩ := by decide +kernel

end Law.Acts.DL_222_2006.P007
