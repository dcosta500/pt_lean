import Law.Common

/-!
# DLR 21/2005/A (Azores): support for building own permanent housing and controlled-cost housing (batch 007)

## Articles formalized
* 2 (formas de apoio): the six forms of support, free cession of projects (n.º 2), non-cumulation with chapters V
  and VIII of DLR 14/95/A (n.º 3, an input), the 5 000 € ceiling of al. f) and its dependence on art. 8 (n.º 4).
* 3 (conceitos): composition of the agregado familiar (b), disability threshold of 60 % (c), the rendimento mensal
  bruto as annual income / 12 (d).
* 5 (áreas): area limits per dwelling (RGEU minimum, annex I maximum as parameters), the up-to-20 % margin for
  single-family houses, the 3 % / 10 % margins for multi-family buildings, the 20 % cap on social equipment and
  commercial space.
* 8 (condições de acesso): the five cumulative conditions, the exception of n.º 2, the rustic-land limits of
  al. c) and n.º 3 (regulatory values as parameters) and the income ceiling of al. d) with the annex II coefficients
  (annex II read from the DB and defined locally).
* 9 (presunção de rendimentos): presumed income of one regional minimum wage, the rebuttal cases of n.º 2 and the
  "at most one domestic" rule, applied over a household.
* 19 (inalienabilidade): 10-year lock, its start date, lifting against payment, automatic cessation on death or
  invalidity, caducity on enforcement sale (payment still owed).
* 21 (obrigações): which obligations bind which party, and the deadlines (6 months, 3 years, 30 days), with the
  extension of n.º 8.
* 23 (resolução do contrato de cessão): the 70 % ceiling, priority of mortgage creditors, effect date.
* 24 (preferência e preço): when the Region has a pre-emption right, when it yields (tenant, cooperative), the
  exemptions of n.º 8, the 30-year price cap and the price-update formula of n.º 5-6.
* 25 (regulamentação): 90-day deadline from a caller-given start date.

## Modelling choices and readings
* Money in cents (`Cents`), annex II coefficients in tenths (3,6 = `36`). Rmb is kept exact: `Rmb < L` is
  checked as `10 · annual < 12 · n · coef · IAS`.
* Judgment facts (capacidade financeira, motivos atendíveis, casos excepcionais, prova) are `Bool` inputs. Values
  "a fixar em diploma regulamentar" or by portaria (rustic-land areas, lifting fee, f) amount, unifamiliar margin)
  are parameters.
* Months/years are added on the calendar with the day clamped to the month's end (`addMonths`); a modelling choice.
* 3 b): "colaterais até ao 3.º grau e afins": we read "afins" as unbounded in degree; the other reading bounds them to
  the 3rd degree. The readings differ exactly for affines of degree ≥ 4 (`affine_readings_differ`).
* 5 n.º 3: the "salvo em casos excepcionais" exception is read as lifting the 10 % per-dwelling cap (nearest
  antecedent), not the 3 % total margin. Annex I (maximum areas) is "ver tabela no documento original" in the DB,
  so its values are a parameter.
* 8 n.º 1 d): the IAS is that "do ano a que aquele se reporta", i.e. of the year of the incomes (art. 3 d): the
  calendar year before the application). The caller passes that IAS.
* 9 n.º 1: "não faça prova dos mesmos ou de estar incapacitado ... ou reformado" read as: proves neither. Art. 9
  speaks of the "rendimento anual bruto" while art. 3 d) defines only the monthly Rmb (= annual / 12): a
  terminological slip with no effect (note). Of several domestic members, the first in the list gets al. b).
* 19 n.º 1: the clause "no caso de se destinarem a habitação própria permanente do construtor ou a arrendamento" is
  read, as in the parallel art. 24 n.º 4, as choosing the start date (licence date), not as limiting the regime.
* 24 n.º 5: the annual update "à taxa prevista para o regime de renda condicionada" is modelled as compounding, with
  floor rounding each year (the text does not say how to round); the index revision is a caller-given ratio.
