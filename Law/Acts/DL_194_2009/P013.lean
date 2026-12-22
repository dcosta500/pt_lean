import Law.Common
import Law.Prazos.Counting

/-!
# DL 194/2009 (serviços municipais de águas e resíduos): duties, regulator, delegation, concession, users

## Articles formalized
* art. 8 (thresholds of 5 000 / 30 000 inhabitants, three years to implement the management systems),
* arts. 11, 11-A, 11-B, 13 (regulator: 30 business-day opinions, nullity of acts, tariff updates on 1 January,
  submission deadlines, the procedure for non-compliant tariffs, effect of regulator-fixed tariffs),
* arts. 20, 23, 26, 27, 29 (gestão delegada: minimum term, horizons, Laspeyres update, inadmissible costs, put/call
  options at 70 % / 130 %, deficit of guaranteed minimum revenues, revision data),
* arts. 34, 35, 41, 42, 43, 44, 49, 54, 56, 58 (concession: maximum term, risk allocation, transition period,
  retribution cap, tariff update, monitoring committee deadlines, multimunicipal position, revision trigger and limits,
  sequestro, reversion notice),
* arts. 59, 60, 61, 62 (users: availability distances, interruption grounds, information duties and exemption,
  regulamento de serviço deadlines and competence).

## Modelling choices and readings
* Day periods are on day numbers (`Date.toDays`); a period of `n` days from `s` ends on `s + n`. The decree-law does not
  say which counting regime applies; periods it calls "dias úteis" use `Law.Prazos.addC C.biz` for an arbitrary
  calendar `C`, the others are continuous. Periods in months or years use `Law.Prazos.addMonths`.
* Money in cents, rates in milli-percent (`Law.Common`). Distances in whole metres. Hours for art. 60 n.º 5.
* Facts left to judgment ("adequada", "prazo razoável", "investimento significativo", "dominante", "força maior")
  are `Bool` inputs.
* Art. 11 n.º 7: "sem a obtenção de parecer obrigatório ... ou antes do decurso do prazo para a respectiva emissão" is
  read functionally (null only if no opinion was obtained *and* the period had not elapsed); the literal disjunction
  nulls an act done after the improrrogável period of a silent regulator, and one done after an early opinion
  (`art11_n7_readings_differ`). Note, not a finding: n.º 5 makes the period improrrogável, which presupposes the
  functional reading.
* Art. 11-B: the regulator fixes the periods of a) and b) ("não inferior a 10 dias") with no ceiling, so the procedure
  has a floor of 30 days from the request but no ceiling (`art11B_fix_window`; 85 days with the minimum periods).
* Art. 23 n.º 2 / art. 43 n.º 3: Laspeyres index with the quantities of the 12 months ending in June of the year before
  the tariff year (`laspeyresWindow`). Art. 43 n.º 2: the real variation and inflation are compounded (one reading;
  the text says only "incorporam").
* Art. 26 n.ºs 2, 5: the option windows are the end of the minimum period and every 10 years after it.
* Art. 35 n.º 2 b) excludes modifications imposed on the investment plan; these are mapped to the residual regime.
* Art. 42 n.º 4 compares the amount "previsto para os primeiros cinco anos" with the discounted total; the first is
  taken as given (nominal or discounted is not said).
* Art. 54 n.º 5 c): "exceder em 25 % o montante dos investimentos inicialmente previsto" is read as new works above
  25 % of the initial investment; "exceed it by 25 %" (above 125 %) is the other reading (`art54_c_readings_differ`).
  Note, not a finding: the companion limits a) and b) are stated as increases, which supports the first reading.
* Art. 59: water/wastewater networks are available at "igual ou inferior a 20 m", waste at "inferior a 100 m"
  (one inclusive, one strict: `art59_boundaries`); the rural extension is clamped to [100, 200] m.
* Art. 61 n.º 9: the exemption is a disjunction ("menos de 10 000 m3 ... ou ... menos de 50 000 pessoas"), so a large
  supplier serving few people is exempt (`art61_n9_or`).

## Findings
* `tariff_submission_conflict`: depends on the reading. Art. 13 n.º 2 has the tariffs and the
  approving deliberation sent «no prazo de 10 dias após a respectiva aprovação»; art. 11-A n.º 3
  (added later, vigor 2014-03-11) has them sent, with the economic grounds, «no prazo de 15 dias
  após a sua aprovação». Sending everything within 10 days meets both; the question is which
  prevails.
  - the two are separate duties, each with its own deadline: a submission on day 11 to 15 meets one
    and breaks the other;
  - art. 11-A n.º 3, later and more complete, replaces the deadline of art. 13 n.º 2 for the
    tariffs. No defect.
