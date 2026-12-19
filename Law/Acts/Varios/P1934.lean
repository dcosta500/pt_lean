import Law.Common

/-!
# Varios — batch 1934 (Block 1)

Acts and articles formalized:
* Portaria 77-B/2014 [corpo] art. 3 (taxa de segurança, ANA component: 1,99 € per embarked passenger) and art. 3-A
  (monthly distribution, December advance and January correction).
* Portaria 76/2014 [corpo] art. 2-A (organ procurement from PCC donors: authorization conditions, 240-minute target),
  art. 6 (living-donor transplantation: conditions, 5 years of experience), art. 8 (30 working-day decision period,
  suspension).
* Portaria 183/2015 [corpo] art. 3 (INOV Contacto: eligibility, age up to 29 inclusive), art. 6 (phases, 12-month cap,
  5 working days of rest), art. 8 (bolsa 2,76 × IAS and eligible expenses by phase), art. 12 (final report; refund of
  the whole bolsa).
* Portaria 18/2015 [corpo] art. 6 (eligible premiums), art. 9 (70 / 60 / 57 % support), art. 11 (45 + 5 working
  days), art. 13 (45 working days for payment), art. 15 (total refund cases; area and productivity reductions).
* Portaria 178-C/2016 [decreto] (natural-gas social tariff) art. 2, 4, 5, 7, 8, 10, and
  Portaria 178-B/2016 [decreto] (electricity social tariff) art. 2, 4, 5, 7. The two portarias are written in
  parallel; the shared procedure is encoded once (generic definitions cite both), and the differences (electricity
  art. 5 n.º 1 also accepts an AT income proof; art. 7 n.º 3 b) AT cross-check; art. 7 n.º 5 contracted power instead of
  consumption tier) are encoded separately.

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`). Products such as 2,76 × IAS are kept exact in
  units of 1/100 cent (no rounding: the statute does not round).
* Working days ("dias úteis"): Monday–Friday that are not holidays; holidays are an input predicate `hol` (the
  portarias do not list them). "No prazo de N dias úteis a contar de X" is the N-th working day after X, the day
  itself included in the deadline. The working-day search is bounded at 31 calendar days per step (never reached for
  any real holiday calendar).
* Portaria 77-B/2014 art. 3-A n.º 3–5: read as follows. December revenue is not distributed in January under n.º 2;
  instead, in December ANAC transfers an advance equal to November's apurado revenue (n.º 3), by the budget-execution
  deadline (input, n.º 4), and the January transfer is corrected by (actual December revenue − advance) (n.º 5). With
  this reading the two months together pay exactly the actual December + January revenue
  (`decJan_total_exact`). The text does not say what happens if the correction makes the January transfer negative
  (December revenue far below November's); the model returns the signed amount (`january_can_be_negative`). Noted,
  not a finding: a later month's offset is the evident practice and nothing in the text forbids it.
* Portaria 76/2014 art. 2-A n.º 1 and art. 6: requirements that turn on judgment (adequate training, internationally
  recognised standards, experience "comprovada") are `Bool` inputs; the requirements of art. 2 a), d)–j) that art. 2-A
  imports are one `Bool` input (art. 2 itself is outside the batch and is not restated here).
  Art. 2-A n.º 1 f) iv): the procurement must be possible "num período inferior a 240 minutos" (strict).
* Portaria 76/2014 art. 8: the 30 working-day period is extended by the working days of suspension (n.º 3); a later
  decision is still lawful "salvo motivo fundamentado" (`Bool` input).
* Portaria 183/2015 art. 3 b): age in completed years at the application date, `≤ 29`.
  Art. 12 n.º 2: the refund is "o valor integral recebido a título de bolsa de formação" — only the bolsa, not the
  other expenses of art. 8.
* Portaria 18/2015 art. 9: the three rates; a) and b) can overlap (family farmer with a collective contract). The
  text gives no order between a) and b); the first-listed reading and the most-favourable reading coincide
  (`support_rate_first_eq_max`). Art. 15 n.º 4/5: ratios compared by cross-multiplication (D/V < 1,25 ⇔ 4D < 5V),
  areas and production in integer units; "excess" is D − V (0 when D ≤ V). Reduction expressed as the area (or
  production) whose support is returned, then money = support × that / D (truncated; the statute does not round).
* Tariff portarias: art. 2 n.º 5–7 inclusion in the list of potentially eligible clients; art. 4 n.º 4 opposition
  "no prazo de 30 dias" read as calendar days from the information; art. 4 n.º 5/6 information deadline depends on
  billing periodicity; art. 5 n.º 6 "informação mais recente" prevails; art. 8 deadlines. The consumption tier (gas) and
  power ceiling (electricity) of the cited DL articles are parameters.

## Notes (not findings)
* Portaria 18/2015 art. 6 n.º 1 cites "Portaria n.º 65/2014, de 12 de março"; art. 15 n.º 5 cites the same portaria
  as "de 12 de maio". Same number; the date slip changes no rule.
* Portaria 178-B/2016 art. 7 n.º 4 reads "[...]" in the DB text; not modelled.
* Portaria 178-C/2016 art. 10 n.º 1 has a fixed 31-12-2016 deadline (spent); encoded anyway with its scope.
* Art. 15 n.º 4 has a cliff at a ratio of 1,25 (refund doubles: `area_cliff_at_125`), but no cliff at 2: the doubled
  excess equals the whole support exactly there (`area_continuous_at_2`), and the refund never exceeds the support.
  Same for productivity at 1,1 and 2.

## Findings
None.

## Left out
Portaria 183/2015 art. 6 n.º 2, 5, 7, 8 and art. 8 n.º 2 (organisational / list of programme costs, encoded only as an
enumeration); Portaria 18/2015 art. 15 n.º 1–2 (references to EU regulations); tariff art. 2 n.º 1–4, art. 4 n.º 1–2,
art. 10 n.º 2 and 4 (data flows and competences). Contents of articles outside the batch (DL 254/2012, DL 101/2011,
DL 138-A/2010, Lei 36/2013, Portaria 65/2014) are not restated; where needed they are inputs.
-/

namespace Law.Acts.Varios.P1934

open Law

/-! ## Calendar helpers -/

/-- Monday–Friday and not a holiday (`hol` is an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !hol t

/-- First working day strictly after `t` (search bounded at 31 days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Date :=
  let rec go : Nat → Nat → Date
    | 0, k => Date.addDays t k
    | fuel + 1, k => if isWorkingDay hol (Date.addDays t k) then Date.addDays t k else go fuel (k + 1)
  go 31 1

/-- The `k`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay hol (addWorkingDays hol t k)

/-- Last day of the month before month `m` of year `y`. -/
def lastDayOfPrevMonth (y m : Nat) : Date := Date.ofDays (Date.toDays ⟨y, m, 1⟩ - 1)

/-- Last day of month `m` of year `y`. -/
def lastDayOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- The month after `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- The `n`-th working day of month `m` of year `y`. -/
def nthWorkingDayOfMonth (hol : Date → Bool) (y m n : Nat) : Date :=
  addWorkingDays hol (lastDayOfPrevMonth y m) n

