import Law.Common

/-!
# Varios batch 1919 — DL 149/1983, DL 408/1991 (obrigações de caixa), DL 337/2001 (irradiated food),
# DL 219/2001 (securitisation tax regime), DL 190/2003, DL 175/2004, DL 216/2008, DL 93/2009

## Articles formalized (text read from `data/dre.sqlite3`)
* DL 149/1983 art. 14: two ordinary meetings a year; an extraordinary one when ≥ 3 members request it.
* DL 408/1991 art. 1 (term ≥ 2 years), art. 2 (issuers: credit institutions with own funds
  ≥ 2 500 000 €), art. 6 (nominal value 50 € or multiples; transfer effective vis-à-vis the issuer only
  after the transferee's communication), art. 7 (early repayment only if granted and not before 12
  months; acquisition by the issuer not before 2 years).
* DL 337/2001 art. 1 (scope and the measuring/inspection-instrument exclusion: dose and energy
  limits), art. 5 (labelling mentions), art. 9 (five-year register, its eight items), art. 13
  (accessory sanctions, up to two years, only together with a coima).
* DL 219/2001 art. 2 (tax treatment of the assignment difference, deferral, IRC exemption with the
  25 % holding exception, no withholding), art. 4 (IRS/IRC exemption of non-residents), art. 7 (proof of
  non-resident status: document date window, reference-year rule, derogation for international
  settlement systems, loss of the exemption when not proven).
* DL 190/2003 art. 15: procedure deadlines (8 + 8 days, 30 days of diligences) and outcomes.
* DL 175/2004 art. 3: property transfer; n.º 3 affectation "enquanto for utilizado"; despacho deadline.
* DL 216/2008 art. 2 a) («Lactente» < 12 months), art. 15 (20-day hierarchical appeal).
* DL 93/2009 art. 11 (funders, annual despacho by 31 March, reimbursement form), art. 11-A
  (60/30-day deadlines), art. 12 (100 % comparticipation, direct supply, top-up over third-party
  tables), art. 15 (entry into force 90 days after publication → 2009-07-15).

## Modelling choices
* Money in cents, holding percentages in milli-percent (`Rate`), dose in µGy, energy in keV.
* Day periods are counted as plain calendar days with `Date.addDays`; none of these articles says
  whether they are business days. Month/year periods use `addMonths` (same day number, clamped to the
  last day of the target month) — a modelling choice, no counting rule was read for these acts.
* Judgments ("urgência", "gravidade", entity qualifications) are `Bool` inputs.
* DL 219/2001 art. 2 n.º 1 b): "frações iguais, nos exercícios compreendidos entre a data da cessão
  do crédito e a data do seu vencimento" is read as inclusive of both years; rounding of the fractions
  is not stated, so only the count of exercises is computed.
* DL 93/2009 art. 12 n.º 3: the "diferença" is floored at 0 when the third party covers more than
  the cost (the text does not contemplate it).

## Theorems
* `earlyRepayment_before_minTerm`: art. 7 n.º 1 lets a holder be repaid at 12 months, before the
  2-year minimum term of art. 1 — an express exception, and `acquisition_gap` shows the 12–24-month
  window in which redemption is allowed but purchase by the issuer is not.
* `minIssuerFunds_inclusive`, `nominal_50_multiple`.
* `neutronMeasurement_higher_limit`: a *measuring* instrument using neutrons gets the 0,5 Gy limit,
  50× the 0,01 Gy for neutron *inspection* instruments ("noutros casos").
* `compound_excludes_tratadoIrradiacao`: art. 5 n.º 1 d) admits only two of the three mentions;
  `compound_share_irrelevant`.
* `exempt_at_25_exactly`, `exempt_listed_never`: the 25 % exception is strict ("mais de").
* `art7_loses_exemption_without_proof`.
* `procedure_max_days`: at most 16 days (direct decision) or 46 days (with diligences) of fixed
  periods before the final decision.
* `comparticipation_completes_cost`: art. 12 n.º 3 top-up plus the third-party share equals the cost.
* `entryIntoForce_value`, `max_request_to_delivery`.

