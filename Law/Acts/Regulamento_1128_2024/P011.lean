import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento n.º 1128/2024 (BragaHabit, arrendamento apoiado e RADA) — batch 011

## Articles formalized
Articles formalized (context `decreto`): 3, 5, 6, 10, 18, 19, 23, 24, 25, 26, 27, 28, 29, 32, 33, 35, 36, 39, 41, 42,
44, 45, 47, 51.

## Modelling choices and readings
* Money is in cents, rates in milli-percent (`Law.Common`). The IAS, the capitation factor of Annex I, the legal interest
  rate, the coefficients of art. 1077 CC and the maximum "renda condicionada" are parameters (not in the text).
* Periods: a period "de N anos / meses" counted from a date ends on the same day-of-month later (clamped), and that last
  day still counts (`addYears`, `addMonths`); "N dias" ends N days after the event (`Date.addDays`). "No período dos N
  anos anteriores à data da candidatura" is `[candidatura - N anos, candidatura)` (`inYearsBefore`).
  "Mais de um ano / seis meses" is strict, "pelo menos" / "nunca inferior" / "não inferior" non-strict.
* Art. 3: RML annualises incomes covering fewer than 12 months (`x * 12 / meses`), so a partial-year income is scaled to a
  year; divisions are integer (floor) divisions on cents. The RMC is not floored at zero (the text does not say so).
  The deduction for dependents is 10 % for the first, 15 % for the second and 20 % for each further one; the disability
  deduction is cumulative with the dependent one. The membership of the agregado (alínea h) is encoded as a predicate on
  the kind of relationship. The "Lista de ordenação" is a descending (non-strict) list of scores.
* Art. 5 n.º 2: "maiores de 18 anos" is read literally as age > 18. "Rendimento que permita o pagamento da renda" is a Bool input.
* Art. 6: facts of the individual impediments are inputs. N.º 1 a) is subject to the n.º 2 evaluation by BragaHabit
  (Bool input for its decision). In n.º 1 b) the text is read as: receiving public housing support, or being spouse /
  partner of the holder of a public dwelling already assigned; both excused by proof of cessation, and by art. 18 (urgent
  regime). N.º 1 f) is formalized literally as a disjunction ("beneficiado nos últimos cinco anos, OU contrato resolvido"),
  and the conjunctive reading is kept as `impedimentF_conj` (see Findings).
* Art. 10: validity ends on the second anniversary of the submission, included.
* Art. 25 n.º 4: the "prazo máximo de 10 dias previsto no n.º 1" is read as ten days after the due date (reading A); the
  alternative (n.º 2: late as soon as the due date has passed, reading B) is `lateByArt25n2`. See Findings.
* Art. 26: T is the thousandths-rounded (half up, rounding rule not stated) value of 0,067 × RMC/IAS; the rent is T × RMC.
* Art. 27/28: the rent bounds are a predicate (`rentLawful`) rather than a clamp: the statute does not say which bound
  wins when they conflict. The minimum rent "arredondado à unidade" is 1 % of the IAS rounded to whole euros (half up).
* Art. 29 n.º 4: reassessment at least every two years, in the month of the contract. N.º 7 the second month after the
  month of receipt. N.º 8: the 1,25 multiple applies to the monthly difference times the months elapsed.
  N.º 11: "superior ao dobro" is strict; the phasing schedule itself is not stated.
* Art. 32 "há mais de um ano", 6 n.º 1 g) "há mais de seis meses" and 35 n.º 1 c) "superior a seis
  meses" run from the day the situation began, date to date (DL 47344/1966 [anexo] art. 279 c)), to
  the death, the day of assessment, or the return or today. "Até dois anos" (35 n.º 3) includes the
  last day.
* The order of succession (n.º 3) is: spouse or partner;
  then relatives/in-laws by nearest degree; then the eldest of the remaining people living in economia comum; ties on
  age are not resolved by the text.
* Art. 35 n.º 1 c) / n.º 3: only the absence rule, the June delivery month and the two-pets limit are encoded; the other
  behavioural obligations (limpeza, lixo, antenas, ...) are open-textured conduct rules and are left out.
* Art. 42 n.º 2 a): "intervalo mínimo de duas semanas entre cada uma" is read as ≥ 14 days between consecutive attempts;
  the attempts and the notice must fall within the six-month period.
* Art. 51 n.º 4: the conditions a) b) c) are read as alternatives ("salvo quando se verifique ..."): any one lifts the
  temporary character.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `impedimentF_literal_blocks_current_tenant`: depends on the reading. Art. 6 n.º 1 bars from «tomar
  ou manter o arrendamento» whoever is in f): «Tendo beneficiado de qualquer apoio à habitação
  concedido pela BragaHabit nos últimos cinco anos, ou o seu contrato tenha sido resolvido com
  fundamento na violação de qualquer uma das obrigações do arrendatário». No provision leaves out
  the support in progress.
  - the support alone is enough, and the lease itself is one: a tenant with no breach is barred from
    keeping the home, and art. 41 n.º 1 b) makes it a ground for resolution;
  - the support is an earlier and different one, or the breach is required in both cases: a tenant
    with no breach is not barred. No defect.
* `art27_art28_conflict`, `no_lawful_rent_concrete`: depends on the reading. By art. 27 the effort
  rate «não pode ser superior a 23 % do rendimento mensal corrigido»; by art. 28 n.º 1 the rent «não
  pode ser de valor inferior a 1 % do indexante dos apoios sociais (IAS)». No provision says which
  prevails when 23 % of the income is below 1 % of the IAS.
  - the two limits always bind: for such a low income no rent is lawful;
  - the minimum rent is the special rule for very low incomes and prevails over the cap: the rent is
    the minimum one. No defect.
* `art25_dangling_ten_days`: art. 25 n.º 4 refers to a ten-day period that n.º 1 does not contain.

## Left out
Art. 3 n.º 1 a) to g), l), o), p) as pure definitions with no condition (Candidatura, Arrendatário, tipologia, IAS,
prestação bancária, património mobiliário) except where used; n.º 2 (source of the tax data). Art. 5 n.º 3, 4; art. 6 n.º 4;
art. 29 n.º 1 coefficients themselves, n.º 5 and 6 beyond a Bool; art. 33 n.º 1 to 5 beyond the listed conditions
(the Annex III typology test is not in the text); art. 35 conduct obligations other than c), b), i); art. 39 n.º 1, 2 content;
art. 41 n.º 2 appeal procedure details; art. 44 n.º 1, 2; art. 45 n.º 2 to 6 (data protection, no decidable condition);
art. 51 n.º 1 to 3; art. 10 n.º 3, 5; art. 25 n.º 3, 5; art. 28 n.º 2 beyond the parameter `maxCondicionada`.
-/

