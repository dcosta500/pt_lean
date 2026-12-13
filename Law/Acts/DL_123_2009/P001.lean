import Law.Common
import Law.Prazos.Counting
import Law.LGT.Deadlines

/-!
# DL 123/2009: infrastructures apt to host electronic communications networks (rights of way, access, ITUR)

## Articles formalized
6 (right-of-way procedures), 9 (announcement of works), 11 (technical instructions), 13 (right of access),
16 (refusal of access), 18 (access rules), 19 (remuneration), 20 (access requests), 20-A (ownership disputes),
22 (use), 23 (sharing), 24 (cadastre), 24-A (exceptions to SIIA), 25 (SIIA information), 32 (ITUR owners),
33 (open access to ITUR), 38 (ITUR designer), 42 (ITUR installer title), 43 (ITUR installer duties),
45 (training bodies), 49 (duties of training bodies), 50 (alteration of ITUR), 52 (conformity of equipment).
Nothing is triaged: every article of the batch has at least one decidable condition, deadline or tacit rule.

## Modelling choices and readings
* Days are plain `Nat` day numbers. The statute almost never says whether "dias" are calendar or working
  days; that choice is left to the caller (see `Law.Prazos`). Only art. 25 n.º 6, which says "dia útil",
  takes a working-day predicate `c`.
* "Prazo máximo de n dias" is `fim ≤ inicio + n` (`dentroDe`). A tacit rule fires when the whole period has
  passed, `inicio + n < hoje` (`passou`): the first day is excluded, as in CC art. 279.
* Tacit decisions (`silencio`): within the period an express decision counts; if none was taken within it,
  the silence has the effect the article gives (approval, acceptance, favourable opinion, deferral). A decision
  taken after the period does not undo the tacit effect (the statute does not say otherwise).
* Facts the statute leaves to judgment ("em condições justas e razoáveis", "tecnicamente viável",
  "não prejudique o bom funcionamento", orientation to costs, ...) are `Bool` inputs.
* Art. 19 n.º 7: "decorridos 30 dias sobre a data da receção" is read as `receção + 30 < hoje`; art. 33 n.º 5
  ("não consigam chegar a acordo no prazo de 30 dias") the same.
* Art. 20 n.º 4: the 120 days start at the deferral; the statute does not say when a tacit acceptance is
  "deferral", so the start day is an input.
* Art. 22 n.º 4: "no prazo de 30 dias contados a partir da data do pedido de desocupação" has two readings,
  `Leitura22`: the manager may act once the 30 days have run, or (literally) only inside them.
* Art. 32 n.ºs 3 and 4: n.º 3 says opposition is possible "só" in cases a) and b); n.º 4 then regulates
  opposition when a) failed. `Leitura32` keeps both: n.º 3 closed, or n.º 4 an extra ground.
* Art. 42: n.º 3 applies "fora dos casos previstos no número anterior", so a recognition of foreign
  qualifications (n.º 2) follows the deadlines of the other act and has no tacit rule here.
* Art. 52 n.º 2: "o fabricante ou o seu representante não estar sediado" is read as "neither is in the EU"
  (`responsavel52`); the literal "either" reading is `responsavel52Literal`.

## Findings
None claimed. Observed readings: `leituras22_disjuntas`, `n4_vazio_na_leitura_exclusiva`,
`leituras52_divergem`; gaps without sanction: `sem_novo_acordo_condicoes_originais_persistem`,
`janela_aceitacao_tacita_ate_litigio`, `adesao_sem_limite_superior`.

## Left out
Principles and purely programmatic text: art. 6 n.º 2 "preferencialmente por meios eletrónicos", art. 9 n.º 7 and
n.º 8, art. 11 n.º 2, art. 13 n.º 1 and 2 beyond the access duty itself, art. 16 n.º 6 (contraditório,
proportionality), art. 20 n.º 7 and 8, art. 22 n.º 1, art. 23 n.ºs 4 to 6, art. 24 n.º 8, art. 25 n.ºs 1, 3 and 7,
art. 33 n.º 1 and 6. References to other acts (Lei 5/2004, Lei 9/2009, CPA) are only inputs.
-/

namespace Law.Acts.DL_123_2009.P001
open Law Law.Date
open Law.LGT.Deadlines (addYears)

/-! ## Common pieces -/

/-- Outcome of a decision subject to a tacit rule. `tacito` always has the favourable effect the article gives. -/
inductive Resultado
  | pendente
  | expresso (favoravel : Bool)
  | tacito
  deriving DecidableEq, Repr

/-- The period of `n` days after `inicio` has fully passed on day `hoje`. -/
def passou (n inicio hoje : Nat) : Bool := decide (inicio + n < hoje)

/-- An act done on day `fim` is within `n` days of `inicio` (`fim ≤ inicio + n`). -/
def dentroDe (n inicio fim : Nat) : Bool := decide (fim ≤ inicio + n)

/-- Every act (day numbers) is within `n` days of `inicio`. -/
def todasDentroDe (n inicio : Nat) (fins : List Nat) : Bool := fins.all (dentroDe n inicio)

/-- Tacit rule: `decisao = some (d, fav)` is an express decision on day `d` (counted from the start of the
period) with the given sense; `decorrido` is the number of days that have run. An express decision counts only
if taken within `prazo` and already taken; otherwise, once the period has passed, the silence applies. -/
def silencio (prazo : Nat) (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado :=
  match decisao with
  | some (d, fav) =>
    if d ≤ prazo ∧ d ≤ decorrido then .expresso fav
    else if prazo < decorrido then .tacito else .pendente
  | none => if prazo < decorrido then .tacito else .pendente

theorem silencio_apos_prazo (prazo decorrido : Nat) (h : prazo < decorrido) :
    silencio prazo none decorrido = .tacito := by
  simp [silencio, h]

theorem decisao_tempestiva_prevalece (prazo d decorrido : Nat) (fav : Bool)
    (h1 : d ≤ prazo) (h2 : d ≤ decorrido) :
    silencio prazo (some (d, fav)) decorrido = .expresso fav := by
  simp [silencio, h1, h2]

/-- A decision taken after the period does not stop the tacit effect (reading: the statute is silent). -/
theorem decisao_tardia_nao_desfaz (prazo d decorrido : Nat) (fav : Bool)
    (h1 : prazo < d) (h2 : prazo < decorrido) :
    silencio prazo (some (d, fav)) decorrido = .tacito := by
  have : ¬ (d ≤ prazo) := by omega
  simp [silencio, this, h2]

theorem nunca_pendente_apos_prazo (prazo : Nat) (decisao : Option (Nat × Bool)) (decorrido : Nat)
    (h : prazo < decorrido) : silencio prazo decisao decorrido ≠ .pendente := by
  unfold silencio
  rcases decisao with _ | ⟨d, fav⟩
  · simp [h]
  · by_cases hd : d ≤ prazo ∧ d ≤ decorrido <;> simp [hd, h]

theorem pendente_sem_decisao_no_prazo (prazo decorrido : Nat) (h : decorrido ≤ prazo) :
    silencio prazo none decorrido = .pendente := by
  have : ¬ (prazo < decorrido) := by omega
  simp [silencio, this]

/-- Prior opinion of a consulted entity: satisfied if it exists (express or tacit) or if the entity is not
subject to the consultation. -/
def parecerPrevio (aplica : Bool) (r : Resultado) : Bool := !aplica || decide (r ≠ .pendente)

/-- After the period of the opinion the prior-opinion requirement is always met: silence is an opinion. -/
theorem parecer_previo_cumprido_apos_prazo (prazo : Nat) (dec : Option (Nat × Bool)) (decorrido : Nat)
    (aplica : Bool) (h : prazo < decorrido) : parecerPrevio aplica (silencio prazo dec decorrido) = true := by
  have := nunca_pendente_apos_prazo prazo dec decorrido h
  simp [parecerPrevio, this]

/-- Duty to justify specifically a decision contrary to an opinion. -/
def fundamentacaoEspecifica (contraria fundamentou : Bool) : Bool := !contraria || fundamentou

/-- A deadline for ANACOM to decide, "salvo circunstâncias excecionais", that applies only while the
condition on the applicant (`prazoAplica`, e.g. complete request) holds. -/
def decisaoDentroDoPrazo (limite : Nat) (excecionais prazoAplica : Bool) (dias : Nat) : Bool :=
  excecionais || !prazoAplica || decide (dias ≤ limite)

/-! ## Art. 6 -/

/-- Content of the right-of-way regulation (n.º 2 a) to f)). `reservaAplicavel` is the "quando aplicável" of b). -/
structure Conteudo6 where
  elementosDoPedido : Bool
  reservaAplicavel : Bool
  reservaDeEspaco : Bool
  reparacao : Bool
  caucoes : Bool
  desobstrucao : Bool
  anuncioPrevio : Bool

