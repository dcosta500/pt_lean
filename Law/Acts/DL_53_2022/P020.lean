import Law.Common

/-!
# DL 53/2022 (execution of the 2022 State Budget), batch 020: arts. 47 to 113

## Articles formalized
art. 47 (multi-year recurring expenses: value limit of DL 197/99 art. 22 n.º 1 b) lifted under five cumulative
requisites, eligible rubrics, extra rubric for the Health programme, publication above 400 000 € in some year),
48 (dispensations from Lei 2/2020 art. 64: whole-article and n.º 2 dispensations, the 2021 identical-object case
with the 3 % price cap, 45 working-day tacit approval, 20 000 € annual increase, CCP 113 n.º 2 for n.º 11 a) and c)),
49 (studies and consultancy: 10 consecutive-day / 30 consecutive-day tacit impossibility, 10-day JurisAPP
communication, exclusions of n.os 6, 8, 9, 10), 53 (consular revenue: local use when repatriation is impossible or
the exchange loss exceeds 50 %, local exchange rate, approval for previous-year balances), 65 (extension of unpaid
leave: eligibility and request deadline, two readings), 76 (local PREVPAP reporting deadlines), 80 (Lojas de
Cidadão: 15 years and 12 000 €/year per entity net of space, DGTF opinion dispensations), 83 (30-day forwarding of
pre-decentralisation invoices), 85 (year-end: charges payable by 2023-01-05, payment means by 2022-12-31,
re-emissions, revenue collection), 92 (medical services: direct award up to EU thresholds, 12 500 € deemed
adjudication), 94 (PSI paid to the carer until 2022-12-31), 95 (FGADM instalments: at most 48), 97 (IGCP prior
review above 500 000 € per operation or 1 250 000 € accumulated in the year), 98 and 99 (reporting deadlines on
guarantees and loans, prior authorization of reimbursable financing with a performance premium), 101 (CEDIC: 15
September, 30 December, maturity up to 2023-01-02), 102 (treasury unity: exemptions, IGCP dispensation for at most
two years, delivery of income by the end of the next month, sanction for reporting failures), 103 (Tesouro Português
card: mandatory for credit-card payments, one-month issue deadline), 107, 108, 110, 112, 113 (reporting deadlines),
109 (Health: 10 % retention, restoration next month, only 90 % when repeated).

Triaged: none.

## Modelling choices and readings
* Money in `Cents`; rates in milli-percent. Per-year charges are a `List Cents` (one entry per economic year).
* "Dias" without qualifier (art. 49 n.º 4, art. 83 n.º 2, art. 112 n.os 4-5) are read as calendar days; the
  articles do not say. Working days (art. 48 n.º 7, art. 108 n.º 2) use a holiday predicate as parameter.
* Art. 65 n.º 2 and art. 76 a) "até X ou até Y": reading A (adopted) is the later of the two deadlines; reading B
  requires both. For art. 65 reading B makes every licence whose term ended before publication (2022-08-12)
  impossible to extend (`n65_leituraB_exclui_licencas_terminadas`), against n.º 1, which expressly covers licences
  whose maximum duration ended from 2021-01-01; this supports reading A.
* Art. 47 n.º 1 b) "não exceda 10 % da execução ... suportado em 2019" is encoded literally (average ≤ 10 % of the
  2019 execution); the alternative "não exceda em 10 %" (≤ 110 %) is given for comparison
  (`n47b_leituras_diferem`).
* Year-bound measures (art. 85, 92 "presente ano económico", 94, 101) are formalized with their own dates.

## Findings
* Art. 47 n.º 1 c): «um perfil interanual homogéneo em que a despesa anualizada em cada um dos anos
  não ultrapasse 20 % da despesa média anualizada». Only the drafting error is claimed: as written,
  each year is at most a fifth of the average of the years, which only a null expenditure meets
  (`n47c_literal_impossivel`, for non-negative amounts). That the exemption of n.º 1 never applies
  is not claimed: the «perfil interanual homogéneo» shows that the limit is a deviation of 20 % from
  the average (each year ≤ 120 % of it), which a real charge can meet
  (`n47c_leituraB_satisfazivel`). `n47_literal_nao_afasta_limite` only computes the words as
  written. The act implements the 2022 budget (art. 1) and has effects only «até à entrada em vigor
  do decreto-lei de execução orçamental para 2023» (art. 167 n.º 1), so the rule no longer has them.

## Notes (not findings)
* Art. 47 n.º 2 adds rubric 02.01.11 «à alínea a) do número anterior», but the rubric list is in alínea e) i); we
  apply it to e) i) (Health programme only).
* Art. 49 n.º 9 «aplica-se o disposto o artigo seguinte»: typo, no effect.
* Art. 112 n.º 7 lets DGO / DGAL request additional information from «entidades constantes do n.º 4» (freguesias);
  n.º 3 lists the wider set of entities. Encoded as written.
