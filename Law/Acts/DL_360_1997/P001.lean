import Law.Common

/-!
# Decreto-Lei 360/97 (verificação de incapacidades), batch 001

## Articles formalized
arts. 30, 37, 42, 43, 46, 47, 50, 53, 55, 57, 58, 60, 62, 64, 65, 66, 70, 76 and 79.
Art. 80 (joint commission to be appointed) is triaged as organisational.

## Modelling choices and readings
* Day counts. "Dias úteis" are working-day ordinals or working-day counts supplied by the caller (no calendar);
  plain "dias" (arts. 30 n.º 3, 37, 65) are elapsed days supplied by the caller. A period of `n` days "a contar de"
  an event is met when the elapsed count is `≤ n` (the event day itself counts as 0).
* Periods in months/years (art. 64 six months, art. 70 five years) use `Law.Acts.DL_360_1997.P001.addMonths`, which
  clamps the day to the last day of the target month. Following Código Civil art. 279 c) the period ends on the
  corresponding day: the new request is allowed strictly after the anniversary day (art. 64), and the duty to keep
  documents lasts through the anniversary day (art. 70 n.º 6). The CC is not in the batch; this is a reading.
* Judgment-dependent facts ("fundamentada", "justo impedimento", "especial agravamento", "necessários ao completo
  esclarecimento") are `Bool` inputs.
* Art. 30 n.º 1: the alíneas are examples ("designadamente"), so `art30_listed` is a sufficient condition for a
  verification, not a closed list. Alínea h) is computed from the number of days.
* Art. 57 n.º 8: "a mesma ser constituída apenas por dois elementos" is encoded as `members = 2`; a tie is equal
  votes for and against. "Maioria dos votos dos médicos que a compõem" is read as more than half of the members
  (not of those voting), so abstentions count against both sides.
* Art. 58 n.º 1: the 5 working days run from the direct exam when there is one, otherwise from the availability of
  the clinical report (the two alíneas are read as alternatives by occurrence).
* Art. 66 n.º 1: "não for atendível" is resolved by n.º 2, which lists the justified cases, with the proof required by
  n.ºs 3 and 4 for alíneas a) and b).
* Art. 79: the coima is stated in escudos (`50000$00` to `100000$00`); no euro conversion is stated in the text, so
  amounts are in escudos.

## Findings
None.

## Left out
Art. 43 n.ºs 3, 4 (format of medical information, duty of the experts to consult the SNS file), art. 46 n.º 2 (same
duty), art. 53 n.º 4 (place "tanto quanto possível" near the residence), art. 57 n.ºs 1, 2 (study and optional direct
exam are open-textured; n.º 2 is kept as a Bool-gated power), art. 66 n.º 6 (immediate notice), art. 70 n.ºs 3, 5
(dematerialisation and conservation by the service), art. 76 n.º 1 beyond the Bool for the general regime.
-/

namespace Law.Acts.DL_360_1997.P001

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (day clamped, for 29 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 30: scope of verification of temporary incapacities -/

/-- Which of the situations of art. 30 n.º 1 a) to j) the case falls in; h) is derived from `incapacityDays`. -/
structure Art30Case where
  a : Bool  -- contributes to qualifying periods for pensions or other benefits
  b : Bool  -- start of the incapacity coincides with termination of the employment contract
  c : Bool  -- prolongation beyond the maximum set by the reavaliação commission
  d : Bool  -- repeated incapacities due to illness
  e : Bool  -- identified and duly grounded in information of inspection bodies, employers or other trusted entities
  f : Bool  -- activities or regions with higher incidence of illness incapacity
  g : Bool  -- illness incapacity causing refusal of suitable job, necessary work or training during unemployment benefit
  incapacityDays : Nat
  i : Bool  -- new temporary incapacity after a deliberation of non-subsistence
  j : Bool  -- new clinical elements after non-subsistence deliberation, certification maintained by health services
  deriving Repr

/-- Source: DL 360/1997 [corpo] art. 30 n.º 1 h) (vigor 2024-04-01). Temporary incapacity longer than three days. -/
def art30_h (c : Art30Case) : Bool := decide (3 < c.incapacityDays)

/-- Source: DL 360/1997 [corpo] art. 30 n.º 1 (vigor 2024-04-01). A case falls in one of the listed situations a) to j)
(the list is "designadamente", so this is sufficient, not necessary, for verification at any time). -/
def art30_listed (c : Art30Case) : Bool :=
  c.a || c.b || c.c || c.d || c.e || c.f || c.g || art30_h c || c.i || c.j

