import Law.Common

/-!
# Varios batch 1853: DL 81/1985 (agricultural workers' social security), DL 15/1995 (official industrial-property
# agents), DL 228/2000 (CNSF), DL 105/2004, DL 287/2007 (investment incentives), DL 255/2009 (circuses)

## Articles formalized
* DL 81/1985 art. 4 (permanent agricultural workers), art. 19 (occupational disease; social unemployment subsidy:
  180 days of contributions in the 360 before unemployment), art. 33 (death subsidy: 3 × average monthly pay, average
  = 1/24 of the two best calendar years in the 5 before the last contribution), art. 39 (deductions for days worked
  under the general regime; 26 days exempt), art. 43 (floor of State subsidies, indexed from 1985), art. 67
  (regularisation of old debts by the end of the 12th month after entry into force, in instalments).
* DL 15/1995 art. 2 (requirements to become an official agent), art. 3 (exam admission, final mark = mean of written
  and oral), art. 3-A (establishment of EU professionals: two routes, both subject to the aptitude test), art. 10
  (adjunct; continuation after death or permanent impediment of the agent).
* DL 228/2000 art. 2 n.º 8 (annual report published by 31 March), art. 8 (quarterly sessions, 15 days' notice,
  extraordinary sessions without notice).
* DL 105/2004 art. 24 (entry into force 30 days after publication on 2004-05-08).
* DL 287/2007 art. 1 (framework applies from 2007 to 2014-12-31), art. 3 d), p), q) (decidable definitions),
  art. 5 n.º 2-3 (decision cut-off dates), art. 12 (general eligibility; 5/3-year retention).
* DL 255/2009 art. 4 (registration 8 days before the first exhibition; registration number of at most 10 characters),
  art. 6 (request 10 days before; decision in 5 days; tacit approval), art. 9 (sequestration, slaughter, ICNB opinion
  in 2 working days), art. 14 (coima 250 € to 3 740 € / 44 890 €, halved for attempt and negligence), art. 17
  (10/10/20/60 % split of coimas).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Where the statute does not round (art. 33 1/24, art. 39 proportional
  reduction, art. 43 indexation, art. 17 split) values are kept exact as numerators over a stated denominator.
* DL 81/1985 art. 4 d): «ainda que por período de tempo inferior a 1 ano» is read as "whatever the duration", so d)
  only needs the collective agreement to say so.
* DL 81/1985 art. 33: «os 2 anos civis com remunerações mais elevadas» is the pair of years (of the 5) with the
  largest total; the average is `(a + b) / 24`, the subsidy `3 (a + b) / 24`.
* DL 81/1985 art. 39 n.º 1 does not say over how many days the month is prorated; `baseDays` is a parameter. With
  `baseDays = 26` n.º 1 and n.º 2 agree (`art39_base26_continuous`); with a larger base, n.º 2 creates a cliff at 26
  days (`art39_cliff_base30`). n.º 2 is applied as the special rule, so no conflict arises: note, not a finding.
* DL 81/1985 art. 43 n.º 2: a fall in expenses is read as no raise (growth clipped at 0), so the floor never falls
  (`subsidyFloor_monotone`). Which year's expense growth applies is an input.
* DL 81/1985 art. 67: the entry into force of DL 81/85 is a parameter; «até ao 12.º mês seguinte» ends on the last day
  of the same calendar month one year later. n.º 3 keeps art. 21 n.º 2-3 (read from the DB): benefits falling due
  while contributions are unpaid are lost even inside the 12-month window, except death subsidy, survivor's pension
  and funeral subsidy, from which the debt is deducted.
* DL 15/1995: judgment facts (civil rights, competent authority, equivalence of titles) are `Bool` inputs; "maior" is a
  `Bool` (the majority age is outside this batch). The pass mark of the exam is fixed by portaria: parameter.
* DL 15/1995 art. 10 n.º 4: «no prazo de dois anos» counted from the death/impediment to the same calendar day two
  years later (29 February maps to an invalid date that sorts after 28 February: harmless).
* DL 228/2000 art. 2 n.º 8: the report for year `y` is due by 31 March of `y + 1`. Art. 8 n.º 1: «periodicidade mínima
  trimestral» is read as at least one session in each calendar quarter.