* `accounts_submission_conflict`: depends on the reading. Art. 13 n.º 3 has the accounts sent «até
  ao termo do 1.º semestre do ano seguinte»; art. 11-B n.º 6 (added later, vigor 2014-03-11) has the
  «relatórios e contas ou documento equivalente de prestação de contas» sent «até 30 de abril do ano
  seguinte». Sending them by 30 April meets both; the question is which prevails. Lei 12/2014, which
  added art. 11-B, is not in the DB (a limit of the DB).
  - the two are separate duties, each with its own deadline: accounts sent in May meet art. 13 and
    break art. 11-B;
  - art. 11-B n.º 6, later and special, replaces the deadline of art. 13 n.º 3 for the accounts. No
    defect.
* `art61_n5_readings_differ_for_water_supplier`: art. 61 n.º 5 binds «As entidades referidas no
  número anterior», but n.º 4 is «(Revogado.)». Only the reference to a revoked number is claimed.
  That nobody has to publish the efficiency and the losses each year is not claimed: «devem,
  igualmente, assegurar a divulgação anual» ties n.º 5 to the duty of n.º 3, and so to the
  «entidades gestoras do serviço de abastecimento de água» (`Art61N5Reading.previousNonRevoked`).

## Left out
Purely descriptive lists of contract content and duties (art. 8 n.ºs 1-2, 4; art. 11 n.ºs 2-4, 9; art. 20 n.ºs 1, 3, 4,
6; art. 27 n.ºs 1-3, 6-7; art. 29 n.ºs 1-3; art. 41 n.ºs 2-4; art. 44 n.ºs 1-2 a), c)-f); art. 49 n.ºs 1-2, 4;
art. 61 n.ºs 1-3, 6-7; art. 62 n.ºs 1, 5-7) are not modelled beyond the conditions they carry.
-/

namespace Law.Acts.DL_194_2009.P013

open Law
open Law.Prazos (Cal addC addMonths)

/-! ## Art. 8 — duties of the entidade gestora -/

/-- Source: DL 194/2009 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Direct-management entities serving fewer than 5 000
inhabitants owe only the Lei das Finanças Locais financial statements. -/
def art8_reducedStatements (directManagement : Bool) (inhabitants : Nat) : Bool :=
  directManagement && decide (inhabitants < 5000)

/-- Source: DL 194/2009 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Entities serving more than 30 000 inhabitants must
keep the five management systems (quality, assets, safety, environment, OSH). -/
def art8_systemsRequired (inhabitants : Nat) : Bool := decide (inhabitants > 30000)

/-- Source: DL 194/2009 [corpo] art. 8 n.º 6 (vigor 1900-01-01). The systems of n.º 5 are due three years after the
creation of a new entidade gestora. -/
def art8_systemsDeadline (creation : Date) : Date := addMonths creation 36

theorem art8_regimes_disjoint (dm : Bool) (n : Nat) :
    ¬ (art8_reducedStatements dm n = true ∧ art8_systemsRequired n = true) := by
  unfold art8_reducedStatements art8_systemsRequired
  intro ⟨h1, h2⟩
  simp at h1 h2
  omega

/-! ## Art. 11 — regulator -/

/-- Source: DL 194/2009 [corpo] art. 11 n.º 5 (vigor 2014-03-11). Regulator opinions are issued within an
improrrogável period of 30 business days, unless a provision says otherwise (`special`). -/
def art11_opinionDeadline (C : Cal) (request : Nat) (special : Option Nat) : Nat :=
  addC C.biz request (special.getD 30)

/-- Facts of art. 11 n.º 7. -/
structure Art11Act where
  opinionMandatory : Bool
  opinionObtained : Bool
  actDay : Nat
  opinionDeadline : Nat
  hearingRequired : Bool
  hearingDone : Bool

/-- Source: DL 194/2009 [corpo] art. 11 n.ºs 6-7 (vigor 2014-03-11). Nullity (functional reading): an act is null if
a mandatory opinion was neither obtained nor its period had elapsed, or a mandatory hearing (n.º 6) was skipped. -/
def art11_null (a : Art11Act) : Bool :=
  (a.opinionMandatory && !a.opinionObtained && decide (a.actDay ≤ a.opinionDeadline))
  || (a.hearingRequired && !a.hearingDone)

/-- Literal disjunctive reading of art. 11 n.º 7, for comparison. -/
def art11_nullLiteral (a : Art11Act) : Bool :=
  (a.opinionMandatory && (!a.opinionObtained || decide (a.actDay ≤ a.opinionDeadline)))
  || (a.hearingRequired && !a.hearingDone)

