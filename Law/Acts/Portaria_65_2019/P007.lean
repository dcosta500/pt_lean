import Law.Common

/-!
# Portaria 65/2019 — controlled-cost housing (habitação de custos controlados), batch 007

## Articles formalized ([decreto])
2 (definitions with a decidable content: b) gross area with 50 % of cantilevered balconies, d) promotion cost as
the sum of its components, e) / g) the 70 % threshold for HCC buildings and developments), 5 (alterations of the
art. 4 area ceilings: +12 % / +6 %, justified cases, rehabilitation), 6 (development-wide ceiling +6 % / +3 %),
8 (CP formula, VT formula, CS +10 % in ARU, CR, CO, CT, CL floor 1,1), 8-A (CP up to +20 %), 9 (CS: index base
100 = 785 €), 10 (CS up to +15 % for environmental certification), 11 (CPa = 50 % CP, per-unit caps 28/30/20/6),
12 (maximum sale price, +2,5 % cooperative / +6 % private), 12-A (exception for transfers under Lei 56/2023),
13 (complementary equipment), 14 (commerce and services, 80 %), 16 (25 / 90-year allocation, sale-to-rent allowed),
16-A (caducity of the art. 15-A certification), 23 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent (`Rate`, 1 % = 1000). The dimensionless coefficients
  of art. 8 (CR, CO, CT, CL) and the INE indices (art. 8 CA, art. 9) are in thousandths (1,20 = 1200;
  index 100 = 100000). Areas are in cm² (1 m² = 10000) so that the "50 %" of art. 2 b) and the caps of art. 11
  are exact up to one cm². Integer division truncates; the Portaria states no rounding rule.
* The art. 4 table of area ceilings is "(ver documento original)" in the DB: arts. 5 and 6 take the art. 4
  ceiling(s) as inputs.
* Art. 8 / 10: the text does not say how the ARU +10 % and the certification majoration (up to 15 %) combine.
  Main reading: additive on CS (`csMajorado`); the compounding reading is `csMajoradoComposto`, and
  `cs_readings_differ` gives a case where they part.
* Art. 8: CO, CT (direito de superfície) and the art. 10 / 8-A majorations are IHRU / external values; we take
  them as inputs and clamp them to the ranges stated in the text (CO in [1; 1,20], CT in [0; 0,8], ≤ 15 %,
  ≤ 20 %). CL below 1,1 is raised to 1,1 ("com o valor mínimo de 1,1").
* Art. 12: "produto do CP e CPa ... pela área bruta da habitação e das suas partes acessórias" is read together
  with art. 11, so each accessory part enters at its capped cost. The text gives majorations only for cooperative
  (2,5 %) and private (6 %) promotion; other promoters (public, municipal) get none.
* Art. 12-A: the three conditions (transfer of housing built for affordable rent under Lei 56/2023 art. 5 n.º 1,
  leases safeguarded, allocation kept) are Bool inputs; when all hold, no maximum price applies (`none`).
* Art. 16: which of the 25 / 90-year periods applies ("consoante os casos") is not stated here: input. Years are
  counted as calendar anniversaries (`addYears`; a 29 February start is not normalised).
* Art. 16-A a): contracts concluded on the first anniversary of the licence are in time.

## Notes (not findings)
* Art. 5 b) has no numeric ceiling: once IHRU accepts a justified case for a residential unit, any area passes
  art. 5 (`art5_justified_uncapped`); the development-wide ceiling of art. 6 still applies.
* Art. 6 caps the whole development at +6 % (multi) / +3 % (uni) over the plain art. 4 ceilings, while art. 5 a)
  lets single homes go +12 % / +6 %: not every home can use the full art. 5 a) increase
  (`art5_full_increase_breaks_art6`). This reads as an intended aggregate cap, not a conflict.
* Art. 11: the per-unit caps act as implied maximum areas (28 / 30 / 20 / 6 m²); area above the cap adds no cost
  (`custoParte_flat_above_cap`). An individual garage (20) is capped below a box in a collective garage (30).
