import Law.Common

/-!
# Portaria 385-A/2003 — AGRO measure 7 training regulation (anexo), batch 007

Regulation of the training component (FSE) of measure 7 of the AGRO programme (annex to Portaria 385-A/2003).

## Articles formalized (all, [anexo])
2 (empresário / não empresário split at 149 640,90 €), 10 (modalities, plan durations 2–3 years, projects ≤ 2 years,
≤ 5 actions and ≤ 3 annual requests, unit of submission), 12 n.º 3–4 (application windows), 14 (15 % advance,
reimbursement periodicity, public-funding rates by case, 100 000 € threshold, private contribution 15 %),
19 / 35 / 43 / 50 (project ≤ 2 years), 20 (access, ≥ 150 trainees for demonstration fields), 23 / 39 / 47 / 54
(100 % public funding net of revenue), 36 (access, technician caps 7 / 3, ratio 15), 40 (monthly cap Rbm × 14/11),
44 (access conditions), 48 (monthly and hourly caps, external ≤ internal, 400 € / 500 € per-person indicators),
55 (eligible expense categories), 58 (decision ≤ 60 days, notification ≤ 15 days), 59 (suspension, 30-day reply,
archiving), 60 (15-day return of the termo de aceitação), 61 (alteration requests and communications).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages kept exact with `Law.scaled`.
* Days in arts. 58–61 are day numbers; the portaria does not say how days are counted (calendar or working days),
  so the counting is outside the model. Art. 12 windows use calendar dates.
* Art. 12 n.º 3 c)/d) "60 dias antes da data prevista para o início" read as "at least 60 days before".
* Art. 14 n.º 4 b) i): the text gives "75% ou 85%, consoante a dimensão da empresa" but the table assigning each
  rate to a size is missing ("ver quadro no documento original"): the size→rate map is a parameter constrained to
  {75 %, 85 %}. The b) ii) table is also missing: its rate is a parameter.
* Arts. 23/39/47/54 and 14 n.º 4 a)/d): "custo total elegível aprovado deduzido das receitas"; revenue above cost
  is not regulated, the net base is clamped at 0.
* Art. 36 c) "relação número de técnicos a apoiar-número médio de acções realizadas por ano não poderá ser inferior
  a 15": both readings encoded (literal technicians/actions, and actions/technician). The average is kept as a
  fraction `totalActions / years` by cross-multiplication.
* Art. 48 2) "Rbm x 14 (meses)/48 (semanas) x 35 (horas)" read as Rbm × 14 / (48 × 35); the left-to-right parse
  ((Rbm × 14/48) × 35) would give a weekly-times-35 amount, not an hourly cost — a notation slip, not a finding.
* Arts. 40 / 48: the AP pay table capping Rbm is missing ("ver tabela no documento original"): it is a parameter
  `tableCap`; the formula itself is formalized.
* Judgment conditions (accreditation, "qualificação adequada", "razões imputáveis", "justificação aceite",
  membership of art. 11 n.º 2 categories, DR 12-A/2000 art. 23 requirements) are Bool inputs.

## Notes (not findings)
* Art. 12 n.º 3 d): the "15 a 31 de Outubro do ano que precede o início" branch is subsumed by the "60 days before"
  branch (`d_october_branch_subsumed`): Oct 31 → Jan 1 is 62 days.
* Art. 14 n.º 4 b) ii): "superior a 100000" is redundant beside "aquele limite seja ultrapassado"; i) and ii) are
  exactly complementary (`regime_ii_iff_not_i`).
* Art. 14 n.º 4 f) exempts from private contribution only requests under b) i) (annex I products), not the parallel
  c) i) (de minimis, non-annex I) — encoded as written (`f_exemption_only_annexI`).
* Art. 48 n.º 1 and 2) are consistent: 11 months × monthly cap = 48 weeks × 35 h × hourly cap = 14 Rbm per year
  (`monthly_hourly_annual_agree`).
* Art. 61 n.º 2 c) (per-action reduction > 25 %, communication) and n.º 3 d) (> 25 % of the approved number,
  decision) overlap for a single-action request; both duties apply.
* Art. 2 c)–i) only refer to Reg. (CE) 68/2001 or are descriptive; only a)/b) carry a decidable rule.

