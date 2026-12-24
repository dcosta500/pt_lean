import Law.Prazos.Counting
import Law.Publico.Contratos

/-!
# DL 18/2008 and Código dos Contratos Públicos (CCP): batch 001

## Formalized
* DL 18/2008 [decreto]: arts. 3, 9, 10, 11, 18.
* CCP [anexo], who is bound and which contracts are in scope: arts. 2, 5-A, 7, 10, 11, 13, 14.
* CCP [anexo], choice of procedure: arts. 24, 25, 31.
* CCP [anexo], preparation of the procedure: arts. 34, 35, 35-B, 35-C, 36, 43, 46-A, 48.

## Modelling choices
* Money is `Nat` cents, as in `Law.Publico.Contratos`, whose thresholds (474.º n.º 3) and value table (19.º to 21.º)
  are reused. Percentages are exact integer inequalities. An average over three years is replaced by the sum over
  the same three years: the ratio is the same.
* Facts left to judgment (urgency, "controlo de gestão", "razões de interesse público relevante") are `Bool` inputs.
* "Nomeadamente" and "designadamente" lists keep an open case (`outra`) where the list decides the result.
* Periods in days of the formation stage are counted with `Law.Prazos.cpaEnd` (470.º n.º 1 of the CCP refers to
  87.º of the CPA: Saturdays, Sundays and holidays do not count). Their ends are day numbers (`Date.toDays`).
  Periods in months use `Law.Prazos.addMonths` (corresponding day), without transfer to a business
  day: 24.º n.º 2 b) and n.º 13 and 25.º are for decisions of the contracting entity itself, and not
  for acts before a service (CPA 87.º f)). If the transfer applied, a decision on the first working
  day after an end on a closed day would still be in time.
* 470.º n.º 1 covers «Os prazos referidos no presente Código relativos aos procedimentos de formação
  de contratos». By n.º 3 those «para a apresentação das propostas, das candidaturas e das soluções
  são contínuos»: here they are inputs (the end of the period), and the days of delay added to them
  by 10.º n.º 3 [decreto] are calendar days.
* The six months of 24.º n.º 2 b) are not «mais de seis meses» (CPA 87.º d)), so to the letter the
  weekends and holidays would suspend them too. The CPA does not say how in a period of months;
  `addMonths` gives the earliest end. The year of 24.º n.º 13 and the three years of 25.º include
  them.
* The 90 days of 35.º-B n.º 3 come before any procedure to form a contract; they are an
  administrative period, so 87.º of the CPA gives the same count. The 30 and 90 days of 35.º-C are
  how long a trial lasts, compared as given.
* 43.º n.º 10 b) and c): the five days after the notice of the court are counted by a parameter
  (`fimJudicial`). To the letter 470.º n.º 1 includes them (`cpaEnd C false`); as periods for an act
  in court they would follow the procedural law.
* A contract term is a `Duracao` (complete months plus remaining days), so "inferior a um ano" and "superior a três
  anos" are decided exactly.

## Readings
* 5.º-A n.º 2: between two bodies controlled by the same entity, conditions a) to c) of n.º 1 are tested on the body
  that receives the contract, and the awarding body must itself be under "controlo análogo". When the controlled body
  awards to its controller, they are tested on the controlled body.
* 5.º-A n.º 5 c): the 20 % is measured over all the cooperating entities together. `cooperacao_cada_uma` and
  `cooperacao_leituras_diferem` compare this with a test made entity by entity.
* 11.º n.º 1 b): social services of anexo ix are tested only against their own limit (subalínea v)), not also as
  "aquisição de serviços" (subalínea iv)). `art11_leituras_servicos_sociais` gives the band where this matters.
* 13.º n.º 3: the 80 % test is about the turnover of the "empresa associada", so it is asked only when the other party
  is one. Where the other party is a joint body, n.º 2 (three years) is asked instead, in alíneas c) and e) only, as
  it says. In the pooled calculation of n.º 6, a company less than three years old enters with its projections.
* 13.º n.º 2: "pelo menos, o mesmo período" is read as the same minimum of three years, not the whole life of the body.
* 13.º n.º 1 d) and 2.º n.º 2: alínea d) still names "alíneas a) ou b)" of 2.º n.º 2, but alínea b)
  is revoked, so only a) can be met. The reference points to the right place and the result does not
  change; alínea c) of the same number already names only a). 35.º n.º 2 says "anúncio de
  pré-informação" and is read as the notice of its own article.
* 24.º n.º 2 b): the six months start at the end of the submission period if nobody came forward,
  and at the exclusion decision if everybody was excluded. The decision does not come
  before that day nor the invitation before the decision, and both are within the six months; the
  same day is accepted, because the text does not exclude it. 24.º n.º 13: the year after the
  declaration is an end limit, so the ground is also available while the declaration is in force.
* 34.º n.º 1 a) "e cujo preço seja igual ou superior ao limiar": the relative clause qualifies the contracts, so the
  limit is applied to each contract; alínea b) says the total reaches the limit, and is applied to the total.
  `preInformacao_individual_implica_total` and `preInformacao_leituras_diferem` compare with a total for a).
* 35.º-C n.º 2 c): the 90 days are the limit of the whole test, extension included.
* 34.º n.º 1 a): services of anexo ix are «contratos de aquisição de serviços» too, with the limit
  of 474.º n.º 3 d) instead of b) or c) (`Categoria34.servicosSociaisOuEspecificos`).
* 46.º-A n.ºs 4 and 5: «O disposto nos números anteriores não prejudica a possibilidade» of
  contracts that combine «vários ou a totalidade dos lotes». Two readings (`Leitura46A`): the
  maximum of lots per tenderer also holds for the combined contract, whose conditions are added to
  it; or the combination, once foreseen with its criteria, is not bound by the maximum.
* 18.º n.º 2 [decreto]: "não sendo os mesmos aplicáveis aos contratos já celebrados" is read as: the repealed 260.º to 264.º of DL 59/99 no
  longer apply even to contracts already signed, except to conciliation proceedings pending on the day the repeal takes effect.
* 18.º n.º 1 [decreto]: six months after 2008-01-29 end on 2008-07-29, and the decree is in force from the next day.
* 3.º, 10.º and 11.º [decreto]: these periods are not in the Code, so 470.º n.º 1 does not name
  them. The three and five days are administrative periods, so they count business days under the
  CPA. For the «vinte e quatro horas» of 3.º n.º 2 there are two readings (`Leitura24`): one day, as
  87.º e) of the CPA says of a period of 24 hours, or 24 running hours. The second has only the
  letter («prazo máximo de vinte e quatro horas»). Código Civil 279.º d) also takes 24 hours as one
  day, but «em caso de dúvida»; that day would be continuous, without skipping the weekend.

## Findings
None.

## Left out
* 34.º n.º 8 (estimated prices follow 5.º of Directive 2014/24/UE) and the content of the other directives, of the model notices and of the "portaria" of 43.º n.º 7 (inputs only).
* 5.º, 12.º, 30.º-A, 33.º, 35.º-A, 43.º-A and 64.º, which belong to other batches or modules, except where an article here
  uses their result (then it is an input).
-/

namespace Law.Acts.DL_18_2008.P001

open Law.Prazos (Cal cpaEnd addC next addMonths)
open Law.Publico.Contratos (Entidade Tipo euThr admissible)

/-! ## Common tools -/

/-- "Maioria" or "mais de metade": strictly more than half. -/
def maioria (parte total : Nat) : Bool := decide (total < 2 * parte)

/-- `x` falls on or before the corresponding day `meses` months after `inicio`. -/
def ateMeses (inicio : Date) (meses : Nat) (x : Date) : Bool :=
  decide (x.toDays ≤ (addMonths inicio meses).toDays)

/-- A contract term: complete months and remaining days (fewer than a month). -/
structure Duracao where
  meses : Nat
  dias : Nat := 0
  deriving DecidableEq, Repr

def Duracao.inferiorAMeses (d : Duracao) (n : Nat) : Bool := decide (d.meses < n)
def Duracao.superiorAMeses (d : Duracao) (n : Nat) : Bool :=
  decide (n < d.meses ∨ (d.meses = n ∧ 0 < d.dias))

/-! ## DL 18/2008 [decreto] -/

/-- The two readings of the «vinte e quatro horas» of art. 3 n.º 2 [decreto]. -/
inductive Leitura24
  /-- 24 running hours -/
  | horasCorridas
  /-- one day, counted under the CPA (87.º c) and e)) -/
  | umDia
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [decreto] art. 3 n.º 2 (vigor 1900-01-01), with DL 4/2015 [anexo] art. 87 c)
and e) for `umDia`. Last minute of the 24 hours. Minute `m` is on the day number `m / 1440`. -/
def fimVinteQuatroHoras (C : Cal) : Leitura24 → Nat → Nat
  | .horasCorridas, envio => envio + 1440
  | .umDia, envio => 1440 * cpaEnd C false (envio / 1440) 1 + 1439

/-- Counting one day never gives an earlier end than the running hours. -/
theorem horasCorridas_le_umDia (C : Cal) (envio : Nat) :
    fimVinteQuatroHoras C .horasCorridas envio ≤ fimVinteQuatroHoras C .umDia envio := by
  have := Law.Prazos.cpa_ge_cont C (envio / 1440) 1
  simp only [fimVinteQuatroHoras]
  omega

/-- Source: DL 18/2008 [decreto] art. 3 n.º 1 e 2 (vigor 1900-01-01). Notices go electronically to
INCM, in the format of the DRE portal, and are published in real time (urgent open procedure) or
within 24 hours, counted as `leitura` says (DL 4/2015 [anexo] art. 87 for `umDia`). Instants are
minutes; `emTempoReal`: publication was made in real time. -/
def publicacaoAnuncioRegular (C : Cal) (leitura : Leitura24)
    (meiosEletronicos formatoDoPortal concursoPublicoUrgente emTempoReal : Bool)
    (envio publicacao : Nat) : Bool :=
  meiosEletronicos && formatoDoPortal && decide (envio ≤ publicacao) &&
    (if concursoPublicoUrgente then emTempoReal
      else decide (publicacao ≤ fimVinteQuatroHoras C leitura envio))

/-- Source: DL 18/2008 [decreto] art. 9 n.º 1 (vigor 2012-09-12). The contracting entity could allow paper documents in the "programa do procedimento" only until 31 October 2009. -/
def podeFixarSuportePapel (fixacaoNoPrograma : Date) : Bool := decide (fixacaoNoPrograma ≤ ⟨2009, 10, 31⟩)

inductive Documento9
  | proposta | candidatura | propostaVariante
  deriving DecidableEq, Repr

inductive Rotulo9
  | proposta | candidatura | propostaVarianteNumerada | outro
  deriving DecidableEq, Repr

/-- How the envelope arrived. Posting it is not enough: what counts is when and where it is received. -/
inductive Entrega9
  | direta | correioRegistado | outra
  deriving DecidableEq, Repr