/-- An act on `act` meets `deadline` (deadline day included). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

def noHolidays : Date → Bool := fun _ => false

-- 2026-12-01 is a Tuesday; the 5th working day of December 2026 (no holidays) is Monday 7th.
example : nthWorkingDayOfMonth noHolidays 2026 12 5 = ⟨2026, 12, 7⟩ := by decide +kernel

/-! ## Portaria 77-B/2014 — taxa de segurança -/

/-- Source: Portaria 77-B/2014 [corpo] art. 3 (vigor 2026-11-25). Security fee, ANA component (DL 254/2012 art. 49 b)
and art. 52 n.º 2), airports of the ANA network: 1,99 € per embarked passenger, whatever the destination. -/
def anaSecurityFeePerPassenger : Cents := 199

/-- Source: Portaria 77-B/2014 [corpo] art. 3 (vigor 2026-11-25). Fee due for `passengers` embarked passengers;
`destination` is deliberately ignored ("independentemente do respetivo destino"). -/
def anaSecurityFee {Dest : Type} (_destination : Dest) (passengers : Nat) : Cents :=
  anaSecurityFeePerPassenger * passengers

theorem anaSecurityFee_destination_irrelevant {D : Type} (d₁ d₂ : D) (n : Nat) :
    anaSecurityFee d₁ n = anaSecurityFee d₂ n := rfl

