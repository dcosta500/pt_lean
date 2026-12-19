import Law.Common

/-!
# Varios batch 1997: State liability payments (Lei 67/2007), compulsory schooling (Lei 85/2009), entry-into-force
# clauses (Lei 32/2013, Lei 10-A/2022), DTT transition (Lei 33/2016), mail of citizens without a postal address
# (Lei 19-A/2024), agricultural laboratory aid (Portaria 83/2001), local-government traineeships (Portaria 1211/2006)

## Articles formalized
* Lei 67/2007 decreto art. 3 (CSTAF pays subsidiarily only after 30 days without spontaneous execution AND failed
  execution for a certain sum; direct set-off needs no prior execution; automatic notice of the CSTAF; three forms of
  regress, form b) only for indirect State administration) and art. 6 (entry into force 30 days after publication).
* Lei 85/2009 arts. 1 n.º 2 and 4 n.º 1 (pre-school universal from the year the child turns 3), 2 (school age 6..18,
  enrolment duty, cessation on a secondary diploma or on turning 18), 8 (transitional limit: 18 for pupils enrolling in
  2009-2010 in grades 1..7, 15 for grade 8 and above).
* Lei 32/2013 decreto art. 8 (entry into force 30 days after publication).
* Lei 33/2016 art. 6 (30/15/90/60-day transitional deadlines, fallback price on lack of agreement).
* Lei 10-A/2022 art. 5 (in force from the day after publication until 31 December 2022).
* Lei 19-A/2024 art. 7 n.º 1 e) (return to sender within 10 working days if not collected within 30 working days).
* Portaria 83/2001 anexo arts. 4 (access conditions, plan of at least 10 years), 7 (100 % / 75 %), 12 (100 %),
  17 n.º 1 (contract within 45 days of approval), 18 (10-year maintenance), 20 (start within six months, extension),
  21 (transitional expenses from 1999-11-19, applications until 30 April, start-after-contract condition lifted).
* Portaria 1211/2006 arts. 5 (training component at least 60 h), 7 (12 months), 9 (suspension up to 3 / 5 months,
  no grant, end postponed), 10 (absence definition, exclusion thresholds), 13 (self-evaluation at 6 months and at end).

## Modelling choices and readings
* Day counts are continuous calendar days via `Date.addDays`. «entra em vigor no prazo de 30 dias após a data da
  sua publicação» (Lei 67/2007) and «30 dias após» (Lei 32/2013) are both read as publication date + 30 days.
  Publication dates come from the DB header lines: Lei 67/2007 2007-12-31, Lei 32/2013 2013-05-10,
  Lei 33/2016 2016-08-24, Lei 10-A/2022 2022-04-28.
* Lei 33/2016 art. 6 deadlines run from the law's entry into force, which is the day after publication
  (Lei 33/2016 art. 7, read from the DB), i.e. 2016-08-25.
* Lei 19-A/2024: working days are indices on a working-day calendar counted from receipt; the 10-day return period
  starts when the 30-day collection period ends.
* Lei 85/2009 art. 2 n.º 1 «entre os 6 e os 18 anos» is read inclusively in completed years; the obligation ceases at
  the moment of the school year in which the pupil turns 18 (n.º 4 b)), so an 18-year-old is still «em idade escolar»
  but no longer bound (`school_age_outlasts_obligation`); harmless, noted only.
* Portaria 1211/2006: durations in months, absences in whole days (a day = one day or two half-days, art. 10 n.º 1).
  «atinja 5 dias consecutivos ou 10 dias interpolados» is ≥, «ultrapasse 18 dias» is >. Interpolated unjustified
  absences are read as the total count of unjustified days.
* Portaria 83/2001 art. 21 «até 30 de Abril do corrente ano»: the portaria was published on 2001-02-08, so the year is
  2001. Months are counted as whole months from the contract date.
* Judgment criteria (sustainability, policy fit, «devidamente fundamentado», public-interest recognition) are `Bool`
  inputs.

## Findings
None.

## Notes (not findings)
* Portaria 83/2001 art. 21 shows vigor 2001-05-03 in the DB, after the 30 April 2001 deadline it states; this is the
  amended version's date in the DB, not a rule.
* Lei 33/2016 art. 6: if ANACOM uses its full 30 days, the operator's 15 days end at entry + 45 days
  (`contract_changes_by_day_45`); the 60-day advertising agreement (n.º 6) precedes the 90-day duty (n.º 4).
