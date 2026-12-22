import Law.Common

/-!
# Portaria 1230/2006 (Regulamento dos programas de apoio juvenil PAJ / PAI / PAE), batch 013

## Articles formalized (all of the annex)
art. 5 (biennial PAJ application documents), 6 (annual PAJ application documents, delivery channels),
9 (biennial support formula: base value by category, Equação 1, Equação 2, ID ≥ 2 IAS, three phases, QTP bands),
10 (annual support formula, same structure, QTP bands), 11 (10-day distribution proposal, re-budgeting of one project or
up to 25 % of projects, reductions ≤ 40 % of expenses / ≤ 20 % of revenue, 10 % loss per withdrawn project,
rejection), 12 (40 % structure expenses, 70 % / 50 % financing caps, one or four pontual applications up to 1500 €,
50 % execution for biennial support, no annual + biennial in the same year), 13 (PAJ transfers: 60/40, 50/50, 100 %
within 20 days), 14 (PAJ annual reports: 15 Oct, 1 Mar, replacement; 5 % penalty, 100 € floor), 16, 25, 38 (minimum
audit shares 30 % / 15 %), 20 (PAI documents, exemption, 20-year surface right, delivery, priority), 21 (PAI caps
50 000 € / 2 500 € and 30 % self-financing), 22 (PAI annual transfers: 60 % 15 Jun–15 Jul, 40 % by 31 Dec),
24 (PAI reports and penalty on the second tranche), 29 (annual PAE documents), 30 (PAE annual formula by number of
students, majoration up to 5 %), 32 (= art. 11 for PAE), 33 (PAE limits), 34 (PAE transfers 70/30, pontual 30 days
before), 36 (PAE reports and penalty).

Triaged: none.

## Modelling choices and readings
* Money in `Cents`, percentages in milli-percent (`Rate`). The statute never says how to round: divisions are
  floored (`Int./`), and audit minima are rounded up ("pelo menos").
* Arts. 9/10: the regional ratios and shares are kept as exact quotients floored once; points (VE + QLP + QTP) are an
  input, because their values are fixed yearly by despacho of the IPDJ board. RDN and RDN2 are inputs computed by the
  three phases (`rdnOf`, `rdn2Of`).
* Art. 11 n.º 4 / 32 n.º 4: the 10 % loss is per withdrawn project, not compounding, floored at zero.
* Art. 12 n.º 7 "efectuem 50% das acções, continuadas, nos dois anos" is read over the biennium as a whole.
* Art. 13 n.º 1 a) and art. 22 n.º 1 a) "no ano seguinte ao da candidatura": all deadlines are in year Y + 1.
* Art. 24 n.º 6 "penalizada em 5% a subtrair ao valor da segunda tranche": 5 % of the first tranche paid (as in
  art. 14 n.º 4 "5 % do valor pago"); the other reading (5 % of the second tranche) is not encoded.
* Art. 30: majoration = base × 5 % × points / 100, points capped at 100 (linear reading of "5 % corresponde à
  pontuação máxima de 100 pontos").
* Art. 34 n.º 1 b) has no heading in the DB text ("b) [...]"); it is read as the pontual measure of art. 27 b).
* Time limits in days (arts. 11, 13, 24, 32, 34) are counted as calendar days; the article does not say otherwise.

## Findings
* `art14_literal_two_instalments_unchanged`, `art36_literal_two_instalments_unchanged` (arts. 14
  n.º 4 and 36 n.º 4): the penalty is «a subtrair ao valor da terceira prestação», but the annual
  modality has no third instalment: it is paid in two (art. 13 n.º 1 a): 60 % + 40 %; art. 34
  n.º 1 a): 70 % + 30 %), and art. 44 n.º 4 also speaks of the «segunda prestação». Only the
  reference is wrong: the articles order the penalty, so it is not without effect. Art. 24 n.º 6
  (PAI), which subtracts it from the second tranche, has no such slip (`art24_penalty_bites`).
* Art. 30: bands "até 1000", "mais de 1000 e menos de 5000", "mais de 5000" leave an establishment with exactly
  5000 students without a formula: `art30_gap_iff`.
* `literal_counts_eq2_twice`, `art10_1a_circular`: the definition of Equação 1 has an addend too
  many. In arts. 9 n.º 1 b), c), n.º 2 a), b) and 10 n.º 1 b), c), n.º 2 a), b) it ends in «+
  Equação 2», and in art. 10 n.º 1 a) in «+ Equação 1 + Equação 2». Only the formula of Equação 1 is
  wrong: the base value is «VB (valor base) = Equação 1 + Equação 2», RDN2 is the «remanescente da
  aplicação da equação 1», and that remainder «é distribuído através da aplicação da equação 2». So
  Equação 2 counts once in the support, and the formula of art. 10 n.º 1 a) has a solution without
  the extra addends. Art. 9 n.º 1 a) has none.

