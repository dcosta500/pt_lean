import Law.Common

/-!
# Lei 13/1991 (Estatuto Político-Administrativo da Região), batch 001

Articles formalized, all [corpo]: 10, 14, 20, 32, 35, 36, 41, 43, 44, 46, 51, 72. No article is triaged.

## Conventions
* Days are plain day numbers (`Nat`); "no prazo de n dias a contar de d" is read as ending on day `d + n`
  (the day of the event is not counted). Closed days are not modelled.
* Money in cents (`Cents`).
* Penalties are given as the maximum of the abstract penalty in months, so "superior a três anos" is `> 36`.
* Facts left to judgment (justification of an absence, whether a loan is "exclusivamente destinado" to
  investment) are `Bool` inputs.

## Readings
* 10 n.º 2: "ou fracção superior a 1750" is the remainder of the division by 3500; a remainder of exactly 1750
  does not give a deputy. A municipality with 1750 or fewer registered voters elects nobody (`assentos_zero_ate_1750`).
* 20 n.º 3 and 46 n.º 2: art. 46 n.º 2 excepts "crime punível com pena superior a três anos e em flagrante
  delito"; art. 20 n.º 3 excepts only "a pena referida no número anterior". Both are modelled as the penalty
  alone (`penaOnly`) and as penalty plus flagrante delito (`penaEFlagrante`); see `art20n3_leituras_diferem`.
* 32 n.º 3: the 15 days run from receipt, or, if the Minister asked the Tribunal Constitucional, from publication
  of its decision that does not find unconstitutionality.
* 35 n.º 4 and 36 n.º 1: "maioria" is more than half (absolute majority), of the members for committees and of
  the "número legal" for the plenary.
* 43 n.º 2: a motion may not be considered on a day earlier than presentation + 7.
* 44 n.º 1 d): "maioria absoluta dos deputados em efectividade de funções" is more than half of those in office.

## Findings
None. (`art20n3_leituras_diferem` records a difference of wording between arts. 20 n.º 3 and 46 n.º 2, not a defect.)