* 25: the article gives no dies a quo; the start date is a parameter.

## Theorems (no findings)
* `art2_f_le_cap`: al. f) never exceeds 5 000 €.
* `art8_limit_strictMono`: the annex II ceiling increases strictly with household size, though the per-person
  coefficient falls (one- and two-person households share 3,6).
* `art9_two_domestics`: two income-less domestic adults are presumed to earn one minimum wage, not zero.
* `art5_single_dwelling_cap_redundant`: in a one-dwelling building the 10 % cap is implied by the 3 % margin.
* `art21_start_after_completion`: the completion deadline runs from the cession, the start deadline from the
  municipal approval, so a late approval can put the start deadline after the completion deadline (only the
  extension of n.º 8 resolves it; a note, not a finding).
* `art23_cessionary_le_70`: the cessionary never receives more than 70 % of the investment.
* `art24_update_ge` / `art24_rented_le`: the annual update never lowers the price; n.º 6 never raises it.
* `art24_spouse_exempt`: transmissions to the spouse escape the pre-emption right in every case.

## Left out
Organisational parts: which department assesses (8 n.º 1, 24 n.º 7), the notary check (19 n.º 6), the oficioso
registration (19 n.º 5), the regulatory content of art. 25. The sanctions themselves (art. 22, outside the batch)
are not modelled.
-/

namespace Law.Acts.DLR_21_2005_A.P007

open Law

/-! ## Calendar helpers (modelling choice) -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (12·k months). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Article 2 — forms of support -/

/-- Source: DLR 21/2005/A [decreto] art. 2 n.º 1 (vigor 2026-01-04). The six forms of support, al. a) to f). -/
inductive Form
  | lotInfra        -- a) cedência de lotes infra-estruturados
  | landRaw         -- b) cedência de solos por infra-estruturar
  | lotProjects     -- c) cedência de projectos de loteamento e de infra-estruturas
  | typeProjects    -- d) cedência de projectos tipo de habitação
  | grantLand       -- e) comparticipação a fundo perdido (solos, infra-estruturas, projectos)
  | grantDesign     -- f) comparticipação a fundo perdido em projetos de arquitetura e especialidades
  deriving DecidableEq, Repr

/-- Source: DLR 21/2005/A [decreto] art. 2 n.º 2 (vigor 2026-01-04). The cession of projects of al. c) and d) is free. -/
def isFree : Form → Bool
  | .lotProjects | .typeProjects => true
  | _ => false

/-- Source: DLR 21/2005/A [decreto] art. 2 n.º 1 f) (vigor 2026-01-04). Ceiling of al. f): 5 000 €. -/
def capF : Cents := 500000

/-- Source: DLR 21/2005/A [decreto] art. 2 n.º 3 (vigor 2026-01-04). No support under this act for whoever
receives the support of chapters V or VIII of DLR 14/95/A (an input). -/
def notCumulatedWith1495 (receives1495_V_VIII : Bool) : Bool := !receives1495_V_VIII

/-- Source: DLR 21/2005/A [decreto] art. 2 n.º 1 f) e n.º 4 (vigor 2026-01-04). Amount of the al. f) grant: the
amount fixed by portaria, capped at 5 000 €, due only if the art. 8 conditions hold and n.º 3 does not exclude it. -/
def grantDesignAmount (portariaAmount : Cents) (art8ok receives1495_V_VIII : Bool) : Cents :=
  if art8ok && notCumulatedWith1495 receives1495_V_VIII then max 0 (min portariaAmount capF) else 0

theorem art2_f_le_cap (p : Cents) (a b : Bool) : grantDesignAmount p a b ≤ capF := by
  unfold grantDesignAmount capF; unfold Cents at *; split <;> omega

/-! ## Article 3 — definitions -/

