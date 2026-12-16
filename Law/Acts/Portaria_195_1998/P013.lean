import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 195/1998 (regulamento de ajudas às explorações agrícolas), batch 013

## Articles formalized (all in the [anexo], vigor 1900-01-01)
* 2 (definições): agricultor a título principal (singular and colectiva), capacidade profissional bastante,
  UHT = 1920 hours, rendimento do trabalho (family farms / projects up to 45 000 ECU vs. the rest with 4 % and 5 %
  capital charges), jovem agricultor (more than 18 and less than 40), exploração agrícola familiar (≤ 2 UHT).
* 4 (access to investment aid): the three access routes of n.º 1, the cumulative duties of n.º 2, the five-year
  commitment, the substitute above 70, the floor of 2200 ECU and the 120 % rendimento-de-referência ceiling.
* 5 (eligible investments): dairy (50 cows/UHT, 80/exploração, +15 % above 1,6 UHT, 60 % forage, quota), beef
  density (2 CN/ha, 3 CN/ha up to 15 CN), ovine/caprine/equine forage, pigs (no new places, 35 % feed, sow = 6,5
  fatteners), bee-keeping, game, storage/processing, diversification cap (2/3 and 90 000 / 180 000 ECU), excluded
  sectors, baldios pro rata, first purchase of live fixed capital only.
* 6 (ceilings 90 000 ECU per UHT and 180 000 per exploração), 7 (rates 35/20, 45/30 in regiões desfavorecidas),
  8 (at most four instalments, first after 25 %), 9 (three plans per six years, cumulative ceiling),
  10 (explorações associadas: conditions, six years, multiplied ceilings capped at 540 000, cows capped at 200).
* 11, 13 (jovens agricultores: +25 % supplement; installation premium 15 000 / 10 000 ECU; housing 20 % up to
  12 500 / 10 000 ECU within 20 km), 12 and 14 (eligibility for these aids).
* 15 (aid above the per-exploração ceiling: art. 7 rates between 180 000 and 360 000 ECU, +25 % for jovens,
  interest subsidy above; pro rata of the qualifying components), 17 and 19 (national aid for explorações above /
  not above one UHT; 45 000 ECU split; five-year continuity unless seareiro/rendeiro).
* 22 (plan preparation costs: 2 % up to 1250 ECU, weighted-average rate), 24 (purchase of rustic land),
  26 (five-year bookkeeping), 30, 31, 32 (agrupamentos: objectives, ten years, 90 % grant, cap 8500 A + 9600 B,
  40/30/30 payment), 36 and 40 (management and replacement services: members, technicians, ratios),
  44 (75 % / 50 % for the collective investments of art. 42).

## Modelling choices and readings
* Money in ECU cents (`EcuCents := Int`, same arithmetic as `Law.Cents`); rates in milli-percent (`Rate`).
  Products `amount * rate` are kept exact (units of 10⁻⁵ ECU cent), as the text does not say how to round.
* Labour in hours: art. 2 4) defines one UHT as 1920 hours, so "x por UHT" and "1,6 UHT" become exact
  comparisons on hours (`1,6 UHT = 3072 h`).
* Livestock in milli-CN and forage area in m²: "d CN/ha" is `cnMilli * 10 ≤ d * areaM2`. The conversion table of
  anexo I (CN per animal) is not in this batch: CN is an input.
* Ages in completed years; "mais de 18 e menos de 40" is `18 < age ∧ age < 40` on completed years.
* Periods in years (five, six, seven, ten years "a contar de") use `Law.Prazos.addMonths` with `12 * k` (CC
  art. 279 c) month arithmetic as implemented there).
* Judgment-based conditions (market needs, viabilidade, "região desfavorecida", "zona de montanha", qualification
  recognised by the Ministry, ...) are `Bool` inputs.
* Interest-subsidy aid (art. 15 n.º 2 b), 18, 24 n.º 7 b)) depends on credit lines to be set by another portaria:
  only the base on which it applies is computed.
* Art. 6 / 15 n.º 4 / 7: when the ceiling binds, the eligible amount of each component is the capped total
  apportioned in proportion to the component weights (the method stated in art. 15 n.º 4; art. 7 itself is silent).
* Art. 31 n.º 4-5: A and B are the percentages themselves (100 % / 80 %, 30 % / 80 % / 100 %) applied as factors.

## Notes (not findings)
* `dairyCap_associated` vs art. 10 n.º 6: 80 cows times the number of explorações is capped at 200, so from three
  explorações on the multiplication no longer helps.
* `beef_density_cliff`: the 3 CN/ha rule for herds up to 15 CN makes the density test non-monotone: 15 CN on 5 ha
  passes, 16 CN on 5 ha fails (needs 8 ha). A deliberate small-herd relief, not an error.
* `art31_cap_le_18100`: the formula 8500 A + 9600 B never exceeds the 18 100 ECU of n.º 2, reaching it only with
  A = B = 100 %, so n.º 2 and n.º 3 are consistent.
* `art10_members_le_10`: each associate must hold at least 10 % of the capital, so an exploração associada has at
  most 10 associates (implied, not stated).
* `nationalAid_cliff_45000` (art. 19): one ECU above 45 000 the grant of art. 7 is replaced by the interest
  subsidy of art. 18 (read from the DB). Also, art. 19 n.º 1 grants aid only for the first plan when the
  investment is up to 45 000 ECU, while n.º 2 applies to any plan above 45 000 ECU: a later small plan of an
  exploração not above one UHT gets no aid (`later_small_plan_no_aid`). Design choice; not reported.