* Art. 8: without the CL floor, VT would be negative for CL < 230/270 (`vt_negative_without_floor`); with it,
  VT ≥ 0 always (`vt_nonneg`).
* Art. 16-A b) excepts "as situações previstas na parte final do artigo anterior" (sale-to-rent, art. 16); housing
  certified under art. 15-A is already for rent, so that exception has no case to bite on here. Harmless.
* Art. 16 counts the period from completion of works; art. 16-A a) counts one year from the use licence.

## Findings
None.

## Left out
Definitions a), c), f), h)-l) of art. 2 (classificatory, no computation); the IHRU dispatch criteria for CO;
the content of CIMT art. 13 / CIMI art. 42 / DL 68/2019 / Lei 56/2023 / DL 18/2008 beyond what these articles say.
-/

namespace Law.Acts.Portaria_65_2019.P007

open Law

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 65/2019 [decreto] art. 2 b) (vigor 2024-02-24). Gross housing area (cm²): area inside the outer
perimeter / party-wall axis, plus recessed private balconies, plus 50 % of cantilevered balconies, plus the share of
common spaces. -/
def areaBrutaHabitacao (fogo varandasRecuadas varandasBalancadas quotaComum : Nat) : Nat :=
  fogo + varandasRecuadas + varandasBalancadas / 2 + quotaComum

/-- Components of the promotion cost (cents). -/
structure CustoPromocao where
  /-- i) resources directly incorporated in the works -/
  trabalhos : Cents
  /-- ii) other construction costs (site, contractor structure) -/
  outrosConstrucao : Cents
  /-- iii) land, infrastructure, design, certification, supervision, administration, financing, taxes (VAT) -/
  terrenoEOutros : Cents

/-- Source: Portaria 65/2019 [decreto] art. 2 d) (vigor 2024-02-24). Promotion cost = total of the charges
i) + ii) + iii). -/
def CustoPromocao.total (c : CustoPromocao) : Cents :=
  c.trabalhos + c.outrosConstrucao + c.terrenoEOutros

/-- Source: Portaria 65/2019 [decreto] art. 2 e) (vigor 2024-02-24). A building is a controlled-cost housing
building iff HCC housing + its accessory parts is at least 70 % of its total gross area. -/
def edificioCustosControlados (areaHCC areaAcessorias areaTotal : Nat) : Bool :=
  70 * areaTotal ≤ 100 * (areaHCC + areaAcessorias)

/-- Source: Portaria 65/2019 [decreto] art. 2 g) (vigor 2024-02-24). A development is a controlled-cost housing
development iff the sum of HCC housing + accessory parts is at least 70 % of its total gross area. -/
def empreendimentoCustosControlados (somaHCC somaAcessorias areaTotal : Nat) : Bool :=
  70 * areaTotal ≤ 100 * (somaHCC + somaAcessorias)

/-! ## Arts. 5 and 6 — area ceilings -/

inductive Tipo where
  | multifamiliar
  | unifamiliar
  deriving DecidableEq, Repr

/-- Grounds for altering the art. 4 ceiling. -/
inductive Fundamento where
  /-- no alteration -/
  | nenhum
  /-- a) project requirements -/
  | exigenciasProjeto
  /-- b) justified by the promoter and accepted by IHRU, for a residential unit -/
  | fundamentado (unidadeResidencial aceiteIHRU : Bool)
  /-- c) rehabilitation keeping existing areas incompatible with the ceiling -/
  | reabilitacao (areaExistente : Nat) (intervencaoReabilitacao : Bool)

/-- Source: Portaria 65/2019 [decreto] art. 5 a) (vigor 2024-02-24). Maximum increase for project requirements:
12 % in multifamily buildings, 6 % in single-family homes (milli-percent). -/
def acrescimoProjeto : Tipo → Rate
  | .multifamiliar => 12000
  | .unifamiliar => 6000

