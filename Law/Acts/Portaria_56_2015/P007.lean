import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 56/2015 (Pagamento Natura and Apoios Zonais de caráter agroambiental), batch 007

## Articles formalized
* art. 2 (definitions with a decidable test: período de retenção by species, culturas permanentes and prados e
  pastagens permanentes (≥ 5 years), superfície agrícola / forrageira, área condicionada tipos 1–3);
* art. 9 (eligibility for the Pagamento Natura: ≥ 1 ha in the area of application);
* art. 11 (commitments: stocking ceilings 3 / 2 / 2 CN per ha, one-year commitment);
* art. 13 (amounts: successive area brackets, pousio ≤ 2 × sown temporary crops, forage counted in full at
  ≥ 0,2 CN/ha of own animals or 0,1 in drought or after force majeure g)–i), rateio);
* art. 17 (five-year commitment, extension by up to 2 years);
* art. 18 (eligibility per support: baldio ≥ 5 ha with plan and 80 % rule, socalcos ≥ 0,2 ha, soutos ≥ 5 trees or
  ≥ 0,5 ha at ≥ 25 trees/ha, cereal-pousio ≥ 1 / 5 / 5 ha with IQFP ≤ 3, drought derogation);
* art. 21 (baldio stocking 0,2–0,6 CN/ha, 0,1 in drought);
* art. 24, 25, 26 (cereal-pousio commitments: rotation shares, stocking, IQFP-triggered contour tillage and strips,
  unweeded strips, 2 % wildlife crops above 50 ha, grazing/tillage ban 15 March – 30 June);
* art. 28 (amounts: brackets, 20 % raise for herds per shepherd within the band, 400 m² per chestnut tree);
* art. 32 (alteration of the application: area increase, 15 working days after the occurrence, cases a)–f));
* art. 33 (extinction without repayment, force majeure list, 15 working-day notice, payment of the year);
* art. 35 (total repayment and extinction: ineligibility, two consecutive years without payment request; 45-day
  deadline for the separate diploma);
* art. 36 (transition of 2011–2013 commitments under Portaria 232-A/2008).

## Units and modelling choices
* Areas are natural numbers of m² (1 ha = 10 000 m²); livestock is in thousandths of a CN (milli-CN); stocking
  densities are milli-CN per ha. "x CN/ha ≤ L" is decided exactly as `cn * 10000 ≤ L * area`.
* Shares ("entre 25 % e 60 %") are compared exactly by cross-multiplication; all bounds are inclusive.
* Days of the year are `(month, day)` pairs compared through `month * 100 + day`.
* Working days (art. 32 n.º 3, 33 n.º 3) are counted with `Law.Prazos.addC` on a holiday calendar `C`
  (parameter; `Law.Prazos.pt` is the national one), start day excluded.
* Facts left to judgment ("parte significativa", "não previsível", "devidamente justificado e aceite", ELA
  authorisations or guidance, location inside the area of application, approval of the plan) are `Bool` inputs.
* The amounts per ha of anexos III and V are missing from the DB ("ver documento original"); the bracket rule of
  art. 13 n.º 2 and 28 n.º 2 is encoded over a bracket table given as a parameter (`tiered`), exact in
  cents·m²/ha (divide by 10 000 for cents; the statute does not say how to round).

## Readings
* Art. 9: "com dimensão igual ou superior a 1 ha" is read as qualifying the whole candidate surface.
* Art. 13 n.º 4 says when forage is counted "na totalidade" but not what happens otherwise; the module returns
  whether the full forage area counts (`forageCountedInFull`), not a partial amount.
* Art. 25 b) / 26 c) "0,6 CN por ha de superfície forrageira e 10 % da superfície de cereal praganoso" is read as a
  ceiling of 0,6 CN per ha of (forage surface + 10 % of the cereal surface) (`steppeStockingOk`).
* Art. 26 d) "entre 20 % e 50 % da superfície de rotação ... e 10 % a 30 % da superfície de pousio" is read as
  cereal 20–50 % and pousio 10–30 % of the rotation surface; "pousio com dois ou mais anos ... entre 5 % e 10 %"
  as a share of the rotation surface, from the 2nd commitment year.
* Art. 28 n.º 3: the band is stated for herds of bovines or of ovines and caprines; a mixed herd is not covered by
  the text and is an explicit input (`mixedHerdQualifies`).
* Art. 2 k): a porco de montanheira is also a suíno; the specific period (15 Nov – 31 Dec) is applied.

## Notes (not findings)
* Art. 11 n.º 1 b) has a cliff at 2 ha: a farm of exactly 2 ha may graze 6 CN, a mountain farm of 2 ha + 1 m² only
  4,0002 CN (`stocking_cliff_2ha`); in other zones above 2 ha the ceiling is per ha of *forage* surface, so a farm
  without forage surface may graze no animals at all (`no_forage_no_grazing`). Policy design, not an error.
