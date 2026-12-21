import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 97-A/2015 (Regulamento Específico do Domínio da Inclusão Social e Emprego), batch 014:
social innovation (chapter VIII), social infrastructure (chapter IX), deprived communities (chapter X)

## Articles formalized
* art. 230 (capacity-building for social investment): any non-empty combination of consultoria formativa,
  mentoria and formação certificada; certified training at most 20 % of the total cost.
* art. 235 (IIES with social investors): minimum duration of one year, social investors cover at least 30 % of the
  financing needs, eligible public financing above 50 000 euros, plus the qualitative conditions of n.º 2 and the
  exclusion of mere conferences or events (n.º 3).
* art. 242 (Títulos de Impacto Social: who applies, maximum duration of five years).
* art. 243 (TIS payments: no 15 % initial advance, payment only after the contracted results are validated).
* art. 247 (chapter IX eligibility criteria, the ten-year reconversion exclusion, the CIC mapping condition).
* art. 251 (beneficiary obligations: start within 180 days, final documents within 3 months of conclusion,
  definition of the conclusion date, deferred effect of the cadastre duty).
* art. 252 (reduction and revocation: extra revocation grounds of n.º 3, restitution on revocation).
* art. 256 (chapter IX eligible expenditure: percentage-fee intermediaries, second-hand equipment, contributions in
  kind, depreciation, financial charges, cash payments under 250 euros, the exclusions of n.º 8).
* art. 261 (chapter X operation types, with the age / conservation-level test for housing buildings).
* art. 264 (chapter X eligibility criteria, including the ISS opinion of h) and the fallback of i)).

## Triaged
* art. 228: list of result indicators to be contracted; no decidable condition.

## Modelling choices and readings
* Money is `Cents` (`euro n` = n euros). Percentages are compared exactly by cross-multiplication.
* Periods "180 dias" (arts. 251 n.º 1 a, 252 n.º 3 b) are read as consecutive calendar days counted from the day after
  the signature of the termo de aceitação (`Date.toDays`); the text gives no counting rule. "3 meses" (art. 251 n.º 1
  h) uses the civil month rule (`Law.Prazos.addMonths`). "há menos de 10 anos" is measured with `addMonths _ 120`.
* Art. 230 c) "não pode exceder mais de 20 %" is read as "at most 20 %" of the total cost of the operation.
* Art. 235 n.º 1 a) "Duração mínima de um ano" = at least 12 months; durations are in whole months.
* Art. 243: the payment calendar is an input; a TIS payment is due only when its date in the calendar has arrived and
  the results it pays for have been validated. Art. 12 (general payment rules) is not modelled.
* Art. 252 n.º 2 (reduction "proporcional à gravidade") and n.º 1 / n.º 3 grounds taken from art. 23 of DL 159/2014
  are inputs; the revocation of n.º 3 is a power ("podem ainda constituir motivo"), so the model returns the existence
  of a ground, not the decision.
* Art. 256 n.º 4 d) refers to "o limite estabelecido no n.º 2 do presente artigo"; see the notes.
* Art. 261 a): building age is in completed years. Two readings of "idade superior a 30 anos, ou, no caso de idade
  inferior": literal (`housingTypeLiteral`) and the closed reading where the second branch covers every age not above
  30 (`housingTypeClosed`).
* Art. 264 i) is read as: for an operation of art. 261 c) under PI 9.8, when the ISS declines to give an opinion
  because the service is not a typified social response, the opinion requirement of h) is replaced by the building
  test of art. 261 a).

## Findings
* Art. 261 a) (depends on the reading) asks for buildings «que tenham idade superior a 30 anos, ou,
  no caso de idade inferior, que demonstrem um nível de conservação igual ou inferior a dois».
  - If «idade inferior» means below 30 (`housingTypeLiteral`), a building aged exactly 30 years is
    in neither branch: it cannot qualify even at conservation level 1, while a 29-year-old building
    at level 2 does (`housing_gap_at_30`).
  - If «no caso de idade inferior» is every age that is not above 30 (`housingTypeClosed`), the
    30-year-old building enters by the second branch and the gap disappears.
  The two readings differ only at 30 years with level 2 or below (`readings_differ_only_at_30`).