/-- Source: DL 123/2009 [decreto] art. 6 n.º 1, 2 e 3 (vigor 2017-08-01). A right-of-way regulation is regular when it has every element of n.º 2 (reserve only where applicable) and is published in the SIC. -/
def regulamentoRegular6 (c : Conteudo6) (noSIC : Bool) : Bool :=
  c.elementosDoPedido && (!c.reservaAplicavel || c.reservaDeEspaco) && c.reparacao && c.caucoes
    && c.desobstrucao && c.anuncioPrevio && noSIC

/-- Source: DL 123/2009 [decreto] art. 6 n.º 4 e 5 (vigor 2017-08-01). Procedures of a concessionaire need the grantor's approval within 20 days of receipt; silence is approval. -/
def aprovacao6 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 20 decisao decorrido

/-- Source: DL 123/2009 [decreto] art. 6 n.º 6 (vigor 2017-08-01). Municipal public-domain rights of way: at most 30 days from the request to the decision; if the câmara does not decide, the right is granted. -/
def atribuicaoMunicipal6 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 30 decisao decorrido

/-! ## Art. 9 -/

/-- Announcement of works in the SIIA (n.º 4). `prazoAdesao` is the adhesion period in days. -/
structure Anuncio9 where
  local_ : Bool
  tipoDeObra : Bool
  elementosDeRede : Bool
  inicioPrevisto : Bool
  duracao : Bool
  encargos : Bool
  pontoDeContacto : Bool
  prazoAdesao : Nat

/-- Source: DL 123/2009 [decreto] art. 9 n.º 1 (vigor 2017-08-01). Entities must announce planned works that create or enlarge apt infrastructure, except in the situations of chapter V. -/
def deveAnunciar9 (projectaObras situacaoCapV : Bool) : Bool := projectaObras && !situacaoCapV

/-- Source: DL 123/2009 [decreto] art. 9 n.º 3, 4 e 5 (vigor 2017-08-01). The announcement lists the n.º 4 elements, gives an adhesion period of at least 15 days, and is posted at least 20 days before works start. -/
def anuncioValido9 (a : Anuncio9) (publicacao inicioObras : Nat) : Bool :=
  a.local_ && a.tipoDeObra && a.elementosDeRede && a.inicioPrevisto && a.duracao && a.encargos
    && a.pontoDeContacto && decide (15 ≤ a.prazoAdesao) && decide (publicacao + 20 ≤ inicioObras)

/-- Source: DL 123/2009 [decreto] art. 9 n.º 6 (vigor 2017-08-01). A company asks to join during the adhesion period counted from publication. -/
def adesaoTempestiva9 (publicacao prazoAdesao pedido : Nat) : Bool :=
  decide (publicacao ≤ pedido ∧ pedido ≤ publicacao + prazoAdesao)

/-- A minimal (15-day) adhesion period always closes before the works start. -/
theorem adesao_minima_fecha_antes_do_inicio (a : Anuncio9) (pub ini : Nat)
    (h : anuncioValido9 a pub ini = true) (h15 : a.prazoAdesao = 15) : pub + a.prazoAdesao < ini := by
  simp [anuncioValido9] at h
  omega

/-- The article puts no upper limit on the adhesion period: it may run past the start of the works. -/
theorem adesao_sem_limite_superior :
    ∃ a : Anuncio9, anuncioValido9 a 0 20 = true ∧ 20 < 0 + a.prazoAdesao :=
  ⟨⟨true, true, true, true, true, true, true, 30⟩, by decide, by decide⟩

/-! ## Art. 11 -/

/-- Source: DL 123/2009 [decreto] art. 11 n.º 1 (vigor 2017-08-01). Technical instructions must be published in the SIIA within five days of their approval. -/
def publicacaoInstrucoes11 (aprovacao publicacao : Nat) : Bool := dentroDe 5 aprovacao publicacao

/-- Source: DL 123/2009 [decreto] art. 11 n.º 3 (vigor 2017-08-01). A company is bound only by instructions already published in the SIIA on the day the request or prior communication is filed. -/
def instrucaoVincula11 (publicada : Option Nat) (pedido : Nat) : Bool :=
  match publicada with
  | some p => decide (p ≤ pedido)
  | none => false

/-- Source: DL 123/2009 [decreto] art. 11 n.º 4 e 5 (vigor 2017-08-01). ICP-ANACOM guidelines on technical instructions require the prior hearing of the public entities with competence. -/
def orientacaoRegular11 (ouviuEntidadesPublicas : Bool) : Bool := ouviuEntidadesPublicas

/-- Publishing on time (within the five days) does not bind a company whose request came earlier. -/
theorem publicacao_tempestiva_pode_nao_vincular (aprov pub pedido : Nat)
    (_h : publicacaoInstrucoes11 aprov pub = true) (hp : pedido < pub) :
    instrucaoVincula11 (some pub) pedido = false := by
  simp [instrucaoVincula11]; omega

/-! ## Art. 13 -/

