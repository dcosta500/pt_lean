import Law.Common

/-!
# Decreto-Lei n.º 131/95, annex (Código do Registo Civil), batch 002

Articles are those of the annex (ctx `anexo`).

## Formalized
* Registo de casamento: arts. 182 n.º 2, 187-B n.º 1, 187-C n.º 2, 188, 191.
* Óbito: arts. 192, 197, 202-B, 203, 208, 209, 209-A, 210-C, 210-I, 220-E n.º 2 and 3.
* Justificação judicial and impedimentos: arts. 226, 234, 235, 237, 239, 246, 247, 249, 250.

## Modelling choices
* Calendar days are `Nat` day numbers. "Prazo de n dias a contar de d" is read as: the last day is `d + n`
  (the day of the event is not counted); an act done on a day `t` is on time iff `t ≤ d + n`. Hours are `Nat` hours on
  a common clock; a period of 48 hours ends at `start + 48`.
* Facts the text leaves to the facts of the case (whether a hold-up is "possible", whether publication is
  "dispensável") are `Bool` inputs. "Sempre que possível por via electrónica" is not a condition of validity and is left
  out of the deadline functions.
* Where the text does not say what starts a period, the starting point is a named parameter and the choice is stated
  next to the definition.

## Readings
* Art. 188 n.º 2 "dentro dos sete dias subsequentes à celebração": a transcription on the day of the celebration
  counts as within the period (`dias ≤ 7`). Art. 191 n.º 2 "dentro dos sete dias imediatos" is read the same way.
* Art. 197 n.º 1 "tendo o óbito ocorrido há mais de um ano": the declaration date is strictly after the same day one
  year later (29 February is carried to the 1 March by the date order).
* Art. 210-C n.º 1: the period ends on the last day of the third calendar month after the month of death.
* Art. 210-I n.º 6 "no prazo de 60 dias": the statute does not say from when; the input is the number of days elapsed
  since the IRN's request to the câmara.
* Art. 235 n.º 1 a) "no prazo de 8 dias": counted from the citation.
* Art. 250 n.º 2 "no prazo estabelecido no número anterior": the two days run again from the new conclusion of the
  process to the judge.

## What the theorems show
* Art. 208: if both authorities comply, the judicial justification is promoted at most 90 days after the shipwreck
  (`naufragio_limite_90`).
* Arts. 209 and 209-A: between 22 and 24 weeks no spontaneous fetal death needs a certificate, so n.º 1 binds only a
  spontaneous interruption after the 24th week (`morteFetal_espontanea_so_apos_24`); a voluntary one never does
  (`morteFetal_ivg_nunca`).
* Art. 210-C: the period always ends after the death (`prazo210C_depois_da_morte`).
* Art. 235 n.º 1 b) and n.º 2: the edital is posted for exactly as long as the interested parties have to oppose
  (`edital_afixacao_igual_oposicao`).
* Art. 247: a compliant citation leaves the nubentes at most 25 days after the declaration to contest
  (`impugnacao_limite_25`).
* Arts. 188 n.º 2 and 191 n.º 2 use the same seven days (`sete_dias_188_191`).

## Findings
None.

## Left out
* Art. 182 n.º 1 (content of the homologation despacho is fixed by reference to art. 181), art. 187-B n.º 2 and
  art. 187-C n.º 3 (cross-references), art. 187-C n.º 1 (every conservatória is competent), art. 220-E n.º 1
  (reference to Lei 67/98), art. 226 n.º 6, art. 237 and 239 n.º 1 and 3 beyond the deadlines, and the revoked
  numbers.
-/

namespace Law.Acts.DL_131_1995.P002

/-- A period of `n` days counted from `start`: an act on day `t` is on time. -/
def withinDays (start n t : Nat) : Bool := decide (t ≤ start + n)

/-! ## Casamento -/

/-- Special mentions an assento can carry. -/
inductive Mencao
  | naturezaUrgente
  | circunstanciasDaCelebracao
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 131/1995 [anexo] art. 182 n.º 2 (vigor 2007-09-29). The assento of an urgent marriage is drawn up within
two days of the homologation and its only special mention is the urgent nature of the marriage. -/
def assentoUrgenteConforme (diaHomologacao diaAssento : Nat) (mencoes : List Mencao) : Bool :=
  withinDays diaHomologacao 2 diaAssento && decide (mencoes = [Mencao.naturezaUrgente])