## Notes (not findings)
* Art. 256 n.º 4 d) caps land or real-estate contributions in kind by "o limite estabelecido no n.º 2", but n.º 2 is the
  rule on percentage-fee intermediaries and sets no limit. The text matches Portaria 57-B/2015 art. 7 n.º 7 d), where
  n.º 2 is a 10 % land cap (`landCapPortaria57B`); in art. 256 the reference is empty, so the clause adds only the
  independent valuation (`land_inkind_no_cap_literal`). DL 159/2014 art. 15 n.º 4 keeps European eligibility rules
  applicable, so this is recorded as a note.
* Art. 264 n.º 2 speaks of "A intervenção assinalada na alínea j)"; since the amendment of 2019 (Portaria 66/2019),
  j) is the communication plan and the social intervention is k) (it was j) in the Portaria 41/2018 version). The
  provision is permissive, so the stale letter changes nothing decidable.
* Art. 247 n.º 3 lets the avisos specify "as condições de acesso genericamente referidas no número anterior"; n.º 2 is
  the reconversion exclusion, the general criteria are in n.º 1. Harmless.
* Art. 247 n.º 2 (equipment financed by "fundos europeus") and art. 256 n.º 8 b) (equipment "cofinanciadas") both use
  ten years; 256 n.º 8 b) is the wider exclusion (`reconversion_247_implies_256`).
* Art. 251 n.º 1 a) and art. 252 n.º 3 b) use the same 180 days; a late start with an accepted justification breaks the
  duty of 251 a) but is not a ground under 252 n.º 3 b) (`late_start_excused_not_ground`).
* Art. 256 n.º 2 and n.º 7 repeat DL 159/2014 art. 15 n.ºs 13 and 14.
* Art. 264 i) is garbled at its end ("em caso algum, será emitido parecer de prioridade social e, após conclusão do
  investimento, celebrado acordo ..."); only its first rule is modelled.

## Left out
* Art. 247 n.º 1 a)–g), 251 n.º 1 b)–f), i), 256 n.º 1 a)–k) and 264 n.º 1 a)–e), g), j), k) turn on judgment or
  documents; they are Boolean inputs. Art. 242 n.ºs 1–2 (partnership under DL 159/2014 art. 16 n.º 4 and Portaria
  60-A/2015) are modelled only as the set of admissible applicant kinds.
-/

namespace Law.Acts.Portaria_97_A_2015.P014

open Law

def euro (n : Int) : Cents := n * 100

/-! ## Art. 230 — capacity-building for social investment -/

/-- Source: Portaria 97-A/2015 [anexo] art. 230 a)–c) (vigor 2016-10-14). A capacity-building plan combines
consultoria formativa, mentoria and certified training (costs in cents); eligible when at least one action is
present and certified training is at most 20 % of the total cost of the operation. -/
structure CapacityPlan where
  consultoria : Bool
  mentoria : Bool
  formacao : Bool
  trainingCost : Cents
  totalCost : Cents

/-- Source: Portaria 97-A/2015 [anexo] art. 230 a)–c) (vigor 2016-10-14). Eligibility of the plan. -/
def capacityEligible (p : CapacityPlan) : Bool :=
  (p.consultoria || p.mentoria || p.formacao) &&
  (!p.formacao || decide (100 * p.trainingCost ≤ 20 * p.totalCost))

/-- A plan of training alone cannot be eligible if training is its whole (positive) cost. -/
theorem training_only_ineligible (t : Cents) (ht : 0 < t) :
    capacityEligible ⟨false, false, true, t, t⟩ = false := by
  simp [capacityEligible]; unfold Cents at *; omega

/-! ## Art. 235 — IIES with social investors -/