* Art. 11 n.º 1 b) counts animals "do próprio ou de terceiro", art. 13 n.º 4 only animals "do próprio": a farm
  grazing only third-party animals complies with art. 11 but does not get forage counted in full
  (`third_party_animals_gap`). Consistent with the text; recorded for the reader.
* Art. 18 n.º 3 waives the minimum cereal share in drought, and anexo V says that then "não há lugar a pagamento"
  (encoded locally, `droughtSubstitutionPaid`): the derogation avoids a breach, not the loss of the payment.
* Art. 18 n.º 1 c) i) (400 m² per tree) implies a density of exactly 25 trees/ha, the minimum density of c) ii)
  (`tree_area_density_25`); art. 28 n.º 5 repeats the 400 m² rule.
* Art. 32 n.º 3 b)–f) and 33 n.º 2 e)–i) cover the same events (`alteration_and_extinction_overlap`); the
  beneficiary may alter or extinguish. Art. 33 n.º 1 subordinates only the emparcelamento case to alteration.
* Art. 32 n.º 1 cites Lei 111/2015 while n.º 3 a) and 33 n.º 1 cite DL 384/88 and 103/90 for the same notion
  (emparcelamento); a drafting divergence after the 2018 amendment of art. 32 that changes no rule here.
* Art. 35 n.º 2 a) (total repayment for any eligibility failure) is general; art. 33 (force majeure, no repayment)
  and art. 36 n.º 2 (no 2015 request: cessation without repayment) are the special rules and prevail.
* Art. 35 n.º 4 and art. 36 are spent at the snapshot (deadline 2015-04-13; PU 2015), kept as rules.

## Findings
None.

## Left out
Art. 2 purely descriptive definitions (atividade agrícola, CN, exploração, IQFP, muro de pedra posta, parcela de
referência, PGF, Rede Natura 2000, socalcos, subparcela); art. 35 n.º 3 (reductions under other legislation);
art. 36 n.º 3 is kept only as the list of covered supports; the amounts of anexos III and V (data gap).
-/

namespace Law.Acts.Portaria_56_2015.P007

open Law

/-! ## Units -/

/-- One hectare in m². -/
def ha : Nat := 10000

/-- Stocking `cn` (milli-CN) on `area` m² is at most `lim` milli-CN per ha. -/
def stockLe (cn area lim : Nat) : Bool := cn * ha ≤ lim * area
/-- Stocking `cn` (milli-CN) on `area` m² is at least `lim` milli-CN per ha. -/
def stockGe (cn area lim : Nat) : Bool := lim * area ≤ cn * ha

/-- `part` is between `lo`% and `hi`% of `whole` (inclusive). -/
def shareIn (part whole lo hi : Nat) : Bool := lo * whole ≤ 100 * part && 100 * part ≤ hi * whole

/-- Day-of-year key. -/
def dk (m d : Nat) : Nat := m * 100 + d

/-! ## Art. 2 — definitions -/

inductive Species | bovine | ovine | caprine | swine | equine | montanheiraPig
  deriving DecidableEq, Repr

/-- Source: Portaria 56/2015 [decreto] art. 2 k) (vigor 2023-02-28). Período de retenção: 1 Jan – 30 Apr for
bovines, ovines, caprines; 1 Jan – 31 Dec for swine and equines; 15 Nov – 31 Dec for porcos de montanheira. -/
def retention : Species → (Nat × Nat) × (Nat × Nat)
  | .bovine | .ovine | .caprine => ((1, 1), (4, 30))
  | .swine | .equine => ((1, 1), (12, 31))
  | .montanheiraPig => ((11, 15), (12, 31))

/-- Source: Portaria 56/2015 [decreto] art. 2 k) (vigor 2023-02-28). Day `(m, d)` lies in the retention period. -/
def inRetention (s : Species) (m d : Nat) : Bool :=
  let ((m1, d1), (m2, d2)) := retention s
  dk m1 d1 ≤ dk m d && dk m d ≤ dk m2 d2

/-- The montanheira period lies inside the general swine period (the porco de montanheira is a suíno). -/
theorem montanheira_within_swine (m d : Nat) :
    inRetention .montanheiraPig m d = true → inRetention .swine m d = true := by
  simp [inRetention, retention, dk]; omega

inductive Cover | arableTemporary | fallow | grass | shrub | permanentCrop | corkOakGrazed
  deriving DecidableEq, Repr

structure Subparcel where
  cover : Cover
  yearsOccupied : Nat       -- years the land has been under this cover
  inRotation : Bool         -- included in the farm's rotation system
  forFeed : Bool            -- destined to animal feeding
  deriving Repr

/-- Source: Portaria 56/2015 [decreto] art. 2 n) (vigor 2023-02-28). Prados e pastagens permanentes: grass ≥ 5 years
outside the rotation, or shrub vegetation. -/
def isPermanentPasture (s : Subparcel) : Bool :=
  (s.cover == .grass && 5 ≤ s.yearsOccupied && !s.inRotation) || s.cover == .shrub

