import Law.Common

/-!
# Decreto-Lei n.º 262/2012 (segurança nuclear das instalações nucleares), batch 007

## Articles formalized
* [corpo] 8: the 10-working-day written notification period counted from the event (n.º 1), the immediate
  notification + later written confirmation for the emergency cases of arts. 25.º n.ºs 6-7 and 27.º n.º 6, the
  10-working-day reply to regulator requests (immediate in emergencies, n.º 2), the extension by the regulator (n.º 3),
  the 30-working-day approval decisions (n.º 4) and the six-month certification decision (n.º 5).
* [corpo] 15: approval of the safety policy at licensing and of every later change (submitted within the art. 8.º
  n.º 1 period, extendable under n.º 3), and the review at least every 10 years (n.º 6).
* [corpo] 24: periodic verification of every operation / radiological-protection team member at least every 3 years.
* [corpo] 25: the internal emergency plan: tested before a new installation operates above a threshold that must be
  below maximum power (n.º 3), tested at intervals of at most one year (n.º 5), and the duty to notify every emergency
  to the regulator (n.º 6) and to civil protection / external-plan entity per the plan's levels (n.º 7).
* [corpo] 31: the annual report, sent by 31 March of each year, with the safety committee opinion for research
  installations.
* [corpo] 35: the three coima frames as fractions of the RGCO maximum (muito grave [2/3 max, max], grave
  [1/2 max, 2/3 max], leve [min, 1/2 max]), halving of both limits for negligence (n.º 4), attempt (n.º 5) and the
  persistence of the omitted duty (n.º 6). The classification of the listed offences is encoded as an enumeration.
* [corpo] 37: the 60 % State / 40 % regulator split of the coima proceeds.
* [corpo] 40: the one-year compliance window for pre-existing licence holders (n.º 1), notification duties from entry
  into force (n.º 2), and the 14 August 2014 cut-off for art. 4.º n.º 4 (n.º 3).

## Modelling choices and readings
* Working days are not computed from a holiday calendar: periods of art. 8.º take the number of working days elapsed
  since the trigger as input. "De imediato" is modelled as 0 working days.
* Coima amounts are integer cents; frames are compared in units of 1/12 cent (`12 * x`) so that 1/2, 2/3 and the
  negligence halving are exact. The RGCO limits (DL 433/82 art. 17.º) are read in this session and encoded locally.
  RGCO art. 17.º n.º 1 gives the minimum only for natural persons; it is used for legal persons too (the statute sets
  no other minimum).
* Art. 35.º n.º 4 halves "os limites mínimo e máximo". We take as base the RGCO maximum for intentional conduct
  (reading A). If the "montante máximo da coima aplicável" were already the RGCO negligent maximum (art. 17.º n.º 3),
  the halving would apply twice (reading B); `negligence_readings_differ` shows reading B halves every upper limit
  once more. Reading A is the natural one, since art. 35.º n.º 4 is the "lei" that displaces art. 17.º n.º 3.
* Adjacent frames share their endpoint (e.g. exactly half the maximum is both leve and grave,
  `leve_grave_share_endpoint`). This is the usual drafting of graded frames and is a note, not a finding.
* Art. 35.º n.º 2 m) ("não disponibilização de informação a prestar à autoridade reguladora", grave) and n.º 3 a)
  (breach of non-emergency notification duties, leve) can describe the same omission; n.º 3 a) is the special rule.
  Noted, not a finding.
* Art. 8.º n.º 1 lists art. 27.º n.º 6 as an emergency notification "à autoridade reguladora", while art. 27.º n.º 6
  itself names the COMRSIN, the external-plan entity and civil protection. Left as a note.
* Art. 40.º: entry into force is the day after publication (art. 42.º n.º 1; DR of 2012-12-17), i.e. 2012-12-18; the
  one-year period is taken to end on 2013-12-18 (corresponding day).

## Findings
* `certification_deadline_literal_none`, `certification_deadline_readings_differ`: art. 8 n.º 5 has
  the wrong reference. It gives the regulator «um prazo de seis meses para emitir a decisão de
  certificação prevista no n.º 1 do artigo 38.º», but art. 38 (unchanged since 2012) is the «Regime
  subsidiário» of the contraordenações, has a single paragraph and provides for no certification.
  The certification is the one of art. 40 n.º 1, «devendo esta emitir correspondente certificação».
  Only the reference is wrong: the six months can only be meant for art. 40 n.º 1, so it is not
  claimed that the regulator has no deadline.

