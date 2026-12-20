import Law.Common
import Law.Trabalho.Contraordenacoes

/-!
# DL 105/2021 (Estatuto dos Profissionais da Área da Cultura), batch 013

## Articles formalized
* Approving decree (`[decreto]`): art. 2 (Comissão de Acompanhamento: two-year term, composition, extraordinary
  meetings, no pay), 5 (debt regularisation: 75 % / 50 % exemption of juros de mora and costs, 12 / 6 month windows,
  36 instalments, retroactive loss), 6 (transitional regime for 2022 RPAC enrolment: 36-month stay, counting from
  1 July 2022, subsidy from 1 October 2022), 7 (portarias within 90 days of publication), 8 (review within two
  years), 11 (temporal application; one-year survival of the right to the subsídio de cessação de atividade).
* Statute (`[anexo]`): 11 (term contracts: 4 years, 3 renewals, written form), 12 (very short contracts: 35 / 70
  days, deemed six-month contract), 13 (discontinuous activity: 5 + 3 months, notice 30 / 20 days, compensation
  ≥ 30 %, the deduction rule of n.ºs 9-10, averaged subsidies, coimas), 16 (n.º 7 justified absence for shows
  abroad; coimas), 18 (50-hour six-month average, three-month compensation), 19 (notice of schedule change 7 / 3
  days), 20 (night work 7-11 hours covering 0-6 h, default 0-7 h), 21 (holiday work: rest or +100 %), 27 (bad faith
  cancellation < 15 days), 44 and 53 (conversion of pay / receipts into days: `V / (2 IAS / 30)`), 45 (35,4 % =
  26,1 % + 9,3 %), 49 (21,4 % / 5,1 %, RPAC-independent, beneficiary-and-contratante rule), 50 (70 % / 20 % base,
  monthly, IP exclusion, minimum contribution), 51 and 52 (retention, 10-20 window, leve / grave), 60 (180 days,
  equivalences excluded), 61 (when the activity is "suspended").

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Contributions are kept exact (no rounding is stated).
* Periods "a contar da entrada em vigor" run from 2022-01-01 (decreto art. 12 n.º 1); a period of `k` months ends
  on the same calendar day `k` months later (`addMonths`), and an act is timely if done strictly before that day.
  Art. 2's two-year term of the Comissão is read as running from the decree's entry into force.
* Judgment facts ("necessidades temporárias", "prejuízo sério", "injustificado", accountant certification) are
  `Bool` inputs.
* Art. 12 n.º 2: the text only exempts contracts of ≤ 35 days from written form; that a longer unwritten contract
  violates "qualquer dos números anteriores" is a reading (`veryShortViolation`).
* Art. 13 n.º 9: the whole other pay is deducted from the compensation, floored at zero (the text does not say the
  compensation can go negative). `discontinuous_deduction_cliff`: one cent more of outside pay wipes out the
  compensation. This is a policy cliff, not an inconsistency.
* Art. 20: a night period is `a` hours before midnight plus the remaining hours after; it must last 7-11 hours and
  reach 6 h, so it can start no earlier than 19 h (`night_start_bound`); the default 0-7 h satisfies n.º 1.
* Art. 44 / 53 have no per-month cap: one month with 12 IAS of pay meets the 180-day guarantee period of art. 60
  (`guarantee_iff_twelve_ias`, `one_month_can_meet_guarantee`). The days are notional by design; noted, not a finding.
  With art. 6 this is what makes a subsidy possible from 1 October 2022 although counting starts on 1 July 2022
  (`transitional_window_short`).
* Art. 51 n.º 2 and 52: compliance is payment by day 20 of the following month; paying before day 10 is not
  modelled as a breach. Art. 52 n.ºs 3-4 say "no prazo indicado" but the article indicates none; the 10-20 window
  of CRCSS art. 155 n.º 2 (read from the DB) is used as the gap filler. Noted, not a finding.
* Art. 61 n.º 4: "nesta categoria" may mean the very-short-contract category or the independent category; the
  share is a plain input (`shareAboveHalf`), strictly more than 50 %.
* Art. 50 n.º 6: the minimum is CRCSS art. 163 n.º 2 (€20,00 of contributions, updated with the IAS by n.º 8);
  it is a parameter `minC`, with the DB value as `crcMinContribution`.

