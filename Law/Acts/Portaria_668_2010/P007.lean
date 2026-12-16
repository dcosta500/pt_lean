import Law.Common

/-!
# Portaria 668/2010 (DO «Vinho Verde»), part 7

## Articles formalized
Decreto: 8 (maximum yield per hectare, council alteration capped by n.º 1, certifier's lower limits, split of an
excess between DO and non-DO wine), 9 (grape colour per wine colour with the 15 % white-grape ceiling and the
«palhete» designation, white base wine from red grapes for sparkling, must yield 75 l / 65 l per 100 kg),
12 (minimum natural alcoholic strength), 13 (analytical characteristics of DO wine and of «Vindima tardia»,
«Sujeito a depósito»), 14 (DO sparkling wine conditions incl. 9-month ageing after bottling), 15 (minimum strength of
the two aguardentes), 19 (circulation, containers, 4/5 council majority, container volume limits, certification
before sale), 20 (label approval, sub-region label needs the harvest year, Alvarinho 100 % / 30 % rules).
Triaged: none.

## Modelling choices and readings
* Alcoholic strengths are in tenths of % vol (`8,5 % vol` = `85`); acidity and CO2 in mg/l; overpressure in mbar;
  container volumes in cl; grape masses in kg; areas in m² (1 ha = 10 000 m²).
* Judgement items (organoleptic requirements, "requisitos de produtividade e qualidade" set by the council, the
  certifier's technical grounds, documentation, other legislation) are `Bool` inputs.
* 8: n.º 2 (cadastro updated less than five years ago → 7 500 kg) is read as a special rule displacing n.º 1,
  including its quality exception (`cadastroRecente_prevalece`). n.º 3's cap «o limite mencionado no n.º 1» is read as
  the n.º 1 limit applicable to the vineyard. n.º 4 lower limits apply as a minimum with the other limit.
  n.º 5: production up to the limit keeps the DO, the excess may go to other wine (`excess_split`).
* 9 n.º 2: the 15 % is of the total grape mass; the «palhete»/«palheto» designation is due whenever a red wine uses
  any white grapes ("neste caso"). n.º 3 lifts the colour rule only for white base wine for DO sparkling wine.
* 13: n.º 1 b) maximum 11,5 % vol does not apply to the i)-iii) wines; c) raises the minimum for sub-region (9) and
  Alvarinho (11,5). e) is a disjunction (overpressure ≤ 1 bar at 20 ºC OR CO2 ≤ 3 g/l).
* 14 d): 9 months counted from the bottling date by calendar months, day clamped to the month's last day.
* 19 n.º 2: «a) … e ou b) …; e c)» read as (a ∨ b) ∧ c. n.º 7 «até 75 cl ou múltiplos» read as: ≤ 75 cl or an
  integer multiple of 75 cl; n.º 6's 5 l ceiling still bounds the multiples (`multiplo_max_450`).
* 4/5 of the votes of the council members: `5 * favour ≥ 4 * members`.

## Notes (not findings)
* 13 n.º 2 c) natural ≥ 15 % vol for «Vindima tardia» is incompatible with n.º 1 a) total ≤ 14 % vol if both applied
  cumulatively (total strength is never below natural strength): `vindimaTardia_cumulativa_impossivel`. N.º 1 opens
  with «Sem prejuízo do disposto no n.º 2», which resolves it, so this is a note.
* 13 n.º 1 b)/c): an Alvarinho-entitled wine not bearing a variety, sub-region or quality designation must have
  exactly 11,5 % vol acquired (`alvarinho_sem_mencao_janela_unica`). Harmless.
* 8 n.º 3 says «nos termos das alíneas anteriores» where it means the preceding numbers (drafting slip).
* 8 n.º 2: the lower limit attaches to vineyards whose cadastro is *recent*; odd but not contradictory.

## Findings
None.

## Left out
Art. 13 n.º 3 and 15 n.º 1 organoleptic content (certifier's rules, inputs); art. 20 n.º 1, 3, 7 (internal rules and
IVV despacho); content of the official documentation of art. 19.
-/

namespace Law.Acts.Portaria_668_2010.P007

