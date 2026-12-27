import Law.Civil.GeralObrigacoes
import Law.Financeiro.CVM
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Código dos Valores Mobiliários (DL 486/1999, anexo) — arts. 307-B to 422 (batch 005)

## Formalized
* Intermediation: art. 307-B (retention and recording), 312-H (information in investment advice), 317-B (request to be
  treated as a professional investor), 322 (contracts outside the establishment), 324 (limitation of liability claims),
  327-A (validity of orders), 347 (conflict of interests).
* Supervision: art. 357-A (notifications), 363 (prudential supervision), 366 (advertising), 368-B (whistleblowing
  channel), 369 (CMVM regulations).
* Sanctions: art. 380-A (proceeds of crime), 385 (CMVM powers in preliminary inquiries), 393 (offences in public
  offers), 409 (witnesses and experts), 412 (precautionary measures), 412-A (interlocutory appeals), 414-B (costs),
  422 (publication of decisions).

## Modelling choices and readings
* Periods in years use art. 279 c) of the Código Civil (`addYears`, from `Law.Civil.GeralObrigacoes`). Periods in days
  are on day numbers (`Date.toDays`); "dias úteis" are counted with `Law.Prazos.addC C.biz`, the day of the starting
  event excluded, for any holiday calendar `C`. The period ends at 24h of the day computed.
* 307-B n.º 7 f) does not say when the period starts: the day of the recording is used. "Exigências mais rigorosas"
  (n.º 1) are an optional later date.
* 312-H n.º 5 exempts professionals from "os deveres previstos nos n.os 1 e 4", but n.º 2, which n.º 4 relaxes,
  already covers only non-professionals. On the reading used here the exemption from n.º 4 has no object, and the text
  does not say that a professional who asks in writing gets the suitability document (`adequacao_profissional`). A
  reading that revives n.º 4 for the professional who asks, and with it the document, is possible; this is a drafting
  remark, not a conflict.
* 317-B n.º 3 a): "frequência média de 10 operações por trimestre" is read as at least 10.
* 322 n.º 1: "só produzem efeito três dias úteis após" is read as: effective once the third business day has ended, so
  that the whole period of n.º 2 comes before any effect.
* 324 n.º 2: with "dolo ou culpa grave" the article gives no period (`none`); the general law then applies.
  The end of the period passes from a Sunday or holiday (Código Civil arts. 279 e) and 296,
  `passaFim`), because the liability is claimed by an act. The other reading: a prescription is a
  duration, and its end does not pass.
* 327-A n.º 1: the year has as its first day the day after receipt. An order above the maximum gets `none`, because the
  text does not say whether it is reduced or void. N.º 3 counts from the day the order is "dada", not received:
  `ordem_caducada_na_recepcao` gives the consequence if the two days differ.
* 347 n.º 2: "oito dias" are one week by art. 279 d) CC, with transfer of an end on a Sunday or holiday (`ccEnd`).
  Until the period ends without ratification the operation is `pendente`; the text does not say whether it has effects
  meanwhile.
* 369: "na data neles referida ou cinco dias após" is read as: the second applies when no date is given. The ban on
  entry into force on the day of publication (Lei 74/1998 art. 2 n.º 1) is not in this article and not encoded.
* 385 n.º 1 c)–d): d) is read as the request made once the authorization of c) exists (n.ºs 6–8 presuppose it). The
  "quarenta e oito horas seguintes" of n.º 7 are counted from the authorization. The text has no tacit authorization by
  the Ministério Público in n.º 6, and no consequence for a late one.
* 412 n.º 1: "uma das seguintes medidas" is modelled as a single choice. N.º 2: the earliest of the three events ends
  the measure.
* 422 n.º 3 a) is read as two grounds: in a sumaríssimo process, suspension of the sanction; and, "para além desses
  casos", slight unlawfulness and guilt (in any process). A sumaríssimo process alone is not a ground.
* 312-H n.º 1: the "antecedência suficiente" is not modelled.

## Findings
* `divulgacao_mais_curta` (depends on the reading): art. 422 n.º 6 keeps decisions online for five
  years, "salvo se tiver sido aplicada uma sanção acessória com duração superior, caso em que a
  informação se mantém disponível até ao termo do cumprimento da sanção". By art. 412 n.º 4 the time
  of a total preventive suspension "será descontado por inteiro no cumprimento da sanção acessória";
  a sanction above five years needs the doubling of art. 404 n.º 3. If "duração" is the duration
  imposed, such a sanction can be fully served in less than five years, and the decision then goes
  offline before that of somebody with a shorter sanction. If it is the duration left to serve after
  the deduction, the exception applies only above five years and there is no such result.
  `leitura_corrigida` is a third reading that also avoids it (the later of the two dates).
* `remissao_317B_literal_impossivel`: 317-B n.º 5 b) refers to "a avaliação prevista no artigo
  anterior", but art. 317-A provides for no evaluation; the evaluation is that of n.º 2 of the same
  article. The reference is wrong, a drafting error with a clear meaning, so the step is not
  blocked; the theorem only shows the effect of the letter.
* `pendencia_dupla_qualificacao` (depends on the reading): the breaches of art. 180 n.º 1 a) and b)
  while a takeover bid is pending are "grave" by art. 393 n.º 4 h) and i), and can also fall in the
  words of n.º 2 j), "muito grave" (duties "Relativos à realização de transacções na pendência de
  oferta pública de aquisição"). If n.º 4 h) and i) are the special rules for those two breaches,
  there is one classification only, and n.º 2 j) is left for other duties. If both paragraphs apply,
  the same fact has two. The overlap also depends on the words: for h) (a "proibição") on "deveres"
  including a duty to abstain, for i) (a duty to report) on reporting being part of the "realização"
  of a transaction.

## Notes (not findings)
* 393 n.º 4 g) is revoked, but the consolidated text still prints it: "g) A violação do dever de
  envio à CMVM do documento de consolidação da informação anual." The republication annexed to Lei
  35/2018 (Anexo IV) has "g) (Revogada.)" there, and "(Revogado.)" in 248-C, the article of that
  document, which the consolidated text also marks as revoked. The difference is in the
  consolidation, not a defect of the law; `Tipo393.n4g` is kept only because the text prints it.

## Left out
* 357-A n.º 6, 363 n.º 6 and 368-B n.º 11 (power to regulate), 368-B n.º 2 and 7 (internal organisation), 369 n.º 1–2
  (principles), 363 n.º 2 (principles), 366 n.º 1 (competence), 368-B n.º 1 and 10 (organisation, register),
  380-A n.º 4 (reference to the CPP), 409 n.ºs 3–5 (recording and videoconference), 385 n.ºs 2 and 5
  (cooperation, CPP regime), 412-A n.º 5 second part (allegations), 414-B n.º 3 (what the costs
  cover).
* The content of the EU rules to which 307-B and 312-H refer.
-/

namespace Law.Acts.DL_486_1999.P005
open Law Law.Date
open Law.Prazos hiding addMonths
open Law.Civil.GeralObrigacoes (addMonths addYears addMonths_strict addMonths_mono WF le_trans' lt_le)
open Law.Financeiro.CVM (Sev coimaLo coimaHi coimaAccessoryMax Duty187_7)

/-- The later of two dates. -/
def maisTarde (a b : Date) : Date := if a ≤ b then b else a

/-- The earlier of two dates. -/
def maisCedo (a b : Date) : Date := if a ≤ b then a else b

/-- Last day of a period of `n` business days after day `s`. -/
def diasUteis (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-! ## Art. 307-B — retention of documents and recording of orders -/

/-- What has to be kept, with the date from which the period runs. -/
inductive Documento where
  /-- Operations on financial instruments, including orders received. -/
  | operacao (realizacao : Date)
  /-- Service contract or document with the conditions of the service; `none` while the client relationship lasts. -/
  | contrato (fimRelacao : Option Date)
  /-- Remuneration, commission or non-monetary benefit, paid or received, "concebidos para reforçar
  a qualidade do serviço em causa prestado ao cliente"; the article names no others. -/
  | beneficio (pagamentoOuRecebimento : Date)
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 1 (vigor 2022-01-01). Last day of retention: five years after the
operation, the end of the client relationship or the payment; a stricter legal or regulatory requirement (`outra`)
prevails if it ends later. `none`: the relationship has not ended and the document must still be kept. -/
def fimConservacao (outra : Option Date) (d : Documento) : Option Date :=
  let base : Option Date := match d with
    | .operacao r => some (addYears r 5)
    | .contrato f => f.map (addYears · 5)
    | .beneficio p => some (addYears p 5)
  base.map fun b => match outra with
    | none => b
    | some o => maisTarde b o

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 4 (vigor 2022-01-01). A certificate of the records must be issued when
the competent authorities or the clients ask, for operations in which the intermediary took part. -/
def deveEmitirCertificado (pedidoAutoridade pedidoCliente interveio : Bool) : Bool :=
  (pedidoAutoridade || pedidoCliente) && interveio

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 5 (vigor 2022-01-01). Cumulative requirements of the storage medium:
accessible to the CMVM, every essential stage can be reconstructed (a), corrections and the previous content can be
easily verified (b), and no manipulation is possible (c). -/
def suporteValido (acessivelCMVM reconstituivel correcoesVerificaveis manipulavel : Bool) : Bool :=
  acessivelCMVM && reconstituivel && correcoesVerificaveis && !manipulavel

/-- A telephone conversation or electronic communication. -/
structure Comunicacao where
  /-- Meant to result in a transaction, on own account or for others, including orders of clients. -/
  destinadaATransacao : Bool
  /-- A transaction or order service did result. -/
  resultou : Bool
  /-- Made through equipment supplied or authorized by the intermediary. -/
  equipamentoAutorizado : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 6 and n.º 7 a) (vigor 2022-01-01). The communication must be recorded
when it is meant to result in a transaction, even if none results. -/
def deveRegistar (c : Comunicacao) : Bool := c.destinadaATransacao

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 7 b) (vigor 2022-01-01). Only equipment supplied or authorized by the
intermediary may be used for these communications. -/
def meioPermitido (c : Comunicacao) : Bool := c.equipamentoAutorizado

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 7 c) and d) (vigor 2022-01-01). Whether services of reception,
transmission and execution of orders may be provided by telephone: only if the client was told beforehand that
communications are recorded. One notice before the provision of services is enough for all later calls. `aviso`: day of
the notice, if any. -/
def podePrestarPorTelefone (aviso : Option Nat) (chamada : Nat) : Bool :=
  match aviso with
  | none => false
  | some a => decide (a ≤ chamada)

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 7 e) (vigor 2022-01-01). The records are handed to the client who asks
for them at the premises of the intermediary. -/
def deveFornecerRegisto (registoDoCliente pedidoNasInstalacoes : Bool) : Bool :=
  registoDoCliente && pedidoNasInstalacoes

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 7 f) (vigor 2022-01-01). Months for which recordings are kept: five
years, or the longer period, up to seven years, set by a CMVM regulation. A regulation outside those limits has no
basis in the article, and five years remain. -/
def mesesGravacao (regulamentoCMVM : Option Nat) : Nat :=
  match regulamentoCMVM with
  | some m => if 60 < m ∧ m ≤ 84 then m else 60
  | none => 60