theorem art11_n7_readings_differ :
    -- silent regulator, act after the period
    art11_null ⟨true, false, 50, 40, false, false⟩ = false ∧
    art11_nullLiteral ⟨true, false, 50, 40, false, false⟩ = true ∧
    -- opinion obtained early, act before the period ends
    art11_null ⟨true, true, 10, 40, false, false⟩ = false ∧
    art11_nullLiteral ⟨true, true, 10, 40, false, false⟩ = true := by decide

theorem art11_null_le_literal (a : Art11Act) : art11_null a = true → art11_nullLiteral a = true := by
  unfold art11_null art11_nullLiteral
  cases a.opinionMandatory <;> cases a.opinionObtained <;> cases a.hearingRequired <;> cases a.hearingDone <;> simp_all

/-! ## Art. 11-A — economic regulation -/

/-- Source: DL 194/2009 [corpo] art. 11-A n.º 1 (vigor 2014-03-11). Annual tariff updates enter into force on
1 January of each year. -/
def art11A_updateStart (tariffYear : Nat) : Date := ⟨tariffYear, 1, 1⟩

/-- Source: DL 194/2009 [corpo] art. 11-A n.º 3 (vigor 2014-03-11). Tariffs, approving deliberation and economic
grounds are sent to the regulator within 15 days of approval. -/
def art11A_tariffSubmissionDeadline (approval : Nat) : Nat := approval + 15

/-! ## Art. 11-B — non-compliant tariffs -/

/-- One run of the art. 11-B n.º 1 procedure (day numbers). `infoTrigger` is the day the additional information was
given or its period ended; `pronTrigger` the day the pronouncements were received or the contraditório ended. -/
structure Art11BRun where
  request : Nat
  infoPeriod : Nat
  infoTrigger : Nat
  contradOpen : Nat
  contradPeriod : Nat
  pronTrigger : Nat
  instruction : Nat

/-- Source: DL 194/2009 [corpo] art. 11-B n.º 1 a)-c) (vigor 2014-03-11). a) information period ≥ 10 days;
b) contraditório opened within 20 days, lasting ≥ 10 days; c) decision within 15 days. -/
def Art11BRun.valid (r : Art11BRun) : Prop :=
  10 ≤ r.infoPeriod ∧ r.request ≤ r.infoTrigger ∧ r.infoTrigger ≤ r.request + r.infoPeriod ∧
  r.infoTrigger ≤ r.contradOpen ∧ r.contradOpen ≤ r.infoTrigger + 20 ∧
  10 ≤ r.contradPeriod ∧ r.contradOpen ≤ r.pronTrigger ∧ r.pronTrigger ≤ r.contradOpen + r.contradPeriod ∧
  r.pronTrigger ≤ r.instruction ∧ r.instruction ≤ r.pronTrigger + 15

/-- Source: DL 194/2009 [corpo] art. 11-B n.º 3 (vigor 2014-03-11). 30 days after the binding instruction, if the
tariffs were not adapted, the regulator fixes them. -/
def Art11BRun.fixDay (r : Art11BRun) : Nat := r.instruction + 30

theorem art11B_fix_window (r : Art11BRun) (h : r.valid) :
    r.request + 30 ≤ r.fixDay ∧
    r.fixDay ≤ r.request + r.infoPeriod + r.contradPeriod + 65 := by
  unfold Art11BRun.valid at h; unfold Art11BRun.fixDay; omega

theorem art11B_fix_min_periods (r : Art11BRun) (h : r.valid) (h1 : r.infoPeriod = 10)
    (h2 : r.contradPeriod = 10) : r.fixDay ≤ r.request + 85 := by
  have := art11B_fix_window r h; omega

/-- Source: DL 194/2009 [corpo] art. 11-B n.º 5 (vigor 2014-03-11). Regulator-approved tariffs take effect on the
first day of the month after publication. -/
def art11B_effectFrom (pub : Date) : Date :=
  if pub.m = 12 then ⟨pub.y + 1, 1, 1⟩ else ⟨pub.y, pub.m + 1, 1⟩

theorem art11B_effect_after (pub : Date) (hd : pub.d ≤ 31) : pub < art11B_effectFrom pub := by
  unfold art11B_effectFrom
  show pub.key < _
  split <;> simp [Date.key] <;> omega

/-- Source: DL 194/2009 [corpo] art. 11-B n.º 6 (vigor 2014-03-11). Accounts for year `y` are due to the regulator
by 30 April of the following year. -/
def art11B_accountsDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-! ## Art. 13 — information to the regulator -/

/-- Source: DL 194/2009 [corpo] art. 13 n.ºs 1 a), 2 (vigor 1900-01-01). Tariffs and approving deliberation within
10 days of approval. -/
def art13_tariffSubmissionDeadline (approval : Nat) : Nat := approval + 10

