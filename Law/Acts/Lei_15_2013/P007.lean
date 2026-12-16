import Law.Common

/-!
# Lei 15/2013 (regime jurídico da atividade de mediação imobiliária), arts. 6-41 (selected)

## Articles formalized
* 6 (idoneidade comercial): company and legal-representative grounds (n.º 1-3), the two-year spent rule for the
  coima grounds of n.º 2 c) and d) (n.º 4), the five-year relevance window for criminal convictions (n.º 5).
* 7 (seguro de responsabilidade civil): minimum 150 000 €, annex conditions, who counts as a third party.
* 8 (pedidos de licenciamento): notice within 10 days, correction period of at least 15 days, decision in 20 days
  (and its starting point), notification in 5 days, tacit approval, guia in 10 days, conditions of efficacy,
  surcharge for a new application within one year of extinction.
* 9 (caducidade): grounds, and the minimum 20-day period for elements.
* 10 (suspensão): only on request, at most one year.
* 11 (cancelamento): grounds.
* 12 (efeitos): barred from activity, card return in 8 days, lapse of mediation contracts.
* 14: 30-day communication of establishments; no public service in dwellings except those under mediation.
* 16 (contrato de mediação): writing, mandatory elements, default duration of six months, CCG approval or
  deposit, nullity not invocable by the firm, Portuguese-law scope.
* 20 (deveres gerais): 15- and 30-day communication deadlines, five-year retention of contract copies.
* 22 (livre prestação de serviços): eligibility and 60-day information deadline.
* 28 (advertência): when the InCI must warn before opening proceedings.
* 31 (medidas cautelares): when available, scope of preventive closure, when they end (one year at most).
* 32 (contraordenações): offence classes by provision, coima frames, halving for attempt/negligence, accessory
  sanctions only for classes a) and b), at most two years.
* 35: split of coima proceeds 60 % State / 40 % InCI.
* 40: mention of the mediating firm in the deed, desobediência of the warned client, 15-day report by the notary.
* 41: publicity lists and how long sanctions and measures stay published.

## Modelling choices and readings
* Day-counted periods are `Nat` day indices in whatever counting the applicable procedural law prescribes (the
  CPA counting of administrative days is out of scope). Year-counted periods use `Date` with `addYears`, which
  shifts the year and keeps month and day (29 February + 1 year compares correctly as a key between 28 Feb and
  1 Mar).
* Judgment facts ("irregularidade sanável", "fortes indícios", "perigo de destruição de meios de prova",
  "violação repetida") are `Bool` inputs.
* 6 n.º 4: "a contar do cumprimento integral das obrigações decorrentes da aplicação da última sanção" is one date
  per representative (`lastSanctionCompliedOn`); while it is `none` (obligations never fully met) the coima
  grounds never become spent.
* 6 n.º 5: "transitado em julgado há menos de cinco anos" is `today < finalDate + 5 years`.
* 8 n.º 4/6: the 20-day clock runs from receipt, or from delivery of the requested elements, or (if they are not
  delivered) from the end of the period granted. Tacit approval occurs the day after the deadline if no decision
  was issued by then. `tacit_even_without_documents` shows that, literally, an application whose missing documents
  were never delivered is tacitly approved if the InCI stays silent, notwithstanding "sob pena de indeferimento" in
  n.º 2; the law clearly contemplates this case ("quando estes não forem entregues") and efficacy remains subject to
  n.º 8 (tax, coimas, insurance), so this is a note, not a finding.
* 8 n.º 9: the surcharge amount is set by the portaria of art. 42 n.º 2 and is a parameter.
* 16 n.º 2 e), f), g) are conditional elements ("eventualmente", "eventuais", "quando acordado"): required only when
  the fact exists.
* 32 n.º 2: halving applies to both limits. 28 n.º 1 "coima não superior a 5000 €" is read as the maximum of the
  applicable frame (after halving); `warning_eligible_classes` gives the exact classes.
* 40 n.º 4: the start of the 15-day period is not stated; it is read as the notary's intervention in the deed.

## Notes (not findings)
* 6 n.º 2 d) requires a dolosa coima under art. 32 n.º 1 a) (unlicensed activity etc.) together with a demonstrated
  repeated violation of duties (arts. 17, 18 n.º 1-2, 19 n.º 3) whose breach is itself the class b) offence. Read
  literally it is coherent (unlicensed practice combined with repeated breach of client duties) and is formalized as
  written.
