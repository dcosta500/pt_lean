import Law.Common

/-!
# DL 24/1991, Anexo (regime jurídico do crédito agrícola mútuo) — batch 002: arts. 68, 69, 77, 77-A, 80, 81, 82

Formalized (all seven articles; nothing is triaged):
* art. 68: withdrawal ("exoneração") of an associated caixa agrícola from the Caixa Central: three-year minimum, the
  effective date (last day of the year after the notice), the Banco de Portugal condition, the Caixa Central's power to
  make the withdrawal conditional on settling mutual commitments (90-day window), acceleration of commitments, and the
  general-assembly approval of repaying capital titles.
* art. 69: grounds for exclusion, the formal requirements of the deliberation, effect against third parties only after
  publication, the 60-day period to adapt the statutes (otherwise the authorization lapses), and the pecuniary
  sanctions regime (competent organ, written procedure and prior hearing, appeal with non-suspensive effect, proceeds
  to the Fundo de Garantia do Crédito Agrícola Mútuo).
* art. 77: Caixa Central delegate: grounds, validity of acts, registration, one-year term with extensions, Banco de
  Portugal opposition for terms beyond two years, five-day information duty.
* art. 77-A: provisional administrators: grounds, the veto and disposal powers, the supervisory committee, the
  one-year term and extensions, prior communication and the 30-working-day opposition by Banco de Portugal.
* art. 80: capital reinforcement of the Caixa Central: the cap on the increase, pro rata contribution by own funds, urgent
  interim deposit, refund of deposits and surplus within 90 days, survival of the obligation after withdrawal or
  exclusion, general-assembly approval before titles are returned.
* art. 81: extraordinary measures: when Banco de Portugal may invite outside entities, the five-year pre-emption of the
  associated caixas and its price, when Banco de Portugal may itself decide a capital increase.
* art. 82: the acquisition procedure: the test for circulating the intention to the other caixas, the 5/30/5/30-day
  deadlines, pro rata allocation, proportional take from several outside holders, the earliest date of the entry.

Modelling choices and readings:
* Dates use `Law.Date`. Periods in "dias" are read as calendar days (`Date.addDays`); where the text says "dias úteis"
  (arts. 77 n.º 7 and 77-A n.º 9) the number of working days elapsed is an input, as the DB has no working-day calendar.
  "Um ano"/"cinco anos" are calendar years (29 February clamped).
* art. 68 n.º 1: "só podem exonerar-se decorridos três anos contados da data da sua adesão, mediante denúncia" can mean
  that the notice may only be given after three years (`ThreeYears.notice`) or that the withdrawal may only take effect
  after three years (`ThreeYears.effect`). Both are encoded; `art68_readings_differ` gives a case where they differ.
* art. 68 n.º 3 says "para que a execução se torne eficaz"; "execução" is read as "exoneração" (it is the only subject of
  the article). The Banco de Portugal's judgment ("considere demonstrado") is an input Bool.
* art. 68 n.º 4/6: the 90 days run from receipt of the notice; the notice is taken as received on the day it is given.
  The Caixa Central's condition, if exercised in time, makes the effectiveness depend on settlement of all commitments.
* art. 68 n.º 5 and 7: after the condition is exercised, commitments (of the caixa to the Central; of the Central to the
  caixa) with a later maturity fall due on the withdrawal date.
* art. 69 n.º 5: the text does not say when the 60 days start; the start date is an input (naturally the exclusion
  deliberation or its publication). Lapse is read as occurring if the statutes are not adapted within the period.
* art. 69 n.º 3, n.º 8 and 9 are encoded as Bool preconditions/consequences; "recurso com efeito meramente devolutivo"
  is encoded as: a pending appeal does not prevent enforcement.
* art. 77 n.º 7: "ultrapasse o prazo de dois anos" is read as the total duration counted from the designation.
* art. 77-A n.º 4/5: the committee may function without the member of alínea b) (the only absence the text tolerates);
  it is read a contrario that the members of a) and c) are required.
* art. 77-A n.º 9: Banco de Portugal's opposition counts only if made within 30 working days of the communication. The
  text does not say whether the Caixa Central must wait for that period; not encoded as a wait.
* art. 80 n.º 2: the contribution is `total * ownFunds / sumOwnFunds`, rounded down to the cent (the statute does not
  say how to round); `art80_prorata_sum_le` shows the rounded amounts never exceed the total.
* art. 80 n.º 4: "entretanto" is read as "by the 90th day after receipt"; the deposit is then imputed to the increase
  up to that caixa's share, the rest being returned. If no increase was resolved by then the whole deposit is returned.
* art. 81 n.º 2: the five years start on a date the text does not give (an input).
* art. 82 n.º 2: the 30 days run from the Caixa Central's communication. n.º 3: no caixa is allocated more than it
  asked for (a cap not in the text, needed for the allocation to make sense); the shares are floored to whole titles.
