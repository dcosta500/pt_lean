import Law.Common

/-!
# Varios — batch 1927

Portaria 109/2024 (Regulamento do Sistema de Incentivos à Descarbonização dos Transportes Públicos,
PRR investment C21-i12, managed by the Fundo Ambiental).

## Articles formalized
* Portaria 109/2024 [anexo] art. 2 (definitions: clean bus, start of works, firm in difficulty).
* Portaria 109/2024 [anexo] art. 3 (territory, 227 M€ allocation split into two categories, 12 M€ per
  beneficiary, per-bus ceilings 270 000 € / 470 000 €, 100 % maximum rate).
* Portaria 109/2024 [anexo] art. 6 (maturity, procurement only after application, start within 180 days).
* Portaria 109/2024 [anexo] art. 8 (cumulative eligibility criteria and excluded operations).
* Portaria 109/2024 [anexo] art. 9 (eligible expenditure: price difference to a Euro VI bus, 20 % cap on
  infrastructure + technical assistance, ineligible items).
* Portaria 109/2024 [anexo] art. 16 (start within 180 working days, 5/3-year maintenance period,
  renewable-hydrogen-only from 2035-12-31, proportional recovery).

Triaged: Acórdão do STJ 6/2024 [corpo] (statement of facts only, `open-textured`).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The statute never says how to round; the
  proportional recovery of art. 16 n.º 3 uses floor division and says so.
* Judgment facts ("adequado grau de maturidade", "comprovada a sua necessidade e relevância",
  declarations, licences) are `Bool` inputs. Whether an operation was approved under the excluded POSEUR
  notices / Portaria 2/2022 (art. 8 n.º 2) is a `Bool` input.
* Art. 9 n.º 1 a): the eligible cost of a clean bus is at most the difference between its acquisition cost
  and that of an equivalent Euro VI bus (clamped at 0). Art. 3 n.º 6 caps the public funding per bus; the
  two caps are applied together (funding per bus = min(difference, ceiling), at the 100 % rate of n.º 7).
* Art. 9 n.º 2 "limitadas, no máximo, a 20 % do total da despesa total elegível da operação": read as
  20 % of the operation's total eligible expenditure *including* the infrastructure / assistance items
  (reading A, `otherCapA`), which is 25 % of the bus expenditure; reading B (20 % of the bus expenditure
  only) is given for comparison (`otherCapB`, theorem `cap20_readings_differ`).
* Periods: art. 6 n.º 3 "180 dias" is modelled in calendar days elapsed; art. 16 n.º 1 a) "180 dias úteis"
  in working days (Monday–Friday, minus a caller-supplied list of holidays), counted from the day after the
  signature of the termo de aceitação.
* Art. 16 n.º 1 m): "N anos ... a contar da data do pagamento final" ends on the same calendar day N years
  later (29 February clamped to 28). A longer period in EU or State-aid rules is an optional input.
* Art. 2 g) (v): the two ratios are given in milli-units (7,5 = 7500; 1,0 = 1000) for each of the last two
  years; (i) compares accumulated losses net of reserves/own-funds items with half the subscribed capital.

## Theorems
* `dotacao_repartida_integralmente` (art. 3 n.ºs 2/3: the two categories exhaust the 227 M€ exactly).
* `beneficiary_cap_binds_electric`, `beneficiary_cap_binds_hydrogen` (art. 3 n.ºs 5/6).
* `funding_le_eligible`, `busFunding_le_ceiling` (art. 3 n.ºs 6/7 with art. 9 n.º 1 a)).
* `cap20_readings_differ`, `capA_ge_capB` (art. 9 n.º 2), `other_requires_buses`.
* `inicio_ignores_land_and_preparatory` (art. 2 e)).
* `pme_never_difficult_by_ratios` (art. 2 g) (v)).
* `workingDays_le_weekdays`, `start_deadline_conflict` (art. 6 n.º 3 vs art. 16 n.º 1 a)).
* `recovery_le_paid`, `recovery_monotone` (art. 16 n.º 3).

