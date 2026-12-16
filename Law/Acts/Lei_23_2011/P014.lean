import Law.Common

/-!
# Lei 23/2011 (Estatuto dos Funcionários Parlamentares, anexo), batch 014

## Articles formalized
art. 70 (communication of justified absences: five working days in advance when foreseeable, as soon as possible
otherwise, validity limited to the absences communicated), 71 (proof: the service demands it within five working
days; accepted means of proof of illness; the AR doctor's opinion prevails; absences become unjustified on breach or
unjustified opposition), 72 (illness verification: request within 24 h, exam within the following 72 h, doctor's
written report within 24 h), 73 (effects of justified absences: no loss of rights, except CGA / social-security
illness regime, suspension of a fixed-term contract after one month, campaign absences paid up to one third of the
campaign with 48 h notice for whole days), 75 (absences and holidays: substitution of unpaid absences by holiday days
1:1 keeping 20 working days, or the proportion in the admission year; not for alínea l)), 79 (unpaid leave: 60-day
request notice, refusal grounds, long leave ≥ 180 days, international-organisation leave ≤ 1 / ≤ 2 years, spouse
leave > 90 days or indefinite), 81 (paid leave for a sick child: up to 90 days, conditions, once), 83 (end of the
employment relation at 70), 85 (fixed-term contracts: caducity cases, 7 / 30 / 60-day notice, pay in lieu,
compensation of 2 days per month, or 3 / 2 days per month), 86 (caducity at old-age retirement or 70, 30 days after
both parties know of the retirement), 87 (worker's notice of 30 / 15 days, indemnity for the missing notice),
98 (transition list within 60 days of entry into force, retroactive effects, prior service counted),
100 (definition of funcionário parlamentar estudante; 30-day regulation deadline).

Triaged: art. 89 (`superseded`: regulation to be approved within 30 days, applying to the 2011 appraisal).

## Modelling choices and readings
* "Dias úteis" (arts. 70, 71, 75) are counted on an abstract working-day index (`Nat`); the statute's calendar of
  working days is not in the text. Hours (arts. 72, 73 n.º 5) are counted as `Nat` hours.
* Durations in months (arts. 85, 87) are month counts; "um ano"/"dois anos" in art. 79 n.º 6 are 365 / 730 days, a
  modelling choice (the text gives years).
* Judgement inputs ("logo que possível", "motivo atendível", "prejuízo sério", "formação adequada") are `Bool`.
* Entry into force of Lei 23/2011: decreto art. 3 says "no dia seguinte ao da sua publicação"; the DB header gives
  publication 2011-05-20, so 2011-05-21 (`entryIntoForce`). The annex (Estatuto) is taken to enter into force with
  the law.
* Art. 73 n.º 5 "um terço do período de duração da campanha" is encoded without rounding: `3 * paidDays ≤ campaign`.

## Notes (not findings)
* Art. 71 n.º 5 makes the absences unjustified on "incumprimento das obrigações previstas … nos n.os 1 e 2 deste
  artigo"; n.º 1 is an obligation of the service (to demand proof), not of the worker. Read literally, the service's
  own delay would make the worker's absences unjustified (`n71_literal_service_fault_penalises_worker`). The
  sensible reading (the worker's duty to give the proof demanded under n.os 1 and 2) is the one used in
  `absenceUnjustified`; the two differ exactly when the service is late (`n71_readings_differ`). Drafting slip,
  copied from the Código do Trabalho pattern; recorded as a note.
* Art. 85 n.º 3 brackets "até seis meses, de seis meses até dois anos" both contain a contract of exactly six
  months (7 or 30 days' notice): `n85_six_months_overlap`. Encoded with "até" inclusive (7 days). Art. 87 n.º 1 uses
  a clean split ("igual ou superior a seis meses").
* Art. 85: an uncertain-term contract ending under n.º 3 earns 2 days per month (n.º 5), while a certain-term
  contract of up to six months earns 3 days (n.º 6): `n85_certain_short_beats_uncertain`. A policy choice, not an
  error.
* Art. 75 n.º 3 excludes absences of alínea l) (taken on account of holidays) from n.º 2; such absences never cause
  loss of pay, so the exclusion is redundant but harmless.
* Art. 81 n.º 1 "menor de 12 anos ou maior de 12 anos com deficiência", read with strict ages, leaves out a child
  of exactly 12 (`n81_age_12_gap`). Usual legal usage reads "maior de 12" as "12 completed", which closes the gap;
  recorded as a note.
* Arts. 83 n.º 2 and 86 n.º 1 fix the same 70-year limit (`age_limit_consistent`).
* Art. 79 n.º 9 keeps the 1997 Conselho de Administração criteria until a new deliberation; those criteria are not
  in the DB and are not encoded.

## Findings
None.

## Left out
Art. 71 n.º 3 (who may inspect), art. 72 n.º 2 (reference to the protection regime), art. 73 n.os 2-3 content of
the CGA / social-security regimes, art. 79 n.os 1-2 (discretionary grant, criteria by the Conselho de
Administração), art. 79 n.º 8 (proof documents), art. 85 n.º 1 (reference to the Estatuto Disciplinar), art. 86 n.º 1
incompatibility regimes, art. 98 n.os 1-2 (contents and publicity of the list), art. 100 n.º 2 (content of the
regulation; art. 88 n.º 2 d)).
-/

namespace Law.Acts.Lei_23_2011.P014

open Law

/-- Lei 23/2011 published 2011-05-20 (DR n.º 98/2011); decreto art. 3: in force the following day. -/
def entryIntoForce : Date := ⟨2011, 5, 21⟩

/-! ## Art. 70 — communication of justified absences -/

/-- Source: Lei 23/2011 [anexo] art. 70 n.º 1 (vigor 1900-01-01). Minimum advance notice (working days) for a
foreseeable justified absence, to HR and to the hierarchical superior. -/
def foreseeableNoticeWorkingDays : Nat := 5

/-- Source: Lei 23/2011 [anexo] art. 70 n.os 1-3 (vigor 1900-01-01). Whether a justified absence on working day
`absenceDay` is duly communicated: foreseeable → communication to both HR and the superior at least five working
days before; unforeseeable → "logo que possível" (judgement input). n.º 3: the communication covers only the
absences it lists (`coveredByCommunication`). -/
def communicationOk (foreseeable : Bool) (toHR toSuperior : Bool) (commDay absenceDay : Nat)
    (asSoonAsPossible : Bool) (coveredByCommunication : Bool) : Bool :=
  coveredByCommunication &&
    (if foreseeable then toHR && toSuperior && commDay + foreseeableNoticeWorkingDays ≤ absenceDay
     else asSoonAsPossible)

/-- A foreseeable absence communicated four working days ahead is not duly communicated. -/
theorem n70_four_days_too_late (d : Nat) :
    communicationOk true true true d (d + 4) true true = false := by
  simp [communicationOk, foreseeableNoticeWorkingDays]

/-! ## Art. 71 — proof of the justified absence -/

/-- Source: Lei 23/2011 [anexo] art. 71 n.º 1 (vigor 2026-01-01). The HR service must demand proof within the five
working days following the communication. -/
def proofDemandInTime (commDay demandDay : Nat) : Bool :=
  commDay ≤ demandDay && demandDay ≤ commDay + 5

/-- Means of proving illness (art. 71 n.º 2). -/
inductive IllnessProof
  | hospital | healthCentreDeclaration | selfDeclaration | medicalDeclaration | other
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 71 n.º 2 (vigor 2026-01-01). Accepted proof of illness under art. 67 n.º 2 d):
hospital, health-centre declaration, self-declaration "nos termos previstos na lei" (legal conditions as an input),
or medical declaration. -/
def illnessProofAccepted (p : IllnessProof) (selfDeclWithinLegalTerms : Bool) : Bool :=
  match p with
  | .hospital | .healthCentreDeclaration | .medicalDeclaration => true
  | .selfDeclaration => selfDeclWithinLegalTerms
  | .other => false

