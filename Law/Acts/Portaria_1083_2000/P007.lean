import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1083/2000 (aid to aquaculture, purification/expedition centres and fish packaging), arts. 5 to 13

## Articles formalized
5 (specific access conditions; PIN waiver of n.º 1 a) i) and c)), 6 (final evaluation AF, 50-point exclusion, two
regional groups), 7 (eligible expenses and their caps: vehicles 20 %, watchman's housing 30 000 € and 400 €/m², general
expenses 12 %), 8 (non-eligible expenses, leasing exception), 9 (project types 1–3, rates, majorations, form of the aid,
60 % cap, type-3 ceilings, interest-free loan terms, exceptional terms, PIN), 10 (15-day reply period and deemed
withdrawal), 11 (90-day decision period and its interruption), 12 (30-day contract period, loss of the aid, payment
conditions), 13 (start/completion periods, insurance, non-alienation, report, yearly fiscal copies).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`). Aid amounts of art. 9 are exact, in units of
  10⁻⁵ cent (`Law.scaled`); the split of art. 9 d) uses integer division (error below 10⁻⁵ cent).
* "Majorada em 5 % / 10 %" (art. 9) is read as percentage points of the eligible investment (type 1 b), e)) or of the
  environmental/energy/innovation expenses (types 2–3 b)). The relative reading (5 % of the 5 %) would give far less.
* Art. 9 n.º 1 c): 24 × the minimum wage per qualified job; the minimum wage is a parameter.
* Art. 9 n.º 3 (60 %) is applied to the whole public contribution, job majoration included ("por efeito de acumulação das
  diferentes majorações"). The text does not say which component (fundo perdido or reembolsável) the cap trims, so the
  split (`fundoPerdido`, `reembolsavel`) is computed before the cap; type-3 ceilings of 1.3 f) are applied.
* Type 1 d) says the aid is "subsídio a fundo perdido"; 1.1 e) adds the PME majoration "através de subsídio reembolsável".
  We read e) as the special rule: in type 1 only the PME part is reimbursable.
* Art. 5 f): "desde que iniciados até 180 dias antes" may qualify only the studies (`execOkA`) or also the unfinished new
  construction (`execOkB`); the readings differ exactly for unfinished constructions begun more than 180 days before the
  application (`art5f_readings_differ`). The plural masculine "iniciados" does not settle it.
* Art. 7 m) "desde que ... não exceda" is a condition (the whole expense is ineligible above the limits), not a cap.
  Art. 7 e) and p) are caps measured on the eligible total that includes the capped item itself.
* Day periods (arts. 10–13) are counted as calendar days from the trigger day (start day excluded), on day numbers
  (`Date.toDays`); the portaria gives no counting rule. Year periods use `Law.Prazos.addMonths` (CC 279 c)).
* Art. 11 n.º 3 "interrompido": a new 90-day period runs from the answer to the request (`decisionDeadline`); the
  suspension reading (`decisionDeadlineSusp`) never ends later (`interruption_ge_suspension`).
* Art. 13 g): the 10/6-year insurance period is counted from the material conclusion of the project.

## Notes (not findings)
* Art. 6 n.os 2 and 3 are garbled in the DB: n.º 2 is headed "Cálculo da apreciação técnica" but only defines AE, AT, AS,
  and n.º 3 announces a table for AS but prints a second formula "AF = 0,4 AT + 0,6 AS" that contradicts n.º 1
  (`af_formulas_disagree`). The original table is missing; we encode n.º 1 and treat n.º 3 as a DB artefact.
* Art. 9 n.º 7 refers to "o prazo de quatro, seis e oito anos, previsto nos números 2 e 3"; the eight-year term is in n.º 5
  (n.º 3 is the 60 % cap). The terms are named explicitly, so the counting rule is unaffected.
* Art. 9 n.º 3 can only bind through the job majoration: without it the public contribution is at most 55 % (type 1) or
  60 % (types 2–3) (`cap_binds_only_via_jobs`).
* Graded-scheme cliffs: one cent of eligible investment above 600 000 € turns the type-1 5-point majoration on the whole
  project into a 10-point one on the environmental part only (`cliff_600k_total`), and above 2 500 000 € the fundo-perdido
  share falls from 80 % to 50 % (`cliff_2500k_fundo_perdido`: about 300 000 € less). Design choices, not errors.
* Art. 5 a) ii) requires an exploitation licence for modernisation of marine cultures, purification and expedition
  centres, but lists no licence for modernisation of freshwater (dulceaquícola) establishments, which a) i) covers for
  construction. We encode the text as written.
* Art. 5 e) (375 000 € for collective projects outside Lisboa e Vale do Tejo) subsumes d) for those projects.
* Art. 10 n.º 4: the proof that the silence is not imputable must be given within the same reply period.
* Art. 13 g) and i): the insurance and non-alienation periods coincide per asset type (buildings/installations 10 years,
  equipment 6) although "respectivamente" lists them in opposite orders (`insurance_matches_nonAlienation`).

## Findings
None.

## Left out
Art. 10 n.os 1–2 and art. 11 n.os 1–2 (where to apply, competence); art. 12 n.º 8 (optional advances); art. 13 a), b),
d), e), f), h), m) (general duties without a decidable condition, kept only as Bool inputs where relevant); anexo III (PME
definition, an input); art. 9 n.º 6 (IFAP publishes revision criteria).
-/

namespace Law.Acts.Portaria_1083_2000.P007
open Law

/-! ## Art. 5 — specific access conditions -/

/-- Kind of works the project concerns (art. 5 n.º 1 a)). -/
inductive Works
  | construction        -- construction of any listed establishment (a) i))
  | modernMarine        -- modernisation of marine cultures, purification or expedition centres (a) ii))
  | modernPackaging     -- modernisation of fish packaging units (a) iii))
  | modernOther         -- other modernisation (e.g. freshwater establishments): no licence listed
  deriving DecidableEq, Repr

/-- What, if anything, was started before the application (art. 5 n.º 1 f)). -/
inductive Started
  | nothing
  | works
  | unfinishedNewConstruction
  | studies7p
  deriving DecidableEq, Repr

structure Art5Input where
  works : Works
  installAuth : Bool
  exploitLicence : Bool
  labourLicence : Bool
  projectAltersTitle : Bool
  alterationsAuthorisedDGPA : Bool
  landRightYears : Nat
  publicMaritimeDomain : Bool
  investment : Cents
  equipmentModernisation : Bool
  collective : Bool
  inLVT : Bool
  started : Started
  daysStartedBeforeApplication : Nat
  pin : Bool
  deriving Repr

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 a) (vigor 2006-12-23). Installation authorisation for construction
(waived for PIN by n.º 2), exploitation licence or labour licence for modernisation. -/
def condA (x : Art5Input) : Bool :=
  match x.works with
  | .construction => x.pin || x.installAuth
  | .modernMarine => x.exploitLicence
  | .modernPackaging => x.labourLicence
  | .modernOther => true

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 b) (vigor 2006-12-23). Changes to the authorisation or licence
foreseen in the project must be authorised by the DGPA. -/
def condB (x : Art5Input) : Bool := !x.projectAltersTitle || x.alterationsAuthorisedDGPA

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 c) (vigor 2006-12-23). Minimum years of ownership or right of use:
10, or 5 on the public maritime domain. -/
def minLandYears (publicMaritime : Bool) : Nat := if publicMaritime then 5 else 10

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 2 (vigor 2006-12-23). Condition c), waived for PIN projects. -/
def condC (x : Art5Input) : Bool := x.pin || decide (minLandYears x.publicMaritimeDomain ≤ x.landRightYears)

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 d) e) (vigor 2006-12-23). Investment strictly above 25 000 €
(15 000 € for equipment modernisation) and, for collective investments outside Lisboa e Vale do Tejo, above 375 000 €. -/
def condDE (x : Art5Input) : Bool :=
  decide ((if x.equipmentModernisation then 1500000 else 2500000 : Int) < x.investment) &&
  (!(x.collective && !x.inLVT) || decide ((37500000 : Int) < x.investment))

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 f) (vigor 2006-12-23). Reading A: the 180-day limit qualifies only
the studies of art. 7 p). -/
def execOkA (x : Art5Input) : Bool :=
  match x.started with
  | .nothing => true
  | .works => false
  | .unfinishedNewConstruction => true
  | .studies7p => decide (x.daysStartedBeforeApplication ≤ 180)

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1 f) (vigor 2006-12-23). Reading B: the 180-day limit qualifies both
exceptions. -/
def execOkB (x : Art5Input) : Bool :=
  match x.started with
  | .nothing => true
  | .works => false
  | .unfinishedNewConstruction | .studies7p => decide (x.daysStartedBeforeApplication ≤ 180)

/-- Source: Portaria 1083/2000 [decreto] art. 5 n.º 1, n.º 2 (vigor 2006-12-23). All specific access conditions
(reading A or B of f)). -/
def accessOk (readingB : Bool) (x : Art5Input) : Bool :=
  condA x && condB x && condC x && condDE x && (if readingB then execOkB x else execOkA x)

theorem art5f_readings_differ (x : Art5Input) :
    execOkA x ≠ execOkB x ↔ (x.started = .unfinishedNewConstruction ∧ 180 < x.daysStartedBeforeApplication) := by
  cases h : x.started <;> simp [execOkA, execOkB, h] <;> omega

/-- PIN status removes exactly the dependence on the installation authorisation and on the land-right period. -/
theorem pin_ignores_install_and_land (x : Art5Input) (hp : x.pin = true) (b : Bool) (n : Nat) (rb : Bool) :
    accessOk rb { x with installAuth := b, landRightYears := n } = accessOk rb x := by
  simp [accessOk, condA, condC, condB, condDE, execOkA, execOkB, hp]

/-! ## Art. 6 — selection -/

/-- Source: Portaria 1083/2000 [decreto] art. 6 n.º 1 (vigor 2007-01-24). Ten times AF = 0,3 AE + 0,3 AT + 0,4 AS. -/
def af10 (ae tec sec : Nat) : Nat := 3 * ae + 3 * tec + 4 * sec

/-- Source: Portaria 1083/2000 [decreto] art. 6 n.º 3 (vigor 2007-01-24). Ten times the second formula printed in the
DB text, "AF = 0,4 AT + 0,6 AS" (kept only to show the clash with n.º 1). -/
def af10n3 (tec sec : Nat) : Nat := 4 * tec + 6 * sec

/-- Source: Portaria 1083/2000 [decreto] art. 6 n.º 4 (vigor 2007-01-24). Excluded unless at least 50 points in each of
AE, AT and AS. -/
def admitted (ae tec sec : Nat) : Bool := decide (50 ≤ ae) && decide (50 ≤ tec) && decide (50 ≤ sec)

inductive Group | lisboaValeTejo | otherMainland
  deriving DecidableEq, Repr

/-- Source: Portaria 1083/2000 [decreto] art. 6 n.º 5 (vigor 2007-01-24). Two ranking groups by location. -/
def group (inLVT : Bool) : Group := if inLVT then .lisboaValeTejo else .otherMainland

structure Candidate where
  ae : Nat
  tec : Nat
  sec : Nat
  inLVT : Bool

/-- Source: Portaria 1083/2000 [decreto] art. 6 n.º 1, n.º 5 (vigor 2007-01-24). `a` is ranked before `b`: both admitted,
same group, higher AF. -/
def rankedBefore (a b : Candidate) : Bool :=
  admitted a.ae a.tec a.sec && admitted b.ae b.tec b.sec && group a.inLVT == group b.inLVT &&
  decide (af10 b.ae b.tec b.sec < af10 a.ae a.tec a.sec)

theorem admitted_af_ge_50 (ae tec sec : Nat) (h : admitted ae tec sec = true) : 500 ≤ af10 ae tec sec := by
  simp [admitted] at h; unfold af10; omega

theorem af_formulas_disagree : af10 50 100 100 ≠ af10n3 100 100 := by decide

/-! ## Arts. 7 and 8 — eligible and non-eligible expenses -/

/-- The headings of art. 7 a) to p). -/
inductive Item7
  | a_buildings | b_landPrep | c_machinery | d_internalHandling | e_atpVehicles | f_it | g_hydraulic | h_quality
  | i_automation | j_energy | l_effluents | m_watchman | n_social | o_serviceBoats | p_general | unlisted
  deriving DecidableEq, Repr

structure Expense where
  item : Item7
  amount : Cents
  landPurchase : Bool
  officeMaterial : Bool
  provisionalWorksUnrelated : Bool
  externalTransport : Bool
  operatingCost : Bool
  taxAmortisationMonths : Nat
  eggsJuvenilesBreeders : Bool
  prefinancingOrWorkingCapital : Bool
  leasedOrLongRental : Bool
  purchaseOptionExercisedAndPaid : Bool
  recoverableVAT : Bool
  maintenance : Bool
  secondHand : Bool
  watchmanInsideArea : Bool
  watchmanAreaM2 : Nat

/-- Source: Portaria 1083/2000 [decreto] art. 7 m) (vigor 2003-02-16). Watchman's housing: inside the unit's area and
not above 30 000 € nor 400 € per m². -/
def watchmanOk (e : Expense) : Bool :=
  e.watchmanInsideArea && decide (e.amount ≤ 3000000) && decide (e.amount ≤ 40000 * (e.watchmanAreaM2 : Int))

/-- Source: Portaria 1083/2000 [decreto] art. 7 (vigor 2003-02-16). Listed in a) to p) (m) subject to its conditions). -/
def listed7 (e : Expense) : Bool :=
  match e.item with
  | .unlisted => false
  | .m_watchman => watchmanOk e
  | _ => true

/-- Source: Portaria 1083/2000 [decreto] art. 8 (vigor 2001-02-03). Exclusions a) to m); d) spares the vehicles of art. 7
e); f) goods amortisable in a year or less; i) leasing unless the purchase option is exercised and paid by the request
for payment of the balance. -/
def excluded8 (e : Expense) : Bool :=
  e.landPurchase || e.officeMaterial || e.provisionalWorksUnrelated ||
  (e.externalTransport && e.item != .e_atpVehicles) || e.operatingCost ||
  decide (e.taxAmortisationMonths ≤ 12) || e.eggsJuvenilesBreeders || e.prefinancingOrWorkingCapital ||
  (e.leasedOrLongRental && !e.purchaseOptionExercisedAndPaid) || e.recoverableVAT || e.maintenance || e.secondHand

/-- Source: Portaria 1083/2000 [decreto] art. 7 (vigor 2003-02-16). Eligible: listed in art. 7 and not excluded by
art. 8. -/
def eligible (e : Expense) : Bool := listed7 e && !excluded8 e

/-- Source: Portaria 1083/2000 [decreto] art. 7 e) p) (vigor 2003-02-16). Vehicles `v` at most 20 % of the eligible
investment, general expenses `g` at most 12 % of the eligible expenses; `r` is the rest. -/
def withinCaps (r v g : Cents) : Prop :=
  v * 100000 ≤ scaled (r + v + g) 20000 ∧ g * 100000 ≤ scaled (r + v + g) 12000

/-- Because the base includes the capped item, the 20 % vehicle cap is a 25 % cap on everything else, and the 12 % cap on
general expenses is 12/88 of everything else. -/
theorem caps_on_rest (r v g : Cents) :
    withinCaps r v g ↔ (4 * v ≤ r + g ∧ 22 * g ≤ 3 * (r + v)) := by
  unfold withinCaps scaled Cents at *; omega

/-! ## Art. 9 — nature and amount of the aid -/

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1 (vigor 2013-08-03). Type 1 up to 600 000 €, type 2 up to
2 500 000 €, type 3 above (eligible investment). -/
def projectType (elig : Cents) : Nat :=
  if elig ≤ 60000000 then 1 else if elig ≤ 250000000 then 2 else 3

structure Art9Input where
  elig : Cents
  envElig : Cents          -- environmental / alternative-energy / innovative expenses (types 2–3 b))
  significantEnv : Bool    -- type 1 b): significant such components
  qualifiedJobs : Nat
  minWage : Cents          -- salário mínimo nacional for industry (parameter)
  pme : Bool               -- anexo III

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 a), 1.2 a), 1.3 a) (vigor 2013-08-03). State 5 % + IFOP 35 %. -/
def baseAid (x : Art9Input) : Int := scaled x.elig 5000 + scaled x.elig 35000

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 b), 1.2 b), 1.3 b) (vigor 2013-08-03). National majoration: +5
points on the whole project (type 1), +10 points on the environmental/energy/innovation expenses (types 2–3). -/
def envMaj (x : Art9Input) : Int :=
  if projectType x.elig = 1 then (if x.significantEnv then scaled x.elig 5000 else 0)
  else scaled x.envElig 10000

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 c), 1.2 c), 1.3 c) (vigor 2013-08-03). 24 × minimum wage per
qualified job created (in 10⁻⁵ cent). -/
def jobsMaj (x : Art9Input) : Int := (x.qualifiedJobs : Int) * 24 * x.minWage * 100000

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 e), 1.2 e), 1.3 e) (vigor 2013-08-03). PME: IFOP +10 points as a
reimbursable subsidy. -/
def pmeMaj (x : Art9Input) : Int := if x.pme then scaled x.elig 10000 else 0

def uncapped (x : Art9Input) : Int := baseAid x + envMaj x + jobsMaj x + pmeMaj x

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 3, n.º 1.3 f) (vigor 2013-08-03). Public contribution capped at 60 %
of the eligible investment and, for type 3, at 3 000 000 €. -/
def totalAid (x : Art9Input) : Int :=
  let c := min (uncapped x) (scaled x.elig 60000)
  if projectType x.elig = 3 then min c (300000000 * 100000) else c

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 d), 1.2 d), 1.3 d) (vigor 2013-08-03). Fundo-perdido share of the
non-PME aid: 100 %, 80 %, 50 %. -/
def fpShare : Nat → Int
  | 1 => 100000
  | 2 => 80000
  | _ => 50000

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.3 f) (vigor 2013-08-03). Fundo perdido (before the 60 % cap); type 3
at most 1 500 000 €. -/
def fundoPerdido (x : Art9Input) : Int :=
  let fp := (baseAid x + envMaj x + jobsMaj x) * fpShare (projectType x.elig) / 100000
  if projectType x.elig = 3 then min fp (150000000 * 100000) else fp

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 1.1 d) e), 1.2 d) e), 1.3 d) e) (vigor 2013-08-03). Reimbursable
part (before the 60 % cap): the rest of the split plus the PME majoration. -/
def reembolsavel (x : Art9Input) : Int :=
  baseAid x + envMaj x + jobsMaj x - fundoPerdido x + pmeMaj x

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 4 (vigor 2013-08-03). PIN projects: n.º 1 does not apply, the aid is
fixed by the despacho of art. 11 n.º 2. -/
def aidUnderN1 (pin : Bool) (x : Art9Input) : Option Int := if pin then none else some (totalAid x)

theorem total_le_60 (x : Art9Input) : totalAid x ≤ scaled x.elig 60000 := by
  unfold totalAid
  simp only []
  split
  · exact Int.le_trans (Int.min_le_left _ _) (Int.min_le_right _ _)
  · exact Int.min_le_right _ _

/-- Without the job majoration the 60 % cap never binds: types 1 reach at most 55 %, types 2–3 at most 60 %. -/
theorem cap_binds_only_via_jobs (x : Art9Input) (hj : x.qualifiedJobs = 0) (he0 : 0 ≤ x.envElig)
    (he : x.envElig ≤ x.elig) : uncapped x ≤ scaled x.elig 60000 := by
  unfold uncapped baseAid envMaj jobsMaj pmeMaj scaled Cents at *
  rw [hj]
  have h0 : 0 ≤ x.elig := Int.le_trans he0 he
  split <;> split <;> (try split) <;> omega

def plain (elig : Cents) : Art9Input := ⟨elig, 0, false, 0, 0, false⟩

/-- One cent above 2 500 000 € the fundo perdido falls from 800 000 € to about 500 000 €. -/
theorem cliff_2500k_fundo_perdido :
    fundoPerdido (plain 250000000) = 80000000 * 100000 ∧
    fundoPerdido (plain 250000001) < 50000001 * 100000 := by decide

/-- One cent above 600 000 € a project with significant environmental components but only 100 000 € of such expenses
loses 20 000 € of aid. -/
theorem cliff_600k_total :
    totalAid ⟨60000000, 10000000, true, 0, 0, false⟩ = 27000000 * 100000 ∧
    totalAid ⟨60000001, 10000000, true, 0, 0, false⟩ < 25000001 * 100000 := by decide

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 2 (vigor 2013-08-03). Grace years of the interest-free loan: 3 above
50 000 € of investment, else 2. -/
def graceYears (invest : Cents) : Nat := if 5000000 < invest then 3 else 2

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 2, n.º 5 (vigor 2013-08-03). Maximum term in years: 6 or 4, or
exceptionally (reasoned request to IFAP granted) 8 or 6. -/
def loanTermYears (invest : Cents) (exceptional : Bool) : Nat :=
  if 5000000 < invest then (if exceptional then 8 else 6) else (if exceptional then 6 else 4)

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 7 (vigor 2013-08-03). The term runs from the payment date. -/
def loanEnd (payment : Date) (invest : Cents) (exceptional : Bool) : Date :=
  Law.Prazos.addMonths payment (12 * loanTermYears invest exceptional)

/-- Source: Portaria 1083/2000 [decreto] art. 9 n.º 2, n.º 7 (vigor 2013-08-03). Start of the repayment period. -/
def repaymentStart (payment : Date) (invest : Cents) : Date :=
  Law.Prazos.addMonths payment (12 * graceYears invest)

/-! ## Art. 10 — requests for clarification -/

/-- Source: Portaria 1083/2000 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Reply within 15 days unless another period is
fixed (day numbers). -/
def replyDeadline (request : Nat) (fixed : Option Nat) : Nat := request + fixed.getD 15

/-- Source: Portaria 1083/2000 [decreto] art. 10 n.º 4 (vigor 1900-01-01). No reply in time = withdrawal, unless the
promoter shows within the same period that it is not imputable to him. -/
def deemedWithdrawn (request : Nat) (fixed reply proofNotImputable : Option Nat) : Bool :=
  let dl := replyDeadline request fixed
  let ok (o : Option Nat) := match o with | some d => decide (d ≤ dl) | none => false
  !ok reply && !ok proofNotImputable

/-! ## Art. 11 — decision period -/

/-- Source: Portaria 1083/2000 [decreto] art. 11 n.º 3 (vigor 2003-02-16). 90 days from presentation of a complete
process; interrupted by a request, so a new 90-day period runs from its answer. `none` while incomplete. -/
def decisionDeadline (complete : Bool) (presentation : Nat) (lastAnswer : Option Nat) : Option Nat :=
  if complete then some (lastAnswer.getD presentation + 90) else none

/-- Source: Portaria 1083/2000 [decreto] art. 11 n.º 3 (vigor 2003-02-16). Suspension reading (one request on day `req`,
answered on day `ans`): the time already run is kept. -/
def decisionDeadlineSusp (presentation req ans : Nat) : Nat := ans + (90 - (req - presentation))

theorem interruption_ge_suspension (p req ans : Nat) :
    decisionDeadlineSusp p req ans ≤ (decisionDeadline true p (some ans)).getD 0 := by
  simp [decisionDeadlineSusp, decisionDeadline]

/-! ## Art. 12 — contract and payments -/

/-- Source: Portaria 1083/2000 [decreto] art. 12 n.º 1, n.º 2 (vigor 2003-02-16). Contract within 30 days of receipt of the
communication; otherwise the aid is lost unless non-imputability is proven within the 15 following days. -/
def aidLost (received : Nat) (signed proofNotImputable : Option Nat) : Bool :=
  let late := match signed with | some s => decide (received + 30 < s) | none => true
  let excused := match proofNotImputable with
    | some p => decide (received + 30 < p) && decide (p ≤ received + 45) | none => false
  late && !excused

/-- Source: Portaria 1083/2000 [decreto] art. 12 n.º 3, n.º 4, n.º 5 (vigor 2003-02-16). A payment needs regular tax and
social-security status and proof of the expenses; the first only after 25 % of the eligible investment is realised. -/
def paymentAllowed (regularised proofOfPayment isFirst : Bool) (realised elig : Cents) : Bool :=
  regularised && proofOfPayment && (!isFirst || decide (25 * elig ≤ 100 * realised))

/-- Source: Portaria 1083/2000 [decreto] art. 12 n.º 6, n.º 7 (vigor 2003-02-16). Cumulative payments proportional to the
realised investment, last instalment at least 10 % of the aid, reimbursable part only after the fundo perdido is paid. -/
def scheduleOk (paidCum aid realised elig last : Cents) (reimbReleased : Bool) (fpPaid fpTotal : Cents) : Bool :=
  decide (paidCum * elig ≤ aid * realised) && decide (10 * aid ≤ 100 * last) &&
  (!reimbReleased || decide (fpTotal ≤ fpPaid))

/-! ## Art. 13 — obligations of the promoters -/

/-- Source: Portaria 1083/2000 [decreto] art. 13 c) (vigor 1900-01-01). Start within 180 days of the contract. -/
def startBy (contract : Date) : Date := contract.addDays 180

/-- Source: Portaria 1083/2000 [decreto] art. 13 c) (vigor 1900-01-01). Complete within two years of the start. -/
def completeBy (start : Date) : Date := Law.Prazos.addMonths start 24

inductive Asset | building | equipment
  deriving DecidableEq, Repr

/-- Source: Portaria 1083/2000 [decreto] art. 13 g) (vigor 1900-01-01). Insurance kept 10 years (buildings) or 6
(equipment), at least for the aid granted to them. -/
def insuranceYears : Asset → Nat
  | .building => 10
  | .equipment => 6

/-- Source: Portaria 1083/2000 [decreto] art. 13 i) (vigor 1900-01-01). No alienation without authorisation for 6 years
(equipment) or 10 (installations) from acquisition or end of works. -/
def nonAlienationYears : Asset → Nat
  | .equipment => 6
  | .building => 10

/-- Source: Portaria 1083/2000 [decreto] art. 13 g) i) (vigor 1900-01-01). End dates of both periods. -/
def insuredUntil (a : Asset) (conclusion : Date) : Date := Law.Prazos.addMonths conclusion (12 * insuranceYears a)
def noAlienationUntil (a : Asset) (acqOrEndWorks : Date) : Date :=
  Law.Prazos.addMonths acqOrEndWorks (12 * nonAlienationYears a)

/-- Source: Portaria 1083/2000 [decreto] art. 13 j) (vigor 1900-01-01). Report within one year of material conclusion. -/
def reportBy (conclusion : Date) : Date := Law.Prazos.addMonths conclusion 12

/-- Source: Portaria 1083/2000 [decreto] art. 13 l) (vigor 1900-01-01). With reimbursable aid, the fiscal returns copy is
due on 30 June of every year falling in the repayment period (art. 9 n.º 2, n.º 7). -/
def fiscalCopyDue (payment : Date) (invest : Cents) (exceptional : Bool) (y : Nat) : Bool :=
  let d : Date := ⟨y, 6, 30⟩
  decide (repaymentStart payment invest ≤ d) && decide (d ≤ loanEnd payment invest exceptional)

theorem insurance_matches_nonAlienation (a : Asset) : insuranceYears a = nonAlienationYears a := by
  cases a <;> rfl

end Law.Acts.Portaria_1083_2000.P007
