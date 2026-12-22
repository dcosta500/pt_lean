import Law.Common

/-!
# Varios batch 2068: Diretiva 5/2025 (ERSE, technical-restriction resolution), Lei 5/1973 (education system
# bases), Lei 12/1992 and Lei 11/1992 (labour legislative authorizations), Lei 16/1997 (REFER tax authorization),
# Lei 64/2008 (autonomous IRC tax on oil companies), Lei 52/2012 Base XXXIV, Lei 20/2013 art. 4

## Articles formalized
* Diretiva 5/2025 art. 3 (n.os 4-8: trimming of declared power to the feasible power, GGS filler pairs, shortfall
  notification; n.º 9: 85 % / 115 % / 100 % of the daily marginal price; n.os 10 and 13: start-up cost).
* Diretiva 5/2025 art. 4 (n.º 1: valuation at the daily average price without an offer; n.º 5: time updates and the
  8-hour cap; n.os 7-8: the four-hour lead-time split; n.os 11 and 13: valuation at the first offer's variable term;
  n.os 15-16: fixed + variable cost and the waiver of the second fixed term).
* Lei 5/1973 Bases VI (compulsory, 8 years), VII (4 years; first-enrolment age, no early admission), VIII (4 years),
  IX (4 = 2 + 2 years), XI (higher-education access routes), XVI (3-year bacharelato; doctorate), XXII (Escolas
  Normais Superiores: 3 years, access routes).
* Lei 12/1992 art. 2 (domestic-service framework: 90-day trial, age 16, fixed term ≤ 1 year with two renewals and
  15-day conversion, Christmas subsidy 50 %/100 %, 44 h, 8 h night rest, 22 days, 10-day abandonment, 6-month
  impossibility, compensation 1 month per 3 years up to 5, notice 2 weeks per year or fraction up to 6) and art. 3.
* Lei 11/1992 art. 2 c), i), j) (12-month minimum binding of the transferee; 2-month window before compulsory
  arbitration; who may trigger it) and art. 3.
* Lei 16/1997 arts. 1 and 3.
* Lei 64/2008 art. 4 (FIFO / weighted-average cost; 25 % autonomous tax on the positive margin difference; not
  deductible; 2008 onward) and art. 5 (effects from 2008-01-01; EBF art. 46 transitional scope).
* Lei 52/2012 Base XXXIV (120-day regulation deadline; integration; 120-day adaptation after the regulation).
* Lei 20/2013 art. 4 (entry into force 30 days after publication; old art. 357 CPP for pending cases with the
  defendant already questioned).

Triaged: Lei 37/1997 art. 4 (parish boundary descriptions).

## Modelling choices and readings
* Power in MW, prices in cents/MWh (`Int`, may be negative), rates in milli-percent; `Law.scaled` keeps exact values
  in units of 10⁻⁵ cent (the Diretiva sets no rounding).
* Diretiva 5/2025 art. 3 n.os 4-7 are modelled through the totals: the accepted quantity is `min declared feasible`
  (which pairs are withdrawn - the cheapest for "baixar", the dearest for "subir" - does not change the total); n.º 8
  fills the undeclared rest with GGS-labelled pairs.
* Art. 4 n.º 5: the 8-hour cap is read as attached to increments ("enquanto que, para incremento ... respeitando
  também"); a pure reduction is allowed at any time even if the old sum exceeded 8 h.
* Lei 5/1973 Base VII n.º 3: "31 de Dezembro do ano lectivo" is read as the 31 December falling inside the school
  year that starts in calendar year `y`. Base XI n.º 3: "maiores de vinte e cinco anos" has two readings (age ≥ 25
  completed, or strictly older than 25); both are given and `over25_readings_differ_only_at_25` gives the gap.
* Lei 12/1992 art. 2: the article sets the bounds the Government's decree-law must respect; the definitions encode
  those bounds (what the delegated regime must provide). "Por cada três anos" counts complete three-year blocks; "por
  cada ano de serviço ou fracção" rounds up.
* Authorization durations (Lei 12/1992, 11/1992, 16/1997 art. 3): the text gives no start; the start is a parameter
  (entry into force of the authorizing law), counted as "start + 90 days", last day included.
* Lei 52/2012 Base XXXIV n.º 1: the 120 days are counted from the law's entry into force (a parameter: Base XXXV makes
  it enter into force with the next State Budget). Lei 20/2013 art. 4: publication 2013-02-21 (DB header); entry into
  force = publication + 30 calendar days.