* Art. 15 n.º 1 covers only the excess over the per-exploração limit (180 000 ECU). For an exploração whose
  per-UHT limit binds (e.g. 1 UHT: 90 000 ECU) the slice between that limit and 180 000 ECU is aided by neither
  article (`art15_gap_per_uht`). The text says "por exploração agrícola" expressly, so this is read as intended.
* Art. 12 n.º 1 g) counts the five years "a contar da data de aprovação do plano de melhoria", but under e) a
  jovem may present only a plano de exploração; the start is then read as the approval of that plan.
* Art. 14 n.º 1 b) cites "alíneas c), d), f), g) e h) do artigo 12.º" without "n.º 1"; read as art. 12 n.º 1.
  Art. 40 n.º 1 c) requires a technician "qualificado nos termos do n.º 2 do artigo 2.º", i.e. capacidade
  profissional bastante as defined for farmers; coherent if odd, encoded literally.
* Art. 2 3), 8), 9), 11), 12), 14)-16) are classificatory definitions without computation beyond what is encoded;
  9) refers to Directive 86/467/CEE, so "região desfavorecida" is an input.

## Findings
None.

## Left out
Documents to file with the DGDR (36 n.º 1 a), 40 n.º 1 a)), confirmation competence of the direcções regionais
(4 n.º 3), the corrective valuation of land (24 n.º 6, an administrative assessment, taken as an input), the content
of the credit lines (interest subsidies).
-/

namespace Law.Acts.Portaria_195_1998.P013

open Law

/-- Amounts in ECU, in cents (same integer arithmetic as `Law.Cents`). -/
abbrev EcuCents := Int

/-- `n` ECU in cents. -/
def ecu (n : Int) : EcuCents := n * 100

/-! ## Article 2 — definitions -/

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 4 (vigor 1900-01-01). One unidade homem trabalho (UHT) is 1920
hours of work per year. -/
def uhtHours : Nat := 1920

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 1 a) (vigor 1900-01-01). Agricultor a título principal, natural
person: farm income ≥ 50 % of global income, more than 50 % of working time on the farm, and no other activity
taking more than half of a full-time professional schedule. -/
def atpSingular (farmIncome globalIncome : Int) (farmHours totalHours : Nat)
    (otherActivityOverHalfTime : Bool) : Bool :=
  decide (2 * farmIncome ≥ globalIncome) && decide (2 * farmHours > totalHours) && !otherActivityOverHalfTime

/-- A manager (administrador / gerente) of a legal person, for art. 2 n.º 1 b) and art. 4 n.º 1 c). -/
structure Manager where
  naturalPerson : Bool
  partner : Bool
  /-- share of capital, milli-percent -/
  capital : Rate
  farmHours : Nat
  totalHours : Nat
  farmIncome : Int
  agriIncome : Int
  globalIncome : Int

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 1 b) (vigor 1900-01-01). Agricultor a título principal, legal
person: object exclusively agricultural; every manager is a natural person and partner, dedicates more than 50 %
of working time to the farm and earns at least 50 % of income there; the managers jointly hold ≥ 10 % of capital. -/
def atpColectiva (exclusivelyAgricultural : Bool) (ms : List Manager) : Bool :=
  exclusivelyAgricultural && !ms.isEmpty &&
  ms.all (fun m => m.naturalPerson && m.partner && decide (2 * m.farmHours > m.totalHours) &&
    decide (2 * m.farmIncome ≥ m.globalIncome)) &&
  decide ((ms.map (·.capital)).foldl (· + ·) 0 ≥ 10000)

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Capacidade profissional bastante: a
qualifying degree (a), a recognised training course of at least 150 hours (b), or work in farming in at least
three of the five years before the application (c); for a legal person, a responsible manager meeting a)-c) (d). -/
def capacidadeIndividual (degree : Bool) (courseHours : Nat) (courseRecognised : Bool)
    (yearsWorkedInLast5 : Nat) : Bool :=
  degree || (courseRecognised && decide (courseHours ≥ 150)) || decide (yearsWorkedInLast5 ≥ 3)

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 2 d) (vigor 1900-01-01). Legal person: some responsible manager
meets a), b) or c). -/
def capacidadeColectiva (managersQualified : List Bool) : Bool := managersQualified.any id

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 6 (vigor 1900-01-01). Rendimento do trabalho: wages paid plus the
operating result; outside family farms and projects up to 45 000 ECU, minus 4 % of land capital and 5 % of working
capital. Result in units of 10⁻⁵ ECU cent (exact). -/
def rendimentoTrabalho (familyFarm : Bool) (projectValue wages result landCapital workingCapital : EcuCents) :
    Int :=
  let base := (wages + result) * 100000
  if familyFarm || projectValue ≤ ecu 45000 then base
  else base - landCapital * 4000 - workingCapital * 5000

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 7 (vigor 1900-01-01). Jovem agricultor: more than 18 and less
than 40 years old (completed years) at the date of the application. -/
def jovemAgricultor (age : Nat) : Bool := 18 < age && age < 40

/-- Source: Portaria 195/1998 [anexo] art. 2 n.º 10 (vigor 1900-01-01). Exploração agrícola familiar: the household
supplies ≥ 50 % of the labour needs and earns ≥ 50 % of its income there, and labour needs do not exceed 2 UHT. -/
def exploracaoFamiliar (familyHours neededHours : Nat) (householdFarmIncome householdIncome : Int) : Bool :=
  decide (2 * familyHours ≥ neededHours) && decide (2 * householdFarmIncome ≥ householdIncome) &&
  decide (neededHours ≤ 2 * uhtHours)

