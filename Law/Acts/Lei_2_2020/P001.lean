import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 5 to 76: property proceeds, budget amendments, public employment, pensions

## Articles formalized (Lei 2/2020 [decreto])
* art. 5 (split of the proceeds of State property: n.º 1, 3, 5, 6, 7, 8, 9, 10),
  8 (n.º 5 ban on reducing national counterpart, n.º 6 20 % counterpart, n.º 15 procedures from 2019),
  10 (n.º 2 5 % cap on retention from the autonomous regions, n.º 3, 4, 5),
  18 (extension of mobility to 31 December 2020), 25 (QUAR objectives, weight of at least 50 %),
  35 (notaries: one more year of leave), 38 (statute of court clerks: end of July 2020),
  40 (higher education hiring: 5 % and 3 %), 41 (health sector pay levels, INEM + 20 %),
  42-A (vacation days per 80 h / 48 h and 50 % bonus), 44 (at most 25 sign-language interpreters),
  46 (retired doctors: pension + 75 %, proportional pay and patient list), 48 (60 days for the portaria),
  60 (public company debt growth at most 3 %), 62 (management incentives, arrears, 90/10/60/20 day periods),
  70 (extraordinary price update of cleaning and canteen contracts), 71 (extraordinary pension update),
  72 (conditions for passage to reserve), 73 (fishing professionals: the whole period of
  registration counts; the replaced guideline gave 3 days per landing, 30 a month),
  74 (Madeira slaughterhouse workers: retirement at 55), 75 (early-retirement study for disabled people),
  76 (transfers to the autonomous regions).
* art. 3 is only a reference (triage file).

## Modelling choices and readings
* Money is `Cents`. Percentages of shares are plain `Nat` percent; percentages of amounts are compared by
  cross-multiplication (`x * 100 ≤ y * 5`), so no rounding is invented. Where the text pays "X % of Y" the value is
  `Y * X / 100` in integer cents (rounded down; the statute does not say how to round).
* "Até X %" shares (art. 5) are read as upper bounds on each recipient, and the total of the shares is read as at most
  100 % (the part not allocated is the State's remainder, n.º 5). Fixed shares ("10 %", "5 %") are read as exact.
  `Art5.n7_cultural_fund_cap_squeezes_others` shows what that implies when the cultural fund takes its 80 %.
* Art. 5 n.º 3 a): "ou até 95 % ... para o FSPC" is read as a second recipient that exists only for cultural property,
  the organism's share and the fund's share together being at most the 95 % left after the DGTF's 5 %.
* Art. 5 n.º 6: "por um prazo não superior a um mês" is read as ending no later than the same day of the next month (the
  last day of the month if that day does not exist).
* Art. 5 n.º 9: the "10.º dia útil do semestre seguinte" is counted from the first day of the following semester
  (1 January or 1 July); which days are business days is a parameter `biz`.
* Art. 8, 18, 38, 48, 70, 73 and others refer to "a data de entrada em vigor da presente lei": that date is not in
  these articles and is a parameter `entry`.
* Art. 18 n.º 2 has no lower bound on the end date ("cujo termo ocorre até à data da entrada em vigor"). Two readings:
  `strict` (the extension of n.º 1 only concerns limits falling in 2020, so the end date is in 2020) and `literal`
  (any end date up to entry into force). `Art18.readings_differ` gives the case (2019) where they differ.
* Art. 40 n.º 1: "o aumento daquelas despesas" is an input (`increase`), not derived from the hiring.
* Art. 41 n.º 6: the limit of the LTFP is a parameter (it is not in this article).
* Arts. 48, 70 n.º 2 and 73 n.º 2 set periods for an act: the days are consecutive and an end on a
  Sunday or holiday passes to the next working day (Código Civil, art. 279 e), `fimDoPrazo`).
* Art. 40 n.º 3: these contracts are outside n.º 1, so `hiringAllowed` asks nothing else of them.
* Art. 62 n.º 3 is a duty to report: consecutive days, and the end passes. N.ºs 4 and 5 are the
  decision of a member of the Government and the hearing before it: working days (Código do
  Procedimento Administrativo, art. 87, `fimDiasUteis`). The other reading: consecutive days in
  both.
* Art. 62 n.º 4: a decision of the member of the Government to keep the board made after the 60 days is read as
  ineffective (the text says it must occur "até 60 dias"). Until that period ends the board is not
  dissolved.
* Art. 71: three readings of a) and b), for a pensioner meeting both: `cumulative` (10 + 6 euros),
  `higherOnly` (10) and `sixInstead` (6). The last is what the earlier laws said: «a atualização
  prevista no número anterior corresponde a 6 (euro)» (Lei 71/2018, art. 113 n.º 2; the same in Lei
  114/2017, art. 110 n.º 2). The text of 2020 does not say how the two combine. n.º 2 is read as:
  the January 2020
  regular update counts as part of the extraordinary one, so only the excess is paid in addition. IAS is a parameter.
  The "primeiro dia útil do mês seguinte" is computed with the business day parameter.
* Art. 74 n.º 2: the relative clause "que tenham requerido ... após a entrada em vigor da Lei n.º 7-A/2016" is read as
  applying to both groups; the date of that entry into force is a parameter.
* Art. 75 n.º 2 is a duty to study a regime; `n2StudyCandidate` only encodes the profile the study
  is about, with
  contributions measured "à data em que completem" 55 years.
* Art. 46: the proportional pay of n.º 2 applies when the contracted weekly hours are below those of the regime held at
  retirement; with equal or more hours the full 75 % is paid (n.º 1). With unequal weeks (n.º 3) the
  hours of the reference period are compared with those of the regime in as many weeks, so the
  average is not rounded.
* Art. 76 n.º 4: «até ao final de 2020» is read as the limit of the update of the GDP data, not of
  the adjustment.

## Findings
None. Art. 18 n.º 2 and art. 71 admit more than one reading (see above) but each has a resolving
context (n.º 1 limits the
extension to limits falling in 2020; the sum of 71 a) and b) is not stated either way), so they are reported as
readings, not as defects.