## Findings
* `start_deadline_conflict` (depends on the reading): art. 6 n.º 3 «iniciar a execução da operação
  no prazo máximo de 180 dias após a assinatura do termo de aceitação» vs art. 16 n.º 1 a) «Dar
  início à execução das operações obrigatoriamente até 180 dias úteis após a data da assinatura do
  contrato (termo de aceitação)». Same obligation, same trigger, and no rule says which period
  prevails.
  - If the "180 dias" of art. 6 are calendar days, that period expires about ten weeks earlier, so a
    beneficiary starting on calendar day 250 complies with art. 16 and breaches art. 6.
    `startOkArt6` encodes this reading.
  - If the CPA counting rule applies to this obligation (DL 4/2015 [anexo] art. 87 c): «O prazo
    fixado suspende-se nos sábados, domingos e feriados», d) only for periods over six months), the
    two periods coincide and the defect disappears. No definition encodes this reading.
  - The DB shows art. 16 as amended by Portaria 172/2024/1 (vigor 2024-06-27) while art. 6 is
    unamended; that Portaria is not in the DB.

## Notes (not findings)
* Art. 16 n.º 1 g) reads in the DB «Repoor limite a data de 30 de junho de 2026»: garbled text (DB
  artefact); the obligation it attaches to the 2026-06-30 date cannot be identified, so it is left out.
* Art. 2 a) refers to the M2/M3 categories of DL 58/2004 art. 2 n.º 1, art. 5 a) to Regulation (EU)
  2018/858 art. 4 n.º 1; both describe the same categories here (harmless double reference).
* Art. 2 g) (v) writes "EBTIDA" for EBITDA (typo).
* Art. 3 n.º 1 and art. 6 n.º 1 leave the detail to the avisos and the "peças preparatórias"; only the
  decidable part (mainland territory, existence of the documents) is encoded.

## Left out
Art. 9 n.º 3 (proof by paid invoices, a documentary rule), art. 16 n.º 1 b)–l) (general conduct
obligations with no decidable threshold), art. 2 b)–d), f), h) (definitional only; PME is a `Bool`
input).
-/

namespace Law.Acts.Varios.P1927

open Law

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 109/2024 [anexo] art. 2 a) (vigor 2024-06-27). "Autocarro limpo": new, zero-emission
(electric or hydrogen), homologated exclusively in M2 or M3, accessible to reduced mobility, for public
road passenger transport. -/
structure BusFacts where
  isNew : Bool
  zeroEmission : Bool
  m2OrM3Only : Bool
  pmrAccessible : Bool
  forPublicTransport : Bool
  deriving Repr

/-- Source: Portaria 109/2024 [anexo] art. 2 a) (vigor 2024-06-27). All five conditions are cumulative. -/
def isCleanBus (b : BusFacts) : Bool :=
  b.isNew && b.zeroEmission && b.m2OrM3Only && b.pmrAccessible && b.forPublicTransport

/-- Events that may mark the start of works (art. 2 e)). -/
inductive WorkEvent
  | construction | firmOrder | otherIrreversible | landPurchase | preparatory
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2024 [anexo] art. 2 e) (vigor 2024-06-27). Land purchase and preparatory work
(licences, feasibility studies) do not count as start of works. -/
def countsAsStart : WorkEvent → Bool
  | .landPurchase | .preparatory => false
  | _ => true

def minDate (a b : Date) : Date := if a ≤ b then a else b

def earliest : List Date → Option Date
  | [] => none
  | d :: ds => some ((earliest ds).elim d (minDate d))

/-- Source: Portaria 109/2024 [anexo] art. 2 e) (vigor 2024-06-27). Start of works = the earliest of the
start of construction, the first firm order or any other irreversible commitment; for an acquisition of an
establishment, the date of acquisition of the assets directly linked to it. -/
def inicioTrabalhos (acquisition : Option Date) (events : List (WorkEvent × Date)) : Option Date :=
  match acquisition with
  | some d => some d
  | none => earliest ((events.filter (fun e => countsAsStart e.1)).map (·.2))

theorem inicio_ignores_land_and_preparatory (acq : Option Date) (evs : List (WorkEvent × Date)) (d : Date)
    (k : WorkEvent) (hk : k = .landPurchase ∨ k = .preparatory) :
    inicioTrabalhos acq ((k, d) :: evs) = inicioTrabalhos acq evs := by
  rcases hk with rfl | rfl <;> cases acq <;> simp [inicioTrabalhos, countsAsStart, List.filter]