/-- Source: Portaria 56/2015 [decreto] art. 2 f) (vigor 2023-02-28). Culturas permanentes: non-rotational crops
(not pasture) occupying the land five or more years. -/
def isPermanentCrop (s : Subparcel) : Bool :=
  s.cover == .permanentCrop && 5 ≤ s.yearsOccupied && !s.inRotation

/-- Source: Portaria 56/2015 [decreto] art. 2 t) (vigor 2023-02-28). Terras aráveis, including fallow. -/
def isArable (s : Subparcel) : Bool :=
  (s.cover == .arableTemporary || s.cover == .fallow || s.cover == .grass) && !isPermanentPasture s

/-- Source: Portaria 56/2015 [decreto] art. 2 r) (vigor 2023-02-28). Superfície agrícola. -/
def isAgricultural (s : Subparcel) : Bool := isArable s || isPermanentPasture s || isPermanentCrop s

/-- Source: Portaria 56/2015 [decreto] art. 2 s) (vigor 2023-02-28). Superfície forrageira: temporary forage
crops for feed, permanent pasture, and grazed cork-oak undercover. -/
def isForage (s : Subparcel) : Bool :=
  (s.cover == .arableTemporary && s.forFeed) || isPermanentPasture s || s.cover == .corkOakGrazed

/-- Grass for four years outside the rotation is not yet permanent pasture; at five it is. -/
theorem pasture_five_years :
    isPermanentPasture ⟨.grass, 4, false, true⟩ = false ∧ isPermanentPasture ⟨.grass, 5, false, true⟩ = true := by
  decide

/-- Restrictions attached to Natura 2000 conditioned areas. -/
structure Restrictions where
  noAfforestation : Bool
  noIntensification : Bool
  criticalZoneOnly : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 56/2015 [decreto] art. 2 b) c) u) (vigor 2023-02-28). Área condicionada tipo 1 / 2 / 3. -/
def conditionedArea : Nat → Option Restrictions
  | 1 => some ⟨true, false, false⟩
  | 2 => some ⟨true, true, false⟩
  | 3 => some ⟨true, true, true⟩
  | _ => none

/-! ## Art. 9 — eligibility (Pagamento Natura) -/

/-- Source: Portaria 56/2015 [decreto] art. 9 (vigor 2015-10-21). Eligible: a beneficiary of art. 4 applying with a
surface of rainfed temporary crops (incl. fallow), permanent crops or permanent pasture of ≥ 1 ha in the area of art.
8 (without prejudice to art. 13 of DL 159/2014, an input). -/
def natureEligible (isBeneficiary inArea dl159Ok rainfedOrPermanent : Bool) (area : Nat) : Bool :=
  isBeneficiary && dl159Ok && rainfedOrPermanent && inArea && ha ≤ area

/-! ## Art. 11 — commitments (Pagamento Natura) -/

/-- Source: Portaria 56/2015 [decreto] art. 11 n.º 1 b) i)-iii) (vigor 2023-02-28). Stocking ceiling (milli-CN in
the retention period, own or third-party grazing animals): 3 CN/ha of agricultural surface up to 2 ha; above 2 ha,
2 CN/ha of agricultural surface in mountain zones (Portaria 22/2015, n.º 2), 2 CN/ha of forage surface elsewhere. -/
def natureStockingOk (mountain : Bool) (agri forage cn : Nat) : Bool :=
  if agri ≤ 2 * ha then stockLe cn agri 3000
  else if mountain then stockLe cn agri 2000
  else stockLe cn forage 2000

/-- Source: Portaria 56/2015 [decreto] art. 11 n.º 1 a) b) (vigor 2023-02-28). Commitments of n.º 1 (keep
eligibility and stocking) on top of conditionality (art. 5, an input). -/
def natureCommitmentsKept (conditionality eligibility : Bool) (mountain : Bool) (agri forage cn : Nat) : Bool :=
  conditionality && eligibility && natureStockingOk mountain agri forage cn

/-- Source: Portaria 56/2015 [decreto] art. 11 n.º 3 (vigor 2023-02-28). One-year commitment, 1 Jan – 31 Dec of the
application year. -/
def natureCommitmentPeriod (y : Nat) : Date × Date := (⟨y, 1, 1⟩, ⟨y, 12, 31⟩)

/-- Cliff at 2 ha: exactly 2 ha may carry 6 CN, a mountain farm with one more m² cannot carry 4,001 CN. -/
theorem stocking_cliff_2ha :
    natureStockingOk true (2 * ha) 0 6000 = true ∧ natureStockingOk true (2 * ha + 1) 0 4001 = false := by
  decide

/-- Outside mountain zones, above 2 ha and with no forage surface, any grazing animal breaches the ceiling. -/
theorem no_forage_no_grazing (agri cn : Nat) (h : 2 * ha < agri) (hc : 0 < cn) :
    natureStockingOk false agri 0 cn = false := by
  unfold natureStockingOk stockLe ha at *
  rw [if_neg (by omega)]
  simp; omega

