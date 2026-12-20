import Law.Common
import Law.Coimas.Frames

/-!
# DL 59/2003 (zoological parks): batch 007

## Articles formalized
* [decreto] 3: definitions; the decidable ones are a) parque zoológico (permanent, circumscribed, animals
  exhibited 7 or more days a year) and l) perito (at least five years of experience). The rest are kept as
  named `Bool` judgments.
* 5-A, 5-B: instruction and decision of the operating permission: 10-day reply periods, 30-day control visit,
  15-day final report, 15-day decision, tacit approval after 60 days.
* 5-D: 15-day notice of operational changes; plans for structural works.
* 5-E: suspension or closure (suspension mandatory when quickly remediable; at most 180 days; cessation within at
  most 5 working days of a closure order).
* 5-F: control visit within 20 days after the suspension period; decision period 30 days, or 10 days after the
  visit; no tacit approval.
* 7: format of the national identification mark (PT, 0, region code 01–07, three digits, suffix).
* 10: CEAPZ composition (12 listed members), 3-year term renewable once, evaluation at least every 2 years.
* 11: record keeping (individual records at least 20 years, staff and daily control records at least 6 years).
* 16: transfers of animals only between covered institutions, otherwise prior DGV authorisation; 10-day decision,
  no tacit approval.
* 20: inspection frequency and the yearly report calendar (31 Jan, 28 Feb, 60 days, 90 days).
* 21: coima frames, reincidência (maximum), negligence (halved limits), tentativa (special attenuation), benefit rule.
* 24, 26 n.º 2, 28 n.º 2: allocation of coima proceeds (10/10/20/60), of the fee (thirds), regional override.
* [anexo] 1 n.ºs 2–3 (qualified handling, daily inspection), [anexo] 5 n.ºs 3 and 7 (escalation to the vet, 20-year
  retention of clinical records after death or exit).

## Modelling choices and readings
* Day counts are abstract `Nat` offsets "as counted under the applicable administrative rules"; the statute does
  not say whether they are working days, so no calendar is applied (except art. 5-E n.º 5, which says "dias úteis").
* 5-A/5-B: the 30-day visit (5-A n.º 4) and the 60-day tacit-approval period (5-B n.º 2) are taken to start on the
  same day (receipt of the duly instructed request). The remittance of the file to the director-general has no
  deadline. `art5B_chain_fills_60` / `art5B_tacit_within_dg_period`: the internal periods sum to exactly 60, so any
  remittance delay with maximal use of the other periods lets tacit approval arise while the director-general is
  still inside the 15 days of 5-B n.º 1. Note, not a finding (5-B n.º 2 resolves it by deeming approval).
* 5-E: the grounds list is open ("designadamente"), so an `otherGround` input is kept. "Num prazo curto" is a `Bool`.
* 5-F n.º 2: the 10-day branch applies when the visit took place. With a timely visit it always ends no later than
  the 30-day branch (`art5F_visit_branch_earlier`).
* 7: "PT, seguindo-se o 0 e o número … 01 … 07" is read as PT + "0" + two-digit code; the longest mark ("ZAQ")
  then has exactly the 11-character maximum (`art7_max_length_attained`).
* 10: whether the presiding director-general is one of the 12 listed members is not said; we count the 12 listed.
  "Renovável por igual período" is read as renewable once (at most 6 years). Arts. 10, 16, 20 and 24 still say DGV,
  DGV/ICN (the bodies later renamed DGAV / ICNF in art. 3 q)); note only.
* 11 n.º 1 does not say when the 20 years start. [anexo] 5 n.º 7 counts 20 years from the death or exit of the animal
  for clinical records. If art. 11 is read from the creation of the record, the anexo rule is the longer one
  (`clinical_retention_ge_art11`). Note.
* 20 n.º 1 (annual inspections) makes n.º 2 (at least once every three years) redundant (`art20_annual_implies_triennial`).
  Note, not a finding.
* 21: amounts in cents. The frames lie within the RGCO general maxima (`art21_within_rgco`). Tentativa uses RGCO art. 18
  n.º 3 halving (`Law.Coimas.attenAllows`), imported, not restated. n.º 2 c) makes the authorities bound by art. 20
  n.º 7 liable; note. n.º 6 is revoked.