namespace Law.Acts.Regulamento_1128_2024.P011

open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Calendar helpers -/

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- `n` years earlier, same day clamped. -/
def yearsBefore (t : Date) (n : Nat) : Date :=
  ⟨t.y - n, t.m, min t.d (Date.daysInMonth (t.y - n) t.m)⟩

/-- `ev` lies in the period of the `n` years before `cand`: `[cand - n years, cand)`. -/
def inYearsBefore (ev cand : Date) (n : Nat) : Bool :=
  decide (yearsBefore cand n ≤ ev) && decide (ev < cand)

/-- Same, for an optional event date. -/
def inYearsBeforeOpt (ev : Option Date) (cand : Date) (n : Nat) : Bool :=
  match ev with
  | none => false
  | some d => inYearsBefore d cand n

/-- Number of business days in `(start, stop]`, given which days are business days. -/
def countBusinessDays (isBD : Date → Bool) (start stop : Date) : Nat :=
  (List.range (stop.toDays - start.toDays)).foldl (fun acc i => if isBD (start.addDays (i + 1)) then acc + 1 else acc) 0

/-- First business day of month `m` of year `y`, if any. -/
def firstBusinessDay (isBD : Date → Bool) (y m : Nat) : Option Date :=
  ((List.range (Date.daysInMonth y m)).find? (fun i => isBD ⟨y, m, i + 1⟩)).map (fun i => ⟨y, m, i + 1⟩)

/-- Deadline `n` days after the event. -/
def deadlineDays (event : Date) (n : Nat) : Date := event.addDays n

/-- A communication made on `done` meets a `n`-day deadline counted from `event`. -/
def inTimeDays (event done : Date) (n : Nat) : Bool := decide (done ≤ deadlineDays event n)

/-! ## Art. 3 — Definições -/

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 i) (vigor 1900-01-01). Dependent: a minor, or under 26 whose net monthly income does not exceed the IAS. -/
def isDependent (isMinor : Bool) (age : Nat) (monthlyNet ias : Cents) : Bool :=
  isMinor || (decide (age < 26) && !decide (monthlyNet > ias))

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 j) (vigor 1900-01-01). Disabled person: proven degree of incapacity of 60 % or more. -/
def isDisabled (degreePercent : Nat) : Bool := decide (60 ≤ degreePercent)

/-- Relationship of a person to the tenant, for the household definition. -/
inductive Kin where
  | spouseOrPartner
  /-- relative or in-law, in a straight or collateral line, of the given degree -/
  | relative (adult : Bool) (degree : Nat)
  | guardianOrCustodian
  | wardOrPlacedChild
  | authorizedByBragaHabit

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 h) (vigor 1900-01-01). Member of the agregado: living in economia comum in the rented dwelling and in one of the listed relationships (adult relatives up to 3rd degree, minor relatives of any degree). -/
def inHousehold (livesInCommonEconomy : Bool) : Kin → Bool
  | .spouseOrPartner => livesInCommonEconomy
  | .relative adult degree => livesInCommonEconomy && (if adult then decide (degree ≤ 3) else true)
  | .guardianOrCustodian => livesInCommonEconomy
  | .wardOrPlacedChild => livesInCommonEconomy
  | .authorizedByBragaHabit => livesInCommonEconomy

/-- Income data of one household member. -/
structure MemberIncome where
  globalIncome : Cents
  netTax : Cents
  /-- a declaration was legally filed -/
  filedDeclaration : Bool
  /-- total annual income computed under art. 3 DL 70/2010 -/
  totalAnnualIncome : Cents
  /-- months covered by the income (12 or more means a full year) -/
  months : Nat

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 m) (vigor 1900-01-01). Annual net income of a member: global income minus net tax (i), or total annual income if the net tax is zero or no declaration was due (ii); partial years are annualised. -/
def annualNetIncome (m : MemberIncome) : Cents :=
  let base := if m.filedDeclaration && m.netTax != 0 then m.globalIncome - m.netTax else m.totalAnnualIncome
  if m.months == 0 || 12 ≤ m.months then base else base * 12 / m.months

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 m) (vigor 1900-01-01). RML: one twelfth of the sum of the annual net incomes of all members. -/
def rml (members : List MemberIncome) : Cents :=
  (members.foldl (fun acc m => acc + annualNetIncome m) 0) / 12

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 n) 1) 2) 3) (vigor 1900-01-01). Dependent deduction as a percentage of the IAS: 10 for the first, 15 for the second, 20 for each further. -/
def dependentDeductionPct : Nat → Nat
  | 0 => 0
  | 1 => 10
  | n + 2 => 25 + 20 * n

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 n) 1) to 7) (vigor 1900-01-01). Total deduction from the RML in milli-percent of the IAS: dependents, 10 % per disabled person (cumulative), 10 % per member aged 65+, 20 % if single-parent, plus the Annex I capitation factor (milli-percent). -/
def deductionMilli (nDependents nDisabled nAged65 : Nat) (singleParent : Bool) (capitationFactor : Rate) : Int :=
  1000 * ((dependentDeductionPct nDependents + 10 * nDisabled + 10 * nAged65 + (if singleParent then 20 else 0) : Nat) : Int)
    + capitationFactor

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 n) (vigor 1900-01-01). RMC: RML minus the deductions, each a percentage of the IAS. -/
def rmc (rmlValue ias : Cents) (nDependents nDisabled nAged65 : Nat) (singleParent : Bool) (capitationFactor : Rate) : Cents :=
  rmlValue - ias * deductionMilli nDependents nDisabled nAged65 singleParent capitationFactor / 100000

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 f) g) (vigor 1900-01-01). Over-occupation: more occupants than the dwelling's capacity. -/
def overOccupied (occupants capacity : Nat) : Bool := decide (capacity < occupants)

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 f) g) (vigor 1900-01-01). Under-occupation: fewer occupants than the dwelling's capacity. -/
def underOccupied (occupants capacity : Nat) : Bool := decide (occupants < capacity)

/-- Source: Regulamento 1128/2024 [decreto] art. 3 n.º 1 q) (vigor 1900-01-01). A ranking list is in descending order of score (ties allowed). -/
def isRankingList : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a) && isRankingList (b :: rest)
  | _ => true

/-- A dependent disabled person gets both deductions: 10 + 10 = 20 % of the IAS (alínea n) 4). -/
theorem disabled_dependent_cumulates :
    deductionMilli 1 1 0 false 0 = 20000 := by decide