## Left out
* The qualitative content of arts. 15.º n.ºs 3-5, 24.º n.ºs 1, 3-4, 25.º n.º 1 a)-g), 2, 4, 31.º n.º 1 (contents of the
  policy, training plans, plan, report), which carry no decidable condition beyond the named `Bool` inputs.
-/

namespace Law.Acts.DL_262_2012.P007

open Law

/-! ## Art. 8.º — notification and decision periods -/

/-- Source: DL 262/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Ordinary written notification period: 10 working days from the event. -/
def notificationWorkingDays : Nat := 10

/-- Source: DL 262/2012 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Period to answer a regulator request: 10 working days. -/
def requestReplyWorkingDays : Nat := 10

/-- Source: DL 262/2012 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Regulator's period for the approval decisions of arts. 15.º n.º 2, 17.º n.º 4, 27.º n.º 1, 28.º n.º 3 and 30.º n.º 6. -/
def approvalDecisionWorkingDays : Nat := 30

/-- Source: DL 262/2012 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Regulator's period, in months, for the certification decision. -/
def certificationDecisionMonths : Nat := 6

/-- Source: DL 262/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The notifications of art. 7.º: the emergency cases
(arts. 25.º n.ºs 6-7 and 27.º n.º 6) and all others. -/
inductive NotificationKind
  | emergency25_6   -- art. 25.º n.º 6
  | emergency25_7   -- art. 25.º n.º 7
  | emergency27_6   -- art. 27.º n.º 6
  | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 262/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Whether the notification is one of the emergency exceptions. -/
def NotificationKind.isEmergency : NotificationKind → Bool
  | .ordinary => false
  | _ => true

