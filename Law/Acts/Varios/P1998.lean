import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1998: assorted portarias (trainee evaluation, doctoral medical interns, court fees for
# high-volume litigant companies, travel-agency guarantee fund, simplified land information, SNS user charges,
# SEF uniforms, pharmacy opening hours)

## Articles formalized
* Portaria 1211/2006 art. 14 (final evaluation of local-government trainees: 3 to 5 objectives graded 5/3/1,
  competences 1..5, two simple averages, pass at 2,5 without rounding).
* Portaria 172/2008 anexo arts. 4 (recognition as interno doutorando, 30-day communication), 5 (supplementary period
  up to three years, total hours equal to the specialty's), 9 (48 h weekly ceiling, exclusivity, teaching exception),
  10 (pay pro rata of 42 h = 100 %, subsidy of 50 % of a doctoral grant).
* Portaria 200/2011 arts. 1 (yearly list of companies with more than 200 actions, notice bands, 10-day complaint,
  effect of the complaint, civil claims in criminal proceedings not counted, publication on 15 February),
  2 (self-liquidation until 15 February of the following year), 4 (10 days to pay the remainder).
* Portaria 224/2011 anexo arts. 5 (EUR 2 500 single contribution, top-up below EUR 3 000 000 up to EUR 4 000 000,
  30 days), 6 (three routes to trigger the FGVT, 10-day notice to the agency, 60-day / contractual filing period,
  payment on route c) only after an upholding arbitral decision), 7 (15-day repayment, subrogation with interest),
  9 (own revenues first), 12 n.º 2 and n.º 1 c) (binding signatures, plan by 30 January).
* Portaria 54/2011 arts. 5 (one-year validity, renewal by equal periods before expiry), 7 n.º 2 (surcharge = actual
  cost capped at 50 % of the art. 6 fee, per property).
* Portaria 306-A/2011 art. 4 (when the user charge is due, 10-day payment after notice, refund on no-show only if
  justified by reasons not attributable to the user).
* Portaria 110/2011 decreto art. 3 (entry into force, three-year transition for non-regulation items) and anexo art. 3
  (situations in which the uniform may not be worn).
* Portaria 277/2012 art. 2 (pharmacy opening hours: 44 h minimum, mandatory weekday windows, 40 h regimes).

## Modelling choices and readings
* None of these portarias says how to count. The end of a period for an act or a payment, and a date
  named for one, pass from a Sunday or holiday to the next working day (Código Civil, arts. 279 e)
  and 296); in the other reading they stay where they fall. Something is missing only after that.
  - Two dates do not pass. 200/2011 art. 1 n.º 5 fixes the day of the publication («no dia 15 de
    fevereiro»), and not a last day for it. 54/2011 art. 5 n.º 2 has the renewal by the end
    of the validity, which is a duration. In the other reading both pass.
  - 200/2011 art. 1 n.º 2 (complaint to the DGAJ) and 172/2008 art. 4 n.º 3 (notice by ACSS) belong
    to an administrative procedure and count working days (CPA, art. 87). The other reading counts
    consecutive days.
  - 200/2011 art. 4 n.º 2: the court office gives the notice, so the 10 days are those of the civil
    procedure (`fimProcessual`), which stop in the judicial holidays unless the case is urgent.
  - 224/2011 arts. 5 n.º 3 and 7 n.º 1 and 306-A/2011 art. 4 n.º 4 are payments: consecutive days.
    The 15 days are counted to the letter; in the other reading they are two weeks (Código Civil,
    art. 279 d)).
* 1211/2006: averages are compared exactly by cross-multiplication: final ≥ 2,5 ⟺ avgObj + avgComp ≥ 5 ⟺
  sumObj·nComp + sumComp·nObj ≥ 5·nObj·nComp. Lists outside 3..5 objectives or with competence grades outside 1..5
  are invalid evaluations (not approved).
* 172/2008 art. 5: "até ao máximo de três anos" is in months (≤ 36). Art. 10: pay is kept exact as
  `base * hours` in units of 1/42 cent; "horas efectivamente prestadas" is the caller's input.