/-- Source: Lei 23/2011 [anexo] art. 71 n.º 4 (vigor 2026-01-01). On disagreement between the n.º 2 proof and the
opinion of the doctor designated by the AR, the doctor prevails: the illness is held proved iff the doctor says so
(when there is an opinion). -/
def illnessHeldProved (proofSaysIll : Bool) (doctorOpinion : Option Bool) : Bool :=
  match doctorOpinion with
  | some v => v
  | none => proofSaysIll

/-- Source: Lei 23/2011 [anexo] art. 71 n.º 5 (vigor 2026-01-01). The absences are unjustified when the worker breaches
the art. 70 communication duty or the duty to give the proof demanded under n.os 1-2, or opposes inspection
(n.os 3-4) without a valid reason. Sensible reading: only the worker's duties count. -/
def absenceUnjustified (communicationOk proofGiven opposedInspection validReason : Bool) : Bool :=
  !communicationOk || !proofGiven || (opposedInspection && !validReason)

/-- Literal reading of art. 71 n.º 5: breach of "as obrigações previstas … nos n.os 1 e 2" includes the service's
own n.º 1 duty to demand proof in time. -/
def absenceUnjustifiedLiteral (communicationOk serviceDemandInTime proofGiven opposedInspection validReason : Bool) :
    Bool :=
  !communicationOk || !serviceDemandInTime || !proofGiven || (opposedInspection && !validReason)

