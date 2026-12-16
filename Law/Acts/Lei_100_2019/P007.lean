import Law.Common

/-!
# Lei n.º 100/2019 (Estatuto do Cuidador Informal) — batch 007

Articles formalized:
* context `decreto`: 8 n.º 2, 14, 15 (n.º 1 and 2);
* context `anexo` (the Estatuto): 2, 6, 13, 16, 17, 21.
Nothing triaged.

## Modelling choices and readings
* Day periods ("120 dias") are calendar days counted from the day after the trigger: deadline = trigger + 120 days,
  the deadline day itself counting. Month periods ("12 meses", "6 meses") end on the same day of the month that many
  months later (last day of that month if the day does not exist). The statute does not say how periods are counted;
  this is a reading.
* Decreto art. 14 states "no prazo de 120 dias" without a trigger; it is read as running from the entry into force of
  the law, like art. 15 n.º 1. The entry-into-force date (day after publication, 2019-09-06) is taken from decreto
  art. 16 n.º 1, defined locally with its own source line.
* Decreto art. 8 n.º 1 (choice of territories by social fragility) is judgment and is not encoded; n.º 2 is the
  12-month duration counted from the entry into force of the art. 15 n.º 1 portaria (an input date).
* Anexo art. 2: kinship is an input (spouse/partner, blood relative or affine with its degree, or none). "Até ao 4.º
  grau da linha reta ou da linha colateral" is read as degree ≤ 4 in either line. "Comprovadamente", "vivência de
  entreajuda e partilha de recursos", "forma permanente" / "regular" are Bool inputs. N.º 5: an unemployment-benefit
  recipient counts as receiving professional pay, so is excluded from the principal categories.
* Anexo art. 2 n.º 2 b) "não sendo familiar": two readings are encoded. Narrow: not within the a) family circle
  (spouse, partner, relative or affine up to the 4th degree). Broad: no kinship at all. They differ for a relative
  beyond the 4th degree who cohabits with the same fiscal domicile (`distantRelative_readings_differ`): under the
  broad reading such a person is neither a) nor b). Left as a note: "familiar" is undefined in the Estatuto and the
  narrow reading closes the gap.
* Anexo art. 6 n.º 2 c): "10 dias úteis" counts the working days after the change; which days are working days
  (weekends, holidays) is an input predicate. The duties in n.º 1 and n.º 2 a), b), d) are Bool inputs; their joint
  observance feeds the art. 17 n.º 1 e) cessation ground together with the "informação fundamentada".
* Anexo art. 13: the percentage of the IAS is "a definir em diploma próprio": both the IAS and the percentage are
  parameters (percentage in milli-percent, 100 % = 100000). "Não ser superior" = income ≤ threshold, exact.
* Anexo art. 16: n.º 3 ("a suspensão prevista no número anterior") exempts a minor only from the n.º 2 ground
  (institutionalisation / hospitalisation), not from n.º 1. N.º 4: payment resumes in the month after the month in
  which the ISS learns of the facts.
* Anexo art. 17 n.º 2: "suspensão ... por período superior a 6 meses" = the evaluation date is strictly after the
  suspension start + 6 months.
* Anexo art. 21: months of care, recognition and registration are inputs. N.º 2 "no prazo de seis meses após a
  cessação" is read as a contract date on or after the end of care and not later than end + 6 months. The incentive
  measure of DL 72/2017 itself is not encoded; only the conditions this article adds or waives.

## Notes (not findings)
* Anexo art. 16 n.º 1 (stopping permanent care for more than 30 days suspends) and art. 17 n.º 1 b) (cessation of
  the art. 2 n.º 2 situations, which require permanent care) overlap on their face; read as temporary interruption
  (suspension) versus loss of the status (cessation). Not decided here: both are separate predicates.
* `exactly30days_no_suspension`, `exactly6months_no_cessation`: the "superior a" thresholds are strict.

## Findings
None.

