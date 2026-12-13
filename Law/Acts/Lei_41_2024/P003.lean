import Law.Common

/-!
# Lei 41/2024 (imposto complementar, anexo): qualified net income adjustments, shipping exclusion, adjusted covered taxes

## Articles formalized
12 (adjustments to obtain the "resultado líquido admissível"), 13 (international shipping), 17 (adjusted covered taxes),
21 (post-filing adjustments and tax-rate changes).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (`Rate`). The minimum rate ("taxa mínima de imposto") is a parameter (it is
  defined in another article, not in this batch). 1 000 000 EUR is `100000000` cents, 50 000 EUR is `5000000`.
* Art. 12 n.º 1: every item is the amount of that item included in the financial net income, income positive and
  expense negative, and "exclusão do montante" subtracts it: `resultadoLiquidoAdmissivel`.
* Art. 12 n.º 2 a): "montante líquido" is read as i) + iii) + iv) + v) minus ii) (the deferred tax asset on a negative
  qualified net income is a credit that reduces the expense). Items b) to h) are modelled as decision predicates
  (is this dividend / gain / fine / FX difference an excluded item?) because their amounts come from the accounts.
  Facts the statute leaves to the accounts or to other articles (portfolio holding, art. 39 election, qualified ownership
  interest, "diminuição significativa" under art. 21) are `Bool` inputs.
* Art. 12 n.º 2 b) i): "há menos de um ano" at the distribution date: the distribution is before the first anniversary of
  the start of the holding (anniversary = same month and day of the next year, comparison by date key).
* Art. 12 n.º 2 d): "aumentado ou diminuído de quaisquer impostos abrangidos conexos" is a signed input added to the net gain.
* Art. 12 n.º 2 h): the pension item is (expense in the accounts) minus (amount paid to the fund); the adjusted result adds
  back that difference, so the pension cost counted is the amount paid.
* Art. 12 n.º 3 d): "não pagos ... que excedam os gastos registados" is read as the excess of the deducted unpaid amount over
  the expense recorded in the financial accounts, never negative.
* Art. 12 n.º 9: the five years are `[option-4, ..., option]`, oldest first. The offset of a) and b) is a first-in-first-out
  absorption of the aggregate net gain by the remaining adjusted net losses (`compensar`); the part left over is split in five
  equal parts by c), in cents with integer division (the remainder `R % 5` is not allocated by the text). The allocation
  formula of alínea d) is missing from the DB text (a bare `|`), so the split among entities in d) is not modelled; alínea a)'s
  proportion by contribution to the losses (`quotaPerda`) and alínea e)'s equal split (`partesIguais`) are.
* Art. 12 n.º 14: the insurer's inclusion "na medida em que" is `min` of the two amounts, both taken as non-negative.
* Art. 12 n.º 12, 13, 16 and 17 (election to use consolidated accounting, transition adjustments, special regimes,
  recalculation) and the references to the OECD commentary in n.º 7 and 20 are not computed; n.º 17 appears only as the
  trigger `recalculoN17`.
* Art. 13 n.º 2: the 50 % cap leaves an excess `ceil((2A - S)/2)` so that the part kept (`floor(S/2)`) respects the cap exactly.
  If the aggregate shipping profit `S` is negative any positive ancillary profit is wholly in excess.
* Art. 13 n.º 3 and 4: indirect expenses are allocated by `expense * activity income / total income` with integer division.
* Art. 17 n.º 5: the expected adjusted covered taxes are `loss * minimum rate / 100000` with integer (floor) division; the
  additional top-up tax is the difference between the expected amount and the adjusted covered taxes.
* Art. 17 n.º 3 e) and art. 21 n.º 6: "três anos" is up to the same month and day three years after the end of the fiscal
  year, inclusive; a payment not made by then (or never) counts as unpaid.
* Art. 21 n.º 1 to 3 are combined in `tratamentoAjustamento21`.

## Findings
None. Art. 12 n.º 2 g) i) ("diminuição significativa") and art. 21 n.º 3 ("diminuição não significativa", below
1 000 000 EUR) are consistent; art. 17 n.º 3 e) and art. 21 n.º 6 use the same three-year period.

## Left out
Art. 12 n.º 9 d) (formula missing), n.º 12, 13, 16, 17 (computation), 20 (QOI by commentary); art. 17 n.º 4, 6, 7 and 8;
art. 21 n.º 2 beyond the arithmetic of the reduction.
-/

namespace Law.Acts.Lei_41_2024.P003

open Law

/-- First anniversary / n-th anniversary: same month and day, `n` years later. -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Article 12 -/

/-- Items of art. 12 n.º 1, each the amount included in the financial net income (income positive, expense negative). -/
structure Itens12 where
  gastosLiquidosImpostos : Cents
  dividendosExcluidos : Cents
  capitalProprioExcluido : Cents
  revalorizacao : Cents
  alienacaoArt31 : Cents
  cambiaisAssimetricos : Cents
  naoAdmitidosPorPrincipio : Cents
  errosEPrincipios : Cents
  pensoes : Cents