/-- Balance-sheet and status inputs for the "empresa em dificuldade" test (art. 2 g)). -/
structure FirmFacts where
  limitedLiability : Bool
  someUnlimitedPartners : Bool
  subscribedCapital : Cents
  /-- accumulated losses minus reserves and other own-funds items (positive = net loss) -/
  netAccumulatedLosses : Cents
  /-- for (ii): capital shown in the accounts and the part lost through accumulated losses -/
  bookCapital : Cents
  capitalLostToLosses : Cents
  insolvencyOrCriteria : Bool
  rescueAidOutstanding : Bool
  isPME : Bool
  /-- debt/equity ratio in milli-units, last year and the year before -/
  debtEquity1 : Int
  debtEquity2 : Int
  /-- EBITDA interest-coverage ratio in milli-units, last year and the year before -/
  interestCover1 : Int
  interestCover2 : Int

/-- Source: Portaria 109/2024 [anexo] art. 2 g) (vigor 2024-06-27). Firm in difficulty: at least one of
(i) limited liability and net accumulated losses exceed half the subscribed capital; (ii) unlimited-liability
partners and more than half the book capital lost; (iii) collective insolvency (or its criteria);
(iv) outstanding rescue / restructuring aid; (v) non-PME with, in both of the last two years,
debt/equity > 7,5 and EBITDA interest cover < 1,0. -/
def empresaEmDificuldade (f : FirmFacts) : Bool :=
  (f.limitedLiability && decide (2 * f.netAccumulatedLosses > f.subscribedCapital)) ||
  (f.someUnlimitedPartners && decide (2 * f.capitalLostToLosses > f.bookCapital)) ||
  f.insolvencyOrCriteria || f.rescueAidOutstanding ||
  (!f.isPME && decide (f.debtEquity1 > 7500) && decide (f.debtEquity2 > 7500) &&
    decide (f.interestCover1 < 1000) && decide (f.interestCover2 < 1000))

/-- Criterion (v) never applies to a PME: a PME is in difficulty only through (i)–(iv). -/
theorem pme_never_difficult_by_ratios (f : FirmFacts) (h : f.isPME = true) :
    empresaEmDificuldade f =
      ((f.limitedLiability && decide (2 * f.netAccumulatedLosses > f.subscribedCapital)) ||
       (f.someUnlimitedPartners && decide (2 * f.capitalLostToLosses > f.bookCapital)) ||
       f.insolvencyOrCriteria || f.rescueAidOutstanding) := by
  simp [empresaEmDificuldade, h]

/-! ## Art. 3 — territory, allocation, ceilings, rate -/

inductive Territory | lisboaMetro | portoMetro | otherMainland | outsideMainland
  deriving DecidableEq, Repr

inductive Category | cat1 | cat2
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 1 (vigor 2025-03-25). Only operations in mainland
Portugal (NUTS1 PT1) are eligible. -/
def territoryEligible : Territory → Bool
  | .outsideMainland => false
  | _ => true

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 3 (vigor 2025-03-25). Category 1: Lisbon and Porto
metropolitan areas; Category 2: the rest of the mainland (chosen at application, n.º 4). -/
def categoryOf : Territory → Option Category
  | .lisboaMetro | .portoMetro => some .cat1
  | .otherMainland => some .cat2
  | .outsideMainland => none

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 2 (vigor 2025-03-25). Total allocation 227 000 000 €. -/
def dotacaoTotal : Cents := 22700000000

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 3 a), b) (vigor 2025-03-25). 113 500 000 € per category. -/
def dotacaoCategoria : Category → Cents
  | .cat1 => 11350000000
  | .cat2 => 11350000000

theorem dotacao_repartida_integralmente :
    dotacaoCategoria .cat1 + dotacaoCategoria .cat2 = dotacaoTotal := by decide

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 5 (vigor 2025-03-25). Maximum 12 000 000 € per
beneficiary, whatever the category. -/
def capBeneficiario : Cents := 1200000000

inductive Propulsion | electric | hydrogen
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 6 (vigor 2025-03-25). Maximum public funding per clean
bus: 270 000 € electric, 470 000 € hydrogen. -/
def capPorAutocarro : Propulsion → Cents
  | .electric => 27000000
  | .hydrogen => 47000000

/-- Source: Portaria 109/2024 [anexo] art. 3 n.º 7 (vigor 2025-03-25). Maximum rate 100 % of eligible
expenditure (milli-percent). -/
def taxaMaxima : Rate := 100000

/-! ## Art. 9 — eligible expenditure -/

structure BusPurchase where
  propulsion : Propulsion
  cleanCost : Cents
  euroVICost : Cents

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 1 a) (vigor 1900-01-01). Eligible cost of a clean bus:
at most the difference between its acquisition cost and that of an equivalent Euro VI bus. -/
def busEligible (b : BusPurchase) : Cents := max 0 (b.cleanCost - b.euroVICost)

