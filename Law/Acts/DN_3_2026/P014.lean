import Law.Common
import Law.Prazos.Counting

/-!
# DN 3/2026 (national exams regulation), annex: arts. 71, 75, 77, 78, 84, 86, 95

## Articles formalized
DN 3/2026 [anexo] art. 71 (classification of the secondary *provas de equivalência à frequência*), 75 (request for
re-appraisal: deadline, € 25 deposit, refund, grounds, no deposit for sum errors), 77 (complaint after re-appraisal:
deadlines, grounds, scope, refund), 78 (grade improvement: windows, only a higher grade counts, same test code,
no foreign approvals), 84 (Form A for dyslexia / PEL: ordinary and exceptional route, reading of statements), 86
(sitting a missed 1st-phase exam in the 2nd phase: authorisation, 5-business-day request, director's submission,
use in the access contest, treated as a 1st-phase exam), 95 (special season for high-performance athletes:
29 May request, € 25 deposit, deadlines).

## Modelling choices and readings
* Days are `Date.toDays` numbers; business days (*dias úteis*) are counted with `addC C.biz` from
  `Law.Prazos.Counting` (the `k`-th business day after the starting day, that day itself not counted), for any calendar `C`.
* Scores are natural numbers. Exam points run 0..200, grades 0..20 (art. 71 n.º 6). "Arredondada às unidades" is
  rounding half up (`roundHalfUp`).
* Art. 71 n.º 3: the text takes a weighted mean of "as classificações obtidas nas duas componentes" without saying
  on which scale. Main reading: each component gets its own 0..20 grade (rounded, n.º 6) and the weighted mean of those
  grades is rounded (`cfdDuasComponentes`). Other reading: weighted mean of the raw points, then converted
  (`cfdPontos`). `leituras_arredondamento_diferem` shows they disagree on a pass/fail boundary (written 80, oral 125
  points: 10 against 9). This is a note, not a finding: the rules do not fix the scale.
* Judgments ("motivos graves", "fundamentada", "evidências", authorisation by the president of the JNE) are `Bool` inputs.
* Art. 95 n.º 4 "até à terceira semana de agosto": read as 21 August at the latest (the first three 7-day blocks).
  A calendar-week reading would move the limit by up to six days. Kept as a note.
* Art. 95 n.º 7 "até ao dia útil anterior ao início da 1.ª fase": a confirmation counts if made on a business day
  before the start of the 1st phase (`confirmacaoTempestiva`).

## Notes (not findings)
* Art. 75 n.º 2 says that if the re-appraisal does not raise the grade, the deposit "passa a constituir receita própria
  da escola"; art. 77 n.º 10 keeps it in custody and refunds it if the complaint raises the grade above the initial
  one. Read as a special rule that suspends 75 n.º 2 while a complaint is pending; `deposito_restituido_global` gives the
  combined result (refund iff either the re-appraisal or the complaint ends above the initial grade).
* Art. 77 n.º 10 compares with the *initial* grade: if the re-appraisal lowered the grade (allowed: the whole test is
  re-appraised, 75 n.º 4) and the complaint gives back part of it without going over the initial grade, there is no
  refund (`reclamacao_sobe_sem_restituicao`). This follows the plain text.
* Art. 86 n.º 12 refers to "os casos previstos nos n.os 9 e 10"; given its subject (information about the student's
  school situation), it most likely means n.ºs 10 and 11 (conditional admission). The literal reference does not remove
  any rule that n.º 11 needs (n.º 11 already makes validation depend on the appeal decision), so this is a note.
* Art. 78 n.º 2 b) ("ambas as fases do ano escolar seguinte") and n.º 6 b) ("no ano letivo anterior") give the same
  window, for national exams and for *provas de equivalência*, respectively (`janelas_melhoria_coincidem`).
* Art. 95 n.º 7 refunds the deposit after the exams. Under n.º 12, missing any one exam forfeits it, however many exams
  the student enrolled in (`deposito_epoca_especial_perdido`).

## Findings
None.

