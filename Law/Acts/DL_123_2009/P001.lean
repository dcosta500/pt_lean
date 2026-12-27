import Law.Common
import Law.Prazos.Auxiliares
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
* Days are `Nat` day numbers (`Date.toDays`). The first day is not counted.
* Administrative periods: «À contagem dos prazos administrativos previstos no presente decreto-lei
  aplicam-se as regras constantes do artigo 87.º do Código do Procedimento Administrativo» (art.
  107, vigor 2017-08-01). They run in working days and an end on a day the service is closed moves
  (`fimPrazo`, `dentroDe`). The answers of an entity of art. 2 to an access or information request
  (arts. 13 n.º 3, 20 n.º 3 and 24 n.ºs 4 and 6) are read as administrative, also when the entity
  is a company; in the other reading they are continuous days.
* Periods read as not administrative are continuous days: the works and the new agreement between
  the parties (arts. 20 n.º 4 and 20-A n.º 4) and the installation by the owners (art. 32 n.º 3
  a)), where an end on a Sunday or holiday moves (`fimCorrido`); the announcement of works (art. 9
  n.ºs 3, 5 and 6), where the end is not moved: the adhesion period is a number of days that the
  promoter sets, read as a duration (in the other reading its end moves too); and the 30 days that
  must have passed without agreement or removal (arts. 19 n.º 7, 22 n.º 4 and 33 n.º 5; `passou`),
  which are elapsed time and are not moved. If art. 107 also covers them, they are working days.
* Art. 25 n.º 6 says «dia útil»: the fifth one is counted in the same calendar.
* Tacit decisions (`silencio`): within the period an express decision counts; if none was taken within it,
  the silence has the effect the article gives (approval, acceptance, favourable opinion, deferral). A decision
  taken after the period does not undo the tacit effect (the statute does not say otherwise).
  Other reading, of the CPA (DL 4/2015 [anexo] art. 130 n.º 2): there is no tacit grant if the
  notice of the decision is sent by the first working day after the end of the period.
* Facts the statute leaves to judgment ("em condições justas e razoáveis", "tecnicamente viável",
  "não prejudique o bom funcionamento", orientation to costs, ...) are `Bool` inputs.
* Art. 19 n.º 7: "decorridos 30 dias sobre a data da receção" is read as `receção + 30 < hoje`; art. 33 n.º 5
  ("não consigam chegar a acordo no prazo de 30 dias") the same.
* Art. 20 n.º 4: the 120 days start at the deferral; the statute does not say when a tacit acceptance is
  "deferral", so the start day is an input.
* Art. 22 n.º 4: "no prazo de 30 dias contados a partir da data do pedido de desocupação" has two readings,
  `Leitura22`: the manager may act once the 30 days have run, or (literally) only inside them. In
  both it may only remove what the company had to remove under n.º 3 (`deveRemover22`).
* Arts. 38 c), 43 n.º 1 e) and 50 n.º 2: the statement goes to every person the article names, each
  with its own date; one that is missing breaches the duty.
* Art. 50 n.º 2: «respectiva conclusão» is read as the end of the project for the designer and of
  the installation for the installer. Other reading: the end of the alteration, for both.
* Art. 49 f): «previamente» does not exclude a communication on the day of the action, before it.
* Art. 32 n.ºs 3 and 4: n.º 3 says opposition is possible "só" in cases a) and b); n.º 4 then regulates
  opposition when a) failed. `Leitura32` keeps both: n.º 3 closed, or n.º 4 an extra ground.
* Art. 42: n.º 3 applies "fora dos casos previstos no número anterior", so a recognition of foreign
  qualifications (n.º 2) follows the deadlines of the other act and has no tacit rule here.
* Art. 52 n.º 2: "o fabricante ou o seu representante não estar sediado" is read as "neither is in the EU"
  (`responsavel52`); the literal "either" reading is `responsavel52Literal`.

## Findings
None claimed. Observed readings: `leituras22_disjuntas`, `n4_vazio_na_leitura_exclusiva`,
`leituras52_divergem`; gaps without sanction: `sem_novo_acordo_condicoes_originais_persistem`,
`janela_aceitacao_tacita_ate_litigio` (not in every calendar:
`litigio_antes_da_aceitacao_tacita`), `adesao_sem_limite_superior`.

## Notes (not findings)
* Art. 24 n.º 3 sends to «os prazos previstos nos n.os 3 a 5 do artigo 25.º», but n.º 3 of that
  article has no period: they are in its n.ºs 4 to 6. The periods that apply are the same.
* The Lei 5/2004, to which several articles refer, was revoked by the Lei 16/2022 [decreto] art. 11
  a). Its art. 8 reads those references as made to the law it approves.

## Left out
Principles and purely programmatic text: art. 6 n.º 2 "preferencialmente por meios eletrónicos", art. 9 n.º 7 and
n.º 8, art. 11 n.º 2, art. 13 n.º 1 and 2 beyond the access duty itself, art. 16 n.º 6 (contraditório,
proportionality), art. 20 n.º 7 and 8, art. 22 n.º 1, art. 23 n.ºs 4 to 6, art. 25 n.ºs 1, 3 and 7,
art. 33 n.º 1 and 6.

Rules with content: art. 24 n.º 8 (for a regulated holder, the opinion of its regulator, as in art.
19 n.ºs 8 and 9); art. 24-A n.º 4 (ANACOM may list cases of dispensation) and n.º 5 (the opinions
follow art. 92 of the CPA).

Rules that only name a body: the hearing before the guidelines (art. 11 n.ºs 4 and 5), the approval
of the model of the statement by ANACOM (art. 43 n.º 3) and ANACOM as the certifying body (art. 45
n.º 1 a)). References to other acts (Lei 5/2004, Lei 9/2009, CPA) are only inputs.
-/

