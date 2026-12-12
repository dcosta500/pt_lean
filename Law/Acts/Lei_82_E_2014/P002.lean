import Law.Common
import Law.LGT.Deadlines
import Law.Fiscal.CIVA_LGT

/-!
# CIRS (annex to Lei 82-E/2014): acquisition value, returns, withholding, ancillary duties

## Articles formalized
48, 50, 51 (acquisition value, monetary correction, costs); 56-A (disability); 58, 58-A, 59 (returns);
68-B (bracket indexation); 72-A and 99-A (extraordinary surcharge and its withholding, both marked
"[cessou vigência]" in the DB, kept here as historical rules); 95 (minimum amounts); 98, 99, 101-A
(withholding); 104, 108 (late payment, enforcement); 113, 116, 119, 123, 124-A, 125 (ancillary duties);
130, 130-A (tax representative).

## Modelling choices
* Money is in cents; percentages are kept exact by scaling the result (the unit is given at each definition).
  The IAS, the RMMG, the portaria coefficients and the INE rates are parameters.
* "X anos/meses" run by calendar date (Código Civil 279.º c), `Law.LGT.Deadlines.addMonths`/`addYears`).
  "N dias a contar de" an event is day N after it, on day numbers (`Date.toDays`). The transfer of a deadline
  that ends on a non-working day is not modelled; where the article itself excludes it, this is said.
* Judgments ("necessárias e efetivamente praticadas", "comprovadamente", imputability) are inputs.
* CIRS 51.º n.º 2 is ungrammatical; we read it, with CIRS 10.º n.º 6 d), as: property that received the
  support and is sold within 10 years of any applicable one of the three dates counts, in acquisition value and
  costs, only for what exceeds the support.

## Findings
* `imovel_perde_correcao`: since 2021 CIRS 47.º values a building returned from the business at its
  *original* purchase, but 50.º n.º 2 b) still dates the acquisition at the *transfer*, so the years before
  the transfer are never corrected for inflation. Reading: "no caso previsto no artigo 47.º" includes the real
  estate that 47.º excepts from market value. The exception was added by Lei 75-B/2020 art. 364, which amended 47.º
  but not 50.º; before it both articles pointed to the transfer. (A sale within three years of the transfer is taxed under the rules
  of category B, CIRS 10.º n.º 19, and is not concerned.)
* `subsidio_pac_dispensa`: 58.º n.º 2 a) lacks the "no withholding" condition of n.º 1 b), so a worker with
  small wages that suffered withholding becomes exempt from filing by also receiving a PAC subsidy.
* `conta_corrente_leituras`: 101.º-A n.º 1 posts "o imposto" on interest but "as diferenças"
  themselves. That is the literal reading; beside 1) and the purpose of the account, the tax on them must be meant.
  The text from which the rule descends confirms it: DL 263/1992 art. 12-A n.º 1 had "o imposto considerado no
  apuramento do valor líquido dos juros [...] bem como das diferenças".
* `representante_conflito_LGT`, `renuncia_conflito_LGT`: 130.º and 130.º-A were not aligned with LGT 19.º
  n.os 10 and 15. The conflict is between the texts as they stand; both LGT rules are later than the CIRS text of
  2014 (the one-year condition of n.º 10 comes from Lei 114/2017 art. 268, the electronic exception from DL 93/2017
  art. 9 and, as n.º 15, DL 44/2022 art. 2) and may be held to prevail.

## Left out
* 72.º-A n.º 3 (refers to the assessment and payment rules of 75.º to 77.º and 97.º); 101.º-A n.º 2 (extends the
  account to securities with automatic capitalisation).
* 58.º n.º 5 (free certificate on request); 58.º-A n.os 1, 10, 11 and 8 beyond the `abrangido` input.
* 98.º n.º 2 (place of payment); 99.º n.os 2, 4, 6, 7 (information duties, proof, factors that the tables must
  consider, without a formula); 101.º-A n.º 4 b), c), n.º 6; 119.º n.º 6, n.º 9 a), c) and register contents;
  124.º-A n.os 2, 4, 5; 130.º n.º 3.
-/

namespace Law.Acts.Lei_82_E_2014.P002
open Law Law.Date
open Law.LGT.Deadlines (addMonths addYears)

/-- Last day of month `m` of year `y`. -/
def fimMes (y m : Nat) : Date := ⟨y, m, daysInMonth y m⟩

/-- The month `k` months after that of `t`, as (year, month). -/
def mesMais (t : Date) (k : Nat) : Nat × Nat := (t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1)

/-- Day `d` of the month `k` months after that of `t`. -/
def diaMes (t : Date) (k d : Nat) : Date := ⟨(mesMais t k).1, (mesMais t k).2, d⟩

/-! ## 1. Acquisition value: 48, 50, 51 -/

/-- The securities distinguished by 48.º, with the facts each rule needs. Quotations are (date, price). -/
inductive Titulo where
  | cotado (custo : Option Cents) (cotacoes : List (Date × Cents)) (declarado : Option Cents)
  | naoCotado (custo : Option Cents) (nominal : Cents)
  | opcaoExercida (valorNaData : Cents)
  | subscricao (precoGeneralidade : Option Cents) (mercado : Cents)
  | atribuicaoComRestricao (mercadoNaData : Cents)
  | exercicioWarrantCompra (mercadoNoExercicio : Cents)

/-- Lowest quotation in the two years before the sale. -/
def menorCotacao (cs : List (Date × Cents)) (alienacao : Date) : Option Cents :=
  ((cs.filter fun c => decide (c.1 < alienacao ∧ alienacao ≤ addYears c.1 2)).map (·.2)).min?

/-- Source: Lei 82-E/2014 [anexo] art. 48 (vigor 1900-01-01). Acquisition value of securities bought for
consideration: a) listed: proven cost, else the lowest quotation of the two years before the sale, or a lower
declared value; b) unlisted: proven cost, else nominal value; c) options exercised (CIRS 24.º n.º 4 a)): the
value then considered; d) subscription (24.º n.º 4 b)): the price for the generality or, absent it, market value;
e) restricted awards (24.º n.º 4 e)): market value at that date; f) call warrants: market price at exercise.
`none` = a listed security with neither proof nor quotation in the window, for which a) gives no value. -/
def valorAquisicao48 (t : Titulo) (alienacao : Date) : Option Cents :=
  match t with
  | .cotado (some c) _ _ => some c
  | .cotado none cs decl =>
    match menorCotacao cs alienacao, decl with
    | some q, some d => some (min q d)
    | some q, none => some q
    | none, _ => none
  | .naoCotado (some c) _ => some c
  | .naoCotado none nominal => some nominal
  | .opcaoExercida v => some v
  | .subscricao (some p) _ => some p
  | .subscricao none m => some m
  | .atribuicaoComRestricao m => some m
  | .exercicioWarrantCompra m => some m

/-- Without proof of cost, a declaration can only lower the acquisition value (and so raise the gain). -/
theorem declarar_nunca_aumenta (cs : List (Date × Cents)) (al : Date) (d v w : Int)
    (h : valorAquisicao48 (.cotado none cs (some d)) al = some v)
    (h' : valorAquisicao48 (.cotado none cs none) al = some w) : v ≤ w := by
  simp only [valorAquisicao48] at h h'
  cases hq : menorCotacao cs al with
  | none => simp [hq] at h
  | some q =>
    simp only [hq, Option.some.injEq] at h h'
    subst h; subst h'; exact Int.min_le_left _ _

/-- Employment income on exercising an option (CIRS 24.º n.º 4 a)): positive difference between the value of the
asset and the exercise price plus what was paid for the option. -/
def ganhoOpcao (valor custoTotal : Cents) : Cents := max 0 (valor - custoTotal)