* Art. 102 n.º 1 requires a quarterly register but sets no day; n.º 3 sanctions are those of the State Budget
  law art. 136 n.º 8 (not encoded here).

## Left out
Art. 48 n.os 6, 8, 13, 14 (global dispensation, delegation, declaration and CCP binding dispensations: no
decidable condition beyond the Bool inputs); art. 49 n.os 1, 2, 7 (duty to justify, competence, programme scope);
art. 53 n.os 1-3, 7-8 (revenue consignment, no condition); art. 80 n.os 1-3 (authorization, transfer
classification, instruction by AMA); art. 83 n.º 1; art. 99 n.º 2; art. 101 n.os 1, 3, 5-8; art. 102 n.os 9-12;
art. 103 n.os 2-4, 6-7; art. 108 n.os 1, 4, 6; art. 109 n.os 1, 3; art. 110 n.os 1 a), c), e), 2; art. 112 n.º 1
a)-c), n.os 2, 6, 8 (contents of reports, no deadline in this article).
-/

namespace Law.Acts.DL_53_2022.P020

open Law

/-! ## Calendar helpers -/

/-- Month after `(y, m)`. -/
def mesSeguinte (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after `(y, m)`. -/
def diaDoMesSeguinte (y m d : Nat) : Date :=
  let p := mesSeguinte y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after `(y, m)`. -/
def fimDoMesSeguinte (y m : Nat) : Date :=
  let p := mesSeguinte y m; ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Last month of quarter `q` (1..4). -/
def mesFimTrimestre (q : Nat) : Nat := 3 * q

/-- Last day of quarter `q` of year `y`. -/
def fimTrimestre (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Working day: Monday to Friday and not a holiday (holidays are a parameter). -/
def diaUtil (feriado : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !feriado t

/-- First working day on or after `t` (bounded search). -/
def proximoUtil (feriado : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 => if diaUtil feriado t then t else proximoUtil feriado (t.addDays 1) fuel

/-- `k` working days after `t`. -/
def addDiasUteis (feriado : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addDiasUteis feriado (proximoUtil feriado (t.addDays 1) 366) k

/-! ## Art. 47 — multi-year recurring expenses -/

/-- Economic-classification rubrics named in art. 47. -/
inductive Rubrica where
  | r020104 | r020105 | r020106 | r020109   -- bens: limpeza, refeições confecionadas, para confecionar, químicos
  | r020201 | r020202 | r020218             -- serviços: instalações, limpeza, vigilância
  | r020111                                 -- material de consumo clínico
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 47 n.º 1 e) (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 47 n.º 2
(vigor 1900-01-01). Eligible rubrics; 02.01.11 only for entities of the Health budget programme. -/
def rubricaElegivel (programaSaude : Bool) : Rubrica → Bool
  | .r020104 | .r020105 | .r020106 | .r020109 | .r020201 | .r020202 | .r020218 => true
  | .r020111 => programaSaude
  | .outra => false

/-- Source: DL 53/2022 [decreto] art. 47 n.º 1 b) (vigor 1900-01-01). Literal reading: the average annualized
charge does not exceed 10 % of the 2019 execution (`anos` = per-year charges). -/
def requisitoB (anos : List Cents) (execucao2019 : Cents) : Bool :=
  decide (anos.sum * 100 ≤ 10 * execucao2019 * anos.length)

/-- Alternative reading of art. 47 n.º 1 b): the average does not exceed the 2019 execution by more than 10 %. -/
def requisitoB_em (anos : List Cents) (execucao2019 : Cents) : Bool :=
  decide (anos.sum * 100 ≤ 110 * execucao2019 * anos.length)

/-- Source: DL 53/2022 [decreto] art. 47 n.º 1 c) (vigor 1900-01-01). Literal reading: each year's charge at most
20 % of the average annualized charge (x ≤ 0,2 · sum / n, cross-multiplied). -/
def requisitoC (anos : List Cents) : Bool :=
  anos.all (fun x => decide (x * ((anos.length : Int) * 100) ≤ 20 * anos.sum))

/-- Intended reading of art. 47 n.º 1 c): no year above 120 % of the average. -/
def requisitoC_desvio (anos : List Cents) : Bool :=
  anos.all (fun x => decide (x * ((anos.length : Int) * 100) ≤ 120 * anos.sum))

/-- Source: DL 53/2022 [decreto] art. 47 n.º 1 (vigor 1900-01-01). The value limit of DL 197/99 art. 22 n.º 1 b)
does not apply when all of a) identical object of a contract in force, b), c), d) no payment arrears at the time of
the commitment, e) eligible rubric hold. -/
def limiteValorAfastado (identicoObjeto semAtrasos programaSaude : Bool) (r : Rubrica)
    (anos : List Cents) (execucao2019 : Cents) : Bool :=
  identicoObjeto && requisitoB anos execucao2019 && requisitoC anos && semAtrasos &&
    rubricaElegivel programaSaude r

