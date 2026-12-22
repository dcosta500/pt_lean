import Law.Common
import Law.Prazos.Counting

/-!
# DL 18/2016 (execution of the 2016 State Budget), batch 013: arts. 3 to 65

Published 2016-04-13 (DR n.º 72/2016, Série I); art. 103 (read): in force the day after publication
(`entradaEmVigor` = 2016-04-14).

## Articles formalized
* 3 (sanctions: financial liability, no temporary increase of available funds, 1 % retention after three
  failures excluding fixed pay, restitution 100 % / 90 %, DGO stops processing on chapter VII failures).
* 5 (extra cativações: personnel-cost increase vs 2015 provisional execution for general revenue, increase above
  4 % for own revenue; exemptions; despacho for descativação; comparison base n.º 5).
* 9 (transition of 2015 balances: delivery to the Treasury / IGFSS within 15 business days of publication,
  exceptions, transition of other balances, n.º 4 offset, authorities for spending, 2016-05-30 and 2016-04-15
  deadlines, institution-wide equilibrium in higher education).
* 12 (deadlines for credit-release requests, payment means, re-issues, lapse, revenue collection to 2017-01-20).
* 14 (PMP > 60 days: publication of debts overdue > 30 days, quarterly; DGO / DGAL lists; contract clause).
* 15 (fundos de maneio ≤ 1/12 of the rubric net of cativos, above that sectoral authorization; liquidation dates).
* 22 (ADSE discounts without work: timing; instalments ≤ 3,5 % of base pay; other health systems).
* 25 (IGCP prior review: > 500 000 € per operation or > 1 250 000 € cumulative in the year).
* 26 (reposição ≥ 20 €, devolução ≥ 10 €; social-security retention until ≥ 10 €, not in arrears; no notification
  below 25 € for up to three years).
* 28, 29 (prior information before guarantees / loans; quarterly / monthly reports by day 10).
* 31 (vehicles: finance authorization and its exceptions; 2-for-1 retirement within 30 days; used-vehicle
  replacement conditions; ESPAP opinion for SEE companies; report by 31 January).
* 34 (urgent public tender for EU-cofinanced works; 15-day minimum; research contracts without opinion;
  negotiation / direct award with ≥ 3 consulted up to EU thresholds; opinion dispensations; extension-of-charges
  dispensation ≤ 3 years and ≤ 300 000 € a year).
* 40 n.os 3-5 (payroll processing by the school where the worker serves; part-time cleaning contracts within the
  chapter 03 amount, also for municipalities).
* 43 (treasury unity: quarterly register, sanction ≤ 1/12 retention from the second month after the failure while
  it lasts, exemptions, delivery of income by the end of the next month).
* 44 («Tesouro Português» card mandatory for electronic / credit-card payments; holders; IGCP one-month deadline).
* 49 (social security: encargos payable by 2017-01-06; payment means by 2016-12-31; revenue to 2017-01-06).
* 56 (IGFSS: credit lines ≤ 260 000 000 € amortized by 2016-12-31; guarantees ≤ 100 000 000 € with despacho).
* 57 (direct award of medical services up to the EU thresholds; extra acts deemed awarded below 12 500 €).
* 61, 62 (FSM 2015 data by 2016-05-31 and deduction of the unspent difference; FSM 2016 quarterly statements,
  first quarter within 15 business days of entry into force, CCDR report within 60 days).
* 63, 64, 65 (reporting deadlines; art. 65 25 % retention, restitution 100 % / 90 %).

## Triaged
None.

## Modelling choices and readings
* Money in cents; percentages as `scaled` (units of 10⁻⁵ cent) or cross-multiplied, never rounded.
* Judgment facts, despachos, authorizations, and values set elsewhere (EU thresholds, CCP art. 19 b) threshold,
  chapter 03 amounts, LOE art. 106 balances) are inputs.
* "dias úteis" (9 n.os 1, 4, 5; 62 n.º 2) counted with `Law.Prazos.addC` over a calendar `Cal` (start day
  excluded); with the national calendar `pt` (Lei 7/2009 art. 234) this gives 2016-05-05 (from publication) and
  2016-05-06 (from entry into force) (`prazo9_pt`, `prazo62_pt`). Plain "dias" (31 n.º 2, 62 n.º 3, 64 n.º 5)
  are calendar days; "no prazo máximo de um mês" (44 n.º 4) is the same day of the next month, clamped.
* 3 n.º 1 c) + n.º 2: the 1 % is applied to the general-revenue allocation net of initial cativos minus the fixed
  and permanent pay ("verbas destinadas a suportar encargos com remunerações certas e permanentes").
* 3 n.º 3 / 65 n.º 5: "incumprimento reiterado" is undefined, so it is an input. Note: if it meant simply "more
  than one failure", every art. 3 retention (which needs three failures) would be reiterated and the full
  restitution branch of art. 3 n.º 3 could never apply (`reposicao3_dead_if_reiterado_ge2`). The other natural
  reading (failure repeated after the retention) keeps both branches live, so this is a note, not a finding.
* 5 n.º 1 "os montantes em que o aumento seja superior a 4 %" read as the excess of the increase over 4 % of the
  2015 base (`cativoRP`); the alternative "the whole increase, once above 4 %" (`cativoRPAlt`) has a cliff and
  differs exactly by 4 % of the base whenever the threshold is crossed (`cativoRP_readings`). Note only.
* 5 n.º 2 exemptions are taken as removing the whole situation (`exempt` flag).
* 9: balances excepted by n.º 2 are "not delivered" (only b) says they transit, by Lei 62/2007 art. 114).
* 9 n.º 13 gives a deadline (2016-04-15) one day after entry into force (`prazo9n13_um_dia`): tight, not a defect.
* 12 vs 49: Chapter II (State) and Chapter V (social security) differ: payment means 30 vs 31 Dec 2016, revenue
  collection to 20 Jan 2017 with finance authorization vs 6 Jan 2017 without (`art12_vs_art49`). Different
  subjects, so a note. 49 vs DL 25/2017 art. 73 (read): same rule with every date one year later minus one day
  (5 Jan 2018 instead of 6 Jan 2017) (`art49_vs_2017`).
