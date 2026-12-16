import Law.Common

/-!
# DL 215/2012 (organic law of the DGRSP): appointments, commissions, supplements, revenue shares

## Articles formalized
DL 215/2012 [decreto] art. 4 (one director-general and three deputies), 5 (director-general: 12 years since the
degree, three-year commission, renewal mechanics of n.º 4-5), 6 (deputies: 8 years), 8 (CCT: effective members,
half-yearly meetings, extraordinary meeting on request of two thirds), 12 (SAI: coordinators for three years with at
most two renewals, inspectors with six years of experience, 30 days' notice), 14 (grade of a prison director by
security level and complexity; at most three renewals), 16, 17, 18, 19, 20, 21, 21-A (minimum years of experience /
since the degree for each post), 21-B (87,5 % rule for coordinators, and for deputy prison directors under the
art. 21-C text that the DB stores inside 21-B), 24 (substitution: more than 60 days, 90 days after vacancy),
26-A (risk supplement of managers: 875 € and percentages), 26-B (risk supplement of other workers),
29 (revenue shares: 20 %, 50 %, prison-labour percentage capped by the TSU rate), 37 n.º 4-5 (service time window
up to 2010-12-31; no pay increase during the PAEF).

## Modelling choices and readings
* Years of experience / since the degree are `Nat` inputs counted at the date of appointment; "pelo menos N anos" and
  "um mínimo de N anos" are `≥ N`. Judgment requirements ("reconhecida idoneidade", "competência técnica e aptidão",
  "mérito") are `Bool` inputs.
* Art. 5 n.º 4-5 (renewal): the commission is renewed only if the holder warned the minister at least 90 days before
  the term (n.º 5) and the minister expressly stated the intention to renew (n.º 4). If n.º 5 fails the commission
  just ends; if only n.º 4 fails it ends with the holder kept in current management until a successor is appointed
  (n.º 4 "caso em que"). Reading: n.º 5 is checked first; the text does not order the two.