## Left out
Art. 35 n.ºs 1, 2, 5, 6 (plenary and committees, publicity, Diário das Sessões, minutes), art. 36 n.ºs 2 and 3
(urgency, Government members' right to speak): organisational, with no decidable condition; they are cited in no
definition. Arts. 14 n.º 1, 20 n.º 1 and 46 n.º 1 are encoded as simple predicates.
-/

namespace Law.Acts.Lei_13_1991.P001

/-! ## Art. 10 -/

/-- Source: Lei 13/1991 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Deputies elected by a municipality: one per 3500
registered voters, plus one for a remainder above 1750. -/
def assentos (eleitores : Nat) : Nat :=
  eleitores / 3500 + (if eleitores % 3500 > 1750 then 1 else 0)

/-- Source: Lei 13/1991 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Each municipality is one electoral circle, named
after it; the number of circles equals the number of municipalities. -/
def numCirculos (municipios : List String) : Nat := municipios.length

theorem assentos_eq (n : Nat) : assentos n = (n + 1749) / 3500 := by
  unfold assentos; split <;> omega

theorem assentos_mono {a b : Nat} (h : a ≤ b) : assentos a ≤ assentos b := by
  rw [assentos_eq, assentos_eq]; omega

theorem assentos_zero_ate_1750 (n : Nat) (h : n ≤ 1750) : assentos n = 0 := by
  rw [assentos_eq]; omega

/-- A single voter changes the result by at most one seat; the cliff is at remainder 1751. -/
theorem assentos_degrau (n : Nat) : assentos (n + 1) ≤ assentos n + 1 := by
  rw [assentos_eq, assentos_eq]; omega

example : assentos 1750 = 0 ∧ assentos 1751 = 1 ∧ assentos 5250 = 1 ∧ assentos 5251 = 2 := by decide

/-! ## Art. 14 -/

/-- Source: Lei 13/1991 [corpo] art. 14 n.º 1 (vigor 1900-01-01). A deputy's mandate lasts four years: the year in
which it ends. -/
def fimMandato (inicio : Law.Date) : Law.Date := { inicio with y := inicio.y + 4 }

/-- Source: Lei 13/1991 [corpo] art. 14 n.º 2 (vigor 1900-01-01). After dissolution, elections must be held within
90 days, for a new legislature. -/
def eleicoesAposDissolucaoValidas (dissolucao eleicao : Nat) (novaLegislatura : Bool) : Prop :=
  eleicao ≤ dissolucao + 90 ∧ novaLegislatura = true

/-! ## Art. 20 -/

/-- Source: Lei 13/1991 [corpo] art. 20 n.º 1 (vigor 1900-01-01). A deputy answers for no votes or opinions given in
the exercise of functions. -/
def respondePorVotosEOpinioes (noExercicioDeFuncoes : Bool) : Bool := !noExercicioDeFuncoes

/-- Source: Lei 13/1991 [corpo] art. 20 n.º 2 (vigor 1900-01-01). A deputy may be detained or arrested only with
authorisation of the Assembly, or for a crime punishable by more than three years and in flagrante delito. -/
def detencaoPermitida (autorizada : Bool) (penaMaxMeses : Nat) (flagrante : Bool) : Bool :=
  autorizada || (decide (36 < penaMaxMeses) && flagrante)

/-- The two readings of "a pena referida no número anterior" in art. 20 n.º 3 (and the wording of art. 46 n.º 2). -/
inductive LeituraExcepcao | penaOnly | penaEFlagrante
  deriving DecidableEq, Repr

/-- Whether the exception (no decision of the Assembly) applies. -/
def excepcaoSuspensao (l : LeituraExcepcao) (penaMaxMeses : Nat) (flagrante : Bool) : Bool :=
  match l with
  | .penaOnly => decide (36 < penaMaxMeses)
  | .penaEFlagrante => decide (36 < penaMaxMeses) && flagrante

/-- Source: Lei 13/1991 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Once a deputy is definitively accused, the
Assembly decides whether to suspend him for the proceedings, except for crimes with the penalty of n.º 2. -/
def assembleiaDecideSuspensao (l : LeituraExcepcao) (acusadoDefinitivamente : Bool) (penaMaxMeses : Nat)
    (flagrante : Bool) : Bool :=
  acusadoDefinitivamente && !excepcaoSuspensao l penaMaxMeses flagrante

/-- The readings differ exactly for a crime above three years without flagrante delito. -/
theorem art20n3_leituras_diferem (acus : Bool) (p : Nat) (f : Bool) :
    assembleiaDecideSuspensao .penaOnly acus p f ≠ assembleiaDecideSuspensao .penaEFlagrante acus p f ↔
      (acus = true ∧ 36 < p ∧ f = false) := by
  unfold assembleiaDecideSuspensao excepcaoSuspensao
  cases acus <;> cases f <;> simp

/-- Arrest without authorisation is only possible for crimes above three years. -/
theorem detencao_sem_autorizacao_exige_pena (p : Nat) (f : Bool)
    (h : detencaoPermitida false p f = true) : 36 < p := by
  unfold detencaoPermitida at h; simp at h; exact h.1

/-! ## Art. 32 -/

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The Minister may ask the Tribunal Constitucional
for preventive review within eight days of receipt. -/
def pedidoFiscalizacaoTempestivo (recepcao pedido : Nat) : Prop := pedido ≤ recepcao + 8

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The Tribunal Constitucional must rule within 25
days (of the request). -/
def decisaoTCTempestiva (pedido decisao : Nat) : Prop := decisao ≤ pedido + 25

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Last day for the Minister to sign or veto: 15
days from receipt or, after a decision of the Tribunal not finding unconstitutionality, from its publication. -/
def ultimoDiaAssinarOuVetar (recepcao : Nat) (publicacaoDecisaoTC : Option Nat) : Nat :=
  (publicacaoDecisaoTC.getD recepcao) + 15

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 4 (vigor 1900-01-01). A veto is confirmed by an absolute majority of
the members in office; then the Minister must sign within eight days of receipt (returns that last day). -/
def vetoConfirmado (votosConfirmacao membrosEmFuncoes : Nat) : Prop := 2 * votosConfirmacao > membrosEmFuncoes

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Last day to sign a decree whose veto was
confirmed. -/
def ultimoDiaAssinarAposConfirmacao (recepcao : Nat) : Nat := recepcao + 8

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Decrees of the Assembly go to the Minister to be
signed and published; the Minister's act is a signature or a veto. -/
inductive AtoMinistro | assina | vetoSolicitaNovaApreciacao
  deriving DecidableEq, Repr

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). The Minister's act (signature or veto) is timely
if on or before the last day. -/
def atoTempestivo (recepcao : Nat) (pub : Option Nat) (dia : Nat) (_ : AtoMinistro) : Prop :=
  dia ≤ ultimoDiaAssinarOuVetar recepcao pub

