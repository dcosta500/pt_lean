import Law.Common

/-!
# Portaria 232-A/2008, Regulamento (anexo): supports for forest, agri-environmental and baldio areas, 39 to 56 (part 3)

## Articles formalized
39, 41 (forest supports of subsecção II of secção IV: eligibility, amounts);
43, 44, 45 (agri-environmental supports "Ajuda à conservação da estrutura ecológica de base", "rotação de sequeiro
cereal - pousio", "pastagens permanentes com alto valor natural", "socalcos": eligibility, commitments, amounts);
46, 47, 48 (forest supports of subsecção II of secção V: eligibility, commitments, amounts);
49, 50, 51 ("Gestão do pastoreio em áreas de baldio": eligibility, commitments, amounts and the 20 % bonus);
52, 53, 54 (forest supports in baldios: eligibility, commitments, amounts);
56 (eligibility of the second agri-environmental subsecção).

## Units
* Nat is a `Nat` of **centihectares** (0,01 ha; `ha 5 = 500`), which makes every threshold of the text (0,10 ha,
  0,50 ha, 1,50 ha) an integer.
* Livestock units are `Nat` **milli-CN** (0,150 CN/ha is 150, 100,000 CN is 100000).
* Money is `Cents`. A payment is `cents per hectare × centihectares`, i.e. in units of **1/100 cent**
  (a payment of 4 250 € is `42500000`).

## Modelling choices and readings
* "aplicação sucessiva dos respectivos escalões ... à área elegível" (41 n.º 3, 45 n.º 4, 48 n.º 3, 51 n.º 5,
  54 n.º 3) is read as a marginal schedule: the first 5 ha are paid at the first rate, the next ones at the second,
  and so on (`tierPay`). The other reading, in which the whole area is paid at the rate of the band it falls in
  (`bandPay`), has a cliff (`bandPay_cliff`) and is contradicted by the word "sucessiva".
* "Os apoios são concedidos à totalidade da área elegível, sujeita aos limites máximos previstos" (41 n.º 2 etc.) is
  read so that area above the last tier of a table that has no open-ended tier is not paid (`macicos_cap`). This is
  why the support "Manutenção de maciços" stops at 50 ha while the others have a tier "superior a 50 ha".
* 45 n.º 2: the complement tiers are applied to the area on which the technique of 44 n.º 6 is used, and area where an
  exception of 44 n.º 7 occurs is left out (44 n.º 8: "no ano em que se verifiquem").
* 51 n.º 3 and 4: the bonus area is the number of CN in "pastoreio de percurso" divided by 0,3 CN/ha, never more than
  the candidate area (n.º 3); n.º 4 says the area paid is at least the area in percurso, which is applied as a floor,
  again within the candidate area (`bonusArea`). The 20 % is taken on the amount the tiers give for that area, counted
  from the first hectare (the text does not say which hectares carry the bonus).
* 49 n.º 2: when less than 80 % of the forage area is inside the geographic area only the part inside is eligible
  (the text only says what happens at 80 % or more).
* 47 n.º 4 a) / 53 n.º 3 b) i): "um quarto dessa área" is read as a quarter of the cleared area; "até um limite a
  indicar pela ELA" caps the 20 % obligation. "só pastorear a partir de 15 de Julho de cada ano" is read as no grazing
  from 1 January to 14 July.
* 44 n.º 4 d): "excepto se autorizado pela ELA designadamente para controlo de infestações e em áreas inferiores a
  10 % da parcela" is encoded with both conditions (`tillageOk`); the alternative, authorization alone, is
  `tillageOkAuthOnly` (`tillage_readings`).
* 56 n.º 1 c): "caso exista, a área de rotação de sequeiro, superior ou igual a 10 ha" is read as an obligation that
  only arises from 10 ha (as 43 n.º 1 d) says "quando"); the reading in which it is a minimum size for access is
  `rotationCondition56Min` (`rotation56_readings`).
* Facts of judgment (what the ELA has approved, good practice, "bom estado") are `Bool` inputs. The commitments with a
  number (percentages, widths, dates, CN limits) are checked; the others are a `Bool` per duty.
* Duties that articles 44/47 and 47/53 state twice with the same words (general duties; the specific duties of each
  support) are defined once and cite both articles.
* Not formalized as rules: the revoked paragraphs (41 n.º 1 c), 44 n.º 1 h) i), 44 n.º 4 b), ...), and the definitions
  of areas, IQFP, PIP, PGP, ELA that the DB gives elsewhere.

## Findings
None. 45 n.º 1 d) (regadio) pays less in total than c) (sequeiro) for large areas (`regadio_overtaken`); this is a
feature of the tables, not an inconsistency, and is recorded only as an observation.

## Left out
The amounts of the commitment "técnicas de sementeira directa" beyond the table of 45 n.º 2 (no other number in the
articles), the geographic areas of articles 35, 42 and 55, and the payment procedure (other batches).
-/

namespace Law.Acts.Portaria_232_A_2008.P003

open Law

/-! ## Areas, tiers and payment -/

/-- `n` hectares, in centihectares (0,01 ha). Livestock in milli-CN (1 CN = 1000) is also a plain `Nat`. -/
def ha (n : Nat) : Nat := 100 * n

/-- One tier of a schedule: up to cumulative area `upTo` (`none` = no upper limit), at `rate` cents per hectare. -/
structure Tier where
  upTo : Option Nat
  rate : Cents
  deriving DecidableEq, Repr

/-- Payment in 1/100 cent for `a` centihectares, tiers applied successively from cumulative area `lo`; area above
the last tier of a schedule without an open tier earns nothing. -/
def tierPay : Nat → Nat → List Tier → Int
  | _, _, [] => 0
  | lo, a, t :: ts =>
    match t.upTo with
    | some u => ((min a u - lo : Nat) : Int) * t.rate + tierPay u a ts
    | none => ((a - lo : Nat) : Int) * t.rate

/-- Source: Portaria 232-A/2008 [anexo] art. 41 n.º 3 (vigor 2010-12-11); art. 45 n.º 4 (vigor 2010-12-11); art. 48 n.º 3
(vigor 2010-12-11); art. 51 n.º 5 (vigor 2010-12-11); art. 54 n.º 3 (vigor 2010-12-11). Total of a support: the tiers
applied successively to the eligible area, area over the limits of the table being unpaid. -/
def tierAmount (ts : List Tier) (a : Nat) : Int := tierPay 0 a ts

/-- The other reading: the whole area paid at the rate of the band it falls into. Not the statute (see header). -/
def bandPay : Nat → List Tier → Int
  | _, [] => 0
  | a, t :: ts =>
    match t.upTo with
    | some u => if a ≤ u then (a : Int) * t.rate else bandPay a ts
    | none => (a : Int) * t.rate

/-! ### Amounts, tables of the articles -/

