import Law.Common

/-!
# Decreto-Lei n.º 29-A/2011 (execution of the 2011 State Budget), batch 013

Published in DR n.º 42/2011, 1.º Suplemento, Série I, of 2011-03-01. Art. 90 (read): "produz efeitos a 1 de
Janeiro de 2011"; art. 91 (read): "entra em vigor no dia seguinte ao da sua publicação" (`entradaEmVigor` =
2011-03-02). The signature block (read) gives Council of Ministers approval on 2011-01-20.

## Articles formalized
* 2: services without full adhesion to DL 155/92 keep the old norms; n.º 2 regime of DL 155/92 arts. 32, 34, 38
  for non-higher-education schools and the three Armed Forces branches in 2011, full adhesion by 2011-12-31.
* 3: cativações (registration by 2011-01-17; reallocation and February release only after verification; sanction
  for own-revenue services: no transition of 2010 balances).
* 4: duodecimal regime in 2011 (exceptions a)-o), 12 000 € annual threshold of f); anticipation of up to two
  duodécimos per rubric capped at 30 000 € per duodécimo; SFA competence and the 1 250 000 € per dotação ceiling;
  n.º 5 exceptional anticipation by finance).
* 5: quarterly plan (by 31 Jan), last-month release ceiling, deadline for alterations, finance authorization cases.
* 6: debt-limit communication by 2011-01-31; breach reduces State-Budget allocations by the excess.
* 9: balances (15 working days, transition of 2010 own-revenue balances, IGFSS, 2011 balances by 2012-01-31,
  integration by 2011-05-30, cativação sanction except EU-funded balances, special credits).
* 11: commitment registration by 2011-01-30, permanent update, direct-award exception up to 5 000 €.
* 13: year-end dates (7 Jan 2012 payability and lapse, 16 Dec 2011 requests, 30 Dec 2011 means of payment,
  19 Jan 2012 revenue collection).
* 17: ADSE discounts during absence; monthly installments capped at 1 % of base pay.
* 20: fundos de maneio (one twelfth of the dotação net of cativos; liquidation by 9 January of the next year).
* 21: IGCP prior opinion (> 500 000 € per operation, > 1 250 000 € accumulated in the year).
* 22: IFAP de minimis (not recovering ≤ 100 €, not granting ≤ 10 €); minimum reposição 25 €.
* 24, 25: guarantees and loans control (prior information; quarterly / monthly reports by day 10; IFDR quarterly
  reports and transfers by the end of the following month).
* 27: «Tesouro português» card compulsory for electronic / credit-card payments; IGCP one-month delivery.
* 29: vehicles and immovables (prior authorization and exceptions; 3-for-1 scrapping in 2011; dispensation).
* 33: average payment period > 90 days: publication of debts overdue > 60 days, ban on new commitments.
* 35: special procedures in 2011 (≥ 3 consulted up to EU thresholds; urgent public tender conditions; 15 days).
* 40: education (n.º 3 processing service, n.º 7 cleaning contracts capped by chapter 03, n.º 9 time window).
* 41: no supplement for auxiliary professors on associate service; n.º 2 despacho condition.
* 44, 46, 47, 48: reporting deadlines.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Judgment facts, despachos, authorizations and list
  memberships are `Bool` inputs. Values set by other acts (EU thresholds, CCP art. 19 b) value, DL 170/2008 rule for
  electric vehicles) are parameters.
* Working days: Monday-Friday minus a caller-supplied holiday predicate. With no holiday, 15 working days after
  2011-03-01 is 2011-03-22 (`prazo9_sem_feriados`).
* 4 n.º 2: "até dois duodécimos por rubrica, com o limite de 30 000 por duodécimo" = each anticipated duodécimo
  counts at most 30 000 €, so the ceiling is `2 * min(duodécimo, 30 000 €)`. That ceiling (≤ 60 000 €) never reaches
  the 1 250 000 € of n.º 3 (`antecipacao4n2_abaixo_limiar4n3`).
* 9 n.º 2: "designadamente, nas seguintes situações" makes a)-g) an open list: the listed cases qualify and any
  other case qualifies on a judgment input (`enquadramentoOutro`).
* 9 n.º 8 vs n.º 7: balances of previous years "que não sejam integrados" in the 2011 Budget must be delivered within
  15 working days (2011-03-22 with no holiday) while integration may happen until 2011-05-30
  (`prazo9n8_antes_integracao`). Read with n.º 2, n.º 8 targets balances not proposed for transition; note only.
* 9 n.º 7 integrates in the 2011 Budget also the n.º 1 balances, which n.º 1 sends to the Treasury: read as their
  integration as Treasury revenue; note.
* 21 n.º 2: "montante acumulado de endividamento" = borrowing accumulated in the year including the operation.
* 29 n.º 3: "processo judicial pendente e para defesa dos créditos do Estado" read cumulatively.
* 6 n.º 2: "redução equivalente" = the allocation falls by the excess over the limit, not below zero.
* Weekend dates, no extension rule in the text (notes only): 11 n.º 1 2011-01-30 and 44 n.º 6 2011-05-15 are
  Sundays, 13 n.º 1 2012-01-07 is a Saturday (`datas_fim_de_semana`).
