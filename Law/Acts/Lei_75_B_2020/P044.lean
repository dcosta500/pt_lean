import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 75-B/2020 (Orçamento do Estado para 2021), batch 044: arts. 78 to 144

## Articles formalized
art. 78 (fishers' service time: old 3-days-per-landing rule capped at 30/month, new registration-period rule, most
favourable criterion on recalculation, 90-day legislative deadline), 80 (transfers to the autonomous regions, compared
with Lei 2/2020 art. 76), 81 (regional borrowing ban and its exceptions, compared with Lei 2/2020 art. 77), 100 (60 %
ceiling for Santa Rita), 101 (dispensation of prior audit for hurricane Lorenzo contracts, 30-day sending), 104 (local
participation in State taxes, previous-year guarantee), 105 (variable IRS share in duodécimos by the 15th), 106 (FAM
extraordinary loan: 5 % revenue fall, cap, 10-year maturity), 110 (decentralisation-debt loans), 111 (available funds,
85 % cap, exclusion from Lei 8/2012), 112 (10 % arrears reduction and retention), 113 (debt-limit exception for
concession judgments and buy-outs), 122 (Polis succession, 6 000 000 € allocation), 124 (property-sale budget cap for
2022), 125 (housing-loan exception), 128 (20 % deduction cap), 129 (debt-regularisation agreements: 25 years, 30 %
interest reduction within 180 days, minimum early amortisation), 132 (SNC-AP dispensations and 2020 accounts deadline),
134 (dam-concession fund revenue, 90-day decree-law deadline), 139 (emergency line doubled by 2021-01-31), 141 (125 %
resource threshold for subsequent social unemployment benefit), 142 (full pay up to 3 × RMMG; MPME co-payment), 144
(COVID transfers to social security by the 10th).
Triaged: art. 131 (legislative authorisation limited by its own n.º 5 to the 2021 budget year).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Values from other acts (Lei 73/2013 debt limits, art. 39 retention
  ceiling, art. 51 n.º 3 maturity, the DL 220/2006 resource referential, RMMG, regional PIB) are inputs.
  The one exception is the 20 % of Lei 73/2013 art. 52 n.º 3 b), read from the DB in its text with vigor 2024-01-01
  (the only version in the DB); it is used only as the default against which art. 100 widens.
* Lei 75-B/2020 enters into force on 2021-01-01 (art. 445). "Até 90 dias após" / "no prazo máximo de 180 dias a contar"
  are counted as calendar days from that date with `Date.addDays` (2021-04-01 and 2021-06-30).
* Art. 78 n.º 5: the most favourable criterion (max of old and new count) applies to pensions already granted and to
  pending processes; new processes use n.º 3 only. In February a fully registered fisher gets 28/29 days under n.º 3
  but could get 30 under the old rule (`fevereiro_regra_antiga_mais_favoravel`): this is why n.º 5 matters; no finding.
* Art. 80/81 vs Lei 2/2020 arts. 76/77 (read in this session): all four 2021 transfers are higher
  (`transferencias_2021_superiores`); the COVID borrowing ceiling falls from 10 % of 2018 PIB to 2,5 % of the last
  published PIB (`covid2021_mais_restritivo`), and the 2021 50 % debt test excludes the 2020 COVID debt.
* Art. 101 n.º 1: the period "entre as referidas datas e 9 de novembro de 2021" is read as attached to the Flores
  supply actions only (`dispensa101`); the alternative attaching it also to recovery works is `dispensa101Ampla`;
  `leituras101_diferem`. The 30 days for sending to the Tribunal de Contas run from the contract
  date: consecutive days, and an end on a Sunday or holiday passes to the next working day (Código
  Civil, art. 279 e), `passaFim`). The other reading: the judicial holidays also count as holidays,
  because the file goes to a court.
* Art. 105: 489 407 693 € is not divisible by 12 in cents; `duodecimo105` floors and the statute does not say where the
  remainder goes.
* Art. 106: the "média aritmética simples das cobranças ... em período homólogo, nos últimos 24 meses" is the mean of
  the two homologous periods (inputs already net of n.º 2 deductions); fall ≥ 5 % compared without rounding.
* Art. 110 n.º 2: "redução do valor atualizado ... superior à variação do serviço da dívida" is read literally
  (reduction = old PV − new PV); when n.º 1 b) fails that reduction is ≤ 0, so the exception needs the debt service to
  fall by more than the PV rises (`excecao110_exige_queda_servico`). N.º 4 refers to "n.º 2" for the PV computation,
  which in substance lives in n.º 1 b): a cross-reference slip with no effect.
* Art. 110 n.º 3: the part of the new loan that pays the early-repayment penalty is out of the
  total-debt test of n.º 1 a), when the present value of the charges falls; otherwise the
  authorisation would have no effect. The strict reading counts it (`penalizacao := 0`). With a
  present value that does not fall, the amount counts like any other; n.º 3 may also be read as
  then barring it, which is not modelled.
* Art. 111 n.º 7 restricts only the n.º 6 exclusion; an autarquia already excluded in 2020 keeps the exclusion under
  n.º 5 even if its arrears grew (`exclusao111_n5_ignora_n7`). Read as the deliberate continuity of n.º 5, not a finding.