namespace Law.Acts.DL_123_2009.P001
open Law Law.Date
open Law.LGT.Deadlines (addYears)
open Law.Prazos (addC_mono_k calendario ccEnd cpaEnd roll roll_mono)

/-! ## Common pieces -/

/-- Outcome of a decision subject to a tacit rule. `tacito` always has the favourable effect the article gives. -/
inductive Resultado
  | pendente
  | expresso (favoravel : Bool)
  | tacito
  deriving DecidableEq, Repr

/-- The period of `n` days after `inicio` has fully passed on day `hoje`. -/
def passou (n inicio hoje : Nat) : Bool := decide (inicio + n < hoje)

/-- Last day of an administrative period of `n` days that starts with an event on `inicio`.

Source: DL 123/2009 [decreto] art. 107 (vigor 2017-08-01);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def fimPrazo (inicio n : Nat) : Nat := cpaEnd calendario false inicio n

/-- Last day of a period of `n` continuous days that starts with an event on `inicio`.

Source: DL 47344/1966 [anexo] art. 279 b) e e) (vigor 1900-01-01). -/
def fimCorrido (inicio n : Nat) : Nat := ccEnd calendario inicio n

/-- A longer administrative period with the same start does not end earlier. -/
theorem fimPrazo_mono (inicio : Nat) {a b : Nat} (h : a ≤ b) :
    fimPrazo inicio a ≤ fimPrazo inicio b := by
  simp only [fimPrazo, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  exact roll_mono calendario.opn (addC_mono_k calendario.biz inicio h)

/-- An act done on day `fim` is within an administrative period of `n` days from `inicio`. -/
def dentroDe (n inicio fim : Nat) : Bool := decide (fim ≤ fimPrazo inicio n)

/-- Every delivery was made, and within an administrative period of `n` days from `inicio`. A
missing one is `none`. -/
def todasDentroDe (n inicio : Nat) (entregas : List (Option Nat)) : Bool :=
  entregas.all fun e => e.any (dentroDe n inicio)

/-- Tacit rule: `fim` is the last day of the period and `decisao = some (d, fav)` an express
decision on day `d` with the given sense. An express decision counts only if taken by `fim` and
already taken on `hoje`; otherwise, once the period has passed, the silence applies. -/
def silencio (fim : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  match decisao with
  | some (d, fav) =>
    if d ≤ fim ∧ d ≤ hoje then .expresso fav
    else if fim < hoje then .tacito else .pendente
  | none => if fim < hoje then .tacito else .pendente

theorem silencio_apos_prazo (fim hoje : Nat) (h : fim < hoje) :
    silencio fim none hoje = .tacito := by
  simp [silencio, h]

theorem decisao_tempestiva_prevalece (fim d hoje : Nat) (fav : Bool)
    (h1 : d ≤ fim) (h2 : d ≤ hoje) :
    silencio fim (some (d, fav)) hoje = .expresso fav := by
  simp [silencio, h1, h2]

/-- A decision taken after the period does not stop the tacit effect (reading: the statute is silent). -/
theorem decisao_tardia_nao_desfaz (fim d hoje : Nat) (fav : Bool)
    (h1 : fim < d) (h2 : fim < hoje) :
    silencio fim (some (d, fav)) hoje = .tacito := by
  have : ¬ (d ≤ fim) := by omega
  simp [silencio, this, h2]

theorem nunca_pendente_apos_prazo (fim : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat)
    (h : fim < hoje) : silencio fim decisao hoje ≠ .pendente := by
  unfold silencio
  rcases decisao with _ | ⟨d, fav⟩
  · simp [h]
  · by_cases hd : d ≤ fim ∧ d ≤ hoje <;> simp [hd, h]

theorem pendente_sem_decisao_no_prazo (fim hoje : Nat) (h : hoje ≤ fim) :
    silencio fim none hoje = .pendente := by
  have : ¬ (fim < hoje) := by omega
  simp [silencio, this]

/-- Prior opinion of a consulted entity: satisfied if it exists (express or tacit) or if the entity is not
subject to the consultation. -/
def parecerPrevio (aplica : Bool) (r : Resultado) : Bool := !aplica || decide (r ≠ .pendente)

/-- After the period of the opinion the prior-opinion requirement is always met: silence is an opinion. -/
theorem parecer_previo_cumprido_apos_prazo (fim : Nat) (dec : Option (Nat × Bool)) (hoje : Nat)
    (aplica : Bool) (h : fim < hoje) :
    parecerPrevio aplica (silencio fim dec hoje) = true := by
  have := nunca_pendente_apos_prazo fim dec hoje h
  simp [parecerPrevio, this]

/-- Duty to justify specifically a decision contrary to an opinion. -/
def fundamentacaoEspecifica (contraria fundamentou : Bool) : Bool := !contraria || fundamentou

/-- A deadline of `limite` days from `inicio` for ANACOM to decide, "salvo circunstâncias
excecionais", that applies only while the condition on the applicant (`prazoAplica`, e.g. complete
request) holds. -/
def decisaoDentroDoPrazo (limite : Nat) (excecionais prazoAplica : Bool) (inicio decisao : Nat) :
    Bool :=
  excecionais || !prazoAplica || dentroDe limite inicio decisao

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

/-- Procedures of a concessionaire need the grantor's approval within 20 days of receipt; silence
is approval.

Source: DL 123/2009 [decreto] art. 6 n.º 4 e 5 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def aprovacao6 (recepcao : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo recepcao 20) decisao hoje

/-- Municipal public-domain rights of way: at most 30 days from the request to the decision; if
the câmara does not decide, the right is granted.

Source: DL 123/2009 [decreto] art. 6 n.º 6 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def atribuicaoMunicipal6 (pedido : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo pedido 30) decisao hoje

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

/-- Technical instructions must be published in the SIIA within five days of their approval.

Source: DL 123/2009 [decreto] art. 11 n.º 1 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def publicacaoInstrucoes11 (aprovacao publicacao : Nat) : Bool := dentroDe 5 aprovacao publicacao

/-- Source: DL 123/2009 [decreto] art. 11 n.º 3 (vigor 2017-08-01). A company is bound only by instructions already published in the SIIA on the day the request or prior communication is filed. -/
def instrucaoVincula11 (publicada : Option Nat) (pedido : Nat) : Bool :=
  match publicada with
  | some p => decide (p ≤ pedido)
  | none => false

/-- Publishing on time (within the five days) does not bind a company whose request came earlier. -/
theorem publicacao_tempestiva_pode_nao_vincular (aprov pub pedido : Nat)
    (_h : publicacaoInstrucoes11 aprov pub = true) (hp : pedido < pub) :
    instrucaoVincula11 (some pub) pedido = false := by
  simp [instrucaoVincula11]; omega

/-! ## Art. 13 -/

/-- Source: DL 123/2009 [decreto] art. 13 n.º 1 e 2 (vigor 2017-08-01). Entities of art. 2 must give access on fair, reasonable, equal, transparent, non-discriminatory terms with cost-oriented remuneration. -/
def acessoRegular13 (entidadeDoArt2 condicoesJustas igualdade transparencia naoDiscriminacao remuneracaoOrientadaCustos : Bool) : Bool :=
  !entidadeDoArt2 || (condicoesJustas && igualdade && transparencia && naoDiscriminacao && remuneracaoOrientadaCustos)

/-- Every access request must be assessed and answered within 20 days of effective receipt.

Source: DL 123/2009 [decreto] art. 13 n.º 3 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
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
  infraestruturaEletricaGasOuPetroleo : Bool
  ouviuDGEG : Bool
  entidadePublicaIndicada : Bool
  ouviuEntidadePublicaIndicada : Bool
  pedidoPorTerceiro : Bool
  ouviuRequerente : Bool

/-- ANACOM must hear the holder, the sector regulator if any, the DGEG for electricity, gas or oil,
any public entity named by the holder, and the applicant when it is a third party.

Source: DL 123/2009 [decreto] art. 16 n.º 3 (vigor 2017-08-01). -/
def audicoesCompletas16 (a : Audicoes16) : Bool :=
  a.ouviuDetentora && (!a.existeReguladorSetorial || a.ouviuReguladorSetorial)
    && (!a.infraestruturaEletricaGasOuPetroleo || a.ouviuDGEG)
    && (!a.entidadePublicaIndicada || a.ouviuEntidadePublicaIndicada)
    && (!a.pedidoPorTerceiro || a.ouviuRequerente)

/-- Consulted entities have 15 days; not giving an opinion within it counts as a favourable
opinion.

Source: DL 123/2009 [decreto] art. 16 n.º 4 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def parecer16 (consulta : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo consulta 15) decisao hoje

/-- Source: DL 123/2009 [decreto] art. 16 n.º 5 (vigor 2017-08-01). A decision contrary, in whole or part, to the opinions of public entities must give specific reasons for not following them. -/
def fundamentacao16 (contrariaAosPareceres fundamentou : Bool) : Bool := fundamentacaoEspecifica contrariaAosPareceres fundamentou

/-- Barring exceptional circumstances, ANACOM decides within 120 days of the complete request,
provided the applicant supplied all facts.

Source: DL 123/2009 [decreto] art. 16 n.º 6 a) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def prazoDecisao16 (excecionais requerenteFacultouTudo : Bool) (pedido decisao : Nat) : Bool :=
  decisaoDentroDoPrazo 120 excecionais requerenteFacultouTudo pedido decisao

