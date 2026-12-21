import Law.Common

/-!
# Portaria 214/2019 (Medida de Apoio ao Regresso de Emigrantes a Portugal, Programa Regressar), batch 007

## Articles formalized
3 (recipients: emigrants and their family members), 4 (eligible work, definition of emigrant and family member,
interior exceptions, capital thresholds), 5 (support of 7 or 5 IAS, part-time reduction, complementary supports,
20 % and 25 % increases), 6 (eligible expenses: 12th month, once per member), 8 (application window, documents,
30 / 10 working days, caducidade), 9 (obligations: 12-month maintenance, 10 working days notice, interior),
10 (payment 70 % / 30 %, 13th and 14th month), 11 (restitution), 14 (IEFP regulation in 10 working days,
evaluation within two years).

## Modelling choices and readings
* Amounts are in exact fractions of the IAS: one unit is IAS / 160 000 (`perIAS`), which makes every amount of
  art. 5 (0,75, 1,25, 1,5, 3, 5, 7 IAS, 20 %, 25 %, part-time pro rata over 40 hours) an integer. Conversion to
  cents (`toCents`) floors; the statute does not say how to round. The IAS itself is a parameter.
* Periods (working days, months) are kept symbolic; working days are not counted here. The application opening
  date (15 working days after publication, art. 8 n.º 1) is a parameter.
* 5 n.ºs 5 and 6: both increases are computed on the n.º 1 support after the part-time reduction of n.º 2 (n.º 2
  reduces "o apoio financeiro previsto no número anterior"). The 20 % increase is capped at 3 IAS; the household
  "uma vez" rule of n.º 7 is a `Bool` input.
* 3 n.º 1 b): "há pelo menos três anos" is measured by same day and month three years later.
* 4 n.º 6: read as widening only the degree of kinship in the straight line ("em qualquer grau"); the 12 months of
  residence abroad of n.º 4 is kept, since n.º 6 applies "sem prejuízo do disposto no n.º 4".
* 11: the general rule of n.º 1 ("eventualmente, a restituição, total ou proporcional") turns on judgment and is
  not decided. Simulation (n.º 8) and breach of the interior obligation (n.º 9) are checked before the exemption
  of n.º 7.

## Findings
* 5 n.º 1 against 4 n.º 1 c) (`bolsa_elegivel_sem_apoio`; depends on the reading): «Contratos de
  bolsa celebrados ao abrigo da Lei n.º 40/2004» are an eligible modality (and 8 n.º 3 d) asks for
  their documents), but 5 n.º 1 names only open-ended contracts and business creation (7 IAS) and
  fixed-term contracts of 12 months or more (5 IAS).
  - If that list is exhaustive (`baseSupport`), an eligible bolsa holder gets no amount, and no
    complementary support either (5 n.º 4: «Ao apoio financeiro previsto no n.º 1 podem acrescer»).
  - If a bolsa counts as the closest modality, the fixed-term contract of 12 months or more, it gets
    the 5 IAS of 5 n.º 1 b) and the defect disappears. No definition encodes that second reading.
* 11 n.º 4: «No caso previsto na alínea d) do número anterior», but n.º 3 has no alíneas; the
  closure of activity is alínea d) of n.º 2. Only the reference is wrong: the exemption does apply
  to closure, because n.º 4 itself counts the 30 working days from the «cessação da atividade», and
  Portaria 23/2021 art. 3 (DB note to art. 11) extends the period of n.os 3 and 4 for «os casos
  previstos nas alíneas a), b) e d) do n.º 2 do artigo 11.º». `art11_4_leituras_diferem` compares
  this with the letter alone.

## Notes (not findings)
* 11 n.º 9 cites "n.º 5 ou n.º 6 do artigo 9.º"; art. 9 has no n.º 6. The n.º 5 obligation is still covered.
* 8 n.º 3 c) cites "n.os 6 a 8 do artigo 4.º" for self-employment; n.º 6 concerns family members, while n.º 9 (25 %
  holdings) is the self-employment rule left out. Only a document list; no rule changes.
* 3 n.º 2: family members need only alíneas a) and c) of n.º 1, not d) (no IEFP default). Encoded as written.
* 5 n.º 3, 8 n.º 5 b) c), 9 n.º 3 b), 10 n.º 1 b) and n.º 2 are revoked.
* 10 n.º 1: 70 % + 30 % = 100 % on both tracks; the 30 % falls after the 12-month maintenance period of art. 9 on
  both tracks (13th month from contract start, 14th from approval).

