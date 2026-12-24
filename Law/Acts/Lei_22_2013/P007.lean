import Law.Common
import Law.Prazos.Counting

/-!
# Lei 22/2013 (Estatuto do Administrador Judicial), batch 007

## Articles formalized (all `[corpo]`)
* 4: n.º 2 ban on posts in companies with similar activity while in office, n.º 3 shareholding ban extended to
  spouse and relatives/affines up to the 2.º grau (straight or collateral line), n.º 4 three-year cooling-off
  (a) and b)), n.º 5 group-appointment exception (judge's adequacy as input). N.º 1 (judges' impediments,
  company-officer incompatibilities) is a reference, kept as an input.
* 5: the two indicators of lack of idoneidade (n.º 2 a) conviction for a listed crime, an input; n.º 2 b)
  insolvency within the last 15 years), the entity's power to rely on other facts (n.º 3) and to find
  idoneidade despite an indicator, with reasons (n.º 4).
* 7: the application file a)-i) (g) only at 70 completed years), the 30-day advance publication of the selection
  regulation (n.º 4), the annual update of f) (n.º 5).
* 8: 6-month estágio = 2 months theory + 4 months practice.
* 9: pass mark 10/20 (n.º 3), exam-date notice ≥ 4 months before the exam and ≥ 30 days before the estágio
  (n.º 2), results within 10 days (n.º 4).
* 10: inscription within 5 days of the results, one list per comarca, several lists allowed.
* 12: n.º 3-4 acceptance only with means and blocking after a refusal, n.º 5 15-day notice of domicile change,
  n.º 6-7 medical certificate at 70 (month following the birthday) and every two years.
* 15: suspension ≤ 2 years; a new one only ≥ 3 years after the end of "a primeira".
* 19 and 20: the four coima frames, negligence halving (20 n.º 2), the 5-year cap on accessory sanctions b), c)
  (20 n.º 9), the 60/40 split of the proceeds (20 n.º 12).
* 23: fixed fee 2 000 € (quarter under CIRE art. 39), substitution before 6 months (only the first instalment),
  variable 10 % / 5 %, the 5 % majoração, the 50 000 € judicial reduction threshold, +10 000 € per group debtor,
  the 100 000 € cap on n.º 4 b), proportional variable on early cessation.
* 24: assembly-fixed amount; substituted administrator's proportional variable reduced to a fifth.
* 26-A, 28-A: fixed fee a quarter of 23 n.º 1, variable ≤ 5 000 €.
* 28: fiduciário 10 % of the assigned amounts, ≤ 5 000 €/year; below 3 000 €/year judge-fixed ≤ 300 €.
* 29: who pays, the instalment schedules (n.ºs 2-5), provision 2 UC (n.º 8), its reimbursement (n.º 9), travel
  expenses (n.º 12), payment of the art. 26-A fees (n.ºs 15-17).
* 30: the Ministry body pays in the CIRE art. 39/232 cases; provision halved; quarter fee; residual payment on
  deferral of costs, where lack of liquidity is not insufficiency.
* 32 and 34: entry into force 30 days after publication (2013-02-26, DB header), the 60-day transitional window,
  "exercício efetivo" = ≥ 2 insolvency cases in the last two years, lists published within 10 days.

## Modelling choices and readings
* Money in cents; percentages with `Law.scaled` (units of 10⁻⁵ cent), caps lifted with `toScaled`. Nothing is
  rounded unless the text says so; the halvings of 29 n.ºs 3-4 are exact on scaled values (multiples of 1 000).
* Month/year periods use `addMonths` (same day of the month, clamped to the month's last day). Day periods use
  `Date.addDays`. No CPA/CPC counting rules are applied.
* Judgment facts (similar activity, adequacy, having means, idoneidade assessments) are `Bool` inputs.
* 4 n.º 4: a) bars joining the company's organs until 3 years after the AJ functions there end; b) bars acting as
  AJ for a company until 3 years after a dependent post under its managers ended. The window is open at the end
  (allowed from the anniversary on).
* 5 n.º 2 b) "nos últimos 15 anos": the declaration date is on or after the same calendar day 15 years before the
  assessment date.
* 12 n.º 7: the k-th certificate (k = 0 at 70) is presented within the calendar month following the month of the
  70 + 2k birthday (read literally: "no mês seguinte").
* 15 n.º 2: literal reading (gap measured from the end of the *first* suspension) vs the "previous suspension"
  reading. See findings.
* 23 n.º 9: «acrescido de (euro) 10 000 por cada um dos devedores do mesmo grupo»: per debtor (n ×
  10 000) or per other debtor ((n − 1) × 10 000); `groupCap_readings_differ`.