* 25 vs DL 25/2017 art. 84 (read): same thresholds; 2017 adds "incluindo EPR".
* 31 n.º 1: the "prazo superior a 60 dias" qualifier is read as attaching to aluguer only.
* 43 n.º 3 a): retention allowed in every month from the second month after the failure while it lasts.
* 64 n.º 9: art. 21 entities report n.os 2-3 quarterly, by day 8 of the month after the quarter.
* 65 n.º 3 «até ao dia 15 do mês a que se refere o número anterior»: same wording as DL 25/2017 art. 97 n.º 3.

## Findings
* Art. 65 n.º 3: «até ao dia 15 do mês a que se refere o número anterior». Only the wrong reference
  is claimed: the «número anterior», n.º 2 (the ACSS circular on content and format), names no month
  (`prazo65n3_leituras`). That the ACSS has no deadline to report to the DGO is not claimed: the
  month of the deadline is that of n.º 1, the one after the month that the information is about
  («até ao dia 10 do mês seguinte ao qual a informação se reporta»), as art. 63 n.º 3 says for the
  parallel case («até ao dia 15 do mês referido no n.º 1»), and `prazo65n3` gives day 15 of it.
  N.os 4 and 5 also speak of a «mês seguinte», but those are the months of the retention and of the
  repayment.
* Art. 65 n.º 4 b): depends on the reading. The 25 % retention follows a failure of the «obrigação
  de prestação de informação definida na circular normativa referida no n.º 2», and n.º 2 issues
  that circular only «no caso das entidades do setor empresarial do Estado».
  - The obligation is only the one that the circular defines: it never binds an institution of the
    setor público administrativo, so the DGO retention of n.º 4 b) can never be triggered
    (`retencao65_spa_dead`).
  - The obligation is that of n.º 1, which binds both sectors, and the circular only sets the
    content and the format: n.º 4 b) applies. No defect. No theorem encodes this reading.

## Left out
3 n.º 1 a) content of financial liability (Lei 98/97); 5 n.º 4 (applies LOE art. 26); 9 n.os 7, 10, 11 (allocation
of specific balances to budgets, no condition); 14 n.º 1 (quarterly monitoring); 22 n.º 1 b) mechanics beyond
timing; 29 n.º 2 (despacho fixing BEI loan conditions); 31 n.os 4, 5, 8 contents; 34 n.º 2 (CCP caução rules);
40 n.os 1, 2; 43 n.os 4, 7, 8; 44 n.os 2, 5; 56 n.os 1, 4, 5; 57 n.os 4, 5; 61 n.º 3, 62 n.º 5 (DGAL for the
regions, recorded as `entidadeValidadora`); 64 n.os 6, 8; content of the reported information in arts. 63-65.
-/

namespace Law.Acts.DL_18_2016.P013

open Law Law.Prazos

/-! ## Calendar helpers -/

/-- Month following (y, m). -/
def nextYM (y m : Nat) : Nat × Nat := if m ≥ 12 then (y + 1, 1) else (y, m + 1)

/-- Last day of month (y, m). -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Day `d` of the month after (y, m). -/
def dayOfNextMonth (y m d : Nat) : Date := let p := nextYM y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after (y, m). -/
def endOfNextMonth (y m : Nat) : Date := let p := nextYM y m; lastDay p.1 p.2

/-- Same day one month later, clamped to the end of that month. -/
def addOneMonth (t : Date) : Date :=
  let p := nextYM t.y t.m; ⟨p.1, p.2, min t.d (Date.daysInMonth p.1 p.2)⟩

/-- The day on which the `n`-th business day after `start` falls (start excluded), in calendar `C`. -/
def bizDeadline (C : Cal) (start : Date) (n : Nat) : Date := Date.ofDays (addC C.biz start.toDays n)

/-- Publication date of DL 18/2016 (DR n.º 72/2016, Série I de 2016-04-13). -/
def publicacao : Date := ⟨2016, 4, 13⟩

/-- Source: DL 18/2016 [decreto] art. 103 (vigor 2016-04-14). In force the day after publication. -/
def entradaEmVigor : Date := Date.addDays publicacao 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2016, 4, 14⟩ := by decide +kernel

/-! ## Article 3 — sanctions -/

/-- Source: DL 18/2016 [decreto] art. 3 n.º 1 c) e n.º 2 (vigor 1900-01-01). Retention (10⁻⁵ cent) of 1 % of the
general-revenue allocation net of initial cativos, excluding fixed and permanent pay, once three failures have
been identified; nothing before that. -/
def retencao3 (falhas : Nat) (dotacaoRG cativosIniciais remuneracoesCertas : Cents) : Int :=
  if falhas ≥ 3 then scaled (max 0 (dotacaoRG - cativosIniciais - remuneracoesCertas)) 1000 else 0

/-- Consequences of a failure under art. 3. -/
structure Sancoes3 where
  apuramentoResponsabilidade : Bool   -- n.º 1 a)
  semAumentoTemporarioFD : Bool       -- n.º 1 b)
  retencao : Int                      -- n.º 1 c), 10⁻⁵ cent
  semTramitacaoDGO : Bool             -- n.º 4
  deriving Repr

/-- Source: DL 18/2016 [decreto] art. 3 n.os 1 e 4 (vigor 1900-01-01). Cumulative consequences of failing the DL
or other budget-execution rules; failing chapter VII information duties also stops DGO processing of every request
from the entity. -/
def sancoes3 (incumpre incumpreCapVII : Bool) (falhas : Nat)
    (dotacaoRG cativosIniciais remuneracoesCertas : Cents) : Sancoes3 :=
  { apuramentoResponsabilidade := incumpre
    semAumentoTemporarioFD := incumpre
    retencao := if incumpre then retencao3 falhas dotacaoRG cativosIniciais remuneracoesCertas else 0
    semTramitacaoDGO := incumpreCapVII }

/-- Source: DL 18/2016 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Amount restored (in tenths of the unit of
`retido`): all of it, or 90 % in case of reiterated failure; restored in the month after the information is given. -/
def reposicao3x10 (retido : Int) (reiterado : Bool) : Int := if reiterado then 9 * retido else 10 * retido

/-- Source: DL 18/2016 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Month (y, m) of restitution: the month after the
one in which the missing information was provided. -/
def mesReposicao3 (yInfo mInfo : Nat) : Nat × Nat := nextYM yInfo mInfo

