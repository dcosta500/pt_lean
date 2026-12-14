import Law.Common

/-!
# Lei 54/2010 (Lei da Rádio), batch 001: definitions, concentration, licensing, programming, quotas, public service, antenna

## Articles formalized
* art. 2 (definitions): n.º 1 b), c), f), g), h), n.º 2, n.º 3.
* art. 4 (concentration and pluralism): n.ºs 3 to 7, 9, 10.
* art. 7 (coverage areas): n.ºs 1 to 3.
* art. 11 (partnerships): n.º 1, n.º 2.
* art. 19 (public tender): n.ºs 3, 4, 5, 7, 8, 10, 11, 12.
* art. 22 (instruction of the processes): n.ºs 1 to 6, 8.
* art. 25 (start of broadcasts): n.º 1.
* art. 26 (observance of the licensed project): n.º 2, n.º 4, n.º 6.
* art. 27 (term of licences): n.ºs 1 to 4.
* art. 34 (editorial statute): n.ºs 2, 4.
* art. 35 (news services), art. 38 (hours), art. 39 (recording), art. 40 (advertising and sponsorship).
* art. 41 to 45 and 47 (Portuguese-music quotas), art. 50 (public service concession: n.ºs 2, 9).
* art. 53 to 55 (right of antenna).

## Modelling choices and readings
* Money is not involved. Durations are naturals (minutes, seconds, days, hours) given by the caller; "dias úteis" are
  counted by the caller (no calendar). Periods in months/years use `addMonths`/`subMonths` (same day; the last day of the
  month when it does not exist).
* Facts left to judgment (the licensee "influência dominante", whether music reflects Portuguese heritage, "motivo
  fundamentado", insufficient representation of a genre) are `Bool` inputs.
* Art. 4 n.º 6, "três anos após a atribuição original ..., dois anos após a modificação do projecto aprovado ou um ano
  após a última renovação": the main reading (`alteracaoDominioDesde`) is cumulative (each event that happened imposes
  its own wait). The alternative (only the latest event counts) is `alteracaoDominioDesdeUltimo`;
  `leituras_art4_n6_divergem` gives the exact case where they differ.
* Art. 41 n.º 1 "quota fixa de 30 %" is read as a minimum (arts. 43 and 44 say "no mínimo" of the quota).
* Arts. 43 and 44 percentages are read as shares of the Portuguese-music quota (the "quota de música portuguesa"), not of
  all music; `quotas_fraccao_do_total` gives what that means for total music.
* Art. 47 n.º 2 a) and b) are read as two separate additional tests (weekdays; 7 to 20 h); the intersection reading
  (weekdays between 7 and 20 h) is `cumpreQuotasInterseccao`, and `leituras_art47_divergem` shows they differ.
* Art. 53 n.º 5 "salvo se o seu tempo de antena for globalmente inferior" is read as lifting the 2-minute minimum when
  the holder's whole allotment is below it.
* Art. 54 n.º 1: the suspension starts one month before the start of the campaign; the text gives no end, so the caller
  gives the last day (end of the electoral act).
* Art. 26 n.º 2: for authorizations only a) applies (one year after grant or cession); there is no second wait after a
  later modification, unlike licences (`licenca_espera_apos_modificacao`).

## Findings
None.

## Left out
Art. 2 n.º 1 a), d), e), i); art. 4 n.ºs 1, 2, 8; art. 7 n.º 4; art. 11 n.º 3; art. 19 n.ºs 1, 2, 6, 9; art. 22 n.º 7;
art. 25 n.º 2; art. 26 n.ºs 1, 3, 5; art. 34 n.ºs 1, 3, 5; art. 39 n.º 2 (no deadline); art. 40 n.ºs 1, 2, 5, 6 (judgment)
and the content rules; art. 42 (fixed by contract: only the 60 % floor encoded); art. 50 n.ºs 1, 3 to 8, 10; art. 53
n.ºs 1, 2, 4, 6, 7; art. 54 n.º 2 (only a Bool); art. 55 n.º 3.
-/

namespace Law.Acts.Lei_54_2010.P001

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- `n` months before `d`; the last day of the month when `d.d` does not exist there. -/
def subMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) - n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def leD (a b : Date) : Bool := decide (a ≤ b)
def ltD (a b : Date) : Bool := decide (a < b)
def maxD (a b : Date) : Date := if leD a b then b else a

/-- Days from `a` to `b` (negative when `b` is earlier). -/
def diasEntre (a b : Date) : Int := (b.toDays : Int) - (a.toDays : Int)

/-- Minutes in a day. -/
def minutosDia : Nat := 1440

/-! ## Art. 2 : definitions -/

/-- Facts about a person's relation to a company, for the "domínio" definition. -/
structure RelacaoDominio where
  influenciaDominante : Bool
  maioriaCapitalOuVotos : Bool
  maioriaVotosPorAcordoParassocial : Bool
  podeNomearOuDestituirMaioriaOrgaos : Bool

