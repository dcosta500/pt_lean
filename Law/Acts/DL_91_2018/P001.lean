import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 91/2018 (anexo, Regime Jurídico dos Serviços de Pagamento e da Moeda Eletrónica): definitions, deadlines,
# authorisation, agents, qualifying holdings

## Articles formalized
* art. 2: only the definitions with a decidable content: al. d) strong authentication, al. k) sensitive payment data,
  al. n) dia útil, al. u) home Member State, al. x) own funds condition, al. fff) average e-money outstanding.
* art. 6 n.ºs 1-3: duty to notify the Banco de Portugal for the limited-network / ancillary exclusions.
* art. 9: calendar-day deadlines and the interruption of 30-day / one-month terms (cap of 60 days).
* art. 15: conditions for granting credit.
* art. 19 n.ºs 1, 2, 6: documents that must accompany an application; liability insurance for PIS applicants.
* art. 23 n.ºs 1, 2: decision deadline (three months, never beyond 12 months) and when authorisation must be granted.
* art. 27: grounds for revocation (al. d) with the six-month test).
* art. 28 n.ºs 5, 6: effects of revocation, dispensation from dissolution, hour of effect.
* art. 31 n.ºs 2, 4, 5, 6: agents; prior communication, two-month registration period, no start before registration.
* art. 37 n.ºs 2-5, 10: dispensation for small payment institutions and the 30-day duty to apply for authorisation.
* art. 38 n.ºs 1-3: prior communication of acquisition/increase/reduction of qualifying holdings (20 %, 30 %, 50 %), 15 days.
* art. 39 n.ºs 3-5: assessment period of 60 working days, 120-working-day cap, suspension, two-working-day notice.
* art. 40: 30-working-day answer when a holding falls below 10 % of an e-money institution.
* art. 42 n.ºs 1-3: declaration that a holding is qualifying; 30-day decision on request.

## Modelling choices and readings
* Money is `Cents`; 1 000 000 EUR = `100000000`. Percentages are milli-percent (20 % = `20000`).
* "Meses" are calendar months: `addMonths t k` keeps the day of the month, clamped to the last day of the target month.
* Calendar-day terms use `Date.addDays` (day of the act not counted, last day = start + n). "Dias úteis" depend on a
  calendar that the statute does not give; it is a parameter `cal : Nat → Bool` over day numbers (`Date.toDays`).
* Art. 2 d): "dois ou mais elementos pertencentes às categorias conhecimento, posse e inerência" is read as two or more
  elements from DIFFERENT categories (`strongAuth`); the literal reading (any two elements) is `strongAuthLiteral`;
  `strong_auth_readings_differ` shows the case where they differ (two knowledge elements).
* Art. 2 n): "o prestador ... do ordenante ou o prestador ... do beneficiário ... se encontra aberto". Literal reading:
  `diaUtil` (either is open); the stricter reading `diaUtilBoth` requires every involved provider to be open.
* Art. 2 x) and u), art. 27 and others rely on facts the statute leaves to judgment; those are `Bool` inputs.
* Art. 9 n.º 2: "interrompem-se" is read as a suspension: the days of interruption are added to the term, up to 60 days
  in total (n.º 3).
* Art. 39 n.ºs 3-4 have two readings of how a request for information affects the 60 working days. `Suspension`: the days
  between the request and the answer do not count (n.º 4), the rest counted from the receipt. `Restart`: the 60 days run
  from the answer (n.º 3, "ou da data da resposta"). Both are capped at 120 working days from the initial filing, which
  is not suspended. `suspension_restart_differ` gives the case where they disagree.
* Art. 40: the 30 working days are read as running from the receipt of the art. 38 n.º 3 communication (the text does
  not say from when).
* Art. 28 n.º 5: dispensation is available "nos casos indicados nas alíneas d) e j)". Strict reading: every ground relied on
  is d) or j). Loose reading: at least one is. Both encoded; `dispense_readings_differ`.
* Art. 38: "participação qualificada" is defined by the CRR, not here; whether a holding is qualifying is an input.

## Findings
None.

## Left out
Competences, publication duties, notices to the EBA (art. 6 n.ºs 4-6, art. 28 n.ºs 1-4, 7, 8, art. 37 n.ºs 1, 7-9, 11),
reference-only paragraphs (art. 19 n.ºs 3-5, 7-10, art. 23 n.º 3, art. 31 n.ºs 1, 3, 7-9, art. 39 n.º 1, 2, 6, 7), and the
remaining definitions of art. 2 (pure vocabulary or cross-references).
-/