theorem retencao3_zero_below_three (f : Nat) (h : f < 3) (d c r : Cents) : retencao3 f d c r = 0 := by
  unfold retencao3; simp; omega

/-- The retention never exceeds 1 % of the allocation net of cativos (fixed pay only lowers it). -/
theorem retencao3_le (f : Nat) (d c r : Cents) (hr : 0 ≤ r) (hdc : 0 ≤ d - c) :
    retencao3 f d c r ≤ scaled (d - c) 1000 := by
  unfold retencao3 scaled; unfold Cents at *; split <;> omega

/-- Note: if "reiterado" meant "two or more failures", full restitution would be unreachable for every retention. -/
theorem reposicao3_dead_if_reiterado_ge2 (f : Nat) (d c r : Cents) (retido : Int)
    (hpos : retencao3 f d c r ≠ 0) : reposicao3x10 retido (decide (f ≥ 2)) = 9 * retido := by
  unfold retencao3 at hpos
  by_cases h : f ≥ 3
  · have : f ≥ 2 := by omega
    simp [reposicao3x10, this]
  · simp [h] at hpos

/-! ## Article 5 — additional cativações -/

/-- Source: DL 18/2016 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Increase in personnel costs (global value of
agrupamento 01) against 2015 provisional execution, excluding the increments for reversal of the pay cut (LOE art. 9
n.º 7); never negative. -/
def aumentoPessoal5 (exec2015 orc2016 acrescimosReversao : Cents) : Cents :=
  max 0 (orc2016 - acrescimosReversao - exec2015)

/-- Source: DL 18/2016 [decreto] art. 5 n.os 1 e 2 (vigor 1900-01-01). Extra cativo on general revenue: the whole
personnel-cost increase, unless an exemption of n.º 2 (financing-mix change, organic change, EMFAR art. 147 n.º 3 /
FND) applies. -/
def cativoRG5 (exempt : Bool) (exec2015 orc2016 acrescimosReversao : Cents) : Cents :=
  if exempt then 0 else aumentoPessoal5 exec2015 orc2016 acrescimosReversao

/-- Source: DL 18/2016 [decreto] art. 5 n.os 1 e 2 (vigor 1900-01-01). Extra cativo on own revenue (10⁻⁵ cent):
the amount by which the increase exceeds 4 % of the 2015 base, unless exempt. -/
def cativoRP (exempt : Bool) (exec2015 orc2016 acrescimosReversao : Cents) : Int :=
  if exempt then 0
  else max 0 (aumentoPessoal5 exec2015 orc2016 acrescimosReversao * 100000 - scaled exec2015 4000)

/-- Alternative reading of art. 5 n.º 1 (not adopted): the whole increase, once it is above 4 %. -/
def cativoRPAlt (exempt : Bool) (exec2015 orc2016 acrescimosReversao : Cents) : Int :=
  let a := aumentoPessoal5 exec2015 orc2016 acrescimosReversao * 100000
  if exempt then 0 else if a > scaled exec2015 4000 then a else 0

/-- Source: DL 18/2016 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Release or use of the n.º 1 cativos needs a
despacho of the finance minister. -/
def podeDescativar5 (despachoFinancas : Bool) : Bool := despachoFinancas

/-- The two readings coincide below the threshold and differ by exactly 4 % of the base above it. -/
theorem cativoRP_readings (e o r : Cents) :
    (aumentoPessoal5 e o r * 100000 ≤ scaled e 4000 →
      cativoRP false e o r = 0 ∧ cativoRPAlt false e o r = 0) ∧
    (aumentoPessoal5 e o r * 100000 > scaled e 4000 →
      cativoRPAlt false e o r - cativoRP false e o r = scaled e 4000) := by
  unfold cativoRP cativoRPAlt scaled aumentoPessoal5 at *; unfold Cents at *
  constructor
  · intro h; simp; constructor <;> omega
  · intro h; simp; split <;> omega

/-! ## Article 9 — transition of balances -/

inductive Origem9
  | receitasGerais | receitasProprias | rgConsignadas | creditoExterno | fundosEuropeus
  deriving DecidableEq, Repr

inductive Excecao9
  | contrapartidaNacional      -- n.º 2 a)
  | ensinoSuperior             -- n.º 2 b)
  | art106LOE                  -- n.º 2 c)
  | defesaAutorizada           -- n.º 2 d) (legally provided and previously authorized)
  | camoesRedeExterna          -- n.º 2 e)
  deriving DecidableEq, Repr

inductive Destino9
  | tesourariaEstado | naoEntregue | transita2016 | igfss
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 9 n.os 1, 2, 3, 5 e 6 (vigor 1900-01-01). Destination of a 2015 balance:
general-revenue balances go to the Treasury unless excepted; the others transit to 2016, except those coming from
the social-security budget (not originating in general revenue), which go to IGFSS, SCML excepted. -/
def destino9 (o : Origem9) (excecao : Option Excecao9) (origemSS scml : Bool) : Destino9 :=
  match o with
  | .receitasGerais => if excecao.isSome then .naoEntregue else .tesourariaEstado
  | _ => if origemSS && !scml then .igfss else .transita2016

/-- Source: DL 18/2016 [decreto] art. 9 n.os 1, 4 e 5 (vigor 1900-01-01). Deadline for deliveries to the Treasury or
IGFSS: 15 business days after publication. -/
def prazoEntrega9 (C : Cal) : Date := bizDeadline C publicacao 15

theorem prazo9_pt : prazoEntrega9 pt = ⟨2016, 5, 5⟩ := by decide +kernel

/-- Source: DL 18/2016 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Amount of a non-consigned transited balance to be
delivered to the Treasury: the balance is offset by the 2015 descativações and provisional-allocation
reinforcements, when those were grounded on non-collection of own revenue. -/
def entrega9n4 (saldo descatReforcos : Cents) (consignado fundamentadoNaoCobranca : Bool) : Cents :=
  if consignado || !fundamentadoNaoCobranca then 0 else max 0 (min saldo descatReforcos)

theorem entrega9n4_le_saldo (s d : Cents) (c f : Bool) (hs : 0 ≤ s) : entrega9n4 s d c f ≤ s := by
  unfold entrega9n4; unfold Cents at *; split <;> omega