/-- Source: Lei 54/2010 [corpo] art. 2 n.º 1 b) (vigor 1900-01-01). There is "domínio" when a dominant influence can be
exercised, and in any case in the three listed situations i) to iii) (majority of capital or votes, majority of votes
under a shareholders' agreement, power to appoint or dismiss the majority of the management or supervisory bodies). -/
def existeDominio (r : RelacaoDominio) : Bool :=
  r.influenciaDominante || r.maioriaCapitalOuVotos || r.maioriaVotosPorAcordoParassocial
    || r.podeNomearOuDestituirMaioriaOrgaos

/-- Source: Lei 54/2010 [corpo] art. 2 n.º 1 c) (vigor 1900-01-01). "Emissão em cadeia": the same programme service is
transmitted (live or deferred, in whole or in part) by more than one licensed or authorized operator. -/
def emissaoEmCadeia (operadoresQueTransmitem : Nat) : Bool := 2 ≤ operadoresQueTransmitem

/-- Source: Lei 54/2010 [corpo] art. 2 n.º 1 f) (vigor 1900-01-01). A contribution is a "patrocínio" when it is made by
someone who is neither a radio operator nor a producer of radio works, finances a programme service or its programmes,
and aims to promote the contributor's name, brand, image, activities or products. -/
def ePatrocinio (eOperadorDeRadio eProdutorDeObras financiaServicoOuPrograma intuitoPromocional : Bool) : Bool :=
  !eOperadorDeRadio && !eProdutorDeObras && financiaServicoOuPrograma && intuitoPromocional

/-- Source: Lei 54/2010 [corpo] art. 2 n.º 1 h) and n.º 2 (vigor 1900-01-01). "Rádio" is a one-way sound transmission over
an electronic communications network for simultaneous reception by the general public, except (n.º 2 a) a one-off
transmission near an event aimed at the public gathered there and (n.º 2 b) a transmission inside buildings or enclosed
spaces that does not use the terrestrial broadcasting spectrum. -/
def eRadio (unilateralSonora redeComunicacoesElectronicas recepcaoSimultaneaPublicoGeral
    pontualJuntoDeEvento interiorSemEspectroRadiodifusao : Bool) : Bool :=
  (unilateralSonora && redeComunicacoesElectronicas && recepcaoSimultaneaPublicoGeral)
    && !pontualJuntoDeEvento && !interiorSemEspectroRadiodifusao

/-- Source: Lei 54/2010 [corpo] art. 2 n.º 1 g) and n.º 3 (vigor 1900-01-01). "Programação própria": selected, organised
and broadcast autonomously by the responsible operator with relevance for the audience of the coverage area, but
advertising broadcasts and merely repetitive ones are excluded (n.º 3). -/
def eProgramacaoPropria (autonomaDoOperador relevanteParaAudienciaLocal publicitaria meramenteRepetitiva : Bool) : Bool :=
  autonomaDoOperador && relevanteParaAudienciaLocal && !publicitaria && !meramenteRepetitiva

/-! ## Art. 4 : concentration and pluralism -/

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 3 (vigor 2024-02-06). Nobody may hold (directly or through domínio) more than
10 % of all local radio licences granted in the national territory. -/
def limiteLicencasLocaisNacional (detidas totalNacional : Nat) : Bool := detidas * 100 ≤ totalNacional * 10

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 4 (vigor 2024-02-06). A private or cooperative holder may not hold a number of
national FM programme services equal to or greater than 50 % of those licensed for the same coverage area and band. -/
def limiteNacionalFM (detidas habilitadasMesmaAreaFaixa : Nat) : Bool := detidas * 100 < habilitadasMesmaAreaFaixa * 50

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 5 (vigor 2024-02-06). In each district, metropolitan area, municipality (or
island) nobody may hold more than 50 % of the local programme services licensed there. -/
def limiteLocalPorCircunscricao (detidas habilitadasNaCircunscricao : Nat) : Bool :=
  detidas * 100 ≤ habilitadasNaCircunscricao * 50

/-- History of a licence for the change-of-control waiting periods. -/
structure HistoricoLicenca where
  atribuicaoOriginal : Date
  modificacaoProjecto : Option Date
  ultimaRenovacao : Option Date

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 6 (vigor 2024-02-06). Earliest date for a change of domínio of a licensed
operator, cumulative reading: three years after the original grant, and also two years after a project modification
and one year after the last renewal, for each of these events that occurred. -/
def alteracaoDominioDesde (h : HistoricoLicenca) : Date :=
  let a := addYears h.atribuicaoOriginal 3
  let b := match h.modificacaoProjecto with | none => a | some d => maxD a (addYears d 2)
  match h.ultimaRenovacao with | none => b | some d => maxD b (addYears d 1)

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 6 (vigor 2024-02-06). Alternative reading: only the most recent event counts
(grant 3 years, modification 2 years, renewal 1 year). Kept to compare with `alteracaoDominioDesde`. -/
def alteracaoDominioDesdeUltimo (h : HistoricoLicenca) : Date :=
  let a := (h.atribuicaoOriginal, 3)
  let b := match h.modificacaoProjecto with | none => a | some d => if leD a.1 d then (d, 2) else a
  let c := match h.ultimaRenovacao with | none => b | some d => if leD b.1 d then (d, 1) else b
  addYears c.1 c.2

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 6 (vigor 2024-02-06). A change of domínio of a licensed operator is lawful
only on or after the waiting date and with prior ERC authorization. -/
def alteracaoDominioPermitida (h : HistoricoLicenca) (hoje : Date) (autorizadaERC : Bool) : Bool :=
  leD (alteracaoDominioDesde h) hoje && autorizadaERC

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 7 (vigor 2024-02-06). The ERC decides on the change-of-domínio request within
30 working days (`diasUteisAteDecisao` counted from the request). -/
def decisaoDominioNoPrazo (diasUteisAteDecisao : Nat) : Bool := diasUteisAteDecisao ≤ 30

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 9 (vigor 2024-02-06). Assignment of a local programme service and its licence
is allowed, on the terms of a change of domínio, when proven useful to safeguard the project and the whole of goods,
rights and obligations (labour ones included) exclusively assigned to the service is transferred. -/
def cessaoLocalPermitida (eLocal comprovadamenteUtil transmitidaUniversalidade : Bool) : Bool :=
  eLocal && comprovadamenteUtil && transmitidaUniversalidade

