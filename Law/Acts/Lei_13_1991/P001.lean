import Law.Common
import Law.Prazos.Counting

/-!
# Lei 13/1991 (Estatuto Político-Administrativo da Região Autónoma da Madeira), batch 001

## Validity
This module formalizes the text of 1991, which is no longer the text in force. Lei 130/1999,
published on 1999-08-21, amended the Statute, and by its art. 72 n.º 2 «O Estatuto, no seu novo
texto, é publicado em anexo à presente lei.» The DB still prints the 1991 text under Lei 13/1991,
with no note. The new text is formalized in `Law/Acts/Lei_130_1999` (P001 and P002), except for
anexo arts. 65, 113 and 115. What changed (new article in brackets):
* 10 n.º 2 [anexo 15 n.º 2, text of 2000-06-26]: no circle elects fewer than two deputies. Later, LO
  1/2006 arts. 11 and 12 set 47 deputies and a single circle.
* 14 n.º 2 [147 n.º 2]: the elections are held within 60 days, not 90.
* 20 n.ºs 2 and 3 [23 n.ºs 3 and 4]: the crime must be intentional («crime doloso»), and for that
  crime the suspension «é obrigatória», instead of being left out of the decision of the Assembly.
* 32 n.º 2 [99]: the 25 days of the Tribunal Constitucional are gone; 99 n.º 3 says that a decree
  found unconstitutional is vetoed and returned.
* 35 n.º 3 [50 n.º 9]: the competence goes to the «comissão especializada competente em função da
  matéria».
* 36 n.º 1 [52]: «a maioria dos seus membros», without the "número legal".
* 46 n.º 2 [64 n.º 4]: the exception is the crime punishable with «a pena referida nos números
  anteriores».
* 72 n.º 1 [151]: adds «nos termos e prazos decorrentes do Tratado da União Europeia».
* 72 n.ºs 2 and 3 [113 to 115]: long-term loans may also «substituir e amortizar empréstimos
  anteriormente contraídos»; the limit of purpose covered loans «a médio e longo prazo» and 113
  n.º 2 covers only those «a longo prazo»; short-term loans are allowed for cash difficulties;
  above one year, the Assembleia Legislativa Regional authorizes. The prior authorisation of the
  Assembleia da República for external loans (n.º 3, `emprestimoAutorizado`) is no longer written:
  113 n.º 3 says only «é feita nos termos deste Estatuto e da lei».
* Same rule: 10 n.º 1 [15 n.º 1], 14 n.º 1 [21 n.º 1], 20 n.º 1 [23 n.º 1], 32 n.ºs 3 and 4 [84
  n.ºs 1 and 2], 35 n.º 4 [50 n.º 4], 41 [59], 43 [61], 44 [62], 46 n.ºs 1 and 3 [64 n.º 1 and 65
  n.º 2] and 51 n.º 2 [84 n.º 3].

## Articles formalized
All [corpo]: 10, 14, 20, 32, 35, 36, 41, 43, 44, 46, 51, 72. No article is triaged.

## Conventions
* Days are plain day numbers (`Nat`) and run consecutively: the Statute sets no counting rule, so
  Código Civil arts. 279 and 296 apply. The working days of the CPA are for the administrative
  procedure, and these are acts of political bodies and of a court. "No prazo de n dias a contar de
  d" ends on day `d + n` (279 b): the day of the event is not counted). An act that presupposes the
  event cannot come before it, also where the text does not name the starting day (14 n.º 2 and the
  25 days of 32 n.º 2).
* By Código Civil art. 279 d), "em caso de dúvida", eight and fifteen days are one and two weeks.
  Both counts are written (`LeituraDias`), for 32 n.ºs 2, 3 and 4. An end on a Sunday or holiday
  (279 e)) is not modelled.