## Findings
* Art. 50 n.º 5 charges independents with organised accounting the «contribuição correspondente a
  3,8 pontos percentuais a que se refere a alínea c) do n.º 3 do artigo 35.º», but that alínea reads
  «[Revogada]» in the text in force (since 2024-04-02). Only the reference to a revoked alínea is
  claimed. That the contribution may no longer be due is not: n.º 5 itself fixes the rate and the
  purpose («exclusivamente para efeitos da proteção garantida pelo Fundo»), and art. 35 n.º 3 e)
  gives the Fund «Quaisquer receitas que legalmente lhe venham a ser atribuídas».
  `orgAccountingFundRate` and `art50n5_readings_differ` compute the rejected reading too (3,8 points
  against nothing).

## Left out
* Art. 2 n.ºs 2, 5, 6 and art. 8 n.º 2 (consultative role, attendance, reports): organisational, kept as comments.
* Art. 16 n.ºs 1-6, 8-10, art. 19 n.ºs 1-3, art. 18 n.ºs 1, 3-5: general references to the Código do Trabalho.
-/

namespace Law.Acts.DL_105_2021.P013

open Law
open Law.Trabalho.Contraordenacoes (Grav)

/-! ## Dates -/

/-- Same calendar day `k` months later (the day is kept; used only with days ≤ 28 or the 1st). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Source: DL 105/2021 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The decree enters into force on 1 January 2022. -/
def entryIntoForce : Date := ⟨2022, 1, 1⟩

/-- Publication date of DL 105/2021 (Diário da República n.º 231/2021, Série I de 2021-11-29), as shown in the DB header. -/
def publication : Date := ⟨2021, 11, 29⟩

/-- Source: DL 105/2021 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Chapter V of the Statute produces effects from 1 July 2022. -/
def chapterVEffects : Date := ⟨2022, 7, 1⟩

/-- Timely: strictly before the day the period ends. -/
def within (start : Date) (months : Nat) (t : Date) : Prop := start ≤ t ∧ t < addMonths start months

instance (s : Date) (k : Nat) (t : Date) : Decidable (within s k t) := by unfold within; infer_instance

/-! ## Decreto art. 2: Comissão de Acompanhamento do Estatuto -/

/-- Source: DL 105/2021 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The Comissão is created for two years (read from entry into force). -/
def commissionEnd : Date := addMonths entryIntoForce 24

/-- Source: DL 105/2021 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Whether the Comissão exists on date `t`. -/
def commissionActive (t : Date) : Prop := within entryIntoForce 24 t

/-- Source: DL 105/2021 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The nine public bodies, a) to i); IGAC (a) presides. -/
inductive PublicBody | igac | at | dgartes | dglab | ica | act | dgss | dgert | iss
  deriving DecidableEq, Repr

def PublicBody.all : List PublicBody := [.igac, .at, .dgartes, .dglab, .ica, .act, .dgss, .dgert, .iss]

/-- Source: DL 105/2021 [decreto] art. 2 n.ºs 3-4 (vigor 1900-01-01). Members: one per public body plus one per
sector entity designated by despacho (`sectorEntities`). Government representatives (n.º 5) and observers (n.º 6)
attend but are not members. -/
def commissionSize (sectorEntities : Nat) : Nat := PublicBody.all.length + sectorEntities

/-- Source: DL 105/2021 [decreto] art. 2 n.º 7 (vigor 1900-01-01). An extraordinary meeting may be held on the
president's initiative or at the request of a majority of the members. -/
def extraordinaryMeetingAllowed (byPresident : Bool) (requesters sectorEntities : Nat) : Bool :=
  byPresident || decide (2 * requesters > commissionSize sectorEntities)

/-- Source: DL 105/2021 [decreto] art. 2 n.º 7 (vigor 1900-01-01). At least one meeting per quarter of operation. -/
def meetingsCompliant (meetingsPerQuarter : List Nat) : Bool := meetingsPerQuarter.all (· ≥ 1)

/-- Source: DL 105/2021 [decreto] art. 2 n.º 8 (vigor 1900-01-01). Members are not paid. -/
def memberPay : Cents := 0

