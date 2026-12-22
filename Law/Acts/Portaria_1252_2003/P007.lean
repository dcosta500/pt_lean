import Law.Common

/-!
# Portaria 1252/2003 (regulation of the PEPS temporary employment and training measures), batch 007

## Articles formalized
art. 3 (competent job centre by measure, filing before the project starts, ILE exception of ≤ 60 days and not
concluded, homogeneity of FSE trainee groups), 4 (decision in 30 working days, suspension by requests for
elements, delivery deadline ≤ 20 working days, rejection on late delivery unless a relevant non-imputable reason),
5 (eligible trainee cost heads, training allowance caps of 25 % / 100 % of the RMMG, € 28,93 external trainer cap,
index 405 reference, hourly per-trainee caps of n.º 9 and the exceptional limits of n.os 7 and 10, the volume
measure of n.º 11), 6 (non-refundable subsidies; 40 % + 40 % advances, the second needing paid expenses ≥ 80 % of
the first), 15 (2 m³ per family member, insurance capital ≤ 20 × RMMG, cumulation with own-employment support),
17 (fixation subsidy 50/25/25 % at 60/120/180 days, quarterly residence subsidy due by the last day of the quarter),
20 (FACE: reduction of jobs ≤ 30 % excluding pre-retirement, employment kept 3 years after the contract), 21 (social
plan within one month; categories needing an individual plan), 23 (action plan within 15 days), 25 (validity of
the reconversion agreement ≤ 6 months unless authorised), 28 (transport / meal subsidies and the pecuniary grant
(RMMG × 12 × N) : (52 × 30)), 29 (supports under the reconversion agreement), 31 (substitute training ≤ 160 h),
34 (80 % co-payment), 35 (monthly expenses / 60 % advance), 36 (initial training 250–1680 h, 40/60 split, + 420 h
practice), 37 (continuous training 30–250 h), 39 (national / regional / local fair by the 25 % share; quotas of
3 national per regional delegation and 1 regional-or-local per job centre), 41 (caps for exhibitors), 42–44 (caps
€ 3500 / € 10 000 / € 10 000 and one-year delivery), 45 (consultancy caps), 47 (payment schedules).

