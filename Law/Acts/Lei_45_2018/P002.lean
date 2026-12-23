import Law.Common
import Law.Prazos.Counting

/-!
# Lei 45/2018 (TVDE), batch 002: licensing, drivers, vehicles, prices, platform duties, sanctions, contributions

## Articles formalized
* art. 3 (licenciamento do operador): n.ºs 1, 2, 4, 5, 8, 9, 10.
* art. 5 (subscrição prévia): n.ºs 1, 3, 4, 6.
* art. 6 (mobilidade reduzida): n.ºs 2, 3, 4, 6.
* art. 10 (motorista): n.ºs 1 to 11, 13, 15.
* art. 11 (idoneidade): n.ºs 1 to 6.
* art. 12 (veículos): n.ºs 1 to 10, 13, 14, 16 to 20.
* art. 13 (duração da atividade): n.ºs 1, 3.
* art. 15 (preço): n.ºs 3 to 8.
* art. 17 (licenciamento do gestor): n.ºs 1, 2, 4, 5, 8, 9, 12 to 16.
* art. 19 (serviços das plataformas): n.ºs 1 to 3.
* art. 19-A (vídeo facultativo): n.ºs 2 to 4, 7, 9 to 11.
* art. 25 (coimas), art. 26 (sanções acessórias), art. 28 (produto das coimas), art. 30 (contribuição), art. 32
  (regime transitório).

## Modelling choices and readings
* Facts the text leaves to judgment or to another administrative act (the IMT's reasoned view in art. 11 n.º 2,
  whether an extension is "fundamentada" in art. 32 n.º 3) are `Bool` inputs.
* Working days ("dias úteis") are plain naturals counted by the caller; no calendar is applied. Where the text says
  only "dias" (art. 3 n.º 10, art. 5 n.º 4) the number is also taken as given by the caller.
* Periods of years/months are counted by `addMonths`/`addYears` (same day n months later; the last day of the month
  when that day does not exist). The text is silent on that case.
* Art. 10 n.º 1: "titulares de certificado válido de motorista de TVDE ou de motorista de táxi inscritos junto de
  plataforma eletrónica licenciada" is read as requiring the platform registration for both kinds of driver (art. 25
  n.º 2 l) sanctions work "sem estar inscrito em plataforma eletrónica" as a separate limb of the same offence).
* Art. 10 n.º 4: "válido pelo período de cinco anos ... contados da data da respetiva emissão" is read as valid on
  every day strictly before the fifth anniversary of issue. The same reading is used for the course validity of n.º 6
  and for the vehicle age of art. 12 n.º 7 ("idade inferior a 10 anos").
* Art. 10 n.º 3 (taxi drivers): the dispensed requirements are b) and d) of n.º 2; a), c) and e) still apply, as
  does the platform registration.
* Art. 12 n.º 8: "anualmente" is read as at most one year after the previous inspection (first one: one year after
  first registration).
* Art. 19-A n.º 4: "sem agravamento de preço ou penalização, salvo indisponibilidade de veículo alternativo" is
  read so that the exception covers the whole phrase: a surcharge or penalty is lawful only when no alternative
  vehicle is available at the time of booking.
* Money is in cents, rates in milli-percent (`Law.Common`). The 5 % of art. 30 and the shares of arts. 28 and 30 n.º 8
  are kept exact in units of 10^-5 cent (`Law.scaled`); the statute prescribes no rounding.
* Fee percentages are computed on the value "sem IVA" (art. 15 n.º 3); the VAT split is an input of the caller.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None. Observations that are not defects: coima frames for natural and legal persons leave a gap between 4 500 € and
5 000 € (`coima_lacuna`), which is only a gap between two different addressees; art. 17 n.º 8 excludes "os titulares
dos órgãos de administração" from the public information, but art. 17 n.º 4 lists no such item (the exception was
carried over from art. 3 n.º 4 f)); art. 19-A has no coima of its own in art. 25.

## Left out
Art. 3 n.ºs 3 (revoked), 6, 7, 11; art. 5 n.º 2, 5; art. 6 n.ºs 1, 5; art. 10 n.ºs 12, 14 (only as a document in n.º 15),
16 to 18 (labour-law reference); art. 11 n.º 4; art. 12 n.º 11, 12 (advertising and bus-lane rules refer to other
regimes); art. 13 n.º 2; art. 15 n.ºs 1, 2; art. 17 n.ºs 3, 6, 7, 10, 11, 17; art. 19 n.º 4; art. 19-A n.ºs 1, 5, 6, 8,
12, 13; art. 25 n.ºs 1, 3 to 5 (reference to the general regime); art. 26 n.ºs 1, 2; art. 30 n.ºs 1, 5, 6, 7;
art. 31 is triaged.
-/

namespace Law.Acts.Lei_45_2018.P002

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- `a ≤ b` as a Bool. -/
def leD (a b : Date) : Bool := decide (a ≤ b)
def ltD (a b : Date) : Bool := decide (a < b)

/-- Outcome of a licensing request. -/
inductive Resultado
  | deferida
  | indeferida
  | tacitamenteDeferida
  deriving DecidableEq, Repr

/-! ## Art. 3 : licensing of the TVDE operator -/

/-- Source: Lei 45/2018 [corpo] art. 3 n.º 1, n.º 2 (vigor 2026-09-01). Operator licensing: the IMT decides within 30
working days after payment of the fee (`decisaoEm` = working day of the decision, `none` if none was given); silence
after that is tacit approval; a request that does not meet the requirements is refused (when a decision is given in time). -/
def resultadoLicencaOperador (requisitos : Bool) (decisaoEm : Option Nat) (favoravel : Bool) : Resultado :=
  match decisaoEm with
  | none => .tacitamenteDeferida
  | some n =>
    if 30 < n then .tacitamenteDeferida
    else if requisitos && favoravel then .deferida else .indeferida

