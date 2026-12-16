import Law.Common

/-!
# Decreto Legislativo Regional n.º 32/2012/A (qualidade do ar, Açores) — batch 021

Articles formalized (context `decreto`): 83 (breakdown of the abatement system: 24 h / 48 h / 120 h rules and the
n.º 5 derogations), 84 (special cases: emission-limit changes, SO₂ suspension up to six months, gas-interruption
derogation up to 10 days), 86 n.º 6 (five-yearly revision of the Plano Regional para as Alterações Climáticas),
88 n.º 2 (plans/projects vulnerable to climate factors, 5 MWth threshold), 91 n.º 2 (reporting deadlines),
96 (allocation of the coima proceeds), 100 (transitional periods for existing installations).
Nothing triaged.

## Modelling choices and readings
* Durations in whole hours / days (`Nat`). "No prazo de N horas" is read as "at most N hours" (limit included).
* Art. 83 n.º 4 "um total de 120 horas em qualquer período consecutivo de 12 meses": the input is the largest total of
  hours without abatement over any window of 12 consecutive months (`maxWindowHours`); computing the windows is left
  to the caller.
* Art. 83 n.º 2: the operator complies when operations return to normal within 24 h, or it reduces/ceases operations,
  or it runs on low-polluting fuels (the comma structure is read as two alternatives, the 24 h condition attaching to
  the reduce/cease branch; running on low-polluting fuel is allowed at once).
* Art. 83 n.º 5 says the authority may derogate "aos limites de 24 e de 120 horas mencionados, respetivamente, nos
  n.os 3 e 4". The 24-hour limit is in n.º 2, not n.º 3 (n.º 3 sets the 48-hour notification). Because the numbers
  24 and 120 identify the limits unambiguously, this is treated as a drafting slip (note, not a finding): the
  derogation covers the n.º 2 and n.º 4 limits and never the 48-hour notification (`notification_not_derogable`).
  Whether a derogation condition "se verifica" is a judgment of the authority (`Bool` inputs).
* Art. 84 n.º 1–3: the judgments ("alteração considerável e inesperada", "dificuldades técnicas graves") are `Bool`
  inputs; the change is valid only with a joint portaria of the energy and environment members of the Regional
  Government and the approval of the EU Commission or Council.
* Art. 84 n.º 5: "por um período não superior a 10 dias, salvo se existir uma necessidade prioritária de manter os
  fornecimentos de energia" — with the priority need there is no upper bound in the text (`gas_derogation_unbounded`).
  This mirrors the EU directive wording and is noted, not claimed as a finding.
* Art. 86 n.º 6 "revisto, pelo menos, uma vez em cada cinco anos": next revision due five years (same day/month, last
  day of the month if missing) after the last approval or revision.
* Art. 88 n.º 2 e): power in kWth so that "superior a 5 MWth" is `> 5000` kWth (strict).
* Art. 91 n.º 2: deadlines counted from the end of the reference year (31 December): nine months → 30 September of
  the next year; two years → 31 December two years later.
* Art. 96: shares in milli-percent. When the entity that raised the auto belongs to the regional administration,
  al. a) does not apply and the text allocates only 80 %; the destination of the other 20 % is not stated
  (`shares_total_internal`). Note only: the residual presumably stays with the body applying the coima.
* Art. 100 n.º 1: "dois anos, contados a partir da data da entrada em vigor ... ou, se posterior, da data em que
  finalizam o seu processo de licenciamento". Entry into force: art. 103 "no dia imediato ao da sua publicação";
  publication 2012-07-13 (DR n.º 135/2012, Série I, as shown in the DB header), so 2012-07-14.
* Art. 100 n.º 3: "exceda 3000 m3" is strict; the quantity is in m³ (`Nat`), actual or forecast, whichever the caller
  supplies.

## Findings
None.

## Left out
Art. 83 n.º 1 (content of licences); art. 84 n.º 6 ("imediatamente informada", no period); art. 86 n.º 1–5 (plan
content and gas/sector lists, descriptive); art. 88 n.º 1 and 3 (method of assessment, open-textured); art. 91 n.º 1,
3, 4 and n.º 2 e) (no deadline); art. 100 n.º 1 exemption from art. 11 n.º 1 is encoded as a flag only.
-/

namespace Law.Acts.DLR_32_2012_A.P021

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- A longer period gives a deadline that is not earlier. -/
theorem addYears_mono (t : Date) (a b : Nat) (hab : a ≤ b) : addYears t a ≤ addYears t b := by
  show (addYears t a).key ≤ (addYears t b).key
  simp only [Date.key, addYears]
  have : min t.d (Date.daysInMonth (t.y + a) t.m) ≤ 31 := by
    have h : Date.daysInMonth (t.y + a) t.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  have : (t.y + a) * 10000 ≤ (t.y + b) * 10000 := Nat.mul_le_mul_right _ (by omega)
  rcases Nat.eq_or_lt_of_le hab with h | h
  · subst h; omega
  · have : (t.y + a) * 10000 + 10000 ≤ (t.y + b) * 10000 := by
      have := Nat.mul_le_mul_right 10000 (show t.y + a + 1 ≤ t.y + b by omega)
      simpa [Nat.add_mul] using this
    omega

