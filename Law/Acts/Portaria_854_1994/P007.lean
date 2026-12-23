import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 854/1994 (early retirement aid for farmers — cessação antecipada da actividade agrícola), part 7

## Articles formalized
Corpo: 3 (access conditions of the farmer, incl. lessee rule n.º 3–4 and the one-unidade-de-cultura floor per
transferee n.º 5), 4 (commitments: cessation within 6 months of approval, January declaration, pension request 3 months
ahead), 5 (self-consumption reserve), 6 (joint aid to farmer and spouse / equiparado), 7 (conditions on the new holder),
8 (non-agricultural holder: 10-year commitment), 9 (amount: base indemnity, per-hectare premiums, monthly cap,
weighting, consolidation premium, 15-year schedule with 10 pp yearly decrease, survivors, pension complement),
10 (aid to family members and workers), 11 (251,2 ECU/month, ≤ 10 years, ≤ 2 per holding), 13 (agency subsidy:
≤ 43 470,3 ECU per technician in 5 equal yearly instalments), 21 n.º 3 (application at the latest one year before
the normal retirement age), 22 (60 + 45 working-day decision periods), 23 n.º 2 (contract within 20 working days),
24 (payment start within 2 months of the communication; aid due from the month after cessation).
Triaged: none (21 n.º 1–2, 23 n.º 1 and 24 n.º 1 are procedural paragraphs of articles that also carry a rule).

## Modelling choices and readings
* Money is `Cents` of ECU; areas are square metres (1 ha = 10 000 m²); per-hectare amounts are floored to the cent.
* The normal retirement age (`idadeReforma`), the *unidade de cultura* (`uc`, m², set regionally) and the *prazo de
  garantia* are parameters. Whether the contribution record "permite completar, ao atingir os 70 anos [or the normal
  retirement age], o prazo de garantia" is a `Bool` input; the 60-month floor is numeric.
* Ages are whole years at the cessation date. "Pelo menos 55 anos e não tenham atingido a idade normal de reforma" is
  `55 ≤ idade < idadeReforma`. Art. 7 c) "idade máxima de 55 ou 50 anos, consoante ... situada ou não em região
  desfavorecida" is `idade ≤ 55` in a less-favoured area, `≤ 50` elsewhere, no limit in a consolidation perimeter.
* 3 n.º 1 d): 1 unidade de cultura in RAN, 2 outside; half of that inside a consolidation perimeter.
* 3 n.º 1 e)/f): "redução/aumento em mais de 15%" is measured against the area 12 months before the application.
* 3 n.º 1 g) and n.º 2: the alternatives i)–iii) are open only outside consolidation perimeters and when no farmer is
  interested; iii) (keeping ownership for non-agricultural use) is read together with art. 8, which binds a farmer who
  keeps ownership; transmission to the land reserve is open only inside a perimeter.
* 3 n.º 3: "por ordem de preferência" is read as: b) only when a) is not achievable (`aViavel = false`).
* 4 c) "três meses antes" is read as "at the latest three months before" the entitlement date;
  21 n.º 3 likewise as at the latest one year before reaching the normal retirement age. Both are
  counted back from that date (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or
  the end of that month.
* 7 f): i) the increase must be ≥ 15 % of the new holder's own farm area *or* of the transmitted farm (the text gives
  both bases with "ou"); ii) and iii) "em pelo menos 15%" are read against the transmitted farm. UDE in tenths.