structure Involucro where
  documento : Documento9
  opacoEFechado : Bool
  rotulo : Rotulo9
  /-- name of the tenderer or candidate, or of all members of the group -/
  nomesIndicados : Bool
  contratoDesignado : Bool
  entrega : Entrega9
  /-- instant of reception, in minutes -/
  recepcao : Nat
  noLocalFixado : Bool

/-- Source: DL 18/2008 [decreto] art. 9 n.º 2, 3 e 4 (vigor 2012-09-12). A paper envelope is in order when opaque, closed, correctly labelled, and received at the fixed place within the period. -/
def involucroRegular (i : Involucro) (fimDoPrazo : Nat) : Bool :=
  i.opacoEFechado && i.nomesIndicados && i.contratoDesignado &&
  (match i.documento, i.rotulo with
    | .proposta, .proposta => true
    | .candidatura, .candidatura => true
    | .propostaVariante, .propostaVarianteNumerada => true
    | _, _ => false) &&
  i.entrega != .outra && decide (i.recepcao ≤ fimDoPrazo) && i.noLocalFixado

/-- What the entity must record or hand over when it receives an envelope. -/
inductive Registo9
  | dataEHora | identidadeDeQuemEntregou | reciboDeEntrega
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [decreto] art. 9 n.º 5 (vigor 2012-09-12). Date and time are always recorded; a direct delivery also needs the identity of the deliverer and a receipt. -/
def registosDevidos : Entrega9 → List Registo9
  | .direta => [.dataEHora, .identidadeDeQuemEntregou, .reciboDeEntrega]
  | _ => [.dataEHora]

/-- A request for copies of the procedure documents. Days are day numbers. -/
structure PedidoDePecas where
  /-- paper documents are allowed under 9.º -/
  suportePapelAdmitido : Bool
  emTempoUtil : Bool
  /-- cost price paid in advance -/
  custoPagoPreviamente : Bool
  recepcao : Nat
  /-- the entity recorded the applicant's name and address (n.º 2) -/
  nomeEEnderecoRegistados : Bool
  /-- day the copies were handed over or sent, on paper or as a file; `none` if not yet -/
  entrega : Option Nat

def PedidoDePecas.temDireito (p : PedidoDePecas) : Bool :=
  p.suportePapelAdmitido && p.emTempoUtil && p.custoPagoPreviamente

/-- Source: DL 18/2008 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Last day to supply the copies: three days from the reception of the request, if it was timely and prepaid. -/
def limiteEntregaPecas (C : Cal) (p : PedidoDePecas) : Option Nat :=
  if p.temDireito then some (cpaEnd C false p.recepcao 3) else none

/-- Source: DL 18/2008 [decreto] art. 10 n.º 1, 2 e 3 (vigor 1900-01-01). Duties about the request
as seen on day `hoje`: copies between the reception of the request and the last day, and applicant
recorded. -/
def fornecimentoCumprido (C : Cal) (p : PedidoDePecas) (hoje : Nat) : Bool :=
  p.nomeEEnderecoRegistados &&
  match limiteEntregaPecas C p with
  | none => true
  | some limite =>
    match p.entrega with
    | some entregue => decide (p.recepcao ≤ entregue ∧ entregue ≤ limite)
    | none => decide (hoje ≤ limite)

/-- Source: DL 18/2008 [decreto] art. 10 n.º 3 (vigor 1900-01-01). If the copies are late and an interested party asks, the submission period grows by at least the days of delay; result: minimum extension in days. -/
def prorrogacaoMinima (C : Cal) (p : PedidoDePecas) (entregaEfetiva : Nat) (pedidaPelosInteressados : Bool) : Nat :=
  match limiteEntregaPecas C p with
  | some l => if pedidaPelosInteressados then entregaEfetiva - l else 0
  | none => 0

/-- Source: DL 18/2008 [decreto] art. 11 n.º 1 (vigor 2008-07-30). Where paper is allowed, every procedure except "ajuste directo" has a public session on the first business day after the submission period. -/
def diaDoActoPublico (C : Cal) (suportePapelAdmitido ajusteDirecto : Bool) (fimDoPrazo : Nat) : Option Nat :=
  if suportePapelAdmitido && !ajusteDirecto then some (next C.biz fimDoPrazo) else none

/-- Source: DL 18/2008 [decreto] art. 11 n.º 1 e 2 (vigor 2008-07-30). The session may be on the legal day or, for a justified reason, within the five following days, on a date set by the body competent to decide to contract. -/
def dataActoPublicoValida (C : Cal) (fimDoPrazo dia : Nat)
    (motivoJustificado decididaPeloOrgaoCompetente : Bool) : Bool :=
  let legal := next C.biz fimDoPrazo
  decide (dia = legal) ||
    (motivoJustificado && decididaPeloOrgaoCompetente && decide (legal < dia ∧ dia ≤ addC C.biz legal 5))

/-- Source: DL 18/2008 [decreto] art. 11 n.º 3 (vigor 2008-07-30). Duty that accompanies a change of the date: it is notified at once to everyone who acquired the procedure documents, and a copy of the decision is added to those documents. It is a duty on the entity; the text does not make the new date depend on it. -/
def deveresDaAlteracaoDeData (notificadaDeImediatoAosInteressados copiaJuntaAsPecas : Bool) : Bool :=
  notificadaDeImediatoAosInteressados && copiaJuntaAsPecas

inductive Presente11
  | concorrenteOuCandidato
  | representante (credenciado : Bool)
  | outroInteressado
  deriving DecidableEq, Repr

inductive Poder11
  | assistir
  | intervir
  /-- n.º 5: examine the documents, within the time set by the jury, and complain about the list -/
  | examinarEReclamar
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [decreto] art. 11 n.º 4 e 5 (vigor 2008-07-30). Any interested person may attend; only tenderers, candidates and their accredited representatives may intervene, examine the documents and complain. -/
def podeNoActoPublico : Presente11 → Poder11 → Bool
  | _, .assistir => true
  | .concorrenteOuCandidato, _ => true
  | .representante c, _ => c
  | .outroInteressado, _ => false

/-- Publication date of the decree, from its title in the DB ("Série I de 2008-01-29"). -/
def publicacao : Date := ⟨2008, 1, 29⟩

/-- Source: DL 18/2008 [decreto] art. 18 n.º 1 (vigor 1900-01-01). The decree enters into force six months after publication: the day after the six months end. -/
def entradaEmVigor : Date := (addMonths publicacao 6).addDays 1

/-- Source: DL 18/2008 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The repeal of 260.º to 264.º of DL 59/99 takes effect on the day after publication. -/
def efeitosDaRevogacao : Date := publicacao.addDays 1

/-- Source: DL 18/2008 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Do 260.º to 264.º of DL 59/99 still apply on day `hoje`? From the repeal on, only to conciliation proceedings already pending, even for contracts signed earlier.
`inicioConciliacao` is the start of a proceeding that has not ended, if there is one. -/
def conciliacaoAntigaAplicavel (hoje : Date) (inicioConciliacao : Option Date) : Bool :=
  decide (hoje < efeitosDaRevogacao) ||
    (match inicioConciliacao with
      | some i => decide (i < efeitosDaRevogacao)
      | none => false)

/-! ## CCP: contracting entities (2.º, 7.º, 14.º) -/

/-- An organ of administration, direction or supervision. -/
structure Orgao where
  titulares : Nat
  designados : Nat

/-- How a set of entities is linked to a body: funding, management control, appointments (direct or indirect). -/
structure Ligacao where
  financiamento : Nat
  financiamentoTotal : Nat
  controloDeGestao : Bool
  orgaos : List Orgao

/-- Any one of the three links is enough. -/
def Ligacao.suficiente (l : Ligacao) : Bool :=
  maioria l.financiamento l.financiamentoTotal || l.controloDeGestao ||
    l.orgaos.any (fun o => maioria o.designados o.titulares)

/-- 2.º n.º 1 a) to h). -/
inductive Enumerada
  | estado | regiaoAutonoma | autarquiaLocal | institutoPublico | entidadeAdministrativaIndependente
  | bancoDePortugal | fundacaoPublica | associacaoPublica
  deriving DecidableEq, Repr

structure Pessoa where
  enumerada : Option Enumerada
  associacao : Bool
  /-- one or more of its members are entities of n.º 1 a) to h) -/
  membroDoN1 : Bool
  ligacaoAosMembrosDoN1 : Ligacao
  /-- created specifically for needs of general interest -/
  criadaParaInteresseGeral : Bool
  /-- "sem caráter industrial ou comercial": not subject to competitive market logic (no profit aim, losses not borne) -/
  semCaraterIndustrialOuComercial : Bool
  /-- link to entities of n.º 1 or to other "organismos de direito público" -/
  ligacaoAoSetorPublico : Ligacao
  /-- one or more of its members are "organismos de direito público" -/
  membroOrganismo : Bool
  ligacaoAosMembrosOrganismos : Ligacao

/-- Source: DL 18/2008 [anexo] art. 2 n.º 1 (vigor 2026-10-01). The listed public entities, and associations that the listed members fund, control or staff by majority. -/
def entidadeN1 (p : Pessoa) : Bool :=
  p.enumerada.isSome || (p.associacao && p.membroDoN1 && p.ligacaoAosMembrosDoN1.suficiente)

/-- Source: DL 18/2008 [anexo] art. 2 n.º 2 a) (vigor 2026-10-01). "Organismo de direito público": general-interest purpose without industrial or commercial character, and one link of majority or control to the public sector. -/
def organismoDireitoPublico (p : Pessoa) : Bool :=
  p.criadaParaInteresseGeral && p.semCaraterIndustrialOuComercial && p.ligacaoAoSetorPublico.suficiente

/-- Source: DL 18/2008 [anexo] art. 2 n.º 2 d) (vigor 2026-10-01). Associations that their "organismos de direito público" members fund, control or staff by majority. -/
def associacaoDeOrganismos (p : Pessoa) : Bool :=
  p.associacao && p.membroOrganismo && p.ligacaoAosMembrosOrganismos.suficiente

/-- Source: DL 18/2008 [anexo] art. 2 n.º 1 e 2 (vigor 2026-10-01). Contracting entities of this article; n.º 2 b) and c) and n.º 3 are revoked. -/
def entidadeAdjudicante2 (p : Pessoa) : Bool :=
  entidadeN1 p || organismoDireitoPublico p || associacaoDeOrganismos p

/-- Ways to hold a dominant influence (the statutory list is open: "nomeadamente"). -/
structure Influencia where
  capital : Nat
  capitalTotal : Nat
  votos : Nat
  votosTotal : Nat
  controloDeGestao : Bool
  /-- organs whose members it may appoint, directly or indirectly -/
  orgaos : List Orgao
  outra : Bool

/-- Source: DL 18/2008 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Dominant influence: majority of capital or votes, management control, or the right to appoint the majority of an organ, among others. -/
def Influencia.dominante (i : Influencia) : Bool :=
  maioria i.capital i.capitalTotal || maioria i.votos i.votosTotal || i.controloDeGestao ||
    i.orgaos.any (fun o => maioria o.designados o.titulares) || i.outra