/-- Source: DL 194/2009 [corpo] art. 13 n.ºs 1 b), 3 (vigor 1900-01-01). Accounts for year `y` are due by the end of
the first half of the following year. -/
def art13_accountsDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: DL 194/2009 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The accounts of entidades gestoras empresariais
must be certified by an independent external auditor. -/
def art13_certificationRequired (empresarial : Bool) : Bool := empresarial

/-- Finding that depends on the reading: if arts. 11-A n.º 3 and 13 n.º 2 are separate duties, a
submission `k` days after approval, `10 < k ≤ 15`, is timely under the first and late under the
second. No defect if art. 11-A n.º 3 replaces the older deadline. -/
theorem tariff_submission_conflict (approval k : Nat) (h1 : 10 < k) (h2 : k ≤ 15) :
    approval + k ≤ art11A_tariffSubmissionDeadline approval ∧
    ¬ approval + k ≤ art13_tariffSubmissionDeadline approval := by
  unfold art11A_tariffSubmissionDeadline art13_tariffSubmissionDeadline; omega

/-- Finding that depends on the reading: if arts. 13 n.º 3 and 11-B n.º 6 are separate duties,
accounts of year `y` sent on 15 May of `y+1` are timely under the first and late under the second.
No defect if art. 11-B n.º 6 replaced the earlier deadline. -/
theorem accounts_submission_conflict (y : Nat) :
    (⟨y + 1, 5, 15⟩ : Date) ≤ art13_accountsDeadline y ∧ ¬ (⟨y + 1, 5, 15⟩ : Date) ≤ art11B_accountsDeadline y := by
  unfold art13_accountsDeadline art11B_accountsDeadline
  show Date.key _ ≤ Date.key _ ∧ ¬ (Date.key _ ≤ Date.key _)
  simp only [Date.key]
  omega

/-! ## Art. 20 — contrato de gestão delegada -/

/-- Source: DL 194/2009 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Minimum term of 10 years. -/
def art20_termValid (years : Nat) : Bool := decide (10 ≤ years)

/-- Source: DL 194/2009 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Forecasts cover 15 years (`k` is the 0-based year
index); the n.ºs 3-4 items bind for the first 5. -/
def art20_forecastYear (k : Nat) : Bool := decide (k < 15)
def art20_bindingYear (k : Nat) : Bool := decide (k < 5)

/-- Any valid contract outlives its binding period, so at least one revision (art. 29) is needed. -/
theorem art20_binding_shorter_than_term (years : Nat) (h : art20_termValid years = true) :
    ∃ k, k < years ∧ art20_bindingYear k = false := by
  unfold art20_termValid at h; simp at h
  exact ⟨5, by omega, by decide⟩

/-! ## Art. 23 / art. 43 — tariff updates -/

/-- One tariff item: old price, new price, reference quantity. -/
structure LaspeyresItem where
  p0 : Int
  p1 : Int
  q : Int

def cost0 : List LaspeyresItem → Int
  | [] => 0
  | i :: is => i.p0 * i.q + cost0 is

def cost1 : List LaspeyresItem → Int
  | [] => 0
  | i :: is => i.p1 * i.q + cost1 is

/-- Source: DL 194/2009 [corpo] art. 23 n.º 2 (vigor 1900-01-01) and art. 43 n.º 3 (vigor 1900-01-01). Tariff
variation (milli-percent) by a Laspeyres price index on fixed reference quantities. -/
def laspeyresVariation (items : List LaspeyresItem) : Rate :=
  (cost1 items - cost0 items) * 100000 / cost0 items

/-- Source: DL 194/2009 [corpo] art. 23 n.º 2 (vigor 1900-01-01) and art. 43 n.º 3 (vigor 1900-01-01). Reference
quantities: the full 12 months ending in June of the year before the tariff year. -/
def laspeyresWindow (tariffYear : Nat) : Date × Date := (⟨tariffYear - 2, 7, 1⟩, ⟨tariffYear - 1, 6, 30⟩)

theorem laspeyres_unchanged (items : List LaspeyresItem) (h : ∀ i ∈ items, i.p1 = i.p0) :
    laspeyresVariation items = 0 := by
  have : cost1 items = cost0 items := by
    induction items with
    | nil => rfl
    | cons i is ih =>
      simp only [cost1, cost0]
      rw [h i (by simp), ih (fun j hj => h j (by simp [hj]))]
  simp [laspeyresVariation, this]

/-- Source: DL 194/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Tariffs of the empresa delegatária are set in the
contract at constant prices and updated by inflation (units of 10⁻⁵ cent). -/
def art23_tariff (constantPrice : Cents) (inflation : Rate) : Int := constantPrice * (100000 + inflation)

/-- Source: DL 194/2009 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Costs excluded from the tariff path. -/
inductive CostKind | art20Sanction | coimaOrCompulsory | other
  deriving DecidableEq, Repr

