import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1995: DL 48-B/2024, DR 1/1994, DR 10/2009, DRR 16/2004/M, DRR 20/2010/A, DRR 15/2015/A,
# DRR 27/2020/A

## Articles formalized
* DL 48-B/2024 art. 5 (guaranteed progression to the 5.º and 7.º escalões; pay from the 1st day of the next
  month; 2024-01-01..2024-08-31 window; fallback requirements of n.º 4; bonus restriction of n.º 7; reduced
  training of n.º 8).
* DR 1/1994 arts. 2 (cohabitant of an unmarried beneficiary for more than two years), 6 (start of the survivor's
  pension: six months after the sentence becomes final).
* DR 10/2009 art. 8 n.º 2 (minimum reproduction scales per plan type).
* DRR 16/2004/M art. 12 n.º 2 (30-day deadline for the restructuring proposals).
* DRR 20/2010/A [anexo] arts. 10 (president: three-year renewable mandate, licenciatura), 11 (vogais: three-year
  mandate, no degree requirement), 12 n.º 4 (substitutive competence when most members are absent), 19 n.ºs 2–4
  (technical council: casting vote, five-day notice, self-convening by half the members), 30 n.º 4 (clinical and
  nursing directors: three-year commission, five-year preference).
* DRR 15/2015/A arts. 5 (liminar rejection, 90-day notification), 9 (conditional documents, three-year residence),
  11 (residence proof needed only within three years of the lease; US-military lease test; caducity), 12
  (10-day completion period), 14 (at least five working days), 16 (subsidy = Annex IV % of min(RMA, rent), paid by
  day 6, deduction), 17 (majorações, 30 % effort complement, RMB floor 1,5 × rent, 75 % cap).
* DRR 27/2020/A arts. 3 (agricultural works: 5 m roads, 1 % / 200 m² buildings, justified excess), 6 (agro-tourism:
  cumulative conditions, 500 m² enlargement, 110 % ceiling).

## Modelling choices and readings
* Administrative periods of DRR 15/2015/A (arts. 5 n.º 2, 12 n.º 2, 14 n.º 2) are counted under the CPA
  (`Law.Prazos.cpaEnd`, business days), parametric in the calendar `Cal` (Azores regional holidays can be added).
  Art. 5 n.º 2 does not say from when the 90 days run: the start is a parameter.
* DRR 16/2004/M art. 12 n.º 2 is an internal government deadline: calendar days from entry into force (a parameter).
* Year/month periods use `Law.Prazos.addMonths`. "Há mais de dois anos" (DR 1/1994 art. 2) is strict: exactly two
  years is not enough (`exactly_two_years_not_enough`).
* DR 10/2009 art. 8: a scale 1:N is "igual ou superior" to 1:K iff N ≤ K (larger scale = smaller denominator).
* DRR 15/2015/A art. 17: majorações are percentages of the n.º 1 subsidy and add up (not compound); the
  complementary majoração tops the subsidy up so that the tenant pays at most 30 % of the RMC on
  min(RMA, rent); RMB is floored at 1,5 × the contractual rent; RMC follows DLR 23/2009/A art. 28 n.º 2 (read from
  the DB: RMB minus 3/10 IAS for the first dependant, 1/10 for each other and 1/10 more per disabled dependant).
  Annex IV percentages and Annex V RMA are not in the article text: parameters. Amounts are exact (units of
  10⁻⁵ cent avoided by integer division by 100000 only where a percentage is applied).
* DRR 27/2020/A art. 6 n.ºs 3–4: the 500 m² limit applies to the total area after enlargement; the justified
  excess is capped at 110 % of the pre-existing area.

## Findings
None.

## Notes
* DRR 15/2015/A art. 17 n.º 4 expressly overrides n.º 2, so the 30 % effort target can fail when the 75 % cap
  binds (`cap_can_defeat_effort_target`); without dependants the 1,5 × floor means the complement alone never
  lifts the subsidy above 55 % of min(RMA, rent) (`complement_alone_le_55`) — consequences, not inconsistencies.