* 9: annual amount = base (2 656,5 or, art. 6, 4 347 ECU) + 289,8 ECU/ha irrigated/vineyard/orchard + 72,5 ECU/ha dry
  ("acrescida" read as applying to both bases); the n.º 3 weighting (an input, milli-percent) is applied to the annual
  amount, the result divided by 12 and capped at 555,5 / 694,3 ECU per month; the n.º 5 schedule factor is applied to
  the capped instalment (years 1–10: 100 %; 11–15: 90, 80, 70, 60, 50 %); the n.º 4 consolidation premium is added to
  the first instalment outside the cap. n.º 7 complement = max(0, aid − pension − additional amount); n.º 6 survivors
  receive max(0, aid − survivor's pension).
* Working-day periods (22, 23) use `Law.Prazos.addC` over an arbitrary calendar `Cal` (`C.biz`), start day excluded.

## Notes (not findings)
* 3 n.º 2 says «Sem prejuízo do disposto na alínea f) do número anterior» about transmission of the holding; f) is
  the area-increase rule, the transmission rule is g). The target is clear; nothing changes.
* 13 n.º 1 says «A ajuda referida no número anterior», but it is n.º 1; the aid is that of art. 12 (agencies).
  Likewise 24 n.º 1 «contrato referido no número anterior» means the contract of art. 23 n.º 2.
* 7 n.º 2 DB text contains a garbled sequence after «85/377/CEE» (DB artefact).
* 9 n.º 3 gives no reference age from which the years of the weighting are counted.
* `ponderacao_leituras_diferem` compares pairs of whole rates, (2, 5), (5, 3) and (2, 3). None is
  the pair of 9 n.º 3 (2,5 and 3), which `ponderacao` cannot take: its rates are whole points.
* 9 n.º 4: the 2 052,8 ECU cap binds from 49 997 m² (≈ 5 ha) on (`premioEmparcelamento_cap_iff`).
* 9 n.º 5: the 15-year schedule pays the equivalent of 13,5 years (`fatorAno_total`); the monthly caps are never
  reached without per-hectare premiums (`cap_nao_atingido_sem_hectares`).
* 13: the maximum splits exactly into 5 × 8 694,06 ECU (`art13_prestacao_max_exata`).

## Findings
* 9 n.º 3 has a drafting error: «2, 5» is written for «2,5». The aid «decresce respectivamente 2, 5
  e 3 pontos percentuais por ano» with two factors, «a idade do beneficiário à data da cessação» and
  «a idade em que o mesmo reúne as condições para se reformar». «Respectivamente» with two factors
  admits only two rates: 2,5 points for the first and 3 for the second, so the rates do not stop the
  weighting from being applied. No theorem shows the error.

## Left out
Art. 25 (outside the batch); the content of the forms and documents (21 n.º 1–2); the ATP status and professional
capacity tests of Portaria 195/98 (inputs); the forestation project of Portaria 199/94 (input); the UDE definition of
Decision 85/377/EEC; the computation of the pensions deducted under 9 n.º 6–7 (inputs); the reference ages of the
9 n.º 3 weighting (the weighting itself is an input).
-/

namespace Law.Acts.Portaria_854_1994.P007

open Law
open Law.Prazos (mesesAntes)

/-- One hectare in m². -/
def ha : Nat := 10000

/-! ## Art. 3 — access conditions of the farmer -/

/-- Destination of the holding under art. 3 n.º 1 g) and n.º 2. -/
inductive Destino where
  /-- sale, lease or gift to a farmer meeting art. 7 (not the spouse) -/
  | agricultor
  /-- g) i): forestation under a Portaria 199/94 project -/
  | florestacao
  /-- g) ii): transmission to a non-spouse committing to art. 8 use -/
  | pessoaArt8
  /-- g) iii): non-agricultural use, the farmer keeps ownership -/
  | usoNaoAgricola
  /-- n.º 2: transmission to the land reserve of the consolidation perimeter -/
  | reservaTerras
  deriving DecidableEq, Repr

