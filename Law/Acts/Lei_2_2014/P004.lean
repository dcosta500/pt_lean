import Law.Common
import Law.LGT.Deadlines
import Law.IRC.Base
import Law.IRC.Regimes

/-!
# CIRC (`Lei 2/2014 [anexo]`) — withholding waivers, annulment, payment of assessed tax, interest on
# withholdings, country-by-country report, tax file, claims, APAs, proof of the real-estate price

## Articles formalized
97, 98, 103, 110, 111, 114, 121-A, 130, 137, 138, 139 (all in the batch; none triaged). Also encoded, because
those articles need it: the delivery day of art. 94 n.º 6. The 25 % rate of art. 94 n.º 4 appears in two theorems.

## Modelling choices
* Calendar periods use `addYears`/`addMonths` (CC 279 c)) and `Date.addDays` (the day of the event is not
  counted, CC 279 b)). Deadlines are the calendar end, before any shift to the next working day. Date
  comparisons use `key` or the day number `toDays`.
* Amounts are cents. Interest is the exact integer `capital × rate × days`; divide by 365 × 100000 for cents.
  The annual rate (CC 559, via LGT 35 n.º 10) is a parameter.
* Judgments and external qualifications (the art. 51 regime, fiscal transparency, RETGS, imputability of a delay,
  "variações significativas", certified documents, ...) are named `Bool` inputs.
* 97 n.º 1 a), b), d): "sujeitas ... a IRC, embora dele isentas" is read as "subject, even if exempt", so exemption is not
  required (exempt holders already have n.º 2). On the narrower reading, "subject but exempt", set `holderSubject` only
  for exempt holders.
* 98 n.º 3 does not say when the one/two years of validity start: the start date is a parameter.
* 130 n.º 1 does not say when the 10 years start: two readings (`retentionEndFromDue`, `retentionEndFromPeriod`).
* 121-A n.º 1 does not mention residence; following n.º 3 ("residente em território português") and the scope of
  the Code, the obligation is given to Portuguese-resident parents. A "unidade" is described by one fact record.
* 139 n.º 3: "já se encontre definitivamente fixado" is read as fixed before 1 January of the following year.
  `priceProof_never_before_31Jan` and `priceProof_seamless` show how little turns on this.
* 137 n.º 7 refers to the pagamento especial por conta of art. 106, which the DB shows as revoked from 2022-06-28.

## Findings
* `cbcr_small_group_subsidiary`: the € 750 000 000 threshold is only in 121-A n.º 1. Read literally, n.º 2 a)
  obliges the Portuguese subsidiary of a foreign group precisely because the group is too small for its parent
  to have to report. Depends on reading n.º 2 without the threshold of n.º 1.
* `cbcr_n8_date_before_filing`, `cbcr_agreement_flip`, `cbcr_designated_filing_gap` (depend on reading):
  121-A n.º 2 b) tests the agreement "na data prevista no n.º 8, para apresentação da declaração", but n.º 8 only points to the n.º 4 time limit (art. 120: end of the 5th
  month), whereas the report is due within 12 months (n.º 3).
* `annulment_crossref_stale`: 103 n.º 1 a) speaks of "correção da liquidação nos termos dos n.os 9 e 10 do artigo
  90.º", but the paragraphs of art. 90 that correct an assessment and annul the difference are n.os 11 and 12.

## Left out
Forms, portarias and procedure by reference (98 n.º 8, 110 n.º 2, 130 n.º 1 in fine, 138 n.os 5 and 10, 139 n.º 5);
the explanatory method of 139 n.º 2 (an example of proof, "designadamente"); the definitions of 121-A n.º 10 c), d),
f), g) and h), which define inputs; 98 n.º 11 (extends n.os 2 to 9 to art. 14 n.º 16, already named in n.º 2).
-/

namespace Law.Acts.Lei_2_2014.P004
open Law Law.Date
open Law.LGT.Deadlines (addYears addMonths)
open Law.IRC.Regimes (lastDayMonthAfter m22Deadline iesDeadline refundDeadline mIdx)

theorem dim_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Simple interest, exact: capital (cents) × annual rate (milli-percent) × days. Divide by 365 × 100000 for cents. -/
def interestExact (capital : Cents) (annualRate : Rate) (days : Nat) : Int := capital * annualRate * days

/-! ## Art. 94 n.º 6 — delivery day used by the articles below -/

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 6 (vigor 1900-01-01). Sums withheld are delivered "até ao dia 20 do mês
seguinte àquele em que foram deduzidas". -/
def deliveryDeadline (deducted : Date) : Date :=
  if deducted.m = 12 then ⟨deducted.y + 1, 1, 20⟩ else ⟨deducted.y, deducted.m + 1, 20⟩

/-! ## Art. 97 — waiver of withholding for residents -/

/-- Kinds of income distinguished by art. 97 (through art. 94 n.º 1). -/
inductive Income
  | distributedProfits      -- "lucros e reservas distribuídos"
  | shareholderLoanOrDebt   -- "contratos de suprimento, de papel comercial ou obrigações"
  | deferralOrLateInterest  -- "resultantes da dilação do respetivo vencimento ou de mora" on sales or services
  | otherCapital            -- any other "rendimentos de capitais"
  | intellectualProperty    -- 94 n.º 1 a), intellectual property
  | industrialOrKnowHow     -- 94 n.º 1 a), industrial property and know-how
  | equipmentUse            -- 94 n.º 1 b)
  | rent                    -- "rendimentos prediais", 94 n.º 1 c)
  | statutoryBodyPay        -- 94 n.º 1 d)
  | prizes                  -- 94 n.º 1 e)
  | brokerageOrServices     -- 94 n.º 1 g)
  deriving DecidableEq, Repr

/-- Facts of one withholding on income paid to a resident. -/
structure Payment where
  income : Income
  /-- the withholding would be definitive, not "imposto por conta" (94 n.º 3) -/
  definitive : Bool
  /-- amount of this withholding, in cents × milli-percent (exact) -/
  withholding : Int
  /-- income of 94 n.º 1 a) or b) that is also capital income for the CIRS (97 n.º 1 a)) -/
  alsoCapital : Bool
  /-- holder "sujeita, em relação aos mesmos, a IRC, embora dele isenta": subject to IRC on this income, exempt or not -/
  holderSubject : Bool
  holderFinancialInstitution : Bool
  /-- the regime of art. 51 n.º 1 applies to the distribution -/
  regime51 : Bool
  /-- holding kept by the same entity, uninterruptedly, in the year before the income is made available -/
  heldFullPriorYear : Bool
  /-- holder taxed under art. 69 and debtor in the same group, the income relating to periods under that regime -/
  groupRegimePeriod : Bool
  /-- distributed profits come from results of periods in which the group regime applied -/
  profitsFromGroupPeriods : Bool
  /-- sociedade de revisores oficiais de contas sitting on the body that pays it -/
  auditorOnBody : Bool
  /-- object is the management of its own real estate -/
  ownRealEstateCompany : Bool
  /-- under fiscal transparency by art. 6 n.º 1 c) -/
  transparent6c : Bool
  realEstateFund : Bool
  /-- % of the debtor's voting capital held directly, or indirectly through companies the holder dominates -/
  votingPct : Rate
  /-- object is creating, publishing, producing, licensing... works or content protected by copyright -/
  copyrightCompany : Bool
  deriving Repr

/-- Income of capital nature, as far as the kind alone tells. -/
def Income.isCapital : Income → Bool
  | .distributedProfits | .shareholderLoanOrDebt | .deferralOrLateInterest | .otherCapital => true
  | _ => false