/-- Deductions per extra dependent are non-decreasing: 10, 15, then 20 each. -/
theorem dependent_deduction_increments (n : Nat) :
    dependentDeductionPct (n + 2) + 0 = 25 + 20 * n ∧ dependentDeductionPct 1 = 10 ∧ dependentDeductionPct 2 = 25 := by
  simp [dependentDeductionPct]

/-- More dependents never reduce the deduction. -/
theorem dependent_deduction_mono (n : Nat) : dependentDeductionPct n ≤ dependentDeductionPct (n + 1) := by
  match n with
  | 0 => decide
  | 1 => decide
  | n + 2 => simp [dependentDeductionPct]; omega

/-- A household with a deduction larger than its RML has a negative RMC: nothing in alínea n) floors it. -/
theorem rmc_can_be_negative : rmc 0 50000 1 0 0 false 0 < 0 := by decide

/-! ## Art. 5 — Condições de acesso -/

/-- Facts for access to the Regime de Arrendamento Apoiado. -/
structure AccessFacts where
  isNational : Bool
  hasValidResidencePermit : Bool
  age : Nat
  /-- months of continuous effective residence in the concelho of Braga before the candidatura -/
  continuousMonthsInBraga : Nat
  /-- some income, duly proven, that allows paying the rent (judgment) -/
  provenIncomeAllowsRent : Bool
  /-- is in one of the impediments of art. 6 -/
  inImpediment : Bool

/-- Source: Regulamento 1128/2024 [decreto] art. 5 n.º 1 2 (vigor 1900-01-01). Access: national or holder of a valid permit, over 18, at least three years (36 months) of continuous residence in Braga, proven income, and no impediment. -/
def canAccess (f : AccessFacts) : Bool :=
  (f.isNational || f.hasValidResidencePermit) && decide (18 < f.age) && decide (36 ≤ f.continuousMonthsInBraga)
    && f.provenIncomeAllowsRent && !f.inImpediment

/-! ## Art. 6 — Impedimentos -/

/-- Facts for the impediments of art. 6 n.º 1, relative to the date of the candidatura. -/
structure ImpedimentFacts where
  candidatura : Date
  -- a)
  holdsHousing : Bool
  inConcelhoOrNeighbouring : Bool
  suitableForHousehold : Bool
  permanentResidenceOfThirdsWithRights : Bool
  provesCessationOfHolding : Bool
  /-- n.º 2: unsuitability or partial holding invoked and proved -/
  invokedAndProvedUnfit : Bool
  /-- n.º 2: BragaHabit decides to allow access / keep the lease despite a) -/
  authorityAllows : Bool
  -- b)
  receivesPublicHousingSupport : Bool
  spouseOfPublicHousingHolder : Bool
  provesCessationOfSupport : Bool
  inExceptionalRegimeArt18 : Bool
  -- c)
  hadAlternativeCompensation : Bool
  -- d)
  falseDeclarationDate : Option Date
  -- e), f), g), h), i)
  hadBragaHabitSupport : Bool
  cededHousingDate : Option Date
  supportDate : Option Date
  contractResolvedForBreach : Bool
  hasOverdueDebt : Bool
  /-- a payment agreement is being punctually complied with since this day; `none`, no such one -/
  agreementCompliantSince : Option Date
  /-- the day on which the impediment is assessed -/
  today : Date
  illegalOccupationOrEvictionDate : Option Date
  refusedWithoutSeriousReasonDate : Option Date

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 a) 2 (vigor 1900-01-01). Holding a suitable dwelling in the concelho or a neighbouring one, not the permanent home of third parties with rights, unless cessation is proved; BragaHabit may decide otherwise when unfitness or partial holding is invoked and proved. -/
def impedimentA (f : ImpedimentFacts) : Bool :=
  (f.holdsHousing && f.inConcelhoOrNeighbouring && f.suitableForHousehold && !f.permanentResidenceOfThirdsWithRights
    && !f.provesCessationOfHolding) && !(f.invokedAndProvedUnfit && f.authorityAllows)

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Receiving public housing support, or spouse/partner of an assigned public dwelling's holder, unless cessation of the support is proved; without prejudice to art. 18. -/
def impedimentB (f : ImpedimentFacts) : Bool :=
  (f.receivesPublicHousingSupport || f.spouseOfPublicHousingHolder) && !f.provesCessationOfSupport && !f.inExceptionalRegimeArt18

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 c) (vigor 1900-01-01). Received compensation in lieu of housing in a rehousing programme. -/
def impedimentC (f : ImpedimentFacts) : Bool := f.hadAlternativeCompensation

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 d) (vigor 1900-01-01). False declarations or omission to BragaHabit in the two years before the candidatura. -/
def impedimentD (f : ImpedimentFacts) : Bool := inYearsBeforeOpt f.falseDeclarationDate f.candidatura 2

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 e) (vigor 1900-01-01). Having benefited from BragaHabit support and ceded the dwelling to third parties in the five years before the candidatura. -/
def impedimentE (f : ImpedimentFacts) : Bool := f.hadBragaHabitSupport && inYearsBeforeOpt f.cededHousingDate f.candidatura 5

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 f) (vigor 1900-01-01). Literal reading: benefited from support in the last five years, OR contract resolved for breach. -/
def impedimentF (f : ImpedimentFacts) : Bool :=
  inYearsBeforeOpt f.supportDate f.candidatura 5 || f.contractResolvedForBreach

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 f) (vigor 1900-01-01). Alternative reading: support in the last five years AND the contract resolved for breach. -/
def impedimentF_conj (f : ImpedimentFacts) : Bool :=
  inYearsBeforeOpt f.supportDate f.candidatura 5 && f.contractResolvedForBreach

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 g) (vigor 1900-01-01). Beneficiary with an overdue unpaid debt to BragaHabit, unless a payment agreement has been punctually complied with for more than six months. -/
def impedimentG (f : ImpedimentFacts) : Bool :=
  f.hadBragaHabitSupport && f.hasOverdueDebt
    && !(f.agreementCompliantSince.any fun d => decide (addMonths d 6 < f.today))

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 h) (vigor 1900-01-01). Unlawful occupation of, or eviction from, a BragaHabit dwelling in the five years before the candidatura. -/
def impedimentH (f : ImpedimentFacts) : Bool := inYearsBeforeOpt f.illegalOccupationOrEvictionDate f.candidatura 5

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 i) (vigor 1900-01-01). Refusal of housing without serious and reasoned justification in the two years before the candidatura. -/
def impedimentI (f : ImpedimentFacts) : Bool := inYearsBeforeOpt f.refusedWithoutSeriousReasonDate f.candidatura 2

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Impeded from taking or keeping a lease in the Regime de Arrendamento Apoiado: any of a) to i). -/
def impeded (f : ImpedimentFacts) : Bool :=
  impedimentA f || impedimentB f || impedimentC f || impedimentD f || impedimentE f || impedimentF f
    || impedimentG f || impedimentH f || impedimentI f

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The tenant must report an impediment within 30 days of its occurrence; this is the last day. -/
def impedimentReportDeadline (occurrence : Date) : Date := deadlineDays occurrence 30

