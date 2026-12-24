import Law.Common
import Law.Prazos.Counting

/-!
# Lei 23-A/2015: transitional provisions (art. 14) and the Fundo de Garantia do Crédito Agrícola Mútuo (Anexo II, arts. 3 to 21)

## Articles formalized
Decreto, art. 14 (n.ºs 1 to 22): bail-in bar, deadlines for the minimum financial level of the three funds and their
extension, staggered contributions, additional contributions, transitional reimbursement deadlines, advance payment of
EUR 10 000, stress-test deadline, savings clauses.
Anexo II (statute of the Fundo de Garantia do Crédito Agrícola Mútuo):
3 (participants), 4 (concept of deposit), 5 (information duties; the deadlines and the yes/no conditions), 6 (management
committee), 7 (financial resources, minimum level), 8 (initial contributions), 9 (periodic contributions), 10
(complementary resources), 11 (investment of resources), 12 (guarantee limit), 13 (excluded deposits), 14
(reimbursement), 14-A (creditor privileges), 15-A (cooperation), 15-B (resolution), 21 (annual report).

## Modelling choices and readings
* Money is in cents (`Cents`), percentages in milli-percent (`Rate`): 0,8 % is 800, 0,5 % is 500, 30 % is 30000. A
  comparison "x is at most r % of b" is `x * 100000 <= b * r`, exact, with no rounding. Where a statute amount must be
  produced (contributions, shares) integer division rounds down; the statute is silent on rounding.
* Counting: neither art. 14 of the decreto nor annex II has a rule. The art. 12-A of the [anexo],
  «Salvo norma especial em contrário, os prazos estabelecidos no presente diploma são contínuos», is
  of the Regime Geral (DL 298/92), which that annex republishes, and does not reach DL 345/98 (annex
  II). The periods are read by the Código Civil, art. 279, which art. 296 extends to the periods
  fixed by law: the day of the event is left out, all days count, and an end on a Sunday or holiday
  moves to the next working day (`ccEnd`). In its favour, annex II says «dias úteis» where it wants
  them (14 n.ºs 1, 7 a) and 10). The alternative is the CPA (DL 4/2015 [anexo] art. 87) for acts
  before the Fundo or the Banco de Portugal: working days in 8 n.ºs 1 and 3 and 14 n.º 2, and an end
  that also moves from a Saturday.
* `C` is any calendar. A period in "dias úteis" ends on its last working day (`addC`). The yearly
  date of 31 March (7 n.º 4, 21), the end of April and of October for the instalments (9 n.º 4) and
  the five years of a loan (10 n.º 12) move by the same rule. The
  30 days of 5 n.º 12 are counted back from the operation and do not move. The limits of a state or
  a right (the year of 12 n.º 2, the two years of 13 n.º 1 d), the three years between tests of 14
  n.º 14) do not move either; they are compared through `Date.key` (a 29 February start is
  harmless).
* Facts of judgment ("fundadas dúvidas", "baixo risco", "estabilidade do sistema financeiro", "pró-cíclicas") are `Bool`
  inputs.
* Art. 14 decreto n.ºs 3, 8, 15: "antes da data" is read as strictly before the base date; "redução ... superior a
  metade" and "desembolsos cumulativos superiores a 0,8 %" are read as strict inequalities on the total, with the
  date on which the threshold was crossed as input. n.ºs 4, 9, 16 say "até à data referida no n.º 2 / 7 / 14", taken
  literally: the base date, not the extended one (`leituras_escalonamento_diferem` shows where the readings differ).
* Art. 14 decreto n.º 11: the transitional deadline applies according to the date of unavailability of the deposits
  (when the 7/10/15/20 working-day period starts to run). From 1 January 2024 n.º 10 applies the deadline of art. 14 n.º 1
  of the annex (7 working days).
* Art. 12 annex: n.º 2 deposits are covered *in addition to* the EUR 100 000 of n.º 1 (the limit "não se aplica"), for the
  year after the amount was credited. A deposit with a known true holder of the right (n.º 4 e)) is attributed to that
  holder; the shares of joint holders are equal unless the parties say otherwise (n.º 4 d)); an association without
  legal personality is one depositor (n.º 4 g)). n.º 5 is read as: the amount transferred counts against the limit, so
  the Fund covers the remaining deposit only up to `limit - transferred`.
* Art. 9 n.º 3: "contribuição mínima" is a floor: the contribution is the larger of rate times base and the minimum. The
  risk profile of n.º 2 is absorbed in the rate set by the Banco de Portugal. In n.º 8, "no prazo estabelecido no n.º 1" is
  read as the instalment dates of n.º 4 (n.º 1 states no deadline).
* Art. 4: the exclusions of n.º 2 (second part) and n.º 3 apply to what n.º 1 would catch; a certificate of deposit
  covered by n.º 2 (first part) is a deposit whatever else it is.
* Art. 5 n.º 12: the 30 days are a minimum notice before the operation takes effect, shortened only by Banco de Portugal
  authorisation.
* Art. 8 n.º 2: the Banco de Portugal's new contribution is capped by (contributions of the participants) minus
  (contributions it has already made).
* Art. 14 annex n.º 7: the date of unavailability is the earlier of the Banco de Portugal's timely verification under a)
  and the public decision revoking authorisation under b).
* Art. 14-A: preference is a grade (smaller is better); the statute does not rank justice costs, labour claims and tax
  claims among themselves, so they share grade 0. The same for the covered deposits and the Fund's own claims (grade 1).

## Findings
* Decreto art. 14 n.º 11 (`prazoTransitorio_lacuna_2020`, `prazoTransitorio_so_falha_em_2020`): the
  schedule is a) «até 31 de dezembro de 2018», b) «de 1 de janeiro de 2019 a 31 de janeiro de 2020»,
  c) «de 1 de janeiro de 2021 a 31 de dezembro de 2023». Nothing covers 1 February to 31 December
  2020, and n.º 10 applies the seven days of art. 167 n.º 1 of the Regime Geral only from 1 January
  2024. «31 de janeiro de 2020» is probably a slip for 31 de dezembro de 2020. The transition
  period is over. N.º 18 has the same dates for the Crédito Agrícola fund, but it is not part of the
  finding: the article it applies to, DL 345/1998 art. 14, was revoked by DL 106/2019 from 1 January
  2020.
* Decreto art. 14 n.º 19 names the wrong fund. In the block on the Fundo de Garantia do Crédito
  Agrícola Mútuo (n.ºs 14 to 20), it puts the advance of EUR 10 000 within seven working days,
  during the period of n.º 18, on «o Fundo de Garantia de Depósitos»: the words of n.º 12, which
  already gives that fund this duty (`n19_literal_nada_acrescenta`, `n19_leituras_diferem`). It is
  not claimed that the Crédito Agrícola fund owes no advance: the place of the rule and its
  reference to n.º 18, which is only about that fund, show that it is the one meant. The transition
  period ended on 2023-12-31.

## Left out
Revoked paragraphs (annex 13 n.º 1 e) to m), n.º 3), powers to regulate by aviso or portaria (5 n.º 11, 10 n.ºs 3 and 13),
and provisions with nothing to decide: annex art. 5 n.ºs 1 to 3, 5, 6, 9, 10 (content, language and form of the
information), 6 n.º 1, 7 n.º 1 (list of resources), 9 n.ºs 1, 5, 6, 10 n.ºs 2, 9, 10 and 15 (sources of finance, reports
to the EBA, no State liability), 12 n.ºs 6 and 7, 14 n.ºs 9, 11 to 13 and 15, 15-A n.ºs 2 to 4, 6 and 7. The articles of
the Regime Geral and of DL 345/98 to which the decreto points (145.º-U, 153.º-F, 153.º-H, 153.º-I, 159.º, 161.º, 166.º,
167.º) are taken only for the dates and numbers in this law.
-/

namespace Law.Acts.Lei_23_A_2015.P001

open Law (Cents Rate Date)
open Law.Prazos (Cal addC ccEnd ccOpen roll addMonths pt)

/-! ## Helpers (not tied to an article) -/

/-- A date. -/
def dt (y m d : Nat) : Date := ⟨y, m, d⟩

/-- Euros as cents. -/
def eur (x : Int) : Cents := x * 100

/-- `x` is at most `r` milli-percent of `base`. -/
def leP (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≤ base * r)

/-- `x` is at least `r` milli-percent of `base`. -/
def geP (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≥ base * r)

/-- `x` is more than `r` milli-percent of `base`. -/
def gtP (x base : Cents) (r : Rate) : Bool := decide (x * 100000 > base * r)

/-- `fim` is not after the end of the `n` days counted from `inicio` by the Código Civil, art. 279
b) and e). -/
def noPrazoDias (C : Cal) (inicio : Date) (n : Nat) (fim : Date) : Bool :=
  decide (fim.toDays ≤ ccEnd C inicio.toDays n)

/-- `fim` is not after `limite` or, if it is a Sunday or holiday, the next working day. -/
def ateData (C : Cal) (limite fim : Date) : Bool :=
  decide (fim.toDays ≤ roll (ccOpen C) limite.toDays)

