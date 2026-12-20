import Law.Common

/-!
# Lei 70/2013 (FCT and FGCT, the work compensation funds), batch 007

## Articles formalized
Scope: 2. FGCT payments: 11 (period, declarations, contra-ordenações), 12 (0,075 %), 17 (unlawful dismissal),
46 (FGCT payment to the worker), 47 (20 days to decide and pay). Funds' running: 20 (25 % cap on running costs),
23 and 39 (meetings), 25 and 41 (fiscal único), 32 (12-month information window), 38 n.º 2 (5 days for the
equivalent mechanisms). FCT closure: 31-A (access to the global accounts), 31-B (mobilisation). Enforcement:
53 n.º 2 (30 days to report to the ACT), 56 (abuso de confiança, 90 days).

## Modelling choices and readings
* Periods in days are nominal: day numbers (`Nat`), "within n days of s" is `s ≤ d ≤ s + n`. The general rules of
  counting are not applied. Absolute dates are `Law.Date`.
* Art. 2 n.º 2 "celebrados após a sua entrada em vigor": entry into force is 2013-10-01 (art. 61 n.º 1, defined
  locally). A contract signed on 2013-10-01 is read as covered (signed while the law is in force).
* Art. 2 n.º 3 "duração inferior ou igual a dois meses": a term contract is excluded when its end date is on or
  before the same calendar day two months after its start (`doisMesesDepois`); open-ended contracts are never excluded.
* Money is in cents, typed `Int` (= `Law.Cents`) so that `omega` sees the literals.
* Art. 12: the entrega is kept exact in units of 10⁻⁵ cent (`Law.scaled`); the statute gives no rounding.
* Art. 17 n.º 1 "pagamento das entregas que deixou de efetuar ... desde esta data": "esta data" literally points to
  the trânsito em julgado just mentioned, but the employer "deixou de efetuar" the entregas from the dismissal.
  `entregas17_leituras` gives the exact gap (all months between dismissal and trânsito). Kept as a note: both
  readings are possible and the text gives no tie-breaker.
* Art. 46: the FGCT amount is computed in **half-cents** (twice the euro value in cents) so that "metade" is exact.
* Art. 31-A n.ºs 2 and 3: count limits on mobilisation are `Option Nat` (`none` = no limit stated).
* Art. 31-B n.º 1: the date of entry into force of Lei 13/2023 is a parameter (not read here); "até à data" is
  read inclusively.
* Art. 20 n.º 2 "terceiro ano de vigência": the year of the fund's life (1-based) is an input.
* Art. 53 n.º 2: the text gives no start for the 30 days; the day the fund learns of the default is an input.
* Facts of judgment (grounds of an opposition, the council's deliberation, being a ROC) are `Bool` inputs.

## Findings
* `trabalhador_cO_sem_quadro`: art. 17 n.º 6 makes a violation of n.º 3 (the **worker's** duty to
  return the FGCT advance within 30 days) a "contraordenação muito grave", but the act itself sets
  no coima frame and names no authority for it: art. 55 sends to the Código do Trabalho regime only
  for the "infrações praticadas pelo empregador", and art. 53 n.º 1 gives the ACT only the cases
  "relativas à conduta do empregador". The general law fills both gaps: DL 433/82 art. 17 n.º 1
  (limits) and art. 34 n.º 2 (authority when the law is silent); if the infraction is a laboral one
  (CT art. 548), CT art. 555 has the frame of an agent without workers.
* `saldo_400k_sem_limite`: art. 31-A n.º 2 limits balances "inferiores a 400 000,00" to two mobilisations, n.º 3
  balances "superiores a 400 000,00" to four; a balance of exactly 400 000,00 € falls in neither, so no limit is stated.

## Notes (not findings)
* Art. 2 n.º 2 still saves "o disposto no artigo 11.º-B", which is revoked in the DB.
* Art. 2 n.º 6 ("incluindo o disposto n.º 3") repeats what n.ºs 1 and 3 already give for temporary-work agencies.
* Art. 17 n.º 6 cites "n.os 1 a 3" although n.º 2 is revoked.
* Art. 46 n.º 2 follows from n.º 1 (`fgct_n2_redundante`).
* Arts. 23/39 and 25/41 are word-for-word the same for the FCT and the FGCT (`reunioes_iguais`).
* Art. 11 n.º 5: the declarations to the FGCT are automatic from the admission communication to the Segurança Social,
  so n.ºs 6 and 7 sanction the employer's communication to the Segurança Social.

## Left out
Art. 2 n.º 4 (definition by reference to CT art. 366), n.º 5 (which services fall under Lei 35/2014 art. 1 n.ºs 2-5,
an input here); art. 11 n.º 2 (obligation in principle); art. 17 n.º 4 (instalment terms set by the council); art. 25
n.º 3 and 41 n.º 3 (remuneration set by the council); art. 31-B n.º 3 a), b), d) (content of the declaration);
art. 38 n.º 1 (list of competences); art. 46 n.ºs 3 and 5 (content of the request); art. 53 n.ºs 1, 3, 4 (competence and
duties of information, beyond `competenciaACT`); art. 56 n.º 1 (the penalties, by reference to RGIT art. 105).
-/