## Findings
* Art. 36 n.º 2 c) (depends on the reading): «a relação número de técnicos a apoiar-número médio de
  acções realizadas por ano não poderá ser inferior a 15».
  - If the ratio is technicians ÷ actions (`ratioLiteral`), with at most 7 technicians the entity
    must average under half an action per year (`literal_ratio_forces_inactivity`), against the
    volume route of a) ii) (> 20 actions per year): no entity qualifying by volume can ever satisfy
    it (`literal_ratio_excludes_volume_route`).
  - If it is at least 15 actions per technician (`ratioReversed`), it is coherent with a) ii) and
    the defect disappears.
* Art. 61 n.º 2 d) / n.º 4 (depends on the reading): an increase of trainees above 10 % in an action
  only needs prior communication («sempre que numa acção aquele seja superior a 10%»). No number
  says what happens with a smaller one.
  - If an increase of up to 10 % is one of the «Outras alterações, não enquadráveis nos n.os 2 e 3»
    of n.º 4 (`traineeDuties`), it needs a prior decision of the gestor, more than the larger
    increase does (`small_increase_stricter_than_larger`).
  - If it is a tolerated variation, within the margin of n.º 2, it needs neither communication nor
    decision and the defect disappears. No definition encodes that second reading.

## Left out
Art. 12 n.º 1–2 and 5 (electronic submission, routing to technical units, public invitations: organisational);
the contents of Reg. (CE) 68/2001 / 69/2001, DR 12-A/2000, Portaria 799-B/2000 and 296/2002, Despacho Normativo
42-B/2000 and the AP per-diem and transport rules, which these articles only reference; the missing tables.
-/

namespace Law.Acts.Portaria_385_A_2003.P007

open Law

/-! ## Art. 2 — farmer categories -/

/-- Source: Portaria 385-A/2003 [anexo] art. 2 a) (vigor 1900-01-01). Turnover threshold 149 640,90 € in cents. -/
def turnoverThreshold : Cents := 14964090

/-- Source: Portaria 385-A/2003 [anexo] art. 2 a) b) (vigor 1900-01-01). «Agricultor não empresário»: individual
holder with turnover ≤ 149 640,90 €; otherwise «agricultor empresário». -/
def isNaoEmpresario (individualHolder : Bool) (turnover : Cents) : Bool :=
  individualHolder && decide (turnover ≤ turnoverThreshold)

def isEmpresario (individualHolder : Bool) (turnover : Cents) : Bool :=
  individualHolder && decide (turnover > turnoverThreshold)

/-- Every individual holder is exactly one of the two. -/
theorem farmer_partition (t : Cents) :
    (isNaoEmpresario true t = true) ≠ (isEmpresario true t = true) := by
  unfold isNaoEmpresario isEmpresario turnoverThreshold
  by_cases h : t ≤ 14964090 <;> simp [h] <;> omega

/-! ## Art. 10 — modalities and durations -/

inductive Modalidade
  | planoFormacao | planoIntegrado | projetoNaoIntegrado | iniciativaIndividual | participacoes
  deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 10 n.º 2 (vigor 2005-04-30). Duration (months) allowed per modality:
plans 24–36 months, non-integrated projects ≤ 24 months (n.º 3); no limit stated for the others. -/
def durationOk : Modalidade → Nat → Bool
  | .planoFormacao, m | .planoIntegrado, m => 24 ≤ m && m ≤ 36
  | .projetoNaoIntegrado, m => m ≤ 24
  | _, _ => true

/-- Source: Portaria 385-A/2003 [anexo] art. 10 n.º 3 (vigor 2005-04-30). Annual non-integrated projects: at most
5 actions in the same calendar year, and at most 3 requests per entity per calendar year under art. 12 n.º 3 c). -/
def annualProjectOk (actionsInYear requestsByEntityInYear : Nat) : Bool :=
  actionsInYear ≤ 5 && requestsByEntityInYear ≤ 3

/-- Source: Portaria 385-A/2003 [anexo] art. 10 n.º 4 (vigor 2005-04-30). Unit of submission: per action, except
action 7.3, per sub-action or component. -/
inductive SubmissionUnit | perAcao | perSubacaoOuComponente deriving DecidableEq, Repr

def submissionUnit (isAction73 : Bool) : SubmissionUnit :=
  if isAction73 then .perSubacaoOuComponente else .perAcao

/-- 24 months is the only duration admissible both for a plan and for a non-integrated project. -/
theorem plan_project_overlap (m : Nat) :
    (durationOk .planoFormacao m && durationOk .projetoNaoIntegrado m) = true ↔ m = 24 := by
  simp [durationOk]; omega

/-! ## Art. 12 n.º 3–4 — application windows -/