* 31 n.º 1 a) lists art. 22 n.º 2 (a class e) offence) for preventive closure, while the gate of n.º 1 refers to
  classes a) and b); such a closure is available only through the danger branch. 32 n.º 1 a) cites 22 n.º 1.
* 16 n.º 1 and 2 are not offences in art. 32 (the sanction is nullity under n.º 7); 20 n.º 1 f) is not listed in
  art. 32 either.
* 41 n.º 2 b)-c) and 32 n.º 4 / 31 n.º 2 bound the publication of accessory sanctions and measures by two years and
  one year respectively (`accessory_publication_le_two_years`).

## Findings
None.

## Left out
Art. 33 (competence, publicity by edital) is triaged as organisational. The annex I insurance conditions (art. 7
n.º 3) are a `Bool` input. Electronic/postal channels of submission (8 n.º 1, 22 n.º 3) are not modelled.
-/

namespace Law.Acts.Lei_15_2013.P007

open Law

/-- Shift a date by whole years, keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem not_lt_of_le' {a b : Date} (h : a ≤ b) : ¬ b < a := Nat.not_lt.mpr h

/-! ## Article 32: offence classes and frames (used by 6, 28, 31) -/

inductive OffenceClass | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Provisions whose violation art. 32 n.º 1 makes an offence. -/
inductive Provision
  | art4n1 | art12n2a | art21n4 | art22n1
  | art17 | art18n1 | art18n2 | art19n3
  | art14n1 | art14n2
  | art4n2 | art13n2 | art13n3 | art13n4 | art20n1a | art20n1c | art20n1d | art20n1e | art20n1g
  | art12n2b | art16n4 | art16n6 | art20n1b | art20n1h | art20n1i | art22n2 | art25
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 32 n.º 1 (vigor 2017-07-01). Offence class of each violated provision. -/
def Provision.cls : Provision → OffenceClass
  | .art4n1 | .art12n2a | .art21n4 | .art22n1 => .a
  | .art17 | .art18n1 | .art18n2 | .art19n3 => .b
  | .art14n1 | .art14n2 => .c
  | .art4n2 | .art13n2 | .art13n3 | .art13n4 | .art20n1a | .art20n1c | .art20n1d | .art20n1e | .art20n1g => .d
  | .art12n2b | .art16n4 | .art16n6 | .art20n1b | .art20n1h | .art20n1i | .art22n2 | .art25 => .e

/-- Source: Lei 15/2013 [decreto] art. 32 n.º 1 a)-e) (vigor 2017-07-01). Coima frame (min, max) in cents. -/
def baseFrame : OffenceClass → Cents × Cents
  | .a => (500000, 3000000)
  | .b => (250000, 2500000)
  | .c => (100000, 1000000)
  | .d => (75000, 500000)
  | .e => (50000, 250000)

/-- Source: Lei 15/2013 [decreto] art. 32 n.º 2 (vigor 2017-07-01). Attempt or negligence halves both limits. -/
def frame (k : OffenceClass) (attemptOrNegligence : Bool) : Cents × Cents :=
  if attemptOrNegligence then ((baseFrame k).1 / 2, (baseFrame k).2 / 2) else baseFrame k

/-- Source: Lei 15/2013 [decreto] art. 32 n.º 3 (vigor 2017-07-01). Accessory sanctions only for classes a), b). -/
def accessoryAllowed (k : OffenceClass) : Bool := k == .a || k == .b

inductive Accessory | closure | interdiction | noFairs
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 32 n.º 4 (vigor 2017-07-01). Accessory sanction lawful in duration: ends at
most two years after the final decision. -/
def accessoryDurationOk (decisionFinal endDate : Date) : Bool := decide (endDate ≤ addYears decisionFinal 2)

theorem frames_wellformed (k : OffenceClass) (n : Bool) : (frame k n).1 ≤ (frame k n).2 := by
  cases k <;> cases n <;> decide

/-- Adjacent frames overlap: each class maximum exceeds the minimum of the next more serious class. -/
theorem frames_overlap : (baseFrame .b).2 > (baseFrame .a).1 ∧ (baseFrame .c).2 > (baseFrame .b).1 ∧
    (baseFrame .d).2 > (baseFrame .c).1 ∧ (baseFrame .e).2 > (baseFrame .d).1 := by decide