/-- Source: Lei 45/2018 [corpo] art. 3 n.º 4, n.º 5 (vigor 2026-09-01). Application documents: each of the nine items
a) to i) must be supplied, unless the item is already held by a public authority and the applicant consented to its
collection (n.º 5). `entregue`, `emPosseDaAdministracao` and `consentimento` are indexed by the nine items. -/
def instrucaoOperadorCompleta (entregue emPosseDaAdministracao : Fin 9 → Bool) (consentimento : Bool) : Bool :=
  (List.finRange 9).all fun i => entregue i || (emPosseDaAdministracao i && consentimento)

/-- Source: Lei 45/2018 [corpo] art. 3 n.º 8 (vigor 2026-09-01). An operator licence is issued for at most five years
(in years; renewals are again of at most the same length "por iguais períodos"). -/
def validadeLicencaOperadorAdmissivel (anos : Nat) : Bool := anos ≤ 5

/-- Source: Lei 45/2018 [corpo] art. 3 n.º 9 (vigor 2026-09-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The renewal request must be made at least six months before the
end of the licence. -/
def renovacaoOperadorAtempo (pedido termoValidade : Date) : Bool :=
  leD pedido (mesesAntes termoValidade 6)

/-- Request on 31 August for a term on 28 February: the last day was 28 August. -/
example : renovacaoOperadorAtempo ⟨2027, 8, 31⟩ ⟨2028, 2, 28⟩ = false := by decide

/-- Source: Lei 45/2018 [corpo] art. 3 n.º 10 (vigor 2026-09-01). Changes to the access or exercise requirements must be
communicated to the IMT within 10 days of the change. -/
def comunicacaoAlteracaoOperadorAtempo (diasDesdeAlteracao : Nat) : Bool := diasDesdeAlteracao ≤ 10

/-! ## Art. 5 : prior subscription -/

/-- Source: Lei 45/2018 [corpo] art. 5 n.º 1 (vigor 2026-09-01). A TVDE service can only be contracted by prior
subscription and booking made through an electronic platform. -/
def contratacaoTVDEValida (subscricaoPrevia reservaPrevia viaPlataforma : Bool) : Bool :=
  subscricaoPrevia && reservaPrevia && viaPlataforma

/-- Source: Lei 45/2018 [corpo] art. 5 n.º 3 (vigor 2026-09-01). The manager must send to the AMT a copy of the adhesion
contract forms, and of every later change (`copiaEnviada` for the initial text, `alteracoesEnviadas` for changes). -/
def minutasComunicadasAMT (copiaEnviada alteracoesEnviadas : Bool) : Bool := copiaEnviada && alteracoesEnviadas

/-- Source: Lei 45/2018 [corpo] art. 5 n.º 4 (vigor 2026-09-01). The AMT may, within 20 days, notify the manager to
correct clauses; absence of notification within that time counts as a favourable opinion (the AMT's supervision is not
lost). `notificadoEm` is the day of the notification, if any. -/
def pronunciaFavoravelAMT (notificadoEm : Option Nat) : Bool :=
  match notificadoEm with
  | none => true
  | some n => 20 < n

/-- Source: Lei 45/2018 [corpo] art. 5 n.º 6 (vigor 2026-09-01). TVDE vehicles may not pick up passengers on the street on
request on the spot (hailing), nor at taxi ranks or other ranks where stationing is allowed to other vehicles. -/
def recolhaPassageirosProibida (solicitacaoNoLocal emPraca : Bool) : Bool := solicitacaoNoLocal || emPraca

/-! ## Art. 6 : passengers with reduced mobility -/

/-- Source: Lei 45/2018 [corpo] art. 6 n.º 2, n.º 3 (vigor 2018-11-01). Waiting time (minutes) for a vehicle that carries
mobility aids: less than 15; in exceptional situations justified by the platform it may be longer, never more than 30. -/
def esperaMobilidadeReduzidaConforme (minutos : Nat) (excecionalJustificada : Bool) : Bool :=
  decide (minutos < 15) || (excecionalJustificada && decide (minutos ≤ 30))

/-- Source: Lei 45/2018 [corpo] art. 6 n.º 4 (vigor 2018-11-01). The price of the service for a reduced-mobility request
is calculated exactly as for a service without such a request. -/
def precoMobilidadeReduzidaConforme (precoComPedido precoCalculadoSemPedido : Cents) : Bool :=
  precoComPedido == precoCalculadoSemPedido

/-- Source: Lei 45/2018 [corpo] art. 6 n.º 6 (vigor 2018-11-01). A platform that cannot guarantee the immediate service
must automatically inform the user of other available providers with that capacity. -/
def deveInformarOutrosPrestadores (garanteImediata : Bool) : Bool := !garanteImediata

/-! ## Art. 10 : the driver -/

/-- Facts about a TVDE driver for art. 10 n.º 2. -/
structure Motorista where
  cartaBDesde : Date
  grupo2 : Bool
  cursoConcluido : Bool
  cursoConcluidoEm : Date
  idoneo : Bool
  certificadoTVDEValido : Bool
  contratoEscrito : Bool

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 2 a) (vigor 2026-09-01). The driver holds a category B licence with the
group 2 endorsement for more than three years. -/
def cartaHaMaisDeTresAnos (m : Motorista) (hoje : Date) : Bool := m.grupo2 && ltD (addYears m.cartaBDesde 3) hoje

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 6 (vigor 2026-09-01). The initial course is valid for five years from
completion (read: valid on days strictly before the fifth anniversary). -/
def cursoInicialValido (m : Motorista) (hoje : Date) : Bool := m.cursoConcluido && ltD hoje (addYears m.cursoConcluidoEm 5)

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 2 (vigor 2026-09-01). The five cumulative requirements a) to e) of the TVDE
driver. -/
def requisitosMotoristaTVDE (m : Motorista) (hoje : Date) : Bool :=
  cartaHaMaisDeTresAnos m hoje && cursoInicialValido m hoje && m.idoneo && m.certificadoTVDEValido && m.contratoEscrito

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 1, n.º 3 (vigor 2026-09-01). Who may drive a TVDE vehicle: a driver with a valid
TVDE certificate meeting all of n.º 2, or a taxi driver with a valid taxi certificate (dispensed from the course and the
TVDE certificate) who meets a), c) and e); both must be registered with a licensed platform. -/
def podeConduzirTVDE (m : Motorista) (hoje : Date) (certificadoTaxiValido inscritoPlataforma : Bool) : Bool :=
  inscritoPlataforma &&
    (requisitosMotoristaTVDE m hoje ||
      (certificadoTaxiValido && cartaHaMaisDeTresAnos m hoje && m.idoneo && m.contratoEscrito))

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 4 (vigor 2026-09-01). The TVDE certificate is valid for five years from the
date of issue (read: strictly before the fifth anniversary). -/
def certificadoTVDEEmVigor (emissao hoje : Date) : Bool := ltD hoje (addYears emissao 5)

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 5 (vigor 2026-09-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Renewal of the certificate requires integrity and a completed
continuing-training course, and the request at least six months before the end of validity. -/
def renovacaoCertificadoAdmissivel (idoneo formacaoContinuaConcluida : Bool) (pedido termoValidade : Date) : Bool :=
  idoneo && formacaoContinuaConcluida && leD pedido (mesesAntes termoValidade 6)

/-- The six subjects of the initial course. -/
inductive Materia
  | comunicacao | normasConducao | tecnicasConducao | regulamentacaoTVDE | emergencia | conducaoIndividual
  deriving DecidableEq, Repr

def Materia.todas : List Materia :=
  [.comunicacao, .normasConducao, .tecnicasConducao, .regulamentacaoTVDE, .emergencia, .conducaoIndividual]

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 6 (vigor 2026-09-01). Initial course: at least 50 hours, with a theoretical and
a practical component, covering the six listed subjects. -/
def cursoInicialConforme (horas : Nat) (teorica pratica : Bool) (cobertas : List Materia) : Bool :=
  decide (50 ≤ horas) && teorica && pratica && Materia.todas.all (fun x => decide (x ∈ cobertas))

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 7 (vigor 2026-09-01). The initial course is completed with success if at least
80 % of the hours of each module were attended (`(frequentadas, total)` per module) and the final assessment is passed. -/
def cursoInicialAprovado (modulos : List (Nat × Nat)) (aprovadoNaAvaliacaoFinal : Bool) : Bool :=
  modulos.all (fun p => decide (4 * p.2 ≤ 5 * p.1)) && aprovadoNaAvaliacaoFinal

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 8 (vigor 2026-09-01). The final test has 30 questions; pass mark is 27 correct
answers. -/
def aprovadoNoTeste (certas : Nat) : Bool := decide (certas ≤ 30) && decide (27 ≤ certas)

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 9 (vigor 2026-09-01). The continuing course lasts eight hours and is passed by
full attendance. -/
def formacaoContinuaConcluida (duracaoHoras frequentadasHoras : Nat) : Bool :=
  duracaoHoras == 8 && frequentadasHoras == duracaoHoras

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 10 (vigor 2026-09-01). The TVDE continuing course may be replaced by the
taxi-driver continuing course. -/
def formacaoContinuaSatisfeita (cursoTVDE cursoTaxi : Bool) : Bool := cursoTVDE || cursoTaxi

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 11 (vigor 2026-09-01). The courses may only be given by driving schools or
trainers legally qualified and recognised by the IMT, which may not at the same time be TVDE operators. -/
def entidadeFormadoraAdmissivel (habilitadaEReconhecida eOperadorTVDE : Bool) : Bool :=
  habilitadaEReconhecida && !eOperadorTVDE

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 13 (vigor 2026-09-01). The IMT must seize the TVDE certificate when it is
proved that one of the requirements a) to c) of n.º 2 (licence, course, integrity) later ceases to be met. -/
def deveApreenderCertificado (cartaOk cursoOk idoneidadeOk : Bool) : Bool := !(cartaOk && cursoOk && idoneidadeOk)

