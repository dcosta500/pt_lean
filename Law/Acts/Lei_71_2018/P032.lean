import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 71/2018 (Orçamento do Estado para 2019), batch 032

## Articles formalized
arts. 66, 67, 68, 69, 71, 78, 82, 83, 84, 87, 88, 89, 90, 92, 103, 104, 105, 106, 107, 110, 112, 113, 114, 116.
None is triaged: every article carries an amount, ceiling, deadline, percentage or eligibility condition. Several
are one-year (2019) measures; they are formalized as rules of that year (with the year as a condition where the text
states it), since the text carries a computable rule.

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent (`Rate`). Comparisons with a percentage are made exactly by
  cross-multiplication (`scaled`), never by rounding.
* Facts left to judgment or to other acts (health "devidamente atestada", "processos de reestruturação", the
  conditions of LTFP art. 159 n.º 3 b), access to DL 220/2006 art. 57, the authorizations and opinions of members of
  the Government) are `Bool` inputs. Values outside the text (IAS, the percentage of Lei 73/2013 art. 52 n.º 3 b),
  the resource-condition referential of DL 220/2006 art. 24 n.º 2, the base
  maturity of Lei 73/2013 art. 51 n.º 3) are parameters.
* art. 39 of Lei 73/2013 (read from the DB, vigor 1900-01-01) gives the 20 % ceiling used for the retention of
  art. 89 n.º 3; it is defined locally with its own source line. The ceiling excludes the FSM.
* art. 71 n.º 2, art. 105 and art. 106 n.º 1 all enlarge the same percentage (Lei 73/2013 art. 52 n.º 3 b)) for
  different exclusive purposes; they are modelled as one function of the purpose (`tetoAumento2019`). "Pode ser
  alargada até X %" is read as `max base X` (it never lowers the base).
* art. 87 n.º 2: "a redução do valor atualizado dos encargos totais com o novo empréstimo" is read as
  `vaAntigo - vaNovo`. Under that reading the exception can only operate when the debt service of the municipality
  falls (`excecaoN2_exige_queda_servico`): the exception covers exactly the case where b) fails, i.e. the "redução"
  is ≤ 0. Another reading of "redução" is possible; this is a note, not a finding.
* art. 69 n.º 3 sets the conditions of every consolidation debt, whether or not it increases net
  indebtedness: the authorization and the 75 000 000 € ceiling always apply. Consolidation swaps
  debt for debt, so the usual case has no increase. The other reading: n.º 3 is only an exception
  to n.º 1, and a consolidation without an increase needs no authorization.
* art. 88 n.º 7: the exclusion starts "após a aprovação" of the accounts and "a partir da data da
  comunicação". If both are of the same day, it starts on the next one. The other reading: it
  starts on that day.
* art. 90 n.º 1 also covers intermunicipal services, but n.º 2 names only the "serviços
  municipalizados": an intermunicipal service has no agreement with transport operators.
* art. 103 n.º 1 and art. 106 n.º 4: the amount is the total allocated under the 2019 law, and the
  loans are those contracted while it is in force. Neither function checks the year.
* art. 104 n.º 1: the budgeted revenue is annual, so the "média aritmética simples" of the 36
  months is the sum of the three years divided by three. The other reading: the average is
  monthly, the sum divided by 36.
* art. 112 n.º 2: the request comes after the day on which Lei 7-A/2016 entered into force.
* art. 104 n.º 2 does not say how far above the average the budgeted revenue may go. Two readings are formalized:
  literal (any amount once a sale contract exists) and contract-bounded (average + contract value). n.º 3 corrects
  ex post in both. `leituras_104_diferem` shows they differ.
* art. 110: the ages (63 / 60) are read as the pensioner's age at the start date of the pension.
* art. 113 n.º 3 ("o valor da atualização regular ... é incorporado no valor da atualização extraordinária") is read
  as: the extraordinary update paid is `max 0 (10 € − regular)` (6 € under n.º 2), so the total increase is
  `max(base, regular)` (`aumento_total_113`).
* Art. 83 n.º 2: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
* Art. 84 n.º 2: the 1st quarter of 2019 ends on a Sunday, so the option may still be requested on
  1 April (Código Civil, art. 279 e), `passaFim`). The 25 April 2024 of art. 69 n.º 2 c), a holiday,
  does not pass: it is read as the limit of the investment financed.

## Notes (not findings)
* art. 78: half of the estimated programme 265 983 447,05 € is not a whole number of cents
  (`metade_programacao_nao_inteira`); the text gives 50 % "do valor da construção ...", and the 265 M figure is the
  regional programming estimate, so no amount is fixed by it.
* art. 83: 426 905 825 € is not divisible into twelve equal duodécimos in cents (remainder 8 cents,
  `duodecimo_resto`); the statute gives no rounding rule.
* art. 87 n.º 3 refers to "a parte final da alínea b) do n.º 1" (the residual value of a leased asset); n.º 4 refers
  to the present value "referidos no n.º 2". Both are read as referring to the PV comparison of n.º 1 b).
* art. 90 n.º 8 speaks of "o limite previsto na alínea a que se refere o número anterior"; that
  alínea (Lei 73/2013 art. 52 n.º 3 a)) is a reduction obligation, not a limit. Drafting slip,
  read as the limit of art. 52 n.º 1. The exemption from art. 61 is not modelled.
* art. 92 n.º 2 (PV and margin conditions) refers to "o contrato mencionado no número anterior" and n.º 5 extends
  "os números anteriores"; n.º 8 (purchase of a private stake in a municipal company) comes after and is, read
  literally, not subject to n.º 2 conditions (`n8_sem_condicoes_n2`). Noted, not claimed as a loophole, since n.º 8
  requires a Finance opinion qualifying the operation.
* art. 113 has a cliff at 1,5 × IAS (`degrau_limiar_113`): a pensioner one cent above the threshold can end with a
  lower total than one exactly at it. This is the design of a threshold benefit, not an error.

## Findings
None.

## Left out
art. 68 n.º 5 and art. 110 n.os 1, 5, 6 (mandates to legislate / authorize, no decidable
condition); art. 82 n.º 3 (settlement of the IRS of 2017 and 2018); art. 82 n.º 4 and n.º 6
distribution keys (in maps xix/xx, not in the text); art. 84 n.º 3, art. 87 n.º 3 (the penalty for
early repayment included in the new loan), art. 88 n.os 1, 3 and 4, art. 89 n.º 4, art. 90 n.os
3-5 and 8, art. 92 n.os 4 and 7, art. 106 n.º 3, art. 107 n.º 3, art. 113 n.os 4-7 and art. 114
n.os 4-6 (publicity, interconnection, exclusions from other rules, regulation); the amounts of the
art. 114 complement (by reference to DR 6-A/2017 and DR 5/2018, not read).
-/