/-- Source: DL 123/2009 [decreto] art. 13 n.º 1 e 2 (vigor 2017-08-01). Entities of art. 2 must give access on fair, reasonable, equal, transparent, non-discriminatory terms with cost-oriented remuneration. -/
def acessoRegular13 (entidadeDoArt2 condicoesJustas igualdade transparencia naoDiscriminacao remuneracaoOrientadaCustos : Bool) : Bool :=
  !entidadeDoArt2 || (condicoesJustas && igualdade && transparencia && naoDiscriminacao && remuneracaoOrientadaCustos)

/-- Source: DL 123/2009 [decreto] art. 13 n.º 3 (vigor 2017-08-01). Every access request must be assessed and answered within 20 days of effective receipt. -/
def respostaTempestiva13 (recepcao resposta : Nat) : Bool := dentroDe 20 recepcao resposta

/-- Source: DL 123/2009 [decreto] art. 13 n.º 4 (vigor 2017-08-01). Remuneration is due for the use of apt infrastructure of the public or private domain of local authorities. -/
def remuneracaoDevida13 (dominioPublicoOuPrivativoDeAutarquia : Bool) : Bool := dominioPublicoOuPrivativoDeAutarquia

/-! ## Art. 16 -/

/-- Source: DL 123/2009 [decreto] art. 16 n.º 1 e 7 (vigor 2017-08-01). After a refusal either party may ask ANACOM to decide; before a refusal only an entity of art. 2 may ask, when in doubt about a ground of refusal. -/
def podePedirIntervencao16 (recusado entidadeDoArt2 duvidaSobreFundamento : Bool) : Bool :=
  recusado || (entidadeDoArt2 && duvidaSobreFundamento)

/-- Hearings required of ANACOM before deciding (n.º 3). The `existe`/`aplica` flags say whether the hearing is
required in the case; the `ouviu` flags say whether it was held. -/
structure Audicoes16 where
  ouviuDetentora : Bool
  existeReguladorSetorial : Bool
  ouviuReguladorSetorial : Bool
  infraestruturaEletricaOuGas : Bool
  ouviuDGEG : Bool
  entidadePublicaIndicada : Bool
  ouviuEntidadePublicaIndicada : Bool
  pedidoPorTerceiro : Bool
  ouviuRequerente : Bool

/-- Source: DL 123/2009 [decreto] art. 16 n.º 3 (vigor 2017-08-01). ANACOM must hear the holder, the sector regulator if any, the DGEG for electricity/gas, any public entity named by the holder, and the applicant when it is a third party. -/
def audicoesCompletas16 (a : Audicoes16) : Bool :=
  a.ouviuDetentora && (!a.existeReguladorSetorial || a.ouviuReguladorSetorial)
    && (!a.infraestruturaEletricaOuGas || a.ouviuDGEG)
    && (!a.entidadePublicaIndicada || a.ouviuEntidadePublicaIndicada)
    && (!a.pedidoPorTerceiro || a.ouviuRequerente)

/-- Source: DL 123/2009 [decreto] art. 16 n.º 4 (vigor 2017-08-01). Consulted entities have 15 days; not giving an opinion within it counts as a favourable opinion. -/
def parecer16 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 15 decisao decorrido

/-- Source: DL 123/2009 [decreto] art. 16 n.º 5 (vigor 2017-08-01). A decision contrary, in whole or part, to the opinions of public entities must give specific reasons for not following them. -/
def fundamentacao16 (contrariaAosPareceres fundamentou : Bool) : Bool := fundamentacaoEspecifica contrariaAosPareceres fundamentou

/-- Source: DL 123/2009 [decreto] art. 16 n.º 6 a) (vigor 2017-08-01). Barring exceptional circumstances, ANACOM decides within 120 days of the complete request, provided the applicant supplied all facts. -/
def prazoDecisao16 (excecionais requerenteFacultouTudo : Bool) (diasDesdePedidoCompleto : Nat) : Bool :=
  decisaoDentroDoPrazo 120 excecionais requerenteFacultouTudo diasDesdePedidoCompleto

/-- Source: DL 123/2009 [decreto] art. 16 n.º 8 (vigor 2017-08-01). The request must be made within one year of the start of the dispute (the anniversary day is inside). -/
def pedidoTempestivo16 (inicioLitigio pedido : Date) : Bool := decide (pedido ≤ addYears inicioLitigio 1)

/-- Source: DL 123/2009 [decreto] art. 16 n.º 8 (vigor 2017-08-01). After the year ANACOM may (not must) refuse to intervene. -/
def anacomPodeRecusar16 (inicioLitigio pedido : Date) : Bool := !pedidoTempestivo16 inicioLitigio pedido

/-! ## Art. 18 -/

/-- Elements the access rules must contain (n.º 1 a) to h)). -/
structure Regras18 where
  entidadeEPontosDeContacto : Bool
  elementosDoPedido : Bool
  prazosERenovacao : Bool
  condicoesTipoEFormularios : Bool
  condicoesRemuneratorias : Bool
  instrucoesTecnicas : Bool
  sancoes : Bool
  outrasExigencias : Bool

/-- Source: DL 123/2009 [decreto] art. 18 n.º 1 (vigor 2017-08-01). Entities bound to give access must publish in the SIC rules containing at least the eight listed elements. -/
def regrasAcesso18 (r : Regras18) (noSIC : Bool) : Bool :=
  r.entidadeEPontosDeContacto && r.elementosDoPedido && r.prazosERenovacao && r.condicoesTipoEFormularios
    && r.condicoesRemuneratorias && r.instrucoesTecnicas && r.sancoes && r.outrasExigencias && noSIC

/-- Source: DL 123/2009 [decreto] art. 18 n.º 2 e 3 (vigor 2017-08-01). Access rules of a concessionaire need the grantor's approval within 20 days of receipt; silence is approval. -/
def aprovacao18 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 20 decisao decorrido

/-! ## Art. 19 -/

/-- Source: DL 123/2009 [decreto] art. 19 n.º 1 (vigor 2017-08-01). Remuneration must be oriented to costs of construction, maintenance, repair and improvement, of handling requests, and of supervising interventions. -/
def remuneracaoConforme19 (baseadaNosCustosDeConstrucaoEtc baseadaNosCustosAdministrativos baseadaNosCustosDeAcompanhamento orientadaParaOsCustos : Bool) : Bool :=
  baseadaNosCustosDeConstrucaoEtc && baseadaNosCustosAdministrativos && baseadaNosCustosDeAcompanhamento && orientadaParaOsCustos

/-- Who sets the remuneration methodology. -/
inductive Competente19
  | orgaosDaAutarquia
  | anacomPorRegulamento
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 19 n.º 3 e 4 (vigor 2017-08-01). Local authorities set their own methodology and remuneration; for other entities ANACOM approves the methodology by regulation. -/
def competenteMetodologia19 (infraestruturaDeAutarquia : Bool) : Competente19 :=
  if infraestruturaDeAutarquia then .orgaosDaAutarquia else .anacomPorRegulamento

/-- Source: DL 123/2009 [decreto] art. 19 n.º 5 (vigor 2017-08-01). The methodology must yield both the return on the investment made and the return for managing and maintaining the infrastructure. -/
def metodologiaCompleta19 (remuneraInvestimento remuneraGestaoEManutencao : Bool) : Bool := remuneraInvestimento && remuneraGestaoEManutencao