def art23_admissible : CostKind → Bool
  | .art20Sanction => false
  | .coimaOrCompulsory => false
  | .other => true

/-- Source: DL 194/2009 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Annual concession tariff update: contractual real
variation compounded with inflation (units of 10⁻¹⁰ cent). -/
def art43_update (prev : Cents) (realVar inflation : Rate) : Int :=
  prev * (100000 + realVar) * (100000 + inflation)

/-! ## Art. 26 — private capital in empresas delegatárias -/

/-- Source: DL 194/2009 [corpo] art. 26 n.ºs 1, 8 (vigor 1900-01-01). Private participation may not confer dominant
influence; companies of the state business sector may not enter a delegatária with private capital. -/
def art26_participationAllowed (dominantInfluence : Bool) : Bool := !dominantInfluence
def art26_seeAccessAllowed (privateCapital : Bool) : Bool := !privateCapital

/-- Source: DL 194/2009 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Minimum holding period of at least 10 years. -/
def art26_minPeriodValid (years : Nat) : Bool := decide (10 ≤ years)

/-- Source: DL 194/2009 [corpo] art. 26 n.ºs 3-5, 7 (vigor 1900-01-01). Options (and free transfer) are available at the
end of the minimum period and at the end of each subsequent 10-year cycle. -/
def art26_optionYear (minPeriod year : Nat) : Bool :=
  decide (minPeriod ≤ year) && (year - minPeriod) % 10 == 0

/-- Source: DL 194/2009 [corpo] art. 26 n.ºs 3-4 (vigor 1900-01-01). Put at 70 %, call at 130 % of the acquisition
value (units of 10⁻⁵ cent). -/
def art26_putPrice (acq : Cents) : Int := acq * 70000
def art26_callPrice (acq : Cents) : Int := acq * 130000

/-- Source: DL 194/2009 [corpo] art. 26 n.º 6 (vigor 1900-01-01). Exercise needs notice 18 months in advance. -/
def art26_noticeOk (notice exercise : Date) : Bool := decide (addMonths notice 18 ≤ exercise)

theorem art26_spread (acq : Cents) (h : 0 ≤ acq) :
    art26_putPrice acq ≤ acq * 100000 ∧ acq * 100000 ≤ art26_callPrice acq ∧
    art26_callPrice acq - art26_putPrice acq = acq * 60000 := by
  unfold art26_putPrice art26_callPrice Cents at *; omega

/-! ## Art. 27 — selection of private capital -/

/-- Source: DL 194/2009 [corpo] art. 27 n.º 2 g) (vigor 1900-01-01). The equity return premium offered must lie
between the minimum and maximum set in the caderno de encargos. -/
def art27_premiumWithin (minP maxP offered : Rate) : Bool := decide (minP ≤ offered ∧ offered ≤ maxP)

/-- Source: DL 194/2009 [corpo] art. 27 n.ºs 4 f), 5 (vigor 1900-01-01). When real tariff revenue falls short of the
guaranteed minimum, the delegante pays the deficit. -/
def art27_deficit (minimum real : Cents) : Cents := max 0 (minimum - real)

theorem art27_deficit_tops_up (minimum real : Cents) :
    0 ≤ art27_deficit minimum real ∧ minimum ≤ real + art27_deficit minimum real := by
  unfold art27_deficit Cents at *; omega

/-! ## Art. 29 — revision of the contrato de gestão delegada -/

/-- Source: DL 194/2009 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Historical data for the last 5 years where they
exist, forecasts for 15 years, items binding for the next 5. -/
def art29_historyYearsRequired (yearsOperated : Nat) : Nat := min 5 yearsOperated
def art29_forecastYears : Nat := 15
def art29_bindingYears : Nat := 5

/-- Source: DL 194/2009 [corpo] art. 29 n.º 6 (vigor 1900-01-01). An extraordinary interim tariff revision needs prior
authorisation of the delegante after a binding favourable opinion of the regulator. -/
def art29_extraordinaryAllowed (regulatorFavourable delegateAuthorised : Bool) : Bool :=
  regulatorFavourable && delegateAuthorised

/-! ## Art. 34 / art. 41 — concession term and transition -/

/-- Source: DL 194/2009 [corpo] art. 34 (vigor 1900-01-01). Maximum term, extensions included: 30 years with
significant investment by the concessionaire, 15 without. -/
def art34_maxYears (significantInvestment : Bool) : Nat := if significantInvestment then 30 else 15

def art34_termValid (significantInvestment : Bool) (years extensionYears : Nat) : Bool :=
  decide (years + extensionYears ≤ art34_maxYears significantInvestment)