structure PessoaSetorial where
  /-- carries out one or more activities in water, energy, transport or postal services -/
  exerceAtividadeNosSetores : Bool
  /-- influence that a contracting entity of 2.º can have on it, directly or indirectly -/
  influenciaDeEntidadeDo2 : Influencia
  direitosEspeciaisOuExclusivos : Bool
  /-- those rights were granted in a procedure with international publicity -/
  atribuidosComPublicidadeInternacional : Bool
  /-- b) i): the rights reserve sector activities to it, alone or with others -/
  reservamAtividadeNosSetores : Bool
  /-- b) ii) -/
  afetamSubstancialmenteTerceiros : Bool
  /-- c): formed only by entities of alíneas a) and b) -/
  constituidaSoPorEntidadesAB : Bool
  ligacaoAEntidadesAB : Ligacao
  /-- c): meant for the joint exercise of a sector activity -/
  exercicioEmComumNosSetores : Bool

/-- Source: DL 18/2008 [anexo] art. 7 n.º 1 a) (vigor 1900-01-01). Sector operators outside 2.º that an entity of 2.º can dominate, even if industrial or commercial. -/
def setorialA (p : Pessoa) (s : PessoaSetorial) : Bool :=
  !entidadeAdjudicante2 p && s.exerceAtividadeNosSetores && s.influenciaDeEntidadeDo2.dominante

/-- Source: DL 18/2008 [anexo] art. 7 n.º 1 b) (vigor 1900-01-01). Holders outside 2.º of special or exclusive rights, not granted with international publicity, that reserve the activity and substantially affect others. -/
def setorialB (p : Pessoa) (s : PessoaSetorial) : Bool :=
  !entidadeAdjudicante2 p && s.direitosEspeciaisOuExclusivos && !s.atribuidosComPublicidadeInternacional &&
    s.reservamAtividadeNosSetores && s.afetamSubstancialmenteTerceiros

/-- Source: DL 18/2008 [anexo] art. 7 n.º 1 c) (vigor 1900-01-01). Joint bodies of the entities of a) and b), for the joint exercise of a sector activity. -/
def setorialC (s : PessoaSetorial) : Bool :=
  (s.constituidaSoPorEntidadesAB || s.ligacaoAEntidadesAB.suficiente) && s.exercicioEmComumNosSetores

/-- Source: DL 18/2008 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Contracting entities of the special sectors. -/
def entidadeAdjudicante7 (p : Pessoa) (s : PessoaSetorial) : Bool :=
  setorialA p s || setorialB p s || setorialC s

/-- Source: DL 18/2008 [anexo] art. 14 (vigor 2018-01-01). "Empresa associada": accounts consolidated with those of the contracting entity; if the entity is outside Directive 2013/34/UE, dominance in either direction or common dominance by a third entity. -/
def empresaAssociada (contasConsolidadas adjudicanteAbrangidaPelaDiretiva : Bool)
    (daAdjudicanteSobreEla delaSobreAAdjudicante deTerceiroSobreEla deTerceiroSobreAAdjudicante : Influencia) : Bool :=
  contasConsolidadas ||
    (!adjudicanteAbrangidaPelaDiretiva &&
      (daAdjudicanteSobreEla.dominante || delaSobreAAdjudicante.dominante ||
        (deTerceiroSobreEla.dominante && deTerceiroSobreAAdjudicante.dominante)))

/-! ## CCP: activity percentages, in-house contracts and cooperation (5.º-A) -/

/-- Turnover, or another activity measure such as costs: the relevant part and the total. -/
structure Volume where
  parte : Nat
  total : Nat
  deriving DecidableEq, Repr

def Volume.mais (a b : Volume) : Volume := ⟨a.parte + b.parte, a.total + b.total⟩
def somaVolumes (l : List Volume) : Volume := l.foldr Volume.mais ⟨0, 0⟩

/-- "mais de 80 %" (5.º-A n.º 1 b)). -/
def maisDe80 (v : Volume) : Bool := decide (80 * v.total < 100 * v.parte)
/-- "pelo menos, 80 %" (13.º n.º 3). -/
def peloMenos80 (v : Volume) : Bool := decide (80 * v.total ≤ 100 * v.parte ∧ 0 < v.total)
/-- "20 % ou mais" (5.º-A n.º 5 c)); an entity with no such activity does not reach it. -/
def vinteOuMais (v : Volume) : Bool := decide (20 * v.total ≤ 100 * v.parte ∧ 0 < v.total)

/-- Activity of a body: its three previous years, or the projection if it has not completed three years. -/
structure Atividade where
  anosConcluidos : Nat
  ano1 : Volume
  ano2 : Volume
  ano3 : Volume
  projecao : Volume

/-- Source: DL 18/2008 [anexo] art. 5-A n.º 6 (vigor 2026-10-01). The percentages use the average of the three previous years or, without three completed years of activity, the projected activity. -/
def Atividade.base (a : Atividade) : Volume :=
  if 3 ≤ a.anosConcluidos then somaVolumes [a.ano1, a.ano2, a.ano3] else a.projecao

inductive Controlo
  /-- n.º 3: one entity can decisively influence strategic goals and relevant decisions -/
  | isolado (influenciaDecisiva : Bool)
  /-- n.º 4 a), b), c) -/
  | conjunto (representantesDeTodas influenciaDecisivaConjunta semInteressesContrarios : Bool)

/-- Source: DL 18/2008 [anexo] art. 5-A n.º 3 e 4 (vigor 2026-10-01). "Controlo análogo", alone or jointly; joint control needs all three conditions. -/
def Controlo.analogo : Controlo → Bool
  | .isolado i => i
  | .conjunto r i s => r && i && s

structure Controlada where
  controlo : Controlo
  /-- `parte`: functions entrusted by the controlling entity or entities, or by other bodies they control -/
  atividade : Atividade
  /-- direct private participation in its capital, in cents -/
  capitalPrivadoDireto : Nat

/-- Source: DL 18/2008 [anexo] art. 5-A n.º 1 (vigor 2026-10-01). The three cumulative conditions: "controlo análogo", more than 80 % of activity for the controllers, and no direct private capital. -/
def Controlada.cumpre (c : Controlada) : Bool :=
  c.controlo.analogo && maisDe80 c.atividade.base && c.capitalPrivadoDireto == 0

inductive ContratoInterno
  /-- n.º 1 -/
  | aControlada (adjudicataria : Controlada)
  /-- n.º 2, first part: both are controlled by the same contracting entity
  (`mesmaControladora`) -/
  | entreControladas (adjudicante adjudicataria : Controlada) (mesmaControladora : Bool)
  /-- n.º 2, second part: the controlled body awards to its controller -/
  | aControladora (adjudicante : Controlada)
  /-- n.º 5: only between contracting entities -/
  | cooperacao (exclusivamenteEntreAdjudicantes tarefasPublicasConexas soInteressePublico : Bool)
      (mercadoLivre : List Atividade)

/-- Source: DL 18/2008 [anexo] art. 5-A n.º 1, 2 e 5 (vigor 2026-10-01). Is the contract outside "parte ii", whatever its object? In-house awards, and cooperation with less than 20 % of the activities on the open market. -/
def foraDaParteII5A : ContratoInterno → Bool
  | .aControlada c => c.cumpre
  | .entreControladas a b mesma => mesma && a.controlo.analogo && b.cumpre
  | .aControladora c => c.cumpre
  | .cooperacao e t i m => e && t && i && !vinteOuMais (somaVolumes (m.map Atividade.base))

structure Regime5A where
  parteIIAfastada : Bool
  principiosGeraisAplicaveis : Bool
  publicitarNoPortal : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 5-A n.º 7 (vigor 2026-10-01). Contracts outside "parte ii" by this article still obey the general principles and must be published on the public contracts portal; `none` when the article does not apply. -/
def regime5A (c : ContratoInterno) : Option Regime5A :=
  if foraDaParteII5A c then some ⟨true, true, true⟩ else none

/-- If every cooperating entity is below 20 %, all of them together are too. -/
theorem cooperacao_cada_uma (l : List Volume) (hp : ∀ v ∈ l, v.parte ≤ v.total)
    (h : ∀ v ∈ l, vinteOuMais v = false) : vinteOuMais (somaVolumes l) = false := by
  have key : 100 * (somaVolumes l).parte < 20 * (somaVolumes l).total ∨
      ((somaVolumes l).parte = 0 ∧ (somaVolumes l).total = 0) := by
    induction l with
    | nil => right; exact ⟨rfl, rfl⟩
    | cons v l ih =>
      have ih := ih (fun w hw => hp w (List.mem_cons_of_mem _ hw)) (fun w hw => h w (List.mem_cons_of_mem _ hw))
      have hv := h v List.mem_cons_self
      have hpv := hp v List.mem_cons_self
      simp only [vinteOuMais, decide_eq_false_iff_not] at hv
      simp only [somaVolumes, List.foldr_cons, Volume.mais] at *
      omega
  simp only [vinteOuMais, decide_eq_false_iff_not]
  omega

/-- The converse fails: one partner may sell half of its activity on the market if the others are large enough. -/
theorem cooperacao_leituras_diferem :
    vinteOuMais (somaVolumes [⟨50, 100⟩, ⟨0, 900⟩]) = false ∧ vinteOuMais ⟨50, 100⟩ = true := by decide

/-! ## CCP: special sectors (10.º, 11.º, 13.º) -/

/-- Source: DL 18/2008 [anexo] art. 10 n.º 1 (vigor 2018-01-01). Feeding an electricity or drinking-water network is not a sector activity when production serves another activity, supply depends only on own consumption, and at most 30 % of output is fed in.
Output over the last three years, the current one included: `parte` fed into the network, `total` produced. -/
def excetuadaEletricidadeAgua (necessariaAOutraAtividade dependeSoDoConsumoProprio : Bool) (a1 a2 a3 : Volume) : Bool :=
  let v := somaVolumes [a1, a2, a3]
  necessariaAOutraAtividade && dependeSoDoConsumoProprio && decide (100 * v.parte ≤ 30 * v.total)

/-- Source: DL 18/2008 [anexo] art. 10 n.º 2 (vigor 2018-01-01). Same for gas or heating fuel: production is the unavoidable result of another activity, supply only makes it more economical, and it is at most 20 % of turnover.
Turnover over the last three years, the current one included. -/
def excetuadaGasCombustivel (consequenciaInevitavelDeOutraAtividade soExploracaoMaisEconomica : Bool)
    (a1 a2 a3 : Volume) : Bool :=
  let v := somaVolumes [a1, a2, a3]
  consequenciaInevitavelDeOutraAtividade && soExploracaoMaisEconomica && decide (100 * v.parte ≤ 20 * v.total)

inductive Prestacao11
  | empreitada | concessaoObras | concessaoServicos | bensOuServicos
  /-- social or other specific services of anexo ix -/
  | servicosSociais
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 11 n.º 1 b) (vigor 2026-10-01). Value test per type, with the limits of 474.º n.º 4: works 5 404 000 €, goods and services 432 000 €, social services 1 000 000 €; concessions at any value. -/
def atingeLimiarSetorial (valor : Nat) : Prestacao11 → Bool
  | .empreitada => decide (540400000 ≤ valor)
  | .concessaoObras | .concessaoServicos => true
  | .bensOuServicos => decide (Law.Publico.Contratos.euThrSectorBens ≤ valor)
  | .servicosSociais => decide (100000000 ≤ valor)

