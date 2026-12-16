import Law.Common

/-!
# DL 50/1996 (execution of the 1996 State Budget), batch 007

## Articles formalized
art. 4 (duodecimal regime for 1996 and its exceptions a) to g), including the 300-contos threshold; anticipation of
twelfths by the finance minister; in autonomous services, competence of the entity that agreed the budget unless
250 000 contos per appropriation is exceeded), 5 (10 % and 5 % cativos with their exceptions, redistribution within
a ministry, exceptional use of cativos, prior cabimento for commitments), 8 (year-end deadlines 1996-12-31 /
1997-01-07 / 1997-01-17 / 1997-01-21 / 1997-01-31 and the 1997-02-15 window of n.º 2), 10 (petty-cash funds
settled by 31 January of the following year), 11 (permanent funds above one twelfth need authorization; balances
returned by 14 February), 22 n.º 2 (one-year extension of a deadline), 24 (LNEC subsidy up to 60 % of permanent pay
and social security, 1996), 27 (monthly, quarterly and yearly information duties of autonomous services; the
10 million contos threshold), 28 (30-day duties of municipalities and Autonomous Regions), 32 (filling more vacancies
than advertised: cumulative conditions, two-year windows), 34 (deadline extended to 1996-12-31).

Triaged: none.

## Modelling choices and readings
* Amounts in escudos-era units are kept as given, in contos (`Nat`), and never converted to euros.
* Art. 4 n.º 1 d) "não superior a 300 contos" is `≤ 300`. Art. 4 n.º 3 "excedido o montante de 250000 contos por
  dotação" is read as the amount anticipated for one appropriation, strictly above 250 000.
* Art. 5: a line falls under n.º 1 or n.º 2 by its economic grouping; the exceptions of each number are applied only
  to that number (n.º 2 does not except the LPM nor the "adicional à remuneração", n.º 1 does).
* Art. 8 n.º 1 a): "prorrogado até 7 de Janeiro" carries no year; read as 1997 (it extends a 31 December 1996
  deadline). Whether a charge "can" be processed in time is a `Prop` input.
* Day periods ("nos 15 dias subsequentes", "nos 30 dias") are calendar days counted from the day after the trigger;
  the DB text gives no other counting rule.
* Art. 11 n.º 1 "superior a um duodécimo" is `12 * fundo > dotações`.
* Art. 22 n.º 2 and art. 34 extend deadlines set in other acts (DL 131/93, DL 297/87), not read here: the original
  deadline is a parameter in art. 22, and art. 34 fixes the new end date itself.
* Art. 32 n.º 1 a) "15 vezes superior": adopted reading A is `candidatos ≥ 15 * vagas`; reading B is strict. They
  differ exactly when candidates are 15 times the vacancies (`n32_leituras_diferem`).
* Adding years (art. 22, 32) keeps month and day; a 29 February start would need a convention the text does not give.

## Results
* `n27_mensal_coincide_n5`: for every month of 1996 the n.º 1 monthly deadline (15 days after month end) is exactly
  the 15th of the next month, i.e. the n.º 5 deadline for large autonomous services.
* `n8_prazos_ordenados`: the art. 8 dates are strictly increasing, so b) and c) are reachable after a).
* `n4_d_exclui_n3`: an appropriation exempt under art. 4 n.º 1 d) can never reach the 250 000-contos threshold.

## Notes (not findings)
* Arts. 4 n.º 1, 8, 24 and 34 are expressly limited to 1996 (or to the close of the 1996 accounts in early 1997).
* Art. 8 n.º 2 restates a rule of DL 155/92 art. 7 n.º 3 ("Nos termos de"); encoded only as the text gives it.
* Art. 32 n.º 1 a) "15 vezes superior" is ambiguous (see readings); no other paragraph resolves it.

## Left out
Art. 5 n.os 5, 6 (keeping current accounts), the liability clause of n.º 7; art. 10 n.º 1 (amount set by the
managing bodies); art. 22 n.º 1 (which budget pays the liquidation); art. 27 n.os 3, 6, 7 and art. 28 n.º 2
(content defined by DGCP, form of accounts); art. 34 second limb (referral to DL 427/89).
-/