/-- Source: Lei 45/2018 [corpo] art. 10 n.º 14, n.º 15 (vigor 2026-09-01). On duty the driver must carry the TVDE
certificate, the IMT guide (proof of a pending application, valid for the period it states) or the taxi certificate. -/
def documentoAbordoConforme (certificadoTVDE guiaEmVigor certificadoTaxi : Bool) : Bool :=
  certificadoTVDE || guiaEmVigor || certificadoTaxi

/-! ## Art. 11 : integrity -/

/-- A conviction examined for art. 11. -/
structure Condenacao where
  transitadaEmJulgado : Bool
  vidaIntegridadeLiberdade : Bool
  autodeterminacaoSexual : Bool
  conducaoPerigosaOuEmbriaguez : Bool
  noExercicioDaAtividade : Bool
  reabilitado : Bool
  imtConsideraIdoneoFundamentadamente : Bool

/-- Source: Lei 45/2018 [corpo] art. 11 n.º 1 (vigor 2026-09-01). A final conviction (in Portugal or abroad) for a crime
against life, physical integrity or personal liberty, sexual freedom, dangerous driving or driving drunk/under drugs, or
committed in the exercise of the driver's activity, is a cause of lack of integrity. -/
def Condenacao.causaFaltaIdoneidade (c : Condenacao) : Bool :=
  c.transitadaEmJulgado &&
    (c.vidaIntegridadeLiberdade || c.autodeterminacaoSexual || c.conducaoPerigosaOuEmbriaguez || c.noExercicioDaAtividade)

/-- Source: Lei 45/2018 [corpo] art. 11 n.º 2 (vigor 2026-09-01). Such a conviction does not affect integrity if the person
was rehabilitated, nor prevents the IMT from finding, with reasons, that the conditions of integrity are met. -/
def Condenacao.afetaIdoneidade (c : Condenacao) : Bool :=
  c.causaFaltaIdoneidade && !c.reabilitado && !c.imtConsideraIdoneoFundamentadamente

/-- Source: Lei 45/2018 [corpo] art. 11 n.º 1, n.º 2 (vigor 2026-09-01). A driver is of good integrity when no conviction
affects it. -/
def idoneo (condenacoes : List Condenacao) : Bool := condenacoes.all (fun c => !c.afetaIdoneidade)

/-- Source: Lei 45/2018 [corpo] art. 11 n.º 3 (vigor 2026-09-01). For issue or renewal, a criminal record certificate of
the foreign country(ies) is required if the applicant lived abroad for six months or more in the five years before the
request. -/
def exigeCertificadoEstrangeiro (mesesForaNosCincoAnos : Nat) : Bool := decide (6 ≤ mesesForaNosCincoAnos)