/-! ## Article 4 — access to investment aid -/

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 1 b) (vigor 1900-01-01). Natural person not ATP: ≥ 50 % of
global income from agricultural, forestry, tourism or craft activities on the farm or subsidised nature
preservation, agricultural part ≥ 25 %, and outside work not more than half of total working time. -/
def accessPluriactiveSingular (onFarmIncome agriIncome globalIncome : Int) (outsideHours totalHours : Nat) :
    Bool :=
  decide (2 * onFarmIncome ≥ globalIncome) && decide (4 * agriIncome ≥ globalIncome) &&
  decide (2 * outsideHours ≤ totalHours)

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 1 c) (vigor 1900-01-01). Legal person not ATP with the object of
b): every manager is a natural person and partner, holds ≥ 10 % of capital, gives ≥ 50 % of working time to those
activities, earns ≥ 50 % of income from them with the agricultural part ≥ 25 %. -/
def accessPluriactiveColectiva (objectOk : Bool) (ms : List Manager) : Bool :=
  objectOk && !ms.isEmpty &&
  ms.all (fun m => m.naturalPerson && m.partner && decide (m.capital ≥ 10000) &&
    decide (2 * m.farmHours ≥ m.totalHours) && decide (2 * m.farmIncome ≥ m.globalIncome) &&
    decide (4 * m.agriIncome ≥ m.globalIncome))

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 1 (vigor 1900-01-01). One of the three access routes: ATP or a
commitment to become ATP by the end of the plan (a), or the pluriactive routes (b), (c). -/
def accessRoute (atp commitsToBecomeAtp pluriactive : Bool) : Bool :=
  atp || commitsToBecomeAtp || pluriactive

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Further duties: capacidade profissional,
plano de melhoria, simplified accounts from the year after the contract, five-year activity commitment. -/
def art4Duties (capacidade plano accounts activity : Bool) : Bool := capacidade && plano && accounts && activity

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 2 d) (vigor 1900-01-01). The activity commitment lasts at least
five years from approval of the plan and in any case until the plan's term. -/
def activityCommitmentEnd (approval planTerm : Date) : Date :=
  let five := Law.Prazos.addMonths approval 60
  if five.key ≥ planTerm.key then five else planTerm

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Beneficiaries older than 70 must indicate a
substitute with capacidade profissional bastante. -/
def substituteOk (age : Nat) (hasQualifiedSubstitute : Bool) : Bool := age ≤ 70 || hasQualifiedSubstitute

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Investment of at least 2200 ECU, on a farm
whose rendimento do trabalho per UHT does not exceed 120 % of the rendimento de referência (a parameter). Labour
per UHT computed from hours: `rt / (hours / 1920)`. -/
def art4Thresholds (investment : EcuCents) (rtScaled : Int) (labourHours : Nat) (refIncome : EcuCents) : Bool :=
  decide (investment ≥ ecu 2200) &&
  decide (labourHours > 0) &&
  -- rtScaled is in 10⁻⁵ cent; rt/UHT ≤ 1,2 ref  ⇔  rtScaled * 1920 ≤ 120000 * ref * hours
  decide (rtScaled * (uhtHours : Int) ≤ 120000 * refIncome * (labourHours : Int))

/-- Source: Portaria 195/1998 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Full eligibility under art. 4. -/
def art4Eligible (route duties : Bool) (age : Nat) (substitute : Bool) (thresholds : Bool) : Bool :=
  route && duties && substituteOk age substitute && thresholds

/-! ## Article 5 — eligible investments -/

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Dairy: cows after the investment ≤ 50 per
UHT and ≤ 80 per exploração or, with more than 1,6 UHT used exclusively in dairy, no increase above 15 %; forage for
≥ 60 % of needs; milk quota available. `capPerFarm` is 80 (or the art. 10 n.º 6 multiplied figure). -/
def dairyOk (capPerFarm : Nat) (cowsBefore cowsAfter dairyHours : Nat) (forageUF needUF : Nat) (quota : Bool) :
    Bool :=
  let headCap := decide (cowsAfter * uhtHours ≤ 50 * dairyHours) && decide (cowsAfter ≤ capPerFarm)
  let growthCap := decide (5 * dairyHours > 8 * uhtHours) && decide (100 * cowsAfter ≤ 115 * cowsBefore)
  (headCap || growthCap) && decide (100 * forageUF ≥ 60 * needUF) && quota

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 2 a) (vigor 1900-01-01). Cows per exploração. -/
def dairyCapPerFarm : Nat := 80

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Maximum density in CN/ha: 3 when the herd
does not exceed 15 CN, otherwise 2 (n.º 3 a)). -/
def maxDensity (cnMilli : Nat) : Nat := if cnMilli ≤ 15000 then 3 else 2

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Beef investments, except environmental,
hygiene or welfare ones without capacity increase, require density within the limit and forage for ≥ 60 % of
needs. -/
def beefOk (exempt : Bool) (cnMilli areaM2 forageUF needUF : Nat) : Bool :=
  exempt || (decide (cnMilli * 10 ≤ maxDensity cnMilli * areaM2) && decide (100 * forageUF ≥ 60 * needUF))

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 13 (vigor 1900-01-01). Baldios count for forage capacity in
proportion to the heads of this farm using them (floor). -/
def forageArea (ownM2 baldioM2 ownHeads totalHeads : Nat) : Nat :=
  ownM2 + (if totalHeads = 0 then 0 else baldioM2 * ownHeads / totalHeads)

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 5 (vigor 1900-01-01). Ovine, caprine, equine: forage for ≥ 60 %
of needs. -/
def smallRuminantOk (forageUF needUF : Nat) : Bool := decide (100 * forageUF ≥ 60 * needUF)

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 7 (vigor 1900-01-01). Capacity in half fattening-pig units: a
breeding sow equals 6,5 fattening pigs. -/
def pigPlacesHalf (fatteners sows : Nat) : Nat := 2 * fatteners + 13 * sows

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 6 (vigor 1900-01-01). Pigs: no increase in places and, at the end
of the plan, own feed production ≥ 35 % of consumption. -/
def pigOk (fatBefore sowsBefore fatAfter sowsAfter feedUF consumedUF : Nat) : Bool :=
  decide (pigPlacesHalf fatAfter sowsAfter ≤ pigPlacesHalf fatBefore sowsBefore) &&
  decide (100 * feedUF ≥ 35 * consumedUF)

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 8 (vigor 1900-01-01). Bee-keeping: complementary to other
activities, or exclusive by installed bee-keepers or newcomers with specific training or experience. -/
def beeOk (complementary installed trainedOrExperienced : Bool) : Bool :=
  complementary || installed || trainedOrExperienced

