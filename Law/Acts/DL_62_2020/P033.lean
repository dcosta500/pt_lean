import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 62/2020 (national gas system): registo prévio of renewable gas production (art. 70), private-use and
  filling-station licences (arts. 77, 78), record keeping (art. 85), network plans PDIRG / PDIRD (arts. 87, 89),
  security of supply and safety reserves (arts. 91-102, 102-G), unbundling and certification of operators
  (arts. 122, 125, 126, 128)

## Articles formalized
70, 77, 78, 85, 87, 89, 91, 92, 93, 94, 96, 97, 98, 99, 100, 101, 102, 102-G, 122, 125, 126, 128.
Nothing is triaged.

## Modelling choices and readings
* Days are `Date.toDays` numbers. Periods "de N dias" whose counting regime the article does not fix are counted
  through a `Regime` parameter (`end s n` = last day of an `n`-day period triggered on day `s`); `calendar`
  (s + n) and `cpa` (`Law.Prazos.cpaEnd`, business days with transfer of the end) are provided. "10 dias úteis"
  (art. 70 n.º 1 c) i)) is counted in business days of the national calendar (`Law.Prazos.addC`).
* Months and years use `Law.Prazos.addMonths` (corresponding day, clamped to the end of the month);
  `monthIndex_addMonths` makes month offsets additive for the bounds.
* Art. 70 n.º 3: the 30 days run from the presentation of the request (n.º 1 a) says the receipt "corresponde à
  apresentação do pedido"). n.º 6: the two years run from the registration (the text gives no trigger).
  n.º 7: at most two one-year extensions, only when the delay is not imputable to, and not avoidable by, the
  holder.
* Art. 70 n.º 2 a): the caução is 10 % of the reserved capacity (MWh/year) times a unit value (cents/MWh, fixed
  by despacho, so a parameter); kept exact in units of 10⁻⁵ cent (`scaled`), as no rounding is given.
* Arts. 87 / 89: the schedule is the latest compliant one (each step taken on its last day). The AR has no
  deadline (parameter `arDays`); art. 87/89 n.º 9 gives no trigger for the minister's 15 days, read as running
  from the DGEG's sending (n.º 8). "No dia seguinte ... inicia-se o prazo de 30 dias" (n.º 3) is the ordinary
  exclusion of the trigger day.
* Art. 87 n.º 1: the annual case "previsto no n.º 3 do artigo anterior" is a `Bool` input (art. 86 is not in
  this batch and is not described here).
* The fixed dates for an act (arts. 87 n.º 1, 89 n.º 1, 93 n.º 1 and 4, 96 n.º 8, 102 n.º 1 c) and
  102-G n.º 2) pass from a Sunday or holiday to the next working day (`passaFim`; DL 47344/1966
  [anexo] arts. 279 e) and 296); municipal holidays are not in the calendar. The periods in days,
  months and years are not moved.
* Art. 91 n.º 2: "antes de 30 de setembro" is strict. Arts. 92 n.º 3 and 94 n.º 4 (four-yearly update) share
  one definition; earlier updates (circumstances, Commission request) are allowed.
* Art. 98 n.º 1: the 20 % condition is on the a)/b) clients of Reg. (UE) 2017/1938 taken together; if it fails,
  none of them is protected (literal reading). Consumptions are whole units (e.g. MWh).
* Art. 97 n.º 2: the reserve held must cover `days` times the average daily consumption of the base
  (protected + non-interruptible), compared exactly as `held × nDays ≥ days × consumption`.
* Arts. 122 / 125: shareholdings are milli-percent (`Rate`); the 25 % caps are "mais de 25 %" (strict).
* Arts. 126 / 128: the Commission's deadline under art. 126 is set by Reg. (CE) 715/2009 and is a parameter.
* Facts left to judgment (technical conditions, "motivos não imputáveis", "circunstâncias excecionais",
  capacity of the applicant) are `Bool` inputs.

## Notes (not findings)
* Art. 70 n.º 3 c) lets the request be refused for non-payment of the caução, but n.º 1 e) issues the caução
  guide only "em caso de deferimento": that ground presupposes an approval already given. It reads as a
  drafting slip (the ground acts as a revocation) and changes no computable rule here.