namespace Law.Acts.DL_50_1996.P007

open Law

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Same month and day, `k` years later. -/
def maisAnos (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 4 -/

/-- Source: DL 50/1996 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Features of a 1996 appropriation relevant to the
exceptions a) to g) of the duodecimal regime. -/
structure Dotacao4 where
  /-- a) permanent pay, social security, premises, communications, leasing, insurance, public-debt charges -/
  despesaFixa : Bool
  /-- b) revenue-compensated expenditure, including "contas de ordem" -/
  compensacaoReceita : Bool
  /-- c) chapters 3 and 4 of the Foreign Affairs budget -/
  mneCap3ou4 : Bool
  /-- d) yearly amount, in contos -/
  valorAnualContos : Nat
  /-- e) capital expenditure or EU-revenue-compensated expenditure in chapter 50 -/
  cap50CapitalOuComunitaria : Bool
  /-- f) chapters 60 and 70 of the Finance budget -/
  financasCap60ou70 : Bool
  /-- g) amounts of reinforcements and new entries -/
  reforcoOuInscricao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 50/1996 [corpo] art. 4 n.º 1 (vigor 1900-01-01). An appropriation is subject to the duodecimal
regime in 1996 unless one of the exceptions a) to g) applies; d) covers yearly amounts not above 300 contos. -/
def regimeDuodecimal (d : Dotacao4) : Bool :=
  !(d.despesaFixa || d.compensacaoReceita || d.mneCap3ou4 || decide (d.valorAnualContos ≤ 300)
    || d.cap50CapitalOuComunitaria || d.financasCap60ou70 || d.reforcoOuInscricao)

/-- Source: DL 50/1996 [corpo] art. 4 n.º 2 (vigor 1900-01-01). State-budget twelfths of an appropriation under
the regime may be anticipated, wholly or partly, with the finance minister's authorization (obtained through
DGCP); the services' own competence under DL 323/89 is an independent route. -/
def antecipacaoPermitida4n2 (autorizacaoMF competenciaDirigenteDL323_89 : Bool) : Bool :=
  autorizacaoMF || competenciaDirigenteDL323_89

/-- Who authorizes anticipating twelfths in autonomous services and funds. -/
inductive Autorizador4n3 | entidadeQueAprovouOrcamento | ministroFinancas
  deriving DecidableEq, Repr

/-- Source: DL 50/1996 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Autonomous services: the entity that agreed the
budget authorizes the anticipation, except when it exceeds 250 000 contos per appropriation (finance minister). -/
def autorizador4n3 (montanteContos : Nat) : Autorizador4n3 :=
  if montanteContos > 250000 then .ministroFinancas else .entidadeQueAprovouOrcamento

/-- An appropriation exempt by its small size (n.º 1 d) can never need the finance minister under n.º 3. -/
theorem n4_d_exclui_n3 (a : Nat) (h : a ≤ 300) : autorizador4n3 a = .entidadeQueAprovouOrcamento := by
  unfold autorizador4n3
  rw [if_neg (by omega)]

/-! ## Art. 5 -/

/-- Economic grouping of a budget line for art. 5. -/
inductive Agrupamento5
  | abonosVariaveis | aquisicaoBensServicos | outrasDespesasCorrentes | aquisicaoBensCapital
  | transferenciasCorrentesSFA
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 50/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Source: DL 50/1996 [corpo] art. 5 n.º 2
(vigor 1900-01-01). A budget line and the features that trigger the exceptions of n.os 1 and 2. -/
structure Linha5 where
  montante : Cents
  agrupamento : Agrupamento5
  capitulo50 : Bool
  leiProgramacaoMilitar : Bool
  compensacaoReceita : Bool
  adicionalRemuneracao : Bool
  /-- transfer earmarked for the National Health Service (n.º 2 exception) -/
  sns : Bool
  deriving DecidableEq, Repr