/-- The nine public bodies alone are a majority exactly when fewer than nine sector entities are designated. -/
theorem public_bodies_majority_iff (k : Nat) : (2 * 9 > commissionSize k) ↔ k < 9 := by
  simp [commissionSize, PublicBody.all]; omega

/-! ## Decreto art. 5: regularisation of social-security debt -/

/-- Route chosen by the debtor. -/
inductive Route
  | lumpSum (paidOn : Date)
  | instalments (requestedOn : Date) (count : Nat) (defaulted : Bool)
  deriving Repr

/-- Source: DL 105/2021 [decreto] art. 5 n.ºs 1, 2, 5 (vigor 1900-01-01). Exemption rate on juros de mora and costs
of the execução fiscal: 75 % if paid within 12 months of entry into force; 50 % if instalments (≤ 36) were requested
within 6 months; none on default of an instalment, retroactively; only self-employed culture professionals. -/
def debtExemption (selfEmployedCulture : Bool) : Route → Rate
  | .lumpSum d => if selfEmployedCulture && decide (within entryIntoForce 12 d) then 75000 else 0
  | .instalments d n dflt =>
      if selfEmployedCulture && decide (within entryIntoForce 6 d) && decide (n ≤ 36) && !dflt then 50000 else 0

/-- Source: DL 105/2021 [decreto] art. 5 n.ºs 1-2 (vigor 1900-01-01). Interest and costs still owed (×10⁵, exact). -/
def interestOwedScaled (interestAndCosts : Cents) (sec : Bool) (r : Route) : Int :=
  interestAndCosts * (100000 - debtExemption sec r)

/-- Defaulting on the plan loses the whole benefit (n.º 5), whatever the timing. -/
theorem default_loses_all (sec : Bool) (d : Date) (n : Nat) : debtExemption sec (.instalments d n true) = 0 := by
  simp [debtExemption]

/-- The lump-sum window closes on 2023-01-01 and the instalment window on 2022-07-01. -/
theorem windows : addMonths entryIntoForce 12 = ⟨2023, 1, 1⟩ ∧ addMonths entryIntoForce 6 = ⟨2022, 7, 1⟩ := by
  decide

/-! ## Decreto art. 6: transitional regime -/

/-- Source: DL 105/2021 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Counting of the guarantee period starts on 1 July 2022. -/
def guaranteeCountStart : Date := ⟨2022, 7, 1⟩

/-- Source: DL 105/2021 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The subsidy can be received from 1 October 2022. -/
def subsidyAvailableFrom : Date := ⟨2022, 10, 1⟩

/-- Source: DL 105/2021 [decreto] art. 6 n.º 1 a) and n.º 2 (vigor 1900-01-01). Start of the count for a 2022 enrolment. -/
def countStartFor (enrolled : Date) : Option Date :=
  if enrolled.y = 2022 then some (if enrolled ≤ guaranteeCountStart then guaranteeCountStart else enrolled) else none

/-- Source: DL 105/2021 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). A 2022 enrollee who received the subsidy and
left the RPAC before 36 months must refund it. -/
def mustRefund (enrolled : Date) (monthsEnrolled : Nat) (receivedSubsidy : Bool) : Bool :=
  decide (enrolled.y = 2022) && receivedSubsidy && decide (monthsEnrolled < 36)

/-- Only 92 calendar days separate the start of the count from the first possible subsidy: fewer than the 180
days of art. 60, which can be met only through the notional conversion of arts. 44 / 53. -/
theorem transitional_window_short :
    subsidyAvailableFrom.toDays - guaranteeCountStart.toDays = 92 := by decide

/-! ## Decreto art. 7, 8, 11 -/

/-- Source: DL 105/2021 [decreto] art. 7 (vigor 1900-01-01). The regulating portarias are due within 90 days of publication. -/
def portariasDeadline : Date := publication.addDays 90

theorem portarias_before_chapterV : portariasDeadline = ⟨2022, 2, 27⟩ ∧ portariasDeadline < chapterVEffects := by
  decide +kernel

/-- Source: DL 105/2021 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The Statute is reviewed within two years of entry into force. -/
def reviewDeadline : Date := addMonths entryIntoForce 24

/-- The Comissão (two-year term) lapses on the very day the review is due. -/
theorem commission_ends_at_review : commissionEnd = reviewDeadline ∧ reviewDeadline = ⟨2024, 1, 1⟩ := by decide