inductive FonteSaldo9
  | fundosComunitarios (mesmasAtividades : Bool)   -- n.º 8 a)
  | lpmOuADSE                                       -- n.º 8 b)
  | act (despesasPessoal : Bool)                    -- n.º 8 c)
  | outra
  deriving DecidableEq, Repr

inductive Autoridade
  | financas | setorial
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 9 n.os 8 e 9 (vigor 1900-01-01). Who must authorize spending of a transited
balance: the finance minister, except for a)-c) (with their conditions), where it is the sectoral minister. -/
def autoridade9 : FonteSaldo9 → Autoridade
  | .fundosComunitarios true => .setorial
  | .lpmOuADSE => .setorial
  | .act true => .setorial
  | _ => .financas

/-- Source: DL 18/2016 [decreto] art. 9 n.º 12 (vigor 1900-01-01). Balances of n.os 2 and 3 integrated in the State
Budget by 2016-05-30. -/
def prazo9n12 : Date := ⟨2016, 5, 30⟩

/-- Source: DL 18/2016 [decreto] art. 9 n.º 13 (vigor 1900-01-01). Integrated services return unused freed credits
to the Entidade Contabilística Estado by 2016-04-15. -/
def prazo9n13 : Date := ⟨2016, 4, 15⟩

theorem prazo9n13_um_dia : Date.addDays entradaEmVigor 1 = prazo9n13 := by decide +kernel

/-- Source: DL 18/2016 [decreto] art. 9 n.º 14 (vigor 1900-01-01). In higher-education institutions with autonomous
units, budget equilibrium is checked for the institution as a whole (sum of the units' balances, social services
included). -/
def equilibrio9 (saldosUnidades : List Int) : Bool := decide (saldosUnidades.foldl (· + ·) 0 ≥ 0)

theorem equilibrio9_unit_deficit_ok : equilibrio9 [-5, 10] = true := by decide

/-! ## Article 12 — State deadlines (Chapter II) -/

/-- Source: DL 18/2016 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A credit-release / fund-transfer request is
admissible at DGO if entered by 2016-12-16, or later in justified and authorized exceptional situations. -/
def pedidoAdmissivel12 (entrada : Date) (excecionalJustificadoAutorizado : Bool) : Bool :=
  decide (entrada ≤ ⟨2016, 12, 16⟩) || excecionalJustificadoAutorizado

/-- Source: DL 18/2016 [decreto] art. 12 n.os 2, 3 e 4 (vigor 1900-01-01). Payment means are valid if issued by
2016-12-30 or, as a re-issue reported to 2016-12-31, with value date not after 2017-01-06 (integrated services and
autonomous services alike). -/
def pagamentoValido12 (emissao dataValor : Date) (reemissao : Bool) : Bool :=
  decide (emissao ≤ ⟨2016, 12, 30⟩) || (reemissao && decide (dataValor ≤ ⟨2017, 1, 6⟩))

/-- Source: DL 18/2016 [decreto] art. 12 n.º 5 (vigor 1900-01-01). A payment authorization lapses if not paid by
2017-01-06. -/
def autorizacaoCaduca12 (pagaEm : Option Date) : Bool :=
  match pagaEm with
  | none => true
  | some d => decide (d > ⟨2017, 1, 6⟩)

/-- Source: DL 18/2016 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Revenue of integrated services originated or
authorized by 2016-12-31 and collected by 2017-01-20 counts for 2016, with finance-minister authorization. -/
def relevaPara2016_12 (origem cobranca : Date) (autorizacaoFinancas : Bool) : Bool :=
  decide (origem ≤ ⟨2016, 12, 31⟩) && (decide (cobranca ≤ ⟨2016, 12, 31⟩) ||
    (autorizacaoFinancas && decide (cobranca ≤ ⟨2017, 1, 20⟩)))

/-! ## Article 14 — average payment periods -/

/-- Source: DL 18/2016 [decreto] art. 14 n.os 2, 3 e 4 (vigor 1900-01-01). An entity with PMP above 60 days must
publish (and DGO / DGAL list it). -/
def obrigadoDivulgar14 (pmpDias : Nat) : Bool := decide (pmpDias > 60)

/-- Source: DL 18/2016 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A debt (certain, liquid, due) enters the list if
due for more than 30 days. -/
def dividaListada14 (diasVencida : Nat) : Bool := decide (diasVencida > 30)

/-- Source: DL 18/2016 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Quarterly update by the end of the month after
the quarter (q = 1..4). -/
def prazoDivulgacao14 (y q : Nat) : Date := endOfNextMonth y (3 * q)

/-- Source: DL 18/2016 [decreto] art. 14 n.º 5 (vigor 1900-01-01). A goods / services contract of the State or a
public company must state payment dates or periods and the legal consequences of late payment. -/
def contratoConforme14 (mencionaPrazos mencionaConsequencias : Bool) : Bool :=
  mencionaPrazos && mencionaConsequencias

/-! ## Article 15 — fundos de maneio -/

/-- Source: DL 18/2016 [decreto] art. 15 n.os 1 e 2 (vigor 1900-01-01). A fundo de maneio above one twelfth of the
rubric allocation net of cativos needs authorization of the sectoral minister. -/
def fundoManeioPrecisaAutorizacao15 (montante dotacao cativos : Cents) : Bool :=
  decide (12 * montante > dotacao - cativos)

/-- Source: DL 18/2016 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Liquidation deadline: 2017-01-09, or 2017-01-30
for funds for the Armed Forces' activity abroad. -/
def prazoLiquidacao15 (forcasArmadasExterior : Bool) : Date :=
  if forcasArmadasExterior then ⟨2017, 1, 30⟩ else ⟨2017, 1, 9⟩

/-! ## Article 22 — health-benefit discounts -/

inductive Caso22
  | lei4_2007_entidade      -- n.º 1 a), employer initiative
  | lei4_2007_trabalhador   -- n.º 1 a), worker initiative
  | lei4_2009               -- n.º 1 b)
  deriving DecidableEq, Repr

inductive Momento22
  | aoRetomar | duranteAusencia
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 22 n.os 1 e 3 (vigor 1900-01-01). When the ADSE (or other public health
system) discount is made although no work is done: on return (employer initiative) or during the absence. -/
def momento22 : Caso22 → Momento22
  | .lei4_2007_entidade => .aoRetomar
  | .lei4_2007_trabalhador => .duranteAusencia
  | .lei4_2009 => .duranteAusencia