/-- Source: Regulamento 1128/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The report was made in time. -/
def impedimentReportedInTime (occurrence reported : Date) : Bool := inTimeDays occurrence reported 30

/-- Finding that depends on the reading: if under art. 6 n.º 1 f) the support of the last five years
is enough, and the lease itself is one, a current tenant with no breach and no resolution is barred
from «tomar ou manter» the lease, and art. 41 n.º 1 b) makes it a ground for resolution. No defect
if the breach is required in both cases (`impedimentF_conj`), or if the support is an earlier
one. -/
theorem impedimentF_literal_blocks_current_tenant (f : ImpedimentFacts)
    (h : inYearsBeforeOpt f.supportDate f.candidatura 5 = true) (hres : f.contractResolvedForBreach = false) :
    impedimentF f = true ∧ impedimentF_conj f = false := by
  simp [impedimentF, impedimentF_conj, h, hres]

/-- Concrete case for the finding: support granted on 2022-03-01, candidatura on 2024-10-08, no breach. -/
theorem impedimentF_concrete :
    inYearsBeforeOpt (some ⟨2022, 3, 1⟩) ⟨2024, 10, 8⟩ 5 = true := by decide

/-! ## Art. 10 — Validade da candidatura -/

/-- Source: Regulamento 1128/2024 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A candidatura is valid for two years from submission (the second anniversary included). -/
def candidatureValidUntil (submitted : Date) : Date := addYears submitted 2

/-- Source: Regulamento 1128/2024 [decreto] art. 10 n.º 1 2 4 (vigor 1900-01-01). Valid on `today` if submitted on or before it, not past two years, and not annulled by a later candidatura; after two years it can be renewed with the updated documents of all members. -/
def candidatureValid (submitted today : Date) (annulledByNewer : Bool) : Bool :=
  decide (submitted ≤ today) && decide (today ≤ candidatureValidUntil submitted) && !annulledByNewer

/-- Source: Regulamento 1128/2024 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Renewal at the end of the two years requires the updated mandatory documents of all household members. -/
def renewalAccepted (submitted today : Date) (updatedDocsOfAllMembers : Bool) : Bool :=
  decide (candidatureValidUntil submitted ≤ today) && updatedDocsOfAllMembers

/-! ## Art. 18 — Regime excecional -/

/-- Entities that can attest urgent housing need (art. 18 n.º 3). -/
inductive Attester where
  | tribunal | ministerioPublico | protecaoCivil | camaraMunicipalBraga | institutoSegurancaSocial
  | other

/-- Source: Regulamento 1128/2024 [decreto] art. 18 n.º 1 3 (vigor 1900-01-01). Access under the exceptional regime: urgent and temporary housing need, necessarily attested by one of the listed public entities. -/
def exceptionalAccess (urgentNeed : Bool) (attester : Attester) : Bool :=
  urgentNeed && (match attester with | .other => false | _ => true)

/-- Source: Regulamento 1128/2024 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Support is provisional, at most one year, renewable for equal periods when the justification is attested: `renewals` renewals are allowed only if attested. -/
def exceptionalTermOk (months renewals : Nat) (renewalsAttested : Bool) : Bool :=
  decide (months ≤ 12 * (1 + renewals)) && (decide (renewals = 0) || renewalsAttested)

/-! ## Art. 19 — Recusa de habitação -/

/-- Source: Regulamento 1128/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Refusal: withdrawal before signing; no-show at the signing; or notice of non-acceptance, unless for compelling, reasoned and proved reasons about the dwelling's conditions or health. -/
def isRefusal (withdrewBeforeSigning noShow declaredNonAcceptance compellingProvedReason : Bool) : Bool :=
  withdrewBeforeSigning || noShow || (declaredNonAcceptance && !compellingProvedReason)

/-- Source: Regulamento 1128/2024 [decreto] art. 19 n.º 3 (vigor 1900-01-01). For two years after exclusion for refusal the candidate gets none of the bonuses of art. 12 n.º 2 (the second anniversary included). -/
def bonusesBlocked (exclusion today : Date) : Bool :=
  decide (exclusion ≤ today) && decide (today ≤ addYears exclusion 2)

/-! ## Art. 23 — Duração e renovação do contrato -/

/-- Source: Regulamento 1128/2024 [decreto] art. 23 n.º 1 2 (vigor 1900-01-01). The lease runs 10 years and renews automatically for equal periods: end of the k-th period (k = 1 is the initial term). -/
def termEnd (start : Date) (k : Nat) : Date := addYears start (10 * k)

/-! ## Art. 24 — Ocupação da habitação arrendada -/

/-- Source: Regulamento 1128/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Last day to occupy the dwelling: 30 days after delivery of the keys. -/
def occupationDeadline (keysDelivered : Date) : Date := deadlineDays keysDelivered 30

/-- Source: Regulamento 1128/2024 [decreto] art. 24 n.º 1 2 3 (vigor 1900-01-01). Unjustified non-occupation by the deadline, where lacking legal water, energy or (when applicable) gas meters equals non-occupation, is a refusal of the dwelling. -/
def nonOccupationIsRefusal (occupiedOn : Option Date) (keysDelivered : Date) (hasWaterMeter hasEnergyMeter hasGasMeter gasApplicable justified : Bool) : Bool :=
  let metersOk := hasWaterMeter && hasEnergyMeter && (hasGasMeter || !gasApplicable)
  let occupiedInTime := match occupiedOn with
    | none => false
    | some d => decide (d ≤ occupationDeadline keysDelivered)
  !(occupiedInTime && metersOk) && !justified

/-! ## Art. 25 — Vencimento e pagamento da renda -/

/-- Source: Regulamento 1128/2024 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Unless otherwise stipulated, each rent falls due on the first business day of the month it refers to. -/
def rentDueDate (isBD : Date → Bool) (stipulated : Option Date) (y m : Nat) : Option Date :=
  match stipulated with
  | some d => some d
  | none => firstBusinessDay isBD y m

/-- Source: Regulamento 1128/2024 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Reading A: default interest runs only once the "prazo máximo de 10 dias" after the due date has elapsed without payment. -/
def interestAccrues (due paid : Date) : Bool := decide (deadlineDays due 10 < paid)