## Left out
The content of the documents (8 n.ºs 2-3), the substance of the termo de aceitação beyond its deadlines (9 n.º 1),
the means of proof of 10 n.º 5, the definition of agregado familiar by reference to DL 70/2010 (5 n.º 9), and
the RMMG / IRCT conformity of 4 n.º 1 a) ii) (a `Bool` input).
-/

namespace Law.Acts.Portaria_214_2019.P007

open Law

/-- A period as the statute states it (counting rules are not applied here). -/
inductive Period where
  | workingDays (n : Nat)
  | months (n : Nat)
  | years (n : Nat)
  deriving DecidableEq, Repr

/-- Same day and month, `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 3 — recipients -/

/-- Source: Portaria 214/2019 [corpo] art. 3 n.º 1 a) (vigor 2025-10-08). Work must start between 2019-01-01 and 2025-12-31. -/
def startWindowOk (start : Date) : Bool :=
  decide (Date.mk 2019 1 1 ≤ start) && decide (start ≤ Date.mk 2025 12 31)

structure Applicant where
  isEmigrant : Bool          -- art. 4 n.º 3 test, see `emigrantDef`
  isFamilyOfEmigrant : Bool  -- art. 4 n.ºs 4 / 6 test, see `familyMember`
  emigrantLeftPortugal : Date   -- departure of the emigrant concerned
  workStart : Date
  contribAndTaxRegular : Bool   -- n.º 1 c)
  inDefaultWithIEFP : Bool      -- n.º 1 d)
  deriving Repr

/-- Source: Portaria 214/2019 [corpo] art. 3 n.º 1 b) (vigor 2025-10-08). Left Portugal at least three years before the start of work. -/
def leftThreeYearsBefore (a : Applicant) : Bool :=
  decide (plusYears a.emigrantLeftPortugal 3 ≤ a.workStart)

/-- Source: Portaria 214/2019 [corpo] art. 3 n.º 1 (vigor 2025-10-08). Emigrants: a) to d) cumulatively; n.º 2: their family members need a) and c) (and the emigrant must satisfy b)). -/
def isRecipient (a : Applicant) : Bool :=
  (a.isEmigrant && startWindowOk a.workStart && leftThreeYearsBefore a
     && a.contribAndTaxRegular && !a.inDefaultWithIEFP)
  || (a.isFamilyOfEmigrant && leftThreeYearsBefore a
     && startWindowOk a.workStart && a.contribAndTaxRegular)

/-- A family member in default with the IEFP is still a recipient (n.º 2 does not cite alínea d)). -/
theorem family_default_irrelevant (a : Applicant) (hf : a.isFamilyOfEmigrant = true)
    (hb : leftThreeYearsBefore a = true) (hw : startWindowOk a.workStart = true)
    (hc : a.contribAndTaxRegular = true) : isRecipient { a with inDefaultWithIEFP := true } = true := by
  simp [isRecipient, leftThreeYearsBefore, hf, hc, hw] at *
  exact hb

/-! ## Art. 4 — eligible work and definitions -/

inductive ContractType where
  | openEnded
  | fixedTermCertain (initialMonths : Nat)
  | fixedTermUncertain (expectedMonths : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 214/2019 [corpo] art. 4 n.º 2 (vigor 2025-10-08). Open-ended, or fixed-term (certain or uncertain) of 12 months or more. -/
def contractTypeOk : ContractType → Bool
  | .openEnded => true
  | .fixedTermCertain m => decide (12 ≤ m)
  | .fixedTermUncertain m => decide (12 ≤ m)

inductive SelfForm where
  | independentWorker   -- i)
  | forProfitEntity     -- ii)
  | cooperative         -- iii)
  | acquisition         -- iv)
  deriving DecidableEq, Repr

inductive Activity where
  | employment (c : ContractType) (start : Date) (rmmgAndIrctOk : Bool)
      (employerRegisteredMainland : Bool) (returnOfPostedWorker : Bool)
  | selfEmployment (f : SelfForm) (start : Date) (inMainland : Bool) (createsOwnFullTimePost : Bool)
      (capitalPermille votesPermille : Nat)   -- holdings of the recipient, per mille
      (relatedHoldingPermille : Nat)          -- iv): holding of spouse / relatives in the transferor
  | bolsa (start : Date)                      -- c) contrato de bolsa, Lei 40/2004
  deriving Repr

/-- Source: Portaria 214/2019 [corpo] art. 4 n.º 1 (vigor 2025-10-08). Eligible activity with n.ºs 2, 5, 7, 8 and 9; `interior` is the location test of Portaria 208/2017. -/
def activityEligible (interior : Bool) : Activity → Bool
  | .employment c s ok reg posted =>
      startWindowOk s && ok && contractTypeOk c && (reg || interior) && !posted
  | .selfEmployment f s main fullTime cap votes related =>
      startWindowOk s && main && fullTime
      && (match f with
          | .independentWorker => true
          | _ => decide (500 < cap) && decide (500 < votes))
      && (match f with
          | .acquisition => decide (related < 250)
          | _ => true)
  | .bolsa s => startWindowOk s

/-- Source: Portaria 214/2019 [corpo] art. 4 n.º 3 (vigor 2025-10-08). Emigrant: Portuguese national with at least 12 months of permanent residence abroad. -/
def emigrantDef (national : Bool) (monthsPermanentAbroad : Nat) : Bool :=
  national && decide (12 ≤ monthsPermanentAbroad)

inductive Kin where
  | spouse                      -- cônjuge ou equiparado
  | straight (degree : Nat)     -- parente ou afim, linha reta
  | collateral (degree : Nat)   -- parente ou afim, linha colateral
  deriving DecidableEq, Repr

/-- Source: Portaria 214/2019 [corpo] art. 4 n.º 4 (vigor 2025-10-08). Family member: spouse, straight line up to 2nd degree, collateral up to 3rd, with 12 months abroad; n.º 6: in the interior, any degree of the straight line. -/
def familyMember (interior : Bool) (k : Kin) (monthsAbroad : Nat) : Bool :=
  decide (12 ≤ monthsAbroad) &&
  match k with
  | .spouse => true
  | .straight d => interior || decide (d ≤ 2)
  | .collateral d => decide (d ≤ 3)

/-- A great-grandparent qualifies only in the interior. -/
theorem greatGrandparent_only_interior :
    familyMember true (.straight 3) 12 = true ∧ familyMember false (.straight 3) 12 = false := by decide

/-! ## Art. 5 — amounts (unit: IAS / 160 000) -/

/-- Exact unit: one IAS. -/
def perIAS : Nat := 160000

/-- Floor conversion to cents for a given IAS value in cents. -/
def toCents (ias : Cents) (units : Nat) : Cents := ias * units / perIAS

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 1 (vigor 2023-05-03). 7 IAS for open-ended contracts and business / self-employment creation, 5 IAS for fixed-term of 12 months or more; nothing is fixed for anything else. -/
def baseSupport : Activity → Option Nat
  | .employment .openEnded .. => some (7 * perIAS)
  | .employment (.fixedTermCertain m) .. => if 12 ≤ m then some (5 * perIAS) else none
  | .employment (.fixedTermUncertain m) .. => if 12 ≤ m then some (5 * perIAS) else none
  | .selfEmployment .. => some (7 * perIAS)
  | .bolsa _ => none

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 2 (vigor 2023-05-03). Pro rata reduction over a 40-hour week for part-time work. -/
def partTime (base : Nat) (weeklyHours : Nat) : Nat :=
  if weeklyHours < 40 then base * weeklyHours / 40 else base

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 5 (vigor 2023-05-03). +20 % per household member settling in Portugal, capped at 3 IAS; n.º 7: once per household. -/
def familyIncrease (support : Nat) (members : Nat) (householdAlreadyUsed : Bool) : Nat :=
  if householdAlreadyUsed then 0 else min (support * 20 / 100 * members) (3 * perIAS)

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 6 (vigor 2023-05-03). +25 % when the place of work is in the interior (Portaria 208/2017). -/
def interiorIncrease (support : Nat) (interior : Bool) : Nat :=
  if interior then support * 25 / 100 else 0

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 8 (vigor 2023-05-03). Main support with increases; once per recipient (`alreadyReceived`). -/
def mainSupport (act : Activity) (weeklyHours members : Nat) (householdUsed interior alreadyReceived : Bool) :
    Option Nat :=
  if alreadyReceived then none else
  (baseSupport act).map fun b =>
    let s := partTime b weeklyHours
    s + familyIncrease s members householdUsed + interiorIncrease s interior

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 4 a) (vigor 2023-05-03). Travel: 0,75 IAS per returning member from Europe, 1,25 IAS from outside, capped at 3 IAS; n.º 7: once per household. -/
def travelSupport (fromEurope fromOutside : Nat) (householdUsed : Bool) : Nat :=
  if householdUsed then 0
  else min (fromEurope * (perIAS * 3 / 4) + fromOutside * (perIAS * 5 / 4)) (3 * perIAS)

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 4 b) (vigor 2023-05-03). Transport of goods: fixed 3 IAS per household; n.º 7: once per household. -/
def goodsSupport (householdUsed : Bool) : Nat := if householdUsed then 0 else 3 * perIAS

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 4 c) (vigor 2023-05-03). Recognition of qualifications: proven expense, capped at 1,5 IAS. -/
def recognitionSupport (provenExpense : Nat) : Nat := min provenExpense (perIAS * 3 / 2)

/-- Source: Portaria 214/2019 [corpo] art. 5 n.º 10 (vigor 2023-05-03). Self-employment: supports only if the activity still runs at the first instalment. -/
def selfEmploymentPayable (activeAtFirstInstalment : Bool) : Bool := activeAtFirstInstalment

/-- Finding (depends on the reading): if the list of 5 n.º 1 is exhaustive, an eligible bolsa holder
has no amount under it, hence nothing at all. If a bolsa counts as a fixed-term contract of 12
months or more, it has the amount of 5 n.º 1 b). -/
theorem bolsa_elegivel_sem_apoio (s : Date) (interior : Bool) (h : startWindowOk s = true)
    (hrs m : Nat) (hu i r : Bool) :
    activityEligible interior (.bolsa s) = true ∧ mainSupport (.bolsa s) hrs m hu i r = none := by
  refine ⟨h, ?_⟩
  cases r <;> rfl

/-- The 20 % increase never exceeds 3 IAS and for a full-time 7-IAS support the cap binds from the third member. -/
theorem familyIncrease_cap (s m : Nat) (u : Bool) : familyIncrease s m u ≤ 3 * perIAS := by
  unfold familyIncrease; split <;> omega

theorem familyIncrease_7IAS :
    familyIncrease (7 * perIAS) 2 false = 7 * perIAS * 2 / 5 ∧
    familyIncrease (7 * perIAS) 3 false = 3 * perIAS := by decide

/-- Travel cap: four European returners already reach it, three from outside Europe exceed it. -/
theorem travel_cap :
    travelSupport 4 0 false = 3 * perIAS ∧ travelSupport 0 3 false = 3 * perIAS ∧
    travelSupport 0 2 false = 5 * perIAS / 2 := by decide

/-- Maximum full-time open-ended support in the interior with a large household: 7 + 3 + 1,75 IAS. -/
theorem max_main_support (start : Date) (ok reg : Bool) :
    mainSupport (.employment .openEnded start ok reg false) 40 10 false true false
      = some (7 * perIAS + 3 * perIAS + 7 * perIAS / 4) := by
  simp [mainSupport, baseSupport, partTime, familyIncrease, interiorIncrease, perIAS]

/-! ## Art. 6 — eligible expenses -/

/-- Source: Portaria 214/2019 [corpo] art. 6 n.º 1 (vigor 2023-05-03). Complementary-support expenses up to the 12th month after contract start (employment) or approval (self-employment); n.º 2: once per household member. -/
def expenseEligible (monthsSinceTrigger : Nat) (memberAlreadyFunded : Bool) : Bool :=
  decide (monthsSinceTrigger ≤ 12) && !memberAlreadyFunded

/-! ## Art. 8 — application -/

/-- Source: Portaria 214/2019 [corpo] art. 8 n.º 1 (vigor 2025-10-08). Applications from the opening date (15 working days after publication, parameter) to 2026-03-31, approved within the budget. -/
def applicationAdmissible (opening submitted : Date) (withinBudget : Bool) : Bool :=
  decide (opening ≤ submitted) && decide (submitted ≤ Date.mk 2026 3 31) && withinBudget

/-- Source: Portaria 214/2019 [corpo] art. 8 n.º 4 (vigor 2025-10-08). IEFP decides within 30 working days of submission. -/
def decisionDeadline : Period := .workingDays 30

/-- Source: Portaria 214/2019 [corpo] art. 8 n.º 5 a) (vigor 2025-10-08). Acceptance term and IBAN within 10 working days of notification; d) proof of recognition expenses by the 12th month. -/
def acceptanceDeadline : Period := .workingDays 10

/-- Source: Portaria 214/2019 [corpo] art. 8 n.º 6 (vigor 2025-10-08). Missing or late documents void the approval unless a justification is accepted. -/
def approvalLapses (docsOnTime justificationAccepted : Bool) : Bool :=
  !docsOnTime && !justificationAccepted

/-- The last day to start work (art. 3) precedes the end of applications (art. 8) by three months. -/
theorem start_window_before_application_end : Date.mk 2025 12 31 < Date.mk 2026 3 31 := by decide

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 214/2019 [corpo] art. 9 n.º 2 c) (vigor 2023-05-03). Changes (address, termination and its cause) notified in writing within 10 working days of the fact. -/
def changeNoticeDeadline : Period := .workingDays 10

/-- Source: Portaria 214/2019 [corpo] art. 9 n.º 3 a) (vigor 2023-05-03). Employment: keep the contract at least 12 months; n.º 4 a): self-employment, keep the activity 12 months from approval. -/
def maintenanceMonths : Nat := 12

/-- Source: Portaria 214/2019 [corpo] art. 9 n.º 5 (vigor 2023-05-03). If eligibility rests on art. 4 n.º 5 or 6 (interior), keep the interior location 12 months. -/
def interiorObligationMet (eligibilityViaInterior : Bool) (monthsKeptInInterior : Nat) : Bool :=
  !eligibilityViaInterior || decide (12 ≤ monthsKeptInInterior)

/-- Source: Portaria 214/2019 [corpo] art. 9 n.º 2 a) (vigor 2023-05-03). Obligations met: regular contributory situation, proof on time, notice of changes, maintenance (n.ºs 3-4) and n.º 5. -/
def obligationsMet (regular proofsOnTime noticeOnTime : Bool) (monthsMaintained : Nat)
    (viaInterior : Bool) (monthsInterior : Nat) : Bool :=
  regular && proofsOnTime && noticeOnTime && decide (maintenanceMonths ≤ monthsMaintained)
  && interiorObligationMet viaInterior monthsInterior

/-! ## Art. 10 — payment -/

inductive Track where
  | employee
  | selfEmployed
  deriving DecidableEq, Repr

/-- Source: Portaria 214/2019 [corpo] art. 10 n.º 1 a) (vigor 2023-05-03). First instalment: 70 % within 10 working days of the acceptance term. -/
def firstInstalment (total : Nat) : Nat := total * 70 / 100

/-- Source: Portaria 214/2019 [corpo] art. 10 n.º 1 c) (vigor 2023-05-03). Second instalment: 30 %, in the 13th month after contract start (employees) or, d), the 14th month after approval (self-employed); n.º 4: subject to maintenance of the conditions. -/
def secondInstalment (total : Nat) (conditionsMaintained : Bool) : Nat :=
  if conditionsMaintained then total * 30 / 100 else 0

/-- Source: Portaria 214/2019 [corpo] art. 10 n.º 1 c) (vigor 2023-05-03). Month (counted from the trigger) of the second instalment. -/
def secondInstalmentMonth : Track → Nat
  | .employee => 13
  | .selfEmployed => 14

/-- Source: Portaria 214/2019 [corpo] art. 10 n.º 6 (vigor 2023-05-03). Employers paying complementary expenses may be reimbursed, within the limits, if an approved application concerns an eligible contract with them. -/
def employerReimbursable (approvedApplicationWithEmployer withinLimits : Bool) : Bool :=
  approvedApplicationWithEmployer && withinLimits

/-- On both tracks the instalments add up to the total when the total is a multiple of 10 units. -/
theorem instalments_sum (k : Nat) :
    firstInstalment (10 * k) + secondInstalment (10 * k) true = 10 * k := by
  simp [firstInstalment, secondInstalment]; omega

/-- The second instalment falls after the 12-month maintenance period on both tracks. -/
theorem second_after_maintenance (t : Track) : maintenanceMonths < secondInstalmentMonth t := by
  cases t <;> decide

/-! ## Art. 11 — restitution -/

inductive Termination where
  | workerResignation     -- n.º 2 a)
  | mutualAgreement       -- b)
  | dismissalForCause     -- c)
  | closure               -- d)
  | other
  deriving DecidableEq, Repr

inductive Replacement where
  | none
  | contract (c : ContractType)
  | selfEmploymentStart
  deriving DecidableEq, Repr

/-- Source: Portaria 214/2019 [corpo] art. 11 n.º 5 (vigor 2023-05-03). A replacement contract must be of an art. 4 n.º 2 type and, if fixed-term, last at least the remaining maintenance period. -/
def replacementValid (remainingMonths : Nat) : Replacement → Bool
  | .none => false
  | .selfEmploymentStart => true
  | .contract .openEnded => true
  | .contract (.fixedTermCertain m) => contractTypeOk (.fixedTermCertain m) && decide (remainingMonths ≤ m)
  | .contract (.fixedTermUncertain m) => contractTypeOk (.fixedTermUncertain m) && decide (remainingMonths ≤ m)

inductive Restitution where
  | none
  | mainSupport          -- the art. 5 n.º 1 support
  | everything           -- support and complementary payments
  | suspended            -- n.º 6: pending judicial action
  deriving DecidableEq, Repr

structure Case where
  simulation : Bool                 -- n.º 8
  interiorBreach : Bool             -- n.º 9 (art. 9 n.º 5)
  termination : Termination
  beforeMaintenanceEnd : Bool
  replacement : Replacement
  replacementWithin30WorkingDays : Bool
  remainingMonths : Nat
  lawsuitAgainstEmployer : Bool     -- n.º 6
  familyVisaOrResidenceProblem : Bool  -- n.º 7, not attributable, after payment began
  deriving Repr

/-- Source: Portaria 214/2019 [corpo] art. 11 n.º 2 (vigor 2023-05-03). Restitution on early termination, with the replacement exemptions of n.ºs 3-5, suspension of n.º 6, exemption of n.º 7 and total restitution of n.ºs 8-9. `literal` reads n.º 4's "alínea d) do número anterior" literally (no exemption for closure). -/
def restitution (literal : Bool) (c : Case) : Restitution :=
  if c.simulation || c.interiorBreach then .everything
  else if c.familyVisaOrResidenceProblem then .none
  else if !c.beforeMaintenanceEnd then .none
  else
    let replaced := c.replacementWithin30WorkingDays && replacementValid c.remainingMonths c.replacement
    match c.termination with
    | .workerResignation | .mutualAgreement => if replaced then .none else .mainSupport
    | .closure => if !literal && replaced then .none else .mainSupport
    | .dismissalForCause => if c.lawsuitAgainstEmployer then .suspended else .mainSupport
    | .other => .none

/-- Case for the finding on 11 n.º 4: a closure before the end of maintenance, followed within 30
working days by a new self-employment start. The exemption applies; by the letter alone, with its
wrong reference, it would not. -/
def closureReplaced : Case :=
  { simulation := false, interiorBreach := false, termination := Termination.closure,
    beforeMaintenanceEnd := true, replacement := Replacement.selfEmploymentStart,
    replacementWithin30WorkingDays := true, remainingMonths := 5,
    lawsuitAgainstEmployer := false, familyVisaOrResidenceProblem := false }

theorem art11_4_leituras_diferem :
    restitution true closureReplaced = .mainSupport ∧ restitution false closureReplaced = .none := by decide

/-- A short fixed-term replacement contract does not avoid restitution. -/
theorem short_replacement_fails :
    replacementValid 8 (.contract (.fixedTermCertain 6)) = false ∧
    replacementValid 8 (.contract (.fixedTermCertain 12)) = true := by decide

/-! ## Art. 14 — execution -/

/-- Source: Portaria 214/2019 [corpo] art. 14 n.º 2 (vigor 2025-10-08). IEFP technical regulation within 10 working days of entry into force; n.º 3: evaluation by the Comissão Permanente de Concertação Social within two years. -/
def executionDeadlines : Period × Period := (.workingDays 10, .years 2)

end Law.Acts.Portaria_214_2019.P007