/-- Option then sale: employment income plus capital gain (with the 48.º c) value) equals the economic gain
`realizacao - custoTotal`, except that a loss at exercise (value below strike plus premium) is never recovered. -/
theorem opcao_soma_ganhos (realizacao valor custoTotal : Int) (al : Date) :
    (valorAquisicao48 (.opcaoExercida valor) al).map (fun a => ganhoOpcao valor custoTotal + (realizacao - a)) =
      some (realizacao - custoTotal + max 0 (custoTotal - valor)) := by
  simp only [valorAquisicao48, ganhoOpcao, Option.map_some, Option.some.injEq]
  show max (0 : Int) (valor - custoTotal) + (realizacao - valor) = _
  omega

/-- What is sold, for the purposes of 50.º n.º 1. -/
inductive Bem where
  | direitoRealImovel   -- CIRS 10.º n.º 1 a)
  | parteSocial         -- 10.º n.º 1 b), shares and quotas only
  | outro               -- other securities and every other case
  deriving DecidableEq, Repr

/-- How the thing entered the taxpayer's private assets (50.º n.º 2). -/
inductive Entrada where
  | titulo (data : Date)
  | construidoPeloProprio (relevanteMatriz : Date)   -- CIRS 46.º n.º 3
  | transferidoDaEmpresa (transferencia : Date)      -- CIRS 47.º

/-- Source: Lei 82-E/2014 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Acquisition date: that of the title; for
self-built property the date relevant for entry in the matriz; for goods returned from the business the transfer. -/
def dataAquisicao50 : Entrada → Date
  | .titulo d => d
  | .construidoPeloProprio d => d
  | .transferidoDaEmpresa d => d

/-- Source: Lei 82-E/2014 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Corrected acquisition value, in thousandths of
a cent: the portaria coefficient (thousandths, by acquisition date) applies to rights over real estate and to
shares when more than 24 months passed between acquisition and sale or affectation; otherwise no correction. -/
def valorCorrigido (b : Bem) (valor : Cents) (coef : Date → Int) (e : Entrada) (alienacao : Date) : Int :=
  if b ≠ .outro ∧ addMonths (dataAquisicao50 e) 24 < alienacao then valor * coef (dataAquisicao50 e)
  else valor * 1000

/-- Value under CIRS 47.º (vigor 2021-01-01) on return to private assets: market value at the transfer, except
real estate, which keeps the value at the date the taxpayer acquired it. -/
def valor47 (b : Bem) (valorOriginal mercadoNaTransferencia : Cents) : Cents :=
  if b = .direitoRealImovel then valorOriginal else mercadoNaTransferencia

/-- **Finding.** A building returned from the business and sold more than 24 months later (in practice three years or
more, since CIRS 10.º n.º 19 sends earlier sales to category B) is corrected with the
coefficient of the transfer, although its value is that of the original purchase: whenever the older coefficient is
the larger one, the correction is smaller than that of the same value under its own date. -/
theorem imovel_perde_correcao (original mercado : Int) (coef : Date → Int) (compra transf venda : Date)
    (hv : 0 < original) (hc : coef transf < coef compra) (ht : addMonths transf 24 < venda)
    (hcv : addMonths compra 24 < venda) :
    valorCorrigido .direitoRealImovel (valor47 .direitoRealImovel original mercado) coef
        (.transferidoDaEmpresa transf) venda <
      valorCorrigido .direitoRealImovel original coef (.titulo compra) venda := by
  simp only [valorCorrigido, valor47, dataAquisicao50, ht, hcv]
  simpa using Int.mul_lt_mul_of_pos_left hc hv

/-- Subparagraphs of CIRS 10.º n.º 1. -/
inductive Alinea10 where
  | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- A cost of improving the property. -/
structure EncargoValorizacao where
  valor : Cents
  data : Date
  comprovado : Bool
  duranteAfetacaoEmpresarial : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 51 n.º 1 a), n.º 3 (vigor 2023-01-01). Improvement costs that count: proven,
incurred in the last 12 years (counted back from the sale) and not while the property was used in the business. -/
def encargosAtendiveis (es : List EncargoValorizacao) (alienacao : Date) : Cents :=
  ((es.filter fun x => x.comprovado && !x.duranteAfetacaoEmpresarial &&
    decide (x.data ≤ alienacao ∧ alienacao ≤ addYears x.data 12)).map (·.valor)).sum

/-- Source: Lei 82-E/2014 [anexo] art. 51 n.º 1 (vigor 2023-01-01). Additions to the acquisition value.
`despesas` = necessary and effective expenses inherent in acquisition and sale; `indemnizacao` = proven compensation
for the onerous waiver of contractual positions over the property. Cases a): costs, expenses, compensation;
b), c), k): expenses only; the article adds nothing in the other cases. -/
def acrescimos51 (al : Alinea10) (encargos despesas indemnizacao : Cents) : Cents :=
  match al with
  | .a => encargos + despesas + indemnizacao
  | .b | .c | .k => despesas
  | _ => 0

/-- Source: Lei 82-E/2014 [anexo] art. 51 n.º 2 (vigor 2023-01-01). When non-repayable public support above 30 % of
the tax value (VPT) was received, the property is sold less than 10 years after the acquisition, the acceptance of
the works or the last supported expense (`marcos` = those that apply), and it is not under a regime limiting its
sale, value and costs (`total`) count only above the support. -/
def valorComApoio (total apoio vpt : Cents) (marcos : List Date) (onusOuRegimeEspecial : Bool) (venda : Date) :
    Cents :=
  if apoio * 100 > 30 * vpt ∧ (∃ d ∈ marcos, venda < addYears d 10) ∧ onusOuRegimeEspecial = false
  then max 0 (total - apoio) else total

/-- Cliff: support of exactly 30 % of the VPT costs nothing; any greater support is deducted in full, not only in
the part above 30 %. -/
theorem apoio_cliff (total vpt apoio : Int) (marco venda : Date) (h10 : venda < addYears marco 10)
    (hs : apoio * 100 > 30 * vpt) (ht : apoio ≤ total) (x : Int) (hx : x * 100 = 30 * vpt) :
    valorComApoio total x vpt [marco] false venda = total ∧
      valorComApoio total apoio vpt [marco] false venda = total - apoio := by
  constructor
  · have : ¬ x * 100 > 30 * vpt := by omega
    simp [valorComApoio, this]
  · simp only [valorComApoio, hs, List.mem_singleton, exists_eq_left, h10, and_self, if_true]
    exact Int.max_eq_right (by omega)

/-! ## 2. Disability: 56-A -/

inductive CatABH where
  | A | B | H
  deriving DecidableEq, Repr

/-- Excluded income in hundredths of a cent: 15 % (A, B) or 10 % (H) of gross income, at most 2 500 € per category. -/
def excluido56A (c : CatABH) (bruto : Cents) : Int :=
  min (bruto * (if c = .H then 10 else 15)) (250000 * 100)

/-- Source: Lei 82-E/2014 [anexo] art. 56-A (vigor 2017-01-01). Gross income considered for a taxpayer with a
disability, in hundredths of a cent: 85 % in categories A and B, 90 % in H, the excluded part being capped at
2 500 € per category. -/
def considerado56A (c : CatABH) (bruto : Cents) : Int := bruto * 100 - excluido56A c bruto