/-! ## Article 6: idoneidade comercial -/

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Insolvency bars idoneidade unless a plan of
insolvency was judicially decreed (applies to the firm and to its legal representatives). -/
def insolvencyBars (insolvent insolvencyPlan : Bool) : Bool := insolvent && !insolvencyPlan

inductive Crime
  | abusoConfiancaBurla | falsificacao | corrupcao | desobediencia | quebraMarcas | editais
  | propriedadeIndustrial | branqueamento
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 3 b), d), e), f) (vigor 1900-01-01). Crimes that count only when
committed in the course of real-estate mediation. -/
def Crime.needsMediationContext : Crime → Bool
  | .falsificacao | .desobediencia | .quebraMarcas | .editais => true
  | _ => false

structure Conviction where
  crime : Crime
  effectivePrison : Bool
  final : Bool
  inMediationActivity : Bool
  inCriminalRecord : Bool
  finalDate : Date

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 3 e n.º 5 (vigor 1900-01-01). A conviction bars idoneidade if it is
effective prison, final, for a listed crime (in the mediation context where required), recorded and final for less
than five years. -/
def convictionRelevant (today : Date) (c : Conviction) : Bool :=
  c.effectivePrison && c.final && (!c.crime.needsMediationContext || c.inMediationActivity) &&
    c.inCriminalRecord && decide (today < addYears c.finalDate 5)

structure RepHistory where
  insolvent : Bool
  insolvencyPlan : Bool
  /-- n.º 2 a) -/
  legallyBarred : Bool
  /-- n.º 2 b): inhibition declared in insolvency, not lifted, no rehabilitation -/
  insolvencyInhibitionActive : Bool
  /-- n.º 2 c): dolosa coimas under art. 32 n.º 1 b) on a firm he represented -/
  dolosoClassBCoimas : Nat
  /-- n.º 2 d): punished himself, or represented a firm punished, for a dolosa class a) offence -/
  dolosoClassAPunished : Bool
  /-- n.º 2 d): repeated violation of a duty of arts. 17, 18 n.º 1-2 or 19 n.º 3 demonstrated -/
  repeatedDutyViolation : Bool
  /-- n.º 4: date of full compliance with the obligations of the last sanction -/
  lastSanctionCompliedOn : Option Date
  /-- n.º 2 e): interdiction (art. 32 n.º 3 b)) on a firm he represented: start and end -/
  interdiction : Option (Date × Date)
  convictions : List Conviction

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Coima grounds c), d) stop counting two years
after full compliance with the obligations of the last sanction. -/
def coimaGroundsSpent (today : Date) (h : RepHistory) : Bool :=
  match h.lastSanctionCompliedOn with
  | some d => decide (addYears d 2 ≤ today)
  | none => false

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Grounds c) and d), before the n.º 4 spent rule. -/
def coimaGrounds (h : RepHistory) : Bool :=
  decide (2 ≤ h.dolosoClassBCoimas) || (h.dolosoClassAPunished && h.repeatedDutyViolation)

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 2 e) (vigor 1900-01-01). Only during the interdiction period. -/
def interdictionActive (today : Date) (h : RepHistory) : Bool :=
  match h.interdiction with
  | some (s, e) => decide (s ≤ today) && decide (today < e)
  | none => false

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 1-5 (vigor 1900-01-01). Commercial idoneidade of a legal
representative of a real-estate mediation firm. -/
def repIdoneous (today : Date) (h : RepHistory) : Bool :=
  !insolvencyBars h.insolvent h.insolvencyPlan && !h.legallyBarred && !h.insolvencyInhibitionActive &&
    !(coimaGrounds h && !coimaGroundsSpent today h) && !interdictionActive today h &&
    !(h.convictions.any (convictionRelevant today))

/-- Source: Lei 15/2013 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Commercial idoneidade of the firm. -/
def firmIdoneous (insolvent insolvencyPlan : Bool) : Bool := !insolvencyBars insolvent insolvencyPlan