/-- The request must be made within one year of the start of the dispute. The anniversary is inside
and, if the service is closed on it, the end passes to the next working day. The same limit applies
to the disputes of arts. 22 n.º 6 and 24 n.º 7.

Source: DL 123/2009 [decreto] arts. 16 n.º 8, 22 n.º 6, 24 n.º 7 and 107 (vigor 2017-08-01); DL
4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def pedidoTempestivo16 (inicioLitigio pedido : Date) : Bool :=
  decide (pedido.toDays ≤ roll calendario.opn (addYears inicioLitigio 1).toDays)

/-- Dispute started on 7 March 2025: the anniversary is a Saturday, and a request on Monday, 9 March
2026, is still in time. -/
example :
    pedidoTempestivo16 ⟨2025, 3, 7⟩ ⟨2026, 3, 9⟩ = true ∧
      pedidoTempestivo16 ⟨2025, 3, 7⟩ ⟨2026, 3, 10⟩ = false := by
  decide +kernel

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

/-- Access rules of a concessionaire need the grantor's approval within 20 days of receipt;
silence is approval.

Source: DL 123/2009 [decreto] art. 18 n.º 2 e 3 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def aprovacao18 (recepcao : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo recepcao 20) decisao hoje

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

/-- The managing entity gives ANACOM the evidence within 30 days.

Source: DL 123/2009 [decreto] art. 19 n.º 6 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def elementosAnacom19 (pedido entrega : Nat) : Bool := dentroDe 30 pedido entrega

/-- Source: DL 123/2009 [decreto] art. 19 n.º 7 (vigor 2017-08-01). The parties may go to ANACOM about specific terms once 30 days have passed since the access request was received. -/
def podeRecorrerAnacom19 (recepcaoPedidoAcesso hoje : Nat) : Bool := passou 30 recepcaoPedidoAcesso hoje

/-- Barring exceptional circumstances ANACOM decides within 60 days of the request, provided the
applicant supplied all facts.