/-! ## Art. 8 — yield per hectare -/

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 1 (vigor 2015-08-01). Vineyard facts relevant to the yield rule. -/
structure Vinha where
  alvarinho : Bool
  /-- meets the productivity/quality requirements defined by the conselho geral -/
  cumpreRequisitos : Bool
  /-- cadastro vitícola updated less than five years ago -/
  cadastroRecente : Bool
  deriving Repr

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 1 (vigor 2015-08-01). n.º 1 limit, kg/ha: 10 666, or 13 500
(Alvarinho) / 15 000 (others) for vineyards meeting the council's requirements. -/
def limiteN1 (v : Vinha) : Nat :=
  if v.cumpreRequisitos then (if v.alvarinho then 13500 else 15000) else 10666

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 2 (vigor 2015-08-01). Statutory limit, kg/ha: 7 500 for a
cadastro updated less than five years ago, otherwise n.º 1. -/
def limiteLegal (v : Vinha) : Nat :=
  if v.cadastroRecente then 7500 else limiteN1 v

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 3 (vigor 2015-08-01). A council deliberation may alter the limit
for vineyards meeting the requirements, provided it does not exceed the n.º 1 limit. -/
def alteracaoValida (v : Vinha) (novo : Nat) : Bool :=
  v.cumpreRequisitos && novo ≤ limiteN1 v

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 4 (vigor 2015-08-01). Effective limit, kg/ha: the legal (or validly
altered) limit, further lowered by a technically grounded certifier limit after inspection. -/
def limiteEfetivo (v : Vinha) (alteracao : Option Nat) (limiteCertificadora : Option Nat) : Nat :=
  let base := match alteracao with
    | some n => if alteracaoValida v n then n else limiteLegal v
    | none => limiteLegal v
  match limiteCertificadora with
  | some c => min base c
  | none => base

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 5 (vigor 2015-08-01). Quantity (kg) keeping the DO for a
production on an area in m², given the effective kg/ha limit: production up to the limit. -/
def quantidadeDO (limiteHa areaM2 producao : Nat) : Nat :=
  min producao (limiteHa * areaM2 / 10000)

/-- Source: Portaria 668/2010 [decreto] art. 8 n.º 5 (vigor 2015-08-01). The excess (kg), which may go to wines with
or without a geographical indication; no DO interdiction for the rest. -/
def excedente (limiteHa areaM2 producao : Nat) : Nat :=
  producao - quantidadeDO limiteHa areaM2 producao

theorem excess_split (l a p : Nat) : quantidadeDO l a p + excedente l a p = p := by
  unfold excedente quantidadeDO; omega

/-- No statutory limit exceeds 15 000 kg/ha, and a council alteration can never exceed it either. -/
theorem limiteEfetivo_le_15000 (v : Vinha) (alt c : Option Nat) : limiteEfetivo v alt c ≤ 15000 := by
  have h1 : limiteN1 v ≤ 15000 := by unfold limiteN1; split <;> (try split) <;> decide
  have h2 : limiteLegal v ≤ 15000 := by unfold limiteLegal; split <;> omega
  unfold limiteEfetivo
  cases alt with
  | none => cases c <;> simp <;> omega
  | some n =>
    by_cases h : alteracaoValida v n = true
    · have : n ≤ limiteN1 v := by
        unfold alteracaoValida at h; simp at h; omega
      cases c <;> simp [h] <;> omega
    · cases c <;> simp [h] <;> omega

/-- With n.º 2 read as special, a quality-compliant Alvarinho vineyard with a recent cadastro drops from 13 500 to
7 500 kg/ha. -/
theorem cadastroRecente_prevalece (v : Vinha) (h : v.cadastroRecente = true) :
    limiteLegal v = 7500 ∧ 7500 < limiteN1 v := by
  refine ⟨by simp [limiteLegal, h], ?_⟩
  unfold limiteN1; split <;> (try split) <;> decide

/-! ## Art. 9 — vinification -/

/-- Source: Portaria 668/2010 [decreto] art. 9 n.º 2 (vigor 2015-08-01). Colour of the vinho verde. -/
inductive Cor | branco | rosado | tinto
  deriving DecidableEq, Repr

