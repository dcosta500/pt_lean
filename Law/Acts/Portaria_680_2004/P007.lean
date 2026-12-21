import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 680/2004 (Regulamento de Aplicação da Intervenção Florestação de Terras Agrícolas, RURIS), part 7

## Articles formalized
Anexo: 3 (definitions with numeric tests: agricultor 25 % / 25 % / 10 %, área agrupada, povoamentos mistos,
superfície agrícola), 6 (maximum premium periods 5 / 20 years), 7 (beneficiaries and which aids each may get),
8 (access conditions: 0,50-250 ha, technician above 20 ha, start rules), 9 (eligible expenses: 2 % guarantees cap,
12 % design cap with € 3 242 / € 1 600 ceilings, 15 % infrastructure cap), 10 (aid rates 100/85/90/75/60/40 %,
10 % uplift, premiums), 11 (sequential projects, 2-year / 3-year replacement window), 12 (simplified project up to
20 ha), 14 (90/120-day tacit approval, 80 % budget exception, 10 working-day correction), 15 (1-year start and
3-year completion deadlines), 16 (obligations: maintenance periods, grazing, 10 working-day force-majeure notice,
release after 10 years), 17 (payments: 20 % advance against 110 % guarantee, annuity timing, pro-rata payment,
deferral), 21 (assignment: loss premium stops, 5-year bar), 23 (transitional rules around 12 Dec 2002).
Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates `Rate` (milli-percent). Areas are in m² (1 ha = 10 000 m²). Shares are milli-percent.
* Periods in days are counted with an input day-kind `c : Nat → Bool` on `Date.toDays` numbers via
  `Law.Prazos.addC` (start day excluded); "dias úteis" uses a working-day calendar supplied by the caller.
  Periods in months/years use `Law.Prazos.addMonths`.
* Missing annex tables (I densities, III maximum contiguous areas, VI maintenance premium values, VII loss-premium
  values, VIII loss-premium periods and minimum densities) and the costs of despacho 8147/2001 are parameters.
* 10 n.º 1: several alíneas can apply at once; specific before general: a) (public bodies, baldios) first, then
  f) (fast-growing species by farmers), c), b), d), e). `rate_overlap_d_f` shows d) and f) literally overlap.
* 10 n.º 2 "majorado uma só vez em 10%" is read multiplicatively (amount × 1,1); `rate_le_100` shows no rate
  then exceeds 100 %.
* 9 n.º 1 d) caps guarantees at 2 % of «montante total das despesas elegíveis», which includes the guarantee itself;
  encoded literally (g ≤ 2 % of (rest + g), i.e. 49 g ≤ rest); `guarantee_literal_ge_exclusive` shows it allows at
  least as much as the "2 % of the other expenses" reading.
* 11 n.º 3: the two-year window is counted from the destruction (the text gives no start).
* 3 l): the canopy (< 15 %) and tree-density tests are applied to every surface, not only natural pastures.
* 16 n.º 1 c): "10 anos ou ... o respectivo período de atribuição" is read as the loss-premium period replacing
  10 years (`maintainYearsLiteral`); `maintain_readings_differ` shows it differs from d)'s "nunca inferior a 10 anos"
  when the period is under 10 years (whether anexo VIII has such periods is not in the DB, hence a note).
* Judgement facts (consolidated stand, justified delay, regularity of the project, IFAP authorisations) are `Bool`s.

## Notes (not findings)
* Art. 10 has two n.º 4 in the DB (with and without "após a arborização ou rearborização"); the second is used.
* 16 n.º 5 cites minimum densities in «anexo VII», but anexo VII holds loss-premium values; anexo VIII is headed
  "... e densidades mínimas" and its heading cites 16 n.º 5. Evident slip. Likewise anexo VII/VIII headings cite
  10 n.º 6 / 17 n.º 7 where the text now has 10 n.º 7 / 17 n.º 8.