* Portaria 1211/2006 art. 9 does not say whether several suspensions may be cumulated; each is capped separately here.
* Portaria 1211/2006 art. 10: 18 justified days never exclude, while 10 unjustified days do (`justified_18_not_excluded`,
  `unjustified_10_excluded`).

## Left out
Lei 67/2007 art. 3 n.º 4 a)–c) choice among the forms (discretionary); Lei 33/2016 art. 6 n.º 5 (analysis duty);
Lei 19-A/2024 art. 7 n.º 1 a)–d) and n.º 2 (custody and confidentiality duties, no decidable condition);
Portaria 83/2001 art. 17 n.º 2 (optional guarantees); Portaria 1211/2006 art. 10 n.os 2 and 4 (effects under the
Labour Code, attendance sheet).
-/

namespace Law.Acts.Varios.P1997

open Law

/-! ## Lei 67/2007 -/

/-- Source: Lei 67/2007 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Debtor kinds: indirect State administration or autonomous administration. -/
inductive Debtor where
  | indirectState
  | autonomous
  deriving DecidableEq, Repr

/-- Source: Lei 67/2007 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Facts of an unpaid indemnity judgment. -/
structure Claim where
  debtor : Debtor
  /-- days since the judgment became enforceable without spontaneous execution -/
  daysUnexecuted : Nat
  spontaneouslyPaid : Bool
  /-- execution for a certain sum under civil procedure exhausted without payment -/
  executionExhausted : Bool
  deriving Repr

/-- Source: Lei 67/2007 [decreto] art. 3 n.os 1 e 3 (vigor 1900-01-01). The CSTAF budget pays (subsidiarily) only if
the judgment was not spontaneously executed within the 30-day maximum and execution for a certain sum failed; then the
court registry notifies the CSTAF at once, with no judicial order or request needed. -/
def cstafPays (c : Claim) : Bool :=
  !c.spontaneouslyPaid && 30 < c.daysUnexecuted && c.executionExhausted

/-- Source: Lei 67/2007 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Direct set-off against the claimant's debts to the
same entity (art. 170.º CPTA) is open without first trying execution for a certain sum. -/
def setOffAvailable (_c : Claim) (claimantOwesSameEntity : Bool) : Bool := claimantOwesSameEntity

/-- Source: Lei 67/2007 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Forms of the State's right of regress (with default
interest) after paying from the State Budget. -/
inductive RegressForm where
  | deductTransfers   -- a) next year's budget transfers
  | inscribeBudget    -- b) ex officio entry in the private budget by the supervising body
  | action            -- c) action in the competent court
  deriving DecidableEq, Repr

/-- Source: Lei 67/2007 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Regress exists only after CSTAF payment; form b)
only for entities of the indirect State administration. -/
def regressAllowed (c : Claim) (f : RegressForm) : Bool :=
  cstafPays c && (f != .inscribeBudget || c.debtor == .indirectState)

theorem setoff_needs_no_execution (c : Claim) :
    c.executionExhausted = false → setOffAvailable c true = true ∧ cstafPays c = false := by
  intro h; simp [setOffAvailable, cstafPays, h]

theorem autonomous_no_budget_inscription (c : Claim) (h : c.debtor = .autonomous) :
    regressAllowed c .inscribeBudget = false := by
  simp [regressAllowed, h]

/-- Source: Lei 67/2007 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication (2007-12-31). -/
def lei67_2007_inForce : Date := Date.addDays ⟨2007, 12, 31⟩ 30

example : lei67_2007_inForce = ⟨2008, 1, 30⟩ := by decide

/-! ## Lei 85/2009 — compulsory schooling -/

/-- Source: Lei 85/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Pre-school is universal for a
child in a calendar year from the year in which the child turns 3. -/
def preschoolUniversal (birthYear year : Nat) : Bool := birthYear + 3 ≤ year

/-- Source: Lei 85/2009 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The object clause enshrines the same universality as art. 4 n.º 1. -/
def objectPreschoolUniversal (birthYear year : Nat) : Bool := preschoolUniversal birthYear year

/-- Source: Lei 85/2009 [corpo] art. 2 n.º 1 (vigor 1900-01-01). School age: between 6 and 18 (completed years, inclusive). -/
def schoolAge (age : Nat) : Bool := 6 ≤ age && age ≤ 18