* 32 n.º 2: the request to the Tribunal Constitucional has special rules in Lei 28/1982 art. 56
  (text of 1998-02-27). By n.º 1 the periods «são contínuos». By n.º 2 an end on a day on which
  the Tribunal is closed passes to the first working day. N.º 4 adds «aos mesmos prazos» two days,
  in the preventive review, for a body «fora do continente da República»; whether that reaches
  this request depends on the reading (`dilacaoLiteral` and `dilacaoAll` in
  `Law/CRP/LeiTribunalConstitucional.lean`). `pedidoFiscalizacaoTempestivo` has neither the
  transfer nor the two days, and `decisaoTCTempestiva` has no transfer either. The article does
  not say whether eight days are a week.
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
* 32 n.º 3: the 15 days run from receipt or, if the Minister asked the Tribunal Constitucional, from
  publication of its decision that does not find unconstitutionality. No period runs while the
  request is pending, nor after a decision that finds unconstitutionality, on which these articles
  say nothing more (`FiscalizacaoPreventiva`).
* 35 n.º 4 and 36 n.º 1: "maioria" is more than half (absolute majority), of the members for committees and of
  the "número legal" for the plenary.
* 43 n.º 2: "decorridos sete dias" is seven whole days. The day of the presentation is not counted,
  so they are over at the end of day presentation + 7, and the motion may be considered from the
  next day on.
* 44 n.º 1 d): "maioria absoluta dos deputados em efectividade de funções" is more than half of those in office.

## Findings
None. (`art20n3_leituras_diferem` records a difference of wording between arts. 20 n.º 3 and 46 n.º 2, not a defect.)

## Left out
Art. 43 n.º 1 (motions are moved by the parliamentary groups), art. 51 n.º 1 (decrees are sent to
the Minister) and the end of art. 51 n.º 2 (the Government «poderá converter o decreto em
proposta»).
Art. 35 n.ºs 1, 2, 5, 6 (plenary and committees, publicity, Diário das Sessões, minutes), art. 36 n.ºs 2 and 3
(urgency, Government members' right to speak): organisational, with no decidable condition; they are cited in no
definition. Arts. 14 n.º 1, 20 n.º 1 and 46 n.º 1 are encoded as simple predicates.
-/

namespace Law.Acts.Lei_13_1991.P001

open Law.Prazos (addMonths ccEff)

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

/-- Source: Lei 13/1991 [corpo] art. 14 n.º 1 (vigor 1900-01-01). A deputy's mandate lasts four
years: its last day (Código Civil art. 279 c): the last day of the month if there is no such day).
-/
def fimMandato (inicio : Law.Date) : Law.Date := addMonths inicio 48

example : fimMandato ⟨2096, 2, 29⟩ = ⟨2100, 2, 28⟩ := by decide

/-- Source: Lei 13/1991 [corpo] art. 14 n.º 2 (vigor 1900-01-01). After dissolution, elections must
be held within 90 days, for a new legislature. -/
def eleicoesAposDissolucaoValidas (dissolucao eleicao : Nat) (novaLegislatura : Bool) : Prop :=
  dissolucao ≤ eleicao ∧ eleicao ≤ dissolucao + 90 ∧ novaLegislatura = true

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

/-- How "oito dias" and "15 dias" are counted: to the letter, or as one and two weeks. -/
inductive LeituraDias | aLetra | semanas
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 279 d) (vigor 1900-01-01), for `.semanas`. Length in days of
a period that the law sets as `dias`. -/
def duracaoPrazo : LeituraDias → Nat → Nat
  | .aLetra, dias => dias
  | .semanas, dias => ccEff dias

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The Minister may ask the Tribunal
Constitucional for preventive review within eight days of receipt. -/
def pedidoFiscalizacaoTempestivo (l : LeituraDias) (recepcao pedido : Nat) : Prop :=
  recepcao ≤ pedido ∧ pedido ≤ recepcao + duracaoPrazo l 8

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The Tribunal Constitucional must
rule within 25 days (of the request). -/
def decisaoTCTempestiva (pedido decisao : Nat) : Prop :=
  pedido ≤ decisao ∧ decisao ≤ pedido + 25