/-- n.º 5: a conviction final for five years or more never matters. -/
theorem conviction_expires (today : Date) (c : Conviction) (h : addYears c.finalDate 5 ≤ today) :
    convictionRelevant today c = false := by
  simp [convictionRelevant, not_lt_of_le' h]

/-- n.º 4: once spent, the coima history alone never removes idoneidade. -/
theorem spent_clears_coima_grounds (today : Date) (h : RepHistory) (hs : coimaGroundsSpent today h = true) :
    (coimaGrounds h && !coimaGroundsSpent today h) = false := by
  simp [hs]

/-- n.º 4: if the obligations of the last sanction were never fully met, grounds c), d) never lapse. -/
theorem unpaid_never_spent (today : Date) (h : RepHistory) (hn : h.lastSanctionCompliedOn = none) :
    coimaGroundsSpent today h = false := by
  simp [coimaGroundsSpent, hn]

/-! ## Article 7: insurance -/

/-- Source: Lei 15/2013 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Minimum insured amount, 150 000 €. -/
def minInsurance : Cents := 15000000

/-- Source: Lei 15/2013 [decreto] art. 7 n.º 1-3 (vigor 1900-01-01). Firms established in Portugal must hold
insurance (or an equivalent guarantee, possibly contracted in another EEA state) of at least 150 000 € that meets
the annex I conditions. -/
def insuranceCompliant (establishedInPT : Bool) (amount : Cents) (annexIConditions : Bool) : Bool :=
  !establishedInPT || (decide (minInsurance ≤ amount) && annexIConditions)

/-- Source: Lei 15/2013 [decreto] art. 7 n.º 4-5 (vigor 1900-01-01). Damage covered: patrimonial damage to anyone
harmed by a mediation act, party to the contract or not, caused by the firm, its representatives or collaborators. -/
def damageCovered (patrimonial fromMediationAct causedByFirmRepOrCollaborator : Bool) : Bool :=
  patrimonial && fromMediationAct && causedByFirmRepOrCollaborator

/-! ## Article 8: licensing procedure -/

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Last day for the InCI to notify corrections. -/
def correctionNoticeDeadline (submitted : Nat) : Nat := submitted + 10

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The period fixed by the InCI is at least 15 days. -/
def correctionPeriodValid (granted : Nat) : Bool := decide (15 ≤ granted)

structure Application where
  receivedOn : Nat
  /-- n.º 2/3: omissions, deficient documents, or missing proof of payment of final coimas -/
  needsCorrection : Bool
  noticeOn : Nat
  grantedPeriod : Nat
  elementsDeliveredOn : Option Nat

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Start of the 20-day decision period. -/
def decisionClockStart (a : Application) : Nat :=
  if a.needsCorrection then
    match a.elementsDeliveredOn with
    | some d => d
    | none => a.noticeOn + a.grantedPeriod
  else a.receivedOn

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Decision deadline. -/
def decisionDeadline (a : Application) : Nat := decisionClockStart a + 20

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Notification within five days of the decision. -/
def notificationDeadline (decidedOn : Nat) : Nat := decidedOn + 5

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Tacit approval on day `t`: the deadline has
passed and no decision was issued by it. -/
def tacitlyApproved (a : Application) (decidedOn : Option Nat) (t : Nat) : Bool :=
  decide (decisionDeadline a < t) && (match decidedOn with
    | some d => decide (decisionDeadline a < d)
    | none => true)

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 7 (vigor 1900-01-01). Guia within 10 days of the decision or tacit
approval (the day after the deadline). -/
def guiaDeadline (a : Application) (decidedOn : Option Nat) : Nat :=
  match decidedOn with
  | some d => if d ≤ decisionDeadline a then d + 10 else decisionDeadline a + 1 + 10
  | none => decisionDeadline a + 1 + 10

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 8 (vigor 1900-01-01). Conditions of efficacy of the approval. -/
def approvalEffective (approved taxPaidInTime coimasPaid policyOrGuaranteePresented : Bool) : Bool :=
  approved && taxPaidInTime && coimasPaid && policyOrGuaranteePresented

/-- Source: Lei 15/2013 [decreto] art. 8 n.º 9 (vigor 1900-01-01). A new application after extinction for unpaid
tax, filed before one year has passed, pays the tax plus the surcharge set by the portaria (parameter). -/
def newApplicationTax (extinctionForUnpaidTax : Bool) (extinction filed : Date) (tax surcharge : Cents) : Cents :=
  if extinctionForUnpaidTax && decide (filed < addYears extinction 1) then tax + surcharge else tax

