import Law.Common

/-!
# Portaria 1109-D/2000 (AGRIS regulation, quality products), part 7

## Articles formalized
[anexo] 7 (beneficiary access conditions a)-j), waiver of b) for entities without (sufficient) activity and sole
traders without organised accounting, who must then show the financing of art. 8 n.º 1 j); waiver of e) for entities
constituted in the 90 days before the application), 8 (project access conditions: eligible investment ≤ 250 000 €,
or > 250 000 € and < 300 000 € without access to AGRO measure 2; start strictly after the application with prior
written notice; licensing or location / sanitary / environmental proofs; product value ≥ 50 % of the unit's output;
viability, with economic-financial viability waived for purely environmental projects; own funds ≥ 20 % of the
total cost, counting only equity above 20 % of net total assets), 9 (non-repayable grant of 50 % of eligible
expenses), 13 (chapter III beneficiaries by action type), 17 (at most two projects per beneficiary; aid per producer
per three-year period ≤ 100 000 €), 24 (contract within 30 days of approval; licensing precondition; one contract per
joint beneficiary), 25 (beneficiary obligations; 6-year / 10-year non-alienation of equipment / installations without
prior IFADAP authorisation), 26 (chapter II: start within one year, finish within two years of the contract signature;
chapter III: start within six months, finish by the contract deadline; exceptional extension of the finishing
deadline), 27 (first installment only after 25 % of the eligible investment is executed, unless a contractual advance
under n.º 5; last payment at least 20 % and only with the licences of n.º 4 a) / b)).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 50 % = 50000). Percent comparisons are done exactly by
  cross-multiplication; the 50 % grant is floored to the cent (the text gives no rounding rule).
* Year and month periods move the year / month field of the start date (`addYears`, `addMonths`); day periods use
  `Date.addDays` (consecutive days; the portaria gives no counting rule). Deadlines are inclusive.
* Qualitative requirements (adequate accounting, normal market outlet, viability, "devidamente fundamentadas",
  compliance with sanitary / environmental law, IFADAP authorisation) are `Bool` inputs.
* 8 n.º 1 j): "capitais próprios" counted towards the 20 % are read as fresh own funds brought to the project plus the
  existing equity in excess of 20 % of the net total assets of the year before the application
  (`countedOwnFunds`). Only the excess part is literally fixed by the text.
* 8 n.º 1 d): "Tenham início após a data de apresentação" is read strictly (start date > application date).
* 8 n.º 2 is applied "sem prejuízo do disposto no artigo 10.º", which is outside this batch and not modelled.
* 17: "por cada período de três anos" is modelled as a check over an explicit list of aid amounts granted to the
  producer in the period considered; the choice of period (fixed or rolling) is left to the caller.
* 27 n.º 4: "no mínimo de 20 %" is read as at least 20 % of the total aid granted.

## Notes (not findings)
* 7 n.º 2 requires the waived beneficiaries to show the financing of 8 n.º 1 j), which every project must meet anyway
  under art. 8; for a sole trader without organised accounting the "activo total líquido" of j) may not exist, so
  only fresh own funds can count. Harmless redundancy.
* 7 n.º 1 a) asks for "contabilidade adequada", while n.º 2 contemplates sole traders "sem contabilidade organizada":
  read together, adequate accounting need not be organised accounting. No conflict.
* 8: an eligible investment of exactly 300 000 € is admissible under neither n.º 1 a) nor n.º 2
  (`investment_300000_excluded`); the maximum chapter II grant is therefore below 150 000 € (`ch2_grant_lt_150000`).
* 17 caps aid "por produtor de produto de qualidade", but the chapter III beneficiaries of art. 13 are producer
  groups and OPCs, not individual producers; how the cap is apportioned is not stated. Not modelled beyond the list.
* 26 n.º 3 allows extending only the finishing deadline, not the starting one.
* 27 n.º 4 caps everything paid before the last payment at 80 % of the aid (`before_last_le_80`).
* 24 n.º 1 and 25 still name IFADAP; 24 n.º 3 points to the agreement of art. 20 n.º 2 d) (not in this batch).

## Findings
None.

## Left out
Art. 10 and 20 (outside the batch); the advance mechanism of Reg. (CE) 445/2002 art. 52 (27 n.º 5) is a `Bool`;
27 n.º 1-2 are procedural (who receives and forwards payment requests); 25 a)-d) are qualitative `Bool` duties.
-/