/-- Source: DL 194/2009 [corpo] art. 41 n.ºs 1, 5 (vigor 1900-01-01). The transition period starts at signature and
lasts at most six months; the concession term runs from its end. -/
def art41_transitionValid (months : Nat) : Bool := decide (months ≤ 6)
def art41_concessionStart (signature : Date) (transitionMonths : Nat) : Date := addMonths signature transitionMonths

/-- From signature to the end of the concession: at most 366 months (6 + 30 × 12). -/
theorem art41_total_span (si : Bool) (tm years ext : Nat) (h1 : art41_transitionValid tm = true)
    (h2 : art34_termValid si years ext = true) : tm + 12 * (years + ext) ≤ 366 := by
  unfold art41_transitionValid at h1; unfold art34_termValid art34_maxYears at h2
  cases si <;> simp at h1 h2 <;> omega

/-! ## Art. 35 — risk sharing -/

inductive Risk
  | delayMunicipalAssets | unilateralModification (onInvestmentPlan : Bool) | forceMajeureUninsured
  | licensingDelay | expropriationExcess | thirdPartyWorksDelay | subsystemHandoverDelay
  | legislativeChange | bulkTariffChange | authorisedInvestmentChange | other
  deriving DecidableEq, Repr

inductive RiskTreatment
  | grantorCompensation   -- n.º 2: direct compensation, regularised every three years (n.º 4)
  | tariffAtRevision      -- n.º 3: reflected in tariffs at contract revision (n.º 4)
  | concessionaireResidual -- n.º 5: borne up to the contractual limits
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 35 n.ºs 2, 3, 5 (vigor 1900-01-01). Who bears each risk. -/
def art35_treatment : Risk → RiskTreatment
  | .delayMunicipalAssets => .grantorCompensation
  | .unilateralModification false => .grantorCompensation
  | .unilateralModification true => .concessionaireResidual
  | .forceMajeureUninsured => .grantorCompensation
  | .licensingDelay => .grantorCompensation
  | .expropriationExcess => .grantorCompensation
  | .thirdPartyWorksDelay => .grantorCompensation
  | .subsystemHandoverDelay => .grantorCompensation
  | .legislativeChange => .tariffAtRevision
  | .bulkTariffChange => .tariffAtRevision
  | .authorisedInvestmentChange => .tariffAtRevision
  | .other => .concessionaireResidual

/-- Source: DL 194/2009 [corpo] art. 35 n.º 4 (vigor 1900-01-01). n.º 2 risks are regularised every three years of
the concession. -/
def art35_regularisationYear (year : Nat) : Bool := year > 0 && year % 3 == 0

/-- Source: DL 194/2009 [corpo] art. 35 n.º 5 (vigor 1900-01-01). Residual impacts are borne by the concessionaire up
to the contractual limit; the excess goes to revision. Returns (borne, transferred). -/
def art35_residualSplit (impact limit : Cents) : Cents × Cents :=
  (min impact limit, impact - min impact limit)

/-! ## Art. 42 / art. 44 — retribution and monitoring committee -/

/-- Source: DL 194/2009 [corpo] art. 42 n.ºs 2, 4 (vigor 1900-01-01). Retribution: not a consideration for the
service, paid as non-anticipable annuities, first-five-years amount ≤ 40 % of the discounted total. -/
def art42_retributionValid (forExploitation annuities anticipable : Bool) (first5 pvTotal : Cents) : Bool :=
  !forExploitation && annuities && !anticipable && decide (first5 * 100000 ≤ 40000 * pvTotal)

/-- Source: DL 194/2009 [corpo] art. 44 n.º 3 (vigor 1900-01-01). Committee opinions within 45 business days of the
request; 20 for disputes (n.º 2 f)). -/
def art44_opinionDeadline (C : Cal) (request : Nat) (dispute : Bool) : Nat :=
  addC C.biz request (if dispute then 20 else 45)

/-- Source: DL 194/2009 [corpo] art. 44 n.º 2 b) (vigor 1900-01-01). Annual report on year `y` by the end of the first
quarter of `y+1`. -/
def art44_reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-! ## Art. 49, 56, 58 -/

/-- Source: DL 194/2009 [corpo] art. 49 n.º 3 (vigor 1900-01-01). The grantor notifies the multimunicipal operator of
the transfer of position within 30 days of signature. -/
def art49_notificationDeadline (signature : Nat) : Nat := signature + 30

/-- Source: DL 194/2009 [corpo] art. 56 n.º 2 (vigor 1900-01-01). Sequestro may not exceed 120 days. -/
def art56_sequestroValid (days : Nat) : Bool := decide (days ≤ 120)

/-- Source: DL 194/2009 [corpo] art. 58 n.º 1 (vigor 1900-01-01). The grantor indicates the legal relations it will
assume up to one year before the end of the concession. -/
def art58_indicationTimely (indication concessionEnd : Date) : Bool := decide (addMonths indication 12 ≤ concessionEnd)