* 3 n.º 4 limits the release of February 2011 funds, a month that ended before publication; with the finding below.

## Findings
* `prazo3_anterior_aprovacao_e_vigor`: depends on the reading. Art. 3 n.º 1 says that the cativações
  «são registadas nos sistemas informáticos da Direcção-Geral do Orçamento (DGO) até 17 de Janeiro
  de 2011», and n.º 5 punishes the breach by some services with «a não autorização da transição dos
  saldos de gerência de 2010». That date is before the approval (2011-01-20), the publication
  (2011-03-01) and the entry into force (2011-03-02). Art. 90 says that the decree «produz efeitos a
  1 de Janeiro de 2011», which covers the date. The act implements the 2011 budget: it has no
  effects today.
  - n.º 1 creates the duty: its deadline was over before the rule existed, and the sanction of n.º 5
    falls on past conduct;
  - n.º 1 confirms a duty that the services already had by an earlier instruction, with the
    retroactive effect of art. 90. No defect.

## Left out
2 n.º 1 content of DL 155/92 art. 57 n.º 1 (not read); 4 n.º 4 and 5 n.º 1 content of the plan; 9 n.º 3 priority
clause; 11 n.º 2 content of the update; 25 n.º 2 content of the despacho; 27 n.os 3, 5; 33 n.os 1, 4, 5 (reporting
and contract clauses); 40 n.os 1, 2, 4-6, 8 (organisation); 44 n.º 7, 47 n.º 1 c), n.os 2, 4 (dates set elsewhere or
no condition).
-/

namespace Law.Acts.DL_29_A_2011.P013

open Law

/-! ## Dates and working days -/

/-- Source: DL 29-A/2011 [decreto] art. 91 (vigor 1900-01-01). Publication date (DR n.º 42/2011 of 2011-03-01);
the decree enters into force on the following day. -/
def publicacao : Date := ⟨2011, 3, 1⟩

/-- Source: DL 29-A/2011 [decreto] art. 91 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2011, 3, 2⟩ := by decide +kernel

/-- Source: DL 29-A/2011 [decreto] art. 90 (vigor 1900-01-01). The decree produces effects from 2011-01-01. -/
def producaoEfeitos : Date := ⟨2011, 1, 1⟩

/-- Council of Ministers approval date (signature block of the decree). -/
def aprovacao : Date := ⟨2011, 1, 20⟩

/-- A working day: Monday to Friday and not a holiday (holidays are an input). -/
def diaUtil (feriado : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !feriado t

/-- The first working day strictly after `t` (searching at most 31 days ahead). -/
def proxUtil (feriado : Date → Bool) (t : Date) : Date :=
  go 31 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | k + 1, d => if diaUtil feriado d then d else go k (d.addDays 1)

/-- The `n`-th working day after `t`. -/
def addDiasUteis (feriado : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => proxUtil feriado (addDiasUteis feriado t n)

/-- The month after `(y, m)`. -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m ≥ 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after `(y, m)`. -/
def diaMesSeguinte (y m d : Nat) : Date := let p := mesSeguinte y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after `(y, m)`. -/
def fimMesSeguinte (y m : Nat) : Date :=
  let p := mesSeguinte y m; ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Last month of quarter `q` (1-4). -/
def mesFimTrimestre (q : Nat) : Nat := 3 * q

/-! ## Article 2: financial regime of the State -/

inductive Entidade2 | escolaNaoSuperior | ramoForcasArmadas | outra
  deriving DecidableEq, Repr

inductive Regime2
  | plenaAdesao          -- full DL 155/92 regime
  | normasAntigas        -- norms of DL 155/92 art. 57 n.º 1 kept in force (n.º 1)
  | arts32_34_38         -- n.º 2 regime, 2011
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 2 n.os 1-2 (vigor 1900-01-01). Regime of a service: full adhesion keeps
the DL 155/92 regime; otherwise the old norms remain, except that in 2011 non-higher-education schools and the
three Armed Forces branches apply DL 155/92 arts. 32, 34 and 38. -/
def regime2 (plena : Bool) (e : Entidade2) (ano : Nat) : Regime2 :=
  if plena then .plenaAdesao
  else if e != .outra && ano == 2011 then .arts32_34_38 else .normasAntigas

/-- Source: DL 29-A/2011 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Deadline for creating the conditions of full
adhesion. -/
def plenaAdesao2 : Date := ⟨2011, 12, 31⟩

/-! ## Article 3: cativações -/

/-- Source: DL 29-A/2011 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Registration of the Lei 55-A/2010 art. 2
cativações in the DGO systems by 17 Jan 2011. -/
def registoCativos3 : Date := ⟨2011, 1, 17⟩

/-- Source: DL 29-A/2011 [decreto] art. 3 n.os 2 e 4 (vigor 1900-01-01). Reallocations (Lei 55-A/2010 art. 2
n.º 6) and the release of February 2011 funds may happen only after DGO verified the (correct) registration. -/
def podeReafetarOuLibertar3 (registoVerificado : Bool) : Bool := registoVerificado

/-- Source: DL 29-A/2011 [decreto] art. 3 n.º 3 (vigor 1900-01-01). State-Budget transfers to autonomous services
and funds are subject to the n.º 1 cativações: the transferable amount is the transfer net of its cativo. -/
def transferenciaDisponivel3 (transferencia cativo : Cents) : Cents := transferencia - cativo

/-- Source: DL 29-A/2011 [decreto] art. 3 n.º 5 (vigor 1900-01-01). A service funded only by own revenue that did
not comply with the article is refused the transition of its 2010 balances. -/
def transicaoSaldos2010Autorizavel3 (apenasReceitasProprias cumpriu : Bool) : Bool :=
  !apenasReceitasProprias || cumpriu

/-- Finding that depends on the reading: if art. 3 n.º 1 creates the duty, its deadline (to which
n.º 5 attaches the sanction) lies before the approval, publication and entry into force of the
decree. No defect if it confirms an earlier duty, with the effects of art. 90. -/
theorem prazo3_anterior_aprovacao_e_vigor :
    registoCativos3 < aprovacao ∧ registoCativos3 < publicacao ∧ registoCativos3 < entradaEmVigor := by
  decide +kernel

/-! ## Article 4: duodecimal regime -/

/-- Exceptions of art. 4 n.º 1 other than the value threshold of f). -/
inductive Excecao4
  | indemnizacoesSegSocialInstalacoesLocacaoSegurosDivida  -- a)
  | financiamentoNaoRG                                       -- b)
  | rgCofinanciados                                          -- c)
  | cap50Capital                                             -- d)
  | cga                                                      -- e)
  | reforcosInscricoes                                       -- g)
  | bolsasEnsinoSuperior                                     -- h)
  | fctFormacaoAvancada                                      -- i)
  | fundoFreguesias                                          -- j)
  | transferenciasLei55A                                     -- l)
  | organizacoesInternacionais                               -- m)
  | cap60e70Financas                                         -- n)
  | estrangeiro                                              -- o)
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 4 n.º 1 (vigor 1900-01-01). In 2011 a dotação follows the duodecimal regime
unless it falls under a)-o); f) exempts dotações of annual value not above 12 000 €. -/
def sujeitaDuodecimal4 (ano : Nat) (e : Option Excecao4) (valorAnual : Cents) : Bool :=
  ano == 2011 && e.isNone && decide (1200000 < valorAnual)