* 17 n.º 8 is "(Revogado.)" but its alíneas a)-b) remain in the DB text: DB artefact, not encoded.
* 12 n.º 2 (simplified ≤ 20 ha) and 8 n.º 1 d) (technician only above 20 ha) never conflict
  (`simplified_no_technician`); a simplified project has no minimum area (8 n.º 2, `simplified_no_min_area`).
* 9 n.º 2 restricts some expenses to agricultural-land afforestation or 4.1 c) reafforestation, which is all that
  art. 4 makes eligible anyway (b) infrastructures are only "complementares"), so it rarely bites.

## Findings
* 23 n.º 1 covers applications «formalizadas após 12 de Dezembro de 2002», n.º 2 those «apresentadas
  antes de 12 de Dezembro de 2002»; an application submitted on 12 Dec 2002 itself is in neither: it
  is neither placed under the new Regulation with deadlines from its entry into force nor required
  to be reformulated (`transitional_gap_12_dec_2002`). «Após» and «antes de» both exclude the day
  itself, and n.os 3 to 5 deal with other matters.

## Left out
Arts. 3 c)-i) and f) (qualitative definitions), anexo II species list, the content of the despachos and annex
tables, art. 13 analysis criteria, sanctions (art. 20).
-/

namespace Law.Acts.Portaria_680_2004.P007
open Law

/-- 1 ha in m². -/
def ha : Nat := 10000

/-! ## Art. 3 — definitions -/

/-- Shares of a natural person's working time and income from farming (milli-percent). -/
structure Person where
  timeShare : Rate
  incomeShare : Rate

/-- Source: Portaria 680/2004 [anexo] art. 3 a) (vigor 1900-01-01). Natural-person farmer: ≥ 25 % of working
time in farming and ≥ 25 % of income from it. -/
def farmerNatural (p : Person) : Bool :=
  decide (25000 ≤ p.timeShare) && decide (25000 ≤ p.incomeShare)

structure Manager where
  natural : Bool
  partner : Bool
  capitalShare : Rate
  person : Person

/-- Source: Portaria 680/2004 [anexo] art. 3 a) (vigor 1900-01-01). Legal-person farmer: farming by statute and
one administrator/manager who is a natural person, partner with ≥ 10 % of capital and a farmer himself. -/
def farmerLegal (statuteFarming : Bool) (managers : List Manager) : Bool :=
  statuteFarming && managers.any (fun m =>
    m.natural && m.partner && decide (10000 ≤ m.capitalShare) && farmerNatural m.person)

structure GroupedArea where
  holdings : List Nat          -- m² held by each titular
  contiguous : Nat             -- largest continuous area, m²
  commonPlanYears : Nat
  lossPremiumYears : Nat

/-- Source: Portaria 680/2004 [anexo] art. 3 b) (vigor 1900-01-01). Área agrupada: ≥ 2 titulares, common plan for
max(loss-premium period, 10) years, ≥ 5 ha continuous, no titular above 75 % of the total. -/
def isGroupedArea (g : GroupedArea) : Bool :=
  let total := g.holdings.foldl (· + ·) 0
  decide (2 ≤ (g.holdings.filter (· > 0)).length) &&
  decide (max g.lossPremiumYears 10 ≤ g.commonPlanYears) &&
  decide (5 * ha ≤ g.contiguous) &&
  g.holdings.all (fun h => decide (h * 100 ≤ 75 * total))

/-- Source: Portaria 680/2004 [anexo] art. 3 j) (vigor 1900-01-01). Povoamento misto: more than one species and
none reaching 75 % (shares in milli-percent). -/
def isMixedStand (shares : List Rate) : Bool :=
  decide (2 ≤ shares.length) && shares.all (fun s => decide (s < 75000))

inductive TreeGroup | folhosa | resinosa deriving DecidableEq

