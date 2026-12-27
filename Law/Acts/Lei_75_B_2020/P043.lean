import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 75-B/2020 (Orçamento do Estado para 2021), batch 043

Entry into force: art. 445, "entra em vigor a 1 de janeiro de 2021".

## Articles formalized
* 5: allocation of the proceeds of State real estate (n.º 1: service ≤ 85 %, FRCP 10 % or FSPC ≤ 95 %, DGTF 5 %),
  of public bodies' real estate (n.º 3: owner ≤ 95 %, DGTF 5 %), remainder to the State (n.º 5), short-duration use
  (n.º 6: at most two months, not renewable, tourist-cultural or sporting events), its allocation (n.º 7 / n.º 8) and
  the transfer deadline to DGTF (n.º 9: 10th working day of the following semester).
* 8 n.º 5-7: no reduction of national counterpart without prior authorization; FAMI counterpart 25 % (ACM or SEF);
  Conciliação e Igualdade de Género counterpart 15 %.
* 10: retention of transfers (eligible creditors, 5 % cap for the regions, municipalities only under Lei 73/2013,
  retention for late information, reduction plan for reinforcement requests).
* 20: exceptional extension of mobility to 31-12-2021 (agreement; favourable opinion for cedência de interesse público).
* 24: penosidade e insalubridade supplement (low/medium: 3,36 € to 4,09 € a day; high: 15 % of daily base pay).
* 28 n.º 2: the common objectives weigh at least 50 % in the QUAR.
* 36: one-year extension of notaries' licences lapsing in 2021, on request.
* 46: hiring in public higher-education institutions (5 % limit, 3 % opinion dispensation, n.º 2 additions,
  n.º 3 project hires, n.º 4 exceptional opinion, n.º 5 dispensation).
* 48 n.º 1-4, 6: SNS pay ceiling and its authorization; INEM 20 % increase of the LTFP art. 120 n.º 3 limit.
* 50: COVID-19 occupational disease of health workers (proof dispensed, 100 % pay for CIT workers).
* 54 n.º 1-4: retired doctors' pay (pension + 75 % of the remuneration, pro rata for lower hours, monthly average,
  effects from 2021-02-01).
* 65: public-company debt growth limited to 2 %, unless foreseen in viability studies; compared with Lei 7-A/2016
  art. 31 n.º 2 (3 %).
* 67 n.º 4-7: arrears aggravation test and its deadlines (10-day report, 60-day finance decision, 20-day reply).
* 74 n.º 1-2: eligibility for the extraordinary price update of cleaning/canteen contracts; 10-day portaria deadline.
* 75: extraordinary pension update of 10 € for pensioners with total pensions ≤ 1,5 IAS, regular update incorporated.
* 77 n.º 1: grounds for passage to reserve / pre-retirement / availability; compared with Lei 7-A/2016 art. 39.

## Modelling choices and readings
* Money in cents, rates in milli-percent; `Cents × Rate` kept exact (10⁻⁵ cent) unless the result is compared in
  cents, where we cross-multiply. Judgment facts, opinions, authorizations and despachos are `Bool` inputs.