/-- Source: DL 131/1995 [anexo] art. 187-B n.º 1 (vigor 2007-09-29). The minister of worship sends the duplicate of the
assento within three days of the religious ceremony (the statute says "o ministro do culto que tiver oficiado o casamento
... no prazo de três dias" without naming the starting point; the celebration is taken). -/
def duplicadoEnviadoATempo (diaCelebracao diaEnvio : Nat) : Bool :=
  withinDays diaCelebracao 3 diaEnvio

/-- Source: DL 131/1995 [anexo] art. 187-C n.º 2 (vigor 2007-09-29). The conservador transcribes within one day of
receiving the duplicate and tells the minister of worship by the end of the day after the transcription. -/
def transcricaoReligiosaConforme (diaRececao diaTranscricao diaComunicacao : Nat) : Bool :=
  withinDays diaRececao 1 diaTranscricao && withinDays diaTranscricao 1 diaComunicacao

/-- Source: DL 131/1995 [anexo] art. 188 n.º 2 (vigor 2007-09-29). After registration, rights of third parties
compatible with the personal rights and duties of spouses and children are preserved, unless the registration was by
transcription made within seven days of the celebration. -/
def direitosTerceirosRessalvados (porTranscricao : Bool) (diasAposCelebracao : Nat) (compativeis : Bool) : Bool :=
  compativeis && !(porTranscricao && decide (diasAposCelebracao ≤ 7))

/-- Source: DL 131/1995 [anexo] art. 188 n.º 1 (vigor 2007-09-29). Once registered (even if the registration is later
lost) the civil effects of the marriage go back to the celebration; before registration they do not. -/
def efeitosCivisDesde (diaCelebracao : Nat) (registado : Bool) : Option Nat :=
  if registado then some diaCelebracao else none

/-- Source: DL 131/1995 [anexo] art. 191 (vigor 1900-01-01). Day from which a convention on the property regime (or its
change) produces effects against third parties: the registration day (n.º 1), or the celebration day for a catholic
marriage whose registration was made together with a transcription done within seven days (n.º 2). -/
def convencaoEfeitosTerceiros (diaCelebracao diaRegisto : Nat) (catolico simultaneo : Bool)
    (diaTranscricao : Nat) : Nat :=
  if catolico && simultaneo && decide (diaTranscricao ≤ diaCelebracao + 7) then diaCelebracao else diaRegisto

/-- Art. 188 n.º 2 and art. 191 n.º 2 use the same seven-day window. -/
theorem sete_dias_188_191 (cel t : Nat) (h : cel ≤ t) :
    direitosTerceirosRessalvados true (t - cel) true = false ↔
      convencaoEfeitosTerceiros cel (t + 1) true true t = cel := by
  simp only [direitosTerceirosRessalvados, convencaoEfeitosTerceiros]
  by_cases h7 : t ≤ cel + 7
  · have : t - cel ≤ 7 := by omega
    simp [h7, this]
  · have : ¬ t - cel ≤ 7 := by omega
    simp [h7, this]
    omega

/-! ## Óbito -/

/-- Moments from which the 48 hours of art. 192 n.º 2 run. -/
inductive InicioPrazoObito
  | falecimento
  | cadaverEncontrado
  | cadaverAutopsiado
  | dispensaAutopsia
  | recebidaGuiaEnterramento
  deriving DecidableEq, Repr

/-- Source: DL 131/1995 [anexo] art. 192 (vigor 2007-09-29). A death in Portuguese territory is declared orally, at any
conservatória, within 48 hours counted from the moment given by n.º 2 (the `inicio` hour). -/
def declaracaoObitoConforme (_motivo : InicioPrazoObito) (horaInicio horaDeclaracao : Nat)
    (verbal : Bool) : Bool :=
  verbal && decide (horaDeclaracao ≤ horaInicio + 48)

/-- Source: DL 131/1995 [anexo] art. 197 n.º 1 (vigor 2002-01-01). The registry official must refrain from drawing up
the assento and report to the judicial or police authorities when there are signs of violent death, suspicion of crime,
the doctor declares not to know the cause, or the death occurred more than a year before the declaration. -/
def abstemSeDeLavrar (indiciosMorteViolenta suspeitasCrime medicoIgnoraCausa : Bool)
    (dataObito dataDeclaracao : Law.Date) : Bool :=
  indiciosMorteViolenta || suspeitasCrime || medicoIgnoraCausa ||
    decide (Law.Date.mk (dataObito.y + 1) dataObito.m dataObito.d < dataDeclaracao)

/-- Source: DL 131/1995 [anexo] art. 202-B n.º 1 (vigor 2013-09-02). The court (after the final judgment declaring the
habilitation of heirs) or the notary (after the deed) tells a conservatória within five days. -/
def comunicacaoHabilitacaoATempo (diaTransitoOuEscritura diaComunicacao : Nat) : Bool :=
  withinDays diaTransitoOuEscritura 5 diaComunicacao

/-- Source: DL 131/1995 [anexo] art. 202-B n.º 2 (vigor 2013-09-02). The notary tells a conservatória that an inventory
has been started; the article fixes no deadline, so the duty is the event itself. -/
def notarioDeveComunicarInventario (inventarioInstaurado : Bool) : Bool := inventarioInstaurado

/-- Source: DL 131/1995 [anexo] art. 203 n.º 1, 2 and 3 (vigor 1900-01-01). The head of the health unit, prison or
equivalent (or of the establishment where the body was autopsied) communicates the death within 48 hours; a communication
accompanied by the medical certificate replaces the declaration of art. 192. -/
def comunicacaoObitoATempo (horaObito horaComunicacao : Nat) : Bool :=
  decide (horaComunicacao ≤ horaObito + 48)

/-- Source: DL 131/1995 [anexo] art. 203 n.º 3 (vigor 1900-01-01). The communication replaces the declaration of art. 192
only when it comes with the medical certificate. -/
def comunicacaoSubstituiDeclaracao (comCertificadoMedico : Bool) : Bool := comCertificadoMedico

/-- Source: DL 131/1995 [anexo] art. 208 n.º 1 and 2 (vigor 2015-08-17). Shipwreck with no recoverable or identifiable
bodies: the maritime authority sends the investigation file to the Ministério Público within 60 days of the shipwreck, and
the Ministério Público promotes the judicial justification of the deaths within 30 days of receiving it. -/
def naufragioConforme (diaNaufragio diaRemessa diaRececao diaPromocao : Nat) : Bool :=
  withinDays diaNaufragio 60 diaRemessa && withinDays diaRececao 30 diaPromocao

/-- If the file is received on the day it is sent and both comply, the justification is promoted at most 90 days after
the shipwreck. -/
theorem naufragio_limite_90 (n r p : Nat) (h : naufragioConforme n r r p = true) : p ≤ n + 90 := by
  simp [naufragioConforme, withinDays] at h
  omega

/-- Source: DL 131/1995 [anexo] art. 209 n.º 1 and 3 (vigor 2007-09-29). The medical certificate of fetal death is
presented and deposited when gestation lasted 22 weeks or more (subject to art. 209-A). -/
def certificadoMorteFetalExigido (semanas : Nat) (dispensado : Bool) : Bool :=
  decide (22 ≤ semanas) && !dispensado

/-- Source: DL 131/1995 [anexo] art. 209 n.º 3 (vigor 2007-09-29). The hearing of the applicant is recorded in an auto
that must contain the five elements a) to e); the husband's name is required only if the mother is married. -/
structure AutoDeposito where
  sexo : Bool
  duracaoProvavel : Bool
  nomeEResidenciaParturiente : Bool
  casada : Bool
  nomeMarido : Bool
  dataELocalParto : Bool
  cemiterio : Bool