structure Art3Input where
  anosATP : Nat                 -- years as agricultor a título principal (Portaria 195/98 art. 2 1))
  idade : Nat                   -- age at cessation
  inscritoSSProdutor : Bool
  pensaoInvalidezAgricola : Bool
  mesesContribuicao : Nat
  completaGarantiaAos70 : Bool  -- contributions allow completing the prazo de garantia at 70
  areaM2 : Nat                  -- area of the holding
  emRAN : Bool
  emparcelamento : Bool         -- holding inside a consolidation perimeter
  areaAntesM2 : Nat             -- area 12 months before the application
  reducaoM2 : Nat               -- reduction in the 12 months before the application
  reducaoPorFlorestacao : Bool
  aumentoM2 : Nat               -- increase in the 12 months before the application
  aumentoPorHeranca : Bool
  destino : Destino
  adquirenteConjuge : Bool      -- the transferee is the farmer's spouse
  adquirenteReuneArt7 : Bool
  haAgricultoresInteressados : Bool
  projetoFlorestacao : Bool     -- project within Portaria 199/94
  compromissoArt8 : Bool
  areasTransmitidasM2 : List Nat -- area going to each transferee
  compromissosArt4 : Bool
  arrendatario : Bool
  arrendamentoResolvido : Bool
  proprietarioA : Bool          -- n.º 3 a) holds
  aViavel : Bool                -- n.º 3 a) is achievable at all
  proprietarioB : Bool          -- n.º 3 b) holds

/-- Source: Portaria 854/1994 [corpo] art. 3 n.º 1 d) (vigor 1998-07-22). Minimum size: 1 (RAN) or 2 unidades de cultura, halved in consolidation perimeters. -/
def dimensaoMinimaOk (uc area : Nat) (emRAN emp : Bool) : Bool :=
  let need := if emRAN then uc else 2 * uc
  if emp then decide (need ≤ 2 * area) else decide (need ≤ area)

/-- Source: Portaria 854/1994 [corpo] art. 3 n.º 1 g), n.º 2 (vigor 1998-07-22). Admissible future use of the holding. -/
def destinoOk (i : Art3Input) : Bool :=
  let alternativas := !i.emparcelamento && !i.haAgricultoresInteressados
  match i.destino with
  | .agricultor => i.adquirenteReuneArt7 && !i.adquirenteConjuge
  | .florestacao => alternativas && i.projetoFlorestacao
  | .pessoaArt8 => alternativas && !i.adquirenteConjuge && i.compromissoArt8
  | .usoNaoAgricola => alternativas && i.compromissoArt8
  | .reservaTerras => i.emparcelamento

/-- Source: Portaria 854/1994 [corpo] art. 3 n.º 3, n.º 4 (vigor 1998-07-22). Lessee: lease terminated and a), or (if a) is not achievable and outside perimeters) b). -/
def arrendatarioOk (i : Art3Input) : Bool :=
  !i.arrendatario ||
    (i.arrendamentoResolvido &&
      (i.proprietarioA || (!i.aViavel && !i.emparcelamento && i.proprietarioB)))

/-- Source: Portaria 854/1994 [corpo] art. 3 n.º 5 (vigor 1998-07-22). With more than one transferee each gets at least one unidade de cultura. -/
def repartoOk (uc : Nat) (areas : List Nat) : Bool :=
  areas.length ≤ 1 || areas.all (fun a => decide (uc ≤ a))

/-- Source: Portaria 854/1994 [corpo] art. 3 n.º 1 a)-h) (vigor 1998-07-22). Eligibility of the farmer for the early retirement aid. -/
def elegivelArt3 (idadeReforma uc : Nat) (i : Art3Input) : Bool :=
  decide (10 ≤ i.anosATP) &&
  decide (55 ≤ i.idade) && decide (i.idade < idadeReforma) &&
  i.inscritoSSProdutor && !i.pensaoInvalidezAgricola &&
  decide (60 ≤ i.mesesContribuicao) && i.completaGarantiaAos70 &&
  dimensaoMinimaOk uc i.areaM2 i.emRAN i.emparcelamento &&
  (i.reducaoPorFlorestacao || decide (100 * i.reducaoM2 ≤ 15 * i.areaAntesM2)) &&
  (i.aumentoPorHeranca || decide (100 * i.aumentoM2 ≤ 15 * i.areaAntesM2)) &&
  destinoOk i && i.compromissosArt4 &&
  arrendatarioOk i && repartoOk uc i.areasTransmitidasM2