* 200/2011: a company is listed with more than 200 actions (n.º 1 a)); the notice states one of the two bands of
  n.º 1 b) («entre 200 e 500» read as ≤ 500, or «mais de 500»). Civil claims in criminal proceedings are subtracted
  before counting (n.º 4). During a pending complaint the prior-year regime applies (n.º 3).
* 224/2011: amounts in cents; the per-agency top-up comes from the quadro único of DL 17/2018 (not in this batch) and
  is an input. Art. 9 (own revenues first) is read as qualifying art. 5 n.º 2.
* 54/2011 art. 5: one year from `issue` ends on the same day and month of the next year, or on 28
  February; each renewal adds one year.
* 110/2011: entry into force the day after publication (2011-03-16), i.e. 2011-03-17; the transition ends on
  2014-03-17 (anniversary reading); from then on, items not in the regulation are allowed only if created by despacho
  or if the period was altered by despacho (n.º 3).
* 277/2012: times in minutes from midnight, days 0 = Monday … 6 = Sunday. The n.º 2 windows are required also for
  n.º 3 pharmacies (n.º 1 excepts n.os 3 and 4 only from the 44 h floor); "diurnos" is a `Bool` input.

## Findings
* `notice_never_states_complaint_band`: Portaria 200/2011 art. 1 uses two bands that do not match.
  The notice of n.º 1 b) says «entre 200 e 500 ou mais de 500», but n.º 2 gives the complaint to
  companies «notificadas nos termos do número anterior como tendo intentado entre 200 e 300 acções,
  procedimentos ou execuções», a band that no notice states. The transitional art. 5 c) used «entre
  200 e 500». The right to complain can still be exercised: it can be measured by the actual number
  of actions, which the company knows (`mayComplainPurposive`).

## Notes (not findings)
* `may_complain_literal_eq_false` only shows that no notice has the band of 200/2011 art. 1 n.º 2,
  and `same_notice_different_complaint_right` that companies with 250 and 400 actions get the same
  notice and only the first can complain. Neither is a defect: the numbers of actions are different.
* RCP (DL 34/2008 anexo3) art. 13 n.º 3 applies tabela I-C from «200 ou mais» actions, while its own n.º 5 and this
  portaria list only companies with «mais de 200»; a company with exactly 200 is under I-C by n.º 3 but never listed
  nor obliged to self-liquidate by art. 2 (`exactly_200_unlisted`). The gap is in the RCP itself, outside this batch.
* 200/2011 art. 1 n.º 3 «nos casos em que a decisão não seja a de deferimento do recurso» (complaint called recurso)
  is a drafting slip; the prior-year regime is applied during pendency.
* 224/2011 art. 9 «FVGT» is a typo for FGVT. Art. 5 n.º 2 alone would notify agencies whenever the fund is below
  EUR 3 000 000; art. 9 n.º 1 notifies them only if own revenues are insufficient (`own_revenues_spare_agencies`).
  Art. 9 is the specific rule, so no conflict.
* 172/2008 art. 10: if all the up-to-48 weekly hours of art. 9 counted as "prestadas", pay would exceed 100 %
  (`pay_above_full_at_48h`); art. 10 more plausibly counts only medical-service hours, so this is a note.
* 1211/2006: a trainee who attains no objective passes with competences averaging 4 (`pass_without_any_objective`).