* Judgement facts (adequate cultural level, work of high merit, transitory nature) are `Bool` inputs.

## Findings
* Lei 16/1997 [corpo] art. 1 b) (depends on the reading): «Isenção até 31 de Dezembro de 1990 de
  imposto do selo» for REFER, E. P., in an authorization law of 1997-06-06 whose art. 2 allows
  retroactivity only «à data de constituição da REFER, E. P.».
  - If the year is 1990, as the DB text says, the exemption window closed years before the law and
    before REFER existed, so alínea b) authorizes no exemption at all (`refer_stamp_window_empty`),
    and an exemption running until 1999 exceeds the authorization (`dl288_exceeds_authorization`).
    `referStampExempt` encodes this reading.
  - If 1990 is a slip for 1999, as it seems, since an authorization of 1997 would not end an
    exemption before its own date, the defect disappears. No definition encodes this reading.
  - The DB says that art. 1 was rectified by the Declaração de Rectificação 14/97 (vigor
    1997-07-24), but does not have its text: whether it corrected this year is still to be checked.
  - DL 288/97, issued under this authorization, is not in the DB either, so its end date of
    1999-12-31 was not checked. The DB only has two later laws that redraft its n.º 2 with an
    exemption until 2000 (Lei 3-B/2000 art. 62) and until 2002 (Lei 109-B/2001 art. 47).
* `exactly_four_hours_unregulated`: Diretiva 5/2025 [corpo] art. 4 n.º 7 covers a start requested
  «com mais de quatro horas face ao início do paralelo» and n.º 8 one requested «com menos de quatro
  horas face ao início do paralelo». Both exclude the exact four hours, and no other number of
  art. 4 treats them, so the text does not say whether the GGS programs from the parallel or only
  from the technical minimum.

## Notes (not findings)
* Diretiva 5/2025 art. 3 n.º 9 a)/b): a marginal price of exactly zero is neither "positivo" nor "negativo", but both
  multipliers give 0 (`zero_price_harmless`). Art. 3 n.º 1 imposes the duty on "os BSP" while n.º 2 speaks of "o Agente
  de Mercado" incumbent; read as the same party. Art. 3 n.os 4-7 leave the case declared = feasible implicit (accepted
  as is). Art. 4 n.º 14 refers to «a antecedência ... referida no n.º 10», but n.º 10 sets no lead time (drafting
  slip, no rule changes). Art. 4 n.º 9 says «superior ao mínimo técnico» where n.º 7 says «superior ou igual».
* Lei 12/1992 art. 2 m) and u) both fix 10 days for abandonment (consistent).

## Left out
Programmatic objectives (Lei 5/1973 Base VI n.º 1, IX n.º 1, curricula), organisational parts (Diretiva art. 3
n.os 11-12 labels, art. 4 n.os 2-4, 6, 10, 12, 17; Lei 11/1992 art. 2 other alíneas; Lei 12/1992 art. 2 alíneas
without a number), Lei 64/2008 art. 4 n.º 4 (pass-through ban, enforcement only).
-/

namespace Law.Acts.Varios.P2068

open Law

/-! ## Diretiva 5/2025 art. 3 -/

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Declared power above the feasible power is cut
back to the feasible power (n.º 6 likewise for "subir"); below it, the offer is accepted (n.os 5, 7). -/
def acceptedPower (declared feasible : Nat) : Nat := min declared feasible

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 5 (vigor 1900-01-01). The agent is notified that it did not offer all
available power when the declared power is below the feasible power (n.º 7 likewise for "subir"). -/
def notifyShortfall (declared feasible : Nat) : Bool := declared < feasible

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Feasible upward power, corrected for
unavailabilities. -/
def feasibleUp (feasible unavailable : Nat) : Nat := feasible - unavailable

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 8 (vigor 1900-01-01). GGS-labelled pairs fill the available power not
declared by the obliged unit. -/
def ggsFiller (declared feasible : Nat) : Nat := feasible - declared

