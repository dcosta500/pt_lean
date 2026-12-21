import Law.Common

/-!
# DLR 59/2006/A (Azores): financial support for building, extending, altering and buying own permanent housing (batch 007)

## Articles formalized
* 4 (conceitos): composition of the agregado familiar (b), dependants (c), disability threshold of 60 % (d), the
  Rmb as annual income / 14 (e), «jovens» (o: 18-35, one member of a couple up to 37).
* 5 (presunção de rendimentos): presumed income of one regional minimum wage per adult, the "salvo" for proven higher
  income, the rebuttal cases of n.º 2 and the "at most one domestic" rule, applied over a household.
* 11 (áreas, construção): RGEU minimum / annex II maximum (parameters), up-to-20 % margin for single-family houses,
  excess area not counted for the support (n.º 3).
* 12 (condições de acesso, construção): the six cumulative conditions, the exceptions of n.º 2, the rustic-land limits
  (regulatory values as parameters) and the income ceiling of al. d) with the annex III coefficients (read from the DB).
* 13 (elegibilidade dos imóveis, construção): grounds of ineligibility, including the 500 / 1 500 m² surrounding area.
* 14 (comparticipação): base per m² of the minimum adequate typology, majorations a) (tables II/III, parameter),
  b) 15 %, c) 17,5 %, reduction of n.º 4 (portaria percentage, parameter), cap at the budget (n.º 5).
* 15 (concretização): 20/50/20/10 % phases for construction, three equal phases for extension/alteration, release
  conditions of n.º 1 (with art. 18 n.º 1 a): proof of the inalienability registration first).
* 18 (obrigações, construção): deadlines (6 months start, 18 months completion, 30 days insurance), the n.º 2 deadline
  borrowed from DLR 21/2005/A art. 21 n.º 1 a) (3 years from the auto de cessão, read from the DB), extensions (n.º 4).
* 20 (falsas declarações): consequence by phase, 10 % annual interest on reimbursement, bar from regional programs.
* 23 (áreas, aquisição): area limits and the two exceptional authorisations, price cap of n.º 3, excess area of n.º 4.
* 24 (condições de acesso, aquisição): the five cumulative conditions, exception of n.º 2, same income ceiling.
* 25 (elegibilidade dos imóveis, aquisição): grounds a)-h).
* 29 (obrigações, aquisição): 90-day deed deadline plus up to 90 days extension, insurance at or before the deed.
* 30 (sanções): consequence of each breach, justo impedimento / força maior exception.
* 31 (inalienabilidade): 10-year lock, lifting fee 200 % / 150 % of the support, death/invalidity, enforcement sale.
* 32 (alienação após o prazo): restitution of 30 % of the (updated) support unless cumulated with DLR 21/2005/A.
* 39 (regulamentação): 90-day deadline from a caller-given start date.

## Modelling choices and readings
* Money in cents; annex III coefficients in hundredths (3,2 = `320`). Rmb is kept exact: `Rmb ≤ L` is checked as
  `100 · annual ≤ 14 · n · coef · IAS`. The IAS is that of the year the incomes refer to (caller-given).
* Judgment facts (capacidade financeira, zonas de risco, motivos atendíveis, justo impedimento, casos devidamente
  fundamentados) are `Bool` inputs. Values left to a regulation or portaria (rustic-land areas, unifamiliar margin,
  base per m², reduction percentage, tables II/III of annex IV, annual update of art. 32) are parameters. Annexes I, II,
  IV (tables) and V are "ver documento original" in the DB; their values are parameters.
* 4 b): the proviso "desde que com eles vivam em comunhão de mesa e habitação" is applied to every relative (not the
  spouse/partner); "afins" read as unbounded in degree. 4 o): a couple is young if both are 18-37 and at least one is
  at most 35; ages are completed years.
* 5: "não faça prova dos mesmos ou de estar incapacitado ... ou reformado" read as: proves neither. The rebuttal of
  n.º 2 concerns "a ausência de rendimentos", so it is applied only to an adult declaring zero income; under this
  reading a student declaring 1 cent is presumed at the minimum wage while one declaring 0 is not (`art5_student_cliff`,
  a note). Of several domestic members only the first in the list gets al. b). The article speaks of "rendimento anual
  bruto" while art. 4 e) defines only the monthly Rmb (annual / 14); the presumed monthly amount is turned into an
  annual one with a caller-given number of months (12 or 14): the text does not say which (note).
* 11 n.º 3 / 23 n.º 4: art. 14 n.º 1 already measures the support on the area of the *minimum adequate typology*,
  not the actual area, so the "excess not counted" rule can never change the amount (note; `art14_amount` takes no
  actual area at all).
* 14: amounts are rounded down to the cent at each step (the text gives no rounding). Whether c) (young with
  disability, 17,5 %) replaces or adds to b) (15 %) is not said; we use the exclusive reading (c) as the special case)
  and show the cumulative one differs exactly for young disabled beneficiaries (`art14_bc_readings_differ`). The
  n.º 4 reduction is applied before the n.º 5 cap.