/-- Source: DL 360/1997 [corpo] art. 30 n.º 2 (vigor 2024-04-01). Priority: situations of alínea e) identified by
employers or by the Inspecção-Geral do Trabalho. -/
def art30_priority (c : Art30Case) (identifiedByEmployerOrIGT : Bool) : Bool :=
  c.e && identifiedByEmployerOrIGT

/-- Source: DL 360/1997 [corpo] art. 30 n.º 3 (vigor 2024-04-01). In alínea j) situations the beneficiary may ask for a
new verification within 10 days after the non-subsistence deliberation, with new clinical elements. -/
def art30_n3_requestOk (c : Art30Case) (daysSinceDeliberation : Nat) (newClinicalElements : Bool) : Bool :=
  c.j && newClinicalElements && decide (daysSinceDeliberation ≤ 10)

/-- A temporary incapacity of four days or more is always within art. 30 n.º 1. -/
theorem art30_over_three_days_listed (c : Art30Case) (h : 3 < c.incapacityDays) : art30_listed c = true := by
  simp [art30_listed, art30_h, h]

/-- Exactly three days does not trigger alínea h). -/
theorem art30_h_three_days (c : Art30Case) (h : c.incapacityDays = 3) : art30_h c = false := by
  simp [art30_h, h]

/-- The n.º 3 request is not available outside alínea j) situations. -/
theorem art30_n3_requires_j (c : Art30Case) (d : Nat) (n : Bool) (h : art30_n3_requestOk c d n = true) :
    c.j = true := by
  simp [art30_n3_requestOk] at h
  exact h.1.1

/-! ## Art. 37: reavaliação commissions -/

/-- Source: DL 360/1997 [corpo] art. 37 n.º 2 (vigor 2024-04-01). The beneficiary may request the intervention of the
reavaliação commission (art. 14 b) cases) within 10 days of the date the health services maintained the certification. -/
def art37_n2_requestTimely (daysSinceMaintained : Nat) : Bool := decide (daysSinceMaintained ≤ 10)

/-- Source: DL 360/1997 [corpo] art. 37 n.º 4 (vigor 2024-04-01). The commission decides within 10 days after the
request is received. -/
def art37_n4_decisionTimely (daysSinceRequest : Nat) : Bool := decide (daysSinceRequest ≤ 10)

/-- Source: DL 360/1997 [corpo] art. 37 n.º 5 (vigor 2024-04-01). New elements may be added only where the incapacity
classification changed, and only to oppose that change. -/
def art37_n5_newElementsAllowed (classificationChanged opposesChange : Bool) : Bool :=
  classificationChanged && opposesChange