## Left out
Art. 5 n.º 2 and 4 (authorisations and savings clauses), art. 8 n.º 1 to 4, 7 to 14 and 16 to 21
(authorisations to amend the budget, "nos termos a definir"), art. 10 n.º 1 (list of debts), art. 38
n.º 3, art. 40 n.º 5 and 6 (acts without prior opinion or prior procedure), art. 41 n.º 3, 5, 7,
art. 46 n.º 4 «mediante declaração do interessado» and n.º 6 to 10, art. 60 n.º 2, art. 62 n.º 4
(the board stays in office until it is replaced), art. 70 n.º 1 "na medida do estritamente
necessário" beyond a cap parameter, art. 71 n.º 3 to 5, art. 72 n.º 1 c) «quando tal consequência
resulte dos respetivos termos estatutários», art. 73 n.º 1, art. 74 condition of the LTFP (an
input), art. 75 n.º 1 (only the date), art. 76 n.º 3.
-/

namespace Law.Acts.Lei_2_2020.P001

open Law
open Law.Prazos (calendario ccEnd cpaEnd emFalta)

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- Reference date arithmetic: n-th business day counting `start` itself as day 1; `fuel` bounds the search. -/
def nthBusinessDayAux (biz : Date → Bool) (d : Date) (n : Nat) : Nat → Date
  | 0 => d
  | fuel + 1 =>
    if biz d then (if n ≤ 1 then d else nthBusinessDayAux biz (d.addDays 1) (n - 1) fuel)
    else nthBusinessDayAux biz (d.addDays 1) n fuel

/-- The `n`-th business day on or after `start`, searching at most ten years ahead. -/
def nthBusinessDay (biz : Date → Bool) (start : Date) (n : Nat) : Date :=
  nthBusinessDayAux biz start n 3660

/-- First day of the following calendar month. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- The same day of the following month, or its last day when that day does not exist. -/
def addOneMonth (t : Date) : Date :=
  let y := if t.m ≥ 12 then t.y + 1 else t.y
  let m := if t.m ≥ 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Article 5: allocation of the proceeds of State property -/
namespace Art5

/-- Shares (in percent) of the proceeds of a property operation. -/
structure Split where
  toOrg : Nat
  toFund : Nat
  toDgtf : Nat
  cultural : Bool

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Split of the proceeds of State property: organism at most 85 %, FRCP 10 % (FSPC up to 95 % if the property is classified or cultural), DGTF 5 %; total at most 100 %. -/
def n1Valid (s : Split) : Bool :=
  decide (s.toOrg ≤ 85) && decide (s.toDgtf = 5)
    && (if s.cultural then decide (s.toFund ≤ 95) else decide (s.toFund = 10))
    && decide (s.toOrg + s.toFund + s.toDgtf ≤ 100)

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Split for public bodies with legal personality: organism (or FSPC if cultural) up to 95 %, DGTF 5 %. -/
def n3Valid (s : Split) : Bool :=
  decide (s.toOrg ≤ 95) && decide (s.toDgtf = 5)
    && (if s.cultural then decide (s.toFund ≤ 95) else decide (s.toFund = 0))
    && decide (s.toOrg + s.toFund + s.toDgtf ≤ 100)

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 5 (vigor 1900-01-01). What is left after the allocations is State revenue (percent points). -/
def remainderToState (s : Split) : Nat := 100 - (s.toOrg + s.toFund + s.toDgtf)

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Short-term use by third parties: tourist-cultural or sporting event, at most one month, not renewable. -/
def n6ShortUseOk (start finish : Date) (renewed touristCulturalOrSport : Bool) : Bool :=
  !renewed && touristCulturalOrSport && decide (finish ≤ addOneMonth start)

/-- Shares (in percent) of the proceeds of a short-term use. -/
structure ShortSplit where
  org : Nat
  ministry : Nat
  fund : Nat
  dgtf : Nat
  state : Nat
  cultural : Bool

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Split of short-use proceeds: organism up to 50 %, ministry programme up to 20 %, FRCP 10 % (FSPC up to 80 % if cultural), DGTF 10 %, State 10 %; total at most 100 %. -/
def n7Valid (s : ShortSplit) : Bool :=
  decide (s.org ≤ 50) && decide (s.ministry ≤ 20)
    && (if s.cultural then decide (s.fund ≤ 80) else decide (s.fund = 10))
    && decide (s.dgtf = 10) && decide (s.state = 10)
    && decide (s.org + s.ministry + s.fund + s.dgtf + s.state ≤ 100)

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 8 (vigor 1900-01-01). For higher education, research and cultural entities, the n.º 7 c) share reverts to the entity itself rather than to the fund. -/
def n8FundShareGoesToEntity (higherEd researchOrTech culturalEntity : Bool) : Bool :=
  higherEd || researchOrTech || culturalEntity

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Deadline to transfer the shares of
n.º 7 b) to e) to the account of the DGTF: 10th business day of the semester after the use. -/
def n9TransferDeadline (biz : Date → Bool) (usage : Date) : Date :=
  nthBusinessDay biz (if usage.m ≤ 6 then ⟨usage.y, 7, 1⟩ else ⟨usage.y + 1, 1, 1⟩) 10

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 10 (vigor 1900-01-01). Breach makes the head of the organism civilly, financially and disciplinarily liable. -/
inductive Liability | civil | financial | disciplinary
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 5 n.º 10 (vigor 1900-01-01). Liabilities of the head of the organism on breach of the article. -/
def n10Liabilities (breach : Bool) : List Liability :=
  if breach then [.civil, .financial, .disciplinary] else []

/-- With the non-cultural n.º 1 split, nothing is left for the State exactly when the organism takes its 85 %. -/
theorem n1_noncultural_remainder_zero_iff (s : Split) (h : n1Valid s = true) (hc : s.cultural = false) :
    remainderToState s = 0 ↔ s.toOrg = 85 := by
  simp [n1Valid, hc] at h
  unfold remainderToState
  omega