structure Contrato11 where
  /-- awarded by an entity of 7.º n.º 1 -/
  porEntidadeDo7 : Bool
  /-- made in the exercise of one of its sector activities -/
  noAmbitoDosSetores : Bool
  valor : Nat
  /-- types whose typical services the object includes -/
  prestacoes : List Prestacao11
  /-- n.º 2 a) -/
  servicoFinanceiroDoBancoDePortugal : Bool
  /-- n.º 2 b): broadcasting programmes or air time -/
  programasOuTemposDeEmissao : Bool
  /-- n.º 3: the entity has an activity in the water sector -/
  entidadeNoSetorDaAgua : Bool
  /-- n.º 3 a): hydraulic engineering, irrigation or drainage project -/
  projetoHidraulicoIrrigacaoDrenagem : Bool
  aguaPotavel : Nat
  aguaTotal : Nat

/-- Source: DL 18/2008 [anexo] art. 11 n.º 1 (vigor 2026-10-01). "Parte ii" applies to sector contracts of entities of 7.º n.º 1 whose object reaches the limit of its type. -/
def parteII_11_1 (c : Contrato11) : Bool :=
  c.porEntidadeDo7 && c.noAmbitoDosSetores && c.prestacoes.any (atingeLimiarSetorial c.valor)

/-- Source: DL 18/2008 [anexo] art. 11 n.º 2 (vigor 2026-10-01). For any contracting entity: sector contracts for financial services of Banco de Portugal, or for broadcasting programmes or air time. -/
def parteII_11_2 (c : Contrato11) : Bool :=
  c.noAmbitoDosSetores && (c.servicoFinanceiroDoBancoDePortugal || c.programasOuTemposDeEmissao)

/-- Source: DL 18/2008 [anexo] art. 11 n.º 3 (vigor 2026-10-01). Always, for entities of 7.º in the water sector: hydraulic, irrigation or drainage projects where drinking water is more than 20 % of the water supplied. -/
def parteII_11_3 (c : Contrato11) : Bool :=
  c.porEntidadeDo7 && c.entidadeNoSetorDaAgua && c.projetoHidraulicoIrrigacaoDrenagem &&
    decide (20 * c.aguaTotal < 100 * c.aguaPotavel)

/-- Source: DL 18/2008 [anexo] art. 11 n.º 1, 2 e 3 (vigor 2026-10-01). Scope of "parte ii" in the special sectors, before the exclusions of 13.º. -/
def parteIIAplicavel11 (c : Contrato11) : Bool := parteII_11_1 c || parteII_11_2 c || parteII_11_3 c

/-- If social services also counted as "aquisição de serviços" (subalínea iv)), the result would change exactly for values from 432 000 € to just under 1 000 000 €, and subalínea v) would never matter. -/
theorem art11_leituras_servicos_sociais (v : Nat) :
    ((atingeLimiarSetorial v .servicosSociais || atingeLimiarSetorial v .bensOuServicos) ≠
        atingeLimiarSetorial v .servicosSociais ↔ 43200000 ≤ v ∧ v < 100000000) ∧
    (atingeLimiarSetorial v .servicosSociais = true → atingeLimiarSetorial v .bensOuServicos = true) := by
  simp only [atingeLimiarSetorial, Law.Publico.Contratos.euThrSectorBens]
  constructor
  · by_cases h1 : 100000000 ≤ v <;> by_cases h2 : 43200000 ≤ v <;> simp [h1, h2] <;> omega
  · simp only [decide_eq_true_eq]; omega

/-- Turnover of an associated company in works, goods or services, as the case may be. `parte`: from works, supplies or services to the contracting entity or to other companies associated with it. -/
structure Associada where
  anosDesdeAConstituicao : Nat
  ano1 : Volume
  ano2 : Volume
  ano3 : Volume
  /-- n.º 3, company under three years old: it shows that its turnover is credible, for instance by projections -/
  volumeCredivel : Bool
  /-- n.º 5: after a reorganisation the figures are not available or no longer relevant -/
  dadosIndisponiveisPorReorganizacao : Bool
  /-- activity projected for the coming years -/
  projecao : Volume

/-- Source: DL 18/2008 [anexo] art. 13 n.º 4 e 5 (vigor 2026-10-01). Figures for the percentage: the three previous years, or the projections when a reorganisation made those figures unavailable or irrelevant (or the company is younger). -/
def Associada.base (a : Associada) : Volume :=
  if a.anosDesdeAConstituicao < 3 || a.dadosIndisponiveisPorReorganizacao then a.projecao
  else somaVolumes [a.ano1, a.ano2, a.ano3]

/-- Source: DL 18/2008 [anexo] art. 13 n.º 3, 5 e 6 (vigor 2026-10-01). Turnover condition: at least 80 % from the contracting entity or its group; a company under three years old only shows credible turnover; several associated companies are measured together. -/
def condicaoVolume : List Associada → Bool
  | [] => false
  | [a] => if a.anosDesdeAConstituicao < 3 then a.volumeCredivel else peloMenos80 a.base
  | l => l.all (fun a => decide (3 ≤ a.anosDesdeAConstituicao) || a.volumeCredivel) &&
      peloMenos80 (somaVolumes (l.map Associada.base))

/-- Class of a contracting entity in 13.º n.º 1 c) to f). -/
inductive Classe13
  /-- 2.º n.º 2 a) (alínea b) is revoked) -/
  | organismo
  /-- 2.º n.º 2 d) -/
  | associacaoDeOrganismos
  /-- 7.º n.º 1 a) or b) -/
  | setorialAB
  /-- 7.º n.º 1 c) -/
  | setorialConjunta
  deriving DecidableEq, Repr

/-- The other party to the contract. -/
inductive Contraparte13
  /-- company or companies associated (14.º) with the contracting entity itself -/
  | associadaDaAdjudicante (empresas : List Associada)
  /-- company or companies associated with an entity of class `de` -/
  | associadaDe (de : Classe13) (empresas : List Associada)
  /-- an entity of class `classe`. The other fields matter for joint bodies: the contracting entity is a member; it was
  created for a sector activity for a number of years; its statutes keep the members in for a number of years -/
  | entidade (classe : Classe13) (adjudicanteFazParte : Bool) (anosDeAtividadePrevistos anosDeParticipacaoPrevistos : Nat)
  | outra

/-- Source: DL 18/2008 [anexo] art. 13 n.º 2 (vigor 2026-10-01). For alíneas c) and e), the joint body must be set up for at least three years of sector activity and its statutes must keep the members for at least the same period (read as the same three-year minimum). -/
def condicaoTresAnos (anosDeAtividadePrevistos anosDeParticipacaoPrevistos : Nat) : Bool :=
  decide (3 ≤ anosDeAtividadePrevistos ∧ 3 ≤ anosDeParticipacaoPrevistos)

/-- Source: DL 18/2008 [anexo] art. 13 n.º 1 c) a f), n.º 2 e 3 (vigor 2026-10-01). Group exclusions: a member awards to its associated company or joint body (c, e); a joint body awards to an entity of the member class or to its associated company (d, f). -/
def exclusaoDeGrupo : Classe13 → Contraparte13 → Bool
  | .organismo, .associadaDaAdjudicante es | .setorialAB, .associadaDaAdjudicante es => condicaoVolume es
  | .organismo, .entidade .associacaoDeOrganismos parte a p => parte && condicaoTresAnos a p
  | .setorialAB, .entidade .setorialConjunta parte a p => parte && condicaoTresAnos a p
  | .associacaoDeOrganismos, .entidade .organismo _ _ _ => true
  | .associacaoDeOrganismos, .associadaDe .organismo es => condicaoVolume es
  | .setorialConjunta, .entidade .setorialAB _ _ _ => true
  | .setorialConjunta, .associadaDe .setorialAB es => condicaoVolume es
  | _, _ => false

structure Contrato13 where
  /-- contract within 11.º or 12.º -/
  abrangidoPor11ou12 : Bool
  executadoEmPaisTerceiro : Bool
  /-- physical operation of a public network or geographical area inside the European Union -/
  exploracaoFisicaNaUniao : Bool
  /-- activity directly exposed to competition in a market with free access -/
  expostaAConcorrencia : Bool
  /-- recognised by the European Commission under 34.º of Directive 2014/25/UE -/
  reconhecidoPelaComissao : Bool
  /-- `none`: a contracting entity of another kind -/
  adjudicante : Option Classe13
  contraparte : Contraparte13

/-- Source: DL 18/2008 [anexo] art. 13 n.º 1 (vigor 2026-10-01). Sector contracts outside "parte ii": performance in a third country, activity exposed to competition as recognised by the Commission, or contracts within the group. -/
def foraDaParteII_13 (c : Contrato13) : Bool :=
  c.abrangidoPor11ou12 &&
    ((c.executadoEmPaisTerceiro && !c.exploracaoFisicaNaUniao) ||
     (c.expostaAConcorrencia && c.reconhecidoPelaComissao) ||
     (match c.adjudicante with
      | some a => exclusaoDeGrupo a c.contraparte
      | none => false))

/-- A joint body meant to last less than three years blocks the exclusion when the member awards to it, but not when it awards to the member: n.º 2 covers only alíneas c) and e). -/
theorem tres_anos_so_num_sentido (parte : Bool) (a p : Nat) (h : a < 3) :
    exclusaoDeGrupo .setorialAB (.entidade .setorialConjunta parte a p) = false ∧
    exclusaoDeGrupo .organismo (.entidade .associacaoDeOrganismos parte a p) = false ∧
    exclusaoDeGrupo .setorialConjunta (.entidade .setorialAB parte a p) = true ∧
    exclusaoDeGrupo .associacaoDeOrganismos (.entidade .organismo parte a p) = true := by
  have : ¬ 3 ≤ a := by omega
  simp [exclusaoDeGrupo, condicaoTresAnos, this]

/-- Measured together (n.º 6), one associated company may live mostly from outside clients if another compensates. -/
theorem volume_conjunto_compensa :
    ∃ a b : Associada, condicaoVolume [a] = false ∧ condicaoVolume [a, b] = true :=
  ⟨⟨5, ⟨10, 100⟩, ⟨10, 100⟩, ⟨10, 100⟩, false, false, ⟨0, 0⟩⟩,
   ⟨5, ⟨900, 900⟩, ⟨900, 900⟩, ⟨900, 900⟩, false, false, ⟨0, 0⟩⟩, by decide, by decide⟩

/-! ## CCP: ajuste direto on material grounds (24.º, 25.º) -/

/-- Why a tender was excluded. -/
inductive ExclusaoProposta
  /-- 70.º n.º 3 a), first part: it manifestly disregards the object of the contract -/
  | desrespeitaObjeto
  | outroFundamento
  deriving DecidableEq, Repr

/-- Why an application was excluded, by alínea of 184.º n.º 2. -/
inductive ExclusaoCandidatura
  | alineaC | alineaJ | alineaL | outroFundamento
  deriving DecidableEq, Repr