/-- Latest day (counted from the health services' maintenance) by which the commission must have decided, if the
request is filed on day `r`. -/
theorem art37_latest_decision (r : Nat) (h : art37_n2_requestTimely r = true) : r + 10 ≤ 20 := by
  simp [art37_n2_requestTimely] at h
  omega

/-! ## Art. 42: initiative of verification of permanent incapacity -/

/-- Source: DL 360/1997 [corpo] art. 42 n.º 1 (vigor 2024-04-01). Verification of permanent incapacity/dependence
starts on the interested party's request or ex officio. -/
def art42_n1_mayStart (requestedByInterested officiosa : Bool) : Bool := requestedByInterested || officiosa

/-- Source: DL 360/1997 [corpo] art. 42 n.º 2 (vigor 2024-04-01). Verification of permanent incapacity may also be
started from a temporary incapacity that reaches 365 days "ou antes", on proposal of the verification commission or of
the technical coordinating adviser. -/
def art42_n2_fromTemporary (temporaryDays : Nat) (proposedByCommission proposedByAssessor : Bool) : Bool :=
  decide (temporaryDays ≤ 365 ∨ 365 ≤ temporaryDays) && (proposedByCommission || proposedByAssessor)

/-- The 365-day figure does not restrict anything: with a proposal, any duration qualifies ("ou antes" removes the
lower bound). -/
theorem art42_n2_duration_irrelevant (d : Nat) :
    art42_n2_fromTemporary d true false = true := by
  have : d ≤ 365 ∨ 365 ≤ d := by omega
  simp [art42_n2_fromTemporary, this]

/-! ## Art. 43: documents accompanying the benefit application -/

/-- What accompanies a request for benefits (art. 43). -/
structure Art43Request where
  medicalInfoInSNS : Bool          -- the medical information is already available in the SNS
  medicalInfoAttached : Bool
  medicalInfoGroundedAndInstructed : Bool
  isPermanentIncapacityPension : Bool
  employerExists : Bool
  employerDeclaration : Bool       -- by the employer, preferably the occupational physician
  ownDeclaration : Bool            -- by the applicant, if there is no employer
  declarationCoversLastThreeYears : Bool  -- work done in the last 3 years in the profession considered
  mobilityInfoProvided : Bool      -- physical impossibility to travel, or framing in art. 10.º-A / 10.º-B
  deriving Repr

/-- Source: DL 360/1997 [corpo] art. 43 n.º 1 (vigor 2024-04-01). Medical information must accompany the request
unless it is available in the SNS; it must be grounded and instructed. -/
def art43_n1_ok (r : Art43Request) : Bool :=
  r.medicalInfoInSNS || (r.medicalInfoAttached && r.medicalInfoGroundedAndInstructed)

/-- Source: DL 360/1997 [corpo] art. 43 n.º 2 (vigor 2024-04-01). For a permanent-incapacity pension, a declaration of
the employer (or the applicant's own if there is no employer) on the work done in the last three years. -/
def art43_n2_ok (r : Art43Request) : Bool :=
  !r.isPermanentIncapacityPension ||
    ((if r.employerExists then r.employerDeclaration else r.ownDeclaration) && r.declarationCoversLastThreeYears)

/-- Source: DL 360/1997 [corpo] art. 43 n.º 5 (vigor 2024-04-01). The request also carries information on the
physical impossibility to travel or the framing in art. 10.º-A or 10.º-B. -/
def art43_n5_ok (r : Art43Request) : Bool := r.mobilityInfoProvided

/-- Source: DL 360/1997 [corpo] art. 43 (vigor 2024-04-01). The request is complete under n.ºs 1, 2 and 5. -/
def art43_complete (r : Art43Request) : Bool := art43_n1_ok r && art43_n2_ok r && art43_n5_ok r

/-- Information in the SNS satisfies n.º 1 whatever the attachment says. -/
theorem art43_n1_sns_suffices (r : Art43Request) (h : r.medicalInfoInSNS = true) : art43_n1_ok r = true := by
  simp [art43_n1_ok, h]

/-! ## Arts. 46 and 47: medical information -/

/-- Source: DL 360/1997 [corpo] art. 46 n.º 1 (vigor 2024-04-01). Supporting reports and diagnostic aids must have
been produced less than two years before the date of the request. -/
def art46_n1_recent (examDate requestDate : Date) : Bool := decide (requestDate < addYears examDate 2)

/-- Source: DL 360/1997 [corpo] art. 46 n.º 1 (vigor 2024-04-01). Medical information identifies the doctor legibly, is
up to date and instructed with reports and diagnostic aids all less than two years old. -/
def art46_n1_ok (doctorLegible upToDate : Bool) (requestDate : Date) (supportingDates : List Date) : Bool :=
  doctorLegible && upToDate && supportingDates.all (fun d => art46_n1_recent d requestDate)

/-- Source: DL 360/1997 [corpo] art. 46 n.º 3 (vigor 2024-04-01). If the beneficiary is in a situation of art. 10.º-A
or 10.º-B, the need for a home or video-call exam must be stated in the medical information. -/
def art46_n3_ok (inArt10A10B needStated : Bool) : Bool := !inArt10A10B || needStated

/-- Source: DL 360/1997 [corpo] art. 47 n.º 1 (vigor 2024-04-01). In an ex officio verification the beneficiary is
told to bring medical information and diagnostic aids/specialist reports made less than two years before. -/
def art47_n1_recent (examDate convocationDate : Date) : Bool := decide (convocationDate < addYears examDate 2)

/-- The basis on which a case is analysed. -/
inductive AnalysisBasis | presented | systemOnly
  deriving DecidableEq, Repr

/-- Source: DL 360/1997 [corpo] art. 47 n.º 2 (vigor 2024-04-01). If the beneficiary presents no medical information or
diagnostic aids, the case is analysed with what is available in the health information system. -/
def art47_n2_basis (presentedInfo : Bool) : AnalysisBasis := if presentedInfo then .presented else .systemOnly

/-- A document dated exactly two years before the request is no longer recent ("menos de dois anos"). -/
theorem art46_two_years_exact_not_recent :
    art46_n1_recent ⟨2022, 5, 10⟩ ⟨2024, 5, 10⟩ = false := by decide

/-- One day earlier it is still recent. -/
theorem art46_day_before_recent :
    art46_n1_recent ⟨2022, 5, 10⟩ ⟨2024, 5, 9⟩ = true := by decide

/-! ## Arts. 50 and 57: commission deliberations -/

/-- A deliberation counted by votes of the doctors on the commission. -/
structure Votes where
  members : Nat
  inFavour : Nat
  against : Nat
  deriving Repr

/-- More than half of the members voted a given way. -/
def hasMajority (members n : Nat) : Bool := decide (members < 2 * n)

/-- Source: DL 360/1997 [corpo] art. 50 n.º 1 (vigor 2024-04-01). A deliberation is by majority of the votes of the
doctors composing the commission, grounded, with the authors clearly identified. -/
def art50_n1_valid (v : Votes) (grounded authorsIdentified : Bool) : Bool :=
  (hasMajority v.members v.inFavour || hasMajority v.members v.against) && grounded && authorsIdentified

/-- Source: DL 360/1997 [corpo] art. 50 n.º 2 (vigor 2024-04-01). The deliberation is recorded in the social security
information system stating the nature of the incapacity/deficiency/dependence and the date from which it is recognised. -/
def art50_n2_recordOk (recorded natureStated effectiveDateStated : Bool) : Bool :=
  recorded && natureStated && effectiveDateStated

/-- Result of a vote that may need a tie-break. -/
inductive Outcome | favourable | unfavourable | noDecision
  deriving DecidableEq, Repr

/-- The majority result before any tie-break. -/
def majorityOutcome (v : Votes) : Outcome :=
  if hasMajority v.members v.inFavour then .favourable
  else if hasMajority v.members v.against then .unfavourable
  else .noDecision

/-- Source: DL 360/1997 [corpo] art. 50 n.º 3 (vigor 2024-04-01). In a tie in the appeal commission the sense of the
rapporteur's expert medical report decides. `reportFavourable` is that sense. -/
def art50_n3_appealOutcome (v : Votes) (reportFavourable : Bool) : Outcome :=
  if v.inFavour = v.against then (if reportFavourable then .favourable else .unfavourable) else majorityOutcome v

/-- Source: DL 360/1997 [corpo] art. 57 n.º 5 (vigor 2024-04-01). For applicants resident abroad the exam rule of
art. 53 n.º 5 applies: the applicant is convoked only if the request expressly asks for it. -/
def art57_n5_convoked (residentAbroad requestedExpressly : Bool) : Bool := !residentAbroad || requestedExpressly

/-- Source: DL 360/1997 [corpo] art. 57 n.º 6 (vigor 2024-04-01). Deliberation by majority of the votes of the
doctors composing the commission, grounded, authors identified (same rule as art. 50 n.º 1). -/
def art57_n6_valid (v : Votes) (grounded authorsIdentified : Bool) : Bool := art50_n1_valid v grounded authorsIdentified

/-- Source: DL 360/1997 [corpo] art. 57 n.º 7 (vigor 2024-04-01). Registration of the deliberation, with nature of the
incapacity and effective date (same rule as art. 50 n.º 2). -/
def art57_n7_recordOk (recorded natureStated effectiveDateStated : Bool) : Bool :=
  art50_n2_recordOk recorded natureStated effectiveDateStated

/-- Source: DL 360/1997 [corpo] art. 57 n.º 8 (vigor 2024-04-01). When a verification commission has only two members
and they tie, and the means of art. 55 n.º 3 are exhausted, the sense of the rapporteur's report decides. -/
def art57_n8_outcome (v : Votes) (reportFavourable meansExhausted : Bool) : Outcome :=
  if v.members = 2 ∧ v.inFavour = v.against ∧ meansExhausted then
    (if reportFavourable then .favourable else .unfavourable)
  else majorityOutcome v

/-- Source: DL 360/1997 [corpo] art. 57 n.º 2 (vigor 2024-04-01). The commission may promote a direct medical exam
when it or the elements are necessary for full clarification of the clinical situation. -/
def art57_n2_mayPromoteExam (necessaryForClarification : Bool) : Bool := necessaryForClarification

/-- When the votes cannot exceed the members, both sides cannot have a majority. -/
theorem majority_exclusive (members a b : Nat) (h : a + b ≤ members) :
    ¬ (hasMajority members a = true ∧ hasMajority members b = true) := by
  simp [hasMajority]
  omega

/-- With two members, a majority needs both votes. -/
theorem two_members_majority_is_unanimity (n : Nat) : hasMajority 2 n = true ↔ 2 ≤ n := by
  simp [hasMajority]
  omega

/-- A tie with all members voting is only possible with an even number of members. -/
theorem tie_needs_even_members (v : Votes) (hall : v.inFavour + v.against = v.members)
    (htie : v.inFavour = v.against) : v.members % 2 = 0 := by
  omega

/-- In the art. 57 n.º 8 rule, a 1-1 tie of a two-member commission is decided by the report; without the exhaustion
condition there is no decision. -/
theorem art57_n8_two_member_tie :
    art57_n8_outcome ⟨2, 1, 1⟩ true true = .favourable ∧ art57_n8_outcome ⟨2, 1, 1⟩ true false = .noDecision := by
  decide

/-- In the verification commission (art. 57 n.º 8) a 2-2 tie of a four-member commission has no tie-break, while the
appeal commission (art. 50 n.º 3) resolves it whatever its size. -/
theorem tie_rules_differ :
    art57_n8_outcome ⟨4, 2, 2⟩ true true = .noDecision ∧ art50_n3_appealOutcome ⟨4, 2, 2⟩ true = .favourable := by
  decide

/-! ## Arts. 53, 55, 58: convocation and deadlines of the medical phase -/

/-- Means of convocation listed in art. 53 n.º 2. -/
inductive Channel
  | electronicNotification | sms | registeredEmail | inPerson
  | other (providedByLaw : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 360/1997 [corpo] art. 53 n.º 2 (vigor 2024-04-01). Convocation is by electronic notification, SMS to the
registered number, registered email, in person or any other means provided by law. -/
def art53_n2_channelOk : Channel → Bool
  | .other p => p
  | _ => true

/-- Source: DL 360/1997 [corpo] art. 53 n.º 2 (vigor 2024-04-01). At least two working days' notice before the exam,
by a permitted channel. -/
def art53_n2_convocationOk (noticeWorkingDays : Nat) (c : Channel) : Bool :=
  decide (2 ≤ noticeWorkingDays) && art53_n2_channelOk c

/-- Source: DL 360/1997 [corpo] art. 53 n.º 5 (vigor 2024-04-01). A requester resident abroad is convoked for the
exam by the rapporteur only if he expressly asked for it when filing. -/
def art53_n5_convoked (residentAbroad requestedExpressly : Bool) : Bool := !residentAbroad || requestedExpressly

/-- Source: DL 360/1997 [corpo] art. 55 n.º 1, 3, 4 (vigor 2024-04-01). The rapporteur finishes the report within 5
working days of the exam (or of the adviser's opinion dispensing the exam), or of the return for improvement (n.º 3);
if impossible, a justified request extends it by an equal period (n.º 4), i.e. to 10 working days. -/
def art55_limit (extensionJustifiedAndRequested : Bool) : Nat := if extensionJustifiedAndRequested then 10 else 5

/-- Source: DL 360/1997 [corpo] art. 55 n.º 1, 3, 4 (vigor 2024-04-01). The report is on time. -/
def art55_onTime (workingDaysElapsed : Nat) (extensionJustifiedAndRequested : Bool) : Bool :=
  decide (workingDaysElapsed ≤ art55_limit extensionJustifiedAndRequested)

/-- Source: DL 360/1997 [corpo] art. 55 n.º 3 (vigor 2024-04-01). The commission returns an ungrounded report at once
with reasons (`returned`), and the rapporteur must improve it within 5 working days. -/
def art55_n3_improvementOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 5)

/-- Source: DL 360/1997 [corpo] art. 58 n.º 1 (vigor 2024-04-01). The verification commission deliberates within 5
working days counted from the direct exam when one takes place, otherwise from availability of the clinical report.
Days are working-day ordinals. -/
def art58_deadline (reportDay : Nat) (directExamDay : Option Nat) : Nat := directExamDay.getD reportDay + 5

/-- Source: DL 360/1997 [corpo] art. 58 n.º 1 (vigor 2024-04-01). The deliberation is on time. -/
def art58_onTime (reportDay : Nat) (directExamDay : Option Nat) (deliberationDay : Nat) : Bool :=
  decide (deliberationDay ≤ art58_deadline reportDay directExamDay)

/-- A one-time extension doubles the rapporteur's time, no more. -/
theorem art55_extension_doubles : art55_limit true = 2 * art55_limit false := by decide

/-- A report finished in 6 working days is late without an extension and on time with one. -/
theorem art55_six_days : art55_onTime 6 false = false ∧ art55_onTime 6 true = true := by decide

/-- A direct exam, when held, moves the deadline of art. 58 forward by its own date. -/
theorem art58_exam_moves_deadline (r e : Nat) : art58_deadline r (some e) = e + 5 := by
  simp [art58_deadline]

/-! ## Arts. 60, 62: appeal -/

/-- Source: DL 360/1997 [corpo] art. 60 n.º 1 (vigor 2024-04-01). A beneficiary who disagrees with the verification
commission's deliberation may ask for an appeal commission within 10 working days of being notified. -/
def art60_n1_appealOk (disagrees : Bool) (workingDaysSinceNotice : Nat) : Bool :=
  disagrees && decide (workingDaysSinceNotice ≤ 10)

/-- Source: DL 360/1997 [corpo] art. 62 n.º 2 (vigor 2024-04-01). One postponement only, up to 5 working days, and only
for the justified absence of the interested party's medical representative (when there is one). -/
def art62_n2_postponementOk (alreadyPostponed representativeAbsenceJustified : Bool) (days : Nat) : Bool :=
  !alreadyPostponed && representativeAbsenceJustified && decide (days ≤ 5)

/-- Source: DL 360/1997 [corpo] art. 62 n.º 1 (vigor 2024-04-01). The appeal commission meets, with the exam, within
10 working days of the appeal, plus any permitted postponement (n.º 2). -/
def art62_n1_meetingOnTime (workingDaysSinceAppeal : Nat) (postponementDays : Nat) (postponementOk : Bool) : Bool :=
  decide (workingDaysSinceAppeal ≤ 10 + (if postponementOk then postponementDays else 0))

/-- Source: DL 360/1997 [corpo] art. 62 n.º 3 (vigor 2024-04-01). The appeal commission deliberates on the day of the
exam, on the basis of the file analysed by the verification commission. -/
def art62_n3_deliberationOnTime (daysAfterExam : Nat) : Bool := decide (daysAfterExam = 0)

/-- The latest the appeal commission can meet is 15 working days after the appeal. -/
theorem art62_max_meeting (w d : Nat) (ok : Bool)
    (hd : art62_n2_postponementOk false true d = true) (h : art62_n1_meetingOnTime w d ok = true) :
    w ≤ 15 := by
  simp [art62_n2_postponementOk] at hd
  simp [art62_n1_meetingOnTime] at h
  split at h <;> omega

/-! ## Arts. 64, 65: renewed requests -/

/-- Source: DL 360/1997 [corpo] art. 64 n.º 1, 2 (vigor 2024-04-01). After a refusal, a new request may be filed only
after six months from the deliberation date; in the non-appearance case (n.º 2) the six months run from the day of
the missed exam. -/
def art64_waitStart (deliberationDate absenceDate : Date) (nonAppearance : Bool) : Date :=
  if nonAppearance then absenceDate else deliberationDate

/-- Source: DL 360/1997 [corpo] art. 64 n.º 1, 2, 3 (vigor 2024-04-01). A new request is admissible after the six
months, or at any time with a duly grounded special worsening of health brought to the information. -/
def art64_newRequestAllowed (deliberationDate absenceDate : Date) (nonAppearance : Bool) (today : Date)
    (specialWorseningGrounded : Bool) : Bool :=
  specialWorseningGrounded || decide (addMonths (art64_waitStart deliberationDate absenceDate nonAppearance) 6 < today)

/-- Source: DL 360/1997 [corpo] art. 65 n.º 1 (vigor 2024-04-01). A worsening request meets the requirements of the
decree-law, with the forms filled in and the corresponding medical information. -/
def art65_n1_ok (meetsRequirements formsFilled medicalInfoAttached : Bool) : Bool :=
  meetsRequirements && formsFilled && medicalInfoAttached

/-- Source: DL 360/1997 [corpo] art. 65 n.º 2 (vigor 2024-04-01). If the medical information does not prove the
worsening, the rapporteur must comment on the ground invoked within 10 days. -/
def art65_n2_commentOnTime (infoProvesWorsening : Bool) (daysElapsed : Nat) : Bool :=
  infoProvesWorsening || decide (daysElapsed ≤ 10)

/-- Special worsening lifts the six-month wait on the very next day. -/
theorem art64_worsening_overrides (d a t : Date) (n : Bool) :
    art64_newRequestAllowed d a n t true = true := by
  simp [art64_newRequestAllowed]

/-- Six months from 31 August 2024 ends on 28 February 2025 (day clamped): filing on that day is still barred, the
next day is allowed. -/
theorem art64_clamped_month_end :
    art64_newRequestAllowed ⟨2024, 8, 31⟩ ⟨2024, 8, 31⟩ false ⟨2025, 2, 28⟩ false = false ∧
    art64_newRequestAllowed ⟨2024, 8, 31⟩ ⟨2024, 8, 31⟩ false ⟨2025, 3, 1⟩ false = true := by decide

/-- For a missed exam the wait runs from the absence, not from the deliberation. -/
theorem art64_absence_start (d a : Date) : art64_waitStart d a true = a := by
  simp [art64_waitStart]

/-! ## Art. 66: absences -/

/-- Reasons for a justified absence (art. 66 n.º 2). -/
inductive AbsenceReason
  | cannotTravel          -- a) incapacidade física de se deslocar
  | detainedOrHospitalised -- b) internamento / detenção com impossibilidade de sair
  | otherJustImpediment   -- c)
  deriving DecidableEq, Repr