/-- With the n.º 8 filler, the curve always totals exactly the feasible power. -/
theorem curve_totals_feasible (declared feasible : Nat) :
    acceptedPower declared feasible + ggsFiller declared feasible = feasible := by
  unfold acceptedPower ggsFiller; omega

/-- Kind of filler pair (Diretiva 5/2025 art. 3 n.º 9). -/
inductive FillerKind | saleIncrease | purchaseIncrease | reduction
  deriving DecidableEq, Repr

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 9 a) (vigor 1900-01-01). Price multiplier (milli-percent) for a GGS
filler pair: sale increase 85 % if the marginal price is positive, 115 % if negative (b: purchase increase 115 % /
85 %; c: reduction 100 %). -/
def fillerRate (k : FillerKind) (marginal : Int) : Rate :=
  match k with
  | .saleIncrease => if marginal ≥ 0 then 85000 else 115000
  | .purchaseIncrease => if marginal ≥ 0 then 115000 else 85000
  | .reduction => 100000

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 9 (vigor 1900-01-01). Filler price, units of 10⁻⁵ cent/MWh. -/
def fillerPrice (k : FillerKind) (marginal : Int) : Int := scaled marginal (fillerRate k marginal)

/-- The zero-price gap in n.º 9 a)/b) is harmless: both multipliers give 0. -/
theorem zero_price_harmless (k : FillerKind) : fillerPrice k 0 = 0 := by
  cases k <;> simp [fillerPrice, scaled]

/-- A defaulting seller called up is always paid at most the marginal price (penalising whatever the sign). -/
theorem sale_filler_le_marginal (p : Int) :
    fillerPrice .saleIncrease p ≤ p * 100000 := by
  unfold fillerPrice fillerRate scaled; by_cases h : p ≥ 0 <;> simp [h] <;> omega

/-- A purchase unit's filler pair is always priced at least at the marginal price. -/
theorem purchase_filler_ge_marginal (p : Int) :
    p * 100000 ≤ fillerPrice .purchaseIncrease p := by
  unfold fillerPrice fillerRate scaled; by_cases h : p ≥ 0 <;> simp [h] <;> omega

/-- Source: Diretiva 5/2025 [corpo] art. 3 n.º 10 (vigor 1900-01-01). Cost of programming a thermal group with
coupling: energy × variable term + fixed start-up term (n.º 13 the same for compensation of downward calls). -/
def thermalCost (energyMWh : Nat) (varTerm : Int) (fixed : Int) (coupled : Bool) : Int :=
  energyMWh * varTerm + (if coupled then fixed else 0)

/-! ## Diretiva 5/2025 art. 4 -/

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 1 (vigor 1900-01-01). A BSP of a thermal unit without an offer has the
energy valued only at the daily average matching price. -/
def valuationPrice (offered : Bool) (offerPrice dailyAverage : Int) : Int :=
  if offered then offerPrice else dailyAverage

/-- Start-up times (minutes): to technical minimum, and to parallel (art. 4 n.º 2 e), f)). -/
structure Times where
  toMin : Nat
  toParallel : Nat
  deriving Repr

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 5 (vigor 1900-01-01). An update is allowed when every time either
does not increase, or the update comes at a moment set in the GGS Aviso and the sum stays within 8 hours. -/
def updateAllowed (old new : Times) (atNoticeMoment : Bool) : Bool :=
  let increases := decide (old.toMin < new.toMin) || decide (old.toParallel < new.toParallel)
  !increases || (atNoticeMoment && decide (new.toMin + new.toParallel ≤ 480))

/-- Reductions are always allowed. -/
theorem reduction_always_allowed (old new : Times) (b : Bool)
    (h1 : new.toMin ≤ old.toMin) (h2 : new.toParallel ≤ old.toParallel) :
    updateAllowed old new b = true := by
  simp [updateAllowed]; omega

