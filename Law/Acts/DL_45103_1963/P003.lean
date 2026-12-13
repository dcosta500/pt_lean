import Law.Common

/-!
# DL 45103/1963 (Código da Contribuição Industrial, annex), batch 003

Unqualified article numbers are those of the Código (ctx `anexo`), arts. 95 to 159.

## Formalized
* Art. 95 (no liquidation below 100$00), 100 (delivery of the conhecimentos de cobrança, notices on the 25th),
  101 (payment dates, instalments, discount, surcharge), 101-A (annulment by deduction on 15 September),
  102 (payment on cessation, omission, additional liquidation), 104 (executive procedure after 60 days),
  114 (examination of group A books, draw, new determination), 119 (communication of contracts above 50000$00),
  128, 130 (communications to the DGCI), 134 (keeping of books, arrears), 136 (starting dates of the periods to
  complain), 138 (hierarchical appeal), 139 (annulment ex officio), 140 (annulment title, interest at 12%),
  142 (multas for declarations), 145, 147 (multas for the books), 153 (limitation of the transgression
  proceeding), 155 (limitation of the multa), 159 (publicity of the conviction).

## Modelling choices and readings
* Money is in whole escudos (`Escudos := Int`; "100$00" is `100`), not the euro cents of `Law.Common`: the act is in
  escudos. Dates are those of `Law.Common.Date`.
* A period of years ends on the same day-of-month of the later year (clamped at month end). A period "within five
  years" (arts. 153) includes that last day; "ainda não tiverem decorrido cinco anos" (art. 139) is read the same
  way, so annulment is still possible on that day. "Passados 60 dias" (art. 104) means the executive procedure is
  possible from the 61st day after the due date.
* Periods in days are counted from the day of the event named in the article, as calendar days (`Date.addDays`). Where
  the article does not say when a period starts (art. 102 §1 and art. 138 §1), it is the notification.
* Art. 101: "iguais" instalments are `colecta / 2` and the rest, so they differ by one escudo when the amount is odd
  (`art101_prestacoes_iguais_iff`). The statutory threshold 1000$00 is applied to the colecta, without the surcharge of
  §2. §1 "de montante inferior a 1000$00" is read as qualifying both groups B and C (otherwise §1 would contradict
  alínea c)). The surcharge of §2 is added to the first instalment; where payment is in one go, it is added to that
  payment (the article does not say).
* Art. 102 §3: only the part of the colecta in instalments already due, or whose collection is running, goes to
  virtual collection (`parteCobrancaVirtual`); what happens with the rest is the normal payment of art. 101.
* Art. 114 §1 "10 por cento": rounding down (`n / 10`). The unexamined taxpayers are the ones the DGCI must choose.
* Art. 139: the corpo requires an error "imputável aos serviços"; §1 "O mesmo se observará" is read as annulment
  ex officio within the same five years, without the fault requirement. The five years run from the later of the
  opening of the cofres and the payment, if there is one (the text says "ou sobre o pagamento eventual").
* Art. 140 §1 interest: 12% per year, day count base a parameter (statute silent), rounded down.
* Art. 142: an exempt taxpayer in an art. 111 infraction is punished only by §1 2.º (100$00 to 5000$00), also when
  there is dolo or simple negligence. With dolo and a lower liquidation resulting, the multa is the double of the
  contribution, bounded below by the minimum for the group and above by 1000000$00 (a single value).
  The presumptions of §2 are rebuttable (`Bool` input).
* Facts left to judgment (error imputable to the services, simple negligence, doubts on the accounting) are `Bool` inputs.

## What the theorems show
* The deadlines of art. 100 always fall before the first payment month of art. 101 (`avisos_antes_do_pagamento`).
* Art. 101: the instalments always add up to the colecta plus surcharge (`art101_total`).
* Art. 101-A: the deduction empties the second instalment before the first, and a title of annulment arises only when
  both are exhausted.
* Art. 104: a single overdue instalment makes the whole unpaid balance executable (`art104_totalidade`).
* Art. 114: the draw of 10% a year reaches at most half of the group A taxpayers in a quinquennium
  (`sorteio_cobre_no_maximo_metade`), so the "at least once in each quinquennium" depends on the DGCI exams.
* Art. 134 §único and art. 145: for a book of art. 133, arrears of 31 to 90 days are forbidden but not punished by
  art. 145 (`art134_art145_atraso_31_a_90`); other provisions may punish them.
* Art. 142: every frame is well formed, and the minimum under dolo is above the ordinary minimum.

## Findings
None.