/-- The same day and month, `n` years later (compared through `Date.key`; may be an invalid date on 29 February). -/
def maisAnos (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- The same day and month, `n` years earlier. -/
def menosAnos (t : Date) (n : Nat) : Date := ⟨t.y - n, t.m, t.d⟩

/-- `fim` is not after the `n`-th working day counted from `inicio`. -/
def noPrazoDiasUteis (C : Cal) (inicio : Date) (n : Nat) (fim : Date) : Bool :=
  decide (fim.toDays ≤ addC C.biz inicio.toDays n)

/-- Last working day of month `mes` of year `ano`, if any. -/
def ultimoDiaUtilDoMes (C : Cal) (ano mes : Nat) : Option Date :=
  ((List.range (Date.daysInMonth ano mes)).reverse.map
    (fun i => (⟨ano, mes, i + 1⟩ : Date))).find? fun t => C.biz t.toDays

/-- The Fundo that a provision speaks of. -/
inductive Fundo | resolucao | garantiaDepositos | creditoAgricolaMutuo
  deriving DecidableEq, Repr

/-! ## Decreto, art. 14: transitional provisions -/

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 1 (vigor 2015-10-04). Until 31 December 2015 the bail-in of art. 145.º-U may not be
applied to a deposit guaranteed by the Fundo de Garantia de Depósitos that has the privilege of art. 166.º-A n.º 4; the
date is that on which the measure would be applied. -/
def bailInProibido (dataMedida : Date) (depositoGarantidoFGD comPrivilegioN4 : Bool) : Bool :=
  depositoGarantidoFGD && comPrivilegioN4 && decide (dataMedida ≤ dt 2015 12 31)

/-- A base deadline that moves to a later date if a trigger happened strictly before the base date. -/
def prorrogavel (base prorrogado : Date) (gatilho : Bool) (dataGatilho : Date) : Date :=
  if gatilho && decide (dataGatilho < base) then prorrogado else base

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.ºs 2, 3 (vigor 2015-10-04). Date by which the Fundo de Resolução must reach its minimum level:
31 December 2024, or 31 December 2028 if before 31 December 2024 its resources fell by more than half of that minimum
level (`reducao` is the fall, `nivelMinimo` the level of art. 153.º-F n.º 2, `dataReducao` the date the fall exceeded
half). -/
def prazoNivelMinimoFR (reducao nivelMinimo : Cents) (dataReducao : Date) : Date :=
  prorrogavel (dt 2024 12 31) (dt 2028 12 31) (decide (2 * reducao > nivelMinimo)) dataReducao

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.ºs 7, 8 (vigor 2015-10-04). Date by which the Fundo de Garantia de Depósitos must reach its minimum level: 3 July
2024, or 31 December 2028 if before 3 July 2024 its cumulative disbursements exceeded 0,8 % of the guaranteed
deposits (within the art. 166.º limit). -/
def prazoNivelMinimoFGD (desembolsos depositosGarantidos : Cents) (dataExcesso : Date) : Date :=
  prorrogavel (dt 2024 7 3) (dt 2028 12 31) (gtP desembolsos depositosGarantidos 800) dataExcesso

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.ºs 14, 15 (vigor 2015-10-04). Date by which the Fundo de Garantia do Crédito Agrícola Mútuo must reach its minimum level (DL 345/98 art.
7 n.º 2): 3 July 2024, or 31 December 2028 if before 3 July 2024 its cumulative disbursements exceeded 0,8 % of the
guaranteed deposits. -/
def prazoNivelMinimoFGCAM (desembolsos depositosGarantidos : Cents) (dataExcesso : Date) : Date :=
  prorrogavel (dt 2024 7 3) (dt 2028 12 31) (gtP desembolsos depositosGarantidos 800) dataExcesso

/-- Periodic contributions must be staggered while the date `hoje` is not after `limite` and the minimum level has not
been reached. -/
def escalonamentoExigido (limite hoje : Date) (nivelAtingido : Bool) : Bool :=
  decide (hoje ≤ limite) && !nivelAtingido

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 4 (vigor 2015-10-04). Until the date of n.º 2 (read literally: 31 December 2024) the periodic contributions of the Fundo de Resolução
are staggered, until the minimum level is reached. -/
def escalonamentoFR (hoje : Date) (nivelAtingido : Bool) : Bool :=
  escalonamentoExigido (dt 2024 12 31) hoje nivelAtingido

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 9 (vigor 2015-10-04). Until the date of n.º 7 (3 July 2024) the periodic contributions of the Fundo de Garantia de Depósitos
are staggered, until the minimum level is reached. -/
def escalonamentoFGD (hoje : Date) (nivelAtingido : Bool) : Bool :=
  escalonamentoExigido (dt 2024 7 3) hoje nivelAtingido

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 16 (vigor 2015-10-04). Until the date of n.º 14 (3 July 2024) the periodic contributions of the Fundo de Garantia do Crédito Agrícola Mútuo are
staggered, until the minimum level is reached. -/
def escalonamentoFGCAM (hoje : Date) (nivelAtingido : Bool) : Bool :=
  escalonamentoExigido (dt 2024 7 3) hoje nivelAtingido

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 5 (vigor 2015-10-04). Additional periodic and special contributions to the Fundo de Resolução may be charged to meet obligations
assumed for financial support of resolution measures applied up to 31 December 2014. -/
def contribuicaoAdicionalAdmitida (apoioAMedidaDeResolucao : Bool) (dataMedida : Date) : Bool :=
  apoioAMedidaDeResolucao && decide (dataMedida ≤ dt 2014 12 31)

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 5 (vigor 2015-10-04). The additional contributions do not count towards the minimum level of art. 153.º-F n.º 2. -/
def contaParaNivelMinimo (contribuicaoAdicional : Bool) : Bool := !contribuicaoAdicional

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 6 (vigor 2015-10-04). The additional periodic
contributions are delivered by the last working day of April (`ano` is the year of the delivery). -/
def entregaAdicionalNoPrazo (C : Cal) (ano : Nat) (entrega : Date) : Bool :=
  match ultimoDiaUtilDoMes C ano 4 with
  | some u => decide (entrega ≤ u)
  | none => false

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.ºs 10, 11 (vigor 2015-10-04). Fundo de Garantia de Depósitos: until 31 December 2023 the reimbursement deadline of art. 167.º n.º 1 is, in working days, 20 up
to 2018-12-31, 15 from 2019-01-01 to 2020-01-31, 10 from 2021-01-01 to 2023-12-31; `none` where the text sets none. -/
def prazoTransitorioFGD (dataIndisponibilidade : Date) : Option Nat :=
  if dataIndisponibilidade ≤ dt 2018 12 31 then some 20
  else if dt 2019 1 1 ≤ dataIndisponibilidade ∧ dataIndisponibilidade ≤ dt 2020 1 31 then some 15
  else if dt 2021 1 1 ≤ dataIndisponibilidade ∧ dataIndisponibilidade ≤ dt 2023 12 31 then some 10
  else none

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.ºs 17, 18 (vigor 2015-10-04). Fundo de Garantia do Crédito Agrícola Mútuo: the same schedule for the deadline of art. 14.º n.º 1 of DL 345/98 (an
identical text), applying from 1 January 2024 the deadline of that article. -/
def prazoTransitorioFGCAM (dataIndisponibilidade : Date) : Option Nat :=
  if dataIndisponibilidade ≤ dt 2018 12 31 then some 20
  else if dt 2019 1 1 ≤ dataIndisponibilidade ∧ dataIndisponibilidade ≤ dt 2020 1 31 then some 15
  else if dt 2021 1 1 ≤ dataIndisponibilidade ∧ dataIndisponibilidade ≤ dt 2023 12 31 then some 10
  else none

/-- Which fund n.º 19 puts the duty on: as written (`literal`, the Fundo de Garantia de Depósitos) or as the block of
n.ºs 14 to 20 suggests (`corrigida`, the Crédito Agrícola fund). -/
inductive LeituraN19 | literal | corrigida
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 12 (vigor 2015-10-04). During the transition period (until 31 December 2023) the Fundo de Garantia de Depósitos makes available to each depositor a
part up to EUR 10 000 of all guaranteed deposits, within seven working days; returns the (amount, working days). -/
def parcelaN12 (dataIndisponibilidade : Date) (depositoGarantido : Cents) : Option (Cents × Nat) :=
  if dataIndisponibilidade ≤ dt 2023 12 31 then some (min depositoGarantido (eur 10000), 7) else none

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 19 (vigor 2015-10-04). The same duty as n.º 12 during the n.º 18 period, put in the text on the Fundo de Garantia de Depósitos; `leitura` chooses
whether "Fundo de Garantia de Depósitos" is taken literally. Returns the fund that owes and the (amount, working days). -/
def parcelaN19 (leitura : LeituraN19) (dataIndisponibilidade : Date) (depositoGarantido : Cents) :
    Option (Fundo × Cents × Nat) :=
  if dataIndisponibilidade ≤ dt 2023 12 31 then
    some ((match leitura with | .literal => Fundo.garantiaDepositos | .corrigida => Fundo.creditoAgricolaMutuo),
      min depositoGarantido (eur 10000), 7)
  else none

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 13 (vigor 2015-10-04). The Fundo de Garantia de Depósitos does its stress test (art. 167.º n.º 14) by 3 July 2017. -/
def testeEsforcoFGDNoPrazo (realizadoEm : Date) : Bool := decide (realizadoEm ≤ dt 2017 7 3)

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 20 (vigor 2015-10-04). The Fundo de Garantia do Crédito Agrícola Mútuo does its stress test (art. 14.º n.º 14 DL 345/98) by 3 July 2017. -/
def testeEsforcoFGCAMNoPrazo (realizadoEm : Date) : Bool := decide (realizadoEm ≤ dt 2017 7 3)

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 21 (vigor 2015-10-04). The changes made to Lei 63-A/2008 do not apply to capitalisation operations in progress when this law entered into force. -/
def alteracoesLei63A2008Aplicaveis (operacaoEmCursoNaEntradaEmVigor : Bool) : Bool :=
  !operacaoEmCursoNaEntradaEmVigor

/-- Source: Lei 23-A/2015 [decreto] art. 14 n.º 22 (vigor 2015-10-04). Paragraphs 1 and 3 to 7 of art. 145.º-AU of the Regime Geral have a clarifying and interpretative nature; `n` is
the paragraph. -/
def natureza145AUInterpretativa (n : Nat) : Bool := decide (n = 1 ∨ (3 ≤ n ∧ n ≤ 7))

/-! ## Anexo II, art. 3: participants -/

/-- The kinds of institution that matter for art. 3. -/
inductive Instituicao | caixaCentral | caixaAssociadaDaCentral | outra
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2015 [anexo2] art. 3 n.º 1 (vigor 1900-01-01). The Caixa Central de Crédito Agrícola Mútuo and the caixas associated with it take part in the Fundo compulsorily. -/
def participaObrigatoriamente : Instituicao → Bool
  | .caixaCentral => true
  | .caixaAssociadaDaCentral => true
  | .outra => false

/-- Source: Lei 23-A/2015 [anexo2] art. 3 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). An institution that ceases to participate informs its depositors within 30 days
from the cessation.