/-! ## Art. 13 — amounts (Pagamento Natura) -/

/-- Source: Portaria 56/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Successive application of area brackets:
each bracket `(width m², amount per ha)` is applied to the part of the area falling in it; area beyond the last
bracket is not paid. Result in cents·m²/ha. (The same rule is art. 28 n.º 2.) -/
def tiered : List (Nat × Nat) → Nat → Nat
  | [], _ => 0
  | (w, r) :: bs, a => min a w * r + tiered bs (a - w)

/-- More area never lowers the bracketed amount, for every bracket table. -/
theorem tiered_mono (bs : List (Nat × Nat)) : ∀ a a', a ≤ a' → tiered bs a ≤ tiered bs a' := by
  induction bs with
  | nil => intros; simp [tiered]
  | cons b bs ih =>
    intro a a' h
    obtain ⟨w, r⟩ := b
    simp only [tiered]
    have h1 := ih (a - w) (a' - w) (by omega)
    have h2 : min a w * r ≤ min a' w * r := Nat.mul_le_mul_right _ (by omega)
    omega

/-- Source: Portaria 56/2015 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Fallow is eligible up to twice the surface
sown with temporary crops. -/
def eligibleFallow (fallow sown : Nat) : Nat := min fallow (2 * sown)

/-- Source: Portaria 56/2015 [decreto] art. 13 n.º 4 n.º 5 n.º 7 (vigor 1900-01-01). Rainfed forage surface counts in
full if own grazing animals reach 0,2 CN/ha of forage surface in the retention period (0,1 in recognised severe or
extreme drought), or if the shortfall is due to force majeure of art. 33 n.º 2 g), h) or i). -/
def forageCountedInFull (drought forceMajeureGHI : Bool) (forage ownCn : Nat) : Bool :=
  stockGe ownCn forage (if drought then 100 else 200) || forceMajeureGHI

/-- Source: Portaria 56/2015 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Rateio: if applications exceed the budget,
each amount is reduced in proportion to the excess (floor). -/
def rateio (amount total budget : Nat) : Nat :=
  if total ≤ budget then amount else amount * budget / total

theorem rateio_le (amount total budget : Nat) : rateio amount total budget ≤ amount := by
  unfold rateio; split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    have : amount * budget ≤ amount * total := Nat.mul_le_mul_left _ (by omega)
    rw [Nat.mul_comm total]; exact this

/-- Animals of third parties count for art. 11 but not for art. 13 n.º 4: a 10 ha non-mountain farm with 10 ha of
forage grazed only by 1 CN of third-party animals complies with art. 11 yet does not get forage counted in full. -/
theorem third_party_animals_gap :
    natureStockingOk false (10 * ha) (10 * ha) 1000 = true ∧
    forageCountedInFull false false (10 * ha) 0 = false := by decide

/-! ## Art. 17 — duration (agri-environmental zonal supports) -/

/-- Source: Portaria 56/2015 [decreto] art. 17 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Five-year commitment from 1
January of the application year, extendable by up to 2 years on request and decision; returns the last year
(ending 31 December), or `none` if the requested extension is not allowed. -/
def commitmentLastYear (candYear ext : Nat) (requested decided : Bool) : Option Nat :=
  if ext = 0 then some (candYear + 4)
  else if ext ≤ 2 && requested && decided then some (candYear + 4 + ext)
  else none

theorem commitment_at_most_seven_years (y e : Nat) (r d : Bool) (z : Nat)
    (h : commitmentLastYear y e r d = some z) : z ≤ y + 6 := by
  unfold commitmentLastYear at h
  split at h
  · cases h; omega
  · split at h
    · cases h; rename_i h2; simp at h2; omega
    · cases h

/-! ## Art. 18 — eligibility per support -/

inductive Support
  | baldioPenedaGeres          -- a)
  | socalcosPenedaGeres        -- b)
  | soutosMontesinho           -- c)
  | cerealMontesinhoDouro      -- d)
  | cerealCastroVerde          -- e)
  | cerealOtherSteppe          -- f)
  deriving DecidableEq, Repr

structure Application where
  area : Nat                 -- candidate surface (m²)
  inArea : Bool              -- situated in the area of application
  baldioShareInside : Nat    -- % of the baldio inside the area (n.º 2)
  plan : Bool                -- baldio grazing plan approved by ICNF with grazing component
  wholeTerraces : Bool       -- the whole terraced surface is applied for
  oldTrees : Nat             -- chestnut trees aged ≥ 60
  orchardOld : Bool          -- orchard of chestnuts aged ≥ 60 (option c) ii))
  maxIqfp : Nat              -- highest IQFP of the parcels holding the subparcels

