import Law.Common

/-!
# DL 97/2002 (ERSE: Estatutos e extensão ao gás natural), batch 001

## Articles formalized
* Decreto: art. 3 (n.ºs 2, 3, 5), art. 4.
* Anexo (Estatutos da ERSE): art. 6, 10, 18, 20 n.º 3, 28, 29, 30, 37, 38, 41, 44, 44-B, 44-D (n.º 4), 44-E, 46,
  48, 49, 50, 51, 52, 58.

## Modelling choices and readings
* Periods in days are added with `Date.addDays` (the day of the trigger is not counted); periods in months/years with
  `addMonths` (same day of month, or the last day if it does not exist).
* Art. 3 n.º 3: "entram em vigor 30 dias após a sua publicação" is read as publication date + 30 days.
* Art. 4 n.º 2: "dois terços" is `2 * total <= 3 * designated`.
* Art. 6 n.º 2: ERSE may fix a shorter period only for reasons of urgency; a "shorter" period that is not below 30 days
  is not shorter, so the 30 days apply.
* Art. 10 n.º 5: "reduzido até oito dias" is read as: reduced down to a floor of eight days (the period lies between 8 and 30).
  The other reading (any period up to 8 days, possibly 1) is not adopted.
* Art. 20 n.º 3: two months, extended by an equal period if complementary information is needed, or by a longer
  period agreed with the complainant (input; the statute says "superior", so it should exceed 2 months).
* Art. 28 n.º 5: "decorridos seis anos após a cessação" is read as inclusive of the anniversary date.
* Art. 29 n.º 1: the two-year look-back is applied to administration/management/direction roles; the last clause
  (studies and works for regulated companies) has no stated period and is read literally as unlimited in time.
  "Nos últimos dois anos" is `designation < end + 24 months` (strict). n.º 4: the impediment runs
  `[cessation, cessation + 24 months)`. n.º 5: half the monthly pay, per month of the impediment period, with integer
  division (an odd cent is lost); the statute does not say how to round.
* Art. 30 n.º 5 b): "ultrapassem injustificadamente, em 15%" is read as executed >= 115 % of budget, with executed > budget,
  and the excess not justified (judgment `Bool`).
* Art. 41, 44-B, 46: the seats of each council are lists of counts per alínea (a, b, c...). Reference to "n.º 3 do art. 41"
  uses art. 44-B alíneas b) to k), p) and one common representative for r).
  Parity rule (n.º 6 / n.º 4 / n.º 5): the number of extra consumer representatives is `others - consumers` (floored at 0).
  Time windows "entre os 30 dias anteriores e os 30 dias subsequentes" are inclusive.
* Art. 44, 44-E, 49: "pelo menos um terço" is `members <= 3 * requests`. The cap on attendance fees ("senhas de
  presença") is two travel allowances and applies only to fees paid by ERSE (n.º 7 / n.º 6 leave company representatives'
  fees to their companies).
* Art. 44-D n.º 4 / 48 n.º 4: "aprovados por maioria" is read as more votes in favour than against among the votes cast.
* Art. 58 n.º 3: "decorridos 60 dias após a receção" is read as: tacit approval exists from the day after the 60th day;
  an express decision taken after that day does not undo it.
* Art. 52 n.º 4: "até ao final do mês de março" is 31 March of the following year (inclusive).

## Findings
None.

## Left out
Art. 3 n.ºs 1 and 4 (transfer of competences "conforme os casos", duty to draw up regulations: no condition); art. 10 n.º 4,
n.º 6 (content and publication of regulations); art. 20 n.ºs 1, 2; art. 28 n.º 7, 8; art. 29 n.º 2 b), 3; art. 38 n.º 1, 3
(list of competences and rights); art. 44-D n.ºs 1 to 3, 5; art. 48 n.º 5; art. 50 n.º 1, 2 a) to b), d) to f);
art. 51 n.º 1, 4; art. 52 n.º 2, 5, 6; art. 58 n.º 1.
-/

namespace Law.Acts.DL_97_2002.P001

open Law

/-! ### Helpers -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` lies within `k` days (inclusive) before or after `ref`. -/
def withinDays (d ref : Date) (k : Nat) : Bool :=
  decide (ref.toDays ≤ d.toDays + k ∧ d.toDays ≤ ref.toDays + k)

/-- At least one third of `members` have made the request. -/
def oneThirdReached (members requests : Nat) : Bool := decide (members ≤ 3 * requests)

/-- Number of extra consumer representatives needed so that consumers equal the others. -/
def consumerTopUp (others consumers : Nat) : Nat := others - consumers

/-- The first `cap` representatives, in the order of the statute's list. -/
def admittedInOrder {α : Type} (cap : Nat) (ordered : List α) : List α := ordered.take cap

/-- A meeting called by an announcement published `announced` is held with at least 15 days' notice. -/
def noticeOk (announced meeting : Date) : Bool := decide (Date.addDays announced 15 ≤ meeting)

/-- Attendance fee limit: two travel allowances, only when the fee is paid by ERSE. -/
def senhaAllowed (paidByErse : Bool) (senha ajuda : Cents) : Bool := !paidByErse || decide (senha ≤ 2 * ajuda)

/-- Tacit approval needs: 60 days passed without an express decision (a decision after the 60th day does not undo it). -/
def tacitlyApproved (received now : Date) (expressDecision : Option Date) : Bool :=
  decide (Date.addDays received 60 < now) &&
    (match expressDecision with
     | none => true
     | some d => decide (Date.addDays received 60 < d))

/-! ### Decreto-Lei, art. 3 and 4 -/

/-- Source: DL 97/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Connection, activation, conversion and other fees charged to low-pressure final consumers are subject to official homologation, like their tariffs. -/
def needsOfficialHomologation (lowPressureConsumerTariff feeChargedToLowPressureConsumers : Bool) : Bool :=
  lowPressureConsumerTariff || feeChargedToLowPressureConsumers