/-- Source: Regulamento 1128/2024 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Reading B: payment is late as soon as it is made after the due date. -/
def lateByArt25n2 (due paid : Date) : Bool := decide (due < paid)

/-- Source: Regulamento 1128/2024 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Default interest at the legal rate (milli-percent a year, a parameter) for `days` days of delay on `rent`, floor division, zero when interest does not accrue. -/
def lateInterest (rent : Cents) (legalRate : Rate) (days : Nat) (accrues : Bool) : Cents :=
  if accrues then rent * legalRate * days / (365 * 100000) else 0

/-- Finding: art. 25 n.º 4 speaks of "o prazo máximo de 10 dias previsto no n.º 1", but n.º 1 contains no period at all (it only
fixes the due date); under reading A and reading B, payment five days after the due date is treated differently. -/
theorem art25_dangling_ten_days :
    interestAccrues ⟨2025, 3, 3⟩ ⟨2025, 3, 8⟩ = false ∧ lateByArt25n2 ⟨2025, 3, 3⟩ ⟨2025, 3, 8⟩ = true := by decide


/-! ## Art. 26 to 28 — Valor da renda -/

/-- Source: Regulamento 1128/2024 [decreto] art. 26 (vigor 1900-01-01). Effort rate T in thousandths: 0,067 × RMC/IAS rounded to the thousandth (half up); needs IAS > 0. -/
def effortRateMilli (rmcValue ias : Cents) : Int := (2 * 67 * rmcValue + ias) / (2 * ias)

/-- Source: Regulamento 1128/2024 [decreto] art. 27 (vigor 1900-01-01). The effort rate cannot exceed 23 % (230 thousandths). -/
def effortRateCapped (rmcValue ias : Cents) : Int := min (effortRateMilli rmcValue ias) 230

/-- Source: Regulamento 1128/2024 [decreto] art. 26 27 (vigor 1900-01-01). Rent from the formula: capped effort rate times the RMC (floor to the cent). -/
def formulaRent (rmcValue ias : Cents) : Cents := rmcValue * effortRateCapped rmcValue ias / 1000

/-- Source: Regulamento 1128/2024 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Minimum rent: 1 % of the IAS, rounded to whole euros (half up). -/
def minRent (ias : Cents) : Cents := ((ias / 100 + 50) / 100) * 100

/-- Source: Regulamento 1128/2024 [decreto] art. 27 28 n.º 1 2 (vigor 1900-01-01). A rent is lawful when it is at least the minimum rent, at most 23 % of the RMC, and at most the maximum "renda condicionada" (parameter). -/
def rentLawful (rent rmcValue ias maxCondicionada : Cents) : Bool :=
  decide (minRent ias ≤ rent) && decide (rent ≤ rmcValue * 23 / 100) && decide (rent ≤ maxCondicionada)

/-- Finding that depends on the reading: if both limits always bind and 23 % of the RMC is below the
minimum rent of art. 28 n.º 1, no rent satisfies arts. 27 and 28. No defect if the minimum rent
prevails. -/
theorem art27_art28_conflict (ias rmcValue maxCond : Int) (h : rmcValue * 23 / 100 < minRent ias) :
    ∀ rent : Int, rentLawful rent rmcValue ias maxCond = false := by
  intro rent
  have h2 : ¬ (rent ≤ rmcValue * 23 / 100 ∧ minRent ias ≤ rent) := by
    rintro ⟨h1, h3⟩
    exact Int.lt_irrefl _ (Int.lt_of_le_of_lt (Int.le_trans h3 h1) h)
  unfold rentLawful
  by_cases hm : minRent ias ≤ rent
  · have : ¬ rent ≤ rmcValue * 23 / 100 := fun hc => h2 ⟨hc, hm⟩
    simp [this]
  · simp [hm]

/-- Concrete case, on the same reading (test IAS of 500,00 €, RMC of 10,00 €): the cap is 2,30 €,
the minimum rent 5,00 €. -/
theorem no_lawful_rent_concrete :
    1000 * 23 / 100 < minRent 50000 := by decide

/-- Below 3 IAS the 23 % cap of art. 27 never binds: the formula rate stays at most 201 thousandths. -/
theorem cap_not_binding_below_3_ias (rmcValue ias : Int) (hi : 0 < ias) (h : rmcValue ≤ 3 * ias) :
    effortRateMilli rmcValue ias ≤ 201 := by
  unfold effortRateMilli
  rw [Int.ediv_le_iff_le_mul (by omega)]
  omega

/-- From 4 IAS upwards the cap binds: the formula rate is above 230 thousandths and the capped rate is 230. -/
theorem cap_binds_from_4_ias (rmcValue ias : Int) (hi : 0 < ias) (h : 4 * ias ≤ rmcValue) :
    effortRateCapped rmcValue ias = 230 := by
  have : 230 ≤ effortRateMilli rmcValue ias := by
    unfold effortRateMilli
    rw [Int.le_ediv_iff_mul_le (by omega)]
    omega
  unfold effortRateCapped
  omega

/-! ## Art. 29 — Atualização e revisão da renda -/

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 1 10 (vigor 1900-01-01). Annual update by the legal coefficient (parameter, milli-percent: 100000 = 1,0000); no increase while a bad or very bad state of conservation, not imputable to the tenant, persists. -/
def updatedRent (rent : Cents) (coefficient : Rate) (badStateNotTenantFault : Bool) : Cents :=
  let updated := rent * coefficient / 100000
  if badStateNotTenantFault then min rent updated else updated

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 2 3 (vigor 1900-01-01). Grounds for revision: change in the household's composition or income, or a supervening incapacity of 60 % or more or age of 65 or more of a member. -/
def revisionGround (compositionOrIncomeChanged : Bool) (newDegreePercent : Option Nat) (newAge : Option Nat) : Bool :=
  compositionOrIncomeChanged
    || (match newDegreePercent with | none => false | some d => decide (60 ≤ d))
    || (match newAge with | none => false | some a => decide (65 ≤ a))

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 2 a) (vigor 1900-01-01). The tenant's communication of a change is in time if made within 30 days of its occurrence. -/
def changeReportedInTime (occurrence reported : Date) : Bool := inTimeDays occurrence reported 30

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Reassessment is overdue when, counting months, the current month is after the contract month of the year two years after the last reassessment. -/
def reassessmentOverdue (contractDate lastReassessment today : Date) : Bool :=
  decide ((lastReassessment.y + 2) * 12 + contractDate.m < today.y * 12 + today.m)

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 5 6 (vigor 1900-01-01). The tenant supplies the documents, except that administrative documents may be dispensed with when the tenant consents to their consultation. -/
def revisionDocumentsSatisfied (delivered isAdministrativeDocument consentToConsult : Bool) : Bool :=
  delivered || (isAdministrativeDocument && consentToConsult)

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 7 (vigor 1900-01-01). An updated or revised rent is due from the second month after the month in which the tenant received BragaHabit's communication (first day of that month). -/
def revisedRentDueFrom (received : Date) : Date :=
  let total := received.y * 12 + (received.m - 1) + 2
  ⟨total / 12, total % 12 + 1, 1⟩

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 8 (vigor 1900-01-01). If the revision raises the rent and the tenant communicated late, BragaHabit may demand 1,25 times the monthly difference between the rent due and the rent paid, for each month since the change. -/
def lateCommunicationSurcharge (rentPaid rentDue : Cents) (monthsSinceChange : Nat) (increase communicatedLate : Bool) : Cents :=
  if increase && communicatedLate then (rentDue - rentPaid) * monthsSinceChange * 125 / 100 else 0

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 9 (vigor 1900-01-01). Amount BragaHabit can recover for a missed update or revision when the failure is imputable to it: nothing. -/
def recoverableForMissedUpdate (amountThatWouldBeDue : Cents) (imputableToBragaHabit : Bool) : Cents :=
  if imputableToBragaHabit then 0 else amountThatWouldBeDue

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 11 (vigor 1900-01-01). In debt-regularization, a revised rent above twice the previous one is phased in over the first three years from the date of the settlement agreement. -/
def needsPhasedApplication (previousRent revisedRent : Cents) : Bool := decide (2 * previousRent < revisedRent)