## Notes (not findings)
* Eq. 1 is not normalized: the regional ratios can exceed 1, so the sum of Eq. 1 amounts can exceed RDN and RDN2
  becomes negative (`eq1_can_exceed_rdn`, single applicant in a region above the national rate).
* Art. 30: the formula falls at the 1000- and 5000-student thresholds (`art30_cliff_1000`, `art30_cliff_5000`).
* Art. 33 n.º 2: basic/secondary student associations cannot apply to annual support (art. 28, read in this session),
  so they satisfy both b) (2 × 5000 €) and c) (3 × 1000 €) literally (`art33_overlap`); c) is the special rule.
* Art. 9 n.º 1 a) iii) "subalíneas ii) e iii)", n.º 1 c) ii)/iii) "alínea a)/b)", n.º 2 a) iii) "ii) e ii)": slips
  in the phase cross-references with no effect on the formula.
* Arts. 9/10: "inscritas no RNAJ há mais de três anos" (b) and "há menos de três anos" (c) leave the exact
  three-year anniversary uncovered; immaterial in practice.
* Art. 12 n.º 9 (biennial) and n.º 1 (annual / pontual) both cap structure expenses at 40 %, which makes the
  "Mais de 20/30 % e até 40 %" QTP bands exhaustive (`art9_ratio_band_total`).
* Art. 30 paridade band "Participação de 55 %" (not "até 55 %") leaves below-55 % participation literally
  unbanded; points are set by despacho, so not encoded.

## Left out
Art. 12 n.º 10 (abroad associations: averages, judgment); arts. 16/25/38 n.os 3, 4 (audit report, sanction
proposal); arts. 13/22/34 n.º 2 (publicity duty); arts. 14/24/36 n.os 2, 3 (admissible expense documents); the
point scales of VE / QLP / QTP (despacho).
-/

namespace Law.Acts.Portaria_1230_2006.P013

open Law

/-! ## Documents and delivery (arts. 5, 6, 20, 29) -/

/-- Delivery channels for application documents. -/
inductive Channel
  | deposit
  | registeredLetterAR
  | electronic
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 6 n.º 2 (vigor 2020-12-15). Documents go to IPDJ by deposit, registered letter with AR or electronically. -/
def validChannel : Channel → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 1230/2006 [anexo] art. 5 (vigor 1900-01-01). Biennial PAJ application complete iff all four elements a) to d) accompany it. -/
def biennialComplete (plan2y budget2y evalMethods tocRocDecl : Bool) : Bool :=
  plan2y && budget2y && evalMethods && tocRocDecl

/-- Source: Portaria 1230/2006 [anexo] art. 6 (vigor 2020-12-15). Annual PAJ application: plan and budget for one year, delivered by an admitted channel. -/
def annualPAJAccepted (plan1y budget1y : Bool) (ch : Channel) : Bool :=
  plan1y && budget1y && validChannel ch

/-- Source: Portaria 1230/2006 [anexo] art. 29 (vigor 2020-12-15). Annual PAE application: plan and budget for the civil year, delivered by an admitted channel. -/
def annualPAEAccepted (plan1y budgetCivilYear : Bool) (ch : Channel) : Bool :=
  plan1y && budgetCivilYear && validChannel ch

/-- PAI measures (art. 18 a) / b)). -/
inductive PaiMeasure
  | works      -- measure 1, art. 18 a)
  | equipment  -- measure 2, art. 18 b)
  deriving DecidableEq, Repr

structure PaiApp where
  measure : PaiMeasure
  plan : Bool
  planGivenSameYearPAJorPAE : Bool
  biennialBeneficiary : Bool
  accountingDecl : Bool
  archProjectNeeded : Bool
  archProject : Bool
  specsAndBudget : Bool
  acquiresOrSurface : Bool
  propertyContract : Bool
  minQuotesPerEquipment : Nat
  surfaceYears : Option Nat
  channel : Channel

/-- Source: Portaria 1230/2006 [anexo] art. 20 n.os 1 a 5 (vigor 2020-12-15). PAI documents per measure, exemption of the plan if already given to PAJ/PAE, 20-year minimum surface right, admitted channels. -/
def paiComplete (a : PaiApp) : Bool :=
  let planOk := a.plan || a.planGivenSameYearPAJorPAE
  let acctOk := !a.biennialBeneficiary || a.accountingDecl
  let surfaceOk := match a.surfaceYears with
    | none => true
    | some y => 20 ≤ y
  let specific := match a.measure with
    | .works => (!a.archProjectNeeded || a.archProject) && a.specsAndBudget &&
                (!a.acquiresOrSurface || a.propertyContract)
    | .equipment => 3 ≤ a.minQuotesPerEquipment
  planOk && acctOk && surfaceOk && specific && validChannel a.channel