/-- State of the preventive review of a decree on the day considered. `semInconstitucionalidade`
carries the day on which the decision was published. All but `semPedido` suppose a request in time
(`pedidoFiscalizacaoTempestivo`); a late one counts as `semPedido`. -/
inductive FiscalizacaoPreventiva
  | semPedido
  | pendente
  | semInconstitucionalidade (publicacao : Nat)
  | comInconstitucionalidade
  deriving DecidableEq, Repr

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). The day from which the 15 days to
sign or veto are counted; `none` if no period is running. -/
def inicioPrazoAssinarOuVetar (recepcao : Nat) : FiscalizacaoPreventiva → Option Nat
  | .semPedido => some recepcao
  | .semInconstitucionalidade publicacao => some publicacao
  | .pendente | .comInconstitucionalidade => none

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Last day for the Minister to sign
or veto, if a period is running. -/
def ultimoDiaAssinarOuVetar (l : LeituraDias) (recepcao : Nat) (f : FiscalizacaoPreventiva) :
    Option Nat :=
  (inicioPrazoAssinarOuVetar recepcao f).map (· + duracaoPrazo l 15)

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). The Minister has let the 15 days
go by. -/
def prazoMinistroExcedido (l : LeituraDias) (recepcao : Nat) (f : FiscalizacaoPreventiva)
    (dia : Nat) : Prop :=
  ∃ ultimo, ultimoDiaAssinarOuVetar l recepcao f = some ultimo ∧ ultimo < dia

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 4 (vigor 1900-01-01). A veto is confirmed by an absolute
majority of the members in office («confirmar o voto», read as "o veto"). -/
def vetoConfirmado (votosConfirmacao membrosEmFuncoes : Nat) : Prop :=
  2 * votosConfirmacao > membrosEmFuncoes

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Last day to sign a decree whose
veto was confirmed: eight days from its receipt. -/
def ultimoDiaAssinarAposConfirmacao (l : LeituraDias) (recepcao : Nat) : Nat :=
  recepcao + duracaoPrazo l 8

/-- Source: Lei 13/1991 [corpo] art. 32 n.ºs 1 e 3 (vigor 1900-01-01). The Minister signs the decree
or vetoes it, asking for a new appreciation «em mensagem fundamentada». -/
inductive AtoMinistro
  | assina
  | vetoSolicitaNovaApreciacao (mensagemFundamentada : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). The day is within a running period
of 15 days. While no period runs, no day is. -/
def atoTempestivo (l : LeituraDias) (recepcao : Nat) (f : FiscalizacaoPreventiva) (dia : Nat) :
    Prop :=
  ∃ inicio, inicioPrazoAssinarOuVetar recepcao f = some inicio ∧
    recepcao ≤ inicio ∧ inicio ≤ dia ∧ dia ≤ inicio + duracaoPrazo l 15

/-- Source: Lei 13/1991 [corpo] art. 32 n.º 3 (vigor 1900-01-01). The Minister's act is in time and,
if it is a veto, has a reasoned message. It says only whether the act is one of n.º 3: after a
decision that finds unconstitutionality it is false for every act, which does not exclude the veto
that the new text requires then (Lei 130/1999 [anexo] art. 99 n.º 3). -/
def atoMinistroValido (l : LeituraDias) (recepcao : Nat) (f : FiscalizacaoPreventiva) (dia : Nat)
    (ato : AtoMinistro) : Prop :=
  atoTempestivo l recepcao f dia ∧ ato ≠ .vetoSolicitaNovaApreciacao false

/-- Counting in weeks never gives more days. -/
theorem semanas_le_aLetra (dias : Nat) :
    duracaoPrazo .semanas dias ≤ duracaoPrazo .aLetra dias := by
  unfold duracaoPrazo ccEff
  dsimp only
  split
  · omega
  · split <;> omega

