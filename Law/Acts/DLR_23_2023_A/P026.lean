import Law.Common
import Law.Prazos.Counting

/-!
# DLR 23/2023/A — Azores teaching-career statute (Estatuto do Pessoal Docente), batch 026

Arts. 80–120 of the [anexo]: overtime pay, performance prizes, stability incentives, permuta and
deslocação, requisição / destacamento, distribution of service, working time, reductions of the
lesson component and dispensa of the lesson component on medical grounds.

## Articles formalized (all, [anexo])
80 (overtime +25 % / +37,5 %, night ×1,25), 81 (prize = one month, at most twice, 30-day ex officio
period), 83 (subsídio de fixação 45/35/25 % by three-year module), 84 (interest subsidy: Euribor 6 m,
≤ 15 years, once, 5-year sale lock), 86 (+2 values after three consecutive school years),
88 (stay obligation, mobility ban, repayment within 90 days), 91 (permuta admissibility),
92 (twice per career, ≥ 4 school years apart, stay ≥ 4 years), 93 (10 working days for request and
decision), 94 (withdrawal within 5 working days), 96 (deslocação: conditions, 3 working days,
1 October, 24 h), 99 (one year + one extension, vacancy after > 4 years), 101 (request by 31 May),
103 (class barred for relatives), 104 (≥ 5 working days, selection orders), 105 (> 30 days
substitution), 110 (35 h, 11 h individual work, establishment time), 111 (22 h in 45-minute tempos),
112 (≤ lesson component, ≤ 3 levels, ≤ 5 consecutive / 7 interpolated per day), 115 (≤ 50 % / 2
tempos with pupils), 116 (overtime cap 5 h, prohibitions), 117 (age/service reductions),
119 (dispensa conditions, 24 / 48 months, six-monthly board), 120 (31 May, 6-month / one-year grants,
partial-dispensa hours).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentage amounts are exact via
  `Law.scaled` (units of 10⁻⁵ cent). Reference values (hourly value, monthly pay, índice 100,
  Euribor, the Government's ceiling) are parameters.
* Art. 80: "compensadas por um acréscimo" read as the overtime hour being paid at 125 % / 137,5 % of
  the hourly value. N.º 2 "valor da hora suplementar diurna" does not say which daytime value
  (first or subsequent hour): both readings are encoded and `night_readings_differ` gives the gap.
* Art. 116 n.º 5 "tem por base a duração da componente letiva" read as: hourly value = weekly lesson
  pay / weekly lesson component (no formula or rounding in the text).
* Working-day periods use `Law.Prazos.addC` over a calendar `Cal` (regional holidays are the caller's
  calendar); days are `Date.toDays` numbers. Art. 88's 90 days have no counting rule in the text and
  are an input in days.
* School years are indexed by the calendar year in which they start; "31 de maio do ano escolar
  anterior" to school year `Y` is 31 May of calendar year `Y` (`requestDeadline`). Art. 120 n.º 7
  "um ano escolar" is counted as 12 months for the 24/48-month ceilings.
* Art. 117 n.º 3: the reductions for school year `Y` are computed from age and service at the end of
  school year `Y − 1` (a requirement met during `Y` takes effect from `Y + 1`).
* Art. 120 n.º 8 is ambiguous; read as: hours in the new functions = ⌊35 × dispensed lesson hours /
  reduced lesson component⌋.
* Judgment calls ("motivos atendíveis", "conveniência de serviço", "casos excecionais",
  deliberations, the junta médica's assessment) are Bool inputs.

## Notes (not findings)
* Arts. 110 n.º 3–4 / 111 n.º 2 / 117 n.º 2: if the 22 "horas" of the lesson component were clock
  hours, the time registered at the establishment (22 h + 4 × 45 min = 25 h) would exceed the 24 h
  left by 35 h minus the 11 h of individual work (`clock_reading_overflows`), and the 2 h reduction
  "na componente com alunos" would exceed its 90 minutes (`clock_reduction_exceeds_pupil_time`). Art.
  111 n.º 2 counts the hours "em tempos de 45 minutos"; on that reading both fit
  (`tempo_reading_fits`, `tempo_reduction_fits`). Reading-dependent, so a note.
* Art. 116 n.º 4 takes the overtime that the teacher cannot refuse (n.º 2) out of the 5 h weekly cap:
  that overtime has no weekly cap in art. 116 (`compulsory_overtime_uncapped`); art. 112 n.º 3
  (≤ 7 interpolated lesson hours per day, unless the teacher agrees) still bounds the day. Explicit
  choice of the text, so a note.
* Art. 99: one requisição lasts at most two school years (`requisicao_single_no_vacancy`), so the
  vacancy of n.º 3 (> 4 years away) needs successive requisições / destacamentos.
* Art. 104 n.º 4–5: the compulsory order is the exact reverse of the voluntary one; when all four
  criteria tie there is no further tiebreaker (`selection_tie_unresolved`).
* Art. 115 n.º 3 and art. 117 n.º 4 state the same 50 % / two-tempo limit (`pupil_limits_agree`).
* Art. 83 n.º 2 lists the rates 25/35/45 % in ascending order; n.º 3 assigns them in descending order
  by module. Not a conflict.

## Findings
None.

## Left out
Art. 84 n.º 2 / 7 (contract, land-registry annotation), art. 101 n.º 1–2 (competence and reasons),
art. 103 n.º 1 / 4, art. 104 n.º 1–2 / 6, art. 105 n.º 1 / 3–4 (guiding principles of distribution),
art. 112 n.º 1 / 4–5, art. 119 n.º 2–5 / 8–9, art. 120 n.º 2 / 4–6 (contents of the files and the
board's report), cross-references to arts. 69, 113, 114 (not read; their conditions are inputs).
-/

namespace Law.Acts.DLR_23_2023_A.P026

open Law Law.Prazos

/-! ## Art. 80 — overtime pay -/

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 1 a) (vigor 1900-01-01). Pay multiplier of the first weekly daytime overtime hour (+25 %). -/
def firstHourMult : Rate := 125000

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 1 b) (vigor 1900-01-01). Pay multiplier of subsequent daytime overtime hours (+37,5 %). -/
def laterHourMult : Rate := 137500

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 1 (vigor 1900-01-01). Multiplier of the `k`-th weekly daytime overtime hour (`k` from 1). -/
def dayMult (k : Nat) : Rate := if k ≤ 1 then firstHourMult else laterHourMult

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 1 (vigor 1900-01-01). Weekly pay for `n` daytime overtime hours at hourly value `h` (10⁻⁵ cent). -/
def dayOvertimePay (h : Cents) (n : Nat) : Int :=
  if n = 0 then 0 else scaled h firstHourMult + scaled h laterHourMult * ((n - 1 : Nat) : Int)

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 2 (vigor 1900-01-01). Night coefficient 1,25 (milli-percent). -/
def nightCoef : Rate := 125000

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 2 (vigor 1900-01-01). Night hour multiplier = daytime multiplier × 1,25; reading A: daytime value of the same rank `k`. -/
def nightMultRank (k : Nat) : Rate := dayMult k * nightCoef / 100000

/-- Source: DLR 23/2023/A [anexo] art. 80 n.º 2 (vigor 1900-01-01). Reading B: every night hour is 1,25 × the first-hour daytime value. -/
def nightMultFirst : Rate := firstHourMult * nightCoef / 100000

theorem night_mult_values : nightMultRank 1 = 156250 ∧ nightMultRank 2 = 171875 ∧ nightMultFirst = 156250 := by
  decide

/-- The two readings of art. 80 n.º 2 part from the second weekly overtime hour on (15,625 points). -/
theorem night_readings_differ (k : Nat) (hk : 2 ≤ k) : nightMultRank k - nightMultFirst = 15625 := by
  have : ¬ k ≤ 1 := by omega
  simp [nightMultRank, nightMultFirst, dayMult, this, firstHourMult, laterHourMult, nightCoef]

/-- Each extra daytime hour adds 137,5 % of the hourly value. -/
theorem dayOvertime_step (h : Cents) (n : Nat) (hn : 1 ≤ n) :
    dayOvertimePay h (n + 1) = dayOvertimePay h n + scaled h laterHourMult := by
  unfold dayOvertimePay
  have h1 : n + 1 ≠ 0 := by omega
  have h2 : n ≠ 0 := by omega
  simp only [h1, h2, if_false]
  have : ((n + 1 - 1 : Nat) : Int) = ((n - 1 : Nat) : Int) + 1 := by omega
  rw [this, Int.mul_add, Int.mul_one, Int.add_assoc]

/-! ## Art. 81 — performance prize -/

structure PrizeCase where
  quadro : Bool            -- docente do quadro
  inService : Bool         -- em efetividade de serviço docente
  excelente : Bool         -- avaliação de Excelente no período
  prizesBefore : Nat       -- prizes already received in the career
  stillInServiceAtPay : Bool

/-- Source: DLR 23/2023/A [anexo] art. 81 n.º 3 (vigor 1900-01-01). At most two prizes per career. -/
def maxPrizes : Nat := 2

/-- Source: DLR 23/2023/A [anexo] art. 81 n.º 1-3 (vigor 1900-01-01). Prize due (one monthly pay, paid early next year if still in service). -/
def prizeDue (c : PrizeCase) : Bool :=
  c.quadro && c.inService && c.excelente && decide (c.prizesBefore < maxPrizes) && c.stillInServiceAtPay

/-- Source: DLR 23/2023/A [anexo] art. 81 n.º 1 (vigor 1900-01-01). Prize amount = one monthly remuneration. -/
def prizeAmount (c : PrizeCase) (monthly : Cents) : Cents := if prizeDue c then monthly else 0

/-- Source: DLR 23/2023/A [anexo] art. 81 n.º 4 (vigor 1900-01-01). Ex officio processing within 30 days of the end of the period, unless the teacher opted for the art. 69 n.º 1 reduction. -/
def exOfficioOnTime (optedArt69Reduction : Bool) (daysAfterPeriodEnd : Nat) : Bool :=
  optedArt69Reduction || decide (daysAfterPeriodEnd ≤ 30)

/-- Career count of prizes along a sequence of evaluation periods (flag = Excelente with other
conditions met). -/
def careerPrizes : List Bool → Nat → Nat
  | [], n => n
  | b :: bs, n => careerPrizes bs (if b && decide (n < maxPrizes) then n + 1 else n)

theorem careerPrizes_le (l : List Bool) (n : Nat) (hn : n ≤ maxPrizes) : careerPrizes l n ≤ maxPrizes := by
  induction l generalizing n with
  | nil => simpa [careerPrizes]
  | cons b bs ih =>
    simp only [careerPrizes]
    apply ih
    split <;> simp_all [maxPrizes] <;> omega

/-- However many Excelente periods, a career yields at most two prizes. -/
theorem career_at_most_two (l : List Bool) : careerPrizes l 0 ≤ 2 :=
  careerPrizes_le l 0 (by decide)

/-! ## Art. 83 — subsídio de fixação -/

/-- Source: DLR 23/2023/A [anexo] art. 83 n.º 1-3 (vigor 1900-01-01). Rate for year `k` (from 1): 45 % in the first three-year module, 35 % in the second, 25 % afterwards. -/
def fixacaoRate (k : Nat) : Rate :=
  match (k - 1) / 3 with
  | 0 => 45000
  | 1 => 35000
  | _ => 25000

/-- Source: DLR 23/2023/A [anexo] art. 83 n.º 2 (vigor 1900-01-01). Subsidy = rate × value of índice 100 (exact, 10⁻⁵ cent). -/
def fixacaoAmount (indice100 : Cents) (k : Nat) : Int := scaled indice100 (fixacaoRate k)

theorem fixacao_nonincreasing (j k : Nat) (h : j ≤ k) : fixacaoRate k ≤ fixacaoRate j := by
  unfold fixacaoRate
  have : (j - 1) / 3 ≤ (k - 1) / 3 := Nat.div_le_div_right (by omega)
  split <;> split <;> simp_all <;> omega

theorem fixacao_values : fixacaoRate 1 = 45000 ∧ fixacaoRate 3 = 45000 ∧ fixacaoRate 4 = 35000 ∧
    fixacaoRate 7 = 25000 ∧ fixacaoRate 30 = 25000 := by decide

/-! ## Art. 84 — interest subsidy -/

structure InterestCase where
  ownHome : Bool                -- aquisição / beneficiação de casa própria
  permanentResidence : Bool
  schoolInCity : Bool
  inTerritorioEducativo : Bool  -- within the school's educational territory
  inConcelho : Bool             -- within the municipality
  usedBefore : Bool

/-- Source: DLR 23/2023/A [anexo] art. 84 n.º 1, 5 (vigor 1900-01-01). Eligibility for the interest subsidy (area: educational territory, or the concelho for city schools; once only). -/
def interestEligible (c : InterestCase) : Bool :=
  c.ownHome && c.permanentResidence &&
    (if c.schoolInCity then c.inConcelho else c.inTerritorioEducativo) && !c.usedBefore

/-- Source: DLR 23/2023/A [anexo] art. 84 n.º 3-4 (vigor 1900-01-01). Region's rate = Euribor 6 months, capped by the Government's ceiling, for at most 15 years from signature. -/
def interestSubsidyRate (euribor6m ceiling : Rate) (yearsSinceSignature : Nat) : Rate :=
  if yearsSinceSignature < 15 then min euribor6m ceiling else 0

/-- Source: DLR 23/2023/A [anexo] art. 84 n.º 6 (vigor 1900-01-01). Sale allowed only from five years after the contract's end, or with full repayment. -/
def saleAllowed (yearsAfterContractEnd : Nat) (fullyRepaid : Bool) : Bool :=
  decide (5 ≤ yearsAfterContractEnd) || fullyRepaid

/-- Without full repayment, no sale before five years after the contract's end. -/
theorem sale_lock (y : Nat) (h : y < 5) : saleAllowed y false = false := by
  simp [saleAllowed]; omega

/-! ## Art. 86 — service-time bonus -/

/-- Source: DLR 23/2023/A [anexo] art. 86 n.º 1 (vigor 1900-01-01). Bonus in values added to the professional graduation. -/
def stabilityBonus : Nat := 2

/-- Source: DLR 23/2023/A [anexo] art. 86 n.º 1-2 (vigor 1900-01-01). Bonus applies: three consecutive (complete, for fixed-term) school years in the same unit, and only for the first competition after them. -/
def bonusApplies (fixedTerm : Bool) (consecutiveYears : Nat) (yearsComplete : Bool)
    (firstApplicationAfter : Bool) : Nat :=
  if decide (3 ≤ consecutiveYears) && (!fixedTerm || yearsComplete) && firstApplicationAfter
  then stabilityBonus else 0

/-! ## Art. 88 — stay obligation -/

/-- Source: DLR 23/2023/A [anexo] art. 88 n.º 1 (vigor 1900-01-01). Access to incentives requires the declared option to stay three years. -/
def incentivesAccess (declaredStayOption : Bool) : Bool := declaredStayOption

/-- Source: DLR 23/2023/A [anexo] art. 88 n.º 2 (vigor 1900-01-01). A teacher who opted to stay may not apply to any mobility instrument. -/
def mayApplyMobility (optedStay : Bool) : Bool := !optedStay

/-- Source: DLR 23/2023/A [anexo] art. 88 n.º 3-4 (vigor 1900-01-01). On breach of the stay obligation, repayment is due within 90 days of notification; afterwards, coercive collection. -/
def coerciveCollection (breached repaid : Bool) (daysAfterNotification : Nat) : Bool :=
  breached && !repaid && decide (90 < daysAfterNotification)

/-! ## Arts. 91–94 — permuta -/

structure Permutant where
  definitive : Bool
  grupo : Nat
  escalao : Nat
  stabilityIncentives : Bool
  activeTeaching : Bool
  executiveMember : Bool
  suspendedPost : Bool
  dispensaLast3Years : Bool
  retirementWithin5Years : Bool

/-- Source: DLR 23/2023/A [anexo] art. 91 n.º 3 (vigor 1900-01-01). Situations barring a permutant. -/
def barred (p : Permutant) : Bool :=
  (!p.activeTeaching && !p.executiveMember) || p.suspendedPost || p.dispensaLast3Years ||
    p.retirementWithin5Years

/-- Source: DLR 23/2023/A [anexo] art. 91 n.º 2 (vigor 1900-01-01). Cumulative conditions between definitive teachers: same group, escalões ≤ 2 apart, no stability incentives. -/
def permutaConditions (a b : Permutant) : Bool :=
  a.definitive && b.definitive && a.grupo == b.grupo &&
    decide (a.escalao ≤ b.escalao + 2 ∧ b.escalao ≤ a.escalao + 2) &&
    !a.stabilityIncentives && !b.stabilityIncentives

/-- Source: DLR 23/2023/A [anexo] art. 91 n.º 1-3 (vigor 1900-01-01). Permuta admissible. -/
def permutaAdmissible (a b : Permutant) : Bool :=
  permutaConditions a b && !barred a && !barred b

theorem permuta_symm (a b : Permutant) : permutaAdmissible a b = permutaAdmissible b a := by
  apply Bool.eq_iff_iff.mpr
  simp only [permutaAdmissible, permutaConditions, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq]
  constructor <;>
  · rintro ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩
    exact ⟨⟨⟨⟨⟨⟨⟨h2, h1⟩, h3.symm⟩, ⟨h4.2, h4.1⟩⟩, h6⟩, h5⟩, h8⟩, h7⟩

/-- Source: DLR 23/2023/A [anexo] art. 92 n.º 1 (vigor 1900-01-01). A new permuta in school year `y` is allowed iff fewer than two before and each at least four school years earlier. -/
def permutaAllowed (previous : List Nat) (y : Nat) : Bool :=
  decide (previous.length < 2) && previous.all (fun p => decide (p + 4 ≤ y))

/-- Source: DLR 23/2023/A [anexo] art. 92 n.º 2 (vigor 1900-01-01). Minimum stay after a permuta (school years). -/
def minStayAfterPermuta : Nat := 4

/-- Source: DLR 23/2023/A [anexo] art. 92 n.º 2 (vigor 1900-01-01). May leave the post (other than by a permitted second permuta) only after four school years. -/
def mayLeaveAfterPermuta (permutaYear y : Nat) : Bool := decide (permutaYear + minStayAfterPermuta ≤ y)

theorem no_third_permuta (a b y : Nat) : permutaAllowed [a, b] y = false := by
  simp [permutaAllowed]

/-- The second permuta is allowed exactly when the minimum stay of the first has ended. -/
theorem gap_matches_stay (a y : Nat) : permutaAllowed [a] y = mayLeaveAfterPermuta a y := by
  simp [permutaAllowed, mayLeaveAfterPermuta, minStayAfterPermuta]

/-- Source: DLR 23/2023/A [anexo] art. 93 n.º 1 (vigor 1900-01-01). Request filed within 10 working days after the BEPA-Açores publication of the definitive placement lists. -/
def permutaRequestOnTime (C : Cal) (publication filed : Nat) : Bool :=
  decide (publication < filed ∧ filed ≤ addC C.biz publication 10)

/-- Source: DLR 23/2023/A [anexo] art. 93 n.º 2 (vigor 1900-01-01). Request signed by both and with both sworn declarations (requirements; no mobility for four school years). -/
def permutaRequestComplete (signedByBoth declRequirements declNoMobility : Bool) : Bool :=
  signedByBoth && declRequirements && declNoMobility

/-- Source: DLR 23/2023/A [anexo] art. 93 n.º 3 (vigor 1900-01-01). Decision due within 10 working days of receipt. -/
def permutaDecisionDue (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 10

/-- Source: DLR 23/2023/A [anexo] art. 94 n.º 1-2 (vigor 1900-01-01). Permuta annulled iff either permutant withdraws within 5 working days of the approval notice. -/
def permutaAnnulled (C : Cal) (approvalNotice : Nat) (withdrawalA withdrawalB : Option Nat) : Bool :=
  let ok : Option Nat → Bool := fun
    | some d => decide (d ≤ addC C.biz approvalNotice 5)
    | none => false
  ok withdrawalA || ok withdrawalB

/-! ## Art. 96 — deslocação -/

/-- Source: DLR 23/2023/A [anexo] art. 96 n.º 2 (vigor 1900-01-01). Both teachers professionally qualified for their group and placed with a full timetable for the whole year. -/
def deslocacaoConditions (qualA qualB fullA fullB : Bool) : Bool := qualA && qualB && fullA && fullB

/-- Source: DLR 23/2023/A [anexo] art. 96 n.º 3-4 (vigor 1900-01-01). Request on time: within 3 working days of the later acceptance, and by 1 October of the school year (or, for later simultaneous placements, by the end of the acceptance period). -/
def deslocacaoOnTime (C : Cal) (schoolYear : Nat) (lastAcceptance filed : Nat)
    (laterSimultaneous : Bool) (acceptanceEnd : Nat) : Bool :=
  decide (filed ≤ addC C.biz lastAcceptance 3) &&
    (decide (filed ≤ (Date.mk schoolYear 10 1).toDays) || (laterSimultaneous && decide (filed ≤ acceptanceEnd)))

/-- Source: DLR 23/2023/A [anexo] art. 96 n.º 6 (vigor 1900-01-01). Withdrawal valid if communicated within 24 hours of the approval notice. -/
def deslocacaoWithdrawalOnTime (hoursAfterApproval : Nat) : Bool := decide (hoursAfterApproval ≤ 24)

/-- Even within three working days, a request after 1 October is refused unless it concerns later
simultaneous placements. -/
theorem oct1_caps (C : Cal) (Y a f e : Nat) (h : (Date.mk Y 10 1).toDays < f) :
    deslocacaoOnTime C Y a f false e = false := by
  simp [deslocacaoOnTime]; intro _; omega

/-! ## Art. 99 — requisição and destacamento -/

/-- Source: DLR 23/2023/A [anexo] art. 99 n.º 1 (vigor 1900-01-01). Maximum length in school years of one requisição / destacamento (one year, extendable once by the same period). -/
def requisicaoMaxYears (extended : Bool) : Nat := if extended then 2 else 1

/-- Source: DLR 23/2023/A [anexo] art. 99 n.º 3-4 (vigor 1900-01-01). Vacancy opens when absence from the original post exceeds four years. -/
def opensVacancy (absenceYears : Nat) : Bool := decide (4 < absenceYears)

theorem requisicao_single_no_vacancy (e : Bool) : opensVacancy (requisicaoMaxYears e) = false := by
  cases e <;> decide

/-! ## Art. 101 and 120 n.º 3 — 31 May deadline -/

/-- Source: DLR 23/2023/A [anexo] art. 101 n.º 3 (vigor 1900-01-01). Destacamento, requisição and comissão de serviço must be requested by 31 May of the previous school year (school year starting in calendar year `Y`). -/
def requestDeadline (Y : Nat) : Date := ⟨Y, 5, 31⟩

/-- Source: DLR 23/2023/A [anexo] art. 101 n.º 3-5 (vigor 1900-01-01). Request on time (not applicable to nominations for dirigente posts, governed by general law). -/
def mobilityRequestOnTime (dirigente : Bool) (Y : Nat) (filed : Date) : Bool :=
  dirigente || decide (filed ≤ requestDeadline Y)

/-- Source: DLR 23/2023/A [anexo] art. 101 n.º 2 (vigor 1900-01-01). An authorization against the executive body's opinion must state reasons. -/
def authorizationValid (againstOpinion reasoned : Bool) : Bool := !againstOpinion || reasoned

/-- Source: DLR 23/2023/A [anexo] art. 120 n.º 3 (vigor 1900-01-01). Dispensa files reach the regional directorate by 31 May of the previous school year. -/
def dispensaFileDeadline (Y : Nat) : Date := ⟨Y, 5, 31⟩

theorem same_31may_deadline (Y : Nat) : dispensaFileDeadline Y = requestDeadline Y := rfl

/-! ## Art. 103 — class assignment barred for relatives -/

inductive Line | straight | collateral
  deriving DecidableEq

/-- A relationship of a pupil with the teacher (kinship or affinity), or living in common. -/
structure Relation where
  kin : Option (Line × Nat)   -- line and degree (consanguinity or affinity)
  economiaComum : Bool

/-- Source: DLR 23/2023/A [anexo] art. 103 n.º 2-3 (vigor 1900-01-01). Class may not be assigned when a pupil is a straight-line relative (any degree), a collateral up to the 3rd degree, or lives with the teacher, unless the single-establishment exception is authorized. -/
def classBarred (r : Relation) (singleEstablishment noOtherTeacher deliberation : Bool) : Bool :=
  let related := r.economiaComum ||
    match r.kin with
    | some (.straight, _) => true
    | some (.collateral, d) => decide (d ≤ 3)
    | none => false
  related && !(singleEstablishment && noOtherTeacher && deliberation)

theorem cousin_once_removed_ok : classBarred ⟨some (.collateral, 4), false⟩ false false false = false := by decide
theorem great_grandchild_barred : classBarred ⟨some (.straight, 3), false⟩ false false false = true := by decide

/-! ## Art. 104 — transition between establishments -/

/-- Source: DLR 23/2023/A [anexo] art. 104 n.º 3 (vigor 1900-01-01). Application period of at least five working days. -/
def applicationPeriodOk (C : Cal) (opening closing : Nat) : Bool :=
  decide (addC C.biz opening 5 ≤ closing)

structure Candidate where
  graduacao : Int
  totalService : Nat
  unitService : Nat
  age : Nat
  deriving DecidableEq

def Candidate.key (c : Candidate) : Int × Nat × Nat × Nat := (c.graduacao, c.totalService, c.unitService, c.age)

/-- Source: DLR 23/2023/A [anexo] art. 104 n.º 4 (vigor 1900-01-01). Volunteers: `a` ranks before `b` (higher graduation, then more total service, unit service, age). -/
def volunteerBefore (a b : Candidate) : Bool :=
  decide (a.graduacao > b.graduacao) ||
  (a.graduacao == b.graduacao && (decide (a.totalService > b.totalService) ||
  (a.totalService == b.totalService && (decide (a.unitService > b.unitService) ||
  (a.unitService == b.unitService && decide (a.age > b.age))))))

/-- Source: DLR 23/2023/A [anexo] art. 104 n.º 5 (vigor 1900-01-01). Compulsory transfer: `a` is chosen before `b` (lower graduation, then less total service, unit service, age). -/
def compulsoryBefore (a b : Candidate) : Bool :=
  decide (a.graduacao < b.graduacao) ||
  (a.graduacao == b.graduacao && (decide (a.totalService < b.totalService) ||
  (a.totalService == b.totalService && (decide (a.unitService < b.unitService) ||
  (a.unitService == b.unitService && decide (a.age < b.age))))))

/-- The compulsory order is exactly the reverse of the voluntary one. -/
theorem compulsory_is_reverse (a b : Candidate) : compulsoryBefore a b = volunteerBefore b a := by
  apply Bool.eq_iff_iff.mpr
  simp only [compulsoryBefore, volunteerBefore, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
    decide_eq_true_eq, gt_iff_lt]
  constructor <;> intro h <;> omega

/-- If all four criteria tie, neither order separates the candidates. -/
theorem selection_tie_unresolved (a b : Candidate)
    (h : a.graduacao = b.graduacao ∧ a.totalService = b.totalService ∧ a.unitService = b.unitService ∧ a.age = b.age) :
    volunteerBefore a b = false ∧ volunteerBefore b a = false := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp [volunteerBefore, h1, h2, h3, h4]

/-! ## Art. 105 — substitution -/

/-- Source: DLR 23/2023/A [anexo] art. 105 n.º 2 (vigor 1900-01-01). Support duties go first to teachers with an art. 119 dispensa. -/
def supportPriority (hasDispensa : Bool) : Nat := if hasDispensa then 0 else 1

/-- Source: DLR 23/2023/A [anexo] art. 105 n.º 5 (vigor 1900-01-01). The substitute may take the class to the end of the year when the substitution exceeds 30 days (consecutive or not) and the executive body so decides. -/
def substituteTakesClass (substitutionDays : Nat) (executiveDecides : Bool) : Bool :=
  decide (30 < substitutionDays) && executiveDecides

/-! ## Arts. 110–111 — working time (minutes) -/

/-- Source: DLR 23/2023/A [anexo] art. 110 n.º 1 (vigor 1900-01-01). Weekly service: 35 hours (minutes). -/
def weeklyServiceMin : Nat := 35 * 60

/-- Source: DLR 23/2023/A [anexo] art. 110 n.º 2 (vigor 1900-01-01). At most five working days at the establishment. -/
def maxDaysAtEstablishment : Nat := 5

/-- Source: DLR 23/2023/A [anexo] art. 110 n.º 3 (vigor 1900-01-01). Individual work (not registered): 11 hours (minutes). -/
def individualWorkMin : Nat := 11 * 60

/-- Source: DLR 23/2023/A [anexo] art. 111 n.º 2 (vigor 1900-01-01). Lesson component: 22 weekly hours, counted in tempos of 45 minutes. -/
def lessonUnits : Nat := 22

/-- Source: DLR 23/2023/A [anexo] art. 111 n.º 2 (vigor 1900-01-01). Length of a tempo in minutes. -/
def tempoMin : Nat := 45

/-- Source: DLR 23/2023/A [anexo] art. 110 n.º 4 (vigor 1900-01-01). Time registered at the establishment = lesson component at career start + four segments of 45 minutes (two with pupils), given the minutes per lesson unit. -/
def establishmentMin (minPerUnit : Nat) : Nat := lessonUnits * minPerUnit + 4 * 45

/-- Source: DLR 23/2023/A [anexo] art. 110 n.º 4 (vigor 1900-01-01). Of the four segments, two (90 minutes) are with pupils. -/
def pupilSegmentsMin : Nat := 2 * 45

/-- Registered time cannot exceed 35 h − 11 h = 24 h. -/
def registrableMin : Nat := weeklyServiceMin - individualWorkMin

theorem clock_reading_overflows : establishmentMin 60 = 1500 ∧ registrableMin = 1440 ∧
    registrableMin < establishmentMin 60 := by decide

theorem tempo_reading_fits : establishmentMin tempoMin = 1170 ∧ establishmentMin tempoMin ≤ registrableMin := by
  decide

/-! ## Art. 112 — organisation of the lesson component -/

/-- Source: DLR 23/2023/A [anexo] art. 112 n.º 2-3 (vigor 1900-01-01). Timetable admissible: classes ≤ lesson component and ≤ 3 levels (unless staff shortage or overtime); per day ≤ 5 consecutive and ≤ 7 interpolated lesson hours (unless the teacher agrees). -/
def timetableOk (weeklyClasses lessonComponent levels : Nat) (staffShortage overtime : Bool)
    (maxConsecutive dailyTotal : Nat) (teacherAgrees : Bool) : Bool :=
  (staffShortage || overtime || decide (weeklyClasses ≤ lessonComponent ∧ levels ≤ 3)) &&
    (teacherAgrees || decide (maxConsecutive ≤ 5 ∧ dailyTotal ≤ 7))

/-! ## Arts. 115–117 — reductions and overtime -/

/-- Source: DLR 23/2023/A [anexo] art. 117 n.º 1 (vigor 1900-01-01). Lesson-component reduction (hours): 2 at 50 y / 15 y service, +2 at 55 / 20, +4 at 60 / 25; `age`, `service` as at the end of the previous school year (n.º 3). -/
def lessonReduction (age service : Nat) : Nat :=
  (if 50 ≤ age ∧ 15 ≤ service then 2 else 0) +
  (if 55 ≤ age ∧ 20 ≤ service then 2 else 0) +
  (if 60 ≤ age ∧ 25 ≤ service then 4 else 0)

/-- Source: DLR 23/2023/A [anexo] art. 117 n.º 2 (vigor 1900-01-01). Reduction (hours) of the establishment component with pupils: 1 at 55 / 20, +1 at 60 / 25. -/
def pupilReduction (age service : Nat) : Nat :=
  (if 55 ≤ age ∧ 20 ≤ service then 1 else 0) + (if 60 ≤ age ∧ 25 ≤ service then 1 else 0)

/-- Source: DLR 23/2023/A [anexo] art. 117 n.º 4 (vigor 1900-01-01). Of the time freed by the lesson reduction (minutes), at most 50 % and at most two tempos may go to activities with pupils. -/
def pupilTimeFromReduction117 (reductionMin : Nat) : Nat := min (reductionMin / 2) (2 * tempoMin)

/-- Source: DLR 23/2023/A [anexo] art. 115 n.º 3 (vigor 1900-01-01). Of the reduction, at most 50 % and two tempos a week may be used to supervise pupils when a teacher is absent. -/
def pupilTimeFromReduction115 (reductionMin : Nat) : Nat := min (reductionMin * 50000 / 100000) (2 * tempoMin)

theorem pupil_limits_agree (r : Nat) : pupilTimeFromReduction115 r = pupilTimeFromReduction117 r := by
  unfold pupilTimeFromReduction115 pupilTimeFromReduction117
  congr 1; omega

theorem lessonReduction_le (a s : Nat) : lessonReduction a s ≤ 8 := by
  unfold lessonReduction; split <;> split <;> split <;> omega

theorem lessonReduction_mono (a a' s s' : Nat) (ha : a ≤ a') (hs : s ≤ s') :
    lessonReduction a s ≤ lessonReduction a' s' := by
  unfold lessonReduction; split <;> split <;> split <;> split <;> split <;> split <;> omega

/-- Age alone never reduces: 65-year-olds with 14 years of service keep the full component. -/
theorem service_needed : lessonReduction 65 14 = 0 := by decide

theorem clock_reduction_exceeds_pupil_time : pupilReduction 60 25 * 60 = 120 ∧ pupilSegmentsMin < 120 := by
  decide

theorem tempo_reduction_fits : pupilReduction 60 25 * tempoMin = pupilSegmentsMin := by decide

/-- Source: DLR 23/2023/A [anexo] art. 116 n.º 3 (vigor 1900-01-01). Weekly overtime cap (hours). -/
def overtimeCap : Nat := 5

/-- Source: DLR 23/2023/A [anexo] art. 116 n.º 3-4 (vigor 1900-01-01). Weekly overtime admissible: overtime other than the compulsory n.º 2 kind ≤ 5 h, unless an exceptional case authorized on the executive's reasoned request with the teacher's agreement. -/
def overtimeWithinCap (otherOvertime _compulsoryOvertime : Nat)
    (exceptional authorized teacherAgrees : Bool) : Bool :=
  decide (otherOvertime ≤ overtimeCap) || (exceptional && authorized && teacherAgrees)

/-- Source: DLR 23/2023/A [anexo] art. 116 n.º 2 (vigor 1900-01-01). The teacher may refuse in-year overtime only if benefiting from an art. 117 reduction (dispensa for good reason can be requested). -/
def mayRefuseOvertime (hasReduction117 : Bool) : Bool := hasReduction117

/-- Source: DLR 23/2023/A [anexo] art. 116 n.º 6 (vigor 1900-01-01). Overtime may not be given to student-workers, parents under the disabled-child regime or teachers with a lesson dispensa, except to complete the weekly timetable or in the art. 113 n.º 5 d) case. -/
def overtimeAllowed (studentWorker disabledChild dispensa completesTimetable art113_5d : Bool) : Bool :=
  !(studentWorker || disabledChild || dispensa) || completesTimetable || art113_5d

/-- Source: DLR 23/2023/A [anexo] art. 116 n.º 5 (vigor 1900-01-01). Hourly value of an overtime lesson hour = weekly lesson pay / the teacher's weekly lesson component (art. 111); rounding is not stated (floor here). -/
def lessonHourValue (weeklyLessonPay : Cents) (lessonComponent : Nat) : Cents :=
  weeklyLessonPay / (lessonComponent : Int)

/-- The compulsory in-year overtime (n.º 2) never breaks the weekly cap, however large. -/
theorem compulsory_overtime_uncapped (c : Nat) : overtimeWithinCap 0 c false false false = true := by
  simp [overtimeWithinCap, overtimeCap]

/-! ## Arts. 119–120 — dispensa of the lesson component -/

structure DispensaCase where
  definitive : Bool
  illnessAffectsTeaching : Bool
  causedOrAggravatedByTeaching : Bool
  fitForCompatibleTasks : Bool
  recoveryMonths : Nat        -- foreseeable recovery period per the junta médica

/-- Source: DLR 23/2023/A [anexo] art. 119 n.º 1 d)-e) (vigor 1900-01-01). Maximum recovery horizon / total length of dispensa in months: 24 total, 48 partial. -/
def maxDispensaMonths (total : Bool) : Nat := if total then 24 else 48