/-- Evidence presented for an absence. -/
structure AbsenceProof where
  reason : AbsenceReason
  authenticatedMedicalDeclaration : Bool  -- states the motive and foreseeable end date (n.º 3)
  authenticatedEstablishmentDeclaration : Bool  -- n.º 4
  suitableDocument : Bool  -- c)
  deriving Repr

/-- Source: DL 360/1997 [corpo] art. 66 n.º 2, 3, 4 (vigor 2024-04-01). The absence is justified in a case of n.º 2,
proved as n.ºs 3 and 4 require (a: authenticated medical declaration; b: authenticated declaration of the
establishment; c: any suitable document). -/
def art66_justified (p : AbsenceProof) : Bool :=
  match p.reason with
  | .cannotTravel => p.authenticatedMedicalDeclaration
  | .detainedOrHospitalised => p.authenticatedEstablishmentDeclaration
  | .otherJustImpediment => p.suitableDocument

/-- Source: DL 360/1997 [corpo] art. 66 n.º 1 (vigor 2024-04-01). A duly convoked person who does not appear is
unjustified unless, within five working days after, he justifies the absence and the justification is acceptable
(n.º 2). `proof = none` means no justification given. -/
def art66_unjustifiedAbsence (convoked appeared : Bool) (proof : Option AbsenceProof)
    (workingDaysToJustify : Nat) : Bool :=
  convoked && !appeared &&
    (match proof with
     | none => true
     | some p => !(decide (workingDaysToJustify ≤ 5) && art66_justified p))