/-- Source: Regulamento 1128/2024 [decreto] art. 29 n.º 11 (vigor 1900-01-01). End of the phasing period: three years from the settlement agreement. -/
def phasingEnd (agreement : Date) : Date := addYears agreement 3

/-- A bad state of conservation never lets the updated rent exceed the current one. -/
theorem no_increase_when_bad_state (rent : Cents) (coef : Rate) :
    updatedRent rent coef true ≤ rent := by
  simp only [updatedRent, if_true]
  exact Int.min_le_left _ _

/-- Imputable failure to update recovers nothing, whatever the amount. -/
theorem nothing_recoverable_if_imputable (a : Cents) : recoverableForMissedUpdate a true = 0 := by
  simp [recoverableForMissedUpdate]

/-! ## Art. 32 — Transmissão da posição de arrendatário por morte -/

/-- Kind of survivor of art. 32 n.º 1. -/
inductive Survivor where
  | spouse | deFactoPartner | economiaComum

/-- A person who may take over the lease. -/
structure Heir where
  kind : Survivor
  /-- spouse living in the dwelling -/
  residesInLocado : Bool
  /-- union de facto / economia comum with the deceased since this day; `none`, never -/
  togetherSince : Option Date
  /-- the situation was communicated to BragaHabit under art. 35 n.º 1 a) -/
  communicated : Bool
  /-- residing in the dwelling since this day, at the date of death; `none`, not residing -/
  residingSince : Option Date
  authorizedByBragaHabit : Bool
  hasArt6Impediment : Bool
  /-- degree of relationship (relative or in-law) with the deceased, if any -/
  kinDegree : Option Nat
  age : Nat

/-- Since `since`, more than a year has passed on the day of the death.
Source: Regulamento 1128/2024 [decreto] art. 32 n.º 1 b), c), n.º 2 (vigor 1900-01-01). -/
def moreThanAYear (since : Option Date) (death : Date) : Bool :=
  since.any fun d => decide (addMonths d 12 < death)

/-- Source: Regulamento 1128/2024 [decreto] art. 32 n.º 1 2 4 (vigor 1900-01-01). Right to take over the lease: a spouse living in the dwelling; or a de facto partner / economia comum member of more than a year who was communicated, lived in the dwelling for more than a year and was authorized; in no case with an art. 6 impediment at the date of death. -/
def entitledToTransmission (death : Date) (h : Heir) : Bool :=
  !h.hasArt6Impediment &&
    (match h.kind with
     | .spouse => h.residesInLocado
     | _ => moreThanAYear h.togetherSince death && h.communicated &&
       moreThanAYear h.residingSince death && h.authorizedByBragaHabit)

/-- Together and resident since 10 January 2025: entitled on a death of 11 January 2026. -/
example : [10, 11].map (fun d => entitledToTransmission ⟨2026, 1, d⟩
    ⟨.deFactoPartner, false, some ⟨2025, 1, 10⟩, true, some ⟨2025, 1, 10⟩, true, false, none, 40⟩) =
      [false, true] := by decide

/-- Source: Regulamento 1128/2024 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Order of succession as a sort key (smaller wins): spouse or de facto partner first; then relatives or in-laws by nearest degree; then the others in economia comum; within the same class, the eldest. -/
def successionKey (h : Heir) : Nat :=
  let base : Nat := match h.kind, h.kinDegree with
    | .economiaComum, some d => 1000 + min d 999
    | .economiaComum, none => 2000
    | _, _ => 0
  base * 1000 + (999 - min h.age 999)

/-- Source: Regulamento 1128/2024 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Among the entitled, the one with the smallest key (first on ties). -/
def successor (death : Date) (hs : List Heir) : Option Heir :=
  (hs.filter (entitledToTransmission death)).foldl
    (fun best h => match best with
      | none => some h
      | some b => if successionKey h < successionKey b then some h else some b) none