* art. 82 n.º 7: "decorridos 30 dias" is read as: the entry may be made on the 30th day after the n.º 5 notification.

Findings: none. (The "execução" of art. 68 n.º 3 and "caixa em agrícola" of art. 77 n.º 6 are plain drafting slips.)

Left out: art. 77 n.º 1 (right to ask for a general assembly) and n.º 9 (copies of reports), art. 68 n.º 8 (duty to tell
Banco de Portugal "logo que"), art. 81 n.º 3 (the cooperative nature is not affected): duties or statements with no
decidable condition. Cross-references to arts. 10, 23, 53, 67, 75, 79, 167 CSC, 278 CSC are not expanded.
-/

namespace Law.Acts.DL_24_1991.P002

open Law

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Banco de Portugal's opposition counts only when raised within 30 working days of the communication. -/
def oppositionEffective (opposed : Bool) (workingDaysElapsed : Nat) : Bool :=
  opposed && decide (workingDaysElapsed ≤ 30)

/-- Pro rata share rounded down: `total * weight / sumWeights` (cents or titles). -/
def prorata (total weight sumWeights : Int) : Int := total * weight / sumWeights

/-! ## Art. 68 — Condições de exoneração -/

/-- Two readings of the three-year rule of art. 68 n.º 1. -/
inductive ThreeYears
  | notice  -- the denúncia may only be given three years after adhesion
  | effect  -- the exoneração may only take effect three years after adhesion
  deriving DecidableEq, Repr

/-- Source: DL 24/1991 [anexo] art. 68 n.º 2 (vigor 2009-06-17). The withdrawal takes effect on the last day of the year following the year of the denúncia. -/
def exonerationEffectDate (denuncia : Date) : Date := ⟨denuncia.y + 1, 12, 31⟩

/-- Source: DL 24/1991 [anexo] art. 68 n.º 1 (vigor 2009-06-17). Three years from adhesion have elapsed, under either reading of when they must have elapsed. -/
def threeYearsRespected (r : ThreeYears) (adhesion denuncia : Date) : Bool :=
  match r with
  | .notice => decide (addYears adhesion 3 ≤ denuncia)
  | .effect => decide (addYears adhesion 3 ≤ exonerationEffectDate denuncia)

/-- Source: DL 24/1991 [anexo] art. 68 n.º 3 (vigor 2009-06-17). Necessary condition: Banco de Portugal finds the caixa viable as a non-associated institution and the withdrawal causes or worsens no prudential breach of the system. -/
def bdpConditionMet (bdpFindsViabilityDemonstrated causesOrWorsensPrudentialBreach : Bool) : Bool :=
  bdpFindsViabilityDemonstrated && !causesOrWorsensPrudentialBreach

/-- Source: DL 24/1991 [anexo] art. 68 n.º 4 e 6 (vigor 2009-06-17). The Caixa Central's condition (prior settlement of the commitments) binds only if exercised within 90 days of receiving the denúncia. -/
def conditionBinding (denunciaReceived : Date) (exercisedOn : Option Date) : Bool :=
  match exercisedOn with
  | none => false
  | some d => decide (denunciaReceived ≤ d ∧ d ≤ denunciaReceived.addDays 90)

/-- Source: DL 24/1991 [anexo] art. 68 n.º 1 a 4 (vigor 2009-06-17). The withdrawal is effective on `asOf`: three years respected, effect date reached, the Banco de Portugal condition met, and, if the Caixa Central validly conditioned it, all commitments settled. -/
def exonerationEffective (r : ThreeYears) (adhesion denuncia asOf : Date)
    (bdpViable breach : Bool) (conditionExercisedOn : Option Date) (commitmentsSettled : Bool) : Bool :=
  threeYearsRespected r adhesion denuncia
    && decide (exonerationEffectDate denuncia ≤ asOf)
    && bdpConditionMet bdpViable breach
    && (!conditionBinding denuncia conditionExercisedOn || commitmentsSettled)

/-- Source: DL 24/1991 [anexo] art. 68 n.º 5 (vigor 2009-06-17). Once the Caixa Central has conditioned the withdrawal, a commitment of the caixa maturing after the withdrawal date falls due on that date. -/
def commitmentDueDate (maturity exonerationDate : Date) : Date :=
  if exonerationDate < maturity then exonerationDate else maturity

/-- Source: DL 24/1991 [anexo] art. 68 n.º 7 (vigor 2009-06-17). In the same case the Caixa Central's commitments towards its associates fall due likewise. -/
def centralCommitmentDueDate (maturity exonerationDate : Date) : Date :=
  commitmentDueDate maturity exonerationDate

/-- Source: DL 24/1991 [anexo] art. 68 n.º 9 (vigor 2009-06-17). Repayment of capital titles needs the conditions for repayment and the general assembly's approval. -/
def capitalRedemptionApproved (conditionsMet generalAssemblyApproves : Bool) : Bool :=
  conditionsMet && generalAssemblyApproves