* Art. 8: whether the president (director-general) is among the "membros efetivos" is ambiguous ("presidido pelo
  diretor-geral e constituído pelos seguintes membros efetivos"). Both readings (11 or 12 effective members) are
  modelled; the two-thirds request threshold is 8 members in both (`cct_threshold_same_both_readings`). The two
  personalities of n.º 3 are not effective members.
* Art. 14: `PrisonGrade` = direção intermédia 1.º / 2.º grau. Combinations that n.º 4-5 do not mention (e.g. medium
  security with high complexity) give `none`; the classification itself is left to the portaria of n.º 2
  (`grade_gap_exists`). Note, not a finding.
* Art. 24 n.º 3 "passados 90 dias sobre a data da vacatura" = at least 90 elapsed days.
* Money in cents, rates in milli-percent. The 26-A/26-B amounts are the base values; the annual update of 26-A n.º 3
  and 26-B n.º 4 is left to the caller (not computed). The 26-A percentages of 875 € are exact in cents.
* 21-B: the 87,5 % is applied exactly (units of 10⁻⁵ cent); the statute does not say how to round.

## Notes (not findings)
* The DB stores art. 21-C ("Remuneração do cargo de diretor adjunto de estabelecimento prisional") inside the text of
  art. 21-B (DB artefact); it is encoded under the 21-B Source line.
* Art. 21-B refers to the coordinators of art. 15-A (read from the DB: coordinator posts created as direção
  intermédia de 3.º grau), consistent with 21-A. In the DB, 21-B has vigor 2025-07-01 while 15-A and 21-A have
  2026-09-21 (date artefact).
* Art. 37 n.º 1 opens with "Do disposto no número anterior" although it is the first number (it presumably points to
  art. 36). The rule itself (no overlap of supplements) is unaffected.
* Art. 14 n.º 4-5 cap renewals at three in the same prison, while art. 18 n.º 2 says only "renovável por iguais
  períodos"; read together the specific cap applies: at most 12 years in the same prison (`prison_director_max_years`).
* Art. 24 n.º 3: when a vacancy substitution has a successor procedure under way it has no time limit
  (`substitution_no_cap_with_diligences`); this is the design of the text.
* Art. 26-A n.º 4 and 26-B n.º 5: the grandfathered worker is paid the larger of the old and the new value.

## Findings
None.

## Left out
Art. 5 n.º 2 and 6, 6 n.º 2-3, 8 n.º 4-7, 12 n.º 1-2, 4, 7, 14 n.º 1-3, 6, 29 n.º 1-2 (other alíneas), 3-4, 6
(competence, composition and destination of revenue: organisational); 37 n.º 1-3 (non-overlap of supplements, by
reference to the extinct services' regimes). Triaged: art. 3, 10, 27, 36.
-/

namespace Law.Acts.DL_215_2012.P007
open Law

/-! ## Art. 4 — governing bodies -/

/-- Source: DL 215/2012 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Number of deputy directors-general assisting the director-general. -/
def numSubdiretores : Nat := 3

/-! ## Art. 5 and 6 — director-general and deputies -/

/-- Source: DL 215/2012 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Eligibility for director-general: graduate of recognised probity and experience, degree completed at least 12 years before appointment. -/
def eligibleDirectorGeral (yearsSinceDegree : Nat) (idoneidade experiencia : Bool) : Bool :=
  idoneidade && experiencia && decide (12 ≤ yearsSinceDegree)

/-- Source: DL 215/2012 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Eligibility for deputy director-general: degree completed at least eight years before appointment. -/
def eligibleSubdiretorGeral (yearsSinceDegree : Nat) (idoneidade experiencia : Bool) : Bool :=
  idoneidade && experiencia && decide (8 ≤ yearsSinceDegree)

/-- Source: DL 215/2012 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Commission of service of three years, renewable for equal periods: years covered after `renewals` renewals. -/
def commissionYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Outcome of a commission at its term (art. 5 n.º 4-5). -/
inductive TermOutcome
  | renewed
  | endsWithInterimManagement
  | ends
  deriving DecidableEq, Repr

/-- Source: DL 215/2012 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The renewal must be communicated to the holder at least 30 days before the term. -/
def renewalNoticeTimely (daysBeforeTerm : Nat) : Bool := decide (30 ≤ daysBeforeTerm)

/-- Source: DL 215/2012 [decreto] art. 5 n.º 4 (vigor 1900-01-01) and art. 5 n.º 5 (vigor 1900-01-01). Outcome at term: ends if the holder did not warn the minister at least 90 days before; ends with interim current management if the minister did not expressly state the intention to renew; otherwise renewed. `holderWarningDays = none` means no warning. Also applies to art. 6 n.º 2, 16 n.º 2, 17 n.º 2, 18 n.º 2, 19 n.º 3, 20 n.º 2, 21-A n.º 2. -/
def termOutcome (holderWarningDays : Option Nat) (ministerIntent : Bool) : TermOutcome :=
  match holderWarningDays with
  | none => .ends
  | some d => if d < 90 then .ends
              else if ministerIntent then .renewed else .endsWithInterimManagement

theorem renewal_requires_both (w : Option Nat) (m : Bool) :
    termOutcome w m = .renewed ↔ (∃ d, w = some d ∧ 90 ≤ d) ∧ m = true := by
  cases w with
  | none => simp [termOutcome]
  | some d =>
    cases m <;> by_cases h : d < 90 <;> simp [termOutcome, h] <;> omega

/-! ## Art. 8 — Conselho de Coordenação Técnica -/

/-- Source: DL 215/2012 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Effective members listed in alíneas a)-g): the deputies (art. 4: three), one SAI coordinator, the planning manager, two prison directors, two educational-centre directors, one reinsertion manager, one prison-guard chief; `countPresident` adds the director-general (ambiguous reading). -/
def cctEffectiveMembers (countPresident : Bool) : Nat :=
  (if countPresident then 1 else 0) + numSubdiretores + 1 + 1 + 2 + 2 + 1 + 1

