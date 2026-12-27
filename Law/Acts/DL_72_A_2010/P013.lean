import Law.Common
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 72-A/2010 (execution of the 2010 State Budget), batch 013

Published in DR n.º 117/2010, 1.º Suplemento, Série I, of 2010-06-18 (header of the DB text). Art. 94 (read): "entra em
vigor no dia seguinte ao da sua publicação" (`entradaEmVigor` = 2010-06-19). Art. 93 (read): "produz efeitos a 1 de
Janeiro de 2010".

## Articles formalized (`DL 72-A/2010 [decreto]`)
3 (cativações 20 % / 7,5 % / 40 %, 20 % reserve on rubric 04 revenue, finance despacho to release),
4 (duodecimal regime in 2010, exceptions a)-n) with the 12 000 € threshold, anticipation of up to two duodécimos
capped at 30 000 € each, SFA competence up to 1 250 000 €), 6 (transition and delivery of balances: 30 working days,
30 days, 31 Jan 2011, cativação on default, special credits), 11 (year-end dates), 16 (ADSE discounts during absence,
monthly instalments ≤ 1 % of base pay), 19 (CGA charges by day 15), 20 (fundos de maneio ≤ 1/12, liquidation by 9 Jan),
22 (IGCP parecer above 500 000 € or cumulative 1 250 000 €), 23 (minimum reposição 25 €, IFAP 100 € / 10 €),
25 (quarterly guarantee report by day 10), 26 (monthly loan report by day 10), 27 (treasury unity, 5 % dispensation),
29 (vehicles and immovables: prior authorization, exceptions, three-for-one scrapping), 33 (average payment period
over 90 days), 36 (retention up to 25 %, proportional split), 40 (extension of fixed-term contracts),
47 n.º 3 / n.º 7 / n.º 8, 48, 49 (10 % cut in 2010), 56, 58, 59, 65 (reporting deadlines), 60 (10 % retention).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentages are kept exact (units of 10⁻⁵ cent) unless the
  statute rounds; where a cap is compared, the comparison is done exactly by cross-multiplication. Despachos,
  authorizations, list memberships and "devidamente fundamentado" are `Bool` inputs.
* Working days: Monday-Friday minus a caller-supplied holiday predicate (holidays are outside the text).
  "30 dias" (art. 6 n.º 6) counted from the day after the entry into force with `Date.addDays`.
* "Até ao dia N do mês seguinte" = day N of the month after the reference month; "até ao final do mês seguinte ao fim
  do trimestre" = last day of the month after the quarter's last month.
* The fixed dates for an act that depend on a year (arts. 19, 20 n.º 3, 25, 26, 33 n.º 2, 56 n.os 2
  to 5, 58 and 65) pass from a Sunday or holiday of the national calendar to the next working day
  (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not move them. The other
  reading, that the named day is the last one even then, is not followed. The single dates of arts.
  6 n.º 7, 11, 56 n.º 6 and 59 are working days or a Saturday, so they stay as written. Municipal
  holidays are not in the calendar.
* Art. 4 n.º 2 "antecipação até dois duodécimos por rubrica, com o limite de 30 000 €, por duodécimo": read as at most
  two duodécimos, each anticipated portion at most 30 000 € (so at most 60 000 € per rubric, `antecipacao4_max60000`).
* Art. 6 n.º 2: the list a)-h) is "designadamente" (open); fitting it is a judgment input, and the exception requires
  it cumulatively with the finance authorization.
* Art. 29 n.º 1: the "por prazo superior a 60 dias" qualifies only "o aluguer"; acquisition, exchange and operating
  lease always need the authorization unless an exception a)-e) applies.
* Art. 33 n.º 3: the new-commitment ban binds only the administração directa e indirecta (not empresas públicas, which
  n.º 2 does include); reducing the period "no mínimo para aquele limiar" means ≤ 90 days.
* Art. 36: 25 % of the payment is taken rounded down to the cent (the text gives no rounding); the n.º 5 split is
  proportional, each share rounded down.
* Art. 40 n.º 2 "prorrogados pelo prazo de um ano ou até à respectiva conclusão": read as whichever comes first.
* Art. 60 applies to the duties of "a presente secção" (Secção III of Capítulo I: arts. 56, 58, 59); art. 65 is in
  Capítulo II and has no retention attached in this batch.

## Findings
* Arts. 59 and 56 n.º 6: they set the deadlines «até 15 de Junho de 2010» and «Até 15 de Maio de
  2010», but the decree-law was published on 18 June 2010 and entered into force on 19 June 2010, so
  both had already passed (`prazo59_antes_da_vigencia`, `prazo56n6_antes_da_vigencia`). Art. 93
  (effects from 1 January 2010) does not reopen them. Only that is claimed. That an entity is in
  default, with the 10 % retention of art. 60 n.º 1, on the first day in force is not claimed:
  nobody would apply the retention for a deadline that ended before the rule existed.
  `retencao60_literal_positiva_apos_prazos` only computes the words as written. The act executes the
  2010 budget (art. 1).

## Notes (not findings)
* Art. 56 n.os 5 to 7 have no verb ("Até 15 de Fevereiro ..., a receita arrecadada ..."); they read as further items
  the SFA "devem registar" (n.º 1), and are modelled so.
* Art. 6 n.º 6 (30 days from 2010-06-19 = 2010-07-19) falls before the n.º 2 deadline (30 working days from
  publication: 2010-07-30 with no holiday): `prazo6n6_antes_prazo6n2`. Different balances, so no conflict.