/-- Supports of subsecção II of secção IV (39 n.º 2). -/
inductive Sub2Support
  | macicos | galerias | corredores
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 41 n.º 1 (vigor 2010-12-11). Per hectare and year: 200 € up to 5 ha, 100 €
to 25 ha, 50 € to 50 ha, and for galerias and corredores 10 € above 50 ha; "maciços" has no tier above 50 ha
(41 n.º 2 limits). -/
def sub2Table : Sub2Support → List Tier
  | .macicos => [⟨some (ha 5), 20000⟩, ⟨some (ha 25), 10000⟩, ⟨some (ha 50), 5000⟩]
  | _ => [⟨some (ha 5), 20000⟩, ⟨some (ha 25), 10000⟩, ⟨some (ha 50), 5000⟩, ⟨none, 1000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 41 n.º 1 (vigor 2010-12-11). Total support for `a` centihectares of
eligible area (41 n.º 2 and n.º 3). -/
def amount41 (s : Sub2Support) (a : Nat) : Int := tierAmount (sub2Table s) a

/-- Supports of subsecção II and IV of secção V (46 n.º 2, 52 n.º 2). -/
inductive ForestSupport
  | diversidade | matagais | macicos | galerias | corredores | renaturalizacao
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 48 n.º 1 (vigor 2010-12-11); art. 54 n.º 1 (vigor 2010-12-11). Same
table as 41 n.º 1: 200/100/50 € up to 5/25/50 ha; 10 € above 50 ha for all supports except "maciços". -/
def forestTable : ForestSupport → List Tier
  | .macicos => [⟨some (ha 5), 20000⟩, ⟨some (ha 25), 10000⟩, ⟨some (ha 50), 5000⟩]
  | _ => [⟨some (ha 5), 20000⟩, ⟨some (ha 25), 10000⟩, ⟨some (ha 50), 5000⟩, ⟨none, 1000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 48 n.º 1 (vigor 2010-12-11); art. 54 n.º 1 (vigor 2010-12-11). Total support
for `a` centihectares of eligible area (n.os 2 and 3). -/
def amount48_54 (s : ForestSupport) (a : Nat) : Int := tierAmount (forestTable s) a

/-- Supports of subsecção I of secção V. -/
inductive AgriSupport
  | ecologicaBase | rotacaoPousio | pastagemSequeiro | pastagemRegadio | socalcos
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 45 n.º 1 (vigor 2010-12-11). Per hectare and year: ecológica de base 300 € to
4 ha, 120 € to 10 ha; pousio 120/90/45/10 € (20/100/250 ha); pastagens em sequeiro 120/90/50/15 € (10/50/100 ha);
em regadio 240/100/50 € (5/10 ha); socalcos 240 € flat. -/
def agriTable : AgriSupport → List Tier
  | .ecologicaBase => [⟨some (ha 4), 30000⟩, ⟨some (ha 10), 12000⟩]
  | .rotacaoPousio => [⟨some (ha 20), 12000⟩, ⟨some (ha 100), 9000⟩, ⟨some (ha 250), 4500⟩, ⟨none, 1000⟩]
  | .pastagemSequeiro => [⟨some (ha 10), 12000⟩, ⟨some (ha 50), 9000⟩, ⟨some (ha 100), 5000⟩, ⟨none, 1500⟩]
  | .pastagemRegadio => [⟨some (ha 5), 24000⟩, ⟨some (ha 10), 10000⟩, ⟨none, 5000⟩]
  | .socalcos => [⟨none, 24000⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 45 n.º 1 (vigor 2010-12-11). Total of the support for `a` centihectares of
eligible area (n.os 3 and 4). -/
def amount45 (s : AgriSupport) (a : Nat) : Int := tierAmount (agriTable s) a

/-- Source: Portaria 232-A/2008 [anexo] art. 45 n.º 2 (vigor 2010-12-11). Complement cumulable with the pousio support
for the commitment of 44 n.º 6: 75 € to 50 ha, 60 € to 100 ha, 37,5 € to 250 ha, 15 € above. -/
def complementTable : List Tier :=
  [⟨some (ha 50), 7500⟩, ⟨some (ha 100), 6000⟩, ⟨some (ha 250), 3750⟩, ⟨none, 1500⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 7 (vigor 2010-12-11); art. 44 n.º 8 (vigor 2010-12-11). Nat that
carries the complement: the area under the direct-sowing/line-tillage commitment minus the area where one of the
exceptions of n.º 7 occurred in the year. -/
def complementArea (techArea exceptionArea : Nat) : Nat := techArea - exceptionArea

/-- Source: Portaria 232-A/2008 [anexo] art. 45 n.º 2 (vigor 2010-12-11); art. 44 n.º 6 (vigor 2010-12-11). Complement
paid, cumulable with the pousio support, to a beneficiary who took the optional commitment of using direct sowing or
line tillage throughout the commitment period, on the area under that commitment. -/
def complement45 (tookCommitment : Bool) (techArea exceptionArea : Nat) : Int :=
  if tookCommitment then tierAmount complementTable (complementArea techArea exceptionArea) else 0

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 7 (vigor 2010-12-11). The exceptions to the techniques of n.º 6
are allowed if previously communicated to the IFAP and either the subsoiler/chisel/scarifier is used in the first
sowing year after the start of the commitment because of compaction, or another technique is used when there is no
viable alternative and after favourable opinion of the ELA. -/
def exceptionPermitted (communicated compaction firstSowingYear noAlternative elaFavourable : Bool) : Bool :=
  communicated && ((compaction && firstSowingYear) || (noAlternative && elaFavourable))

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 1 (vigor 2010-12-11). Per hectare of forage area and year: 95 € up to
100 ha, 50 € to 500 ha, 25 € above. -/
def baldioTable : List Tier :=
  [⟨some (ha 100), 9500⟩, ⟨some (ha 500), 5000⟩, ⟨none, 2500⟩]

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 1 (vigor 2010-12-11). Base payment for the eligible forage area. -/
def baldioBase (forage : Nat) : Int := tierAmount baldioTable forage

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 3 (vigor 2010-12-11); art. 51 n.º 4 (vigor 2010-12-11). Nat on
which the 20 % bonus is paid: CN in pastoreio de percurso at 0,3 CN per hectare (`mCN / 300` ha = `mCN / 3`
centihectares), at least the area in percurso, never more than the candidate area. -/
def bonusArea (candidate percursoArea : Nat) (percursoMilliCN : Nat) : Nat :=
  min candidate (max (percursoMilliCN / 3) percursoArea)

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 3 (vigor 2010-12-11). Only the conversion of n.º 3, without the
floor of n.º 4. -/
def bonusArea3 (candidate : Nat) (percursoMilliCN : Nat) : Nat := min candidate (percursoMilliCN / 3)

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 2 (vigor 2010-12-11). Bonus of 20 % of the amounts of n.º 1 on the
bonus area, only when the herds are accompanied by a shepherd within the CN limits (`flockOk`). -/
def baldioBonus (guided : Bool) (candidate percursoArea : Nat) (percursoMilliCN : Nat) : Int :=
  if guided then baldioBase (bonusArea candidate percursoArea percursoMilliCN) / 5 else 0

/-- Source: Portaria 232-A/2008 [anexo] art. 51 n.º 2 (vigor 2010-12-11). Total for the baldio: base plus bonus. -/
def baldioTotal (guided : Bool) (forage candidate percursoArea : Nat) (percursoMilliCN : Nat) : Int :=
  baldioBase forage + baldioBonus guided candidate percursoArea percursoMilliCN

/-- Kind of herd for the shepherd limits of 50 n.º 2 b) and 51 n.º 2. -/
inductive Herd
  | bovinos | pequenosRuminantes
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2008 [anexo] art. 50 n.º 2 (vigor 2010-12-11); art. 51 n.º 2 (vigor 2010-12-11). A herd
accompanied by a shepherd: between 50 and 100 CN of bovines or between 22,5 and 75 CN of small ruminants. -/
def flockOk (h : Herd) (milliCN : Nat) : Bool :=
  match h with
  | .bovinos => 50000 ≤ milliCN && milliCN ≤ 100000
  | .pequenosRuminantes => 22500 ≤ milliCN && milliCN ≤ 75000

/-! ### Theorems on the tables -/

theorem tierPay_mono (ts : List Tier) (h : ∀ t ∈ ts, 0 ≤ t.rate) (lo : Nat) {a b : Nat} (hab : a ≤ b) :
    tierPay lo a ts ≤ tierPay lo b ts := by
  induction ts generalizing lo with
  | nil => simp [tierPay]
  | cons t ts ih =>
    have ht : 0 ≤ t.rate := h t (by simp)
    have h' : ∀ s ∈ ts, 0 ≤ s.rate := fun s hs => h s (by simp [hs])
    unfold tierPay
    cases hu : t.upTo with
    | none =>
      simp only []
      have h0 : ((a - lo : Nat) : Int) ≤ ((b - lo : Nat) : Int) := by omega
      exact Int.mul_le_mul_of_nonneg_right h0 ht
    | some u =>
      simp only []
      have h1 := ih h' u
      have h0 : ((min a u - lo : Nat) : Int) ≤ ((min b u - lo : Nat) : Int) := by omega
      have h2 : (((min a u - lo : Nat) : Int)) * t.rate ≤ ((min b u - lo : Nat) : Int) * t.rate :=
        Int.mul_le_mul_of_nonneg_right h0 ht
      omega

/-- Every table of this batch pays more (or the same) for a larger area: no cliffs under the marginal reading. -/
theorem tables_monotone :
    (∀ s a b, a ≤ b → amount41 s a ≤ amount41 s b) ∧ (∀ s a b, a ≤ b → amount48_54 s a ≤ amount48_54 s b) ∧
    (∀ s a b, a ≤ b → amount45 s a ≤ amount45 s b) ∧ (∀ a b, a ≤ b → baldioBase a ≤ baldioBase b) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro s a b hab
    cases s <;> exact tierPay_mono _ (by decide) 0 hab
  · intro s a b hab
    cases s <;> exact tierPay_mono _ (by decide) 0 hab
  · intro s a b hab
    cases s <;> exact tierPay_mono _ (by decide) 0 hab
  · intro a b hab
    exact tierPay_mono _ (by decide) 0 hab

/-- "Manutenção de maciços" is capped: whatever the area, at most 4 250 € (200 × 5 + 100 × 20 + 50 × 25). -/
theorem macicos_cap (a : Nat) : amount41 .macicos a ≤ 42500000 := by
  simp [amount41, tierAmount, sub2Table, tierPay, ha]
  omega

/-- Galerias and corredores keep growing above 50 ha, by 10 € per hectare more than "maciços" (which stays flat). -/
theorem galerias_minus_macicos (a : Nat) (h : ha 50 ≤ a) :
    amount41 .galerias a - amount41 .macicos a = 1000 * ((a - ha 50 : Nat) : Int) := by
  simp [amount41, tierAmount, sub2Table, tierPay, ha] at *
  omega

/-- Articles 41 and 48 give the same amounts for the three supports they have in common. -/
theorem table41_eq_table48 :
    sub2Table .macicos = forestTable .macicos ∧ sub2Table .galerias = forestTable .galerias ∧
    sub2Table .corredores = forestTable .corredores := by
  decide +revert <;> rfl

/-- Reading by band: the whole area at the rate of its band, has a cliff at 5 ha (5,00 ha: 1 000 €; 5,01 ha:
501,00 €), against the word "sucessiva". -/
theorem bandPay_cliff : bandPay (ha 5) (sub2Table .macicos) > bandPay (ha 5 + 1) (sub2Table .macicos) := by
  decide

/-- Under the marginal reading the same step costs nothing and pays 1 cent more per centihectare. -/
theorem marginal_no_cliff : amount41 .macicos (ha 5) < amount41 .macicos (ha 5 + 1) := by decide

/-- Ajuda à conservação da estrutura ecológica de base pays nothing for area above 10 ha: at most 1 920 €. -/
theorem ecologica_cap (a : Nat) : amount45 .ecologicaBase a ≤ 19200000 := by
  simp [amount45, tierAmount, agriTable, tierPay, ha]
  omega

theorem ecologica_flat_above_10ha (a : Nat) (h : ha 10 ≤ a) : amount45 .ecologicaBase a = 19200000 := by
  simp [amount45, tierAmount, agriTable, tierPay, ha] at *
  omega

/-- Observation (not an inconsistency): for large areas the support for pastagens in regadio is lower in total than
in sequeiro, although it is higher per hectare up to 5 ha: at 50 ha 3 700 € against 4 800 €. -/
theorem regadio_overtaken : amount45 .pastagemRegadio (ha 50) < amount45 .pastagemSequeiro (ha 50) := by decide

theorem regadio_better_small (a : Nat) (h : a ≤ ha 5) :
    amount45 .pastagemSequeiro a < amount45 .pastagemRegadio a ∨ a = 0 := by
  simp [amount45, tierAmount, agriTable, tierPay, ha] at *
  omega

/-- No area, no payment. -/
theorem zero_area : amount45 .rotacaoPousio 0 = 0 ∧ baldioBase 0 = 0 := by decide

/-- The bonus of 51 n.º 2 never exceeds one fifth of what the whole candidate area is paid. -/
theorem bonus_le_fifth (g : Bool) (forage cand per : Nat) (cn : Nat) (h : cand ≤ forage) :
    baldioBonus g cand per cn ≤ baldioBase forage / 5 := by
  unfold baldioBonus
  split
  · have hm : bonusArea cand per cn ≤ forage := Nat.le_trans (Nat.min_le_left _ _) h
    have := tierPay_mono baldioTable (by decide) 0 hm
    unfold baldioBase tierAmount
    omega
  · have : 0 ≤ baldioBase forage := by
      have := tierPay_mono baldioTable (by decide) 0 (Nat.zero_le forage)
      have h0 : tierPay 0 0 baldioTable = 0 := by decide
      unfold baldioBase tierAmount
      omega
    omega

/-- The floor of 51 n.º 4 only matters when the area in percurso exceeds the conversion of n.º 3. -/
theorem bonusArea_floor (cand per : Nat) (cn : Nat) :
    bonusArea3 cand cn ≤ bonusArea cand per cn ∧ (per ≤ cn / 3 → bonusArea cand per cn = bonusArea3 cand cn) := by
  show min cand (cn / 3) ≤ min cand (max (cn / 3) per) ∧
    (per ≤ cn / 3 → min cand (max (cn / 3) per) = min cand (cn / 3))
  omega


/-! ## Eligibility (articles 39, 43, 46, 49, 52, 56) -/

/-- Source: Portaria 232-A/2008 [anexo] art. 39 n.º 3 (vigor 2010-12-11); art. 43 n.º 6 (vigor 2013-02-05); art. 46 n.º 4
(vigor 2010-12-11); art. 56 n.º 4 (vigor 2010-12-11). SIP parcel cut by the boundary of the geographic area: wholly
eligible if its area is at most 3 ha; otherwise (reading) only the part inside the area counts. -/
def parcelEligibleArea (total inside : Nat) (cutByBoundary : Bool) : Nat :=
  if cutByBoundary && total ≤ ha 3 then total else inside

/-- Source: Portaria 232-A/2008 [anexo] art. 49 n.º 2 (vigor 2010-12-11). Eligible forage area of a baldio: all of it if at
least 80 % is inside the geographic area; otherwise (reading) the part inside. -/
def eligibleForage (total inside : Nat) : Nat :=
  if 80 * total ≤ 100 * inside then total else inside

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 b) (vigor 2013-02-05); art. 56 n.º 1 b) (vigor 2010-12-11). Stocking
rate (CN per hectare of forage) at most `limit` milli-CN per ha: 2 000 in 43, 1 400 in 56. Stock in milli-CN, forage
in centihectares, so the test is `stock / (forage / 100) ≤ limit`. -/
def stockingOk (limit stock forage : Nat) : Bool := decide (100 * stock ≤ limit * forage)

/-- Source: Portaria 232-A/2008 [anexo] art. 50 n.º 1 g) (vigor 2010-12-11). Stocking rate of the baldio between
0,150 and 1,000 CN per hectare of forage area. -/
def stockingBetween (stock forage : Nat) : Bool :=
  decide (150 * forage ≤ 100 * stock ∧ 100 * stock ≤ 1000 * forage)

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 c) (vigor 2013-02-05); art. 56 n.º 1 c) (vigor 2010-12-11). A
rain-fed rotation parcel qualifies if it includes a cereal, has IQFP at most 3 and at most 60 trees per hectare. -/
def rotationParcelQualifies (includesCereal : Bool) (iqfp treesPerHa : Nat) : Bool :=
  includesCereal && decide (iqfp ≤ 3) && decide (treesPerHa ≤ 60)