Source: DL 123/2009 [decreto] art. 19 n.º 7 a) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def prazoDecisao19 (excecionais requerenteFacultouTudo : Bool) (pedido decisao : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais requerenteFacultouTudo pedido decisao

/-- The sector regulator has an unextendable 15 days; no opinion counts as a favourable opinion.

Source: DL 123/2009 [decreto] art. 19 n.º 8 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def parecerRegulador19 (consulta : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo consulta 15) decisao hoje

/-- Source: DL 123/2009 [decreto] art. 19 n.º 8 (vigor 2017-08-01). When the entity is regulated, ANACOM must have the sector regulator's opinion (express or tacit) before deciding. -/
def parecerPrevio19 (entidadeRegulada : Bool) (r : Resultado) : Bool := parecerPrevio entidadeRegulada r

/-- Source: DL 123/2009 [decreto] art. 19 n.º 9 (vigor 2017-08-01). A decision contrary to the regulator's opinion must give specific reasons. -/
def fundamentacao19 (contraria fundamentou : Bool) : Bool := fundamentacaoEspecifica contraria fundamentou

/-! ## Art. 20 -/

/-- Source: DL 123/2009 [decreto] art. 20 n.º 1 e 2 (vigor 2017-08-01). The request goes to the holder or manager and must specify the network elements, the zone and the timetable. -/
def pedidoCompleto20 (dirigidoAoDetentor especificaElementos especificaZona especificaCalendario : Bool) : Bool :=
  dirigidoAoDetentor && especificaElementos && especificaZona && especificaCalendario

/-- The request is decided within 20 days of effective receipt; with no express decision it is
deemed accepted.

Source: DL 123/2009 [decreto] art. 20 n.º 3 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def pedidoAcesso20 (recepcao : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  silencio (fimPrazo recepcao 20) decisao hoje

/-- After deferral the installation must be finished within 120 days or the right lapses;
`conclusao = none` means not yet finished on day `hoje`.

Source: DL 123/2009 [decreto] art. 20 n.º 4 (vigor 2017-08-01); DL 47344/1966 [anexo] art. 279 b)
e e) (vigor 1900-01-01). -/
def caducou20 (deferimento : Nat) (conclusao : Option Nat) (hoje : Nat) : Bool :=
  decide (fimCorrido deferimento 120 < hoje)
    && conclusao.all (fun c => decide (fimCorrido deferimento 120 < c))

/-- Source: DL 123/2009 [decreto] art. 20 n.º 5 (vigor 2017-08-01). The holder issues the declaration certifying the right together with the deferral. -/
def declaracaoConjunta20 (deferimento declaracao : Nat) : Bool := decide (declaracao = deferimento)

/-- For a tacitly accepted request ANACOM certifies the right within 10 days of the certification
request, which must include proof of the access request.

Source: DL 123/2009 [decreto] art. 20 n.º 6 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def certificacaoTempestiva20 (pedidoCertificacao certificacao : Nat) (comprovativoDoPedido : Bool) : Bool :=
  comprovativoDoPedido && dentroDe 10 pedidoCertificacao certificacao

/-- An answer within the 20 days of art. 13 n.º 3 (taken as the express decision of art. 20 n.º 3)
rules out tacit acceptance. -/
theorem resposta_tempestiva_exclui_aceitacao_tacita (recepcao resposta : Nat) (b : Bool)
    (hoje : Nat) (h : respostaTempestiva13 recepcao resposta = true) (hh : resposta ≤ hoje) :
    pedidoAcesso20 recepcao (some (resposta, b)) hoje ≠ .tacito := by
  simp only [respostaTempestiva13, dentroDe, decide_eq_true_eq] at h
  simp [pedidoAcesso20, silencio, h, hh]

/-- Request received on 2 March 2026: an answer on 30 March is in time, one on 31 March is not. In
continuous days the period would have ended on 22 March. -/
theorem resposta13_dias_uteis :
    respostaTempestiva13 (toDays ⟨2026, 3, 2⟩) (toDays ⟨2026, 3, 30⟩) = true ∧
      respostaTempestiva13 (toDays ⟨2026, 3, 2⟩) (toDays ⟨2026, 3, 31⟩) = false := by
  decide +kernel

/-- A request received on 2 March 2026 is accepted tacitly from 31 March, and on 1 April it cannot
yet be taken to ANACOM (art. 19 n.º 7). -/
theorem janela_aceitacao_tacita_ate_litigio :
    pedidoAcesso20 (toDays ⟨2026, 3, 2⟩) none (toDays ⟨2026, 3, 31⟩) = .tacito ∧
      podeRecorrerAnacom19 (toDays ⟨2026, 3, 2⟩) (toDays ⟨2026, 4, 1⟩) = false := by
  decide +kernel

/-- That window does not always exist: a request received on 27 March 2025 can be taken to ANACOM
on 28 April, the last of the 20 working days, when there is no tacit acceptance yet. The 30th day is
Saturday, 26 April, so the example holds even if an end on a Sunday or a holiday moved. -/
theorem litigio_antes_da_aceitacao_tacita :
    pedidoAcesso20 (toDays ⟨2025, 3, 27⟩) none (toDays ⟨2025, 4, 28⟩) = .pendente ∧
      podeRecorrerAnacom19 (toDays ⟨2025, 3, 27⟩) (toDays ⟨2025, 4, 28⟩) = true := by
  decide +kernel

/-- The 120 days: finishing on the last day is in time; one day later the right has lapsed. On the
last day itself nothing has lapsed yet. -/
theorem caducidade20_limite (d : Nat) :
    let fim := fimCorrido d 120
    caducou20 d (some fim) (fim + 400) = false ∧ caducou20 d (some (fim + 1)) (fim + 400) = true ∧
      caducou20 d none fim = false := by
  simp [caducou20]

