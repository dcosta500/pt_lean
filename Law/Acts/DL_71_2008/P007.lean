import Law.Common

/-!
# DL 71/2008 (SGCIE: sistema de gestão dos consumos intensivos de energia) — batch 007:
arts. 2, 3, 5, 6, 7, 8, 9, 12, 14, 15, 17, 18, 21

## Articles formalized
* art. 2: scope (consumption in the previous calendar year above 500 tep; co-generation exclusion; building exclusion
  unless inside a CIE perimeter; voluntary agreements below 500 tep or for excluded buildings).
* art. 3 n.º 5: the ADENE annual report deadline (31 March), with the n.º 2-4 allocation of the decidable tasks.
* art. 5: completeness of the registration declaration, the 4-month registration deadline, the duty to deregister.
* art. 6: the two audit tiers (>= 1000 tep: first audit within 4 months of registration; 500-1000 tep: in the year
  after registration; both every 8 years).
* art. 7: mandatory measures (payback <= 5 / <= 3 years, implemented in the first 3 years), the energy-intensity
  indicator (renewables / endogenous waste counted at 50 %), the 6 % / 4 % improvement and carbon-intensity floor.
* art. 8: PREn submission (4 months after the audit deadline), ADENE's 5 days, DGEG's 30 / 60 days with tacit
  approval and suspension under n.º 7, the 4-month new-audit deadline, the ARCE name and AT communication.
* art. 9: biennial progress reports due 30 April of the following year; final report; joint liability of the technician.
* art. 12: incentives (50 % of audits up to 750 EUR below 1000 tep, after a report showing >= 50 % of measures;
  25 % of monitoring investment up to 10 000 EUR; +25 % / +15 % caps for renewables / natural gas; PNALE access).
* art. 14: penalties (50 EUR per tep not avoided at a deviation >= 25 %, doubled on recidivism; repayment of support
  at >= 50 %; 75 % refund on recovery; destination of the sums).
* art. 15: coima frames (250-3500 EUR; 150-300 EUR; doubled for legal persons; negligence punishable).
* art. 17: DGEG competence; coima revenue 60 % State / 40 % Fundo de Eficiência Energética.
* art. 18: PREn fees (350 / 750 EUR, +50 % surcharge), 30-day payment period, ADENE revenue.
* art. 21: entry into force 60 days after publication (2008-04-15, DB header) and the transitional conversion option.

## Modelling choices and readings
* Consumption is in whole tep/year (`Nat`). Deviations and percentages are `Rate` (milli-percent, 25 % = 25000).
* Periods in days are calendar days (`Date.addDays`); months are calendar months with day clamping (`addMonths`).
  "Contados do final do primeiro ano" (art. 5 n.º 2) starts on 31 December of that year.
* Fund availability ("na medida das disponibilidades do fundo"), "devidamente instruído", DGEG's dispatch and other
  judgments are Bool inputs. Price-index updates (art. 14 n.º 2, art. 18 n.º 5) are parameters: the statutory base
  amounts are the defaults.
* art. 12 n.º 2: an installation using only natural gas and renewables together is not assigned a surcharge by the
  text; it is an explicit input (`mixedGasRenewablesAsRenewable`).
* art. 6 n.º 1 b): "no ano seguinte ao do registo" is the calendar year after registration (deadline 31 December).

## Findings
* Art. 2 n.ºs 1 and 4: the regime applies to a consumption «superior a 500 toneladas equivalentes
  petróleo» and the voluntary agreements are for a consumption «inferior aos limites previstos no
  n.º 1». With both words read strictly, a consumption of exactly 500 tep is in neither
  (`scope_gap_at_500`), except for the buildings of n.º 3, which may adhere with any consumption.
  It does not follow that the «igual ou superior a 500 tep/ano» of art. 6 n.º 1 b) is never met:
  the scope looks at the «ano civil imediatamente anterior», and art. 6 does not say which year it
  looks at. `audit_tier_b_500_outside_prev_year_scope` only covers the case in which it is the same
  year.