* Arts. 87 / 89 n.º 11: refusal requires the final proposal both to miss the mandated changes "e" to miss the
  necessary investments; `refusal_readings_differ` shows the conjunctive and disjunctive readings differ. Since
  n.º 10 leaves the approval decision to the minister anyway, this is noted, not claimed.
* Art. 98 n.º 1 has a cliff (`protected_cliff`): one more unit of a)/b) consumption above 20 % removes all of it
  from the base. This mirrors the condition as written.
* With calendar counting and the AR answering on the day it receives it, a PDIRG submitted on 31 March is decided
  at the latest on 10 November (`pdirg_2027_latest`); the full government-side chain is 224 days plus the AR.

## Findings
None.

## Left out
Art. 70 n.º 1 b), n.º 9, n.º 10 (platform, procedure), art. 77 n.º 2, 3, 9, art. 85 n.º 3, 4, 6, arts. 87 / 89
n.º 4-6, 12 (content of opinions, ERSE monitoring), art. 93 n.º 2-3 (report content), art. 96 n.º 2-4, 6-7,
art. 101 n.º 1, 3, art. 122 n.º 6, 8-12 and art. 125 n.º 2, 3 f)-g), art. 126 n.º 1-5, 7, 9-12, art. 128
n.º 2-3, 5, 8, 10-11 (competences, content, publication). Art. 77 n.º 4 refers duration and extinction to arts.
41 and 43, not read here.
-/

open Law

namespace Law.Acts.DL_62_2020.P033

/-! ## Calendar helpers -/

/-- End day of an `n`-day period triggered on day `s`. -/
abbrev Regime := Nat → Nat → Nat

/-- Continuous calendar counting (trigger day excluded). -/
def calendar : Regime := fun s n => s + n

/-- CPA counting (DL 4/2015 art. 87, national calendar), from `Law.Prazos`. -/
def cpa : Regime := Law.Prazos.cpaEnd Law.Prazos.pt false

def monthIndex (t : Date) : Nat := t.y * 12 + (t.m - 1)

theorem monthIndex_addMonths (t : Date) (h : 1 ≤ t.m) (k : Nat) :
    monthIndex (Law.Prazos.addMonths t k) = monthIndex t + k := by
  simp only [monthIndex, Law.Prazos.addMonths]; omega

theorem addMonths_m_pos (t : Date) (k : Nat) : 1 ≤ (Law.Prazos.addMonths t k).m := by
  simp only [Law.Prazos.addMonths]; omega

/-- The day-15 deadline of the month following reference month `(y, m)`. -/
def fifteenthOfNextMonth (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩

/-! ## Art. 70: registo prévio of renewable-gas production -/

/-- Source: DL 62/2020 [decreto] art. 70 n.º 1 c) i) (vigor 2025-05-22). The registration fee must be paid within 10 business days of receiving the collection notice (day number returned). -/
def feePaymentDeadline (noticeReceived : Nat) : Nat :=
  Law.Prazos.addC Law.Prazos.pt.biz noticeReceived 10

/-- Source: DL 62/2020 [decreto] art. 70 n.º 2 a) (vigor 2025-05-22). Caução = 10 % of the capacity reserved (MWh/year) times the unit value (cents/MWh), exact in 10⁻⁵ cent. Due only when the registration was approved and the project injects into the network (n.º 1 e)). -/
def caucao (approved injectsIntoNetwork : Bool) (reservedMWhPerYear : Nat) (unitCentsPerMWh : Cents) : Int :=
  if approved && injectsIntoNetwork then scaled ((reservedMWhPerYear : Int) * unitCentsPerMWh) 10000 else 0

/-- Source: DL 62/2020 [decreto] art. 70 n.º 2 b) (vigor 2025-05-22). The caução is returned at most five days after the averbamento of start of operation. -/
def caucaoRefundDeadline (R : Regime) (startAverbamento : Nat) : Nat := R startAverbamento 5