/-- Deferral on 28 February 2026: the 120th day is Sunday, 28 June, so finishing on the 29th is in
time and on the 30th is not. -/
theorem caducidade20_fim_ao_domingo :
    caducou20 (toDays ⟨2026, 2, 28⟩) (some (toDays ⟨2026, 6, 29⟩)) (toDays ⟨2026, 7, 10⟩) = false ∧
      caducou20 (toDays ⟨2026, 2, 28⟩) (some (toDays ⟨2026, 6, 30⟩)) (toDays ⟨2026, 7, 10⟩) =
        true := by
  decide +kernel

/-- With the same deferral, works that will only finish on 10 July have not lapsed on 10 March: the
120 days are still running. -/
theorem sem_caducidade20_antes_do_fim :
    caducou20 (toDays ⟨2026, 2, 28⟩) (some (toDays ⟨2026, 7, 10⟩)) (toDays ⟨2026, 3, 10⟩) =
      false := by
  decide +kernel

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

/-- The new access agreement is due within 30 days of the judgment becoming final.

Source: DL 123/2009 [decreto] art. 20-A n.º 4 (vigor 2017-08-01); DL 47344/1966 [anexo] art. 279
b) e e) (vigor 1900-01-01). -/
def novoAcordoTempestivo20A (transito acordo : Nat) : Bool :=
  decide (acordo ≤ fimCorrido transito 30)

/-- Judgment final on 6 March 2026: the 30th day is Easter Sunday, 5 April, and an agreement on the
6th is still in time. -/
example :
    novoAcordoTempestivo20A (toDays ⟨2026, 3, 6⟩) (toDays ⟨2026, 4, 6⟩) = true ∧
      novoAcordoTempestivo20A (toDays ⟨2026, 3, 6⟩) (toDays ⟨2026, 4, 7⟩) = false := by
  decide +kernel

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

/-- Elements of a company's network in the infrastructure of another (n.º 3). -/
structure Elementos22 where
  emUso : Bool
  usoPrevistoNoAnoSeguinte : Bool
  /-- The holder or manager needs the infrastructure. -/
  necessariaAoDetentor : Bool
  /-- Another company has shown interest in placing its elements there. -/
  necessariaAOutraEmpresa : Bool

/-- A company must remove, at its cost, unused elements not planned for use in the next year when
the infrastructure is needed by its holder or by another interested company.

Source: DL 123/2009 [decreto] art. 22 n.º 3 (vigor 2017-08-01). -/
def deveRemover22 (e : Elementos22) : Bool :=
  !e.emUso && !e.usoPrevistoNoAnoSeguinte && (e.necessariaAoDetentor || e.necessariaAOutraEmpresa)

/-- Readings of the 30 days of n.º 4. -/
inductive Leitura22
  | aposOPrazo
  | dentroDoPrazo
  deriving DecidableEq, Repr

/-- If the company did not remove the elements it had to remove, the manager (or an interested
company with its agreement) may do it at the company's cost, within 30 days from the request to
vacate; the reading decides whether that is after or inside the 30 days.

Source: DL 123/2009 [decreto] art. 22 n.ºs 3 e 4 (vigor 2017-08-01). -/
def entidadePodeRemover22 (l : Leitura22) (e : Elementos22) (pedido hoje : Nat)
    (empresaRemoveu : Bool) : Bool :=
  deveRemover22 e && !empresaRemoveu &&
    match l with
    | .aposOPrazo => passou 30 pedido hoje
    | .dentroDoPrazo => decide (pedido ≤ hoje ∧ hoje ≤ pedido + 30)

/-- The two readings never allow removal on the same day, so the choice is decisive. -/
theorem leituras22_disjuntas (e : Elementos22) (pedido hoje : Nat) (r : Bool) :
    ¬ (entidadePodeRemover22 .aposOPrazo e pedido hoje r = true ∧
      entidadePodeRemover22 .dentroDoPrazo e pedido hoje r = true) := by
  simp only [entidadePodeRemover22, passou, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Cables in use stay, in both readings and however long ago the request was made. -/
theorem elementos_em_uso_ficam (l : Leitura22) (e : Elementos22) (pedido hoje : Nat) (r : Bool)
    (h : e.emUso = true) : entidadePodeRemover22 l e pedido hoje r = false := by
  simp [entidadePodeRemover22, deveRemover22, h]

/-- Unused elements that the holder needs: on the 50th day the manager may remove them. -/
example : entidadePodeRemover22 .aposOPrazo ⟨false, false, true, false⟩ 0 50 false = true := by
  decide

/-- Disputes under this article follow art. 16 n.ºs 6 and 8; barring exceptional circumstances
ANACOM decides within 60 days of the complete request.

Source: DL 123/2009 [decreto] art. 22 n.º 6 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def prazoDecisao22 (excecionais pedidoCompleto : Bool) (pedido decisao : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais pedidoCompleto pedido decisao

/-- For regulated holders the decision must be preceded by the sector regulator's opinion, which
has 15 days; silence is a favourable opinion.

Source: DL 123/2009 [decreto] art. 22 n.º 7 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def parecerPrevio22 (entidadeRegulada : Bool) (consulta : Nat) (decisao : Option (Nat × Bool))
    (hoje : Nat) : Bool :=
  parecerPrevio entidadeRegulada (silencio (fimPrazo consulta 15) decisao hoje)

/-- Source: DL 123/2009 [decreto] art. 22 n.º 8 (vigor 2017-08-01). A decision contrary to the regulator's opinion must give specific reasons. -/
def fundamentacao22 (contraria fundamentou : Bool) : Bool := fundamentacaoEspecifica contraria fundamentou

/-! ## Art. 23 -/

/-- Reasons that may leave no viable alternative to new infrastructure (n.º 3). -/
inductive Razao23
  | ambiente | saudePublica | segurancaPublica | patrimonioCultural | ordenamentoDoTerritorio | paisagem
  deriving DecidableEq, Repr

/-- Sharing agreements between companies must be communicated to ICP-ANACOM within 10 days of
being made.

Source: DL 123/2009 [decreto] art. 23 n.º 2 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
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

/-- Information requests from interested companies are answered within 10 days.

Source: DL 123/2009 [decreto] art. 24 n.º 4 a) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def respostaPedidoInformacao24 (pedido resposta : Nat) : Bool := dentroDe 10 pedido resposta

/-- Clarifying information on location and available capacity is supplied within 10 days of the
request.

Source: DL 123/2009 [decreto] art. 24 n.º 4 b) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def informacaoCapacidade24 (pedido fornecimento : Nat) : Bool := dentroDe 10 pedido fornecimento