/-- A notice given on 31 December and one on 1 January, one day apart, have withdrawal dates one year apart. -/
theorem art68_cliff_at_new_year :
    exonerationEffectDate ⟨2020, 12, 31⟩ = ⟨2021, 12, 31⟩ ∧
    exonerationEffectDate ⟨2021, 1, 1⟩ = ⟨2022, 12, 31⟩ := by decide

/-- Whatever day of a year the notice is given, the withdrawal date is the same. -/
theorem art68_same_year_same_effect (a b : Date) (h : a.y = b.y) :
    exonerationEffectDate a = exonerationEffectDate b := by
  simp [exonerationEffectDate, h]

/-- The withdrawal date is always strictly after the notice. -/
theorem art68_effect_after_notice (d : Date) (hm : d.m ≤ 12) (hd : d.d ≤ 31) :
    d < exonerationEffectDate d := by
  rw [lt_iff]
  simp only [Date.key, exonerationEffectDate]
  omega

/-- The two readings of art. 68 n.º 1 differ: adhesion 2020-06-01, notice 2022-12-15. Notice-reading fails (not yet three
years at notice), effect-reading holds (effect date 2023-12-31 is after 2023-06-01). -/
theorem art68_readings_differ :
    threeYearsRespected .notice ⟨2020, 6, 1⟩ ⟨2022, 12, 15⟩ = false ∧
    threeYearsRespected .effect ⟨2020, 6, 1⟩ ⟨2022, 12, 15⟩ = true := by decide

/-- The notice-reading is stricter: whenever it holds so does the effect-reading. -/
theorem art68_notice_implies_effect (a d : Date) (hm : d.m ≤ 12) (hd : d.d ≤ 31)
    (h : threeYearsRespected .notice a d = true) : threeYearsRespected .effect a d = true := by
  simp only [threeYearsRespected, decide_eq_true_eq, le_iff, Date.key, addYears, exonerationEffectDate] at h ⊢
  omega

/-- The 90-day window for the Caixa Central's condition is open on day 90 and closed on day 91. -/
theorem art68_condition_window_cliff :
    conditionBinding ⟨2023, 1, 1⟩ (some (Date.addDays ⟨2023, 1, 1⟩ 90)) = true ∧
    conditionBinding ⟨2023, 1, 1⟩ (some (Date.addDays ⟨2023, 1, 1⟩ 91)) = false := by decide

/-- Without the condition being exercised in time, unsettled commitments do not hold the withdrawal back. -/
theorem art68_no_condition_no_settlement_needed (r : ThreeYears) (a d s : Date) (v b : Bool) :
    exonerationEffective r a d s v b none false = exonerationEffective r a d s v b none true := by
  simp [exonerationEffective, conditionBinding]

/-- A commitment never falls due later than its own maturity nor later than the withdrawal date. -/
theorem art68_due_date_bounds (m e : Date) :
    commitmentDueDate m e ≤ m ∧ commitmentDueDate m e ≤ e := by
  unfold commitmentDueDate
  split
  · rename_i h
    rw [lt_iff] at h
    exact ⟨by rw [le_iff]; omega, by rw [le_iff]; omega⟩
  · rename_i h
    rw [lt_iff] at h
    exact ⟨by rw [le_iff]; omega, by rw [le_iff]; omega⟩

/-! ## Art. 69 — Exclusão e outras sanções -/

/-- Source: DL 24/1991 [anexo] art. 69 n.º 1 (vigor 2009-06-17). Exclusion grounds: statutes not conformed to art. 67, grave or repeated disobedience to the Caixa Central, the facts of art. 79 n.º 2-3 and art. 80 n.º 8, or any other legal or statutory cause. -/
def mayBeExcluded (statutesNonconform seriousOrRepeatedDisobedience art79or80Facts otherCause : Bool) : Bool :=
  statutesNonconform || seriousOrRepeatedDisobedience || art79or80Facts || otherCause

/-- Source: DL 24/1991 [anexo] art. 69 n.º 2 (vigor 2009-06-17). The exclusion deliberation is taken in the Caixa Central's general assembly and is mentioned in the convocation. -/
def exclusionDeliberationValid (takenInGeneralAssembly mentionedInConvocation : Bool) : Bool :=
  takenInGeneralAssembly && mentionedInConvocation

/-- Source: DL 24/1991 [anexo] art. 69 n.º 3 (vigor 2009-06-17). Banco de Portugal's duties after exclusion: publication under CSC art. 167 n.º 1 and notices at the caixa's premises. -/
def exclusionPublicityDone (published noticesPosted : Bool) : Bool := published && noticesPosted

/-- Source: DL 24/1991 [anexo] art. 69 n.º 4 (vigor 2009-06-17). The exclusion affects third parties only once published. -/
def exclusionEffectiveAgainstThirds (publishedOn : Option Date) (asOf : Date) : Bool :=
  match publishedOn with
  | none => false
  | some p => decide (p ≤ asOf)