/-- Source: DL 29-A/2011 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Ceiling of the anticipation a 1st-degree senior
director may authorize on one rubric: up to two duodécimos, each counted at most 30 000 €, within the annual budget
(`restanteOrcamento`). -/
def antecipacaoMax4 (duodecimo restanteOrcamento : Cents) : Cents :=
  min restanteOrcamento (2 * min duodecimo 3000000)

/-- Source: DL 29-A/2011 [decreto] art. 4 n.º 2 (vigor 1900-01-01). An anticipation is within the director's power. -/
def antecipacaoDirigente4 (pedido duodecimo restante : Cents) : Bool :=
  decide (pedido ≤ antecipacaoMax4 duodecimo restante)

inductive Competente4 | entidadeAcordoOrcamento | financas
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 4 n.º 3 (vigor 1900-01-01). In autonomous services and funds, the total or
partial anticipation is authorized by the entity that agreed the budget, unless 1 250 000 € per dotação is exceeded,
in which case the finance minister authorizes (n.º 2 powers unaffected). -/
def competente4 (antecipacaoDotacao : Cents) : Competente4 :=
  if 125000000 < antecipacaoDotacao then .financas else .entidadeAcordoOrcamento

/-- Source: DL 29-A/2011 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Anticipation of other State-Budget dotações:
finance authorization, exceptional situation, consistent with art. 5 n.º 4. -/
def antecipacaoExcecional4 (autorizacaoFinancas excecional conjugadoArt5n4 : Bool) : Bool :=
  autorizacaoFinancas && excecional && conjugadoArt5n4

/-- The director's ceiling never exceeds 60 000 € ... -/
theorem antecipacaoMax4_le (d r : Cents) : antecipacaoMax4 d r ≤ 6000000 := by
  unfold antecipacaoMax4; unfold Cents at *; omega

/-- ... so an anticipation within n.º 2 never triggers the finance competence of n.º 3. -/
theorem antecipacao4n2_abaixo_limiar4n3 (p d r : Cents)
    (h : antecipacaoDirigente4 p d r = true) : competente4 p = .entidadeAcordoOrcamento := by
  have h1 := antecipacaoMax4_le d r
  simp only [antecipacaoDirigente4, decide_eq_true_eq] at h
  unfold competente4; unfold Cents at *
  rw [if_neg (by omega)]

/-- The 30 000 € cap binds only on dotações with duodécimo above 30 000 € (annual above 360 000 €). -/
theorem antecipacaoMax4_dois_duodecimos (d r : Cents) (hd : d ≤ 3000000) (hr : 2 * d ≤ r) :
    antecipacaoMax4 d r = 2 * d := by
  unfold antecipacaoMax4; unfold Cents at *; omega

/-! ## Article 5: budget discipline -/

/-- Source: DL 29-A/2011 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The quarterly revenue and expenditure plan is
communicated to DGO by 31 January. -/
def planoTrimestral5 : Date := ⟨2011, 1, 31⟩