/-- Source: Portaria 1230/2006 [anexo] art. 20 n.º 6 (vigor 2020-12-15). Priority for measure-1 applications with infrastructure shared by more than one association, formalized in writing. -/
def paiPriority (m : PaiMeasure) (sharingAssocs : Nat) (writtenDoc : Bool) : Bool :=
  m == .works && 2 ≤ sharingAssocs && writtenDoc

theorem art20_surface_19_rejected (a : PaiApp) (h : a.surfaceYears = some 19) :
    paiComplete a = false := by
  simp [paiComplete, h]

/-! ## Support formulas (arts. 9, 10) -/

/-- Applicant categories of arts. 9/10 n.º 1 (associations) and n.º 2 (federations). -/
inductive Cat
  | prevSupported        -- a): supported in the previous biennium / year
  | rnajOver3            -- b): no history, RNAJ for more than three years (federations: no history)
  | rnajUnder3Compliant  -- c): consecutive RNAJ less than three years, full compliance (associations only)
  deriving DecidableEq, Repr

/-- National quantities of the round. -/
structure Round where
  rdn : Cents
  rdn2 : Cents
  totalYoungMembers : Int
  unempCountry : Rate
  popCountry : Rate
  totalPoints : Int

structure Applicant where
  cat : Cat
  prevAmount : Cents
  youngMembers : Int
  unempRegion : Rate
  popRegion : Rate
  points : Int   -- VE + QLP + QTP

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) (vigor 2020-12-15). Equação 1 = RDN × member share × regional youth unemployment ratio × regional youth population ratio. -/
def eq1 (r : Round) (a : Applicant) : Cents :=
  r.rdn * a.youngMembers * a.unempRegion * a.popRegion /
    (r.totalYoungMembers * r.unempCountry * r.popCountry)

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) (vigor 2020-12-15). Equação 2 = RDN2 × (VE + QLP + QTP) / total points of all applications. -/
def eq2 (r : Round) (a : Applicant) : Cents :=
  r.rdn2 * a.points / r.totalPoints

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 c) (vigor 2020-12-15). The development incentive ID has a minimum of twice the IAS. -/
def idValid (id ias : Cents) : Bool := decide (2 * ias ≤ id)

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.os 1 e 2 (vigor 2020-12-15). Base component: 50 % of last support (a), nothing (b), ID (c). -/
def baseComponent (id : Cents) (a : Applicant) : Cents :=
  match a.cat with
  | .prevSupported => a.prevAmount / 2
  | .rnajOver3 => 0
  | .rnajUnder3Compliant => id

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.os 1 e 2 (vigor 2020-12-15). Intended biennial VB = base + Eq. 1 + Eq. 2. -/
def vb (id : Cents) (r : Round) (a : Applicant) : Cents :=
  baseComponent id a + eq1 r a + eq2 r a

/-- Source: Portaria 1230/2006 [anexo] art. 10 n.os 1 e 2 (vigor 2020-12-15). Annual VB with the
slip of the text kept: in b), c) and n.º 2 Equação 1 itself ends in "+ Equação 2", then VB adds
Equação 2 again. `vb` is the amount without the slip. -/
def vbLiteral (id : Cents) (r : Round) (a : Applicant) : Cents :=
  let e1 := match a.cat with
    | .prevSupported => eq1 r a
    | _ => eq1 r a + eq2 r a
  baseComponent id a + e1 + eq2 r a

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) i) (vigor 2020-12-15). Phase i: RDN is the dotação left after the base values. -/
def rdnOf (dotacao : Cents) (bases : List Cents) : Cents := dotacao - bases.foldl (· + ·) 0

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) ii) (vigor 2020-12-15). Phase ii/iii: RDN2 is what is left after Equação 1. -/
def rdn2Of (rdn : Cents) (eq1s : List Cents) : Cents := rdn - eq1s.foldl (· + ·) 0

/-- Finding: the «+ Equação 2» at the end of Equação 1 is an addend too many; keeping it would add
Equação 2 twice. The phases of arts. 9 and 10 show that it counts once (`vb`). -/
theorem literal_counts_eq2_twice (id : Cents) (r : Round) (a : Applicant)
    (h : a.cat ≠ .prevSupported) : vbLiteral id r a = vb id r a + eq2 r a := by
  cases hc : a.cat <;> simp_all [vbLiteral, vb] <;> omega

theorem literal_agrees_9_1_a (id : Cents) (r : Round) (a : Applicant)
    (h : a.cat = .prevSupported) : vbLiteral id r a = vb id r a := by
  simp [vbLiteral, vb, h]