/-- Source: DL 53/2022 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Publication in the Diário da República when the
commitment exceeds 400 000 € in some economic year after the opening of the procedure (`seguintes` = those years). -/
def exigePublicacao47 (seguintes : List Cents) : Bool :=
  seguintes.any (fun x => decide (x > 40000000))

theorem sum_mul_le (l : List Int) (c s : Int) (h : ∀ x ∈ l, x * c ≤ s) :
    l.sum * c ≤ (l.length : Int) * s := by
  induction l with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons, List.length_cons, Int.add_mul]
    push_cast
    rw [Int.add_mul, Int.one_mul]
    omega

theorem sum_nonneg (l : List Int) (h : ∀ x ∈ l, 0 ≤ x) : 0 ≤ l.sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons]; omega

/-- Finding: as written, art. 47 n.º 1 c) holds for non-negative charges only if they are all zero.
Only the drafting error is claimed. -/
theorem n47c_literal_impossivel (l : List Int) (hn : ∀ x ∈ l, 0 ≤ x) (hne : l ≠ [])
    (hc : requisitoC l = true) : l.sum = 0 := by
  unfold requisitoC at hc
  simp only [List.all_eq_true, decide_eq_true_eq] at hc
  have h1 := sum_mul_le l _ _ hc
  have h0 := sum_nonneg l hn
  have hl : (0 : Int) < l.length := by
    cases l with
    | nil => exact absurd rfl hne
    | cons a t => simp
  have e1 : l.sum * ((l.length : Int) * 100) = (l.sum * l.length) * 100 := by
    rw [Int.mul_assoc]
  have e2 : (l.length : Int) * (20 * l.sum) = (l.sum * l.length) * 20 := by
    rw [Int.mul_comm 20, ← Int.mul_assoc, Int.mul_comm (l.length : Int)]
  rw [e1, e2] at h1
  by_cases hp : 0 < l.sum
  · have := Int.mul_pos hp hl; omega
  · omega

/-- Not claimed as a finding: with the words of art. 47 n.º 1 c) as written, the exemption of n.º 1
would apply to no positive multi-year charge. The rule only makes sense as a deviation of 20 % from
the average (`n47c_leituraB_satisfazivel`). -/
theorem n47_literal_nao_afasta_limite (io sa ps : Bool) (r : Rubrica) (l : List Int) (e : Int)
    (hn : ∀ x ∈ l, 0 ≤ x) (hpos : 0 < l.sum) :
    limiteValorAfastado io sa ps r l e = false := by
  cases hc : requisitoC l with
  | true =>
    have hne : l ≠ [] := by intro h; subst h; simp at hpos
    have := n47c_literal_impossivel l hn hne hc; omega
  | false => simp [limiteValorAfastado, hc]

/-- The deviation reading of n.º 1 c) is satisfiable by a flat profile. -/
theorem n47c_leituraB_satisfazivel :
    requisitoC_desvio [1000000, 1000000, 1000000] = true ∧
      requisitoC [1000000, 1000000, 1000000] = false := by decide

theorem n47b_leituras_diferem :
    requisitoB [10500000, 10500000] 10000000 = false ∧
      requisitoB_em [10500000, 10500000] 10000000 = true := by decide

/-! ## Art. 48 — dispensations from Lei 2/2020 art. 64 -/

/-- Source: DL 53/2022 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Dispensation from n.º 2 of art. 64 for a
contract with identical object of a contract in force in 2021: a) annual base price ≤ 103 % of the 2021 annualized
contract price; b) award criterion of CCP art. 74 n.º 1 b); c) concurso público or limited by prior qualification. -/
def dispensaN4 (identicoObjeto2021 criterioPrecoB concursoPublico : Bool)
    (precoBase precoContratual2021 : Cents) : Bool :=
  identicoObjeto2021 && decide (precoBase * 100 ≤ precoContratual2021 * 103) && criterioPrecoB &&
    concursoPublico

/-- Source: DL 53/2022 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 48 n.º 2
(vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 48 n.º 10 (vigor 1900-01-01). Source: DL 53/2022 [decreto]
art. 48 n.º 11 (vigor 1900-01-01). Whole art. 64 not applicable: non-reimbursable European / international funding
with approved application (n.º 1), SEE companies that are not EPR (n.º 2), new, restructuring (2021-2022) or
reference-less entities (n.º 10), the categories of n.º 11 a) to k). -/
def dispensaTotal64 (financiamentoEuropeuAprovado empresaSEENaoEPR novaOuSemReferencial categoriaN11 : Bool) :
    Bool :=
  financiamentoEuropeuAprovado || empresaSEENaoEPR || novaOuSemReferencial || categoriaN11