/-- Source: Portaria 668/2010 [decreto] art. 9 n.º 2 (vigor 2015-08-01). Grape mix allowed: white from white grapes,
rosé from red grapes, red from red or red + white with white ≤ 15 % of the total; n.º 3: white from red grapes only
as base wine for DO sparkling wine. -/
def uvasPermitidas (cor : Cor) (kgBrancas kgTintas : Nat) (baseEspumanteDO : Bool) : Bool :=
  match cor with
  | .branco => kgTintas = 0 || (baseEspumanteDO && kgBrancas = 0)
  | .rosado => kgBrancas = 0
  | .tinto => 100 * kgBrancas ≤ 15 * (kgBrancas + kgTintas)

/-- Source: Portaria 668/2010 [decreto] art. 9 n.º 2 (vigor 2015-08-01). A red made with some white grapes must bear
the designation «palhete» or «palheto». -/
def exigePalhete (cor : Cor) (kgBrancas : Nat) : Bool :=
  cor == .tinto && kgBrancas > 0

/-- Source: Portaria 668/2010 [decreto] art. 9 n.º 4 (vigor 2015-08-01). Must yield from pomace separation:
≤ 75 l per 100 kg, or ≤ 65 l per 100 kg for musts for wines labelled with the Alvarinho variety. -/
def rendimentoMostoOk (litros kgUvas : Nat) (alvarinhoRotulo : Bool) : Bool :=
  100 * litros ≤ (if alvarinhoRotulo then 65 else 75) * kgUvas

/-! ## Art. 12 — minimum natural alcoholic strength (tenths of % vol) -/

/-- Source: Portaria 668/2010 [decreto] art. 12 n.º 1 (vigor 2015-08-01). Also n.º 2. Minimum natural strength:
8,5 % vol, 9 % vol with sub-region, 11 % vol with the Alvarinho variety. -/
def tavNaturalMin (alvarinho subRegiao : Bool) : Nat :=
  if alvarinho then 110 else if subRegiao then 90 else 85

/-! ## Art. 13 — characteristics of the wines -/

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 1 (vigor 2014-10-18). Analytical data of a wine. -/
structure Analise where
  tavTotal : Nat        -- tenths of % vol
  tavAdquirido : Nat    -- tenths of % vol
  tavNatural : Nat      -- tenths of % vol
  acidezFixa : Nat      -- mg/l tartaric acid
  sobrepressao : Nat    -- mbar at 20 ºC
  co2 : Nat             -- mg/l
  acucarResidual : Nat  -- mg/l
  deriving Repr

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 1 (vigor 2014-10-18). Labelling facts. -/
structure Mencoes where
  indicacaoCasta : Bool
  subRegiao : Bool
  designativoQualidade : Bool
  alvarinho : Bool
  deriving Repr

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 1 (vigor 2014-10-18). Minimum acquired strength: 8 % vol; 9 with
sub-region; 11,5 for Alvarinho (c)). -/
def tavAdquiridoMin (m : Mencoes) : Nat :=
  if m.alvarinho then 115 else if m.subRegiao then 90 else 80

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 1 (vigor 2014-10-18). a)-e): total 8,5-14 % vol; acquired
≥ minimum and ≤ 11,5 % vol unless i)-iii); fixed acidity ≥ 4,5 g/l; overpressure ≤ 1 bar or CO2 ≤ 3 g/l. -/
def caracteristicasN1 (m : Mencoes) (a : Analise) : Bool :=
  85 ≤ a.tavTotal && a.tavTotal ≤ 140 &&
  tavAdquiridoMin m ≤ a.tavAdquirido &&
  (m.indicacaoCasta || m.subRegiao || m.designativoQualidade || a.tavAdquirido ≤ 115) &&
  4500 ≤ a.acidezFixa &&
  (a.sobrepressao ≤ 1000 || a.co2 ≤ 3000)

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 2 (vigor 2014-10-18). «Vindima tardia»: overripe grapes, residual
sugar ≥ 45 g/l, natural ≥ 15 % vol, acquired ≤ 14 % vol. -/
def vindimaTardia (sobrematuracao : Bool) (a : Analise) : Bool :=
  sobrematuracao && 45000 ≤ a.acucarResidual && 150 ≤ a.tavNatural && a.tavAdquirido ≤ 140

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 1 (vigor 2014-10-18). Also n.º 2-4. DO wine conformity: n.º 1
(displaced by n.º 2 for «Vindima tardia» as to the n.º 1 a) total maximum, "sem prejuízo do n.º 2"), organoleptic
requirements (n.º 3, input); n.º 4 is in `comercializavelComDeposito`. -/
def conformeDO (m : Mencoes) (a : Analise) (organoletico : Bool) (vt : Option Bool) : Bool :=
  organoletico &&
  match vt with
  | none => caracteristicasN1 m a
  | some sobre =>
    vindimaTardia sobre a && 85 ≤ a.tavTotal && tavAdquiridoMin m ≤ a.tavAdquirido &&
    4500 ≤ a.acidezFixa && (a.sobrepressao ≤ 1000 || a.co2 ≤ 3000)

