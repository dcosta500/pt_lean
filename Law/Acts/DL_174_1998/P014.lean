import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# Estatuto da Ordem dos Economistas (DL 174/1998, anexo): elections, internal referendum, discipline

## Articles formalized
78 (comissão de fiscalização eleitoral), 79 (suprimento de irregularidades), 82 (boletins de voto),
85 (mesas de voto), 87 (reclamações e recursos), 90 (referendo interno: organização), 91 (efeito do referendo),
102 (prescrição do procedimento disciplinar), 103 (penas), 108 (defesa), 109 (alegações), 110 (julgamento),
115 (revisão).

## Modelling choices and readings
* Days are day numbers. A period of `n` days after day `d` ends on day `d + n`. Periods in "dias úteis" use
  `Law.Prazos.addC biz`, with the business-day calendar `biz` as a parameter. "Vinte e quatro horas" and
  "quarenta e oito horas" are 1 and 2 days. Art. 108 and 109 say "20 dias" without more; they are counted here as
  consecutive days (the general rules on counting procedural periods are not applied).
* 78 n.º 1: the start "vinte e quatro horas após a apresentação das candidaturas" is counted in hours from the
  presentation, given as an hour number; when lists are presented at different times the text does not say which
  presentation counts, so the presentation hour is an input.
* 82 n.º 2: "até 10 dias úteis antes" counts back from the election: at least 10 business days from
  the day of the sending, which counts, to the eve of the election, i.e. `addC biz (envio - 1) 10 <
  eleicao`.
* 85 n.º 3: "até cinco dias da data da assembleia eleitoral" is read as constitution on day `eleicao - 5` or earlier.
* 87 n.º 4: "nos oito dias seguintes" is read as counted from the filing of the appeal. The text gives the conselho
  geral no time limit to decide.
* 90 n.º 4: the 3% is of the effective members; only subscribers in full enjoyment of their rights count. The
  subscribers count is that input. The other amendment conditions of n.º 3 are Bool inputs.
* 91: the approval rule for questions other than dissolution is not in the article; only the binding effect (n.º 1)
  and the dissolution majority (n.º 2) are encoded. `dissolucao_implica_vinculativo` shows that a dissolution approved
  under n.º 2 always meets the turnout of n.º 1.
* 102: periods in years end on the corresponding day (Código Civil art. 279 c), `Law.Civil.GeralObrigacoes.addYears`);
  the procedure is prescribed on the day after that end. For office holders (n.º 2) the period runs from the cessation of
  functions; while they are in office it does not run. n.º 3 lengthens the period to the criminal one when that is
  longer, counted from the same start. n.º 2 is read literally for every holder, whether or not the infraction
  concerns the office.
* 103: penalties a) to c) have no condition in this article; d), e), f) carry the conditions of n.ºs 2 to 4, read as
  necessary conditions. Durations are in months: d) 1–6, e) 6–24, f) 24–120. The amount of the multa is not in
  the article.
* 103/110: the frames overlap at the ends (6 months is in d) and e); 24 months is in e) and f)), so a suspension of
  6 months can be imposed on the conditions of d), and one of 2 years without the two-thirds vote that 110 n.º 2
  requires for f) (`seis_meses_em_d_e_e`, `dois_anos_sem_dois_tercos`). This follows from the wording "até 6 meses",
  "de 6 meses a 2 anos", "de 2 a 10 anos"; noted, not reported as a finding.
* 110 n.º 2: "dois terços dos votos de todos os membros" is `3 * favor ≥ 2 * membros`; for the other penalties the
  majority is not in this article and is an input.
* 115 n.º 2: absolute majority of the members of the organ, `2 * favor > membros`.

## Findings
None.

## Left out
78 n.º 3, 82 n.º 1, 85 n.º 1 (other places), 90 n.ºs 1–2, 91 n.º 3, 108 n.ºs 2–4, 110 n.ºs 1 and 3: competence and
procedure with no decidable condition. The duties cited in 103 n.º 2 (arts. 93, 94, 98) are an input.
-/

namespace Law.Acts.DL_174_1998.P014

open Law

/-! ## Art. 78 — comissão de fiscalização eleitoral -/

/-- Source: DL 174/1998 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Members of the electoral supervision committee:
the chair of the general meeting plus three representatives per competing list. -/
def comissaoMembros (listas : Nat) : Nat := 1 + 3 * listas

/-- Source: DL 174/1998 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Hour at which the committee starts: 24 hours after
the presentation of the candidacies. -/
def comissaoInicioHora (apresentacaoHora : Nat) : Nat := apresentacaoHora + 24