/-- Source: Lei 2/2014 [anexo] art. 97 n.º 1 a)–i) (vigor 2025-07-01). The nine waivers that depend on who receives what. -/
def waiverByKind (p : Payment) : Bool :=
  -- a) capital income other than distributed profits, of financial institutions subject to IRC (even if exempt)
  ((p.income.isCapital || p.alsoCapital) && p.income != .distributedProfits
      && p.holderFinancialInstitution && p.holderSubject)
  -- b) interest for deferral or delay on sales and services of entities subject to IRC (even if exempt)
  || (p.income == .deferralOrLateInterest && p.holderSubject)
  -- c) profits under art. 51 n.º 1, if already held for the whole previous year
  || (p.income == .distributedProfits && p.regime51 && p.heldFullPriorYear)
  -- d) equipment use, brokerage and services, of entities subject to IRC (even if exempt)
  || ((p.income == .equipmentUse || p.income == .brokerageOrServices) && p.holderSubject)
  -- e) income inside a tax group
  || (p.groupRegimePeriod && (p.income != .distributedProfits || p.profitsFromGroupPeriods))
  -- f) statutory auditors' companies
  || (p.income == .statutoryBodyPay && p.auditorOnBody)
  -- g) rents of companies managing their own real estate (not transparent) and of real-estate funds
  || (p.income == .rent && ((p.ownRealEstateCompany && !p.transparent6c) || p.realEstateFund))
  -- h) shareholder loans, commercial paper, bonds: more than 10 % of the voting capital for the whole year
  || (p.income == .shareholderLoanOrDebt && decide (10000 < p.votingPct) && p.heldFullPriorYear)
  -- i) copyright income of companies in that business
  || (p.income == .intellectualProperty && p.copyrightCompany)

/-- Source: Lei 2/2014 [anexo] art. 97 n.º 1 j) (vigor 2025-07-01). "Sempre que o montante de cada retenção seja inferior a € 25". -/
def waiverSmall (withholding : Int) : Bool := decide (withholding < 2500 * 100000)

/-- Source: Lei 2/2014 [anexo] art. 97 n.º 1 (vigor 2025-07-01). No withholding in cases a) to j), only when it is "imposto por conta". -/
def waived97 (p : Payment) : Bool := !p.definitive && (waiverByKind p || waiverSmall p.withholding)

/-- What the withholding agent ends up owing, and whether an infraction may still be punished. -/
structure AgentOutcome where
  due : Cents
  infractionPossible : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 97 n.os 2–4 (vigor 2025-07-01). Holder exempt, wholly or partly: the exempt part of
the withholding is waived if the exemption is proved to the payer by the delivery deadline; otherwise the agent owes
the whole tax, unless it proves the conditions of the waiver itself, "sem prejuízo da responsabilidade
contraordenacional". `exemptPart` is the share of `full` that falls on exempt income. -/
def exemptHolder (full exemptPart : Cents) (proof : Option Date) (delivery : Date) (agentProves : Bool) : AgentOutcome :=
  let timely := match proof with | some d => decide (d.key ≤ delivery.key) | none => false
  if timely then ⟨full - exemptPart, false⟩
  else if agentProves then ⟨full - exemptPart, true⟩
  else ⟨full, true⟩

/-- At the general 25 % rate (94 n.º 4), case j) covers exactly the payments below € 100. -/
theorem small_waiver_at_25 (gross : Cents) : waiverSmall (scaled gross 25000) = true ↔ gross < 10000 := by
  simp only [waiverSmall, scaled, decide_eq_true_eq, Cents] at *; omega

/-- Withholding on account at 25 % on a list of separate payments, applying only the j) test to each. -/
def withheldOnAll : List Cents → Int
  | [] => 0
  | g :: gs => (if waiverSmall (scaled g 25000) then 0 else scaled g 25000) + withheldOnAll gs

/-- The j) test is per withholding ("cada retenção"): any total paid in slices below € 100 suffers no withholding. -/
theorem slices_escape (l : List Cents) (h : ∀ g ∈ l, g < 10000) : withheldOnAll l = 0 := by
  induction l with
  | nil => rfl
  | cons g gs ih =>
    have hg := (small_waiver_at_25 g).2 (h g (by simp))
    simp [withheldOnAll, hg, ih (fun x hx => h x (by simp [hx]))]

/-- Art. 51 n.º 1 b) accepts a holding that will only complete its year later; 97 n.º 1 c) does not. So a dividend can be
excluded from taxable profit and still be subject to withholding on account. -/
theorem dividend_exempt_but_withheld :
    ∃ (h : Law.IRC.Base.Holding) (p : Payment),
      h.monthsHeld < 12 ∧ Law.IRC.Base.qual51 17000 h = true ∧ p.income = .distributedProfits ∧
      p.regime51 = true ∧ p.heldFullPriorYear = false ∧ waived97 p = false := by
  refine ⟨⟨10000, 3, true, false, 17000, false, false⟩,
    ⟨.distributedProfits, false, 2500 * 100000, false, false, false, true, false, false, false, false, false, false,
      false, 10000, false⟩, by decide, by decide, rfl, rfl, rfl, by decide⟩

/-- At exactly 10 % the dividend test of art. 51 ("não inferior a 10 %") is met, but the loan test of 97 n.º 1 h) ("mais de
10 %") is not: outside the other cases, interest to that shareholder is withheld on. -/
theorem loan_needs_more_than_ten (p : Payment) (hk : p.income = .shareholderLoanOrDebt) (h10 : p.votingPct = 10000)
    (hf : p.holderFinancialInstitution = false) (hg : p.groupRegimePeriod = false)
    (hw : 2500 * 100000 ≤ p.withholding) : waived97 p = false := by
  simp [waived97, waiverByKind, waiverSmall, hk, h10, hf, hg]; intro _; omega

/-! ## Art. 98 — non-residents -/

/-- Which rule takes the income of the non-resident out of Portuguese taxation, wholly or partly. -/
inductive Relief
  | treatyOrDomestic    -- 98 n.º 1: convention, other international agreement or domestic law
  | interestRoyalties   -- 14 n.º 12 (EU) or n.º 16 (Switzerland)
  | participation       -- 14 n.os 3 and following (distributed profits)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 1 (vigor 2019-10-01). Entity without seat or effective management in Portugal and
without a permanent establishment there to which the income is imputable. `sourceCap` is what the source State may
still tax (0 if it may not tax at all); the waiver covers the rest. -/
def withholdingWithRelief (noSeatOrManagement incomeOfPE : Bool) (full sourceCap : Cents) : Cents :=
  if noSeatOrManagement && !incomeOfPE then min full sourceCap else full

/-- Documents presented to the payer (98 n.º 2 a) and b)). -/
structure Proof98 where
  approvedForm : Bool
  /-- document of the State of residence certifying residence in the period and subjection to income tax (a)) -/
  residenceAndTaxCertificate : Bool
  /-- b) 1) residence (and permanent establishment) certified by the Member State -/
  residenceCertifiedB : Bool
  /-- b) 2) requirements of 14 n.º 13 a) i) and ii) -/
  subjectAndLegalForm : Bool
  /-- b) 3) beneficial owner -/
  beneficialOwner : Bool
  /-- the beneficiary is a permanent establishment -/
  viaPE : Bool
  /-- b) 4) proof that the company owning it meets 14 n.º 13 a) and b) -/
  ownerOfPEQualifies : Bool
  /-- b) 5) percentage and duration of the holding -/
  holdingShown : Bool
  /-- b) 6) justification of the payments -/
  paymentsJustified : Bool
  deriving Repr

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 2 a), b) 1)–6) (vigor 2019-10-01). Is the proof complete? For distributed profits
the content comes from art. 14 n.º 4 and is the input `participationProof`. -/
def proofComplete (r : Relief) (p : Proof98) (participationProof : Bool) : Bool :=
  match r with
  | .treatyOrDomestic => p.approvedForm && p.residenceAndTaxCertificate
  | .interestRoyalties => p.approvedForm && p.residenceCertifiedB && p.subjectAndLegalForm && p.beneficialOwner &&
      (!p.viaPE || p.ownerOfPEQualifies) && p.holdingShown && p.paymentsJustified
  | .participation => participationProof

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 2 (vigor 2019-10-01); art. 14 n.º 4 (vigor 2017-11-19). The proof is due by the
delivery deadline of the tax, but for distributed profits "em momento anterior à data da colocação à disposição". -/
def proofInTime (r : Relief) (proof madeAvailable delivery : Date) : Bool :=
  match r with
  | .participation => decide (proof.key < madeAvailable.key)
  | _ => decide (proof.key ≤ delivery.key)