/-- Source: DL 131/1995 [anexo] art. 209 n.º 3 (vigor 2007-09-29). The auto is complete when all of a) to e) are present. -/
def AutoDeposito.completo (a : AutoDeposito) : Bool :=
  a.sexo && a.duracaoProvavel && a.nomeEResidenciaParturiente && (!a.casada || a.nomeMarido) &&
    a.dataELocalParto && a.cemiterio

/-- Source: DL 131/1995 [anexo] art. 209-A (vigor 2002-04-25). The certificate is dispensed on a voluntary interruption
of pregnancy under art. 142 n.º 1 c) of the Código Penal, and on a spontaneous interruption up to 24 weeks. -/
def dispensaCertificadoMorteFetal (ivgArt142_1c espontanea : Bool) (semanas : Nat) : Bool :=
  ivgArt142_1c || (espontanea && decide (semanas ≤ 24))

/-- Whether the certificate is demanded, combining arts. 209 n.º 1 and 209-A. -/
def morteFetalExigeCertificado (ivg espontanea : Bool) (semanas : Nat) : Bool :=
  certificadoMorteFetalExigido semanas (dispensaCertificadoMorteFetal ivg espontanea semanas)

/-- A spontaneous interruption needs the certificate only after the 24th week. -/
theorem morteFetal_espontanea_so_apos_24 (s : Nat) :
    morteFetalExigeCertificado false true s = true ↔ 24 < s := by
  simp [morteFetalExigeCertificado, certificadoMorteFetalExigido, dispensaCertificadoMorteFetal]
  omega