/-- Source: DL 29-A/2011 [decreto] art. 5 n.º 2 (vigor 1900-01-01). In the last month of a quarter DGO may release
only the remaining accumulated amount programmed up to that quarter, if appropriation is available and commitments
are duly registered (arts. 11 and 12); otherwise nothing. -/
def libertacaoMaxUltimoMes5 (programadoAcumulado libertadoAcumulado : Cents)
    (dotacaoDisponivel registoCompromissos : Bool) : Cents :=
  if dotacaoDisponivel && registoCompromissos then max 0 (programadoAcumulado - libertadoAcumulado) else 0

/-- Source: DL 29-A/2011 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Alterations due to the quarterly limit or
flexible management are communicated by the end of the month before the last month of quarter `q`. -/
def prazoAlteracoes5 (y q : Nat) : Date :=
  let m := mesFimTrimestre q - 1; ⟨y, m, Date.daysInMonth y m⟩

theorem prazoAlteracoes5_2011 :
    (List.range 4).map (fun i => prazoAlteracoes5 2011 (i + 1)) =
      [⟨2011, 2, 28⟩, ⟨2011, 5, 31⟩, ⟨2011, 8, 31⟩, ⟨2011, 11, 30⟩] := by decide

/-- Source: DL 29-A/2011 [decreto] art. 5 n.º 4 a) (vigor 1900-01-01). Plan alterations increasing global expenditure
or reducing global revenue need finance authorization. -/
def alteracaoPlanoCareceFinancas5 (deltaDespesa deltaReceita : Cents) : Bool :=
  decide (0 < deltaDespesa) || decide (deltaReceita < 0)

/-- Source: DL 29-A/2011 [decreto] art. 5 n.º 4 b) (vigor 1900-01-01). A monthly release needs finance authorization
when it exceeds the accumulated appropriation available for the quarter divided by the remaining months (exact test). -/
def libertacaoCareceFinancas5 (libertacao dotacaoAcumulada : Cents) (mesesRemanescentes : Nat) : Bool :=
  decide (dotacaoAcumulada < libertacao * mesesRemanescentes)

/-! ## Article 6: debt limits -/

/-- Source: DL 29-A/2011 [decreto] art. 6 n.º 1 (vigor 1900-01-01). DGTF communicates the debt limits to the
reclassified public entities by 31 Jan 2011. -/
def comunicacaoLimites6 : Date := ⟨2011, 1, 31⟩

/-- Source: DL 29-A/2011 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Breach of the limit reduces the State-Budget
allocations to the entity by the excess (not below zero). -/
def verbasAposReducao6 (verbas divida limite : Cents) : Cents :=
  max 0 (verbas - max 0 (divida - limite))

theorem verbas6_intactas (v d l : Cents) (hv : 0 ≤ v) (h : d ≤ l) : verbasAposReducao6 v d l = v := by
  unfold verbasAposReducao6; unfold Cents at *; omega

/-! ## Article 9: transition of balances -/

/-- Source: DL 29-A/2011 [decreto] art. 9 n.os 1 e 8 (vigor 1900-01-01). Deadline: 15 working days after
publication (delivery of general-revenue balances; delivery of prior-year balances not integrated). -/
def prazo9 (feriado : Date → Bool) : Date := addDiasUteis feriado publicacao 15

theorem prazo9_sem_feriados : prazo9 (fun _ => false) = ⟨2011, 3, 22⟩ := by decide +kernel

/-- Situations listed in art. 9 n.º 2 a)-g). -/
inductive Situacao9
  | fundos | leisProgramacao | sns | doacoesMecenato | patrimonio | jogoCasinos | dividasAnteriores
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A 2010 own-revenue balance may transit to the
2011 Budget when, cumulatively, finance authorizes and it fits a situation such as a)-g) (open list). -/
def podeTransitar9 (receitasProprias exec2010 autorizadoFinancas : Bool) (s : Option Situacao9)
    (enquadramentoOutro : Bool) : Bool :=
  receitasProprias && exec2010 && autorizadoFinancas && (s.isSome || enquadramentoOutro)

inductive Destino9 | tesourariaEstado | igfss | transita2011
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 9 n.os 1, 2, 4 e 8 (vigor 1900-01-01). Destination of a balance:
general-revenue balances go to the Treasury; own-revenue balances transit if allowed, otherwise go to the Treasury,
or to IGFSS when they come from the social-security budget without origin in general revenue. -/
def destino9 (receitasGerais transitaAutorizada origemSegSocial : Bool) : Destino9 :=
  if receitasGerais then .tesourariaEstado
  else if origemSegSocial then .igfss
  else if transitaAutorizada then .transita2011 else .tesourariaEstado

/-- Source: DL 29-A/2011 [decreto] art. 9 n.º 5 (vigor 1900-01-01). 2011 general-revenue balances are delivered to
the Treasury by 31 Jan 2012. -/
def entregaSaldos2011_9 : Date := ⟨2012, 1, 31⟩

/-- Source: DL 29-A/2011 [decreto] art. 9 n.º 7 (vigor 1900-01-01). Integration of the n.os 1 and 2 balances in the
2011 Budget by 30 May 2011, without altering the art. 5 plan. -/
def integracao9 : Date := ⟨2011, 5, 30⟩

/-- Source: DL 29-A/2011 [decreto] art. 9 n.º 7 (vigor 1900-01-01). An integration is valid if timely and it does
not alter the art. 5 plan. -/
def integracaoValida9 (d : Date) (alteraPlano : Bool) : Bool := decide (d ≤ integracao9) && !alteraPlano