namespace Law.Acts.DL_91_2018.P001

open Law
open Law.Prazos (calendario dentroDeUteis)

/-! ## Calendar helpers -/

/-- `t` plus `k` calendar months, day clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate
  split
  · assumption
  · show b.key ≤ b.key
    exact Nat.le_refl _

theorem minDate_le_left (a b : Date) : minDate a b ≤ a := by
  unfold minDate
  split
  · show a.key ≤ a.key
    exact Nat.le_refl _
  · rename_i h
    show b.key ≤ a.key
    exact Nat.le_of_lt (Nat.lt_of_not_le h)

/-! ## Art. 2 -/

/-- The three categories of authentication elements. -/
inductive AuthCategory
  | knowledge
  | possession
  | inherence
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 2 al. d) (vigor 1900-01-01). Strong authentication: elements from two or more
different categories, independent of each other, designed to protect confidentiality of the data. -/
def strongAuth (elements : List AuthCategory) (independent confidentialityProtected : Bool) : Bool :=
  let cats := [AuthCategory.knowledge, .possession, .inherence].filter (fun c => elements.contains c)
  cats.length ≥ 2 && independent && confidentialityProtected

/-- Source: DL 91/2018 [anexo] art. 2 al. d) (vigor 1900-01-01). Literal reading: any two or more elements (even of
the same category). -/
def strongAuthLiteral (elements : List AuthCategory) (independent confidentialityProtected : Bool) : Bool :=
  elements.length ≥ 2 && independent && confidentialityProtected

/-- Two knowledge elements (e.g. two passwords) are strong authentication only on the literal reading. -/
theorem strong_auth_readings_differ :
    strongAuthLiteral [.knowledge, .knowledge] true true = true ∧
    strongAuth [.knowledge, .knowledge] true true = false := by decide

/-- Source: DL 91/2018 [anexo] art. 2 al. k) (vigor 1900-01-01). Sensitive payment data: data (credentials included)
usable for fraud, except that for payment-initiation and account-information providers the holder's name and the
account number are not sensitive. -/
def sensitivePaymentData (usableForFraud : Bool) (providerIsPISorAIS : Bool) (isHolderNameOrAccountNumber : Bool) : Bool :=
  usableForFraud && !(providerIsPISorAIS && isHolderNameOrAccountNumber)

/-- Source: DL 91/2018 [anexo] art. 2 al. n) (vigor 1900-01-01). Dia útil, literal reading: the payer's PSP or the
payee's PSP involved is open for executing the payment operation. -/
def diaUtil (payerPspOpen payeePspOpen : Bool) : Bool := payerPspOpen || payeePspOpen

/-- Source: DL 91/2018 [anexo] art. 2 al. n) (vigor 1900-01-01). Stricter reading: both providers involved are open. -/
def diaUtilBoth (payerPspOpen payeePspOpen : Bool) : Bool := payerPspOpen && payeePspOpen

theorem dia_util_readings_differ :
    diaUtil true false = true ∧ diaUtilBoth true false = false := by decide

/-- Source: DL 91/2018 [anexo] art. 2 al. u) (vigor 1900-01-01). Home Member State: the one of the registered office;
if the provider has none under its national law, the one of its head office. -/
def homeMemberState {State : Type} (registeredOffice : Option State) (headOffice : State) : State :=
  match registeredOffice with
  | some s => s
  | none => headOffice

/-- Source: DL 91/2018 [anexo] art. 2 al. x) (vigor 1900-01-01). Own funds in the sense of the definition: the CRR notion
of funds holds if at least 75 % of tier 1 is common equity tier 1 and tier 2 is at most one third of tier 1. All amounts
in cents. -/
def ownFundsCondition (tier1 cet1 tier2 : Cents) : Prop :=
  4 * cet1 ≥ 3 * tier1 ∧ 3 * tier2 ≤ tier1

instance (a b c : Cents) : Decidable (ownFundsCondition a b c) := by
  unfold ownFundsCondition; infer_instance