/-- The grounds of art. 70 n.º 3 a)-c). -/
structure RefusalGrounds where
  legalRequirementsUnmet : Bool
  noTechnicalConditions : Bool
  annexVIElementsMissingOrCaucaoUnpaid : Bool
  deriving DecidableEq, Repr

def RefusalGrounds.any (g : RefusalGrounds) : Bool :=
  g.legalRequirementsUnmet || g.noTechnicalConditions || g.annexVIElementsMissingOrCaucaoUnpaid

/-- Source: DL 62/2020 [decreto] art. 70 n.º 3 (vigor 2025-05-22). The request may be refused within 30 days of its presentation, on one of the grounds a)-c). -/
def mayRefuse (R : Regime) (presented today : Nat) (g : RefusalGrounds) : Bool :=
  g.any && decide (today ≤ R presented 30)

/-- Source: DL 62/2020 [decreto] art. 70 n.º 4 (vigor 2025-05-22). Once the 30 days have run without refusal, the producer starts the installation procedures. -/
def mayStartInstallation (R : Regime) (presented today : Nat) (refused : Bool) : Bool :=
  !refused && decide (R presented 30 < today)

/-- Source: DL 62/2020 [decreto] art. 70 n.º 5 c) (vigor 2025-05-22). A change of ownership can be entered only after the averbamento of start of operation, and after paying the fee (n.º 5). -/
def mayRegisterOwnershipChange (startOfOperationRegistered feePaid : Bool) : Bool :=
  startOfOperationRegistered && feePaid

/-- Source: DL 62/2020 [decreto] art. 70 n.º 6, n.º 7 (vigor 2025-05-22). Lapse date: two years from registration, extended by one year per extension granted, at most two, and only for delays not imputable to and not avoidable by the holder. -/
def lapseDate (registered : Date) (extensionsGranted : Nat) (notImputableNorAvoidable : Bool) : Date :=
  let k := if notImputableNorAvoidable then min extensionsGranted 2 else 0
  Law.Prazos.addMonths registered (12 * (2 + k))

/-- Source: DL 62/2020 [decreto] art. 70 n.º 6 (vigor 2025-05-22). The registration lapses when operation has not started by the lapse date. -/
def registrationLapses (registered : Date) (ext : Nat) (ok : Bool) (operationStarted : Option Date) (today : Date) : Bool :=
  match operationStarted with
  | some d => decide (lapseDate registered ext ok < d)
  | none => decide (lapseDate registered ext ok < today)

/-- Source: DL 62/2020 [decreto] art. 70 n.º 8 (vigor 2025-05-22). Cancellation, after a prior hearing, on supervening lack of technical conditions, renunciation, or non-compliant activity. -/
def mayCancel (heard noTechnicalConditions renounced nonCompliant : Bool) : Bool :=
  heard && (noTechnicalConditions || renounced || nonCompliant)

/-- Refusal (n.º 3) and the start of installation (n.º 4) never coincide, under any counting regime. -/
theorem refuse_start_exclusive (R : Regime) (p t : Nat) (g : RefusalGrounds) (refused : Bool) :
    ¬ (mayRefuse R p t g = true ∧ mayStartInstallation R p t refused = true) := by
  simp [mayRefuse, mayStartInstallation]; intros; omega

/-- n.º 7 caps the time to start operating at four years from registration. -/
theorem lapse_le_four_years (r : Date) (h : 1 ≤ r.m) (k : Nat) (ok : Bool) :
    monthIndex (lapseDate r k ok) ≤ monthIndex r + 48 := by
  unfold lapseDate
  rw [monthIndex_addMonths _ h]
  split <;> omega

/-- Without non-imputable reasons, extensions have no effect: two years. -/
theorem lapse_no_reason (r : Date) (h : 1 ≤ r.m) (k : Nat) :
    monthIndex (lapseDate r k false) = monthIndex r + 24 := by
  unfold lapseDate; rw [monthIndex_addMonths _ h]; simp

/-! ## Art. 77: licences for private use of gas -/