/-- In a consolidation perimeter, a lessee whose owner cannot meet n.º 3 a) can never qualify (n.º 4). -/
theorem arrendatario_emparcelamento_sem_a (r u : Nat) (i : Art3Input)
    (h1 : i.arrendatario = true) (h2 : i.emparcelamento = true) (h3 : i.proprietarioA = false) :
    elegivelArt3 r u i = false := by
  have : arrendatarioOk i = false := by simp [arrendatarioOk, h1, h2, h3]
  simp [elegivelArt3, this]

/-- No-interest alternatives (g) i)–iii)) are closed while some farmer is interested. -/
theorem alternativas_fechadas_com_interessados (i : Art3Input)
    (h : i.haAgricultoresInteressados = true) (hd : i.destino ≠ .agricultor) (hr : i.destino ≠ .reservaTerras) :
    destinoOk i = false := by
  cases hdst : i.destino <;> simp_all [destinoOk]

/-! ## Art. 4 — commitments -/

/-- Source: Portaria 854/1994 [corpo] art. 4 a) (vigor 1900-01-01). Cessation within six months of the approval of the aid. -/
def cessacaoTempestiva (aprovacao cessacao : Date) : Bool :=
  decide (cessacao.toDays ≤ (Law.Prazos.addMonths aprovacao 6).toDays)

/-- Source: Portaria 854/1994 [corpo] art. 4 b) (vigor 1900-01-01). The yearly parish declaration is sent in January. -/
def declaracaoTempestiva (envio : Date) : Bool := envio.m == 1

/-- Source: Portaria 854/1994 [corpo] art. 4 c) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Old-age pension requested at the latest three months before
entitlement. -/
def pedidoPensaoTempestivo (pedido condicoes : Date) : Bool :=
  decide (pedido.toDays ≤ (mesesAntes condicoes 3).toDays)

/-- Request of 30 November for 28 February: the last day was 28 November. -/
example : pedidoPensaoTempestivo ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## Art. 5 — self-consumption reserve -/

/-- Source: Portaria 854/1994 [corpo] art. 5 (vigor 1998-07-22). Reserve ≤ 10 % of the farm area and ≤ 1 ha, of which ≤ 0,25 ha irrigated/vineyard/orchard; not in perimeters. -/
def autoconsumoOk (emp : Bool) (areaM2 reservaM2 intensivaM2 : Nat) : Bool :=
  !emp && decide (10 * reservaM2 ≤ areaM2) && decide (reservaM2 ≤ ha) &&
  decide (intensivaM2 ≤ reservaM2) && decide (4 * intensivaM2 ≤ ha)

/-- Largest admissible reserve. -/
def reservaMaxima (areaM2 : Nat) : Nat := min (areaM2 / 10) ha

/-- The 1 ha ceiling binds exactly from 10 ha of agricultural area. -/
theorem reservaMaxima_teto (a : Nat) : reservaMaxima a = ha ↔ 100000 ≤ a := by
  simp only [reservaMaxima, ha]; omega

theorem reservaMaxima_ok (a : Nat) : autoconsumoOk false a (reservaMaxima a) 0 = true := by
  simp only [autoconsumoOk, reservaMaxima, ha]; simp; omega

/-! ## Art. 6 — farmer and spouse -/

structure ConjugeInput where
  idade : Nat
  inscritoSSConjuge : Bool
  pensaoInvalidezAgricola : Bool
  mesesContribuicao : Nat
  completaGarantiaAos70 : Bool
  tempoAgricola4Anos : Nat      -- working time devoted to the holding's agriculture, last 4 years
  tempoTotal4Anos : Nat         -- total working time, last 4 years
  compromissosArt4 : Bool
  casado : Bool
  mesesCoabitacao : Nat         -- at the date of the application
  trabalhaNaExploracao : Bool
  cessaEmSimultaneo : Bool