/-- Source: DLR 23/2023/A [anexo] art. 119 n.º 1 (vigor 1900-01-01). Cumulative conditions for a total or partial dispensa. -/
def dispensaEligible (c : DispensaCase) (total : Bool) : Bool :=
  c.definitive && c.illnessAffectsTeaching && c.causedOrAggravatedByTeaching && c.fitForCompatibleTasks &&
    decide (c.recoveryMonths ≤ maxDispensaMonths total)

/-- Source: DLR 23/2023/A [anexo] art. 119 n.º 6-7 (vigor 1900-01-01). Board due: every six months from the last one, and once the 24 / 48 months (consecutive or not) are reached. -/
def boardDue (total : Bool) (monthsSinceLastBoard monthsInDispensa : Nat) : Bool :=
  decide (6 ≤ monthsSinceLastBoard) || decide (maxDispensaMonths total ≤ monthsInDispensa)

/-- Source: DLR 23/2023/A [anexo] art. 120 n.º 7 (vigor 1900-01-01). A grant is for 6 months or one school year (12 months), without exceeding the art. 119 maximum. -/
def grantAllowed (total : Bool) (alreadyMonths period : Nat) : Bool :=
  decide (period = 6 ∨ period = 12) && decide (alreadyMonths + period ≤ maxDispensaMonths total)

