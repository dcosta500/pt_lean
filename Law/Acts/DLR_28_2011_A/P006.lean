import Law.Common

/-!
# Decreto Legislativo Regional n.º 28/2011/A (RAMPA, Açores) — batch 006

Articles formalized (context `decreto`): 22 (n.º 1, 4, 5, 7, 8), 23 n.º 4, 25, 75, 79 (n.º 1, 2, 3), 88, 92 (n.º 2, 3, 4,
6, 7, 8), 97 n.º 1, 105, 107, 110, 111, 112. Nothing triaged.

## Modelling choices and readings
* "No prazo de N anos a contar de X": deadline = same month and day N years later (last day of the month if that day
  does not exist); an act is on time when its date is `≤` the deadline. The statute does not say how periods are
  counted; this is a reading.
* Art. 88 n.º 1 "data da publicação do presente diploma" is an input date (the consolidated text carries amendments).
* Art. 92 n.º 3: an extension is a date chosen by the competent body; effective only with "motivos fundamentados"
  (Bool), later than the one-year deadline and not after two years from the EGRAMPA approval. Art. 92 n.º 8: a simple
  alteration follows the n.º 2 approval rules, so the same deadline function is reused for it (reading).
* Art. 22 n.º 5: "logo que possível, e num prazo de seis anos" is encoded as the six-year outer limit, running
  from the communication of approval, binding once the management and conservation measures are in place.
* Art. 79 n.º 2: "parecer prévio vinculativo" is read as an opinion issued before the authorization and favourable;
  an unfavourable binding opinion blocks the use.
* Art. 79 n.º 3: the later diploma "deve regular, entre outras" eight matters; encoded as completeness of that list.
* Art. 105 / 111: money in cents. Art. 111 n.º 3 "elevados em um terço": new limit = limit * 4 / 3, truncated to the cent.
* Art. 111 n.º 1: "condenado" is modelled as the gravity of the earlier conviction, if any; finality is left to the caller.
  N.º 2: the LQCA prescription period is not stated here, so "it has elapsed between the two offences" is a Bool input.
* Art. 112: shares in milli-percent; amounts via `Law.scaled`, exact, unrounded.
* Art. 107: whether mitigation is granted ("pode") is discretionary; only the authority, the sharp-reduction condition
  and the listed circumstances are encoded. N.º 3 (a circumstance counts once) is not modelled.

## Findings
None.

## Left out
Art. 22 n.º 2, 3, 6; art. 23 n.º 1 to 3; art. 79 n.º 4; art. 88 n.º 2 is encoded only as completeness of the report;
art. 92 n.º 1, 5; art. 97 n.º 2 to 4; art. 107 n.º 3. These are descriptive, organisational, or point to other
provisions, with no decidable condition.
-/

namespace Law.Acts.DLR_28_2011_A.P006

open Law

/-! ## Calendar helper -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- An act dated `act` is on time for `deadline` (the deadline day itself counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-- A deadline of at least one year is strictly after its trigger. -/
theorem lt_addYears (t : Date) (n : Nat) (hn : 1 ≤ n) (hd : t.d ≤ 31) : t < addYears t n := by
  show t.key < (addYears t n).key
  simp only [Date.key, addYears]
  omega

/-- A strictly longer period never gives an earlier deadline. -/
theorem addYears_le (t : Date) (a b : Nat) (hab : a < b) (hd : t.d ≤ 31) :
    addYears t a ≤ addYears t b := by
  show (addYears t a).key ≤ (addYears t b).key
  simp only [Date.key, addYears]
  omega