«no prazo de 30 dias a contar do momento da cessação da participação» has two readings. Here the
cessation only fixes the end of the period: depositors told ahead already know of it, and n.º 2 does
not exclude an earlier notice. In the other, «informar os respetivos depositantes de tal facto»
supposes that the cessation has happened, and an earlier notice does not count. -/
def informouCessacaoNoPrazo (C : Cal) (cessacao informacao : Date) : Bool :=
  noPrazoDias C cessacao 30 informacao

/-! ## Anexo II, art. 4: concept of deposit -/

/-- A balance, described by the features art. 4 turns on. -/
structure Saldo where
  /-- n.º 1: a credit balance that must be returned under the applicable legal and contractual conditions. -/
  aRestituir : Bool
  /-- n.º 1: monetary availability in an account, or a transitory situation of normal banking operations. -/
  emContaOuTransitorio : Bool
  /-- n.º 2: represented by a certificate of deposit, with the date of issue and whether to an identified holder. -/
  certificado : Option Date
  certificadoAOrdemDeTitularIdentificado : Bool
  /-- n.º 2: represented by a debt security, a financial instrument of art. 2 n.º 1 a) to f) CVM, an own acceptance or
  a promissory note in circulation. -/
  tituloDividaOuInstrumentoOuAceite : Bool
  /-- n.º 3: results from an investment operation (even with a specific contractual commitment to repay the capital). -/
  operacaoDeInvestimento : Bool

/-- Source: Lei 23-A/2015 [anexo2] art. 4 n.º 2 (vigor 1900-01-01). A certificate of deposit issued by 2 July 2014 to an identified holder is covered by the concept of deposit. -/
def certificadoAbrangido (s : Saldo) : Bool :=
  match s.certificado with
  | some d => decide (d ≤ dt 2014 7 2) && s.certificadoAOrdemDeTitularIdentificado
  | none => false

/-- Source: Lei 23-A/2015 [anexo2] art. 4 n.ºs 1 to 3 (vigor 1900-01-01). A balance is a deposit if it is a credit balance to be returned that consists of money in an account or a transitory banking situation, or is a
certificate of n.º 2, and is not a debt security, instrument or acceptance (n.º 2) or an investment operation (n.º 3). -/
def eDeposito (s : Saldo) : Bool :=
  certificadoAbrangido s ||
    (s.aRestituir && s.emContaOuTransitorio && !s.tituloDividaOuInstrumentoOuAceite && !s.operacaoDeInvestimento)

/-! ## Anexo II, art. 5: information duties -/

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 4 (vigor 1900-01-01). The information is available at the branches in an identified, directly accessible place, and is given to depositors before the deposit contract. -/
def informacaoN4Cumprida (nosBalcoes localIdentificadoEAcessivel antesDoContrato : Bool) : Bool :=
  nosBalcoes && localIdentificadoEAcessivel && antesDoContrato

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 7 (vigor 1900-01-01). Statements carry a reference to the information sheet and the sheet is given to the depositor at least once a year. -/
def fichaN7Cumprida (extratosComReferencia : Bool) (fichasNoAno : Nat) : Bool :=
  extratosComReferencia && decide (1 ≤ fichasNoAno)

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 8 (vigor 1900-01-01). Advertising may only include the factual reference that the Fundo guarantees the deposits and how it works; it may not refer to unlimited cover. -/
def publicidadeAdmissivel (soReferenciaFactual aludeACoberturaIlimitada : Bool) : Bool :=
  soReferenciaFactual && !aludeACoberturaIlimitada

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 12 (vigor 1900-01-01). In a merger or similar operation the depositors are notified at least 30 days before it takes effect, unless the Banco de Portugal authorises a shorter period. -/
def notificacaoFusaoNoPrazo (notificacao efeitos : Date) (bdpAutorizouPrazoMaisCurto : Bool) : Bool :=
  bdpAutorizouPrazoMaisCurto || decide (notificacao.toDays + 30 ≤ efeitos.toDays)

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 13 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). Depositors have 90 days from the notification to withdraw or transfer, without
penalty, the guaranteed amount that the operation makes exceed the limit of art. 12 n.º 1. Before
the notification there is no such right. -/
def resgateSemPenalizacaoAdmitido (C : Cal) (notificacao hoje : Date) : Bool :=
  decide (notificacao ≤ hoje) && noPrazoDias C notificacao 90 hoje

/-- How the information may be given. -/
inductive Canal | papel | eletronico
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2015 [anexo2] art. 5 n.º 14 (vigor 1900-01-01). To a homebanking user the information may be given electronically, unless the user asks for paper. -/
def canalPermitido (usaHomebanking pedePapel : Bool) (c : Canal) : Bool :=
  match c with
  | .papel => true
  | .eletronico => usaHomebanking && !pedePapel

/-! ## Anexo II, art. 6: management committee -/

/-- The three members of the comissão diretiva. -/
inductive Membro | presidente | ministerio | caixaCentral
  deriving DecidableEq, Repr

/-- A vote. -/
inductive Voto | favor | contra | abstencao
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2015 [anexo2] art. 6 n.º 2 (vigor 1900-01-01). The committee has three members: one from the Banco de Portugal board, designated by it, who presides; one named by the Minister of Finance; one representative of the Caixa Central, designated by it. -/
def composicaoValida (presidenteDoCABancoDesignadoPeloBanco nomeadoPeloMinistro representanteDesignadoPelaCaixaCentral : Bool) : Bool :=
  presidenteDoCABancoDesignadoPeloBanco && nomeadoPeloMinistro && representanteDesignadoPelaCaixaCentral

/-- Source: Lei 23-A/2015 [anexo2] art. 6 n.º 3 (vigor 1900-01-01). The president has a casting vote: with equal votes for and against, his vote decides. Result `none` if there is no decision (a tie and the president abstains); the votes are those
of the president, the Minister's appointee and the Caixa Central's representative. -/
def deliberacao (presidente ministerio caixaCentral : Voto) : Option Bool :=
  let vs := [presidente, ministerio, caixaCentral]
  let f := (vs.filter (· == Voto.favor)).length
  let c := (vs.filter (· == Voto.contra)).length
  if f > c then some true
  else if c > f then some false
  else match presidente with
    | .favor => some true
    | .contra => some false
    | .abstencao => none

/-- Source: Lei 23-A/2015 [anexo2] art. 6 n.º 4 (vigor 1900-01-01). The Fundo is bound by the signature of two members of the committee. -/
def obrigaSe (assinou : Membro → Bool) : Bool :=
  decide (([Membro.presidente, Membro.ministerio, Membro.caixaCentral].filter assinou).length ≥ 2)

/-- Source: Lei 23-A/2015 [anexo2] art. 6 n.º 5 (vigor 1900-01-01). Mandates last three years and may be renewed up to a maximum of three mandates: a new mandate is possible while fewer than three have been served. -/
def novoMandatoPossivel (mandatosCumpridos : Nat) : Bool := decide (mandatosCumpridos < 3)

/-- Source: Lei 23-A/2015 [anexo2] art. 6 n.º 5 (vigor 1900-01-01). A member may hold other public or private functions only if authorised in the act of appointment. -/
def acumulacaoPermitida (autorizadaNoAtoDeNomeacao : Bool) : Bool := autorizadaNoAtoDeNomeacao

/-! ## Anexo II, art. 7: financial resources -/

/-- Source: Lei 23-A/2015 [anexo2] art. 7 n.º 2 (vigor 1900-01-01). The resources of the Fundo must be at least 0,8 % of the deposits guaranteed (within the art. 12 limit) of all participating institutions. -/
def atingeNivelMinimo (recursos depositosGarantidos : Cents) : Bool := geP recursos depositosGarantidos 800

/-- Source: Lei 23-A/2015 [anexo2] art. 7 n.º 3 (vigor 1900-01-01). After the minimum level has been reached, if the resources fall below two thirds of it the Banco de Portugal sets the periodic contributions so as to restore it in six years; true when the duty arises. -/
def bdpDeveFixarContribuicoes (nivelJaAtingido : Bool) (recursos depositosGarantidos : Cents) : Bool :=
  nivelJaAtingido && decide (3 * (recursos * 100000) < 2 * (depositosGarantidos * 800))

/-- Source: Lei 23-A/2015 [anexo2] art. 7 n.º 3 (vigor 1900-01-01). The period, in years, for restoring the minimum level. -/
def prazoRestabelecimentoAnos : Nat := 6