* DL 105/2004 art. 24: «30 dias após a sua publicação» = publication day + 30.
* DL 287/2007 art. 3 d): «reúne algumas das seguintes características» — `minTraits` is a parameter (1 or 2);
  `tech_based_readings_differ` shows a firm with one trait is covered only under the reading "at least one".
* DL 255/2009 art. 6 n.º 1 «no prazo de 10 dias anteriores à sua realização» is read as "at least 10 days before";
  under the other reading (within the last 10 days) the 5-day decision period and tacit approval can end after the
  event (`circus_readings_differ`). Art. 9 n.º 3: working days are Monday-Friday minus a holiday input.
* DL 255/2009 art. 14 n.º 2: attempt and negligence halve both limits (12 500 / 187 000 / 2 244 500 cents).

## Findings
None.

## Notes (not findings)
* DL 81/1985 art. 33: the first paragraph lacks the «1 -» number (DB/drafting artefact).
* DL 15/1995 art. 2 n.º 2 (EC nationals treated as Portuguese) and art. 10 n.º 2 (Portuguese or EU citizen) add
  nothing to art. 2 n.º 1 a) (EU citizen). Art. 3 n.º 1 repeats art. 2 n.º 1 e). Art. 3-A n.º 4 says «nos termos do
  artigo anterior» while the exam is in art. 3 (art. 3-A follows art. 3, so it is correct).
* DL 287/2007 art. 1: «31 de dezembro de 2014.4.» carries a stray «4.» (DB artefact). The art. 5 cut-off dates all
  fall inside the art. 1 window (`art5_deadlines_within_window`).
* DL 255/2009 art. 14 f), g), h) cite art. 6 n.º 1 and n.º 2 (identification, passport) and art. 7 (deslocação),
  whose content is in arts. 5 n.º 1, 5 n.º 2 and 6. The chapeau punishes any violation «deste decreto-lei»
  («designadamente»), so the shifted references remove no offence. Art. 6 n.º 2 d) and art. 9 still say DGV / ICNB
  while art. 4 n.º 1 says DGAV (renaming, not modelled).
* DL 228/2000 art. 8 is older (vigor 2013-10-19) than art. 2 (2015-09-01) but cites art. 2 n.º 2 and 3 consistently.

## Left out
DL 228/2000 art. 2 n.º 1-7 (competences, organisational), DL 287/2007 art. 3 definitions resting on judgment,
art. 5 n.º 1 (list of EU frameworks), DL 255/2009 art. 4 n.º 4 (content of the prior communication).
-/

namespace Law.Acts.Varios.P1853

open Law

/-! ## DL 81/1985 -/

/-- Contract data for art. 4. -/
structure FarmContract where
  indefinite : Bool          -- contratado por tempo indeterminado
  dailyWork : Bool           -- prestação de trabalho quotidiano à mesma entidade patronal
  natureRequiresDaily : Bool -- funções cuja natureza implica necessariamente prestação quotidiana
  termMonths : Nat           -- duração do contrato a termo (ignored if indefinite)
  avgPaidDaysPerMonth : Nat  -- média de dias de trabalho remunerados por mês
  irctDetermines : Bool      -- a regulamentação colectiva aplicável determina a qualificação
  deriving Repr

/-- Source: DL 81/1985 [corpo] art. 4 (vigor 1900-01-01). Permanent worker of a farm: a) indefinite contract with daily work; b) any period, functions necessarily daily; c) term of at least 1 year and on average at least 15 paid days a month; d) collective agreement so determines (any duration). -/
def isPermanentFarmWorker (c : FarmContract) : Bool :=
  (c.indefinite && c.dailyWork)
  || c.natureRequiresDaily
  || (!c.indefinite && decide (12 ≤ c.termMonths) && decide (15 ≤ c.avgPaidDaysPerMonth))
  || c.irctDetermines

/-- c) does not need daily work: a one-year term with 15 paid days a month suffices. -/
theorem permanent_without_daily_work (n : Nat) (h : 15 ≤ n) :
    isPermanentFarmWorker ⟨false, false, false, 12, n, false⟩ = true := by
  simp [isPermanentFarmWorker, h]