/-- Source: Portaria 56/2015 [decreto] art. 18 n.º 1 c) i) (vigor 2018-05-22). Each chestnut tree counts as 400 m². -/
def treeArea (n : Nat) : Nat := 400 * n

/-- Source: Portaria 56/2015 [decreto] art. 18 n.º 1 n.º 2 (vigor 2018-05-22). Specific eligibility conditions
(beneficiary of art. 4 and DL 159/2014 art. 13 are separate inputs). a) pasture of baldio ≥ 5 ha in the area
(the whole baldio counts if ≥ 80 % is inside) with an approved plan; b) whole terraced surface ≥ 0,2 ha; c) ≥ 5 trees
aged ≥ 60, or an orchard ≥ 0,5 ha of trees aged ≥ 60 with ≥ 25 trees/ha; d) ≥ 1 ha cereal-fallow, IQFP ≤ 3;
e) ≥ 5 ha, IQFP ≤ 3; f) ≥ 5 ha. -/
def supportEligible (s : Support) (a : Application) : Bool :=
  match s with
  | .baldioPenedaGeres => (a.inArea || 80 ≤ a.baldioShareInside) && 5 * ha ≤ a.area && a.plan
  | .socalcosPenedaGeres => a.inArea && a.wholeTerraces && 2000 ≤ a.area
  | .soutosMontesinho =>
      a.inArea && (5 ≤ a.oldTrees ||
        (a.orchardOld && 5000 ≤ a.area && 25 * a.area ≤ a.oldTrees * ha))
  | .cerealMontesinhoDouro => a.inArea && ha ≤ a.area && a.maxIqfp ≤ 3
  | .cerealCastroVerde => a.inArea && 5 * ha ≤ a.area && a.maxIqfp ≤ 3
  | .cerealOtherSteppe => a.inArea && 5 * ha ≤ a.area

/-- Under c) i) the surface of `n` trees has exactly 25 trees per ha: the minimum density of c) ii). -/
theorem tree_area_density_25 (n : Nat) : 25 * treeArea n = n * ha := by
  simp [treeArea, ha]; omega

/-- Source: Portaria 56/2015 [decreto] art. 18 n.º 3 (vigor 2018-05-22). In recognised severe or extreme drought the
rainfed cereal may be replaced by fallow, and the minimum cereal share of art. 24 b), 25 c), 26 d) is waived. -/
def minCerealShareApplies (drought : Bool) : Bool := !drought

/-- Source: Portaria 56/2015 [anexo5] art. Anexo V (vigor 2018-05-22). Where the substitution of art. 18 n.º 3 takes
place there is no payment. -/
def droughtSubstitutionPaid (substituted : Bool) : Bool := !substituted

/-! ## Art. 21 — baldio stocking -/

/-- Source: Portaria 56/2015 [decreto] art. 21 n.º 1 d) n.º 2 (vigor 2018-05-22). Bovines, ovines and caprines of
the compartes grazing, in the retention period, between 0,2 (0,1 in severe or extreme drought) and 0,6 CN per ha of
forage surface. -/
def baldioStockingOk (drought : Bool) (forage cn : Nat) : Bool :=
  stockGe cn forage (if drought then 100 else 200) && stockLe cn forage 600

/-- Source: Portaria 56/2015 [decreto] art. 21 n.º 1 a)-c) (vigor 2018-05-22). The other commitments (plan, lists of
compartes, annual report) as inputs together with the stocking band. -/
def baldioCommitmentsKept (plan lists report drought : Bool) (forage cn : Nat) : Bool :=
  plan && lists && report && baldioStockingOk drought forage cn

/-! ## Art. 24–26 — cereal-fallow rotation commitments -/

/-- Source: Portaria 56/2015 [decreto] art. 24 b) (vigor 1900-01-01). Montesinho-Nogueira / Douro: only rainfed
temporary crops, cereal 25–60 % and fallow ≥ 40 % of the rotation surface (cereal minimum waived in drought, art.
18 n.º 3). -/
def rotationOk24 (drought onlyRainfed : Bool) (rot cereal fallow : Nat) : Bool :=
  onlyRainfed && (if minCerealShareApplies drought then 25 * rot ≤ 100 * cereal else true) &&
    100 * cereal ≤ 60 * rot && 40 * rot ≤ 100 * fallow

/-- With 60 % cereal the fallow must be exactly the remaining 40 %: no room for other crops. -/
theorem rotation24_tight (rot cereal fallow : Nat) (hsum : cereal + fallow ≤ rot)
    (hc : 100 * cereal = 60 * rot) (h : rotationOk24 false true rot cereal fallow = true) :
    100 * fallow = 40 * rot := by
  simp [rotationOk24, minCerealShareApplies] at h; omega