/-- Source: DL 486/1999 [anexo] art. 307-B n.º 7 f) (vigor 2022-01-01). Last day of retention of a recording, counted
from the recording. -/
def fimGravacao (regulamentoCMVM : Option Nat) (gravacao : Date) : Date :=
  addMonths gravacao (mesesGravacao regulamentoCMVM)

theorem mesesGravacao_limites (r : Option Nat) : 60 ≤ mesesGravacao r ∧ mesesGravacao r ≤ 84 := by
  unfold mesesGravacao
  split
  · split <;> omega
  · omega

/-- Without a CMVM regulation, n.º 7 f) never keeps the recording of an *executed* order longer than n.º 1 a) already
does ("incluindo ordens recebidas [...] cinco anos após a realização da operação"): its own effect is on communications
that led to no operation. -/
theorem gravacao_absorvida {g r : Date} (hg : WF g) (hr : WF r) (h : g ≤ r) :
    ∃ e, fimConservacao none (.operacao r) = some e ∧ fimGravacao none g ≤ e :=
  ⟨addYears r 5, rfl, addMonths_mono hg hr h 60⟩

/-! ## Art. 312-H — information in investment advice -/

/-- Relation between the intermediary and the entity that issues or markets an instrument. Holdings in milli-percent,
direct or indirect, the larger of the two directions. -/
structure Ligacao where
  proprio : Bool
  dominioOuGrupo : Bool
  votos : Nat
  capital : Nat
  /-- Other close legal or economic ties (e.g. contractual) that may put the independence of the advice at risk. -/
  estreitaRelacao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 1 b) i) (vigor 2022-01-01). The entity is the intermediary itself, is in a
control or group relation with it, or one holds at least 20 % of the votes or of the capital of the other. -/
def ligadaI (l : Ligacao) : Bool :=
  l.proprio || l.dominioOuGrupo || decide (20000 ≤ l.votos) || decide (20000 ≤ l.capital)

/-- What the investor must be told about the range of instruments analysed. -/
inductive Ambito312 where
  | apenasLigadas
  | apenasRelacoesEstreitas
  /-- Neither of the two named cases: it is still stated whether the analysis is wide or limited. -/
  | outro (ampla : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 1 b) (vigor 2022-01-01). Statement on the analysis: based only on
instruments of entities linked under i), only on those of other entities with close ties under ii), or neither. A mix of
the two is in neither sub-paragraph and is declared as wide or limited. -/
def declaracaoAmbito (emitentes : List Ligacao) (ampla : Bool) : Ambito312 :=
  if emitentes ≠ [] && emitentes.all ligadaI then .apenasLigadas
  else if emitentes ≠ [] && emitentes.all (fun l => !ligadaI l && l.estreitaRelacao) then .apenasRelacoesEstreitas
  else .outro ampla

/-- Content of the information before the service. -/
structure InformacaoPrevia where
  independente : Bool
  ambito : Ambito312
  avaliacaoPeriodica : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 1 and n.º 5 (vigor 2022-01-01). Information due, sufficiently in advance
of the service: whether the advice is independent (a), the range of the analysis (b) and whether there will be a
periodic suitability assessment (c). It is not due to a professional investor, unless he asks for it in writing on a
durable medium. -/
def informacaoDevida (profissional pedidoEscritoDuradouro independente : Bool) (emitentes : List Ligacao)
    (ampla avaliacaoPeriodica : Bool) : Option InformacaoPrevia :=
  if !profissional || pedidoEscritoDuradouro then
    some ⟨independente, declaracaoAmbito emitentes ampla, avaliacaoPeriodica⟩
  else none

inductive Momento where
  /-- Before any recommended operation. -/
  | antes
  /-- Immediately after the transaction. -/
  | logoApos
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 2 and n.º 4 (vigor 2022-01-01). Latest moment for giving a
non-professional investor, on a durable medium, the document assessing suitability: before the operation, or
immediately after it when the means of distance communication does not allow earlier delivery, the client authorized
later delivery (a) and was offered the possibility of postponing the operation (b). `none`: n.º 2 does not apply. -/
def entregaAdequacao (profissional meioDistanciaImpede autorizou podiaDiferir : Bool) : Option Momento :=
  if profissional then none
  else if meioDistanciaImpede && autorizou && podiaDiferir then some .logoApos
  else some .antes

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 3 (vigor 2022-01-01). Minimum content of the suitability document: who
took the initiative (a), independent or not (b), the advice and how it matches the preferences, objectives and other
characteristics of the investor, including personal circumstances and the information of art. 314-A (c), and the
instruments or services advised (d). -/
def documentoCompleto (iniciativa independencia aconselhamentoECorrespondencia instrumentos : Bool) : Bool :=
  iniciativa && independencia && aconselhamentoECorrespondencia && instrumentos

/-- Source: DL 486/1999 [anexo] art. 312-H n.º 6 (vigor 2022-01-01). The communications made under n.º 5, that is, to
professionals who asked in writing, must be kept in a register. -/
def deveRegistarComunicacao (profissional pedidoEscritoDuradouro : Bool) : Bool :=
  profissional && pedidoEscritoDuradouro

/-- A professional who asks in writing gets the information of n.º 1, but whatever the other facts n.º 2 gives him no
suitability document, and so n.º 4 has nothing to relax for him, although n.º 5 names it. -/
theorem adequacao_profissional (ind amp per m a d : Bool) (es : List Ligacao) :
    (informacaoDevida true true ind es amp per).isSome = true ∧ entregaAdequacao true m a d = none := by
  simp [informacaoDevida, entregaAdequacao]

/-! ## Art. 317-B — request for treatment as a professional investor -/

/-- Work in the financial sector in a post that requires knowledge of the services or operations concerned. -/
structure Experiencia where
  meses : Nat
  cargoRelevante : Bool
  deriving DecidableEq, Repr

structure Candidato where
  pessoaColetiva : Bool
  /-- Operations of significant volume in the relevant market, in each of the last four quarters. -/
  q1 : Nat
  q2 : Nat
  q3 : Nat
  q4 : Nat
  /-- Portfolio of financial instruments, including cash deposits. -/
  carteira : Cents
  experienciaCliente : Experiencia
  /-- Of the person responsible for the investment activities of the applicant (legal persons). -/
  experienciaResponsavel : Experiencia
  /-- The intermediary's judgment of n.º 2: able to take own investment decisions and understands the risks, given the
  nature of the services, instruments and operations. -/
  capazCliente : Bool
  capazResponsavel : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 3 a) (vigor 2018-08-01). Average of at least 10 operations per quarter
over the last four quarters. -/
def requisitoA (c : Candidato) : Bool := decide (10 * 4 ≤ c.q1 + c.q2 + c.q3 + c.q4)

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 3 b) (vigor 2018-08-01). Portfolio above 500 000 euros. -/
def requisitoB (c : Candidato) : Bool := decide (50000000 < c.carteira)

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 3 c) and n.º 4 (vigor 2018-08-01). At least one year of relevant work in
the financial sector; for a legal person it is checked in the person responsible for its investment activities. -/
def requisitoC (c : Candidato) : Bool :=
  let e := if c.pessoaColetiva then c.experienciaResponsavel else c.experienciaCliente
  decide (12 ≤ e.meses) && e.cargoRelevante

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 2, 3 and 4 (vigor 2018-08-01). The prior evaluation is favourable when the
client (for a legal person, the responsible person) is judged capable and at least two of the three requirements are
met. -/
def avaliacaoFavoravel (c : Candidato) : Bool :=
  (if c.pessoaColetiva then c.capazResponsavel else c.capazCliente) &&
    decide (2 ≤ (requisitoA c).toNat + (requisitoB c).toNat + (requisitoC c).toNat)