## Left out
1211/2006 n.os 1, 4, 10, 11 (form, certificate, BEP); 172/2008 art. 4 n.º 5 and art. 10 n.os 3, 4 (appeal body,
optional funding); 200/2011 art. 1 n.º 6 (list updates) and art. 4 n.º 3 (judge's discretion); 224/2011 art. 12
n.º 1 other competences; 54/2011 art. 7 n.º 1 (protocols); 306-A/2011 art. 4 n.os 2, 3, 5 (collection logistics).
-/

namespace Law.Acts.Varios.P1998

open Law
open Law.Prazos (addMonths emFalta fimDiasUteis fimDoPrazo fimProcessual passaFim)

/-! ## Portaria 1211/2006 art. 14 — trainee final evaluation -/

/-- Source: Portaria 1211/2006 [corpo] art. 14 n.º 5 (vigor 2008-04-16). Three levels of attainment of an objective. -/
inductive ObjLevel | total | partly | notAttained
  deriving DecidableEq, Repr

/-- Source: Portaria 1211/2006 [corpo] art. 14 n.º 5 (vigor 2008-04-16). Grade of each level: 5, 3, 1. -/
def ObjLevel.grade : ObjLevel → Nat
  | .total => 5 | .partly => 3 | .notAttained => 1

structure TraineeEval where
  objectives : List ObjLevel
  competences : List Nat
  deriving Repr

/-- Source: Portaria 1211/2006 [corpo] art. 14 n.º 3 (vigor 2008-04-16). Between three and five objectives; competences graded 1..5 in whole numbers (n.º 6). -/
def TraineeEval.valid (e : TraineeEval) : Bool :=
  3 ≤ e.objectives.length && e.objectives.length ≤ 5 &&
  !e.competences.isEmpty && e.competences.all (fun g => 1 ≤ g && g ≤ 5)

def TraineeEval.sumObj (e : TraineeEval) : Nat := (e.objectives.map ObjLevel.grade).foldl (· + ·) 0
def TraineeEval.sumComp (e : TraineeEval) : Nat := e.competences.foldl (· + ·) 0

/-- Source: Portaria 1211/2006 [corpo] art. 14 n.º 9 (vigor 2008-04-16). Approved iff the mean of the two simple averages (n.os 7, 8) is ≥ 2,5 with no rounding, compared exactly. -/
def TraineeEval.approved (e : TraineeEval) : Bool :=
  e.valid &&
  decide (5 * e.objectives.length * e.competences.length ≤
          e.sumObj * e.competences.length + e.sumComp * e.objectives.length)

/-- No objective attained, competences averaging 4: the trainee passes. -/
theorem pass_without_any_objective :
    (TraineeEval.mk [.notAttained, .notAttained, .notAttained] [4, 4, 4, 4]).approved = true := by decide

/-- All objectives partially attained (average 3) fails when competences average below 2. -/
theorem partial_objectives_can_fail :
    (TraineeEval.mk [.partly, .partly, .partly] [1, 2, 2]).approved = false := by decide

/-- "Sem arredondamento": a final classification of 2,475 (2,5 at one decimal) fails. -/
theorem no_rounding_up :
    (TraineeEval.mk [.partly, .partly, .partly, .notAttained, .notAttained] [3, 3, 3, 2]).approved = false := by
  decide

/-! ## Portaria 172/2008 anexo — doctoral medical interns -/

structure DoctoralRequest where
  establishmentHeadAgrees : Bool
  serviceDirectorAgrees : Bool
  supervisorHeard : Bool
  admittedToPhD : Bool
  deriving Repr

/-- Source: Portaria 172/2008 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The intern may send the documents to ACSS once both agreements are obtained, the supervisor heard, and admission to a PhD programme obtained. -/
def DoctoralRequest.mayApply (r : DoctoralRequest) : Bool :=
  r.establishmentHeadAgrees && r.serviceDirectorAgrees && r.supervisorHeard && r.admittedToPhD

/-- Source: Portaria 172/2008 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Recognition is automatic once ACSS accepts the documents. -/
def recognised (r : DoctoralRequest) (documentsAccepted : Bool) : Bool := r.mayApply && documentsAccepted

/-- Source: Portaria 172/2008 [anexo] art. 4 n.º 3 (vigor 1900-01-01). The intern and the
establishment are informed of the recognition within 30 working days. -/
def recognitionNoticeInTime (recognition notice : Date) : Bool :=
  decide (recognition ≤ notice) && decide (notice ≤ fimDiasUteis recognition 30)

/-- Source: Portaria 172/2008 [anexo] art. 5 n.os 1–3 (vigor 1900-01-01). The supplementary period is at most three years (36 months), approved by ACSS, and at its end total medical hours equal the specialty's total. -/
def supplementaryPeriodOk (months : Nat) (approvedByACSS : Bool) (hoursDone specialtyHours : Nat) : Bool :=
  decide (months ≤ 36) && approvedByACSS && decide (hoursDone = specialtyHours)

/-- Source: Portaria 172/2008 [anexo] art. 9 n.os 1, 2 (vigor 1900-01-01). At most 48 h per week of joint training, exclusive dedication, and no other public function except teaching. -/
def scheduleOk (weeklyHours : Nat) (exclusive : Bool) (otherPublicFunction isTeaching : Bool) : Bool :=
  decide (weeklyHours ≤ 48) && exclusive && (!otherPublicFunction || isTeaching)

/-- Source: Portaria 172/2008 [anexo] art. 10 n.º 1 (vigor 2010-07-10). Pay = base (art. 20 DL 203/2004) × hours / 42, kept exact in units of 1/42 cent. -/
def doctoralPayTimes42 (base : Cents) (hours : Nat) : Int := base * hours

/-- Source: Portaria 172/2008 [anexo] art. 10 n.º 2 (vigor 2010-07-10). Monthly subsidy of 50 % of a national doctoral grant (10⁻⁵ cent). -/
def doctoralSubsidy (grant : Cents) : Int := scaled grant 50000

theorem pay_full_at_42h (base : Cents) : doctoralPayTimes42 base 42 = 42 * base := by
  unfold doctoralPayTimes42; simp [Int.mul_comm]

/-- If all 48 hours allowed by art. 9 counted, pay would exceed 100 %. -/
theorem pay_above_full_at_48h (base : Cents) (h : 0 < base) :
    42 * base < doctoralPayTimes42 base 48 := by
  unfold doctoralPayTimes42; unfold Cents at *; omega

/-! ## Portaria 200/2011 — companies with high litigation volume -/

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 4 (vigor 2018-09-30). Civil claims in criminal proceedings are not counted. -/
def countedActions (filed civilInCriminal : Nat) : Nat := filed - civilInCriminal

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 1 a) (vigor 2018-09-30). Listed: more than 200 actions in the previous calendar year. -/
def listed (count : Nat) : Bool := decide (200 < count)