/-- Source: Portaria 97-A/2015 [anexo] art. 235 n.ºs 1–3 (vigor 2016-10-14). An IIES operation. -/
structure IIESOp where
  durationMonths : Nat
  financingNeeds : Cents
  socialInvestorShare : Cents
  publicEligible : Cents
  newProductOrService : Bool   -- n.º 2
  sustainabilityAfter : Bool   -- n.º 2
  measurableResults : Bool     -- n.º 2
  onlyConferencesOrEvents : Bool -- n.º 3

/-- Source: Portaria 97-A/2015 [anexo] art. 235 n.º 1 a)–c), n.º 2, n.º 3 (vigor 2016-10-14). At least 12 months,
social investors at least 30 % of the financing needs, eligible public financing above 50 000 euros, the three
qualitative conditions, and not merely conferences or events. -/
def iiesEligible (o : IIESOp) : Bool :=
  decide (12 ≤ o.durationMonths) &&
  decide (30 * o.financingNeeds ≤ 100 * o.socialInvestorShare) &&
  decide (euro 50000 < o.publicEligible) &&
  o.newProductOrService && o.sustainabilityAfter && o.measurableResults &&
  !o.onlyConferencesOrEvents

/-- The public-financing threshold is strict: exactly 50 000 euros fails whatever else holds. -/
theorem iies_public_exactly_50000 (o : IIESOp) (h : o.publicEligible = euro 50000) :
    iiesEligible o = false := by
  simp [iiesEligible, h]

/-- Since the social investors' share is at least 30 % of the needs and the public part exceeds 50 000 euros, an
eligible operation whose needs are covered by these two sources alone needs more than 71 428 euros. -/
theorem iies_min_needs (o : IIESOp) (h : iiesEligible o = true)
    (hcov : o.financingNeeds = o.socialInvestorShare + o.publicEligible) :
    euro 71428 < o.financingNeeds := by
  simp [iiesEligible, euro] at h
  obtain ⟨⟨⟨⟨⟨⟨_, h2⟩, h3⟩, _⟩, _⟩, _⟩, _⟩ := h
  unfold euro; unfold Cents at *; omega

/-! ## Arts. 242–243 — Títulos de Impacto Social -/

/-- Source: Portaria 97-A/2015 [anexo] art. 242 n.ºs 1–2 (vigor 1900-01-01). Admissible applicants: a partnership
coordinated by a social investor (n.º 1), or a managing entity or consortium set up for the TIS (n.º 2). -/
inductive TISApplicant
  | partnership (coordinatedBySocialInvestor : Bool)
  | dedicatedEntityOrConsortium

/-- Source: Portaria 97-A/2015 [anexo] art. 242 n.ºs 1–3 (vigor 1900-01-01). Applicant admissible and duration
at most five years (60 months). -/
def tisAdmissible (a : TISApplicant) (durationMonths : Nat) : Bool :=
  (match a with
   | .partnership c => c
   | .dedicatedEntityOrConsortium => true) &&
  decide (durationMonths ≤ 60)

/-- Source: Portaria 97-A/2015 [anexo] art. 243 (vigor 1900-01-01). No initial advance of 15 % for TIS
(the general advance rate, in milli-percent, is replaced by 0). -/
def tisInitialAdvanceRate : Rate := 0

/-- Source: Portaria 97-A/2015 [anexo] art. 243 (vigor 1900-01-01). A TIS payment is due only when its date in
the contracted results-evaluation calendar has come and the contracted results have been validated. -/
def tisPaymentDue (today scheduled : Date) (resultsValidated : Bool) : Bool :=
  decide (scheduled ≤ today) && resultsValidated

theorem tis_no_payment_without_validation (t s : Date) : tisPaymentDue t s false = false := by
  simp [tisPaymentDue]

/-! ## Art. 247 — chapter IX eligibility -/

/-- Source: Portaria 97-A/2015 [anexo] art. 247 n.º 2 (vigor 1900-01-01); also art. 256 n.º 8 b). A previous
financing date is "há menos de 10 anos" when ten years from it have not yet run by the reference date. -/
def lessThanTenYears (financedOn ref : Date) : Bool :=
  decide (ref < Law.Prazos.addMonths financedOn 120)