* Art. 18 n.º 1 a) (depends on the reading): it adds 50 % to the PREn fee «nos casos previstos no
  n.º 3 do artigo 8.º», which is the general rule that DGEG decides in 30 days, or the plan is
  tacitly approved. If the cases are all the plans under n.º 3, the fees of 350 and 750 EUR are
  never charged without the surcharge (`art18_allPren_reading_base_fee_dead`). If they are the
  tacit approvals, the operator pays more because DGEG did not decide. If they are the cases with
  extra work (technical visit, new audit), which art. 8 n.º 6 calls «casos previstos nos n.os 4 e
  5», the defect disappears, but the reference is wrong. The three give different fees
  (`art18_surcharge_readings_differ`). The reference may be out of date: Lei 7/2013 gave both
  articles their present wording, and neither that act nor the earlier wording is in the DB.

## Notes (not findings)
* art. 12 n.º 2 speaks of "os limites previstos nos números anteriores" though only n.º 1 precedes it; harmless.
* art. 15 n.º 1 b) sanctions violation of art. 10 n.º 2, which since the 2013 amendment (vigor 2013-01-27) only says that
  the access regime "consta de lei própria"; that limb has no object (dead reference, not formalized as a duty).
* art. 4 n.º 2 (read for context, not in this batch) exempts PNALE installations "sem prejuízo do disposto no n.º 4 do
  artigo 12.º", whereas PNALE access to benefits is in art. 12 n.º 3; no effect on the rules here.
* art. 18 n.º 5 "actualizado bianualmente" can mean twice a year or every two years; the index update is a parameter.
* art. 14 n.º 1 has no penalty for deviations below 25 % (`penalty_cliff_at_25`); this is the statutory design.

## Left out
* Art. 2 n.º 2 (transport fleets, deferred to specific legislation); art. 6 n.º 2-3 and art. 7
  content of the audit (descriptive); art. 12 n.º 4 and art. 17 n.º 1 (competence only, encoded as
  plain constants where useful).
-/

namespace Law.Acts.DL_71_2008.P007

open Law

/-- Calendar months with day clamping (local helper). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `x * 100000 ≤ base * p`: `x` is at most `p` milli-percent of `base`. -/
def withinRate (x base : Int) (p : Rate) : Bool := decide (x * 100000 ≤ base * p)

/-! ## Art. 2 — scope -/

/-- Facts about an installation relevant to the scope. -/
structure Installation where
  /-- consumption in the immediately preceding calendar year, tep -/
  prevYearTep : Nat
  /-- legally autonomous co-generation installation -/
  autonomousCogeneration : Bool
  /-- building subject to DL 78/2006, 79/2006 or 80/2006 -/
  buildingUnderSCE : Bool
  /-- that building lies inside the area of a CIE installation -/
  insideCiePerimeter : Bool

/-- Source: DL 71/2008 [corpo] art. 2 n.º 1 (vigor 1900-01-01). CIE threshold: more than 500 tep/year. -/
def cieThreshold : Nat := 500

/-- Source: DL 71/2008 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Mandatory regime: > 500 tep in the previous year,
not an autonomous co-generation unit, and (n.º 3) not an SCE building unless inside a CIE perimeter. -/
def mandatory (i : Installation) : Bool :=
  decide (i.prevYearTep > cieThreshold) && !i.autonomousCogeneration &&
    (!i.buildingUnderSCE || i.insideCiePerimeter)

/-- Source: DL 71/2008 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Voluntary agreements: consumption below the n.º 1
limit, or an SCE building excluded by n.º 3. -/
def voluntaryEligible (i : Installation) : Bool :=
  decide (i.prevYearTep < cieThreshold) || (i.buildingUnderSCE && !i.insideCiePerimeter)

/-- A plain industrial installation with consumption `t`. -/
def plain (t : Nat) : Installation := ⟨t, false, false, false⟩

/-! ## Art. 3 — organisation -/

/-- Bodies of the SGCIE. -/
inductive Body | DGEG | AT | ADENE | operator
  deriving DecidableEq, Repr

/-- Decidable tasks of the SGCIE. -/
inductive Task | supervision | ispExemption | registry | receivePren | approvePren | annualReport
  deriving DecidableEq, Repr

/-- Source: DL 71/2008 [corpo] art. 3 n.º 2-5 (vigor 2013-01-27). Who performs each task (supervision and PREn
approval: DGEG; ISP exemptions: AT; registry, receipt of plans and annual report: ADENE). -/
def taskOwner : Task → Body
  | .supervision => .DGEG
  | .ispExemption => .AT
  | .registry => .ADENE
  | .receivePren => .ADENE
  | .approvePren => .DGEG
  | .annualReport => .ADENE