* 23 n.º 10 vs n.º 7: the 100 000 € cap applies to the 5 % of n.º 4 b) alone (A) or to b) plus the majoração (B);
  `liqCap_readings_differ`.
* 29 n.º 9 is read as: the provision (or its undocumented part) is returned unless documented expenses justify it.
* 30 n.º 3, 5: the Ministry pays the part of the amount due that exceeds the massa's assets; liquidity is ignored.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `suspension_literal_loophole`, `suspension_literal_allows_back_to_back`: depends on the reading.
  By art. 15 n.º 1 a suspension lasts at most two years, and by n.º 2 a new one can only be granted
  «depois de decorridos pelo menos três anos após o termo da primeira suspensão».
  - «primeira» is the oldest one: once a second suspension has been granted, the interval is always
    met, and a third can start the day after the second ends, with 4 consecutive years of
    suspension;
  - «primeira» is the one before the new one: each suspension needs a new interval of three years.
    No defect.

## Notes (not findings)
* 9 n.º 2: since the exam is at the end of the 6-month estágio (n.º 1, art. 8 n.º 1), the 30-days-before-the-
  estágio notice already implies the 4-month notice: `exam_four_month_notice_implied` (day arithmetic; six
  calendar months span ≥ 181 days and four span ≤ 123 days) and `exam_notice_redundant_2024_2027` (checked on the
  calendar for every publication date 2024-2027).
* 19: failure to attend continuing training (art. 12 n.º 10, via n.º 3) carries exactly twice the frame for
  practising while incompatible, suspended or cancelled (n.º 2): `training_frame_twice_practice_frame`; the
  negligent n.º 3 frame equals the intentional n.º 2 frame (`negligent_n3_equals_intentional_n2`). A legislative
  choice, not an inconsistency.
* 23 n.º 2, 26-A n.º 1, 28-A n.º 1 and 30 n.º 4 all give 500 € (`quarter_fees_agree`); 23 n.º 2 and 30 n.º 4 are
  duplicates. 23 n.º 4 a) speaks of "situação líquida" while n.º 5 defines "resultado da recuperação" (the credits
  to be paid under the plan); the model uses the n.º 5 base.
* 28 n.º 2: below 3 000 €/year the 300 € cap equals 10 % at the threshold (no cliff, `fiduciary_no_cliff`), but the
  judge may award more than 10 %, even more than the assigned amount when it is under 300 €
  (`fiduciary_judge_may_exceed_ten_percent`); n.º 2 does not say "por ano".
* 29 n.º 7 cites "a remuneração prevista no n.º 2" of the same article (the fixed fee instalments), consistent.
* 32: spent transitional rule (window closed 2013-05-27); n.º 9 (distrito judicial until the judicial reform)
  and n.ºs 5-8 (old commission) are transitional and organisational, not modelled.

## Left out
Art. 7 n.ºs 2-3, 8 n.ºs 4-5, 9 n.º 1 (exam subjects), 12 n.ºs 1-2, 8-12 (content of duties, portaria amounts),
15 n.ºs 3-4, 20 n.ºs 3-8, 10-11 (attempt "especialmente atenuada" and the measure of the coima are left to the
general regime and judgment), 29 n.ºs 6, 10-11, 13-14.
-/

namespace Law.Acts.Lei_22_2013.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Add `k` calendar months, keeping the day of the month, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (same day, 29 February clamped to 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

example : addYears ⟨2024, 2, 29⟩ 3 = ⟨2027, 2, 28⟩ := by decide
example : addMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ := by decide

/-- Lift an amount in cents to the units of `Law.scaled` (10⁻⁵ cent). -/
def toScaled (c : Cents) : Int := c * 100000

/-! ## Art. 4 — incompatibilities -/

/-- Kinship or affinity of a person to the administrator (degree counted as in civil law). -/
inductive Kin where
  | self
  | spouse
  | lineal (degree : Nat)
  | collateral (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 22/2013 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Persons covered by the shareholding ban: the
administrator, the spouse, relatives or affines up to the 2.º grau in the straight or collateral line. -/
def kinCovered : Kin → Bool
  | .self => true
  | .spouse => true
  | .lineal d => d ≤ 2
  | .collateral d => d ≤ 2

/-- Facts of one situation under art. 4. `similarCompany`: the company pursues activities totally or
predominantly similar to a company entrusted in a PER or in the massa insolvente (judgment input). -/
structure Art4Facts where
  inOffice : Bool
  similarCompany : Bool
  holdsOrganPost : Bool
  /-- shareholder (directly or through an interposed person), and who holds -/
  shareholder : Option Kin
  /-- n.º 1: an impediment/suspicion of judges or a company-officer incompatibility applies (input) -/
  n1Ground : Bool

/-- Source: Lei 22/2013 [corpo] art. 4 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Incompatibility under n.ºs 1-3:
the referred ground of n.º 1; an organ post in a similar company while in office (n.º 2); a share in such a
company held by a covered person (n.º 3, no temporal limit in the text). -/
def art4Incompatible (f : Art4Facts) : Bool :=
  f.n1Ground
  || (f.inOffice && f.similarCompany && f.holdsOrganPost)
  || (f.similarCompany && match f.shareholder with
        | some k => kinCovered k
        | none => false)

/-- Source: Lei 22/2013 [corpo] art. 4 n.º 4 a) (vigor 1900-01-01). Joining the organs (or management) of a
company where the administrator exercised functions is barred until three years after those functions ended. -/
def n4aBarred (functionsEnded joining : Date) : Bool := joining < addYears functionsEnded 3

/-- Source: Lei 22/2013 [corpo] art. 4 n.º 4 b) (vigor 1900-01-01). Acting as administrator for a company is
barred until three years after a post under the hierarchical or functional dependence of its managers
(employment or services) ended. -/
def n4bBarred (dependentPostEnded appointment : Date) : Bool := appointment < addYears dependentPostEnded 3