/-- The surface a candidate proposes (forest supports and baldio forest supports). -/
structure Surface where
  area : Nat
  confirmedByELA : Bool
  mappedByICNB : Bool
  hasNativeOrRelict : Bool
  hasTargetSpecies : Bool
  hasShrubPatches : Bool
  ripWidthM : Nat
  ripLengthM : Nat
  enclosingForestArea : Nat
  inCorridorNetwork : Bool
  hasTargetPatchesInStands : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 39 n.º 2 (vigor 2010-12-11). Occupation required of the surface per
support: maciços and corredores 0,50 ha at least and confirmed by the ELA; galerias at least 5 m wide, 100 m long
within a forest area of at least 0,50 ha. -/
def occupation39 (s : Sub2Support) (x : Surface) : Bool :=
  match s with
  | .macicos => x.hasNativeOrRelict && x.confirmedByELA && decide (50 ≤ x.area)
  | .galerias => decide (5 ≤ x.ripWidthM) && decide (100 ≤ x.ripLengthM) && decide (50 ≤ x.enclosingForestArea)
  | .corredores => x.inCorridorNetwork && x.confirmedByELA && decide (50 ≤ x.area)

/-- Source: Portaria 232-A/2008 [anexo] art. 46 n.º 2 (vigor 2010-12-11); art. 52 n.º 2 (vigor 2010-12-11). Occupation
required of the surface per support (six supports; 0,50 ha minimum; the ELA confirms all except in maciços, where
46 n.º 2 c) does not say so; matagais are identified by the ICNB). -/
def occupationForest (s : ForestSupport) (x : Surface) : Bool :=
  match s with
  | .diversidade => x.hasTargetSpecies && x.confirmedByELA && decide (50 ≤ x.area)
  | .matagais => x.hasShrubPatches && x.mappedByICNB && decide (50 ≤ x.area)
  | .macicos => x.hasNativeOrRelict && decide (50 ≤ x.area)
  | .galerias => decide (5 ≤ x.ripWidthM) && decide (100 ≤ x.ripLengthM) && decide (50 ≤ x.enclosingForestArea)
  | .corredores => x.inCorridorNetwork && x.confirmedByELA && decide (50 ≤ x.area)
  | .renaturalizacao => x.hasTargetPatchesInStands && x.confirmedByELA && decide (50 ≤ x.area)