/-- Source: DL 360/1997 [corpo] art. 66 n.º 7 (vigor 2024-04-01). Only one justified postponement is allowed. -/
def art66_n7_postponementAllowed (previousJustifiedPostponements : Nat) : Bool :=
  decide (previousJustifiedPostponements = 0)

/-- Where the exam is held. -/
inductive ExamPlace | atServiceSite | atResidence | atInstitution
  deriving DecidableEq, Repr

/-- Source: DL 360/1997 [corpo] art. 66 n.º 5 (vigor 2024-04-01). With the impediment proved, the exam may be at the
interested party's home or, for permanent incapacity of an inpatient, at the establishment where he is held. -/
def art66_n5_place (impedimentProved permanentIncapacityCheck internedInInstitution : Bool) : ExamPlace :=
  if impedimentProved then
    (if permanentIncapacityCheck && internedInInstitution then .atInstitution else .atResidence)
  else .atServiceSite

/-- Justification after the fifth working day makes a no-show unjustified, even when the reason is valid. -/
theorem art66_late_justification_fails (p : AbsenceProof) (w : Nat) (h : 5 < w) :
    art66_unjustifiedAbsence true false (some p) w = true := by
  have : ¬ w ≤ 5 := by omega
  simp [art66_unjustifiedAbsence, this]

