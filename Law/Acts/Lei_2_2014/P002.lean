import Law.Common
import Law.Civil.GeralObrigacoes
import Law.IRC.Regimes

/-!
# CIRC (Lei 2/2014, anexo): capital gains, reinvestment, derivatives, patent box, participation
# holding period, non-commercial entities, foreign establishments, indirect methods, transfer pricing

Articles formalized: 46, 47, 48, 49, 50-A, 51-A, 53, 54-A, 57, 62, 63. None triaged.

## Units
Money is integer cents. Where the statute prescribes a fraction, the function returns the exact value
multiplied by a constant named in its docstring (`100`, `1000`, `2·V`, …) instead of rounding.
Percentages of holdings and tax rates are in milli-percent. Periods of months and years end as in
`Law.Civil.GeralObrigacoes.addMonths`; ends of months come from `Law.IRC.Regimes.lastDayMonthAfter`.

## Readings chosen
* 46 n.º 2, final part, and n.º 9: the minimum depreciation quotas that may not be deducted in another
  period, and those of years under the simplified regime, reduce the acquisition value.
* 46 n.º 8 b): the cap "até ao montante do valor de aquisição" is read against the original cost
  (`custoPartes`) or against the cost already raised by n.º 8 a) (`custoPartesCumulativo`);
  `custoPartes_leituras` gives the cases where they differ.
* 46 n.os 14 and 15 fix the cost "desde que" book value does not exceed market value and say nothing
  for the opposite case: the function returns `none` there. N.º 19 is read as replacing the value, not
  as bringing back the entities that n.º 16 excludes.
* 48 n.º 1 b) 2): the year runs from the end of the tax period of the reinvestment or, if later, of the
  realization. N.º 6 speaks only of a reinvestment that is not made; nothing in the article states
  the 15 % increase for an asset bought in time and then held for less than the year.
* 50-A n.º 7: the accumulated negative balance is the running sum of all earlier periods of the right.
  With DT = 0 the fraction of n.º 8 has no value, and the function returns `none`.
* 53 n.º 2: the opening words in the DB still say "doze períodos", while a) has no limit. Lei 24-D/2022,
  artigo 227.º, rewrote only a) and earlier amending acts show a different opening line, so this looks
  like a leftover of the consolidation and not a rule. We follow a) and do not report it.
* 54-A n.os 5 and 9 b): n.º 5 (losses used) is applied while the option is in force and n.º 9 b) (profits left
  out) after it ended; whether n.º 5 also survives the end of the option is not stated.
* 54-A n.os 4, 5 and 9: the amounts already recaptured are subtracted from the ceiling
  (`lucroSujeito`); `recaptura_leituras` shows when a period-by-period reading taxes more.
* 62 n.º 1: "nos três anos posteriores ao do … ato" counts calendar years after the year of the act;
  taken literally it does not cover a revision in the year of the act itself, and the function refuses it.
* 53 n.º 1 ("soma algébrica") with n.º 2: a business or capital loss of the period is not set against other
  categories, only carried forward within its own (`rendimentoGlobal_100`).
* 54-A n.º 1 a): the 60 % rate test ("cuja taxa legal") is attached to the similar tax only, not to the
  taxes of the Directive.
* 63 n.º 4 d): the majority of common or linked members is required in the bodies of both entities.

## Findings
* `titulo_desconto_nunca_mais_valia`: 46 n.º 3 e) prescribes how to strip the accrued issue discount from
  the realization value of a debt security, but n.º 6 b) takes exactly those securities out of the notion
  of capital gain when they are sold (if both describe the same class of securities).
* `prazo_opcao_degrau`: under 54-A n.º 10 an establishment set up on the last day of the third month has
  zero days to opt, one set up the next day has 30 (literal reading of "após esse prazo").
* `negligente_so_pelo_circ`: 62 CIRC lets a taxpayer whose own negligence caused the error obtain the
  exceptional revision that 78 n.º 4 LGT refuses in the same three years, if 62 is a special rule to which the
  LGT condition is not added.

## Left out
46 n.º 7: the part of the cost (artigo 76.º) is an input. 49 n.º 10 (power to recharacterise by substance).
62 n.º 2 (refers to artigos 60.º and 61.º for
notification and request for revision). 50-A n.º 9 a) (which costs count) is in the description of the inputs. 54-A n.os 3 and 12 (separate-entity
profit, "critérios adequados"). 63 n.os 2, 10, 14 and 15 (illustrations, timing by relevance, treaties,
ministerial order) and the judgment of comparability in n.os 1 and 3, which is an input.
-/

namespace Law.Acts.Lei_2_2014.P002
open Law Law.Date Law.Civil.GeralObrigacoes
open Law.IRC.Regimes (lastDayMonthAfter)