* DRR 27/2020/A art. 6: for a pre-existing area up to 454 m² the justified-excess route of n.º 4 adds nothing,
  since 110 % of it is below 500 m² (`justified_excess_idle_small`).
* DRR 27/2020/A art. 3 n.º 3 cites "alíneas d) e e) do número anterior", but n.º 2 has no alíneas; read as n.º 1
  d)–e), which "aqueles limites" confirms (drafting slip, no effect).
* DR 1/1994 art. 6: the six months run from the sentence, not from the death, so a timely request after a late
  sentence reaches back to the month after the death; one day late moves the start to the month after the request
  (`one_day_late_cliff`).
* DRR 20/2010/A art. 11: vogais have no academic requirement, unlike the president (art. 10 n.º 1).

## Left out
* DRR 20/2010/A art. 12 n.ºs 1–3, art. 19 n.º 1, art. 30 n.ºs 1–3, 5 (competences, no decidable condition); art. 10
  n.º 2 and art. 11 n.º 2 (pay fixed by despacho). DRR 15/2015/A art. 9 n.ºs 1–4, art. 11 n.ºs 2–3, 5, 7, 9 (list of
  documents without a condition). DR 10/2009 art. 8 n.º 1 (judgment).
-/

namespace Law.Acts.Varios.P1995

open Law
open Law.Prazos (addMonths Cal cpaEnd)

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

theorem firstOfNextMonth_after (t : Date) (hm : t.m ≤ 12) (hd : t.d ≤ 31) : t < firstOfNextMonth t := by
  unfold firstOfNextMonth
  split <;> (show Date.key _ < Date.key _; simp only [Date.key]; omega)

/-! ## DL 48-B/2024 art. 5 — progression rules during the recovery of service time -/

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Progression to the 5.º or 7.º escalão is
guaranteed (no vacancy) on the date the service time is complete, if the evaluation (incl. class observation when
compulsory) and training requirements of ECD art. 37 are met. -/
def guaranteedProgression (target : Nat) (evalOk obsOk trainingOk : Bool) : Bool :=
  (target == 5 || target == 7) && evalOk && obsOk && trainingOk

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Pay of the new escalão is due from the 1st day of
the month after the date the service time is complete. -/
def newPayFrom (completed : Date) : Date := firstOfNextMonth completed

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 3 (vigor 1900-01-01). N.ºs 1–2 extend to docentes in the national
vacancy lists and to those meeting the ECD art. 37 requirements between 1 January and 31 August 2024. -/
def extendedScope (inVacancyList : Bool) (requirementsMet : Option Date) : Bool :=
  inVacancyList ||
    (match requirementsMet with
     | some d => decide (⟨2024, 1, 1⟩ ≤ d) && decide (d ≤ (⟨2024, 8, 31⟩ : Date))
     | none => false)

/-- Mention of the performance evaluation. -/
inductive Mention | excelente | muitoBom | bom | regular | insuficiente
  deriving DecidableEq, Repr

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 4 a)-c), n.º 5 (vigor 1900-01-01). While time remains to recover, a
docente with the time module but missing requirements may use the last evaluation, the last class observation and
training hours not used in 2018–2024 (meeting DL 22/2014 art. 8); exempt from DL 22/2014 art. 9. -/
def requirementsWithFallback (timeToRecover : Bool) (evalOk obsOk trainingOk : Bool)
    (lastEvalOk lastObsOk unusedHours2018_2024Ok : Bool) : Bool :=
  (evalOk || (timeToRecover && lastEvalOk)) && (obsOk || (timeToRecover && lastObsOk)) &&
    (trainingOk || (timeToRecover && unusedHours2018_2024Ok))

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 7, n.º 9 a) (vigor 1900-01-01). The ECD art. 48 bonus is denied when the
reused last evaluation is Excelente or Muito Bom and the bonus was already used in a previous progression. -/
def bonusAllowed (reusedLastEval : Bool) (m : Mention) (bonusUsedBefore : Bool) : Bool :=
  !(reusedLastEval && (m == .excelente || m == .muitoBom) && bonusUsedBefore)

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Deferral of training/report by one school year:
the docente stays provisionally in the escalão, but pay of the new escalão is still due from the 1st day of the
month after completion of the time module. -/
def payFromWithDeferral (moduleCompleted : Date) (_deferred : Bool) : Date := firstOfNextMonth moduleCompleted