namespace Law.Acts.Lei_71_2018.P032

open Law
open Law.Prazos (passaFim)

/-! ## Art. 66 — time relevant for retirement during pre-retirement -/

/-- Facts about a period of a CGA subscriber in pre-retirement (art. 66). -/
structure PeriodoPreReforma where
  aposEntradaVigor : Bool          -- period after the entry into force of Lei 71/2018
  subscritorCGA : Bool
  reducaoOuSuspensaoPreReforma : Bool
  titularCTFP : Bool               -- holder of a contrato de trabalho em funções públicas
  contribuicoesMantidas : Bool     -- n.º 2: subscriber and employer keep paying CGA at the normal rate
  anteriorAos55 : Bool             -- n.º 3: period before the subscriber turns 55
  encargoDaCGA : Bool              -- n.º 3: the pension share for that period is a CGA liability
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Scope: post-entry-into-force pre-retirement
period of a CGA subscriber who is not a CTFP holder. -/
def abrangido66 (p : PeriodoPreReforma) : Bool :=
  p.aposEntradaVigor && p.subscritorCGA && p.reducaoOuSuspensaoPreReforma && !p.titularCTFP

/-- Source: Lei 71/2018 [corpo] art. 66 n.º 2 (vigor 1900-01-01). Contribution owed on the updated remuneration
that served as basis of the pre-retirement benefit, at the normal rate (units of 10⁻⁵ cent). -/
def contribuicao66 (remuneracaoAtualizada : Cents) (taxaNormal : Rate) : Int :=
  scaled remuneracaoAtualizada taxaNormal

/-- Source: Lei 71/2018 [corpo] art. 66 n.º 1-3 (vigor 1900-01-01). The period counts for retirement iff in scope,
contributions are kept up, and, if before age 55, the pension share is not a CGA liability. -/
def releva66 (p : PeriodoPreReforma) : Bool :=
  abrangido66 p && p.contribuicoesMantidas && (!p.anteriorAos55 || !p.encargoDaCGA)

/-- A period before 55 whose pension share is borne by CGA never counts, whatever else holds. -/
theorem antes55_encargo_CGA_nao_releva (p : PeriodoPreReforma)
    (h1 : p.anteriorAos55 = true) (h2 : p.encargoDaCGA = true) : releva66 p = false := by
  simp [releva66, h1, h2]

/-- Without contributions the period never counts. -/
theorem sem_contribuicoes_nao_releva (p : PeriodoPreReforma) (h : p.contribuicoesMantidas = false) :
    releva66 p = false := by
  simp [releva66, h]

/-! ## Art. 67 — suspension of passage to reserve, pre-retirement or availability -/

/-- Facts about a request of passage to reserve / pre-retirement / availability (art. 67). -/
structure PassagemReserva where
  saudeAtestada : Bool                 -- a)
  limiteIdadeOuPermanencia : Bool      -- b) first part
  condicoesLegaisReunidas : Bool       -- b) second part
  anosServico : Nat
  idade : Nat
  reestruturacao : Bool                -- b) "tendo em vista a adequação dos efetivos ... reestruturação"
  exclusaoOuUltrapassagemPromocao : Bool -- c)
  consequenciaEstatutaria : Bool       -- c) "quando tal consequência resulte dos respetivos termos estatutários"
  condicoesReunidasEntradaVigor : Bool -- d)
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 67 b) (vigor 1900-01-01). Minimum service (36 years) and age (55). -/
def servicoMinimo67 : Nat := 36
/-- Source: Lei 71/2018 [corpo] art. 67 b) (vigor 1900-01-01). Minimum age 55 for the restructuring branch. -/
def idadeMinima67 : Nat := 55

/-- Source: Lei 71/2018 [corpo] art. 67 a)-d) (vigor 1900-01-01). The passage may only occur in one of the four
listed circumstances. -/
def passagemPermitida (p : PassagemReserva) : Bool :=
  p.saudeAtestada
  || p.limiteIdadeOuPermanencia
  || (p.condicoesLegaisReunidas && decide (servicoMinimo67 ≤ p.anosServico)
        && decide (idadeMinima67 ≤ p.idade) && p.reestruturacao)
  || (p.exclusaoOuUltrapassagemPromocao && p.consequenciaEstatutaria)
  || p.condicoesReunidasEntradaVigor

/-- Outside a), the age/time limits of b), c) and d), meeting the statutory conditions is not enough with fewer than
36 years of service, at any age. -/
theorem menos36anos_bloqueia (p : PassagemReserva)
    (ha : p.saudeAtestada = false) (hl : p.limiteIdadeOuPermanencia = false)
    (hc : p.exclusaoOuUltrapassagemPromocao = false) (hd : p.condicoesReunidasEntradaVigor = false)
    (hs : p.anosServico < 36) : passagemPermitida p = false := by
  have : ¬ (servicoMinimo67 ≤ p.anosServico) := by simp [servicoMinimo67]; omega
  simp [passagemPermitida, ha, hl, hc, hd, this]

/-! ## Art. 68 — budget transfers to the autonomous regions -/

/-- Source: Lei 71/2018 [corpo] art. 68 n.º 1 a) (vigor 1900-01-01). Açores, under LFRA art. 48: 184 005 914 €. -/
def acoresArt48 : Cents := 18400591400
/-- Source: Lei 71/2018 [corpo] art. 68 n.º 1 b) (vigor 1900-01-01). Madeira, under LFRA art. 48: 176 739 096 €. -/
def madeiraArt48 : Cents := 17673909600
/-- Source: Lei 71/2018 [corpo] art. 68 n.º 2 a) (vigor 1900-01-01). Açores, under LFRA art. 49: 101 203 253 €. -/
def acoresArt49 : Cents := 10120325300
/-- Source: Lei 71/2018 [corpo] art. 68 n.º 2 b) (vigor 1900-01-01). Madeira, under LFRA art. 49: 70 695 638 €. -/
def madeiraArt49 : Cents := 7069563800

/-- Source: Lei 71/2018 [corpo] art. 68 n.º 3-4 (vigor 1900-01-01). Transfer to a region: the
baseline amounts (which include all settlements due up to end-2019) plus any adjustment from the
regional GDP update of n.º 4, which comes only from data updated by the end of 2019. -/
def transferenciaRegiao (art48 art49 ajustamentoPIB : Cents) : Cents := art48 + art49 + ajustamentoPIB

