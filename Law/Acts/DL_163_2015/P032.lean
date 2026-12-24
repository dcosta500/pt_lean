import Law.Common
import Law.Prazos.Counting

/-!
# DL 163/2015 (air traffic controllers / ATM-ANS), articles 16 and 18 — contra-ordenações aeronáuticas civis

## Articles formalized
* 16 (Reg. (UE) 2015/340 and section VI of Reg. (UE) 2018/1139): the three lists of offences, n.º 1 muito grave
  (alíneas a)–mm), 39), n.º 2 grave (a)–ee), 31), n.º 3 leve (a)–g), 7); classification of every alínea.
  Fact-driven classifiers for the clusters where several alíneas compete:
  - providing ATC services with a defective title (1 a), 1 c), 1 e), 1 f), 1 h), 1 o), 2 b));
  - instructor / assessor functions with no endorsement vs an expired one (1 s) / 2 h), 1 t) / 2 l));
  - 1 j): the one-year non-exercise of a rating and the duty to comply before unit training;
  - deadlines and retention periods: 2 q) (24 hours), 3 e) (10 business days), 1 ee) (10 years),
    2 t)–u) (5 years);
  - 2 k): assessor acting where objectivity may be affected (judgment input).
* 18 (Reg. de Execução (UE) 2017/373): the three lists (6 / 10 / 5 alíneas) and classification; occurrence
  reporting (2 f) never reported vs 3 b) reported late), MET data retention (2 j) 30 days; 1 f) until the inquiry
  ends), FIS start before ANAC acknowledgment (1 b)), annual report missing (2 h)) vs nonconforming content
  left uncorrected after notice (3 c)).

## Modelling choices and readings
* An offence is a `Ref` (article, número, alínea index: 0 = a), 25 = z), 26 = aa), …). Gravity follows the número.
* Dates are day numbers (`Date.toDays`) or `Date`s; business days use `Cal.biz` of `Law.Prazos` for an arbitrary
  calendar. Year periods keep the day of the month (`addYears`).
* "não seja titular de um averbamento" (1 s), 1 t)) is read as never holding the endorsement; an expired
  endorsement falls under the specific grave alíneas 2 h) / 2 l) (specialty). Under the literal reading
  "titular = holder of a valid endorsement" both apply (`expired_endorsement_overlap`); noted, not a finding.
* 2 q) «notificação imediata … em prazo não superior a 24 horas» is read as: notification within 24 hours of
  introducing the change.
* 3 e) «imediatamente … em prazo não superior a 10 dias úteis» counts 10 business days from cessation.
* Deadlines fixed by ANAC or by the EU regulations (2 c), 2 r), 18 n.º 3 b)) are parameters.
* Facts left to judgment (objectivity "possa ser afetada", "diminuição da aptidão médica", approvals) are `Bool`
  inputs. The CPA articles cited by 2 k) were not read: their content is a `Bool` input.

## Theorems
* `medical_vs_rating_lapse`: a lapsed medical certificate (1 c)) is muito grave, a lapsed rating / endorsement
  (2 b)) only grave; a suspended / revoked one (1 o)) muito grave.
* `expired_endorsement_overlap`: see above; without an endorsement the offence is muito grave,
  with an expired one it is grave.
* `cessation_two_weeks_safe`: under any calendar, returning the certificate within 14 calendar days of a weekday
  cessation never breaches 3 e).
* `report_late_le_never`: reporting an occurrence late (3 b)) is never graver than not reporting (2 f)).
* `retention_ten_covers_five`.

## Findings
None.

## Notes
* Drafting slips with no effect: 16 n.º 2 ee) dates Reg. (UE) 2018/1139 «de 24 de julho de 2018» (elsewhere
  «de 4 de julho de 2018»); 18 n.º 1 b) writes «ATM.ANS.OR.A.015» and 18 n.º 2 g) «ATM/ATS.OR.A.070» for the
  ATM/ANS.OR norms; 16 n.º 2 z) omits the annex/part of ATCO.MED.A.025; 16 n.º 3 c) «ao anexo i».
* 16 n.º 1 b) / g) / i) (employer) duplicate 1 a) / f) / h) (controller) on the other side of the relation; both
  parties are liable, each under its own alínea.
* 16 n.º 2 r) (cancelled / revoked certificate, grave) and 3 e) (cessation of activity, leve) both cite
  ATCO.OR.B.020 b); they cover different triggers.
* Concurso of several alíneas and the coima amounts belong to DL 10/2004 (not read); `atcProvisionOffences`
  lists every alínea triggered and leaves the concurso open.

## Left out
The content of the EU norms cited (not in the DB); the coima frames of DL 10/2004.
-/