/-- Source: DL 123/2009 [decreto] art. 19 n.º 6 (vigor 2017-08-01). The managing entity gives ANACOM the evidence within 30 days. -/
def elementosAnacom19 (pedido entrega : Nat) : Bool := dentroDe 30 pedido entrega

/-- Source: DL 123/2009 [decreto] art. 19 n.º 7 (vigor 2017-08-01). The parties may go to ANACOM about specific terms once 30 days have passed since the access request was received. -/
def podeRecorrerAnacom19 (recepcaoPedidoAcesso hoje : Nat) : Bool := passou 30 recepcaoPedidoAcesso hoje

/-- Source: DL 123/2009 [decreto] art. 19 n.º 7 a) (vigor 2017-08-01). Barring exceptional circumstances ANACOM decides within 60 days of the request, provided the applicant supplied all facts. -/
def prazoDecisao19 (excecionais requerenteFacultouTudo : Bool) (dias : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais requerenteFacultouTudo dias

/-- Source: DL 123/2009 [decreto] art. 19 n.º 8 (vigor 2017-08-01). The sector regulator has an unextendable 15 days; no opinion counts as a favourable opinion. -/
def parecerRegulador19 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 15 decisao decorrido

/-- Source: DL 123/2009 [decreto] art. 19 n.º 8 (vigor 2017-08-01). When the entity is regulated, ANACOM must have the sector regulator's opinion (express or tacit) before deciding. -/
def parecerPrevio19 (entidadeRegulada : Bool) (r : Resultado) : Bool := parecerPrevio entidadeRegulada r

/-- Source: DL 123/2009 [decreto] art. 19 n.º 9 (vigor 2017-08-01). A decision contrary to the regulator's opinion must give specific reasons. -/
def fundamentacao19 (contraria fundamentou : Bool) : Bool := fundamentacaoEspecifica contraria fundamentou

/-! ## Art. 20 -/

/-- Source: DL 123/2009 [decreto] art. 20 n.º 1 e 2 (vigor 2017-08-01). The request goes to the holder or manager and must specify the network elements, the zone and the timetable. -/
def pedidoCompleto20 (dirigidoAoDetentor especificaElementos especificaZona especificaCalendario : Bool) : Bool :=
  dirigidoAoDetentor && especificaElementos && especificaZona && especificaCalendario

/-- Source: DL 123/2009 [decreto] art. 20 n.º 3 (vigor 2017-08-01). The request is decided within 20 days of effective receipt; with no express decision it is deemed accepted. -/
def pedidoAcesso20 (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado := silencio 20 decisao decorrido

/-- Source: DL 123/2009 [decreto] art. 20 n.º 4 (vigor 2017-08-01). After deferral the installation must be finished within 120 days or the right lapses; `conclusao = none` means not yet finished on day `hoje`. -/
def caducou20 (deferimento : Nat) (conclusao : Option Nat) (hoje : Nat) : Bool :=
  match conclusao with
  | some c => decide (deferimento + 120 < c)
  | none => decide (deferimento + 120 < hoje)

/-- Source: DL 123/2009 [decreto] art. 20 n.º 5 (vigor 2017-08-01). The holder issues the declaration certifying the right together with the deferral. -/
def declaracaoConjunta20 (deferimento declaracao : Nat) : Bool := decide (declaracao = deferimento)

/-- Source: DL 123/2009 [decreto] art. 20 n.º 6 (vigor 2017-08-01). For a tacitly accepted request ANACOM certifies the right within 10 days of the certification request, which must include proof of the access request. -/
def certificacaoTempestiva20 (pedidoCertificacao certificacao : Nat) (comprovativoDoPedido : Bool) : Bool :=
  comprovativoDoPedido && dentroDe 10 pedidoCertificacao certificacao

/-- An answer within the 20 days of art. 13 n.º 3 (taken as the express decision of art. 20 n.º 3) rules out tacit acceptance. -/
theorem resposta_tempestiva_exclui_aceitacao_tacita (recepcao resposta : Nat) (b : Bool) (hoje : Nat)
    (h : respostaTempestiva13 recepcao (recepcao + resposta) = true) (hh : resposta ≤ hoje) :
    pedidoAcesso20 (some (resposta, b)) hoje ≠ .tacito := by
  simp [respostaTempestiva13, dentroDe] at h
  simp [pedidoAcesso20, silencio, h, hh]

/-- A request accepted tacitly on day 21 cannot yet be taken to ANACOM (art. 19 n.º 7) before day 31. -/
theorem janela_aceitacao_tacita_ate_litigio :
    ∀ hoje, 20 < hoje → hoje ≤ 30 →
      pedidoAcesso20 none hoje = .tacito ∧ podeRecorrerAnacom19 0 hoje = false := by
  intro hoje h1 h2
  refine ⟨by simp [pedidoAcesso20, silencio, h1], ?_⟩
  simp [podeRecorrerAnacom19, passou]; omega

/-- The 120 days: finishing on the last day is in time; one day later the right has lapsed. -/
theorem caducidade20_limite (d : Nat) :
    caducou20 d (some (d + 120)) (d + 500) = false ∧ caducou20 d (some (d + 121)) (d + 500) = true := by
  simp [caducou20]

/-! ## Art. 20-A -/

/-- Source: DL 123/2009 [decreto] art. 20-A n.º 1 (vigor 2017-08-01). A dispute over ownership is no ground to refuse access or end an access agreement if the request went to the entity that sent the art. 17 information, or the entity presents itself as holder or possessor and acts as such. -/
def litigioNaoFundaRecusa20A (dirigidoAQuemInformou apresentaSeComoDetentor : Bool) : Bool :=
  dirigidoAQuemInformou || apresentaSeComoDetentor

/-- Source: DL 123/2009 [decreto] art. 20-A n.º 2 (vigor 2017-08-01). Paying the entity that granted access, under the agreement or ANACOM's decision, discharges the company from any other payment for it. -/
def exoneradoDePagarATerceiros20A (pagouAEntidadeQueDeferiu pagouNosTermos : Bool) : Bool :=
  pagouAEntidadeQueDeferiu && pagouNosTermos

/-- Source: DL 123/2009 [decreto] art. 20-A n.º 3 (vigor 2017-08-01). If a final judgment recognises another entity as owner or possessor, the entity that granted access must pay that other the sums it received. -/
def deveRestituir20A (sentencaTransitada titularDiversoDoQueDeferiu : Bool) : Bool :=
  sentencaTransitada && titularDiversoDoQueDeferiu

/-- Source: DL 123/2009 [decreto] art. 20-A n.º 4 (vigor 2017-08-01). The new access agreement is due within 30 days of the judgment becoming final. -/
def novoAcordoTempestivo20A (transito acordo : Nat) : Bool := dentroDe 30 transito acordo

/-- Source: DL 123/2009 [decreto] art. 20-A n.º 4 (vigor 2017-08-01). Until the new agreement is made all the conditions of the original agreement, remuneration included, keep applying. -/
def aplicamCondicoesOriginais20A (novoAcordo : Option Nat) (hoje : Nat) : Bool :=
  match novoAcordo with
  | some d => decide (hoje < d)
  | none => true

/-- The 30 days carry no sanction: with no new agreement the original conditions apply however late it is. -/
theorem sem_novo_acordo_condicoes_originais_persistem (hoje : Nat) :
    aplicamCondicoesOriginais20A none hoje = true := rfl

/-! ## Art. 22 -/

/-- Source: DL 123/2009 [decreto] art. 22 n.º 2 (vigor 2017-08-01). Without prejudice to contract terms, a company may replace equipment by more advanced and efficient equipment if the occupied capacity does not increase. -/
def substituicaoPermitida22 (maisAvancadoEEficiente contratoNaoProibe : Bool) (capacidadeAntes capacidadeDepois : Nat) : Bool :=
  maisAvancadoEEficiente && contratoNaoProibe && decide (capacidadeDepois ≤ capacidadeAntes)

/-- Source: DL 123/2009 [decreto] art. 22 n.º 3 (vigor 2017-08-01). A company must remove, at its cost, unused elements not planned for use in the next year when the infrastructure is needed by its holder or by another interested company. -/
def deveRemover22 (emUso usoPrevistoNoAnoSeguinte necessariaAoDetentor necessariaAOutraEmpresaInteressada : Bool) : Bool :=
  !emUso && !usoPrevistoNoAnoSeguinte && (necessariaAoDetentor || necessariaAOutraEmpresaInteressada)

/-- Readings of the 30 days of n.º 4. -/
inductive Leitura22
  | aposOPrazo
  | dentroDoPrazo
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 22 n.º 4 (vigor 2017-08-01). If the company did not remove the elements, the manager (or an interested company with its agreement) may remove them at the company's cost, within 30 days from the request to vacate; the reading decides whether that is after or inside the 30 days. -/
def entidadePodeRemover22 (l : Leitura22) (pedido hoje : Nat) (empresaRemoveu : Bool) : Bool :=
  !empresaRemoveu &&
    match l with
    | .aposOPrazo => passou 30 pedido hoje
    | .dentroDoPrazo => decide (pedido ≤ hoje ∧ hoje ≤ pedido + 30)

/-- The two readings never allow removal on the same day, so the choice is decisive. -/
theorem leituras22_disjuntas (pedido hoje : Nat) (r : Bool) :
    ¬ (entidadePodeRemover22 .aposOPrazo pedido hoje r = true ∧ entidadePodeRemover22 .dentroDoPrazo pedido hoje r = true) := by
  simp [entidadePodeRemover22, passou]; omega

/-- Source: DL 123/2009 [decreto] art. 22 n.º 6 (vigor 2017-08-01). Disputes under this article follow art. 16 n.ºs 6 and 8; barring exceptional circumstances ANACOM decides within 60 days of the complete request. -/
def prazoDecisao22 (excecionais pedidoCompleto : Bool) (dias : Nat) : Bool := decisaoDentroDoPrazo 60 excecionais pedidoCompleto dias

/-- Source: DL 123/2009 [decreto] art. 22 n.º 7 (vigor 2017-08-01). For regulated holders the decision must be preceded by the sector regulator's opinion, which has 15 days; silence is a favourable opinion. -/
def parecerPrevio22 (entidadeRegulada : Bool) (decisao : Option (Nat × Bool)) (decorrido : Nat) : Bool :=
  parecerPrevio entidadeRegulada (silencio 15 decisao decorrido)

/-- Source: DL 123/2009 [decreto] art. 22 n.º 8 (vigor 2017-08-01). A decision contrary to the regulator's opinion must give specific reasons. -/
def fundamentacao22 (contraria fundamentou : Bool) : Bool := fundamentacaoEspecifica contraria fundamentou

/-! ## Art. 23 -/

/-- Reasons that may leave no viable alternative to new infrastructure (n.º 3). -/
inductive Razao23
  | ambiente | saudePublica | segurancaPublica | patrimonioCultural | ordenamentoDoTerritorio | paisagem
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 23 n.º 2 (vigor 2017-08-01). Sharing agreements between companies must be communicated to ICP-ANACOM within 10 days of being made. -/
def comunicacaoAcordo23 (celebracao comunicacao : Nat) : Bool := dentroDe 10 celebracao comunicacao

/-- Source: DL 123/2009 [decreto] art. 23 n.º 3 (vigor 2017-08-01). ICP-ANACOM may order sharing only if occupation prevents hosting more equipment, a listed reason leaves no viable alternative to new infrastructure, sharing is technically viable, and existing resources are not harmed. -/
def podeDeterminarPartilha23 (ocupacaoImpede : Bool) (razaoSemAlternativa : Option Razao23) (tecnicamenteViavel naoPrejudica : Bool) : Bool :=
  ocupacaoImpede && razaoSemAlternativa.isSome && tecnicamenteViavel && naoPrejudica

/-! ## Art. 24 -/

/-- Minimum content of the cadastre (n.º 1 and 2). -/
structure Cadastro24 where
  descritivoGeorreferenciado : Bool
  localizacao : Bool
  georreferenciacao : Bool
  tracado : Bool
  afetacaoPrincipal : Bool
  caracteristicasTecnicas : Bool
  dimensaoTipoEUtilizacao : Bool

/-- Source: DL 123/2009 [decreto] art. 24 n.º 1 e 2 (vigor 2017-08-01). The cadastre must be kept current and contain, for each apt infrastructure, location, georeferencing, route, main use, and technical characteristics including size, type and use. -/
def cadastroCompleto24 (c : Cadastro24) (atualizado : Bool) : Bool :=
  atualizado && c.descritivoGeorreferenciado && c.localizacao && c.georreferenciacao && c.tracado
    && c.afetacaoPrincipal && c.caracteristicasTecnicas && c.dimensaoTipoEUtilizacao

/-- Source: DL 123/2009 [decreto] art. 24 n.º 4 a) (vigor 2017-08-01). Information requests from interested companies are answered within 10 days. -/
def respostaPedidoInformacao24 (pedido resposta : Nat) : Bool := dentroDe 10 pedido resposta

/-- Source: DL 123/2009 [decreto] art. 24 n.º 4 b) (vigor 2017-08-01). Clarifying information on location and available capacity is supplied within 10 days of the request. -/
def informacaoCapacidade24 (pedido fornecimento : Nat) : Bool := dentroDe 10 pedido fornecimento