/-- Source: Portaria 77-B/2014 [corpo] art. 3-A n.º 1 e 2 (vigor 2025-12-30). Revenue apurada in month `(y, m)` is
distributed within the first five working days of the following month. -/
def distributionDeadline (hol : Date → Bool) (y m : Nat) : Date :=
  let nm := nextMonth y m
  nthWorkingDayOfMonth hol nm.1 nm.2 5

/-- Source: Portaria 77-B/2014 [corpo] art. 3-A n.º 3 e 4 (vigor 2025-12-30). December: ANAC transfers an amount equal
to November's apurado revenue, by the budget-execution payment deadline (`budgetDeadline`, fixed in the DL de execução
orçamental). Returns the amount and the deadline. -/
def decemberAdvance (novRevenue : Cents) (budgetDeadline : Date) : Cents × Date :=
  (novRevenue, budgetDeadline)

/-- Source: Portaria 77-B/2014 [corpo] art. 3-A n.º 5 (vigor 2025-12-30). The transfer for the first month of the
year is corrected by (actual December revenue − amount transferred under n.º 3). -/
def januaryTransfer (janRevenue decActual decAdvance : Cents) : Cents :=
  janRevenue + (decActual - decAdvance)

/-- Under the reading in the header, the December advance plus the corrected January transfer pay exactly the actual
December and January revenue, whatever November's revenue was. -/
theorem decJan_total_exact (nov dec jan : Cents) (d : Date) :
    (decemberAdvance nov d).1 + januaryTransfer jan dec (decemberAdvance nov d).1 = dec + jan := by
  simp only [decemberAdvance, januaryTransfer]; unfold Cents at *; omega

/-- The corrected January transfer is negative whenever December fell short of November by more than January's
revenue; the text does not say how a negative transfer is handled. -/
theorem january_can_be_negative (nov dec jan : Cents) (h : jan + dec < nov) :
    januaryTransfer jan dec nov < 0 := by
  simp only [januaryTransfer]; unfold Cents at *; omega

/-! ## Portaria 76/2014 — organ procurement and transplantation -/

/-- Metropolitan regions named in art. 2-A n.º 1 a). -/
inductive Region | grandeLisboa | coimbra | porto | other
  deriving DecidableEq, Repr

structure PCCUnit where
  meetsArt2Selected : Bool       -- requirements of art. 2 a), d), e), f), g), h), i), j)
  region : Region
  hasSUP : Bool                  -- serviço de urgência polivalente
  hasCoordOffice : Bool          -- Gabinete Coordenador de Colheita e Transplantação
  coordinatorAlwaysPresent : Bool -- Coordenador Hospitalar de Doação, uninterrupted, physically present
  inemProtocol : Bool            -- protocol with INEM (e)
  pccProtocol : Bool             -- protocol f) covering i)–iii)
  procurementMinutes : Nat       -- f) iv): time within which the procurement is ensured
  viabilityProtocol : Bool       -- g)
  ipstFavourable : Bool          -- h)
  costMemoSent : Bool            -- n.º 2: memória descritiva sent to the IPST

/-- Source: Portaria 76/2014 [corpo] art. 2-A n.º 1 e 2 (vigor 2015-01-28). Conditions for authorising organ procurement
from donors after cardiocirculatory arrest; the procurement must take place in less than 240 minutes; the IPST opinion
(h)) presupposes the cost memo of n.º 2. -/
def pccAuthorizable (u : PCCUnit) : Bool :=
  u.meetsArt2Selected && u.region != .other && u.hasSUP && u.hasCoordOffice && u.coordinatorAlwaysPresent &&
  u.inemProtocol && u.pccProtocol && decide (u.procurementMinutes < 240) && u.viabilityProtocol &&
  u.costMemoSent && u.ipstFavourable

theorem pcc_240_excluded (u : PCCUnit) (h : 240 ≤ u.procurementMinutes) : pccAuthorizable u = false := by
  have : decide (u.procurementMinutes < 240) = false := by simp; omega
  simp [pccAuthorizable, this]

structure LivingDonorHospital where
  teamsCertified : Bool
  cadaverTransplantYears : Nat   -- a) experience of the certified teams with deceased-donor transplantation
  qualitySystem : Bool           -- b)
  multidisciplinaryTeam : Bool   -- c)
  verificationEntity : Bool      -- d)
  facilities : Bool              -- e)
  priorityServices : Bool        -- f)
  selectionProtocols : Bool      -- g)
  donorFollowUp : Bool           -- h)
  donorRegistry : Bool           -- i)
  adverseEventSystem : Bool      -- j)
  ipstFavourable : Bool          -- k)