/-- Sum of the excluded items. -/
def somaItens (i : Itens12) : Cents :=
  i.gastosLiquidosImpostos + i.dividendosExcluidos + i.capitalProprioExcluido + i.revalorizacao + i.alienacaoArt31 +
    i.cambiaisAssimetricos + i.naoAdmitidosPorPrincipio + i.errosEPrincipios + i.pensoes

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Qualified net income = financial net income minus the amount of the nine listed items. -/
def resultadoLiquidoAdmissivel (rlcf : Cents) (i : Itens12) : Cents := rlcf - somaItens i

/-- Components of the "gastos líquidos com impostos" (art. 12 n.º 2 a) i) to v)), all as positive amounts. -/
structure ImpostosGasto where
  impostosAbrangidosEmGasto : Cents
  ativosDiferidosRlaNegativo : Cents
  complementaresNacionaisQualificados : Cents
  impostosDiretivaOuOCDE : Cents
  imputadosReembolsaveisNaoQualificados : Cents

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 a) (vigor 1900-01-01). Net tax expense: i) + iii) + iv) + v) minus the deferred tax asset of ii). -/
def gastosLiquidosComImpostos (g : ImpostosGasto) : Cents :=
  g.impostosAbrangidosEmGasto - g.ativosDiferidosRlaNegativo + g.complementaresNacionaisQualificados +
    g.impostosDiretivaOuOCDE + g.imputadosReembolsaveisNaoQualificados

/-- Holding for less than one year at the distribution date (anniversary: same day of the next year). -/
def detidoMenosDeUmAno (inicio distribuicao : Date) : Bool := decide (distribuicao < addYears inicio 1)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 b) (vigor 1900-01-01). A dividend is excluded unless it is on a portfolio holding held under one year, or on an investment entity under an art. 39 election.
Source: Lei 41/2024 [anexo] art. 12 n.º 18 (vigor 1900-01-01). With the election, every dividend on a portfolio holding is taken into account (never excluded). -/
def dividendoExcluido (participacaoCarteira detidoMenosUmAno entidadeInvestimentoOpcao39 opcaoN18 : Bool) : Bool :=
  if participacaoCarteira && opcaoN18 then false
  else !((participacaoCarteira && detidoMenosUmAno) || entidadeInvestimentoOpcao39)

/-- The three kinds of excluded equity gains (art. 12 n.º 2 c) i), ii), iii)). -/
inductive TipoCapital where
  | justoValor | equivalenciaPatrimonial | alienacao
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 c) (vigor 1900-01-01). Fair-value changes and disposals are excluded except for portfolio holdings; equity-method profits are always excluded. -/
def ganhoCapitalExcluido (t : TipoCapital) (participacaoCarteira : Bool) : Bool :=
  match t with
  | .justoValor => !participacaoCarteira
  | .equivalenciaPatrimonial => true
  | .alienacao => !participacaoCarteira

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 19 (vigor 1900-01-01). With the election, FX gains or losses are excluded equity gains if cumulatively a) hedge of a non-portfolio ownership interest, b) effective hedge, c) recognised in other comprehensive income. -/
def cambialComoCapitalExcluido (opcao coberturaNaoCarteira coberturaEficaz emOutroRendimentoIntegral : Bool) : Bool :=
  opcao && coberturaNaoCarteira && coberturaEficaz && emOutroRendimentoIntegral

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 20 (vigor 1900-01-01). With the election, for a non-portfolio, non-QOI interest in a jurisdiction covered by it, the items of a), b), c) are included in qualified net income (not excluded) when their condition holds. -/
def ganhoCapitalExcluidoComOpcao20 (t : TipoCapital) (participacaoCarteira opcao20 interesseQualificado condicao : Bool) : Bool :=
  if opcao20 && !participacaoCarteira && !interesseQualificado && condicao then false
  else ganhoCapitalExcluido t participacaoCarteira

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 d) (vigor 1900-01-01). Revaluation method: the net gain or loss, adjusted by the related covered taxes, counts only if all three conditions on tangible fixed assets hold. -/
def montanteRevalorizacao (ajustaAoJustoValor emOutroRendimentoIntegral naoReciclaParaResultados : Bool)
    (ganhoLiquido ajusteImpostosConexos : Cents) : Cents :=
  if ajustaAoJustoValor && emOutroRendimentoIntegral && naoReciclaParaResultados then ganhoLiquido + ajusteImpostosConexos else 0

/-- Facts for the four limbs of the asymmetric FX gains or losses (art. 12 n.º 2 e) i) to iv)). -/
structure FactosCambiais where
  moedaContabilDiferenteFiscal : Bool
  i_incluidoNoTributavel : Bool
  ii_incluidoNoResultadoContabilistico : Bool
  iii_terceiraMoedaVsContabil : Bool
  iv_terceiraMoedaVsFiscal : Bool

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 e) (vigor 1900-01-01). An FX gain or loss of an entity whose accounting and tax functional currencies differ is asymmetric if it meets any of the four limbs. -/
def cambialAssimetrico (f : FactosCambiais) : Bool :=
  f.moedaContabilDiferenteFiscal &&
    (f.i_incluidoNoTributavel || f.ii_incluidoNoResultadoContabilistico || f.iii_terceiraMoedaVsContabil ||
      f.iv_terceiraMoedaVsFiscal)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 f) (vigor 1900-01-01). Expense not allowed in principle: illegal payments (bribes, kickbacks), or a fine or sanction of 50 000 EUR or more (euro equivalent in cents). -/