/-- Baseline totals: Açores 285 209 167 €, Madeira 247 434 734 €; Açores receives more under both articles. -/
theorem totais_68 :
    transferenciaRegiao acoresArt48 acoresArt49 0 = 28520916700 ∧
    transferenciaRegiao madeiraArt48 madeiraArt49 0 = 24743473400 ∧
    madeiraArt48 < acoresArt48 ∧ madeiraArt49 < acoresArt49 := by decide

/-! ## Art. 69 — borrowing needs of the autonomous regions -/

/-- Kind of new regional debt (art. 69). -/
inductive DividaRegional where
  | feei                              -- n.º 2 a)
  | instrumentoDL159                  -- n.º 2 b)
  | habitacaoDL37 (realizacao : Date) -- n.º 2 c), investment carried out at `realizacao`
  | consolidacao                      -- n.º 3
  | outra
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 69 n.º 2 c) (vigor 1900-01-01). Housing investments must be carried out by
25 April 2024. -/
def limiteHabitacao : Date := ⟨2024, 4, 25⟩

/-- Source: Lei 71/2018 [corpo] art. 69 n.º 2 (vigor 1900-01-01). Total debt must not exceed 50 % of the region's
GDP of year n-1 (exact comparison). -/
def dentroLimite50PIB (dividaTotal pibAnterior : Cents) : Bool :=
  decide (scaled dividaTotal 100000 ≤ scaled pibAnterior 50000)

/-- Source: Lei 71/2018 [corpo] art. 69 n.º 3 (vigor 1900-01-01). Ceiling for consolidation debt: 75 000 000 €. -/
def tetoConsolidacao : Cents := 7500000000

/-- May the region contract this new debt? n.º 1 forbids any debt increasing net indebtedness; n.º
2 excepts a)-c) while total debt ≤ 50 % GDP(n-1); n.º 3 allows consolidation debt, with an
increase or not, up to 75 M€ (cumulative) with Finance authorization.
Source: Lei 71/2018 [corpo] art. 69 n.º 1-3 (vigor 1900-01-01). -/
def podeContrair69 (d : DividaRegional) (aumentaEndividamentoLiquido : Bool)
    (dividaTotal pibAnterior : Cents) (consolidacaoAcumulada : Cents) (autorizacaoFinancas : Bool) : Bool :=
  match d with
  | .consolidacao => autorizacaoFinancas && decide (consolidacaoAcumulada ≤ tetoConsolidacao)
  | .feei | .instrumentoDL159 =>
      !aumentaEndividamentoLiquido || dentroLimite50PIB dividaTotal pibAnterior
  | .habitacaoDL37 r =>
      !aumentaEndividamentoLiquido ||
        (decide (r ≤ limiteHabitacao) && dentroLimite50PIB dividaTotal pibAnterior)
  | .outra => !aumentaEndividamentoLiquido

/-- A consolidation of 75 000 000 € that does not increase the net debt needs the authorization,
and one of 100 000 000 € is not allowed even with it. -/
example : podeContrair69 .consolidacao false 0 0 7500000000 true = true ∧
    podeContrair69 .consolidacao false 0 0 7500000000 false = false ∧
    podeContrair69 .consolidacao false 0 0 10000000000 true = false := by
  decide

/-- Above 50 % of GDP, none of the n.º 2 exceptions operates. -/
theorem acima50_sem_excecao (d : DividaRegional) (dt pib ca : Cents) (aut : Bool)
    (hd : match d with | .consolidacao => False | .outra => False | _ => True)
    (h : dentroLimite50PIB dt pib = false) : podeContrair69 d true dt pib ca aut = false := by
  cases d <;> simp_all [podeContrair69]

/-- Housing investments carried out after 25 April 2024 lose the exception. -/
theorem habitacao_apos_prazo (r : Date) (dt pib ca : Cents) (aut : Bool) (h : limiteHabitacao < r) :
    podeContrair69 (.habitacaoDL37 r) true dt pib ca aut = false := by
  have : ¬ (r ≤ limiteHabitacao) := by
    intro h'; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [podeContrair69, this]

/-! ## Arts. 71 n.º 2, 105, 106 n.º 1 — enlargements of the Lei 73/2013 art. 52 n.º 3 b) percentage in 2019 -/

/-- Purpose of the debt increase. -/
inductive FinalidadeAumento where
  | rusticosSantaRita        -- art. 71 n.º 2
  | aquisicaoBemLocado       -- art. 105
  | reabilitacaoUrbana       -- art. 106 n.º 1
  | outra
  deriving Repr, DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 71 n.º 2 (vigor 1900-01-01). Up to 60 % for rustic land of bairro de Santa Rita.
Source: Lei 71/2018 [corpo] art. 105 (vigor 1900-01-01). Up to 60 % for buying leased assets, if the monthly loan charge
is below the current lease's. Source: Lei 71/2018 [corpo] art. 106 n.º 1 (vigor 1900-01-01). Up to 30 % for urban
rehabilitation loans. `base` is the percentage of Lei 73/2013 art. 52 n.º 3 b) (parameter). -/
def tetoAumento2019 (base : Rate) (ano : Nat) (f : FinalidadeAumento) (parecerConjunto : Bool)
    (encargoMensalEmprestimo encargoMensalLocacao : Cents) : Rate :=
  if ano ≠ 2019 then base else
  match f with
  | .rusticosSantaRita => if parecerConjunto then max base 60000 else base
  | .aquisicaoBemLocado =>
      if parecerConjunto && decide (encargoMensalEmprestimo < encargoMensalLocacao) then max base 60000 else base
  | .reabilitacaoUrbana => max base 30000
  | .outra => base

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). The increase in a year is
allowed iff it is at most the ceiling percentage of the margin available at the start of the year.
-/
def aumentoPermitido (aumento margemInicio : Cents) (teto : Rate) : Bool :=
  decide (scaled aumento 100000 ≤ scaled margemInicio teto)

/-- art. 105 gives nothing when the loan's monthly charge is not lower than the lease's. -/
theorem locacao_mais_cara_sem_alargamento (base : Rate) (p : Bool) (e l : Cents) (h : l ≤ e) :
    tetoAumento2019 base 2019 .aquisicaoBemLocado p e l = base := by
  have : ¬ e < l := by unfold Cents at *; omega
  simp [tetoAumento2019, this]