/-- If the property is cultural, the organism cannot get 85 % and the fund 95 % together: the shares would exceed 100 %. -/
theorem n1_cultural_caps_not_joint (s : Split) (hc : s.cultural = true) :
    ¬ (n1Valid s = true ∧ s.toOrg = 85 ∧ s.toFund = 95) := by
  intro ⟨h, h1, h2⟩
  simp [n1Valid, hc] at h
  omega

/-- If the cultural fund takes its 80 % of a short use, the organism and the ministry get nothing. -/
theorem n7_cultural_fund_cap_squeezes_others (s : ShortSplit) (hc : s.cultural = true)
    (h : n7Valid s = true) (hf : s.fund = 80) : s.org = 0 ∧ s.ministry = 0 := by
  simp [n7Valid, hc] at h
  omega

/-- In the non-cultural short use, the total is 100 % exactly when the organism and the ministry take their caps. -/
theorem n7_noncultural_full_iff (s : ShortSplit) (hc : s.cultural = false) (h : n7Valid s = true) :
    s.org + s.ministry + s.fund + s.dgtf + s.state = 100 ↔ s.org = 50 ∧ s.ministry = 20 := by
  simp [n7Valid, hc] at h
  omega

/-- A one-month use starting on 31 January 2021 must end by 28 February. -/
theorem n6_month_end_clamp : addOneMonth ⟨2021, 1, 31⟩ = ⟨2021, 2, 28⟩ := by decide

/-- Even when every day is a business day, the deadline of a first-semester use is 10 July. -/
theorem n9_all_days_business : n9TransferDeadline (fun _ => true) ⟨2020, 3, 15⟩ = ⟨2020, 7, 10⟩ := by decide +kernel

end Art5

/-! ## Article 8: budget amendments -/
namespace Art8

/-- Source: Lei 2/2020 [decreto] art. 8 n.º 5 (vigor 2020-07-25). Amendments reducing the national counterpart of Portugal 2020 co-financed projects need prior authorisation. -/
def n5Allowed (reducesCounterpart priorAuthorisation : Bool) : Bool :=
  !reducesCounterpart || priorAuthorisation

/-- Source: Lei 2/2020 [decreto] art. 8 n.º 6 (vigor 2020-07-25). National public counterpart of the Alto Comissariado para as Migrações: 20 % of the eligible expenses of private entities' projects. -/
def n6Counterpart (eligibleExpenses : Cents) : Cents := eligibleExpenses * 20 / 100

/-- Source: Lei 2/2020 [decreto] art. 8 n.º 15 (vigor 2020-07-25). Procedures started in 2019 under the listed provisions may be concluded in 2020, using the 2020 appropriation. -/
def n15MayConcludeIn2020 (startYear : Nat) (underListedProvisions : Bool) : Bool :=
  decide (startYear = 2019) && underListedProvisions

/-- Reducing the counterpart without authorisation is the only forbidden case. -/
theorem n5_only_forbidden_case (r a : Bool) : n5Allowed r a = false ↔ (r = true ∧ a = false) := by
  cases r <;> cases a <;> simp [n5Allowed]

end Art8

/-! ## Article 10: retention of transfers -/
namespace Art10

/-- Source: Lei 2/2020 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Retention for debts of the autonomous regions cannot exceed 5 % of the annual transfer. -/
def n2RetentionOk (retention annualTransfer : Cents) : Bool :=
  decide (retention * 100 ≤ annualTransfer * 5)

/-- Source: Lei 2/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Local authority transfers may be retained only under the local finance law (the special regime of the expropriation code is safeguarded). -/
def n3LocalRetentionAllowed (underLocalFinanceLaw expropriationRegime : Bool) : Bool :=
  underLocalFinanceLaw || expropriationRegime

/-- Source: Lei 2/2020 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Transfers may be retained while required information is late for a reason imputable to the body, until the situation is sanitised. -/
def n4MayRetain (infoLate imputable sanitised : Bool) : Bool :=
  infoLate && imputable && !sanitised

/-- Source: Lei 2/2020 [decreto] art. 10 n.º 5 (vigor 1900-01-01). A request for budget reinforcement caused by new commitments or lower own revenue requires a plan to cut the expense sustainably. -/
def n5RequestAdmissible (newCommitmentOrRevenueDrop planSubmitted : Bool) : Bool :=
  !newCommitmentOrRevenueDrop || planSubmitted

/-- A retention within the cap never exceeds the transfer itself. -/
theorem n2_ok_le_transfer (r t : Cents) (ht : 0 ≤ t) (h : n2RetentionOk r t = true) : r ≤ t := by
  simp [n2RetentionOk] at h
  have key : ∀ r t : Int, 0 ≤ t → r * 100 ≤ t * 5 → r ≤ t := by intros; omega
  exact key r t ht h

/-- The cap is exactly 5 euros on 100 euros: 500 cents pass, 501 do not. -/
theorem n2_boundary : n2RetentionOk 500 10000 = true ∧ n2RetentionOk 501 10000 = false := by decide

end Art10

/-! ## Article 18: duration of mobility -/
namespace Art18

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Mobility existing at entry into force whose maximum limit falls in 2020 may be extended by agreement to 31 December 2020 (strict reading of n.º 2: end date in 2020). -/
def eligibleStrict (existsAtEntry agreed : Bool) (limit entry : Date) : Bool :=
  agreed && ((existsAtEntry && decide (limit.y = 2020)) || (decide (limit.y = 2020) && decide (limit ≤ entry)))

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Literal reading: n.º 2 also reaches any mobility whose end occurred up to entry into force, with no lower bound. -/
def eligibleLiteral (existsAtEntry agreed : Bool) (limit entry : Date) : Bool :=
  agreed && ((existsAtEntry && decide (limit.y = 2020)) || decide (limit ≤ entry))

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 1 (vigor 1900-01-01). The extension ends at the latest on 31 December 2020. -/
def newEndOk (newEnd : Date) : Bool := decide (newEnd ≤ ⟨2020, 12, 31⟩)

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 3 (vigor 1900-01-01). For public-interest secondment (cedência de interesse público) the extension needs the favourable opinion of the supervising member of the Government. -/
def n3OpinionOk (isSecondment favourableOpinion : Bool) : Bool :=
  !isSecondment || favourableOpinion

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Who gives the opinion of n.º 3. -/
inductive Competent | governmentMember | executiveBodyPresident
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 4 (vigor 1900-01-01). In local authorities the opinion belongs to the president of the executive body. -/
def n4Competent (localAuthority : Bool) : Competent :=
  if localAuthority then .executiveBodyPresident else .governmentMember