namespace Law.Acts.Lei_70_2013.P007

open Law

/-- `d` is within `n` days after `start` (nominal counting). -/
def within (start n d : Nat) : Bool := start ≤ d && d ≤ start + n

/-- Labour contra-ordenação severity. -/
inductive Gravidade where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-! ## Art. 2 — scope -/

/-- Source: Lei 70/2013 [corpo] art. 61 n.º 1 (vigor 1900-01-01) "A presente lei entra em vigor no dia 1 de outubro
de 2013." -/
def entradaEmVigor : Date := ⟨2013, 10, 1⟩

/-- The same calendar day two months later (the day may overflow; only the order of `Date.key` is used). -/
def doisMesesDepois (t : Date) : Date :=
  if t.m + 2 ≤ 12 then ⟨t.y, t.m + 2, t.d⟩ else ⟨t.y + 1, t.m + 2 - 12, t.d⟩

/-- A labour relation, as far as art. 2 needs it. -/
structure Relacao where
  reguladaPeloCT : Bool
  celebracao : Date
  inicio : Date
  /-- `none` for an open-ended contract. -/
  termo : Option Date
  /-- Employer is one of the services of Lei 35/2014 art. 1 n.ºs 2 to 5 (incl. institutos de regime especial). -/
  servicoLTFP : Bool
  empresaTrabalhoTemporario : Bool

/-- Source: Lei 70/2013 [corpo] art. 2 n.º 3 (vigor 2024-01-01) "contratos de trabalho de duração inferior ou igual a
dois meses estão excluídas". -/
def duracaoAteDoisMeses (r : Relacao) : Bool :=
  match r.termo with
  | none => false
  | some f => decide (f ≤ doisMesesDepois r.inicio)

/-- Source: Lei 70/2013 [corpo] art. 2 n.ºs 1, 2, 3, 5, 6 (vigor 2024-01-01) The law applies to CT relations under
contracts signed after its entry into force, longer than two months, not with the public services of Lei 35/2014
art. 1 n.ºs 2-5; temporary-work agencies are subject to it, including n.º 3. -/
def aplicavel (r : Relacao) : Bool :=
  r.reguladaPeloCT && decide (entradaEmVigor ≤ r.celebracao) && !duracaoAteDoisMeses r && !r.servicoLTFP

/-- Being a temporary-work agency changes nothing in the outcome (n.º 6 restates n.ºs 1 and 3). -/
theorem ett_irrelevante (r : Relacao) :
    aplicavel { r with empresaTrabalhoTemporario := true } = aplicavel { r with empresaTrabalhoTemporario := false } :=
  rfl

/-- Contracts signed before 2013-10-01 are never covered. -/
theorem antes_vigor_excluido (r : Relacao) (h : r.celebracao < entradaEmVigor) : aplicavel r = false := by
  unfold aplicavel
  have : ¬ (entradaEmVigor ≤ r.celebracao) := by
    show ¬ (entradaEmVigor.key ≤ r.celebracao.key); have := h; show ¬ _ ; exact Nat.not_le.mpr h
  simp [this]

/-! ## Art. 11 — obligation to pay -/