/-- The n.º 8 delivery deadline for non-integrated balances precedes the n.º 7 integration deadline (no holidays). -/
theorem prazo9n8_antes_integracao : prazo9 (fun _ => false) < integracao9 := by decide +kernel

/-- Source: DL 29-A/2011 [decreto] art. 9 n.os 9-10 (vigor 1900-01-01). Cativação applied by DGO for missed dates:
an amount equal to the balances not integrated or not delivered, except balances funded by EU transfers. -/
def cativacao9 (saldosEmFalta saldosUE : Cents) : Cents := max 0 (saldosEmFalta - saldosUE)

/-- Source: DL 29-A/2011 [decreto] art. 9 n.º 11 (vigor 1900-01-01). Spending transited balances requires special
credits and finance authorization, without altering the art. 5 plan. -/
def aplicacaoSaldos9 (creditosEspeciais autorizacaoFinancas alteraPlano : Bool) : Bool :=
  creditosEspeciais && autorizacaoFinancas && !alteraPlano

/-! ## Article 11: commitments -/

/-- Source: DL 29-A/2011 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Central-administration services register all
2011 commitments for certain, liquid and due expenses by 30 Jan 2011. -/
def registoCompromissos11 : Date := ⟨2011, 1, 30⟩

/-- Source: DL 29-A/2011 [decreto] art. 11 n.os 2-3 (vigor 1900-01-01). Permanent updating of commitments applies
except to direct awards (CCP art. 128) with contract price not above 5 000 €. -/
def atualizacaoObrigatoria11 (ajusteDiretoArt128 : Bool) (preco : Cents) : Bool :=
  !(ajusteDiretoArt128 && decide (preco ≤ 500000))

/-! ## Article 13: year-end deadlines -/

/-- Source: DL 29-A/2011 [decreto] art. 13 n.os 1 e 4 (vigor 1900-01-01). Charges must be payable by 7 Jan 2012;
payment authorizations not paid by then lapse. -/
def limitePagamento13 : Date := ⟨2012, 1, 7⟩

/-- Source: DL 29-A/2011 [decreto] art. 13 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be
paid by the n.º 1 limit. -/
def encargoPermitido13 (dataPagamentoPossivel : Date) : Bool := decide (dataPagamentoPossivel ≤ limitePagamento13)

/-- Source: DL 29-A/2011 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Lapse of a payment authorization. -/
def autorizacaoCaducada13 (pago : Bool) (dataValor : Date) : Bool :=
  !(pago && decide (dataValor ≤ limitePagamento13))

/-- Source: DL 29-A/2011 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Credit-release requests at DGO by 16 Dec 2011,
unless justified by the sector minister and authorized by finance. -/
def pedidoAdmissivel13 (d : Date) (justificadoSetor autorizadoFinancas : Bool) : Bool :=
  decide (d ≤ ⟨2011, 12, 16⟩) || (justificadoSetor && autorizadoFinancas)

/-- Source: DL 29-A/2011 [decreto] art. 13 n.º 3 (vigor 1900-01-01). For integrated services in the RAFE, means of
payment by 30 Dec 2011; file remissions reported to 31 Dec are allowed if the effective value date does not pass the
n.º 1 limit. -/
def emissaoValida13 (emissao : Date) (remissaoReportada31Dez : Bool) (dataValor : Date) : Bool :=
  decide (emissao ≤ ⟨2011, 12, 30⟩) ||
    (remissaoReportada31Dez && decide (dataValor ≤ limitePagamento13))

/-- Source: DL 29-A/2011 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Revenue originated or authorized by 31 Dec 2011
and collected by 19 Jan 2012 counts for the 2011 execution. -/
def receitaRelevante2011 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2011, 12, 31⟩) && decide (cobranca ≤ ⟨2012, 1, 19⟩)

/-- Weekend dates in the decree: 2011-01-30 and 2011-05-15 are Sundays, 2012-01-07 a Saturday. -/
theorem datas_fim_de_semana :
    registoCompromissos11.weekday = 6 ∧ limitePagamento13.weekday = 5 ∧
      (⟨2011, 5, 15⟩ : Date).weekday = 6 := by decide

/-! ## Article 17: health-subsystem discounts -/

inductive Eventualidade17
  | lei4_2007art52Empregador     -- a) at the employer's initiative: when the worker resumes work
  | lei4_2007art52Trabalhador    -- a) at the worker's initiative: during the absence
  | lei4_2009art13               -- b) discount on pay or deduction from the benefit, during the absence
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Whether the discount is paid after the worker
resumes work (otherwise during the absence). -/
def pagoAposRetoma17 : Eventualidade17 → Bool
  | .lei4_2007art52Empregador => true
  | _ => false

/-- Source: DL 29-A/2011 [decreto] art. 17 n.os 2-3 (vigor 1900-01-01). Under n.º 1 a) the amounts due are paid in
monthly installments of at most 1 % of base pay (exact test); applies to all public health subsystems. -/
def prestacaoValida17 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * 100000 ≤ remuneracaoBase * 1000)