/-- Source: DL 174/1998 [anexo] art. 78 n.º 2 (vigor 1900-01-01). A list's representatives are validly indicated only
together with the presentation of its candidacy. -/
def representantesRegulares (indicadosComCandidatura : Bool) : Bool := indicadosComCandidatura

/-- The chair alone never outweighs the representatives of a single list. -/
theorem presidente_minoritario (listas : Nat) (h : 1 ≤ listas) : 1 < 3 * listas := by omega

/-! ## Art. 79 — suprimento de irregularidades -/

/-- Source: DL 174/1998 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Last day for the electoral board to check the
candidacies: five days after the close of the period for lodging lists. -/
def verificacaoLimite (encerramento : Nat) : Nat := encerramento + 5

/-- Source: DL 174/1998 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Last day for the first subscriber to cure the
irregularities: three business days after the documents are returned. -/
def saneamentoLimite (biz : Nat → Bool) (devolucao : Nat) : Nat := Law.Prazos.addC biz devolucao 3

/-- Outcome of a candidacy found irregular. -/
inductive Desfecho79 | admitida | rejeitada
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 79 n.ºs 2-3 (vigor 1900-01-01). A candidacy returned for cure is admitted if it is
regularized within the three business days; otherwise it is rejected. -/
def desfecho79 (biz : Nat → Bool) (devolucao : Nat) (regularizada : Option Nat) : Desfecho79 :=
  match regularizada with
  | some d => if d ≤ saneamentoLimite biz devolucao then .admitida else .rejeitada
  | none => .rejeitada

/-- Source: DL 174/1998 [anexo] art. 79 n.º 3 (vigor 1900-01-01). Last day for the rejection: within the 24 hours
after the end of the cure period. -/
def rejeicaoLimite (biz : Nat → Bool) (devolucao : Nat) : Nat := saneamentoLimite biz devolucao + 1

/-- A cure after the deadline is rejected, whatever the calendar. -/
theorem saneamento_tardio_rejeitado (biz : Nat → Bool) (dev d : Nat) (h : saneamentoLimite biz dev < d) :
    desfecho79 biz dev (some d) = .rejeitada := by
  simp [desfecho79]; omega

/-! ## Art. 82 — boletins de voto -/

/-- Ballots and lists are sent in time if there are at least 10 business days from the day of the
sending, which counts, to the eve of the election («até 10 dias úteis antes da data marcada para o
acto eleitoral»), and they are available at the polling place.

Source: DL 174/1998 [anexo] art. 82 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def boletinsRegulares (biz : Nat → Bool) (envio eleicao : Nat) (disponiveisNoLocal : Bool) : Bool :=
  decide (Law.Prazos.addC biz (envio - 1) 10 < eleicao) && disponiveisNoLocal

/-- For an election on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let eleicao := Date.toDays ⟨2026, 3, 27⟩
    boletinsRegulares Law.Prazos.pt.biz (Date.toDays ⟨2026, 3, 15⟩) eleicao true = false ∧
    boletinsRegulares Law.Prazos.pt.biz (Date.toDays ⟨2026, 3, 13⟩) eleicao true = true := by
  decide +kernel

/-- Sending earlier never makes the ballots late. -/
theorem boletins_envio_antecipado (biz : Nat → Bool) {e1 e2 : Nat} (h : e1 ≤ e2) (el : Nat) (disp : Bool)
    (h2 : boletinsRegulares biz e2 el disp = true) : boletinsRegulares biz e1 el disp = true := by
  have := Law.Prazos.addC_mono_s biz (Nat.sub_le_sub_right h 1) 10
  cases disp <;> simp [boletinsRegulares] at * ; omega

/-! ## Art. 85 — mesas de voto -/

/-- Source: DL 174/1998 [anexo] art. 85 n.º 1 (vigor 1900-01-01). Minimum number of polling stations: the national
seat and every regional seat (others are left to the electoral board). -/
def mesasMinimas (sedesRegionais : Nat) : Nat := 1 + sedesRegionais

/-- Source: DL 174/1998 [anexo] art. 85 n.ºs 2-3 (vigor 1900-01-01). A polling station is properly constituted if
it is constituted by five days before the election, it is chaired by a representative designated by the electoral
board, and each list has accredited one representative. -/
def mesaRegular (constituicao eleicao : Nat) (presididaPorRepresentanteDaMesaEleitoral : Bool)
    (listas credenciados : Nat) : Bool :=
  decide (constituicao + 5 ≤ eleicao) && presididaPorRepresentanteDaMesaEleitoral && decide (credenciados = listas)