/-- A no-show with no justification at all is unjustified. -/
theorem art66_no_proof_unjustified :
    art66_unjustifiedAbsence true false none 0 = true := by decide

/-- A timely, well-proved absence is not unjustified. -/
theorem art66_timely_proved_ok :
    art66_unjustifiedAbsence true false
      (some ⟨.cannotTravel, true, false, false⟩) 3 = false := by decide

/-! ## Art. 70: records -/

/-- Source: DL 360/1997 [corpo] art. 70 n.º 6 (vigor 2024-04-01). The beneficiary must keep the documents presented for
five years from the commission's deliberation (through the anniversary day, CC art. 279 c)). -/
def art70_n6_mustKeep (deliberationDate today : Date) : Bool := decide (today ≤ addYears deliberationDate 5)

/-- Source: DL 360/1997 [corpo] art. 70 n.º 4 (vigor 2024-04-01). Medical information and diagnostic aids not already
electronic are scanned and attached to the file, when they justify the medical acts. -/
def art70_n4_mustDigitize (electronic justifiesActs : Bool) : Bool := !electronic && justifiesActs

/-- The duty to keep documents is over the day after the fifth anniversary. -/
theorem art70_keep_ends : art70_n6_mustKeep ⟨2020, 3, 15⟩ ⟨2025, 3, 15⟩ = true ∧
    art70_n6_mustKeep ⟨2020, 3, 15⟩ ⟨2025, 3, 16⟩ = false := by decide