/-! ## Art. 54 — revision of the concession contract -/

/-- Source: DL 194/2009 [corpo] art. 54 n.º 1 (vigor 1900-01-01). The grantor may demand revision if the projected
equity IRR over the concession exceeds twice the base-case IRR. -/
def art54_revisionDemandable (projectedIRR baseIRR : Rate) : Bool := decide (projectedIRR > 2 * baseIRR)

inductive Art54cReading | shareOfInitial | exceedByMargin
  deriving DecidableEq, Repr

/-- Inputs of art. 54 n.º 5, values discounted at the risk-free rate (n.º 6). -/
structure Art54Revision where
  contentChanged : Bool
  revenueOld : Cents
  revenueNewContent : Cents
  territoryChanged : Bool
  revenueNewTerritory : Cents
  newWorks : Cents
  initialInvestment : Cents
  significantInvestment : Bool
  newTotalYears : Nat
  riskModelBreachesArt35 : Bool
  subcontractLimitsChanged : Bool
  minimumRevenuesChanged : Bool

/-- Source: DL 194/2009 [corpo] art. 54 n.ºs 5-6 (vigor 1900-01-01). Revision barred: a) content change raising tariff
revenue > 30 %; b) territory change raising it > 50 %; c) new works beyond 25 %; d) term beyond art. 34; e) risk model
against art. 35; f) subcontracting limits; g) minimum annual revenues. -/
def art54_barred (rd : Art54cReading) (r : Art54Revision) : Bool :=
  (r.contentChanged && decide ((r.revenueNewContent - r.revenueOld) * 100 > 30 * r.revenueOld))
  || (r.territoryChanged && decide ((r.revenueNewTerritory - r.revenueOld) * 100 > 50 * r.revenueOld))
  || (match rd with
      | .shareOfInitial => decide (r.newWorks * 100 > 25 * r.initialInvestment)
      | .exceedByMargin => decide (r.newWorks * 100 > 125 * r.initialInvestment))
  || decide (r.newTotalYears > art34_maxYears r.significantInvestment)
  || r.riskModelBreachesArt35 || r.subcontractLimitsChanged || r.minimumRevenuesChanged

theorem art54_c_readings_differ :
    let r : Art54Revision := ⟨false, 0, 0, false, 0, 50, 100, true, 20, false, false, false⟩
    art54_barred .shareOfInitial r = true ∧ art54_barred .exceedByMargin r = false := by decide

/-! ## Art. 59 — right to the service -/

/-- Source: DL 194/2009 [corpo] art. 59 n.º 2 (vigor 1900-01-01). Water supply and wastewater by fixed network are
available when the network is at 20 m or less from the property limit. -/
def art59_networkAvailable (distM : Nat) : Bool := decide (distM ≤ 20)

/-- Source: DL 194/2009 [corpo] art. 59 n.º 3 (vigor 1900-01-01). Beyond 20 m, if no extension is requested, the
entidade gestora must provide septic-tank emptying. -/
def art59_septicServiceDue (distM : Nat) (extensionRequested : Bool) : Bool :=
  decide (distM > 20) && !extensionRequested

/-- Source: DL 194/2009 [corpo] art. 59 n.ºs 4-5 (vigor 1900-01-01). Waste-collection distance limit: 100 m, raised up
to 200 m in predominantly rural areas when the service regulation provides it. -/
def art59_wasteLimit (rural regulationProvides : Bool) (regLimit : Nat) : Nat :=
  if rural && regulationProvides then max 100 (min regLimit 200) else 100

def art59_wasteAvailable (distM : Nat) (frequencyAdequate rural regulationProvides : Bool) (regLimit : Nat) : Bool :=
  decide (distM < art59_wasteLimit rural regulationProvides regLimit) && frequencyAdequate

theorem art59_wasteLimit_bounds (r p : Bool) (l : Nat) :
    100 ≤ art59_wasteLimit r p l ∧ art59_wasteLimit r p l ≤ 200 := by
  unfold art59_wasteLimit; split <;> omega

/-- Inclusive at 20 m for networks, strict at 100 m for waste. -/
theorem art59_boundaries :
    art59_networkAvailable 20 = true ∧ art59_wasteAvailable 100 true false false 0 = false := by decide

/-! ## Art. 60 — continuity of the service -/

inductive Service | water | wastewater | waste
  deriving DecidableEq, Repr