## Left out
Art. 71 n.ºs 1-2 (who grades: schools and juries of art. 57), 75 n.º 6 (competence of the director), 77 n.ºs 5-7 and
11 (who reviews the complaint), 84 content of Form A itself, 86 n.ºs 4-6 (documents in the file), 95 n.ºs 3, 5, 6, 8-10
(who validates and informs; enrolment within the 2nd-phase periods of quadros I and II, not in the batch).
-/

namespace Law.Acts.DN_3_2026.P014

open Law Law.Prazos

/-! ## Rounding -/

/-- Rounding of `n / d` to units, half up (`d > 0`). -/
def roundHalfUp (n d : Nat) : Nat := (2 * n + d) / (2 * d)

/-! ## Art. 71 — classification of the *provas de equivalência à frequência* -/

/-- Source: DN 3/2026 [anexo] art. 71 n.º 6 (vigor 1900-01-01). Points 0..200 to the exam grade (CE), 0..20 rounded. -/
def ceDePontos (p : Nat) : Nat := roundHalfUp p 10

/-- Kind of a two-component test (art. 71 n.º 3). -/
inductive TipoDuas where
  | escritaOral          -- a) written + oral
  | escritaPratica       -- b) written + practical (tabela B of quadro X)
  | educacaoFisica       -- b) exception: Educação Física
  deriving DecidableEq, Repr

/-- Source: DN 3/2026 [anexo] art. 71 n.º 3 a)-b) (vigor 1900-01-01). Weights in percent (written, other component). -/
def pesos : TipoDuas → Nat × Nat
  | .escritaOral => (70, 30)
  | .escritaPratica => (70, 30)
  | .educacaoFisica => (30, 70)

theorem pesos_somam_100 (t : TipoDuas) : (pesos t).1 + (pesos t).2 = 100 := by cases t <;> rfl

/-- Source: DN 3/2026 [anexo] art. 71 n.º 3, n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). CFD of a two-component test.
Inputs are the points (0..200) of each component, `none` when the component was missed or not done. Missing a component
gives no grade and so no approval (n.º 5); otherwise the CFD is the rounded weighted mean of the component grades. -/
def cfdDuasComponentes (t : TipoDuas) (escrita outra : Option Nat) : Option Nat :=
  match escrita, outra with
  | some e, some o => some (roundHalfUp ((pesos t).1 * ceDePontos e + (pesos t).2 * ceDePontos o) 100)
  | _, _ => none

/-- Other reading of art. 71 n.º 3: weighted mean of the raw points, then the 0..20 conversion of n.º 6. -/
def cfdPontos (t : TipoDuas) (escrita outra : Option Nat) : Option Nat :=
  match escrita, outra with
  | some e, some o => some (roundHalfUp ((pesos t).1 * e + (pesos t).2 * o) 1000)
  | _, _ => none

/-- n.º 5: missing either component means no grade. -/
theorem falta_componente_sem_classificacao (t : TipoDuas) (x : Option Nat) :
    cfdDuasComponentes t none x = none ∧ cfdDuasComponentes t x none = none := by
  cases x <;> simp [cfdDuasComponentes]

/-- The CFD stays on the 0..20 scale for any points in 0..200. -/
theorem cfd_le_20 (t : TipoDuas) (e o : Nat) (he : e ≤ 200) (ho : o ≤ 200) :
    ∀ c, cfdDuasComponentes t (some e) (some o) = some c → c ≤ 20 := by
  intro c h
  have h1 : ceDePontos e ≤ 20 := by unfold ceDePontos roundHalfUp; omega
  have h2 : ceDePontos o ≤ 20 := by unfold ceDePontos roundHalfUp; omega
  cases t <;> simp [cfdDuasComponentes, pesos, roundHalfUp] at h <;> omega