/-- Source: Lei 2/2014 [anexo] art. 98 n.os 5, 6 (vigor 2019-10-01). Without timely proof the agent owes the whole tax, unless it
later proves the conditions with the document of n.º 2 or of art. 14; the infraction liability remains. -/
def agent98 (full reduced : Cents) (timelyProof agentProvesWithDocument : Bool) : AgentOutcome :=
  if timelyProof then ⟨reduced, false⟩
  else if agentProvesWithDocument then ⟨reduced, true⟩
  else ⟨full, true⟩

/-- Source: Lei 2/2014 [anexo] art. 98 n.os 3, 4 (vigor 2019-10-01). Last day on which a certified form of n.º 2 can be used: two
years for n.º 2 b) (interest and royalties, per contract), one year for the other forms, counted from `start` (the text does not fix
it); `none` = no renewal needed, for a central bank or government agency domiciled in a treaty country. -/
def formValidUntil (interestRoyalties : Bool) (centralBankOrAgencyOfTreatyCountry : Bool) (start : Date) : Option Date :=
  if centralBankOrAgencyOfTreatyCountry then none
  else some (addYears start (if interestRoyalties then 2 else 1))

/-- Source: Lei 2/2014 [anexo] art. 98 n.os 3, 4 (vigor 2019-10-01). The form may be relied on at `t` while it is valid and the
conditions still hold (the beneficiary must report changes "imediatamente"). -/
def formUsable (interestRoyalties : Bool) (centralBank conditionsStillHold : Bool) (start t : Date) : Bool :=
  conditionsStillHold &&
    match formValidUntil interestRoyalties centralBank start with
    | none => true
    | some e => decide (t.key ≤ e.key)

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 7 (vigor 2019-10-01). Last day to ask for the refund when the proof was not made in
time: two years "contados a partir do termo do ano em que se verificou o facto gerador do imposto". -/
def refundRequestEnd (taxableEvent : Date) : Date := addYears ⟨taxableEvent.y, 12, 31⟩ 2

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 7 (vigor 2019-10-01). Is the refund request admissible? -/
def refundRequestOk (conditionsMet proofMadeInTime approvedForm residenceCertificate : Bool) (taxableEvent request : Date) :
    Bool :=
  conditionsMet && !proofMadeInTime && approvedForm && residenceCertificate &&
    decide (request.key ≤ (refundRequestEnd taxableEvent).key)

/-- Source: Lei 2/2014 [anexo] art. 98 n.os 9, 10 (vigor 2019-10-01). Day number by which the refund must be made: one year from
the filing of the request and of the proof (the later of the two), plus the days during which the procedure was
stopped for a reason attributable to the applicant. -/
def refundDueDay (request elements : Date) (daysStoppedByApplicant : Nat) : Nat :=
  toDays (addYears (if request.key ≤ elements.key then elements else request) 1) + daysStoppedByApplicant

/-- Source: Lei 2/2014 [anexo] art. 98 n.º 9 (vigor 2019-10-01). Juros indemnizatórios on a refund made after its due day, at the
rate of compensatory interest. -/
def refundInterest (excess : Cents) (annualRate : Rate) (request elements refunded : Date) (stopped : Nat) : Int :=
  interestExact excess annualRate (refunded.toDays - refundDueDay request elements stopped)

/-- Paid to a treaty resident on 10 March, proof handed over on 20 April: in time under 98 n.º 2. The same proof would be
late for a dividend exempt under art. 14 n.º 3, which must be covered before payment. -/
theorem proof_deadlines_differ :
    proofInTime .treatyOrDomestic ⟨2026, 4, 20⟩ ⟨2026, 3, 10⟩ (deliveryDeadline ⟨2026, 3, 10⟩) = true ∧
    proofInTime .participation ⟨2026, 4, 20⟩ ⟨2026, 3, 10⟩ (deliveryDeadline ⟨2026, 3, 10⟩) = false := by decide

/-- The request window closes on 31 December two years later, whatever the day of the taxable event. -/
theorem refundRequestEnd_eq (t : Date) : refundRequestEnd t = ⟨t.y + 2, 12, 31⟩ := by
  simp [refundRequestEnd, addYears, daysInMonth]

/-- Days stopped by the applicant never increase the interest. -/
theorem refund_stop_no_gain (c : Cents) (r : Rate) (hc : 0 ≤ c) (hr : 0 ≤ r) (q e p : Date) (s s' : Nat) (h : s ≤ s') :
    refundInterest c r q e p s' ≤ refundInterest c r q e p s := by
  unfold refundInterest interestExact refundDueDay
  apply Int.mul_le_mul_of_nonneg_left _ (Int.mul_nonneg hc hr)
  omega

/-! ## Art. 103 — ex officio annulment -/

/-- Causes of annulment listed in 103 n.º 1 a)–e). -/
inductive AnnulmentCause
  | correctionOfAssessment   -- a) correction under art. 90 (see the finding below) or art. 100
  | accountsExamination      -- b)
  | indirectMethods          -- c)
  | attributableToServices   -- d)
  | duplication              -- e)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 103 n.os 1, 2 (vigor 1900-01-01). Amount the AT must annul of its own motion: the excess of the
assessment over the tax due, in cases a) to e); nothing if it is below € 25, or if the tax was already paid and the
period for ex officio revision of LGT art. 78 (`revisionPeriodOver`) has passed. -/
def annulled (cause : Option AnnulmentCause) (assessed due : Cents) (paid revisionPeriodOver : Bool) : Cents :=
  if cause.isNone || decide (assessed ≤ due) || decide (assessed - due < 2500) || (paid && revisionPeriodOver) then 0
  else assessed - due

/-- With a listed cause and no time bar, what the taxpayer is left owing in excess is always below € 25. -/
theorem retained_excess (c : AnnulmentCause) (assessed due : Cents) (paid over : Bool) (h : due ≤ assessed)
    (ht : (paid && over) = false) :
    0 ≤ assessed - annulled (some c) assessed due paid over - due ∧
    assessed - annulled (some c) assessed due paid over - due < 2500 := by
  simp only [annulled, ht, Option.isNone_some, Bool.false_or, Bool.or_false, Bool.or_eq_true, decide_eq_true_eq,
    Cents] at *
  split <;> omega