/-- The cap starts to bind just above 16 666,66 € in A and B and above 25 000 € in H. -/
theorem limite56A_iff (c : CatABH) (bruto : Int) :
    excluido56A c bruto < bruto * (if c = .H then 10 else 15) ↔
      bruto > (if c = .H then 2500000 else 1666666) := by
  cases c <;> simp [excluido56A] <;> omega

/-- Being per category, the cap rewards a split: 40 000 € of wages exclude 2 500 €, 20 000 € of wages plus
20 000 € of business income exclude 5 000 €. -/
theorem limite56A_por_categoria :
    excluido56A .A 4000000 = 250000 * 100 ∧
      excluido56A .A 2000000 + excluido56A .B 2000000 = 500000 * 100 := by decide

/-! ## 3. Returns: 58, 58-A, 59 -/

/-- One taxpayer's year, for 58.º. `trabalhoPensoes` is the total of employment income and pensions (including
maintenance pensions, also given in `alimentos`). -/
structure Ano58 where
  trabalhoPensoes : Cents
  sujeitoRetencao : Bool
  /-- some income taxed at CIRS 71.º rates was aggregated by option -/
  optaEnglobar71 : Bool
  pac : Cents
  atosIsolados : Cents
  /-- any income other than the above and that taxed at 71.º rates -/
  outros : Bool
  tributacaoConjunta : Bool
  /-- annuities not paying pensions within CIRS 11.º n.º 1 a) to c) -/
  rendasNaoPensao : Bool
  especie : Bool
  alimentos : Cents
  /-- assets in low-tax jurisdictions, CIRS 57.º n.º 7 -/
  ativos57n7 : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 58 n.º 3 (vigor 2025-03-07). Excluded from every waiver: joint taxation,
annuities that are not pensions, income in kind, maintenance pensions above 4 104 €, assets of CIRS 57.º n.º 7. -/
def excluido58 (a : Ano58) : Bool :=
  a.tributacaoConjunta || a.rendasNaoPensao || a.especie || decide (a.alimentos > 410400) || a.ativos57n7

/-- Source: Lei 82-E/2014 [anexo] art. 58 n.º 1 (vigor 2025-03-07). Only income at 71.º rates not aggregated and/or
employment income and pensions totalling at most 8 500 € and not subjected to withholding. -/
def dispensa58n1 (a : Ano58) : Bool :=
  !a.outros && decide (a.pac = 0 ∧ a.atosIsolados = 0) && !a.optaEnglobar71 &&
    decide (a.trabalhoPensoes = 0 ∨ (a.trabalhoPensoes ≤ 850000 ∧ a.sujeitoRetencao = false))

/-- Source: Lei 82-E/2014 [anexo] art. 58 n.º 2 (vigor 2025-03-07). a) PAC subsidies below 4 IAS, with otherwise only
71.º-rate income and employment income or pensions up to 4 104 €; b) isolated acts below 4 IAS, with no other
income than that taxed at 71.º rates. -/
def dispensa58n2 (ias : Cents) (a : Ano58) : Bool :=
  (decide (0 < a.pac ∧ a.pac < 4 * ias ∧ a.atosIsolados = 0 ∧ a.trabalhoPensoes ≤ 410400) &&
      !a.outros && !a.optaEnglobar71) ||
  (decide (0 < a.atosIsolados ∧ a.atosIsolados < 4 * ias ∧ a.pac = 0 ∧ a.trabalhoPensoes = 0) &&
      !a.outros && !a.optaEnglobar71)

/-- Source: Lei 82-E/2014 [anexo] art. 58 n.os 1 a 4 (vigor 2025-03-07). Waiver of the annual return; it never
prevents a voluntary one (n.º 4). -/
def dispensado58 (ias : Cents) (a : Ano58) : Bool :=
  (dispensa58n1 a || dispensa58n2 ias a) && !excluido58 a

/-- **Finding.** N.º 1 b) requires that wages suffered no withholding; n.º 2 a) does not. A worker with at most
4 104 € of wages that suffered withholding must file, but receiving in addition any PAC subsidy below 4 IAS
removes the duty. -/
theorem subsidio_pac_dispensa (ias w p : Int) (hw : 0 < w) (hw' : w ≤ 410400) (hp : 0 < p) (hp' : p < 4 * ias) :
    let a : Ano58 := ⟨w, true, false, 0, 0, false, false, false, false, 0, false⟩
    dispensado58 ias a = false ∧ dispensado58 ias { a with pac := p } = true := by
  have h1 : w ≠ 0 := by omega
  simp [dispensado58, dispensa58n1, dispensa58n2, excluido58, h1, hw', hp, hp']