## Left out
* The content of the editais and publicity formalities (art. 100 §2, art. 159 §1 and §2), the composition of the draw
  (art. 114 §1 2.º and 3.º), the model numbers of forms and the bookkeeping of the treasury (art. 101 §5,
  art. 101-A §1), the criminal procedure (art. 147 final words), and the period for the ordinary complaint, which is in
  the Código de Processo das Contribuições e Impostos.
-/

namespace Law.Acts.DL_45103_1963.P003

open Law

-- Money of this act, in whole escudos.
-- Whole escudos (notation for `Int`, so that `omega` sees the numerals).
local notation "Escudos" => Int

/-- Group of taxpayer of the contribuição industrial. -/
inductive Grupo | A | B | C
  deriving DecidableEq, Repr

/-- Frame (minimum, maximum) of a multa, in escudos. -/
structure Moldura where
  min : Escudos
  max : Escudos
  deriving DecidableEq, Repr

/-! ## Date helpers -/

/-- The same day-of-month `n` years later, clamped at the end of the month (29 February). -/
def addAnos (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, Nat.min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- A period of `n` years starting on `inicio` has ended on `hoje`: `hoje` is after the last day. -/
def decorreramAnos (inicio hoje : Date) (n : Nat) : Bool := decide (addAnos inicio n < hoje)

/-- The month after the date, as (year, month). -/
def mesSeguinte (t : Date) : Nat × Nat := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)

/-! ## Art. 95 -/

/-- Source: DL 45103/1963 [anexo] art. 95 (vigor 1975-08-06). A liquidation, even additional, is made only if its amount is at least 100$00. -/
def liquidacaoEfectuada (quantitativo : Escudos) : Bool := decide (100 ≤ quantitativo)

/-! ## Art. 100 -/

/-- Kinds of collection to which art. 100 gives a delivery date. -/
inductive Cobranca | provisoriaA2 | provisoriaB | correccaoOuArt86 | grupoC
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 100 (vigor 1976-07-05). Date by which the conhecimentos de cobrança are delivered to the treasuries, in the given year (20 July, 15 December, 15 September, 20 June). -/
def prazoEntrega (c : Cobranca) (ano : Nat) : Date :=
  match c with
  | .provisoriaA2 => ⟨ano, 7, 20⟩
  | .provisoriaB => ⟨ano, 12, 15⟩
  | .correccaoOuArt86 => ⟨ano, 9, 15⟩
  | .grupoC => ⟨ano, 6, 20⟩

/-- Source: DL 45103/1963 [anexo] art. 100 §1.º (vigor 1976-07-05). The treasurer sends the notices for payment at the cofre by the 25th of each month named in the alíneas. -/
def prazoAviso (c : Cobranca) (ano : Nat) : Date :=
  let e := prazoEntrega c ano
  ⟨e.y, e.m, 25⟩

/-! ## Art. 101 -/

/-- Kinds of liquidation for payment (art. 101 alíneas a to e). -/
inductive Liquidacao
  | provisoriaA1       -- art. 85 a) 1.º, paid on the day of the declaration
  | provisoriaA2       -- art. 85 a) 2.º
  | provisoriaB
  | correccaoOuArt86
  | grupoC
  deriving DecidableEq, Repr

/-- One payment: the month and the amount. -/
structure Prestacao where
  mes : Nat
  valor : Escudos
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 101 a) and § 3.º (vigor 1976-07-05). Discount (milli-percent) for payment on the day of the declaration: 2% in April, 1% in May, none otherwise or in the case of art. 45 § 3.º. -/
def descontoA1 (mesDoPagamento : Nat) (hipoteseArt45Par3 : Bool) : Rate :=
  if hipoteseArt45Par3 then 0
  else if mesDoPagamento = 4 then 2000
  else if mesDoPagamento = 5 then 1000
  else 0

/-- Source: DL 45103/1963 [anexo] art. 101 a) (vigor 1976-07-05). Amount paid in the case of a): the colecta less the discount (exact, in escudos times 1000, divided by 100000, rounded down), plus any surcharge. -/
def valorA1 (colecta agravamento : Escudos) (mes : Nat) (par3 : Bool) : Escudos :=
  colecta - colecta * descontoA1 mes par3 / 100000 + agravamento

/-- Source: DL 45103/1963 [anexo] art. 101 § 4.º (vigor 1976-07-05). If the payment of a) is not made on the day, the declaration is without effect. -/
def declaracaoSemEfeito (pagaNoDia : Bool) : Bool := !pagaNoDia