* 26 n.º 2: shares are exact thirds; the statute gives no rounding.

## Findings
* `art21_maneio_two_frames`, `art21_maneio_frames_disagree`: depends on the reading. Art. 21 n.º 1
  b) punishes the breach of «capítulos I e II do anexo» on «cuidados com os animais,
  infra-estruturas, alojamentos e transportes» with 100–3740 € / 500–44 800 €; n.º 2 d) punishes «O
  alojamento e maneio de animais em desconformidade com as regras constantes do anexo» with 500–3740
  € / 2500–44 800 €. A breach of an anexo chapter I rule on maneio (e.g. [anexo] art. 1) fits the
  words of both.
  - neither alínea is special in relation to the other: the breach has two frames, and a coima of
    100 € for a natural person is lawful under one and unlawful under the other;
  - n.º 2 d) is the special rule for alojamento and maneio, and n.º 1 b) is left with the other
    care, the infrastructures and the transport: only the frame of n.º 2 applies. No defect.

## Left out
* Art. 27 (spent transitional period, triaged). Definitions in art. 3 other than a) and l) carry no computable rule.
-/

namespace Law.Acts.DL_59_2003.P007
open Law

/-! ## Art. 3: definitions -/

/-- Source: DL 59/2003 [decreto] art. 3 a) (vigor 2012-05-21). Facts on an establishment for the zoo definition. -/
structure Establishment where
  permanent : Bool
  geographicallyCircumscribed : Bool
  /-- animals "habitualmente alojados … para exibição ao público" -/
  habituallyHousesForExhibition : Bool
  /-- days per year of exhibition to the public -/
  exhibitionDaysPerYear : Nat
  deriving Repr

/-- Source: DL 59/2003 [decreto] art. 3 a) (vigor 2012-05-21). "Parque zoológico": permanent, circumscribed, exhibition ≥ 7 days a year. -/
def isZoo (e : Establishment) : Bool :=
  e.permanent && e.geographicallyCircumscribed && e.habituallyHousesForExhibition && decide (7 ≤ e.exhibitionDaysPerYear)

/-- Source: DL 59/2003 [decreto] art. 3 l) (vigor 2012-05-21). "Perito": knowledge plus at least five years of professional captive-animal management. -/
def isPerito (hasKnowledge : Bool) (yearsExperience : Nat) : Bool := hasKnowledge && decide (5 ≤ yearsExperience)

/-- Cliff: six exhibition days a year keep an otherwise identical establishment outside the regime; seven bring it in. -/
theorem zoo_cliff_at_seven_days (p c h : Bool) :
    isZoo ⟨p, c, h, 6⟩ = false ∧ isZoo ⟨p, c, h, 7⟩ = (p && c && h) := by
  cases p <;> cases c <;> cases h <;> decide

/-! ## Arts. 5-A and 5-B: instruction and decision (days from receipt of the duly instructed request) -/

/-- Source: DL 59/2003 [decreto] art. 5-A n.º 2 (vigor 2012-05-21). Maximum reply period for clarifications / documents (n.ºs 2 and 3). -/
def art5A_maxReplyDays : Nat := 10

/-- Source: DL 59/2003 [decreto] art. 5-A n.º 2 (vigor 2012-05-21). A clarification request is lawful if it is the first (only "por uma vez") and gives ≤ 10 days. -/
def art5A_clarificationOk (priorRequests replyDays : Nat) : Bool :=
  priorRequests == 0 && decide (replyDays ≤ art5A_maxReplyDays)

/-- Source: DL 59/2003 [decreto] art. 5-A n.º 3 (vigor 2012-05-21). Document request: needs "fundadas dúvidas" and ≤ 10 days for reply. -/
def art5A_documentRequestOk (wellFoundedDoubts : Bool) (replyDays : Nat) : Bool :=
  wellFoundedDoubts && decide (replyDays ≤ art5A_maxReplyDays)