/-- Finding: in art. 10 n.º 1 a) the «+ Equação 1 + Equação 2» at the end of Equação 1 is an addend
too many; kept as written, it would hold only if the other terms cancel. Without it the formula is
the one of art. 9 n.º 1 a). -/
theorem art10_1a_circular (x e1 e2 : Int) (h : e1 = x + e1 + e2) : x + e2 = 0 := by omega

/-- A sole applicant whose region has youth unemployment 1.5 × the national rate gets Eq. 1 above RDN. -/
theorem eq1_can_exceed_rdn :
    let r : Round := ⟨1000000, 0, 100, 10000, 20000, 1⟩
    let a : Applicant := ⟨.rnajOver3, 0, 100, 15000, 20000, 0⟩
    r.rdn < eq1 r a := by decide

/-! ### QTP bands (arts. 9, 10) with the structure caps of art. 12 -/

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) (vigor 2020-12-15). QTP self-financing band: 30 %, > 30 % ≤ 40 %, > 40 %. -/
def selfFinBand (s : Rate) : Option Nat :=
  if 40000 < s then some 3 else if 30000 < s then some 2 else if s = 30000 then some 1 else none

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) (vigor 2020-12-15). QTP biennial youth band: > 6000, 3000 to 6000, < 3000. -/
def youthBand9 (n : Nat) : Nat := if 6000 < n then 3 else if 3000 ≤ n then 2 else 1

/-- Source: Portaria 1230/2006 [anexo] art. 10 n.º 1 a) (vigor 2020-12-15). QTP annual youth band: > 1000, 500 to 1000, < 500 per year. -/
def youthBand10 (n : Nat) : Nat := if 1000 < n then 3 else if 500 ≤ n then 2 else 1

/-- Source: Portaria 1230/2006 [anexo] art. 9 n.º 1 a) (vigor 2020-12-15). QTP biennial HR/structure ratio band: < 10 %, 10–20 %, > 20 % ≤ 40 %. -/
def ratioBand9 (x : Rate) : Option Nat :=
  if x < 10000 then some 1 else if x ≤ 20000 then some 2 else if x ≤ 40000 then some 3 else none

/-- Source: Portaria 1230/2006 [anexo] art. 10 n.º 1 a) (vigor 2020-12-15). QTP annual HR/structure ratio band: < 10 %, 10–30 %, > 30 % ≤ 40 %. -/
def ratioBand10 (x : Rate) : Option Nat :=
  if x < 10000 then some 1 else if x ≤ 30000 then some 2 else if x ≤ 40000 then some 3 else none

/-- Source: Portaria 1230/2006 [anexo] art. 12 n.os 1 e 9 (vigor 2020-12-15). Structure expenses (operation, HR) eligible up to 40 % (pontual/annual: n.º 1; biennial: n.º 9). -/
def structureOk (structCost total : Cents) : Bool := decide (structCost * 100000 ≤ total * 40000)

/-- Source: Portaria 1230/2006 [anexo] art. 12 n.os 2 a 4 (vigor 2020-12-15). IPJ finances at most 70 % (associations, equiparadas, federations) or 50 % (informal groups), in any modality and on final justified costs. -/
def maxShare (informalGroup : Bool) : Rate := if informalGroup then 50000 else 70000

/-- Source: Portaria 1230/2006 [anexo] art. 12 n.os 2 a 4 (vigor 2020-12-15). Financing within the cap of the global budget / justified cost. -/
def financingOk (informalGroup : Bool) (support total : Cents) : Bool :=
  decide (support * 100000 ≤ total * maxShare informalGroup)

theorem art9_ratio_band_total (x : Rate) (h : x ≤ 40000) :
    (ratioBand9 x).isSome ∧ (ratioBand10 x).isSome := by
  unfold ratioBand9 ratioBand10
  constructor <;> split <;> (try rfl) <;> split <;> (try rfl) <;> split <;> first | rfl | (exfalso; unfold Rate at *; omega)

/-- With the 70 % cap of art. 12 n.º 2 a), self-financing is at least 30 %: the "below 30 %" case of the band is unreachable. -/
theorem selfFin_band_reached (support project : Cents) (hp : 0 < project)
    (h : financingOk false support project = true) :
    (selfFinBand (((project - support) * 100000) / project)).isSome := by
  simp [financingOk, maxShare] at h
  unfold Cents at *
  have : 30000 ≤ ((project - support) * 100000) / project := by
    apply (Int.le_ediv_iff_mul_le hp).mpr; omega
  unfold selfFinBand
  split <;> (try rfl) <;> split <;> (try rfl) <;> split <;> first | rfl | (exfalso; unfold Rate at *; omega)

/-! ## Re-budgeting (arts. 11, 32) -/