/-! ## Art. 22 — Rede Natura 2000 -/

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 1 (vigor 2026-01-01). Classification of an MPA as ZEC depends on the
prior approval of the list of sites of Community importance by the competent EU bodies. -/
def mayClassifyAsZec (euApprovedSicList : Bool) : Bool := euApprovedSicList

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 4 (vigor 2026-01-01). Once an area is on the SIC list, adequate
preventive measures are established if necessary to safeguard the conservation objectives. -/
def preventiveMeasuresRequired (onSicList measuresNecessary : Bool) : Bool := onSicList && measuresNecessary

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 5 (vigor 2026-01-01). Outer limit for classifying a SIC as ZEC: six
years after the communication of the approval by the EU bodies. -/
def zecDeadline (approvalCommunicated : Date) : Date := addYears approvalCommunicated 6

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 5 (vigor 2026-01-01). Once the management and conservation measures
are established, the SIC must be classified as ZEC by the deadline; before that the duty is not triggered. -/
def zecClassificationComplies (measuresEstablished : Bool) (approvalCommunicated classifiedOn : Date) : Bool :=
  !measuresEstablished || onTime (zecDeadline approvalCommunicated) classifiedOn

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 7 (vigor 2026-01-01). Classification as ZPE under the law in force
automatically integrates the ZPE in Rede Natura 2000. -/
def zpeInNatura2000 (classifiedAsZpe : Bool) : Bool := classifiedAsZpe

/-- Source: DLR 28/2011/A [decreto] art. 22 n.º 8 (vigor 2026-01-01). Areas liable to be classified as ZPE enjoy
provisional protection under Directive 2009/147/CE. -/
def provisionalZpeProtection (liableToZpeClassification : Bool) : Bool := liableToZpeClassification

/-- Before the measures are established, any classification date complies. -/
theorem zec_not_triggered (a c : Date) : zecClassificationComplies false a c = true := by
  simp [zecClassificationComplies]

/-! ## Art. 23 n.º 4 and art. 25 -/

/-- Source: DLR 28/2011/A [decreto] art. 23 n.º 4 (vigor 2026-01-01). Management rules for a new OSPAR MPA are fixed
within five years after the OSPAR body communicates acceptance of its inclusion. -/
def osparRulesDeadline (acceptanceCommunicated : Date) : Date := addYears acceptanceCommunicated 5

/-- Source: DLR 28/2011/A [decreto] art. 25 (vigor 2026-01-01). A new ZEC, ZPE, OSPAR MPA or Ramsar site lying wholly
or partly outside the RAMPA limits must be incorporated in the RAMPA regime within five years of its creation or change
of delimitation; `none` when no incorporation is required. -/
def rampaIncorporationDeadline (whollyOrPartlyOutsideRampa : Bool) (createdOrRedelimited : Date) : Option Date :=
  if whollyOrPartlyOutsideRampa then some (addYears createdOrRedelimited 5) else none

/-! ## Arts. 75 and 79 — oceanic MPAs -/

/-- An MPA, for the scope rules of arts. 75 and 79. -/
structure Mpa where
  oceanic : Bool
  /-- outer limit of the classified area, in nautical miles -/
  limitNm : Nat
  inAzoresSubarea : Bool

/-- Source: DLR 28/2011/A [decreto] art. 75 (vigor 2026-01-01). The section applies only to oceanic MPAs classified up
to the 200 nautical mile limit of the EEZ, Azores subarea. -/
def sectionVIApplies (a : Mpa) : Bool := a.oceanic && decide (a.limitNm ≤ 200) && a.inAzoresSubarea

/-- Source: DLR 28/2011/A [decreto] art. 79 n.º 1 (vigor 2026-01-01). Same scope for the authorization section. -/
def sectionVIIApplies (a : Mpa) : Bool := a.oceanic && decide (a.limitNm ≤ 200) && a.inAzoresSubarea

/-- Source: DLR 28/2011/A [decreto] art. 79 n.º 2 (vigor 2026-01-01). A conditioned use or activity in an oceanic MPA
needs a prior binding opinion (read: issued before, and favourable) of the regional department for sea and fisheries
and an authorization of the RAMPA Management Authority. -/
def conditionedUseAllowed (a : Mpa) (parecerIssuedBefore parecerFavourable authorized : Bool) : Bool :=
  !(sectionVIIApplies a) || (parecerIssuedBefore && parecerFavourable && authorized)