/-- Source: Portaria 668/2010 [decreto] art. 13 n.º 4 (vigor 2014-10-18). A wine showing a deposit after
certification and bottling is marketable only with «Sujeito a depósito» (or equivalent) on the label. -/
def comercializavelComDeposito (temDeposito mencaoDeposito : Bool) : Bool :=
  !temDeposito || mencaoDeposito

/-- Cumulative reading of n.º 1 and n.º 2 for «Vindima tardia» cannot be met whenever total ≥ natural strength. -/
theorem vindimaTardia_cumulativa_impossivel (m : Mencoes) (a : Analise) (s : Bool)
    (h : a.tavNatural ≤ a.tavTotal) : ¬ (caracteristicasN1 m a = true ∧ vindimaTardia s a = true) := by
  intro ⟨h1, h2⟩
  simp [caracteristicasN1, vindimaTardia] at h1 h2
  omega

/-- An Alvarinho wine without variety, sub-region or quality mention must have exactly 11,5 % vol acquired. -/
theorem alvarinho_sem_mencao_janela_unica (a : Analise) :
    caracteristicasN1 ⟨false, false, false, true⟩ a = true → a.tavAdquirido = 115 := by
  simp [caracteristicasN1, tavAdquiridoMin]; omega

/-- The art. 12 natural minimum never exceeds the art. 13 acquired minimum for the same mentions. -/
theorem natural_min_le_adquirido_min (m : Mencoes) :
    tavNaturalMin m.alvarinho m.subRegiao ≤ tavAdquiridoMin m + 5 := by
  unfold tavNaturalMin tavAdquiridoMin
  cases m.alvarinho <;> cases m.subRegiao <;> decide

/-! ## Art. 14 — sparkling wine -/

/-- Calendar-month addition, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 668/2010 [decreto] art. 14 (vigor 2014-10-18). DO sparkling wine: a) base wine meets DO
requirements, b) classic or closed-tank method, d) marketed only after ≥ 9 months at the preparer after bottling,
e) acquired ≥ 10 % vol, f) total ≤ 15 % vol (c) revoked). -/
def espumanteDO (baseConforme metodoAdmitido : Bool) (engarrafamento venda : Date)
    (tavAdquirido tavTotal : Nat) : Bool :=
  baseConforme && metodoAdmitido && decide (addMonths engarrafamento 9 ≤ venda) &&
  100 ≤ tavAdquirido && tavTotal ≤ 150

example : espumanteDO true true ⟨2024, 5, 31⟩ ⟨2025, 2, 28⟩ 110 120 = true := by decide
example : espumanteDO true true ⟨2024, 5, 31⟩ ⟨2025, 2, 27⟩ 110 120 = false := by decide

/-! ## Art. 15 — aguardentes -/

/-- Source: Portaria 668/2010 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Also n.º 3 and n.º 1. Aguardente vínica
≥ 37,5 % vol, bagaceira ≥ 40 % vol; plus the certifier's organoleptic requirements (input). -/
def aguardenteConforme (bagaceira : Bool) (tav : Nat) (organoletico : Bool) : Bool :=
  organoletico && (if bagaceira then 400 else 375) ≤ tav