/-- Source: DL 97/2002 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Tariffs for low-pressure final consumers, and those fees, enter into force 30 days after official publication. -/
def tariffEntryIntoForce (publication : Date) : Date := Date.addDays publication 30

/-- Source: DL 97/2002 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The natural gas sector has four regulations: tariff, service quality, commercial relations, and access to networks, interconnections and storage. -/
inductive GasRegulation
  | tariff | serviceQuality | commercialRelations | networkAccess
  deriving DecidableEq, Repr

/-- Source: DL 97/2002 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The list of regulations required for the natural gas sector. -/
def requiredGasRegulations : List GasRegulation :=
  [.tariff, .serviceQuality, .commercialRelations, .networkAccess]

/-- Source: DL 97/2002 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The natural gas section of the consultative council is constituted when at least two thirds of its members are designated. -/
def sectionConstituted (designated total : Nat) : Bool := decide (2 * total ≤ 3 * designated)

/-- Source: DL 97/2002 [decreto] art. 4 n.º 1 (vigor 1900-01-01). ERSE's competences over natural gas begin only once the section is constituted. -/
def gasCompetencesExercisable (designated total : Nat) : Bool := sectionConstituted designated total

/-- Source: DL 97/2002 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The section must be formed within 60 days after the decree-law enters into force. -/
def sectionFormationDeadline (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 60

theorem sectionConstituted_mono {d d' t : Nat} (h : d ≤ d') (hc : sectionConstituted d t = true) :
    sectionConstituted d' t = true := by
  simp only [sectionConstituted, decide_eq_true_eq] at *
  omega

/-- Constituted without being complete: nine seats are enough with six designated, not with five. -/
theorem sectionConstituted_threshold :
    sectionConstituted 6 9 = true ∧ sectionConstituted 5 9 = false ∧ sectionConstituted 6 9 = true := by decide

/-! ### Anexo, art. 6 -/

/-- Source: DL 97/2002 [anexo] art. 6 n.º 2 (vigor 2013-06-26). Days allowed to supply ERSE information: 30, unless ERSE fixes a shorter period for urgent reasons. -/
def infoDeadlineDays (erseShorterDays : Option Nat) (urgencyReason : Bool) : Nat :=
  match erseShorterDays with
  | some d => if urgencyReason && decide (d < 30) then d else 30
  | none => 30

/-- Source: DL 97/2002 [anexo] art. 6 n.º 2 (vigor 2013-06-26). Where law and regulations are silent, the information is due this many days after the request. -/
def infoDeadline (lawSilent : Bool) (requested : Date) (erseShorterDays : Option Nat) (urgencyReason : Bool) : Option Date :=
  if lawSilent then some (Date.addDays requested (infoDeadlineDays erseShorterDays urgencyReason)) else none

theorem infoDeadlineDays_le (s : Option Nat) (u : Bool) : infoDeadlineDays s u ≤ 30 := by
  unfold infoDeadlineDays
  cases s with
  | none => simp
  | some d =>
    simp only
    split <;> first | omega | (rename_i h; simp at h; omega)

/-- Without urgency ERSE cannot shorten the 30 days. -/
theorem infoDeadlineDays_no_urgency (s : Option Nat) : infoDeadlineDays s false = 30 := by
  unfold infoDeadlineDays
  split <;> simp

/-! ### Anexo, art. 10 -/

/-- Source: DL 97/2002 [anexo] art. 10 n.º 2 (vigor 2018-07-14). Public comment period on a draft regulation: 30 days; in justified exceptional cases it may be reduced to a floor of 8 days (n.º 5). -/
def commentPeriodDays (exceptionalReductionJustified : Bool) (requested : Nat) : Nat :=
  if exceptionalReductionJustified then max 8 (min requested 30) else 30

/-- Source: DL 97/2002 [anexo] art. 10 n.º 5 (vigor 2018-07-14). When the period is reduced, only the entities directly affected by the matter are consulted. -/
def entityMustBeConsulted (reductionApplied directlyAffected : Bool) : Bool := !reductionApplied || directlyAffected

/-- Source: DL 97/2002 [anexo] art. 10 n.º 3 (vigor 2018-07-14). The identity of the author of a suggestion is disclosed unless the author declared a reserve. -/
def authorshipDisclosed (reserveDeclared : Bool) : Bool := !reserveDeclared

/-- Source: DL 97/2002 [anexo] art. 10 n.º 6 (vigor 2018-07-14). Regulations with external effect are published in the 2nd series of the Diário da República. -/
def publishedInSecondSeries (externalEffect : Bool) : Bool := externalEffect

theorem commentPeriodDays_bounds (b : Bool) (r : Nat) : 8 ≤ commentPeriodDays b r ∧ commentPeriodDays b r ≤ 30 := by
  unfold commentPeriodDays
  split <;> omega

/-! ### Anexo, art. 18 -/

/-- Source: DL 97/2002 [anexo] art. 18 (vigor 2012-09-26). ERSE issues its opinions within 30 days of the request, unless law or regulation sets another period. -/
def opinionDeadline (requested : Date) (otherPeriodDays : Option Nat) : Date :=
  Date.addDays requested (otherPeriodDays.getD 30)

/-! ### Anexo, art. 20 -/

/-- Source: DL 97/2002 [anexo] art. 20 n.º 3 (vigor 2013-06-26). Dispute procedures are decided within two months of receipt, extended by an equal period if more information is needed, or longer by agreement with the complainant. -/
def disputeDeadline (received : Date) (needsInformation : Bool) (agreedExtensionMonths : Option Nat) : Date :=
  let extension :=
    if needsInformation then
      (match agreedExtensionMonths with
       | some m => m
       | none => 2)
    else 0
  addMonths received (2 + extension)

/-! ### Anexo, art. 28 -/

/-- Source: DL 97/2002 [anexo] art. 28 n.º 1 (vigor 2018-07-14). The board has one president and two other members. -/
def boardComposedCorrectly (presidents vogais : Nat) : Bool := presidents == 1 && vogais == 2

/-- Source: DL 97/2002 [anexo] art. 28 n.º 2, 3, 4 (vigor 2018-07-14). Designation is by Council of Ministers resolution on the energy minister's proposal with the CReSAP opinion, after a hearing by the parliamentary committee, of persons with the required qualifications. -/
def boardDesignationValid (qualified resolutionOfCouncil proposalByEnergyMinister cresapOpinion parliamentaryHearingBefore : Bool) : Bool :=
  qualified && resolutionOfCouncil && proposalByEnergyMinister && cresapOpinion && parliamentaryHearingBefore

/-- Source: DL 97/2002 [anexo] art. 28 n.º 5 (vigor 2018-07-14). A board mandate lasts six years. -/
def boardMandateEnd (start : Date) : Date := addMonths start 72

/-- Source: DL 97/2002 [anexo] art. 28 n.º 5 (vigor 2018-07-14). A former member may be designated again for ERSE bodies only six years after the previous mandate ended. -/
def mayBeDesignatedAgain (previousMandateEnded : Option Date) (on : Date) : Bool :=
  match previousMandateEnded with
  | none => true
  | some e => decide (addMonths e 72 ≤ on)

/-- Pairwise gap of at least six months between the given mandate durations. -/
def pairwiseSixMonthsApart : List Nat → Bool
  | [] => true
  | x :: xs => xs.all (fun y => decide (x + 6 ≤ y ∨ y + 6 ≤ x)) && pairwiseSixMonthsApart xs

/-- Source: DL 97/2002 [anexo] art. 28 n.º 6 (vigor 2018-07-14). Members appointed together have mandate ends at least six months apart, shortening a mandate if needed (none may exceed six years). -/
def simultaneousTermsValid (durationsInMonths : List Nat) : Bool :=
  durationsInMonths.all (fun d => decide (d ≤ 72)) && pairwiseSixMonthsApart durationsInMonths

/-- The three board members can be appointed together: 72, 66 and 60 months work, 72, 72 and 66 do not. -/
theorem simultaneousTerms_three :
    simultaneousTermsValid [72, 66, 60] = true ∧ simultaneousTermsValid [72, 72, 66] = false := by decide

/-! ### Anexo, art. 29 -/

/-- Source: DL 97/2002 [anexo] art. 29 n.º 1 (vigor 2013-06-26). Cannot be designated: who holds, or in the last two years held, an administration or direction role in regulated entities, or who did studies or works for them. -/
def ineligibleAsBoardMember (holdsRoleNow : Bool) (roleEnded : Option Date) (designation : Date) (didStudiesForRegulated : Bool) : Bool :=
  holdsRoleNow ||
    (match roleEnded with
     | some e => decide (designation < addMonths e 24)
     | none => false) ||
    didStudiesForRegulated

/-- Source: DL 97/2002 [anexo] art. 29 n.º 2 a) (vigor 2013-06-26). During the mandate another function is allowed only if it is teaching or research, unpaid, part-time and approved by the board. -/
def otherFunctionPermitted (teachingOrResearch unpaid partTime approvedByBoard : Bool) : Bool :=
  teachingOrResearch && unpaid && partTime && approvedByBoard