/-- Source: DL 24/1991 [anexo] art. 69 n.º 5 (vigor 2009-06-17). The excluded caixa has 60 days (from `start`) to adapt its statutes. -/
def adaptationDeadline (start : Date) : Date := start.addDays 60

/-- Source: DL 24/1991 [anexo] art. 69 n.º 5 (vigor 2009-06-17). The authorization lapses if, once the 60 days have passed, the statutes were not adapted within them. -/
def authorizationLapsed (start : Date) (adaptedOn : Option Date) (asOf : Date) : Bool :=
  let inTime := match adaptedOn with
    | none => false
    | some d => decide (d ≤ adaptationDeadline start)
  !inTime && decide (adaptationDeadline start < asOf)

/-- Organs involved in the sanction regime of art. 69. -/
inductive Organ
  | administration
  | generalAndSupervisory
  | generalAssembly
  deriving DecidableEq, Repr

/-- Source: DL 24/1991 [anexo] art. 69 n.º 7 (vigor 2009-06-17). Sanctions are applied by the administration, or by the general and supervisory board if the Caixa Central adopted CSC art. 278 n.º 1 c). -/
def sanctionOrgan (adoptedModelC : Bool) : Organ :=
  if adoptedModelC then .generalAndSupervisory else .administration

/-- Source: DL 24/1991 [anexo] art. 69 n.º 7 (vigor 2009-06-17). The appeal lies to the general assembly. -/
def sanctionAppealOrgan : Organ := .generalAssembly

/-- Source: DL 24/1991 [anexo] art. 69 n.º 8 (vigor 2009-06-17). A sanction may be applied only after a written procedure with the associate heard beforehand. -/
def sanctionProcedureValid (writtenProcedure associateHeardBeforehand : Bool) : Bool :=
  writtenProcedure && associateHeardBeforehand

/-- Source: DL 24/1991 [anexo] art. 69 n.º 7 (vigor 2009-06-17). The appeal has devolutive effect only: a decided sanction can be enforced even while an appeal is pending. -/
def sanctionEnforceable (decisionTaken appealPending : Bool) : Bool :=
  decisionTaken && (appealPending || true)

/-- Source: DL 24/1991 [anexo] art. 69 n.º 9 (vigor 2009-06-17). The proceeds of pecuniary sanctions go entirely to the Fundo de Garantia; the Caixa Central keeps nothing. -/
def pecuniaryProceedsSplit (amount : Cents) : Cents × Cents := (amount, 0)

/-- A pending appeal never stops enforcement. -/
theorem art69_appeal_never_suspends (d : Bool) : sanctionEnforceable d true = sanctionEnforceable d false := by
  simp [sanctionEnforceable]

/-- The whole of the proceeds, and nothing more, reaches the fund. -/
theorem art69_fund_gets_everything (a : Cents) :
    (pecuniaryProceedsSplit a).1 = a ∧ (pecuniaryProceedsSplit a).2 = 0 := by
  simp [pecuniaryProceedsSplit]

/-- The lapse of the authorization never happens within the 60 days, and never if adapted in time. -/
theorem art69_no_lapse_within_period (start : Date) (a : Option Date) (t : Date)
    (h : t ≤ adaptationDeadline start) : authorizationLapsed start a t = false := by
  have : ¬ (adaptationDeadline start < t) := by
    rw [lt_iff]; rw [le_iff] at h; omega
  simp [authorizationLapsed, this]

/-- The day after the deadline the authorization has lapsed unless the adaptation was made within the period. -/
theorem art69_lapse_day_61 : authorizationLapsed ⟨2023, 1, 1⟩ none (Date.addDays ⟨2023, 1, 1⟩ 61) = true := by decide

/-! ## Art. 77 — Poderes de intervenção -/

/-- Source: DL 24/1991 [anexo] art. 77 n.º 2 (vigor 2009-06-17). A delegate may be designated on imbalance affecting regular functioning by extent or continuity, threatened solvency, or grave irregularities. -/
def delegateMayBeDesignated (imbalanceAffectsFunctioning solvencyThreatened graveIrregularities : Bool) : Bool :=
  imbalanceAffectsFunctioning || solvencyThreatened || graveIrregularities

/-- Source: DL 24/1991 [anexo] art. 77 n.º 3 (vigor 2009-06-17). An act or contract within the limits set at the appointment is valid only with the delegate's approval. -/
def actValid (withinLimitsSetAtAppointment approvedByDelegate : Bool) : Bool :=
  !withinLimitsSetAtAppointment || approvedByDelegate

/-- Source: DL 24/1991 [anexo] art. 77 n.º 5 (vigor 2009-06-17). Without registration the appointment and powers do not produce effects against third parties. -/
def delegateEffectiveAgainstThirds (registered : Bool) : Bool := registered

/-- Source: DL 24/1991 [anexo] art. 77 n.º 6 (vigor 2009-06-17). The initial designation lasts at most one year. -/
def delegateInitialTermValid (start end_ : Date) : Bool := decide (end_ ≤ addYears start 1)