/-- Source: Portaria 680/2004 [anexo] art. 3 l) (vigor 1900-01-01). Height band (cm) in which the anexo I
density test applies: 2-5 m for folhosas, 1,5-5 m for resinosas. -/
def inHeightBand : TreeGroup → Nat → Bool
  | .folhosa, h => decide (200 ≤ h) && decide (h ≤ 500)
  | .resinosa, h => decide (150 ≤ h) && decide (h ≤ 500)

structure Land where
  regularUse10y : Bool       -- regular agricultural use in the last 10 years
  fallowYears : Nat          -- current fallow (pousio), years
  naturalPasture : Bool
  stockingMilliCN : Nat      -- CN/ha × 1000
  canopyShare : Rate         -- horizontal projection of forest crowns, milli-percent
  trees : List (TreeGroup × Nat)  -- tree groups present with height in cm
  densityBelowAnexoI : Bool  -- anexo I (missing in DB) test for trees in the band

/-- Source: Portaria 680/2004 [anexo] art. 3 l) (vigor 1900-01-01). Superfície agrícola: regular farming use in the
last 10 years (fallows up to 6 years) or natural pasture with ≥ 0,15 CN, crowns < 15 %, and anexo I density for trees
in the height band. -/
def isAgriculturalSurface (l : Land) : Bool :=
  ((l.regularUse10y && decide (l.fallowYears ≤ 6)) || (l.naturalPasture && decide (150 ≤ l.stockingMilliCN))) &&
  decide (l.canopyShare < 15000) &&
  (!(l.trees.any (fun t => inHeightBand t.1 t.2)) || l.densityBelowAnexoI)

/-! ## Art. 6, 7 — premiums and beneficiaries -/

/-- Source: Portaria 680/2004 [anexo] art. 6 n.º 1 a) (vigor 1900-01-01). Maximum years of maintenance premium. -/
def maxMaintenanceYears : Nat := 5
/-- Source: Portaria 680/2004 [anexo] art. 6 n.º 1 b) (vigor 1900-01-01). Maximum years of loss-of-income premium. -/
def maxLossYears : Nat := 20

/-- Source: Portaria 680/2004 [anexo] art. 6 n.º 1 b), n.º 2 (vigor 1900-01-01). Loss-premium years: the anexo VIII
period capped at 20, or, for 4.1 c) reafforestation, the remaining period under the earlier legislation. -/
def lossPremiumYears (reafforestation41c : Bool) (anexoVIII remaining : Nat) : Nat :=
  if reafforestation41c then remaining else min anexoVIII maxLossYears

inductive Beneficiary | farmer | baldios | adminCentral | adminLocal | otherHolder deriving DecidableEq

inductive Aid | investment | consolidation | maintenance | lossPremium | complementary deriving DecidableEq

def Beneficiary.isPublic : Beneficiary → Bool
  | .adminCentral | .adminLocal => true
  | _ => false

/-- Source: Portaria 680/2004 [anexo] art. 7 n.º 2 (vigor 1900-01-01). All but central administration may entrust
the project to associations, cooperatives or forest fund managers. -/
def mayDelegate (b : Beneficiary) : Bool := b != .adminCentral

/-- Source: Portaria 680/2004 [anexo] art. 7 n.º 1, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Aid available: no one
under early retirement; fast-growing species (< 20-year rotation) only for farmers and (with art. 9 n.º 6) only
investment aid; public bodies only investment + 2-year consolidation; loss premium only for 7.1 a), b), d). -/
def aidAvailable (b : Beneficiary) (earlyRetirement fastGrowing : Bool) (k : Aid) : Bool :=
  !earlyRetirement &&
  (!fastGrowing || (b == .farmer && k == .investment)) &&
  (if b.isPublic then (k == .investment || k == .consolidation) else k != .consolidation) &&
  (k != .lossPremium || b == .farmer || b == .baldios || b == .otherHolder)

/-- Source: Portaria 680/2004 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Years of consolidation aid for public bodies. -/
def consolidationYears : Nat := 2