/-- Kinds of relation to the anchor (couple of al. b) i), or single person of al. b) ii)). Degrees are civil degrees. -/
inductive Rel
  | spouseOrPartner           -- only for i)
  | ascendant (deg : Nat)
  | descendant (deg : Nat)
  | adoptedRestricted
  | fosterOrWard              -- menores confiados com vista a adopção ou em tutela
  | collateral (deg : Nat)
  | affine (deg : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 21/2005/A [decreto] art. 3 b) (vigor 2026-01-04). Whether a person belongs to the agregado familiar:
`couple` selects b) i); the relation must be listed and the person must live in comunhão de mesa e habitação.
"Afins" read without a degree limit. -/
def inHousehold (couple : Bool) (r : Rel) (sharesTableAndHome : Bool) : Bool :=
  sharesTableAndHome &&
  match r with
  | .spouseOrPartner => couple
  | .ascendant d | .descendant d => decide (d ≤ 2)
  | .adoptedRestricted | .fosterOrWard => true
  | .collateral d => decide (d ≤ 3)
  | .affine _ => true

/-- The other reading of art. 3 b): "até ao 3.º grau" also bounds "afins". -/
def inHouseholdAffBounded (couple : Bool) (r : Rel) (s : Bool) : Bool :=
  match r with
  | .affine d => s && decide (d ≤ 3)
  | _ => inHousehold couple r s

theorem affine_readings_differ (c : Bool) (r : Rel) :
    inHousehold c r true ≠ inHouseholdAffBounded c r true ↔ ∃ d, r = .affine d ∧ 4 ≤ d := by
  cases r <;> simp [inHousehold, inHouseholdAffBounded]
  omega

/-- Source: DLR 21/2005/A [decreto] art. 3 c) (vigor 2026-01-04). Pessoa portadora de deficiência: permanent
incapacity of at least 60 % (milli-percent). -/
def isDisabled (incapacity : Rate) : Bool := decide (60000 ≤ incapacity)

/-- Source: DLR 21/2005/A [decreto] art. 3 d) (vigor 2026-01-04). The Rmb is the household's gross income of the
previous calendar year divided by 12; kept exact as the pair (annual, 12): `rmbLt annual L` iff annual/12 < L. -/
def rmbLt (annualGross : Cents) (limit : Cents) : Bool := decide (annualGross < 12 * limit)

/-! ## Article 5 — areas -/

/-- Source: DLR 21/2005/A [decreto] art. 5 n.º 1 e n.º 2 (vigor 1900-01-01). Single-family house: at least the RGEU
minimum, at most the annex I maximum plus the regulatory margin, itself at most 20 % (percent). -/
def unifamiliarOk (rgeuMin annexMax regMarginPct area : Nat) : Bool :=
  decide (rgeuMin ≤ area) && decide (area * 100 ≤ annexMax * (100 + min regMarginPct 20))

/-- A dwelling in a multi-family development: RGEU minimum, annex I maximum for its typology, actual gross area. -/
structure Fogo where
  rgeuMin : Nat
  annexMax : Nat
  area : Nat

/-- Source: DLR 21/2005/A [decreto] art. 5 n.º 1 e n.º 3 (vigor 1900-01-01). Multi-family: total habitable area at most
the sum of annex I maxima + 3 %, and no dwelling more than 10 % above its own maximum unless `exceptional`. -/
def multifamiliarOk (fs : List Fogo) (exceptional : Bool) : Bool :=
  fs.all (fun f => decide (f.rgeuMin ≤ f.area)) &&
  decide ((fs.map (·.area)).sum * 100 ≤ (fs.map (·.annexMax)).sum * 103) &&
  (exceptional || fs.all (fun f => decide (f.area * 100 ≤ f.annexMax * 110)))

/-- Source: DLR 21/2005/A [decreto] art. 5 n.º 4 (vigor 1900-01-01). Social equipment + commercial space at most 20 %
of the habitable + accessory area, unless an exceptional case approved by the housing department. -/
def equipmentOk (equipComm habitAndAccessory : Nat) (approvedException : Bool) : Bool :=
  approvedException || decide (equipComm * 100 ≤ habitAndAccessory * 20)