/-- Source: DL 215/2012 [decreto] art. 8 n.º 8 (vigor 1900-01-01). Extraordinary meeting: on the president's initiative or at the request of two thirds of the effective members. -/
def cctExtraordinaryMeeting (countPresident presidentInitiative : Bool) (requesters : Nat) : Bool :=
  presidentInitiative || decide (2 * cctEffectiveMembers countPresident ≤ 3 * requesters)

/-- Source: DL 215/2012 [decreto] art. 8 n.º 8 (vigor 1900-01-01). Ordinary meetings are half-yearly: months between ordinary meetings. -/
def cctOrdinaryPeriodMonths : Nat := 6

/-- Minimum number of requesters for an extraordinary meeting is 8 under either reading of who is effective. -/
theorem cct_threshold_same_both_readings (b : Bool) (r : Nat) :
    cctExtraordinaryMeeting b false r = true ↔ 8 ≤ r := by
  cases b <;> simp [cctExtraordinaryMeeting, cctEffectiveMembers, numSubdiretores] <;> omega

/-! ## Art. 12 — Serviço de Auditoria e Inspeção -/

/-- Source: DL 215/2012 [decreto] art. 12 n.º 3 (vigor 1900-01-01). SAI delegation coordinators (judges or prosecutors): three-year commission, at most two renewals. -/
def saiCoordinatorRenewalAllowed (renewalsSoFar : Nat) (isMagistrate : Bool) : Bool :=
  isMagistrate && decide (renewalsSoFar < 2)

theorem sai_coordinator_max_years (n : Nat) (h : saiCoordinatorRenewalAllowed n true = true) :
    commissionYears (n + 1) ≤ 9 := by
  simp [saiCoordinatorRenewalAllowed, commissionYears] at *; omega

/-- Source: DL 215/2012 [decreto] art. 12 n.º 5 (vigor 1900-01-01). SAI inspector: senior technician with a degree-level career and at least six years of qualified experience in the listed areas. -/
def eligibleSaiInspector (tecnicoSuperior : Bool) (yearsQualifiedExperience : Nat) : Bool :=
  tecnicoSuperior && decide (6 ≤ yearsQualifiedExperience)

/-- Source: DL 215/2012 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Termination of an inspector's commission for convenience of service needs 30 days' prior notice, a reasoned proposal, and no compensation is due. -/
def saiTerminationValid (reasoned : Bool) (noticeDays : Nat) : Bool :=
  reasoned && decide (30 ≤ noticeDays)

/-! ## Art. 14 — prison directors -/

inductive Security | especial | alta | media | baixa deriving DecidableEq, Repr
inductive Complexity | elevado | medio | baixo deriving DecidableEq, Repr
/-- Grade of the director post: direção intermédia 1.º or 2.º grau. -/
inductive PrisonGrade | primeiro | segundo deriving DecidableEq, Repr

/-- Source: DL 215/2012 [decreto] art. 14 n.º 4 (vigor 1900-01-01), art. 14 n.º 5 (vigor 1900-01-01) and art. 14 n.º 7 (vigor 1900-01-01). Grade of the director: 1.º grau for special/high security with high complexity, for a group of prisons, or when one holder directs two or more prisons; 2.º grau for high/medium security with medium complexity; otherwise not fixed by the article. -/
def prisonDirectorGrade (s : Security) (c : Complexity) (agrupamento : Bool) (prisonsDirected : Nat) :
    Option PrisonGrade :=
  if agrupamento || decide (2 ≤ prisonsDirected) then some .primeiro
  else match s, c with
    | .especial, .elevado | .alta, .elevado => some .primeiro
    | .alta, .medio | .media, .medio => some .segundo
    | _, _ => none

theorem grade_gap_exists : prisonDirectorGrade .media .elevado false 1 = none ∧
    prisonDirectorGrade .especial .medio false 1 = none := by decide

/-- Source: DL 215/2012 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Renewals of the three-year commission are capped at three in the same prison or group (same cap in n.º 5). -/
def prisonDirectorRenewalAllowed (renewalsSamePrison : Nat) : Bool := decide (renewalsSamePrison < 3)