/-- Source: DL 53/2022 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 48 n.º 5
(vigor 1900-01-01). Dispensation from n.º 2 of art. 64: whole dispensation, approval of the sectoral member
(n.º 3), the n.º 4 case, payments to INCM (n.º 5). -/
def dispensaN2_64 (total aprovacaoSetorial n4 pagamentoINCM : Bool) : Bool :=
  total || aprovacaoSetorial || n4 || pagamentoINCM

/-- Source: DL 53/2022 [decreto] art. 48 n.º 9 (vigor 1900-01-01). No prior authorization of art. 64 n.os 1-3 when
the global annual increase per entity over the previous year is at most 20 000 €, except for the service contracts
of art. 60 of the Budget law. -/
def excecaoAcrescimo20000 (contratoArt60 : Bool) (acrescimo : Cents) : Bool :=
  !contratoArt60 && decide (acrescimo ≤ 2000000)

/-- Source: DL 53/2022 [decreto] art. 48 n.º 7 (vigor 1900-01-01). Authorizations and binding opinions are deemed
granted if no pronouncement within 45 working days of entry at DGO / DGAEP. -/
def deferimentoTacito48 (feriado : Date → Bool) (entrada hoje : Date) (pronuncia : Bool) : Bool :=
  !pronuncia && decide (addDiasUteis feriado entrada 45 < hoje)

/-- Source: DL 53/2022 [decreto] art. 48 n.º 12 (vigor 1900-01-01). CCP art. 113 n.º 2 limits do not apply to
acquisitions of n.º 11 a) (social-security financial services) and c) (MNE external services). -/
def afastaCCP113n2 (alineaA alineaC : Bool) : Bool := alineaA || alineaC

theorem n48_4_limite_103 :
    dispensaN4 true true true 10300 10000 = true ∧ dispensaN4 true true true 10301 10000 = false := by
  decide

/-! ## Art. 49 — studies, opinions, projects and consultancy -/

/-- Source: DL 53/2022 [decreto] art. 49 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 49 n.º 5
(vigor 1900-01-01). Impossibility deemed shown when no pronouncement within 10 consecutive days of the request, or
30 consecutive days for a global request covering the activity plan. -/
def impossibilidadeDemonstrada (pedidoGlobal pronuncia : Bool) (apresentacao hoje : Date) : Bool :=
  !pronuncia && decide (hoje.toDays > apresentacao.toDays + (if pedidoGlobal then 30 else 10))

/-- Source: DL 53/2022 [decreto] art. 49 n.º 4 (vigor 1900-01-01). External legal services for judicial patronage
are communicated to JurisAPP within 10 days of contracting. -/
def comunicacaoJurisAPPTempestiva (contratacao comunicacao : Date) : Bool :=
  decide (comunicacao.toDays ≤ contratacao.toDays + 10)