/-- Source: Lei 45/2018 [corpo] art. 11 n.º 5, n.º 6 (vigor 2026-09-01). When the IMT cannot obtain the record by itself it
notifies the applicant with a deadline; a required certificate not supplied by then prevents issue or renewal. -/
def emissaoImpedidaPorFaltaDeCertificado (exigivel apresentado prazoFixadoDecorrido : Bool) : Bool :=
  exigivel && !apresentado && prazoFixadoDecorrido

/-! ## Art. 12 : vehicles -/

/-- Facts about a vehicle for art. 12. -/
structure Veiculo where
  registadoIMT : Bool
  inscritoPlataforma : Bool
  atestadoPeloGestor : Bool
  ligeiroPassageiros : Bool
  matriculaNacional : Bool
  lotacaoComCondutor : Nat
  primeiraMatricula : Date
  exclusivamenteEletrico : Bool
  seguroResponsabilidadeCivil : Cents
  disticoInamovivelVisivelAssociadoAoRegisto : Bool

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 6 (vigor 2026-09-01). Only light passenger cars with national plates and at most
nine seats including the driver. -/
def tipoVeiculoAdmissivel (v : Veiculo) : Bool :=
  v.ligeiroPassageiros && v.matriculaNacional && decide (v.lotacaoComCondutor ≤ 9)

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 7 (vigor 2026-09-01). Vehicle age below 10 years from first registration, or
below 12 for light exclusively electric cars (read: strictly before the 10th/12th anniversary). -/
def idadeVeiculoAdmissivel (v : Veiculo) (hoje : Date) : Bool :=
  ltD hoje (addYears v.primeiraMatricula (if v.exclusivamenteEletrico then 12 else 10))

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 8 (vigor 2026-09-01). Annual periodic inspection; the first one a year after
first registration, then within a year of the previous one (`ultima` = date of the last inspection, if any). -/
def inspecaoEmDia (primeiraMatricula : Date) (ultima : Option Date) (hoje : Date) : Bool :=
  match ultima with
  | none => leD hoje (addYears primeiraMatricula 1)
  | some u => leD hoje (addYears u 1)

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 9 (vigor 2026-09-01). Civil liability insurance covering passengers, for at
least the legal minimum (a parameter). -/
def seguroConforme (v : Veiculo) (minimoLegal : Cents) : Bool := decide (minimoLegal ≤ v.seguroResponsabilidadeCivil)

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 1, n.º 10 (vigor 2026-09-01). A vehicle may be used for TVDE only if registered
with the IMT, entered by the operator on a platform whose manager attested the legal requirements, and carrying the
tamper-proof sticker tied to the registration. -/
def registoEDisticoConformes (v : Veiculo) : Bool :=
  v.registadoIMT && v.inscritoPlataforma && v.atestadoPeloGestor && v.disticoInamovivelVisivelAssociadoAoRegisto

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 1, n.º 6 to n.º 10 (vigor 2026-09-01). Whole eligibility of a vehicle, to the
extent the text states it as conditions on the vehicle itself. -/
def veiculoAdmissivel (v : Veiculo) (hoje : Date) (ultimaInspecao : Option Date) (minimoSeguro : Cents) : Bool :=
  registoEDisticoConformes v && tipoVeiculoAdmissivel v && idadeVeiculoAdmissivel v hoje &&
    inspecaoEmDia v.primeiraMatricula ultimaInspecao hoje && seguroConforme v minimoSeguro

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 3, n.º 4 (vigor 2026-09-01). Vehicle registration lasts five years (renewable)
and never beyond the end of the operator's licence: the effective end of a registration started on `inicio`. -/
def fimEfetivoRegistoVeiculo (inicio fimLicencaOperador : Date) : Date :=
  if leD (addYears inicio 5) fimLicencaOperador then addYears inicio 5 else fimLicencaOperador

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 5 (vigor 2026-09-01). The platform manager may not own TVDE vehicles nor
finance or be directly or indirectly interested in their acquisition, rental, leasing or other use. -/
def gestorRelacaoVeiculosAdmissivel (proprietario financia parteInteressada : Bool) : Bool :=
  !(proprietario || financia || parteInteressada)

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 13, n.º 14 (vigor 2026-09-01). The digital identifier may publicly confirm only:
authorised vehicle, plate, operator licence number and valid TVDE insurance. -/
inductive InformacaoPublica
  | veiculoAutorizado | matricula | licencaOperador | seguroValido
  | outra
  deriving DecidableEq, Repr

def informacaoPublicaPermitida : InformacaoPublica → Bool
  | .outra => false
  | _ => true

/-- How a vehicle is made available to the operator. -/
inductive TituloAfetacao
  | propriedade | aluguer | leasing | comodato | usufruto | outro
  deriving DecidableEq, Repr

/-- Facts for the commodatum exception of art. 12 n.ºs 17 to 19. -/
structure Comodato where
  proprietarioMotoristaHabilitado : Bool
  entreProprietarioEOperador : Bool
  conduzidoSoPeloProprietario : Bool
  associacaoNominalRegistoIMT : Bool
  associacaoNominalPlataforma : Bool
  subcomodatoOuCessao : Bool
  cedidoATerceiros : Bool

/-- Source: Lei 45/2018 [corpo] art. 12 n.º 16, n.º 17, n.º 18, n.º 19 (vigor 2026-09-01). Commodatum and usufruct are
prohibited; the only exception is a commodatum between the driver-owner (qualified) and the operator, if the vehicle is
driven only by that owner, the owner-vehicle-operator association is recorded at the IMT and on the platform, and there is no
sub-commodatum, assignment or successive transfer, nor availability to relatives, third parties or other drivers. -/
def afetacaoAdmissivel (t : TituloAfetacao) (c : Comodato) : Bool :=
  match t with
  | .usufruto => false
  | .comodato =>
    c.proprietarioMotoristaHabilitado && c.entreProprietarioEOperador && c.conduzidoSoPeloProprietario &&
      c.associacaoNominalRegistoIMT && c.associacaoNominalPlataforma && !c.subcomodatoOuCessao && !c.cedidoATerceiros
  | _ => true