/-- Outside 2019 none of the three enlargements applies. -/
theorem fora2019_base (base : Rate) (ano : Nat) (f : FinalidadeAumento) (p : Bool) (e l : Cents)
    (h : ano ≠ 2019) : tetoAumento2019 base ano f p e l = base := by
  simp [tetoAumento2019, h]

/-! ## Art. 78 — Hospital Central da Madeira -/

/-- Source: Lei 71/2018 [corpo] art. 78 (vigor 1900-01-01). Estimated regional programming: 265 983 447,05 €. -/
def programacaoHCM : Cents := 26598344705
/-- Source: Lei 71/2018 [corpo] art. 78 (vigor 1900-01-01). Ceiling of the 2019 transfer: 14 062 505,03 €. -/
def limite2019HCM : Cents := 1406250503

/-- Source: Lei 71/2018 [corpo] art. 78 (vigor 1900-01-01). Cumulative State support may not exceed 50 % of the
eligible value (construction, supervision, equipment), and the 2019 transfer may not exceed the 2019 ceiling. -/
def apoioHCMValido (custoElegivel transferidoAcumulado transferencia2019 : Cents) : Bool :=
  decide (scaled transferidoAcumulado 100000 ≤ scaled custoElegivel 50000)
  && decide (0 ≤ transferencia2019) && decide (transferencia2019 ≤ limite2019HCM)

/-- Half of the estimated programming is not a whole number of cents. -/
theorem metade_programacao_nao_inteira : programacaoHCM % 2 = 1 := by decide

/-! ## Art. 82 — participation of local authorities in State taxes -/

/-- Source: Lei 71/2018 [corpo] art. 82 n.º 1 a) (vigor 1900-01-01). FEF: 1 989 589 911 €. -/
def fef2019 : Cents := 198958991100
/-- Source: Lei 71/2018 [corpo] art. 82 n.º 1 b) (vigor 1900-01-01). FSM: 163 325 967 €. -/
def fsm2019 : Cents := 16332596700
/-- Source: Lei 71/2018 [corpo] art. 82 n.º 1 c) (vigor 1900-01-01). 5 % IRS participation: 493 754 692 €. -/
def irs5pc2019 : Cents := 49375469200
/-- Source: Lei 71/2018 [corpo] art. 82 n.º 1 c) (vigor 1900-01-01). Rate of the IRS participation: 5 %. -/
def taxaParticipacaoIRS : Rate := 5000
/-- Source: Lei 71/2018 [corpo] art. 82 n.º 5 (vigor 1900-01-01). General grant to parishes: 208 125 685 €. -/
def subvencaoFreguesias : Cents := 20812568500

/-- Source: Lei 71/2018 [corpo] art. 82 n.º 1 c) (vigor 1900-01-01). Municipality's IRS participation: 5 % of the
IRS of taxpayers domiciled there (units of 10⁻⁵ cent). -/
def participacaoIRS (colectaMunicipio : Cents) : Int := scaled colectaMunicipio taxaParticipacaoIRS

/-- Source: Lei 71/2018 [corpo] art. 82 n.º 7-8 (vigor 1900-01-01). In 2019 each municipality's participation is
at least the previous year's; the top-up is deducted from the amount of Lei 73/2013 art. 35 n.º 3 b). -/
def participacaoGarantida (ano : Nat) (calculada anterior : Cents) : Cents :=
  if ano = 2019 then max calculada anterior else calculada

/-- Source: Lei 71/2018 [corpo] art. 82 n.º 8 (vigor 1900-01-01). Amount deducted to fund the guarantee. -/
def deducaoGarantia (ano : Nat) (calculada anterior : Cents) : Cents :=
  participacaoGarantida ano calculada anterior - calculada

theorem garantia_82 (c a : Cents) :
    a ≤ participacaoGarantida 2019 c a ∧ c ≤ participacaoGarantida 2019 c a ∧
    0 ≤ deducaoGarantia 2019 c a := by
  simp only [participacaoGarantida, deducaoGarantia, if_true]
  unfold Cents at *
  omega

/-- The three municipal participations of n.º 1 total 2 646 670 570 €. -/
theorem total_participacoes_82 : fef2019 + fsm2019 + irs5pc2019 = 264667057000 := by decide

/-! ## Art. 83 — variable IRS participation -/

/-- Source: Lei 71/2018 [corpo] art. 83 n.º 1 (vigor 1900-01-01). Amount transferred: 426 905 825 €. -/
def participacaoVariavel : Cents := 42690582500

/-- Source: Lei 71/2018 [corpo] art. 83 n.º 2 (vigor 1900-01-01). Each duodécimo is due by day 15 of its month. -/
def prazoDuodecimo (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- 15 September 2019 is a Sunday. -/
example : prazoDuodecimo 2019 9 = ⟨2019, 9, 16⟩ := by decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 83 n.º 2 (vigor 1900-01-01). A monthly transfer is on time iff made by day 15
of the month it corresponds to. -/
def duodecimoTempestivo (ano mes : Nat) (pagamento : Date) : Bool :=
  decide (pagamento ≤ prazoDuodecimo ano mes)

/-- The total is not divisible into twelve equal parts in cents: 8 cents remain. -/
theorem duodecimo_resto : participacaoVariavel % 12 = 8 := by decide

/-! ## Art. 84 — pay of full-time parish presidents -/

/-- Source: Lei 71/2018 [corpo] art. 84 n.º 1 (vigor 1900-01-01). Amount distributed in 2019: 8 003 084 €. -/
def montanteEleitosFreguesia : Cents := 800308400
/-- Source: Lei 71/2018 [corpo] art. 84 n.º 2 (vigor 1900-01-01). Option deadline: end of 1st quarter 2019. -/
def prazoOpcaoPermanencia : Date := passaFim ⟨2019, 3, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 84 n.º 1-2 (vigor 1900-01-01). Amount for a parish: pay and charges of the
president in permanence, minus the monthly compensation he would have had in non-permanence; zero if the option was
not filed with DGAL by the end of the 1st quarter of 2019. -/
def verbaFreguesia (opcao : Option Date) (remuneracoesEncargos compensacaoNaoPermanencia : Cents) : Cents :=
  match opcao with
  | some d => if d ≤ prazoOpcaoPermanencia then remuneracoesEncargos - compensacaoNaoPermanencia else 0
  | none => 0

/-- Filed on Monday, 1 April 2019, the option still counts; on 2 April it does not. -/
example : [⟨2019, 4, 1⟩, ⟨2019, 4, 2⟩].map (fun d => verbaFreguesia (some d) 100 30) = [70, 0] := by
  decide +kernel

theorem opcao_tardia_84 (d : Date) (r c : Cents) (h : prazoOpcaoPermanencia < d) :
    verbaFreguesia (some d) r c = 0 := by
  have : ¬ (d ≤ prazoOpcaoPermanencia) := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [verbaFreguesia, this]

/-! ## Art. 87 — loans for debt from decentralization of competences -/

/-- A proposed new loan under art. 87. -/
structure EmprestimoDescentralizacao where
  prazoAnos : Nat               -- counted from the start of effects
  aumentaDividaTotal : Bool     -- n.º 1 a)
  liquidaVigentes : Bool        -- n.º 1 b): it pays existing loans / finance leases
  vaNovo : Cents                -- PV of total charges of the new loan
  vaAntigo : Cents              -- PV of total charges of the loan/lease repaid (incl. residual value)
  variacaoServicoDivida : Cents -- n.º 2
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 87 n.º 1 (vigor 1900-01-01). Maximum maturity: 20 years. -/
def prazoMaximo87 : Nat := 20