/-- Source: Lei 2/2020 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Intentions to end mobility or secondment must be communicated to the origin services before the budget proposal is prepared. -/
def n5CommunicationOk (communicated budgetProposalPreparation : Date) : Bool :=
  decide (communicated < budgetProposalPreparation)

/-- A mobility that ended in mid-2019 is eligible on the literal reading and not on the strict one. -/
theorem readings_differ :
    eligibleLiteral false true ⟨2019, 6, 30⟩ ⟨2020, 4, 1⟩ = true
      ∧ eligibleStrict false true ⟨2019, 6, 30⟩ ⟨2020, 4, 1⟩ = false := by decide

/-- Whenever the strict reading admits an extension, so does the literal one. -/
theorem strict_implies_literal (e a : Bool) (l n : Date) :
    eligibleStrict e a l n = true → eligibleLiteral e a l n = true := by
  simp only [eligibleStrict, eligibleLiteral]
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  rintro ⟨ha, h | h⟩
  · exact ⟨ha, Or.inl h⟩
  · exact ⟨ha, Or.inr h.2⟩

end Art18

/-! ## Article 25: common management objectives -/
namespace Art25

/-- Source: Lei 2/2020 [decreto] art. 25 n.º 1 (vigor 1900-01-01). The three objectives (staff management, SIMPLEX, citizen assessment) are entered in the QUAR. -/
def n1ObjectivesInQuar (staff simplex citizens : Bool) : Bool := staff && simplex && citizens

/-- Source: Lei 2/2020 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The combined weight of those objectives in the QUAR is at least 50 % (percent). -/
def n2WeightOk (combinedWeightPct : Nat) : Bool := decide (50 ≤ combinedWeightPct)

end Art25

/-! ## Articles 35 and 38 -/
namespace Art35_38

/-- Source: Lei 2/2020 [decreto] art. 35 (vigor 1900-01-01). A notary who asks gets one more year (12 months) on the maximum leave, if the leave lapses in 2020. -/
def maxLeaveMonths (current : Nat) (requested : Bool) (lapseDate : Date) : Nat :=
  if requested && decide (lapseDate.y = 2020) then current + 12 else current

/-- Source: Lei 2/2020 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The revised statute of court clerks must be published by the end of July 2020. -/
def n1PublishedOnTime (publication : Date) : Bool := decide (publication ≤ ⟨2020, 7, 31⟩)

/-- Source: Lei 2/2020 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Integration of the procedural-recovery supplement into the salary without loss of pay. -/
def n2NoPayLoss (oldSalary oldSupplement newSalary : Cents) : Bool :=
  decide (oldSalary + oldSupplement ≤ newSalary)

end Art35_38

/-! ## Article 40: hiring in public higher education -/
namespace Art40

/-- Source: Lei 2/2020 [decreto] art. 40 n.º 1 e 2 (vigor 1900-01-01). Hiring cost in 2020 at most 5 % of 2019 personnel spending, plus the extra charges of PREVPAP and the two decree-laws (n.º 2). -/
def hiringWithinLimit (hiringCost personnel2019 extraCharges : Cents) : Bool :=
  decide (hiringCost * 100 ≤ personnel2019 * 5 + extraCharges * 100)

/-- Source: Lei 2/2020 [decreto] art. 40 n.º 1 (vigor 1900-01-01). The prior opinion of the finance and higher-education members is waived when the increase of personnel spending over 2019 is at most 3 %. -/
def opinionWaived (increase personnel2019 : Cents) : Bool :=
  decide (increase * 100 ≤ personnel2019 * 3)

/-- Source: Lei 2/2020 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Fixed-term hiring of teachers and
researchers burdening exclusively FCT, own or European project receipts is outside the n.º 1 limit.
-/
def n3OutsideLimit (fixedTerm onlyProjectReceipts : Bool) : Bool := fixedTerm && onlyProjectReceipts

/-- Source: Lei 2/2020 [decreto] art. 40 n.º 1 a 4 (vigor 1900-01-01). A hiring is allowed if
outside n.º 1 (`outsideLimit`, from `n3OutsideLimit`); if within the limit and (waived or opinion
given); or, beyond the limit, with the n.º 4 opinion fixing number and amount. -/
def hiringAllowed (hiringCost personnel2019 extraCharges increase : Cents)
    (outsideLimit opinionGiven exceptionalOpinion : Bool) : Bool :=
  outsideLimit
    || (hiringWithinLimit hiringCost personnel2019 extraCharges
      && (opinionWaived increase personnel2019 || opinionGiven))
    || exceptionalOpinion

/-- A spending increase that waives the opinion is below the 5 % hiring limit. -/
theorem waiver_below_limit (inc p : Cents) (hp : 0 ≤ p) (h : opinionWaived inc p = true) :
    inc * 100 ≤ p * 5 := by
  simp [opinionWaived] at h
  have key : ∀ i p : Int, 0 ≤ p → i * 100 ≤ p * 3 → i * 100 ≤ p * 5 := by intros; omega
  exact key inc p hp h

/-- The hiring limit grows with the extra charges allowed by n.º 2. -/
theorem limit_monotone_in_extra (c p e e' : Cents) (hee : e ≤ e')
    (h : hiringWithinLimit c p e = true) : hiringWithinLimit c p e' = true := by
  simp [hiringWithinLimit] at *
  have key : ∀ a b e e' : Int, e ≤ e' → a ≤ b + e * 100 → a ≤ b + e' * 100 := by intros; omega
  exact key _ _ e e' hee h

end Art40

/-! ## Article 41: pay in the health sector -/
namespace Art41