/-- Source: Portaria 76/2014 [corpo] art. 6 (vigor 1900-01-01). Living-donor transplantation may be authorised only
where all requirements a)–k) hold; a) needs at least 5 years of deceased-donor transplantation experience. -/
def livingDonorAuthorizable (h : LivingDonorHospital) : Bool :=
  h.teamsCertified && decide (5 ≤ h.cadaverTransplantYears) && h.qualitySystem && h.multidisciplinaryTeam &&
  h.verificationEntity && h.facilities && h.priorityServices && h.selectionProtocols && h.donorFollowUp &&
  h.donorRegistry && h.adverseEventSystem && h.ipstFavourable

/-- Source: Portaria 76/2014 [corpo] art. 8 n.º 2 e 3 (vigor 1900-01-01). Decision deadline: 30 working days from the
application, extended by the working days during which the period was suspended (requests for clarification or local
verification by the DGS). -/
def authorizationDeadline (hol : Date → Bool) (filed : Date) (suspendedWorkingDays : Nat) : Date :=
  addWorkingDays hol filed (30 + suspendedWorkingDays)

/-- Source: Portaria 76/2014 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The authorization is given on time, unless a
reasoned ground ("motivo fundamentado") justifies the delay. -/
def authorizationTimely (hol : Date → Bool) (filed decided : Date) (suspended : Nat) (reasonedGround : Bool) : Bool :=
  onTime (authorizationDeadline hol filed suspended) decided || reasonedGround

/-! ## Portaria 183/2015 — INOV Contacto -/

structure InovApplicant where
  legallyResident : Bool
  ageAtApplication : Nat
  higherQualification : Bool
  fluentPtEn : Bool
  itSkills : Bool
  availableAbroad : Bool
  neet : Bool
  taxAndSSRegular : Bool

/-- Source: Portaria 183/2015 [corpo] art. 3 (vigor 2025-09-26). INOV Contacto eligibility; age up to 29 inclusive on
the application date. ("preferencialmente noutro idioma" is a preference, not a requirement.) -/
def inovEligible (a : InovApplicant) : Bool :=
  a.legallyResident && decide (a.ageAtApplication ≤ 29) && a.higherQualification && a.fluentPtEn && a.itSkills &&
  a.availableAbroad && a.neet && a.taxAndSSRegular

/-- Source: Portaria 183/2015 [corpo] art. 6 n.º 3 (vigor 2025-09-26). Maximum overall duration: 12 months. -/
def inovMaxMonths : Nat := 12

/-- Source: Portaria 183/2015 [corpo] art. 6 n.º 4 (vigor 2025-09-26). Rest entitlement: five working days. -/
def inovRestWorkingDays : Nat := 5

inductive Phase | first | second
  deriving DecidableEq, Repr

/-- Source: Portaria 183/2015 [corpo] art. 6 n.º 1, 3 e 6 (vigor 2025-09-26). An internship plan is valid when phase 1
(Portugal) precedes phase 2 (abroad) — phase 1 may be reduced to the course alone for multinationals without physical
structure in Portugal — and the total is at most 12 months. -/
def inovPlanValid (phase1Months phase2Months : Nat) (courseDone : Bool) : Bool :=
  courseDone && decide (phase1Months + phase2Months ≤ inovMaxMonths)

inductive InovExpense
  | bolsa | mealAllowance | workAccidentInsurance
  | housing | travel | personalAccidentInsurance | healthInsurance
  deriving DecidableEq, Repr

/-- Source: Portaria 183/2015 [corpo] art. 8 n.º 1 (vigor 2025-09-26). Expenses supported per intern by phase:
phase 1 a) i)–iii); phase 2 adds b) i)–iv). -/
def inovExpenseEligible : Phase → InovExpense → Bool
  | .first, .bolsa | .first, .mealAllowance | .first, .workAccidentInsurance => true
  | .first, _ => false
  | .second, _ => true

/-- Source: Portaria 183/2015 [corpo] art. 8 n.º 1 a) i) (vigor 2025-09-26). Monthly bolsa = 2,76 × IAS, exact, in
units of 1/100 cent. -/
def inovMonthlyBolsa (ias : Cents) : Int := 276 * ias

