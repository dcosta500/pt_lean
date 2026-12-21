import Law.Common

/-!
# Lei 23/2011 (Estatuto dos Funcionários Parlamentares, anexo), batch 013

## Articles formalized
* 6.º: accumulation of parliamentary functions with other public functions (unpaid + manifest public interest;
  paid only in the cases a)-d), teaching / research overlapping at most one third of the main schedule).
* 10.º: prohibitions a)-c), extension of the interest to relatives (spouse not separated, ascendants and
  descendants in any degree, collaterals up to the 2.º grau, partner under CC art. 2020) and to companies with
  a holding of at least 10 %; duty to report beforehand.
* 14.º: cedência de interesse público: grounds, consents and authorisations, 30-day notice of termination,
  maximum duration (legislatura, or the comissão de serviço for dirigentes), default paying entity.
* 15.º-B: mobilidade intercarreiras: preconditions, 9-month experimental period for consolidation, temporary
  mobility only for projects under one year and never consolidated.
* 21.º, 22.º: categories and number of remuneratory positions (10 base / 5 superior); at least three posts of
  encarregado; eligibility for the superior category (6.ª posição, 10 years, positive appraisal).
* 27.º: encarregado operacional parlamentar: 3-year comissão, eligibility (5 years positive appraisal), pay
  position (3.ª posição of the principal category, or the next one).
* 30.º: 9 points per three-year period of dirigente functions, fed into the 6-point rule of art. 29.º n.º 1.
* 36.º: internal quota (≤ 25 %, rounding half up, at least two posts unless during the reserve period,
  minimum final mark 14).
* 38.º n.º 2: audiência dos interessados of 5 days unless the regulation fixes a longer one.
* 39.º, 40.º, 43.º, 44.º, 45.º: estágio probatório: 12 months (6 + 6), extension by absences and leave, pass mark
  15/20, 15-day notice of denúncia, 30 / 15-day periods for fixed-term contracts, dispensation (except the initial
  phase) after 3 years with at least Bom.
* 56.º, 57.º, 58.º, 60.º, 63.º: vacation: entitlement in the hiring year (2 days per month after 6 months, max 20),
  30-day yearly ceiling, carry-over to 30 June; age table + 1 day per 10 years of service; short fixed-term
  contracts; split leave with a block of at least 11 working days, map by 15 April displayed until 31 October;
  pay on termination.
* 66.º-69.º: absences: aggregation of partial absences (shortest full day), justified absences and their
  numeric limits, bereavement leave (20 / 5 / 2 working days), absences charged to vacation (2 per month, 14 per
  year, 24 hours notice).

## Modelling choices and readings
* Judgment facts («manifesto interesse público», «casos devidamente fundamentados», «prejuízo grave»,
  «motivo atendível», …) are `Bool` inputs.
* Remuneratory positions are `Nat` (1-based). A position outside the category's range is `none`.
* 36 n.º 1-2: the quota is `round_half_up(posts × 25 %)` = `(25 × posts + 50) / 100`.
* 39 n.º 5: the experimental period in days is `contractual days + absence days + leave days`.
* 57 n.º 1: age bands read as `< 39 → 25`, `39..48 → 26`, `49..58 → 27`, `≥ 59 → 28` («até completar»
  = before turning that age); the age is the one completed by 31 December (n.º 2), an input.
* 63 n.º 1: «proporcional» is kept exact as `annualDays × monthsServed / 12` in a rational form
  (numerator over 12), never rounded.
* 27 n.º 3-4: the 3.ª posição is the one of the category «assistente operacional parlamentar principal»; n.º 4
  can only be satisfied by someone whose category of origin is the principal one (only there is the «posição
  referida no número anterior» a position of the category of origin). A base assistant at any position is paid
  by the 3.ª posição of the principal category (`encarregadoPayPosition`).

## Findings
* 27 n.º 4 / 21 n.º 2 (`encarregado_top_principal_no_position`): depends on the reading. An
  encarregado who is already at the 3.ª position of the principal category or above «é remunerado
  pela posição remuneratória imediatamente seguinte», but «às categorias superiores correspondem 5
  posições remuneratórias».
  - To the letter, an assistente operacional parlamentar principal on the 5.ª (last) position who is
    appointed encarregado has no next position, so n.º 4 orders pay by a position that does not
    exist. Art. 29 n.º 4 (conversion of points into vacation) covers only the progression right, not
    this pay rule.
  - n.º 4 means the next position if there is one: the encarregado stays on the 5.ª. No defect. No
    theorem encodes this reading.
  - On neither reading is the encarregado left without pay: LTFP (Lei 35/2014) art. 154 n.º 1,
    applied through art. 88 n.º 2, lets who serves in comissão de serviço choose «a remuneração base
    devida na situação jurídico-funcional de origem».