/-- Source: DL 174/1998 [anexo] art. 85 n.ºs 2-3 (vigor 1900-01-01). Members of a full polling station: the chair
designated by the electoral board plus one representative per list. -/
def mesaMembros (listas : Nat) : Nat := 1 + listas

/-! ## Art. 87 — reclamações e recursos -/

/-- Source: DL 174/1998 [anexo] art. 87 n.º 1 (vigor 1900-01-01). A complaint is in time if lodged with the electoral
board within three days after the close of the poll. -/
def reclamacaoTempestiva (encerramento apresentacao : Nat) : Bool :=
  decide (encerramento ≤ apresentacao) && decide (apresentacao ≤ encerramento + 3)

/-- Source: DL 174/1998 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Last day for the board's decision: 48 hours after
the complaint. -/
def decisaoReclamacaoLimite (apresentacao : Nat) : Nat := apresentacao + 2

/-- Source: DL 174/1998 [anexo] art. 87 n.º 3 (vigor 1900-01-01). Last day of the appeal to the conselho geral: eight
business days from the day the appellant learned of the decision. -/
def recursoLimite (biz : Nat → Bool) (conhecimento : Nat) : Nat := Law.Prazos.addC biz conhecimento 8

/-- Source: DL 174/1998 [anexo] art. 87 n.º 4 (vigor 1900-01-01). Last day for convening the conselho geral: within the
eight days following the appeal. -/
def convocacaoLimite (recurso : Nat) : Nat := recurso + 8

/-- With the decision notified on the day it is due, the conselho geral must be convened within
`3 + 2 + 8 business days + 8` days of the close of the poll at the latest. -/
theorem cadeia87 (biz : Nat → Bool) (enc rec dec rcs : Nat)
    (h1 : reclamacaoTempestiva enc rec = true) (h2 : dec ≤ decisaoReclamacaoLimite rec)
    (h3 : rcs ≤ recursoLimite biz dec) :
    convocacaoLimite rcs ≤ convocacaoLimite (recursoLimite biz (enc + 5)) := by
  have := Law.Prazos.addC_mono_s biz (show dec ≤ enc + 5 by
    simp [reclamacaoTempestiva, decisaoReclamacaoLimite] at *; omega) 8
  simp [convocacaoLimite, recursoLimite] at *; omega

/-! ## Art. 90 — organização do referendo interno -/

/-- Source: DL 174/1998 [anexo] art. 90 n.º 4 (vigor 1900-01-01). A referendum proposal subscribed by at least 3% of
the effective members (subscribers in full enjoyment of their rights) cannot be amended. -/
def propostaProtegida (subscritoresNoPlenoGozo membrosEfectivos : Nat) : Bool :=
  decide (3 * membrosEfectivos ≤ 100 * subscritoresNoPlenoGozo)

/-- Source: DL 174/1998 [anexo] art. 90 n.ºs 3-4 (vigor 1900-01-01). An amendment proposal is admissible if it is in
writing, lodged with the direcção during the clarification and debate period, its subscribers are identified (full name,
signature, cédula number and residence), and the question is not protected by n.º 4. -/
def alteracaoAdmissivel (escrita duranteDebate dirigidaADireccao subscritoresIdentificados : Bool)
    (subscritoresNoPlenoGozo membrosEfectivos : Nat) : Bool :=
  escrita && duranteDebate && dirigidaADireccao && subscritoresIdentificados &&
    !propostaProtegida subscritoresNoPlenoGozo membrosEfectivos

/-- More subscribers never remove the protection. -/
theorem protecao_monotona {s1 s2 : Nat} (h : s1 ≤ s2) (m : Nat) (hp : propostaProtegida s1 m = true) :
    propostaProtegida s2 m = true := by
  simp [propostaProtegida] at *; omega

/-! ## Art. 91 — efeito do referendo interno -/

/-- Source: DL 174/1998 [anexo] art. 91 n.º 1 (vigor 1900-01-01). The referendum binds only if the voters exceed half
the effective members on the electoral rolls. -/
def referendoVinculativo (votantes inscritos : Nat) : Bool := decide (inscritos < 2 * votantes)

/-- Source: DL 174/1998 [anexo] art. 91 n.º 2 (vigor 1900-01-01). A proposal on the dissolution of the Order is
approved only with the express vote of two thirds of the effective members on the rolls. -/
def dissolucaoAprovada (votosFavor inscritos : Nat) : Bool := decide (2 * inscritos ≤ 3 * votosFavor)