/-- Source: DL 97/2002 [anexo] art. 29 n.º 4 (vigor 2013-06-26). For two years after the mandate ends the former member is barred from working for the regulated sectors. -/
def impedimentActive (cessation on : Date) : Bool := decide (cessation ≤ on) && decide (on < addMonths cessation 24)

/-- Source: DL 97/2002 [anexo] art. 29 n.º 5, 6 (vigor 2013-06-26). Compensation during the impediment: half the monthly pay, unless the mandate did not end by expiry, another paid activity exists, or the member opts for a pension. -/
def monthlyCompensation (monthlyPay : Int) (cessation on : Date) (mandateEndedByExpiry otherPaidActivity optsForPension : Bool) : Int :=
  if impedimentActive cessation on && mandateEndedByExpiry && !otherPaidActivity && !optsForPension then monthlyPay / 2 else 0

theorem compensation_zero_after_impediment (pay : Cents) (c on : Date) (a b d : Bool)
    (h : addMonths c 24 ≤ on) : monthlyCompensation pay c on a b d = 0 := by
  have : ¬ (on < addMonths c 24) := fun hlt => absurd h (Nat.not_le.mpr hlt)
  simp [monthlyCompensation, impedimentActive, this]

theorem compensation_le_half (pay : Int) (c on : Date) (a b d : Bool) (hp : 0 ≤ pay) :
    0 ≤ monthlyCompensation pay c on a b d ∧ monthlyCompensation pay c on a b d ≤ pay / 2 := by
  unfold monthlyCompensation
  split <;> omega

theorem no_compensation_if_paid_elsewhere (pay : Cents) (c on : Date) (a d : Bool) :
    monthlyCompensation pay c on a true d = 0 := by
  simp [monthlyCompensation]

/-! ### Anexo, art. 30 -/

/-- Source: DL 97/2002 [anexo] art. 30 n.º 2 (vigor 2013-06-26). The grounds on which a board member may be removed before the end of the mandate. -/
inductive RemovalGround
  | permanentIncapacity | supervenientIncompatibility | dissolutionOrDismissal
  | finalConvictionForIntentionalCrime | servingPrisonSentence | eraseExtinction
  deriving DecidableEq, Repr