* Art. 112 n.º 3: "diferencial entre o objetivo ... e o montante registado, acrescido do aumento verificado" read
  literally (`emFalta112`, increase counted again) or with the increase counted once (`emFalta112Simples`);
  they differ exactly when arrears rose (`leituras112_diferem`). Retention is capped by the art. 39 ceiling (input),
  which art. 128 puts at 20 % of the transfer base. The text is identical to Lei 2/2020 art. 108 with dates moved a year.
  Nothing is retained from a municipality in an adjustment programme (n.º 2) or that met n.º 1.
* Art. 124: same reading as earlier batches: the 36-month average is compared as an annual figure (sum/3). Identical
  to Lei 2/2020 art. 121 apart from the year (2022 instead of 2021). The other reading: the average
  is monthly, the sum of the 36 months divided by 36.
* Art. 129 n.º 13: the 180 days are read as the window for the 30 % interest benefit; agreements remain possible in
  2021 under n.º 1 without the benefit. This is a choice. The other reading: after the 180 days no
  agreement may be concluded, although n.º 1 says «Em 2021».
* Art. 142 n.º 1: "pagamento integral ... até a um valor igual ao triplo da RMMG" = min(normal pay, 3 × RMMG).
* Arts. 105 n.º 2 (the 15th), 144 n.º 2 (the 10th), 134 n.º 5 (the decree-law) and 139 (31 January
  2021, a Sunday): a last day on a Sunday or a holiday passes to the next working day (Código Civil,
  art. 279 e), `passaFim`). So do the ends of arts. 78 n.º 2, 129 n.º 13 and 132 n.º 2, which fall
  on working days, as does that of art. 80 n.º 4. The 25 April 2024 of arts. 81 n.º 2 c) and
  125 n.º 2, a holiday, does not pass: it is read as the limit of the investment financed, not as
  the last day of an act.
* Art. 113: n.º 5 extends n.os 1 to 4 («os números anteriores») to the agreements. The term of
  n.º 6 is for the «empréstimo previsto no n.º 1», and is applied to them too, as their loan is
  contracted under n.º 1. The other reading: n.º 6 comes after n.º 5, and does not reach them.
  The loan of n.º 8 has neither those conditions nor the 35 years.

## Findings
* Art. 105 n.º 1 b): the reference has no destination. The IVA share to transfer is that «nos
  termos da alínea d) do n.º 1 do artigo 71.º», but art. 71 of this law is on «Estudos, pareceres,
  projetos e serviços de consultoria», and its n.º 1 has no alíneas. The IVA share is in art. 104
  n.º 1 d): «Uma participação de 7,5 % na receita do imposto sobre o valor acrescentado (IVA)»
  (`participacaoIVA104`). The same rule in Lei 12/2022 art. 79 n.º 1 b) says «do artigo anterior».
  No theorem: it is a wrong cross-reference.

## Left out
Art. 78 n.º 1 (creation of the regime); art. 104 n.os 2, 3, 5 (transfer channel, FSM earmarking, map 13); art. 110
n.º 5 (no impediment from recovery mechanisms); art. 113 n.º 4 (financial liability equivalence); art. 122 n.os 1, 2,
5-7 (transfer of balances, protocols, procedural succession); art. 125 n.º 1 (guarantees); art. 129 n.os 3-6, 8-12
(payment channels, set-off, displaced provisions, despacho); art. 134 n.os 1, 3, 4; art. 142 n.os 2, 4 (mandates to the
Government); art. 144 n.º 3 (reporting).
-/

namespace Law.Acts.Lei_75_B_2020.P044

open Law
open Law.Prazos (passaFim)

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-- Source: Lei 75-B/2020 [decreto] art. 445 (vigor 1900-01-01). Entry into force of the 2021 Budget law. -/
def entradaEmVigor : Date := ⟨2021, 1, 1⟩

/-! ## Art. 78 — fishers' service time -/

/-- Source: Lei 75-B/2020 [decreto] art. 78 n.º 4 (vigor 1900-01-01). Replaced ISS rule (Orientação Interna of
2018-01-25): three working days per landing in lota, at most 30 days per month. -/
def diasMesRegraAntiga (descargas : Nat) : Nat := min (3 * descargas) 30

/-- Source: Lei 75-B/2020 [decreto] art. 78 n.º 4 (vigor 1900-01-01). Old-rule total over a list of months. -/
def diasRegraAntiga (descargasPorMes : List Nat) : Nat :=
  (descargasPorMes.map diasMesRegraAntiga).foldl (· + ·) 0

/-- Source: Lei 75-B/2020 [decreto] art. 78 n.º 3, n.º 5 (vigor 1900-01-01). Service time for access to retirement:
the whole registration period as maritime (days, from the cédula / SNEM); for pensions already granted and pending
processes, the more favourable of the new count and the old landing-based count. -/
def tempoServico78 (diasInscricao : Nat) (descargasPorMes : List Nat) (pensaoAtribuidaOuPendente : Bool) : Nat :=
  if pensaoAtribuidaOuPendente then max diasInscricao (diasRegraAntiga descargasPorMes) else diasInscricao

/-- Source: Lei 75-B/2020 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Deadline for the Government's legislation:
90 days after entry into force. -/
def prazoLegislar78 : Date := passaFim (entradaEmVigor.addDays 90)

example : prazoLegislar78 = ⟨2021, 4, 1⟩ := by decide +kernel

theorem regraAntiga_max30 (d : Nat) : diasMesRegraAntiga d ≤ 30 := by
  unfold diasMesRegraAntiga; omega