* 15 n.º 3: the three equal phases are total / 3 each, with the rounding remainder in the last phase.
* Months/years are added on the calendar with the day clamped to the month's end (`addMonths`). Extensions under
  art. 18 n.º 4 have no stated maximum (caller-given months); art. 29 n.º 3 caps them at 90 days.
* 20 c) / 30 d): "juros calculados à taxa anual de 10 %" modelled as simple interest on days / 365, rounded down.
* 23 n.º 2 a): the REGEU entry-into-force date is not in the text (only its approval, DL 38382 of 7 August 1951); it
  is a parameter. 23 n.º 3 refers to "a portaria referida no n.º 2 do artigo anterior" (art. 22 n.º 2: Portaria
  n.º 65/2019); its T5+ price per m² is a parameter.
* 25 f): "superior ao valor de avaliação ... e ao valor que resultar ... do anexo V". Literally (greater than both)
  f) never excludes a dwelling that d) (exceeding the diploma's values, incl. the annex V price) does not already
  exclude, so a price above the official valuation but within the annex V cap stays eligible
  (`art25_f_literal_subsumed_by_d`). The disjunctive reading makes the valuation binding. Note, not a finding: the
  conjunctive "e" is the plain wording and the result is not contradictory.
* 30 c): breach of the permanent-residence duty is priced by art. 31 n.º 2 a)/b) "consoante a data"; 31 n.º 2 b)
  ("após os cinco anos") has no upper bound, and art. 29 c) no time limit, so after the 10-year lock a use breach still
  costs 150 % while a sale costs 30 % (`art30c_use_breach_after_lock_exceeds_sale`). Reading-dependent; a note.
* 31: "nos primeiros cinco anos" = before the 5th anniversary of the start date; the lock lasts until the 10th
  anniversary. 31 n.º 5-6 (averbamento, notary check) are procedural and not modelled.
* 39: no dies a quo is given (art. 41 makes the regime effective from the regulation's entry into force); the start
  date is a parameter.

## Findings
* 25 g) (depends on the reading): «O edificado representa, pelo menos, 85% do valor de avaliação» is
  listed as a ground of *ineligibility*. If it means what it says, it excludes every dwelling whose
  building is at least 85 % of its valuation, e.g. any flat with no own land
  (`art25_g_excludes_building_only`), while dwellings where land is worth more than 15 % pass; this
  is the inverse of what a land-share limit (cf. h), the 500 / 1 500 m² surrounding-area cap) would
  do, and it would exclude controlled-cost flats with no own land, which arts. 21 n.º 2 and 22 n.º 2
  allow to be bought. If a «não» is missing from the alínea, it excludes the dwellings where the
  building is worth less than 85 %, and the defect disappears. The DB has no act that corrects the
  text and nothing to choose between the two. `art25g` encodes the first reading; no definition
  encodes the second.

## Other theorems (no further findings)
* `art12_limit_mono`, `art12_limit_plateau_4_5`: the annex III ceiling never decreases with household size, but a
  fifth member adds nothing (4 × 1,5 = 5 × 1,2 = 6 IAS).
* `rmb_divisor_14_vs_12`: the same income gives a lower Rmb here (÷14) than under DLR 21/2005/A art. 3 d) (÷12).
* `art24_ab_implies_art12_ab`: conditions a)-b) for buying are stricter than those for building.
* `art14_le_budget`, `art15_construction_shares_sum`, `art15_extension_phases_sum`, `art29_max_deadline`,
  `art31_cliff_at_ten_years`, `art4_young_couple_edge`.

## Left out
Art. 4 a) and f) to n) (definitions with no test of their own), art. 14 n.º 3 (revoked), art. 18 n.º
1 d), e), f) and h) (works according to the project, cooperation with inspections, expense
documents, use as own housing) and the notice to the authorities of art. 20 n.º 1, besides what the
notes say of art. 31 n.os 5 and 6.
-/

namespace Law.Acts.DLR_59_2006_A.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 4 — concepts -/

/-- Relation of a person to the candidate (or to the couple). -/
inductive Rel where
  | partner
  | ascendant (degree : Nat)
  | descendant (degree : Nat)
  | restrictedAdoptee
  | fosterMinor
  | ward
  | collateral (degree : Nat)
  | affine (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 59/2006/A [decreto] art. 4 b) (vigor 1900-01-01). Whether a person belongs to the agregado familiar:
ascendants/descendants up to 2nd degree, restricted adoptees, foster minors, wards, collaterals up to 3rd degree and
affines (unbounded), provided they live in comunhão de mesa e habitação; the spouse/partner always. -/
def isMember (r : Rel) (sharesTableAndHome : Bool) : Bool :=
  match r with
  | .partner => true
  | .ascendant d | .descendant d => sharesTableAndHome && decide (d ≤ 2)
  | .restrictedAdoptee | .fosterMinor | .ward => sharesTableAndHome
  | .collateral d => sharesTableAndHome && decide (d ≤ 3)
  | .affine _ => sharesTableAndHome