/-- Source: DL 105/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Lei 4/2008 contracts fall under the Statute,
except validity and effects of facts wholly completed before entry into force. -/
def statuteGoverns (underLei4_2008 factWhollyBeforeEntry : Bool) : Bool := underLei4_2008 && !factWhollyBeforeEntry

/-- Source: DL 105/2021 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Economically dependent independents who had
acquired the right to the subsídio de cessação at entry into force keep it for one year. -/
def cessationRightKept (acquiredAtEntry : Bool) (t : Date) : Bool := acquiredAtEntry && decide (within entryIntoForce 12 t)

/-! ## Anexo art. 11: term contracts -/

/-- Source: DL 105/2021 [anexo] art. 11 n.ºs 1-4 (vigor 1900-01-01). Validity of a term contract: objective temporary
need and strictly necessary period; ≤ 48 months including renewals; for a fixed term (`certo`) the duration agreed
in writing and at most three renewals, each agreed expressly in writing. -/
def termContractValid (temporaryNeed strictlyNecessary certo durationInWriting renewalsInWriting : Bool)
    (totalMonths renewals : Nat) : Bool :=
  temporaryNeed && strictlyNecessary && decide (totalMonths ≤ 48) &&
    (!certo || (durationInWriting && decide (renewals ≤ 3) && (renewals == 0 || renewalsInWriting)))

/-- Source: DL 105/2021 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Breach of n.º 1 is a muito grave contraordenação. -/
def termContractCoima (temporaryNeed strictlyNecessary : Bool) : Option Grav :=
  if temporaryNeed && strictlyNecessary then none else some .mg

/-! ## Anexo art. 12: very short contracts -/

/-- Source: DL 105/2021 [anexo] art. 12 n.ºs 2-4 (vigor 1900-01-01). Breach: an unwritten contract over 35 days
(reading), or ≤ 35-day contracts between the same pair exceeding 70 days in the civil year. -/
def veryShortViolation (days priorShortDaysThisYear : Nat) (written : Bool) : Bool :=
  (decide (days > 35) && !written) || (decide (days ≤ 35) && decide (priorShortDaysThisYear + days > 70))

/-- Source: DL 105/2021 [anexo] art. 12 n.º 4 (vigor 1900-01-01). On breach the contract is deemed made for six
months, counted from the start of the first earlier contract under the same provisions. -/
def veryShortDeemedEnd (days prior : Nat) (written : Bool) (firstStart : Date) : Option Date :=
  if veryShortViolation days prior written then some (addMonths firstStart 6) else none

/-- Two 35-day contracts are fine; a single extra day converts the relationship into a six-month contract. -/
theorem very_short_cliff : veryShortViolation 35 35 false = false ∧ veryShortViolation 1 70 false = true := by decide

/-! ## Anexo art. 13: discontinuous activity -/

/-- Source: DL 105/2021 [anexo] art. 13 n.º 2 (vigor 1900-01-01). At least 5 full-time months a year, 3 of them consecutive. -/
def discontinuousMinimumOk (fullTimeMonths longestConsecutive : Nat) : Bool :=
  decide (fullTimeMonths ≥ 5) && decide (longestConsecutive ≥ 3) && decide (longestConsecutive ≤ fullTimeMonths)

/-- Source: DL 105/2021 [anexo] art. 13 n.ºs 4-5 (vigor 1900-01-01). Inactivity periods exist only if the contract is
written and states the annual hours or full-time days. -/
def hasInactivityPeriods (written annualIndicated : Bool) : Bool := written && annualIndicated

/-- Source: DL 105/2021 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Minimum call-back notice: 30 days if the worker
exercises another activity (n.º 8 a)), 20 days otherwise. -/
def minCallNotice (otherActivity : Bool) : Nat := if otherActivity then 30 else 20

/-- Source: DL 105/2021 [anexo] art. 13 n.º 8 b) (vigor 1900-01-01). Compensation ≥ 30 % of base pay. -/
def compensationOk (base comp : Cents) : Bool := decide (comp * 100000 ≥ base * 30000)