/-- Source: DL 262/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Period after any extension granted by the regulator
(for complexity or at the operator's request); `extension = 0` when none was granted. -/
def extendedPeriod (base extension : Nat) : Nat := base + extension

/-- Source: DL 262/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Deadline in working days from the event: 0 (immediate,
by the most expeditious means) for emergencies, otherwise 10 plus any n.º 3 extension. -/
def notificationDeadline (k : NotificationKind) (extension : Nat) : Nat :=
  if k.isEmergency then 0 else extendedPeriod notificationWorkingDays extension

/-- Source: DL 262/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Compliance of a notification made `elapsed` working days
after the event; `written` says whether it was in writing, `confirmedInWriting` whether an emergency notification was
later confirmed in writing. -/
def notificationCompliant (k : NotificationKind) (extension elapsed : Nat)
    (written confirmedInWriting : Bool) : Bool :=
  decide (elapsed ≤ notificationDeadline k extension) &&
    (if k.isEmergency then confirmedInWriting else written)

/-- Source: DL 262/2012 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Compliance with a regulator request for information or
documents answered `elapsed` working days after it: immediately in an emergency, else within 10 (+ n.º 3 extension). -/
def requestReplyCompliant (emergency : Bool) (extension elapsed : Nat) : Bool :=
  if emergency then elapsed == 0
  else decide (elapsed ≤ extendedPeriod requestReplyWorkingDays extension)

/-- Source: DL 262/2012 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The approval decision is timely if issued within 30 working days. -/
def approvalDecisionTimely (elapsed : Nat) : Bool := decide (elapsed ≤ approvalDecisionWorkingDays)

/-- Without an extension, an ordinary notification later than 10 working days is late, whatever its form. -/
theorem ordinary_late_after_10 (elapsed : Nat) (w c : Bool) (h : 10 < elapsed) :
    notificationCompliant .ordinary 0 elapsed w c = false := by
  simp [notificationCompliant, notificationDeadline, NotificationKind.isEmergency, extendedPeriod,
    notificationWorkingDays]
  omega

/-- An emergency notification is compliant only if immediate and later confirmed in writing; a later extension under
n.º 3 does not help, because the emergency deadline is 0 regardless of extension. -/
theorem emergency_needs_immediacy_and_confirmation (k : NotificationKind) (hk : k.isEmergency = true)
    (ext elapsed : Nat) (w c : Bool) :
    notificationCompliant k ext elapsed w c = true ↔ elapsed = 0 ∧ c = true := by
  simp [notificationCompliant, notificationDeadline, hk]

/-! ### Finding: art. 8.º n.º 5 refers to a certification in art. 38.º n.º 1 -/

/-- Source: DL 262/2012 [corpo] art. 38 (vigor 1900-01-01). Art. 38.º ("Regime subsidiário") only declares the RGCO
subsidiarily applicable; it has no n.º 1 and provides for no certification decision. -/
def art38ProvidesCertification : Bool := false

/-- Source: DL 262/2012 [corpo] art. 40 n.º 1 (vigor 2017-10-21). Art. 40.º n.º 1 is where a certification decision is provided for. -/
def art40ProvidesCertification : Bool := true

/-- Source: DL 262/2012 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Deadline, in months, for a certification decision
provided for in the article cited: six months if the cited provision really provides for one. -/
def certificationDeadlineVia (citedProvides : Bool) : Option Nat :=
  if citedProvides then some certificationDecisionMonths else none

/-- Finding: the reference of art. 8 n.º 5 to art. 38 n.º 1 is wrong. The theorem proves that the
printed reference gives no certification deadline; it is not claimed that the regulator has none. -/
theorem certification_deadline_literal_none :
    certificationDeadlineVia art38ProvidesCertification = none := rfl

/-- Why the wrong reference matters: only with art. 40 n.º 1 in the place of art. 38 does the
certification have the six-month deadline. -/
theorem certification_deadline_readings_differ :
    certificationDeadlineVia art38ProvidesCertification ≠
      certificationDeadlineVia art40ProvidesCertification := by decide

/-! ## Art. 15.º — safety policy -/

/-- Source: DL 262/2012 [corpo] art. 15 n.º 2 (vigor 2017-10-21). A change to the safety policy is properly submitted
if it is submitted for approval within the art. 8.º n.º 1 period (10 working days + n.º 3 extension). -/
def policyChangeSubmissionTimely (extension elapsed : Nat) : Bool :=
  decide (elapsed ≤ extendedPeriod notificationWorkingDays extension)

/-- Source: DL 262/2012 [corpo] art. 15 n.º 6 (vigor 2017-10-21). Maximum interval between systematic reviews of the safety policy: 10 years. -/
def policyReviewMaxYears : Nat := 10

/-- Source: DL 262/2012 [corpo] art. 15 n.º 6 (vigor 2017-10-21). A review is due when 10 years have passed since the
last one, or when justified, or when the regulator so indicates. -/
def policyReviewDue (yearsSinceLast : Nat) (justified regulatorIndication : Bool) : Bool :=
  decide (policyReviewMaxYears ≤ yearsSinceLast) || justified || regulatorIndication

/-! ## Art. 24.º — training -/

/-- Source: DL 262/2012 [corpo] art. 24 n.º 2 (vigor 2017-10-21). Maximum interval, in years, between the tests proving
each operation / radiological protection team member's knowledge. -/
def teamTestMaxYears : Nat := 3

/-- Source: DL 262/2012 [corpo] art. 24 n.º 2 (vigor 2017-10-21). A team member's verification is current if the last
operator-organised test was at most 3 years ago (`monthsSince` in months). -/
def teamVerificationCurrent (monthsSince : Nat) : Bool := decide (monthsSince ≤ 12 * teamTestMaxYears)

/-! ## Art. 25.º — internal emergency plan -/

/-- Source: DL 262/2012 [corpo] art. 25 n.º 3 (vigor 2017-10-21). The power threshold set by the regulator is valid
only if strictly below the maximum operating power. -/
def thresholdValid (threshold maxPower : Nat) : Bool := decide (threshold < maxPower)

/-- Source: DL 262/2012 [corpo] art. 25 n.º 3 (vigor 2017-10-21). A new installation may operate at `power` only if
it stays at or below the threshold, or the plan has been prepared and tested. -/
def newInstallationMayOperate (power threshold : Nat) (planPrepared planTested : Bool) : Bool :=
  decide (power ≤ threshold) || (planPrepared && planTested)

/-- Source: DL 262/2012 [corpo] art. 25 n.º 5 (vigor 2017-10-21). The plan is tested at intervals not exceeding one year (months). -/
def planTestIntervalOk (monthsSinceLastTest : Nat) : Bool := decide (monthsSinceLastTest ≤ 12)

/-- Source: DL 262/2012 [corpo] art. 25 n.º 6 (vigor 2017-10-21). Every emergency must be notified to the regulator;
under n.º 7, civil protection and the external-plan entity are notified per the plan's emergency levels. -/
def emergencyNotificationsDone (toRegulator toCivilProtectionPerPlanLevel : Bool) : Bool :=
  toRegulator && toCivilProtectionPerPlanLevel

/-- With a valid threshold, a new installation at maximum power needs a prepared and tested plan. -/
theorem full_power_needs_tested_plan (thr maxP : Nat) (h : thresholdValid thr maxP = true) (p t : Bool) :
    newInstallationMayOperate maxP thr p t = true → p = true ∧ t = true := by
  simp only [thresholdValid, decide_eq_true_eq] at h
  have hn : ¬ maxP ≤ thr := by omega
  cases p <;> cases t <;> simp [newInstallationMayOperate, hn]

/-! ## Art. 31.º — annual report -/

/-- Source: DL 262/2012 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The annual report is timely if sent by 31 March of
the year, accompanied by the safety committee opinion for research installations. -/
def annualReportCompliant (year : Nat) (sent : Date) (research committeeOpinion : Bool) : Bool :=
  decide (sent ≤ (⟨year, 3, 31⟩ : Date)) && (!research || committeeOpinion)

/-! ## Art. 35.º — coimas -/

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO minimum coima: 3,74 € (cents). -/
def rgcoMin : Cents := 374

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO maximum for natural persons: 3 740,98 €. -/
def rgcoMaxNatural : Cents := 374098

/-- Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). RGCO maximum for legal persons: 44 891,81 €. -/
def rgcoMaxLegal : Cents := 4489181