/-- Source: Lei 54/2010 [corpo] art. 4 n.º 10 (vigor 2024-02-06). The assignment requires ERC authorization, decided
within 60 days from the request. -/
def cessaoAutorizadaNoPrazo (autorizada : Bool) (diasAteDecisao : Nat) : Bool := autorizada && diasAteDecisao ≤ 60

/-! ## Art. 7 : coverage areas -/

/-- Coverage classification of a programme service. -/
inductive Cobertura
  | internacional | nacional | regional | local
  deriving DecidableEq, Repr

/-- What a programme service is meant to cover. -/
inductive Destino
  | outrosPaises
  | generalidadeTerritorioNacional
  | distritosOuAreaMetropolitanaOuConjuntoIlhas
  | municipiosOuIlha
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Coverage class by intended area: predominantly other
countries is international; the generality of the national territory is national; a district (or contiguous districts),
a metropolitan area, or a set of islands is regional; a municipality (or contiguous ones) or an island is local. -/
def coberturaDe : Destino → Cobertura
  | .outrosPaises => .internacional
  | .generalidadeTerritorioNacional => .nacional
  | .distritosOuAreaMetropolitanaOuConjuntoIlhas => .regional
  | .municipiosOuIlha => .local

/-- Source: Lei 54/2010 [corpo] art. 7 n.º 2 (vigor 1900-01-01). A national service must cover its area with the same
programme and recommended signal, unless the ERC authorizes otherwise (complementary means are separate). -/
def coberturaNacionalConforme (mesmoProgramaESinal autorizacaoERC : Bool) : Bool := mesmoProgramaESinal || autorizacaoERC

/-- Source: Lei 54/2010 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The ERC deliberation sets a daily limit of broadcast
discontinuity of at most 2 hours (120 min); in exceptional, duly reasoned situations it may be extended up to 6 hours
(360 min) per day. -/
def descontinuidadeFixadaValida (limiteMinutos : Nat) (excepcionalFundamentada : Bool) : Bool :=
  limiteMinutos ≤ 120 || (excepcionalFundamentada && limiteMinutos ≤ 360)

/-- No discontinuity limit above 6 hours is ever valid, reasoned or not. -/
theorem descontinuidade_max_seis_horas (l : Nat) (e : Bool) (h : descontinuidadeFixadaValida l e = true) : l ≤ 360 := by
  unfold descontinuidadeFixadaValida at h
  cases e <;> simp at h <;> omega

/-- Without an exceptional reasoned situation the limit is exactly 2 hours. -/
theorem descontinuidade_sem_excepcao (l : Nat) : descontinuidadeFixadaValida l false = true ↔ l ≤ 120 := by
  simp [descontinuidadeFixadaValida]

/-! ## Art. 11 : partnerships -/

/-- Source: Lei 54/2010 [corpo] art. 11 n.º 1 (vigor 1900-01-01). A local or regional programme service may chain the
programming of other services of the same typology. -/
def cadeiaPermitida (eLocalOuRegional mesmaTipologia : Bool) : Bool := eLocalOuRegional && mesmaTipologia

/-- Source: Lei 54/2010 [corpo] art. 11 n.º 2 (vigor 1900-01-01). A local service in a chain must broadcast at least 8
hours (480 min) of own programming, in no more than 6 blocks, between 7 and 24 hours (and meet art. 32 n.º 3, not
encoded). -/
def programacaoPropriaMinimaCadeia (minutosPropriosEntre7e24 blocos : Nat) : Bool :=
  480 ≤ minutosPropriosEntre7e24 && blocos ≤ 6

/-- The 8 hours of art. 11 n.º 2 fit in the 7-24 window (17 hours = 1020 min). -/
theorem programacao_propria_cabe_na_janela : 480 ≤ (24 - 7) * 60 := by decide

/-! ## Art. 19 : public tender -/

/-- Grading criteria of art. 19 n.º 3 (letters a) to e)). -/
inductive Criterio
  | a_qualificarOferta | b_diversificarOferta | c_culturaLinguaMusica | d_formacao | e_qualidadeTecnica
  deriving DecidableEq, Repr

/-- Programme-service type for the tender. -/
inductive TipoServico
  | generalista | tematico
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 19 n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Grading criteria in use: all five for
general-interest services; for thematic services the same criteria "quando aplicáveis" (`aplicavelTematico`); for a
local-scope tender criterion e) does not apply. -/
def criterioAplica (t : TipoServico) (aplicavelTematico : Criterio → Bool) (local_ : Bool) (c : Criterio) : Bool :=
  (match t with | .generalista => true | .tematico => aplicavelTematico c)
    && !(local_ && c == Criterio.e_qualidadeTecnica)