/-- Candidate for the forest supports of an individual holding (39, 46). -/
structure ForestCandidate where
  forestInZoneForSupport : Bool
  pipApprovedByELA : Bool
  pipRespectsPGF : Bool
  declaredAllUnitSurface : Bool
  candidatedAllEligibleArea : Bool
  pipChangesApproved : Bool
  pipChangesWithNextPayment : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 39 n.º 1 (vigor 2010-12-11); art. 46 n.º 1 (vigor 2010-12-11). Cumulative
conditions: forest surface in the area, in zones delimited by the ELA for the support, and a PIP approved by the ELA,
on the authority's model, respecting the PGF. -/
def forestConditions (c : ForestCandidate) : Bool :=
  c.forestInZoneForSupport && c.pipApprovedByELA && c.pipRespectsPGF

/-- Source: Portaria 232-A/2008 [anexo] art. 39 n.º 5 (vigor 2010-12-11); art. 46 n.º 6 (vigor 2010-12-11). The PIP is
kept up to date: changes approved by the ELA and presented with the next payment request. -/
def pipMaintained (c : ForestCandidate) : Bool := c.pipChangesApproved && c.pipChangesWithNextPayment

/-- Source: Portaria 232-A/2008 [anexo] art. 39 n.º 1 (vigor 2010-12-11); art. 39 n.º 2 (vigor 2010-12-11); art. 39 n.º 4
(vigor 2010-12-11). Eligibility for a support of subsecção II of secção IV: the conditions of n.º 1, the occupation
of n.º 2 and, without prejudice, declaring the whole surface of the unit and applying the whole eligible area. -/
def eligible39 (c : ForestCandidate) (s : Sub2Support) (x : Surface) : Bool :=
  forestConditions c && occupation39 s x && c.declaredAllUnitSurface && c.candidatedAllEligibleArea

/-- Source: Portaria 232-A/2008 [anexo] art. 46 n.º 3 (vigor 2010-12-11); art. 52 n.º 4 (vigor 2010-12-11). For
"maciços" and "corredores" at least 50 % of the area of bosquetes of the unit within the eligible area must be
applied for. -/
def bosqueteShareOk (s : ForestSupport) (applied total : Nat) : Bool :=
  match s with
  | .macicos | .corredores => decide (total ≤ 2 * applied)
  | _ => true

/-- Source: Portaria 232-A/2008 [anexo] art. 46 n.º 1 (vigor 2010-12-11); art. 46 n.º 2 (vigor 2010-12-11); art. 46 n.º 3
(vigor 2010-12-11); art. 46 n.º 5 (vigor 2010-12-11). Eligibility for a support of subsecção II of secção V. -/
def eligible46 (c : ForestCandidate) (s : ForestSupport) (x : Surface) (bosqApplied bosqTotal : Nat) : Bool :=
  forestConditions c && occupationForest s x && bosqueteShareOk s bosqApplied bosqTotal &&
    c.declaredAllUnitSurface && c.candidatedAllEligibleArea

/-- Candidate for the forest supports in baldios (52). -/
structure BaldioForestCandidate where
  forestInZoneForSupport : Bool
  declaredAllForestOfBaldio : Bool
  pgpApprovedByAssembly : Bool
  pgpApprovedByELA : Bool
  pgpChangesApproved : Bool
  pgpChangesWithNextPayment : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 52 n.º 1 (vigor 2010-12-11); art. 52 n.º 2 (vigor 2010-12-11); art. 52 n.º 4
(vigor 2010-12-11). Eligibility for a forest support in a baldio: forest surface in the area (zones delimited by the
ELA), the whole forest surface of the baldio declared, a PGP approved by the assembly of compartes and by the ELA,
the occupation of n.º 2 and the bosquetes share. -/
def eligible52 (c : BaldioForestCandidate) (s : ForestSupport) (x : Surface) (bosqApplied bosqTotal : Nat) : Bool :=
  c.forestInZoneForSupport && c.declaredAllForestOfBaldio && c.pgpApprovedByAssembly && c.pgpApprovedByELA &&
    occupationForest s x && bosqueteShareOk s bosqApplied bosqTotal

/-- Source: Portaria 232-A/2008 [anexo] art. 52 n.º 3 (vigor 2010-12-11); art. 49 n.º 3 (vigor 2010-12-11). The PGP is
kept up to date: changes approved by the ELA and presented with the next payment request. -/
def pgpMaintained (changesApproved changesWithNextPayment : Bool) : Bool := changesApproved && changesWithNextPayment