/-- Month-day code `m*100 + d` of a date. -/
def md (t : Date) : Nat := t.m * 100 + t.d

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 3 a) (vigor 2005-04-30). Plans: 15 September – 15 October. -/
def planWindow (sub : Date) : Bool := 915 ≤ md sub && md sub ≤ 1015

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 3 a) (vigor 2005-04-30). Plan funding requests: year 1 within
the 30 days after approval; years 2–3 from 15 to 31 October of the year before the execution year. -/
def planRequestOk (execYearIndex : Nat) (approval sub : Date) (execCalendarYear : Nat) : Bool :=
  if execYearIndex = 1 then
    decide (approval.toDays < sub.toDays) && decide (sub.toDays ≤ approval.toDays + 30)
  else
    decide (sub.y + 1 = execCalendarYear) && decide (1015 ≤ md sub) && decide (md sub ≤ 1031)

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 3 b) (vigor 2005-04-30). Non-integrated projects: 15–31 Oct. -/
def projectWindow (sub : Date) : Bool := 1015 ≤ md sub && md sub ≤ 1031

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 3 c) (vigor 2005-04-30). Annual non-integrated projects: at
least 60 days before the planned start. -/
def annualProjectTimely (sub start : Date) : Bool := sub.toDays + 60 ≤ start.toDays

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 3 d) (vigor 2005-04-30). Action 7.3 projects, individual
participations, individual initiative: 15–31 October of the year before the start, or ≥ 60 days before start. -/
def otherTimely (sub start : Date) : Bool :=
  (decide (sub.y + 1 = start.y) && projectWindow sub) || annualProjectTimely sub start

inductive RequestKind | plan | project | annualProject | other deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 12 n.º 4 (vigor 2005-04-30). Submission admissible within the
regular window, or within any further period opened and publicised by the gestor. -/
def submissionOk (k : RequestKind) (sub start : Date) (gestorExtraPeriod : Bool) : Bool :=
  gestorExtraPeriod ||
  match k with
  | .plan => planWindow sub
  | .project => projectWindow sub
  | .annualProject => annualProjectTimely sub start
  | .other => otherTimely sub start

/-- Plan and project windows meet only on 15 October. -/
theorem plan_project_windows_meet (t : Date) (hd : 1 ≤ t.d) (hd' : t.d ≤ 31) :
    (planWindow t && projectWindow t) = true ↔ t.m = 10 ∧ t.d = 15 := by
  simp [planWindow, projectWindow, md]; omega

/-- Note: in art. 12 n.º 3 d) the October branch is subsumed by the 60-day branch. -/
theorem d_october_branch_subsumed (sub start : Date)
    (hm : sub.m = 10) (hd : 15 ≤ sub.d ∧ sub.d ≤ 31)
    (hy : sub.y + 1 = start.y) (hsm : 1 ≤ start.m ∧ start.m ≤ 12) (hsd : 1 ≤ start.d) :
    annualProjectTimely sub start = true := by
  obtain ⟨y, m, d⟩ := sub
  obtain ⟨y', m', d'⟩ := start
  simp only at hm hd hy hsm hsd
  subst hm hy
  simp only [annualProjectTimely, Date.toDays, decide_eq_true_eq]
  by_cases h : m' ≤ 2
  · simp [h]; omega
  · simp [h]; omega

/-! ## Art. 14 — financing -/

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 2 (vigor 2005-04-30). Initial advance: 15 % of the amount
approved for each calendar year (exact, units of 10⁻⁵ cent). -/
def initialAdvance (approvedForYear : Cents) : Int := scaled approvedForYear 15000

inductive Periodicity | monthly | bimonthly deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 3 (vigor 2005-04-30). Reimbursement claims are monthly; bimonthly
only if proposed by the holder and accepted by the gestor. -/
def periodicity (holderProposed gestorAccepted : Bool) : Periodicity :=
  if holderProposed && gestorAccepted then .bimonthly else .monthly

inductive Beneficiary
  | collective        -- a): training entities / non-profit / other operators, collective non-discriminatory
  | profitAnnexI      -- b): profit entities, annex I products
  | profitNonAnnexI   -- c): profit entities, non-annex I products (de minimis)
  | madrp             -- d): MADRP bodies
  deriving DecidableEq, Repr