/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). RGCO negligent maxima: 1 870,49 € and 22 445,91 €. -/
def rgcoMaxNegligent (legal : Bool) : Cents := if legal then 2244591 else 187049

/-- Source: DL 262/2012 [corpo] art. 35 n.º 1 (vigor 2017-10-21). Gravity classes of the offences. -/
inductive Gravity | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Source: DL 262/2012 [corpo] art. 35 n.º 1 (vigor 2017-10-21). Offences listed in n.ºs 1-3 (n.º 2 g) and h) revoked). -/
inductive Offence
  | n1a_noLicence | n1b_ignoresMeasure | n1c_beyondLimits | n1d_emergencyNotification
  | n1e_internalPlan | n1f_externalPlanInfo
  | n2a_noMeans | n2b_design | n2c_organisationTraining | n2d_noSafetyCommittee | n2e_policyManagement
  | n2f_noDecommissioningMeasures | n2i_maintenanceReviews | n2j_ssClassification | n2k_noDisclosure
  | n2l_obstruction | n2m_noOrFalseInformation
  | n3a_nonEmergencyNotification | n3b_records
  deriving DecidableEq, Repr

/-- Source: DL 262/2012 [corpo] art. 35 n.º 2 (vigor 2017-10-21). Classification of each offence (n.ºs 1, 2 and 3). -/
def Offence.gravity : Offence → Gravity
  | .n1a_noLicence | .n1b_ignoresMeasure | .n1c_beyondLimits | .n1d_emergencyNotification
  | .n1e_internalPlan | .n1f_externalPlanInfo => .muitoGrave
  | .n3a_nonEmergencyNotification | .n3b_records => .leve
  | _ => .grave

/-- Source: DL 262/2012 [corpo] art. 35 n.º 3 (vigor 2017-10-21). Frame `(lo, hi)` in 1/12 cent for intentional conduct:
muito grave [2/3·max, max], grave [1/2·max, 2/3·max], leve [min, 1/2·max]. -/
def frame12 (g : Gravity) (max min : Cents) : Int × Int :=
  match g with
  | .muitoGrave => (8 * max, 12 * max)
  | .grave => (6 * max, 8 * max)
  | .leve => (12 * min, 6 * max)

/-- Source: DL 262/2012 [corpo] art. 35 n.º 4 (vigor 2017-10-21). Negligence halves both limits (exact: every
coefficient of `frame12` is even). -/
def frame12Applicable (g : Gravity) (max min : Cents) (negligent : Bool) : Int × Int :=
  let f := frame12 g max min
  if negligent then (f.1 / 2, f.2 / 2) else f

/-- Source: DL 262/2012 [corpo] art. 35 n.º 1 (vigor 2017-10-21). Whether a coima of `x` cents is within the frame
(reading A: `max` = RGCO intentional maximum for the person type). -/
def coimaAdmissible (g : Gravity) (legal negligent : Bool) (x : Cents) : Bool :=
  let f := frame12Applicable g (if legal then rgcoMaxLegal else rgcoMaxNatural) rgcoMin negligent
  decide (f.1 ≤ 12 * x) && decide (12 * x ≤ f.2)

/-- Source: DL 262/2012 [corpo] art. 35 n.º 5 (vigor 2017-10-21). Attempt is punishable with the frame of the
consummated offence, especially attenuated (the attenuation itself follows the RGCO). -/
def attemptFrame12 (g : Gravity) (legal negligent : Bool) : Int × Int :=
  frame12Applicable g (if legal then rgcoMaxLegal else rgcoMaxNatural) rgcoMin negligent

/-- Source: DL 262/2012 [corpo] art. 35 n.º 6 (vigor 2017-10-21). For an omission, the duty survives the sanction:
it remains owed within the period set by the regulator, whether or not a coima was applied. -/
def dutyStillOwed (omission _sanctioned performed : Bool) : Bool := omission && !performed