/-- Articles to which the reference in n.º 5 b) can point. -/
inductive Remissao where
  /-- "artigo anterior", as written: art. 317-A. -/
  | artigo317A
  /-- N.º 2 of the same article. -/
  | n2Deste
  deriving DecidableEq, Repr

/-- Reading of art. 317-A (not a source line): whether the provision foresees an evaluation of the client.
Art. 317-A does not: it deals with the opposite request (written agreement, presumed scope, termination at any time). -/
def preveAvaliacao : Remissao → Bool
  | .artigo317A => false
  | .n2Deste => true

/-- Steps of the procedure, with the day on which each took place. `S` is the type of services, instruments and
operations. -/
structure Procedimento (S : Type) where
  /-- Written request. -/
  pedido : Option Nat
  /-- Services, instruments and operations specified in the request. -/
  ambito : S → Bool
  avaliacao : Option Nat
  /-- Written notice granting the request, its consequences, and the loss of legal protection. -/
  informacao : Option Nat
  /-- Written statement, in a separate document, that the client is aware of the consequences. -/
  declaracao : Option Nat

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 5 (vigor 2018-08-01). The steps were taken in order: written request (a),
evaluation and then written information (b), written statement in a separate document (c). `r`: where the evaluation of
b) is foreseen. -/
def procedimentoCumprido {S : Type} (r : Remissao) (p : Procedimento S) : Bool :=
  match p.pedido, p.avaliacao, p.informacao, p.declaracao with
  | some a, some b, some c, some d => preveAvaliacao r && decide (a ≤ b ∧ b ≤ c ∧ c ≤ d)
  | _, _, _, _ => false

/-- Source: DL 486/1999 [anexo] art. 317-B n.º 1, 2 and 5 (vigor 2018-08-01). A non-professional investor is treated as a
professional for service `s` when the evaluation is favourable, the procedure was followed and `s` is among the
services specified in the request. -/
def tratadoComoProfissional {S : Type} (r : Remissao) (c : Candidato) (p : Procedimento S) (s : S) : Bool :=
  avaliacaoFavoravel c && procedimentoCumprido r p && p.ambito s

/-- FINDING (wrong reference). "Artigo anterior" leads to an article with no evaluation, so in the
model of the letter no request succeeds, for any client and any procedure. This is an effect of the
letter, not of the rule: with the reference read as n.º 2 of the same article, requests can succeed.
-/
theorem remissao_317B_literal_impossivel :
    (∀ (S : Type) (c : Candidato) (p : Procedimento S) (s : S),
      tratadoComoProfissional .artigo317A c p s = false) ∧
    ∃ (c : Candidato) (p : Procedimento Unit), tratadoComoProfissional .n2Deste c p () = true := by
  constructor
  · intro S c p s
    have h : procedimentoCumprido .artigo317A p = false := by
      unfold procedimentoCumprido
      split <;> simp [preveAvaliacao]
    simp [tratadoComoProfissional, h]
  · exact ⟨⟨false, 10, 10, 10, 10, 50000001, ⟨0, false⟩, ⟨0, false⟩, true, false⟩,
      ⟨some 0, fun _ => true, some 1, some 2, some 3⟩, by decide⟩

/-- The average of n.º 3 a) does not require activity in every quarter: 40 operations in one quarter satisfy it, and 39
spread over the year do not. -/
theorem media_concentrada (c : Candidato) :
    requisitoA { c with q1 := 40, q2 := 0, q3 := 0, q4 := 0 } = true ∧
    requisitoA { c with q1 := 10, q2 := 10, q3 := 10, q4 := 9 } = false := by
  simp [requisitoA]

/-! ## Art. 322 — contracts concluded outside the establishment -/

/-- Source: DL 486/1999 [anexo] art. 322 n.º 3 (vigor 1900-01-01). Previous client relationship: portfolio management
contract (a), intermediary is a frequent recipient of the investor's orders (b), or keeps the registration or deposit of
the investor's instruments (c). -/
def relacaoAnterior (contratoGestao ordensFrequentes registoOuDeposito : Bool) : Bool :=
  contratoGestao || ordensFrequentes || registoOuDeposito

/-- Source: DL 486/1999 [anexo] art. 322 n.º 4 (vigor 1900-01-01). Whether the contact counts as requested by the
investor. `prova`: what was proved, if anything. Without a previous relationship and without proof, the contact is
presumed not requested. With a previous relationship there is no presumption: `none` if nothing is proved. -/
def contactoSolicitado (relacao : Bool) (prova : Option Bool) : Option Bool :=
  match prova with
  | some b => some b
  | none => if relacao then none else some false

/-- An order, or a portfolio management contract. -/
structure Negocio322 where
  investidorProfissional : Bool
  foraDoEstabelecimento : Bool
  relacao : Bool
  provaSolicitacao : Option Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 322 n.º 1 (vigor 1900-01-01). The deferred effect applies to orders and portfolio
management contracts of a non-professional investor, made outside the establishment, without a previous client
relationship and without request by the investor. -/
def efeitoDiferido (n : Negocio322) : Bool :=
  !n.investidorProfissional && n.foraDoEstabelecimento && !n.relacao &&
    (contactoSolicitado n.relacao n.provaSolicitacao == some false)

/-- Source: DL 486/1999 [anexo] art. 322 n.º 1 (vigor 1900-01-01). Last day of the period of three business days after the
investor's declaration. -/
def fimReflexao (C : Cal) (declaracao : Nat) : Nat := diasUteis C declaracao 3

/-- Source: DL 486/1999 [anexo] art. 322 n.º 2 (vigor 1900-01-01). The investor may communicate a change of mind to the
intermediary within the period of n.º 1. -/
def arrependimentoValido (C : Cal) (n : Negocio322) (declaracao comunicacao : Nat) : Bool :=
  efeitoDiferido n && decide (declaracao ≤ comunicacao ∧ comunicacao ≤ fimReflexao C declaracao)

/-- Source: DL 486/1999 [anexo] art. 322 n.º 1 and 2 (vigor 1900-01-01). Whether the order or contract has effects on day
`t`: at once if the regime does not apply; otherwise only after the period, and never if the investor changed his mind
in time. -/
def produzEfeito (C : Cal) (n : Negocio322) (declaracao : Nat) (arrependimento : Option Nat) (t : Nat) : Bool :=
  if efeitoDiferido n then
    decide (fimReflexao C declaracao < t) &&
      !(match arrependimento with
        | some a => arrependimentoValido C n declaracao a
        | none => false)
  else decide (declaracao ≤ t)

/-- Source: DL 486/1999 [anexo] art. 322 n.º 5 (vigor 1900-01-01). An investment adviser may contact a non-professional
investor only at the investor's request, whether or not there is a previous relationship. -/
def consultorPodeContactar (investidorProfissional solicitado : Bool) : Bool :=
  investidorProfissional || solicitado

/-- By the presumption, the only way out for an intermediary dealing outside its establishment with a non-professional
who is not yet a client is to prove that the investor asked for the contact. -/
theorem diferido_salvo_prova (p : Option Bool) :
    efeitoDiferido ⟨false, true, false, p⟩ = false ↔ p = some true := by
  rcases p with _ | _ | _ <;> decide

/-- The period always covers at least three calendar days, and from three to five when there are only weekends and no
holidays. -/
theorem reflexao_duracao (C : Cal) (d : Nat) :
    d + 3 ≤ fimReflexao C d ∧
    ((∀ z, C.hol z = false) → fimReflexao C d ≤ d + 5) := by
  refine ⟨addC_ge C.biz d 3, fun h => ?_⟩
  have hb : C.biz = bizW := by funext z; simp [Cal.biz, bizW, h]
  have := (bizW_bounds d 3 (by decide)).2
  simp only [fimReflexao, diasUteis, hb]
  omega

/-! ## Art. 324 — contractual liability -/

/-- Source: DL 486/1999 [anexo] art. 324 n.º 1 (vigor 2022-01-01). A clause excluding the liability of the intermediary for
acts of its representative or auxiliary is void. -/
def clausulaNula (excluiResponsabilidade atoDeRepresentanteOuAuxiliar : Bool) : Bool :=
  excluiResponsabilidade && atoDeRepresentanteOuAuxiliar

/-- Classification of the client. -/
inductive Categoria where
  | naoProfissional
  | profissional
  | contraparteElegivel
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 324 n.º 2 a) and b) (vigor 2022-01-01). Limitation period in years: 2 for
professionals and eligible counterparties, 10 for non-professionals. -/
def anosPrescricao : Categoria → Nat
  | .profissional | .contraparteElegivel => 2
  | .naoProfissional => 10

/-- Source: DL 486/1999 [anexo] art. 324 n.º 2 (vigor 2022-01-01). Last day of the limitation
period of the intermediary's liability for a deal it took part in, from the day the client knows of
its conclusion and terms, passed from a Sunday or holiday. `none`: wilful misconduct or gross
negligence, or the client lacks one of the two. -/
def fimPrescricao (doloOuCulpaGrave : Bool) (cat : Categoria) (conheceConclusao conheceTermos : Option Date) :
    Option Date :=
  if doloOuCulpaGrave then none
  else match conheceConclusao, conheceTermos with
    | some a, some b => some (passaFim (addYears (maisTarde a b) (anosPrescricao cat)))
    | _, _ => none