/-- n.º 4/6: silence after the period granted for missing documents yields tacit approval. -/
theorem tacit_even_without_documents (a : Application) (h1 : a.needsCorrection = true)
    (h2 : a.elementsDeliveredOn = none) :
    tacitlyApproved a none (a.noticeOn + a.grantedPeriod + 21) = true := by
  simp [tacitlyApproved, decisionDeadline, decisionClockStart, h1, h2]

/-- With a timely notice and elements delivered within the period, the decision is due at most
10 + granted + 20 days after receipt. -/
theorem decision_deadline_bound (a : Application) (hn : a.noticeOn ≤ correctionNoticeDeadline a.receivedOn)
    (hd : ∀ d, a.elementsDeliveredOn = some d → d ≤ a.noticeOn + a.grantedPeriod) :
    decisionDeadline a ≤ a.receivedOn + 10 + a.grantedPeriod + 20 := by
  unfold decisionDeadline decisionClockStart
  unfold correctionNoticeDeadline at hn
  split
  · cases he : a.elementsDeliveredOn with
    | none => simp; omega
    | some d => have := hd d he; simp; omega
  · omega

/-! ## Article 9: caducidade -/

/-- Source: Lei 15/2013 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The licence lapses when the InCI determines the
art. 5 requirements are no longer met, or when the firm communicates cessation of activity in Portugal. -/
def licenceLapses (inciDeterminedRequirementsLost cessationCommunicated : Bool) : Bool :=
  inciDeterminedRequirementsLost || cessationCommunicated

/-- Source: Lei 15/2013 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Period to present elements: at least 20 days. -/
def validityCheckPeriodOk (granted : Nat) : Bool := decide (20 ≤ granted)

/-! ## Article 10: suspension -/

/-- Source: Lei 15/2013 [decreto] art. 10 (vigor 1900-01-01). Suspension only at the firm's request, for at most
one year. -/
def suspensionLawful (requested : Bool) (start endDate : Date) : Bool :=
  requested && decide (endDate ≤ addYears start 1)

/-! ## Article 11: cancellation -/

structure CancelFacts where
  requested : Bool
  interdictionApplied : Bool
  extinctionOrCessation : Bool
  finalCoimasUnpaid : Bool
  taxesUnpaid : Bool

/-- Source: Lei 15/2013 [decreto] art. 11 a)-e) (vigor 1900-01-01). Grounds for cancellation of licence/registo. -/
def cancelled (f : CancelFacts) : Bool :=
  f.requested || f.interdictionApplied || f.extinctionOrCessation || f.finalCoimasUnpaid || f.taxesUnpaid

/-! ## Article 12: effects -/

inductive LicenceStatus | active | lapsed | suspended | cancelled
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 12 n.º 1 e n.º 2 a), c) (vigor 1900-01-01). Lapse, suspension or
cancellation bar the activity, close establishments and terminate mediation contracts in force. -/
def barredFromActivity (s : LicenceStatus) : Bool := s != .active

/-- Source: Lei 15/2013 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). Identification cards returned within eight
days of notification of the decision. -/
def cardReturnDeadline (notified : Nat) : Nat := notified + 8

/-! ## Article 14: establishments -/

/-- Source: Lei 15/2013 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Opening, relocation or closure communicated
within 30 days of the fact. -/
def establishmentCommunicationDeadline (fact : Nat) : Nat := fact + 30

/-- Source: Lei 15/2013 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Public service in dwelling premises only in
properties under the firm's mediation. -/
def publicServiceAllowed (dwellingPremises underFirmMediation : Bool) : Bool :=
  !dwellingPremises || underFirmMediation

/-! ## Article 16: mediation contract -/

structure ContractElements where
  property : Bool          -- a)
  business : Bool          -- b)
  remuneration : Bool      -- c)
  insurance : Bool         -- d)
  angariadorInvolved : Bool
  angariador : Bool        -- e)
  accessoryServices : Bool
  accessoryListed : Bool   -- f)
  exclusivityAgreed : Bool
  exclusivity : Bool       -- g)

/-- Source: Lei 15/2013 [decreto] art. 16 n.º 2 (vigor 2017-07-01). Mandatory elements; e)-g) only when the fact
exists. -/
def elementsComplete (e : ContractElements) : Bool :=
  e.property && e.business && e.remuneration && e.insurance && (!e.angariadorInvolved || e.angariador) &&
    (!e.accessoryServices || e.accessoryListed) && (!e.exclusivityAgreed || e.exclusivity)