namespace Law.Acts.Portaria_1109_D_2000.P007

open Law

/-- Years added on the year field. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Months added on the month field (keeps the day field). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 7 — beneficiary access conditions (chapter II) -/

structure BeneficiaryInput where
  adequateAccounting : Bool                -- a)
  netPositionPrevYear : Cents              -- b) situação líquida no exercício anterior
  industrialRegistryOk : Bool              -- c) (true when not applicable)
  foodRegistryOk : Bool                    -- d) (true when not applicable)
  noDebtsOrPaymentAssured : Bool           -- e)
  noExclusionDeclared : Bool               -- f) (contracts in the five previous years)
  groupAuthorisedAndControlled : Bool      -- g)
  /-- h) the unit already exists. -/
  existingUnit : Bool
  communityStandardsOk : Bool              -- h)
  fiveYearProductionCommitment : Bool      -- i) (≥ 5 years, labelling)
  previousProjectsConcluded : Bool         -- j)
  /-- n.º 2: no activity, or activity insufficient for a reasoned viability analysis. -/
  noOrInsufficientActivity : Bool
  /-- n.º 2: sole trader without organised accounting. -/
  soleTraderNoOrganisedAccounts : Bool
  /-- n.º 2: the art. 8 n.º 1 j) financing is shown. -/
  financingShown : Bool
  applicationDate : Date
  constitutionDate : Date

/-- Source: Portaria 1109-D/2000 [anexo] art. 7 n.º 2 (vigor 2003-09-29). Cases where n.º 1 b) does not apply. -/
def waiverB (b : BeneficiaryInput) : Bool :=
  b.noOrInsufficientActivity || b.soleTraderNoOrganisedAccounts

/-- Source: Portaria 1109-D/2000 [anexo] art. 7 n.º 3 (vigor 2003-09-29). Constituted in the 90 days before the
application: n.º 1 e) does not apply. -/
def waiverE (b : BeneficiaryInput) : Bool :=
  decide (b.constitutionDate ≤ b.applicationDate) &&
  decide (b.applicationDate ≤ b.constitutionDate.addDays 90)

/-- Source: Portaria 1109-D/2000 [anexo] art. 7 n.º 1 (vigor 2003-09-29). Cumulative access conditions a)-j), with
the waivers of n.º 2 (b) replaced by proof of the 8 n.º 1 j) financing) and n.º 3 (e). -/
def beneficiaryEligible (b : BeneficiaryInput) : Bool :=
  b.adequateAccounting &&
  (if waiverB b then b.financingShown else decide (0 < b.netPositionPrevYear)) &&
  b.industrialRegistryOk && b.foodRegistryOk &&
  (waiverE b || b.noDebtsOrPaymentAssured) &&
  b.noExclusionDeclared && b.groupAuthorisedAndControlled &&
  (!b.existingUnit || b.communityStandardsOk) &&
  b.fiveYearProductionCommitment && b.previousProjectsConcluded

/-- Without a waiver, a non-positive net position excludes the beneficiary. -/
theorem nonpositive_net_excluded (b : BeneficiaryInput) (hw : waiverB b = false)
    (h : b.netPositionPrevYear ≤ 0) : beneficiaryEligible b = false := by
  have : decide (0 < b.netPositionPrevYear) = false := by
    have h' : ¬ ((0 : Int) < b.netPositionPrevYear) := Int.not_lt.mpr h
    simpa using h'
  simp [beneficiaryEligible, hw, this]

/-! ## Art. 8 — project access conditions -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 1 a) (vigor 2001-08-06). Ceiling of eligible investment: 250 000 €. -/
def investCeiling : Cents := 25000000

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 2 (vigor 2001-08-06). Upper bound (exclusive) for projects without
access to AGRO measure 2: 300 000 €. -/
def investUpper : Cents := 30000000

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 1 a) (vigor 2001-08-06); also n.º 2. Admissible size of the
eligible investment: ≤ 250 000 €, or > 250 000 € and < 300 000 € when there is no access to AGRO measure 2. -/
def investmentAdmissible (eligible : Cents) (accessToAgroMeasure2 : Bool) : Bool :=
  decide (eligible ≤ investCeiling) ||
  (!accessToAgroMeasure2 && decide (investCeiling < eligible) && decide (eligible < investUpper))

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 1 j) (vigor 2001-08-06). Own funds counted: fresh own funds plus
the equity exceeding 20 % of the net total assets of the year before the application. -/
def countedOwnFunds (freshOwnFunds equityPrevYear netAssetsPrevYear : Cents) : Int :=
  -- in units of 10⁻⁵ cent
  freshOwnFunds * 100000 + max 0 (equityPrevYear * 100000 - netAssetsPrevYear * 20000)

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 1 j) (vigor 2001-08-06). At least 20 % of the total investment
cost financed by (counted) own funds. -/
def ownFundsOk (totalCost freshOwnFunds equityPrevYear netAssetsPrevYear : Cents) : Bool :=
  decide (totalCost * 20000 ≤ countedOwnFunds freshOwnFunds equityPrevYear netAssetsPrevYear)