/-- Source: DLR 59/2006/A [decreto] art. 4 c) (vigor 1900-01-01). Dependants: members other than the candidate, the
spouse, ascendants/descendants up to 2nd degree and restricted adoptees. -/
def isDependant (r : Rel) (sharesTableAndHome : Bool) : Bool :=
  isMember r sharesTableAndHome &&
  match r with
  | .partner | .ascendant _ | .descendant _ | .restrictedAdoptee => false
  | _ => true

/-- Source: DLR 59/2006/A [decreto] art. 4 d) (vigor 1900-01-01). Pessoa com deficiência: permanent incapacity of at
least 60 % (milli-percent). -/
def isDisabled (incapacity : Rate) : Bool := decide (60000 ≤ incapacity)

/-- Source: DLR 59/2006/A [decreto] art. 4 e) (vigor 1900-01-01). Rmb ≤ limit, exactly: annual gross income of the
previous calendar year divided by 14. -/
def rmbLe (annualGross limit : Cents) : Bool := decide (annualGross ≤ 14 * limit)

/-- Source: DLR 21/2005/A [decreto] art. 3 d) (vigor 2026-01-04). For comparison: under DLR 21/2005/A the Rmb is the
annual income divided by 12. -/
def rmbLe21 (annualGross limit : Cents) : Bool := decide (annualGross ≤ 12 * limit)

/-- Same income, same limit: passing the DLR 21/2005/A test implies passing this one, and for a non-negative limit the
converse fails whenever the income lies strictly between 12 and 14 times the limit. -/
theorem rmb_divisor_14_vs_12 (a l : Cents) (hl : 0 ≤ l) :
    (rmbLe21 a l = true → rmbLe a l = true) ∧ (12 * l < a → a ≤ 14 * l → rmbLe a l = true ∧ rmbLe21 a l = false) := by
  unfold rmbLe rmbLe21; unfold Cents at *
  refine ⟨fun h => ?_, fun h1 h2 => ?_⟩
  · simp only [decide_eq_true_eq] at *; omega
  · simp only [decide_eq_true_eq, decide_eq_false_iff_not]; omega

/-- Source: DLR 59/2006/A [decreto] art. 4 o) (vigor 1900-01-01). «Jovens»: a single person aged 18-35; a couple
whose members are both 18-37 with at least one at most 35. -/
def isYoung : List Nat → Bool
  | [a] => decide (18 ≤ a ∧ a ≤ 35)
  | [a, b] => decide (18 ≤ a ∧ 18 ≤ b ∧ a ≤ 37 ∧ b ≤ 37 ∧ (a ≤ 35 ∨ b ≤ 35))
  | _ => false

theorem art4_young_couple_edge :
    isYoung [37, 35] = true ∧ isYoung [37, 36] = false ∧ isYoung [36] = false := by decide

/-! ## Art. 5 — presumed income -/

/-- An adult member as seen by art. 5. Amounts are monthly, in cents. -/
structure Adult where
  declaredMonthly : Cents
  provesDeclared : Bool
  incapacitatedOrRetired : Bool
  provenHigherMonthly : Option Cents
  student : Bool
  age : Nat
  domestic : Bool
  unemployed : Bool

/-- Source: DLR 59/2006/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). The presumption is triggered: income below the
minimum wage (zero included) and no proof of it nor of incapacity/retirement. -/
def presumptionTriggered (smn : Cents) (m : Adult) : Bool :=
  decide (m.declaredMonthly < smn) && !m.provesDeclared && !m.incapacitatedOrRetired

/-- Source: DLR 59/2006/A [decreto] art. 5 n.º 2 (vigor 1900-01-01). Rebuttal for an adult with no income: student
not older than 25, unemployed, or domestic (the latter only if no other member already used it). -/
def rebutted (m : Adult) (domesticUsed : Bool) : Bool :=
  decide (m.declaredMonthly = 0) &&
  ((m.student && decide (m.age ≤ 25)) || m.unemployed || (m.domestic && !domesticUsed))

/-- Source: DLR 59/2006/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). Monthly income retained for one adult: the
minimum wage when presumed, or the proven higher income ("salvo se se comprovar que aufere rendimentos superiores"). -/
def presumedMonthly (smn : Cents) (m : Adult) : Cents :=
  match m.provenHigherMonthly with
  | some h => if smn < h then h else smn
  | none => smn