/-- A professional who knew on 9 March 2023: the two years end on Sunday, 9 March 2025. -/
example : fimPrescricao false .profissional (some ⟨2023, 3, 9⟩) (some ⟨2023, 3, 9⟩) =
    some ⟨2025, 3, 10⟩ := by
  decide +kernel

/-! ## Art. 327-A — validity of orders -/

/-- Source: DL 486/1999 [anexo] art. 327-A n.º 1 (vigor 2007-11-01). Last possible day of validity: one year counted from
the day after receipt of the order by the intermediary. -/
def limiteLegal (recepcao : Date) : Date := addYears recepcao 1

/-- Source: DL 486/1999 [anexo] art. 327-A n.º 1 and 2 (vigor 2007-11-01). Last day allowed for this order: the legal limit,
or the shorter maximum practised by the intermediary and communicated to clients (`maximoPraticado`, which may depend on
the trading venue or instrument). The intermediary cannot extend the legal limit. -/
def limiteAplicavel (recepcao : Date) (maximoPraticado : Option Date) : Date :=
  match maximoPraticado with
  | none => limiteLegal recepcao
  | some m => maisCedo m (limiteLegal recepcao)

/-- Source: DL 486/1999 [anexo] art. 327-A (vigor 2007-11-01). Last day of validity of an order: the one defined by the
person giving it, if within the limit (`none` if it exceeds it); if none was defined, the day on which the order was
given. -/
def validaAte (dada recepcao : Date) (definida maximoPraticado : Option Date) : Option Date :=
  match definida with
  | none => some dada
  | some f => if f ≤ limiteAplicavel recepcao maximoPraticado then some f else none

/-- No order with a defined period is valid for longer than one year after receipt, whatever the intermediary
practises. -/
theorem validade_maxima (dada recepcao f e : Date) (m : Option Date)
    (h : validaAte dada recepcao (some f) m = some e) : e ≤ limiteLegal recepcao := by
  have hl : limiteAplicavel recepcao m ≤ limiteLegal recepcao := by
    cases m with
    | none => exact Nat.le_refl _
    | some m =>
      simp only [limiteAplicavel, maisCedo]
      split
      · assumption
      · exact Nat.le_refl _
  simp only [validaAte] at h
  split at h
  · rename_i hf
    cases h
    exact le_trans' hf hl
  · cases h

/-- N.º 1 counts from receipt but n.º 3 from the day the order is given: an order without a period that reaches the
intermediary on a later day has already expired when it arrives. (If "dadas" means "received", the case cannot arise.) -/
theorem ordem_caducada_na_recepcao (dada recepcao : Date) (m : Option Date) (h : dada < recepcao) :
    ∃ e, validaAte dada recepcao none m = some e ∧ e < recepcao := ⟨dada, rfl, h⟩

/-! ## Art. 347 — conflict of interests -/

/-- Source: DL 486/1999 [anexo] art. 347 n.º 1 a) (vigor 2007-11-01). The intermediary must not buy instruments for itself
at `preco` when a client has asked for them at the same or a higher price. -/
def compraProibida (preco : Int) (pedidosClientes : List Int) : Bool :=
  pedidosClientes.any fun p => decide (preco ≤ p)

/-- Source: DL 486/1999 [anexo] art. 347 n.º 1 b) (vigor 2007-11-01). The intermediary must not sell its own instruments at
`preco` instead of those that clients ordered it to sell at an equal or lower price. -/
def vendaProibida (preco : Int) (ordensVendaClientes : List Int) : Bool :=
  ordensVendaClientes.any fun p => decide (p ≤ preco)

inductive Eficacia where
  | eficaz
  /-- The period for ratification has not started or has not ended. -/
  | pendente
  | ineficaz
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 347 n.º 2 (vigor 2007-11-01). Effect towards the client, on day `t`, of an operation.
One made against n.º 1 is ineffective if the client does not ratify it in the eight days after notification by the
intermediary (`ccEnd … 8`: one week, with transfer of an end on a Sunday or holiday). -/
def eficaciaPeranteCliente (C : Cal) (violaN1 : Bool) (notificacao ratificacao : Option Nat) (t : Nat) : Eficacia :=
  if !violaN1 then .eficaz
  else match notificacao with
    | none => match ratificacao with
      | some r => if r ≤ t then .eficaz else .pendente
      | none => .pendente
    | some n =>
      let emTempo := match ratificacao with
        | some r => decide (r ≤ ccEnd C n 8 ∧ r ≤ t)
        | none => false
      if emTempo then .eficaz
      else if t ≤ ccEnd C n 8 then .pendente
      else .ineficaz

/-- The period depends on an act of the party in breach: while the intermediary does not notify, the operation is never
settled as ineffective under n.º 2, however long the client waits. (A client who learns of it otherwise can still use
the general rules.) -/
theorem sem_notificacao_nunca_ineficaz (C : Cal) (v : Bool) (r : Option Nat) (t : Nat) :
    eficaciaPeranteCliente C v none r t ≠ .ineficaz := by
  unfold eficaciaPeranteCliente
  cases v <;> cases r <;> simp
  split <;> simp

/-! ## Art. 357-A — communications and notifications by the CMVM -/

/-- Matters for which a supervised person may give a specific e-mail address (n.º 3 a)–d)). -/
inductive Materia where
  | procedimentoAdministrativo
  | taxas
  | supervisao
  | reclamacoes
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 357-A n.º 7 (vigor 2022-01-01). Supervised persons: those subject to the supervision of
the CMVM (a), those who would become so by the act requested (b), and former ones to be notified of acts caused by that
status (c). -/
def supervisionado (sujeitoASupervisao pretendeVirASer foiENotificacaoPorEssaCausa : Bool) : Bool :=
  sujeitoASupervisao || pretendeVirASer || foiENotificacaoPorEssaCausa

/-- Moment at which the general e-mail address is given. -/
inductive MomentoEndereco where
  | noPedidoDeRegistoOuAutorizacao
  | naPrimeiraComunicacao
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 357-A n.º 2 (vigor 2022-01-01). The address is given in the request for registration or
authorization or, for those not subject to either, at the first communication with the CMVM. -/
def quandoIndicaEndereco (sujeitoARegistoOuAutorizacao : Bool) : MomentoEndereco :=
  if sujeitoARegistoOuAutorizacao then .noPedidoDeRegistoOuAutorizacao else .naPrimeiraComunicacao

/-- Source: DL 486/1999 [anexo] art. 357-A n.º 1, 3 and 4 (vigor 2022-01-01). E-mail address used: the specific one for the
matter if given, otherwise the general one. `m = none`: a matter outside the list. -/
def enderecoUsado {E : Type} (geral : E) (especifico : Materia → Option E) (m : Option Materia) : E :=
  match m with
  | none => geral
  | some x => (especifico x).getD geral

/-- Form of notification. -/
inductive Forma where
  | eletronica
  /-- "Edital", under art. 112 n.º 1 d) and n.º 3 of the CPA. -/
  | edital
  /-- Notice published on the CMVM website, under art. 112 n.º 1 e) and n.º 4 of the CPA. -/
  | anuncioNoSitio
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 357-A n.º 5 (vigor 2022-01-01). The CPA rules on form (and, by c), its art. 113 on when
a notification is complete) apply only to administrative and fee procedures. -/
def aplicaCPA : Materia → Bool
  | .procedimentoAdministrativo | .taxas => true
  | .supervisao | .reclamacoes => false

/-- Source: DL 486/1999 [anexo] art. 357-A n.º 1, 5 and 8 (vigor 2022-01-01). Forms available to the CMVM: electronic; in
administrative and fee procedures also "edital", if those to be notified are uncertain or of unknown whereabouts, and
notice on the website, if they are more than 25. `none`: the article does not apply, because the notification is in a
"processo de contraordenação". -/
def formas (contraordenacao : Bool) (m : Materia) (incertosOuParadeiroDesconhecido : Bool) (notificandos : Nat) :
    Option (List Forma) :=
  if contraordenacao then none
  else some ([.eletronica]
    ++ (if aplicaCPA m && incertosOuParadeiroDesconhecido then [.edital] else [])
    ++ (if aplicaCPA m && decide (25 < notificandos) then [.anuncioNoSitio] else []))

/-! ## Art. 363 — prudential supervision -/

/-- Entities named in n.º 1. -/
inductive Entidade where
  /-- Managing entities of regulated markets, multilateral or organised trading facilities, settlement systems, clearing
  houses, centralised securities systems, initial registration or administration of a centralised registration system
  (n.º 1 a)). -/
  | gestoraMercadosOuSistemas
  | contraparteCentral
  | empresaInvestimento
  | prestadorComunicacaoDados
  | organismoInvestimentoColetivo
  | gestoraOIC
  | sociedadeCapitalRisco
  | gestoraFundosTitularizacao
  | sociedadeTitularizacao
  /-- Crowdfunding service provider; the flag says whether another entity has prudential supervision over it. -/
  | financiamentoColaborativo (supervisaoPrudencialDeOutra : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 363 n.º 1 (vigor 2026-09-01). Entities under the prudential supervision of the CMVM. -/
def supervisaoPrudencial : Entidade → Bool
  | .financiamentoColaborativo outra => !outra
  | .outra => false
  | _ => true

/-- Source: DL 486/1999 [anexo] art. 363 n.º 3 (vigor 2026-09-01). These entities must give the CMVM the information it
considers necessary to check, among others, liquidity, solvency, risks and valuation methods. -/
def devePrestarInformacao (e : Entidade) (cmvmConsideraNecessaria : Bool) : Bool :=
  supervisaoPrudencial e && cmvmConsideraNecessaria

/-- Source: DL 486/1999 [anexo] art. 363 n.º 4 a) (vigor 2026-09-01). The CMVM may require corrective measures, at once or
within a period it considers adequate, from an entity that does not comply with the rules governing its activity, or
about which it has information showing that it will not comply within one year. `incumprimentoPrevisto`: months until
the breach shown by that information. -/
def podeExigirCorrecao (e : Entidade) (incumpre : Bool) (incumprimentoPrevisto : Option Nat) : Bool :=
  supervisaoPrudencial e && (incumpre ||
    match incumprimentoPrevisto with
    | some m => decide (m ≤ 12)
    | none => false)