/-- A band stated in a notice: lower bound and optional upper bound. -/
structure Band where
  lo : Nat
  hi : Option Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 1 b) (vigor 2018-09-30). The notice states «entre 200 e 500» or «mais de 500». -/
def noticeBand (count : Nat) : Band := if count ≤ 500 then ⟨200, some 500⟩ else ⟨500, none⟩

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 2 (vigor 2018-09-30). The band that opens the complaint: notified as «entre 200 e 300». -/
def complaintBand : Band := ⟨200, some 300⟩

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 2 (vigor 2018-09-30). Only to compare: may complain
if the notice itself stated 200–300. -/
def mayComplainLiteral (count : Nat) : Bool := listed count && decide (noticeBand count = complaintBand)

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 2 (vigor 2018-09-30). The rule applied: may
complain if the actual count is at most 300. -/
def mayComplainPurposive (count : Nat) : Bool := listed count && decide (count ≤ 300)

/-- Finding (bands that do not match): no notice states the band of 200 to 300 actions that n.º 2
uses. -/
theorem notice_never_states_complaint_band (count : Nat) : noticeBand count ≠ complaintBand := by
  unfold noticeBand complaintBand; split <;> simp

/-- Not a finding (see the header notes): the right to complain follows the actual count. -/
theorem may_complain_literal_eq_false (count : Nat) : mayComplainLiteral count = false := by
  simp [mayComplainLiteral, notice_never_states_complaint_band]