## Notes (not findings)
* `quota_rounding_exceeds_cap`: with two posts the half-up rounding of 36 n.º 2 gives one reserved post, i.e.
  50 % > 25 %; n.º 2 states this rounding expressly, so it is a deliberate choice.
* `vacation_hiring_year_cap_reached_at_ten_months`: 2 days × months reaches the 20-day ceiling at 10 months.
* `one_commission_one_step`: one three-year dirigente period (9 points) gives exactly one position change under
  art. 29 n.º 1 and leaves 3 points; two periods give three changes.
* 22 n.º 2 speaks of the «categoria de encarregado operacional parlamentar da carreira de assistente operacional
  parlamentar», while art. 21 n.º 1 c) lists only two categories for that career and art. 27 n.º 1 treats
  encarregado as a comissão de serviço. Terminology slip; it does not change any computed rule.
* 21 n.º 1 says the careers «desenvolvem-se por duas categorias» and the alíneas name two per career: consistent.
* 15-B n.º 2 (9 months) and 39 n.º 3 (12 months) are different experimental periods (mobility vs. recruitment).
* 56 n.º 4 / n.º 5: the 30-day ceiling does not destroy days; the excess carries to the next year on request
  (`vacationUsableThisYear` + `vacationCarriedOver`).

## Left out
The functional contents of 27 n.º 2, the evaluation criteria of 40 n.º 3, and the regulations to which 15-B, 38 and
29 n.º 4 remit.
-/

namespace Law.Acts.Lei_23_2011.P013

open Law

/-! ## Article 6.º — accumulation with other public functions -/

/-- Cases in which paid public functions may be accumulated (art. 6 n.º 2 a)-d)). -/
inductive PaidCase where
  | inerencia
  | representacao
  | docenciaOuInvestigacao
  | conferencias
  deriving DecidableEq, Repr

/-- Facts about a requested accumulation. -/
structure AccumulationRequest where
  remunerated : Bool
  manifestPublicInterest : Bool
  /-- the case under art. 6 n.º 2, if any -/
  paidCase : Option PaidCase
  /-- full weekly working time still fulfilled (n.º 2 c)) -/
  fullWeeklyTimeKept : Bool
  /-- minutes of the other activity overlapping the main schedule (weekly) -/
  overlapMinutes : Nat
  /-- minutes of the main schedule (weekly) -/
  mainScheduleMinutes : Nat

/-- Source: Lei 23/2011 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Unpaid accumulation needs manifest public interest;
Source: Lei 23/2011 [anexo] art. 6 n.º 2 (vigor 1900-01-01). paid accumulation needs it and one of the cases a)-d),
teaching / research only if the full weekly time is kept and the overlap is at most one third of the main schedule. -/
def accumulationAllowed (r : AccumulationRequest) : Bool :=
  r.manifestPublicInterest &&
  (if !r.remunerated then true
   else match r.paidCase with
     | none => false
     | some .docenciaOuInvestigacao =>
        r.fullWeeklyTimeKept && decide (3 * r.overlapMinutes ≤ r.mainScheduleMinutes)
     | some _ => true)

/-- Without manifest public interest no accumulation is ever allowed. -/
theorem accumulation_needs_interest (r : AccumulationRequest) (h : r.manifestPublicInterest = false) :
    accumulationAllowed r = false := by
  simp [accumulationAllowed, h]

/-- Teaching that overlaps more than one third of the main schedule is excluded. -/
theorem teaching_overlap_over_third_excluded (r : AccumulationRequest) (hr : r.remunerated = true)
    (hc : r.paidCase = some .docenciaOuInvestigacao) (ho : r.mainScheduleMinutes < 3 * r.overlapMinutes) :
    accumulationAllowed r = false := by
  simp [accumulationAllowed, hr, hc]
  intro _ _; omega

/-! ## Article 10.º — interest in the procedure -/

/-- Relation of a person to the parliamentary official (art. 10 n.º 2 a)). -/
inductive Relation where
  | spouse (separatedPersonsAndGoods : Bool)
  | ascendant (degree : Nat)
  | descendant (degree : Nat)
  | collateral (degree : Nat)
  /-- lives with the official in the conditions of CC art. 2020 -/
  | partnerArt2020
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 10 n.º 2 a) (vigor 1900-01-01). Persons whose interest is equated to the
official's: non-separated spouse, ascendants and descendants in any degree, collaterals up to the 2.º grau,
partner under CC art. 2020. -/
def relatedPerson : Relation → Bool
  | .spouse sep => !sep
  | .ascendant _ => true
  | .descendant _ => true
  | .collateral g => decide (g ≤ 2)
  | .partnerArt2020 => true
  | .other => false