/-- Source: DL 97/2002 [anexo] art. 30 n.º 4 (vigor 2013-06-26). "Motivo justificado" is a grave fault established by an inquiry of a body independent of the Government, after the ERSE consultative council's opinion and the parliamentary committee's hearing. -/
def justifiedMotive (graveFault inquiryByIndependentBody consultativeOpinion committeeHeard : Bool) : Bool :=
  graveFault && inquiryByIndependentBody && consultativeOpinion && committeeHeard

/-- Source: DL 97/2002 [anexo] art. 30 n.º 2, 3 (vigor 2013-06-26). Early removal needs one of the listed grounds; dissolution or dismissal also needs a reasoned Council of Ministers resolution and a justified motive. -/
def earlyRemovalAllowed (ground : Option RemovalGround) (councilResolution justifiedMotiveEstablished : Bool) : Bool :=
  match ground with
  | none => false
  | some .dissolutionOrDismissal => councilResolution && justifiedMotiveEstablished
  | some _ => true

/-- Source: DL 97/2002 [anexo] art. 30 n.º 5 b) (vigor 2013-06-26). Excessive budget deviation: expenses unjustifiably exceed the budget by 15 % (read as at least 115 %). -/
def excessiveBudgetDeviation (budgeted executed : Int) (excessJustified : Bool) : Bool :=
  !excessJustified && decide (budgeted < executed) && decide (115 * budgeted ≤ 100 * executed)

/-- Source: DL 97/2002 [anexo] art. 30 n.º 5 (vigor 2013-06-26). A grave fault is any of the five listed situations. -/
def graveFault (unjustifiedGoalsFailure excessiveDeviation graveIrregularities graveNonCompliance exclusivityOrReserveBreach : Bool) : Bool :=
  unjustifiedGoalsFailure || excessiveDeviation || graveIrregularities || graveNonCompliance || exclusivityOrReserveBreach

/-- Source: DL 97/2002 [anexo] art. 30 n.º 6 (vigor 2013-06-26). Matters for which the duty of reserve does not apply (tariff regulation, commercial relations, network access). -/
inductive RegulatedMatter
  | tariffRegulation | commercialRelationsRegulation | networkAccessRegulation | other
  deriving DecidableEq, Repr

/-- Source: DL 97/2002 [anexo] art. 30 n.º 6 (vigor 2013-06-26). The duty of reserve does not cover tariff, commercial-relations and network-access regulation. -/
def dutyOfReserveCovers : RegulatedMatter → Bool
  | .other => true
  | _ => false

/-- Source: DL 97/2002 [anexo] art. 30 n.º 7 (vigor 2013-06-26). After expiry or resignation the member stays in office until effectively replaced. -/
def continuesInOffice (endedByExpiryOrResignation replaced : Bool) : Bool := endedByExpiryOrResignation && !replaced

theorem no_removal_without_ground (r j : Bool) : earlyRemovalAllowed none r j = false := rfl

theorem excessiveDeviation_needs_overspend (b e : Int) (j : Bool)
    (h : excessiveBudgetDeviation b e j = true) : b < e := by
  simp [excessiveBudgetDeviation] at h
  omega

/-- The 15 % boundary: 11 500 on a budget of 10 000 is excessive (reading "at least"); 11 499 is not. -/
theorem excessiveDeviation_boundary :
    excessiveBudgetDeviation 10000 11500 false = true ∧ excessiveBudgetDeviation 10000 11499 false = false := by decide

/-! ### Anexo, art. 37 and 38 -/

/-- Source: DL 97/2002 [anexo] art. 37 n.º 1 (vigor 2013-06-26). The sole auditor's mandate lasts four years. -/
def fiscalMandateEnd (start : Date) : Date := addMonths start 48

/-- Source: DL 97/2002 [anexo] art. 37 n.º 1 (vigor 2013-06-26). A former sole auditor may be designated again for ERSE bodies only four years after the previous mandate ended. -/
def fiscalMayBeDesignatedAgain (previousMandateEnded : Option Date) (on : Date) : Bool :=
  match previousMandateEnded with
  | none => true
  | some e => decide (addMonths e 48 ≤ on)

/-- Source: DL 97/2002 [anexo] art. 37 n.º 2 (vigor 2013-06-26). After expiry or resignation the sole auditor stays until replaced or until the finance and energy members of Government issue a termination order. -/
def fiscalContinuesInOffice (endedByExpiryOrResignation replaced terminationOrderIssued : Bool) : Bool :=
  endedByExpiryOrResignation && !replaced && !terminationOrderIssued

/-- Source: DL 97/2002 [anexo] art. 38 n.º 2 (vigor 2012-09-26). The sole auditor's opinions are due within 15 days of receiving the documents. -/
def fiscalOpinionDue (received : Date) : Date := Date.addDays received 15

/-- Source: DL 97/2002 [anexo] art. 38 n.º 2 (vigor 2012-09-26). An opinion issued on `issued` is in time iff not after the due date. -/
def fiscalOpinionInTime (received issued : Date) : Bool := decide (issued ≤ fiscalOpinionDue received)

