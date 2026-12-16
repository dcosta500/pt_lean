import Law.Common

/-!
# DL 143/2026, batch 007: INEM, I. P. (restructuring and organic law)

## Articles formalized
* decreto art. 3 (transitional rule): the 180-day deadline for revising DL 38/92, INEM's interim competence and the
  survival of DL 34/2012 art. 3 n.º 3 m)–n) until that revision.
* decreto art. 4 (independent evaluation): three-year deadline, the three recipients, the mandatory input.
* anexo art. 5 (conselho diretivo): composition, who proposes, three-year mandate renewable twice, holdover,
  group B remuneration, physicians without extra pay.
* anexo art. 6 f)–g): four-year strategic plan approved by both ministers; annual SIEM performance report.
* anexo art. 12 (intermediate management): 80 % / 65 % of the vogal's base pay, 40 % representation expenses,
  the physician derogation of n.º 6.
* anexo art. 13 n.º 2 a) (own revenue): the 2,5 % levy on the listed insurance branches, mainland policyholders.
* anexo art. 15 n.ºs 2–3 (multi-year financial projection): horizon of at least four years, the five contents,
  sent with the budget proposal to both ministers.
* anexo art. 19 (collection of the levy): transfer by day 10 of the second month after collection, the report
  within the next 10 days, ASF semester communications by 31 March / 30 September.

## Modelling choices and readings
* Entry into force: decreto art. 6, "primeiro dia do mês seguinte ao da sua publicação"; publication 2026-07-16
  (DR header), so 2026-08-01 (`entryIntoForce`). Art. 3 "no prazo de 180 dias" counted as calendar days from that
  date; art. 4 "três anos" as the same calendar day three years later.
* Rates in milli-percent (`Law.Rate`): 2,5 % = 2500, 80 % = 80000, 65 % = 65000, 40 % = 40000. Amounts are exact
  (`Law.scaled`, units of 10⁻⁵ cent); the statute says nothing about rounding.
* Art. 13 n.º 2 a): the «Vida» branch counts only "em caso de morte" (with complementary covers); the other
  branches count whole. "sediadas ou residentes no continente" is a `Bool` input on the policyholder.
* Art. 19 n.º 2 "Até ao dia 10 do segundo mês seguinte às cobranças": cobranças of month m (year y) are due on
  day 10 of month m+2; n.º 3 "Nos 10 dias seguintes ao termo do prazo" gives day 20 of that month.