## Notes (not findings)
* DL 216/2008 art. 15 appeals "da decisão proferida pela autoridade competente, nos termos do n.º 3
  do artigo 9.º", but art. 9 n.º 3 (read) provides for a *notification* by manufacturer/importer, not a
  decision; the cross-reference is loose but does not remove the appeal right. Its ministry name is
  historical.
* DL 216/2008 art. 2 b) reads garbled in the DB ("que não géneros alimentícios ... ou por uma
  combinação de ambos"); only the decidable a) is encoded.
* DL 93/2009 art. 11-A n.º 1 gives 60 days to communicate the decision but no starting event; the
  request date is assumed.
* DL 337/2001 art. 9 "durante cinco anos" has no starting event; the irradiation date is assumed.
* DL 219/2001 art. 2 n.º 2 (DL 453/99 art. 45 n.º 2 situations) is a `Bool` input; that act was not read.

## Findings
None.
-/

namespace Law.Acts.Varios.P1919

open Law

/-- Shift a date by `k` months, clamping the day to the target month's length (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 149/1983 art. 14 -/

/-- Source: DL 149/1983 [corpo] art. 14 (vigor 1900-01-01). Ordinary meetings of the conselho técnico consultivo per year. -/
def ordinaryMeetingsPerYear : Nat := 2

/-- Source: DL 149/1983 [corpo] art. 14 (vigor 1900-01-01). An extraordinary meeting is due when at least 3 members request it from the president. -/
def extraordinaryMeetingDue (requestingMembers : Nat) : Bool := 3 ≤ requestingMembers

/-! ## DL 408/1991 — obrigações de caixa -/

/-- Source: DL 408/1991 [corpo] art. 1 (vigor 1900-01-01). The repayment term of an obrigação de caixa may not be under two years (24 months). -/
def validTermMonths (months : Nat) : Bool := 24 ≤ months

/-- Source: DL 408/1991 [corpo] art. 2 (vigor 2000-08-15). Minimum own funds of an issuer: 2 500 000 €. -/
def minIssuerFunds : Cents := 250000000

/-- Source: DL 408/1991 [corpo] art. 2 (vigor 2000-08-15). Only credit institutions with own funds ≥ 2 500 000 € may issue. -/
def mayIssue (isCreditInstitution : Bool) (ownFunds : Cents) : Bool :=
  isCreditInstitution && decide (minIssuerFunds ≤ ownFunds)

theorem minIssuerFunds_inclusive : mayIssue true 250000000 = true ∧ mayIssue true 249999999 = false ∧
    ∀ f, mayIssue false f = false := by
  refine ⟨by decide, by decide, fun f => by simp [mayIssue]⟩

/-- Source: DL 408/1991 [corpo] art. 6 n.º 1 (vigor 2000-08-15). Nominal value: 50 € or a multiple of it. -/
def validNominal (v : Cents) : Bool := decide (0 < v) && v % 5000 == 0

theorem nominal_50_multiple : validNominal 5000 = true ∧ validNominal 15000 = true ∧
    validNominal 7500 = false ∧ validNominal 0 = false := by decide

inductive Form | nominative | bearer | bookEntry
  deriving DecidableEq, Repr

/-- Source: DL 408/1991 [corpo] art. 6 n.º 2 n.º 3 (vigor 2000-08-15). Transfer of nominative or book-entry
obligations takes effect towards the issuer only after the transferee's communication; n.º 3 says
nothing about bearer titles (`none`). -/
def transferEffectiveAgainstIssuer : Form → (communicated : Bool) → Option Bool
  | .nominative, c => some c
  | .bookEntry, c => some c
  | .bearer, _ => none

/-- Source: DL 408/1991 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Early repayment: only if the issuer granted the faculty, and not before 12 months after issue; it implies amortisation. -/
def earlyRepaymentAllowed (facultyGranted : Bool) (issue request : Date) : Bool :=
  facultyGranted && decide (addMonths issue 12 ≤ request)

/-- Source: DL 408/1991 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The issuer may not acquire its own obrigações de caixa before two years from issue. -/
def issuerMayAcquire (issue t : Date) : Bool := decide (addMonths issue 24 ≤ t)

/-- Art. 7 n.º 1 lets a holder be repaid at 12 months although art. 1 fixes a term ≥ 2 years. -/
theorem earlyRepayment_before_minTerm :
    earlyRepaymentAllowed true ⟨2020, 1, 15⟩ ⟨2021, 1, 15⟩ = true ∧ validTermMonths 12 = false := by
  decide

/-- Between 12 and 24 months redemption may be allowed while purchase by the issuer is not. -/
theorem acquisition_gap :
    earlyRepaymentAllowed true ⟨2020, 1, 15⟩ ⟨2021, 6, 1⟩ = true ∧
    issuerMayAcquire ⟨2020, 1, 15⟩ ⟨2021, 6, 1⟩ = false := by decide

/-! ## DL 337/2001 — irradiated food -/

inductive Instrument | measuring | inspection
  deriving DecidableEq, Repr
inductive RadType | xray | neutron | other
  deriving DecidableEq, Repr

/-- Source: DL 337/2001 [decreto] art. 1 n.º 2 a) (vigor 1900-01-01). Absorbed-dose ceiling in µGy: 0,01 Gy for inspection instruments using neutrons, 0,5 Gy in other cases. -/
def doseLimitMicroGy : Instrument → RadType → Nat
  | .inspection, .neutron => 10000
  | _, _ => 500000