/-- Source: DL 53/2022 [decreto] art. 49 n.º 6 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 49 n.º 8
(vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 49 n.º 9 (vigor 1900-01-01). Source: DL 53/2022 [decreto]
art. 49 n.º 10 (vigor 1900-01-01). The prior procedure of the article applies unless: IT-systems work directly tied
to the entity's mission (n.º 6), MNE external services (n.º 8), SEE public companies (n.º 9), or work under the MAI
infrastructure programming law (n.º 10, Budget art. 59 n.os 3-4 still apply). -/
def procedimentoPrevioAplica (siMissao mneExterno empresaSEE leiProgramacaoMAI : Bool) : Bool :=
  !(siMissao || mneExterno || empresaSEE || leiProgramacaoMAI)

/-! ## Art. 53 — revenue rules (MNE) -/

/-- Source: DL 53/2022 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 53 n.º 5
(vigor 1900-01-01). Consular revenue may finance the posts in the country of origin when repatriation is
confirmed impossible for reasons beyond the MNE (n.º 4), or when external exchange rates cause, for reasons beyond
it, a loss above 50 % of revenue collected (n.º 5). Using previous-year balances needs sectoral approval. -/
def receitaConsularUsoLocal (repatriacaoImpossivel motivoAlheio usaSaldos aprovacaoSetorial : Bool)
    (perda arrecadada : Cents) : Bool :=
  (repatriacaoImpossivel && motivoAlheio || motivoAlheio && decide (perda * 2 > arrecadada)) &&
    (!usaSaldos || aprovacaoSetorial)

/-- Source: DL 53/2022 [decreto] art. 53 n.º 6 (vigor 1900-01-01). Posts may apply the local exchange rate when the
Banco de Portugal rate causes, for reasons beyond the MNE, a loss above 50 % of the revenue that would be collected. -/
def taxaCambioLocalPermitida (motivoAlheio : Bool) (perda receitaEsperada : Cents) : Bool :=
  motivoAlheio && decide (perda * 2 > receitaEsperada)

/-! ## Art. 65 — extension of unpaid leave -/

/-- Source: DL 53/2022 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Eligible licences (SNS Statute arts. 21-22, for
SEE health services): existing on the date the decree-law takes effect, or whose maximum duration ended from
2021-01-01; extension by agreement and despacho of the health member. -/
def prorrogacaoAdmissivel (existenteNaProducaoEfeitos acordo despacho : Bool) (fimDuracaoMaxima : Date) : Bool :=
  (existenteNaProducaoEfeitos || decide (⟨2021, 1, 1⟩ ≤ fimDuracaoMaxima)) && acordo && despacho

/-- Source: DL 53/2022 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Reading A: request timely if by 2022-08-31 or at
least 60 days before the end of the licence (the later deadline). -/
def pedidoTempestivo65 (pedido termo : Date) : Bool :=
  decide (pedido ≤ ⟨2022, 8, 31⟩) || decide (pedido.toDays + 60 ≤ termo.toDays)

/-- Reading B of art. 65 n.º 2: both deadlines must be met. -/
def pedidoTempestivo65B (pedido termo : Date) : Bool :=
  decide (pedido ≤ ⟨2022, 8, 31⟩) && decide (pedido.toDays + 60 ≤ termo.toDays)

theorem n65_leituraB_exclui_licencas_terminadas (pedido termo : Date)
    (hp : (⟨2022, 8, 12⟩ : Date).toDays ≤ pedido.toDays)
    (ht : termo.toDays ≤ (⟨2022, 8, 12⟩ : Date).toDays) :
    pedidoTempestivo65B pedido termo = false := by
  unfold pedidoTempestivo65B
  have : ¬ (pedido.toDays + 60 ≤ termo.toDays) := by omega
  simp [this]

theorem n65_leituras_diferem :
    pedidoTempestivo65 ⟨2022, 8, 20⟩ ⟨2022, 9, 1⟩ = true ∧
      pedidoTempestivo65B ⟨2022, 8, 20⟩ ⟨2022, 9, 1⟩ = false := by decide

/-! ## Art. 76 — local PREVPAP reporting -/

/-- Source: DL 53/2022 [decreto] art. 76 a) (vigor 1900-01-01). Number of permanent needs with inadequate bond: by
2022-05-30 or within 10 days of the executive body's decision (the later, reading A). -/
def prazo76a (decisao : Date) : Date :=
  if decisao.addDays 10 > ⟨2022, 5, 30⟩ then decisao.addDays 10 else ⟨2022, 5, 30⟩

/-- Source: DL 53/2022 [decreto] art. 76 b) (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 76 c)
(vigor 1900-01-01). Posts covered by open competitions by 2022-06-30; results by 2022-09-30. -/
def prazo76b : Date := ⟨2022, 6, 30⟩
def prazo76c : Date := ⟨2022, 9, 30⟩

/-! ## Art. 80 — Lojas de Cidadão -/

/-- Source: DL 53/2022 [decreto] art. 80 n.º 4 (vigor 1900-01-01). Protocols in the Lojas / Espaços Cidadão
network: time limit of DL 197/99 art. 22 n.º 1 b) extended to 15 years, annual expense per entity, net of the
space-occupation value, at most 12 000 €. -/
def protocoloLojaValido (anos : Nat) (despesaAnual valorEspaco : Cents) : Bool :=
  decide (anos ≤ 15) && decide (despesaAnual - valorEspaco ≤ 1200000)

/-- Source: DL 53/2022 [decreto] art. 80 n.º 5 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 80 n.º 6
(vigor 1900-01-01). DGTF opinion dispensed (mere communication) when the unit value per m² does not exceed the
location limit of art. 124 n.º 5 a) (a parameter here). -/
def dispensaParecerDGTF (valorM2 limiteM2 : Cents) : Bool := decide (valorM2 ≤ limiteM2)

/-! ## Art. 83 — invoices from before decentralisation -/

/-- Source: DL 53/2022 [decreto] art. 83 n.º 2 (vigor 1900-01-01). Local authorities forward the invoice to the
central entity that held the competence within 30 days of receipt; that entity pays (n.º 1). -/
def envioFaturaTempestivo (rececao envio : Date) : Bool := decide (envio.toDays ≤ rececao.toDays + 30)

/-! ## Art. 85 — year-end deadlines -/

/-- Source: DL 53/2022 [decreto] art. 85 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be paid
by 2023-01-05. -/
def encargoPermitido (dataPagamentoPossivel : Date) : Bool := decide (dataPagamentoPossivel ≤ ⟨2023, 1, 5⟩)

/-- Source: DL 53/2022 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Payment means issued by 2022-12-31; a re-issued
payment file reported to 2022-12-31 is valid if its value date is at most 2023-01-05. -/
def pagamentoValido (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ ⟨2023, 1, 5⟩) else decide (emissao ≤ ⟨2022, 12, 31⟩)

