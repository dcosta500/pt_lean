import Law.Common

/-!
# DL 129/2017 — Independent-living support programme (MAVI), batch 007

## Articles formalized ([corpo])
9 (support hours: 40 h/week cap, exceptional regime up to 24 h/day, ≤ 30 % of a CAVI's people),
10 (eligibility: ≥ 16 years, ≥ 60 % incapacity or listed conditions, school-age restriction),
14 (assistant candidates: ≥ 18 and compulsory schooling; criteria c)-g) only when needed),
18 (initial training 50 h; additional training 25 h/year),
22 n.º 2 (beneficiary obligations; document retention 3 years from closure),
31 (CAVI recognition: 10–50 people, > 50 only with INR authorisation, 15-day decision period),
38 (non-cumulation with benefits and social responses; 6-month residential transition),
43 (60 days after publication to request recognition, renewable by an equal period).

## Modelling choices and readings
* Hours are whole hours. The art. 9 n.º 3 ceiling "até às 24 horas diárias" is read as 24 × 7 = 168 h/week.
* Art. 9 n.º 3 "desde que cada CAVI não tenha mais de 30 % de pessoas apoiadas nestas circunstâncias": the share is
  counted including the person being admitted, compared exactly (`10 * exceptional ≤ 3 * total`, no rounding).
  "situações excecionais e devidamente fundamentadas" is a Bool input.
* Art. 10: n.º 2 conditions (intellectual disability, mental illness, ASD) replace the 60 % threshold but not the age
  floor; certification by AMIM / Cartão de Deficiente das Forças Armadas is read as required only under n.º 1.
  n.º 3 is a restriction on *when* support is given (outside school activities), modelled as a flag.
  n.º 4 (interdicted adults may benefit) adds no condition: interdiction does not exclude.
* Art. 14 n.º 3-4: criteria a)-b) always apply; c)-g) only "quando necessário" (Bool input per criterion);
  their satisfaction is a judgment input.
* Art. 22 n.º 2 c): retention runs 3 years from the closure date (or from the Commission's acceptance of the closure
  declaration — the start date is an input). "ou pelo prazo fixado na legislação nacional aplicável" is read as an
  alternative period that applies when longer (main reading: the later end date). Years are calendar anniversaries
  (a 29 February start is not normalised).
* Art. 31 n.º 6: the 15 days are an input count of days elapsed since receipt; the counting rule (CPA) is not
  modelled. Exceeding the period has no consequence stated in the article.
* Art. 38 n.º 4: the 6-month transition is counted in whole months elapsed since the option (input).
* Art. 43: publication 2017-10-09 (DR n.º 194/2017); "60 dias seguidos" after publication gives 2017-12-08 as last day
  (publication day excluded). n.º 4 "renovado, por igual período" read as one renewal (the text does not say how many).

## Notes (not findings)
* Art. 9 n.º 3 and art. 31 n.º 4: a CAVI at the 10-person minimum can have at most 3 people under the exceptional
  regime (`min_cavi_max_exceptional`); at the 50-person maximum, 15.
* Art. 38 n.º 4 "Sem prejuízo do disposto na alínea b) do n.º 2" is an exception to n.º 2 b) for the transition
  period (`residential_transition_overrides`), as the text intends.
* Art. 44 (review after three years) is organisational and triaged.

## Findings
None.

## Left out
Art. 9 n.º 4-5 (organisation and change of hours: procedure), art. 14 n.º 1, 5, 6; art. 18 n.º 2-3, 5
(content defined by INR deliberation / portaria); art. 22 n.º 1; art. 31 n.º 1-3, 7-9; art. 43 n.º 2-3 (IPSS proof).
The content of art. 6 tasks is not read; tasks are inputs.
-/

namespace Law.Acts.DL_129_2017.P007

open Law

/-! ## Art. 9 — support hours -/

/-- Source: DL 129/2017 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Ordinary maximum of weekly support hours per person. -/
def maxWeeklyHours : Nat := 40

/-- Source: DL 129/2017 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Absolute ceiling of the exceptional regime: 24 hours a day, i.e. 168 per week. -/
def maxWeeklyHoursExceptional : Nat := 24 * 7