/-- Source: Portaria 854/1994 [corpo] art. 6 n.º 3 (vigor 1998-07-22). Equiparado: living with the farmer as spouses for at least two years at the application date. -/
def conjugeOuEquiparado (c : ConjugeInput) : Bool := c.casado || decide (24 ≤ c.mesesCoabitacao)

/-- Source: Portaria 854/1994 [corpo] art. 6 n.º 1, n.º 2 a)-d) (vigor 1998-07-22). Joint aid to the farmer and spouse. -/
def elegivelConjunta (idadeReforma uc : Nat) (i : Art3Input) (c : ConjugeInput) : Bool :=
  conjugeOuEquiparado c && c.trabalhaNaExploracao && c.cessaEmSimultaneo &&
  elegivelArt3 idadeReforma uc i &&
  decide (55 ≤ c.idade) && decide (c.idade < idadeReforma) &&
  c.inscritoSSConjuge && !c.pensaoInvalidezAgricola &&
  decide (60 ≤ c.mesesContribuicao) && c.completaGarantiaAos70 &&
  decide (c.tempoTotal4Anos ≤ 2 * c.tempoAgricola4Anos) && c.compromissosArt4

theorem conjunta_implica_art3 (r u : Nat) (i : Art3Input) (c : ConjugeInput)
    (h : elegivelConjunta r u i c = true) : elegivelArt3 r u i = true := by
  simp only [elegivelConjunta, Bool.and_eq_true] at h; exact h.1.1.1.1.1.1.1.1.2

/-! ## Art. 7 — new holder -/

inductive Instalacao where
  | jaAgricultor | trabalhador | primeira
  deriving DecidableEq, Repr

structure Art7Input where
  vendaBancoTerras : Bool
  atpOuArt4bc : Bool            -- a) ATP (or commits to), or meets Portaria 195/98 art. 4 n.º 1 b)/c)
  capacidadeProfissional : Bool
  idade : Nat                   -- of the person, or of the responsible manager (n.º 3)
  desfavorecida : Bool
  emparcelamento : Bool
  compromissoGestao : Bool
  anosManutencao : Nat
  tipo : Instalacao
  aumentoM2 : Nat
  areaPropriaM2 : Nat
  areaTransmitidaM2 : Nat
  udeDecimos : Nat              -- size of the new firm in tenths of UDE

/-- Source: Portaria 854/1994 [corpo] art. 7 n.º 1 c), n.º 3 (vigor 1998-07-22). Age ceiling: 55 in less-favoured areas, 50 elsewhere, none in perimeters. -/
def idadeOk (idade : Nat) (desf emp : Bool) : Bool :=
  emp || decide (idade ≤ (if desf then 55 else 50))

/-- Source: Portaria 854/1994 [corpo] art. 7 n.º 1 f) (vigor 1998-07-22). Area increase of at least 15 %; 4 UDE for a first installation. -/
def aumentoOk (i : Art7Input) : Bool :=
  match i.tipo with
  | .jaAgricultor => decide (15 * i.areaPropriaM2 ≤ 100 * i.aumentoM2) ||
                     decide (15 * i.areaTransmitidaM2 ≤ 100 * i.aumentoM2)
  | .trabalhador => decide (15 * i.areaTransmitidaM2 ≤ 100 * i.aumentoM2)
  | .primeira => decide (15 * i.areaTransmitidaM2 ≤ 100 * i.aumentoM2) && decide (40 ≤ i.udeDecimos)

/-- Source: Portaria 854/1994 [corpo] art. 7 n.º 1 a)-f), n.º 3 (vigor 1998-07-22). Conditions on the new holder (none for a sale to a land bank). -/
def novoTitularOk (i : Art7Input) : Bool :=
  i.vendaBancoTerras ||
  (i.atpOuArt4bc && i.capacidadeProfissional && idadeOk i.idade i.desfavorecida i.emparcelamento &&
   i.compromissoGestao && decide (10 ≤ i.anosManutencao) && aumentoOk i)