/-- Holding in a company, in milli-percent (`Rate`), by the official alone or with related persons. -/
structure CompanyHolding where
  /-- direct or indirect holding of the official together with the persons of n.º 2 a) -/
  jointHolding : Rate

/-- Source: Lei 23/2011 [anexo] art. 10 n.º 2 b) (vigor 1900-01-01). A company's interest is equated when the joint
holding is not below 10 %. -/
def companyEquated (c : CompanyHolding) : Bool := decide (10000 ≤ c.jointHolding)

/-- Conduct facts of art. 10 n.º 1. -/
structure Conduct where
  /-- services to third parties on projects / applications to be decided by AR organs -/
  servicesOnARMatters : Bool
  /-- personal and undue benefit from acts or contracts in whose formation he took part -/
  undueBenefitOwnProcedure : Bool
  /-- mandato judicial in a civil action against the AR -/
  judicialMandateAgainstAR : Bool

/-- Source: Lei 23/2011 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The conduct is prohibited if any alínea a)-c)
applies. -/
def conductProhibited (c : Conduct) : Bool :=
  c.servicesOnARMatters || c.undueBenefitOwnProcedure || c.judicialMandateAgainstAR

/-- Source: Lei 23/2011 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The official must report to the hierarchical
superior, before the decision / act / contract, any equated interest (related person or company of n.º 2). -/
def mustReport (rel : Option Relation) (company : Option CompanyHolding) : Bool :=
  (match rel with | some r => relatedPerson r | none => false) ||
  (match company with | some c => companyEquated c | none => false)

/-- Source: Lei 23/2011 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The report is timely only if made before the
decision (day numbers). -/
def reportTimely (reportDay decisionDay : Nat) : Bool := decide (reportDay < decisionDay)

/-- A third-degree collateral (e.g. uncle / nephew) is outside the circle; a sibling is inside. -/
theorem collateral_boundary : relatedPerson (.collateral 2) = true ∧ relatedPerson (.collateral 3) = false := by
  decide

/-! ## Article 14.º — cedência de interesse público -/

/-- Direction of the cedência. -/
inductive CedenciaDirection where
  /-- an outside worker comes to the AR -/
  | intoAR
  /-- a parliamentary official goes to another entity -/
  | outOfAR
  deriving DecidableEq, Repr

/-- Facts about a proposed cedência. -/
structure Cedencia where
  dir : CedenciaDirection
  dulyGrounded : Bool
  /-- (into AR) no other form of recruitment is possible -/
  noOtherRecruitment : Bool
  /-- (out of AR) exceptional case and the service needs permit it -/
  exceptionalAndServicePermits : Bool
  hostAgrees : Bool
  officialAgrees : Bool
  /-- favourable opinion of the Conselho de Administração -/
  caFavourable : Bool
  /-- (out) decided by the secretário-geral; (into) authorised by the PAR on proposal of the SG -/
  competentDecision : Bool

/-- Source: Lei 23/2011 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Into the AR: duly grounded and no other recruitment
possible; n.º 6: prior authorisation of the PAR on proposal of the SG with CA favourable opinion; n.º 7: the consent
of the entity of origin is not needed.
Source: Lei 23/2011 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Out of the AR: exceptional, duly grounded, service needs
permit, consent of the host entity and of the official; n.º 5: decided by the SG with CA favourable opinion. -/
def cedenciaLawful (c : Cedencia) : Bool :=
  match c.dir with
  | .intoAR => c.dulyGrounded && c.noOtherRecruitment && c.caFavourable && c.competentDecision
  | .outOfAR => c.dulyGrounded && c.exceptionalAndServicePermits && c.hostAgrees && c.officialAgrees &&
      c.caFavourable && c.competentDecision

/-- Source: Lei 23/2011 [anexo] art. 14 n.º 10 (vigor 1900-01-01). Either party may terminate with 30 days' notice:
the earliest end day for a notice given on day `d`. -/
def cedenciaEarliestEnd (noticeDay : Nat) : Nat := noticeDay + 30

/-- Source: Lei 23/2011 [anexo] art. 14 n.º 12 (vigor 1900-01-01). Maximum duration of a cedência into the AR (in
days): the rest of the legislatura, or the comissão de serviço for a dirigente post. -/
def cedenciaMaxEnd (forDirigente : Bool) (legislaturaEnd comissaoEnd : Nat) : Nat :=
  if forDirigente then comissaoEnd else legislaturaEnd