/-- Source: Lei 22/2013 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Appointing the same administrator in companies
in a relation of domínio or grupo is not a conflict when the judge deems it adequate. -/
def groupAppointmentConflict (otherwiseConflict groupRelation judgeAdequate : Bool) : Bool :=
  otherwiseConflict && !(groupRelation && judgeAdequate)

/-! ## Art. 5 — idoneidade -/

/-- Source: Lei 22/2013 [corpo] art. 5 n.º 2 b) (vigor 2021-12-24). An insolvency declaration (or liability for
the insolvency of a controlled company) counts only if made in the last 15 years before the assessment date. -/
def within15Years (declaration assessment : Date) : Bool :=
  declaration ≤ assessment && assessment ≤ addYears declaration 15

/-- Source: Lei 22/2013 [corpo] art. 5 n.º 2 a), b) (vigor 2021-12-24). Statutory indicator of lack of
idoneidade: final conviction for a listed crime (no time limit), or insolvency within 15 years. -/
def idoneidadeIndicator (listedConviction : Bool) (insolvency : Option Date) (assessment : Date) : Bool :=
  listedConviction || match insolvency with
    | some d => within15Years d assessment
    | none => false

/-- Source: Lei 22/2013 [corpo] art. 5 n.º 3, n.º 4 (vigor 2021-12-24). Outcome of the entity's assessment: with
an indicator, idoneous only if the entity finds so with reasons (n.º 4); without, idoneous unless the entity
relies on another fact (n.º 3). -/
def idoneous (indicator entityReasonedOverride entityOtherFact : Bool) : Bool :=
  if indicator then entityReasonedOverride else !entityOtherFact

/-- An old insolvency stops being an indicator; a listed conviction never does. -/
theorem conviction_has_no_time_limit (ins : Option Date) (a : Date) :
    idoneidadeIndicator true ins a = true := by
  simp [idoneidadeIndicator]

example : idoneidadeIndicator false (some ⟨2010, 3, 1⟩) ⟨2025, 3, 1⟩ = true := by decide
example : idoneidadeIndicator false (some ⟨2010, 3, 1⟩) ⟨2025, 3, 2⟩ = false := by decide

/-! ## Art. 7 — application to the estágio -/

/-- Source: Lei 22/2013 [corpo] art. 7 n.º 1 g) (vigor 2022-04-11). The medical certificate is required when the
candidate has completed 70 years at the application date. -/
def medicalCertificateRequired (birth application : Date) : Bool := addYears birth 70 ≤ application

/-- The documents of art. 7 n.º 1 (i) is optional). -/
structure Art7File where
  cv : Bool
  degree : Bool
  criminalRecord : Bool
  activityAndIncompatibilityDecl : Bool
  idoneidadeDecl : Bool
  financialDecl : Bool
  medicalCertificate : Bool
  listsChosen : Bool

/-- Source: Lei 22/2013 [corpo] art. 7 n.º 1 a)-h) (vigor 2022-04-11). The application file is complete: a)-f)
and h) always, g) only for candidates aged 70 or more. -/
def fileComplete (f : Art7File) (birth application : Date) : Bool :=
  f.cv && f.degree && f.criminalRecord && f.activityAndIncompatibilityDecl && f.idoneidadeDecl
    && f.financialDecl && f.listsChosen
    && (!medicalCertificateRequired birth application || f.medicalCertificate)

/-- Source: Lei 22/2013 [corpo] art. 7 n.º 4 (vigor 2022-04-11). The selection regulation is published with the
recruitment notice at least 30 days before the estágio starts. -/
def regulationTimely (publication estagioStart : Date) : Bool := publication.addDays 30 ≤ estagioStart

