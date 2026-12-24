import Law.Common

/-!
# DL 20-A/2023 (Portugal 2030 funds): personal data, calls, beneficiaries, eligible expenses, applications

## Articles formalized
Corpo: 7 (n.ºs 1, 2, 4, 7: personal data), 12 (calls for applications), 14 (eligibility of applicants and beneficiaries),
15 (obligations of beneficiaries), 16 (impediments and conditions of access), 20 (eligible expenses), 21 (double
financing), 23 (forms of application), 25 (decision on applications), 27 (lapse and revocation of the approval).

## Modelling choices and readings
* Dates are `Law.Date`. Periods in days run in working days, without the day of the event (art. 9
  n.ºs 1 and 2: «contam-se por dias úteis»). In arts. 25 and 27 a day is a `Nat`, the index of a
  working day, so a period of n days from day t ends on day t + n. A trigger on a closed day takes
  the index of the working day before it, and an act on a closed day the index of the next one.
  Weekends and holidays have no index, so the transfer of n.º 3 needs nothing more for them. If the
  service is closed on a working day that is the last one, the period ends on the next index; the
  module does not represent this. In art. 12 days are calendar day numbers and
  `isBiz` says which are working days.
* Periods of years use `addYears` (29 February becomes 28 February in a non-leap year); the last day
  is the same calendar day n years later, inclusive.
* Art. 7 n.º 4: «podendo ser conservados pelo prazo máximo de sete anos» has two readings
  (`LeituraConservacao`).
* Money is in cents (`Cents`), percentages of capital are in milli-percent (`Rate`).
* Facts left to judgment (conflict of interest, "garantia idónea", "motivo justificado", risk of non-compliance of
  future payments, strategic importance, "elevada procura") are `Bool` inputs. The text of other acts the statute cites
  (Reg. (UE) 2021/1060, 2018/1046, 651/2014, Portaria 851/2010, DL 5/2023) is not encoded.
* Art. 12 n.º 4: "Aos avisos previstos na subalínea i) da alínea a) e na subalínea i) da alínea b)" is read as either
  (prequalification, or strategies and action plans) may leave out the elements e), f), g), j), k), n), o).
  N.º 4 names them with «nomeadamente»; the list is read as closed.
  Art. 12 n.º 8 a): "até cinco dias úteis antes" is counted back from the closing day: at least five
  business days in [change day, closing day); the
  business-day calendar is a parameter. "Prazo inicialmente fixado" is the number of working days
  from opening to closing.
* Art. 14 n.º 1: b) and c) are checked only at approval and at each payment. Alínea d) is also out
  of the rule «desde a data da apresentação da candidatura»: the specific regulation fixes its
  terms, so the stages at which it is due are an argument. The others are checked from the
  application.
* Art. 15 n.º 1 c): the five years are counted "a contar de 31 de dezembro" of the year of the last payment, so the
  documents are kept until 31 December of that year plus five. Art. 15 n.º 9 does not say how the proportion is computed;
  it is taken as paid amount times days of breach over days of the maintenance period, rounded down.
* Art. 16 n.ºs 1 and 3: the bar runs from the day of the final conviction to the same day three years later, inclusive,
  or to the end of the longer period resulting from the sentence. The "dois anos anteriores à apresentação da candidatura"
  of n.º 3 is applied to the date of the final conviction for unlawful dismissal. N.º 4: the three years after the revocation
  decision are the period in which access requires a guarantee. N.ºs 13 and 14 give the entity (or its contractor) the
  same impediment or condition as the majority owner (or contractor): the worse of the two.
  N.º 12 (extension to office-holders) is not encoded. The dispensation of n.º 8 lifts only the
  guarantee of n.ºs 4 to 6; the condition of n.º 2 follows the EU regulation and stays.
* Art. 20 n.º 2 and 8: n.º 8 replaces only the last day (31 December 2030) when the programme has mobilised at least 10 %
  of its allocation for the new priorities; the first day (1 January 2021) stays. Expenses must be both incurred and paid
  in the window. N.º 5 d) with n.º 6: payments to participants (bolsas, subsídios) are never eligible in cash.
  N.º 9: in State-aid regimes the exclusion of recoverable VAT does not apply.
* Art. 20 n.º 3: the cap of a) applies to the total eligible (rents plus insurance premiums), not only to rents. The
  proportion of b) is days of the co-financed operation over days of the contract.
* Art. 21 n.º 1: "e o montante de financiamento não exceda 100 %" is a condition of the exception (together with
  the permission of the European rules). Without co-financing elsewhere nothing is checked here.
* Art. 23 n.º 6: the three alternatives joined by "ou" are encoded literally (`independentLiteral`), and also
  as the stricter reading that also requires no link through a natural person (`independentStrict`).
* Art. 25: the 60 days start on the closing day (or the end of the selection phase, or the day of submission). The
  hearing period is added, the extension is at most 30 days, there is at most one suspension, and the notification
  is due five days after the decision.
* Art. 27 n.º 3 sets no limit to the extension of the periods; none is assumed.

## Findings
None.

## Remarks that are not findings
* `independentLiteral_weaker`: read literally, the three limbs of art. 23 n.º 6 are alternatives, so a holding of 50 %
  with votes still counts as independent when there is no link through a natural person.
* `lease_gap`: art. 20 n.º 3 a) and b) leave out a contract without a purchase option, whose minimum period is
  below the useful life of the asset but whose duration is not below it.
* `deadline_max`: counting hearing, extension and one suspension of at most 10 days, the decision of
  art. 25 can come up to 100 working days (plus the hearing period) after the starting day. It can
  come later if a longer period for the additional elements is justified and accepted (n.º 5).

## Left out
Art. 7 n.ºs 3, 5, 6 (references to other laws and general duties of care); art. 12 n.º 1 c) and n.º 2 content as free text
beyond the list of elements; art. 14 n.ºs 5 to 8 (access to registers, risk assessment); art. 15 n.º 1 a), b), d) to l) and
n.º 2 a), b), n.º 3 (general duties); art. 16 n.º 12, n.º 15 (facts of earlier programming periods)
and the content of the EU exclusion criteria; art. 23 n.º 1 (individual, cooperation and integrated
applications), n.º 5 (all the members of a CIF are beneficiaries) and n.º 2 texts on payments and
joint liability; art. 25 n.º 7 contents of the approval (only their effect in n.ºs 8 and 9 is
encoded).
-/

namespace Law.Acts.DL_20_A_2023.P001

open Law

/-! ## Helpers -/

/-- Date n years later (29 February becomes 28 February when the target year is not a leap year). -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap y = false then ⟨y, 2, 28⟩ else ⟨y, t.m, t.d⟩

/-- The later of two dates. -/
def laterDate (a b : Date) : Date := if a ≤ b then b else a

theorem laterDate_ge_left (a b : Date) : a ≤ laterDate a b := by
  unfold laterDate
  split
  · assumption
  · exact Nat.le_refl _

theorem laterDate_ge_right (a b : Date) : b ≤ laterDate a b := by
  unfold laterDate
  split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.le_of_lt (Nat.not_le.mp h)

/-! ## Article 7: personal data -/

/-- Source: DL 20-A/2023 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Processing by the managing bodies is allowed when necessary for the specific purposes of their competences and for the obligations under the decree-law. -/
def bodyMayProcess (necessaryForCompetence forLegalObligations : Bool) : Bool :=
  necessaryForCompetence && forLegalObligations