inductive Ground
  | qualityRisk | noSalubrity
  | branchWorks (temporaryConnectionPossible : Bool)
  | systemWorks
  | forceMajeure (isStrike : Bool)
  | clandestine (reasonablePeriodElapsed : Bool)
  | dischargeViolation (reasonablePeriodElapsed : Bool)
  | anomalies
  | arrears (waterCutPossible priorNotice : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 60 n.ºs 1-4 (vigor 1900-01-01). Exhaustive grounds for interrupting each service;
strikes are never force majeure (n.º 4). -/
def art60_mayInterrupt : Service → Ground → Bool
  | .water, .qualityRisk => true
  | .water, .noSalubrity => true
  | .water, .branchWorks t => !t
  | .water, .systemWorks => true
  | .water, .forceMajeure s => !s
  | .water, .clandestine _ => true
  | .water, .anomalies => true
  | .water, .arrears _ n => n
  | .water, .dischargeViolation _ => false
  | .wastewater, .branchWorks t => !t
  | .wastewater, .forceMajeure s => !s
  | .wastewater, .clandestine e => e
  | .wastewater, .dischargeViolation e => e
  | .wastewater, .arrears w n => !w && n
  | .wastewater, _ => false
  | .waste, .forceMajeure s => !s
  | .waste, _ => false

/-- Source: DL 194/2009 [corpo] art. 60 n.º 5 (vigor 1900-01-01). Programmed interruptions of water or wastewater need
48 hours' notice (hour numbers). -/
def art60_noticeOk (noticeHour interruptionHour : Nat) : Bool := decide (noticeHour + 48 ≤ interruptionHour)

theorem art60_waste_narrowest (g : Ground) (h : art60_mayInterrupt .waste g = true) :
    art60_mayInterrupt .water g = true ∧ art60_mayInterrupt .wastewater g = true := by
  cases g <;> simp_all [art60_mayInterrupt]

theorem art60_strike_never (s : Service) : art60_mayInterrupt s (.forceMajeure true) = false := by
  cases s <;> rfl

/-! ## Art. 61 — information -/

/-- Source: DL 194/2009 [corpo] art. 61 n.º 8 (vigor 2023-08-22). Website conditions within six months of the creation
of a new entidade gestora. -/
def art61_websiteDeadline (creation : Date) : Date := addMonths creation 6

/-- Source: DL 194/2009 [corpo] art. 61 n.º 9 (vigor 2023-08-22). Entities supplying less than 10 000 m3/day or
serving fewer than 50 000 people are exempt from n.º 2 k) and n.º 3. -/
def art61_exempt (m3PerDay people : Nat) : Bool := decide (m3PerDay < 10000) || decide (people < 50000)

theorem art61_n9_or : art61_exempt 20000 40000 = true ∧ art61_exempt 5000 60000 = true := by decide

inductive Art61N5Reading | literal | previousNonRevoked
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 61 n.ºs 3-5 (vigor 2023-08-22). Who must publish annually the efficiency and loss
assessment: "As entidades referidas no número anterior", the previous number (n.º 4) being "(Revogado.)". -/
def art61_n5_bound : Art61N5Reading → (waterSupplier : Bool) → Bool
  | .literal, _ => false
  | .previousNonRevoked, w => w

/-- Finding (reference to a revoked number only): to the letter, n.º 5 points to no entity. That
nobody is bound is not claimed: «igualmente» ties it to the water suppliers of n.º 3, as in
`previousNonRevoked`. -/
theorem art61_n5_readings_differ_for_water_supplier :
    ∀ w, art61_n5_bound .literal w = false ∧
      art61_n5_bound .previousNonRevoked true = true := by
  intro w; exact ⟨rfl, rfl⟩

/-! ## Art. 62 — regulamento de serviço -/

/-- Source: DL 194/2009 [corpo] art. 62 n.º 2 (vigor 1900-01-01). With delegation or concession the entidade gestora
presents the draft regulation within one year of signature. -/
def art62_proposalDeadline (signature : Date) : Date := addMonths signature 12

/-- Source: DL 194/2009 [corpo] art. 62 n.ºs 3-4 (vigor 1900-01-01). Public consultation of at least 30 business days;
the regulator's opinion must be requested during it. -/
def art62_consultationValid (C : Cal) (start finish opinionRequest : Nat) : Bool :=
  decide (addC C.biz start 30 ≤ finish) && decide (start ≤ opinionRequest ∧ opinionRequest ≤ finish)

inductive Art62Step | inspection | instruction | decision
  deriving DecidableEq, Repr
inductive Art62Entity | gestora | titular
  deriving DecidableEq, Repr

/-- Source: DL 194/2009 [corpo] art. 62 n.º 8 (vigor 1900-01-01). The entidade gestora inspects and instructs
contraordenação proceedings against users; the entidade titular decides on the coimas. -/
def art62_competent : Art62Step → Art62Entity
  | .inspection => .gestora
  | .instruction => .gestora
  | .decision => .titular

end Law.Acts.DL_194_2009.P013