/-- Source: Lei 70/2013 [corpo] art. 11 n.º 3 (vigor 2024-01-01) Entregas are due from the day the contract starts
being executed until it ends (`none` = not yet ended). -/
def entregaDevida (inicioExecucao : Nat) (cessacao : Option Nat) (d : Nat) : Bool :=
  inicioExecucao ≤ d && match cessacao with | none => true | some c => d ≤ c

/-- Source: Lei 70/2013 [corpo] art. 11 n.º 4 (vigor 2024-01-01) An update of base pay or diuturnidades must be
declared within five days of the change. -/
def atualizacaoTempestiva (diaAlteracao diaDeclaracao : Nat) : Bool := within diaAlteracao 5 diaDeclaracao

/-- What the employer failed to communicate. -/
inductive FalhaDeclaracao where
  | declaracaoInicial | atualizacao
  deriving DecidableEq, Repr

/-- Source: Lei 70/2013 [corpo] art. 11 n.ºs 6, 7 (vigor 2024-01-01) Missing the initial declaration of base pay is
muito grave; missing an update, when due, is grave. -/
def gravidade11 : FalhaDeclaracao → Gravidade
  | .declaracaoInicial => .muitoGrave
  | .atualizacao => .grave

/-! ## Art. 12 — amount of the entregas -/

/-- Source: Lei 70/2013 [corpo] art. 12 n.º 2 (vigor 2024-01-01) "0,075 %", in milli-percent. -/
def taxaFGCT : Rate := 75

/-- Source: Lei 70/2013 [corpo] art. 12 n.º 2 (vigor 2024-01-01) Employer's entrega to the FGCT per worker: 0,075 % of
base pay plus diuturnidades, in 10⁻⁵ cent. -/
def entregaFGCT (retribuicaoBase diuturnidades : Int) : Int :=
  scaled (retribuicaoBase + diuturnidades) taxaFGCT

/-- On 1 000 € of base pay the entrega is exactly 75 cents. -/
theorem entrega_1000_euros : entregaFGCT 100000 0 = 75 * 100000 := by decide

/-- The entrega grows with pay. -/
theorem entrega_mono (b b' d : Int) (h : b ≤ b') : entregaFGCT b d ≤ entregaFGCT b' d := by
  unfold entregaFGCT scaled taxaFGCT; omega

/-! ## Art. 17 — unlawful dismissal -/

/-- Source: Lei 70/2013 [corpo] art. 17 n.º 1 (vigor 2024-01-01) After a final judgment ordering reinstatement, the
employer must re-include the worker in the FGCT within 30 days of the trânsito em julgado. -/
def reinclusaoTempestiva (transito diaReinclusao : Nat) : Bool := within transito 30 diaReinclusao

/-- Source: Lei 70/2013 [corpo] art. 17 n.º 1 (vigor 2024-01-01) Months for which back entregas are owed: "desde esta
data". Literal reading: from the trânsito em julgado; alternative: from the dismissal. Months are indices. -/
def entregasEmFalta (literal : Bool) (mesDespedimento mesTransito mesPagamento : Nat) : Nat :=
  if literal then mesPagamento - mesTransito else mesPagamento - mesDespedimento

/-- The two readings differ by exactly the months between dismissal and trânsito em julgado. -/
theorem entregas17_leituras (md mt mp : Nat) (h1 : md ≤ mt) (h2 : mt ≤ mp) :
    entregasEmFalta false md mt mp = entregasEmFalta true md mt mp + (mt - md) := by
  simp [entregasEmFalta]; omega

/-- Source: Lei 70/2013 [corpo] art. 17 n.ºs 3, 4 (vigor 2024-01-01) If the FGCT advanced part of the compensation, the
worker must return it within 30 days of the final judgment declaring the dismissal unlawful (globally, or in
instalments if an agreement with the FGCT is made). -/
def devolucaoEmDia (fgctAcionado : Bool) (transito : Nat) (acordoPrestacoes : Bool) (diaDevolucao : Option Nat) :
    Bool :=
  !fgctAcionado || acordoPrestacoes ||
    match diaDevolucao with | none => false | some d => within transito 30 d