/-- Source: DL 59/2003 [decreto] art. 5-A n.º 4 (vigor 2012-05-21). Control visit within 30 days of receipt of the request or of the elements. -/
def art5A_visitTimely (start visit : Nat) : Bool := decide (start ≤ visit ∧ visit ≤ start + 30)

/-- Source: DL 59/2003 [decreto] art. 5-A n.º 5 (vigor 2012-05-21). Final report with proposal within 15 days of the visit. -/
def art5A_reportTimely (visit report : Nat) : Bool := decide (visit ≤ report ∧ report ≤ visit + 15)

/-- Source: DL 59/2003 [decreto] art. 5-B n.º 1 (vigor 2012-05-21). Decision within 15 days of the remittance. -/
def art5B_decisionTimely (remit decision : Nat) : Bool := decide (remit ≤ decision ∧ decision ≤ remit + 15)

/-- Source: DL 59/2003 [decreto] art. 5-B n.º 2 (vigor 2012-05-21). Tacit approval if no decision within 60 days of
receipt of the duly instructed request (day 0), whether or not the visit took place. `decision = none`: none issued. -/
def art5B_tacitApproval (decision : Option Nat) : Bool :=
  match decision with
  | none => true
  | some d => decide (60 < d)

/-- Source: DL 59/2003 [decreto] art. 5-B n.º 3 (vigor 2012-05-21). Under tacit approval, receipt proof plus fee payment proof stands as the permission. -/
def art5B_proofOfPermission (tacit hasReceipt hasFeePaid : Bool) : Bool := tacit && hasReceipt && hasFeePaid

/-- With maximal use, visit (30) + report (15) + decision (15) is exactly 60: a same-day remittance lets the
director-general decide on day 60, the last day before tacit approval. -/
theorem art5B_chain_fills_60 :
    art5A_visitTimely 0 30 = true ∧ art5A_reportTimely 30 45 = true ∧ art5B_decisionTimely 45 60 = true ∧
    art5B_tacitApproval (some 60) = false := by decide

/-- With any remittance delay `r > 0` after a maximal-length instruction, a decision taken on the last day the
director-general has under 5-B n.º 1 comes after tacit approval under n.º 2. -/
theorem art5B_tacit_within_dg_period (r : Nat) (hr : 0 < r) :
    art5B_decisionTimely (45 + r) (60 + r) = true ∧ art5B_tacitApproval (some (60 + r)) = true := by
  simp [art5B_decisionTimely, art5B_tacitApproval]; omega

/-! ## Art. 5-D: alterations -/

/-- Source: DL 59/2003 [decreto] art. 5-D n.º 1 (vigor 2012-05-21). Kinds of operational change to notify. -/
inductive Alteration
  | structuralModification | transferOfOwnership | assignmentOfOperation | cessation | changeOfTechnicalDirection
  | other
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 5-D n.ºs 1–2 (vigor 2012-05-21). Notice to DGAV within 15 days of the occurrence;
structural works must come with the plans. -/
def art5D_noticeCompliant (a : Alteration) (occurrence notice : Nat) (plansAttached : Bool) : Bool :=
  decide (notice ≤ occurrence + 15) && (a != .structuralModification || plansAttached)

/-! ## Art. 5-E: suspension and closure -/

/-- Source: DL 59/2003 [decreto] art. 5-E n.º 1 (vigor 2012-05-21). Grounds (open list, "designadamente"). -/
structure ClosureGrounds where
  nonCompliance : Bool        -- a)
  seriousHealthWelfare : Bool -- b)
  hygieneRisk : Bool          -- c)
  safetyEnvironment : Bool    -- d)
  otherGround : Bool          -- open list
  deriving Repr

/-- Source: DL 59/2003 [decreto] art. 5-E n.º 1 (vigor 2012-05-21). Some ground for acting exists. -/
def ClosureGrounds.any (g : ClosureGrounds) : Bool :=
  g.nonCompliance || g.seriousHealthWelfare || g.hygieneRisk || g.safetyEnvironment || g.otherGround