/-- A voluntary interruption never needs the certificate. -/
theorem morteFetal_ivg_nunca (e : Bool) (s : Nat) : morteFetalExigeCertificado true e s = false := by
  simp [morteFetalExigeCertificado, certificadoMorteFetalExigido, dispensaCertificadoMorteFetal]

/-- Source: DL 131/1995 [anexo] art. 210-C n.º 1 (vigor 2008-12-31). Last day of the period to start the simplified
inheritance procedures: the end of the third month after the month of death. -/
def fimPrazoSucessao (morte : Law.Date) : Law.Date :=
  let idx := morte.y * 12 + (morte.m - 1) + 3
  ⟨idx / 12, idx % 12 + 1, Law.Date.daysInMonth (idx / 12) (idx % 12 + 1)⟩

/-- Source: DL 131/1995 [anexo] art. 210-C n.º 1 and 2 (vigor 2008-12-31). The procedure is late if started after the
period; then the registry service must inform the tax services so that they collect the coimas due. -/
def informarFinancasPorAtraso (morte inicio : Law.Date) : Bool :=
  decide (fimPrazoSucessao morte < inicio)

/-- The period of art. 210-C n.º 1 never ends before the death. -/
theorem prazo210C_depois_da_morte (d : Law.Date) (h : 1 ≤ d.m) (h2 : d.m ≤ 12) (h3 : d.d ≤ 31) :
    d ≤ fimPrazoSucessao d := by
  show d.key ≤ (fimPrazoSucessao d).key
  simp only [fimPrazoSucessao, Law.Date.key]
  have h4 : (Law.Date.daysInMonth ((d.y * 12 + (d.m - 1) + 3) / 12) ((d.y * 12 + (d.m - 1) + 3) % 12 + 1)) ≥ 28 := by
    unfold Law.Date.daysInMonth
    split <;> (try split) <;> omega
  omega

/-- Source: DL 131/1995 [anexo] art. 210-I n.º 1 (vigor 1900-01-01). Acts the official performs on request. -/
inductive PedidoComplementar
  | alterarMoradaFiscal
  | isencaoIMI
  | inscreverActualizarMatriz
  deriving DecidableEq, Repr

/-- Source: DL 131/1995 [anexo] art. 210-I n.º 1 and 3 (vigor 1900-01-01). The interested party need not attach the
architecture plans (telas finais) when asking for the inscription or update of urban buildings in the matrix. -/
def dispensaPlantas (pedidos : List PedidoComplementar) : Bool :=
  decide (PedidoComplementar.inscreverActualizarMatriz ∈ pedidos)