/-! ## Art. 76: accumulation -/

/-- A medical expert's other post. -/
structure Art76Case where
  worksInSNS : Bool               -- also works in an SNS establishment or service
  generalRegimeAllows : Bool      -- art. 76 n.º 1: the general regime on incompatibilities and accumulations
  exclusiveDedication : Bool
  weeklyHours : Nat
  schedulesCoincide : Bool        -- total or partial coincidence of schedules
  deriving Repr

/-- Source: DL 360/1997 [corpo] art. 76 n.º 1, 2, 3 (vigor 1900-01-01). Accumulation with SNS functions is incompatible
unless cumulatively (a) not in exclusive dedication, (b) weekly hours do not exceed 35, (c) schedules do not
coincide at all; accumulation with other health establishments follows the general regime. -/
def art76_accumulationAllowed (c : Art76Case) : Bool :=
  if c.worksInSNS then
    !c.exclusiveDedication && decide (c.weeklyHours ≤ 35) && !c.schedulesCoincide
  else c.generalRegimeAllows

/-- The SNS exception fails when any of the three conditions fails. -/
theorem art76_sns_needs_all (c : Art76Case) (h : c.worksInSNS = true) (ok : art76_accumulationAllowed c = true) :
    c.exclusiveDedication = false ∧ c.weeklyHours ≤ 35 ∧ c.schedulesCoincide = false := by
  simp [art76_accumulationAllowed, h] at ok
  exact ⟨ok.1.1, ok.1.2, ok.2⟩