/-- The age ceiling differs by region only for ages 51–55. -/
theorem idade_regiao_difere (a : Nat) :
    idadeOk a true false ≠ idadeOk a false false ↔ 51 ≤ a ∧ a ≤ 55 := by
  simp [idadeOk]; omega

/-! ## Art. 8 — holder for non-agricultural purposes -/

/-- Source: Portaria 854/1994 [corpo] art. 8 (vigor 1998-07-22). Commitment for at least 10 years to forestation or an approved use plan. -/
def compromissoArt8Ok (anos : Nat) (florestacao planoUtilizacao : Bool) : Bool :=
  decide (10 ≤ anos) && (florestacao || planoUtilizacao)

/-! ## Art. 9 — amounts -/

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 1 (vigor 1998-07-22). Base annual indemnity: 2 656,5 ECU, or 4 347 ECU in the art. 6 case. -/
def indemnizacaoBase (conjunta : Bool) : Cents := if conjunta then 434700 else 265650

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 1 (vigor 1998-07-22). Annual amount: base + 289,8 ECU/ha irrigated, vineyard or orchard + 72,5 ECU/ha dry land. -/
def montanteAnual (conjunta : Bool) (regadioM2 sequeiroM2 : Nat) : Cents :=
  indemnizacaoBase conjunta + ((28980 * regadioM2 / ha : Nat) : Int) + ((7250 * sequeiroM2 / ha : Nat) : Int)

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 2 (vigor 1998-07-22). Monthly ceiling: 555,5 ECU, or 694,3 ECU in the art. 6 case. -/
def tetoMensal (conjunta : Bool) : Cents := if conjunta then 69430 else 55550

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 2, n.º 3 (vigor 1998-07-22). Monthly instalment: weighted annual amount / 12, capped (`ponderacao` in milli-percent, 100 % = 100000). -/
def prestacaoMensal (conjunta : Bool) (regadioM2 sequeiroM2 : Nat) (ponderacao : Rate) : Cents :=
  min (tetoMensal conjunta) (montanteAnual conjunta regadioM2 sequeiroM2 * ponderacao / 100000 / 12)

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 3 (vigor 1998-07-22). Weighting with per-year decreases `rCess`, `rRef` (pp) for the two age factors, over `yCess`, `yRef` years (milli-percent). -/
def ponderacao (rCess rRef yCess yRef : Nat) : Rate :=
  max 0 (100000 - 1000 * ((rCess * yCess + rRef * yRef : Nat) : Int))

/-- The rates matter: the pair (2, 5) gives a monthly aid different from (5, 3) and from (2, 3), for
the same farmer (one year counted under each factor, no hectare premiums). None of these pairs is
the one of 9 n.º 3 (2,5 and 3 points; see the header). -/
theorem ponderacao_leituras_diferem :
    prestacaoMensal false 0 0 (ponderacao 2 5 1 1) ≠ prestacaoMensal false 0 0 (ponderacao 5 3 1 1) ∧
    prestacaoMensal false 0 0 (ponderacao 2 3 1 1) ≠ prestacaoMensal false 0 0 (ponderacao 2 5 1 1) := by
  decide

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 4 (vigor 1998-07-22). Consolidation premium on the first instalment: 543,4 ECU + 301,9 ECU/ha, ≤ 2 052,8 ECU. -/
def premioEmparcelamento (m2 : Nat) : Cents := ((min 205280 (54340 + 30190 * m2 / ha) : Nat) : Int)