/-- A fully registered February (28 days) yields fewer days than 10 landings did under the old rule. -/
theorem fevereiro_regra_antiga_mais_favoravel :
    tempoServico78 28 [10] false = 28 ∧ tempoServico78 28 [10] true = 30 := by decide

theorem recalculo78_nunca_pior (i : Nat) (ds : List Nat) :
    i ≤ tempoServico78 i ds true ∧ diasRegraAntiga ds ≤ tempoServico78 i ds true := by
  simp only [tempoServico78, if_true]; exact ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩

/-! ## Art. 80 — transfers to the autonomous regions -/

/-- Transfers under arts. 48 and 49 of the Lei das Finanças das Regiões Autónomas. -/
structure Transferencias where
  acores48 : Cents
  madeira48 : Cents
  acores49 : Cents
  madeira49 : Cents
  deriving Repr, DecidableEq

def Transferencias.total (t : Transferencias) : Cents := t.acores48 + t.madeira48 + t.acores49 + t.madeira49

/-- Source: Lei 75-B/2020 [decreto] art. 80 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). 2021 amounts, including all
adjustments due up to the end of 2021. -/
def transferencias2021 : Transferencias :=
  ⟨eur 194720163, eur 185808250, eur 107096090, eur 46452062⟩

/-- Source: Lei 2/2020 [decreto] art. 76 n.º 1, n.º 2 (vigor 1900-01-01). 2020 amounts, for comparison. -/
def transferencias2020 : Transferencias :=
  ⟨eur 189593557, eur 182645296, eur 104276456, eur 45661324⟩

/-- Source: Lei 75-B/2020 [decreto] art. 80 n.º 4 (vigor 1900-01-01). An amount may be altered only by a regional-PIB
(SEC 2010) update made by the end of 2021. -/
def verbaEfetiva80 (base ajuste : Cents) (atualizacaoPIB : Bool) (dataAtualizacao : Date) : Cents :=
  if atualizacaoPIB && decide (dataAtualizacao ≤ ⟨2021, 12, 31⟩) then base + ajuste else base

theorem transferencias_2021_superiores :
    transferencias2020.acores48 < transferencias2021.acores48 ∧
    transferencias2020.madeira48 < transferencias2021.madeira48 ∧
    transferencias2020.acores49 < transferencias2021.acores49 ∧
    transferencias2020.madeira49 < transferencias2021.madeira49 ∧
    transferencias2021.total - transferencias2020.total = eur 11899932 := by decide

/-! ## Art. 81 — regional borrowing -/

inductive Regiao where
  | acores | madeira
  deriving DecidableEq, Repr

/-- Exceptions of n.º 2 a)-d). -/
inductive Excecao81 where
  | feei
  | subvencoesReembolsaveis
  | habitacao (realizacao : Date)
  | lorenzo
  deriving DecidableEq, Repr

/-- Purpose of a new regional loan. -/
inductive Finalidade81 where
  | n2 (e : Excecao81)
  | consolidacao
  | hospitalMadeira
  | covid
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 81 n.º 2 (vigor 1900-01-01). The n.º 2 exceptions apply only while total debt,
excluding the 2020 COVID debt (Lei 2/2020 art. 77 n.º 5), does not exceed 50 % of the region's last published PIB;
housing loans only for investment to be carried out by 2024-04-25. -/
def excecaoN2_81 (e : Excecao81) (dividaTotalSemCovid2020 pib : Cents) : Bool :=
  (match e with
   | .habitacao d => decide (d ≤ ⟨2024, 4, 25⟩)
   | _ => true) && decide (2 * dividaTotalSemCovid2020 ≤ pib)

/-- Source: Lei 75-B/2020 [decreto] art. 81 n.º 5 (vigor 1900-01-01). COVID loans of the year up to 2,5 % of the last
published PIB. -/
def covidPermitido2021 (covidAcumulado pib : Cents) : Bool := decide (1000 * covidAcumulado ≤ 25 * pib)

/-- Source: Lei 2/2020 [decreto] art. 77 n.º 5 (vigor 2020-07-25). 2020 COVID loans up to 10 % of the 2018 PIB. -/
def covidPermitido2020 (covidAcumulado pib2018 : Cents) : Bool := decide (10 * covidAcumulado ≤ pib2018)

/-- Source: Lei 75-B/2020 [decreto] art. 81 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Whether a region may
contract a new loan. `aumentoEndLiquido` is the increase in net debt it causes; cumulative amounts include this loan. -/
def emprestimoPermitido81 (r : Regiao) (f : Finalidade81) (aumentoEndLiquido acumuladoFinalidade
    dividaTotalSemCovid2020 pib : Cents) (autorizacaoFinancas : Bool) : Bool :=
  decide (aumentoEndLiquido ≤ 0) ||
  match f with
  | .n2 e => excecaoN2_81 e dividaTotalSemCovid2020 pib
  | .consolidacao => autorizacaoFinancas && decide (acumuladoFinalidade ≤ eur 75000000)
  | .hospitalMadeira => r == .madeira && decide (acumuladoFinalidade ≤ eur 158700000)
  | .covid => covidPermitido2021 acumuladoFinalidade pib
  | .outra => false