/-- Source: Portaria 97-A/2015 [anexo] art. 247 n.ºs 1, 2, 4 (vigor 1900-01-01). Inputs for chapter IX
eligibility: criteria a)–g) of n.º 1, the reconversion data of n.º 2 and the mapping condition of n.º 4. -/
structure InfraOp where
  criteria_a_g : Bool
  reconversionChangingUse : Bool
  euFundedOn : Option Date      -- last financing of the equipment by European funds
  socialOrHealthInfra : Bool
  needsMapped : Bool            -- n.º 4 mapping approved by CIC Portugal 2020

/-- Source: Portaria 97-A/2015 [anexo] art. 247 n.ºs 1, 2, 4 (vigor 1900-01-01). Eligibility at date `ref`. -/
def infraEligible (o : InfraOp) (ref : Date) : Bool :=
  o.criteria_a_g &&
  !(o.reconversionChangingUse &&
    (match o.euFundedOn with | some d => lessThanTenYears d ref | none => false)) &&
  (!o.socialOrHealthInfra || o.needsMapped)

/-! ## Art. 251 — beneficiary obligations -/

/-- Source: Portaria 97-A/2015 [anexo] art. 251 n.º 1 a) (vigor 1900-01-01). Execution starts within 180 days
of the signature of the termo de aceitação. -/
def startOnTime (signed started : Date) : Bool :=
  decide (started.toDays ≤ signed.toDays + 180)

/-- Source: Portaria 97-A/2015 [anexo] art. 251 n.º 2 (vigor 1900-01-01). The operation is concluded when all
works are finished and delivered, functionality is proven and all expenditure is fully paid. -/
def concluded (worksFinishedAndDelivered functionalityProven allPaid : Bool) : Bool :=
  worksFinishedAndDelivered && functionalityProven && allPaid

/-- Source: Portaria 97-A/2015 [anexo] art. 251 n.º 1 h) i)–iv) (vigor 1900-01-01). Last day to submit the final
balance claim, final report, provisional reception and accounting extracts: 3 months after conclusion. -/
def finalDocsDeadline (conclusion : Date) : Date := Law.Prazos.addMonths conclusion 3

/-- Source: Portaria 97-A/2015 [anexo] art. 251 n.º 1 g), n.º 3 (vigor 1900-01-01). The cadastre duty applies
only to operations on land with territorial incidence, and only once the cadastre reform diploma is in force;
it must be done by the conclusion date. -/
def cadastreDutyMet (onLandTerritorial reformInForce : Bool) (cadastreDone concl : Option Date) : Bool :=
  if onLandTerritorial && reformInForce then
    match cadastreDone, concl with
    | some c, some e => decide (c ≤ e)
    | some _, none => true
    | none, _ => false
  else true

/-- Source: Portaria 97-A/2015 [anexo] art. 251 n.º 1 a), g), h) (vigor 1900-01-01). The dated obligations of
art. 251 together (b)–f), i) as one Boolean input). -/
def obligationsMet (signed started : Date) (concl : Option Date) (finalDocs : Option Date)
    (onLandTerritorial reformInForce : Bool) (cadastreDone : Option Date) (others : Bool) : Bool :=
  startOnTime signed started &&
  (match concl with
   | none => true
   | some e => match finalDocs with
     | some f => decide (f ≤ finalDocsDeadline e)
     | none => false) &&
  cadastreDutyMet onLandTerritorial reformInForce cadastreDone concl &&
  others

/-! ## Art. 252 — reduction and revocation -/

/-- Source: Portaria 97-A/2015 [anexo] art. 252 n.ºs 1, 3 a)–c) (vigor 1900-01-01). Grounds for revocation:
those of art. 23 n.º 3 of DL 159/2014 (input), lack of accounting record (a), start later than 180 days after
signature without a justified motive accepted by the AG (b), unauthorised other use, lease, sale or charge of the
assets (c). -/
def revocationGround (dl159Ground noAccounting : Bool) (signed started : Date)
    (motiveAccepted : Bool) (otherUseOrSale authorised : Bool) : Bool :=
  dl159Ground || noAccounting ||
  (!startOnTime signed started && !motiveAccepted) ||
  (otherUseOrSale && !authorised)