theorem art5_single_dwelling_cap_redundant (f : Fogo) (b : Bool) :
    multifamiliarOk [f] b = (decide (f.rgeuMin ≤ f.area) && decide (f.area * 100 ≤ f.annexMax * 103)) := by
  cases b <;>
  by_cases h1 : f.rgeuMin ≤ f.area <;> by_cases h2 : f.area * 100 ≤ f.annexMax * 103 <;>
    simp [multifamiliarOk, h1, h2] <;> omega

/-! ## Article 8 — access conditions (with annex II) -/

/-- Source: DLR 21/2005/A [anexo2] art. Anexo II (vigor 2026-01-04). Maximum coefficient by household size, in tenths:
1 → 3,6; 2 → 3,6; 3 → 2,6; 4 → 2,1; 5 → 1,8; six or more → 1,6. -/
def coefTenths : Nat → Nat
  | 0 => 0
  | 1 => 36
  | 2 => 36
  | 3 => 26
  | 4 => 21
  | 5 => 18
  | _ => 16

/-- Source: DLR 21/2005/A [anexo2] art. Anexo II (vigor 2026-01-04). Limite máximo de rendimento = número de elementos ×
coeficiente × IAS, in tenths of a cent (exact). -/
def limitTenthCents (n : Nat) (ias : Cents) : Int := (n * coefTenths n : Nat) * ias

theorem art8_limit_strictMono (n : Nat) (hn : 1 ≤ n) :
    n * coefTenths n < (n + 1) * coefTenths (n + 1) := by
  match n, hn with
  | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ => decide
  | k + 6, _ => simp only [coefTenths]; omega

/-- Rustic property of the household for art. 8 c) and n.º 3. -/
structure Rustic where
  owns : Bool
  totalArea : Nat
  subdividable : Bool     -- passível de operações de loteamento e obras de urbanização
  soleIncomeSource : Bool

/-- Source: DLR 21/2005/A [decreto] art. 8 n.º 1 c), n.º 3 e n.º 4 (vigor 2026-01-04). Rustic land: none, or (not
subdividable and) total area within the regulatory limit — the n.º 3 limit when the land is the sole income source. -/
def rusticOk (r : Rustic) (limitC limit3 : Nat) : Bool :=
  !r.owns || (!r.subdividable &&
    (if r.soleIncomeSource then decide (r.totalArea ≤ limit3) else decide (r.totalArea ≤ limitC)))

/-- Applicant data for art. 8. -/
structure Applicant where
  priorHousingSupport : Bool        -- applicant or household member ever benefited (al. a))
  descendantNewHousehold : Bool     -- n.º 2: descendant of a supported household who formed a new one
  ownsNonProfessionalUrban : Bool   -- al. b): urban property not exclusively for professional activity
  rustic : Rustic
  householdSize : Nat
  annualGross : Cents               -- previous calendar year (art. 3 d))
  financialCapacity : Bool          -- al. e), judgment

/-- Source: DLR 21/2005/A [decreto] art. 8 n.º 1 e n.º 2 (vigor 2026-01-04). Cumulative access conditions for
support to build own permanent housing; `ias` is the IAS of the year of the incomes. -/
def art8Eligible (a : Applicant) (ias : Cents) (limitC limit3 : Nat) : Bool :=
  (!a.priorHousingSupport || a.descendantNewHousehold) &&
  !a.ownsNonProfessionalUrban &&
  rusticOk a.rustic limitC limit3 &&
  -- Rmb < n·coef·IAS  ⇔  10·annual < 12·(n·coef·IAS in tenths)
  decide (10 * a.annualGross < 12 * limitTenthCents a.householdSize ias) &&
  a.financialCapacity

/-! ## Article 9 — presumed income -/

/-- A household member for art. 9. Monthly amounts in cents. -/
structure Member where
  adult : Bool
  declaredMonthly : Cents            -- dependent / independent work income declared (0 if none)
  provesDeclared : Bool              -- proves the declared income
  incapacitatedOrRetired : Bool      -- proves incapacity for work or old-age / invalidity retirement
  provenHigher : Option Cents        -- proven actual income, if any
  student : Bool
  age : Nat
  domestic : Bool
  unemployed : Bool