/-- Source: DL 71/2008 [corpo] art. 3 n.º 5 (vigor 2013-01-27). ADENE's annual report to DGEG and AT is due by
31 March of each year. -/
def adeneReportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-! ## Art. 5 — registration -/

/-- Elements of the registration declaration (n.º 1 a)-d)). -/
structure Declaration where
  identityAndAddresses : Bool
  cae : Bool
  location : Bool
  description : Bool
  lastYearConsumption : Bool
  licensingDateAndAuthority : Bool

/-- Source: DL 71/2008 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The declaration must contain all elements a)-d). -/
def declarationComplete (d : Declaration) : Bool :=
  d.identityAndAddresses && d.cae && d.location && d.description && d.lastYearConsumption &&
    d.licensingDateAndAuthority

/-- Publication date of DL 71/2008 (Diário da República n.º 74/2008, Série I de 2008-04-15, DB header). -/
def publication : Date := ⟨2008, 4, 15⟩

/-- Source: DL 71/2008 [corpo] art. 21 n.º 1 (vigor 2013-01-27). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_eq : entryIntoForce = ⟨2008, 6, 14⟩ := by decide +kernel

/-- Source: DL 71/2008 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Registration deadline: 4 months from the end of the
first year in which the installation reaches CIE status; if the status already existed at entry into force, 4 months
from entry into force. -/
def registrationDeadline (firstCieYear : Nat) (alreadyCieAtEntry : Bool) : Date :=
  if alreadyCieAtEntry then addMonths entryIntoForce 4 else addMonths ⟨firstCieYear, 12, 31⟩ 4

theorem registrationDeadline_30April (y : Nat) : registrationDeadline y false = ⟨y + 1, 4, 30⟩ := by
  simp [registrationDeadline, addMonths, Date.daysInMonth]

theorem registrationDeadline_transitional : registrationDeadline 0 true = ⟨2008, 10, 14⟩ := by decide

/-- Source: DL 71/2008 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The operator must request extinction of the
registration once the installation no longer meets the art. 2 requirements. -/
def mustDeregister (registered : Bool) (i : Installation) : Bool := registered && !mandatory i

/-! ## Art. 6 — energy audits -/

/-- Audit tiers of art. 6 n.º 1. -/
inductive AuditTier | large | medium
  deriving DecidableEq, Repr

/-- Source: DL 71/2008 [corpo] art. 6 n.º 1 a)-b) (vigor 2015-05-01). Tier a): >= 1000 tep/year; tier b):
>= 500 and < 1000 tep/year; no mandatory audit below 500. -/
def auditTier (tep : Nat) : Option AuditTier :=
  if tep ≥ 1000 then some .large else if tep ≥ 500 then some .medium else none

/-- Source: DL 71/2008 [corpo] art. 6 n.º 1 (vigor 2015-05-01). Periodicity of the mandatory audits: 8 years. -/
def auditPeriodYears : Nat := 8

/-- Source: DL 71/2008 [corpo] art. 6 n.º 1 a)-b) (vigor 2015-05-01). Deadline of the first audit: 4 months after
registration (tier a), or by the end of the year following registration (tier b). -/
def firstAuditDeadline : AuditTier → Date → Date
  | .large, reg => addMonths reg 4
  | .medium, reg => ⟨reg.y + 1, 12, 31⟩

/-- Source: DL 71/2008 [corpo] art. 6 n.º 1 a)-b) (vigor 2015-05-01). Deadline of the k-th audit (k = 0 first),
each 8 years after the previous deadline. -/
def auditDeadline (t : AuditTier) (reg : Date) (k : Nat) : Date :=
  let f := firstAuditDeadline t reg
  { f with y := f.y + auditPeriodYears * k }

/-- **Finding.** Art. 2 n.º 1 («superior») and n.º 4 («inferior») leave exactly 500 tep outside both
routes, for an installation that is not a building of n.º 3. -/
theorem scope_gap_at_500 : mandatory (plain 500) = false ∧ voluntaryEligible (plain 500) = false := by decide