/-- Source: DL 337/2001 [decreto] art. 1 n.º 2 a) (vigor 1900-01-01). Maximum radiation energy in keV: 10 MeV X-rays, 14 MeV neutrons, 5 MeV others. -/
def energyLimitKeV : RadType → Nat
  | .xray => 10000
  | .neutron => 14000
  | .other => 5000

/-- Source: DL 337/2001 [decreto] art. 1 n.º 1 n.º 2 (vigor 1900-01-01). Whether ionising-radiation exposure of a foodstuff falls under the decree: excluded are a) instrument exposure within dose and energy limits and b) medically supervised sterile diets. -/
def inScope (fromInstrument : Option (Instrument × RadType)) (doseMicroGy energyKeV : Nat)
    (sterileMedicalDiet : Bool) : Bool :=
  let excludedA := match fromInstrument with
    | some (i, r) => decide (doseMicroGy ≤ doseLimitMicroGy i r) && decide (energyKeV ≤ energyLimitKeV r)
    | none => false
  !(excludedA || sterileMedicalDiet)

theorem neutronMeasurement_higher_limit :
    doseLimitMicroGy .measuring .neutron = 50 * doseLimitMicroGy .inspection .neutron ∧
    inScope (some (.inspection, .neutron)) 20000 1000 false = true ∧
    inScope (some (.measuring, .neutron)) 20000 1000 false = false := by decide

inductive Mention | irradiado | tratadoPorIrradiacao | tratadoPorRadiacaoIonizante
  deriving DecidableEq, Repr

inductive LabelCase
  | unitSale | ingredientList | bulkOrIngredientPoster
  | compoundIngredient (sharePermille : Nat)
  | notForConsumer
  deriving DecidableEq, Repr

/-- Source: DL 337/2001 [decreto] art. 5 n.º 1 n.º 2 a) (vigor 1900-01-01). Admissible mentions: all three, except n.º 1 d) (ingredients in compound ingredients), which admits only «Irradiado» or «Tratado por radiação ionizante», whatever the share. -/
def mentionAllowed : LabelCase → Mention → Bool
  | .compoundIngredient _, .tratadoPorIrradiacao => false
  | _, _ => true

/-- Source: DL 337/2001 [decreto] art. 5 n.º 2 b) n.º 3 (vigor 1900-01-01). Compliance of labelling: an allowed mention; for products not for the final consumer, the facility's name and address or DGFCQA reference number; the mention also in accompanying documents. -/
def labelCompliant (c : LabelCase) (m : Option Mention) (facilityIdentified inDocuments : Bool) : Bool :=
  (match m with | some x => mentionAllowed c x | none => false) &&
  (c != .notForConsumer || facilityIdentified) && inDocuments