/-- Source: DL 62/2020 [decreto] art. 77 n.º 1 (vigor 1900-01-01). A private-use licence may be granted to an entity with a particular interest when the site is outside concession areas / public-service poles, or the concessionaire does not guarantee the connection. -/
def privateUseEligible (particularInterest outsideConcessionAreas concessionaireDoesNotConnect : Bool) : Bool :=
  particularInterest && (outsideConcessionAreas || concessionaireDoesNotConnect)

/-- Source: DL 62/2020 [decreto] art. 77 n.º 5 (vigor 1900-01-01). A private network fed by a UAG must connect to the distribution network once that network reaches its area. -/
def mustConnectToDistribution (fedByUAG distributionReachesArea : Bool) : Bool :=
  fedByUAG && distributionReachesArea

/-- Source: DL 62/2020 [decreto] art. 77 n.º 7, n.º 8 (vigor 1900-01-01). Removal of installations on public-domain land within six months of extinction, unless they are transferred to a concessionaire or local distribution licensee. `none` = no removal duty. -/
def removalDeadline (extinction : Date) (onPublicDomain transferredToConcessionaire : Bool) : Option Date :=
  if onPublicDomain && !transferredToConcessionaire then some (Law.Prazos.addMonths extinction 6) else none

/-- Source: DL 62/2020 [decreto] art. 77 n.º 6 (vigor 1900-01-01). Installations do not revert to the State on extinction of the licence, whatever its cause. -/
def revertsToState (_cause : Nat) : Bool := false

/-! ## Art. 78: filling stations -/

/-- Source: DL 62/2020 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Application admissible: technical and financial capacity, land title, municipal (and, where needed, other) authorisation, and civil liability insurance. -/
def fillingStationApplicationComplete (capacity landTitle municipalAuth otherAuthNeeded otherAuth insurance : Bool) : Bool :=
  capacity && landTitle && municipalAuth && (!otherAuthNeeded || otherAuth) && insurance

/-- Source: DL 62/2020 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Expiry: 10 years from grant plus 5 years per extension requested by the holder. -/
def fillingStationExpiry (granted : Date) (extensions : Nat) : Date :=
  Law.Prazos.addMonths granted (120 + 60 * extensions)

theorem fillingStation_expiry_months (g : Date) (h : 1 ≤ g.m) (k : Nat) :
    monthIndex (fillingStationExpiry g k) = monthIndex g + 120 + 60 * k := by
  unfold fillingStationExpiry; rw [monthIndex_addMonths _ h]; omega

/-! ## Art. 85: record keeping -/

/-- Source: DL 62/2020 [decreto] art. 85 n.º 2, n.º 5 (vigor 1900-01-01). Records must be kept at least five years; for gas derivatives contracts only once the Commission guidelines are approved. -/
def recordKeepingCompliant (isDerivative guidelinesApproved : Bool) (transaction keptUntil : Date) : Bool :=
  if isDerivative && !guidelinesApproved then true
  else decide (Law.Prazos.addMonths transaction 60 ≤ keptUntil)

/-! ## Arts. 87, 89: PDIRG and PDIRD -/

/-- Source: DL 62/2020 [decreto] art. 87 n.º 1 (vigor 1900-01-01). PDIRG proposal due by the end of Q1 of each odd year, or of each year in the annual case. -/
def pdirgDue (y : Nat) (annualCase : Bool) : Option Date :=
  if annualCase || y % 2 == 1 then some (Law.Prazos.passaFim ⟨y, 3, 31⟩) else none

/-- Source: DL 62/2020 [decreto] art. 89 n.º 1 (vigor 1900-01-01). PDIRD proposals due by the end of April of each even year. -/
def pdirdDue (y : Nat) : Option Date :=
  if y % 2 == 0 then some (Law.Prazos.passaFim ⟨y, 4, 30⟩) else none