/-- Source: DL 123/2009 [decreto] art. 24 n.º 5 (vigor 2017-08-01). In doubt about aptness, ICP-ANACOM decides on inclusion in the cadastre on the entities' request, weighing their grounds and the infrastructure's usefulness. -/
def anacomDecideInclusao24 (duvidaSobreAptidao pedidoDaEntidade : Bool) : Bool := duvidaSobreAptidao && pedidoDaEntidade

/-- Source: DL 123/2009 [decreto] art. 24 n.º 6 (vigor 2017-08-01). Non-inclusion in the cadastre does not prejudice the right of access to an apt infrastructure. -/
def direitoDeAcesso24 (infraestruturaApta _incluidaNoCadastro : Bool) : Bool := infraestruturaApta

/-- Source: DL 123/2009 [decreto] art. 24 n.º 6 a) e b) (vigor 2017-08-01). Even if not in the cadastre, information requests are answered, and field surveys authorised, within 10 days (surveys on proportionate, non-discriminatory, transparent terms, for reasonable requests that name the network elements). -/
def levantamentoNoTerreno24 (pedidoRazoavel especificaElementos : Bool) (pedido autorizacao : Nat) : Bool :=
  pedidoRazoavel && especificaElementos && dentroDe 10 pedido autorizacao

/-- Source: DL 123/2009 [decreto] art. 24 n.º 7 (vigor 2017-08-01). Disputes follow art. 16 n.ºs 6 and 8; barring exceptional circumstances ANACOM decides within 60 days of the complete request. -/
def prazoDecisao24 (excecionais pedidoCompleto : Bool) (dias : Nat) : Bool := decisaoDentroDoPrazo 60 excecionais pedidoCompleto dias