theorem deferral_does_not_delay_pay (d : Date) : payFromWithDeferral d true = newPayFrom d := rfl

/-- Source: DL 48-B/2024 [corpo] art. 5 n.º 8 (vigor 1900-01-01). Training required for progression while time
remains to recover, in minutes: 12 h 30 min in the 5.º escalão, 25 h in the others. -/
def trainingMinutes (step : Nat) : Nat := if step = 5 then 750 else 1500

theorem fifth_step_half (s : Nat) (h : s ≠ 5) : 2 * trainingMinutes 5 = trainingMinutes s := by
  simp [trainingMinutes, h]

/-! ## DR 1/1994 — de facto union (survivor's benefits) -/

/-- Civil status of the beneficiary at death. -/
inductive CivilStatus | married | judiciallySeparated | other
  deriving DecidableEq, Repr

/-- Source: DR 1/1994 [corpo] art. 2 (vigor 1900-01-01). The cohabitant is entitled when the beneficiary was not
married (or was judicially separated) and they had lived together as spouses for more than two years at death. -/
def cohabitantEligible (s : CivilStatus) (cohabStart death : Date) : Bool :=
  s != .married && decide (addMonths cohabStart 24 < death)

theorem exactly_two_years_not_enough (s : CivilStatus) (c : Date) :
    cohabitantEligible s c (addMonths c 24) = false := by
  have : ¬ (addMonths c 24 < addMonths c 24) := Nat.lt_irrefl _
  simp [cohabitantEligible, this]

theorem married_never (c d : Date) : cohabitantEligible .married c d = false := rfl

/-- Source: DR 1/1994 [corpo] art. 6 (vigor 1900-01-01). Survivor's pension starts on the 1st of the month after
the death if requested within six months of the sentence becoming final; otherwise on the 1st of the month after
the request. -/
def pensionStart (death finalSentence request : Date) : Date :=
  if request ≤ addMonths finalSentence 6 then firstOfNextMonth death else firstOfNextMonth request

theorem one_day_late_cliff :
    pensionStart ⟨2020, 1, 10⟩ ⟨2023, 3, 1⟩ ⟨2023, 9, 1⟩ = ⟨2020, 2, 1⟩ ∧
    pensionStart ⟨2020, 1, 10⟩ ⟨2023, 3, 1⟩ ⟨2023, 9, 2⟩ = ⟨2023, 10, 1⟩ := by decide

/-! ## DR 10/2009 art. 8 — reproduction scales -/

inductive PlanType | pdm | pu | pp
  deriving DecidableEq, Repr

/-- Source: DR 10/2009 [corpo] art. 8 n.º 2 a)-c) (vigor 1900-01-01). Reproduction at scale 1:`denom` is allowed:
PDM ≥ 1:25 000; PU ≥ 1:5000, or exceptionally ≥ 1:10 000; PP ≥ 1:2000. -/
def scaleAllowed (p : PlanType) (denom : Nat) (exceptional : Bool) : Bool :=
  match p with
  | .pdm => decide (denom ≤ 25000)
  | .pu => decide (denom ≤ 5000) || (exceptional && decide (denom ≤ 10000))
  | .pp => decide (denom ≤ 2000)

/-- Scales are nested: whatever suits a PP suits a PU, and whatever suits a PU suits a PDM. -/
theorem scales_nested (n : Nat) (e : Bool) :
    (scaleAllowed .pp n e = true → scaleAllowed .pu n e = true) ∧
    (scaleAllowed .pu n e = true → scaleAllowed .pdm n e = true) := by
  cases e <;> simp [scaleAllowed] <;> omega

/-! ## DRR 16/2004/M art. 12 -/

/-- Source: DRR 16/2004/M [corpo] art. 12 n.º 2 (vigor 1900-01-01). Proposals of regional regulatory decree must be
submitted to the Conselho do Governo Regional within 30 days of entry into force. -/
def restructuringDeadline (eif : Date) : Date := eif.addDays 30