/-- Source: DL 62/2020 [decreto] art. 87 n.º 2, 3, 7, 8, 9, 10 (vigor 1900-01-01). Latest compliant decision day for the PDIRG: 22 days to open the consultation, 30 of consultation, 22 for the report, 30 for opinions, 60 for the final proposal, 15 for DGEG, 15 for the minister, the AR time, 30 to decide. -/
def latestDecision (R : Regime) (receipt arDays : Nat) : Nat :=
  let l := R receipt 22
  let e := R l 30
  let s := R e 22
  let o := R s 30
  let f := R o 60
  let g := R f 15
  let h := R g 15
  R (h + arDays) 30

/-- Source: DL 62/2020 [decreto] art. 89 n.º 2, 3, 7, 8, 9, 10 (vigor 1900-01-01). The PDIRD procedure has the same sequence of periods as the PDIRG. -/
def latestDecisionPDIRD (R : Regime) (receipt arDays : Nat) : Nat := latestDecision R receipt arDays

/-- Source: DL 62/2020 [decreto] art. 87 n.º 11, art. 89 n.º 11 (vigor 1900-01-01). The minister may refuse when the final proposal does not include the mandated changes and does not provide the necessary investments (conjunctive, as written). -/
def mayRefusePlan (omitsMandatedChanges omitsNecessaryInvestment : Bool) : Bool :=
  omitsMandatedChanges && omitsNecessaryInvestment

/-- The disjunctive alternative reading of n.º 11. -/
def mayRefusePlanDisjunctive (a b : Bool) : Bool := a || b

theorem refusal_readings_differ :
    mayRefusePlan true false = false ∧ mayRefusePlanDisjunctive true false = true := by decide

theorem latestDecision_calendar (r a : Nat) : latestDecision calendar r a = r + 224 + a := by
  simp only [latestDecision, calendar]; omega

/-- Under any regime that does not shorten periods, the chain takes at least 224 days plus the AR. -/
theorem latestDecision_ge (R : Regime) (hR : ∀ s n, s + n ≤ R s n) (r a : Nat) :
    r + 224 + a ≤ latestDecision R r a := by
  simp only [latestDecision]
  have := hR r 22
  have := hR (R r 22) 30
  have := hR (R (R r 22) 30) 22
  have := hR (R (R (R r 22) 30) 22) 30
  have := hR (R (R (R (R r 22) 30) 22) 30) 60
  have := hR (R (R (R (R (R r 22) 30) 22) 30) 60) 15
  have := hR (R (R (R (R (R (R r 22) 30) 22) 30) 60) 15) 15
  have := hR (R (R (R (R (R (R (R r 22) 30) 22) 30) 60) 15) 15 + a) 30
  omega

theorem pdirg_2027_latest :
    Date.ofDays (latestDecision calendar (Date.toDays ⟨2027, 3, 31⟩) 0) = ⟨2027, 11, 10⟩ := by decide

/-- Outside the annual case, PDIRG and PDIRD submissions never fall in the same year. -/
theorem pdirg_pdird_alternate (y : Nat) :
    ¬ ((pdirgDue y false).isSome ∧ (pdirdDue y).isSome) := by
  simp [pdirgDue, pdirdDue]

/-! ## Arts. 91-94: risk assessment, plans, monitoring report -/

/-- Source: DL 62/2020 [decreto] art. 91 n.º 2 (vigor 1900-01-01). First update within 18 months of the approval of the plans of arts. 92 and 94. -/
def firstRiskUpdateDeadline (plansApproved : Date) : Date := Law.Prazos.addMonths plansApproved 18

/-- Source: DL 62/2020 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Each later update is due four years after the previous one, before 30 September of that year (earlier updates allowed). -/
def laterRiskUpdateOnTime (previousYear : Nat) (d : Date) : Bool :=
  decide (d < (⟨previousYear + 4, 9, 30⟩ : Date))

/-- Source: DL 62/2020 [decreto] art. 92 n.º 3, art. 94 n.º 4 (vigor 1900-01-01). The preventive action plan and the emergency plan are updated every four years (or earlier). -/
def planUpdateDeadline (lastUpdate : Date) : Date := Law.Prazos.addMonths lastUpdate 48

/-- Source: DL 62/2020 [decreto] art. 93 n.º 1 (vigor 1900-01-01). The RMSA goes to the minister by 15 July of each year. -/
def rmsaToMinisterDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y, 7, 15⟩