/-- Minimum number of monthly installments: ceiling of the debt over 1 % of base pay. -/
def prestacoesMinimas17 (divida rb : Nat) : Nat :=
  if rb = 0 then 0 else (divida * 100 + rb - 1) / rb

theorem prestacoesMinimas17_exemplo : prestacoesMinimas17 25000 100000 = 25 := by decide

/-! ## Article 20: petty-cash funds -/

/-- Source: DL 29-A/2011 [decreto] art. 20 n.os 1, 2 e 4 (vigor 1900-01-01). A fundo de maneio may be set up to one
twelfth of the budget dotação net of cativos; above that it needs the finance and sector ministers. Also for
services with administrative and financial autonomy. -/
def fundoManeioPermitido20 (fundo dotacao cativos : Cents) (autorizacaoFinancas autorizacaoSetor : Bool) : Bool :=
  decide (12 * fundo ≤ dotacao - cativos) || (autorizacaoFinancas && autorizacaoSetor)

/-- Source: DL 29-A/2011 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Liquidation by 9 January of the following year. -/
def liquidacao20 (ano : Nat) : Date := ⟨ano + 1, 1, 9⟩

/-! ## Article 21: IGCP opinion -/

/-- Source: DL 29-A/2011 [decreto] art. 21 n.os 1-2 (vigor 1900-01-01). A financing operation of an autonomous
service or fund needs prior IGCP opinion if above 500 000 € or if the year's accumulated borrowing (including it)
exceeds 1 250 000 €. -/
def parecerIGCP21 (montante acumuladoAno : Cents) : Bool :=
  decide (50000000 < montante) || decide (125000000 < acumuladoAno + montante)

/-- Splitting into operations of 500 000 € escapes n.º 1 but the third one is caught by n.º 2. -/
theorem fracionamento21 :
    parecerIGCP21 50000000 0 = false ∧ parecerIGCP21 50000000 50000000 = false ∧
      parecerIGCP21 50000000 100000000 = true := by decide

/-! ## Article 22: reposições -/

/-- Source: DL 29-A/2011 [decreto] art. 22 n.º 2 (vigor 1900-01-01). In 2011 IFAP may opt not to recover amounts
not above 100 € per farmer, aid application or operation. -/
def ifapPodeNaoRecuperar22 (ano : Nat) (montante : Cents) : Bool := ano == 2011 && decide (montante ≤ 10000)

/-- Source: DL 29-A/2011 [decreto] art. 22 n.º 2 (vigor 1900-01-01). In 2011 IFAP may grant no aid when the amount
is not above 10 €. -/
def ifapPodeNaoConceder22 (ano : Nat) (montante : Cents) : Bool := ano == 2011 && decide (montante ≤ 1000)

/-- Source: DL 29-A/2011 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Minimum reposição for 2011 (current account,
accumulated): 25 €. -/
def reposicaoDevida22 (acumulado : Cents) : Bool := decide (2500 ≤ acumulado)

/-! ## Articles 24 and 25: guarantees and loans -/

/-- Source: DL 29-A/2011 [decreto] art. 24 b) (vigor 1900-01-01). Quarterly report of guaranteed operations to DGTF
by day 10 of the month after quarter `q` of year `y`. -/
def prazoGarantias24 (y q : Nat) : Date := diaMesSeguinte y (mesFimTrimestre q) 10

/-- Source: DL 29-A/2011 [decreto] art. 24 a) (vigor 1900-01-01). A guarantee may be granted only after prior
information from DGTF on its fit within the limit. -/
def garantiaConcedivel24 (informacaoPreviaDGTF : Bool) : Bool := informacaoPreviaDGTF

/-- Source: DL 29-A/2011 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Loans and active operations: prior DGO
information; monthly registration by day 10 of the following month. -/
def prazoEmprestimos25 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 29-A/2011 [decreto] art. 25 n.os 4-5 (vigor 1900-01-01). IFDR quarterly report and transfer of
reimbursed amounts to DGTF by the end of the month after the quarter. -/
def prazoIFDR25 (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

theorem prazos24_25_q4 :
    prazoGarantias24 2011 4 = ⟨2012, 1, 10⟩ ∧ prazoIFDR25 2011 4 = ⟨2012, 1, 31⟩ ∧
      prazoIFDR25 2011 1 = ⟨2011, 4, 30⟩ := by decide

/-! ## Article 27: «Tesouro português» card -/

/-- Source: DL 29-A/2011 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Electronic or credit-card payments by entities
under treasury unity are allowed only with the «Tesouro português» card. -/
def pagamentoPermitido27 (unidadeTesouraria eletronicoOuCartao cartaoTesouro : Bool) : Bool :=
  !(unidadeTesouraria && eletronicoOuCartao) || cartaoTesouro

/-- Source: DL 29-A/2011 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The card must be used whenever it yields more
favourable acquisition conditions. -/
def usoObrigatorio27 (condicoesMaisFavoraveis : Bool) : Bool := condicoesMaisFavoraveis

/-- Source: DL 29-A/2011 [decreto] art. 27 n.º 4 (vigor 1900-01-01). IGCP provides the card within one month of the
request (reading: same day of the next month, clipped to the month's length). -/
def prazoCartao27 (pedido : Date) : Date :=
  let p := mesSeguinte pedido.y pedido.m; ⟨p.1, p.2, min pedido.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Article 29: vehicles and immovables -/

inductive Operacao29 | aquisicao | permuta | aluguer (dias : Nat) | locacaoOperacional
  deriving DecidableEq, Repr

/-- Exceptions of art. 29 n.º 1 a)-e). -/
inductive Excecao29 | seguranca | defesaLPM | protecaoCivil | florestasConservacao | emergenciaMedica
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Acquisition, exchange, rental above 60 days
(consecutive or not) or operating lease of motor vehicles by State services (autonomous ones included) needs prior
finance authorization, except vehicles under a)-e). For a), the security vehicles must be exclusively assigned to
authority powers (`afetoAutoridade`). -/
def autorizacaoVeiculo29 (op : Operacao29) (e : Option Excecao29) (afetoAutoridade : Bool) : Bool :=
  let abrangida := match op with
    | .aluguer d => decide (60 < d)
    | _ => true
  let excecionado := match e with
    | some .seguranca => afetoAutoridade
    | some _ => true
    | none => false
  abrangida && !excecionado