/-- Read literally, a late demand by the service turns a fully compliant worker's absence into an unjustified one. -/
theorem n71_literal_service_fault_penalises_worker :
    absenceUnjustifiedLiteral true (proofDemandInTime 0 6) true false false = true ∧
    absenceUnjustified true true false false = false := by decide

/-- The two readings differ exactly when the service is late. -/
theorem n71_readings_differ (c s p o r : Bool) :
    absenceUnjustifiedLiteral c s p o r ≠ absenceUnjustified c p o r ↔
      (s = false ∧ absenceUnjustified c p o r = false) := by
  cases c <;> cases s <;> cases p <;> cases o <;> cases r <;> decide

/-! ## Art. 72 — illness verification (hours) -/

/-- Source: Lei 23/2011 [anexo] art. 72 n.os 1 and 3 (vigor 1900-01-01). Timeline in hours from the communication of
illness: HR requests verification within 24 h; an exam convened by the designated doctor takes place within the 72 h
following the convocation; the verifying doctor reports in writing (e-mail or fax) within 24 h after verification. -/
def verificationTimelineOk (illnessComm request convocation exam verification report : Nat)
    (writtenByEmailOrFax : Bool) : Bool :=
  illnessComm ≤ request && request ≤ illnessComm + 24 &&
  convocation ≤ exam && exam ≤ convocation + 72 &&
  verification ≤ report && report ≤ verification + 24 && writtenByEmailOrFax

/-! ## Art. 73 — effects of justified absences -/

/-- Protection regime of the parliamentary worker (art. 73 n.os 2-3). -/
inductive Regime | cga | socialSecurity
  deriving DecidableEq, Repr

/-- What happens to pay for a justified absence. -/
inductive PayEffect
  | keepsPay            -- n.º 1: no loss of rights
  | cgaRules            -- n.º 2: the rules previously applicable to CGA subscribers
  | socialBenefit       -- n.º 3: loses pay, receives the substitute social-security benefit
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 73 n.os 1-3 (vigor 1900-01-01). Pay effect of a justified absence: illness
absences follow the CGA rules or (social security) lose pay against a substitute benefit; every other justified
absence keeps all rights (campaign absences: see `campaignPaidOk`). -/
def payEffect (illness : Bool) (r : Regime) : PayEffect :=
  if illness then
    match r with
    | .cga => .cgaRules
    | .socialSecurity => .socialBenefit
  else .keepsPay

/-- Source: Lei 23/2011 [anexo] art. 73 n.º 4 (vigor 1900-01-01). A fixed-term worker whose art. 67 n.º 2 d)
impediment lasts, actually or foreseeably, beyond one month falls under the suspension regime for prolonged
impediment. `daysImpeded` vs `oneMonthDays` (length of the month counted, an input). -/
def fixedTermSuspension (fixedTerm alineaD : Bool) (daysImpeded oneMonthDays : Nat) (foreseeablyBeyond : Bool) :
    Bool :=
  fixedTerm && alineaD && (oneMonthDays < daysImpeded || foreseeablyBeyond)

/-- Source: Lei 23/2011 [anexo] art. 73 n.º 5 (vigor 1900-01-01). Campaign absences (art. 67 n.º 2 n)): paid days at
most one third of the campaign; whole-day absences need 48 hours' prior notice. -/
def campaignPaidOk (campaignDays paidDays : Nat) : Bool := 3 * paidDays ≤ campaignDays