/-! ### Anexo, art. 44-B (defined first, art. 41 n.º 3 refers to it) -/

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 1 (vigor 2018-07-14). Seats per alínea a) to t) of the fuel council: all one, except r) which has two. -/
def fuelCouncilSeats : List Nat :=
  [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1]

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 2 (vigor 2018-07-14). Group-related or common-shareholder entities may jointly designate at most one representative per section. -/
def fuelGroupAdmitted {α : Type} (ordered : List α) : List α := admittedInOrder 1 ordered

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 4 (vigor 2018-07-14). Extra representatives for the consumer-side entities so that they equal the others in the section. -/
def fuelConsumerTopUp (others consumers : Nat) : Nat := consumerTopUp others consumers

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 5 (vigor 2018-07-14). Designation takes place between 30 days before and 30 days after the end of the outgoing members' mandate. -/
def fuelDesignationInWindow (designation outgoingMandateEnd : Date) : Bool := withinDays designation outgoingMandateEnd 30

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 6 (vigor 2018-07-14). Alíneas g), i), p), q), r) designate at a meeting of interested parties (letters as in the statute). -/
def fuelDesignatedAtMeeting (letter : Char) : Bool := ['g', 'i', 'p', 'q', 'r'].contains letter

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 6 (vigor 2018-07-14). The meeting is announced at least 15 days ahead. -/
def fuelMeetingNoticeOk (announced meeting : Date) : Bool := noticeOk announced meeting

/-- Source: DL 97/2002 [anexo] art. 44-B n.º 7 (vigor 2018-07-14). Designation lasts three years, renewable. -/
def fuelDesignationEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 97/2002 [anexo] art. 44-D n.º 4 (vigor 2018-07-14). Fuel council opinions are approved by majority (more votes for than against). -/
def fuelOpinionApproved (favour against : Nat) : Bool := decide (against < favour)

/-- Source: DL 97/2002 [anexo] art. 44-D n.º 4 (vigor 2018-07-14). Fuel council opinions are not binding. -/
def fuelOpinionBinding : Bool := false

/-- Source: DL 97/2002 [anexo] art. 44-E n.º 1 (vigor 2018-07-14). The fuel council meets ordinarily at least once a year. -/
def fuelOrdinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (1 ≤ meetingsInYear)

/-- Source: DL 97/2002 [anexo] art. 44-E n.º 2 (vigor 2018-07-14). An extraordinary meeting must be convened at the request of the board president or of at least one third of the members. -/
def fuelExtraordinaryMeetingMustBeConvened (boardPresidentRequests : Bool) (members memberRequests : Nat) : Bool :=
  boardPresidentRequests || oneThirdReached members memberRequests

/-- Source: DL 97/2002 [anexo] art. 44-E n.º 6, 7 (vigor 2018-07-14). Attendance fees paid by ERSE are capped at two travel allowances; companies set their own representatives' fees. -/
def fuelSenhaAllowed (paidByErse : Bool) (senha ajuda : Cents) : Bool := senhaAllowed paidByErse senha ajuda

/-- Source: DL 97/2002 [anexo] art. 41 n.º 3 (vigor 2018-07-14). Extra seats of the consultative council for fuel matters: members of 44-B n.º 1 b) to k) and p), and one common representative for r). -/
def consultativeFuelExtraSeats : Nat :=
  ((fuelCouncilSeats.drop 1).take 10).sum + fuelCouncilSeats.getD 15 0 + 1

theorem fuelCouncil_total : fuelCouncilSeats.length = 20 ∧ fuelCouncilSeats.sum = 21 := by decide

theorem consultativeFuelExtraSeats_eq : consultativeFuelExtraSeats = 12 := by decide

theorem fuelGroupAdmitted_length {α : Type} (l : List α) : (fuelGroupAdmitted l).length ≤ 1 := by
  simp [fuelGroupAdmitted, admittedInOrder, List.length_take]
  omega

theorem consumerTopUp_balances (o c : Nat) : o ≤ c + consumerTopUp o c := by
  unfold consumerTopUp; omega

theorem consumerTopUp_exact (o c : Nat) (h : c ≤ o) : c + consumerTopUp o c = o := by
  unfold consumerTopUp; omega

theorem opinion_never_binding : fuelOpinionBinding = false := rfl

/-- A tie is not a majority. -/
theorem fuelOpinion_tie (n : Nat) : fuelOpinionApproved n n = false := by
  simp [fuelOpinionApproved]

/-! ### Anexo, art. 41 -/

/-- Source: DL 97/2002 [anexo] art. 41 n.º 1 (vigor 2018-07-14). Seats per alínea a) to z) of the consultative council: all one, except j) (consumer associations) which has three. -/
def consultativeSeatsN1 : List Nat :=
  [1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]

/-- Source: DL 97/2002 [anexo] art. 41 n.º 2 (vigor 2018-07-14). Six further seats (regional governments, regional consumers, regional electricity companies). -/
def consultativeSeatsN2 : List Nat := [1, 1, 1, 1, 1, 1]

/-- Source: DL 97/2002 [anexo] art. 41 n.º 1, 2, 3 (vigor 2018-07-14). Total seats: n.º 1 and n.º 2, plus the fuel members when the council acts on its fuel competences. -/
def consultativeTotalSeats (fuelCompetences : Bool) : Nat :=
  consultativeSeatsN1.sum + consultativeSeatsN2.sum + (if fuelCompetences then consultativeFuelExtraSeats else 0)

/-- Source: DL 97/2002 [anexo] art. 41 n.º 4, 5 a) (vigor 2018-07-14). Group-related or common-shareholder entities may designate at most two representatives per section; concessionaires are admitted in the order of the lists. -/
def consultativeGroupAdmitted {α : Type} (ordered : List α) : List α := admittedInOrder 2 ordered

/-- Source: DL 97/2002 [anexo] art. 41 n.º 6 (vigor 2018-07-14). Extra consumer representatives so that consumers equal the other SEN and SNGN participants in the section. -/
def consultativeConsumerTopUp (others consumers : Nat) : Nat := consumerTopUp others consumers

/-- Source: DL 97/2002 [anexo] art. 41 n.º 7 (vigor 2018-07-14). Designation takes place between 30 days before and 30 days after the end of the outgoing members' mandate. -/
def consultativeDesignationInWindow (designation outgoingMandateEnd : Date) : Bool := withinDays designation outgoingMandateEnd 30