/-! ## Art. 13 : duration of the activity -/

/-- Source: Lei 45/2018 [corpo] art. 13 n.º 1 (vigor 2026-09-01). A driver may not operate TVDE vehicles for more than ten
hours within 24 hours, whatever the number of platforms; a shorter period set by mandatory rules (`limiteImperativoMin`, in
minutes) prevails. `minutosPorPlataforma` is the activity in one 24-hour window. -/
def duracaoConforme (minutosPorPlataforma : List Nat) (limiteImperativoMin : Option Nat) : Bool :=
  decide (minutosPorPlataforma.sum ≤ 600) &&
    (match limiteImperativoMin with
     | none => true
     | some l => decide (minutosPorPlataforma.sum ≤ l))

/-- Source: Lei 45/2018 [corpo] art. 13 n.º 3 (vigor 2026-09-01). Platforms keep for two years the activity records of
operators, drivers and vehicles: the earliest date the record of `data` may be erased. -/
def conservacaoRegistosAte (data : Date) : Date := addYears data 2

/-! ## Art. 15 : price and payment -/

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 3 (vigor 2026-09-01). The intermediation fee may not exceed 25 % of the trip
value computed under the previous numbers, excluding VAT. -/
def taxaIntermediacaoAdmissivel (taxa valorViagemSemIVA : Int) : Bool := decide (taxa * 100 ≤ valorViagemSemIVA * 25)

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 4, n.º 5 (vigor 2026-09-01). Before and during each trip the platform shows the
price formula (total price, fee, tariffs by distance, time and dynamic factor); dynamic tariffs may be applied only per
that formula with the weighting factors communicated beforehand. -/
def tarifaDinamicaAdmissivel (formulaDisponibilizada fatoresComunicadosAntes calculadaSegundoFormula : Bool) : Bool :=
  formulaDisponibilizada && fatoresComunicadosAntes && calculadaSegundoFormula

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 6 (vigor 2026-09-01). The platform must also offer, for any route, a
predetermined fixed price which, if accepted, is the price charged whatever distance or time. -/
def precoAFinal (aceitouPrecoFixo : Bool) (precoFixo precoCalculado : Cents) : Cents :=
  if aceitouPrecoFixo then precoFixo else precoCalculado

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 7 (vigor 2026-09-01). Payment is processed and recorded through the platform,
by electronic means only. -/
def pagamentoAdmissivel (viaPlataforma meioEletronico : Bool) : Bool := viaPlataforma && meioEletronico

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 8 (vigor 2026-09-01). The electronic invoice sent a reasonable time after the
service contains the five items a) to e) (reference code, origin/destination, time and distance, total with VAT
breakdown, price calculation including the fee). -/
def faturaEletronicaCompleta (codigoUnico origemDestino tempoDistancia totalComIVA demonstracaoCalculo : Bool) : Bool :=
  codigoUnico && origemDestino && tempoDistancia && totalComIVA && demonstracaoCalculo

/-! ## Art. 17 : licensing of the platform manager -/

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 1, n.º 2 (vigor 2026-09-01). Manager licensing follows the same decision rule
as the operator's: decision within 30 working days of payment, silence is tacit approval, a failure of requirements is
a ground for refusal. -/
def resultadoLicencaGestor (requisitos : Bool) (decisaoEm : Option Nat) (favoravel : Bool) : Resultado :=
  match decisaoEm with
  | none => .tacitamenteDeferida
  | some n =>
    if 30 < n then .tacitamenteDeferida
    else if requisitos && favoravel then .deferida else .indeferida

/-- The licensing requirements of a platform manager, art. 17 n.º 4 a) to h). -/
inductive RequisitoGestor
  | identificacao | situacaoFiscalContributiva | marca | idoneidade | capacidadeTecnologica | clausulasEnviadasAMT
  | pactoSocial | registosPublicos
  deriving DecidableEq, Repr

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 4, n.º 5 (vigor 2026-09-01). All eight requirements must be met; a manager
without a seat in Portugal must also name a representative in Portugal, identified by the same elements. -/
def requisitosGestorCumpridos (cumpre : RequisitoGestor → Bool) (sedeEmPortugal : Bool) (representanteComunicado : Bool) : Bool :=
  [RequisitoGestor.identificacao, .situacaoFiscalContributiva, .marca, .idoneidade, .capacidadeTecnologica,
    .clausulasEnviadasAMT, .pactoSocial, .registosPublicos].all cumpre && (sedeEmPortugal || representanteComunicado)

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 8, n.º 9 (vigor 2026-09-01). The information of n.ºs 4 and 5 must be available on
the platform for any interested person, except the company's articles of association (`pactoSocial`); the IMT website
lists the managers and, for each, items a) to e). -/
def requisitoVisivelNaPlataforma : RequisitoGestor → Bool
  | .pactoSocial => false
  | _ => true

def requisitoVisivelNoSitioIMT : RequisitoGestor → Bool
  | .identificacao | .situacaoFiscalContributiva | .marca | .idoneidade | .capacidadeTecnologica => true
  | _ => false

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 12, n.º 13 (vigor 2026-09-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. A manager licence lasts at most five years, renewable
by equal periods; the renewal request is due at least six months before the end of validity. -/
def licencaGestorAdmissivel (anos : Nat) (pedidoRenovacao termoValidade : Option Date) : Bool :=
  decide (anos ≤ 5) &&
    (match pedidoRenovacao, termoValidade with
     | some p, some t => leD p (mesesAntes t 6)
     | _, _ => true)

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 14 (vigor 2026-09-01). Changes to the access or exercise requirements must be
communicated to the IMT within 10 working days. -/
def comunicacaoAlteracaoGestorAtempo (diasUteisDesdeAlteracao : Nat) : Bool := diasUteisDesdeAlteracao ≤ 10

/-- Source: Lei 45/2018 [corpo] art. 17 n.º 15, n.º 16 (vigor 2026-09-01). A later lack of requirements must be cured
within the period granted by the entity that finds it; if not, a revocation procedure is opened ex officio. -/
def iniciaRevogacaoOficiosa (faltaSuprida prazoConcedidoDecorrido : Bool) : Bool := !faltaSuprida && prazoConcedidoDecorrido

/-! ## Art. 19 : services offered by platforms -/

/-- The ten items of art. 19 n.º 1 a) to j). -/
structure ServicosPlataforma where
  informacaoMercado : Bool
  precoEFormula : Bool
  percursoMapa : Bool
  avaliacaoEBotaoQueixas : Bool
  identificacaoMotorista : Bool
  fotografiaVeiculo : Bool
  faturaEletronica : Bool
  opcoesTransporte : Bool
  motoristaLinguaPortuguesa : Bool
  emergencia : Bool

