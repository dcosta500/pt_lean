import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 816/1997 — anti-doping control procedures, batch 007

## Articles formalized (all, [decreto])
6 (extraordinary controls: request ≥ 4 working days before the event, analysis fee attached, facilities pledge),
8 (controls in health establishments: conditions, ≥ 3 working days' notice, who bears costs; mobile units),
10 (in-competition notification: oral notice needs written confirmation, athletes may not leave without the
brigade doctor's authorisation, selected athletes report immediately, no-show and contact efforts within one hour
are recorded), 12 (out-of-competition: duty to submit when notified by doctor / federation / CNAD, ≤ 24 h between
notification and collection), 16 (≥ 75 cm³ of urine, supervision until enough, refusal of abnormal samples:
pH > 7 and/or specific density < 1,010), 22 (second analysis set by the 10.º working day after knowledge of the
first result), 24 (immediate notice to an unrepresented federation; preventive suspension by the 3.º day after
the positive second analysis), 26 (federations inform the CNAD within 48 hours).

## Modelling choices and readings
* Dates are day numbers (`Law.Date.toDays`); working day = Monday–Friday and not a holiday (holiday predicate is
  an input). Times are hours or minutes on a common clock (inputs).
* Art. 6 n.º 1 "antecedência mínima de quatro dias úteis em relação ao evento": read as at least 4 working days
  strictly between the request day and the event day (neither counted). Hence an admissible request is at least
  5 calendar days before the event (`extraordinary_request_min_gap`). Same counting for art. 8 n.º 2 (3 days).
* Art. 22 n.º 2 "marcada ... até ao 10.º dia útil posterior ao conhecimento": read as the second analysis being
  set for a day that is at most the 10th working day after the day of knowledge (the knowledge day not counted).
* Art. 24 n.º 2 "até ao 3.º dia posterior": calendar days (the text does not say "úteis"), day of the second
  analysis not counted.
* Art. 16 n.º 3 "designadamente": the pH and density markers are examples of an abnormal sample, so the doctor's
  power to refuse = (judged abnormal) ∨ pH > 7 ∨ density < 1,010. pH in hundredths, density in thousandths.
  "e ou" read as inclusive or. Exactly pH 7,00 or density 1,010 is not a listed marker (`ph7_density1010_not_marker`).
* Judgement facts ("instalações adequadas", "médico nisso concordar", "não se afigure normal") are Bool inputs.

## Notes (not findings)
* Art. 6 n.º 1 (4 working days, request to the event) and art. 8 n.º 2 (3 working days, notice to the health
  establishment) are different addressees; no conflict.
* Art. 10 n.º 5 speaks of a "prazo determinado" that the article does not fix; it is an input here.

## Findings
None.

## Left out
Art. 10 n.º 1 (notification according to international-federation norms), art. 12 n.º 3 (controls abroad via the
foreign federation), art. 22 n.º 1 / n.º 3 and art. 26 n.º 2 (confidential communications, CNAD powers):
organisational, no decidable condition beyond what is encoded.
-/

namespace Law.Acts.Portaria_816_1997.P007

open Law.Prazos (dentroDeUteis)

/-! ## Working days -/

/-- A day number is a working day: Monday–Friday (`Law.Date.weekday` convention) and not a holiday. -/
def isWorking (hol : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !hol n

/-- Number of working days strictly between day numbers `a` and `b`. -/
def workingBetween (hol : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a - 1)).filter (fun i => isWorking hol (a + 1 + i))).length

theorem workingBetween_le (hol : Nat → Bool) (a b : Nat) :
    workingBetween hol a b ≤ b - a - 1 := by
  unfold workingBetween
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-! ## Art. 6 — extraordinary controls -/

/-- A request for an extraordinary control. -/
structure ExtraordinaryRequest where
  requestDay : Nat
  eventDay : Nat
  indicatesDayHourPlace : Bool
  feeAttached : Bool
  facilitiesPledged : Bool

/-- Source: Portaria 816/1997 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Day, hour and place indicated at least
four working days before the event, with the value of the analyses attached. -/
def art6_n1_ok (hol : Nat → Bool) (r : ExtraordinaryRequest) : Bool :=
  r.indicatesDayHourPlace && r.feeAttached && decide (4 ≤ workingBetween hol r.requestDay r.eventDay)