theorem compound_excludes_tratadoIrradiacao (s : Nat) :
    mentionAllowed (.compoundIngredient s) .tratadoPorIrradiacao = false ∧
    mentionAllowed .unitSale .tratadoPorIrradiacao = true := by simp [mentionAllowed]

/-- "mesmo que constituam menos de 25%": the share never changes the outcome. -/
theorem compound_share_irrelevant (s t : Nat) (m : Mention) :
    mentionAllowed (.compoundIngredient s) m = mentionAllowed (.compoundIngredient t) m := by
  cases m <;> rfl

/-- Source: DL 337/2001 [decreto] art. 9 (vigor 1900-01-01). The eight items a) to h) of the per-batch irradiation register. -/
structure IrradiationRecord where
  natureQuantity : Bool
  batchNumber : Bool
  principal : Bool
  consignee : Bool
  date : Bool
  packaging : Bool
  dosimetry : Bool
  validation : Bool

/-- Source: DL 337/2001 [decreto] art. 9 (vigor 1900-01-01). A register entry is complete only with all eight items. -/
def recordComplete (r : IrradiationRecord) : Bool :=
  r.natureQuantity && r.batchNumber && r.principal && r.consignee && r.date && r.packaging &&
  r.dosimetry && r.validation

/-- Source: DL 337/2001 [decreto] art. 9 (vigor 1900-01-01). Records must be kept for five years (start event assumed: the irradiation date). -/
def mustStillKeep (irradiation today : Date) : Bool := decide (today < addMonths irradiation 60)

/-- Source: DL 337/2001 [decreto] art. 13 (vigor 1900-01-01). Accessory sanctions: only together with a coima, by reason of gravity or fault; interdiction and closure up to two years each. -/
def accessorySanctionsLawful (coimaApplied gravityOrFault : Bool)
    (interdictionMonths closureMonths : Nat) : Bool :=
  coimaApplied && gravityOrFault && decide (interdictionMonths ≤ 24) && decide (closureMonths ≤ 24)

/-! ## DL 219/2001 — securitisation tax regime -/

inductive Treatment
  | income (amt : Cents)
  | cost (amt : Cents)
  | deferredCost (amt : Cents) (exercises : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 219/2001 [corpo] art. 2 n.º 1 n.º 2 (vigor 2003-12-06). Assignment value minus book value: positive → income of the year; negative → cost of the year, or, if the assignor acquires an interest in the assignee's income (and not a n.º 2 situation), deferred in equal fractions over the exercises from assignment to maturity (inclusive). -/
def assignmentTreatment (assignmentValue bookValue : Cents) (acquiresInterest n2Situation : Bool)
    (assignYear maturityYear : Nat) : Treatment :=
  let d := assignmentValue - bookValue
  if 0 ≤ d then .income d
  else if acquiresInterest && !n2Situation then .deferredCost (-d) (maturityYear - assignYear + 1)
  else .cost (-d)

/-- Source: DL 219/2001 [corpo] art. 2 n.º 3 (vigor 2003-12-06). Management fees are income of the exercise in which the right to them arises. -/
def managementFeeYear (rightYear : Nat) : Nat := rightYear

/-- Source: DL 219/2001 [corpo] art. 2 n.º 5 (vigor 2003-12-06). No IRC withholding on income from the assignment of credits. -/
def assignmentWithholding : Bool := false

structure Holder where
  art9CIRC : Bool
  resident : Bool
  hasPE : Bool               -- PE in Portugal to which the income is attributable
  legalPerson : Bool
  residentHolding : Rate     -- direct or indirect holding by residents, milli-percent
  listedJurisdiction : Bool  -- resident in a State/territory on the ministerial list

/-- Source: DL 219/2001 [corpo] art. 4 n.º 2 n.º 3 (vigor 1900-01-01). Non-resident exemption: no PE, unless a legal person held > 25 % by residents or resident in a listed territory. -/
def nonResidentExempt (h : Holder) : Bool :=
  !h.resident && !h.hasPE &&
  !((h.legalPerson && decide (25000 < h.residentHolding)) || h.listedJurisdiction)

/-- Source: DL 219/2001 [corpo] art. 2 n.º 4 (vigor 2003-12-06). IRC exemption of the positive assignment difference: CIRC art. 9 entities, or non-residents on the art. 4 terms (same exception). -/
def assignmentIncomeExempt (h : Holder) : Bool := h.art9CIRC || nonResidentExempt h

theorem exempt_at_25_exactly :
    nonResidentExempt ⟨false, false, false, true, 25000, false⟩ = true ∧
    nonResidentExempt ⟨false, false, false, true, 25001, false⟩ = false := by decide

theorem exempt_listed_never (h : Holder) (hl : h.listedJurisdiction = true) :
    nonResidentExempt h = false := by simp [nonResidentExempt, hl]

/-- Source: DL 219/2001 [corpo] art. 7 n.º 1 a) 3) ii) (vigor 2003-12-06). The residence document must be dated not more than three years before nor more than three months after the operation. -/
def residenceDocDateOk (docIssue operation : Date) : Bool :=
  decide (operation ≤ addMonths docIssue 36) && decide (docIssue ≤ addMonths operation 3)