/-- Source: DL 18/2016 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Monthly instalment for n.º 1 a) is allowed if it
does not exceed 3,5 % of base pay. -/
def prestacaoValida22 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * 100000 ≤ scaled remuneracaoBase 3500)

/-! ## Article 25 — IGCP prior review -/

/-- Source: DL 18/2016 [decreto] art. 25 n.os 1 e 2 (vigor 1900-01-01). A financing operation of an autonomous
service needs IGCP prior review if above 500 000 €, or if it makes the year's cumulative borrowing exceed
1 250 000 €. -/
def precisaParecerIGCP25 (montante acumuladoAnterior : Cents) : Bool :=
  decide (montante > 50000000) || decide (acumuladoAnterior + montante > 125000000)

/-- Three operations of 450 000 € each: none above 500 000 €, but the third crosses the cumulative limit. -/
theorem igcp25_cumulative : precisaParecerIGCP25 45000000 45000000 = false ∧
    precisaParecerIGCP25 45000000 90000000 = true := by decide

/-! ## Article 26 — reposições and devoluções -/

/-- Source: DL 18/2016 [decreto] art. 26 n.º 2 (vigor 1900-01-01). For 2016, a reposição to the State is made only
from 20 €, a devolução by the State only from 10 € (current account, by accumulation). -/
def haReposicao26 (montante : Cents) : Bool := decide (montante ≥ 2000)

/-- Source: DL 18/2016 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Minimum devolução by the State: 10 €. -/
def haDevolucao26 (montante : Cents) : Bool := decide (montante ≥ 1000)

/-- Source: DL 18/2016 [decreto] art. 26 n.os 3 e 4 (vigor 1900-01-01). Social-security entities that opt to retain
benefit differentials pay once the total per beneficiary and benefit reaches 10 €; retained amounts are not in
arrears. -/
def pagaDiferencial26 (optouReter : Bool) (acumulado : Cents) : Bool :=
  !optouReter || decide (acumulado ≥ 1000)

/-- Source: DL 18/2016 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Undue benefits below 25 € may be left un-notified
(if the entity opts), accumulating for three years, after which notification is made. -/
def notifica26 (optouNaoNotificar : Bool) (acumulado : Cents) (anosAcumulados : Nat) : Bool :=
  !optouNaoNotificar || decide (acumulado ≥ 2500) || decide (anosAcumulados ≥ 3)

/-! ## Articles 28 and 29 — guarantees and loans -/

/-- Source: DL 18/2016 [decreto] art. 28 a) e art. 29 n.º 1 a) (vigor 1900-01-01). A public legal person may grant a
guarantee (DGTF) or loan / active operation (DGO) only after asking for prior information on its cabimento. -/
def podeConceder2829 (informacaoPreviaSolicitada : Bool) : Bool := informacaoPreviaSolicitada

/-- Source: DL 18/2016 [decreto] art. 28 b) (vigor 1900-01-01). Quarterly report to DGTF by day 10 of the month after
the quarter (q = 1..4). -/
def prazoReporte28 (y q : Nat) : Date := dayOfNextMonth y (3 * q) 10

/-- Source: DL 18/2016 [decreto] art. 29 n.º 1 b) (vigor 1900-01-01). Monthly registration with DGO by day 10 of
the following month. -/
def prazoReporte29 (y m : Nat) : Date := dayOfNextMonth y m 10

/-! ## Article 31 — vehicles -/

inductive Operacao31
  | aquisicao | permuta | aluguer (dias : Nat) | locacaoOperacional
  deriving DecidableEq, Repr

inductive Excecao31
  | espapPVE | soberania | lpm | protecaoCivil | icnf | emergenciaMedica | cooperacao
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 31 n.º 1 (vigor 1900-01-01). A vehicle operation by a State service needs
prior finance authorization (rentals only above 60 days), unless one of the a)-g) procedures applies. -/
def precisaAutorizacao31 (op : Operacao31) (excecao : Option Excecao31) : Bool :=
  excecao.isNone &&
    match op with
    | .aluguer d => decide (d > 60)
    | _ => true

/-- Source: DL 18/2016 [decreto] art. 31 n.os 2 e 6 (vigor 1900-01-01). Minimum number of end-of-life vehicles to
retire per onerous purchase of a new PVE vehicle in 2016: two, except LPM vehicles or by exceptional despacho. -/
def abatesExigidos31 (lpm despachoExcecional : Bool) : Nat :=
  if lpm || despachoExcecional then 0 else 2

/-- Source: DL 18/2016 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Retirement deadline: 30 days from delivery of
the new vehicle. -/
def prazoAbate31 (entrega : Date) : Date := Date.addDays entrega 30

/-- Source: DL 18/2016 [decreto] art. 31 n.º 3 (vigor 1900-01-01). A used vehicle may replace one older than 10
years (high maintenance or inoperative, repair not worthwhile) if it is under 4 years old, under 60 000 km, in good
condition and under commercial warranty. -/
def usadoAdmissivel31 (idadeSubstituido : Nat) (custosElevadosOuInoperacional reparacaoNaoVantajosa : Bool)
    (idadeUsado km : Nat) (bomEstado garantia : Bool) : Bool :=
  decide (idadeSubstituido > 10) && custosElevadosOuInoperacional && reparacaoNaoVantajosa &&
    decide (idadeUsado < 4) && decide (km < 60000) && bomEstado && garantia

/-- Source: DL 18/2016 [decreto] art. 31 n.os 7 e 9 (vigor 1900-01-01). SEE companies need ESPAP's prior opinion;
ESPAP reports to UTAM by 31 January (of 2017 for 2016 awards). -/
def precisaParecerESPAP31 (empresaSEE : Bool) : Bool := empresaSEE

/-- Source: DL 18/2016 [decreto] art. 31 n.º 9 (vigor 1900-01-01). ESPAP annual report deadline. -/
def prazoRelatorio31 (anoSeguinte : Nat) : Date := ⟨anoSeguinte, 1, 31⟩

/-! ## Article 34 — public contracts -/