/-- Candidate for "Gestão do pastoreio em áreas de baldio" (49). -/
structure BaldioForageCandidate where
  forageInArea : Bool
  declaredAllForageOfBaldio : Bool
  pgpApprovedByAssembly : Bool
  pgpApprovedByELA : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 49 n.º 1 (vigor 2010-12-11). Cumulative conditions: forage surface in
agricultural or agro-forestry parcels in the area, the whole forage surface of the baldio declared, and a PGP approved
by the assembly of compartes and by the ELA. -/
def eligible49 (c : BaldioForageCandidate) : Bool :=
  c.forageInArea && c.declaredAllForageOfBaldio && c.pgpApprovedByAssembly && c.pgpApprovedByELA

/-- Candidate for the agri-environmental supports of 43. Areas in centihectares, wall length in metres. -/
structure AgriCandidate43 where
  exploresAgriOrAgroforestry : Bool
  onlyUnwoodedForageAgroforest : Bool
  livestockMilliCN : Nat
  forageArea : Nat
  hasQualifyingRotation : Bool
  rotationCandidated : Bool
  pastureArea : Nat
  pastureCandidated : Bool
  terraceArea : Nat
  wallLengthM : Nat
  terraceCandidated : Bool
  declaredAllUnitSurface : Bool
  candidatedAllEligibleArea : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 a) (vigor 2013-02-05). Explores an agricultural or agro-forestry
surface in the area, not exclusively unwooded agro-forestry space used for forage. -/
def cond43a (c : AgriCandidate43) : Bool := c.exploresAgriOrAgroforestry && !c.onlyUnwoodedForageAgroforest

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 b) (vigor 2013-02-05). Stocking at most 2 CN per hectare of forage. -/
def cond43b (c : AgriCandidate43) : Bool := stockingOk 2000 c.livestockMilliCN c.forageArea

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 c) (vigor 2013-02-05). If there is a qualifying rain-fed rotation
area it is applied for. -/
def cond43c (c : AgriCandidate43) : Bool := !c.hasQualifyingRotation || c.rotationCandidated

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 d) (vigor 2013-02-05). A permanent pasture of high natural value
of at least 0,10 ha is applied for. -/
def cond43d (c : AgriCandidate43) : Bool := decide (c.pastureArea < 10) || c.pastureCandidated

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 1 e) (vigor 2013-02-05). All the terraces supported by dry-stone
walls within the perimeter approved by the ELA are applied for when the ratio wall length to terrace area is at least
400 m per hectare (`length × 100 ≥ 400 × area`). -/
def cond43e (c : AgriCandidate43) : Bool :=
  !(decide (0 < c.terraceArea) && decide (400 * c.terraceArea ≤ 100 * c.wallLengthM)) || c.terraceCandidated

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 2 (vigor 2013-02-05); art. 43 n.º 3 (vigor 2013-02-05); art. 43 n.º 4
(vigor 2013-02-05); art. 43 n.º 5 (vigor 2013-02-05); art. 43 n.º 1 (vigor 2013-02-05). Which support the candidate
may apply for: "Ajuda à conservação da estrutura ecológica de base" needs all of the conditions of n.º 1 (n.º 2);
"rotação - pousio" needs a) and c); "pastagens" a) and d); "socalcos" a) and e). -/
def access43 (c : AgriCandidate43) (s : AgriSupport) : Bool :=
  match s with
  | .ecologicaBase => cond43a c && cond43b c && cond43c c && cond43d c && cond43e c
  | .rotacaoPousio => cond43a c && cond43c c
  | .pastagemSequeiro | .pastagemRegadio => cond43a c && cond43d c
  | .socalcos => cond43a c && cond43e c

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 7 (vigor 2013-02-05). Besides n.º 1, the candidate declares all the
agricultural and agro-forestry surface of the unit and applies for the whole eligible area that it holds for the
commitment period. -/
def request43 (c : AgriCandidate43) (s : AgriSupport) : Bool :=
  access43 c s && c.declaredAllUnitSurface && c.candidatedAllEligibleArea

/-- Source: Portaria 232-A/2008 [anexo] art. 43 n.º 8 (vigor 2013-02-05). Eligible area for "Ajuda à conservação da
estrutura ecológica de base": agricultural and agro-forestry surface of the unit except unwooded agro-forestry space
with forage use. -/
def ecologicaEligibleArea (unitSurface unwoodedForage : Nat) : Nat := unitSurface - unwoodedForage

/-- Candidate for the supports of 56. -/
structure AgriCandidate56 where
  exploresAgriOrAgroforestry : Bool
  onlyUnwoodedForageAgroforest : Bool
  livestockMilliCN : Nat
  forageArea : Nat
  qualifyingRotationArea : Nat
  rotationCandidated : Bool
  declaredAllUnitSurface : Bool
  candidatedAllEligibleArea : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 1 a) (vigor 2010-12-11). Explores agricultural or agro-forestry
surface in the area, not exclusively unwooded agro-forestry space used for forage. -/
def cond56a (c : AgriCandidate56) : Bool := c.exploresAgriOrAgroforestry && !c.onlyUnwoodedForageAgroforest

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 1 b) (vigor 2010-12-11). Stocking at most 1,400 CN per hectare of
forage. -/
def cond56b (c : AgriCandidate56) : Bool := stockingOk 1400 c.livestockMilliCN c.forageArea

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 1 c) (vigor 2010-12-11). Rain-fed rotation area of 10 ha or more
that includes a cereal is applied for (obligation arising from 10 ha). -/
def cond56c (c : AgriCandidate56) : Bool := decide (c.qualifyingRotationArea < ha 10) || c.rotationCandidated

/-- Alternative reading of 56 n.º 1 c): 10 ha is a minimum size of any rotation area, so a smaller one fails. -/
def rotationCondition56Min (c : AgriCandidate56) : Bool :=
  decide (c.qualifyingRotationArea = 0) || (decide (ha 10 ≤ c.qualifyingRotationArea) && c.rotationCandidated)

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 2 (vigor 2010-12-11); art. 56 n.º 3 (vigor 2010-12-11). Access: the
"Ajuda à conservação da estrutura ecológica de base" needs all conditions of n.º 1; "rotação - pousio" needs a) and c);
no other support of the subsecção. -/
def access56 (c : AgriCandidate56) (s : AgriSupport) : Bool :=
  match s with
  | .ecologicaBase => cond56a c && cond56b c && cond56c c
  | .rotacaoPousio => cond56a c && cond56c c
  | _ => false

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 5 (vigor 2010-12-11). Besides n.º 1, the candidate declares all the
agricultural and agro-forestry surface of the unit and applies for the whole eligible area that it holds. -/
def request56 (c : AgriCandidate56) (s : AgriSupport) : Bool :=
  access56 c s && c.declaredAllUnitSurface && c.candidatedAllEligibleArea

/-- Source: Portaria 232-A/2008 [anexo] art. 56 n.º 6 (vigor 2010-12-11). Eligible area for the "Ajuda": agricultural and
agro-forestry surface of the unit except unwooded agro-forestry space with forage use. -/
def ecologicaEligibleArea56 (unitSurface unwoodedForage : Nat) : Nat := unitSurface - unwoodedForage

theorem stocking56_implies_43 (stock forage : Nat) (h : stockingOk 1400 stock forage = true) :
    stockingOk 2000 stock forage = true := by
  simp only [stockingOk, decide_eq_true_eq] at *
  omega

/-- The converse fails: 1,5 CN/ha of forage passes 43 and not 56. -/
theorem stocking_43_not_56 : stockingOk 2000 1500 100 = true ∧ stockingOk 1400 1500 100 = false := by decide

