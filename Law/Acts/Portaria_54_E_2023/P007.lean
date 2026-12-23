import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-E/2023 (PEPAC agri-environmental interventions: eco-regimes), part 7

## Articles formalized
[decreto] 7 (annual commitment, 1 Jan - 31 Dec of the application year),
24 (pasture management eligibility: >= 1 ha of permanent pasture, PGPF less than three years old by a SAAF technician),
25 (pasture commitments; stocking density 0,200 - 1,500 CN/ha, 0,100 CN/ha minimum under epizootic or severe/extreme
drought; direct sowing on reseeding; optional 10 % reserve not grazed 1 Mar - 30 Jun),
27 (pasture support: anexo VIII amount, +15 % for technical assistance capped at 1 750 €, +10 % for the optional
commitment), 31 (organic fertilization commitments; organic N > 25 % of total N), 33 (112,50 €/ha, +10 % if organic
N > 50 %), 36 (beef / dairy herd eligibility), 39 (per-CN bands 25 / 15 / 5 €/CN, +15 % capped at 1 750 €),
44 n.º 3 (CN of intensive pig farms = average of sows and pigs > 3 months over the year's declarations),
45 (animal welfare / antimicrobials per-CN bands; second dairy tier conditional on the first),
48 (biodiversity: basic income support applicant; ESIAE >= 4 % of the area; payment rights in 2023-2025),
51 (44,80 €/ha), 52 (additional force majeure cases), 55 (reductions: animals n.º 2-3, areas n.º 2 b), 5, 8),
57 (transitional deadlines n.º 2, 4, 6, 7, 8, 9, 10, 12, 15).
Triaged: none.

## Modelling choices and readings
* Money in cents; rates in milli-percent; areas in m² (1 ha = 10 000 m²); livestock units in milli-CN.
  Per-CN and per-ha products are kept exact in units of 1/1000 cent (CN) or 1/10000 cent (ha) and floored only at the
  end (the text does not round).
* Art. 39 and 45 "modulados por escalões": two readings are modelled. The marginal reading (each band's rate applies to
  the CN inside the band) is the main one; the whole-band reading (the band of the total herd fixes one rate for all
  CN) is non-monotone at 40 CN (`apoio39_faixaInteira_cliff`, `bemEstar45_faixaInteira_cliff`). The text does not
  say which; this is a note, not a finding.
* Art. 27 n.º 2 and n.º 3 majorations are both computed on the base (anexo VIII) amount and added. The anexo VIII
  table is "ver documento original" in the DB, so the base amount is an input.
* Art. 39 n.º 3 / 27 n.º 2 cap of 1 750 € binds from a base above 11 666,67 € (`maj15_cap_binds`).
* Art. 25 n.º 5 "reservar 10 %" is read as at least 10 % of the pasture area under commitment.
* Art. 24 n.º 1 b) "elaborado há menos de três anos" is measured to a reference date (the application) given as input.
* Art. 36 n.º 2 c) iii) "parido nos últimos 16 meses": the calving is on or after the
  corresponding day 16 months before the reference date (`mesesAntes`), and not after that date.
* Art. 44 n.º 3 average: floored to a whole animal (the text does not round); conversion to CN is outside the article.
* Art. 48 n.º 2: the ESIAE coefficients of anexo XIV are "ver documento original"; they are inputs, in milli-units.
* Art. 55 n.º 5: c) is applied first (it redefines the determined area), then n.º 8, then a)/b). The 50 % of b) and
  of n.º 2 b) is read on the determined area, as in a). When the difference is neither > 3 % nor > 2 ha, the aid is
  on the determined area (text silent).