/-- No installation bound by art. 2 n.º 1 had exactly 500 tep in the previous year, the lower edge
of art. 6 n.º 1 b). It may have them in another year, and art. 6 does not say which one counts. -/
theorem audit_tier_b_500_outside_prev_year_scope :
    auditTier 500 = some .medium ∧
    ∀ i : Installation, mandatory i = true → i.prevYearTep ≠ 500 := by
  refine ⟨by decide, ?_⟩
  intro i hm h
  simp [mandatory, cieThreshold, h] at hm

/-- Every mandatory installation has an audit tier (the scope and the audit tiers agree above 500). -/
theorem mandatory_has_tier (i : Installation) (h : mandatory i = true) : (auditTier i.prevYearTep).isSome := by
  simp [mandatory, cieThreshold] at h
  unfold auditTier
  split
  · rfl
  · rw [if_pos (by omega)]; rfl

/-! ## Art. 7 — PREn content and targets -/

/-- Source: DL 71/2008 [corpo] art. 7 n.º 1 (vigor 2015-05-01). Maximum payback (years) of the measures that must be
implemented in the first three years: 5 years for >= 1000 tep/year, 3 years otherwise. -/
def maxPaybackYears (tep : Nat) : Nat := if tep ≥ 1000 then 5 else 3

/-- Source: DL 71/2008 [corpo] art. 7 n.º 1 (vigor 2015-05-01). Window (years) for implementing those measures. -/
def implementationWindowYears : Nat := 3

/-- Source: DL 71/2008 [corpo] art. 7 n.º 1 (vigor 2015-05-01). A measure identified in the audits is mandatory
(to be implemented within the first 3 years) iff its payback is within the tier limit. -/
def measureMandatory (tep : Nat) (paybackMonths : Nat) : Bool := decide (paybackMonths ≤ 12 * maxPaybackYears tep)

/-- Source: DL 71/2008 [corpo] art. 7 n.º 2 a) (vigor 2015-05-01). Energy counted in the intensity indicator: total
consumption, with energy from endogenous waste and other renewable fuels counted at 50 % (in half-tep units). -/
def countedEnergyHalfTep (totalTep renewableTep : Nat) : Nat := 2 * (totalTep - renewableTep) + renewableTep

/-- Source: DL 71/2008 [corpo] art. 7 n.º 3 a) (vigor 2015-05-01). Minimum improvement of energy intensity over
eight years: 6 % for >= 1000 tep/year, 4 % for the others. -/
def minIntensityImprovement (tep : Nat) : Rate := if tep ≥ 1000 then 6000 else 4000

/-- Source: DL 71/2008 [corpo] art. 7 n.º 2-3 (vigor 2015-05-01). Target check: the energy-intensity quotient
(counted energy / VAB or production) improves at least by the tier minimum and the carbon intensity (emissions /
total energy) does not exceed its historical value. Quotients are compared by cross-multiplication (positive bases). -/
def targetsMet (tep : Nat) (e0 v0 e1 v1 : Nat) (co0 en0 co1 en1 : Nat) : Bool :=
  decide ((e1 : Int) * v0 * 100000 ≤ (e0 : Int) * v1 * (100000 - minIntensityImprovement tep)) &&
    decide (co1 * en0 ≤ co0 * en1)

/-- Larger installations face both a longer payback horizon and a stricter target: cliff at 1000 tep. -/
theorem art7_cliff_at_1000 :
    maxPaybackYears 999 = 3 ∧ maxPaybackYears 1000 = 5 ∧
    minIntensityImprovement 999 = 4000 ∧ minIntensityImprovement 1000 = 6000 := by decide

/-! ## Art. 8 — PREn approval -/

/-- Source: DL 71/2008 [corpo] art. 8 n.º 1 (vigor 2013-01-27). The PREn is due 4 months after the deadline of the
energy audit. -/
def prenDeadline (auditDue : Date) : Date := addMonths auditDue 4

/-- Source: DL 71/2008 [corpo] art. 8 n.º 2 (vigor 2013-01-27). If properly instructed, ADENE forwards the PREn to
DGEG within 5 days (`none` if it is not properly instructed). -/
def adeneForwardDeadline (presented : Date) (properlyInstructed : Bool) : Option Date :=
  if properlyInstructed then some (presented.addDays 5) else none