structure MediationContract where
  portugueseLaw : Bool
  written : Bool
  elements : ContractElements
  usesCCG : Bool
  usesGovernmentModel : Bool
  ccgApprovedByIMPIC : Bool
  deposited : Bool
  durationMonths : Option Nat

/-- Source: Lei 15/2013 [decreto] art. 16 n.º 3 (vigor 2017-07-01). Silent contract lasts six months. -/
def contractDuration (c : MediationContract) : Nat := c.durationMonths.getD 6

/-- Source: Lei 15/2013 [decreto] art. 16 n.º 1, 2, 4, 6, 7, 8 (vigor 2017-07-01). Nullity: no writing, missing
elements, CCG model used without prior approval, or the government model used without deposit; only for contracts
under Portuguese law. -/
def contractNull (c : MediationContract) : Bool :=
  c.portugueseLaw &&
    (!c.written || !elementsComplete c.elements ||
      (c.usesCCG && !c.usesGovernmentModel && !c.ccgApprovedByIMPIC) ||
      (c.usesCCG && c.usesGovernmentModel && !c.deposited))

inductive Party | firm | client | other
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 16 n.º 7 (vigor 2017-07-01). The nullity may not be invoked by the firm. -/
def mayInvokeNullity (p : Party) (c : MediationContract) : Bool := contractNull c && p != .firm

theorem firm_never_invokes (c : MediationContract) : mayInvokeNullity .firm c = false := by
  simp [mayInvokeNullity]

/-- The government model dispenses only the approval: without deposit the contract is still null. -/
theorem government_model_needs_deposit (c : MediationContract) (h1 : c.portugueseLaw = true)
    (h2 : c.usesCCG = true) (h3 : c.usesGovernmentModel = true) (h4 : c.deposited = false) :
    contractNull c = true := by
  simp [contractNull, h1, h2, h3, h4]

/-! ## Article 20: general duties -/

/-- Source: Lei 15/2013 [decreto] art. 20 n.º 1 a) (vigor 1900-01-01). Changes in art. 5 requirements: 15 days. -/
def requirementChangeDeadline (fact : Nat) : Nat := fact + 15

/-- Source: Lei 15/2013 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). Identification data / articles: 30 days. -/
def dataChangeDeadline (fact : Nat) : Nat := fact + 30

/-- Source: Lei 15/2013 [decreto] art. 20 n.º 1 d) (vigor 1900-01-01). Copies kept at least five years from
signature. -/
def mayDiscardContractCopy (signed today : Date) : Bool := decide (addYears signed 5 ≤ today)

/-! ## Article 22: free provision of services -/

/-- Source: Lei 15/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Occasional services by a provider not
established in Portugal and legally established in another EEA state. -/
def freeProvisionAllowed (establishedInPT establishedInOtherEEA occasional : Bool) : Bool :=
  !establishedInPT && establishedInOtherEEA && occasional

/-- Source: Lei 15/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Information to the InCI at most 60 days after
the first service in Portugal. -/
def freeProvisionInfoDeadline (firstService : Nat) : Nat := firstService + 60

/-! ## Article 28: advertência -/

/-- Source: Lei 15/2013 [decreto] art. 28 n.º 1 e n.º 3 (vigor 1900-01-01). The InCI must first warn the offender
when the coima maximum is at most 5000 €, the irregularity is sanable, there is no indication of harm to third
parties, and the offender was not warned or sanctioned for an offence of the same nature in the last two years. -/
def warningRequired (frameMax : Cents) (sanable harmIndicated : Bool) (lastSameNature : Option Date)
    (today : Date) : Bool :=
  decide (frameMax ≤ 500000) && sanable && !harmIndicated &&
    (match lastSameNature with
     | some d => !decide (today < addYears d 2)
     | none => true)

/-- 28 x 32: the frame is at most 5000 € exactly for classes d), e), and for class c) when attempted or negligent. -/
theorem warning_eligible_classes (k : OffenceClass) (n : Bool) :
    ((frame k n).2 ≤ 500000) ↔ (k = .d ∨ k = .e ∨ (k = .c ∧ n = true)) := by
  cases k <;> cases n <;> decide

/-! ## Article 31: precautionary measures -/