/-- A term contract under 1 year, without daily work or agreement, is never permanent, whatever the days worked. -/
theorem short_term_not_permanent (m n : Nat) (hm : m < 12) :
    isPermanentFarmWorker ⟨false, false, false, m, n, false⟩ = false := by
  simp [isPermanentFarmWorker]; omega

/-- Source: DL 81/1985 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Every beneficiary of the special regime is covered for occupational disease. -/
def occupationalDiseaseCovered (isBeneficiary : Bool) : Bool := isBeneficiary

/-- Source: DL 81/1985 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Social unemployment subsidy: covered agricultural worker, employed by others, with contributions on at least 180 of the 360 days before unemployment. -/
def socialUnemploymentEligible (coveredBySpecialRegime employedByOthers : Bool)
    (contributedDaysInLast360 : Nat) : Bool :=
  coveredBySpecialRegime && employedByOthers && decide (180 ≤ min contributedDaysInLast360 360)

/-- Source: DL 81/1985 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Total of the two calendar years with the highest pay among the 5 preceding the last contribution. -/
def bestTwoYears (a b c d e : Cents) : Cents :=
  max (max (max (a + b) (a + c)) (max (a + d) (a + e)))
      (max (max (b + c) (b + d)) (max (max (b + e) (c + d)) (max (c + e) (d + e))))

/-- Source: DL 81/1985 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Average monthly pay times 24 (exact numerator; the average is this / 24). -/
def avgMonthlyPayX24 (a b c d e : Cents) : Cents := bestTwoYears a b c d e

/-- Source: DL 81/1985 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Death subsidy times 24: 3 months of the average monthly pay. -/
def deathSubsidyX24 (a b c d e : Cents) : Cents := 3 * avgMonthlyPayX24 a b c d e

/-- The subsidy is at least 3/24 of any two of the five years. -/
theorem deathSubsidy_ge_any_pair (a b c d e : Int) :
    3 * (a + b) ≤ deathSubsidyX24 a b c d e ∧ 3 * (d + e) ≤ deathSubsidyX24 a b c d e := by
  unfold deathSubsidyX24 avgMonthlyPayX24 bestTwoYears
  constructor <;> omega

/-- Source: DL 81/1985 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Monthly contribution after deducting the days worked under the general regime, times `baseDays` (exact): `contribution * (baseDays - days)`, floored at 0. -/
def reducedContributionXBase (baseDays : Nat) (contribution : Cents) (generalDays : Nat) : Int :=
  contribution * ((baseDays - min generalDays baseDays : Nat) : Int)

/-- Source: DL 81/1985 [corpo] art. 39 n.º 2 (vigor 1900-01-01). 26 days under the general regime dispense the special-regime contribution (the folha-guia is still due); otherwise n.º 1 applies. Result times `baseDays`. -/
def contributionDueXBase (baseDays : Nat) (contribution : Cents) (generalDays : Nat) : Int :=
  if 26 ≤ generalDays then 0 else reducedContributionXBase baseDays contribution generalDays

/-- Source: DL 81/1985 [corpo] art. 39 n.º 2 (vigor 1900-01-01). The folha-guia is always due. -/
def folhaGuiaDue (_generalDays : Nat) : Bool := true

/-- With a 26-day base, n.º 2 coincides with n.º 1 at 26 days or more: no cliff. -/
theorem art39_base26_continuous (c : Cents) (n : Nat) :
    contributionDueXBase 26 c n = reducedContributionXBase 26 c n := by
  unfold contributionDueXBase reducedContributionXBase
  split
  · have : 26 - min n 26 = 0 := by omega
    simp [this]
  · rfl

/-- With a 30-day base, going from 25 to 26 days drops a positive contribution of 5/30 to zero. -/
theorem art39_cliff_base30 (c : Int) (hc : 0 < c) :
    0 < contributionDueXBase 30 c 25 ∧ contributionDueXBase 30 c 26 = 0 := by
  simp [contributionDueXBase, reducedContributionXBase]; omega

/-- Source: DL 81/1985 [corpo] art. 43 n.º 1 (vigor 1900-01-01). State subsidies may not fall below the minimum; up to 1984 the minimum is the amount paid in 1983. -/
def subsidyFloorBefore1985 (paid1983 : Cents) : Cents := paid1983