/-- Source: DL 29-A/2011 [decreto] art. 29 n.os 2-3 (vigor 1900-01-01). Onerous acquisition or exchange of
immovables, or onerous constitution of real rights over them, needs prior finance authorization, except cases arising
from a pending judicial process and for the defence of State credits (cumulative reading). -/
def autorizacaoImovel29 (onerosoOuPermuta processoPendente defesaCreditos : Bool) : Bool :=
  onerosoOuPermuta && !(processoPendente && defesaCreditos)

/-- Source: DL 29-A/2011 [decreto] art. 29 n.os 4, 6 e 7 (vigor 1900-01-01). In 2011, vehicles scrapped (art. 16
of DL 170/2008) for `n` onerous fleet-renewal acquisitions: three each, counting the ministry's vehicles, unless
dispensed by finance despacho in reasoned exceptional cases. -/
def abatesExigidos29 (ano n : Nat) (dispensaFinancas : Bool) : Nat :=
  if ano == 2011 && !dispensaFinancas then 3 * n else 0

/-- Source: DL 29-A/2011 [decreto] art. 29 n.os 5 e 7 (vigor 1900-01-01). Electric vehicles follow DL 170/2008
art. 9 n.º 2 (its scrapping count is a parameter here), unless dispensed under n.º 7. -/
def abatesEletrico29 (abatesDL170art9n2 : Nat) (dispensaFinancas : Bool) : Nat :=
  if dispensaFinancas then 0 else abatesDL170art9n2

/-! ## Article 33: payment periods -/

/-- Source: DL 29-A/2011 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Direct and indirect State administration and
public companies with average payment period above 90 days publish, quarterly, their debts overdue more than 60 days. -/
def obrigadoDivulgar33 (pmp : Nat) : Bool := decide (90 < pmp)

/-- Source: DL 29-A/2011 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Debts listed: certain, liquid and due for more
than 60 days. -/
def dividaListada33 (vencidaHaDias : Nat) : Bool := decide (60 < vencidaHaDias)

/-- Source: DL 29-A/2011 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Update deadline for quarter `q`: end of the
month after the quarter. -/
def prazoDivulgacao33 (y q : Nat) : Date := fimMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 29-A/2011 [decreto] art. 33 n.º 3 (vigor 1900-01-01). A service with average payment period above
90 days at quarter end may assume new commitments only after reducing it to at most 90 days, or with exceptional
justified authorization of the sector minister. -/
def podeAssumirCompromissos33 (pmpFimTrimestre pmpAtual : Nat) (autorizacaoSetor : Bool) : Bool :=
  decide (pmpFimTrimestre ≤ 90) || decide (pmpAtual ≤ 90) || autorizacaoSetor

/-! ## Article 35: special procedures -/

/-- Source: DL 29-A/2011 [decreto] art. 35 n.os 1-3 (vigor 1900-01-01). In 2011, negotiation or direct award for
goods, services or works for budget-consolidation measures: up to the EU thresholds, with at least three entities
consulted (dispensable, e.g. INE statistical tasks) and prior authorization of finance (or social security). -/
def procedimentoEspecial35 (ano : Nat) (valor limiarUE : Cents) (consultadas : Nat)
    (dispensaConsulta consolidacao autorizacaoPrevia : Bool) : Bool :=
  ano == 2011 && consolidacao && autorizacaoPrevia && decide (valor ≤ limiarUE) &&
    (dispensaConsulta || decide (3 ≤ consultadas))

/-- Source: DL 29-A/2011 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Urgent public tender for works: co-financed by
EU funds, value below CCP art. 19 b) (parameter), lowest-price award criterion. -/
def concursoUrgente35 (cofinanciado : Bool) (valor limiarArt19b : Cents) (maisBaixoPreco : Bool) : Bool :=
  cofinanciado && decide (valor < limiarArt19b) && maisBaixoPreco

/-- Source: DL 29-A/2011 [decreto] art. 35 n.º 6 (vigor 1900-01-01). Minimum period for tenders under n.º 4: 15 days. -/
def prazoPropostasValido35 (dias : Nat) : Bool := decide (15 ≤ dias)

/-! ## Article 40: education -/