/-- Outcome of an earlier open procedure, or restricted procedure with prequalification (or, n.º 5, of one of its lots): one entry per tender or application received, `none` if not excluded. -/
inductive ResultadoAnterior
  | propostas (l : List (Option ExclusaoProposta))
  | candidaturas (l : List (Option ExclusaoCandidatura))

def ResultadoAnterior.ninguem : ResultadoAnterior → Bool
  | .propostas l => l.isEmpty
  | .candidaturas l => l.isEmpty

/-- Source: DL 18/2008 [anexo] art. 24 n.º 1 a) e n.º 5 (vigor 1900-01-01). Nobody came forward, or every tender disregarded the object, or every application fell under 184.º n.º 2 c), j) or l). -/
def ResultadoAnterior.alineaA : ResultadoAnterior → Bool
  | .propostas l => l.all (· == some .desrespeitaObjeto)
  | .candidaturas l => l.all (fun x => x == some .alineaC || x == some .alineaJ || x == some .alineaL)

/-- Source: DL 18/2008 [anexo] art. 24 n.º 1 b) e n.º 5 (vigor 1900-01-01). Every tender or application was excluded, on any ground, in a procedure for a value below the applicable limit of 474.º n.º 2, 3 or 4. -/
def ResultadoAnterior.alineaB (r : ResultadoAnterior) (valorAnterior limiar474 : Nat) : Bool :=
  decide (valorAnterior < limiar474) && !r.ninguem &&
    match r with
    | .propostas l => l.all Option.isSome
    | .candidaturas l => l.all Option.isSome

/-- Steps between the failed procedure and the "ajuste direto". -/
structure Transicao where
  fimDoPrazoDeApresentacao : Date
  decisaoDeExclusao : Date
  decisaoDeAjusteDireto : Date
  convite : Option Date
  /-- n.º 3: the changes to the documents could have avoided the lack or the exclusion of all tenders or applications -/
  alteracoesPoderiamTerEvitado : Bool

/-- Source: DL 18/2008 [anexo] art. 24 n.º 2 b) (vigor 1900-01-01). Day from which the six months
are counted: the end of the submission period, or the exclusion of everybody. -/
def Transicao.inicio (t : Transicao) (r : ResultadoAnterior) : Date :=
  if r.ninguem then t.fimDoPrazoDeApresentacao else t.decisaoDeExclusao

/-- Source: DL 18/2008 [anexo] art. 24 n.º 2 b) (vigor 1900-01-01). The invitation was made not
before the decision and within the six months. -/
def Transicao.conviteEmTempo (t : Transicao) (r : ResultadoAnterior) : Bool :=
  match t.convite with
  | some dia => decide (t.decisaoDeAjusteDireto.toDays ≤ dia.toDays) && ateMeses (t.inicio r) 6 dia
  | none => false

/-- Source: DL 18/2008 [anexo] art. 24 n.º 2 e 3 (vigor 1900-01-01). For grounds a) and b): no
substantial change to the documents, and the decision, then the invitation, within six months. It
judges the finished transition: without an invitation it is `false`, also while the six months are
running (`Transicao.caducada` tells the two apart). -/
def Transicao.regular (t : Transicao) (r : ResultadoAnterior) : Bool :=
  !t.alteracoesPoderiamTerEvitado &&
    decide ((t.inicio r).toDays ≤ t.decisaoDeAjusteDireto.toDays) &&
    ateMeses (t.inicio r) 6 t.decisaoDeAjusteDireto && t.conviteEmTempo r

/-- Source: DL 18/2008 [anexo] art. 24 n.º 2 b) (vigor 1900-01-01). On day `hoje` the decision has
lapsed: the six months are over and no invitation was made in them. -/
def Transicao.caducada (t : Transicao) (r : ResultadoAnterior) (hoje : Date) : Bool :=
  !ateMeses (t.inicio r) 6 hoje && !t.conviteEmTempo r

/-- Nobody came forward by 2026-06-30. A decision of 2020 does not count, nor an invitation made
before the decision; decision and invitation in September do. -/
theorem transicao_nao_antecede_o_prazo :
    let nenhuma := ResultadoAnterior.propostas []
    let fim : Date := ⟨2026, 6, 30⟩
    Transicao.regular ⟨fim, fim, ⟨2020, 1, 1⟩, some ⟨2026, 9, 1⟩, false⟩ nenhuma = false ∧
    Transicao.regular ⟨fim, fim, ⟨2026, 9, 1⟩, some ⟨2026, 8, 1⟩, false⟩ nenhuma = false ∧
    Transicao.regular ⟨fim, fim, ⟨2026, 9, 1⟩, some ⟨2026, 9, 2⟩, false⟩ nenhuma = true := by
  decide

/-- Without an invitation, the decision is pending in October and lapsed in January. -/
theorem transicao_pendente_e_caducada :
    let t : Transicao := ⟨⟨2026, 6, 30⟩, ⟨2026, 6, 30⟩, ⟨2026, 9, 1⟩, none, false⟩
    t.caducada (.propostas []) ⟨2026, 10, 1⟩ = false ∧
    t.caducada (.propostas []) ⟨2027, 1, 4⟩ = true := by
  decide

/-- Assumptions of n.º 1 c). -/
structure Urgencia where
  estritamenteNecessario : Bool
  urgenciaImperiosa : Bool
  acontecimentosImprevisiveis : Bool
  prazosDosDemaisProcedimentosIncumpriveis : Bool
  imputavelAEntidadeAdjudicante : Bool

inductive TipoContrato24
  | empreitada | locacaoOuAquisicaoDeBens | aquisicaoDeServicos | outro
  deriving DecidableEq, Repr

structure Calamidade where
  tipo : TipoContrato24
  /-- works needed to rebuild the affected areas, or support to persons, after the event -/
  reconstrucaoOuApoio : Bool
  inicioDaDeclaracao : Date
  /-- end of the state of siege, emergency or calamity; `none` while in force -/
  fimDaDeclaracao : Option Date
  adocao : Date

/-- Source: DL 18/2008 [anexo] art. 24 n.º 1 c) e n.º 11 (vigor 1900-01-01). Imperative urgency, strictly necessary, from unforeseeable events not attributable to the entity. Purchases of information systems may use it, but with the same conditions. -/
def Urgencia.preenchida (u : Urgencia) : Bool :=
  u.estritamenteNecessario && u.urgenciaImperiosa && u.acontecimentosImprevisiveis &&
    u.prazosDosDemaisProcedimentosIncumpriveis && !u.imputavelAEntidadeAdjudicante

/-- Source: DL 18/2008 [anexo] art. 24 n.º 12 e 13 (vigor 1900-01-01). After a declared siege, emergency or calamity, the urgency conditions are deemed met for works, goods and services of reconstruction or support, until one year after the declaration ends. -/
def Calamidade.presumida (c : Calamidade) : Bool :=
  c.tipo != .outro && c.reconstrucaoOuApoio && decide (c.inicioDaDeclaracao ≤ c.adocao) &&
    (match c.fimDaDeclaracao with
      | some f => ateMeses f 12 c.adocao
      | none => true)

inductive Objeto24
  | obraDeArteOuEspetaculo
  /-- n.º 6: goods, services or works connected with the work of art or show -/
  | conexoComObraOuEspetaculo
  | outro
  deriving DecidableEq, Repr

/-- The grounds of n.º 1 (f) is revoked). -/
inductive Fundamento24
  | a (r : ResultadoAnterior) (t : Transicao)
  | b (r : ResultadoAnterior) (valorAnterior limiar474 : Nat) (t : Transicao)
  | c (u : Urgencia)
  | cCalamidade (x : Calamidade)
  /-- services that mainly let the entity provide telecommunications to the public -/
  | d (aTituloPrincipalTelecomunicacoes : Bool)
  /-- only one entity can supply it: work of art or show -/
  | eI (soDeterminadaEntidade : Bool) (o : Objeto24)
  /-- only one entity can supply it: no competition for technical reasons -/
  | eII (soDeterminadaEntidade semConcorrenciaTecnica semAlternativaRazoavel restricaoDesnecessaria : Bool)
  /-- only one entity can supply it: protection of exclusive rights -/
  | eIII (soDeterminadaEntidade direitosExclusivos semAlternativaRazoavel restricaoDesnecessaria : Bool)

/-- Source: DL 18/2008 [anexo] art. 24 n.º 1, 2, 5, 6, 7, 12 e 13 (vigor 1900-01-01). "Ajuste direto" whatever the object of the contract. Grounds e) ii) and iii) also need that there is no reasonable alternative and that the lack of competition is not self-made. -/
def ajusteDireto24 : Fundamento24 → Bool
  | .a r t => r.alineaA && t.regular r
  | .b r v l t => r.alineaB v l && t.regular r
  | .c u => u.preenchida
  | .cCalamidade x => x.presumida
  | .d p => p
  | .eI s o => s && o != .outro
  | .eII s m alt rest => s && m && alt && !rest
  | .eIII s m alt rest => s && m && alt && !rest

/-- Source: DL 18/2008 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Contracts made under alínea a) must be reported to the European Commission if it asks. -/
def relatorioAComissao (f : Fundamento24) (pedidoDaComissao : Bool) : Bool :=
  pedidoDaComissao && (match f with | .a _ _ => true | _ => false)

/-- Procedure that led to the initial contract. -/
inductive ProcedimentoInicial
  | concursoPublico | concursoLimitado | negociacao | dialogoConcorrencial | parceriaInovacao | outro
  deriving DecidableEq, Repr

structure RepeticaoDeObras where
  /-- new works that repeat similar works contracted before by the same contracting entity -/
  obrasSimilaresDaMesmaAdjudicante : Bool
  mesmoCocontratante : Bool
  conformesAProjetoBaseComum : Bool
  celebracaoDoContratoInicial : Date
  adocao : Date
  procedimentoInicial : ProcedimentoInicial
  anuncioNoJOUE : Bool
  valorEstimado : Nat
  precoContratualInicial : Nat
  possibilidadeIndicadaNoAnuncioOuPrograma : Bool

/-- Source: DL 18/2008 [anexo] art. 25 n.º 1 a) (vigor 2026-10-01). Repetition of similar works with the same contractor, less than three years after a competitive first contract, announced from the start; with EU publication if both values together reach 5 404 000 €. -/
def repeticaoAdmissivel (r : RepeticaoDeObras) : Bool :=
  r.obrasSimilaresDaMesmaAdjudicante && r.mesmoCocontratante && r.conformesAProjetoBaseComum &&
    decide (r.celebracaoDoContratoInicial.toDays ≤ r.adocao.toDays) &&
    decide (r.adocao.toDays < (addMonths r.celebracaoDoContratoInicial 36).toDays) &&
    r.procedimentoInicial != .outro &&
    (r.anuncioNoJOUE || decide (r.valorEstimado + r.precoContratualInicial < euThr .obras)) &&
    r.possibilidadeIndicadaNoAnuncioOuPrograma

