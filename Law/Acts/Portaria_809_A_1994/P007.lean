import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 809-A/1994 — aid for agricultural infrastructure (irrigation, rural roads, electrification,
land consolidation), batch 007

## Articles formalized ([corpo])
5 (eligible irrigation projects: > 1000 ha / < 1000 ha), 8 (traditional / small irrigation: 90 % / 55 %,
+15 p.p. for surface water with proven agricultural aptitude), 17 (deliberation: 3 months from receipt for
section III works, otherwise by 28 February), 20 (contract: 1 month from approval for section III, otherwise
by 31 March), 23 (agricultural roads 4 m / rural roads 5 m; 100 % / 50 %), 26, 28, 29, 31 (chapter III annual
calendar: selection 31 July, projects 30 November, deliberation 28 February, contracts 31 March, central
administration conventions), 34 (electrification: 100 %, on-farm installations 55 % / 45 % by less-favoured
zone), 37, 39, 41, 42 (chapter IV calendar: 31 May, 31 October, 15 December, 31 January; distributors'
contracts), 46 (land consolidation: 100 %), 49 (deliberation within 90 days of receipt), 51 (contract within
30 days of deliberation; IHERA conventions).

## Modelling choices and readings
* Rates in milli-percent (`Law.Common`): 100 % = `100000`. Areas in m² (1 ha = 10 000 m²), widths in cm.
* Art. 8 n.º 3 "acrescido de 15 pontos percentuais": additive on the 55 % rate (70 %). It applies only to
  "pequenos regadios"; the aptitude ("comprovada aptidão agrícola") is a `Bool` input.
* Art. 23 n.º 1: the platform widths are read as the defining width of each category (exact 4 m / 5 m).
  A reading "at least" is not encoded; the text gives no tolerance.
* Calendar deadlines ("até 31 de Julho", ...) carry no year in the text. Each chapter's annual cycle is
  given a start year `y`; a deadline that would otherwise precede the previous step is placed in `y + 1`
  (chapter III: 28 February and 31 March; chapter IV: 31 January). `cap3_cycle_ordered` /
  `cap4_cycle_ordered` show that this reading makes each cycle strictly increasing for every `y`.
* Art. 17 / 20: "três meses" / "um mês" counted with CC art. 279 c) (`Law.Prazos.addMonths`, end on the
  corresponding day or last day of the month). Art. 49 / 51: "90 dias" / "30 dias" counted as calendar days
  (`Law.Date.addDays`); the portaria states no counting rule and no suspension.
* Exceptions where a convention / procedural contract replaces or accompanies the beneficiary contract
  (art. 31 n.º 2, 42 n.º 2, 51 n.º 2) are encoded as the instrument required. Art. 42 n.º 2 is "sem
  prejuízo" of n.º 1, so the distributor contract is added to, not substituted for, the IFADAP contract.
* Judgment calls (art. 46 a)/b) object descriptions, "zonas desfavorecidas", "comprovada aptidão") are inputs.

## Notes (not findings)
* Art. 20 opens "Salvo no caso referido no número seguinte" but the article has a single paragraph in the DB
  (vigor 1998-02-24): the exception points to nothing, so the contract rule is applied to every case
  (compare art. 31 n.º 2 / 51 n.º 2, which carry such an exception). Dangling reference, noted only.
* Art. 5 n.º 2 only refers to DL 269/82 for the form of the subsidy; no rate is given in this article.
* Art. 39 "candidaturas ... sececcionadas" (typo for seleccionadas, and inconsistent with art. 37
  "inscrições"); art. 34 "concebidas" for "concedidas". Drafting slips, no effect.

## Findings
* Art. 5 n.º 1: «áreas superiores a 1000 ha» (a) / «áreas inferiores a 1000 ha» (b): a project of
  exactly 1000 ha is eligible under neither paragraph (`exactly_1000ha_gap`). Both words exclude the
  exact value, and no other rule assigns it: n.º 2 only sets the form of the aid, and art. 8 is
  another support (traditional and small irrigation).

## Left out
Art. 5 n.º 2 (form of subsidy by reference to DL 269/82); the content of the contracts beyond the
investment-period clause of art. 20; articles of other batches (eligible expenses, application periods).
-/

namespace Law.Acts.Portaria_809_A_1994.P007

open Law

/-! ## Art. 5 — eligible irrigation projects -/

/-- Kind of irrigation project under art. 5 n.º 1. -/
inductive IrrigationKind
  | largeHydroAgricultural  -- a) grandes aproveitamentos hidroagrícolas
  | newCollective           -- b) novos regadios colectivos
  deriving DecidableEq, Repr

/-- 1000 ha in m². -/
def thousandHaM2 : Nat := 1000 * 10000

/-- Source: Portaria 809-A/1994 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Eligibility of an irrigation
project (area in m²): a) large schemes over 1000 ha, b) new collective irrigation under 1000 ha. -/
def eligible5 (k : IrrigationKind) (areaM2 : Nat) : Bool :=
  match k with
  | .largeHydroAgricultural => decide (areaM2 > thousandHaM2)
  | .newCollective => decide (areaM2 < thousandHaM2)