/-- Source: DL 18/2016 [decreto] art. 34 n.º 1 (vigor 2016-07-01). The urgent public tender may be used for a works
contract that is EU-cofinanced, below the CCP art. 19 b) value, and awarded on lowest price. -/
def concursoUrgente34 (cofinanciadoUE : Bool) (valor limiar19b : Cents) (maisBaixoPreco : Bool) : Bool :=
  cofinanciadoUE && decide (valor < limiar19b) && maisBaixoPreco

/-- Source: DL 18/2016 [decreto] art. 34 n.º 3 (vigor 2016-07-01). Minimum period for tenders in that procedure:
15 days. -/
def prazoPropostasValido34 (dias : Nat) : Bool := decide (dias ≥ 15)

inductive Financiamento34
  | fct | receitasProprias | fundosEuropeus | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 34 n.º 4 (vigor 2016-07-01). Research institutions may contract services
without the finance / public-administration opinion only if the charges fall exclusively on a)-c) revenue. -/
def semParecer34 (fontes : List Financiamento34) : Bool :=
  !fontes.isEmpty && fontes.all (· != .outro)

/-- Source: DL 18/2016 [decreto] art. 34 n.º 5 (vigor 2016-07-01). During 2016 the listed expenses (a)-f)) may use
negotiation or direct award with at least three consulted entities, up to the EU thresholds. -/
def ajusteDireto34 (despesaListada : Bool) (consultadas : Nat) (valor limiarUE : Cents) : Bool :=
  despesaListada && decide (consultadas ≥ 3) && decide (valor ≤ limiarUE)

/-- Source: DL 18/2016 [decreto] art. 34 n.º 6 (vigor 2016-07-01). EEA-funded service contracts, Ocean initiative
contracts of the sea ministry, and ICNF nematode / tree-felling procedures are dispensed from the LOE art. 35 n.º 5
opinion (but must be communicated). -/
def dispensaParecer34n6 (eeaGrants oceano icnfNematodo : Bool) : Bool := eeaGrants || oceano || icnfNematodo

/-- Source: DL 18/2016 [decreto] art. 34 n.º 7 (vigor 2016-07-01). Works under n.º 1 are dispensed from the
extension-of-charges portaria (DL 197/99 art. 22) if execution ≤ 3 years and charges ≤ 300 000 € in each later
year. -/
def dispensaPortaria34 (procedimentoN1 : Bool) (anosExecucao : Nat) (encargosAnosSeguintes : List Cents) : Bool :=
  procedimentoN1 && decide (anosExecucao ≤ 3) && encargosAnosSeguintes.all (fun e => decide (e ≤ 30000000))

/-! ## Article 40 — schools -/

/-- Source: DL 18/2016 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Pay of a worker in internal mobility (paid by the
origin) or seconded to a basic/secondary school is processed by the school where he serves only if the origin is
also such a school. -/
def processaNaEscola40 (origemEscolaBasicaSecundaria : Bool) : Bool := origemEscolaBasicaSecundaria

/-- Source: DL 18/2016 [decreto] art. 40 n.os 4 e 5 (vigor 1900-01-01). Part-time fixed-term cleaning contracts
(authorized by DGAE; also municipalities for schools under execution agreements) only within the chapter 03
amount. -/
def contratoLimpezaPermitido40 (autorizado : Bool) (encargosTotais montanteCap03 : Cents) : Bool :=
  autorizado && decide (encargosTotais ≤ montanteCap03)

/-! ## Article 43 — treasury unity -/

/-- Source: DL 18/2016 [decreto] art. 43 n.º 5 (vigor 1900-01-01). SCML and the Camões external network are dispensed
from treasury unity. -/
def dispensadoUnidade43 (scml camoesRedeExterna : Bool) : Bool := scml || camoesRedeExterna

/-- Source: DL 18/2016 [decreto] art. 43 n.os 2 e 3 a) (vigor 1900-01-01). Maximum retention (excluding personnel
costs) for failing treasury unity, or for not / wrongly registering: one twelfth of the allocation (or transfer),
in month `mes` (months counted from a fixed origin) only from the second month after the failure and while it
lasts; zero otherwise. Result in units of 1/12 cent. -/
def retencaoMax43x12 (dotacaoSemPessoal : Cents) (mesFalha mes : Nat) (persiste : Bool) : Int :=
  if persiste && decide (mes ≥ mesFalha + 2) then max 0 dotacaoSemPessoal else 0

/-- Source: DL 18/2016 [decreto] art. 43 n.º 3 b) (vigor 1900-01-01). The failing entity also loses the temporary
increase of available funds. -/
def semAumentoFD43 (incumpre : Bool) : Bool := incumpre

/-- Source: DL 18/2016 [decreto] art. 43 n.º 6 (vigor 1900-01-01). Income earned in breach of treasury unity is
delivered to the central Treasury by the end of the month after it was obtained. -/
def prazoEntregaRendimentos43 (obtido : Date) : Date := endOfNextMonth obtido.y obtido.m

theorem retencao43_none_first_month (d : Cents) (f : Nat) (p : Bool) :
    retencaoMax43x12 d f (f + 1) p = 0 := by
  unfold retencaoMax43x12; simp

/-! ## Article 44 — «Tesouro Português» card -/

/-- Source: DL 18/2016 [decreto] art. 44 n.º 1 (vigor 1900-01-01). An electronic or credit-card payment by an entity
subject to treasury unity is lawful only with the «Tesouro Português» card. -/
def pagamentoPermitido44 (sujeitoUnidade eletronicoOuCartao usaCartaoTP : Bool) : Bool :=
  !(sujeitoUnidade && eletronicoOuCartao) || usaCartaoTP

/-- Source: DL 18/2016 [decreto] art. 44 n.º 3 (vigor 1900-01-01). The card may be issued to top managers (or
equivalent) and to managers / officials with own or delegated competence to purchase. -/
def podeSerTitular44 (direcaoSuperior competenciaAquisicoes : Bool) : Bool :=
  direcaoSuperior || competenciaAquisicoes

/-- Source: DL 18/2016 [decreto] art. 44 n.º 4 (vigor 1900-01-01). IGCP provides the card within one month of the
request. -/
def prazoCartao44 (pedido : Date) : Date := addOneMonth pedido

/-! ## Article 49 — social-security deadlines (Chapter V) -/

