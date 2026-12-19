import Law.Common

/-!
# DL 375/74 — batch 007: 1974 changes to agricultural, land, professional, complementary and industrial taxes

## Formalized
All 8 articles of the batch (`DL 375/1974 [decreto]`): 1, 2, 3, 6, 12, 13, 24, 27.

## Modelling choices
* Money is in whole escudos (`100000$00` is `100000`), as `Int`. Rates are `Rate` (milli-percent, 1 % = 1000).
  Products `escudos × Rate` are kept exact, in units of 10⁻⁵ escudo (`Law.scaled`); the statute does not say how to
  round.
* The codes the articles amend (Código da Contribuição Predial e do Imposto sobre a Indústria Agrícola, Código do
  Imposto Profissional, Código do Imposto Complementar, Código de Processo das Contribuições e Impostos) were not
  read. Where an article only raises a limit of such a code (1 n.º 2, 6), "limite de isenção" is read as: an amount not
  above the limit is exempt (`isentoLimite`). This is a reading, stated here.
* Judgments are `Bool` inputs: "razões imputáveis aos respectivos titulares", the proposal of the Secretaria de Estado
  da Agricultura and its communication (art. 3); dolo vs negligence (2 n.º 4); "menor, não emancipado" (13).
* Art. 1 n.º 3: "na média dos últimos três anos, superiores a 500000$00" is decided exactly as sum > 1 500 000.
  The obligation starts in the year after the year in which the taxable income of the last of the three years was
  fixed (`anoFixacao`, an input).
* Art. 2 n.º 3: the declaration made by 30 April of year `y` is read as covering year `y`.
* Art. 2 n.º 5: the correction factor is fixed by portaria; it is a parameter (`Rate`, 100 % = 100000).
* Art. 13: age is counted in completed months; "mais de 7 anos" is more than 84 months, "até 7 anos" is up to and
  including 84 months, and so on. Above 21 years no band applies.
* Art. 24: the date of entry into force of the diploma is an input (`vigor`); the 30 days are counted continuously
  from the day after it (the text does not say how). The rule is spent (a one-off window in 1974) but is formalized as
  written.

## Readings (two readings each, both encoded, with the exact cases where they differ)
* Art. 12: the 20 % deduction and the 25 000$00 cap apply per earner (`deducao12`), as the text says, instead of once
  on the household's pooled income (`deducao12Conjunta`). `deducao12_por_pessoa_ge` shows the per-person reading is
  never lower; `deducao12_difere` gives the exact case where it doubles.
* Art. 27 n.º 1: "taxa ... agravada em 20%" can be the base rate plus 20 points (`taxa27Pontos`) or the base rate
  increased by a fifth (`taxa27Proporcional`); below a base rate of 100 % the second is always lower
  (`taxa27_proporcional_lt`).
* Art. 27 n.º 2: "multa de igual montante" can be equal to all the undocumented expenses (`multa27Total`) or to the part
  above 2 % of turnover (`multa27Excesso`); `multa27_total_cliff` shows the jump of the first reading at the threshold.

## Notes (not findings)
* Art. 2 n.º 1: the first exemption (≤ 2000$00 per concelho or bairro per holder) has no global cap, while the second
  (self-cultivated) caps the global income at 5000$00; a holder spread over several concelhos can thus be exempt with a
  larger total than a self-cultivating holder in one concelho (`isencao2_dispersao`). This follows from the text's
  two distinct tests and is a design choice, not an inconsistency.
* Art. 13: the bands are contiguous (`deducao13_total`) and increasing (`deducao13_mono`), with jumps of 4000$00.

## Findings
None.

## Left out
* 1 n.º 1 (restoring the tax suspended in 1965) and 1 n.º 4 "sem prejuízo do disposto no artigo 323.º, alínea b)";
  2 n.º 2 (registration in the matriz, a formality with no condition); the procedure of the Código de Processo das
  Contribuições e Impostos for applying the fines.
-/

namespace Law.Acts.DL_375_1974.P007

open Law

/-- Whole escudos. -/
abbrev Escudos := Int

/-- Reading of "limite de isenção" (codes not read): an amount not above the limit is exempt. -/
def isentoLimite (limite x : Escudos) : Bool := decide (x ≤ limite)

/-! ## Art. 1 — imposto sobre a indústria agrícola -/

/-- Source: DL 375/1974 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Exemption limit of annual agricultural, forestry
and livestock profit raised to 100000$00. -/
def limiteIsencaoAgricola : Escudos := 100000

/-- Source: DL 375/1974 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Annual profit exempt from the agricultural tax. -/
def isentoIndustriaAgricola (lucroAnual : Escudos) : Bool := isentoLimite limiteIsencaoAgricola lucroAnual