/-- Source: DL 123/2009 [decreto] art. 24 n.º 3 (vigor 2017-08-01). The entities must post the n.º 2 information in the SIIA, in the format ANACOM sets and within the periods of art. 25 n.ºs 3 to 5. -/
def cadastroNoSIIA24 (publicado : Bool) (c : Cadastro24) : Bool := publicado && cadastroCompleto24 c true

/-! ## Art. 24-A -/

/-- Source: DL 123/2009 [decreto] art. 24-A n.º 1 e 3 (vigor 2017-08-01). Dispensing SIIA publication needs a ground (critical national infrastructure, or information whose access must be restricted for security or public safety) and ANACOM's decision. -/
def dispensaConcedida24A (infraestruturaCritica acessoDeveSerRestringido decisaoDeAnacom : Bool) : Bool :=
  (infraestruturaCritica || acessoDeveSerRestringido) && decisaoDeAnacom

/-- Source: DL 123/2009 [decreto] art. 24-A n.º 2 (vigor 2017-08-01). The holder communicates to ANACOM, within 15 days of taking possession or management, the exact location, grounds and competent entities for the exclusion it seeks. -/
def comunicacaoExclusao24A (posse comunicacao : Nat) (indicaLocalizacaoFundamentosEEntidades : Bool) : Bool :=
  indicaLocalizacaoFundamentosEEntidades && dentroDe 15 posse comunicacao

/-! ## Art. 25 -/

/-- Source: DL 123/2009 [decreto] art. 25 n.º 4 (vigor 2017-08-01). Entities granting rights of way post the art. 25 n.º 1 a) information within 20 days of being given the power. -/
def inclusaoProcedimentosDireitosDePassagem25 (poderes inclusao : Nat) : Bool := dentroDe 20 poderes inclusao

/-- Source: DL 123/2009 [decreto] art. 25 n.º 5 (vigor 2017-08-01). Holders or managers of apt infrastructure post the cadastre and access information within 30 days of taking possession or management. -/
def inclusaoCadastroEAcesso25 (posse inclusao : Nat) : Bool := dentroDe 30 posse inclusao

/-- Source: DL 123/2009 [decreto] art. 25 n.º 6 (vigor 2017-08-01). Changes must be in the SIIA by the fifth working day after approval or occurrence; `c` says which days are working days. -/
def alteracaoDisponibilizada25 (c : Nat → Bool) (aprovacao disponibilizacao : Nat) : Bool :=
  decide (disponibilizacao ≤ Law.Prazos.addC c aprovacao 5)

/-- Source: DL 123/2009 [decreto] art. 25 n.º 2 (vigor 2017-08-01). Entities must keep the information in the SIIA reliable, timely and permanently updated, and give ANACOM what it asks. -/
def informacaoSIIA25 (qualidade fiabilidade tempestividade atualizada prestouEsclarecimentos : Bool) : Bool :=
  qualidade && fiabilidade && tempestividade && atualizada && prestouEsclarecimentos

/-- Art. 24-A n.º 2 (15 days) falls before art. 25 n.º 5 (30 days), both counted from taking possession or management. -/
theorem exclusao_comunicada_antes_do_prazo_de_publicacao (posse : Nat) :
    ∀ x, comunicacaoExclusao24A posse x true = true → ∀ y, inclusaoCadastroEAcesso25 posse y = false → x < y := by
  intro x hx y hy
  simp [comunicacaoExclusao24A, dentroDe] at hx
  simp [inclusaoCadastroEAcesso25, dentroDe] at hy
  omega

/-- Art. 11 n.º 1 read as five calendar days never ends after the fifth working day of art. 25 n.º 6. -/
theorem cinco_dias_11_nao_excedem_25n6 (c : Nat → Bool) (aprov : Nat) :
    aprov + 5 ≤ Law.Prazos.addC c aprov 5 := Law.Prazos.addC_ge c aprov 5

/-! ## Art. 32 -/

/-- Readings of how n.º 3 and n.º 4 fit together. -/
inductive Leitura32
  | n3Fechado
  | n4Acresce
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 32 n.º 3 a) (vigor 2017-08-01). Opposition is allowed if, after the communication, the owners installed within 60 days a collective infrastructure giving the same services and technology. -/
def instalouColetiva32a (comunicacao : Nat) (instalacao : Option Nat) (mesmosServicosETecnologia : Bool) : Bool :=
  mesmosServicosETecnologia &&
    match instalacao with
    | some i => dentroDe 60 comunicacao i
    | none => false

/-- Source: DL 123/2009 [decreto] art. 32 n.º 4 (vigor 2017-08-01). Where the owners decided not to install, or the collective infrastructure is not available after the 60 days, and they do not bear the cost of the change, they may oppose only by a resolution of owners representing at least two thirds of the capital invested. -/
def n4Aplica32 (decidiramNaoInstalar prazoDecorridoSemDisponibilidade encargoSobreOsProprietarios : Bool) : Bool :=
  (decidiramNaoInstalar || prazoDecorridoSemDisponibilidade) && !encargoSobreOsProprietarios

/-- Source: DL 123/2009 [decreto] art. 32 n.º 4 (vigor 2017-08-01). The resolution reaches two thirds of the invested capital when 3 times the capital in favour is at least 2 times the total. -/
def doisTercos32 (capitalAFavor capitalTotal : Nat) : Bool := decide (2 * capitalTotal ≤ 3 * capitalAFavor)

/-- Source: DL 123/2009 [decreto] art. 32 n.º 3 e 4 (vigor 2017-08-01). The owners or administration may oppose an individual installation only in case a) or b) of n.º 3 (already a collective infrastructure with the same services and technology), or, if n.º 4 is an extra ground, by the two-thirds resolution. -/
def podemOporSe32 (l : Leitura32) (casoA casoB n4 : Bool) (capitalAFavor capitalTotal : Nat) : Bool :=
  casoA || casoB ||
    match l with
    | .n3Fechado => false
    | .n4Acresce => n4 && doisTercos32 capitalAFavor capitalTotal