/-- Game investments, art. 5 n.º 9. -/
inductive Game | birdBreeding | mammalBreeding | huntingResources

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 9 (vigor 1900-01-01). Game birds only for restocking or hunts;
game mammals for restocking, hunts or slaughter; resources only on land under the special regime with the
applicant responsible for the whole land. -/
def gameOk : Game → (birdsOnlyRestockOrHunt specialRegime wholeLand : Bool) → Bool
  | .birdBreeding, b, _, _ => b
  | .mammalBreeding, _, _, _ => true
  | .huntingResources, _, s, w => s && w

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 10 (vigor 1900-01-01). Storage, processing, marketing: only for
products of the exploração. -/
def storageOk (ownProducts : Bool) : Bool := ownProducts

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 11 (vigor 1900-01-01). Diversification investments (n.º 1 b))
count up to 2/3 of the total and 90 000 ECU (180 000 in regiões desfavorecidas) per exploração. -/
def diversificationEligible (diversification total : EcuCents) (lfa : Bool) : EcuCents :=
  min diversification (min (2 * total / 3) (if lfa then ecu 180000 else ecu 90000))

/-- Sectors and purchases of art. 5 n.º 12. -/
inductive Item | poultryEggs | land | pigs | fatteningCalves | other

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 12 (vigor 1900-01-01). No aid for poultry and eggs, nor for buying
land, pigs or fattening calves (land purchase is under chapter III). -/
def itemAidable : Item → Bool
  | .other => true
  | _ => false

/-- Source: Portaria 195/1998 [anexo] art. 5 n.º 14 (vigor 1900-01-01). Live fixed capital: only the first purchase
in the plan is aided. -/
def liveCapitalAidable (purchaseIndex : Nat) : Bool := purchaseIndex = 1

/-! ## Articles 6 to 10 — ceilings, rates, payment, repetition, associations -/

/-- Source: Portaria 195/1998 [anexo] art. 6 (vigor 1900-01-01). Eligible ceiling: 90 000 ECU per UHT at the end of
the plan (from hours: `90 000 · hours / 1920`, floor) and 180 000 ECU per exploração. -/
def art6Ceiling (labourHours : Nat) : EcuCents :=
  min (ecu 90000 * (labourHours : Int) / (uhtHours : Int)) (ecu 180000)

/-- Source: Portaria 195/1998 [anexo] art. 7 (vigor 1900-01-01). Rates (milli-percent) on land capital and fixed
working capital: 35 % / 20 %, or 45 % / 30 % in a região desfavorecida. -/
def art7Rates (lfa : Bool) : Rate × Rate := if lfa then (45000, 30000) else (35000, 20000)

/-- Source: Portaria 195/1998 [anexo] art. 7 (vigor 1900-01-01). Aid on eligible components, exact (10⁻⁵ ECU cent). -/
def art7Aid (lfa : Bool) (land working : EcuCents) : Int :=
  land * (art7Rates lfa).1 + working * (art7Rates lfa).2

/-- Source: Portaria 195/1998 [anexo] art. 6 (vigor 1900-01-01). Aid with the ceiling applied pro rata to the
components (reading of art. 15 n.º 4); exact numerator divided once at the end (floor). -/
def cappedAid (lfa : Bool) (land working cap : EcuCents) : Int :=
  let total := land + working
  if total ≤ cap then art7Aid lfa land working
  else art7Aid lfa land working * cap / total

/-- Source: Portaria 195/1998 [anexo] art. 8 n.º 2 (vigor 1900-01-01). At most four instalments, the first only
after at least 25 % of the investment is realised. -/
def paymentScheduleOk (instalments : Nat) (realisedAtFirst investment : EcuCents) : Bool :=
  decide (1 ≤ instalments) && decide (instalments ≤ 4) && decide (4 * realisedAtFirst ≥ investment)

/-- Source: Portaria 195/1998 [anexo] art. 9 n.º 2 (vigor 1900-01-01). In any six-year period at most three plans
per beneficiary, and the aided investments together within the art. 6 ceiling. -/
def newPlanAccepted (plansInWindow : Nat) (previousEligible thisEligible ceiling : EcuCents) : Bool :=
  decide (plansInWindow < 3) && decide (previousEligible + thisEligible ≤ ceiling)

/-- Sum of a list of shares. -/
def sumShares : List Rate → Int
  | [] => 0
  | x :: t => x + sumShares t

/-- Source: Portaria 195/1998 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Associated explorações: exclusive farming
object, all associates natural persons with at least two thirds ATP, none below 10 % of the capital, previously
managed autonomously. Shares in milli-percent of the capital social (they add up to 100 %). -/
def associationOk (exclusiveFarming : Bool) (shares : List Rate) (atpCount : Nat) (allNatural autonomous : Bool) :
    Bool :=
  exclusiveFarming && allNatural && autonomous && !shares.isEmpty &&
  decide (3 * atpCount ≥ 2 * shares.length) && decide (sumShares shares = 100000) &&
  shares.all (fun s => decide (s ≥ 10000))