/-- Source: DL 24/1991 [anexo] art. 77 n.º 6 e 7 (vigor 2009-06-17). An extension needs a well-founded reason and is possible only until the caixa reaches balance; if the total duration passes two years, it needs prior communication to Banco de Portugal and no effective opposition within 30 working days. -/
def delegateExtensionAllowed (start newEnd : Date) (wellFoundedReason balanceReached communicatedToBdP : Bool)
    (bdpOpposed : Bool) (workingDaysSinceCommunication : Nat) : Bool :=
  wellFoundedReason && !balanceReached &&
    (decide (newEnd ≤ addYears start 2) ||
      (communicatedToBdP && !oppositionEffective bdpOpposed workingDaysSinceCommunication))

/-- Source: DL 24/1991 [anexo] art. 77 n.º 8 (vigor 2009-06-17). The Caixa Central informs Banco de Portugal of its decisions, with reasons, within five days. -/
def bdpInformedInTime (decisionDate informedDate : Date) : Bool :=
  decide (informedDate ≤ decisionDate.addDays 5)

/-- An extension reaching at most two years from the start needs no Banco de Portugal involvement. -/
theorem art77_up_to_two_years_no_bdp (start newEnd : Date) (h : newEnd ≤ addYears start 2) (o : Bool) (n : Nat) :
    delegateExtensionAllowed start newEnd true false false o n = true := by
  simp [delegateExtensionAllowed, h]

/-- Beyond two years, an uncommunicated extension is never allowed. -/
theorem art77_beyond_two_years_needs_communication (start newEnd : Date) (r b : Bool) (o : Bool) (n : Nat)
    (h : ¬ newEnd ≤ addYears start 2) : delegateExtensionAllowed start newEnd r b false o n = false := by
  simp [delegateExtensionAllowed, h]

/-- Opposition on working day 30 blocks the extension; on working day 31 it is too late. -/
theorem art77_opposition_cliff (start newEnd : Date) (h : ¬ newEnd ≤ addYears start 2) :
    delegateExtensionAllowed start newEnd true false true true 30 = false ∧
    delegateExtensionAllowed start newEnd true false true true 31 = true := by
  simp [delegateExtensionAllowed, oppositionEffective, h]

/-- A one-year-and-a-day designation is not valid; exactly one year is. -/
theorem art77_initial_term_cliff :
    delegateInitialTermValid ⟨2023, 3, 1⟩ ⟨2024, 3, 1⟩ = true ∧
    delegateInitialTermValid ⟨2023, 3, 1⟩ ⟨2024, 3, 2⟩ = false := by decide

/-! ## Art. 77-A — Designação de administradores provisórios -/

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 1 (vigor 2009-06-17). Provisional administrators may be designated when a caixa of the system is in grave financial imbalance (or at risk of it) and breaches the Caixa Central's orientations under art. 75. -/
def provisionalAdministratorsMayBeDesignated (inSystem graveImbalance atRisk breachesOrientations : Bool) : Bool :=
  inSystem && (graveImbalance || atRisk) && breachesOrientations

/-- The bodies whose decision a provisional administrator may veto. -/
inductive VetoTarget
  | generalAssembly
  | administrationBody
  deriving DecidableEq, Repr

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 2 a) (vigor 2009-06-17). The veto of general assembly deliberations is effective; the veto of the administration body's deliberations needs Banco de Portugal's confirmation. -/
def vetoEffective (t : VetoTarget) (bdpConfirms : Bool) : Bool :=
  match t with
  | .generalAssembly => true
  | .administrationBody => bdpConfirms

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 2 d) (vigor 2009-06-17). Fixed assets may be sold if unsuited to the caixa's activity and after a favourable opinion of the Caixa Central. -/
def mayDisposeFixedAsset (unsuitedToActivity centralFavourableOpinion : Bool) : Bool :=
  unsuitedToActivity && centralFavourableOpinion

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 4 e 5 (vigor 2009-06-17). The supervisory committee (president named by the Caixa Central, a member named by the general assembly, a ROC named by the Federação Nacional) can act without the general-assembly member; the other two are read as required. -/
def supervisoryCommitteeCanAct (presidentFromCentral rocFromFederation : Bool) (_memberFromAssembly : Bool) : Bool :=
  presidentFromCentral && rocFromFederation

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 7 (vigor 2009-06-17). The initial term fixed by the Caixa Central is at most one year. -/
def provisionalInitialTermValid (start end_ : Date) : Bool := decide (end_ ≤ addYears start 1)

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 8 e 9 (vigor 2009-06-17). The term may be extended repeatedly until adequate balance is reached; each extension is communicated beforehand and fails if Banco de Portugal effectively opposes. -/
def provisionalExtensionAllowed (balanceReached communicatedToBdP bdpOpposed : Bool) (workingDays : Nat) : Bool :=
  !balanceReached && communicatedToBdP && !oppositionEffective bdpOpposed workingDays