/-- Source: Portaria 97-A/2015 [anexo] art. 252 n.º 4 (vigor 1900-01-01). On revocation the termo de aceitação
is resolved and the support received must be repaid in full. -/
def restitution (revoked : Bool) (received : Cents) : Cents := if revoked then received else 0

/-- Source: Portaria 97-A/2015 [anexo] art. 252 n.º 2 (vigor 1900-01-01). Reduction of the support for breach of
obligations or results: proportional to the gravity, in terms fixed by the AG; `gravity` is in milli-percent
(0..100000) and is an input. -/
def reducedSupport (support : Cents) (gravity : Rate) : Int :=
  support * (100000 - gravity) / 100000

/-- A late start excused by an accepted motive breaks art. 251 n.º 1 a) but is not itself a revocation ground. -/
theorem late_start_excused_not_ground (s st : Date) (h : startOnTime s st = false) :
    obligationsMet s st none none false false none true = false ∧
    revocationGround false false s st true false false = false := by
  simp [obligationsMet, revocationGround, h]

/-- An unexcused late start is always a revocation ground. -/
theorem late_start_ground (s st : Date) (h : startOnTime s st = false) (a b c d : Bool) :
    revocationGround a b s st false c d = true := by
  simp [revocationGround, h]

/-! ## Art. 256 — chapter IX eligible expenditure -/

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 2 (vigor 2022-11-03). Subcontracts through intermediaries
or consultants paid as a percentage of the financing or of eligible expenditure are not admissible. -/
def subcontractAdmissible (viaIntermediary percentageFee : Bool) : Bool :=
  !(viaIntermediary && percentageFee)

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 3 a)–c) (vigor 2022-11-03). Second-hand equipment: no
previous national or European grant, price not above market value and below a similar new item, technically
suitable and compliant. -/
def secondHandEligible (noPriorGrant : Bool) (price market newPrice : Cents) (suitable : Bool) : Bool :=
  noPriorGrant && decide (price ≤ market) && decide (price < newPrice) && suitable

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 4 a)–e) (vigor 2022-11-03). A contribution in kind. -/
structure InKind where
  providedInAviso : Bool
  value : Cents
  marketCost : Cents
  independentlyVerifiable : Bool
  isLandOrBuilding : Bool
  expertValued : Bool
  isUnpaidWork : Bool
  timeUnits : Nat        -- hours or days effectively spent (e)
  equivalentRate : Cents -- hourly or daily pay of equivalent work (e)

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 4 e) (vigor 2022-11-03). Value of unpaid work: time
effectively spent times the rate of equivalent work. -/
def unpaidWorkValue (k : InKind) : Cents := k.timeUnits * k.equivalentRate

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 4 a)–e) (vigor 2022-11-03). Eligibility of a contribution
in kind given the public support and total eligible expenditure of the operation. The "limite estabelecido no
n.º 2" of d) is an optional cap `landCap` (literally `none`: n.º 2 sets no limit). -/
def inKindEligible (k : InKind) (publicSupport totalEligible : Cents) (landCap : Option Cents) : Bool :=
  k.providedInAviso &&
  decide (publicSupport ≤ totalEligible - k.value) &&
  decide (k.value ≤ k.marketCost) &&
  k.independentlyVerifiable &&
  (!k.isLandOrBuilding || (k.expertValued &&
     match landCap with | some c => decide (k.value ≤ c) | none => true)) &&
  (!k.isUnpaidWork || decide (k.value = unpaidWorkValue k))

/-- Source: Portaria 57-B/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). For comparison only: the 10 % cap of
total eligible expenditure that the identical clause of that act refers to as "n.º 2". -/
def landCapPortaria57B (totalEligible : Cents) : Cents := totalEligible * 10 / 100