def encargoNaoAdmitido (pagamentoIlegal : Bool) (coimaOuSancao : Bool) (valorEmEuroEquivalente : Cents) : Bool :=
  pagamentoIlegal || (coimaOuSancao && 5000000 ≤ valorEmEuroEquivalente)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 g) (vigor 1900-01-01). Change in opening equity counts if it corrects a prior-year error that affected qualified income (unless it significantly decreases covered taxes under art. 21), or from an accounting-policy change affecting it. -/
def erroOuAlteracaoPrincipios (correcaoErro afetouRlaAnterior diminuicaoSignificativaImpostos alteracaoPrincipios afetouRla : Bool) : Bool :=
  (correcaoErro && afetouRlaAnterior && !diminuicaoSignificativaImpostos) || (alteracaoPrincipios && afetouRla)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 2 h) (vigor 1900-01-01). Pension item: expense recorded for pension liabilities minus the amount paid to the fund for the fiscal year. -/
def encargosComPensoes (gastoContabilizado pagoAoFundo : Cents) : Cents := gastoContabilizado - pagoAoFundo

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Share-based pay: with the election the accounts' amount is replaced by the amount deductible for tax in the jurisdiction. -/
def gastoRemuneracaoAcoes (opcao : Bool) (contabilistico deduzivelFiscalmente : Cents) : Cents :=
  if opcao then deduzivelFiscalmente else contabilistico

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 3 a) (vigor 1900-01-01). When the option expires unexercised, everything deducted in earlier years is included in the year of expiry. -/
def sbcCaducidade (deduzidoExerciciosAnteriores : Cents) : Cents := deduzidoExerciciosAnteriores

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 3 b) (vigor 1900-01-01). In the year of the election, include the difference between what was deducted in earlier years and what would have been deducted had the election applied then. -/
def sbcAjusteAnoDaOpcao (deduzidoAnteriormente deduziriaComOpcao : Cents) : Cents := deduzidoAnteriormente - deduziriaComOpcao

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 3 c) (vigor 1900-01-01). The election must be made under art. 40 n.º 1 and apply consistently to all constituent entities in the jurisdiction. -/
def sbcOpcaoValida (exercidaNosTermosArt40n1 coerenteTodasEntidadesJurisdicao : Bool) : Bool :=
  exercidaNosTermosArt40n1 && coerenteTodasEntidadesJurisdicao

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 3 d) (vigor 1900-01-01). On revocation, include the unpaid share-based expense deducted under the election to the extent it exceeds the expense recorded in the accounts. -/
def sbcAjusteRevogacao (deduzidoNaoPago gastoRegistado : Int) : Int := max 0 (deduzidoNaoPago - gastoRegistado)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 4 (vigor 1900-01-01). A cross-jurisdiction transaction must be adjusted if not recorded at the same amount by both entities or not at arm's length. -/
def ajusteOperacaoInterJurisdicoes (jurisdicoesDiferentes mesmoMontante plenaConcorrencia : Bool) : Bool :=
  jurisdicoesDiferentes && (!mesmoMontante || !plenaConcorrencia)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 5 (vigor 1900-01-01). A loss on a same-jurisdiction intragroup transfer not recorded at arm's length is adjusted if included in qualified net income. -/
def ajustePerdaMesmaJurisdicao (mesmaJurisdicao plenaConcorrencia perdaIncluida : Bool) : Bool :=
  mesmaJurisdicao && !plenaConcorrencia && perdaIncluida

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 7 (vigor 1900-01-01). Qualified refundable tax credits are income for qualified net income; non-qualified ones are not. -/
def creditoReembolsavelContaComoRendimento (qualificado : Bool) : Bool := qualificado

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 8 b) (vigor 1900-01-01). Realisation principle: the carrying value is that at acquisition or at the first day of the election year, whichever date is later. -/
def valorContabilisticoRealizacao (dataAquisicao primeiroDiaOpcao : Date) (valorNaAquisicao valorNoPrimeiroDia : Cents) : Cents :=
  if dataAquisicao < primeiroDiaOpcao then valorNoPrimeiroDia else valorNaAquisicao

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 8 a) (vigor 1900-01-01). Under the election, fair-value and impairment gains or losses of an asset or liability are excluded. -/
def ganhoJustoValorComOpcao8 (opcao : Bool) (ganhoOuPerda : Cents) : Cents := if opcao then 0 else ganhoOuPerda

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 8 d) (vigor 1900-01-01). On revocation: adjustment equal to fair value minus the carrying value of art. 12 n.º 8 b) on the first day of that year. -/
def ajusteRevogacaoRealizacao (justoValor valorContabilistico : Cents) : Cents := justoValor - valorContabilistico