/-- Source: DL 105/2021 [anexo] art. 13 n.ºs 9-10 (vigor 1900-01-01). Compensation due when the worker earns `other`
elsewhere: deducted only if `other` ≥ the discontinuous-contract pay, unless the other contract pre-existed the
inactivity or `other` ≤ the minimum wage (`smn`). Floored at zero. -/
def compensationDue (comp contractPay other smn : Cents) (preExisting : Bool) : Cents :=
  if preExisting || decide (other ≤ smn) then comp
  else if other ≥ contractPay then max 0 (comp - other) else comp

/-- Source: DL 105/2021 [anexo] art. 13 n.º 8 c) (vigor 1900-01-01). Holiday / Christmas subsidy base: mean of the
last 12 months of pay and compensation (or of the whole contract if shorter); `monthly` most recent first. -/
def subsidyBase (monthly : List Cents) : Cents :=
  let xs := monthly.take 12
  if xs.length = 0 then 0 else xs.foldr (· + ·) 0 / xs.length

/-- Source: DL 105/2021 [anexo] art. 13 n.º 12 (vigor 1900-01-01). Forbidden forms for a discontinuous contract. -/
inductive Form | openEnded | term | veryShort | temporaryAgency
  deriving DecidableEq, Repr

def discontinuousFormAllowed : Form → Bool | .openEnded => true | _ => false

/-- Source: DL 105/2021 [anexo] art. 13 n.º 14 (vigor 1900-01-01). Breach of n.ºs 6, 8, 11 a)-b) is grave. -/
def discontinuousCoima (breach6 breach8 breach11a breach11b : Bool) : Option Grav :=
  if breach6 || breach8 || breach11a || breach11b then some .grave else none

/-- All-or-nothing deduction: one cent less than the contract pay keeps the full compensation, the full contract pay
wipes it out (when the compensation does not exceed the pay and the pay is above the minimum wage). -/
theorem discontinuous_deduction_cliff (comp pay smn : Int) (h1 : comp ≤ pay) (h2 : smn < pay - 1) :
    compensationDue comp pay (pay - 1) smn false = comp ∧ compensationDue comp pay pay smn false = 0 := by
  unfold compensationDue
  have a1 : ¬ (pay - 1 ≤ smn) := by omega
  have a2 : ¬ (pay - 1 ≥ pay) := by omega
  have a3 : ¬ (pay ≤ smn) := by omega
  have a4 : max 0 (comp - pay) = 0 := by omega
  simp [a1, a2, a3, a4]

/-! ## Anexo art. 16: absences abroad, coimas -/

/-- Source: DL 105/2021 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Justified absence (unpaid) for a public show abroad:
at most 3 days a year, notice ≥ 30 days with the reason, no serious prejudice. -/
def abroadAbsenceJustified (showAbroad seriousPrejudice : Bool) (daysAlreadyUsed requested notice : Nat) : Bool :=
  showAbroad && !seriousPrejudice && decide (daysAlreadyUsed + requested ≤ 3) && decide (notice ≥ 30)

/-- Source: DL 105/2021 [anexo] art. 16 n.º 11 (vigor 1900-01-01). Discrimination (n.º 3) or harassment (n.º 4) is muito grave. -/
def rightsCoima (discrimination harassment : Bool) : Option Grav :=
  if discrimination || harassment then some .mg else none

/-! ## Anexo art. 18-21: working time -/

/-- Source: DL 105/2021 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Average of at most 50 hours a week over six months. -/
def sixMonthAverageOk (weeklyHours : List Nat) : Bool :=
  decide (weeklyHours.foldr (· + ·) 0 ≤ 50 * weeklyHours.length)

/-- Source: DL 105/2021 [anexo] art. 18 n.ºs 6-7 (vigor 1900-01-01). Work on a complementary rest day must be
compensated within three months; a late compensation is a muito grave contraordenação. -/
def restDayCompensationCoima (workedOn compensatedOn : Date) : Option Grav :=
  if compensatedOn < addMonths workedOn 3 then none else some .mg

/-- Source: DL 105/2021 [anexo] art. 19 n.º 4 (vigor 1900-01-01). A schedule change needs prior consultation and
posting 7 days (3 for a microempresa) before it applies. -/
def scheduleChangeOk (consulted micro : Bool) (posted start : Date) : Bool :=
  consulted && decide ((posted.addDays (if micro then 3 else 7)) ≤ start)