/-- The later of two dates. -/
def maxDate (a b : Date) : Date := if b ≤ a then a else b

/-! ## Art. 83 — breakdown of the abatement system -/

/-- What the operator does while the abatement system is down. -/
inductive BreakdownResponse
  | continueNormally
  | reduceOrCease
  | lowPollutingFuel
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 2 (vigor 1900-01-01). Maximum hours to return to normal before the
operator must reduce or cease operations (or switch to low-polluting fuels). -/
def restoreLimitHours : Nat := 24

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 3 (vigor 1900-01-01). Notification of the environmental authority
within 48 hours, in every breakdown situation of n.º 2. -/
def notificationLimitHours : Nat := 48

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 4 (vigor 1900-01-01). Maximum total hours of operation without
abatement in any 12 consecutive months. -/
def maxHoursWithoutAbatement : Nat := 120

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 5 (vigor 1900-01-01). The authority may derogate from the 24 h and
120 h limits only when energy supply must imperatively be kept (a) or when the replacement installation during a
stop could raise overall emissions (b). -/
def derogationGrounds (imperativeEnergySupply replacementRaisesEmissions : Bool) : Bool :=
  imperativeEnergySupply || replacementRaisesEmissions

/-- A breakdown episode of the abatement system. -/
structure Breakdown where
  /-- hours needed to return to normal operation -/
  hoursToRestore : Nat
  response : BreakdownResponse
  /-- hours from the breakdown to the notification of the authority -/
  hoursToNotify : Nat
  /-- largest total of hours without abatement in any 12 consecutive months -/
  maxWindowHours : Nat
  /-- a derogation was granted by the authority -/
  derogationGranted : Bool
  imperativeEnergySupply : Bool
  replacementRaisesEmissions : Bool

/-- A derogation counts only if granted on one of the n.º 5 grounds. -/
def Breakdown.derogated (b : Breakdown) : Bool :=
  b.derogationGranted && derogationGrounds b.imperativeEnergySupply b.replacementRaisesEmissions

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 2 e 5 (vigor 1900-01-01). The n.º 2 duty: if operations cannot return
to normal within 24 h, reduce/cease or run on low-polluting fuel, unless derogated. -/
def restoreDutyMet (b : Breakdown) : Bool :=
  b.response != .continueNormally || decide (b.hoursToRestore ≤ restoreLimitHours) || b.derogated

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 3 (vigor 1900-01-01). Notification within 48 hours. -/
def notificationDutyMet (b : Breakdown) : Bool := decide (b.hoursToNotify ≤ notificationLimitHours)

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 4 e 5 (vigor 1900-01-01). At most 120 hours without abatement in
any 12 consecutive months, unless derogated. -/
def cumulativeLimitMet (b : Breakdown) : Bool :=
  decide (b.maxWindowHours ≤ maxHoursWithoutAbatement) || b.derogated

/-- Source: DLR 32/2012/A [decreto] art. 83 n.º 2 a 5 (vigor 1900-01-01). The episode complies with art. 83. -/
def art83Complies (b : Breakdown) : Bool :=
  restoreDutyMet b && notificationDutyMet b && cumulativeLimitMet b

/-- Even with a valid derogation, a notification later than 48 h breaches art. 83: the n.º 5 derogation does not
reach the n.º 3 notification (the wrong "n.º 3" in n.º 5 refers to the 24 h limit of n.º 2). -/
theorem notification_not_derogable (b : Breakdown) (h : 48 < b.hoursToNotify) :
    art83Complies b = false := by
  simp [art83Complies, notificationDutyMet, notificationLimitHours]
  intro _; omega

/-- A derogation without one of the n.º 5 grounds has no effect: 121 hours in a window is a breach. -/
theorem derogation_needs_ground (b : Breakdown) (h1 : b.imperativeEnergySupply = false)
    (h2 : b.replacementRaisesEmissions = false) (h : 120 < b.maxWindowHours) :
    cumulativeLimitMet b = false := by
  simp [cumulativeLimitMet, Breakdown.derogated, derogationGrounds, h1, h2, maxHoursWithoutAbatement]
  omega

/-! ## Art. 84 — special cases -/