/-- Source: Portaria 1230/2006 [anexo] art. 11 n.º 1 (vigor 2020-12-15). Distribution proposal due 10 days after the initial support is communicated. -/
def proposalDeadline (communicated : Date) : Date := communicated.addDays 10

/-- Source: Portaria 1230/2006 [anexo] art. 11 n.º 2 (vigor 2020-12-15). Projects that may be re-budgeted: one if fewer than four, else up to 25 % of them. -/
def maxRebudgeted (projects : Nat) : Nat := if projects < 4 then 1 else projects * 25 / 100

/-- Source: Portaria 1230/2006 [anexo] art. 11 n.º 3 (vigor 2020-12-15). Reduction ≤ 40 % of expenses and ≤ 20 % of revenue, objectives, ratios and limits unchanged. -/
def reductionOk (expBudget expCut revBudget revCut : Cents) (objectivesKept ratiosKept limitsKept : Bool) : Bool :=
  decide (expCut * 100 ≤ expBudget * 40) && decide (revCut * 100 ≤ revBudget * 20) &&
    objectivesKept && ratiosKept && limitsKept

/-- Source: Portaria 1230/2006 [anexo] art. 11 n.os 4 e 5 (vigor 2020-12-15). Support after k withdrawn projects (−10 % of the total each); rejected if objectives are no longer met. -/
def supportAfterWithdrawals (total : Cents) (k : Nat) (objectivesMet : Bool) : Cents :=
  if objectivesMet then total - total * (min (10 * k) 100 : Nat) / 100 else 0

/-- Source: Portaria 1230/2006 [anexo] art. 32 (vigor 2020-12-15). PAE: same 10-day proposal, re-budgeting, 40 % / 20 % cuts, 10 % loss and rejection as art. 11. -/
def paeSupportAfterWithdrawals (total : Cents) (k : Nat) (objectivesMet : Bool) : Cents :=
  supportAfterWithdrawals total k objectivesMet

theorem rebudget_le (n : Nat) (h : 1 ≤ n) : 1 ≤ maxRebudgeted n ∧ maxRebudgeted n ≤ n := by
  unfold maxRebudgeted; split <;> omega

/-- Going from 7 to 8 projects keeps the same number (floor of 25 %), while 3 projects allow 1 (33 %). -/
theorem rebudget_floor : maxRebudgeted 7 = 1 ∧ maxRebudgeted 8 = 2 := by decide

/-! ## Pontual limits and exclusivity (art. 12 n.os 5 to 8) -/

/-- Source: Portaria 1230/2006 [anexo] art. 12 n.os 5 e 6 (vigor 2020-12-15). Pontual applications per year and cap each: 1 × 1500 € with annual/biennial support, 4 × 1500 € if only pontual. -/
def pontualLimits (hasAnnualOrBiennial : Bool) : Nat × Cents :=
  if hasAnnualOrBiennial then (1, 150000) else (4, 150000)

/-- Source: Portaria 1230/2006 [anexo] art. 12 n.os 7 e 8 (vigor 2020-12-15). Biennial support needs 50 % of actions over the two years, and excludes annual support in the same year. -/
def biennialAllowed (planned executed : Nat) (annualSameYear : Bool) : Bool :=
  decide (planned * 50 ≤ executed * 100) && !annualSameYear

/-! ## Transfers (arts. 13, 22, 34) -/

/-- Subtract `p` from the tranche at index `i`; no-op if there is no such tranche. -/
def subAt : List Int → Nat → Int → List Int
  | [], _, _ => []
  | x :: xs, 0, p => (x - p) :: xs
  | x :: xs, n + 1, p => x :: subAt xs n p

/-- Source: Portaria 1230/2006 [anexo] art. 13 n.º 1 a) (vigor 2013-01-12). PAJ annual: 60 % by 30 April and 40 % by 31 December of Y+1, the second after the interim report. -/
def art13AnnualOk (candYear : Nat) (t1 interim t2 : Date) : Bool :=
  decide (t1 ≤ ⟨candYear + 1, 4, 30⟩) && decide (interim ≤ t2) && decide (t2 ≤ ⟨candYear + 1, 12, 31⟩)

/-- Source: Portaria 1230/2006 [anexo] art. 13 n.º 1 a) (vigor 2013-01-12). PAJ annual tranche shares: 60 %, 40 %. -/
def art13AnnualShares : List Rate := [60000, 40000]

/-- Source: Portaria 1230/2006 [anexo] art. 13 n.º 1 b) (vigor 2013-01-12). PAJ biennial: 50 % between 15 April and 30 May of year 1, 50 % in the same window of year 2 after the interim report. -/
def art13BiennialOk (year1 : Nat) (t1 interim t2 : Date) : Bool :=
  decide (⟨year1, 4, 15⟩ ≤ t1) && decide (t1 ≤ ⟨year1, 5, 30⟩) &&
  decide (⟨year1 + 1, 4, 15⟩ ≤ t2) && decide (t2 ≤ ⟨year1 + 1, 5, 30⟩) && decide (interim ≤ t2)