/-- Source: Portaria 109/2024 [anexo] art. 3 n.ºs 6, 7 (vigor 2025-03-25). Public funding for one bus:
100 % of its eligible cost, capped by the per-bus ceiling. -/
def busFunding (b : BusPurchase) : Cents := min (busEligible b) (capPorAutocarro b.propulsion)

theorem busFunding_le_ceiling (b : BusPurchase) : busFunding b ≤ capPorAutocarro b.propulsion :=
  Int.min_le_right _ _

theorem funding_le_eligible (b : BusPurchase) : busFunding b ≤ busEligible b := Int.min_le_left _ _

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Reading A: infrastructure and
technical assistance (n.º 1 b), c)) ≤ 20 % of the operation's total eligible expenditure including them,
i.e. 5·x ≤ buses + x, i.e. x ≤ buses / 4. -/
def otherCapA (busTotal : Cents) : Cents := busTotal / 4

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Reading B (comparison only):
20 % of the bus expenditure. -/
def otherCapB (busTotal : Cents) : Cents := busTotal / 5

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Items b) and c) are eligible only
if clean buses are acquired, and within the 20 % cap (reading A). -/
def otherEligible (busTotal claimed : Cents) : Cents :=
  if busTotal ≤ 0 then 0 else min (max 0 claimed) (otherCapA busTotal)

theorem other_requires_buses (c : Cents) : otherEligible 0 c = 0 := by simp [otherEligible]

/-- Reading A is exactly the 20 %-of-total test: `x ≤ buses/4 ↔ 5x ≤ buses + x` (for x, buses ≥ 0). -/
theorem capA_is_twenty_percent_of_total (busTotal x : Int) :
    x ≤ otherCapA busTotal ↔ 5 * x ≤ busTotal + x := by
  unfold otherCapA; omega

theorem capA_ge_capB (busTotal : Int) (h : 0 ≤ busTotal) : otherCapB busTotal ≤ otherCapA busTotal := by
  show busTotal / 5 ≤ busTotal / 4; omega

/-- The two readings differ: with 1 000 000 € of buses, 250 000 € vs 200 000 €. -/
theorem cap20_readings_differ : otherCapA 100000000 = 25000000 ∧ otherCapB 100000000 = 20000000 := by
  decide

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Ineligible expenditure: running /
maintenance costs, internal cost charges, VAT (recoverable or not), real estate incl. land, interest and
financial charges, ordinary advertising, indirect costs. -/
inductive Expense
  | bus | infrastructure | technicalAssistance
  | running | internalCost | vat | realEstate | interest | advertising | indirect
  deriving DecidableEq, Repr

/-- Source: Portaria 109/2024 [anexo] art. 9 n.ºs 1, 4 (vigor 1900-01-01). Which expense types may be
eligible. -/
def expenseEligible : Expense → Bool
  | .bus | .infrastructure | .technicalAssistance => true
  | _ => false

/-- Source: Portaria 109/2024 [anexo] art. 9 n.º 1 b) (vigor 1900-01-01). Charging points with output
≤ 22 kW must have smart-charging functionality; infrastructure must be shown necessary and relevant. -/
def infraEligible (necessaryAndRelevant : Bool) (isCharging : Bool) (outputKW : Nat) (smart : Bool) : Bool :=
  necessaryAndRelevant && (!isCharging || decide (outputKW > 22) || smart)

/-- Source: Portaria 109/2024 [anexo] art. 3 n.ºs 5, 7 (vigor 2025-03-25) and art. 9 n.ºs 1, 2
(vigor 1900-01-01). Public funding of an operation: per-bus funding plus capped other items, at most
100 %, and within the 12 M€ beneficiary ceiling (given what the beneficiary already received). -/
def operationFunding (buses : List BusPurchase) (otherClaimed alreadyReceived : Cents) : Cents :=
  let busTotal := (buses.map busEligible).foldl (· + ·) 0
  let f := (buses.map busFunding).foldl (· + ·) 0 + otherEligible busTotal otherClaimed
  max 0 (min f (capBeneficiario - alreadyReceived))

/-- 44 electric buses at the per-bus ceiling stay within 12 M€; a 45th would exceed it. -/
theorem beneficiary_cap_binds_electric :
    44 * capPorAutocarro .electric ≤ capBeneficiario ∧ 45 * capPorAutocarro .electric > capBeneficiario := by
  decide