/-- Source: Lei 2/2020 [decreto] art. 41 n.º 1 e 2 (vigor 1900-01-01). Pay levels (supplements and night, rest-day and holiday increases included) of EPE contracts made after entry into force cannot exceed those of the matching public-function careers. -/
def payWithinCap (contractAfterEntry : Bool) (pay counterpart : Cents) : Bool :=
  !contractAfterEntry || decide (pay ≤ counterpart)

/-- Source: Lei 2/2020 [decreto] art. 41 n.º 4 (vigor 1900-01-01). A contract above those levels needs the authorisation of the health member of the Government. -/
def contractAllowed (contractAfterEntry : Bool) (pay counterpart : Cents) (authorised : Bool) : Bool :=
  payWithinCap contractAfterEntry pay counterpart || authorised

/-- Source: Lei 2/2020 [decreto] art. 41 n.º 6 (vigor 1900-01-01). Limit of art. 120 n.º 3 of the
LTFP on the pay for overtime (`base`, a parameter), raised by 20 % for the workers of the INEM in
exceptional situations recognised by Council of Ministers resolution. -/
def inemLimit (base : Nat) (exceptionalByResolution : Bool) : Nat :=
  if exceptionalByResolution then base * 120 / 100 else base

/-- The raised INEM limit is never below the ordinary one. -/
theorem inemLimit_ge (b : Nat) : b ≤ inemLimit b true := by
  simp only [inemLimit, if_true]
  omega

/-- Without authorisation, the cap of n.º 1 and the allowance of n.º 4 coincide. -/
theorem allowed_unauthorised_iff (c : Bool) (p q : Cents) :
    contractAllowed c p q false = payWithinCap c p q := by
  simp [contractAllowed]

end Art41

/-! ## Article 42-A: compensation of SNS workers (COVID-19) -/
namespace Art42A

/-- Source: Lei 2/2020 [decreto] art. 42-A a) e b) (vigor 2020-07-25). One vacation day per full 80 hours of normal work and per full 48 hours of overtime. -/
def vacationDays (normalHours overtimeHours : Nat) : Nat := normalHours / 80 + overtimeHours / 48

/-- Source: Lei 2/2020 [decreto] art. 42-A c) (vigor 2020-07-25). One-off performance bonus of 50 % of the monthly base pay. -/
def bonus (monthlyBase : Cents) : Cents := monthlyBase * 50 / 100

/-- Source: Lei 2/2020 [decreto] art. 42-A (vigor 2020-07-25). Eligible: subordinate SNS worker during the state of emergency who continuously and relevantly handled suspected or infected COVID-19 patients. -/
def eligible (subordinateInSns relevantContinuedActs : Bool) : Bool := subordinateInSns && relevantContinuedActs

/-- Source: Lei 2/2020 [decreto] art. 42-A (vigor 2020-07-25). Compensation: (vacation days, bonus) for an eligible worker, nothing otherwise. -/
def compensation (ok : Bool) (normalHours overtimeHours : Nat) (monthlyBase : Cents) : Nat × Cents :=
  if ok then (vacationDays normalHours overtimeHours, bonus monthlyBase) else (0, 0)

/-- 79 normal hours earn no day, 80 earn one; 47 overtime hours earn none, 48 earn one. -/
theorem vacation_cliffs :
    vacationDays 79 0 = 0 ∧ vacationDays 80 0 = 1 ∧ vacationDays 0 47 = 0 ∧ vacationDays 0 48 = 1 := by decide

/-- More hours never lose vacation days. -/
theorem vacationDays_mono (a a' b b' : Nat) (ha : a ≤ a') (hb : b ≤ b') :
    vacationDays a b ≤ vacationDays a' b' := by
  unfold vacationDays
  have h1 := Nat.div_le_div_right (c := 80) ha
  have h2 := Nat.div_le_div_right (c := 48) hb
  omega

/-- The bonus does not depend on the hours worked. -/
theorem bonus_independent_of_hours (n o n' o' : Nat) (b : Cents) :
    (compensation true n o b).2 = (compensation true n' o' b).2 := by
  simp [compensation]

end Art42A

/-! ## Article 44: sign-language interpreters -/
namespace Art44

/-- Source: Lei 2/2020 [decreto] art. 44 (vigor 1900-01-01). At most 25 sign-language interpreters are hired for the SNS during 2020. -/
def withinCap (hired : Nat) : Bool := decide (hired ≤ 25)

end Art44

/-! ## Article 46: retired doctors -/
namespace Art46

/-- Source: Lei 2/2020 [decreto] art. 46 n.º 1 e 2 (vigor 1900-01-01). Extra pay on top of the pension: 75 % of the remuneration at retirement, in proportion to the contracted weekly hours when below the regime held at retirement. -/
def extraPay (remuneration : Cents) (contractedHours regimeHours : Nat) : Cents :=
  if regimeHours = 0 then 0
  else remuneration * 75 * (min contractedHours regimeHours : Nat) / (100 * regimeHours)

/-- Source: Lei 2/2020 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The retired doctor keeps the pension and receives the extra pay. -/
def totalMonthly (pension remuneration : Cents) (contractedHours regimeHours : Nat) : Cents :=
  pension + extraPay remuneration contractedHours regimeHours

/-- Source: Lei 2/2020 [decreto] art. 46 n.º 3 (vigor 1900-01-01). Extra pay when the weekly hours
are unequal, by their average over the reference period of one month: the sum of the hours against
those of the regime in as many weeks. -/
def extraPayUnevenWeeks (remuneration : Cents) (weeks : List Nat) (regimeHours : Nat) : Cents :=
  extraPay remuneration weeks.sum (weeks.length * regimeHours)

/-- Source: Lei 2/2020 [decreto] art. 46 n.º 4 (vigor 1900-01-01). The regime applies to ongoing situations from the first day of the month after entry into force. -/
def effectFrom (entry : Date) : Date := firstOfNextMonth entry

/-- Source: Lei 2/2020 [decreto] art. 46 n.º 5 (vigor 1900-01-01). Patient list of a retired family doctor proportional to the contracted weekly hours. -/
def patientList (fullList : Nat) (contractedHours regimeHours : Nat) : Nat :=
  if regimeHours = 0 then 0 else fullList * (min contractedHours regimeHours) / regimeHours