/-- Source: DL 71/2008 [corpo] art. 8 n.º 3, 6 (vigor 2013-01-27). DGEG's decision period: 30 days, or 60 days in the
cases of n.os 4 and 5 (technical visit / new audit). -/
def dgegPeriodDays (visitOrNewAudit : Bool) : Nat := if visitOrNewAudit then 60 else 30

/-- Source: DL 71/2008 [corpo] art. 8 n.º 3, 6, 7 (vigor 2013-01-27). DGEG's deadline from presentation, extended by
the days the count was suspended awaiting the operator's reply under n.º 7. -/
def dgegDeadline (presented : Date) (visitOrNewAudit : Bool) (suspendedDays : Nat) : Date :=
  presented.addDays (dgegPeriodDays visitOrNewAudit + suspendedDays)

/-- Source: DL 71/2008 [corpo] art. 8 n.º 3, 8 (vigor 2013-01-27). The PREn is tacitly approved (becoming an ARCE)
if DGEG has not decided by the deadline. -/
def tacitlyApproved (presented : Date) (visitOrNewAudit : Bool) (suspendedDays : Nat) (decidedBy : Option Date)
    (asOf : Date) : Bool :=
  match decidedBy with
  | some d => decide (dgegDeadline presented visitOrNewAudit suspendedDays < d) &&
      decide (dgegDeadline presented visitOrNewAudit suspendedDays < asOf)
  | none => decide (dgegDeadline presented visitOrNewAudit suspendedDays < asOf)

/-- Source: DL 71/2008 [corpo] art. 8 n.º 5 (vigor 2013-01-27). The new audit is due at most 4 months after DGEG's
notification. -/
def newAuditDeadline (notified : Date) : Date := addMonths notified 4

/-- Source: DL 71/2008 [corpo] art. 8 n.º 4 (vigor 2013-01-27). Approval requires the ADENE technical visit and the
n.º 2 check when the measures do not allow improvement targets; n.º 5: and a new audit when the visit finds room for
improvement. -/
def approvalPreconditionsMet (noTargetsPossible visitDone indicatorsChecked improvementFound newAuditDelivered : Bool) :
    Bool :=
  !noTargetsPossible || (visitDone && indicatorsChecked && (!improvementFound || newAuditDelivered))

/-- Source: DL 71/2008 [corpo] art. 8 n.º 9 (vigor 2013-01-27). The approved ARCE is communicated by DGEG to AT. -/
def arceCommunicatedTo : Body := .AT

/-- Medium-tier timeline: an installation registered in year y must audit by 31 Dec y+1 and file its PREn by
30 April y+2. -/
theorem medium_tier_pren_deadline (reg : Date) :
    prenDeadline (firstAuditDeadline .medium reg) = ⟨reg.y + 2, 4, 30⟩ := by
  simp [prenDeadline, firstAuditDeadline, addMonths, Date.daysInMonth]

/-! ## Art. 9 — progress reports -/

/-- Source: DL 71/2008 [corpo] art. 9 n.º 1 (vigor 2013-01-27). The report on the k-th two-year period (k >= 1) of
an ARCE in force from `start` is due on 30 April of the year after the end of that period. -/
def progressReportDeadline (start : Date) (k : Nat) : Date := ⟨start.y + 2 * k + 1, 4, 30⟩

/-- Source: DL 71/2008 [corpo] art. 9 n.º 2 (vigor 2013-01-27). The report on the last period is the final report
(with the overall balance). -/
def isFinalReport (arcePeriods k : Nat) : Bool := k == arcePeriods

/-- Source: DL 71/2008 [corpo] art. 9 n.º 3 (vigor 2013-01-27). The qualified technician who prepared the report is
jointly liable for its content. -/
def technicianJointlyLiable (preparedByTechnician : Bool) : Bool := preparedByTechnician

/-! ## Art. 12 — incentives -/

/-- Fuel profile for art. 12 n.º 2. -/
inductive FuelProfile | renewablesOnly | gasOnly | gasAndRenewables | other
  deriving DecidableEq, Repr

/-- Source: DL 71/2008 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Cap increase: +25 % (renewables) or +15 % (natural
gas) for installations consuming only those; the mixed case is an explicit reading. -/
def capIncrease (p : FuelProfile) (mixedGasRenewablesAsRenewable : Bool) : Rate :=
  match p with
  | .renewablesOnly => 25000
  | .gasOnly => 15000
  | .gasAndRenewables => if mixedGasRenewablesAsRenewable then 25000 else 15000
  | .other => 0