/-- Source: Regulamento 1128/2024 [decreto] art. 32 n.º 5 (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back in the condition. Right to stay at least six
months from the death when the death occurs in the six months before the contract ends. -/
def rightToStayUntil (death contractEnd : Date) : Option Date :=
  if decide (mesesAntes contractEnd 6 ≤ death) && decide (death ≤ contractEnd)
  then some (addMonths death 6) else none

/-- Contract that ends on 31 August: a death on 28 February gives the right, one on the 27th does
not. -/
example :
    rightToStayUntil ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = some ⟨2026, 8, 28⟩ ∧
    rightToStayUntil ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = none := by decide

/-- A spouse or partner always precedes anyone living in economia comum without being their partner. -/
theorem spouse_precedes_others (s o : Heir) (hs : s.kind = .spouse) (ho : o.kind = .economiaComum) :
    successionKey s < successionKey o := by
  unfold successionKey
  rw [hs, ho]
  cases o.kinDegree <;> simp <;> omega

/-! ## Art. 33 — Transferência de habitação a título definitivo -/

/-- Grounds of a tenant's request to transfer (art. 33 n.º 2). -/
structure TransferGrounds where
  healthOrReducedMobility : Bool
  extremeFamilySituationProtectingVictim : Bool
  typologyUnsuitableForHousehold : Bool
  degradationNotImputableToTenant : Bool

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 2 4 (vigor 1900-01-01). A tenant's request is admissible with one of the four proven grounds, made in writing with supporting documents. -/
def tenantTransferRequestAdmissible (g : TransferGrounds) (inWriting withDocuments : Bool) : Bool :=
  (g.healthOrReducedMobility || g.extremeFamilySituationProtectingVictim || g.typologyUnsuitableForHousehold
    || g.degradationNotImputableToTenant) && inWriting && withDocuments

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 3 (vigor 1900-01-01). For the victim-protection ground any interested party may ask. -/
def mayRequestOnVictimGround (isTenant isOtherInterested : Bool) : Bool := isTenant || isOtherInterested

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 1 5 (vigor 1900-01-01). BragaHabit may promote a definitive transfer for supervening unsuitability of the typology, bad state of the dwelling, or housing stock management reasons. -/
def bragaHabitMayPromoteTransfer (typologyUnsuitableSupervening badState stockManagement : Bool) : Bool :=
  typologyUnsuitableSupervening || badState || stockManagement

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 6 (vigor 1900-01-01). A transfer decision requires the hearing of the interested party and a new dwelling in the same concelho, within stock availability. -/
def transferDecisionValid (heard sameConcelho availableInStock : Bool) : Bool := heard && sameConcelho && availableInStock

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 7 (vigor 1900-01-01). The vacating period fixed in the communication must be at least 60 days. -/
def vacatingPeriodValid (days : Nat) : Bool := decide (60 ≤ days)

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 7 (vigor 1900-01-01). The communication must give the new address, the duty to vacate and hand over, the period, and the consequence of non-compliance. -/
def transferNoticeComplete (hasNewAddress hasVacateDuty hasPeriod hasConsequence : Bool) : Bool :=
  hasNewAddress && hasVacateDuty && hasPeriod && hasConsequence

/-- Source: Regulamento 1128/2024 [decreto] art. 33 n.º 8 (vigor 1900-01-01). Non-compliance leads to administrative enforcement and loss of the new dwelling: (enforcement, loses new dwelling). -/
def transferNonCompliance (complied : Bool) : Bool × Bool := (!complied, !complied)

/-! ## Art. 35 — Obrigações do arrendatário -/

/-- Source: Regulamento 1128/2024 [decreto] art. 35 n.º 1 b) (vigor 1900-01-01). The annual documents are due in the month of June. -/
def annualDocumentsInJune (delivered : Date) : Bool := decide (delivered.m = 6)

/-- Source: Regulamento 1128/2024 [decreto] art. 35 n.º 1 c) 3 (vigor 1900-01-01). Absence is a breach when it runs over six months, unless it is up to two years and proven to be due to one of the four reasons of n.º 3, communicated and proved in writing. -/
def absenceBreach (absentSince today : Date) (reasonOfN3 communicatedAndProved : Bool) : Bool :=
  decide (addMonths absentSince 6 < today) &&
    !(decide (today ≤ addMonths absentSince 24) && reasonOfN3 && communicatedAndProved)

/-- Away since 10 January 2026: a breach from 11 July 2026 on. -/
example : [10, 11].map (fun d => absenceBreach ⟨2026, 1, 10⟩ ⟨2026, 7, d⟩ false false) =
    [false, true] := by decide

/-- Source: Regulamento 1128/2024 [decreto] art. 35 n.º 1 i) (vigor 1900-01-01). More than two pets (dogs or cats) is a breach unless BragaHabit authorized beforehand. -/
def petsBreach (pets : Nat) (authorizedBefore : Bool) : Bool := decide (2 < pets) && !authorizedBefore

/-- Source: Regulamento 1128/2024 [decreto] art. 35 n.º 2 3 (vigor 1900-01-01). Tenant obligations paid on time: rent, and condominium fee when contractually the tenant's. -/
def paymentsInOrder (rentPaid condoFeeOwed condoFeePaid : Bool) : Bool := rentPaid && (!condoFeeOwed || condoFeePaid)

/-- An absence of up to six months is never a breach. -/
theorem short_absence_no_breach (since today : Date) (h : ¬ addMonths since 6 < today)
    (a b : Bool) : absenceBreach since today a b = false := by
  simp [absenceBreach, h]

/-! ## Art. 36 — Sanções -/

/-- Source: Regulamento 1128/2024 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Barred for two years from the Regime de Arrendamento Apoiado and any other BragaHabit rental support: fraud, culpable false declarations or wilful omission (a), or ceding the dwelling to third parties (b). -/
def barredFromSupport (fraudOrFalseDeclarationDate cededDate : Option Date) (today : Date) : Bool :=
  let barred (o : Option Date) := match o with
    | none => false
    | some d => decide (d ≤ today) && decide (today ≤ addYears d 2)
  barred fraudOrFalseDeclarationDate || barred cededDate

/-- Which rule computes the rent. -/
inductive RentRegime where
  | apoiado   -- arts. 26 to 28
  | condicionada -- art. 3 Lei 80/2014
  deriving DecidableEq

/-- Source: Regulamento 1128/2024 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Failure to comply with the obligations of art. 29 n.º 5 and 6 moves the rent calculation from arts. 26 to 28 to the renda condicionada regime. -/
def rentRegime (breachedArt29n5or6 : Bool) : RentRegime := if breachedArt29n5or6 then .condicionada else .apoiado

/-! ## Art. 39 — Obras a cargo do arrendatário -/

/-- Source: Regulamento 1128/2024 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Payment of the works' cost is due within 30 days of the notification after completion. -/
def worksPaymentDeadline (notified : Date) : Date := deadlineDays notified 30

/-- Source: Regulamento 1128/2024 [decreto] art. 39 n.º 4 (vigor 1900-01-01). After the voluntary payment period without payment, BragaHabit issues the debt certificate and starts tax enforcement. -/
def mayStartTaxEnforcement (notified today : Date) (paid : Bool) : Bool := decide (worksPaymentDeadline notified < today) && !paid

/-- Source: Regulamento 1128/2024 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Works carried out by BragaHabit are charged at the budgeted cost plus the administrative cost, after the notified period elapsed without the tenant doing them. -/
def worksChargedToTenant (budgetedCost administrativeCost : Cents) (periodElapsedWithoutWorks : Bool) : Cents :=
  if periodElapsedWithoutWorks then budgetedCost + administrativeCost else 0

/-! ## Art. 41 — Resolução pela BragaHabit -/