/-- Any approval of dissolution under n.º 2 meets the turnout of n.º 1 (with at least one member on the rolls). -/
theorem dissolucao_implica_vinculativo (favor votantes inscritos : Nat) (hv : favor ≤ votantes)
    (hi : 0 < inscritos) (h : dissolucaoAprovada favor inscritos = true) :
    referendoVinculativo votantes inscritos = true := by
  simp [dissolucaoAprovada, referendoVinculativo] at *; omega

/-! ## Art. 102 — prescrição do procedimento disciplinar -/

/-- Facts relevant to the limitation of a disciplinary procedure. -/
structure Caso102 where
  infracao : Date
  /-- The accused holds or held office in an organ of the Order. -/
  titular : Bool
  /-- Cessation of functions; `none` while still in office. -/
  cessacao : Option Date
  /-- Limitation period of the criminal procedure in years, if the facts are also a crime. -/
  prazoCriminal : Option Nat

/-- Source: DL 174/1998 [anexo] art. 102 n.ºs 1-2 (vigor 1900-01-01). Start of the period: the infraction, or for
office holders the cessation of functions (no start while in office). -/
def inicio102 (c : Caso102) : Option Date :=
  if c.titular then c.cessacao else some c.infracao

/-- Source: DL 174/1998 [anexo] art. 102 n.ºs 1 e 3 (vigor 1900-01-01). Period in years: three, or the criminal period
when that is longer. -/
def anos102 (c : Caso102) : Nat :=
  match c.prazoCriminal with
  | some k => max 3 k
  | none => 3

/-- Source: DL 174/1998 [anexo] art. 102 n.ºs 1-3 (vigor 1900-01-01). Last day of the limitation period. -/
def fim102 (c : Caso102) : Option Date :=
  (inicio102 c).map (fun s => Law.Civil.GeralObrigacoes.addYears s (anos102 c))

/-- Source: DL 174/1998 [anexo] art. 102 n.ºs 1-3 (vigor 1900-01-01). The procedure is prescribed on `hoje`. -/
def prescrito102 (c : Caso102) (hoje : Date) : Bool :=
  match fim102 c with
  | some e => decide (e < hoje)
  | none => false

/-- Source: DL 174/1998 [anexo] art. 102 n.º 4 (vigor 1900-01-01). Disciplinary liability for a fact persists during
suspension and after leaving the Order, provided the fact predates the departure. -/
def responsavel102 (facto : Date) (saida : Option Date) : Bool :=
  match saida with
  | some s => decide (facto ≤ s)
  | none => true

/-- An office holder still in office is never covered by limitation. -/
theorem titular_em_funcoes_nao_prescreve (c : Caso102) (h1 : c.titular = true) (h2 : c.cessacao = none)
    (hoje : Date) : prescrito102 c hoje = false := by
  simp [prescrito102, fim102, inicio102, h1, h2]

/-- For an office holder who leaves after the infraction, the period never ends earlier than the ordinary one. -/
theorem titular_nunca_antes (c : Caso102) (s : Date) (h1 : c.titular = true) (h2 : c.cessacao = some s)
    (wi : Law.Civil.GeralObrigacoes.WF c.infracao) (ws : Law.Civil.GeralObrigacoes.WF s) (h : c.infracao ≤ s) :
    fim102 c = some (Law.Civil.GeralObrigacoes.addYears s (anos102 c)) ∧
    Law.Civil.GeralObrigacoes.addYears c.infracao (anos102 c) ≤
      Law.Civil.GeralObrigacoes.addYears s (anos102 c) :=
  ⟨by simp [fim102, inicio102, h1, h2], Law.Civil.GeralObrigacoes.addMonths_mono wi ws h _⟩

/-- n.º 3 can only lengthen the period. -/
theorem criminal_so_alonga (c : Caso102) : 3 ≤ anos102 c := by
  unfold anos102; split <;> omega

/-! ## Art. 103 — penas -/

/-- Disciplinary penalties, in increasing order. -/
inductive Pena | advertencia | censuraRegistada | multa | suspensaoAte6m | suspensao6mA2a | suspensao2aA10a
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 103 n.º 1 (vigor 1900-01-01). Admissible durations (months) of each suspension. -/
def duracaoAdmissivel : Pena → Nat → Bool
  | .suspensaoAte6m, m => decide (1 ≤ m ∧ m ≤ 6)
  | .suspensao6mA2a, m => decide (6 ≤ m ∧ m ≤ 24)
  | .suspensao2aA10a, m => decide (24 ≤ m ∧ m ≤ 120)
  | _, m => decide (m = 0)