/-- Source: Lei 23-A/2015 [anexo2] art. 7 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). By 31 March each year the Banco de Portugal informs the EBA of the covered
deposits and of the resources at 31 December of the previous year. -/
def informouABENoPrazo (C : Cal) (ano : Nat) (data : Date) : Bool := ateData C (dt ano 3 31) data

/-- Source: Lei 23-A/2015 [anexo2] art. 7 n.º 4 (vigor 1900-01-01). The reference date of the amounts reported to the EBA in year `ano`: 31 December of the previous year. -/
def dataReferenciaABE (ano : Nat) : Date := dt (ano - 1) 12 31

/-! ## Anexo II, art. 8: initial contributions -/

/-- Source: Lei 23-A/2015 [anexo2] art. 8 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). The initial contributions are delivered within 60 days from the entry into force
of the diploma.

«no prazo de 60 dias a contar da data de entrada em vigor» has two readings. Here the delivery comes
after the entry into force, because the contribution only exists from then on. In the other, the
period only fixes the end, and an earlier delivery also complies. -/
def contribuicaoInicialNoPrazo (C : Cal) (entradaEmVigor entrega : Date) : Bool :=
  decide (entradaEmVigor ≤ entrega) && noPrazoDias C entradaEmVigor 60 entrega

/-- Source: Lei 23-A/2015 [anexo2] art. 8 n.º 2 (vigor 1900-01-01). The contribution the Banco de Portugal decides to make may not exceed the difference between what the participating institutions have contributed and what the Banco
has contributed. -/
def contribuicaoBdPAdmissivel (nova contribuicoesInstituicoes contribuicoesBdPAnteriores : Cents) : Bool :=
  decide (nova ≤ contribuicoesInstituicoes - contribuicoesBdPAnteriores)

/-- Source: Lei 23-A/2015 [anexo2] art. 8 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). A new participant delivers an initial contribution, in the amount set by the
Banco de Portugal, within 30 days from the registration of the start of activity.

«No prazo de 30 dias contados do registo do início da sua atividade» has two readings. Here the
registration only fixes the end of the period: a contribution paid before it has been paid, and
n.º 3 does not exclude it. In the other, the contribution only exists from the registration on, and
an earlier delivery does not count. -/
def contribuicaoInicialNovaInstituicaoNoPrazo (C : Cal)
    (registoInicioAtividade entrega : Date) : Bool :=
  noPrazoDias C registoInicioAtividade 30 entrega

/-- Source: Lei 23-A/2015 [anexo2] art. 8 n.º 4 (vigor 1900-01-01). Institutions resulting from mergers or demergers between participants, and transition institutions, are exempt from the initial contribution. -/
def dispensadaContribuicaoInicial (resultaDeFusaoOuCisaoEntreParticipantes eInstituicaoDeTransicao : Bool) : Bool :=
  resultaDeFusaoOuCisaoEntreParticipantes || eInstituicaoDeTransicao

/-! ## Anexo II, art. 9: periodic contributions -/

/-- Sum of a list of amounts. -/
def somaInt : List Cents → Cents
  | [] => 0
  | x :: xs => x + somaInt xs

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 2 (vigor 1900-01-01). The contribution base: the average of the monthly balances of the previous year's guaranteed deposits (within the art. 12 limit); rounded down. -/
def baseIncidencia (saldosMensais : List Cents) : Cents :=
  if saldosMensais.length = 0 then 0 else somaInt saldosMensais / (saldosMensais.length : Int)

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 3 (vigor 1900-01-01). The periodic contribution of an institution: the rate fixed by the Banco de Portugal (for its risk profile) times the base, but not less than the minimum
contribution fixed by the Banco. -/
def contribuicaoPeriodica (taxa : Rate) (minimo : Cents) (saldosMensais : List Cents) : Cents :=
  max (baseIncidencia saldosMensais * taxa / 100000) minimo

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 4 (vigor 1900-01-01). The periodic contribution is
paid in two instalments, the first during April and the second during October of the year to which
it refers. The end of the month moves (`ateData`). -/
def prestacaoPagaNoPrazo (C : Cal) (ano : Nat) (primeira : Bool) (pagamento : Date) : Bool :=
  if primeira then decide (dt ano 4 1 ≤ pagamento) && ateData C (dt ano 4 30) pagamento
  else decide (dt ano 10 1 ≤ pagamento) && ateData C (dt ano 10 31) pagamento

/-- 31 October 2027 is a Sunday and 1 November a holiday: the second instalment can still be paid on
the 2nd, but not on the 3rd. -/
example : prestacaoPagaNoPrazo pt 2027 false (dt 2027 11 2) = true ∧
    prestacaoPagaNoPrazo pt 2027 false (dt 2027 11 3) = false := by
  decide +kernel

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 7 (vigor 1900-01-01). After a loan from another guarantee scheme, the periodic contributions of the following years must be enough to repay the loan and to restore the minimum level;
`contribuicoesSeguintes` is their total, `deficeNivel` what is missing from the minimum level. -/
def contribuicoesBastam (contribuicoesSeguintes emprestimo deficeNivel : Cents) : Bool :=
  decide (contribuicoesSeguintes ≥ emprestimo + deficeNivel)

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 8 (vigor 1900-01-01). Up to 30 % of the annual contributions may be left unpaid in cash if the institution gives an irrevocable payment commitment, secured by a financial pledge of low-risk
assets free of third-party rights, callable by the Fundo at any time. -/
def dispensaDePagamentoEmNumerario (parteNaoPaga contribuicaoAnual : Cents)
    (compromissoIrrevogavel penhorFinanceiro ativosDeBaixoRisco ativosLivresDeOnus : Bool) : Bool :=
  leP parteNaoPaga contribuicaoAnual 30000 && compromissoIrrevogavel && penhorFinanceiro && ativosDeBaixoRisco &&
    ativosLivresDeOnus

/-- Source: Lei 23-A/2015 [anexo2] art. 9 n.º 9 (vigor 1900-01-01). The irrevocable payment commitments may not exceed 30 % of the total financial resources available in the Fundo at each moment. -/
def compromissosAdmissiveis (compromissos recursosDisponiveis : Cents) : Bool := leP compromissos recursosDisponiveis 30000

/-! ## Anexo II, art. 10: complementary resources -/

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 1 (vigor 1900-01-01). The special contributions and loans may be used when the resources of art. 7 are insufficient to meet the obligations. -/
def podeUsarRecursosComplementares (recursosDoArt7Insuficientes : Bool) : Bool := recursosDoArt7Insuficientes

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.ºs 4, 5 (vigor 1900-01-01). The total special contributions of an institution in an exercise may not exceed 0,5 % of its covered deposits, unless in exceptional circumstances
and with the Banco de Portugal's approval. -/
def contribuicoesEspeciaisAdmissiveis (total depositosAbrangidos : Cents) (circunstanciasExcecionais aprovadoPeloBdP : Bool) : Bool :=
  leP total depositosAbrangidos 500 || (circunstanciasExcecionais && aprovadoPeloBdP)

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 6 (vigor 1900-01-01). The Banco de Portugal may suspend the payment of special contributions only if it would materially compromise liquidity or solvency, for at most 180 days,
extendable at the institution's request. -/
def suspensaoAdmissivel (comprometeLiquidezOuSolvencia : Bool) (dias : Nat) (prorrogacaoPedidaPelaInstituicao : Bool) : Bool :=
  comprometeLiquidezOuSolvencia && (decide (dias ≤ 180) || prorrogacaoPedidaPelaInstituicao)

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 7 (vigor 1900-01-01). When payment no longer materially compromises liquidity or solvency the suspension ends and the suspended contributions are paid at once; true if the suspension must end. -/
def suspensaoDeveTerminar (comprometeLiquidezOuSolvencia : Bool) : Bool := !comprometeLiquidezOuSolvencia

/-- The conditions of n.º 8 for a loan from another guarantee scheme. -/
structure CondicoesEmprestimo where
  /-- a) the Fundo cannot meet its obligations because the resources of art. 7 n.º 1 are insufficient. -/
  semCapacidade : Bool
  /-- b) the special contributions of n.º 1 a) have been imposed. -/
  contribuicoesEspeciaisImpostas : Bool
  /-- c) the Fundo undertakes to use the loan for the reimbursement of art. 2 n.º 1. -/
  destinadoAoReembolso : Bool
  /-- d) the Fundo is not at that moment bound to repay a loan to another scheme. -/
  semEmprestimoPorReembolsar : Bool
  /-- e) the Fundo states the amount requested. -/
  montanteIndicado : Bool
  /-- f) the total amount of the loan granted. -/
  total : Cents

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 8 (vigor 1900-01-01). The Fundo may borrow from another EU guarantee scheme if all of a) to f) hold: the total loan is at most 0,5 % of the covered deposits. -/
def emprestimoAdmissivel (c : CondicoesEmprestimo) (depositosGarantidos : Cents) : Bool :=
  c.semCapacidade && c.contribuicoesEspeciaisImpostas && c.destinadoAoReembolso && c.semEmprestimoPorReembolsar &&
    c.montanteIndicado && leP c.total depositosGarantidos 500

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 11 (vigor 1900-01-01). A loan under n.º 8 or n.º 10 bears at least the rate of the ECB's marginal lending facility during the term. -/
def taxaJuroAdmissivel (taxa taxaBCE : Rate) : Bool := decide (taxa ≥ taxaBCE)

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 12 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
(vigor 1900-01-01). The loans of n.ºs 8 and 10 are repaid within five years of the loan. -/
def reembolsoEmprestimoNoPrazo (C : Cal) (inicio reembolso : Date) : Bool :=
  ateData C (addMonths inicio 60) reembolso

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 12 (vigor 1900-01-01). Interest on those loans falls due only at the repayment date. -/
def jurosVencemSe (hoje dataReembolso : Date) : Bool := decide (dataReembolso ≤ hoje)