/-- Readings of 56 n.º 1 c): a 5 ha rotation area that is not applied for passes under the "obligation from 10 ha"
reading and fails under the "minimum size" reading. -/
theorem rotation56_readings :
    ∃ c : AgriCandidate56, c.qualifyingRotationArea = ha 5 ∧ c.rotationCandidated = false ∧
      cond56c c = true ∧ rotationCondition56Min c = false :=
  ⟨⟨true, false, 0, 0, ha 5, false, true, true⟩, rfl, rfl, by decide, by decide⟩

/-- 49 n.º 2: at 80 % inside the whole 10 ha is eligible, at 79,9 % only the part inside: one centihectare less
inside removes 2,01 ha of eligible area. -/
theorem eligibleForage_cliff :
    eligibleForage 1000 800 = 1000 ∧ eligibleForage 1000 799 = 799 := by decide

/-- 39 n.º 3 etc.: a parcel cut by the boundary of 3 ha is wholly eligible, one of 3,01 ha only for the part inside. -/
theorem parcel_cliff :
    parcelEligibleArea (ha 3) 10 true = ha 3 ∧ parcelEligibleArea (ha 3 + 1) 10 true = 10 := by decide

theorem parcelEligibleArea_ge (total inside : Nat) (c : Bool) (h : inside ≤ total) :
    inside ≤ parcelEligibleArea total inside c := by
  unfold parcelEligibleArea
  split <;> omega

/-! ## Commitments (articles 44, 47, 50, 53) -/

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 9 (vigor 2010-12-11); art. 47 n.º 9 (vigor 2010-12-11); art. 50 n.º 3
(vigor 2010-12-11); art. 53 n.º 4 (vigor 2010-12-11). The commitments take effect on 1 October of the year of the
application. -/
def commitmentEffective (applicationYear : Nat) : Date := ⟨applicationYear, 10, 1⟩

/-- General duties of 44 n.º 1 and 47 n.º 1 (same list; b) concerns the agricultural surface in 44 and the whole
declared area in 47). Each field says that the duty is observed. -/
structure GeneralDuties where
  keepsEligibility : Bool
  shrubFreeGoodPractice : Bool
  heritageKeptNoHerbicide : Bool
  waterPointsAccessible : Bool
  riparianVegetationKept : Bool
  onlyRecommendedPhyto : Bool
  harmfulOutbreakListed : Bool
  officialInstructionsFollowed : Bool
  noBurning : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 1 (vigor 2010-12-11); art. 47 n.º 1 (vigor 2010-12-11). The general
duties a) to g): keep the eligibility criteria, shrub-free surface under good practice, keep trees, walls and hedges
without herbicide, water points accessible to fauna, riparian vegetation, only phytosanitary products recommended for
integrated or organic production (other products only in an outbreak of a listed harmful organism and following
official instructions), no burning. -/
def generalDutiesMet (g : GeneralDuties) : Bool :=
  g.keepsEligibility && g.shrubFreeGoodPractice && g.heritageKeptNoHerbicide && g.waterPointsAccessible &&
    g.riparianVegetationKept && (g.onlyRecommendedPhyto || (g.harmfulOutbreakListed && g.officialInstructionsFollowed)) &&
    g.noBurning

/-- A parcel of permanent crops (44 n.º 2 b). -/
structure PermCropParcel where
  iqfp : Nat
  turnedSoil : Bool
  terracedOrVarzea : Bool

/-- Duties of 44 n.º 2 ("Ajuda à conservação da estrutura ecológica de base"). -/
structure EcoBaseDuties where
  grazedPriorityBaldioInELAPeriod : Bool
  permanentCropParcels : List PermCropParcel

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 2 (vigor 2010-12-11). No grazing of any animal in the baldio areas
that are priorities for environmental management during the periods set by the ELA; in permanent crops no soil
turning on parcels with IQFP above 2, except terraced or várzea parcels. -/
def ecoBaseDutiesMet (d : EcoBaseDuties) : Bool :=
  !d.grazedPriorityBaldioInELAPeriod &&
    d.permanentCropParcels.all (fun p => !p.turnedSoil || decide (p.iqfp ≤ 2) || p.terracedOrVarzea)

/-- A rotation parcel (44 n.º 3 d, f). -/
structure RotationParcel where
  iqfp : Nat
  area : Nat
  annualCrop : Bool
  contourTillage : Bool
  stripWidthM : Nat
  stripSpacingM : Nat
  stripsCountedFromHighestPoint : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 3 (vigor 2010-12-11). Per parcel: tillage along contour lines where
IQFP is 2 or 3 (d); in annual crops, where IQFP is 3 and the parcel exceeds 1,50 ha, untilled strips at least 5 m wide
at most 20 m apart, counted from the highest point (f). -/
def rotationParcelOk (p : RotationParcel) : Bool :=
  (!(decide (p.iqfp = 2) || decide (p.iqfp = 3)) || p.contourTillage) &&
    (!(p.annualCrop && decide (p.iqfp = 3) && decide (150 < p.area)) ||
      (decide (5 ≤ p.stripWidthM) && decide (p.stripSpacingM ≤ 20) && p.stripsCountedFromHighestPoint))

/-- Duties of 44 n.º 3 ("rotação de sequeiro cereal - pousio"). -/
structure RotationDuties where
  traditionalRotationApproved : Bool
  datesAndTechniquesRespected : Bool
  rotationArea : Nat
  cerealSown : Nat
  fallowArea : Nat
  unharvestedCereal : Nat
  parcels : List RotationParcel

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 3 (vigor 2010-12-11). Traditional rotations (or approved variants);
cereal sown every year on 25 % to 60 % of the rotation area and fallow at least 40 %; dates and techniques as the ELA
indicates; at least 10 % of the sown cereal area not harvested; the parcel rules above. -/
def rotationDutiesMet (d : RotationDuties) : Bool :=
  d.traditionalRotationApproved && decide (25 * d.rotationArea ≤ 100 * d.cerealSown) &&
    decide (100 * d.cerealSown ≤ 60 * d.rotationArea) && decide (40 * d.rotationArea ≤ 100 * d.fallowArea) &&
    d.datesAndTechniquesRespected && decide (10 * d.cerealSown ≤ 100 * d.unharvestedCereal) &&
    d.parcels.all rotationParcelOk

/-- Duties of 44 n.º 4 ("pastagens permanentes com alto valor natural"). The conditional ones are stated as the
facts that trigger them. -/
structure PastureDuties where
  goodProductionConditions : Bool
  cleaningAsELANorm : Bool
  tilledArea : Nat
  parcelArea : Nat
  tillageAuthorizedByELA : Bool
  grazed : Bool
  cutAndCollected : Bool
  phytoApplied : Bool
  phytoAuthorized : Bool
  matingOrFloweringPeriodApplies : Bool
  nativeTreesKept : Bool
  grazingCuttingSeasonsRespected : Bool
  shrubAreaCervunais : Nat
  shrubControlledCervunais : Nat
  waterInfrastructureKept : Bool
  narcissusPresent : Bool
  narcissusSoilUntilledShrubControlled : Bool
  naturalPermanentPasture : Bool
  naturalShrubControlled : Bool
  reseedingImprovement : Bool
  turnoverOnReseeding : Bool
  turnoverAuthorizedByELA : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 4 d) (vigor 2010-12-11). No soil tillage unless authorized by the ELA,
for infestation control and over less than 10 % of the parcel (both conditions, see the header). -/
def tillageOk (d : PastureDuties) : Bool :=
  decide (d.tilledArea = 0) || (d.tillageAuthorizedByELA && decide (10 * d.tilledArea < d.parcelArea))