/-- Source: DL 18/2016 [decreto] art. 49 n.º 1 (vigor 1900-01-01). A charge may be incurred only if it can be paid
by 2017-01-06. -/
def encargoPermitido49 (pagavelAte : Date) : Bool := decide (pagavelAte ≤ ⟨2017, 1, 6⟩)

/-- Source: DL 18/2016 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Payment means issued by 2016-12-31, or re-issued
reported to that date with value date not after 2017-01-06. -/
def pagamentoValido49 (emissao dataValor : Date) (reemissao : Bool) : Bool :=
  decide (emissao ≤ ⟨2016, 12, 31⟩) || (reemissao && decide (dataValor ≤ ⟨2017, 1, 6⟩))

/-- Source: DL 18/2016 [decreto] art. 49 n.º 3 (vigor 1900-01-01). Revenue originated / authorized by 2016-12-31 and
collected by 2017-01-06 counts for 2016 (no authorization needed). -/
def relevaPara2016_49 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2016, 12, 31⟩) && decide (cobranca ≤ ⟨2017, 1, 6⟩)

/-- Source: DL 25/2017 [decreto] art. 73 n.os 1 e 3 (vigor 1900-01-01). 2017 version: encargos payable and revenue
collected by 2018-01-05. -/
def limite73_2017 : Date := ⟨2018, 1, 5⟩

/-- 12 vs 49: a payment issued on 31 Dec 2016 is valid under 49 but not under 12 (unless re-issued); revenue
collected on 15 Jan 2017 counts under 12 (with authorization) but never under 49. -/
theorem art12_vs_art49 :
    pagamentoValido49 ⟨2016, 12, 31⟩ ⟨2016, 12, 31⟩ false = true ∧
    pagamentoValido12 ⟨2016, 12, 31⟩ ⟨2016, 12, 31⟩ false = false ∧
    relevaPara2016_12 ⟨2016, 12, 1⟩ ⟨2017, 1, 15⟩ true = true ∧
    (∀ a, relevaPara2016_12 ⟨2016, 12, 1⟩ ⟨2017, 1, 15⟩ a = a) ∧
    relevaPara2016_49 ⟨2016, 12, 1⟩ ⟨2017, 1, 15⟩ = false := by
  refine ⟨by decide, by decide, by decide, ?_, by decide⟩
  intro a; cases a <;> decide

/-- 2016 vs 2017: the closing date moves one year minus one day (6 Jan 2017 → 5 Jan 2018). -/
theorem art49_vs_2017 :
    Date.addDays ⟨2017, 1, 6⟩ 364 = limite73_2017 ∧ encargoPermitido49 ⟨2017, 1, 6⟩ = true := by
  constructor
  · decide +kernel
  · decide

/-! ## Article 56 — IGFSS and the banking system -/

/-- Source: DL 18/2016 [decreto] art. 56 n.os 2 e 3 (vigor 1900-01-01). IGFSS short-term credit lines for FSE
training: up to 260 000 000 €, amortized by the end of the 2016 budget year. -/
def linhaCreditoValida56 (montante : Cents) (amortizacao : Date) : Bool :=
  decide (montante ≤ 26000000000) && decide (amortizacao ≤ ⟨2016, 12, 31⟩)

/-- Source: DL 18/2016 [decreto] art. 56 n.º 6 (vigor 1900-01-01). IGFSS guarantees to the financial system for IPSS
in 2016: with despacho, if it reinforces their solidarity role, up to 100 000 000 € in total. -/
def garantiaPermitida56 (despacho reforcaSolidariedade : Bool) (jaConcedido montante : Cents) : Bool :=
  despacho && reforcaSolidariedade && decide (jaConcedido + montante ≤ 10000000000)

/-! ## Article 57 — medical services -/

/-- Source: DL 18/2016 [decreto] art. 57 n.os 1 e 2 (vigor 1900-01-01). Social-security institutions, ADSE and INMLCF
may use direct award for the listed medical services in 2016, up to the EU thresholds. -/
def ajusteDireto57 (entidadeAbrangida : Bool) (valor limiarUE : Cents) : Bool :=
  entidadeAbrangida && decide (valor ≤ limiarUE)

/-- Source: DL 18/2016 [decreto] art. 57 n.º 3 (vigor 1900-01-01). Extra medical acts by experts already contracted
are deemed lawfully awarded if the contract value is below 12 500 €. -/
def atosAdjudicados57 (valorContrato : Cents) : Bool := decide (valorContrato < 1250000)

/-! ## Articles 61 and 62 — Fundo Social Municipal -/

/-- Source: DL 18/2016 [decreto] art. 61 n.os 1 e 3 (vigor 1900-01-01). CCDR (DGAL for the regions) send validated
FSM 2015 data to DGAL by 2016-05-31. -/
def prazo61 : Date := ⟨2016, 5, 31⟩

/-- Source: DL 18/2016 [decreto] art. 61 n.º 2 (vigor 1900-01-01). Deduction in the 2016 FSM transfers: the part of
the 2015 FSM transfer not matched by eligible expenditure. -/
def deducao61 (transferido despesaElegivel : Cents) : Cents := max 0 (transferido - despesaElegivel)

theorem deducao61_zero_iff (t e : Cents) : deducao61 t e = 0 ↔ t ≤ e := by
  unfold deducao61; unfold Cents at *; omega

/-- Source: DL 18/2016 [decreto] art. 61 n.º 3 e art. 62 n.º 5 (vigor 1900-01-01). Validating entity: DGAL for the
municipalities of the autonomous regions, the CCDR otherwise. -/
def entidadeValidadora (regiaoAutonoma : Bool) : String := if regiaoAutonoma then "DGAL" else "CCDR"

/-- Source: DL 18/2016 [decreto] art. 62 n.os 1 e 4 (vigor 1900-01-01). Quarterly statements at the end of each
quarter of 2016 (q = 1..4). -/
def prazoTrimestral62 (q : Nat) : Date := lastDay 2016 (3 * q)

/-- Source: DL 18/2016 [decreto] art. 62 n.º 2 (vigor 1900-01-01). First quarter of 2016: within 15 business days of
entry into force. -/
def prazoPrimeiroTrimestre62 (C : Cal) : Date := bizDeadline C entradaEmVigor 15