/-- Source: Portaria 195/1998 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Minimum duration of six years. -/
def associationMinEnd (constitution : Date) : Date := Law.Prazos.addMonths constitution 72

/-- Source: Portaria 195/1998 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Ceilings of art. 6 and art. 9 n.º 2
multiplied by the number of explorações, at most 540 000 ECU; not in aquaculture. -/
def associatedCeiling (aquaculture : Bool) (n : Nat) (single : EcuCents) : EcuCents :=
  if aquaculture then single else min (single * (n : Int)) (ecu 540000)

/-- Source: Portaria 195/1998 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Dairy cows per exploração (art. 5 n.º 2 a))
multiplied by the number of explorações, at most 200. -/
def dairyCapAssociated (n : Nat) : Nat := min (dairyCapPerFarm * n) 200

/-! ## Articles 11 to 14 — jovens agricultores -/

/-- Source: Portaria 195/1998 [anexo] art. 11 b) (vigor 1900-01-01). Supplement of 25 % of the aid of the previous
subsection (exact, multiplied by 4 to stay integral: returns 4 × total). -/
def youngTotalTimes4 (baseAid : Int) : Int := 4 * baseAid + baseAid

/-- Source: Portaria 195/1998 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Installation premium: 15 000 ECU when the
jovem also gets the art. 11 b) aid, 10 000 ECU otherwise. -/
def installationPremium (getsArt11b : Bool) : EcuCents := if getsArt11b then ecu 15000 else ecu 10000

/-- Location of the rural dwelling for art. 13 n.º 2. -/
inductive Dwelling | onFarm | offFarm (kmFromSeat : Nat)

/-- Source: Portaria 195/1998 [anexo] art. 13 n.º 2 (vigor 1900-01-01). 20 % of the housing investment, up to
12 500 ECU on the farm, 10 000 ECU off the farm within 20 km of the assento de lavoura; nothing otherwise. Exact
(10⁻⁵ ECU cent). -/
def housingAid (investment : EcuCents) : Dwelling → Int
  | .onFarm => min (investment * 20000) (ecu 12500 * 100000)
  | .offFarm km => if km ≤ 20 then min (investment * 20000) (ecu 10000 * 100000) else 0

/-- Source: Portaria 195/1998 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Installation aid: installs as manager (a),
as ATP or under art. 4 n.º 1 b) (b), qualification of n.º 2 (c), farm needing ≥ 1 UHT within two years (d), plan
(e), accounts (f), five-year commitment (g), substitute if military service pending (h); n.º 3 excludes comodato,
n.º 4 excludes a spouse of a past beneficiary on the same farm. -/
def installationEligible (age : Nat) (manager atpOrB qualified plan accounts commitment : Bool)
    (hoursNeededAt2Years : Nat) (militaryPending substitute comodato spouseBenefited : Bool) : Bool :=
  jovemAgricultor age && manager && atpOrB && qualified && decide (hoursNeededAt2Years ≥ uhtHours) &&
  plan && accounts && commitment && (!militaryPending || substitute) && !comodato && !spouseBenefited

/-- Source: Portaria 195/1998 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Qualificação profissional bastante: a
degree in the field or a recognised course of at least 150 hours (no experience route, unlike art. 2 n.º 2 c)). -/
def qualificacaoJovem (degree : Bool) (courseHours : Nat) (courseRecognised : Bool) : Bool :=
  degree || (courseRecognised && decide (courseHours ≥ 150))

/-- Source: Portaria 195/1998 [anexo] art. 12 n.º 1 g) (vigor 1900-01-01). Five years from approval of the plan or,
where applicable, until its term (start read as approval of the plan presented). -/
def youngCommitmentEnd (approval planTerm : Date) : Date := activityCommitmentEnd approval planTerm

/-- Source: Portaria 195/1998 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Art. 11 b) aid: ATP (or art. 12 n.º 1 b))
for less than five years, or committing to install; art. 12 n.º 1 c), d), f), g), h); a plano de melhoria. -/
def investmentSupplementEligible (age : Nat) (yearsAsFarmer : Nat) (commitsToInstall : Bool)
    (art12cdfgh planoMelhoria : Bool) : Bool :=
  jovemAgricultor age && (decide (yearsAsFarmer < 5) || commitsToInstall) && art12cdfgh && planoMelhoria

/-- Source: Portaria 195/1998 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Legal persons whose associates are all
jovens agricultores meeting art. 12 n.º 1 and art. 14 n.º 1 (n.º 3: also co-responsible first installation). -/
def colectivaYoungEligible (associatesEligible : List Bool) : Bool :=
  !associatesEligible.isEmpty && associatesEligible.all id

/-- Source: Portaria 195/1998 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Aids of art. 13 also to managing partners
of legal persons meeting art. 12. -/
def managingPartnerAid (meetsArt12 : Bool) (premium : EcuCents) : EcuCents := if meetsArt12 then premium else 0

/-! ## Article 15 — aid above the per-exploração ceiling -/

/-- Source: Portaria 195/1998 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Splits the total investment into the slice
180 000–360 000 ECU (art. 7/8 grant) and the slice above 360 000 ECU (interest subsidy). -/
def art15Slices (total : EcuCents) : EcuCents × EcuCents :=
  (max 0 (min total (ecu 360000) - ecu 180000), max 0 (total - ecu 360000))

/-- Source: Portaria 195/1998 [anexo] art. 15 n.º 4 (vigor 1900-01-01). The aided part of a slice is the slice times
the weight of the qualifying components (n.º 1 a)-d)) in the total (floor). -/
def qualifyingPart (slice qualifying total : EcuCents) : EcuCents :=
  if total = 0 then 0 else slice * qualifying / total