/-- Source: DLR 28/2011/A [decreto] art. 79 n.º 3 (vigor 2026-01-01). The diploma regulating the authorization process
must regulate, among others, the eight listed matters a) to h); true when all are covered. -/
def authorizationDiplomaComplete
    (application deadlines competentEntity consultedEntities titleModel opinionNature validity fee : Bool) : Bool :=
  application && deadlines && competentEntity && consultedEntities && titleModel && opinionNature && validity && fee

/-- The two sections have the same scope. -/
theorem scopes_agree (a : Mpa) : sectionVIApplies a = sectionVIIApplies a := rfl

/-- Inside the scope, no use is allowed without the authorization, whatever the opinion. -/
theorem no_use_without_authorization (a : Mpa) (p f : Bool) (h : sectionVIIApplies a = true) :
    conditionedUseAllowed a p f false = false := by
  simp [conditionedUseAllowed, h]

/-- Inside the scope, no use is allowed on an unfavourable binding opinion, even if authorized. -/
theorem no_use_on_unfavourable_opinion (a : Mpa) (p au : Bool) (h : sectionVIIApplies a = true) :
    conditionedUseAllowed a p false au = false := by
  simp [conditionedUseAllowed, h]

/-! ## Arts. 88, 92, 97 — deadlines chained on the EGRAMPA -/

/-- Source: DLR 28/2011/A [decreto] art. 88 n.º 1 (vigor 2026-01-01). The EGRAMPA must be approved within one year of
the publication of the diploma. -/
def egrampaDeadline (publication : Date) : Date := addYears publication 1

/-- Source: DLR 28/2011/A [decreto] art. 88 n.º 2 (vigor 2026-01-01). The report must identify both the methodology and
the revision period of the EGRAMPA. -/
def egrampaReportComplete (identifiesMethodology identifiesRevisionPeriod : Bool) : Bool :=
  identifiesMethodology && identifiesRevisionPeriod

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 2 (vigor 2026-01-01). Base deadline for approving the POAMP: one year
from the approval of the EGRAMPA. -/
def poampBaseDeadline (egrampaApproved : Date) : Date := addYears egrampaApproved 1

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 3 (vigor 2026-01-01). Limit of the extension: two years from the
approval of the EGRAMPA. -/
def poampMaxDeadline (egrampaApproved : Date) : Date := addYears egrampaApproved 2

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 2 e 3 (vigor 2026-01-01). Effective deadline for approving the POAMP:
the extension date when justified ("motivos fundamentados"), after the base deadline and within two years; otherwise
the base deadline. -/
def poampDeadline (egrampaApproved : Date) (extension : Option Date) (justified : Bool) : Date :=
  match extension with
  | some e =>
    if justified && decide (poampBaseDeadline egrampaApproved < e) && decide (e ≤ poampMaxDeadline egrampaApproved)
    then e else poampBaseDeadline egrampaApproved
  | none => poampBaseDeadline egrampaApproved

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 2 (vigor 2026-01-01). A POAMP approved on `approvedOn` is on time. -/
def poampApprovedOnTime (egrampaApproved : Date) (extension : Option Date) (justified : Bool) (approvedOn : Date) : Bool :=
  onTime (poampDeadline egrampaApproved extension justified) approvedOn

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 4 (vigor 2026-01-01). POAMP may cover one MPA or a set of MPAs: any
non-empty group of MPAs may be covered by one POAMP. -/
def poampCoverageAllowed (numberOfMpas : Nat) : Bool := decide (1 ≤ numberOfMpas)

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 6 (vigor 2026-01-01). A POAMP may be revised when there are significant
changes (environment, socioeconomic conditions, legal framework) and the Management Authority has approved the report
proving them. -/
def poampMayBeRevised (significantChange reportApprovedByAuthority : Bool) : Bool :=
  significantChange && reportApprovedByAuthority

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 7 (vigor 2026-01-01). Simple alteration of a POAMP is possible when
external factors justify it, or when justified by the alteration, lapse or reformulation of interdependent norms. -/
def poampSimpleAlterationAllowed (externalFactors interdependentNormChanged : Bool) : Bool :=
  externalFactors || interdependentNormChanged