/-- Waiting for the Tribunal never shortens the time to sign or veto. -/
theorem prazo_nao_encurta_com_TC (r p : Nat) (h : r ≤ p) :
    ultimoDiaAssinarOuVetar r none ≤ ultimoDiaAssinarOuVetar r (some p) := by
  unfold ultimoDiaAssinarOuVetar; simp; omega

/-- A veto confirmed with exactly half of the members is not confirmed. -/
theorem veto_metade_nao_confirma (n : Nat) : ¬ vetoConfirmado n (2 * n) := by
  unfold vetoConfirmado; omega

/-! ## Arts. 35 and 36 -/

/-- Source: Lei 13/1991 [corpo] art. 35 n.º 4 (vigor 1900-01-01). A committee functions validly with a majority of
its members present. -/
def comissaoFunciona (presentes membros : Nat) : Prop := 2 * presentes > membros

/-- Source: Lei 13/1991 [corpo] art. 35 n.º 3 (vigor 1900-01-01). A committee in which every party with a seat is
represented may exercise the competence of art. 29 n.º 1 t). -/
def comissaoPodeExercerCompetenciaT (partidosComAssento partidosRepresentados : List String) : Prop :=
  ∀ p, p ∈ partidosComAssento → p ∈ partidosRepresentados

/-- Source: Lei 13/1991 [corpo] art. 36 n.º 1 (vigor 1900-01-01). The Assembly is constituted in plenary when a
majority of its legal number of members is present. -/
def plenarioConstituido (presentes numeroLegal : Nat) : Prop := 2 * presentes > numeroLegal

theorem plenario_metade_nao_basta (n : Nat) : ¬ plenarioConstituido n (2 * n) := by
  unfold plenarioConstituido; omega

/-! ## Art. 41 -/

/-- Source: Lei 13/1991 [corpo] art. 41 n.º 1 (vigor 1900-01-01). The Government's Programme is presented, as a
motion of confidence, within 30 days of the President's taking office. -/
def programaApresentadoAtempo (posse apresentacao : Nat) (moçaoDeConfianca : Bool) : Prop :=
  apresentacao ≤ posse + 30 ∧ moçaoDeConfianca = true

/-- Source: Lei 13/1991 [corpo] art. 41 n.º 2 (vigor 1900-01-01). If the plenary is not in operation, the President
must convene it for the Programme. -/
def presidenteDeveConvocar (plenarioEmFuncionamento : Bool) : Bool := !plenarioEmFuncionamento

/-! ## Art. 43 -/

/-- Source: Lei 13/1991 [corpo] art. 43 n.º 2 (vigor 1900-01-01). A motion of censure may not be considered before
seven days have elapsed since its presentation. -/
def mocaoCensuraApreciavel (apresentacao dia : Nat) : Prop := apresentacao + 7 ≤ dia

/-- Source: Lei 13/1991 [corpo] art. 43 n.º 3 (vigor 1900-01-01). After a motion of censure is rejected, its
signatories may not present another in the same legislative session. -/
def subscritoresPodemApresentar (mocaoAnteriorRejeitadaNaSessaoPorEles : Bool) : Bool :=
  !mocaoAnteriorRejeitadaNaSessaoPorEles

/-! ## Art. 44 -/

/-- Source: Lei 13/1991 [corpo] art. 44 n.º 1 (vigor 1900-01-01). Events that bring about the Government's
dismissal: new legislature, the President's request to resign, his death or lasting physical impossibility, and a
censure motion approved by an absolute majority of deputies in office. -/
structure FactosDemissao where
  novaLegislatura : Bool
  pedidoExoneracao : Bool
  mortePresidente : Bool
  impossibilidadeDuradoura : Bool
  votosCensura : Nat
  deputadosEmFuncoes : Nat

/-- Source: Lei 13/1991 [corpo] art. 44 n.º 1 (vigor 1900-01-01). The Government is dismissed iff one of the facts
occurs. -/
def governoDemitido (f : FactosDemissao) : Prop :=
  f.novaLegislatura = true ∨ f.pedidoExoneracao = true ∨ f.mortePresidente = true ∨
  f.impossibilidadeDuradoura = true ∨ 2 * f.votosCensura > f.deputadosEmFuncoes

/-- Source: Lei 13/1991 [corpo] art. 44 n.º 2 (vigor 1900-01-01). A dismissed Government's members stay in office
until the new Government takes office. -/
def membroEmFuncoes (demitido : Prop) (novoGovernoEmPosse : Bool) : Prop :=
  demitido → novoGovernoEmPosse = false