/-- Source: Portaria 65/2019 [decreto] art. 5 (vigor 2024-02-24). Whether a home's gross area complies with the
art. 4 ceiling `limite`, as altered on ground a), b) or c). -/
def cumpreArt5 (t : Tipo) (limite area : Nat) : Fundamento → Bool
  | .nenhum => area ≤ limite
  | .exigenciasProjeto => 100000 * (area : Int) ≤ (100000 + acrescimoProjeto t) * limite
  | .fundamentado ur ok => (ur && ok) || area ≤ limite
  | .reabilitacao ex reab => area ≤ limite || (reab && area ≤ ex)

/-- Source: Portaria 65/2019 [decreto] art. 6 (vigor 2024-02-24). Development-wide tolerance over the sum of the
art. 4 ceilings: 6 % multifamily, 3 % single-family. -/
def toleranciaEmpreendimento : Tipo → Rate
  | .multifamiliar => 6000
  | .unifamiliar => 3000

/-- Source: Portaria 65/2019 [decreto] art. 6 (vigor 2024-02-24). The development's gross housing area may not
exceed the sum of the art. 4 ceilings of its homes' typologies by more than the tolerance. -/
def cumpreArt6 (t : Tipo) (somaLimites areaTotal : Nat) : Bool :=
  100000 * (areaTotal : Int) ≤ (100000 + toleranciaEmpreendimento t) * somaLimites

/-- Art. 5 b): once IHRU accepts a justified case for a residential unit, art. 5 sets no numeric ceiling. -/
theorem art5_justified_uncapped (t : Tipo) (limite area : Nat) :
    cumpreArt5 t limite area (.fundamentado true true) = true := by
  simp [cumpreArt5]

/-- Arts. 5 a) / 6: if every home of a development used the full art. 5 a) increase (total = 112 % resp. 106 % of
the sum of ceilings), the development breaks art. 6. -/
theorem art5_full_increase_breaks_art6 (t : Tipo) (somaLimites areaTotal : Nat) (h0 : 0 < somaLimites)
    (hfull : 100000 * (areaTotal : Int) = (100000 + acrescimoProjeto t) * somaLimites) :
    cumpreArt6 t somaLimites areaTotal = false := by
  cases t <;> simp [cumpreArt6, toleranciaEmpreendimento, acrescimoProjeto] at * <;> omega

/-! ## Arts. 8, 9, 10 — promotion cost per m² (CP) -/

/-- Source: Portaria 65/2019 [decreto] art. 9 (vigor 1900-01-01). Reference cost CS (cents/m²): index of new-housing
construction cost (base 2021), base 100 = 785 €; index in thousandths. -/
def csBase (indiceMilli : Nat) : Cents :=
  78500 * (indiceMilli : Int) / 100000

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). CS is increased by 10 % when the works are in an
urban rehabilitation area (ARU). -/
def majoracaoARU (emARU : Bool) : Rate := if emARU then 10000 else 0

/-- Source: Portaria 65/2019 [decreto] art. 10 (vigor 1900-01-01). CS is increased by up to 15 % for a building /
home certified under an environmental scheme recognised by IHRU; IHRU sets the rate per class (input, clamped). -/
def majoracaoAmbiental (certificado : Bool) (taxaIHRU : Nat) : Rate :=
  if certificado then min (taxaIHRU : Int) 15000 else 0

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). CS with its majorations, additive reading. -/
def csMajorado (cs : Cents) (emARU certificado : Bool) (taxaIHRU : Nat) : Cents :=
  cs * (100000 + majoracaoARU emARU + majoracaoAmbiental certificado taxaIHRU) / 100000

/-- Alternative reading of arts. 8 / 10: the two majorations compound. -/
def csMajoradoComposto (cs : Cents) (emARU certificado : Bool) (taxaIHRU : Nat) : Cents :=
  cs * (100000 + majoracaoARU emARU) * (100000 + majoracaoAmbiental certificado taxaIHRU) / 10000000000