/-- Offset of an aggregate net gain against remaining adjusted net losses of the years in order (oldest first):
returns the amount offset against each year and the remaining gain. -/
def compensar : Nat → List Nat → List Nat × Nat
  | g, [] => ([], g)
  | g, l :: ls =>
    let u := min g l
    let r := compensar (g - u) ls
    (u :: r.1, r.2)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 9 a) (vigor 1900-01-01).
Source: Lei 41/2024 [anexo] art. 12 n.º 9 b) (vigor 1900-01-01). The aggregate net gain is imputed to the oldest of the four prior years (then the following ones, option year included) that still has an adjusted net loss, up to that loss. -/
def compensacaoGanhoAgregado (ganho : Nat) (perdasPorExercicio : List Nat) : List Nat × Nat :=
  compensar ganho perdasPorExercicio

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 9 a) (vigor 1900-01-01). When the entities' losses in the year exceed the offset, each entity bears the offset in proportion to its share of the losses. -/
def quotaPerda (compensado perdaDaEntidade perdaTotal : Nat) : Nat :=
  if perdaTotal = 0 then 0 else compensado * perdaDaEntidade / perdaTotal

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 9 c) (vigor 1900-01-01). The remaining aggregate net gain is split in equal parts among the option year and the four prior years (integer division; `R % 5` is not allocated). -/
def parteIgualRemanescente (remanescente : Nat) : Nat := remanescente / 5

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 9 c) (vigor 1900-01-01). Total imputed to each of the five years: offset by a) and b) plus the equal part of c). -/
def imputacaoPorExercicio (ganho : Nat) (perdasPorExercicio : List Nat) : List Nat :=
  let r := compensar ganho perdasPorExercicio
  r.1.map (· + parteIgualRemanescente r.2)

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 9 e) (vigor 1900-01-01). If no entity qualifies under d), the year's amount is split equally among all entities of the jurisdiction in that year. -/
def partesIguais (montante numeroEntidades : Nat) : Nat := if numeroEntidades = 0 then 0 else montante / numeroEntidades

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 10 a) (vigor 1900-01-01). Aggregate net gain: positive sum of the third-party disposal gains and losses of tangible local assets across the jurisdiction's entities. -/
def ganhoLiquidoAgregado (resultadosAlienacoes : List Int) : Nat := (resultadosAlienacoes.foldl (· + ·) 0).toNat

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 10 b) (vigor 1900-01-01). Adjusted net loss: net loss of the year reduced by the aggregate gains already offset against it. -/
def perdaLiquidaAjustada (perdaLiquida jaCompensado : Nat) : Nat := perdaLiquida - jaCompensado

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 11 (vigor 1900-01-01). Intragroup financing expenses are disregarded if cumulatively a) the entity is in a low-tax jurisdiction (or would be without the expense) and b) it is reasonable to expect the arrangement to raise its expenses without a proportional rise in the counterparty's taxable income in a non-low-tax jurisdiction. -/
def gastoFinanciamentoIntragrupoDesconsiderado (jurisdicaoBaixaTributacaoOuSeriaSemGasto aumentaGastosSemRendimentoProporcional : Bool) : Bool :=
  jurisdicaoBaixaTributacaoOuSeriaSemGasto && aumentaGastosSemRendimentoProporcional

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 14 (vigor 1900-01-01). Insurer: amounts charged to policyholders as taxes are excluded; policyholder income not in the accounts is included to the extent of the matching liability movement already reflected (`min`). Returns the net effect on qualified net income. -/
def seguradoraEfeito (impostosCobradosTomadores rendimentoNaoReflectido variacaoPassivoReflectida : Int) : Int :=
  min rendimentoNaoReflectido variacaoPassivoReflectida - impostosCobradosTomadores

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 15 (vigor 1900-01-01). Additional Tier 1 / restricted Tier 1 distributions: paid or due are expense, received or due are income. Net effect on qualified net income. -/
def efeitoInstrumentosFundosProprios (distribuicoesPagas distribuicoesRecebidas : Cents) : Cents :=
  distribuicoesRecebidas - distribuicoesPagas

/-- Source: Lei 41/2024 [anexo] art. 12 n.º 17 (vigor 1900-01-01). Taxes of the earlier year are recalculated to the extent the n.º 9 election reduces a negative qualified net income used in that earlier year. -/
def recalculoN17 (perdaUsadaExercicioAnterior : Cents) (reducaoPorOpcaoN9 : Cents) : Bool :=
  decide (perdaUsadaExercicioAnterior < 0) && decide (0 < reducaoPorOpcaoN9)

/-- All nine items zero leaves the financial net income unchanged. -/
theorem sem_itens_nada_muda (r : Int) :
    resultadoLiquidoAdmissivel r ⟨0, 0, 0, 0, 0, 0, 0, 0, 0⟩ = r := by
  simp [resultadoLiquidoAdmissivel, somaItens]

/-- The adjusted result plus the excluded items gives back the financial net income. -/
theorem admissivel_mais_itens (r : Int) (i : Itens12) : resultadoLiquidoAdmissivel r i + somaItens i = r := by
  simp [resultadoLiquidoAdmissivel]