/-- Source: DL 81/1985 [corpo] art. 43 n.º 2 (vigor 1900-01-01). From 1985 the minimum of the previous year is raised by the annual growth of the regime's expenses (a fall gives no raise). Exact value times 100000. -/
def subsidyFloorNextX100000 (prevFloor : Cents) (expenseGrowth : Rate) : Int :=
  prevFloor * (100000 + max expenseGrowth 0)

/-- Source: DL 81/1985 [corpo] art. 43 (vigor 1900-01-01). A subsidy for a year from 1985 respects the floor. -/
def subsidyMeetsFloor (subsidy prevFloor : Cents) (expenseGrowth : Rate) : Bool :=
  decide (subsidyFloorNextX100000 prevFloor expenseGrowth ≤ subsidy * 100000)

theorem subsidyFloor_monotone (p g : Int) (hp : 0 ≤ p) :
    p * 100000 ≤ subsidyFloorNextX100000 p g := by
  unfold subsidyFloorNextX100000
  have : (0 : Int) ≤ max g 0 := Int.le_max_right _ _
  have := Int.mul_le_mul_of_nonneg_left this hp
  rw [Int.mul_add]; omega

/-- Source: DL 81/1985 [corpo] art. 67 n.º 1 (vigor 1900-01-01). Old debts must be paid by the end of the 12th month after the month of entry into force. -/
def regularizationDeadline (entryIntoForce : Date) : Date :=
  ⟨entryIntoForce.y + 1, entryIntoForce.m, Date.daysInMonth (entryIntoForce.y + 1) entryIntoForce.m⟩

/-- Source: DL 81/1985 [corpo] art. 67 n.º 2 (vigor 1900-01-01). Monthly instalments allowed while the period runs. -/
def instalmentsAllowed (entryIntoForce d : Date) : Bool := decide (d ≤ regularizationDeadline entryIntoForce)

/-- Source: DL 81/1985 [corpo] art. 67 n.º 1 (vigor 1900-01-01). After the period the sanctions of the decree-law apply to unpaid old debts. -/
def oldDebtSanctionsApply (entryIntoForce d : Date) (stillUnpaid : Bool) : Bool :=
  stillUnpaid && decide (regularizationDeadline entryIntoForce < d)

/-- Benefits covered by art. 21 n.º 3. -/
inductive Benefit | deathSubsidy | survivorPension | funeralSubsidy | other
  deriving DecidableEq, Repr

/-- Source: DL 81/1985 [corpo] art. 67 n.º 3 (vigor 1900-01-01). The dilation does not prevent art. 21 n.º 2-3: a benefit falling due while the beneficiary's contributions are unpaid (and not covered by equivalence) is lost, even within the 12-month window. -/
def benefitLostDespiteDilation (b : Benefit) (contributionsUnpaid equivalence : Bool) : Bool :=
  art21Lost b contributionsUnpaid equivalence
where
  /-- Source: DL 81/1985 [corpo] art. 21 n.º 2 (vigor 1985-05-31). Unpaid contributions without equivalence: benefits falling due are lost; n.º 3: except death subsidy, survivor's pension and funeral subsidy (debt deducted instead). -/
  art21Lost (b : Benefit) (unpaid equiv : Bool) : Bool :=
    unpaid && !equiv && decide (b = Benefit.other)

/-! ## DL 15/1995 -/

/-- Source: DL 15/1995 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Requirements to acquire the quality of official agent (c) revoked). -/
def agentRequirements (euCitizen adult notCivilInhibited : Bool) (notProfessionBarred : Bool)
    (establishedInPTorEU : Bool) (postSecondaryYears : Nat) (passedAptitudeTest : Bool) : Bool :=
  euCitizen && adult && notCivilInhibited && notProfessionBarred && establishedInPTorEU
  && decide (3 ≤ postSecondaryYears) && passedAptitudeTest

/-- Source: DL 15/1995 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Requirements a), b) and e), used by art. 10 n.º 4. -/
def agentRequirementsABE (euCitizen adult notCivilInhibited notProfessionBarred : Bool)
    (postSecondaryYears : Nat) : Bool :=
  euCitizen && adult && notCivilInhibited && notProfessionBarred && decide (3 ≤ postSecondaryYears)