inductive Size | sme | large deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 b) i) (vigor 2005-04-30). Aid ceiling 100 000 € over three
years, in cents. -/
def aidCeiling : Cents := 10000000

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 b) i) c) i) (vigor 2005-04-30). Small-aid regime: this aid
plus other aid in the three previous years does not exceed 100 000 €. -/
def smallAidRegime (priorAid thisAid : Cents) : Bool := priorAid + thisAid ≤ aidCeiling

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 b) ii) c) ii) (vigor 2005-04-30). Large-aid regime: aid above
100 000 €, or the decision makes the ceiling be exceeded. -/
def largeAidRegime (priorAid thisAid : Cents) : Bool :=
  decide (thisAid > aidCeiling) || decide (priorAid + thisAid > aidCeiling)

theorem regime_ii_iff_not_i (p a : Cents) (hp : 0 ≤ p) :
    largeAidRegime p a = !smallAidRegime p a := by
  unfold largeAidRegime smallAidRegime aidCeiling
  unfold Cents at *
  by_cases h : p + a ≤ 10000000
  · have h2 : ¬ a > 10000000 := by omega
    have h3 : ¬ p + a > 10000000 := by omega
    simp [h, h2, h3]
  · have h3 : p + a > 10000000 := by omega
    simp [h, h3]

/-- Inputs to the public-funding rate of art. 14 n.º 4. `smallRate` is the missing b) i) table (75 % / 85 % by size),
`largeRate` the missing b) ii) table. -/
structure FundingCase where
  beneficiary : Beneficiary
  size : Size
  priorAid : Cents
  thisAid : Cents
  equalOppOrEnvironment : Bool

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 (vigor 2005-04-30). Public-funding rate (milli-percent):
a) and d) 100 %; b)/c) small-aid regime: 75 % or 85 % by size (table), but b) i) actions for equal opportunities or
environmental protection carry no private contribution (f), hence 100 %; large-aid regime: the b) ii) table. -/
def publicRate (smallRate largeRate : Size → Rate) (c : FundingCase) : Rate :=
  match c.beneficiary with
  | .collective | .madrp => 100000
  | .profitAnnexI =>
      if smallAidRegime c.priorAid c.thisAid then
        (if c.equalOppOrEnvironment then 100000 else smallRate c.size)
      else largeRate c.size
  | .profitNonAnnexI =>
      if smallAidRegime c.priorAid c.thisAid then smallRate c.size else largeRate c.size

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 a) (vigor 2005-04-30). Funding base: approved eligible cost
less revenue (clamped at 0). -/
def netBase (cost revenue : Cents) : Cents := max 0 (cost - revenue)

/-- Public funding (10⁻⁵ cent) = rate × (cost − revenue); the private contribution is the rest. -/
def publicFunding (smallRate largeRate : Size → Rate) (c : FundingCase) (cost revenue : Cents) : Int :=
  scaled (netBase cost revenue) (publicRate smallRate largeRate c)

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 e) (vigor 2005-04-30). Individual-initiative training: private
contribution 15 % of the maximum eligible cost, borne by the holder, no salary compensation. -/
def individualPrivateContribution (maxEligibleCost : Cents) : Int := scaled maxEligibleCost 15000

/-- Source: Portaria 385-A/2003 [anexo] art. 14 n.º 4 b) iii) g) (vigor 2005-04-30). Trainees' wages are eligible
only for actions in normal working hours (iii, capped at the sum of rubrics 2–7) or, for mixed hours, for the
working-period share (g); outside working time none. -/
def traineeWagesEligible (inWorkingHours mixedHours : Bool) (wages workingShareWages sumRubrics2to7 : Cents) :
    Cents :=
  if inWorkingHours then min wages sumRubrics2to7
  else if mixedHours then workingShareWages
  else 0

/-- Under any size→rate map within {75 %, 85 %}, the small-aid rate for b) is at least 75 %, and crossing the
100 000 € ceiling switches to the (missing) b) ii) table. -/
theorem small_regime_rate_bounds (sr lr : Size → Rate)
    (hsr : ∀ s, sr s = 75000 ∨ sr s = 85000) (c : FundingCase)
    (hb : c.beneficiary = .profitAnnexI ∨ c.beneficiary = .profitNonAnnexI)
    (hs : smallAidRegime c.priorAid c.thisAid = true) :
    75000 ≤ publicRate sr lr c ∧ publicRate sr lr c ≤ 100000 := by
  rcases hsr c.size with h | h <;> rcases hb with hb | hb <;>
    cases he : c.equalOppOrEnvironment <;> simp [publicRate, hb, hs, he, h]