/-- Fines: 49 999,99 EUR is not an expense not allowed in principle, 50 000 EUR is. -/
theorem coima_limiar :
    encargoNaoAdmitido false true 4999999 = false ∧ encargoNaoAdmitido false true 5000000 = true := by decide

/-- A bribe is not allowed in principle whatever its amount. -/
theorem pagamento_ilegal_sempre (c : Bool) (v : Int) : encargoNaoAdmitido true c v = true := by
  simp [encargoNaoAdmitido]

/-- A portfolio dividend held exactly one year on the distribution date is no longer "menos de um ano",
so it is an excluded dividend; one day earlier it is not. -/
theorem dividendo_carteira_aniversario :
    dividendoExcluido true (detidoMenosDeUmAno ⟨2023, 6, 15⟩ ⟨2024, 6, 15⟩) false false = true ∧
    dividendoExcluido true (detidoMenosDeUmAno ⟨2023, 6, 15⟩ ⟨2024, 6, 14⟩) false false = false := by decide

/-- The n.º 18 election can only shrink the set of excluded dividends. -/
theorem opcao18_nunca_aumenta_exclusao (a b c : Bool) :
    dividendoExcluido a b c true = true → dividendoExcluido a b c false = true := by
  revert a b c; decide

/-- With the n.º 18 election a portfolio dividend is never excluded, even if held for a year or more. -/
theorem opcao18_carteira_incluido (b c : Bool) : dividendoExcluido true b c true = false := by
  simp [dividendoExcluido]

/-- The amount offset in `compensar` plus the remainder is the whole gain. -/
theorem compensar_conserva (g : Nat) (ls : List Nat) : (compensar g ls).1.sum + (compensar g ls).2 = g := by
  induction ls generalizing g with
  | nil => simp [compensar]
  | cons l ls ih =>
    have := ih (g - min g l)
    simp only [compensar, List.sum_cons]
    omega

/-- The offset is `min (gain) (total losses)`: the gain is absorbed up to the losses, and what is left is `gain - losses` if positive. -/
theorem compensar_soma (g : Nat) (ls : List Nat) : (compensar g ls).1.sum = min g ls.sum := by
  induction ls generalizing g with
  | nil => simp [compensar]
  | cons l ls ih =>
    simp only [compensar, List.sum_cons, ih]
    omega

/-- If the losses cover the gain nothing is left for the equal split of alínea c). -/
theorem sem_remanescente_se_perdas_cobrem (g : Nat) (ls : List Nat) (h : g ≤ ls.sum) : (compensar g ls).2 = 0 := by
  have h1 := compensar_conserva g ls
  have h2 := compensar_soma g ls
  omega

/-- Without any loss the whole aggregate gain goes to the equal split. -/
theorem sem_perdas_tudo_remanescente (g : Nat) : (compensar g [0, 0, 0, 0, 0]).2 = g := by
  simp [compensar]

/-- When the offset equals the whole loss of the year, each entity bears exactly its own loss. -/
theorem quota_igual_perda_propria (perdaE perdaT : Nat) (h : 0 < perdaT) :
    quotaPerda perdaT perdaE perdaT = perdaE := by
  simp only [quotaPerda, Nat.ne_of_gt h, if_false]
  rw [Nat.mul_comm, Nat.mul_div_cancel _ h]

/-- Without the clause of `partesIguais` there is no entity: nothing is allocated (guard against division by zero). -/
theorem partes_iguais_sem_entidades (m : Nat) : partesIguais m 0 = 0 := by simp [partesIguais]

/-- Insurer inclusion never exceeds either of the two amounts. -/
theorem seguradora_inclusao_limitada (t r v : Int) :
    seguradoraEfeito t r v + t ≤ r ∧ seguradoraEfeito t r v + t ≤ v := by
  unfold seguradoraEfeito; omega

/-! ## Article 13 -/

/-- Activities of international shipping profit (art. 13 n.º 5 a) i) to vi)). -/
inductive AtividadeTMI where
  | transporte | fretamentoEspaco | locacaoTripulada | casoNuOutraEntidadeGrupo | pool | vendaNavio
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 5 a) (vigor 1900-01-01). An activity yields international shipping profit unless the transport is on inland waterways within one jurisdiction; a bare-boat charter (iv) must be to another entity of the group; a ship sale (vi) requires the ship to have been held for use at least a year. -/
def qualificaTMI (a : AtividadeTMI) (viaNavegavelInterior navioDetidoUmAno locacaoAEntidadeDoGrupo : Bool) : Bool :=
  !viaNavegavelInterior &&
    (match a with
     | .vendaNavio => navioDetidoUmAno
     | .casoNuOutraEntidadeGrupo => locacaoAEntidadeDoGrupo
     | _ => true)