/-- Source: Portaria 816/1997 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The request must also carry the
commitment to provide adequate facilities; admissibility = n.º 1 ∧ n.º 2. -/
def art6_admissible (hol : Nat → Bool) (r : ExtraordinaryRequest) : Bool :=
  art6_n1_ok hol r && r.facilitiesPledged

/-- An admissible request is made at least 5 calendar days before the event, whatever the holidays. -/
theorem extraordinary_request_min_gap (hol : Nat → Bool) (r : ExtraordinaryRequest)
    (h : art6_admissible hol r = true) : r.requestDay + 5 ≤ r.eventDay := by
  simp only [art6_admissible, art6_n1_ok, Bool.and_eq_true, decide_eq_true_eq] at h
  have := workingBetween_le hol r.requestDay r.eventDay
  omega

/-! ## Art. 8 — controls in health establishments and mobile units -/

/-- Where the control takes place. -/
inductive Venue | ownFacilities | healthEstablishment | mobileUnit
  deriving DecidableEq, Repr

/-- Source: Portaria 816/1997 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A health establishment may be used only
when the federation / club / organiser could not obtain adequate facilities and the brigade doctor agrees;
n.º 3: specially dispatched mobile units are always an option. -/
def art8_venueAllowed (couldNotObtainFacilities doctorAgrees : Bool) : Venue → Bool
  | .ownFacilities => true
  | .healthEstablishment => couldNotObtainFacilities && doctorAgrees
  | .mobileUnit => true

/-- Source: Portaria 816/1997 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The health establishment must be warned
at least three working days ahead (strictly between warning and control). -/
def art8_noticeOk (hol : Nat → Bool) (warningDay controlDay : Nat) : Bool :=
  decide (3 ≤ workingBetween hol warningDay controlDay)

/-- Who bears the costs of a control in a health establishment. -/
inductive CostBearer | entityObligedToProvideFacilities | notRegulated
  deriving DecidableEq, Repr

/-- Source: Portaria 816/1997 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Costs of a control held in a health
establishment are borne by the entity obliged to provide the facilities. -/
def art8_costBearer : Venue → CostBearer
  | .healthEstablishment => .entityObligedToProvideFacilities
  | _ => .notRegulated

/-! ## Art. 10 — in-competition notification -/

/-- How the doctor notified the athlete. -/
inductive NoticeForm | written | oral
  deriving DecidableEq, Repr

/-- Source: Portaria 816/1997 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Written or oral notice; oral notice must
be confirmed in writing. -/
def art10_noticeComplete (f : NoticeForm) (confirmedInWriting : Bool) : Bool :=
  match f with
  | .written => true
  | .oral => confirmedInWriting

/-- Source: Portaria 816/1997 [decreto] art. 10 n.º 3 (vigor 1900-01-01). After notification every participating
athlete stays at the brigade doctor's disposal and may leave only with his authorisation. -/
def art10_mayLeave (notified authorised : Bool) : Bool := !notified || authorised

/-- Source: Portaria 816/1997 [decreto] art. 10 n.º 4 (vigor 1900-01-01). At the end of the event every athlete
must ask whether selected; a selected athlete must report immediately. -/
def art10_mustReport (eventEnded selected : Bool) : Bool := eventEnded && selected

/-- Source: Portaria 816/1997 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Failure to report within the set
period (minutes; the period itself is an input) is recorded on the control form. -/
def art10_recordNoShow (deadline : Nat) (reportedAt : Option Nat) : Bool :=
  match reportedAt with
  | none => true
  | some t => decide (deadline < t)

/-- Source: Portaria 816/1997 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Efforts to contact the athlete made
within one hour (60 min) after the end of the n.º 5 period are recorded. -/
def art10_effortInWindow (deadline effortAt : Nat) : Bool :=
  decide (deadline ≤ effortAt ∧ effortAt ≤ deadline + 60)

theorem oral_without_writing_incomplete :
    art10_noticeComplete .oral false = false := rfl

/-! ## Art. 12 — out-of-competition controls -/

/-- Who notified an out-of-competition selection. -/
inductive Notifier | brigadeDoctor | federationOfAffiliation | cnad | other
  deriving DecidableEq, Repr