/-- Who programs the start-up ramp (art. 4 n.os 7-8). -/
inductive RampRule
  /-- n.º 7: GGS programs only periods ≥ technical minimum; BSP covers the ramp in the intraday markets. -/
  | ggsFromTechMinimum
  /-- n.º 8: GGS programs from the parallel. -/
  | ggsFromParallel
  deriving DecidableEq, Repr

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Lead time > 4 h (240 min) → n.º 7; < 4 h →
n.º 8 (art. 4 n.º 8); exactly 4 h → neither. -/
def rampRule (leadMinutes : Nat) : Option RampRule :=
  if leadMinutes > 240 then some .ggsFromTechMinimum
  else if leadMinutes < 240 then some .ggsFromParallel
  else none

/-- Finding: a request exactly four hours before the parallel falls under neither n.º 7 nor n.º 8. -/
theorem exactly_four_hours_unregulated : rampRule 240 = none := by decide

theorem rampRule_defined_iff (t : Nat) : (rampRule t).isSome ↔ t ≠ 240 := by
  unfold rampRule; split <;> (try split) <;> simp <;> omega

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 11 (vigor 1900-01-01). Extension (and, n.º 13, anticipation) energy
is valued at the variable term of the first post-PDVD offer of the day. -/
def extensionValue (energyMWh : Nat) (firstOfferVariable : Int) : Int := energyMWh * firstOfferVariable

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 15 (vigor 1900-01-01). Cost of a thermal group for technical
restrictions: fixed term (only on successful coupling, waived for a second start when the agent's intraday programme
was > 0 between the two starts, n.º 16) plus variable term × energy. -/
def restrictionCost (fixed varTerm : Int) (energyMWh : Nat) (coupledOk secondStart intradayPositiveBetween : Bool) :
    Int :=
  let fixedDue := coupledOk && !(secondStart && intradayPositiveBetween)
  (if fixedDue then fixed else 0) + energyMWh * varTerm

/-- Source: Diretiva 5/2025 [corpo] art. 4 n.º 16 (vigor 1900-01-01). The waiver removes exactly the fixed term. -/
theorem second_start_waiver (f v : Int) (e : Nat) :
    restrictionCost f v e true true false - restrictionCost f v e true true true = f := by
  simp [restrictionCost]

/-! ## Lei 5/1973 -/

/-- Source: Lei 5/1973 [corpo] art. Base VI n.º 3 (vigor 1900-01-01). Basic education: 8 years, compulsory (n.º 2). -/
def basicYears : Nat := 8
/-- Source: Lei 5/1973 [corpo] art. Base VII n.º 2 (vigor 1900-01-01). Primary education: 4 years. -/
def primaryYears : Nat := 4
/-- Source: Lei 5/1973 [corpo] art. Base VIII n.º 2 (vigor 1900-01-01). Preparatory education: 4 years. -/
def preparatoryYears : Nat := 4

/-- Primary + preparatory exactly fill the 8 compulsory years. -/
theorem basic_is_primary_plus_preparatory : primaryYears + preparatoryYears = basicYears := rfl

/-- Source: Lei 5/1973 [corpo] art. Base VII n.º 3 (vigor 1900-01-01). First enrolment is compulsory for children
reaching 6 by 31 December of the school year starting in year `y`; admission can never be earlier. -/
def mustEnrol (birth : Date) (y : Nat) : Bool := decide (birth.y + 6 ≤ y)

/-- Source: Lei 5/1973 [corpo] art. Base VII n.º 3 (vigor 1900-01-01). No early admission: a child may be admitted
to the first class only if the age condition holds. -/
def mayAdmit (birth : Date) (y : Nat) : Bool := mustEnrol birth y

theorem no_early_admission (birth : Date) (y : Nat) (h : y < birth.y + 6) : mayAdmit birth y = false := by
  simp [mayAdmit, mustEnrol]; omega

/-- Source: Lei 5/1973 [corpo] art. Base IX n.º 2 (vigor 1900-01-01). Secondary education: 4 years = curso geral
(2) + curso complementar (2). -/
def secondaryCycles : Nat × Nat := (2, 2)