/-- Measures of art. 5-E. -/
inductive Measure
  | suspension (periodDays : Nat)
  | closure
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 5-E n.ºs 1, 3, 4 (vigor 2012-05-21). A measure is lawful if a ground is proved in the
instructed process; it must be suspension when quickly remediable (n.º 3); suspension period ≤ 180 days (n.º 4). -/
def art5E_measureLawful (g : ClosureGrounds) (provenInProcess remediableShortly : Bool) : Measure → Bool
  | .suspension p => g.any && provenInProcess && decide (p ≤ 180)
  | .closure => g.any && provenInProcess && !remediableShortly

/-- Source: DL 59/2003 [decreto] art. 5-E n.º 4 (vigor 2012-05-21). Definitive closure may follow if the changes are not made in the period. -/
def art5E_closureAfterSuspensionAllowed (changesMadeInPeriod : Bool) : Bool := !changesMadeInPeriod

/-- Source: DL 59/2003 [decreto] art. 5-E n.º 5 (vigor 2012-05-21). DGAV period to cease after a closure order: at most 5 working days;
compulsory closure may be requested if activity continues past it. -/
def art5E_cessationPeriodOk (workingDays : Nat) : Bool := decide (workingDays ≤ 5)

/-- Source: DL 59/2003 [decreto] art. 5-E n.º 5 (vigor 2012-05-21). Compulsory closure may be requested once the fixed period lapses. -/
def art5E_compulsoryClosure (fixedWorkingDays elapsedWorkingDays : Nat) (stillOperating : Bool) : Bool :=
  stillOperating && decide (fixedWorkingDays < elapsedWorkingDays)

/-- When the situation is quickly remediable, closure is never lawful, whatever the grounds. -/
theorem art5E_remediable_no_closure (g : ClosureGrounds) (p : Bool) :
    art5E_measureLawful g p true .closure = false := by
  simp [art5E_measureLawful]

/-! ## Art. 5-F: reopening -/

/-- Source: DL 59/2003 [decreto] art. 5-F n.º 1 (vigor 2012-05-21). Control visit within 20 days after the end `e` of the suspension period. -/
def art5F_visitTimely (e visit : Nat) : Bool := decide (e ≤ visit ∧ visit ≤ e + 20)

/-- Source: DL 59/2003 [decreto] art. 5-F n.º 2 (vigor 2012-05-21). Decision period end: 10 days after the visit if one took
place, otherwise 30 days after `e`. Silence never means approval (see `art5F_tacit`). -/
def art5F_decisionDeadline (e : Nat) (visit : Option Nat) : Nat :=
  match visit with
  | some v => v + 10
  | none => e + 30

/-- Source: DL 59/2003 [decreto] art. 5-F n.º 2 (vigor 2012-05-21). "Não há lugar a deferimento tácito". -/
def art5F_tacit (_e : Nat) (_visit : Option Nat) (_decision : Option Nat) : Bool := false

/-- With a timely visit, the visit branch never ends later than the 30-day branch. -/
theorem art5F_visit_branch_earlier (e v : Nat) (h : art5F_visitTimely e v = true) :
    art5F_decisionDeadline e (some v) ≤ art5F_decisionDeadline e none := by
  simp [art5F_visitTimely, art5F_decisionDeadline] at *; omega

/-! ## Art. 7: identification mark -/

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 c) ii) (vigor 2012-05-21). Region codes 01–07. -/
inductive Region
  | norte | centro | lisboaVT | alentejo | algarve | madeira | acores
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 c) ii) (vigor 2012-05-21). Two-digit region code. -/
def Region.code : Region → List Char
  | .norte => ['0', '1'] | .centro => ['0', '2'] | .lisboaVT => ['0', '3'] | .alentejo => ['0', '4']
  | .algarve => ['0', '5'] | .madeira => ['0', '6'] | .acores => ['0', '7']

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 c) ii) (vigor 2012-05-21). Park-type suffix. -/
inductive ParkType
  | jardim | aquatico | reserva | viveiro | zoossafari | outro
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 c) ii) (vigor 2012-05-21). Suffix letters. -/
def ParkType.suffix : ParkType → List Char
  | .jardim => ['Z'] | .aquatico => ['Z', 'A', 'Q'] | .reserva => ['Z', 'R'] | .viveiro => ['Z', 'V']
  | .zoossafari => ['Z', 'S'] | .outro => ['Z', 'O']