/-- Who pays during a cedência. -/
inductive Payer where
  | host
  | origin
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 14 n.º 14 (vigor 1900-01-01). Save different agreement, the host entity pays. -/
def cedenciaPayer (agreed : Option Payer) : Payer := agreed.getD .host

/-- Source: Lei 23/2011 [anexo] art. 14 n.º 8 (vigor 1900-01-01). Conduct indicating a disciplinary infraction ends
the cedência into the AR. -/
def cedenciaCeasesForDiscipline (indiciaInfracao : Bool) : Bool := indiciaInfracao

/-- The consent of the entity of origin is not an element of a cedência into the AR (n.º 7). -/
theorem into_AR_no_origin_consent (c : Cedencia) (h : c.dir = .intoAR) (b : Bool) :
    cedenciaLawful { c with hostAgrees := b, officialAgrees := b } = cedenciaLawful c := by
  simp [cedenciaLawful, h]

/-! ## Article 15.º-B — mobilidade intercarreiras -/

/-- Facts about an inter-career mobility. -/
structure Mobility where
  adequateQualification : Bool
  postInStaffMap : Bool
  /-- prior competition with methods a) and e) of art. 35 n.º 1 -/
  priorCompetition : Bool
  /-- temporary mobility (n.º 3) -/
  temporary : Bool
  /-- (temporary) project duration in days -/
  projectDays : Nat
  /-- (temporary) summary selection among all qualified officials -/
  summarySelection : Bool

/-- Source: Lei 23/2011 [anexo] art. 15-B n.º 1 (vigor 2026-01-01). Ordinary mobility: qualification, post in the
staff map, prior competition; n.º 3: temporary mobility only for a project under one year with summary selection. -/
def mobilityAllowed (m : Mobility) (exceptional : Bool) : Bool :=
  if m.temporary then exceptional && decide (m.projectDays < 365) && m.summarySelection
  else m.adequateQualification && m.postInStaffMap && m.priorCompetition

/-- Source: Lei 23/2011 [anexo] art. 15-B n.º 2 (vigor 2026-01-01). Consolidation after a successful 9-month
experimental period; n.º 4: temporary mobility never consolidates. -/
def mobilityConsolidates (m : Mobility) (monthsCompleted : Nat) (success : Bool) : Bool :=
  !m.temporary && decide (9 ≤ monthsCompleted) && success

theorem temporary_never_consolidates (m : Mobility) (h : m.temporary = true) (k : Nat) (s : Bool) :
    mobilityConsolidates m k s = false := by
  simp [mobilityConsolidates, h]

/-! ## Articles 21.º and 22.º — careers and access to superior categories -/

/-- Category level inside a parliamentary career. -/
inductive Level where
  | base
  | superior
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 21 n.º 2 (vigor 2026-01-01). 10 positions in base categories, 5 in superior. -/
def positionsIn : Level → Nat
  | .base => 10
  | .superior => 5

/-- A position exists in a category iff `1 ≤ p ≤ positionsIn`. -/
def positionExists (l : Level) (p : Nat) : Bool := decide (1 ≤ p ∧ p ≤ positionsIn l)

/-- Source: Lei 23/2011 [anexo] art. 22 n.º 2 (vigor 2026-01-01). The number of encarregado posts in the staff map
may not be below three. -/
def encarregadoPostsValid (posts : Nat) : Bool := decide (3 ≤ posts)

/-- A candidate for a superior category. -/
structure SuperiorCandidate where
  /-- position in the lower (base) category of the same career -/
  position : Nat
  yearsInCareer : Nat
  positiveAppraisalAR : Bool

/-- Source: Lei 23/2011 [anexo] art. 22 n.º 4 (vigor 2026-01-01). At least the 6.ª posição of the lower category,
at least 10 years in the career, positive appraisal in the AR. -/
def eligibleSuperior (c : SuperiorCandidate) : Bool :=
  decide (6 ≤ c.position) && decide (10 ≤ c.yearsInCareer) && c.positiveAppraisalAR

/-- Eligible positions are 6..10: five of the ten base positions. -/
theorem eligible_positions_count :
    ((List.range 11).filter (fun p => positionExists .base p &&
      eligibleSuperior ⟨p, 10, true⟩)).length = 5 := by decide

/-! ## Article 27.º — encarregado operacional parlamentar -/