def restructuringOnTime (eif submitted : Date) : Bool := decide (submitted ≤ restructuringDeadline eif)

/-! ## DRR 20/2010/A — USICorvo -/

inductive Degree | none | bacharelato | licenciatura | mestrado | doutoramento
  deriving DecidableEq, Repr

def Degree.rank : Degree → Nat
  | .none => 0 | .bacharelato => 1 | .licenciatura => 2 | .mestrado => 3 | .doutoramento => 4

/-- Source: DRR 20/2010/A [anexo] art. 10 n.º 1 (vigor 2015-08-22). The president needs at least a licenciatura;
three-year mandate, renewable (end date of a mandate starting at `start`). -/
def presidentEligible (d : Degree) : Bool := decide (d.rank ≥ Degree.rank .licenciatura)

/-- Source: DRR 20/2010/A [anexo] art. 10 n.º 1 (vigor 2015-08-22). End of the president's three-year mandate. -/
def presidentMandateEnd (start : Date) : Date := addMonths start 36

/-- Source: DRR 20/2010/A [anexo] art. 11 n.º 1 (vigor 2023-11-28). Vogais: three-year renewable mandate, chosen
from public workers or other workers; no academic requirement. -/
def vogalEligible (_d : Degree) : Bool := true

/-- Source: DRR 20/2010/A [anexo] art. 11 n.º 1 (vigor 2023-11-28). End of a vogal's three-year mandate. -/
def vogalMandateEnd (start : Date) : Date := addMonths start 36

theorem vogal_weaker (d : Degree) : presidentEligible d = true → vogalEligible d = true := fun _ => rfl
theorem bacharel_vogal_not_president :
    vogalEligible .bacharelato = true ∧ presidentEligible .bacharelato = false := by decide

/-- Source: DRR 20/2010/A [anexo] art. 12 n.º 4 (vigor 2023-11-28). The regional health secretary may exercise the
n.º 1 competences (substitutive tutelage) when most members of the board are absent or impeded. -/
def substitutionAllowed (members absentOrImpeded : Nat) : Bool := decide (2 * absentOrImpeded > members)

theorem half_absent_not_enough (n : Nat) : substitutionAllowed (2 * n) n = false := by
  simp [substitutionAllowed]

/-- Source: DRR 20/2010/A [anexo] art. 19 n.º 3 (vigor 1900-01-01). Ordinary monthly meeting convened by the
president at least five days in advance. -/
def meetingNoticeOk (convened meeting : Date) : Bool := decide (convened.addDays 5 ≤ meeting)

/-- Source: DRR 20/2010/A [anexo] art. 19 n.º 4 (vigor 1900-01-01). The technical council may also meet on the
initiative of at least half of its members. -/
def selfConvened (members initiators : Nat) : Bool := decide (2 * initiators ≥ members)

/-- Source: DRR 20/2010/A [anexo] art. 19 n.º 2 (vigor 1900-01-01). Votes: the president (elected by secret ballot)
has the casting vote in a tie. -/
def councilApproves (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (yes == no && presidentYes)

/-- Source: DRR 20/2010/A [anexo] art. 30 n.º 4 (vigor 1900-01-01). Clinical (nursing) director: a doctor (nurse),
appointed in commission of service for three years; five years of practice are a preference, not a condition. -/
def directorEligible (isClinical isDoctor isNurse : Bool) : Bool := if isClinical then isDoctor else isNurse

/-- Source: DRR 20/2010/A [anexo] art. 30 n.º 4 (vigor 1900-01-01). Preference for at least five years of practice. -/
def directorPreferred (isClinical isDoctor isNurse : Bool) (yearsPractice : Nat) : Bool :=
  directorEligible isClinical isDoctor isNurse && decide (yearsPractice ≥ 5)

/-- Source: DRR 20/2010/A [anexo] art. 30 n.º 4 (vigor 1900-01-01). End of the three-year commission. -/
def directorCommissionEnd (start : Date) : Date := addMonths start 36

/-! ## DRR 15/2015/A — housing rent support (Azores) -/

/-- Source: DRR 15/2015/A [decreto] art. 5 n.º 1 a)-d) (vigor 2020-10-13). Liminar rejection when any of: the
request is unintelligible; minimum residence not met; documents/clarifications not supplied in time; household
lacks the art. 3 idoneity conditions. -/
def liminarRejection (unintelligible : Bool) (residenceYears minResidenceYears : Nat)
    (docsMissingInTime idoneityFails : Bool) : Bool :=
  unintelligible || decide (residenceYears < minResidenceYears) || docsMissingInTime || idoneityFails