/-- Source: Lei 22/2013 [corpo] art. 7 n.º 5 (vigor 2022-04-11). The financial declaration (n.º 1 f)) must be
updated at least yearly. -/
def financialUpdateOverdue (lastUpdate today : Date) : Bool := addYears lastUpdate 1 < today

/-! ## Art. 8 — estágio -/

/-- Source: Lei 22/2013 [corpo] art. 8 n.º 1, n.º 3 (vigor 1900-01-01). Six-month estágio: two months of theory
followed by four months of practice. -/
def estagioDurationMonths : Nat := 6
/-- Source: Lei 22/2013 [corpo] art. 8 n.º 3 (vigor 1900-01-01). End of the theory component (two months). -/
def theoryEnd (start : Date) : Date := addMonths start 2
/-- Source: Lei 22/2013 [corpo] art. 8 n.º 1, n.º 3 (vigor 1900-01-01). End of the estágio (four months of
practice after the theory). -/
def estagioEnd (start : Date) : Date := addMonths (theoryEnd start) 4

theorem estagio_components_sum : 2 + 4 = estagioDurationMonths := rfl

/-! ## Art. 9 — admission exam -/

/-- Source: Lei 22/2013 [corpo] art. 9 n.º 3 (vigor 2019-05-17). Pass mark: at least 10 on the 0-20 scale
(scores in hundredths). -/
def examPassed (scoreHundredths : Nat) : Bool := 1000 ≤ scoreHundredths && scoreHundredths ≤ 2000

/-- Source: Lei 22/2013 [corpo] art. 9 n.º 1, n.º 2 (vigor 2019-05-17); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The exam is held at the end of the estágio and its date is
published at least four months before it and 30 days before the estágio starts. -/
def examNoticeOk (publication estagioStart exam : Date) : Bool :=
  exam == estagioEnd estagioStart && publication ≤ mesesAntes exam 4 &&
  publication.addDays 30 ≤ estagioStart

/-- Source: Lei 22/2013 [corpo] art. 9 n.º 4 (vigor 2019-05-17). Results and ranking published within 10 days. -/
def resultsDeadline (exam : Date) : Date := exam.addDays 10

/-- Day arithmetic: notice ≥ 30 days before the start, exam ≥ 181 days after the start (six calendar months)
imply notice ≥ 123 days (the longest four calendar months) before the exam. -/
theorem exam_four_month_notice_implied (pub start exam : Nat)
    (h1 : pub + 30 ≤ start) (h2 : start + 181 ≤ exam) : pub + 123 ≤ exam := by omega

/-- On the calendar: for every publication date in 2024-2027 (a full leap cycle), publishing 30 days before the
estágio already satisfies the 4-month notice before the exam held at its end. -/
theorem exam_notice_redundant_2024_2027 :
    ∀ i < 1461, let p := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + i)
      p ≤ mesesAntes (estagioEnd (p.addDays 30)) 4 := by
  decide +kernel

/-! ## Art. 10 — official lists -/

/-- Source: Lei 22/2013 [corpo] art. 10 n.º 1 (vigor 1900-01-01). After approval, inscription within five days of
the publication of results. -/
def inscriptionDeadline (resultsPublished : Date) : Date := resultsPublished.addDays 5

/-- Source: Lei 22/2013 [corpo] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). An inscription request is valid when the
candidate passed and chose one or more comarca lists (no repeats). -/
def inscriptionValid (passed : Bool) (comarcas : List Nat) : Bool :=
  passed && !comarcas.isEmpty && comarcas.eraseDups.length == comarcas.length

/-! ## Art. 12 — duties -/

/-- Source: Lei 22/2013 [corpo] art. 12 n.º 3, n.º 4 (vigor 1900-01-01). An appointment may be accepted only with
the necessary means; a refusal for lack of means blocks new appointments (no end of the block is stated). -/
def mayAccept (hasMeans : Bool) : Bool := hasMeans
/-- Source: Lei 22/2013 [corpo] art. 12 n.º 4 (vigor 1900-01-01). New appointments are blocked after a
communicated refusal for lack of means. -/
def appointable (refusedForLackOfMeans : Bool) : Bool := !refusedForLackOfMeans

/-- Source: Lei 22/2013 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Change of professional domicile notified at least
15 days in advance. -/
def domicileNoticeOk (notice change : Date) : Bool := notice.addDays 15 ≤ change

/-- First and last day of the calendar month following the month of `t`. -/
def followingMonth (t : Date) : Date × Date :=
  let n := addMonths ⟨t.y, t.m, 1⟩ 1
  (n, ⟨n.y, n.m, Date.daysInMonth n.y n.m⟩)