/-- In the other direction: without withholding, wages between 4 104 € and 8 500 € are waived, and any PAC subsidy
or isolated act brings the duty to file back. -/
theorem limite_desce_com_pac (ias w p : Int) (hw : 410400 < w) (hw' : w ≤ 850000) (hp : 0 < p) :
    let a : Ano58 := ⟨w, false, false, 0, 0, false, false, false, false, 0, false⟩
    dispensado58 ias a = true ∧ dispensado58 ias { a with pac := p } = false ∧
      dispensado58 ias { a with atosIsolados := p } = false := by
  have h1 : ¬ w ≤ 410400 := by omega
  have h2 : p ≠ 0 := by omega
  have h3 : w ≠ 0 := by omega
  simp [dispensado58, dispensa58n1, dispensa58n2, excluido58, h1, hw', h2, h3]

inductive Regime where
  | separada | conjunta | individual
  deriving DecidableEq, Repr

/-- State of an automatic return at the end of the filing period (30 June, CIRS 60.º n.º 1). -/
structure Auto58A where
  /-- within the universe fixed by decreto regulamentar (n.º 8) -/
  abrangido : Bool
  ativos57n7 : Bool
  /-- waived from filing under 58.º -/
  dispensado : Bool
  casadoOuUnido : Bool
  /-- the regime chosen on confirming the provisional return, if confirmed -/
  confirmou : Option Regime
  /-- filed an own return instead of confirming the provisional one -/
  entregouDeclaracao : Bool

inductive Resultado58A where
  /-- outside the regime: ordinary return, unless waived -/
  | regimeGeral (deveEntregar : Bool)
  | confirmada (r : Regime)
  | declaracaoPropria
  /-- converted automatically; a replacement may be filed without penalty within 30 days of the assessment -/
  | convertida (r : Regime)
  | semDeclaracao
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 58-A n.os 2, 3, 4, 8, 12 (vigor 2025-07-01). Outcome of the automatic
return: confirmed (definitive at that moment, in the chosen regime); replaced by the taxpayer's own return; or, at
the end of the period and only for those not waived from filing, converted into a filed return, with separate
taxation for couples. Holders of assets of CIRS 57.º n.º 7 and those outside the universe file in general terms. -/
def resultado58A (s : Auto58A) : Resultado58A :=
  if !s.abrangido || s.ativos57n7 then .regimeGeral (!s.dispensado)
  else if s.entregouDeclaracao then .declaracaoPropria
  else match s.confirmou with
    | some r => .confirmada r
    | none =>
      if s.dispensado then .semDeclaracao
      else .convertida (if s.casadoOuUnido then .separada else .individual)

/-- Source: Lei 82-E/2014 [anexo] art. 58-A n.º 9 (vigor 2025-07-01). Who must file the ordinary return of CIRS 57.º
within the legal period: those outside the automatic regime (`abrangido` false, n.º 8, or assets of n.º 12) and those
whose provisional return does not match their actual tax situation, unless waived under 58.º. Silence still converts
a wrong provisional return (n.º 3, `resultado58A`); it does not discharge this duty. -/
def deveEntregar57 (s : Auto58A) (provisoriaCorresponde : Bool) : Bool :=
  (!s.abrangido || s.ativos57n7 || !provisoriaCorresponde) && !s.dispensado

/-- Source: Lei 82-E/2014 [anexo] art. 58-A n.º 3 (vigor 2025-07-01). A replacement return is free of penalty up to
30 days after the assessment, when the provisional return was converted by silence. -/
def substituicaoSemPenalidade (s : Auto58A) (liquidacao entrega : Date) : Bool :=
  match resultado58A s with
  | .convertida _ => decide (entrega.toDays ≤ liquidacao.toDays + 30)
  | _ => false

/-- Source: Lei 82-E/2014 [anexo] art. 58-A n.º 5 (vigor 2025-07-01). On confirmation the taxpayer is at once
notified of the assessment if there is no tax to collect; otherwise by registered letter. -/
def notificadoNaConfirmacao (impostoACobrar : Cents) : Bool := decide (impostoACobrar ≤ 0)

/-- Household data on which the provisional return is built. -/
structure Agregado where
  casadoOuUnido : Bool
  dependentes : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 58-A n.os 6, 7 (vigor 2025-07-01). Data reported on the Portal by the end of
February and authenticated by every household member prevail; else those declared for the previous year; else the
taxpayer is taken to be unmarried and without dependants. `ano` is the year of filing. -/
def agregado58A (ano : Nat) (comunicado : Option (Date × Agregado)) (todosAutenticaram : Bool)
    (anterior : Option Agregado) : Agregado :=
  let supletivo := anterior.getD ⟨false, 0⟩
  match comunicado with
  | some (d, g) => if d ≤ fimMes ano 2 ∧ todosAutenticaram = true then g else supletivo
  | none => supletivo

/-- A couple that stays silent is never taxed jointly. -/
theorem silencio_nunca_conjunta (s : Auto58A) (h : s.confirmou = none) :
    resultado58A s ≠ .confirmada .conjunta ∧ resultado58A s ≠ .convertida .conjunta := by
  unfold resultado58A; rw [h]
  repeat' split
  all_goals simp_all

/-- Source: Lei 82-E/2014 [anexo] art. 59 n.º 1 (vigor 2017-01-01). Separate taxation: each spouse or partner not
waived declares own income and 50 % of the dependants' (in half-cents). -/
def declaradoSeparada (proprio dependentes : Cents) : Int := 2 * proprio + dependentes

/-- Source: Lei 82-E/2014 [anexo] art. 59 n.º 2 a) (vigor 2017-01-01). Joint taxation: one return with all income of
every household member (in half-cents). -/
def declaradoConjunta (a b dependentes : Cents) : Int := 2 * (a + b + dependentes)

/-- Source: Lei 82-E/2014 [anexo] art. 59 n.º 2 b), c) (vigor 2017-01-01). Joint taxation applies in year `ano` only if
both exercised the option in the return for that same year. Each list holds the years in which one opted. -/
def conjuntaValida (opcoesA opcoesB : List Nat) (ano : Nat) : Bool := opcoesA.contains ano && opcoesB.contains ano

/-- The two separate returns declare, together, exactly the income of the joint one. -/
theorem separada_soma_conjunta (a b dep : Int) :
    declaradoSeparada a dep + declaradoSeparada b dep = declaradoConjunta a b dep := by
  simp only [declaradoSeparada, declaradoConjunta]; omega

/-! ## 4. Bracket indexation: 68-B -/

/-- The quarter before that of `t`, as (year, quarter). -/
def trimestreAnterior (t : Date) : Nat × Nat := if t.m ≤ 3 then (t.y - 1, 4) else (t.y, (t.m - 1) / 3)

/-- Source: Lei 82-E/2014 [anexo] art. 68-B n.os 1, 2 (vigor 2024-08-08). Quarter whose INE publications supply the
rates: the third quarter of the year before the Budget's entry into force; for an amending Budget presented on
`apresentacao`, the quarter immediately before the presentation. -/
def trimestreDados (anoOrcamento : Nat) (retificativo : Option Date) : Nat × Nat :=
  match retificativo with
  | none => (anoOrcamento - 1, 3)
  | some apresentacao => trimestreAnterior apresentacao

/-- Source: Lei 82-E/2014 [anexo] art. 68-B n.os 1, 3 (vigor 2024-08-08). Yearly update of a lower or upper bracket
limit, in units of 10⁻¹⁰ cent: limit × (1 + t.v. DPIB) × (1 + t.v. PIB/t), rates in milli-percent, unless a
legislative act amending CIRS 68.º n.º 1 fixes another limit. -/
def limiteAtualizado (limite : Cents) (deflator pibPorTrabalhador : Rate) (leiFixa : Option Cents) : Int :=
  match leiFixa with
  | some l => l * 10000000000
  | none => limite * ((100000 + deflator) * (100000 + pibPorTrabalhador))

/-- Source: Lei 82-E/2014 [anexo] art. 68-B n.º 4 (vigor 2024-08-08). The rates are published by portaria up to
20 September of the year they correspond to. -/
def prazoPortaria68B (ano : Nat) : Date := ⟨ano, 9, 20⟩

/-- Income that grows by the same coefficient stays on the same side of every limit: there is no bracket creep
for it (for rates above −100 %). -/
theorem sem_progressao_fria (x limite : Int) (d p : Int) (hd : -100000 < d) (hp : -100000 < p) :
    limiteAtualizado x d p none ≤ limiteAtualizado limite d p none ↔ x ≤ limite := by
  have h : 0 < (100000 + d) * (100000 + p) := Int.mul_pos (by omega) (by omega)
  exact ⟨fun hh => Int.le_of_mul_le_mul_right hh h, fun hh => Int.mul_le_mul_of_nonneg_right hh (Int.le_of_lt h)⟩

/-- The article has no floor: if neither rate is positive and one is negative, every limit falls. -/
theorem limites_podem_descer (limite : Int) (d p : Int) (hl : 0 < limite) (hd : -100000 < d) (hp : -100000 < p)
    (hd' : d ≤ 0) (hp' : p ≤ 0) (hn : d < 0 ∨ p < 0) :
    limiteAtualizado limite d p none < limite * 10000000000 := by
  refine Int.mul_lt_mul_of_pos_left ?_ hl
  have h1 : (100000 + d) * (100000 + p) ≤ (100000 + d) * 100000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  have h2 : (100000 + d) * (100000 + p) ≤ 100000 * (100000 + p) :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  omega

/-! ## 5. Extraordinary surcharge (no longer in force) and minimum amounts: 72-A, 99-A, 95 -/

/-- Source: Lei 82-E/2014 [anexo] art. 72-A n.º 1 (vigor 1900-01-01). [Cessou vigência.] Surcharge of 3,5 % on the part
of a resident's aggregated taxable income plus income at the special rates of CIRS 72.º n.os 3, 4, 6 and 10 that
exceeds the yearly RMMG, per taxpayer, in thousandths of a cent. -/
def coletaSobretaxa (residente : Bool) (coletavel taxasEspeciais rmmgAnual : Cents) : Int :=
  if residente then 35 * max 0 (coletavel + taxasEspeciais - rmmgAnual) else 0