/-- Three-digit matrícula. -/
def digit3 (n : Fin 1000) : List Char :=
  [Char.ofNat (48 + n.val / 100), Char.ofNat (48 + n.val / 10 % 10), Char.ofNat (48 + n.val % 10)]

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 a)–c) (vigor 2012-05-21). The mark: "PT", "0", region code, three digits, suffix. -/
def mark (r : Region) (n : Fin 1000) (t : ParkType) : List Char :=
  ['P', 'T', '0'] ++ r.code ++ digit3 n ++ t.suffix

/-- Source: DL 59/2003 [decreto] art. 7 n.º 1 c) i) (vigor 2012-05-21). At most 11 characters. -/
def markLengthOk (m : List Char) : Bool := decide (m.length ≤ 11)

/-- Every mark respects the 11-character ceiling. -/
theorem art7_mark_le_11 (r : Region) (n : Fin 1000) (t : ParkType) : markLengthOk (mark r n t) = true := by
  cases r <;> cases t <;> simp [markLengthOk, mark, Region.code, ParkType.suffix, digit3]

/-- The ceiling is exactly attained by aquatic parks ("ZAQ"): no slack under the "PT"+"0"+two-digit reading. -/
theorem art7_max_length_attained (r : Region) (n : Fin 1000) : (mark r n .aquatico).length = 11 := by
  cases r <;> simp [mark, Region.code, ParkType.suffix, digit3]

/-! ## Art. 10: CEAPZ -/

/-- Source: DL 59/2003 [decreto] art. 10 n.º 3 (vigor 2012-05-21). Seats per alínea a)–l): DGV 2, then one each. -/
def art10_seats : List Nat := [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]

/-- Source: DL 59/2003 [decreto] art. 10 n.º 3 (vigor 2012-05-21). Term 3 years, renewable once for the same period. -/
def art10_tenureOk (terms : Nat) : Bool := decide (1 ≤ terms ∧ terms ≤ 2)

/-- Source: DL 59/2003 [decreto] art. 10 n.º 2 a) (vigor 2012-05-21). Ethics evaluation at least every two years. -/
def art10_evaluationIntervalOk (yearsSinceLast : Nat) : Bool := decide (yearsSinceLast ≤ 2)

/-- Twelve listed members; a member serves at most 6 years. -/
theorem art10_composition : art10_seats.foldl (· + ·) 0 = 12 ∧ (∀ k, art10_tenureOk k = true → 3 * k ≤ 6) := by
  refine ⟨by decide, fun k h => ?_⟩
  simp [art10_tenureOk] at h; omega

/-! ## Art. 11 and [anexo] art. 5 n.º 7: records -/

/-- Source: DL 59/2003 [decreto] art. 11 n.ºs 1, 3, 4 (vigor 1900-01-01). Retention compliance: individual records ≥ 20 years,
staff and daily control records ≥ 6 years, an annual register kept. -/
def art11_retentionCompliant (individualYears staffYears : Nat) (annualRegister : Bool) : Bool :=
  decide (20 ≤ individualYears) && decide (6 ≤ staffYears) && annualRegister

/-- Source: DL 59/2003 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Record fields a)–m) with their qualifiers. -/
inductive RecordField
  | scientificName | origin | sex | birthDate | marks | clinical | social | reproductive | death | escapes
  | entryExit | licences
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Whether a field is required, given whether it is
possible / appropriate ("se possível", "quando apropriado") and whether the event occurred (death, escapes). -/
def RecordField.required (possibleOrAppropriate eventOccurred : Bool) : RecordField → Bool
  | .sex => possibleOrAppropriate
  | .social => possibleOrAppropriate
  | .reproductive => possibleOrAppropriate
  | .death => eventOccurred
  | .escapes => eventOccurred
  | _ => true

/-- Source: DL 59/2003 [anexo] art. 5 n.º 7 (vigor 1900-01-01). Clinical records kept while the animal stays and at least 20 years
after its death or exit: last permitted disposal year. -/
def clinicalDisposalYear (exitYear : Nat) : Nat := exitYear + 20