/-- Source: Portaria 1230/2006 [anexo] art. 13 n.º 1 c) (vigor 2013-01-12). PAJ pontual: 100 % within 20 days of the approval communication. -/
def art13PontualOk (approvalComm paid : Date) : Bool := decide (paid.toDays ≤ approvalComm.toDays + 20)

/-- Source: Portaria 1230/2006 [anexo] art. 22 n.º 1 a) (vigor 2020-12-15). PAI annual: 60 % between 15 June and 15 July of Y+1, 40 % by 31 December of Y+1 after the interim report. -/
def art22AnnualOk (candYear : Nat) (t1 interim t2 : Date) : Bool :=
  decide (⟨candYear + 1, 6, 15⟩ ≤ t1) && decide (t1 ≤ ⟨candYear + 1, 7, 15⟩) &&
  decide (interim ≤ t2) && decide (t2 ≤ ⟨candYear + 1, 12, 31⟩)

/-- Source: Portaria 1230/2006 [anexo] art. 34 n.º 1 (vigor 2020-12-15). PAE annual: 70 % between 15 April and 30 May of Y+1, 30 % 15 days after the interim report; pontual: 100 % 30 days before the activity. -/
def art34AnnualOk (candYear : Nat) (t1 interim t2 : Date) : Bool :=
  decide (⟨candYear + 1, 4, 15⟩ ≤ t1) && decide (t1 ≤ ⟨candYear + 1, 5, 30⟩) &&
  decide (t2.toDays ≤ interim.toDays + 15)

/-- Source: Portaria 1230/2006 [anexo] art. 34 n.º 1 b) (vigor 2020-12-15). PAE pontual: paid at least 30 days before the activity starts. -/
def art34PontualOk (paid start : Date) : Bool := decide (paid.toDays + 30 ≤ start.toDays)

/-- Source: Portaria 1230/2006 [anexo] art. 34 n.º 1 a) (vigor 2020-12-15). PAE annual tranche shares: 70 %, 30 %. -/
def art34AnnualShares : List Rate := [70000, 30000]

theorem shares_sum_100 :
    art13AnnualShares.foldl (· + ·) 0 = 100000 ∧ art34AnnualShares.foldl (· + ·) 0 = 100000 := by decide

/-! ## Reports and penalties (arts. 14, 24, 36) -/

/-- Annual report deadlines: interim, final, and whether the final replaces the interim. -/
structure ReportDue where
  interim : Option Date
  final : Date

/-- Source: Portaria 1230/2006 [anexo] art. 14 n.º 1 a) (vigor 2013-01-12). PAJ annual: interim by 15 Oct, final by 1 Mar of next year; if the project ends by 1 Oct, the final replaces the interim and is due 15 Oct. -/
def art14Due (execYear : Nat) (completion : Date) : ReportDue :=
  if completion ≤ ⟨execYear, 10, 1⟩ then ⟨none, ⟨execYear, 10, 15⟩⟩
  else ⟨some ⟨execYear, 10, 15⟩, ⟨execYear + 1, 3, 1⟩⟩

/-- Source: Portaria 1230/2006 [anexo] art. 24 n.º 1 a) (vigor 2011-02-08). PAI annual: same deadlines as art. 14 (15 Oct, 1 Mar, replacement if ended by 1 Oct). -/
def art24AnnualDue (execYear : Nat) (completion : Date) : ReportDue := art14Due execYear completion

/-- Source: Portaria 1230/2006 [anexo] art. 36 n.º 1 a) (vigor 2013-01-12). PAE annual: interim by 15 Nov, final by 1 Mar; if the project ends by 1 Nov, the final replaces the interim and is due 15 Nov. -/
def art36Due (execYear : Nat) (completion : Date) : ReportDue :=
  if completion ≤ ⟨execYear, 11, 1⟩ then ⟨none, ⟨execYear, 11, 15⟩⟩
  else ⟨some ⟨execYear, 11, 15⟩, ⟨execYear + 1, 3, 1⟩⟩

/-- Source: Portaria 1230/2006 [anexo] art. 24 n.º 1 b) (vigor 2011-02-08). PAI biennial: interim by 1 Mar of year 2, final by 1 Mar of the year after the second transfer. -/
def art24BiennialDue (year1 secondTransferYear : Nat) : ReportDue :=
  ⟨some ⟨year1 + 1, 3, 1⟩, ⟨secondTransferYear + 1, 3, 1⟩⟩