/-- Source: DLR 59/2006/A [decreto] art. 5 n.º 1-2 (vigor 1900-01-01). Monthly incomes over a household; the
domestic rebuttal is used by at most one member (the first). -/
def householdMonthly (smn : Cents) : List Adult → (domesticUsed : Bool) → List Cents
  | [], _ => []
  | m :: ms, used =>
    if presumptionTriggered smn m then
      if rebutted m used then
        let usedNow := used || (m.domestic && !(m.student && decide (m.age ≤ 25)) && !m.unemployed)
        m.declaredMonthly :: householdMonthly smn ms usedNow
      else presumedMonthly smn m :: householdMonthly smn ms used
    else m.declaredMonthly :: householdMonthly smn ms used

/-- Source: DLR 59/2006/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). Annual income for art. 4 e) with the
presumption applied; `months` (12 or 14) is how a monthly amount is annualised, which the text leaves open. -/
def householdAnnual (smn : Cents) (months : Nat) (ms : List Adult) : Cents :=
  (householdMonthly smn ms false).foldl (fun acc x => acc + (months : Int) * x) 0

/-- Under the zero-income reading of n.º 2, a 20-year-old student declaring 1 cent is presumed to earn the minimum
wage, one declaring nothing is not. -/
theorem art5_student_cliff (smn : Cents) (h : 1 < smn) :
    let s : Adult := ⟨0, false, false, none, true, 20, false, false⟩
    householdMonthly smn [s] false = [0] ∧
    householdMonthly smn [{ s with declaredMonthly := 1 }] false = [smn] := by
  simp [householdMonthly, presumptionTriggered, rebutted, presumedMonthly]
  unfold Cents at *; omega

/-! ## Art. 11 and 13 — areas and eligibility of the dwelling (construction) -/

/-- Source: DLR 59/2006/A [decreto] art. 11 n.º 1-2 (vigor 1900-01-01). Gross area within limits: at least the RGEU
minimum, at most the annex II maximum, plus for single-family houses a regulatory margin capped at 20 %. -/
def art11AreaOk (singleFamily : Bool) (area rgeuMin annexMax regMarginPct : Nat) : Bool :=
  let margin := if singleFamily then min regMarginPct 20 else 0
  decide (rgeuMin ≤ area) && decide (area * 100 ≤ annexMax * (100 + margin))

/-- Source: DLR 59/2006/A [decreto] art. 11 n.º 3 (vigor 1900-01-01). Area that may count for the support: the
excess over the annex II maximum is borne by the owner. -/
def art11CountedArea (area annexMax : Nat) : Nat := min area annexMax

/-- Source: DLR 59/2006/A [decreto] art. 13 e) (vigor 1900-01-01). Surrounding area above 500 m² (urban) or
1 500 m² (rural). -/
def surroundingTooLarge (urban : Bool) (surrounding : Nat) : Bool :=
  if urban then decide (500 < surrounding) else decide (1500 < surrounding)

/-- Source: DLR 59/2006/A [decreto] art. 13 (vigor 1900-01-01). Eligibility of the dwelling for construction /
extension / alteration support. -/
def art13Eligible (seized riskZone notAdaptable : Bool) (areaOk : Bool) (urban : Bool) (surrounding : Nat) : Bool :=
  !seized && !riskZone && !notAdaptable && areaOk && !surroundingTooLarge urban surrounding

/-! ## Art. 12 and 24 — access conditions -/

/-- Source: DLR 59/2006/A [anexo3] art. Anexo III (vigor 1900-01-01). Maximum coefficient per household size, in
hundredths: 3,2 / 2,2 / 1,85 / 1,5 / 1,2 / 1,05 (six or more). -/
def coefHundredths : Nat → Nat
  | 0 => 0
  | 1 => 320
  | 2 => 220
  | 3 => 185
  | 4 => 150
  | 5 => 120
  | _ => 105

/-- Source: DLR 59/2006/A [anexo3] art. Anexo III (vigor 1900-01-01). Limit = members × coefficient (× IAS), in
hundredths of an IAS. -/
def limitHundredthsIAS (n : Nat) : Nat := n * coefHundredths n

/-- Source: DLR 59/2006/A [decreto] art. 12 n.º 1 d) (vigor 2020-08-14). Rmb (annual / 14) not above
members × coefficient × IAS, checked exactly; also used by art. 24 n.º 1 d). -/
def incomeOk (annualGross : Cents) (members : Nat) (ias : Cents) : Bool :=
  decide (100 * annualGross ≤ 14 * (limitHundredthsIAS members : Int) * ias)

theorem art12_limit_mono (n : Nat) (hn : 1 ≤ n) : limitHundredthsIAS n ≤ limitHundredthsIAS (n + 1) := by
  unfold limitHundredthsIAS
  match n, hn with
  | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ => decide
  | k + 6, _ => simp only [coefHundredths]; omega

theorem art12_limit_plateau_4_5 : limitHundredthsIAS 4 = limitHundredthsIAS 5 := by decide

/-- Rustic land held by the household (art. 12 / 24 c) and n.º 3). -/
structure Rustic where
  owns : Bool
  totalArea : Nat
  subdividable : Bool
  soleIncomeSource : Bool