/-- Category of origin within the career of assistente operacional parlamentar. -/
inductive AOPCategory where
  | base
  | principal
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 27 n.º 1 (vigor 2026-01-01). Appointment in comissão de serviço for three years,
renewable, among assistentes operacionais parlamentares with positive appraisal in the AR in the last five years
(`yearsPositive` = consecutive most recent years with positive appraisal). -/
def encarregadoEligible (yearsPositive : Nat) : Bool := decide (5 ≤ yearsPositive)

/-- Source: Lei 23/2011 [anexo] art. 27 n.º 1 (vigor 2026-01-01). Length of each comissão in years. -/
def encarregadoTermYears : Nat := 3

/-- Source: Lei 23/2011 [anexo] art. 27 n.º 3 (vigor 2026-01-01). Paid by the 3.ª posição of the principal category;
n.º 4: if already at that position or above in the category of origin, by the next position (of that category).
Returns the position of the principal category, or `none` when it does not exist (art. 21 n.º 2: 5 positions). -/
def encarregadoPayPosition (origin : AOPCategory) (pos : Nat) : Option Nat :=
  match origin with
  | .base => some 3
  | .principal =>
    let p := if 3 ≤ pos then pos + 1 else 3
    if positionExists .superior p then some p else none

/-- Finding that depends on the reading: to the letter, a principal at the last (5.ª) position has
no «posição remuneratória imediatamente seguinte». If art. 27 n.º 4 means the next position if there
is one, there is no defect. -/
theorem encarregado_top_principal_no_position : encarregadoPayPosition .principal 5 = none := by decide

/-- The pay position is always strictly above the origin position for principals at or above the 3.ª, and
defined for positions 1..4. -/
theorem encarregado_principal_defined (pos : Nat) (h : pos ≤ 4) :
    ∃ q, encarregadoPayPosition .principal pos = some q ∧ 3 ≤ q ∧ (3 ≤ pos → q = pos + 1) := by
  by_cases h3 : 3 ≤ pos
  · refine ⟨pos + 1, ?_, by omega, fun _ => rfl⟩
    simp [encarregadoPayPosition, positionExists, positionsIn, h3]; omega
  · refine ⟨3, ?_, by omega, fun h' => absurd h' h3⟩
    simp [encarregadoPayPosition, positionExists, positionsIn, h3]

/-! ## Article 30.º — dirigentes -/

/-- Source: Lei 23/2011 [anexo] art. 30 n.º 1 (vigor 2026-01-01). Nine points per complete three-year period of
continued dirigente functions (comissão, substituição or gestão corrente). -/
def dirigentePoints (years : Nat) : Nat := 9 * (years / 3)

/-- Source: Lei 23/2011 [anexo] art. 29 n.º 1 (vigor 2026-01-01). Mandatory change to the next position for every
six points accumulated since the last change (used by art. 30 n.º 2). Returns (changes, leftover points). -/
def positionChanges (points : Nat) : Nat × Nat := (points / 6, points % 6)

/-- Source: Lei 23/2011 [anexo] art. 30 n.º 2 (vigor 2026-01-01). Progression per art. 29 n.º 1, the changes being made
at the end of each comissão: points carried plus 9 for the comissão just ended. -/
def dirigenteChangesAtEnd (carried : Nat) : Nat × Nat := positionChanges (carried + 9)

theorem one_commission_one_step :
    dirigenteChangesAtEnd 0 = (1, 3) ∧ dirigenteChangesAtEnd 3 = (2, 0) ∧
    positionChanges (dirigentePoints 6) = (3, 0) := by decide

/-! ## Article 36.º — internal quota -/

/-- Source: Lei 23/2011 [anexo] art. 36 n.º 1 (vigor 2026-01-01). Quota ≤ 25 % of the posts; n.º 2: a fraction of
0,5 or more rounds up to the next integer (so: round half up). -/
def maxReservedPosts (posts : Nat) : Nat := (25 * posts + 50) / 100

/-- Source: Lei 23/2011 [anexo] art. 36 n.º 1 (vigor 2026-01-01). The quota may be authorised in a procedure for at
least two entry-category posts; n.º 4: during the reserve period, regardless of the number of posts. -/
def quotaAvailable (posts : Nat) (entryCategory duringReservePeriod : Bool) : Bool :=
  entryCategory && (decide (2 ≤ posts) || duringReservePeriod)

/-- Source: Lei 23/2011 [anexo] art. 36 n.º 3 (vigor 2026-01-01). A candidate with final mark below 14 cannot benefit. -/
def quotaBeneficiary (isOfficial approved : Bool) (finalMark : Nat) : Bool :=
  isOfficial && approved && decide (14 ≤ finalMark)