/-- Source: DL 129/2017 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The CAVI share condition: people under the exceptional regime ≤ 30 % of the people supported. -/
def exceptionalShareOk (exceptional total : Nat) : Bool :=
  10 * exceptional ≤ 3 * total

/-- Inputs for a request of weekly support hours. -/
structure HoursRequest where
  weeklyHours : Nat
  /-- "situações excecionais e devidamente fundamentadas", with the life project requiring more than 40 h -/
  exceptionalJustified : Bool
  /-- people at the CAVI under the exceptional regime, including this one if admitted -/
  caviExceptional : Nat
  /-- people supported by the CAVI -/
  caviTotal : Nat

/-- Source: DL 129/2017 [corpo] art. 9 n.º 2-3 (vigor 1900-01-01). Whether the weekly hours requested are allowed. -/
def hoursAllowed (r : HoursRequest) : Bool :=
  r.weeklyHours ≤ maxWeeklyHours ||
  (r.exceptionalJustified && r.weeklyHours ≤ maxWeeklyHoursExceptional &&
    exceptionalShareOk r.caviExceptional r.caviTotal)

/-- Up to 40 hours a week is always allowed, whatever the CAVI's situation. -/
theorem hours_le_40_allowed (r : HoursRequest) (h : r.weeklyHours ≤ 40) : hoursAllowed r = true := by
  simp [hoursAllowed, maxWeeklyHours, h]

/-- Above 40 hours requires the justification and the CAVI share condition, and never exceeds 168. -/
theorem hours_above_40 (r : HoursRequest) (h : 40 < r.weeklyHours) (ok : hoursAllowed r = true) :
    r.exceptionalJustified = true ∧ r.weeklyHours ≤ 168 ∧
    exceptionalShareOk r.caviExceptional r.caviTotal = true := by
  simp [hoursAllowed, maxWeeklyHours, maxWeeklyHoursExceptional] at ok
  rcases ok with h1 | ⟨⟨a, b⟩, c⟩
  · omega
  · exact ⟨a, b, by simpa [exceptionalShareOk] using c⟩

/-- With the CAVI at the art. 31 minimum of 10 people, at most 3 can be under the exceptional regime. -/
theorem min_cavi_max_exceptional :
    exceptionalShareOk 3 10 = true ∧ exceptionalShareOk 4 10 = false := by decide

/-- At the ordinary maximum of 50 people, at most 15 under the exceptional regime. -/
theorem max_cavi_max_exceptional :
    exceptionalShareOk 15 50 = true ∧ exceptionalShareOk 16 50 = false := by decide

/-! ## Art. 10 — eligibility -/

/-- Inputs about a prospective recipient. -/
structure Recipient where
  age : Nat
  /-- certified by Atestado Médico de Incapacidade Multiúso or Cartão de Deficiente das Forças Armadas -/
  certified : Bool
  /-- degree of incapacity, in whole percent -/
  incapacityPct : Nat
  /-- intellectual disability, mental illness or Autism Spectrum Disorder (n.º 2) -/
  listedCondition : Bool
  /-- covered by compulsory schooling (n.º 3) -/
  inCompulsorySchooling : Bool

/-- Source: DL 129/2017 [corpo] art. 10 n.º 1-2 (vigor 1900-01-01). Eligibility: ≥ 16 and either certified ≥ 60 % incapacity or a listed condition. -/
def eligible (p : Recipient) : Bool :=
  16 ≤ p.age && ((p.certified && 60 ≤ p.incapacityPct) || p.listedCondition)

/-- Source: DL 129/2017 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Whether support may be given during a given activity: for people in compulsory schooling, only outside school activities. -/
def supportAllowedDuring (p : Recipient) (duringSchoolActivity : Bool) : Bool :=
  eligible p && !(p.inCompulsorySchooling && duringSchoolActivity)

/-- No one under 16 is eligible, whatever the condition. -/
theorem under16_ineligible (p : Recipient) (h : p.age < 16) : eligible p = false := by
  simp [eligible]; omega

/-! ## Art. 14 — assistant candidates -/

