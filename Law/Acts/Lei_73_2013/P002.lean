import Law.Common

/-!
# Lei 73/2013 (Regime financeiro das autarquias locais), part 2: arts. 78, 79, 80-B, 82, 84, 85, 90-B

## Articles formalized
* **Art. 78** (vigor 2024-01-01): reporting duties to the DGAL, their deadlines, and the 20 % retention of the
  duodécimo for non-compliance (n.ºs 10 to 12).
* **Art. 79** (vigor 2019-01-01): publicity duties of municipalities (n.º 1) and of the local entities (n.º 2).
* **Art. 80-B** (vigor 2019-01-01): financing of the new competences (n.ºs 1 and 2).
* **Art. 82** (vigor 2014-01-01): transitional amount of the FSM (2 % of the mean of IRS, IRC and IVA) and its exclusions.
* **Art. 84** (vigor 1900-01-01): transitional protection of municipalities over the art. 52 limit only because of excepted debt.
* **Art. 85** (vigor 2019-01-01): freguesia financing, transitional rules.
* **Art. 90-B** (vigor 2019-01-01): ceilings for coimas in municipal and freguesia regulations, and the 15-day wait.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`). A percentage of an amount is kept exact as `scaled`
  (units of 10^-5 cent); no rounding is invented.
* Deadlines "nos 10 dias subsequentes" are `trigger + n` calendar days (`Date.addDays`); the statute does not say
  "dias úteis", and the general counting rules of other acts are not applied. A report is on time when sent on or
  before that date. Early sending is not penalized.
* Art. 78 n.º 10: "são retidos 20 % do duodécimo das transferências correntes e do FFD" is read as 20 % of the
  sum of the two duodécimos (the same as 20 % of each). The "sem prejuízo do valor ... estabelecido no decreto-lei de
  execução orçamental" is an amount from outside the text and is NOT computed: it is left to that decree.
* Art. 79 n.º 1, "quer em formato papel ... quer na página principal": two readings are defined, "both channels"
  and "at least one channel" (`compliant79_1_both`, `compliant79_1_either`); they differ exactly when only one channel is used
  (`art79_1_readings_differ`).
* Art. 79 n.º 2, "dos últimos dois anos": read as the two years before the current one.
* Art. 82: the exclusion of n.º 2 is deducted from the amount obtained in n.º 1. The mean of three revenues is kept as
  a sum (three times the mean) to avoid division.
* Art. 85 n.º 3 for aggregated freguesias: the sum of the amounts transferred in 2013 to the freguesias aggregated.
* Art. 90-B n.º 3, "salário mínimo nacional mais elevado": the figure is a parameter (it is not in the text). The
  cap by comparison with the State's coima exists only if the State has a coima for the same type of infraction.
* Art. 90-B n.º 4: a regulation may enter into force from the 15th day after publication (publication + 15 days).

## Findings
None. Art. 90-B n.º 3 vs n.º 2 is checked in `art90B_freguesia_below_municipal` but depends on the parameter and is not
claimed as a defect.

## Left out
Art. 78 n.º 13 (extension by portaria to local entrepreneurial bodies), art. 78 n.º 5 (content and dates "nos termos
definidos pela DGAL"), art. 80-B n.º 3 and 4 (distribution under other laws, DGAL/DGO support), the amount fixed by the
budget-execution decree (art. 78 n.º 10), and the substance of the lists of documents (only their presence is modelled).
-/

namespace Law.Acts.Lei_73_2013.P002

open Law

/-! ## Art. 78 — Deveres de informação -/

/-- Kinds of local entity named in art. 78. -/
inductive Entity
  | municipio
  | entidadeIntermunicipal
  | entidadeAssociativaMunicipal
  | entidadePublicaReclassificada
  | freguesia
  deriving DecidableEq, Repr

/-- "Autarquias locais" are the municipalities and the freguesias. -/
def Entity.isAutarquia : Entity → Bool
  | .municipio | .freguesia => true
  | _ => false

/-- The calendar end of quarter `q` (1 to 4; any other value is treated as 4) of year `y`. -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩
  | 2 => ⟨y, 6, 30⟩
  | 3 => ⟨y, 9, 30⟩
  | _ => ⟨y, 12, 31⟩

/-- A report is on time when it was sent, and on or before the deadline. -/
def onTime (deadline : Date) (sent : Option Date) : Bool :=
  match sent with
  | some d => decide (d ≤ deadline)
  | none => false

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 1 (vigor 2024-01-01). Who must send budgets, multi-year plan, monthly accounts and annual accounts to the DGAL (the entity type must be one of those named; the freguesias are not). -/
def obligated78_1 : Entity → Bool
  | .freguesia => false
  | _ => true

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 1 (vigor 2024-01-01). Deadline of 10 days after the approval of a budget or multi-year programme framework, or after the end of the period of a monthly account. -/
def deadline78_1 (trigger : Date) : Date := trigger.addDays 10

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 2 (vigor 2024-01-01). Debt-information deadlines: 10 days after the end of each quarter and, separately, 10 days after the appraisal of the accounts. -/
def deadlines78_2 (quarterEndDate : Date) (accountsAppraisal : Option Date) : List Date :=
  quarterEndDate.addDays 10 :: (accountsAppraisal.map (·.addDays 10)).toList

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 2 (vigor 2024-01-01). All the n.º 2 deadlines are met by `sent` (the reports for the quarter and, when the accounts have been appraised, for the appraisal). -/
def met78_2 (quarterEndDate : Date) (accountsAppraisal : Option Date) (sentQuarter : Option Date) (sentAppraisal : Option Date) : Bool :=
  onTime (quarterEndDate.addDays 10) sentQuarter &&
  (match accountsAppraisal with
   | some a => onTime (a.addDays 10) sentAppraisal
   | none => true)

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 3 a), b) (vigor 2024-01-01). Total-debt monitoring: municipalities report 10 days after each quarter end and after the appraisal of the accounts; intermunicipal entities only 10 days after each quarter end. -/
def deadlines78_3 (e : Entity) (quarterEndDate : Date) (accountsAppraisal : Option Date) : List Date :=
  match e with
  | .municipio => deadlines78_2 quarterEndDate accountsAppraisal
  | .entidadeIntermunicipal => [quarterEndDate.addDays 10]
  | _ => []

/-- The three elements of art. 78 n.º 4 c) that exempt an increase from the duty to give reasons. -/
structure PersonnelIncrease where
  /-- Spending on personnel is higher than in the same period of the previous year. -/
  increased : Bool
  /-- The increase results from salary updates. -/
  fromSalaryUpdate : Bool
  /-- The increase results from compliance with legal obligations. -/
  fromLegalObligation : Bool
  /-- The increase results from a transfer of competences from central administration. -/
  fromTransferOfCompetences : Bool

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 4 c) (vigor 2024-01-01). Reasons must be sent for an increase of personnel spending that does not result from salary updates, legal obligations or transfer of competences. -/
def mustJustify78_4c (p : PersonnelIncrease) : Bool :=
  p.increased && !(p.fromSalaryUpdate || p.fromLegalObligation || p.fromTransferOfCompetences)

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 4 (vigor 2024-01-01). Quarterly personnel report (items a) and b) always; item c) when the increase must be justified), by the autarquias locais: the report is complete. -/
def complete78_4 (e : Entity) (p : PersonnelIncrease) (hasA hasB hasC : Bool) : Bool :=
  !e.isAutarquia || (hasA && hasB && (!mustJustify78_4c p || hasC))

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 6 (vigor 2024-01-01). The estimate of budget execution is due from the municipalities by 31 August of each year. -/
def deadline78_6 (year : Nat) : Date := ⟨year, 8, 31⟩

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 7 a) (vigor 2024-01-01). Freguesias: accounts within 30 days after the session that appraised them. -/
def deadline78_7a_accounts (session : Date) : Date := session.addDays 30

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 7 a), b) (vigor 2024-01-01). Freguesias: quarterly account maps and cash-flow maps within 10 days after the quarter. -/
def deadline78_7_quarterly (quarterEndDate : Date) : Date := quarterEndDate.addDays 10

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 8 (vigor 2024-01-01). The information is sent as a file through both SIIAL and SISAL. -/
def channelOk78_8 (viaSIIAL viaSISAL : Bool) : Bool := viaSIIAL && viaSISAL

/-- A year-month, as `12 * year + (month - 1)`, to count months. -/
abbrev MonthIdx := Nat

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 10, 11 (vigor 2024-01-01). Month in which the retention is made: the month after the one in which the breach is determined. -/
def retentionMonth (determinedIn : MonthIdx) : MonthIdx := determinedIn + 1

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 11 (vigor 2024-01-01). The breach is determined by reference to the month before the month in which the transfers are processed. -/
def referenceMonth (processingMonth : MonthIdx) : MonthIdx := processingMonth - 1

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 10 (vigor 2024-01-01). Amount retained in the retention month, in units of 10^-5 cent: 20 % of the duodécimo of the current transfers plus 20 % of the duodécimo of the FFD (the decree-law amount of the "sem prejuízo" clause is not computed). -/
def retention78_10 (duodecimoCurrent duodecimoFFD : Cents) : Int :=
  scaled duodecimoCurrent 20000 + scaled duodecimoFFD 20000

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 10 (vigor 2024-01-01). Retention applies when an autarquia local or intermunicipal entity breaks a duty or a deadline of the article, including the n.º 9 requests and the information on the decentralization of competences. -/
def retentionApplies78_10 (e : Entity) (breaches : List Bool) : Bool :=
  (e.isAutarquia || e == .entidadeIntermunicipal) && breaches.any id

/-- Source: Lei 73/2013 [corpo] art. 78 n.º 12 (vigor 2024-01-01). The retained amounts are returned in the month after the one in which the entity starts to comply. -/
def restitutionMonth78_12 (compliesFrom : MonthIdx) : MonthIdx := compliesFrom + 1

/-- The retained amount is monotone in both duodécimos, and never negative for non-negative duodécimos. -/
theorem retention78_10_monotone (a a' b b' : Int) (ha : a ≤ a') (hb : b ≤ b') :
    retention78_10 a b ≤ retention78_10 a' b' := by
  unfold retention78_10 scaled
  omega

theorem retention78_10_nonneg (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    0 ≤ retention78_10 a b := by
  unfold retention78_10 scaled
  omega

/-- If the entity starts to comply in the very month of the retention, the restitution comes strictly after. -/
theorem restitution_after_retention (det c : Nat) (h : retentionMonth det ≤ c) :
    retentionMonth det < restitutionMonth78_12 c := by
  have h' : det + 1 ≤ c := h
  show det + 1 < c + 1
  omega

/-- A breach in the month `m` (determined with reference to `m`, processed in `m + 1`) is retained in `m + 1`: the
retention coincides with the month of processing, so n.º 10 and n.º 11 fit together when the determination is made in
month `m` and processing is in `m + 1`. -/
theorem retention_in_processing_month (m : Nat) :
    retentionMonth m = m + 1 ∧ referenceMonth (m + 1) = m := by
  unfold retentionMonth referenceMonth
  exact ⟨rfl, by simp⟩

/-- Late reporting is a breach: a report sent after the deadline, or never, is not on time. -/
theorem late_is_breach (dl d : Date) (h : dl < d) : onTime dl (some d) = false := by
  unfold onTime
  simp only [decide_eq_false_iff_not]
  intro hle
  exact absurd h (Nat.not_lt.mpr hle)

/-! ## Art. 79 — Publicidade -/

/-- Items of art. 79 n.º 1 that municipalities must publish. -/
inductive Item79_1
  | mapasResumo      -- a)
  | taxasIMIDerrama  -- b)
  | participacaoIRS  -- c)
  | tarifarios       -- d)
  | regulamentosTaxas -- e)
  | dividas          -- f)
  | isencoesFiscais  -- g)
  deriving DecidableEq, Repr

/-- All items of art. 79 n.º 1. -/
def allItems79_1 : List Item79_1 :=
  [.mapasResumo, .taxasIMIDerrama, .participacaoIRS, .tarifarios, .regulamentosTaxas, .dividas, .isencoesFiscais]

/-- Source: Lei 73/2013 [corpo] art. 79 n.º 1 (vigor 2019-01-01). Reading "both": every item is available both on paper in a visible place of the câmara and assembleia municipal buildings and on the main page of the municipal website. -/
def compliant79_1_both (paper web : Item79_1 → Bool) : Bool :=
  allItems79_1.all fun i => paper i && web i

/-- Source: Lei 73/2013 [corpo] art. 79 n.º 1 (vigor 2019-01-01). Reading "either": every item is available on paper or on the main page of the website. -/
def compliant79_1_either (paper web : Item79_1 → Bool) : Bool :=
  allItems79_1.all fun i => paper i || web i

/-- The two readings of "quer ... quer" differ exactly when some item is on one channel only: "both" implies "either",
and not conversely (paper has everything, web nothing). -/
theorem art79_1_readings_differ :
    (∀ paper web, compliant79_1_both paper web = true → compliant79_1_either paper web = true) ∧
    compliant79_1_either (fun _ => true) (fun _ => false) = true ∧
    compliant79_1_both (fun _ => true) (fun _ => false) = false := by
  refine ⟨?_, by decide, by decide⟩
  intro paper web h
  unfold compliant79_1_both at h
  unfold compliant79_1_either
  rw [List.all_eq_true] at h ⊢
  intro i hi
  have := h i hi
  simp only [Bool.and_eq_true] at this
  simp [this.1]

/-- Items of art. 79 n.º 2. -/
inductive Item79_2
  | propostaOrcamento       -- a)
  | planosRelatoriosAtiv    -- b), last two years
  | planosPlurianuaisContas -- c), last two years
  | execucaoPlanos          -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 79 n.º 2 b), c) (vigor 2019-01-01). The years for which activity reports and accounts must be shown: the two years before the current one. -/
def lastTwoYears (current : Nat) : List Nat := [current - 1, current - 2]

/-- Source: Lei 73/2013 [corpo] art. 79 n.º 2 (vigor 2019-01-01). The local authorities, intermunicipal and associative entities and entities of the local business sector publish on their website the budget proposal, the data on the execution of the plans, and the activity/accounts documents for each of the last two years. -/
def compliant79_2 (current : Nat) (published : Item79_2 → Nat → Bool) (proposalOrExecution : Item79_2 → Bool) : Bool :=
  proposalOrExecution .propostaOrcamento && proposalOrExecution .execucaoPlanos &&
  (lastTwoYears current).all fun y => published .planosRelatoriosAtiv y && published .planosPlurianuaisContas y

/-! ## Art. 80-B — Financiamento das novas competências -/

/-- Source: Lei 73/2013 [corpo] art. 80-B n.º 1 (vigor 2019-01-01). The net extra cost of the new competences that the financing must take into account: extra expenditure minus extra revenue (the statute says only that both are considered, not that the financing equals the difference). -/
def netExtraCost80B (extraExpense extraRevenue : Cents) : Cents := extraExpense - extraRevenue

/-- Source: Lei 73/2013 [corpo] art. 80-B n.º 2 (vigor 2019-01-01). Up to 2021 the resources for the new competences are foreseen in the Lei do Orçamento do Estado and are part of the FFD; from 2022 the rule does not apply. -/
def resourcesRule80B_2 (year : Nat) (inLOE inFFD : Bool) : Prop :=
  year ≤ 2021 → inLOE = true ∧ inFFD = true

/-- From 2022 the n.º 2 rule imposes nothing. -/
theorem resourcesRule80B_2_vacuous_after_2021 (year : Nat) (h : 2021 < year) (a b : Bool) :
    resourcesRule80B_2 year a b := by
  intro h'
  omega

/-! ## Art. 82 — Regime transitório de distribuição do FSM -/

/-- Source: Lei 73/2013 [corpo] art. 82 n.º 1, 2 (vigor 2014-01-01). Three times the amount of the FSM to distribute until the Lei do Orçamento do Estado fixes it, in units of 10^-5 cent: 2 % of the simple mean of the IRS, IRC and IVA revenue, minus (n.º 2) the amounts of competences with specific financing or contracted with central administration. -/
def fsmTransitional3 (irs irc iva excluded : Cents) : Int :=
  scaled (irs + irc + iva) 2000 - 3 * scaled excluded 100000

/-- The transitional FSM pool is monotone in each revenue and decreases with the exclusions. -/
theorem fsmTransitional3_monotone (irs irs' irc irc' iva iva' ex ex' : Int)
    (h1 : irs ≤ irs') (h2 : irc ≤ irc') (h3 : iva ≤ iva') (h4 : ex' ≤ ex) :
    fsmTransitional3 irs irc iva ex ≤ fsmTransitional3 irs' irc' iva' ex' := by
  unfold fsmTransitional3 scaled
  omega

/-! ## Art. 84 — Regime transitório para o endividamento excecionado -/

/-- Kinds of excepted debt in art. 84 n.º 2. -/
inductive ExceptedKind
  /-- a) loans and loan charges taken under provisions that excepted them from the debt limits. -/
  | emprestimoExcecionado
  /-- b) loans and charges for finishing PER programmes, with accession agreements made up to 1995. -/
  | per (accessionYear : Nat)
  /-- c) debts to low-voltage electricity distribution concessionaires, consolidated by 31 December 1988. -/
  | energia (consolidatedBy : Date)
  deriving DecidableEq, Repr

/-- A debt of a municipality that may be excepted. -/
structure Debt84 where
  kind : Option ExceptedKind
  amount : Cents
  /-- Date on which it was constituted. -/
  constituted : Date
  /-- The contract was altered, namely in amounts or terms. -/
  altered : Bool

/-- Source: Lei 73/2013 [corpo] art. 84 n.º 2, 3 (vigor 1900-01-01). A debt counts as excepted if it falls in a), b) or c) of n.º 2, was constituted before the law entered into force (`entry`) and its contract was not altered. -/
def relevant84 (entry : Date) (d : Debt84) : Bool :=
  (match d.kind with
   | some .emprestimoExcecionado => true
   | some (.per y) => decide (y ≤ 1995)
   | some (.energia c) => decide (c ≤ ⟨1988, 12, 31⟩)
   | none => false) &&
  decide (d.constituted < entry) && !d.altered

/-- Source: Lei 73/2013 [corpo] art. 84 n.º 1 (vigor 1900-01-01). The municipality is not subject to the sanctions of the law when it complied with the limits at entry into force and exceeds the art. 52 limit only because of relevant excepted debt (without it the total debt is within the limit). -/
def exempt84 (entry : Date) (compliedAtEntry : Bool) (totalDebt limit : Cents) (debts : List Debt84) : Bool :=
  let excepted := (debts.filter (relevant84 entry)).foldl (fun s d => s + d.amount) 0
  compliedAtEntry && decide (limit < totalDebt) && decide (totalDebt - excepted ≤ limit)

/-- The protection never applies to a municipality that is within the limit anyway (there is nothing to exempt), nor to one
that did not comply at entry into force. -/
theorem exempt84_requires (entry : Date) (c : Bool) (t l : Cents) (ds : List Debt84)
    (h : exempt84 entry c t l ds = true) : c = true ∧ l < t := by
  unfold exempt84 at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1, h.1.2⟩

/-- An altered contract is never excepted (n.º 3). -/
theorem altered_not_relevant (entry : Date) (d : Debt84) (h : d.altered = true) : relevant84 entry d = false := by
  unfold relevant84
  simp [h]

/-! ## Art. 85 — Financiamento das freguesias -/

/-- Source: Lei 73/2013 [corpo] art. 85 n.º 1 (vigor 2019-01-01). Percentage (milli-percent) of participation of the freguesias in State taxes in 2020 and 2021 is 2 %, "sem prejuízo do artigo 36.º"; outside those years the article states nothing. -/
def freguesiaShare85 (year : Nat) : Option Rate :=
  if year = 2020 ∨ year = 2021 then some 2000 else none

/-- Source: Lei 73/2013 [corpo] art. 85 n.º 2 (vigor 2019-01-01). The transfer regime of art. 38 applies from 2019. -/
def art38InForce85 (year : Nat) : Bool := decide (2019 ≤ year)

/-- Source: Lei 73/2013 [corpo] art. 85 n.º 3 (vigor 2019-01-01). In 2014 and 2015 the transfer to a freguesia equals what was transferred in 2013 or, if aggregated, the sum of the amounts transferred to the aggregated freguesias; outside those years the article gives no value. -/
def transfer85_3 (year : Nat) (transferred2013 : List Cents) : Option Cents :=
  if year = 2014 ∨ year = 2015 then some (transferred2013.foldl (· + ·) 0) else none

/-- Without aggregation (a single freguesia) the transfer equals the 2013 amount. -/
theorem transfer85_3_single (c : Cents) : transfer85_3 2014 [c] = some c := by
  simp [transfer85_3]

/-- The transitional transfer regime of n.º 3 ends before the art. 38 regime of n.º 2 begins, with no overlap and a gap year (2016 to 2018) in which neither rule of art. 85 applies. -/
theorem art85_gap : ∀ y, (transfer85_3 y [0]).isSome = true → art38InForce85 y = false := by
  intro y h
  unfold transfer85_3 at h
  unfold art38InForce85
  by_cases hy : y = 2014 ∨ y = 2015
  · rcases hy with hy | hy <;> subst hy <;> decide
  · simp [hy] at h

/-! ## Art. 90-B — Coimas -/

/-- Kind of offender. -/
inductive Offender
  | pessoaSingular
  | pessoaColetiva
  deriving DecidableEq, Repr

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 2 (vigor 2019-01-01). Highest coima a municipal regulation may provide: 10 times the RMMG for natural persons, 100 times for legal persons, and not above the State's coima for the same type when there is one. -/
def municipalCap (rmmg : Cents) (o : Offender) (state : Option Cents) : Cents :=
  let base := match o with
    | .pessoaSingular => 10 * rmmg
    | .pessoaColetiva => 100 * rmmg
  match state with
  | some s => min base s
  | none => base

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 3 (vigor 2019-01-01). Highest coima a freguesia regulation may provide: the highest national minimum wage, and not above the coima imposed by the State or by the municipality for the same type, when there are any. -/
def freguesiaCap (highestMinimumWage : Cents) (state municipal : Option Cents) : Cents :=
  let c1 := match state with | some s => min highestMinimumWage s | none => highestMinimumWage
  match municipal with
  | some m => min c1 m
  | none => c1

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 2 (vigor 2019-01-01). A coima in a municipal regulation is allowed when it does not exceed the cap. -/
def municipalCoimaAllowed (rmmg : Cents) (o : Offender) (state : Option Cents) (coima : Cents) : Prop :=
  coima ≤ municipalCap rmmg o state

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 3 (vigor 2019-01-01). A coima in a freguesia regulation is allowed when it does not exceed the cap. -/
def freguesiaCoimaAllowed (highestMinimumWage : Cents) (state municipal : Option Cents) (coima : Cents) : Prop :=
  coima ≤ freguesiaCap highestMinimumWage state municipal

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 4 (vigor 2019-01-01). Earliest date from which a regulation or postura may enter into force: 15 days after its publication. -/
def earliestEntry90B (published : Date) : Date := published.addDays 15

/-- Source: Lei 73/2013 [corpo] art. 90-B n.º 1 (vigor 2019-01-01). The breach of general and permanent regulations of the autarquias locais is a contraordenação punishable with a coima (the offence exists only if the regulation is one of that kind). -/
def isContraordenacao90B (genericPermanentRegulation violated : Bool) : Bool :=
  genericPermanentRegulation && violated

/-- A freguesia's ceiling for individuals is at most the municipal one when the highest minimum wage is at most 10 times the RMMG
(a premise from outside the text: "mais elevado" refers to a higher regional minimum wage, still near the RMMG). With State coimas absent. -/
theorem art90B_freguesia_below_municipal (rmmg hmw : Int) (h : hmw ≤ 10 * rmmg) :
    freguesiaCap hmw none none ≤ municipalCap rmmg .pessoaSingular none := by
  unfold freguesiaCap municipalCap
  simpa using h

/-- Legal persons can be fined up to ten times what natural persons can, in a municipal regulation, when the State has no coima for the type. -/
theorem municipal_legal_is_tenfold (rmmg : Int) :
    municipalCap rmmg .pessoaColetiva none = 10 * municipalCap rmmg .pessoaSingular none := by
  show 100 * rmmg = 10 * (10 * rmmg)
  omega

/-- A State coima for the same type can only lower the municipal ceiling. -/
theorem municipalCap_state_lowers (rmmg : Cents) (o : Offender) (s : Cents) :
    municipalCap rmmg o (some s) ≤ municipalCap rmmg o none := by
  unfold municipalCap
  cases o <;> simp [Int.min_le_left]

end Law.Acts.Lei_73_2013.P002