/-- Two posts: the rounding of n.º 2 reserves one, i.e. 50 %. -/
theorem quota_rounding_exceeds_cap : maxReservedPosts 2 = 1 ∧ 100 * maxReservedPosts 2 > 25 * 2 := by decide

/-- The rounded quota never exceeds the exact 25 % by half a post or more. -/
theorem quota_rounding_bound (n : Nat) : 100 * maxReservedPosts n ≤ 25 * n + 50 := by
  unfold maxReservedPosts; omega

/-! ## Article 38.º — audiência -/

/-- Source: Lei 23/2011 [anexo] art. 38 n.º 2 (vigor 2026-01-01). Five days, unless the regulation sets a longer one. -/
def audienciaDays (regulation : Option Nat) : Nat :=
  match regulation with
  | some r => max 5 r
  | none => 5

theorem audiencia_at_least_five (r : Option Nat) : 5 ≤ audienciaDays r := by
  cases r <;> simp [audienciaDays]; omega

/-! ## Articles 39.º-45.º — estágio probatório -/

/-- Source: Lei 23/2011 [anexo] art. 39 n.º 3 (vigor 2026-01-01). Duration in months; n.º 4: 6 + 6 months phases. -/
def experimentalMonths : Nat := 12
/-- Source: Lei 23/2011 [anexo] art. 39 n.º 4 a) (vigor 2026-01-01). Initial theoretical-practical phase (months). -/
def initialPhaseMonths : Nat := 6
/-- Source: Lei 23/2011 [anexo] art. 39 n.º 4 b) (vigor 2026-01-01). Second practical phase (months). -/
def secondPhaseMonths : Nat := 6

theorem phases_sum : initialPhaseMonths + secondPhaseMonths = experimentalMonths := rfl

/-- Source: Lei 23/2011 [anexo] art. 39 n.º 5 (vigor 2026-01-01). The period runs from the contractual start date and
is extended by the days of absence (even justified) and leave. Returns the last day number. -/
def experimentalEnd (startDay baseDays absenceDays leaveDays : Nat) : Nat :=
  startDay + baseDays + absenceDays + leaveDays

/-- Source: Lei 23/2011 [anexo] art. 40 n.º 4 (vigor 1900-01-01). Final evaluation on 0-20; success iff ≥ 15. -/
def internshipPassed (mark : Nat) : Bool := decide (mark ≤ 20) && decide (15 ≤ mark)

/-- Source: Lei 23/2011 [anexo] art. 43 (vigor 1900-01-01). The trainee may denounce with notice of at least 15 days,
no just cause, no compensation: earliest end for a notice on day `d`. -/
def denunciaEarliestEnd (noticeDay : Nat) : Nat := noticeDay + 15

/-- Source: Lei 23/2011 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Experimental period of fixed-term contracts:
a) 30 days if the contract lasts more than six months; b) 15 days for a termo certo of at most six months or a
termo incerto expected not to exceed that limit. `overSixMonths` is the (expected) duration test. -/
def fixedTermExperimentalDays (overSixMonths : Bool) : Nat := if overSixMonths then 30 else 15

/-- Source: Lei 23/2011 [anexo] art. 45 n.º 1 (vigor 2026-01-01). Dispensation of the experimental period, except the
initial phase of art. 39 n.º 4 a): SG decision on proposal of the orientador and request of the interested person,
with at least three years of corresponding functions in the AR and appraisal not below Bom. -/
def dispensationAllowed (proposal request : Bool) (yearsFunctions : Nat) (atLeastBom : Bool) : Bool :=
  proposal && request && decide (3 ≤ yearsFunctions) && atLeastBom

/-- Source: Lei 23/2011 [anexo] art. 45 n.º 1 (vigor 2026-01-01). Months that remain mandatory: the initial phase
always; the rest only without dispensation. -/
def mandatoryMonths (dispensed : Bool) : Nat :=
  if dispensed then initialPhaseMonths else experimentalMonths

theorem dispensation_keeps_initial_phase (d : Bool) : initialPhaseMonths ≤ mandatoryMonths d := by
  cases d <;> decide

/-! ## Articles 56.º-63.º — vacation -/

/-- Source: Lei 23/2011 [anexo] art. 56 n.º 2 (vigor 2026-01-01). Hiring year: after six complete months, 2 working
days per month of contract, max 20. -/
def hiringYearVacation (completeMonths : Nat) : Nat :=
  if 6 ≤ completeMonths then min 20 (2 * completeMonths) else 0