/-- Measures of n.º 5. The list is not exhaustive ("designadamente"). -/
inductive Medida363 where
  | programaAcaoOuReestruturacao
  | reforcoControloInterno
  | reporteAdicional
  | aprovacaoPreviaDeAtos
  | destituirOuSubstituirTitulares
  | inibirDireitosDeVoto
  | limitarOuProibirDividendos
  | convocarAssembleiaGeral
  | limitarRemuneracaoVariavel
  | fundosPropriosSuperiores
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 363 n.º 4 b) and n.º 5 (vigor 2026-09-01). Whether a measure may be taken: the entity
is under prudential supervision and the measure is necessary to safeguard its soundness, investors, financial stability
or the market. Two measures have an extra condition: removal of members of the bodies, that they no longer meet the
suitability requirements (e); limits on variable pay, that it is inconsistent with a sound base of own funds (i). -/
def medidaAdmissivel (e : Entidade) (necessaria adequacaoPerdida remuneracaoIncompativel : Bool) (m : Medida363) :
    Bool :=
  supervisaoPrudencial e && necessaria &&
    match m with
    | .destituirOuSubstituirTitulares => adequacaoPerdida
    | .limitarRemuneracaoVariavel => remuneracaoIncompativel
    | _ => true

/-! ## Art. 366 — advertising -/

/-- Orders about unlawful advertising. -/
inductive Ordem366 where
  | modificacoes
  /-- One period of suspension, in business days. -/
  | suspensao (diasUteis : Nat)
  | retificacao
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 366 n.º 2 and 3 (vigor 1900-01-01). Orders open to the CMVM when the advertising is
unlawful: necessary changes, suspension (each period at most 10 business days) and immediate publication of a
correction by the person responsible. -/
def ordemAdmissivel (publicidadeIlegal : Bool) (o : Ordem366) : Bool :=
  publicidadeIlegal &&
    match o with
    | .suspensao d => decide (d ≤ 10)
    | _ => true

/-- Source: DL 486/1999 [anexo] art. 366 n.º 4 (vigor 1900-01-01). The CMVM may act in place of the offender only when an
order to publish a correction was not obeyed; sanctions remain applicable. -/
def podeSubstituirSe (o : Ordem366) (incumprida : Bool) : Bool :=
  match o with
  | .retificacao => incumprida
  | _ => false

/-- The limit is on each period, not on the total: any total number of business days can be reached by admissible
periods, as far as this article goes (necessity and proportionality are outside it). -/
theorem suspensao_total_sem_limite (n : Nat) :
    ∃ ps : List Nat, (∀ d ∈ ps, ordemAdmissivel true (.suspensao d) = true) ∧ ps.sum = 10 * n := by
  refine ⟨List.replicate n 10, ?_, ?_⟩
  · intro d hd
    rw [List.eq_of_mem_replicate hd]
    decide
  · induction n with
    | zero => rfl
    | succ n ih => rw [List.replicate_succ, List.sum_cons, ih]; omega

/-! ## Art. 368-B — reports of infringements -/

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 3 (vigor 1900-01-01). Written acknowledgement is given to a person who left a
contact, unless that person expressly declared otherwise or it is foreseeable that it could jeopardise anonymity. -/
def deveAcusarRececao (indicouContacto declarouOposto poeAnonimatoEmCausa : Bool) : Bool :=
  indicouContacto && !declarouOposto && !poeAnonimatoEmCausa

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 4 (vigor 1900-01-01). Clarifications may be requested if the CMVM knows who the
person is. -/
def podePedirEsclarecimentos (identidadeConhecida : Bool) : Bool := identidadeConhecida

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 5 (vigor 1900-01-01). A person who left a contact and asks for it is told, as
soon as possible, that proceedings were opened and that the final decision was given, within the limits of judicial
secrecy. `facto`: the event (opening or final decision) took place. -/
def deveInformarSeguimento (indicouContacto solicitou facto segredoDeJusticaImpede : Bool) : Bool :=
  indicouContacto && solicitou && facto && !segredoDeJusticaImpede

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 6 (vigor 1900-01-01). Minimum features of the channels, which are independent of
the general ones: segregation (a), completeness, integrity and confidentiality (b), no unauthorized access (c), durable
storage (d). -/
def canalConforme (autonomo segregado completoIntegroConfidencial impedeAcesso conservacaoDuradoura : Bool) : Bool :=
  autonomo && segregado && completoIntegroConfidencial && impedeAcesso && conservacaoDuradoura

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 8 (vigor 1900-01-01). Reports in person or by telephone are always documented on
a durable medium; the call may be recorded unless the person expressly objects, and then the record is in writing. -/
def podeGravarChamada (oposicaoExpressa : Bool) : Bool := !oposicaoExpressa

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 9 (vigor 1900-01-01). The person may see the document, ask for corrections and
sign it when the report is not anonymous and was registered in writing. -/
def acessoAoRegisto (anonima registoEscrito : Bool) : Bool := !anonima && registoEscrito

/-- Source: DL 486/1999 [anexo] art. 368-B n.º 12 (vigor 1900-01-01). Last day for the next review of the procedures of n.º 2:
at least every two years. -/
def proximaRevisao (ultima : Date) : Date := addYears ultima 2

/-! ## Art. 369 — CMVM regulations -/

inductive Ato369 where
  | regulamento
  | instrucao
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 369 n.º 5 (vigor 2022-01-01). A regulation is an "instrução" when it only governs
procedures of an internal nature of one or more categories of entities. -/
def tipoAto (apenasProcedimentosInternosDeCategorias : Bool) : Ato369 :=
  if apenasProcedimentosInternosDeCategorias then .instrucao else .regulamento

/-- Source: DL 486/1999 [anexo] art. 369 n.º 3, 5 and 6 (vigor 2022-01-01). Means of publicity: regulations are published in
the 2nd series of the Diário da República; instructions are not, and are notified to their addressees. (The disclosure on the CMVM website, n.º 6, is not modelled.) -/
structure Publicidade where
  diarioDaRepublica2aSerie : Bool
  notificacaoAosDestinatarios : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 369 n.º 3 and 5 (vigor 2022-01-01). Publicity required for each kind of act. -/
def publicidade : Ato369 → Publicidade
  | .regulamento => ⟨true, false⟩
  | .instrucao => ⟨false, true⟩

/-- Source: DL 486/1999 [anexo] art. 369 n.º 3 and 5 (vigor 2022-01-01). Day of entry into force: the date stated in the act
or, if there is none, five days after publication (regulations) or notification (instructions). `divulgacao`: day of
that publication or notification. -/
def entradaEmVigor (dataReferida : Option Nat) (divulgacao : Nat) : Nat := dataReferida.getD (divulgacao + 5)

/-! ## Art. 380-A — seizure and loss of the proceeds of crime -/

/-- Proceeds of the offence, for the accused or for a third party on whose behalf he dealt: capital
gains obtained, expenses and losses avoided, and "juros, lucros ou outros benefícios de natureza
patrimonial" not counted among the gains (`outrosBeneficios`). What was done with them, or their
later loss (`perdidasDepois`), does not matter.

Source: DL 486/1999 [anexo] art. 380-A n.º 1 and 2 (vigor 2022-01-01). -/
def vantagens (maisValias outrosBeneficios despesasEvitadas prejuizosEvitados : Nat)
    (_perdidasDepois : Nat) : Nat :=
  maisValias + outrosBeneficios + despesasEvitadas + prejuizosEvitados

/-- Allocation of the amount seized, in hundredths of a cent. -/
structure Afetacao where
  lesados : Nat
  estado : Nat
  cmvm : Nat
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 380-A n.º 3 (vigor 2022-01-01). The amount seized (`valor`, cents) first compensates the
injured persons who made their claim in the criminal case (`pretensoes`, total claims upheld); of the remainder 60 % goes
to the State and 40 % to the CMVM. -/
def afetar (valor pretensoes : Nat) : Afetacao :=
  let resto := valor - pretensoes
  ⟨100 * min valor pretensoes, 60 * resto, 40 * resto⟩

/-- The whole amount is allocated, whatever the claims; State and CMVM get something only if the claims are below the
amount seized. -/
theorem afetacao_total (v p : Nat) :
    (afetar v p).lesados + (afetar v p).estado + (afetar v p).cmvm = 100 * v ∧
    (0 < (afetar v p).cmvm ↔ p < v) := by
  simp only [afetar]
  omega

/-! ## Art. 385 — powers of the CMVM in preliminary inquiries -/