/-- 25 hydrogen buses at the per-bus ceiling stay within 12 M€; a 26th would exceed it. -/
theorem beneficiary_cap_binds_hydrogen :
    25 * capPorAutocarro .hydrogen ≤ capBeneficiario ∧ 26 * capPorAutocarro .hydrogen > capBeneficiario := by
  decide

/-! ## Art. 6 and art. 16 n.º 1 a) — maturity and start of execution -/

/-- Source: Portaria 109/2024 [anexo] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Minimum maturity: preparatory
procurement documents exist at application; procurement for vehicles / charging points may begin only
after the application is submitted. -/
def maturityOk (hasPreparatoryDocs : Bool) (submission procurementStart : Date) : Bool :=
  hasPreparatoryDocs && decide (submission < procurementStart)

/-- Source: Portaria 109/2024 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Execution must start within 180
days of signing the termo de aceitação (calendar days elapsed). -/
def startOkArt6 (calendarDaysElapsed : Nat) : Bool := calendarDaysElapsed ≤ 180

/-- Monday–Friday test on a day number from `Date.toDays` (weekday 0 = Monday). -/
def isWeekday (n : Nat) : Bool := (n + 2) % 7 < 5

/-- Number of Monday–Friday days among the `k` days after day `s`. -/
def weekdaysAfter (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => weekdaysAfter s k + (if isWeekday (s + k + 1) then 1 else 0)

/-- Number of working days (Monday–Friday, not in `hol`) among the `k` days after day `s`. -/
def workingDaysAfter (hol : List Nat) (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => workingDaysAfter hol s k +
      (if isWeekday (s + k + 1) && !hol.contains (s + k + 1) then 1 else 0)

theorem workingDays_le_weekdays (hol : List Nat) (s k : Nat) :
    workingDaysAfter hol s k ≤ weekdaysAfter s k := by
  induction k with
  | zero => simp [workingDaysAfter, weekdaysAfter]
  | succ k ih =>
    simp only [workingDaysAfter, weekdaysAfter]
    cases isWeekday (s + k + 1) <;> cases hol.contains (s + k + 1) <;> simp <;> omega

/-- Source: Portaria 109/2024 [anexo] art. 16 n.º 1 a) (vigor 2024-06-27). Execution must start within
180 working days of signing the contract (termo de aceitação). `k` = calendar days from signature to
start; working days are counted from the day after signature. -/
def startOkArt16 (hol : List Nat) (signature : Date) (k : Nat) : Bool :=
  workingDaysAfter hol signature.toDays k ≤ 180

/-- Finding (depends on the reading): signing on Monday 2025-01-06 and starting 250 calendar days
later complies with art. 16 n.º 1 a) (whatever the holidays) and, if the 180 days of art. 6 n.º 3
are calendar days, breaches art. 6. If they are counted by the CPA rule, the two periods
coincide. -/
theorem start_deadline_conflict (hol : List Nat) :
    startOkArt16 hol ⟨2025, 1, 6⟩ 250 = true ∧ startOkArt6 250 = false := by
  have h : weekdaysAfter (Date.toDays ⟨2025, 1, 6⟩) 250 ≤ 180 := by decide +kernel
  have := workingDays_le_weekdays hol (Date.toDays ⟨2025, 1, 6⟩) 250
  simp only [startOkArt16, startOkArt6, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-! ## Art. 8 — eligibility of operations -/

/-- Source: Portaria 109/2024 [anexo] art. 8 n.º 1 a)–m) (vigor 2024-06-27). The cumulative criteria. -/
structure OperationCriteria where
  typologyArt5 : Bool         -- a)
  rrfObjectives : Bool        -- b)
  maturityArt6 : Bool         -- c)
  necessity : Bool            -- d) without funding: not done, or done on a smaller scale
  licences : Bool             -- e) (true when not applicable)
  technicalCase : Bool        -- f)
  selectionCriteria : Bool    -- g)
  communicationPlan : Bool    -- h)
  authorityDeclaration : Bool -- i)
  exclusiveUseDecl : Bool     -- j)
  ghgDataDecl : Bool          -- k)
  m2m3PmrCleanOnly : Bool     -- l)
  exclusiveInfraDecl : Bool   -- m)