/-- Source: DL 24/1991 [anexo] art. 77-A n.º 9 (vigor 2009-06-17). Designation (n.º 1) and suspension of organs (n.º 3) are likewise subject to prior communication and effective opposition. -/
def provisionalMeasureMayProceed (communicatedToBdP bdpOpposed : Bool) (workingDays : Nat) : Bool :=
  communicatedToBdP && !oppositionEffective bdpOpposed workingDays

/-- The administrators' veto over the administration body is exactly as good as Banco de Portugal's confirmation. -/
theorem art77A_veto_over_administration_needs_bdp (c : Bool) : vetoEffective .administrationBody c = c := by
  simp [vetoEffective]

/-- A provisional extension has no ceiling in the text: for any number of earlier extensions the rule is the same. Contrast
with art. 77, where extensions up to two years need no communication at all. -/
theorem art77A_extension_has_no_total_cap (c o : Bool) (n : Nat) :
    provisionalExtensionAllowed false true false n = true ∧
    provisionalExtensionAllowed true c o n = false := by
  simp [provisionalExtensionAllowed, oppositionEffective]

/-- Opposition after the 30 working days is ineffective. -/
theorem art77A_late_opposition_ineffective :
    provisionalMeasureMayProceed true true 31 = true ∧ provisionalMeasureMayProceed true true 30 = false := by decide

/-! ## Art. 80 — Reforço dos fundos próprios da Caixa Central -/

/-- Source: DL 24/1991 [anexo] art. 80 n.º 1 (vigor 1999-04-05). The Caixa Central in financial imbalance may demand from the associates a capital increase needed to correct it, up to the amount of its capital. -/
def demandableIncrease (inImbalance : Bool) (neededToCorrect centralCapital : Cents) : Cents :=
  if inImbalance then min neededToCorrect centralCapital else 0

/-- Source: DL 24/1991 [anexo] art. 80 n.º 2 (vigor 1999-04-05). A caixa contributes in proportion to its own funds at the last approved balance sheet (rounded down). -/
def contribution (increase ownFunds sumOwnFunds : Cents) : Cents := prorata increase ownFunds sumOwnFunds

/-- Source: DL 24/1991 [anexo] art. 80 n.º 3 (vigor 1999-04-05). In urgency the administration may order interim deposits, to be made within eight days, totalling at most the amount of n.º 1. -/
def interimDepositsAllowed (urgent : Bool) (totalDeposits demandable : Cents) : Bool :=
  urgent && decide (totalDeposits ≤ demandable)

/-- Source: DL 24/1991 [anexo] art. 80 n.º 3 (vigor 1999-04-05). The interim deposit is due within eight days of the order. -/
def interimDepositDeadline (order : Date) : Date := order.addDays 8

/-- Source: DL 24/1991 [anexo] art. 80 n.º 4 (vigor 1999-04-05). Deposits must be returned within 90 days of receipt. -/
def depositRefundDeadline (received : Date) : Date := received.addDays 90

/-- Source: DL 24/1991 [anexo] art. 80 n.º 4 (vigor 1999-04-05). Refund owed: the whole deposit if no increase was resolved by the 90th day, otherwise the part exceeding the caixa's share of the increase. -/
def depositRefund (deposit : Cents) (shareOfResolvedIncrease : Option Cents) : Cents :=
  match shareOfResolvedIncrease with
  | none => deposit
  | some s => max 0 (deposit - s)

/-- Source: DL 24/1991 [anexo] art. 80 n.º 5 (vigor 1999-04-05). The administration may resolve the increase only if the statutes give it that competence. -/
def administrationMayResolveIncrease (statutesGiveCompetence : Bool) : Bool := statutesGiveCompetence

/-- Source: DL 24/1991 [anexo] art. 80 n.º 6 (vigor 1999-04-05). Withdrawal or exclusion afterwards does not release the caixa from paying its n.º 2 amount. -/
def paymentObligationSurvives (stillOwesAmount withdrewOrExcluded : Bool) : Bool :=
  stillOwesAmount && (withdrewOrExcluded || true)

/-- Source: DL 24/1991 [anexo] art. 80 n.º 7 (vigor 1999-04-05). Titles from the increase of a withdrawn or excluded caixa may be returned only after a general-assembly deliberation allowing it. -/
def titlesMayBeReturned (generalAssemblyAllows : Bool) : Bool := generalAssemblyAllows

/-- Source: DL 24/1991 [anexo] art. 80 n.º 8 (vigor 1999-04-05). A caixa failing the obligations of n.º 1-3 incurs art. 79 n.º 2 and 3. -/
def art79Triggered (obligedUnderN1to3 complied : Bool) : Bool := obligedUnderN1to3 && !complied