/-- Source: Lei 82-E/2014 [anexo] art. 72-A n.º 2 (vigor 1900-01-01). [Cessou vigência.] Balance in thousandths of a
cent: minus 2,5 % of the (monthly) RMMG per dependant or civil godchild not a taxpayer, which cannot by itself
create a refund, then minus the amounts withheld under CIRS 99.º-A, whose excess is refunded (negative balance). -/
def saldoSobretaxa (coleta : Int) (rmmg : Cents) (dependentes : Nat) (retido : Cents) : Int :=
  max 0 (coleta - 25 * rmmg * dependentes) - 1000 * retido

/-- Source: Lei 82-E/2014 [anexo] art. 99-A n.os 1, 2 (vigor 1900-01-01). [Cessou vigência.] Withholding on the Christmas
bonus (also when paid by social security or another entity): 50 % of what, after CIRS 99.º withholding and
compulsory social contributions, exceeds the RMMG. In hundredths of a cent. -/
def retencao99A (subsidio retido99 contribuicoes rmmg : Cents) : Int :=
  50 * max 0 (subsidio - retido99 - contribuicoes - rmmg)

/-- Source: Lei 82-E/2014 [anexo] art. 99-A n.º 4 (vigor 1900-01-01). [Cessou vigência.] Payment in instalments: each
bears the proportional part of the surcharge. Numerator of the share; the denominator is the whole bonus. -/
def parcela99A (retencaoTotal : Int) (parcela : Cents) : Int := retencaoTotal * parcela

/-- Instalments adding up to the bonus bear together exactly the whole withholding. -/
theorem parcelas99A_somam (r : Int) (ps : List Cents) : (ps.map (parcela99A r)).sum = parcela99A r ps.sum := by
  induction ps with
  | nil => simp [parcela99A]
  | cons a t ih => simp only [List.map_cons, List.sum_cons, ih, parcela99A, Int.mul_add]

/-- Source: Lei 82-E/2014 [anexo] art. 99-A n.º 3 (vigor 1900-01-01). [Cessou vigência.] Day of withholding: when the
income falls due or, if earlier, when it is paid or made available. -/
def momento99A (vencimento : Date) (pagamento : Option Date) : Nat :=
  match pagamento with
  | none => vencimento.toDays
  | some p => min vencimento.toDays p.toDays

/-- Source: Lei 82-E/2014 [anexo] art. 99-A n.º 5 (vigor 1900-01-01). [Cessou vigência.] Last day (number) for delivering
the sums: eight days after the deduction and never after 23 December. -/
def entrega99A (deducao : Date) : Nat := min (deducao.toDays + 8) (toDays ⟨deducao.y, 12, 23⟩)

/-- From 16 December on, the 23 December stop shortens the eight days. -/
theorem entrega99A_encurtada (y d : Nat) (h : 16 ≤ d) : entrega99A ⟨y, 12, d⟩ < toDays ⟨y, 12, d⟩ + 8 := by
  simp only [entrega99A, toDays]; simp; omega

/-- Source: Lei 82-E/2014 [anexo] art. 95 (vigor 1900-01-01). Amount moved after an assessment (also additional, reformed
or revoked): `saldo` in cents, positive = to collect, negative = to refund. Nothing is collected below 25 € nor refunded
below 10 €. -/
def movimento95 (saldo : Int) : Int :=
  if 0 ≤ saldo then (if saldo < 2500 then 0 else saldo) else (if -saldo < 1000 then 0 else saldo)

/-- Source: Lei 82-E/2014 [anexo] art. 72-A n.º 4 (vigor 1900-01-01). [Cessou vigência.] The minimum amounts do not apply
to the surcharge: any balance is collected or refunded. -/
def movimentoSobretaxa (saldo : Cents) : Cents := saldo

/-- Nothing moves exactly when the balance lies strictly between −10 € and 25 €. -/
theorem movimento95_zero_iff (s : Int) : movimento95 s = 0 ↔ -1000 < s ∧ s < 2500 := by
  unfold movimento95; repeat' split
  all_goals omega

/-! ## 6. Withholding: 98, 99, 101-A -/

/-- Source: Lei 82-E/2014 [anexo] art. 98 n.os 1, 3 (vigor 1900-01-01). Sums withheld under CIRS 99.º to 101.º, at the
payment, maturity, availability, settlement or quantification, are delivered up to day 20 of the month after that
of the deduction. -/
def entrega98 (deducao : Date) : Date := diaMes deducao 1 20

/-- Source: Lei 82-E/2014 [anexo] art. 98 n.º 4 (vigor 1900-01-01). Correction of an error imputable to the withholding
entity: at the first withholding after detection and, if one does not suffice, at the following ones, never beyond
the last withholding period of the year. `margens` = amount correctable at each remaining withholding of the year, in
order. Gives the correction made at each and the rest that can no longer be corrected this way. -/
def retificar : Int → List Int → List Int × Int
  | erro, [] => ([], erro)
  | erro, m :: ms => let r := retificar (erro - min erro m) ms; (min erro m :: r.1, r.2)

/-- What escapes correction is exactly the error above the room left in the year; in particular an error detected
after the last withholding of the year cannot be corrected through later withholdings. -/
theorem retificar_resto (ms : List Int) : ∀ erro : Int, 0 ≤ erro → (∀ m ∈ ms, 0 ≤ m) →
    (retificar erro ms).2 = max 0 (erro - ms.sum) := by
  induction ms with
  | nil => intro e he _; simp [retificar]; omega
  | cons m t ih =>
    intro e he hm
    have hm0 := hm m (by simp)
    have ht : ∀ x ∈ t, 0 ≤ x := fun x hx => hm x (by simp [hx])
    have hsum : 0 ≤ t.sum := by
      clear ih hm
      induction t with
      | nil => simp
      | cons a s ihs =>
        have := ht a (by simp)
        have := ihs (fun x hx => ht x (by simp [hx]))
        simp only [List.sum_cons]; omega
    simp only [retificar, List.sum_cons]
    rw [ih (e - min e m) (by omega) ht]; omega

/-- Categories of income, for withholding. -/
inductive Cat where
  | A | B | E | F | G | H
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 98 n.º 6 (vigor 1900-01-01). Holders of income of categories A, B and H may opt, by
declaration to the payer, for withholding at a whole-number rate above the legal one. -/
def opcaoTaxaSuperior (c : Cat) (legal escolhida : Rate) : Bool :=
  (c == .A || c == .B || c == .H) && decide (escolhida % 1000 = 0 ∧ escolhida > legal)

/-- Source: Lei 82-E/2014 [anexo] art. 98 n.º 7 (vigor 1900-01-01). Except for categories A and H, an entity correcting an
error under n.º 4 must hold proof of having returned the tax wrongly withheld, and answers for the tax that the
correction left undeducted. -/
def exigeProvaRestituicao (c : Cat) : Bool := !(c == .A || c == .H)

/-- Employment income and pensions, as distinguished by 99.º n.º 1. -/
inductive Rend99 where
  | trabalho
  | especie
  /-- tips not paid by the employer, CIRS 2.º n.º 3 g) -/
  | gratificacaoDeTerceiro
  | pensao
  | pensaoAlimentos
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 99 n.os 1, 5 (vigor 2024-01-01). Duty to withhold on payment or availability:
employment income except in kind and third-party tips, and pensions except maintenance; waived for work done abroad
by residents when the income is effectively taxed in the source country by a tax similar to the IRS. -/
def obrigadoReter99 (r : Rend99) (residente trabalhoNoEstrangeiro tributadoNaFonte : Bool) : Bool :=
  match r with
  | .trabalho => !(residente && trabalhoNoEstrangeiro && tributadoNaFonte)
  | .pensao => true
  | _ => false