/-- Source: DL 131/1995 [anexo] art. 210-I n.º 6 (vigor 1900-01-01). The tax administration must contact the
interested party to present the plans in the general way when they are not deposited at the câmara, or were not made
available to it within 60 days (`diasDecorridos`, counted from the IRN's request, which the text does not state). -/
def administracaoFiscalContactaInteressado (depositadasNaCamara : Bool) (diasDecorridos : Nat) (disponibilizadas : Bool) : Bool :=
  !depositadasNaCamara || (!disponibilizadas && decide (60 < diasDecorridos))

/-- Source: DL 131/1995 [anexo] art. 220-E n.º 2 and 3 (vigor 2007-09-29). Searches of the database are logged and the
log is kept at least two years: the log entry may be deleted only from the same date two years later onwards. -/
def registoPesquisaPodeEliminar (dataPesquisa dataEliminacao : Law.Date) : Bool :=
  decide (Law.Date.mk (dataPesquisa.y + 2) dataPesquisa.m dataPesquisa.d ≤ dataEliminacao)

/-- Source: DL 131/1995 [anexo] art. 220-E n.º 2 (vigor 2007-09-29). Access (consultation, modification, deletion,
addition or communication of data) is allowed only to those legally entitled. -/
def acessoBaseDadosPermitido (legalmenteHabilitado : Bool) : Bool := legalmenteHabilitado

/-! ## Justificação judicial -/

/-- Source: DL 131/1995 [anexo] art. 226 n.º 1 (vigor 2007-09-29). Each party may offer up to five witnesses. -/
def testemunhasAdmitidas (n : Nat) : Bool := decide (n ≤ 5)

/-- Source: DL 131/1995 [anexo] art. 226 n.º 3 (vigor 2007-09-29). Only one postponement of the hearing for lack of
witnesses is admitted. -/
def adiamentoPorFaltaAdmitido (adiamentosJaConcedidos : Nat) : Bool := decide (adiamentosJaConcedidos = 0)

/-- Source: DL 131/1995 [anexo] art. 226 n.º 4 (vigor 2007-09-29). A witness living outside the area of the
conservatória is heard through an ofício precatório, unless the party undertakes to present them. -/
def ouvidaPorPrecatoria (residenteForaDaArea parteObrigaSeApresentar : Bool) : Bool :=
  residenteForaDaArea && !parteObrigaSeApresentar

/-- Source: DL 131/1995 [anexo] art. 226 n.º 5 (vigor 2007-09-29). The precatória is carried out and returned within
10 days of its receipt. -/
def precatoriaDevolvidaATempo (diaRececao diaDevolucao : Nat) : Bool := withinDays diaRececao 10 diaDevolucao

/-- Initiators of the justification process (art. 234 n.º 1). -/
inductive Iniciador
  | conservador
  | interessado
  | ministerioPublico
  deriving DecidableEq, Repr

/-- Source: DL 131/1995 [anexo] art. 234 n.º 1 (vigor 1900-01-01). The process starts by auto de notícia of the
conservador or by request of the interested party or of the Ministério Público, addressed to the judge. -/
def iniciacaoValida (i : Iniciador) (porAuto porRequerimento : Bool) (dirigidoAoJuiz : Bool) : Bool :=
  dirigidoAoJuiz && match i with
    | .conservador => porAuto
    | .interessado | .ministerioPublico => porRequerimento

/-- Source: DL 131/1995 [anexo] art. 234 n.º 4 (vigor 1900-01-01). The secretary submits the process to the conservador
within 48 hours. -/
def conclusoAoConservadorATempo (horaRececao horaConclusao : Nat) : Bool :=
  decide (horaConclusao ≤ horaRececao + 48)

/-- Source: DL 131/1995 [anexo] art. 235 n.º 1 a) (vigor 2002-01-01). Those to whom the registration refers, or their
heirs, if not the applicants, are cited and have 8 days (from the citation) to oppose. -/
def oposicaoCitadoATempo (diaCitacao diaOposicao : Nat) : Bool := withinDays diaCitacao 8 diaOposicao

/-- Source: DL 131/1995 [anexo] art. 235 n.º 1 b) (vigor 2002-01-01). Uncertain interested parties may oppose within 15
days from the posting of the edital. -/
def oposicaoEditalATempo (diaAfixacao diaOposicao : Nat) : Bool := withinDays diaAfixacao 15 diaOposicao

/-- Source: DL 131/1995 [anexo] art. 235 n.º 2 (vigor 2002-01-01). The edital stays posted for 15 days: last day. -/
def fimAfixacaoEdital (diaAfixacao : Nat) : Nat := diaAfixacao + 15

/-- Source: DL 131/1995 [anexo] art. 235 n.º 3 (vigor 2002-01-01). With citation by edital, the applicants arrange
publication of the announcements unless they are considered dispensable. -/
def requerentesProvidenciamAnuncios (citacaoEdital anunciosDispensaveis : Bool) : Bool :=
  citacaoEdital && !anunciosDispensaveis