/-- Source: DL 45103/1963 [anexo] art. 101 a) to e) and §§ 1.º, 2.º (vigor 1976-07-05). Payment plan: months and amounts. B and C pay in two equal instalments from 1000$00 (January and July; July and October), in one go below it (January; July). The surcharge of art. 75 § único goes with the first payment. -/
def plano (l : Liquidacao) (colecta agravamento : Escudos) (mesDaDeclaracao : Nat) : List Prestacao :=
  match l with
  | .provisoriaA1 => [⟨mesDaDeclaracao, colecta + agravamento⟩]
  | .provisoriaA2 => [⟨8, colecta + agravamento⟩]
  | .provisoriaB =>
      if 1000 ≤ colecta then [⟨1, colecta / 2 + agravamento⟩, ⟨7, colecta - colecta / 2⟩]
      else [⟨1, colecta + agravamento⟩]
  | .correccaoOuArt86 => [⟨10, colecta + agravamento⟩]
  | .grupoC =>
      if 1000 ≤ colecta then [⟨7, colecta / 2 + agravamento⟩, ⟨10, colecta - colecta / 2⟩]
      else [⟨7, colecta + agravamento⟩]

/-- Total of a payment plan. -/
def totalPlano (p : List Prestacao) : Escudos := (p.map Prestacao.valor).sum

/-- First month in which payment can be made, for the kinds with a fixed calendar (art. 101 b to e). -/
def primeiroMesPagamento : Cobranca → Nat
  | .provisoriaA2 => 8
  | .provisoriaB => 1
  | .correccaoOuArt86 => 10
  | .grupoC => 7

/-- Month of the notices of art. 100 § 1.º for each kind. -/
def mesAviso : Cobranca → Nat
  | .provisoriaA2 => 7
  | .provisoriaB => 12
  | .correccaoOuArt86 => 9
  | .grupoC => 6