/-- Source: Lei 23-A/2015 [anexo2] art. 10 n.º 14 (vigor 1900-01-01). Loans from the Banco de Portugal under n.º 2 a) must cumulatively: only when financial stability may be at stake, on the conditions of its Lei Orgânica,
exclusively for immediate and urgent financing needs, and repayable in a short time. -/
def emprestimoBdPAdmissivel (estabilidadeEmCausa condicoesLeiOrganica necessidadesImediatas reembolsoCurto : Bool) : Bool :=
  estabilidadeEmCausa && condicoesLeiOrganica && necessidadesImediatas && reembolsoCurto

/-! ## Anexo II, art. 11: investment of resources -/

/-- Source: Lei 23-A/2015 [anexo2] art. 11 n.º 1 (vigor 1900-01-01). At least 10 % of the assets must be in immediately available deposits and high-liquidity financial instruments (alínea a). -/
def liquidezSuficiente (ativo liquidos : Cents) : Bool := geP liquidos ativo 10000

/-- Source: Lei 23-A/2015 [anexo2] art. 11 n.º 1 (vigor 1900-01-01). While the 10 % of alínea a) is not reached, 20 % of the initial and periodic contributions must be put in liquid assets; returns that minimum (rounded down), zero once the
10 % is reached. -/
def minimoDasContribuicoesEmLiquidos (contribuicoes ativo liquidos : Cents) : Cents :=
  if liquidezSuficiente ativo liquidos then 0 else contribuicoes * 20000 / 100000

/-- Source: Lei 23-A/2015 [anexo2] art. 11 n.º 2 (vigor 1900-01-01). The assets that make up the 10 % of alínea a) may not be used for the purposes of art. 2 n.ºs 2 to 4. -/
def podeUsarParaArt2n2a4 (contaParaOsDezPorCento : Bool) : Bool := !contaParaOsDezPorCento

/-! ## Anexo II, art. 12: guarantee limit -/

/-- Source: Lei 23-A/2015 [anexo2] art. 12 n.º 1 (vigor 1900-01-01). The limit of the guarantee: EUR 100 000 per depositor and credit institution. -/
def limiteGarantia : Cents := eur 100000

/-- An account at the institution, with what art. 12 n.º 4 looks at. -/
structure Conta where
  /-- Holders of the account. -/
  titulares : List Nat
  /-- n.º 4 e): holders of the right to the amounts, if they were or can be identified before the unavailability. -/
  titularesDoDireito : Option (List Nat) := none
  /-- Shares of each beneficiary, if the parties fixed them (n.º 4 d)); otherwise equal. -/
  partes : Option (List Cents) := none
  /-- Balance in euros, already converted at the rate of the date of unavailability (n.º 4 c)). -/
  saldoEuros : Cents
  /-- Accrued unpaid interest up to that date (n.º 4 b)). -/
  jurosVencidos : Cents := 0
  /-- n.º 4 g): account accessed by members of an association without legal personality; the association's number. -/
  associacao : Option Nat := none
  /-- n.º 2: the date the amount was credited, if the deposit is of a kind in n.º 2 a), b) or c). -/
  creditadoEmCategoriaN2 : Option Date := none

/-- Balance plus interest. -/
def Conta.total (c : Conta) : Cents := c.saldoEuros + c.jurosVencidos

/-- Source: Lei 23-A/2015 [anexo2] art. 12 n.º 4 (vigor 1900-01-01). Those attributed the account's money: an association counts as one depositor (g); otherwise the holder of the right if known (e), else the account holders,
with equal shares unless fixed otherwise (d, f). -/
def partesEfetivas (c : Conta) : List (Nat × Cents) :=
  match c.associacao with
  | some a => [(a, c.total)]
  | none =>
    let bs := c.titularesDoDireito.getD c.titulares
    match c.partes with
    | some ps => bs.zip ps
    | none => bs.map (fun b => (b, c.total / (bs.length : Int)))

/-- The share of depositor `p` in the account. -/
def parteDe (c : Conta) (p : Nat) : Cents := somaInt (((partesEfetivas c).filter (fun x => x.1 == p)).map (·.2))

/-- Source: Lei 23-A/2015 [anexo2] art. 12 n.º 2 (vigor 1900-01-01). The limit does not apply to deposits of n.º 2 a) to c) for one year from the date the amount was credited: here, whether the unavailability falls in that
year. -/
def isento (c : Conta) (indisponibilidade : Date) : Bool :=
  match c.creditadoEmCategoriaN2 with
  | some cred => decide (cred ≤ indisponibilidade) && decide (indisponibilidade ≤ maisAnos cred 1)
  | none => false

/-- Sum of the shares of `p` over accounts whose exemption status is `isent`. -/
def somaPartes (p : Nat) (indisp : Date) (isent : Bool) : List Conta → Cents
  | [] => 0
  | c :: cs => (if isento c indisp == isent then parteDe c p else 0) + somaPartes p indisp isent cs

/-- Source: Lei 23-A/2015 [anexo2] art. 12 n.ºs 1, 3, 4 (vigor 1900-01-01). The amount guaranteed to depositor `p` at the institution, with the balances at the date of unavailability: the sum of his shares in all accounts, up to the limit,
plus the deposits exempt from the limit under n.º 2 (read as additional to it). -/
def garantidoDe (contas : List Conta) (indisponibilidade : Date) (p : Nat) : Cents :=
  min (somaPartes p indisponibilidade false contas) limiteGarantia + somaPartes p indisponibilidade true contas

/-- Source: Lei 23-A/2015 [anexo2] art. 12 n.º 5 (vigor 1900-01-01). Where deposits were transferred in a resolution measure and the institution that was resolved later has its deposits made unavailable, the transferred amount counts
against the limit: the Fundo covers the remaining deposit only up to the limit minus the transferred amount. -/
def garantidoAposResolucao (transferido restante : Cents) : Cents := min restante (max 0 (limiteGarantia - transferido))

/-! ## Anexo II, art. 13: excluded deposits -/

/-- Holder categories of n.º 1 a). -/
inductive CategoriaTitular
  | instituicaoCredito | empresaInvestimento | instituicaoFinanceira | seguradoraOuResseguradora
  | investimentoColetivo
  /-- A pension fund; whether all its members are small or medium enterprises. -/
  | fundoPensoes (todosAssociadosPME : Bool)
  /-- A local authority, with its annual budget. -/
  | autarquiaLocal (orcamentoAnual : Cents)
  /-- National or foreign public administrative sector (other than local authorities). -/
  | setorPublicoAdministrativo
  | organismoSupranacionalOuInternacional
  | outro
  deriving DecidableEq, Repr

/-- A person who held capital or sat on the management bodies. -/
structure Participacao where
  /-- Share of capital, direct or indirect, in milli-percent. -/
  capital : Rate
  /-- Was a member of the management bodies. -/
  administrador : Bool
  /-- A date on which this was so. -/
  data : Date

/-- A deposit seen from art. 13. -/
structure DepositoN13 where
  categoria : CategoriaTitular
  /-- a) the deposit is in the name and on behalf of an entity of that category. -/
  emNomeEPorConta : Bool
  /-- b) declared forfeited to the State for a crime by a final decision. -/
  perdidoAFavorDoEstado : Bool
  /-- b) arising from operations for which there is a final conviction for money laundering. -/
  deOperacaoBranqueamento : Bool
  /-- c) the holder was identified under art. 8 of Lei 25/2008 at the date of unavailability. -/
  titularIdentificado : Bool
  /-- d) holdings and offices of the depositor. -/
  participacoes : List Participacao
  /-- d) it was shown that the person did not cause or aggravate the difficulties, by act or omission. -/
  demonstrouNaoOrigem : Bool

/-- Source: Lei 23-A/2015 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). Alínea a) with its exceptions: deposits in the name and on behalf of financial entities, collective investment, public sector and supranational bodies are excluded, except those
of pension funds whose members are all SMEs and those of local authorities with an annual budget up to EUR 500 000. -/
def excluidoPorCategoria (d : DepositoN13) : Bool :=
  d.emNomeEPorConta &&
    match d.categoria with
    | .instituicaoCredito | .empresaInvestimento | .instituicaoFinanceira | .seguradoraOuResseguradora
    | .investimentoColetivo | .setorPublicoAdministrativo | .organismoSupranacionalOuInternacional => true
    | .fundoPensoes pme => !pme
    | .autarquiaLocal b => decide (b > eur 500000)
    | .outro => false

/-- Source: Lei 23-A/2015 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). Alínea d): excluded are the deposits of those who in the two years before the unavailability (or the resolution measure) held 2 % or more of the capital or were
members of the management bodies, unless they show they did not cause or aggravate the difficulties. `referencia` is the date of the unavailability or of the measure. -/
def excluidoPorParticipacao (d : DepositoN13) (referencia : Date) : Bool :=
  (d.participacoes.any fun p =>
      (decide (p.capital ≥ 2000) || p.administrador) && decide (menosAnos referencia 2 ≤ p.data) &&
        decide (p.data ≤ referencia)) &&
    !d.demonstrouNaoOrigem