Art. 1 n.º 1 (read in this session) is used only for the list of measures a) to g) that art. 3 n.º 1 refers to.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`). Percentage caps are compared exactly by
  cross-multiplication or kept in units of 10⁻⁵ cent (`scaled`); the statute gives no rounding.
* Calendar periods in months / years use `addMonths` (clamps to the last day of the month). "60 dias" (art. 3 n.º 3)
  and "15 dias" (art. 23) are counted as calendar days; art. 4 counts working days, so it is modelled on counts of
  working days, not dates.
* Art. 3 n.º 3: "não tenha ocorrido há mais de 60 dias" = request date ≤ start + 60 days.
* Art. 4: the suspension (n.º 2) lasts until the elements are delivered; the number of suspended working days is an
  input.
* Art. 5 n.º 4 a): the € 28,93 cap gives no unit in the DB text; it is kept as an amount per (unit) to be applied by
  the caller (presumably per hour).
* Art. 28 n.º 3: the grant is floored to the cent; it equals RMMG × N / 130 (`n28_bolsa_eq_div130`).
* Art. 36: hours are whole numbers and the 40 / 60 split is exact on the base duration (n.º 1); the n.º 2 extension
  is added to the practice component only.
* Art. 39: the "25 %" is a share of the exhibitors present; "inferior" is strict, "não inferior" is ≥.
* Art. 41 n.º 3: the "% da despesa total" of each heading is read as a share of that heading's expenses.
* Art. 45: "quarenta horas por mês" is ambiguous between per consultant and in total; both readings are encoded.
* Judgment facts (motivo relevante, viabilidade, casos fundamentados, áreas específicas, indispensável, situações
  excepcionais justificadas) are `Bool` inputs.

## Findings
* Art. 41 n.º 3 caps, «Em feira ou exposição de âmbito nacional ou regional, o apoio financeiro
  referido no n.º 4» for individual exhibitors, but n.º 4 is about the fairs «de âmbito local»; the
  support is that of n.º 1. The defect is only the wrong reference: n.º 3 itself says to which fairs
  its caps apply. `n41_n3_literal_caps_none_of_ne_local` and `n41_n3_readings_differ` show only
  where the number 4 would lead if taken to the letter.
* Art. 41 n.º 4 (`n41_local_heads_uncapped`; depends on the reading): for individual exhibitors at
  local fairs it lists only travel/stay and space rental, though n.º 1 makes product transport,
  insurance and publicity eligible; at national / regional fairs these are capped at 30 % / 40 %
  (n.º 3 d) e)). If n.º 4 only caps the heads it lists, the others have no cap at local fairs, and
  the smaller fair gets the looser regime. If its list is closed, those heads are not supported at
  local fairs and the defect disappears. The definitions encode the first reading.

## Notes (not findings)
* Art. 45: € 38 × 40 h = € 1520, so the monthly € cap is redundant if the 40 h are total hours
  (`n45_total_reading_euro_cap_redundant`); it binds with several consultants under the per-consultant reading
  (`n45_readings_differ`).
* Art. 36 n.º 2: with the extension the 40 / 60 split no longer holds (`n36_extension_breaks_split`); the text
  expressly increases only the practical component, so this is intended.
* Art. 20 n.º 1 a): job losses through pre-retirement are not counted, so a workforce can be emptied entirely by
  pre-retirement and still meet the 30 % test (`n20_preReform_unbounded`); expressly chosen by the text.
* Art. 28 n.º 3 calls "bolsa de formação" the grant that n.º 2 calls "bolsa pecuniária"; art. 47 n.º 3 b) requires
  "o estudo" also for catalogues and circuits; art. 29 n.º 3 gives the worker a "bolsa de formação" with no amount
  (art. 5 n.º 2 a) caps only the unemployed). Drafting points.
* Art. 6 n.º 2 covers continuous artisan training, art. 47 n.º 1 only initial training (art. 36): no overlap.
* Art. 4: repeated requests for elements suspend again each time; the text sets no overall bound.

## Left out
Art. 3 n.º 1 "formulário próprio", art. 5 n.os 6 and 8 (FSE-defined cost heads, invoicing format), art. 15 n.º 1 a)
(public-servant travel rules), art. 23 / 21 content of the plans, art. 39 n.º 3 (award factors, judgment), art. 42
n.º 2, 43 n.º 2, 44 n.os 2–3 and 45 n.º 3 (criteria / formalities), art. 47 n.º 4 (consultancy schedule driven by
an external cronograma).
-/

namespace Law.Acts.Portaria_1252_2003.P007

open Law

/-- Calendar month addition, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 1 n.º 1 / art. 3 -/

/-- Source: Portaria 1252/2003 [decreto] art. 1 n.º 1 (vigor 1900-01-01). The measures a) to g) referred to in art. 3. -/
inductive Measure
  | fordesq      -- a)
  | formeq       -- b)
  | emForma      -- c)
  | mobilidade   -- d)
  | face         -- e)
  | emFamilia    -- f)
  | artesanato   -- g)
  deriving DecidableEq, Repr

/-- Kind of support within measure g): training, or the other supports of arts. 39 to 45. -/
inductive SupportKind
  | formacao
  | outroArts39a45
  deriving DecidableEq, Repr

/-- Which area's IEFP job centre receives the application. -/
inductive CentreArea
  | formacaoOuSedeResidencia   -- a)
  | postoTrabalho              -- b)
  | maioriaPostosTrabalho      -- c)
  | sedeEntidade               -- d)
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Competent job centre by measure. -/
def n3_competentCentre : Measure → SupportKind → CentreArea
  | .fordesq, _ | .formeq, _ | .mobilidade, _ => .formacaoOuSedeResidencia
  | .emForma, _ | .emFamilia, _ => .postoTrabalho
  | .face, _ => .maioriaPostosTrabalho
  | .artesanato, .formacao => .formacaoOuSedeResidencia
  | .artesanato, .outroArts39a45 => .sedeEntidade

/-- Source: Portaria 1252/2003 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Filing before the project start, with
the n.º 3 exception for ILE job-creation / investment support (≤ 60 days after start, project not concluded). -/
def n3_requestTimely (ileJobOrInvestment fullyConcluded : Bool) (start request : Date) : Bool :=
  decide (request < start) ||
  (ileJobOrInvestment && decide (start ≤ request) &&
    decide (request.toDays ≤ start.toDays + 60) && !fullyConcluded)

/-- Outside the ILE exception, filing on the start day itself is already late. -/
theorem n3_start_day_late (fc : Bool) (d : Date) : n3_requestTimely false fc d d = false := by
  have : ¬ (d < d) := Nat.lt_irrefl d.key
  simp [n3_requestTimely, this]

/-- The ILE window is exactly 60 days (2004 is a leap year: 2004-03-01 is day 60). -/
example : n3_requestTimely true false ⟨2004, 1, 1⟩ ⟨2004, 3, 1⟩ = true := by decide
example : n3_requestTimely true false ⟨2004, 1, 1⟩ ⟨2004, 3, 2⟩ = false := by decide

/-- A trainee in an FSE co-financeable application. -/
structure Trainee where
  unemployed : Bool
  firstJobSeeker : Bool
  residenceNuts2 : Nat
  workplaceNuts2 : Nat
  deriving Repr

/-- NUTS II region relevant for n.º 4 b): residence if unemployed, workplace if employed. -/
def Trainee.region (t : Trainee) : Nat := if t.unemployed then t.residenceNuts2 else t.workplaceNuts2

/-- Source: Portaria 1252/2003 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Homogeneity of the trainees of one
FSE co-financeable application: all first-job or all new-job seekers (actions for the unemployed), same NUTS II. -/
def n3_groupHomogeneous (fseCofinanceable actionForUnemployed : Bool) (ts : List Trainee) : Bool :=
  !fseCofinanceable ||
  ((!actionForUnemployed || ts.all (·.firstJobSeeker) || ts.all (fun t => !t.firstJobSeeker)) &&
    match ts with
    | [] => true
    | t :: rest => rest.all (fun u => u.region == t.region))

/-! ## Art. 4 -/

/-- Source: Portaria 1252/2003 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Decision deadline in working days from
filing, extended by the working days suspended under n.º 2. -/
def n4_decisionDeadlineWD (suspendedWD : Nat) : Nat := 30 + suspendedWD

/-- Source: Portaria 1252/2003 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The delivery deadline fixed by IEFP is
at most 20 working days. -/
def n4_elementsDeadlineValid (fixedWD : Nat) : Bool := fixedWD ≤ 20

/-- Source: Portaria 1252/2003 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Late delivery means rejection unless the
delay has a relevant reason not imputable to the applicant. `true` = application rejected. -/
def n4_rejected (fixedWD deliveredWD : Nat) (relevantNonImputableReason : Bool) : Bool :=
  deliveredWD > fixedWD && !relevantNonImputableReason

/-- With one request for elements delivered on time, the decision comes within 50 working days of filing. -/
theorem n4_single_request_bound (fixed delivered : Nat) (h1 : n4_elementsDeadlineValid fixed = true)
    (h2 : delivered ≤ fixed) : n4_decisionDeadlineWD delivered ≤ 50 := by
  simp [n4_elementsDeadlineValid, n4_decisionDeadlineWD] at *; omega

/-! ## Art. 5 -/

/-- Trainee cost heads. -/
inductive TraineeCost
  | bolsa | refeicao | alojamento | transporte | acolhimento | seguro
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Eligible trainee cost heads: all of
n.º 2 for unemployed trainees, only meal, transport and care of dependants for employed ones. -/
def n5_traineeCostEligible (unemployed : Bool) : TraineeCost → Bool
  | .refeicao | .transporte | .acolhimento => true
  | .bolsa | .alojamento | .seguro => unemployed

theorem n5_employed_no_bolsa : n5_traineeCostEligible false .bolsa = false ∧
    n5_traineeCostEligible false .alojamento = false ∧ n5_traineeCostEligible false .seguro = false := by decide

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 2 a) (vigor 1900-01-01). Monthly training allowance cap:
25 % of the highest RMMG (first-job seeker) or the RMMG (new-job seeker). -/
def n5_bolsaWithinCap (rmmg bolsa : Cents) (firstJobSeeker : Bool) : Bool :=
  if firstJobSeeker then decide (bolsa * 100 ≤ rmmg * 25) else decide (bolsa ≤ rmmg)

theorem n5_firstJob_cap_tighter (rmmg bolsa : Cents) (h0 : 0 ≤ rmmg)
    (h : n5_bolsaWithinCap rmmg bolsa true = true) : n5_bolsaWithinCap rmmg bolsa false = true := by
  simp only [n5_bolsaWithinCap, if_true, Bool.false_eq_true, if_false, decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 4 a) (vigor 1900-01-01). External trainer cost cap, € 28,93. -/
def n5_externalTrainerCap : Cents := 2893

def n5_externalTrainerWithinCap (amount : Cents) : Bool := amount ≤ n5_externalTrainerCap

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 4 c) (vigor 1900-01-01). Accommodation / food of trainers on
necessary travel follow the public-servant rules for remuneration above index 405. -/
def n5_subsistenceReferenceAboveIndex (index : Nat) : Bool := index > 405

/-- Programmes of n.os 9 and 10. -/
inductive Programme
  | fordesq | formeq | emForma | face | artesanatoInicial | artesanatoContinua
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Maximum cost per hour and per trainee
of the n.os 5 and 6 costs. -/
def n5_maxPerHourTrainee : Programme → Cents
  | .fordesq | .formeq | .emForma => 299
  | .face => 349
  | .artesanatoInicial => 299
  | .artesanatoContinua => 349

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 10 (vigor 1900-01-01). Exceptional limit of n.º 7. -/
def n5_exceptionalLimit : Programme → Cents
  | .fordesq | .formeq | .emForma => 374
  | .face => 436
  | .artesanatoInicial => 374
  | .artesanatoContinua => 436

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Applicable per-hour cap: the n.º 10 limit
only at account closing in justified exceptional situations, otherwise the n.º 9 cap. -/
def n5_applicableCap (p : Programme) (atClosing exceptionalJustified : Bool) : Cents :=
  if atClosing && exceptionalJustified then n5_exceptionalLimit p else n5_maxPerHourTrainee p

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 11 a) (vigor 1900-01-01). Planned volume: Σ hours × trainees. -/
def n5_plannedVolume (actions : List (Nat × Nat)) : Nat :=
  actions.foldr (fun a acc => a.1 * a.2 + acc) 0

/-- Source: Portaria 1252/2003 [decreto] art. 5 n.º 11 b) (vigor 1900-01-01). Closing volume: Σ attended hours net of
all absences. -/
def n5_closingVolume (attendedNetHours : List Nat) : Nat := attendedNetHours.foldr (· + ·) 0

/-- Total training cost against the per-hour-per-trainee cap and the volume of n.º 11. -/
def n5_costWithinCap (p : Programme) (atClosing exceptionalJustified : Bool) (cost : Cents) (volume : Nat) : Bool :=
  cost ≤ n5_applicableCap p atClosing exceptionalJustified * volume

theorem n5_exceptional_above_normal : ∀ p, n5_maxPerHourTrainee p < n5_exceptionalLimit p := by
  intro p; cases p <;> decide

/-- The artisan figures repeat FORDESQ (initial) and FACE (continuous). -/
theorem n5_artesanato_mirrors :
    n5_maxPerHourTrainee .artesanatoInicial = n5_maxPerHourTrainee .fordesq ∧
    n5_maxPerHourTrainee .artesanatoContinua = n5_maxPerHourTrainee .face ∧
    n5_exceptionalLimit .artesanatoInicial = n5_exceptionalLimit .fordesq ∧
    n5_exceptionalLimit .artesanatoContinua = n5_exceptionalLimit .face := by decide

/-! ## Art. 6 -/

/-- Source: Portaria 1252/2003 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The supports are non-refundable
subsidies (no repayment obligation arises from the grant itself). -/
def n6_refundable : Bool := false

/-- Source: Portaria 1252/2003 [decreto] art. 6 n.º 2 a) (vigor 1900-01-01). First advance, 40 % of the approved
support (10⁻⁵ cent), due once the acceptance is returned with tax / SS clearance and notice of the first action. -/
def n6_firstAdvance (approved : Cents) (acceptanceReturned taxSsRegular firstActionStarted : Bool) : Int :=
  if acceptanceReturned && taxSsRegular && firstActionStarted then scaled approved 40000 else 0

/-- Source: Portaria 1252/2003 [decreto] art. 6 n.º 2 b) (vigor 1900-01-01). Second 40 % advance, exceptional, on
request, if paid expenses reach at least 80 % of the first advance. -/
def n6_secondAdvanceEligible (approved paidExpenses : Cents) (requested exceptional : Bool) : Bool :=
  requested && exceptional && decide (paidExpenses * 100 * 100000 ≥ 80 * scaled approved 40000)

/-- The spending threshold for the second advance is 32 % of the approved support. -/
theorem n6_threshold_is_32pct (approved spent : Cents) :
    n6_secondAdvanceEligible approved spent true true = decide (spent * 100 ≥ 32 * approved) := by
  unfold Cents at *
  simp only [n6_secondAdvanceEligible, scaled, Bool.true_and]
  apply decide_eq_decide.mpr
  unfold Cents at *
  omega

/-! ## Art. 15 -/

/-- Source: Portaria 1252/2003 [decreto] art. 15 n.º 1 b) (vigor 1900-01-01). Furniture / luggage transport
covered up to 2 m³ per family member. -/
def n15_volumeCapM3 (familyMembers : Nat) : Nat := 2 * familyMembers

/-- Source: Portaria 1252/2003 [decreto] art. 15 n.º 1 c) (vigor 1900-01-01). Insured capital ≤ 20 × highest RMMG. -/
def n15_insuranceWithinCap (rmmg capital : Cents) : Bool := capital ≤ 20 * rmmg

/-- Source: Portaria 1252/2003 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Mobility incentives may be cumulated
with own-employment support. -/
def n15_totalWithOwnEmployment (mobilityIncentives ownEmploymentSupport : Cents) : Cents :=
  mobilityIncentives + ownEmploymentSupport

/-! ## Art. 17 -/

/-- Source: Portaria 1252/2003 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Cumulative share of the fixation subsidy
due after `days` days of contract: 50 % at 60, 75 % at 120, 100 % at 180. -/
def n17_fixationPaidRate (days : Nat) : Rate :=
  (if days ≥ 60 then 50000 else 0) + (if days ≥ 120 then 25000 else 0) + (if days ≥ 180 then 25000 else 0)

theorem n17_monotone (a b : Nat) (h : a ≤ b) : n17_fixationPaidRate a ≤ n17_fixationPaidRate b := by
  unfold n17_fixationPaidRate Rate
  split <;> split <;> split <;> split <;> split <;> split <;> omega

theorem n17_full_at_180 (d : Nat) (h : 180 ≤ d) : n17_fixationPaidRate d = 100000 := by
  unfold n17_fixationPaidRate
  simp [show 60 ≤ d by omega, show 120 ≤ d by omega, h]

/-- Source: Portaria 1252/2003 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Residence subsidy of quarter `q`
(0–3) of year `y` is due by the last day of the quarter's last month. -/
def n17_residenceDue (y : Nat) (q : Fin 4) : Date :=
  ⟨y, 3 * (q.val + 1), Date.daysInMonth y (3 * (q.val + 1))⟩

/-- Source: Portaria 1252/2003 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Travel subsidy is paid only against proof
of the expenses. -/
def n17_travelPayable (expensesProven : Bool) : Bool := expensesProven

/-! ## Art. 20 -/

/-- Reduction of jobs counted between application and end of contract, not counting pre-retirement exits. -/
def n20_countedReduction (atApplication atEnd preReform : Nat) : Nat := atApplication - atEnd - preReform

/-- Source: Portaria 1252/2003 [decreto] art. 20 n.º 1 (vigor 1900-01-01). FACE requirements: viability shown by
diagnosis / strategic plan, counted reduction ≤ 30 % (n.º 2 period), commitment to keep employment. -/
def n20_faceRequirementsMet (viabilityShown keepsEmploymentCommitment : Bool)
    (atApplication atEnd preReform : Nat) : Bool :=
  viabilityShown && keepsEmploymentCommitment &&
    decide (100 * n20_countedReduction atApplication atEnd preReform ≤ 30 * atApplication)

/-- Source: Portaria 1252/2003 [decreto] art. 20 n.º 1 b) (vigor 1900-01-01). End of the 3-year employment-keeping
period counted from the end of the contract-programme. -/
def n20_keepEmploymentUntil (contractEnd : Date) : Date := addMonths contractEnd 36

theorem n20_preReform_unbounded (n : Nat) : n20_faceRequirementsMet true true n 0 n = true := by
  simp [n20_faceRequirementsMet, n20_countedReduction]

theorem n20_cliff : n20_faceRequirementsMet true true 100 70 0 = true ∧
    n20_faceRequirementsMet true true 100 69 0 = false := by decide

/-! ## Arts. 21, 23, 25 -/

/-- Source: Portaria 1252/2003 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Social plan due one month after the
contract-programme. -/
def n21_socialPlanDeadline (contractProgramme : Date) : Date := addMonths contractProgramme 1

/-- Worker categories of art. 21 n.º 2 a) to e). -/
inductive WorkerCategory
  | permanece | respostaSemPlano | respostaPrevistaSemFormacao | reconversaoInterna | reconversaoExterna
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Individual reconversion plan required for
categories c) to e). -/
def n21_needsIndividualPlan : WorkerCategory → Bool
  | .respostaPrevistaSemFormacao | .reconversaoInterna | .reconversaoExterna => true
  | .permanece | .respostaSemPlano => false

/-- Source: Portaria 1252/2003 [decreto] art. 23 (vigor 1900-01-01). Action plan due 15 days after the social plan
is concluded. -/
def n23_actionPlanDeadline (socialPlanConcluded : Date) : Date := socialPlanConcluded.addDays 15

/-- Source: Portaria 1252/2003 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Validity of the reconversion agreement:
at most six months from the action plan, unless IEFP authorises longer in reasoned cases (n.º 3). -/
def n25_validityOk (actionPlan validUntil : Date) (iefpAuthorised : Bool) : Bool :=
  iefpAuthorised || decide (validUntil ≤ addMonths actionPlan 6)

/-! ## Arts. 28, 29 -/

/-- Status of the person in the FACE adhesion / reconversion stage. -/
inductive Person
  | desempregado (daysSinceCessation : Nat)
  | trabalhador
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Right to transport and meal subsidies:
unemployed for less than 90 days, or worker taking part in actions he was convened to. -/
def n28_transportMealEligible (p : Person) (convened : Bool) : Bool :=
  match p with
  | .desempregado d => d < 90
  | .trabalhador => convened

/-- Interventions listed in art. 28 n.º 2 a) to e), plus any other. -/
inductive Intervention
  | balancoCompetencias | sessaoOrientacao | tecnicasProcuraEmprego | autoEstima | competenciasPessoais | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Right to the pecuniary grant. -/
def n28_bolsaEligible (p : Person) (duringWorkingTime employerMustPay : Bool) (i : Intervention) : Bool :=
  i != .outra &&
  match p with
  | .desempregado d => d < 90
  | .trabalhador => duringWorkingTime && !employerMustPay

/-- Source: Portaria 1252/2003 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Grant (RMMG × 12 × N) : (52 × 30),
floored to the cent; N = total hours of the action. -/
def n28_bolsa (rmmg : Cents) (hours : Nat) : Int := rmmg * 12 * hours / (52 * 30)

/-- The formula is an hourly rate of RMMG / 130 (a 30-hour week). -/
theorem n28_bolsa_eq_div130 (rmmg : Cents) (n : Nat) : n28_bolsa rmmg n = rmmg * n / 130 := by
  unfold n28_bolsa
  rw [show rmmg * 12 * (n : Int) = 12 * (rmmg * n) by
    rw [Int.mul_comm rmmg 12, Int.mul_assoc]]
  rw [show (52 * 30 : Int) = 12 * 130 by decide]
  exact Int.mul_ediv_mul_of_pos _ _ (by decide)

/-- Supports under the reconversion agreement (art. 29). -/
structure ReconversionSupports where
  art5n2 : Bool       -- bolsa and subsidies of art. 5 n.º 2
  art5n3 : Bool       -- meal / transport / care subsidies of art. 5 n.º 3
  bolsa : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Supports per person (n.os 1 to 3). -/
def n29_supports (p : Person) (employerMustPay crisisCompensation : Bool) : ReconversionSupports :=
  match p with
  | .desempregado d => ⟨d < 90, false, d < 90⟩
  | .trabalhador => ⟨false, true, !employerMustPay && !crisisCompensation⟩

/-- Source: Portaria 1252/2003 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Training entity other than IEFP gets art. 5
training supports. -/
def n29_entityGetsTrainingSupport (entityIsIefp : Bool) : Bool := !entityIsIefp

/-! ## Arts. 31, 34, 35 -/

/-- Source: Portaria 1252/2003 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Training of the substitute worker:
conditions of n.os 1–2 and hours supported up to 160. -/
def n31_supportedHours (indispensable employerResponsible realContextFullTime immediatelyBefore : Bool)
    (hours : Nat) : Nat :=
  if indispensable && employerResponsible && realContextFullTime && immediatelyBefore then min hours 160 else 0

/-- Source: Portaria 1252/2003 [decreto] art. 34 (vigor 1900-01-01). 80 % co-payment of the holiday / Christmas
subsidies and the fixed-term caducity compensation of the substitute (10⁻⁵ cent). -/
def n34_comparticipacao (holidayChristmas caducityCompensation : Cents) : Int :=
  scaled (holidayChristmas + caducityCompensation) 80000

/-- Support lines of DL 168/2003 art. 14 n.º 2 as named by art. 35. -/
inductive Art14Line | a | b | c
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Advance on approval: 60 % for line b)
(10⁻⁵ cent); lines a) and c) are paid monthly on expenses (n.º 1), no advance. -/
def n35_advance (line : Art14Line) (approved : Cents) : Int :=
  if line = .b then scaled approved 60000 else 0

/-- The art. 35 advance is larger than one art. 6 advance and smaller than both together. -/
theorem n35_vs_art6 (approved : Cents) (h : 0 < approved) :
    n6_firstAdvance approved true true true < n35_advance .b approved ∧
    n35_advance .b approved < 2 * n6_firstAdvance approved true true true := by
  unfold Cents at *; simp [n6_firstAdvance, n35_advance, scaled]; omega

/-! ## Arts. 36, 37 -/

/-- Source: Portaria 1252/2003 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Initial training project: base 250–1680 h
split 40 % theory / 60 % practice; n.º 2 adds up to 420 h of practice in specific areas. -/
def n36_valid (theory practiceBase extraPractice : Nat) (specificArea : Bool) : Bool :=
  let base := theory + practiceBase
  decide (250 ≤ base) && decide (base ≤ 1680) && decide (100 * theory = 40 * base) &&
    (decide (extraPractice = 0) || (specificArea && decide (extraPractice ≤ 420)))

theorem n36_max_total (t p e : Nat) (s : Bool) (h : n36_valid t p e s = true) : t + p + e ≤ 2100 := by
  simp [n36_valid] at h; omega

theorem n36_extension_breaks_split (t p e : Nat) (s : Bool) (h : n36_valid t p e s = true) (he : 0 < e) :
    100 * t < 40 * (t + p + e) := by
  simp [n36_valid] at h; omega

/-- Source: Portaria 1252/2003 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Continuous training: employed people
(incl. self-employed), technical improvement or management capacity, 30–250 h. -/
def n37_valid (employedOrSelfEmployed aimEligible : Bool) (hours : Nat) : Bool :=
  employedOrSelfEmployed && aimEligible && decide (30 ≤ hours) && decide (hours ≤ 250)

/-! ## Art. 39 -/

inductive FairScope | nacional | regional | local
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 39 n.º 1 a) (vigor 1900-01-01). National: exhibitors from other
regions ≥ 25 % of those present. -/
def n39_isNational (present fromOtherRegions : Nat) : Bool := 100 * fromOtherRegions ≥ 25 * present

/-- Source: Portaria 1252/2003 [decreto] art. 39 n.º 1 b) (vigor 1900-01-01). Regional: other regions < 25 %. -/
def n39_isRegional (present fromOtherRegions : Nat) : Bool := 100 * fromOtherRegions < 25 * present

/-- Source: Portaria 1252/2003 [decreto] art. 39 n.º 1 c) (vigor 1900-01-01). Local: exhibitors from outside the
municipality and its neighbours < 25 %. -/
def n39_isLocal (present fromOtherMunicipalities : Nat) : Bool := 100 * fromOtherMunicipalities < 25 * present

theorem n39_national_xor_regional (n o : Nat) : n39_isNational n o = !n39_isRegional n o := by
  unfold n39_isNational n39_isRegional
  by_cases h : 100 * o < 25 * n <;> simp [h] <;> omega

/-- A local fair (other-region exhibitors being among the other-municipality ones) is never national. -/
theorem n39_local_not_national (n oR oM : Nat) (h : oR ≤ oM) (hl : n39_isLocal n oM = true) :
    n39_isNational n oR = false := by
  simp [n39_isLocal, n39_isNational] at *; omega

/-- Source: Portaria 1252/2003 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Per regional delegation: ≤ 3 national
fairs, and ≤ 1 regional-or-local fair per job centre of its area. -/
def n39_quotaOk (nationalFairs : Nat) (regionalOrLocalPerCentre : List Nat) : Bool :=
  nationalFairs ≤ 3 && regionalOrLocalPerCentre.all (· ≤ 1)

/-! ## Art. 41 -/

/-- Source: Portaria 1252/2003 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Cap for a legal-person exhibitor
(10⁻⁵ cent): 70 % / € 2500 or 40 % / € 1000 (national/regional, other/same region); 70 % / € 1500 or
40 % / € 750 (local, other/same municipality). -/
def n41_capLegal (scope : FairScope) (sameArea : Bool) (expenses : Cents) : Int :=
  match scope, sameArea with
  | .local, false => min (scaled expenses 70000) (150000 * 100000)
  | .local, true => min (scaled expenses 40000) (75000 * 100000)
  | _, false => min (scaled expenses 70000) (250000 * 100000)
  | _, true => min (scaled expenses 40000) (100000 * 100000)

theorem n41_outsider_gets_more (s : FairScope) (e : Cents) (h : 0 ≤ e) :
    n41_capLegal s true e ≤ n41_capLegal s false e := by
  unfold Cents at *; cases s <;> simp [n41_capLegal, scaled] <;> omega

/-- The cross-reference in art. 41 n.º 3, as printed and corrected. -/
inductive Reading41
  | literal    -- "o apoio financeiro referido no n.º 4" (local fairs only)
  | intended   -- the support of n.º 1
  deriving DecidableEq, Repr

/-- Caps per heading for an individual exhibitor (10⁻⁵ cent); `none` = the text states no cap. -/
structure IndivCaps where
  travelStay : Option Int
  space : Option Int
  transportInsurance : Option Int
  publicity : Option Int
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Caps for an individual
exhibitor at a national / regional fair: € 25 or € 18 per day (other / same region, ≤ 10 days), 30 %
space, 30 % product transport and insurance, 40 % publicity. `.literal` keeps the wrong number of
«referido no n.º 4», which the model writes as no cap. -/
def n41_capIndivNatReg (r : Reading41) (sameRegion : Bool) (days : Nat) (space transport publicity : Cents) :
    IndivCaps :=
  match r with
  | .literal => ⟨none, none, none, none⟩
  | .intended =>
    ⟨some ((if sameRegion then 1800 else 2500) * (min days 10 : Nat) * 100000),
     some (scaled space 30000), some (scaled transport 30000), some (scaled publicity 40000)⟩

/-- Source: Portaria 1252/2003 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Caps for an individual exhibitor at a
local fair: € 13 or € 5 per day (other / same municipality, ≤ 10 days), 30 % space; no other heading capped. -/
def n41_capIndivLocal (sameMunicipality : Bool) (days : Nat) (space : Cents) : IndivCaps :=
  ⟨some ((if sameMunicipality then 500 else 1300) * (min days 10 : Nat) * 100000),
   some (scaled space 30000), none, none⟩

/-- Source: Portaria 1252/2003 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Individual caps by scope. -/
def n41_capIndiv (r : Reading41) (scope : FairScope) (sameArea : Bool) (days : Nat)
    (space transport publicity : Cents) : IndivCaps :=
  match scope with
  | .local => n41_capIndivLocal sameArea days space
  | _ => n41_capIndivNatReg r sameArea days space transport publicity

/-- Finding (wrong reference): with the number 4 taken to the letter, n.º 3 would leave national /
regional fairs without caps. An illustration: the caps of n.º 3 apply to those fairs. -/
theorem n41_n3_literal_caps_none_of_ne_local (s : FairScope) (hs : s ≠ .local) (a : Bool) (d : Nat)
    (x y z : Cents) :
    n41_capIndiv .literal s a d x y z = ⟨none, none, none, none⟩ := by
  cases s <;> simp_all [n41_capIndiv, n41_capIndivNatReg]

/-- The wrong number matters: as printed there would be no cap, with the reference corrected to
n.º 1 there is. -/
theorem n41_n3_readings_differ :
    n41_capIndiv .literal .nacional false 10 0 0 0 ≠ n41_capIndiv .intended .nacional false 10 0 0 0 := by
  decide

/-- Finding (depends on the reading): if n.º 4 only caps the heads it lists, at local fairs product
transport / insurance and publicity of individuals are uncapped, while at national / regional fairs
(n.º 3, with its reference corrected) they are capped. If the list of n.º 4 is closed, those heads
are not supported at local fairs. -/
theorem n41_local_heads_uncapped (a : Bool) (d : Nat) (x y z : Cents) (r : Reading41) :
    (n41_capIndiv r .local a d x y z).transportInsurance = none ∧
    (n41_capIndiv r .local a d x y z).publicity = none ∧
    (n41_capIndiv .intended .nacional a d x y z).transportInsurance = some (scaled y 30000) ∧
    (n41_capIndiv .intended .nacional a d x y z).publicity = some (scaled z 40000) := by
  simp [n41_capIndiv, n41_capIndivLocal, n41_capIndivNatReg]

/-! ## Arts. 42 to 45 -/

inductive PromoSupport | catalogo | circuito | estudo
  deriving DecidableEq, Repr

/-- Source: Portaria 1252/2003 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Catalogue cap € 3500. -/
def n42_cap : Cents := 350000

/-- Source: Portaria 1252/2003 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Circuit study cap € 10 000. -/
def n43_cap : Cents := 1000000

/-- Source: Portaria 1252/2003 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Study cap € 10 000. -/
def n44_cap : Cents := 1000000

def promoCap : PromoSupport → Cents
  | .catalogo => n42_cap
  | .circuito => n43_cap
  | .estudo => n44_cap

def promoWithinCap (k : PromoSupport) (amount : Cents) : Bool := amount ≤ promoCap k

/-- Source: Portaria 1252/2003 [decreto] art. 42 n.º 3 (vigor 1900-01-01). Deliverable due one year after signing the
acceptance (same rule in art. 43 n.º 3 and art. 44 n.º 4). -/
def n42_deliveryDeadline (acceptanceSigned : Date) : Date := addMonths acceptanceSigned 12

/-- Source: Portaria 1252/2003 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Circuit project due one year after
acceptance. -/
def n43_deliveryDeadline (acceptanceSigned : Date) : Date := n42_deliveryDeadline acceptanceSigned

/-- Source: Portaria 1252/2003 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Study due one year after acceptance. -/
def n44_deliveryDeadline (acceptanceSigned : Date) : Date := n42_deliveryDeadline acceptanceSigned

/-- Source: Portaria 1252/2003 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Monthly consultancy support: € 38 per hour
and consultant, 40 hours a month (per consultant, or in total), € 1520 a month; `n` consultants of `h` hours. -/
def n45_monthly (perConsultantHours : Bool) (rate : Cents) (n h : Nat) : Int :=
  let hours : Nat := if perConsultantHours then n * min h 40 else min (n * h) 40
  min (min rate 3800 * hours) 152000

/-- Source: Portaria 1252/2003 [decreto] art. 45 n.º 2 d) (vigor 1900-01-01). Support lasts at most six months and
requires a management-capacity objective (n.º 1). -/
def n45_eligible (managementObjective : Bool) (months : Nat) : Bool := managementObjective && months ≤ 6

theorem n45_total_reading_euro_cap_redundant (rate : Cents) (n h : Nat) :
    n45_monthly false rate n h = min rate 3800 * (min (n * h) 40 : Nat) := by
  unfold Cents at *
  unfold n45_monthly
  simp only [Bool.false_eq_true, if_false]
  have h1 : min rate 3800 ≤ 3800 := Int.min_le_right _ _
  have h2 : ((min (n * h) 40 : Nat) : Int) ≤ 40 := Int.ofNat_le.mpr (Nat.min_le_right _ _)
  have : min rate 3800 * (min (n * h) 40 : Nat) ≤ 3800 * 40 :=
    Int.mul_le_mul h1 h2 (Int.natCast_nonneg _) (by decide)
  exact Int.min_eq_left (by omega)

/-- Two consultants of 40 h at € 20: € 1520 (per-consultant hours, € cap binds) vs € 800 (40 h in total). -/
theorem n45_readings_differ : n45_monthly true 2000 2 40 = 152000 ∧ n45_monthly false 2000 2 40 = 80000 := by
  decide

/-! ## Art. 47 -/

/-- Source: Portaria 1252/2003 [decreto] art. 47 n.º 1 a) (vigor 1900-01-01). Advance of 25 % for art. 36 training
(10⁻⁵ cent), on the same documents as art. 6 n.º 2 a). -/
def n47_advance (approved : Cents) (acceptanceReturned taxSsRegular firstActionStarted : Bool) : Int :=
  if acceptanceReturned && taxSsRegular && firstActionStarted then scaled approved 25000 else 0

/-- Source: Portaria 1252/2003 [decreto] art. 47 n.º 1 b) (vigor 1900-01-01). A reimbursement request is admissible at
least two months after the last one, if advance plus reimbursements stay within the approved support. -/
def n47_reimbursementAllowed (approved advance alreadyReimbursed newAmount : Cents) (lastRequest request : Date) :
    Bool :=
  decide (addMonths lastRequest 2 ≤ request) && decide (advance + alreadyReimbursed + newAmount ≤ approved)

/-- Source: Portaria 1252/2003 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Arts. 40 / 41 supports paid at once
against proof of paid expenses. -/
def n47_fairSupportPayable (expensesProven : Bool) : Bool := expensesProven

/-- Source: Portaria 1252/2003 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Arts. 42–44: 15 % advance due one month
after the acceptance; remainder due one month after proof of expenses and the deliverable. Returns
(advance in 10⁻⁵ cent, its due date, remainder in 10⁻⁵ cent, its due date). -/
def n47_promoSchedule (approved : Cents) (acceptanceSigned proofDelivered : Date) : Int × Date × Int × Date :=
  (scaled approved 15000, addMonths acceptanceSigned 1, scaled approved 85000, addMonths proofDelivered 1)

/-- The art. 47 advances (25 % / 15 %) are smaller than the art. 6 first advance (40 %). -/
theorem n47_advances_below_art6 (approved : Cents) (h : 0 < approved) :
    (n47_promoSchedule approved ⟨2004, 1, 1⟩ ⟨2004, 1, 1⟩).1 < n47_advance approved true true true ∧
    n47_advance approved true true true < n6_firstAdvance approved true true true := by
  unfold Cents at *; simp [n47_promoSchedule, n47_advance, n6_firstAdvance, scaled]; omega

end Law.Acts.Portaria_1252_2003.P007