theorem censura_metade_nao_demite (n : Nat) :
    ¬ governoDemitido ⟨false, false, false, false, n, 2 * n⟩ := by
  simp [governoDemitido]

/-! ## Art. 46 -/

/-- Source: Lei 13/1991 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Once a member of the Government is definitively
accused, the Assembly decides on suspension, except for a crime above three years in flagrante delito. -/
def assembleiaDecideSuspensaoMembroGoverno (acusadoDefinitivamente : Bool) (penaMaxMeses : Nat)
    (flagrante : Bool) : Bool :=
  acusadoDefinitivamente && !(decide (36 < penaMaxMeses) && flagrante)

/-- Source: Lei 13/1991 [corpo] art. 46 n.º 3 (vigor 1900-01-01). A member's absence from official acts or diligences unrelated to his functions, caused by those functions, is always a justified ground for postponement, without cost. -/
def adiamentoJustificado (faltaPorCausaDasFuncoes : Bool) : Bool := faltaPorCausaDasFuncoes

/-- Source: Lei 13/1991 [corpo] art. 46 n.º 1 (vigor 1900-01-01). Members of the Government are civilly and
criminally liable for the acts they perform or legalise (no exemption). -/
def membroResponsavel (praticouOuLegalizou : Bool) : Bool := praticouOuLegalizou

/-! ## Art. 51 -/

/-- Source: Lei 13/1991 [corpo] art. 51 n.º 2 (vigor 1900-01-01). Last day for the Minister to sign a regional
Government decree or refuse in writing: 20 days from receipt. -/
def ultimoDiaAssinarOuRecusarDecretoGoverno (recepcao : Nat) : Nat := recepcao + 20

/-- Source: Lei 13/1991 [corpo] art. 51 n.º 2 (vigor 1900-01-01). A refusal is valid only if timely and
communicated in writing to the Regional Government. -/
def recusaValida (recepcao dia : Nat) (porEscrito : Bool) : Prop :=
  dia ≤ ultimoDiaAssinarOuRecusarDecretoGoverno recepcao ∧ porEscrito = true

/-! ## Art. 72 -/

/-- Source: Lei 13/1991 [corpo] art. 72 n.º 1 (vigor 1900-01-01). Interest-free advance from the Banco de Portugal
for cash difficulties: at most 10% of current revenue collected in the penultimate year (integer division,
rounding down). -/
def limiteAdiantamento (receitasCorrentesPenultimoAno : Cents) : Cents :=
  receitasCorrentesPenultimoAno * 10 / 100

/-- Source: Lei 13/1991 [corpo] art. 72 n.º 1 (vigor 1900-01-01). An advance is within the statute if it is within
the limit and bears no interest. -/
def adiantamentoAdmissivel (montante receitas : Cents) (semJuros : Bool) : Prop :=
  montante ≤ limiteAdiantamento receitas ∧ semJuros = true

theorem limite_mono {a b : Int} (h : a ≤ b) : limiteAdiantamento a ≤ limiteAdiantamento b := by
  unfold limiteAdiantamento
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_right h (by decide))

/-- Kind of borrowing by the Region. -/
inductive Emprestimo | interno | externo
  deriving DecidableEq, Repr

/-- Source: Lei 13/1991 [corpo] art. 72 n.º 2 (vigor 1900-01-01). Medium and long term loans, internal or external,
are allowed only if exclusively meant to finance investment. -/
def emprestimoMLPermitido (medioLongoPrazo exclusivamenteInvestimento : Bool) : Bool :=
  !medioLongoPrazo || exclusivamenteInvestimento

/-- Source: Lei 13/1991 [corpo] art. 72 n.º 3 (vigor 1900-01-01). External loans need prior authorisation of the
Assembleia da República. -/
def emprestimoAutorizado (e : Emprestimo) (autorizacaoPreviaAR : Bool) : Bool :=
  match e with
  | .interno => true
  | .externo => autorizacaoPreviaAR

/-- An external medium/long-term loan needs both investment purpose and prior authorisation. -/
theorem externo_exige_ambos (inv aut : Bool)
    (h : emprestimoMLPermitido true inv = true ∧ emprestimoAutorizado .externo aut = true) :
    inv = true ∧ aut = true := by
  simpa [emprestimoMLPermitido, emprestimoAutorizado] using h

end Law.Acts.Lei_13_1991.P001