/-- Source: DL 375/1974 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Three-year average threshold, 500000$00. -/
def limiarEscrita : Escudos := 500000

/-- Source: DL 375/1974 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Obliged to keep organized books in year `ano`:
the average of the taxable incomes of the last three years exceeds 500000$00, from the year after the year
(`anoFixacao`) in which the taxable income of the last of the three years was fixed. -/
def obrigadoEscrita (r1 r2 r3 : Escudos) (anoFixacao ano : Nat) : Bool :=
  decide (r1 + r2 + r3 > 3 * limiarEscrita) && decide (anoFixacao + 1 ≤ ano)

/-- Source: DL 375/1974 [decreto] art. 1 n.º 4 (vigor 1900-01-01). Fine for breaching n.º 3: 50000$00 to
500000$00. -/
def multaEscritaValida (m : Escudos) : Bool := decide (50000 ≤ m) && decide (m ≤ 500000)

/-- One very good year is not enough: the test is the average. -/
theorem escrita_media_nao_ano (af : Nat) :
    obrigadoEscrita 1400000 0 0 af (af + 1) = false ∧ obrigadoEscrita 500001 500000 500000 af (af + 1) = true := by
  simp [obrigadoEscrita, limiarEscrita]

/-- In the year of fixing itself there is no obligation yet. -/
theorem escrita_nao_no_ano_fixacao (r1 r2 r3 : Escudos) (af : Nat) :
    obrigadoEscrita r1 r2 r3 af af = false := by
  simp [obrigadoEscrita]

/-! ## Art. 2 — contribuição predial rústica -/

/-- Source: DL 375/1974 [decreto] art. 2 n.º 1 (vigor 1900-01-01). First exemption: the sum of the holder's rústico
taxable incomes in one concelho or bairro does not exceed 2000$00. -/
def isentoPorConcelho (somaNoConcelho : Escudos) : Bool := decide (somaNoConcelho ≤ 2000)

/-- Source: DL 375/1974 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Declaration for year `y` is in time when made by
30 April of `y`. -/
def declaracaoEmTempo (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y, 4, 30⟩)

/-- Source: DL 375/1974 [decreto] art. 2 n.º 1 and n.º 3 (vigor 1900-01-01). Second exemption: prédios rústicos
cultivated by the taxpayer himself, global taxable income in continent and islands not above 5000$00, and only when
requested by declaration made by 30 April of the year. -/
def isentoCultivoProprio (cultivadoPeloProprio : Bool) (rendimentoGlobal : Escudos)
    (declaracao : Option Date) (y : Nat) : Bool :=
  cultivadoPeloProprio && decide (rendimentoGlobal ≤ 5000) &&
    (match declaracao with
     | some d => declaracaoEmTempo y d
     | none => false)

/-- Spread over three concelhos with 2000$00 each (6000$00 in all), the first exemption applies everywhere; a
self-cultivating holder with 6000$00 in one concelho gets neither. -/
theorem isencao2_dispersao (d : Date) (y : Nat) :
    (isentoPorConcelho 2000 && isentoPorConcelho 2000 && isentoPorConcelho 2000) = true ∧
    isentoPorConcelho 6000 = false ∧ isentoCultivoProprio true 6000 (some d) y = false := by
  simp [isentoPorConcelho, isentoCultivoProprio]

/-- Without the declaration the second exemption never applies. -/
theorem cultivo_proprio_exige_declaracao (c : Bool) (r : Escudos) (y : Nat) :
    isentoCultivoProprio c r none y = false := by
  simp [isentoCultivoProprio]

/-- Source: DL 375/1974 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Fine for an inexact or incomplete declaration:
three times the tax due when doloso, equal to the tax when merely negligent. -/
def multaDeclaracao (dolo : Bool) (impostoDevido : Escudos) : Escudos :=
  if dolo then 3 * impostoDevido else impostoDevido

theorem multa_dolo_triplo (t : Escudos) : multaDeclaracao true t = 3 * multaDeclaracao false t := by
  simp [multaDeclaracao]

/-- Source: DL 375/1974 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Taxable income of prédios rústicos and of
non-let prédios urbanos corrected by the portaria factor (`fator`, 100 % = 100000); exact, 10⁻⁵ escudo. -/
def rendimentoCorrigido (rendimento : Escudos) (fator : Rate) : Int := scaled rendimento fator

/-! ## Art. 3 — aggravated rústica rate -/

/-- Source: DL 375/1974 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Aggravated rate by year of aggravation (1 = first
year): 25 %, 40 %, then 50 %. -/
def taxaAgravada : Nat → Rate
  | 0 => 0
  | 1 => 25000
  | 2 => 40000
  | _ => 50000