/-- Source: Portaria 195/1998 [anexo] art. 15 n.º 2 a) (vigor 1900-01-01). Grant on the 180 000–360 000 slice at
art. 7 rates (land / working split of the qualifying slice given by the caller), majorated 25 % for jovens
(n.º 3); result × 4, exact. -/
def art15GrantTimes4 (lfa young : Bool) (land working : EcuCents) : Int :=
  let a := art7Aid lfa land working
  if young then 5 * a else 4 * a

/-! ## Articles 17 and 19 — national aid -/

/-- Source: Portaria 195/1998 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Explorações needing more than one UHT. -/
def aboveOneUht (hours : Nat) : Bool := hours > uhtHours

/-- Source: Portaria 195/1998 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Aid only on the part up to 90 000 ECU per
UHT and 180 000 ECU per exploração over six years, whatever the number of plans. -/
def art17Base (hours : Nat) (previousInWindow thisInvestment : EcuCents) : EcuCents :=
  max 0 (min thisInvestment (art6Ceiling hours - previousInWindow))

/-- Source: Portaria 195/1998 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Continuity duty (five years and until the
term) unless seareiro or rendeiro (n.º 3), who instead may not get two aids for the same inanimate fixed capital in
five years. -/
def continuityRequired (seareiroOuRendeiro : Bool) : Bool := !seareiroOuRendeiro

/-- Form of national aid. -/
inductive NationalAid | grant (amountScaled : Int) | interestSubsidy (base : EcuCents) | none
  deriving DecidableEq

/-- Source: Portaria 195/1998 [anexo] art. 18 (vigor 1900-01-01). The aid of art. 17 is an interest subsidy (credit
line set by another portaria). -/
def art18Form (base : EcuCents) : NationalAid := .interestSubsidy base

/-- Source: Portaria 195/1998 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Exploração not above one UHT: investment up
to 45 000 ECU and first plan → grant as in art. 7; above 45 000 ECU → art. 18 form (n.º 2); a later plan up to
45 000 ECU gets nothing. Requires art. 4 n.º 2 a). -/
def art19Aid (capacidade : Bool) (firstPlan lfa : Bool) (land working : EcuCents) : NationalAid :=
  if !capacidade then .none
  else if land + working ≤ ecu 45000 then
    (if firstPlan then .grant (art7Aid lfa land working) else .none)
  else art18Form (land + working)

/-- Source: Portaria 195/1998 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Continuity duty of five years and until
the term, except seareiros and rendeiros (n.º 4). -/
def art19ContinuityEnd (seareiroOuRendeiro : Bool) (approval planTerm : Date) : Option Date :=
  if seareiroOuRendeiro then none else some (activityCommitmentEnd approval planTerm)

/-! ## Article 22 — plan preparation costs -/

/-- Source: Portaria 195/1998 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Eligible plan cost: up to 2 % of the aided
investment and 1250 ECU. -/
def planCostEligible (cost investment : EcuCents) : EcuCents :=
  min cost (min (investment * 2 / 100) (ecu 1250))

/-- Source: Portaria 195/1998 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Aid at the weighted average rate of the
components: eligible cost × total component aid / investment (aid exact in 10⁻⁵ cent). -/
def planCostAid (eligible investment : EcuCents) (componentAid : Int) : Int :=
  if investment = 0 then 0 else eligible * componentAid / investment

/-! ## Article 24 — purchase of rustic land -/

/-- Beneficiary categories of art. 24 n.º 1. -/
inductive Buyer
  | youngFirst (landValue totalInvestment : EcuCents)
  | cessionario
  | rendeiro (yearsFarming : Nat)
  | neighbour (yearsOwner : Nat)
  | coHeir
  | coOwner

/-- Source: Portaria 195/1998 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Category conditions: land ≤ 65 % of the
investment for jovens (a); rendeiros farming the land for more than three years (c); owners for at least three
years of a neighbouring plot (d); others by status. n.º 2: b)-f) also need an art. 4 n.º 1 route and a plan. -/
def buyerOk (accessRouteAndPlan : Bool) : Buyer → Bool
  | .youngFirst land total => decide (100 * land ≤ 65 * total)
  | .cessionario => accessRouteAndPlan
  | .rendeiro y => decide (y > 3) && accessRouteAndPlan
  | .neighbour y => decide (y ≥ 3) && accessRouteAndPlan
  | .coHeir => accessRouteAndPlan
  | .coOwner => accessRouteAndPlan

/-- Source: Portaria 195/1998 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Activity on the land for at least seven
years; n.º 4: landless livestock excluded. -/
def landCommitmentEnd (acquisition : Date) : Date := Law.Prazos.addMonths acquisition 84

/-- Source: Portaria 195/1998 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Base capped at 180 000 ECU per beneficiary,
540 000 ECU for associated explorações in an emparcelamento operation; on the value after corrective valuation
(n.º 6). -/
def landBase (assessedValue : EcuCents) (associatedEmparcelamento : Bool) : EcuCents :=
  min assessedValue (if associatedEmparcelamento then ecu 540000 else ecu 180000)

/-- Source: Portaria 195/1998 [anexo] art. 24 n.º 7 (vigor 1900-01-01). Jovens: grant of 33 % (41 % in região
desfavorecida) unless they opt for the interest subsidy (n.º 8); others: interest subsidy. -/
def landAid (young optsSubsidy lfa landless : Bool) (base : EcuCents) : NationalAid :=
  if landless then .none
  else if young && !optsSubsidy then .grant (base * (if lfa then 41000 else 33000))
  else .interestSubsidy base

/-! ## Articles 26 to 32 — agrupamentos -/