/-- Source: DL 50/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Source: DL 50/1996 [corpo] art. 5 n.º 2
(vigor 1900-01-01). Cativo rate (milli-percent): 10 % on variable allowances, goods and services, other current
expenses and capital goods outside chapter 50, LPM, revenue-compensated and "adicional" lines; 5 % on current
transfers to autonomous services outside the SNS, chapter 50 and revenue-compensated lines; otherwise 0. -/
def taxaCativo5 (l : Linha5) : Rate :=
  match l.agrupamento with
  | .abonosVariaveis | .aquisicaoBensServicos | .outrasDespesasCorrentes | .aquisicaoBensCapital =>
      if l.capitulo50 || l.leiProgramacaoMilitar || l.compensacaoReceita || l.adicionalRemuneracao then 0
      else 10000
  | .transferenciasCorrentesSFA =>
      if l.sns || l.capitulo50 || l.compensacaoReceita then 0 else 5000
  | .outro => 0

/-- Source: DL 50/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Source: DL 50/1996 [corpo] art. 5 n.º 2
(vigor 1900-01-01). Total cativo (10⁻⁵ cent) on a list of lines. -/
def cativo5 (ls : List Linha5) : Int :=
  (ls.map fun l => scaled l.montante (taxaCativo5 l)).foldr (· + ·) 0

/-- Source: DL 50/1996 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The cativos may be redistributed among the bodies
of one ministry by ministerial despacho, keeping the ministry total. -/
def redistribuicao5Valida (despachoMinistro : Bool) (antes depois : List Int) : Bool :=
  despachoMinistro && decide (antes.foldr (· + ·) 0 = depois.foldr (· + ·) 0)

/-- Source: DL 50/1996 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Exceptional use of cativos: reasoned proposal of
the body, agreement of the supervising minister, and authorization of the finance minister. -/
def usoCativos5 (propostaFundamentada concordanciaTutela autorizacaoMF : Bool) : Bool :=
  propostaFundamentada && concordanciaTutela && autorizacaoMF

/-- Source: DL 50/1996 [corpo] art. 5 n.º 7 (vigor 1900-01-01). A commitment may be assumed only after the
accounting services gave the cabimento information on the spending-authorization document. -/
def assuncaoCompromisso5 (informacaoCabimentoPrevia : Bool) : Bool := informacaoCabimentoPrevia

/-- The cativo rate never exceeds 10 %; 5 % is the most a transfer line can carry. -/
theorem taxaCativo5_le (l : Linha5) : 0 ≤ taxaCativo5 l ∧ taxaCativo5 l ≤ 10000 := by
  unfold taxaCativo5
  split <;> (try split) <;> decide

/-! ## Art. 8 -/

/-- Source: DL 50/1996 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). Last day for documents to enter the DGCP
delegations: 1996-12-31, or 1997-01-07 for expenses whose nature does not allow the first deadline. -/
def prazoEntrada8 (naturezaNaoPermite : Bool) : Date :=
  if naturezaNaoPermite then ⟨1997, 1, 7⟩ else ⟨1996, 12, 31⟩

/-- Source: DL 50/1996 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). A payment authorization may be dispatched on
`d`: up to 1997-01-17 always; after it only for documents entered after 1996-12-31 or returned for rectification,
and never after 1997-01-21. -/
def expedicaoPermitida8 (d : Date) (entradoApos31Dez devolvidoRectificacao : Bool) : Bool :=
  decide (d ≤ ⟨1997, 1, 17⟩) ||
    ((entradoApos31Dez || devolvidoRectificacao) && decide (d ≤ ⟨1997, 1, 21⟩))

/-- Source: DL 50/1996 [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). A spending authorization lapses when payment
was not made by 1997-01-31. -/
def autorizacaoCaducada8 (pagamento : Option Date) : Bool :=
  match pagamento with
  | some p => decide (⟨1997, 1, 31⟩ < p)
  | none => true

/-- Source: DL 50/1996 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Charges for goods and services may be contracted
only if they can be processed, settled and paid within the deadlines of a) to c). -/
def encargoPermitido8 (processavelNosPrazos : Prop) [Decidable processavelNosPrazos] : Bool :=
  decide processavelNosPrazos