/-- Source: DLR 28/2011/A [decreto] art. 92 n.º 8 (vigor 2026-01-01). A simple alteration follows the approval rules of
n.º 2 (read: the same deadline function, counted from the EGRAMPA approval). -/
def simpleAlterationDeadline (egrampaApproved : Date) (extension : Option Date) (justified : Bool) : Date :=
  poampDeadline egrampaApproved extension justified

/-- Source: DLR 28/2011/A [decreto] art. 97 n.º 1 (vigor 2026-01-01). The RAMPA implementation and financing system is
approved by diploma within one year of the approval of the EGRAMPA. -/
def financingSystemDeadline (egrampaApproved : Date) : Date := addYears egrampaApproved 1

/-- The effective POAMP deadline lies between one and two years after the EGRAMPA approval. -/
theorem poampDeadline_bounds (g : Date) (e : Option Date) (j : Bool) (hd : g.d ≤ 31) :
    poampBaseDeadline g ≤ poampDeadline g e j ∧ poampDeadline g e j ≤ poampMaxDeadline g := by
  have hle : poampBaseDeadline g ≤ poampMaxDeadline g := addYears_le g 1 2 (by omega) hd
  unfold poampDeadline
  cases e with
  | none => exact ⟨Nat.le_refl _, hle⟩
  | some e =>
    by_cases h : (j && decide (poampBaseDeadline g < e) && decide (e ≤ poampMaxDeadline g)) = true
    · simp only [h, if_true]
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      exact ⟨Nat.le_of_lt h.1.2, h.2⟩
    · simp only [h]
      exact ⟨Nat.le_refl _, hle⟩

/-- Without justification the extension is ignored. -/
theorem poampDeadline_unjustified (g : Date) (e : Option Date) :
    poampDeadline g e false = poampBaseDeadline g := by
  cases e <;> simp [poampDeadline]

/-- The financing-system deadline coincides with the base POAMP deadline. -/
theorem financing_deadline_eq_poamp_base (g : Date) :
    financingSystemDeadline g = poampBaseDeadline g := rfl

/-! ## Arts. 105 and 111 — coimas -/

/-- Gravity of the contraordenação. -/
inductive Gravity | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Kind of offender. -/
inductive Offender | singular | coletiva
  deriving DecidableEq, Repr

/-- Mental element. -/
inductive Fault | negligencia | dolo
  deriving DecidableEq, Repr

/-- A coima frame, in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DLR 28/2011/A [decreto] art. 105 n.º 1, 2 e 3 (vigor 2026-01-01). Coima frame by gravity, kind of offender
and fault (euros times 100). -/
def coimaFrame : Gravity → Offender → Fault → Frame
  | .muitoGrave, .singular, .negligencia => ⟨1_000_000, 10_000_000⟩
  | .muitoGrave, .singular, .dolo => ⟨2_000_000, 20_000_000⟩
  | .muitoGrave, .coletiva, .negligencia => ⟨2_400_000, 14_400_000⟩
  | .muitoGrave, .coletiva, .dolo => ⟨24_000_000, 500_000_000⟩
  | .grave, .singular, .negligencia => ⟨200_000, 2_000_000⟩
  | .grave, .singular, .dolo => ⟨400_000, 4_000_000⟩
  | .grave, .coletiva, .negligencia => ⟨1_200_000, 7_200_000⟩
  | .grave, .coletiva, .dolo => ⟨3_600_000, 21_600_000⟩
  | .leve, .singular, .negligencia => ⟨20_000, 200_000⟩
  | .leve, .singular, .dolo => ⟨40_000, 400_000⟩
  | .leve, .coletiva, .negligencia => ⟨200_000, 1_800_000⟩
  | .leve, .coletiva, .dolo => ⟨600_000, 3_600_000⟩