/-- Source: DLR 21/2005/A [decreto] art. 9 n.º 1 (vigor 1900-01-01). When the presumption of n.º 1 is triggered. -/
def presumptionTriggered (smn : Cents) (m : Member) : Bool :=
  m.adult && decide (m.declaredMonthly < smn) && !m.provesDeclared && !m.incapacitatedOrRetired

/-- Source: DLR 21/2005/A [decreto] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). Monthly income counted for one member;
`domesticAvailable` says whether the household's single al. b) slot is still free. Returns the amount and whether
the slot was used. -/
def memberIncome (smn : Cents) (domesticAvailable : Bool) (m : Member) : Cents × Bool :=
  if presumptionTriggered smn m then
    if (m.student && decide (m.age ≤ 25)) || m.unemployed then (m.declaredMonthly, false)
    else if m.domestic && domesticAvailable then (m.declaredMonthly, true)
    else match m.provenHigher with
      | some x => (if smn < x then x else smn, false)
      | none => (smn, false)
  else (m.declaredMonthly, false)

/-- Source: DLR 21/2005/A [decreto] art. 9 n.º 2 b) (vigor 1900-01-01). Household monthly income with the
presumption; at most one member is treated as doméstica. -/
def householdMonthly (smn : Cents) : Bool → List Member → Cents
  | _, [] => 0
  | avail, m :: ms =>
    let (x, used) := memberIncome smn avail m
    x + householdMonthly smn (avail && !used) ms

/-- An adult with no income and no proof, who claims only to be a doméstica. -/
def domesticNoIncome : Member :=
  { adult := true, declaredMonthly := 0, provesDeclared := false, incapacitatedOrRetired := false,
    provenHigher := none, student := false, age := 40, domestic := true, unemployed := false }

theorem art9_two_domestics (smn : Cents) (h : 0 < smn) :
    householdMonthly smn true [domesticNoIncome, domesticNoIncome] = smn := by
  simp [householdMonthly, memberIncome, presumptionTriggered, domesticNoIncome, h]

/-! ## Article 19 — inalienability -/

/-- Purpose of the dwelling, deciding the start of the 10-year (art. 19) and 30-year (art. 24) periods. -/
inductive Purpose
  | builderOwnHome | rental | acquirerOwnHome
  deriving DecidableEq, Repr

/-- Source: DLR 21/2005/A [decreto] art. 19 n.º 1 (vigor 1900-01-01). Start of the period: the date of the utilisation
licence for the builder's own home or rental, the acquisition date otherwise. -/
def regimeStart (p : Purpose) (acquisition licence : Date) : Date :=
  match p with
  | .builderOwnHome | .rental => licence
  | .acquirerOwnHome => acquisition

/-- Source: DLR 21/2005/A [decreto] art. 19 n.º 1 (vigor 1900-01-01). End of the 10-year inalienability period. -/
def inalienableUntil (p : Purpose) (acquisition licence : Date) : Date :=
  addYears (regimeStart p acquisition licence) 10

/-- Circumstances of a proposed alienation. -/
structure Alienation where
  date : Date
  liftedByDepartment : Bool     -- n.º 2, levantamento requested and granted
  deathOrInvalidity : Bool      -- n.º 3, owner or spouse
  enforcementSale : Bool        -- n.º 4, sale in enforcement for the construction/acquisition loan

/-- Source: DLR 21/2005/A [decreto] art. 19 n.º 1 a n.º 4 (vigor 1900-01-01). Whether the dwelling may be alienated,
and the payment due to the Region (the regulatory fee `fee`). -/
def art19 (p : Purpose) (acq lic : Date) (a : Alienation) (fee : Cents) : Bool × Cents :=
  if inalienableUntil p acq lic ≤ a.date then (true, 0)
  else if a.deathOrInvalidity then (true, 0)
  else if a.enforcementSale then (true, fee)
  else if a.liftedByDepartment then (true, fee)
  else (false, 0)