/-- Source: DL 20-A/2023 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Beneficiaries process the personal data of effective owners, subcontractors, participants and recipients only when necessary to comply with their obligations. -/
def beneficiaryMayProcess (necessaryForObligations : Bool) : Bool := necessaryForObligations

/-- Source: DL 20-A/2023 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Latest day of retention: seven years after the Commission accepts the final performance report, or the longer period of national or European rules. -/
def retentionLimit (finalReportAccepted : Date) (otherRuleEnd : Option Date) : Date :=
  match otherRuleEnd with
  | some o => laterDate (addYears finalReportAccepted 7) o
  | none => addYears finalReportAccepted 7

/-- Readings of «podendo ser conservados pelo prazo máximo de sete anos» (art. 7 n.º 4). -/
inductive LeituraConservacao
  /-- the limit is a cap on the time during which the obligation lasts -/
  | soEnquantoDuraAObrigacao
  /-- the data may be kept up to the limit even after the obligation ends -/
  | ateAoLimite

/-- Source: DL 20-A/2023 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Whether the data may still be
kept; in both readings never past the retention limit. -/
def mayKeepData (l : LeituraConservacao) (obligationStillLasts : Bool) (today limit : Date) :
    Bool :=
  match l with
  | .soEnquantoDuraAObrigacao => obligationStillLasts && decide (today ≤ limit)
  | .ateAoLimite => decide (today ≤ limit)

/-- How the data are accessed. -/
inductive DataAccess | identified | pseudonymised
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 7 n.º 7 (vigor 1900-01-01). Pseudonymised or coded data must be used whenever the direct identity of the data subjects is not relevant. -/
def requiredAccess (identityRelevant : Bool) : DataAccess :=
  if identityRelevant then .identified else .pseudonymised

theorem retention_at_least_seven_years (d : Date) (o : Option Date) :
    addYears d 7 ≤ retentionLimit d o := by
  unfold retentionLimit
  cases o with
  | none => exact Nat.le_refl _
  | some x => exact laterDate_ge_left _ _

theorem retention_respects_longer_rule (d x : Date) : x ≤ retentionLimit d (some x) :=
  laterDate_ge_right _ _

theorem keep_implies_within_limit (r : LeituraConservacao) (b : Bool) (t l : Date)
    (h : mayKeepData r b t l = true) : t ≤ l := by
  cases r <;> simp_all [mayKeepData]

/-- The readings differ only after the obligation ends. -/
theorem leituras_conservacao_iguais (t l : Date) :
    mayKeepData .soEnquantoDuraAObrigacao true t l = mayKeepData .ateAoLimite true t l := by
  simp [mayKeepData]

/-! ## Article 12: calls for applications -/

/-- Nature of a call (n.º 1 a)). -/
inductive Natureza | preQualificacao | concurso | convite
  deriving DecidableEq, Repr

/-- Scope of a call (n.º 1 b)). -/
inductive Ambito | estrategias | operacoes
  deriving DecidableEq, Repr

/-- The elements a) to p) of n.º 2. -/
inductive AvisoElement | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p
  deriving DecidableEq, Repr

def allAvisoElements : List AvisoElement :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p]

/-- The elements that n.º 4 names as omissible: e) to g), j), k), n), o). «Nomeadamente» leaves the
list open; here it is read as closed. -/
def omittableElements : List AvisoElement := [.e, .f, .g, .j, .k, .n, .o]

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 4 (vigor 2026-08-14). Calls of pre-qualification or for strategies and action plans may leave out the elements e) to g), j), k), n) and o) of n.º 2. -/
def mayOmit (nat : Natureza) (amb : Ambito) (x : AvisoElement) : Bool :=
  (decide (nat = .preQualificacao) || decide (amb = .estrategias)) && decide (x ∈ omittableElements)

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 2 (vigor 2026-08-14). A call is complete when it
contains every element a) to p), except those that n.º 4 lets it omit and c), due only «quando
relevante». -/
def avisoComplete (nat : Natureza) (amb : Ambito) (territorialRelevant : Bool)
    (present : AvisoElement → Bool) : Bool :=
  allAvisoElements.all fun x =>
    present x || mayOmit nat amb x || (decide (x = .c) && !territorialRelevant)

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 1 a) iii) (vigor 2026-08-14). An invitation is allowed only in duly justified cases. -/
def naturezaAllowed (nat : Natureza) (conviteJustified : Bool) : Bool :=
  match nat with
  | .convite => conviteJustified
  | _ => true

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 3 (vigor 2026-08-14). Calls to register aid applications are calls of pre-qualification. -/
def auxilioRegistryAllowed (nat : Natureza) : Bool := decide (nat = .preQualificacao)

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 5 (vigor 2026-08-14). The annual calendar of calls is updated at least three times a year. -/
def calendarUpdatedEnough (updatesInYear : Nat) : Bool := decide (3 ≤ updatesInYear)

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 6 (vigor 2026-08-14). Without specific regulation the elements of art. 11 and those the decree-law requires of it go in the call. -/
def regulationElementsInCall (hasSpecificRegulation : Bool) : Bool := !hasSpecificRegulation

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 7 (vigor 2026-08-14). Without specific regulation a call needs approval of the CIC Portugal 2030, except technical assistance and compensation for additional costs or lost income under the FEAMPA regulation. -/
def callNeedsCICApproval (hasSpecificRegulation technicalAssistance feampaCompensation : Bool) : Bool :=
  !hasSpecificRegulation && !(technicalAssistance || feampaCompensation)

/-- Opening and closing day of the period for submitting applications. -/
structure SubmissionPeriod where
  openDay : Nat
  closeDay : Nat
  deriving Repr

/-- Business days in (c, e]. -/
def bizDaysBetween (isBiz : Nat → Bool) (c e : Nat) : Nat :=
  ((List.range (e - c)).filter (fun k => isBiz (c + 1 + k))).length

/-- Business days in [c, e): those of a minimum notice given on `c` for an act of `e`. -/
def bizDaysBefore (isBiz : Nat → Bool) (c e : Nat) : Nat :=
  ((List.range (e - c)).filter (fun k => isBiz (c + k))).length

/-- Extension of the submission period: changed at least five business days before closing, counted
back («até cinco dias úteis antes da data prevista para o seu encerramento»), and for at most as
many working days as the initial period had.

Source: DL 20-A/2023 [corpo] art. 12 n.º 8 a) (vigor 2026-08-14), art. 9 n.ºs 1, 2 (vigor
1900-01-01), counted back. -/
def extensionByAuthorityAllowed (isBiz : Nat → Bool) (p : SubmissionPeriod)
    (changeDay newClose : Nat) : Bool :=
  decide (5 ≤ bizDaysBefore isBiz changeDay p.closeDay) && decide (p.closeDay ≤ newClose) &&
    decide (bizDaysBetween isBiz p.closeDay newClose ≤ bizDaysBetween isBiz p.openDay p.closeDay)