theorem prison_director_max_years (n : Nat) (h : prisonDirectorRenewalAllowed n = true) :
    commissionYears (n + 1) ≤ 12 := by
  simp [prisonDirectorRenewalAllowed, commissionYears] at *; omega

/-! ## Art. 16-21-A — intermediate managers -/

/-- Paths a) and b) shared by art. 16-18: a) public-employment link, degree, competence, and the minimum years of
experience in degree-level functions; b) degree held for the minimum years and relevant experience for the same years,
with recognised competence and merit. -/
structure Candidate where
  publicEmploymentIndefinite : Bool
  licenciado : Bool
  competencia : Bool
  merito : Bool
  yearsDegreeLevelExperience : Nat
  yearsSinceDegree : Nat
  yearsRelevantExperience : Nat

def pathA (c : Candidate) (minYears : Nat) : Bool :=
  c.publicEmploymentIndefinite && c.licenciado && c.competencia && decide (minYears ≤ c.yearsDegreeLevelExperience)

def pathB (c : Candidate) (minYears : Nat) : Bool :=
  c.publicEmploymentIndefinite && c.licenciado && c.competencia && c.merito &&
    decide (minYears ≤ c.yearsSinceDegree) && decide (minYears ≤ c.yearsRelevantExperience)

/-- Source: DL 215/2012 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Central-services intermediate managers: six years (1.º grau) or four years (2.º grau), by path a) or b). -/
def eligibleCentralManager (g : PrisonGrade) (c : Candidate) : Bool :=
  let n := match g with | .primeiro => 6 | .segundo => 4
  pathA c n || pathB c n

/-- Source: DL 215/2012 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Director of an educational centre: four years, by path a) or b) (relevant experience in b) without a minimum period). -/
def eligibleEducationalCentreDirector (c : Candidate) : Bool :=
  pathA c 4 || (c.publicEmploymentIndefinite && c.licenciado && c.competencia && c.merito &&
    decide (4 ≤ c.yearsSinceDegree) && decide (0 < c.yearsRelevantExperience))

/-- Source: DL 215/2012 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Prison director: six years for an art. 14 n.º 4 prison (1.º grau), four for an n.º 5 prison (2.º grau), by path a) or b) (b) open also to prison guards). -/
def eligiblePrisonDirector (g : PrisonGrade) (c : Candidate) : Bool :=
  let n := match g with | .primeiro => 6 | .segundo => 4
  pathA c n || pathB c n

/-- Source: DL 215/2012 [decreto] art. 19 n.º 1 (vigor 2026-09-21). Deputy prison director: only path b), six or four years according to the art. 14 n.º 4 / n.º 5 prison. -/
def eligibleDeputyPrisonDirector (g : PrisonGrade) (c : Candidate) : Bool :=
  pathB c (match g with | .primeiro => 6 | .segundo => 4)

/-- Source: DL 215/2012 [decreto] art. 19 n.º 2 (vigor 2026-09-21). With two or more deputies in a prison, at least one must belong to the special career of senior social-reintegration technician. -/
def deputiesCompositionOk (deputies : List Bool) : Bool :=
  decide (deputies.length < 2) || deputies.any id

/-- Source: DL 215/2012 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Director of a regional reinsertion delegation: path a) with six years. -/
def eligibleRegionalDelegationDirector (c : Candidate) : Bool := pathA c 6

/-- Source: DL 215/2012 [decreto] art. 21 (vigor 1900-01-01). Director of a technical-support unit: path a) with four years. -/
def eligibleTechnicalUnitDirector (c : Candidate) : Bool := pathA c 4

/-- Source: DL 215/2012 [decreto] art. 21-A n.º 1 (vigor 2026-09-21). Team / educational-centre coordinators: senior social-reintegration technicians graduated at least four years ago, with competence for coordination. -/
def eligibleCoordinator (tsrsCareer competencia : Bool) (yearsSinceDegree : Nat) : Bool :=
  tsrsCareer && competencia && decide (4 ≤ yearsSinceDegree)

