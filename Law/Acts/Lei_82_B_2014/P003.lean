import Law.Common
import Law.Prazos.Counting

/-!
# Lei 82-B/2014 (Orçamento do Estado para 2015), arts. 86 to 158, batch 003

## Articles formalized (Lei 82-B/2014 [corpo])
* art. 86 (suspension of passage to reserve, pré-aposentação or disponibilidade in 2015, exceptions, end for the armed forces).
* art. 87 (shares of the local authorities in State taxes: FEF, FSM, IRS; FSM purposes; freguesias subvention).
* art. 89 (plans to settle debts to multimunicipal entities; exclusion of judicial debts).
* art. 97 (0,1 % retention of the FEF), art. 98 (reduction of arrears, consignment of extra revenue, retention),
  art. 100 (variable IRS participation, duodécimos).
* arts. 117, 118, 119 (IAS, pension update suspension and freeze, 10 % unemployment-benefit increase).
* arts. 123, 124, 127, 128, 130 (leasing limit, advances of EU funds, State guarantees, balances of chapter 60,
  Greece).
* arts. 132 to 136 and 138 (net debt increase, housing finance, general conditions, foreign currency, floating debt,
  debt management).
* art. 139 (extraordinary State guarantees). It is in no batch; art. 127 n.º 1 depends on it.
* art. 141 (transfers to the autonomous regions), art. 154 (local authorities and the SNS), art. 156 (data exchange
  deadlines), art. 158 (redefinition of land use).

## Modelling choices and readings
* Money is integer cents (`Law.Cents`); `eur n` is `n` euros. Percentages of an amount are returned as `Law.scaled`
  values (10⁻⁵ cent), because the statute never says how to round.
* "Durante o ano de 2015", "em 2015": the date falls in calendar year 2015. "Final do exercício de 2016" is
  2016-12-31. "Final do 1.º semestre" is 2015-06-30.
* Facts that the statute leaves to judgment or to other acts (whether a debt is recognised by a final judgment,
  whether a guarantee strengthens competitiveness, the amount in another act) are `Bool` or amount inputs.
* Art. 86: the date of entry into force of the revised Estatuto dos Militares das Forças Armadas (n.º 3) is a
  parameter; "após a entrada em vigor" is read as strictly after that date. Persons outside the corps listed in
  n.º 1 are `Corpo.outro` and are never suspended.
* Periods and fixed dates for an act end on the next working day if the end is a Sunday or a holiday
  (DL 47344/1966 [anexo] art. 279 e)); a Saturday does not move. The 60 days of art. 158 n.º 2 are
  for a decision in an administrative procedure and count working days (CPA of 1991, art. 72 n.º 1
  b), and DL 4/2015 [anexo] art. 87 c) from 7 April 2015).
* Corpo de Deus, 5 October, 1 November and 1 December were not holidays from 2013 to 2015 (Lei
  23/2012 art. 10 n.º 1), so the periods are counted with `calendario`. Municipal holidays are not
  modelled.
* Art. 87 n.º 1 c): the transfer is the municipality's participation of 5 % (column 5 of map XIX)
  times the deliberated percentage over 5 %. The database only has the title of map XIX. The words
  "indicada na coluna 7" can go with "percentagem" or with "participação"; with the second, the
  amount to use is the one in column 7, and the calculation is the same.
* Art. 89 n.º 1: the 60 days are read as running from the entry into force of the law, 1 January
  2015 (art. 261 n.º 1); the article itself names no start. "não exceda um prazo superior a cinco
  anos" is read as: the agreement lasts at most 60 months.
* Art. 98 n.º 4: the increase in the transfers of art. 87 n.º 1 a) and c) is the increase of their sum over the sum
  forecast in Lei 83-C/2013, floored at zero. n.º 7: the limit of art. 39 of Lei 73/2013 bounds the retention from the
  State Budget transfers only; any excess falls on the IMI revenue, which is not computed. n.º 8: the contribution to
  the FAM is deducted from the total debt.
* Art. 118: only pensions listed in the Portaria 378-B/2013 and awarded before 2014-01-01 are frozen; a pension
  indexed to the pay of active workers is outside n.º 1 (n.º 2) and is subject to the pay cut, except those updated
  under art. 12 n.º 1 of DL 43/76, which therefore are neither frozen nor cut.
* Art. 119: the family conditions are those of n.º 1 and n.º 3. When a spouse stops being a holder,
  the other keeps the increase ("mantém-se") only if there was one before and the n.º 3 conditions
  hold. The 10 % applies to the daily amount. "Neste último caso" is read as governing both
  alternatives that follow it (`mantemN3`): they are conditions for who loses the unemployment
  benefit, and whoever loses the cessation-of-activity benefit leaves the increase to the other
  without more. In the other reading (`mantemN3Alt`) it governs only the subsequent social benefit.
  `Lei_114_2017/P030` (art. 123 n.º 3, the same words) makes the same choice.
* Art. 124 n.º 3: with the authorization of the minister the two ceilings of n.º 2 are pooled; without it each holds.
  n.º 4: advances made up to 2014 count against the ceilings.
* Art. 127: operations under n.º 2 are left out of the inputs; the Fundo de Resolução guarantees of n.º 8 count against
  the n.º 1 ceiling. The guarantees of art. 139 have their own ceiling, which adds to that of n.º 1.
* Art. 134 n.º 1 b): amortisations at maturity count at contractual value, anticipated ones at forecast market cost,
  and those the FRDP pays out of privatisation receipts count for nothing (n.º 2).
* Art. 154: the payment is for the whole period, not per month. The capitation model applies if the NIFs were not
  reported by 2015-04-30 (n.º 3 a)) or fewer NIFs than the workers registered on 2014-01-01 were reported (n.º 4).
  Art. 154 n.º 3 b) to g) (flows between DGAL and ACSS, invoicing, complaints, transitional transfers) are left out.
* Art. 156 n.º 2: "até ao fim do 2.º mês seguinte" is read as the last day of the second month after the month of
  the alteration.