/-- Source: Portaria 816/1997 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A selected athlete must submit to
control once notified by the brigade doctor, his federation or the CNAD. -/
def art12_mustSubmit (selected : Bool) : Notifier → Bool
  | .other => false
  | _ => selected

/-- Source: Portaria 816/1997 [decreto] art. 12 n.º 2 (vigor 1900-01-01). At most 24 hours between notification
and collection (hours on a common clock). -/
def art12_collectionInTime (notifiedAt collectedAt : Nat) : Bool :=
  decide (notifiedAt ≤ collectedAt ∧ collectedAt - notifiedAt ≤ 24)

/-! ## Art. 16 — urine collection -/

/-- Source: Portaria 816/1997 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Collection is complete only with at
least 75 cm³ of urine. -/
def art16_collected (volumeCm3 : Nat) : Bool := decide (75 ≤ volumeCm3)

/-- Source: Portaria 816/1997 [decreto] art. 16 n.º 2 (vigor 1900-01-01). An athlete who cannot yet provide the
volume stays under the brigade doctor's supervision. -/
def art16_underSupervision (volumeCm3 : Nat) : Bool := !art16_collected volumeCm3

/-- Source: Portaria 816/1997 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The doctor may refuse a sample that does
not look normal, in particular pH > 7 and/or specific density < 1,010 (pH ×100, density ×1000). -/
def art16_mayRefuse (judgedAbnormal : Bool) (pH100 density1000 : Nat) : Bool :=
  judgedAbnormal || decide (700 < pH100) || decide (density1000 < 1010)

/-- The listed markers are strict: pH 7,00 with density 1,010 is not by itself a ground of refusal. -/
theorem ph7_density1010_not_marker : art16_mayRefuse false 700 1010 = false := by decide

/-- Either marker alone suffices ("e ou"). -/
theorem one_marker_suffices (a : Bool) (p d : Nat) (h : 700 < p ∨ d < 1010) :
    art16_mayRefuse a p d = true := by
  unfold art16_mayRefuse
  rcases h with h | h <;> simp [h]

/-! ## Art. 22 / 24 / 26 — second analysis, suspension, information -/

/-- Source: Portaria 816/1997 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The second analysis is set for a day no
later than the 10th working day after knowledge of the first result. -/
def secondAnalysisInTime22 (hol : Nat → Bool) (knowledgeDay analysisDay : Nat) : Bool :=
  decide (knowledgeDay < analysisDay) &&
    dentroDeUteis (isWorking hol) knowledgeDay 10 analysisDay

/-- First result known on Friday, 9 January 2026: the last day is Friday the 23rd. -/
example : [23, 24].map (fun d => secondAnalysisInTime22 (fun _ => false)
    (Date.toDays ⟨2026, 1, 9⟩) (Date.toDays ⟨2026, 1, d⟩)) = [true, false] := by decide +kernel

/-- With no holidays, knowledge on Monday 1997-09-08: Monday 1997-09-22 (10th working day) is in time,
Tuesday 1997-09-23 is not. -/
theorem art22_example :
    secondAnalysisInTime22 (fun _ => false) (Date.toDays ⟨1997, 9, 8⟩)
      (Date.toDays ⟨1997, 9, 22⟩) = true ∧
    secondAnalysisInTime22 (fun _ => false) (Date.toDays ⟨1997, 9, 8⟩)
      (Date.toDays ⟨1997, 9, 23⟩) = false := by
  decide

/-- Source: Portaria 816/1997 [decreto] art. 24 n.º 1 (vigor 1900-01-01). A federation not represented at the
second analysis must be notified of its result immediately. -/
def art24_mustNotifyFederation (represented : Bool) : Bool := !represented

/-- Source: Portaria 816/1997 [decreto] art. 24 n.º 2 (vigor 1900-01-01). The federation must order the preventive
suspension by the 3rd (calendar) day after a positive second analysis. -/
def art24_suspensionInTime (secondPositive : Bool) (analysisDay orderDay : Nat) : Bool :=
  !secondPositive || decide (orderDay ≤ analysisDay + 3)

/-- Source: Portaria 816/1997 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Federations inform the CNAD of every
doping decision within 48 hours. -/
def art26_informedInTime (decidedAt informedAt : Nat) : Bool :=
  decide (decidedAt ≤ informedAt ∧ informedAt - decidedAt ≤ 48)

end Law.Acts.Portaria_816_1997.P007