/-- Qualified ancillary activities (art. 13 n.º 5 b) i) to v)). -/
inductive AtividadeAcessoria where
  | casoNuAEmpresaExterna | bilhetes | contentores | servicosPessoal | rendimentosInvestimento
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 5 b) (vigor 1900-01-01). An ancillary activity qualifies only if carried on mainly in connection with international shipping; a bare-boat charter (i) must be to a non-group shipping company for at most three years (36 months). -/
def qualificaAcessoria (a : AtividadeAcessoria) (principalmenteNoAmbitoTMI : Bool) (locatarioForaDoGrupo : Bool) (vigenciaMeses : Nat) : Bool :=
  principalmenteNoAmbitoTMI &&
    (match a with
     | .casoNuAEmpresaExterna => locatarioForaDoGrupo && decide (vigenciaMeses ≤ 36)
     | _ => true)

/-- Excess of the aggregate ancillary profit `A` over 50 % of the aggregate shipping profit `S`
(ceiling of half, so that what is kept respects the cap); zero if `A ≤ 0`. -/
def excessoAcessorio (acessorioAgregado transporteAgregado : Int) : Int :=
  if acessorioAgregado ≤ 0 then 0
  else if 2 * acessorioAgregado ≤ transporteAgregado then 0
  else min acessorioAgregado ((2 * acessorioAgregado - transporteAgregado + 1) / 2)

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Share of the excess over the 50 % cap imputed to an entity, in proportion to its ancillary profit in the aggregate. -/
def excessoImputado (acessorioEntidade acessorioAgregado transporteAgregado : Int) : Int :=
  if acessorioAgregado ≤ 0 then 0
  else excessoAcessorio acessorioAgregado transporteAgregado * acessorioEntidade / acessorioAgregado

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Shipping profit and qualified ancillary profit are excluded from qualified net income if the entity shows strategic or commercial management of all ships is effectively carried out from its jurisdiction; any excess over the n.º 2 cap stays in. -/
def resultadoExcluidoTMI (demonstraGestaoNaJurisdicao : Bool) (lucroTMI lucroAcessorio excesso : Cents) : Cents :=
  if demonstraGestaoNaJurisdicao then lucroTMI + lucroAcessorio - excesso else 0

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Directly attributable expenses reduce the income of the respective activity. -/
def resultadoAtividadeComGastoDireto (rendimento gastoDireto : Cents) : Cents := rendimento - gastoDireto

/-- Source: Lei 41/2024 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Indirectly attributable expenses are deducted in the proportion that the activity's income has in the entity's total income. -/
def gastoIndiretoImputado (gasto rendimentoAtividade rendimentoTotal : Nat) : Nat :=
  if rendimentoTotal = 0 then 0 else gasto * rendimentoAtividade / rendimentoTotal

/-- The kept ancillary profit respects the 50 % cap: twice the part not in excess is at most the shipping profit. -/
theorem acessorio_respeita_limite (A S : Int) (hA : 0 ≤ A) (hS : 0 ≤ S) :
    2 * (A - excessoAcessorio A S) ≤ S := by
  unfold excessoAcessorio
  split <;> (try split) <;> omega

/-- Within the cap there is no excess. -/
theorem sem_excesso_dentro_do_limite (A S : Int) (h : 2 * A ≤ S) : excessoAcessorio A S = 0 := by
  unfold excessoAcessorio
  split <;> (try split) <;> omega

/-- The excess never exceeds the ancillary profit itself. -/
theorem excesso_nao_excede_acessorio (A S : Int) (hA : 0 ≤ A) : excessoAcessorio A S ≤ A := by
  unfold excessoAcessorio
  split <;> (try split) <;> omega

/-- Exactly 50 %: 2A = S leaves no excess; one cent more of ancillary profit (S fixed at 100,00 EUR) creates one. -/
theorem limite_cinquenta_por_cento :
    excessoAcessorio 5000 10000 = 0 ∧ excessoAcessorio 5001 10000 = 1 := by decide

/-- Indirect expenses imputed never exceed the expense when the activity income is part of the total. -/
theorem gasto_indireto_limitado (g a t : Nat) (h : a ≤ t) : gastoIndiretoImputado g a t ≤ g := by
  unfold gastoIndiretoImputado
  split
  · exact Nat.zero_le _
  · apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm t g]
    exact Nat.mul_le_mul_left g h

/-- Without the demonstration of effective management nothing is excluded. -/
theorem sem_gestao_nada_excluido (a b c : Int) : resultadoExcluidoTMI false a b c = 0 := by
  simp [resultadoExcluidoTMI]

/-! ## Article 17 -/

/-- Increases to covered taxes (art. 17 n.º 2 a) to d)). -/
structure Aumentos17 where
  gastosImpostosAbrangidosNoResultado : Cents
  ativosDiferidosPerdaUtilizados : Cents
  pagoSituacaoIncertaJaDiminuida : Cents
  creditoQualificadoOuTransferivelMercado : Cents