/-- Who bears each duty of art. 17. -/
inductive Sujeito where
  | empregador | trabalhador
  deriving DecidableEq, Repr

/-- Source: Lei 70/2013 [corpo] art. 17 n.ºs 1, 3 (vigor 2024-01-01) Addressee of each duty: n.º 1 the employer,
n.º 3 the worker. -/
def sujeito17 (n : Nat) : Sujeito := if n = 3 then .trabalhador else .empregador

/-- Source: Lei 70/2013 [corpo] art. 17 n.º 6 (vigor 2024-01-01) "Constitui contraordenação muito grave a violação do
disposto nos n.os 1 a 3." -/
def gravidade17 (n : Nat) : Option Gravidade := if 1 ≤ n ∧ n ≤ 3 then some .muitoGrave else none

/-- Source: Lei 70/2013 [corpo] art. 55 (vigor 1900-01-01) The CT coima regime applies "relativamente às infrações
praticadas pelo empregador" (defined locally, read from the DB). -/
def temQuadroCoima : Sujeito → Bool
  | .empregador => true
  | .trabalhador => false

/-- Source: Lei 70/2013 [corpo] art. 53 n.º 1 (vigor 2024-01-01) The ACT is competent for contra-ordenações "relativas
à conduta do empregador". -/
def competenciaACT : Sujeito → Bool
  | .empregador => true
  | .trabalhador => false

/-- Finding: for the worker's breach of art. 17 n.º 3, a muito grave contra-ordenação, the act
itself sets no coima frame and names no authority; the general regime supplies both (see the
header). -/
theorem trabalhador_cO_sem_quadro :
    gravidade17 3 = some .muitoGrave ∧ sujeito17 3 = .trabalhador ∧
    temQuadroCoima (sujeito17 3) = false ∧ competenciaACT (sujeito17 3) = false := by decide

/-! ## Art. 20 — running costs -/

/-- Source: Lei 70/2013 [corpo] art. 20 n.º 1 (vigor 1900-01-01) Running costs are covered only by deductions from
investment income, at most 25 % of the income generated. -/
def deducaoAdmissivel (rendimento deducao : Int) : Bool :=
  decide (0 ≤ deducao) && decide (4 * deducao ≤ rendimento)

/-- Source: Lei 70/2013 [corpo] art. 20 n.º 2 (vigor 1900-01-01) In the third year of the fund the council may approve
a settlement of uncovered initial costs. -/
def acertoContasPermitido (anoVigencia : Nat) (deliberacaoConselho : Bool) : Bool :=
  anoVigencia == 3 && deliberacaoConselho

/-- With no positive income there is nothing to deduct. -/
theorem sem_rendimento_sem_deducao (r d : Int) (hr : r ≤ 0) (h : deducaoAdmissivel r d = true) : d = 0 := by
  simp only [deducaoAdmissivel, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Arts. 23, 39 — meetings of the councils -/

/-- Source: Lei 70/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01) The FCT council has a president and 11 vogais. -/
def membrosConselhoFCT : Nat := 1 + 11

/-- Source: Lei 70/2013 [corpo] art. 37 n.º 1 (vigor 1900-01-01) The FGCT council has a president and 11 vogais. -/
def membrosConselhoFGCT : Nat := 1 + 11

/-- A request signed by `pedintes` of `membros` reaches one third. -/
def umTerco (pedintes membros : Nat) : Bool := 3 * pedintes ≥ membros

/-- Source: Lei 70/2013 [corpo] art. 23 n.º 1 (vigor 1900-01-01) The FCT council meets once a month, and
extraordinarily when the president convenes it on his own initiative or at the request of one third of the members. -/
def reuniaoExtraordinariaFCT (iniciativaPresidente : Bool) (pedintes : Nat) : Bool :=
  iniciativaPresidente || umTerco pedintes membrosConselhoFCT

/-- Source: Lei 70/2013 [corpo] art. 39 n.º 1 (vigor 1900-01-01) Same rule for the FGCT council. -/
def reuniaoExtraordinariaFGCT (iniciativaPresidente : Bool) (pedintes : Nat) : Bool :=
  iniciativaPresidente || umTerco pedintes membrosConselhoFGCT