inductive Fundamento25
  | a (r : RepeticaoDeObras)
  /-- works for research, experiment, study or development -/
  | b (paraInvestigacaoOuDesenvolvimento visaLucroOuAmortizacao : Bool) (valorEstimado : Nat)
  /-- under a framework agreement of 252.º n.º 1 a) -/
  | c (aoAbrigoDeAcordoQuadro252_1_a : Bool)

/-- Source: DL 18/2008 [anexo] art. 25 n.º 1 (vigor 2026-10-01). Extra grounds for "ajuste direto" in works contracts, besides those of 24.º: repetition, research works below 5 404 000 € without profit or cost recovery, and framework agreements. -/
def ajusteDireto25 : Fundamento25 → Bool
  | .a r => repeticaoAdmissivel r
  | .b inv lucro v => inv && !lucro && decide (v < euThr .obras)
  | .c q => q

/-! ## CCP: concessions and company contracts (31.º) -/

inductive Contrato31
  | concessaoObras | concessaoServicos
  /-- company contract, with the facts of n.º 3 -/
  | sociedade (interessePublicoRelevante objetoEnvolveObrasServicosOuImoveis : Bool)
  deriving DecidableEq, Repr

inductive Procedimento31
  | concursoPublico | concursoLimitado | negociacao | dialogoConcorrencial
  | parceriaInovacao | consultaPrevia | ajusteDireto
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 31 n.º 4 (vigor 2026-10-01). Concession below 1 000 000 € and for less than one year: "consulta prévia" or "ajuste direto" may be used. -/
def concessaoPequena (c : Contrato31) (valor : Nat) (d : Duracao) : Bool :=
  (c == .concessaoObras || c == .concessaoServicos) && decide (valor < 100000000) && d.inferiorAMeses 12

/-- Source: DL 18/2008 [anexo] art. 31 n.º 1 a 4 (vigor 2026-10-01). Procedures allowed for concessions and company contracts, with or without a price paid by the entity (n.º 2).
`fundamento24` and `pressupostos30A`: the grounds of 24.º or 30.º-A are met. The object of a company contract in n.º 3 "envolve" public works, services within the entity's competence, or services or real estate supplied to it. -/
def admissivel31 (c : Contrato31) (valor : Nat) (d : Duracao) (fundamento24 pressupostos30A : Bool) :
    Procedimento31 → Bool
  | .concursoPublico | .concursoLimitado | .negociacao | .dialogoConcorrencial => true
  | .parceriaInovacao => pressupostos30A
  | .consultaPrevia => concessaoPequena c valor d
  | .ajusteDireto => fundamento24 || concessaoPequena c valor d ||
      (match c with
        | .sociedade interesse envolve => interesse || !envolve
        | _ => false)

/-- A short concession can go to "ajuste direto" at values where a works contract cannot (from 150 000 € to just under 1 000 000 €), although both share the 1 000 000 € limit for "consulta prévia". -/
theorem concessao_curta_vs_empreitada (v : Nat) (d : Duracao) (hd : d.meses < 12) (f p : Bool)
    (h1 : 15000000 ≤ v) (h2 : v < 100000000) :
    admissivel31 .concessaoObras v d f p .ajusteDireto = true ∧ admissible .obras v .ad = false ∧
    admissivel31 .concessaoObras v d f p .consultaPrevia = admissible .obras v .cp := by
  have : ¬ v < 15000000 := by omega
  simp [admissivel31, concessaoPequena, Duracao.inferiorAMeses, admissible, Law.Publico.Contratos.adThr,
    Law.Publico.Contratos.cpThr, hd, h2, this]

/-! ## CCP: prior information notices (34.º, 35.º) -/

inductive Categoria34
  /-- alínea a): lease or purchase of goods, or purchase of services -/
  | bensOuServicos
  /-- alínea a): purchase of social or other specific services of anexo ix -/
  | servicosSociaisOuEspecificos
  /-- alínea b) -/
  | empreitada | concessaoObras | concessaoServicos
  deriving DecidableEq, Repr

/-- A contract (or framework agreement, n.º 4) planned for the period. -/
structure Previsto where
  categoria : Categoria34
  precoEstimado : Nat
  celebracao : Date
  /-- formed by "consulta prévia" or "ajuste direto" chosen on material grounds (n.º 5) -/
  porCriteriosMateriais : Bool

/-- Source: DL 18/2008 [anexo] art. 474 n.º 2 e 3 (vigor 2026-10-01). The limit of each category;
that of social services (n.º 3 d)) is the same for the State and the other entities. -/
def limiar34 (e : Entidade) : Categoria34 → Nat
  | .bensOuServicos => euThr (.bens e)
  | .servicosSociaisOuEspecificos => Law.Publico.Contratos.euThrSocial
  | .empreitada => euThr .obras
  | .concessaoObras | .concessaoServicos => Law.Publico.Contratos.euThrConcessao

/-- Source: DL 18/2008 [anexo] art. 34 n.º 1, 4 e 5 (vigor 2026-10-01). Contracts that count: same category, planned for the 12 months after the notice, framework agreements included, without those awarded on material grounds. -/
def contabilizados (c : Categoria34) (envio : Date) (l : List Previsto) : List Previsto :=
  l.filter (fun p => p.categoria == c && !p.porCriteriosMateriais && decide (envio ≤ p.celebracao) &&
    ateMeses envio 12 p.celebracao)

def totalPrevisto (l : List Previsto) : Nat := (l.map Previsto.precoEstimado).sum

/-- The estimated total of the planned contracts of a category reaches the applicable limit (n.º 1 b): "o preço contratual estimado de todos os contratos ... seja igual ou superior aos limiares"). -/
def totalAtingeLimiar (e : Entidade) (c : Categoria34) (envio : Date) (l : List Previsto) : Bool :=
  decide (limiar34 e c ≤ totalPrevisto (contabilizados c envio l))

/-- Some planned contract reaches the limit by itself (n.º 1 a): the notice gives the price of the contracts "cujo preço seja igual ou superior ao limiar"). -/
def algumAtingeLimiar (e : Entidade) (c : Categoria34) (envio : Date) (l : List Previsto) : Bool :=
  (contabilizados c envio l).any (fun p => decide (limiar34 e c ≤ p.precoEstimado))

/-- Source: DL 18/2008 [anexo] art. 34 n.º 1 (vigor 2026-10-01). An entity of 2.º may send the notice for a category when, for goods and services (alínea a)), some planned contract reaches the applicable limit by itself, and for works and concessions (alínea b)), when the estimated total of the planned contracts reaches the limit. -/
def podeEnviarPreInformacao (entidadeDo2 : Bool) (e : Entidade) (c : Categoria34) (envio : Date) (l : List Previsto) : Bool :=
  entidadeDo2 &&
    (match c with
      | .bensOuServicos | .servicosSociaisOuEspecificos => algumAtingeLimiar e c envio l
      | _ => totalAtingeLimiar e c envio l)

/-- Source: DL 18/2008 [anexo] art. 34 n.º 2 (vigor 2026-10-01). Notice for concessions of social or other specific services (anexo iv of Directive 2014/23/UE): no value condition. -/
def podeEnviarPreInformacaoSocial (entidadeDo2 concessaoDeServicosSociaisOuEspecificos : Bool) : Bool :=
  entidadeDo2 && concessaoDeServicosSociaisOuEspecificos

/-- Source: DL 18/2008 [anexo] art. 34 n.º 3 (vigor 2026-10-01). The notice covers at most 12 months from the day it is sent, except for social and other specific services. -/
def periodoPreInformacaoValido (servicosSociaisOuEspecificos : Bool) (envio fimDoPeriodo : Date) : Bool :=
  servicosSociaisOuEspecificos || ateMeses envio 12 fimDoPeriodo

inductive Marco34
  | inicioDoExercicioOrcamental
  | aprovacaoDoPlanoDeAtividades
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 34 n.º 6 e 7 (vigor 2026-10-01). Event right after which the notice is sent: start of the budget year for goods and services, approval of the activity plan for works and concessions. -/
def marcoDeEnvio : Categoria34 → Marco34
  | .bensOuServicos | .servicosSociaisOuEspecificos => .inicioDoExercicioOrcamental
  | _ => .aprovacaoDoPlanoDeAtividades

/-- Source: DL 18/2008 [anexo] art. 34 n.º 9 (vigor 2026-10-01). On the buyer profile, the notice may appear only after the notice of that publication was sent to the EU Publications Office, and must state the date it was sent. -/
def publicacaoNoPerfilValida (envioAoServicoDasPublicacoes : Option Date) (publicacaoNoPerfil : Date)
    (dataDeEnvioMencionada : Option Date) : Bool :=
  match envioAoServicoDasPublicacoes with
  | some e => decide (e ≤ publicacaoNoPerfil) && dataDeEnvioMencionada == some e
  | none => false

/-- Source: DL 18/2008 [anexo] art. 35 n.º 1 (vigor 2021-06-20). Entities of 7.º n.º 1 may send a periodic indicative notice for contracts that directly and mainly concern their sector activities, with the mentions of Directive 2014/25/UE. -/
def podeEnviarAnuncioPeriodico (entidadeDo7 respeitaDiretaEPrincipalmenteAosSetores mencoesDaDiretiva : Bool) : Bool :=
  entidadeDo7 && respeitaDiretaEPrincipalmenteAosSetores && mencoesDaDiretiva

/-- Source: DL 18/2008 [anexo] art. 35 n.º 2 e 3 (vigor 2021-06-20). The periodic notice also covers at most 12 months (except social and other specific services) and follows the same order for the buyer profile. -/
def anuncioPeriodicoValido (servicosSociaisOuEspecificos : Bool) (envio fimDoPeriodo : Date)
    (noPerfil : Option (Option Date × Date × Option Date)) : Bool :=
  periodoPreInformacaoValido servicosSociaisOuEspecificos envio fimDoPeriodo &&
    (match noPerfil with
      | some (envioSP, pub, mencao) => publicacaoNoPerfilValida envioSP pub mencao
      | none => true)

theorem preco_le_total (l : List Previsto) (p : Previsto) (h : p ∈ l) : p.precoEstimado ≤ totalPrevisto l := by
  induction l with
  | nil => cases h
  | cons q l ih =>
    simp only [totalPrevisto, List.map_cons, List.sum_cons] at *
    rcases List.mem_cons.mp h with rfl | h
    · omega
    · have := ih h; omega

/-- Whenever one contract reaches the limit, the total does too: reading alínea a) by total (as alínea b) is worded) would never allow less. -/
theorem preInformacao_individual_implica_total (e : Entidade) (c : Categoria34) (envio : Date) (l : List Previsto)
    (h : algumAtingeLimiar e c envio l = true) : totalAtingeLimiar e c envio l = true := by
  simp only [algumAtingeLimiar, List.any_eq_true, decide_eq_true_eq] at h
  obtain ⟨p, hp, hv⟩ := h
  have := preco_le_total _ p hp
  simp only [totalAtingeLimiar, decide_eq_true_eq]
  omega