* Judgment inputs (whether the revision of DL 38/92 has happened, whether a unit must be led by a physician) are
  `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 3: the 180-day deadline is not a sunset. INEM's interim competence (n.º 2) and the survival of DL 34/2012
  art. 3 n.º 3 m)–n) (n.º 3, and decreto art. 5 "sem prejuízo do disposto no n.º 3 do artigo 3.º") last until the
  revision whenever it happens (`interim_persists_after_deadline`).
* Art. 4 n.º 2 requires the results of the multi-year financial projection "desenvolvida nos termos e ao abrigo do
  artigo 16.º do anexo". Anexo art. 16 is about supports and subsidies to SIEM partners; the projection is in anexo
  art. 15 n.º 2. The description identifies the document uniquely, so the slip changes nothing (note, not finding).
* Anexo art. 15 n.º 3 speaks of "Os documentos estratégicos referidos no número anterior"; n.º 2 refers to one
  projection (and, in e), to the Plano Estratégico of art. 6 f)). Read as the projection; harmless.
* Art. 12: a diretor de serviço receives 80 % + 40 %·80 % = 112 % of the vogal's base pay
  (`director_total_exceeds_vogal_base`); a coordinator 91 %. The vogal's own representation expenses (EGP) are not
  in this batch, so no comparison of totals is claimed.
* Art. 6 f) fixes the plan horizon at four years; art. 15 n.º 2 requires a projection of at least four years that
  shows compatibility with that plan: consistent (`plan_horizon_fits_projection`).
* Left out: decreto art. 3 n.º 1/art. 4 n.º 1 duties of the Government beyond the deadlines; anexo art. 5 n.º 2
  reference to EGP arts. 12–13, art. 5 n.º 5 reference to DL 52/2022 art. 77 n.º 3 and art. 12 n.º 6 reference to
  DL 177/2009 art. 23 (modelled only as which regime applies); art. 6 a)–e) (organisational competences); art. 13
  n.ºs 1, 2 b)–e) (revenue heads with no amount); art. 15 n.º 1 (general sustainability duty).
-/

namespace Law.Acts.DL_143_2026.P007

open Law

/-! ## Entry into force and transitional deadlines (decreto arts. 3, 4) -/

/-- Source: DL 143/2026 [decreto] art. 6 (vigor 1900-01-01). Entry into force: first day of the month after
publication (2026-07-16, DR n.º 136/2026), i.e. 2026-08-01. -/
def entryIntoForce : Date := ⟨2026, 8, 1⟩

/-- Source: DL 143/2026 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Deadline for the Government to revise
DL 38/92: 180 days after entry into force. -/
def revisionDeadline : Date := entryIntoForce.addDays 180

theorem revisionDeadline_eq : revisionDeadline = ⟨2027, 1, 28⟩ := by decide +kernel

/-- Source: DL 143/2026 [decreto] art. 3 n.º 2 (vigor 1900-01-01). INEM exercises the DL 38/92 competences
until DL 38/92 is revised. -/
def inemHoldsDL38Competences (revised : Bool) : Bool := !revised

/-- Source: DL 143/2026 [decreto] art. 3 n.º 3 (vigor 1900-01-01). DL 34/2012 art. 3 n.º 3 m) and n) stay in
force until the revision of DL 38/92 (also decreto art. 5, revogation "sem prejuízo do disposto no n.º 3 do
artigo 3.º"). -/
def dl34Art3n3mnInForce (revised : Bool) : Bool := !revised

/-- The deadline is no sunset: missing it leaves both interim rules in place. -/
theorem interim_persists_after_deadline (today : Date) (_late : revisionDeadline < today) :
    inemHoldsDL38Competences false = true ∧ dl34Art3n3mnInForce false = true := ⟨rfl, rfl⟩

/-- Source: DL 143/2026 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Independent evaluation of governance,
financing and performance of INEM within three years after entry into force. -/
def evaluationDeadline : Date := { entryIntoForce with y := entryIntoForce.y + 3 }

/-- Recipients of the evaluation results. -/
inductive Recipient | financeMinister | healthMinister | assembly | other
  deriving DecidableEq, Repr

/-- Source: DL 143/2026 [decreto] art. 4 n.º 1-2 (vigor 1900-01-01). The evaluation is compliant when done by
the deadline, sent to the finance and health ministers and to the Assembleia da República, and (n.º 2) takes the
multi-year financial projection into account. -/
def evaluationCompliant (done : Date) (sentTo : List Recipient) (usesProjection : Bool) : Bool :=
  decide (done ≤ evaluationDeadline) && sentTo.contains .financeMinister && sentTo.contains .healthMinister &&
    sentTo.contains .assembly && usesProjection

theorem evaluation_needs_projection (d : Date) (r : List Recipient) :
    evaluationCompliant d r false = false := by simp [evaluationCompliant]

/-! ## Conselho diretivo (anexo art. 5) -/

inductive BoardRole | president | vicePresident | vogalClinicalDirector | vogalNurseDirector
  deriving DecidableEq, Repr

/-- Source: DL 143/2026 [anexo] art. 5 n.º 1 (vigor 1900-01-01). President, vice-president and two vogais, the
clinical director and the nurse director. -/
def boardComposition : List BoardRole :=
  [.president, .vicePresident, .vogalClinicalDirector, .vogalNurseDirector]

inductive Minister | health | finance
  deriving DecidableEq, Repr

/-- Source: DL 143/2026 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Designation by Council of Ministers resolution
on proposal of the health minister and, for the vice-president, also of the finance minister. -/
def proposers : BoardRole → List Minister
  | .vicePresident => [.health, .finance]
  | _ => [.health]

/-- Source: DL 143/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Mandate of three years, renewable twice for the
same period. -/
def mandateYears : Nat := 3
def maxRenewals : Nat := 2

/-- Source: DL 143/2026 [anexo] art. 5 n.º 3 (vigor 1900-01-01). A member may serve another mandate after
`served` mandates when at most two renewals have been used; members stay in office until the successor is
designated (holdover), unless they resign. -/
def mayBeRenewed (served : Nat) : Bool := served ≥ 1 && served ≤ maxRenewals
def inOfficeAfterTerm (successorDesignated resigned : Bool) : Bool := !successorDesignated && !resigned

theorem max_regular_tenure : (1 + maxRenewals) * mandateYears = 9 := rfl

theorem no_fourth_mandate : mayBeRenewed 3 = false := rfl

/-- Source: DL 143/2026 [anexo] art. 5 n.º 4-5 (vigor 1900-01-01). Remuneration under the Estatuto do Gestor
Público, public companies of group B; physician members may keep clinical activity (DL 52/2022 art. 77 n.º 3)
with no extra pay. -/
def egpGroup : Char := 'B'
def physicianExtraPay : Cents := 0

/-! ## Strategic plan and report (anexo art. 6 f)–g)) -/

/-- Source: DL 143/2026 [anexo] art. 6 f) (vigor 1900-01-01). Multi-year strategic plan with a four-year horizon,
approved by the finance and the health ministers. -/
def planHorizonYears : Nat := 4
def planApproved (horizon : Nat) (approvedBy : List Minister) : Bool :=
  horizon == planHorizonYears && approvedBy.contains .finance && approvedBy.contains .health

/-- Source: DL 143/2026 [anexo] art. 6 g) (vigor 1900-01-01). The SIEM performance report is published every
year: compliant if a report exists for each year. -/
def reportsCompliant (years : List Nat) (published : Nat → Bool) : Bool := years.all published

/-! ## Intermediate management pay (anexo art. 12) -/

inductive MgmtPost | serviceDirector | officeCoordinator
  deriving DecidableEq, Repr

/-- Source: DL 143/2026 [anexo] art. 12 n.º 1-3 (vigor 1900-01-01). Base pay as a share of the vogal's base pay:
diretor de serviço (1.º grau) 80 %, coordenador de gabinete (2.º grau) 65 %. -/
def baseShare : MgmtPost → Rate
  | .serviceDirector => 80000
  | .officeCoordinator => 65000

def grade : MgmtPost → Nat
  | .serviceDirector => 1
  | .officeCoordinator => 2

/-- Source: DL 143/2026 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Representation expenses: 40 % of the base pay
under n.º 3. -/
def representationShare : Rate := 40000

/-- Source: DL 143/2026 [anexo] art. 12 n.º 3-4, 6 (vigor 1900-01-01). Base pay and representation expenses in
units of 10⁻¹⁰ cent (two exact percentages) for vogal base pay `v`; `none` when the unit must be led by a
physician (n.º 6: DL 177/2009 art. 23 applies instead). -/
def mgmtPay (p : MgmtPost) (v : Cents) (physicianLedUnit : Bool) : Option (Int × Int) :=
  if physicianLedUnit then none
  else
    let base := scaled v (baseShare p) * 100000
    some (base, scaled (scaled v (baseShare p)) representationShare)

/-- Base plus representation of a director is 112 % of the vogal's base pay (units of 10⁻¹⁰ cent). -/
theorem director_total_exceeds_vogal_base (v : Cents) (hv : 0 < v) :
    mgmtPay .serviceDirector v false = some (v * 8000000000, v * 3200000000) ∧
    v * 10000000000 < v * 8000000000 + v * 3200000000 := by
  unfold Cents at *
  refine ⟨?_, by omega⟩
  simp only [mgmtPay, scaled, baseShare, representationShare, Bool.false_eq_true, if_false,
    Option.some.injEq, Prod.mk.injEq]
  constructor <;> omega

theorem higher_grade_higher_share : baseShare .officeCoordinator < baseShare .serviceDirector := by decide

/-! ## The 2,5 % insurance levy (anexo arts. 13 n.º 2 a), 19) -/

inductive Branch | lifeDeath | lifeOther | illness | accidents | landVehicles | motorLiability | other
  deriving DecidableEq, Repr

/-- Source: DL 143/2026 [anexo] art. 13 n.º 2 a) (vigor 1900-01-01). Branches subject to the levy: «Vida» in case
of death (with complementary covers), «Doença», «Acidentes», «Veículos terrestres», «Responsabilidade civil de
veículos terrestres a motor». -/
def leviable : Branch → Bool
  | .lifeDeath | .illness | .accidents | .landVehicles | .motorLiability => true
  | _ => false

/-- Source: DL 143/2026 [anexo] art. 13 n.º 2 a) (vigor 1900-01-01). Levy rate 2,5 %. -/
def levyRate : Rate := 2500

/-- Source: DL 143/2026 [anexo] art. 13 n.º 2 a) (vigor 1900-01-01). Levy on a premium (exact, 10⁻⁵ cent),
due only on leviable branches and contracts made by entities seated or resident on the mainland. -/
def levy (b : Branch) (mainland : Bool) (premium : Cents) : Int :=
  if leviable b && mainland then scaled premium levyRate else 0

theorem levy_offshore_zero (b : Branch) (p : Cents) : levy b false p = 0 := by simp [levy]

theorem levy_monotone (b : Branch) (m : Bool) (p q : Cents) (h : p ≤ q) : levy b m p ≤ levy b m q := by
  unfold Cents at *
  simp only [levy, scaled, levyRate]; split <;> omega

/-- Source: DL 143/2026 [anexo] art. 19 n.º 1-2 (vigor 1900-01-01). The insurer collects the levy with the
premium and transfers the monthly total, without deduction, to INEM's IGCP account. -/
def monthlyTransfer (collected : List Int) : Int := collected.foldl (· + ·) 0

/-- Calendar month `m + k` of year `y`, as (year, month). -/
def addMonths (y m k : Nat) : Nat × Nat :=
  let i := (m - 1) + k
  (y + i / 12, i % 12 + 1)

/-- Source: DL 143/2026 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Transfer deadline: day 10 of the second month
after the month of collection. -/
def transferDeadline (y m : Nat) : Date := let (y', m') := addMonths y m 2; ⟨y', m', 10⟩

/-- Source: DL 143/2026 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Statement of collections by branch and
confirmation of the transfer: within the 10 days after the n.º 2 deadline. -/
def statementDeadline (y m : Nat) : Date := (transferDeadline y m).addDays 10

theorem december_collections : transferDeadline 2026 12 = ⟨2027, 2, 10⟩ ∧
    statementDeadline 2026 12 = ⟨2027, 2, 20⟩ := by decide +kernel

/-- Source: DL 143/2026 [anexo] art. 19 n.º 4 (vigor 1900-01-01). ASF communicates to INEM the amounts collected
in the semester ending 31 December by 31 March, and in the semester ending 30 June by 30 September. -/
def asfDeadline (semesterEnd : Date) : Option Date :=
  if semesterEnd.m = 12 ∧ semesterEnd.d = 31 then some ⟨semesterEnd.y + 1, 3, 31⟩
  else if semesterEnd.m = 6 ∧ semesterEnd.d = 30 then some ⟨semesterEnd.y, 9, 30⟩
  else none

/-! ## Multi-year financial projection (anexo art. 15) -/

/-- Source: DL 143/2026 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Contents of the projection. -/
structure Projection where
  horizonYears : Nat
  ownRevenue : Bool        -- a), with emphasis on the insurance levy
  stateTransfers : Bool    -- b)
  expenditure : Bool       -- c) current and capital, by economic category
  risks : Bool             -- d)
  planCompatibility : Bool -- e) with the SIEM strategic plan

/-- Source: DL 143/2026 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Valid projection: horizon of at least four years
and all five contents ("designadamente", so these are a minimum). -/
def projectionValid (p : Projection) : Bool :=
  p.horizonYears ≥ 4 && p.ownRevenue && p.stateTransfers && p.expenditure && p.risks && p.planCompatibility

/-- Source: DL 143/2026 [anexo] art. 15 n.º 3 (vigor 1900-01-01). The projection goes with the budget proposal
and is sent to the finance and health ministers. -/
def budgetSubmissionCompliant (p : Projection) (attached : Bool) (sentTo : List Minister) : Bool :=
  projectionValid p && attached && sentTo.contains .finance && sentTo.contains .health

theorem plan_horizon_fits_projection (p : Projection) (h : p.horizonYears = planHorizonYears) :
    p.horizonYears ≥ 4 := by simp [h, planHorizonYears]

end Law.Acts.DL_143_2026.P007