/-- Source: Lei 15/2013 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Measures available on strong indications of a
class a) or b) offence, or danger of destruction of evidence or of continuation. -/
def precautionaryAvailable (strongIndicationAorB evidenceDanger continuationDanger : Bool) : Bool :=
  strongIndicationAorB || evidenceDanger || continuationDanger

/-- Source: Lei 15/2013 [decreto] art. 31 n.º 1 a) (vigor 1900-01-01). Preventive closure only for violations of
art. 4 n.º 1, 21 n.º 4, 22 n.º 2 or offences related to the establishment's operation. -/
def preventiveClosureScope (p : Option Provision) (establishmentRelated : Bool) : Bool :=
  establishmentRelated ||
    (match p with
     | some .art4n1 | some .art21n4 | some .art22n2 => true
     | _ => false)

/-- Source: Lei 15/2013 [decreto] art. 31 n.º 2 (vigor 1900-01-01). A measure is in force until lifted, until an
interdiction or closure accessory sanction is applied, or one year after its imposition. -/
def measureInForce (imposed today : Date) (lifted accessoryApplied : Option Date) : Bool :=
  decide (imposed ≤ today) && decide (today < addYears imposed 1) &&
    (match lifted with | some d => decide (today < d) | none => true) &&
    (match accessoryApplied with | some d => decide (today < d) | none => true)

theorem measure_at_most_one_year (imposed today : Date) (l acc : Option Date)
    (h : addYears imposed 1 ≤ today) : measureInForce imposed today l acc = false := by
  simp [measureInForce, not_lt_of_le' h]

/-! ## Article 35 -/

/-- Source: Lei 15/2013 [decreto] art. 35 (vigor 1900-01-01). State share (60 %) of coima proceeds, exact. -/
def stateShare (x : Cents) : Int := scaled x 60000

/-- Source: Lei 15/2013 [decreto] art. 35 (vigor 1900-01-01). InCI share (40 %) of coima proceeds, exact. -/
def inciShare (x : Cents) : Int := scaled x 40000

theorem shares_exhaust (x : Cents) : stateShare x + inciShare x = scaled x 100000 := by
  simp only [stateShare, inciShare, scaled]; omega

/-! ## Article 40 -/

/-- Source: Lei 15/2013 [decreto] art. 40 n.º 1 (vigor 1900-01-01). The deed must state whether a firm intervened
and, if so, its name and licence/registo number. -/
def deedMentionCompliant (statesWhetherIntervened firmIntervened nameAndLicenceGiven : Bool) : Bool :=
  statesWhetherIntervened && (!firmIntervened || nameAndLicenceGiven)

/-- Source: Lei 15/2013 [decreto] art. 40 n.º 2-3 (vigor 1900-01-01). A client of a firm, warned by the notary,
who omits the firm's intervention commits desobediência (CP art. 348). -/
def clientDesobediencia (clientOfFirm warnedByNotary omitted : Bool) : Bool :=
  clientOfFirm && warnedByNotary && omitted

/-- Source: Lei 15/2013 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Report to the InCI within 15 days when there are
indications of an unlicensed intermediary. -/
def notaryReportDeadline (deed : Nat) : Nat := deed + 15

/-! ## Article 41 -/

/-- Source: Lei 15/2013 [decreto] art. 41 n.º 1 c) (vigor 1900-01-01). Listed if suspended or cancelled less than
one year ago. -/
def listedSuspendedOrCancelled (since today : Date) : Bool := decide (today < addYears since 1)

inductive Published | mainSanction | accessory | measure
  deriving DecidableEq, Repr

/-- Source: Lei 15/2013 [decreto] art. 41 n.º 2 (vigor 1900-01-01). End of publication: main sanctions two years
after the final decision; accessory sanctions and measures for their duration (or until lifted/revoked). -/
def publicationEnd : Published → (final : Date) → (effectEnd : Date) → Date
  | .mainSanction, f, _ => addYears f 2
  | .accessory, _, e => e
  | .measure, _, e => e

/-- 41 x 32 n.º 4: a lawful accessory sanction is published at most two years after the final decision. -/
theorem accessory_publication_le_two_years (f e : Date) (h : accessoryDurationOk f e = true) :
    publicationEnd .accessory f e ≤ addYears f 2 := by
  simpa [accessoryDurationOk, publicationEnd] using h

end Law.Acts.Lei_15_2013.P007