/-- Read literally, the land clause of art. 256 n.º 4 d) adds no cap: a land contribution is limited only by the
other conditions, whereas the 57-B cap would exclude a contribution above 10 % of the total. -/
theorem land_inkind_no_cap_literal :
    let k : InKind := ⟨true, euro 50000, euro 50000, true, true, true, false, 0, 0⟩
    inKindEligible k (euro 10000) (euro 100000) none = true ∧
    inKindEligible k (euro 10000) (euro 100000) (some (landCapPortaria57B (euro 100000))) = false := by
  decide

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 5 a)–c) (vigor 2022-11-03). Depreciation of equipment
directly linked to the operation: no grant used for the purchase, compliant with accounting rules, only the
co-financing period. -/
def depreciationEligible (directLink noGrant accountingOk onlyCofinPeriod : Bool) : Bool :=
  directLink && noGrant && accountingOk && onlyCofinPeriod

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 6 (vigor 2022-11-03). Financial charges, commissions and
exchange losses are not eligible, except guarantee costs required by national or European law, by the
Commission decision approving the PO or by the AG. -/
def financialCostEligible (isGuarantee guaranteeRequired : Bool) : Bool :=
  isGuarantee && guaranteeRequired

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 7 (vigor 2022-11-03). Cash payments are not eligible unless
cash is the most frequent means of payment, and then only for a unit amount below 250 euros. -/
def paymentEligible (cash cashMostFrequent : Bool) (unitAmount : Cents) : Bool :=
  !cash || (cashMostFrequent && decide (unitAmount < euro 250))

/-- Source: Portaria 97-A/2015 [anexo] art. 256 n.º 8 a)–b) (vigor 2022-11-03). Not eligible: operation,
maintenance or repair of the infrastructure; reconversions changing the use of equipment co-financed less
than ten years earlier (by any source). -/
def notExcluded256 (operatingCost reconversionChangingUse : Bool) (cofinancedOn : Option Date)
    (ref : Date) : Bool :=
  !operatingCost &&
  !(reconversionChangingUse &&
    (match cofinancedOn with | some d => lessThanTenYears d ref | none => false))

theorem cash_250_excluded : paymentEligible true true (euro 250) = false := by decide

/-- An art. 247 n.º 2 exclusion (European funds) is always also an art. 256 n.º 8 b) exclusion, when the
European financing is a co-financing of the equipment. -/
theorem reconversion_247_implies_256 (o : InfraOp) (ref : Date)
    (h : o.reconversionChangingUse = true ∧
      (match o.euFundedOn with | some d => lessThanTenYears d ref | none => false) = true) :
    notExcluded256 false o.reconversionChangingUse o.euFundedOn ref = false := by
  simp [notExcluded256, h.1, h.2]

/-! ## Art. 261 — chapter X operation types -/

/-- Source: Portaria 97-A/2015 [anexo] art. 261 (vigor 2019-02-21). The four operation types; all must lie in an
integrated action plan for a deprived community with an infra-municipal delimitation. -/
inductive OpType | housing | publicSpace | collectiveEquipment | publicBuildingsEntrepreneurship
  deriving DecidableEq

/-- Source: Portaria 97-A/2015 [anexo] art. 261 a) (vigor 2019-02-21). Literal reading of the building test:
"idade superior a 30 anos, ou, no caso de idade inferior, ... nível de conservação igual ou inferior a dois"
(age in completed years; conservation level per DL 266-B/2012, an input). -/
def housingTypeLiteral (socialOrVacantForSocial mostlyHousing : Bool) (age level : Nat) : Bool :=
  socialOrVacantForSocial && mostlyHousing &&
  (decide (30 < age) || (decide (age < 30) && decide (level ≤ 2)))

/-- Source: Portaria 97-A/2015 [anexo] art. 261 a) (vigor 2019-02-21). Closed reading: the conservation test
applies to every building not above 30 years. -/
def housingTypeClosed (socialOrVacantForSocial mostlyHousing : Bool) (age level : Nat) : Bool :=
  socialOrVacantForSocial && mostlyHousing &&
  (decide (30 < age) || decide (level ≤ 2))