* 5 n.º 1/3/7: allocations are given as shares (milli-percent). "Até X %" is a cap, a bare "X %" is a fixed share, and
  the shares together cannot exceed 100 % (implicit: one cannot allocate more than the proceeds); what is left is
  State revenue (n.º 5). The service/owner share exists only if destined to the listed expenses ("desde que se
  destine"). With a classified/cultural building the caps add up to 185 % (n.º 1) and 170 % (n.º 7), so the despacho
  must cut: `n1_cultural_full_fund_excludes_service` shows a 95 % FSPC share leaves nothing to the service. Not a
  finding: the "até" caps leave the split to the despacho, and in the ordinary case the maxima sum to exactly 100 %
  (`n1_ordinary_full`, `n7_ordinary_full`).
* 5 n.º 6: "por um prazo não superior a dois meses" is end ≤ start + 2 calendar months (day clamped to month end).
* 5 n.º 9: working days are those of the national calendar (`Law.Prazos.calendario`); regional and
  municipal holidays are not in it. The transfer is on time iff fewer than 10 working days of the
  following semester have elapsed before the day of the transfer.
* 10 n.º 2: the 5 % cap floors to the cent. Municipal cap under Lei 73/2013 is a parameter.
* 20 n.º 2: "situações de mobilidade cujo termo ocorra até à data de entrada em vigor" has no lower bound; read
  literally (`n2_no_lower_bound`: a mobility ended in 2019 qualifies). Same drafting as the 2016 Budget; noted only.
* 24 n.º 1: "não cumulável" is modelled as: no supplement on a day already paid by an identical benefit.
  `high_below_medium_iff`: the high-level value (15 % of daily base pay) is below the medium maximum 4,09 € exactly
  when daily base pay is below 27,27 €; the daily base pay is an input (its definition is outside this article), so
  this is a property, not a finding.
* 46: reading A (`extrasIn3 = true`): the 3 % dispensation threshold measures the whole increase, n.º 2 charges
  included ("o aumento daquelas despesas"); reading B: n.º 2 charges are excluded from both limits.
  `hiring_readings_differ` gives the exact case.
* 48 n.º 1: the cap binds the contracts made after entry into force («celebrado após a entrada em
  vigor»), read as after 1 January 2021. The other reading includes a contract made that day.
* 48 n.º 6: the LTFP art. 120 n.º 3 limit is a parameter; the 20 % increase floors (`inemLimit`).
  The other reading: the limit being a percentage of the base pay, 20 percentage points of the base
  pay more (`inemLimitPoints`).
* 54 n.º 2: pro rata pay floors to the cent. N.º 3: the hours of the weeks of the month are added up
  and set against the regime hours of as many weeks, with one division (`retiredDoctorPayUneven`).
* 54 n.º 4: "primeiro dia do mês seguinte ao da entrada em vigor" = 2021-02-01.
* 67: The report (n.º 4) is a duty: consecutive days, and an end on a Sunday
  or holiday passes to the next working day (Código Civil, art. 279 e)). The decision of the member
  of the Government (n.º 6) and the hearing of the board (n.º 7) are part of a procedure: working
  days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`). The other reading:
  consecutive days in both. Until the period to decide ends, the board is not dissolved.
  N.º 7 counts from "a comunicação referida no
  n.º 6", but n.º 6 mentions no communication; the only one is the n.º 4 report, so that is the trigger. This dangling
  reference is a drafting slip with no effect on the result; noted only.
  `reply_before_decision_deadline_2022`: a report on its last day leaves the 20-day reply ending
  before the 60-day decision deadline; verified only for certifications on the 1st of January to
  June 2022.
* 74 n.º 2: the 10 days of the portaria are consecutive, and an end on a Sunday or holiday passes
  to the next working day (`passaFim`); they end on Monday, 11 January 2021.
* 74 n.º 1: `date_condition_iff_proposal`: since the proposal precedes the contract, the date condition reduces to a
  proposal before 2021-01-01.
* 75: the 1,5 IAS test is on the total of pensions before the January 2021 update (input). The regular update is
  incorporated, so the extraordinary amount is `max(0, 10 € − regular)`. `cliff_at_threshold`: a pensioner one cent
  above 1,5 IAS ends with less than one at the threshold when the regular update is below 9,99 €. A threshold
  design property (n.º 5 leaves the rest to regulation), not a finding.
* 65 and 77 compared with Lei 7-A/2016 arts. 31 n.º 2 and 39 (read from the DB): the 2021 debt rule is stricter
  (`debt2021_stricter`), and the 2021 reserve grounds strictly contain the 2016 ones (`reserve2016_sub_2021`,
  `reserve2021_strictly_wider`): 2021 b) drops the restructuring purpose and the "reserva"-only scope of the 36/55
  path, and d) drops "regimes transitórios".

## Findings
None.

## Left out
Art. 46 n.º 7 (programmatic: the survey due «até 31 de julho» has no stated year and no consequence
attached to missing it); art. 74 n.º 2 and 3, the authorization of the update itself (its terms are
left to a portaria); art. 5 n.º 2, 4 (authorization, savings clauses), 10 (liability, no decidable
condition); 8 n.º 1-4, 8-22
(authorizations to change the budget, no decidable condition); 20 n.º 5; 24 n.º 3-4; 28 n.º 1, 3-4;
46 n.º 6; 48 n.º 5, 7; 54 n.º 5-10; 65 n.º 2; 67 n.º 1-3;
75 n.º 5; 77 n.º 2-3 (contingents by despacho).
Arts. 32, 39, 47 are triaged (one-off 2021 mandates).
-/

namespace Law.Acts.Lei_75_B_2020.P043

open Law
open Law.Prazos (addMonths calendario ccEnd dentroDeDiasUteis emFalta fimDiasUteis passaFim)

/-- Source: Lei 75-B/2020 [decreto] art. 445 (vigor 1900-01-01). Entry into force: 1 January 2021. -/
def entryIntoForce : Date := ⟨2021, 1, 1⟩

/-! ## Article 5 — allocation of real-estate proceeds -/

/-- Shares of an allocation under art. 5 n.º 1 (milli-percent of the proceeds). -/
structure Alloc1 where
  service : Rate
  fund : Rate      -- FRCP (ordinary) or FSPC (classified / cultural)
  dgtf : Rate
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Valid allocation of State real-estate proceeds:
service ≤ 85 % if destined to the listed expenses (else 0); FRCP exactly 10 %, or FSPC up to 95 % for classified or
cultural buildings; DGTF 5 %; total ≤ 100 %. -/
def validAlloc1 (destined cultural : Bool) (a : Alloc1) : Bool :=
  decide (0 ≤ a.service) && decide (a.service ≤ (if destined then 85000 else 0)) &&
  (if cultural then decide (0 ≤ a.fund) && decide (a.fund ≤ 95000) else decide (a.fund = 10000)) &&
  decide (a.dgtf = 5000) && decide (a.service + a.fund + a.dgtf ≤ 100000)

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Valid allocation for public bodies with legal
personality (not companies, foundations or public associations): owner ≤ 95 % if destined to the listed expenses,
DGTF 5 %. Returns `(owner, dgtf)` validity. -/
def validAlloc3 (destined : Bool) (owner dgtf : Rate) : Bool :=
  decide (0 ≤ owner) && decide (owner ≤ (if destined then 95000 else 0)) && decide (dgtf = 5000)

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The remainder, when there is one, is State
revenue. -/
def stateRemainder (allocated : Rate) : Rate := if allocated < 100000 then 100000 - allocated else 0

/-- Ordinary case: the maxima of n.º 1 add up to exactly 100 %, nothing is left to the State. -/
theorem n1_ordinary_full :
    validAlloc1 true false ⟨85000, 10000, 5000⟩ = true ∧ stateRemainder (85000 + 10000 + 5000) = 0 := by decide

/-- Cultural case: a 95 % FSPC share leaves nothing for the service. -/
theorem n1_cultural_full_fund_excludes_service (d : Bool) (a : Alloc1) (h : validAlloc1 d true a = true)
    (hf : a.fund = 95000) : a.service = 0 := by
  simp only [validAlloc1, Bool.and_eq_true, decide_eq_true_eq, if_true] at h
  simp only [Rate] at *
  cases d <;> simp at h <;> omega

/-- Allocation of the proceeds of a short-duration use, art. 5 n.º 7 (milli-percent). -/
structure Alloc7 where
  service : Rate
  programme : Rate
  fund : Rate      -- c): FRCP / FSPC, or the entity itself under n.º 8
  dgtf : Rate
  general : Rate
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Valid allocation of the proceeds of a
short-duration use: service ≤ 50 %, ministry programme ≤ 20 %, c) 10 % (FRCP) or up to 80 % (FSPC, classified or
cultural), DGTF 10 %, general State revenue 10 %; total ≤ 100 %. -/
def validAlloc7 (cultural : Bool) (a : Alloc7) : Bool :=
  decide (0 ≤ a.service) && decide (a.service ≤ 50000) && decide (0 ≤ a.programme) &&
  decide (a.programme ≤ 20000) &&
  (if cultural then decide (0 ≤ a.fund) && decide (a.fund ≤ 80000) else decide (a.fund = 10000)) &&
  decide (a.dgtf = 10000) && decide (a.general = 10000) &&
  decide (a.service + a.programme + a.fund + a.dgtf + a.general ≤ 100000)

/-- Recipient of the n.º 7 c) share. -/
inductive FundRecipient | frcp | fspc | entityItself
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 8 (vigor 1900-01-01). In higher-education institutions, R&D
institutions and cultural entities the n.º 7 c) share reverts to the entity; otherwise FSPC for classified/cultural
buildings, FRCP for the rest. -/
def fundRecipient7 (heiOrResearchOrCultural cultural : Bool) : FundRecipient :=
  if heiOrResearchOrCultural then .entityItself else if cultural then .fspc else .frcp

theorem n7_ordinary_full : validAlloc7 false ⟨50000, 20000, 10000, 10000, 10000⟩ = true := by decide

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Short-duration use of State / public bodies'
real estate by third parties: under a regulation of the service, for tourist-cultural or sporting events, for at most
two months, not renewable. -/
def shortUseAllowed (regulation touristCulturalOrSport renewal : Bool) (start finish : Date) : Bool :=
  regulation && touristCulturalOrSport && !renewal && decide (start ≤ finish) && decide (finish ≤ addMonths start 2)

example : shortUseAllowed true true false ⟨2021, 6, 1⟩ ⟨2021, 8, 1⟩ = true := by decide
example : shortUseAllowed true true false ⟨2021, 6, 1⟩ ⟨2021, 8, 2⟩ = false := by decide

/-- Last day of the semester that contains `d`. -/
def semesterEnd (d : Date) : Date := if d.m ≤ 6 then ⟨d.y, 6, 30⟩ else ⟨d.y, 12, 31⟩

/-- The n.º 7 b)-e) amounts are transferred to DGTF by the 10th working day of the semester that
follows the use, in the national calendar.

Source: Lei 75-B/2020 [decreto] art. 5 n.º 9 (vigor 1900-01-01). -/
def transferOnTime (useDate transfer : Date) : Bool :=
  dentroDeDiasUteis calendario.biz (semesterEnd useDate) 10 transfer

/-- Use in 2020: 1 January 2021 is a holiday, so the 10th working day is 15 January. -/
example : [15, 16].map (fun d => transferOnTime ⟨2020, 12, 1⟩ ⟨2021, 1, d⟩) = [true, false] := by
  decide +kernel

/-! ## Article 8 n.º 5-7 -/

/-- Source: Lei 75-B/2020 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A budget change reducing the national
counterpart of Portugal 2020 / 2030 projects needs prior authorization of the finance and planning members and, for
PDR 2020 or Mar 2020, also of agriculture or sea. -/
def counterpartChangeAllowed (reduces authFinPlan pdrOrMar authSector : Bool) : Bool :=
  !reduces || (authFinPlan && (!pdrOrMar || authSector))

/-- Kind of FAMI-cofinanced private project (art. 8 n.º 6). -/
inductive FamiProject | migrantsOrRefugees | asylumFlowsReturn
  deriving DecidableEq, Repr

/-- Budget receiving the FAMI counterpart. -/
inductive FamiBudget | acm | sef
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Destination of the FAMI counterpart: ACM for
projects improving migrants' conditions or receiving refugees; SEF for asylum, migration flows and return. -/
def famiDestination : FamiProject → FamiBudget
  | .migrantsOrRefugees => .acm
  | .asylumFlowsReturn => .sef

/-- Source: Lei 75-B/2020 [decreto] art. 8 n.º 6 (vigor 1900-01-01). FAMI national counterpart: 25 % of the eligible
expenses of private-entity projects (10⁻⁵ cent). -/
def famiCounterpart (eligible : Cents) : Int := scaled eligible 25000

/-- Source: Lei 75-B/2020 [decreto] art. 8 n.º 7 (vigor 1900-01-01). Counterpart for MFEEE 2014-2021 projects of the
Programa Conciliação e Igualdade de Género: 15 % of eligible expenses (10⁻⁵ cent). -/
def genderCounterpart (eligible : Cents) : Int := scaled eligible 15000

/-! ## Article 10 — retention of transfers -/

inductive Recipient | autonomousBody | region | municipality
  deriving DecidableEq, Repr

inductive Creditor | cga | adse | sns | socialSecurity | dgtf | taxes | feeiMisuse | other
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Due and payable claims that require retention:
CGA, ADSE, SNS, social security, DGTF, contributions and taxes, non-use or misuse of FEEI. -/
def retentionCreditor : Creditor → Bool
  | .other => false
  | _ => true

/-- Source: Lei 75-B/2020 [decreto] art. 10 n.º 1 a 3 (vigor 1900-01-01). Maximum retention: the eligible debts,
capped at 5 % of the annual transfer for the regions (floored to the cent) and, for municipalities, at what Lei
73/2013 allows (parameter `lei73Cap`). -/
def maxRetention (r : Recipient) (eligibleDebts annualTransfer lei73Cap : Cents) : Cents :=
  match r with
  | .autonomousBody => eligibleDebts
  | .region => min eligibleDebts (annualTransfer * 5 / 100)
  | .municipality => min eligibleDebts lei73Cap

theorem region_cap (d t c : Int) : maxRetention .region d t c * 100 ≤ t * 5 := by
  simp only [maxRetention]
  simp only [Cents]
  have h2 : min d (t * 5 / 100) ≤ t * 5 / 100 := Int.min_le_right _ _
  omega

/-- Source: Lei 75-B/2020 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Transfers may be retained (and fund advances
refused) while legally required information is not provided on time for a reason imputable to the organ, until cured. -/
def retentionForMissingInfo (late imputable cured : Bool) : Bool := late && imputable && !cured

/-- Source: Lei 75-B/2020 [decreto] art. 10 n.º 5 (vigor 1900-01-01). A reinforcement request caused by new spending
commitments or lower own revenue requires a plan for the sustainable reduction of the corresponding expense. -/
def reinforcementAdmissible (newCommitmentsOrRevenueDrop planPresented : Bool) : Bool :=
  !newCommitmentsOrRevenueDrop || planPresented

/-! ## Article 20 — duration of mobility -/

structure Mobility where
  start : Date
  /-- End of the maximum duration (n.º 1) or the term already reached (n.º 2). -/
  maxEnd : Date
  cedencia : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 20 n.º 1 a 4 (vigor 1900-01-01). Exceptional extension to 31-12-2021, by
agreement: mobility existing at entry into force whose maximum duration ends in 2021 (n.º 1), or whose term occurred
up to entry into force (n.º 2); for cedência de interesse público, a favourable opinion of the supervising member of
Government (in local authorities, of the president of the executive organ, n.º 4) is also needed (n.º 3). -/
def extendedEnd (m : Mobility) (agreement favourableOpinion : Bool) : Option Date :=
  let n1 := decide (m.start ≤ entryIntoForce) && decide (entryIntoForce ≤ m.maxEnd) && m.maxEnd.y == 2021
  let n2 := decide (m.maxEnd ≤ entryIntoForce)
  if (n1 || n2) && agreement && (!m.cedencia || favourableOpinion) then some ⟨2021, 12, 31⟩ else none

/-- Literal reading of n.º 2: no lower bound on the term (a mobility ended mid-2019 qualifies). -/
theorem n2_no_lower_bound :
    extendedEnd ⟨⟨2018, 7, 1⟩, ⟨2019, 6, 30⟩, false⟩ true false = some ⟨2021, 12, 31⟩ := by decide

/-- A mobility starting after entry into force is out of scope. -/
theorem later_mobility_excluded :
    extendedEnd ⟨⟨2021, 3, 1⟩, ⟨2021, 9, 30⟩, false⟩ true true = none := by decide

/-! ## Article 24 — penosidade e insalubridade -/

inductive Level | low | medium | high
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 24 n.º 1 (vigor 1900-01-01). For low or medium level, the daily value is set
between 3,36 € and 4,09 €. -/
def lowMediumValueValid (v : Cents) : Bool := decide (336 ≤ v) && decide (v ≤ 409)

/-- Source: Lei 75-B/2020 [decreto] art. 24 n.º 1 e 2 (vigor 1900-01-01). Supplement for one day (10⁻⁵ cent): only
for days of work effectively performed under the conditions; low/medium: the fixed daily value; high: 15 % of daily
base pay; nothing if the day is already covered by a benefit of identical nature or purpose. -/
def dailySupplement (lvl : Level) (lowMediumValue dailyBase : Cents) (worked identicalBenefit : Bool) : Int :=
  if !worked || identicalBenefit then 0
  else match lvl with
    | .high => scaled dailyBase 15000
    | _ => lowMediumValue * 100000

/-- The high-level supplement is below the medium-level maximum (4,09 €) exactly when daily base pay < 27,27 €. -/
theorem high_below_medium_iff (b : Int) :
    dailySupplement .high 409 b true false < dailySupplement .medium 409 b true false ↔ b < 2727 := by
  simp [dailySupplement, scaled]; omega

/-! ## Article 28 — QUAR -/

/-- Source: Lei 75-B/2020 [decreto] art. 28 n.º 2 (vigor 1900-01-01). The n.º 1 objectives must together weigh at
least 50 % of the QUAR (weights in milli-percent). -/
def quarCommonWeightOk (weights : List Rate) : Bool := decide (50000 ≤ weights.foldr (· + ·) 0)

/-! ## Article 36 — notaries -/

/-- Source: Lei 75-B/2020 [decreto] art. 36 (vigor 1900-01-01). Notaries and notary officers who request it may
extend by one year the maximum duration of their licence when it lapses in 2021. -/
def licenceExtension (requested : Bool) (lapse : Date) : Option Date :=
  if requested && lapse.y == 2021 then some ⟨lapse.y + 1, lapse.m, lapse.d⟩ else none

/-! ## Article 46 — hiring in public higher-education institutions -/

inductive HireOutcome | allowedNoOpinion | needsPriorOpinion | onlyExceptionalOpinion
  deriving DecidableEq, Repr

/-- Hiring in 2021. Outside the limit (`projectFunded`, n.º 3): only the fixed-term hiring of
teachers and researchers for programmes, projects and services, paid solely by FCT, own or EU-fund
revenue. DL 239/2007 needs no opinion (n.º 5). Otherwise the increase is limited to 5 % of the 2020
personnel expenses plus the n.º 2 charges; the prior opinion is dispensed up to 3 % (`extrasIn3`:
whether the n.º 2 charges count in that increase); above the limit, the n.º 4 opinion.

Source: Lei 75-B/2020 [decreto] art. 46 n.º 1 a 5 (vigor 1900-01-01). -/
def hireOutcome (extrasIn3 projectFunded dl239 : Bool) (exp2020 increase extras : Cents) : HireOutcome :=
  if projectFunded || dl239 then .allowedNoOpinion
  else if (increase - extras) * 100 > exp2020 * 5 then .onlyExceptionalOpinion
  else if (if extrasIn3 then increase else increase - extras) * 100 ≤ exp2020 * 3 then .allowedNoOpinion
  else .needsPriorOpinion

/-- The two readings of the 3 % threshold differ: 2,5 % ordinary increase plus 1 % of PREVPAP charges. -/
theorem hiring_readings_differ :
    hireOutcome true false false 100000000 3500000 1000000 = .needsPriorOpinion ∧
    hireOutcome false false false 100000000 3500000 1000000 = .allowedNoOpinion := by decide

/-! ## Article 48 — special labour regimes in health -/

/-- For an SNS contract made after entry into force, no pay component (base, supplements, night,
rest-day and holiday premia) may exceed the public-service level, unless the health member
authorizes. Pairs are `(contract, publicEquivalent)`; `signed` is the date of the contract.

Source: Lei 75-B/2020 [decreto] art. 48 n.º 1 a 4 (vigor 1900-01-01). -/
def snsContractAllowed (signed : Date) (components : List (Cents × Cents))
    (healthAuth : Bool) : Bool :=
  !decide (entryIntoForce < signed) || healthAuth || components.all (fun p => decide (p.1 ≤ p.2))

/-- 2 000 € against a public level of 1 500 €: lawful in a contract of 2019, not in one of 2021. -/
example : [⟨2019, 5, 1⟩, ⟨2021, 2, 1⟩].map
    (snsContractAllowed · [(200000, 150000)] false) = [true, false] := by
  decide

/-- Source: Lei 75-B/2020 [decreto] art. 48 n.º 6 (vigor 1900-01-01). For INEM workers, in exceptional, time-limited
situations recognised by Council of Ministers resolution, the LTFP art. 120 n.º 3 limit (parameter) may rise by 20 %. -/
def inemLimit (ltfpLimit : Nat) (recognisedByRCM : Bool) : Nat :=
  if recognisedByRCM then ltfpLimit * 120 / 100 else ltfpLimit

/-- The other reading of n.º 6: the LTFP limit is a percentage of the base pay, and it rises by 20
percentage points of it. `ltfpLimit` and `basePay` are amounts.

Source: Lei 75-B/2020 [decreto] art. 48 n.º 6 (vigor 1900-01-01). -/
def inemLimitPoints (ltfpLimit basePay : Nat) (recognisedByRCM : Bool) : Nat :=
  if recognisedByRCM then ltfpLimit + basePay * 20 / 100 else ltfpLimit

/-- Base pay 1000, limit 600: 720 in one reading, 800 in the other. -/
example : inemLimit 600 true = 720 ∧ inemLimitPoints 600 1000 true = 800 := by decide

/-! ## Article 50 — COVID-19 occupational disease -/

/-- Source: Lei 75-B/2020 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Whether the proof of Lei 98/2009 art. 94 n.º 2
applies to a COVID-19 occupational-disease claim: health-sector workers are exempted. -/
def covidProofRequired (healthSector : Bool) : Bool := !healthSector

/-- Source: Lei 75-B/2020 [decreto] art. 50 n.º 3 (vigor 1900-01-01). CIT workers in the health sector are equated to
public workers and receive 100 % of their pay for absences due to the occupational disease. -/
def covidAbsencePay (retribution : Cents) : Cents := retribution

/-! ## Article 54 — retired doctors -/

/-- Source: Lei 75-B/2020 [decreto] art. 54 n.º 1 e 2 (vigor 1900-01-01). Monthly pay of a retired doctor: pension
plus 75 % of the remuneration of the category held at retirement; if the contracted weekly hours `h` are below those
of the regime held `H`, the 75 % is paid pro rata (floored to the cent). -/
def retiredDoctorPay (pension remuneration h hRegime : Nat) : Nat :=
  pension + (if h < hRegime then remuneration * 75 * h / (100 * hRegime) else remuneration * 75 / 100)

/-- Pay when the weekly hours vary: the mean over the reference month, kept exact by setting the
hours of all its weeks against the regime hours of as many weeks.

Source: Lei 75-B/2020 [decreto] art. 54 n.º 2, n.º 3 (vigor 1900-01-01). -/
def retiredDoctorPayUneven (pension remuneration : Nat) (weeks : List Nat) (hRegime : Nat) : Nat :=
  retiredDoctorPay pension remuneration weeks.sum (hRegime * weeks.length)

/-- Weeks of 35, 36, 36 and 36 hours in a regime of 40 are 35,75 hours a week, not 35. -/
example : retiredDoctorPayUneven 0 300000 [35, 36, 36, 36] 40 = 201093 ∧
    retiredDoctorPay 0 300000 35 40 = 196875 := by
  decide

/-- Source: Lei 75-B/2020 [decreto] art. 54 n.º 4 (vigor 1900-01-01). Effects from the first day of the month after
entry into force. -/
def retiredDoctorEffects : Date := ⟨2021, 2, 1⟩

theorem retiredDoctorPay_le (p r h H : Nat) : retiredDoctorPay p r h H ≤ p + r * 75 / 100 := by
  unfold retiredDoctorPay
  split
  · rename_i hh
    have hH : 0 < H := by omega
    have : r * 75 * h / (100 * H) ≤ r * 75 * H / (100 * H) :=
      Nat.div_le_div_right (Nat.mul_le_mul_left _ (Nat.le_of_lt hh))
    rw [Nat.mul_div_mul_right _ _ hH] at this
    omega
  · omega

theorem retiredDoctorPay_mono (p r H : Nat) {h h' : Nat} (hh : h ≤ h') :
    retiredDoctorPay p r h H ≤ retiredDoctorPay p r h' H := by
  by_cases h2 : h' < H
  · have h1 : h < H := by omega
    simp only [retiredDoctorPay, if_pos h1, if_pos h2]
    exact Nat.add_le_add_left (Nat.div_le_div_right (Nat.mul_le_mul_left _ hh)) _
  · have := retiredDoctorPay_le p r h H
    simp only [retiredDoctorPay, if_neg h2] at *
    exact this

/-! ## Article 65 — debt of public companies -/

/-- Source: Lei 75-B/2020 [decreto] art. 65 n.º 1 e 3 (vigor 1900-01-01). Growth of the (corrected, investment-
excluded) remunerated debt limited to 2 %, unless the borrowing is foreseen in the viability studies for investments. -/
def debtGrowthOk2021 (prev new : Cents) (inViabilityStudy : Bool) : Bool :=
  inViabilityStudy || decide (new * 100 ≤ prev * 102)

/-- Source: Lei 7-A/2016 [corpo] art. 31 n.º 2 (vigor 1900-01-01). 2016 rule, for comparison: growth of the corrected
remunerated debt limited to 3 %. -/
def debtGrowthOk2016 (prev new : Cents) : Bool := decide (new * 100 ≤ prev * 103)

/-- Outside viability studies, the 2021 rule is strictly stricter than 2016. -/
theorem debt2021_stricter :
    (∀ p n : Int, 0 ≤ p → debtGrowthOk2021 p n false = true → debtGrowthOk2016 p n = true) ∧
    debtGrowthOk2021 10000 10300 false = false ∧ debtGrowthOk2016 10000 10300 = true := by
  refine ⟨fun p n hp h => ?_, by decide, by decide⟩
  simp only [debtGrowthOk2021, debtGrowthOk2016, Cents, Bool.false_or, decide_eq_true_eq] at *
  omega

/-! ## Article 67 — management incentives in public companies -/

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 5 (vigor 1900-01-01). Aggravation of arrears: debts outstanding for
more than 90 days at end 2021 plus additional appropriations over the initial budget exceed arrears at end 2020. -/
def arrearsAggravated (over90End2021 additionalAppropriations arrearsEnd2020 : Cents) : Bool :=
  decide (over90End2021 + additionalAppropriations > arrearsEnd2020)

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 4 (vigor 1900-01-01). Last day for the supervisory
organ to report, after the legal certification of the 2021 accounts. -/
def reportDeadline (certification : Date) : Date :=
  Date.ofDays (ccEnd calendario certification.toDays 10)

/-- The 10th day is Sunday, 24 April 2022, and Monday the 25th is a holiday. -/
example : reportDeadline ⟨2022, 4, 14⟩ = ⟨2022, 4, 26⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 6 (vigor 1900-01-01). Last day for the finance
member to decide to keep the board. -/
def decisionDeadline67 (certification : Date) : Date := fimDiasUteis certification 60

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 6 (vigor 1900-01-01). On the day `hoje` the board is
dissolved: the period is over and the finance member did not decide otherwise within it. -/
def boardDissolved (aggravated : Bool) (certification hoje : Date)
    (contraryDecision : Option Date) : Bool :=
  aggravated && emFalta (decisionDeadline67 certification) hoje contraryDecision

/-- Accounts certified on 1 March 2022: the board is dissolved from 27 May, and not on 1 May. -/
example : [⟨2022, 5, 1⟩, ⟨2022, 5, 26⟩, ⟨2022, 5, 27⟩].map
    (boardDissolved true ⟨2022, 3, 1⟩ · none) = [false, false, true] := by
  decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 7 (vigor 1900-01-01). Last day for the board to
reply to the communication (read as the n.º 4 report). -/
def replyDeadline (communication : Date) : Date := fimDiasUteis communication 20

/-- Accounts certified on the first day of any month from January to June 2022: the period to reply
to a report made on its last day ends before the period to decide. -/
theorem reply_before_decision_deadline_2022 : ∀ m ∈ [1, 2, 3, 4, 5, 6],
    replyDeadline (reportDeadline ⟨2022, m, 1⟩) < decisionDeadline67 ⟨2022, m, 1⟩ := by
  decide +kernel

/-! ## Article 74 — extraordinary price update -/

/-- Eligibility: multiannual cleaning or canteen contract, concluded before 2021-01-01 or based on a
proposal submitted before that date, where RMMG-indexed labour was proven decisive for the price and
the 2021 RMMG update had an impact; the update may not exceed what is strictly necessary to restore
the value of the services. These are the conditions of n.º 1 only: the update also depends on the
authorization of n.º 2 (n.º 3 for the entities of Lei 73/2013).

Source: Lei 75-B/2020 [decreto] art. 74 n.º 1 (vigor 2021-01-01). -/
def priceUpdateAllowed (cleaningOrCanteen multiannual rmmgDecisive impacted : Bool)
    (concluded proposal : Date) (update needed : Cents) : Bool :=
  cleaningOrCanteen && multiannual &&
  (decide (concluded < ⟨2021, 1, 1⟩) || decide (proposal < ⟨2021, 1, 1⟩)) &&
  rmmgDecisive && impacted && decide (update ≤ needed)

/-- Since the proposal precedes the contract, the date condition reduces to a proposal before 2021. -/
theorem date_condition_iff_proposal (c p : Date) (h : p ≤ c) :
    (decide (c < ⟨2021, 1, 1⟩) || decide (p < ⟨2021, 1, 1⟩)) = decide (p < ⟨2021, 1, 1⟩) := by
  have h' : p.key ≤ c.key := h
  show (decide (c.key < 20210101) || decide (p.key < 20210101)) = decide (p.key < 20210101)
  by_cases hp : p.key < 20210101 <;> by_cases hc : c.key < 20210101 <;> simp [hp, hc] <;> omega

/-- Source: Lei 75-B/2020 [decreto] art. 74 n.º 2 (vigor 2021-01-01). The portaria is issued within 10 days of entry
into force. -/
def portariaDeadline : Date := passaFim (entryIntoForce.addDays 10)

/-! ## Article 75 — extraordinary pension update -/

/-- Source: Lei 75-B/2020 [decreto] art. 75 n.º 1 a 4 (vigor 1900-01-01). Extraordinary update from 2021-01-01:
10 € per pensioner with covered pensions (social security invalidity, old-age, survivors; CGA retirement, reform,
survivors) whose total is ≤ 1,5 IAS, with the regular January 2021 update incorporated in it. -/
def extraordinaryUpdate (covered : Bool) (ias totalPensions regular : Cents) : Cents :=
  if covered && decide (2 * totalPensions ≤ 3 * ias) then max 0 (1000 - regular) else 0

/-- For an eligible pensioner the total increase is `max(regular, 10 €)`. -/
theorem eligible_total (ias p r : Int) (h : 2 * p ≤ 3 * ias) (hr : 0 ≤ r) :
    r + extraordinaryUpdate true ias p r = max r 1000 := by
  simp [extraordinaryUpdate, h]; omega

/-- Cliff: one cent above 1,5 IAS ends lower than at the threshold when the regular update is below 9,99 €. -/
theorem cliff_at_threshold (ias p r : Int) (h1 : 2 * p ≤ 3 * ias) (h2 : 3 * ias < 2 * (p + 1))
    (hr : 0 ≤ r) (hr2 : r < 999) :
    (p + 1) + r + extraordinaryUpdate true ias (p + 1) r < p + r + extraordinaryUpdate true ias p r := by
  have e1 : extraordinaryUpdate true ias (p + 1) r = 0 := by
    have : ¬ (2 * (p + 1) ≤ 3 * ias) := by omega
    simp only [extraordinaryUpdate, Cents] at *; simp [this]
  have e2 : extraordinaryUpdate true ias p r = 1000 - r := by
    simp only [extraordinaryUpdate, Cents] at *; simp [h1]; omega
  rw [e1, e2]; omega

/-! ## Article 77 — reserve, pre-retirement, availability -/

inductive Passage | reserve | preRetirement | availability
  deriving DecidableEq, Repr

structure ReserveFacts where
  healthCertified : Bool
  ageOrTimeLimitReached : Bool
  legalConditions36_55 : Bool
  yearsOfService : Nat
  age : Nat
  restructuringPurpose : Bool
  promotionExclusion : Bool
  conditionsMetAtEntry : Bool
  /-- The regime under which the conditions were met is a transitional one. -/
  transitionalRegime : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 77 n.º 1 (vigor 1900-01-01). Passage allowed only for: a) certified health
situations; b) age / time-in-post limits reached, or legal conditions met after 36 years of service and 55 of age;
c) exclusion from promotion under the statutes; d) conditions already met at entry into force under any CGA regime. -/
def passageAllowed2021 (_k : Passage) (f : ReserveFacts) : Bool :=
  f.healthCertified || f.ageOrTimeLimitReached ||
  (f.legalConditions36_55 && decide (36 ≤ f.yearsOfService) && decide (55 ≤ f.age)) ||
  f.promotionExclusion || f.conditionsMetAtEntry

/-- Source: Lei 7-A/2016 [corpo] art. 39 (vigor 1900-01-01). 2016 rule, for comparison: the 36/55 path covers only
passage to reserve and only for restructuring; d) only under transitional regimes. -/
def passageAllowed2016 (k : Passage) (f : ReserveFacts) : Bool :=
  f.healthCertified || f.ageOrTimeLimitReached ||
  (k == .reserve && f.legalConditions36_55 && decide (36 ≤ f.yearsOfService) && decide (55 ≤ f.age) &&
    f.restructuringPurpose) ||
  f.promotionExclusion || (f.conditionsMetAtEntry && f.transitionalRegime)

theorem reserve2016_sub_2021 (k : Passage) (f : ReserveFacts) :
    passageAllowed2016 k f = true → passageAllowed2021 k f = true := by
  intro h
  simp only [passageAllowed2016, passageAllowed2021, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢
  rcases h with (((hA | hB) | ⟨⟨⟨⟨_, hC⟩, hD⟩, hE⟩, _⟩) | hF) | ⟨hG, _⟩ <;> simp [*]

/-- Strict: pre-retirement after 36 years of service at 55, without restructuring, is allowed only in 2021. -/
theorem reserve2021_strictly_wider :
    let f : ReserveFacts := ⟨false, false, true, 36, 55, false, false, false, false⟩
    passageAllowed2021 .preRetirement f = true ∧ passageAllowed2016 .preRetirement f = false := by decide

end Law.Acts.Lei_75_B_2020.P043