/-- With the same PIB figure, every COVID amount allowed in 2021 was allowed in 2020, but not conversely. -/
theorem covid2021_mais_restritivo (x p : Int) (hp : 0 ≤ p) :
    covidPermitido2021 x p = true → covidPermitido2020 x p = true := by
  simp only [covidPermitido2021, covidPermitido2020, decide_eq_true_eq, Cents]; intro h; omega

example : covidPermitido2020 (eur 5) (eur 100) = true ∧ covidPermitido2021 (eur 5) (eur 100) = false := by decide

/-- The Madeira hospital route is unavailable to the Azores, whatever the amount. -/
theorem hospital81_so_madeira (a acc d p : Int) (aut : Bool) (h : 0 < a) :
    emprestimoPermitido81 .acores .hospitalMadeira a acc d p aut = false := by
  have h' : ¬ a ≤ 0 := by omega
  simp [emprestimoPermitido81, h']

/-! ## Art. 100 — Santa Rita -/

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). A compliant municipality may increase debt by
20 % of the available margin per year (only version in the DB). -/
def pctAumentoMargem52 : Rate := 20000

/-- Source: Lei 75-B/2020 [decreto] art. 100 (vigor 1900-01-01). In 2021 the art. 52 n.º 3 b) percentage may be widened
up to 60 % for acquiring rural plots to legalise the bairro americano de Santa Rita, with joint ministerial opinion. -/
def pctMaximo100 (ano : Nat) (aquisicaoSantaRita parecerConjunto : Bool) (pctBase : Rate) : Rate :=
  if ano = 2021 && aquisicaoSantaRita && parecerConjunto then max pctBase 60000 else pctBase

/-! ## Art. 101 — hurricane Lorenzo contracts -/

inductive TipoContrato101 where
  | empreitada | bensMoveis | servicos | outro
  deriving DecidableEq, Repr

inductive Objeto101 where
  | recuperacaoLorenzo
  | abastecimentoFlores
  | fretamentoNavio (ajusteDiretoUrgencia : Bool)
  | outro
  deriving DecidableEq, Repr

def periodo101 (d : Date) : Bool := decide (⟨2019, 10, 1⟩ ≤ d) && decide (d ≤ ⟨2021, 11, 9⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 101 n.º 1, n.º 2 (vigor 1900-01-01). Contracts dispensed from prior audit
whatever their price; the period 2019-10-01 to 2021-11-09 read as attached to the Flores supply actions. -/
def dispensa101 (t : TipoContrato101) (o : Objeto101) (d : Date) : Bool :=
  match o with
  | .fretamentoNavio u => u
  | .recuperacaoLorenzo => t != .outro
  | .abastecimentoFlores => t != .outro && periodo101 d
  | .outro => false

/-- Source: Lei 75-B/2020 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Alternative reading: the period also bounds the
recovery works. -/
def dispensa101Ampla (t : TipoContrato101) (o : Objeto101) (d : Date) : Bool :=
  match o with
  | .recuperacaoLorenzo => t != .outro && periodo101 d
  | _ => dispensa101 t o d

/-- Source: Lei 75-B/2020 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Dispensed contracts are sent to the Tribunal de
Contas within 30 days (from the contract date). -/
def prazoEnvio101 (dataContrato : Date) : Date := passaFim (dataContrato.addDays 30)

/-- The 30th day, 4 April 2021, is Easter Sunday. -/
example : prazoEnvio101 ⟨2021, 3, 5⟩ = ⟨2021, 4, 5⟩ := by decide +kernel

theorem leituras101_diferem :
    dispensa101 .empreitada .recuperacaoLorenzo ⟨2022, 1, 10⟩ = true ∧
    dispensa101Ampla .empreitada .recuperacaoLorenzo ⟨2022, 1, 10⟩ = false := by decide

/-! ## Arts. 104, 105 — participation in State taxes -/

/-- Source: Lei 75-B/2020 [decreto] art. 104 n.º 1 a), b), c), d), n.º 4 (vigor 1900-01-01). FEF, FSM, 5 % IRS share,
7,5 % IVA share and the general grant to parishes. -/
def fef104 : Cents := eur 2329279924
def fsm104 : Cents := eur 163325967
def participacaoIRS104 : Cents := eur 572898656
def taxaIRS104 : Rate := 5000
def participacaoIVA104 : Cents := eur 59491939
def taxaIVA104 : Rate := 7500
def subvencaoFreguesias104 : Cents := eur 237458287

/-- Source: Lei 75-B/2020 [decreto] art. 104 n.º 6, n.º 7 (vigor 1900-01-01). In 2021 each municipality receives at least
its 2020 amount (map 19 of 2020); the top-up is deducted from the art. 35 n.º 3 b) allocation. -/
def participacaoGarantida104 (calculada anoAnterior : Cents) : Cents := max calculada anoAnterior

def complemento104 (calculada anoAnterior : Cents) : Cents := max 0 (anoAnterior - calculada)

theorem garantia104 (c a : Int) :
    a ≤ participacaoGarantida104 c a ∧ participacaoGarantida104 c a = c + complemento104 c a := by
  simp only [participacaoGarantida104, complemento104, Cents]; omega

/-- Source: Lei 75-B/2020 [decreto] art. 105 n.º 1 a), n.º 2 (vigor 1900-01-01). Variable IRS share, transferred in
duodécimos by the 15th of each month. -/
def participacaoVariavelIRS105 : Cents := eur 489407693

def duodecimo105 (total : Cents) : Cents := total / 12