/-- Finding that depends on the reading: if «idade inferior» means below 30, a 30-year-old building
never qualifies, even at the worst conservation level, while a 29-year-old one at level 2 does. If
it means every age not above 30 (`housingTypeClosed`), there is no gap. -/
theorem housing_gap_at_30 :
    (∀ level, housingTypeLiteral true true 30 level = false) ∧
    housingTypeLiteral true true 29 2 = true ∧ housingTypeLiteral true true 31 5 = true := by
  refine ⟨?_, by decide, by decide⟩
  intro level; simp [housingTypeLiteral]

/-- The two readings differ exactly at age 30 with conservation level at most 2. -/
theorem readings_differ_only_at_30 (s m : Bool) (age level : Nat) :
    housingTypeLiteral s m age level ≠ housingTypeClosed s m age level ↔
      (s = true ∧ m = true ∧ age = 30 ∧ level ≤ 2) := by
  cases s <;> cases m <;> simp [housingTypeLiteral, housingTypeClosed] <;>
    by_cases h1 : 30 < age <;> by_cases h2 : age < 30 <;> by_cases h3 : level ≤ 2 <;>
    simp [h1, h2, h3] <;> omega

/-! ## Art. 264 — chapter X eligibility -/

/-- Source: Portaria 97-A/2015 [anexo] art. 264 n.º 1 h)–i) (vigor 2019-02-21). The ISS position on an
operation of art. 261 c). -/
inductive ISSOpinion | favourable | unfavourable | declinedNonTypified | none

/-- Source: Portaria 97-A/2015 [anexo] art. 264 n.º 1 a)–k) (vigor 2019-02-21). Inputs for chapter X eligibility. -/
structure CommunityOp where
  type : OpType
  inPlanAndAxis : Bool          -- a), b), c)
  maturityNeedOpportunity : Bool -- d), e)
  sameAimFundedOn : Option Date -- f): last public national or European financing for the same aim
  autonomous : Bool             -- g)
  iss : ISSOpinion              -- h), i)
  pi98 : Bool                   -- i): intervention under investment priority 9.8
  socialHousingOrVacant : Bool  -- for the art. 261 a) test applied by i)
  mostlyHousing : Bool
  buildingAge : Nat
  conservationLevel : Nat
  communicationPlan : Bool      -- j)
  socialIntervention : Bool     -- k)

/-- Source: Portaria 97-A/2015 [anexo] art. 264 n.º 1 f) (vigor 2019-02-21). No financing for the same aim in
the last 10 years. -/
def notRecentlyFunded (o : CommunityOp) (ref : Date) : Bool :=
  match o.sameAimFundedOn with | some d => !lessThanTenYears d ref | none => true

/-- Source: Portaria 97-A/2015 [anexo] art. 264 n.º 1 h)–i) (vigor 2019-02-21); art. 261 a) (vigor 2019-02-21).
For art. 261 c) operations: favourable ISS opinion, or, under PI 9.8 when the ISS declines because the service is
not typified, the building test of art. 261 a) (closed reading). Other types: no condition. -/
def issCondition (o : CommunityOp) : Bool :=
  if o.type = .collectiveEquipment then
    match o.iss with
    | .favourable => true
    | .declinedNonTypified =>
        o.pi98 && housingTypeClosed o.socialHousingOrVacant o.mostlyHousing o.buildingAge o.conservationLevel
    | _ => false
  else true

/-- Source: Portaria 97-A/2015 [anexo] art. 264 n.º 1 a)–k) (vigor 2019-02-21). Eligibility at date `ref`. -/
def communityEligible (o : CommunityOp) (ref : Date) : Bool :=
  o.inPlanAndAxis && o.maturityNeedOpportunity && notRecentlyFunded o ref && o.autonomous &&
  issCondition o && o.communicationPlan && o.socialIntervention

/-- An unfavourable ISS opinion always excludes a collective-equipment operation. -/
theorem unfavourable_excludes (o : CommunityOp) (ref : Date)
    (ht : o.type = .collectiveEquipment) (hi : o.iss = .unfavourable) :
    communityEligible o ref = false := by
  simp [communityEligible, issCondition, ht, hi]

end Law.Acts.Portaria_97_A_2015.P014