theorem secondary_four_years : secondaryCycles.1 + secondaryCycles.2 = 4 := rfl

/-- Readings of "maiores de vinte e cinco anos". -/
inductive AgeReading | completed25 | strictlyOver25

/-- Source: Lei 5/1973 [corpo] art. Base XI n.º 3 (vigor 1900-01-01). Age condition of the over-25 route. -/
def over25 (r : AgeReading) (age : Nat) : Bool :=
  match r with
  | .completed25 => decide (25 ≤ age)
  | .strictlyOver25 => decide (25 < age)

theorem over25_readings_differ_only_at_25 (age : Nat) :
    over25 .completed25 age ≠ over25 .strictlyOver25 age ↔ age = 25 := by
  simp [over25]; omega

/-- Source: Lei 5/1973 [corpo] art. Base XI n.º 1 (vigor 1900-01-01). Access to higher education: complementar
course with all subjects passed and the minimum marks (n.º 1); over-25 with adequate cultural level (n.º 3); or
another higher course, giving direct access to any course (n.º 4). -/
def higherEdAccess (r : AgeReading) (passedAll minMarks : Bool) (age : Nat) (adequateLevel hasOtherDegree : Bool) :
    Bool :=
  (passedAll && minMarks) || (over25 r age && adequateLevel) || hasOtherDegree

/-- Source: Lei 5/1973 [corpo] art. Base XVI n.º 1 (vigor 1900-01-01). Bacharelato: normal duration 3 years (n.º 2
at universities: the first 3 years of the licenciatura). -/
def bacharelatoYears : Nat := 3

/-- Source: Lei 5/1973 [corpo] art. Base XVI n.º 4 (vigor 1900-01-01). Doctorate: conferred on licenciados with
original work of high merit and superior research capacity, whatever the field of the licenciatura. -/
def doctorateEligible (licenciado highMeritWork researchCapacity : Bool) : Bool :=
  licenciado && highMeritWork && researchCapacity

/-- Source: Lei 5/1973 [corpo] art. Base XXII n.º 1 (vigor 1900-01-01). Escolas Normais Superiores: 3 years
including the internship. -/
def ensYears : Nat := 3

/-- Source: Lei 5/1973 [corpo] art. Base XXII n.º 2 (vigor 1900-01-01). Access to the Escolas Normais Superiores:
complementar course, the first two years of the kindergarten / primary teacher schools, the current Magistério
Primário diploma, or (n.º 3) current kindergarten teachers who pass the tests. -/
def ensAccess (complementar firstTwoYearsTeacherSchool magisterioDiploma currentEducadora passedTests : Bool) : Bool :=
  complementar || firstTwoYearsTeacherSchool || magisterioDiploma || (currentEducadora && passedTests)

/-! ## Lei 12/1992 art. 2 (domestic service) -/

/-- Source: Lei 12/1992 [corpo] art. 2 b) (vigor 1992-09-12). Trial period 90 days; a written stipulation may
eliminate or reduce it (never extend). -/
def trialDays (writtenStipulation : Option Nat) : Nat :=
  match writtenStipulation with
  | none => 90
  | some d => min d 90

theorem trial_never_above_90 (w : Option Nat) : trialDays w ≤ 90 := by
  cases w <;> simp [trialDays]; omega

/-- Source: Lei 12/1992 [corpo] art. 2 c) (vigor 1992-09-12). Minimum admission age 16; admission of minors is to be
notified to the labour inspectorate. -/
def admissible (age : Nat) : Bool := decide (16 ≤ age)

/-- Source: Lei 12/1992 [corpo] art. 2 d) (vigor 1992-09-12). Fixed-term contract admissible only for transitory
work and total duration with renewals ≤ 1 year (12 months), at most two renewals for a fixed date. -/
def fixedTermAdmissible (transitory : Bool) (totalMonths renewals : Nat) : Bool :=
  transitory && decide (totalMonths ≤ 12) && decide (renewals ≤ 2)