/-- Source: Lei 70/2013 [corpo] art. 23 n.º 2 (vigor 1900-01-01) A member may delegate his vote only within his own
representation (FCT). -/
def delegacaoValidaFCT (representacaoDelegante representacaoDelegado : Nat) : Bool :=
  representacaoDelegante == representacaoDelegado

/-- Source: Lei 70/2013 [corpo] art. 39 n.º 2 (vigor 1900-01-01) Same rule for the FGCT council. -/
def delegacaoValidaFGCT (representacaoDelegante representacaoDelegado : Nat) : Bool :=
  representacaoDelegante == representacaoDelegado

/-- Four members (out of 12) are the smallest group that can force an extraordinary meeting. -/
theorem quatro_membros (p : Nat) : reuniaoExtraordinariaFCT false p = true ↔ 4 ≤ p := by
  simp [reuniaoExtraordinariaFCT, umTerco, membrosConselhoFCT]; omega

/-- The two councils follow identical meeting rules. -/
theorem reunioes_iguais (b : Bool) (p : Nat) : reuniaoExtraordinariaFCT b p = reuniaoExtraordinariaFGCT b p := rfl

/-! ## Arts. 25, 41 — fiscal único -/

/-- Source: Lei 70/2013 [corpo] art. 25 n.ºs 1, 2 (vigor 1900-01-01) FCT fiscal único (and suplente): chosen from
ROCs by the council; three-year mandate renewable for equal periods. Returns the year the mandate ends after `k`
renewals, or `none` if the person is not eligible. -/
def fimMandatoFiscalFCT (eROC : Bool) (anoInicio k : Nat) : Option Nat :=
  if eROC then some (anoInicio + 3 * (k + 1)) else none

/-- Source: Lei 70/2013 [corpo] art. 41 n.ºs 1, 2 (vigor 1900-01-01) Same rule for the FGCT fiscal único. -/
def fimMandatoFiscalFGCT (eROC : Bool) (anoInicio k : Nat) : Option Nat :=
  if eROC then some (anoInicio + 3 * (k + 1)) else none

/-- No cap on renewals: every multiple of three years is a possible total. -/
theorem renovacao_ilimitada (a k : Nat) : fimMandatoFiscalFCT true a k = some (a + 3 * (k + 1)) := rfl

/-! ## Art. 31-A — access to the employer's global account balances -/

/-- Source: Lei 70/2013 [corpo] art. 31-A n.º 1 (vigor 2024-01-01) Balances may be mobilised "a partir do último
trimestre de 2023 e até 31 de dezembro de 2026". -/
def janelaMobilizacao (d : Date) : Bool := decide (Date.mk 2023 10 1 ≤ d) && decide (d ≤ Date.mk 2026 12 31)

/-- Source: Lei 70/2013 [corpo] art. 31-A n.ºs 2, 3 (vigor 2024-01-01) Maximum number of mobilisations by balance (in
cents, value at constitution): below 400 000,00 € two, above four; `none` = no limit stated. -/
def limiteMobilizacoes (saldo : Int) : Option Nat :=
  if saldo < 40000000 then some 2 else if saldo > 40000000 then some 4 else none

/-- Source: Lei 70/2013 [corpo] art. 31-A n.ºs 1, 2, 3, 4 (vigor 2024-01-01) The `n`-th mobilisation (1-based) on date
`d`, with effective use on `diaUso`, is allowed: within the window, within the count limit, used by the FCT's
extinction. -/
def mobilizacaoPermitida (saldo : Int) (n : Nat) (d diaUso extincaoFCT : Date) : Bool :=
  janelaMobilizacao d &&
  (match limiteMobilizacoes saldo with | none => true | some l => n ≤ l) &&
  decide (diaUso ≤ extincaoFCT)

/-- Source: Lei 70/2013 [corpo] art. 31-A n.º 5 (vigor 2024-01-01) Reimbursement is the balance net of the employer's
debts to the FGCT. -/
def reembolso (saldo dividaFGCT : Nat) : Nat := saldo - dividaFGCT