/-- Numbered paragraphs 9 to 12 of art. 90 (vigor 2022-06-28), by what each provides. -/
inductive Art90Role
  | deductionsCannotMakeNegative    -- n.º 9 "não pode resultar valor negativo"
  | deductionsKnownToAdministration -- n.º 10 "apenas são feitas as deduções de que a administração fiscal tenha conhecimento"
  | yearlyThenFinalLiquidation      -- n.º 11 "cobrar-se ou anular-se a diferença apurada"
  | correctionOfLiquidation         -- n.º 12 "pode ser corrigida ... cobrando-se ou anulando-se então as diferenças"
  deriving DecidableEq, Repr

/-- Hand-made classification of the content of art. 90 n.os 9–12 (vigor 2022-06-28), used only for the finding below. -/
def art90Role : Nat → Option Art90Role
  | 9 => some .deductionsCannotMakeNegative
  | 10 => some .deductionsKnownToAdministration
  | 11 => some .yearlyThenFinalLiquidation
  | 12 => some .correctionOfLiquidation
  | _ => none

/-- Does that paragraph order a difference to be collected or annulled? -/
def annulsDifference : Art90Role → Bool
  | .yearlyThenFinalLiquidation | .correctionOfLiquidation => true
  | _ => false

/-- **FINDING.** 103 n.º 1 a) orders annulment "em consequência de correção da liquidação nos termos dos n.os 9 e 10 do artigo
90.º", but neither paragraph corrects an assessment; n.os 11 and 12 do. Depends on reading the reference by the current
numbering of art. 90. Little turns on it, since n.os 11 and 12 themselves order the annulment. -/
theorem annulment_crossref_stale :
    (∀ n ∈ [9, 10], (art90Role n).map annulsDifference = some false) ∧
    (∀ n ∈ [11, 12], (art90Role n).map annulsDifference = some true) := by decide

/-! ## Arts. 110 and 111 — payment of tax assessed by the services -/

/-- Source: Lei 2/2014 [anexo] art. 110 n.º 1 (vigor 1900-01-01). Tax and interest are payable within 30 days of the notification. -/
def assessedPaymentDeadline (notified : Date) : Date := addDays notified 30

/-- Position of an assessed debt on a given day. -/
inductive DebtState
  | settled
  | withinTerm
  | defaultAndEnforcement   -- mora interest runs and enforcement proceedings are opened
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 110 n.os 1, 3, 4 (vigor 1900-01-01). Unpaid at the end of the 30 days: mora interest starts at once and
"há lugar a procedimento executivo". Day numbers are used (`notified.toDays + 30` is the last day). -/
def debtState (notified : Date) (paid : Option Date) (today : Date) : DebtState :=
  let settledBy := match paid with | some p => decide (p.toDays ≤ today.toDays) | none => false
  if settledBy then .settled
  else if today.toDays ≤ notified.toDays + 30 then .withinTerm
  else .defaultAndEnforcement

/-- Source: Lei 2/2014 [anexo] art. 110 n.º 3 (vigor 1900-01-01). Days of mora interest on the debt when it is paid on `paid`. -/
def moraDays (notified paid : Date) : Nat := paid.toDays - (notified.toDays + 30)

/-- Source: Lei 2/2014 [anexo] art. 110 n.º 5 (vigor 1900-01-01); art. 104 n.º 3 (vigor 1900-01-01). Refund resulting from such an assessment: by the
end of the 3rd month after the return was sent, if it was sent in time and without errors of completion; in the other
cases that rule gives no date. -/
def assessedRefundDeadline (returnSent : Option Date) (inTime noErrors : Bool) : Option Date :=
  match returnSent with
  | some s => if inTime && noErrors then some (refundDeadline s) else none
  | none => none

/-- Source: Lei 2/2014 [anexo] art. 110 n.º 5 (vigor 1900-01-01); art. 104 n.º 6 (vigor 1900-01-01). Juros indemnizatórios when that deadline is missed. -/
def assessedRefundInterest (amount : Cents) (annualRate : Rate) (deadline : Option Date) (refunded : Date) : Int :=
  match deadline with
  | some d => interestExact amount annualRate (refunded.toDays - d.toDays)
  | none => 0

/-- Source: Lei 2/2014 [anexo] art. 111 (vigor 1900-01-01). "Não há lugar a cobrança quando ... a importância liquidada for inferior a (euro) 25". -/
def collected (assessed : Cents) : Cents := if assessed < 2500 then 0 else assessed

/-- Arts. 103 and 111 use the same € 25: if the correct tax would not be collected and the assessment is collected, the
excess may still be too small to annul (assessed € 30, due € 20: € 30 is collected, though € 20 would not be). -/
theorem two_de_minimis_rules :
    collected 2000 = 0 ∧ collected (3000 - annulled (some .attributableToServices) 3000 2000 false false) = 3000 := by
  decide

/-! ## Art. 114 — interest and liability for withholdings -/

/-- What the withholding agent failed to do. -/
inductive AgentFailure
  | notWithheld           -- did not withhold, wholly or partly
  | withheldNotDelivered  -- withheld, but did not deliver or delivered late
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 114 n.os 1, 2 (vigor 1900-01-01). Last day of compensatory interest. On account: if withheld but not
delivered in time, the day of payment or assessment; if not withheld, the end of the time for the taxpayer's
periodic return. Definitive: the day of payment or assessment in both cases. -/
def interestEnd (definitive : Bool) (f : AgentFailure) (paymentOrAssessment returnDeadline : Date) : Date :=
  if !definitive && f == .notWithheld then returnDeadline else paymentOrAssessment

/-- Source: Lei 2/2014 [anexo] art. 114 n.os 1–3 (vigor 1900-01-01). Days of interest, from the day after the delivery deadline to
`interestEnd`, both included. n.º 3 applies LGT art. 35: the delay must be attributable to the agent (n.º 1) and the
count may be cut short (n.º 7: `cap`, e.g. 180 days for an error evident in the return). -/
def compensatoryDays (attributable definitive : Bool) (f : AgentFailure) (delivery paymentOrAssessment returnDeadline : Date)
    (cap : Option Nat) : Nat :=
  if attributable then
    let d := (interestEnd definitive f paymentOrAssessment returnDeadline).toDays - delivery.toDays
    match cap with | some c => min d c | none => d
  else 0

/-- Source: Lei 2/2014 [anexo] art. 114 n.os 1–3 (vigor 1900-01-01). Compensatory interest owed by the agent on the sum concerned. -/
def compensatoryInterest (sum : Cents) (annualRate : Rate) (days : Nat) : Int := interestExact sum annualRate days

/-- Who answers for the tax not withheld. -/
inductive Debtor
  | incomeHolder
  | payer
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 114 n.os 4, 5 (vigor 1900-01-01). Subsidiary debtor and the most that can be asked of it: on account, the
paying entity, for the tax found due by the holder, up to the difference between what should have been and what was
withheld; definitive, the holder, for that difference. -/
def subsidiary (definitive : Bool) (shouldWithhold withheld taxFoundDue : Cents) : Debtor × Cents :=
  let diff := max 0 (shouldWithhold - withheld)
  if definitive then (.incomeHolder, diff) else (.payer, min (max 0 taxFoundDue) diff)

/-- When and how the interest is paid. -/
inductive InterestPayment
  | withTheSumsWithheld
  | separatelyBy (lastDay : Date)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 114 n.º 6 a), b) (vigor 1900-01-01). Interest is paid together with sums delivered late, or separately within 30
days of the end of the period for which it is due when an on-account withholding was not made. `none` = n.º 6 is silent
(LGT 35 n.º 8 then joins the interest to the tax debt). -/
def interestPayment (definitive : Bool) (f : AgentFailure) (returnDeadline : Date) : Option InterestPayment :=
  match definitive, f with
  | _, .withheldNotDelivered => some .withTheSumsWithheld
  | false, .notWithheld => some (.separatelyBy (addDays returnDeadline 30))
  | true, .notWithheld => none