/-- Source: Lei 71/2018 [corpo] art. 87 n.º 1 b) (vigor 1900-01-01). PV condition (only for refinancing). -/
def condicaoB87 (e : EmprestimoDescentralizacao) : Bool :=
  !e.liquidaVigentes || decide (e.vaNovo < e.vaAntigo)

/-- Source: Lei 71/2018 [corpo] art. 87 n.º 2 (vigor 1900-01-01). Exception: the PV reduction exceeds the variation
of the municipality's debt service ("redução" read as `vaAntigo - vaNovo`). -/
def excecaoN2_87 (e : EmprestimoDescentralizacao) : Bool :=
  decide (e.variacaoServicoDivida < e.vaAntigo - e.vaNovo)

/-- Source: Lei 71/2018 [corpo] art. 87 n.º 1-2 (vigor 1900-01-01). The loan may be contracted iff maturity ≤ 20
years, total debt does not increase, and b) holds or the n.º 2 exception applies. -/
def emprestimoPermitido87 (e : EmprestimoDescentralizacao) : Bool :=
  decide (e.prazoAnos ≤ prazoMaximo87) && !e.aumentaDividaTotal && (condicaoB87 e || excecaoN2_87 e)

/-- When b) fails (a refinancing whose PV does not fall), the n.º 2 exception needs a fall of the debt service. -/
theorem excecaoN2_exige_queda_servico (e : EmprestimoDescentralizacao)
    (hb : condicaoB87 e = false) (hx : excecaoN2_87 e = true) : e.variacaoServicoDivida < 0 := by
  simp [condicaoB87, excecaoN2_87] at hb hx
  unfold Cents at *
  omega

/-! ## Art. 88 — available funds and entities with arrears (local subsector, 2019) -/

/-- Source: Lei 71/2018 [corpo] art. 88 n.º 2 (vigor 1900-01-01). For entities with arrears on 31-12-2018, the
own-revenue forecast for the next six months is at most 85 % of the average of the two last years' homologous
revenue, net of one-off revenue (exact comparison). -/
def previsaoReceitaValida (comAtrasos : Bool) (previsao r1 extra1 r2 extra2 : Cents) : Bool :=
  !comAtrasos || decide (scaled (2 * previsao) 100000 ≤ scaled ((r1 - extra1) + (r2 - extra2)) 85000)

/-- Source: Lei 71/2018 [corpo] art. 88 n.º 5-6 (vigor 1900-01-01). A local authority is excluded from Lei 8/2012 /
DL 127/2012 in 2019 iff it complies with the debt limits on 31-12-2018 and either was excluded in 2018 (n.º 5) or
meets its reporting duties to TdC and DGAL (n.º 6). -/
def excluidaLCPA2019 (excluida2018 cumpreLimites cumpreReporte : Bool) : Bool :=
  cumpreLimites && (excluida2018 || cumpreReporte)

/-- Source: Lei 71/2018 [corpo] art. 88 n.º 7 (vigor 1900-01-01). The n.º 6 exclusion takes effect after approval
of the accounts and from the date of communication to DGAL. -/
def exclusaoProduzEfeitos (aprovacaoContas comunicacao dia : Date) : Bool :=
  decide (aprovacaoContas < dia) && decide (comunicacao ≤ dia)

/-- No exclusion without compliance with the debt limits. -/
theorem exclusao_exige_limites (a r : Bool) : excluidaLCPA2019 a false r = false := by
  simp [excluidaLCPA2019]

/-- n.º 5 keeps a 2018-excluded authority excluded even if it fails its reporting duties (unlike n.º 6). -/
theorem n5_dispensa_reporte : excluidaLCPA2019 true true false = true := rfl

/-! ## Art. 89 — reduction of arrears -/

/-- Source: Lei 71/2018 [corpo] art. 89 n.º 1 (vigor 1900-01-01). Minimum reduction: 10 %. -/
def reducaoMinima89 : Rate := 10000

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). Deduction from transfers up to 20 % of their global
amount (FSM excluded). -/
def limiteDeducaoArt39 : Rate := 20000

/-- Source: Lei 71/2018 [corpo] art. 89 n.º 1-2 (vigor 1900-01-01). Shortfall of the reduction (units of 10⁻⁵ cent):
by end-2019, reduce at least 10 % of arrears > 90 days recorded in SIIAL in September 2018, on top of the PAEL
reduction; municipalities under a municipal adjustment programme are exempt. -/
def faltaReducao89 (programaAjustamento : Bool) (atrasosSet2018 reducaoPAEL reducaoEfetiva : Cents) : Int :=
  if programaAjustamento then 0
  else max 0 (scaled atrasosSet2018 reducaoMinima89 + scaled reducaoPAEL 100000 - scaled reducaoEfetiva 100000)

/-- Source: Lei 71/2018 [corpo] art. 89 n.º 3 (vigor 1900-01-01). Retention of State-budget transfers equal to the
shortfall, up to the art. 39 Lei 73/2013 limit (units of 10⁻⁵ cent). -/
def retencao89 (programaAjustamento : Bool) (atrasosSet2018 reducaoPAEL reducaoEfetiva transferenciasSemFSM : Cents) :
    Int :=
  min (faltaReducao89 programaAjustamento atrasosSet2018 reducaoPAEL reducaoEfetiva)
      (scaled transferenciasSemFSM limiteDeducaoArt39)

theorem retencao_limitada (p : Bool) (a pael r t : Cents) :
    retencao89 p a pael r t ≤ scaled t limiteDeducaoArt39 := by
  simp only [retencao89]; omega