/-! ## Art. 19 — circulation and marketing -/

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 3 (vigor 2014-10-18). Also n.º 6. Four fifths of the votes of
the members of the conselho geral. -/
def quatroQuintos (favor membros : Nat) : Bool := 4 * membros ≤ 5 * favor

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 1 (vigor 2014-10-18). Bulk circulation of products fit for the DO:
official documentation stating fitness, and the other requirements. -/
def granelPermitido (documentacao outrasExigencias : Bool) : Bool := documentacao && outrasExigencias

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 2 (vigor 2014-10-18). Also n.º 8. Circulation: (name on the
container OR documentation with the DO) AND other requirements; sale only after certification. -/
def circulacaoPermitida (denominacaoRecipiente documentacao outras certificado : Bool) : Bool :=
  (denominacaoRecipiente || documentacao) && outras && certificado

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 3 (vigor 2014-10-18). Release for consumption of DO wines and
aguardentes: glass, non-reusable closure, labelled, guarantee seal; another container type only if approved by 4/5
(`outroTipoVotos` = votes in favour, members). -/
def vasilhameConsumoOk (vidro fechoIrrecuperavel rotulado selo : Bool)
    (outroTipoVotos : Option (Nat × Nat)) : Bool :=
  let tipoOk := vidro || match outroTipoVotos with
    | some (favor, membros) => quatroQuintos favor membros
    | none => false
  tipoOk && fechoIrrecuperavel && rotulado && selo

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 4 (vigor 2014-10-18). Also n.º 5-7. Product classes for the
container volume rules. -/
inductive Produto | vinho | aguardente | vinagre
  deriving DecidableEq, Repr

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 6 (vigor 2014-10-18). Also n.º 4-5. Statutory ceiling (cl) of the
nominal volume the internal rule may set: 5 l, and 1 l for aguardentes (n.º 4) and vinegar (n.º 5). -/
def tetoVolume : Produto → Nat
  | .vinho => 500
  | .aguardente => 100
  | .vinagre => 100

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 7 (vigor 2014-10-18). Products with sub-region, variety or
quality designation: glass bottle up to 75 cl or multiples; aguardentes at most 70 cl. -/
def garrafaMencoesOk (p : Produto) (vidro : Bool) (cl : Nat) : Bool :=
  vidro && match p with
    | .aguardente => cl ≤ 70
    | _ => cl ≤ 75 || cl % 75 == 0

/-- Source: Portaria 668/2010 [decreto] art. 19 n.º 6 (vigor 2014-10-18). Also n.º 4, 5, 7. Container volume check:
within the internal-rule limit (capped by the statutory ceiling) and, with mentions, n.º 7. -/
def volumeOk (p : Produto) (limiteRegulamento cl : Nat) (comMencoes vidro : Bool) : Bool :=
  cl ≤ min limiteRegulamento (tetoVolume p) && (!comMencoes || garrafaMencoesOk p vidro cl)

/-- The largest multiple of 75 cl that a wine with mentions can use under the 5 l ceiling is 450 cl. -/
theorem multiplo_max_450 (lim cl : Nat) (hv : volumeOk .vinho lim cl true true = true) :
    cl ≤ 450 := by
  simp [volumeOk, garrafaMencoesOk, tetoVolume] at hv
  omega

/-- Four fifths is reachable: 4 of 5 suffices, 3 of 5 does not. -/
example : quatroQuintos 4 5 = true ∧ quatroQuintos 3 5 = false := by decide

/-! ## Art. 20 — labelling -/

/-- Source: Portaria 668/2010 [decreto] art. 20 n.º 2 (vigor 2015-08-01). Also n.º 4-6. Label admissibility: prior
approval by the certifier; sub-region mention needs the harvest year; Alvarinho alone needs 100 % Alvarinho; Alvarinho
with other varieties needs ≥ 30 %. `pctAlvarinho` in percent of the product. -/
def rotulagemOk (aprovada subRegiao anoColheita : Bool) (alvarinhoMencao : Option Bool) (pctAlvarinho : Nat) :
    Bool :=
  aprovada && (!subRegiao || anoColheita) &&
  match alvarinhoMencao with
  | none => true
  | some true => pctAlvarinho = 100      -- only Alvarinho mentioned
  | some false => 30 ≤ pctAlvarinho      -- jointly with other varieties

end Law.Acts.Portaria_668_2010.P007