## Findings
1. Art. 87 n.º 6: the subvention for the freguesias is fixed at 261 641 199 € and "inclui" four amounts (a to d) that
   add up to 262 117 416,31 €, which is 476 217,31 € more than the total (`art87_n6_soma_excede_total`). It depends
   on reading "inclui os seguintes montantes" as: the listed amounts are parts of the total (so their sum cannot
   exceed it). If the total were only a floor, or the amounts were not parts of it, there is no inconsistency.

## Observations that are not findings
* Art. 100: twelve equal duodécimos of 412 310 566 € cannot be exact in cents: the floor of a twelfth leaves 4 cents
  (`art100_duodecimos_deixam_4_centimos`); the statute does not say where they go.

## Left out
Art. 87 n.º 2 (source of the IRS transfer) and n.º 7 (annexed maps); art. 89 n.º 1 identification of the
entities; art. 97 destination of the receipt (DGAL own revenue); art. 98 n.º 3 beyond the extra amount as input;
art. 124 n.º 5 (regularisation at reimbursement by the EU); art. 127 n.º 7 (quarterly reporting to the Assembleia);
art. 138 n.º 3 (who may issue and subscribe debt); art. 154 n.º 3 b) to g) and n.º 6 (retention by the DGAL);
art. 158 n.º 1 content of the new land-use rules.
-/

namespace Law.Acts.Lei_82_B_2014.P003

open Law
open Law.Prazos (pt ccOpen ccEnd cpaEnd roll)

/-! ## Helpers -/

/-- The holidays that did not count from 2013 to 2015: Corpo de Deus, 5 October, 1 November and 1
December. Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01); they are back in Lei 7/2009
[anexo] art. 234 n.º 1 (vigor 2016-04-02). -/
def feriadoSuspenso (n : Nat) : Bool :=
  let d := Date.ofDays n
  decide (2013 ≤ d.y ∧ d.y ≤ 2015) &&
    (n == Law.Prazos.easter d.y + 60 || (d.m == 10 && d.d == 5) || (d.m == 11 && d.d == 1) ||
      (d.m == 12 && d.d == 1))

/-- The national calendar, without those holidays in 2013 to 2015. -/
def calendario : Law.Prazos.Cal :=
  { pt with hol := fun n => pt.hol n && !feriadoSuspenso n }

/-- The end of a period or a fixed date, passed from a Sunday or holiday to the next working day.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaFim (d : Date) : Date := Date.ofDays (roll (ccOpen calendario) d.toDays)

/-- Source: Lei 82-B/2014 [corpo] art. 261 n.º 1 (vigor 1900-01-01). Entry into force. -/
def entradaEmVigor : Date := ⟨2015, 1, 1⟩

/-- `n` euros in cents. -/
def eur (n : Int) : Cents := n * 100

/-- The last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- The last day of the month that is `k` months after the month of `d`. -/
def fimDoMesApos (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  fimDoMes (t / 12) (t % 12 + 1)

/-- The date falls in the calendar year 2015. -/
def em2015 (d : Date) : Bool := decide (d.y = 2015)

/-! ## Art. 86 — suspension of passage to reserve -/

/-- Corps listed in n.º 1, plus `outro` for everybody else. -/
inductive Corpo
  | forcasArmadas | gnr | psp | sef | pj | policiaMaritima | outroMilitarizado | guardaPrisional | outro
  deriving DecidableEq, Repr

/-- A passage to reserve, pré-aposentação or disponibilidade and the facts relevant to the exceptions. -/
structure Passagem where
  corpo : Corpo
  data : Date
  saudeAtestada : Bool
  limiteIdadeOuPermanencia : Bool
  condicoesLegaisReserva : Bool
  anosServico : Nat
  idade : Nat
  reestruturacao : Bool
  exclusaoPromocao : Bool
  /-- N.º 2 d): only "ao abrigo de regimes transitórios de passagem", for a subscriber of the CGA.
  -/
  condicoesJaReunidasNaEntrada : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 86 n.º 2 (vigor 1900-01-01). The exceptions a) to d) to the suspension. -/
def excecaoN2 (p : Passagem) : Bool :=
  p.saudeAtestada || p.limiteIdadeOuPermanencia ||
  (p.condicoesLegaisReserva && decide (36 ≤ p.anosServico) && decide (55 ≤ p.idade) && p.reestruturacao) ||
  p.exclusaoPromocao || p.condicoesJaReunidasNaEntrada

/-- Source: Lei 82-B/2014 [corpo] art. 86 n.º 3 (vigor 1900-01-01). The revised EMFA is in force strictly before `d`. -/
def revisaoEmVigor (revisaoEMFA : Option Date) (d : Date) : Bool :=
  match revisaoEMFA with
  | none => false
  | some r => decide (r < d)

/-- Source: Lei 82-B/2014 [corpo] art. 86 n.º 1 (vigor 1900-01-01). The passage is suspended: listed corps, in 2015,
no n.º 2 exception, and (n.º 3) not an armed-forces member after the revised statute enters into force. -/
def suspensa (revisaoEMFA : Option Date) (p : Passagem) : Bool :=
  decide (p.corpo ≠ Corpo.outro) && em2015 p.data && !excecaoN2 p &&
  !(decide (p.corpo = Corpo.forcasArmadas) && revisaoEmVigor revisaoEMFA p.data)

/-- After the revised EMFA enters into force no armed-forces passage is suspended (n.º 3). -/
theorem art86_fa_livre_apos_revisao (r : Date) (p : Passagem) (hc : p.corpo = Corpo.forcasArmadas)
    (h : r < p.data) : suspensa (some r) p = false := by
  simp [suspensa, revisaoEmVigor, hc, h]

/-- The end of the suspension in n.º 3 covers only the armed forces: the GNR stays suspended whatever happens to the EMFA. -/
theorem art86_gnr_nao_beneficia (r : Option Date) (p : Passagem) (hc : p.corpo = Corpo.gnr) :
    suspensa r p = suspensa none p := by
  simp [suspensa, revisaoEmVigor, hc]

/-- A passage outside 2015 is never suspended by this article. -/
theorem art86_so_2015 (r : Option Date) (p : Passagem) (h : p.data.y ≠ 2015) : suspensa r p = false := by
  simp [suspensa, em2015, h]

/-! ## Art. 87 — participation of the local authorities -/