/-- Source: Lei 85/2009 [corpo] art. 2 n.os 3 e 4 (vigor 1900-01-01). The enrolment/attendance duty binds a pupil of
school age until a secondary-level diploma is obtained or the pupil turns 18 (whatever diplomas are held). -/
def compulsoryBinds (age : Nat) (secondaryDiploma : Bool) : Bool :=
  schoolAge age && !secondaryDiploma && age < 18

theorem school_age_outlasts_obligation : schoolAge 18 = true ∧ compulsoryBinds 18 false = false := by decide

/-- Source: Lei 85/2009 [corpo] art. 8 n.os 1 e 2 (vigor 1900-01-01). Age limit for pupils already covered who enrol in
2009-2010: 18 if in grades 1..7 (1.º, 2.º cycles or 7.º ano), 15 if in grade 8 or above. -/
def transitionalLimit (gradeEnrolled2009 : Nat) : Nat :=
  if gradeEnrolled2009 ≤ 7 then 18 else 15

theorem transitional_cliff_7_8 : transitionalLimit 7 = 18 ∧ transitionalLimit 8 = 15 := by decide

theorem transitional_limit_antitone (g g' : Nat) (h : g ≤ g') :
    transitionalLimit g' ≤ transitionalLimit g := by
  unfold transitionalLimit; split <;> split <;> omega

/-! ## Lei 32/2013 and Lei 10-A/2022 — entry into force -/

/-- Source: Lei 32/2013 [decreto] art. 8 (vigor 1900-01-01). Entry into force 30 days after publication (2013-05-10). -/
def lei32_2013_inForce : Date := Date.addDays ⟨2013, 5, 10⟩ 30

example : lei32_2013_inForce = ⟨2013, 6, 9⟩ := by decide

/-- Source: Lei 10-A/2022 [corpo] art. 5 (vigor 1900-01-01). In force from the day after publication (2022-04-28)
until 31 December 2022. -/
def lei10A_2022_inForce (d : Date) : Bool :=
  decide (Date.addDays ⟨2022, 4, 28⟩ 1 ≤ d) && decide (d ≤ ⟨2022, 12, 31⟩)

theorem lei10A_2022_window :
    lei10A_2022_inForce ⟨2022, 4, 28⟩ = false ∧ lei10A_2022_inForce ⟨2022, 4, 29⟩ = true ∧
    lei10A_2022_inForce ⟨2022, 12, 31⟩ = true ∧ lei10A_2022_inForce ⟨2023, 1, 1⟩ = false := by decide

/-! ## Lei 33/2016 art. 6 — DTT transition -/

/-- Source: Lei 33/2016 [corpo] art. 7 (vigor 1900-01-01). Entry into force the day after publication (2016-08-24). -/
def lei33_2016_entry : Date := Date.addDays ⟨2016, 8, 24⟩ 1

/-- Source: Lei 33/2016 [corpo] art. 6 n.os 1, 4 e 6 (vigor 1900-01-01). Deadlines from entry into force: ANACOM
amends the DUF within 30 days, the State agrees advertising limits within 60, the concessionaire makes the thematic
services available within 90. -/
def anacomDufDeadline : Date := Date.addDays lei33_2016_entry 30
def advertisingAgreementDeadline : Date := Date.addDays lei33_2016_entry 60
def thematicServicesDeadline : Date := Date.addDays lei33_2016_entry 90

example : anacomDufDeadline = ⟨2016, 9, 24⟩ ∧ thematicServicesDeadline = ⟨2016, 11, 23⟩ := by decide +kernel

/-- Source: Lei 33/2016 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The Mux A operator makes the contractual changes within
15 days of the DUF amendment (days counted from entry into force). -/
def contractDeadline (dufAmendedDay : Nat) : Nat := dufAmendedDay + 15

theorem contract_changes_by_day_45 (d : Nat) (h : d ≤ 30) : contractDeadline d ≤ 45 := by
  unfold contractDeadline; omega

/-- Source: Lei 33/2016 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Without agreement within that period, each programme
service pays, by the space it occupies, the maximum price of the winning Mux A bid, until ANACOM fixes the price under
art. 4 n.º 5; once agreed or fixed, that price applies. -/
def priceDue (agreed : Bool) (agreedOrFixed : Option Cents) (maxBidPricePerUnit : Cents) (space : Nat) : Cents :=
  match agreed, agreedOrFixed with
  | true, some p => p
  | false, some p => p
  | _, none => maxBidPricePerUnit * space