/-- 7 n.º 4 and 10 n.º 7 agree: public bodies never get the loss premium. -/
theorem public_no_loss_premium (b : Beneficiary) (r f : Bool) (h : b.isPublic = true) :
    aidAvailable b r f .lossPremium = false := by
  cases b <;> cases r <;> cases f <;> simp_all [aidAvailable, Beneficiary.isPublic]

/-- Fast-growing species get investment aid only (7 n.º 3, 9 n.º 6). -/
theorem fastGrowing_only_investment (b : Beneficiary) (r : Bool) (k : Aid)
    (h : aidAvailable b r true k = true) : k = .investment ∧ b = .farmer := by
  cases b <;> cases r <;> cases k <;> simp_all [aidAvailable, Beneficiary.isPublic]

/-! ## Art. 8, 12 — access conditions -/

/-- Source: Portaria 680/2004 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Simplified project allowed up to 20 ha. -/
def simplifiedAllowed (area : Nat) : Bool := decide (area ≤ 20 * ha)

/-- Source: Portaria 680/2004 [anexo] art. 8 n.º 1 d) (vigor 1900-01-01). Qualified technician needed above 20 ha. -/
def technicianRequired (area : Nat) : Bool := decide (20 * ha < area)

structure Project where
  area : Nat
  hasForestPlan : Bool
  startedBeforeApplication : Bool
  technicianQualified : Bool
  simplified : Bool
  grouped : Bool
  fundManager : Bool

/-- Source: Portaria 680/2004 [anexo] art. 8 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). 0,50-250 ha (no minimum for
simplified projects, no maximum for grouped areas or fund managers), forest plan, not started before application,
qualified technician above 20 ha; with art. 12 n.º 2 for the simplified form. -/
def accessOk (p : Project) : Bool :=
  (p.simplified || decide (5000 ≤ p.area)) &&
  (p.grouped || p.fundManager || decide (p.area ≤ 250 * ha)) &&
  p.hasForestPlan && !p.startedBeforeApplication &&
  (!technicianRequired p.area || p.technicianQualified) &&
  (!p.simplified || simplifiedAllowed p.area)

/-- Source: Portaria 680/2004 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Fast-growing species must respect the
anexo III maximum continuous areas (table missing: parameter). -/
def fastGrowingAreaOk (maxAnexoIII contiguousFastGrowing : Nat) : Bool :=
  decide (contiguousFastGrowing ≤ maxAnexoIII)

/-- Source: Portaria 680/2004 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Works may start after the application,
but those using 4.1 c) or 10 n.os 5-6 aids only after the IFAP inspection. -/
def mayStartWorks (applied usesInspectedAid inspected : Bool) : Bool :=
  applied && (!usesInspectedAid || inspected)

theorem simplified_no_technician (a : Nat) (h : simplifiedAllowed a = true) :
    technicianRequired a = false := by
  simp [simplifiedAllowed, technicianRequired, ha] at *; omega

theorem simplified_no_min_area :
    accessOk ⟨1, true, false, false, true, false, false⟩ = true := by decide

/-! ## Art. 9 — eligible expenses -/

structure Expenses where
  planting : Cents        -- 9.1 a) i)
  protections : Cents     -- 9.1 a) ii), iii)
  infra : Cents           -- 9.1 b)
  design : Cents          -- 9.1 c)
  guarantee : Cents       -- 9.1 d)

/-- Source: Portaria 680/2004 [anexo] art. 9 n.º 1 d) (vigor 1900-01-01). Guarantee costs up to 2 % of the total
eligible expenses (which include them): 100 g ≤ 2 (rest + g). -/
def guaranteeOk (rest g : Cents) : Bool := decide (100 * g ≤ 2 * (rest + g))

/-- Alternative reading: 2 % of the other eligible expenses. -/
def guaranteeOkExclusive (rest g : Cents) : Bool := decide (100 * g ≤ 2 * rest)