/-- On account, keeping the money withheld never costs fewer days than not withholding at all, once payment or assessment
comes after the taxpayer's return deadline. -/
theorem keeping_costs_at_least_as_much (a : Bool) (dl pay ret : Date) (cap : Option Nat) (h : ret.toDays ≤ pay.toDays) :
    compensatoryDays a false .notWithheld dl pay ret cap ≤ compensatoryDays a false .withheldNotDelivered dl pay ret cap := by
  cases a <;> cases cap <;> simp [compensatoryDays, interestEnd] <;> omega

/-- n.º 6 says nothing only for a definitive withholding that was never made. -/
theorem interestPayment_silent (df : Bool) (f : AgentFailure) (r : Date) :
    interestPayment df f r = none ↔ (df = true ∧ f = .notWithheld) := by
  cases df <;> cases f <;> simp [interestPayment]

/-! ## Art. 121-A — country-by-country report -/

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 10 a) (vigor 2017-08-25). "Grupo de empresas multinacionais": companies linked by ownership or control
that must (or would, if listed) consolidate, with two or more companies resident in different jurisdictions, or one
resident in a jurisdiction and taxed in another through a permanent establishment. -/
def isMultinationalGroup (mustConsolidate wouldIfListed residentsInDifferentJurisdictions taxedElsewhereViaPE : Bool) : Bool :=
  (mustConsolidate || wouldIfListed) && (residentsInDifferentJurisdictions || taxedElsewhereViaPE)

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 10 b) (vigor 2017-08-25). "Entidade constituinte": a separate unit in the consolidated accounts (or that
would be, if listed), one left out only for size or materiality, or a permanent establishment of such a unit for
which separate accounts are drawn up. -/
def isConstituent (consolidated wouldIfListed excludedOnlyBySize peOfSuchUnit separateAccountsForPE : Bool) : Bool :=
  consolidated || wouldIfListed || excludedOnlyBySize || (peOfSuchUnit && separateAccountsForPE)

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 10 e) (vigor 2017-08-25). "Entidade-mãe final": a constituent entity whose holdings make it consolidate
(or would, if listed), with no other constituent entity holding such a stake in it. -/
def isUltimateParent (constituent mustConsolidateOrWouldIfListed otherHoldsSuchStakeInIt : Bool) : Bool :=
  constituent && mustConsolidateOrWouldIfListed && !otherHoldsSuchStakeInIt

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 10 i) (vigor 2017-08-25). "Falha sistémica": a qualified agreement is in force, but automatic exchange was
suspended for reasons outside its terms, or the jurisdiction persistently failed to send the reports it holds. -/
def systemicFailure (qualifiedAgreement suspendedOutsideItsTerms persistentlyNotSent : Bool) : Bool :=
  qualifiedAgreement && (suspendedOutsideItsTerms || persistentlyNotSent)

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 1 (vigor 2017-08-25). Consolidated revenue of the immediately preceding period "igual ou superior a (euro)
750 000 000". -/
def meetsThreshold (priorConsolidatedRevenue : Cents) : Bool := decide (75000000000 ≤ priorConsolidatedRevenue)

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 3 (vigor 2017-08-25). The report is due within 12 months of the last day of the group's reporting period. -/
def cbcrDeadline (periodEnd : Date) : Date := addMonths periodEnd 12

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 4 (vigor 2017-08-25). The notification of who reports is due by the end of the term of art. 120 n.os 1, 2. -/
def cbcrNotificationDeadline (periodEnd : Date) : Date := m22Deadline periodEnd

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 4 (vigor 2017-08-25). Does this entity comply with n.º 4? An entity resident or with a permanent
establishment in Portugal, in a group with an entity bound to report, must say electronically, by that day, that it is the
reporting entity or else who is and where that one is resident for tax purposes. -/
def cbcrNotificationOk (residentOrPEInPT groupHasReportingEntity electronic isReporter saysItIsReporter
    identifiesReporterAndItsResidence : Bool) (periodEnd : Date) (sent : Option Date) : Bool :=
  !(residentOrPEInPT && groupHasReportingEntity) ||
    (electronic && (if isReporter then saysItIsReporter else identifiesReporterAndItsResidence) &&
      (match sent with | some d => decide (d.key ≤ (cbcrNotificationDeadline periodEnd).key) | none => false))

/-- The two readings of "na data prevista no n.º 8, para apresentação da declaração por país" in n.º 2 b). -/
inductive N2bReading
  | literalN8    -- n.º 8 refers to "no prazo previsto no n.º 4", i.e. art. 120 n.os 1, 2
  | filingDateN3 -- the date on which the report is actually due, n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 121-A n.os 2 b), 8 (vigor 2017-08-25). Day on which the qualified agreement must be in force, under each reading. -/
def agreementTestDate : N2bReading → Date → Date
  | .literalN8, e => cbcrNotificationDeadline e
  | .filingDateN3, e => cbcrDeadline e

/-- One Portuguese-resident constituent entity and its group, for one reporting period. -/
structure CbcrFacts where
  ultimateParent : Bool
  surrogateParent : Bool
  priorConsolidatedRevenue : Cents
  periodEnd : Date
  /-- n.º 2 a): held or controlled by non-residents "que não estejam obrigadas à apresentação de idêntica declaração" -/
  heldByNonObligedNonResidents : Bool
  /-- n.º 2 b): an international agreement with Portugal is in force where the ultimate parent resides -/
  internationalAgreement : Bool
  /-- n.º 2 b): first day of force of a qualified agreement with that jurisdiction, if any -/
  qualifiedAgreementFrom : Option Date
  /-- n.º 2 c): systemic failure there, notified by the AT to the entity -/
  systemicFailureNotified : Bool

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 1 (vigor 2017-08-25). Ultimate or surrogate parent of a group at or above the threshold. -/
def mustReportAsParent (f : CbcrFacts) : Bool :=
  (f.ultimateParent || f.surrogateParent) && meetsThreshold f.priorConsolidatedRevenue

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 2 a)–c) (vigor 2017-08-25). A resident constituent entity that is not the ultimate parent must also report if
any one of the three conditions holds. The text states no revenue threshold here. -/
def mustReportAsLocal (r : N2bReading) (f : CbcrFacts) : Bool :=
  let agreementInForce := match f.qualifiedAgreementFrom with
    | some s => decide (s.key ≤ (agreementTestDate r f.periodEnd).key) | none => false
  !f.ultimateParent &&
    (f.heldByNonObligedNonResidents || (f.internationalAgreement && !agreementInForce) || f.systemicFailureNotified)

/-- Report filed for the group by a surrogate parent elsewhere (n.º 9). -/
structure SurrogateFiling where
  filed : Date
  residentInEU : Bool
  /-- a) that jurisdiction requires reports conforming to n.º 5 -/
  conformingReportsRequired : Bool
  /-- b) qualified agreement in force for the period -/
  qualifiedAgreement : Bool
  /-- c) that jurisdiction notified Portugal of a systemic failure -/
  failureNotified : Bool
  /-- d) day on which the entity resident there notified that jurisdiction that it is the surrogate parent -/
  notifiedThere : Option Date
  /-- e) the n.º 4 communication was made -/
  n4CommunicationMade : Bool

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 9 a)–e) (vigor 2017-08-25). The local obligation falls away if a surrogate parent filed within the n.º 3 term;
when it is resident outside the EU, only if conditions a) to e) are also met. -/
def releasedBySurrogate (periodEnd : Date) (s : SurrogateFiling) : Bool :=
  decide (s.filed.key ≤ (cbcrDeadline periodEnd).key) &&
    (s.residentInEU ||
      (s.conformingReportsRequired && s.qualifiedAgreement && !s.failureNotified &&
        (match s.notifiedThere with | some d => decide (d.key ≤ periodEnd.key) | none => false) &&
        s.n4CommunicationMade))