/-- Source: DL 71/2008 [corpo] art. 12 n.º 1 a) (vigor 1900-01-01). Base cap of the audit refund: 750 EUR. -/
def auditRefundCap : Cents := 75000

/-- Source: DL 71/2008 [corpo] art. 12 n.º 1 b) (vigor 1900-01-01). Base cap of the investment refund: 10 000 EUR. -/
def investmentRefundCap : Cents := 1000000

/-- A cap increased by `r` milli-percent, exact (cents × 10⁻⁵). -/
def raisedCapScaled (cap : Cents) (r : Rate) : Int := cap * (100000 + r)

/-- Source: DL 71/2008 [corpo] art. 12 n.º 1 a), 2, 3 (vigor 1900-01-01). Refund of the mandatory audits (in units of
10⁻⁵ cent): 50 % of the cost, capped (cap raised per n.º 2), only below 1000 tep/year, for operators under an ARCE
(or PNALE installations meeting the >= 1000 requirements, n.º 3), subject to fund availability and recoverable once a
progress report verifies at least 50 % of the ARCE measures. -/
def auditRefundScaled (underArce : Bool) (tep : Nat) (cost : Cents) (p : FuelProfile) (mixedAsRen : Bool)
    (fundAvailable : Bool) (measuresDone : Rate) : Int :=
  if underArce && decide (tep < 1000) && fundAvailable && decide (measuresDone ≥ 50000) then
    min (cost * 50000) (raisedCapScaled auditRefundCap (capIncrease p mixedAsRen))
  else 0

/-- Source: DL 71/2008 [corpo] art. 12 n.º 1 b), 2, 3 (vigor 1900-01-01). Refund of investment in energy-management
and monitoring equipment (units of 10⁻⁵ cent): 25 %, capped (cap raised per n.º 2), subject to fund availability. -/
def investmentRefundScaled (underArce : Bool) (invest : Cents) (p : FuelProfile) (mixedAsRen : Bool)
    (fundAvailable : Bool) : Int :=
  if underArce && fundAvailable then
    min (invest * 25000) (raisedCapScaled investmentRefundCap (capIncrease p mixedAsRen))
  else 0

/-- Raised caps: 937.50 / 862.50 EUR for audits and 12 500 / 11 500 EUR for investment. -/
theorem raised_caps :
    raisedCapScaled auditRefundCap 25000 = 93750 * 100000 ∧
    raisedCapScaled auditRefundCap 15000 = 86250 * 100000 ∧
    raisedCapScaled investmentRefundCap 25000 = 1250000 * 100000 ∧
    raisedCapScaled investmentRefundCap 15000 = 1150000 * 100000 := by decide

/-- The audit refund never exceeds the raised cap and is never above 50 % of the cost. -/
theorem auditRefund_bounded (a : Bool) (t : Nat) (c : Cents) (p : FuelProfile) (m f : Bool) (r : Rate)
    (hc : 0 ≤ c) :
    auditRefundScaled a t c p m f r ≤ raisedCapScaled auditRefundCap (capIncrease p m) ∧
    auditRefundScaled a t c p m f r ≤ c * 50000 := by
  have hc' : (0 : Int) ≤ c := hc
  have hcap : 0 ≤ raisedCapScaled auditRefundCap (capIncrease p m) := by
    cases p <;> cases m <;> decide
  unfold auditRefundScaled
  split
  · exact ⟨Int.min_le_right _ _, Int.min_le_left _ _⟩
  · exact ⟨hcap, by omega⟩

/-- The mixed gas+renewables case: the two readings give different investment caps. -/
theorem art12_mixed_readings_differ :
    raisedCapScaled investmentRefundCap (capIncrease .gasAndRenewables true) ≠
    raisedCapScaled investmentRefundCap (capIncrease .gasAndRenewables false) := by decide

/-! ## Art. 14 — penalties -/

/-- Source: DL 71/2008 [corpo] art. 14 n.º 1 a), 2 (vigor 1900-01-01). Base penalty per tep/year not avoided:
50 EUR (to be updated by the CPI; the updated value is a parameter). -/
def penaltyPerTep : Cents := 5000