* Art. 6 n.º 2 cites "n.os 6 e 7 e ... artigo 114.º da Lei n.º 62/2007" without saying of which article n.os 6 and 7
  are; this only preserves other rules and changes nothing here.
* Art. 47 n.º 3 says who processes the pay of teachers in mobility only when the origin service is also a school; the
  other case is left to the general rule (modelled as "origin service").
* Art. 65 n.º 2 a): the IGFSS registers by day 18 data it receives by day 7, days named 11 apart
  (`prazos65_dias_nomeados`).

## Left out
* Art. 3 n.º 4 (scope of n.º 3 by reference to Lei 12-A/2008), art. 40 n.º 1 (preference regime by reference),
  art. 47 n.os 1, 2, 4-6, 9, 10 and art. 58 n.os 2-4 (organisational), art. 36 n.º 4 (reference to DL 411/91),
  art. 33 n.os 1, 4, 5 (reporting and contract-content duties without a decidable condition beyond the period).
-/

namespace Law.Acts.DL_72_A_2010.P013

open Law

/-! ## Dates, months and working days -/

/-- Source: DL 72-A/2010 [decreto] art. 94 (vigor 1900-01-01). Publication date (DR n.º 117/2010 of 2010-06-18). -/
def publicacao : Date := ⟨2010, 6, 18⟩

/-- Source: DL 72-A/2010 [decreto] art. 94 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2010, 6, 19⟩ := by decide +kernel

/-- The month after `(y, m)`. -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after `(y, m)`. -/
def diaDoMesSeguinte (y m d : Nat) : Date := ⟨(mesSeguinte y m).1, (mesSeguinte y m).2, d⟩

/-- Last day of the month after `(y, m)`. -/
def fimDoMesSeguinte (y m : Nat) : Date :=
  ⟨(mesSeguinte y m).1, (mesSeguinte y m).2, Date.daysInMonth (mesSeguinte y m).1 (mesSeguinte y m).2⟩

/-- Last month of quarter `q` (1 to 4). -/
def ultimoMesTrimestre (q : Nat) : Nat := 3 * q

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

/-! ## Art. 3 — cativações -/

/-- The rubrics listed in art. 3 n.º 1 a)-f), and any other rubric. -/
inductive Rubrica3
  | horasExtraordinarias     -- a) 01.02.02
  | trabalhoNocturno         -- b) 01.02.10
  | outrosAbonos             -- c) 01.02.14
  | comunicacoes             -- d) 02.02.09
  | representacao            -- e) 02.02.11
  | assistenciaTecnica       -- f) 02.02.19
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 72-A/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cativo of 20 % of the initial allotment of a listed
rubric in the functioning budget of an integrated service or SFA, exact in 10⁻⁵ cent; 0 otherwise. -/
def cativo3n1 (orcamentoFuncionamento : Bool) (r : Rubrica3) (dotacaoInicial : Cents) : Int :=
  if orcamentoFuncionamento && r != .outra then scaled dotacaoInicial 20000 else 0

/-- Source: DL 72-A/2010 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Additional cativo of 7,5 % of chapter 50 expenses
under national financing, save the exception of Lei 3-B/2010 art. 2 n.º 2 (an input), exact in 10⁻⁵ cent. -/
def cativo3n2 (capitulo50FinNacional : Cents) (excecaoLei3B : Bool) : Int :=
  if excecaoLei3B then 0 else scaled capitulo50FinNacional 7500

/-- Source: DL 72-A/2010 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Cativo of 40 % of the personnel allotments meant for
the gestionary and exceptional pay-position changes and performance awards (including, by n.º 4, those reported to
1 January 2010), exact in 10⁻⁵ cent. -/
def cativo3n3 (dotacaoAlteracoesEPremios : Cents) : Int := scaled dotacaoAlteracoesEPremios 40000

/-- Source: DL 72-A/2010 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Reserve: 20 % of the SFA revenue collected under
rubric 04 «Taxas, multas e outras penalidades», exact in 10⁻⁵ cent. -/
def reserva3n5 (receitaRubrica04 : Cents) : Int := scaled receitaRubrica04 20000

/-- Source: DL 72-A/2010 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Releasing or using cativos or the reserve, wholly or
partly, requires a despacho of the finance minister. -/
def podeUsarCativo3 (despachoFinancas : Bool) : Bool := despachoFinancas

/-! ## Art. 4 — duodecimal regime -/

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 1 f) (vigor 1900-01-01). Allotments of annual value not above
12 000 € are outside the duodecimal regime. -/
def limiteDuodecimal4f : Cents := 1200000

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 1 (vigor 1900-01-01). In 2010 every allotment is subject to the
duodecimal regime, except those in a)-e), g)-n) (`excecaoListada`, classified by the caller) and those of annual
value ≤ 12 000 € (f). -/
def sujeitaDuodecimos (ano : Nat) (excecaoListada : Bool) (valorAnual : Cents) : Bool :=
  ano == 2010 && !excecaoListada && decide (valorAnual > limiteDuodecimal4f)

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Cap on each anticipated duodécimo authorized by a
top-level director: 30 000 €. -/
def limitePorDuodecimo4 : Cents := 3000000

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A 1st-degree senior director may authorize, within
the annual budget, anticipating up to two duodécimos per rubric, each anticipated portion ≤ 30 000 €. -/
def dirigentePodeAntecipar (duodecimos : List Cents) (dentroDoOrcamento : Bool) : Bool :=
  dentroDoOrcamento && decide (duodecimos.length ≤ 2) && duodecimos.all (fun a => decide (0 ≤ a ∧ a ≤ limitePorDuodecimo4))

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The finance minister may anticipate other
duodécimos only in exceptional situations, on a reasoned proposal, after other solutions are exhausted. -/
def financasPodeAntecipar (excecional propostaFundamentada outrasSolucoesEsgotadas : Bool) : Bool :=
  excecional && propostaFundamentada && outrasSolucoesEsgotadas

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Above this amount per allotment the SFA anticipation
needs the finance minister: 1 250 000 €. -/
def limiteSFA4 : Cents := 125000000