/-- Source: DL 129/2017 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Admission to candidacy: age ≥ 18 and compulsory schooling, cumulatively. -/
def canApply (age : Nat) (compulsorySchooling : Bool) : Bool :=
  18 ≤ age && compulsorySchooling

/-- Selection criteria: each entry gives (needed in the concrete case, satisfied). -/
structure SelectionAssessment where
  idoneidade : Bool
  emotionalBalance : Bool
  /-- criteria c)-g): (needed, satisfied) -/
  drivingLicence : Bool × Bool
  physicalRobustness : Bool × Bool
  ictSkills : Bool × Bool
  signLanguage : Bool × Bool
  orientationMobility : Bool × Bool

/-- Source: DL 129/2017 [corpo] art. 14 n.º 3-4 (vigor 1900-01-01). Criteria a)-b) always apply; c)-g) only when needed for the CAVI's recipients. -/
def meetsSelection (s : SelectionAssessment) : Bool :=
  let cond (c : Bool × Bool) := !c.1 || c.2
  s.idoneidade && s.emotionalBalance && cond s.drivingLicence && cond s.physicalRobustness &&
    cond s.ictSkills && cond s.signLanguage && cond s.orientationMobility

/-! ## Art. 18 — training -/

/-- Source: DL 129/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Total duration of the initial training, in hours. -/
def initialTrainingHours : Nat := 50

/-- Source: DL 129/2017 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Additional training per year of service, in hours. -/
def annualTrainingHours : Nat := 25

/-- Source: DL 129/2017 [corpo] art. 14 n.º 6 + art. 18 n.º 1, 4 (vigor 1900-01-01). Training compliance: 50 h initial and 25 h in each completed year of service. -/
def trainingCompliant (initialDone : Nat) (annualDone : List Nat) : Bool :=
  initialTrainingHours ≤ initialDone && annualDone.all (annualTrainingHours ≤ ·)

/-! ## Art. 22 — beneficiary obligations -/

/-- Same day and month, `k` years later (calendar anniversary). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 129/2017 [corpo] art. 22 n.º 2 c) (vigor 1900-01-01). Last day documents must be kept: 3 years from closure, or the national-law period if later. -/
def retentionEnd (closure : Date) (nationalEnd : Option Date) : Date :=
  let base := addYears closure 3
  match nationalEnd with
  | some e => if base < e then e else base
  | none => base

/-- Source: DL 129/2017 [corpo] art. 22 n.º 2 a)-k) (vigor 1900-01-01). Compliance of a CAVI as beneficiary: all eleven obligations, with c) checked against the retention end. -/
def beneficiaryCompliant (executes access publicity legalConditions repays taxSocialOk accounting
    operationFile monitoring transparency : Bool) (keptUntil closure : Date) (nationalEnd : Option Date) : Bool :=
  executes && access && decide (retentionEnd closure nationalEnd ≤ keptUntil) && publicity &&
    legalConditions && repays && taxSocialOk && accounting && operationFile && monitoring && transparency

/-- The retention end is never earlier than three years after closure. -/
theorem retention_at_least_3y (c : Date) (n : Option Date) : addYears c 3 ≤ retentionEnd c n := by
  unfold retentionEnd
  cases n with
  | none => exact Nat.le_refl _
  | some e =>
    simp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Art. 31 — CAVI recognition -/

/-- Source: DL 129/2017 [corpo] art. 31 n.º 4 (vigor 1900-01-01). Minimum number of recipients for a CAVI to operate. -/
def caviMin : Nat := 10

/-- Source: DL 129/2017 [corpo] art. 31 n.º 4 (vigor 1900-01-01). Ordinary maximum number of recipients. -/
def caviMax : Nat := 50

/-- Source: DL 129/2017 [corpo] art. 31 n.º 4-5 (vigor 1900-01-01). Whether a CAVI may operate with `n` recipients: 10–50, or above 50 with INR authorisation in a justified case. -/
def caviMayOperate (n : Nat) (inrAuthorised : Bool) : Bool :=
  caviMin ≤ n && (n ≤ caviMax || inrAuthorised)