/-! ## Article 21 — obligations -/

/-- The obligations of art. 21 (n.º 1 a)–h), n.º 2 a)–c), n.º 5 a)–b)). -/
inductive Obl
  | startAndFinish | followProject | cooperateWorks | insureAfterLicence | useAsOwnHome
  | cooperateApplication | reportChanges | register
  | sendFiles | sendContractDrafts | sendDeedCopies
  | insureAfterDeed | registerAcquirer
  deriving DecidableEq, Repr

/-- The parties of art. 21. -/
inductive Party
  | cessionary | cooperative | ipss | company | acquirer
  deriving DecidableEq, Repr

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 1 a n.º 5 (vigor 1900-01-01). Which obligations bind each party (IPSS:
n.º 2 a)–c) "com as devidas adaptações"). -/
def obligations : Party → List Obl
  | .cessionary => [.startAndFinish, .followProject, .cooperateWorks, .insureAfterLicence, .useAsOwnHome,
                    .cooperateApplication, .reportChanges, .register]
  | .cooperative | .ipss => [.startAndFinish, .followProject, .cooperateWorks, .register,
                    .sendFiles, .sendContractDrafts, .sendDeedCopies]
  | .company => [.startAndFinish, .followProject, .cooperateWorks, .register, .sendContractDrafts, .sendDeedCopies]
  | .acquirer => [.useAsOwnHome, .cooperateApplication, .reportChanges, .insureAfterDeed, .registerAcquirer]

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 8 (vigor 1900-01-01). Extension granted by despacho on request, only
for atendível reasons; `extDays` is the extension granted. -/
def extension (requested atendivel : Bool) (extDays : Nat) : Nat :=
  if requested && atendivel then extDays else 0

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 1 a) (vigor 1900-01-01). Start works within 6 months of notification
of the municipal approval of the project (plus any n.º 8 extension). -/
def startDeadline (approvalNotice : Date) (ext : Nat) : Date := (addMonths approvalNotice 6).addDays ext

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 1 a) (vigor 1900-01-01). Finish works within 3 years of the auto de
cessão (plus any n.º 8 extension). -/
def completionDeadline (cession : Date) (ext : Nat) : Date := (addYears cession 3).addDays ext

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 1 d), n.º 2 c) e n.º 5 a) (vigor 1900-01-01). The 30-day deadlines:
seismic insurance after the licence or after the deed, copies of deeds/leases after their signature. -/
def thirtyDayDeadline (trigger : Date) (ext : Nat) : Date := trigger.addDays (30 + ext)

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 6 (vigor 1900-01-01). The seismic insurance must be kept while the
inalienability regime lasts. -/
def insuranceRequired (p : Purpose) (acq lic today : Date) : Bool := decide (today < inalienableUntil p acq lic)

theorem art21_start_after_completion :
    completionDeadline ⟨2025, 1, 1⟩ 0 < startDeadline ⟨2027, 12, 1⟩ 0 := by decide

theorem art21_company_not_bound_own_home : Obl.useAsOwnHome ∉ obligations .company := by decide

/-! ## Article 23 — resolution of the cession contract -/

/-- Source: DLR 21/2005/A [decreto] art. 23 n.º 1 (vigor 1900-01-01). If the Region keeps the works, it pays at most
70 % of the cessionary's investment. -/
def keepPaymentOk (payment investment : Cents) : Bool := decide (0 ≤ payment) && decide (payment * 100 ≤ investment * 70)

/-- Source: DLR 21/2005/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). Mortgage credits are paid first out of the
amount; the cessionary gets the remainder. Returns (to creditors, to cessionary). -/
def distribute (amount mortgage : Cents) : Cents × Cents :=
  let toCred := max 0 (min amount mortgage)
  (toCred, amount - toCred)

/-- Source: DLR 21/2005/A [decreto] art. 23 n.º 3 (vigor 1900-01-01). The resolution takes effect on the date the
acknowledgement of receipt of the registered letter is signed. -/
def resolutionEffective (arSigned : Date) : Date := arSigned