/-- Source: DRR 15/2015/A [decreto] art. 5 n.º 2 (vigor 2020-10-13). Notification of the rejection within at most
90 days (CPA count; starting day `s` as a day number, the article does not name the trigger). -/
def rejectionNoticeDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 90

/-- Source: DRR 15/2015/A [decreto] art. 9 n.º 6 b) (vigor 1900-01-01). The candidate must prove residence in the
Region for at least three years. -/
def residenceProofOk (residenceStart application : Date) : Bool :=
  decide (addMonths residenceStart 36 ≤ application)

/-- Source: DRR 15/2015/A [decreto] art. 9 n.º 5 d), n.º 6 c)-d) (vigor 1900-01-01). Conditional documents per
household member: non-filing certificate for members over 18 with no declared income; enrolment certificate for
students over 18; unemployment proof for the unemployed. -/
def conditionalDocs (age : Nat) (declaredIncome student unemployed : Bool) : List String :=
  (if age > 18 && !declaredIncome then ["certidão de não entrega de IRS"] else []) ++
  (if student && age > 18 then ["certificado de matrícula"] else []) ++
  (if unemployed then ["comprovativo de desemprego registado"] else [])

/-- Source: DRR 15/2015/A [decreto] art. 11 n.º 6 b) (vigor 2020-10-13). Proof of three years' residence is required
only if no more than three years have passed since the lease was signed. -/
def residenceDocRequired (leaseSigned application : Date) : Bool :=
  decide (application ≤ addMonths leaseSigned 36)

/-- Source: DRR 15/2015/A [decreto] art. 11 n.º 4 j) (vigor 2020-10-13). Social-security pay record of the last two
years for every household member aged 18 or more. -/
def payRecordRequired (age : Nat) : Bool := decide (age ≥ 18)

/-- Source: DRR 15/2015/A [decreto] art. 11 n.º 8 a) (vigor 2020-10-13). The dwelling counts as let to US military
if it was so let on 21 November 2012 or for nine months between 21 November 2011 and 2012. -/
def letToUSMilitary (letOn2012_11_21 : Bool) (monthsLetInWindow : Nat) : Bool :=
  letOn2012_11_21 || decide (monthsLetInWindow ≥ 9)

/-- Source: DRR 15/2015/A [decreto] art. 11 n.º 10 (vigor 2020-10-13). Failure to instruct a 2.nd/3.rd application or
renewal by the deadlines of art. 10 n.ºs 2–3 (a parameter) extinguishes the right. -/
def rightLapses (instructedOn : Option Date) (deadline : Date) : Bool :=
  match instructedOn with
  | some d => decide (deadline < d)
  | none => true

/-- Source: DRR 15/2015/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). Ten days to complete the application after
notice of a documentary non-conformity (CPA count from day `s`). -/
def completionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 10

/-- Source: DRR 15/2015/A [decreto] art. 14 n.º 2 (vigor 1900-01-01). The period fixed for evidence must be at least
five working days. -/
def evidencePeriodOk (workingDays : Nat) : Bool := decide (workingDays ≥ 5)

/-- Source: DRR 15/2015/A [decreto] art. 16 n.º 1-2 (vigor 2020-10-13). Monthly subsidy: Annex IV percentage
(`pct`, milli-percent) of the lesser of the zone's RMA (Annex V) and the rent. -/
def eligibleRent (rma rent : Cents) : Cents := min rma rent