/-- Source: DL 105/2021 [anexo] art. 20 n.º 1 (vigor 1900-01-01). A night period starting `a` hours before midnight
and lasting `len` hours: 7 to 11 hours, covering 0 h to 6 h. -/
def nightPeriodValid (a len : Nat) : Bool := decide (7 ≤ len) && decide (len ≤ 11) && decide (a + 6 ≤ len)

/-- Source: DL 105/2021 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Default night period without IRCT: 0 h to 7 h. -/
def defaultNight : Nat × Nat := (0, 7)

theorem default_night_valid : nightPeriodValid defaultNight.1 defaultNight.2 = true := by decide

/-- A valid night period never starts before 19 h (at most 5 hours before midnight). -/
theorem night_start_bound (a len : Nat) (h : nightPeriodValid a len = true) : a ≤ 5 := by
  simp [nightPeriodValid] at h; omega

/-- Source: DL 105/2021 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Holiday work, unless otherwise agreed: equal
compensatory rest (within the three months of art. 18 n.º 6) or +100 % pay, at the employer's choice. -/
inductive HolidayChoice | rest | pay
  deriving DecidableEq, Repr

/-- Source: DL 105/2021 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Pay for a holiday day worked (`dayPay` normal). -/
def holidayPay (choice : HolidayChoice) (dayPay : Cents) : Cents :=
  match choice with | .rest => dayPay | .pay => 2 * dayPay

/-- Source: DL 105/2021 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Neither rest nor the increase given: grave. -/
def holidayCoima (restGrantedInTime increasePaid agreedOtherwise : Bool) : Option Grav :=
  if agreedOtherwise || restGrantedInTime || increasePaid then none else some .grave

/-! ## Anexo art. 27: culpa in contrahendo -/

/-- Source: DL 105/2021 [anexo] art. 27 n.º 2 (vigor 1900-01-01). An unjustified cancellation of an invited cultural
activity with less than 15 days' notice is contrary to good faith. -/
def cancellationBadFaith (justified : Bool) (noticeDays : Nat) : Bool := !justified && decide (noticeDays < 15)

/-! ## Anexo art. 44, 53, 60: guarantee period -/

/-- Source: DL 105/2021 [anexo] art. 44 n.ºs 1-2 (vigor 2024-04-02). Days credited for a month's pay `vrm`:
`vrm / (2 IAS / 30) = 15 vrm / IAS`, here floored for display only. -/
def payToDays (vrm ias : Cents) : Int := 15 * vrm / ias

/-- Source: DL 105/2021 [anexo] art. 53 n.ºs 1-2 (vigor 2024-04-02). The same formula for the receipts `vre` of an independent. -/
def receiptsToDays (vre ias : Cents) : Int := 15 * vre / ias

/-- Monthly record: amount, contributions effectively paid, equivalence registration. -/
structure MonthRec where
  value : Cents
  paid : Bool
  equivalence : Bool

/-- Source: DL 105/2021 [anexo] art. 60 n.ºs 1-2 (vigor 1900-01-01). 180 days with contributions effectively paid;
equivalence periods do not count. Exact comparison: Σ 15 v / IAS ≥ 180. -/
def guaranteeMet (recs : List MonthRec) (ias : Cents) : Prop :=
  15 * ((recs.filter (fun r => r.paid && !r.equivalence)).map (·.value)).foldr (· + ·) 0 ≥ 180 * ias

/-- The 180-day guarantee period is reached exactly at 12 IAS of counted pay. -/
theorem guarantee_iff_twelve_ias (recs : List MonthRec) (ias : Int) :
    guaranteeMet recs ias ↔ ((recs.filter (fun r => r.paid && !r.equivalence)).map (·.value)).foldr (· + ·) 0 ≥ 12 * ias := by
  unfold guaranteeMet
  generalize ((recs.filter (fun r => r.paid && !r.equivalence)).map (·.value)).foldr (· + ·) 0 = s
  simp only [Cents] at *; omega

/-- No per-month cap: a single month of 12 IAS meets the guarantee period. -/
theorem one_month_can_meet_guarantee (ias : Int) : guaranteeMet [⟨12 * ias, true, false⟩] ias := by
  show 15 * (12 * ias + 0) ≥ 180 * ias
  omega