/-- Source: Lei 82-E/2014 [anexo] art. 99 n.º 3 (vigor 2024-01-01). In the cases of CIRS 2.º n.º 1 d), n.º 3 b) 3) second
part and 11.º n.º 1 a), b), the debtor is deemed to be whoever pays or makes available the income. -/
def entidadeDevedora99 {E : Type} (casoEspecial : Bool) (devedorJuridico pagador : E) : E :=
  if casoEspecial then pagador else devedorJuridico

/-- Source: Lei 82-E/2014 [anexo] art. 99 n.º 8 (vigor 2024-01-01). Rate on category A income paid monthly to a resident
covered by EBF 58.º-A: 20 %; otherwise the ordinary rate (parameter). -/
def taxa99 (mensal residente abrangidoEBF58A : Bool) (taxaGeral : Rate) : Rate :=
  if mensal && residente && abrangidoEBF58A then 20000 else taxaGeral

/-- Source: Lei 82-E/2014 [anexo] art. 99 n.º 9 (vigor 2024-01-01). The payslip shows the effective monthly rate: the ratio
of the amount withheld to the income paid. `r` (milli-percent) is that rate exactly. -/
def taxaEfetiva99 (retido pago : Cents) (r : Rate) : Prop := 0 < pago ∧ r * pago = retido * 100000

/-- An operation in debt securities, for the current account of 101.º-A. -/
structure Operacao where
  /-- true = securities sold (debit), false = acquired (credit) -/
  alienacao : Bool
  /-- tax considered in the net interest accrued since the last maturity, issue, placement or endorsement -/
  impostoJuros : Cents
  /-- redemption value minus issue price, for the same period -/
  diferenca : Cents
  /-- tax on that difference -/
  impostoDiferenca : Cents

/-- Source: Lei 82-E/2014 [anexo] art. 101-A n.º 1 (vigor 1900-01-01). Balance of the current account with the State,
credits (acquisitions) minus debits (sales); positive = "credor". `literal` posts "as diferenças" themselves, as
subparagraph 2) says; otherwise the tax on them, parallel to 1). Withholding by the debtor at maturity or redemption
is not posted (n.º 5). -/
def saldo101A (literal : Bool) (ops : List Operacao) : Int :=
  (ops.map fun o =>
    let v := o.impostoJuros + (if literal then o.diferenca else o.impostoDiferenca)
    if o.alienacao then -v else v).sum

/-- **Finding.** Subparagraph 1) posts "o imposto" but 2) "as diferenças": literally, the purchase of a security with
100 € of accrued issue discount (tax 28 €, at 28 %) makes the taxpayer deliver the whole 100 € to the State, not the
28 € of tax. Compare DL 263/1992 art. 12-A n.º 1: "o imposto considerado no apuramento [...] das diferenças". -/
theorem conta_corrente_leituras :
    saldo101A true [⟨false, 0, 10000, 2800⟩] = 10000 ∧ saldo101A false [⟨false, 0, 10000, 2800⟩] = 2800 := by
  decide

/-- Source: Lei 82-E/2014 [anexo] art. 101-A n.º 3 a) (vigor 1900-01-01). A credit balance of the quarter `t` (1 to 4) of
year `y` is delivered up to day 20 of the month after the quarter. (A debit balance may instead be set off against
later deliveries, b).) -/
def entrega101A (y t : Nat) : Date := diaMes ⟨y, 3 * t, 1⟩ 1 20

/-- Source: Lei 82-E/2014 [anexo] art. 101-A n.º 3 b), n.º 4 (vigor 1900-01-01). When a debit balance may be refunded on
request: not set off by the end of the quarter after that of its calculation and at least 25 000 €; or, whatever its
amount, not set off up to the delivery of the tax of the last withholding period of the year. -/
def podePedirReembolso (saldoDevedor : Cents) (porCompensarFimTrimestreSeguinte
    porCompensarUltimaEntregaAnual : Bool) : Bool :=
  decide (0 < saldoDevedor) &&
    ((porCompensarFimTrimestreSeguinte && decide (saldoDevedor ≥ 2500000)) || porCompensarUltimaEntregaAnual)

/-- Source: Lei 82-E/2014 [anexo] art. 101-A n.º 4 a) (vigor 1900-01-01). Once a refund is requested, the balance can no
longer be set off. -/
def podeCompensar (pediuReembolso : Bool) : Bool := !pediuReembolso

/-! ## 7. Late payment and enforcement: 104, 108 -/

/-- End of the assessment period of CIRS 77.º for income of year `ano`: 31 July of the next year on a timely return,
30 November when no return was filed. -/
def fimLiquidacao77 (ano : Nat) (semDeclaracao : Bool) : Date :=
  if semDeclaracao then ⟨ano + 1, 11, 30⟩ else ⟨ano + 1, 7, 31⟩

/-- Payment deadline of CIRS 97.º n.º 1 for a timely assessment: 31 August or 31 December. -/
def prazo97 (ano : Nat) (semDeclaracao : Bool) : Date :=
  if semDeclaracao then ⟨ano + 1, 12, 31⟩ else ⟨ano + 1, 8, 31⟩

/-- Source: Lei 82-E/2014 [anexo] art. 104 (vigor 1900-01-01). Last day (number) for paying: if for any reason the
assessment was not made within the period of CIRS 77.º, 30 days from the notification; otherwise the deadline of
CIRS 97.º. -/
def limitePagamento (ano : Nat) (semDeclaracao : Bool) (liquidacao notificacao : Date) : Nat :=
  if liquidacao.toDays ≤ (fimLiquidacao77 ano semDeclaracao).toDays then (prazo97 ano semDeclaracao).toDays
  else notificacao.toDays + 30

/-- A late assessment never shortens the time to pay: the 30 days end, at the earliest, on the very day of the
ordinary deadline (assessed and notified on 1 August or 1 December). -/
theorem atraso_nunca_encurta (ano : Nat) (s : Bool) (liq notif : Date) (h : liq.toDays ≤ notif.toDays) :
    (prazo97 ano s).toDays ≤ limitePagamento ano s liq notif := by
  unfold limitePagamento
  generalize liq.toDays = l at *
  generalize notif.toDays = n at *
  split
  · exact Nat.le_refl _
  · next hl =>
    cases s <;> simp [prazo97, fimLiquidacao77, toDays] at hl ⊢ <;> omega

/-- Source: Lei 82-E/2014 [anexo] art. 108 n.º 1 (vigor 1900-01-01). A certificate of debt for enforcement is issued once
the payment period has ended without payment. Days are day numbers. -/
def certidaoDivida (limite hoje : Nat) (pago : Bool) : Bool := decide (limite < hoje) && !pago

/-- Source: Lei 82-E/2014 [anexo] art. 108 n.º 2 (vigor 1900-01-01). In tax substitution, or when the tax must be
self-assessed and delivered, the debtor entity is notified to pay tax and compensatory interest within 30 days;
failing that the certificate of n.º 1 follows. Administrative-offence or criminal proceedings run independently.
Gives the amount to pay and whether the certificate issues on day `hoje`. -/
def cobrancaSubstituto (imposto juros : Cents) (notificacao : Date) (hoje : Nat) (pago : Bool) : Cents × Bool :=
  (imposto + juros, certidaoDivida (notificacao.toDays + 30) hoje pago)

