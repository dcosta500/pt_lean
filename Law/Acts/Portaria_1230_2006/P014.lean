import Law.Common

/-!
# Portaria 1230/2006 (Regulamento dos programas de apoio ao associativismo jovem), batch 014:
# PAACJ annual-support formula, financial limits, re-budgeting, transfers, reports, deadlines,
# document retention, transitional rule

## Articles formalized (all in the annex)
Art. 38-D (formula, VE / QLP / QTP criteria and bands), 38-F (n.ºs 1 to 6), 38-G (n.ºs 1 to 4), 38-H (n.ºs 1, 2),
38-I (n.ºs 1, 3 to 5), 41 (n.ºs 1 to 6), 49 (n.ºs 1, 2), 52 (n.ºs 1 to 4).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Law.Rate`). The statute never says how to round; percentages of
  money are rounded down to the cent (`Int` division), and the 38-D ratios likewise.
* 38-D: the points of each criterion are fixed yearly by despacho of the IPDJ board, so they are a parameter
  (`Criterion → Nat`). The text fixes which criteria and bands exist; those are encoded (`veCriteria`, `qlpCriteria`,
  `qtpCriteria`). Banded criteria return `Option`: `none` = the value falls in no band of the text.
  Youth unemployment and youth population rates are milli-percent inputs; "regional / national" is
  `DN * ua * pa / (u * p)`.
* 38-D, "Equação 1 = DN x (...) x (...) + Equação 2": the trailing "+ Equação 2" is a slip (see
  Findings). `eq1Core` is Eq. 1 without it and `eq1Literal` keeps it. RDN ("valor remanescente da
  aplicação da equação 1") is `DN − Σ eq1Core` over all applicants.
* 38-D parity: "jovens do mesmo sexo" is read as the share of the most represented sex.
* 38-D self-financing: the first band is literally "30 % de autofinanciamento" (exactly 30 %). Values under 30 % are
  in no band. If self-financing is the complement of the IPDJ share (no other funders), the 70 % cap of 38-F n.º 2
  forces ≥ 30 % and every eligible budget has a band (`autofin_band_total_if_complement`); with third-party funding
  a share under 30 % is possible and unscored. Recorded as a note, not a finding (the meaning of
  "autofinanciamento" decides it).
* 38-D HR/functioning ratio: bands stop at 40 %, matching the 40 % cap on structure costs in 38-F n.º 1
  (`hr_band_total_on_eligible`).
* 38-F n.º 1: "despesas de estrutura ... até 40 %" is read as 40 % of the project's total cost.
* 38-G n.º 1: "10 dias" — the caller supplies the count of days elapsed (the text does not say calendar or working).
  n.º 2: "até 25 % do total de projetos" is the whole number ⌊n/4⌋.
* 38-H / 38-I / 41 / 52: dates are `Law.Date`; "ano de execução" is the year Y; art. 41's decision "até 30 de Março
  do ano seguinte" is the year after the application year. Working-day periods of art. 41 n.ºs 5, 6 take the count
  of working days as an input (no holiday calendar in the DB text).
* 38-I n.º 4: "execução financeira da primeira tranche" is a milli-percent input; penalty 5 % of the first tranche,
  rounded down to the cent, taken from the second tranche; n.º 5: not applied when it is below 100 €.
* Art. 49 n.º 1: the four years run from a start date the text does not fix (caller input); 24 hours is encoded
  in hours.

## Findings
* `eq1_national_average_takes_whole_DN`, `two_average_applicants_overdraw` (38-D; depends on the
  reading): Equação 1 multiplies the whole national allocation DN by two ratios that are 1 for a
  region at the national average, and has no divisor per applicant.
  - If it gives the amount of each association («O apoio às associações de caráter juvenil e
    respetivas federações, efetua-se de acordo com a seguinte fórmula»), one applicant in such a
    region receives the whole DN under Eq. 1, two receive 2·DN and the remainder RDN is negative
    (Eq. 2 then gives negative amounts).
  - If it gives only the value of the region, still to be shared among its associations so that the
    total stays within DN, RDN is not negative and the defect disappears. The article does not state
    that division, and no definition encodes it.
* `literal_valor_base_double_counts_eq2` (38-D): the definition of Equação 1 ends in a «+ Equação 2»
  too many. Only that formula is wrong: the base value is «Valor Base = Equação 1 + Equação 2» and
  RDN, which Equação 2 distributes, is the «valor remanescente da aplicação da equação 1», so
  Equação 2 counts once in the base value.

## Notes
* Art. 41, 49 still name the IPJ (now IPDJ, I. P., in the 2020 articles) and art. 41 n.º 1 mentions "bienais"
  supports that the Secção IV articles do not regulate; kept as written.
* Art. 52 n.ºs 3, 4 are spent (year 2007 only); encoded anyway since they are dated rules.
* Consistency checks (not findings): the annual decision deadline (30 March) precedes the first-tranche deadline
  (30 April) (`decision_before_first_tranche`); the interim report (15 October) precedes the second-tranche
  deadline (31 December) (`interim_before_second_tranche`); the 38-I penalty never exceeds the second tranche
  (`penalty_le_second_tranche`); cliff at a first tranche of 2 000 € (`penalty_cliff`).

## Left out
38-H n.º 2 (publicity duty, no decidable content beyond a `Bool`); 38-I n.ºs 2, 3 (which documents count, by
reference to the IVA and company codes) beyond a `Bool` input; the content of the reports.
-/

namespace Law.Acts.Portaria_1230_2006.P014

open Law

/-! ## Art. 38-D — formula -/

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Eq. 1 without the trailing "+ Equação 2":
DN × (regional / national youth unemployment) × (regional / national youth population share). -/
def eq1Core (dn : Cents) (ua u pa p : Rate) : Int :=
  dn * ua * pa / (u * p)

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). RDN: the remainder of DN after Eq. 1 is
applied to every applicant (list of Eq. 1 amounts). -/
def rdn (dn : Cents) (eq1s : List Int) : Int :=
  dn - eq1s.foldr (· + ·) 0

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Eq. 2 = RDN × (VE + QLP + QTP) / total points
of all applications (0 if nobody scored). -/
def eq2 (rdnV : Int) (ve qlp qtp total : Nat) : Int :=
  if total = 0 then 0 else rdnV * ((ve + qlp + qtp : Nat) : Int) / (total : Int)

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Valor Base: Eq. 1 (core) + Eq.
2, each counted once. -/
def valorBase (e1 e2 : Int) : Int := e1 + e2

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Eq. 1 with the slip kept ("...
+ Equação 2"). -/
def eq1Literal (e1core e2 : Int) : Int := e1core + e2

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Valor Base with the slip of Eq.
1 kept. -/
def valorBaseLiteral (e1core e2 : Int) : Int := eq1Literal e1core e2 + e2

/-- Finding (depends on the reading): if Eq. 1 is the amount of each association, an applicant in a
region at the national average receives the whole DN. If it is a value still to be shared among the
associations of the region, no applicant receives it whole by this formula. -/
theorem eq1_national_average_takes_whole_DN (dn : Cents) (u p : Rate) (hu : 0 < u) (hp : 0 < p) :
    eq1Core dn u u p p = dn := by
  unfold eq1Core
  simp only [Rate, Cents] at *
  have h : u * p ≠ 0 := Int.mul_ne_zero (by omega) (by omega)
  rw [Int.mul_assoc, Int.mul_comm u p, ← Int.mul_assoc, Int.mul_assoc dn p u, Int.mul_comm p u]
  exact Int.mul_ediv_cancel dn h

/-- Finding (depends on the reading): if Eq. 1 is the amount of each association, two such
applicants overdraw the allocation and the remainder RDN is −DN. If the value is shared among the
associations within DN, there is no overdraft. -/
theorem two_average_applicants_overdraw (dn : Cents) (u p : Rate) (hu : 0 < u) (hp : 0 < p) (hdn : 0 < dn) :
    rdn dn [eq1Core dn u u p p, eq1Core dn u u p p] = -dn ∧ rdn dn [eq1Core dn u u p p, eq1Core dn u u p p] < 0 := by
  simp only [rdn, List.foldr, eq1_national_average_takes_whole_DN dn u p hu hp]
  simp only [Cents] at *
  omega

/-- Finding: the «+ Equação 2» at the end of Eq. 1 is an addend too many; keeping it would add Eq. 2
twice. By the definition of RDN, Eq. 2 counts once in the base value (`valorBase`). -/
theorem literal_valor_base_double_counts_eq2 (e1 e2 : Int) :
    valorBaseLiteral e1 e2 - valorBase e1 e2 = e2 := by
  simp only [valorBaseLiteral, eq1Literal, valorBase]; omega

/-! ## Art. 38-D — criteria -/

/-- Previous-year activity-plan execution bands. -/
inductive ExecBand | over75 | over50to75 | over25to50 | upTo25
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). VE: execution of last year's plan
(>75 %; >50–75 %; >25–50 %; ≤25 %). -/
def execBand (r : Rate) : ExecBand :=
  if r > 75000 then .over75 else if r > 50000 then .over50to75 else if r > 25000 then .over25to50 else .upTo25

inductive MonthsBand | twelve | sixToEleven | underSix
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). QLP: temporal scope (12; 6 to 11; < 6 months). -/
def monthsBand (m : Nat) : MonthsBand :=
  if m ≥ 12 then .twelve else if m ≥ 6 then .sixToEleven else .underSix

inductive ParityBand | upTo55 | over55to60 | over60
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). QLP: share of the most represented sex
(≤55 %; >55–60 %; >60 %). -/
def parityBand (r : Rate) : ParityBand :=
  if r ≤ 55000 then .upTo55 else if r ≤ 60000 then .over55to60 else .over60

inductive AutofinBand | exactly30 | over30to40 | over40
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). QTP: self-financing ("30 %"; >30–40 %; >40 %);
`none` below 30 %. -/
def autofinBand (r : Rate) : Option AutofinBand :=
  if r > 40000 then some .over40 else if r > 30000 then some .over30to40
  else if r = 30000 then some .exactly30 else none

inductive YouthBand | over1000 | from500to1000 | under500
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). QTP: youths reached per year
(>1000; 500–1000; <500). -/
def youthBand (n : Nat) : YouthBand :=
  if n > 1000 then .over1000 else if n ≥ 500 then .from500to1000 else .under500

inductive HrBand | under10 | from10to30 | over30to40
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). QTP: HR and running costs / total cost
(<10 %; 10–30 %; >30–40 %); `none` above 40 %. -/
def hrBand (r : Rate) : Option HrBand :=
  if r < 10000 then some .under10 else if r ≤ 30000 then some .from10to30
  else if r ≤ 40000 then some .over30to40 else none

/-- Every scored criterion of 38-D (points per criterion are set yearly by despacho). -/
inductive Criterion
  -- VE
  | riskPovertyNeet | riskDisability | riskSchoolFailure | riskMinorities | riskHealth | riskRuralPriority
  | riskDiscrimination | youthTechnician | exec (b : ExecBand) | interior
  -- QLP
  | pnjDomain | pnjTheme | partnerDistrict | partnerOtherDistricts | partnerPrivate | partnerPublic
  | months (b : MonthsBand) | oneMunicipality | oneDistrict | twoDistricts | threePlusDistricts
  | innovInternal | innovExternal | clearObjectives | clearActivities | evaluation | balancedBudget
  | parity (b : ParityBand)
  -- QTP
  | autofin (b : AutofinBand) | youth (b : YouthBand) | hr (b : HrBand)
  deriving DecidableEq, Repr

/-- Inputs of one application. Judgment items are `Bool`s. -/
structure Application where
  riskPovertyNeet : Bool
  riskDisability : Bool
  riskSchoolFailure : Bool
  riskMinorities : Bool
  riskHealth : Bool
  riskRuralPriority : Bool
  riskDiscrimination : Bool
  youthTechnician : Bool
  execRate : Rate
  interior : Bool
  pnjDomain : Bool
  pnjTheme : Bool
  partnerDistrict : Bool
  partnerOtherDistricts : Bool
  partnerPrivate : Bool
  partnerPublic : Bool
  monthsActive : Nat
  oneMunicipality : Bool
  oneDistrict : Bool
  twoDistricts : Bool
  threePlusDistricts : Bool
  innovInternal : Bool
  innovExternal : Bool
  clearObjectives : Bool
  clearActivities : Bool
  evaluation : Bool
  balancedBudget : Bool
  sameSexShare : Rate
  autofinRate : Rate
  youthReached : Nat
  hrRatio : Rate

private def opt (b : Bool) (c : Criterion) : List Criterion := if b then [c] else []

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Criteria met for VE. -/
def veCriteria (a : Application) : List Criterion :=
  opt a.riskPovertyNeet .riskPovertyNeet ++ opt a.riskDisability .riskDisability ++
  opt a.riskSchoolFailure .riskSchoolFailure ++ opt a.riskMinorities .riskMinorities ++
  opt a.riskHealth .riskHealth ++ opt a.riskRuralPriority .riskRuralPriority ++
  opt a.riskDiscrimination .riskDiscrimination ++ opt a.youthTechnician .youthTechnician ++
  [.exec (execBand a.execRate)] ++ opt a.interior .interior

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Criteria met for QLP. -/
def qlpCriteria (a : Application) : List Criterion :=
  opt a.pnjDomain .pnjDomain ++ opt a.pnjTheme .pnjTheme ++ opt a.partnerDistrict .partnerDistrict ++
  opt a.partnerOtherDistricts .partnerOtherDistricts ++ opt a.partnerPrivate .partnerPrivate ++
  opt a.partnerPublic .partnerPublic ++ [.months (monthsBand a.monthsActive)] ++
  opt a.oneMunicipality .oneMunicipality ++ opt a.oneDistrict .oneDistrict ++ opt a.twoDistricts .twoDistricts ++
  opt a.threePlusDistricts .threePlusDistricts ++ opt a.innovInternal .innovInternal ++
  opt a.innovExternal .innovExternal ++ opt a.clearObjectives .clearObjectives ++
  opt a.clearActivities .clearActivities ++ opt a.evaluation .evaluation ++ opt a.balancedBudget .balancedBudget ++
  [.parity (parityBand a.sameSexShare)]

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Criteria met for QTP (bands outside the text
score nothing). -/
def qtpCriteria (a : Application) : List Criterion :=
  ((autofinBand a.autofinRate).map Criterion.autofin).toList ++ [.youth (youthBand a.youthReached)] ++
  ((hrBand a.hrRatio).map Criterion.hr).toList

/-- Sum of the despacho points of a list of criteria. -/
def score (pts : Criterion → Nat) (cs : List Criterion) : Nat := (cs.map pts).foldr (· + ·) 0

/-- Source: Portaria 1230/2006 [anexo] art. 38-D (vigor 2020-12-15). Valor Base of one applicant (intended form). -/
def applicantValorBase (pts : Criterion → Nat) (a : Application) (dn : Cents) (ua u pa p : Rate)
    (rdnV : Int) (totalPoints : Nat) : Int :=
  valorBase (eq1Core dn ua u pa p)
    (eq2 rdnV (score pts (veCriteria a)) (score pts (qlpCriteria a)) (score pts (qtpCriteria a)) totalPoints)

/-- Self-financing at or above 30 % always has a band. -/
theorem autofin_band_total_if_complement (ipdj : Rate) (h0 : 0 ≤ ipdj) (h : ipdj ≤ 70000) :
    (autofinBand (100000 - ipdj)).isSome := by
  unfold autofinBand; repeat' split
  all_goals (try simp only [Rate] at *); all_goals first | rfl | omega

/-- Below 30 % self-financing scores nothing, while exactly 30 % does (note, see header). -/
theorem autofin_gap_below_30 (r : Rate) (h : r < 30000) : autofinBand r = none := by
  unfold autofinBand; repeat' split
  all_goals (try simp only [Rate] at *); all_goals first | rfl | omega

/-- Every HR ratio within the 38-F n.º 1 cap has a band. -/
theorem hr_band_total_on_eligible (r : Rate) (h : r ≤ 40000) : (hrBand r).isSome := by
  unfold hrBand; repeat' split
  all_goals (try simp only [Rate] at *); all_goals first | rfl | omega

/-! ## Art. 38-F — limits -/

/-- Source: Portaria 1230/2006 [anexo] art. 38-F n.º 1 (vigor 2020-12-15). Structure costs (running + HR) are
eligible up to 40 % of the project's total cost. -/
def structureCostsOk (structCost total : Cents) : Bool := structCost * 100 ≤ total * 40

/-- Source: Portaria 1230/2006 [anexo] art. 38-F n.º 2 (vigor 2020-12-15). Maximum IPDJ funding: 70 % of the
global budget (floor to the cent). -/
def maxFunding (budget : Cents) : Cents := budget * 70 / 100

/-- Source: Portaria 1230/2006 [anexo] art. 38-F n.º 3 (vigor 2020-12-15). n.º 4: final funding is capped at
70 % of the justified total costs (and by the amount granted); n.º 3: in every modality. -/
def finalFunding (granted justifiedCosts : Cents) : Cents := min granted (maxFunding justifiedCosts)

/-- Source: Portaria 1230/2006 [anexo] art. 38-F n.º 5 (vigor 2020-12-15). n.º 5 and n.º 6: admissible set of
one-off (pontual) applications in a year, given whether the association has annual support: annual
beneficiaries at most one, ≤ 1 500 €; pontual-only at most four, ≤ 1 500 € each. -/
def pontualApplicationsOk (hasAnnual : Bool) (amounts : List Cents) : Bool :=
  amounts.all (· ≤ 150000) && amounts.length ≤ (if hasAnnual then 1 else 4)

/-- Total one-off support: at most 1 500 € for annual beneficiaries, 6 000 € otherwise. -/
theorem pontual_total_cap (hasAnnual : Bool) (amounts : List Cents)
    (h : pontualApplicationsOk hasAnnual amounts = true) :
    amounts.foldr (· + ·) 0 ≤ (if hasAnnual then 150000 else 600000) := by
  simp only [pontualApplicationsOk, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨hall, hlen⟩ := h
  have key : ∀ l : List Int, (∀ x ∈ l, x ≤ 150000) → l.foldr (· + ·) 0 ≤ 150000 * (l.length : Int) := by
    intro l; induction l with
    | nil => simp
    | cons x t ih =>
      intro hx
      simp only [List.foldr, List.length_cons]
      have := hx x (by simp)
      have := ih (fun y hy => hx y (by simp [hy]))
      simp only [Cents] at *
      omega
  have := key amounts hall
  cases hasAnnual
  · have hl : amounts.length ≤ 4 := by simpa using hlen
    show amounts.foldr (· + ·) 0 ≤ (600000 : Int)
    simp only [Cents] at *; omega
  · have hl : amounts.length ≤ 1 := by simpa using hlen
    show amounts.foldr (· + ·) 0 ≤ (150000 : Int)
    simp only [Cents] at *; omega

/-! ## Art. 38-G — distribution and re-budgeting -/

/-- Source: Portaria 1230/2006 [anexo] art. 38-G n.º 1 (vigor 2020-12-15). Distribution proposal within 10 days of
the notice of the initial amount. -/
def distributionOnTime (daysAfterNotice : Nat) : Bool := daysAfterNotice ≤ 10

/-- Source: Portaria 1230/2006 [anexo] art. 38-G n.º 2 (vigor 2020-12-15). Number of projects that may be
re-budgeted: one if fewer than four projects, else up to 25 % (⌊n/4⌋). -/
def maxRebudgeted (n : Nat) : Nat := if n < 4 then 1 else n / 4

/-- The re-budgeting allowance never falls below one and is monotone (no cliff at four projects). -/
theorem maxRebudgeted_monotone (n m : Nat) (h : n ≤ m) : maxRebudgeted n ≤ maxRebudgeted m ∧ 1 ≤ maxRebudgeted n := by
  unfold maxRebudgeted
  constructor
  · split <;> split <;> omega
  · split <;> omega

/-- Source: Portaria 1230/2006 [anexo] art. 38-G n.º 3 (vigor 2020-12-15). A re-budgeting is admissible if
expenses fall by at most 40 %, revenue by at most 20 %, and objectives, ratios and financial limits are unchanged. -/
def rebudgetOk (oldExp newExp oldRev newRev : Cents) (objectivesKept ratiosKept limitsKept : Bool) : Bool :=
  newExp ≤ oldExp && (oldExp - newExp) * 100 ≤ oldExp * 40 &&
  newRev ≤ oldRev && (oldRev - newRev) * 100 ≤ oldRev * 20 &&
  objectivesKept && ratiosKept && limitsKept

/-- Source: Portaria 1230/2006 [anexo] art. 38-G n.º 4 (vigor 2020-12-15). The application is refused if, after
re-budgeting or withdrawal of projects, the approved objectives are not met. -/
def refusedAfterRebudget (rebudgetedOrWithdrawn objectivesMet : Bool) : Bool :=
  rebudgetedOrWithdrawn && !objectivesMet

/-! ## Art. 38-H — transfers -/

/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 1 a) (vigor 2020-12-15). Annual support: first tranche 60 %
(floor), second the remaining 40 %. -/
def firstTranche (total : Cents) : Cents := total * 60 / 100
/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 1 a) (vigor 2020-12-15). Second tranche, 40 %. -/
def secondTranche (total : Cents) : Cents := total - firstTranche total

/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 1 a) (vigor 2020-12-15). Deadline of the first tranche
(30 April of the execution year). -/
def firstTrancheDeadline (y : Nat) : Date := ⟨y, 4, 30⟩
/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 1 a) (vigor 2020-12-15). Second tranche: by 31 December, and only
after the interim report is delivered. -/
def secondTrancheDue (y : Nat) (interimDelivered : Bool) : Option Date :=
  if interimDelivered then some ⟨y, 12, 31⟩ else none

/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 1 b) (vigor 2020-12-15). One-off support: 100 % within 20 days
of the notice of approval. -/
def pontualTransferOnTime (approvalNotice transfer : Date) : Bool :=
  transfer.toDays ≤ approvalNotice.toDays + 20

/-- Source: Portaria 1230/2006 [anexo] art. 38-H n.º 2 (vigor 2020-12-15). Publicity duty. -/
def publicityOk (supportVisiblyPublicised : Bool) : Bool := supportVisiblyPublicised

/-! ## Art. 38-I — reports and penalty -/

/-- Source: Portaria 1230/2006 [anexo] art. 38-I n.º 1 a) (vigor 2020-12-15). Annual support report deadlines for
execution year `y`: (interim, final). If the project ends by 1 October, a final report by 15 October replaces the
interim (iii), so there is no separate interim. -/
def annualReportDeadlines (y : Nat) (projectEnd : Date) : Option Date × Date :=
  if projectEnd ≤ ⟨y, 10, 1⟩ then (none, ⟨y, 10, 15⟩) else (some ⟨y, 10, 15⟩, ⟨y + 1, 3, 1⟩)

/-- Source: Portaria 1230/2006 [anexo] art. 38-I n.º 1 b) (vigor 2020-12-15). One-off support: final report within 60
days of the end of the activity. -/
def pontualReportOnTime (activityEnd delivered : Date) : Bool :=
  delivered.toDays ≤ activityEnd.toDays + 60

/-- Source: Portaria 1230/2006 [anexo] art. 38-I n.º 3 (vigor 2020-12-15). Expenses fully justified without exceeding
the total presented. -/
def expensesJustifiedOk (justified presented : Cents) (documentsValid : Bool) : Bool :=
  documentsValid && justified ≤ presented

/-- Source: Portaria 1230/2006 [anexo] art. 38-I n.º 4 (vigor 2020-12-15). n.º 4 and n.º 5: penalty when the
first tranche's financial execution is under 40 %: 5 % of the first tranche, unless that is under 100 €. -/
def penalty (execRate : Rate) (paidFirst : Cents) : Cents :=
  if execRate < 40000 then
    let p := paidFirst * 5 / 100
    if p < 10000 then 0 else p
  else 0

/-- Source: Portaria 1230/2006 [anexo] art. 38-I n.º 4 (vigor 2020-12-15). Second tranche after the penalty. -/
def secondTrancheAfterPenalty (total : Cents) (execRate : Rate) : Cents :=
  secondTranche total - penalty execRate (firstTranche total)

/-- The penalty always fits in the second tranche. -/
theorem penalty_le_second_tranche (total : Cents) (h : 0 ≤ total) (r : Rate) :
    0 ≤ secondTrancheAfterPenalty total r := by
  unfold secondTrancheAfterPenalty secondTranche penalty firstTranche
  simp only [Cents, Rate] at *
  repeat' split
  all_goals omega

/-- Cliff of n.º 5: a first tranche of 1 999,99 € under-executed costs nothing; 2 000 € costs 100 €. -/
theorem penalty_cliff : penalty 39999 199999 = 0 ∧ penalty 39999 200000 = 10000 := by decide

/-- The interim report deadline precedes the second-tranche deadline. -/
theorem interim_before_second_tranche (y : Nat) (e : Date) (h : ¬ e ≤ ⟨y, 10, 1⟩) :
    ∃ d, (annualReportDeadlines y e).1 = some d ∧ secondTrancheDue y true = some ⟨y, 12, 31⟩ ∧ d < ⟨y, 12, 31⟩ := by
  refine ⟨⟨y, 10, 15⟩, ?_, rfl, ?_⟩
  · simp [annualReportDeadlines, h]
  · show y * 10000 + 10 * 100 + 15 < y * 10000 + 12 * 100 + 31; omega

/-! ## Art. 41 — deadlines -/

/-- Source: Portaria 1230/2006 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Annual (and biennial) applications for
support year `y + 1` are filed by 20 December of year `y`. -/
def annualApplicationOnTime (y : Nat) (filed : Date) : Bool := filed ≤ ⟨y, 12, 20⟩

/-- Source: Portaria 1230/2006 [anexo] art. 41 n.º 4 (vigor 1900-01-01). n.º 2 and n.º 4: only complete applications
(all compulsory elements) are eligible; n.º 5 applies the same to one-off applications. -/
def eligibleApplication (complete onTime : Bool) : Bool := complete && onTime

/-- Source: Portaria 1230/2006 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Final decision on annual / biennial
applications filed in year `y`: by 30 March of the following year. -/
def annualDecisionDeadline (y : Nat) : Date := ⟨y + 1, 3, 30⟩

/-- Source: Portaria 1230/2006 [anexo] art. 41 n.º 5 (vigor 1900-01-01). One-off applications at any time, at least
60 working days before the activity, complete. -/
def pontualApplicationOk (workingDaysBeforeActivity : Nat) (complete : Bool) : Bool :=
  complete && 60 ≤ workingDaysBeforeActivity

/-- Source: Portaria 1230/2006 [anexo] art. 41 n.º 6 (vigor 1900-01-01). Decision on a one-off application within
15 working days of its entry at the central services. -/
def pontualDecisionOnTime (workingDaysAfterEntry : Nat) : Bool := workingDaysAfterEntry ≤ 15

/-- A timely one-off decision comes at least 45 working days before the activity. -/
theorem pontual_decision_before_activity (before after : Nat) (c : Bool)
    (h1 : pontualApplicationOk before c = true) (h2 : pontualDecisionOnTime after = true) :
    45 ≤ before - after := by
  simp [pontualApplicationOk, pontualDecisionOnTime] at h1 h2; omega

/-- The annual decision deadline (art. 41) precedes the first-tranche deadline (art. 38-H). -/
theorem decision_before_first_tranche (y : Nat) : annualDecisionDeadline y < firstTrancheDeadline (y + 1) := by
  show (y + 1) * 10000 + 3 * 100 + 30 < (y + 1) * 10000 + 4 * 100 + 30; omega

/-! ## Art. 49 — document retention -/

/-- Source: Portaria 1230/2006 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Original expense documents must be kept for
four years from `start` (the text does not fix the start). -/
def mustStillKeep (start today : Date) : Bool := today < ⟨start.y + 4, start.m, start.d⟩

/-- Source: Portaria 1230/2006 [anexo] art. 49 n.º 1 (vigor 1900-01-01). n.º 1 and n.º 2: documents delivered within
24 hours of a request by the IPJ or an auditor, stamped with the IPJ stamp, filled in. -/
def documentDutyMet (hoursToDeliver : Nat) (stamped filledIn : Bool) : Bool :=
  hoursToDeliver ≤ 24 && stamped && filledIn

/-! ## Art. 52 — transitional rule -/

/-- Source: Portaria 1230/2006 [anexo] art. 52 n.º 2 (vigor 2011-02-08). n.º 1 and n.º 2: entities with pending
issues from support under the revoked programmes may benefit only once all are definitively resolved. -/
def transitionalEligible (hadPendingIssues allResolved : Bool) : Bool := !hadPendingIssues || allResolved

/-- Source: Portaria 1230/2006 [anexo] art. 52 n.º 3 (vigor 2011-02-08). For 2007 only: applications by 15 July 2007;
first annual instalments transferred by 30 September 2007. -/
def application2007OnTime (filed : Date) : Bool := filed ≤ ⟨2007, 7, 15⟩
/-- Source: Portaria 1230/2006 [anexo] art. 52 n.º 3 (vigor 2011-02-08). Deadline of the first annual instalments in 2007. -/
def firstInstalment2007Deadline : Date := ⟨2007, 9, 30⟩

/-- Source: Portaria 1230/2006 [anexo] art. 52 n.º 4 (vigor 2011-02-08). In 2007, actions starting on or after
1 January 2007 are eligible. -/
def action2007Eligible (start : Date) : Bool := (⟨2007, 1, 1⟩ : Date) ≤ start

end Law.Acts.Portaria_1230_2006.P014