/-- Source: DL 29-A/2011 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Allowances of staff in internal mobility paid by
the origin service, or posted in a public basic/secondary school, are processed by the service where they work when
the origin service is also such a school (otherwise by the origin service). -/
def processadoNoServicoDeFuncoes40 (origemEscolaBasicaSecundaria : Bool) : Bool := origemEscolaBasicaSecundaria

/-- Source: DL 29-A/2011 [decreto] art. 40 n.os 7-8 (vigor 1900-01-01). Fixed-term part-time cleaning contracts,
authorized by the regional education directorate, within the amounts of chapter 03 of the Education budget. -/
def contratoLimpezaPermitido40 (autorizadoDRE : Bool) (encargosTotais montanteCap03 : Cents) : Bool :=
  autorizadoDRE && decide (encargosTotais ≤ montanteCap03)

/-- Source: DL 29-A/2011 [decreto] art. 40 n.º 9 (vigor 1900-01-01). During 2011 and until the end of the 2010-2011
school year, DL 137/2010 art. 6 n.º 2 does not apply to zone team leaders and guards (DL 117/2009 art. 8 applies). -/
def regimeDL117aplicavel40 (d : Date) (fimAnoEscolar : Date) : Bool :=
  decide (⟨2011, 1, 1⟩ ≤ d) && decide (d ≤ fimAnoEscolar)

/-! ## Article 41: higher education -/

/-- Source: DL 29-A/2011 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Supplement for an auxiliary professor assigned
associate-professor service: none. -/
def acrescimoAuxiliar41 (_servicoAssociado : Bool) : Cents := 0

/-- Source: DL 29-A/2011 [decreto] art. 41 n.º 2 (vigor 1900-01-01). The listed chapter 04 / chapter 50 dotações may
be used only by despacho of the science and higher-education minister. -/
def dotacaoUtilizavel41 (despachoMCTES : Bool) : Bool := despachoMCTES

/-! ## Articles 44, 46, 47 and 48: reporting deadlines -/

/-- Source: DL 29-A/2011 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Monthly execution accounts and budget
alterations of month `m`: by day 10 of the following month. -/
def prazoMensal44 (y m : Nat) : Date := diaMesSeguinte y m 10

/-- Source: DL 29-A/2011 [decreto] art. 44 n.os 3-4 (vigor 1900-01-01). Quarterly: financing operations by day 10,
execution report, forecast and debt by day 30 of the month after the quarter. -/
def prazoTrimestral44 (y q : Nat) (relatorio : Bool) : Date :=
  diaMesSeguinte y (mesFimTrimestre q) (if relatorio then 30 else 10)

/-- Source: DL 29-A/2011 [decreto] art. 44 n.º 5 (vigor 1900-01-01). EU-funds information by 15 February and by
10 August. -/
def prazosFundosUE44 (y : Nat) : List Date := [⟨y, 2, 15⟩, ⟨y, 8, 10⟩]

/-- Source: DL 29-A/2011 [decreto] art. 44 n.º 6 (vigor 1900-01-01). 2010 accounts with self-financing and
equilibrium information by 15 May 2011. -/
def prestacaoContas2010_44 : Date := ⟨2011, 5, 15⟩

/-- Source: DL 29-A/2011 [decreto] art. 46 n.os 1-2 (vigor 1900-01-01). Monthly register of charges assumed and
unpaid by day 15 of the following month, compulsory even when all amounts are zero. -/
def prazoEncargos46 (y m : Nat) : Date := diaMesSeguinte y m 15

/-- Source: DL 29-A/2011 [decreto] art. 46 n.º 2 (vigor 1900-01-01). The register is due whatever the amounts. -/
def registoObrigatorio46 (_saldoInicial _saldoFinal _encargos : Cents) : Bool := true

/-- Source: DL 29-A/2011 [decreto] art. 47 n.º 1 a), b), d) e e) (vigor 1900-01-01). Reclassified entities: monthly
trial balance and quarterly forecasts by the end of the following month; debt and assets by day 30 of the month after
the quarter; balance and results estimate by 28 February of the following year. -/
def prazoMensal47 (y m : Nat) : Date := fimMesSeguinte y m

/-- Source: DL 29-A/2011 [decreto] art. 47 n.º 1 e) (vigor 1900-01-01). Debt and assets: day 30 of the month after
the quarter. -/
def prazoDivida47 (y q : Nat) : Date := diaMesSeguinte y (mesFimTrimestre q) 30

/-- Source: DL 29-A/2011 [decreto] art. 47 n.º 1 d) (vigor 1900-01-01). Estimate of the balance sheet and results of
year `y`: by 28 February of `y + 1`. -/
def prazoEstimativa47 (y : Nat) : Date := ⟨y + 1, 2, 28⟩

/-- Source: DL 29-A/2011 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Failure to report is a management deficiency of
the entity. -/
def deficienciaGestao47 (cumpriuInformacao : Bool) : Bool := !cumpriuInformacao

/-- Source: DL 29-A/2011 [decreto] art. 48 (vigor 1900-01-01). Base information for the Conta Geral do Estado is
given to DGO by 15 May (year `y` set by the circular; parameter). -/
def prazoCGE48 (y : Nat) : Date := ⟨y, 5, 15⟩

end Law.Acts.DL_29_A_2011.P013