/-- The two readings of the stacked CS majorations differ: CS 1 000 €, ARU, top class: 1 250 € vs 1 265 €. -/
theorem cs_readings_differ :
    csMajorado 100000 true true 15000 = 125000 ∧ csMajoradoComposto 100000 true true 15000 = 126500 := by
  decide

inductive Regiao where
  | continente
  | regiaoAutonoma
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). Regional coefficient CR: 1 mainland, 1,20 Madeira
and Azores (thousandths). -/
def cr : Regiao → Int
  | .continente => 1000
  | .regiaoAutonoma => 1200

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). Operational coefficient CO, set by IHRU case by
case between 1 and 1,20 (input clamped to that range, thousandths). -/
def co (fixadoIHRU : Nat) : Int := min (max (fixadoIHRU : Int) 1000) 1200

inductive Titularidade where
  | propriedadePlena
  /-- direito de superfície, CT as given by CIMT art. 13 f)-h) (input, thousandths) -/
  | direitoSuperficie (ctMilli : Nat)

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). Land-tenure coefficient CT: 1 for full ownership,
between 0 and 0,8 for direito de superfície. -/
def ct : Titularidade → Int
  | .propriedadePlena => 1000
  | .direitoSuperficie c => min (c : Int) 800

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). Location coefficient CL (CIMI art. 42), with
minimum 1,1 (thousandths). -/
def cl (clCIMI : Nat) : Int := max (clCIMI : Int) 1100

/-- VT formula with a raw CL, no floor: `(CL × 270 − 230) × CA / 100`, cents. -/
def vtRaw (clMilli : Int) (caMilli : Nat) : Cents :=
  (clMilli * 270 - 230000) * caMilli / 1000000

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). Land value VT = (CL × 270 − 230) × CA / 100
(cents/m²), CL floored at 1,1, CA = INE house-price index (thousandths). -/
def vt (clCIMI caMilli : Nat) : Cents := vtRaw (cl clCIMI) caMilli

/-- Source: Portaria 65/2019 [decreto] art. 8 (vigor 1900-01-01). CP = CS × 1,30 × CR × CO + VT × CT (cents/m²),
`cs` already majorated (`csMajorado`). -/
def cp (cs : Cents) (r : Regiao) (coIHRU : Nat) (vtVal : Cents) (tit : Titularidade) : Cents :=
  cs * 1300 * cr r * co coIHRU / 1000000000 + vtVal * ct tit / 1000

/-- Art. 8: thanks to the CL floor, VT is never negative. -/
theorem vt_nonneg (clCIMI caMilli : Nat) : 0 ≤ vt clCIMI caMilli := by
  unfold vt vtRaw cl
  apply Int.ediv_nonneg _ (by decide)
  apply Int.mul_nonneg _ (Int.natCast_nonneg _)
  omega

/-- Without the CL floor, VT would be negative for low CL (CL 0,8, CA 100: −32 €/m²). -/
theorem vt_negative_without_floor : vtRaw 800 100000 < 0 := by decide

/-- Source: Portaria 65/2019 [decreto] art. 8-A (vigor 2025-07-12). CP may be increased by up to 20 % for HCC
whose contract was awarded under DL 18/2008 art. 70 n.º 6 (eligibility and rate are inputs, rate clamped). -/
def cpArt8A (cpVal : Cents) (adjudicadaArt70n6 : Bool) (taxa : Nat) : Cents :=
  if adjudicadaArt70n6 then cpVal * (100000 + min (taxa : Int) 20000) / 100000 else cpVal

/-! ## Art. 11 — accessory parts -/

inductive Acessoria where
  | lugarGaragemColetiva
  | boxeGaragemColetiva
  | garagemIndividual
  | arrecadacao
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2019 [decreto] art. 11 (vigor 1900-01-01). CPa = 50 % of the CP of the building's homes. -/
def cpa (cpVal : Cents) : Cents := cpVal * 50000 / 100000