/-- Source: Lei 12/1992 [corpo] art. 2 d) (vigor 1992-09-12). The contract converts into one without term after 15
days past the end of the last renewal (or the event); `daysAfterEnd` counts days worked since then. -/
def convertsToPermanent (daysAfterEnd : Nat) : Bool := decide (15 < daysAfterEnd)

/-- Source: Lei 12/1992 [corpo] art. 2 e) (vigor 1992-09-12). Minimum Christmas subsidy (milli-percent of the
monthly pecuniary pay): 50 %, or 100 % with at least three years of seniority. -/
def christmasMinRate (seniorityYears : Nat) : Rate := if 3 ≤ seniorityYears then 100000 else 50000

/-- Cliff: the minimum doubles on reaching three years. -/
theorem christmas_cliff : christmasMinRate 3 = 2 * christmasMinRate 2 := by decide

/-- Source: Lei 12/1992 [corpo] art. 2 f) (vigor 1992-09-12). Maximum weekly working time 44 hours (averaged only
with the worker's agreement). -/
def weeklyOk (hours : Nat) (averaged agreed : Bool) (averageHours : Nat) : Bool :=
  if averaged && agreed then decide (averageHours ≤ 44) else decide (hours ≤ 44)

/-- Source: Lei 12/1992 [corpo] art. 2 g) (vigor 1992-09-12). Night rest of at least 8 consecutive hours; may be
interrupted only for serious, unforeseen or force-majeure reasons, or when hired to assist patients or children up to
3 years. -/
def nightRestOk (consecutiveHours : Nat) (interrupted graveReason caresSickOrUnder3 : Bool) : Bool :=
  decide (8 ≤ consecutiveHours) && (!interrupted || graveReason || caresSickOrUnder3)

/-- Source: Lei 12/1992 [corpo] art. 2 i) (vigor 1992-09-12). Paid holidays: 22 working days per calendar year. -/
def holidayDays : Nat := 22

/-- Source: Lei 12/1992 [corpo] art. 2 u) (vigor 1992-09-12). Abandonment presumed after 10 days of absence (m: no
return within 10 days after the end of an impediment). -/
def abandonmentPresumed (absentDays : Nat) : Bool := decide (10 ≤ absentDays)

/-- Source: Lei 12/1992 [corpo] art. 2 q) (vigor 1992-09-12). Definitive impossibility: impediment over six months,
or earlier when it is certain or safely foreseeable that it will exceed that. -/
def definitiveImpossibility (months : Nat) (foreseenOver6 : Bool) : Bool :=
  decide (6 < months) || foreseenOver6

/-- Source: Lei 12/1992 [corpo] art. 2 p) (vigor 1992-09-12). Compensation on caducity for changed family
circumstances: one month's pay per three years of service, up to five months. -/
def caducityCompMonths (serviceYears : Nat) : Nat := min (serviceYears / 3) 5

theorem caducity_comp_saturates (y : Nat) (h : 15 ≤ y) : caducityCompMonths y = 5 := by
  unfold caducityCompMonths; omega

/-- Source: Lei 12/1992 [corpo] art. 2 t) (vigor 1992-09-12). Worker's notice: two weeks per year of service or
fraction, up to six weeks. Service measured in months. -/
def noticeWeeks (serviceMonths : Nat) : Nat := min (2 * ((serviceMonths + 11) / 12)) 6

/-- Source: Lei 12/1992 [corpo] art. 2 t) (vigor 1992-09-12). Indemnity for missing notice = pay for the missing
weeks (`weeklyPay` cents). -/
def missingNoticeIndemnity (serviceMonths givenWeeks : Nat) (weeklyPay : Cents) : Cents :=
  ((noticeWeeks serviceMonths - givenWeeks : Nat) : Int) * weeklyPay

theorem notice_saturates (m : Nat) (h : 25 ≤ m) : noticeWeeks m = 6 := by
  unfold noticeWeeks; omega

theorem notice_first_day_counts : noticeWeeks 1 = 2 := by decide

/-! ## Legislative-authorization durations -/

/-- A 90-day authorization starting at `start` (day of entry into force) can be used on `d`. -/
def within90 (start d : Date) : Bool := decide (start.toDays ≤ d.toDays ∧ d.toDays ≤ start.toDays + 90)