/-- Source: Lei 54/2010 [corpo] art. 19 n.º 7, n.º 8 (vigor 1900-01-01). Who evaluates tender applications: for local
scope the ERC; for national and regional scope, the regulators according to their competences (`.ambas` here). -/
inductive Avaliador
  | ERC | entidadesReguladoras
  deriving DecidableEq, Repr

def avaliadorConcurso (c : Cobertura) : Option Avaliador :=
  match c with
  | .local => some .ERC
  | .nacional | .regional => some .entidadesReguladoras
  | .internacional => none

/-- Source: Lei 54/2010 [corpo] art. 19 n.º 10 (vigor 1900-01-01). The specifications must be available from the date of
publication of the ordinance until the day and hour of the public opening act. -/
def cadernoEncargosDisponivel (publicacaoPortaria agora aberturaActo : Date) : Bool :=
  leD publicacaoPortaria agora && leD agora aberturaActo

/-- Source: Lei 54/2010 [corpo] art. 19 n.º 11 (vigor 1900-01-01). The ERC and the national communications authority
must give their prior opinion on the tender's object, regulation and specifications within 20 working days of receipt. -/
def parecerPrazoConcurso (diasUteis : Nat) : Bool := diasUteis ≤ 20

/-- Source: Lei 54/2010 [corpo] art. 19 n.º 12 (vigor 1900-01-01). After that period the draft regulation is open to
public consultation for 30 days. Returns the last day of the consultation given the first day (the 30-day period counted
from its first day, first day included). -/
def fimApreciacaoPublica (inicio : Date) : Date := Date.addDays inicio 29

/-! ## Art. 22 : instruction of the processes -/

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 1, n.º 2 (vigor 1900-01-01). Who instructs and who decides: processes
under art. 19 n.º 7 (national/regional tender) are instructed by the ERC and submitted to the national communications
authority (ANC) for decision on admission and grading within its competence; local and art. 21 processes are
instructed by the ERC, which asks the ANC for an opinion on technical conditions. -/
inductive ConsequenciaInstrucao
  | submeteParaDecisaoANC | pedeParecerTecnicoANC
  deriving DecidableEq, Repr

def instrucaoERC (nacionalOuRegionalConcurso : Bool) : ConsequenciaInstrucao :=
  if nacionalOuRegionalConcurso then .submeteParaDecisaoANC else .pedeParecerTecnicoANC

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 3 (vigor 1900-01-01). The ANC's technical opinion is binding and must be
issued within 15 days. -/
def parecerTecnicoNoPrazo (dias : Nat) : Bool := dias ≤ 15

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Deficiencies notified by the ERC must be cured within
the following 15 days. -/
def insuficienciasSupridasNoPrazo (diasAposNotificacao : Nat) : Bool := diasAposNotificacao ≤ 15

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Applications that do not meet the admission
conditions of the tender ordinance and regulation are excluded by reasoned decision. -/
def candidaturaExcluida (cumpreCondicoesAdmissao : Bool) : Bool := !cumpreCondicoesAdmissao

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 6 (vigor 1900-01-01). Admitted processes are decided (granted or refused)
within 90 days for licensing and 15 days for authorization. -/
def decisaoAtribuicaoNoPrazo (eLicenciamento : Bool) (dias : Nat) : Bool :=
  dias ≤ (if eLicenciamento then 90 else 15)

/-- Source: Lei 54/2010 [corpo] art. 22 n.º 8 (vigor 1900-01-01). For licence transfers the ERC deliberates within 45
days after learning of the ANC's decision. -/
def deliberacaoTransmissaoNoPrazo (diasAposDecisaoANC : Nat) : Bool := diasAposDecisaoANC ≤ 45

/-! ## Art. 25 : start of broadcasts -/

/-- Source: Lei 54/2010 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Broadcasts must start within six months of the final
decision granting the title. -/
def inicioEmissoesNoPrazo (decisaoFinal inicio : Date) : Bool :=
  leD decisaoFinal inicio && leD inicio (addMonths decisaoFinal 6)

/-! ## Art. 26 : observance of the licensed project -/

/-- Kind of title. -/
inductive Titulo
  | licenca | autorizacao
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Earliest date to modify the project (with express ERC
approval): authorization, one year after grant or cession; licence, two years after grant or cession, or after the last
approved modification. The clock runs from the latest of the events that apply. -/
def modificacaoProjectoDesde (t : Titulo) (atribuicao : Date) (cessao ultimaModificacao : Option Date) : Date :=
  let base := match cessao with | none => atribuicao | some c => maxD atribuicao c
  match t with
  | .autorizacao => addYears base 1
  | .licenca =>
    let b := match ultimaModificacao with | none => base | some m => maxD base m
    addYears b 2

/-- Source: Lei 54/2010 [corpo] art. 26 n.º 2 (vigor 1900-01-01). A modification is allowed only with express ERC
approval and from the earliest date above. -/
def modificacaoPermitida (t : Titulo) (atribuicao : Date) (cessao ultimaModificacao : Option Date) (hoje : Date)
    (aprovacaoExpressaERC : Bool) : Bool :=
  aprovacaoExpressaERC && leD (modificacaoProjectoDesde t atribuicao cessao ultimaModificacao) hoje

/-- Source: Lei 54/2010 [corpo] art. 26 n.º 4 (vigor 1900-01-01). The ERC decides on a modification request within 60
days of the request. -/
def decisaoModificacaoNoPrazo (diasDesdePedido : Nat) : Bool := diasDesdePedido ≤ 60