/-- More written points never lower the CFD. -/
theorem cfd_mono_escrita (t : TipoDuas) (e e' o : Nat) (h : e ≤ e') :
    ∀ c c', cfdDuasComponentes t (some e) (some o) = some c →
      cfdDuasComponentes t (some e') (some o) = some c' → c ≤ c' := by
  intro c c' h1 h2
  have : ceDePontos e ≤ ceDePontos e' := by unfold ceDePontos roundHalfUp; omega
  cases t <;> simp [cfdDuasComponentes, pesos, roundHalfUp] at h1 h2 <;> subst h1 h2 <;> omega

/-- The two rounding readings disagree on the pass/fail boundary: written 80, oral 125 points. -/
theorem leituras_arredondamento_diferem :
    cfdDuasComponentes .escritaOral (some 80) (some 125) = some 10 ∧
    cfdPontos .escritaOral (some 80) (some 125) = some 9 := by decide

/-- Educação Física swaps the weights: the same points give different grades. -/
theorem educacao_fisica_inverte :
    cfdDuasComponentes .escritaPratica (some 200) (some 0) = some 14 ∧
    cfdDuasComponentes .educacaoFisica (some 200) (some 0) = some 6 := by decide

/-! ## Art. 75 — re-appraisal -/

/-- Source: DN 3/2026 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Deposit of € 25, in cents. -/
def depositoReapreciacao : Cents := 2500

/-- Source: DN 3/2026 [anexo] art. 75 n.º 1 (vigor 1900-01-01). The request is filed in the two business days after the
end `fim74` of the period of art. 74 n.º 3 (outside the batch, a parameter). -/
def reapreciacaoTempestiva (C : Cal) (fim74 entrega : Nat) : Prop :=
  fim74 < entrega ∧ entrega ≤ addC C.biz fim74 2

/-- Facts about a re-appraisal request. -/
structure PedidoReapreciacao where
  soErrosSomaOuSelecao : Bool   -- n.º 5: only sum errors / selection items
  temAlegacao : Bool
  fundamentosAdmitidos : Bool   -- n.º 3: scientific, criteria, or procedural defect only
  elementosIdentificativos : Bool
  depositou : Bool

/-- Source: DN 3/2026 [anexo] art. 75 n.º 1, n.º 3, n.º 5 (vigor 1900-01-01). Deposit owed: none if the request is only
about sum errors or selection items, otherwise € 25. -/
def depositoDevido (p : PedidoReapreciacao) : Cents :=
  if p.soErrosSomaOuSelecao then 0 else depositoReapreciacao

/-- Source: DN 3/2026 [anexo] art. 75 n.º 1, n.º 3, n.º 5 (vigor 1900-01-01). Admissibility: timely; for a request that
is not only about sum errors, an allegation is required, with admitted grounds, no identifying elements (otherwise
summary rejection), and the deposit. -/
def reapreciacaoAdmitida (C : Cal) (fim74 entrega : Nat) (p : PedidoReapreciacao) : Prop :=
  reapreciacaoTempestiva C fim74 entrega ∧
  (p.soErrosSomaOuSelecao = true ∨
    (p.temAlegacao = true ∧ p.fundamentosAdmitidos = true ∧
      p.elementosIdentificativos = false ∧ p.depositou = true))

/-- Source: DN 3/2026 [anexo] art. 75 n.º 2 (vigor 1900-01-01). The deposit goes back to the student iff the re-appraised
grade is higher than the initial one; otherwise it becomes school revenue. -/
def restituiReapreciacao (inicial reapreciada : Nat) : Bool := decide (inicial < reapreciada)

theorem soma_sem_deposito (p : PedidoReapreciacao) (h : p.soErrosSomaOuSelecao = true) :
    depositoDevido p = 0 := by simp [depositoDevido, h]

/-- A request that mentions the student's personal situation is rejected unless it is only about sum errors. -/
theorem identificacao_indeferida (C : Cal) (f e : Nat) (p : PedidoReapreciacao)
    (h1 : p.soErrosSomaOuSelecao = false) (h2 : p.elementosIdentificativos = true) :
    ¬ reapreciacaoAdmitida C f e p := by
  simp [reapreciacaoAdmitida, h1, h2]

/-! ## Art. 77 — complaint -/

/-- Source: DN 3/2026 [anexo] art. 77 n.º 2 (vigor 1900-01-01). The complaint is filed in the two business days after the
posting of the re-appraisal results; the director forwards it the same day or the next business day. -/
def reclamacaoTempestiva (C : Cal) (afixacao entrega envio : Nat) : Prop :=
  afixacao < entrega ∧ entrega ≤ addC C.biz afixacao 2 ∧ entrega ≤ envio ∧ envio ≤ addC C.biz entrega 1

/-- Source: DN 3/2026 [anexo] art. 77 n.º 8 (vigor 1900-01-01). Latest day for the decision of the JNE president:
30 business days from the filing at the school. -/
def limiteDecisaoReclamacao (C : Cal) (entrega : Nat) : Nat := addC C.biz entrega 30

/-- Source: DN 3/2026 [anexo] art. 77 n.º 3, n.º 4 (vigor 1900-01-01). Admissibility: only disagreement on applying the
criteria or a procedural defect, no identifying elements, and only items that were re-appraised (alleged by the student
or changed by the rapporteur). -/
def reclamacaoAdmitida (fundamentoAdmitido identificativos : Bool)
    (itens alegados alterados : List Nat) : Prop :=
  fundamentoAdmitido = true ∧ identificativos = false ∧ ∀ i ∈ itens, i ∈ alegados ∨ i ∈ alterados

/-- Source: DN 3/2026 [anexo] art. 77 n.º 10 (vigor 1900-01-01). After a re-appraisal that did not raise the grade, the
deposit goes back iff the complaint grade is higher than the initial grade. -/
def restituiReclamacao (inicial reapreciada reclamada : Nat) : Bool :=
  !restituiReapreciacao inicial reapreciada && decide (inicial < reclamada)

/-- Combined rule of 75 n.º 2 and 77 n.º 10: the deposit goes back iff either grade ends above the initial one. -/
theorem deposito_restituido_global (i r c : Nat) :
    (restituiReapreciacao i r || restituiReclamacao i r c) = true ↔ (i < r ∨ i < c) := by
  simp [restituiReclamacao, restituiReapreciacao]; omega

/-- The re-appraisal lowered 12 to 9, the complaint gives back 11: no refund. -/
theorem reclamacao_sobe_sem_restituicao :
    restituiReapreciacao 12 9 = false ∧ restituiReclamacao 12 9 11 = false := by decide

/-! ## Art. 78 — grade improvement -/

/-- Exam phases. -/
inductive Fase where | primeira | segunda
  deriving DecidableEq, Repr

/-- Source: DN 3/2026 [anexo] art. 78 n.º 2 a)-b) (vigor 1900-01-01). National exams for improvement after approval in
year `ano`: 2nd phase of that year, or either phase of the next year. -/
def janelaExame (ano anoProva : Nat) (f : Fase) : Bool :=
  (anoProva == ano && f == .segunda) || anoProva == ano + 1