/-- Source: Lei 12/1992 [corpo] art. 3 (vigor 1900-01-01). The authorization lasts 90 days. -/
def lei12_1992AuthorizationInForce (start d : Date) : Bool := within90 start d
/-- Source: Lei 11/1992 [corpo] art. 3 (vigor 1900-01-01). The authorization lasts 90 days. -/
def lei11_1992AuthorizationInForce (start d : Date) : Bool := within90 start d
/-- Source: Lei 16/1997 [corpo] art. 3 (vigor 1900-01-01). The authorization lasts 90 days. -/
def lei16_1997AuthorizationInForce (start d : Date) : Bool := within90 start d

/-! ## Lei 11/1992 art. 2 -/

/-- Source: Lei 11/1992 [corpo] art. 2 c) (vigor 1992-08-27). On transfer of an undertaking the transferee is bound
by the transferor's collective instrument until its term, and for at least 12 months from the transfer, unless it was
replaced. Months counted from a common origin. -/
def transfereeBound (cessionMonth termEndMonth nowMonth : Nat) (replaced : Bool) : Bool :=
  !replaced && decide (nowMonth < max termEndMonth (cessionMonth + 12))

theorem transferee_bound_12_months (c t n : Nat) (h : n < c + 12) : transfereeBound c t n false = true := by
  simp [transfereeBound]; omega

/-- Source: Lei 11/1992 [corpo] art. 2 i) (vigor 1992-08-27). Compulsory arbitration becomes available when
conciliation or mediation failed and the parties did not agree on voluntary arbitration within two months of the end
of those processes; (j) it is ordered on request of a party or on CES recommendation, and for public enterprises only
on CES recommendation. -/
def compulsoryArbitration (conciliationFailed : Bool) (monthsSinceEnd : Nat) (agreedVoluntary : Bool)
    (publicEnterprise partyRequest cesRecommendation : Bool) : Bool :=
  conciliationFailed && decide (2 ≤ monthsSinceEnd) && !agreedVoluntary &&
    (if publicEnterprise then cesRecommendation else partyRequest || cesRecommendation)

/-! ## Lei 16/1997 art. 1 (REFER) -/

/-- Source: Lei 16/1997 [corpo] art. 1 b) (vigor 1997-07-24). Authorized stamp-duty exemption on
REFER acts, contracts and operations: until 31 December 1990, the year in the DB text (a:
acquisitions for its patrimony, without time limit). -/
def referStampExempt (acquisitionForPatrimony : Bool) (d : Date) : Bool :=
  acquisitionForPatrimony || decide (d ≤ (⟨1990, 12, 31⟩ : Date))

/-- Source: DL 91/2015 [decreto] art. 22 a) (vigor 1900-01-01), which revokes DL 104/97, of 29
April, «com exceção do n.º 1 do artigo 1.º, no que respeita à criação da REFER, E. P. E.». The date
of that decree-law, taken as the constitution of REFER; its text is not in the DB. -/
def referConstitution : Date := ⟨1997, 4, 29⟩

/-- Finding (depends on the reading): if the year of alínea b) is 1990, then even with the
retroactivity of art. 2 (back to REFER's constitution) no day on or after the constitution falls in
the window. If 1990 is a slip for 1999, the window is not empty. -/
theorem refer_stamp_window_empty (d : Date) (h : referConstitution ≤ d) :
    referStampExempt false d = false := by
  have h1 : 19970429 ≤ d.y * 10000 + d.m * 100 + d.d := h
  simp only [referStampExempt, Bool.false_or, decide_eq_false_iff_not]
  intro h2
  have h3 : d.y * 10000 + d.m * 100 + d.d ≤ 19901231 := h2
  omega

/-- Exemption granted by DL 288/97 art. único n.º 2, in its first wording: until 31 December 1999.
That decree-law is not in the DB, so the date is an unchecked value. -/
def dl288StampExempt (d : Date) : Bool := decide (d ≤ (⟨1999, 12, 31⟩ : Date))

/-- Finding (depends on the reading): if the year of alínea b) is 1990, an exemption in force in
1998 exceeds the authorization. If it is a slip for 1999, it does not. -/
theorem dl288_exceeds_authorization :
    dl288StampExempt ⟨1998, 1, 1⟩ = true ∧ referStampExempt false ⟨1998, 1, 1⟩ = false := by decide