/-- Facts for the grounds of art. 41 n.º 1. -/
structure ResolutionFacts where
  breachOfArt35_38_39 : Bool
  knownArt6Impediment : Bool
  falseDeclarationsOnIncomeOrRequirements : Bool
  disrespectfulOrAggressiveBehaviour : Bool
  /-- date from which a person outside the household stays without prior authorization -/
  outsiderStaySince : Option Date
  preventsConservationWorks : Bool
  refusesAccessForWorksOrInspection : Bool
  noWaterOrElectricityMeters : Bool
  illegalConnections : Bool
  worksWithoutAuthorization : Bool
  damageFromMisuse : Bool

/-- Source: Regulamento 1128/2024 [decreto] art. 41 n.º 1 (vigor 1900-01-01). BragaHabit may resolve the lease for any of the grounds a) to k); the stay of an unauthorized outsider counts only after more than one month. -/
def resolutionGround (f : ResolutionFacts) (today : Date) : Bool :=
  f.breachOfArt35_38_39 || f.knownArt6Impediment || f.falseDeclarationsOnIncomeOrRequirements
    || f.disrespectfulOrAggressiveBehaviour
    || (match f.outsiderStaySince with | none => false | some d => decide (addMonths d 1 < today))
    || f.preventsConservationWorks || f.refusesAccessForWorksOrInspection || f.noWaterOrElectricityMeters
    || f.illegalConnections || f.worksWithoutAuthorization || f.damageFromMisuse

/-- Source: Regulamento 1128/2024 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Resolution operates by a reasoned communication after hearing the interested party (the tenant always has the right of appeal). -/
def resolutionValid (hasGround heard communicatedWithReasons : Bool) : Bool := hasGround && heard && communicatedWithReasons

/-! ## Art. 42 — Cessação do contrato por renúncia -/

/-- Pairwise gaps of at least 14 days between consecutive dates. -/
def gapsAtLeast14 : List Date → Bool
  | a :: b :: rest => decide (a.toDays + 14 ≤ b.toDays) && gapsAtLeast14 (b :: rest)
  | _ => true

/-- Source: Regulamento 1128/2024 [decreto] art. 42 n.º 2 (vigor 1900-01-01). Non-use of the dwelling is established cumulatively by: a) at least three failed delivery attempts, at least two weeks apart, within the six months; b) a notice posted at the door for at least 30 days; c) utility records showing no contracts or consumption. -/
def nonUseEstablished (attempts : List Date) (noticePostedDays : Nat) (utilityRecordsShowAbsence : Bool) : Bool :=
  match attempts with
  | [] => false
  | first :: _ =>
    decide (3 ≤ attempts.length) && gapsAtLeast14 attempts
      && attempts.all (fun d => decide (first ≤ d) && decide (d ≤ addMonths first 6))
      && decide (30 ≤ noticePostedDays) && utilityRecordsShowAbsence

/-- Source: Regulamento 1128/2024 [decreto] art. 42 n.º 1 4 (vigor 1900-01-01). The lease ends at the end of six months from the first personal contact attempt. -/
def renunciationEnd (firstAttempt : Date) : Date := addMonths firstAttempt 6

/-- Source: Regulamento 1128/2024 [decreto] art. 42 n.º 3 c) (vigor 1900-01-01). The notice must give at least 30 days after the six months to vacate. -/
def voluntaryVacatingPeriodValid (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: Regulamento 1128/2024 [decreto] art. 42 n.º 4 (vigor 1900-01-01). Movable goods left behind are deemed abandoned if not claimed within 60 days after BragaHabit takes possession. -/
def goodsAbandoned (possession today : Date) (claimed : Bool) : Bool := !claimed && decide (deadlineDays possession 60 < today)

/-! ## Art. 44 — Despejo -/

/-- Source: Regulamento 1128/2024 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Goods left after termination and possession are abandoned to BragaHabit if unclaimed within 60 days, unless otherwise agreed. -/
def goodsAbandonedAfterEviction (possession today : Date) (claimed agreedOtherwise : Bool) : Bool :=
  !agreedOtherwise && goodsAbandoned possession today claimed

/-- Source: Regulamento 1128/2024 [decreto] art. 44 n.º 3 (vigor 1900-01-01). When eviction is for non-payment, the decision to enforce must be taken together with the eviction decision. -/
def enforcementDecisionConsistent (evictionForNonPayment decidedTogether : Bool) : Bool := !evictionForNonPayment || decidedTogether

/-- Source: Regulamento 1128/2024 [decreto] art. 44 n.º 5 (vigor 1900-01-01). BragaHabit may evict without a court action once the legal and regulatory periods and procedures have run, with police help if needed. -/
def mayEvictWithoutCourt (legalPeriodsElapsed regulationProceduresDone : Bool) : Bool := legalPeriodsElapsed && regulationProceduresDone

/-! ## Art. 45 — Dados pessoais -/

/-- Source: Regulamento 1128/2024 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The period for AT / IRN to provide the requested information cannot exceed 30 days. -/
def informationRequestPeriodValid (days : Nat) : Bool := decide (days ≤ 30)

/-! ## Art. 47 — Ocupações sem título -/

/-- Source: Regulamento 1128/2024 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Occupation without title: of a dwelling held by BragaHabit by someone with no contract or attribution/authorization document. -/
def occupationWithoutTitle (hasContract hasAttributionOrAuthorization : Bool) : Bool := !hasContract && !hasAttributionOrAuthorization

/-- Source: Regulamento 1128/2024 [decreto] art. 47 n.º 2 (vigor 1900-01-01). The period to vacate fixed in the communication must be at least three business days, and the communication must state the ground. -/
def vacateNoticeValid (isBD : Date → Bool) (communicated deadline : Date) (statesGround : Bool) : Bool :=
  decide (3 ≤ countBusinessDays isBD communicated deadline) && statesGround

/-- Source: Regulamento 1128/2024 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Failure to vacate voluntarily leads to eviction under art. 44. -/
def evictionFollows (vacatedVoluntarily : Bool) : Bool := !vacatedVoluntarily

/-! ## Art. 51 — Objeto (RADA) -/

/-- Source: Regulamento 1128/2024 [decreto] art. 51 n.º 4 (vigor 1900-01-01). The RADA is temporary unless all household members are retired, or a member has incapacity of 60 % or more and needs a family carer, or it is a single-parent family with dependent minor children. -/
def radaIsTemporary (allRetired : Bool) (memberDegreePercent : List Nat) (needsFamilyCarer singleParentWithMinors : Bool) : Bool :=
  !(allRetired || (memberDegreePercent.any (fun d => decide (60 ≤ d)) && needsFamilyCarer) || singleParentWithMinors)

end Law.Acts.Regulamento_1128_2024.P011