/-- Note: the f) exemption reaches annex-I requests only; a non-annex-I de minimis environmental action keeps the
size rate. -/
theorem f_exemption_only_annexI (sr lr : Size → Rate) (s : Size) (p a : Cents)
    (hs : smallAidRegime p a = true) :
    publicRate sr lr ⟨.profitAnnexI, s, p, a, true⟩ = 100000 ∧
    publicRate sr lr ⟨.profitNonAnnexI, s, p, a, true⟩ = sr s := by
  simp [publicRate, hs]

/-! ## Arts. 19, 35, 43, 50 — project duration -/

/-- Source: Portaria 385-A/2003 [anexo] art. 19 (vigor 1900-01-01). Studies and technical-pedagogical resources:
non-integrated project of at most 2 years (24 months). -/
def studiesProjectOk (months : Nat) : Bool := months ≤ 24

/-- Source: Portaria 385-A/2003 [anexo] art. 35 (vigor 1900-01-01). Chapter IV section I: project ≤ 2 years. -/
def ch4s1ProjectOk (months : Nat) : Bool := months ≤ 24

/-- Source: Portaria 385-A/2003 [anexo] art. 43 (vigor 1900-01-01). Chapter IV section II: project ≤ 2 years. -/
def ch4s2ProjectOk (months : Nat) : Bool := months ≤ 24

/-- Source: Portaria 385-A/2003 [anexo] art. 50 (vigor 1900-01-01). Chapter V: project ≤ 2 years. -/
def ch5ProjectOk (months : Nat) : Bool := months ≤ 24

/-- The section-specific ceilings coincide with the general art. 10 n.º 3 ceiling. -/
theorem section_durations_match_art10 (m : Nat) :
    studiesProjectOk m = durationOk .projetoNaoIntegrado m ∧ ch4s1ProjectOk m = durationOk .projetoNaoIntegrado m ∧
    ch4s2ProjectOk m = durationOk .projetoNaoIntegrado m ∧ ch5ProjectOk m = durationOk .projetoNaoIntegrado m := by
  simp [studiesProjectOk, ch4s1ProjectOk, ch4s2ProjectOk, ch5ProjectOk, durationOk]

/-! ## Art. 20 — access to studies support -/

/-- Source: Portaria 385-A/2003 [anexo] art. 20 n.º 1 n.º 2 (vigor 1900-01-01). Access: entity of art. 11 n.º 2 a)
or c), meeting DR 12-A/2000 art. 23 and Portaria 296/2002 n.º 2.º; for demonstration fields also ≥ 150 trainees a
year in short actions articulated with the field, plus articulation with other projects. -/
def studiesAccess (inArt11_2a_or_c meetsDR12A meetsP296 : Bool)
    (demonstrationField : Bool) (annualShortTrainees : Nat) (articulatedWithOthers : Bool) : Bool :=
  inArt11_2a_or_c && meetsDR12A && meetsP296 &&
  (!demonstrationField || (decide (150 ≤ annualShortTrainees) && articulatedWithOthers))

/-! ## Arts. 23, 39, 47, 54 — 100 % public funding -/

/-- Source: Portaria 385-A/2003 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Public funding 100 % of cost less revenue. -/
def studiesPublicFunding (cost revenue : Cents) : Cents := netBase cost revenue

/-- Source: Portaria 385-A/2003 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Aid 100 % of cost less revenue. -/
def ch4s1Aid (cost revenue : Cents) : Cents := netBase cost revenue

/-- Source: Portaria 385-A/2003 [anexo] art. 47 n.º 2 (vigor 1900-01-01). Public funding 100 % of cost less revenue. -/
def ch4s2PublicFunding (cost revenue : Cents) : Cents := netBase cost revenue

/-- Source: Portaria 385-A/2003 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Aid 100 % of cost less revenue. -/
def ch5Aid (cost revenue : Cents) : Cents := netBase cost revenue

/-- These sections reproduce the art. 14 n.º 4 a) collective case (the general rate of art. 14 n.º 1–3 being the
regime they import). -/
theorem sections_equal_collective (sr lr : Size → Rate) (c : FundingCase) (h : c.beneficiary = .collective)
    (cost rev : Cents) :
    publicFunding sr lr c cost rev = scaled (studiesPublicFunding cost rev) 100000 := by
  simp [publicFunding, publicRate, h, studiesPublicFunding]

/-! ## Art. 36 — support for training structures -/