/-- Phase 2 expenses include every phase-1 expense ("para além das despesas previstas na alínea anterior"). -/
theorem inov_phase2_superset (e : InovExpense) :
    inovExpenseEligible .first e = true → inovExpenseEligible .second e = true := by
  cases e <;> simp [inovExpenseEligible]

/-- Source: Portaria 183/2015 [corpo] art. 12 (vigor 2025-09-26). Outcome of the final report: delivered by the end of
phase 2 ⇒ certificate; otherwise, without justified motive, no certificate and refund of the whole bolsa received
(`bolsaReceived`, only the bolsa). Returns (certificate?, refund). -/
def inovReportOutcome (bolsaReceived : Int) (end2 : Date) (delivery : Option Date) (justified : Bool) :
    Bool × Int :=
  match delivery with
  | some d => if d ≤ end2 then (true, 0) else if justified then (false, 0) else (false, bolsaReceived)
  | none => if justified then (false, 0) else (false, bolsaReceived)

/-! ## Portaria 18/2015 — agricultural insurance support -/

/-- Covered risks of art. 6 n.º 1 a). -/
inductive InsuredRisk | climatic | animalOrPlantDisease | pest | environmentalAccident | dir2000_29Measure | other
  deriving DecidableEq, Repr

structure InsuranceContract where
  risk : InsuredRisk
  minLossThreshold : Rate        -- minimum indemnifiable loss, % of average annual production (milli-percent)
  allPlotsOfCrop : Bool          -- c)
  doubleFunded : Bool            -- n.º 2 a)
  wineGrapes : Bool              -- n.º 2 b)

/-- Source: Portaria 18/2015 [corpo] art. 6 n.º 1 e 2 (vigor 2021-10-08). Premium eligibility: a listed risk, a minimum
indemnifiable loss above 20 % of average annual production, all plots of the crop in the unit, and not excluded by
n.º 2 (double funding, wine grapes). Taxes and policy costs (n.º 3) are never eligible. -/
def premiumEligible (c : InsuranceContract) : Bool :=
  c.risk != .other && decide (c.minLossThreshold > 20000) && c.allPlotsOfCrop && !c.doubleFunded && !c.wineGrapes

structure SupportCase where
  familyFarmStatus : Bool        -- a) valid Estatuto da Agricultura Familiar
  collective : Bool              -- b) seguro coletivo
  insuredPreviousYear : Bool     -- b) individual contract, adhered in the previous year
  youngFarmerFirstInstall : Bool -- b) young farmer, year of first installation (PDR2020)

/-- Source: Portaria 18/2015 [corpo] art. 9 n.º 1 (vigor 2021-10-08). Support rate as a share of the premium:
a) 70 %, b) 60 %, c) 57 % otherwise (first-listed reading). -/
def supportRate (s : SupportCase) : Rate :=
  if s.familyFarmStatus then 70000
  else if s.collective || s.insuredPreviousYear || s.youngFarmerFirstInstall then 60000
  else 57000

/-- Most-favourable reading: the highest rate among those whose alínea applies. -/
def supportRateMax (s : SupportCase) : Rate :=
  let a : Rate := if s.familyFarmStatus then 70000 else 0
  let b : Rate := if s.collective || s.insuredPreviousYear || s.youngFarmerFirstInstall then 60000 else 0
  let c : Rate := if !s.familyFarmStatus && !(s.collective || s.insuredPreviousYear || s.youngFarmerFirstInstall)
    then 57000 else 0
  max a (max b c)

/-- The overlap of a) and b) is harmless: both readings give the same rate in every case. -/
theorem support_rate_first_eq_max (s : SupportCase) : supportRate s = supportRateMax s := by
  cases h1 : s.familyFarmStatus <;> cases h2 : s.collective <;> cases h3 : s.insuredPreviousYear <;>
    cases h4 : s.youngFarmerFirstInstall <;> simp [supportRate, supportRateMax, h1, h2, h3, h4] <;> decide

/-- Source: Portaria 18/2015 [corpo] art. 9 n.º 1 e 2 (vigor 2021-10-08). Support for a premium (exact, units of
10⁻⁵ cent); only one contract per plot and crop is supported (`otherContractSupported` excludes it). -/
def supportAmount (s : SupportCase) (premium : Cents) (otherContractSupported : Bool) : Int :=
  if otherContractSupported then 0 else scaled premium (supportRate s)