namespace Law.Acts.DL_163_2015.P032

open Law Law.Prazos

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

def Gravity.rank : Gravity → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- An offence: article, número and alínea index (0 = a), …, 25 = z), 26 = aa), …). -/
structure Ref where
  art : Nat
  num : Nat
  idx : Nat
  deriving DecidableEq, Repr

/-- Alínea index from its label: "a" ↦ 0, …, "z" ↦ 25, "aa" ↦ 26, …, "mm" ↦ 38. -/
def alIdx (s : String) : Nat :=
  match s.toList with
  | [c] => c.toNat - 'a'.toNat
  | [c, _] => 26 + c.toNat - 'a'.toNat
  | _ => 0

def r16 (n : Nat) (s : String) : Ref := ⟨16, n, alIdx s⟩
def r18 (n : Nat) (s : String) : Ref := ⟨18, n, alIdx s⟩

/-! ## Lists and classification -/

/-- Source: DL 163/2015 [corpo] art. 16 n.ºs 1-3 (vigor 2020-11-05). Number of alíneas per número: 39 muito graves (a–mm), 31 graves (a–ee), 7 leves (a–g). -/
def art16Count : Nat → Nat
  | 1 => 39 | 2 => 31 | 3 => 7 | _ => 0

/-- Source: DL 163/2015 [corpo] art. 18 n.ºs 1-3 (vigor 2020-11-05). Number of alíneas per número: 6 muito graves (a–f), 10 graves (a–j), 5 leves (a–e). -/
def art18Count : Nat → Nat
  | 1 => 6 | 2 => 10 | 3 => 5 | _ => 0

/-- Source: DL 163/2015 [corpo] art. 16 n.ºs 1-3 (vigor 2020-11-05). An offence reference exists in art. 16 or 18. -/
def Ref.valid (r : Ref) : Bool :=
  match r.art with
  | 16 => decide (r.idx < art16Count r.num)
  | 18 => decide (r.idx < art18Count r.num)
  | _ => false

/-- Source: DL 163/2015 [corpo] art. 16 n.ºs 1-3 (vigor 2020-11-05). Gravity: n.º 1 muito grave, n.º 2 grave, n.º 3 leve (same scheme in art. 18 n.ºs 1-3). -/
def Ref.gravity (r : Ref) : Option Gravity :=
  if r.valid then
    match r.num with
    | 1 => some .muitoGrave | 2 => some .grave | 3 => some .leve | _ => none
  else none

/-- Source: DL 163/2015 [corpo] art. 18 n.ºs 1-3 (vigor 2020-11-05). Every alínea of art. 18 has a gravity; the lists contain 21 offences. -/
theorem art18_total : (List.range 4).foldl (fun a n => a + art18Count n) 0 = 21 ∧
    ∀ n i, i < art18Count n → (Ref.gravity ⟨18, n, i⟩).isSome = true := by
  refine ⟨by decide, ?_⟩
  intro n i h
  match n, h with
  | 1, h => simp [Ref.gravity, Ref.valid, art18Count] at *; omega
  | 2, h => simp [Ref.gravity, Ref.valid, art18Count] at *; omega
  | 3, h => simp [Ref.gravity, Ref.valid, art18Count] at *; omega
  | 0, h => simp [art18Count] at h
  | n + 4, h => simp [art18Count] at h

theorem art16_total : (List.range 4).foldl (fun a n => a + art16Count n) 0 = 77 := by decide

/-- The last alíneas carry the expected labels. -/
example : (r16 1 "mm").valid ∧ !(r16 1 "nn").valid ∧ (r16 2 "ee").valid ∧ !(r16 2 "ff").valid ∧
    (r16 3 "g").valid ∧ !(r16 3 "h").valid := by decide

/-! ## Art. 16 — providing ATC services with a defective title -/

/-- Status of a licence, rating, endorsement or medical certificate. -/
inductive Status | valid | expired | suspended | cancelled | revoked | absent
  deriving DecidableEq, Repr

def Status.withdrawnByAnac : Status → Bool
  | .suspended | .cancelled | .revoked => true
  | _ => false