/-- If art. 11's 20 years are counted from the record's creation, the anexo rule never ends earlier. -/
theorem clinical_retention_ge_art11 (created exitYear : Nat) (h : created ≤ exitYear) :
    created + 20 ≤ clinicalDisposalYear exitYear := by
  unfold clinicalDisposalYear; omega

/-! ## Art. 16: transfers of animals -/

/-- Source: DL 59/2003 [decreto] art. 16 n.ºs 1–2 (vigor 2012-05-21). A transfer is lawful between covered institutions, or with
prior DGV authorisation (requested with grounds) otherwise. -/
def art16_transferLawful (bothCovered priorAuthorisation : Bool) : Bool := bothCovered || priorAuthorisation

/-- Source: DL 59/2003 [decreto] art. 16 n.º 4 (vigor 2012-05-21). Decision due within 10 days; silence is not approval. -/
def art16_authorised (decisionDay : Option Nat) (granted : Bool) : Bool :=
  match decisionDay with
  | none => false
  | some _ => granted

/-- Source: DL 59/2003 [decreto] art. 16 n.º 4 (vigor 2012-05-21). The administration is late after 10 days. -/
def art16_late (dayNow : Nat) (decided : Bool) : Bool := !decided && decide (10 < dayNow)

/-! ## Art. 20: inspections and the yearly calendar -/

/-- Source: DL 59/2003 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Annual inspection: every gap between inspections ≤ 1 year. -/
def art20_annualOk (gapYears : Nat) : Bool := decide (gapYears ≤ 1)

/-- Source: DL 59/2003 [decreto] art. 20 n.º 2 (vigor 1900-01-01). At least once every three years. -/
def art20_triennialOk (gapYears : Nat) : Bool := decide (gapYears ≤ 3)

/-- n.º 2 is implied by n.º 1. -/
theorem art20_annual_implies_triennial (g : Nat) (h : art20_annualOk g = true) : art20_triennialOk g = true := by
  simp [art20_annualOk, art20_triennialOk] at *; omega

/-- Source: DL 59/2003 [decreto] art. 20 n.ºs 4–6 (vigor 1900-01-01). Latest date of the DGV final report in year `y`:
submission to CEAPZ by 28 February, opinion within 60 days, final report within 90 days of the opinion. -/
def art20_latestFinalReport (y : Nat) : Date := Date.addDays ⟨y, 2, 28⟩ (60 + 90)

/-- Source: DL 59/2003 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Reports reach DGV by 31 January. -/
def art20_reportsDue (y : Nat) : Date := ⟨y, 1, 31⟩

/-- In a common year the cycle may run until 28 July; in a leap year, 27 July. -/
theorem art20_calendar : art20_latestFinalReport 2025 = ⟨2025, 7, 28⟩ ∧ art20_latestFinalReport 2028 = ⟨2028, 7, 27⟩ := by
  decide

/-! ## Art. 21: contra-ordenações (amounts in cents) -/

/-- A coima frame. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Offender kind. -/
inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 21 n.º 1 (vigor 2012-05-21). 100–3740 € (singular), 500–44 800 € (colectiva). -/
def frameN1 : Person → Frame
  | .singular => ⟨10000, 374000⟩
  | .colectiva => ⟨50000, 4480000⟩

/-- Source: DL 59/2003 [decreto] art. 21 n.º 2 (vigor 2012-05-21). 500–3740 € (singular), 2500–44 800 € (colectiva). -/
def frameN2 : Person → Frame
  | .singular => ⟨50000, 374000⟩
  | .colectiva => ⟨250000, 4480000⟩

/-- Source: DL 59/2003 [decreto] art. 21 n.ºs 1–2 (vigor 2012-05-21). Facts about a conduct relevant to classification. -/
structure Conduct where
  breachArt5D1 : Bool := false        -- n.º 1 a)
  breachArt11or12or13n1 : Bool := false
  /-- breach of an anexo rule, with the anexo chapter (1–5) -/
  annexChapter : Option Nat := none
  /-- the anexo rule concerns animal care, infrastructure, housing or transport (n.º 1 b)) -/
  annexCareRule : Bool := false
  /-- the anexo rule concerns collection management or pedagogic/scientific activity (n.º 1 c)) -/
  annexCollectionRule : Bool := false
  /-- the conduct is housing or handling ("alojamento e maneio") of animals (n.º 2 d)) -/
  housingOrHandling : Bool := false
  noValidPermission : Bool := false   -- n.º 2 a)
  breachArt16 : Bool := false         -- n.º 2 b)
  breachArt20n7 : Bool := false       -- n.º 2 c)
  deriving Repr