def baseSubsidy (pct : Rate) (rma rent : Cents) : Cents := eligibleRent rma rent * pct / 100000

/-- Source: DRR 15/2015/A [decreto] art. 16 n.º 3 (vigor 2020-10-13). Paid by bank transfer up to day 6 of the month. -/
def paidInTime (y m : Nat) (paid : Date) : Bool := decide (paid ≤ (⟨y, m, 6⟩ : Date))

/-- Source: DRR 15/2015/A [decreto] art. 16 n.º 4 (vigor 2020-10-13). Amounts to refund are deducted automatically
from the subsidies to be granted when an application is pending. -/
def netSubsidy (subsidy outstanding : Cents) (pending : Bool) : Cents :=
  if pending then max 0 (subsidy - outstanding) else subsidy

/-- Source: DLR 23/2009/A [decreto] art. 28 n.º 2 (vigor 1900-01-01). RMC = RMB minus 3/10 IAS for the first
dependant, 1/10 IAS for each other and 1/10 IAS more per dependant with permanent incapacity. -/
def rmc (rmb ias : Cents) (dependants disabledDependants : Nat) : Cents :=
  let tenths : Nat := (if dependants = 0 then 0 else 3 + (dependants - 1)) + disabledDependants
  rmb - ias * tenths / 10

/-- Household data for art. 17. -/
structure Household where
  young : Bool
  cohesionIsland : Bool
  disabledMember : Bool
  singleParent : Bool
  rmb : Cents
  dependants : Nat
  disabledDependants : Nat

/-- Source: DRR 15/2015/A [decreto] art. 17 n.º 1 a)-d) (vigor 2020-10-13). Majorações (milli-percent of the
subsidy): young 12,50 %, cohesion islands 10 %, disability 10 %, single-parent 10 %. -/
def majorationRate (h : Household) : Rate :=
  (if h.young then 12500 else 0) + (if h.cohesionIsland then 10000 else 0) +
  (if h.disabledMember then 10000 else 0) + (if h.singleParent then 10000 else 0)

/-- Source: DRR 15/2015/A [decreto] art. 17 n.º 3 (vigor 2020-10-13). RMB used for the effort rate is at least
1,50 × the contractual rent. -/
def flooredRmb (rmb rent : Cents) : Cents := max rmb (rent * 3 / 2)

/-- Source: DRR 15/2015/A [decreto] art. 17 n.ºs 1, 2, 4 (vigor 2020-10-13). Final subsidy: base plus majorações,
then a complement so that the tenant's share of min(RMA, rent) is at most 30 % of the RMC, capped at 75 % of
min(RMA, rent). -/
def finalSubsidy (pct : Rate) (ias rma rent : Cents) (h : Household) : Cents :=
  let m := eligibleRent rma rent
  let base := baseSubsidy pct rma rent
  let after := base + base * majorationRate h / 100000
  let r := rmc (flooredRmb h.rmb rent) ias h.dependants h.disabledDependants
  let comp := max 0 (m - after - r * 30000 / 100000)
  min (after + comp) (m * 75 / 100)

theorem final_le_75 (pct : Rate) (ias rma rent : Cents) (h : Household) :
    finalSubsidy pct ias rma rent h ≤ eligibleRent rma rent * 75 / 100 := by
  simp only [finalSubsidy]; exact Int.min_le_right _ _

/-- The 75 % cap can leave the tenant above the 30 % effort target: rent 400 € (below an RMA of 500 €), Annex IV
rate 40 %, RMB 600 €, four dependants, IAS 500 €: RMC 300 €, so the target share is 90 €, but the subsidy is capped
at 300 € and the tenant pays 100 €. -/
theorem cap_can_defeat_effort_target :
    let h : Household := ⟨false, false, false, false, 60000, 4, 0⟩
    let s := finalSubsidy 40000 50000 50000 40000 h
    s = 30000 ∧ 40000 - s > rmc (flooredRmb 60000 40000) 50000 4 0 * 30000 / 100000 := by decide