/-- Finding: a project of exactly 1000 ha fits neither paragraph of art. 5 n.º 1. -/
theorem exactly_1000ha_gap (k : IrrigationKind) : eligible5 k thousandHaM2 = false := by
  cases k <;> decide

/-- Every other area is covered by exactly one of the two paragraphs. -/
theorem other_areas_one_paragraph (a : Nat) (h : a ≠ thousandHaM2) :
    (eligible5 .largeHydroAgricultural a || eligible5 .newCollective a) = true ∧
    (eligible5 .largeHydroAgricultural a && eligible5 .newCollective a) = false := by
  simp only [eligible5, thousandHaM2] at *
  constructor
  · by_cases h1 : a > 1000 * 10000 <;> simp [h1] <;> omega
  · by_cases h1 : a > 1000 * 10000 <;> simp [h1] <;> omega

/-! ## Art. 8 — traditional and small irrigation -/

inductive SmallIrrigationKind
  | traditional  -- regadios tradicionais (recuperação)
  | small        -- pequenos regadios
  deriving DecidableEq, Repr

/-- Source: Portaria 809-A/1994 [corpo] art. 8 n.º 2-3 (vigor 1900-01-01). Subsidy rate (milli-percent):
90 % traditional, 55 % small irrigation, +15 p.p. for small irrigation using surface water on land with
proven agricultural aptitude. -/
def rate8 (k : SmallIrrigationKind) (surfaceWater provenAptitude : Bool) : Rate :=
  match k with
  | .traditional => 90000
  | .small => 55000 + (if surfaceWater && provenAptitude then 15000 else 0)

/-- Even with the bonus, small irrigation (max 70 %) stays strictly below traditional irrigation (90 %). -/
theorem rate8_small_below_traditional (sw apt : Bool) :
    rate8 .small sw apt ≤ 70000 ∧ rate8 .small sw apt < rate8 .traditional sw apt := by
  cases sw <;> cases apt <;> decide

/-- The rate never exceeds 90 %. -/
theorem rate8_le_90 (k : SmallIrrigationKind) (sw apt : Bool) : rate8 k sw apt ≤ 90000 := by
  cases k <;> cases sw <;> cases apt <;> decide

/-! ## Chapter II deadlines — art. 17 and 20 -/

/-- Source: Portaria 809-A/1994 [corpo] art. 17 (vigor 1998-02-24). Deadline for analysis and deliberation:
section III works, three months from receipt (CC 279 c)); other cases, 28 February of year `y`. -/
def deliberationDeadline17 (sectionIII : Bool) (receipt : Date) (y : Nat) : Date :=
  if sectionIII then Law.Prazos.addMonths receipt 3 else ⟨y, 2, 28⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 20 (vigor 1998-02-24). Deadline to sign the IFADAP contract
(which must state the investment period): section III, one month from the approval decision; other cases,
31 March of year `y`. -/
def contractDeadline20 (sectionIII : Bool) (approval : Date) (y : Nat) : Date :=
  if sectionIII then Law.Prazos.addMonths approval 1 else ⟨y, 3, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 20 (vigor 1998-02-24). A contract is compliant when it states
the investment period and is signed by the deadline. -/
def contractOk20 (sectionIII : Bool) (approval signed : Date) (y : Nat) (statesInvestmentPeriod : Bool) : Bool :=
  statesInvestmentPeriod && decide (signed ≤ contractDeadline20 sectionIII approval y)

/-- In the non-section-III cases the deliberation deadline precedes the contract deadline of the same year. -/
theorem cap2_other_cases_ordered (r a : Date) (y : Nat) :
    deliberationDeadline17 false r y < contractDeadline20 false a y := by
  show (Date.key _) < Date.key _
  simp [deliberationDeadline17, contractDeadline20, Date.key]

/-! ## Chapter III — rural roads (art. 23, 26, 28, 29, 31) -/

inductive RoadKind
  | agricultural  -- caminhos agrícolas
  | rural         -- caminhos rurais
  deriving DecidableEq, Repr

/-- Source: Portaria 809-A/1994 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Eligible road works: agricultural
roads with a 4 m platform, rural roads with a 5 m platform (width in cm). -/
def eligible23 (k : RoadKind) (platformCm : Nat) : Bool :=
  match k with
  | .agricultural => platformCm == 400
  | .rural => platformCm == 500

/-- Source: Portaria 809-A/1994 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Subsidy rate: 100 % agricultural
roads, 50 % rural roads. -/
def rate23 : RoadKind → Rate
  | .agricultural => 100000
  | .rural => 50000

/-- The wider road gets half the rate of the narrower one. -/
theorem rate23_rural_half : rate23 .rural * 2 = rate23 .agricultural := by decide