/-- Source: Portaria 195/1998 [anexo] art. 26 (vigor 1900-01-01). Bookkeeping kept for five years from the grant. -/
def bookkeepingEnd (grant : Date) : Date := Law.Prazos.addMonths grant 60

/-- Source: Portaria 195/1998 [anexo] art. 30 (vigor 1900-01-01). One of the objectives a)-d), a ten-year activity
commitment from the grant, and assured viability. -/
def art30Ok (objective tenYearCommitment viable : Bool) : Bool := objective && tenYearCommitment && viable

/-- Source: Portaria 195/1998 [anexo] art. 30 n.º 2 a) (vigor 1900-01-01). End of the ten-year commitment. -/
def art30CommitmentEnd (grant : Date) : Date := Law.Prazos.addMonths grant 120

/-- Agrupamento type for art. 31 n.º 4. -/
inductive GroupType | cooperative | groupFarming | farmersAssociation | other

/-- Source: Portaria 195/1998 [anexo] art. 31 n.º 4 (vigor 1900-01-01). Coefficient A: 100 % for agricultural
cooperatives, group farming companies and farmers' associations, 80 % otherwise. -/
def coefA : GroupType → Rate
  | .other => 80000
  | _ => 100000

/-- Source: Portaria 195/1998 [anexo] art. 31 n.º 5 (vigor 1900-01-01). Coefficient B: 30 % up to 4 associates,
80 % from 5 to 10, 100 % above 10. -/
def coefB (members : Nat) : Rate := if members ≤ 4 then 30000 else if members ≤ 10 then 80000 else 100000

/-- Source: Portaria 195/1998 [anexo] art. 31 n.º 3 (vigor 1900-01-01). Maximum = 8500 A + 9600 B (ECU cents). -/
def art31Max (t : GroupType) (members : Nat) : EcuCents :=
  (ecu 8500 * coefA t + ecu 9600 * coefB members) / 100000

/-- Source: Portaria 195/1998 [anexo] art. 31 n.º 1 (vigor 1900-01-01). 90 % of eligible expenses, capped by the
formula and by 18 100 ECU (n.º 2); in ECU cents, floor. -/
def art31Aid (t : GroupType) (members : Nat) (eligible : EcuCents) : EcuCents :=
  min (eligible * 90 / 100) (min (art31Max t members) (ecu 18100))

/-- Source: Portaria 195/1998 [anexo] art. 32 (vigor 1900-01-01). Three annual instalments: 40 %, 30 %, 30 %. -/
def art32Shares : List Rate := [40000, 30000, 30000]

/-! ## Articles 36 and 40 — management and replacement services -/

/-- Source: Portaria 195/1998 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Associates needed for `t` technicians: one
technician (n.º 1 d): 15 associates); on the second, one per 20; from the third, one per 25. -/
def mgmtMembersNeeded (t : Nat) : Nat :=
  if t ≤ 1 then 15 else if t = 2 then 40 else 25 * t

/-- Source: Portaria 195/1998 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Management service: recognised, supports
bookkeeping, at least one full-time qualified technician, members within the ratio, ten-year commitment, data
access. -/
def mgmtServiceOk (recognised supports dataAccess tenYears : Bool) (technicians members : Nat)
    (firstQualified othersQualified : Bool) : Bool :=
  recognised && supports && dataAccess && tenYears && decide (technicians ≥ 1) &&
  decide (members ≥ mgmtMembersNeeded technicians) && firstQualified && (technicians ≤ 1 || othersQualified)

/-- Qualifications of art. 36 n.º 3. -/
inductive Qual | agrarianMgmt | agrarianPlusTraining | accountingBach | economicsMgmt | informatics | none

/-- Source: Portaria 195/1998 [anexo] art. 36 n.º 3 (vigor 1900-01-01). First technician: a) i) or ii); further
technicians: also accounting, economics/management or informatics degrees. -/
def qualifiedTech (first : Bool) : Qual → Bool
  | .agrarianMgmt | .agrarianPlusTraining => true
  | .accountingBach | .economicsMgmt | .informatics => !first
  | .none => false

/-- Source: Portaria 195/1998 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Replacement service: recognised,
replacement commitment, at least one full-time technician with capacidade profissional bastante (art. 2 n.º 2),
at least 10 associates and one technician per 10 (n.º 2), ten-year commitment, statutory minimum use, information
duty. -/
def replServiceOk (recognised commits statutesMinUse informs tenYears techQualified : Bool)
    (technicians members : Nat) : Bool :=
  recognised && commits && statutesMinUse && informs && tenYears && techQualified &&
  decide (technicians ≥ 1) && decide (members ≥ 10) && decide (members ≥ 10 * technicians)

/-- Source: Portaria 195/1998 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Extension to more technicians may be asked
within three years after recognition. -/
def extensionTimely (recognition request : Date) : Bool :=
  decide (request.key ≤ (Law.Prazos.addMonths recognition 36).key)

/-! ## Article 44 — collective investments in regiões desfavorecidas -/

/-- Source: Portaria 195/1998 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Investment items of n.º 2 a)-f), n.º 4 a)-e)
and n.º 5 of art. 42 (read from the DB). -/
inductive Art42Item
  | n2 (al : Fin 6)   -- a)=0 … f)=5
  | n4 (al : Fin 5)   -- a)=0 … e)=4
  | n5
  deriving DecidableEq

/-- Source: Portaria 195/1998 [anexo] art. 44 (vigor 1900-01-01). Grant of 75 % for art. 42 n.º 2 a)-e), n.º 4 a)-c)
and n.º 5; 50 % for n.º 2 f) and n.º 4 d)-e). -/
def art44Rate : Art42Item → Rate
  | .n2 i => if i.val ≤ 4 then 75000 else 50000
  | .n4 i => if i.val ≤ 2 then 75000 else 50000
  | .n5 => 75000