/-- Source: Lei 45/2018 [corpo] art. 19 n.º 1 (vigor 2026-09-01). Before and during each trip the platform must provide all
ten listed items. -/
def servicosObrigatoriosCumpridos (s : ServicosPlataforma) : Bool :=
  s.informacaoMercado && s.precoEFormula && s.percursoMapa && s.avaliacaoEBotaoQueixas && s.identificacaoMotorista &&
    s.fotografiaVeiculo && s.faturaEletronica && s.opcoesTransporte && s.motoristaLinguaPortuguesa && s.emergencia

/-- Source: Lei 45/2018 [corpo] art. 19 n.º 2 (vigor 2026-09-01). For complaints and supervision: a visible complaints button
on the main page leading to an electronic complaints book, alternative dispute resolution information, trip rating by
user and driver, subscription account management with cancellation, and accessibility rules. -/
def meiosReclamacaoDisponiveis (botaoVisivelELivro resolucaoAlternativa avaliacaoUtilizadorEMotorista
    gestaoContaECancelamento regrasAcessibilidade : Bool) : Bool :=
  botaoVisivelELivro && resolucaoAlternativa && avaliacaoUtilizadorEMotorista && gestaoContaECancelamento && regrasAcessibilidade

/-- Source: Lei 45/2018 [corpo] art. 19 n.º 3 (vigor 2026-09-01). Complaint records and the procedure are kept for at least
two years from the date of the complaint: the earliest date they may be erased. -/
def conservacaoQueixasAte (dataQueixa : Date) : Date := addYears dataQueixa 2

/-! ## Art. 19-A : optional in-vehicle video -/

/-- Source: Lei 45/2018 [corpo] art. 19-A n.º 2, n.º 3 (vigor 2026-09-01). Video is off by default; it may be switched on for a
specific trip only after prior clear information to the user (before booking) and to the driver (before accepting) and
express acceptance by both; image only, never sound. -/
def registoVideoLicito (ligadoPorDefeito infoPreviaUtilizador infoPreviaMotorista aceiteUtilizador aceiteMotorista
    captaSom : Bool) : Bool :=
  !ligadoPorDefeito && infoPreviaUtilizador && infoPreviaMotorista && aceiteUtilizador && aceiteMotorista && !captaSom

/-- Source: Lei 45/2018 [corpo] art. 19-A n.º 4 (vigor 2026-09-01). If video is offered the user must be able to book without
it, with no price increase or penalty unless no alternative vehicle is available at booking (read: the exception covers the
whole phrase); a user who does not accept video may cancel without penalty. -/
def alternativaSemVideoConforme (agravamentoOuPenalizacao veiculoAlternativoDisponivel penalizaCancelamento : Bool) : Bool :=
  (!agravamentoOuPenalizacao || !veiculoAlternativoDisponivel) && !penalizaCancelamento

/-- Who asks to see recorded images. -/
inductive Entidade
  | autoridadeJudiciaria | orgaoPoliciaCriminal | autoridadeAdministrativaCompetente
  | gestor | operador | motorista | utilizador
  deriving DecidableEq, Repr

/-- Source: Lei 45/2018 [corpo] art. 19-A n.º 7 (vigor 2026-09-01). Images are encrypted and inaccessible to the manager,
operator, driver and user; only a judicial authority, criminal police body or competent administrative authority may
access them, when necessary for an incident about physical integrity, personal liberty, property or road safety. -/
def acessoImagensAdmissivel (e : Entidade) (necessarioParaIncidente : Bool) : Bool :=
  match e with
  | .autoridadeJudiciaria | .orgaoPoliciaCriminal | .autoridadeAdministrativaCompetente => necessarioParaIncidente
  | _ => false

/-- Source: Lei 45/2018 [corpo] art. 19-A n.º 9 (vigor 2026-09-01). Images are kept at most 30 days from capture, then
automatically deleted, unless a reported incident or a reasoned request from a competent authority justifies keeping them
for the strictly necessary period (`conservacaoNecessaria`). -/
def conservacaoImagensAdmissivel (diasDesdeCaptacao : Nat) (incidenteOuPedidoFundamentado : Bool) (conservacaoNecessaria : Bool) : Bool :=
  decide (diasDesdeCaptacao ≤ 30) || (incidenteOuPedidoFundamentado && conservacaoNecessaria)

/-- Possible uses of the images. -/
inductive UsoImagens
  | segurancaUtilizadoresMotoristas
  | controloLaboral | avaliacaoDesempenho | avaliacaoComercial | precos | perfilagem | publicidade
  | reconhecimentoFacialOuBiometria | outroFim
  deriving DecidableEq, Repr

/-- Source: Lei 45/2018 [corpo] art. 19-A n.º 10, n.º 11 (vigor 2026-09-01). The images may be used only for the safety of
users and drivers; labour control, performance or commercial evaluation, pricing, profiling, advertising, other purposes
and facial recognition, biometric identification, emotion detection and automated behavioural analysis are forbidden. -/
def usoImagensPermitido : UsoImagens → Bool
  | .segurancaUtilizadoresMotoristas => true
  | _ => false

/-! ## Art. 25 and 26 : sanctions -/

/-- Natural or legal person. -/
inductive Pessoa
  | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 45/2018 [corpo] art. 25 n.º 2 (vigor 2026-09-01). Coima frame, in cents, for the listed infractions a) to ff):