/-- Source: Portaria 809-A/1994 [corpo] art. 26 (vigor 1900-01-01). Selection of inscriptions by 31 July. -/
def cap3Selection (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 28 (vigor 1900-01-01). Selected beneficiaries deliver the
execution projects by 30 November. -/
def cap3Projects (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 29 (vigor 1900-01-01). Analysis and deliberation of the projects
by 28 February (of the following year in the cycle). -/
def cap3Deliberation (y : Nat) : Date := ⟨y + 1, 2, 28⟩

/-- Instrument governing the aid. -/
inductive Instrument
  | beneficiaryContract              -- contrato beneficiário–IFADAP
  | financingConvention              -- convenção de financiamento organismo–IFADAP
  | contractPlusProcedureContract    -- contrato + contrato distribuidor–IFADAP (art. 42 n.º 2)
  deriving DecidableEq, Repr

/-- Source: Portaria 809-A/1994 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Contracts beneficiary–IFADAP by
31 March (of the following year in the cycle). -/
def cap3Contracts (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 31 n.º 1-2 (vigor 1900-01-01). Projects executed by central
administration bodies use a financing convention body–IFADAP instead of the beneficiary contract. -/
def instrument31 (centralAdminExecution : Bool) : Instrument :=
  if centralAdminExecution then .financingConvention else .beneficiaryContract

/-- Under the year-rollover reading, the chapter III calendar is strictly increasing for every year. -/
theorem cap3_cycle_ordered (y : Nat) :
    cap3Selection y < cap3Projects y ∧ cap3Projects y < cap3Deliberation y ∧
    cap3Deliberation y < cap3Contracts y := by
  refine ⟨?_, ?_, ?_⟩ <;>
    (show Date.key _ < Date.key _; simp [cap3Selection, cap3Projects, cap3Deliberation, cap3Contracts, Date.key]) <;>
    omega

/-! ## Chapter IV — electrification (art. 34, 37, 39, 41, 42) -/

/-- Source: Portaria 809-A/1994 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Subsidy rate: 100 %, except
electrical installations inside the holding: 55 % in less-favoured zones, 45 % elsewhere. -/
def rate34 (insideHolding lessFavoured : Bool) : Rate :=
  if insideHolding then (if lessFavoured then 55000 else 45000) else 100000

/-- On-farm installations never get more than 55 %, and the zone matters only for them. -/
theorem rate34_props (lf : Bool) :
    rate34 true lf ≤ 55000 ∧ rate34 false lf = 100000 := by
  cases lf <;> decide

/-- Source: Portaria 809-A/1994 [corpo] art. 37 (vigor 1900-01-01). Selection of inscriptions by 31 May. -/
def cap4Selection (y : Nat) : Date := ⟨y, 5, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 39 (vigor 1900-01-01). Execution projects delivered by
31 October. -/
def cap4Projects (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 41 (vigor 1900-01-01). Analysis and deliberation by
15 December. -/
def cap4Deliberation (y : Nat) : Date := ⟨y, 12, 15⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Contracts IFADAP–beneficiary by
31 January (of the following year in the cycle). -/
def cap4Contracts (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: Portaria 809-A/1994 [corpo] art. 42 n.º 1-2 (vigor 1900-01-01). Projects of local electricity
distributors additionally need a distributor–IFADAP contract on payment procedures ("sem prejuízo" of n.º 1). -/
def instrument42 (distributorProject : Bool) : Instrument :=
  if distributorProject then .contractPlusProcedureContract else .beneficiaryContract

theorem cap4_cycle_ordered (y : Nat) :
    cap4Selection y < cap4Projects y ∧ cap4Projects y < cap4Deliberation y ∧
    cap4Deliberation y < cap4Contracts y := by
  refine ⟨?_, ?_, ?_⟩ <;>
    (show Date.key _ < Date.key _; simp [cap4Selection, cap4Projects, cap4Deliberation, cap4Contracts, Date.key]) <;>
    omega

/-! ## Chapter V — land consolidation (art. 46, 49, 51) -/

/-- Source: Portaria 809-A/1994 [corpo] art. 46 n.º 1-2 (vigor 1900-01-01). Subsidy rate: 100 % for
integrated land-consolidation projects (a) or agrarian structuring plans (b); otherwise not eligible (0). -/
def rate46 (landConsolidationProject structuringPlan : Bool) : Rate :=
  if landConsolidationProject || structuringPlan then 100000 else 0

/-- Source: Portaria 809-A/1994 [corpo] art. 49 (vigor 1998-03-28). Deliberation within at most 90 days of
receipt of the application (calendar days). -/
def deliberationDeadline49 (receipt : Date) : Date := receipt.addDays 90

/-- Source: Portaria 809-A/1994 [corpo] art. 51 n.º 1 (vigor 1998-03-28). Beneficiary–IFADAP contract within
30 days of the deliberation (calendar days). -/
def contractDeadline51 (deliberation : Date) : Date := deliberation.addDays 30

/-- Source: Portaria 809-A/1994 [corpo] art. 51 n.º 1-2 (vigor 1998-03-28). Central-administration projects
whose execution the beneficiaries entrust to IHERA use a convention IHERA–IFADAP instead. -/
def instrument51 (centralInitiative entrustedToIHERA : Bool) : Instrument :=
  if centralInitiative && entrustedToIHERA then .financingConvention else .beneficiaryContract

end Law.Acts.Portaria_809_A_1994.P007