/-- Source: Portaria 1230/2006 [anexo] art. 24 n.º 3 (vigor 2011-02-08). Acquisitions / surface right: final report within 30 days of the act, otherwise the support is returned. -/
def art24AcquisitionReturn (act report : Date) (support : Cents) : Cents :=
  if report.toDays ≤ act.toDays + 30 then 0 else support

/-- Source: Portaria 1230/2006 [anexo] art. 14 n.os 4 e 5 (vigor 2013-01-12). 5 % of the first two payments if their financial execution is below 40 %, unless under 100 €. -/
def art14Penalty (paid12 executed : Cents) : Cents :=
  if executed * 100 < paid12 * 40 then
    (if paid12 * 5 / 100 < 10000 then 0 else paid12 * 5 / 100)
  else 0

/-- Source: Portaria 1230/2006 [anexo] art. 14 n.º 4 (vigor 2013-01-12). The penalty is subtracted
from the third payment (index 2), as the text says; the annual modality has only two. -/
def art14Apply (tranches : List Cents) (paid12 executed : Cents) : List Cents :=
  subAt tranches 2 (art14Penalty paid12 executed)

/-- Source: Portaria 1230/2006 [anexo] art. 36 n.os 4 e 5 (vigor 2013-01-12). PAE: same 5 % penalty
on the first two payments, subtracted from the third, as the text says (the annual modality has only
two); 100 € floor. -/
def art36Apply (tranches : List Cents) (paid12 executed : Cents) : List Cents :=
  subAt tranches 2 (art14Penalty paid12 executed)

/-- Source: Portaria 1230/2006 [anexo] art. 24 n.os 6 a 8 (vigor 2011-02-08). PAI: 5 % (of the first tranche paid) subtracted from the second if its execution is below 40 %; not for acquisitions; not under 100 €. -/
def art24Apply (tranches : List Cents) (firstPaid executed : Cents) (acquisition : Bool) : List Cents :=
  let pen :=
    if acquisition then 0
    else if executed * 100 < firstPaid * 40 then
      (if firstPaid * 5 / 100 < 10000 then 0 else firstPaid * 5 / 100)
    else 0
  subAt tranches 1 pen

/-- Finding: art. 14 n.º 4 subtracts the penalty from a third instalment, and art. 13 n.º 1 a) has
only two. Only the reference is wrong: the theorem shows what its letter would give, not that the
penalty has no effect. -/
theorem art14_literal_two_instalments_unchanged (t1 t2 paid12 executed : Cents) :
    art14Apply [t1, t2] paid12 executed = [t1, t2] := rfl

theorem art14_penalty_positive : art14Penalty 1000000 0 = 50000 := by decide

/-- Finding: same wrong reference in art. 36 n.º 4 (PAE); art. 34 n.º 1 a) has two instalments. -/
theorem art36_literal_two_instalments_unchanged (t1 t2 paid12 executed : Cents) :
    art36Apply [t1, t2] paid12 executed = [t1, t2] := rfl

/-- Contrast: art. 24 n.º 6 (PAI) refers to the second tranche, which exists. -/
theorem art24_penalty_bites : art24Apply [600000, 400000] 600000 0 false = [600000, 370000] := by decide

/-- The interim report (due 15 Oct) precedes the second-tranche deadline (31 Dec), so at interim time the
second payment need not have been made: "execução ... da segunda prestação" is evaluated before it exists. -/
theorem art14_interim_before_second (y : Nat) (c : Date) (h : ¬ c ≤ ⟨y, 10, 1⟩) :
    (art14Due y c).interim = some ⟨y, 10, 15⟩ ∧ (⟨y, 10, 15⟩ : Date) < ⟨y, 12, 31⟩ := by
  refine ⟨by simp [art14Due, h], ?_⟩
  show y * 10000 + 10 * 100 + 15 < y * 10000 + 12 * 100 + 31
  omega

/-! ## Audits (arts. 16, 25, 38) -/

/-- Minimum number of audits: at least `pct` % of approved applications, rounded up. -/
def minAudits (approved pct : Nat) : Nat := (approved * pct + 99) / 100

/-- Source: Portaria 1230/2006 [anexo] art. 16 n.os 1 e 2 (vigor 2011-02-08). PAJ audits per year: at least 30 % of biennial, 15 % of annual approvals. -/
def pajAudits (biennial annual : Nat) : Nat × Nat := (minAudits biennial 30, minAudits annual 15)

/-- Source: Portaria 1230/2006 [anexo] art. 25 n.os 1 e 2 (vigor 2011-02-08). PAI audits per year: at least 30 % of biennial, 15 % of annual approvals. -/
def paiAudits (biennial annual : Nat) : Nat × Nat := (minAudits biennial 30, minAudits annual 15)