/-- Source: DLR 32/2012/A [decreto] art. 84 n.º 1 a 3 (vigor 1900-01-01). Emission limits may be altered only in an
exceptional situation (considerable and unexpected change in energy demand, fuel availability or plant capacity
that may cause serious technical difficulties), by joint portaria of the energy and environment members of the
Regional Government, with the approval of the EU Commission or Council. -/
def emissionLimitChangeValid
    (considerableUnexpectedChange seriousTechnicalDifficulties jointPortaria euApproval : Bool) : Bool :=
  considerableUnexpectedChange && seriousTechnicalDifficulties && jointPortaria && euApproval

/-- Source: DLR 32/2012/A [decreto] art. 84 n.º 4 (vigor 1900-01-01). Maximum length of the SO₂ suspension, months. -/
def so2SuspensionMaxMonths : Nat := 6

/-- Source: DLR 32/2012/A [decreto] art. 84 n.º 4 (vigor 1900-01-01). The authority may suspend the SO₂ limits, for
at most six months, for an installation that normally uses low-sulphur fuel, when a serious shortage (proven by
the licensing coordinator) interrupts that supply and the operator cannot comply. -/
def so2SuspensionAllowed (normallyLowSulphur seriousShortageProven operatorCannotComply : Bool)
    (months : Nat) : Bool :=
  normallyLowSulphur && seriousShortageProven && operatorCannotComply && decide (months ≤ so2SuspensionMaxMonths)

/-- Source: DLR 32/2012/A [decreto] art. 84 n.º 5 (vigor 1900-01-01). Normal ceiling of the gas-interruption
derogation, days. -/
def gasDerogationMaxDays : Nat := 10

/-- Source: DLR 32/2012/A [decreto] art. 84 n.º 5 (vigor 1900-01-01). Temporary derogation for an installation
normally using gaseous fuel that would otherwise need flue-gas treatment and must use other fuels because of a
sudden interruption of gas supply: at most 10 days, unless there is a priority need to keep energy supply. -/
def gasDerogationAllowed (normallyGaseous wouldNeedTreatment suddenGasInterruption priorityEnergyNeed : Bool)
    (days : Nat) : Bool :=
  normallyGaseous && wouldNeedTreatment && suddenGasInterruption &&
    (priorityEnergyNeed || decide (days ≤ gasDerogationMaxDays))

/-- With the priority energy need, the text sets no ceiling at all on the gas derogation. -/
theorem gas_derogation_unbounded (n : Nat) : gasDerogationAllowed true true true true n = true := by
  simp [gasDerogationAllowed]

/-- Without it, day 11 is already outside the derogation. -/
theorem gas_derogation_cliff : gasDerogationAllowed true true true false 10 = true ∧
    gasDerogationAllowed true true true false 11 = false := by decide

/-! ## Art. 86 — Plano Regional para as Alterações Climáticas -/

/-- Source: DLR 32/2012/A [decreto] art. 86 n.º 6 (vigor 1900-01-01). The plan is revised at least once every five
years: latest date for the next revision after the last approval or revision. -/
def climatePlanRevisionDue (lastApprovalOrRevision : Date) : Date := addYears lastApprovalOrRevision 5

/-! ## Art. 88 — climate validation of vulnerable plans and projects -/

/-- Kinds of plan or project listed in art. 88 n.º 2. -/
inductive PlanKind
  | prota
  | territorialStrategicPlan
  | largeMaritimeWork
  | largeOrMediumHydraulicWork
  | waterCaptureOrDistribution
  | airportExpresswayOrMajorAccessInfra
  | energyProduction (kWth : Nat)
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 88 n.º 2 (vigor 1900-01-01). Plans and projects deemed vulnerable to climate
factors (list "nomeadamente", so `otherJudgedVulnerable` keeps it open); energy plants only above 5 MWth. -/
def vulnerableToClimate (k : PlanKind) (otherJudgedVulnerable : Bool) : Bool :=
  match k with
  | .energyProduction p => decide (5000 < p) || otherJudgedVulnerable
  | .other => otherJudgedVulnerable
  | _ => true

/-- Exactly 5 MWth is not listed; 5.001 MWth is. -/
theorem energy_threshold_strict :
    vulnerableToClimate (.energyProduction 5000) false = false ∧
    vulnerableToClimate (.energyProduction 5001) false = true := by decide

/-! ## Art. 91 — reporting to national and EU bodies -/

/-- Source: DLR 32/2012/A [decreto] art. 91 n.º 2 a) e d) (vigor 1900-01-01). Exceedances of limit value plus margin
of tolerance (a), and the annual list of agglomerations exceeding the ozone long-term objectives (d), are reported
within nine months after the end of the year. -/
def nineMonthReportDeadline (year : Nat) : Date := ⟨year + 1, 9, 30⟩

/-- Source: DLR 32/2012/A [decreto] art. 91 n.º 2 b) (vigor 1900-01-01). Air-quality improvement plans are reported
at the latest two years after the end of the year in which the concentrations were recorded. -/
def improvementPlanReportDeadline (year : Nat) : Date := ⟨year + 2, 12, 31⟩