/-- Source: DL 15/1995 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Admission to the exam: post-secondary qualification of at least 3 years. -/
def examAdmitted (postSecondaryYears : Nat) : Bool := decide (3 ≤ postSecondaryYears)

/-- Source: DL 15/1995 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Final mark = arithmetic mean of written and oral tests (times 2, exact). -/
def finalMarkX2 (written oral : Nat) : Nat := written + oral

/-- Source: DL 15/1995 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Approved: admitted and final mark at least the pass mark set by portaria (`passMark`, parameter). -/
def examApproved (postSecondaryYears written oral passMark : Nat) : Bool :=
  examAdmitted postSecondaryYears && decide (2 * passMark ≤ finalMarkX2 written oral)

/-- The final mark lies between the two test marks. -/
theorem finalMark_between (w o : Nat) :
    2 * min w o ≤ finalMarkX2 w o ∧ finalMarkX2 w o ≤ 2 * max w o := by
  unfold finalMarkX2; omega

/-- Source: DL 15/1995 [corpo] art. 3-A n.º 1 (vigor 1900-01-01). Route 1: a title required in another EU state to practise there, issued by a competent authority, at the 3-year post-secondary level (n.º 2). -/
def establishmentRoute1 (titleRequiredInOtherEUState issuedByCompetentAuthority : Bool)
    (postSecondaryYears : Nat) : Bool :=
  titleRequiredInOtherEUState && issuedByCompetentAuthority && decide (3 ≤ postSecondaryYears)

/-- Source: DL 15/1995 [corpo] art. 3-A n.º 3 (vigor 1900-01-01). Route 2: two years full time in the last 10 years in an EU state that does not regulate the activity, with a title equivalent to art. 2 n.º 1 e). -/
def establishmentRoute2 (stateDoesNotRegulate : Bool) (fullTimeYearsInLast10 : Nat)
    (postSecondaryYears : Nat) : Bool :=
  stateDoesNotRegulate && decide (2 ≤ min fullTimeYearsInLast10 10) && decide (3 ≤ postSecondaryYears)

/-- Source: DL 15/1995 [corpo] art. 3-A n.º 4 (vigor 1900-01-01). Permanent practice in Portugal: either route, plus the aptitude test. -/
def mayPractisePermanently (route1 route2 passedAptitudeTest : Bool) : Bool :=
  (route1 || route2) && passedAptitudeTest

/-- Both establishment routes require the 3-year post-secondary level. -/
theorem establishment_needs_three_years (a b s : Bool) (n p : Nat) (h : n < 3) :
    establishmentRoute1 a b n = false ∧ establishmentRoute2 s p n = false := by
  simp [establishmentRoute1, establishmentRoute2]; omega

/-- Source: DL 15/1995 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Two years from the death or permanent impediment of the agent. -/
def adjunctTestDeadline (event : Date) : Date := ⟨event.y + 2, event.m, event.d⟩

/-- Source: DL 15/1995 [corpo] art. 10 n.º 4-5 (vigor 1900-01-01). After the agent's death or permanent impediment the adjunct may keep signing if he meets art. 2 n.º 1 a), b), e) and either has passed the test, or is still within two years, or the INPI president authorised him to sign until the result of a test he sat is known. -/
def adjunctMaySign (meetsABE passedTest : Bool) (event today : Date)
    (authorisedPendingResult : Bool) : Bool :=
  meetsABE && (passedTest || decide (today ≤ adjunctTestDeadline event) || authorisedPendingResult)

/-- Source: DL 15/1995 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Documents signed by the adjunct count as signed by the agent (the agent answers for them, n.º 1). -/
def signatureAttributedToAgent (signedByAdjunct : Bool) : Bool := signedByAdjunct

/-! ## DL 228/2000 -/

/-- Source: DL 228/2000 [corpo] art. 2 n.º 8 (vigor 2015-09-01). The annual activity report for year `y` is published by 31 March (of `y + 1`). -/
def annualReportOnTime (y : Nat) (published : Date) : Bool := decide (published ≤ ⟨y + 1, 3, 31⟩)

/-- Source: DL 228/2000 [corpo] art. 8 n.º 2-3 (vigor 2013-10-19). Ordinary sessions are set by the president at least 15 days ahead; extraordinary ones need no notice. -/
def sessionNoticeOk (extraordinary : Bool) (setOn session : Date) : Bool :=
  extraordinary || decide (setOn.toDays + 15 ≤ session.toDays)