structure AtcFacts where
  /-- licence (with ratings, endorsements, language proficiency) issued under Reg. 2015/340 -/
  licence : Status
  ratings : Status
  medical : Status
  student : Bool
  withinScope : Bool
  supervisedByOJTI : Bool

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 a), c), e), f), h), o) (vigor 2020-11-05). Offences of the person providing ATC services; with n.º 2 b) (ratings / endorsements lapsed). Every alínea triggered is listed. -/
def atcProvisionOffences (f : AtcFacts) : List Ref :=
  (if f.licence = .absent then [r16 1 "a"] else []) ++
  (if f.medical = .expired then [r16 1 "c"] else []) ++
  (if f.student && !f.withinScope then [r16 1 "e"] else []) ++
  (if !f.student && !f.withinScope then [r16 1 "f"] else []) ++
  (if f.student && !f.supervisedByOJTI then [r16 1 "h"] else []) ++
  (if f.licence.withdrawnByAnac || f.ratings.withdrawnByAnac then [r16 1 "o"] else []) ++
  (if f.ratings = .expired then [r16 2 "b"] else [])

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 b), g), i) (vigor 2020-11-05). Employer's offences: employing unlicensed staff, staff beyond their ratings, students without OJTI supervision. -/
def employerOffences (f : AtcFacts) : List Ref :=
  (if f.licence = .absent then [r16 1 "b"] else []) ++
  (if !f.withinScope then [r16 1 "g"] else []) ++
  (if f.student && !f.supervisedByOJTI then [r16 1 "i"] else [])

def clean : AtcFacts := ⟨.valid, .valid, .valid, false, true, true⟩

/-- A lapsed medical certificate is muito grave; a lapsed rating only grave; a withdrawn rating muito grave. -/
theorem medical_vs_rating_lapse :
    (atcProvisionOffences { clean with medical := .expired }).map Ref.gravity = [some .muitoGrave] ∧
    (atcProvisionOffences { clean with ratings := .expired }).map Ref.gravity = [some .grave] ∧
    (atcProvisionOffences { clean with ratings := .suspended }).map Ref.gravity = [some .muitoGrave] := by
  decide

theorem clean_no_offence : atcProvisionOffences clean = [] ∧ employerOffences clean = [] := by decide

/-! ## Art. 16 — instructors and assessors -/

inductive Endorsement | none | valid | expired
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 s) (vigor 2020-11-05). Practical instruction without an OJTI / STDI endorsement (muito grave); with n.º 2 h): with that endorsement expired (grave). -/
def practicalInstructorOffence : Endorsement → Option Ref
  | .none => some (r16 1 "s")
  | .expired => some (r16 2 "h")
  | .valid => none

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 t) (vigor 2020-11-05). Acting as assessor without an assessor endorsement (muito grave); with n.º 2 l): with it expired (grave). -/
def assessorOffence : Endorsement → Option Ref
  | .none => some (r16 1 "t")
  | .expired => some (r16 2 "l")
  | .valid => none

/-- Literal reading of 1 s) / 1 t): "não seja titular" of a (valid) endorsement. -/
def notHolderLiteral (e : Endorsement) : Bool := e != .valid

/-- Under the literal reading an expired endorsement falls under both 1 s) and 2 h); specialty picks the grave one. -/
theorem expired_endorsement_overlap :
    notHolderLiteral .expired = true ∧
    (practicalInstructorOffence .expired).bind Ref.gravity = some .grave ∧
    (practicalInstructorOffence .none).bind Ref.gravity = some .muitoGrave ∧
    (assessorOffence .expired).bind Ref.gravity = some .grave ∧
    (assessorOffence .none).bind Ref.gravity = some .muitoGrave := by decide

/-- Source: DL 163/2015 [corpo] art. 16 n.º 2 k) (vigor 2020-11-05). Assessment carried out by an assessor whose objectivity may be affected (situations of CPA 69 n.º 1 / 73 n.º 1, as a judgment input). -/
def assessmentObjectivityOffence (assessorEndorsed objectivityMayBeAffected : Bool) : Option Ref :=
  if assessorEndorsed && objectivityMayBeAffected then some (r16 2 "k") else none

/-! ## Art. 16 — periods -/

def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 j) (vigor 2020-11-05). A holder who did not start exercising a rating within one year of its issue and starts unit training without first complying with ATCO.B.005 e). -/
def jOffence (issue : Date) (firstExercise : Option Date) (complied : Bool) : Bool :=
  let late := match firstExercise with
    | none => true
    | some d => decide (addYears issue 1 < d)
  late && !complied

example : jOffence ⟨2024, 3, 1⟩ (some ⟨2025, 3, 1⟩) false = false ∧
    jOffence ⟨2024, 3, 1⟩ (some ⟨2025, 3, 2⟩) false = true := by decide

/-- Source: DL 163/2015 [corpo] art. 16 n.º 2 q) (vigor 2020-11-05). Change of the training organisation introduced on unforeseen grounds without notifying ANAC within 24 hours. -/
def qOffence (unforeseenChange : Bool) (notifiedAfterHours : Option Nat) : Bool :=
  unforeseenChange && match notifiedAfterHours with
    | none => true
    | some h => decide (24 < h)