theorem retencao_nula_se_cumpre (a pael r t : Cents) (ht : 0 ≤ t)
    (h : scaled a reducaoMinima89 + scaled pael 100000 ≤ scaled r 100000) :
    retencao89 false a pael r t = 0 := by
  simp only [retencao89, faltaReducao89, scaled, limiteDeducaoArt39, reducaoMinima89] at *
  simp only [Bool.false_eq_true, if_false]
  unfold Cents at *
  have : 0 ≤ t * 20000 := Int.mul_nonneg ht (by decide)
  omega

/-! ## Art. 90 — debt-settlement agreements of local authorities (2019) -/

/-- Debtor under art. 90. -/
inductive Devedor90 where
  | autarquia | servicoMunicipalizado | servicoIntermunicipalizado | empresaMunicipal
  deriving Repr, DecidableEq

/-- Creditor under art. 90. -/
inductive Credor90 where
  | sistemaAguaResiduos     -- inter/multimunicipal water, waste water, urban waste
  | parceriaDL90_2009
  | entidadeDL230_91_DL171_2001
  | operadorTransportes     -- n.º 2
  | outro
  deriving Repr, DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Maximum payment period: 25 years. -/
def periodoMaximo90 : Nat := 25

/-- Source: Lei 71/2018 [corpo] art. 90 n.º 1-2 (vigor 1900-01-01). An agreement may be concluded in 2019, for debts
due and recognized, to a listed creditor (transport operators only for municipal services), over ≤ 25 years. -/
def acordoPermitido90 (ano : Nat) (dev : Devedor90) (cred : Credor90) (vencidaReconhecida : Bool)
    (periodoAnos : Nat) : Bool :=
  decide (ano = 2019) && vencidaReconhecida && decide (periodoAnos ≤ periodoMaximo90) &&
  match cred with
  | .sistemaAguaResiduos | .parceriaDL90_2009 | .entidadeDL230_91_DL171_2001 => true
  | .operadorTransportes => decide (dev = .servicoMunicipalizado)
  | .outro => false

/-- Source: Lei 71/2018 [corpo] art. 90 n.º 6 (vigor 1900-01-01). Exceeding the art. 52 n.º 1
limit caused by newly recognized debt is allowed only with the joint dispatch. -/
def ultrapassagemAutorizada90 (dividaNovaReconhecida despachoConjunto : Bool) : Bool :=
  dividaNovaReconhecida && despachoConjunto

theorem transportes_so_SM (ano p : Nat) (dev : Devedor90) (v : Bool) (h : dev ≠ .servicoMunicipalizado) :
    acordoPermitido90 ano dev .operadorTransportes v p = false := by
  simp [acordoPermitido90, h]

/-! ## Art. 92 — loans to pay concessionaires -/

/-- Purpose of a loan exceeding the art. 52 n.º 1 limit under art. 92. -/
inductive Finalidade92 where
  | decisaoTransitada         -- n.º 1 a)
  | resgateConcessao          -- n.º 1 b), needs Finance opinion
  | acordoHomologado (constituicao : Date) (refletidoConta2018 : Bool) -- n.º 5
  | participacaoPrivada       -- n.º 8, needs Finance opinion qualifying it as financial operation
  | outra
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 92 n.º 5 (vigor 1900-01-01). Legal situations constituted before 31-12-2018. -/
def dataLimite92 : Date := ⟨2018, 12, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 92 n.º 2 (vigor 1900-01-01). PV of loan charges ≤ payments due, and available
margin at contraction ≥ margin at start of 2019. -/
def condicoesN2_92 (vaEmprestimo pagamentos margemAtual margemInicio2019 : Cents) : Bool :=
  decide (vaEmprestimo ≤ pagamentos) && decide (margemInicio2019 ≤ margemAtual)

/-- Source: Lei 71/2018 [corpo] art. 92 n.º 6 (vigor 1900-01-01). Maturity: the base rule (Lei 73/2013 art. 51 n.º 3,
parameter) or, exceptionally and with grounds, up to 35 years. -/
def prazoValido92 (prazoBase prazo : Nat) (excecionalFundamentado : Bool) : Bool :=
  decide (prazo ≤ prazoBase) || (excecionalFundamentado && decide (prazo ≤ 35))

/-- Source: Lei 71/2018 [corpo] art. 92 n.º 1, 2, 5, 8 (vigor 1900-01-01). May the loan exceed the art. 52 n.º 1
limit? n.º 1 / n.º 5 purposes require the n.º 2 conditions; n.º 8 requires only the Finance opinion. -/
def podeUltrapassar92 (f : Finalidade92) (parecerFinancas : Bool) (condN2 : Bool) : Bool :=
  match f with
  | .decisaoTransitada => condN2
  | .resgateConcessao => parecerFinancas && condN2
  | .acordoHomologado c r => decide (c < dataLimite92) && r && condN2
  | .participacaoPrivada => parecerFinancas
  | .outra => false

/-- Source: Lei 71/2018 [corpo] art. 92 n.º 3 (vigor 1900-01-01). End-2019 margin (excluding the loan) must not be
below the start-2019 margin. -/
def obrigacaoMargemFinal (margemFinalSemEmprestimo margemInicio : Cents) : Bool :=
  decide (margemInicio ≤ margemFinalSemEmprestimo)

/-- Read literally, an n.º 8 loan does not depend on the n.º 2 conditions. -/
theorem n8_sem_condicoes_n2 : podeUltrapassar92 .participacaoPrivada true false = true := rfl

/-! ## Art. 103 — Programa Polis -/

/-- Source: Lei 71/2018 [corpo] art. 103 n.º 1 (vigor 1900-01-01). Ceiling: 6 000 000 €. -/
def tetoPolis : Cents := 600000000