/-- Source: Lei 23/2011 [anexo] art. 73 n.º 5 (vigor 1900-01-01). A whole-day campaign absence requires notice of at
least 48 hours. -/
def campaignWholeDayOk (noticeHours : Nat) : Bool := 48 ≤ noticeHours

/-- In a 12-day campaign at most 4 days are paid. -/
theorem n73_campaign_12 : campaignPaidOk 12 4 = true ∧ campaignPaidOk 12 5 = false := by decide

/-! ## Art. 75 — absences and holidays -/

/-- Source: Lei 23/2011 [anexo] art. 75 n.º 2 (vigor 1900-01-01). Holiday days that must be actually enjoyed: 20
working days, or the corresponding proportion in the admission year (given as an input). -/
def protectedHolidays (admissionYear : Bool) (proportionalMinimum : Nat) : Nat :=
  if admissionYear then proportionalMinimum else 20

/-- Source: Lei 23/2011 [anexo] art. 75 n.os 1-3 (vigor 1900-01-01). Whether `k` days of absence can be replaced by
`k` holiday days (1:1): only absences with loss of pay, on the worker's express request, not alínea l) absences, and
only while the protected holidays remain. -/
def substitutionAllowed (lossOfPay requested alineaL : Bool) (holidayEntitlement k : Nat)
    (admissionYear : Bool) (proportionalMinimum : Nat) : Bool :=
  lossOfPay && requested && !alineaL &&
    k + protectedHolidays admissionYear proportionalMinimum ≤ holidayEntitlement

/-- Substitution is monotone: if `k` days can be substituted, so can any fewer. -/
theorem n75_monotone (lp rq l : Bool) (e k j : Nat) (ay : Bool) (pm : Nat) (h : j ≤ k)
    (hk : substitutionAllowed lp rq l e k ay pm = true) : substitutionAllowed lp rq l e j ay pm = true := by
  simp only [substitutionAllowed, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨hk.1, by omega⟩

/-- With the 22-day entitlement outside the admission year, at most 2 days can be substituted. -/
theorem n75_max_with_22 (k : Nat) :
    substitutionAllowed true true false 22 k false 0 = true ↔ k ≤ 2 := by
  simp [substitutionAllowed, protectedHolidays]

/-! ## Art. 79 — unpaid leave -/

/-- Source: Lei 23/2011 [anexo] art. 79 n.º 5 (vigor 1900-01-01). Long leave: 180 days or more. -/
def isLongLeave (days : Nat) : Bool := 180 ≤ days

/-- Source: Lei 23/2011 [anexo] art. 79 n.º 3 (vigor 1900-01-01). Request for long training leave filed at least 60
days before the start. -/
def trainingLeaveNoticeOk (requestDay startDay : Nat) : Bool := requestDay + 60 ≤ startDay

/-- Source: Lei 23/2011 [anexo] art. 79 n.º 4 (vigor 1900-01-01). Grounds on which the long training leave may be
refused: a) adequate training or leave for the same purpose in the last 24 months; b) AR seniority under five years;
c) request filed late; d) dirigentes, or assessores parlamentares who cannot be replaced without serious harm. -/
def trainingLeaveMayBeRefused (trainingInLast24Months : Bool) (seniorityYears : Nat) (requestDay startDay : Nat)
    (dirigente assessorParlamentar seriousHarmIfReplaced : Bool) : Bool :=
  trainingInLast24Months || seniorityYears < 5 || !trainingLeaveNoticeOk requestDay startDay ||
    dirigente || (assessorParlamentar && seriousHarmIfReplaced)

/-- International-organisation leave modality (art. 79 n.º 6). -/
inductive IntlLeave | precarious | inEstablishment
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 79 n.º 6 (vigor 1900-01-01). Maximum length: a) precarious/experimental
functions, not over one year; b) functions in the organisation's establishment, not over two years (365 / 730 days). -/
def intlLeaveMaxDays : IntlLeave → Nat
  | .precarious => 365
  | .inEstablishment => 730

/-- Source: Lei 23/2011 [anexo] art. 79 n.º 7 (vigor 1900-01-01). Spouse-accompaniment leave: spouse posted abroad
for more than 90 days or indefinitely, on defence/representation missions or in international organisations of
which Portugal is a member. -/
def spouseLeaveEligible (postingDays : Option Nat) (qualifyingMission : Bool) : Bool :=
  qualifyingMission &&
    match postingDays with
    | none => true
    | some d => 90 < d