* Judgement facts (SAAF technician, plan compliance, sanitary status, recognised drought) are `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Notes (not findings)
* Art. 51 n.º 1 cites "as ocupações culturais previstas nas subalíneas da alínea b) do n.º 1 do artigo 48.º", and
  those subalíneas i) and ii) are revoked; n.º 2 itself names the occupations, so nothing changes. Art. 57 n.º 13
  (2024 only) also refers to the revoked subalínea i).
* Art. 31 n.º 2 cites "e)" for "os elementos que devem contar do registo das atividades", which belong to d); harmless.
* Art. 25 n.º 2 uses "período de retenção" where the rest of the article says "período do compromisso".
* Art. 55 n.º 2 b) (a surface rule) sits among the exceptions for animal identification; it adds a sanction on top of
  n.º 5 b) for the same > 50 % case, so the two are consistent (`reducao55_b_consistent`).
* Art. 55 n.º 3 and n.º 5 have the usual penalty cliffs (20 %/30 % for animals; 50 % for areas).
* Art. 55 n.º 5 c) can pay on the candidate area where a) would penalise (small parcels with differences > 3 % but
  <= 0,1 ha and <= 20 %): `tolerancia55c_overrides_a`.
* Art. 7 / 52 / 57 carry vigor 1900-01-01 or 2026-01-01 in the DB; the 1900 date is a DB artefact.

## Findings
None.

## Left out
Art. 25 n.º 1 a)-c) and 31 n.º 1 a), b), d), e) (conduct duties; modelled as `Bool` inputs), art. 24 n.º 2 and
31 n.º 2 (GPP technical guidance), art. 44 n.º 1-2 (form of the payment), art. 55 n.º 1, 6, 7, 9 (references to the EU
regulation and another diploma), art. 57 n.º 1, 3, 5, 11, 13, 14 (rules on articles outside this batch or revoked).
-/

namespace Law.Acts.Portaria_54_E_2023.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Units and helpers -/

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-- Lexicographic date order helper. -/
def dle (a b : Date) : Bool := decide (a.key ≤ b.key)

/-! ## Art. 7 — annual commitment -/

/-- Source: Portaria 54-E/2023 [decreto] art. 7 (vigor 1900-01-01). Commitment start: 1 January of the application year. -/
def commitmentStart (year : Nat) : Date := ⟨year, 1, 1⟩
/-- Source: Portaria 54-E/2023 [decreto] art. 7 (vigor 1900-01-01). Commitment end: 31 December of the application year. -/
def commitmentEnd (year : Nat) : Date := ⟨year, 12, 31⟩
/-- Source: Portaria 54-E/2023 [decreto] art. 7 (vigor 1900-01-01). A date falls inside the annual commitment of `year`. -/
def inCommitment (year : Nat) (t : Date) : Bool :=
  dle (commitmentStart year) t && dle t (commitmentEnd year)

theorem inCommitment_iff_year (year : Nat) (t : Date) (hv : t.valid = true) :
    inCommitment year t = true ↔ t.y = year := by
  obtain ⟨y, m, d⟩ := t
  have hdm : Date.daysInMonth y m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp only [inCommitment, dle, commitmentStart, commitmentEnd, Date.valid, Date.key,
    Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 24 — eligibility for pasture management -/

/-- Inputs of art. 24 n.º 1. -/
structure Elig24 where
  /-- Area of permanent pasture without shrub predominance applied for (m²). -/
  pastureArea : Nat
  /-- The applicant holds a PGPF with the anexo VII minimum content. -/
  hasPGPF : Bool
  /-- Date the PGPF was drawn up. -/
  pgpfDate : Date
  /-- Drawn up by a SAAF technician. -/
  bySAAF : Bool

/-- Source: Portaria 54-E/2023 [decreto] art. 24 n.º 1 b) (vigor 1900-01-01). Plan drawn up less than three years before `ref`. -/
def lessThanThreeYears (plan ref : Date) : Bool :=
  dle plan ref && decide (ref.key < (Date.mk (plan.y + 3) plan.m plan.d).key)

/-- Source: Portaria 54-E/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Eligibility: >= 1 ha of permanent pasture and a PGPF
less than three years old by a SAAF technician, at reference date `ref`. -/
def eligible24 (e : Elig24) (ref : Date) : Bool :=
  decide (e.pastureArea ≥ 10000) && e.hasPGPF && e.bySAAF && lessThanThreeYears e.pgpfDate ref

/-! ## Art. 25 — commitments of the pasture management beneficiaries -/

/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 2 (vigor 2026-01-01). Minimum stocking density, milli-CN per ha. -/
def minDensityNormal : Nat := 200
/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 2 (vigor 2026-01-01). Maximum stocking density, milli-CN per ha. -/
def maxDensity : Nat := 1500
/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 3 (vigor 2026-01-01). Minimum under recognised epizootic or extreme/severe drought. -/
def minDensityCrisis : Nat := 100

/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 2-3 (vigor 2026-01-01). Stocking density within bounds:
`cn` milli-CN on `forage` m²; the minimum drops to 0,100 CN/ha when `crisis` (epizootic or severe/extreme drought recognised). -/
def densityOk (cn : Nat) (forage : Nat) (crisis : Bool) : Bool :=
  let minD := if crisis then minDensityCrisis else minDensityNormal
  decide (cn * 10000 ≥ minD * forage) && decide (cn * 10000 ≤ maxDensity * forage)

/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 5 (vigor 2026-01-01). Window in which the reserved area is not grazed. -/
def nestingWindow (year : Nat) (t : Date) : Bool := dle ⟨year, 3, 1⟩ t && dle t ⟨year, 6, 30⟩

/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 5 (vigor 2026-01-01). Optional commitment kept: at least 10 % of the
pasture under commitment reserved, and no grazing of it on any day of the 1 Mar - 30 Jun window. -/
def optionalReserveOk (pasture reserved : Nat) (grazedOn : Date → Bool) (year : Nat) : Bool :=
  decide (reserved * 10 ≥ pasture) &&
  ((List.range 366).all fun k =>
    let t := Date.addDays ⟨year, 3, 1⟩ k
    !(nestingWindow year t) || !(grazedOn t))

/-- Inputs of art. 25. -/
structure Commit25 where
  keepsManagement : Bool   -- n.º 1 a)
  followsPGPF : Bool       -- n.º 1 b)
  keepsRecords : Bool      -- n.º 1 c)
  sharesData : Bool        -- n.º 1 d)
  holdsDataElectronic : Bool
  cn : Nat
  forage : Nat
  crisis : Bool            -- n.º 3
  reseeded : Bool
  directSowing : Bool      -- n.º 4

/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 4 (vigor 2026-01-01). In 2023-2025 the data-sharing commitment
(art. 25 n.º 1 d), art. 31 n.º 1 f)) is met by holding the data in electronic format. -/
def dataSharingOk (year : Nat) (shares holdsElectronic : Bool) : Bool :=
  shares || (decide (2023 ≤ year ∧ year ≤ 2025) && holdsElectronic)

/-- Source: Portaria 54-E/2023 [decreto] art. 25 n.º 1-4 (vigor 2026-01-01). Mandatory commitments of the pasture beneficiary. -/
def commitments25Ok (c : Commit25) (year : Nat) : Bool :=
  c.keepsManagement && c.followsPGPF && c.keepsRecords &&
  dataSharingOk year c.sharesData c.holdsDataElectronic &&
  densityOk c.cn c.forage c.crisis && (!c.reseeded || c.directSowing)

/-- The crisis rule only relaxes the minimum: compliance in normal times implies compliance in a crisis. -/
theorem density_crisis_relaxes (cn : Nat) (forage : Nat) :
    densityOk cn forage false = true → densityOk cn forage true = true := by
  simp [densityOk, minDensityNormal, minDensityCrisis, maxDensity]
  omega

/-! ## Art. 27 — pasture support amounts -/

/-- Source: Portaria 54-E/2023 [decreto] art. 27 n.º 2 (vigor 2024-12-31). Technical assistance majoration rate. -/
def maj27TaRate : Rate := 15000
/-- Source: Portaria 54-E/2023 [decreto] art. 27 n.º 2 (vigor 2024-12-31). Cap of that majoration (1 750 €). -/
def maj27Cap : Cents := 175000
/-- Source: Portaria 54-E/2023 [decreto] art. 27 n.º 3 (vigor 2024-12-31). Optional-commitment majoration rate. -/
def maj27OptRate : Rate := 10000

/-- 15 % majoration capped at 1 750 € (shared shape of art. 27 n.º 2 and art. 39 n.º 3). -/
def maj15Capped (base : Cents) : Cents := min (pct base 15000) 175000

/-- Source: Portaria 54-E/2023 [decreto] art. 27 n.º 1-3 (vigor 2024-12-31). Pasture support: `base` is the anexo VIII amount
(input); +15 % (cap 1 750 €) with a technical assistance contract; +10 % with the art. 25 n.º 5 optional commitment. -/
def apoio27 (base : Cents) (techAssist optional : Bool) : Cents :=
  base + (if techAssist then min (pct base maj27TaRate) maj27Cap else 0)
       + (if optional then pct base maj27OptRate else 0)

/-- The 1 750 € cap binds exactly when the base exceeds 11 666,67 €. -/
theorem maj15_cap_binds (base : Cents) (h : 0 ≤ base) :
    maj15Capped base = 175000 ↔ base ≥ 1166667 := by
  unfold maj15Capped pct
  simp only [Cents, Rate] at *
  omega

/-! ## Art. 31 and 33 — organic fertilization -/

/-- Source: Portaria 54-E/2023 [decreto] art. 31 n.º 1 c) (vigor 2024-12-31). Organic N strictly above 25 % of total N
recorded in the field book. -/
def organicShareOk31 (organicN totalN : Nat) : Bool := decide (organicN * 100 > 25 * totalN)

/-- Inputs of art. 31 n.º 1. -/
structure Commit31 where
  keepsManagement : Bool     -- a)
  organicFromListedSource : Bool  -- b) effluents from the listed licensed units, or agricultural bio-waste
  organicN : Nat
  totalN : Nat
  keepsRecords : Bool        -- d)
  applicationConditionsOk : Bool  -- e) Portaria 259/2012 art. 10 n.º 19-23
  sharesData : Bool          -- f)
  holdsDataElectronic : Bool

/-- Source: Portaria 54-E/2023 [decreto] art. 31 n.º 1 (vigor 2024-12-31). Commitments of the organic fertilization beneficiary. -/
def commitments31Ok (c : Commit31) (year : Nat) : Bool :=
  c.keepsManagement && c.organicFromListedSource && organicShareOk31 c.organicN c.totalN &&
  c.keepsRecords && c.applicationConditionsOk && dataSharingOk year c.sharesData c.holdsDataElectronic

/-- Source: Portaria 54-E/2023 [decreto] art. 33 n.º 1 (vigor 2026-01-01). Indicative amount: 112,50 € per ha. -/
def apoio33PerHa : Cents := 11250
/-- Source: Portaria 54-E/2023 [decreto] art. 33 n.º 3 (vigor 2026-01-01). +10 % if organic N exceeds 50 % of total N. -/
def maj33 (organicN totalN : Nat) : Bool := decide (organicN * 100 > 50 * totalN)

/-- Source: Portaria 54-E/2023 [decreto] art. 33 n.º 1, 3 (vigor 2026-01-01). Support for `area` m², floored to the cent. -/
def apoio33 (area : Nat) (organicN totalN : Nat) : Cents :=
  let perHa : Int := if maj33 organicN totalN then apoio33PerHa * 110 / 100 else apoio33PerHa
  (area : Int) * perHa / 10000

/-- Every farm entitled to the 33 n.º 3 majoration meets the 31 n.º 1 c) commitment, so it is never paid on a farm
that breaks c) through its organic share. -/
theorem maj33_implies_31c (o t : Nat) : maj33 o t = true → organicShareOk31 o t = true := by
  simp only [maj33, organicShareOk31, decide_eq_true_eq]; omega

/-! ## Art. 36 — eligibility of beef and dairy herds -/

/-- An animal as seen by art. 36. -/
structure Animal where
  inSNIRA : Bool
  retentionOk : Bool
  beefBreedOrCross : Bool     -- meat breed or cross with one
  inMeatHerd : Bool
  inAnexoX : Bool             -- pure breed listed in anexo X
  crossOfAnexoX : Bool        -- cross of anexo X breeds
  lastCalving : Option Date

/-- Source: Portaria 54-E/2023 [decreto] art. 36 n.º 1 c) (vigor 1900-01-01). Eligible beef animal. -/
def eligibleBeef (a : Animal) : Bool :=
  a.inSNIRA && a.retentionOk && a.beefBreedOrCross && a.inMeatHerd && !a.inAnexoX

/-- Source: Portaria 54-E/2023 [decreto] art. 36 n.º 2 c) (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. Eligible dairy cow at reference date `ref`
(calved in the last 16 months). -/
def eligibleDairy (a : Animal) (ref : Date) : Bool :=
  a.inSNIRA && (a.inAnexoX || a.crossOfAnexoX) &&
  match a.lastCalving with
  | some c => dle (mesesAntes ref 16) c && dle c ref
  | none => false

/-- Reference date of 30 June 2026: a calving on 28 February 2025 counts, one on the 27th does not.
-/
example :
    let vaca := fun d : Date => Animal.mk true true false false true false (some d)
    eligibleDairy (vaca ⟨2025, 2, 28⟩) ⟨2026, 6, 30⟩ = true ∧
    eligibleDairy (vaca ⟨2025, 2, 27⟩) ⟨2026, 6, 30⟩ = false := by decide

/-- Herd-level inputs of art. 36. -/
structure Herd36 where
  indemne : Bool
  feedingPlanValidated : Bool    -- n.º 1 b)
  allMilkRecorded : Bool         -- n.º 2 b) milk recording with somatic cells and MUN
  milkDeliveries : Bool          -- n.º 2 d)

/-- Source: Portaria 54-E/2023 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Beef holding eligibility. -/
def eligible36Beef (h : Herd36) (animals : List Animal) : Bool :=
  h.indemne && h.feedingPlanValidated && animals.any eligibleBeef

/-- Source: Portaria 54-E/2023 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Dairy holding eligibility. -/
def eligible36Dairy (h : Herd36) (animals : List Animal) (ref : Date) : Bool :=
  h.indemne && h.allMilkRecorded && h.milkDeliveries && animals.any (eligibleDairy · ref)

/-- An anexo X pure-breed animal is never an eligible beef animal. -/
theorem anexoX_not_beef (a : Animal) (h : a.inAnexoX = true) : eligibleBeef a = false := by
  simp [eligibleBeef, h]

/-! ## Art. 39 — per-CN support by bands -/

/-- Source: Portaria 54-E/2023 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Marginal reading: 25 €/CN up to 40 CN,
15 €/CN from 40 to 100 CN, 5 €/CN above 100 CN; in 1/1000 cent. -/
def apoio39Exact (cn : Nat) : Nat :=
  min cn 40000 * 2500 + (min cn 100000 - 40000) * 1500 + (cn - 100000) * 500

/-- Source: Portaria 54-E/2023 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Whole-band reading (the band of the herd
fixes a single rate); in 1/1000 cent. -/
def apoio39FaixaInteira (cn : Nat) : Nat :=
  if cn ≤ 40000 then cn * 2500 else if cn ≤ 100000 then cn * 1500 else cn * 500

/-- Source: Portaria 54-E/2023 [decreto] art. 39 n.º 1, 3 (vigor 1900-01-01). Total support in cents (marginal reading), with
the +15 % technical assistance majoration capped at 1 750 €. -/
def apoio39 (cn : Nat) (techAssist : Bool) : Cents :=
  let base : Cents := (apoio39Exact cn / 1000 : Nat)
  base + (if techAssist then maj15Capped base else 0)

theorem apoio39_monotone (a b : Nat) (h : a ≤ b) : apoio39Exact a ≤ apoio39Exact b := by
  unfold apoio39Exact
  omega

/-- The two readings agree up to 40 CN. -/
theorem apoio39_readings_agree (cn : Nat) (h : cn ≤ 40000) :
    apoio39Exact cn = apoio39FaixaInteira cn := by
  unfold apoio39Exact apoio39FaixaInteira
  rw [if_pos h]
  omega

/-- Under the whole-band reading one more CN past 40 cuts support from 1 000 € to 615 €. -/
theorem apoio39_faixaInteira_cliff :
    apoio39FaixaInteira 40000 / 1000 = 100000 ∧ apoio39FaixaInteira 41000 / 1000 = 61500 ∧
    apoio39Exact 41000 / 1000 = 101500 := by decide

/-! ## Art. 44 n.º 3 — CN of intensive pig farms -/

/-- Source: Portaria 54-E/2023 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Average number of breeding sows plus pigs over
three months across the stock declarations of the commitment year (each entry = sows + pigs > 3 months); floored. -/
def pigAverage (declarations : List Nat) : Nat :=
  if declarations.length = 0 then 0 else declarations.foldl (· + ·) 0 / declarations.length

/-! ## Art. 45 — animal welfare and antimicrobials -/

inductive Tipologia45 where
  | bemEstar
  | antimicrobianosSuinosOuEscalao1
  | antimicrobianosEscalao2
  deriving DecidableEq, Repr

/-- Source: Portaria 54-E/2023 [decreto] art. 45 n.º 1-2 (vigor 1900-01-01). Unit amounts (cents per CN) up to and above 40 CN. -/
def rates45 : Tipologia45 → Nat × Nat
  | .bemEstar => (2500, 2000)
  | .antimicrobianosSuinosOuEscalao1 => (2500, 2200)
  | .antimicrobianosEscalao2 => (3000, 2700)

/-- Source: Portaria 54-E/2023 [decreto] art. 45 n.º 1-3 (vigor 1900-01-01). Support in 1/1000 cent, marginal reading;
the second dairy tier is paid only when the first tier's commitments are met (n.º 3). -/
def apoio45Exact (t : Tipologia45) (cn : Nat) (tier1Met : Bool) : Nat :=
  if t = .antimicrobianosEscalao2 ∧ tier1Met = false then 0 else
  let (lo, hi) := rates45 t
  min cn 40000 * lo + (cn - 40000) * hi

/-- Source: Portaria 54-E/2023 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Whole-band reading for the welfare typology. -/
def bemEstar45FaixaInteira (cn : Nat) : Nat := if cn ≤ 40000 then cn * 2500 else cn * 2000

theorem bemEstar45_faixaInteira_cliff :
    bemEstar45FaixaInteira 40000 / 1000 = 100000 ∧ bemEstar45FaixaInteira 41000 / 1000 = 82000 := by decide

/-- The second tier pays at least as much per CN as the first (when payable). -/
theorem escalao2_ge_escalao1 (cn : Nat) :
    apoio45Exact .antimicrobianosSuinosOuEscalao1 cn true ≤ apoio45Exact .antimicrobianosEscalao2 cn true := by
  simp only [apoio45Exact, rates45]
  simp
  omega

/-! ## Art. 48 and 51 — biodiversity practices -/

/-- An element of ecological interest: quantity (m², m, or count) and its anexo XIV ESIAE coefficient ×1000 (input). -/
structure Element48 where
  quantity : Nat
  esiaeMilli : Nat
  locatedInOrAdjacent : Bool

/-- Source: Portaria 54-E/2023 [decreto] art. 48 n.º 2 (vigor 2024-12-31). Equivalent surface (m² ×1000): quantity × ESIAE,
counting only elements in or adjacent to eligible subparcels (n.º 1 b)). -/
def esiaeTotalMilli (els : List Element48) : Nat :=
  (els.filter (·.locatedInOrAdjacent)).foldl (fun s e => s + e.quantity * e.esiaeMilli) 0

/-- Source: Portaria 54-E/2023 [decreto] art. 48 n.º 1, 3 (vigor 2024-12-31). Eligibility: applies for basic income support,
ESIAE >= 4 % of the arable / permanent crop / permanent pasture area, and in 2023-2025 activates payment rights. -/
def eligible48 (appliesBIS : Bool) (els : List Element48) (area : Nat) (year : Nat)
    (activatesRights : Bool) : Bool :=
  appliesBIS && decide (esiaeTotalMilli els ≥ 40 * area) &&
  (!(decide (2023 ≤ year ∧ year ≤ 2025)) || activatesRights)

/-- Source: Portaria 54-E/2023 [decreto] art. 51 n.º 2 (vigor 2024-12-31). 44,80 € per eligible ha, floored to the cent. -/
def apoio51 (area : Nat) : Cents := (area * 4480 / 10000 : Nat)

/-! ## Art. 52 — additional force majeure cases -/

structure FM52 where
  incapacityMonths : Nat
  incapacityVerified : Bool
  expropriatedWholeOrImportant : Bool
  expropriationForeseeableAtApplication : Bool
  landConsolidation : Bool

/-- Source: Portaria 54-E/2023 [decreto] art. 52 (vigor 1900-01-01). Situation that may be recognised as force majeure. -/
def forceMajeure52 (s : FM52) : Bool :=
  (s.incapacityVerified && decide (s.incapacityMonths > 6)) ||
  (s.expropriatedWholeOrImportant && !s.expropriationForeseeableAtApplication) ||
  s.landConsolidation

/-! ## Art. 55 — reductions and exclusions -/

/-- Source: Portaria 54-E/2023 [decreto] art. 55 n.º 2 a) (vigor 2026-01-01). An animal counts as determined if correctly
identified, or if it lost one means of identification but is identified by the other elements. -/
def animalDetermined (correctlyIdentified lostOneMean identifiedByRest : Bool) : Bool :=
  correctlyIdentified || (lostOneMean && identifiedByRest)

/-- Source: Portaria 54-E/2023 [decreto] art. 55 n.º 3 (vigor 2026-01-01). Animals on which aid is computed. -/
def animalsPaid (declared determined : Nat) : Nat :=
  if declared ≤ determined then determined
  else
    let diff := declared - determined
    if diff * 100 ≤ 20 * determined then determined - diff
    else if diff * 100 ≤ 30 * determined then determined - 2 * diff
    else 0

theorem animalsPaid_le (declared determined : Nat) : animalsPaid declared determined ≤ determined := by
  unfold animalsPaid
  split
  · omega
  · simp only
    split
    · omega
    · split <;> omega

/-- Source: Portaria 54-E/2023 [decreto] art. 55 n.º 5 c) (vigor 2026-01-01). Tolerance: difference <= 0,1 ha and <= 20 % of
the candidate area means the determined area equals the candidate. -/
def tolerated55c (cand det : Nat) : Bool :=
  decide (det < cand) && decide (cand - det ≤ 1000) && decide ((cand - det) * 100 ≤ 20 * cand)

/-- Source: Portaria 54-E/2023 [decreto] art. 55 n.º 5, 8 (vigor 2026-01-01). Area (m², floored) on which aid is computed. -/
def areaPaid (cand det : Nat) : Nat :=
  if tolerated55c cand det then cand
  else if cand ≤ det then cand                       -- n.º 8
  else
    let diff := cand - det
    if diff * 100 > 50 * det then 0                  -- n.º 5 b)
    else if diff * 100 > 3 * det ∨ diff > 20000 then (2 * det - 3 * diff) / 2   -- n.º 5 a)
    else det

/-- Source: Portaria 54-E/2023 [decreto] art. 55 n.º 2 b) (vigor 2026-01-01). Surface difference above 50 %: no support and
a sanction on the difference (area, m², valued at the unit amount elsewhere). -/
def sanction55b (cand det : Nat) : Nat :=
  if cand > det ∧ (cand - det) * 100 > 50 * det then cand - det else 0

/-- n.º 2 b) and n.º 5 b) agree: whenever the sanction of n.º 2 b) applies, n.º 5 refuses the support. -/
theorem reducao55_b_consistent (cand det : Nat) (h : sanction55b cand det > 0) : areaPaid cand det = 0 := by
  unfold sanction55b at h
  unfold areaPaid tolerated55c
  split at h
  · rename_i hc
    have h1 : ¬ ((decide (det < cand) && decide (cand - det ≤ 1000) &&
        decide ((cand - det) * 100 ≤ 20 * cand)) = true) := by
      simp only [Bool.and_eq_true, decide_eq_true_eq]; omega
    rw [if_neg h1, if_neg (by omega)]
    simp only
    rw [if_pos (by omega)]
  · omega

/-- The paid area never exceeds the candidate area. -/
theorem areaPaid_le_cand (cand det : Nat) : areaPaid cand det ≤ cand := by
  unfold areaPaid
  split
  · omega
  · split
    · omega
    · simp only
      split
      · omega
      · split <;> omega

/-- n.º 5 c) overrides a): 1 ha determined, 1,08 ha candidate (8 % > 3 %, but 0,08 ha <= 0,1 ha) is paid on 1,08 ha. -/
theorem tolerancia55c_overrides_a : areaPaid 10800 10000 = 10800 := by decide

/-! ## Art. 57 — transitional deadlines -/

/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 2, 6, 7, 10 (vigor 2026-01-01). 2023 deadline (9 October) for the PGPF
(art. 24 n.º 1 b)), the technical-assistance contracts (art. 27 n.º 2, 39 n.º 3), the feeding plan (art. 36 n.º 1 b))
and the start of verification of the criteria listed in n.º 2. -/
def deadline2023 : Date := ⟨2023, 10, 9⟩

/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 8 (vigor 2026-01-01). PU 2023 fertilization plan to the DRAP by 30 Sep. -/
def fertPlanDeadline2023 : Date := ⟨2023, 9, 30⟩
/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 9 (vigor 2026-01-01). PU 2023 DRAP lists of approved plans to IFAP by 31 Oct. -/
def approvedListDeadline2023 : Date := ⟨2023, 10, 31⟩
/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 15 (vigor 2026-01-01). PU 2025 lists of approved fertilization plans to IFAP by 15 July. -/
def approvedListDeadline2025 : Date := ⟨2025, 7, 15⟩

/-- Source: Portaria 54-E/2023 [decreto] art. 57 n.º 6, 10, 12 (vigor 2026-01-01). Whether a plan (PGPF of art. 24 or feeding
plan of art. 36) delivered/validated on `d` counts for the PU of `year`: in 2023 until 9 Oct; otherwise (2024 validation
by n.º 12, and the ordinary rule of holding it when applying) by the PU submission deadline `puDeadline` (input). -/
def planInTime (year : Nat) (d puDeadline : Date) : Bool :=
  if year = 2023 then dle d deadline2023 else dle d puDeadline

/-- All 2023 transitional dates fall inside the 2023 annual commitment of art. 7. -/
theorem deadlines2023_in_commitment :
    inCommitment 2023 deadline2023 = true ∧ inCommitment 2023 fertPlanDeadline2023 = true ∧
    inCommitment 2023 approvedListDeadline2023 = true := by decide

/-- The PU 2023 fertilization plan is due before the plans list (n.º 8 before n.º 9). -/
theorem fertPlan_before_list : fertPlanDeadline2023 < approvedListDeadline2023 := by decide

end Law.Acts.Portaria_54_E_2023.P007