/-- Two IAS in a month credit exactly 30 days. -/
theorem two_ias_is_thirty_days (ias : Int) (h : 0 < ias) : payToDays (2 * ias) ias = 30 := by
  unfold payToDays
  rw [show 15 * (2 * ias) = 30 * ias by omega]; exact Int.mul_ediv_cancel 30 (by omega)

/-! ## Anexo art. 45, 49, 50: contribution rates and bases -/

/-- Source: DL 105/2021 [anexo] art. 45 (vigor 2024-04-02). Very short contracts: 35,4 % total, 26,1 % employer,
9,3 % worker, unless the general regime is more favourable (`generalTotal`). -/
def veryShortEmployerRate : Rate := 26100
def veryShortWorkerRate : Rate := 9300
def veryShortTotal (generalTotal : Rate) : Rate := min 35400 generalTotal

/-- Source: DL 105/2021 [anexo] art. 35 n.º 3 a) (vigor 2024-04-02). 7,5 points of the art. 45 employer rate go to the Fund. -/
def fundShareVeryShort : Rate := 7500

theorem veryShort_rates_add_up : veryShortEmployerRate + veryShortWorkerRate = 35400 ∧
    fundShareVeryShort < veryShortEmployerRate := by decide

/-- Source: DL 105/2021 [anexo] art. 49 n.º 1 (vigor 2024-04-02). Independent culture workers: 21,4 %. -/
def independentRate : Rate := 21400

/-- Source: DL 105/2021 [anexo] art. 49 n.ºs 2-4 (vigor 2024-04-02). Rate owed by an entity: 5,1 % as beneficiary,
whether or not the worker is in the RPAC; if also the contratante (CRCSS arts. 140, 140-A) for the same activity and
worker, only the beneficiary rate. -/
def entityRate (isBeneficiary isContratante : Bool) (contratanteRate : Rate) : Rate :=
  if isBeneficiary then 5100 else if isContratante then contratanteRate else 0

/-- Source: DL 105/2021 [anexo] art. 35 n.º 3 b) (vigor 2024-04-02). 5,1 points of the art. 49 beneficiary rate go to the Fund. -/
def fundShareBeneficiary : Rate := 5100

theorem beneficiary_rate_wholly_to_fund (c : Rate) : entityRate true true c = fundShareBeneficiary := rfl

/-- Source: DL 105/2021 [anexo] art. 50 n.ºs 1, 3, 4 (vigor 2022-09-28). Receipt kind: services (70 % base), goods
(20 % base), intellectual property (excluded unless the art. 54 n.º 3 option is taken). -/
inductive Kind | services | goods | ip (optedIn : Bool)
  deriving DecidableEq, Repr

def baseShare : Kind → Rate
  | .services => 70000 | .goods => 20000 | .ip true => 70000 | .ip false => 0

/-- Source: DL 105/2021 [anexo] art. 50 n.ºs 2, 4, 8 (vigor 2022-09-28). Monthly contribution on the month's
receipts at rate `r` (exact, units of 10⁻¹⁰ cent: cents × milli-% × milli-%). The IP option is treated as services. -/
def monthlyContribScaled (receipts : List (Cents × Kind)) (r : Rate) : Int :=
  (receipts.map (fun p => p.1 * baseShare p.2 * r)).foldr (· + ·) 0

/-- Source: DL 105/2021 [anexo] art. 35 n.º 3 c) (vigor 2024-04-02). The DB text of this alínea is "[Revogada]". -/
def art35n3cRevoked : Bool := true

/-- Source: DL 105/2021 [anexo] art. 50 n.º 5 (vigor 2022-09-28). Fund-only rate for independents
with organised accounting: the 3,8 points that n.º 5 itself fixes (`selfStanding`). The other value,
nothing because art. 35 n.º 3 c) was revoked, is the rejected reading. -/
def orgAccountingFundRate (selfStanding : Bool) : Rate :=
  if selfStanding || !art35n3cRevoked then 3800 else 0

/-- Source: CRCSS (Lei 110/2009) [anexo] art. 163 n.º 2 (vigor 2019-01-01). Minimum contribution of €20,00 (updated with the IAS, n.º 8). -/
def crcMinContribution : Cents := 2000