theorem premioEmparcelamento_cap_iff (m2 : Nat) : premioEmparcelamento m2 = 205280 ↔ 49997 ≤ m2 := by
  simp only [premioEmparcelamento, ha]
  rw [show (205280 : Int) = ((205280 : Nat) : Int) from rfl, Int.ofNat_inj]; omega

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 5 (vigor 1998-07-22). Schedule factor (percent) for payment year `y` (1-based): 15 years, −10 pp per year in the last 5. -/
def fatorAno (y : Nat) : Nat :=
  if y = 0 then 0 else if y ≤ 10 then 100 else if y ≤ 15 then 100 - 10 * (y - 10) else 0

theorem fatorAno_total : ((List.range 17).map fatorAno).foldl (· + ·) 0 = 1350 := by decide

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 2, n.º 4, n.º 5 (vigor 1998-07-22). Instalment paid in month `k` (1-based) of the 15-year period. -/
def prestacaoNoMes (conjunta emp : Bool) (regadioM2 sequeiroM2 m2Perimetro : Nat) (pond : Rate) (k : Nat) : Cents :=
  let y := (k + 11) / 12
  prestacaoMensal conjunta regadioM2 sequeiroM2 pond * (fatorAno y : Int) / 100 +
    (if emp && k = 1 then premioEmparcelamento m2Perimetro else 0)

/-- Without per-hectare premiums the monthly ceilings are never reached (full weighting). -/
theorem cap_nao_atingido_sem_hectares (c : Bool) :
    prestacaoMensal c 0 0 100000 < tetoMensal c := by
  cases c <;> decide

/-- The single-farmer ceiling is reached with 14 ha irrigated but not with 13 ha. -/
theorem cap_regadio : prestacaoMensal false (14 * ha) 0 100000 = 55550 ∧
    prestacaoMensal false (13 * ha) 0 100000 < 55550 := by decide

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 6, art. 11 n.º 3 (vigor 1998-07-22). After the beneficiary's death the aid continues, less any survivor's pension. -/
def ajudaSobrevivente (ajuda pensaoSobrevivencia : Cents) : Cents := max 0 (ajuda - pensaoSobrevivencia)

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 7 (vigor 1998-07-22). Once a retirement pension is paid the aid becomes a complement: aid − pension − additional amount. -/
def complementoReforma (ajuda pensao adicional : Cents) : Cents := max 0 (ajuda - (pensao + adicional))

theorem complemento_le (a p q : Cents) (hp : 0 ≤ p) (hq : 0 ≤ q) (ha : 0 ≤ a) :
    complementoReforma a p q ≤ a := by
  simp only [complementoReforma]; unfold Cents at *; omega

/-- Source: Portaria 854/1994 [corpo] art. 9 n.º 8 (vigor 1998-07-22). The aid may be split among co-holders only if all meet the access conditions. -/
def repartivel (coTitularesElegiveis : List Bool) : Bool := coTitularesElegiveis.all id

/-! ## Art. 10–11 — family members and workers -/

structure Art10Input where
  conjugeOuEquiparado : Bool
  trabalhaNaExploracao : Bool   -- at the moment of cessation, on the holding of the Secção II farmer
  idade : Nat
  tempoAgricola5Anos : Nat
  tempoTotal5Anos : Nat
  mesesTempoInteiro4Anos : Nat  -- full-time-equivalent months on that holding in the last 4 years
  inscritoSSContaOutrem : Bool
  mesesContribuicao : Nat
  completaGarantiaNaReforma : Bool
  compromissosArt4 : Bool

/-- Source: Portaria 854/1994 [corpo] art. 10 (vigor 1998-07-22). Eligibility of family members (not the spouse) and farm workers. -/
def elegivelArt10 (idadeReforma : Nat) (i : Art10Input) : Bool :=
  !i.conjugeOuEquiparado && i.trabalhaNaExploracao &&
  decide (55 ≤ i.idade) && decide (i.idade < idadeReforma) &&
  decide (i.tempoTotal5Anos ≤ 2 * i.tempoAgricola5Anos) &&
  decide (24 ≤ i.mesesTempoInteiro4Anos) &&
  i.inscritoSSContaOutrem && decide (60 ≤ i.mesesContribuicao) && i.completaGarantiaNaReforma &&
  i.compromissosArt4