/-- The notices (25th of the month of delivery) always come before the first payment month (December before
January of the next year), and `plano` pays in exactly that month. -/
theorem avisos_antes_do_pagamento :
    (∀ c : Cobranca, mesAviso c % 12 < primeiroMesPagamento c % 12) ∧
    (∀ c : Cobranca, (prazoAviso c 2000).m = mesAviso c) ∧
    (∀ colecta ag m, (plano .provisoriaA2 colecta ag m).map Prestacao.mes = [primeiroMesPagamento .provisoriaA2]) ∧
    (∀ colecta ag m, (plano .correccaoOuArt86 colecta ag m).map Prestacao.mes = [primeiroMesPagamento .correccaoOuArt86]) ∧
    (∀ colecta ag m, ((plano .provisoriaB colecta ag m).map Prestacao.mes).head? = some (primeiroMesPagamento .provisoriaB)) ∧
    (∀ colecta ag m, ((plano .grupoC colecta ag m).map Prestacao.mes).head? = some (primeiroMesPagamento .grupoC)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro c; cases c <;> decide
  · intro c; cases c <;> decide
  · intro _ _ _; rfl
  · intro _ _ _; rfl
  · intro colecta ag m; simp only [plano]; (repeat' split) <;> rfl
  · intro colecta ag m; simp only [plano]; (repeat' split) <;> rfl

/-- The instalments always add up to the colecta plus the surcharge. -/
theorem art101_total (l : Liquidacao) (colecta ag : Escudos) (m : Nat) :
    totalPlano (plano l colecta ag m) = colecta + ag := by
  cases l <;> simp only [plano, totalPlano] <;> (try split) <;> simp <;> omega

/-- The two "equal" instalments are equal exactly when the colecta is even. -/
theorem art101_prestacoes_iguais_iff (colecta : Escudos) : colecta / 2 = colecta - colecta / 2 ↔ colecta % 2 = 0 := by
  omega

/-- The discount never makes the payment larger than the colecta (for non-negative colecta). -/
theorem desconto_nao_aumenta (colecta : Escudos) (mes : Nat) (p : Bool) (h : 0 ≤ colecta) :
    valorA1 colecta 0 mes p ≤ colecta := by
  unfold valorA1 descontoA1
  (repeat' split) <;> omega

/-! ## Art. 101-A -/

/-- Source: DL 45103/1963 [anexo] art. 101-A (vigor 1976-07-05). Annulment of `anulacao` by deduction from the colecta unpaid on 15 September (`p1` first instalment, `p2` second, 0 if none), second instalment first (§ 2.º); the rest is a title of annulment. Returns (deducted from first, deducted from second, title). -/
def anulacaoPorDeducao (anulacao p1 p2 : Escudos) : Escudos × Escudos × Escudos :=
  let d2 := min anulacao p2
  let d1 := min (anulacao - d2) p1
  (d1, d2, anulacao - d2 - d1)

/-- Source: DL 45103/1963 [anexo] art. 101-A § 1.º (vigor 1976-07-05). The finance offices annotate the annulments in the conhecimentos by 15 September. -/
def dataAverbamentoAnulacao (ano : Nat) : Date := ⟨ano, 9, 15⟩

/-- Everything annulled is accounted for, nothing exceeds what is owed. -/
theorem art101A_conserva (a p1 p2 : Escudos) (ha : 0 ≤ a) (h1 : 0 ≤ p1) (h2 : 0 ≤ p2) :
    let r := anulacaoPorDeducao a p1 p2
    r.1 + r.2.1 + r.2.2 = a ∧ r.1 ≤ p1 ∧ r.2.1 ≤ p2 ∧ 0 ≤ r.1 ∧ 0 ≤ r.2.1 ∧ 0 ≤ r.2.2 := by
  simp only [anulacaoPorDeducao, Int.min_def]
  (repeat' split) <;> omega

/-- The second instalment is exhausted before the first is touched, and a title arises only when both are exhausted. -/
theorem art101A_ordem (a p1 p2 : Escudos) (ha : 0 ≤ a) (h1 : 0 ≤ p1) (h2 : 0 ≤ p2) :
    let r := anulacaoPorDeducao a p1 p2
    (0 < r.1 → r.2.1 = p2) ∧ (0 < r.2.2 → r.1 = p1 ∧ r.2.1 = p2) := by
  simp only [anulacaoPorDeducao, Int.min_def]
  (repeat' split) <;> omega

/-! ## Art. 102 -/

/-- How the contribution is to be paid under art. 102. -/
inductive FormaPagamento
  | noDiaDaDeclaracao   -- corpo, via conhecimento modelo n.º 10
  | notificadoQuinzeDias -- § 1.º
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 102 and § 1.º (vigor 1976-07-05). Total cessation of group A with the declaration within the legal period or the 15 days after: payment on the day of the declaration. Other cessations, omission and additional liquidation: notification to pay within 15 days. No rule of this article otherwise. -/
def formaPagamento (cessacaoTotal : Bool) (grupo : Grupo) (declaracaoNoPrazoOuAte15Dias : Bool)
    (omissaoOuAdicional : Bool) : Option FormaPagamento :=
  if cessacaoTotal && decide (grupo = .A) && declaracaoNoPrazoOuAte15Dias then some .noDiaDaDeclaracao
  else if cessacaoTotal || omissaoOuAdicional then some .notificadoQuinzeDias
  else none

/-- Source: DL 45103/1963 [anexo] art. 102 § 1.º (vigor 1976-07-05). Last day to pay after notification, 15 days. -/
def fimPrazoPagamentoNotificado (notificacao : Date) : Date := notificacao.addDays 15

/-- Source: DL 45103/1963 [anexo] art. 102 § 2.º (vigor 1976-07-05). If not paid in the period, virtual collection follows, with payment in the month after the debit to the treasurer. -/
def cobrancaVirtual (pagoNoPrazo : Bool) (debitoAoTesoureiro : Date) : Option (Nat × Nat) :=
  if pagoNoPrazo then none else some (mesSeguinte debitoAoTesoureiro)

/-- Source: DL 45103/1963 [anexo] art. 102 § 3.º (vigor 1976-07-05). When the liquidation precedes the due date of some instalments, virtual collection covers only the instalments that would already have fallen due or whose period would be running (flag `true`). -/
def parteCobrancaVirtual (prestacoes : List (Escudos × Bool)) : Escudos :=
  ((prestacoes.filter (·.2)).map (·.1)).sum

/-! ## Art. 104 -/

/-- Source: DL 45103/1963 [anexo] art. 104 (vigor 1900-01-01). More than 60 days have passed since the due date. -/
def passaram60Dias (vencimento hoje : Date) : Bool := decide (vencimento.addDays 60 < hoje)

/-- Source: DL 45103/1963 [anexo] art. 104 (vigor 1900-01-01). Executive procedure for the whole tax when some instalment (due date, amount, paid?) is unpaid 60 days after its due date; the instalments not yet paid are all treated as due. Returns the amount to collect. -/
def quantiaExecutiva (prestacoes : List (Date × Escudos × Bool)) (hoje : Date) : Option Escudos :=
  if prestacoes.any (fun p => !p.2.2 && passaram60Dias p.1 hoje) then
    some (((prestacoes.filter (fun p => !p.2.2)).map (fun p => p.2.1)).sum)
  else none

/-- One overdue instalment makes the whole unpaid balance executable, including instalments not yet due. -/
theorem art104_totalidade (v1 v2 hoje : Date) (a1 a2 : Escudos) (h : passaram60Dias v1 hoje = true)
    (hnao : passaram60Dias v2 hoje = false) :
    quantiaExecutiva [(v1, a1, false), (v2, a2, false)] hoje = some (a1 + a2) := by
  simp [quantiaExecutiva, h, hnao]

/-! ## Art. 114 -/

/-- Source: DL 45103/1963 [anexo] art. 114 § 1.º 1.º (vigor 1976-07-05). Number of group A taxpayers drawn each January, 10% of `n` (rounded down; the article gives no rounding). -/
def numeroSorteados (n : Nat) : Nat := n / 10

/-- Source: DL 45103/1963 [anexo] art. 114 § 1.º (vigor 1976-07-05). The draw is in January. -/
def mesDoSorteio : Nat := 1

/-- Source: DL 45103/1963 [anexo] art. 114 § 1.º (vigor 1976-07-05). Taxpayers whose books must still be examined in a quinquennium, by the DGCI's own initiative, if the draws chose different taxpayers each year (best case for the draw). -/
def exameDiscricionarioMinimo (n : Nat) : Nat := n - 5 * numeroSorteados n

/-- Source: DL 45103/1963 [anexo] art. 114 § 2.º (vigor 1976-07-05). The matéria colectável is determined anew by group B rules when the books make control impossible or leave well-founded doubts. -/
def novaDeterminacao (impossivelControlar duvidasFundadas : Bool) : Bool := impossivelControlar || duvidasFundadas

/-- Source: DL 45103/1963 [anexo] art. 114 § 2.º (vigor 1976-07-05). Last day of the complaint against the new determination, 15 days after notification. -/
def fimReclamacaoNovaDeterminacao (notificacao : Date) : Date := notificacao.addDays 15

/-- Five yearly draws of 10% reach at most half of the taxpayers, so the DGCI must examine at least the other half. -/
theorem sorteio_cobre_no_maximo_metade (n : Nat) : 5 * numeroSorteados n ≤ n / 2 ∧ n / 2 ≤ exameDiscricionarioMinimo n := by
  unfold exameDiscricionarioMinimo numeroSorteados
  omega

/-! ## Arts. 119, 128, 130 -/

/-- Source: DL 45103/1963 [anexo] art. 119 and § único (vigor 1976-07-05). The listed entities must communicate to the DGCI an adjudication or acquisition of value above 50000$00 (service contracts too, unless the pay is employment income under art. 50 of the Código do Imposto Profissional). -/
def deveComunicarContrato (entidadeAbrangida : Bool) (valor : Escudos) (contratoDeServicos : Bool)
    (remuneracaoRendimentoDoTrabalho : Bool) : Bool :=
  entidadeAbrangida && decide (50000 < valor) && !(contratoDeServicos && remuneracaoRendimentoDoTrabalho)

/-- Source: DL 45103/1963 [anexo] art. 119 (vigor 1976-07-05). Last day to communicate, 30 days after the contract. -/
def fimComunicacaoContrato (contrato : Date) : Date := contrato.addDays 30

/-- Source: DL 45103/1963 [anexo] art. 128 (vigor 1976-07-05). Last day for the Direcção-Geral de Preços to communicate the official approval of car prices, 30 days. -/
def fimComunicacaoPrecosAutomoveis (aprovacao : Date) : Date := aprovacao.addDays 30

/-- Source: DL 45103/1963 [anexo] art. 130 and § único (vigor 1900-01-01). Maps (and the note of workshops licensed) are sent by 30 April of each year, about the previous year (`ano` is the year of sending). -/
def prazoMapasMinas (ano : Nat) : Date := ⟨ano, 4, 30⟩

/-- Source: DL 45103/1963 [anexo] art. 130 (vigor 1900-01-01). Year to which the maps refer. -/
def anoDosMapas (anoDoEnvio : Nat) : Nat := anoDoEnvio - 1

/-! ## Art. 134 -/

/-- Source: DL 45103/1963 [anexo] art. 134 (vigor 1965-06-12). The books and documents of a given year must be kept in good order for the five civil years after it: `ano` is within the duty. -/
def deveConservar (anoDaEscrituracao ano : Nat) : Bool := decide (anoDaEscrituracao < ano ∧ ano ≤ anoDaEscrituracao + 5)

/-- Source: DL 45103/1963 [anexo] art. 134 § único (vigor 1965-06-12). Arrears allowed in the bookkeeping: at most 30 days in the books of art. 133, 90 in the others. -/
def atrasoPermitido (livroDoArt133 : Bool) (diasDeAtraso : Nat) : Bool :=
  decide (diasDeAtraso ≤ if livroDoArt133 then 30 else 90)

/-! ## Art. 136 -/

/-- Source: DL 45103/1963 [anexo] art. 136 § 1.º (vigor 1976-07-05). The ordinary complaint or impugnation of this article applies to a determination of the matéria colectável that is not in the cases of art. 138 and gives no liquidation. -/
def aplicaReclamacaoArt136 (casoArt138 geraLiquidacao : Bool) : Bool := !casoArt138 && !geraLiquidacao

/-- Source: DL 45103/1963 [anexo] art. 136 § 2.º (vigor 1976-07-05). Notification required: determination after the date of art. 85 or 86, with no liquidation and, in the case of art. 85, modifying the base of the provisional liquidation. -/
def notificacaoObrigatoria (apos15Set semLiquidacao hipoteseArt85 modificaBase : Bool) : Bool :=
  apos15Set && semLiquidacao && (!hipoteseArt85 || modificaBase)

/-- Source: DL 45103/1963 [anexo] art. 136 § 3.º (vigor 1976-07-05). Start of the periods: 2 October after a determination made up to 15 September (art. 85 § único), otherwise the day after the notification. -/
def inicioPrazoReclamacao (determinacao notificacao : Date) : Date :=
  if determinacao ≤ ⟨determinacao.y, 9, 15⟩ then ⟨determinacao.y, 10, 2⟩ else notificacao.addDays 1

/-- Source: DL 45103/1963 [anexo] art. 136 § 4.º (vigor 1976-07-05). Extraordinary complaint: one year counted from the start of § 3.º (the alternative start of art. 87 of the CPCI is not available here). -/
def fimReclamacaoExtraordinaria (inicio : Date) : Date := addAnos inicio 1

/-! ## Art. 138 -/

/-- Source: DL 45103/1963 [anexo] art. 138 (vigor 1976-07-05). A decision of the DGCI under the listed articles that diverges from the taxpayer's view is notified with its grounds. -/
def deveNotificarDecisao (decisaoDosArtigosListados divergeDoContribuinte : Bool) : Bool :=
  decisaoDosArtigosListados && divergeDoContribuinte

/-- Source: DL 45103/1963 [anexo] art. 138 § 1.º (vigor 1976-07-05). Last day of the hierarchical appeal to the Minister of Finance, 8 days from the notification. -/
def fimRecursoHierarquico (notificacao : Date) : Date := notificacao.addDays 8

/-- Source: DL 45103/1963 [anexo] art. 138 § 2.º (vigor 1976-07-05). Last day of the opinion of the national body representing the taxpayer, 10 days after it is given the file. -/
def fimParecerOrganismo (vista : Date) : Date := vista.addDays 10

/-- Source: DL 45103/1963 [anexo] art. 138 § 3.º (vigor 1976-07-05). There is no appeal from the Minister's decision. -/
def cabeRecursoDoDespacho : Bool := false

/-- Source: DL 45103/1963 [anexo] art. 138 § 4.º (vigor 1976-07-05). The surcharge on the principal colecta fixed on a totally rejected appeal: never above 5%, and none otherwise. -/
def agravamentoValido (colecta agravamento : Escudos) (totalmenteDesatendido : Bool) : Bool :=
  decide (0 ≤ agravamento) && decide (agravamento * 100 ≤ 5 * colecta) && (totalmenteDesatendido || decide (agravamento = 0))

/-! ## Art. 139 -/

/-- Source: DL 45103/1963 [anexo] art. 139 (vigor 1975-08-06). Start of the five years: the opening of the cofres, or the payment if there is one (reading). -/
def inicioCincoAnosAnulacao (aberturaCofres : Date) (pagamento : Option Date) : Date :=
  match pagamento with
  | some p => if aberturaCofres < p then p else aberturaCofres
  | none => aberturaCofres

/-- Source: DL 45103/1963 [anexo] art. 139 and § 1.º, § 2.º (vigor 1975-08-06). Ex officio annulment: the liquidation exceeded what was due for a reason imputable to the services (corpo), or the exam of the books, the group B method of art. 114 § 2.º or the revision of art. 79 show less is due (§ 1.º); within five years; not if the amount is below 100$00. -/
def anulacaoOficiosa (motivoImputavelAosServicos constatacaoDoPar1 : Bool) (inicio hoje : Date)
    (quantitativo : Escudos) : Bool :=
  (motivoImputavelAosServicos || constatacaoDoPar1) && !decorreramAnos inicio hoje 5 && decide (100 ≤ quantitativo)

/-- Art. 95 and art. 139 § 2.º use the same threshold: 100$00 is liquidated and annulled, 99$00 is neither. -/
theorem limiar_100_igual_em_95_e_139 (q : Escudos) (inicio hoje : Date) (h : decorreramAnos inicio hoje 5 = false) :
    anulacaoOficiosa true false inicio hoje q = liquidacaoEfectuada q := by
  simp [anulacaoOficiosa, liquidacaoEfectuada, h]

/-! ## Art. 140 -/

/-- Source: DL 45103/1963 [anexo] art. 140 § 1.º (vigor 1976-07-05). Interest for the taxpayer: the contribution is paid and the Fazenda is convinced of an error of fact imputable to the services. -/
def temDireitoAJuros (contribuicaoPaga erroDeFactoImputavel : Bool) : Bool := contribuicaoPaga && erroDeFactoImputavel

/-- Source: DL 45103/1963 [anexo] art. 140 § 1.º, § 2.º (vigor 1976-07-05). Interest at 12% a year, day by day from payment until the title is processed (`dias`), on `montante`; `baseAno` is the day count (365 or 360), which the article does not give. -/
def juros (montante : Escudos) (dias : Nat) (baseAno : Nat) : Escudos :=
  montante * 12 * dias / (100 * baseAno)

/-- Source: DL 45103/1963 [anexo] art. 140 corpo and § 2.º (vigor 1976-07-05). The title of annulment is the annulled amount plus the interest. -/
def tituloDeAnulacao (anulado : Escudos) (dias baseAno : Nat) (comJuros : Bool) : Escudos :=
  if comJuros then anulado + juros anulado dias baseAno else anulado

/-- Interest never decreases with the number of days (non-negative amounts). -/
theorem juros_monotono (m : Escudos) (d1 d2 b : Nat) (hm : 0 ≤ m) (h : d1 ≤ d2) : juros m d1 b ≤ juros m d2 b := by
  unfold juros
  by_cases hb : b = 0
  · subst hb; simp
  · apply Int.ediv_le_ediv
    · have : 0 < b := Nat.pos_of_ne_zero hb
      omega
    · have : (d1 : Int) ≤ d2 := by exact_mod_cast h
      have := Int.mul_le_mul_of_nonneg_left this (by omega : 0 ≤ m * 12)
      simpa [Int.mul_assoc] using this

/-! ## Art. 142 -/

/-- Source: DL 45103/1963 [anexo] art. 142 a), b), c) (vigor 1976-07-05). Ordinary frame of the multa for missing, omitted or inexact declarations. -/
def molduraBase : Grupo → Moldura
  | .A => ⟨1000, 100000⟩
  | .B => ⟨300, 30000⟩
  | .C => ⟨100, 10000⟩

/-- Source: DL 45103/1963 [anexo] art. 142 (vigor 1976-07-05). Minimum of the multa when there is dolo (2000$00, 500$00, 200$00). -/
def minimoDolo : Grupo → Escudos
  | .A => 2000
  | .B => 500
  | .C => 200

/-- Facts of an infraction under art. 142. -/
structure Infraccao142 where
  grupo : Grupo
  dolo : Bool
  contribuicaoNaoLiquidada : Escudos
  resultouLiquidacaoInferior : Bool
  art111 : Bool
  negligenciaSimples : Bool
  isentoDeContribuicao : Bool

/-- Source: DL 45103/1963 [anexo] art. 142 and § 1.º (vigor 1976-07-05). Frame of the multa. Art. 111 infractions by an exempt taxpayer: 100$00 to 5000$00. With dolo: the double of the contribution not liquidated, between the minimum for the group and 1000000$00, if a lower liquidation resulted; otherwise from that minimum to 150000$00. Art. 111 with simple negligence: half the limits. Otherwise the ordinary frame. -/
def multa142 (i : Infraccao142) : Moldura :=
  if i.art111 && i.isentoDeContribuicao then ⟨100, 5000⟩
  else if i.dolo then
    if i.resultouLiquidacaoInferior then
      let v := max (minimoDolo i.grupo) (min (2 * i.contribuicaoNaoLiquidada) 1000000)
      ⟨v, v⟩
    else ⟨minimoDolo i.grupo, 150000⟩
  else if i.art111 && i.negligenciaSimples then
    ⟨(molduraBase i.grupo).min / 2, (molduraBase i.grupo).max / 2⟩
  else molduraBase i.grupo

/-- Source: DL 45103/1963 [anexo] art. 142 § 2.º (vigor 1976-07-05). Presumed dolo: failure to file the declarations of arts. 45, 55, 60 by taxpayers covered by art. 21, and inexact declarations of cessation; rebuttable. -/
def presumeDolo (faltaDeclaracao45_55_60 abrangidoArt21 declaracaoInexactaDeCessacao presuncaoAfastada : Bool) : Bool :=
  ((faltaDeclaracao45_55_60 && abrangidoArt21) || declaracaoInexactaDeCessacao) && !presuncaoAfastada

/-- Every frame is well formed (minimum at most maximum) when the contribution is not negative. -/
theorem multa142_bem_formada (i : Infraccao142) (h : 0 ≤ i.contribuicaoNaoLiquidada) :
    (multa142 i).min ≤ (multa142 i).max := by
  unfold multa142
  cases i.grupo <;> simp only [molduraBase, minimoDolo, Int.max_def, Int.min_def] <;> (repeat' split) <;> simp <;> omega

/-- The minimum under dolo is above the ordinary minimum, in every group. -/
theorem minimo_dolo_acima_do_ordinario : ∀ g, (molduraBase g).min < minimoDolo g := by
  intro g; cases g <;> decide

/-! ## Arts. 145 and 147 -/

/-- Source: DL 45103/1963 [anexo] art. 145 (vigor 1900-01-01). Group A taxpayers more than 90 days in arrears in the books: multa of 10000$00 to 100000$00. -/
def multa145 (grupo : Grupo) (diasDeAtraso : Nat) : Option Moldura :=
  if grupo = .A ∧ 90 < diasDeAtraso then some ⟨10000, 100000⟩ else none

/-- For a book of art. 133, arrears of 31 to 90 days are forbidden by art. 134 § único and not punished by art. 145. -/
theorem art134_art145_atraso_31_a_90 (g : Grupo) (d : Nat) (h1 : 30 < d) (h2 : d ≤ 90) :
    atrasoPermitido true d = false ∧ multa145 g d = none := by
  refine ⟨?_, ?_⟩
  · simp [atrasoPermitido]; omega
  · simp [multa145]; intro _; omega

/-- Kind of breach of art. 147. -/
inductive Infraccao147
  | recusaOcultacaoOuAlteracao   -- corpo
  | faltaDeArquivo               -- § 2.º, only group A
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 147 and § 2.º (vigor 1976-07-05). Multa for refusing to show, hiding, destroying, falsifying the books or documents: 20000$00 to 500000$00 (group A), 5000$00 to 100000$00 (group B), none under this article for group C. The same for group A failing to archive as art. 134 requires. -/
def multa147 (grupo : Grupo) (i : Infraccao147) : Option Moldura :=
  match i, grupo with
  | _, .A => some ⟨20000, 500000⟩
  | .recusaOcultacaoOuAlteracao, .B => some ⟨5000, 100000⟩
  | _, _ => none

/-- Source: DL 45103/1963 [anexo] art. 147 § 1.º (vigor 1976-07-05). The books are taken as refused when not put at the disposal of the officials as art. 134.º-A requires. -/
def consideraRecusada (postosADisposicaoConformeArt134A : Bool) : Bool := !postosADisposicaoConformeArt134A

/-- Source: DL 45103/1963 [anexo] art. 147 § 3.º (vigor 1976-07-05). Last day for the court to inform the Ministério Público, 8 days after the decision is final. -/
def fimParticipacaoMinisterioPublico (transito : Date) : Date := transito.addDays 8

/-! ## Arts. 153, 155, 159 -/

/-- Source: DL 45103/1963 [anexo] art. 153 (vigor 1900-01-01). A transgression proceeding can be started only within five years of the infraction. -/
def podeInstaurarProcesso (infraccao hoje : Date) : Bool := !decorreramAnos infraccao hoje 5

/-- Source: DL 45103/1963 [anexo] art. 153 § único (vigor 1900-01-01). A proceeding stopped for five years is extinct (`paradoDesde` is when it stopped). -/
def processoExtinto (paradoDesde hoje : Date) : Bool := decorreramAnos paradoDesde hoje 5

/-- Source: DL 45103/1963 [anexo] art. 155 (vigor 1900-01-01). The duty to pay a multa lapses ten years after the conviction became final. -/
def multaPrescrita (transito hoje : Date) : Bool := decorreramAnos transito hoje 10

/-- Source: DL 45103/1963 [anexo] art. 159 (vigor 1900-01-01). Publicity of the conviction: dolo and concealed income above 100000$00. -/
def haPublicidadeDaCondenacao (dolo : Bool) (rendimentoOcultado : Escudos) : Bool :=
  dolo && decide (100000 < rendimentoOcultado)

/-- Source: DL 45103/1963 [anexo] art. 159 (vigor 1900-01-01). Last day to publish the extract, 8 days after the conviction became final. -/
def fimPublicacaoCondenacao (transito : Date) : Date := transito.addDays 8

end Law.Acts.DL_45103_1963.P003