/-- Source: Portaria 65/2019 [decreto] art. 11 a)-d) (vigor 1900-01-01). Per-unit cap factor: CPa × 28 / 30 / 20 / 6. -/
def fatorLimite : Acessoria → Nat
  | .lugarGaragemColetiva => 28
  | .boxeGaragemColetiva => 30
  | .garagemIndividual => 20
  | .arrecadacao => 6

/-- Source: Portaria 65/2019 [decreto] art. 11 (vigor 1900-01-01). Promotion cost of one accessory unit of gross
area `area` (cm²): CPa × area, not exceeding CPa × factor. -/
def custoParte (cpVal : Cents) (k : Acessoria) (area : Nat) : Cents :=
  cpa cpVal * (min area (fatorLimite k * 10000) : Nat) / 10000

/-- Art. 11: above the cap, extra area adds nothing; the cap is an implied maximum area. -/
theorem custoParte_flat_above_cap (cpVal : Cents) (k : Acessoria) (area : Nat)
    (h : fatorLimite k * 10000 ≤ area) :
    custoParte cpVal k area = custoParte cpVal k (fatorLimite k * 10000) := by
  unfold custoParte
  rw [Nat.min_eq_right h, Nat.min_self]

/-! ## Arts. 12-14 — maximum sale prices -/

inductive Promotor where
  | cooperativo
  | privado
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2019 [decreto] art. 12 (vigor 1900-01-01). Majoration: 2,5 % cooperative, 6 % private,
none otherwise. -/
def majoracaoPromotor : Promotor → Rate
  | .cooperativo => 2500
  | .privado => 6000
  | .outro => 0

/-- Source: Portaria 65/2019 [decreto] art. 12 (vigor 1900-01-01). Maximum sale price of a home: (CP × gross housing
area + Σ accessory parts at CPa, capped per art. 11) × (1 + majoration). Areas in cm². -/
def precoMaxHabitacao (cpVal : Cents) (areaHab : Nat) (partes : List (Acessoria × Nat)) (p : Promotor) : Cents :=
  let base := cpVal * areaHab / 10000 + (partes.map fun x => custoParte cpVal x.1 x.2).foldl (· + ·) 0
  base * (100000 + majoracaoPromotor p) / 100000

/-- Source: Portaria 65/2019 [decreto] art. 12-A (vigor 1900-01-01). The art. 12 maximum does not apply to transfers
of housing built for affordable rent under Lei 56/2023 art. 5 n.º 1, provided leases in force are safeguarded and the
allocation to affordable rent is kept for the 25 / 90-year period; `none` = no maximum price. -/
def precoMaxAplicavel (preco : Cents) (transmissaoLei56 contratosSalvaguardados afetacaoMantida : Bool) :
    Option Cents :=
  if transmissaoLei56 && contratosSalvaguardados && afetacaoMantida then none else some preco

/-- Source: Portaria 65/2019 [decreto] art. 13 (vigor 1900-01-01). Maximum sale price of complementary equipment:
gross area × CP, plus the promoter majoration. -/
def precoMaxEquipamento (cpVal : Cents) (area : Nat) (p : Promotor) : Cents :=
  cpVal * area * (100000 + majoracaoPromotor p) / 1000000000

/-- Source: Portaria 65/2019 [decreto] art. 14 (vigor 1900-01-01). Maximum sale price of commerce and services space:
80 % of gross area × CP, plus the promoter majoration. -/
def precoMaxComercio (cpVal : Cents) (area : Nat) (p : Promotor) : Cents :=
  cpVal * area * 80000 * (100000 + majoracaoPromotor p) / 100000000000000

/-- Arts. 12-14: the majorations order the promoters: other ≤ cooperative ≤ private, for any nonneg base. -/
theorem majoracao_ordem (base : Cents) (h : 0 ≤ base) :
    base * (100000 + majoracaoPromotor .outro) / 100000
      ≤ base * (100000 + majoracaoPromotor .cooperativo) / 100000 ∧
    base * (100000 + majoracaoPromotor .cooperativo) / 100000
      ≤ base * (100000 + majoracaoPromotor .privado) / 100000 := by
  simp only [majoracaoPromotor]
  constructor <;> apply Int.ediv_le_ediv (by decide) <;> apply Int.mul_le_mul_of_nonneg_left (by decide) h