def prazoDuodecimo105 (mes : Nat) : Date := passaFim ⟨2021, mes, 15⟩

/-- 15 August 2021 is a Sunday. -/
example : prazoDuodecimo105 8 = ⟨2021, 8, 16⟩ := by decide +kernel

/-- The variable share fits within the 5 % IRS participation of art. 104 n.º 1 c); twelve floored duodécimos leave a
remainder of 8 cents. -/
theorem variavel105_dentro_participacao :
    participacaoVariavelIRS105 < participacaoIRS104 ∧
    participacaoVariavelIRS105 - 12 * duodecimo105 participacaoVariavelIRS105 = 8 := by decide

/-! ## Art. 106 — FAM extraordinary loan -/

/-- 2021 FAM loan for current expenditure: debt limit met on 2020-12-31, current revenue (net of
earmarked and decentralisation revenue) fell by at least 5 % against the mean of the two homologous
periods (with no earlier revenue there is no fall), loan ≤ the fall, maturity ≤ 10 years, despacho.

Source: Lei 75-B/2020 [decreto] art. 106 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). -/
def emprestimoFAM106 (cumpreLimite31Dez2020 : Bool) (receita homologa1 homologa2 montante : Cents)
    (maturidadeAnos : Nat) (despacho : Bool) : Bool :=
  let soma := homologa1 + homologa2
  let quedaX2 := soma - 2 * receita        -- twice the fall against the mean
  cumpreLimite31Dez2020 && decide (0 < soma) && decide (20 * quedaX2 ≥ soma) &&
  decide (2 * montante ≤ quedaX2) && decide (maturidadeAnos ≤ 10) && despacho

example : emprestimoFAM106 true (eur 95) (eur 100) (eur 100) (eur 5) 10 true = true := by decide
example : emprestimoFAM106 true (eur 96) (eur 100) (eur 100) (eur 4) 10 true = false := by decide

/-! ## Art. 110 — decentralisation-debt loans -/

/-- New loan to pay decentralisation debt: term ≤ 20 years, total debt not increased; when
refinancing, PV of new charges (penalty included) < PV of the old, unless the PV reduction exceeds
the variation in debt service (n.º 2). `penalizacao` is the part of the loan that pays the
early-repayment penalty (n.º 3): out of the total-debt test when the PV falls.

Source: Lei 75-B/2020 [decreto] art. 110 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). -/
def emprestimo110 (prazoAnos : Nat) (dividaAntes dividaDepois penalizacao : Cents)
    (refinancia : Bool) (pvNovo pvAntigo variacaoServicoDivida : Cents) : Bool :=
  let descontada := if refinancia && decide (pvNovo < pvAntigo) then penalizacao else 0
  decide (prazoAnos ≤ 20) && decide (dividaDepois - descontada ≤ dividaAntes) &&
  (!refinancia || decide (pvNovo < pvAntigo) || decide (pvAntigo - pvNovo > variacaoServicoDivida))

/-- A debt of 100 000 € repaid with a loan of 102 000 €, 2 000 € of them for the penalty, with a
present value down from 120 to 110. In the strict reading the loan is refused. -/
example : [eur 2000, 0].map (fun p =>
    emprestimo110 20 (eur 100000) (eur 102000) p true 110 120 0) = [true, false] := by
  decide

theorem excecao110_exige_queda_servico (p : Nat) (antes depois pen pn pa v : Int) (hb : pa ≤ pn)
    (h : emprestimo110 p antes depois pen true pn pa v = true) : v < 0 := by
  simp only [emprestimo110, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, Bool.not_true,
    Bool.false_eq_true, false_or, Cents] at h
  have h2 := h.2
  omega

/-! ## Art. 111 — available funds -/

/-- Source: Lei 75-B/2020 [decreto] art. 111 n.º 2 (vigor 1900-01-01). For entities with arrears on 2020-12-31 the
forecast own revenue for the next six months is capped at 85 % of the mean homologous revenue of the last two years
(net of one-off revenue). -/
def previsaoAdmissivel111 (comAtrasos : Bool) (previsao ano1 ano2 : Cents) : Bool :=
  !comAtrasos || decide (200 * previsao ≤ 85 * (ano1 + ano2))

/-- Source: Lei 75-B/2020 [decreto] art. 111 n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). Exclusion from Lei 8/2012 and
DL 127/2012 in 2021. -/
def excluida111 (excluida2020 cumpreLimites31Dez2020 cumpreReporte aumentouAtrasos90 : Bool) : Bool :=
  (excluida2020 && cumpreLimites31Dez2020) ||
  (cumpreReporte && cumpreLimites31Dez2020 && !aumentouAtrasos90)

theorem exclusao111_n5_ignora_n7 :
    excluida111 true true false true = true ∧ excluida111 false true true true = false := by decide

/-! ## Arts. 112, 128 — arrears reduction and deductions -/

/-- Source: Lei 75-B/2020 [decreto] art. 112 n.º 1, n.º 2 (vigor 1900-01-01). Target: arrears > 90 days at end of 2021
must fall by at least 10 % of the September 2020 figure, on top of the PAEL reduction; municipalities in a Lei 53/2014
adjustment programme are exempt. -/
def objetivo112 (atrasosSet2020 reducaoPAEL : Cents) : Int := 10 * (atrasosSet2020 - reducaoPAEL) - atrasosSet2020