/-- Source: DL 228/2000 [corpo] art. 8 n.º 3 (vigor 2013-10-19). Extraordinary sessions may be called by the president or at the request of any other permanent member. -/
def mayCallExtraordinary (isPresident isPermanentMember : Bool) : Bool := isPresident || isPermanentMember

/-- Calendar quarter (1-4) of a date. -/
def quarter (d : Date) : Nat := (d.m + 2) / 3

/-- Source: DL 228/2000 [corpo] art. 8 n.º 1 (vigor 2013-10-19). Minimum quarterly periodicity: in year `y` every quarter has at least one session. -/
def quarterlyOk (y : Nat) (sessions : List Date) : Bool :=
  [1, 2, 3, 4].all fun q => sessions.any fun s => s.y == y && quarter s == q

example : quarterlyOk 2026 [⟨2026, 1, 15⟩, ⟨2026, 5, 2⟩, ⟨2026, 9, 30⟩, ⟨2026, 12, 1⟩] = true := by decide
example : quarterlyOk 2026 [⟨2026, 1, 15⟩, ⟨2026, 3, 2⟩, ⟨2026, 9, 30⟩, ⟨2026, 12, 1⟩] = false := by decide

/-! ## DL 105/2004 -/

/-- Source: DL 105/2004 [corpo] art. 24 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 2004-05-08). -/
def dl105_2004_entryIntoForce : Date := Date.addDays ⟨2004, 5, 8⟩ 30

theorem dl105_2004_in_force_june7 : dl105_2004_entryIntoForce = ⟨2004, 6, 7⟩ := by decide

/-! ## DL 287/2007 -/

/-- Source: DL 287/2007 [decreto] art. 1 (vigor 1900-01-01). The national framework covers incentive systems from 2007 until 31 December 2014. -/
def frameworkApplies (d : Date) : Bool := decide ((⟨2007, 1, 1⟩ : Date) ≤ d) && decide (d ≤ ⟨2014, 12, 31⟩)

/-- Kind of aid decision under art. 5. -/
inductive AidKind | general | regional | deMinimis1998_2006
  deriving DecidableEq, Repr

/-- Source: DL 287/2007 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). Last day for aid-granting decisions: 31 Dec 2014; regional aid 30 Jun 2014; de minimis aid under Reg. 1998/2006 30 Jun 2014. -/
def decisionCutoff : AidKind → Date
  | .general => ⟨2014, 12, 31⟩
  | .regional => ⟨2014, 6, 30⟩
  | .deMinimis1998_2006 => ⟨2014, 6, 30⟩

/-- Source: DL 287/2007 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). A decision taken on `d` is in time. -/
def decisionInTime (k : AidKind) (d : Date) : Bool := decide (d ≤ decisionCutoff k)

theorem art5_deadlines_within_window (k : AidKind) : frameworkApplies (decisionCutoff k) = true := by
  cases k <;> decide

/-- Source: DL 287/2007 [decreto] art. 3 q) (vigor 1900-01-01). Large structuring project: eligible investment above 25 million euros, of special interest, within DL 203/2003. -/
def largeStructuringProject (eligibleInvestment : Cents) (specialInterest fitsDL203_2003 : Bool) : Bool :=
  decide (2500000000 < eligibleInvestment) && specialInterest && fitsDL203_2003

/-- Source: DL 287/2007 [decreto] art. 3 p) (vigor 1900-01-01). Dynamic international demand: non-energy goods/services whose world exports grew over the last three years faster than total world exports, or with a comparable growth forecast. -/
def dynamicDemand (isEnergyProduct : Bool) (productGrowth totalGrowth : Rate) (comparableForecast : Bool) : Bool :=
  !isEnergyProduct && (decide (totalGrowth < productGrowth) || comparableForecast)

/-- Source: DL 287/2007 [decreto] art. 3 d) (vigor 1900-01-01). Technology-based firm: has "some" of the four listed traits; `minTraits` is the reading of «algumas». -/
def techBasedFirm (minTraits : Nat) (highRD exploitsResearchTech patentsBased convertsTech : Bool) : Bool :=
  decide (minTraits ≤ [highRD, exploitsResearchTech, patentsBased, convertsTech].countP id)