/-- The two counts differ: a request on the eighth day is in time to the letter, and late if the
eight days are one week. -/
theorem leituras_diferem_no_oitavo_dia (r : Nat) :
    pedidoFiscalizacaoTempestivo .aLetra r (r + 8) ∧
      ¬ pedidoFiscalizacaoTempestivo .semanas r (r + 8) := by
  simp [pedidoFiscalizacaoTempestivo, duracaoPrazo, ccEff]

/-- Waiting for the Tribunal never shortens the time to sign or veto. -/
theorem prazo_nao_encurta_com_TC (l : LeituraDias) (r p a b : Nat) (h : r ≤ p)
    (ha : ultimoDiaAssinarOuVetar l r .semPedido = some a)
    (hb : ultimoDiaAssinarOuVetar l r (.semInconstitucionalidade p) = some b) : a ≤ b := by
  simp only [ultimoDiaAssinarOuVetar, inicioPrazoAssinarOuVetar, Option.map_some,
    Option.some.injEq] at ha hb
  omega

/-- While the Tribunal has not decided on a request made in time, the Minister is never late. -/
theorem pendente_nunca_excedido (l : LeituraDias) (r dia : Nat) :
    ¬ prazoMinistroExcedido l r .pendente dia := by
  simp [prazoMinistroExcedido, ultimoDiaAssinarOuVetar, inicioPrazoAssinarOuVetar]

/-- Without a request, the 15 days from receipt are over on the 16th day. -/
theorem sem_pedido_excedido_ao_16_dia (r : Nat) :
    prazoMinistroExcedido .aLetra r .semPedido (r + 16) := by
  simp [prazoMinistroExcedido, ultimoDiaAssinarOuVetar, inicioPrazoAssinarOuVetar, duracaoPrazo]

/-- A veto without a reasoned message is not valid on any day. -/
theorem veto_sem_mensagem_invalido (l : LeituraDias) (r dia : Nat) (f : FiscalizacaoPreventiva) :
    ¬ atoMinistroValido l r f dia (.vetoSolicitaNovaApreciacao false) := by
  simp [atoMinistroValido]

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
def programaApresentadoAtempo (posse apresentacao : Nat) (mocaoDeConfianca : Bool) : Prop :=
  posse ≤ apresentacao ∧ apresentacao ≤ posse + 30 ∧ mocaoDeConfianca = true

/-- Source: Lei 13/1991 [corpo] art. 41 n.º 2 (vigor 1900-01-01). If the plenary is not in operation, the President
must convene it for the Programme. -/
def presidenteDeveConvocar (plenarioEmFuncionamento : Bool) : Bool := !plenarioEmFuncionamento

/-! ## Art. 43 -/

/-- Source: Lei 13/1991 [corpo] art. 43 n.º 2 (vigor 1900-01-01). A motion of censure may not be
considered before seven days have elapsed since its presentation. -/
def mocaoCensuraApreciavel (apresentacao dia : Nat) : Prop := apresentacao + 7 < dia

/-- The first day on which the motion may be considered is the eighth after its presentation. -/
theorem mocao_apreciavel_do_oitavo_dia (apresentacao dia : Nat) :
    mocaoCensuraApreciavel apresentacao dia ↔ apresentacao + 8 ≤ dia := by
  unfold mocaoCensuraApreciavel
  omega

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
  recepcao ≤ dia ∧ dia ≤ ultimoDiaAssinarOuRecusarDecretoGoverno recepcao ∧ porEscrito = true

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

/-- Source: Lei 13/1991 [corpo] art. 72 n.º 2 (vigor 1900-01-01). Medium and long term loans,
internal or external, are allowed only if exclusively meant to finance investment. The number says
nothing of short-term loans: `true` there means only that this condition does not apply to them, not
that they are authorized. -/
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