/-- Source: DL 219/2001 [corpo] art. 7 n.º 1 a) 3) iii) (vigor 2003-12-06). A document indicating a reference year is valid for that year, and for the next year when that is the year of issue. -/
def refYearDocValidFor (refYear issueYear year : Nat) : Bool :=
  year == refYear || (year == refYear + 1 && issueYear == refYear + 1)

/-- Source: DL 219/2001 [corpo] art. 7 n.º 2 d) (vigor 2003-12-06). CIRS arts. 119–120 duties apply unless the international-settlement-system derogation applies. -/
def cirs119_120Apply (intlSettlementDerogation : Bool) : Bool := !intlSettlementDerogation

/-- Source: DL 219/2001 [corpo] art. 7 n.º 3 (vigor 2003-12-06). The exemption only takes effect if the status is proven at the withholding date. -/
def exemptionEffective (eligible provenAtWithholding : Bool) : Bool := eligible && provenAtWithholding

theorem art7_loses_exemption_without_proof (h : Holder) :
    exemptionEffective (nonResidentExempt h) false = false := by simp [exemptionEffective]

/-! ## DL 190/2003 art. 15 -/

inductive Draft | reject | programNow | diligences
  deriving DecidableEq, Repr

/-- Source: DL 190/2003 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The president drafts the decision within eight days of receipt. -/
def draftDays : Nat := 8
/-- Source: DL 190/2003 [corpo] art. 15 n.º 3 (vigor 1900-01-01). The Commission meets within eight days of the draft. -/
def meetingDays : Nat := 8
/-- Source: DL 190/2003 [corpo] art. 15 n.º 4 n.º 5 (vigor 1900-01-01). Diligences within 30 days, then the Commission meets at once. -/
def diligenceDays : Nat := 30

/-- Source: DL 190/2003 [corpo] art. 15 n.º 2 n.º 3 n.º 4 n.º 5 (vigor 1900-01-01). Maximum days of fixed periods from receipt to the final decision, by draft outcome. -/
def maxDaysToDecision : Draft → Nat
  | .reject | .programNow => draftDays + meetingDays
  | .diligences => draftDays + meetingDays + diligenceDays

/-- Source: DL 190/2003 [corpo] art. 15 n.º 8 (vigor 1900-01-01). On rejection the communication or request is destroyed. -/
def mustDestroy (programApplied : Bool) : Bool := !programApplied

theorem procedure_max_days (d : Draft) : maxDaysToDecision d ≤ 46 ∧
    maxDaysToDecision .reject = 16 := by cases d <;> decide

/-! ## DL 175/2004 art. 3 -/

/-- Source: DL 175/2004 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Ministry of Health property stays affected to the university/polytechnic only while used for the schools' duties and current uses; the institution then bears use, upkeep and repair. -/
def healthPropertyAffected (usedForDuties currentUses : Bool) : Bool := usedForDuties && currentUses