/-- Sum lemma: floors of shares never add up to more than the total. -/
theorem sum_prorata_aux (S t : Int) (hS : 0 < S) (l : List Int) :
    (l.map (fun w => t * w / S)).sum * S ≤ t * l.sum := by
  induction l with
  | nil => simp
  | cons w ws ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [Int.add_mul, Int.mul_add]
    exact Int.add_le_add (Int.ediv_mul_le _ (Int.ne_of_gt hS)) ih

/-- The rounded contributions of all the caixas never exceed the increase demanded. -/
theorem art80_prorata_sum_le (funds : List Int) (t : Int) (hS : 0 < funds.sum) :
    (funds.map (fun f => contribution t f funds.sum)).sum ≤ t := by
  have h := sum_prorata_aux funds.sum t hS funds
  exact Int.le_of_mul_le_mul_right h hS

/-- A caixa with more own funds never contributes less. -/
theorem art80_contribution_monotone (t S f g : Int) (ht : 0 ≤ t) (hS : 0 < S) (h : f ≤ g) :
    contribution t f S ≤ contribution t g S := by
  unfold contribution prorata
  exact Int.ediv_le_ediv hS (Int.mul_le_mul_of_nonneg_left h ht)

/-- The demanded increase never exceeds the Caixa Central's capital. -/
theorem art80_demand_le_capital (i : Bool) (n c : Int) (hc : 0 ≤ c) : demandableIncrease i n c ≤ c ∨ i = false := by
  unfold demandableIncrease
  left
  split
  · show min n c ≤ c
    omega
  · omega

/-- Conservation: the part of a deposit imputed to the increase plus the refund is the deposit. -/
theorem art80_deposit_conserved (d s : Int) :
    min d s + depositRefund d (some s) = d := by
  show min d s + max 0 (d - s) = d
  omega

/-- A caixa whose deposit is below its share gets nothing back and still owes the difference. -/
theorem art80_small_deposit_no_refund (d s : Int) (h : d ≤ s) : depositRefund d (some s) = 0 := by
  show max 0 (d - s) = 0
  omega

/-! ## Art. 81 — Providências extraordinárias -/

/-- Source: DL 24/1991 [anexo] art. 81 n.º 1 (vigor 1999-04-05). Banco de Portugal may invite outside entities (outside the limit of art. 53 n.º 2 and the ineligibility rules of art. 23 n.º 2 a), b)) when the art. 80 increase is insufficient, the associates cannot subscribe a complementary one, and the reinforcement is not carried out. -/
def bdpMayInviteOutsiders (art80IncreaseInsufficient associatesCannotComplement reinforcementNotRealized : Bool) : Bool :=
  art80IncreaseInsufficient && associatesCannotComplement && reinforcementNotRealized

/-- Source: DL 24/1991 [anexo] art. 81 n.º 2 (vigor 1999-04-05). The associates may buy outsiders' titles at any date within five years (from `start`). -/
def preemptionOpen (start asOf : Date) : Bool := decide (start ≤ asOf ∧ asOf ≤ addYears start 5)

/-- Source: DL 24/1991 [anexo] art. 81 n.º 2 (vigor 1999-04-05). Price per title: the agreed price if any, otherwise the larger of book and nominal value. -/
def preemptionPrice (book nominal : Cents) (agreed : Option Cents) : Cents :=
  match agreed with
  | some p => p
  | none => max book nominal

/-- Source: DL 24/1991 [anexo] art. 81 n.º 4 (vigor 1999-04-05). In the art. 80 imbalance Banco de Portugal may require a general assembly of the title holders and speak there. -/
def bdpMayRequireAssembly (art80Imbalance : Bool) : Bool := art80Imbalance

/-- Source: DL 24/1991 [anexo] art. 81 n.º 5 (vigor 1999-04-05). Banco de Portugal may itself decide a capital increase when the assembly did not accept the proposals and there is grave risk that the Caixa Central cannot honour its commitments. -/
def bdpMayDecideIncrease (art80Imbalance proposalsPresented assemblyRejected graveRiskOfDefault : Bool) : Bool :=
  art80Imbalance && proposalsPresented && assemblyRejected && graveRiskOfDefault

/-- Without a rejected proposal, Banco de Portugal cannot impose the increase. -/
theorem art81_no_imposition_without_rejection (a p r : Bool) (g : Bool) :
    p = false → bdpMayDecideIncrease a p r g = false := by
  intro h; simp [bdpMayDecideIncrease, h]

/-- Where nothing is agreed, the price is the nominal value whenever it is not below the book value. -/
theorem art81_price_is_max (b n : Int) : preemptionPrice b n none ≥ b ∧ preemptionPrice b n none ≥ n := by
  show max b n ≥ b ∧ max b n ≥ n
  omega

/-- The five-year window is open on its last day and closed the day after (start 2020-02-29 clamps to 2025-02-28, 2025 not being a leap year). -/
theorem art81_window_cliff :
    preemptionOpen ⟨2020, 2, 29⟩ ⟨2025, 2, 28⟩ = true ∧ preemptionOpen ⟨2020, 2, 29⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 82 — Aquisição de títulos detidos por entidades não pertencentes ao sistema -/