/-- Source: Portaria 18/2015 [corpo] art. 11 n.º 1 e 2 (vigor 1900-01-01). IFAP decides within 45 working days of the
application and notifies insurer and policyholder within 5 working days of the decision. -/
def decisionDeadline (hol : Date → Bool) (applied : Date) : Date := addWorkingDays hol applied 45

/-- Source: Portaria 18/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Notification deadline. -/
def notificationDeadline (hol : Date → Bool) (decided : Date) : Date := addWorkingDays hol decided 5

/-- Source: Portaria 18/2015 [corpo] art. 13 (vigor 1900-01-01). Payment by bank transfer within 45 working days of the
payment request. -/
def paymentDeadline (hol : Date → Bool) (requested : Date) : Date := addWorkingDays hol requested 45

/-- Source: Portaria 18/2015 [corpo] art. 15 n.º 3 (vigor 2021-10-08). Total refund when eligibility criteria fail,
the policy is not kept for its term, or art. 6 n.º 1–2 is breached. -/
def totalRefund (eligibilityBreached policyNotKept art6Breached : Bool) : Bool :=
  eligibilityBreached || policyNotKept || art6Breached

/-- Source: Portaria 18/2015 [corpo] art. 15 n.º 4 (vigor 2021-10-08). Area (in the same units as `declared`) whose
support is refunded: ratio declared/verified < 1,25 → the excess; 1,25 ≤ ratio < 2 → twice the excess; ratio ≥ 2 →
the whole declared area. -/
def refundArea (declared verified : Nat) : Nat :=
  if 4 * declared < 5 * verified then declared - verified
  else if declared < 2 * verified then 2 * (declared - verified)
  else declared

/-- Source: Portaria 18/2015 [corpo] art. 15 n.º 5 (vigor 2021-10-08). Production whose support is refunded:
ratio < 1,1 → the excess; 1,1 ≤ ratio < 2 → twice the excess; ratio ≥ 2 → the whole support. -/
def refundProduction (declared verified : Nat) : Nat :=
  if 10 * declared < 11 * verified then declared - verified
  else if declared < 2 * verified then 2 * (declared - verified)
  else declared

/-- Source: Portaria 18/2015 [corpo] art. 15 n.º 4 (vigor 2021-10-08). Refund in money: the support corresponding to
`refundArea`, i.e. support × refundArea / declared (truncated). -/
def areaRefundAmount (support : Nat) (declared verified : Nat) : Nat :=
  support * refundArea declared verified / declared

theorem refundArea_le_declared (d v : Nat) : refundArea d v ≤ d := by
  unfold refundArea; split <;> (try split) <;> omega

theorem refundProduction_le_declared (d v : Nat) : refundProduction d v ≤ d := by
  unfold refundProduction; split <;> (try split) <;> omega

/-- More declared area never lowers the refund. -/
theorem refundArea_mono (v d₁ d₂ : Nat) (h : d₁ ≤ d₂) : refundArea d₁ v ≤ refundArea d₂ v := by
  unfold refundArea; split <;> split <;> (try split) <;> (try split) <;> omega

/-- Cliff at 1,25: going from just below to exactly 1,25 doubles the refund (example: verified 4, declared 5). -/
theorem area_cliff_at_125 : refundArea 499 400 = 99 ∧ refundArea 500 400 = 200 := by decide

/-- No cliff at 2: at ratio exactly 2 the doubled excess already equals the whole declared area. -/
theorem area_continuous_at_2 (v : Nat) : 2 * ((2 * v) - v) = refundArea (2 * v) v := by
  unfold refundArea; split <;> (try split) <;> omega

/-! ## Portarias 178-C/2016 (gas) and 178-B/2016 (electricity) — social tariff -/

/-- Source: Portaria 178-C/2016 [decreto] art. 2 n.º 5, 6 e 7 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 2 n.º 5, 6 e 7 (vigor 2021-03-01).
A client enters the list of potentially eligible clients sent to the DGEG when the data of n.º 2 are complete and
the client has not opposed the processing, or, in either case, upon the client's request to the supplier. -/
def inPotentialList (dataComplete opposed requested : Bool) : Bool :=
  requested || (dataComplete && !opposed)