/-- Source: Lei 54/2010 [corpo] art. 26 n.º 6 (vigor 1900-01-01). Only operators with authorized services (not licensed)
may request a change of coverage classification, on the terms of the previous paragraphs. -/
def alteracaoClassificacaoCoberturaPedivel (t : Titulo) : Bool := t == Titulo.autorizacao

/-- A licence that has been modified waits longer than the same authorization (a later approved modification restarts the
licence clock but not the authorization one). -/
theorem licenca_espera_apos_modificacao :
    modificacaoProjectoDesde .licenca ⟨2020, 1, 1⟩ none (some ⟨2021, 6, 1⟩) = ⟨2023, 6, 1⟩ ∧
    modificacaoProjectoDesde .autorizacao ⟨2020, 1, 1⟩ none (some ⟨2021, 6, 1⟩) = ⟨2021, 1, 1⟩ := by decide

/-- For authorizations the earliest date does not depend on earlier modifications. -/
theorem autorizacao_ignora_modificacao (a : Date) (c m : Option Date) :
    modificacaoProjectoDesde .autorizacao a c m = modificacaoProjectoDesde .autorizacao a c none := rfl

/-! ## Art. 27 : term of licences -/

/-- Source: Lei 54/2010 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Licences and authorizations run for 15 years and are
renewable for equal periods: the end date of a term starting at `inicio`. -/
def termoDaLicenca (inicio : Date) : Date := addYears inicio 15

/-- Source: Lei 54/2010 [corpo] art. 27 n.º 2 (vigor 1900-01-01). The renewal request goes to the ERC between 240 and
180 days before the end of the term. -/
def pedidoRenovacaoNoPrazo (termo pedido : Date) : Bool :=
  decide (180 ≤ diasEntre pedido termo) && decide (diasEntre pedido termo ≤ 240)

/-- Source: Lei 54/2010 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The ERC decides on renewal up to 90 days before the
end of the term. -/
def decisaoRenovacaoNoPrazo (termo decisao : Date) : Bool := decide (90 ≤ diasEntre decisao termo)

/-- Source: Lei 54/2010 [corpo] art. 27 n.º 4 (vigor 1900-01-01). Renewal is granted when the ERC verifies regular
compliance with the legal obligations, namely a regularised tax and contributions situation. -/
def renovacaoConcedida (cumprimentoRegularObrigacoes situacaoContributivaETributariaRegular : Bool) : Bool :=
  cumprimentoRegularObrigacoes && situacaoContributivaETributariaRegular

/-- A timely request leaves the ERC at least 90 days (180 - 90) to decide before the deadline of n.º 3. -/
theorem janela_decisao_renovacao (termo pedido : Date) (h : pedidoRenovacaoNoPrazo termo pedido = true) :
    90 ≤ diasEntre pedido termo - 90 := by
  unfold pedidoRenovacaoNoPrazo at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Art. 34 : editorial statute -/

/-- Source: Lei 54/2010 [corpo] art. 34 n.º 2, n.º 3 (vigor 1900-01-01). The editorial statute (and each change to it)
must be sent to the ERC within 60 days after the start of broadcasts. -/
def estatutoEditorialNoPrazo (diasDesdeInicioEmissoes : Nat) : Bool := diasDesdeInicioEmissoes ≤ 60

/-- Source: Lei 54/2010 [corpo] art. 34 n.º 4 (vigor 1900-01-01). For services that had already begun broadcasting
without sending the statute, the 60 days count from the entry into force of the law (`entradaEmVigor` is a parameter). -/
def estatutoEditorialServicoJaEmFuncionamento (entradaEmVigor entrega : Date) : Bool :=
  leD entrega (Date.addDays entradaEmVigor 60)

/-! ## Art. 35, 38, 39 : news, hours, recording -/

/-- Source: Lei 54/2010 [corpo] art. 35 (vigor 1900-01-01). General-interest and informative-thematic operators must
produce and broadcast at least three news services daily, between 7 and 24 hours. `inicios` are the start minutes of the
day of the distinct news services broadcast that day. -/
def servicosNoticiososConformes (generalistaOuTematicoInformativo : Bool) (inicios : List Nat) : Bool :=
  !generalistaOuTematicoInformativo || 3 ≤ (inicios.filter fun m => 7 * 60 ≤ m && m < minutosDia).length

/-- Source: Lei 54/2010 [corpo] art. 38 (vigor 1900-01-01). Programme services broadcast by terrestrial means must run 24
hours a day: the minutes on air in a day must be the whole day. -/
def horasEmissaoConformes (viaHertzianaTerrestre : Bool) (minutosEmEmissao : Nat) : Bool :=
  !viaHertzianaTerrestre || minutosEmEmissao == minutosDia

/-- Source: Lei 54/2010 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Broadcasts must be recorded and kept for at least 30
days, or longer if another law or a court decision so determines (`outroPrazoExigido`). -/
def conservacaoEmissoesConforme (diasConservados outroPrazoExigido : Nat) : Bool :=
  max 30 outroPrazoExigido ≤ diasConservados

/-! ## Art. 40 : advertising and sponsorship -/

/-- Source: Lei 54/2010 [corpo] art. 40 n.º 3 (vigor 1900-01-01). Advertising material may not take up more than 20 % of
the total daily broadcast time of licensed services. -/
def publicidadeDentroDoLimite (minutosPublicidade minutosTotaisEmissao : Nat) : Bool :=
  minutosPublicidade * 100 ≤ minutosTotaisEmissao * 20