/-- Source: DLR 59/2006/A [decreto] art. 12 n.º 1 c), n.º 3-4 (vigor 2020-08-14). Rustic land allowed if not
subdividable and within the regulatory limit (the n.º 3 limit when it is the sole income source). -/
def rusticOk (r : Rustic) (limitC limit3 : Nat) : Bool :=
  !r.owns || (!r.subdividable &&
    (if r.soleIncomeSource then decide (r.totalArea ≤ limit3) else decide (r.totalArea ≤ limitC)))

structure Applicant where
  currentlySupported : Bool
  everSupported : Bool
  cumulatedWith21_2005 : Bool          -- art. 9 n.º 3 situation
  descendantNewHousehold : Bool
  degradedHousingProgram : Bool
  disabilityAdaptation : Bool
  ownsOtherUrbanNonProfessional : Bool  -- other than the candidate dwelling
  ownsAnyUrbanNonProfessional : Bool
  rustic : Rustic
  annualGross : Cents
  members : Nat
  financialCapacity : Bool
  projectOrDescription : Bool

/-- Source: DLR 59/2006/A [decreto] art. 12 n.º 1 a), n.º 2 (vigor 2020-08-14). No current housing support, save
the cumulation of art. 9 n.º 3, new households of supported families, degraded-housing cases and disability adaptations. -/
def art12a (a : Applicant) : Bool :=
  !a.currentlySupported || a.cumulatedWith21_2005 || a.descendantNewHousehold || a.degradedHousingProgram ||
    a.disabilityAdaptation

/-- Source: DLR 59/2006/A [decreto] art. 12 n.º 1 (vigor 2020-08-14). All six cumulative access conditions for
construction, extension or alteration support. -/
def art12Access (a : Applicant) (ias : Cents) (limitC limit3 : Nat) : Bool :=
  art12a a && !a.ownsOtherUrbanNonProfessional && rusticOk a.rustic limitC limit3 &&
  incomeOk a.annualGross a.members ias && a.financialCapacity && a.projectOrDescription

/-- Source: DLR 59/2006/A [decreto] art. 24 n.º 1 a), n.º 2 (vigor 2020-08-14). Never supported (past or present),
save new households of supported families. -/
def art24a (a : Applicant) : Bool :=
  !(a.currentlySupported || a.everSupported) || a.descendantNewHousehold

/-- Source: DLR 59/2006/A [decreto] art. 24 n.º 1 (vigor 2020-08-14). All five cumulative access conditions for
purchase support. -/
def art24Access (a : Applicant) (ias : Cents) (limitC limit3 : Nat) : Bool :=
  art24a a && !a.ownsAnyUrbanNonProfessional && rusticOk a.rustic limitC limit3 &&
  incomeOk a.annualGross a.members ias && a.financialCapacity

/-- Owning no urban property (other than professional) implies owning no *other* one. -/
theorem art24_ab_implies_art12_ab (a : Applicant)
    (hcons : a.ownsAnyUrbanNonProfessional = false → a.ownsOtherUrbanNonProfessional = false)
    (ha : art24a a = true) (hb : a.ownsAnyUrbanNonProfessional = false) :
    art12a a = true ∧ a.ownsOtherUrbanNonProfessional = false := by
  refine ⟨?_, hcons hb⟩
  unfold art24a at ha; unfold art12a
  cases h1 : a.currentlySupported <;> cases h2 : a.descendantNewHousehold <;> simp_all

/-! ## Art. 14 — amount of the support -/

structure Profile where
  young : Bool
  disabled : Bool
  monoparental : Bool
  youngDisabled : Bool

/-- Source: DLR 59/2006/A [decreto] art. 14 n.º 2 b)-c) (vigor 1900-01-01). Majoration on the base: 17,5 % for young
beneficiaries with disability, otherwise 15 % for young, disabled or single-parent (exclusive reading). -/
def bonusBC (p : Profile) : Rate :=
  if p.youngDisabled then 17500 else if p.young || p.disabled || p.monoparental then 15000 else 0

/-- Source: DLR 59/2006/A [decreto] art. 14 n.º 2 b)-c) (vigor 1900-01-01). Alternative cumulative reading. -/
def bonusBCCumulative (p : Profile) : Rate :=
  (if p.youngDisabled then 17500 else 0) + (if p.young || p.disabled || p.monoparental then 15000 else 0)

theorem art14_bc_readings_differ (p : Profile) :
    bonusBC p ≠ bonusBCCumulative p ↔ (p.youngDisabled = true ∧ (p.young || p.disabled || p.monoparental) = true) := by
  unfold bonusBC bonusBCCumulative
  cases p.youngDisabled <;> cases (p.young || p.disabled || p.monoparental) <;> decide