/-! ## 8. Ancillary duties: 113, 116, 119, 123, 124-A, 125 -/

/-- Source: Lei 82-E/2014 [anexo] art. 113 n.º 1 (vigor 1900-01-01). Who files the annual accounting and tax information:
those who have or must have organised accounts, or must file any of its annexes. -/
def obrigado113 (temContabilidade devTerContabilidade obrigadoAnexo : Bool) : Bool :=
  temContabilidade || devTerContabilidade || obrigadoAnexo

/-- Source: Lei 82-E/2014 [anexo] art. 113 n.º 2 (vigor 1900-01-01). Filed electronically up to 15 July of the year after
the one reported, whether or not that is a working day. -/
def prazo113 (ano : Nat) : Date := ⟨ano + 1, 7, 15⟩

/-- A category B taxpayer, for the registers of 116.º. -/
structure CatB where
  contabilidadeOrganizada : Bool
  obrigadoContabilidade : Bool
  /-- accounting system adequate for determining and auditing the tax -/
  sistemaAdequado : Bool
  /-- agricultural, forestry or livestock activity -/
  agricola : Bool
  /-- income from isolated acts, CIRS 3.º n.º 2 h), i) -/
  atoIsolado : Bool
  /-- VAT small-business exemption, CIVA 53.º -/
  isento53 : Bool
  /-- invoices issued only through the tax authority's applications -/
  faturasSoAT : Bool
  /-- keeps the books of the agricultural accounting network or the Gestagro listings -/
  livrosRICAouGestagro : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 116 n.os 1, 5, 6 (vigor 2025-03-29). Duty to keep the registers of n.º 1 (those of
CIVA 50.º n.º 1 a) to c) and a separate one of expenses refunded by clients): no organised accounts; waived for
isolated acts, for exempt CIVA 53.º taxpayers without (duty of) organised accounts who invoice only through the tax
authority's applications, and for those with an adequate accounting system. -/
def registosN1 (t : CatB) : Bool :=
  !t.contabilidadeOrganizada &&
  !(t.atoIsolado || (t.isento53 && !t.obrigadoContabilidade && t.faturasSoAT)) &&
  !(!t.obrigadoContabilidade && t.sistemaAdequado)

/-- Source: Lei 82-E/2014 [anexo] art. 116 n.os 2, 3, 6 (vigor 2025-03-29). Farmers, foresters and stockbreeders must
"ainda" register movements of products, livestock and materials, and fixed assets; books of the agricultural network
or Gestagro listings may replace these registers (second component). Read, as "ainda" suggests, for holders without
organised accounts. -/
def registosN2 (t : CatB) : Bool × Bool :=
  (!t.contabilidadeOrganizada && t.agricola && !(!t.obrigadoContabilidade && t.sistemaAdequado),
   t.livrosRICAouGestagro)

/-- Source: Lei 82-E/2014 [anexo] art. 116 n.º 4 (vigor 2025-03-29). Rules for the registers of n.º 1 a): entries within 60
days (counted from the operation, the text naming no start), sums received for client expenses in a current account,
every entry supported by documents. -/
def lancamentoRegular (operacao lancamento : Date) (provisaoDeCliente emContaCorrente documentado : Bool) : Bool :=
  decide (lancamento.toDays ≤ operacao.toDays + 60) && (!provisaoDeCliente || emContaCorrente) && documentado

/-- The waiver of n.º 5 covers only the registers of n.º 1: a farmer under CIVA 53.º who invoices only through the
Portal still owes the agricultural registers of n.º 2. -/
theorem agricultor_isento_mantem_n2 :
    let t : CatB := ⟨false, false, false, true, false, true, true, false⟩
    registosN1 t = false ∧ (registosN2 t).1 = true := by decide

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 1 c), d) (vigor 2025-07-01). Return of income paid and tax withheld.
Employment income, even exempt or not taxed: day 10 of the next month, unless a portaria allows yearly delivery
(`none`: the date is then the portaria's); other income: end of February of the next year. -/
def declaracao119 (trabalhoDependente entregaAnualPorPortaria : Bool) (pagamento : Date) : Option Date :=
  if trabalhoDependente then (if entregaAnualPorPortaria then none else some (diaMes pagamento 1 10))
  else some (fimMes (pagamento.y + 1) 2)

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 1 b), d) (vigor 2025-07-01). When a fact changes the income or creates a duty
to declare it: 15 days for the document to the taxpayer, 30 days for the return to the tax authority. Day numbers. -/
def prazosAlteracao119 (facto : Date) : Nat × Nat := (facto.toDays + 15, facto.toDays + 30)

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 1 b), n.º 3, n.º 12 c) (vigor 2025-07-01). Yearly statement to the taxpayer, up to
20 January of the next year; for income at CIRS 71.º rates of residents, only at the express request of one who
intends to aggregate it. -/
def documento119 (ano : Nat) (taxa71 residente pedidoParaEnglobar : Bool) : Option Date :=
  if taxa71 && residente && !pedidoParaEnglobar then none else some ⟨ano + 1, 1, 20⟩

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 2 a) (vigor 2025-07-01). Debtors of CIRS 71.º income whose holders enjoy
exemption, waiver of withholding or a reduced rate file a return up to the end of July each year. -/
def declaracaoIsencoes119 (anoEntrega : Nat) (beneficio : Bool) : Option Date :=
  if beneficio then some (fimMes anoEntrega 7) else none

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 7 a) (vigor 2025-07-01). Income due to non-residents: return up to the end of
the second month after that of the payment, maturity, availability, settlement or quantification. -/
def declaracaoNaoResidente119 (facto : Date) : Date := fimMes (mesMais facto 2).1 (mesMais facto 2).2

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 8 (vigor 2025-07-01). Employers declare option, subscription, award and similar
plans for workers or board members, even if set up by a related entity (knowledge is presumed), up to 30 June of the
next year. -/
def planosOpcoes119 (ano : Nat) : Date := ⟨ano + 1, 6, 30⟩

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 9 b), n.º 14 (vigor 2025-07-01). Up to 20 January each year: copy of the register
of plan gains to the beneficiary, and the banks' document with quantity, dates, historic cost and sale value of
securities sold. -/
def copiaRegisto119 (anoEntrega : Nat) : Date := ⟨anoEntrega, 1, 20⟩

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 15 (vigor 2025-07-01). Historic acquisition value in the banks' document
of n.º 14: the known one or, when date and value are unknown, that of the final part of CIRS 48.º a): lowest
quotation of the two years before the sale, unless a lower value is declared. -/
def valorHistorico119 (conhecido : Option Cents) (cotacoes : List (Date × Cents)) (declarado : Option Cents)
    (alienacao : Date) : Option Cents :=
  valorAquisicao48 (.cotado conhecido cotacoes declarado) alienacao

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 12 b) (vigor 2025-07-01). Income of residents at CIRS 71.º rates or with final
withholding: return up to the end of February for the preceding year. -/
def declaracaoDefinitivas119 (ano : Nat) : Date := fimMes (ano + 1) 2

/-- Source: Lei 82-E/2014 [anexo] art. 119 n.º 11 (vigor 2025-07-01). For securities income the duties fall on the
registering or depositary entity instead of the debtor. -/
def responsavel119 {E : Type} (valoresMobiliarios : Bool) (devedor depositaria : E) : E :=
  if valoresMobiliarios then depositaria else devedor