/-- Source: Portaria 385-A/2003 [anexo] art. 36 n.º 2 a) (vigor 2005-04-30). Regular training activity: holder of a
(integrated) training plan under measure 7, or over the last five years an average above 20 actions and above
25 000 hours of training volume per year. -/
def regularIntervention (holdsPlan : Bool) (actions5y hours5y : Nat) : Bool :=
  holdsPlan || (decide (actions5y > 20 * 5) && decide (hours5y > 25000 * 5))

/-- Source: Portaria 385-A/2003 [anexo] art. 36 n.º 2 c) (vigor 2005-04-30). Maximum number of technicians: 7 for
holders of integrated plans; 3 for holders of training plans or other entities with the a) ii) volume. -/
def maxTechnicians (holdsIntegratedPlan : Bool) : Nat := if holdsIntegratedPlan then 7 else 3

/-- Literal ratio reading: technicians ÷ (totalActions / years) ≥ 15. -/
def ratioLiteral (technicians totalActions years : Nat) : Prop := 15 * totalActions ≤ technicians * years

/-- Reversed reading: (totalActions / years) ÷ technicians ≥ 15. -/
def ratioReversed (technicians totalActions years : Nat) : Prop := 15 * technicians * years ≤ totalActions

/-- Source: Portaria 385-A/2003 [anexo] art. 36 n.º 1 n.º 2 (vigor 2005-04-30). Access (under a chosen ratio
reading): listed entity type, DR 12-A/2000 art. 23, regular intervention, structure needing reinforcement,
technicians within the cap and the ratio, no prior equivalent aid. -/
def structureAccess (ratio : Nat → Nat → Nat → Prop) (listedEntity meetsDR12A holdsPlan holdsIntegratedPlan
    needsReinforcement noPriorAid : Bool) (actions5y hours5y technicians totalActions years : Nat) : Prop :=
  listedEntity = true ∧ meetsDR12A = true ∧ regularIntervention holdsPlan actions5y hours5y = true ∧
  needsReinforcement = true ∧ technicians ≤ maxTechnicians holdsIntegratedPlan ∧
  ratio technicians totalActions years ∧ noPriorAid = true

/-- Source: Portaria 385-A/2003 [anexo] art. 36 n.º 2 c) (vigor 2005-04-30). Failing the ratio during execution for
reasons attributable to the holder may ground suspension, reduction or revocation (a power, not a duty). -/
def ratioBreachMaySanction (ratioMet attributable : Bool) : Bool := !ratioMet && attributable

/-- Finding (depends on the reading): if the ratio is technicians ÷ actions, with ≤ 7 technicians
the entity averages under half an action a year. Under `ratioReversed` the defect disappears. -/
theorem literal_ratio_forces_inactivity (t a y : Nat) (ht : t ≤ 7) (hr : ratioLiteral t a y) :
    2 * a < y ∨ (y = 0 ∧ a = 0) := by
  unfold ratioLiteral at hr
  have : t * y ≤ 7 * y := Nat.mul_le_mul_right y ht
  omega

/-- Finding (depends on the reading): an entity relying on the a) ii) volume (> 20 actions a year
over five years) can never meet the technicians ÷ actions ratio with at most 7 technicians; under
the reversed reading the same activity admits one technician. -/
theorem literal_ratio_excludes_volume_route (t a : Nat) (ht : t ≤ 7) (hv : a > 20 * 5) :
    ¬ ratioLiteral t a 5 := by
  unfold ratioLiteral
  have : t * 5 ≤ 7 * 5 := Nat.mul_le_mul_right 5 ht
  omega

theorem reversed_ratio_compatible : ratioReversed 1 101 5 ∧ ¬ ratioLiteral 1 101 5 := by
  unfold ratioReversed ratioLiteral; omega

/-! ## Art. 40 — technicians' pay -/

/-- Source: Portaria 385-A/2003 [anexo] art. 40 a) (vigor 1900-01-01). Monthly pay claim eligible iff it does not
exceed Rbm × 14/11, with Rbm (base pay + mandatory employer charges) capped by the AP table (missing; parameter). -/
def monthlyPayOk (claim rbm tableCap : Cents) : Bool := claim * 11 ≤ min rbm tableCap * 14

inductive Expense40 | pessoal | alimentacaoAlojamento | transporte | outra deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 40 b) c) (vigor 1900-01-01). Eligible categories: staff, meals and
lodging (AP per-diem rules above index 405), transport (AP rules); nothing else. -/
def eligible40 : Expense40 → Bool
  | .outra => false
  | _ => true

/-! ## Art. 44 — access to the advisers' network -/