/-- Source: DN 3/2026 [anexo] art. 78 n.º 6 a)-b) (vigor 1900-01-01). *Provas de equivalência* for improvement (subjects
with no national exam): 2nd phase of the year of approval, or both phases if approval was in the previous school year. -/
def janelaPEF (ano anoProva : Nat) (f : Fase) : Bool :=
  (anoProva == ano && f == .segunda) || (anoProva == ano + 1)

theorem janelas_melhoria_coincidem (a b : Nat) (f : Fase) : janelaExame a b f = janelaPEF a b f := rfl

/-- Source: DN 3/2026 [anexo] art. 78 n.º 7, n.º 8 (vigor 1900-01-01). Improvement is allowed only with the same test code
as the first approval, and never for an approval obtained in a foreign school system. -/
def melhoriaPermitida (ano anoProva : Nat) (f : Fase) (mesmoCodigo estrangeiro : Bool) : Bool :=
  janelaExame ano anoProva f && mesmoCodigo && !estrangeiro

/-- Source: DN 3/2026 [anexo] art. 78 n.º 3 (vigor 1900-01-01). Only a higher improvement grade counts. -/
def classificacaoAposMelhoria (anterior melhoria : Nat) : Nat := max anterior melhoria

theorem melhoria_nunca_baixa (a m : Nat) : a ≤ classificacaoAposMelhoria a m := Nat.le_max_left a m

/-- Source: DN 3/2026 [anexo] art. 78 n.º 4, n.º 5 (vigor 1900-01-01). Internal students approved in the year of
attendance may sit the exam for improvement only in the 2nd phase of the same year, as internal students; their CIF
stays valid until that phase. -/
def melhoriaInterno (ano anoProva : Nat) (f : Fase) (comoInterno : Bool) : Bool :=
  anoProva == ano && f == .segunda && comoInterno