/-- Acts of n.º 1. -/
inductive Ato385 where
  /-- a) Ask any person for clarifications, information, documents and objects. -/
  | solicitarElementos
  /-- b), first part: seize, freeze and inspect documents, values and objects. -/
  | apreenderCongelarInspecionar
  /-- b), second part: seal objects not seized, at given premises. -/
  | selar
  /-- c) Ask the judicial authority, with reasons, to authorize the request of communication records. -/
  | requererAutorizacao
  /-- d) Ask telecommunications or Internet operators for existing records of contacts and data transmission. -/
  | solicitarRegistos
  deriving DecidableEq, Repr

structure Circunstancias385 where
  /-- Preliminary inquiries (art. 383) are open. -/
  averiguacoesAbertas : Bool
  /-- Urgency or danger in delay. -/
  urgencia : Bool
  /-- The act is necessary to establish whether there is a crime against the market. -/
  necessario : Bool
  /-- The premises belong to a person or entity supervised by the CMVM (relevant only for sealing). -/
  instalacoesDeSupervisionado : Bool
  /-- The authorization of n.ºs 6 to 8 exists. -/
  autorizacaoRegistos : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 385 n.º 1 and 3 (vigor 2006-03-30). Whether the CMVM may perform the act. The acts of
b) may come before the inquiries are opened in case of urgency or danger in delay; sealing is limited to the premises of
supervised persons; communication records need the judicial authorization. -/
def podePraticar (c : Circunstancias385) : Ato385 → Bool
  | .solicitarElementos => c.averiguacoesAbertas && c.necessario
  | .apreenderCongelarInspecionar => (c.averiguacoesAbertas || c.urgencia) && c.necessario
  | .selar => (c.averiguacoesAbertas || c.urgencia) && c.necessario && c.instalacoesDeSupervisionado
  | .requererAutorizacao => c.averiguacoesAbertas
  | .solicitarRegistos => c.averiguacoesAbertas && c.autorizacaoRegistos

/-- Source: DL 486/1999 [anexo] art. 385 n.º 4 (vigor 2006-03-30). In the preliminary inquiries the CMVM may also ask the
judicial authorities for the measures of art. 380-A n.º 4. -/
def podeRequererGarantias (averiguacoesEmCurso : Bool) : Bool := averiguacoesEmCurso

/-- Source: DL 486/1999 [anexo] art. 385 n.º 6 (vigor 2006-03-30). The public prosecutor grants the authorization within 48
hours of the request (hours), and must then inform the investigating judge. -/
def autorizacaoEmTempo (pedido concessao : Nat) : Bool := decide (pedido ≤ concessao ∧ concessao ≤ pedido + 48)

inductive Validacao where
  | pendente
  | validada
  | recusada
  deriving DecidableEq, Repr

/-- State at hour `t` of a decision that stands unless a judge refuses within 48 hours of `inicio`. -/
def silencioDoJuiz (inicio : Nat) (recusa : Option Nat) (t : Nat) : Validacao :=
  let recusou := match recusa with
    | some r => decide (r ≤ inicio + 48 ∧ r ≤ t)
    | none => false
  if recusou then .recusada else if t ≤ inicio + 48 then .pendente else .validada

/-- Source: DL 486/1999 [anexo] art. 385 n.º 6 and 7 (vigor 2006-03-30). Ordinary case, at hour `t`. There is no
authorization without a decision of the prosecutor (`none`). Once granted, the records may be obtained, and this is
considered validated if the judge does not refuse homologation in the following 48 hours. -/
def estadoOrdinario (concessaoMP : Option Nat) (recusaJuiz : Option Nat) (t : Nat) : Option Validacao :=
  match concessaoMP with
  | none => none
  | some g => if g ≤ t then some (silencioDoJuiz g recusaJuiz t) else none

/-- Source: DL 486/1999 [anexo] art. 385 n.º 8 (vigor 2006-03-30). Professional secrecy may be invoked: the prosecutor asks
the judge directly for *prior* authorization, considered granted if there is no refusal within 48 hours. The records may
be obtained only in state `validada`. -/
def estadoSegredoProfissional (promocaoMP : Option Nat) (recusaJuiz : Option Nat) (t : Nat) : Option Validacao :=
  match promocaoMP with
  | none => none
  | some p => if p ≤ t then some (silencioDoJuiz p recusaJuiz t) else none

/-- Source: DL 486/1999 [anexo] art. 385 n.º 6, 7 and 8 (vigor 2006-03-30). Whether records may be obtained at hour `t`: in
the ordinary case from the prosecutor's decision until a refusal; under professional secrecy only after the judge's
express or tacit authorization (`juizAutorizou`: hour of an express one). -/
def podeObterRegistos (segredoProfissional : Bool) (atoMP juizAutorizou recusaJuiz : Option Nat) (t : Nat) : Bool :=
  if segredoProfissional then
    (match atoMP, juizAutorizou with
      | some _, some a => decide (a ≤ t)
      | _, _ => false) || estadoSegredoProfissional atoMP recusaJuiz t == some .validada
  else
    match estadoOrdinario atoMP recusaJuiz t with
    | some .pendente | some .validada => true
    | _ => false

/-- Silence of the judge is consent in both cases, but what may be done meanwhile differs: during the 48 hours the
records can be obtained in the ordinary case and not when professional secrecy is at stake. Silence of the prosecutor
never authorizes. -/
theorem silencio_385 (g t : Nat) (h1 : g ≤ t) (seg : Bool) :
    podeObterRegistos false (some g) none none t = true ∧
    (podeObterRegistos true (some g) none none t = true ↔ g + 48 < t) ∧
    podeObterRegistos seg none none none t = false := by
  refine ⟨?_, ?_, ?_⟩
  · by_cases h : t ≤ g + 48 <;> simp [podeObterRegistos, estadoOrdinario, silencioDoJuiz, h1, h]
  · by_cases h : t ≤ g + 48 <;> simp [podeObterRegistos, estadoSegredoProfissional, silencioDoJuiz, h1, h] <;> omega
  · cases seg <;> simp [podeObterRegistos, estadoOrdinario, estadoSegredoProfissional]

/-! ## Art. 393 — offences in public offers -/

/-- The offences printed in art. 393, one per sub-paragraph (`nXy` = n.º X, alínea y)). `n4g` (duty
to send the CMVM the annual consolidated information document) is revoked: it is kept only because
the consolidated text still prints it (see the header). -/
inductive Tipo393 where
  /-- Public offer without approval of the prospectus or without registration with the CMVM. -/
  | n1a
  /-- Disclosure of a decided or planned offer and acceptance of orders before disclosure of the prospectus or, in a
  takeover bid, before its publication. -/
  | n1b
  /-- Disclosure of the prospectus or addenda without prior approval by the competent authority. -/
  | n1c
  /-- Creating or changing fictitious accounts, records or documents that can alter the rules of allotment. -/
  | n1e
  /-- Not disclosing the approval of changes to the articles for the voluntary suspension of restrictions on transfer,
  voting and appointment or removal of members of the bodies. -/
  | n1f
  /-- Omission of information due, or not in the terms, accessibility and forms due. -/
  | n1g
  /-- Operations not allowed or in conditions not allowed. -/
  | n1h
  /-- Duty of equal treatment and of respect for the pro rata rules. -/
  | n2a
  /-- Duty to disclose the result of the offer or the request for admission to trading. -/
  | n2b
  /-- Duty to disclose the offer documents, addenda or final terms. -/
  | n2c
  /-- Duty of secrecy in public offers. -/
  | n2e
  /-- Duty to publish the preliminary announcement of a takeover bid. -/
  | n2f
  /-- Duty to request registration of the bid and to launch it after the preliminary announcement. -/
  | n2g
  /-- Duty to launch a mandatory bid. -/
  | n2h
  /-- Duty to report an increase of more than 1 % in voting rights by someone who proved not to control the company. -/
  | n2i
  /-- Duties about transactions while a takeover bid is pending. -/
  | n2j
  /-- Duty to raise the consideration to at least the highest price paid while the bid is pending. -/
  | n2l
  /-- Public offer in breach of the rules on its change, revision, suspension, withdrawal or revocation. -/
  | n3b
  /-- Duty of cooperation of the issuer in a public offer for sale. -/
  | n4b
  /-- Not sending the preliminary announcement to the CMVM, the target or the market operators. -/
  | n4c
  /-- Target: duties to publish and send its report, to report transactions, to inform workers and to disclose their
  opinion. -/
  | n4d
  /-- Duty of prior communication of the registration document to the CMVM. -/
  | n4e
  | n4g
  /-- Offeror or persons of art. 20: ban on trading outside a regulated market without CMVM authorization. -/
  | n4h
  /-- Offeror or persons of art. 20: duty to report to the CMVM transactions made while the bid is pending. -/
  | n4i
  /-- Offeror: duty to inform the workers of the content of the offer documents. -/
  | n4j
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 393 (vigor 2022-01-01). Class of each offence: n.ºs 1 and 2 "muito grave", n.ºs 3 and 4
"grave". The fines are those of art. 388 (`coimaLo`, `coimaHi`). -/
def gravidade : Tipo393 → Sev
  | .n1a | .n1b | .n1c | .n1e | .n1f | .n1g | .n1h => .muitoGrave
  | .n2a | .n2b | .n2c | .n2e | .n2f | .n2g | .n2h | .n2i | .n2j | .n2l => .muitoGrave
  | .n3b | .n4b | .n4c | .n4d | .n4e | .n4g | .n4h | .n4i | .n4j => .grave