theorem prazo62_pt : prazoPrimeiroTrimestre62 pt = ⟨2016, 5, 6⟩ := by decide +kernel

/-- Source: DL 18/2016 [decreto] art. 62 n.º 3 (vigor 1900-01-01). CCDR monitoring report to DGAL within 60 days of
receiving the municipalities' information. -/
def prazoRelatorio62 (rececao : Date) : Date := Date.addDays rececao 60

/-! ## Articles 63 to 65 — reporting -/

inductive Subsetor63
  | adminCentralOuRegional | sns | adminLocal | segurancaSocial
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Entity receiving the monthly register by
subsector. -/
def destinatario63 : Subsetor63 → String
  | .adminCentralOuRegional => "DGO"
  | .sns => "ACSS"
  | .adminLocal => "DGAL"
  | .segurancaSocial => "IGFSS"

/-- Source: DL 18/2016 [decreto] art. 63 n.os 1 e 3 (vigor 1900-01-01). Monthly register by day 10 of the following
month; ACSS / DGAL / IGFSS forward the compilation to DGO by day 15 of that month. -/
def prazo63 (s : Subsetor63) (y m : Nat) : Date × Option Date :=
  (dayOfNextMonth y m 10, if s = .adminCentralOuRegional then none else some (dayOfNextMonth y m 15))

/-- Source: DL 18/2016 [decreto] art. 64 n.os 2, 3 e 9 (vigor 1900-01-01). Budget-execution accounts, alterations and
POCP files by day 8 of the next month; for art. 21 entities quarterly (month m must end a quarter). -/
def prazo64Mensal (entidadeArt21 : Bool) (y m : Nat) : Option Date :=
  if entidadeArt21 && m % 3 != 0 then none else some (dayOfNextMonth y m 8)

/-- Source: DL 18/2016 [decreto] art. 64 n.º 4 (vigor 1900-01-01). Quarterly execution report by day 30 of the month
after the quarter, except art. 21 entities. -/
def prazo64Relatorio (entidadeArt21 : Bool) (y q : Nat) : Option Date :=
  if entidadeArt21 then none else some (dayOfNextMonth y (3 * q) 30)

/-- Source: DL 18/2016 [decreto] art. 64 n.º 5 (vigor 1900-01-01). 2015 execution sent within five days of entry
into force. -/
def prazo64Execucao2015 : Date := Date.addDays entradaEmVigor 5

/-- Source: DL 18/2016 [decreto] art. 64 n.º 7 (vigor 1900-01-01). Quarterly trial balance by the end of the month
after the quarter, except entities complying with n.º 3. -/
def prazo64Balancete (cumpreN3 : Bool) (y q : Nat) : Option Date :=
  if cumpreN3 then none else some (endOfNextMonth y (3 * q))

theorem prazo64Execucao2015_eq : prazo64Execucao2015 = ⟨2016, 4, 19⟩ := by decide +kernel

/-- Source: DL 18/2016 [decreto] art. 65 n.º 1 (vigor 1900-01-01). MS institutions send monthly accounts to ACSS by
day 10 of the following month. -/
def prazo65n1 (y m : Nat) : Date := dayOfNextMonth y m 10

/-- Source: DL 18/2016 [decreto] art. 65 n.º 3 (vigor 1900-01-01). ACSS sends SNS execution to DGO
by day 15 of the month after the reference month, the month of n.º 1 (as in art. 63 n.º 3). -/
def prazo65n3 (y m : Nat) : Option Date := some (dayOfNextMonth y m 15)

/-- Source: DL 18/2016 [decreto] art. 65 n.º 3 (vigor 1900-01-01). The reference to the letter: «do
mês a que se refere o número anterior», and n.º 2 names no month. The `none` only encodes the wrong
reference; the deadline is `prazo65n3`. -/
def prazo65n3Literal (_y _m : Nat) : Option Date := none

/-- Finding (wrong reference only): n.º 2 gives no month for the day 15 of n.º 3, and n.º 1 does. -/
theorem prazo65n3_leituras (y m : Nat) : prazo65n3Literal y m = none ∧ (prazo65n3 y m).isSome := by
  simp [prazo65n3Literal, prazo65n3]

inductive Setor65
  | see | spa
  deriving DecidableEq, Repr

/-- Source: DL 18/2016 [decreto] art. 65 n.º 2 (vigor 1900-01-01). The ACSS circular on content and format of the
accounts is issued for SEE entities only. -/
def vinculadoCircular65 : Setor65 → Bool
  | .see => true
  | .spa => false

/-- Source: DL 18/2016 [decreto] art. 65 n.º 4 (vigor 1900-01-01). Retention (in units of 1/4 cent)
of 25 % of the monthly transfer, in the month after the information was due, by ACSS (SEE) or DGO
(SPA), when the entity (totally or partly) fails the obligation defined in the n.º 2 circular, read
as binding only the SEE. -/
def retencao65x4 (s : Setor65) (incumpreCircular : Bool) (transferenciaMensal : Cents) : Int :=
  if vinculadoCircular65 s && incumpreCircular then transferenciaMensal else 0

/-- Source: DL 18/2016 [decreto] art. 65 n.º 4 a) e b) (vigor 1900-01-01). Who retains. -/
def quemRetem65 : Setor65 → String
  | .see => "ACSS"
  | .spa => "DGO"

/-- Source: DL 18/2016 [decreto] art. 65 n.º 5 (vigor 1900-01-01). Restitution (in tenths) in the month after the
information is given: all, or 90 % if reiterated. -/
def reposicao65x10 (retido : Int) (reiterado : Bool) : Int := if reiterado then 9 * retido else 10 * retido

/-- Finding that depends on the reading: if the obligation is only the one that the circular
defines, the DGO retention for SPA institutions (n.º 4 b)) can never be triggered. If it is that of
n.º 1, which binds both sectors, n.º 4 b) applies; no theorem encodes that reading. -/
theorem retencao65_spa_dead (inc : Bool) (t : Cents) : retencao65x4 .spa inc t = 0 := by
  simp [retencao65x4, vinculadoCircular65]

theorem reposicao_same_3_65 (r : Int) (b : Bool) : reposicao3x10 r b = reposicao65x10 r b := by
  cases b <;> rfl

end Law.Acts.DL_18_2016.P013