/-- Source: Portaria 56/2015 [decreto] art. 24 d) e) (vigor 1900-01-01). Contour tillage on IQFP > 1; for annual
crops on IQFP = 3 and subparcels > 1 ha, at least two untilled contour strips per ha, each ≥ 5 m wide. -/
def tillage24Ok (iqfp area : Nat) (contour annual : Bool) (strips minWidth : Nat) : Bool :=
  (iqfp ≤ 1 || contour) &&
  (!(annual && iqfp == 3 && ha < area) || (2 * area ≤ strips * ha && 5 ≤ minWidth))

/-- Source: Portaria 56/2015 [decreto] art. 25 b) (vigor 1900-01-01). Castro Verde: bovines, ovines and caprines
grazing in the retention period at most 0,6 CN per ha of (forage surface + 10 % of the cereal surface). Also used
for art. 26 c). -/
def steppeStockingOk (forage cereal cn : Nat) : Bool :=
  cn * ha * 10 ≤ 600 * (10 * forage + cereal)

/-- Source: Portaria 56/2015 [decreto] art. 25 c) (vigor 1900-01-01). Castro Verde: only rainfed temporary crops,
cereal 20–50 % of the rotation surface (minimum waived in drought). -/
def rotationOk25 (drought onlyRainfed : Bool) (rot cereal : Nat) : Bool :=
  onlyRainfed && (if minCerealShareApplies drought then 20 * rot ≤ 100 * cereal else true) &&
    100 * cereal ≤ 50 * rot

/-- Source: Portaria 56/2015 [decreto] art. 25 e) f) (vigor 1900-01-01). Contour tillage on IQFP > 2; for annual
crops on IQFP = 3 and parcels > 1 ha, two untilled contour strips per ha ≥ 5 m wide. -/
def tillage25Ok (iqfp area : Nat) (contour annual : Bool) (strips minWidth : Nat) : Bool :=
  (iqfp ≤ 2 || contour) &&
  (!(annual && iqfp == 3 && ha < area) || (2 * area ≤ strips * ha && 5 ≤ minWidth))

/-- Source: Portaria 56/2015 [decreto] art. 25 h) (vigor 1900-01-01). Parcels under chemical weeding keep unweeded
strips of ≥ 5 % of the total parcel surface. -/
def unweeded25Ok (chemical : Bool) (parcel strips : Nat) : Bool := !chemical || 5 * parcel ≤ 100 * strips

/-- Source: Portaria 56/2015 [decreto] art. 25 i) (vigor 1900-01-01). Farms with committed surface > 50 ha sow at
least 2 % of it with wildlife crops, or less per ELA guidance. Also art. 26 j). -/
def wildlifeCropsOk (committed sown : Nat) (elaAllowsLess : Bool) : Bool :=
  committed ≤ 50 * ha || elaAllowsLess || 2 * committed ≤ 100 * sown

/-- Source: Portaria 56/2015 [decreto] art. 26 d) (vigor 2018-05-22). Other steppe areas: cereal 20–50 % and fallow
10–30 % of the rotation surface; from the 2nd year, fallow of two or more years 5–10 % (cereal minimum waived in
drought). -/
def rotationOk26 (drought : Bool) (year rot cereal fallow oldFallow : Nat) : Bool :=
  (if minCerealShareApplies drought then 20 * rot ≤ 100 * cereal else true) && 100 * cereal ≤ 50 * rot &&
  shareIn fallow rot 10 30 && (year < 2 || shareIn oldFallow rot 5 10)

/-- Source: Portaria 56/2015 [decreto] art. 26 f) (vigor 2018-05-22). Grazing and tillage are banned from 15 March to
30 June, save ELA authorisation. -/
def grazingTillageAllowed26 (m d : Nat) (elaAuthorised : Bool) : Bool :=
  elaAuthorised || !(dk 3 15 ≤ dk m d && dk m d ≤ dk 6 30)

/-- Source: Portaria 56/2015 [decreto] art. 26 g) i) (vigor 2018-05-22). Contour tillage on IQFP > 1; unweeded strips
in chemically weeded parcels at most 12 m wide and ≥ 5 % of the parcel. -/
def fieldOk26 (iqfp : Nat) (contour chemical : Bool) (parcel strips stripWidth : Nat) : Bool :=
  (iqfp ≤ 1 || contour) && (!chemical || (stripWidth ≤ 12 && 5 * parcel ≤ 100 * strips))

/-- Under the adopted reading of 26 d), cereal and fallow never exceed 80 % together: at least 20 % of the rotation
is other rainfed temporary crops when cereal + fallow are part of it. -/
theorem rotation26_other_crops (y rot c f o : Nat) (h : rotationOk26 false y rot c f o = true) :
    100 * (c + f) ≤ 80 * rot := by
  simp [rotationOk26, shareIn, minCerealShareApplies] at h; omega

/-! ## Art. 28 — amounts (zonal supports) -/