/-- Source: DL 53/2022 [decreto] art. 85 n.º 3 (vigor 1900-01-01). Revenue originated or authorized by 2022-12-31
and collected by 2023-01-05 counts for the 2022 budget execution. -/
def relevaExecucao2022 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2022, 12, 31⟩) && decide (cobranca ≤ ⟨2023, 1, 5⟩)

/-! ## Art. 92 — medical services -/

/-- Source: DL 53/2022 [decreto] art. 92 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 92 n.º 2
(vigor 1900-01-01). Direct award allowed, during the economic year, for medical services of the social-security
incapacity systems, ADSE medical boards and home checks, and INMLCF, up to the European thresholds (parameter). -/
def ajusteDiretoPermitido (entidadeAbrangida noAnoEconomico : Bool) (valor limiarEuropeu : Cents) : Bool :=
  entidadeAbrangida && noAnoEconomico && decide (valor ≤ limiarEuropeu)

/-- Source: DL 53/2022 [decreto] art. 92 n.º 3 (vigor 1900-01-01). Medical acts beyond those a contracted expert
committed to are deemed legally adjudicated if the contract value is below 12 500 €. -/
def atosExcedentesAdjudicados (valorContrato : Cents) : Bool := decide (valorContrato < 1250000)

/-! ## Art. 94, 95 — social payments -/

/-- Source: DL 53/2022 [decreto] art. 94 (vigor 1900-01-01). Until 2022-12-31 the PSI may be paid to a natural or
legal person proving that the holder is in its care. -/
def psiPagavelATerceiro (data : Date) (comprovaEncargo : Bool) : Bool :=
  decide (data ≤ ⟨2022, 12, 31⟩) && comprovaEncargo

/-- Source: DL 53/2022 [decreto] art. 95 (vigor 1900-01-01). FGADM subrogated claims: payment in monthly
instalments, at most 48, authorized by the IGFSS board, bearing late-payment interest. -/
def prestacoesFGADMValidas (autorizacao : Bool) (n : Nat) : Bool := autorizacao && decide (1 ≤ n ∧ n ≤ 48)

/-! ## Art. 97-99 — financing operations, guarantees, loans -/

/-- Source: DL 53/2022 [decreto] art. 97 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 97 n.º 2
(vigor 1900-01-01). IGCP prior review of a financing operation by an autonomous service or fund (incl. EPR): amount
above 500 000 €, or accumulated borrowing in the year (including this operation) above 1 250 000 €. -/
def apreciacaoIGCP (montante acumuladoAno : Cents) : Bool :=
  decide (montante > 50000000) || decide (acumuladoAno > 125000000)

theorem n97_acumulado_abrange_operacao_pequena :
    apreciacaoIGCP 40000000 130000000 = true ∧ apreciacaoIGCP 40000000 100000000 = false := by decide

/-- Source: DL 53/2022 [decreto] art. 98 b) (vigor 1900-01-01). Quarterly report to DGTF of guaranteed operations by
day 10 of the month after the quarter. -/
def prazo98 (y q : Nat) : Date := diaDoMesSeguinte y (mesFimTrimestre q) 10

/-- Source: DL 53/2022 [decreto] art. 99 n.º 1 b) (vigor 1900-01-01). Monthly registration with DGO of loans and
active operations by day 10 of the following month. -/
def prazo99 (y m : Nat) : Date := diaDoMesSeguinte y m 10

/-- Source: DL 53/2022 [decreto] art. 99 n.º 3 (vigor 1900-01-01). Reimbursable nationally funded financing that may
carry a performance premium needs prior authorization of the finance and sectoral members. -/
def financiamentoPremioAutorizado (podeTerPremio autFinancas autSetorial : Bool) : Bool :=
  !podeTerPremio || (autFinancas && autSetorial)

/-! ## Art. 101-103 — treasury -/

/-- Source: DL 53/2022 [decreto] art. 101 n.º 2 (vigor 1900-01-01). Communication to IGCP of planned CEDIC
applications by 15 September. -/
def prazo101n2 (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: DL 53/2022 [decreto] art. 101 n.º 4 (vigor 1900-01-01). IGCP may exceptionally determine CEDIC
applications until 30 December, with maturity at most 2023-01-02. -/
def aplicacaoCEDICIGCPValida (y : Nat) (determinacao maturidade : Date) : Bool :=
  decide (determinacao ≤ ⟨y, 12, 30⟩) && decide (maturidade ≤ ⟨2023, 1, 2⟩)

/-- Source: DL 53/2022 [decreto] art. 102 n.º 4 (vigor 1900-01-01). Categories exempt from treasury unity
(n.º 4 a) to i)). -/
inductive IsencaoUT where
  | escolaNaoSuperior | redeExternaMNE | servicoExternoMDN | art29n3DL133 | scml | cgaProtocolo | flad
  | heranca | instituicaoCreditoSignificativa
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 102 n.º 5 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 102 n.º 4
(vigor 1900-01-01). Bound by treasury unity unless in an n.º 4 category or under an IGCP dispensation, granted at
the entity's request in justified exceptional cases, for at most two years. -/
def sujeitoUnidadeTesouraria (isencao : Option IsencaoUT) (dispensaIGCP : Option (Date × Date)) (hoje : Date) :
    Bool :=
  isencao.isNone &&
    match dispensaIGCP with
    | none => true
    | some (inicio, fim) =>
      !(decide (fim.toDays ≤ inicio.toDays + 730) && decide (inicio ≤ hoje) && decide (hoje ≤ fim))