/-- Source: DL 123/2009 [decreto] art. 24 n.º 5 (vigor 2017-08-01). In doubt about aptness, ICP-ANACOM decides on inclusion in the cadastre on the entities' request, weighing their grounds and the infrastructure's usefulness. -/
def anacomDecideInclusao24 (duvidaSobreAptidao pedidoDaEntidade : Bool) : Bool := duvidaSobreAptidao && pedidoDaEntidade

/-- Source: DL 123/2009 [decreto] art. 24 n.º 6 (vigor 2017-08-01). Non-inclusion in the cadastre does not prejudice the right of access to an apt infrastructure. -/
def direitoDeAcesso24 (infraestruturaApta _incluidaNoCadastro : Bool) : Bool := infraestruturaApta

/-- Even if not in the cadastre, information requests are answered, and field surveys authorised,
within 10 days (surveys on proportionate, non-discriminatory, transparent terms, for reasonable
requests that name the network elements).

Source: DL 123/2009 [decreto] art. 24 n.º 6 a) e b) (vigor 2017-08-01); DL 123/2009 [decreto] art.
107 (vigor 2017-08-01). -/
def levantamentoNoTerreno24 (pedidoRazoavel especificaElementos : Bool) (pedido autorizacao : Nat) : Bool :=
  pedidoRazoavel && especificaElementos && dentroDe 10 pedido autorizacao

/-- Disputes follow art. 16 n.ºs 6 and 8; barring exceptional circumstances ANACOM decides within
60 days of the complete request.

Source: DL 123/2009 [decreto] art. 24 n.º 7 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def prazoDecisao24 (excecionais pedidoCompleto : Bool) (pedido decisao : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais pedidoCompleto pedido decisao

/-- Source: DL 123/2009 [decreto] art. 24 n.º 3 (vigor 2017-08-01). The entities must post the n.º 2 information in the SIIA, in the format ANACOM sets and within the periods of art. 25 n.ºs 3 to 5. -/
def cadastroNoSIIA24 (publicado : Bool) (c : Cadastro24) : Bool := publicado && cadastroCompleto24 c true

/-! ## Art. 24-A -/

/-- Source: DL 123/2009 [decreto] art. 24-A n.º 1 e 3 (vigor 2017-08-01). Dispensing SIIA publication needs a ground (critical national infrastructure, or information whose access must be restricted for security or public safety) and ANACOM's decision. -/
def dispensaConcedida24A (infraestruturaCritica acessoDeveSerRestringido decisaoDeAnacom : Bool) : Bool :=
  (infraestruturaCritica || acessoDeveSerRestringido) && decisaoDeAnacom

/-- The holder communicates to ANACOM, within 15 days of taking possession or management, the
exact location, grounds and competent entities for the exclusion it seeks.

Source: DL 123/2009 [decreto] art. 24-A n.º 2 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def comunicacaoExclusao24A (posse comunicacao : Nat) (indicaLocalizacaoFundamentosEEntidades : Bool) : Bool :=
  indicaLocalizacaoFundamentosEEntidades && dentroDe 15 posse comunicacao

/-! ## Art. 25 -/

/-- Entities granting rights of way post the art. 25 n.º 1 a) information within 20 days of being
given the power.

Source: DL 123/2009 [decreto] art. 25 n.º 4 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def inclusaoProcedimentosDireitosDePassagem25 (poderes inclusao : Nat) : Bool := dentroDe 20 poderes inclusao

/-- Holders or managers of apt infrastructure post the cadastre and access information within 30
days of taking possession or management.

Source: DL 123/2009 [decreto] art. 25 n.º 5 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def inclusaoCadastroEAcesso25 (posse inclusao : Nat) : Bool := dentroDe 30 posse inclusao

/-- Changes must be in the SIIA by the fifth working day after approval or occurrence.

Source: DL 123/2009 [decreto] art. 25 n.º 6 (vigor 2017-08-01). -/
def alteracaoDisponibilizada25 (aprovacao disponibilizacao : Nat) : Bool :=
  decide (disponibilizacao ≤ Law.Prazos.addC calendario.biz aprovacao 5)

/-- Source: DL 123/2009 [decreto] art. 25 n.º 2 (vigor 2017-08-01). Entities must keep the information in the SIIA reliable, timely and permanently updated, and give ANACOM what it asks. -/
def informacaoSIIA25 (qualidade fiabilidade tempestividade atualizada prestouEsclarecimentos : Bool) : Bool :=
  qualidade && fiabilidade && tempestividade && atualizada && prestouEsclarecimentos

/-- Art. 24-A n.º 2 (15 days) falls before art. 25 n.º 5 (30 days), both counted from taking
possession or management. -/
theorem exclusao_comunicada_antes_do_prazo_de_publicacao (posse x y : Nat)
    (hx : comunicacaoExclusao24A posse x true = true)
    (hy : inclusaoCadastroEAcesso25 posse y = false) : x < y := by
  have h := fimPrazo_mono posse (show 15 ≤ 30 by decide)
  simp only [comunicacaoExclusao24A, dentroDe, Bool.true_and, decide_eq_true_eq] at hx
  simp only [inclusaoCadastroEAcesso25, dentroDe, decide_eq_false_iff_not] at hy
  omega