/-- Source: Lei 22/2013 [corpo] art. 12 n.º 6, n.º 7 (vigor 1900-01-01). The k-th medical certificate (k = 0 at
70 years, then every two years) is presented in the month following the 70 + 2k birthday. -/
def certificateOnTime (birth : Date) (k : Nat) (presented : Date) : Bool :=
  let w := followingMonth (addYears birth (70 + 2 * k))
  w.1 ≤ presented && presented ≤ w.2

example : certificateOnTime ⟨1956, 12, 20⟩ 0 ⟨2027, 1, 31⟩ = true := by decide
example : certificateOnTime ⟨1956, 12, 20⟩ 1 ⟨2029, 1, 5⟩ = true := by decide

/-! ## Art. 15 — suspension -/

/-- A suspension period. -/
structure Suspension where
  start : Date
  stop : Date
  deriving DecidableEq, Repr

/-- Source: Lei 22/2013 [corpo] art. 15 n.º 1 (vigor 1900-01-01). A suspension lasts at most two years. -/
def suspensionLengthOk (s : Suspension) : Bool := s.start ≤ s.stop && s.stop ≤ addYears s.start 2

/-- Source: Lei 22/2013 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Literal reading: every later suspension starts
at least three years after the end of the *first* one. History in chronological order. -/
def scheduleOkLiteral : List Suspension → Bool
  | [] => true
  | first :: rest => suspensionLengthOk first
      && rest.all (fun s => suspensionLengthOk s && addYears first.stop 3 ≤ s.start)
      && (rest.zip (first :: rest)).all (fun (s, prev) => prev.stop < s.start)

/-- Source: Lei 22/2013 [corpo] art. 15 n.º 2 (vigor 1900-01-01). "Previous suspension" reading: each new
suspension starts at least three years after the end of the preceding one. -/
def scheduleOkPrevious : List Suspension → Bool
  | [] => true
  | first :: rest => suspensionLengthOk first
      && (rest.zip (first :: rest)).all (fun (s, prev) => suspensionLengthOk s && addYears prev.stop 3 ≤ s.start)

/-- Finding that depends on the reading: if «primeira suspensão» is the oldest one, a third
suspension may follow the second without any gap. No defect if it is the previous one. -/
theorem suspension_literal_allows_back_to_back :
    let h := [⟨⟨2020, 1, 1⟩, ⟨2022, 1, 1⟩⟩, ⟨⟨2025, 1, 2⟩, ⟨2027, 1, 2⟩⟩, ⟨⟨2027, 1, 3⟩, ⟨2029, 1, 3⟩⟩]
    scheduleOkLiteral h = true ∧ scheduleOkPrevious h = false := by
  decide

/-- General form, under that same reading: once the second suspension met the gap from the first,
the gap condition holds for every suspension starting after the second ends. -/
theorem suspension_literal_loophole (s1 s2 s3 : Suspension)
    (h12 : addYears s1.stop 3 ≤ s2.start) (h2 : s2.start ≤ s2.stop) (h23 : s2.stop < s3.start) :
    addYears s1.stop 3 ≤ s3.start := by
  exact Nat.le_trans h12 (Nat.le_trans h2 (Nat.le_of_lt h23))

/-! ## Arts. 19-20 — contraordenações -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Infraction types of art. 19. -/
inductive Infraction where
  /-- n.º 2: practising in breach of art. 4 or 5, during suspension or after cancellation -/
  | practiceUnlawful
  /-- n.º 3: breach of art. 12 n.º 2 (independence) or n.º 10 (continuing training) -/
  | coreDuty
  /-- n.º 4: any information duty -/
  | informationDuty
  /-- n.º 5: any other duty -/
  | otherDuty
  deriving DecidableEq, Repr

/-- Source: Lei 22/2013 [corpo] art. 19 n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2019-05-17). The four frames:
2 500-250 000 €, 5 000-500 000 €, 1 000-50 000 €, 1 000-25 000 €. -/
def frame : Infraction → Frame
  | .practiceUnlawful => ⟨250000, 25000000⟩
  | .coreDuty => ⟨500000, 50000000⟩
  | .informationDuty => ⟨100000, 5000000⟩
  | .otherDuty => ⟨100000, 2500000⟩

/-- Source: Lei 22/2013 [corpo] art. 20 n.º 1, n.º 2 (vigor 1900-01-01). Dolo or negligence; for negligence both
limits are halved. -/
def applicableFrame (i : Infraction) (negligent : Bool) : Frame :=
  let f := frame i
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: Lei 22/2013 [corpo] art. 19 n.º 1 (vigor 2019-05-17). A concrete coima is within the applicable
frame. -/
def coimaOk (i : Infraction) (negligent : Bool) (x : Cents) : Bool :=
  let f := applicableFrame i negligent
  f.lo ≤ x && x ≤ f.hi