/-- Finding: a balance of exactly 400 000,00 € has no stated limit, and it is the only such balance. -/
theorem saldo_400k_sem_limite (s : Int) : limiteMobilizacoes s = none ↔ s = 40000000 := by
  unfold limiteMobilizacoes
  split <;> (try split) <;> simp <;> omega

/-- Consequence: at exactly 400 000,00 € a fifth mobilisation inside the window is not barred by the text. -/
theorem quinta_mobilizacao_400k :
    mobilizacaoPermitida 40000000 5 ⟨2025, 1, 1⟩ ⟨2025, 1, 1⟩ ⟨2026, 12, 31⟩ = true ∧
    mobilizacaoPermitida 40000001 5 ⟨2025, 1, 1⟩ ⟨2025, 1, 1⟩ ⟨2026, 12, 31⟩ = false := by decide

/-! ## Art. 31-B — mobilisation of the FCT -/

/-- Finalities of art. 3 n.º 1 a) to d) chosen for one mobilisation (cumulable, n.º 2). -/
structure Finalidades where
  habitacao : Bool       -- a)
  outrosAcordados : Bool -- b)
  formacao : Bool        -- c)
  compensacao : Bool     -- d)

/-- Source: Lei 70/2013 [corpo] art. 31-B n.º 1 (vigor 2024-01-01) Finality d) only benefits workers included in the
FCT up to the entry into force of Lei 13/2023 (parameter); the others benefit all workers. -/
def trabalhadorBeneficiavel (f : Finalidades) (inclusao vigorLei13_2023 : Date) : Bool :=
  !f.compensacao || decide (inclusao ≤ vigorLei13_2023)

/-- Situation of the workers' structures and of the consultation. -/
structure Consulta where
  /-- There is a comissão de trabalhadores, intersindical or sindical commission, or delegado sindical. -/
  haEstruturas : Bool
  diaAuscultacao : Nat
  /-- Day of the opposition, if any. -/
  oposicao : Option Nat
  /-- The opposition alleges a finality outside the law or breach of equity / equal treatment. -/
  fundamentoAdmissivel : Bool
  diaComunicacao : Nat
  acordoEstruturas : Bool

/-- Source: Lei 70/2013 [corpo] art. 31-B n.º 5 (vigor 2024-01-01) An opposition counts only if made within 10
consecutive days and on one of the two admissible grounds. -/
def oposicaoEficaz (c : Consulta) : Bool :=
  match c.oposicao with
  | none => false
  | some d => within c.diaAuscultacao 10 d && c.fundamentoAdmissivel

/-- Source: Lei 70/2013 [corpo] art. 31-B n.ºs 3 c), d), 4, 5, 6 (vigor 2024-01-01) Whether the employer may mobilise on
`dia`: for a) or c), consultation without effective opposition and with the 10 days elapsed (or, with no structures,
communication to the workers 10 days before); for b), an agreement with the structures. -/
def mobilizacaoFCTAdmissivel (f : Finalidades) (c : Consulta) (dia : Nat) : Bool :=
  let ac := f.habitacao || f.formacao
  let okAC :=
    if c.haEstruturas then !oposicaoEficaz c && c.diaAuscultacao + 10 ≤ dia
    else c.diaComunicacao + 10 ≤ dia
  (!ac || okAC) && (!f.outrosAcordados || c.acordoEstruturas)

/-- Finality d) alone requires neither consultation nor agreement. -/
theorem compensacao_sem_consulta (c : Consulta) (dia : Nat) :
    mobilizacaoFCTAdmissivel ⟨false, false, false, true⟩ c dia = true := by
  simp [mobilizacaoFCTAdmissivel]

/-- An opposition on another ground never blocks the mobilisation. -/
theorem oposicao_infundada (c : Consulta) (h : c.fundamentoAdmissivel = false) : oposicaoEficaz c = false := by
  unfold oposicaoEficaz; split <;> simp [h]

/-! ## Art. 32 — information -/

/-- Source: Lei 70/2013 [corpo] art. 32 (vigor 2024-01-01) The information on the website must cover the 12 months
before the current month (months as indices). -/
def mesCoberto (mesAtual mes : Nat) : Bool := mes < mesAtual && mesAtual ≤ mes + 12