/-- Source: DL 62/2020 [decreto] art. 93 n.º 4 (vigor 1900-01-01). The RMSA is published and sent to the Commission and ERSE by 31 July of each year. -/
def rmsaPublicationDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y, 7, 31⟩

/-- Source: DL 62/2020 [decreto] art. 94 n.º 1 (vigor 1900-01-01). Transitional safeguard measures need a sudden market crisis and a threat to the safety of persons, equipment, installations or networks. -/
def maySafeguard (suddenCrisis threat : Bool) : Bool := suddenCrisis && threat

/-- Source: DL 62/2020 [decreto] art. 94 n.º 6, n.º 7 (vigor 1900-01-01). Measures departing from the emergency plan need duly justified exceptional circumstances and must be communicated to the Commission with reasons. -/
def deviationLawful (departsFromPlan exceptionalJustified reasonsSentToCommission : Bool) : Bool :=
  !departsFromPlan || (exceptionalJustified && reasonsSentToCommission)

/-! ## Arts. 96-102, 102-G: safety reserves -/

inductive SupplierKind | marketSupplier | retailLastResort | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 96 n.º 1 (vigor 1900-01-01). Market suppliers and retail last-resort suppliers must build and keep safety reserves. -/
def mustHoldReserves : SupplierKind → Bool
  | .marketSupplier | .retailLastResort => true
  | .other => false

/-- Source: DL 62/2020 [decreto] art. 96 n.º 5 (vigor 1900-01-01). Reserves abroad need the minister's authorisation after hearing the RNTG operator, and a bilateral agreement. -/
def reservesAbroadAllowed (authorised operatorHeard bilateralAgreement : Bool) : Bool :=
  authorised && operatorHeard && bilateralAgreement

/-- Source: DL 62/2020 [decreto] art. 96 n.º 8, art. 102 n.º 1 c) (vigor 1900-01-01). Monthly information on the previous month is due by day 15. -/
def monthlyReserveReportDeadline (refYear refMonth : Nat) : Date :=
  Law.Prazos.passaFim (fifteenthOfNextMonth refYear refMonth)

/-- Source: DL 62/2020 [decreto] art. 102-G n.º 2 (vigor 2022-10-15). ENSE makes the strategic-reserve information available by day 15 of each month. -/
def enseMonthlyDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 15⟩

/-- 15 November 2026 and 15 July 2029 are Sundays; 30 April 2028 is one too, before 1 May. -/
example : monthlyReserveReportDeadline 2026 10 = ⟨2026, 11, 16⟩ ∧
    enseMonthlyDeadline 2026 11 = ⟨2026, 11, 16⟩ ∧
    rmsaToMinisterDeadline 2029 = ⟨2029, 7, 16⟩ ∧
    pdirdDue 2028 = some ⟨2028, 5, 2⟩ := by
  decide +kernel

/-- Source: DL 62/2020 [decreto] art. 98 n.º 1, n.º 2 (vigor 1900-01-01). Consumption base: domestic clients connected to a distribution network, the Reg. 2017/1938 a)/b) clients only if together ≤ 20 % of total final consumption, and all non-interruptible consumption of ordinary-regime power plants. -/
def protectedBase (domestic abClients totalFinal plantsNonInterruptible : Nat) : Nat :=
  domestic + (if abClients * 100000 ≤ totalFinal * 20000 then abClients else 0) + plantsNonInterruptible

/-- Source: DL 62/2020 [decreto] art. 97 n.º 2 (vigor 1900-01-01). Reserves of `days` days of average daily base consumption over the previous 12 months (`baseConsumption` over `nDays` days) are met when held × nDays ≥ days × baseConsumption. -/
def reserveMet (days baseConsumption nDays held : Nat) : Bool :=
  decide (days * baseConsumption ≤ held * nDays)

/-- Source: DL 62/2020 [decreto] art. 97 n.º 3 (vigor 1900-01-01). For a new ordinary-regime power plant in its first 12 months, the reference is the average daily consumption verified so far; the obligation applies from one month after start. -/
def newPlantObligationStart (started : Date) : Date := Law.Prazos.addMonths started 1