/-- Source: DLR 59/2006/A [decreto] art. 14 n.º 1-2, 4-6 (vigor 1900-01-01). Support = base per m² (portaria) × area
of the minimum adequate typology, plus majorations a) (table II/III percentage, parameter) and b)/c); reduced by the
portaria percentage when cumulated with DLR 21/2005/A art. 2 n.º 1 a)/d); never above the budget for the works. -/
def art14_amount (basePerM2 : Cents) (minTypologyArea : Nat) (pctA : Rate) (p : Profile)
    (cumulated : Bool) (reductionPct : Rate) (budget : Cents) : Cents :=
  let base := basePerM2 * (minTypologyArea : Int)
  let maj := base + base * pctA / 100000 + base * bonusBC p / 100000
  let red := if cumulated then maj - maj * reductionPct / 100000 else maj
  min red budget

theorem art14_le_budget (b : Cents) (a : Nat) (r : Rate) (p : Profile) (c : Bool) (rr : Rate) (bud : Cents) :
    art14_amount b a r p c rr bud ≤ bud := by
  unfold art14_amount; exact Int.min_le_right _ _

/-! ## Art. 15 — payment in phases -/

/-- Source: DLR 59/2006/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Construction: 20 % foundations, 50 % roof,
20 % plaster/doors/windows, 10 % on the utilisation licence. -/
def constructionShares : List Rate := [20000, 50000, 20000, 10000]

theorem art15_construction_shares_sum : constructionShares.foldl (· + ·) 0 = 100000 := by decide

/-- Source: DLR 59/2006/A [decreto] art. 15 n.º 3 (vigor 1900-01-01). Extension/alteration: three equal phases
(remainder of the division in the last). -/
def extensionPhases (total : Cents) : List Cents := [total / 3, total / 3, total - 2 * (total / 3)]

theorem art15_extension_phases_sum (t : Cents) : (extensionPhases t).foldl (· + ·) 0 = t := by
  simp [extensionPhases]; unfold Cents at *; omega

/-- Source: DLR 59/2006/A [decreto] art. 15 n.º 1 (vigor 1900-01-01). A phase is paid once reached, with expense
documents and site inspection; art. 18 n.º 1 a) adds the prior proof of the inalienability registration. -/
def phasePayable (reached expenseDocs inspected onusRegistered : Bool) : Bool :=
  reached && expenseDocs && inspected && onusRegistered

/-! ## Art. 18 — beneficiary obligations (construction) -/

/-- Source: DLR 59/2006/A [decreto] art. 18 n.º 1 b), n.º 4 (vigor 1900-01-01). Works must start within 6 months of
the notice of project approval or of the grant (as applicable), plus any extension granted. -/
def art18StartDeadline (notice : Date) (extMonths : Nat) : Date := addMonths notice (6 + extMonths)

/-- Source: DLR 21/2005/A [decreto] art. 21 n.º 1 a) (vigor 1900-01-01). Completion within three years of the auto
de cessão (borrowed by DLR 59/2006/A art. 18 n.º 2). -/
def completion21_2005 (cessionDate : Date) : Date := addYears cessionDate 3

/-- Source: DLR 59/2006/A [decreto] art. 18 n.º 1 c), n.º 2, n.º 4 (vigor 1900-01-01). Completion deadline:
18 months from the start of works, or, when cumulated with DLR 21/2005/A (art. 9 n.º 3), the deadline of that act;
plus any extension. -/
def art18CompletionDeadline (cumulated : Bool) (start cession : Date) (extMonths : Nat) : Date :=
  if cumulated then addMonths (completion21_2005 cession) extMonths else addMonths start (18 + extMonths)

/-- Source: DLR 59/2006/A [decreto] art. 18 n.º 1 g), n.º 3 (vigor 1900-01-01). Insurance within 30 days of the
utilisation licence, kept while the inalienability regime lasts. -/
def art18InsuranceDeadline (licence : Date) : Date := licence.addDays 30

/-- Source: DLR 59/2006/A [decreto] art. 18 n.º 4 (vigor 1900-01-01). Extension only on request and for attendable
motives (despacho). -/
def art18Extension (requested attendable : Bool) (months : Nat) : Nat := if requested && attendable then months else 0

/-! ## Art. 20 — false declarations -/

inductive Phase where
  | instruction
  | decidedNotPaid
  | paid
  deriving DecidableEq, Repr

inductive Consequence where
  | exclusion
  | extinction
  | reimburse (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DLR 59/2006/A [decreto] art. 20 n.º 1 c) (vigor 1900-01-01). Reimbursement plus 10 % annual interest
(simple, days / 365, rounded down). Also used by art. 30 d). -/
def withInterest10 (amount : Cents) (days : Nat) : Cents := amount + amount * 10 * (days : Int) / 36500