/-! ## Lei 64/2008 -/

/-- Inventory costing methods. -/
inductive Costing | fifo | weightedAverage | lifo | other
  deriving DecidableEq, Repr

/-- Source: Lei 64/2008 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Oil refiners/distributors must use FIFO or
weighted-average cost for tax purposes, consistently across years. -/
def costingOk (m : Costing) (sameAsLastYear : Bool) : Bool :=
  (m == .fifo || m == .weightedAverage) && sameAsLastYear

/-- Source: Lei 64/2008 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Autonomous IRC tax: 25 % of the positive difference
between the gross margin under FIFO/WAC and under the accounting method (units of 10⁻⁵ cent); applies to fiscal years
2008 onward (n.º 5). -/
def autonomousTax (year : Nat) (marginTax marginBook : Cents) : Int :=
  if 2008 ≤ year then scaled (max 0 (marginTax - marginBook)) 25000 else 0

theorem autonomousTax_nonneg (y : Nat) (a b : Cents) : 0 ≤ autonomousTax y a b := by
  unfold autonomousTax scaled; split <;> omega

/-- Source: Lei 64/2008 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The autonomous tax is not deductible: taxable
profit is the same with or without it. -/
def taxableProfit (profitBeforeTax : Cents) (_autonomousTax : Int) : Cents := profitBeforeTax

/-- Source: Lei 64/2008 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The amendments to CIRS arts. 73, 78, 85, CIRC arts.
81, 96 and CIMI art. 112 take effect from 1 January 2008. -/
def amendmentEffective (d : Date) : Bool := decide ((⟨2008, 1, 1⟩ : Date) ≤ d)

/-- Source: Lei 64/2008 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The new EBF art. 46 period applies to exemptions
whose six- or three-year period is still running or ended in 2008. -/
def ebf46NewPeriodApplies (periodEndYear : Nat) : Bool := decide (2008 ≤ periodEndYear)

/-! ## Lei 52/2012 Base XXXIV -/

/-- Source: Lei 52/2012 [corpo] art. Base XXXIV n.º 1 (vigor 1900-01-01). Regulation due within 120 days (from the
law's entry into force). -/
def regulationDeadline (entry : Date) : Date := entry.addDays 120

/-- Source: Lei 52/2012 [corpo] art. Base XXXIV n.º 2 (vigor 1900-01-01). Palliative units and teams created under
DL 101/2006, or identical RNCCI services, operating at the entry into force are integrated in the RNCP. -/
def integratedInRNCP (createdUnderDL101_2006OrIdentical operatingAtEntry : Bool) : Bool :=
  createdUnderDL101_2006OrIdentical && operatingAtEntry

/-- Source: Lei 52/2012 [corpo] art. Base XXXIV n.º 3 (vigor 1900-01-01). Integrated units adapt within 120 days of
the regulation's entry into force. -/
def adaptationDeadline (regulationEntry : Date) : Date := regulationEntry.addDays 120

/-! ## Lei 20/2013 art. 4 -/

/-- Publication date of Lei 20/2013 (DR n.º 37/2013, 2013-02-21). -/
def lei20_2013Publication : Date := ⟨2013, 2, 21⟩

/-- Source: Lei 20/2013 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei20_2013Entry : Date := lei20_2013Publication.addDays 30

theorem lei20_2013_entry_date : lei20_2013Entry = ⟨2013, 3, 23⟩ := by decide +kernel

/-- Source: Lei 20/2013 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Pending cases in which the defendant was already
questioned at entry into force keep art. 357 CPP as worded by Lei 48/2007. -/
def oldArt357Applies (pendingAtEntry defendantQuestioned : Bool) : Bool := pendingAtEntry && defendantQuestioned

end Law.Acts.Varios.P2068