/-- Not a finding (see the header notes): the same notice serves companies above and below 300
actions. -/
theorem same_notice_different_complaint_right :
    noticeBand 250 = noticeBand 400 ∧ mayComplainPurposive 250 = true ∧ mayComplainPurposive 400 = false := by
  decide

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 1 a), b), n.º 5 (vigor 2018-09-30). List by 15
January and notices by 25 January, or the next working day; publication on 15 February of `y`. -/
def listDeadline (y : Nat) : Date := passaFim ⟨y, 1, 15⟩
def noticeDeadline (y : Nat) : Date := passaFim ⟨y, 1, 25⟩
def publicationDate (y : Nat) : Date := ⟨y, 2, 15⟩

/-- 25 January 2026 was a Sunday. -/
example : listDeadline 2026 = ⟨2026, 1, 15⟩ ∧ noticeDeadline 2026 = ⟨2026, 1, 26⟩ := by
  decide +kernel

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 2 (vigor 2018-09-30). The complaint is filed within
10 working days of the notice. -/
def complaintInTime (notice filed : Date) : Bool :=
  decide (notice ≤ filed) && decide (filed ≤ fimDiasUteis notice 10)

/-- Notified on Friday, 23 January 2026: the ten working days end on 6 February. -/
example : [6, 7].map (fun d => complaintInTime ⟨2026, 1, 23⟩ ⟨2026, 2, d⟩) = [true, false] := by
  decide +kernel

/-- Source: Portaria 200/2011 [corpo] art. 1 n.º 3 (vigor 2018-09-30). Whether tables I-C / II-B apply: a pending complaint suspends them and the prior-year regime applies; after the decision they apply unless it upheld the complaint. -/
def tablesICApply (count : Nat) (complained decisionNotified decisionUpheld priorYearIC : Bool) : Bool :=
  if !listed count then false
  else if complained && !decisionNotified then priorYearIC
  else if complained then !decisionUpheld
  else true

/-- Source: Portaria 200/2011 [corpo] art. 2 (vigor 1900-01-01). A company on the list published in year `y` must self-liquidate under I-C / II-B for proceedings filed from publication until 15 February of `y+1`. -/
def mustSelfLiquidate (onList : Bool) (y : Nat) (filed : Date) : Bool :=
  onList && decide (publicationDate y ≤ filed) && decide (filed ≤ (⟨y + 1, 2, 15⟩ : Date))

/-- Source: Portaria 200/2011 [corpo] art. 4 n.º 2 (vigor 1900-01-01). When self-liquidation was
short and the remainder was not paid within 10 days of the notice, the fee is deemed unpaid. -/
def feeDeemedUnpaid (correctlyLiquidated urgente : Bool) (notice hoje : Date)
    (remainderPaid : Option Date) : Bool :=
  !correctlyLiquidated && emFalta (fimProcessual urgente notice 10) hoje remainderPaid

/-- Notified on Thursday, 5 March 2026: the ten days end on Sunday the 15th and pass to the 16th.
Nothing is missing before the 17th, and a payment of the 16th is in time. -/
example : [16, 17].map (fun d => feeDeemedUnpaid false false ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩ none) =
      [false, true] ∧
    feeDeemedUnpaid false false ⟨2026, 3, 5⟩ ⟨2026, 4, 1⟩ (some ⟨2026, 3, 16⟩) = false := by
  decide +kernel

/-- Source: DL 34/2008 [anexo3] art. 13 n.º 3 (vigor 2011-05-13). RCP: tabela I-C applies to a company with «200 ou mais» actions in the previous year. -/
def rcpTableIC (count : Nat) : Bool := decide (200 ≤ count)

theorem exactly_200_unlisted : rcpTableIC 200 = true ∧ listed 200 = false := by decide

/-! ## Portaria 224/2011 anexo — travel and tourism guarantee fund (FGVT) -/

/-- Source: Portaria 224/2011 [anexo] art. 5 n.º 1 (vigor 2019-09-20). Single contribution of EUR 2 500 on registration in the RNAVT. -/
def initialContribution : Cents := 250000