/-- The three participations of n.º 1. -/
structure Participacoes where
  fef : Cents
  fsm : Cents
  irs : Cents

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 1 a) b) c) (vigor 1900-01-01). FEF, FSM and IRS participation for 2015. -/
def participacoes2015 : Participacoes :=
  ⟨eur 1726798036, eur 163497360, eur 467096081⟩

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 1 c) (vigor 1900-01-01); Lei 73/2013 [corpo] art. 26
n.os 1 e 2 (vigor 2019-01-01). Transfer to a municipality: its participation of 5 % times the
deliberated percentage (milli-percent) over 5 % (result in 10⁻⁵ cent). The caller must give at most
5000, the 5 % of that art. 26 n.º 1: the definition does not check it. -/
def transferenciaIRSMunicipio (participacao : Cents) (percentagemDeliberada : Rate) : Int :=
  scaled participacao (20 * percentagemDeliberada)

/-- A participation of 1 000 000 €: the full 5 % transfers all of it, and 2,5 % transfers half. -/
example :
    transferenciaIRSMunicipio (eur 1000000) 5000 = scaled (eur 1000000) 100000 ∧
    transferenciaIRSMunicipio (eur 1000000) 2500 = scaled (eur 500000) 100000 := by
  decide

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 3 (vigor 1900-01-01). The IRS adjustments (2013 versus 2014 net tax)
are made in the 2015 budget period. -/
def acertoIRSNoPeriodo (d : Date) : Bool := em2015 d

/-- Uses of the FSM named in n.º 4. -/
inductive UsoFSM
  | educacaoPreEscolar | ensinoBasico1Ciclo | transporteEscolar3Ciclo | outro
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 4 (vigor 1900-01-01). In 2015 the FSM is for pre-school and first-cycle
education and for 3rd-cycle school transport only. -/
def fsmFinanciavel (u : UsoFSM) : Bool := u != UsoFSM.outro

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 5 (vigor 1900-01-01). Deadline to prove eligible FSM spending to the
CCDR: the last day of quarter `q` (1 to 4) of year `ano`. -/
def prazoDemonstracaoFSM (ano q : Nat) : Date := passaFim (fimDoMes ano (3 * q))

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 6 a) b) c) d) (vigor 1900-01-01). The four amounts that the
freguesias subvention "inclui", in cents (c is 68 507 242,31 €). -/
def freguesiasComponentes : List Cents :=
  [eur 184038450, eur 3067931, 6850724231, eur 6503793]

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 6 d) (vigor 1900-01-01). The amounts of d) are asked
from the DGAL "até ao final do 1.º trimestre de 2015". -/
def pedidoFreguesiaEmTempo (pedido : Date) : Bool := decide (pedido ≤ passaFim ⟨2015, 3, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 6 (vigor 1900-01-01). Global subvention for the freguesias in 2015. -/
def freguesiasTotal : Cents := eur 261641199

/-- Source: Lei 82-B/2014 [corpo] art. 87 n.º 6 (vigor 1900-01-01). The total "inclui" the listed amounts: their sum
does not exceed it. -/
def freguesiasConsistente : Bool := decide (freguesiasComponentes.sum ≤ freguesiasTotal)

/-- Finding: the four listed amounts exceed the total they are said to be included in, by 476 217,31 €. -/
theorem art87_n6_soma_excede_total :
    freguesiasConsistente = false ∧ freguesiasComponentes.sum - freguesiasTotal = 47621731 := by
  decide

/-! ## Art. 89 — settlement of debts of local authorities -/

/-- Source: Lei 82-B/2014 [corpo] art. 89 n.º 1 (vigor 1900-01-01). Last day to hand in the
settlement plan: 60 days, read as running from the entry into force. -/
def prazoPlanoRegularizacao : Date := Date.ofDays (ccEnd calendario entradaEmVigor.toDays 60)

/-- The 60th day is a Monday. -/
example : prazoPlanoRegularizacao = ⟨2015, 3, 2⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 89 n.º 1 (vigor 1900-01-01). A local authority with overdue
debt to the entities described hands in a plan in time, for an agreement of at most five years. -/
def planoRegularizacaoConforme (dividaVencida : Bool) (entrega : Option Date)
    (acordoMeses : Nat) : Bool :=
  !dividaVencida ||
  (match entrega with
   | none => false
   | some e => decide (e ≤ prazoPlanoRegularizacao)) && decide (acordoMeses ≤ 60)

/-- Source: Lei 82-B/2014 [corpo] art. 89 n.º 2 (vigor 1900-01-01). Agreements with creditors to pay debts recognised
in a final judgment are excluded from art. 49 n.º 7 c) of Lei 73/2013; every other agreement stays under it. -/
def sujeitoAoArt49n7cLei73 (dividaReconhecidaPorSentencaTransitada : Bool) : Bool :=
  !dividaReconhecidaPorSentencaTransitada

/-! ## Arts. 97, 98, 100 — retention, arrears, variable IRS -/

/-- Source: Lei 82-B/2014 [corpo] art. 97 (vigor 1900-01-01). 0,1 % (100 milli-percent) of the FEF of each mainland
municipality is retained, as own revenue of the DGAL (result in 10⁻⁵ cent). -/
def retencaoFEF (continente : Bool) (fef : Cents) : Int :=
  if continente then scaled fef 100 else 0

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 1 (vigor 1900-01-01). Local sub-sector entities cut, beyond PAEL, at least
10 % of the arrears over 90 days recorded in September 2014 by the end of 2015. -/
def cumpreReducaoN1 (base reducaoAlemPAEL : Cents) (data : Date) : Bool :=
  decide (10 * base ≤ 100 * reducaoAlemPAEL) && decide (data ≤ ⟨2015, 12, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 2 e n.º 3 (vigor 1900-01-01). Municipalities cut at least 5 % of that base
by 2015-06-30, plus the reduction that follows from art. 2 of Lei 75/2014 (`extraLei75`, an input). -/
def cumpreReducaoMunicipios (base reducao extraLei75 : Cents) (data : Date) : Bool :=
  decide (5 * base + 100 * extraLei75 ≤ 100 * reducao) && decide (data ≤ ⟨2015, 6, 30⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 4 (vigor 1900-01-01). Extra revenue to be consigned: the increase of the
art. 87 n.º 1 a) and c) transfers over those forecast in Lei 83-C/2013 (floored at zero) plus the IMI increase. -/
def receitaConsignada (fef irs fefPrevisto irsPrevisto aumentoIMI : Cents) : Cents :=
  max 0 ((fef + irs) - (fefPrevisto + irsPrevisto)) + aumentoIMI