/-- The edital is posted exactly as long as the interested parties have to oppose. -/
theorem edital_afixacao_igual_oposicao (a t : Nat) :
    oposicaoEditalATempo a t = true ↔ t ≤ fimAfixacaoEdital a := by
  simp [oposicaoEditalATempo, withinDays, fimAfixacaoEdital]

/-- Source: DL 131/1995 [anexo] art. 237 (vigor 1900-01-01). Within five days of the end of the instruction the
conservador records information on the admissibility of the claim and sends the file to court; if the process is to make
a registration, the information states the form and exact terms of the registration. -/
def informacaoFinalConforme (diaFimInstrucao diaInformacao : Nat) (paraRegisto indicaFormaETermos : Bool) : Bool :=
  withinDays diaFimInstrucao 5 diaInformacao && (!paraRegisto || indicaFormaETermos)

/-- Source: DL 131/1995 [anexo] art. 239 n.º 2 (vigor 2002-01-01). The judge gives sentence within 10 days of the
conclusion. -/
def sentencaJustificacaoATempo (diaConclusao diaSentenca : Nat) : Bool := withinDays diaConclusao 10 diaSentenca

/-- Source: DL 131/1995 [anexo] art. 246 n.º 1 and 2 (vigor 1900-01-01). A declarant who cannot immediately present the
proof has five days to do so (`diaProva`, none if never presented), on pain of the declaration having no effect; if the
declared impediment is dirimente the conservador must check the truth of the declaration. -/
def declaracaoImpedimentoSemEfeito (provaImediata : Bool) (diaDeclaracao : Nat) (diaProva : Option Nat) : Bool :=
  !provaImediata && match diaProva with
    | none => true
    | some d => !withinDays diaDeclaracao 5 d

/-- Source: DL 131/1995 [anexo] art. 246 n.º 2 (vigor 1900-01-01). The conservador must verify the declaration when the
impediment is dirimente. -/
def conservadorAveriguaDeclaracao (dirimente : Bool) : Bool := dirimente

/-- Source: DL 131/1995 [anexo] art. 247 n.º 1 and 2 (vigor 2007-09-29). The nubentes are cited within five days of the
declaration and have 20 days from the citation to contest the impediment, on pain of being taken as having confessed. -/
def citacaoNubentesConforme (diaDeclaracao diaCitacao : Nat) : Bool := withinDays diaDeclaracao 5 diaCitacao

/-- Source: DL 131/1995 [anexo] art. 247 n.º 1 (vigor 2007-09-29). The impediment is taken as confessed when the nubente
did not contest within 20 days of the citation. -/
def impedimentoConfessado (diaCitacao : Nat) (diaImpugnacao : Option Nat) : Bool :=
  match diaImpugnacao with
  | none => true
  | some d => !withinDays diaCitacao 20 d

/-- With a compliant citation, a timely contest comes at most 25 days after the declaration. -/
theorem impugnacao_limite_25 (dec cit imp : Nat) (h1 : citacaoNubentesConforme dec cit = true)
    (h2 : impedimentoConfessado cit (some imp) = false) : imp ≤ dec + 25 := by
  simp [citacaoNubentesConforme, withinDays, impedimentoConfessado] at h1 h2
  omega

/-- Source: DL 131/1995 [anexo] art. 249 (vigor 1900-01-01). If the impediment is contested the process goes to the
judge within two days. -/
def remessaAoJuizATempo (diaImpugnacao diaRemessa : Nat) : Bool := withinDays diaImpugnacao 2 diaRemessa

/-- Source: DL 131/1995 [anexo] art. 250 n.º 1 and 2 (vigor 1900-01-01). The judge decides within two days of the
conclusion of the process (also after the file returns from the conservatória). -/
def decisaoImpedimentoATempo (diaConclusao diaSentenca : Nat) : Bool := withinDays diaConclusao 2 diaSentenca

/-- Source: DL 131/1995 [anexo] art. 250 n.º 3 (vigor 1900-01-01). Written arguments may be presented until the
process is concluded to the judge for judgment. -/
def alegacoesAdmitidas (diaAlegacoes diaConclusaoParaJulgamento : Nat) : Bool :=
  decide (diaAlegacoes ≤ diaConclusaoParaJulgamento)

end Law.Acts.DL_131_1995.P002
