import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 75-B/2020 (Orçamento do Estado para 2021), Capítulo IX (health, transport, environment, accounts)

## Articles formalized
* 291: extraordinary COVID-19 risk subsidy: eligibility (n.º 1), 20 % of base pay capped at 50 % IAS (n.º 2),
  monthly accrual with proration (n.º 3), and the 2021 extension to other essential-service workers at 10 % per day
  worked with the same monthly cap (n.º 4).
* 297: public-health vacancies filled by 31-03-2021 by CTFP por tempo indeterminado; new competitions only if needed.
* 299: launch windows (May/June, October/November) of the 2021 recruitment competitions for new specialists, and the
  30-day limit after homologation of the final list.
* 300: exceptional access competition by 30-06-2021 (internos without access since 2015 for lack of capacity),
  priority specialties, formative suitability requirement.
* 301, 302: capitation payment (workers in SIIAL on 01-01-2021 × 31,22 % of SNS per-capita cost) and its collection
  by retention up to a cap, with arrears carried forward.
* 304: AML transfer of 31 225 005 €, sequential deduction waterfall (FEF, IRS, IVA, derrama, IMI), monthly
  duodécimos by day 15.
* 305: PART financing (198 600 000 € = 138 600 000 € + 60 000 000 €) and the additional up to 130 000 000 €.
* 308: asbestos removal financing by the FRCP: eligibility, total eradication, 30-day decision, contract condition,
  non-repayable share caps by priority (100/80/70 %), repayable remainder, early execution of Priority 1.
* 309 n.º 3: transfer to the Fundo Ambiental capped at 32 000 000 € in 2021.
* 312, 317, 327: caps of 50 000 €, 2 000 000 € and 10 000 000 €.
* 321: products covered by the microbead ban (< 5 mm), deadlines 01-07-2021 and +90 days.
* 328: 2021 top-up of 0,06 €/l for small users of coloured diesel (≤ 2000 l/year).
* 329: retired rolling-stock workers: pension plus up to 75 % of the reference remuneration; effects from
  01-02-2021 for ongoing situations.
* 333: 2021 fuel subsidy for small-scale fishing (gasoline and LPG), regulation within 30 days.
* 340: transfers to DGAV (1 500 000 € + 3 500 000 €).
* 345: 100 000 € for sterilisation; up to 2000 € per association.
* 349: Tribunal de Contas certification / opinion by 30 June of the following year.
* 350: 2020 accounts regime, CGA deadline 31-05-2021.
* 352: Entidade para a Transparência: installations and designation within 60 days of entry into force.
* 353: large fires (≥ 4500 ha or ≥ 10 % of the concelho), exemptions and exclusions from prior control.

Triaged: 343 (one-year mandate to ICNF limited to 2021).

## Modelling choices and readings
* Money in cents, rates in milli-percent; `Cents × Rate` kept exact (units of 10⁻⁵ cent). IAS, the SNS per-capita
  cost, the Lei 73/2013 art. 39 retention cap and the CIEC tax rates are parameters (not read here).
* Entry into force: art. 445 (2021-01-01). Periods "no prazo de N dias após a entrada em vigor" are counted as
  calendar days from 2021-01-01 (`Date.addDays`), and an end on a Sunday or holiday passes to the
  next working day (`passaFim`); the statute does not fix the counting rule.
* 291 n.º 2: «bimestralmente» sets no months; the even months are a choice (`isPaymentMonth291`).
* 291 n.º 3: the proration applies to the monthly subsidy after the cap (`accrued291`). The other
  reading: the 20 % are prorated and the cap applies to the result (`accrued291CapLast`).
* 308 n.º 3: the building must be one of those of n.º 1: public or private domain of the State, or
  property of a public institute or State public enterprise (an input).
* 291 n.º 1 "pago até 12 meses por ano" is redundant (a year has 12 months); not encoded. n.º 3 proration is the
  share of days worked in the month, floored (the text does not say how to round). n.º 4 "10 % da retribuição base
  relativamente aos dias em que prestem efetivamente funções" is read as 10 % of the base pay attributable to the
  days worked (an input: the per-day value is left to the portaria). `n4_eq_n2_when_cap_binds`: from 5 × IAS base
  pay, both regimes pay the same 50 % IAS for a full month; `n4_le_n2` otherwise n.º 4 never pays more.
