import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 71/2018 (Orçamento do Estado para 2019), batch 035: arts. 253 to 350

## Articles formalized
art. 253 (TdC certification and parecer on the accounts of the elective sovereign bodies: by 30
June of the next year), 255 (2019 prior-review thresholds 350 000 € / 750 000 €; large rural fires
as unforeseeable events: ≥ 4 500 ha or ≥ 10 % of the concelho; PIDFCI exemption; exclusions of n.º
6), 259 (IRS art. 12.º-A: first year plus four, sunset after the 2020 cohort; withholding on half
of the income), 264 (IRC group transitional rule: one quarter of pending internal results,
autonomous payment on account, due month, whole amount and its period on cessation), 267 (FEFSS
consignment of IRC: 1 / 1,5 / 2 p.p.; two-step transfers), 282 (soft-drinks tax: consignment by
circunscrição, 3 % AT retention), 283 (coal etc. for electricity: 25 % in 2019, phase-in, CO2
price min(20 € − p, 5 €), 50/40/10 consignment), 285 (n.º 2: 40 % ISV for heavy seven-seat
mixed-use light vehicles without 4WD in 2019), 287 (legislative authorization: devoluto IMI
aggravation in pressure zones after more than two years, 180-day duration), 299 (extension of the
decriminalisation to voluntary payers), 303 (RERT: 30 / 90 days, two-year windows), 307 (7 % in
2019), 309 (ISP additional 0,007 / 0,0035 €/l, 30 000 000 € cap, 3 % AT retention), 350 (effects
of DL 137/2014 art. 13 n.º 2 postponed to 2020-01-01).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`). Percentages are kept exact (`Law.scaled`, 10⁻⁵ cent); the
  statute never says how to round. Art. 264 amounts are kept in quarter-cents so that "um quarto" is exact. Art. 309
  per-litre amounts are in 10⁻⁴ € (0,007 € = 70).
* Judgment facts (urgency, "estritamente necessário", LEO fully in force, despachos) are `Bool` inputs. Values of other
  acts (ISP / CO2 rates, art. 87 CIRC rate, the art. 92.º-A n.º 2 price, the DL 117/2010 percentage, entry into force)
  are parameters.
* Art. 253 n.os 1, 2: "até 30 de junho" is a fixed date for an act: from a Sunday or holiday it
  passes to the next working day (CC art. 279 e)), so the accounts of 2018 had until 1 July 2019.
  The other reading: the date does not move. A reading.
* Art. 255 n.º 1/2: the comparison "de valor inferior a" is taken from LOPTC (Lei 98/1997) art. 48, read in the DB only
  in its version in force from 2020-07-25 (which fixes 750 000 € / 950 000 € itself); the 2019 values come from this
  article. Art. 255 n.º 4: one burnt area and the area of the concelho hit, both in ares; several concelhos are not
  modelled.
* Art. 259 n.º 1: the article fixes the window (first qualifying year and four more) and the sunset
  (all effects for the 2020 cohort, i.e. through 2024); it does not itself close entry after 2020.
  `abrangido` applies both limits and no year before 2019, when the law enters into force (art.
  351); `anos_coorte_2021` shows that a 2021 entrant would get four years under that literal
  reading. The first year is an input, one that CIRS art. 12.º-A admits. That article is in the DB
  (Lei 82-E/2014, annex) only as worded from 2024, which already admits residents "até 2026"; the
  wording of 2019 is missing, and the article is not modelled. Not a finding.
* Art. 264 n.º 2: the payment on account is on the amount included "nos termos do número anterior" (the quarter), also
  when n.º 3 later brings in the whole amount. The due month for the art. 8 n.º 2/3 CIRC cases is the seventh month of
  the period, counting its first month as month one.
* Art. 264 n.º 3: the whole amount goes to the last period in which the group regime applies, which
  may be before the period of n.º 1 (a waiver with effect at the end of the 2018 period). That
  period is an input of `periodoInclusao264`. The payment of n.º 2 is for a group that keeps the
  regime; whether it is due on the whole, if the last period is that of 2018, is not said.
* Art. 267 n.º 3/4: the advance (50 % of the budgeted consigned revenue) plus next year's settlement add up to the
  liquidated amount (`transferencias_somam_liquidado`). Compared with Lei 114/2017 art. 232 n.º 2 (read in the DB):
  same 1 / 1,5 / 2 p.p. for 2019–2021; 114/2017 also had 0,5 p.p. in 2018 and stopped at 2021, 71/2018 says
  "2021 e anos seguintes" (`fefss_comparacao`).
* Art. 283 n.º 3: the CO2 price is min(20 € − p, 5 €), p from CIEC art. 92.º-A n.º 2 (parameter); n.º 4 fixes 5 € for
  2019, consistent with n.º 3 exactly when p ≤ 15 € (`n4_coerente_iff`). The text does not say what happens if p > 20 €.
* Art. 287 n.º 2 c) i): "elevada ao sêxtuplo, agravada, em cada ano subsequente, em mais 10 %" is read two ways:
  +10 % of the sextuple each year (simple) or +10 % on the previous year (compound). With the 12× cap of ii) the cap is
  first reached after 10 years (simple) or 8 years (compound) (`teto_simples`, `teto_composto`). This is only the
  sense of an authorization.
* Art. 287 n.º 2 c): "devolutos há mais de dois anos" is counted between two dates, the start of the
  vacancy and the day the rate is applied; on the day of the second anniversary it is not yet more
  than two years.
* Art. 287 n.º 5: `autorizacaoVigente` counts the day of entry into force as the first of the 180
  days, so from 1 January 2019 the last is 29 June. The other reading leaves that day out (CC art.
  279 b)): 30 June.
* Art. 303: days are consecutive and the last one of an act moves to a working day. N.º 1 (30 days,
  trigger not stated: parameter) passes from a Sunday or holiday (CC art. 279 e)). N.º 2 (90 days)
  is a period of the tax procedure and passes from a Saturday too (CPPT art. 20 n.º 1, in the DB
  only as worded from 2021-02-27); the other reading passes only from a Sunday or holiday. N.º 7
  (two years, for a report) passes from a Sunday or holiday. N.º 6 is the time during which a
  requirement is met, and does not move. Months and years are those of `Law.Prazos.addMonths`.
* Art. 309 n.º 1 and 3: whether the 3 % AT retention comes before the 30 000 000 € cap is not said. Reading A: fund
  gets min(97 % P, cap); reading B: fund gets min(P, cap) and AT 3 % P. B allocates more than the product exactly when
  97 % P < cap (`leituraB_excede_iff`). Not a finding (reading A is coherent).
* Art. 350: "prorrogada até ao dia 1 de janeiro de 2020" is read as the new start date, inclusive.
  DL 137/2014 art. 86 first made art. 13 n.º 2 effective from 2016-01-01, but that was no longer the
  rule: Lei 7-A/2016 art. 213 n.º 3 had put the start off to 2017-01-01 and Lei 114/2017 art. 332 to
  2019-01-01. Art. 350 adds 2019. `efeitosOriginal` is the first text, kept only for comparison.

## Notes (not findings)
* Art. 285 n.º 1: the WLTP reduction table is "(ver documento original)" in the DB; only n.º 2 is formalized.
* Art. 283: compared with Lei 114/2017 art. 251 (2018: 10 %, then 25/50/75/100 %), Lei 2/2020 art. 349 (50 % in 2020,
  CO2 reference 25 €), Lei 75-B/2020 art. 389 (75 % in 2021, 30 €) and Lei 12/2022 art. 297 (100 % in 2022, 30 €):
  the intended reading of n.º 5 matches every later year (`intencao_coincide_leis_seguintes`).
* Art. 283 n.º 6 sums to 100 %; 2018 (Lei 114/2017 art. 251 n.º 3) split 50/50 between SEN and Fundo Ambiental.

## Findings
* Art. 283 n.º 5 and n.º 8: wrong cross-references left over from Lei 114/2017 art. 251, where the percentages were in
  n.º 1 and the revenue split in n.º 3. Here n.º 1 is the LEO clause (no percentages) and the split is in n.º 6.
  N.º 5 cites "as percentagens previstas no n.º 1", but they are in n.º 2; `leituras283_diferem`
  compares the reading adopted (n.º 2) with the number as written, a reading that is set aside.
  N.º 8 cites the "receitas previstas na alínea b) do n.º 5", which is "75 % em 2021" and no revenue
  (`n8_referencia_literal_nao_e_receita`); the revenue of the Fundo Ambiental is in n.º 6 b). The
  words "percentagens" and "receitas" identify n.º 2 and n.º 6, so neither rule is left without
  effect. This is a rule of the 2019 budget, with rates up to 2022, which no longer has effect.

## Left out
Art. 253 n.º 2 (which budget rules apply); 255 n.º 3 link to CCP art. 24 beyond the fire definition; 264 n.º 4
(documentation duty); 267 n.º 5 beyond the year-indexed functions; 282 n.os 1, 3 (capitation portaria); 283 n.os 1, 7;
285 n.os 1 (table missing), 3; 287 n.º 2 a), b), n.os 3, 4 (no decidable condition); 299 n.º 1 (pure revocation);
303 n.os 2 a)–c), 3 to 5, 7 a)–c) (content of duties).
-/

namespace Law.Acts.Lei_71_2018.P035

open Law
open Law.Prazos (addMonths passaFim fimDoPrazo calendario roll)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-! ## Art. 253 -/

/-- Last day for the TdC to certify the budget and financial statements of year `y` of the elective
sovereign bodies: 30 June of `y + 1`, passed from a Sunday or holiday.
Source: Lei 71/2018 [corpo] art. 253 n.º 1 (vigor 1900-01-01). -/
def prazoCertificacao (y : Nat) : Date := passaFim ⟨y + 1, 6, 30⟩

/-- Source: Lei 71/2018 [corpo] art. 253 n.º 1 (vigor 1900-01-01). A certification issued on `emissao` is on time. -/
def certificacaoTempestiva (y : Nat) (emissao : Date) : Bool := decide (emissao ≤ prazoCertificacao y)

/-- While the LEO is not fully in force, the last day for the parecer on the accounts of year `y`;
none is required once it is.
Source: Lei 71/2018 [corpo] art. 253 n.º 2 (vigor 1900-01-01). -/
def prazoParecer (leoPlenamenteEmVigor : Bool) (y : Nat) : Option Date :=
  if leoPlenamenteEmVigor then none else some (passaFim ⟨y + 1, 6, 30⟩)

/-- While the parecer is due, it shares the certification deadline. -/
theorem parecer_mesmo_prazo (y : Nat) : prazoParecer false y = some (prazoCertificacao y) := rfl

/-- 30 June 2019 and 30 June 2024 were Sundays. -/
example : prazoCertificacao 2018 = ⟨2019, 7, 1⟩ ∧ prazoCertificacao 2023 = ⟨2024, 7, 1⟩ ∧
    [1, 2].map (fun d => certificacaoTempestiva 2018 ⟨2019, 7, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 255 -/

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 1 (vigor 1900-01-01). The LOPTC art. 48 n.º 1 value for 2019: 350 000 €. -/
def limiar2019 : Cents := 350000 * euro

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 2 (vigor 1900-01-01). Global value of related acts and contracts for 2019:
750 000 €. -/
def limiarGlobal2019 : Cents := 750000 * euro

/-- Source: Lei 98/1997 [corpo] art. 48 n.º 1, n.º 2 (vigor 2020-07-25). Dispensation from prior review: contracts of
art. 46 n.º 1 b), c) "de valor inferior a" the limit, VAT excluded; for related acts the limit applies to their global
value. Limits are parameters (this is the post-2020 text; 2019 values from art. 255). -/
def dispensado (limite limiteGlobal valorSemIVA : Cents) (valorGlobalRelacionados : Option Cents) : Bool :=
  decide (valorSemIVA < limite) &&
    (match valorGlobalRelacionados with
     | none => true
     | some g => decide (g < limiteGlobal))

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 1, n.º 2 (vigor 1900-01-01). The 2019 dispensation. -/
def dispensado2019 (valorSemIVA : Cents) (valorGlobalRelacionados : Option Cents) : Bool :=
  dispensado limiar2019 limiarGlobal2019 valorSemIVA valorGlobalRelacionados

/-- A rural fire, areas in ares (1 ha = 100 a). -/
structure Incendio where
  rural : Bool
  areaArdida : Nat
  areaConcelho : Nat

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 4 (vigor 1900-01-01). Large fire: rural, with burnt area ≥ 4 500 ha or
≥ 10 % of the area of the concelho hit. -/
def grandeDimensao (i : Incendio) : Bool :=
  i.rural && (decide (450000 ≤ i.areaArdida) || decide (i.areaConcelho ≤ 10 * i.areaArdida))

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 3 (vigor 1900-01-01). For CCP art. 24 n.º 1 c) and LOPTC art. 45 n.º 5, a
large fire counts as an unforeseeable event, only to the extent strictly necessary and for imperious urgency. -/
def acontecimentoImprevisivel (i : Incendio) (estritamenteNecessario urgenciaImperiosa : Bool) : Bool :=
  grandeDimensao i && estritamenteNecessario && urgenciaImperiosa

/-- In a concelho of at most 45 000 ha the 10 % test alone decides. -/
theorem concelho_pequeno_so_dez_porcento (i : Incendio) (h : i.areaConcelho ≤ 4500000) :
    grandeDimensao i = (i.rural && decide (i.areaConcelho ≤ 10 * i.areaArdida)) := by
  unfold grandeDimensao
  cases i.rural <;> simp
  omega

/-- Object of a public procurement procedure or act, for n.os 5 and 6. -/
inductive Objeto where
  /-- n.º 5: goods or services under the PIDFCI programme -/
  | pidfciBensServicos
  /-- n.º 6 a): central-to-local transfers under decentralisation -/
  | transferenciaDescentralizacao
  /-- n.º 6 b): execution of programme contracts / delegation among local authorities and local companies -/
  | execucaoContratosAutarquias
  /-- n.º 6 c): delegation contracts municipality–intermunicipal entity / parish, execution agreements -/
  | delegacaoMunicipios
  | outro
  deriving DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 5, n.º 6 a), b), c) (vigor 1900-01-01). Exempt from, or outside, TdC prior
review. -/
def foraDaFiscalizacaoPrevia : Objeto → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 71/2018 [corpo] art. 255 n.os 1, 2, 5, 6 (vigor 1900-01-01). A contract of LOPTC art. 46 is submitted to
prior review in 2019 unless exempt / excluded or below the 2019 values. -/
def sujeitoFiscalizacao2019 (o : Objeto) (contratoArt46 : Bool) (valorSemIVA : Cents)
    (valorGlobalRelacionados : Option Cents) : Bool :=
  contratoArt46 && !foraDaFiscalizacaoPrevia o && !dispensado2019 valorSemIVA valorGlobalRelacionados

/-! ## Art. 259 -/

/-- CIRS art. 12.º-A applies to income of year `ano`: the first year the requirements are met or one
of the four following, from 2019, and not after the effects for the 2020 cohort (2024).
Source: Lei 71/2018 [corpo] art. 259 n.º 1 (vigor 1900-01-01).
Source: Lei 71/2018 [corpo] art. 351 (vigor 1900-01-01). -/
def abrangido (anoPrimeiro ano : Nat) : Bool :=
  decide (2019 ≤ ano) && decide (anoPrimeiro ≤ ano) && decide (ano ≤ anoPrimeiro + 4) &&
    decide (ano ≤ 2020 + 4)

/-- A first year of 2018 gives nothing in 2018, before the article existed. -/
example : abrangido 2018 2018 = false ∧ abrangido 2018 2019 = true := by decide

/-- Number of covered years for a cohort. -/
def anosAbrangidos (anoPrimeiro : Nat) : Nat :=
  ((List.range 10).filter (fun k => abrangido anoPrimeiro (anoPrimeiro + k))).length

/-- Cohorts up to 2020 get the full five years. -/
theorem anos_coortes_ate_2020 :
    anosAbrangidos 2019 = 5 ∧ anosAbrangidos 2020 = 5 := by decide

/-- Literal reading: a 2021 cohort (if admitted by art. 12.º-A) would get only four years. -/
theorem anos_coorte_2021 : anosAbrangidos 2021 = 4 := by decide

/-- Source: Lei 71/2018 [corpo] art. 259 n.º 2 (vigor 1900-01-01). Withholding under the despacho rate applied to half
of the income paid; exact (10⁻⁵ cent, doubled to keep the half exact). -/
def retencaoX2 (rendimento : Cents) (taxa : Rate) : Int := scaled rendimento taxa

/-! ## Art. 264 -/

/-- Source: Lei 71/2018 [corpo] art. 264 n.º 1 (vigor 1900-01-01). The period of n.º 1: the first
starting on or after 2019-01-01 (this predicate selects candidates). The total of n.º 3 may go to an
earlier one (`periodoInclusao264`). -/
def periodoAbrangido (inicio : Date) : Bool := decide (Date.mk 2019 1 1 ≤ inicio)

/-- Source: Lei 71/2018 [corpo] art. 264 n.º 1, n.º 3 (vigor 1900-01-01). Pending internal results included in the
group's taxable profit, in quarter-cents: one quarter, or the whole on cessation / renunciation of the RETGS. -/
def inclusaoQuartos (pendente : Cents) (cessacao : Bool) : Int :=
  if cessacao then 4 * pendente else pendente

/-- Start of the period that includes the results: the first on or after 1 January 2019 or, on
cessation or waiver, the last one in which the group regime applies.
Source: Lei 71/2018 [corpo] art. 264 n.º 1, n.º 3 (vigor 1900-01-01). -/
def periodoInclusao264 (primeiroPeriodo : Date) (ultimoDoRegime : Option Date) : Date :=
  ultimoDoRegime.getD primeiroPeriodo

/-- 400 000 € pending and a waiver told in March 2019, with effect at the end of the 2018 period:
the whole amount goes to 2018, which is not a period of n.º 1. -/
example : periodoInclusao264 ⟨2019, 1, 1⟩ (some ⟨2018, 1, 1⟩) = ⟨2018, 1, 1⟩ ∧
    inclusaoQuartos 40000000 true = 4 * 40000000 ∧ periodoAbrangido ⟨2018, 1, 1⟩ = false := by
  decide

/-- Source: Lei 71/2018 [corpo] art. 264 n.º 1 (vigor 1900-01-01). Remainder that stays under the transitional regime of
Lei 30-G/2000, in quarter-cents. -/
def remanescenteQuartos (pendente : Cents) (cessacao : Bool) : Int :=
  if cessacao then 0 else 3 * pendente

theorem inclusao_mais_remanescente (p : Cents) (c : Bool) :
    inclusaoQuartos p c + remanescenteQuartos p c = 4 * p := by
  cases c <;> simp [inclusaoQuartos, remanescenteQuartos] <;> omega

/-- Source: Lei 71/2018 [corpo] art. 264 n.º 2 (vigor 1900-01-01). Autonomous payment on account: CIRC art. 87 n.º 1
rate on the quarter included under n.º 1, in quarter-cent × milli-percent (exact). -/
def pagamentoPorContaQuartos (taxa87 : Rate) (pendente : Cents) : Int := scaled (inclusaoQuartos pendente false) taxa87

/-- Source: Lei 71/2018 [corpo] art. 264 n.º 2 (vigor 1900-01-01). Month (year, month) in which the payment is due:
July 2019, or for CIRC art. 8 n.º 2/3 taxpayers the seventh month of the first period starting after 2019-01-01. -/
def mesPagamento (casoArt8n2n3 : Bool) (inicioPeriodo : Date) : Nat × Nat :=
  if casoArt8n2n3 then
    let i := inicioPeriodo.m - 1 + 6
    (inicioPeriodo.y + i / 12, i % 12 + 1)
  else (2019, 7)

example : mesPagamento true ⟨2019, 10, 1⟩ = (2020, 4) := by decide

/-! ## Art. 267 -/

/-- Source: Lei 71/2018 [corpo] art. 267 n.º 1, n.º 2 (vigor 1900-01-01). Percentage points of the CIRC chapter IV
rates consigned to the FEFSS, in milli-percent: 1 in 2019, 1,5 in 2020, 2 from 2021 (nothing before 2019). -/
def ppFEFSS (ano : Nat) : Rate :=
  if ano < 2019 then 0 else if ano = 2019 then 1000 else if ano = 2020 then 1500 else 2000

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 2 (vigor 1900-01-01). The 2018 Budget schedule: 0,5 / 1 / 1,5 / 2 p.p.
in 2018–2021 (no later year named). -/
def ppFEFSS114 (ano : Nat) : Rate :=
  if ano = 2018 then 500 else if ano = 2019 then 1000 else if ano = 2020 then 1500
  else if ano = 2021 then 2000 else 0

/-- The two Budgets agree on 2019–2021; they differ on 2018 and on 2022 onwards. -/
theorem fefss_comparacao :
    (∀ a, 2019 ≤ a → a ≤ 2021 → ppFEFSS a = ppFEFSS114 a) ∧
    ppFEFSS 2018 ≠ ppFEFSS114 2018 ∧ (∀ a, 2022 ≤ a → ppFEFSS a = 2000 ∧ ppFEFSS114 a = 0) := by
  refine ⟨?_, by decide, ?_⟩
  · intro a h1 h2
    have : a = 2019 ∨ a = 2020 ∨ a = 2021 := by omega
    rcases this with rfl | rfl | rfl <;> decide
  · intro a h
    unfold ppFEFSS ppFEFSS114
    have h1 : ¬ a < 2019 := by omega
    have h2 : a ≠ 2019 := by omega
    have h3 : a ≠ 2020 := by omega
    have h4 : a ≠ 2018 := by omega
    have h5 : a ≠ 2021 := by omega
    simp [h1, h2, h3, h4, h5]

/-- Source: Lei 71/2018 [corpo] art. 267 n.º 3 b), n.º 4 b), n.º 5 (vigor 1900-01-01). Advance in year Y: 50 % of the
consigned IRC revenue budgeted in mapa I (10⁻⁵ cent). -/
def adiantamento (consignadoOrcado : Cents) : Int := scaled consignadoOrcado 50000

/-- Source: Lei 71/2018 [corpo] art. 267 n.º 3 a), n.º 4 a), n.º 5 (vigor 1900-01-01). Settlement in year Y + 1: amount
liquidated for year Y minus the transfer made in Y (10⁻⁵ cent). -/
def acerto (liquidado : Cents) (transferido : Int) : Int := scaled liquidado cem - transferido

/-- Advance plus settlement equals the liquidated consigned revenue. -/
theorem transferencias_somam_liquidado (liq orc : Cents) :
    adiantamento orc + acerto liq (adiantamento orc) = scaled liq cem := by
  unfold acerto; omega

/-! ## Art. 282 -/

/-- Where the drinks are released for consumption. -/
inductive Circunscricao where
  | continente | madeira | acores
  deriving DecidableEq

/-- Beneficiary of the soft-drinks tax revenue. -/
inductive Beneficiario where
  | sns | srsMadeira | srsAcores
  deriving DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 282 n.º 2 (vigor 1900-01-01). Revenue of CIEC art. 87.º-A goes to the SNS or the
regional health service of the circunscrição of release. -/
def beneficiario : Circunscricao → Beneficiario
  | .continente => .sns
  | .madeira => .srsMadeira
  | .acores => .srsAcores

/-- Source: Lei 71/2018 [corpo] art. 282 n.º 4 (vigor 1900-01-01). AT retains 3 % of the tax product (10⁻⁵ cent). -/
def retencaoAT282 (produto : Cents) : Int := scaled produto 3000

/-- Source: Lei 71/2018 [corpo] art. 282 n.º 2, n.º 4 (vigor 1900-01-01). Amount left for health (10⁻⁵ cent). -/
def consignadoSaude (produto : Cents) : Int := scaled produto cem - retencaoAT282 produto

theorem consignadoSaude_97 (p : Cents) : consignadoSaude p = scaled p 97000 := by
  unfold consignadoSaude retencaoAT282 scaled cem; omega

/-! ## Art. 283 -/

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 2, n.º 5 (vigor 1900-01-01). Intended reading: share of the ISP and CO2
rates for NC 2701, 2702, 2704 used to produce electricity / cogeneration / town gas: 25 % in 2019, 50 % in 2020, 75 %
in 2021, 100 % from 2022 (milli-percent; `none` before 2019). -/
def percentagem283 (ano : Nat) : Option Rate :=
  if ano < 2019 then none else if ano = 2019 then some 25000 else if ano = 2020 then some 50000
  else if ano = 2021 then some 75000 else some 100000

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 1, n.º 2, n.º 5 (vigor 1900-01-01). Literal reading: n.º 5 alters "as
percentagens previstas no n.º 1", and n.º 1 has none, so only the 2019 rule of n.º 2 remains. -/
def percentagem283Literal (ano : Nat) : Option Rate :=
  if ano = 2019 then some 25000 else none

/-- Finding: n.º 5 cites n.º 1, which has no percentages. From 2020 on, the number as written gives
a different result from n.º 2, the reading adopted. -/
theorem leituras283_diferem (ano : Nat) (h : 2020 ≤ ano) :
    percentagem283 ano ≠ percentagem283Literal ano := by
  unfold percentagem283 percentagem283Literal
  have h1 : ¬ ano < 2019 := by omega
  have h2 : ano ≠ 2019 := by omega
  simp only [h1, h2, if_false]
  split <;> (try split) <;> simp

/-- Alíneas of art. 283 n.º 5 and what they contain. -/
inductive ConteudoN5 where
  | percentagem (ano : Nat) (r : Rate)

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 5 a), b), c) (vigor 1900-01-01). Content of the alíneas of n.º 5. -/
def alineaN5 : Fin 3 → ConteudoN5
  | 0 => .percentagem 2020 50000
  | 1 => .percentagem 2021 75000
  | 2 => .percentagem 2022 100000

/-- Is an item a revenue share? (Only n.º 6 items are.) -/
def eReceita : ConteudoN5 → Bool
  | .percentagem _ _ => false

/-- Finding: n.º 8 "receitas previstas na alínea b) do n.º 5" points at a percentage, not at revenue. -/
theorem n8_referencia_literal_nao_e_receita : eReceita (alineaN5 1) = false := rfl

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 2 (vigor 1900-01-01). Reduced ISP (or CO2 add-on) rate = percentage of the
full CIEC art. 92 / 92.º-A rate (units of the full rate × milli-percent). -/
def taxaReduzida (taxaPlena : Int) (ano : Nat) : Option Int :=
  (percentagem283 ano).map (fun r => taxaPlena * r)

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 3 (vigor 1900-01-01). CO2 price for the add-on, cents per tonne: 20 € minus
the CIEC art. 92.º-A n.º 2 price, at most 5 €. -/
def precoCO2 (precoArt92A : Cents) : Cents := min (20 * euro - precoArt92A) (5 * euro)

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 4 (vigor 1900-01-01). The 2019 price: 5 €/tCO2. -/
def precoCO22019 : Cents := 5 * euro

/-- N.º 4 agrees with n.º 3 exactly when the art. 92.º-A price is at most 15 €. -/
theorem n4_coerente_iff (p : Cents) : precoCO2 p = precoCO22019 ↔ p ≤ 15 * euro := by
  unfold precoCO2 precoCO22019 euro
  simp only [Cents] at *
  omega

/-- Source: Lei 71/2018 [corpo] art. 283 n.º 6 a), b), c) (vigor 1900-01-01). Split of the revenue: 50 % FSSSE (SEN /
tariff deficit), 40 % Fundo Ambiental, 10 % FITEC. -/
def reparticao283 : List Rate := [50000, 40000, 10000]

theorem reparticao283_exaure : reparticao283.foldl (· + ·) 0 = cem := by decide

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 1, n.º 2 (vigor 1900-01-01). 2018 Budget schedule: 10 % in 2018, then
25 / 50 / 75 / 100 % in 2019–2022. -/
def percentagem251_114 (ano : Nat) : Option Rate :=
  if ano = 2018 then some 10000 else if ano = 2019 then some 25000 else if ano = 2020 then some 50000
  else if ano = 2021 then some 75000 else if ano = 2022 then some 100000 else none

/-- Source: Lei 2/2020 [corpo] art. 349 n.º 1 (vigor 1900-01-01). 2020: 50 %. -/
def percentagem2020_Lei2_2020 : Rate := 50000
/-- Source: Lei 75-B/2020 [corpo] art. 389 n.º 1 (vigor 1900-01-01). 2021: 75 %. -/
def percentagem2021_Lei75B_2020 : Rate := 75000
/-- Source: Lei 12/2022 [corpo] art. 297 n.º 1 (vigor 1900-01-01). 2022: 100 %. -/
def percentagem2022_Lei12_2022 : Rate := 100000

/-- The intended reading of n.º 5 matches the previous schedule and the rates later enacted for 2020–2022. -/
theorem intencao_coincide_leis_seguintes :
    (∀ a, 2019 ≤ a → a ≤ 2022 → percentagem283 a = percentagem251_114 a) ∧
    percentagem283 2020 = some percentagem2020_Lei2_2020 ∧
    percentagem283 2021 = some percentagem2021_Lei75B_2020 ∧
    percentagem283 2022 = some percentagem2022_Lei12_2022 := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro a h1 h2
  have : a = 2019 ∨ a = 2020 ∨ a = 2021 ∨ a = 2022 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> decide

/-! ## Art. 285 -/

/-- A vehicle for art. 285 n.º 2. -/
structure Veiculo where
  ligeiroMisto : Bool
  pesoBrutoKg : Nat
  lotacao : Nat
  tracaoQuatroRodas : Bool
  /-- covered by n.º 1 (WLTP emissions) -/
  abrangidoN1 : Bool

/-- Source: Lei 71/2018 [corpo] art. 285 n.º 2 (vigor 1900-01-01). In 2019, mixed-use light vehicles over 2 500 kg
gross weight, at least seven seats including the driver, without permanent or adaptable 4WD, covered by n.º 1. -/
def elegivel285 (v : Veiculo) (ano : Nat) : Bool :=
  decide (ano = 2019) && v.ligeiroMisto && decide (2500 < v.pesoBrutoKg) && decide (7 ≤ v.lotacao) &&
    !v.tracaoQuatroRodas && v.abrangidoN1

/-- Source: Lei 71/2018 [corpo] art. 285 n.º 2 (vigor 1900-01-01). ISV for eligible vehicles: 40 % of the table A tax
(10⁻⁵ cent), replacing CISV art. 8 n.º 1 b); otherwise the ordinary amount (parameter, also in 10⁻⁵ cent). -/
def isv285 (v : Veiculo) (ano : Nat) (impostoTabelaA : Cents) (isvOrdinario : Int) : Int :=
  if elegivel285 v ano then scaled impostoTabelaA 40000 else isvOrdinario

/-! ## Art. 287 -/

/-- On the day `aplicacao`, the aggravation may apply to an urban building vacant since
`devolutoDesde`: more than two years, in a pressure zone.
Source: Lei 71/2018 [corpo] art. 287 n.º 2 c) (vigor 1900-01-01). -/
def agravamentoAplicavel (devolutoDesde aplicacao : Date) (zonaPressao : Bool) : Bool :=
  decide (addMonths devolutoDesde 24 < aplicacao) && zonaPressao

/-- Vacant since 1 March 2017: two years and ten days are more than two years. -/
example : [1, 2, 11].map (fun d => agravamentoAplicavel ⟨2017, 3, 1⟩ ⟨2019, 3, d⟩ true) =
    [false, true, true] := by
  decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 287 n.º 2 c) i), ii) (vigor 1900-01-01). Simple reading: multiplier of the CIMI
art. 112 n.º 1 c) rate in thousandths after `k` subsequent years: 6× plus 10 % of 6× per year, capped at 12×. -/
def multiplicadorSimples (k : Nat) : Nat := min (6000 + 600 * k) 12000

/-- Source: Lei 71/2018 [corpo] art. 287 n.º 2 c) i), ii) (vigor 1900-01-01). Compound reading: the cap binds when
6 × 1,1^k ≥ 12, i.e. 11^k ≥ 2 × 10^k. -/
def tetoAtingidoComposto (k : Nat) : Bool := decide (2 * 10 ^ k ≤ 11 ^ k)

theorem teto_simples : multiplicadorSimples 9 < 12000 ∧ multiplicadorSimples 10 = 12000 := by decide

theorem teto_composto : tetoAtingidoComposto 7 = false ∧ tetoAtingidoComposto 8 = true := by decide

/-- The authorizations last 180 days, `inicio` (entry into force, parameter) being the first.
Source: Lei 71/2018 [corpo] art. 287 n.º 5 (vigor 1900-01-01). -/
def autorizacaoVigente (inicio d : Date) : Bool :=
  decide (inicio.toDays ≤ d.toDays) && decide (d.toDays < inicio.toDays + 180)

/-! ## Art. 299 -/

/-- Source: Lei 71/2018 [corpo] art. 299 n.º 2 (vigor 1900-01-01). The decriminalisation following the revocation of
RGIT art. 117 n.º 5 also covers those who voluntarily paid, without defence, the coima for not communicating adherence
to the electronic mailbox (LGT art. 19 n.º 12). -/
def abrangidoDespenalizacao (coimaFaltaComunicacaoCaixaPostal pagouVoluntariamente apresentouDefesa : Bool) : Bool :=
  coimaFaltaComunicacaoCaixaPostal && pagouVoluntariamente && !apresentouDefesa

/-! ## Art. 303 -/

/-- Last day for BdP and the financial institutions to send the RERT declarations to AT: 30 days
after the trigger, passed from a Sunday or holiday.
Source: Lei 71/2018 [corpo] art. 303 n.º 1 (vigor 1900-01-01). -/
def prazoTransmissao (inicio : Date) : Date := fimDoPrazo inicio 30

/-- Last day for the notified taxpayer to identify the covered infringements: 90 days, in a tax
procedure, so the end passes from a Saturday, Sunday or holiday.
Source: Lei 71/2018 [corpo] art. 303 n.º 2 (vigor 1900-01-01).
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). -/
def prazoIdentificacao (notificacao : Date) : Date :=
  Date.ofDays (roll calendario.opn (notificacao.toDays + 90))

/-- On the day `d`, within two years of the declarations being made available to AT, the requirement
of LGT art. 63.º-B n.º 1 b) is deemed met for RERT beneficiaries.
Source: Lei 71/2018 [corpo] art. 303 n.º 6 (vigor 1900-01-01). -/
def requisito63BVerificado (disponibilizacao d : Date) : Bool :=
  decide (disponibilizacao ≤ d) && decide (d ≤ addMonths disponibilizacao 24)

/-- Last day for AT to report to the Assembleia: two years, passed from a Sunday or holiday.
Source: Lei 71/2018 [corpo] art. 303 n.º 7 (vigor 1900-01-01). -/
def prazoRelatorio (inicio : Date) : Date := passaFim (addMonths inicio 24)

/-- 30 days from 3 May 2019 and 90 from 4 March 2019 end on Sunday, 2 June; 90 from 3 March end on
Saturday, 1 June; two years from the entry into force end on a holiday, 1 January 2021. -/
example : prazoTransmissao ⟨2019, 5, 3⟩ = ⟨2019, 6, 3⟩ ∧
    prazoIdentificacao ⟨2019, 3, 4⟩ = ⟨2019, 6, 3⟩ ∧
    prazoIdentificacao ⟨2019, 3, 3⟩ = ⟨2019, 6, 3⟩ ∧
    prazoRelatorio ⟨2019, 1, 1⟩ = ⟨2021, 1, 2⟩ := by
  decide +kernel

/-! ## Art. 307 -/

/-- Source: Lei 71/2018 [corpo] art. 307 (vigor 1900-01-01). In 2019 DL 117/2010 art. 11 n.º 1 e) is derogated and 7 %
applies; other years keep the ordinary percentage (parameter). -/
def percentagem307 (ano : Nat) (ordinaria : Rate) : Rate := if ano = 2019 then 7000 else ordinaria

/-! ## Art. 309 -/

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1 (vigor 1900-01-01). ISP additional for petrol: 0,007 €/l (10⁻⁴ €). -/
def adicionalGasolina : Int := 70

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1 (vigor 1900-01-01). ISP additional for road and coloured gasoil:
0,0035 €/l (10⁻⁴ €). -/
def adicionalGasoleo : Int := 35

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1 (vigor 1900-01-01). Product of the additional (10⁻⁴ €). -/
def produtoAdicional (litrosGasolina litrosGasoleo : Nat) : Int :=
  adicionalGasolina * litrosGasolina + adicionalGasoleo * litrosGasoleo

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1 (vigor 1900-01-01). Annual cap of the consignment: 30 000 000 €
(10⁻⁴ €). -/
def tetoFundo : Int := 30000000 * 10000

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1, n.º 3 (vigor 1900-01-01). Reading A: the fund gets 97 % of the product
up to the cap (all ×100000). -/
def fundoLeituraA (p : Int) : Int := min (p * 97000) (tetoFundo * 100000)

/-- Source: Lei 71/2018 [corpo] art. 309 n.º 1, n.º 3 (vigor 1900-01-01). Reading B: the fund gets the product up to
the cap and AT retains 3 % on top (all ×100000). -/
def alocadoLeituraB (p : Int) : Int := min (p * 100000) (tetoFundo * 100000) + p * 3000

/-- For a positive product, reading B allocates more than the product exactly when 97 % of it is below the cap. -/
theorem leituraB_excede_iff (p : Int) (hp : 0 < p) :
    p * 100000 < alocadoLeituraB p ↔ p * 97000 < tetoFundo * 100000 := by
  unfold alocadoLeituraB tetoFundo; omega

/-! ## Art. 350 -/

/-- The first text of art. 86: effects of art. 13 n.º 2 from 2016-01-01. Kept only for comparison:
when Lei 71/2018 entered into force, Lei 114/2017 art. 332 had put the start off to 2019-01-01.
Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). -/
def efeitosOriginal (d : Date) : Bool := decide (Date.mk 2016 1 1 ≤ d)

/-- Source: Lei 71/2018 [corpo] art. 350 (vigor 1900-01-01). The start of those effects is postponed to 2020-01-01. -/
def efeitosProrrogados (d : Date) : Bool := decide (Date.mk 2020 1 1 ≤ d)

/-- The first text and art. 350 differ exactly on the dates from 2016-01-01 to 2019-12-31. Art. 350
itself only adds 2019 to the earlier postponements. -/
theorem prorrogacao_diferenca (d : Date) :
    efeitosOriginal d ≠ efeitosProrrogados d ↔ (Date.mk 2016 1 1 ≤ d ∧ d < Date.mk 2020 1 1) := by
  unfold efeitosOriginal efeitosProrrogados
  show (decide ((Date.mk 2016 1 1).key ≤ d.key) ≠ decide ((Date.mk 2020 1 1).key ≤ d.key)) ↔
    ((Date.mk 2016 1 1).key ≤ d.key ∧ d.key < (Date.mk 2020 1 1).key)
  simp only [Date.key]
  by_cases h1 : 2016 * 10000 + 1 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d <;>
  by_cases h2 : 2020 * 10000 + 1 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d <;> simp [h1, h2] <;> omega

end Law.Acts.Lei_71_2018.P035