/-- The patient list never exceeds the full list. -/
theorem patientList_le (f h H : Nat) : patientList f h H ≤ f := by
  unfold patientList
  split
  · exact Nat.zero_le _
  · rename_i hH
    apply Nat.div_le_of_le_mul
    have := Nat.mul_le_mul_left f (Nat.min_le_right h H)
    rw [Nat.mul_comm H f]
    exact this

/-- With the full regime hours the extra pay is exactly 75 % (for amounts where it divides). -/
theorem extraPay_full : extraPay 400000 40 40 = 300000 := by decide

/-- Half of the hours give half of the extra pay. -/
theorem extraPay_half : extraPay 400000 20 40 = 150000 := by decide

/-- Weeks of 17, 18, 17 and 18 hours average 17.5, half of a regime of 35. -/
example : extraPayUnevenWeeks 400000 [17, 18, 17, 18] 35 = 150000 := by decide

end Art46

/-! ## Article 48 -/
namespace Art48

/-- Source: Lei 2/2020 [decreto] art. 48 (vigor 1900-01-01). The portaria must be published within 60 days of entry into force. -/
def publishedOnTime (entry publication : Date) : Bool := decide (publication ≤ fimDoPrazo entry 60)

/-- The law entered into force on 1 April 2020, so the 60th day, 31 May, is a Sunday. -/
example : [1, 2].map (fun d => publishedOnTime ⟨2020, 4, 1⟩ ⟨2020, 6, d⟩) = [true, false] := by
  decide +kernel

end Art48

/-! ## Article 60: public company debt -/
namespace Art60

/-- Source: Lei 2/2020 [decreto] art. 60 n.º 1 (vigor 2020-07-25). Growth of the adjusted remunerated financing (corrected for paid-in capital, excluding investment) is at most 3 %. -/
def growthOk (adjusted2019 adjusted2020 : Cents) : Bool := decide (adjusted2020 * 100 ≤ adjusted2019 * 103)

/-- Public companies that, together, had no adjusted financing in the base year may have none at all
in 2020: 3 % of zero is zero. -/
theorem zero_base_no_growth (x : Cents) (hx : 0 < x) : growthOk 0 x = false := by
  simp [growthOk]
  have key : ∀ x : Int, 0 < x → 0 < x * 100 := by intros; omega
  exact key x hx

/-- Growth of exactly 3 % passes and one cent more fails (base 100 euros). -/
theorem boundary : growthOk 10000 10300 = true ∧ growthOk 10000 10301 = false := by decide

end Art60

/-! ## Article 62: management incentives in public companies -/
namespace Art62

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Arrears worsen when what was owed for more than 90 days at the end of 2020, plus additional appropriations over the initial budget, exceeds the arrears at the end of 2019. -/
def arrearsWorsened (overdue90End2020 additionalAppropriations overdueEnd2019 : Cents) : Bool :=
  decide (overdue90End2020 + additionalAppropriations > overdueEnd2019)

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Variable pay in 2021 under 2020 management contracts is allowed unless arrears worsened or the activity plan and budget were not approved in the first semester of 2020, save a finance member's authorisation. -/
def variablePayAllowed (hasTargets arrears : Bool) (planApproved : Option Date) (financeAuthorisation : Bool) : Bool :=
  hasTargets &&
    ((!arrears && (match planApproved with | some d => decide (d ≤ ⟨2020, 6, 30⟩) | none => false))
      || financeAuthorisation)

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 3 (vigor 1900-01-01). The supervisory body reports
worsening within 10 days of the certification of the 2020 accounts. -/
def n3ReportOnTime (certification report : Date) : Bool :=
  decide (report ≤ fimDoPrazo certification 10)

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 4 (vigor 1900-01-01). Last day for the finance member
to decide to keep the board, in working days. -/
def n4DecisionDeadline (certification : Date) : Date := fimDiasUteis certification 60

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 4 (vigor 1900-01-01). On the day `hoje` the board is
dissolved: the period is over and the finance member did not decide otherwise within it. -/
def n4Dissolved (worsened : Bool) (certification hoje : Date) (keepDecision : Option Date) : Bool :=
  worsened && emFalta (n4DecisionDeadline certification) hoje keepDecision

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 5 (vigor 1900-01-01). Last day for the board to respond
to the communication, in working days. -/
def n5ResponseDeadline (report : Date) : Date := fimDiasUteis report 20

/-- Source: Lei 2/2020 [decreto] art. 62 n.º 5 (vigor 1900-01-01). The board responds in time. -/
def n5ResponseOnTime (report response : Date) : Bool :=
  decide (response ≤ n5ResponseDeadline report)

/-- Accounts certified on the first day of any month from January to June 2021: the period to
respond to a report made on its last day ends before the period of the finance member to decide. -/
theorem response_period_ends_before_decision_2021 : ∀ m ∈ [1, 2, 3, 4, 5, 6],
    n5ResponseDeadline (fimDoPrazo ⟨2021, m, 1⟩ 10) < n4DecisionDeadline ⟨2021, m, 1⟩ := by
  decide +kernel

/-- A decision to keep the board after the period does not prevent dissolution (reading adopted). -/
theorem late_decision_ineffective (cert hoje d : Date) (hh : n4DecisionDeadline cert < hoje)
    (hd : ¬ d ≤ n4DecisionDeadline cert) : n4Dissolved true cert hoje (some d) = true := by
  simp [n4Dissolved, emFalta, hh, hd]

/-- While the period runs, no board is dissolved. -/
theorem not_dissolved_within_period (w : Bool) (cert hoje : Date) (k : Option Date)
    (h : ¬ n4DecisionDeadline cert < hoje) : n4Dissolved w cert hoje k = false := by
  simp [n4Dissolved, emFalta, h]

/-- Accounts certified on 21 April 2021: the 10th day is Saturday, 1 May, a holiday, and passes to
Monday the 3rd. -/
example : [3, 4].map (fun d => n3ReportOnTime ⟨2021, 4, 21⟩ ⟨2021, 5, d⟩) = [true, false] := by
  decide +kernel

end Art62