/-- Source: Lei 23-A/2015 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). A deposit is excluded from the guarantee under alínea a), b) (forfeiture or money-laundering conviction), c) (holder not identified) or d). -/
def excluidoDaGarantia (d : DepositoN13) (referencia : Date) : Bool :=
  excluidoPorCategoria d || d.perdidoAFavorDoEstado || d.deOperacaoBranqueamento || !d.titularIdentificado ||
    excluidoPorParticipacao d referencia

/-- Source: Lei 23-A/2015 [anexo2] art. 13 n.º 2 (vigor 1900-01-01). With well-founded doubts that an exclusion applies, the Fundo suspends reimbursement until notified of a court decision recognising the right. -/
def reembolsoSuspenso (duvidasFundadas decisaoJudicialReconheceODireito : Bool) : Bool :=
  duvidasFundadas && !decisaoJudicialReconheceODireito

/-- Source: Lei 23-A/2015 [anexo2] art. 13 n.º 4 (vigor 1900-01-01). If a court decides that the right to cover is not recognised after reimbursement, the operation is reversed in favour of the Fundo. -/
def reembolsoRevertido (jaReembolsado decisaoJudicialNegaODireito : Bool) : Bool :=
  jaReembolsado && decisaoJudicialNegaODireito

/-! ## Anexo II, art. 14: reimbursement -/

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.ºs 1, 2, 3 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 (vigor 1900-01-01). Reimbursement within seven working days from the unavailability, or 90
days in the cases of art. 12 n.º 4 e) and f).

The Banco de Portugal may agree to defer «o prazo referido no n.º 1», the seven working days, on a
ground of n.º 3, which fixes no length, so a deferred one is on time. The 90 days are of n.º 2 and
cannot be deferred.

In every case the reimbursement comes after the unavailability, without which nothing is
reimbursed. -/
def reembolsoEmTempo (C : Cal) (casoDe90Dias : Bool) (indisponibilidade reembolso : Date)
    (diferimentoAutorizado : Bool) : Bool :=
  decide (indisponibilidade ≤ reembolso) &&
    (if casoDe90Dias then noPrazoDias C indisponibilidade 90 reembolso
     else diferimentoAutorizado || noPrazoDiasUteis C indisponibilidade 7 reembolso)

/-- The deferral sets aside the seven working days, and not the 90 days: two years later, only the
reimbursement of the first case is on time. -/
example : reembolsoEmTempo pt false (dt 2026 3 2) (dt 2028 3 2) true = true ∧
    reembolsoEmTempo pt true (dt 2026 3 2) (dt 2028 3 2) true = false := by decide +kernel

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 3 (vigor 1900-01-01). The grounds on which the Fundo may ask the Banco de Portugal to defer the deadline of n.º 1: a) uncertainty of the right; b) a judicial or administrative offence
proceeding; c) restrictive measures; d) no operations in the last two years; e) deposits of art. 12 n.º 2; f) amount paid by the host-country scheme. -/
def fundamentoParaDiferir (direitoIncerto processoEmCurso medidasRestritivas semOperacoes2Anos depositoDoArt12n2 pagoPeloSistemaDeAcolhimento : Bool) : Bool :=
  direitoIncerto || processoEmCurso || medidasRestritivas || semOperacoes2Anos || depositoDoArt12n2 || pagoPeloSistemaDeAcolhimento

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 5 (vigor 1900-01-01). If the account holder or the holder of the right is charged with money laundering, the Fundo suspends reimbursement until the final judgment becomes res judicata. -/
def reembolsoSuspensoPorBranqueamento (acusado transitouEmJulgado : Bool) : Bool := acusado && !transitouEmJulgado

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 6 (vigor 1900-01-01). A deposit is not reimbursed if the account had no operation in the last two years and the amount is lower than the Fundo's administrative costs of paying it. -/
def naoReembolsavelPorCusto (semOperacoes2Anos : Bool) (montante custosAdministrativos : Cents) : Bool :=
  semOperacoes2Anos && decide (montante < custosAdministrativos)

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.ºs 7, 8 (vigor 1900-01-01). Alínea a): unavailability exists when the system cannot reimburse for financial reasons and the Banco de Portugal verifies, within five working days of
knowing (public information on the cessation of payments is knowledge), that it cannot and does not expect to. Returns the date of the verification
if the conditions hold. -/
def verificacaoAlineaA (C : Cal) (semPossibilidadeDeReembolsar : Bool)
    (conhecimento verificacao : Date) : Option Date :=
  if semPossibilidadeDeReembolsar && decide (conhecimento ≤ verificacao) &&
      noPrazoDiasUteis C conhecimento 5 verificacao then some verificacao else none

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 7 (vigor 1900-01-01). The date of unavailability: the verification of alínea a) or, if earlier, the public decision to revoke the institution's authorisation (alínea b). -/
def dataIndisponibilidade (a b : Option Date) : Option Date :=
  match a, b with
  | some x, some y => if y < x then some y else some x
  | some x, none => some x
  | none, some y => some y
  | none, none => none

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 10 (vigor 1900-01-01). The institutions give the
Fundo the list of depositors' credits within two working days of the request, and not before it: the
list is the one the Fundo asked for. -/
def relacaoEntregueEmTempo (C : Cal) (pedido entrega : Date) : Bool :=
  decide (pedido ≤ entrega) && noPrazoDiasUteis C pedido 2 entrega

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 14 (vigor 1900-01-01). The Fundo does stress tests at least every three years: the last one must be at most three years before `hoje`. -/
def testeEsforcoEmDia (ultimo hoje : Date) : Bool := decide (hoje ≤ maisAnos ultimo 3)

/-- Source: Lei 23-A/2015 [anexo2] art. 14 n.º 16 (vigor 1900-01-01). The Fundo is subrogated in the depositors' rights up to the amounts reimbursed. -/
def creditoSubrogado (reembolsado : Cents) : Cents := reembolsado

/-- The working-day deadline for reimbursement that applies to an unavailability on a date, taking the transitional
schedule up to 2023-12-31 (decreto art. 14 n.ºs 10 and 11) and the 7 days of n.º 1 from 2024-01-01 (n.º 10). -/
def prazoDiasUteisAplicavel (d : Date) : Option Nat :=
  if dt 2024 1 1 ≤ d then some 7 else prazoTransitorioFGCAM d

/-! ## Anexo II, art. 14-A: privileges -/

/-- Classes of claim ranked by art. 14-A and 15-B. -/
inductive ClasseCredito
  | despesasDeJustica | creditosLaborais | creditosFiscais
  | depositoGarantido | creditoDoFundoPorAssistencia
  | depositoExcedenteDePessoaOuPME
  | outroPrivilegiado | semPrivilegio
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2015 [anexo2] art. 14-A n.ºs 1 to 4 (vigor 1900-01-01). The grade of preference (smaller is better): justice costs, labour claims of the institution's workers and tax claims first (n.º 2); then covered deposits and the Fundo's
own claims from financial assistance (n.ºs 1, 3); then the excess deposits of natural persons and SMEs (n.º 4); then other privileges. -/
def grau : ClasseCredito → Nat
  | .despesasDeJustica => 0
  | .creditosLaborais => 0
  | .creditosFiscais => 0
  | .depositoGarantido => 1
  | .creditoDoFundoPorAssistencia => 1
  | .depositoExcedenteDePessoaOuPME => 2
  | .outroPrivilegiado => 3
  | .semPrivilegio => 4

/-- Source: Lei 23-A/2015 [anexo2] art. 14-A n.º 2 (vigor 1900-01-01). A claim of class `a` has preference over one of class `b`. -/
def prefere (a b : ClasseCredito) : Bool := decide (grau a < grau b)

/-- Source: Lei 23-A/2015 [anexo2] art. 14-A n.º 4 (vigor 1900-01-01). The part of a deposit that has the n.º 4 privilege, for a natural person or SME with none of the situations of art. 165 n.º 1: the excess over the limit of art. 12,
or the whole deposit when made through a branch outside the EU. -/
def parteComPrivilegioN4 (pessoaSingularOuPME situacaoDoArt165n1 viaSucursalForaDaUE : Bool) (deposito : Cents) : Cents :=
  if pessoaSingularOuPME && !situacaoDoArt165n1 then
    (if viaSucursalForaDaUE then deposito else max 0 (deposito - limiteGarantia))
  else 0

/-! ## Anexo II, art. 15-A: cooperation -/

/-- A contribution paid by an institution: when, how much, and whether special (art. 10 n.º 1 a)). -/
structure Contribuicao where
  data : Date
  montante : Cents
  especial : Bool

/-- Source: Lei 23-A/2015 [anexo2] art. 15-A n.º 1 (vigor 1900-01-01). The Fundo is not liable for acts done in accordance with the instructions of the home-country scheme when reimbursing deposits of a branch in Portugal. -/
def fundoResponsavelPeloReembolso (seguiuInstrucoesDoEstadoDeOrigem : Bool) : Bool := !seguiuInstrucoesDoEstadoDeOrigem

/-- Source: Lei 23-A/2015 [anexo2] art. 15-A n.º 5 (vigor 1900-01-01). When an institution leaves the Fundo for another scheme, the Fundo transfers the contributions paid in the 12 months before leaving, except special contributions, in
proportion to the guaranteed deposits transferred over the institution's guaranteed deposits (read so; zero if none). -/
def contribuicoesATransferir (cs : List Contribuicao) (cessacao : Date) (depositosTransferidos depositosGarantidos : Cents) :
    Cents :=
  if depositosGarantidos ≤ 0 then 0
  else
    somaInt ((cs.filter (fun c =>
        !c.especial && decide (menosAnos cessacao 1 ≤ c.data) && decide (c.data < cessacao))).map (·.montante)) *
      depositosTransferidos / depositosGarantidos