/-- Source: DL 97/2002 [anexo] art. 41 n.º 8 (vigor 2018-07-14). Alíneas j), k), l), o), r), s), u) to z) of n.º 1 and c) to f) of n.º 2 designate at a meeting of interested parties. -/
def consultativeDesignatedAtMeeting (inN2 : Bool) (letter : Char) : Bool :=
  if inN2 then ['c', 'd', 'e', 'f'].contains letter
  else ['j', 'k', 'l', 'o', 'r', 's', 'u', 'v', 'w', 'x', 'y', 'z'].contains letter

/-- Source: DL 97/2002 [anexo] art. 41 n.º 8 (vigor 2018-07-14). The meeting is announced at least 15 days ahead. -/
def consultativeMeetingNoticeOk (announced meeting : Date) : Bool := noticeOk announced meeting

/-- Source: DL 97/2002 [anexo] art. 41 n.º 9 (vigor 2018-07-14). Designation lasts three years, renewable. -/
def consultativeDesignationEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 97/2002 [anexo] art. 41 n.º 10 (vigor 2018-07-14). The switching logistics operator's representative joins when that entity starts its functions. -/
def logisticsOperatorMember (functionsStart on : Date) : Bool := decide (functionsStart ≤ on)

theorem consultative_seats :
    consultativeSeatsN1.length = 26 ∧ consultativeSeatsN1.sum = 28 ∧ consultativeTotalSeats false = 34 ∧
      consultativeTotalSeats true = 46 := by decide

/-- A concession representative listed earlier is never displaced by a later one. -/
theorem consultativeGroupAdmitted_prefix {α : Type} (l : List α) : consultativeGroupAdmitted l = l.take 2 := rfl

/-! ### Anexo, art. 44 -/

/-- Source: DL 97/2002 [anexo] art. 44 n.º 1 (vigor 2013-06-26). The consultative council meets ordinarily at least twice a year. -/
def consultativeOrdinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: DL 97/2002 [anexo] art. 44 n.º 2 (vigor 2013-06-26). An extraordinary meeting must be convened at the request of the board president or of at least one third of the members. -/
def consultativeExtraordinaryMeetingMustBeConvened (boardPresidentRequests : Bool) (members memberRequests : Nat) : Bool :=
  boardPresidentRequests || oneThirdReached members memberRequests

/-- Source: DL 97/2002 [anexo] art. 44 n.º 6, 7 (vigor 2013-06-26). Attendance fees paid by ERSE are capped at two travel allowances; companies set their own representatives' fees. -/
def consultativeSenhaAllowed (paidByErse : Bool) (senha ajuda : Cents) : Bool := senhaAllowed paidByErse senha ajuda

/-- Source: DL 97/2002 [anexo] art. 44 n.º 8 (vigor 2013-06-26). Travel allowances may be paid to the regional members (art. 41 n.º 2 a) to d)) only for trips to the mainland from the Azores or Madeira for council meetings. -/
def regionalTravelAllowancePermitted (regionalSeatAtoD tripFromRegionToMainland forCouncilMeeting : Bool) : Bool :=
  regionalSeatAtoD && tripFromRegionToMainland && forCouncilMeeting

theorem extraordinary_by_third : consultativeExtraordinaryMeetingMustBeConvened false 34 12 = true ∧
    consultativeExtraordinaryMeetingMustBeConvened false 34 11 = false := by decide

theorem senha_cap : consultativeSenhaAllowed true 200 100 = true ∧ consultativeSenhaAllowed true 201 100 = false ∧
    consultativeSenhaAllowed false 1000 100 = true := by decide

/-! ### Anexo, art. 46 -/

/-- Source: DL 97/2002 [anexo] art. 46 n.º 1 (vigor 2019-06-04). Seats per alínea a) to u) of the tariff council: all one, except d) (consumer associations) which has three. -/
def tariffCouncilSeatsN1 : List Nat :=
  [1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]

/-- Source: DL 97/2002 [anexo] art. 46 n.º 2 (vigor 2019-06-04). Four further seats (regional electricity companies and consumers). -/
def tariffCouncilSeatsN2 : List Nat := [1, 1, 1, 1]

/-- Source: DL 97/2002 [anexo] art. 46 n.º 3, 4 a) (vigor 2019-06-04). Group-related or common-shareholder entities may designate at most two representatives per section; concessionaires are admitted in list order. -/
def tariffGroupAdmitted {α : Type} (ordered : List α) : List α := admittedInOrder 2 ordered

/-- Source: DL 97/2002 [anexo] art. 46 n.º 5 (vigor 2019-06-04). Extra consumer representatives so that consumers equal the other SEN and SNGN participants in the section. -/
def tariffConsumerTopUp (others consumers : Nat) : Nat := consumerTopUp others consumers

/-- Source: DL 97/2002 [anexo] art. 46 n.º 6 (vigor 2019-06-04). Designation takes place between 30 days before and 30 days after the end of the outgoing members' mandate. -/
def tariffDesignationInWindow (designation outgoingMandateEnd : Date) : Bool := withinDays designation outgoingMandateEnd 30

/-- Source: DL 97/2002 [anexo] art. 46 n.º 7 (vigor 2019-06-04). Alíneas d), h), j), k), m), n), p), q), r), s), t), u) of n.º 1 and all of n.º 2 designate at a meeting of interested parties. -/
def tariffDesignatedAtMeeting (inN2 : Bool) (letter : Char) : Bool :=
  inN2 || ['d', 'h', 'j', 'k', 'm', 'n', 'p', 'q', 'r', 's', 't', 'u'].contains letter

/-- Source: DL 97/2002 [anexo] art. 46 n.º 7 (vigor 2019-06-04). The meeting is announced at least 15 days ahead. -/
def tariffMeetingNoticeOk (announced meeting : Date) : Bool := noticeOk announced meeting