/-- Source: Lei 71/2018 [corpo] art. 103 n.º 1 (vigor 1900-01-01). Allocation of Polis capital is allowed iff
authorized by Finance and within 6 M€. -/
def alocacaoPolisPermitida (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (montante ≤ tetoPolis)

/-! ## Art. 104 — budgeting of revenue from property sales (2020 budget) -/

/-- Source: Lei 71/2018 [corpo] art. 104 n.º 1 (vigor 1900-01-01). Budgeted sales revenue ≤ annual
average of the 36 months preceding the month of preparation (`receitas36` = their sum, divided by
three; exact comparison). -/
def dentroMedia104 (orcamentado receitas36 : Cents) : Bool :=
  decide (orcamentado * 3 ≤ receitas36)

/-- With sales of 100 000 € in each of the 36 months, 1 200 000 € may be budgeted, and not one
cent more. -/
example : dentroMedia104 120000000 (36 * 10000000) = true ∧
    dentroMedia104 120000001 (36 * 10000000) = false := by
  decide

/-- Source: Lei 71/2018 [corpo] art. 104 n.º 1-2 (vigor 1900-01-01). Literal reading: with a concluded sale
contract, any amount may be budgeted. -/
def orcamentoValido104Literal (orcamentado receitas36 : Cents) (contratoCelebrado : Bool) : Bool :=
  contratoCelebrado || dentroMedia104 orcamentado receitas36

/-- Source: Lei 71/2018 [corpo] art. 104 n.º 1-2 (vigor 1900-01-01). Bounded reading: the excess over the average is
at most the value of the concluded contract. -/
def orcamentoValido104Limitado (orcamentado receitas36 valorContrato : Cents) : Bool :=
  decide (orcamentado * 3 ≤ receitas36 + valorContrato * 3)

/-- Source: Lei 71/2018 [corpo] art. 104 n.º 3 (vigor 1900-01-01). If the contract is not carried out in the year,
the budgeted revenue (and expenditure) is reduced by the unrealised amount. -/
def receitaRevista104 (orcamentado naoRealizado : Cents) : Cents := orcamentado - naoRealizado

/-- The two readings differ: a 1 € contract unlocks 1 000 000 € under the literal reading only. -/
theorem leituras_104_diferem :
    orcamentoValido104Literal 100000000 0 true = true ∧ orcamentoValido104Limitado 100000000 0 100 = false := by
  decide

/-! ## Art. 106 n.º 4 — housing loans above the debt limit -/

/-- Source: Lei 71/2018 [corpo] art. 106 n.º 4 (vigor 1900-01-01). Loans exclusively for rental programmes and DL
37/2018 housing, with the investment carried out by 25 April 2024, may exceed the art. 52 n.º 1 limit. -/
def habitacaoPodeUltrapassar (exclusivamenteHabitacao : Bool) (realizacao : Date) : Bool :=
  exclusivamenteHabitacao && decide (realizacao ≤ limiteHabitacao)

/-! ## Art. 107 — debt for recovery from large fires -/

/-- Source: Lei 71/2018 [corpo] art. 107 n.º 2 (vigor 1900-01-01). Large fire threshold: 4500 ha (in ares). -/
def areaMinimaAres : Nat := 450000

/-- Source: Lei 71/2018 [corpo] art. 107 n.º 2 (vigor 1900-01-01). A rural fire is large iff burnt area ≥ 4500 ha
or ≥ 10 % of the area of the affected municipality (areas in ares). -/
def incendioGrandesDimensoes (ardidaAres concelhoAres : Nat) : Bool :=
  decide (areaMinimaAres ≤ ardidaAres) || decide (concelhoAres ≤ 10 * ardidaAres)

/-- Source: Lei 71/2018 [corpo] art. 107 n.º 1 (vigor 1900-01-01). In 2019, debt exclusively for recovery from large
fires of 2017 or 2018 may exceed the limits of Lei 73/2013 art. 52 n.º 3. -/
def dividaIncendioExcecionada (ano anoIncendio : Nat) (exclusivamenteRecuperacao : Bool)
    (ardidaAres concelhoAres : Nat) : Bool :=
  decide (ano = 2019) && (decide (anoIncendio = 2017) || decide (anoIncendio = 2018)) &&
  exclusivamenteRecuperacao && incendioGrandesDimensoes ardidaAres concelhoAres

/-- Reaching 10 % of the municipality's area suffices, whatever the absolute burnt area (so in municipalities up to
45 000 ha the 10 % branch is reached first). -/
theorem pequeno_concelho_10pc (a c : Nat) (h : c ≤ 10 * a) :
    incendioGrandesDimensoes a c = true := by
  simp [incendioGrandesDimensoes, h]

/-! ## Art. 110 — flexible pension age: removal of the sustainability factor -/

/-- Source: Lei 71/2018 [corpo] art. 110 n.º 2 a) (vigor 1900-01-01). First phase start: 1 January 2019 (age ≥ 63). -/
def fase1 : Date := ⟨2019, 1, 1⟩
/-- Source: Lei 71/2018 [corpo] art. 110 n.º 2 b) (vigor 1900-01-01). Second phase start: 1 October 2019 (age ≥ 60). -/
def fase2 : Date := ⟨2019, 10, 1⟩

/-- Source: Lei 71/2018 [corpo] art. 110 n.º 2 (vigor 1900-01-01). The sustainability factor is removed iff the
pensioner had ≥ 40 years of contributions at 60 and either is ≥ 63 with pension start ≥ 1-1-2019 or is ≥ 60 with
start ≥ 1-10-2019. -/
def eliminaFatorSustentabilidade (idade carreiraAos60 : Nat) (inicio : Date) : Bool :=
  decide (40 ≤ carreiraAos60) &&
  ((decide (fase1 ≤ inicio) && decide (63 ≤ idade)) || (decide (fase2 ≤ inicio) && decide (60 ≤ idade)))

/-- Gap: pensioners aged 60-62 whose pension starts between 1 January and 30 September 2019 are not covered. -/
theorem lacuna_60_62 (idade c : Nat) (inicio : Date) (hi : idade < 63) (h : inicio < fase2) :
    eliminaFatorSustentabilidade idade c inicio = false := by
  have h2 : ¬ (fase2 ≤ inicio) := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  have h3 : ¬ (63 ≤ idade) := by omega
  simp [eliminaFatorSustentabilidade, h2, h3]

/-! ## Art. 112 — retirement of Azores public slaughterhouse workers -/

/-- Lei 7-A/2016 was published on 30 March 2016 and entered into force on the next day.
Source: Lei 7-A/2016 [corpo] art. 218 (vigor 1900-01-01). -/
def entradaVigorLei7A2016 : Date := ⟨2016, 3, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 112 n.º 1-2 (vigor 1900-01-01). May retire at 55 without penalty if the
conditions of LTFP art. 159 n.º 3 b) hold; for CGA/RGSS members, the request must follow the entry into force of
Lei 7-A/2016. -/
def aposentacaoMatadouros (idade : Nat) (condicoesLTFP : Bool) (pedido : Date) : Bool :=
  decide (55 ≤ idade) && condicoesLTFP && decide (entradaVigorLei7A2016 < pedido)