/-- Source: DL 129/2017 [corpo] art. 31 n.º 6 (vigor 1900-01-01). INR must communicate the recognition decision within 15 days of receipt. -/
def decisionDeadlineDays : Nat := 15

/-- Source: DL 129/2017 [corpo] art. 31 n.º 6 (vigor 1900-01-01). Whether INR is late, given days elapsed since receipt and whether the decision was communicated. -/
def inrLate (daysSinceReceipt : Nat) (communicated : Bool) : Bool :=
  !communicated && decisionDeadlineDays < daysSinceReceipt

/-- No authorisation can cure a CAVI below 10 recipients. -/
theorem below_min_never (n : Nat) (a : Bool) (h : n < 10) : caviMayOperate n a = false := by
  simp [caviMayOperate, caviMin]; omega

/-! ## Art. 38 — non-cumulation -/

/-- Other supports a recipient may have. -/
structure OtherSupports where
  /-- personal assistance covers art. 6 n.º 1 a) tasks -/
  coversArt6_1a : Bool
  thirdPersonAllowance : Bool
  dependencyComplement : Bool
  occupationalCentre : Bool
  residential : Bool
  familyFoster : Bool
  /-- home-support service providing art. 6 tasks that personal assistance also covers -/
  homeSupportSameTasks : Bool
  /-- other State financial supports / social-action subsidies for art. 6 activities -/
  otherStateSupportSameActivities : Bool
  /-- whole months since opting for personal assistance while in a residential response (n.º 4), if any -/
  residentialOptionMonths : Option Nat

/-- Source: DL 129/2017 [corpo] art. 38 n.º 4 (vigor 2019-02-15). Transition period in months during which residential response and personal assistance coexist. -/
def residentialTransitionMonths : Nat := 6

/-- Source: DL 129/2017 [corpo] art. 38 n.º 1-4 (vigor 2019-02-15). Whether personal assistance can be cumulated with the other supports. -/
def cumulationAllowed (s : OtherSupports) : Bool :=
  let residentialOk :=
    !s.residential ||
      (match s.residentialOptionMonths with
       | some m => decide (m < residentialTransitionMonths)
       | none => false)
  !(s.coversArt6_1a && (s.thirdPersonAllowance || s.dependencyComplement)) &&
    !s.occupationalCentre && residentialOk && !s.familyFoster && !s.homeSupportSameTasks &&
    !s.otherStateSupportSameActivities

/-- The n.º 4 option lets a residential-response user keep both during the first 6 months, and not after. -/
theorem residential_transition_overrides (s : OtherSupports) (hr : s.residential = true)
    (hothers : s.coversArt6_1a = false ∧ s.occupationalCentre = false ∧ s.familyFoster = false ∧
      s.homeSupportSameTasks = false ∧ s.otherStateSupportSameActivities = false) (m : Nat) :
    cumulationAllowed { s with residentialOptionMonths := some m } = decide (m < 6) := by
  obtain ⟨a, b, c, d, e⟩ := hothers
  simp [cumulationAllowed, hr, a, b, c, d, e, residentialTransitionMonths]

/-! ## Art. 43 — deadline to request recognition -/

/-- Source: DL 129/2017 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 194/2017, 2017-10-09). -/
def publication : Date := ⟨2017, 10, 9⟩

/-- Source: DL 129/2017 [corpo] art. 43 n.º 1, 4 (vigor 1900-01-01). Last day to request recognition: 60 consecutive days after publication, plus another 60 if INR renewed the period. -/
def recognitionDeadline (renewed : Bool) : Date :=
  publication.addDays (if renewed then 120 else 60)

/-- Source: DL 129/2017 [corpo] art. 43 n.º 1, 4 (vigor 1900-01-01). Whether a request filed on `d` is on time. -/
def requestOnTime (d : Date) (renewed : Bool) : Bool :=
  decide (d ≤ recognitionDeadline renewed)

/-- The deadlines fall on 2017-12-08, or 2018-02-06 with renewal. -/
theorem deadlines :
    recognitionDeadline false = ⟨2017, 12, 8⟩ ∧ recognitionDeadline true = ⟨2018, 2, 6⟩ := by
  decide +kernel

end Law.Acts.DL_129_2017.P007