/-- Source: DL 97/2002 [anexo] art. 46 n.º 9 (vigor 2019-06-04). Designation lasts three years, renewable. -/
def tariffDesignationEnd (start : Date) : Date := addMonths start 36

theorem tariffCouncil_seats :
    tariffCouncilSeatsN1.length = 21 ∧ tariffCouncilSeatsN1.sum = 23 ∧ tariffCouncilSeatsN2.sum = 4 := by decide

/-! ### Anexo, art. 48 and 49 -/

/-- Source: DL 97/2002 [anexo] art. 48 n.º 4 (vigor 1900-01-01). Tariff council opinions are approved by majority (more votes for than against). -/
def tariffOpinionApproved (favour against : Nat) : Bool := decide (against < favour)

/-- Source: DL 97/2002 [anexo] art. 48 n.º 4 (vigor 1900-01-01). Tariff council opinions are not binding. -/
def tariffOpinionBinding : Bool := false

/-- Source: DL 97/2002 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Tariff proposals reach the section at least the notice set by the tariff regulation before the planned entry into force. -/
def tariffProposalInTime (submitted plannedEntry : Date) (minNoticeDays : Nat) : Bool :=
  decide (Date.addDays submitted minNoticeDays ≤ plannedEntry)

/-- Source: DL 97/2002 [anexo] art. 48 n.º 3 (vigor 1900-01-01). The section issues its opinion within the period set by the tariff regulation. -/
def tariffOpinionInTime (received issued : Date) (regulationDays : Nat) : Bool :=
  decide (issued ≤ Date.addDays received regulationDays)

/-- Source: DL 97/2002 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Each section of the tariff council meets ordinarily once a year. -/
def tariffOrdinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (1 ≤ meetingsInYear)

/-- Source: DL 97/2002 [anexo] art. 49 n.º 2 (vigor 1900-01-01). An extraordinary meeting must be convened at the request of the board president or of at least one third of the section's members. -/
def tariffExtraordinaryMeetingMustBeConvened (boardPresidentRequests : Bool) (members memberRequests : Nat) : Bool :=
  boardPresidentRequests || oneThirdReached members memberRequests

/-- Source: DL 97/2002 [anexo] art. 49 n.º 5, 6 (vigor 1900-01-01). Attendance fees paid by ERSE are capped at two travel allowances; companies set their own representatives' fees. -/
def tariffSenhaAllowed (paidByErse : Bool) (senha ajuda : Cents) : Bool := senhaAllowed paidByErse senha ajuda

/-- Source: DL 97/2002 [anexo] art. 49 n.º 7 (vigor 1900-01-01). Travel allowances may be paid to the regional consumer members (art. 46 n.º 2 c), d)) only for trips to the mainland for council meetings. -/
def tariffRegionalTravelAllowancePermitted (regionalConsumerSeat tripFromRegionToMainland forCouncilMeeting : Bool) : Bool :=
  regionalConsumerSeat && tripFromRegionToMainland && forCouncilMeeting

/-! ### Anexo, art. 50 -/

/-- Source: DL 97/2002 [anexo] art. 50 n.º 2 c) (vigor 2018-07-14). ERSE keeps 40 % of fine proceeds (rounded down); the rest, 60 %, goes to the State. -/
def erseShareOfFines (total : Int) : Int := total * 40 / 100

/-- Source: DL 97/2002 [anexo] art. 50 n.º 2 c) (vigor 2018-07-14). The State receives the remainder of fine proceeds. -/
def stateShareOfFines (total : Int) : Int := total - erseShareOfFines total

/-- Source: DL 97/2002 [anexo] art. 50 n.º 4 (vigor 2018-07-14). The RNT and RNTGN concessionaires pay ERSE a quarter of their annual amount at the start of each quarter (rounded down). -/
def quarterlyInstalment (annualAmount : Int) : Int := annualAmount / 4

/-- Source: DL 97/2002 [anexo] art. 50 n.º 5 (vigor 2018-07-14). Unpaid instalments may be collected by tax enforcement proceedings. -/
def mayUseTaxEnforcement (instalmentUnpaid : Bool) : Bool := instalmentUnpaid

/-- Source: DL 97/2002 [anexo] art. 50 n.º 6 (vigor 2018-07-14). A surplus is returned to electricity and gas customers through the access tariff, in proportion to the contributions under n.º 2 a); this is one sector's share (rounded down). -/
def surplusShare (surplus contribution totalContributions : Int) : Int := surplus * contribution / totalContributions

theorem fines_split (t : Int) (h : 0 ≤ t) : erseShareOfFines t + stateShareOfFines t = t ∧
    100 * erseShareOfFines t ≤ 40 * t ∧ 40 * t < 100 * erseShareOfFines t + 100 := by
  unfold stateShareOfFines erseShareOfFines
  omega

theorem quarterly_remainder (a : Int) (h : 0 ≤ a) : 4 * quarterlyInstalment a ≤ a ∧ a < 4 * quarterlyInstalment a + 4 := by
  unfold quarterlyInstalment
  omega

/-- The two sectors' shares never exceed the surplus (the cents lost to rounding stay unallocated). -/
theorem surplusShare_le (s c1 c2 : Int) (hs : 0 ≤ s) (h1 : 0 ≤ c1) (h2 : 0 ≤ c2) (ht : 0 < c1 + c2) :
    surplusShare s c1 (c1 + c2) + surplusShare s c2 (c1 + c2) ≤ s := by
  unfold surplusShare
  have e1 : (s * c1 / (c1 + c2)) * (c1 + c2) ≤ s * c1 := Int.ediv_mul_le _ (by omega)
  have e2 : (s * c2 / (c1 + c2)) * (c1 + c2) ≤ s * c2 := Int.ediv_mul_le _ (by omega)
  have : (s * c1 / (c1 + c2) + s * c2 / (c1 + c2)) * (c1 + c2) ≤ s * (c1 + c2) := by
    have h3 : s * (c1 + c2) = s * c1 + s * c2 := Int.mul_add _ _ _
    have h4 : (s * c1 / (c1 + c2) + s * c2 / (c1 + c2)) * (c1 + c2)
        = s * c1 / (c1 + c2) * (c1 + c2) + s * c2 / (c1 + c2) * (c1 + c2) := Int.add_mul _ _ _
    omega
  exact Int.le_of_mul_le_mul_right this ht