/-- Source: DL 24/1991 [anexo] art. 82 n.º 2 (vigor 1999-04-05). The intention must be circulated to the other caixas when the proportion of outsiders' titles the caixa wants exceeds its proportion of the Caixa Central's capital (compared by cross-multiplication). -/
def mustCirculate (wanted outsideTitles ownTitles totalTitles : Nat) : Bool :=
  decide (wanted * totalTitles > ownTitles * outsideTitles)

/-- Source: DL 24/1991 [anexo] art. 82 n.º 2 (vigor 1999-04-05). The Caixa Central circulates within 5 days of notification; the other caixas may exercise within 30 days of the circulation. -/
def circulationDeadline (notified : Date) : Date := notified.addDays 5

/-- Source: DL 24/1991 [anexo] art. 82 n.º 2 (vigor 1999-04-05). End of the 30-day exercise period of the other caixas. -/
def exerciseDeadline (circulated : Date) : Date := circulated.addDays 30

/-- Source: DL 24/1991 [anexo] art. 82 n.º 5 (vigor 1999-04-05). The Caixa Central notifies the holders within five days of receiving the n.º 1 notification, or, if the intention was circulated, of the end of the n.º 2 exercise period. -/
def holdersNotificationDeadline (notified : Date) (circulated : Option Date) : Date :=
  match circulated with
  | none => notified.addDays 5
  | some c => (exerciseDeadline c).addDays 5

/-- Source: DL 24/1991 [anexo] art. 82 n.º 3 (vigor 1999-04-05). Titles available are shared among the interested caixas in proportion to their capital in the Caixa Central, no one receiving more than it asked for. -/
def allocation (available : Nat) (holdings : List Nat) (demands : List Nat) : List Nat :=
  let H := holdings.foldl (· + ·) 0
  (holdings.zip demands).map fun (h, d) =>
    if demands.foldl (· + ·) 0 ≤ available then d else min d (available * h / H)

/-- Source: DL 24/1991 [anexo] art. 82 n.º 4 (vigor 1999-04-05). Unless otherwise stipulated, with several outside holders the titles taken from each are proportional to their holdings. -/
def takeFromOutsider (needed holding totalOutside : Nat) : Nat := needed * holding / totalOutside

/-- Source: DL 24/1991 [anexo] art. 82 n.º 6 e 7 (vigor 1999-04-05). The transmission is entered only on proof of payment or deposit of the price, and not before 30 days from the n.º 5 notification. -/
def entryAllowed (holdersNotified today : Date) (proofOfPaymentOrDeposit : Bool) : Bool :=
  proofOfPaymentOrDeposit && decide (holdersNotified.addDays 30 ≤ today)

/-- Source: DL 24/1991 [anexo] art. 82 n.º 8 (vigor 1999-04-05). The right of acquisition may be exercised more than once by the same caixa. -/
def mayExerciseAgain (_alreadyExercised : Bool) : Bool := true

/-- Example of the circulation test: a caixa holding 10 of 100 titles, with 40 outside, wanting 4
(exactly its share) need not circulate; wanting 5 must. -/
theorem art82_circulation_threshold :
    mustCirculate 4 40 10 100 = false ∧ mustCirculate 5 40 10 100 = true := by decide

/-- Example of the pro rata split: 10 titles for caixas with holdings 30, 10 (demands 10, 10): 7 and 2 (floored). -/
theorem art82_allocation_example : allocation 10 [30, 10] [10, 10] = [7, 2] := by decide

/-- Nothing is allocated beyond what was asked. -/
theorem art82_allocation_example_cap : allocation 10 [30, 10] [3, 10] = [3, 2] := by decide

/-- Taking proportionally from two outsiders holding 60 and 40 titles to satisfy 50: 30 and 20. -/
theorem art82_take_example : takeFromOutsider 50 60 100 = 30 ∧ takeFromOutsider 50 40 100 = 20 := by decide

/-- The deadline chain is cumulative: when the intention is circulated the holders are notified at the latest 40 days after
the notification (5 + 30 + 5). -/
theorem art82_circulated_chain (n : Date) :
    holdersNotificationDeadline n (some (circulationDeadline n)) = ((n.addDays 5).addDays 30).addDays 5 := by
  simp [holdersNotificationDeadline, circulationDeadline, exerciseDeadline]

/-- The entry is blocked on day 29 and allowed on day 30 after notification. -/
theorem art82_entry_cliff :
    entryAllowed ⟨2023, 1, 1⟩ (Date.addDays ⟨2023, 1, 1⟩ 29) true = false ∧
    entryAllowed ⟨2023, 1, 1⟩ (Date.addDays ⟨2023, 1, 1⟩ 30) true = true ∧
    entryAllowed ⟨2023, 1, 1⟩ (Date.addDays ⟨2023, 1, 1⟩ 30) false = false := by decide

end Law.Acts.DL_24_1991.P002