* 299: "lançados ... nos meses de maio ou junho e outubro ou novembro, mas nunca depois de decorrido o prazo de 30
  dias sobre a homologação". Read together, a homologation on 1 March rules out the normal season
  (`conjunctive_impossible_early_homologation`); read with the 30-day limit prevailing ("mas nunca"), the
  competition is simply launched earlier. Both readings are encoded; `readings299_differ`. Not reported as a finding:
  the "mas nunca" wording plausibly resolves it in favour of the 30-day limit.
* 301/302: identical formulas for mainland and islands (`capitation302_eq_capitation301`). Retention per period is
  `min(due + arrears, cap)`, the rest is carried to the next retentions.
* 304 n.º 5: the per-municipality table is "(ver documento original)" in the DB (data gap); each municipality's
  share is an input. The waterfall is applied per municipality to its share (n.º 3 "por dedução às transferências
  para cada um dos municípios"); `waterfall_sum` shows it deducts exactly min(share, total available) for
  non-negative inputs. `duodecimo304_exact`: the annual amount splits into 12 equal monthly amounts to the cent.
* 308 n.º 6 "até 100 % / 80 % / 70 %" are caps on the non-repayable share of the financial contribution; n.º 7 the
  rest of the contribution is repayable. The 30-day decision period runs from the application date.
* 328: the top-up applies to all litres of an eligible user; `cliff328` shows the drop from 120 € to 0 at 2001 l.
* 353 n.º 2: `largeFire_iff_min`: the fire is large iff 10 × burnt area ≥ min(concelho area, 45 000 ha), i.e. the
  10 % criterion only matters for concelhos under 45 000 ha. For a fire spanning several concelhos, "do concelho
  atingido" is read per concelho (any one suffices) — an input choice.
* 304 n.º 7, 321 n.º 2, 333 n.º 3 and 349: an end or date on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`).
* 299 (the opening of the competition) and 308 n.º 4 (the decision of the managing committee) run in
  an administrative procedure: working days (Código do Procedimento Administrativo, art. 87,
  `cpaEnd`). The other reading: consecutive days.
* The end of art. 352 (2 March 2021) and the fixed dates of arts. 297, 300, 321 n.º 1 and 350 pass
  the same way (`passaFim`); all of them fall on working days.

## Findings
None.

## Left out
Purely programmatic parts (300 n.º 2, 305 n.º 4, 308 n.º 8-9, 309 n.º 1-2, 312 n.º 2-3, 343) and the per-municipality
table of 304 n.º 5 (data gap).
-/

namespace Law.Acts.Lei_75_B_2020.P047
open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Source: Lei 75-B/2020 [decreto] art. 445 (vigor 1900-01-01). Entry into force of the law: 1 January 2021. -/
def entryIntoForce : Date := ⟨2021, 1, 1⟩

/-! ## Art. 291 — extraordinary COVID-19 risk subsidy -/

/-- Facts of n.º 1 about a health professional. -/
structure RiskWorker where
  /-- SNS / Ministry of Health service, INEM, or other health professional in emergency response / transport. -/
  coveredService : Bool
  /-- CTFP or contrato de trabalho. -/
  employmentContract : Bool
  /-- acts directly and mainly related to suspected or infected COVID-19 patients. -/
  directMainlyCovid : Bool
  permanent : Bool
  dedicatedArea : Bool

/-- Source: Lei 75-B/2020 [decreto] art. 291 n.º 1 (vigor 1900-01-01). Entitlement while the pandemic emergency,
calamity or contingency situation persists. -/
def eligible291 (w : RiskWorker) (pandemicStateInForce : Bool) : Bool :=
  w.coveredService && w.employmentContract && w.directMainlyCovid && w.permanent && w.dedicatedArea &&
    pandemicStateInForce

/-- Source: Lei 75-B/2020 [decreto] art. 291 n.º 2 (vigor 1900-01-01). Monthly subsidy: 20 % of base pay, capped at
50 % of IAS (units of 10⁻⁵ cent). -/
def monthly291 (base ias : Cents) : Int := min (scaled base 20000) (scaled ias 50000)

/-- Source: Lei 75-B/2020 [decreto] art. 291 n.º 3 (vigor 1900-01-01). Accrues monthly; prorated by days worked in
dedicated areas when less than a full month (floored). -/
def accrued291 (base ias : Cents) (daysWorked monthDays : Nat) : Int :=
  if daysWorked ≥ monthDays then monthly291 base ias
  else monthly291 base ias * daysWorked / monthDays

/-- The other reading of n.º 3: the 20 % are prorated, and the cap applies to the result.

Source: Lei 75-B/2020 [decreto] art. 291 n.º 2, n.º 3 (vigor 1900-01-01). -/
def accrued291CapLast (base ias : Cents) (daysWorked monthDays : Nat) : Int :=
  if daysWorked ≥ monthDays then monthly291 base ias
  else min (scaled base 20000 * daysWorked / monthDays) (scaled ias 50000)

/-- Base pay of 3 000 €, IAS of 438,81 € and half a month: 109,70 € or 219,41 € (units of 10⁻⁵
cent). -/
example : accrued291 300000 43881 15 30 = 1097025000 ∧
    accrued291CapLast 300000 43881 15 30 = 2194050000 := by
  decide

/-- The text only says «bimestralmente»; the even months are a choice of this module.

Source: Lei 75-B/2020 [decreto] art. 291 n.º 2 (vigor 1900-01-01). -/
def isPaymentMonth291 (m : Nat) : Bool := m % 2 == 0

/-- Source: Lei 75-B/2020 [decreto] art. 291 n.º 4 (vigor 1900-01-01). 2021 extension to other essential-service
workers (DL 10-A/2020 art. 10): 10 % of the base pay for the days actually worked, monthly cap 50 % IAS. -/
def essential291 (year : Nat) (baseForDaysWorked ias : Cents) : Int :=
  if year = 2021 then min (scaled baseForDaysWorked 10000) (scaled ias 50000) else 0

/-- The n.º 2 cap binds exactly from a base pay of 2,5 × IAS. -/
theorem cap291_binds_iff (b i : Cents) : monthly291 b i = scaled i 50000 ↔ 5 * i ≤ 2 * b := by
  unfold monthly291 scaled; simp only [Cents, Rate] at *; omega

/-- For a full month, n.º 4 never pays more than n.º 2 (same base, non-negative). -/
theorem n4_le_n2 (b i : Cents) (hb : 0 ≤ b) : essential291 2021 b i ≤ monthly291 b i := by
  unfold essential291 monthly291 scaled; simp only [Cents, Rate, if_pos] at *; omega

/-- From 5 × IAS, both regimes pay the same 50 % IAS for a full month. -/
theorem n4_eq_n2_when_cap_binds (b i : Cents) (h : 5 * i ≤ b) (hi : 0 ≤ i) :
    essential291 2021 b i = monthly291 b i := by
  unfold essential291 monthly291 scaled; simp only [Cents, Rate, if_pos] at *; omega

/-! ## Art. 297 — public-health vacancies -/

/-- Source: Lei 75-B/2020 [decreto] art. 297 n.º 2 (vigor 1900-01-01). Vacancy filled in time: CTFP por tempo
indeterminado concluded by 31-03-2021. -/
def filled297 (contractDate : Date) (ctfpIndeterminate : Bool) : Bool :=
  ctfpIndeterminate && decide (contractDate ≤ passaFim ⟨2021, 3, 31⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 297 n.º 3 (vigor 1900-01-01). Recruitment reserves from earlier final lists
are always available; a new competition only when it proves necessary. -/
def recruitmentAllowed297 (fromReserve newCompetition necessary : Bool) : Bool :=
  fromReserve || (newCompetition && necessary)

/-! ## Art. 299 — competitions for new specialists -/

inductive Season | normal | special
  deriving DecidableEq, Repr

/-- The month window of each season in 2021. -/
def inWindow299 : Season → Date → Bool
  | .normal, d => d.y == 2021 && (d.m == 5 || d.m == 6)
  | .special, d => d.y == 2021 && (d.m == 10 || d.m == 11)

/-- Source: Lei 75-B/2020 [decreto] art. 299 (vigor 1900-01-01). Last day to open the competition:
the 30th working day after `homologation`, the day of the homologation and posting of the final
list («sobre a homologação e afixação»): if the list is posted later, the day of the posting. -/
def fimPrazo299 (homologation : Date) : Date :=
  Date.ofDays (cpaEnd calendario false homologation.toDays 30)

/-- Homologation on 3 May 2021: the 30th working day is 16 June. -/
example : fimPrazo299 ⟨2021, 5, 3⟩ = ⟨2021, 6, 16⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 299 (vigor 1900-01-01). Conjunctive reading: launched in the season's months
and never later than 30 days after homologation of the final classification list. -/
def launchOk299 (s : Season) (launch homologation : Date) : Bool :=
  inWindow299 s launch && decide (launch ≤ fimPrazo299 homologation)

/-- Source: Lei 75-B/2020 [decreto] art. 299 (vigor 1900-01-01). Reading where the 30-day limit prevails ("mas
nunca"): the window applies only if it can still be met within the 30 days. -/
def launchOk299Prevailing (s : Season) (launch homologation : Date) (windowReachable : Bool) : Bool :=
  decide (launch ≤ fimPrazo299 homologation) && (!windowReachable || inWindow299 s launch)

/-- With homologation on 1 March 2021, no date satisfies the conjunctive reading for the normal season. -/
theorem conjunctive_impossible_early_homologation (launch : Date) :
    launchOk299 .normal launch ⟨2021, 3, 1⟩ = false := by
  have h : fimPrazo299 ⟨2021, 3, 1⟩ = ⟨2021, 4, 13⟩ := by decide +kernel
  unfold launchOk299 inWindow299
  rw [h]
  cases launch with
  | mk y m d =>
    by_cases hy : y = 2021
    · by_cases hm : m = 5 ∨ m = 6
      · have hk : ¬ (Date.key ⟨y, m, d⟩ ≤ Date.key ⟨2021, 4, 13⟩) := by
          simp only [Date.key]
          omega
        have : decide ((⟨y, m, d⟩ : Date) ≤ ⟨2021, 4, 13⟩) = false := decide_eq_false hk
        rw [this]; simp
      · have h1 : (m == 5) = false := by simp; omega
        have h2 : (m == 6) = false := by simp; omega
        simp [h1, h2]
    · have : (y == 2021) = false := by simp [hy]
      simp [this]

theorem readings299_differ :
    launchOk299 .normal ⟨2021, 3, 20⟩ ⟨2021, 3, 1⟩ = false ∧
    launchOk299Prevailing .normal ⟨2021, 3, 20⟩ ⟨2021, 3, 1⟩ false = true := by decide +kernel

/-! ## Art. 300 — exceptional access to specialised training -/

/-- Source: Lei 75-B/2020 [decreto] art. 300 n.º 1 (vigor 1900-01-01). Eligible: interno who, in 2015 or later, had
no access for lack of training capacity; competition held by 30-06-2021. -/
def eligible300 (yearWithoutAccess : Nat) (lackOfCapacity : Bool) : Bool :=
  lackOfCapacity && 2015 ≤ yearWithoutAccess

/-- Source: Lei 75-B/2020 [decreto] art. 300 n.º 1 (vigor 1900-01-01). Deadline of the exceptional competition. -/
def competitionTimely300 (d : Date) : Bool := decide (d ≤ passaFim ⟨2021, 6, 30⟩)

inductive Specialty | mgf | anestesiologia | obstetriciaGinecologia | pediatria | other
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 300 n.º 3 (vigor 1900-01-01). Priority specialties ("designadamente":
non-exhaustive, so others with the greatest shortage also qualify). -/
def priority300 (s : Specialty) (greatestShortage : Bool) : Bool :=
  match s with
  | .other => greatestShortage
  | _ => true

/-- Source: Lei 75-B/2020 [decreto] art. 300 n.º 4 (vigor 1900-01-01). New vacancies still require formative
suitability under the Regulamento do Internato Médico. -/
def vacancyValid300 (formativeSuitability : Bool) : Bool := formativeSuitability

/-! ## Arts. 301 and 302 — capitation payments of local authorities -/

/-- Source: Lei 75-B/2020 [decreto] art. 301 n.º 2 (vigor 1900-01-01). Amount owed to ACSS: SIIAL workers on
01-01-2021 × 31,22 % of the SNS per-capita cost (units of 10⁻⁵ cent). -/
def capitation301 (workers : Nat) (perCapitaCost : Cents) : Int := (workers : Int) * scaled perCapitaCost 31220

/-- Source: Lei 75-B/2020 [decreto] art. 302 n.º 2 (vigor 1900-01-01). Amount owed to the regional health services:
same formula for the autonomous regions. -/
def capitation302 (workers : Nat) (perCapitaCost : Cents) : Int := (workers : Int) * scaled perCapitaCost 31220

/-- Source: Lei 75-B/2020 [decreto] art. 301 n.º 3 (vigor 1900-01-01). Retention by DGAL in a period, up to the cap of
Lei 73/2013 art. 39 (parameter); returns (retained, carried to later retentions). Same rule in art. 302 n.º 3. -/
def retention301 (due arrears cap : Int) : Int × Int :=
  let owed := due + arrears
  let r := max 0 (min owed cap)
  (r, owed - r)

/-- Source: Lei 75-B/2020 [decreto] art. 302 n.º 3 (vigor 1900-01-01). Retention for the regional health services. -/
def retention302 (due arrears cap : Int) : Int × Int := retention301 due arrears cap

theorem capitation302_eq_capitation301 : capitation302 = capitation301 := rfl

theorem retention_conserves (due arrears cap : Int) :
    (retention301 due arrears cap).1 + (retention301 due arrears cap).2 = due + arrears := by
  unfold retention301; simp only; omega

theorem retention_le_cap (due arrears cap : Int) (h : 0 ≤ cap) :
    (retention301 due arrears cap).1 ≤ cap := by
  unfold retention301; simp only; omega

/-! ## Art. 304 — AML transport authority -/

/-- Source: Lei 75-B/2020 [decreto] art. 304 n.º 2 (vigor 1900-01-01). Global transfer to the AML in 2021:
31 225 005 €. -/
def aml304 : Cents := 3122500500

/-- Source: Lei 75-B/2020 [decreto] art. 304 n.º 3 (vigor 1900-01-01). Sequential deduction from a municipality's
transfers, in the order FEF, IRS share, IVA share, derrama, IMI, until the amount needed is exhausted. -/
def waterfall304 : Int → List Int → List Int
  | _, [] => []
  | need, a :: as => let d := min need a; d :: waterfall304 (need - d) as

def sumL : List Int → Int
  | [] => 0
  | a :: as => a + sumL as

theorem waterfall_sum (need : Int) (avail : List Int) (hn : 0 ≤ need) (ha : ∀ a ∈ avail, 0 ≤ a) :
    sumL (waterfall304 need avail) = min need (sumL avail) := by
  induction avail generalizing need with
  | nil => simp [waterfall304, sumL]; omega
  | cons a as ih =>
    have ha0 : 0 ≤ a := ha a (by simp)
    have has : ∀ x ∈ as, 0 ≤ x := fun x hx => ha x (by simp [hx])
    have hs : 0 ≤ sumL as := by
      clear ih ha
      induction as with
      | nil => simp [sumL]
      | cons b bs ihb =>
        simp [sumL]
        have := has b (by simp)
        have := ihb (fun x hx => has x (by simp [hx]))
        omega
    simp only [waterfall304, sumL]
    rw [ih (need - min need a) (by omega) has]
    omega

/-- Source: Lei 75-B/2020 [decreto] art. 304 n.º 7 (vigor 1900-01-01). Monthly duodécimo, due by day 15 of each month. -/
def duodecimo304 : Cents := aml304 / 12

/-- Source: Lei 75-B/2020 [decreto] art. 304 n.º 7 (vigor 1900-01-01). Payment due date of month `m` of 2021. -/
def dueDate304 (m : Nat) : Date := passaFim ⟨2021, m, 15⟩

/-- 15 August 2021 is a Sunday. -/
example : dueDate304 8 = ⟨2021, 8, 16⟩ := by decide +kernel

theorem duodecimo304_exact : 12 * duodecimo304 = aml304 := by decide

/-! ## Art. 305 — PART -/

/-- Source: Lei 75-B/2020 [decreto] art. 305 n.º 1 (vigor 1900-01-01). PART financing: consigned revenue
138 600 000 € plus Fundo Ambiental balances 60 000 000 €; stated total 198 600 000 €. -/
def partConsigned : Cents := 13860000000
def partBalances : Cents := 6000000000
/-- Source: Lei 75-B/2020 [decreto] art. 305 n.º 1 (vigor 1900-01-01). Stated total. -/
def partTotal : Cents := 19860000000

/-- Source: Lei 75-B/2020 [decreto] art. 305 n.º 3 (vigor 1900-01-01). Additional transfer: balances up to
30 000 000 € plus consigned revenue up to 100 000 000 €, overall up to 130 000 000 €. -/
def partAdditional (balances consigned : Cents) : Cents :=
  min (max balances 0) 3000000000 + min (max consigned 0) 10000000000

theorem partTotal_consistent : partConsigned + partBalances = partTotal := by decide

theorem partAdditional_le (b c : Cents) : partAdditional b c ≤ 13000000000 := by
  unfold partAdditional; simp only [Cents] at *; omega

/-! ## Art. 308 — asbestos removal -/

inductive Priority | p1 | p2 | p3
  deriving DecidableEq, Repr

/-- Eligible beneficiary: public entity managing a building of n.º 1 (`propertyOfN1`: domain of
the State, or property of a public institute or State public enterprise), currently occupied, for
asbestos removal (amount, FRCP contribution and other funds irrelevant), with total eradication.

Source: Lei 75-B/2020 [decreto] art. 308 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). -/
def eligible308 (publicManager propertyOfN1 occupied removalPurpose totalEradication : Bool) :
    Bool :=
  publicManager && propertyOfN1 && occupied && removalPurpose && totalEradication

/-- A municipality with asbestos in an occupied municipal building is not a beneficiary. -/
example : eligible308 true false true true true = false := by decide

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 6 (vigor 1900-01-01). Cap on the non-repayable share by priority. -/
def grantCap308 : Priority → Rate
  | .p1 => 100000
  | .p2 => 80000
  | .p3 => 70000

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 6 (vigor 1900-01-01). Non-repayable amount within the cap. -/
def grantOk308 (p : Priority) (contribution grant : Cents) : Prop :=
  0 ≤ grant ∧ grant * 100000 ≤ contribution * grantCap308 p

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 7 (vigor 1900-01-01). The rest of the contribution is repayable. -/
def repayable308 (contribution grant : Cents) : Cents := contribution - grant

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 4 (vigor 1900-01-01). Decision notified within 30
(working) days of the application. -/
def decisionDeadline308 (application : Date) : Date :=
  Date.ofDays (cpaEnd calendario false application.toDays 30)

/-- Application of 1 June 2021: the 30th working day is 15 July. -/
example : decisionDeadline308 ⟨2021, 6, 1⟩ = ⟨2021, 7, 15⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 5 (vigor 1900-01-01). Contribution attributed only once the
financing contract is concluded. -/
def attributed308 (approved contractSigned : Bool) : Bool := approved && contractSigned

/-- Source: Lei 75-B/2020 [decreto] art. 308 n.º 10 (vigor 1900-01-01). Only Priority 1 may be executed in advance
from own appropriations, still subject to the application of n.º 4. -/
def earlyExecution308 (p : Priority) (applicationFiled : Bool) : Bool := p == .p1 && applicationFiled

theorem grantCap308_monotone : grantCap308 .p3 ≤ grantCap308 .p2 ∧ grantCap308 .p2 ≤ grantCap308 .p1 := by decide

/-- Priority 1 can be fully non-repayable; Priority 3 leaves at least 30 % repayable. -/
theorem p3_repayable_at_least (c g : Cents) (h : grantOk308 .p3 c g) : repayable308 c g * 100 ≥ c * 30 := by
  simp only [grantOk308, grantCap308] at h; unfold repayable308; simp only [Cents] at *; omega

/-! ## Art. 309 n.º 3, 312, 317, 327 — capped transfers -/

/-- Source: Lei 75-B/2020 [decreto] art. 309 n.º 3 (vigor 1900-01-01). In 2021, collections from heating/road diesel
harmonisation transferred to the Fundo Ambiental up to 32 000 000 €. -/
def fundoAmbiental309 (year : Nat) (collected : Cents) : Cents :=
  if year = 2021 then max 0 (min collected 3200000000) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 312 n.º 1 (vigor 1900-01-01). Transfer to APA up to 50 000 €. -/
def transferOk312 (amount : Cents) : Bool := decide (0 ≤ amount ∧ amount ≤ 5000000)

/-- Source: Lei 75-B/2020 [decreto] art. 317 (vigor 1900-01-01). Fundo Ambiental support to municipalities for the
Biowaste Strategy, up to 2 000 000 € in total. -/
def supportOk317 (totalSupport : Cents) : Bool := decide (0 ≤ totalSupport ∧ totalSupport ≤ 200000000)

/-- Source: Lei 75-B/2020 [decreto] art. 327 (vigor 1900-01-01). In 2021, ISP revenue on coloured diesel consigned to
the PDR 2020 / Mar 2020 national counterpart up to 10 000 000 €. -/
def consigned327 (year : Nat) (revenue : Cents) : Cents :=
  if year = 2021 then max 0 (min revenue 1000000000) else 0

/-! ## Art. 321 — plastic microbeads -/

inductive Product321 | cosmetic | personalHygiene | detergent | cleaning | other
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 321 n.º 1 (vigor 1900-01-01). Product covered by the ban: listed category
containing synthetic plastic microbeads of size below 5 mm (size in micrometres). -/
def banned321 (p : Product321) (hasPlasticMicrobeads : Bool) (particleMicrons : Nat) : Bool :=
  p != .other && hasPlasticMicrobeads && particleMicrons < 5000

/-- Source: Lei 75-B/2020 [decreto] art. 321 n.º 1 (vigor 1900-01-01). Ban determined by 1 July 2021. -/
def banTimely321 (d : Date) : Bool := decide (d ≤ passaFim ⟨2021, 7, 1⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 321 n.º 2 (vigor 1900-01-01). Regulation within 90 days after the ban norms
enter into force. -/
def regulationDeadline321 (normsInForce : Date) : Date := passaFim (normsInForce.addDays 90)

/-- The 90th day, 3 October 2021, is a Sunday. -/
example : regulationDeadline321 ⟨2021, 7, 5⟩ = ⟨2021, 10, 4⟩ := by decide +kernel

/-! ## Art. 328 — coloured diesel top-up -/

inductive User328 | smallFarmer | familyFarming | smallAquaculture | smallFishing | other
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 328 (vigor 1900-01-01). In 2021, eligible small users with annual
consumption up to 2000 l receive 0,06 € per litre (cents). -/
def topUp328 (year : Nat) (u : User328) (litres : Nat) : Cents :=
  if year = 2021 ∧ u ≠ .other ∧ litres ≤ 2000 then 6 * (litres : Int) else 0

theorem cliff328 : topUp328 2021 .smallFishing 2000 = 12000 ∧ topUp328 2021 .smallFishing 2001 = 0 := by decide

theorem topUp328_le : ∀ y u l, topUp328 y u l ≤ 12000 := by
  intro y u l; unfold topUp328; split
  · rename_i h; have := h.2.2; simp only [Cents] at *; omega
  · simp only [Cents]; omega

/-! ## Art. 329 — retired rolling-stock maintenance workers -/

/-- Source: Lei 75-B/2020 [decreto] art. 329 n.º 1 (vigor 1900-01-01). Pension kept, plus up to 75 % of the
remuneration of the category / position held at retirement. -/
def extraPayOk329 (referenceRemuneration extra : Cents) : Prop :=
  0 ≤ extra ∧ extra * 100000 ≤ referenceRemuneration * 75000

/-- Source: Lei 75-B/2020 [decreto] art. 329 n.º 2 (vigor 1900-01-01). Ongoing situations, upon declaration, from the
first day of the month after entry into force. -/
def effectsFrom329 : Date :=
  if entryIntoForce.m = 12 then ⟨entryIntoForce.y + 1, 1, 1⟩ else ⟨entryIntoForce.y, entryIntoForce.m + 1, 1⟩

theorem effectsFrom329_val : effectsFrom329 = ⟨2021, 2, 1⟩ := by decide

/-! ## Art. 333 — fuel subsidy for small-scale fishing -/

/-- Source: Lei 75-B/2020 [decreto] art. 333 n.º 1 (vigor 1900-01-01). In 2021, until the regime of Lei 114/2017
art. 220 n.º 3 is approved, discount on gasoline (n.º 2: and LPG) equal per litre to the reduction of the rate on
fishing diesel (CIEC art. 93 n.º 3 b), parameter in cents per litre). -/
def fishingDiscount333 (year : Nat) (regimeApproved : Bool) (dieselReductionPerLitre : Cents) (litres : Nat) :
    Cents :=
  if year = 2021 ∧ regimeApproved = false then dieselReductionPerLitre * litres else 0

/-- Source: Lei 75-B/2020 [decreto] art. 333 n.º 3 (vigor 1900-01-01). Regulating portaria within 30 days of entry
into force. -/
def regulationDeadline333 : Date := passaFim (entryIntoForce.addDays 30)

/-- 31 January 2021 is a Sunday. -/
example : regulationDeadline333 = ⟨2021, 2, 1⟩ := by decide +kernel

/-! ## Art. 340 — DGAV -/

/-- Source: Lei 75-B/2020 [decreto] art. 340 a) (vigor 1900-01-01). From the Fundo Ambiental: 1 500 000 € for
recognising municipal veterinarians in the 142 concelhos lacking it. -/
def dgavA : Cents := 150000000
/-- Source: Lei 75-B/2020 [decreto] art. 340 b) (vigor 1900-01-01). From IFAP: 3 500 000 € for 100 senior
technicians/inspectors and 100 assistants plus technical means. -/
def dgavB : Cents := 350000000

theorem dgav_total : dgavA + dgavB = 500000000 := by decide

/-! ## Art. 345 — animal welfare associations -/

/-- Source: Lei 75-B/2020 [decreto] art. 345 b) (vigor 1900-01-01). In 2021, reimbursement of veterinary expenses up
to 2000 € per legally constituted association (a: plus a global 100 000 € for sterilisation). -/
def reimbursement345 (year : Nat) (legallyConstituted : Bool) (expenses : Cents) : Cents :=
  if year = 2021 ∧ legallyConstituted = true then max 0 (min expenses 200000) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 345 a) (vigor 1900-01-01). Global sterilisation transfer. -/
def sterilisation345 : Cents := 10000000

/-! ## Arts. 349, 350, 352 — accounts and the Entidade para a Transparência -/

/-- Source: Lei 75-B/2020 [decreto] art. 349 n.º 1 (vigor 1900-01-01). Certification (n.º 2: opinion) of the accounts
of year `y` of elected sovereign bodies by 30 June of year `y + 1`. -/
def certificationDeadline349 (y : Nat) : Date := passaFim ⟨y + 1, 6, 30⟩

/-- 30 June 2024 is a Sunday. -/
example : certificationDeadline349 2023 = ⟨2024, 7, 1⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 350 n.º 2 (vigor 1900-01-01). 2020 accounts of SNC-AP entities may follow the
regime used for the 2019 accounts (n.º 1: DL 192/2015 art. 10 n.º 2 dispensation extended to serviços integrados). -/
def may2019Regime350 (accountsYear : Nat) (sncApSubject : Bool) : Bool := accountsYear == 2020 && sncApSubject

/-- Source: Lei 75-B/2020 [decreto] art. 350 n.º 3 (vigor 1900-01-01). CGA 2020 accounts by 31 May 2021. -/
def cgaTimely350 (filed : Date) : Bool := decide (filed ≤ passaFim ⟨2021, 5, 31⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 352 n.º 1 (vigor 1900-01-01). Installations (and, n.º 2, designation of
members by the Tribunal Constitucional) within 60 days of entry into force. -/
def deadline352 : Date := passaFim (entryIntoForce.addDays 60)

/-- Source: Lei 75-B/2020 [decreto] art. 352 n.º 4 (vigor 1900-01-01). The initial mandate runs from the start date
set by the Tribunal Constitucional (n.º 3), not from designation. -/
def mandateStart352 (_designation startDetermined : Date) : Date := startDetermined

theorem deadline352_val : deadline352 = ⟨2021, 3, 2⟩ := by decide +kernel

/-! ## Art. 353 — prior control by the Tribunal de Contas -/

/-- Source: Lei 75-B/2020 [decreto] art. 353 n.º 2 (vigor 1900-01-01). Large rural fire: burnt area ≥ 4500 ha or
≥ 10 % of the concelho's area (areas in m²). -/
def largeFire353 (burnt concelho : Nat) : Bool := 45000000 ≤ burnt || concelho ≤ 10 * burnt

/-- Source: Lei 75-B/2020 [decreto] art. 353 n.º 1 (vigor 1900-01-01). A large fire is an unforeseeable event for CCP
art. 24 n.º 1 c), to the extent strictly necessary and for imperative urgency. -/
def unforeseeable353 (burnt concelho : Nat) (strictlyNecessary imperativeUrgency : Bool) : Bool :=
  largeFire353 burnt concelho && strictlyNecessary && imperativeUrgency

inductive Procurement353
  | fireCombat | pngifr | forcesAbroadLogistics | schoolDigitalisation | other
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 353 n.º 3 (vigor 1900-01-01). Procurement exempt from prior control. -/
def exempt353 (p : Procurement353) : Bool := p != .other

/-- Source: Lei 75-B/2020 [decreto] art. 353 n.º 4 (vigor 1900-01-01). Acts outside prior control: decentralisation
transfers (a), local contract-programmes / delegation acts (b), intermunicipal / parish delegation (c). -/
def excluded353 (decentralisation localContractProgramme delegationContract : Bool) : Bool :=
  decentralisation || localContractProgramme || delegationContract

/-- The two criteria collapse to one: 10 × burnt ≥ min(concelho, 45 000 ha). -/
theorem largeFire_iff_min (b c : Nat) : largeFire353 b c = true ↔ min c 450000000 ≤ 10 * b := by
  unfold largeFire353; simp only [Bool.or_eq_true, decide_eq_true_eq]; omega

end Law.Acts.Lei_75_B_2020.P047