/-- Source: Portaria 224/2011 [anexo] art. 5 n.º 2 (vigor 2019-09-20). Top-up trigger EUR 3 000 000 and target minimum EUR 4 000 000. -/
def topUpTrigger : Cents := 300000000
def fundMinimum : Cents := 400000000

/-- Source: Portaria 224/2011 [anexo] art. 5 n.º 2 (vigor 2019-09-20). Art. 5 alone: agencies notified whenever the fund falls below EUR 3 000 000. -/
def art5Triggered (fund : Cents) : Bool := decide (fund < topUpTrigger)

/-- Source: Portaria 224/2011 [anexo] art. 9 n.º 1 (vigor 2019-09-20). Agencies are notified only when the fund is below EUR 3 000 000 and own revenues cannot bring it to EUR 4 000 000. -/
def agenciesNotified (fund ownRevenues : Cents) : Bool :=
  decide (fund < topUpTrigger) && decide (fund + ownRevenues < fundMinimum)

theorem agenciesNotified_implies_art5 (f r : Cents) : agenciesNotified f r = true → art5Triggered f = true := by
  simp [agenciesNotified, art5Triggered]; intro h _; exact h

theorem own_revenues_spare_agencies :
    art5Triggered 290000000 = true ∧ agenciesNotified 290000000 110000000 = false := by decide

/-- Source: Portaria 224/2011 [anexo] art. 5 n.º 3 (vigor 2019-09-20). The top-up (amount per DL
17/2018 tier, an input) is paid within 30 days of the notice, with access to the IES. -/
def topUpInTime (notice paid : Date) (iesGiven : Bool) : Bool :=
  decide (notice ≤ paid) && decide (paid ≤ fimDoPrazo notice 30) && iesGiven

/-- Notified on 13 February 2026: the 30 days end on Sunday, 15 March. -/
example : [16, 17].map (fun d => topUpInTime ⟨2026, 2, 13⟩ ⟨2026, 3, d⟩ true) =
    [true, false] := by
  decide +kernel

/-- Source: Portaria 224/2011 [anexo] art. 6 n.º 1 (vigor 2019-09-20). Three alternative bases for a claim. -/
inductive ClaimBasis | finalJudgment | apavtOmbudsman (onRALList : Bool) | arbitralCommission
  deriving DecidableEq, Repr

/-- Source: Portaria 224/2011 [anexo] art. 6 n.º 3 (vigor 2019-09-20). A route c) request is filed within 60 days, or the contractual period when longer. -/
def routeCFilingDays (contractDays : Nat) : Nat := max 60 contractDays

/-- Source: Portaria 224/2011 [anexo] arts. 6 n.os 1, 2, 4 (vigor 2019-09-20). The FGVT pays only for an agency that contributed, after the agency failed to pay within the 10-day notice, on a valid basis; on route c) only after an arbitral decision upholding the claim (totally or partly). -/
def fgvtPays (agencyContributed : Bool) (basis : ClaimBasis) (agencyPaidWithin10Days : Bool)
    (filedInTime arbitralUpheld : Bool) : Bool :=
  agencyContributed && !agencyPaidWithin10Days &&
  match basis with
  | .finalJudgment => true
  | .apavtOmbudsman onList => onList
  | .arbitralCommission => filedInTime && arbitralUpheld

/-- Source: Portaria 224/2011 [anexo] art. 7 n.º 1 (vigor 2019-09-20). The agency repays within 15
days of the FGVT payment. -/
def repaymentDeadline (fgvtPayment : Date) : Date := passaFim (fgvtPayment.addDays 15)

/-- Source: Portaria 224/2011 [anexo] art. 7 n.º 2 (vigor 2019-09-20). Without repayment in time the
FGVT is subrogated, and default interest runs from the end of that period. -/
def subrogated (fgvtPayment hoje : Date) (repaid : Option Date) : Bool :=
  emFalta (repaymentDeadline fgvtPayment) hoje repaid

/-- Paid on 28 February 2026: the 15 days end on Sunday, 15 March, and the FGVT is subrogated only
from the 17th. -/
example : [16, 17].map (fun d => subrogated ⟨2026, 2, 28⟩ ⟨2026, 3, d⟩ none) = [false, true] := by
  decide +kernel