/-- For a period that closes on Friday 20 March 2026, a change on Sunday the 15th is too late and
one on Friday the 13th is not (Monday to Friday, no holidays). -/
example :
    let isBiz : Nat → Bool := fun day => (Date.ofDays day).weekday < 5
    let period : SubmissionPeriod := ⟨Date.toDays ⟨2026, 3, 2⟩, Date.toDays ⟨2026, 3, 20⟩⟩
    let newClose := Date.toDays ⟨2026, 3, 27⟩
    let change := fun day => extensionByAuthorityAllowed isBiz period day newClose
    change (Date.toDays ⟨2026, 3, 15⟩) = false ∧ change (Date.toDays ⟨2026, 3, 13⟩) = true := by
  decide +kernel

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 8 b) (vigor 2026-08-14). Exceptional, unforeseeable and justified changes; those touching a strategic or specific objective or the eligible beneficiaries need prior authorisation of the Government members. -/
def exceptionalChangeAllowed (exceptionalAndJustified touchesObjectiveOrBeneficiaries priorAuthorisation : Bool) : Bool :=
  exceptionalAndJustified && (!touchesObjectiveOrBeneficiaries || priorAuthorisation)

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 9 (vigor 2026-08-14). An amended call is republished the same way as the original and states the reasons of the change. -/
def amendedCallValid (republishedSameWay reasonsStated : Bool) : Bool := republishedSameWay && reasonsStated

/-- Source: DL 20-A/2023 [corpo] art. 12 n.º 10 (vigor 2026-08-14). When an exceptional change
affects admissibility or selection, the call is extended by at least 10 days, which are working days
(art. 9 n.º 1). -/
def extensionOk (isBiz : Nat → Bool) (changeAffectsAdmissibilityOrSelection : Bool)
    (oldClose newClose : Nat) : Bool :=
  !changeAffectsAdmissibilityOrSelection || decide (10 ≤ bizDaysBetween isBiz oldClose newClose)

/-- The all-business-days calendar. -/
def allDays : Nat → Bool := fun _ => true

theorem omittable_needs_light_call (x : AvisoElement) (hx : x ∈ omittableElements) :
    mayOmit .preQualificacao .operacoes x = true := by
  unfold mayOmit
  simp [hx]

theorem concurso_operacoes_may_omit_nothing (x : AvisoElement) :
    mayOmit .concurso .operacoes x = false := by
  unfold mayOmit
  simp

theorem omittable_exactly_seven : omittableElements.length = 7 := by decide

/-- Working days add up over consecutive intervals. -/
theorem bizDaysBetween_add (isBiz : Nat → Bool) {a b c : Nat} (hab : a ≤ b) (hbc : b ≤ c) :
    bizDaysBetween isBiz a c = bizDaysBetween isBiz a b + bizDaysBetween isBiz b c := by
  have h : c - a = (b - a) + (c - b) := by omega
  have e (k : Nat) : a + 1 + ((b - a) + k) = b + 1 + k := by omega
  simp [bizDaysBetween, h, List.range_add, List.filter_append, List.filter_map,
    Function.comp_def, e]

/-- With the longest extension the submission period has at most twice the working days. -/
theorem extension_total_at_most_double (isBiz : Nat → Bool) (p : SubmissionPeriod) (c n : Nat)
    (ho : p.openDay ≤ p.closeDay) (h : extensionByAuthorityAllowed isBiz p c n = true) :
    bizDaysBetween isBiz p.openDay n ≤ 2 * bizDaysBetween isBiz p.openDay p.closeDay := by
  unfold extensionByAuthorityAllowed at h
  simp at h
  have := bizDaysBetween_add isBiz ho h.1.2
  omega

theorem extension_needs_five_business_days (isBiz : Nat → Bool) (p : SubmissionPeriod) (c n : Nat)
    (h : extensionByAuthorityAllowed isBiz p c n = true) :
    5 ≤ bizDaysBefore isBiz c p.closeDay := by
  unfold extensionByAuthorityAllowed at h
  simp at h
  exact h.1.1

/-- A change on the closing day itself can never extend the period. -/
theorem no_extension_on_closing_day (isBiz : Nat → Bool) (p : SubmissionPeriod) (n : Nat) :
    extensionByAuthorityAllowed isBiz p p.closeDay n = false := by
  unfold extensionByAuthorityAllowed bizDaysBefore
  simp

/-! ## Article 14: eligibility of applicants and beneficiaries -/

/-- The moments at which the requirements are checked. -/
inductive Stage | application | approval | payment | execution
  deriving DecidableEq, Repr

/-- Whether each requirement of n.º 1 is met (letters as in the statute). -/
structure Requirements where
  registered : Bool           -- a)
  taxAndSocialSecurityOk : Bool -- b)
  refundsOk : Bool            -- c)
  legallyAuthorised : Bool    -- d)
  resources : Bool            -- e)
  financiallySound : Bool     -- f)
  trainingOk : Bool           -- g)
  bankAccount : Bool          -- h)
  noCapitalLink : Bool        -- i)
  notBarred : Bool            -- j)
  noRecoveryInjunction : Bool -- k)
  notInsolvent : Bool         -- l)
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 14 n.º 1 (vigor 2026-08-14). The requirements hold from the
application to the conclusion, except b) and c), checked at approval and at the payments, and d),
due at the stages that the specific regulation fixes (`authorisationDue`). -/
def requirementsHold (authorisationDue : Stage → Bool) (s : Stage) (r : Requirements) : Bool :=
  let bc := match s with
    | .approval | .payment => r.taxAndSocialSecurityOk && r.refundsOk
    | _ => true
  r.registered && bc && (!authorisationDue s || r.legallyAuthorised) && r.resources &&
    r.financiallySound && r.trainingOk && r.bankAccount && r.noCapitalLink && r.notBarred &&
    r.noRecoveryInjunction && r.notInsolvent

/-- Source: DL 20-A/2023 [corpo] art. 14 n.º 1 i) (vigor 2026-08-14). The capital link: holding more than 50 % (milli-percent) now or in the last three years, by the person, spouse, or ascendants and descendants of first degree, of an entity with unregularised refunds. -/
def capitalLinkBars (share : Rate) (heldNowOrInLastThreeYears entityIrregular : Bool) : Bool :=
  decide (share > 50000) && heldNowOrInLastThreeYears && entityIrregular

/-- Source: DL 20-A/2023 [corpo] art. 14 n.º 2 (vigor 2026-08-14). Training certification under Portaria 851/2010 counts as certification. -/
def isCertified (underPortaria851 otherCertification : Bool) : Bool := underPortaria851 || otherCertification

/-- Source: DL 20-A/2023 [corpo] art. 14 n.º 1 g) (vigor 2026-08-14). A training entity must be certified (or use certified ones) where certification is required, except education institutions and entities recognised by the competent bodies (n.º 3). -/
def trainingRequirementMet (doesTraining certificationRequired exemptEntity certified : Bool) : Bool :=
  !doesTraining || !certificationRequired || exemptEntity || certified

/-- Source: DL 20-A/2023 [corpo] art. 14 n.º 4 (vigor 2026-08-14). A contract with a certified training entity is in writing, lists the services in detail, and the invoicing links expenses to the co-financed activities. -/
def trainingContractValid (inWriting detailedServices invoicingLinksExpenses : Bool) : Bool :=
  inWriting && detailedServices && invoicingLinksExpenses

theorem payment_implies_application (due : Stage → Bool) (r : Requirements)
    (hd : due .application = true → due .payment = true) :
    requirementsHold due .payment r = true → requirementsHold due .application r = true := by
  unfold requirementsHold
  cases h : due .application <;> cases r <;> simp_all

theorem approval_same_as_payment (due : Stage → Bool) (r : Requirements)
    (hd : due .approval = due .payment) :
    requirementsHold due .approval r = requirementsHold due .payment r := by
  simp [requirementsHold, hd]