/-- Source: Lei 22/2013 [corpo] art. 20 n.º 9 (vigor 1900-01-01). Accessory sanctions b) (interdiction) and c)
(inhibition) last at most five years from the final decision. -/
def accessoryEndOk (finalDecision endDate : Date) : Bool := endDate ≤ addYears finalDecision 5

/-- Source: Lei 22/2013 [corpo] art. 20 n.º 12 (vigor 1900-01-01). Split of the coimas: 60 % to the State, 40 %
to the supervising entity (in `scaled` units). -/
def proceedsSplit (x : Cents) : Int × Int := (scaled x 60000, scaled x 40000)

theorem training_frame_twice_practice_frame :
    (frame .coreDuty).lo = 2 * (frame .practiceUnlawful).lo ∧
    (frame .coreDuty).hi = 2 * (frame .practiceUnlawful).hi := by decide

theorem negligent_n3_equals_intentional_n2 :
    applicableFrame .coreDuty true = applicableFrame .practiceUnlawful false := by decide

theorem information_vs_other :
    (frame .informationDuty).lo = (frame .otherDuty).lo ∧
    (frame .informationDuty).hi = 2 * (frame .otherDuty).hi := by decide

/-! ## Art. 23 — remuneration of the judge-appointed administrator -/

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 1 (vigor 2022-04-11). Fixed fee: 2 000 €. -/
def fixedFee : Cents := 200000

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 1, n.º 2 (vigor 2022-04-11). Fixed fee, reduced to a quarter when the
case follows CIRE art. 39. -/
def fixedRemuneration (art39 : Bool) : Cents := if art39 then fixedFee / 4 else fixedFee

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 3 (vigor 2022-04-11); Lei 22/2013 [corpo] art. 29 n.º 2 (vigor
2022-04-11). Fixed fee received: two equal instalments; substituted before six months, only the first. -/
def fixedReceived (art39 substitutedBefore6Months : Bool) : Cents :=
  if substitutedBefore6Months then fixedRemuneration art39 / 2 else fixedRemuneration art39

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 4 a), n.º 5 (vigor 2022-04-11). Recovery variable: 10 % of the credits
to be paid under the plan. -/
def recoveryVariable (planCredits : Cents) : Int := scaled planCredits 10000

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 4 b), n.º 6 (vigor 2022-04-11). Liquidation variable: 5 % of the net
liquidation result (massa less its debts, except the fixed fee and costs of pending cases). -/
def liquidationResult (realised massaDebts fixedFeePart pendingCosts : Cents) : Cents :=
  realised - (massaDebts - fixedFeePart - pendingCosts)

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 4 b), n.º 10 (vigor 2022-04-11). 5 % of the liquidation result, capped
at 100 000 €. -/
def liquidationVariable (result : Cents) : Int := min (scaled result 5000) (toScaled 10000000)

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 7 (vigor 2022-04-11). Majoração: 5 % of the credits satisfied. -/
def majoracao (satisfied : Cents) : Int := scaled satisfied 5000

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 7, n.º 10 (vigor 2022-04-11). Reading A: the cap of n.º 10 limits
only the 5 % of n.º 4 b); the majoração is added on top. -/
def liqVariableA (result satisfied : Cents) : Int := liquidationVariable result + majoracao satisfied

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 7, n.º 10 (vigor 2022-04-11). Reading B: the cap also covers the
majoração of the n.º 6 value. -/
def liqVariableB (result satisfied : Cents) : Int :=
  min (scaled result 5000 + majoracao satisfied) (toScaled 10000000)

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 8 (vigor 2022-04-11). In liquidation cases, above 50 000 € the judge
may set the part beyond 50 000 € lower: the award lies in [50 000 €, computed]; otherwise it is the computed
amount. -/
def awardOk (liquidation : Bool) (computed award : Int) : Bool :=
  if liquidation && computed > toScaled 5000000 then toScaled 5000000 ≤ award && award ≤ computed
  else award == computed

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 9 (vigor 2022-04-11). Common administrator of a group of `n` debtors:
50 000 € plus 10 000 € per debtor (reading P). -/
def groupCapPerDebtor (n : Nat) : Cents := 5000000 + 1000000 * n
/-- Source: Lei 22/2013 [corpo] art. 23 n.º 9 (vigor 2022-04-11). Reading O: 10 000 € per debtor other than the
first. -/
def groupCapPerOther (n : Nat) : Cents := 5000000 + 1000000 * ((n - 1 : Nat) : Int)