/-- Source: Portaria 385-A/2003 [anexo] art. 44 (vigor 2005-04-30). Access: listed entity, DR 12-A/2000 art. 23,
accredited at submission in («Organização…» and «Desenvolvimento…») or «Outras formas…», regular intervention in the
last five years (PAMAF/AGRO), training structure, qualified trainers, network plan. -/
def networkAccess (listedEntity meetsDR12A accOrganizacao accDesenvolvimento accOutras regular5y hasStructure
    trainers networkPlan : Bool) : Bool :=
  listedEntity && meetsDR12A && ((accOrganizacao && accDesenvolvimento) || accOutras) &&
  regular5y && hasStructure && trainers && networkPlan

/-! ## Art. 48 — advisers' network expenses -/

/-- Source: Portaria 385-A/2003 [anexo] art. 48 a) 1) (vigor 1900-01-01). Internal staff monthly cap Rbm × 14/11
(Rbm capped by the missing AP table). -/
def internalMonthlyOk (claim rbm tableCap : Cents) : Bool := claim * 11 ≤ min rbm tableCap * 14

/-- Source: Portaria 385-A/2003 [anexo] art. 48 a) 2) (vigor 1900-01-01). Part-time internal staff: hourly cost ≤
Rbm × 14 / (48 × 35). -/
def internalHourlyOk (hourly rbm tableCap : Cents) : Bool := hourly * (48 * 35) ≤ min rbm tableCap * 14

/-- Source: Portaria 385-A/2003 [anexo] art. 48 a) 4) b) (vigor 1900-01-01). External staff (and non-teaching staff
of the network, b)): hourly cost ≤ the internal hourly cap of an equivalent category. -/
def externalHourlyOk (hourly rbmEquivalent tableCap : Cents) : Bool :=
  internalHourlyOk hourly rbmEquivalent tableCap

/-- Source: Portaria 385-A/2003 [anexo] art. 48 g) (vigor 1900-01-01). Advisers' network: cost per person advised
≤ 400 € at approval; at closing (saldo) cost per person advised or trained ≤ 500 €. -/
def networkIndicatorOk (atSaldo : Bool) (totalCost : Cents) (persons : Nat) : Bool :=
  if atSaldo then totalCost ≤ 50000 * persons else totalCost ≤ 40000 * persons

inductive Expense48
  | pessoal | pessoalNaoDocente | alimentacaoAlojamento | transporte | preparacao | equipamentoInstalacoes | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 48 c) d) e) f) (vigor 1900-01-01). Eligible expense categories. -/
def eligible48 : Expense48 → Bool
  | .outra => false
  | _ => true

/-- Note: the monthly cap over 11 months and the hourly cap over 48 weeks × 35 h both give 14 Rbm a year. -/
theorem monthly_hourly_annual_agree (r : Cents) :
    (r * 14 / 11) * 11 ≤ r * 14 ∧ ∀ h : Cents, internalHourlyOk h r r = true ↔ h * 1680 ≤ r * 14 := by
  refine ⟨?_, ?_⟩
  · exact Int.ediv_mul_le _ (by decide)
  · intro h; simp [internalHourlyOk]

/-- The closing indicator is never stricter than the approval indicator for the same headcount. -/
theorem saldo_indicator_looser (c : Cents) (n : Nat) (h : networkIndicatorOk false c n = true) :
    networkIndicatorOk true c n = true := by
  unfold networkIndicatorOk at *
  unfold Cents at *
  simp only [Bool.false_eq_true, if_false, if_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 55 — certification system expenses -/

inductive Expense55
  | avaliadores | alimentacaoAlojamento | transporte | preparacao | equipamentoInstalacoes | servicosEspecializados
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 55 (vigor 1900-01-01). Eligible categories a)–f) (assessors under
Despacho Normativo 42-B/2000 arts. 16–17, per diem, transport, preparation, equipment/premises, specialised
services for the listed products); nothing else. -/
def eligible55 : Expense55 → Bool
  | .outra => false
  | _ => true

/-! ## Arts. 58–60 — decision procedure (day numbers) -/

/-- Source: Portaria 385-A/2003 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Decision within 60 days of submission
(plus days suspended under art. 59), notified by registered mail within at most 15 days of the decision. -/
def decisionTimely (submission suspendedDays decision notification : Nat) : Bool :=
  decide (decision ≤ submission + 60 + suspendedDays) && decide (decision ≤ notification) &&
  decide (notification ≤ decision + 15)