/-! ## Art. 81 — paid leave for a sick child -/

/-- Source: Lei 23/2011 [anexo] art. 81 n.os 1-3 (vigor 1900-01-01). Leave without loss of pay, up to 90 days, for
hospitalisation, accident or serious illness of a child under 12, or over 12 with disability; requires proof that the
other parent does not use the general-law rights and, for a child over 12 with disability, that the child is in the
household; only once. Literal ages: "menor de 12" is `< 12`, "maior de 12" is `> 12`. -/
def childLeaveOk (childAge : Nat) (disability qualifyingEvent otherParentNotUsing inHousehold usedBefore : Bool)
    (days : Nat) : Bool :=
  qualifyingEvent && otherParentNotUsing && !usedBefore && days ≤ 90 &&
    (childAge < 12 || (disability && 12 < childAge && inHousehold))

/-- Read literally, a child of exactly 12 falls in neither limb ("menor de 12" or "maior de 12 com deficiência"). -/
theorem n81_age_12_gap : childLeaveOk 12 true true true true false 10 = false ∧
    childLeaveOk 11 false true true true false 10 = true := by decide

/-! ## Arts. 83, 86 — age limit and retirement -/

/-- Source: Lei 23/2011 [anexo] art. 83 n.º 2 (vigor 1900-01-01). The parliamentary employment relation ends when the
worker reaches 70. -/
def relationEndsByAge (age : Nat) : Bool := 70 ≤ age

/-- Source: Lei 23/2011 [anexo] art. 86 n.os 1-2 (vigor 1900-01-01). Social-security parliamentary contracts and
uncertain-term contracts lapse on old-age retirement (30 days after both parties know of it; `knowledgeDate` is the
later of the two) or in any case at 70. Returns the lapse date when one of the triggers has occurred. -/
def contractLapse (coveredContract : Bool) (retirementKnownByBoth : Option Date) (seventiethBirthday : Date)
    (today : Date) : Option Date :=
  if !coveredContract then none
  else
    let byRetirement := retirementKnownByBoth.map (·.addDays 30)
    match byRetirement with
    | some d => if decide (seventiethBirthday ≤ d) then some seventiethBirthday else some d
    | none => if decide (seventiethBirthday ≤ today) then some seventiethBirthday else none

/-- Arts. 83 n.º 2 and 86 n.º 1 use the same 70-year limit. -/
theorem age_limit_consistent (age : Nat) : relationEndsByAge age = decide (70 ≤ age) := rfl

/-! ## Art. 85 — end of fixed-term contracts -/

/-- Source: Lei 23/2011 [anexo] art. 85 n.os 1-2 (vigor 1900-01-01). Fixed-term contracts end by caducity (term
reached; supervening absolute and definitive impossibility; old-age or invalidity retirement) or denúncia. -/
def fixedTermLapses (termReached impossibility retirement : Bool) : Bool :=
  termReached || impossibility || retirement

/-- Source: Lei 23/2011 [anexo] art. 85 n.º 3 (vigor 1900-01-01). Notice of the end of an uncertain-term contract:
7 days if it lasted up to six months, 30 days from six months to two years, 60 days beyond ("até" read inclusive). -/
def uncertainTermNotice (months : Nat) : Nat :=
  if months ≤ 6 then 7 else if months ≤ 24 then 30 else 60

/-- Brackets of art. 85 n.º 3 as written: "até seis meses" and "de seis meses até dois anos". -/
def bracketUpTo6 (months : Nat) : Bool := months ≤ 6
def bracket6to24 (months : Nat) : Bool := 6 ≤ months && months ≤ 24

/-- A contract of exactly six months falls in both brackets (7 or 30 days). -/
theorem n85_six_months_overlap (m : Nat) : (bracketUpTo6 m && bracket6to24 m) = true ↔ m = 6 := by
  simp [bracketUpTo6, bracket6to24]; omega

/-- Source: Lei 23/2011 [anexo] art. 85 n.º 4 (vigor 1900-01-01). Pay owed by the AR for missing or late notice:
the remuneration for the notice days missing (daily pay in cents). -/
def missingNoticePay (dailyPay : Cents) (required given : Nat) : Cents :=
  dailyPay * ((required - given : Nat) : Int)