/-- Source: DL 91/2018 [anexo] art. 2 al. fff) (vigor 1900-01-01). Average e-money in circulation for a month: the mean of
the end-of-day total liabilities over the last six months, computed on the first day of the month. The statute does not
say how to round; integer (floor) division of cents. Empty input gives 0. -/
def averageEmoney (endOfDayLiabilities : List Cents) : Cents :=
  if endOfDayLiabilities.length = 0 then 0
  else endOfDayLiabilities.sum / endOfDayLiabilities.length

/-- Exactly 75 % common equity is enough; one cent less is not. -/
theorem own_funds_cliff :
    ownFundsCondition 400 300 100 ∧ ¬ ownFundsCondition 400 299 100 := by decide

/-! ## Art. 9: deadlines -/

/-- A deadline length: days or months. -/
inductive Prazo
  | days (n : Nat)
  | months (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 91/2018 [anexo] art. 9 n.º 2 (vigor 1900-01-01). The interruption applies only to terms of 30 days or of one
month for competences of the Banco de Portugal. -/
def interruptible (p : Prazo) : Bool :=
  match p with
  | .days n => n == 30
  | .months n => n == 1

/-- Source: DL 91/2018 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Total time the term is extended by requests for
information: the sum of the interruptions, whether consecutive or not, capped at 60 days. -/
def interruptionExtension (interruptions : List Nat) : Nat := min interruptions.sum 60

/-- Source: DL 91/2018 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Last day of an interruptible term whose nominal last day
is `due`, given the lengths in days of each interruption. -/
def interruptedDue (due : Date) (interruptions : List Nat) : Date :=
  due.addDays (interruptionExtension interruptions)

/-- No matter how many requests are made, a 30-day term is extended by at most 60 days (90 days in all). -/
theorem interruption_at_most_60 (interruptions : List Nat) : interruptionExtension interruptions ≤ 60 :=
  Nat.min_le_right _ _

/-- The terms of three months (art. 23), two months (art. 31 n.º 4) are not interruptible; 30 days and one month are. -/
theorem interruptible_cases :
    interruptible (.days 30) = true ∧ interruptible (.months 1) = true ∧
    interruptible (.months 3) = false ∧ interruptible (.months 2) = false := by decide

/-! ## Art. 23: decision -/

/-- Source: DL 91/2018 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Last day for the Banco de Portugal to inform the applicant:
three months from receipt of the application or, if incomplete, of all information needed, but never after 12 months from
the initial filing. `completeAt` is the date all needed information was received (equal to `initial` if complete). -/
def authorisationDeadline (initial completeAt : Date) : Date :=
  minDate (addMonths completeAt 3) (addMonths initial 12)

/-- The 12-month cap holds for every input. -/
theorem authorisation_deadline_cap (initial completeAt : Date) :
    authorisationDeadline initial completeAt ≤ addMonths initial 12 := minDate_le_right _ _

/-- A complete filing gets three months; a filing completed 11 months later is cut off by the 12-month cap. -/
theorem authorisation_deadline_examples :
    authorisationDeadline ⟨2024, 1, 10⟩ ⟨2024, 1, 10⟩ = ⟨2024, 4, 10⟩ ∧
    authorisationDeadline ⟨2024, 1, 10⟩ ⟨2024, 12, 10⟩ = ⟨2025, 1, 10⟩ := by decide

/-- Source: DL 91/2018 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Authorisation must be granted when the documents satisfy
all the requirements of art. 19 and the overall assessment (sound and prudent management) is positive. -/
def mustGrantAuthorisation (requirementsOfArt19Met overallAssessmentPositive : Bool) : Bool :=
  requirementsOfArt19Met && overallAssessmentPositive

/-! ## Art. 6: notification of excluded activities -/

/-- 1 000 000 EUR in cents. -/
def oneMillionEur : Cents := 100000000

/-- Source: DL 91/2018 [anexo] art. 6 n.º 1 (vigor 1900-01-01). A provider of the art. 5 n.º 1 k) i) and/or ii) activities
must communicate to the Banco de Portugal, stating the exclusion relied on, when payments executed in the previous
12 months exceed 1 million EUR (strictly more). -/
def mustCommunicateKActivities (exercisesKi exercisesKii : Bool) (paymentsPrevious12Months : Cents) : Bool :=
  (exercisesKi || exercisesKii) && decide (paymentsPrevious12Months > oneMillionEur)