/-- Source: Portaria 854/1994 [corpo] art. 11 n.º 1, n.º 2 (vigor 1996-05-07). 251,2 ECU per month, for at most 10 years and not beyond the normal retirement age. -/
def mesesArt11 (mesesAteReforma : Nat) : Nat := min 120 mesesAteReforma

/-- Source: Portaria 854/1994 [corpo] art. 11 n.º 1, n.º 2 (vigor 1996-05-07). Total aid to a family member or worker. -/
def totalArt11 (mesesAteReforma : Nat) : Cents := 25120 * (mesesArt11 mesesAteReforma : Int)

/-- Source: Portaria 854/1994 [corpo] art. 11 n.º 4 (vigor 1996-05-07). At most two beneficiaries per holding. -/
def beneficiariosArt11Ok (n : Nat) : Bool := decide (n ≤ 2)

theorem totalArt11_max (m : Nat) : totalArt11 m ≤ 3014400 := by
  simp only [totalArt11, mesesArt11]; unfold Cents; omega

/-! ## Art. 13 — agencies -/

/-- Source: Portaria 854/1994 [corpo] art. 13 n.º 1, n.º 2 (vigor 1996-05-07). Capital subsidy ≤ 43 470,3 ECU per qualified technician, in 5 equal yearly instalments. -/
def prestacaoAgencia (montante : Cents) : Cents := min montante 4347030 / 5

theorem art13_prestacao_max_exata : 5 * prestacaoAgencia 4347030 = 4347030 := by decide

/-! ## Art. 21–24 — procedure -/

/-- Source: Portaria 854/1994 [corpo] art. 21 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Application at the latest one year before the normal
retirement age. -/
def candidaturaTempestiva (apresentacao dataIdadeReforma : Date) : Bool :=
  decide (apresentacao.toDays ≤ (mesesAntes dataIdadeReforma 12).toDays)

/-- Applied on 29 February 2024 for an age reached on 28 February 2025: the last day was 28
February 2024. -/
example : candidaturaTempestiva ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = false := by decide

open Law.Prazos in
/-- Source: Portaria 854/1994 [corpo] art. 22 n.º 2 (vigor 1998-07-22). Regional opinion within 60 working days of the application (day numbers). -/
def prazoParecer (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 60

open Law.Prazos in
/-- Source: Portaria 854/1994 [corpo] art. 22 n.º 3 (vigor 1998-07-22). National decision within 45 working days of the end of the n.º 2 period. -/
def prazoDeliberacao (C : Cal) (apresentacao : Nat) : Nat := addC C.biz (prazoParecer C apresentacao) 45

open Law.Prazos in
/-- The whole decision period is 105 working days from the application, for every calendar. -/
theorem prazoDeliberacao_105 (C : Cal) (s : Nat) : prazoDeliberacao C s = addC C.biz s 105 := by
  simp only [prazoDeliberacao, prazoParecer]; rw [← addC_add]

open Law.Prazos in
/-- Source: Portaria 854/1994 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Contract within 20 working days of the approval. -/
def prazoContrato (C : Cal) (aprovacao : Nat) : Nat := addC C.biz aprovacao 20

/-- Source: Portaria 854/1994 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Payment starts within two months of the communication to IFADAP. -/
def inicioPagamentoTempestivo (comunicacao inicio : Date) : Bool :=
  decide (inicio.toDays ≤ (Law.Prazos.addMonths comunicacao 2).toDays)

/-- Source: Portaria 854/1994 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The aid is due from the month after cessation (year, month). -/
def primeiroMesDevido (cessacao : Date) : Nat × Nat :=
  if cessacao.m = 12 then (cessacao.y + 1, 1) else (cessacao.y, cessacao.m + 1)

end Law.Acts.Portaria_854_1994.P007