/-- The uses open to the consigned revenue. -/
inductive Finalidade
  | capitalizacaoFAM | dividasFornecedoresAgo2014 | reducaoDividaMLP | antecipacaoContribuicaoFAM | outra
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 4 e n.º 5 (vigor 1900-01-01). The three uses of n.º 4; and (n.º 5) early FAM
contributions, only for a municipality that meets the total-debt limit of art. 52 of Lei 73/2013. -/
def finalidadePermitida (cumpreLimiteDivida : Bool) : Finalidade → Bool
  | .capitalizacaoFAM => true
  | .dividasFornecedoresAgo2014 => true
  | .reducaoDividaMLP => true
  | .antecipacaoContribuicaoFAM => cumpreLimiteDivida
  | .outra => false

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 6 (vigor 1900-01-01). The AT tells the municipalities and the DGAL the IMI
increase by 2015-07-31. -/
def atComunicaEmTempo (d : Date) : Bool := decide (d ≤ ⟨2015, 7, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 7 (vigor 1900-01-01). On default, the retention from State Budget transfers
equals the missing amount up to the art. 39 limit of Lei 73/2013 (`limite`, an input). -/
def retencaoOE (valorEmFalta limite : Cents) : Cents := min valorEmFalta limite

/-- Source: Lei 82-B/2014 [corpo] art. 98 n.º 8 (vigor 1900-01-01). The FAM contribution does not count for the total
debt limit of art. 52 n.º 1 of Lei 73/2013. -/
def dividaParaLimite (dividaTotal contribuicaoFAM : Cents) : Cents := dividaTotal - contribuicaoFAM

/-- The retention never exceeds the legal limit nor the amount in default. -/
theorem retencaoOE_limitada (f l : Cents) : retencaoOE f l ≤ f ∧ retencaoOE f l ≤ l := by
  exact ⟨Int.min_le_left _ _, Int.min_le_right _ _⟩

/-- Source: Lei 82-B/2014 [corpo] art. 100 n.º 1 (vigor 1900-01-01). Transfer for the variable IRS participation. -/
def transferenciaIRSVariavel : Cents := eur 412310566

/-- Source: Lei 82-B/2014 [corpo] art. 100 n.º 2 (vigor 1900-01-01). Transferred in duodécimos, each by day 15 of month
`mes` (1 to 12) of the budget year `ano`. -/
def prazoDuodecimo (ano mes : Nat) : Date := passaFim ⟨ano, mes, 15⟩

/-- In 2015, day 15 is a Sunday in February, March and November and a holiday, on a Saturday, in
August. -/
example :
    (List.range 12).map (fun m => (prazoDuodecimo 2015 (m + 1)).d) =
      [15, 16, 16, 15, 15, 15, 15, 17, 15, 15, 16, 15] := by
  decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 100 n.º 2 (vigor 1900-01-01). One duodécimo in whole cents (floor). -/
def duodecimoBase : Cents := transferenciaIRSVariavel / 12

/-- Twelve whole-cent duodécimos fall 4 cents short of the amount: the article does not say where they go. -/
theorem art100_duodecimos_deixam_4_centimos : 12 * duodecimoBase + 4 = transferenciaIRSVariavel := by
  decide

/-! ## Arts. 117, 118, 119 — IAS, pensions, unemployment benefit -/

/-- Source: Lei 82-B/2014 [corpo] art. 117 a) (vigor 1900-01-01). IAS kept at 419,22 € (art. 3 DL 323/2009). -/
def ias2015 : Cents := 41922

/-- Update regimes named in art. 117. -/
inductive RegimeAtualizacao
  | iasAnual | pensoesSegurancaSocial | pensoesProtecaoConvergente
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 117 a) b) c) (vigor 1900-01-01). The three update regimes are suspended during
2015. -/
def atualizacaoSuspensa (_ : RegimeAtualizacao) (ano : Nat) : Bool := decide (ano = 2015)

/-- Source: Lei 82-B/2014 [corpo] art. 117 a) (vigor 1900-01-01). The IAS in force in `ano`; `atualizado` is the value the
annual regime would give. In 2015 it is 419,22 €. -/
def iasEmVigor (ano : Nat) (atualizado : Cents) : Cents := if ano = 2015 then ias2015 else atualizado

/-- Social-security scheme of a pension. -/
inductive RegimePensao | segurancaSocial | cga | outro
  deriving DecidableEq, Repr

/-- Kinds excepted from the freeze by n.º 3. -/
inductive ExcecaoN3
  | minimoRGCarreiraInferior15 | minimoCGAAte18Anos | regimeEspecialAgricola | naoContributivo
  | transitoriosAgricolas | incapacidadePermanente | morteDoencaProfissional | complementoDependencia
  deriving DecidableEq, Repr

/-- A pension, subsidy or complement. -/
structure Pensao where
  regime : RegimePensao
  naPortaria378B : Bool
  atribuicao : Date
  indexadaARemuneracaoDeAtivos : Bool
  atualizadaPorArt12DL43_76 : Bool
  excecaoN3 : Option ExcecaoN3

/-- Source: Lei 82-B/2014 [corpo] art. 118 n.º 1 a) b) n.º 2 e n.º 3 (vigor 1900-01-01). The pension is not updated in
`ano`: 2015, social security or CGA, listed in the Portaria, awarded before 2014-01-01, not indexed to active pay, not
in an n.º 3 exception. -/
def congelada (p : Pensao) (ano : Nat) : Bool :=
  decide (ano = 2015) && (p.regime == RegimePensao.segurancaSocial || p.regime == RegimePensao.cga) &&
  p.naPortaria378B && decide (p.atribuicao < ⟨2014, 1, 1⟩) &&
  !p.indexadaARemuneracaoDeAtivos && p.excecaoN3.isNone