/-! ## Theorems -/

/-- Art. 10 n.º 6: with three or more explorações the 200-cow cap binds. -/
theorem dairyCap_associated (n : Nat) (h : 3 ≤ n) : dairyCapAssociated n = 200 := by
  unfold dairyCapAssociated dairyCapPerFarm; omega

/-- Art. 5 n.º 3-4: the density test is not monotone in herd size: 15 CN on 5 ha passes, 16 CN fails. -/
theorem beef_density_cliff :
    beefOk false 15000 50000 1 1 = true ∧ beefOk false 16000 50000 1 1 = false := by decide

/-- Art. 31: the formula never exceeds the 18 100 ECU of n.º 2 and reaches it only with A = B = 100 %. -/
theorem art31_cap_le_18100 (t : GroupType) (m : Nat) : art31Max t m ≤ ecu 18100 := by
  cases t <;> simp only [art31Max, coefA, coefB, ecu] <;> split <;> (try split) <;> decide

theorem art31_cap_eq_iff (t : GroupType) (m : Nat) :
    art31Max t m = ecu 18100 ↔ (t ≠ .other ∧ 10 < m) := by
  cases t <;> simp only [art31Max, coefA, coefB, ecu] <;> by_cases h1 : m ≤ 4 <;> by_cases h2 : m ≤ 10 <;>
    simp [h1, h2] <;> omega

/-- Art. 32: the instalments add up to 100 %. -/
theorem art32_sum : art32Shares.foldl (· + ·) 0 = 100000 := by decide

theorem sumShares_ge (l : List Rate) (h : ∀ x ∈ l, x ≥ 10000) : 10000 * (l.length : Int) ≤ sumShares l := by
  induction l with
  | nil => simp [sumShares]
  | cons x t ih =>
    have hx : (x : Int) ≥ 10000 := h x (by simp)
    have ht := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    simp only [List.length_cons, sumShares]; push_cast; unfold Rate at *; omega

/-- Art. 10 n.º 1 c): since every associate holds at least 10 % of the capital, an exploração associada has at
most 10 associates. -/
theorem art10_members_le_10 (e a n : Bool) (shares : List Rate) (atp : Nat)
    (h : associationOk e shares atp a n = true) : shares.length ≤ 10 := by
  simp only [associationOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  have hs := sumShares_ge shares h.2
  have := h.1.2
  omega

/-- Art. 19 n.º 1-2: at 45 000 ECU a first plan gets the art. 7 grant; one ECU cent more and only the art. 18
interest subsidy remains. -/
theorem nationalAid_cliff_45000 (lfa : Bool) :
    art19Aid true true lfa (ecu 45000) 0 = .grant (art7Aid lfa (ecu 45000) 0) ∧
    art19Aid true true lfa (ecu 45000 + 1) 0 = .interestSubsidy (ecu 45000 + 1) := by
  cases lfa <;> decide

/-- Art. 19 n.º 1: a later plan up to 45 000 ECU of an exploração not above one UHT gets no aid. -/
theorem later_small_plan_no_aid (lfa : Bool) (land working : EcuCents) (h : land + working ≤ ecu 45000) :
    art19Aid true false lfa land working = .none := by
  simp [art19Aid, h]

/-- Art. 17 n.º 1 / art. 19 n.º 1: every exploração falls under exactly one of the two regimes (exactly one UHT is
under art. 19). -/
theorem art17_art19_partition (hours : Nat) : aboveOneUht hours = !(decide (hours ≤ uhtHours)) := by
  unfold aboveOneUht; by_cases h : hours ≤ uhtHours <;> simp [h] <;> omega

/-- Art. 6 / art. 15: for a one-UHT exploração (1920 h) the art. 6 ceiling is 90 000 ECU, while art. 15 only aids
the slice from 180 000 ECU: an investment of 180 000 ECU has 90 000 ECU aided by neither. -/
theorem art15_gap_per_uht :
    art6Ceiling 1920 = ecu 90000 ∧ (art15Slices (ecu 180000)).1 = 0 ∧ (art15Slices (ecu 180000)).2 = 0 := by
  decide

/-- Art. 6: the per-exploração ceiling binds from two UHT (3840 h) on. -/
theorem art6_ceiling_flat (hours : Nat) (h : 3840 ≤ hours) : art6Ceiling hours = ecu 180000 := by
  unfold art6Ceiling ecu uhtHours
  have : (18000000 : Int) ≤ 9000000 * (hours : Int) / 1920 := by
    apply Int.le_ediv_of_mul_le (by decide); push_cast; omega
  show min (90000 * 100 * (hours : Int) / 1920) (180000 * 100) = 180000 * 100
  exact Int.min_eq_right this

/-- Art. 44: the 75 % / 50 % split covers every art. 42 item; 50 % exactly for n.º 2 f) and n.º 4 d), e). -/
theorem art44_half_items (x : Art42Item) :
    art44Rate x = 50000 ↔ (x = .n2 5 ∨ x = .n4 3 ∨ x = .n4 4) := by
  cases x with
  | n2 i => revert i; decide
  | n4 i => revert i; decide
  | n5 => decide

/-- Art. 7: aid is monotone in each component. -/
theorem art7Aid_mono (lfa : Bool) (l l' w w' : EcuCents) (hl : l ≤ l') (hw : w ≤ w') :
    art7Aid lfa l w ≤ art7Aid lfa l' w' := by
  unfold EcuCents at *
  cases lfa <;> simp [art7Aid, art7Rates] <;> omega

end Law.Acts.Portaria_195_1998.P013