/-- Two years later is outside every improvement window. -/
theorem fora_da_janela (a : Nat) (f : Fase) : janelaExame a (a + 2) f = false := by
  cases f <;> simp [janelaExame]

/-! ## Art. 84 — dyslexia and PEL -/

/-- Source: DN 3/2026 [anexo] art. 84 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Form A may be used if grounded on the
internal-assessment adaptations (n.º 2 a)) and on evidence of early continued intervention (n.º 2 b)); exceptionally,
in secondary school, without b), if the JNE president authorises on an EMAEI request grounded on all of n.º 3 a)-e). -/
def fichaAAplicavel (adaptacoesInternas evidenciasPrecoces secundario autorizacaoJNE
    requerimentoCompleto : Bool) : Bool :=
  (adaptacoesInternas && evidenciasPrecoces) ||
  (secundario && !evidenciasPrecoces && autorizacaoJNE && requerimentoCompleto)

/-- The exceptional route is not open in basic education. -/
theorem excecao_so_secundario (a ap rc : Bool) :
    fichaAAplicavel a false false ap rc = false := by cases a <;> rfl

/-- Source: DN 3/2026 [anexo] art. 84 n.º 4, n.º 5 (vigor 1900-01-01). "Leitura de enunciados" needs an RTP, or an
exceptional authorisation grounded on the class council minutes. -/
def leituraEnunciados (rtp excecaoAta autorizada : Bool) : Bool := rtp || (excecaoAta && autorizada)

/-! ## Art. 86 — missed 1st phase -/

/-- Source: DN 3/2026 [anexo] art. 86 n.º 3 (vigor 1900-01-01). Request deadline: five business days counted from the day
after the missed test; later requests are summarily rejected. -/
def limiteRequerimento (C : Cal) (prova : Nat) : Nat := addC C.biz prova 5

/-- Source: DN 3/2026 [anexo] art. 86 n.º 7 (vigor 1900-01-01). The director submits by the business day after the end of
the n.º 3 period. -/
def limiteSubmissao (C : Cal) (prova : Nat) : Nat := addC C.biz (limiteRequerimento C prova) 1

theorem submissao_seis_dias_uteis (C : Cal) (p : Nat) : limiteSubmissao C p = addC C.biz p 6 := by
  unfold limiteSubmissao limiteRequerimento; rw [← addC_add]

/-- Source: DN 3/2026 [anexo] art. 86 n.º 1, n.º 3 (vigor 1900-01-01). A missed 1st-phase test may be sat in the 2nd phase
only for a serious or non-imputable reason, a timely request and the JNE president's authorisation; an unjustified
absence bars it. -/
def segundaFaseAutorizada (C : Cal) (prova requerimento : Nat) (motivoJustificado autorizado : Bool) : Prop :=
  motivoJustificado = true ∧ prova < requerimento ∧ requerimento ≤ limiteRequerimento C prova ∧ autorizado = true

theorem falta_injustificada_impede (C : Cal) (p r : Nat) (a : Bool) :
    ¬ segundaFaseAutorizada C p r false a := by simp [segundaFaseAutorizada]

/-- Source: DN 3/2026 [anexo] art. 86 n.º 2 a)-b) (vigor 1900-01-01). Language exams with one component missed: option a)
keeps the 1st-phase component and sits the missing one; option b) sits both and drops the 1st-phase grade. Returns the
(written, oral) points used. -/
def componentesLinguas (opcaoA : Bool) (feita1Fase : Nat) (escritaFeita : Bool)
    (nova1 nova2 : Nat) : Nat × Nat :=
  if opcaoA then (if escritaFeita then (feita1Fase, nova1) else (nova1, feita1Fase))
  else (nova1, nova2)

/-- Source: DN 3/2026 [anexo] art. 86 n.º 9 c) (vigor 1900-01-01). Death of a direct relative up to 5 days before the
exam or on the day itself. -/
def falecimentoNoPrazo (falecimento exame : Nat) : Bool := falecimento ≤ exame && exame ≤ falecimento + 5

/-- Grounds of art. 86 n.º 9. -/
inductive MotivoEquiparacao where
  | doencaSubitaOuAcidente (comprovado : Bool)          -- a)
  | doencaInfetocontagiosa (certificada : Bool)         -- b)
  | falecimento (dia exame : Nat) (certidao : Bool)     -- c)
  | erasmusDuplaCertificacao                           -- d)