/-- Source: DL 62/2020 [decreto] art. 97 n.º 1 (vigor 1900-01-01). The global minimum fixed by portaria may not be below the quantity needed for the base in the scenarios of art. 101 n.º 2 a)-c). -/
def portariaMinimumValid (minimum neededA neededB neededC : Nat) : Bool :=
  decide (max neededA (max neededB neededC) ≤ minimum)

/-- Source: DL 62/2020 [decreto] art. 99 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Suppliers may stop holding reserves for a power plant that has DGEG authorisation for interruptible contracts (granted, or tacit when DGEG does not decide within 30 days) and has alternative fuel contractually guaranteed. -/
def plantReserveObligationCeases (R : Regime) (requested today : Nat) (decision : Option Bool)
    (alternativeFuel : Bool) : Bool :=
  alternativeFuel &&
    match decision with
    | some granted => granted
    | none => decide (R requested 30 < today)

theorem plant_tacit_approval (R : Regime) (req t : Nat) (h : R req 30 < t) :
    plantReserveObligationCeases R req t none true = true := by
  simp [plantReserveObligationCeases, h]

inductive GasLocation | undergroundStorage | lngTerminal | uag | consumerTank | linePack | tanker
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 100 n.º 1, n.º 2 (vigor 1900-01-01). Only gas in underground storage or in LNG terminal storage counts toward the reserves. -/
def countsAsReserve : GasLocation → Bool
  | .undergroundStorage | .lngTerminal => true
  | _ => false

/-- Source: DL 62/2020 [decreto] art. 100 n.º 3, art. 97 n.º 2 (vigor 1900-01-01). Compliance for a reference month is verified at the end of the following month (one month of dilação). -/
def verificationDate (refYear refMonth : Nat) : Date :=
  let y := if refMonth = 12 then refYear + 1 else refYear
  let m := if refMonth = 12 then 1 else refMonth + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 62/2020 [decreto] art. 101 n.º 2 (vigor 1900-01-01). The supply scenarios for which priority rules are set: largest-infrastructure outage of at least 30 days in average winter; extreme cold of at least 7 days with a 1-in-20-year probability; exceptional demand of at least 30 days with a 1-in-20-year probability. -/
def priorityScenario (outageDays coldDays demandDays : Nat) (coldOneIn20 demandOneIn20 averageWinter : Bool) : Bool :=
  (averageWinter && decide (30 ≤ outageDays)) ||
  (coldOneIn20 && decide (7 ≤ coldDays)) ||
  (demandOneIn20 && decide (30 ≤ demandDays))

/-- Art. 98 cliff: a)/b) clients at exactly 20 % count; one more unit drops them all. -/
theorem protected_cliff :
    protectedBase 0 20 100 0 = 20 ∧ protectedBase 0 21 101 0 = 0 := by decide

theorem reserveMet_mono (d c n h h' : Nat) (hh : h ≤ h') :
    reserveMet d c n h = true → reserveMet d c n h' = true := by
  simp [reserveMet]; intro hx; exact Nat.le_trans hx (Nat.mul_le_mul_right n hh)

/-! ## Arts. 122, 125: unbundling -/

/-- Source: DL 62/2020 [decreto] art. 122 n.º 3 b), n.º 4, n.º 5 (vigor 1900-01-01). No entity may hold more than 25 % of the LNG terminal operator, except the State or State-controlled firms, pre-existing group relations (DL 112/2012), and new terminals concessioned after entry into force. -/
def lngHoldingAllowed (share : Rate) (stateOrControlled preexistingGroup newTerminal : Bool) : Bool :=
  stateOrControlled || preexistingGroup || newTerminal || decide (share ≤ 25000)