/-- What "no prazo previsto no n.º 4" limits in n.º 8. -/
inductive N8Reading
  | termForFiling       -- the designated entity files the report by the n.º 4 day (the words it follows)
  | termForDesignation  -- the designation is made by the n.º 4 day; the report follows n.º 3
  deriving DecidableEq, Repr

/-- Designation of another EU-resident constituent entity to report for all of them (n.º 8). -/
structure Designation where
  /-- day on which the AT was told that this filing is meant to satisfy the obligation of all of them -/
  atInformed : Date
  /-- day on which the designated entity filed the report, if it did -/
  filed : Option Date

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 8 (vigor 2017-08-25). With more than one constituent entity resident in the EU and an n.º 2 condition met, the
group may designate one of them; its report, filed in time and announced to the AT, satisfies the obligation of all. -/
def releasedByDesignation (r8 : N8Reading) (periodEnd : Date) (euConstituents : Nat) (g : Designation) : Bool :=
  decide (1 < euConstituents) &&
    (match g.filed, r8 with
      | none, _ => false
      | some d, .termForFiling => decide (d.key ≤ (cbcrNotificationDeadline periodEnd).key)
      | some d, .termForDesignation => decide (g.atInformed.key ≤ (cbcrNotificationDeadline periodEnd).key) &&
          decide (d.key ≤ (cbcrDeadline periodEnd).key))

/-- Source: Lei 2/2014 [anexo] art. 121-A n.os 1, 2, 8, 9 (vigor 2017-08-25). Must this resident entity itself file the report? `designation` is that of
another entity of the group. -/
def mustReport (r : N2bReading) (r8 : N8Reading) (f : CbcrFacts) (surrogate : Option SurrogateFiling)
    (euConstituents : Nat) (designation : Option Designation) : Bool :=
  mustReportAsParent f ||
    (mustReportAsLocal r f
      && !(match surrogate with | some s => releasedBySurrogate f.periodEnd s | none => false)
      && !(match designation with | some g => releasedByDesignation r8 f.periodEnd euConstituents g | none => false))

/-- Items of the report, per country or jurisdiction; f) is revoked. -/
inductive CbcrItem
  | grossRevenueRelatedAndIndependent | profitBeforeTax | taxAccrued | taxPaid | equity
  | employees | tangibleAssets | entitiesAndActivities | otherRelevant
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 121-A n.º 5 a)–j) (vigor 2017-08-25). The report must give items a) to e) and g) to i) for each jurisdiction; j) only
covers elements "considerados relevantes". -/
def reportComplete (given : List CbcrItem) (relevantExtras : Bool) : Bool :=
  [CbcrItem.grossRevenueRelatedAndIndependent, .profitBeforeTax, .taxAccrued, .taxPaid, .equity, .employees,
    .tangibleAssets, .entitiesAndActivities].all (given.contains ·) &&
    (!relevantExtras || given.contains .otherRelevant)

/-- **FINDING.** Take a foreign parent that is bound by the same threshold at home and a group below € 750 000 000. Because the
parent is "não obrigada à apresentação de idêntica declaração", n.º 2 a) is met and the Portuguese subsidiary must
report, although a Portuguese parent of the same group would not. This depends on reading n.º 2 as written: the threshold is
only in n.º 1, and the n.º 10 a) definition of the group does not contain it. Reading "igualmente obrigada" as importing
the threshold avoids the result. -/
theorem cbcr_small_group_subsidiary (r : N2bReading) (r8 : N8Reading) (n : Nat) (f : CbcrFacts) (hp : f.ultimateParent = false)
    (hsmall : f.priorConsolidatedRevenue < 75000000000)
    (hmirror : f.heldByNonObligedNonResidents = !meetsThreshold f.priorConsolidatedRevenue) :
    mustReport r r8 f none n none = true ∧ mustReport r r8 { f with ultimateParent := true } none n none = false := by
  have ht : meetsThreshold f.priorConsolidatedRevenue = false := by simp [meetsThreshold]; omega
  simp [mustReport, mustReportAsLocal, mustReportAsParent, hp, hmirror, ht]

/-- **FINDING.** The day reached through "n.º 8" always falls before the day on which n.º 3 makes the report due, for every
period end. n.º 8 gives a day for filing only by pointing to n.º 4, the term of a communication, while n.º 3 gives 12 months to
"qualquer outra entidade declarante". Depends on following the references as written. -/
theorem cbcr_n8_date_before_filing (e : Date) :
    (agreementTestDate .literalN8 e).key < (agreementTestDate .filingDateN3 e).key := by
  have h1 := dim_bounds ((mIdx e + 5) / 12) ((mIdx e + 5) % 12 + 1)
  simp only [agreementTestDate, cbcrNotificationDeadline, cbcrDeadline, m22Deadline, lastDayMonthAfter, addMonths, key]
  simp only [mIdx] at *
  omega

/-- **FINDING (consequence).** If n.º 2 b) is the only condition in play and the qualified agreement enters into force between
the two days, the subsidiary must report on the literal reading and need not on the other. -/
theorem cbcr_agreement_flip (f : CbcrFacts) (s : Date) (hp : f.ultimateParent = false)
    (ha : f.heldByNonObligedNonResidents = false) (hi : f.internationalAgreement = true)
    (hc : f.systemicFailureNotified = false) (hs : f.qualifiedAgreementFrom = some s)
    (h1 : (agreementTestDate .literalN8 f.periodEnd).key < s.key)
    (h2 : s.key ≤ (agreementTestDate .filingDateN3 f.periodEnd).key) :
    mustReportAsLocal .literalN8 f = true ∧ mustReportAsLocal .filingDateN3 f = false := by
  simp [mustReportAsLocal, hp, ha, hi, hc, hs, h1, h2]

/-- Same conflict inside n.º 8: if "no prazo previsto no n.º 4" limits the filing, a designated entity that files after that day
but within the 12 months of n.º 3 does not discharge the others; if it limits the designation, it does. -/
theorem cbcr_designated_filing_gap (e d : Date) (n : Nat) (g : Designation) (hn : 1 < n) (hg : g.filed = some d)
    (hi : g.atInformed.key ≤ (cbcrNotificationDeadline e).key)
    (h1 : (cbcrNotificationDeadline e).key < d.key) (h2 : d.key ≤ (cbcrDeadline e).key) :
    releasedByDesignation .termForFiling e n g = false ∧ releasedByDesignation .termForDesignation e n g = true := by
  simp [releasedByDesignation, hg, hn, hi, h1, h2]

/-- Calendar-year 2025: agreement tested on 31 May 2026 or on 31 December 2026. -/
example : agreementTestDate .literalN8 ⟨2025, 12, 31⟩ = ⟨2026, 5, 31⟩ ∧
    agreementTestDate .filingDateN3 ⟨2025, 12, 31⟩ = ⟨2026, 12, 31⟩ := by decide

/-! ## Art. 130 — tax documentation file -/

/-- Source: Lei 2/2014 [anexo] art. 130 n.º 1 (vigor 2019-10-01). Who must keep the file: every IRC taxpayer except those exempt under art. 9. -/
def mustKeepFile (ircTaxpayer exemptArt9 : Bool) : Bool := ircTaxpayer && !exemptArt9