theorem doisTercos32_monotono (f f' t : Nat) (h : f ≤ f') (h2 : doisTercos32 f t = true) :
    doisTercos32 f' t = true := by
  simp [doisTercos32] at *; omega

/-- If n.º 3 is closed, n.º 4 never permits anything: in a n.º 4 case without a) or b) no resolution is enough. -/
theorem n4_vazio_na_leitura_exclusiva (n4 : Bool) (f t : Nat) :
    podemOporSe32 .n3Fechado false false n4 f t = false := by
  simp [podemOporSe32]

/-- The readings differ exactly in a n.º 4 case with a two-thirds resolution and neither a) nor b). -/
theorem leituras32_divergem (a b n4 : Bool) (f t : Nat) :
    podemOporSe32 .n3Fechado a b n4 f t ≠ podemOporSe32 .n4Acresce a b n4 f t ↔
      (a = false ∧ b = false ∧ n4 = true ∧ doisTercos32 f t = true) := by
  cases a <;> cases b <;> cases n4 <;> cases h : doisTercos32 f t <;> simp [podemOporSe32, h]

/-! ## Art. 33 -/

/-- Source: DL 123/2009 [decreto] art. 33 n.º 2 (vigor 2017-08-01). Access to private ITUR cannot be conditioned on any payment or other consideration to the owners or administrations. -/
def condicionamentoPermitido33 (iturPrivada exigeContrapartida : Bool) : Bool := !(iturPrivada && exigeContrapartida)

/-- Effect of an exclusivity clause on ITUR access. -/
inductive Efeito33
  | valida
  | nula
  | resolvidoOuReduzido
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 33 n.º 3 (vigor 2017-08-01). Exclusivity clauses are forbidden and void; contracts made before the decree-law that contain them must be resolved or reduced. -/
def efeitoExclusividade33 (clausulaDeExclusividade contratoAnteriorAoDecretoLei : Bool) : Efeito33 :=
  if !clausulaDeExclusividade then .valida
  else if contratoAnteriorAoDecretoLei then .resolvidoOuReduzido else .nula

/-- Source: DL 123/2009 [decreto] art. 33 n.º 4 (vigor 2017-08-01). A manager of public ITUR that also provides electronic communications services may begin serving the customers of those ITUR only after publishing the conditions of art. 33 and art. 31 n.ºs 7 and 8. -/
def podeIniciarServicos33 (gestoraTambemPrestaServicos condicoesPublicadas : Bool) : Bool :=
  !gestoraTambemPrestaServicos || condicoesPublicadas

/-- Source: DL 123/2009 [decreto] art. 33 n.º 5 (vigor 2017-08-01). If no agreement on public ITUR access is reached within 30 days of receiving the request, either party may ask ANACOM for a binding decision. -/
def podeSolicitarAnacom33 (houveAcordo : Bool) (recepcao hoje : Nat) : Bool := !houveAcordo && passou 30 recepcao hoje

/-- Source: DL 123/2009 [decreto] art. 33 n.º 7 (vigor 2017-08-01). Barring exceptional circumstances ANACOM decides within 60 days of the request, provided the applicant supplied all facts. -/
def prazoDecisao33 (excecionais requerenteFacultouTudo : Bool) (dias : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais requerenteFacultouTudo dias

/-- Art. 33 n.º 2 protects only private ITUR: for public ITUR payment may be asked. -/
theorem n2_so_protege_privadas : condicionamentoPermitido33 false true = true ∧ condicionamentoPermitido33 true true = false := by
  decide

/-! ## Arts. 38, 42, 43 and 50 -/

/-- Continuing training: at least 50 hours in each period of five years (arts. 38 e) and 43 n.º 1 f)). -/
def formacaoContinua (horasNoPeriodoDeCincoAnos : Nat) : Bool := decide (50 ≤ horasNoPeriodoDeCincoAnos)

theorem formacao_monotona (h h' : Nat) (hh : h ≤ h') (H : formacaoContinua h = true) : formacaoContinua h' = true := by
  simp [formacaoContinua] at *; omega

/-- Duties of the ITUR designer (art. 38). -/
structure Projetista38 where
  projetoConformeAoArt39 : Bool
  termoEmitido : Bool
  assinaturaDoProjeto : Nat
  submissoesDoTermo : List Nat
  acompanhouAObra : Bool
  confirmouNoLivroDeObra : Bool
  horasDeFormacao : Nat

/-- Source: DL 123/2009 [decreto] art. 38 (vigor 2017-08-01). The designer follows the art. 39 rules, issues the responsibility statement, submits it to ANACOM and the promoter within 10 days of signing the project, follows the works and confirms in the site book, and trains 50 hours per five years. -/
def cumpre38 (p : Projetista38) : Bool :=
  p.projetoConformeAoArt39 && p.termoEmitido && todasDentroDe 10 p.assinaturaDoProjeto p.submissoesDoTermo
    && p.acompanhouAObra && p.confirmouNoLivroDeObra && formacaoContinua p.horasDeFormacao

/-- Categories of ITUR installer in art. 41 n.º 1 b). -/
inductive Instalador41
  | duplaCertificacao
  | tecnicoDeAreasAfins
  | cidadaoUEEEE
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 42 n.º 1 (vigor 2013-09-08). Practising as an ITUR installer in Portugal needs a valid title from ICP-ANACOM for the first two categories of art. 41 n.º 1 b). -/
def exigeTitulo42 (c : Instalador41) : Bool :=
  match c with
  | .duplaCertificacao => true
  | .tecnicoDeAreasAfins => true
  | .cidadaoUEEEE => false

/-- Source: DL 123/2009 [decreto] art. 42 n.º 2 e 3 (vigor 2013-09-08). A recognition of foreign qualifications (n.º 2) issues the title with its own decision; otherwise ICP-ANACOM has 20 days from the request and silence is deferral. -/
def decisaoTitulo42 (reconhecimentoDeQualificacoesEstrangeiras : Bool) (decisao : Option (Nat × Bool)) (decorrido : Nat) : Resultado :=
  if reconhecimentoDeQualificacoesEstrangeiras then
    match decisao with
    | some (_, fav) => .expresso fav
    | none => .pendente
  else silencio 20 decisao decorrido

/-- Source: DL 123/2009 [decreto] art. 42 n.º 3 (vigor 2013-09-08). In tacit deferral the proofs of submission of the request and of paying the fee serve as the title. -/
def tituloValido42 (r : Resultado) (comprovativoDoPedido taxaPaga : Bool) : Bool :=
  match r with
  | .expresso fav => fav
  | .tacito => comprovativoDoPedido && taxaPaga
  | .pendente => false

/-- Source: DL 123/2009 [decreto] art. 42 n.º 4 (vigor 2013-09-08). References to ICP-ANACOM-qualified installers include the third category, unless the rule says otherwise. -/
def abrangidoPorReferencias42 (c : Instalador41) (regraExcluiTerceiraCategoria : Bool) : Bool :=
  match c with
  | .cidadaoUEEEE => !regraExcluiTerceiraCategoria
  | _ => true