/-- Who authorizes an SFA anticipation under art. 4 n.º 4. -/
inductive Autoridade4
  | entidadeQueDeuAcordo
  | ministroFinancas
  deriving DecidableEq, Repr

/-- Source: DL 72-A/2010 [decreto] art. 4 n.º 4 (vigor 1900-01-01). In SFA the entity that approved the budget authorizes
anticipations, unless the amount per allotment exceeds 1 250 000 € (then the finance minister). The n.º 2 power of the
director is kept ("sem prejuízo do disposto no n.º 2"). -/
def autoridadeSFA4 (montantePorDotacao : Cents) : Autoridade4 :=
  if montantePorDotacao > limiteSFA4 then .ministroFinancas else .entidadeQueDeuAcordo

/-- Under art. 4 n.º 2 a director never anticipates more than 60 000 € on one rubric. -/
theorem antecipacao4_max60000 (ds : List Cents) (o : Bool) (h : dirigentePodeAntecipar ds o = true) :
    ds.foldr (· + ·) 0 ≤ 6000000 := by
  unfold dirigentePodeAntecipar at h
  simp only [Cents] at *
  match ds with
  | [] => decide
  | [a] => simp [limitePorDuodecimo4] at h ⊢; omega
  | [a, b] => simp [limitePorDuodecimo4] at h ⊢; omega
  | _ :: _ :: _ :: _ => simp at h

/-! ## Art. 6 — transition of balances -/

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 2 (vigor 1900-01-01). 2009 balances not covered by n.º 1 are delivered to
the State Treasury within 30 working days of publication. -/
def prazo6n2 (feriado : Date → Bool) : Date := addDiasUteis feriado publicacao 30

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 2 (vigor 1900-01-01). A 2009 balance must be delivered unless it is an
n.º 1 balance (EU funds and national co-financing) or, cumulatively, the finance minister authorizes the transition and
it fits the (open) list a)-h). -/
def deveEntregar6 (saldoN1 autorizacaoFinancas enquadraSituacao : Bool) : Bool :=
  !saldoN1 && !(autorizacaoFinancas && enquadraSituacao)

/-- Recipient of a delivered balance. -/
inductive Destino6
  | tesourariaEstado
  | igfss
  deriving DecidableEq, Repr

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Balances arising from social-security budget revenue
not originating in general State revenue go to the IGFSS; others to the State Treasury. -/
def destino6 (origemSegSocialNaoRG : Bool) : Destino6 :=
  if origemSegSocialNaoRG then .igfss else .tesourariaEstado

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 5 a) (vigor 1900-01-01). The unexecuted PIDDAC amount of 2 800 000 € for
NAVTEX - GMDSS transits to 2010 for the same purpose. -/
def verbaNavtex6 : Cents := 280000000

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 6 (vigor 1900-01-01). The balances of n.os 1 and 5 are integrated within
30 days of the entry into force. -/
def prazo6n6 : Date := entradaEmVigor.addDays 30

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 7 (vigor 1900-01-01). 2010 balances from general revenue are delivered to
the Treasury by 31 January 2011. -/
def prazo6n7 : Date := ⟨2011, 1, 31⟩

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 8 (vigor 1900-01-01). Failure under n.os 2, 6 or 7: DGO cativates an
amount equal to the balances not integrated or not delivered (in cents). -/
def cativacao6n8 (saldoDevido saldoCumprido : Cents) : Cents := max 0 (saldoDevido - saldoCumprido)

/-- Source: DL 72-A/2010 [decreto] art. 6 n.º 9 (vigor 1900-01-01). Spending transited balances only through special
credits and after finance authorization. -/
def podeGastarSaldo6 (creditoEspecial autorizacaoFinancas : Bool) : Bool := creditoEspecial && autorizacaoFinancas

theorem prazo6n6_eq : prazo6n6 = ⟨2010, 7, 19⟩ := by decide +kernel

/-- With no holiday, the 30 working days of art. 6 n.º 2 end on 2010-07-30, after the n.º 6 deadline. -/
theorem prazo6n6_antes_prazo6n2 :
    prazo6n2 (fun _ => false) = ⟨2010, 7, 30⟩ ∧ prazo6n6 < prazo6n2 (fun _ => false) := by
  decide +kernel