/-- Source: DLR 59/2006/A [decreto] art. 20 n.º 1 (vigor 1900-01-01). Consequence of a false declaration by phase. -/
def falseDeclaration (ph : Phase) (paidAmount : Cents) (daysSincePayment : Nat) : Consequence :=
  match ph with
  | .instruction => .exclusion
  | .decidedNotPaid => .extinction
  | .paid => .reimburse (withInterest10 paidAmount daysSincePayment)

/-- Source: DLR 59/2006/A [decreto] art. 20 n.º 2 (vigor 1900-01-01). A false declarant may not apply to any
regional housing support program. -/
def mayApplyRegionalPrograms (madeFalseDeclaration : Bool) : Bool := !madeFalseDeclaration

/-! ## Art. 23 and 25 — areas and eligibility (purchase) -/

/-- Source: DLR 59/2006/A [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). Area allowed for purchase: RGEU minimum to
annex II maximum, or, with an exceptional grounded authorisation, below the minimum if built before the REGEU entered
into force, or up to the regulatory margin (≤ 20 %) above the maximum. -/
def art23AreaOk (area rgeuMin annexMax regMarginPct : Nat) (built regeuInForce : Date) (authorised : Bool) : Bool :=
  (decide (rgeuMin ≤ area) && decide (area ≤ annexMax)) ||
  (authorised && decide (built < regeuInForce) && decide (area < rgeuMin)) ||
  (authorised && decide (annexMax < area) && decide (area * 100 ≤ annexMax * (100 + min regMarginPct 20)))

/-- Source: DLR 59/2006/A [decreto] art. 23 n.º 3 (vigor 1900-01-01). Maximum price of a pre-REGEU dwelling: area ×
the portaria's price per m² for T5 or larger. -/
def art23PreRegeuMaxPrice (area : Nat) (priceT5PerM2 : Cents) : Cents := (area : Int) * priceT5PerM2

/-- Source: DLR 59/2006/A [decreto] art. 23 n.º 4 (vigor 1900-01-01). Excess area over annex II not counted. -/
def art23CountedArea (area annexMax : Nat) : Nat := min area annexMax

/-- Inputs of art. 25. -/
structure Dwelling where
  seized : Bool
  riskZone : Bool
  ownedByHousehold : Bool
  exceedsDiplomaValues : Bool   -- d), other than the annex V price
  inadequate : Bool             -- e)
  price : Cents
  valuation : Cents
  annexVCap : Cents
  buildingValue : Cents
  urban : Bool
  surrounding : Nat

/-- Source: DLR 59/2006/A [decreto] art. 25 f) (vigor 1900-01-01). Literal reading: price above both the valuation
and the annex V value. -/
def art25f (d : Dwelling) : Bool := decide (d.valuation < d.price) && decide (d.annexVCap < d.price)

/-- Source: DLR 59/2006/A [decreto] art. 25 g) (vigor 1900-01-01). Literal: the building represents at least 85 %
of the valuation. -/
def art25g (d : Dwelling) : Bool := decide (85 * d.valuation ≤ 100 * d.buildingValue)

/-- Source: DLR 59/2006/A [decreto] art. 25 (vigor 1900-01-01). Eligibility for purchase support; d) includes the
annex V price cap (art. 22 n.º 4). -/
def art25Eligible (d : Dwelling) : Bool :=
  !d.seized && !d.riskZone && !d.ownedByHousehold &&
  !(d.exceedsDiplomaValues || decide (d.annexVCap < d.price)) && !d.inadequate &&
  !art25f d && !art25g d && !surroundingTooLarge d.urban d.surrounding

theorem art25_f_literal_subsumed_by_d (d : Dwelling) (h : art25f d = true) : decide (d.annexVCap < d.price) = true := by
  unfold art25f at h; simp only [Bool.and_eq_true] at h; exact h.2

/-- Finding (depends on the reading): if art. 25 g) means what it says, a dwelling whose whole
valuation is the building (no land value) is never eligible. If a «não» is missing from it, there is
no such defect. -/
theorem art25_g_excludes_building_only (d : Dwelling) (h0 : 0 ≤ d.valuation) (h : d.buildingValue = d.valuation) :
    art25Eligible d = false := by
  have : art25g d = true := by
    unfold art25g; rw [h]; unfold Cents at *; simp only [decide_eq_true_eq]; omega
  unfold art25Eligible; rw [this]; simp

/-! ## Art. 29 and 30 — obligations and sanctions (purchase) -/

/-- Source: DLR 59/2006/A [decreto] art. 29 n.º 1 a), n.º 3 (vigor 1900-01-01). Days allowed for the deed: 90 from
the communication, extendable (request, attendable motives) by up to 90 more. -/
def art29DeedDays (requested attendable : Bool) (extDays : Nat) : Nat :=
  90 + if requested && attendable then min extDays 90 else 0

/-- Source: DLR 59/2006/A [decreto] art. 29 n.º 1 a), n.º 3 (vigor 1900-01-01). Deed deadline date. -/
def art29DeedDeadline (communication : Date) (requested attendable : Bool) (extDays : Nat) : Date :=
  communication.addDays (art29DeedDays requested attendable extDays)