/-- Without dependants and with a zero Annex IV rate, the complement alone never lifts the subsidy above 55 % of
min(RMA, rent) (up to 2 cents of rounding): the 1,5 × rent floor makes the tenant's 30 % share at least 45 %. -/
theorem complement_alone_le_55 (ias rma rent : Cents) (h : Household) (hr : 0 ≤ rent) (hm : 0 ≤ rma)
    (h0 : h.dependants = 0) (h1 : h.disabledDependants = 0) :
    finalSubsidy 0 ias rma rent h ≤ max 0 (eligibleRent rma rent * 55 / 100 + 2) := by
  simp only [finalSubsidy, baseSubsidy, rmc, flooredRmb, eligibleRent, h0, h1]
  simp only [Int.mul_zero, Int.zero_ediv, Int.zero_add, Int.zero_mul, Int.sub_zero, ite_true, Nat.add_zero,
    Int.natCast_zero]
  unfold Cents at *
  omega

/-! ## DRR 27/2020/A — works in the Regional Agricultural Reserve (RAR) -/

/-- Source: DRR 27/2020/A [corpo] art. 3 n.º 1 b) (vigor 2021-10-28). Farm roads: platform width (cm, incl. berms and
drainage) at most 5 m, layout adapted to the terrain. -/
def farmRoadOk (widthCm : Nat) (adaptedToTerrain : Bool) : Bool := decide (widthCm ≤ 500) && adaptedToTerrain

/-- Source: DRR 27/2020/A [corpo] art. 3 n.º 1 d)-e), n.º 3 (vigor 2021-10-28). Farm buildings: total footprint at
most 1 % of the farm area and at most 200 m², unless the excess is justified on technical and economic grounds. -/
def farmBuildingOk (footprintM2 farmM2 : Nat) (justified : Bool) : Bool :=
  (decide (100 * footprintM2 ≤ farmM2) && decide (footprintM2 ≤ 200)) || justified

/-- Source: DRR 27/2020/A [corpo] art. 3 n.º 1 c) (vigor 2021-10-28). Fills and excavations: natural drainage kept
and no risk of waterlogging or erosion. -/
def earthworksOk (drainageKept noWaterloggingOrErosion : Bool) : Bool := drainageKept && noWaterloggingOrErosion

/-- The 200 m² ceiling binds only for farms above 2 ha (20 000 m²). -/
theorem ceiling_binds_above_2ha (f a : Nat) (hf : f ≤ 20000) :
    farmBuildingOk a f false = decide (100 * a ≤ f) := by
  simp only [farmBuildingOk, Bool.or_false]
  by_cases h : 100 * a ≤ f
  · have : a ≤ 200 := by omega
    simp [h, this]
  · simp [h]

/-- Agro-tourism application data (art. 6 n.º 1). -/
structure AgroTourism where
  ownershipShown : Bool
  farmActive : Bool
  complementarityJustified : Bool
  tourismInterest : Bool
  adaptedToTopography : Bool
  projectSubmitted : Bool

/-- Source: DRR 27/2020/A [corpo] art. 6 n.º 1 a)-f) (vigor 2021-10-28). The conditions are cumulative. -/
def agroConditions (a : AgroTourism) : Bool :=
  a.ownershipShown && a.farmActive && a.complementarityJustified && a.tourismInterest &&
    a.adaptedToTopography && a.projectSubmitted

/-- Source: DRR 27/2020/A [corpo] art. 6 n.ºs 3-4 (vigor 2021-10-28). Enlargement: total footprint at most 500 m²,
or more if justified, never above 110 % of the pre-existing footprint. -/
def enlargementOk (preM2 totalM2 : Nat) (justified : Bool) : Bool :=
  decide (totalM2 ≤ 500) || (justified && decide (10 * totalM2 ≤ 11 * preM2))

theorem justified_excess_idle_small (pre t : Nat) (hp : pre ≤ 454) :
    enlargementOk pre t true = decide (t ≤ 500) := by
  simp only [enlargementOk, Bool.true_and]
  by_cases h : t ≤ 500
  · simp [h]
  · have : ¬ 10 * t ≤ 11 * pre := by omega
    simp [h, this]

end Law.Acts.Varios.P1995