/-! ## Art. 11 — year-end dates -/

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Last payment date for charges: 7 January 2011. -/
def limitePagamento11 : Date := ⟨2011, 1, 7⟩

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be paid
by 7 January 2011. -/
def encargoPermitido11 (pagavelAte : Date) : Bool := decide (pagavelAte ≤ limitePagamento11)

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Credit-release requests reach the DGO delegations
by 17 December 2010, save exceptions justified by the tutelary member and authorized by the finance minister. -/
def pedidoTempestivo11 (entrada : Date) (justificado autorizado : Bool) : Bool :=
  decide (entrada ≤ ⟨2010, 12, 17⟩) || (justificado && autorizado)

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 3 (vigor 1900-01-01). All operations of the delegations by
23 December 2010. -/
def operacaoTempestiva11 (d : Date) : Bool := decide (d ≤ ⟨2010, 12, 23⟩)

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Integrated services in the RAFE issue payment means
by 29 December 2010; re-issues reported to 31 December 2010 are valid if the value date is not after 7 January 2011. -/
def meioPagamentoValido11 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ limitePagamento11) else decide (emissao ≤ ⟨2010, 12, 29⟩)

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 5 (vigor 1900-01-01). A payment authorization not paid by 7 January 2011
lapses. -/
def autorizacaoCaducada11 (pagoEm : Option Date) : Bool :=
  match pagoEm with
  | some d => decide (limitePagamento11 < d)
  | none => true

/-- Source: DL 72-A/2010 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Revenue originated or authorized by 31 December 2010
and collected by 19 January 2011 counts for the 2010 execution. -/
def cobrancaRelevaPara2010 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2010, 12, 31⟩) && decide (cobranca ≤ ⟨2011, 1, 19⟩)

/-- A re-issue may carry a value date after the 29 December cut-off for ordinary issues, up to 7 January. -/
theorem reemissao11_mais_tarde :
    meioPagamentoValido11 ⟨2011, 1, 7⟩ true ⟨2011, 1, 7⟩ = true ∧
    meioPagamentoValido11 ⟨2010, 12, 30⟩ false ⟨2010, 12, 30⟩ = false := by decide

/-! ## Art. 16 — ADSE discounts during absence -/

/-- Source: DL 72-A/2010 [decreto] art. 16 n.º 2 (vigor 1900-01-01). For n.º 1 a) the amounts due are paid in monthly
instalments of at most 1 % of base pay (exact comparison). -/
def prestacaoValida16 (prestacao remuneracaoBase : Nat) : Bool := decide (100 * prestacao ≤ remuneracaoBase)

/-- Source: DL 72-A/2010 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Discounts are due even without work: a) for the
eventualities of Lei 4/2007 art. 52 (by the employer on return, or by the worker during the absence) and b) for those of
Lei 4/2009 art. 13 (by deduction from pay or subsidy); n.º 3 extends this to the other public health subsystems. -/
def descontoDevido16 (eventualidadeLei4_2007 eventualidadeLei4_2009 : Bool) : Bool :=
  eventualidadeLei4_2007 || eventualidadeLei4_2009

/-- A debt equal to one month of base pay needs at least 100 monthly instalments under art. 16 n.º 2. -/
theorem prestacoes16_um_mes_minimo100 (base i k : Nat) (hb : 0 < base)
    (hi : prestacaoValida16 i base = true) (hk : base ≤ k * i) : 100 ≤ k := by
  simp only [prestacaoValida16, decide_eq_true_eq] at hi
  have hpos : 0 < i := by
    rcases Nat.eq_zero_or_pos i with h | h
    · subst h; omega
    · exact h
  have : 100 * i ≤ k * i := Nat.le_trans hi hk
  exact Nat.le_of_mul_le_mul_right this hpos

/-! ## Art. 19 — CGA charges -/

/-- Source: DL 72-A/2010 [decreto] art. 19 (vigor 1900-01-01). Third-party charges for pensions paid by the CGA are
delivered by day 15 of the month in which the pensions are paid. -/
def prazo19 (ano mes : Nat) : Date := Law.Prazos.passaFim ⟨ano, mes, 15⟩

/-- 15 August 2010 is a Sunday. -/
example : prazo19 2010 8 = ⟨2010, 8, 16⟩ := by decide +kernel

/-! ## Art. 20 — fundos de maneio -/

/-- Source: DL 72-A/2010 [decreto] art. 20 n.os 1, 2 and 4 (vigor 1900-01-01). The managing bodies may set a fundo de
maneio up to one twelfth of the budget allotment; above it, both finance and the tutelary minister must authorize. -/
def fundoManeioPermitido (fundo dotacao : Nat) (autorizacaoFinancasETutela : Bool) : Bool :=
  decide (12 * fundo ≤ dotacao) || autorizacaoFinancasETutela

/-- Source: DL 72-A/2010 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The fundo is liquidated by 9 January of the year
after the one it concerns. -/
def prazoLiquidacao20 (ano : Nat) : Date := Law.Prazos.passaFim ⟨ano + 1, 1, 9⟩

/-- 9 January 2011 is a Sunday. -/
example : prazoLiquidacao20 2010 = ⟨2011, 1, 10⟩ := by decide +kernel

/-! ## Art. 22 — IGCP parecer -/

/-- Source: DL 72-A/2010 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Single operation threshold: 500 000 €. -/
def limiteOperacao22 : Nat := 50000000

/-- Source: DL 72-A/2010 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Cumulative annual borrowing threshold:
1 250 000 €. -/
def limiteAcumulado22 : Nat := 125000000

/-- Source: DL 72-A/2010 [decreto] art. 22 n.os 1 and 2 (vigor 1900-01-01). A financing operation of an SFA needs the
prior IGCP appraisal if it exceeds 500 000 € or makes the year's cumulative borrowing exceed 1 250 000 €. -/
def precisaParecerIGCP (montante acumuladoAnterior : Nat) : Bool :=
  decide (montante > limiteOperacao22) || decide (acumuladoAnterior + montante > limiteAcumulado22)