/-- Source: DL 91/2018 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Last day for the Banco de Portugal's reasoned decision on a
k) communication: the period of art. 23 n.º 1 counted from the communication. -/
def kDecisionDeadline (initial completeAt : Date) : Date := authorisationDeadline initial completeAt

/-- Source: DL 91/2018 [anexo] art. 6 n.º 3 (vigor 1900-01-01). A provider of the art. 5 n.º 1 l) activity must communicate
(no value threshold) and present an annual audit opinion attesting compliance with the limits of l). The pair is
(communicate, annual audit opinion due). -/
def lObligations (exercisesL : Bool) : Bool × Bool := (exercisesL, exercisesL)

/-- Exactly 1 million EUR does not trigger the duty; one cent more does. -/
theorem k_threshold_cliff :
    mustCommunicateKActivities true false 100000000 = false ∧
    mustCommunicateKActivities true false 100000001 = true := by decide

/-! ## Art. 15: credit -/

/-- Facts about a credit granted by a payment or e-money institution. -/
structure CreditCase where
  /-- related to the payment services in art. 4 al. d) and e) -/
  relatedToServicesDE : Bool
  /-- ancillary and granted exclusively within the execution of the payment operation -/
  ancillaryAndWithinExecution : Bool
  /-- granted under the right of establishment / freedom to provide services (arts. 43, 44) -/
  underEstablishmentOrServices : Bool
  /-- months until the credit must be repaid -/
  repaymentMonths : Nat
  /-- granted out of funds received or held for a payment operation or received in exchange for e-money -/
  fromClientFunds : Bool
  /-- adequate own funds at all times, as required by regulation and Banco de Portugal -/
  adequateOwnFunds : Bool

/-- Source: DL 91/2018 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Credit is allowed only if related to services d) and e) of
art. 4 and: a) ancillary, within the payment operation; b) if under establishment/services, repaid within 12 months;
c) not from client or e-money funds; d) adequate own funds. -/
def creditAllowed (c : CreditCase) : Bool :=
  c.relatedToServicesDE &&
  c.ancillaryAndWithinExecution &&
  (!c.underEstablishmentOrServices || decide (c.repaymentMonths ≤ 12)) &&
  !c.fromClientFunds &&
  c.adequateOwnFunds

/-- Source: DL 91/2018 [anexo] art. 15 n.º 3 (vigor 1900-01-01). An institution that grants credit under this article must
report it to the Central de Responsabilidades de Crédito. -/
def mustReportToCentralCredit (grantsCreditUnderArt15 : Bool) : Bool := grantsCreditUnderArt15

/-- Credit paid out of client funds is never allowed, whatever else holds. -/
theorem no_credit_from_client_funds (c : CreditCase) (h : c.fromClientFunds = true) : creditAllowed c = false := by
  simp [creditAllowed, h]

/-- The 12-month limit bites only for credit under establishment/services: 13 months is allowed otherwise. -/
theorem repayment_limit_only_cross_border :
    creditAllowed ⟨true, true, false, 13, false, true⟩ = true ∧
    creditAllowed ⟨true, true, true, 13, false, true⟩ = false ∧
    creditAllowed ⟨true, true, true, 12, false, true⟩ = true := by decide

/-! ## Art. 19: application -/

/-- The documents of art. 19 n.º 2 a) to q). -/
inductive Doc
  | statutes | activityProgramme | businessPlan | shareCapital | qualifyingHolders | safeguardingMeasures
  | governance | amlControls | organisation | managementIdentity | incidentProcedure | sensitiveDataProcedure
  | continuityPlans | statisticalData | securityPolicy | auditors | headOffice
  deriving DecidableEq, Repr

/-- All documents, in the order of the alíneas a) to q). -/
def Doc.all : List Doc :=
  [.statutes, .activityProgramme, .businessPlan, .shareCapital, .qualifyingHolders, .safeguardingMeasures,
   .governance, .amlControls, .organisation, .managementIdentity, .incidentProcedure, .sensitiveDataProcedure,
   .continuityPlans, .statisticalData, .securityPolicy, .auditors, .headOffice]

/-- Source: DL 91/2018 [anexo] art. 19 n.º 2 (vigor 2025-12-28). Documents required with the application. The safeguarding
description (f) is required only of institutions providing services a) to f) of art. 4; the identity of the auditors (p)
only "se aplicável". -/
def docRequired (providesServicesAtoF hasStatutoryAuditors : Bool) : Doc → Bool
  | .safeguardingMeasures => providesServicesAtoF
  | .auditors => hasStatutoryAuditors
  | _ => true