structure ProjectInput where
  eligibleInvestment : Cents
  totalCost : Cents
  accessToAgroMeasure2 : Bool
  normalOutlet : Bool                      -- b)
  improvesBaseSector : Bool                -- c) (true when not applicable)
  applicationDate : Date                   -- d)
  startDate : Date                         -- d)
  startNotifiedToDRA : Bool                -- d) prior written notice
  /-- e) the activity is subject to industrial licensing. -/
  subjectToIndustrialLicensing : Bool
  licensingApprovedOrInstructed : Bool     -- e)
  locationApproved : Bool                  -- e) i)
  sanitaryOk : Bool                        -- e) ii)
  environmentalOkOrInstructed : Bool       -- e) iii)
  nameProtected : Bool                     -- f)
  controlBodyOperating : Bool              -- g)
  productValue : Cents                     -- h)
  totalProductionValue : Cents             -- h)
  technicallyViable : Bool                 -- i)
  economicallyFinanciallyViable : Bool     -- i)
  purelyEnvironmental : Bool               -- i)
  freshOwnFunds : Cents                    -- j)
  equityPrevYear : Cents                   -- j)
  netAssetsPrevYear : Cents                -- j)

/-- Source: Portaria 1109-D/2000 [anexo] art. 8 n.º 1 (vigor 2001-08-06). Cumulative project conditions a)-j) (a) as
widened by n.º 2). -/
def projectEligible (p : ProjectInput) : Bool :=
  investmentAdmissible p.eligibleInvestment p.accessToAgroMeasure2 &&
  p.normalOutlet && p.improvesBaseSector &&
  decide (p.applicationDate < p.startDate) && p.startNotifiedToDRA &&
  (if p.subjectToIndustrialLicensing then p.licensingApprovedOrInstructed
   else p.locationApproved && p.sanitaryOk && p.environmentalOkOrInstructed) &&
  p.nameProtected && p.controlBodyOperating &&
  decide (p.totalProductionValue * 50 ≤ p.productValue * 100) &&
  p.technicallyViable && (p.purelyEnvironmental || p.economicallyFinanciallyViable) &&
  ownFundsOk p.totalCost p.freshOwnFunds p.equityPrevYear p.netAssetsPrevYear

/-- A project of exactly 300 000 € is admissible under neither n.º 1 a) nor n.º 2. -/
theorem investment_300000_excluded (a : Bool) : investmentAdmissible 30000000 a = false := by
  cases a <;> decide

/-- Without fresh own funds, an equity not above 20 % of net assets cannot finance any positive cost. -/
theorem equity_below_20pct_fails (cost eq assets : Cents) (hc : 0 < cost)
    (h : eq * 5 ≤ assets) : ownFundsOk cost 0 eq assets = false := by
  simp only [ownFundsOk, countedOwnFunds, decide_eq_false_iff_not]
  unfold Cents at *
  have : eq * 100000 - assets * 20000 ≤ 0 := by omega
  rw [Int.max_eq_left this]; omega

/-! ## Art. 9 — type and level of aid -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 9 (vigor 1900-01-01). Non-repayable grant of 50 % of eligible expenses. -/
def grantRate : Rate := 50000

/-- Source: Portaria 1109-D/2000 [anexo] art. 9 (vigor 1900-01-01). Grant amount (floored to the cent). -/
def grant (eligible : Cents) : Cents := pct eligible grantRate