/-- Reading of 44 n.º 4 d) in which authorization alone suffices. -/
def tillageOkAuthOnly (d : PastureDuties) : Bool := decide (d.tilledArea = 0) || d.tillageAuthorizedByELA

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 4 (vigor 2010-12-11). Pasture duties a), c) to n): good production
conditions and cleaning as the ELA norms say; tillage (above); grass cut and collected if not grazed; phytosanitary
products only if authorized; native trees kept when mating or nesting or flowering periods require; ELA seasons; in
Cervunais and Turfeiras at least 75 % of the shrub vegetation controlled and water-dispersal infrastructures kept;
Narcissus communities not tilled and shrubs controlled; shrubs controlled in natural permanent pastures; no soil turning
when reseeding natural pastures unless the ELA authorizes. -/
def pastureDutiesMet (d : PastureDuties) : Bool :=
  d.goodProductionConditions && d.cleaningAsELANorm && tillageOk d && (d.grazed || d.cutAndCollected) &&
    (!d.phytoApplied || d.phytoAuthorized) && (!d.matingOrFloweringPeriodApplies || d.nativeTreesKept) &&
    d.grazingCuttingSeasonsRespected && decide (75 * d.shrubAreaCervunais ≤ 100 * d.shrubControlledCervunais) &&
    d.waterInfrastructureKept && (!d.narcissusPresent || d.narcissusSoilUntilledShrubControlled) &&
    (!d.naturalPermanentPasture || d.naturalShrubControlled) &&
    (!d.reseedingImprovement || !d.turnoverOnReseeding || d.turnoverAuthorizedByELA)

/-- Duties of 44 n.º 5 ("socalcos"). -/
structure TerraceDuties where
  wallsInGoodRepair : Bool
  traditionalIrrigationWorking : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 5 (vigor 2010-12-11). Support walls kept in good repair and the
traditional irrigation system working. -/
def terraceDutiesMet (d : TerraceDuties) : Bool := d.wallsInGoodRepair && d.traditionalIrrigationWorking

/-- All the duties a beneficiary of the supports of subsecção I of secção V may have. -/
structure Duties44 where
  general : GeneralDuties
  eco : EcoBaseDuties
  rotation : RotationDuties
  pasture : PastureDuties
  terraces : TerraceDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 44 n.º 1 (vigor 2010-12-11); art. 44 n.º 2 (vigor 2010-12-11); art. 44 n.º 3
(vigor 2010-12-11); art. 44 n.º 4 (vigor 2010-12-11); art. 44 n.º 5 (vigor 2010-12-11). The general duties plus those
of the support applied for. -/
def duties44Met (s : AgriSupport) (d : Duties44) : Bool :=
  generalDutiesMet d.general &&
    match s with
    | .ecologicaBase => ecoBaseDutiesMet d.eco
    | .rotacaoPousio => rotationDutiesMet d.rotation
    | .pastagemSequeiro | .pastagemRegadio => pastureDutiesMet d.pasture
    | .socalcos => terraceDutiesMet d.terraces

/-- The 60 % ceiling on cereal in 44 n.º 3 b) adds nothing if the rotation area consists of cereal and fallow only: the
40 % fallow minimum already implies it. -/
theorem cereal_upper_redundant (rot cereal fallow : Nat) (hsum : cereal + fallow ≤ rot)
    (hfallow : 40 * rot ≤ 100 * fallow) : 100 * cereal ≤ 60 * rot := by omega

/-- The requirements of 44 n.º 3 b) are jointly satisfiable (60 % cereal, 40 % fallow). -/
theorem rotation_shares_satisfiable :
    rotationDutiesMet ⟨true, true, 100, 60, 40, 6, []⟩ = true := by decide

/-- Readings of 44 n.º 4 d): authorized tillage of 20 % of the parcel is accepted by the authorization-only reading and
rejected by the one requiring also less than 10 %. -/
theorem tillage_readings :
    ∃ d : PastureDuties, tillageOkAuthOnly d = true ∧ tillageOk d = false :=
  ⟨⟨true, true, 20, 100, true, true, true, false, false, false, true, true, 0, 0, true, false, true, false, true,
    false, false, false⟩, by decide, by decide⟩

/-- Duties specific to "Conservação e recuperação da diversidade interespecífica" (47 n.º 3, 53 n.º 3 a)). -/
structure Cutting where
  cutsTargetSpecies : Bool
  sanitary : Bool
  forRegenerationValidatedByELA : Bool

/-- Source: Portaria 232-A/2008 [anexo] art. 47 n.º 3 (vigor 2010-12-11); art. 47 n.º 4 (vigor 2010-12-11); art. 47 n.º 5
(vigor 2010-12-11); art. 47 n.º 7 (vigor 2010-12-11); art. 47 n.º 8 (vigor 2010-12-11); art. 53 n.º 3 (vigor 2010-12-11).
No cutting of the target species except trees sanitarily affected or to drive regeneration patches, validated by the
ELA. -/
def cuttingOk (c : Cutting) : Bool := !c.cutsTargetSpecies || c.sanitary || c.forRegenerationValidatedByELA

structure DiversidadeDuties where
  protectsAdultsAndRegeneration : Bool
  densifies : Bool
  cutting : Cutting
  grazingAccessControlled : Bool
  invasivesEliminated : Bool

structure MatagaisDuties where
  clearedArea : Nat
  candidateArea : Nat
  elaLimit : Option Nat
  sownArea : Nat
  iqfp : Nat
  preservesNativeAndRegeneration : Bool
  grazingDates : List Date

structure MaciciosDuties where
  selectiveFellingKeepsLargest : Bool
  protectsRegeneration : Bool
  fireBreaksCreated : Bool
  densifies : Bool
  grazingAccessControlled : Bool
  noSilvicultureInBreedingSeason : Bool
  pruningDrivesRegeneration : Bool
  cutting : Cutting
  invasivesEliminated : Bool

structure GaleriasDuties where
  manualLocalTillageOnly : Bool
  understoreyManaged : Bool
  bankRecoveryNeededByELA : Bool
  bankRecoveredAndFenced : Bool
  cropAndHerbicideFreeWidthM : Nat
  invasivesEliminated : Bool

structure CorredoresDuties where
  invasivesEliminated : Bool
  protectsAdultsAndRegeneration : Bool
  densifies : Bool
  cutting : Cutting
  grazingAccessControlled : Bool

structure RenatDuties where
  protectsRegeneration : Bool
  pruningDrivesRegeneration : Bool
  densifies : Bool
  cutting : Cutting
  grazingAccessControlled : Bool
  invasivesEliminated : Bool

/-- The duties specific to each of the six forest supports. -/
structure SpecificDuties where
  diversidade : DiversidadeDuties
  matagais : MatagaisDuties
  macicos : MaciciosDuties
  galerias : GaleriasDuties
  corredores : CorredoresDuties
  renaturalizacao : RenatDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 47 n.º 4 (vigor 2010-12-11); art. 53 n.º 3 (vigor 2010-12-11). Clear every year
at least 20 % of the candidate area up to a limit the ELA indicates; if IQFP is at most 2, sow a quarter of the cleared
area with legumes and grasses; preserve native specimens and regeneration; graze only from 15 July of each year. -/
def matagaisOk (d : MatagaisDuties) : Bool :=
  (decide (20 * d.candidateArea ≤ 100 * d.clearedArea) ||
    (match d.elaLimit with | some l => decide (l ≤ d.clearedArea) | none => false)) &&
  (decide (2 < d.iqfp) || decide (d.clearedArea ≤ 4 * d.sownArea)) &&
  d.preservesNativeAndRegeneration &&
  d.grazingDates.all (fun t => decide (715 ≤ t.m * 100 + t.d))