/-- Source: Portaria 56/2015 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The herd accompanied by each shepherd is
within 50–100 CN of bovines or 22,5–75 CN of ovines and caprines (milli-CN); mixed herds are not covered by the
text (input). -/
def herdInBand (bov ovcap : Nat) (mixedHerdQualifies : Bool) : Bool :=
  if ovcap = 0 then 50000 ≤ bov && bov ≤ 100000
  else if bov = 0 then 22500 ≤ ovcap && ovcap ≤ 75000
  else mixedHerdQualifies

/-- Source: Portaria 56/2015 [decreto] art. 28 n.º 3 n.º 4 (vigor 1900-01-01). The baldio support on grazed
permanent pasture is raised by 20 % when every shepherd's herd is within the band, or when the band is missed by
force majeure of art. 33 n.º 2 g)-i). Amount in cents, exact ×100 (i.e. hundredths of a cent). -/
def baldioRaisedAmount (base : Nat) (inBand forceMajeureGHI : Bool) : Nat :=
  if inBand || forceMajeureGHI then base * 120 else base * 100

/-- Source: Portaria 56/2015 [decreto] art. 28 n.º 5 (vigor 1900-01-01). Soutos via 18 n.º 1 c) i): each tree is
400 m² for the amount. -/
def soutosPaidArea (trees : Nat) : Nat := 400 * trees

/-! ## Art. 32 — alteration of the application -/

/-- Source: Portaria 56/2015 [decreto] art. 32 n.º 1 n.º 2 (vigor 2018-04-07). At the annual payment request the
area may be increased if, at the application date, it could not be included because of land consolidation (Lei
111/2015) or hydro-agricultural works, as certified by DGADR. -/
def areaIncreaseAllowed (atPaymentRequest blockedConsolidation blockedWorks dgadrCertified : Bool) : Bool :=
  atPaymentRequest && (blockedConsolidation || blockedWorks) && dgadrCertified

inductive AlterationCase
  | consolidationOrExpropriation (unforeseeable : Bool)   -- a)
  | catastrophe (significantPart : Bool)                   -- b)
  | phytosanitary                                          -- c)
  | livestockBuildingsDestroyed (notImputable : Bool)      -- d)
  | epizootic (noNegligence : Bool)                        -- e)
  | theftOrNaturalCauses (cannotReplace : Bool)            -- f)

/-- Source: Portaria 56/2015 [decreto] art. 32 n.º 3 a)-f) (vigor 2018-04-07). The case is one of a)–f) with its
condition met (for a), the unforeseeability is required of the expropriation; a consolidation always qualifies). -/
def alterationCaseOk : AlterationCase → (isExpropriation : Bool) → Bool
  | .consolidationOrExpropriation u, e => !e || u
  | .catastrophe s, _ => s
  | .phytosanitary, _ => true
  | .livestockBuildingsDestroyed n, _ => n
  | .epizootic n, _ => n
  | .theftOrNaturalCauses c, _ => c

/-- Source: Portaria 56/2015 [decreto] art. 32 n.º 3 (vigor 2018-04-07). Alteration without repayment is allowed
if requested up to 15 working days after the occurrence (day numbers, start day excluded). -/
def alterationAllowed (C : Law.Prazos.Cal) (c : AlterationCase) (isExpropriation : Bool)
    (occurrence request : Nat) : Bool :=
  alterationCaseOk c isExpropriation && decide (request ≤ Law.Prazos.addC C.biz occurrence 15)

/-- Fifteen working days always span at least 15 calendar days after the occurrence. -/
theorem alteration_window_ge (C : Law.Prazos.Cal) (s : Nat) : s + 15 ≤ Law.Prazos.addC C.biz s 15 :=
  Law.Prazos.addC_ge _ _ _

/-! ## Art. 33 — extinction of commitments -/

inductive ForceMajeure
  | death                                    -- a)
  | incapacity (start stop : Date)           -- b)
  | familyMember (over3Months significantWork familyFarm : Bool)   -- c)
  | expropriation (significant unforeseeable : Bool)               -- d)
  | catastrophe (significantPart : Bool)     -- e)
  | phytosanitary                            -- f)
  | livestockBuildings (notImputable : Bool) -- g)
  | epizootic (noNegligence : Bool)          -- h)
  | theftOrNaturalCauses (cannotReplace : Bool) -- i)
  | other (accepted : Bool)                  -- "nomeadamente": the list is not exhaustive

/-- Source: Portaria 56/2015 [decreto] art. 33 n.º 2 a)-i) (vigor 1900-01-01). The force-majeure case holds;
for b) the incapacity lasts more than three months (end after start + 3 months). -/
def forceMajeureHolds : ForceMajeure → Bool
  | .death => true
  | .incapacity s e => decide ((Law.Prazos.addMonths s 3).toDays < e.toDays)
  | .familyMember o w f => o && w && f
  | .expropriation s u => s && u
  | .catastrophe s => s
  | .phytosanitary => true
  | .livestockBuildings n => n
  | .epizootic n => n
  | .theftOrNaturalCauses c => c
  | .other a => a