/-- Source: Lei 23/2011 [anexo] art. 56 n.º 4 (vigor 2026-01-01). No more than 30 working days in the same year
under n.ºs 2-3. -/
def vacationUsableThisYear (entitled : Nat) : Nat := min 30 entitled

/-- Source: Lei 23/2011 [anexo] art. 56 n.º 5 (vigor 2026-01-01). The excess is not lost but carried to the next
year on request. -/
def vacationCarriedOver (entitled : Nat) (requested : Bool) : Nat :=
  if requested then entitled - 30 else 0

theorem vacation_no_loss (e : Nat) : vacationUsableThisYear e + vacationCarriedOver e true = e := by
  simp [vacationUsableThisYear, vacationCarriedOver]; omega

theorem vacation_hiring_year_cap_reached_at_ten_months (m : Nat) (h : 10 ≤ m) : hiringYearVacation m = 20 := by
  unfold hiringYearVacation
  rw [if_pos (by omega)]; omega

/-- Source: Lei 23/2011 [anexo] art. 56 n.º 3 (vigor 2026-01-01). Days not enjoyed by year end can be used until
30 June of the following year (`year` is the hiring year). -/
def carryOverDeadline (year : Nat) : Date := ⟨year + 1, 6, 30⟩

/-- Source: Lei 23/2011 [anexo] art. 56 n.º 6 (vigor 2026-01-01). N.ºs 2-5 do not apply to officials entering a
higher career, who keep the vacation right acquired. -/
def hiringYearRulesApply (enteringHigherCareer : Bool) : Bool := !enteringHigherCareer

/-- Source: Lei 23/2011 [anexo] art. 57 n.º 1 (vigor 1900-01-01). Base days by age completed by 31 December (n.º 2). -/
def baseVacationDays (age : Nat) : Nat :=
  if age < 39 then 25 else if age < 49 then 26 else if age < 59 then 27 else 28

/-- Source: Lei 23/2011 [anexo] art. 57 n.º 3 (vigor 1900-01-01). One extra working day per 10 years of effective
public service. -/
def annualVacationDays (age yearsService : Nat) : Nat := baseVacationDays age + yearsService / 10

theorem vacation_monotone (a b s t : Nat) (hab : a ≤ b) (hst : s ≤ t) :
    annualVacationDays a s ≤ annualVacationDays b t := by
  have : s / 10 ≤ t / 10 := Nat.div_le_div_right hst
  simp only [annualVacationDays, baseVacationDays]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: Lei 23/2011 [anexo] art. 57 n.º 4 (vigor 1900-01-01). Working days are Monday-Friday except holidays;
vacation cannot start on a weekly rest day. -/
def vacationStartValid (d : Date) (isHoliday : Bool) : Bool := decide (d.weekday < 5) && !isHoliday

/-- Source: Lei 23/2011 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Fixed-term contract shorter than six months: 2
working days per complete month; n.º 3: a complete month counts all days (consecutive or not) worked, taken here as
30 worked days per month. -/
def shortTermVacation (totalContractMonths daysWorked : Nat) : Option Nat :=
  if totalContractMonths < 6 then some (2 * (daysWorked / 30)) else none

/-- Source: Lei 23/2011 [anexo] art. 60 n.º 5 (vigor 1900-01-01). Split vacation (by agreement) needs one period of at
least 11 consecutive working days. -/
def splitValid (agreed : Bool) (periods : List Nat) : Bool :=
  match periods with
  | [_] => true
  | ps => agreed && ps.any (fun p => decide (11 ≤ p))

/-- Source: Lei 23/2011 [anexo] art. 60 n.º 6 (vigor 1900-01-01). The vacation map is prepared by 15 April and
displayed from then until 31 October. -/
def vacationMapOnTime (year : Nat) (prepared : Date) : Bool := decide (prepared ≤ ⟨year, 4, 15⟩)

/-- Source: Lei 23/2011 [anexo] art. 60 n.º 6 (vigor 1900-01-01). Last day of display of the vacation map. -/
def vacationMapDisplayEnd (year : Nat) : Date := ⟨year, 10, 31⟩

/-- Source: Lei 23/2011 [anexo] art. 63 n.º 1 (vigor 1900-01-01). On termination: vacation (and subsidy)
proportional to the time served in the year; n.º 2: plus the period vested at the start of the year and not
enjoyed; n.º 3-4: for art. 58 contracts under 12 months (or ending in the year after recruitment) the total may not
exceed the period proportional to the contract duration. Result in vacation days × 12 (exact, no rounding). -/
def terminationVacationTimes12 (annualDays monthsServedThisYear vestedUnused : Nat)
    (cappedContract : Bool) (contractMonths : Nat) : Nat :=
  let total := annualDays * monthsServedThisYear + 12 * vestedUnused
  if cappedContract then min (annualDays * contractMonths) total else total