/-- Tax or refund arrears are invisible at application and execution, and block approval and
payment. -/
theorem arrears_only_bite_at_approval_and_payment (due : Stage → Bool) :
    let r : Requirements :=
      ⟨true, false, true, true, true, true, true, true, true, true, true, true⟩
    requirementsHold due .application r = true ∧ requirementsHold due .execution r = true ∧
    requirementsHold due .approval r = false ∧ requirementsHold due .payment r = false := by
  simp [requirementsHold]

/-- An applicant without the legal authorisation of d) is refused at the application only if the
specific regulation asks for it at that stage. -/
theorem habilitacao_so_quando_devida (due : Stage → Bool) :
    let r : Requirements :=
      ⟨true, true, true, false, true, true, true, true, true, true, true, true⟩
    requirementsHold due .application r = !due .application := by
  simp [requirementsHold]

/-! ## Article 15: obligations of beneficiaries -/

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 1 c) (vigor 1900-01-01). Documents are kept until 31 December of the fifth year after the year of the last payment, or the longer period of national or State-aid rules. -/
def documentRetentionEnd (lastPaymentYear : Nat) (longerRuleEnd : Option Date) : Date :=
  match longerRuleEnd with
  | some o => laterDate ⟨lastPaymentYear + 5, 12, 31⟩ o
  | none => ⟨lastPaymentYear + 5, 12, 31⟩

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 1 c) (vigor 1900-01-01). Documents must still be kept on a day when the period has not ended, or has been interrupted by judicial proceedings or at the request of the Commission. -/
def mustStillKeepDocuments (today end_ : Date) (interrupted : Bool) : Bool := decide (today ≤ end_) || interrupted

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 1 m) (vigor 1900-01-01). The same application cannot be submitted again while the decision is pending or was favourable, unless it was withdrawn. -/
def resubmissionAllowed (decisionPending decisionFavourable withdrawn : Bool) : Bool :=
  withdrawn || !(decisionPending || decisionFavourable)

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 2 c) (vigor 1900-01-01). A video of at least one minute is mandatory when the eligible financed cost is above 500 000 EUR (in cents). -/
def videoRequired (eligibleFinancedCost : Cents) : Bool := decide (eligibleFinancedCost > 50000000)

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 2 d) (vigor 1900-01-01). A communication event is mandatory when the total cost is above 10 000 000 EUR (in cents) or the operation is of strategic importance. -/
def communicationEventRequired (totalCost : Cents) (strategic : Bool) : Bool :=
  decide (totalCost > 1000000000) || strategic

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Subsidiary liability for the refund falls on office-holders and managers in office at the date of the facts. -/
def subsidiarilyLiable (isOfficerOrManager : Bool) (officeStart : Date) (officeEnd : Option Date) (factDate : Date) : Bool :=
  isOfficerOrManager && decide (officeStart ≤ factDate) &&
    (match officeEnd with | some e => decide (factDate ≤ e) | none => true)

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Productive investment is investment in fixed capital or intangible assets of the company aimed at producing goods or services. -/
def isProductiveInvestment (fixedOrIntangibleAsset producesGoodsOrServices : Bool) : Bool :=
  fixedOrIntangibleAsset && producesGoodsOrServices

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Years of maintenance of the investment: three for SME investments, five for investments of non-SMEs or in infrastructure. -/
def maintenanceYears (sme infrastructure : Bool) : Nat := if sme && !infrastructure then 3 else 5

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 7 (vigor 1900-01-01). The periods of n.º 5 may be longer when European or State-aid rules say so. -/
def maintenanceYearsWith (sme infrastructure : Bool) (longerYears : Option Nat) : Nat :=
  match longerYears with
  | some l => max l (maintenanceYears sme infrastructure)
  | none => maintenanceYears sme infrastructure

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 5 (vigor 1900-01-01). The maintenance period starts on the payment of the final balance. -/
def maintenanceEnd (sme infrastructure : Bool) (finalBalancePaid : Date) (longerYears : Option Nat) : Date :=
  addYears finalBalancePaid (maintenanceYearsWith sme infrastructure longerYears)

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 8 (vigor 1900-01-01). During the maintenance period the beneficiary must not cease or relocate out of the NUTS II region, change ownership of infrastructure with undue advantage, or substantially change the operation. -/
def maintenanceBreached (ceasedOrRelocatedOutOfRegion undueAdvantageOwnershipChange substantialChange : Bool) : Bool :=
  ceasedOrRelocatedOutOfRegion || undueAdvantageOwnershipChange || substantialChange

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 9 (vigor 1900-01-01). The refund is proportional to the part of the maintenance period in which the obligations were not met. -/
def proportionalRefund (paid : Cents) (daysBreached periodDays : Nat) : Cents :=
  if periodDays = 0 then 0 else paid * ((min daysBreached periodDays : Nat) : Int) / (periodDays : Int)

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 10 (vigor 1900-01-01). For relocation under art. 14 n.º 16 of Reg. 651/2014 the whole contribution is refunded, not a proportion. -/
def stateAidRelocationRefund (contribution : Cents) (relocated : Bool) : Cents := if relocated then contribution else 0

/-- Source: DL 20-A/2023 [corpo] art. 15 n.º 11 (vigor 1900-01-01). ESF+ or JTF beneficiaries under State-aid rules for employment and qualification support must keep the supported activity, otherwise the support is refunded. -/
def employmentSupportRefundDue (esfOrJtf stateAidRules activityKept : Bool) : Bool :=
  esfOrJtf && stateAidRules && !activityKept

theorem documents_kept_at_least_five_years (y : Nat) (o : Option Date) :
    (⟨y + 5, 12, 31⟩ : Date) ≤ documentRetentionEnd y o := by
  unfold documentRetentionEnd
  cases o with
  | none => exact Nat.le_refl _
  | some x => exact laterDate_ge_left _ _

theorem maintenance_five_unless_sme_non_infra (sme infra : Bool) :
    maintenanceYears sme infra = 3 ↔ (sme = true ∧ infra = false) := by
  cases sme <;> cases infra <;> simp [maintenanceYears]

theorem maintenance_never_below_statute (sme infra : Bool) (l : Option Nat) :
    maintenanceYears sme infra ≤ maintenanceYearsWith sme infra l := by
  unfold maintenanceYearsWith
  cases l with
  | none => exact Nat.le_refl _
  | some x => exact Nat.le_max_right _ _

theorem refund_zero_without_breach (paid : Cents) (p : Nat) : proportionalRefund paid 0 p = 0 := by
  unfold proportionalRefund
  simp

theorem refund_full_when_whole_period (paid : Cents) (p : Nat) (hp : p ≠ 0) :
    proportionalRefund paid p p = paid := by
  unfold proportionalRefund
  simp [hp]

theorem refund_le_paid (paid : Cents) (hpaid : 0 ≤ paid) (d p : Nat) : proportionalRefund paid d p ≤ paid := by
  unfold proportionalRefund
  split
  · exact hpaid
  · rename_i hp
    have hk : (((min d p : Nat)) : Int) ≤ (p : Int) := by omega
    have hp0 : (0 : Int) < (p : Int) := by omega
    apply Int.ediv_le_of_le_mul hp0
    exact Int.mul_le_mul_of_nonneg_left hk hpaid |> fun h => by rw [Int.mul_comm paid] at h; rw [Int.mul_comm]; exact h

theorem state_aid_relocation_refund_is_whole (c : Cents) : stateAidRelocationRefund c true = c := rfl

/-- The 500 000 EUR threshold is a strict one: exactly 500 000 EUR needs no video. -/
theorem video_threshold_strict : videoRequired 50000000 = false ∧ videoRequired 50000001 = true := by decide