/-- Source: Portaria 224/2011 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The FGVT is bound by the signatures of the president and another member of the general council. -/
def fgvtBound (presidentSigned : Bool) (otherMemberSignatures : Nat) : Bool :=
  presidentSigned && decide (1 ≤ otherMemberSignatures)

/-- Source: Portaria 224/2011 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). The technical and financial plan is prepared by 30 January of each year. -/
def planInTime (y : Nat) (d : Date) : Bool := decide (d ≤ passaFim ⟨y, 1, 30⟩)

/-! ## Portaria 54/2011 — simplified land information -/

/-- Source: Portaria 54/2011 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Available for one year, renewable by equal periods. -/
def ipsExpiry (issue : Date) (renewals : Nat) : Date := addMonths issue (12 * (renewals + 1))

/-- One issued on 29 February 2024 lasts until 28 February 2025. -/
example : ipsExpiry ⟨2024, 2, 29⟩ 0 = ⟨2025, 2, 28⟩ := by decide

/-- Source: Portaria 54/2011 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A renewal must occur by the end of the current period. -/
def renewalAllowed (issue : Date) (renewalsSoFar : Nat) (d : Date) : Bool := decide (d ≤ ipsExpiry issue renewalsSoFar)

/-- Source: Portaria 54/2011 [corpo] art. 7 n.º 2 (vigor 2023-09-01). Surcharge per property for special IT access = actual cost, capped at 50 % of the art. 6 fee (an input). -/
def protocolSurcharge (specialIT : Bool) (actualCost fee : Cents) : Cents :=
  if specialIT then min actualCost (fee / 2) else 0

theorem surcharge_cap (s : Bool) (c f : Cents) : protocolSurcharge s c f ≤ f / 2 ∨ s = false := by
  cases s
  · exact Or.inr rfl
  · left; simp only [protocolSurcharge, if_true]; exact Int.min_le_right _ _

/-! ## Portaria 306-A/2011 art. 4 — collection of user charges -/

/-- Source: Portaria 306-A/2011 [decreto] art. 4 n.º 4 (vigor 1900-01-01). When not collected at the act, the user is notified at once and must pay within 10 days. -/
def userChargePaidInTime (due : Date) (paid : Date) : Bool := decide (paid ≤ fimDoPrazo due 10)

/-- Source: Portaria 306-A/2011 [decreto] art. 4 n.º 6 (vigor 1900-01-01). On a no-show after payment, refund only if the absence is justified by reasons not attributable to the user. -/
def refundOnNoShow (justified notAttributable : Bool) : Bool := justified && notAttributable

/-! ## Portaria 110/2011 — SEF uniforms -/

/-- Source: Portaria 110/2011 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Entry into force the day after publication (2011-03-16). -/
def uniformEntryIntoForce : Date := (⟨2011, 3, 16⟩ : Date).addDays 1

/-- Source: Portaria 110/2011 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Three-year transition from entry into force. -/
def transitionEnd : Date := ⟨uniformEntryIntoForce.y + 3, uniformEntryIntoForce.m, uniformEntryIntoForce.d⟩

/-- Source: Portaria 110/2011 [decreto] art. 3 n.os 2, 3 (vigor 1900-01-01). A non-regulation item may be worn during the transition, or later if created by despacho or the period was altered by despacho. -/
def nonRegulationItemAllowed (d : Date) (createdByDespacho periodAltered : Bool) : Bool :=
  decide (d < transitionEnd) || createdByDespacho || periodAltered

theorem transitionEnd_date : transitionEnd = ⟨2014, 3, 17⟩ := by decide

structure UniformSituation where
  nonServiceDemonstration : Bool
  suspended : Bool
  disciplinaryInactivity : Bool
  imprisoned : Bool
  incapableDetachedOrRetired : Bool
  onLeaveOrHoliday : Bool
  offDutyBeyondCommute : Bool
  authorisedBySuperior : Bool
  onSecondment : Bool
  deriving Repr