theorem guarantee_literal_ge_exclusive (rest g : Cents) (h0 : 0 ≤ g)
    (h : guaranteeOkExclusive rest g = true) : guaranteeOk rest g = true := by
  unfold guaranteeOk guaranteeOkExclusive at *
  have h' := of_decide_eq_true h
  exact decide_eq_true (by unfold Cents at *; omega)

/-- Source: Portaria 680/2004 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Design/monitoring/cartography cap: 12 % of
eligible a) + b), at most € 3 242, or € 1 600 for simplified projects. -/
def designCap (simplified : Bool) (ab : Cents) : Cents :=
  min (ab * 12 / 100) (if simplified then 160000 else 324200)

/-- Source: Portaria 680/2004 [anexo] art. 9 n.º 7 (vigor 1900-01-01). Infrastructure cap: 15 % of eligible a). -/
def infraCap (a : Cents) : Cents := a * 15 / 100

/-- Source: Portaria 680/2004 [anexo] art. 9 n.º 1, n.º 2, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). Eligible total:
a) ii)-iii), b), c), d) only in qualifying projects (agricultural-land afforestation or 4.1 c)); simplified projects
only a) and c); caps of n.º 5 and n.º 7; guarantees only within the 2 % cap. Costs per despacho 8147/2001 (n.º 3)
are assumed already applied to the inputs. -/
def eligibleTotal (e : Expenses) (qualifying simplified : Bool) : Cents :=
  let a := e.planting + (if qualifying then e.protections else 0)
  let b := if qualifying && !simplified then min e.infra (infraCap a) else 0
  let c := if qualifying then min e.design (designCap simplified (a + b)) else 0
  let rest := a + b + c
  let d := if qualifying && !simplified && guaranteeOk rest e.guarantee then e.guarantee else 0
  rest + d

theorem designCap_le (s : Bool) (ab : Cents) : designCap s ab ≤ 324200 := by
  unfold designCap; unfold Cents at *; cases s <;> simp <;> omega

/-! ## Art. 10 — aid rates and premiums -/

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Base investment-aid rate: a) 100 % public
bodies and baldios; f) 40 % fast-growing species by farmers; c) 90 % grouped areas run by art. 7 n.º 2 entities;
b) 85 % grouped areas; d) 75 % farmers; e) 60 % others. -/
def baseRate (b : Beneficiary) (grouped byEntity fastGrowing : Bool) : Rate :=
  if b.isPublic || b == .baldios then 100000
  else if fastGrowing && b == .farmer then 40000
  else if grouped && byEntity then 90000
  else if grouped then 85000
  else if b == .farmer then 75000
  else 60000

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Uplift ×1,1 once when > 50 % of the area is
in RNAP/ZPE/Lista Nacional de Sítios with approved plans and positive opinion; not for alínea a). -/
def aidRate (b : Beneficiary) (grouped byEntity fastGrowing protectedMajority : Bool) : Rate :=
  let r := baseRate b grouped byEntity fastGrowing
  if r = 100000 then r else if protectedMajority then r * 11 / 10 else r

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Investment aid amount (floored). -/
def investmentAid (eligible : Cents) (r : Rate) : Cents := eligible * r / 100000

theorem rate_le_100 (b : Beneficiary) (g e f p : Bool) : aidRate b g e f p ≤ 100000 := by
  cases b <;> cases g <;> cases e <;> cases f <;> cases p <;> decide