/-- Splitting does not avoid the appraisal: three operations of 500 000 € each escape n.º 1, but the third one hits
n.º 2. -/
theorem fracionamento22 :
    precisaParecerIGCP 50000000 0 = false ∧ precisaParecerIGCP 50000000 50000000 = false ∧
    precisaParecerIGCP 50000000 100000000 = true := by decide

/-! ## Art. 23 — reposições -/

/-- Source: DL 72-A/2010 [decreto] art. 23 n.º 2 (vigor 1900-01-01). For 2010 the minimum reposição computed in current
account and by accumulation is 25 €. -/
def reposicaoExigivel23 (montante : Nat) : Bool := decide (montante ≥ 2500)

/-- Source: DL 72-A/2010 [decreto] art. 23 n.º 3 (vigor 1900-01-01). In 2010 the IFAP may decide not to recover
amounts ≤ 100 € per farmer and aid request or operation. -/
def ifapPodeNaoRecuperar (ano montante : Nat) : Bool := ano == 2010 && decide (montante ≤ 10000)

/-- Source: DL 72-A/2010 [decreto] art. 23 n.º 3 (vigor 1900-01-01). In 2010 the IFAP may refuse an aid whose computed
amount is ≤ 10 €. -/
def ifapPodeNaoConceder (ano montante : Nat) : Bool := ano == 2010 && decide (montante ≤ 1000)

/-! ## Arts. 25 and 26 — reporting on guarantees and loans -/

/-- Source: DL 72-A/2010 [decreto] art. 25 n.º 1 b) (vigor 2010-12-12). Public-law bodies report guaranteed operations to
the DGTF quarterly, by day 10 of the month after the quarter (prior information on cabimento, a), is a Bool duty). -/
def prazo25 (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (diaDoMesSeguinte ano (ultimoMesTrimestre trimestre) 10)

/-- Source: DL 72-A/2010 [decreto] art. 26 b) (vigor 1900-01-01). Public-law bodies report loans and active operations to
the DGO monthly, by day 10 of the following month. -/
def prazo26 (ano mes : Nat) : Date := Law.Prazos.passaFim (diaDoMesSeguinte ano mes 10)

theorem prazo25_q4 : prazo25 2010 4 = ⟨2011, 1, 10⟩ := by decide +kernel

/-- 10 October 2010 is a Sunday. -/
example : prazo26 2010 9 = ⟨2010, 10, 11⟩ := by decide +kernel

/-! ## Art. 27 — treasury unity -/

/-- Source: DL 72-A/2010 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Dispensed from treasury unity: non-higher-education
schools, and exceptional cases authorized by finance despacho after an IGCP parecer. -/
def dispensaUnidade27 (escolaNaoSuperior despachoFinancas parecerIGCP : Bool) : Bool :=
  escolaNaoSuperior || (despachoFinancas && parecerIGCP)

/-- Source: DL 72-A/2010 [decreto] art. 27 n.os 5 and 6 (vigor 1900-01-01). SFA are dispensed from Lei 3-B/2010 art. 63
n.º 1 when the monthly average of daily balances outside the Treasury is ≤ `limite` of the own revenue collected in 2009;
`limite` is 5 % (5000) unless changed by finance despacho (n.º 6). -/
def dispensaArt63n1 (mediaSaldos receitasProprias2009 : Nat) (limite : Nat := 5000) : Bool :=
  decide (mediaSaldos * 100000 ≤ receitasProprias2009 * limite)

/-- Source: DL 72-A/2010 [decreto] art. 27 n.os 1 and 3 (vigor 1900-01-01). Income from deposits held in breach of
treasury unity is general State revenue; failing the monthly proof of n.º 2, or giving incorrect information, counts as
a breach. -/
def incumprimentoUnidade27 (violaUnidade naoPrestouProva informacaoIncorrecta : Bool) : Bool :=
  violaUnidade || naoPrestouProva || informacaoIncorrecta

/-! ## Art. 29 — vehicles and immovables -/

/-- The vehicle operations of art. 29 n.º 1. -/
inductive OperacaoVeiculo
  | aquisicao
  | permuta
  | aluguer (dias : Nat)
  | locacaoOperacional
  deriving DecidableEq, Repr

/-- Source: DL 72-A/2010 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Prior finance authorization is needed for buying,
exchanging, operating-leasing, or renting for more than 60 days, motor vehicles of State services, unless one of the
exceptions a)-e) applies (`excecao`). -/
def precisaAutorizacaoVeiculo (op : OperacaoVeiculo) (excecao : Bool) : Bool :=
  !excecao && match op with
    | .aluguer d => decide (d > 60)
    | _ => true

/-- Source: DL 72-A/2010 [decreto] art. 29 n.os 2 and 3 (vigor 1900-01-01). Onerous acquisitions and exchanges of
immovables and onerous real rights need prior finance authorization, except when they result from a pending judicial
case and are for defence of State credits. -/
def precisaAutorizacaoImovel (operacaoOnerosaOuPermuta processoJudicialPendente defesaCreditos : Bool) : Bool :=
  operacaoOnerosaOuPermuta && !(processoJudicialPendente && defesaCreditos)