theorem termination_cap (a m v c : Nat) :
    terminationVacationTimes12 a m v true c ≤ a * c := by
  simp [terminationVacationTimes12]; omega

/-! ## Articles 66.º-69.º — absences -/

/-- Source: Lei 23/2011 [anexo] art. 66 n.º 2 (vigor 1900-01-01). Partial absences are summed to whole days of
absence; n.º 3: with non-uniform daily periods, the shortest complete day is the divisor. `dailyMinutes` must be
non-empty. -/
def absenceDays (partialMinutes : List Nat) (dailyMinutes : List Nat) : Nat :=
  let divisor := dailyMinutes.foldl min (dailyMinutes.headD 1)
  partialMinutes.foldl (· + ·) 0 / max 1 divisor

theorem absence_shortest_day : absenceDays [240, 240, 120] [420, 480, 360] = 1 := by decide

/-- Grounds of justified absence (art. 67 n.º 2 a)-p)). -/
inductive Ground where
  | casamento | falecimento | provas | impossibilidade | assistenciaFamilia | consultas | isolamento
  | escolaMenor | sangue | selecao | contaFerias | representacao | campanha | bolseiro | perdaRemuneracao
  deriving DecidableEq, Repr

/-- Usage facts of an absence. -/
structure AbsenceUse where
  ground : Ground
  /-- consecutive days used (casamento) -/
  days : Nat := 0
  /-- hours used (escola) -/
  hours : Nat := 0
  /-- previous uses in the same quarter (escola) -/
  usesThisQuarter : Nat := 0
  /-- days already used with loss of pay this civil year -/
  unpaidDaysThisYear : Nat := 0
  /-- days of bereavement allowed by art. 68 -/
  bereavementAllowed : Nat := 0

/-- Source: Lei 23/2011 [anexo] art. 67 n.º 2 (vigor 2026-01-01). Numeric limits of the justified grounds:
a) 15 consecutive days for marriage; b) per art. 68; h) at most 4 hours once per quarter; p) at most 6 days per
civil year with loss of pay; n.º 4: anything outside n.ºs 2-3 is unjustified. -/
def absenceJustified (u : AbsenceUse) : Bool :=
  match u.ground with
  | .casamento => decide (u.days ≤ 15)
  | .falecimento => decide (u.days ≤ u.bereavementAllowed)
  | .escolaMenor => decide (u.hours ≤ 4) && decide (u.usesThisQuarter = 0)
  | .perdaRemuneracao => decide (u.unpaidDaysThisYear + u.days ≤ 6)
  | _ => true

/-- Deceased person for bereavement leave (art. 68). -/
inductive Deceased where
  | spouseNotSeparated | child | stepchild | partner
  /-- parent or in-law in the first degree of the direct line not in a) -/
  | firstDegreeDirect
  /-- direct line beyond the first degree -/
  | directLineOther
  | collateral (degree : Nat)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 68 n.º 1 (vigor 2026-01-01). Consecutive working days: a) 20 for spouse not
separated, child or stepchild; n.º 2: the same for a partner (união de facto / economia comum); b) 5 for first-degree
direct line; c) 2 for other direct line and 2.º-3.º degree collateral. -/
def bereavementDays : Deceased → Nat
  | .spouseNotSeparated | .child | .stepchild | .partner => 20
  | .firstDegreeDirect => 5
  | .directLineOther => 2
  | .collateral g => if 2 ≤ g ∧ g ≤ 3 then 2 else 0
  | .other => 0

/-- Source: Lei 23/2011 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Up to 2 days per month charged to vacation, max 14
per year, usable in half days (here counted in half days); n.º 3: notice of at least 24 hours or, if impossible, on
the same day, and authorisation (refusable for service prejudice). -/
def vacationChargedAbsenceOK (halfDaysThisMonth halfDaysThisYear : Nat) (noticeHours : Nat)
    (noticeImpossibleSameDay authorised : Bool) : Bool :=
  decide (halfDaysThisMonth ≤ 4) && decide (halfDaysThisYear ≤ 28) &&
  (decide (24 ≤ noticeHours) || noticeImpossibleSameDay) && authorised

/-- The yearly cap binds before the monthly one would: 2 × 12 = 24 > 14. -/
theorem yearly_cap_binds : 2 * 12 > 14 ∧ ¬ vacationChargedAbsenceOK 4 30 24 false true := by decide

end Law.Acts.Lei_23_2011.P013