/-- Source: Portaria 232-A/2008 [anexo] art. 47 n.º 3 (vigor 2010-12-11); art. 47 n.º 5 (vigor 2010-12-11); art. 47 n.º 6
(vigor 2010-12-11); art. 47 n.º 7 (vigor 2010-12-11); art. 47 n.º 8 (vigor 2010-12-11); art. 53 n.º 3 (vigor 2010-12-11).
The duties of each support: protection of regeneration and adults, densification where needed, no cutting of the
target species except sanitary or for regeneration, control of grazing access, elimination of invasive species; for
maciços also selective felling, fire breaks and silviculture off the breeding season; for galerias manual local tillage,
managed understorey, bank recovery with fences where the ELA identifies the need, and a strip of at least 10 m from the
watercourse free of crops and herbicide. -/
def specificDutiesMet (s : ForestSupport) (d : SpecificDuties) : Bool :=
  match s with
  | .diversidade =>
    d.diversidade.protectsAdultsAndRegeneration && d.diversidade.densifies && cuttingOk d.diversidade.cutting &&
      d.diversidade.grazingAccessControlled && d.diversidade.invasivesEliminated
  | .matagais => matagaisOk d.matagais
  | .macicos =>
    d.macicos.selectiveFellingKeepsLargest && d.macicos.protectsRegeneration && d.macicos.fireBreaksCreated &&
      d.macicos.densifies && d.macicos.grazingAccessControlled && d.macicos.noSilvicultureInBreedingSeason &&
      d.macicos.pruningDrivesRegeneration && cuttingOk d.macicos.cutting && d.macicos.invasivesEliminated
  | .galerias =>
    d.galerias.manualLocalTillageOnly && d.galerias.understoreyManaged &&
      (!d.galerias.bankRecoveryNeededByELA || d.galerias.bankRecoveredAndFenced) &&
      decide (10 ≤ d.galerias.cropAndHerbicideFreeWidthM) && d.galerias.invasivesEliminated
  | .corredores =>
    d.corredores.invasivesEliminated && d.corredores.protectsAdultsAndRegeneration && d.corredores.densifies &&
      cuttingOk d.corredores.cutting && d.corredores.grazingAccessControlled
  | .renaturalizacao =>
    d.renaturalizacao.protectsRegeneration && d.renaturalizacao.pruningDrivesRegeneration &&
      d.renaturalizacao.densifies && cuttingOk d.renaturalizacao.cutting &&
      d.renaturalizacao.grazingAccessControlled && d.renaturalizacao.invasivesEliminated

/-- Duties of 47 (individual holdings). -/
structure Duties47 where
  general : GeneralDuties
  pipFollowedAndRecorded : Bool
  dl124Complied : Bool
  specific : SpecificDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 47 n.º 1 (vigor 2010-12-11); art. 47 n.º 2 (vigor 2010-12-11); art. 47 n.º 3
(vigor 2010-12-11). The general duties, following the PIP and recording the operations, the forest-fire duties of
Decreto-Lei n.º 124/2006, and those specific to the support. -/
def duties47Met (s : ForestSupport) (d : Duties47) : Bool :=
  generalDutiesMet d.general && d.pipFollowedAndRecorded && d.dl124Complied && specificDutiesMet s d.specific

/-- Duties of 53 (baldios, forest supports). -/
structure Duties53 where
  keepsEligibility : Bool
  followsManagementPlan : Bool
  recordsOperations : Bool
  compartesListUpdatedOn : Date
  annualActivityReport : Bool
  dl124Complied : Bool
  specific : SpecificDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 53 n.º 1 (vigor 2010-12-11); art. 53 n.º 2 (vigor 2010-12-11); art. 53 n.º 3
(vigor 2010-12-11). Keep the eligibility criteria, follow the management plan and record the operations, update the
lists of compartes every year until 31 December of that `year`, write the annual activity report on the ELA's form,
comply with the forest-fire duties of Decreto-Lei n.º 124/2006 and the duties specific to the support. -/
def duties53Met (year : Nat) (s : ForestSupport) (d : Duties53) : Bool :=
  d.keepsEligibility && d.followsManagementPlan && d.recordsOperations && decide (d.compartesListUpdatedOn ≤ ⟨year, 12, 31⟩) &&
    d.annualActivityReport && d.dl124Complied && specificDutiesMet s d.specific

/-- Percurso duties of 50 n.º 2 (shepherd-led herds). -/
structure PercursoDuties where
  followsPercursoPlan : Bool
  herds : List (Herd × Nat)
  accompaniedByShepherd : Bool

/-- Duties of 50. -/
structure Duties50 where
  keepsEligibility : Bool
  followsManagementPlan : Bool
  recordsOperations : Bool
  compartesListUpdatedOn : Date
  annualActivityReport : Bool
  livestockIdentifiedOn : Date
  livestockMilliCN : Nat
  forageArea : Nat
  percurso : Option PercursoDuties

/-- Source: Portaria 232-A/2008 [anexo] art. 50 n.º 1 (vigor 2010-12-11); art. 50 n.º 2 (vigor 2010-12-11). Keep the
eligibility, follow the plan and record the operations, update the lists of compartes and identify the livestock and
the vezeiras until 31 December of the `year`, write the annual report, keep stocking between 0,150 and 1,000 CN/ha of
forage area; whoever takes percurso grazing commitments also follows the percurso plan and accompanies the herds with
a shepherd within the CN limits of `flockOk`. -/
def duties50Met (year : Nat) (d : Duties50) : Bool :=
  d.keepsEligibility && d.followsManagementPlan && d.recordsOperations && decide (d.compartesListUpdatedOn ≤ ⟨year, 12, 31⟩) &&
    d.annualActivityReport && decide (d.livestockIdentifiedOn ≤ ⟨year, 12, 31⟩) &&
    stockingBetween d.livestockMilliCN d.forageArea &&
    (match d.percurso with
     | none => true
     | some p => p.followsPercursoPlan && p.accompaniedByShepherd && p.herds.all (fun h => flockOk h.1 h.2))

/-- The shepherd limits are coherent: 50 CN to 100 CN of bovines, 22,5 CN to 75 CN of small ruminants. -/
theorem flock_limits : flockOk .bovinos 50000 = true ∧ flockOk .bovinos 100001 = false ∧
    flockOk .pequenosRuminantes 22500 = true ∧ flockOk .pequenosRuminantes 75001 = false ∧
    flockOk .pequenosRuminantes 22499 = false := by decide

/-- A herd of 100 CN of bovines in percurso supports a bonus on 333,33 ha (100 CN / 0,3 CN per ha). -/
theorem bonus_area_100CN : bonusArea (ha 1000) 0 100000 = 33333 := by decide

/-- A commitment starts on 1 October: 30 September of the application year is before, 1 October is the first day. -/
theorem commitment_starts_1_october (y : Nat) :
    ¬ (commitmentEffective y ≤ ⟨y, 9, 30⟩) ∧ commitmentEffective y ≤ ⟨y, 10, 1⟩ := by
  have e : commitmentEffective y = ⟨y, 10, 1⟩ := rfl
  rw [e]
  constructor
  · intro h
    have h' : (⟨y, 10, 1⟩ : Date).key ≤ (⟨y, 9, 30⟩ : Date).key := h
    simp only [Date.key] at h'
    omega
  · exact Nat.le_refl _

end Law.Acts.Portaria_232_A_2008.P003