/-- Source: Portaria 109/2024 [anexo] art. 8 n.ºs 1, 2 (vigor 2024-06-27). Eligible iff every criterion
holds and the operation was not approved under the POSEUR notices (n.º 2 a)) or under Portaria 2/2022 /
aviso 01/C15-i05/2021 (n.º 2 b)). -/
def operationEligible (c : OperationCriteria) (approvedPOSEUR approvedPortaria2_2022 : Bool) : Bool :=
  c.typologyArt5 && c.rrfObjectives && c.maturityArt6 && c.necessity && c.licences && c.technicalCase &&
  c.selectionCriteria && c.communicationPlan && c.authorityDeclaration && c.exclusiveUseDecl &&
  c.ghgDataDecl && c.m2m3PmrCleanOnly && c.exclusiveInfraDecl && !approvedPOSEUR && !approvedPortaria2_2022

/-! ## Art. 16 — maintenance, hydrogen, recovery -/

/-- Same calendar day `k` years later (29 February → 28 February in a common year). -/
def addYears (d : Date) (k : Nat) : Date :=
  ⟨d.y + k, d.m, if d.m = 2 ∧ d.d = 29 ∧ !Date.isLeap (d.y + k) then 28 else d.d⟩

/-- Source: Portaria 109/2024 [anexo] art. 16 n.º 1 m) (vigor 2024-06-27). Years the investment must be
kept and allocated: 5, or 3 for PME investments, unless EU / State-aid rules set a longer period. -/
def maintenanceYears (isPME : Bool) (longerEU : Option Nat) : Nat :=
  let base := if isPME then 3 else 5
  match longerEU with
  | some n => max base n
  | none => base

/-- Source: Portaria 109/2024 [anexo] art. 16 n.ºs 1 m), 2 (vigor 2024-06-27). End of the period, counted
from the final payment; during it, cessation/relocation, undue change of ownership or substantial change
need prior authorisation. -/
def maintenanceEnd (finalPayment : Date) (isPME : Bool) (longerEU : Option Nat) : Date :=
  addYears finalPayment (maintenanceYears isPME longerEU)

/-- Source: Portaria 109/2024 [anexo] art. 16 n.º 2 (vigor 2024-06-27). A change of n.º 2 a)–c) breaches
the obligation if it occurs within the period and was not authorised. -/
def breachesArt16_2 (finalPayment changeDate : Date) (isPME : Bool) (longerEU : Option Nat)
    (authorised : Bool) : Bool :=
  !authorised && decide (changeDate < maintenanceEnd finalPayment isPME longerEU)

/-- Source: Portaria 109/2024 [anexo] art. 16 n.º 1 n) (vigor 2024-06-27). A hydrogen station still active
on or after 2035-12-31 must supply only renewable hydrogen. -/
def hydrogenCompliant (today : Date) (active onlyRenewable : Bool) : Bool :=
  !(active && decide (⟨2035, 12, 31⟩ ≤ today)) || onlyRenewable

/-- Source: Portaria 109/2024 [anexo] art. 16 n.º 3 (vigor 2024-06-27). Amount recovered: proportional to
the part of the maintenance period in which the obligations were not met (days; floor rounding). -/
def recovery (paid : Cents) (periodDays nonCompliantDays : Nat) : Cents :=
  if periodDays = 0 then 0 else paid * (min nonCompliantDays periodDays : Nat) / (periodDays : Nat)

theorem recovery_le_paid (paid : Cents) (hp : 0 ≤ paid) (p n : Nat) : recovery paid p n ≤ paid := by
  unfold recovery
  split
  · exact hp
  · have hm : (min n p : Nat) ≤ p := Nat.min_le_right n p
    have hpos : (0 : Int) < (p : Int) := by omega
    apply Int.ediv_le_of_le_mul hpos
    have : paid * ((min n p : Nat) : Int) ≤ paid * (p : Int) :=
      Int.mul_le_mul_of_nonneg_left (by exact_mod_cast hm) hp
    simpa [Int.mul_comm] using this

theorem recovery_monotone (paid : Cents) (hp : 0 ≤ paid) (p n₁ n₂ : Nat) (h : n₁ ≤ n₂) :
    recovery paid p n₁ ≤ recovery paid p n₂ := by
  unfold recovery
  split
  · exact Int.le_refl _
  · rename_i hp0
    have hpos : (0 : Int) < (p : Int) := by omega
    apply Int.ediv_le_ediv hpos
    apply Int.mul_le_mul_of_nonneg_left _ hp
    have : min n₁ p ≤ min n₂ p := by omega
    exact_mod_cast this

end Law.Acts.Varios.P1927