/-- Source: Portaria 178-C/2016 [decreto] art. 2 n.º 8 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 2 n.º 8 (vigor 2021-03-01).
After a request under n.º 5 or 7 the supplier sends the information to the ORD within five working days; the ORD
passes it to the OLMC in the following monthly cycle. -/
def requestForwardDeadline (hol : Date → Bool) (request : Date) : Date := addWorkingDays hol request 5

theorem missing_data_needs_request (opposed : Bool) : inPotentialList false opposed false = false := by
  cases opposed <;> rfl

inductive Billing | monthly | bimonthly | other
  deriving DecidableEq, Repr

/-- Source: Portaria 178-C/2016 [decreto] art. 4 n.º 3 e 4 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 4 n.º 3 e 4 (vigor 2021-03-01).
The discount is applied (by the ORD on the access tariff and by the supplier in the next billing cycle) unless the ORD
finds an irregularity or the client opposed within 30 days of being informed (n.º 4, n.º 7: discount withdrawn). -/
def discountApplies (irregularity : Bool) (informed : Date) (opposition : Option Date) : Bool :=
  !irregularity &&
    match opposition with
    | some o => !onTime (Date.addDays informed 30) o
    | none => true

/-- Source: Portaria 178-C/2016 [decreto] art. 4 n.º 5 e 6 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 4 n.º 5 e 6 (vigor 2021-03-01).
Deadline for informing the beneficiary: the billing cycle right after the DGEG communication (`nextCycle`) for
monthly or bimonthly billing; otherwise the end of the month after the communication. -/
def informDeadline (billing : Billing) (communication nextCycle : Date) : Date :=
  match billing with
  | .monthly | .bimonthly => nextCycle
  | .other => let nm := nextMonth communication.y communication.m; lastDayOfMonth nm.1 nm.2

/-- Source: Portaria 178-C/2016 [decreto] art. 4 n.º 9 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 4 n.º 9 (vigor 2021-03-01).
A client withdrawing an opposition: the supplier sends it to the ORD within five working days. -/
def withdrawalForwardDeadline (hol : Date → Bool) (withdrawal : Date) : Date := addWorkingDays hol withdrawal 5

/-- Source: Portaria 178-C/2016 [decreto] art. 5 n.º 2, 3 e 4 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 5 n.º 2, 3 e 4 (vigor 2021-03-01).
Request route: proof delivered to the supplier, address on the proof equals the supply-point address, conditions
confirmed (via the ORD) ⇒ discount applied. -/
def requestGranted (proofDelivered addressMatches conditionsConfirmed : Bool) : Bool :=
  proofDelivered && addressMatches && conditionsConfirmed

/-- Source: Portaria 178-C/2016 [decreto] art. 5 n.º 6 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 5 n.º 6 (vigor 2021-03-01).
Conflict between the last DGEG list and the proof: the most recent information prevails (ties: the proof, read as
the later-submitted document). -/
def prevailingStatus (listDate : Date) (listEligible : Bool) (proofDate : Date) (proofEligible : Bool) : Bool :=
  if listDate > proofDate then listEligible else proofEligible

/-- Source: Portaria 178-C/2016 [decreto] art. 5 n.º 7 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 5 n.º 7 (vigor 2021-03-01).
Declaration for family-allowance beneficiaries paid outside the social-security system: issued within at most five
working days of the request. -/
def declarationDeadline (hol : Date → Bool) (asked : Date) : Date := addWorkingDays hol asked 5

/-- Source: Portaria 178-C/2016 [decreto] art. 5 n.º 8 e 9 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 5 n.º 8 e 9 (vigor 2021-03-01).
Benefit of such a client is kept until the following year's revalidation, whatever the automatic runs say, if the
situation did not change; a change requires a new declaration. -/
def keptUntilRevalidation (situationChanged newDeclaration : Bool) (_automaticResult : Bool) : Bool :=
  if situationChanged then newDeclaration else true

/-- Source: Portaria 178-C/2016 [decreto] art. 5 n.º 1 (vigor 2021-02-01). Gas: the proof that may be requested is the
social-security proof of receiving one of the listed benefits. -/
def gasProofAccepted (ssBenefitProof _incomeProof : Bool) : Bool := ssBenefitProof

/-- Source: Portaria 178-B/2016 [decreto] art. 5 n.º 1 (vigor 2021-03-01). Electricity: the social-security proof, or
an AT proof of total annual income not above the maximum annual income. -/
def elecProofAccepted (ssBenefitProof incomeProof : Bool) : Bool := ssBenefitProof || incomeProof