/-- Source: DL 72-A/2010 [decreto] art. 29 n.os 4 and 6 (vigor 1900-01-01). In 2010, for each onerous acquisition to renew
the fleet, three end-of-life vehicles are scrapped (n.º 5: counted within the ministry), unless a finance despacho
waives it. -/
def abatesExigidos29 (ano aquisicoesRenovacao : Nat) (despachoExcecao : Bool) : Nat :=
  if ano == 2010 && !despachoExcecao then 3 * aquisicoesRenovacao else 0

/-! ## Art. 33 — payment periods -/

/-- Source: DL 72-A/2010 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Entities with an average payment period above 90
days publish their debts overdue by more than 60 days. -/
def devePublicarDividas33 (pmp : Nat) : Bool := decide (pmp > 90)

/-- Source: DL 72-A/2010 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Which debts go on the list: overdue > 60 days. -/
def dividaListada33 (diasVencida : Nat) : Bool := decide (diasVencida > 60)

/-- Source: DL 72-A/2010 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The list is updated quarterly, by the end of the
month after the quarter. -/
def prazo33 (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (fimDoMesSeguinte ano (ultimoMesTrimestre trimestre))

/-- Source: DL 72-A/2010 [decreto] art. 33 n.º 3 (vigor 1900-01-01). A service of the direct or indirect administration
with an average payment period above 90 days at quarter end may not take new commitments unless it has brought the
period down to 90 days or the tutelary member authorizes it exceptionally. -/
def podeAssumirCompromissos33 (administracaoEstado : Bool) (pmpFimTrimestre pmpAtual : Nat) (autorizacaoTutela : Bool) :
    Bool :=
  !administracaoEstado || decide (pmpFimTrimestre ≤ 90) || decide (pmpAtual ≤ 90) || autorizacaoTutela

/-- The cliff at 90 days: 91 days blocks new commitments, 90 does not. -/
theorem precipicio33 :
    podeAssumirCompromissos33 true 90 90 false = true ∧ podeAssumirCompromissos33 true 91 91 false = false := by decide

/-! ## Art. 36 — tax and contributory status -/

/-- Source: DL 72-A/2010 [decreto] art. 36 n.os 1 and 2 (vigor 1900-01-01). Before paying in a procedure that requires a
clearance certificate whose validity has lapsed, the payer checks the status (certificate, or consultation authorized by
the creditor). -/
def deveVerificar36 (procedimentoExigeCertidao certidaoCaducada : Bool) : Bool :=
  procedimentoExigeCertidao && certidaoCaducada

/-- Source: DL 72-A/2010 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Retention: the debt, capped at 25 % of the payment
(rounded down to the cent), deposited with the tax enforcement body. -/
def retencao36 (dividaFiscal dividaContributiva pagamento : Nat) : Nat :=
  min (dividaFiscal + dividaContributiva) (pagamento / 4)

/-- Source: DL 72-A/2010 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Tax share of a cumulative retention, in proportion
to the credits (rounded down). -/
def quotaFiscal36 (df dc p : Nat) : Nat := retencao36 df dc p * df / (df + dc)

/-- Source: DL 72-A/2010 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Contributory share of a cumulative retention, in
proportion to the credits (rounded down). -/
def quotaContributiva36 (df dc p : Nat) : Nat := retencao36 df dc p * dc / (df + dc)

/-- The retention never exceeds 25 % of the payment. -/
theorem retencao36_max (df dc p : Nat) : 4 * retencao36 df dc p ≤ p := by
  unfold retencao36; have := Nat.div_mul_le_self p 4; omega

/-- Neither proportional share exceeds the debt it pays. -/
theorem quotas36_cobertas (df dc p : Nat) :
    quotaFiscal36 df dc p ≤ df ∧ quotaContributiva36 df dc p ≤ dc := by
  have hr : retencao36 df dc p ≤ df + dc := Nat.min_le_left _ _
  constructor
  · unfold quotaFiscal36
    rcases Nat.eq_zero_or_pos (df + dc) with h | h
    · rw [h, Nat.div_zero]; exact Nat.zero_le _
    · apply Nat.div_le_of_le_mul
      exact Nat.mul_le_mul_right df hr
  · unfold quotaContributiva36
    rcases Nat.eq_zero_or_pos (df + dc) with h | h
    · rw [h, Nat.div_zero]; exact Nat.zero_le _
    · apply Nat.div_le_of_le_mul
      exact Nat.mul_le_mul_right dc hr

/-! ## Art. 40 — primary health care competitions -/

/-- One calendar year after `t` (29 February maps to 28 February). -/
def maisUmAno (t : Date) : Date :=
  if t.m == 2 && t.d == 29 then ⟨t.y + 1, 2, 28⟩ else ⟨t.y + 1, t.m, t.d⟩

/-- Source: DL 72-A/2010 [decreto] art. 40 n.º 2 (vigor 1900-01-01). A fixed-term contract for these posts reaching its
term before the competition ends is extended by one year or until the competition's conclusion, whichever is first. -/
def fimContrato40 (termo : Date) (conclusao : Option Date) : Date :=
  match conclusao with
  | none => maisUmAno termo
  | some c => if termo < c then (if c < maisUmAno termo then c else maisUmAno termo) else termo

/-- Source: DL 72-A/2010 [decreto] art. 40 n.º 1 (vigor 1900-01-01). The preference regime (RCTFP art. 99) and selection
methods (Lei 12-A/2008 art. 53 n.º 2) apply to workers with a prior fixed-term public employment relationship applying
to identical posts of the same employer for primary health care. -/
def aplicaPreferencia40 (vinculoTermoPrevio mesmoEmpregador postoIdentico cuidadosPrimarios : Bool) : Bool :=
  vinculoTermoPrevio && mesmoEmpregador && postoIdentico && cuidadosPrimarios

/-! ## Arts. 47, 48 and 49 — ministries -/

/-- Who processes the pay under art. 47 n.º 3. -/
inductive Processador47
  | servicoDeExercicio
  | servicoDeOrigem
  deriving DecidableEq, Repr

/-- Source: DL 72-A/2010 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Staff in internal mobility paid by the origin
service, or placed in a basic/secondary public school, are paid by the service where they work if the origin is also
such a school (otherwise, the general rule: origin). -/
def processador47 (mobilidadeOuDeslocado origemEscolaBasicaSecundaria : Bool) : Processador47 :=
  if mobilidadeOuDeslocado && origemEscolaBasicaSecundaria then .servicoDeExercicio else .servicoDeOrigem

/-- Source: DL 72-A/2010 [decreto] art. 47 n.º 7 (vigor 1900-01-01). In 2010 the POCP - Educação is optional for
non-higher-education schools and services of the Ministry (simplified regime allowed). -/
def pocpObrigatorio47 (ano : Nat) : Bool := ano != 2010

/-- Source: DL 72-A/2010 [decreto] art. 47 n.º 8 (vigor 1900-01-01). Part-time fixed-term cleaning contracts may be
authorized by the regional directorate, within the chapter 03 amounts set aside for them. -/
def contratoLimpeza47 (autorizacaoDRE : Bool) (encargoTotal dotacaoCap03 : Nat) : Bool :=
  autorizacaoDRE && decide (encargoTotal ≤ dotacaoCap03)

/-- Source: DL 72-A/2010 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Auxiliary professors or assistants given service of
associate professor / professor-adjunto receive no pay increment or supplement for it. -/
def suplemento48 (servicoCategoriaSuperior : Bool) (suplementoPretendido : Cents) : Cents :=
  if servicoCategoriaSuperior then 0 else suplementoPretendido

/-- Source: DL 72-A/2010 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The allotments of chapter 04/34/00 and chapter
50/49/00 are usable only by despacho of the science and higher-education minister. -/
def podeUsarDotacao48 (despachoMCTES : Bool) : Bool := despachoMCTES

/-- Source: DL 72-A/2010 [decreto] art. 49 n.º 1 (vigor 1900-01-01). In 2010 the amounts, subsidies and financial support
granted by the Ministry of Culture are cut by 10 %, exact in 10⁻⁵ cent. -/
def apoioCultura49 (ano : Nat) (montante : Cents) : Int :=
  if ano == 2010 then scaled montante 90000 else scaled montante 100000

/-- Source: DL 72-A/2010 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Capital transfers to non-profit institutions for art
acquisition funds concerning 2010 are not made. -/
def transferenciaFundoArte49 (anoRespeitante : Nat) (montante : Cents) : Cents :=
  if anoRespeitante == 2010 then 0 else montante

/-! ## Arts. 56, 58, 59 and 65 — reporting deadlines -/

/-- Source: DL 72-A/2010 [decreto] art. 56 n.º 2 (vigor 1900-01-01). SFA register monthly execution accounts and budget
changes by day 15 of the following month. -/
def prazo56n2 (ano mes : Nat) : Date := Law.Prazos.passaFim (diaDoMesSeguinte ano mes 15)

/-- Source: DL 72-A/2010 [decreto] art. 56 n.º 3 (vigor 1900-01-01). Financing operations: quarterly, by day 15 of the
month after the quarter. -/
def prazo56n3 (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (diaDoMesSeguinte ano (ultimoMesTrimestre trimestre) 15)

/-- Source: DL 72-A/2010 [decreto] art. 56 n.º 4 (vigor 1900-01-01). Execution report, forecast and debt situation:
quarterly, by day 30 of the month after the quarter. -/
def prazo56n4 (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (diaDoMesSeguinte ano (ultimoMesTrimestre trimestre) 30)

/-- Source: DL 72-A/2010 [decreto] art. 56 n.º 5 (vigor 1900-01-01). EU-funded revenue, prior balance and expenditure:
by 15 February and by 15 August. -/
def prazos56n5 (ano : Nat) : List Date :=
  [Law.Prazos.passaFim ⟨ano, 2, 15⟩, Law.Prazos.passaFim ⟨ano, 8, 15⟩]

/-- Source: DL 72-A/2010 [decreto] art. 56 n.º 6 (vigor 1900-01-01). 2009 accounts with the self-financing and
equilibrium information: by 15 May 2010. -/
def prazo56n6 : Date := ⟨2010, 5, 15⟩

/-- Source: DL 72-A/2010 [decreto] art. 58 n.º 1 a) and b) (vigor 1900-01-01). Reclassified public entities: monthly trial
balance (a) and the quarterly forecast balance sheet (b) by day 15 of the month after the reference month. -/
def prazo58ab (ano mes : Nat) : Date := Law.Prazos.passaFim (diaDoMesSeguinte ano mes 15)

/-- Source: DL 72-A/2010 [decreto] art. 58 n.º 1 d) (vigor 1900-01-01). Estimated balance sheet and income statement: by
28 February of the following year. -/
def prazo58d (ano : Nat) : Date := Law.Prazos.passaFim ⟨ano + 1, 2, 28⟩