/-! ## Arts. 16 and 16-A — allocation period and caducity -/

/-- Calendar anniversary (29 February not normalised). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

inductive Periodo where
  | anos25
  | anos90
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2019 [decreto] art. 16 (vigor 1900-01-01). Minimum allocation period: 25 or 90 years,
"consoante os casos" (input). -/
def anos : Periodo → Nat
  | .anos25 => 25
  | .anos90 => 90

/-- Source: Portaria 65/2019 [decreto] art. 16 (vigor 1900-01-01). End of the allocation / price-limit period,
counted from completion of construction or rehabilitation works. -/
def fimAfetacao (conclusaoObras : Date) (p : Periodo) : Date := addYears conclusaoObras (anos p)

inductive Destino where
  | venda
  | arrendamento
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2019 [decreto] art. 16 (vigor 1900-01-01). During the period the allocation is binding, but
homes for sale may be turned to rent. -/
def mudancaPermitida (conclusaoObras hoje : Date) (p : Periodo) (de para : Destino) : Bool :=
  !(hoje < fimAfetacao conclusaoObras p) || de == para || (de == .venda && para == .arrendamento)

/-- Facts relevant to art. 16-A. -/
structure FactosCertificacao where
  licencaUtilizacao : Date
  /-- date the leases were concluded under DL 68/2019, if they were -/
  contratosDL68 : Option Date
  /-- the homes were given a destination other than the certified one -/
  destinoDiferente : Bool
  /-- that change is the sale-to-rent case of art. 16, final part -/
  excecaoArt16 : Bool
  /-- date the homes were withdrawn from the art. 15-A rental regime, if they were -/
  desafetacao : Option Date
  conclusaoObras : Date
  periodo : Periodo

/-- Source: Portaria 65/2019 [decreto] art. 16-A a)-c) (vigor 1900-01-01). The art. 15-A certification lapses if
a) leases under DL 68/2019 are not concluded within one year of the use licence, b) a different destination is
given (save art. 16 final part), or c) the homes leave the rental regime before the art. 16 period ends. -/
def caduca (f : FactosCertificacao) (hoje : Date) : Bool :=
  let prazoA := addYears f.licencaUtilizacao 1
  let a := match f.contratosDL68 with
    | some d => prazoA < d
    | none => prazoA < hoje
  let b := f.destinoDiferente && !f.excecaoArt16
  let c := match f.desafetacao with
    | some d => d < fimAfetacao f.conclusaoObras f.periodo
    | none => false
  a || b || c

/-- Art. 16-A c): leaving the rental regime once the art. 16 period is over never triggers caducity by itself. -/
theorem desafetacao_apos_periodo_ok (f : FactosCertificacao) (hoje d : Date)
    (hc : f.contratosDL68 = some f.licencaUtilizacao) (hb : f.destinoDiferente = false)
    (hd : f.desafetacao = some d) (hfim : ¬ d < fimAfetacao f.conclusaoObras f.periodo) :
    caduca f hoje = false := by
  have ha : ¬ addYears f.licencaUtilizacao 1 < f.licencaUtilizacao := by
    show ¬ Date.key _ < Date.key _; simp only [addYears, Date.key]; omega
  simp [caduca, hc, hb, hd, hfim, ha]

/-! ## Art. 23 — entry into force -/

/-- Source: Portaria 65/2019 [decreto] art. 23 (vigor 1900-01-01). Entry into force thirty days after publication
(DR 2019-02-19). -/
def entradaEmVigor : Date := Date.addDays ⟨2019, 2, 19⟩ 30

/-- Art. 23: thirty days after 19 February 2019 is 21 March 2019. -/
theorem entradaEmVigor_eq : entradaEmVigor = ⟨2019, 3, 21⟩ := by decide

end Law.Acts.Portaria_65_2019.P007