theorem art29_max_deadline (r a : Bool) (e : Nat) : 90 ≤ art29DeedDays r a e ∧ art29DeedDays r a e ≤ 180 := by
  unfold art29DeedDays; split <;> omega

/-- Source: DLR 59/2006/A [decreto] art. 29 n.º 1 b), n.º 2 (vigor 1900-01-01). Insurance taken out at the latest on
the deed date (and kept during the inalienability regime). -/
def art29InsuranceOk (insurance deed : Date) : Bool := decide (insurance ≤ deed)

/-! ## Art. 31 and 32 — inalienability and later sale -/

/-- Source: DLR 59/2006/A [decreto] art. 31 n.º 1 (vigor 1900-01-01). The lock runs 10 years from the utilisation
licence (construction) or the deed (purchase). -/
def lockEnd (start : Date) : Date := addYears start 10

/-- Source: DLR 59/2006/A [decreto] art. 31 n.º 2 (vigor 1900-01-01). Fee to lift the lock: twice the support in the
first five years, the support plus 50 % afterwards. Also the amount of art. 30 c) and 31 n.º 4. -/
def liftingFee (start today : Date) (support : Cents) : Cents :=
  if today < addYears start 5 then 2 * support else support + support / 2

/-- Source: DLR 59/2006/A [decreto] art. 32 n.º 1-2 (vigor 1900-01-01). After the lock: restitution of 30 % of the
support as updated by portaria (`updatedSupport`), not due when cumulated with DLR 21/2005/A. -/
def afterLockRestitution (updatedSupport : Cents) (cumulated21_2005 : Bool) : Cents :=
  if cumulated21_2005 then 0 else updatedSupport * 30 / 100

/-- Source: DLR 59/2006/A [decreto] art. 31 n.º 2-4 (vigor 1900-01-01). Payment due to the Region on selling at
`today` (or on an enforcement sale, n.º 4): nothing after the owner's or spouse's death or permanent absolute
invalidity (n.º 3), the lifting fee during the lock, the art. 32 restitution after it. -/
def salePayment (start today : Date) (support updatedSupport : Cents) (deathOrInvalidity cumulated : Bool) : Cents :=
  if today < lockEnd start then (if deathOrInvalidity then 0 else liftingFee start today support)
  else afterLockRestitution updatedSupport cumulated

/-- Selling one day before the 10th anniversary costs 150 % of the support; on the anniversary, 30 % (no update). -/
theorem art31_cliff_at_ten_years :
    salePayment ⟨2010, 1, 1⟩ ⟨2019, 12, 31⟩ 1000000 1000000 false false = 1500000 ∧
    salePayment ⟨2010, 1, 1⟩ ⟨2020, 1, 1⟩ 1000000 1000000 false false = 300000 := by decide

inductive Breach29 where
  | deedLate
  | insurance
  | useNotPermanentHome
  | registrations
  deriving DecidableEq, Repr

inductive Sanction where
  | none
  | extinction
  | reimburse (amount : Cents)
  | pay (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DLR 59/2006/A [decreto] art. 30 (vigor 1900-01-01). Sanction of each breach of art. 29, unless justo
impedimento or força maior is proven and recognised: a) extinction; b) extinction before payment, reimbursement after;
c) the art. 31 n.º 2 amount by date; d) reimbursement with 10 % annual interest. -/
def art30Sanction (b : Breach29) (justImpediment alreadyPaid : Bool) (support : Cents) (start today : Date)
    (daysSincePayment : Nat) : Sanction :=
  if justImpediment then .none else
  match b with
  | .deedLate => .extinction
  | .insurance => if alreadyPaid then .reimburse support else .extinction
  | .useNotPermanentHome => .pay (liftingFee start today support)
  | .registrations => .reimburse (withInterest10 support daysSincePayment)

/-- After the lock, misusing the dwelling (30 c) → 31 n.º 2 b)) costs more than selling it (art. 32). -/
theorem art30c_use_breach_after_lock_exceeds_sale (s : Cents) (h : 0 < s) (start today : Date)
    (hl : ¬ today < lockEnd start) (h5 : ¬ today < addYears start 5) :
    art30Sanction .useNotPermanentHome false true s start today 0 = .pay (s + s / 2) ∧
    salePayment start today s s false false = s * 30 / 100 ∧ s * 30 / 100 < s + s / 2 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [art30Sanction, liftingFee, h5]
  · simp [salePayment, hl, afterLockRestitution]
  · unfold Cents at *; omega

/-! ## Art. 39 — regulation -/

/-- Source: DLR 59/2006/A [decreto] art. 39 (vigor 1900-01-01). The diploma is to be regulated within 90 days of a
caller-given start date (the text gives none). -/
def regulationDeadline (start : Date) : Date := start.addDays 90

end Law.Acts.DLR_59_2006_A.P007