/-- Source: Lei 82-B/2014 [corpo] art. 118 n.º 2 (vigor 1900-01-01). A pension indexed to active pay
takes the cut "prevista na presente lei", so in 2015, unless updated under art. 12 n.º 1 of DL
43/76. -/
def sujeitaAReducaoRemuneratoria (p : Pensao) (ano : Nat) : Bool :=
  decide (ano = 2015) && p.indexadaARemuneracaoDeAtivos && !p.atualizadaPorArt12DL43_76

/-- An indexed pension updated under art. 12 DL 43/76 is neither frozen nor cut. -/
theorem art118_dl43_nem_congelada_nem_reduzida (p : Pensao) (ano : Nat)
    (hi : p.indexadaARemuneracaoDeAtivos = true) (hd : p.atualizadaPorArt12DL43_76 = true) :
    congelada p ano = false ∧ sujeitaAReducaoRemuneratoria p ano = false := by
  simp [congelada, sujeitaAReducaoRemuneratoria, hi, hd]

/-- A pension awarded on or after 2014-01-01 is not frozen by n.º 1. -/
theorem art118_atribuida_em_2014_livre (p : Pensao) (ano : Nat) (h : ¬ p.atribuicao < ⟨2014, 1, 1⟩) :
    congelada p ano = false := by
  simp [congelada, h]

/-- A pension indexed to active pay is never both frozen and cut: the two outcomes are exclusive. -/
theorem art118_congelada_nao_reduzida (p : Pensao) (ano : Nat) (h : congelada p ano = true) :
    sujeitaAReducaoRemuneratoria p ano = false := by
  simp [congelada] at h
  simp [sujeitaAReducaoRemuneratoria, h.1.2]

/-- Situation of the other member of a couple, for art. 119 n.º 1 a) and n.º 3. -/
inductive SituacaoConjuge
  | titular
  /-- Lost the unemployment benefit and got the subsequent social one. -/
  | cessouComSubsidioSocialSubsequente
  /-- Lost either benefit, is still unemployed and gets nothing for it. -/
  | cessouEmDesempregoSemPrestacao
  /-- Lost the unemployment benefit in any other way. -/
  | cessouDesempregoOutra
  /-- Lost the cessation-of-activity benefit in any other way, for example back at work. -/
  | cessouAtividadeOutra
  deriving DecidableEq, Repr

/-- Household of the holder. -/
inductive Agregado
  /-- `jaMajorado`: the holder had the increase when the partner stopped being a holder. -/
  | casal (conjuge : SituacaoConjuge) (filhosACargo jaMajorado : Bool)
  | monoparental (recebePensaoAlimentos : Bool)
  | outro

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 3 (vigor 1900-01-01). When the partner stopped being
a holder, whether the other keeps the increase: «neste último caso» governs both alternatives. -/
def mantemN3 : SituacaoConjuge → Bool
  | .cessouComSubsidioSocialSubsequente => true
  | .cessouEmDesempregoSemPrestacao => true
  | .cessouAtividadeOutra => true
  | _ => false

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 3 (vigor 1900-01-01). The other reading: «neste
último caso» governs only the subsequent social benefit, and whoever loses either benefit in any
other way must be unemployed and get nothing for it. -/
def mantemN3Alt : SituacaoConjuge → Bool
  | .cessouComSubsidioSocialSubsequente => true
  | .cessouEmDesempregoSemPrestacao => true
  | _ => false

/-- The readings part when the cessation-of-activity benefit ended in any other way. -/
theorem mantemN3_leituras_diferem (c : SituacaoConjuge) :
    mantemN3 c ≠ mantemN3Alt c ↔ c = .cessouAtividadeOutra := by
  cases c <;> decide

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 1 a) b) e n.º 3 (vigor 1900-01-01). Household
condition: a couple with children where the partner also holds, or (n.º 3) stopped holding under
the n.º 3 conditions while the increase was being paid; or a lone parent who gets no court-ordered
alimony. -/
def condicaoAgregado : Agregado → Bool
  | .casal c filhos jaMajorado =>
      filhos && (c == SituacaoConjuge.titular || jaMajorado && mantemN3 c)
  | .monoparental alimentos => !alimentos
  | .outro => false

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 6 (vigor 1900-01-01). Who is covered in time: receiving at the entry into
force, request pending at that date, or request lodged while the norm is in force (`entrada` to `fim`). -/
def abrangidoNoTempo (entrada fim : Date) (recebiaNaEntrada pendenteNaEntrada : Bool) (requerimento : Option Date) : Bool :=
  recebiaNaEntrada || pendenteNaEntrada ||
  (match requerimento with
   | none => false
   | some r => decide (entrada ≤ r) && decide (r ≤ fim))

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 1 a) b) n.º 2 e n.º 5 (vigor 1900-01-01). The holder gets the increase
if the household condition holds, a request with proof was made, and the holder is covered in time. -/
def temMajoracao (a : Agregado) (requerimentoComProva abrangido : Bool) : Bool :=
  condicaoAgregado a && requerimentoComProva && abrangido

/-- Source: Lei 82-B/2014 [corpo] art. 119 n.º 1 e n.º 2 (vigor 1900-01-01). The daily amount increased by 10 %
(110 000 milli-percent of it; result in 10⁻⁵ cent), for each beneficiary in a couple. -/
def montanteDiarioMajorado (base : Cents) : Int := scaled base 110000

/-- A lone parent who receives court-ordered alimony does not get the increase. -/
theorem art119_alimentos_excluem (r a : Bool) : temMajoracao (.monoparental true) r a = false := by
  simp [temMajoracao, condicaoAgregado]

/-- A couple with no dependent children never gets it, whatever the partner's situation. -/
theorem art119_casal_sem_filhos (c : SituacaoConjuge) (j r a : Bool) :
    temMajoracao (.casal c false j) r a = false := by
  simp [temMajoracao, condicaoAgregado]

/-- N.º 3 keeps an increase that existed; it does not give a new one. -/
theorem art119_n3_so_mantem (c : SituacaoConjuge) (f r a : Bool)
    (h : c ≠ SituacaoConjuge.titular) : temMajoracao (.casal c f false) r a = false := by
  simp [temMajoracao, condicaoAgregado, h]