theorem tech_based_readings_differ :
    techBasedFirm 1 true false false false = true ∧ techBasedFirm 2 true false false false = false := by decide

/-- Source: DL 287/2007 [decreto] art. 12 a), b) (vigor 1900-01-01). Physical execution starts after the reference date (application or decision, per the applicable rules) and the project is viable and adequately financed. -/
def generalEligibility (start referenceDate : Date) (viable adequatelyFinanced : Bool) : Bool :=
  decide (referenceDate < start) && viable && adequatelyFinanced

/-- Source: DL 287/2007 [decreto] art. 12 c) (vigor 1900-01-01). Minimum retention of assets and location after project closure: 5 years for non-PME, 3 for PME (the incentive system may allow other periods: `allowedOther`). -/
def retentionYears (isPME : Bool) (allowedOther : Option Nat) : Nat :=
  match allowedOther with
  | some n => n
  | none => if isPME then 3 else 5

/-- Source: DL 287/2007 [decreto] art. 12 c) (vigor 1900-01-01). Assets must stay until the later of the end of the incentive contract and closure + retention years. -/
def retentionEnd (contractEnd closure : Date) (isPME : Bool) (allowedOther : Option Nat) : Date :=
  let r : Date := ⟨closure.y + retentionYears isPME allowedOther, closure.m, closure.d⟩
  if contractEnd ≤ r then r else contractEnd

/-! ## DL 255/2009 -/

/-- Source: DL 255/2009 [corpo] art. 4 n.º 1-2 (vigor 2012-12-17). Registration (by prior communication to the DGAV) and its changes must be made at least 8 days before the first exhibition or movement of the animals. -/
def registrationInTime (registeredOn firstExhibition : Date) : Bool :=
  decide (registeredOn.toDays + 8 ≤ firstExhibition.toDays)

/-- Source: DL 255/2009 [corpo] art. 4 n.º 3 (vigor 2012-12-17). Registration number: «PT» + regional veterinary service id + sequential number + «CNA». -/
def registrationNumber (regionId seqNo : String) : String := "PT" ++ regionId ++ seqNo ++ "CNA"

/-- Source: DL 255/2009 [corpo] art. 4 n.º 3 (vigor 2012-12-17). The number has at most 10 alphanumeric characters. -/
def registrationNumberValid (regionId seqNo : String) : Bool :=
  decide ((registrationNumber regionId seqNo).length ≤ 10)
  && (regionId ++ seqNo).toList.all Char.isAlphanum

/-- The fixed parts take 5 characters, so region id and sequence together have at most 5. -/
theorem registration_room (r s : String) :
    (registrationNumber r s).length ≤ 10 ↔ r.length + s.length ≤ 5 := by
  have h1 : "PT".length = 2 := rfl
  have h2 : "CNA".length = 3 := rfl
  simp only [registrationNumber, String.length_append, h1, h2]
  omega

/-- Source: DL 255/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Request to the municipality at least 10 days before the event (reading adopted), as day numbers. -/
def circusRequestInTime (filed event : Nat) : Bool := decide (filed + 10 ≤ event)

/-- Alternative reading of art. 6 n.º 1: request filed within the 10 days preceding the event. -/
def circusRequestInTimeAlt (filed event : Nat) : Bool := decide (filed ≤ event) && decide (event ≤ filed + 10)

/-- Source: DL 255/2009 [corpo] art. 6 n.º 2-3 (vigor 1900-01-01). The municipality decides within 5 days of filing; once the period ends without a decision, the request is tacitly approved. -/
def circusDecisionDeadline (filed : Nat) : Nat := filed + 5

/-- Source: DL 255/2009 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Tacitly approved on day `today` if no decision was given and the 5-day period has ended. -/
def circusTacitlyApproved (filed today : Nat) (decided : Bool) : Bool :=
  !decided && decide (circusDecisionDeadline filed < today)

/-- Source: DL 255/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Conditions the municipality must ensure: no animal-health restriction at origin, animals fit (vet check), documents up to date, promoter registered. -/
def circusMovementAuthorisable (originUnrestricted animalsFit documentsUpToDate promoterRegistered : Bool) : Bool :=
  originUnrestricted && animalsFit && documentsUpToDate && promoterRegistered