## Left out
Decreto art. 8 n.º 1, art. 15 n.º 1 a)/b) content of the regulations (only their deadline is encoded); anexo art. 21
n.º 1 incentive amounts (in DL 72/2017, not read here).
-/

namespace Law.Acts.Lei_100_2019.P007

open Law

/-! ## Calendar helpers -/

/-- Same day of the month `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := t.m - 1 + n
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- An act dated `act` is on time for `deadline` (the deadline day itself counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-- Number of working days among the `k` days following `start` (`start` itself excluded). -/
def workingDaysAfter (isWorkingDay : Date → Bool) (start : Date) : Nat → Nat
  | 0 => 0
  | k + 1 => workingDaysAfter isWorkingDay start k + (if isWorkingDay (start.addDays (k + 1)) then 1 else 0)

/-- Working days never exceed calendar days. -/
theorem workingDaysAfter_le (w : Date → Bool) (s : Date) (k : Nat) : workingDaysAfter w s k ≤ k := by
  induction k with
  | zero => simp [workingDaysAfter]
  | succ k ih =>
    simp only [workingDaysAfter]
    split <;> omega

/-! ## Decreto art. 16 (outside the batch) — entry into force -/

/-- Source: Lei 100/2019 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The law enters into force on the day after its
publication (published in DR 2019-09-06), i.e. 2019-09-07. -/
def lawInForce : Date := ⟨2019, 9, 7⟩

/-! ## Decreto art. 8 — pilot projects -/

/-- Source: Lei 100/2019 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The pilot projects run for 12 months from the
entry into force of the portaria of art. 15 n.º 1; returns the last day of the period. -/
def pilotEnd (portariaInForce : Date) : Date := addMonths portariaInForce 12

/-- Source: Lei 100/2019 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Whether a pilot project is running on `day`. -/
def pilotRunning (portariaInForce day : Date) : Bool :=
  decide (portariaInForce ≤ day) && onTime (pilotEnd portariaInForce) day

/-- The 12-month period is exactly one calendar year later, same month. -/
theorem pilotEnd_next_year (t : Date) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    (pilotEnd t).y = t.y + 1 ∧ (pilotEnd t).m = t.m := by
  simp only [pilotEnd, addMonths]
  omega

/-! ## Decreto art. 14 — labour protection of non-principal caregivers -/

/-- Source: Lei 100/2019 [decreto] art. 14 (vigor 1900-01-01). The Government identifies the measures needed to
reinforce the labour protection of non-principal informal caregivers within 120 days (read: from the law's entry into
force). -/
def labourMeasuresDeadline : Date := lawInForce.addDays 120

/-- Source: Lei 100/2019 [decreto] art. 14 (vigor 1900-01-01). The identification was made on time. -/
def labourMeasuresOnTime (identifiedOn : Date) : Bool := onTime labourMeasuresDeadline identifiedOn

/-! ## Decreto art. 15 — regulation -/

/-- Source: Lei 100/2019 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Maximum deadline (120 days from the entry into
force of the law) for both the pilot-project portaria (a) and the specific regulation of the Estatuto (b). -/
def regulationDeadline : Date := lawInForce.addDays 120

/-- The 120-day deadlines of art. 14 and art. 15 n.º 1 fall on 2020-01-05. -/
theorem regulationDeadline_eq : regulationDeadline = ⟨2020, 1, 5⟩ := by decide +kernel

/-- Source: Lei 100/2019 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The portaria (a) and the regulation (b) were
approved on time. -/
def regulationsOnTime (portariaApproved statuteRegulated : Date) : Bool :=
  onTime regulationDeadline portariaApproved && onTime regulationDeadline statuteRegulated

/-- Source: Lei 100/2019 [decreto] art. 15 n.º 1 b) (vigor 1900-01-01). The specific regulation of the Estatuto must
include the terms of recognition and of maintenance of recognition (Estatuto art. 4 n.º 3). -/
def statuteRegulationComplete (coversRecognition coversMaintenance : Bool) : Bool :=
  coversRecognition && coversMaintenance

/-- Source: Lei 100/2019 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Rights within the scope of the pilot projects
may be specifically regulated only after the projects have been evaluated. -/
def pilotRightsRegulationAllowed (pilotsEvaluated : Bool) : Bool := pilotsEvaluated

/-- If the portaria entered into force no later than the art. 15 deadline, the pilot projects ended in early 2021
at the latest (same month and day as the portaria, one year later). -/
theorem pilot_ends_by_2021 (t : Date) (h : t ≤ regulationDeadline) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    (pilotEnd t).y ≤ 2021 := by
  have hk : t.key ≤ (⟨2020, 1, 5⟩ : Date).key := by
    rw [← regulationDeadline_eq]; exact h
  have := pilotEnd_next_year t h1 h2
  simp only [Date.key] at hk
  omega

/-! ## Anexo art. 2 — informal caregiver -/

/-- Kinship of the caregiver to the cared-for person. -/
inductive Kinship
  | spouseOrPartner
  | relative (degree : Nat)
  | affine (degree : Nat)
  | none
  deriving DecidableEq, Repr

/-- Within the art. 2 n.º 2 a) family circle: spouse or partner, relative or affine up to the 4th degree. -/
def Kinship.inFamilyCircle : Kinship → Bool
  | .spouseOrPartner => true
  | .relative d => decide (d ≤ 4)
  | .affine d => decide (d ≤ 4)
  | .none => false

/-- Facts about the care relationship. -/
structure CareFacts where
  kinship : Kinship
  /-- "acompanha e cuida ... de forma permanente" -/
  permanentCare : Bool
  /-- "de forma regular" -/
  regularCare : Bool
  /-- "comprovadamente, uma vivência de entreajuda e partilha de recursos" -/
  provenMutualSupport : Bool
  /-- "vivendo em comunhão de habitação" -/
  cohabits : Bool
  sameFiscalDomicile : Bool
  /-- pay from professional activity -/
  professionalPay : Bool
  /-- pay for the care provided -/
  paidForCare : Bool
  /-- receives unemployment benefits (n.º 5) -/
  unemploymentBenefit : Bool
  deriving Repr

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 5 (vigor 2024-11-11). A recipient of unemployment benefits is treated
as exercising paid professional activity. -/
def CareFacts.effectiveProfessionalPay (c : CareFacts) : Bool := c.professionalPay || c.unemploymentBenefit

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 2 a) (vigor 2024-11-11). Principal caregiver, family branch: family
circle, permanent care, proven mutual support and resource sharing (fiscal domicile irrelevant), no professional pay
and no pay for the care. -/
def principalFamily (c : CareFacts) : Bool :=
  c.kinship.inFamilyCircle && c.permanentCare && c.provenMutualSupport &&
    !c.effectiveProfessionalPay && !c.paidForCare

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 2 b) (vigor 2024-11-11). Principal caregiver, non-family branch:
permanent care, cohabitation with the same fiscal domicile, no professional pay and no pay for the care.
`broadFamily` selects the reading of "não sendo familiar": `false` = outside the a) family circle, `true` = no
kinship at all. -/
def principalNonFamily (broadFamily : Bool) (c : CareFacts) : Bool :=
  let notFamily := if broadFamily then c.kinship == .none else !c.kinship.inFamilyCircle
  notFamily && c.permanentCare && c.cohabits && c.sameFiscalDomicile &&
    !c.effectiveProfessionalPay && !c.paidForCare

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 2 (vigor 2024-11-11). Principal informal caregiver. -/
def isPrincipal (broadFamily : Bool) (c : CareFacts) : Bool :=
  principalFamily c || principalNonFamily broadFamily c

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 3 (vigor 2024-11-11). Non-principal informal caregiver: regular but not
permanent care; pay is irrelevant. -/
def isNonPrincipal (c : CareFacts) : Bool := c.regularCare && !c.permanentCare

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 4 (vigor 2024-11-11). Under shared custody, each parent may be a
non-principal caregiver when the n.º 3 conditions hold for that parent. -/
def sharedCustodyParentNonPrincipal (sharedCustody : Bool) (c : CareFacts) : Bool :=
  sharedCustody && isNonPrincipal c

/-- Source: Lei 100/2019 [anexo] art. 2 n.º 1 (vigor 2024-11-11). Informal caregiver = principal or non-principal. -/
def isInformalCaregiver (broadFamily : Bool) (c : CareFacts) : Bool :=
  isPrincipal broadFamily c || isNonPrincipal c

/-- The two categories are mutually exclusive (permanent vs. not permanent care). -/
theorem principal_nonPrincipal_disjoint (b : Bool) (c : CareFacts) :
    ¬ (isPrincipal b c = true ∧ isNonPrincipal c = true) := by
  cases c with
  | mk k p r m co sd pp pc ub =>
    cases p <;> simp [isPrincipal, principalFamily, principalNonFamily, isNonPrincipal]

/-- An unemployment-benefit recipient is never a principal caregiver (n.º 5), whatever the other facts. -/
theorem unemployed_not_principal (b : Bool) (c : CareFacts) (h : c.unemploymentBenefit = true) :
    isPrincipal b c = false := by
  cases c with
  | mk k p r m co sd pp pc ub =>
    simp at h; subst h
    simp [isPrincipal, principalFamily, principalNonFamily, CareFacts.effectiveProfessionalPay]

/-- The readings of "não sendo familiar" differ: a 5th-degree relative who cares permanently, cohabits with the same
fiscal domicile and is unpaid is a principal caregiver under the narrow reading and no caregiver of the principal
kind under the broad one (and not under a), being outside the 4th degree). -/
theorem distantRelative_readings_differ :
    let c : CareFacts := ⟨.relative 5, true, false, true, true, true, false, false, false⟩
    isPrincipal false c = true ∧ isPrincipal true c = false := by
  decide

/-! ## Anexo art. 6 — duties of the caregiver -/

/-- Source: Lei 100/2019 [anexo] art. 6 n.º 2 c) (vigor 2024-11-11). The caregiver informs social security of any
change in the situation that grounded the recognition within 10 working days: at most 10 working days elapse after
the change up to and including the day of the report. -/
def changeReportedOnTime (isWorkingDay : Date → Bool) (changeOn reportOn : Date) : Bool :=
  decide (changeOn ≤ reportOn) &&
    decide (workingDaysAfter isWorkingDay changeOn (reportOn.toDays - changeOn.toDays) ≤ 10)

/-- A report within 10 calendar days of the change is always on time, whatever the working-day calendar. -/
theorem report_within_10_calendar_days (w : Date → Bool) (c r : Date) (h : c ≤ r)
    (h10 : r.toDays - c.toDays ≤ 10) : changeReportedOnTime w c r = true := by
  have := workingDaysAfter_le w c (r.toDays - c.toDays)
  simp only [changeReportedOnTime, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨h, by omega⟩

/-- Duties of art. 6 (each judged by the competent professionals). -/
structure Duties where
  /-- n.º 1 a) to j): duties towards the cared-for person, all observed -/
  careDutiesObserved : Bool
  /-- n.º 2 a) communicate health changes to the health team -/
  healthChangesCommunicated : Bool
  /-- n.º 2 b) take part in training -/
  trainingAttended : Bool
  /-- n.º 2 c) change reported within 10 working days (when there was a change) -/
  changeReportedInTime : Bool
  /-- n.º 2 d) cooperate with ISS inspections -/
  inspectionCooperation : Bool
  deriving Repr

/-- Source: Lei 100/2019 [anexo] art. 6 n.º 1 e n.º 2 (vigor 2024-11-11). All duties of the caregiver observed. -/
def Duties.allObserved (d : Duties) : Bool :=
  d.careDutiesObserved && d.healthChangesCommunicated && d.trainingAttended &&
    d.changeReportedInTime && d.inspectionCooperation

/-! ## Anexo art. 13 — means test -/

/-- Source: Lei 100/2019 [anexo] art. 13 (vigor 1900-01-01). The principal-caregiver allowance requires the relevant
household income not to exceed a percentage (milli-percent, to be set by a separate diploma) of the IAS in force. -/
def meansTestMet (householdIncome ias : Cents) (pct : Rate) : Bool :=
  decide (householdIncome * 100000 ≤ scaled ias pct)

/-- Lower income never fails a test that higher income passes. -/
theorem meansTest_antitone (a b ias : Cents) (pct : Rate) (hab : a ≤ b)
    (h : meansTestMet b ias pct = true) : meansTestMet a ias pct = true := by
  unfold meansTestMet at *
  simp only [decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-! ## Anexo art. 16 — suspension -/

/-- Source: Lei 100/2019 [anexo] art. 16 n.º 1, 2 e 3 (vigor 1900-01-01). The allowance is suspended when the
caregiver stops permanent care for more than 30 days (n.º 1), or when the cared-for person is institutionalised
(social response or RNCCI unit) or hospitalised for more than 30 days (n.º 2), except, for n.º 2 only, when the
cared-for person is a minor and the principal caregiver keeps permanent accompaniment (n.º 3). -/
def suspended (daysWithoutPermanentCare daysInstitutionalisedOrHospital : Nat)
    (caredIsMinor caregiverKeepsPermanentAccompaniment : Bool) : Bool :=
  decide (daysWithoutPermanentCare > 30) ||
    (decide (daysInstitutionalisedOrHospital > 30) && !(caredIsMinor && caregiverKeepsPermanentAccompaniment))

/-- Source: Lei 100/2019 [anexo] art. 16 n.º 4 (vigor 1900-01-01). When the suspending situation ends, payment
resumes in the month after the one in which the ISS learns of the facts; returns (year, month). -/
def resumptionMonth (issLearnsOn : Date) : Nat × Nat :=
  if issLearnsOn.m ≥ 12 then (issLearnsOn.y + 1, 1) else (issLearnsOn.y, issLearnsOn.m + 1)

/-- The 30-day thresholds are strict: exactly 30 days never suspends. -/
theorem exactly30days_no_suspension (a b : Nat) (m k : Bool) (ha : a ≤ 30) (hb : b ≤ 30) :
    suspended a b m k = false := by
  have h1 : ¬ a > 30 := by omega
  have h2 : ¬ b > 30 := by omega
  simp [suspended, h1, h2]

/-- The n.º 3 minor exemption does not reach the n.º 1 ground. -/
theorem minor_exemption_not_for_n1 (a b : Nat) (ha : a > 30) :
    suspended a b true true = true := by
  simp [suspended, ha]

/-! ## Anexo art. 17 — cessation -/

/-- Grounds of art. 17 n.º 1. -/
structure CessationFacts where
  /-- a) the cared-for person or the caregiver no longer resides in Portugal -/
  residenceLost : Bool
  /-- b) the art. 2 n.º 2 situation has ceased -/
  principalSituationCeased : Bool
  /-- c) permanent and definitive incapacity, or dependence, of the caregiver -/
  caregiverIncapacityOrDependence : Bool
  /-- d) death of either -/
  death : Bool
  /-- e) art. 6 duties not all observed ... -/
  duties : Duties
  /-- ... established by reasoned information from social-security or health professionals -/
  reasonedProfessionalInformation : Bool
  /-- f) the recognition conditions of art. 4 (or its maintenance) no longer hold -/
  recognitionConditionsLost : Bool
  deriving Repr

/-- Source: Lei 100/2019 [anexo] art. 17 n.º 1 (vigor 2024-11-11). Any of the n.º 1 cessation grounds. -/
def cessationGround (f : CessationFacts) : Bool :=
  f.residenceLost || f.principalSituationCeased || f.caregiverIncapacityOrDependence || f.death ||
    (!f.duties.allObserved && f.reasonedProfessionalInformation) || f.recognitionConditionsLost

/-- Source: Lei 100/2019 [anexo] art. 17 n.º 2 (vigor 2024-11-11). The right also ceases when the art. 16 suspension
has lasted more than 6 months on the evaluation date. -/
def suspensionTooLong (suspendedSince : Option Date) (onDate : Date) : Bool :=
  match suspendedSince with
  | some s => decide (addMonths s 6 < onDate)
  | none => false

/-- Source: Lei 100/2019 [anexo] art. 17 n.º 1 e 2 (vigor 2024-11-11). The right to the allowance ceases. -/
def allowanceCeases (f : CessationFacts) (suspendedSince : Option Date) (onDate : Date) : Bool :=
  cessationGround f || suspensionTooLong suspendedSince onDate

/-- Source: Lei 100/2019 [anexo] art. 17 n.º 3 (vigor 2024-11-11). Cessation of the allowance automatically ends the
art. 4 recognition. -/
def recognitionSubsists (recognisedBefore : Bool) (f : CessationFacts) (suspendedSince : Option Date)
    (onDate : Date) : Bool :=
  recognisedBefore && !allowanceCeases f suspendedSince onDate

/-- A suspension of exactly 6 months (evaluation on the end day) does not yet cease the right. -/
theorem exactly6months_no_cessation (s : Date) :
    suspensionTooLong (some s) (addMonths s 6) = false := by
  have : ¬ (addMonths s 6).key < (addMonths s 6).key := by omega
  simp only [suspensionTooLong]
  exact decide_eq_false this

/-- Breach of the art. 6 duties alone, without reasoned professional information, is not a cessation ground. -/
theorem breach_needs_reasoned_information (f : CessationFacts)
    (h : f.reasonedProfessionalInformation = false) (ha : f.residenceLost = false)
    (hb : f.principalSituationCeased = false) (hc : f.caregiverIncapacityOrDependence = false)
    (hd : f.death = false) (hf : f.recognitionConditionsLost = false) : cessationGround f = false := by
  simp [cessationGround, h, ha, hb, hc, hd, hf]

/-! ## Anexo art. 21 — labour-market integration -/

/-- Source: Lei 100/2019 [anexo] art. 21 n.º 1 e 3 (vigor 1900-01-01). A recognised principal caregiver who cared for
25 months or more counts as very-long-term unemployed for the hiring incentive of DL 72/2017, provided they register
at the employment centre after care ends; the registration-time and age conditions of that measure are waived. -/
def treatedAsVeryLongTermUnemployed (recognisedPrincipal : Bool) (monthsOfCare : Nat)
    (registeredAfterCareEnded : Bool) : Bool :=
  recognisedPrincipal && decide (monthsOfCare ≥ 25) && registeredAfterCareEnded

/-- Source: Lei 100/2019 [anexo] art. 21 n.º 2 (vigor 1900-01-01). The contribution exemption applies to an
open-ended employment contract concluded within six months after care ends. -/
def contributionExemptionApplies (recognisedPrincipal : Bool) (monthsOfCare : Nat) (registeredAfterCareEnded : Bool)
    (openEndedContract : Bool) (careEnded contractOn : Date) : Bool :=
  treatedAsVeryLongTermUnemployed recognisedPrincipal monthsOfCare registeredAfterCareEnded &&
    openEndedContract && decide (careEnded ≤ contractOn) && onTime (addMonths careEnded 6) contractOn

/-- 24 months of care never suffice, whatever else holds. -/
theorem months24_insufficient (r g o : Bool) (e c : Date) :
    contributionExemptionApplies r 24 g o e c = false := by
  simp [contributionExemptionApplies, treatedAsVeryLongTermUnemployed]

/-- A fixed-term contract never benefits from the n.º 2 exemption. -/
theorem fixedTerm_excluded (r g : Bool) (n : Nat) (e c : Date) :
    contributionExemptionApplies r n g false e c = false := by
  simp [contributionExemptionApplies]

end Law.Acts.Lei_100_2019.P007