/-- A farmer planting fast-growing species meets both d) (75 %) and f) (40 %). -/
theorem rate_overlap_d_f : baseRate .farmer false false true = 40000 ∧ baseRate .farmer false false false = 75000 :=
  by decide

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Consolidation aid: expenses incurred up to
the anexo VI maximum. -/
def consolidationAid (spent maxAnexoVI : Cents) : Cents := min spent maxAnexoVI

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Maintenance premium: anexo VI annual value
for five years after afforestation. -/
def maintenancePremiumTotal (annualAnexoVI : Cents) : Cents := annualAnexoVI * 5

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Fire complementary premium: 100 % of the
maintenance premium on the affected part, if notified under art. 16 n.º 3. -/
def fireComplement (notified : Bool) (premium : Cents) (affected total : Nat) : Cents :=
  if notified && total > 0 then premium * affected / total else 0

/-- Source: Portaria 680/2004 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Calamity complementary premium:
proportional to severity, up to 100 % of the maintenance premium. -/
def calamityComplement (premium : Cents) (severity : Rate) : Cents :=
  premium * (max 0 (min severity 100000)) / 100000

theorem calamity_le (p : Cents) (s : Rate) (hp : 0 ≤ p) : calamityComplement p s ≤ p := by
  unfold calamityComplement
  unfold Cents Rate at *
  have h1 : max 0 (min s 100000) ≤ 100000 := by omega
  have h2 : 0 ≤ max 0 (min s 100000) := by omega
  have : p * max 0 (min s 100000) ≤ p * 100000 := Int.mul_le_mul_of_nonneg_left h1 hp
  have := Int.ediv_le_ediv (by decide : (0:Int) < 100000) this
  simp at this; omega

/-! ## Art. 11, 15 — sequence and execution deadlines -/

/-- Source: Portaria 680/2004 [anexo] art. 11 n.º 1, n.º 2 (vigor 1900-01-01). A further project may be formalised
only when the previous one is concluded (auto de fecho approved), except 4.1 c) reafforestation. -/
def mayFormalizeNext (previousClosed reafforestation41c : Bool) : Bool := previousClosed || reafforestation41c

/-- Source: Portaria 680/2004 [anexo] art. 11 n.º 3, n.º 4 (vigor 1900-01-01). Last day to present a replacement
project after destruction: two years, three for 2003 fires. -/
def replacementDeadline (destruction : Date) (fire2003 : Bool) : Date :=
  Law.Prazos.addMonths destruction (if fire2003 then 36 else 24)

/-- Source: Portaria 680/2004 [anexo] art. 15 n.º 1, n.º 3 (vigor 1900-01-01). Execution on time: start within one
year of approval, end by the proposed date, itself at most three years after approval, unless IFAP extended. -/
def executionOnTime (approval start finish proposedEnd : Date) (extended : Bool) : Bool :=
  extended ||
  (decide (start ≤ Law.Prazos.addMonths approval 12) && decide (finish ≤ proposedEnd) &&
   decide (proposedEnd ≤ Law.Prazos.addMonths approval 36))

/-! ## Art. 14 — decision -/

/-- Source: Portaria 680/2004 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Decision period: 90 days for simplified
projects, 120 for the others. -/
def decisionDays (simplified : Bool) : Nat := if simplified then 90 else 120

/-- Source: Portaria 680/2004 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Budget exception: commitments 2000-2006
reach 80 % of the total budget. -/
def budgetTight (commitments budget : Cents) : Bool := decide (80 * budget ≤ 100 * commitments)

/-- Source: Portaria 680/2004 [anexo] art. 14 n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). Tacit approval on day `today`
(day numbers, counting kind `c`) if undecided after the period, unless budget is tight or it is 4.1 c). -/
def tacitlyApproved (c : Nat → Bool) (submitted today : Nat) (simplified decided tight reaff : Bool) : Bool :=
  !decided && !tight && !reaff && decide (Law.Prazos.addC c submitted (decisionDays simplified) < today)

/-- Source: Portaria 680/2004 [anexo] art. 14 n.º 7 (vigor 1900-01-01). Deficiencies must be corrected within
10 working days of the invitation, or the application is refused. -/
def correctionDeadline (workingDay : Nat → Bool) (invitation : Nat) : Nat :=
  Law.Prazos.addC workingDay invitation 10