/-- The two readings of alínea a) differ for several smaller contracts: two State supplies of 70 000 € pass 139 000 € only together, so under the wording "cujo preço seja igual ou superior" no notice may be sent for them. -/
theorem preInformacao_leituras_diferem :
    let l : List Previsto := [⟨.bensOuServicos, 7000000, ⟨2027, 3, 1⟩, false⟩, ⟨.bensOuServicos, 7000000, ⟨2027, 6, 1⟩, false⟩]
    totalAtingeLimiar .estado .bensOuServicos ⟨2027, 1, 4⟩ l = true ∧
    podeEnviarPreInformacao true .estado .bensOuServicos ⟨2027, 1, 4⟩ l = false := by decide

/-- A State contract of 200 000 € reaches the limit for services in general (139 000 €), but not the
one for social services (750 000 €). -/
theorem preInformacao_servicos_sociais :
    let previsto (c : Categoria34) : List Previsto := [⟨c, 20000000, ⟨2027, 3, 1⟩, false⟩]
    podeEnviarPreInformacao true .estado .bensOuServicos ⟨2027, 1, 4⟩
      (previsto .bensOuServicos) = true ∧
    podeEnviarPreInformacao true .estado .servicosSociaisOuEspecificos ⟨2027, 1, 4⟩
      (previsto .servicosSociaisOuEspecificos) = false := by
  decide

/-! ## CCP: unsolicited proposals and software trials (35.º-B, 35.º-C) -/

/-- What the study of 35.º-B n.º 2 must contain. -/
structure EstudoTecnico where
  objetoDoContrato : Bool
  interessePublico : Bool
  condicoesEssenciais : Bool

/-- Source: DL 18/2008 [anexo] art. 35-B n.º 1 e 2 (vigor 2026-10-01). Any interested operator may submit an initiative, with a study that defines the object, the public interest and the essential legal and financial conditions. -/
def iniciativaInstruida (operadorInteressado : Bool) (e : EstudoTecnico) : Bool :=
  operadorInteressado && e.objetoDoContrato && e.interessePublico && e.condicoesEssenciais

/-- Source: DL 18/2008 [anexo] art. 35-B n.º 3 (vigor 2026-10-01). Last day for the entity to analyse the initiative: 90 days from its reception. -/
def fimDaAnalise (C : Cal) (recepcao : Nat) : Nat := cpaEnd C false recepcao 90

inductive Resposta35B
  | viavelEComInteresse | recusa
  deriving DecidableEq, Repr

inductive Estado35B
  | emAnalise | naoAtendida
  /-- n.º 5: the entity may use the study to prepare a public procurement procedure -/
  | estudoUtilizavel
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 35-B n.º 4 e 5 (vigor 2026-10-01). Position on day `hoje`: an answer decides; silence after the 90 days means that the initiative is refused. -/
def estadoDaIniciativa (C : Cal) (recepcao hoje : Nat) : Option Resposta35B → Estado35B
  | some .viavelEComInteresse => .estudoUtilizavel
  | some .recusa => .naoAtendida
  | none => if hoje ≤ fimDaAnalise C recepcao then .emAnalise else .naoAtendida

/-- Source: DL 18/2008 [anexo] art. 35-B n.º 6 e 9 (vigor 2026-10-01). The later procedure is in order when the original study is available to all candidates or tenderers, competition is not distorted and the measures of 35.º-A n.º 2 to 4 are taken. -/
def procedimentoSubsequenteRegular (estudoOriginalDisponibilizado semDistorcaoDaConcorrencia medidasAdequadas : Bool) : Bool :=
  estudoOriginalDisponibilizado && semDistorcaoDaConcorrencia && medidasAdequadas

/-- Source: DL 18/2008 [anexo] art. 35-B n.º 7 e 8 (vigor 2026-10-01). Right of the author to the proven costs of the study: only if it took part and its tender was neither excluded nor chosen. If the parties disagree on the amount, courts or arbitration decide. -/
def reembolso (participou propostaExcluida propostaAdjudicada : Bool) (encargosComprovados : Nat) : Nat :=
  if participou && !propostaExcluida && !propostaAdjudicada then encargosComprovados else 0

/-- Extension of a trial. -/
structure Prorrogacao where
  dias : Nat
  fundamentada : Bool

/-- Source: DL 18/2008 [anexo] art. 35-C n.º 2 c) (vigor 2026-10-01). A trial lasts at most 30 days; one justified extension may take it to 90 days in all. -/
def duracaoDeTesteValida (diasIniciais : Nat) : List Prorrogacao → Bool
  | [] => decide (diasIniciais ≤ 30)
  | [p] => decide (diasIniciais ≤ 30) && p.fundamentada && decide (diasIniciais + p.dias ≤ 90)
  | _ => false

/-- A free and temporary trial of information systems. -/
structure Teste where
  /-- a) to g) of n.º 2: content of the form on the public contracts portal -/
  objetoEObjetivos : Bool
  entidadesDisponibilizadoras : Bool
  duracaoPublicitada : Bool
  ambienteECondicoes : Bool
  dadosPessoaisConfidencialidade : Bool
  reversibilidadePortabilidade : Bool
  semObrigacaoDeContratarNemPreferencia : Bool
  diasIniciais : Nat
  prorrogacoes : List Prorrogacao
  /-- n.º 1: free of charge, to assess and prepare a procedure to buy or subscribe information systems -/
  gratuitoETemporarioParaAvaliacao : Bool
  /-- n.º 3: payments, rights, use of data for own purposes, publicity or other distorting advantages -/
  contrapartidas : Bool
  /-- n.º 4 -/
  operadorUnico : Bool
  fundamentouOperadorUnico : Bool
  /-- full records of the trial and, in the later procedure, disclosure of what is needed for equal opportunities -/
  medidasReforcadas : Bool
  /-- n.º 6: measures of 35.º-A n.º 2 to 4 -/
  medidasDo35A : Bool

/-- Source: DL 18/2008 [anexo] art. 35-C n.º 1, 2, 3, 4 e 6 (vigor 2026-10-01). A trial is lawful when free, published with all the listed data, within the time limit, without consideration, and, with a single operator, justified and with reinforced safeguards. -/
def testeRegular (t : Teste) : Bool :=
  t.gratuitoETemporarioParaAvaliacao &&
  t.objetoEObjetivos && t.entidadesDisponibilizadoras && t.duracaoPublicitada && t.ambienteECondicoes && t.dadosPessoaisConfidencialidade &&
  t.reversibilidadePortabilidade && t.semObrigacaoDeContratarNemPreferencia &&
  duracaoDeTesteValida t.diasIniciais t.prorrogacoes && !t.contrapartidas &&
  (!t.operadorUnico || (t.fundamentouOperadorUnico && t.medidasReforcadas)) && t.medidasDo35A

/-- Source: DL 18/2008 [anexo] art. 35-C n.º 5 (vigor 2026-10-01). After the trial, a less competitive procedure needs a ground of its own; the trial alone is not one. -/
def procedimentoMenosConcorrencialAdmissivel (_houveTeste outroFundamentoLegal : Bool) : Bool := outroFundamentoLegal

/-- Source: DL 18/2008 [anexo] art. 35-C n.º 3 (vigor 2026-10-01). Does a free supply bar the operator from being invited (113.º n.º 5)? A regular trial does not count as one, nor does a supply under the "Estatuto do Mecenato". -/
def impedimentoPorGratuitidade (fornecimentoGratuitoNosTresAnosEconomicos mecenato testeDo35C : Bool) : Bool :=
  fornecimentoGratuitoNosTresAnosEconomicos && !mecenato && !testeDo35C

/-! ## CCP: decision to contract, specifications, lots and term (36.º, 43.º, 46.º-A, 48.º) -/

inductive OrgaoDecisor
  /-- the body competent to authorise the expense -/
  | competenteParaADespesa
  /-- the body named by the organic law or statutes -/
  | competentePelaLeiOrganica
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 36 n.º 1 e 2 (vigor 2026-10-01). Who takes the decision to contract: the body that can authorise the expense or, if the entity pays no price, the body named by its organic law or statutes. -/
def orgaoCompetente (implicaPagamentoDePreco : Bool) : OrgaoDecisor :=
  if implicaPagamentoDePreco then .competenteParaADespesa else .competentePelaLeiOrganica

/-- Exceptions of 36.º n.º 5. -/
inductive Excecao36
  | fundosEuropeus
  | habitacaoPublicaOuDeCustosControlados
  | conservacaoManutencaoReabilitacao
  | bensOuServicosEssenciaisDeUsoCorrente
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 36 n.º 4 e 5 (vigor 2026-10-01). Is a cost-benefit evaluation needed? From 5 000 000 € (innovation partnership: 2 500 000 €), unless an exception of n.º 5 applies. -/
def exigeCustoBeneficio (parceriaInovacao : Bool) (valorEstimado : Nat) (excecao : Option Excecao36) : Bool :=
  decide ((if parceriaInovacao then 250000000 else 500000000) ≤ valorEstimado) && excecao.isNone

/-- One element of n.º 4 a) to g): whether it applies to the case and whether the reasons contain it. -/
structure Elemento where
  aplicavel : Bool
  presente : Bool

def Elemento.ok (e : Elemento) : Bool := !e.aplicavel || e.presente

/-- Source: DL 18/2008 [anexo] art. 36 n.º 4 a) a g) (vigor 2026-10-01). The seven elements of the
reasons, one by one: whoever uses it must say of each if it applies. -/
structure ElementosDoN4 where
  tiposDeBeneficiarios : Elemento
  taxaDeUtilizacao : Elemento
  rentabilidade : Elemento
  custosDeManutencao : Elemento
  riscosEMitigacao : Elemento
  impactoNaOrganizacao : Elemento
  impactoNoPaisOuRegiao : Elemento

/-- Source: DL 18/2008 [anexo] art. 36 n.º 4 (vigor 2026-10-01). «deve conter, quando aplicável»:
each element that applies is there. -/
def ElementosDoN4.completos (e : ElementosDoN4) : Bool :=
  e.tiposDeBeneficiarios.ok && e.taxaDeUtilizacao.ok && e.rentabilidade.ok &&
    e.custosDeManutencao.ok && e.riscosEMitigacao.ok && e.impactoNaOrganizacao.ok &&
    e.impactoNoPaisOuRegiao.ok

structure Decisao36 where
  fundamentada : Bool
  /-- n.º 3: economy and quality were considered -/
  economicidadeEQualidade : Bool
  parceriaInovacao : Bool
  valorEstimado : Nat
  excecao : Option Excecao36
  avaliacaoCustoBeneficio : Bool
  elementos : ElementosDoN4
  /-- n.º 6: every prior opinion, licence and authorisation that may affect the contract, and
  whether the documents name it. The caller must list them all: an empty list says that there are
  none. -/
  pareceresELicencas : List Elemento

/-- Source: DL 18/2008 [anexo] art. 36 n.º 1, 3, 4, 5 e 6 (vigor 2026-10-01). The decision to contract is in order when reasoned, with the cost-benefit evaluation and its elements where needed, and with all required opinions and licences named. Special regimes may differ (n.º 7). -/
def decisaoDeContratarRegular (d : Decisao36) : Bool :=
  d.fundamentada && d.economicidadeEQualidade &&
  (!exigeCustoBeneficio d.parceriaInovacao d.valorEstimado d.excecao ||
    (d.avaliacaoCustoBeneficio && d.elementos.completos)) &&
  d.pareceresELicencas.all Elemento.ok