/-- Decreases to covered taxes (art. 17 n.º 3 a) to e)). -/
structure Diminuicoes17 where
  gastosCorrentesRendimentoExcluido : Cents
  creditoNaoQualificadoNaoRegistado : Cents
  reembolsadoNaoTratadoComoReducao : Cents
  situacaoFiscalIncerta : Cents
  naoPagoEmTresAnos : Cents

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Sum of the four increases to covered taxes. -/
def totalAumentos (a : Aumentos17) : Cents :=
  a.gastosImpostosAbrangidosNoResultado + a.ativosDiferidosPerdaUtilizados + a.pagoSituacaoIncertaJaDiminuida +
    a.creditoQualificadoOuTransferivelMercado

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Sum of the five decreases to covered taxes. -/
def totalDiminuicoes (d : Diminuicoes17) : Cents :=
  d.gastosCorrentesRendimentoExcluido + d.creditoNaoQualificadoNaoRegistado + d.reembolsadoNaoTratadoComoReducao +
    d.situacaoFiscalIncerta + d.naoPagoEmTresAnos

/-- Payment made by the same day three years after the end of the fiscal year (none = never paid). -/
def pagoEmTresAnos (fimExercicio : Date) (pagamento : Option Date) : Bool :=
  match pagamento with
  | none => false
  | some p => decide (p ≤ addYears fimExercicio 3)

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 3 e) (vigor 1900-01-01). A current tax expense not expected to be paid within three years of the end of the fiscal year is a decrease; modelled on the date it is actually paid. -/
def diminuicaoNaoPagoEmTresAnos (montante : Cents) (fimExercicio : Date) (pagamento : Option Date) : Cents :=
  if pagoEmTresAnos fimExercicio pagamento then 0 else montante

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Adjusted covered taxes = current tax expense of covered taxes + (increases - decreases) + deferred tax adjustment (art. 18) + increases or decreases recorded in equity or other comprehensive income. -/
def impostosAbrangidosAjustados (gastosCorrentes : Cents) (a : Aumentos17) (d : Diminuicoes17)
    (ajusteDiferidos ajusteCapitalProprio : Cents) : Cents :=
  gastosCorrentes + (totalAumentos a - totalDiminuicoes d) + ajusteDiferidos + ajusteCapitalProprio

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Expected adjusted covered taxes: the negative qualified net income times the minimum rate (rate in milli-percent, floor division). -/
def impostosEsperados (rlaNegativo : Int) (taxaMinima : Rate) : Int := rlaNegativo * taxaMinima / 100000

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 5 (vigor 1900-01-01). If the jurisdiction's qualified net income is negative and its adjusted covered taxes are negative and below the expected amount, the difference is additional top-up tax for the year. -/
def impostoComplementarAdicional (rlaJurisdicao iaaJurisdicao : Int) (taxaMinima : Rate) : Int :=
  if rlaJurisdicao < 0 ∧ iaaJurisdicao < 0 ∧ iaaJurisdicao < impostosEsperados rlaJurisdicao taxaMinima then
    impostosEsperados rlaJurisdicao taxaMinima - iaaJurisdicao
  else 0

/-- Source: Lei 41/2024 [anexo] art. 17 n.º 7 (vigor 1900-01-01). Entities under the art. 12 n.º 20 election count the current and deferred tax expense and tax advantages tied to the items that election brings into qualified net income. -/
def impostosLigadosAoN20 (opcao20 : Bool) (gastosCorrentes gastosDiferidos vantagensFiscais : Cents) : Cents :=
  if opcao20 then gastosCorrentes + gastosDiferidos + vantagensFiscais else 0

/-- Adjusted covered taxes with no adjustments is just the current tax expense. -/
theorem iaa_sem_ajustes (g : Int) :
    impostosAbrangidosAjustados g ⟨0, 0, 0, 0⟩ ⟨0, 0, 0, 0, 0⟩ 0 0 = g := by
  simp [impostosAbrangidosAjustados, totalAumentos, totalDiminuicoes]

/-- The additional top-up tax is never negative. -/
theorem complementar_adicional_nao_negativo (r i : Int) (t : Rate) : 0 ≤ impostoComplementarAdicional r i t := by
  unfold impostoComplementarAdicional
  split <;> omega

/-- No top-up when the adjusted covered taxes reach the expected amount (cliff at equality). -/
theorem sem_adicional_se_atinge_esperado (r i : Int) (t : Rate) (h : impostosEsperados r t ≤ i) :
    impostoComplementarAdicional r i t = 0 := by
  unfold impostoComplementarAdicional
  split
  · omega
  · rfl

/-- Positive top-up exactly when the three conditions hold, and then it equals expected minus actual. -/
theorem adicional_positivo_sse (r i : Int) (t : Rate) :
    0 < impostoComplementarAdicional r i t ↔ (r < 0 ∧ i < 0 ∧ i < impostosEsperados r t) := by
  unfold impostoComplementarAdicional
  split
  · rename_i h; constructor <;> intro _ <;> first | exact h | omega
  · rename_i h; constructor
    · intro h'; omega
    · intro h'; exact absurd h' h

/-- Three-year cliff: payment on the third anniversary of the end of the year is in time, one day later is not,
and an unpaid amount is always a decrease. -/
theorem prazo_tres_anos :
    pagoEmTresAnos ⟨2024, 12, 31⟩ (some ⟨2027, 12, 31⟩) = true ∧
    pagoEmTresAnos ⟨2024, 12, 31⟩ (some ⟨2028, 1, 1⟩) = false ∧
    pagoEmTresAnos ⟨2024, 12, 31⟩ none = false := by decide