/-- Source: DL 50/1996 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Credits originated or authorized by 1996-12-31
may be effected up to 1997-02-15 and count for the 1996 execution. -/
def creditoReleva1996 (origem efetivacao : Date) : Bool :=
  decide (origem ≤ ⟨1996, 12, 31⟩) && decide (efetivacao ≤ ⟨1997, 2, 15⟩)

/-- The art. 8 dates are strictly increasing. -/
theorem n8_prazos_ordenados :
    prazoEntrada8 false < prazoEntrada8 true ∧ prazoEntrada8 true < (⟨1997, 1, 17⟩ : Date) ∧
    (⟨1997, 1, 17⟩ : Date) < ⟨1997, 1, 21⟩ ∧ (⟨1997, 1, 21⟩ : Date) < ⟨1997, 1, 31⟩ ∧
    (⟨1997, 1, 31⟩ : Date) < ⟨1997, 2, 15⟩ := by decide

/-- The b) late window is real: on 1997-01-20 only late-entered or returned documents can be dispatched. -/
theorem n8_b_janela_tardia :
    expedicaoPermitida8 ⟨1997, 1, 20⟩ false false = false ∧
    expedicaoPermitida8 ⟨1997, 1, 20⟩ true false = true ∧
    expedicaoPermitida8 ⟨1997, 1, 22⟩ true true = false := by decide

/-! ## Arts. 10 and 11 -/

/-- Source: DL 50/1996 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Petty-cash funds of year `y` must be settled by
31 January of year `y + 1`. -/
def prazoLiquidacaoFundoManeio (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: DL 50/1996 [corpo] art. 11 n.º 1 (vigor 1900-01-01). A permanent fund above one twelfth of the
appropriations of its budget needs the minister's authorization with the finance minister's agreement. -/
def fundoPermanenteValido (fundo dotacoes : Cents) (autorizacaoMinistro concordanciaMF : Bool) : Bool :=
  if 12 * fundo > dotacoes then autorizacaoMinistro && concordanciaMF else true

/-- Source: DL 50/1996 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Year-end balances of permanent funds of year `y`
are returned to the State by 14 February of year `y + 1`. -/
def prazoReposicaoFundoPermanente (y : Nat) : Date := ⟨y + 1, 2, 14⟩

/-! ## Art. 22 -/

/-- Source: DL 50/1996 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The deadline of DL 131/93 art. 1 (a parameter
here) is extended, exceptionally, by one year. -/
def prazoProrrogado22 (prazoOriginal : Date) : Date := maisAnos prazoOriginal 1

/-! ## Art. 24 -/

/-- Source: DL 50/1996 [corpo] art. 24 (vigor 1900-01-01). In 1996 the State subsidy to LNEC may reach 60 % of its
charges with permanent pay and social security (exact, 10⁻⁵ cent). -/
def subsidioMaxLNEC (remuneracoesCertas segurancaSocial : Cents) : Int :=
  scaled (remuneracoesCertas + segurancaSocial) 60000

/-- Source: DL 50/1996 [corpo] art. 24 (vigor 1900-01-01). A subsidy is within the 1996 ceiling. -/
def subsidioLNECValido (subsidio remuneracoesCertas segurancaSocial : Cents) : Bool :=
  decide (subsidio * 100000 ≤ subsidioMaxLNEC remuneracoesCertas segurancaSocial)

/-! ## Art. 27 -/

/-- Source: DL 50/1996 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Monthly balances and debt information of month
`m`/`y`: within the 15 days after month end. -/
def prazoMensal27n1 (y m : Nat) : Date := (fimDoMes y m).addDays 15

/-- Source: DL 50/1996 [corpo] art. 27 n.º 2 a) (vigor 1900-01-01). Source: DL 50/1996 [corpo] art. 27 n.º 2 b)
(vigor 1900-01-01). Source: DL 50/1996 [corpo] art. 27 n.º 2 c) (vigor 1900-01-01). Quarterly duties: execution
accounts and updated forecast within 15 days of the quarter end, execution report within 30 days. -/
def prazoTrimestral27n2 (fimTrimestre : Date) (relatorio : Bool) : Date :=
  fimTrimestre.addDays (if relatorio then 30 else 15)