theorem no_tacit_if_tight (c : Nat → Bool) (s t : Nat) (simp' d r : Bool) :
    tacitlyApproved c s t simp' d true r = false := by simp [tacitlyApproved]

/-! ## Art. 16 — obligations -/

/-- Source: Portaria 680/2004 [anexo] art. 16 n.º 1 c) (vigor 2014-02-07). Years the stand must be kept: 10, or the
loss-premium period when there is one (literal reading). -/
def maintainYearsLiteral (lossPremium : Option Nat) : Nat := lossPremium.getD 10

/-- Source: Portaria 680/2004 [anexo] art. 16 n.º 1 d) (vigor 2014-02-07). Years the forest plan must be followed:
the loss-premium period, never under 10. -/
def planYears (lossPremium : Option Nat) : Nat := max (lossPremium.getD 0) 10

theorem maintain_readings_differ (n : Nat) (h : n < 10) :
    maintainYearsLiteral (some n) < planYears (some n) := by
  simp [maintainYearsLiteral, planYears]; omega

inductive Grazer | sheep | other deriving DecidableEq

/-- Source: Portaria 680/2004 [anexo] art. 16 n.º 1 e) (vigor 2014-02-07). Grazing as vegetation control: sheep
after the maintenance-premium period and with a consolidated stand; other species after 10 years from the end of
installation. `yearsSince` counts from the conclusion of installation. -/
def grazingAllowed (g : Grazer) (yearsSince maintenanceEnd : Nat) (consolidated : Bool) : Bool :=
  match g with
  | .sheep => decide (maintenanceEnd < yearsSince) && consolidated
  | .other => decide (10 ≤ yearsSince)

/-- Source: Portaria 680/2004 [anexo] art. 16 n.º 3 (vigor 2014-02-07). Force majeure must be notified within
10 working days of the event, later only if justified. -/
def forceMajeureOnTime (workingDay : Nat → Bool) (event notice : Nat) (justified : Bool) : Bool :=
  justified || decide (notice ≤ Law.Prazos.addC workingDay event 10)

/-- Source: Portaria 680/2004 [anexo] art. 16 n.º 6 (vigor 2014-02-07). After the 10-year minimum the beneficiary
may waive loss premiums and ask release; granted only if the project is confirmed regular. -/
def releaseGranted (yearsElapsed : Nat) (requested regular : Bool) : Bool :=
  decide (10 ≤ yearsElapsed) && requested && regular

/-! ## Art. 17 — payments -/

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Advance up to 20 % of total investment,
against a bank guarantee of 110 % of the advance. -/
def advanceOk (investment advance guarantee : Cents) : Bool :=
  decide (100 * advance ≤ 20 * investment) && decide (100 * advance * 110 ≤ 100 * 100 * guarantee)

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 3, n.º 4 (vigor 1900-01-01). An investment payment needs the
livro de obra opening term and the livro, expense proofs (not for simplified projects), and for the last tranche
the approved auto de fecho. -/
def investmentPaymentOk (openingTerm book proofs simplified last closed : Bool) : Bool :=
  openingTerm && book && (simplified || proofs) && (!last || closed)

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 5 (vigor 1900-01-01). First maintenance annuity: year after the
end of installation, subject to the approved auto de fecho. -/
def firstMaintenanceYear (installationEndYear : Nat) : Nat := installationEndYear + 1

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 6 (vigor 1900-01-01). First loss-premium annuity: year after the
start of installation. -/
def firstLossYear (installationStartYear : Nat) : Nat := installationStartYear + 1

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 9 (vigor 1900-01-01). Partial destruction not attributable to the
beneficiary: premiums paid on the part still in good condition. -/
def premiumAfterDamage (premium : Cents) (surviving total : Nat) : Cents :=
  if total = 0 then 0 else premium * surviving / total