/-- The frames are contiguous: each upper limit is the next lower limit. -/
theorem frames_contiguous (max min : Cents) :
    (frame12 .leve max min).2 = (frame12 .grave max min).1 ∧
    (frame12 .grave max min).2 = (frame12 .muitoGrave max min).1 := ⟨rfl, rfl⟩

/-- Exactly half of the natural-person maximum (1 870,49 €) is both a leve and a grave coima. -/
theorem leve_grave_share_endpoint :
    coimaAdmissible .leve false false 187049 = true ∧ coimaAdmissible .grave false false 187049 = true := by
  decide

/-- The leve frame is non-empty for both person types, intentional or negligent. -/
theorem leve_frame_nonempty (legal negligent : Bool) :
    coimaAdmissible .leve legal negligent 374 = true := by
  cases legal <;> cases negligent <;> decide

/-- A negligent muito grave offence has the same top (1/2·max) as an intentional leve one. -/
theorem negligent_muitoGrave_top_eq_leve_top (max min : Cents) :
    (frame12Applicable .muitoGrave max min true).2 = (frame12Applicable .leve max min false).2 := by
  simp [frame12Applicable, frame12]
  omega

/-- Reading B (base = RGCO negligent maximum, then halved by art. 35.º n.º 4) gives, for every gravity, an upper limit
half of reading A's: here for legal persons, where the negligent RGCO maximum is half the intentional one rounded down. -/
theorem negligence_readings_differ (g : Gravity) :
    (frame12Applicable g (rgcoMaxNegligent true) rgcoMin true).2 <
      (frame12Applicable g rgcoMaxLegal rgcoMin true).2 := by
  cases g <;> decide

/-! ## Art. 37.º — proceeds -/

/-- Source: DL 262/2012 [corpo] art. 37 (vigor 1900-01-01). Shares of the proceeds in milli-percent: 60 % State, 40 % regulator. -/
def stateShare : Rate := 60000
/-- Source: DL 262/2012 [corpo] art. 37 (vigor 1900-01-01). Regulator's share of the proceeds: 40 %. -/
def regulatorShare : Rate := 40000

/-- The two shares exhaust the proceeds. -/
theorem shares_sum_100 : stateShare + regulatorShare = 100000 := by decide

/-! ## Art. 40.º — transitional rule -/

/-- Source: DL 262/2012 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication
(DR n.º 243/2012 of 2012-12-17). -/
def entryIntoForce : Date := ⟨2012, 12, 18⟩

/-- Source: DL 262/2012 [corpo] art. 40 n.º 1 (vigor 2017-10-21). End of the one-year window for holders of pre-existing
licences to demonstrate compliance (corresponding day one year after entry into force). -/
def transitionEnd : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DL 262/2012 [corpo] art. 40 n.º 1 (vigor 2017-10-21). A pre-existing holder demonstrating compliance on
`d` is within the transitional window. -/
def demonstrationTimely (d : Date) : Bool := decide (d ≤ transitionEnd)

/-- Source: DL 262/2012 [corpo] art. 40 n.º 2 (vigor 2017-10-21). Pre-existing holders are bound by the notification and
cooperation duties from entry into force, without waiting for the one-year window. -/
def preexistingBoundByNotificationDuties (d : Date) : Bool := decide (entryIntoForce ≤ d)

/-- Source: DL 262/2012 [corpo] art. 40 n.º 3 (vigor 2017-10-21). Cut-off date for art. 4.º n.º 4. -/
def art4n4Cutoff : Date := ⟨2014, 8, 14⟩

/-- Source: DL 262/2012 [corpo] art. 40 n.º 3 (vigor 2017-10-21). Art. 4.º n.º 4 applies (other than to decommissioning)
only to installations whose construction licence is first granted after 14 August 2014; others use it as reference. -/
def art4n4Applies (firstConstructionLicence : Date) (decommissioning : Bool) : Bool :=
  !decommissioning && decide (art4n4Cutoff < firstConstructionLicence)

/-- During the transitional year notification duties already bind pre-existing holders. -/
theorem duties_bind_during_transition (d : Date) (h1 : entryIntoForce ≤ d) (h2 : d ≤ transitionEnd) :
    preexistingBoundByNotificationDuties d = true ∧ demonstrationTimely d = true := by
  simp [preexistingBoundByNotificationDuties, demonstrationTimely, h1, h2]

/-- A licence granted on the cut-off day itself is not covered ("após" is strict). -/
theorem cutoff_day_excluded : art4n4Applies art4n4Cutoff false = false := by decide

end Law.Acts.DL_262_2012.P007