/-- Source: DL 72-A/2010 [decreto] art. 58 n.º 1 e) (vigor 1900-01-01). Debt and public-debt assets: quarterly, by day 30
of the month after the quarter. -/
def prazo58e (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (diaDoMesSeguinte ano (ultimoMesTrimestre trimestre) 30)

/-- Source: DL 72-A/2010 [decreto] art. 59 (vigor 1900-01-01). 2009 vocational-training data are filed on the DGAEP form
by 15 June 2010. -/
def prazo59 : Date := ⟨2010, 6, 15⟩

/-- Source: DL 72-A/2010 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Social-security institutions send monthly execution
data to the IGFSS by the 7th day of the following month. -/
def prazo65n1 (ano mes : Nat) : Date := Law.Prazos.passaFim (diaDoMesSeguinte ano mes 7)

/-- Source: DL 72-A/2010 [decreto] art. 65 n.º 2 a) (vigor 1900-01-01). The IGFSS registers the monthly execution by day
18 of the following month. -/
def prazo65n2a (ano mes : Nat) : Date := Law.Prazos.passaFim (diaDoMesSeguinte ano mes 18)

/-- Source: DL 72-A/2010 [decreto] art. 65 n.º 2 b), c) and f) (vigor 1900-01-01). Quarterly execution, annual forecast
and debt (Reg. 1222/2004): by the end of the month after the quarter. -/
def prazo65trimestral (ano trimestre : Nat) : Date :=
  Law.Prazos.passaFim (fimDoMesSeguinte ano (ultimoMesTrimestre trimestre))