/-- Source: DL 71/2008 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Penalties apply only if the ARCE targets/measures
were missed and the deviation was not recovered in the year after the final report. -/
def penaltyTriggered (missed recoveredNextYear : Bool) : Bool := missed && !recoveredNextYear

/-- Source: DL 71/2008 [corpo] art. 14 n.º 1 a)-b) (vigor 1900-01-01). Amount due (cents): at a final deviation
>= 25 %, `rate` per tep/year not avoided, increased by 100 % on recidivism; at >= 50 %, in addition, repayment of the
art. 12 n.º 1-2 support received and of the proportional ARCE benefits. -/
def penalty (missed recoveredNextYear : Bool) (deviation : Rate) (tepNotAvoided : Nat) (recidivist : Bool)
    (supportReceived proportionalBenefits : Cents) (rate : Cents := penaltyPerTep) : Cents :=
  if penaltyTriggered missed recoveredNextYear then
    (if deviation ≥ 25000 then rate * tepNotAvoided * (if recidivist then 2 else 1) else 0) +
    (if deviation ≥ 50000 then supportReceived + proportionalBenefits else 0)
  else 0

/-- Source: DL 71/2008 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Refund (units of 10⁻⁵ cent) of 75 % of the sums
paid, by dispatch of the DGEG director-general, if the deviations are recovered in the year after the penalty. -/
def penaltyRefundScaled (paid : Cents) (recoveredYearAfter dispatch : Bool) : Int :=
  if recoveredYearAfter && dispatch then paid * 75000 else 0

/-- Source: DL 71/2008 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The sums collected by DGEG go wholly to the Fundo
de Eficiência Energética. -/
def penaltyDestinationShareFEE : Rate := 100000

/-- Cliff: at 24.999 % nothing is due; at 25 % the full per-tep penalty applies. -/
theorem penalty_cliff_at_25 (n : Nat) (s b : Cents) :
    penalty true false 24999 n false s b = 0 ∧ penalty true false 25000 n false s b = 5000 * n := by
  simp [penalty, penaltyTriggered, penaltyPerTep]

/-- Recidivism exactly doubles the per-tep penalty (between 25 % and 50 %). -/
theorem recidivism_doubles (d : Rate) (n : Nat) (s b : Cents) (h1 : 25000 ≤ d) (h2 : d < 50000) :
    penalty true false d n true s b = 2 * penalty true false d n false s b := by
  unfold Rate at *
  have h1' : (25000 : Int) ≤ d := h1
  have h2' : ¬ ((50000 : Int) ≤ d) := by omega
  simp only [penalty, penaltyTriggered, Bool.not_false, Bool.and_self, if_true, ge_iff_le]
  rw [if_pos h1', if_pos h1', if_neg h2']
  simp only [Bool.false_eq_true, if_false]
  unfold Cents at *
  omega

/-! ## Art. 15 and 17 — coimas -/

/-- Offences of art. 15 n.º 1. -/
inductive Offence
  /-- a) breach of art. 4 n.º 1 a)-c) (register, audit, prepare and submit the PREn) -/
  | registrationAuditPren
  /-- b) breach of art. 9 n.º 1-2 (progress / final reports) or art. 10 n.º 2 -/
  | reports
  deriving DecidableEq, Repr

/-- Source: DL 71/2008 [corpo] art. 15 n.º 1-3 (vigor 1900-01-01). Coima frame (min, max) in cents: a) 250-3500 EUR,
b) 150-300 EUR, both doubled for legal persons; negligence is punishable (same frame). -/
def coimaFrame (o : Offence) (legalPerson : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match o with
    | .registrationAuditPren => (25000, 350000)
    | .reports => (15000, 30000)
  if legalPerson then (2 * lo, 2 * hi) else (lo, hi)

/-- Source: DL 71/2008 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Negligence is punishable. -/
def punishable (intentional negligent : Bool) : Bool := intentional || negligent

/-- Source: DL 71/2008 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Coima revenue: 60 % to the State, 40 % to the Fundo
de Eficiência Energética (units of 10⁻⁵ cent). -/
def coimaSplitScaled (amount : Cents) : Int × Int := (amount * 60000, amount * 40000)

/-- Source: DL 71/2008 [corpo] art. 17 n.º 1 (vigor 1900-01-01). DGEG processes the offences and applies the coimas. -/
def sanctioningAuthority : Body := .DGEG

theorem coimaSplit_total (a : Cents) : (coimaSplitScaled a).1 + (coimaSplitScaled a).2 = a * 100000 := by
  unfold coimaSplitScaled Cents at *
  show a * 60000 + a * 40000 = a * 100000
  omega

theorem coimaFrame_wellFormed (o : Offence) (lp : Bool) : (coimaFrame o lp).1 ≤ (coimaFrame o lp).2 := by
  cases o <;> cases lp <;> decide

/-! ## Art. 18 — fees -/

/-- Source: DL 71/2008 [corpo] art. 18 n.º 1 a) (vigor 2013-01-27). Base PREn fee: 350 EUR, or 750 EUR for
installations with >= 1000 tep/year. -/
def prenFeeBase (tep : Nat) : Cents := if tep ≥ 1000 then 75000 else 35000