/-- Source: Lei 54/2010 [corpo] art. 40 n.º 4, n.º 7 (vigor 1900-01-01). A sponsored programme must state the sponsorship
at its start, and news services and political information programmes cannot be sponsored. -/
def patrocinioConforme (patrocinado mencionaNoInicio eNoticiosoOuInformacaoPolitica : Bool) : Bool :=
  !patrocinado || (mencionaNoInicio && !eNoticiosoOuInformacaoPolitica)

/-- Maximum advertising in a full 24-hour day is 288 minutes (4 h 48 min). -/
theorem publicidade_maxima_dia_completo (m : Nat) (h : publicidadeDentroDoLimite m minutosDia = true) : m ≤ 288 := by
  simp [publicidadeDentroDoLimite, minutosDia] at h
  omega

/-! ## Arts. 41 to 47 : Portuguese-music quotas -/

/-- Counts of musical compositions broadcast in a period. `pt` are Portuguese music; `ptLinguaPortuguesaUE` the part of
those in Portuguese language performed by EU citizens; `ptRecente` those first published or communicated in the last 12
months. -/
structure Contagem where
  total : Nat
  pt : Nat
  ptLinguaPortuguesaUE : Nat
  ptRecente : Nat
  deriving Repr

/-- Source: Lei 54/2010 [corpo] art. 41 n.º 2 (vigor 2024-02-06). Music is "portuguesa" if it conveys the Portuguese
language or reflects Portuguese cultural and linguistic heritage, whatever the nationality of authors/performers (a); or,
not conveying Portuguese for reasons tied to the genre, it contributes to Portuguese culture (b). -/
def eMusicaPortuguesa (veiculaLinguaOuReflectePatrimonio naoVeiculaPorRazoesDoGenero contribuiParaCulturaPortuguesa : Bool) : Bool :=
  veiculaLinguaOuReflectePatrimonio || (naoVeiculaPorRazoesDoGenero && contribuiParaCulturaPortuguesa)

/-- Source: Lei 54/2010 [corpo] art. 41 n.º 1 (vigor 2024-02-06). The musical programming must have at least a fixed
quota of 30 % of Portuguese music (read as a minimum). -/
def quotaMusicaPortuguesa (c : Contagem) : Bool := 30 * c.total ≤ 100 * c.pt

/-- Source: Lei 54/2010 [corpo] art. 42 (vigor 1900-01-01). In the first programme service of the public radio service the
Portuguese-music share of all music must be at least 60 % (the contract sets the quotas, never below this floor). -/
def quotaServicoPublicoPrimeiroServico (c : Contagem) : Bool := 60 * c.total ≤ 100 * c.pt

/-- Source: Lei 54/2010 [corpo] art. 43 (vigor 2024-02-06). At least 60 % of the Portuguese-music quota must be music in
Portuguese language performed by citizens of EU Member States. -/
def quotaLinguaPortuguesa (c : Contagem) : Bool := 60 * c.pt ≤ 100 * c.ptLinguaPortuguesaUE

/-- Source: Lei 54/2010 [corpo] art. 44 n.º 1, n.º 2 (vigor 2024-02-06). At least 35 % of the Portuguese-music quota must
be recent music (first edition or public communication in the last 12 months); this does not apply to services devoted
exclusively to phonograms published more than a year ago. -/
def quotaMusicaRecente (apenasFonogramasComMaisDeUmAno : Bool) (c : Contagem) : Bool :=
  apenasFonogramasComMaisDeUmAno || 35 * c.pt ≤ 100 * c.ptRecente

/-- Source: Lei 54/2010 [corpo] art. 44 n.º 3 (vigor 2024-02-06). Whoever edits or makes available phonograms for public
communication must notify the ERC within 30 days of public availability of Portuguese music works. -/
def comunicacaoEdicaoERCNoPrazo (diasDesdeDisponibilizacao : Nat) : Bool := diasDesdeDisponibilizacao ≤ 30

/-- Source: Lei 54/2010 [corpo] art. 45 n.º 1, n.º 3 (vigor 2024-02-06). The ERC may on reasoned request fully or partly
exempt a thematic service from the quotas when its programming model rests unequivocally on a genre insufficiently
represented in Portuguese production (judgment input), deciding within 30 days of notification. -/
def isencaoQuotasPossivel (servicoTematico requerimentoFundamentado generoComInsuficienteRepresentacao : Bool) : Bool :=
  servicoTematico && requerimentoFundamentado && generoComInsuficienteRepresentacao

def isencaoDecididaNoPrazo (diasDesdeNotificacao : Nat) : Bool := diasDesdeNotificacao ≤ 30

/-- Source: Lei 54/2010 [corpo] art. 45 n.º 2 (vigor 2024-02-06). Phonographic associations and collective rights
management bodies report to the ERC by 31 January each year the data on compositions edited in Portugal in the previous
year: the reporting date for a given year. -/
def prazoComunicacaoDadosAnuais (ano : Nat) : Date := ⟨ano, 1, 31⟩

/-- Source: Lei 54/2010 [corpo] art. 45 n.º 4 (vigor 2024-02-06). The exemption lasts three years from recognition and is
successively renewable for equal periods, on a reasoned request made at least three months before the end. -/
def fimIsencao (reconhecimento : Date) : Date := addYears reconhecimento 3