theorem retention_longer_rule_wins (y : Nat) (o : Date) : o ≤ documentRetentionEnd y (some o) :=
  laterDate_ge_right _ _

/-! ## Article 16: impediments and conditions of access -/

/-- Access of an entity to European funds. -/
inductive Access | free | conditioned | barred
  deriving DecidableEq, Repr

def Access.rank : Access → Nat
  | .free => 0
  | .conditioned => 1
  | .barred => 2

/-- The worse of two accesses. -/
def Access.join (a b : Access) : Access := if a.rank ≤ b.rank then b else a

/-- A final conviction: date of the res judicata and the end of a longer period arising from the sentence, if any. -/
structure Conviction where
  finalDate : Date
  sentenceBarEnd : Option Date
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Last day of the bar: three years after the final conviction, unless the sentence results in a longer period. -/
def Conviction.barEnd (c : Conviction) : Date :=
  match c.sentenceBarEnd with
  | some e => laterDate (addYears c.finalDate 3) e
  | none => addYears c.finalDate 3

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Barred on the day if convicted by final decision for facts involving European funds and within the period. -/
def Conviction.barredOn (c : Conviction) (today : Date) : Bool :=
  decide (c.finalDate ≤ today) && decide (today ≤ c.barEnd)

/-- Facts about an entity for art. 16. -/
structure Facts where
  fundsCrime : Option Conviction                -- n.º 1
  euExclusion : Access                          -- n.º 2: what Reg. 2018/1046 yields
  labourConviction : Option Conviction          -- n.º 3, child labour or discrimination
  dismissalConviction : Option Conviction       -- n.º 3, unlawful dismissal of pregnant, puerperal or breastfeeding workers
  refusedControlRevoked : Option Date           -- n.º 4: date of the revocation decision
  indictedOrComplaint : Bool                    -- n.º 5
  conflictOfInterest : Bool                     -- n.º 6
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 3 (vigor 1900-01-01). The dismissal limb only counts when the conviction was within the two years before the application. -/
def dismissalCounts (c : Conviction) (application : Date) : Bool :=
  decide (c.finalDate ≤ application) && decide (application ≤ addYears c.finalDate 2)

def optBarred (o : Option Conviction) (today : Date) : Bool :=
  match o with
  | some c => c.barredOn today
  | none => false

/-- Source: DL 20-A/2023 [corpo] art. 16 n.ºs 1 to 6 (vigor 1900-01-01). Access status on a day before any dispensation: barred by a conviction (n.ºs 1, 3), by the EU rules (n.º 2), or conditioned to a guarantee (n.ºs 4, 5, 6). -/
def baseAccess (f : Facts) (today application : Date) : Access :=
  let dismissalBar := match f.dismissalConviction with
    | some c => dismissalCounts c application && c.barredOn today
    | none => false
  let barred := optBarred f.fundsCrime today || optBarred f.labourConviction today || dismissalBar
  let refusal := match f.refusedControlRevoked with
    | some d => decide (d ≤ today) && decide (today ≤ addYears d 3)
    | none => false
  let guaranteeCase := refusal || f.indictedOrComplaint || f.conflictOfInterest
  if barred then Access.barred
  else if f.euExclusion = .barred then .barred
  else if guaranteeCase || f.euExclusion = .conditioned then .conditioned
  else .free

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 8 (vigor 1900-01-01). What is left when the paying body
dispenses the guarantee: the facts of n.ºs 4 to 6, the only ones that require it, no longer
count. -/
def Facts.dispense (f : Facts) (guaranteeDispensed : Bool) : Facts :=
  if guaranteeDispensed then
    { f with refusedControlRevoked := none, indictedOrComplaint := false,
             conflictOfInterest := false }
  else f

/-- Source: DL 20-A/2023 [corpo] art. 16 n.ºs 1 to 8 (vigor 1900-01-01). Own access status of an
entity on a day, after a possible dispensation of the guarantee. -/
def ownAccess (f : Facts) (today application : Date) (guaranteeDispensed : Bool) : Access :=
  baseAccess (f.dispense guaranteeDispensed) today application

/-- Source: DL 20-A/2023 [corpo] art. 16 n.ºs 13 and 14 (vigor 1900-01-01). An entity majority-owned by a barred or conditioned entity, or that uses (with evidence) such a contractor, is impeded or conditioned like it. -/
def effectiveAccess (own owner contractor : Access) : Access := own.join (owner.join contractor)

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 8 (vigor 1900-01-01). The paying body may dispense the guarantee when the situation involves no risk of non-compliance of future payments. -/
def guaranteeDispensable (noRiskForFuturePayments : Bool) : Bool := noRiskForFuturePayments

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 7 (vigor 1900-01-01). The guarantee is provided per payment and stays valid until the final balance is approved or the support refunded. -/
def guaranteeValid (finalBalanceApprovedBefore refunded : Bool) : Bool := !finalBalanceApprovedBefore && !refunded

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 9 (vigor 1900-01-01). When executed, the guarantee is reduced to the refund found due in the final balance. -/
def executableGuarantee (guarantee refundDue : Cents) : Cents := min guarantee (max 0 refundDue)

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 10 (vigor 1900-01-01). An annual reimbursement payment may be requested, for other operations, by entities with a conflict of interest or a criminal complaint (and no indictment), after a verification finding no similar situation. -/
def annualReimbursementAllowed (conflictOrComplaint indicted otherOperation verificationFindsNone : Bool) : Bool :=
  conflictOrComplaint && !indicted && otherOperation && verificationFindsNone

/-- Source: DL 20-A/2023 [corpo] art. 16 n.º 11 (vigor 1900-01-01). The annual reimbursement is paid without guarantee, deducting what was already received. -/
def annualReimbursementPayable (requested alreadyReceived : Cents) : Cents := max 0 (requested - alreadyReceived)

theorem Access.join_comm (a b : Access) : a.join b = b.join a := by
  cases a <;> cases b <;> rfl

theorem Access.join_assoc (a b c : Access) : (a.join b).join c = a.join (b.join c) := by
  cases a <;> cases b <;> cases c <;> rfl

theorem Access.join_self (a : Access) : a.join a = a := by cases a <;> rfl

theorem Access.free_join (a : Access) : Access.free.join a = a := by cases a <;> rfl

/-- Dispensing the guarantee leaves a barred entity barred, and bars no other. -/
theorem dispensed_guarantee_leaves_bar (f : Facts) (t a : Date) (g : Bool) :
    ownAccess f t a g = .barred ↔ baseAccess f t a = .barred := by
  cases g
  · rfl
  · simp only [ownAccess, Facts.dispense, baseAccess, if_true]
    repeat' split
    all_goals simp_all