/-- Source: DL 175/2004 [corpo] art. 3 n.º 4 n.º 5 (vigor 1900-01-01). Deadline for publishing the identifying despachos. -/
def despachoDeadline : Date := ⟨2004, 12, 31⟩

/-! ## DL 216/2008 -/

/-- Source: DL 216/2008 [decreto] art. 2 (vigor 1900-01-01). a) «Lactente»: a child under 12 months (completed months). -/
def lactente (ageMonths : Nat) : Bool := ageMonths < 12

/-- Source: DL 216/2008 [decreto] art. 15 (vigor 1900-01-01). Last day of the 20-day hierarchical appeal, counted from notification. -/
def appealDeadline (notification : Date) : Date := notification.addDays 20

/-! ## DL 93/2009 — produtos de apoio -/

inductive Funder | acss | issCentrosDistritais | iefp | dgidc
  deriving DecidableEq, Repr
inductive Recipient | hospitals | healthCentres | jobCentres | schools
  deriving DecidableEq, Repr

/-- Source: DL 93/2009 [corpo] art. 11 n.º 1 (vigor 2020-04-01). Which funder makes the funds available to which prescribing structure. -/
def funderOf : Recipient → Funder
  | .hospitals => .acss
  | .healthCentres => .issCentrosDistritais
  | .jobCentres => .iefp
  | .schools => .dgidc

/-- Source: DL 93/2009 [corpo] art. 11 n.º 2 (vigor 2020-04-01). The annual amount is fixed by joint despacho by 31 March. -/
def annualDespachoDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: DL 93/2009 [corpo] art. 11 n.º 3 (vigor 2020-04-01). Funding takes the form of reimbursement when the product was bought beforehand on a prescription justifying urgency, or for repairs. -/
def reimbursementForm (boughtOnUrgentPrescription repair : Bool) : Bool :=
  boughtOnUrgentPrescription || repair

/-- Source: DL 93/2009 [corpo] art. 11-A n.º 1 (vigor 2024-01-01). Deadline to communicate approval/refusal: 60 days (from the request, assumed). -/
def decisionDeadline (request : Date) : Date := request.addDays 60

/-- Source: DL 93/2009 [corpo] art. 11-A n.º 2 (vigor 2024-01-01). Transfer of funding or delivery of the product within 30 days of approval. -/
def deliveryDeadline (approval : Date) : Date := approval.addDays 30

/-- If the 60 days run from the request, delivery may lawfully come 90 days after it. -/
theorem max_request_to_delivery :
    deliveryDeadline (decisionDeadline ⟨2024, 1, 1⟩) = ⟨2024, 3, 31⟩ := by decide +kernel

/-- Source: DL 93/2009 [corpo] art. 12 (vigor 1900-01-01). Comparticipation: n.º 2 health-area prescribers supply directly (no reimbursement, `none`); n.º 3 with an SNS/subsystem/insurer share, the difference between cost and that share; otherwise n.º 1 100 % of cost. -/
def comparticipation (healthPrescriber : Bool) (cost : Cents) (thirdPartyShare : Option Cents) :
    Option Cents :=
  if healthPrescriber then none
  else match thirdPartyShare with
    | some s => some (max 0 (cost - s))
    | none => some cost

/-- With a third-party share within the cost, the top-up plus that share is exactly the cost. -/
theorem comparticipation_completes_cost (cost s : Cents) (h : s ≤ cost) :
    ∃ c, comparticipation false cost (some s) = some c ∧ c + s = cost := by
  unfold Cents at *
  refine ⟨cost - s, ?_, by omega⟩
  simp only [comparticipation, Bool.false_eq_true, ↓reduceIte]
  rw [Int.max_eq_right (by omega)]

/-- Source: DL 93/2009 [corpo] art. 15 (vigor 1900-01-01). Entry into force 90 days after publication (DR n.º 74/2009 of 2009-04-16). -/
def entryIntoForce : Date := (⟨2009, 4, 16⟩ : Date).addDays 90

theorem entryIntoForce_value : entryIntoForce = ⟨2009, 7, 15⟩ := by decide +kernel

end Law.Acts.Varios.P1919