/-- Source: DN 3/2026 [anexo] art. 86 n.º 9 a)-d) (vigor 1900-01-01). Whether the 2nd-phase exam counts as a 1st-phase
national exam. -/
def equiparado : MotivoEquiparacao → Bool
  | .doencaSubitaOuAcidente c => c
  | .doencaInfetocontagiosa c => c
  | .falecimento d e c => c && falecimentoNoPrazo d e
  | .erasmusDuplaCertificacao => true

/-- Source: DN 3/2026 [anexo] art. 86 n.º 8, n.º 9 (vigor 1900-01-01). A 2nd-phase exam (or a 1st-phase component kept
under n.º 2) is usable in the 1st phase of the access contest only if made equivalent under n.º 9. -/
def usavelPrimeiraFaseAcesso (realizadaNaSegunda : Bool) (m : Option MotivoEquiparacao) : Bool :=
  !realizadaNaSegunda || (match m with | some x => equiparado x | none => false)

theorem falecimento_seis_dias_antes (e : Nat) : falecimentoNoPrazo e (e + 6) = false := by
  simp [falecimentoNoPrazo]

/-! ## Art. 95 — special season for athletes -/

/-- Source: DN 3/2026 [anexo] art. 95 n.º 1, n.º 2 (vigor 1900-01-01). Request by 29 May of the exam year, only if the
exam dates coincide with sporting competitions. -/
def requerimentoEpocaEspecial (ano : Nat) (pedido : Date) (coincide : Bool) : Bool :=
  coincide && pedido.y == ano && (pedido.m < 5 || (pedido.m == 5 && pedido.d ≤ 29))

/-- Source: DN 3/2026 [anexo] art. 95 n.º 4 (vigor 1900-01-01). Calendar published in the second half of July; exams in
August up to the third week (read: day 21). -/
def calendarioEpocaEspecial (divulgacao exame : Date) : Bool :=
  divulgacao.m == 7 && 16 ≤ divulgacao.d && exame.m == 8 && exame.d ≤ 21

/-- Source: DN 3/2026 [anexo] art. 95 n.º 7 (vigor 1900-01-01). Deposit of € 25, independent of the number of exams. -/
def depositoEpocaEspecial (_nProvas : Nat) : Cents := 2500

/-- Source: DN 3/2026 [anexo] art. 95 n.º 7 (vigor 1900-01-01). Confirmation on a business day before the 1st phase starts. -/
def confirmacaoTempestiva (C : Cal) (confirmacao inicio1 : Nat) : Prop :=
  C.biz confirmacao = true ∧ confirmacao < inicio1

/-- Source: DN 3/2026 [anexo] art. 95 n.º 7, n.º 12 (vigor 1900-01-01). Deposit returned after the exams, unless the student
missed any exam enrolled for the special season. -/
def depositoDevolvido (faltas : List Bool) : Bool := !faltas.any id

theorem deposito_epoca_especial_perdido (fs : List Bool) (h : true ∈ fs) :
    depositoDevolvido fs = false := by
  simp [depositoDevolvido]; exact h

theorem deposito_independente (m n : Nat) : depositoEpocaEspecial m = depositoEpocaEspecial n := rfl

/-- Source: DN 3/2026 [anexo] art. 95 n.º 11 (vigor 1900-01-01). Enrolment for students who sat exams in the 2nd phase as
1st phase: by the business day after the 2nd-phase lists are posted. -/
def inscricaoTempestiva (C : Cal) (afixacao inscricao : Nat) : Prop := inscricao ≤ addC C.biz afixacao 1

/-- Source: DN 3/2026 [anexo] art. 95 n.º 13, n.º 14 (vigor 1900-01-01). Late-selected athletes: reasoned request submitted
at least a week before the 2nd phase starts; sitting the exams needs the authorisation, the deposit and the confirmation. -/
def tardioAdmitido (submissao inicio2 : Nat) (autorizado depositou confirmou : Bool) : Prop :=
  submissao + 7 ≤ inicio2 ∧ autorizado = true ∧ depositou = true ∧ confirmou = true

end Law.Acts.DN_3_2026.P014