/-- Source: Lei 2/2014 [anexo] art. 130 n.º 1 (vigor 2019-10-01). The file of a period must be ready by the deadline of the annual declaration of art. 117
n.º 1 c) (art. 121: 15th day of the 7th month after the period). -/
def fileReadyBy (periodEnd : Date) : Date := iesDeadline periodEnd

/-- Source: Lei 2/2014 [anexo] art. 130 n.º 1 (vigor 2019-10-01). Kept "durante o prazo de 10 anos": reading that counts from the day the file must be ready. -/
def retentionEndFromDue (periodEnd : Date) : Date := addYears (fileReadyBy periodEnd) 10

/-- Source: Lei 2/2014 [anexo] art. 130 n.º 1 (vigor 2019-10-01). Same 10 years: reading that counts from the end of the tax period. -/
def retentionEndFromPeriod (periodEnd : Date) : Date := addYears periodEnd 10

/-- Where the file is kept. -/
inductive FilePlace
  | premisesInPortugal     -- "estabelecimento ou instalação situada em território português"
  | fiscalRepresentative
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 130 n.º 2 (vigor 2019-10-01). In premises in Portugal, or at the fiscal representative's when the taxpayer has neither
seat nor effective management nor a permanent establishment there. -/
def filePlaceOk (seatOrManagementInPT peInPT : Bool) : FilePlace → Bool
  | .premisesInPortugal => true
  | .fiscalRepresentative => !seatOrManagementInPT && !peInPT

/-- What has to be handed in. -/
structure FileDelivery where
  documentationFile : Bool
  transferPricingFile : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 130 n.os 3, 4 (vigor 2019-10-01). Handed in without being asked, by the annual declaration deadline: large taxpayers
(Unidade dos Grandes Contribuintes) deliver the file and the transfer-pricing documentation, entities under the group
regime the file. -/
def deliveredWithoutRequest (largeTaxpayer groupRegime : Bool) : FileDelivery :=
  ⟨largeTaxpayer || groupRegime, largeTaxpayer⟩

/-- Source: Lei 2/2014 [anexo] art. 130 n.os 3–5 (vigor 2019-10-01). What has to be handed in, counting also a notification by the services, which covers both. -/
def deliveryRequired (largeTaxpayer groupRegime notified : Bool) : FileDelivery :=
  let a := deliveredWithoutRequest largeTaxpayer groupRegime
  ⟨a.documentationFile || notified, a.transferPricingFile || notified⟩

/-- Counting from the end of the period releases the file before counting from the day it had to be ready, for every period. -/
theorem retention_readings_differ (e : Date) (h : 1 ≤ e.m ∧ e.m ≤ 12 ∧ e.d ≤ 31) :
    (retentionEndFromPeriod e).key < (retentionEndFromDue e).key := by
  have h1 := dim_bounds ((12 * e.y + (e.m - 1) + 7) / 12 + 10) ((12 * e.y + (e.m - 1) + 7) % 12 + 1)
  simp only [retentionEndFromPeriod, retentionEndFromDue, fileReadyBy, iesDeadline, Law.IRC.Regimes.dayOfMonthAfter,
    mIdx, addYears, key] at *
  omega

/-! ## Art. 137 — claims and judicial challenges -/

/-- Acts that can be challenged under art. 137. -/
inductive Challengeable
  | assessmentByServices       -- n.º 1
  | selfAssessment             -- n.º 2
  | withholding                -- n.º 2, limited by n.º 3
  | paymentOnAccount           -- n.º 2
  | taxableBaseNoAssessment    -- n.º 5
  | specialPaymentOnAccount    -- n.º 7 (art. 106, revoked)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 137 n.os 1, 2, 5, 7 (vigor 1900-01-01). Who may claim or challenge: the taxpayer, its representatives and those jointly or
subsidiarily liable; the tax base only if it "não dê origem a liquidação de IRC". -/
def mayChallenge (taxpayer representative liableForTax : Bool) (a : Challengeable) (baseGaveRiseToAssessment : Bool) : Bool :=
  (taxpayer || representative || liableForTax) &&
    (match a with | .taxableBaseNoAssessment => !baseGaveRiseToAssessment | _ => true)

/-- Source: Lei 2/2014 [anexo] art. 137 n.º 3 (vigor 1900-01-01). Last day for the income holder to claim against an undue withholding: two years from the end of
the agent's delivery term or, if later, from the day the income was paid or made available. -/
def withholdingClaimEnd (delivery paidOrAvailable : Date) : Date :=
  addYears (if delivery.key < paidOrAvailable.key then paidOrAvailable else delivery) 2

/-- Source: Lei 2/2014 [anexo] art. 137 n.º 3 (vigor 1900-01-01). The holder's claim is only possible against a definitive withholding and within that time. -/
def withholdingClaimOk (definitive : Bool) (delivery paidOrAvailable claim : Date) : Bool :=
  definitive && decide (claim.key ≤ (withholdingClaimEnd delivery paidOrAvailable).key)

/-- Source: Lei 2/2014 [anexo] art. 137 n.º 4 (vigor 1900-01-01). May the court challenge go ahead? For the acts of n.º 2 a prior claim is needed in the cases laid
down in the CPPT (`cpptRequiresClaim`). -/
def courtChallengeOpen (a : Challengeable) (cpptRequiresClaim priorClaimMade : Bool) : Bool :=
  match a with
  | .selfAssessment | .withholding | .paymentOnAccount => !cpptRequiresClaim || priorClaimMade
  | _ => true

/-- Source: Lei 2/2014 [anexo] art. 137 n.º 6 (vigor 1900-01-01). Juros indemnizatórios are owed when the tax is paid and an administrative or judicial procedure
finds an error attributable to the services. -/
def indemnityInterestOwed (taxPaid foundInProcedure errorOfServices : Bool) : Bool :=
  taxPaid && foundInProcedure && errorOfServices

/-- The "se posterior" alternative never operates when the income is paid in the month in which the tax is deducted: the
delivery term then always ends later. -/
theorem claim_runs_from_delivery (deducted paid : Date) (hy : paid.y = deducted.y) (hm : paid.m = deducted.m)
    (hd : paid.d ≤ 31) :
    withholdingClaimEnd (deliveryDeadline deducted) paid = addYears (deliveryDeadline deducted) 2 := by
  unfold withholdingClaimEnd
  rw [if_neg]
  unfold deliveryDeadline
  split <;> simp only [key] <;> omega

/-- For a non-resident, the refund route of 98 n.º 7 stays open longer than the claim of 137 n.º 3 for tax deducted from
January to November, and closes earlier for tax deducted in December (taxable event and payment in the same month). -/
theorem refund_vs_claim (t : Date) (hm : 1 ≤ t.m ∧ t.m ≤ 12) (hd : t.d ≤ 31) :
    (withholdingClaimEnd (deliveryDeadline t) t).key < (refundRequestEnd t).key ↔ t.m ≤ 11 := by
  rw [claim_runs_from_delivery t t rfl rfl hd, refundRequestEnd_eq]
  unfold deliveryDeadline
  split
  · simp only [addYears, key, daysInMonth]; omega
  · have := dim_bounds (t.y + 2) (t.m + 1)
    simp only [addYears, key]; omega

/-! ## Art. 138 — advance pricing agreements -/