/-- The dispensation of n.º 8 never frees an entity that n.º 2 conditions. -/
theorem dispensa_nao_levanta_n2 (f : Facts) (t a : Date) (g : Bool)
    (h : f.euExclusion = .conditioned) : ownAccess f t a g ≠ .free := by
  have h' : (f.dispense g).euExclusion = .conditioned := by cases g <;> exact h
  simp [ownAccess, baseAccess, h']
  repeat' split
  all_goals simp

theorem effective_at_least_own (own o c : Access) : own.rank ≤ (effectiveAccess own o c).rank := by
  cases own <;> cases o <;> cases c <;> decide

/-- The bar of n.º 1 covers the third anniversary of the final conviction and ends the day after, absent a longer sentence. -/
theorem bar_last_day_n1 :
    let c : Conviction := ⟨⟨2024, 5, 10⟩, none⟩
    c.barredOn ⟨2027, 5, 10⟩ = true ∧ c.barredOn ⟨2027, 5, 11⟩ = false ∧ c.barredOn ⟨2024, 5, 9⟩ = false := by decide

theorem longer_sentence_extends_bar (c : Conviction) (e : Date) (h : c.sentenceBarEnd = some e) :
    e ≤ c.barEnd := by
  unfold Conviction.barEnd
  rw [h]
  exact laterDate_ge_right _ _

theorem executable_guarantee_le_refund (g r : Cents) : executableGuarantee g r ≤ max 0 r := by
  unfold executableGuarantee
  exact Int.min_le_right _ _

theorem annual_reimbursement_never_after_indictment (a b c : Bool) :
    annualReimbursementAllowed a true b c = false := by
  simp [annualReimbursementAllowed]

/-! ## Article 20: eligible expenses -/

/-- First day of eligibility. -/
def firstEligibleDay : Date := ⟨2021, 1, 1⟩

/-- Source: DL 20-A/2023 [corpo] art. 20 n.ºs 2 and 8 (vigor 2026-08-14). Last day of eligibility: 31 December 2029, or 31 December 2030 for programmes that mobilised at least 10 % of their allocation (in cents) for the new priorities of Reg. (UE) 2025/1914. -/
def lastEligibleDay (mobilisedForNewPriorities allocation : Cents) : Date :=
  if allocation ≤ 10 * mobilisedForNewPriorities then ⟨2030, 12, 31⟩ else ⟨2029, 12, 31⟩

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 2 (vigor 2026-08-14). An expense is within the period when it was incurred and effectively paid between the first and the last eligible day. -/
def inEligibilityWindow (lastDay incurred paid : Date) : Bool :=
  decide (firstEligibleDay ≤ incurred) && decide (incurred ≤ lastDay) &&
    decide (firstEligibleDay ≤ paid) && decide (paid ≤ lastDay)

/-- Funds that matter for the VAT exception. -/
inductive Fund | feder | coesao | ftj | other
  deriving DecidableEq, Repr

/-- The operation, for the exclusions of n.º 5. -/
structure OpContext where
  fund : Fund
  totalCostInclVat : Cents
  concluded : Bool
  stateAidRegime : Bool
  participantSupport : Bool
  managementAuthorityActivity : Bool
  deriving Repr

/-- The expense. -/
structure Expense where
  incurred : Date
  paid : Date
  recoverableVat : Bool            -- a)
  successFeeContract : Bool        -- b)
  hasInvoiceOrEquivalent : Bool    -- c) electronic invoice or fiscally equivalent document
  paidInCash : Bool                -- d)
  cashMostFrequentMeans : Bool
  unitAmount : Cents
  unjustifiedExtraContract : Bool  -- e)
  finesOrInterestOrExchange : Bool -- f)
  judicialCosts : Bool             -- g)
  bankChargesOnLoansOrGuarantees : Bool -- h)
  financialInstrumentAction : Bool
  terminationCompensationOrFunds : Bool -- i)
  nonMandatoryStaffCharges : Bool  -- j)
  dealWithOfficeHolder : Bool      -- k)
  priorEmploymentContract : Bool
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 5 a) (vigor 2026-08-14). Recoverable VAT is not eligible, except for ERDF, Cohesion Fund and JTF operations with total cost (VAT included) below 5 000 000,00 EUR and not yet concluded; n.º 9: not applicable to State-aid regimes. -/
def vatExcluded (c : OpContext) (e : Expense) : Bool :=
  let exception := (c.fund = .feder || c.fund = .coesao || c.fund = .ftj) && decide (c.totalCostInclVat < 500000000) && !c.concluded
  e.recoverableVat && !exception && !c.stateAidRegime

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 5 d) (vigor 2026-08-14). Cash payments are excluded unless cash is the most frequent means for that kind of expense and the unit amount is below 250 EUR; n.º 6: payments to participants must be by bank transfer. -/
def cashExcluded (c : OpContext) (e : Expense) : Bool :=
  e.paidInCash && (c.participantSupport || !(e.cashMostFrequentMeans && decide (e.unitAmount < 25000)))

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 5 (vigor 2026-08-14). Whether one of the exclusions a) to k) applies; n.º 7: g), h) and j) do not apply to operations financing the management authorities and the technical coordination body. -/
def excluded (c : OpContext) (e : Expense) : Bool :=
  vatExcluded c e || e.successFeeContract || !e.hasInvoiceOrEquivalent || cashExcluded c e ||
    e.unjustifiedExtraContract || e.finesOrInterestOrExchange ||
    (e.judicialCosts && !c.managementAuthorityActivity) ||
    (e.bankChargesOnLoansOrGuarantees && !e.financialInstrumentAction && !c.managementAuthorityActivity) ||
    e.terminationCompensationOrFunds ||
    (e.nonMandatoryStaffCharges && !c.managementAuthorityActivity) ||
    (e.dealWithOfficeHolder && !e.priorEmploymentContract)

/-- Source: DL 20-A/2023 [corpo] art. 20 n.ºs 1, 2 and 5 (vigor 2026-08-14). An expense is eligible when it is within the window, none of the exclusions applies, and the regulation and the call (fixing eligibility by type of action) allow it. -/
def expenseEligible (lastDay : Date) (c : OpContext) (e : Expense) (allowedByRegulationAndCall : Bool) : Bool :=
  inEligibilityWindow lastDay e.incurred e.paid && !excluded c e && allowedByRegulationAndCall

/-- Kind of leasing contract. -/
inductive LeaseKind | leasing | renting
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 3 a) and b) (vigor 2026-08-14). Leasing: purchase option or minimum period equal to the useful life; renting: no option and duration below the useful life. -/
def classifyLease (hasPurchaseOption minPeriodEqualsUsefulLife durationBelowUsefulLife : Bool) : Option LeaseKind :=
  if hasPurchaseOption || minPeriodEqualsUsefulLife then some .leasing
  else if durationBelowUsefulLife then some .renting
  else none

/-- A lease payment. -/
structure LeasePayment where
  date : Date
  rent : Cents
  insurance : Cents
  interest : Cents
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 3 (vigor 2026-08-14). Rents and insurance premiums are eligible, interest is not; c) only payments made by the final payment date of the programme. -/
def leasePaymentEligible (finalPaymentDate : Date) (p : LeasePayment) : Cents :=
  if p.date ≤ finalPaymentDate then p.rent + p.insurance else 0

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 3 a), b) (vigor 2026-08-14). Eligible total of a lease: leasing is capped at the market value of the asset, renting is proportional to the days of the co-financed operation over the days of the contract. -/
def leaseEligible (k : LeaseKind) (finalPaymentDate : Date) (marketValue : Cents) (operationDays contractDays : Nat)
    (ps : List LeasePayment) : Cents :=
  let total := (ps.map (leasePaymentEligible finalPaymentDate)).foldl (· + ·) 0
  match k with
  | .leasing => min total marketValue
  | .renting =>
    if contractDays = 0 then 0 else total * ((min operationDays contractDays : Nat) : Int) / (contractDays : Int)

/-- Source: DL 20-A/2023 [corpo] art. 20 n.º 4 (vigor 2026-08-14). A confirming contract: the expense is eligible only when it is shown unequivocally to have been fully paid by the beneficiary to the financial institution within the eligibility period. -/
def confirmingEligible (provedFullyPaidToInstitution paidInEligibilityPeriod : Bool) : Bool :=
  provedFullyPaidToInstitution && paidInEligibilityPeriod