/-- Source: DL 91/2018 [anexo] art. 19 n.º 2 (vigor 2025-12-28). The application is complete when every required document
has been submitted. -/
def applicationComplete (providesServicesAtoF hasStatutoryAuditors : Bool) (submitted : Doc → Bool) : Bool :=
  Doc.all.all (fun d => !docRequired providesServicesAtoF hasStatutoryAuditors d || submitted d)

/-- Source: DL 91/2018 [anexo] art. 19 n.º 6 (vigor 2025-12-28). An applicant for payment-initiation services must hold,
as a condition of authorisation, professional liability insurance or an equivalent guarantee. -/
def pisInsuranceConditionMet (appliesForPaymentInitiation hasInsuranceOrGuarantee : Bool) : Bool :=
  !appliesForPaymentInitiation || hasInsuranceOrGuarantee

/-- Between 15 and 17 documents are required, depending on the two facts. -/
theorem required_docs_count :
    (Doc.all.filter (docRequired true true)).length = 17 ∧
    (Doc.all.filter (docRequired false false)).length = 15 := by decide

/-- A missing required document makes the application incomplete. -/
theorem missing_doc_incomplete :
    applicationComplete true true (fun d => d != .businessPlan) = false := by decide

/-! ## Art. 27 and 28: revocation -/

/-- The grounds of art. 27 a) to n). -/
inductive Ground
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-- All grounds. -/
def Ground.all : List Ground := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n]

/-- Source: DL 91/2018 [anexo] art. 27 al. d) (vigor 1900-01-01). Ground d): the institution ceases or reduces to an
insignificant level its activity for a period longer than six months (strictly more, from `inactiveFrom` to `inactiveTo`). -/
def inactivityGround (insignificantActivity : Bool) (inactiveFrom inactiveTo : Date) : Bool :=
  insignificantActivity && decide (addMonths inactiveFrom 6 < inactiveTo)

/-- Source: DL 91/2018 [anexo] art. 27 (vigor 1900-01-01). The authorisation may be revoked ("pode") when any listed ground
holds (`holds`, a judgment on the facts, except d) which is computed by `inactivityGround`) or another legal ground exists. -/
def mayRevoke (holds : Ground → Bool) (otherLegalGround : Bool) : Bool :=
  otherLegalGround || Ground.all.any holds

/-- Exactly six months of inactivity is not enough; one day more is. -/
theorem inactivity_cliff :
    inactivityGround true ⟨2024, 1, 31⟩ ⟨2024, 7, 31⟩ = false ∧
    inactivityGround true ⟨2024, 1, 31⟩ ⟨2024, 8, 1⟩ = true := by decide

/-- Source: DL 91/2018 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Dispensation from dissolution and liquidation, strict
reading: available only if every ground relied on is d) or j), and the Banco de Portugal dispenses. -/
def dispenseAvailableStrict (relied : List Ground) : Bool :=
  !relied.isEmpty && relied.all (fun gr => gr == .d || gr == .j)

/-- Source: DL 91/2018 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Loose reading: available if some ground relied on is d) or j). -/
def dispenseAvailableLoose (relied : List Ground) : Bool :=
  relied.any (fun gr => gr == .d || gr == .j)

/-- Source: DL 91/2018 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Revocation implies dissolution and liquidation unless
dispensation is available (per reading) and granted. -/
def dissolutionFollows (available : List Ground → Bool) (relied : List Ground) (bancoDispenses : Bool) : Bool :=
  !(available relied && bancoDispenses)

theorem dispense_readings_differ :
    dispenseAvailableLoose [.d, .g] = true ∧ dispenseAvailableStrict [.d, .g] = false ∧
    dispenseAvailableStrict [.d, .j] = true := by decide

/-- If the Banco de Portugal does not dispense, dissolution follows under both readings. -/
theorem no_dispense_dissolves (relied : List Ground) (av : List Ground → Bool) :
    dissolutionFollows av relied false = true := by simp [dissolutionFollows]