/-! ## Arts. 123, 124, 127, 128, 130 — limits and authorizations -/

/-- Source: Lei 82-B/2014 [corpo] art. 123 (vigor 1900-01-01). Leasing instalments authorized up to 96 838 000 €. -/
def locacaoDentroDoLimite (encargos : Cents) : Bool := decide (encargos ≤ eur 96838000)

/-- Source: Lei 82-B/2014 [corpo] art. 124 n.º 1 e n.º 7 (vigor 1900-01-01). The Treasury operations and the active
operations of the IGFSS are settled by the end of the 2016 budget year. -/
def regularizadaEmTempo (d : Date) : Bool := decide (d ≤ ⟨2016, 12, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 124 n.º 2 n.º 3 e n.º 4 (vigor 1900-01-01). Advances outstanding (those made up to
2014 included) respect 1 800 M€ (FEDER, FSE, FC, initiatives) and 430 M€ (FEOGA, FEADER, IFOP, FEAMP, FEP); with the
authorization of the minister the two ceilings are pooled. -/
def antecipacoesDentroDoLimite (a b : Cents) (compensacaoAutorizada : Bool) : Bool :=
  (decide (a ≤ eur 1800000000) && decide (b ≤ eur 430000000)) ||
  (compensacaoAutorizada && decide (a + b ≤ eur 2230000000))

/-- Source: Lei 82-B/2014 [corpo] art. 124 n.º 6 (vigor 1900-01-01). Advances on EU transfers for the ESF backed by
social-security funds, counted since 2007, stay at or below 342 M€. -/
def antecipacoesFSEDentroDoLimite (acumuladoDesde2007 : Cents) : Bool := decide (acumuladoDesde2007 ≤ eur 342000000)

/-- Pooling the ceilings never allows more than the sum of the two limits. -/
theorem art124_compensacao_limitada (a b : Int) (h : antecipacoesDentroDoLimite a b true = true) :
    a + b ≤ eur 2230000000 := by
  simp [antecipacoesDentroDoLimite, eur] at h ⊢
  rcases h with ⟨h1, h2⟩ | h
  · exact Int.add_le_add h1 h2
  · exact h

/-- Net annual flows of guarantees in 2015, in cents, by the ceiling that governs them. -/
structure Garantias2015 where
  gerais : Int
  fundoResolucao : Int
  seguroCredito : Int
  contragarantia : Int
  contragarantiaReforcaCompetitividade : Bool
  outrasPessoasPublicas : Int
  igfss : Int
  igfssReforcaSolidariedade : Bool
  /-- Art. 139. -/
  extraordinarias : Int
  /-- Art. 139 n.º 1: «para reforço da estabilidade financeira e da disponibilidade de liquidez nos
  mercados financeiros». -/
  extraordinariasParaEstabilidadeELiquidez : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 127 n.º 1 a n.º 6 e n.º 8 (vigor 2015-12-31). State guarantees in 2015: general
and Fundo de Resolução together at most 3 000 M€; credit insurance at most 1 000 M€ on top; Fundo de Contragarantia
Mútuo at most 127 M€ on top and only to strengthen competitiveness; other public bodies 860 M€; IGFSS 100 M€ and only
to strengthen solidarity. -/
def garantiasDentroDosLimites (g : Garantias2015) : Prop :=
  g.gerais + g.fundoResolucao ≤ eur 3000000000 ∧
  g.seguroCredito ≤ eur 1000000000 ∧
  g.contragarantia ≤ eur 127000000 ∧ (0 < g.contragarantia → g.contragarantiaReforcaCompetitividade = true) ∧
  g.outrasPessoasPublicas ≤ eur 860000000 ∧
  g.igfss ≤ eur 100000000 ∧ (0 < g.igfss → g.igfssReforcaSolidariedade = true)

/-- Source: Lei 82-B/2014 [corpo] art. 139 n.º 1 e n.º 2 (vigor 1900-01-01). Extraordinary
guarantees in 2015: at most 24 670 M€, which "acresce ao limite fixado no n.º 1 do artigo 127.º",
and only for financial stability and liquidity. -/
def extraordinariasDentroDoLimite (g : Garantias2015) : Prop :=
  g.extraordinarias ≤ eur 24670000000 ∧
  (0 < g.extraordinarias → g.extraordinariasParaEstabilidadeELiquidez = true)

/-- Outside the operations of art. 127 n.º 2, the State cannot guarantee more than 28 797 M€ in
2015: 4 127 M€ under art. 127 (3 000 + 1 000 + 127) and 24 670 M€ under art. 139. -/
theorem teto_garantias_do_estado (g : Garantias2015) (h : garantiasDentroDosLimites g)
    (hx : extraordinariasDentroDoLimite g) :
    g.gerais + g.fundoResolucao + g.seguroCredito + g.contragarantia + g.extraordinarias ≤
      eur 28797000000 := by
  obtain ⟨h1, h2, h3, -⟩ := h
  obtain ⟨hx, -⟩ := hx
  unfold eur at *
  omega

/-- A spending of a chapter-60 balance. -/
structure SaldoCap60 where
  rubricaElegivel : Bool
  capitulo60Financas : Bool
  orcamento2015 : Bool
  pagamentoAte : Date
  obrigacaoConstituidaEm : Date
  quantiaConhecidaOuEstimavelEm31Dez2015 : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 128 n.º 1 (vigor 1900-01-01). A balance (transfers, subsidies, financial assets, other
current expenses) of chapter 60 of the 2015 Budget may pay an expense payable by 2016-02-15, if the obligation arose by
2015-12-31 and the amount was then known or estimable. -/
def saldoUtilizavel (s : SaldoCap60) : Bool :=
  s.rubricaElegivel && s.capitulo60Financas && s.orcamento2015 && decide (s.pagamentoAte ≤ ⟨2016, 2, 15⟩) &&
  decide (s.obrigacaoConstituidaEm ≤ ⟨2015, 12, 31⟩) && s.quantiaConhecidaOuEstimavelEm31Dez2015

/-- Source: Lei 82-B/2014 [corpo] art. 128 n.º 2 (vigor 1900-01-01). The special account is closed by 2016-02-15. -/
def contaEspecialEncerradaEmTempo (d : Date) : Bool := decide (d ≤ ⟨2016, 2, 15⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 130 (vigor 1900-01-01). The Greek programme share is at most 98,6 M€. -/
def quotaGreciaDentroDoLimite (montante : Cents) : Bool := decide (montante ≤ eur 98600000)

/-! ## Arts. 132 to 138 — public debt -/

/-- Source: Lei 82-B/2014 [corpo] art. 132 n.º 1 e n.º 2 (vigor 2015-12-31). The ceiling of the increase of net direct global
debt: 10 855 M€ plus the advance financing that the law admits (`antecipacao`, an input). -/
def limiteEndividamentoLiquido (antecipacao : Cents) : Cents := eur 10855000000 + antecipacao

/-- Uses of the IHRU loans named in art. 133 n.º 1 b). -/
inductive UsoIHRU
  | reabilitacaoUrbanaMunicipios | reabilitarParaArrendar | parqueDegradadoProprio | outro
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 133 n.º 1 a) b) (vigor 1900-01-01). The IHRU borrows at most 50 M€ for its active
operations, and applies earlier loans only to the listed rehabilitation uses. -/
def ihruEmprestimoDentroDoLimite (montante : Cents) : Bool := decide (montante ≤ eur 50000000)