/-! ## Art. 32 -/

/-- Readings of how n.º 3 and n.º 4 fit together. -/
inductive Leitura32
  | n3Fechado
  | n4Acresce
  deriving DecidableEq, Repr

/-- Opposition is allowed if, after the communication, the owners installed within 60 days a
collective infrastructure giving the same services and technology.

Source: DL 123/2009 [decreto] art. 32 n.º 3 a) (vigor 2017-08-01); DL 47344/1966 [anexo] art. 279
b) e e) (vigor 1900-01-01). -/
def instalouColetiva32a (comunicacao : Nat) (instalacao : Option Nat)
    (mesmosServicosETecnologia : Bool) : Bool :=
  mesmosServicosETecnologia && instalacao.any (fun i => decide (i ≤ fimCorrido comunicacao 60))

/-- Communication on 4 March 2026: the 60th day is Sunday, 3 May, and an installation on the 4th
still counts. -/
example :
    instalouColetiva32a (toDays ⟨2026, 3, 4⟩) (some (toDays ⟨2026, 5, 4⟩)) true = true ∧
      instalouColetiva32a (toDays ⟨2026, 3, 4⟩) (some (toDays ⟨2026, 5, 5⟩)) true = false := by
  decide +kernel

/-- Where the owners decided not to install, or the collective infrastructure is not available after
the 60 days, and they do not bear the cost of the change, they may oppose only by a resolution of
owners representing at least two thirds of the capital invested.

Source: DL 123/2009 [decreto] art. 32 n.º 4 (vigor 1900-01-01). -/
def n4Aplica32 (decidiramNaoInstalar prazoDecorridoSemDisponibilidade encargoSobreOsProprietarios : Bool) : Bool :=
  (decidiramNaoInstalar || prazoDecorridoSemDisponibilidade) && !encargoSobreOsProprietarios

/-- The resolution reaches two thirds of the invested capital when 3 times the capital in favour is
at least 2 times the total.

Source: DL 123/2009 [decreto] art. 32 n.º 4 (vigor 1900-01-01). -/
def doisTercos32 (capitalAFavor capitalTotal : Nat) : Bool := decide (2 * capitalTotal ≤ 3 * capitalAFavor)

/-- The owners or administration may oppose an individual installation only in case a) or b) of
n.º 3 (already a collective infrastructure with the same services and technology), or, if n.º 4 is
an extra ground, by the two-thirds resolution.

Source: DL 123/2009 [decreto] art. 32 n.ºs 3 e 4 (vigor 1900-01-01). -/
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

/-- If no agreement on access to a public ITUR is reached within 30 days of receiving the request,
either party may ask ANACOM for a binding decision.

Source: DL 123/2009 [decreto] art. 33 n.º 5 (vigor 2017-08-01). -/
def podeSolicitarAnacom33 (iturPublica houveAcordo : Bool) (recepcao hoje : Nat) : Bool :=
  iturPublica && !houveAcordo && passou 30 recepcao hoje

/-- Barring exceptional circumstances ANACOM decides within 60 days of the request, provided the
applicant supplied all facts.

Source: DL 123/2009 [decreto] art. 33 n.º 7 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def prazoDecisao33 (excecionais requerenteFacultouTudo : Bool) (pedido decisao : Nat) : Bool :=
  decisaoDentroDoPrazo 60 excecionais requerenteFacultouTudo pedido decisao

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
  submissaoAAnacom : Option Nat
  submissaoAoPromotor : Option Nat
  acompanhouAObra : Bool
  confirmouNoLivroDeObra : Bool
  horasDeFormacao : Nat

/-- The designer follows the art. 39 rules, issues the responsibility statement, submits it to
ANACOM and the promoter within 10 days of signing the project, follows the works and confirms in
the site book, and trains 50 hours per five years.

Source: DL 123/2009 [decreto] art. 38 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107 (vigor
2017-08-01). -/
def cumpre38 (p : Projetista38) : Bool :=
  p.projetoConformeAoArt39 && p.termoEmitido
    && todasDentroDe 10 p.assinaturaDoProjeto [p.submissaoAAnacom, p.submissaoAoPromotor]
    && p.acompanhouAObra && p.confirmouNoLivroDeObra && formacaoContinua p.horasDeFormacao

/-- Signed on 2 March 2026: with both submissions by the 16th the duty is met; with none, or only
one of them, it is not. -/
example :
    let p (a b : Option Nat) : Projetista38 :=
      ⟨true, true, toDays ⟨2026, 3, 2⟩, a, b, true, true, 50⟩
    let d := some (toDays ⟨2026, 3, 16⟩)
    cumpre38 (p d d) = true ∧ cumpre38 (p none none) = false ∧ cumpre38 (p d none) = false := by
  decide +kernel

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

/-- A recognition of foreign qualifications (n.º 2) issues the title with its own decision;
otherwise ICP-ANACOM has 20 days from the request and silence is deferral.

Source: DL 123/2009 [decreto] art. 42 n.º 2 e 3 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def decisaoTitulo42 (reconhecimentoDeQualificacoesEstrangeiras : Bool) (pedido : Nat)
    (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  if reconhecimentoDeQualificacoesEstrangeiras then
    match decisao with
    | some (d, fav) => if d ≤ hoje then .expresso fav else .pendente
    | none => .pendente
  else silencio (fimPrazo pedido 20) decisao hoje

/-- Request of 2 March 2026, granted on the 20th: on the 19th it is still pending. -/
example :
    decisaoTitulo42 false (toDays ⟨2026, 3, 2⟩) (some (toDays ⟨2026, 3, 20⟩, true))
        (toDays ⟨2026, 3, 19⟩) = .pendente ∧
      decisaoTitulo42 false (toDays ⟨2026, 3, 2⟩) (some (toDays ⟨2026, 3, 20⟩, true))
        (toDays ⟨2026, 3, 20⟩) = .expresso true := by
  decide +kernel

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

/-- Days on which the execution statement reached each recipient of art. 43 n.º 1 e). -/
structure Entregas43 where
  anacom : Option Nat
  promotor : Option Nat
  diretorDaObra : Option Nat
  diretorDeFiscalizacao : Option Nat
  /-- The owner or, in a group of buildings, its administration. -/
  proprietarioOuAdministracao : Option Nat