/-- Source: DL 62/2020 [decreto] art. 122 n.º 3 a), c), n.º 7 a), b), n.º 11 (vigor 1900-01-01). Independence of managers and of the LNG / storage operator: no seat in, contract with, interest in or pay from gas production or supply firms; no stake held by the terminal operator in them; pay not tied to such firms. -/
def lngIndependenceOk (managerInSupplyOrgans managerContractOrInterest managerPaidBySupply terminalHoldsSupplyStake payTiedToSupply : Bool) : Bool :=
  !managerInSupplyOrgans && !managerContractOrInterest && !managerPaidBySupply && !terminalHoldsSupplyStake && !payTiedToSupply

/-- Source: DL 62/2020 [decreto] art. 125 n.º 3 h), n.º 5 (vigor 1900-01-01). No entity may hold more than 25 % of the RNTG operator or of firms controlling it, except the State or State-controlled firms and pre-existing group relations. -/
def rntgHoldingAllowed (share : Rate) (stateOrControlled preexistingGroup : Bool) : Bool :=
  stateOrControlled || preexistingGroup || decide (share ≤ 25000)

/-- Source: DL 62/2020 [decreto] art. 125 n.º 3 a)-e), n.º 4 (vigor 1900-01-01). Ownership unbundling: none of the cross control / rights (votes, appointments, majority), appointment or board overlaps with gas or electricity production or supply (and renewable-gas production for b), d), e)). -/
def rntgUnbundled (operatorControlsSupply supplyControlsOperator operatorAppointsSupplyBoard
    supplyAppointsOperatorBoard boardOverlap : Bool) : Bool :=
  !operatorControlsSupply && !supplyControlsOperator && !operatorAppointsSupplyBoard &&
    !supplyAppointsOperatorBoard && !boardOverlap

/-- A 30 % private holder is lawful in a new LNG terminal operator but never in the RNTG operator. -/
theorem new_terminal_vs_rntg :
    lngHoldingAllowed 30000 false false true = true ∧ rntgHoldingAllowed 30000 false false = false := by decide

/-! ## Arts. 126, 128: certification -/

/-- Source: DL 62/2020 [decreto] art. 126 n.º 6 (vigor 1900-01-01). ERSE's draft decision is due four months after the request; if none, a draft granting certification is deemed issued. -/
def draftDeadline (request : Date) : Date := Law.Prazos.addMonths request 4

/-- Source: DL 62/2020 [decreto] art. 126 n.º 6 (vigor 1900-01-01). Content of the draft on a given day: the express draft, or a tacit grant once the four months have run. -/
def draftOutcome (request today : Date) (express : Option Bool) : Option Bool :=
  match express with
  | some b => some b
  | none => if draftDeadline request < today then some true else none

/-- Source: DL 62/2020 [decreto] art. 126 n.º 8 (vigor 1900-01-01). Final decision two months after the Commission opinion or the end of its period. -/
def finalDeadline126 (opinionOrPeriodEnd : Date) : Date := Law.Prazos.addMonths opinionOrPeriodEnd 2

/-- Source: DL 62/2020 [decreto] art. 128 n.º 6, n.º 7 (vigor 1900-01-01). Commission opinion due two months after the draft is received, four if it consults; silence means no objection. -/
def ecOpinionDeadline (draftReceived : Date) (ecConsults : Bool) : Date :=
  Law.Prazos.addMonths draftReceived (if ecConsults then 4 else 2)

/-- Source: DL 62/2020 [decreto] art. 128 n.º 4, n.º 9 (vigor 1900-01-01). Latest final decision for a third-country-controlled operator: draft within four months, Commission period, two more months. -/
def latestFinal128 (request : Date) (ecConsults : Bool) : Date :=
  Law.Prazos.addMonths (ecOpinionDeadline (Law.Prazos.addMonths request 4) ecConsults) 2

theorem final128_months (r : Date) (h : 1 ≤ r.m) (c : Bool) :
    monthIndex (latestFinal128 r c) = monthIndex r + (if c then 10 else 8) := by
  unfold latestFinal128 ecOpinionDeadline
  rw [monthIndex_addMonths _ (addMonths_m_pos _ _), monthIndex_addMonths _ (addMonths_m_pos _ _),
    monthIndex_addMonths _ h]
  split <;> omega

end Law.Acts.DL_62_2020.P033