/-- Source: Portaria 56/2015 [decreto] art. 33 n.º 2 g) h) i) (vigor 1900-01-01). The cases referred to by art. 13
n.º 5 and 28 n.º 4 (livestock buildings, epizootic, theft or natural causes). -/
def isGHI : ForceMajeure → Bool
  | .livestockBuildings n | .epizootic n | .theftOrNaturalCauses n => n
  | _ => false

theorem ghi_is_force_majeure (f : ForceMajeure) (h : isGHI f = true) : forceMajeureHolds f = true := by
  cases f <;> simp_all [isGHI, forceMajeureHolds]

/-- Source: Portaria 56/2015 [decreto] art. 33 n.º 1 n.º 2 n.º 5 (vigor 1900-01-01). Commitments end without
repayment: consolidation when alteration under 32 n.º 3 is impossible; a force-majeure case; or the beneficiary's
refusal of an adaptation after a change of mandatory rules (art. 48 of Reg. 1305/2013). -/
def extinctWithoutRepayment (consolidation alterationPossible : Bool) (fm : Option ForceMajeure)
    (refusedAdaptation : Bool) : Bool :=
  (consolidation && !alterationPossible) || (match fm with | some f => forceMajeureHolds f | none => false) ||
  refusedAdaptation

/-- Source: Portaria 56/2015 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Force majeure is communicated in writing to
IFAP within 15 working days of the occurrence, or later if duly justified and accepted. -/
def forceMajeureNoticeOk (C : Law.Prazos.Cal) (occurrence notice : Nat) (justifiedAccepted : Bool) : Bool :=
  decide (notice ≤ Law.Prazos.addC C.biz occurrence 15) || justifiedAccepted

/-- Source: Portaria 56/2015 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Where commitments could not be respected
because of n.ºs 1–2, the full payment of that year is kept if the payment request was submitted. -/
def keepsFullYearPayment (fmOrConsolidation paymentRequested : Bool) : Bool :=
  fmOrConsolidation && paymentRequested

/-- The same event (e.g. phytosanitary problems) qualifies both for alteration (32 n.º 3 c)) and for extinction
(33 n.º 2 f)). -/
theorem alteration_and_extinction_overlap :
    alterationCaseOk .phytosanitary false = true ∧
    extinctWithoutRepayment false false (some .phytosanitary) false = true := by decide

/-! ## Art. 35 — reduction or exclusion -/

/-- Source: Portaria 56/2015 [decreto] art. 35 n.º 2 b) (vigor 1900-01-01). No payment request in two consecutive
years (list of years of the commitment, `true` = request submitted). -/
def twoConsecutiveMissing : List Bool → Bool
  | a :: b :: rest => (!a && !b) || twoConsecutiveMissing (b :: rest)
  | _ => false

/-- Source: Portaria 56/2015 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Total repayment and extinction: failure of
any eligibility criterion, or no payment request in two consecutive years. -/
def totalRepayment (eligibilityFailed : Bool) (requests : List Bool) : Bool :=
  eligibilityFailed || twoConsecutiveMissing requests

/-- Missing every other year never triggers n.º 2 b). -/
theorem alternate_missing_ok : totalRepayment false [true, false, true, false, true] = false := by decide

/-- Source: Portaria 56/2015 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Separate diploma on breaches due within 45
days of publication of the portaria (DR of 2015-02-27). -/
def breachDiplomaDeadline : Date := Date.addDays ⟨2015, 2, 27⟩ 45

theorem breachDiplomaDeadline_eq : breachDiplomaDeadline = ⟨2015, 4, 13⟩ := by decide

/-! ## Art. 36 — transition -/

inductive TransitionOutcome | newRegime | ceasesWithoutRepayment | notCovered
  deriving DecidableEq, Repr

inductive OldSupport
  | baldioPenedaGeres | socalcosPenedaGeres | cerealMontesinho | soutosMontesinho
  | cerealDouro | cerealTejo | cerealNaturaAlentejo
  deriving DecidableEq, Repr

/-- Source: Portaria 56/2015 [decreto] art. 36 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Commitments taken in 2011–2013
under Portaria 232-A/2008 for a support listed in n.º 3 continue under this portaria to their end if the supported
agricultural surface falls by no more than 10 % and the payment request is in the PU 2015; without that request they
cease without repayment. A reduction above 10 % is outside the transition (the text says nothing more). -/
def transition (commitYear : Nat) (_s : OldSupport) (origArea newArea : Nat) (pu2015 : Bool) : TransitionOutcome :=
  if commitYear < 2011 || 2013 < commitYear then .notCovered
  else if !pu2015 then .ceasesWithoutRepayment
  else if 100 * (origArea - newArea) ≤ 10 * origArea then .newRegime
  else .notCovered

theorem transition_10pct :
    transition 2012 .cerealDouro 100000 90000 true = .newRegime ∧
    transition 2012 .cerealDouro 100000 89999 true = .notCovered := by decide

end Law.Acts.Portaria_56_2015.P007