/-- The five deliveries of art. 43 n.º 1 e). -/
def Entregas43.todas (e : Entregas43) : List (Option Nat) :=
  [e.anacom, e.promotor, e.diretorDaObra, e.diretorDeFiscalizacao, e.proprietarioOuAdministracao]

/-- Duties of the ITUR installer (art. 43 n.º 1). -/
structure Instalador43 where
  informacaoDoTituloAtualizada : Bool
  materiaisConformes : Bool
  instalouConformeAoProjeto : Bool
  termoDeExecucaoEmitido : Bool
  conclusaoDaInstalacao : Nat
  submissoesDoTermo : Entregas43
  horasDeFormacao : Nat

/-- The installer keeps the title information current (where it applies), uses conforming
equipment, installs per the project, issues the execution statement and submits it to all
recipients within 10 days of finishing, and trains 50 hours per five years.

Source: DL 123/2009 [decreto] art. 43 n.º 1 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def cumpre43 (i : Instalador43) (temTituloAnacom : Bool) : Bool :=
  (!temTituloAnacom || i.informacaoDoTituloAtualizada) && i.materiaisConformes && i.instalouConformeAoProjeto
    && i.termoDeExecucaoEmitido
    && todasDentroDe 10 i.conclusaoDaInstalacao i.submissoesDoTermo.todas
    && formacaoContinua i.horasDeFormacao

/-- An installer who submitted the statement to nobody breaches the duty of n.º 1 e). -/
example :
    cumpre43 ⟨true, true, true, true, 0, ⟨none, none, none, none, none⟩, 50⟩ true = false := by
  decide

/-- Source: DL 123/2009 [decreto] art. 43 n.º 4 (vigor 2017-08-01). Connecting ITUR to public networks and providing services is allowed only after the execution statement is issued and submitted to ANACOM. -/
def ligacaoPermitida43 (termoEmitido submetidoAAnacom : Bool) : Bool := termoEmitido && submetidoAAnacom

/-- Source: DL 123/2009 [decreto] art. 50 n.º 1 (vigor 2017-08-01). Altering public or private ITUR (for example for optical fibre) must be preceded by a simplified technical project by a qualified designer, carried out by a qualified installer, following the ITUR manual. -/
def alteracaoRegular50 (projetoSimplificado projetistaHabilitado instaladorHabilitado conformeAoManual : Bool) : Bool :=
  projetoSimplificado && projetistaHabilitado && instaladorHabilitado && conformeAoManual

/-- Days on which a statement reached each recipient of art. 50 n.º 2. -/
structure Entregas50 where
  donoDaObraOuAdministracao : Option Nat
  /-- The owners, tenants, condóminos or users who asked for the installation. -/
  requerentes : Option Nat
  anacom : Option Nat

/-- The three deliveries of art. 50 n.º 2. -/
def Entregas50.todas (e : Entregas50) : List (Option Nat) :=
  [e.donoDaObraOuAdministracao, e.requerentes, e.anacom]

/-- Designer and installer deliver their responsibility statements to the owner or administration,
the requesting owners or users, and ICP-ANACOM within 10 days of the end of the project and of the
installation.

Source: DL 123/2009 [decreto] art. 50 n.º 2 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def termosEntregues50 (conclusaoDoProjeto conclusaoDaInstalacao : Nat)
    (doProjetista doInstalador : Entregas50) : Bool :=
  todasDentroDe 10 conclusaoDoProjeto doProjetista.todas &&
    todasDentroDe 10 conclusaoDaInstalacao doInstalador.todas

/-- The duty is met iff every recipient got the statement by the last day. -/
theorem todasDentroDe_iff (n i : Nat) (l : List (Option Nat)) :
    todasDentroDe n i l = true ↔ ∀ x ∈ l, ∃ d, x = some d ∧ d ≤ fimPrazo i n := by
  simp [todasDentroDe, dentroDe, List.all_eq_true, Option.any_eq_true]

/-- With no delivery at all the duty of art. 50 n.º 2 is not met. -/
theorem sem_entregas_incumpre50 (a b : Nat) (i : Entregas50) :
    termosEntregues50 a b ⟨none, none, none⟩ i = false := by
  simp [termosEntregues50, todasDentroDe, Entregas50.todas]

/-! ## Arts. 45 and 49 -/

/-- The certification, express or tacit, is reported electronically to the ministry's central
service within 10 days.

Source: DL 123/2009 [decreto] art. 45 n.º 2 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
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

/-- The body gives courses, uses equipment meeting ANACOM's requirements, uses qualified trainers,
calibrates equipment under a documented plan, reports trainees' results within 15 days of the end
of each course, and tells ANACOM beforehand of each action with place, date and time.

Source: DL 123/2009 [decreto] art. 49 (vigor 2017-08-01); DL 123/2009 [decreto] art. 107 (vigor
2017-08-01). -/
def cumpre49 (f : Formadora49) : Bool :=
  f.ministraCursos && f.equipamentosConformes && f.formadoresHabilitados && f.planoDeCalibracao
    && dentroDe 15 f.fimDoCurso f.informacaoDeFormandos
    && decide (f.comunicacaoPrevia ≤ f.inicioDaAcao) && f.indicaLocalDataHora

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