/-- Source: DL 105/2021 [anexo] art. 50 n.ºs 6-7 (vigor 2022-09-28). The worker pays at least the CRCSS minimum
(`minC`), also in months of subsidy (×10¹⁰ to match `monthlyContribScaled`). -/
def workerMonthlyScaled (receipts : List (Cents × Kind)) (minC : Cents) : Int :=
  max (minC * 10000000000) (monthlyContribScaled receipts independentRate)

/-- The rejected reading, in which nothing is due because art. 35 n.º 3 c) was revoked, differs from
the rate that art. 50 n.º 5 fixes on every positive service receipt. Only the reference to the
revoked alínea is a finding, not this effect. -/
theorem art50n5_readings_differ (v : Cents) (h : 0 < v) :
    monthlyContribScaled [(v, .services)] (orgAccountingFundRate true) ≠
      monthlyContribScaled [(v, .services)] (orgAccountingFundRate false) := by
  simp [monthlyContribScaled, orgAccountingFundRate, art35n3cRevoked, baseShare]; simp only [Cents] at *; omega

/-! ## Anexo art. 51, 52: payment -/

/-- Source: DL 105/2021 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Retention applies to a legal person or a natural
person with (or obliged to have) organised accounting. -/
def retentionApplies (legalPerson orgAccounting : Bool) : Bool := legalPerson || orgAccounting

/-- Day 20 of the month after `(y, m)`. -/
def day20Next (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 20⟩ else ⟨y, m + 1, 20⟩

/-- Source: DL 105/2021 [anexo] art. 51 n.ºs 2, 5 (vigor 1900-01-01). Retained and own contributions are paid by day
20 of the next month; late payment within 30 days of the deadline is leve, later (or never) grave. -/
def latePaymentCoima (y m : Nat) (paidOn : Option Date) : Option Grav :=
  match paidOn with
  | none => some .grave
  | some p =>
      if p ≤ day20Next y m then none
      else if p ≤ (day20Next y m).addDays 30 then some .leve else some .grave

/-- Source: Lei 110/2009 [anexo] art. 155 n.º 2 (vigor 2018-01-10). Independents pay between day 10 and 20 of the
following month: used as the "prazo indicado" missing from DL 105/2021 art. 52. -/
def crcIndependentDeadline (y m : Nat) : Date := day20Next y m

/-- Source: DL 105/2021 [anexo] art. 52 n.ºs 1-4 (vigor 1900-01-01). Without retention the beneficiary adds its
contribution to the price and hands it to the worker, who pays both; same leve / grave scale. -/
def noRetentionCoima (handedOver : Bool) (y m : Nat) (paidOn : Option Date) : Option Grav :=
  if !handedOver then some .grave
  else match paidOn with
    | none => some .grave
    | some p =>
        if p ≤ crcIndependentDeadline y m then none
        else if p ≤ (crcIndependentDeadline y m).addDays 30 then some .leve else some .grave

theorem december_rolls_over : latePaymentCoima 2024 12 (some ⟨2025, 2, 19⟩) = some .leve ∧
    latePaymentCoima 2024 12 (some ⟨2025, 2, 20⟩) = some .grave := by decide

/-! ## Anexo art. 61: suspension of the activity -/

/-- Situation of the applicant. -/
inductive Situation
  /-- very short contract worker; `alsoIndependent` with more than 50 % of the last 12 months' pay in the category -/
  | veryShort (contractCeased alsoIndependent shareAboveHalf lastMonthAtMinimum : Bool)
  | independentSimplified (lastMonthAtMinimum : Bool)
  | independentProfit (noInvoicingLastMonth certified verified : Bool)

/-- Source: DL 105/2021 [anexo] art. 61 n.ºs 1-4 (vigor 1900-01-01). Whether the cultural activity is suspended. -/
def activitySuspended : Situation → Bool
  | .veryShort ceased alsoIndep above atMin => if alsoIndep && above then atMin else ceased
  | .independentSimplified atMin => atMin
  | .independentProfit noInv cert ver => noInv && cert && ver

/-- Under n.º 4 the ceasing of the contract is no longer enough: the minimum-contribution test of n.º 2 governs. -/
theorem n4_displaces_cessation : activitySuspended (.veryShort true true true false) = false ∧
    activitySuspended (.veryShort true true false false) = true := by decide

end Law.Acts.DL_105_2021.P013