/-- Source: DL 50/1996 [corpo] art. 27 n.º 4 (vigor 1900-01-01). Management accounts of year `y` by 31 May of
year `y + 1`. -/
def prazoContasGerencia27 (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 50/1996 [corpo] art. 27 n.º 5 (vigor 1900-01-01). Monthly reporting of n.º 5 applies to autonomous
services whose budget is above 10 million contos. -/
def sujeitoN5_27 (orcamentoContos : Nat) : Bool := decide (orcamentoContos > 10000000)

/-- Source: DL 50/1996 [corpo] art. 27 n.º 5 (vigor 1900-01-01). Deadline of the n.º 5 reports for month `m`/`y`:
the 15th of the following month. -/
def prazoMensal27n5 (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩

/-- For every month of 1996 the n.º 1 deadline equals the n.º 5 deadline. -/
theorem n27_mensal_coincide_n5 :
    ∀ m ∈ [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], prazoMensal27n1 1996 m = prazoMensal27n5 1996 m := by
  decide +kernel

/-! ## Art. 28 -/

/-- Source: DL 50/1996 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Municipalities and Autonomous Regions send budgets
within 30 days of approval, and quarterly and yearly accounts within 30 days of the period end. -/
def prazo28 (aprovacaoOuFimPeriodo : Date) : Date := aprovacaoOuFimPeriodo.addDays 30

/-! ## Art. 32 -/

/-- Source: DL 50/1996 [corpo] art. 32 n.º 1 a) (vigor 1900-01-01). "15 vezes superior", reading A (adopted):
at least 15 times the advertised vacancies. -/
def razaoCandidatosA (candidatos vagas : Nat) : Bool := decide (candidatos ≥ 15 * vagas)

/-- Reading B of n.º 1 a): strictly more than 15 times. -/
def razaoCandidatosB (candidatos vagas : Nat) : Bool := decide (candidatos > 15 * vagas)

/-- Source: DL 50/1996 [corpo] art. 32 n.º 1 (vigor 1900-01-01). More vacancies than advertised may be filled in an
external entry competition opened less than two years before `hoje`, when a) to c) hold cumulatively. -/
def preencherMaisVagas32 (abertura hoje : Date) (candidatos vagas : Nat)
    (despachoDescongelamento consultaDGAP : Bool) : Bool :=
  decide (hoje < maisAnos abertura 2) && razaoCandidatosA candidatos vagas &&
    despachoDescongelamento && consultaDGAP

/-- Source: DL 50/1996 [corpo] art. 32 n.º 2 (vigor 1900-01-01). In those competitions appointment must take place
within the two years after publication of the final classification list. -/
def provimentoTempestivo32 (publicacaoLista provimento : Date) : Bool :=
  decide (provimento ≤ maisAnos publicacaoLista 2)

/-- Readings A and B of "15 vezes superior" differ exactly when candidates are 15 times the vacancies. -/
theorem n32_leituras_diferem (c v : Nat) :
    razaoCandidatosA c v ≠ razaoCandidatosB c v ↔ c = 15 * v := by
  unfold razaoCandidatosA razaoCandidatosB
  by_cases h1 : c ≥ 15 * v <;> by_cases h2 : c > 15 * v <;> simp [h1, h2] <;> omega

/-! ## Art. 34 -/

/-- Source: DL 50/1996 [corpo] art. 34 (vigor 1900-01-01). The deadline of DL 297/87 arts. 1 and 5 is extended,
exceptionally, to 1996-12-31: an act on `d` is in time iff `d ≤ 1996-12-31`. -/
def dentroPrazo34 (d : Date) : Bool := decide (d ≤ ⟨1996, 12, 31⟩)

end Law.Acts.DL_50_1996.P007