/-- Source: Portaria 680/2004 [anexo] art. 17 n.º 10 (vigor 1900-01-01). Payments without budget cover move to the
next year. -/
def paymentYear (dueYear : Nat) (covered : Bool) : Nat := if covered then dueYear else dueYear + 1

/-! ## Art. 21 — assignment -/

/-- Source: Portaria 680/2004 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Assignment needs an eligible assignee and
prior IFAP authorisation. -/
def assignmentAllowed (assigneeEligible authorised : Bool) : Bool := assigneeEligible && authorised

/-- Source: Portaria 680/2004 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Loss premium after an assignment. -/
def lossPremiumAfterAssignment (assigned : Bool) (premium : Cents) : Cents := if assigned then 0 else premium

/-- Source: Portaria 680/2004 [anexo] art. 21 n.º 3 (vigor 1900-01-01). The assignor may not apply for five years. -/
def assignorMayApply (assignment application : Date) : Bool :=
  decide (Law.Prazos.addMonths assignment 60 ≤ application)

/-! ## Art. 23 — transitional rules -/

def cutoff : Date := ⟨2002, 12, 12⟩

/-- Source: Portaria 680/2004 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Pending applications formalised after
12 Dec 2002 fall under this Regulation, with art. 14 n.º 2 periods counted from its entry into force. -/
def underNewRules (submitted : Date) : Bool := decide (cutoff < submitted)

/-- Source: Portaria 680/2004 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Start of the decision period (day numbers). -/
def decisionStart (submitted entryIntoForce : Date) : Nat :=
  if underNewRules submitted && decide (submitted < entryIntoForce) then entryIntoForce.toDays else submitted.toDays

/-- Source: Portaria 680/2004 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Applications submitted before 12 Dec 2002
under Portaria 94-A/2001 must be reformulated within three months of entry into force, or are cancelled. -/
def mustReformulate (submitted : Date) : Bool := decide (submitted < cutoff)

def cancelledForNoReformulation (submitted entryIntoForce : Date) (reformulated : Option Date) : Bool :=
  mustReformulate submitted &&
  match reformulated with
  | none => true
  | some r => decide (Law.Prazos.addMonths entryIntoForce 3 < r)

/-- Source: Portaria 680/2004 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Art. 17 applies retroactively, except the
first loss-premium annuity where the year after the start of installation has already passed. -/
def art17Applies (firstLossAnnuity : Bool) (yearAfterStartElapsed : Bool) : Bool :=
  !(firstLossAnnuity && yearAfterStartElapsed)

/-- Source: Portaria 680/2004 [anexo] art. 23 n.º 4, n.º 5 (vigor 1900-01-01). Reg. 2080/92 applications by
early-retirement cessantes received by 31 Dec 1999 and undecided get no loss premium; only expenses after
6 Jan 2000 are eligible. -/
def cessanteLossPremium (cessante undecided : Bool) (received : Date) : Bool :=
  !(cessante && undecided && decide (received ≤ ⟨1999, 12, 31⟩))

def cessanteExpenseEligible (expense : Date) : Bool := decide ((⟨2000, 1, 6⟩ : Date) < expense)

/-- FINDING: an application submitted on 12 Dec 2002 is under neither n.º 1 nor n.º 2 of art. 23. -/
theorem transitional_gap_12_dec_2002 :
    underNewRules ⟨2002, 12, 12⟩ = false ∧ mustReformulate ⟨2002, 12, 12⟩ = false := by decide

/-- Every other valid date falls in exactly one of the two regimes. -/
theorem transitional_partition (d : Date) (h : d.key ≠ cutoff.key) :
    underNewRules d = true ∨ mustReformulate d = true := by
  have : cutoff.key < d.key ∨ d.key < cutoff.key := by omega
  rcases this with h1 | h1
  · left; exact decide_eq_true h1
  · right; exact decide_eq_true h1

end Law.Acts.Portaria_680_2004.P007