/-- Source: DL 91/2018 [anexo] art. 28 n.º 6 (vigor 1900-01-01). Hour at which the revocation takes effect (the moment
liquidation starts): the hour indicated in the decision, or 12 h if omitted. -/
def revocationEffectHour (indicated : Option Nat) : Nat :=
  match indicated with
  | some h => h
  | none => 12

/-! ## Art. 31: agents -/

/-- Source: DL 91/2018 [anexo] art. 31 n.º 2 (vigor 1900-01-01). The prior communication is complete when items a) to d)
are given and, for agents of e-money institutions, item e) too. -/
def agentCommunicationComplete (nameAndAddress amlControls managersIdentity servicesIdentified
    emoneyDistribution : Bool) (principalIsEmoneyInstitution : Bool) : Bool :=
  nameAndAddress && amlControls && managersIdentity && servicesIdentified &&
  (!principalIsEmoneyInstitution || emoneyDistribution)

/-- Source: DL 91/2018 [anexo] art. 31 n.º 4 (vigor 1900-01-01). Last day for the Banco de Portugal to register the agent:
two months from complete receipt of the information. -/
def agentRegistrationDeadline (completeAt : Date) : Date := addMonths completeAt 2

/-- Source: DL 91/2018 [anexo] art. 31 n.º 5 (vigor 1900-01-01). The agent may start only once registered; the passing of
the deadline alone does not allow it. -/
def agentMayStart (registered : Bool) : Bool := registered

/-- Source: DL 91/2018 [anexo] art. 31 n.º 6 (vigor 1900-01-01). The Banco de Portugal must refuse registration if, after
the n.º 4 period has elapsed, the correctness of the information is not sufficiently demonstrated. -/
def mustRefuseAgent (completeAt today : Date) (correctnessDemonstrated : Bool) : Bool :=
  decide (agentRegistrationDeadline completeAt < today) && !correctnessDemonstrated

/-- Silence is not approval: past the deadline and unregistered, the agent still cannot start. -/
theorem agent_no_tacit_registration :
    agentMayStart false = false := rfl

/-! ## Art. 37: dispensation -/

/-- 3 000 000 EUR in cents. -/
def threeMillionEur : Cents := 300000000

/-- Source: DL 91/2018 [anexo] art. 37 n.ºs 2 and 3 (vigor 1900-01-01). Conditions for the dispensation: legal person with
registered office in Portugal providing only services a) to e) of art. 4; average monthly payments of the previous
12 months (agents included) not above 3 million EUR, i.e. total not above 36 million EUR; no responsible natural person
convicted of money laundering, terrorism financing or other financial crime. Per n.º 4, before authorisation the
volume tested is the planned volume of the business plan (`volume12Months`, either way). -/
def dispensationConditions (legalPersonSeatInPortugal onlyServicesAtoE : Bool) (volume12Months : Cents)
    (anyManagerConvicted : Bool) : Bool :=
  legalPersonSeatInPortugal && onlyServicesAtoE &&
  decide (volume12Months ≤ 12 * threeMillionEur) && !anyManagerConvicted

/-- Source: DL 91/2018 [anexo] art. 37 n.º 5 (vigor 1900-01-01). A dispensed entity is treated as a payment institution but
may not operate in another Member State under establishment or freedom to provide services. -/
def dispensedMayOperateCrossBorder : Bool := false

/-- Source: DL 91/2018 [anexo] art. 37 n.º 10 (vigor 1900-01-01). Last day to apply for authorisation once the conditions
cease to be met: 30 calendar days. -/
def authorisationRequestDeadline (conditionsCeasedOn : Date) : Date := conditionsCeasedOn.addDays 30

/-- Average of 3 million EUR a month exactly is allowed; one cent more over the year is not. -/
theorem dispensation_volume_cliff :
    dispensationConditions true true 3600000000 false = true ∧
    dispensationConditions true true 3600000001 false = false := by decide

/-- Any manager convicted removes the dispensation regardless of volume. -/
theorem convicted_manager_excludes (a b : Bool) (v : Cents) :
    dispensationConditions a b v true = false := by simp [dispensationConditions]

/-! ## Art. 38: qualifying holdings -/

/-- The thresholds of art. 38, in milli-percent. -/
def thresholds : List Nat := [20000, 30000, 50000]