250 € to 4 500 € for natural persons, 5 000 € to 44 000 € for legal persons. -/
def quadroCoima : Pessoa → Int × Int
  | .singular => (25000, 450000)
  | .coletiva => (500000, 4400000)

def coimaAdmissivel (p : Pessoa) (c : Int) : Bool := decide ((quadroCoima p).1 ≤ c) && decide (c ≤ (quadroCoima p).2)

/-- Source: Lei 45/2018 [corpo] art. 25 n.º 3 (vigor 2026-09-01). Attempt and negligence are punishable: both are
infractions in their own right (the reduction of the maximum for negligence is for the general regime and not stated here). -/
def punivel (consumada tentativa negligente : Bool) : Bool := consumada || tentativa || negligente

/-- Source: Lei 45/2018 [corpo] art. 26 n.º 3 (vigor 2026-09-01). The accessory sanction of activity bar lasts at most two
years from the final conviction. -/
def sancaoAcessoriaAdmissivel (decisaoDefinitiva fimInterdicao : Date) : Bool := leD fimInterdicao (addYears decisaoDefinitiva 2)

/-! ## Art. 28 and 30 : proceeds of coimas, regulation contribution -/

/-- Source: Lei 45/2018 [corpo] art. 28 (vigor 2026-09-01). Proceeds of coimas: 60 % State, 20 % IMT (own revenue), 20 %
public fund for mobility and transport. Result `(Estado, IMT, fundo)` in units of 10^-5 cent. -/
def repartoCoimas (produto : Cents) : Int × Int × Int :=
  (scaled produto 60000, scaled produto 20000, scaled produto 20000)

/-- Source: Lei 45/2018 [corpo] art. 30 n.º 2, n.º 3 (vigor 2026-09-01). The monthly contribution is 5 % of the
intermediation fees charged in the previous month (units of 10^-5 cent); `taxas` lists the fee charged on each trip. -/
def contribuicaoMensal (taxas : List Int) : Int := scaled taxas.sum 5000

/-- Source: Lei 45/2018 [corpo] art. 30 n.º 3, n.º 4 (vigor 2026-09-01). Self-assessed monthly, for services of month `m`; paid
and the activity report sent to the AMT by the last day of the following month. -/
def prazoPagamentoContribuicao (mesServicos : Date) : Date :=
  let n := addMonths ⟨mesServicos.y, mesServicos.m, 1⟩ 1
  ⟨n.y, n.m, Date.daysInMonth n.y n.m⟩

/-- Source: Lei 45/2018 [corpo] art. 30 n.º 8 (vigor 2026-09-01). The contribution is allocated 40 % to the Fundo para o
Serviço Público de Transportes, 30 % to the AMT, 30 % to the IMT; result `(fundo, AMT, IMT)` in units of 10^-5 cent. -/
def repartoContribuicao (montante : Cents) : Int × Int × Int :=
  (scaled montante 40000, scaled montante 30000, scaled montante 30000)

/-! ## Art. 32 : transitional rule -/

/-- Source: Lei 45/2018 [corpo] art. 32 n.º 1, n.º 3 (vigor 1900-01-01). Platform operators have 60 days and TVDE operators
and drivers 120 days from the entry into force to comply; the IMT board may extend either by a reasoned decision for up to
180 further days. `prorrogacao` is the extension in days (only valid with a reasoned decision). -/
def diasParaConformar (plataforma : Bool) (prorrogacaoFundamentada : Bool) (prorrogacaoDias : Nat) : Nat :=
  (if plataforma then 60 else 120) + (if prorrogacaoFundamentada then min prorrogacaoDias 180 else 0)

def prazoConformacaoAte (entradaEmVigor : Date) (plataforma : Bool) (prorrogacaoFundamentada : Bool) (prorrogacaoDias : Nat) : Date :=
  Date.addDays entradaEmVigor (diasParaConformar plataforma prorrogacaoFundamentada prorrogacaoDias)

/-- Source: Lei 45/2018 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The IMT board approves the model of the driver certificate
within 30 days of publication of the law. -/
def prazoModeloCertificado (publicacao : Date) : Date := Date.addDays publicacao 30

/-! ## Theorems -/

/-- Silence beats the requirements: after 30 working days the licence is tacitly granted even if the requirements are not
met (art. 3 n.º 1 with n.º 2). The refusal ground only works for a decision in time. -/
theorem tacito_independente_dos_requisitos (r : Bool) (n : Nat) (h : 30 < n) (f : Bool) :
    resultadoLicencaOperador r (some n) f = .tacitamenteDeferida := by
  simp [resultadoLicencaOperador, h]

theorem decisao_a_tempo_exige_requisitos (n : Nat) (h : n ≤ 30) (f : Bool) :
    resultadoLicencaOperador false (some n) f = .indeferida := by
  simp [resultadoLicencaOperador, Nat.not_lt.mpr h]

/-- Waiting time for mobility-reduced requests: exactly 15 minutes is allowed only as an exception; 30 is the absolute cap. -/
theorem espera_mobilidade (m : Nat) (e : Bool) :
    esperaMobilidadeReduzidaConforme m e = true → m ≤ 30 := by
  simp [esperaMobilidadeReduzidaConforme]
  omega

theorem espera_15_so_excecional : esperaMobilidadeReduzidaConforme 15 false = false ∧
    esperaMobilidadeReduzidaConforme 15 true = true := by decide

/-- The test pass mark of art. 10 n.º 8 is 90 %: at most three wrong answers. -/
theorem teste_tres_erros (c : Nat) (h : c ≤ 30) : aprovadoNoTeste c = true ↔ 30 - c ≤ 3 := by
  simp [aprovadoNoTeste, h]; omega

/-- The initial-course attendance rule is a per-module test: a short module cannot be offset by the others. -/
theorem frequencia_por_modulo : cursoInicialAprovado [(10, 10), (1, 10)] true = false := by decide

/-- A taxi driver is dispensed from the course and TVDE certificate but not from integrity. -/
theorem taxi_exige_idoneidade (m : Motorista) (h : m.idoneo = false) (hoje : Date) :
    podeConduzirTVDE m hoje true true = false := by
  simp [podeConduzirTVDE, requisitosMotoristaTVDE, h]