/-- Source: DL 53/2022 [decreto] art. 102 n.º 8 (vigor 1900-01-01). Income from holdings outside treasury unity
(breach or dispensation) is delivered to the central treasury by the end of the month after it was obtained. -/
def prazoEntregaRendimentos (y m : Nat) : Date := fimDoMesSeguinte y m

/-- Source: DL 53/2022 [decreto] art. 102 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 102 n.º 7
(vigor 1900-01-01). Failing the n.º 1 / n.º 2 reporting, or reporting incorrectly, counts as breach of treasury unity;
a dispensation does not exempt from the reporting. -/
def incumprimentoUT (violaUnidade reportou informacaoCorreta : Bool) : Bool :=
  violaUnidade || !reportou || !informacaoCorreta

theorem n102_dispensa_nao_isenta_reporte :
    incumprimentoUT false false true = true := by decide

/-- Source: DL 53/2022 [decreto] art. 103 n.º 1 (vigor 1900-01-01). Credit-card payments by entities under treasury
unity are allowed only with the «Tesouro Português» card. -/
def pagamentoCartaoPermitido (sujeitoUT cartaoTesouro : Bool) : Bool := !sujeitoUT || cartaoTesouro

/-- Source: DL 53/2022 [decreto] art. 103 n.º 5 (vigor 1900-01-01). IGCP provides the card within at most one month
of the request (same day of the next month, clamped to its length). -/
def prazoEmissaoCartao (pedido : Date) : Date :=
  let p := mesSeguinte pedido.y pedido.m
  ⟨p.1, p.2, min pedido.d (Date.daysInMonth p.1 p.2)⟩

/-! ## Art. 107-113 — reporting -/

/-- Source: DL 53/2022 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Monthly registration of available funds,
commitments, payables and arrears by day 10 of the following month. -/
def prazo107n1 (y m : Nat) : Date := diaDoMesSeguinte y m 10

/-- Source: DL 53/2022 [decreto] art. 107 n.º 4 (vigor 1900-01-01). ACSS, DGAL, IGFSS and the regional subsector
send the compiled information to DGO by day 15 of the same following month. -/
def prazo107n4 (y m : Nat) : Date := diaDoMesSeguinte y m 15

/-- Source: DL 53/2022 [decreto] art. 107 n.º 2 (vigor 1900-01-01). Municipalities and parishes that met Budget
art. 85 n.os 5-6 and are outside Lei 8/2012 and DL 127/2012 need not send the available-funds map; arrears are
still reported. -/
def dispensaMapaFundos (cumpriuArt85 excluidoLCPA : Bool) : Bool := cumpriuArt85 && excluidoLCPA

theorem n107_compilacao_depois_registo (y m : Nat) : prazo107n1 y m < prazo107n4 y m := by
  unfold prazo107n1 prazo107n4 diaDoMesSeguinte
  show Date.key _ < Date.key _
  simp [Date.key]

/-- Source: DL 53/2022 [decreto] art. 108 n.º 2 (vigor 1900-01-01). SFA register budget execution and changes in
SIGO by the fifth working day of the following month. -/
def prazo108n2 (feriado : Date → Bool) (y m : Nat) : Date :=
  addDiasUteis feriado (proximoUtil feriado (diaDoMesSeguinte y m 1) 366) 4

/-- Source: DL 53/2022 [decreto] art. 108 n.º 3 (vigor 1900-01-01). Quarterly budget-execution report by day 30 of
the month after the quarter, except the entities of art. 34. -/
def prazo108n3 (y q : Nat) : Date := diaDoMesSeguinte y (mesFimTrimestre q) 30

/-- Source: DL 53/2022 [decreto] art. 108 n.º 5 (vigor 1900-01-01). Quarterly trial balance by the end of the month
after the quarter. -/
def prazo108n5 (y q : Nat) : Date := fimDoMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 53/2022 [decreto] art. 109 n.º 2 (vigor 1900-01-01). Monthly accounts to ACSS by day 10 of the
following month (the month is then closed). -/
def prazo109n2 (y m : Nat) : Date := diaDoMesSeguinte y m 10