/-- A deputy prison director is never eligible where the prison director would not be (path b) is one of the
director's paths with the same minimum). -/
theorem deputy_implies_director (g : PrisonGrade) (c : Candidate) :
    eligibleDeputyPrisonDirector g c = true → eligiblePrisonDirector g c = true := by
  intro h; simp [eligibleDeputyPrisonDirector, eligiblePrisonDirector] at *; cases g <;> simp_all

/-! ## Art. 21-B / 21-C — remuneration of coordinators and deputy prison directors -/

/-- Source: DL 215/2012 [decreto] art. 21-B (vigor 2025-07-01). Base pay of the art. 15-A coordinators (and, under the art. 21-C text stored in 21-B, of deputy prison directors): 87,5 % of the base pay plus representation expenses of a direção intermédia 2.º grau. Exact, in 10⁻⁵ cent. -/
def coordinatorBasePay (base2 rep2 : Cents) : Int := scaled (base2 + rep2) 87500

theorem coordinator_below_grade2_total (b r : Cents) (h : 0 ≤ b + r) :
    coordinatorBasePay b r ≤ (b + r) * 100000 := by
  unfold coordinatorBasePay scaled Cents at *; omega

/-! ## Art. 24 — substitution -/

/-- Source: DL 215/2012 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Substitution allowed on absence or impediment expected to last more than 60 days, or on vacancy; n.º 2: the substitute meets the legal requirements of the post. -/
def substitutionAllowed (absenceOrImpediment : Bool) (expectedDays : Nat) (vacancy meetsRequirements : Bool) : Bool :=
  meetsRequirements && ((absenceOrImpediment && decide (60 < expectedDays)) || vacancy)

/-- Source: DL 215/2012 [decreto] art. 24 n.º 3 (vigor 1900-01-01) and art. 24 n.º 4 (vigor 1900-01-01). Substitution ends when the holder returns, 90 days after the vacancy unless steps to appoint a new holder are under way, or at any time by decision or granted request. -/
def substitutionEnded (holderReturned vacancy : Bool) (daysSinceVacancy : Nat) (diligences decisionOrRequest : Bool) : Bool :=
  holderReturned || decisionOrRequest || (vacancy && decide (90 ≤ daysSinceVacancy) && !diligences)

theorem substitution_no_cap_with_diligences (d : Nat) :
    substitutionEnded false true d true false = false := by simp [substitutionEnded]

/-! ## Art. 26-A / 26-B — risk supplements -/

inductive ManagerPost | superior1 | superior2 | intermedia1 | intermedia2 | intermedia3 deriving DecidableEq, Repr

/-- Source: DL 215/2012 [decreto] art. 26-A n.º 2 (vigor 2025-07-01). Monthly risk supplement (paid in 12 months) for managers: 875,00 € for direção superior 1.º grau, then 90 %, 70 %, 60 %, 50 % of it. Cents, before the annual update of n.º 3. -/
def managerSupplement : ManagerPost → Cents
  | .superior1 => 87500
  | .superior2 => 87500 * 90 / 100
  | .intermedia1 => 87500 * 70 / 100
  | .intermedia2 => 87500 * 60 / 100
  | .intermedia3 => 87500 * 50 / 100

/-- The percentages of 875 € are exact in cents (no rounding hidden by the division). -/
theorem manager_supplement_values :
    managerSupplement .superior2 = 78750 ∧ managerSupplement .intermedia1 = 61250 ∧
    managerSupplement .intermedia2 = 52500 ∧ managerSupplement .intermedia3 = 43750 ∧
    87500 * 90 % 100 = 0 ∧ 87500 * 70 % 100 = 0 ∧ 87500 * 60 % 100 = 0 ∧ 87500 * 50 % 100 = 0 := by decide

/-- Source: DL 215/2012 [decreto] art. 26-A n.º 1 (vigor 2025-07-01). Annual amount: the supplement is paid in 12 months. -/
def managerSupplementAnnual (p : ManagerPost) : Cents := 12 * managerSupplement p

