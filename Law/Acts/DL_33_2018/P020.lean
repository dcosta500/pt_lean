import Law.Common

/-!
# DL 33/2018 (execution of the 2018 State Budget), batch 020: arts. 44 to 102

## Articles formalized
art. 44 (multiannual commitments: four economic years, 1 000 000 € / 200 000 € EU-funded ceiling, 300 000 € ceiling for
renewals of 2017 contracts with the 4/3/2 % price tolerance, 2018 competences, 30-day DGO deadline, reprogramming),
45 (exemptions from art. 58 LOE, 3 % tolerance, 45-day tacit approval, 20 000 € exception, 2018 procedures),
46 (prior consultation for studies and consultancy: 10 / 5 / 30 calendar-day deadlines, JurisAPP 10 days, exclusions),
47 (studies and consultancy in SEE companies: exceptionality, PARPÚBLICA routing, exceptions, JurisAPP 10 days),
51 (MNE revenue: consignment, consular revenue used locally, 50 % exchange-loss tests), 61 (school payroll processing,
part-time cleaning contracts within the chapter 03 amount), 67 (direct award for school projects, decision by
2018-12-31), 73 (DGAL reporting dates), 75 (FSM semester statements, 60-day CCDR report), 82 (30 % interest reduction),
85 (year-end limits: 2019-01-05 / 2018-12-31), 91 (IGFSS credit lines up to 260 M€), 92 (medical services: direct award,
12 500 € deemed award), 95 (PSI paid to a carer until 2018-09-30, extendable), 96 (up to 48 instalments),
98 (IGCP review: 500 000 € per operation, 1 250 000 € cumulative), 99 (DGTF quarterly report by day 10),
100 (DGO monthly register by day 10; prior despacho for reimbursable financing with a performance prize),
102 (specific Treasury operations: 9 500 000 € and 35 000 000 €, regularization by end of 2018).
Triaged: none.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`) and are compared by cross-multiplication (no rounding).
* Judgment facts, administrative acts and values set elsewhere (EU directive thresholds, the DL 197/99 art. 22 base
  limits, default interest rate, chapter 03 appropriations) are inputs.
* "dias" without "seguidos" (art. 44 n.º 7, art. 45 n.º 7, art. 46 n.º 6, art. 47 n.º 8, art. 75 n.º 2) are counted as
  calendar days for the date functions; the text does not state the counting rule, so this is a modelling choice.
  "Decorrido o prazo" (art. 46 n.os 4, 5, 7; art. 45 n.º 7) is read as: the effect starts the day after the last day.
* Art. 44 n.º 1: the extension is read as an alternative to the base condition of DL 197/99 art. 22 n.º 1 b): a
  contract with execution up to 36 months may spread over up to four economic years. N.os 2 and 3 raise the per-year
  value ceiling; each economic year must fit one of the ceilings. N.º 14 limits the article to central administration.
* Art. 44 n.º 3 a): the tolerance table covers execution of exactly 36 months (4 %), 24 to under 36 (3 %) and under 24
  (2 %). Contracts over 36 months have no tolerance, so a) can never hold for them (`n3a_sem_tolerancia_acima_36`).
  This is consistent with n.º 1 (also capped at 36 months) and is recorded as a note, not a finding.
* Art. 44 n.º 3 a) vs art. 45 n.º 5 a): the same "idêntico objeto de contrato vigente em 2017" renewal is tested with a
  term-dependent tolerance in art. 44 and a flat 3 % in art. 45 (`tolerancias_44_45_divergem`). Different purposes
  (multiannual-commitment ceiling vs the art. 58 LOE rule), so a note only.
* The DB carries only the 2025-03-11 version of DL 197/99 art. 22, whose n.º 1 b) value is 500 000 € (above the art. 44
  n.º 3 "aumentado para 300 000"; `n3_inocuo_face_texto_atual`). The 2018 version of that limit is not in the DB, so
  this is a temporal artefact of the DB, not a defect of art. 44.
* Art. 46: the n.º 7 global request has a 30-day deadline even when n.º 5 (judicial representation, governmental action)
  would give 5 days; n.º 7 is read as the special rule (`pedido_global_prevalece`).
* Art. 51 n.os 5 and 6: "perda substancial superior a 50 %" is a strict test (`2 · perda > receita`); n.º 5 measures
  against the revenue collected, n.º 6 against the revenue that would be collected; both bases are inputs.
* Art. 73 a): "Até 30 de maio de 2018 ou até 10 dias após decisão do órgão executivo". `prazo73a` reads it as the later
  of the two dates; `prazo73aAlt` as decision + 10 days whenever there is a decision. They differ when the decision is
  taken before 20 May 2018 (`leituras73a_diferem`). Note only.
* Art. 98 n.º 2 is read as: the operation that makes the year's cumulative borrowing exceed 1 250 000 € (and every
  later one) is subject to review.

## Findings
* Art. 47 n.º 4: depends on the reading. «O disposto nos números anteriores não se aplica nas
  situações em que as empresas públicas fundamentem perante a PARPÚBLICA a inconveniência de
  recorrer à aquisição de serviços por intermédio desta».
  - «números anteriores» are n.os 1 to 3: a company that only justifies that inconvenience is also
    free from n.º 1, the exceptional situation and the proof that own or group resources are not
    enough (`podeContratar47`).
  - «números anteriores» are only those on PARPÚBLICA, n.os 2 and 3, as the end of n.º 4 suggests
    («casos em que a mesma é efetuada pelos respetivos órgãos de administração»): n.º 1 still
    applies. No defect (`podeContratar47Alt`).
  `leituras47_diferem` gives a case in which the two differ.

## Left out
Art. 44 n.os 10, 12, 13 (registration, portaria form, no prejudice clause); art. 45 n.os 6, 8, 14, 16, 17 (global
dispensation, delegation, CCP art. 113 n.º 2, declaration and compradora vinculada exemptions: Bool facts with no
computation); art. 46 n.os 2, 3, 9; art. 47 n.os 3, 5 to 7 (PARPÚBLICA powers and remuneration); art. 61 n.os 1, 2, 6;
art. 75 n.º 3; art. 82 n.º 1 (portaria); art. 91 n.os 1, 4, 5; art. 100 n.º 2 (despacho); art. 99 a) and 100 n.º 1 a)
(prior information requests, no deadline).
-/

namespace Law.Acts.DL_33_2018.P020

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 31 December of a year. -/
def fimAno (y : Nat) : Date := ⟨y, 12, 31⟩

/-! ## Art. 44 — multiannual commitments -/

/-- Source: DL 33/2018 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Temporal limit: the base condition of DL 197/99
art. 22 n.º 1 b) (input), or execution of up to 36 months spread over up to four economic years. -/
def limiteTemporal44 (cumpreBase : Bool) (prazoMeses anosEconomicos : Nat) : Bool :=
  cumpreBase || (prazoMeses ≤ 36 && anosEconomicos ≤ 4)

/-- Source: DL 33/2018 [decreto] art. 44 n.º 2 (vigor 1900-01-01). EU-funded ceiling: 1 000 000 € per following
economic year. -/
def tetoN2 : Cents := 1000000 * euro

/-- Source: DL 33/2018 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Maximum national counterpart per following year. -/
def contrapartidaMaxN2 : Cents := 200000 * euro

/-- Source: DL 33/2018 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Ceiling for renewals of 2017 contracts. -/
def tetoN3 : Cents := 300000 * euro

/-- Source: DL 33/2018 [decreto] art. 44 n.º 3 a) (vigor 1900-01-01). Tolerance over the annualized 2017 price:
4 % for 36 months, 3 % for 24 to under 36 months, 2 % for under 24 months; none above 36 months. -/
def toleranciaN3a (prazoMeses : Nat) : Option Rate :=
  if prazoMeses = 36 then some 4000
  else if prazoMeses < 36 ∧ 24 ≤ prazoMeses then some 3000
  else if prazoMeses < 24 then some 2000
  else none

/-- `preco` does not exceed `ref` by more than `tol` milli-percent. -/
def dentroTolerancia (preco ref : Cents) (tol : Rate) : Bool :=
  decide (preco * 100000 ≤ ref * (100000 + tol))

/-- Renewal facts for art. 44 n.º 3. -/
structure Renovacao44 where
  /-- Identical object to a contract in force in 2017. -/
  objetoIdentico2017 : Bool
  /-- Annualized base price of the procedure. -/
  precoBaseAnualizado : Cents
  /-- Annualized 2017 contract price. -/
  preco2017 : Cents
  /-- Execution term, months. -/
  prazoMeses : Nat
  /-- b): award criterion of CCP art. 74 n.º 1 b) or that of the ESPAP / SPMS / SUCH framework agreement. -/
  criterioAdjudicacao : Bool
  /-- c): public tender, tender with prequalification, or centralized framework purchase. -/
  procedimentoAdmitido : Bool

/-- Source: DL 33/2018 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Cumulative requirements a) to c) for the
300 000 € ceiling. -/
def requisitosN3 (r : Renovacao44) : Bool :=
  r.objetoIdentico2017 &&
  (match toleranciaN3a r.prazoMeses with
   | some t => dentroTolerancia r.precoBaseAnualizado r.preco2017 t
   | none => false) &&
  r.criterioAdjudicacao && r.procedimentoAdmitido

/-- Per-year facts: commitment in that year and national counterpart. -/
structure Ano44 where
  encargo : Cents
  contrapartidaNacional : Cents

/-- Source: DL 33/2018 [decreto] art. 44 n.os 2 e 3 (vigor 1900-01-01). One following economic year fits the base
ceiling (input), the EU-funded ceiling (majority EU / international grant funding with approved application and
counterpart ≤ 200 000 €) or the renewal ceiling. -/
def anoCabe44 (base : Cents) (fundosUEAprovados : Bool) (n3 : Bool) (a : Ano44) : Bool :=
  decide (a.encargo ≤ base) ||
  (fundosUEAprovados && decide (a.encargo ≤ tetoN2) && decide (a.contrapartidaNacional ≤ contrapartidaMaxN2)) ||
  (n3 && decide (a.encargo ≤ tetoN3))

/-- Source: DL 33/2018 [decreto] art. 44 n.os 1, 2, 3 e 14 (vigor 1900-01-01). The commitment is exempt from the
DL 197/99 art. 22 n.º 1 joint portaria under alínea b): central administration entity, temporal limit met, every
following year within a ceiling. -/
def dispensaPortaria44 (administracaoCentral cumpreBaseTemporal fundosUEAprovados : Bool) (base : Cents)
    (r : Renovacao44) (anosEconomicos : Nat) (anos : List Ano44) : Bool :=
  administracaoCentral && limiteTemporal44 cumpreBaseTemporal r.prazoMeses anosEconomicos &&
  anos.all (anoCabe44 base fundosUEAprovados (requisitosN3 r))

/-- Entity requesting authorization under DL 127/2012 art. 11 n.º 2 in 2018. -/
inductive Entidade44 where
  /-- Service or entity without payment arrears, charges mostly funded by non-reimbursable EU / international funds. -/
  | servicoSemAtrasosFundosUE
  /-- SEE company covered by Lei 8/2012. -/
  | empresaSEE
  /-- SNS entity. -/
  | sns
  | outra
  deriving DecidableEq, Repr

/-- Who authorizes. -/
inductive Competente44 where
  | membroSetorial
  | membroSaude
  | regimeGeral
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 44 n.os 4, 5 e 6 (vigor 1900-01-01). Competence (delegable) in 2018 for the
DL 127/2012 art. 11 n.º 2 authorization; outside 2018 or for other entities, the general regime applies. -/
def competente44 (ano : Nat) : Entidade44 → Competente44
  | .servicoSemAtrasosFundosUE => if ano = 2018 then .membroSetorial else .regimeGeral
  | .empresaSEE => if ano = 2018 then .membroSetorial else .regimeGeral
  | .sns => if ano = 2018 then .membroSaude else .regimeGeral
  | .outra => .regimeGeral

/-- Source: DL 33/2018 [decreto] art. 44 n.º 7 (vigor 1900-01-01). Authorizations up to 10 000 000 €, mostly EU-funded
or recurring services identical to last year's contract, depending on the Finance member, with a complete file:
granted within 30 days of entry at the DGO (calendar-day reading). -/
def prazoDGO44 (encargo : Cents) (fundosUEOuRecorrente dependeFinancas processoCompleto : Bool) (entrada : Date) :
    Option Date :=
  if encargo ≤ 10000000 * euro && fundosUEOuRecorrente && dependeFinancas && processoCompleto
  then some (entrada.addDays 30) else none

/-- Kind of reprogramming under art. 44 n.º 9. -/
structure Reprogramacao44 where
  /-- Total authorized expenditure is increased. -/
  aumentaTotal : Bool
  /-- a) Year-to-year postponement within the authorized period. -/
  adiamentoDentroPeriodo : Bool
  /-- b) Extension of the period of a contract in execution. -/
  alargamentoContratoEmExecucao : Bool
  /-- b) At celebration the term was covered by the earlier authorization. -/
  prazoAbrangidoNaCelebracao : Bool
  /-- b) Tribunal de Contas visa needed. -/
  vistoAplicavel : Bool
  /-- b) Visa obtained. -/
  vistoObtido : Bool

/-- Source: DL 33/2018 [decreto] art. 44 n.os 8 e 9 (vigor 1900-01-01). A reprogramming of charges authorized under
DL 197/99 art. 22 n.º 1 needs only the sectoral member's authorization (by portaria, n.º 10). -/
def soMembroSetorial44 (r : Reprogramacao44) : Bool :=
  !r.aumentaTotal &&
  (r.adiamentoDentroPeriodo ||
   (r.alargamentoContratoEmExecucao && r.prazoAbrangidoNaCelebracao && (!r.vistoAplicavel || r.vistoObtido)))

/-- Source: DL 33/2018 [decreto] art. 44 n.os 11 e 12 (vigor 1900-01-01). Studies and projects for one of the ten
listed structural investments: authorized by the sectoral member through a portaria de extensão de encargos. -/
def portariaExtensao44 (investimentoListado estudoOuProjetoPrevio : Bool) : Bool :=
  investimentoListado && estudoOuProjetoPrevio

/-- Above 36 months no tolerance exists, so n.º 3 a) can never hold. -/
theorem n3a_sem_tolerancia_acima_36 (m : Nat) (h : 36 < m) : toleranciaN3a m = none := by
  unfold toleranciaN3a
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

theorem n3_falha_acima_36 (r : Renovacao44) (h : 36 < r.prazoMeses) : requisitosN3 r = false := by
  simp [requisitosN3, n3a_sem_tolerancia_acima_36 _ h]

/-- Source: DL 197/1999 [decreto] art. 22 n.º 1 b) (vigor 2025-03-11). Base per-year limit in the only version in the
DB (500 000 €). -/
def limite197Atual : Cents := 500000 * euro

/-- Against the DB's current DL 197/99 value, the n.º 3 ceiling never widens anything (temporal artefact, see header). -/
theorem n3_inocuo_face_texto_atual (a : Ano44) (u : Bool) :
    anoCabe44 limite197Atual u true a = anoCabe44 limite197Atual u false a := by
  by_cases hA : a.encargo ≤ 50000000
  · simp [anoCabe44, limite197Atual, euro, hA]
  · have hC : ¬ a.encargo ≤ 30000000 := fun h' => hA (Int.le_trans h' (by decide))
    simp [anoCabe44, limite197Atual, tetoN3, euro, hA, hC]

/-! ## Art. 45 — acquisition of goods and services -/

/-- Source: DL 33/2018 [decreto] art. 45 n.º 5 a) (vigor 1900-01-01). Flat 3 % tolerance. -/
def toleranciaN5 : Rate := 3000

/-- Facts on a service acquisition for art. 45. -/
structure Aquisicao45 where
  /-- n.º 1: non-reimbursable European / international (e.g. NATO) funding with approved application. -/
  financiamentoUENaoReembolsavel : Bool
  /-- n.º 2: contract of an SEE company that is not an EPR. -/
  empresaSEENaoEPR : Bool
  /-- n.º 10: new entity, entity in restructuring in 2017-2018, or no annual reference. -/
  semReferencial : Bool
  /-- n.º 11 a), c) to j): one of the listed acquisitions. -/
  listaN11 : Bool
  /-- n.º 11 b): one of the 2018 events listed. -/
  eventoN11b : Bool
  /-- n.º 3: multiannual charges authorized by the Finance member. -/
  plurianualAutorizadoFinancas : Bool
  /-- n.º 5: identical object to a contract in force in 2017. -/
  objetoIdentico2017 : Bool
  /-- n.º 5 a): annual or annualized base price. -/
  precoBase : Cents
  /-- n.º 5 a): annualized 2017 price. -/
  preco2017 : Cents
  /-- n.º 5 b): award criterion of CCP art. 74 n.º 1 b). -/
  criterio74b : Bool
  /-- n.º 5 c): public tender or tender with prequalification. -/
  concursoPublico : Bool
  /-- Annual amount of the contract. -/
  montanteAnual : Cents
  /-- Contract of the kind in art. 60 LOE. -/
  contratoArt60 : Bool

/-- Source: DL 33/2018 [decreto] art. 45 n.os 1, 2, 10 e 11 (vigor 1900-01-01). Wholly exempt from art. 58 LOE
(n.º 11 b) only in 2018). -/
def dispensaArt58 (ano : Nat) (a : Aquisicao45) : Bool :=
  a.financiamentoUENaoReembolsavel || a.empresaSEENaoEPR || a.semReferencial || a.listaN11 ||
  (a.eventoN11b && ano = 2018)

/-- Source: DL 33/2018 [decreto] art. 45 n.º 5 (vigor 1900-01-01). Cumulative requirements for renewals of 2017
contracts. -/
def renovacaoN5 (a : Aquisicao45) : Bool :=
  a.objetoIdentico2017 && dentroTolerancia a.precoBase a.preco2017 toleranciaN5 && a.criterio74b && a.concursoPublico

/-- Source: DL 33/2018 [decreto] art. 45 n.os 3 e 5 (vigor 1900-01-01). Exempt from art. 58 n.º 2 LOE. -/
def dispensaArt58n2 (ano : Nat) (a : Aquisicao45) : Bool :=
  dispensaArt58 ano a || a.plurianualAutorizadoFinancas || renovacaoN5 a

/-- Source: DL 33/2018 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Exempt from the art. 58 n.º 4 LOE communication
when published on the public-procurement portal. -/
def dispensaComunicacao58n4 (publicadoPortal : Bool) : Bool := publicadoPortal

/-- Source: DL 33/2018 [decreto] art. 45 n.º 9 (vigor 1900-01-01). Prior authorization of art. 58 n.º 5 LOE required:
not for contracts up to 20 000 € a year, unless they are art. 60 contracts. -/
def exigeAutorizacao58n5 (ano : Nat) (a : Aquisicao45) : Bool :=
  !dispensaArt58 ano a && (decide (20000 * euro < a.montanteAnual) || a.contratoArt60)

/-- Source: DL 33/2018 [decreto] art. 45 n.º 7 (vigor 1900-01-01). Authorizations and binding opinions under art. 58
n.º 3 and art. 60 n.º 1 LOE are tacitly granted if the Finance member says nothing within 45 days of entry at the
DGO / DGAEP. -/
def deferimentoTacito45 (entrada hoje : Date) (pronuncia : Bool) : Bool :=
  !pronuncia && decide (entrada.addDays 45 < hoje)

/-- Procedures allowed in 2018 by art. 45 n.os 12, 13 and 15. -/
inductive Procedimento45 where
  /-- n.º 12: negotiation or prior consultation up to EU thresholds. -/
  | negociacaoConsulta
  /-- n.º 13: direct award. -/
  | ajusteDireto
  /-- n.º 15: urgent public tender up to EU thresholds (2.ª Skills Summit). -/
  | concursoUrgente
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 45 n.os 12, 13 e 15 (vigor 1900-01-01). The special procedure is allowed for a
listed expenditure during 2018, up to the EU thresholds (input) where the text sets them. -/
def procedimentoPermitido45 (ano : Nat) (p : Procedimento45) (listado : Bool) (valor limiar : Cents) : Bool :=
  ano = 2018 && listado &&
  match p with
  | .ajusteDireto => true
  | _ => decide (valor ≤ limiar)

/-- Art. 44 n.º 3 a) and art. 45 n.º 5 a) tolerances diverge both ways. -/
theorem tolerancias_44_45_divergem :
    -- 36 months, 3.5 % increase: within art. 44, outside art. 45
    dentroTolerancia 103500 100000 (4000) = true ∧ dentroTolerancia 103500 100000 toleranciaN5 = false ∧
    -- 12 months, 2.5 % increase: outside art. 44, within art. 45
    toleranciaN3a 12 = some 2000 ∧
    dentroTolerancia 102500 100000 2000 = false ∧ dentroTolerancia 102500 100000 toleranciaN5 = true := by
  decide

/-! ## Art. 46 — prior consultation for studies, opinions, projects and consultancy -/

/-- A request under art. 46. -/
structure Pedido46 where
  /-- n.º 5: judicial representation and forensic mandate. -/
  representacaoJudiciaria : Bool
  /-- n.º 5: the contracting entity belongs to the governmental action. -/
  acaoGovernativa : Bool
  /-- n.º 7: global request for the activity plan. -/
  global : Bool

/-- Source: DL 33/2018 [decreto] art. 46 n.os 4, 5 e 7 (vigor 1900-01-01). Calendar-day deadline for the entities of
the budget programme to answer: 30 for a global request, 5 for judicial representation or governmental action,
otherwise 10. -/
def prazoPronuncia46 (p : Pedido46) : Nat :=
  if p.global then 30 else if p.representacaoJudiciaria || p.acaoGovernativa then 5 else 10

/-- Source: DL 33/2018 [decreto] art. 46 n.os 4, 5 e 7 (vigor 1900-01-01). Without an answer, impossibility is deemed
shown once the deadline has elapsed. -/
def impossibilidadeDemonstrada46 (p : Pedido46) (apresentacao hoje : Date) (pronuncia : Bool) : Bool :=
  !pronuncia && decide (apresentacao.addDays (prazoPronuncia46 p) < hoje)

/-- Source: DL 33/2018 [decreto] art. 46 n.os 8, 10 e 11 (vigor 1900-01-01). The art. 59 LOE / art. 46 procedure
applies: not to IT-system work tied to the entity's mission, not to MNE external services, not to SEE companies. -/
def sujeito46 (sistemasInformacaoMissao servicoExternoMNE empresaSEE : Bool) : Bool :=
  !sistemasInformacaoMissao && !servicoExternoMNE && !empresaSEE

/-- Source: DL 33/2018 [decreto] art. 46 n.º 6 (vigor 1900-01-01). External legal services for judicial patronage
are communicated to the JurisAPP within 10 days (calendar-day reading, from contracting). -/
def prazoJurisAPP46 (contratacao : Date) : Date := contratacao.addDays 10

/-- The n.º 7 deadline prevails over n.º 5. -/
theorem pedido_global_prevalece (p : Pedido46) (h : p.global = true) : prazoPronuncia46 p = 30 := by
  simp [prazoPronuncia46, h]

/-! ## Art. 47 — SEE companies -/

/-- Facts on an SEE company contracting studies / consultancy. -/
structure Contratacao47 where
  /-- n.º 1: exceptional, duly justified situation. -/
  excecionalFundamentada : Bool
  /-- n.º 1: own or group resources cannot meet the need. -/
  impossibilidadeRecursosProprios : Bool
  /-- n.º 2: strategic, economic-financial or legal matter. -/
  materiaN2 : Bool
  /-- n.º 2: judicial representation or forensic mandate. -/
  representacaoJudiciaria : Bool
  /-- n.º 4: the company justifies to PARPÚBLICA the inconvenience of its intermediation. -/
  inconvenienciaFundamentada : Bool
  /-- n.º 4: significant supervised credit institution (Reg. (UE) 468/2014 art. 2 16)). -/
  instituicaoCreditoSignificativa : Bool
  /-- n.º 4: public business entity of culture or public company of the sea area. -/
  culturaOuMar : Bool

/-- Source: DL 33/2018 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Situations excluded from the preceding numbers. -/
def excluido47 (c : Contratacao47) : Bool :=
  c.inconvenienciaFundamentada || c.instituicaoCreditoSignificativa || c.culturaOuMar

/-- Source: DL 33/2018 [decreto] art. 47 n.os 1 e 4 (vigor 1900-01-01). Literal reading: n.º 4 lifts n.os 1 to 3. -/
def podeContratar47 (c : Contratacao47) : Bool :=
  excluido47 c || (c.excecionalFundamentada && c.impossibilidadeRecursosProprios)

/-- Source: DL 33/2018 [decreto] art. 47 n.os 1 e 4 (vigor 1900-01-01). Narrow reading: n.º 4 lifts only the
PARPÚBLICA routing; n.º 1 always applies. -/
def podeContratar47Alt (c : Contratacao47) : Bool :=
  c.excecionalFundamentada && c.impossibilidadeRecursosProprios

/-- Source: DL 33/2018 [decreto] art. 47 n.os 2 e 4 (vigor 1900-01-01). The acquisition must be requested from
PARPÚBLICA. -/
def viaParpublica47 (c : Contratacao47) : Bool :=
  c.materiaN2 && !c.representacaoJudiciaria && !excluido47 c

/-- Source: DL 33/2018 [decreto] art. 47 n.º 8 (vigor 1900-01-01). External legal services of SEE companies are
communicated to the JurisAPP within 10 days (calendar-day reading). -/
def prazoJurisAPP47 (contratacao : Date) : Date := contratacao.addDays 10

/-- Finding that depends on the reading: if n.º 4 lifts n.os 1 to 3, a company that only justifies
the inconvenience of PARPÚBLICA escapes n.º 1. If it lifts only n.os 2 and 3, there is no defect
(`podeContratar47Alt`). -/
theorem leituras47_diferem :
    let c : Contratacao47 := ⟨false, false, true, false, true, false, false⟩
    podeContratar47 c = true ∧ podeContratar47Alt c = false := by
  decide

/-- The two readings agree whenever n.º 4 does not apply. -/
theorem leituras47_iguais_fora_n4 (c : Contratacao47) (h : excluido47 c = false) :
    podeContratar47 c = podeContratar47Alt c := by
  simp [podeContratar47, podeContratar47Alt, h]

/-! ## Art. 51 — MNE revenue -/

/-- Kind of MNE revenue for art. 51 n.os 1 to 3. -/
inductive Receita51 where
  /-- n.º 1: subletting and sponsorship at events of external services. -/
  | subarrendamentoPatrocinio
  /-- n.º 2: refunds of local indirect taxes on purchases financed by the FRI. -/
  | devolucaoImpostosFRI
  /-- n.º 3: co-financing of cooperation programmes. -/
  | cofinanciamentoCooperacao
  deriving DecidableEq, Repr

/-- Destination of the revenue. -/
inductive Destino51 where
  | funcionamentoConservacaoImoveis
  | receitaFRI
  | despesasRespetivas
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 51 n.os 1, 2 e 3 (vigor 1900-01-01). Consignment of MNE revenue. -/
def destino51 : Receita51 → Destino51
  | .subarrendamentoPatrocinio => .funcionamentoConservacaoImoveis
  | .devolucaoImpostosFRI => .receitaFRI
  | .cofinanciamentoCooperacao => .despesasRespetivas

/-- Strict "perda superior a 50 %" test. -/
def perdaSuperiorMetade (perda base : Cents) : Bool := decide (base < 2 * perda)

/-- Source: DL 33/2018 [decreto] art. 51 n.os 4 e 5 (vigor 1900-01-01). Consular revenue may fund the posts in the
country of origin: repatriation regularly impossible for reasons beyond the MNE, or a loss over 50 % of the revenue
collected caused by external exchange rates outside the Banco de Portugal rules. -/
def usoLocalConsular51 (impossibilidadeRepatriacao cambioExterno : Bool) (perda receitaArrecadada : Cents) : Bool :=
  impossibilidadeRepatriacao || (cambioExterno && perdaSuperiorMetade perda receitaArrecadada)

/-- Source: DL 33/2018 [decreto] art. 51 n.º 6 (vigor 1900-01-01). Posts may apply the local exchange rate when the
Banco de Portugal rate causes a loss over 50 % of the revenue that would be collected. -/
def taxaLocal51 (perda receitaPotencial : Cents) : Bool := perdaSuperiorMetade perda receitaPotencial

/-! ## Art. 61 — basic and secondary education programme -/

/-- Source: DL 33/2018 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Allowances of staff in internal mobility paid by
the home service, or posted to a public school, are processed by the service where they work, provided the home
service is also a public basic / secondary school. -/
def processadoPeloServicoDeExercicio (mobilidadeOrigemPagaOuDeslocado origemEscolaPublica : Bool) : Bool :=
  mobilidadeOrigemPagaOuDeslocado && origemEscolaPublica

/-- Source: DL 33/2018 [decreto] art. 61 n.os 4 e 5 (vigor 1900-01-01). Part-time fixed-term cleaning contracts
(authorized by the DGAE, or by municipalities under the execution / inter-administrative contracts) fit within the
amount inscribed for that purpose in chapter 03. -/
def contratosLimpezaCabem (autorizado : Bool) (encargos : List Cents) (dotacao : Cents) : Bool :=
  autorizado && decide (encargos.foldl (· + ·) 0 ≤ dotacao)

/-! ## Art. 67 — architecture and engineering projects for schools -/

/-- Source: DL 33/2018 [decreto] art. 67 n.os 1 e 2 (vigor 1900-01-01). Direct award admissible: at least 50 % EU
funding, school architecture / engineering projects under Portugal 2020, value up to the directive threshold (input),
decision to contract by 31 December 2018. -/
def ajusteDireto67 (taxaFinanciamentoUE : Rate) (projetoEscolaPT2020 : Bool) (valor limiar : Cents)
    (decisaoContratar : Date) : Bool :=
  decide (50000 ≤ taxaFinanciamentoUE) && projetoEscolaPT2020 && decide (valor ≤ limiar) &&
  decide (decisaoContratar ≤ fimAno 2018)

/-! ## Art. 73 — DGAL reporting -/

def max73 (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 33/2018 [decreto] art. 73 a) (vigor 1900-01-01). Reading 1: the later of 30 May 2018 and executive
decision + 10 days. -/
def prazo73a (decisao : Option Date) : Date :=
  match decisao with
  | none => ⟨2018, 5, 30⟩
  | some d => max73 ⟨2018, 5, 30⟩ (d.addDays 10)

/-- Source: DL 33/2018 [decreto] art. 73 a) (vigor 1900-01-01). Reading 2: decision + 10 days whenever there is a
decision, otherwise 30 May 2018. -/
def prazo73aAlt (decisao : Option Date) : Date :=
  match decisao with
  | none => ⟨2018, 5, 30⟩
  | some d => d.addDays 10

/-- Source: DL 33/2018 [decreto] art. 73 b) e c) (vigor 1900-01-01). Deadlines for competitions opened (30 June 2018)
and results (30 September 2018). -/
def prazo73bc : Date × Date := (⟨2018, 6, 30⟩, ⟨2018, 9, 30⟩)

theorem leituras73a_diferem : prazo73a (some ⟨2018, 5, 1⟩) = ⟨2018, 5, 30⟩ ∧
    prazo73aAlt (some ⟨2018, 5, 1⟩) = ⟨2018, 5, 11⟩ := by
  decide

/-! ## Art. 75 — FSM 2018 -/

/-- Source: DL 33/2018 [decreto] art. 75 n.º 1 (vigor 1900-01-01). Semester statements of FSM-eligible expenditure:
end of June and end of December. -/
def prazos75 (ano : Nat) : Date × Date := (⟨ano, 6, 30⟩, ⟨ano, 12, 31⟩)

/-- Source: DL 33/2018 [decreto] art. 75 n.º 2 (vigor 1900-01-01). CCDR monitoring report within 60 days of receipt
(calendar-day reading). -/
def prazoRelatorioCCDR75 (rececao : Date) : Date := rececao.addDays 60

/-! ## Art. 82 — municipal systems -/

/-- Source: DL 33/2018 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Debt settlement agreements concluded by the end of
2018 under art. 83 n.º 1 LOE: 30 % reduction of interest overdue at 30 June 2017 (exact, in 10⁻⁵ cent). -/
def reducaoJuros82 (celebracao : Date) (jurosVencidos20170630 : Cents) : Int :=
  if celebracao ≤ fimAno 2018 then scaled jurosVencidos20170630 30000 else 0

/-! ## Art. 85 — year-end deadlines -/

/-- Source: DL 33/2018 [decreto] art. 85 n.º 1 (vigor 1900-01-01). Last payment date for charges. -/
def limitePagamento85 : Date := ⟨2019, 1, 5⟩

/-- Source: DL 33/2018 [decreto] art. 85 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be paid
by 5 January 2019. -/
def podeContrair85 (pagamentoPossivel : Date) : Bool := decide (pagamentoPossivel ≤ limitePagamento85)

/-- Source: DL 33/2018 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Payment means issued by 31 December 2018, or a
reissue reported to 31 December 2018 whose effective value date is not after 5 January 2019. -/
def emissaoValida85 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  decide (emissao ≤ fimAno 2018) || (reemissao && decide (dataValor ≤ limitePagamento85))

/-- Source: DL 33/2018 [decreto] art. 85 n.º 3 (vigor 1900-01-01). Revenue originated or authorized by 31 December
2018 and collected by 5 January 2019 counts for the 2018 budget execution. -/
def receitaRelevante2018 (origem cobranca : Date) : Bool :=
  decide (origem ≤ fimAno 2018) && decide (cobranca ≤ limitePagamento85)

/-! ## Art. 91 — IGFSS and the banking system -/

/-- Source: DL 33/2018 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Ceiling of the short-term credit lines for
FSE-cofinanced training. -/
def tetoLinhas91 : Cents := 260000000 * euro

/-- Source: DL 33/2018 [decreto] art. 91 n.os 2 e 3 (vigor 1900-01-01). Credit lines within the ceiling and amortized
by the end of the budget year. -/
def linhasConformes91 (ano : Nat) (montante : Cents) (amortizacao : Date) : Bool :=
  decide (montante ≤ tetoLinhas91) && decide (amortizacao ≤ fimAno ano)

/-! ## Art. 92 — medical services -/

/-- Source: DL 33/2018 [decreto] art. 92 n.os 1, 2 e 5 (vigor 1900-01-01). Direct award for medical services
(incapacity verification / occupational disease, ADSE boards and home checks, INMLCF; other team technicians with prior
Finance and Public Administration authorization) up to the EU thresholds (input), in the current economic year. -/
def ajusteDireto92 (ano : Nat) (abrangido outroTecnico autorizacaoPrevia : Bool) (valor limiar : Cents) : Bool :=
  ano = 2018 && (abrangido || (outroTecnico && autorizacaoPrevia)) && decide (valor ≤ limiar)

/-- Source: DL 33/2018 [decreto] art. 92 n.º 3 (vigor 1900-01-01). Extra medical acts by current experts are deemed
lawfully awarded if the contract value is below 12 500 €. -/
def atosExtraAdjudicados92 (valorContrato : Cents) : Bool := decide (valorContrato < 12500 * euro)

/-! ## Art. 95 — PSI -/

/-- Source: DL 33/2018 [decreto] art. 95 n.os 1 e 2 (vigor 1900-01-01). The PSI may be paid to a person who proves
the holder is in their charge until 30 September 2018, or a later date fixed by despacho. -/
def pagamentoTerceiro95 (comprovaEncargo : Bool) (prorrogacao : Option Date) (data : Date) : Bool :=
  comprovaEncargo && decide (data ≤ (prorrogacao.getD ⟨2018, 9, 30⟩))

/-! ## Art. 96 — FGADM instalments -/

/-- Source: DL 33/2018 [decreto] art. 96 (vigor 1900-01-01). Monthly instalments authorized by the IGFSS board: at
most 48, with default interest on the debt (rate is an input). -/
def prestacoesAdmissiveis96 (autorizado : Bool) (n : Nat) : Bool := autorizado && 1 ≤ n && n ≤ 48

/-! ## Art. 98 — IGCP review -/

/-- Source: DL 33/2018 [decreto] art. 98 n.os 1 e 2 (vigor 1900-01-01). Financing operations of autonomous services
and funds (EPR included) need prior IGCP review if over 500 000 €, or if the year's cumulative borrowing exceeds
1 250 000 €. -/
def apreciacaoIGCP98 (acumuladoAnterior montante : Cents) : Bool :=
  decide (500000 * euro < montante) || decide (1250000 * euro < acumuladoAnterior + montante)

theorem operacao_pequena_sujeita : apreciacaoIGCP98 (1000000 * euro) (300000 * euro) = true := by decide

theorem apos_limite_todas_sujeitas (acc m : Int) (h : 1250000 * 100 < acc) (hm : 0 ≤ m) :
    apreciacaoIGCP98 acc m = true := by
  simp only [apreciacaoIGCP98, euro, Bool.or_eq_true, decide_eq_true_eq]
  right; show (1250000 * 100 : Int) < acc + m; omega

/-! ## Arts. 99 and 100 — DGTF / DGO reporting -/

/-- Source: DL 33/2018 [decreto] art. 99 b) (vigor 1900-01-01). Quarterly report of guaranteed operations by day 10
of the month after the quarter (`q` in 1..4). -/
def prazo99 (ano q : Nat) : Date :=
  if q ≥ 4 then ⟨ano + 1, 1, 10⟩ else ⟨ano, 3 * q + 1, 10⟩

/-- Source: DL 33/2018 [decreto] art. 100 n.º 1 b) (vigor 1900-01-01). Monthly registration of loans and active
operations by day 10 of the following month. -/
def prazo100 (ano mes : Nat) : Date :=
  if mes ≥ 12 then ⟨ano + 1, 1, 10⟩ else ⟨ano, mes + 1, 10⟩

/-- Source: DL 33/2018 [decreto] art. 100 n.º 3 (vigor 1900-01-01). Reimbursable, nationally funded financing that may
earn a performance prize (even after repayment) needs prior Finance and sectoral despacho. -/
def exigeDespacho100 (reembolsavel financiamentoNacional premioRealizacao : Bool) : Bool :=
  reembolsavel && financiamentoNacional && premioRealizacao

/-! ## Art. 102 — specific Treasury operations -/

/-- Source: DL 33/2018 [decreto] art. 102 n.os 1 e 2 (vigor 1900-01-01). ANPC / GNR / SGAI operations for the RCM
11-A/2018 vehicles: up to 9 500 000 €, regularized by the end of 2018. -/
def operacoesIncendios102 (montante : Cents) (regularizacao : Date) : Bool :=
  decide (montante ≤ 9500000 * euro) && decide (regularizacao ≤ fimAno 2018)

/-- Source: DL 33/2018 [decreto] art. 102 n.os 3 e 4 (vigor 1900-01-01). MAI General Secretariat operations for FAMI /
FSI payments in 2018: up to 35 000 000 €, regularized by the end of 2018. -/
def operacoesFAMI102 (montante : Cents) (regularizacao : Date) : Bool :=
  decide (montante ≤ 35000000 * euro) && decide (regularizacao ≤ fimAno 2018)

end Law.Acts.DL_33_2018.P020