/-- Duties of the ITUR installer (art. 43 n.º 1). -/
structure Instalador43 where
  informacaoDoTituloAtualizada : Bool
  materiaisConformes : Bool
  instalouConformeAoProjeto : Bool
  termoDeExecucaoEmitido : Bool
  conclusaoDaInstalacao : Nat
  submissoesDoTermo : List Nat
  horasDeFormacao : Nat

/-- Source: DL 123/2009 [decreto] art. 43 n.º 1 (vigor 2017-08-01). The installer keeps the title information current (where it applies), uses conforming equipment, installs per the project, issues the execution statement and submits it to all recipients within 10 days of finishing, and trains 50 hours per five years. -/
def cumpre43 (i : Instalador43) (temTituloAnacom : Bool) : Bool :=
  (!temTituloAnacom || i.informacaoDoTituloAtualizada) && i.materiaisConformes && i.instalouConformeAoProjeto
    && i.termoDeExecucaoEmitido && todasDentroDe 10 i.conclusaoDaInstalacao i.submissoesDoTermo
    && formacaoContinua i.horasDeFormacao

/-- Source: DL 123/2009 [decreto] art. 43 n.º 3 (vigor 2017-08-01). ANACOM approves the model of the execution statement and the conditions of issuing it. -/
def modeloAprovado43 (aprovadoPelaAnacom : Bool) : Bool := aprovadoPelaAnacom

/-- Source: DL 123/2009 [decreto] art. 43 n.º 4 (vigor 2017-08-01). Connecting ITUR to public networks and providing services is allowed only after the execution statement is issued and submitted to ANACOM. -/
def ligacaoPermitida43 (termoEmitido submetidoAAnacom : Bool) : Bool := termoEmitido && submetidoAAnacom

/-- Source: DL 123/2009 [decreto] art. 50 n.º 1 (vigor 2017-08-01). Altering public or private ITUR (for example for optical fibre) must be preceded by a simplified technical project by a qualified designer, carried out by a qualified installer, following the ITUR manual. -/
def alteracaoRegular50 (projetoSimplificado projetistaHabilitado instaladorHabilitado conformeAoManual : Bool) : Bool :=
  projetoSimplificado && projetistaHabilitado && instaladorHabilitado && conformeAoManual

/-- Source: DL 123/2009 [decreto] art. 50 n.º 2 (vigor 2017-08-01). Designer and installer deliver their responsibility statements to the owner or administration, the requesting owners or users, and ICP-ANACOM within 10 days of completion. -/
def termosEntregues50 (conclusao : Nat) (entregasDoProjetista entregasDoInstalador : List Nat) : Bool :=
  todasDentroDe 10 conclusao entregasDoProjetista && todasDentroDe 10 conclusao entregasDoInstalador

/-- Delivery to every recipient is within the period iff the latest delivery is. -/
theorem todasDentroDe_iff (n i : Nat) (l : List Nat) :
    todasDentroDe n i l = true ↔ ∀ x ∈ l, x ≤ i + n := by
  simp [todasDentroDe, dentroDe, List.all_eq_true]

/-! ## Arts. 45 and 49 -/

/-- Source: DL 123/2009 [decreto] art. 45 n.º 1 (vigor 2013-09-08). ICP-ANACOM certifies private ITUR training bodies, following the general certification rules with the listed adaptations. -/
def certificadoraCompetente45 (entidade : Bool) : Bool := entidade

/-- Source: DL 123/2009 [decreto] art. 45 n.º 2 (vigor 2013-09-08). The certification, express or tacit, is reported electronically to the ministry's central service within 10 days. -/
def comunicacaoCertificacao45 (certificacao comunicacao : Nat) (porMeioEletronico : Bool) : Bool :=
  porMeioEletronico && dentroDe 10 certificacao comunicacao

/-- Source: DL 123/2009 [decreto] art. 45 n.º 3 (vigor 2013-09-08). The certification procedure starts after the fees are paid, when the application is filed. -/
def procedimentoIniciado45 (taxasPagas : Bool) : Bool := taxasPagas

/-- Duties of an ITUR training body (art. 49). -/
structure Formadora49 where
  ministraCursos : Bool
  equipamentosConformes : Bool
  formadoresHabilitados : Bool
  planoDeCalibracao : Bool
  fimDoCurso : Nat
  informacaoDeFormandos : Nat
  comunicacaoPrevia : Nat
  inicioDaAcao : Nat
  indicaLocalDataHora : Bool

/-- Source: DL 123/2009 [decreto] art. 49 (vigor 2017-08-01). The body gives courses, uses equipment meeting ANACOM's requirements, uses qualified trainers, calibrates equipment under a documented plan, reports trainees' results within 15 days of the end of each course, and tells ANACOM beforehand of each action with place, date and time. -/
def cumpre49 (f : Formadora49) : Bool :=
  f.ministraCursos && f.equipamentosConformes && f.formadoresHabilitados && f.planoDeCalibracao
    && dentroDe 15 f.fimDoCurso f.informacaoDeFormandos
    && decide (f.comunicacaoPrevia < f.inicioDaAcao) && f.indicaLocalDataHora

/-! ## Art. 52 -/

/-- Who answers for the conformity of ITUR equipment. -/
inductive Responsavel52
  | fabricante
  | representanteNaUE
  | importadorDireto
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 52 n.º 1 e 2 (vigor 1900-01-01). The manufacturer, or its representative seated in the EU, demonstrates conformity; if neither is seated in the EU, the person who imports directly does. -/
def responsavel52 (fabricanteNaUE temRepresentanteNaUE : Bool) : Responsavel52 :=
  if fabricanteNaUE then .fabricante
  else if temRepresentanteNaUE then .representanteNaUE
  else .importadorDireto

/-- Literal reading of n.º 2: if the manufacturer is not seated in the EU the importer answers, even when it has a
representative seated in the EU. -/
def responsavel52Literal (fabricanteNaUE _temRepresentanteNaUE : Bool) : Responsavel52 :=
  if fabricanteNaUE then .fabricante else .importadorDireto

/-- The readings differ exactly for a manufacturer outside the EU that has a representative seated in the EU
(n.º 1 makes the representative answer, the literal n.º 2 the importer). -/
theorem leituras52_divergem (f r : Bool) :
    responsavel52 f r ≠ responsavel52Literal f r ↔ (f = false ∧ r = true) := by
  cases f <;> cases r <;> decide

/-- Source: DL 123/2009 [decreto] art. 52 n.º 3 (vigor 1900-01-01). The information on the equipment must be kept available to ICP-ANACOM for at least 10 years after the last unit is placed on the market. -/
def conservacaoCumprida52 (colocacaoDoUltimoExemplar disponivelAte : Date) : Bool :=
  decide (addYears colocacaoDoUltimoExemplar 10 ≤ disponivelAte)

end Law.Acts.DL_123_2009.P001