/-- Source: DL 91/2018 [anexo] art. 38 n.º 1 (vigor 2025-12-24). Prior communication of an acquisition or increase: the
holder acquires a qualifying holding (`beforeQualifying` false, `afterQualifying` true), or the holding reaches or exceeds
20 %, 30 % or 50 % (was below, becomes at least), or the institution becomes its subsidiary. -/
def mustNotifyIncrease (before after : Nat) (beforeQualifying afterQualifying becomesSubsidiary : Bool) : Bool :=
  (!beforeQualifying && afterQualifying) ||
  thresholds.any (fun t => decide (before < t ∧ t ≤ after)) || becomesSubsidiary

/-- Source: DL 91/2018 [anexo] art. 38 n.º 2 (vigor 2025-12-24). Prior communication of a decision to stop holding a
qualifying holding or to reduce it below 20 %, 30 % or 50 % (was at least, becomes strictly below), or so that the
institution ceases to be a subsidiary. -/
def mustNotifyDecrease (before after : Nat) (beforeQualifying afterQualifying ceasesSubsidiary : Bool) : Bool :=
  (beforeQualifying && !afterQualifying) ||
  thresholds.any (fun t => decide (after < t ∧ t ≤ before)) || ceasesSubsidiary

/-- Source: DL 91/2018 [anexo] art. 38 n.º 3 (vigor 2025-12-24). Last day to report the act completing a project notified
under n.ºs 1 and 2: 15 days from the date it took place. -/
def completionReportDeadline (actDate : Date) : Date := actDate.addDays 15

/-- Reaching exactly a threshold going up is notifiable ("atinja ou exceda"); landing exactly on it going down is not
("inferior a"). -/
theorem threshold_asymmetry :
    mustNotifyIncrease 19999 20000 true true false = true ∧
    mustNotifyDecrease 25000 20000 true true false = false ∧
    mustNotifyDecrease 25000 19999 true true false = true := by decide

/-- Staying inside one band (and keeping qualifying status, no subsidiary change) is never notifiable. -/
theorem inside_band_silent :
    mustNotifyIncrease 20000 29999 true true false = false ∧
    mustNotifyDecrease 29999 20000 true true false = false := by decide

/-! ## Art. 39: assessment of a qualifying holding project -/

/-- Facts about a request for further information: the request day and the answer day (day numbers). -/
structure InfoRequest where
  requestedOn : Nat
  answeredOn : Nat

/-- Day `i` lies in a suspension: after the request, up to and including the answer day. -/
def suspended (reqs : List InfoRequest) (i : Nat) : Bool :=
  reqs.any (fun r => decide (r.requestedOn < i ∧ i ≤ r.answeredOn))

/-- Source: DL 91/2018 [anexo] art. 39 n.º 3 and n.º 4 (vigor 1900-01-01). Reading `Suspension`: the
decision on day `d` is in time up to the last of the 60 working days, not counting days of
suspension, that follow receipt, and of the 120 working days (suspension not excluded) that follow
the initial filing. -/
def inTimeSuspension (cal : Nat → Bool) (initial : Nat) (reqs : List InfoRequest) (d : Nat) : Bool :=
  dentroDeUteis (fun i => cal i && !suspended reqs i) initial 60 d &&
    dentroDeUteis cal initial 120 d

/-- Source: DL 91/2018 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Reading `Restart`: the 60 working days run from the latest
of the receipt and the answers; the 120-working-day cap from the initial filing. -/
def inTimeRestart (cal : Nat → Bool) (initial : Nat) (reqs : List InfoRequest) (d : Nat) : Bool :=
  let start := reqs.foldl (fun s r => max s r.answeredOn) initial
  dentroDeUteis cal start 60 d && dentroDeUteis cal initial 120 d

/-- Source: DL 91/2018 [anexo] art. 39 n.º 5 a) (vigor 1900-01-01). Last day to inform the proposed acquirer of an
opposition: two working days after the decision day and, in any case, before the end of the n.º 3 period `periodEnd`.
`dayIsWorking` is the calendar. -/
def oppositionNoticeInTime (cal : Nat → Bool) (decisionDay noticeDay periodEnd : Nat) : Bool :=
  dentroDeUteis cal decisionDay 2 noticeDay && decide (noticeDay < periodEnd)