/-- Every admissible chapter II project gets less than 150 000 € (and at most 125 000 € under n.º 1 a)). -/
theorem ch2_grant_lt_150000 (e : Cents) (a : Bool) (h : investmentAdmissible e a = true) :
    grant e < 15000000 := by
  simp only [investmentAdmissible, investCeiling, investUpper, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq] at h
  simp only [grant, pct, grantRate]
  unfold Cents at *
  rcases h with h | ⟨⟨_, _⟩, h⟩ <;> omega

theorem ch2_grant_le_125000 (e : Cents) (h : e ≤ investCeiling) : grant e ≤ 12500000 := by
  simp only [grant, pct, grantRate, investCeiling] at *; unfold Cents at *; omega

/-! ## Art. 13 — chapter III beneficiaries -/

inductive Entity
  | protectedNameGroup        -- n.º 1 a)
  | recognisedProducerGroup   -- n.º 1 b)
  | controlBody               -- n.º 1 c) OPC
  | farmerConfederation       -- n.º 2
  | cooperativeConfederation  -- n.º 2
  | producerOrganisation      -- n.º 2
  /-- n.º 2: company whose capital is held by n.º 2 organisations; share in milli-percent. -/
  | participatedCompany (shareByOrgs : Rate)
  /-- n.º 3: producer group able to manage the future mention. -/
  | futureMentionGroup
  | other
  deriving DecidableEq

inductive Action
  | controlCertification
  | marketAccess
  | characterisation
  | otherAction
  deriving DecidableEq

/-- Source: Portaria 1109-D/2000 [anexo] art. 13 n.º 1 (vigor 2002-04-16). Beneficiaries of n.º 1 (a), b) any
action; c) OPC only control and certification). -/
def baseBeneficiary : Entity → Action → Bool
  | .protectedNameGroup, _ => true
  | .recognisedProducerGroup, _ => true
  | .controlBody, .controlCertification => true
  | _, _ => false

/-- Source: Portaria 1109-D/2000 [anexo] art. 13 n.º 2 (vigor 2002-04-16). Entities admitted only for market-access
actions, in a joint application with a n.º 1 beneficiary; companies need > 25 % held by those organisations. -/
def marketAccessEntity : Entity → Bool
  | .farmerConfederation | .cooperativeConfederation | .producerOrganisation => true
  | .participatedCompany s => decide (25000 < s)
  | _ => false

/-- Source: Portaria 1109-D/2000 [anexo] art. 13 n.º 3 (vigor 2002-04-16). Whole eligibility rule of art. 13;
`jointWithBase` = joint application with a n.º 1 beneficiary. -/
def ch3Eligible (e : Entity) (a : Action) (jointWithBase : Bool) : Bool :=
  baseBeneficiary e a ||
  (marketAccessEntity e && decide (a = .marketAccess) && jointWithBase) ||
  (decide (e = .futureMentionGroup) && decide (a = .characterisation))

/-- Exactly 25 % participation does not qualify a company under n.º 2. -/
theorem company_25pct_excluded (a : Action) (j : Bool) :
    ch3Eligible (.participatedCompany 25000) a j = false := by
  cases a <;> cases j <;> simp [ch3Eligible, baseBeneficiary, marketAccessEntity]

/-! ## Art. 17 — limits on projects -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 17 (vigor 2001-08-06). Aid ceiling per quality-product producer and
three-year period: 100 000 €. -/
def aidCap3y : Cents := 10000000

/-- Source: Portaria 1109-D/2000 [anexo] art. 17 (vigor 2001-08-06). At most two projects per beneficiary, and total
aid to the producer in the three-year period (listed amounts) within the cap. -/
def art17Ok (projectsByBeneficiary : Nat) (aidsInPeriod : List Cents) : Bool :=
  decide (projectsByBeneficiary ≤ 2) && decide (aidsInPeriod.foldl (· + ·) 0 ≤ aidCap3y)

/-! ## Art. 24 — aid contract -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Last day for the IFADAP contract: 30 days
from approval. -/
def contractDeadline (approval : Date) : Date := approval.addDays 30

/-- Source: Portaria 1109-D/2000 [anexo] art. 24 n.º 2 (vigor 1900-01-01). A contract may be signed (in time, n.º 1)
only if, where industrial licensing applies, the licensing was approved. -/
def contractAllowed (approval signing : Date) (licensingApplies licensingApproved : Bool) : Bool :=
  decide (approval ≤ signing) && decide (signing ≤ contractDeadline approval) &&
  (!licensingApplies || licensingApproved)