/-- Specifications of a works procedure. -/
structure CadernoEmpreitada where
  /-- the design is a service of the contract itself (43.º-A) -/
  concecaoIncluidaNoContrato : Bool
  projetoDeExecucao : Bool
  programaPreliminar : Bool
  /-- n.º 4 a) -/
  trabalhosPreparatorios : Bool
  /-- n.º 4 b) -/
  listaDeTrabalhosEMapaDeQuantidades : Bool
  /-- n.º 5 (surveys, geological, environmental and impact studies, tests, waste plan, others):
  `aplicavel` when the features of the works justify it. The alíneas are only examples
  («nomeadamente»), so the caller must list every element: an empty list says that none is needed.
  -/
  elementosDoN5 : List Elemento
  /-- n.º 6 -/
  planeamentoDaConsignacao : Bool
  /-- n.º 7: the elements follow the mandatory content of the "portaria" -/
  observaPortaria : Bool

/-- Source: DL 18/2008 [anexo] art. 43 n.º 1, 4, 5, 6 e 7 (vigor 1900-01-01). When the contract does not include the design, the specifications must include an execution project with its annexes, the planning of the site handover, and the content set by "portaria".
With the design inside the contract there is only a preliminary programme at this stage, so the annexes of n.º 5 are not asked of the specifications. -/
def cadernoCompleto (c : CadernoEmpreitada) : Bool :=
  if c.concecaoIncluidaNoContrato then c.programaPreliminar && c.observaPortaria
  else c.projetoDeExecucao && c.trabalhosPreparatorios && c.listaDeTrabalhosEMapaDeQuantidades &&
    c.elementosDoN5.all Elemento.ok && c.planeamentoDaConsignacao && c.observaPortaria

inductive CausaNulidade
  /-- n.º 8 a) -/
  | faltaProjetoOuPrograma
  /-- n.º 8 c) -/
  | faltamElementosDoN5
  /-- n.º 8 d) -/
  | conteudoContraPortaria
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 43 n.º 8 (vigor 1900-01-01). Grounds on which the specifications are void. Alínea c) presupposes an execution project in the specifications; alínea b) is revoked. -/
def causasDeNulidade (c : CadernoEmpreitada) : List CausaNulidade :=
  (if (if c.concecaoIncluidaNoContrato then c.programaPreliminar else c.projetoDeExecucao) then []
    else [.faltaProjetoOuPrograma]) ++
  (if c.projetoDeExecucao && !c.elementosDoN5.all Elemento.ok then [.faltamElementosDoN5] else []) ++
  (if c.observaPortaria then [] else [.conteudoContraPortaria])

/-- What the entity did to cure the defect. Days are day numbers. -/
inductive Sanacao
  /-- n.º 10 a): defect found before the end of the submission period, missing elements added, period extended by 64.º -/
  | antesDoFimDoPrazo (verificacao fimDasPropostas juncao : Nat) (prazoProrrogado : Bool)
  /-- n.º 10 b): elements added after notice from the court -/
  | juncaoEmTribunal (notificacao juncao : Nat) (alteraPressupostosDaProposta : Bool)
  /-- n.º 10 c): reasons given to the court for not asking for the elements of n.º 5 -/
  | razoesEmTribunal (notificacao apresentacao : Nat) (justificamANaoExigencia : Bool)

/-- Source: DL 18/2008 [anexo] art. 43 n.º 9 e 10 (vigor 1900-01-01). Is this ground of nullity cured? Within five days of finding the defect or of the court's notice; giving reasons instead of the documents works only for the elements of n.º 5.
`fimJudicial s n` is the last day of a court period of `n` days from day `s` (see the header). -/
def sanada (C : Cal) (fimJudicial : Nat → Nat → Nat) (causa : CausaNulidade) : Sanacao → Bool
  | .antesDoFimDoPrazo v f j p => decide (v ≤ f) && decide (v ≤ j ∧ j ≤ cpaEnd C false v 5) && p
  | .juncaoEmTribunal n j alt => decide (n ≤ j ∧ j ≤ fimJudicial n 5) && !alt
  | .razoesEmTribunal n a just =>
    causa == .faltamElementosDoN5 && decide (n ≤ a ∧ a ≤ fimJudicial n 5) && just

/-- Source: DL 18/2008 [anexo] art. 43 n.º 8, 9 e 10 (vigor 1900-01-01). The specifications are void while some ground has not been cured. -/
def cadernoNulo (C : Cal) (fimJudicial : Nat → Nat → Nat) (c : CadernoEmpreitada)
    (sanacoes : List Sanacao) : Bool :=
  (causasDeNulidade c).any (fun k => !sanacoes.any (sanada C fimJudicial k))

/-- Leaving out the preparatory works, the list of works and quantities (n.º 4) or the planning of the handover (n.º 6) breaks a duty but does not void the specifications: n.º 8 does not list them. -/
theorem omissao_n4_n6_nao_anula :
    ∃ c : CadernoEmpreitada, c.trabalhosPreparatorios = false ∧ c.listaDeTrabalhosEMapaDeQuantidades = false ∧
      c.planeamentoDaConsignacao = false ∧ cadernoCompleto c = false ∧ causasDeNulidade c = [] :=
  ⟨⟨false, true, false, false, false, [], false, true⟩, by decide⟩

inductive Tipo46A
  /-- purchase or lease of goods, or purchase of services -/
  | bensOuServicos
  | empreitada | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 46-A n.º 2 e 3 (vigor 2026-10-01). Must the choice not to divide into lots be justified in the decision to contract? Above 250 000 € for goods and services and 500 000 € for works, except for entities of 7.º and 12.º. -/
def exigeFundamentarNaoDivisao (t : Tipo46A) (valorEstimado : Nat) (entidadeDo7ou12 : Bool) : Bool :=
  !entidadeDo7ou12 &&
    (match t with
      | .bensOuServicos => decide (25000000 < valorEstimado)
      | .empreitada => decide (50000000 < valorEstimado)
      | .outro => false)

/-- Reasons for a single lot (the list is open: "designadamente"). -/
inductive Motivo46A
  /-- a) technically or functionally inseparable -/
  | incindiveis
  /-- a) separable, but with serious inconvenience -/
  | separacaoComGravesInconvenientes
  /-- b) a single contract is more efficient, because of urgency or technical or functional needs -/
  | gestaoUnicaMaisEficiente (porUrgenciaOuImperativosTecnicos : Bool)
  | outroMotivo (atendivel : Bool)
  deriving DecidableEq, Repr

def Motivo46A.valido : Motivo46A → Bool
  | .incindiveis | .separacaoComGravesInconvenientes => true
  | .gestaoUnicaMaisEficiente u => u
  | .outroMotivo a => a

/-- Source: DL 18/2008 [anexo] art. 46-A n.º 1 e 2 (vigor 2026-10-01). Lots are optional, but where the duty applies, not using them needs a valid reason in the decision to contract. -/
def decisaoSobreLotesRegular (adjudicacaoPorLotes : Bool) (t : Tipo46A) (valorEstimado : Nat) (entidadeDo7ou12 : Bool)
    (fundamento : Option Motivo46A) : Bool :=
  adjudicacaoPorLotes || !exigeFundamentarNaoDivisao t valorEstimado entidadeDo7ou12 ||
    (match fundamento with
      | some m => m.valido
      | none => false)

/-- Rules on lots in the invitation or programme. -/
structure RegrasDeLotes where
  /-- maximum number of lots per tenderer, if limited -/
  maximoPorConcorrente : Option Nat
  /-- objective and non-discriminatory criteria to choose the lots when the maximum would be exceeded -/
  criteriosDeEscolha : Bool
  combinacaoExpressamentePrevista : Bool
  criteriosDeCombinacao : Bool

/-- The two readings of art. 46-A n.º 5 on the maximum of lots of n.º 4. -/
inductive Leitura46A
  /-- it also holds for a contract that combines lots -/
  | maximoTambemNaCombinacao
  /-- «não prejudica»: it does not bind such a contract -/
  | combinacaoSemMaximo
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 46-A n.º 4 (vigor 2026-10-01). `n` lots for one tenderer are
within the maximum, if there is one, set with the criteria to choose the lots. -/
def dentroDoMaximo (r : RegrasDeLotes) (n : Nat) : Bool :=
  match r.maximoPorConcorrente with
  | some maximo => r.criteriosDeEscolha && decide (n ≤ maximo)
  | none => true

/-- Source: DL 18/2008 [anexo] art. 46-A n.º 4 e 5 (vigor 2026-10-01). May one tenderer receive `n`
lots? Joining them in one contract must be foreseen with its criteria. -/
def atribuicaoDeLotesValida (l : Leitura46A) (r : RegrasDeLotes) (n : Nat)
    (combinadosNumContrato : Bool) : Bool :=
  if combinadosNumContrato then
    r.combinacaoExpressamentePrevista && r.criteriosDeCombinacao &&
      (l == .combinacaoSemMaximo || dentroDoMaximo r n)
  else dentroDoMaximo r n

/-- The readings differ exactly for a combination foreseen with its criteria and above the maximum.
-/
theorem lotes_leituras_diferem (r : RegrasDeLotes) (n : Nat) (combinados : Bool) :
    atribuicaoDeLotesValida .maximoTambemNaCombinacao r n combinados ≠
        atribuicaoDeLotesValida .combinacaoSemMaximo r n combinados ↔
      combinados = true ∧ r.combinacaoExpressamentePrevista = true ∧
        r.criteriosDeCombinacao = true ∧ dentroDoMaximo r n = false := by
  cases combinados <;> simp [atribuicaoDeLotesValida]

/-- Goods and services small enough for "consulta prévia" by value never need the justification, but works between 500 000 € and 1 000 000 € do. -/
theorem lotes_e_consulta_previa (v : Nat) (e : Entidade) (s : Bool) :
    (admissible (.bens e) v .cp = true → exigeFundamentarNaoDivisao .bensOuServicos v s = false) ∧
    ((admissible .obras v .cp = true ∧ exigeFundamentarNaoDivisao .empreitada v false = true) ↔
      50000000 < v ∧ v < 100000000) := by
  constructor
  · intro h
    simp only [admissible, Law.Publico.Contratos.cpThr, decide_eq_true_eq] at h
    have : ¬ 25000000 < v := by omega
    simp [exigeFundamentarNaoDivisao, this]
  · simp [admissible, Law.Publico.Contratos.cpThr, exigeFundamentarNaoDivisao]
    omega

/-- Source: DL 18/2008 [anexo] art. 48 (vigor 1900-01-01). In contracts for goods or services, a term of more than three years set in the specifications must be justified. -/
def prazoDeVigenciaRegular (locacaoOuAquisicaoDeBensOuServicos : Bool) (d : Duracao) (fundamentado : Bool) : Bool :=
  !(locacaoOuAquisicaoDeBensOuServicos && d.superiorAMeses 36) || fundamentado

end Law.Acts.DL_18_2008.P001