/-- The two readings of the 60-day period disagree: receipt on day 0, request on day 50, answer on day 60 (every day
working). On day 71 the suspension reading is out of time (60 counted days plus the 11th), the restart reading in time. -/
theorem suspension_restart_differ :
    inTimeSuspension (fun _ => true) 0 [⟨50, 60⟩] 70 = true ∧
    inTimeSuspension (fun _ => true) 0 [⟨50, 60⟩] 71 = false ∧
    inTimeRestart (fun _ => true) 0 [⟨50, 60⟩] 71 = true := by decide

-- `decide` counts 130 days one by one; without the option: maximum recursion depth reached.
set_option maxRecDepth 100000 in
/-- The 120-working-day cap binds even under suspension: a 90-day suspension keeps the counted days at 40 on day 130, but
the cap is passed. -/
theorem cap_binds_under_suspension :
    inTimeSuspension (fun _ => true) 0 [⟨10, 100⟩] 130 = false ∧
    dentroDeUteis (fun i => !suspended [⟨10, 100⟩] i) 0 60 130 = true := by decide

/-! ## Art. 40 -/

/-- Source: DL 91/2018 [anexo] art. 40 (vigor 1900-01-01). If the art. 38 n.º 3 communication shows a reduction to below
10 % of an e-money institution, the Banco de Portugal must say within 30 working days (from receipt, our reading) whether
the remaining holding is qualifying. Returns whether the duty arises. -/
def mustSayIfStillQualifying (isEmoneyInstitution : Bool) (afterMilliPercent : Nat) : Bool :=
  isEmoneyInstitution && decide (afterMilliPercent < 10000)

/-- Source: DL 91/2018 [anexo] art. 40 (vigor 1900-01-01). The answer is in time up to the last of
the 30 working days that follow receipt of the communication. -/
def stillQualifyingAnswerInTime (cal : Nat → Bool) (receivedDay answerDay : Nat) : Bool :=
  dentroDeUteis cal receivedDay 30 answerDay

/-- With the national holidays, each period ends on a Friday, and Saturday is late: 60 working days
from 15 January 2026, two from the 7th and 30 from the 9th. -/
example :
    let dia := fun m d => Date.toDays ⟨2026, m, d⟩
    [dia 4 10, dia 4 11].map (inTimeSuspension calendario.biz (dia 1 15) []) = [true, false] ∧
    [dia 4 10, dia 4 11].map (inTimeRestart calendario.biz (dia 1 15) []) = [true, false] ∧
    [dia 1 9, dia 1 10].map (oppositionNoticeInTime calendario.biz (dia 1 7) · (dia 2 1)) =
      [true, false] ∧
    [dia 2 20, dia 2 21].map (stillQualifyingAnswerInTime calendario.biz (dia 1 9)) =
      [true, false] := by
  decide +kernel

/-- The duty does not arise for payment institutions, nor at exactly 10 %. -/
theorem art40_scope :
    mustSayIfStillQualifying false 5000 = false ∧ mustSayIfStillQualifying true 10000 = false ∧
    mustSayIfStillQualifying true 9999 = true := by decide

/-! ## Art. 42 -/

/-- Source: DL 91/2018 [anexo] art. 42 n.ºs 1 and 2 (vigor 1900-01-01). The Banco de Portugal may, at any time, declare a
holding qualifying if it learns of relevant acts or facts whose communication was omitted or incorrect, or of acts or facts
that may change the holder's influence on management. -/
def mayDeclareQualifying (omittedOrIncorrectCommunication influenceMayHaveChanged : Bool) : Bool :=
  omittedOrIncorrectCommunication || influenceMayHaveChanged

/-- Source: DL 91/2018 [anexo] art. 42 n.º 3 (vigor 1900-01-01). When the assessment is requested by the interested party,
last day of the decision: 30 days from receipt of the request, extendable by interruptions under art. 9. -/
def qualifyingDecisionDeadline (receivedOn : Date) (interruptions : List Nat) : Date :=
  interruptedDue (receivedOn.addDays 30) interruptions

/-- That 30-day term is of the kind art. 9 n.º 2 interrupts, so it can run to at most 90 days. -/
theorem qualifying_decision_at_most_90 (receivedOn : Date) (interruptions : List Nat) :
    qualifyingDecisionDeadline receivedOn interruptions =
      (receivedOn.addDays 30).addDays (min interruptions.sum 60) ∧
    interruptible (.days 30) = true := ⟨rfl, rfl⟩

end Law.Acts.DL_91_2018.P001