/-- Source: Lei 22/2013 [corpo] art. 23 n.º 11 (vigor 2022-04-11). On cessation before closure, the variable is
computed on the liquidation result at that date. -/
def variableOnCessation (resultAtCessation : Cents) : Int := liquidationVariable resultAtCessation

theorem liqCap_binds_iff (r : Int) : toScaled 10000000 ≤ scaled r 5000 ↔ 200000000 ≤ r := by
  unfold toScaled scaled; unfold Cents Rate; omega

theorem liqCap_readings_differ :
    liqVariableA 200000000 100000000 ≠ liqVariableB 200000000 100000000 := by decide

theorem liqCap_readings_agree_below (r s : Int) (h : scaled r 5000 + majoracao s ≤ toScaled 10000000)
    (hs : 0 ≤ s) : liqVariableA r s = liqVariableB r s := by
  unfold liqVariableA liqVariableB liquidationVariable majoracao toScaled scaled at *
  unfold Cents Rate at *
  omega

theorem groupCap_readings_differ (n : Nat) (h : 1 ≤ n) :
    groupCapPerDebtor n = groupCapPerOther n + 1000000 := by
  unfold groupCapPerDebtor groupCapPerOther; unfold Cents; omega

theorem substituted_gets_half :
    fixedReceived false true = 100000 ∧ fixedReceived true true = 25000 := by decide

/-! ## Arts. 24, 26-A, 28-A — other remunerations -/

/-- Source: Lei 22/2013 [corpo] art. 24 n.º 1 (vigor 2022-04-11). Assembly-appointed administrator: the amount
fixed in the appointing resolution. -/
def assemblyRemuneration (fixedInResolution : Cents) : Cents := fixedInResolution

/-- Source: Lei 22/2013 [corpo] art. 24 n.º 2 (vigor 2022-04-11). Judge-appointed administrator replaced by the
creditors: variable proportional to the amount obtained through his own steps over the total, reduced to a
fifth (integer division, the text does not round). -/
def substitutedVariable (fullVariable ownProceeds totalProceeds : Int) : Int :=
  fullVariable * ownProceeds / (totalProceeds * 5)

/-- Source: Lei 22/2013 [corpo] art. 26-A n.º 1 (vigor 2022-04-11); Lei 22/2013 [corpo] art. 28-A n.º 1 (vigor
2022-04-11). Fixed fee a quarter of art. 23 n.º 1. -/
def quarterFee : Cents := fixedFee / 4

/-- Source: Lei 22/2013 [corpo] art. 26-A n.º 2 (vigor 2022-04-11); Lei 22/2013 [corpo] art. 28-A n.º 2 (vigor
2022-04-11). Judge-fixed variable, at most 5 000 €. -/
def restrictedVariableOk (v : Cents) : Bool := 0 ≤ v && v ≤ 500000

/-! ## Art. 28 — fiduciário -/

/-- Source: Lei 22/2013 [corpo] art. 28 n.º 1, n.º 2 (vigor 2019-05-17). Yearly assigned amounts ≥ 3 000 €: 10 %,
capped at 5 000 €; below 3 000 €: judge-fixed, at most 300 €. `r` in cents. -/
def fiduciaryOk (cession r : Cents) : Bool :=
  if cession < 300000 then 0 ≤ r && r ≤ 30000
  else toScaled r == min (scaled cession 10000) (toScaled 500000)

theorem fiduciary_cap_binds_iff (c : Int) : toScaled 500000 ≤ scaled c 10000 ↔ 5000000 ≤ c := by
  unfold toScaled scaled; unfold Cents Rate; omega

theorem fiduciary_no_cliff : fiduciaryOk 300000 30000 = true ∧ fiduciaryOk 299999 30000 = true := by decide

theorem fiduciary_judge_may_exceed_ten_percent (c : Int) (h : c < 300000) :
    fiduciaryOk c 30000 = true ∧ scaled c 10000 < toScaled 30000 := by
  refine ⟨by simp [fiduciaryOk, h], ?_⟩
  unfold toScaled scaled; unfold Cents Rate; omega

/-! ## Arts. 29-30 — payment -/

/-- Who bears the remuneration and expenses. -/
inductive Payer where
  | massa
  | ministry
  deriving DecidableEq, Repr

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 1 (vigor 2022-04-11); Lei 22/2013 [corpo] art. 30 n.º 1 (vigor
2022-04-11). The massa pays, except in the CIRE art. 39 and 232 cases, where the Ministry body pays. -/
def payer (art39or232 : Bool) : Payer := if art39or232 then .ministry else .massa