/-- Source: Lei 71/2018 [corpo] art. 112 n.º 1 (vigor 1900-01-01). Penalty applied to the pension: none when
eligible, otherwise the general-regime penalty (parameter). -/
def penalizacaoMatadouros (elegivel : Bool) (penalizacaoGeral : Rate) : Rate :=
  if elegivel then 0 else penalizacaoGeral

/-! ## Art. 113 — extraordinary pension update (January 2019) -/

/-- Source: Lei 71/2018 [corpo] art. 113 n.º 1 (vigor 1900-01-01). Eligibility: global pension amount ≤ 1,5 × IAS. -/
def elegivel113 (montanteGlobal ias : Cents) : Bool := decide (2 * montanteGlobal ≤ 3 * ias)

/-- Source: Lei 71/2018 [corpo] art. 113 n.º 1-2 (vigor 1900-01-01). Base: 10 €, or 6 € if the pensioner has a
pension updated between 2011 and 2015. -/
def base113 (atualizadaEntre2011e2015 : Bool) : Cents := if atualizadaEntre2011e2015 then 600 else 1000

/-- Source: Lei 71/2018 [corpo] art. 113 n.º 1-3 (vigor 1900-01-01). Extraordinary update paid: the base minus the
regular January 2019 update (incorporated), never negative; zero if not eligible. -/
def atualizacaoExtra113 (montanteGlobal ias : Cents) (atualizada : Bool) (regular : Cents) : Cents :=
  if elegivel113 montanteGlobal ias then max 0 (base113 atualizada - regular) else 0

/-- For an eligible pensioner the total January 2019 increase is `max(base, regular)`. -/
theorem aumento_total_113 (g ias : Cents) (a : Bool) (r : Cents) (h : elegivel113 g ias = true) :
    r + atualizacaoExtra113 g ias a r = max (base113 a) r := by
  simp only [atualizacaoExtra113, h, if_true]
  unfold Cents at *
  cases a <;> simp only [base113] <;> omega

/-- Cliff at 1,5 × IAS: a pensioner one cent above the threshold (`2 g = 3 IAS`) ends with a lower total than one
exactly at it, whenever the regular update is below base − 1 cent. -/
theorem degrau_limiar_113 (g ias : Cents) (a : Bool) (r : Cents) (h0 : 2 * g = 3 * ias)
    (hlow : r + 1 < base113 a) :
    (g + 1) + r + atualizacaoExtra113 (g + 1) ias a r < g + r + atualizacaoExtra113 g ias a r := by
  have hn : elegivel113 (g + 1) ias = false := by
    simp only [elegivel113, decide_eq_false_iff_not]; unfold Cents at *; omega
  have hy : elegivel113 g ias = true := by
    simp only [elegivel113, decide_eq_true_eq]; unfold Cents at *; omega
  simp only [atualizacaoExtra113, hn, hy, if_true, Bool.false_eq_true, if_false]
  unfold Cents at *
  cases a <;> simp only [base113] at * <;> omega

/-! ## Art. 114 — extraordinary complement for minimum pensions -/

/-- Source: Lei 71/2018 [corpo] art. 114 n.º 1 (vigor 1900-01-01). New minimum pensions starting from 1-1-2019. -/
def inicioNovas114 : Date := ⟨2019, 1, 1⟩
/-- Source: Lei 71/2018 [corpo] art. 114 n.º 3 (vigor 1900-01-01). Also pensions started from January 2017. -/
def inicioRetroativo114 : Date := ⟨2017, 1, 1⟩

/-- Source: Lei 71/2018 [corpo] art. 114 n.º 1-4 (vigor 1900-01-01). Eligibility for the complement from 1-1-2019:
a covered minimum pension starting from 1-1-2019 (n.º 1) or between January 2017 and December 2018 (n.º 3), with
global pension amount ≤ 1,5 × IAS (n.º 2). -/
def elegivel114 (pensaoMinimaAbrangida : Bool) (inicio : Date) (montanteGlobal ias : Cents) : Bool :=
  pensaoMinimaAbrangida &&
  (decide (inicioNovas114 ≤ inicio) || (decide (inicioRetroativo114 ≤ inicio) && decide (inicio < inicioNovas114)))
  && decide (2 * montanteGlobal ≤ 3 * ias)

/-- n.º 1 and n.º 3 together cover every start date from 1 January 2017, with no gap. -/
theorem sem_lacuna_114 (p : Bool) (i : Date) (g ias : Cents) :
    elegivel114 p i g ias =
      (p && decide (inicioRetroativo114 ≤ i) && decide (2 * g ≤ 3 * ias)) := by
  simp only [elegivel114]
  by_cases h1 : inicioNovas114 ≤ i
  · have : inicioRetroativo114 ≤ i := by
      show inicioRetroativo114.key ≤ i.key
      have : inicioNovas114.key ≤ i.key := h1
      simp [inicioRetroativo114, inicioNovas114, Date.key] at *; omega
    simp [h1, this]
  · have h2 : i < inicioNovas114 := by
      show i.key < inicioNovas114.key
      have : ¬ inicioNovas114.key ≤ i.key := h1
      omega
    simp [h1, h2]

/-! ## Art. 116 — special access to subsequent social unemployment benefit -/

/-- Source: Lei 71/2018 [corpo] art. 116 n.º 1 (vigor 1900-01-01). Special condition: aged ≥ 52 at the initial
unemployment and meeting the conditions of DL 220/2006 art. 57 (input). -/
def condicaoEspecial116 (idadeDesempregoInicial : Nat) (acessoArt57 : Bool) : Bool :=
  decide (52 ≤ idadeDesempregoInicial) && acessoArt57

/-- Source: Lei 71/2018 [corpo] art. 116 n.º 1-2 (vigor 1900-01-01). Resource condition: monthly income (per head,
or of the single beneficiary) ≤ the DL 220/2006 art. 24 n.º 2 referential, increased by 25 % under the special
condition (exact comparison). -/
def condicaoRecursos116 (especial : Bool) (referencial rendimento : Cents) : Bool :=
  decide (scaled rendimento 100000 ≤ scaled referencial (if especial then 125000 else 100000))

/-- The special condition never makes the resource test harder. -/
theorem especial_mais_favoravel (ref r : Cents) (href : 0 ≤ ref) :
    condicaoRecursos116 false ref r = true → condicaoRecursos116 true ref r = true := by
  simp only [condicaoRecursos116, scaled, decide_eq_true_eq, if_true, Bool.false_eq_true, if_false]
  unfold Cents Rate at *
  intro h
  omega

end Law.Acts.Lei_71_2018.P032