/-- Under the adopted reading the tacit approval is reached before the event; under the alternative reading it can come after. -/
theorem circus_readings_differ :
    (∀ f e : Nat, circusRequestInTime f e = true → circusDecisionDeadline f < e) ∧
    (circusRequestInTimeAlt 100 103 = true ∧ 103 < circusDecisionDeadline 100) := by
  refine ⟨?_, by decide⟩
  intro f e h
  simp [circusRequestInTime, circusDecisionDeadline] at *
  omega

/-- Source: DL 255/2009 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). Sequestration when the health or welfare of animals or public health is at risk; compulsory slaughter possible only where the situation cannot be ended. -/
def sequestrationAllowed (riskToAnimalsOrPublicHealth : Bool) : Bool := riskToAnimalsOrPublicHealth

/-- Source: DL 255/2009 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Slaughter may be ordered only for sequestered animals whose situation cannot be ended. -/
def slaughterAllowed (sequestered situationCannotBeEnded : Bool) : Bool := sequestered && situationCannotBeEnded

/-- Working day: Monday-Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := decide (Date.weekday d < 5) && !holiday d

/-- Working days among the `n` days after `start`. -/
def workingDaysAfter (holiday : Date → Bool) (start : Date) (n : Nat) : Nat :=
  ((List.range n).filter fun k => isWorkingDay holiday (start.addDays (k + 1))).length

/-- Source: DL 255/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The ICNB opinion period (2 working days from the request) has fully run by `today`. -/
def icnbPeriodExpired (holiday : Date → Bool) (request today : Date) : Bool :=
  let n := today.toDays - request.toDays
  decide (1 ≤ n) && decide (2 ≤ workingDaysAfter holiday request (n - 1))

/-- Source: DL 255/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). For CITES/Bern/Birds-Habitats animals the DGV decides on the destination after the ICNB opinion, or alone once the 2-working-day period has expired; for other animals it decides directly. -/
def dgvMayDecideDestination (protectedSpecies opinionReceived : Bool) (holiday : Date → Bool)
    (request today : Date) : Bool :=
  !protectedSpecies || opinionReceived || icnbPeriodExpired holiday request today

/-- Request on Friday 2026-12-11: the period covers Monday and Tuesday, so the DGV may decide alone on Wednesday. -/
example : icnbPeriodExpired (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 15⟩ = false ∧
    icnbPeriodExpired (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 16⟩ = true := by decide

/-- Source: DL 255/2009 [corpo] art. 14 n.º 1-2 (vigor 2012-12-17). Coima frame in cents: minimum 250 €, maximum 3 740 € (natural person) or 44 890 € (legal person); attempt and negligence halve both limits. -/
def coimaFrame (legalPerson attemptOrNegligence : Bool) : Cents × Cents :=
  let lo : Cents := 25000
  let hi : Cents := if legalPerson then 4489000 else 374000
  if attemptOrNegligence then (lo / 2, hi / 2) else (lo, hi)

theorem coimaFrame_halved_values :
    coimaFrame false true = (12500, 187000) ∧ coimaFrame true true = (12500, 2244500) := by decide

/-- Every frame is non-empty, and the legal-person maximum is the higher one. -/
theorem coimaFrame_sound (lp an : Bool) :
    (coimaFrame lp an).1 ≤ (coimaFrame lp an).2 ∧ (coimaFrame false an).2 ≤ (coimaFrame true an).2 := by
  cases lp <;> cases an <;> decide

/-- Source: DL 255/2009 [corpo] art. 17 (vigor 1900-01-01). Split of coima proceeds (exact, units of 10⁻⁵ cent): 10 % to the entity that drew up the report, 10 % to the investigating entity, 20 % to the entity that applied the coima, 60 % to the State. -/
def coimaSplit (x : Cents) : Int × Int × Int × Int :=
  (scaled x 10000, scaled x 10000, scaled x 20000, scaled x 60000)

theorem coimaSplit_total (x : Cents) :
    let s := coimaSplit x
    s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = x * 100000 := by
  simp only [coimaSplit, scaled]; omega

end Law.Acts.Varios.P1853