/-! ### Anexo, art. 51, 52 and 58 -/

/-- Source: DL 97/2002 [anexo] art. 51 n.º 2 (vigor 2013-06-26). The budget and plans are submitted to the opinions of both the consultative council and the sole auditor before being sent for approval. -/
def budgetSubmissionComplete (consultativeOpinion fiscalOpinion : Bool) : Bool := consultativeOpinion && fiscalOpinion

/-- Source: DL 97/2002 [anexo] art. 51 n.º 3 (vigor 2013-06-26). The finance and energy ministers have 60 days to approve the budget. -/
def budgetApprovalDeadline (received : Date) : Date := Date.addDays received 60

/-- Source: DL 97/2002 [anexo] art. 51 n.º 3 (vigor 2013-06-26). The budget is tacitly approved under art. 58 n.º 3 when no decision comes within the 60 days. -/
def budgetTacitlyApproved (received now : Date) (expressDecision : Option Date) : Bool :=
  tacitlyApproved received now expressDecision

/-- Source: DL 97/2002 [anexo] art. 52 n.º 1 (vigor 2013-06-26). The year-end report and accounts are submitted to the opinions of the sole auditor and the consultative council. -/
def accountsSubmissionComplete (fiscalOpinion consultativeOpinion : Bool) : Bool := fiscalOpinion && consultativeOpinion

/-- Source: DL 97/2002 [anexo] art. 52 n.º 3 (vigor 2013-06-26). If expenses exceeded the budget, the board must justify the deviations. -/
def deviationJustificationRequired (budgeted executed : Cents) : Bool := decide (budgeted < executed)

/-- Source: DL 97/2002 [anexo] art. 52 n.º 4 (vigor 2013-06-26). The report and accounts for `year` are sent to the ministers by 31 March of the following year. -/
def accountsSendingDeadline (year : Nat) : Date := ⟨year + 1, 3, 31⟩

/-- Source: DL 97/2002 [anexo] art. 52 n.º 4 (vigor 2013-06-26). Sent on time iff not after 31 March of the following year. -/
def accountsSentInTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ accountsSendingDeadline year)

/-- Source: DL 97/2002 [anexo] art. 52 n.º 4 (vigor 2013-06-26). The ministers have 60 days to approve the report and accounts. -/
def accountsApprovalDeadline (received : Date) : Date := Date.addDays received 60

/-- Source: DL 97/2002 [anexo] art. 52 n.º 4 (vigor 2013-06-26). The accounts are tacitly approved under art. 58 n.º 3 when no decision comes within the 60 days. -/
def accountsTacitlyApproved (received now : Date) (expressDecision : Option Date) : Bool :=
  tacitlyApproved received now expressDecision

/-- Source: DL 97/2002 [anexo] art. 58 n.º 3 (vigor 2013-06-26). Approvals are tacitly granted after 60 days from receipt with no express decision. -/
def approvalTacitlyGranted (received now : Date) (expressDecision : Option Date) : Bool :=
  tacitlyApproved received now expressDecision

/-- Source: DL 97/2002 [anexo] art. 58 n.º 4 (vigor 2013-06-26). An approval may be refused only by a reasoned decision based on illegality, prejudice to ERSE's aims or the public interest, or an unfavourable opinion of the consultative council. -/
def refusalValid (reasoned illegality prejudice unfavourableOpinion : Bool) : Bool :=
  reasoned && (illegality || prejudice || unfavourableOpinion)

/-- Source: DL 97/2002 [anexo] art. 58 n.º 5 (vigor 2013-06-26). Acts needing prior authorization of the finance and energy ministers. -/
inductive AuthorizedAct
  | immovablePropertyTransaction | donationInheritanceOrLegacy | newDeconcentratedDelegation | other
  deriving DecidableEq, Repr

/-- Source: DL 97/2002 [anexo] art. 58 n.º 5 (vigor 2013-06-26). Without prior authorization, such an act is legally ineffective. -/
def legallyEffective (act : AuthorizedAct) (priorAuthorization : Bool) : Bool :=
  match act with
  | .other => true
  | _ => priorAuthorization

theorem tacit_needs_sixty_days (r n : Date) (d : Option Date) (h : tacitlyApproved r n d = true) :
    Date.addDays r 60 < n := by
  simp [tacitlyApproved] at h
  exact h.1

/-- On the 60th day itself there is no tacit approval yet. -/
theorem tacit_not_on_day_sixty (r : Date) (d : Option Date) :
    tacitlyApproved r (Date.addDays r 60) d = false := by
  have : ¬ (Date.addDays r 60 < Date.addDays r 60) := Nat.lt_irrefl _
  simp [tacitlyApproved, this]

/-- An express decision before the deadline blocks tacit approval. -/
theorem express_decision_blocks_tacit (r n d : Date) (h : ¬ (Date.addDays r 60 < d)) :
    tacitlyApproved r n (some d) = false := by
  simp [tacitlyApproved, h]

theorem unauthorized_act_ineffective (a : AuthorizedAct) (h : a ≠ .other) : legallyEffective a false = false := by
  cases a <;> simp_all [legallyEffective]

end Law.Acts.DL_97_2002.P001
