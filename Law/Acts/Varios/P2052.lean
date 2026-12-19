import Law.Common

/-!
# Varios batch 2052 — toll exemption costs, radio support, airport servitude, rural social security,
# inspection careers, regional organic laws

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 40-B/2026 [corpo] art. 3` (vigor 2026-08-05): cost of the toll exemption shared State /
  concessionaires, the concessionaires bearing 30 % (`concessionaireShare`, `stateShare`).
* `DL 40-B/2026 [corpo] art. 3-A` (vigor 2026-08-05): payment chain — concessionaires compute within
  210 days after the end of the exemption period (n.º 1), ETF transfers to IP within 30 days of IP's
  communication (n.º 3), IP pays the invoices within 10 working days of receipt (n.º 4).
* `DL 140/2026 [corpo] art. 3` (vigor 2026-11-27): global ceiling of 1 200 000 € for the support to
  radio operators hit by storm 'Kristin'.
* `DR 7/1983 [decreto] art. 4` (vigor 1900-01-01): airport servitude — cotas above which a prior
  licence of the DGAC is needed in zones 3–7, the overlap rule of n.º 2 and the uniform variation
  of variable cotas of n.º 3.
* `DR 19/1985 [corpo] arts. 1, 3, 4, 5, 7`: agricultural-income ceiling (12 × agricultural minimum
  wage + 50 % per qualifying family member), daily sickness / maternity subsidy floor and ceiling,
  employer daily contribution (12,5 % of 1/26 of the RMMG), beneficiary monthly contribution (5,5 %
  of the RMMG), cash payment allowed up to 5000$00.
* `DR 22/2001 [corpo] art. 8` (vigor 1900-01-01): transition to the inspection careers — eligibility,
  destination career, category equivalence table of n.º 10, escalão rules of n.os 2 and 4–7,
  seniority rule of n.º 8.
* `DR 22/2001 [corpo] art. 13` (vigor 1900-01-01): date from which the transition takes effect.
* `DR 2/2016 [corpo] art. 4` (vigor 1900-01-01): UCAT meeting kinds, coordinator term, technical
  team commission (3 years) and remuneration (nível 39 unless the member opts for origin pay).
* `DRR 12/1998/A [anexo] art. 10` (vigor 1900-01-01): SAJNP membership of the opening committee
  (≥ 200 × índice 100) and of the opening and analysis committees (≥ 600 × índice 100).
* `DRR 15/2011/A [decreto] art. 3`, `art. 5`; `[anexo] art. 58`, `art. 60` (vigor 1900-01-01):
  maintenance / cessation of service commissions, 20 % monthly risk supplement, entry into the IRT
  inspection careers, incompatibilities of IRT staff.
* `DRR 4/2015/A [anexo] art. 41` (vigor 1900-01-01): 90-day deadline for transferring archives.

## Modelling choices
* Money in cents (`Cents`); 1985 escudo amounts in centavos (100$00 = `10000`). Rates in
  milli-percent; products are kept exact (units 10⁻⁵ of the money unit) since no rounding is given.
* Working days (art. 3-A n.º 4): Monday–Friday minus a holiday predicate supplied by the caller.
* DR 7/1983: cotas in metres (absolute). A variable cota (n.º 3: "aumentam uniformemente com a
  distância") is `lo + (hi − lo)·t/1000`, where `t` ∈ [0, 1000] is the relative position along the
  zone, which the article does not give (it lives on the plan). Distances to zone 2 / area centres
  are inputs in metres. "Ultrapassem" is strict `>`.
* DR 22/2001 art. 8 n.º 1 a)/b): "comprovadamente exerçam funções ... mapa" read as attached only to
  the "os que, independentemente da carreira ..." group; in c) the mapa III condition is read as
  applying to every listed group (`destinationC` takes the other reading as a flag and
  `c_readings_differ` shows where they part). When a profile meets several alíneas (possible, see
  `alineas_a_c_overlap`), the first in text order is taken; the article sets no priority.
* DR 22/2001 art. 13: "há, pelo menos, um ano" / "completado um ano" = same day and month one year
  later (`oneYearAfter`); a 29 February start is not adjusted.
* DRR 4/2015/A art. 41 n.º 2: counted from publication, 2015-02-20 (DR n.º 36/2015, DB header),
  excluding that day.
* Bases left as parameters: agricultural minimum wage, RMMG, índice 100, the base of the 20 % risk
  supplement (the article only cites DLR 26/2008/A art. 13, not read here), nível 39 pay, the
  index-based transitions of DR 22/2001 art. 8 n.os 3 and 7 (índices not in the article).

## Theorems
* `shares_sum`, `state_bears_more`: the two shares exhaust the cost; the State bears 70 %.
* `paid_within_10_calendar_days_in_time`: payment within 10 calendar days of receipt is always in time.
* `interp_bounds`; `overlap_readings_agree`: in DR 7/1983 art. 4 n.º 2 the two formulations
  ("conjunto dos condicionamentos" / "cota mais baixa") give the same licence requirement;
  `a3_cliff`: in 4-A3 the cota jumps from 58 m to 70 m at 600 m from zone 2; `a1_eq_3A`.
* `incomeCeiling_exact`, `subsidy_bounds`, `employer_month_exceeds_beneficiary`.
* `alineas_a_c_overlap`, `c_readings_differ`, `chefe_seccao_escalao`, `assistAdmPrincipal6_special`.
* `effect_is_max`, `effect_bounded_for_eligible`: the effect date of DR 22/2001 art. 13 is the later
  of 2000-07-01 and one year after assignment; under the eligibility of art. 8 n.º 1 it is never
  after 2002-01-01.
* `analysis_implies_opening`; `collateral4_not_barred`, `three_years_boundary`;
  `restructured_only_kept`; `archives_deadline_value`.

## Notes (not findings)
* DL 40-B/2026 art. 3-A n.º 2 gives no deadline for IP to forward the concessionaires' information
  to ETF; payment timing therefore depends on IP. Missing deadline, not a contradiction.
* DR 22/2001 art. 8 n.º 5: a chefe de secção in the 6.º escalão goes to the 5.º escalão of
  inspector-adjunto especialista principal — a lower escalão number, presumably index-driven.
* DRR 15/2011/A art. 3: read literally, a 1.º-grau director whose service was *not* restructured
  falls in n.º 2 ("todos os restantes") and loses the commission (`restructured_only_kept`); the
  diploma restructures the whole SRE, so this case is presumably empty.
* DR 19/1985 amounts are in escudos (1985); kept as written.

## Triaged
DR 28/2012 arts. 3, 10; DRR 15/2011/A [anexo] art. 7; DRR 3/2014/M art. 2 (coordinates "ver
documento original"); DRR 4/2015/A [anexo] art. 15; DRR 13/2015/M art. 4.

## Findings
None.
-/

namespace Law.Acts.Varios.P2052

open Law

/-! ## DL 40-B/2026 art. 3 — sharing of the exemption cost -/

/-- Source: DL 40-B/2026 [corpo] art. 3 n.º 1 (vigor 2026-08-05). Concessionaires bear 30 % of the
total cost of the exemption. -/
def concessionaireRate : Rate := 30000

/-- Source: DL 40-B/2026 [corpo] art. 3 n.º 1 (vigor 2026-08-05). Concessionaires' share (exact,
units 10⁻⁵ cent). -/
def concessionaireShare (total : Cents) : Int := scaled total concessionaireRate

/-- Source: DL 40-B/2026 [corpo] art. 3 n.º 2 (vigor 2026-08-05). The rest is borne by the State
directly through the State Budget, processed by ETF (exact, units 10⁻⁵ cent). -/
def stateShare (total : Cents) : Int := scaled total (100000 - concessionaireRate)

theorem shares_sum (t : Cents) : concessionaireShare t + stateShare t = t * 100000 := by
  unfold concessionaireShare stateShare scaled concessionaireRate
  simp only [Cents, Rate] at *
  omega

theorem state_bears_more (t : Cents) (h : 0 < t) : concessionaireShare t < stateShare t := by
  unfold concessionaireShare stateShare scaled concessionaireRate
  simp only [Cents, Rate] at *
  omega

/-! ## DL 40-B/2026 art. 3-A — computation and payment deadlines -/

/-- A working day: Monday–Friday and not a holiday (`hol`, supplied by the caller). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := decide (Date.weekday d < 5) && !hol d

/-- Number of working days among the `n` days after `start`. -/
def countWorkingDays (hol : Date → Bool) (start : Date) : Nat → Nat
  | 0 => 0
  | n + 1 => countWorkingDays hol start n + (if isWorkingDay hol (start.addDays (n + 1)) then 1 else 0)

theorem countWorkingDays_le (hol : Date → Bool) (s : Date) (n : Nat) :
    countWorkingDays hol s n ≤ n := by
  induction n with
  | zero => simp [countWorkingDays]
  | succ n ih => simp only [countWorkingDays]; split <;> omega

/-- Source: DL 40-B/2026 [corpo] art. 3-A n.º 1 (vigor 2026-08-05). Concessionaires compute the
amount after the end of the exemption period and up to 210 days after that date. -/
def computationInTime (endExemption computed : Date) : Bool :=
  decide (endExemption < computed) && decide (computed ≤ endExemption.addDays 210)

/-- Source: DL 40-B/2026 [corpo] art. 3-A n.º 3 (vigor 2026-08-05). ETF transfers to IP within 30
days of IP's communication of n.º 2. -/
def transferDeadline (ipCommunication : Date) : Date := ipCommunication.addDays 30

/-- Source: DL 40-B/2026 [corpo] art. 3-A n.º 4 (vigor 2026-08-05). After receiving ETF's transfer,
IP pays the concessionaires' invoices within at most 10 working days. -/
def ipPaymentInTime (hol : Date → Bool) (received paid : Date) : Bool :=
  decide (received ≤ paid) &&
    decide (countWorkingDays hol received (paid.toDays - received.toDays) ≤ 10)

theorem paid_within_10_calendar_days_in_time (hol : Date → Bool) (r p : Date)
    (h1 : r ≤ p) (h2 : p.toDays - r.toDays ≤ 10) : ipPaymentInTime hol r p = true := by
  have := countWorkingDays_le hol r (p.toDays - r.toDays)
  simp [ipPaymentInTime, h1]
  omega

/-! ## DL 140/2026 art. 3 — support to radio operators -/

/-- Source: DL 140/2026 [corpo] art. 3 n.º 1 (vigor 2026-11-27). Global maximum of the support:
1 200 000 €. -/
def radioSupportCap : Cents := 120000000

/-- Source: DL 140/2026 [corpo] art. 3 n.º 1 (vigor 2026-11-27). A set of awards (to operators
affected by storm 'Kristin', for broadcasting equipment and infrastructure) respects the global
ceiling. Eligibility conditions are left to the portaria of n.º 3. -/
def awardsWithinCap (awards : List Cents) : Bool :=
  awards.all (fun a => decide (0 ≤ a)) && decide (awards.foldl (· + ·) 0 ≤ radioSupportCap)

/-! ## DR 7/1983 art. 4 — airport servitude -/

/-- Source: DR 7/1983 [decreto] art. 4 n.º 3 (vigor 1900-01-01). A variable cota increases uniformly
with distance: `t` ∈ [0, 1000] is the relative position (per mille) in the zone. -/
def interp (lo hi t : Nat) : Nat := lo + (hi - lo) * (min t 1000) / 1000

theorem interp_bounds (lo hi t : Nat) (h : lo ≤ hi) : lo ≤ interp lo hi t ∧ interp lo hi t ≤ hi := by
  unfold interp
  have : (hi - lo) * min t 1000 / 1000 ≤ hi - lo := by
    apply Nat.div_le_of_le_mul
    have : min t 1000 ≤ 1000 := Nat.min_le_right _ _
    calc (hi - lo) * min t 1000 ≤ (hi - lo) * 1000 := Nat.mul_le_mul_left _ this
      _ = 1000 * (hi - lo) := Nat.mul_comm _ _
  omega

inductive Sector3 | A | B | C | D
  deriving DecidableEq, Repr

inductive Area4 | A1 | A2 | A3 | A4 | A5 | A6 | B | C | D | E
  deriving DecidableEq, Repr

/-- An obstacle: absolute cota of its top, height above ground (m), metallic kind of n.º 1 2.º a). -/
structure Obstacle where
  topCota : Nat
  heightAboveGround : Nat
  metallic : Bool
  deriving Repr

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 1.º (vigor 1900-01-01). Zone 3 cotas: 3-A 73–190 m,
3-B 90 m, 3-C 120–190 m, 3-D 190 m. -/
def zone3Cota : Sector3 → Nat → Nat
  | .A, t => interp 73 190 t
  | .B, _ => 90
  | .C, t => interp 120 190 t
  | .D, _ => 190

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 2.º b) (vigor 1900-01-01). Zone 4 cotas for non-metallic
obstacles; `dist` is the distance (m) to zone 2 (4-A3/A4/A5) or to the area centre (4-B, 4-D). -/
def zone4Cota : Area4 → (dist t : Nat) → Nat
  | .A1, _, t => zone3Cota .A t
  | .A2, _, _ => 90
  | .A3, d, _ => if d < 600 then 58 else 70
  | .A4, d, _ => if d < 750 then 56 else 70
  | .A5, d, _ => if d < 300 then 74 else 80
  | .A6, _, _ => 80
  | .B, d, t => if d < 300 then 52 else interp 52 61 t
  | .C, _, _ => 75
  | .D, d, t => if d < 300 then 70 else interp 70 79 t
  | .E, _, _ => 35

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 1.º (vigor 1900-01-01). Licence needed in zone 3. -/
def licenceZ3 (s : Sector3) (t : Nat) (o : Obstacle) : Bool := decide (o.topCota > zone3Cota s t)

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 2.º (vigor 1900-01-01). Licence needed in zone 4:
metallic obstacles regardless of cota (a)), others above the area cota (b)). -/
def licenceZ4 (a : Area4) (d t : Nat) (o : Obstacle) : Bool :=
  o.metallic || decide (o.topCota > zone4Cota a d t)

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 3.º (vigor 1900-01-01). Zone 5: above 90 m. -/
def licenceZ5 (o : Obstacle) : Bool := decide (o.topCota > 90)

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 4.º (vigor 1900-01-01). Zone 6: above 90–190 m. -/
def licenceZ6 (t : Nat) (o : Obstacle) : Bool := decide (o.topCota > interp 90 190 t)

/-- Source: DR 7/1983 [decreto] art. 4 n.º 1 5.º (vigor 1900-01-01). Zone 7: simultaneously more than
30 m above ground and above cota 190 m. -/
def licenceZ7 (o : Obstacle) : Bool := decide (o.heightAboveGround > 30) && decide (o.topCota > 190)

/-- Source: DR 7/1983 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Places in both zones 3 and 4:
first formulation, "o conjunto dos respectivos condicionamentos". -/
def licenceZ34Union (s : Sector3) (a : Area4) (d t3 t4 : Nat) (o : Obstacle) : Bool :=
  licenceZ3 s t3 o || licenceZ4 a d t4 o

/-- Source: DR 7/1983 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Second formulation, "aqueles que
conduzam a uma cota mais baixa" (the metallic rule of zone 4 having no cota). -/
def licenceZ34Lower (s : Sector3) (a : Area4) (d t3 t4 : Nat) (o : Obstacle) : Bool :=
  o.metallic || decide (o.topCota > min (zone3Cota s t3) (zone4Cota a d t4))

theorem overlap_readings_agree (s : Sector3) (a : Area4) (d t3 t4 : Nat) (o : Obstacle) :
    licenceZ34Union s a d t3 t4 o = licenceZ34Lower s a d t3 t4 o := by
  unfold licenceZ34Union licenceZ34Lower licenceZ3 licenceZ4
  generalize zone3Cota s t3 = c3
  generalize zone4Cota a d t4 = c4
  cases o.metallic
  · simp only [Bool.false_or]
    by_cases h3 : c3 < o.topCota <;> by_cases h4 : c4 < o.topCota <;>
      simp [h3, h4] <;> omega
  · simp

theorem a3_cliff (t : Nat) : zone4Cota .A3 599 t = 58 ∧ zone4Cota .A3 600 t = 70 := by
  simp [zone4Cota]

/-- In the part of 4-A1 that coincides with 3-A the two cotas are equal, so n.º 2 adds nothing
there except the metallic rule. -/
theorem a1_eq_3A (d t : Nat) : zone4Cota .A1 d t = zone3Cota .A t := rfl

/-! ## DR 19/1985 — rural social security -/

/-- Centavos of escudo (100$00 = 10000). -/
abbrev Centavos := Int

/-- Source: DR 19/1985 [corpo] art. 1 n.os 1–3 (vigor 1900-01-01). The annual agricultural income
value of DL 81/85 art. 8 b): 12 × the agricultural minimum wage `w`, plus 50 % of that value for each
of the `k` family members in the situation of art. 8 c). Only annual household income from the
agricultural activity counts (n.º 3). -/
def incomeCeiling (w : Cents) (k : Nat) : Cents := 12 * w + (12 * w) * k / 2

theorem incomeCeiling_exact (w : Cents) (k : Nat) : incomeCeiling w k = 12 * w + 6 * w * k := by
  unfold incomeCeiling
  simp only [Cents] at *
  rw [Int.mul_assoc 12 w, Int.mul_assoc 6 w]
  generalize w * (k : Int) = x
  omega

/-- Source: DR 19/1985 [corpo] art. 1 n.º 3 (vigor 1900-01-01). Only agricultural income counts. -/
def countedIncome (agricultural _other : Cents) : Cents := agricultural

/-- Clamp to `[lo, hi]`. -/
def clamp (lo hi x : Int) : Int := max lo (min hi x)

/-- Source: DR 19/1985 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Daily sickness subsidy between
100$00 and 330$00. -/
def sicknessDaily (computed : Centavos) : Centavos := clamp 10000 33000 computed

/-- Source: DR 19/1985 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Daily maternity subsidy between
120$00 and 400$00. -/
def maternityDaily (computed : Centavos) : Centavos := clamp 12000 40000 computed

theorem subsidy_bounds (x : Centavos) :
    10000 ≤ sicknessDaily x ∧ sicknessDaily x ≤ 33000 ∧
    12000 ≤ maternityDaily x ∧ maternityDaily x ≤ 40000 := by
  unfold sicknessDaily maternityDaily clamp
  simp only [Centavos] at *
  omega

/-- Source: DR 19/1985 [corpo] art. 4 (vigor 1900-01-01). Employer daily contribution: 12,5 % of
1/26 of the RMMG of the sector; returned ×26 to stay exact (units 10⁻⁵ of the money unit). -/
def employerDailyTimes26 (rmmg : Cents) : Int := scaled rmmg 12500

/-- Source: DR 19/1985 [corpo] art. 5 (vigor 1900-01-01). Beneficiary monthly contribution: 5,5 % of
the RMMG of the sector, before legal deductions (units 10⁻⁵ of the money unit). -/
def beneficiaryMonthly (rmmg : Cents) : Int := scaled rmmg 5500

/-- 26 days of employer contributions (= 12,5 % of the RMMG) exceed the beneficiary's monthly 5,5 %. -/
theorem employer_month_exceeds_beneficiary (rmmg : Cents) (h : 0 < rmmg) :
    beneficiaryMonthly rmmg < employerDailyTimes26 rmmg := by
  unfold beneficiaryMonthly employerDailyTimes26 scaled
  simp only [Cents] at *
  omega

/-- Source: DR 19/1985 [corpo] art. 7 n.os 1–3 (vigor 1985-05-31). Payment by the general-regime
guide; at a casa do povo only where competences were delegated (n.º 2); in cash only if the amount
is ≤ 5000$00 (n.º 3), wherever paid. -/
def paymentAllowed (atCasaDoPovo delegated inCash : Bool) (amount : Centavos) : Bool :=
  (!atCasaDoPovo || delegated) && (!inCash || decide (amount ≤ 500000))

/-! ## DR 22/2001 art. 8 — transition to the inspection careers -/

inductive OrigCat
  | assessorPrincipal | assessor | tecSupPrincipal | tecSup1 | tecSup2
  | tecEspPrincipal | tecEsp | tecPrincipal | tec1 | tec2
  | chefeSeccao | tecProfEspPrincipal | tecProfEsp | tecProfPrincipal | tecProf1 | tecProf2
  | assistAdmEsp | assistAdmPrincipal | assistAdm
  | other
  deriving DecidableEq, Repr

inductive Career | tecnicaSuperior | tecnica | tecnicoProfissional | administrativa | chefia | other
  deriving DecidableEq, Repr

def careerOf : OrigCat → Career
  | .assessorPrincipal | .assessor | .tecSupPrincipal | .tecSup1 | .tecSup2 => .tecnicaSuperior
  | .tecEspPrincipal | .tecEsp | .tecPrincipal | .tec1 | .tec2 => .tecnica
  | .tecProfEspPrincipal | .tecProfEsp | .tecProfPrincipal | .tecProf1 | .tecProf2 => .tecnicoProfissional
  | .assistAdmEsp | .assistAdmPrincipal | .assistAdm => .administrativa
  | .chefeSeccao => .chefia
  | .other => .other

inductive NewCareer | inspectorSuperior | inspectorTecnico | inspectorAdjunto
  deriving DecidableEq, Repr

inductive NewCat
  | inspSupPrincipal | inspSup | inspPrincipal | inspector
  | inspTecEspPrincipal | inspTecEsp | inspTecPrincipal | inspTec
  | inspAdjEspPrincipal | inspAdjEsp | inspAdjPrincipal | inspAdj
  deriving DecidableEq, Repr

/-- A civil servant's profile for art. 8 n.º 1. -/
structure Profile where
  cat : OrigCat
  /-- start of assignment to the inspection activity of ISSS / IGFSS -/
  assignedSince : Date
  /-- months performing those functions, in total -/
  monthsInFunctions : Nat
  licenciaturaAdequada : Bool
  functionsMapaI : Bool
  cursoSuperiorNaoLic : Bool
  functionsMapaII : Bool
  ano12 : Bool
  trainingHours : Nat
  functionsMapaIII : Bool
  deriving Repr

/-- Source: DR 22/2001 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Assigned at least since 2001-01-01
and, in total, at least one year in those functions. -/
def eligible (p : Profile) : Bool :=
  decide (p.assignedSince ≤ ⟨2001, 1, 1⟩) && decide (12 ≤ p.monthsInFunctions)

/-- Source: DR 22/2001 [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). Inspector-adjunto: técnico-
profissional and administrative careers and chefes de secção with mapa III functions (`wide`: the
functions requirement applies to all groups; otherwise only to chefes de secção), holding the 12.º
ano or ≥ 120 hours of adequate training. -/
def destinationC (wide : Bool) (p : Profile) : Bool :=
  let group := careerOf p.cat == .tecnicoProfissional || careerOf p.cat == .administrativa ||
    p.cat == .chefeSeccao
  let funcs := if wide then p.functionsMapaIII else (p.cat != .chefeSeccao || p.functionsMapaIII)
  group && funcs && (p.ano12 || decide (120 ≤ p.trainingHours))

/-- Source: DR 22/2001 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). Inspector superior. -/
def destinationA (p : Profile) : Bool :=
  careerOf p.cat == .tecnicaSuperior || (p.licenciaturaAdequada && p.functionsMapaI)

/-- Source: DR 22/2001 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Inspector técnico. -/
def destinationB (p : Profile) : Bool :=
  careerOf p.cat == .tecnica || (p.cursoSuperiorNaoLic && p.functionsMapaII)

/-- Source: DR 22/2001 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Destination career of an eligible
servant (first alínea met, in text order; `none` if not eligible or none met). -/
def destination (p : Profile) : Option NewCareer :=
  if !eligible p then none
  else if destinationA p then some .inspectorSuperior
  else if destinationB p then some .inspectorTecnico
  else if destinationC true p then some .inspectorAdjunto
  else none

/-- A profile meeting both a) and c): an administrative assistant with an adequate licenciatura who
proves mapa I and mapa III functions. The article gives no priority. -/
theorem alineas_a_c_overlap :
    ∃ p : Profile, destinationA p = true ∧ destinationC true p = true :=
  ⟨{ cat := .assistAdm, assignedSince := ⟨2000, 1, 1⟩, monthsInFunctions := 24,
     licenciaturaAdequada := true, functionsMapaI := true, cursoSuperiorNaoLic := false,
     functionsMapaII := false, ano12 := true, trainingHours := 0, functionsMapaIII := true },
   by decide, by decide⟩

/-- The two readings of c) differ exactly for técnico-profissional / administrative staff without
mapa III functions. -/
theorem c_readings_differ (p : Profile) :
    destinationC false p ≠ destinationC true p ↔
      ((careerOf p.cat = .tecnicoProfissional ∨ careerOf p.cat = .administrativa) ∧
        p.functionsMapaIII = false ∧ (p.ano12 = true ∨ 120 ≤ p.trainingHours)) := by
  unfold destinationC
  cases h : p.cat <;> cases p.functionsMapaIII <;> cases p.ano12 <;>
    simp [careerOf] <;> omega

/-- Source: DR 22/2001 [corpo] art. 8 n.º 10 (vigor 1900-01-01). Category equivalences. -/
def equivalent : OrigCat → Option NewCat
  | .assessorPrincipal => some .inspSupPrincipal
  | .assessor => some .inspSup
  | .tecSupPrincipal => some .inspPrincipal
  | .tecSup1 => some .inspector
  | .tecEspPrincipal => some .inspTecEspPrincipal
  | .tecEsp => some .inspTecEsp
  | .tecPrincipal => some .inspTecPrincipal
  | .tec1 => some .inspTec
  | .chefeSeccao | .tecProfEspPrincipal => some .inspAdjEspPrincipal
  | .tecProfEsp | .assistAdmEsp => some .inspAdjEsp
  | .tecProfPrincipal => some .inspAdjPrincipal
  | .tecProf1 | .assistAdmPrincipal => some .inspAdj
  | _ => none

/-- Source: DR 22/2001 [corpo] art. 8 n.os 2, 3 (vigor 1900-01-01). Category of transition: by the
equivalences of n.º 10, except assistentes administrativos principais in the 6.º escalão, who go to
inspector-adjunto principal; `none` = no equivalence, n.º 3 index rule (índices not in the text). -/
def transitionCat (c : OrigCat) (escalao : Nat) : Option NewCat :=
  if c = .assistAdmPrincipal ∧ escalao = 6 then some .inspAdjPrincipal else equivalent c

/-- Source: DR 22/2001 [corpo] art. 8 n.os 4–7 (vigor 1900-01-01). Escalão of transition: as a rule
the same (n.º 4); chefes de secção 1.º → 2.º and 6.º → 5.º (n.º 5); assistentes administrativos
principais 6.º → 3.º (n.º 6); categories without equivalence (incl. entry categories) by the
nearest higher index (n.º 7, `none` here). -/
def transitionEscalao (c : OrigCat) (escalao : Nat) : Option Nat :=
  match c, escalao with
  | .chefeSeccao, 1 => some 2
  | .chefeSeccao, 6 => some 5
  | .assistAdmPrincipal, 6 => some 3
  | c, e => if (equivalent c).isSome then some e else none

/-- Source: DR 22/2001 [corpo] art. 8 n.º 8 (vigor 1900-01-01). Seniority in the new category for
promotion: the time in the origin category counts where an equivalence exists; otherwise it counts
from the date the transition takes effect. -/
def seniorityStart (c : OrigCat) (startInOrigin effectDate : Date) : Date :=
  if (equivalent c).isSome then startInOrigin else effectDate

theorem chefe_seccao_escalao :
    transitionEscalao .chefeSeccao 1 = some 2 ∧ transitionEscalao .chefeSeccao 6 = some 5 ∧
    transitionEscalao .chefeSeccao 3 = some 3 := by decide

theorem assistAdmPrincipal6_special :
    transitionCat .assistAdmPrincipal 6 = some .inspAdjPrincipal ∧
    transitionEscalao .assistAdmPrincipal 6 = some 3 ∧
    transitionCat .assistAdmPrincipal 5 = some .inspAdj := by decide

/-! ## DR 22/2001 art. 13 — effect date -/

/-- Same day and month one year later. -/
def oneYearAfter (d : Date) : Date := ⟨d.y + 1, d.m, d.d⟩

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- Source: DR 22/2001 [corpo] art. 13 n.os 1, 2 (vigor 1900-01-01). Transition and inspection
supplement take effect on 2000-07-01 for those then assigned for at least one year; for the others,
from the date they complete one year in the inspection functions. -/
def effectDate (assignedSince : Date) : Date :=
  if oneYearAfter assignedSince ≤ ⟨2000, 7, 1⟩ then ⟨2000, 7, 1⟩ else oneYearAfter assignedSince

theorem effect_is_max (s : Date) :
    (⟨2000, 7, 1⟩ : Date) ≤ effectDate s ∧ oneYearAfter s ≤ effectDate s := by
  unfold effectDate
  split <;> rename_i h <;>
    simp only [date_le_iff, Date.key, oneYearAfter] at * <;> omega

/-- With art. 8 n.º 1 (assigned since 2001-01-01 at the latest, assignment continuous), the effect
date is never after 2002-01-01. -/
theorem effect_bounded_for_eligible (s : Date) (h : s ≤ ⟨2001, 1, 1⟩) :
    effectDate s ≤ ⟨2002, 1, 1⟩ := by
  unfold effectDate
  split <;> rename_i h' <;>
    simp only [date_le_iff, Date.key, oneYearAfter] at * <;> omega

/-! ## DR 2/2016 art. 4 — UCAT -/

inductive UcatMeeting | weekly | quarterly | extraordinary
  deriving DecidableEq, Repr

/-- Source: DR 2/2016 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Participants: weekly meetings with the
representatives of the entities of art. 3 n.º 1, quarterly with the entities themselves,
extraordinary with the composition adequate to the situation (judgment). -/
def ucatParticipants : UcatMeeting → String
  | .weekly => "representantes das entidades do art. 3.º n.º 1"
  | .quarterly => "entidades do art. 3.º n.º 1"
  | .extraordinary => "composição adequada à situação"

/-- Source: DR 2/2016 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Periodicity of the ordinary meetings
in months (weekly meetings: `0`, i.e. more often than monthly); extraordinary meetings have none
(held when considered necessary). -/
def ucatPeriodMonths : UcatMeeting → Option Nat
  | .weekly => some 0
  | .quarterly => some 3
  | .extraordinary => none

/-- Source: DR 2/2016 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Coordinator designated for one year. -/
def coordinatorTermYears : Nat := 1

/-- Source: DR 2/2016 [corpo] art. 4 n.º 8 (vigor 1900-01-01). Team members serve in commission for
three years. -/
def teamCommissionYears : Nat := 3

/-- Source: DR 2/2016 [corpo] art. 4 n.º 8 (vigor 1900-01-01). Remuneration: nível 39 of the TRU,
unless the member opts for the remuneration of the origin situation. -/
def teamRemuneration (nivel39 origin : Cents) (optsForOrigin : Bool) : Cents :=
  if optsForOrigin then origin else nivel39

/-! ## DRR 12/1998/A art. 10 — SAJNP committee membership -/

/-- Source: DRR 12/1998/A [anexo] art. 10 n.º 1 d) (vigor 1900-01-01). SAJNP designates a member of
the opening committee if the estimated value is ≥ 200 × índice 100. -/
def sajnpInOpeningCommittee (indice100 value : Cents) : Bool := decide (200 * indice100 ≤ value)

/-- Source: DRR 12/1998/A [anexo] art. 10 n.º 1 e) (vigor 1900-01-01). SAJNP designates a member of
the opening and analysis committees if the estimated value is ≥ 600 × índice 100. -/
def sajnpInAnalysisCommittee (indice100 value : Cents) : Bool := decide (600 * indice100 ≤ value)

theorem analysis_implies_opening (i v : Cents) (hi : 0 ≤ i) :
    sajnpInAnalysisCommittee i v = true → sajnpInOpeningCommittee i v = true := by
  simp only [sajnpInAnalysisCommittee, sajnpInOpeningCommittee, decide_eq_true_eq, Cents] at *
  omega

/-! ## DRR 15/2011/A -/

/-- Source: DRR 15/2011/A [decreto] art. 3 n.os 1, 2 (vigor 1900-01-01). Commissions of 1.º-grau
superior directors of SRE services restructured or altered are kept; all other directing and
chefia commissions of the former organic law cease. -/
def commissionKept (superior1stGrade serviceRestructured : Bool) : Bool :=
  superior1stGrade && serviceRestructured

theorem restructured_only_kept : commissionKept true false = false := rfl

/-- Source: DRR 15/2011/A [decreto] art. 5 (vigor 1900-01-01). Workers with inspection functions in
industry and geological resources: monthly risk supplement of 20 % (of `base`, which the article
does not define; exact, units 10⁻⁵ cent). -/
def riskSupplement (inspectionIndustryOrGeology : Bool) (base : Cents) : Int :=
  if inspectionIndustryOrGeology then scaled base 20000 else 0

/-- Source: DRR 15/2011/A [anexo] art. 58 n.os 1–3 (vigor 1900-01-01). Entry into the IRT inspection
careers: for inspector superior / técnico a higher course in tourism or law (unless the
intercommunicability rules apply); success in the experimental period, whose theoretical part
lasts at most three months. -/
def irtEntryOk (superiorOrTecnico : Bool) (degreeTourismOrLaw intercomunicabilidade : Bool)
    (theoryMonths : Nat) (passedExperimental : Bool) : Bool :=
  (!superiorOrTecnico || degreeTourismOrLaw || intercomunicabilidade) &&
    decide (theoryMonths ≤ 3) && passedExperimental

inductive KinLine | recta | colateral
  deriving DecidableEq, Repr

/-- Source: DRR 15/2011/A [anexo] art. 60 n.º 2 (vigor 1900-01-01). IRT staff may not inspect a body
where a relative (by blood or affinity) works — straight line any degree, collateral up to 3.º
grau (a)); where they worked less than three years ago or work in accumulation (b)); nor accept
lodging in an establishment they inspect unless the service pays (c)). -/
def irtBarred (kin : Option (KinLine × Nat)) (monthsSinceLeft : Option Nat) (accumulation : Bool)
    (lodging paidByService : Bool) : Bool :=
  let a := match kin with
    | some (.recta, _) => true
    | some (.colateral, g) => decide (g ≤ 3)
    | none => false
  let b := accumulation || (match monthsSinceLeft with | some m => decide (m < 36) | none => false)
  let c := lodging && !paidByService
  a || b || c

theorem collateral4_not_barred :
    irtBarred (some (.colateral, 4)) none false false false = false ∧
    irtBarred (some (.colateral, 3)) none false false false = true := by decide

theorem three_years_boundary :
    irtBarred none (some 35) false false false = true ∧
    irtBarred none (some 36) false false false = false := by decide

/-! ## DRR 4/2015/A art. 41 -/

/-- Source: DRR 4/2015/A [anexo] art. 41 n.º 2 (vigor 1900-01-01). Archives, documentation and
databases are transferred within ninety days of the publication (2015-02-20). -/
def archivesDeadline : Date := Date.addDays ⟨2015, 2, 20⟩ 90

theorem archives_deadline_value : archivesDeadline = ⟨2015, 5, 21⟩ := by decide

end Law.Acts.Varios.P2052