theorem fallback_scales_with_space (u : Cents) (s s' : Nat) (hu : 0 ≤ u) (h : s ≤ s') :
    priceDue false none u s ≤ priceDue false none u s' := by
  simp only [priceDue]; exact Int.mul_le_mul_of_nonneg_left (by omega) hu

/-! ## Lei 19-A/2024 art. 7 — mail of citizens without a physical postal address -/

/-- Source: Lei 19-A/2024 [corpo] art. 7 n.º 1 e) (vigor 1900-01-01). Working day (counted from receipt) by which the
item must be returned to sender, if it was not collected within 30 working days; `none` if collected in time. -/
def returnDeadline (collectedOn : Option Nat) : Option Nat :=
  match collectedOn with
  | some c => if c ≤ 30 then none else some 40
  | none => some 40

/-- Source: Lei 19-A/2024 [corpo] art. 7 n.º 1 e) (vigor 1900-01-01). Compliance: an uncollected item is returned
after the 30-working-day collection period and within the following 10 working days. -/
def returnCompliant (collectedOn : Option Nat) (returnedOn : Option Nat) : Bool :=
  match returnDeadline collectedOn, returnedOn with
  | none, _ => true
  | some dl, some r => 30 < r && r ≤ dl
  | some _, none => false

theorem return_window_10 (r : Nat) : returnCompliant none (some r) = true ↔ 30 < r ∧ r ≤ 40 := by
  simp [returnCompliant, returnDeadline]

/-! ## Portaria 83/2001 — laboratories and technology centres -/

/-- Source: Portaria 83/2001 [anexo] art. 4 n.º 1 (vigor 2001-08-27). Project facts relevant to access. -/
structure Project where
  policyFit : Bool          -- a)
  sectorOrTransversal : Bool -- b) (technology centres)
  isTechCentre : Bool
  sustainable : Bool        -- c)
  startsAfterContract : Bool -- d)
  strategicPlanYears : Nat  -- n.º 2
  planPolicyFit : Bool
  deriving Repr

/-- Source: Portaria 83/2001 [anexo] art. 21 n.os 1 e 2 (vigor 2001-05-03). Transitional regime: expenses from
1999-11-19 count if the application was filed by 30 April 2001; then art. 4 d) does not apply. -/
def transitional (expenseFrom applicationDate : Date) : Bool :=
  decide (⟨1999, 11, 19⟩ ≤ expenseFrom) && decide (applicationDate ≤ ⟨2001, 4, 30⟩)

/-- Source: Portaria 83/2001 [anexo] art. 4 n.os 1 e 2 (vigor 2001-08-27). Access conditions a)–d) (b) only for
technology centres) and a strategic plan of at least 10 years fitting the policy; d) lifted under art. 21. -/
def accessOk (p : Project) (transitionalCase : Bool) : Bool :=
  p.policyFit && (!p.isTechCentre || p.sectorOrTransversal) && p.sustainable &&
  (transitionalCase || p.startsAfterContract) && 10 ≤ p.strategicPlanYears && p.planPolicyFit

theorem early_start_only_transitional (p : Project) (h : p.startsAfterContract = false) :
    accessOk p false = false := by simp [accessOk, h]

/-- Source: Portaria 83/2001 [anexo] art. 7 (vigor 2005-02-04). Non-repayable grant rate (milli-percent): 100 % for
public entities or non-profits with recognised public-interest investment, else 75 %. -/
def labAidRate (publicEntity nonProfitPublicInterest : Bool) : Rate :=
  if publicEntity || nonProfitPublicInterest then 100000 else 75000

/-- Source: Portaria 83/2001 [anexo] art. 12 (vigor 1900-01-01). Chapter III aid: non-repayable, 100 % of eligible expenses. -/
def trainingCentreAidRate : Rate := 100000

/-- Aid amount in units of 10⁻⁵ cent. -/
def aidAmount (eligible : Cents) (r : Rate) : Int := scaled eligible r

theorem lab_aid_never_exceeds_chapter3 (a b : Bool) : labAidRate a b ≤ trainingCentreAidRate := by
  unfold labAidRate trainingCentreAidRate; split <;> decide