/-! ## Art. 25 — beneficiary obligations -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 25 e) (vigor 1900-01-01). Lock-in years: 6 for equipment (from
acquisition), 10 for installations (from the end of works). -/
def lockYears (installation : Bool) : Nat := if installation then 10 else 6

/-- Source: Portaria 1109-D/2000 [anexo] art. 25 e) (vigor 1900-01-01). A cession, lease, sale or encumbrance on
`act` breaches e) when it falls within the lock-in period and was not authorised in advance by IFADAP. -/
def disposalBreach (installation : Bool) (reference act : Date) (priorAuthorisation : Bool) : Bool :=
  decide (act < addYears reference (lockYears installation)) && !priorAuthorisation

/-- Source: Portaria 1109-D/2000 [anexo] art. 25 a) (vigor 1900-01-01); also b)-d). Qualitative duties: aid used only
for the project, other financing ensured, requirements kept (changes need prior IFADAP authorisation), schedule met. -/
def otherDutiesOk (aidOnlyForProject financingEnsured requirementsKept scheduleMet : Bool) : Bool :=
  aidOnlyForProject && financingEnsured && requirementsKept && scheduleMet

/-! ## Art. 26 — execution deadlines -/

inductive Chapter | ii | iii

/-- Source: Portaria 1109-D/2000 [anexo] art. 26 n.º 1 (vigor 2001-08-06); also n.º 2. Last day to start: one year
(chapter II) or six months (chapter III) after contract signature. -/
def startDeadline : Chapter → Date → Date
  | .ii, s => addYears s 1
  | .iii, s => addMonths s 6

/-- Source: Portaria 1109-D/2000 [anexo] art. 26 n.º 1 (vigor 2001-08-06); also n.º 2-3. Last day to finish: two years
after signature (chapter II) or the contract deadline (chapter III); replaced by an exceptional extension granted by
the AGRIS coordinator when given. -/
def finishDeadline (c : Chapter) (signing contractFinish : Date) (extension : Option Date) : Date :=
  match extension with
  | some d => d
  | none => match c with
    | .ii => addYears signing 2
    | .iii => contractFinish

/-- Source: Portaria 1109-D/2000 [anexo] art. 26 n.º 1 (vigor 2001-08-06); also n.º 2-3. Execution in time. -/
def executionOnTime (c : Chapter) (signing contractFinish start finish : Date) (extension : Option Date) : Bool :=
  decide (start ≤ startDeadline c signing) && decide (finish ≤ finishDeadline c signing contractFinish extension)

/-- The extension never moves the starting deadline. -/
theorem extension_not_start (c : Chapter) (s cf st f : Date) (d : Date)
    (h : ¬ st ≤ startDeadline c s) : executionOnTime c s cf st f (some d) = false := by
  simp [executionOnTime, h]

/-! ## Art. 27 — payment -/

/-- Source: Portaria 1109-D/2000 [anexo] art. 27 n.º 3 (vigor 2003-09-29); also n.º 5. The first installment may be
paid only once 25 % of the eligible investment is executed, unless a contractual advance applies. -/
def firstPaymentAllowed (eligible executed : Cents) (contractualAdvance : Bool) : Bool :=
  contractualAdvance || decide (eligible * 25 ≤ executed * 100)

/-- Source: Portaria 1109-D/2000 [anexo] art. 27 n.º 4 (vigor 2003-09-29). The last payment is at least 20 % of the
aid and requires: definitive operating authorisation (industrial licensing), or occupation licence, sanitary licence
when required, and proof of environmental compliance. -/
def lastPaymentAllowed (totalAid lastPayment : Cents) (industrial definitiveAuth occupationLicence
    sanitaryRequired sanitaryLicence environmentalProof : Bool) : Bool :=
  decide (totalAid * 20 ≤ lastPayment * 100) &&
  (if industrial then definitiveAuth
   else occupationLicence && (!sanitaryRequired || sanitaryLicence) && environmentalProof)

/-- Whatever is paid before a lawful last payment is at most 80 % of the aid. -/
theorem before_last_le_80 (aid earlier last : Cents) (hsum : earlier + last = aid)
    (i d o sr sl e : Bool) (h : lastPaymentAllowed aid last i d o sr sl e = true) :
    earlier * 100 ≤ aid * 80 := by
  simp only [lastPaymentAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

end Law.Acts.Portaria_1109_D_2000.P007