/-- Source: DLR 32/2012/A [decreto] art. 91 n.º 2 c) (vigor 1900-01-01). Progress in implementing the plans is
reported every three years: next report due three years after the previous one. -/
def progressReportDue (previous : Date) : Date := addYears previous 3

/-- The exceedance report always falls due before the improvement plan for the same year. -/
theorem exceedance_before_plan (y : Nat) :
    nineMonthReportDeadline y < improvementPlanReportDeadline y := by
  show (y + 1) * 10000 + 9 * 100 + 30 < (y + 2) * 10000 + 12 * 100 + 31
  omega

/-! ## Art. 96 — proceeds of the coimas -/

/-- Source: DLR 32/2012/A [decreto] art. 96 a) (vigor 1900-01-01). 20 % to the entity that raised the auto, only
if it is not part of the Azores regional administration (milli-percent). -/
def autoEntityShare (entityInRegionalAdmin : Bool) : Rate := if entityInRegionalAdmin then 0 else 20000

/-- Source: DLR 32/2012/A [decreto] art. 96 b) (vigor 1900-01-01). 80 % to the Region or to the municipality,
when the municipality applies the coima (milli-percent). -/
def applyingBodyShare : Rate := 80000

/-- Who receives the 80 % share. -/
inductive Recipient | region | municipality deriving DecidableEq, Repr

/-- Source: DLR 32/2012/A [decreto] art. 96 b) (vigor 1900-01-01). The 80 % goes to the municipality when it applies
the coima, otherwise to the Region. -/
def mainRecipient (municipalityApplies : Bool) : Recipient :=
  if municipalityApplies then .municipality else .region

/-- Total allocated by art. 96: 100 % for an external entity, only 80 % for a regional one. -/
theorem shares_total_external : autoEntityShare false + applyingBodyShare = 100000 := by decide
theorem shares_total_internal : autoEntityShare true + applyingBodyShare = 80000 := by decide

/-! ## Art. 100 — transitional rules -/

/-- Source: DLR 32/2012/A [decreto] art. 103 (vigor 1900-01-01). Entry into force on the day after publication
(publication 2012-07-13, DR n.º 135/2012, Série I). Used by art. 100 n.º 1. -/
def entryIntoForce : Date := ⟨2012, 7, 14⟩

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 1 (vigor 1900-01-01). Existing installations adapt within two years
of the entry into force or, if later, of the end of their licensing process. -/
def adaptationDeadline (licensingCompleted : Date) : Date :=
  addYears (maxDate entryIntoForce licensingCompleted) 2

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 1 (vigor 1900-01-01). Existing installations are exempt from art. 11
n.º 1. -/
def exemptFromArt11n1 (existingInstallation : Bool) : Bool := existingInstallation

/-- Licensed before the diploma: deadline 2014-07-14. -/
theorem adaptation_early_licence (d : Date) (h : d ≤ entryIntoForce) :
    adaptationDeadline d = ⟨2014, 7, 14⟩ := by
  unfold adaptationDeadline maxDate
  rw [if_pos h]
  decide

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 2 (vigor 1900-01-01). Art. 69 n.º 1 a) to c) apply to vapour losses
unless they result from dipstick measurement on mobile containers existing at 31 December 2001. -/
def art69n1AtoCApply (dipstickMeasurement mobileContainer : Bool) (containerExistingSince : Date) : Bool :=
  !(dipstickMeasurement && mobileContainer && decide (containerExistingSince ≤ ⟨2001, 12, 31⟩))

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 3 (vigor 1900-01-01). Annual petrol throughput (m³) above which an
existing service station needs Stage II vapour recovery. -/
def stageIIThresholdM3 : Nat := 3000

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 3 (vigor 1900-01-01). Deadline for Stage II at existing stations. -/
def stageIIDeadline : Date := ⟨2018, 12, 31⟩

/-- Source: DLR 32/2012/A [decreto] art. 100 n.º 3 (vigor 1900-01-01). An existing station with throughput above
3000 m³/year complies when it has Stage II installed by 31 December 2018 (or is under the threshold). -/
def stageIICompliant (existing : Bool) (annualM3 : Nat) (installedOn : Option Date) : Bool :=
  !(existing && decide (stageIIThresholdM3 < annualM3)) ||
    match installedOn with
    | some d => decide (d ≤ stageIIDeadline)
    | none => false

/-- A station at exactly 3000 m³ is outside the Stage II duty; one at 3001 m³ without Stage II is not compliant. -/
theorem stageII_threshold_strict :
    stageIICompliant true 3000 none = true ∧ stageIICompliant true 3001 none = false := by decide

end Law.Acts.DLR_32_2012_A.P021