/-- Linear arithmetic after unfolding the unit abbreviations `Cents` and `Rate` to `Int`. -/
local macro "lin" : tactic => `(tactic| ((try simp only [Cents, Rate] at *); omega))

/-! ## Artigo 46.º: notion and computation of capital gains -/

inductive Instrumento
  | parteDeCapital
  /-- `desconto`: the remuneration consists, wholly or partly, of the difference between redemption
  (or amortization) value and issue price. -/
  | tituloDivida (desconto : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Kind of asset. Reclassification as "ativo não corrente detido para venda" does not change it. An
investment property is `propriedadeInvestimento` even if booked as a tangible fixed asset. -/
inductive Elemento
  | ativoFixoTangivel
  | ativoIntangivel
  | ativoBiologicoNaoConsumivel
  | propriedadeInvestimento
  /-- `justoValor`: recognised at fair value under artigo 18.º n.º 9 a) or b). -/
  | instrumentoFinanceiro (i : Instrumento) (justoValor : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Acts that may be an onerous transfer. -/
inductive Ato
  /-- Sale, exchange, contribution … under any onerous title. -/
  | tituloOneroso
  | gratuito
  | promessa (tradicao : Bool)
  | mudancaModeloValorizacao (relevanteFiscalmente : Bool)
  /-- Assets passing in a merger, division or contribution of assets; the transferor is the merged,
  divided or contributing company. -/
  | transferenciaEmReorganizacao (pelaTransmitente : Bool)
  /-- Extinction or delivery by the members of the shares of merged, divided or acquired companies. -/
  | entregaPartesPelosSocios
  /-- Cancellation of the shares the beneficiary held in the merged or divided companies. -/
  | anulacaoPartesDaBeneficiaria
  | remicaoOuAmortizacao (comReducaoCapital : Bool)
  | anulacaoPorReducaoCapital (paraCobrirPrejuizos socioFicaSemParticipacao : Bool)
  /-- Allocation by a resident entity to its establishment abroad; `opcao54A`: the option of artigo
  54.º-A n.º 1 was exercised for that establishment. -/
  | afetacaoAEstabelecimentoExterior (opcao54A : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 5 (vigor 2019-05-04). Which acts are onerous transfers, with the condition attached to each ("logo que verificada a tradição", "com redução de capital", "deixe de nela deter qualquer participação", …); `false` means n.º 5 does not bring the act in. -/
def Ato.oneroso : Ato → Bool
  | .tituloOneroso => true
  | .gratuito => false
  | .promessa t => t
  | .mudancaModeloValorizacao r => r
  | .transferenciaEmReorganizacao t => t
  | .entregaPartesPelosSocios => true
  | .anulacaoPartesDaBeneficiaria => true
  | .remicaoOuAmortizacao r => r
  | .anulacaoPorReducaoCapital p s => p && s
  | .afetacaoAEstabelecimentoExterior o => o

inductive Facto
  | transmissao (a : Ato)
  | sinistro
  | afetacaoFinsAlheios
  deriving DecidableEq, Repr

structure Operacao where
  elemento : Elemento
  facto : Facto
  /-- Delivery by the lessee to the lessor of goods under financial leasing. -/
  entregaLocacaoFinanceira : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 1 a) and b) (vigor 2019-05-04). Assets that can generate capital gains: all but financial instruments at fair value under artigo 18.º n.º 9 a) or b), and assets not listed. -/
def Elemento.abrangido : Elemento → Bool
  | .ativoFixoTangivel | .ativoIntangivel | .ativoBiologicoNaoConsumivel | .propriedadeInvestimento => true
  | .instrumentoFinanceiro _ jv => !jv
  | .outro => false

def Elemento.tituloComDesconto : Elemento → Bool
  | .instrumentoFinanceiro (.tituloDivida d) _ => d
  | _ => false

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 6 (vigor 2019-05-04). Results that are not capital gains: (a) return of leased goods by the lessee; (b) onerous transfer, or permanent allocation to outside purposes, of debt securities remunerated wholly or partly by the issue discount. -/
def Operacao.excluida (o : Operacao) : Bool :=
  o.entregaLocacaoFinanceira ||
    (o.elemento.tituloComDesconto &&
      match o.facto with
      | .transmissao _ | .afetacaoFinsAlheios => true
      | .sinistro => false)

/-- Source: Lei 2/2014 [anexo] art. 46 n.os 1, 5 and 6 (vigor 2019-05-04). The result of an operation is a realized capital gain or loss: covered asset, and onerous transfer, casualty or permanent allocation to outside purposes, not excluded by n.º 6. -/
def Operacao.geraMaisValia (o : Operacao) : Bool :=
  o.elemento.abrangido && !o.excluida &&
    match o.facto with
    | .transmissao a => a.oneroso
    | .sinistro | .afetacaoFinsAlheios => true

/-- How the realization value is measured. -/
inductive Realizacao
  /-- Exchange. `bensFuturos`: the goods received are future goods, valued at the exchange date. -/
  | troca (bensFuturos : Bool) (mercadoRecebidos mercadoNaDataDaTroca dinheiroRecebido dinheiroPago : Cents)
  | expropriacaoOuSinistro (indemnizacao : Cents)
  | afetacaoFinsAlheios (mercado : Cents)
  | reorganizacao (mercadoTransmitidos : Cents)
  /-- Debt security: `juros` accrued since the last due date (or the issue, first placement or
  endorsement if none has yet occurred) up to the transfer; `descontoCorrido` the part of
  (redemption value − issue price) for that time. -/
  | tituloDivida (transacao juros descontoCorrido : Cents)
  | afetacaoEstabelecimento54A (mercadoNaAfetacao : Cents)
  | outros (contraprestacao : Cents)
  deriving Repr

/-- Source: Lei 2/2014 [anexo] art. 46 n.os 3 and 4 (vigor 2019-05-04). Realization value: exchange = market value received plus cash received minus cash paid (future goods at the value of the exchange date); indemnity; market value; price of a debt security net of accrued interest and accrued issue discount; otherwise the consideration. -/
def Realizacao.valor : Realizacao → Cents
  | .troca futuros m mTroca recebido pago => (if futuros then mTroca else m) + recebido - pago
  | .expropriacaoOuSinistro i => i
  | .afetacaoFinsAlheios m => m
  | .reorganizacao m => m
  | .tituloDivida t j d => t - j - d
  | .afetacaoEstabelecimento54A m => m
  | .outros c => c

structure Custo where
  aquisicao : Cents
  /-- Depreciation and amortization accepted for tax. -/
  depreciacoes : Cents
  /-- Impairments and other value corrections of artigos 28.º-A and 31.º-B. -/
  imparidades : Cents
  /-- Amounts recognised as tax cost under artigo 45.º-A. -/
  gastos45A : Cents
  /-- Minimum quotas not practised, which artigo 31.º-A n.º 3 bars from other periods (n.º 2, final
  part), and minimum quotas of the years under the simplified regime (n.º 9). -/
  quotasMinimas : Cents

/-- Source: Lei 2/2014 [anexo] art. 46 n.os 2 and 9 (vigor 2019-05-04). Corrected acquisition value: cost less accepted depreciation, impairments, artigo 45.º-A amounts and minimum quotas. -/
def Custo.corrigido (c : Custo) : Cents :=
  c.aquisicao - c.depreciacoes - c.imparidades - c.gastos45A - c.quotasMinimas

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 2 (vigor 2019-05-04). Gain (positive) or loss (negative): realization value net of its inherent charges, less the corrected acquisition value. -/
def maisValia (r : Realizacao) (encargos : Cents) (c : Custo) : Cents :=
  (r.valor - encargos) - c.corrigido

/-- FINDING. No sale (or allocation to outside purposes) of a debt security with issue discount yields a
capital gain or loss, by n.º 6 b). So the limb of n.º 3 e) that strips the accrued discount from the
realization value, written for "títulos cuja remuneração seja constituída, total ou parcialmente, por
aquela diferença", has no capital gain to which it can apply. This depends on taking the two descriptions
as the same class (n.º 6 b) adds only "ou de amortização" and "primeira colocação ou endosso") and on the
realization value serving only to compute gains under this article: artigo 86.º-B n.º 6 (simplified regime)
also uses a "valor de realização", so the limb keeps a use there if n.º 6 b) is not carried over to it. -/
theorem titulo_desconto_nunca_mais_valia (jv loc : Bool) (f : Facto) (h : f ≠ .sinistro) :
    (Operacao.mk (.instrumentoFinanceiro (.tituloDivida true) jv) f loc).geraMaisValia = false := by
  cases f <;> cases jv <;> cases loc <;> simp_all [Operacao.geraMaisValia, Operacao.excluida,
    Elemento.abrangido, Elemento.tituloComDesconto]

/-- The interest part of n.º 3 e) does have a use: the sale of a security without discount. -/
theorem titulo_sem_desconto_mais_valia :
    (Operacao.mk (.instrumentoFinanceiro (.tituloDivida false) false) (.transmissao .tituloOneroso)
      false).geraMaisValia = true := by decide

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 7 (vigor 2019-05-04). Division: gain on shares = market value of the beneficiary's shares attributed to the member (or of the detached assets) less the part of the cost of the shares in the divided company that corresponds to the detached assets (fixed under artigo 76.º n.os 3, 5 or 6, an input). -/
def maisValiaCisao (mercado parteCustoDestacada : Cents) : Cents := mercado - parteCustoDestacada

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 13 (vigor 2019-05-04). Merger: when the member receives no shares, gain = market value of the merged company's shares at the date of the operation less their cost; `none` when shares are attributed (n.º 13 does not apply). -/
def maisValiaFusaoSemPartes (partesAtribuidas : Bool) (mercadoFundida custo : Cents) : Option Cents :=
  if partesAtribuidas then none else some (mercadoFundida - custo)

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 8 (vigor 2019-05-04). Cost of a holding: plus the members' payments to cover losses, minus the sums returned by capital reduction, these only up to the original acquisition value. -/
def custoPartes (aquisicao cobertura reducao : Cents) : Cents :=
  aquisicao + cobertura - min reducao aquisicao

/-- The other reading of n.º 8 b): the cap is the cost already raised by n.º 8 a). -/
def custoPartesCumulativo (aquisicao cobertura reducao : Cents) : Cents :=
  aquisicao + cobertura - min reducao (aquisicao + cobertura)

/-- The two readings of the cap differ exactly when loss cover was paid and the capital returned
exceeds the original cost; the first then leaves the higher cost. -/
theorem custoPartes_leituras (a c r : Cents) (hc : 0 ≤ c) :
    custoPartesCumulativo a c r ≤ custoPartes a c r ∧
    (custoPartesCumulativo a c r ≠ custoPartes a c r ↔ 0 < c ∧ a < r) := by
  simp only [custoPartes, custoPartesCumulativo]; lin

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 8 a) and b), final parts (vigor 2019-05-04). Both corrections are spread equally over the shares held: correction falling on `k` of the `n` shares, multiplied by `n`. -/
def correcaoPorPartes_n (montante : Cents) (k : Nat) : Int := montante * k

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 10 (vigor 2019-05-04). Exchange rate for day `d` (day number): the quotation of that day or, if there is none, the last earlier one. -/
def cambio (cotacao : Nat → Option Int) : Nat → Option Int
  | 0 => cotacao 0
  | d + 1 => match cotacao (d + 1) with
    | some r => some r
    | none => cambio cotacao d

/-- The rate used is a real quotation, not later than the operation, with no newer one in between. -/
theorem cambio_ultima (c : Nat → Option Int) (d : Nat) (r : Int) (h : cambio c d = some r) :
    ∃ e, e ≤ d ∧ c e = some r ∧ ∀ f, e < f → f ≤ d → c f = none := by
  induction d with
  | zero => exact ⟨0, Nat.le_refl _, h, fun f h1 h2 => by omega⟩
  | succ d ih =>
    unfold cambio at h
    split at h
    · next x hx => exact ⟨d + 1, Nat.le_refl _, by rw [hx]; exact h, fun f h1 h2 => by omega⟩
    · next hx =>
      obtain ⟨e, he, hce, hn⟩ := ih h
      refine ⟨e, by omega, hce, fun f h1 h2 => ?_⟩
      by_cases hf : f = d + 1
      · rw [hf]; exact hx
      · exact hn f h1 (by omega)

/-- A purchase of `qtd` shares of the same nature and rights at `custoUnitario` each. -/
structure Lote where
  qtd : Nat
  custoUnitario : Cents

def qtdTotal : List Lote → Nat
  | [] => 0
  | l :: ls => l.qtd + qtdTotal ls

def custoTotal : List Lote → Cents
  | [] => 0
  | l :: ls => l.qtd * l.custoUnitario + custoTotal ls

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 11 (vigor 2019-05-04). Cost of `q` shares sold when the lots are listed from oldest to newest: the shares transferred are those acquired longest ago. `none` if fewer than `q` are held. -/
def custoFifo : List Lote → Nat → Option Cents
  | _, 0 => some 0
  | [], _ + 1 => none
  | l :: ls, q + 1 =>
    if q + 1 ≤ l.qtd then some ((q + 1 : Nat) * l.custoUnitario)
    else (custoFifo ls (q + 1 - l.qtd)).map (l.qtd * l.custoUnitario + ·)

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 12, opening words (vigor 2019-05-04). Optional weighted average cost: cost of `q` shares sold, multiplied by the total number held. -/
def custoMedio_total (ls : List Lote) (q : Nat) : Int := custoTotal ls * q

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 12 b) (vigor 2019-05-04). The average-cost option is properly used when applied to all shares of the same portfolio and, if abandoned, abandoned no earlier than three years after it began. -/
def opcaoCustoMedioRegular (todaACarteira : Bool) (inicio : Date) (abandono : Option Date) : Bool :=
  todaACarteira && match abandono with
    | none => true
    | some t => decide (addMonths inicio 36 ≤ t)

/-- Selling the whole holding, FIFO and average cost give the same total cost, so the option of n.º 12
only shifts gains between periods, apart from the loss of the monetary correction (n.º 12 a)). -/
theorem fifo_tudo (ls : List Lote) : custoFifo ls (qtdTotal ls) = some (custoTotal ls) := by
  induction ls with
  | nil => rfl
  | cons l ls ih =>
    simp only [qtdTotal, custoTotal]
    cases hq : l.qtd + qtdTotal ls with
    | zero =>
      have h1 : l.qtd = 0 := by omega
      have h2 : qtdTotal ls = 0 := by omega
      rw [h2] at ih
      have h3 : custoTotal ls = 0 := by
        cases ls <;> simp_all [custoFifo, custoTotal]
      simp [custoFifo, h1, h3]
    | succ q =>
      simp only [custoFifo]
      split
      · have h2 : qtdTotal ls = 0 := by omega
        have h1 : l.qtd = q + 1 := by omega
        rw [h2] at ih
        have h3 : custoTotal ls = 0 := by
          cases ls <;> simp_all [custoFifo, custoTotal]
        rw [h3, h1]; simp
      · have : q + 1 - l.qtd = qtdTotal ls := by omega
        rw [this, ih]; rfl

/-- Facts for n.º 16, on an entity that moves its seat or effective management to Portugal. -/
structure Transferencia where
  jaTinhaSedeOuDirecaoEmPortugal : Bool
  eraResidenteNoutroEstadoPorConvencao : Bool
  eraResidenteEmPortugalPorConvencao : Bool
  ficaResidenteNoutroEstadoPorConvencao : Bool

/-- Source: Lei 2/2014 [anexo] art. 46 n.º 16 (vigor 2019-05-04). Entities to which n.º 15 does not apply: those that already had seat or management here without being treaty residents elsewhere, those already treaty residents here, and those that remain treaty residents elsewhere after the transfer. -/
def Transferencia.excluida (t : Transferencia) : Bool :=
  (t.jaTinhaSedeOuDirecaoEmPortugal && !t.eraResidenteNoutroEstadoPorConvencao) ||
    t.eraResidenteEmPortugalPorConvencao || t.ficaResidenteNoutroEstadoPorConvencao

/-- How the item enters the Portuguese tax base. -/
inductive Entrada
  /-- N.º 14: the item ceases to be allocated to an establishment abroad. -/
  | desafetacao
  /-- N.º 15: its owner transfers seat or management here; `imputavelAEstabelecimentoPortugues`: the
  item was already attributable to an establishment here. -/
  | transferencia (t : Transferencia) (imputavelAEstabelecimentoPortugues : Bool)

/-- Source: Lei 2/2014 [anexo] art. 46 n.os 14 to 19 (vigor 2019-05-04). Tax cost of an item entering the Portuguese base, current or not. Asset: net book value, provided it does not exceed market value; liability: net book value. If the item or entity comes from another EU State, the taxpayer may choose the value used there, if it reflects market value (`valorUE = some v`). `none`: these rules fix no value. -/
def custoEntrada (e : Entrada) (passivo : Bool) (contabilistico mercado : Cents)
    (valorUE : Option Cents) (valorUEReflecteMercado optaValorUE : Bool) : Option Cents :=
  let abrangido := match e with
    | .desafetacao => true
    | .transferencia t imputavel => !t.excluida && !imputavel
  let regraGeral := if passivo || decide (contabilistico ≤ mercado) then some contabilistico else none
  if !abrangido then none
  else match valorUE with
    | some v => if optaValorUE && valorUEReflecteMercado then some v else regraGeral
    | none => regraGeral

/-- For an asset within these rules and without the EU option, no value is fixed exactly when the book
value exceeds market value: the article does not say that market value is used instead. -/
theorem custoEntrada_silencio (c m : Cents) (o r : Bool) :
    custoEntrada .desafetacao false c m none r o = none ↔ m < c := by
  simp [custoEntrada]

/-! ## Artigo 47.º: monetary correction -/

/-- Source: Lei 2/2014 [anexo] art. 47 n.º 3 (vigor 1900-01-01). Acquisition date for the correction: for shares received under the special regime and valued at the book value of the old ones, the date of the old ones. -/
def dataAquisicaoCorrecao (propria : Date) (antigasMesmoValor : Option Date) : Date :=
  antigasMesmoValor.getD propria

/-- Source: Lei 2/2014 [anexo] art. 47 n.º 2 (vigor 1900-01-01). Financial instruments get no correction, except shares ("partes de capital"). -/
def Elemento.admiteCorrecao : Elemento → Bool
  | .instrumentoFinanceiro .parteDeCapital _ => true
  | .instrumentoFinanceiro _ _ => false
  | _ => true

/-- Source: Lei 2/2014 [anexo] art. 47 n.os 1 and 2 (vigor 1900-01-01); art. 46 n.º 12 a) (vigor 2019-05-04). The correction applies if at least two years have passed from acquisition to realization, the asset admits it and the taxpayer did not choose average cost for the shares. -/
def temCorrecao (e : Elemento) (custoMedio : Bool) (aquisicao realizacao : Date) : Bool :=
  e.admiteCorrecao && !custoMedio && decide (addMonths aquisicao 24 ≤ realizacao)

/-- Source: Lei 2/2014 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Gain counted for tax, multiplied by 1000: the gain less the updating of the corrected acquisition value. `coef` is the devaluation coefficient of the ministerial order in thousandths (1000 = no devaluation). -/
def maisValiaFiscal_1000 (ganho : Cents) (c : Custo) (coef : Int) (corrige : Bool) : Int :=
  1000 * ganho - if corrige then c.corrigido * (coef - 1000) else 0

/-- The correction is not limited to the gain: an asset sold for exactly its corrected cost gives a tax
loss whenever the currency lost value. -/
theorem correcao_cria_perda (c : Custo) (coef : Int) (hc : 0 < c.corrigido) (hk : 1000 < coef) :
    maisValiaFiscal_1000 0 c coef true < 0 := by
  have := Int.mul_pos hc (show 0 < coef - 1000 by omega)
  simp only [maisValiaFiscal_1000, if_true]; lin

/-! ## Artigo 48.º: reinvestment of the realization value -/

def Elemento.reinvestivel : Elemento → Bool
  | .ativoFixoTangivel | .ativoIntangivel | .ativoBiologicoNaoConsumivel => true
  | _ => false

structure AtivoRealizado where
  elemento : Elemento
  facto : Facto
  adquiridoEm : Date
  realizadoEm : Date
  /-- Bought from, or sold to, an entity in special relations (artigo 63.º n.º 4). -/
  relacoesEspeciais : Bool
  /-- Realized by a company in liquidation. -/
  emLiquidacao : Bool

/-- Source: Lei 2/2014 [anexo] art. 48 n.os 1, 8, 9 and 10 (vigor 2017-01-01). Realized assets whose gains and losses enter the relief: tangible fixed, intangible or non-consumable biological assets (never investment property), held at least one year, sold onerously or lost in an indemnified casualty; not intangibles traded with related entities, reorganisations, allocation to outside purposes or companies in liquidation. -/
def AtivoRealizado.elegivel (a : AtivoRealizado) : Bool :=
  a.elemento.reinvestivel && decide (addMonths a.adquiridoEm 12 ≤ a.realizadoEm) &&
    (match a.facto with
      | .transmissao (.transferenciaEmReorganizacao _) => false
      | .transmissao t => t.oneroso
      | .sinistro => true
      | .afetacaoFinsAlheios => false) &&
    !(decide (a.elemento = .ativoIntangivel) && a.relacoesEspeciais) &&
    !a.emLiquidacao

structure Reinvestimento where
  elemento : Elemento
  /-- Tax period of the reinvestment relative to that of the realization (0 = the same, −1 = the one before). -/
  periodo : Int
  emEstadoDeUso : Bool
  /-- Acquired from an entity in special relations (artigo 63.º n.º 4). -/
  relacoesEspeciais : Bool
  /-- The seller is an IRS or IRC taxpayer: the bar on used goods (n.º 1 b) 1)) names only these, while that
  on intangibles (n.º 8) covers any related entity. -/
  vendedorSujeitoIRSouIRC : Bool
  /-- The amounts of artigos 40.º and 42.º were deducted on this investment. -/
  deducaoArtigos40ou42 : Bool
  /-- Date the asset left the taxpayer, if it did. -/
  alienadoEm : Option Date
  valor : Cents

/-- Source: Lei 2/2014 [anexo] art. 48 n.º 1 a) and b), n.os 3, 8 and 10 (vigor 2017-01-01). A reinvestment counts if made from the period before the realization to the end of the 2nd following one, in an eligible kind of asset, not used goods from a related IRS or IRC taxpayer, not an intangible from a related entity, without artigo 40.º/42.º deductions, and held for a year from the end of the period of the reinvestment or, if later, of the realization. `fim k` is the last day of period `k`. -/
def Reinvestimento.elegivel (r : Reinvestimento) (fim : Int → Date) : Bool :=
  r.elemento.reinvestivel && decide (-1 ≤ r.periodo ∧ r.periodo ≤ 2) &&
    !(r.emEstadoDeUso && r.relacoesEspeciais && r.vendedorSujeitoIRSouIRC) &&
    !(decide (r.elemento = .ativoIntangivel) && r.relacoesEspeciais) &&
    !r.deducaoArtigos40ou42 &&
    match r.alienadoEm with
    | none => true
    | some t => decide (addMonths (fim (max r.periodo 0)) 12 ≤ t)

/-- Source: Lei 2/2014 [anexo] art. 48 n.os 1, 2 and 5 (vigor 2017-01-01). Part of the net balance (gains − losses) `d` of the eligible assets counted in the period of realization, multiplied by `2·v`, where `v` is their total realization value and `i` the reinvestment made or declared as intended in that period's return (0 if none is mentioned). Full reinvestment counts half; partial reinvestment applies the relief to the proportional part; a negative balance counts in full. -/
def incluido_2v (d v i : Int) : Int :=
  if d ≤ 0 then 2 * v * d else 2 * v * d - d * min i v

/-- Source: Lei 2/2014 [anexo] art. 48 n.º 6 (vigor 2017-01-01). Income of the 2nd following period when the intended reinvestment `i` is made only up to `r`: the part of the balance left out of taxable profit for what was not reinvested, increased by 15 %, multiplied by `200·v`. -/
def acrescimo_200v (d v i r : Int) : Int :=
  if d ≤ 0 then 0 else d * max 0 (min i v - min r v) * 115

/-- Declaring an intention `i` and reinvesting `r ≤ i ≤ v` changes the total income counted over the
periods, against not asking for the relief, by `d·(15·i − 115·r)/(200·v)`. -/
theorem reinvestimento_total (d v i r : Int) (hd : 0 < d) (hr : r ≤ i) (hi : i ≤ v) :
    100 * incluido_2v d v i + acrescimo_200v d v i r = 200 * v * d + d * (15 * i - 115 * r) := by
  have h1 : min i v = i := by omega
  have h2 : min r v = r := by omega
  have h3 : max 0 (i - r) = i - r := by omega
  have h4 : ¬ d ≤ 0 := by omega
  simp only [incluido_2v, acrescimo_200v, h1, h2, h3, h4, if_false]
  grind

/-- So the declared intention ends up costing more tax base than never asking for the relief exactly when
less than 3/23 (about 13 %) of the intended amount is reinvested. With nothing reinvested of a full
intention, 107,5 % of the balance is taxed. -/
theorem intencao_prejudica_iff (d v i r : Int) (hd : 0 < d) (hr : r ≤ i) (hi : i ≤ v) :
    200 * v * d < 100 * incluido_2v d v i + acrescimo_200v d v i r ↔ 23 * r < 3 * i := by
  rw [reinvestimento_total d v i r hd hr hi]
  constructor
  · intro h
    have h' : 0 < d * (15 * i - 115 * r) := by omega
    have h2 : ¬ 15 * i - 115 * r ≤ 0 := fun hn => by
      have := Int.mul_le_mul_of_nonneg_left hn (Int.le_of_lt hd)
      omega
    omega
  · intro h
    have := Int.mul_pos hd (show 0 < 15 * i - 115 * r by omega)
    omega

/-! ## Artigo 49.º: derivatives and hedging -/

inductive Cobertura
  | justoValor
  | fluxosDeCaixa
  | investimentoLiquidoEstrangeiro
  deriving DecidableEq, Repr

structure OperacaoCobertura where
  tipo : Cobertura
  /-- The hedged position is one of n.º 4 a) to c): an asset, liability, firm commitment, highly probable
  transaction or net investment in a foreign operation; a group of these with similar risk; or the
  interest rate of a portfolio sharing the hedged risk. -/
  posicaoElegivel : Bool
  relacaoEconomicaIncontestavel : Bool
  /-- High effectiveness: neutralisation by a symmetric position is to be expected. -/
  eficaciaElevada : Bool
  /-- Justifiably contributes to removing or reducing a real risk. -/
  reduzRiscoReal : Bool
  instrumentoDerivado : Bool
  /-- The hedging instrument is another financial asset or liability. -/
  outroInstrumentoFinanceiro : Bool
  riscoCambial : Bool
  /-- Hedges risks of other entities, or of the entity's establishments not taxed under the general regime. -/
  riscoDeTerceirosOuForaDoRegimeGeral : Bool
  /-- Identified and documented in the tax file (relation, aim and strategy of risk management). -/
  documentada : Bool
  /-- The exclusive aim of the operation is the hedge of its type ("cujo objetivo exclusivo seja"). -/
  objetivoExclusivo : Bool

/-- Source: Lei 2/2014 [anexo] art. 49 n.os 4, 5 and 6 (vigor 1900-01-01). When an operation is a hedge: eligible position, undisputed economic relation with high effectiveness, reduction of a real risk; the instrument a derivative or, for currency risk only, any financial asset or liability; not for others' risks, and documented. -/
def OperacaoCobertura.qualifica (o : OperacaoCobertura) : Bool :=
  o.posicaoElegivel && o.relacaoEconomicaIncontestavel && o.eficaciaElevada && o.reduzRiscoReal &&
    (o.instrumentoDerivado || (o.riscoCambial && o.outroInstrumentoFinanceiro)) &&
    !o.riscoDeTerceirosOuForaDoRegimeGeral && o.documentada

/-- Source: Lei 2/2014 [anexo] art. 49 n.º 7 (vigor 1900-01-01). Failing the requirements of n.º 4 disqualifies the hedge from that date on, not backwards. -/
def coberturaEm (o : OperacaoCobertura) (requisitosFalhamEm : Option Date) (t : Date) : Bool :=
  o.qualifica && match requisitosFalhamEm with
    | none => true
    | some f => decide (t < f)

/-- Source: Lei 2/2014 [anexo] art. 49 n.os 2 and 3, opening words (vigor 1900-01-01). Hedge regime applied on day `t`: that of its type if the operation still qualifies and has that hedge as its exclusive aim; `none` leaves the general rule of n.º 1. -/
def regimeCobertura (o : OperacaoCobertura) (requisitosFalhamEm : Option Date) (t : Date) : Option Cobertura :=
  if coberturaEm o requisitosFalhamEm t && o.objetivoExclusivo then some o.tipo else none

/-- Source: Lei 2/2014 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Fair-value hedge: unrealized result `c` of the hedged item accepted for tax, when the instrument's result is `g`: only of opposite sign and only up to the same amount, and only if the item follows a valuation model other than fair value (`outroModelo`); otherwise n.º 2 accepts nothing and the item follows its own rules. -/
def aceiteElementoCoberto (outroModelo : Bool) (g c : Cents) : Cents :=
  if !outroModelo then 0 else if 0 ≤ g then min 0 (max c (-g)) else max 0 (min c (-g))

/-- Source: Lei 2/2014 [anexo] art. 49 n.os 1, 2 and 3 (vigor 1900-01-01). (Amount entering the taxable profit of the period, amount still deferred at its end), for the regime `cobertura` given by `regimeCobertura`. `g`: fair-value result of the derivative, or of another financial asset or liability hedging currency risk; `c`: unrealized result of the hedged item. No hedge: `g`. Fair-value hedge: `g` plus the accepted part of `c`. Cash-flow or net-investment hedge: the effective part `eficaz` is deferred, with what was deferred before (`diferido`), until the hedged item's results count (`elementoConcorre`); the rest of `g` counts now. -/
def resultadoPeriodo (cobertura : Option Cobertura) (g c eficaz diferido : Cents)
    (outroModelo elementoConcorre : Bool) : Cents × Cents :=
  match cobertura with
  | none => (g, diferido)
  | some .justoValor => (g + aceiteElementoCoberto outroModelo g c, diferido)
  | some _ => if elementoConcorre then (g + diferido, 0) else (g - eficaz, diferido + eficaz)

/-- A fair-value hedge can only bring the result of the instrument towards zero, never past it, and
reaches zero when the hedged item, valued by another model, moved at least as much the other way. -/
theorem cobertura_justo_valor (g c e d : Cents) (b : Bool) :
    let x := (resultadoPeriodo (some .justoValor) g c e d true b).1
    (0 ≤ g → 0 ≤ x ∧ x ≤ g ∧ (c ≤ -g → x = 0)) ∧ (g ≤ 0 → g ≤ x ∧ x ≤ 0 ∧ (-g ≤ c → x = 0)) := by
  simp only [resultadoPeriodo, aceiteElementoCoberto, Bool.not_true, Bool.false_eq_true, if_false]
  split <;> lin

/-- The deferral of n.º 3 only moves the instrument's result in time: taxed now plus still deferred always
equals the period's result plus what was deferred before. -/
theorem diferimento_conserva (t : Cobertura) (ht : t ≠ .justoValor) (g c e d : Cents) (m b : Bool) :
    (resultadoPeriodo (some t) g c e d m b).1 + (resultadoPeriodo (some t) g c e d m b).2 = g + d := by
  cases t <;> cases b <;> simp_all [resultadoPeriodo] <;> lin

/-- Source: Lei 2/2014 [anexo] art. 49 n.º 8 (vigor 1900-01-01). If the hedged operation is not carried out: tax of the period in which it should have been, plus the tax not assessed because of n.os 2 and 3; if there is no tax to assess, the declared loss is corrected instead. Returns (tax, declared loss). -/
def correcaoNaoEfetuada (haLiquidacao : Bool) (imposto impostoNaoLiquidado prejuizo correcaoBase : Cents) :
    Cents × Cents :=
  if haLiquidacao then (imposto + impostoNaoLiquidado, prejuizo) else (imposto, prejuizo - correcaoBase)

/-- Source: Lei 2/2014 [anexo] art. 49 n.º 9 (vigor 1900-01-01). Compensatory interest is added to that correction of the tax unless the hedge is one of n.º 3 (cash flow or net investment) and the hedged operation was carried out for at least 80 % of its amount. -/
def jurosNaCorrecao (tipo : Cobertura) (previsto efetuado : Cents) : Bool :=
  !(decide (tipo ≠ .justoValor) && decide (80 * previsto ≤ 100 * efetuado))

/-! ## Artigo 50.º-A: copyright and industrial property income -/

inductive Direito
  | patente
  | desenhoOuModeloIndustrial
  | direitoAutorProgramaComputador
  | outro
  deriving DecidableEq, Repr

structure Cessionario where
  usaEmAtividadeEmpresarial : Bool
  /-- Its use results in goods or services that create deductible costs in the grantor or in a company of
  the grantor's tax group (artigo 69.º). -/
  geraGastosDedutiveisNoCedenteOuGrupo : Bool
  /-- Special relations (artigo 63.º n.º 4) between it and that grantor or group company. -/
  relacoesEspeciais : Bool
  residenteEmRegimeListado : Bool

structure Cedencia where
  direito : Direito
  registado : Bool
  /-- `none` for income from infringement of the right (n.º 2), where there is no assignee. -/
  cessionario : Option Cessionario
  /-- Separate accounting records identifying the income and the R&D costs of the right. -/
  registosContabilisticosSeparados : Bool

/-- Source: Lei 2/2014 [anexo] art. 50-A n.os 1, 2 and 3 (vigor 2023-05-18). Income that qualifies: from the assignment, temporary use or infringement of a registered patent, design or software copyright; the assignee uses it in a business, does not send it back as deductible costs of a related grantor or its group, and is not resident in a listed tax regime; separate records are kept. -/
def Cedencia.qualifica (x : Cedencia) : Bool :=
  decide (x.direito ≠ .outro) && x.registado && x.registosContabilisticosSeparados &&
    match x.cessionario with
    | none => true
    | some c => c.usaEmAtividadeEmpresarial &&
        !(c.geraGastosDedutiveisNoCedenteOuGrupo && c.relacoesEspeciais) && !c.residenteEmRegimeListado

/-- Income and R&D costs of one right in one period. `rendimento` excludes the ancillary services of the
contract, which n.º 4 takes out of the regime. -/
structure PeriodoDireito where
  rendimento : Cents
  gastosID : Cents

def saldoAcumulado : List PeriodoDireito → Int
  | [] => 0
  | p :: ps => p.rendimento - p.gastosID + saldoAcumulado ps

/-- Source: Lei 2/2014 [anexo] art. 50-A n.os 4, 6 and 7 (vigor 2023-05-18). RT, the total income of the right: the positive balance of income and R&D costs of the period, without ancillary services, and only the part above the accumulated negative balance of earlier periods. -/
def rendimentoTotal (anteriores : List PeriodoDireito) (p : PeriodoDireito) : Cents :=
  max 0 (max 0 (p.rendimento - p.gastosID) - max 0 (-(saldoAcumulado anteriores)))

/-- Source: Lei 2/2014 [anexo] art. 50-A n.os 8 and 9 b) (vigor 2023-05-18). Ceiling of the deduction, DQ/DT × RT × 85 % with DQ increased by 30 % up to DT, multiplied by `10000·dt`. `dq`: own R&D and R&D bought from unrelated entities; `dt`: all R&D, including from related entities, and the cost of acquiring the right (only costs directly tied to R&D, no interest or real estate). `none` when `dt ≤ 0`, where the fraction has no value. -/
def limiteDeducao_10000dt (dq dt rt : Cents) : Option Int :=
  if dt ≤ 0 then none else some (min (130 * dq) (100 * dt) * rt * 85)

/-- Source: Lei 2/2014 [anexo] art. 50-A n.os 1 and 8 (vigor 2023-05-18). The taxpayer may deduct `x` from taxable profit when the income qualifies and `x` is between 0 and the ceiling of n.º 8. -/
def deducaoAdmitida (c : Cedencia) (dq dt rt x : Cents) : Bool :=
  c.qualifica && decide (0 ≤ x) && match limiteDeducao_10000dt dq dt rt with
    | none => false
    | some l => decide (10000 * dt * x ≤ l)

/-- Source: Lei 2/2014 [anexo] art. 50-A n.º 5 (vigor 2023-05-18). The amount deducted is also taken out of the income used for the fraction of artigo 91.º n.º 1 b) (double-taxation credit). -/
def rendimentoParaFracao91 (rendimento deduzido : Cents) : Cents := rendimento - deduzido

/-- The deduction never exceeds 85 % of RT, and it reaches 85 % exactly when the costs that do not qualify
(related-party R&D, purchase of the right) are at most 30 % of the qualifying ones. -/
theorem limite_85 (dq dt rt : Int) (hdt : 0 < dt) (hrt : 0 < rt) :
    ∃ l, limiteDeducao_10000dt dq dt rt = some l ∧ l ≤ 100 * dt * rt * 85 ∧
      (l = 100 * dt * rt * 85 ↔ 10 * (dt - dq) ≤ 3 * dq) := by
  have h0 : ¬ dt ≤ 0 := by omega
  refine ⟨min (130 * dq) (100 * dt) * rt * 85, if_neg h0, ?_, ?_⟩
  · have := Int.mul_le_mul_of_nonneg_right (show min (130 * dq) (100 * dt) ≤ 100 * dt by omega)
      (Int.le_of_lt hrt)
    omega
  · constructor
    · intro h
      have h1 : min (130 * dq) (100 * dt) * rt = 100 * dt * rt := by omega
      have := Int.eq_of_mul_eq_mul_right (by omega) h1
      omega
    · intro h
      rw [show min (130 * dq) (100 * dt) = 100 * dt by omega]

/-! ## Artigo 51.º-A: holding period of the participation -/

/-- Source: Lei 2/2014 [anexo] art. 51-A n.os 1 and 3 (vigor 2016-03-31). Start of the one-year holding period of artigo 51.º n.º 1 b) or 51.º-C n.º 1: the acquisition date as fixed by artigo 47.º-A or, for a holding already owned when the taxpayer moved its seat or effective management here, the moment of the transfer. -/
def inicioDetencao (aquisicao47A : Date) (transferenciaSede : Option Date) : Date :=
  match transferenciaSede with
  | none => aquisicao47A
  | some t => if aquisicao47A ≤ t then t else aquisicao47A

/-- Source: Lei 2/2014 [anexo] art. 51-A n.º 2 (vigor 2016-03-31). The deduction made on a distribution must be corrected when the minimum holding was lost after the distribution and before the year was complete (the credit for international double taxation of artigo 91.º remains open). -/
def deveCorrigirDeducao (inicio distribuicao : Date) (perdaParticipacaoMinima : Option Date) : Bool :=
  match perdaParticipacaoMinima with
  | none => false
  | some p => decide (distribuicao ≤ p) && decide (p < addMonths inicio 12)

/-- A company that moves here restarts the year even for a holding it has had for a long time. -/
theorem transferencia_reinicia :
    inicioDetencao ⟨2010, 1, 1⟩ (some ⟨2025, 7, 1⟩) = ⟨2025, 7, 1⟩ ∧
    deveCorrigirDeducao (inicioDetencao ⟨2010, 1, 1⟩ (some ⟨2025, 7, 1⟩)) ⟨2025, 9, 1⟩
      (some ⟨2026, 6, 30⟩) = true := by decide

/-! ## Artigo 53.º: overall income of entities without a main business activity -/

/-- Source: Lei 2/2014 [anexo] art. 53 n.º 2 a) and b) (vigor 2023-01-01). Periods in which a loss of period `origem` may be deducted: business losses in any later period; capital losses in the five following ones. -/
def periodoAdmitido (menosValia : Bool) (origem t : Nat) : Bool :=
  decide (origem < t) && (!menosValia || decide (t ≤ origem + 5))

/-- Source: Lei 2/2014 [anexo] art. 53 n.º 2 a) (vigor 2023-01-01). Earlier business losses deducted from business income of the period, multiplied by 100: up to the 65 % of that income allowed by artigo 52.º n.º 2, and nothing when it is fixed by indirect methods (artigo 52.º n.º 3). -/
def deducaoPrejuizos_100 (rendimentoEmpresarial prejuizosAnteriores : Cents) (metodosIndiretos : Bool) : Int :=
  if metodosIndiretos then 0 else min (100 * prejuizosAnteriores) (65 * max 0 rendimentoEmpresarial)

/-- Source: Lei 2/2014 [anexo] art. 53 n.º 2 b) (vigor 2023-01-01). Earlier capital losses deducted from the capital gains of the period: only within that category. -/
def deducaoMenosValias (maisValias menosValiasAnteriores : Cents) : Cents :=
  min menosValiasAnteriores (max 0 maisValias)

/-- Source: Lei 2/2014 [anexo] art. 53 n.os 1 and 4 (vigor 2023-01-01). Value of gratuitous gains included in overall income: market value, never below the taxable value under the Stamp Duty Code (artigo 21.º n.º 2). -/
def valorGratuito (mercado valorImpostoSelo : Cents) : Cents := max mercado valorImpostoSelo

structure Lucros where
  montante : Cents
  /-- Distributed by a resident entity subject to and not exempt from IRC, or received as associate from
  the associação em participação. -/
  fonteNacional : Bool
  /-- Distributed by an EU-resident entity meeting artigo 2.º of Directive 90/435/CEE. -/
  fonteUE : Bool
  /-- Declaration confirmed by the tax authorities of that State. -/
  provaUE : Bool
  efetivamenteTributados : Bool

/-- Source: Lei 2/2014 [anexo] art. 53 n.os 3, 5 and 6 (vigor 2023-01-01). Deduction for distributed profits that were effectively taxed, multiplied by 100: 50 % of those from resident taxed entities or an associação em participação, and of those from qualifying EU entities with certified proof. -/
def deducaoLucros_100 (l : Lucros) : Int :=
  if l.efetivamenteTributados && (l.fonteNacional || (l.fonteUE && l.provaUE)) then 50 * l.montante else 0

structure Entidade53 where
  rendimentoEmpresarial : Cents
  maisValias : Cents
  /-- Algebraic sum of the net incomes of the other IRS categories, with distributed profits in full. -/
  outrasCategorias : Cents
  gratuitos : Cents
  prejuizosAnteriores : Cents
  menosValiasAnteriores : Cents
  metodosIndiretos : Bool
  lucros : Lucros
  /-- Proven costs of the social, cultural, environmental, sports or educational aims. -/
  gastosFins : Cents
  /-- A member of the statutory bodies has a direct or indirect interest in the results of the activities. -/
  interesseDosOrgaos : Bool

/-- Source: Lei 2/2014 [anexo] art. 53 n.os 1, 2 and 3 (vigor 2023-01-01). Overall income, multiplied by 100: sum of the categories less earlier losses within their own category and 50 % of taxed profits. A business or capital loss of the period itself does not reduce other categories, because n.º 2 lets it be used only in the same category and in later periods. -/
def rendimentoGlobal_100 (e : Entidade53) : Int :=
  (100 * max 0 e.rendimentoEmpresarial - deducaoPrejuizos_100 e.rendimentoEmpresarial e.prejuizosAnteriores
      e.metodosIndiretos) +
    100 * (max 0 e.maisValias - deducaoMenosValias e.maisValias e.menosValiasAnteriores) +
    100 * e.outrasCategorias + 100 * e.gratuitos - deducaoLucros_100 e.lucros

/-- Source: Lei 2/2014 [anexo] art. 53 n.º 7 (vigor 2023-01-01). Overall income after the costs of the entity's aims, multiplied by 100: deductible only up to that income, and only if no member of its bodies has an interest in the results. -/
def rendimentoTributavel53_100 (e : Entidade53) : Int :=
  let g := rendimentoGlobal_100 e
  if e.interesseDosOrgaos then g else g - min (100 * e.gastosFins) (max 0 g)

/-! ## Artigo 54.º-A: establishments abroad, exemption option -/

structure Estabelecimento where
  /-- Profits subject to and not exempt from a tax of artigo 2.º of Directive 2011/96/UE. -/
  impostoDaDiretiva : Bool
  /-- Profits subject to and not exempt from a tax identical or similar to IRC. -/
  impostoSimilar : Bool
  /-- Statutory rate of that similar tax on those profits. -/
  taxaLegal : Rate
  emRegimeListado : Bool
  impostoPago : Cents
  /-- Tax that would be due under the CIRC. -/
  impostoDevidoCIRC : Cents
  /-- Income of the categories of artigo 66.º n.º 7 a) to f) (royalties, dividends, financial …), and total. -/
  rendimentosPassivos : Cents
  rendimentosTotais : Cents

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 1 (vigor 2025-07-01). Conditions for the option to leave the establishment's profits and losses out: (a) a Directive tax, or a similar tax with a statutory rate of at least 60 % of the IRC rate `taxaIRC` of artigo 87.º n.º 1; (b) not in a listed regime; (c) tax paid at least 50 % of what the CIRC would give, unless listed income is at most 25 % of the total (artigo 66.º n.º 7). -/
def Estabelecimento.admiteOpcao (e : Estabelecimento) (taxaIRC : Rate) : Bool :=
  (e.impostoDaDiretiva || (e.impostoSimilar && decide (60 * taxaIRC ≤ 100 * e.taxaLegal))) &&
    !e.emRegimeListado &&
    (decide (e.impostoDevidoCIRC ≤ 2 * e.impostoPago) ||
      decide (100 * e.rendimentosPassivos ≤ 25 * e.rendimentosTotais))

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 2 (vigor 2025-07-01). Whether there is an establishment: by the tax treaty if Portugal has one, otherwise by artigo 5.º of the CIRC. -/
def haEstabelecimento (segundoConvencao : Option Bool) (segundoArtigo5 : Bool) : Bool :=
  segundoConvencao.getD segundoArtigo5

/-- Sum of the amounts of the `n` periods before period `t`. -/
def somaAnteriores (h : Nat → Cents) (t : Nat) : Nat → Cents
  | 0 => 0
  | n + 1 => somaAnteriores h t n + if n + 1 ≤ t then h (t - (n + 1)) else 0

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 4 (vigor 2025-07-01). Profit of period `t` that is taxed in spite of the option: up to the establishment's losses that entered the taxpayer's taxable profit in the 12 preceding periods, less what was already recaptured. -/
def lucroSujeito (prejuizosUsados : Nat → Cents) (t : Nat) (lucro jaRecuperado : Cents) : Cents :=
  min (max 0 lucro) (max 0 (somaAnteriores prejuizosUsados t 12 - jaRecuperado))

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 9 a) (vigor 2025-07-01). After leaving the option: loss of period `t` that still does not count, up to the establishment's profits left out of the taxable profit in the 12 preceding periods, less what was already used. -/
def prejuizoNaoDedutivel (lucrosIsentos : Nat → Cents) (t : Nat) (prejuizo jaUsado : Cents) : Cents :=
  min (max 0 prejuizo) (max 0 (somaAnteriores lucrosIsentos t 12 - jaUsado))

/-- Source: Lei 2/2014 [anexo] art. 54-A n.os 5 and 9 b) (vigor 2025-07-01). Establishment turned into a company: part of its distributed profits, or of the gain on its shares or liquidation, without the exemptions of artigos 51.º, 51.º-C and 81.º n.º 3, up to the losses used (option in force, n.º 5) or the profits left out (option ended, n.º 9 b)) in the 12 periods before `t`, less what was already so taxed. The text does not say whether `t` is the period of the transformation or that of the distribution or gain. -/
def semIsencaoAposTransformacao (opcaoEmVigor : Bool) (prejuizosUsados lucrosIsentos : Nat → Cents)
    (t : Nat) (montante jaTributado : Cents) : Cents :=
  min (max 0 montante) (max 0 (somaAnteriores (if opcaoEmVigor then prejuizosUsados else lucrosIsentos) t 12 - jaTributado))

/-- Recapture over two profitable periods with the same ceiling `l`: subtracting what was recaptured, the
total is the profits up to `l`; applying the ceiling afresh each period taxes more, exactly when the two
profits together exceed the ceiling (all amounts positive). -/
theorem recaptura_leituras (p1 p2 l : Cents) (h1 : 0 < p1) (h2 : 0 < p2) (hl : 0 < l) :
    min p1 l + min p2 (l - min p1 l) = min (p1 + p2) l ∧
    (min (p1 + p2) l < min p1 l + min p2 l ↔ l < p1 + p2) := by lin

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 6 (vigor 2025-07-01). The option must cover at least all the establishments in the same jurisdiction: list of (jurisdiction, covered by the option). -/
def opcaoCobreJurisdicao (es : List (String × Bool)) : Bool :=
  es.all fun a => !a.2 || es.all fun b => decide (b.1 ≠ a.1) || b.2

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 6 (vigor 2025-07-01). The option may be ended only after at least three years from the date its application began. -/
def podeCessarOpcao (inicioAplicacao cessacao : Date) : Bool :=
  decide (addMonths inicioAplicacao 36 ≤ cessacao)

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 8 (vigor 2025-07-01). While the option applies, the establishment's profits and losses get no relief from artigos 74.º n.º 2 and 91.º or from any other method of a tax treaty. -/
def outroMetodoDisponivel (opcaoEmVigor haOutroMetodo : Bool) : Bool := !opcaoEmVigor && haOutroMetodo

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 10 (vigor 2025-07-01). Last day (day number) to notify the option or its end: the end of the 3rd month of the tax period in which it is to start or stop; if the establishment is set up after that, 30 days from its setting up, at most the last day of the period in which the regime is to start. -/
def prazoOpcao54A (inicioPeriodo fimPeriodo : Date) (constituicao : Option Date) : Nat :=
  let geral := (lastDayMonthAfter inicioPeriodo 2).toDays
  match constituicao with
  | some c => if geral < c.toDays then min (c.toDays + 30) fimPeriodo.toDays else geral
  | none => geral

/-- FINDING. The exception covers only an establishment set up "após esse prazo". One set up on the last day
of the third month must be notified that same day; one set up the day after has 30 days (if the period
lasts that long). This depends on reading "após esse prazo" literally: set up on that last day is not after
the time limit. The change-of-registration deadlines of artigo 118.º n.º 5 yield to this one. -/
theorem prazo_opcao_degrau (ini fim c1 c2 : Date) (h1 : c1.toDays = (lastDayMonthAfter ini 2).toDays)
    (h2 : c2.toDays = c1.toDays + 1) (hf : c2.toDays + 30 ≤ fim.toDays) :
    prazoOpcao54A ini fim (some c1) - c1.toDays = 0 ∧
    prazoOpcao54A ini fim (some c2) - c2.toDays = 30 := by
  simp only [prazoOpcao54A, ← h1]
  rw [if_neg (by omega), if_pos (by omega)]
  omega

/-- The case of a calendar-year period: set up on 31 March, due 31 March; on 1 April, due 1 May
(before any shift because the last day is not a working day). -/
theorem prazo_opcao_2026 :
    Date.ofDays (prazoOpcao54A ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ (some ⟨2026, 3, 31⟩)) = ⟨2026, 3, 31⟩ ∧
    Date.ofDays (prazoOpcao54A ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ (some ⟨2026, 4, 1⟩)) = ⟨2026, 5, 1⟩ := by
  decide +kernel

/-- Source: Lei 2/2014 [anexo] art. 54-A n.º 11 (vigor 2025-07-01). Assets allocated by a resident entity to its establishment in another EU or EEA State bound to equivalent administrative cooperation (information and recovery), with the option exercised: the exit-tax payment rules of artigo 83.º n.os 2 to 9 apply. -/
def aplicaPagamentoArtigo83 (estadoUEouEEE cooperacaoEquivalente opcaoExercida : Bool) : Bool :=
  estadoUEouEEE && cooperacaoEquivalente && opcaoExercida

/-! ## Artigo 57.º: indirect methods after delay or non-production of the books -/

/-- Source: Lei 2/2014 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Time limit the administration may set to regularise or produce the books: at least 5 and at most 30 days. -/
def prazoRegularizacaoValido (dias : Nat) : Bool := decide (5 ≤ dias ∧ dias ≤ 30)

/-- Source: Lei 2/2014 [anexo] art. 57 n.os 1, 2 and 3 (vigor 1900-01-01). Indirect methods are open on day `hoje` if a ground of artigos 87.º to 89.º of the LGT exists and, when that ground is delay in the books or their non-production, only after a valid time limit has run from its setting without the duty having been shown fulfilled within it. The penalty for the infraction does not depend on this. -/
def metodosIndiretosAdmissiveis (fundamentoLGT porAtrasoOuNaoExibicao : Bool) (fixadoEm : Date)
    (dias : Nat) (cumpridoEm : Option Date) (hoje : Date) : Bool :=
  fundamentoLGT && (!porAtrasoOuNaoExibicao ||
    (prazoRegularizacaoValido dias && decide (fixadoEm.toDays + dias < hoje.toDays) &&
      match cumpridoEm with
      | none => true
      | some c => decide (fixadoEm.toDays + dias < c.toDays)))

/-- On that ground the administration can never turn to indirect methods within five days of setting the
time limit, whatever limit it set. -/
theorem metodos_indiretos_minimo (fix hoje : Date) (n : Nat) (c : Option Date)
    (h : metodosIndiretosAdmissiveis true true fix n c hoje = true) : fix.toDays + 5 < hoje.toDays := by
  simp [metodosIndiretosAdmissiveis, prazoRegularizacaoValido] at h
  omega

/-! ## Artigo 62.º: exceptional revision of taxable profit -/

/-- Source: Lei 2/2014 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Revision of a taxable profit fixed by indirect methods: in the three years after the year of the tax act, on concrete elements learned later that show grave or manifest injustice, to the detriment of the State or of the taxpayer, and authorised by the director-general of the tax authority. -/
def revisaoExcecional (porMetodosIndiretos elementosConcretosPosteriores injusticaGraveOuNotoria
    autorizada : Bool) (anoAto anoRevisao : Nat) : Bool :=
  porMetodosIndiretos && elementosConcretosPosteriores && injusticaGraveOuNotoria && autorizada &&
    decide (anoAto < anoRevisao ∧ anoRevisao ≤ anoAto + 3)

/-- Restated for comparison: LGT (DL 398/1998 [anexo]), artigo 78.º n.º 4 (vigor 2016-03-31). General exceptional revision of the taxable amount in the LGT: same three years, grave or manifest injustice, authorised by the head of the service, but only if the error is not due to the taxpayer's negligence. -/
def revisaoLGT (injusticaGraveOuNotoria autorizada erroPorNegligencia : Bool)
    (anoAto anoRevisao : Nat) : Bool :=
  injusticaGraveOuNotoria && autorizada && !erroPorNegligencia &&
    decide (anoAto < anoRevisao ∧ anoRevisao ≤ anoAto + 3)

/-- FINDING. When the taxpayer's own negligence caused the error, the LGT refuses the exceptional revision
in every year, while 62 n.º 1 CIRC, which has no such condition, allows it in each of the three years if
its own requirement of concrete elements learned later is met. This depends on treating 62 as a special rule
complete in itself (LGT, artigo 1.º n.º 1, reserves "legislação especial"). If instead the LGT, which its
artigo 2.º applies before the tax codes, adds its condition to 62, the difference disappears. -/
theorem negligente_so_pelo_circ (a r : Nat) (h : a < r ∧ r ≤ a + 3) :
    revisaoExcecional true true true true a r = true ∧ revisaoLGT true true true a r = false := by
  simp [revisaoExcecional, revisaoLGT, h]

/-! ## Artigo 63.º: transfer pricing -/

/-- A holding, direct or indirect, in milli-percent. -/
structure Participacao where
  capital : Rate
  votos : Rate

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 4 a) and b) (vigor 2019-10-01). Holding "não inferior a 20 % do capital ou dos direitos de voto". -/
def Participacao.relevante (p : Participacao) : Bool := decide (20000 ≤ p.capital) || decide (20000 ≤ p.votos)

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 5 (vigor 2019-10-01). Level of an indirect holding, absent special rules, by artigo 483.º n.º 2 of the Companies Code: to the own holding are added, in full, those of dependent or group companies and those held by others on their behalf. -/
def participacaoComIndireta (propria : Rate) (dependentesOuGrupo porConta : List Rate) : Rate :=
  propria + dependentesOuGrupo.sum + porConta.sum

/-- Situations of n.º 4. "Family" is spouse, ascendants and descendants. -/
inductive Ligacao
  /-- (a) An entity and a holder of its capital, or family of a holder, with holding `p`. -/
  | titular (p : Participacao)
  /-- (b) Two entities in which the same holders, or their family, have holdings `p` and `q`. -/
  | titularComum (p q : Participacao)
  /-- (c) An entity and a member of its bodies (corporate, management or supervisory), or family. -/
  | membroDeOrgao
  /-- (d) Bodies of two entities: `comuns1` of `total1` and `comuns2` of `total2` members are the same
  persons or linked by marriage, recognised de facto union or kinship in the direct line. -/
  | orgaosComuns (comuns1 total1 comuns2 total2 : Nat)
  /-- (e) Subordination contract, parity group contract or equivalent. -/
  | contratoDeGrupo
  /-- (f) Control under artigo 486.º of the Companies Code. -/
  | dominio
  /-- (g) The legal relation lets one condition the other's management decisions for facts foreign to the
  commercial or professional relation itself. -/
  | condicionamentoDaGestao
  /-- (h) An entity, resident or with an establishment here, and an entity in a listed tax regime. -/
  | regimeFiscalListado
  /-- Opening words: any other power to exercise significant influence over management decisions. -/
  | influenciaSignificativa (b : Bool)

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 4 (vigor 2019-10-01). The situation counts as special relations: 20 % holdings in (a) and in both entities in (b), a majority of common or linked members in (d), and the remaining situations by themselves. -/
def Ligacao.especial : Ligacao → Bool
  | .titular p => p.relevante
  | .titularComum p q => p.relevante && q.relevante
  | .orgaosComuns c1 t1 c2 t2 => decide (t1 < 2 * c1) && decide (t2 < 2 * c2)
  | .membroDeOrgao | .contratoDeGrupo | .dominio | .condicionamentoDaGestao | .regimeFiscalListado => true
  | .influenciaSignificativa b => b

def relacoesEspeciais (ls : List Ligacao) : Bool := ls.any Ligacao.especial

/-- Parties to a dealing. -/
inductive Partes
  | entidades (ligacoes : List Ligacao)
  /-- A non-resident entity and its establishment here, or that one and other establishments abroad. -/
  | naoResidenteEEstabelecimentoPortugues
  /-- A resident entity and its establishments abroad, or these among themselves. -/
  | residenteEEstabelecimentosExteriores
  /-- A person carrying on at the same time activities inside and outside the general IRC regime. -/
  | atividadesDentroEForaDoRegimeGeral

/-- Source: Lei 2/2014 [anexo] art. 63 n.os 1, 11 and 12 (vigor 2019-10-01). Dealings that must follow arm's length terms: between entities in special relations, between an entity and its establishments across the border, and within a person with activities both inside and outside the general regime. -/
def Partes.sujeitasPlenaConcorrencia : Partes → Bool
  | .entidades ls => relacoesEspeciais ls
  | .naoResidenteEEstabelecimentoPortugues | .residenteEEstabelecimentosExteriores
  | .atividadesDentroEForaDoRegimeGeral => true

inductive Metodo
  | precoComparavelMercado | precoRevendaMinorado | custoMajorado | fracionamentoLucro | margemLiquidaOperacao
  /-- Another generally accepted method, technique or model of economic valuation. -/
  | outroGeralmenteAceite
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 3 (vigor 2019-10-01). Methods the taxpayer may use: the five of (a) always; another accepted method only when those cannot be used, because the operation is unique or reliable comparable data are missing or scarce. -/
def Metodo.admissivel (m : Metodo) (metodosDaAlineaAInutilizaveis operacaoSingular faltaDeDados : Bool) : Bool :=
  m ≠ .outroGeralmenteAceite || (metodosDaAlineaAInutilizaveis && (operacaoSingular || faltaDeDados))

/-- Annual return: what must be said on dealings with related entities. -/
structure Declaracao63 where
  indicaExistenciaOuInexistencia : Bool
  identificaEntidades : Bool
  montanteETipologiaPorEntidade : Bool
  metodologiasEAlteracoes : Bool
  valorDasCorrecoes : Bool
  declaraDocumentacao : Bool

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 7 (vigor 2019-10-01). The return must always state whether there were operations with related entities and, if there were, give items (a) to (e). -/
def Declaracao63.completa (d : Declaracao63) (houveOperacoes : Bool) : Bool :=
  d.indicaExistenciaOuInexistencia && (!houveOperacoes || (d.identificaEntidades &&
    d.montanteETipologiaPorEntidade && d.metodologiasEAlteracoes && d.valorDasCorrecoes && d.declaraDocumentacao))

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 6 (vigor 2019-10-01). Whoever has operations with related entities must keep the transfer pricing documentation, save where the ministerial order of n.º 15 e) dispenses it. -/
def deveTerDocumentacao (p : Partes) (dispensaPorPortaria : Bool) : Bool :=
  p.sujeitasPlenaConcorrencia && !dispensaPorPortaria

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 8 (vigor 2019-10-01). Correction the taxpayer must make in its own return: only for operations with non-residents, and only upwards, by the profit missing against arm's length terms. -/
def autocorrecao (p : Partes) (contraparteNaoResidente : Bool) (lucroPraticado lucroIndependente : Cents) : Cents :=
  if p.sujeitasPlenaConcorrencia && contraparteNaoResidente then max 0 (lucroIndependente - lucroPraticado) else 0

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 9 (vigor 2019-10-01). Correction the tax authority may make: the difference to the profit there would have been in a normal market situation. -/
def correcaoAT (p : Partes) (lucroPraticado lucroIndependente : Cents) : Cents :=
  if p.sujeitasPlenaConcorrencia then lucroIndependente - lucroPraticado else 0

/-- Source: Lei 2/2014 [anexo] art. 63 n.º 13 (vigor 2019-10-01). When the authority corrects one taxpayer, the other party, if an IRC or IRS taxpayer, gets the matching adjustment of its own taxable profit or income. -/
def ajustamentoCorrelativo (correcao : Cents) (outraParteSujeitoPassivo : Bool) : Cents :=
  if outraParteSujeitoPassivo then -correcao else 0

end Law.Acts.Lei_2_2014.P002
