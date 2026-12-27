import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 19/2013/A (FUNDOPESCA, Azores fishers' wage-compensation fund), batch 007

## Articles formalized
Arts. 5 (grounds: immobilisation of the vessel), 6 (daily amount, 60-day cap, payment only after the periods),
7 (subsidiarity and cumulation ceiling 1,55 × RMMG), 7-A (applications: window, late starters, documents,
deadlines), 8 (council: convening at one third, majority with casting vote), 9 (three-year mandate,
dismissal, travel expenses), 11 (homologation within three days), 13 (revenues), 14 (sanctions: loss of the
compensation, 12-month bar, repayment with interest).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Law.Common`). The RMMG in force in the Azores, the daily fish-sale values, the ajudas de custo
  of the top pay tier and the default-interest rate are parameters. Judgment calls ("imposição sanitária,
  catástrofe natural e imprevisível", "razões excecionais", the conditions of community regulation in art. 5
  n.º 1 c), the existence of another support regime under art. 7 n.º 1) are named `Bool` inputs.
* Art. 5 n.º 1 a): a "low-sale day" is one whose sale value is strictly below 35 % of the daily arithmetic mean of
  the last three calendar years (closed days excluded), per island and fleet segment. The mean is kept exact:
  `value · 100 · openDays < 35 · totalSales`. The run lengths (longest consecutive run of low days, low days within
  the 30-day window) are inputs. Lengths in centimetres; the four segments partition all lengths.
* Art. 6 n.º 1: daily amount `1/30 · 1,05 · RMMG`, kept exact in units of 1/3000 cent (`RMMG · 105`); the statute
  does not say how to round. N.º 2: at most 60 paid days per year in each island, and within the fund's budget
  (an input amount). N.º 3: payment is due only once the period of art. 5 n.º 1 a) or b) is complete; ground c)
  has no period, so nothing delays it.
* Art. 7 n.º 3: the compensation is reduced so that compensation + other household supports ≤ 1,55 × RMMG
  "transposto para o período", read as pro rata `d/30` for a `d`-day period; never below zero. Same 1/3000-cent
  units. N.º 1 (subsidiarity) is read as: if another support regime covers the immobilisation, no compensation.
* Art. 7-A n.º 3 refers to "o prazo de candidatura referido no número anterior", but the window is in n.º 1
  (n.º 2 sets no period): a cross-reference slip that changes nothing (note). "Até ao dia 30 de junho desse ano
  civil": if "desse ano civil" were the year of the September window, the late-start interval (after 30 September,
  up to 30 June of the same year) would be empty (`art7A_late_window_empty_if_same_year`); it is read as the
  activation year (the September window is in the year before it).
* The days of art. 7-A n.os 3, 5 and 6 and of art. 11 n.º 2 are days of an administrative procedure
  with no rule of its own: CPA art. 87, working days of the national calendar (`fimDiasUteis`). Art.
  7-A n.º 6 writes "dias úteis"; for n.os 3 and 5 and art. 11, which write only "dias", the other
  reading counts calendar days. Azores regional and municipal holidays are not in the calendar.
* Art. 7-A n.º 1: the last day of the window, 30 September, passes from a Sunday or holiday (Código
  Civil art. 279 e)); in 2018 it was a Sunday. A late starter still has to start after 30 September.
* Art. 8 n.º 3: four members (d) to g)) but only two nominating bodies "respetivamente" (unions, Federação das
  Pescas): the pairing for e) and f) is unclear. Note only; designation is not modelled.
* Art. 8 n.º 6: "maioria dos membros presentes" read literally (votes in favour > half of those present, so
  abstentions weigh against); the casting vote decides an equal split of votes for and against. The relative-
  majority reading differs only when someone abstains (`art8_majority_readings_differ`).
* Art. 9 n.º 1: three years from appointment (29 February clamps to 28 February). N.º 2: the allowance equals the
  ajudas de custo of public workers above pay level 18 (a parameter), only for members d) to g), meetings only.
* Art. 14 n.º 2: the 12 months run from the activation date (end-of-month clamp); n.º 3: simple interest at an
  annual rate parameter (milli-percent) from the date the support was made available.
* Art. 13: only the revenues with a computable share (a), b), c), d), g)) enter the formula; the others are a
  single input sum.

## Findings
* Art. 7-A n.º 3 (depends on the reading) opens a route for professionals who start after the
  September window (until 30 June of the activation year), but n.º 2 f) and g) ask every candidacy
  for proof of insurance valid «por um período de, pelo menos, 180 dias no ano anterior ao ano de
  ativação». Anyone who starts after 30 September of the year before activation has at most 92 days
  of activity in that year (`art7A_late_starter_cannot_have_180_days`). If the 180 days are cover of
  the worker's own activity, no late starter can prove them. In favour of this reading, art. 14 n.º
  1 b) makes a divergence between the insured period and the declared remuneration period a ground
  for losing the compensation. If the policy may be valid before the activity starts, or if n.º 3 is
  a special rule that exempts late starters from the 180 days, the defect disappears. No definition
  encodes this second reading.

## Left out
Art. 7-A n.º 2 a)–e), h) as a document list (only presence is a `Bool`); art. 8 n.os 1–4 (composition,
designation, geographic representativeness "sempre que possível"); art. 9 n.º 2 payer; art. 13 e), f), h), i), j)
amounts; art. 14 n.º 3 criminal liability (penal law).
-/

namespace Law.Acts.DLR_19_2013_A.P007

open Law
open Law.Prazos (passaFim fimDiasUteis)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 5 — grounds -/

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 a) (vigor 2024-01-01). Fleet segments by length overall (cm). -/
inductive Segment | under9 | from9to12 | from12to14 | from14
  deriving DecidableEq, Repr

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 a) i)-iv) (vigor 2024-01-01). Segment of a vessel of length `cm`. -/
def segment (cm : Nat) : Segment :=
  if cm < 900 then .under9 else if cm < 1200 then .from9to12 else if cm < 1400 then .from12to14 else .from14

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 a) (vigor 2024-01-01). A day's sales at the auction are below 35 %
of the daily mean of the last three calendar years (`totalSales` over `openDays`, closed days excluded), exact. -/
def lowSaleDay (dayValue totalSales : Cents) (openDays : Nat) : Prop :=
  dayValue * 100 * (openDays : Int) < 35 * totalSales

instance (v t : Cents) (n : Nat) : Decidable (lowSaleDay v t n) := by unfold lowSaleDay; infer_instance

/-- Facts about one immobilisation. -/
structure Immobilisation where
  incomeReduced : Bool
  /-- a): sanitary imposition, natural unforeseeable catastrophe or sea conditions. -/
  causeA : Bool
  /-- a): longest run of consecutive low-sale days caused by it. -/
  consecutiveLowDays : Nat
  /-- a): low-sale days within a 30-day period. -/
  lowDaysIn30 : Nat
  /-- b): fishing ban for exceptional conservation, public-health or environmental reasons. -/
  causeB : Bool
  /-- b): consecutive days of the ban. -/
  banDays : Nat
  /-- c): migratory species / specialised fleet, within community regulation. -/
  groundC : Bool

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 a) (vigor 2024-01-01). Ground a): at least 7 consecutive or 13
interpolated low-sale days within 30 days. -/
def groundA (i : Immobilisation) : Bool :=
  i.causeA && (decide (7 ≤ i.consecutiveLowDays) || decide (13 ≤ i.lowDaysIn30))

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 b) (vigor 2024-01-01). Ground b): a ban of at least 8
consecutive days. -/
def groundB (i : Immobilisation) : Bool := i.causeB && decide (8 ≤ i.banDays)

/-- Source: DLR 19/2013/A [corpo] art. 5 n.º 1 (vigor 2024-01-01). The immobilisation founds a wage compensation:
income reduced and one of grounds a), b), c). -/
def founded (i : Immobilisation) : Bool :=
  i.incomeReduced && (groundA i || groundB i || i.groundC)

/-- Twelve scattered low days in a 30-day window do not qualify, seven consecutive ones do. -/
theorem art5a_consecutive_route_easier :
    ∃ i j : Immobilisation, groundA i = true ∧ groundA j = false ∧
      i.lowDaysIn30 = 7 ∧ j.lowDaysIn30 = 12 :=
  ⟨⟨true, true, 7, 7, false, 0, false⟩, ⟨true, true, 6, 12, false, 0, false⟩, by decide, by decide, rfl, rfl⟩

/-! ## Art. 6 — amount, cap, timing -/

/-- Source: DLR 19/2013/A [corpo] art. 6 n.º 1 (vigor 2024-01-01). Daily compensation `1/30 · 1,05 · RMMG`,
exact, in units of 1/3000 cent. -/
def dailyCompScaled (rmmg : Cents) : Int := rmmg * 105

/-- Source: DLR 19/2013/A [corpo] art. 6 n.º 3 (vigor 2024-01-01). Payment is due only once the period of
art. 5 n.º 1 a) or b) has elapsed; ground c) carries no period. -/
def paymentDue (i : Immobilisation) : Bool := groundA i || groundB i || i.groundC

/-- Source: DLR 19/2013/A [corpo] art. 6 n.º 2 (vigor 2024-01-01). Days paid: at most 60 per year in each island
(`alreadyPaid` days this year in that island). -/
def paidDays (requested alreadyPaid : Nat) : Nat := min requested (60 - alreadyPaid)

/-- Source: DLR 19/2013/A [corpo] art. 6 n.os 1-3 (vigor 2024-01-01). Amount paid (1/3000 cent), capped by the
60 days and by the fund's available budget (`budget`, cents). -/
def compensationScaled (i : Immobilisation) (rmmg : Cents) (requested alreadyPaid : Nat) (budget : Cents) : Int :=
  if founded i && paymentDue i then
    min (dailyCompScaled rmmg * (paidDays requested alreadyPaid : Int)) (budget * 3000)
  else 0

theorem art6_island_year_cap (r a : Nat) : a + paidDays r a ≤ max a 60 := by
  unfold paidDays; omega

/-! ## Art. 7 — subsidiarity and cumulation -/

/-- Source: DLR 19/2013/A [corpo] art. 7 n.º 3 (vigor 2024-01-01). Ceiling `1,55 · RMMG` transposed pro rata to a
`d`-day period, in units of 1/3000 cent. -/
def cumulationCapScaled (rmmg : Cents) (d : Nat) : Int := rmmg * 155 * d

/-- Source: DLR 19/2013/A [corpo] art. 7 n.os 1-3 (vigor 2024-01-01). Compensation after subsidiarity (none if
another regime covers the case) and the reduction so that it plus the other household supports `others`
(cents) does not exceed the ceiling; never negative. -/
def adjustedScaled (otherRegimeCovers : Bool) (comp : Int) (others rmmg : Cents) (d : Nat) : Int :=
  if otherRegimeCovers then 0
  else max 0 (min comp (cumulationCapScaled rmmg d - others * 3000))

/-- With no other support, the 1,55 ceiling never bites on a full `d`-day compensation at 1,05. -/
theorem art7_no_reduction_below_half_rmmg (rmmg : Cents) (d : Nat) (others : Cents)
    (hr : 0 ≤ rmmg) (h : others * 3000 ≤ rmmg * 50 * d) :
    adjustedScaled false (dailyCompScaled rmmg * d) others rmmg d = dailyCompScaled rmmg * d := by
  unfold adjustedScaled cumulationCapScaled dailyCompScaled
  simp only [Bool.false_eq_true, if_false]
  have h1 : rmmg * 105 * (d : Int) + rmmg * 50 * d = rmmg * 155 * d := by
    rw [Int.mul_assoc, Int.mul_assoc, Int.mul_assoc, ← Int.mul_add]; congr 1; omega
  have h2 : 0 ≤ rmmg * 105 * (d : Int) := Int.mul_nonneg (Int.mul_nonneg hr (by decide)) (Int.natCast_nonneg d)
  unfold Cents at *
  omega

/-- Once the other supports reach the ceiling, nothing is paid. -/
theorem art7_zero_when_others_reach_cap (c others rmmg : Cents) (d : Nat)
    (h : cumulationCapScaled rmmg d ≤ others * 3000) : adjustedScaled false c others rmmg d = 0 := by
  unfold adjustedScaled; simp only [Bool.false_eq_true, if_false]; omega

/-- Either the sum stays within the ceiling or the compensation is zero. -/
theorem art7_sum_within_cap (c others rmmg : Cents) (d : Nat) :
    adjustedScaled false c others rmmg d + others * 3000 ≤ cumulationCapScaled rmmg d ∨
      adjustedScaled false c others rmmg d = 0 := by
  unfold adjustedScaled; simp only [Bool.false_eq_true, if_false]; omega

/-! ## Art. 7-A — applications -/

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.º 1 (vigor 2024-01-01). Applications from 1 to 30 September of the
year before the activation year, the last day passed from a Sunday or holiday. -/
def inWindow (activationYear : Nat) (t : Date) : Bool :=
  decide (⟨activationYear - 1, 9, 1⟩ ≤ t) && decide (t ≤ passaFim ⟨activationYear - 1, 9, 30⟩)

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.º 3 (vigor 2024-01-01). A professional who started after the window
and by 30 June of the activation year may apply within 30 working days of the start date. -/
def lateStarterMayApply (activationYear : Nat) (start t : Date) : Bool :=
  decide ((⟨activationYear - 1, 9, 30⟩ : Date) < start) && decide (start ≤ (⟨activationYear, 6, 30⟩ : Date)) &&
    decide (start ≤ t) && decide (t ≤ fimDiasUteis start 30)

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.os 1, 3 (vigor 2024-01-01). The application is in time. -/
def applicationInTime (activationYear : Nat) (start t : Date) : Bool :=
  inWindow activationYear t || lateStarterMayApply activationYear start t

/-- Under the reading "30 June of the year of the September window", no start date fits. -/
theorem art7A_late_window_empty_if_same_year (y : Nat) (s : Date) :
    ¬ ((⟨y, 9, 30⟩ : Date) < s ∧ s ≤ (⟨y, 6, 30⟩ : Date)) := by
  intro ⟨h1, h2⟩
  have k1 : (⟨y, 9, 30⟩ : Date).key < s.key := h1
  have k2 : s.key ≤ (⟨y, 6, 30⟩ : Date).key := h2
  simp only [Date.key] at k1 k2; omega

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.º 2 f), g) (vigor 2024-01-01). The insurance proofs require at least
180 days of cover in the year before the activation year. -/
def insuranceCoverOk (coveredDaysPrevYear : Nat) : Bool := decide (180 ≤ coveredDaysPrevYear)

/-- Days of activity in year `y` for someone who started on `s` (inclusive of `s`; zero if he started later). -/
def activityDaysInYear (y : Nat) (s : Date) : Nat :=
  if s.y = y then Date.toDays ⟨y, 12, 31⟩ + 1 - Date.toDays s
  else if s.y < y then 366 else 0

/-- Finding (depends on the reading): a late starter under art. 7-A n.º 3 (start after 30 September
of the year before activation) has at most 92 days of activity in that year. If n.º 2 f), g) require
180 days of insured activity, no late starter can have them. If the policy may be valid before the
activity starts, or n.º 3 is a special rule, there is no such defect. -/
theorem art7A_late_starter_cannot_have_180_days (y : Nat) (s : Date) (hv : s.valid = true)
    (h : (⟨y, 9, 30⟩ : Date) < s) : activityDaysInYear y s ≤ 92 ∧ insuranceCoverOk (activityDaysInYear y s) = false := by
  have hle : activityDaysInYear y s ≤ 92 := by
    have h : (⟨y, 9, 30⟩ : Date).key < s.key := h
    simp only [Date.key] at h
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
    obtain ⟨⟨⟨_, hm⟩, _⟩, hd⟩ := hv
    have hd31 : s.d ≤ 31 := by
      have : Date.daysInMonth s.y s.m ≤ 31 := by
        unfold Date.daysInMonth; split <;> (try split) <;> omega
      omega
    unfold activityDaysInYear
    by_cases hy : s.y = y
    · subst hy
      have h9 : s.m = 9 → s.d ≤ 30 := by
        intro e; rw [e] at hd; simpa [Date.daysInMonth] using hd
      have hm10 : 10 ≤ s.m := by omega
      simp only [if_true, Date.toDays]
      have : ¬ s.m ≤ 2 := by omega
      simp only [this, if_false, show ¬ (12 ≤ 2) from by decide]
      have hm' : s.m = 10 ∨ s.m = 11 ∨ s.m = 12 := by omega
      rcases hm' with hm' | hm' | hm' <;> rw [hm'] <;> omega
    · have : ¬ s.y < y := by omega
      simp only [hy, this, if_false]; omega
  exact ⟨hle, by unfold insuranceCoverOk; simp only [decide_eq_false_iff_not]; omega⟩

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.os 4, 5 (vigor 2024-01-01). Documents a)-e), h) come with the
application; f), g) within five working days of the activation date. -/
def insuranceDocsDeadline (activation : Date) : Date := fimDiasUteis activation 5

/-- Source: DLR 19/2013/A [corpo] art. 7-A n.º 6 (vigor 2024-01-01). The council decides within 15 business days
of the last of: instruction complete, f)/g) delivered, impediments validated. -/
def decisionDeadline (instructed docsFG validated : Date) : Date :=
  let start := if instructed.key ≥ docsFG.key then instructed else docsFG
  let start := if start.key ≥ validated.key then start else validated
  fimDiasUteis start 15

/-! ## Art. 8 — council -/

/-- Source: DLR 19/2013/A [corpo] art. 8 n.º 5 (vigor 2024-01-01). The council meets when convened by its
president, on his own initiative or at the request of one third of the members. -/
def mustConvene (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Source: DLR 19/2013/A [corpo] art. 8 n.º 6 (vigor 2024-01-01). Majority of the members present; on an equal
split of votes for and against, the president's casting vote. -/
def passes (inFavour against present : Nat) (presidentInFavour : Bool) : Bool :=
  decide (present < 2 * inFavour) || (decide (inFavour = against) && presidentInFavour)

/-- Relative-majority alternative (more for than against). -/
def passesRelative (inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  decide (against < inFavour) || (decide (inFavour = against) && presidentInFavour)

/-- 3 for, 2 against, 2 abstaining (7 present): passes by relative majority, fails on the literal reading. -/
theorem art8_majority_readings_differ :
    passes 3 2 7 false = false ∧ passesRelative 3 2 false = true := by decide

/-! ## Art. 9 — mandate and expenses -/

/-- Source: DLR 19/2013/A [corpo] art. 9 n.º 1 (vigor 2024-01-01). The mandate runs three years from
appointment (renewable). -/
def mandateEnd (appointed : Date) : Date := addMonths appointed 36

/-- Council members (art. 8 n.º 2 a)-h)). -/
inductive Member | president | socialSecurity | employment | unions | fishersAssoc | shipownersAssoc
  | federation | lotacor
  deriving DecidableEq, Repr

/-- Source: DLR 19/2013/A [corpo] art. 9 n.º 1 (vigor 2024-01-01). Any member may be dismissed at any time,
except the regional director who presides ex officio. -/
def dismissible (m : Member) : Bool := m != .president

/-- Source: DLR 19/2013/A [corpo] art. 9 n.º 2 (vigor 2024-01-01). Travel allowance per meeting day for members
d)-g): the ajudas de custo of workers above pay level 18 (`topTierAllowance`, a parameter). -/
def travelAllowance (m : Member) (councilMeeting : Bool) (topTierAllowance : Cents) : Option Cents :=
  if councilMeeting && (m == .unions || m == .fishersAssoc || m == .shipownersAssoc || m == .federation) then
    some topTierAllowance
  else none

/-! ## Art. 11 — homologation -/

/-- Source: DLR 19/2013/A [corpo] art. 11 n.os 1, 2 (vigor 2024-01-01). Deliberations on compensations must be
homologated by the regional minister within three working days of the deliberation. -/
def homologationDeadline (deliberation : Date) : Date := fimDiasUteis deliberation 3

/-- 30 September 2018 was a Sunday, so the window for 2019 closed on 1 October; a decision period
that starts on 10 April 2025 skips Easter, 25 April and 1 May and ends on 6 May. -/
example : inWindow 2019 ⟨2018, 10, 1⟩ = true ∧ inWindow 2019 ⟨2018, 10, 2⟩ = false ∧
    decisionDeadline ⟨2025, 4, 10⟩ ⟨2025, 4, 10⟩ ⟨2025, 4, 10⟩ = ⟨2025, 5, 6⟩ := by
  decide +kernel

/-! ## Art. 13 — revenues -/

/-- Source: DLR 19/2013/A [corpo] art. 13 (vigor 1900-01-01). FUNDOPESCA revenue, in units of 10⁻⁵ cent: 60 % of
fisheries coimas, all coimas under this decree, all annual fishing licence fees, 50 % of recreational licence
fees, 0,5 % of each vessel's auction sales, plus other revenues (e)-j)) as a lump sum. -/
def revenueScaled (fisheriesCoimas decreeCoimas licenceFees recreationalFees : Cents)
    (vesselSales : List Cents) (otherRevenue : Cents) : Int :=
  scaled fisheriesCoimas 60000 + scaled decreeCoimas 100000 + scaled licenceFees 100000 +
    scaled recreationalFees 50000 + (vesselSales.map (fun v => scaled v 500)).foldl (· + ·) 0 +
    scaled otherRevenue 100000

/-! ## Art. 14 — sanctions -/

/-- Source: DLR 19/2013/A [corpo] art. 14 n.º 1 a), b) (vigor 2024-01-01). The shipowner cannot benefit if the
f)/g) proofs were not delivered within five days of activation, or if their period diverges from the
remuneration declarations of b). -/
def barredFromCompensation (activation : Date) (docsFGDelivered : Option Date) (periodsDiverge : Bool) : Bool :=
  match docsFGDelivered with
  | none => true
  | some t => decide ((insuranceDocsDeadline activation) < t) || periodsDiverge

/-- Source: DLR 19/2013/A [corpo] art. 14 n.º 2 (vigor 2024-01-01). In those cases the shipowner may not apply
for regional financial supports for 12 months from the activation date. -/
def barredFromRegionalSupport (activation : Date) (docsFGDelivered : Option Date) (periodsDiverge : Bool)
    (t : Date) : Bool :=
  barredFromCompensation activation docsFGDelivered periodsDiverge &&
    decide (activation ≤ t) && decide (t < addMonths activation 12)

/-- Source: DLR 19/2013/A [corpo] art. 14 n.º 3 (vigor 2024-01-01). Repayment of an undue amount plus default
interest (annual rate in milli-percent) from the date the support was made available, in units of
1/(365·100000) cent. -/
def repaymentScaled (amount : Cents) (annualRate : Rate) (disbursed repaid : Date) : Int :=
  amount * 365 * 100000 + amount * annualRate * ((Date.toDays repaid - Date.toDays disbursed : Nat) : Int)

theorem art14_late_docs_bar (a t : Date) (h : insuranceDocsDeadline a < t) (d : Bool) :
    barredFromCompensation a (some t) d = true := by
  simp [barredFromCompensation, h]

end Law.Acts.DLR_19_2013_A.P007