/-- Source: Lei 82-B/2014 [corpo] art. 133 n.º 1 b) (vigor 1900-01-01). Permitted uses of the earlier IHRU loans. -/
def usoIHRUPermitido (u : UsoIHRU) : Bool := u != UsoIHRU.outro

/-- Source: Lei 82-B/2014 [corpo] art. 133 n.º 2 (vigor 1900-01-01). The IHRU loans count towards the global limit of art. 132. -/
def dentroDoLimiteGlobal (outrasEmissoes ihru antecipacao : Cents) : Bool :=
  decide (outrasEmissoes + ihru ≤ limiteEndividamentoLiquido antecipacao)

/-- Source: Lei 82-B/2014 [corpo] art. 133 n.º 3 (vigor 1900-01-01). Urban rehabilitation loans under n.º 1 b) mature
in at most 30 years. -/
def prazoReabilitacaoValido (anos : Nat) : Bool := decide (anos ≤ 30)

/-- An amortisation of public debt in the year. -/
structure Amortizacao where
  noVencimento : Bool
  valorContratual : Cents
  custoMercado : Cents
  pagaPeloFRDPComPrivatizacoes : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 134 n.º 1 b) e n.º 2 (vigor 1900-01-01). What an amortisation adds to the borrowing
ceiling: nothing if the FRDP pays it from privatisation receipts; contractual value if at maturity; else forecast market
cost. -/
def amortizacaoContada (a : Amortizacao) : Cents :=
  if a.pagaPeloFRDPComPrivatizacoes then 0
  else if a.noVencimento then a.valorContratual else a.custoMercado

/-- Source: Lei 82-B/2014 [corpo] art. 134 n.º 1 (vigor 1900-01-01). Ceiling of the proceeds (net of gains and losses) of
loans and other debt operations: the art. 132 limit plus the counted amortisations plus the market cost of other
operations that reduce debt. -/
def limiteEmissao (antecipacao : Cents) (amortizacoes : List Amortizacao) (outrasReducoes : Cents) : Cents :=
  limiteEndividamentoLiquido antecipacao + (amortizacoes.map amortizacaoContada).sum + outrasReducoes

/-- Source: Lei 82-B/2014 [corpo] art. 134 n.º 3 (vigor 1900-01-01). Loans and debt operations mature in at most 50 years. -/
def prazoEmissaoValido (anos : Nat) : Bool := decide (anos ≤ 50)

/-- Debt that the FRDP pays out of privatisation receipts raises the ceiling by nothing, whatever its value. -/
theorem art134_frdp_nao_conta (a : Amortizacao) (h : a.pagaPeloFRDPComPrivatizacoes = true) :
    amortizacaoContada a = 0 := by
  simp [amortizacaoContada, h]

/-- A liability in foreign currency (or in euro) with its hedging status. -/
structure Responsabilidade where
  valor : Cents
  emMoedaDiferenteDoEuro : Bool
  riscoCambialCoberto : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 135 n.º 2 (vigor 1900-01-01). Foreign exchange exposure: the liabilities (derivatives
tied to loans included) in a currency other than the euro whose exchange risk is not covered. -/
def exposicaoCambial (rs : List Responsabilidade) : Cents :=
  (rs.map fun r => if r.emMoedaDiferenteDoEuro && !r.riscoCambialCoberto then r.valor else 0).sum

/-- Source: Lei 82-B/2014 [corpo] art. 135 n.º 1 (vigor 1900-01-01). At every moment the exposure is at most 15 % of the
total direct public debt of the State. -/
def exposicaoDentroDoLimite (dividaDireta : Cents) (rs : List Responsabilidade) : Bool :=
  decide (100 * exposicaoCambial rs ≤ 15 * dividaDireta)

/-- Source: Lei 82-B/2014 [corpo] art. 136 (vigor 1900-01-01). Floating debt: the live issues at any moment total at most
20 000 M€. -/
def dividaFlutuanteDentroDoLimite (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ eur 20000000000)

/-- Debt management operations of art. 138. -/
inductive OperacaoGestaoDivida
  | substituicaoModalidades | reforcoAmortizacao | pagamentoAntecipado | conversao
  | reporteTitulosDivida | colateralDerivados
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 138 n.º 1 e n.º 2 (vigor 1900-01-01). All operations are authorized to the minister
of finance; only repos and collateral for derivatives (n.º 2) are delegable. -/
def delegavel : OperacaoGestaoDivida → Bool
  | .reporteTitulosDivida => true
  | .colateralDerivados => true
  | _ => false

/-- Source: Lei 82-B/2014 [corpo] art. 138 n.º 4 (vigor 1900-01-01). The extra net debt needed for the n.º 3 operations is
at most 1 500 M€. -/
def acrescimoOperacoesN3DentroDoLimite (acrescimo : Cents) : Bool := decide (acrescimo ≤ eur 1500000000)