/-- Source: DL 375/1974 [decreto] art. 3 n.º 1 and n.º 2 (vigor 1900-01-01). Rate applicable to a prédio rústico in
its `ano`-th year of aggravation: the aggravated rate applies only when the prédio is wholly or partly not cultivated
or below its soil's productivity, for reasons imputable to the holder, on proposal of the Secretaria de Estado da
Agricultura, and the aggravation has not ceased by its communication that the prédio was put to proper use;
otherwise the normal rate `taxaNormal`. -/
def taxaRustica (taxaNormal : Rate) (naoCultivadoOuSubprodutivo imputavel proposta comunicadaAplicacao : Bool)
    (ano : Nat) : Rate :=
  if naoCultivadoOuSubprodutivo && imputavel && proposta && !comunicadaAplicacao && 0 < ano then taxaAgravada ano
  else taxaNormal

theorem taxaAgravada_mono (a b : Nat) (h : a ≤ b) : taxaAgravada a ≤ taxaAgravada b := by
  unfold taxaAgravada Rate at *
  match a, b with
  | 0, 0 | 0, 1 | 0, 2 | 0, _+3 | 1, 1 | 1, 2 | 1, _+3 | 2, 2 | 2, _+3 | _+3, _+3 => simp
  | 1, 0 | 2, 0 | 2, 1 | _+3, 0 | _+3, 1 | _+3, 2 => omega

/-- Once the communication is made, the normal rate returns, whatever the year. -/
theorem agravamento_cessa (t : Rate) (n i p : Bool) (a : Nat) : taxaRustica t n i p true a = t := by
  simp [taxaRustica]

/-! ## Art. 6 — imposto profissional -/

/-- Source: DL 375/1974 [decreto] art. 6 (vigor 1900-01-01). Exemption limit of Código do Imposto Profissional art. 5
raised to 50000$00 (comparison read as "not above"). -/
def isentoImpostoProfissional (rendimento : Escudos) : Bool := isentoLimite 50000 rendimento

/-! ## Art. 12 — imposto complementar, deduction for earned income -/

/-- Cap of the deduction, 25000$00, in units of 10⁻⁵ escudo. -/
def capDeducao12 : Int := 25000 * 100000

/-- Source: DL 375/1974 [decreto] art. 12 (vigor 1900-01-01). Deduction of 20 % of earned income, capped at
25000$00, applied to each person who earns it; result in 10⁻⁵ escudo. -/
def deducao12 (rendimentos : List Escudos) : Int :=
  (rendimentos.map fun r => min (scaled r 20000) capDeducao12).foldr (· + ·) 0

/-- The reading the article rules out: one 20 % / 25000$00 deduction on the pooled income. -/
def deducao12Conjunta (rendimentos : List Escudos) : Int :=
  min (scaled (rendimentos.foldr (· + ·) 0) 20000) capDeducao12

theorem deducao12_por_pessoa_ge (a b : Escudos) (ha : 0 ≤ a) (hb : 0 ≤ b) : deducao12Conjunta [a, b] ≤ deducao12 [a, b] := by
  unfold Escudos at *
  simp only [deducao12, deducao12Conjunta, scaled, capDeducao12, List.map, List.foldr, Int.min_def]
  repeat' split
  all_goals omega

/-- Two earners of 125000$00 each: 50000$00 deducted per person against 25000$00 pooled. -/
theorem deducao12_difere :
    deducao12 [125000, 125000] = 2 * deducao12Conjunta [125000, 125000] := by decide

/-! ## Art. 13 — imposto complementar, deduction per child -/

/-- Source: DL 375/1974 [decreto] art. 13 (vigor 1900-01-01). Deduction per child or stepchild by age in completed
months: up to 7 years 4000$00, more than 7 to 11 8000$00, more than 11 to 16 12000$00, more than 16 to 21 16000$00;
none above 21. -/
def deducaoFilhoIdade (meses : Nat) : Option Escudos :=
  if meses ≤ 84 then some 4000
  else if meses ≤ 132 then some 8000
  else if meses ≤ 192 then some 12000
  else if meses ≤ 252 then some 16000
  else none

/-- Source: DL 375/1974 [decreto] art. 13 (vigor 1900-01-01). The deduction applies only to a child or stepchild who
is a minor, not emancipated and not himself a taxpayer of the imposto complementar. -/
def deducaoFilho (menor emancipado contribuinte : Bool) (meses : Nat) : Escudos :=
  if menor && !emancipado && !contribuinte then (deducaoFilhoIdade meses).getD 0 else 0