/-! ## Article 21 -/

/-- How a post-filing adjustment of covered taxes is treated. -/
inductive Tratamento21 where
  | exercicioCorrente | recalculaExercicioAnterior
  deriving DecidableEq, Repr

/-- Source: Lei 41/2024 [anexo] art. 21 n.º 1 (vigor 1900-01-01).
Source: Lei 41/2024 [anexo] art. 21 n.º 2 (vigor 1900-01-01).
Source: Lei 41/2024 [anexo] art. 21 n.º 3 (vigor 1900-01-01). An adjustment of the expense of an earlier year is a current-year adjustment, unless it decreases the jurisdiction's covered taxes, in which case the earlier year is recalculated; the annual election lets a decrease below 1 000 000 EUR (aggregate, in the adjusted covered taxes of the jurisdiction and year) be treated in the current year. -/
def tratamentoAjustamento21 (diminuiImpostosAbrangidos : Bool) (diminuicaoAgregada : Cents) (opcaoN3 : Bool) : Tratamento21 :=
  if !diminuiImpostosAbrangidos then .exercicioCorrente
  else if opcaoN3 && decide (diminuicaoAgregada < 100000000) then .exercicioCorrente
  else .recalculaExercicioAnterior

/-- Source: Lei 41/2024 [anexo] art. 21 n.º 2 (vigor 1900-01-01). In the recalculation the adjusted covered taxes of the earlier year are reduced by the decrease. -/
def iaaRecalculado (iaaAnterior diminuicao : Cents) : Cents := iaaAnterior - diminuicao

/-- Source: Lei 41/2024 [anexo] art. 21 n.º 4 (vigor 1900-01-01). If the rate drops below the minimum rate and gives rise to a deferred tax expense, that expense is an adjustment to the covered taxes of an earlier year (art. 17). -/
def ajusteReducaoTaxa (novaTaxa taxaMinima : Rate) (gastoDiferido : Cents) : Cents :=
  if novaTaxa < taxaMinima ∧ 0 < gastoDiferido then gastoDiferido else 0

/-- Source: Lei 41/2024 [anexo] art. 21 n.º 5 (vigor 1900-01-01). When a deferred tax expense computed at a rate below the minimum is later raised and paid, the adjustment to the earlier year's liability is capped at the expense resulting from the increase recalculated at the minimum rate. -/
def ajusteAumentoTaxa (gastoDoAumento tetoComTaxaMinima : Int) : Int := min gastoDoAumento tetoComTaxaMinima

/-- Source: Lei 41/2024 [anexo] art. 21 n.º 6 (vigor 1900-01-01). An amount over 1 000 000 EUR of current tax expense included in adjusted covered taxes and not paid within three years after the fiscal year requires recalculation of the year in which it was counted, excluding it. -/
def recalculaN6 (montante : Cents) (fimExercicio : Date) (pagamento : Option Date) : Bool :=
  decide (100000000 < montante) && !pagoEmTresAnos fimExercicio pagamento

/-- The 1 000 000 EUR cliff of the n.º 3 option: a decrease of 999 999,99 EUR may go to the current year, 1 000 000,00 EUR may not. -/
theorem limiar_diminuicao_nao_significativa :
    tratamentoAjustamento21 true 99999999 true = .exercicioCorrente ∧
    tratamentoAjustamento21 true 100000000 true = .recalculaExercicioAnterior := by decide

/-- Without the election every decrease is recalculated, whatever its size. -/
theorem sem_opcao_recalcula (m : Int) : tratamentoAjustamento21 true m false = .recalculaExercicioAnterior := by
  simp [tratamentoAjustamento21]

/-- An adjustment that does not decrease covered taxes is always a current-year adjustment. -/
theorem aumento_exercicio_corrente (m : Int) (o : Bool) : tratamentoAjustamento21 false m o = .exercicioCorrente := by
  simp [tratamentoAjustamento21]

/-- n.º 6: exactly 1 000 000 EUR unpaid is not "uma quantia superior"; one cent more is. -/
theorem n6_limiar :
    recalculaN6 100000000 ⟨2024, 12, 31⟩ none = false ∧ recalculaN6 100000001 ⟨2024, 12, 31⟩ none = true := by decide

/-- n.º 6 is the same payment test as art. 17 n.º 3 e): a payment inside three years never triggers it. -/
theorem n6_pago_a_tempo (m : Int) (f p : Date) (h : p ≤ addYears f 3) : recalculaN6 m f (some p) = false := by
  simp [recalculaN6, pagoEmTresAnos, h]

/-- The cap of n.º 5 never lets the adjustment exceed the expense of the rate increase. -/
theorem ajuste_aumento_limitado (a b : Int) : ajusteAumentoTaxa a b ≤ a := by
  unfold ajusteAumentoTaxa; omega

end Law.Acts.Lei_41_2024.P003