inductive WorkerCareer | especial | tecnicoSuperior | assistenteTecnico | assistenteOperacional | guardaPrisional
  deriving DecidableEq, Repr

/-- Source: DL 215/2012 [decreto] art. 26-B n.º 2 (vigor 2026-09-21), art. 26-B n.º 3 (vigor 2026-09-21) and art. 26-B n.º 6 (vigor 2026-09-21). Monthly risk supplement (12 months) for workers: special careers 225 €, técnico superior 200 €, assistente técnico 140 €, assistente operacional 120 €; prison guards excluded (own diploma). -/
def workerSupplement : WorkerCareer → Option Cents
  | .especial => some 22500
  | .tecnicoSuperior => some 20000
  | .assistenteTecnico => some 14000
  | .assistenteOperacional => some 12000
  | .guardaPrisional => none

/-- Source: DL 215/2012 [decreto] art. 26-A n.º 4 (vigor 2025-07-01) and art. 26-B n.º 5 (vigor 2026-09-21). Grandfathering: a holder who received a larger risk supplement keeps the difference as an additional while in the same functions, so the total is the larger of the two. -/
def grandfatheredSupplement (newAmount oldAmount : Cents) (sameFunctions : Bool) : Cents :=
  if sameFunctions && decide (newAmount < oldAmount) then newAmount + (oldAmount - newAmount) else newAmount

theorem grandfathered_is_max (n o : Cents) : grandfatheredSupplement n o true = max n o := by
  unfold grandfatheredSupplement Cents at *
  by_cases h : n < o <;> simp [h] <;> omega

/-- Every manager's supplement exceeds every worker's supplement (lowest manager 437,50 € > 225 €). -/
theorem managers_above_workers (p : ManagerPost) (w : WorkerCareer) (a : Cents) (h : workerSupplement w = some a) :
    a < managerSupplement p := by
  cases w <;> simp only [workerSupplement, Option.some.injEq, reduceCtorEq] at h <;> subst h <;>
    cases p <;> decide

/-! ## Art. 29 — revenue -/

/-- Source: DL 215/2012 [decreto] art. 29 n.º 2 c) (vigor 2025-03-11). The percentage on prison-labour pay fixed by despacho may not exceed the TSU rate (parameter). -/
def prisonLabourPctValid (pct tsuRate : Rate) : Bool := decide (0 ≤ pct ∧ pct ≤ tsuRate)

/-- Source: DL 215/2012 [decreto] art. 29 n.º 2 j) (vigor 2025-03-11). 20 % of the revenue from assets forfeited to the State (computed under DL 15/93 art. 39 n.º 1 c), not encoded here). Exact, in 10⁻⁵ cent. -/
def forfeitedAssetsShare (value : Cents) : Int := scaled value 20000

/-- Source: DL 215/2012 [decreto] art. 29 n.º 2 k) (vigor 2025-03-11). 50 % of the values and sale proceeds of objects seized in criminal proceedings not covered by alínea j). Exact, in 10⁻⁵ cent. -/
def seizedObjectsShare (value : Cents) : Int := scaled value 50000

/-! ## Art. 37 — final rules -/

/-- Source: DL 215/2012 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Service as prison director counts for career promotion when rendered after the entry into force of DL 351/99 (parameter `start`) and up to 31 December 2010. -/
def serviceDayCounts (start day : Date) : Bool :=
  decide (start < day) && decide (day ≤ ⟨2010, 12, 31⟩)

/-- Source: DL 215/2012 [decreto] art. 37 n.º 5 (vigor 1900-01-01). While the PAEF is in force, applying art. 37 may not raise the pay actually paid above the pay at the entry into force of the decree-law. -/
def paefCompliant (duringPAEF : Bool) (payAtEntry payNow : Cents) : Bool :=
  !duringPAEF || decide (payNow ≤ payAtEntry)

end Law.Acts.DL_215_2012.P007