/-- Source: DL 486/1999 [anexo] art. 393 n.º 2 i) (vigor 2022-01-01). Offence of not reporting an increase above 1 % in voting
rights (`Duty187_7`, art. 187 n.º 7 a)) after having proved not to control the company. -/
def infracao2i (provouNaoDominar comunicou : Bool) (votosAntes votosAgora total : Nat) : Prop :=
  provouNaoDominar = true ∧ comunicou = false ∧ Duty187_7 votosAntes votosAgora total

/-- A transaction in securities of the category of the bid or of its consideration. -/
structure Transacao where
  /-- Made by the offeror or by a person in one of the situations of art. 20. -/
  oferenteOuArt20 : Bool
  /-- Between the preliminary announcement and the result of the bid. -/
  naPendencia : Bool
  foraDeMercadoRegulamentado : Bool
  autorizadaPelaCMVM : Bool
  comunicadaNoDia : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 180 n.º 1 a) (vigor 2022-01-01). Breach of the ban on trading outside a regulated market
while the bid is pending, unless authorized by the CMVM. -/
def viola180a (t : Transacao) : Bool :=
  t.oferenteOuArt20 && t.naPendencia && t.foraDeMercadoRegulamentado && !t.autorizadaPelaCMVM

/-- Source: DL 486/1999 [anexo] art. 180 n.º 1 b) (vigor 2022-01-01). Breach of the duty to inform the CMVM daily of
transactions while the bid is pending. -/
def viola180b (t : Transacao) : Bool := t.oferenteOuArt20 && t.naPendencia && !t.comunicadaNoDia

/-- Source: DL 486/1999 [anexo] art. 393 n.º 2 j) and n.º 4 h), i) (vigor 2022-01-01). Offences whose words cover the
transaction, taken literally: j) covers any duty about transactions while the bid is pending. -/
def tiposLiterais (t : Transacao) : List Tipo393 :=
  (if viola180a t || viola180b t then [.n2j] else [])
    ++ (if viola180a t then [.n4h] else []) ++ (if viola180b t then [.n4i] else [])

/-- FINDING (double classification; depends on the reading). Unless n.º 4 h) and i) are special
rules, every transaction punished as "grave" by them also falls, by the words, in n.º 2 j), "muito
grave", with both limits of the fine doubled. -/
theorem pendencia_dupla_qualificacao (t : Transacao)
    (h : .n4h ∈ tiposLiterais t ∨ .n4i ∈ tiposLiterais t) :
    .n2j ∈ tiposLiterais t ∧ gravidade .n4h = .grave ∧ gravidade .n4i = .grave ∧ gravidade .n2j = .muitoGrave ∧
      coimaLo .muitoGrave = 2 * coimaLo .grave ∧ coimaHi .muitoGrave = 2 * coimaHi .grave := by
  refine ⟨?_, rfl, rfl, rfl, by decide, by decide⟩
  cases ha : viola180a t <;> cases hb : viola180b t <;> simp [tiposLiterais, ha, hb] at h ⊢

/-! ## Art. 409 — witnesses and experts -/

/-- Source: DL 486/1999 [anexo] art. 409 n.º 1 (vigor 2017-05-31). A witness or expert duly notified who does not appear is
punished unless the absence is justified on the spot or in the five business days that follow. `justificacao`: day of
the justification. -/
def sancionavel409 (C : Cal) (notificadoRegularmente compareceu : Bool) (diligencia : Nat)
    (justificacao : Option Nat) : Bool :=
  notificadoRegularmente && !compareceu &&
    !(match justificacao with
      | some j => decide (j ≤ diasUteis C diligencia 5)
      | none => false)

/-- Source: DL 486/1999 [anexo] art. 409 n.º 1 (vigor 2017-05-31). Amount allowed for the penalty: up to 10 units of account
(`uc`, cents). -/
def sancao409Admissivel (uc valor : Cents) : Bool := decide (0 ≤ valor ∧ valor ≤ 10 * uc)

/-- Source: DL 486/1999 [anexo] art. 409 n.º 2 (vigor 2017-05-31). Enforced collection follows if the penalty is not paid in 10
business days from notification. -/
def cobrancaCoerciva (C : Cal) (notificacao : Nat) (pagamento : Option Nat) (t : Nat) : Bool :=
  decide (diasUteis C notificacao 10 < t) &&
    !(match pagamento with
      | some p => decide (p ≤ diasUteis C notificacao 10)
      | none => false)

/-! ## Art. 412 — precautionary measures -/

inductive MedidaCautelar where
  /-- a) Preventive suspension; the flag says whether it is total (all the activities or functions). -/
  | suspensao (total : Bool)
  /-- b) Conditions on the exercise of functions or activities. -/
  | condicoes
  /-- c) Seizure and freezing of values, wherever they are. -/
  | apreensao
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 412 n.º 1 (vigor 2022-01-01). A measure may be ordered when necessary for the
investigation, for the defence of the market or for the protection of investors. -/
def podeDeterminar (instrucao defesaMercado tutelaInvestidores : Bool) : Bool :=
  instrucao || defesaMercado || tutelaInvestidores

/-- Source: DL 486/1999 [anexo] art. 412 n.º 2 (vigor 2022-01-01). Whether a measure ordered on `determinacao` is in force on
day `t`: until revoked by the CMVM or a court (a), until an accessory sanction of equivalent effect starts to be served
(b), and for no more than five years (c). -/
def vigora (determinacao : Date) (revogacao inicioSancaoEquivalente : Option Date) (t : Date) : Bool :=
  decide (determinacao ≤ t) && decide (t ≤ addYears determinacao 5) &&
    (match revogacao with
      | some r => decide (t < r)
      | none => true) &&
    (match inicioSancaoEquivalente with
      | some s => decide (t < s)
      | none => true)

/-- Source: DL 486/1999 [anexo] art. 412 n.º 3 (vigor 2022-01-01). Only the decision of preventive suspension may be published
under this article. -/
def podePublicar : MedidaCautelar → Bool
  | .suspensao _ => true
  | _ => false

/-- Source: DL 486/1999 [anexo] art. 412 n.º 4 (vigor 2022-01-01). Time of the accessory sanction still to be served: a *total*
preventive suspension is deducted in full when the accused is sentenced, in the same case, to a ban from the same
activities or functions. `sancao` and `duracao` (of the measure) in the same unit. -/
def porCumprir (m : MedidaCautelar) (mesmoProcessoEAtividades : Bool) (sancao duracao : Nat) : Nat :=
  match m with
  | .suspensao true => if mesmoProcessoEAtividades then sancao - duracao else sancao
  | _ => sancao

/-- Cliff at "total": a suspension kept for the whole five years leaves nothing to serve of any ban within the ordinary
five-year limit of art. 404 n.º 2 a), while the same time under a partial suspension counts for nothing under this
article, even if the ban is from exactly the suspended activity. -/
theorem desconto_total_ou_nada (dmg ps : Bool) (hd : (dmg && ps) = false) (s : Nat)
    (hs : s ≤ coimaAccessoryMax false dmg ps) :
    porCumprir (.suspensao true) true s 60 = 0 ∧ porCumprir (.suspensao false) true s 60 = s := by
  simp [coimaAccessoryMax, hd] at hs
  simp only [porCumprir, if_true, and_true]
  omega

/-! ## Art. 412-A — interlocutory appeals -/

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 3 (vigor 2022-01-01). Decisions that, when only preparing the final decision, are
deemed not to conflict with rights or interests. -/
inductive Preparatoria where
  | provaAProduzir
  | prorrogacaoPrazoDefesa
  | confiancaDoProcesso
  | conexaoDeProcessos
  deriving DecidableEq, Repr

structure DecisaoInterlocutoria where
  /-- Taken by the CMVM in the course of the case and addressed to the accused or to the appellant. -/
  dirigidaAoRecorrente : Bool
  /-- Meant only to prepare the final decision (closure or fine). -/
  apenasPreparatoria : Bool
  /-- One of the matters of n.º 3, if any. -/
  materia : Option Preparatoria
  /-- It conflicts with the rights or interests of persons (judgment, outside n.º 3). -/
  colideComDireitos : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 1, 2 and 3 (vigor 2022-01-01). Whether the decision can be challenged in court:
yes, unless it only prepares the final decision and does not conflict with rights or interests, which is always so for
the matters of n.º 3. -/
def impugnavel (d : DecisaoInterlocutoria) : Bool :=
  d.dirigidaAoRecorrente &&
    !(d.apenasPreparatoria && (d.materia.isSome || !d.colideComDireitos))

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 4 (vigor 2022-01-01). The appeal must be lodged within 10 business days (the text
does not name the starting event; `inicio` is the day the decision is known to the appellant). -/
def recursoEmTempo (C : Cal) (inicio interposicao : Nat) : Bool := decide (interposicao ≤ diasUteis C inicio 10)

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 5 (vigor 2022-01-01). Last day for the CMVM to send the appeal and relevant
documents to the Ministério Público: 10 business days from receiving it. -/
def fimRemessaMP (C : Cal) (rececao : Nat) : Nat := diasUteis C rececao 10

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 6 (vigor 2022-01-01). The court decides by order, without a hearing, except for
precautionary measures when a hearing is needed to produce evidence. -/
def decidePorDespacho (medidaCautelar necessariaAudiencia : Bool) : Bool := !(medidaCautelar && necessariaAudiencia)