theorem window_2030_contains_2029 (inc pd : Date) :
    inEligibilityWindow ⟨2029, 12, 31⟩ inc pd = true → inEligibilityWindow ⟨2030, 12, 31⟩ inc pd = true := by
  unfold inEligibilityWindow
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩
  refine ⟨⟨⟨h1, ?_⟩, h3⟩, ?_⟩
  · exact Nat.le_trans h2 (by decide)
  · exact Nat.le_trans h4 (by decide)

theorem ten_percent_exact : lastEligibleDay 10 100 = ⟨2030, 12, 31⟩ ∧ lastEligibleDay 9 100 = ⟨2029, 12, 31⟩ := by decide

theorem participant_cash_never_eligible (c : OpContext) (e : Expense) (h : c.participantSupport = true)
    (hc : e.paidInCash = true) (l : Date) (x : Bool) : expenseEligible l c e x = false := by
  unfold expenseEligible excluded cashExcluded
  simp [h, hc]

theorem state_aid_vat_not_excluded (c : OpContext) (e : Expense) (h : c.stateAidRegime = true) :
    vatExcluded c e = false := by
  simp [vatExcluded, h]

theorem management_authority_judicial_costs_not_excluded (c : OpContext) (e : Expense) (h : c.managementAuthorityActivity = true) :
    (e.judicialCosts && !c.managementAuthorityActivity) = false := by
  simp [h]

theorem vat_exception_is_strict :
    let c : OpContext := ⟨.feder, 500000000, false, false, false, false⟩
    let c' : OpContext := ⟨.feder, 499999999, false, false, false, false⟩
    let e : Expense := ⟨⟨2022,1,1⟩, ⟨2022,1,2⟩, true, false, true, false, false, 0, false, false, false, false, false, false, false, false, false⟩
    vatExcluded c e = true ∧ vatExcluded c' e = false := by decide

theorem lease_never_pays_interest (fp : Date) (p : LeasePayment) :
    leasePaymentEligible fp p = 0 ∨ leasePaymentEligible fp p = p.rent + p.insurance := by
  unfold leasePaymentEligible
  split <;> simp

/-- Gap: no purchase option, minimum period below the useful life, and duration not below it. -/
theorem lease_gap : classifyLease false false false = none := rfl

theorem leasing_capped_by_market_value (fp : Date) (mv : Cents) (od cd : Nat) (ps : List LeasePayment) :
    leaseEligible .leasing fp mv od cd ps ≤ mv := by
  unfold leaseEligible
  exact Int.min_le_right _ _

/-! ## Article 21: double financing -/

/-- Source: DL 20-A/2023 [corpo] art. 21 n.º 1 (vigor 2026-08-14). The eligible cost cannot be co-financed in another operation of any European fund or instrument, unless the European rules allow and the total financing does not exceed 100 % of the eligible cost. -/
def doubleFinancingAllowed (coFinancedElsewhere europeanRulesAllow : Bool) (totalFinancing eligibleCost : Cents) : Bool :=
  !coFinancedElsewhere || (europeanRulesAllow && decide (totalFinancing ≤ eligibleCost))

/-- Source: DL 20-A/2023 [corpo] art. 21 n.º 2 (vigor 2026-08-14). The check is by interoperability between systems and by the beneficiary's demonstration that the operation and its expenses were not co-financed elsewhere. -/
def doubleFinancingDemonstrated (interoperabilityChecked beneficiaryDemonstrated : Bool) : Bool :=
  interoperabilityChecked && beneficiaryDemonstrated

theorem overfinancing_never_allowed (r : Bool) (t c : Cents) (h : c < t) :
    doubleFinancingAllowed true r t c = false := by
  simp [doubleFinancingAllowed]
  intro _
  omega

/-! ## Article 23: forms of application -/

/-- Forms of cooperation. -/
inductive Cooperation | parceria | conjunto | copromocao
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Who is a beneficiary: every entity in a partnership and in co-promotion; in a joint project the coordinator and every entity that incurs individual costs. -/
def isBeneficiary (m : Cooperation) (coordinator incursIndividualCosts : Bool) : Bool :=
  match m with
  | .parceria => true
  | .conjunto => coordinator || incursIndividualCosts
  | .copromocao => true

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 2 b) ii) (vigor 1900-01-01). The joint action plan is subscribed by at least 50 % of the entities expected to take part. -/
def jointPlanSubscribed (signed expected : Nat) : Bool := decide (expected ≤ 2 * signed)

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 2 c) iii) (vigor 1900-01-01). The co-promotion needs a written agreement signed by all entities. -/
def copromotionAgreementValid (inWriting signedByAll : Bool) : Bool := inWriting && signedByAll

/-- Who may promote an integrated training application (CIF). -/
inductive CifPromoter | socialPartnerCPCS | otherCESorCNES | other
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 23 n.ºs 3 and 4 (vigor 1900-01-01). CIFs are ESF+ applications promoted by the social partners of the Permanent Commission for Social Concertation, carried out by them or their associates with certified training structures; other entities of the CES or the CNES only exceptionally and by reasoned order. -/
def cifAdmissible (esfPlus : Bool) (p : CifPromoter) (carriedOutByPromoterOrAssociates certifiedStructures reasonedOrder : Bool) : Bool :=
  esfPlus && match p with
    | .socialPartnerCPCS => carriedOutByPromoterOrAssociates && certifiedStructures
    | .otherCESorCNES => carriedOutByPromoterOrAssociates && certifiedStructures && reasonedOrder
    | .other => false

/-- The shareholding situation of an entity, for n.º 6. -/
structure Holding where
  participatesOrParticipated : Bool
  stake : Rate
  hasVotingRight : Bool
  linkedThroughNaturalPerson : Bool
  deriving Repr

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 6 (vigor 1900-01-01). Independent entity, literal reading: any of (no holding either way), (stake below 25 % or no vote), or (not linked through a natural person). -/
def independentLiteral (h : Holding) : Bool :=
  !h.participatesOrParticipated || (decide (h.stake < 25000) || !h.hasVotingRight) || !h.linkedThroughNaturalPerson

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 6 (vigor 1900-01-01). Independent entity, strict reading: the holding condition and the absence of a link through a natural person both hold. -/
def independentStrict (h : Holding) : Bool :=
  (!h.participatesOrParticipated || decide (h.stake < 25000) || !h.hasVotingRight) && !h.linkedThroughNaturalPerson

/-- Source: DL 20-A/2023 [corpo] art. 23 n.º 7 (vigor 1900-01-01). An application involving several funding programmes, funds, intervention types or operation types gives rise to one distinct operation for each distinct combination (programme, fund, intervention type, operation type). -/
def operationCount (items : List (Nat × Nat × Nat × Nat)) : Nat := items.eraseDups.length

theorem independentStrict_implies_literal (h : Holding) : independentStrict h = true → independentLiteral h = true := by
  unfold independentStrict independentLiteral
  cases h.participatesOrParticipated <;> cases h.linkedThroughNaturalPerson <;> simp_all

/-- Remark: read literally, an entity with a 50 % stake and votes is independent if not linked through a natural person. -/
theorem independentLiteral_weaker :
    let h : Holding := ⟨true, 50000, true, false⟩
    independentStrict h = false ∧ independentLiteral h = true := by decide