/-- Source: DL 59/2003 [decreto] art. 21 n.º 1 a)–c) (vigor 2012-05-21). Conduct falls under n.º 1. -/
def inN1 (c : Conduct) : Bool :=
  c.breachArt5D1 || c.breachArt11or12or13n1 ||
  (decide (c.annexChapter = some 1 ∨ c.annexChapter = some 2) && c.annexCareRule) ||
  (decide (c.annexChapter = some 3 ∨ c.annexChapter = some 4) && c.annexCollectionRule)

/-- Source: DL 59/2003 [decreto] art. 21 n.º 2 a)–d) (vigor 2012-05-21). Conduct falls under n.º 2. -/
def inN2 (c : Conduct) : Bool :=
  c.noValidPermission || c.breachArt16 || c.breachArt20n7 || (c.annexChapter.isSome && c.housingOrHandling)

/-- Source: DL 59/2003 [decreto] art. 21 n.ºs 1–2 (vigor 2012-05-21). All frames that literally apply. -/
def applicableFrames (c : Conduct) (p : Person) : List Frame :=
  (if inN1 c then [frameN1 p] else []) ++ (if inN2 c then [frameN2 p] else [])

/-- Source: DL 59/2003 [decreto] art. 21 n.º 4 (vigor 2012-05-21). Negligence halves both limits (all limits are even cents, exact). -/
def negligent (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DL 59/2003 [decreto] art. 21 n.ºs 3–4 (vigor 2012-05-21). Admissible coima: reincidência fixes it at the maximum
(of the frame applicable, halved if negligent). -/
def coimaAdmissible (f : Frame) (neg reincident : Bool) (c : Nat) : Prop :=
  let g := if neg then negligent f else f
  if reincident then c = g.hi else g.lo ≤ c ∧ c ≤ g.hi

/-- Source: DL 59/2003 [decreto] art. 21 n.º 5 (vigor 2012-05-21). Tentativa: frame of the consummated offence, specially
attenuated (RGCO art. 18 n.º 3 halving, imported). -/
def attemptAdmissible (f : Frame) (c : Nat) : Prop := Law.Coimas.attenAllows f.lo f.hi c

/-- Source: DL 59/2003 [decreto] art. 21 n.º 7 (vigor 2012-05-21). Within the maximum, the coima should exceed the economic
benefit whenever possible (i.e. when the benefit is below the maximum). -/
def benefitRuleMet (f : Frame) (benefit c : Nat) : Bool := !decide (benefit < f.hi) || decide (benefit < c)

/-- All four maxima are within the RGCO general maxima (art. 17 n.ºs 1–2). -/
theorem art21_within_rgco :
    (frameN1 .singular).hi ≤ Law.Coimas.rgcoMaxNat ∧ (frameN2 .singular).hi ≤ Law.Coimas.rgcoMaxNat ∧
    (frameN1 .colectiva).hi ≤ Law.Coimas.rgcoMaxLeg ∧ (frameN2 .colectiva).hi ≤ Law.Coimas.rgcoMaxLeg := by decide

/-- Halving is exact: twice each negligent limit is the original limit. -/
theorem art21_negligence_exact (p : Person) :
    2 * (negligent (frameN1 p)).lo = (frameN1 p).lo ∧ 2 * (negligent (frameN1 p)).hi = (frameN1 p).hi ∧
    2 * (negligent (frameN2 p)).lo = (frameN2 p).lo ∧ 2 * (negligent (frameN2 p)).hi = (frameN2 p).hi := by
  cases p <;> decide

/-- A breach of a chapter I anexo rule on handling (e.g. [anexo] art. 1, "Maneio"). -/
def maneioBreach : Conduct :=
  { annexChapter := some 1, annexCareRule := true, housingOrHandling := true }

/-- Finding that depends on the reading: if neither alínea is special, the maneio breach falls under
both n.º 1 b) and n.º 2 d) of art. 21. No defect if n.º 2 d) is the special rule. -/
theorem art21_maneio_two_frames (p : Person) : applicableFrames maneioBreach p = [frameN1 p, frameN2 p] := by
  cases p <;> decide