def allGravity : List Gravity := [.muitoGrave, .grave, .leve]
def allOffender : List Offender := [.singular, .coletiva]
def allFault : List Fault := [.negligencia, .dolo]

/-- Every frame is non-empty and has a positive minimum. -/
theorem coimaFrame_wellFormed :
    ∀ g ∈ allGravity, ∀ o ∈ allOffender, ∀ f ∈ allFault,
      0 < (coimaFrame g o f).min ∧ (coimaFrame g o f).min ≤ (coimaFrame g o f).max := by decide

/-- For the same offender and fault, both limits grow with gravity (leve ≤ grave ≤ muito grave). -/
theorem coimaFrame_monotone_in_gravity :
    ∀ o ∈ allOffender, ∀ f ∈ allFault,
      (coimaFrame .leve o f).min ≤ (coimaFrame .grave o f).min ∧
      (coimaFrame .grave o f).min ≤ (coimaFrame .muitoGrave o f).min ∧
      (coimaFrame .leve o f).max ≤ (coimaFrame .grave o f).max ∧
      (coimaFrame .grave o f).max ≤ (coimaFrame .muitoGrave o f).max := by decide

/-- Dolo never lowers a limit compared with negligence. -/
theorem coimaFrame_dolo_ge_negligencia :
    ∀ g ∈ allGravity, ∀ o ∈ allOffender,
      (coimaFrame g o .negligencia).min ≤ (coimaFrame g o .dolo).min ∧
      (coimaFrame g o .negligencia).max ≤ (coimaFrame g o .dolo).max := by decide

/-- For a legal person the minimum is never below the individual's, same gravity and fault. -/
theorem coimaFrame_coletiva_min_ge_singular :
    ∀ g ∈ allGravity, ∀ f ∈ allFault,
      (coimaFrame g .singular f).min ≤ (coimaFrame g .coletiva f).min := by decide

/-- For a legal person guilty of a very serious offence the negligent and wilful frames leave a gap
(144 000 € to 240 000 €): no coima in between is possible. -/
theorem muitoGrave_coletiva_gap :
    (coimaFrame .muitoGrave .coletiva .negligencia).max < (coimaFrame .muitoGrave .coletiva .dolo).min := by decide

/-- Source: DLR 28/2011/A [decreto] art. 111 n.º 1 e 2 (vigor 2026-01-01). Reincidence: committing a muito grave or
grave offence after a conviction for a muito grave or grave one, unless the first one's prescription period elapsed
between the two offences. -/
def isReincidente (current : Gravity) (prior : Option Gravity) (priorPrescribedBeforeCurrent : Bool) : Bool :=
  match current, prior with
  | .leve, _ => false
  | _, none => false
  | _, some .leve => false
  | _, some _ => !priorPrescribedBeforeCurrent

/-- Source: DLR 28/2011/A [decreto] art. 111 n.º 3 (vigor 2026-01-01). Raising a limit by one third of its value
(truncated to the cent). -/
def elevate (x : Int) : Int := x * 4 / 3

/-- Source: DLR 28/2011/A [decreto] art. 111 n.º 3 (vigor 2026-01-01). Applicable frame: both limits raised by a third
in case of reincidence. -/
def applicableFrame (g : Gravity) (o : Offender) (f : Fault) (reincidente : Bool) : Frame :=
  let b := coimaFrame g o f
  if reincidente then ⟨elevate b.min, elevate b.max⟩ else b

/-- A leve offence is never reincident, whatever the past. -/
theorem leve_never_reincidente (p : Option Gravity) (b : Bool) : isReincidente .leve p b = false := by
  cases p <;> simp [isReincidente]

/-- Reincidence keeps every frame well formed and never lowers either limit. -/
theorem applicableFrame_reincidence :
    ∀ g ∈ allGravity, ∀ o ∈ allOffender, ∀ f ∈ allFault,
      (applicableFrame g o f true).min ≤ (applicableFrame g o f true).max ∧
      (applicableFrame g o f false).min ≤ (applicableFrame g o f true).min ∧
      (applicableFrame g o f false).max ≤ (applicableFrame g o f true).max := by decide