/-- Source: DL 486/1999 [anexo] art. 412-A n.º 7 (vigor 2022-01-01). Penalty fee allowed (cents): up to 10 units of account, by
reasoned decision of the judge, only when the appeal is manifestly inadmissible. -/
def taxaSancionatoriaAdmissivel (uc valor : Cents) (manifestaInadmissibilidade fundamentada : Bool) : Bool :=
  decide (valor = 0) ||
    (manifestaInadmissibilidade && fundamentada && decide (0 ≤ valor ∧ valor ≤ 10 * uc))

/-! ## Art. 414-B — costs -/

/-- Source: DL 486/1999 [anexo] art. 414-B n.º 4 (vigor 1900-01-01). Costs of the case in tenths of a unit of account, for a file
of `folhas` sheets: half a unit for the first 100 sheets or fraction, and one tenth for each later set of 25 sheets or
fraction. -/
def custasDecimosUC (folhas : Nat) : Nat :=
  if folhas = 0 then 0 else 5 + (folhas - 100 + 24) / 25

/-- Source: DL 486/1999 [anexo] art. 414-B n.º 1 and 5 (vigor 1900-01-01). Costs due: only if somebody is convicted, and never in
the "processo sumaríssimo". `condenados`: number of accused convicted. -/
def custasDevidas (sumarissimo : Bool) (condenados folhas : Nat) : Nat :=
  if sumarissimo || condenados == 0 then 0 else custasDecimosUC folhas

/-- Source: DL 486/1999 [anexo] art. 414-B n.º 2 (vigor 1900-01-01). Share of one accused, as an exact fraction (numerator in
tenths of a unit of account, denominator): equal parts among those convicted, nothing for those acquitted. The text has
no rounding rule. -/
def quota (sumarissimo condenado : Bool) (condenados folhas : Nat) : Nat × Nat :=
  if condenado then (custasDevidas sumarissimo condenados folhas, condenados) else (0, 1)

/-- The tariff never falls as the file grows. -/
theorem custas_mono {m n : Nat} (h : m ≤ n) : custasDecimosUC m ≤ custasDecimosUC n := by
  unfold custasDecimosUC
  split <;> split <;> omega

/-! ## Art. 422 — publication of decisions -/

/-- Source: DL 486/1999 [anexo] art. 422 n.º 1 (vigor 2017-05-31). A CMVM decision convicting of a "grave" or "muito grave"
offence is published once the period for judicial challenge has passed, even if a challenge was filed. -/
def deveDivulgar (g : Sev) (prazoImpugnacaoDecorrido : Bool) : Bool :=
  (g == .grave || g == .muitoGrave) && prazoImpugnacaoDecorrido

/-- Source: DL 486/1999 [anexo] art. 422 n.º 1 (vigor 2017-05-31). The published text is complete when it is the full decision or
an extract with at least the identity of the agent, the legal type breached and the nature of the offence, and in either
case mentions a pending challenge. -/
def divulgacaoCompleta (integra identidade tipoLegal natureza impugnada mencionaImpugnacao : Bool) : Bool :=
  (integra || (identidade && tipoLegal && natureza)) && (!impugnada || mencionaImpugnacao)

/-- Source: DL 486/1999 [anexo] art. 422 n.º 2 and 5 (vigor 2017-05-31). Court decisions that must be published in the same way:
those that confirm, change or revoke the conviction by the CMVM or by the court of first instance, and those on crimes
against the market, final or not. -/
def decisaoJudicialDivulgada (confirmaAlteraOuRevoga crimeContraOMercado : Bool) : Bool :=
  confirmaAlteraOuRevoga || crimeContraOMercado

/-- Grounds of n.º 3. -/
structure Fundamentos422 where
  sumarissimo : Bool
  sancaoSuspensa : Bool
  ilicitudeECulpaDiminutas : Bool
  /-- b) Publication may jeopardise a criminal investigation under way. -/
  investigacaoCriminal : Bool
  /-- c) The CMVM considers it contrary to investors' interests, seriously harmful to the markets or manifestly
  disproportionate. -/
  danoDesproporcionado : Bool
  deriving DecidableEq, Repr

/-- Source: DL 486/1999 [anexo] art. 422 n.º 3 a) (vigor 2017-05-31). Ground a): in a sumaríssimo process, suspension of the
sanction; and, besides those cases, slight unlawfulness and guilt. -/
def fundamentoA (f : Fundamentos422) : Bool := (f.sumarissimo && f.sancaoSuspensa) || f.ilicitudeECulpaDiminutas

/-- Source: DL 486/1999 [anexo] art. 422 n.º 3 (vigor 2017-05-31). The CMVM may delay publication or publish anonymously. -/
def podeDiferirOuAnonimizar (f : Fundamentos422) : Bool :=
  fundamentoA f || f.investigacaoCriminal || f.danoDesproporcionado

/-- Source: DL 486/1999 [anexo] art. 422 n.º 4 (vigor 2017-05-31). The CMVM may withhold publication only in the cases of a) and
c), when it considers anonymity or delay insufficient. -/
def podeNaoDivulgar (f : Fundamentos422) (anonimatoOuDiferimentoInsuficiente : Bool) : Bool :=
  (fundamentoA f || f.danoDesproporcionado) && anonimatoOuDiferimentoInsuficiente

/-- A criminal investigation alone can delay publication but never suppress it. -/
theorem investigacao_so_difere (i : Bool) :
    podeDiferirOuAnonimizar ⟨false, false, false, true, false⟩ = true ∧
    podeNaoDivulgar ⟨false, false, false, true, false⟩ i = false := by
  cases i <;> decide

/-- Source: DL 486/1999 [anexo] art. 422 n.º 6 (vigor 2017-05-31). Last day on which the published information stays available:
five years from the date on which the conviction becomes final or, if an accessory sanction of longer duration was
applied (`sancao`, months), the end of its service (`termoCumprimento`). -/
def disponivelAte (definitiva : Date) (sancao : Option Nat) (termoCumprimento : Date) : Date :=
  match sancao with
  | some m => if 60 < m then termoCumprimento else addYears definitiva 5
  | none => addYears definitiva 5

/-- End of service of a ban of `sancao` months that runs from the final decision (art. 404 n.º 2), after deducting a total
preventive suspension of `susp` months (art. 412 n.º 4). -/
def termoBan (definitiva : Date) (sancao susp : Nat) : Date :=
  addMonths definitiva (porCumprir (.suspensao true) true sancao susp)

/-- FINDING (longer sanction, shorter publication; depends on reading "duração" as the duration
imposed). Take any final date, a ban longer than five years and a total suspension long enough to
leave less than five years to serve. The decision then stays online for less time than that of a
person with no accessory sanction, or with one of at most five years. -/
theorem divulgacao_mais_curta (d : Date) (m susp m' : Nat) (t' : Date) (hm : 60 < m) (hs : m < susp + 60)
    (hm' : m' ≤ 60) :
    disponivelAte d (some m) (termoBan d m susp) < disponivelAte d none t' ∧
    disponivelAte d (some m) (termoBan d m susp) < disponivelAte d (some m') t' := by
  have h : termoBan d m susp < addYears d 5 := addMonths_strict d (by simp only [porCumprir, if_true]; omega)
  simp only [disponivelAte, hm, if_true, Nat.not_lt.mpr hm', if_false]
  exact ⟨h, h⟩

/-- The case is possible within the legal limits: a doubled ban of 72 months (art. 404 n.º 3 allows up to 120) after a
suspension of 36 months (art. 412 n.º 2 c) allows up to 60) ends three years after the final decision, instead of five. -/
theorem divulgacao_mais_curta_exemplo :
    72 ≤ coimaAccessoryMax false true true ∧ 36 ≤ 60 ∧
    disponivelAte ⟨2026, 1, 15⟩ (some 72) (termoBan ⟨2026, 1, 15⟩ 72 36) = ⟨2029, 1, 15⟩ ∧
    disponivelAte ⟨2026, 1, 15⟩ (some 60) (termoBan ⟨2026, 1, 15⟩ 60 36) = ⟨2031, 1, 15⟩ := by decide

/-- Reading that avoids the anomaly: the longer period only ever extends the five years. -/
def disponivelAteCorrigida (definitiva : Date) (sancao : Option Nat) (termoCumprimento : Date) : Date :=
  maisTarde (addYears definitiva 5) (disponivelAte definitiva sancao termoCumprimento)

theorem leitura_corrigida (d : Date) (s : Option Nat) (t : Date) :
    addYears d 5 ≤ disponivelAteCorrigida d s t := by
  unfold disponivelAteCorrigida maisTarde
  split
  · assumption
  · exact Nat.le_refl _

/-- The exception needs a sanction above five years, which by art. 404 n.ºs 2–3 exists only for a repeated, wilful "muito
grave" offence; for every other ban the information is available for exactly five years. -/
theorem excecao_so_com_duplicacao (tb dmg ps : Bool) (d t : Date) (m : Nat)
    (hm : m ≤ coimaAccessoryMax tb dmg ps) (h : (tb || !(dmg && ps)) = true) :
    disponivelAte d (some m) t = addYears d 5 := by
  have : m ≤ 60 := by
    cases tb <;> cases dmg <;> cases ps <;> simp_all [coimaAccessoryMax] <;> omega
  simp [disponivelAte, Nat.not_lt.mpr this]

end Law.Acts.DL_486_1999.P005