/-- Facts on which the heavier penalties depend. -/
structure Factos103 where
  /-- Gross negligence or marked disinterest in the duties of arts. 93 a)-c), 94 and 98. -/
  negligenciaGraveDeveres : Bool
  /-- Infraction gravely affecting the professional dignity and prestige of the economist. -/
  afectaGravementeDignidade : Bool
  /-- Infraction that is also a crime punishable with imprisonment above two years. -/
  crimePrisaoSuperior2Anos : Bool
  /-- Recidivism of an infraction of the kind in n.º 3. -/
  reincidenciaN3 : Bool

/-- Source: DL 174/1998 [anexo] art. 103 n.ºs 2-4 (vigor 1900-01-01). Whether the penalty may be applied on these facts. -/
def penaAplicavel (f : Factos103) : Pena → Bool
  | .suspensaoAte6m => f.negligenciaGraveDeveres
  | .suspensao6mA2a => f.afectaGravementeDignidade
  | .suspensao2aA10a => f.crimePrisaoSuperior2Anos || f.reincidenciaN3
  | _ => true

/-- A six-month suspension lies in both frames d) and e). -/
theorem seis_meses_em_d_e_e :
    duracaoAdmissivel .suspensaoAte6m 6 = true ∧ duracaoAdmissivel .suspensao6mA2a 6 = true := by decide

/-! ## Arts. 108-109 — defesa e alegações -/

/-- Source: DL 174/1998 [anexo] art. 108 n.º 1 (vigor 1900-01-01). Last day for the defence: 20 days after
notification. -/
def defesaLimite (notificacao : Nat) : Nat := notificacao + 20

/-- Source: DL 174/1998 [anexo] art. 108 n.º 5 (vigor 1900-01-01). Witness list: at most 5 per fact, at most 20 in
total. The list gives the number of witnesses for each fact. -/
def rolRegular (porFacto : List Nat) : Bool :=
  porFacto.all (· ≤ 5) && decide (porFacto.foldr (· + ·) 0 ≤ 20)

theorem soma_le_cinco (l : List Nat) (h : l.all (· ≤ 5) = true) : l.foldr (· + ·) 0 ≤ 5 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.foldr_cons, List.length_cons]
    have := ih h.2; omega

/-- The overall cap of 20 only bites when the defence covers more than four facts. -/
theorem teto_so_acima_de_quatro (l : List Nat) (h : l.all (· ≤ 5) = true) (hl : l.length ≤ 4) :
    rolRegular l = true := by
  have := soma_le_cinco l h
  simp only [rolRegular, h, Bool.true_and, decide_eq_true_eq]; omega

/-- Source: DL 174/1998 [anexo] art. 109 (vigor 1900-01-01). Last day for the written allegations of the interested
party and the accused: 20 days after notification. -/
def alegacoesLimite (notificacao : Nat) : Nat := notificacao + 20

/-! ## Art. 110 — julgamento -/

/-- Source: DL 174/1998 [anexo] art. 110 n.º 2 (vigor 1900-01-01). A suspension of 2 to 10 years needs two thirds of
the votes of all members of the comissão de disciplina profissional; other penalties follow the ordinary majority
(an input, not in this article). -/
def deliberacaoValida (p : Pena) (favor membros : Nat) (maioriaOrdinaria : Bool) : Bool :=
  match p with
  | .suspensao2aA10a => decide (2 * membros ≤ 3 * favor)
  | _ => maioriaOrdinaria

/-- A two-year suspension can be imposed under e), on the ordinary majority, without the two thirds of 110 n.º 2. -/
theorem dois_anos_sem_dois_tercos :
    duracaoAdmissivel .suspensao6mA2a 24 = true ∧ duracaoAdmissivel .suspensao2aA10a 24 = true ∧
      deliberacaoValida .suspensao6mA2a 0 9 true = true ∧ deliberacaoValida .suspensao2aA10a 5 9 true = false := by
  decide

/-! ## Art. 115 — revisão -/

/-- Source: DL 174/1998 [anexo] art. 115 n.º 1 (vigor 1900-01-01). Grounds for revising a final disciplinary decision,
at the request of the interested party. -/
def fundamentoRevisao (decisaoDefinitiva pedidoDoInteressado novosFactosOuProvas susceptiveisDeAlterar
    provaDeclaradaFalsa : Bool) : Bool :=
  decisaoDefinitiva && pedidoDoInteressado && ((novosFactosOuProvas && susceptiveisDeAlterar) || provaDeclaradaFalsa)

/-- Source: DL 174/1998 [anexo] art. 115 n.º 2 (vigor 1900-01-01). Revision is granted by an absolute majority of the
members of the organ that gave the decision. -/
def revisaoConcedida (fundamento : Bool) (favor membros : Nat) : Bool :=
  fundamento && decide (membros < 2 * favor)

end Law.Acts.DL_174_1998.P014