/-! ## Anexo II, art. 15-B: resolution -/

/-- Source: Lei 23-A/2015 [anexo2] art. 15-B n.º 1 (vigor 1900-01-01). The ceiling of the Fundo's intervention: in a bail-in, the amount the covered deposits would have been written down as other creditors of the same rank; in other measures,
the losses the covered depositors would have suffered (if proportional to those of other creditors). `taxaReducao` is the write-down rate of the
creditors of the same rank. -/
def limiteIntervencao (bailIn : Bool) (depositosGarantidos : Cents) (taxaReducao : Rate) (prejuizosOutrasMedidas : Cents) : Cents :=
  if bailIn then depositosGarantidos * taxaReducao / 100000 else prejuizosOutrasMedidas

/-- Source: Lei 23-A/2015 [anexo2] art. 15-B n.º 2 (vigor 1900-01-01). The intervention may not bring the Fundo's resources down to half of its minimum level or less. -/
def intervencaoRespeitaMetade (recursos nivelMinimo intervencao : Cents) : Bool :=
  decide (intervencao = 0) || decide (2 * (recursos - intervencao) > nivelMinimo)

/-- Source: Lei 23-A/2015 [anexo2] art. 15-B n.ºs 1, 2 (vigor 1900-01-01). An intervention is allowed if within the ceiling of n.º 1 and respecting the floor of n.º 2. -/
def intervencaoAdmissivel (limite recursos nivelMinimo intervencao : Cents) : Bool :=
  decide (intervencao ≤ limite) && intervencaoRespeitaMetade recursos nivelMinimo intervencao

/-- Source: Lei 23-A/2015 [anexo2] art. 15-B n.º 3 (vigor 1900-01-01). The intervention gives the Fundo a claim on the institution for the same amount, with the privilege regime of art. 14-A n.º 3. -/
def creditoDaIntervencao (intervencao : Cents) : ClasseCredito × Cents := (.creditoDoFundoPorAssistencia, intervencao)

/-- Source: Lei 23-A/2015 [anexo2] art. 15-B n.º 4 (vigor 1900-01-01). When the covered deposits are transferred by sale or to a transition institution, the depositors have no claim on the Fundo for the part of their deposits not
transferred, if the funds transferred are at least the limit of art. 12. -/
def semCreditoSobreOFundo (transferido : Cents) : Bool := decide (transferido ≥ limiteGarantia)

/-! ## Anexo II, art. 21: annual report -/

/-- Source: Lei 23-A/2015 [anexo2] art. 21 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 (vigor
1900-01-01). By 31 March each year the Fundo submits to the Minister of Finance, for approval, the
report and accounts as at 31 December of the previous year, with the opinion of the Banco de
Portugal's audit council. -/
def relatorioApresentadoEmTempo (C : Cal) (ano : Nat) (entrega : Date)
    (comParecerDoConselhoDeAuditoria : Bool) : Bool :=
  ateData C (dt ano 3 31) entrega && comParecerDoConselhoDeAuditoria

/-! ## Theorems -/