/-- Source: Lei 22/2013 [corpo] art. 30 n.º 3, n.º 5 (vigor 2022-04-11). With deferral of costs (CIRE art. 248
n.º 1), the Ministry pays what the massa's assets cannot cover; mere lack of liquidity is not insufficiency. -/
def ministryShare (deferral : Bool) (due massaAssets : Cents) : Cents :=
  if deferral then max 0 (due - massaAssets) else 0

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 2 (vigor 2022-04-11). Second instalment of the fixed fee: six months
after the appointment, never after the closure of the case. -/
def fixedSecondDue (appointment closure : Date) : Date :=
  let six := addMonths appointment 6
  if six ≤ closure then six else closure

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 3, n.º 4 (vigor 2022-04-11). Recovery variable: half at approval of
the plan, half two years later if the plan is still complied with, else a fifth of that half. -/
def recoveryInstallments (v : Int) (stillComplying : Bool) : Int × Int :=
  (v / 2, if stillComplying then v / 2 else v / 10)

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 3 (vigor 2022-04-11). Due date of the second recovery instalment. -/
def recoverySecondDue (approval : Date) : Date := addYears approval 2

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 5 (vigor 2022-04-11). The liquidation variable falls due at closure. -/
def liquidationVariableDue (closure : Date) : Date := closure

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 8 (vigor 2022-04-11). Provision for expenses: 2 UC, paid right after
the appointment. -/
def provision (uc : Cents) : Cents := 2 * uc

/-- Source: Lei 22/2013 [corpo] art. 30 n.º 2 (vigor 2022-04-11). In CIRE art. 39 cases the provision is half of
that of art. 29 n.º 8. -/
def provisionArt39 (uc : Cents) : Cents := provision uc / 2

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 9 (vigor 2022-04-11). The provision is returned except to the extent
of documented, justified expenses. -/
def provisionRefund (prov documented : Cents) : Cents := max 0 (prov - documented)

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 12 (vigor 2022-04-11). Travel expenses are refunded only up to what an
administrator domiciled in the comarca of the case or an adjacent one would incur. -/
def travelRefund (claimed localEquivalent : Cents) : Cents := min claimed localEquivalent

/-- Source: Lei 22/2013 [corpo] art. 29 n.º 15, n.º 16, n.º 17 (vigor 2022-04-11). Art. 26-A fees: borne by the
dominant debtor's massa; fixed fee after the list of credits (CIRE art. 129), variable after the verification
judgment or, without one, at closure. -/
def art26AVariableDue (verificationJudgment : Option Date) (closure : Date) : Date :=
  verificationJudgment.getD closure

/-- Source: Lei 22/2013 [corpo] art. 30 n.º 4 (vigor 2022-04-11). CIRE art. 39 cases: a quarter of art. 23 n.º 1. -/
def art30Fee : Cents := fixedFee / 4

theorem quarter_fees_agree :
    fixedRemuneration true = art30Fee ∧ art30Fee = quarterFee ∧ quarterFee = 50000 := by decide

theorem provisionArt39_is_one_uc (uc : Int) : provisionArt39 uc = uc := by
  unfold provisionArt39 provision; unfold Cents; omega

theorem recovery_noncompliance_total (c : Int) :
    let p := recoveryInstallments (recoveryVariable c) false
    p.1 + p.2 = scaled c 6000 := by
  show c * 10000 / 2 + c * 10000 / 10 = c * 6000
  omega

/-! ## Arts. 32, 34 — transitional rules and entry into force -/

/-- Source: Lei 22/2013 [corpo] art. 34 (vigor 1900-01-01). Entry into force 30 days after publication
(2013-02-26, DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2013, 2, 26⟩ 30

/-- Source: Lei 22/2013 [corpo] art. 32 n.º 1 (vigor 1900-01-01). End of the 60-day transitional window. -/
def transitionalDeadline : Date := entryIntoForce.addDays 60

/-- Source: Lei 22/2013 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Lists published within 10 days after the end of
the window. -/
def listsDeadline : Date := transitionalDeadline.addDays 10

/-- Source: Lei 22/2013 [corpo] art. 32 n.º 1, n.º 2 (vigor 1900-01-01). Transitional inscription: on the old
lists, ≥ 2 insolvency cases in the last two years, requirements d), e) of art. 3 n.º 1 met (inputs), request
within the window. -/
def transitionalEligible (onOldLists reqD reqE : Bool) (casesLast2Years : Nat) (request : Date) : Bool :=
  onOldLists && reqD && reqE && 2 ≤ casesLast2Years && request ≤ transitionalDeadline

example : entryIntoForce = ⟨2013, 3, 28⟩ ∧ transitionalDeadline = ⟨2013, 5, 27⟩ ∧ listsDeadline = ⟨2013, 6, 6⟩ := by
  decide +kernel

end Law.Acts.Lei_22_2013.P007