def cumpre112 (programaAjustamento : Bool) (atrasosSet2020 reducaoPAEL atrasosFim : Cents) : Bool :=
  programaAjustamento || decide (10 * atrasosFim ≤ objetivo112 atrasosSet2020 reducaoPAEL)

/-- Source: Lei 75-B/2020 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Amount in default (×10, to keep the 10 % exact):
gap to the target plus the increase verified (literal reading). -/
def emFalta112 (atrasosSet2020 reducaoPAEL atrasosFim : Cents) : Int :=
  max 0 (10 * atrasosFim - objetivo112 atrasosSet2020 reducaoPAEL) + 10 * max 0 (atrasosFim - atrasosSet2020)

/-- Source: Lei 75-B/2020 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Reading with the increase counted once. -/
def emFalta112Simples (atrasosSet2020 reducaoPAEL atrasosFim : Cents) : Int :=
  max 0 (10 * atrasosFim - objetivo112 atrasosSet2020 reducaoPAEL)

/-- Source: Lei 75-B/2020 [decreto] art. 128 (vigor 1900-01-01). Art. 39 deductions fall on transfers other than the
FSM (variable IRS and IVA shares included), up to 20 % of their total. -/
def deducaoMaxima128 (transferenciasSemFSM : Cents) : Cents := transferenciasSemFSM / 5

/-- Retention (in cents) capped by the art. 39 ceiling as set by art. 128. Nothing when n.º 1 is met
or does not apply (n.º 2).

Source: Lei 75-B/2020 [decreto] art. 112 n.º 2, n.º 3, art. 128 (vigor 1900-01-01). -/
def retencao112 (programaAjustamento : Bool)
    (atrasosSet2020 reducaoPAEL atrasosFim transferenciasSemFSM : Cents) : Cents :=
  if cumpre112 programaAjustamento atrasosSet2020 reducaoPAEL atrasosFim then 0
  else min (deducaoMaxima128 transferenciasSemFSM)
    (emFalta112 atrasosSet2020 reducaoPAEL atrasosFim / 10)

/-- 1 000 € in arrears in September 2020 and at the end of 2021, transfers of 10 000 €: nothing is
retained from a municipality in an adjustment programme, and 100 € from another. -/
example : [true, false].map (retencao112 · (eur 1000) 0 (eur 1000) (eur 10000)) =
    [0, eur 100] := by
  decide

theorem leituras112_diferem (b r f : Int) :
    emFalta112 b r f ≠ emFalta112Simples b r f ↔ b < f := by
  unfold emFalta112 emFalta112Simples
  constructor
  · intro h; omega
  · intro h; omega

theorem retencao112_limitada (p : Bool) (b r f t : Int) (ht : 0 ≤ t) :
    0 ≤ retencao112 p b r f t ∧ 5 * retencao112 p b r f t ≤ t := by
  have h0 : 0 ≤ emFalta112 b r f := by
    simp only [emFalta112, Cents]; omega
  simp only [retencao112, deducaoMaxima128, Cents] at *
  split <;> omega

/-! ## Art. 113 — concession judgments and buy-outs -/

inductive Finalidade113 where
  | decisaoTransitada
  | resgateExtintivo (parecerFinancas : Bool)
  | acordo (constituicao : Date) (refletidoConta2020 : Bool)
  | participacaoPrivada (operacaoFinanceira : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 113 n.º 1, n.º 5, n.º 8 (vigor 1900-01-01). Purposes that let a loan exceed
the art. 52 n.º 1 debt limit. -/
def finalidadeAdmitida113 : Finalidade113 → Bool
  | .decisaoTransitada => true
  | .resgateExtintivo p => p
  | .acordo d c => decide (d < ⟨2020, 12, 31⟩) && c
  | .participacaoPrivada o => o
  | .outra => false

/-- Source: Lei 75-B/2020 [decreto] art. 113 n.º 1, n.º 5 (vigor 1900-01-01). The loan is one of n.º
1 or of an agreement of n.º 5, to which the conditions of n.º 2 and n.º 6 apply. -/
def sujeitoCondicoes113 : Finalidade113 → Bool
  | .participacaoPrivada _ => false
  | _ => true

/-- Source: Lei 75-B/2020 [decreto] art. 113 n.º 2, n.º 6, n.º 8 (vigor 1900-01-01). Contract
conditions, except for the loan of n.º 8: PV of charges ≤ the payments due; margin at contraction ≥
margin at the start of 2021; maturity within art. 51 n.º 3 (input) or, in exceptional and reasoned
cases, up to 35 years. -/
def contrato113 (f : Finalidade113) (pvEncargos pagamentos margemAtual margemInicio2021 : Cents)
    (maturidade prazoArt51 : Nat) (excecionalFundamentado : Bool) : Bool :=
  finalidadeAdmitida113 f && (!sujeitoCondicoes113 f ||
    (decide (pvEncargos ≤ pagamentos) && decide (margemInicio2021 ≤ margemAtual) &&
      (decide (maturidade ≤ prazoArt51) || (excecionalFundamentado && decide (maturidade ≤ 35)))))

/-- The margin fell from 5 M€ to 4 M€: it bars the loan of n.º 1, and not that of n.º 8. -/
example :
    contrato113 (.participacaoPrivada true) 0 0 (eur 4000000) (eur 5000000) 20 20 false = true ∧
    contrato113 .decisaoTransitada 0 0 (eur 4000000) (eur 5000000) 20 20 false = false := by
  decide

/-- Source: Lei 75-B/2020 [decreto] art. 113 n.º 3 (vigor 1900-01-01). End-2021 margin, excluding the loan, must not be
below the start-of-2021 margin. -/
def obrigacaoFinal113 (margemFimSemEmprestimo margemInicio2021 : Cents) : Bool :=
  decide (margemInicio2021 ≤ margemFimSemEmprestimo)

/-- Source: Lei 75-B/2020 [decreto] art. 113 n.º 7 (vigor 1900-01-01). The art. 52 n.º 3 a) excess-reduction duty
still applies unless the municipality accessed the FAM. -/
def mantemReducaoExcesso113 (acedeuFAM : Bool) : Bool := !acedeuFAM