/-- No gap: every age up to 21 years falls in a band. -/
theorem deducao13_total (m : Nat) (h : m ≤ 252) : (deducaoFilhoIdade m).isSome := by
  unfold deducaoFilhoIdade
  split <;> (try rfl) <;> split <;> (try rfl) <;> split <;> (try rfl) <;> split <;> first | rfl | omega

/-- The bands increase with age (within 21 years). -/
theorem deducao13_mono (a b : Nat) (h : a ≤ b) (hb : b ≤ 252) :
    (deducaoFilhoIdade a).getD 0 ≤ (deducaoFilhoIdade b).getD 0 := by
  unfold deducaoFilhoIdade
  repeat' split
  all_goals first | omega | (simp; done) | (simp; omega)

/-! ## Art. 24 — voluntary payment window in fiscal execution -/

/-- Source: DL 375/1974 [decreto] art. 24 (vigor 1974-10-15). Last day of the 30-day window, counted from the
diploma's entry into force `vigor` (continuous, the day of entry not counted: modelling choice). -/
def fimPrazo24 (vigor : Date) : Date := vigor.addDays 30

/-- Source: DL 375/1974 [decreto] art. 24 (vigor 1974-10-15). A voluntary payment of the debt on `d` by an executado
is free of costs, charges and default interest when made within the window. -/
def pagamentoSemEncargos (executado : Bool) (vigor d : Date) : Bool :=
  executado && decide (vigor ≤ d) && decide (d ≤ fimPrazo24 vigor)

/-! ## Art. 27 — undocumented and confidential expenses -/

/-- Source: DL 375/1974 [decreto] art. 27 n.º 1 (vigor 1988-01-31). Who is subject: commercial or industrial
undertakings, and agricultural, forestry or livestock undertakings with organized books. -/
def sujeito27 (comercialOuIndustrial agricolaComEscrita : Bool) : Bool :=
  comercialOuIndustrial || agricolaComEscrita

/-- Source: DL 375/1974 [decreto] art. 27 n.º 1 (vigor 1988-01-31). Reading A: rate on those expenses is the base
rate plus 20 percentage points. -/
def taxa27Pontos (base : Rate) : Rate := base + 20000

/-- Source: DL 375/1974 [decreto] art. 27 n.º 1 (vigor 1988-01-31). Reading B: the base rate increased by 20 % of
itself. -/
def taxa27Proporcional (base : Rate) : Rate := base + base / 5

/-- For every base rate below 100 % the proportional reading of "agravada em 20%" is strictly lower than the
20-point reading (e.g. a 40 % base gives 48 % against 60 %). -/
theorem taxa27_proporcional_lt (base : Rate) (h0 : 0 ≤ base) (h1 : base < 100000) :
    taxa27Proporcional base < taxa27Pontos base := by
  unfold taxa27Proporcional taxa27Pontos Rate at *
  omega

/-- Source: DL 375/1974 [decreto] art. 27 n.º 2 (vigor 1988-01-31). Infraction: the undocumented or confidential
expenses exceed 2 % of total turnover (decided exactly: 100·d > 2·f). -/
def infracao27 (despesas faturacao : Escudos) : Bool := decide (100 * despesas > 2 * faturacao)

/-- Source: DL 375/1974 [decreto] art. 27 n.º 2 (vigor 1988-01-31). Reading A of "multa de igual montante": the
amount of the expenses; result in hundredths of an escudo. -/
def multa27Total (despesas faturacao : Escudos) : Int :=
  if infracao27 despesas faturacao then 100 * despesas else 0

/-- Source: DL 375/1974 [decreto] art. 27 n.º 2 (vigor 1988-01-31). Reading B of "multa de igual montante": the part
of the expenses above 2 % of turnover; result in hundredths of an escudo. -/
def multa27Excesso (despesas faturacao : Escudos) : Int :=
  if infracao27 despesas faturacao then 100 * despesas - 2 * faturacao else 0

/-- Reading A jumps from nothing to 20000$00 when expenses pass 2 % of a 1 000 000$00 turnover by one escudo;
reading B charges one escudo. -/
theorem multa27_total_cliff :
    multa27Total 20000 1000000 = 0 ∧ multa27Total 20001 1000000 = 2000100 ∧
    multa27Excesso 20001 1000000 = 100 := by decide

/-- Reading B never exceeds reading A. -/
theorem multa27_excesso_le (d f : Escudos) (hf : 0 ≤ f) : multa27Excesso d f ≤ multa27Total d f := by
  unfold Escudos at *
  unfold multa27Excesso multa27Total
  split <;> omega

end Law.Acts.DL_375_1974.P007