/-- Source: Lei 23/2011 [anexo] art. 85 n.º 5 (vigor 1900-01-01). Compensation on caducity of an uncertain-term
contract under n.º 3: two days of base pay per month of service. -/
def uncertainTermCompensation (dailyBasePay : Cents) (months : Nat) : Cents := dailyBasePay * (2 * months : Nat)

/-- Source: Lei 23/2011 [anexo] art. 85 n.º 6 (vigor 1900-01-01). Compensation when a certain-term contract lapses
because the AR did not communicate the will to renew: 3 days of base pay per month if it lasted up to six months,
2 days if longer. -/
def certainTermCompensation (dailyBasePay : Cents) (months : Nat) : Cents :=
  dailyBasePay * ((if months ≤ 6 then 3 else 2) * months : Nat)

/-- A certain-term contract of up to six months earns more than an uncertain-term one of the same length. -/
theorem n85_certain_short_beats_uncertain (p : Cents) (m : Nat) (hp : 0 < p) (hm : 0 < m) (h6 : m ≤ 6) :
    uncertainTermCompensation p m < certainTermCompensation p m := by
  unfold uncertainTermCompensation certainTermCompensation Cents at *
  simp only [h6, if_true]
  have : ((2 * m : Nat) : Int) < ((3 * m : Nat) : Int) := by omega
  exact Int.mul_lt_mul_of_pos_left this hp

/-! ## Art. 87 — worker's notice in fixed-term contracts -/

/-- Source: Lei 23/2011 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Notice owed by a fixed-term worker leaving early:
30 days if the contract lasts six months or more, 15 days otherwise. -/
def workerNotice (contractMonths : Nat) : Nat := if 6 ≤ contractMonths then 30 else 15

/-- Source: Lei 23/2011 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Indemnity owed by the worker for notice not given:
base pay for the missing days, deducted from the last payment. -/
def workerIndemnity (dailyBasePay : Cents) (contractMonths given : Nat) : Cents :=
  dailyBasePay * ((workerNotice contractMonths - given : Nat) : Int)

/-- Full notice means no indemnity. -/
theorem n87_full_notice_no_indemnity (p : Cents) (m g : Nat) (h : workerNotice m ≤ g) :
    workerIndemnity p m g = 0 := by
  unfold workerIndemnity
  rw [Nat.sub_eq_zero_of_le h]; simp

/-- At exactly six months the AR's notice (art. 85 n.º 3, inclusive reading) is 7 days but the worker's is 30. -/
theorem six_months_asymmetry : uncertainTermNotice 6 = 7 ∧ workerNotice 6 = 30 := by decide

/-! ## Art. 98 — transition list -/

/-- Source: Lei 23/2011 [anexo] art. 98 n.os 3-4 (vigor 1900-01-01). The transition list must be drawn up within 60
days of the Estatuto's entry into force; transitions take place on the list's date but produce effects from entry
into force; prior service counts in the new career and position. Returns (deadline, effects date). -/
def transitionDates : Date × Date := (entryIntoForce.addDays 60, entryIntoForce)

/-- Source: Lei 23/2011 [anexo] art. 98 n.º 4 (vigor 1900-01-01). The list is on time iff drawn up by the deadline. -/
def transitionListOnTime (listDate : Date) : Bool := decide (listDate ≤ transitionDates.1)

theorem n98_deadline : transitionDates.1 = ⟨2011, 7, 20⟩ := by decide +kernel

/-! ## Art. 100 — student worker -/

/-- Kind of study (art. 100 n.º 1). -/
inductive Study
  | schoolLevel | postgraduate | masters | doctorate | vocational (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 23/2011 [anexo] art. 100 n.º 1 (vigor 1900-01-01). Student status: any level of school education,
postgraduate, master's or doctoral course in an educational institution, or vocational training of six months or
more. -/
def isStudentWorker (s : Study) (inEducationalInstitution : Bool) : Bool :=
  match s with
  | .schoolLevel => true
  | .postgraduate | .masters | .doctorate => inEducationalInstitution
  | .vocational m => 6 ≤ m

/-- Source: Lei 23/2011 [anexo] art. 100 n.º 2 (vigor 1900-01-01). The student-worker regulation was due within 30
days after the Estatuto's entry into force. -/
def studentRegulationDeadline : Date := entryIntoForce.addDays 30

end Law.Acts.Lei_23_2011.P014