theorem joint_plan_half_is_enough : jointPlanSubscribed 5 10 = true ∧ jointPlanSubscribed 4 10 = false := by decide

theorem partners_always_beneficiaries (c i : Bool) : isBeneficiary .parceria c i = true := rfl

theorem joint_participant_without_costs_not_beneficiary : isBeneficiary .conjunto false false = false := rfl

theorem cif_other_entity_needs_order (e a c : Bool) : cifAdmissible e .otherCESorCNES a c false = false := by
  cases e <;> simp [cifAdmissible]

theorem one_operation_per_programme : operationCount [(1,1,1,1), (2,1,1,1)] = 2 := by decide

theorem repeated_combination_is_one_operation : operationCount [(1,1,1,1), (1,1,1,1)] = 1 := by decide

/-! ## Article 25: decision on applications -/

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 3 (vigor 1900-01-01). The 60 days may be extended by up
to 30 working days, in case of allegations at the hearing, or in justified exceptional situations
published in the first half of the decision period set in the call. -/
def extensionDays (allegationsAtHearing exceptionalJustified : Bool) (publicationDay startDay callDecisionDays requested : Nat) : Nat :=
  if allegationsAtHearing || (exceptionalJustified && decide (startDay ≤ publicationDay) && decide (2 * (publicationDay - startDay) ≤ callDecisionDays))
  then min requested 30 else 0

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 5 (vigor 1900-01-01). The period fixed for the
additional elements is at most 10 working days, unless the applicant justifies and the managing
authority accepts. -/
def responsePeriodValid (periodFixed : Nat) (justificationAccepted : Bool) : Bool :=
  decide (periodFixed ≤ 10) || justificationAccepted

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Working days of suspension of the
decision period: until the elements arrive or the period fixed ends, once only. -/
def suspensionDays (periodFixed : Nat) (replyAfter : Option Nat) : Nat :=
  match replyAfter with
  | some r => min r periodFixed
  | none => periodFixed

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 4 (vigor 1900-01-01). The decision period is suspended only once. -/
def suspensionCountOk (suspensions : Nat) : Bool := decide (suspensions ≤ 1)

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Last day for the reasoned
decision: 60 working days after the closing day (end of the selection phase, or the submission day
for continuous calls), plus the hearing period, the extension and the suspension. -/
def decisionDeadline (startDay hearingDays extension suspension : Nat) : Nat :=
  startDay + 60 + hearingDays + extension + suspension

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 2 (vigor 1900-01-01). The decision is notified within
five working days of being issued, together with the acceptance form. -/
def notificationDeadline (issuedDay : Nat) : Nat := issuedDay + 5

/-- The elements a) to k) of the approval decision (n.º 7). -/
inductive ApprovalElement | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 8 (vigor 1900-01-01). Changes to the elements of n.º 7 need a new decision; a new acceptance form only for changes to a), b), h), i) and j). -/
def needsNewAcceptanceForm : ApprovalElement → Bool
  | .a | .b | .h | .i | .j => true
  | _ => false

/-- Source: DL 20-A/2023 [corpo] art. 25 n.ºs 8 and 9 (vigor 1900-01-01). A new acceptance form is needed when a change touches one of those elements, or the coordinator or leader of a cooperation operation changes. -/
def newAcceptanceFormNeeded (changed : List ApprovalElement) (coordinatorOrLeaderChanged : Bool) : Bool :=
  coordinatorOrLeaderChanged || changed.any needsNewAcceptanceForm

/-- Kinds of decision (n.º 6). -/
inductive Decision | approval | partialApproval | nonApproval | conditionalApproval
  deriving DecidableEq, Repr

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 6 c) (vigor 1900-01-01). A conditional approval lapses if the requirements are not met as set in the decision. -/
def conditionalApprovalLapses (requirementsMetInTime : Bool) : Bool := !requirementsMetInTime

/-- Latest decision when the period for the additional elements is at most 10 working days. -/
theorem deadline_max (s h e z : Nat) (he : e ≤ 30) (hz : z ≤ 10) :
    decisionDeadline s h e z ≤ s + 60 + h + 30 + 10 := by
  unfold decisionDeadline
  omega

theorem extension_at_most_30 (a x : Bool) (p s c r : Nat) : extensionDays a x p s c r ≤ 30 := by
  unfold extensionDays
  split
  · exact Nat.min_le_right _ _
  · omega

theorem suspension_at_most_10 (p : Nat) (r : Option Nat) (hp : p ≤ 10) : suspensionDays p r ≤ 10 := by
  unfold suspensionDays
  cases r with
  | none => exact hp
  | some x => exact Nat.le_trans (Nat.min_le_right _ _) hp

theorem no_extension_without_ground (p s c r : Nat) : extensionDays false false p s c r = 0 := by
  simp [extensionDays]

theorem late_publication_no_extension :
    extensionDays false true 40 0 60 30 = 0 ∧ extensionDays false true 30 0 60 30 = 30 := by decide

/-- Changes to the description of the operation (c), the financial framework (d), the dates (e), the
conditions (f), the total cost (g) and the period to sign (k) need no new acceptance form. -/
theorem acceptance_form_only_five :
    (newAcceptanceFormNeeded [.c, .d, .e, .f, .g, .k] false = false) ∧ newAcceptanceFormNeeded [.h] false = true := by decide

/-! ## Article 27: lapse and revocation of the approval -/

/-- Source: DL 20-A/2023 [corpo] art. 27 n.º 3 (vigor 1900-01-01). On a justified request of the beneficiary the managing authority may extend the periods of n.ºs 1 and 2. -/
def grantedExtension (justified requested accepted : Bool) (days : Nat) : Nat :=
  if justified && requested && accepted then days else 0

/-- Source: DL 20-A/2023 [corpo] art. 27 n.º 1 (vigor 1900-01-01). The approval lapses when the
signed acceptance form is not submitted in the Balcão dos Fundos within 30 working days of
notification (plus any granted extension). -/
def approvalLapsed (notifiedDay today : Nat) (submittedOn : Option Nat) (extension : Nat) : Bool :=
  match submittedOn with
  | some s => decide (notifiedDay + 30 + extension < s)
  | none => decide (notifiedDay + 30 + extension < today)

/-- Source: DL 20-A/2023 [corpo] art. 27 n.º 2 (vigor 1900-01-01). The approval is revoked when the
beneficiary does not start execution within 90 working days of the start date foreseen in the
approval (plus any granted extension). -/
def approvalRevoked (foreseenStartDay today : Nat) (actualStart : Option Nat) (extension : Nat) : Bool :=
  match actualStart with
  | some s => decide (foreseenStartDay + 90 + extension < s)
  | none => decide (foreseenStartDay + 90 + extension < today)

theorem lapse_day_30_in_time (n : Nat) : approvalLapsed n (n + 30) (some (n + 30)) 0 = false := by
  simp [approvalLapsed]

theorem lapse_day_31_late (n : Nat) : approvalLapsed n (n + 31) (some (n + 31)) 0 = true := by
  simp [approvalLapsed]

theorem no_extension_without_acceptance (j r : Bool) (d : Nat) : grantedExtension j r false d = 0 := by
  simp [grantedExtension]

theorem extension_postpones_revocation (f t : Nat) (e e' : Nat) (h : e ≤ e') :
    approvalRevoked f t none e' = true → approvalRevoked f t none e = true := by
  unfold approvalRevoked
  simp
  omega

end Law.Acts.DL_20_A_2023.P001