/-- Source: DL 71/2008 [corpo] art. 18 n.º 1 a) (vigor 2013-01-27). PREn fee with the 50 % surcharge "nos casos
previstos no n.º 3 do artigo 8.º" (exact: the base fees are even, so 1.5 × is an integer number of cents). -/
def prenFee (tep : Nat) (surcharged : Bool) : Cents :=
  if surcharged then prenFeeBase tep * 3 / 2 else prenFeeBase tep

/-- Readings of the art. 18 surcharge cross-reference. -/
inductive SurchargeReading
  /-- every PREn: art. 8 n.º 3 governs the decision on every plan -/
  | everyPren
  /-- only plans approved tacitly under art. 8 n.º 3 -/
  | tacitApproval
  /-- the special cases of art. 8 n.os 4-6 (visit / new audit), arguably intended -/
  | visitOrNewAudit
  deriving DecidableEq, Repr

/-- Source: DL 71/2008 [corpo] art. 18 n.º 1 a) (vigor 2013-01-27). Whether the surcharge applies, per reading. -/
def surchargeApplies : SurchargeReading → (tacit visitOrNewAudit : Bool) → Bool
  | .everyPren, _, _ => true
  | .tacitApproval, t, _ => t
  | .visitOrNewAudit, _, v => v

/-- Source: DL 71/2008 [corpo] art. 18 n.º 2 (vigor 2013-01-27). The fee is payable by the operator within 30 days of
notification of ADENE's collection document. -/
def feePaymentDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: DL 71/2008 [corpo] art. 18 n.º 3-4 (vigor 2013-01-27). The act may be performed once the collection
document has been issued; the fee revenue goes to ADENE. -/
def actMayProceed (collectionDocIssued : Bool) : Bool := collectionDocIssued

/-- **Finding, depends on the reading.** The readings give different fees for the same plan (e.g. an
express, non-tacit approval with no visit). -/
theorem art18_surcharge_readings_differ (tep : Nat) :
    prenFee tep (surchargeApplies .everyPren false false) ≠
      prenFee tep (surchargeApplies .visitOrNewAudit false false) ∧
    prenFee tep (surchargeApplies .tacitApproval true false) ≠
      prenFee tep (surchargeApplies .visitOrNewAudit true false) := by
  simp only [surchargeApplies, prenFee, prenFeeBase]
  by_cases h : tep ≥ 1000 <;> simp [h]

/-- **Finding, only under the "every PREn" reading.** The base fees of 350 / 750 EUR are never
charged without the surcharge. -/
theorem art18_allPren_reading_base_fee_dead (tep : Nat) (t v : Bool) :
    prenFee tep (surchargeApplies .everyPren t v) ≠ prenFeeBase tep := by
  simp only [surchargeApplies, prenFee, prenFeeBase]
  by_cases h : tep ≥ 1000 <;> simp [h]

/-! ## Art. 21 — transitional -/

/-- Source: DL 71/2008 [corpo] art. 21 n.º 2 (vigor 2013-01-27). Plans approved under DL 58/82 and DL 428/83 stay in
force for their terms; their holders may request conversion into an ARCE, proposing the necessary changes. -/
def legacyPlanStatus (approvedUnderOldRegime requestsConversion proposesChanges : Bool) : Option Bool :=
  if approvedUnderOldRegime then some (requestsConversion && proposesChanges) else none

end Law.Acts.DL_71_2008.P007