/-! ## Article 70: extraordinary price update -/
namespace Art70

/-- Kind of service. -/
inductive Service | cleaning | canteen | other
  deriving DecidableEq, Repr

/-- Facts about a contract. -/
structure Contract where
  service : Service
  multiYear : Bool
  signedBefore2020 : Bool
  proposalBefore2020 : Bool
  labourIndexedDecisive : Bool
  impactedByDL167 : Bool

/-- Source: Lei 2/2020 [decreto] art. 70 n.º 1 (vigor 1900-01-01). A multi-year cleaning or canteen contract signed (or tendered) before 2020, whose price was determined by RMMG-indexed labour and was hit by the 2020 minimum wage decree, may have an extraordinary price update. -/
def eligible (c : Contract) : Bool :=
  (decide (c.service = .cleaning) || decide (c.service = .canteen)) && c.multiYear
    && (c.signedBefore2020 || c.proposalBefore2020) && c.labourIndexedDecisive && c.impactedByDL167

/-- Source: Lei 2/2020 [decreto] art. 70 n.º 1 (vigor 1900-01-01). The update is admitted only as strictly necessary to restore the contracted value. -/
def updateAllowed (c : Contract) (update restoreValue : Cents) : Bool :=
  eligible c && decide (0 ≤ update) && decide (update ≤ restoreValue)

/-- Source: Lei 2/2020 [decreto] art. 70 n.º 2 (vigor 1900-01-01). The portaria setting the procedure is due within 10 days of entry into force. -/
def portariaOnTime (entry publication : Date) : Bool := decide (publication ≤ fimDoPrazo entry 10)

/-- Organ of a local entity. -/
inductive Organ | executiveBody | president
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 70 n.º 3 (vigor 1900-01-01). For local entities the authorisation belongs to the executive body or its president according to the value of the contract; the president's range is a parameter. -/
def n3Organ (presidentRange : Cents → Bool) (contractValue : Cents) : Organ :=
  if presidentRange contractValue then .president else .executiveBody

/-- An update larger than the restoring value is never allowed. -/
theorem no_update_above_restore (c : Contract) (u r : Cents) (h : r < u) : updateAllowed c u r = false := by
  simp [updateAllowed]
  intro _ _
  omega

end Art70

/-! ## Article 71: extraordinary pension update -/
namespace Art71

/-- Three readings of how a) and b) combine: both amounts, only the higher, or the 6 euros of b)
instead of the 10 of a). -/
inductive Reading | cumulative | higherOnly | sixInstead
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 71 n.º 1 a) (vigor 1900-01-01). 10 euros for a pensioner whose total pensions are at most 1.5 times the IAS. -/
def aEligible (ias totalPensions : Cents) : Bool := decide (totalPensions * 2 ≤ ias * 3)

/-- Source: Lei 2/2020 [decreto] art. 71 n.º 1 b) (vigor 1900-01-01). 6 euros for a pensioner with at least one pension whose amount was updated between 2011 and 2015. -/
def bEligible (hasPensionUpdated2011to2015 : Bool) : Bool := hasPensionUpdated2011to2015

/-- Source: Lei 2/2020 [decreto] art. 71 n.º 1 (vigor 1900-01-01). Gross extraordinary amount in cents under a reading. -/
def gross (r : Reading) (a b : Bool) : Cents :=
  match r with
  | .cumulative => (if a then 1000 else 0) + (if b then 600 else 0)
  | .higherOnly => if a then 1000 else if b then 600 else 0
  | .sixInstead => if b then 600 else if a then 1000 else 0

/-- Source: Lei 2/2020 [decreto] art. 71 n.º 2 (vigor 1900-01-01). The regular January 2020 update is incorporated in the extraordinary one: only the excess is paid in addition. -/
def additionalPayment (grossAmount regularUpdate : Cents) : Cents := max 0 (grossAmount - regularUpdate)

/-- Source: Lei 2/2020 [decreto] art. 71 n.º 1 (vigor 1900-01-01). Effect on the first business day of the month after entry into force. -/
def effectDate (biz : Date → Bool) (entry : Date) : Date := nthBusinessDay biz (firstOfNextMonth entry) 1

/-- Of the three readings, `cumulative` and `higherOnly` differ exactly for pensioners meeting both
conditions. -/
theorem readings_differ_iff (a b : Bool) :
    gross .cumulative a b ≠ gross .higherOnly a b ↔ (a = true ∧ b = true) := by
  cases a <;> cases b <;> simp [gross]

/-- So does the third reading from each of the other two. -/
theorem sixInstead_differs_iff (a b : Bool) :
    (gross .sixInstead a b ≠ gross .higherOnly a b ↔ (a = true ∧ b = true)) ∧
    (gross .sixInstead a b ≠ gross .cumulative a b ↔ (a = true ∧ b = true)) := by
  cases a <;> cases b <;> simp [gross]

/-- A pensioner meeting both, with a regular update of 4.20 euros, gets 11.80, 5.80 or 1.80 more. -/
example : [Reading.cumulative, .higherOnly, .sixInstead].map
    (fun r => additionalPayment (gross r true true) 420) = [1180, 580, 180] := by
  decide

/-- Cliff at 1.5 IAS: with IAS even-valued, a pensioner at the limit gets 10 euros and one cent more gets nothing
(when b) does not apply), so the pensioner just above ends with a lower pension than the one just below. -/
theorem cliff_at_limit (ias : Cents) :
    aEligible ias (ias * 3 / 2) = true ∧ aEligible ias (ias * 3 / 2 + 1) = false := by
  simp [aEligible]
  have key : ∀ i : Int, i * 3 / 2 * 2 ≤ i * 3 ∧ i * 3 < (i * 3 / 2 + 1) * 2 := by intro i; omega
  exact key ias

/-- The additional payment never exceeds the gross amount (for non-negative regular update). -/
theorem additional_le_gross (g u : Cents) (hg : 0 ≤ g) (hu : 0 ≤ u) : additionalPayment g u ≤ g := by
  have key : ∀ g u : Int, 0 ≤ g → 0 ≤ u → max 0 (g - u) ≤ g := by intros; omega
  exact key g u hg hu