/-- Source: DLR 23/2023/A [anexo] art. 120 n.º 8 (vigor 1900-01-01). Partial dispensa: weekly hours in the new functions = ⌊35 × dispensed lesson hours / reduced lesson component⌋. -/
def newFunctionHours (dispensed reducedComponent : Nat) : Nat :=
  if reducedComponent = 0 then 0 else 35 * min dispensed reducedComponent / reducedComponent

theorem newFunctionHours_le (d L : Nat) : newFunctionHours d L ≤ 35 := by
  unfold newFunctionHours
  split
  · omega
  · have : 35 * min d L ≤ 35 * L := Nat.mul_le_mul_left _ (Nat.min_le_right _ _)
    exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm L]; exact this)

/-- A sequence of grants accepted one by one never exceeds the art. 119 maximum. -/
def applyGrants (total : Bool) : List Nat → Nat → Nat
  | [], m => m
  | p :: ps, m => applyGrants total ps (if grantAllowed total m p then m + p else m)

theorem applyGrants_le (total : Bool) (ps : List Nat) (m : Nat) (hm : m ≤ maxDispensaMonths total) :
    applyGrants total ps m ≤ maxDispensaMonths total := by
  induction ps generalizing m with
  | nil => simpa [applyGrants]
  | cons p ps ih =>
    simp only [applyGrants]
    apply ih
    split
    · simp_all [grantAllowed]
    · exact hm

/-- Example: 15 dispensed of a component reduced to 18 h (teacher of 55 / 20) gives 29 h. -/
example : newFunctionHours 15 (22 - lessonReduction 55 20) = 29 := by decide

end Law.Acts.DLR_23_2023_A.P026