def pedidoRenovacaoIsencaoNoPrazo (reconhecimento pedido : Date) : Bool :=
  leD (addMonths pedido 3) (fimIsencao reconhecimento)

/-- Source: Lei 54/2010 [corpo] art. 47 n.º 1, n.º 2 (vigor 2024-02-06). Quotas are computed monthly on the compositions
broadcast in the previous month, and must also hold separately for the programming on weekdays (a) and between 7 and
20 hours (b). All three counts are given. -/
def cumpreQuotas (mes semana horario : Contagem) (apenasAntigos : Bool) : Bool :=
  let ok (c : Contagem) := quotaMusicaPortuguesa c && quotaLinguaPortuguesa c && quotaMusicaRecente apenasAntigos c
  ok mes && ok semana && ok horario

/-- Source: Lei 54/2010 [corpo] art. 47 n.º 2 (vigor 2024-02-06). Alternative reading: the extra test applies to the
intersection (weekdays between 7 and 20 hours) only. -/
def cumpreQuotasInterseccao (mes semanaEHorario : Contagem) (apenasAntigos : Bool) : Bool :=
  let ok (c : Contagem) := quotaMusicaPortuguesa c && quotaLinguaPortuguesa c && quotaMusicaRecente apenasAntigos c
  ok mes && ok semanaEHorario

/-- The 60 % and 35 % shares of the quota translate into floors of the total music: 18 % in Portuguese language by EU
performers and 10,5 % recent (as shares of total), both implied by the 30 % quota. -/
theorem quotas_fraccao_do_total (c : Contagem) (h1 : quotaMusicaPortuguesa c = true) (h2 : quotaLinguaPortuguesa c = true)
    (h3 : quotaMusicaRecente false c = true) :
    1800 * c.total ≤ 10000 * c.ptLinguaPortuguesaUE ∧ 1050 * c.total ≤ 10000 * c.ptRecente := by
  simp [quotaMusicaPortuguesa, quotaLinguaPortuguesa, quotaMusicaRecente] at h1 h2 h3
  constructor <;> omega

/-- The 60 % language and 35 % recent sub-quotas can both be met at once (they may overlap): 100 pieces with 30 Portuguese
of which 18 in Portuguese language and 11 recent satisfy everything. -/
theorem quotas_compativeis :
    quotaMusicaPortuguesa ⟨100, 30, 18, 11⟩ = true ∧ quotaLinguaPortuguesa ⟨100, 30, 18, 11⟩ = true ∧
    quotaMusicaRecente false ⟨100, 30, 18, 11⟩ = true := by decide

/-- The two readings of art. 47 n.º 2 differ: if the weekday and the 7-20 h subsets each fail while their intersection
passes, only the intersection reading accepts it. Concretely the monthly count is fine, the weekday subset has no
Portuguese music, and the intersection is fine. -/
theorem leituras_art47_divergem :
    let bom : Contagem := ⟨100, 30, 18, 11⟩
    let mau : Contagem := ⟨100, 0, 0, 0⟩
    cumpreQuotas bom mau bom false = false ∧ cumpreQuotasInterseccao bom bom false = true := by decide

/-- The public-service floor (60 %) implies the general 30 % quota. -/
theorem servico_publico_implica_quota_geral (c : Contagem) (h : quotaServicoPublicoPrimeiroServico c = true) :
    quotaMusicaPortuguesa c = true := by
  simp [quotaServicoPublicoPrimeiroServico, quotaMusicaPortuguesa] at *
  omega

/-! ## Art. 50 : public radio service concession -/

/-- Source: Lei 54/2010 [corpo] art. 50 n.º 2 (vigor 1900-01-01). The concession is granted for periods of 16 years: end
date of a concession starting at `inicio`. -/
def fimConcessao (inicio : Date) : Date := addYears inicio 16

/-- Source: Lei 54/2010 [corpo] art. 50 n.º 9 (vigor 1900-01-01). The concession contract must be reviewed at the end of
each four-year period: the `k`-th review date. -/
def dataRevisaoConcessao (inicio : Date) (k : Nat) : Date := addYears inicio (4 * k)

/-- The fourth four-year review coincides with the end of the 16-year concession. -/
theorem quarta_revisao_e_fim (d : Date) : dataRevisaoConcessao d 4 = fimConcessao d := rfl

/-! ## Arts. 53 to 55 : right of antenna -/

/-- Holders of the right of antenna, with what decides their yearly allotment. -/
inductive Titular
  | partidoRepresentado (deputadosEleitos : Nat)
  | partidoNaoRepresentado (participouNasUltimasLegislativas : Bool) (votosObtidos : Nat)
  | categoriaDeEntidades (pesoRepresentatividade somaPesosNaCategoria : Nat)
  | outraEntidadeComDireitoPorLei

/-- Source: Lei 54/2010 [corpo] art. 53 n.º 3 (vigor 1900-01-01). Yearly free antenna time in seconds. a) 10 minutes per
party represented in the Assembly of the Republic or a regional assembly, plus 15 seconds per elected deputy; b) 5
minutes per unrepresented party that stood in the latest legislative elections, plus 15 seconds per 15 000 votes
obtained (whole blocks); c) 60 minutes per category, shared by representativeness (the holder's share is
`3600 * weight / sum of weights`); d) 10 minutes for other entities with a legal right. -/
def tempoAntenaAnual : Titular → Nat
  | .partidoRepresentado d => 600 + 15 * d
  | .partidoNaoRepresentado participou votos => if participou then 300 + 15 * (votos / 15000) else 0
  | .categoriaDeEntidades peso soma => if soma = 0 then 0 else 3600 * peso / soma
  | .outraEntidadeComDireitoPorLei => 600