end Art71

/-! ## Article 72: passage to reserve of security forces -/
namespace Art72

/-- Situation of a member of the listed forces. -/
structure Member where
  healthAttested : Bool
  limitReached : Bool
  legalConditionsMet : Bool
  serviceYears : Nat
  age : Nat
  excludedFromPromotion : Bool
  conditionsAlreadyMetAtEntry : Bool

/-- Source: Lei 2/2020 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Passage to reserve, pre-retirement or availability only on the four listed grounds (health, limits or 36 years of service with 55 of age, exclusion from promotion, conditions already met at entry into force). -/
def mayPass (m : Member) : Bool :=
  m.healthAttested || m.limitReached
    || (m.legalConditionsMet && decide (36 ≤ m.serviceYears) && decide (55 ≤ m.age))
    || m.excludedFromPromotion || m.conditionsAlreadyMetAtEntry

/-- Source: Lei 2/2020 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Admissions and passages for the year stay within the contingent fixed by the Government. -/
def withinContingent (passages contingent : Nat) : Bool := decide (passages ≤ contingent)

/-- Having the legal conditions and 40 years of service at age 54 is not a ground by itself. -/
theorem age_gate (limit : Bool) :
    mayPass ⟨false, false, true, 40, 54, false, false⟩ = false := by decide

end Art72

/-! ## Article 73: fishing professionals -/
namespace Art73

/-- Source: Lei 2/2020 [decreto] art. 73 n.º 4 (vigor 1900-01-01). The replaced internal guideline counted three working days per landing, at most 30 days per month; this is the count it produced. -/
def guidelineDays (landings : Nat) : Nat := min 30 (3 * landings)

/-- Source: Lei 2/2020 [decreto] art. 73 n.º 2 (vigor 1900-01-01). The legislative changes are due within 90 days of entry into force. -/
def changesOnTime (entry publication : Date) : Bool := decide (publication ≤ fimDoPrazo entry 90)

/-- Source: Lei 2/2020 [decreto] art. 73 n.º 3 (vigor 1900-01-01). For access to retirement, the whole period of registration as a seafarer counts (days). -/
def countedDays (registrationDays : Nat) : Nat := registrationDays

/-- Source: Lei 2/2020 [decreto] art. 73 n.º 5 (vigor 1900-01-01). Pensions already granted and pending cases are recalculated by n.º 3, applying the more favourable criterion. -/
def recalculatedDays (oldDays registrationDays : Nat) : Nat := max oldDays (countedDays registrationDays)

/-- The replaced guideline saturates at ten landings and never exceeds 30 days. -/
theorem guideline_saturates (l : Nat) : guidelineDays l ≤ 30 ∧ (10 ≤ l → guidelineDays l = 30) := by
  unfold guidelineDays
  omega

/-- Recalculation never lowers the days already counted. -/
theorem recalc_never_lower (o r : Nat) : o ≤ recalculatedDays o r := by
  exact Nat.le_max_left _ _

end Art73

/-! ## Articles 74 and 75: retirement -/
namespace Art74_75

/-- Source: Lei 2/2020 [decreto] art. 74 n.º 1 e 2 (vigor 1900-01-01). A Madeira public slaughterhouse worker aged 55 may retire without penalty if the LTFP condition holds; applies to CGA subscribers and general-regime contributors who applied after the entry into force of Lei 7-A/2016. -/
def madeiraSlaughterhouseRetirement (age : Nat) (ltfpCondition cgaSubscriber generalRegime : Bool)
    (applied entry7A2016 : Date) : Bool :=
  decide (55 ≤ age) && ltfpCondition
    && ((cgaSubscriber || generalRegime) && decide (entry7A2016 ≤ applied))

/-- Source: Lei 2/2020 [decreto] art. 75 n.º 1 (vigor 1900-01-01). The Government defines the access conditions for people with disabilities to take effect by the end of 2020. -/
def n1InForceOnTime (entryIntoForce : Date) : Bool := decide (entryIntoForce ≤ ⟨2020, 12, 31⟩)

/-- Source: Lei 2/2020 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Profile of the beneficiaries of the early-retirement regime to be studied: incapacity of at least 60 %, at least 55 years old, and at the date they reach that age 20 civil years of relevant contributions, 15 of them with incapacity of at least 60 %. -/
def n2StudyCandidate (incapacityPct age yearsOfRecords yearsWithIncapacity60 : Nat) : Bool :=
  decide (60 ≤ incapacityPct) && decide (55 ≤ age) && decide (20 ≤ yearsOfRecords)
    && decide (15 ≤ yearsWithIncapacity60) && decide (yearsWithIncapacity60 ≤ yearsOfRecords)

end Art74_75

/-! ## Article 76: transfers to the autonomous regions -/
namespace Art76

/-- Autonomous regions. -/
inductive Region | azores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Transfer under article 48 of the regions' finance law, in cents. -/
def transferArt48 : Region → Cents
  | .azores => 189593557 * 100
  | .madeira => 182645296 * 100

/-- Source: Lei 2/2020 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Transfer under article 49 of the regions' finance law, in cents. -/
def transferArt49 : Region → Cents
  | .azores => 104276456 * 100
  | .madeira => 45661324 * 100

/-- Source: Lei 2/2020 [decreto] art. 76 n.º 1 e 2 (vigor 1900-01-01). Total transferred to a region. -/
def total (r : Region) : Cents := transferArt48 r + transferArt49 r

/-- Source: Lei 2/2020 [decreto] art. 76 n.º 4 (vigor 1900-01-01). The amounts may be adjusted for
regional GDP data updated by the end of 2020 (`gdpDataUpdate`, the day of that update). -/
def adjustmentAllowed (gdpDataUpdate : Date) : Bool := decide (gdpDataUpdate ≤ ⟨2020, 12, 31⟩)

/-- Totals in euros: 293 870 013 for the Azores and 228 306 620 for Madeira. -/
theorem totals : total .azores = 29387001300 ∧ total .madeira = 22830662000 := by decide

end Art76

end Law.Acts.Lei_2_2020.P001