/-- The truncated elevation is at least the limit and at most one third more. -/
theorem elevate_bounds (x : Int) (hx : 0 ≤ x) : x ≤ elevate x ∧ 3 * elevate x ≤ 4 * x := by
  simp only [elevate]
  omega

/-! ## Art. 107 — special mitigation -/

/-- Source: DLR 28/2011/A [decreto] art. 107 n.º 1 (vigor 2026-01-01). The Inspeção Regional das Pescas e de Usos
Marítimos may specially mitigate the coima when circumstances sharply reduce the illicitness, the guilt or the need for
the coima. Returns whether mitigation is open to the authority (the decision itself is discretionary). -/
def specialMitigationAvailable (isInspecaoRegional sharplyReducesIllicitnessGuiltOrNeed : Bool) : Bool :=
  isInspecaoRegional && sharplyReducesIllicitnessGuiltOrNeed

/-- Source: DLR 28/2011/A [decreto] art. 107 n.º 2 (vigor 2026-01-01). Listed circumstances ("entre outras"): a) acts
showing repentance; b) two years since the offence with good conduct maintained. -/
def listedMitigatingCircumstance (repentanceActs : Bool) (offence today : Date) (goodConduct : Bool) : Bool :=
  repentanceActs || (decide (addYears offence 2 ≤ today) && goodConduct)

/-! ## Art. 110 — voluntary payment -/

/-- Source: DLR 28/2011/A [decreto] art. 110 n.º 1 e 2 (vigor 2026-01-01). Voluntary payment is possible as provided in
the LQCA; with a concurso of contraordenações only when every applicable regime allows it (list: one entry per regime). -/
def voluntaryPaymentPossible (regimesAllow : List Bool) : Bool := regimesAllow.all id

/-- With a single regime the concurso rule is the plain rule of n.º 1. -/
theorem voluntaryPayment_single (b : Bool) : voluntaryPaymentPossible [b] = b := by
  simp [voluntaryPaymentPossible]

/-- One regime forbidding voluntary payment forbids it for the whole concurso. -/
theorem voluntaryPayment_veto (l : List Bool) : voluntaryPaymentPossible (false :: l) = false := by
  simp [voluntaryPaymentPossible]

/-! ## Art. 112 — destination of coima revenue -/

/-- Destination shares of the product of coimas, in milli-percent. -/
structure Shares where
  autoAuthor : Rate
  fundopesca : Rate
  region : Rate
  deriving DecidableEq, Repr

/-- Source: DLR 28/2011/A [decreto] art. 112 n.º 1 e 2 (vigor 2026-01-01). 30 % to the entity that drew up the auto de
notícia, 30 % to FUNDOPESCA, 40 % to the Region; when that entity is an organ or service of the regional administration
its 30 % goes half to the Region and half to FUNDOPESCA. -/
def revenueShares (autoAuthorIsRegionalAdministration : Bool) : Shares :=
  if autoAuthorIsRegionalAdministration then ⟨0, 45_000, 55_000⟩ else ⟨30_000, 30_000, 40_000⟩

/-- Source: DLR 28/2011/A [decreto] art. 112 n.º 1 (vigor 2026-01-01). Amount of a share of a coima total (units of
10⁻⁵ cent, exact). -/
def shareAmount (total : Cents) (rate : Rate) : Int := scaled total rate

/-- The shares always add up to 100 %. -/
theorem revenueShares_total (b : Bool) :
    (revenueShares b).autoAuthor + (revenueShares b).fundopesca + (revenueShares b).region = 100_000 := by
  cases b <;> simp [revenueShares]

/-- FUNDOPESCA gets at least 30 % and the Region at least 40 %, whoever drew up the auto. -/
theorem revenueShares_minimums (b : Bool) :
    30_000 ≤ (revenueShares b).fundopesca ∧ 40_000 ≤ (revenueShares b).region := by
  cases b <;> simp [revenueShares]

end Law.Acts.DLR_28_2011_A.P006