/-- Source: DL 163/2015 [corpo] art. 16 n.º 3 e) (vigor 2020-11-05). Training organisation ceasing all training: certificate not returned within 10 business days (days as day numbers). -/
def cessationReturnOffence (C : Cal) (cease returned : Nat) : Bool :=
  decide (addC C.biz cease 10 < returned)

/-- Under any calendar, return within 14 calendar days of a weekday cessation never breaches 3 e). -/
theorem cessation_two_weeks_safe (C : Cal) (s r : Nat) (hs : bizW s = true) (hr : r ≤ s + 14) :
    cessationReturnOffence C s r = false := by
  have h1 := addC_sub C.biz bizW (biz_sub_bizW C) s 10
  have h2 : addC bizW s 10 = s + 14 := by
    rw [show (10 : Nat) = 5 + 5 from rfl, addC_add, bizW_five s hs]
    have : bizW (s + 7) = true := by
      have := bizW_shift 1 s; simp at this; rw [this]; exact hs
    rw [bizW_five (s + 7) this]
  simp [cessationReturnOffence]; omega

/-- Source: DL 163/2015 [corpo] art. 16 n.º 1 ee) (vigor 2020-11-05). AeMC / AME records kept less than 10 years. -/
def medicalRecordsOffence (made keptUntil : Date) : Bool := decide (keptUntil < addYears made 10)

/-- Source: DL 163/2015 [corpo] art. 16 n.º 2 t) (vigor 2020-11-05). Training organisation: trainee records (and, n.º 2 u), instructor / assessor records) kept less than five years. -/
def trainingRecordsOffence (made keptUntil : Date) : Bool := decide (keptUntil < addYears made 5)

theorem retention_ten_covers_five (made kept : Date) :
    medicalRecordsOffence made kept = false → trainingRecordsOffence made kept = false := by
  unfold medicalRecordsOffence trainingRecordsOffence
  simp only [decide_eq_false_iff_not]
  show ¬ kept.key < (addYears made 10).key → ¬ kept.key < (addYears made 5).key
  simp only [Date.key, addYears]; omega

/-! ## Art. 18 -/

/-- Source: DL 163/2015 [corpo] art. 18 n.º 2 f) (vigor 2020-11-05). Occurrence never communicated (grave); with n.º 3 b): communicated after the deadline of ATM/ANS.OR.A.065 d) (leve). -/
def occurrenceReportOffence (deadline : Nat) (reportedAt : Option Nat) : Option Ref :=
  match reportedAt with
  | none => some (r18 2 "f")
  | some t => if deadline < t then some (r18 3 "b") else none

/-- Severity of an optional offence: 0 = none, 1 = leve, 2 = grave, 3 = muito grave. -/
def sev (o : Option Ref) : Nat := ((o.bind Ref.gravity).map (·.rank + 1)).getD 0

theorem report_late_le_never (d t : Nat) :
    sev (occurrenceReportOffence d (some t)) < sev (occurrenceReportOffence d none) := by
  by_cases hd : d < t
  · simp [occurrenceReportOffence, hd]; decide
  · simp [occurrenceReportOffence, hd]; decide

/-- Source: DL 163/2015 [corpo] art. 18 n.º 2 j) (vigor 2020-11-05). MET information discarded before 30 days from issue (grave); with n.º 1 f): requested for an inquiry and not kept until it ends (muito grave). -/
def metRetentionOffences (issue discarded : Nat) (inquiryEnd : Option Nat) : List Ref :=
  (if discarded < issue + 30 then [r18 2 "j"] else []) ++
  (match inquiryEnd with
   | some e => if discarded < e then [r18 1 "f"] else []
   | none => [])

/-- Source: DL 163/2015 [corpo] art. 18 n.º 1 b) (vigor 2020-11-05). FIS provider operating on a declaration starts service before ANAC's acknowledgment of receipt. -/
def fisStartOffence (onDeclaration : Bool) (start : Nat) (ack : Option Nat) : Bool :=
  onDeclaration && match ack with
    | none => true
    | some a => decide (start < a)

/-- Source: DL 163/2015 [corpo] art. 18 n.º 2 h) (vigor 2020-11-05). Annual report not submitted (grave); with n.º 3 c): submitted with nonconforming content and not corrected after notice, within ANAC / GAMA terms (leve). -/
def annualReportOffence (submitted conforming notified correctedInTime : Bool) : Option Ref :=
  if !submitted then some (r18 2 "h")
  else if !conforming && notified && !correctedInTime then some (r18 3 "c")
  else none

/-- Nonconforming content is not an offence before notice to correct. -/
example : annualReportOffence true false false false = none := by decide

end Law.Acts.DL_163_2015.P032