inductive RequestStatus | pending | archived deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 59 (vigor 1900-01-01). Missing elements: the decision period is
suspended from request to reply; the reply is due by the indicated date, at most 30 days after notification unless
a justification accepted by the gestor; missing it means archiving. Returns status and days suspended. -/
def elementsOutcome (requestNotified indicatedDeadline : Nat) (justificationAccepted : Bool)
    (reply : Option Nat) : RequestStatus × Nat :=
  let deadline := if justificationAccepted then indicatedDeadline
                  else min indicatedDeadline (requestNotified + 30)
  match reply with
  | some r => if r ≤ deadline then (.pending, r - requestNotified) else (.archived, 0)
  | none => (.archived, 0)

/-- Without an accepted justification, a reply later than 30 days after notification always archives. -/
theorem late_reply_archived (n dl r : Nat) (h : r > n + 30) :
    (elementsOutcome n dl false (some r)).1 = .archived := by
  simp only [elementsOutcome, Bool.false_eq_true, if_false]
  have : ¬ r ≤ min dl (n + 30) := by omega
  simp [this]

/-- Source: Portaria 385-A/2003 [anexo] art. 60 n.º 2 (vigor 1900-01-01). The signed termo de aceitação must be
returned within 15 days of the signature of the AR of the decision notification. -/
def termoTimely (arSigned returned : Nat) (dulySigned : Bool) : Bool :=
  dulySigned && decide (returned ≤ arSigned + 15)

/-- Worst case from submission to the last day for returning the termo, with no suspension and AR signed the day
of notification: 60 + 15 + 15 = 90 days. -/
theorem worst_case_chain (s d n ret : Nat) (h1 : decisionTimely s 0 d n = true) (h2 : termoTimely n ret true = true) :
    ret ≤ s + 90 := by
  simp [decisionTimely, termoTimely] at h1 h2; omega

/-! ## Art. 61 — alterations -/

/-- Source: Portaria 385-A/2003 [anexo] art. 61 n.º 1 (vigor 2005-04-30). Alteration requests: at least 30 days
before the change. -/
def alterationRequestTimely (submitted changeDay : Nat) : Bool := submitted + 30 ≤ changeDay

/-- Source: Portaria 385-A/2003 [anexo] art. 61 n.º 2 (vigor 2005-04-30). Mandatory communications: at least 20 days
before the change. -/
def communicationTimely (sent changeDay : Nat) : Bool := sent + 20 ≤ changeDay

/-- What a change in the number of trainees requires: communication (n.º 2 c/d), gestor decision (n.º 3 d), or
prior decision under the residual n.º 4. -/
structure TraineeDuties where
  communicate : Bool
  decision : Bool
  residualPriorDecision : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 385-A/2003 [anexo] art. 61 n.º 2 c) d) n.º 3 d) n.º 4 (vigor 2005-04-30). Per action:
programmed `p`, new `n`; per request: approved `P`, new `N`. Communication if the action's reduction > 25 % or
increase > 10 %; decision if the request's change exceeds 25 %; any other change falls in n.º 4. -/
def traineeDuties (p n P N : Nat) : TraineeDuties :=
  let comm := decide ((p - n) * 100 > 25 * p) || decide ((n - p) * 100 > 10 * p)
  let dec := decide ((P - N) * 100 > 25 * P) || decide ((N - P) * 100 > 25 * P)
  let changed := decide (n ≠ p) || decide (N ≠ P)
  { communicate := comm, decision := dec, residualPriorDecision := changed && !comm && !dec }

/-- Source: Portaria 385-A/2003 [anexo] art. 61 n.º 2 n.º 3 (vigor 2005-04-30). Other listed alterations:
place, dates, elimination of actions → communication; financial plan, date changes moving the project end,
substitution by actions with different objectives → gestor decision. -/
inductive OtherAlteration
  | local | datas | eliminacao | planoFinanceiro | datasComTermo | substituicao
  deriving DecidableEq, Repr

def needsDecision : OtherAlteration → Bool
  | .planoFinanceiro | .datasComTermo | .substituicao => true
  | _ => false

/-- Finding (depends on the reading): if an increase of up to 10 % falls in n.º 4, a 5 % increase in
a single-action request needs a prior gestor decision and a 15 % increase only a communication. If
it is a tolerated variation, it needs neither and the defect disappears. -/
theorem small_increase_stricter_than_larger :
    traineeDuties 100 105 100 105 = ⟨false, false, true⟩ ∧
    traineeDuties 100 115 100 115 = ⟨true, false, false⟩ := by decide

end Law.Acts.Portaria_385_A_2003.P007