/-- Under that same reading the two frames disagree: 100 € for a natural person is lawful under n.º
1 and unlawful under n.º 2; for a legal person the minimum is 500 € or 2500 €. -/
theorem art21_maneio_frames_disagree :
    coimaAdmissible (frameN1 .singular) false false 10000 ∧ ¬ coimaAdmissible (frameN2 .singular) false false 10000 ∧
    coimaAdmissible (frameN1 .colectiva) false false 50000 ∧ ¬ coimaAdmissible (frameN2 .colectiva) false false 50000 := by
  simp [coimaAdmissible, frameN1, frameN2]

/-! ## Arts. 24, 26, 28: allocation of proceeds -/

/-- Recipients of coima proceeds. -/
inductive Recipient | autuante | instrutor | dgv | estado | regiao
  deriving DecidableEq, Repr

/-- Source: DL 59/2003 [decreto] art. 24 (vigor 1900-01-01). Shares in milli-percent: 10 % / 10 % / 20 % / 60 %. -/
def art24_share : Recipient → Rate
  | .autuante => 10000 | .instrutor => 10000 | .dgv => 20000 | .estado => 60000 | .regiao => 0

/-- Source: DL 59/2003 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Coimas (and art. 26 fees) applied in the Autonomous Regions
are regional revenue: the art. 24 split is displaced. -/
def coimaShare (inRegion : Bool) (r : Recipient) : Rate :=
  if inRegion then (if r = .regiao then 100000 else 0) else art24_share r

/-- Both allocations distribute exactly 100 %. -/
theorem coima_allocation_total (b : Bool) :
    coimaShare b .autuante + coimaShare b .instrutor + coimaShare b .dgv + coimaShare b .estado + coimaShare b .regiao
      = 100000 := by
  cases b <;> decide

/-- Source: DL 59/2003 [decreto] art. 26 n.º 2 (vigor 2012-05-21). Fee revenue: one third each to DGAV, ICNF and the municipality,
outside the Autonomous Regions (art. 28 n.º 2). Exact share in thirds of a cent. -/
def art26_shareThirdCents (inRegion : Bool) (fee : Cents) : Int := if inRegion then 0 else fee

/-! ## [anexo] arts. 1 and 5 -/

/-- Source: DL 59/2003 [anexo] art. 1 n.º 2 (vigor 1900-01-01). Handling by staff with at least five years of specific training,
or under supervision of a competent person. -/
def handlerQualified (trainingYears : Nat) (supervisedByCompetent : Bool) : Bool :=
  decide (5 ≤ trainingYears) || supervisedByCompetent

/-- Source: DL 59/2003 [anexo] art. 1 n.º 3 (vigor 1900-01-01). Daily inspection; immediate first care to animals with suspicious signs. -/
def anexo1_inspectionOk (daysSinceLastInspection : Nat) (suspiciousSigns firstCareGiven : Bool) : Bool :=
  decide (daysSinceLastInspection ≤ 1) && (!suspiciousSigns || firstCareGiven)

/-- Source: DL 59/2003 [anexo] art. 5 n.º 3 (vigor 1900-01-01). First care by the keeper; veterinary treatment required when there
are no signs of recovery. -/
def vetTreatmentRequired (suspiciousSigns signsOfRecovery : Bool) : Bool := suspiciousSigns && !signsOfRecovery

/-- The five-year threshold for handlers matches the five-year experience of a "perito" (art. 3 l)); supervision removes it. -/
theorem handler_threshold (y : Nat) : handlerQualified y false = isPerito true y := by
  simp [handlerQualified, isPerito]

end Law.Acts.DL_59_2003.P007