/-- `omega` after unfolding the `Cents` abbreviation (omega does not see through it). -/
macro "omg" : tactic => `(tactic| ((try simp only [Law.Cents] at *); omega))


section Teoremas

theorem dle (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- Finding: the schedule of n.º 11 leaves 1 February to 31 December 2020 without a deadline. -/
theorem prazoTransitorio_lacuna_2020 (d : Date) (h1 : dt 2020 2 1 ≤ d) (h2 : d ≤ dt 2020 12 31) :
    prazoTransitorioFGD d = none := by
  unfold prazoTransitorioFGD
  simp only [dle, dt, Date.key] at h1 h2 ⊢
  split
  · omg
  · split
    · omg
    · split
      · omg
      · rfl

/-- Within the whole transitional period the only dates with no deadline are those of 2020 from February. -/
theorem prazoTransitorio_so_falha_em_2020 (d : Date) (hm : 1 ≤ d.m ∧ d.m ≤ 12) (hd : 1 ≤ d.d ∧ d.d ≤ 31)
    (h : d ≤ dt 2023 12 31) :
    prazoTransitorioFGD d = none ↔ (dt 2020 2 1 ≤ d ∧ d ≤ dt 2020 12 31) := by
  unfold prazoTransitorioFGD
  simp only [dle, dt, Date.key] at h ⊢
  split
  · simp; omg
  · split
    · simp; omg
    · split
      · simp; omg
      · simp; omg

/-- A concrete date in the gap, using the arithmetic of the module. -/
example : prazoTransitorioFGD (dt 2020 6 15) = none := by decide

/-- The two funds have the same schedule (n.ºs 11 and 18 are identical). -/
theorem cronogramas_iguais : ∀ d, prazoTransitorioFGCAM d = prazoTransitorioFGD d := fun _ => rfl

/-- Before 2024 and outside the gap, the working-day deadline is always 20, 15 or 10; from 2024 it is 7. -/
theorem prazo_aplicavel_valores (d : Date) (n : Nat) (h : prazoDiasUteisAplicavel d = some n) :
    n = 20 ∨ n = 15 ∨ n = 10 ∨ n = 7 := by
  unfold prazoDiasUteisAplicavel at h
  split at h
  · simp at h; omg
  · unfold prazoTransitorioFGCAM at h
    split at h
    · simp at h; omg
    · split at h
      · simp at h; omg
      · split at h
        · simp at h; omg
        · simp at h

/-- The deadline gets shorter as the dates advance within the schedule (20, then 15, then 10, then 7). -/
example : prazoDiasUteisAplicavel (dt 2018 12 31) = some 20 ∧ prazoDiasUteisAplicavel (dt 2019 1 1) = some 15 ∧
    prazoDiasUteisAplicavel (dt 2021 1 1) = some 10 ∧ prazoDiasUteisAplicavel (dt 2024 1 1) = some 7 := by decide

/-- Finding, the wrong fund: as written, n.º 19 puts the advance on the Fundo de Garantia de
Depósitos, which already owes it under n.º 12. The place of the rule shows that the Crédito Agrícola
fund is meant. -/
theorem n19_literal_nada_acrescenta (d : Date) (s : Cents) (x : Fundo × Cents × Nat)
    (h : parcelaN19 .literal d s = some x) : x.1 = Fundo.garantiaDepositos := by
  unfold parcelaN19 at h
  split at h <;> simp at h
  · subst h; rfl

/-- Literally n.º 19 repeats n.º 12: same fund, same amount, same period. -/
theorem n19_repete_n12 (d : Date) (s : Cents) :
    parcelaN19 .literal d s = (parcelaN12 d s).map (fun p => (Fundo.garantiaDepositos, p.1, p.2)) := by
  unfold parcelaN19 parcelaN12
  split <;> simp

/-- The two readings of n.º 19 differ in who owes the advance, in every case of the transition period. -/
theorem n19_leituras_diferem (d : Date) (s : Cents) (h : d ≤ dt 2023 12 31) :
    parcelaN19 .literal d s ≠ parcelaN19 .corrigida d s := by
  unfold parcelaN19
  simp [h]

/-- The advance never exceeds EUR 10 000 nor the guaranteed deposit. -/
theorem parcela_limitada (d : Date) (s : Cents) (p : Cents × Nat) (h : parcelaN12 d s = some p) :
    p.1 ≤ eur 10000 ∧ p.1 ≤ s := by
  unfold parcelaN12 at h
  split at h
  · injection h with h'
    subst h'
    exact ⟨Int.min_le_right _ _, Int.min_le_left _ _⟩
  · simp at h

/-- A later extension never moves the deadline earlier. -/
theorem prorrogavel_nunca_antecipa (base ext : Date) (g : Bool) (dg : Date) (h : base ≤ ext) :
    base ≤ prorrogavel base ext g dg := by
  unfold prorrogavel
  split
  · exact h
  · exact Nat.le_refl _

/-- The two readings of the staggering duty differ: with the extension in force, in 2026 the literal date has passed
and the extended one has not. -/
theorem leituras_escalonamento_diferem :
    escalonamentoExigido (dt 2024 12 31) (dt 2026 1 1) false = false ∧
    escalonamentoExigido (dt 2028 12 31) (dt 2026 1 1) false = true := by decide

/-- The last working day of April is not always 30 April: in 2023 the 30th is a Sunday. -/
example : ultimoDiaUtilDoMes pt 2023 4 = some (dt 2023 4 28) := by decide +kernel

/-- A 30 April working day in 2026 is the last. -/
example : ultimoDiaUtilDoMes pt 2026 4 = some (dt 2026 4 30) := by decide +kernel

/-- Art. 7 n.º 3: the trigger (below two thirds) is stricter than being below the minimum, so there is a band between
two thirds and the minimum in which the level is not met and no duty to raise contributions arises. -/
theorem dever_implica_abaixo_do_minimo (r dep : Cents) (hdep : 0 ≤ dep) (h : bdpDeveFixarContribuicoes true r dep = true) :
    atingeNivelMinimo r dep = false := by
  unfold bdpDeveFixarContribuicoes atingeNivelMinimo geP at *
  simp only [Bool.true_and, decide_eq_true_eq, decide_eq_false_iff_not] at *
  have : 0 ≤ dep * 800 ∨ dep * 800 < 0 := by omg
  omg

/-- The band exists: resources of 70 % of the minimum level have not reached it, and no duty arises. -/
example : atingeNivelMinimo (eur 700) (eur 100000) = false ∧ bdpDeveFixarContribuicoes true (eur 700) (eur 100000) = false := by
  decide

/-- Art. 9 n.º 3: the contribution is never below the minimum. -/
theorem contribuicao_ge_minimo (taxa : Rate) (m : Cents) (s : List Cents) : m ≤ contribuicaoPeriodica taxa m s := by
  unfold contribuicaoPeriodica
  omg

/-- Art. 12: with no deposit exempt under n.º 2, nobody is guaranteed more than the limit. -/
theorem garantido_le_limite (cs : List Conta) (d : Date) (p : Nat) (h : ∀ c ∈ cs, isento c d = false) :
    garantidoDe cs d p ≤ limiteGarantia := by
  have key : somaPartes p d true cs = 0 := by
    induction cs with
    | nil => rfl
    | cons c cs ih =>
      unfold somaPartes
      have hc := h c (List.mem_cons_self ..)
      rw [hc, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]
      simp
  unfold garantidoDe
  rw [key]
  omg

/-- A EUR 200 000 joint account of two holders is fully guaranteed to each of them. -/
example : garantidoDe [{ titulares := [1, 2], saldoEuros := eur 200000 }] (dt 2026 1 1) 1 = eur 100000 ∧
    garantidoDe [{ titulares := [1, 2], saldoEuros := eur 200000 }] (dt 2026 1 1) 2 = eur 100000 := by decide

/-- The same EUR 200 000 in one holder's name is guaranteed only up to the limit. -/
example : garantidoDe [{ titulares := [1], saldoEuros := eur 200000 }] (dt 2026 1 1) 1 = eur 100000 := by decide

/-- Two accounts of the same holder are added before the limit is applied. -/
example : garantidoDe [{ titulares := [1], saldoEuros := eur 70000 }, { titulares := [1], saldoEuros := eur 70000 }]
    (dt 2026 1 1) 1 = eur 100000 := by decide

/-- A deposit in n.º 2 a) credited less than a year before is covered above the limit. -/
example : garantidoDe [{ titulares := [1], saldoEuros := eur 300000, creditadoEmCategoriaN2 := some (dt 2026 1 1) }]
    (dt 2026 6 1) 1 = eur 300000 := by decide

/-- ... and no longer after the year. -/
example : garantidoDe [{ titulares := [1], saldoEuros := eur 300000, creditadoEmCategoriaN2 := some (dt 2026 1 1) }]
    (dt 2027 6 1) 1 = eur 100000 := by decide

/-- Members of an association do not get a personal share of its deposits (n.º 4 g)). -/
example : garantidoDe [{ titulares := [1, 2], saldoEuros := eur 90000, associacao := some 99 }] (dt 2026 1 1) 1 = 0 := by decide

/-- Art. 12 n.º 5 and art. 15-B n.º 4 agree: if the transferred amount is at least the limit, nothing of the rest is
guaranteed; conversely if nothing of a positive rest is guaranteed, the transferred amount reached the limit. -/
theorem n12_5_coerente_com_15B_4 (t r : Cents) (hr : 0 < r) :
    garantidoAposResolucao t r = 0 ↔ semCreditoSobreOFundo t = true := by
  unfold garantidoAposResolucao semCreditoSobreOFundo limiteGarantia eur
  simp only [decide_eq_true_eq]
  omg

/-- The covered amount after a resolution never exceeds the limit less the transferred amount, nor the rest. -/
theorem garantido_apos_resolucao_limitado (t r : Cents) :
    garantidoAposResolucao t r ≤ r ∧ garantidoAposResolucao t r ≤ max 0 (limiteGarantia - t) := by
  unfold garantidoAposResolucao
  omg

/-- Art. 14-A: the preference order has no ties inside n.º 4: the n.º 4 deposits come after all the privileges of
n.ºs 1 to 3 and before the rest. -/
theorem n4_subordinado_aos_anteriores :
    prefere .depositoGarantido .depositoExcedenteDePessoaOuPME = true ∧
    prefere .creditoDoFundoPorAssistencia .depositoExcedenteDePessoaOuPME = true ∧
    prefere .despesasDeJustica .depositoGarantido = true ∧
    prefere .creditosLaborais .depositoGarantido = true ∧
    prefere .creditosFiscais .depositoGarantido = true ∧
    prefere .depositoExcedenteDePessoaOuPME .outroPrivilegiado = true := by decide

/-- The preference is irreflexive and transitive. -/
theorem prefere_irreflexiva (a : ClasseCredito) : prefere a a = false := by
  simp [prefere]

theorem prefere_transitiva (a b c : ClasseCredito) (h1 : prefere a b = true) (h2 : prefere b c = true) :
    prefere a c = true := by
  simp only [prefere, decide_eq_true_eq] at *
  omg

/-- The Fundo's own claim from an intervention ranks with the covered deposits (art. 15-B n.º 3). -/
theorem credito_intervencao_ao_nivel_dos_depositos (i : Cents) :
    grau (creditoDaIntervencao i).1 = grau .depositoGarantido := rfl

/-- The part with the n.º 4 privilege never exceeds the deposit. -/
theorem parte_n4_limitada (p s f : Bool) (d : Cents) (h : 0 ≤ d) : parteComPrivilegioN4 p s f d ≤ d := by
  unfold parteComPrivilegioN4 limiteGarantia eur
  split
  · split <;> omg
  · omg

/-- Art. 15-B n.º 2: with resources already at or below half the minimum level, only a zero intervention is allowed. -/
theorem so_zero_abaixo_de_metade (rec nivel i : Cents) (hi : 0 < i) (h : 2 * rec ≤ nivel)
    : intervencaoRespeitaMetade rec nivel i = false := by
  unfold intervencaoRespeitaMetade
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not]
  omg

/-- Art. 6 n.º 3: with three votes cast and none abstaining, the casting vote is never needed (the majority decides). -/
theorem voto_de_qualidade_so_com_abstencao :
    ∀ p m c : Voto, p ≠ .abstencao → m ≠ .abstencao → c ≠ .abstencao →
      ∃ b, deliberacao p m c = some b ∧
        (b = true ↔ ([p, m, c].filter (· == Voto.favor)).length ≥ 2) := by
  intro p m c hp hm hc
  cases p <;> cases m <;> cases c <;> simp_all [deliberacao]

/-- Art. 6 n.º 3: a tie is possible only with an abstention, and then the president's vote decides unless he abstains. -/
example : deliberacao .favor .contra .abstencao = some true := by decide
example : deliberacao .abstencao .contra .favor = none := by decide
example : deliberacao .contra .favor .abstencao = some false := by decide

/-- Art. 6 n.º 4: one signature does not bind the Fundo; two do. -/
example : obrigaSe (fun m => m == Membro.presidente) = false ∧
    obrigaSe (fun m => m == Membro.presidente || m == Membro.ministerio) = true := by decide

/-- Art. 5 n.ºs 12 and 13: notified exactly 30 days before the operation, the depositors' 90-day window ends 60 days
after it has taken effect. -/
example : resgateSemPenalizacaoAdmitido pt (dt 2026 1 1) (dt 2026 4 1) = true ∧
    resgateSemPenalizacaoAdmitido pt (dt 2026 1 1) (dt 2026 4 2) = false ∧
    notificacaoFusaoNoPrazo (dt 2026 1 1) (dt 2026 1 31) false = true := by decide +kernel

/-- 31 March 2024 was Easter Sunday: the report of art. 21 could be submitted on Monday. -/
example : relatorioApresentadoEmTempo pt 2024 (dt 2024 4 1) true = true := by decide +kernel

/-- Art. 4: an investment operation is not a deposit, but a pre-July-2014 certificate to an identified holder is. -/
example : eDeposito (Saldo.mk true true none false false true) = false := by decide
example : eDeposito (Saldo.mk true false (some (dt 2014 7 2)) true false false) = true := by decide

/-- Art. 14 n.º 7: the date of unavailability is the earlier of the two events. -/
theorem data_indisponibilidade_minimo (x y : Date) :
    dataIndisponibilidade (some x) (some y) = some (if y < x then y else x) := by
  simp [dataIndisponibilidade]
  split <;> simp_all

/-- Art. 14 n.º 7 a): a verification after the fifth working day from knowledge does not count, even
on the Saturday that follows a period ended on Friday 13 March. -/
example : verificacaoAlineaA pt true (dt 2026 3 2) (dt 2026 3 9) = some (dt 2026 3 9) := by
  decide +kernel
example : verificacaoAlineaA pt true (dt 2026 3 2) (dt 2026 3 10) = none := by decide +kernel
example : verificacaoAlineaA pt true (dt 2026 3 6) (dt 2026 3 14) = none := by decide +kernel

/-- Art. 14 n.º 1: seven working days. 2026-03-02 is a Monday; the seventh working day after is 2026-03-11. -/
example : reembolsoEmTempo pt false (dt 2026 3 2) (dt 2026 3 11) false = true ∧
    reembolsoEmTempo pt false (dt 2026 3 2) (dt 2026 3 12) false = false := by decide +kernel

/-- Art. 15-A n.º 5: special contributions are never transferred. -/
theorem so_especiais_nada_se_transfere (cs : List Contribuicao) (cessacao : Date) (t g : Cents)
    (h : ∀ c ∈ cs, c.especial = true) : contribuicoesATransferir cs cessacao t g = 0 := by
  unfold contribuicoesATransferir
  have : cs.filter (fun c => !c.especial && decide (menosAnos cessacao 1 ≤ c.data) && decide (c.data < cessacao)) = [] := by
    apply List.filter_eq_nil_iff.mpr
    intro c hc
    simp [h c hc]
  rw [this]
  simp [somaInt]

end Teoremas

end Law.Acts.Lei_23_A_2015.P001