/-- Request for an advance agreement on transfer prices. -/
structure ApaRequest where
  /-- operations with entities in special relations, or between the seat and permanent establishments -/
  coveredOperations : Bool
  methodsProposedAndDocumented : Bool       -- n.º 3 a)
  operationsAndDurationIdentified : Bool    -- n.º 3 b)
  signedByAllParties : Bool                 -- n.º 3 c)
  cooperationDeclaration : Bool             -- n.º 3 d)
  /-- the AT must exchange information on the agreement (n.º 3 e), "sendo esse o caso") -/
  exchangeApplies : Bool
  exchangeElementsGiven : Bool              -- n.º 3 e)
  /-- operations with related entities resident in a treaty country are to be included -/
  treatyCounterparty : Bool
  wantsBilateral : Bool
  /-- asked that the request go to the competent authorities (mutual agreement procedure) -/
  askedCompetentAuthorities : Bool
  deriving Repr

/-- Source: Lei 2/2014 [anexo] art. 138 n.os 1–3 (vigor 2019-10-01). Is the request in order? A bilateral or multilateral agreement with a related entity in a
treaty country also needs the request to be submitted to the competent authorities. -/
def apaRequestOk (q : ApaRequest) : Bool :=
  q.coveredOperations && q.methodsProposedAndDocumented && q.operationsAndDurationIdentified && q.signedByAllParties &&
    q.cooperationDeclaration && (!q.exchangeApplies || q.exchangeElementsGiven) &&
    (!(q.treatyCounterparty && q.wantsBilateral) || q.askedCompetentAuthorities)

/-- Source: Lei 2/2014 [anexo] art. 138 n.º 6 (vigor 2019-10-01). Contents: methods, operations, basic assumptions, conditions of revision, revocation and extension,
and a term "que não pode ultrapassar quatro anos" (`last` = last day in force, `start` = first). -/
def apaTermsOk (methods operations assumptions revisionConditions : Bool) (start last : Date) : Bool :=
  methods && operations && assumptions && revisionConditions && decide (last.key < (addYears start 4).key)

/-- Source: Lei 2/2014 [anexo] art. 138 n.os 4, 7 (vigor 2019-10-01). The AT is bound while the law, the circumstances and the basic assumptions do not change; an
agreement reached with foreign authorities first needs the taxpayer's written acceptance. -/
def apaBindsAT (withForeignAuthorities acceptedInWriting lawChanged significantVariation : Bool) : Bool :=
  (!withForeignAuthorities || acceptedInWriting) && !lawChanged && !significantVariation

/-- Source: Lei 2/2014 [anexo] art. 138 n.os 8, 9 (vigor 2019-10-01). The taxpayer may not challenge the content of the agreement, and must report changes to the
request that matter for the mandatory exchange of information. Returns (may challenge, must report). -/
def apaTaxpayerPosition (changeInRequestData relevantForExchange : Bool) : Bool × Bool :=
  (false, changeInRequestData && relevantForExchange)

/-- An agreement from 1 January 2026 can last until 31 December 2029 and not a day more. -/
example : apaTermsOk true true true true ⟨2026, 1, 1⟩ ⟨2029, 12, 31⟩ = true ∧
    apaTermsOk true true true true ⟨2026, 1, 1⟩ ⟨2030, 1, 1⟩ = false := by decide

/-! ## Art. 139 — proof of the actual price of real estate -/

/-- Source: Lei 2/2014 [anexo] art. 139 n.º 1 (vigor 1900-01-01); art. 64 n.º 2 (vigor 1900-01-01). Value used for the taxable profit: the patrimonial tax value (`vpt`) when
the contract is below it, unless the taxpayer proves that the price actually charged was below the `vpt`. -/
def transferValue (contract vpt : Cents) (provenPrice : Option Cents) : Cents :=
  let proofSucceeds := match provenPrice with | some p => decide (p < vpt) | none => false
  if contract < vpt && !proofSucceeds then vpt else contract

/-- Source: Lei 2/2014 [anexo] art. 139 n.º 3 (vigor 1900-01-01). Window for the request, as day numbers (first, last): January of the year after the transfer if
the `vpt` was already final; otherwise the 30 days after the day on which the valuation became final. -/
def proofWindow (transferYear : Nat) (vptFinal : Date) : Nat × Nat :=
  if vptFinal.toDays < toDays ⟨transferYear + 1, 1, 1⟩ then (toDays ⟨transferYear + 1, 1, 1⟩, toDays ⟨transferYear + 1, 1, 31⟩)
  else (vptFinal.toDays + 1, vptFinal.toDays + 30)

/-- Source: Lei 2/2014 [anexo] art. 139 n.os 3, 6 (vigor 1900-01-01). The request is in order if made in the window and with the documents authorising access to the bank
information of the applicant and its directors, for the period of the transfer and the one before. -/
def proofRequestOk (transferYear : Nat) (vptFinal request : Date) (bankAuthorisationsAttached : Bool) : Bool :=
  decide ((proofWindow transferYear vptFinal).1 ≤ request.toDays) &&
    decide (request.toDays ≤ (proofWindow transferYear vptFinal).2) && bankAuthorisationsAttached

/-- Source: Lei 2/2014 [anexo] art. 139 n.º 4 (vigor 1900-01-01). Part of the taxable base whose assessment is suspended by the request: the positive difference
between `vpt` and contract value. -/
def suspendedBase (requested : Bool) (contract vpt : Cents) : Cents := if requested then max 0 (vpt - contract) else 0

/-- Source: Lei 2/2014 [anexo] art. 139 n.º 7 (vigor 1900-01-01). Remedies against a correction under art. 64 n.º 2: (judicial challenge, administrative claim). The first
needs the prior request of n.º 3, the second is never available. -/
def remediesAgainst64 (priorRequest : Bool) : Bool × Bool := (priorRequest, false)

/-- Source: Lei 2/2014 [anexo] art. 139 n.º 8 (vigor 1900-01-01). Effects of challenging the `vpt` itself: (suspends the IRC assessment, suspends the time for the n.º 3
request). Neither. -/
def vptChallengeEffects : Bool × Bool := (false, false)

/-- The proof removes the whole correction, not just the part above the proven price: proving any price below the `vpt`, even
by one cent, brings the value back to the contract. (Art. 64 n.º 6 still lets the AT correct up to the actual price.) -/
theorem proof_all_or_nothing (contract vpt p : Cents) (hp : p < vpt) :
    transferValue contract vpt (some p) = contract ∧
    (contract < vpt → transferValue contract vpt none - transferValue contract vpt (some p) = vpt - contract) := by
  constructor
  · simp [transferValue, hp]
  · intro h; simp [transferValue, hp, h]

theorem jan31 (y : Nat) : toDays ⟨y, 1, 31⟩ = toDays ⟨y, 1, 1⟩ + 30 := by simp [toDays]

/-- In no case does the window close before 31 January of the year after the transfer. -/
theorem priceProof_never_before_31Jan (y : Nat) (f : Date) :
    toDays ⟨y + 1, 1, 31⟩ ≤ (proofWindow y f).2 := by
  have := jan31 (y + 1)
  unfold proofWindow; split <;> simp only <;> omega

/-- The two branches meet without a cliff: a `vpt` that becomes final on 1 January closes on the same 31 January as one that
was final the day before. -/
theorem priceProof_seamless (y : Nat) :
    (proofWindow y ⟨y + 1, 1, 1⟩).2 = (proofWindow y ⟨y, 12, 31⟩).2 := by
  have h1 := jan31 (y + 1)
  have h2 := Law.LGT.Deadlines.toDays_newYear y
  simp only [proofWindow, Nat.lt_irrefl, if_false]
  rw [if_pos (by omega)]
  omega

end Law.Acts.Lei_2_2014.P004