/-! ## Art. 141 — autonomous regions -/

/-- The autonomous regions. -/
inductive Regiao | acores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 141 n.º 1 (vigor 1900-01-01). Transfers under art. 48 of LO 2/2013. -/
def transferenciaArt48 : Regiao → Cents
  | .acores => eur 179259793
  | .madeira => eur 171681560

/-- Source: Lei 82-B/2014 [corpo] art. 141 n.º 2 (vigor 1900-01-01). Transfers under art. 49 of LO 2/2013. -/
def transferenciaArt49 : Regiao → Cents
  | .acores => eur 71703917
  | .madeira => eur 0

/-- Source: Lei 82-B/2014 [corpo] art. 141 n.º 1 n.º 2 e n.º 3 (vigor 1900-01-01). Total for the region in 2015; every
adjustment due up to the end of 2015 is already inside it, so none is added (`acertoDevido` is ignored). -/
def totalTransferido (r : Regiao) (acertoDevido : Cents) : Cents :=
  transferenciaArt48 r + transferenciaArt49 r + 0 * acertoDevido

/-- Source: Lei 82-B/2014 [corpo] art. 141 n.º 4 (vigor 1900-01-01). The amounts may be altered for regional-GDP data updated
until the end of 2014. -/
def podeAlterarPorPIB (dataAtualizacao : Date) : Bool := decide (dataAtualizacao ≤ ⟨2014, 12, 31⟩)

/-- Adjustments never raise the total of the n.º 3 transfers. -/
theorem art141_acertos_nao_acrescem (r : Regiao) (a b : Cents) : totalTransferido r a = totalTransferido r b := by
  simp [totalTransferido]

/-! ## Art. 154 — local authorities and the SNS -/

/-- A local authority, for the purposes of art. 154. -/
structure Autarquia where
  encargosSNS2014 : Cents
  trabalhadoresSIIAL2014 : Nat
  nifsReportados : Nat
  reportouEm : Option Date

/-- Source: Lei 82-B/2014 [corpo] art. 154 n.º 1 (vigor 1900-01-01). From 2015-01-01 to 2015-06-30 the authority pays the ACSS
50 % of the amount allotted in 2014 (result in 10⁻⁵ cent). -/
def pagamentoPrimeiroSemestre (a : Autarquia) : Int := scaled a.encargosSNS2014 50000

/-- Source: Lei 82-B/2014 [corpo] art. 154 n.º 3 a) e n.º 4 (vigor 1900-01-01). The capitation model applies if the NIFs
were not reported by 2015-04-30, or fewer NIFs than the workers registered on 2014-01-01 were reported. -/
def aplicaCapitacao (a : Autarquia) : Bool :=
  (match a.reportouEm with
   | none => true
   | some d => decide (⟨2015, 4, 30⟩ < d)) ||
  decide (a.nifsReportados < a.trabalhadoresSIIAL2014)

/-- Source: Lei 82-B/2014 [corpo] art. 154 n.º 2 n.º 4 e n.º 5 (vigor 1900-01-01). From 2015-07-01: the effective costs, or
under capitation the number of workers times 31,22 % of the INE per-capita cost of the SNS (result in 10⁻⁵ cent). -/
def pagamentoAPartirDeJulho (a : Autarquia) (custoEfetivo custoPerCapitaINE : Cents) : Int :=
  if aplicaCapitacao a then scaled (a.trabalhadoresSIIAL2014 * custoPerCapitaINE) 31220
  else scaled custoEfetivo 100000

/-- Reporting fewer NIFs than registered workers means capitation, even if reported on time. -/
theorem art154_menos_nifs_capitacao (a : Autarquia) (h : a.nifsReportados < a.trabalhadoresSIIAL2014) :
    aplicaCapitacao a = true := by
  simp [aplicaCapitacao, h]

/-! ## Arts. 156 and 158 — deadlines -/

/-- Source: Lei 82-B/2014 [corpo] art. 156 n.º 1 (vigor 1900-01-01). Social security and CGA send the AT, by the end of
February of year `anoEnvio`, the benefits paid in the previous year. -/
def prazoEnvioPrestacoes (anoEnvio : Nat) : Date := passaFim (fimDoMes anoEnvio 2)

/-- Source: Lei 82-B/2014 [corpo] art. 156 n.º 2 (vigor 1900-01-01). The AT sends the incomes of annexes A, B, C, D and J of
the IRS return: within 60 days after the filing deadline. -/
def prazoEnvioRendimentosAT (prazoEntregaIRS : Date) : Date :=
  Date.ofDays (ccEnd calendario prazoEntregaIRS.toDays 60)

/-- Source: Lei 82-B/2014 [corpo] art. 156 n.º 2 (vigor 1900-01-01). After any alteration, by the end of the 2nd month
following. -/
def prazoEnvioAlteracaoAT (alteracao : Date) : Date := passaFim (fimDoMesApos alteracao 2)

/-- 31 May 2015 is a Sunday, so a change of March is sent by 1 June. -/
example : prazoEnvioAlteracaoAT ⟨2015, 3, 10⟩ = ⟨2015, 6, 1⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 158 n.º 2 (vigor 1900-01-01); DL 442/1991 [anexo] art. 72
n.º 1 b) (vigor 2015-04-07); DL 4/2015 [anexo] art. 87 c) (vigor 1900-01-01). The câmara decides
within 60 working days of the date the end of public use is found. -/
def prazoDeliberacaoCamara (verificacaoDesafetacao : Date) : Date :=
  Date.ofDays (cpaEnd calendario false verificacaoDesafetacao.toDays 60)

/-- Found on 2 March 2015: Good Friday and 1 May do not count, and the period ends on 27 May. -/
example : prazoDeliberacaoCamara ⟨2015, 3, 2⟩ = ⟨2015, 5, 27⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 158 n.º 1 (vigor 1900-01-01). The municipality must redefine the land use. -/
def deveRedefinirUso (areaDeUsoEspecialOuEquipamentos desafetada reafetada : Bool) : Bool :=
  areaDeUsoEspecialOuEquipamentos && desafetada && reafetada

end Law.Acts.Lei_82_B_2014.P003