/-- Source: Portaria 83/2001 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The aid contract is signed within 45 days of
approval of the application. -/
def contractInTime (approval signed : Date) : Bool :=
  decide (approval ≤ signed) && decide (signed ≤ Date.addDays approval 45)

/-- Source: Portaria 83/2001 [anexo] art. 18 a) e b) (vigor 1900-01-01). Obligations: keep the requirements for 10
years (120 months) from the contract and execute within the planned deadlines. `monthsMaintained` counts from the contract. -/
def beneficiaryCompliant (monthsMaintained : Nat) (executedOnTime : Bool) : Bool :=
  120 ≤ monthsMaintained && executedOnTime

/-- Source: Portaria 83/2001 [anexo] art. 20 n.os 1 e 2 (vigor 1900-01-01). Material execution starts within six
months of the contract and ends by the contract deadline, each extendable by IFADAP in justified exceptional cases
(`startExt`, `endExt` months granted). -/
def executionOk (startMonth endMonth contractEndMonth startExt endExt : Nat) : Bool :=
  startMonth ≤ 6 + startExt && endMonth ≤ contractEndMonth + endExt

theorem plan_covers_maintenance (p : Project) (t : Bool) (h : accessOk p t = true) :
    120 ≤ 12 * p.strategicPlanYears := by
  simp [accessOk] at h; omega

/-! ## Portaria 1211/2006 — local-government traineeships -/

/-- Source: Portaria 1211/2006 [corpo] art. 5 (vigor 2008-04-16). The training component lasts at least 60 hours. -/
def trainingComponentOk (hours : Nat) : Bool := 60 ≤ hours

/-- Source: Portaria 1211/2006 [corpo] art. 9 n.os 1 e 2 (vigor 1900-01-01). Grounds for suspension and cap in months:
3 for a) supervening impossibility or b) reasoned motive of the entity; up to 5 for maternity, paternity or adoption. -/
inductive SuspGround where
  | impossibility
  | entityMotive
  | parental
  deriving DecidableEq, Repr

def suspCap : SuspGround → Nat
  | .parental => 5
  | _ => 3

/-- Source: Portaria 1211/2006 [corpo] art. 9 n.os 1 e 2 (vigor 1900-01-01). A suspension is lawful if proved/reasoned
and within its cap. -/
def suspensionOk (g : SuspGround) (justified : Bool) (months : Nat) : Bool :=
  justified && months ≤ suspCap g

/-- Source: Portaria 1211/2006 [corpo] art. 7 (vigor 1900-01-01). With art. 9 n.º 4: the traineeship lasts 12 months;
suspension does not change the duration but postpones the end by the same period (end month from start). -/
def endMonth (suspendedMonths : Nat) : Nat := 12 + suspendedMonths

/-- Source: Portaria 1211/2006 [corpo] art. 9 n.º 3 (vigor 1900-01-01). No training grant while suspended: grant months = 12. -/
def grantMonths (_suspendedMonths : Nat) : Nat := 12

theorem end_at_most_17 (g : SuspGround) (j : Bool) (m : Nat) (h : suspensionOk g j m = true) :
    endMonth m ≤ 17 ∧ grantMonths m = 12 := by
  cases g <;> simp [suspensionOk, suspCap, endMonth, grantMonths] at * <;> omega

/-- Source: Portaria 1211/2006 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Absence days: full-day absences plus pairs of half-day absences. -/
def absenceDays (fullDays halfDays : Nat) : Nat := fullDays + halfDays / 2

/-- Source: Portaria 1211/2006 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Exclusion: unjustified absences reaching 5
consecutive or 10 interpolated days, or total absences above 18 days. -/
def excluded (maxConsecUnjust totalUnjust totalJust : Nat) : Bool :=
  5 ≤ maxConsecUnjust || 10 ≤ totalUnjust || 18 < totalUnjust + totalJust

theorem justified_18_not_excluded : excluded 0 0 18 = false ∧ excluded 0 0 19 = true := by decide

theorem unjustified_10_excluded (c : Nat) : excluded c 10 0 = true := by simp [excluded]

/-- Source: Portaria 1211/2006 [corpo] art. 13 (vigor 2008-04-16). Trainees evaluate the traineeship after six months
of attendance and at its end (attendance months), informing the DGAL. -/
def evaluationDue (attendedMonths : Nat) : Bool := attendedMonths == 6 || attendedMonths == 12

end Law.Acts.Varios.P1997