/-- The non-resident return is never due after the end-February return of residents' income, and falls on the same
day exactly for December payments. -/
theorem naoResidente_antes (y m d : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    declaracaoNaoResidente119 ⟨y, m, d⟩ ≤ fimMes (y + 1) 2 ∧
      (declaracaoNaoResidente119 ⟨y, m, d⟩ = fimMes (y + 1) 2 ↔ m = 12) := by
  by_cases hm : m = 12
  · subst hm
    have e : declaracaoNaoResidente119 ⟨y, 12, d⟩ = fimMes (y + 1) 2 := by
      simp [declaracaoNaoResidente119, fimMes, mesMais]
    rw [e]; exact ⟨Nat.le_refl (fimMes (y + 1) 2).key, by simp⟩
  · constructor
    · have a := (Law.LGT.Deadlines.dim_bounds (y + (m - 1 + 2) / 12) ((m - 1 + 2) % 12 + 1)).2
      have b := (Law.LGT.Deadlines.dim_bounds (y + 1) 2).1
      show (y + (m - 1 + 2) / 12) * 10000 + ((m - 1 + 2) % 12 + 1) * 100 +
        daysInMonth (y + (m - 1 + 2) / 12) ((m - 1 + 2) % 12 + 1) ≤
          (y + 1) * 10000 + 2 * 100 + daysInMonth (y + 1) 2
      omega
    · refine ⟨fun h => ?_, fun h => absurd h hm⟩
      have h := congrArg Date.m h
      have h : (m - 1 + 2) % 12 + 1 = 2 := h
      omega

/-- Who is bound by 123.º. -/
structure Ato123 where
  /-- acts or contracts subject to land registration -/
  registoPredial : Bool
  /-- operations of CIRS 10.º n.º 1 b), e), f), g) -/
  operacao10 : Bool
  /-- capable of producing income subject to IRS -/
  podeGerarIRS : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 123 (vigor 1900-01-01). Notaries, registrars, court clerks and those competent to
authenticate private documents who title acts subject to land registration or take part in securities or derivative
operations report electronically, up to day 15 of each month, the acts and final decisions of the previous month that
may produce IRS income. Gives the deadline for an act or final decision of day `t`. -/
def prazo123 (a : Ato123) (t : Date) : Option Date :=
  if (a.registoPredial || a.operacao10) && a.podeGerarIRS then some (diaMes t 1 15) else none

/-- Source: Lei 82-E/2014 [anexo] art. 124-A n.os 1, 3 (vigor 2026-06-08). Reporting crypto-asset service providers (DL 61/2013,
6.º-D) report each year, up to 31 May, the previous calendar year's data on users who are reportable and tax
resident in Portugal, or who have controlling persons who are reportable and resident; except users already reported
in a qualifying non-EU jurisdiction (6.º-D n.º 9, input). -/
def comunicacao124A (prestadorReportante utilizadorResidente controladorResidente jaComunicado6Dn9 : Bool)
    (ano : Nat) : Option Date :=
  if prestadorReportante && (utilizadorResidente || controladorResidente) && !jaComunicado6Dn9
  then some ⟨ano + 1, 5, 31⟩ else none

/-- Source: Lei 82-E/2014 [anexo] art. 125 n.º 1 (vigor 1900-01-01). Registering or depositary entities of securities, besides
the duties of CIRS 119.º: report of registrations to the tax authority up to the end of July; statement to investors of
the previous year's movements up to 20 January. Dates in the year of delivery. -/
def prazos125 (anoEntrega : Nat) : Date × Date := (fimMes anoEntrega 7, ⟨anoEntrega, 1, 20⟩)

/-- Source: Lei 82-E/2014 [anexo] art. 125 n.º 2 (vigor 1900-01-01). Such entities that are neither resident nor have a
permanent establishment in Portugal must designate a representative resident there. -/
def representante125 (residente estabelecimentoEstavel : Bool) : Bool := !residente && !estabelecimentoEstavel

/-! ## 9. Tax representative: 130, 130-A -/

/-- State of residence, or to which the resident goes. -/
inductive Estado where
  | UE
  | EEE (cooperacaoEquivalente : Bool)
  | terceiro
  deriving DecidableEq, Repr

inductive Pessoa130 where
  | naoResidente (comRendimentosIRS : Bool)
  | residenteAusente (partida regresso : Date)
  | residentePresente

/-- Source: Lei 82-E/2014 [anexo] art. 130 n.os 1, 2 (vigor 1900-01-01). A representative resident in Portugal is compulsory
for non-residents with IRS income and for residents absent for more than six months; merely optional when the State is
in the EU, or in the EEA and bound to equivalent administrative cooperation. -/
def representanteObrigatorio (p : Pessoa130) (e : Estado) : Bool :=
  (match p with
   | .naoResidente r => r
   | .residenteAusente a b => decide (addMonths a 6 < b)
   | .residentePresente => false) &&
  (match e with
   | .UE => false
   | .EEE coop => !coop
   | .terceiro => true)

/-- Source: Lei 82-E/2014 [anexo] art. 130 n.º 4 (vigor 1900-01-01). Failing the designation required by n.º 1, the
notifications of the Code are not made (whatever the penalty), though the taxpayer may learn of their content at the
competent office. -/
def haNotificacoes130 (p : Pessoa130) (e : Estado) (designou : Bool) : Bool :=
  !representanteObrigatorio p e || designou

/-- **Finding.** LGT 19.º n.º 15 frees from the representative whoever joins the electronic notification services; CIRS
130.º has no such exception. A non-resident in a third State with IRS income who relies on the LGT complies with it and
still falls under 130.º n.º 4, which suppresses the very notifications the electronic address is for. -/
theorem representante_conflito_LGT :
    Law.Fiscal.CIVA_LGT.cumpre true ⟨false, true⟩ = true ∧
      representanteObrigatorio (.naoResidente true) .terceiro = true ∧
      haNotificacoes130 (.naoResidente true) .terceiro false = false := by decide

/-- Source: Lei 82-E/2014 [anexo] art. 130-A (vigor 1900-01-01). The representative may resign by written communication to the
represented person's last known address; towards the tax authority the resignation takes effect when communicated to it
(`comunicadaAT`), which then has 90 days to make the changes. Gives effect on day `hoje` and the last day for the
changes (day numbers). -/
def renuncia130A (comunicadaRepresentado : Bool) (comunicadaAT : Option Date) (hoje : Date) : Bool × Option Nat :=
  match comunicadaAT with
  | some d => (comunicadaRepresentado && decide (d.toDays ≤ hoje.toDays), some (d.toDays + 90))
  | none => (false, none)

/-- Extra condition of LGT 19.º n.º 10 (DL 398/1998 [anexo], added by Lei 114/2017 art. 268): one year since the appointment, or a new representative. -/
def condicaoLGT19n10 (nomeacao hoje : Date) (novoRepresentante : Bool) : Bool :=
  decide (addYears nomeacao 1 ≤ hoje) || novoRepresentante

/-- **Finding.** For the same resignation, CIRS 130.º-A n.º 2 gives effect on communication, while LGT 19.º n.º 10
also requires one year since the appointment or a successor: whenever neither holds, the two disagree. -/
theorem renuncia_conflito_LGT (nomeacao hoje : Date) (h : hoje < addYears nomeacao 1) :
    (renuncia130A true (some hoje) hoje).1 = true ∧ condicaoLGT19n10 nomeacao hoje false = false := by
  have h' : ¬ addYears nomeacao 1 ≤ hoje := Nat.not_le.mpr h
  simp [renuncia130A, condicaoLGT19n10, h']

end Law.Acts.Lei_82_E_2014.P002