/-- Source: Portaria 110/2011 [anexo] art. 3 (vigor 2015-01-01). Uniform may not be worn in any situation a)–h); g) yields to superior authorisation. -/
def uniformForbidden (s : UniformSituation) : Bool :=
  s.nonServiceDemonstration || s.suspended || s.disciplinaryInactivity || s.imprisoned ||
  s.incapableDetachedOrRetired || s.onLeaveOrHoliday ||
  (s.offDutyBeyondCommute && !s.authorisedBySuperior) || s.onSecondment

/-! ## Portaria 277/2012 art. 2 — pharmacy opening hours -/

/-- An opening interval in minutes from midnight. -/
abbrev Interval := Nat × Nat

/-- A weekly schedule: day 0 = Monday … 6 = Sunday. -/
abbrev Schedule := Nat → List Interval

def dayMinutes (s : Schedule) (d : Nat) : Nat := (s d).foldl (fun acc i => acc + (i.2 - i.1)) 0
def weekMinutes (s : Schedule) : Nat := (List.range 7).foldl (fun acc d => acc + dayMinutes s d) 0
def covers (s : Schedule) (d : Nat) (w : Interval) : Bool := (s d).any (fun i => i.1 ≤ w.1 && w.2 ≤ i.2)

/-- Source: Portaria 277/2012 [corpo] art. 2 n.º 2 a) (vigor 2026-06-06). Mandatory windows Monday–Friday 10–13 h and 15–19 h. -/
def generalWindows : List Interval := [(600, 780), (900, 1140)]

/-- Source: Portaria 277/2012 [corpo] art. 2 n.º 4 a) (vigor 2026-06-06). Windows for art. 57.º-A n.º 2 c) pharmacies: 10–12:30 h and 15–18:30 h. -/
def reducedWindows : List Interval := [(600, 750), (900, 1110)]

def coversWeekdays (s : Schedule) (ws : List Interval) : Bool :=
  (List.range 5).all (fun d => ws.all (covers s d))

/-- Source: Portaria 277/2012 [corpo] art. 2 n.os 1, 2 (vigor 2026-06-06). General regime: at least 44 h per week and the weekday windows covered. -/
def generalScheduleOk (s : Schedule) : Bool := decide (44 * 60 ≤ weekMinutes s) && coversWeekdays s generalWindows

/-- Source: Portaria 277/2012 [corpo] art. 2 n.º 3 (vigor 2026-06-06). Pharmacies in assistência farmacêutica: at least 40 h over daytime periods of every day except Sunday (n.º 2 windows still apply). -/
def assistanceScheduleOk (s : Schedule) (allDaytime : Bool) : Bool :=
  decide (40 * 60 ≤ weekMinutes s) && allDaytime && (s 6).isEmpty &&
  (List.range 6).all (fun d => !(s d).isEmpty) && coversWeekdays s generalWindows

/-- Source: Portaria 277/2012 [corpo] art. 2 n.º 4 (vigor 2026-06-06). Art. 57.º-A n.º 2 c) pharmacies: exactly 40 h with the reduced windows covered. -/
def reducedScheduleOk (s : Schedule) : Bool := decide (weekMinutes s = 40 * 60) && coversWeekdays s reducedWindows

def onlyWindows (ws : List Interval) : Schedule := fun d => if d < 5 then ws else []

/-- The mandatory windows give 35 h: opening only in them breaks the 44 h floor (9 h must be added elsewhere). -/
theorem general_windows_insufficient :
    weekMinutes (onlyWindows generalWindows) = 35 * 60 ∧ generalScheduleOk (onlyWindows generalWindows) = false := by
  decide

/-- The n.º 4 windows give 30 h of the required 40 h. -/
theorem reduced_windows_insufficient :
    weekMinutes (onlyWindows reducedWindows) = 30 * 60 ∧ reducedScheduleOk (onlyWindows reducedWindows) = false := by
  decide

end Law.Acts.Varios.P1998