/-- Difference between the two portarias: an income-only proof opens the request route for electricity, not gas. -/
theorem income_proof_elec_not_gas :
    elecProofAccepted false true = true ∧ gasProofAccepted false true = false := by decide

/-- Source: Portaria 178-C/2016 [decreto] art. 7 n.º 1 e 2 (vigor 2021-02-01).
Source: Portaria 178-B/2016 [decreto] art. 7 n.º 1 e 2 (vigor 2021-03-01).
Annual update in September; the process manager (GPMC) sends the data by 5 September of each year. -/
def annualDataDeadline (y : Nat) : Date := ⟨y, 9, 5⟩

/-- Source: Portaria 178-C/2016 [decreto] art. 7 n.º 5 (vigor 2021-02-01). Gas: immediate cessation when consumption
exceeds the consumption tier of DL 101/2011 art. 5 n.º 1 d) (`tierLimit`, a parameter). -/
def gasTariffCeases (consumption tierLimit : Nat) : Bool := decide (consumption > tierLimit)

/-- Source: Portaria 178-B/2016 [decreto] art. 7 n.º 5 (vigor 2021-03-01). Electricity: immediate cessation when the
contracted power is raised above the ceiling of DL 138-A/2010 art. 5 n.º 1 c) (`powerCeiling`, a parameter). -/
def elecTariffCeases (contractedPower powerCeiling : Nat) : Bool := decide (contractedPower > powerCeiling)

/-- Source: Portaria 178-B/2016 [decreto] art. 7 n.º 3 (vigor 2021-03-01). Monthly update: the DGEG always sends the
data to the II, and to the AT only when the beneficiary reported losing eligibility, the eligibility conditions
changed, or a new contract has a new NIF and/or a new CPE. Returns (send to II, send to AT). -/
def elecMonthlyRecipients (reportedLoss conditionsChanged newNifOrCpe : Bool) : Bool × Bool :=
  (true, reportedLoss || conditionsChanged || newNifOrCpe)

/-- Source: Portaria 178-C/2016 [decreto] art. 7 n.º 3 (vigor 2021-02-01). Gas monthly update: data to the II only. -/
def gasMonthlyRecipients : Bool × Bool := (true, false)

/-- Source: Portaria 178-C/2016 [decreto] art. 8 a) (vigor 2021-02-01). The ORD sends the data to the OLMC by the last
day of the month before the update month `(y, m)`. -/
def ordToOlmcDeadline (y m : Nat) : Date := lastDayOfPrevMonth y m

/-- Source: Portaria 178-C/2016 [decreto] art. 8 b) (vigor 2021-02-01). The OLMC sends the information to the DGEG by the
5th day of each month. -/
def olmcToDgegDeadline (y m : Nat) : Date := ⟨y, m, 5⟩

/-- Source: Portaria 178-C/2016 [decreto] art. 8 c) (vigor 2021-02-01). The OLMC makes the DGEG's reply available to the
ORDs within two working days of the DGEG's sending. -/
def olmcToOrdDeadline (hol : Date → Bool) (dgegSent : Date) : Date := addWorkingDays hol dgegSent 2

/-- The ORD's deadline always precedes the OLMC's in the same update month (for months 2–12, and January via the
previous year's December). -/
theorem ord_before_olmc : ordToOlmcDeadline 2027 1 < olmcToDgegDeadline 2027 1 ∧
    ordToOlmcDeadline 2027 3 < olmcToDgegDeadline 2027 3 := by decide

/-- Source: Portaria 178-C/2016 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Suppliers had to inform clients with
low-pressure contracts and annual consumption up to 500 m³ by 31 December 2016 (spent deadline). -/
def mustInformByEnd2016 (lowPressure : Bool) (annualM3 : Nat) : Option Date :=
  if lowPressure && decide (annualM3 ≤ 500) then some ⟨2016, 12, 31⟩ else none

/-- Source: Portaria 178-C/2016 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The address given by the social-security
institutions is presumed to be the beneficiary's permanent home (rebuttal is an input). -/
def presumedPermanentHome (ssAddress supplyAddress : String) (rebutted : Bool) : Bool :=
  ssAddress == supplyAddress && !rebutted

end Law.Acts.Varios.P1934