/-- Source: Portaria 1230/2006 [anexo] art. 38 n.º 1 (vigor 2011-02-08). PAE audits per year: at least 15 % of annual approvals. -/
def paeAudits (annual : Nat) : Nat := minAudits annual 15

theorem audits_cover (n : Nat) : n * 15 ≤ paeAudits n * 100 ∧ n * 30 ≤ (pajAudits n 0).1 * 100 := by
  simp only [paeAudits, pajAudits, minAudits]; omega

/-! ## PAI caps (art. 21) -/

/-- Source: Portaria 1230/2006 [anexo] art. 21 (vigor 2011-02-08). PAI cap per year and entity: 50 000 € (measure 1), 2 500 € unless a despacho fixes another (measure 2); self-financing ≥ 30 % of the project. -/
def paiSupportOk (m : PaiMeasure) (despachoCap : Option Cents) (support project selfFin : Cents) : Bool :=
  let cap := match m with
    | .works => 5000000
    | .equipment => despachoCap.getD 250000
  decide (support ≤ cap) && decide (project * 30 ≤ selfFin * 100)

/-! ## PAE annual formula (art. 30) and limits (art. 33) -/

/-- Source: Portaria 1230/2006 [anexo] art. 30 a) a c) (vigor 2020-12-15). (IAS multiple, divisor) by number of students: ≤ 1000: (8, 50); > 1000 and < 5000: (6, 55); > 5000: (4, 60). -/
def band30 (students : Nat) : Option (Int × Int) :=
  if students ≤ 1000 then some (8, 50)
  else if students < 5000 then some (6, 55)
  else if 5000 < students then some (4, 60)
  else none

/-- Source: Portaria 1230/2006 [anexo] art. 30 (vigor 2020-12-15). Base value before majoration: k × IAS + IAS × students / d; federations (d)) use (4, 60) on the average of members. -/
def vb30 (ias : Cents) (students : Nat) (federation : Bool) (avgStudents : Nat) : Option Cents :=
  if federation then some (4 * ias + ias * avgStudents / 60)
  else (band30 students).map fun (k, d) => k * ias + ias * students / d

/-- Source: Portaria 1230/2006 [anexo] art. 30 (vigor 2020-12-15). Majoration up to 5 %, 5 % for 100 points, linear. -/
def total30 (base : Cents) (points : Nat) : Cents :=
  base + base * 5 * (min points 100 : Nat) / 10000

/-- Finding: exactly 5000 students is the only count with no formula. -/
theorem art30_gap_iff (n : Nat) : band30 n = none ↔ n = 5000 := by
  unfold band30
  split
  · simp; omega
  · split
    · simp; omega
    · split
      · simp; omega
      · simp; omega

theorem art30_cliff_1000 (ias : Int) (h : 0 < ias) :
    6 * ias + ias * 1001 / 55 < 8 * ias + ias * 1000 / 50 := by omega

theorem art30_cliff_5000 (ias : Int) (h : 0 < ias) :
    4 * ias + ias * 5001 / 60 < 6 * ias + ias * 4999 / 55 := by omega

/-- Student association kinds for art. 33. -/
inductive StudentAssoc
  | higherEdAppliedAnnual
  | higherEdNoAnnual
  | basicSecondary
  | federationNoAnnual
  deriving DecidableEq, Repr

/-- Source: Portaria 1230/2006 [anexo] art. 33 n.º 2 (vigor 2020-12-15). Pontual limits (applications, cap each) under each alínea that applies: a) 1 × 1500 €, b) 2 × 5000 €, c) 3 × 1000 €. -/
def art33Limits (k : StudentAssoc) (appliedAnnual : Bool) : List (Nat × Cents) :=
  (if k == .higherEdAppliedAnnual then [(1, 150000)] else []) ++
  (if !appliedAnnual && k != .higherEdAppliedAnnual then [(2, 500000)] else []) ++
  (if k == .basicSecondary then [(3, 100000)] else [])

/-- Source: Portaria 1230/2006 [anexo] art. 33 n.os 1, 3 e 4 (vigor 2020-12-15). Structure expenses ≤ 40 %; self-financing ≥ 30 % (higher education) or ≥ 15 % (basic/secondary). -/
def art33Ok (basicSecondary : Bool) (structCost project selfFin : Cents) : Bool :=
  decide (structCost * 100 ≤ project * 40) &&
  decide (project * (if basicSecondary then 15 else 30) ≤ selfFin * 100)

/-- Note: a basic/secondary association (never an annual applicant, art. 28) falls under both b) and c). -/
theorem art33_overlap : art33Limits .basicSecondary false = [(2, 500000), (3, 100000)] := by decide

end Law.Acts.Portaria_1230_2006.P013