theorem art23_cessionary_le_70 (p inv m : Cents) (h : keepPaymentOk p inv = true) :
    (distribute p m).2 * 100 ≤ inv * 70 := by
  simp [keepPaymentOk, distribute] at *
  unfold Cents at *
  omega

/-! ## Article 24 — pre-emption and price cap -/

/-- A transmission of a dwelling built with the support. `index` = 1 for the first transmission. -/
structure Transmission where
  purpose : Purpose
  index : Nat
  mortisCausa : Bool
  toSpouse : Bool

/-- Source: DLR 21/2005/A [decreto] art. 24 n.º 1 e n.º 8 (vigor 1900-01-01). The Region's pre-emption right (with real
effect): first transmission (builder's own home, rental), second transmission (acquirer's own home); never for
transmissions on death or to the spouse. -/
def regionPreemption (t : Transmission) : Bool :=
  !t.mortisCausa && !t.toSpouse &&
  match t.purpose with
  | .builderOwnHome | .rental => t.index == 1
  | .acquirerOwnHome => t.index == 2

/-- Source: DLR 21/2005/A [decreto] art. 24 n.º 2 e n.º 3 (vigor 1900-01-01). The Region's right prevails unless the
tenant (rental) or, when the seller is a cooperator, the cooperative (acquirer case) exercises its own. -/
def regionPrevails (t : Transmission) (tenantExercises sellerCooperator coopExercises : Bool) : Bool :=
  regionPreemption t &&
  match t.purpose with
  | .rental => !tenantExercises
  | .acquirerOwnHome => !(sellerCooperator && coopExercises)
  | .builderOwnHome => true

/-- Source: DLR 21/2005/A [decreto] art. 24 n.º 4 (vigor 1900-01-01). The maximum price is fixed by the Region for the
n.º 1 transmissions and all subsequent ones within 30 years of the start date (as in art. 19). -/
def priceCapApplies (t : Transmission) (acq lic sale : Date) : Bool :=
  decide (sale < addYears (regimeStart t.purpose acq lic) 30) &&
  match t.purpose with
  | .builderOwnHome | .rental => decide (1 ≤ t.index)
  | .acquirerOwnHome => decide (2 ≤ t.index)

/-- Annual compounding at `r` milli-percent, floor each year. -/
def compound (p r : Nat) : Nat → Nat
  | 0 => p
  | k + 1 => compound p r k * (100000 + r) / 100000

/-- Source: DLR 21/2005/A [decreto] art. 24 n.º 5 e n.º 6 (vigor 1900-01-01). Maximum price: reference value (cost per
m² at completion × area, or first acquisition value) revised by the regional index ratio `idxNum/idxDen`, plus the
annual update at the renda condicionada rate `r` over `years`, except for dwellings let under renda condicionada. -/
def maxPrice (reference idxNum idxDen r years : Nat) (letConditional : Bool) : Nat :=
  let revised := reference * idxNum / idxDen
  if letConditional then revised else compound revised r years

theorem art24_update_ge (p r k : Nat) : p ≤ compound p r k := by
  induction k with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    simp only [compound]
    apply Nat.le_trans ih
    rw [Nat.le_div_iff_mul_le (by decide)]
    exact Nat.mul_le_mul_left _ (by omega)

theorem art24_rented_le (ref a b r y : Nat) : maxPrice ref a b r y true ≤ maxPrice ref a b r y false := by
  simp only [maxPrice]; exact art24_update_ge _ _ _

theorem art24_spouse_exempt (t : Transmission) (h : t.toSpouse = true) : regionPreemption t = false := by
  simp [regionPreemption, h]

/-! ## Article 25 — regulation -/

/-- Source: DLR 21/2005/A [decreto] art. 25 (vigor 1900-01-01). The act must be regulated within 90 days; the start
date is not stated in the article and is a parameter. -/
def regulationDeadline (start : Date) : Date := start.addDays 90

end Law.Acts.DLR_21_2005_A.P007