/-- Source: DL 72-A/2010 [decreto] art. 65 n.º 2 e) (vigor 1900-01-01). Debt and assets (Reg. 3605/93): by 31 January
and 31 July. -/
def prazos65e (ano : Nat) : List Date :=
  [Law.Prazos.passaFim ⟨ano, 1, 31⟩, Law.Prazos.passaFim ⟨ano, 7, 31⟩]

/-- The day art. 65 n.º 2 a) names for the IGFSS is eleven days after the one n.º 1 names for the
institutions. -/
theorem prazos65_dias_nomeados (ano mes : Nat) :
    (diaDoMesSeguinte ano mes 18).toDays = (diaDoMesSeguinte ano mes 7).toDays + 11 := by
  simp only [diaDoMesSeguinte, Date.toDays]

/-! ## Art. 60 — retention for failing to report -/

/-- Source: DL 72-A/2010 [decreto] art. 60 n.os 1, 3 and 4 (vigor 1900-01-01). Failing a Secção III information duty
retains 10 % of the allotment or State Budget transfer (excluding fixed and permanent pay), in the month after the
failure, unless the failure is a proven IT anomaly not attributable to the entity. Exact in 10⁻⁵ cent. -/
def retencao60 (incumprimento anomaliaInformatica : Bool) (dotacao remuneracoesCertas : Cents) : Int :=
  if incumprimento && !anomaliaInformatica then scaled (max 0 (dotacao - remuneracoesCertas)) 10000 else 0

/-- Source: DL 72-A/2010 [decreto] art. 60 n.º 1 (vigor 1900-01-01). The retention is applied in the month after the
failure (month numbers since a fixed origin). -/
def mesRetencao60 (mesIncumprimento : Nat) : Nat := mesIncumprimento + 1

/-- Source: DL 72-A/2010 [decreto] art. 60 n.º 2 (vigor 1900-01-01). The amounts are restored in the month after the
missing information is supplied. -/
def mesReposicao60 (mesPrestacao : Nat) : Nat := mesPrestacao + 1

/-- Finding: the art. 59 deadline (15 June 2010) passed before publication and entry into force. -/
theorem prazo59_antes_da_vigencia : prazo59 < publicacao ∧ prazo59 < entradaEmVigor := by decide +kernel

/-- Finding: the art. 56 n.º 6 deadline (15 May 2010) passed before publication. -/
theorem prazo56n6_antes_da_vigencia : prazo56n6 < publicacao ∧ prazo56n6 < entradaEmVigor := by decide +kernel

/-- Not claimed as a finding: with the words of arts. 56 n.º 6, 59 and 60 as written, an entity that
had not filed by the date the act entered into force would be in default on that day, with 10 % of
any allotment beyond fixed pay retained. Nobody would apply the retention for a deadline that ended
before the rule existed. -/
theorem retencao60_literal_positiva_apos_prazos (dotacao remun : Cents) (h : remun < dotacao) :
    (∀ entrega : Date, entradaEmVigor ≤ entrega → prazo59 < entrega ∧ prazo56n6 < entrega) ∧
    retencao60 true false dotacao remun > 0 := by
  simp only [Cents] at *
  refine ⟨fun e he => ?_, ?_⟩
  · change entradaEmVigor.key ≤ e.key at he
    change prazo59.key < e.key ∧ prazo56n6.key < e.key
    rw [entradaEmVigor_eq] at he
    simp only [Date.key, prazo59, prazo56n6] at he ⊢
    omega
  · simp only [retencao60, scaled, Bool.and_true, Bool.not_false, if_true]
    have hp : (0 : Int) < dotacao - remun := Int.sub_pos.mpr h
    rw [Int.max_eq_right (Int.le_of_lt hp)]
    exact Int.mul_pos hp (by decide)

end Law.Acts.DL_72_A_2010.P013