/-- Source: DL 53/2022 [decreto] art. 109 n.º 4 (vigor 1900-01-01). ACSS sends the SNS national-accounts execution
to DGO by day 15 of that month. -/
def prazo109n4 (y m : Nat) : Date := diaDoMesSeguinte y m 15

/-- Source: DL 53/2022 [decreto] art. 109 n.º 5 (vigor 1900-01-01). Retention, in 10⁻⁵ cent, of 10 % of the monthly
transfer or contract-programme advance on (total or partial) failure or unreliable information; by ACSS for SEE
entities, by DGO for SPA institutions. -/
def retencao109 (incumprimento : Bool) (transferenciaMensal : Cents) : Int :=
  if incumprimento then scaled transferenciaMensal 10000 else 0

/-- Source: DL 53/2022 [decreto] art. 109 n.º 6 (vigor 1900-01-01). Restoration in the month after the information
is provided: all of the retention, or 90 % of it on repeated failure. -/
def reposicao109 (incumprimento reiterado : Bool) (transferenciaMensal : Cents) : Int :=
  if reiterado then retencao109 incumprimento transferenciaMensal * 90 / 100
  else retencao109 incumprimento transferenciaMensal

/-- On repeated failure the definitive loss is exactly 1 % of the monthly transfer. -/
theorem n109_perda_reiterado (t : Cents) :
    retencao109 true t - reposicao109 true true t = scaled t 1000 := by
  unfold reposicao109 retencao109 scaled
  simp only [Cents, if_true]
  have : t * 10000 * 90 = (t * 9000) * 100 := by
    rw [Int.mul_assoc, Int.mul_assoc]; rfl
  rw [this, Int.mul_ediv_cancel _ (by decide)]
  omega

/-- Source: DL 53/2022 [decreto] art. 110 n.º 1 b) (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 110 n.º 1
d) (vigor 1900-01-01). Autonomous regions: monthly budget execution by day 15 of the following month; reclassified
entities by the end of the month after the quarter. -/
def prazo110b (y m : Nat) : Date := diaDoMesSeguinte y m 15
def prazo110d (y q : Nat) : Date := fimDoMesSeguinte y (mesFimTrimestre q)

/-- Source: DL 53/2022 [decreto] art. 112 n.º 1 d) (vigor 1900-01-01). FSM education-expense statement at the end of
June and of December. -/
def prazos112d (y : Nat) : List Date := [⟨y, 6, 30⟩, ⟨y, 12, 31⟩]

/-- Source: DL 53/2022 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Monthly commitments and arrears data of the local
subsector by day 10 of the following month. -/
def prazo112n3 (y m : Nat) : Date := diaDoMesSeguinte y m 10

/-- Source: DL 53/2022 [decreto] art. 112 n.º 4 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 112 n.º 5
(vigor 1900-01-01). Parishes (cash-flow maps) and intermunicipal entities (loans and total debt): quarterly, within
the 10 days after the quarter. -/
def prazo112n4 (y q : Nat) : Date := (fimTrimestre y q).addDays 10

/-- Source: DL 53/2022 [decreto] art. 112 n.º 7 (vigor 1900-01-01). DGO and DGAL may request additional information
from the entities of n.º 4 (as written). -/
def pedidoAdicionalPermitido (entidadeN4 : Bool) : Bool := entidadeN4

/-- Source: DL 53/2022 [decreto] art. 113 n.º 1 (vigor 1900-01-01). Social-security institutions send execution data
to IGFSS by day 7 of the following month. -/
def prazo113n1 (y m : Nat) : Date := diaDoMesSeguinte y m 7

/-- Source: DL 53/2022 [decreto] art. 113 n.º 2 (vigor 1900-01-01). IGFSS registrations: b) monthly by day 18;
c), d) quarterly by day 18 of the month after the quarter; e), g) by the end of the month after the quarter;
f) by 31 January and 31 July. -/
def prazo113b (y m : Nat) : Date := diaDoMesSeguinte y m 18
def prazo113cd (y q : Nat) : Date := diaDoMesSeguinte y (mesFimTrimestre q) 18
def prazo113eg (y q : Nat) : Date := fimDoMesSeguinte y (mesFimTrimestre q)
def prazos113f (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

/-- Chain of art. 113: institutions report (day 7) before IGFSS registers (day 18). -/
theorem n113_cadeia (y m : Nat) : prazo113n1 y m < prazo113b y m := by
  unfold prazo113n1 prazo113b diaDoMesSeguinte
  show Date.key _ < Date.key _
  simp [Date.key]

theorem n113_quarto_trimestre : prazo113cd 2022 4 = ⟨2023, 1, 18⟩ := by decide

end Law.Acts.DL_53_2022.P020