theorem maturidade113_max_com_condicoes (f : Finalidade113) (pv pg ma mi : Int) (m p : Nat)
    (e : Bool) (hf : sujeitoCondicoes113 f = true) (h : contrato113 f pv pg ma mi m p e = true) :
    m ≤ max p 35 := by
  simp [contrato113, hf] at h
  omega

/-! ## Art. 122 — Polis -/

inductive Operacao122 where
  | requalificacaoUrbana | icnf | docapesca | dgrm | portuaria | outra
  deriving DecidableEq, Repr

inductive Sucessor122 where
  | municipio | icnf | docapesca | dgrm | administracaoPortuaria | apa
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 122 n.º 3 b), n.º 4 (vigor 1900-01-01). Successor of an operation of an
extinct Sociedade Polis Litoral: the entity listed in n.º 4, otherwise APA, I. P. -/
def sucessor122 : Operacao122 → Sucessor122
  | .requalificacaoUrbana => .municipio
  | .icnf => .icnf
  | .docapesca => .docapesca
  | .dgrm => .dgrm
  | .portuaria => .administracaoPortuaria
  | .outra => .apa

/-- Source: Lei 75-B/2020 [decreto] art. 122 n.º 8 (vigor 1900-01-01). Allocation of the Polis capital balance by the
environment minister: with finance authorisation, up to 6 000 000 €. -/
def alocacao122 (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (montante ≤ eur 6000000)

/-! ## Art. 124 — budgeted property sales -/

/-- Source: Lei 75-B/2020 [decreto] art. 124 n.º 1, n.º 2 (vigor 1900-01-01). 2022 budgeted property-sale revenue ≤ the
annual mean of the 36 months before (sum/3), unless a sale contract is already concluded. -/
def orcamentacao124 (orcamentado soma36meses : Cents) (contratoCelebrado : Bool) : Bool :=
  contratoCelebrado || decide (3 * orcamentado ≤ soma36meses)

/-- Source: Lei 75-B/2020 [decreto] art. 124 n.º 3 (vigor 1900-01-01). If the contracted sale does not happen, budgeted
revenue (and expenditure) are reduced by the unrealised amount. -/
def receitaCorrigida124 (orcamentado naoRealizado : Cents) : Cents := orcamentado - naoRealizado

/-! ## Art. 125 — housing loans -/

/-- Source: Lei 75-B/2020 [decreto] art. 125 n.º 2 (vigor 1900-01-01). The debt limit may be exceeded only for loans
exclusively financing urban-lease programmes and DL 37/2018 housing solutions carried out by 2024-04-25. -/
def excecaoHabitacao125 (exclusivamenteHabitacao : Bool) (realizacao : Date) : Bool :=
  exclusivamenteHabitacao && decide (realizacao ≤ ⟨2024, 4, 25⟩)

/-! ## Art. 129 — debt-regularisation agreements -/

/-- Source: Lei 75-B/2020 [decreto] art. 129 n.º 1, n.º 2 (vigor 1900-01-01). Agreements concluded in 2021 with payment
period ≤ 25 years; references to 2018-12-31 in DL 5/2019 read as 2020-12-31. -/
def acordo129 (celebracao : Date) (periodoAnos : Nat) : Bool :=
  celebracao.y == 2021 && decide (periodoAnos ≤ 25)

def dataReferencia129 : Date := ⟨2020, 12, 31⟩

/-- Source: Lei 75-B/2020 [decreto] art. 129 n.º 13 (vigor 1900-01-01). 30 % reduction of interest due on 2020-12-31 for
agreements concluded within 180 days of entry into force; returns the interest owed in 10⁻⁵ cent. -/
def prazoBeneficio129 : Date := passaFim (entradaEmVigor.addDays 180)

def jurosDevidos129 (celebracao : Date) (jurosVencidos : Cents) : Int :=
  if celebracao ≤ prazoBeneficio129 then scaled jurosVencidos 70000 else scaled jurosVencidos 100000

example : prazoBeneficio129 = ⟨2021, 6, 30⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 129 n.º 6, n.º 7 (vigor 1900-01-01). Early amortisation on an instalment date,
at least one instalment. -/
def amortizacao129 (emDataPrestacao : Bool) (valor prestacao : Cents) : Bool :=
  emDataPrestacao && decide (prestacao ≤ valor)

/-! ## Art. 132 — SNC-AP -/

/-- Source: Lei 75-B/2020 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Forecast financial statements (NCP 1 § 17) are
not mandatory for local administration in 2021 and 2022. -/
def previsionaisObrigatorias132 (ano : Nat) : Bool := !(ano == 2021 || ano == 2022)

/-- Source: Lei 75-B/2020 [decreto] art. 132 n.º 2 (vigor 1900-01-01). 2020 accounts may be rendered until 2021-05-31. -/
def contas2020Tempestivas132 (entrega : Date) : Bool :=
  decide (entrega ≤ passaFim ⟨2021, 5, 31⟩)

/-! ## Art. 134 — dam-concession fund -/

/-- Source: Lei 75-B/2020 [decreto] art. 134 n.º 2 (vigor 1900-01-01). Municipal revenue transferable to the fund:
taxes on the concession deals, half of new-concession revenue, rents, IVA/IRC shares and the notional IMI. -/
def receitaTransferivel134 (impostos novasConcessoes rendas ivaIrc imi : Cents) : Cents :=
  impostos + novasConcessoes / 2 + rendas + ivaIrc + imi

/-- Source: Lei 75-B/2020 [decreto] art. 134 n.º 5 (vigor 1900-01-01). The decree-law on the fund is due 90 days after
the transfer of the concession. -/
def prazoDecretoLei134 (trespasse : Date) : Date := passaFim (trespasse.addDays 90)

/-- The 90th day, 4 April 2021, is Easter Sunday. -/
example : prazoDecretoLei134 ⟨2021, 1, 4⟩ = ⟨2021, 4, 5⟩ := by decide +kernel

/-! ## Art. 139 — Linha Nacional de Emergência Social -/

/-- Source: Lei 75-B/2020 [decreto] art. 139 (vigor 1900-01-01). By 2021-01-31 the ISS doubles the
line's capacity; the 31st is a Sunday, so the last day is 1 February. -/
def cumpre139 (capacidadeInicial capacidade : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨2021, 1, 31⟩) && decide (2 * capacidadeInicial ≤ capacidade)

example : [⟨2021, 2, 1⟩, ⟨2021, 2, 2⟩].map (cumpre139 1 2) = [true, false] := by decide +kernel

/-! ## Art. 141 — subsequent social unemployment benefit -/

/-- Source: Lei 75-B/2020 [decreto] art. 141 n.º 1, n.º 2 (vigor 1900-01-01). Resource condition: income (of the single
beneficiary, or per person in the household) against the DL 220/2006 art. 24 n.º 2 referential, raised by 25 % for those
aged 52+ at initial unemployment who meet the art. 57 early-pension conditions. Other requirements are inputs. -/
def condicaoRecursos141 (rendimento referencial : Cents) (idadeDesempregoInicial : Nat)
    (condicoesAntecipacao demaisRequisitos : Bool) : Bool :=
  demaisRequisitos &&
  if idadeDesempregoInicial ≥ 52 && condicoesAntecipacao
  then decide (4 * rendimento ≤ 5 * referencial)
  else decide (rendimento ≤ referencial)

theorem majoracao141_alarga (r ref : Int) (i : Nat) (a : Bool) (h0 : 0 ≤ ref) :
    condicaoRecursos141 r ref i a true = true → condicaoRecursos141 r ref 52 true true = true := by
  intro h
  simp only [condicaoRecursos141, Bool.true_and] at h
  have g : condicaoRecursos141 r ref 52 true true = decide (4 * r ≤ 5 * ref) := by simp [condicaoRecursos141]
  rw [g]
  split at h <;> simp only [decide_eq_true_eq, Cents] at h ⊢ <;> omega

/-! ## Art. 142 — job-retention support -/

/-- Source: Lei 75-B/2020 [decreto] art. 142 n.º 1 (vigor 1900-01-01). In 2021 covered workers receive their full normal
gross pay up to three times the RMMG. -/
def retribuicaoGarantida142 (retribuicao rmmg : Cents) (abrangido : Bool) : Cents :=
  if abrangido then min retribuicao (3 * rmmg) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 142 n.º 3 (vigor 1900-01-01). MPME wage co-payment: 100 % on mandatory
closure; in business crisis, in proportion to the turnover fall (milli-percent); result in 10⁻⁵ cent. -/
def comparticipacao142 (encerramentoObrigatorio : Bool) (retribuicao : Cents) (quebraFaturacao : Rate) : Int :=
  if encerramentoObrigatorio then scaled retribuicao 100000 else scaled retribuicao (min 100000 (max 0 quebraFaturacao))

theorem encerramento142_maximo (r : Int) (q : Int) (hr : 0 ≤ r) :
    comparticipacao142 false r q ≤ comparticipacao142 true r q := by
  simp only [comparticipacao142, scaled, if_true]
  exact Int.mul_le_mul_of_nonneg_left (by omega) hr

/-! ## Art. 144 — COVID transfers to social security -/

/-- Source: Lei 75-B/2020 [decreto] art. 144 n.º 1, n.º 2 (vigor 1900-01-01). By the 10th of each month the State
transfers the whole amount borne by social security for COVID measures, contribution exemptions and reductions
included. -/
def transferencia144 (despesas isencoesReducoes : Cents) : Cents := despesas + isencoesReducoes

def prazoTransferencia144 (ano mes : Nat) : Date := passaFim ⟨ano, mes, 10⟩

/-- 10 October 2021 is a Sunday. -/
example : prazoTransferencia144 2021 10 = ⟨2021, 10, 11⟩ := by decide +kernel

end Law.Acts.Lei_75_B_2020.P044