/-- The platform registration is required in both routes. -/
theorem inscricao_sempre_exigida (m : Motorista) (hoje : Date) (t : Bool) :
    podeConduzirTVDE m hoje t false = false := by simp [podeConduzirTVDE]

/-- Seizure is for a), b) or c) only: losing the certificate (d) or contract (e) is not a ground for seizure. -/
theorem apreensao_so_a_a_c : deveApreenderCertificado true true true = false := by decide

theorem reabilitado_nao_afeta (c : Condenacao) (h : c.reabilitado = true) : c.afetaIdoneidade = false := by
  simp [Condenacao.afetaIdoneidade, h]

/-- Usufruct can never be admissible for a TVDE vehicle. -/
theorem usufruto_nunca (c : Comodato) : afetacaoAdmissivel .usufruto c = false := rfl

/-- A commodatum is admissible only for a vehicle driven solely by its owner, recorded at the IMT and the platform. -/
theorem comodato_so_proprietario (c : Comodato) (h : afetacaoAdmissivel .comodato c = true) :
    c.conduzidoSoPeloProprietario = true ∧ c.associacaoNominalRegistoIMT = true ∧ c.associacaoNominalPlataforma = true ∧
      c.subcomodatoOuCessao = false ∧ c.cedidoATerceiros = false := by
  simp [afetacaoAdmissivel] at h
  simp [h]

theorem leD_refl (d : Date) : leD d d = true := decide_eq_true (Nat.le_refl (Date.key d))

/-- The registration never outlives the operator's licence nor five years (art. 12 n.º 3 and 4). -/
theorem registo_nunca_depois_da_licenca (i f : Date) : leD (fimEfetivoRegistoVeiculo i f) f = true := by
  unfold fimEfetivoRegistoVeiculo
  split
  · assumption
  · exact leD_refl _

theorem registo_nunca_alem_de_cinco_anos (i f : Date) : leD (fimEfetivoRegistoVeiculo i f) (addYears i 5) = true := by
  unfold fimEfetivoRegistoVeiculo
  split
  · exact leD_refl _
  · rename_i h
    simp only [leD, Bool.not_eq_true] at h ⊢
    simp only [decide_eq_false_iff_not] at h
    simp only [decide_eq_true_eq]
    exact Nat.le_of_lt (Nat.lt_of_not_le h)

/-- Ten hours is a total across platforms: two platforms of six hours each are already over the limit although each is
under it. -/
theorem limite_vale_no_total : duracaoConforme [360] none = true ∧ duracaoConforme [360, 360] none = false := by decide

/-- A lower mandatory limit prevails over the ten hours. -/
theorem limite_imperativo_prevalece : duracaoConforme [500] (some 480) = false ∧ duracaoConforme [500] none = true := by decide

/-- Art. 15 n.º 3: 25 % of 10,00 € is 2,50 €. -/
theorem taxa_limite : taxaIntermediacaoAdmissivel 250 1000 = true ∧ taxaIntermediacaoAdmissivel 251 1000 = false := by decide

/-- Art. 25 n.º 2: the frames of natural and legal persons do not overlap and leave a gap (4 500 € to 5 000 € exclusive)
that is admissible for neither. This is not a defect: the frames address different persons. -/
theorem coima_lacuna (c : Int) (h1 : 450000 < c) (h2 : c < 500000) :
    coimaAdmissivel .singular c = false ∧ coimaAdmissivel .coletiva c = false := by
  simp [coimaAdmissivel, quadroCoima]
  constructor <;> intro <;> omega

/-- The shares of art. 28 are exactly the total (60 + 20 + 20 = 100 %). -/
theorem reparto_coimas_soma (p : Cents) :
    (repartoCoimas p).1 + (repartoCoimas p).2.1 + (repartoCoimas p).2.2 = scaled p 100000 := by
  simp [repartoCoimas, scaled]
  omega

/-- The shares of art. 30 n.º 8 are exactly the total (40 + 30 + 30 = 100 %). -/
theorem reparto_contribuicao_soma (m : Cents) :
    (repartoContribuicao m).1 + (repartoContribuicao m).2.1 + (repartoContribuicao m).2.2 = scaled m 100000 := by
  simp [repartoContribuicao, scaled]
  omega

/-- If every fee respects the 25 % cap of art. 15 n.º 3, the contribution of art. 30 (5 % of fees) is at most 1,25 % of
the trip values, in units of 10^-5 cent. -/
theorem contribuicao_limite : ∀ viagens : List (Int × Int),
    (∀ p ∈ viagens, taxaIntermediacaoAdmissivel p.2 p.1 = true) → (∀ p ∈ viagens, 0 ≤ p.1) →
    contribuicaoMensal (viagens.map (·.2)) * 100 ≤ scaled (viagens.map (·.1)).sum 1250 * 100 := by
  intro viagens
  induction viagens with
  | nil => intro _ _; simp [contribuicaoMensal, scaled]
  | cons p rest ih =>
    intro h1 h2
    have ih' := ih (fun q hq => h1 q (List.mem_cons_of_mem _ hq)) (fun q hq => h2 q (List.mem_cons_of_mem _ hq))
    have hp := h1 p (List.mem_cons_self ..)
    simp [taxaIntermediacaoAdmissivel] at hp
    simp [contribuicaoMensal, scaled] at ih' ⊢
    omega

/-- The contribution for services in January 2024 is due on 29 February 2024 (leap year). -/
theorem prazo_contribuicao_exemplo : prazoPagamentoContribuicao ⟨2024, 1, 15⟩ = ⟨2024, 2, 29⟩ := by decide

/-- Extension in art. 32 n.º 3: the latest compliance date is 240 days (platforms) or 300 days (operators and drivers) after
entry into force, whatever extension is requested. -/
theorem prazo_maximo_conformacao (f : Bool) (p : Nat) :
    diasParaConformar true f p ≤ 240 ∧ diasParaConformar false f p ≤ 300 := by
  unfold diasParaConformar
  cases f <;> simp <;> omega

end Law.Acts.Lei_45_2018.P002