/-! ## Art. 38 — council of the FGCT -/

/-- Source: Lei 70/2013 [corpo] art. 38 n.º 2 (vigor 1900-01-01) The equivalent mechanisms must answer the FGCT
council's request "no prazo máximo de cinco dias". -/
def respostaMecanismoTempestiva (diaPedido diaResposta : Nat) : Bool := within diaPedido 5 diaResposta

/-! ## Art. 46 — FGCT payment -/

/-- Source: Lei 70/2013 [corpo] art. 46 n.ºs 1, 2, 9 (vigor 2024-01-01) FGCT payment, in half-cents: half of the CT
art. 366 compensation less what the employer paid; nothing if the employer paid half or more; at most the fund's
assets. -/
def pagamentoFGCT2 (compensacao pagoEmpregador patrimonio : Nat) : Nat :=
  if 2 * pagoEmpregador ≥ compensacao then 0 else min (compensacao - 2 * pagoEmpregador) (2 * patrimonio)

/-- Source: Lei 70/2013 [corpo] art. 46 n.ºs 6, 10 (vigor 2024-01-01) The employer must give the information within
four days; failure is a grave contra-ordenação. -/
def infoEmpregador46 (diaPedido : Nat) (diaResposta : Option Nat) : Option Gravidade :=
  match diaResposta with
  | some d => if within diaPedido 4 d then none else some .grave
  | none => some .grave

/-- N.º 2 adds nothing to n.º 1: with the subtraction truncated at zero, n.º 1 alone already gives 0. -/
theorem fgct_n2_redundante (c p pat : Nat) :
    pagamentoFGCT2 c p pat = min (c - 2 * p) (2 * pat) := by
  unfold pagamentoFGCT2; split <;> omega

/-- With enough assets, the worker receives at least half the compensation in total (employer + FGCT). -/
theorem metade_garantida (c p pat : Nat) (hpat : c ≤ 2 * pat) :
    2 * p + pagamentoFGCT2 c p pat ≥ c := by
  unfold pagamentoFGCT2; split <;> omega

/-- The FGCT never pays more than half the compensation. -/
theorem fgct_le_metade (c p pat : Nat) : pagamentoFGCT2 c p pat ≤ c := by
  unfold pagamentoFGCT2; split <;> omega

/-! ## Art. 47 — time to decide -/

/-- Source: Lei 70/2013 [corpo] art. 47 n.ºs 1, 2 (vigor 1900-01-01) The FGCT must decide within 20 days of the
request and, if payment is due, pay within the same period. -/
def fgctCumpre (diaRequerimento diaDecisao : Nat) (devido : Bool) (diaPagamento : Option Nat) : Bool :=
  within diaRequerimento 20 diaDecisao &&
    (!devido || match diaPagamento with | none => false | some d => within diaRequerimento 20 d)

/-! ## Art. 53 — reporting to the ACT -/

/-- Source: Lei 70/2013 [corpo] art. 53 n.º 2 (vigor 2024-01-01) The FCT and FGCT report every default of the employer
to the ACT within 30 days (from the day they learn of it, an input). -/
def comunicacaoACTTempestiva (diaConhecimento diaComunicacao : Nat) : Bool :=
  within diaConhecimento 30 diaComunicacao

/-! ## Art. 56 — abuso de confiança -/

/-- Source: Lei 70/2013 [corpo] art. 56 n.ºs 1, 2 (vigor 2024-01-01) Failure to hand the worker (wholly or partly) the
compensation reimbursed by the FCT is punishable only once more than 90 days have passed since the end of the
reimbursement period. -/
def abusoConfiancaPunivel (devido entregue : Nat) (termoReembolso dia : Nat) : Bool :=
  entregue < devido && termoReembolso + 90 < dia

/-- Day 90 itself is not yet punishable; day 91 is. -/
theorem abuso_dia_91 (dev ent t : Nat) (h : ent < dev) :
    abusoConfiancaPunivel dev ent t (t + 90) = false ∧ abusoConfiancaPunivel dev ent t (t + 91) = true := by
  simp [abusoConfiancaPunivel, h]

end Law.Acts.Lei_70_2013.P007