/-! ## Art. 79: contra-ordenação -/

/-- Subject of a false declaration. -/
inductive FalseDeclaration
  | economicInsufficiency  -- art. 23
  | initiativeCauses       -- causes that determined the verification of art. 42
  | other
  deriving DecidableEq, Repr

/-- Source: DL 360/1997 [corpo] art. 79 (vigor 1900-01-01). False declarations by beneficiaries on economic
insufficiency (art. 23) or on the causes of the initiative of verification (art. 42) are contra-ordenações. -/
def art79_isContraOrdenacao : FalseDeclaration → Bool
  | .economicInsufficiency | .initiativeCauses => true
  | .other => false

/-- Minimum coima in escudos (`50000$00`). -/
def art79_coimaMinEscudos : Nat := 50000
/-- Maximum coima in escudos (`100000$00`). -/
def art79_coimaMaxEscudos : Nat := 100000

/-- Source: DL 360/1997 [corpo] art. 79 (vigor 1900-01-01). A coima for such a contra-ordenação lies between 50 000$00
and 100 000$00 (in escudos); the article does not state different frames per kind or per degree of fault. -/
def art79_coimaAdmissible (k : FalseDeclaration) (amountEscudos : Nat) : Bool :=
  art79_isContraOrdenacao k && decide (art79_coimaMinEscudos ≤ amountEscudos ∧ amountEscudos ≤ art79_coimaMaxEscudos)

/-- The frame is non-empty and the bounds themselves are admissible. -/
theorem art79_bounds_admissible :
    art79_coimaAdmissible .economicInsufficiency 50000 = true ∧
    art79_coimaAdmissible .initiativeCauses 100000 = true ∧
    art79_coimaAdmissible .initiativeCauses 49999 = false ∧
    art79_coimaAdmissible .economicInsufficiency 100001 = false := by decide

end Law.Acts.DL_360_1997.P001