/-- Source: Lei 54/2010 [corpo] art. 53 n.º 5 (vigor 1900-01-01). A holder may not use the right of antenna more than
once every 15 days, nor in broadcasts lasting more than 5 or less than 2 minutes, unless its time is globally lower. -/
def utilizacaoAntenaValida (diasDesdeUltimaUtilizacao duracaoSegundos tempoGlobalSegundos : Nat) : Bool :=
  15 ≤ diasDesdeUltimaUtilizacao
    && (duracaoSegundos ≤ 300 && (120 ≤ duracaoSegundos || (tempoGlobalSegundos < 120 && duracaoSegundos ≤ tempoGlobalSegundos)))

/-- Every fixed allotment (a), (b) with participation, (d)) is at least 5 minutes, so the "globally lower" exception of
n.º 5 can only matter for a share of the pooled 60 minutes of c). -/
theorem excepcao_so_para_rateio (t : Titular) (h : tempoAntenaAnual t < 120) (h0 : 0 < tempoAntenaAnual t) :
    ∃ p s, t = .categoriaDeEntidades p s := by
  cases t with
  | partidoRepresentado d => simp [tempoAntenaAnual] at h; omega
  | partidoNaoRepresentado b v =>
    cases b <;> simp [tempoAntenaAnual] at h h0 <;> omega
  | categoriaDeEntidades p s => exact ⟨p, s, rfl⟩
  | outraEntidadeComDireitoPorLei => simp [tempoAntenaAnual] at h

/-- A holder with a share of at least 2 minutes within 5 minutes may always have a valid single use of the whole share. -/
theorem uso_total_valido (g : Nat) (h1 : 120 ≤ g) (h2 : g ≤ 300) : utilizacaoAntenaValida 15 g g = true := by
  simp [utilizacaoAntenaValida]; omega

/-- Source: Lei 54/2010 [corpo] art. 54 n.º 1, n.º 2 (vigor 1900-01-01). The right of antenna cannot be exercised on
Saturdays, Sundays and official holidays, and is suspended from one month before the start of the campaign of any
election or referendum (until the end of the electoral act, `fimDoActo`); it is non-transferable. -/
def exercicioAntenaPermitido (dia : Date) (eFeriadoOficial : Bool) (campanhas : List (Date × Date)) (transmitido : Bool) : Bool :=
  !transmitido && !eFeriadoOficial && dia.weekday < 5
    && !(campanhas.any fun (inicio, fim) => leD (subMonths inicio 1) dia && leD dia fim)

/-- Source: Lei 54/2010 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Antenna time is broadcast on the national service with
the largest audience, between 10 and 20 hours (start and end within that interval, in minutes of the day). -/
def emissaoAntenaConforme (eServicoNacionalMaiorAudiencia : Bool) (inicioMin fimMin : Nat) : Bool :=
  eServicoNacionalMaiorAudiencia && 10 * 60 ≤ inicioMin && inicioMin ≤ fimMin && fimMin ≤ 20 * 60

/-- Source: Lei 54/2010 [corpo] art. 55 n.º 2 (vigor 1900-01-01). The holder must ask for the reservation at least 48
hours before transmission and deliver the recording (or pre-recorded material) at least 24 hours before. -/
def reservaAntenaNoPrazo (horasAntesPedidoReserva horasAntesEntregaGravacao : Nat) : Bool :=
  48 ≤ horasAntesPedidoReserva && 24 ≤ horasAntesEntregaGravacao

/-! ## Reading comparison for art. 4 n.º 6 -/

set_option maxRecDepth 8000 in
/-- The cumulative and latest-event readings of art. 4 n.º 6 differ: a modification in January 2015 (two years: January
2017) followed by a renewal in June 2015 (one year: June 2016) gives 2017-01-01 cumulatively but 2016-06-01 if only the
latest event counts. -/
theorem leituras_art4_n6_divergem :
    let h : HistoricoLicenca := ⟨⟨2000, 1, 1⟩, some ⟨2015, 1, 1⟩, some ⟨2015, 6, 1⟩⟩
    alteracaoDominioDesde h = ⟨2017, 1, 1⟩ ∧ alteracaoDominioDesdeUltimo h = ⟨2016, 6, 1⟩ := by decide +kernel

/-- With no modification and no renewal both readings give three years after the original grant. -/
theorem leituras_art4_n6_coincidem_sem_eventos (d : Date) :
    alteracaoDominioDesde ⟨d, none, none⟩ = alteracaoDominioDesdeUltimo ⟨d, none, none⟩ := rfl

/-- Source-free sanity result for art. 4 n.º 4 and n.º 5: a holder who reaches exactly half of the services is barred
nationally (n.º 4, strict) but allowed locally (n.º 5, "superior a 50 %"). -/
theorem metade_nacional_proibida_local_permitida (n : Nat) :
    limiteNacionalFM n (2 * n) = false ∧ limiteLocalPorCircunscricao n (2 * n) = true := by
  simp [limiteNacionalFM, limiteLocalPorCircunscricao]; omega

end Law.Acts.Lei_54_2010.P001
