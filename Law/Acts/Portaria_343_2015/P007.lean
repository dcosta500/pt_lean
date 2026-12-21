import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 343/2015 — paediatric units and teams of the RNCCI: rights, operation, referral, admission,
# continuity of care and accession procedure

## Articles formalized
Portaria 343/2015 [decreto] arts. 4 (rights of the child: g), h), j)), 5 (inpatient units: case manager, assessment
within 48 hours), 6 (outpatient unit: daytime, every business day, at least 8 hours), 9 (internal regulation: contents,
ECR opinion in 30 business days), 19 (referral situations, criteria per typology, non-admission criteria), 20
(signalling and referral; referral 48 to 72 hours before discharge), 21 (admission: 48-hour deadline, consent, term,
contract), 22 (reassessment periods; reservation of place of 8 days, up to 12), 23 (extension proposal 5 days before
the maximum period; priority on readmission), 25 (ECR opinion on accession in 10 business days), 26 (documents within
30 business days; final opinion in 30 business days; contents), 27 (joint decision; 15 business days).

## Modelling choices and readings
* Hours are natural numbers on a single clock; days are `Date.toDays` numbers. "Dias úteis" are counted with
  `Law.Prazos.addC C.biz` (Mon–Fri, not a holiday of the calendar `C`, start day excluded); every theorem holds for
  every calendar.
* Facts the statute leaves to judgment ("adequados", "sempre que possível", "não reúna condições", "situações
  excecionais devidamente comprovadas") are `Bool` inputs.
* Art. 4 h): "com idade até aos 18 anos" is encoded in two readings (under 18 / up to and including 18), age in
  completed years; `art4h_leituras` gives the only age where they differ.
* Art. 19 n.º 2: the facts "pode ter cuidados ambulatórios" (a) and "requeira cuidados ... em regime de ambulatório"
  (b) are encoded as one fact `aptoAmbulatorio`, and "não reúna condições para ser cuidada no domicílio" (b) as the
  negation of the fact in c). With that reading the three typologies are pairwise exclusive (`tipologias_exclusivas`).
  "Período previsível até 90 dias" is read as at most 90 days.
* Art. 19 n.º 2 a) xiii): only the pricing pointer (adult ULDM prices) is tagged; the prices are in another act and are
  not encoded.
* Art. 21 n.º 3: the 48 hours are counted from the ECR determination of n.º 2 (the text does not name the start).
* Art. 22 n.º 1: "quinzenal" is read as every 15 days and "mensalmente" as every calendar month (`addMonths`).
* Art. 22 n.ºs 2–3: the reservation covers 8 days (12 when extended) of hospital stay, i.e. `24 · days` hours.

## Findings
* Art. 23 n.º 7 (depends on the reading): there is priority on readmission when the hospital stay is
  «superior ao determinado no n.os 3 do artigo anterior». Art. 22 n.º 3 fixes the extended maximum
  («até ao máximo de doze dias»); the ordinary reservation is the «oito dias» of n.º 2.
  - If the reference is to the 12 days alone (`prioridadeReadmissaoLiteral`), a child whose place
    was reserved only for the ordinary 8 days and who stays in hospital more than 8 and at most 12
    days loses the place and gets no priority (`art23_7_lacuna`).
  - If it is to the reservation actually granted, 8 days or up to 12
    (`prioridadeReadmissaoReserva`), every lost place carries priority and the defect disappears
    (`art23_7_sem_lacuna_leitura_reserva`).

## Notes (not findings)
* Art. 19 n.º 2 a) (`sem_tipologia`): a child who cannot be cared for at home or as an outpatient but whose
  foreseeable stay exceeds 90 days fits none of the criteria. N.º 2 only says the criteria are to be "atendidos", and
  art. 23 allows extension beyond the maximum, so this is recorded as a note.
* Art. 19 n.º 1 a) ("na sequência de episódios de doença aguda") and n.º 3 a) ("doença em fase aguda") do not conflict:
  the first is after the episode, the second during it.
* Art. 23 n.º 7: the DB text reads "n.os 3" (plural with a single number).
* Art. 22 n.º 2 says the reserved days count for the occupancy rate; art. 26 n.º 3 e) mentions interruption of periods
  on requests for elements, which no article of this batch regulates. Neither is encoded.

## Left out
The remaining rights of art. 4 (principles without a decidable condition), the aims in arts. 5 n.ºs 1–2 a), c)–h) and
6 n.ºs 1–2, 3 a)–g), the permission in art. 6 n.º 4, the information lists of arts. 20 n.º 6 and 25 n.º 3, 26 n.º 1
a)–l) (encoded as a count of documents), the proximity and preference factors of arts. 20 n.º 7 and 23 n.ºs 5–6, and
the duties of preparation of discharge (art. 23 n.º 8).
-/

namespace Law.Acts.Portaria_343_2015.P007

open Law.Prazos (Cal addC addC_add addC_mono_s addMonths)

/-! ## Art. 4 — rights of the child -/

/-- Source: Portaria 343/2015 [decreto] art. 4 h) (vigor 1900-01-01). Right of an interned child to permanent
accompaniment by father and mother (or substitute); reading A: "até aos 18 anos" = under 18 completed years. -/
def acompanhamentoPermanenteA (internada : Bool) (idade : Nat) : Bool := internada && decide (idade < 18)

/-- Source: Portaria 343/2015 [decreto] art. 4 h) (vigor 1900-01-01). Reading B: "até aos 18 anos" includes the
year of age 18. -/
def acompanhamentoPermanenteB (internada : Bool) (idade : Nat) : Bool := internada && decide (idade ≤ 18)

/-- The two readings of art. 4 h) differ only for an interned child aged 18. -/
theorem art4h_leituras (i : Bool) (a : Nat) :
    acompanhamentoPermanenteA i a ≠ acompanhamentoPermanenteB i a ↔ (i = true ∧ a = 18) := by
  cases i <;> simp [acompanhamentoPermanenteA, acompanhamentoPermanenteB] <;> omega

/-- Source: Portaria 343/2015 [decreto] art. 4 g) (vigor 1900-01-01). Participation of relatives or informal
carers in supporting the child: "sempre que possível" and only if it contributes to the child's well-being. -/
def participacaoFamiliares (possivel contribuiBemEstar : Bool) : Bool := possivel && contribuiBemEstar

/-- Source: Portaria 343/2015 [decreto] art. 4 j) (vigor 1900-01-01). Religious and spiritual assistance is due on
request of the child when capable of making it, or on request of relatives or informal carers. -/
def assistenciaReligiosa (pedidoCrianca criancaCapaz pedidoFamiliares : Bool) : Bool :=
  (pedidoCrianca && criancaCapaz) || pedidoFamiliares

/-! ## Art. 5 — inpatient units -/

/-- Operation of a paediatric inpatient unit as tested by art. 5 n.ºs 2 b) and 3. Hours on one clock. -/
structure Internamento where
  /-- A professional designated "Gestor de Caso" (n.º 2 b). -/
  gestorDeCaso : Bool
  admissaoH : Nat
  /-- Hour of the multidisciplinary needs assessment, if done. -/
  avaliacaoH : Option Nat
  planoIndividual : Bool

/-- Source: Portaria 343/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Multidisciplinary assessment "nas 48 horas
após a admissão". -/
def avaliacaoTempestiva (admissaoH avaliacaoH : Nat) : Bool :=
  decide (admissaoH ≤ avaliacaoH ∧ avaliacaoH ≤ admissaoH + 48)

/-- Source: Portaria 343/2015 [decreto] art. 5 n.ºs 2 b) and 3 (vigor 1900-01-01). A case manager, a timely
assessment and an individual intervention plan. -/
def internamentoConforme (u : Internamento) : Bool :=
  u.gestorDeCaso && u.planoIndividual &&
    match u.avaliacaoH with
    | some h => avaliacaoTempestiva u.admissaoH h
    | none => false

/-! ## Art. 6 — outpatient unit -/

/-- One calendar day of an outpatient unit. -/
structure DiaAmbulatorio where
  diaUtil : Bool
  /-- Hours of daytime operation that day. -/
  horasDiurnas : Nat

/-- Source: Portaria 343/2015 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Daytime regime, every business day, for
"um período não inferior a oito horas diárias". -/
def ambulatorioConforme (regimeDiurno : Bool) (dias : List DiaAmbulatorio) : Bool :=
  regimeDiurno && dias.all (fun d => !d.diaUtil || decide (8 ≤ d.horasDiurnas))

/-! ## Art. 9 — internal regulation -/

/-- The elements art. 9 n.º 1 a)–i) requires in the internal regulation. -/
structure Regulamento where
  direcaoEMapaPessoal : Bool
  direitosDeveres : Bool
  servicosCuidados : Bool
  condicoesPagamento : Bool
  depositoBens : Bool
  admissaoMobilidadeAltaReserva : Bool
  horarios : Bool
  reclamacoes : Bool
  demaisRegras : Bool

/-- Source: Portaria 343/2015 [decreto] art. 9 n.º 1 a)–i) (vigor 1900-01-01). The regulation contains every listed
element. -/
def regulamentoCompleto (r : Regulamento) : Bool :=
  r.direcaoEMapaPessoal && r.direitosDeveres && r.servicosCuidados && r.condicoesPagamento && r.depositoBens &&
    r.admissaoMobilidadeAltaReserva && r.horarios && r.reclamacoes && r.demaisRegras

/-- Source: Portaria 343/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The ECR gives a reasoned opinion "no prazo
máximo de 30 dias úteis contados da data da receção". Returns the last day. -/
def regulamentoPrazoParecer (C : Cal) (rececao : Nat) : Nat := addC C.biz rececao 30

/-! ## Art. 19 — referral -/

/-- Situations of art. 19 n.º 1 a)–d). -/
structure Situacao where
  dependenciaAVD : Bool
  doencaCronica : Bool
  doencaGraveIncuravel : Bool
  continuidadeTratamentos : Bool

/-- Source: Portaria 343/2015 [decreto] art. 19 n.º 1 (vigor 1900-01-01). A child may be referred when in one of
the situations a)–d). -/
def referenciavel (s : Situacao) : Bool :=
  s.dependenciaAVD || s.doencaCronica || s.doencaGraveIncuravel || s.continuidadeTratamentos

/-- Needs listed in art. 19 n.º 2 a) i)–xiii). -/
inductive NecessidadeUCIP
  | cuidadosMedicosDiarios | enfermagemPermanente | reabilitacaoIntensiva | alimentacaoComplexa | ulceras
  | estomas | suporteRespiratorio | terapeuticaComplexa | sindromesRecuperaveis | riscoDescompensacao
  | reabilitacaoFuncional | sindromeImobilizacao | descansoCuidador
  deriving DecidableEq, Repr

inductive Tipologia | ucip1 | ambulatorio | domiciliaria
  deriving DecidableEq, Repr

/-- Facts tested by art. 19 n.º 2. -/
structure Criterios where
  /-- The child can be cared for as an outpatient (a: "podendo ter cuidados ambulatórios"; b). -/
  aptoAmbulatorio : Bool
  /-- The child has the conditions to be cared for at home (a, b, c). -/
  condicoesDomicilio : Bool
  dependente : Bool
  periodoPrevisivelDias : Nat
  necessidades : List NecessidadeUCIP

/-- Source: Portaria 343/2015 [decreto] art. 19 n.º 2 a)–c) (vigor 1900-01-01). Typology indicated by the
referral criteria: UCIP nível 1 (no outpatient or home care, foreseeable period up to 90 days, a need in i)–xiii)),
outpatient unit (outpatient care, no conditions at home), home team (dependent, conditions at home). -/
def criterioTipologia (c : Criterios) : Tipologia → Bool
  | .ucip1 => !c.aptoAmbulatorio && !c.condicoesDomicilio && decide (c.periodoPrevisivelDias ≤ 90) &&
      !c.necessidades.isEmpty
  | .ambulatorio => c.aptoAmbulatorio && !c.condicoesDomicilio
  | .domiciliaria => c.dependente && c.condicoesDomicilio

/-- Source: Portaria 343/2015 [decreto] art. 19 n.º 2 a) xiii) (vigor 1900-01-01). When the reason is the carer's
rest, the prices are those of the adult ULDM typology, not the paediatric ones. -/
def precoDescansoCuidadorULDMAdultos (c : Criterios) : Bool := c.necessidades.contains .descansoCuidador

/-- Non-admission criteria of art. 19 n.º 3 a)–d). -/
structure Exclusao where
  faseAguda : Bool
  soApoioSocial : Bool
  estudoDiagnostico : Bool
  antibioticoHospitalar : Bool

/-- Source: Portaria 343/2015 [decreto] art. 19 n.ºs 1–3 (vigor 1900-01-01). Admissible in a typology: a referral
situation, the typology criterion, and none of the non-admission criteria. -/
def admissivel (s : Situacao) (c : Criterios) (e : Exclusao) (t : Tipologia) : Bool :=
  referenciavel s && criterioTipologia c t &&
    !(e.faseAguda || e.soApoioSocial || e.estudoDiagnostico || e.antibioticoHospitalar)

/-- Under the encoded reading, at most one typology fits. -/
theorem tipologias_exclusivas (c : Criterios) (t t' : Tipologia)
    (h : criterioTipologia c t = true) (h' : criterioTipologia c t' = true) : t = t' := by
  cases t <;> cases t' <;> simp_all [criterioTipologia]

/-- Note: a child who cannot be cared for as an outpatient or at home, with a foreseeable stay above 90 days, fits
no typology of art. 19 n.º 2. -/
theorem sem_tipologia (c : Criterios) (ha : c.aptoAmbulatorio = false) (hd : c.condicoesDomicilio = false)
    (hp : 90 < c.periodoPrevisivelDias) (t : Tipologia) : criterioTipologia c t = false := by
  cases t <;> simp [criterioTipologia, ha, hd] <;> omega

/-! ## Art. 20 — signalling and referral -/

/-- Source: Portaria 343/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Signalling to the EGA "preferencialmente
nas 48 horas após o internamento": this is the preferred timing, not a condition of validity. -/
def sinalizacaoNoPrazoPreferencial (internamentoH sinalizacaoH : Nat) : Bool :=
  decide (internamentoH ≤ sinalizacaoH ∧ sinalizacaoH ≤ internamentoH + 48)

inductive Referenciador | ega | equipaCSP
  deriving DecidableEq, Repr

/-- A referral as tested by art. 20 n.º 3. -/
structure Referenciacao where
  por : Option Referenciador
  avaliacaoMedica : Bool
  avaliacaoEnfermagem : Bool
  avaliacaoSocial : Bool
  /-- Validated by the ECL of the child's area of residence. -/
  validadaECLResidencia : Bool

/-- Source: Portaria 343/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Referral after medical, nursing and
social assessment by the hospital EGA or the primary-care team, validated by the ECL of the residence area. -/
def referenciacaoRegular (r : Referenciacao) : Bool :=
  r.por.isSome && r.avaliacaoMedica && r.avaliacaoEnfermagem && r.avaliacaoSocial && r.validadaECLResidencia

/-- Source: Portaria 343/2015 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Referral of an inpatient by the EGA to
the ECL "48 a 72 horas antes da data prevista para a alta hospitalar". -/
def referenciacaoTempestiva (referenciaH altaPrevistaH : Nat) : Bool :=
  decide (referenciaH + 48 ≤ altaPrevistaH ∧ altaPrevistaH ≤ referenciaH + 72)

/-! ## Art. 21 — admission -/

/-- Facts tested by art. 21 for the admission of a child. -/
structure Admissao where
  tipologia : Tipologia
  propostaReferenciacao : Bool
  determinacaoECR : Bool
  consentimentoInformado : Bool
  termoAceitacaoComparticipacao : Bool
  conhecimentoContrato : Bool
  contratoCelebrado : Bool

/-- Source: Portaria 343/2015 [decreto] art. 21 n.ºs 1, 2, 4, 5, 6 (vigor 1900-01-01). Referral proposal, ECR
determination and informed consent in every case; in inpatient (UCIP) and outpatient units also the signed term of
acceptance, acknowledgment of the contract and the services contract itself. -/
def admissaoRegular (a : Admissao) : Bool :=
  a.propostaReferenciacao && a.determinacaoECR && a.consentimentoInformado &&
    (a.tipologia == .domiciliaria ||
      (a.termoAceitacaoComparticipacao && a.conhecimentoContrato && a.contratoCelebrado))

inductive ResultadoAdmissao | efetivada | reavaliacaoSolicitada | incumprimento
  deriving DecidableEq, Repr

/-- Source: Portaria 343/2015 [decreto] art. 21 n.º 3 (vigor 1900-01-01). The unit or team must effect the admission
within 48 hours (counted from the ECR determination) or ask for reassessment. -/
def resultadoAdmissao (determinacaoH : Nat) (admissaoH : Option Nat) (pediuReavaliacao : Bool) :
    ResultadoAdmissao :=
  match admissaoH with
  | some h => if determinacaoH ≤ h ∧ h ≤ determinacaoH + 48 then .efetivada
      else if pediuReavaliacao then .reavaliacaoSolicitada else .incumprimento
  | none => if pediuReavaliacao then .reavaliacaoSolicitada else .incumprimento

/-! ## Art. 22 — continuity of care and reservation of place -/

/-- Source: Portaria 343/2015 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Next reassessment: every 15 days in the
inpatient unit, every month in the outpatient unit and home teams (interim assessments are always allowed). -/
def proximaReavaliacao (t : Tipologia) (ultima : Date) : Date :=
  match t with
  | .ucip1 => ultima.addDays 15
  | .ambulatorio | .domiciliaria => addMonths ultima 1

/-- Source: Portaria 343/2015 [decreto] art. 22 n.ºs 2–3 (vigor 1900-01-01). Days of reservation: 8, extended "até
ao máximo de doze dias" in clinically justified exceptional cases with ECL authorisation. -/
def reservaMaxDias (excecional autorizacaoECL : Bool) : Nat :=
  if excecional && autorizacaoECL then 12 else 8

/-- Source: Portaria 343/2015 [decreto] art. 22 n.ºs 2–3 (vigor 1900-01-01). A reservation of `dias` days may be
made when the child needs hospital care for more than 24 hours. -/
def reservaPermitida (hospitalH dias : Nat) (excecional autorizacaoECL : Bool) : Bool :=
  decide (24 < hospitalH ∧ dias ≤ reservaMaxDias excecional autorizacaoECL)

/-- The hospital stay outlasts the reservation, so the place is lost. -/
def lugarPerdido (hospitalH : Nat) (excecional autorizacaoECL : Bool) : Bool :=
  decide (24 * reservaMaxDias excecional autorizacaoECL < hospitalH)

/-! ## Art. 23 — extension, mobility and discharge -/

/-- Source: Portaria 343/2015 [decreto] art. 19 n.º 2 a) and art. 23 n.ºs 1–2 (vigor 1900-01-01). The unit's
reasoned extension proposal is due "até 5 dias antes" the end of the maximum period (90 days for UCIP nível 1). -/
def maxInternamentoUCIPDias : Nat := 90

/-- Source: Portaria 343/2015 [decreto] art. 23 n.ºs 2–3 (vigor 1900-01-01). Extension proposal on time: at least 5
days before the end of the maximum period; the continuation needs the ECR's prior authorisation. -/
def propostaProrrogacaoTempestiva (inicio maxDias proposta : Nat) : Bool :=
  decide (proposta + 5 ≤ inicio + maxDias)

def prorrogacaoAdmitida (inicio maxDias proposta : Nat) (autorizacaoECR : Bool) : Bool :=
  propostaProrrogacaoTempestiva inicio maxDias proposta && autorizacaoECR

/-- Source: Portaria 343/2015 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Priority on readmission, literal reading:
hospital stay longer than the period of art. 22 n.º 3 (the 12-day maximum). -/
def prioridadeReadmissaoLiteral (hospitalH : Nat) : Bool := decide (24 * 12 < hospitalH)

/-- Source: Portaria 343/2015 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Alternative reading: hospital stay longer
than the reservation actually available (8 days, or 12 if extended). -/
def prioridadeReadmissaoReserva (hospitalH : Nat) (excecional autorizacaoECL : Bool) : Bool :=
  lugarPerdido hospitalH excecional autorizacaoECL

/-- Finding (depends on the reading): if the reference is to the 12 days alone, a stay of more than
8 and at most 12 days without an extended reservation loses the place and gives no priority on
readmission. Under `prioridadeReadmissaoReserva` it does (`art23_7_sem_lacuna_leitura_reserva`). -/
theorem art23_7_lacuna (h : Nat) (h1 : 24 * 8 < h) (h2 : h ≤ 24 * 12) (exc aut : Bool)
    (hx : (exc && aut) = false) :
    lugarPerdido h exc aut = true ∧ prioridadeReadmissaoLiteral h = false := by
  simp [lugarPerdido, prioridadeReadmissaoLiteral, reservaMaxDias, hx]; omega

/-- Under the reading by the reservation actually available, every lost place carries priority, and with an
extended reservation both readings coincide. -/
theorem art23_7_sem_lacuna_leitura_reserva (h : Nat) (exc aut : Bool) :
    (lugarPerdido h exc aut = true → prioridadeReadmissaoReserva h exc aut = true) ∧
    ((exc && aut) = true → prioridadeReadmissaoReserva h exc aut = prioridadeReadmissaoLiteral h) := by
  refine ⟨fun hl => hl, fun hx => ?_⟩
  simp [prioridadeReadmissaoReserva, lugarPerdido, prioridadeReadmissaoLiteral, reservaMaxDias, hx]

/-! ## Arts. 25–27 — accession to the RNCCI -/

/-- Source: Portaria 343/2015 [decreto] art. 25 n.º 1 (vigor 1900-01-01). The ECR opinion on the request for
accession is due "no prazo máximo de dez dias úteis contados da receção do pedido". -/
def adesaoPrazoParecer (C : Cal) (rececao : Nat) : Nat := addC C.biz rececao 10

/-- Source: Portaria 343/2015 [decreto] art. 25 n.ºs 1–2 (vigor 1900-01-01). The opinion is regular when given on
time and with the participation of the ARS and ISS services (mandatory). Coverage, adequacy and budget (a–c) are
factors to weigh and stay inputs to the opinion itself. -/
def parecerAdesaoRegular (C : Cal) (rececao emissao : Nat) (participaARS participaISS : Bool) : Bool :=
  decide (emissao ≤ adesaoPrazoParecer C rececao) && participaARS && participaISS

/-- Source: Portaria 343/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). After the final technical visit, the
promoter presents the documents a)–l) "no prazo de trinta dias úteis, a contar da respetiva notificação". -/
def documentosPrazo (C : Cal) (notificacao : Nat) : Nat := addC C.biz notificacao 30

/-- Source: Portaria 343/2015 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Final opinion "no prazo de trinta dias
úteis, a contar da data da receção dos respetivos documentos". -/
def parecerFinalPrazo (C : Cal) (rececaoDocs : Nat) : Nat := addC C.biz rececaoDocs 30

/-- Source: Portaria 343/2015 [decreto] art. 26 n.º 3 a)–i) and n.º 4 (vigor 1900-01-01). The final opinion contains
the nine listed elements, with ARS and ISS participation. -/
def parecerFinalCompleto (elementos : Fin 9 → Bool) (participaARS participaISS : Bool) : Bool :=
  (List.finRange 9).all elementos && participaARS && participaISS

/-- Source: Portaria 343/2015 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The decision belongs to the Conselho
Diretivo of the competent ARS and to that of the ISS, I. P.: both must decide. -/
def decisaoAdesao (decisaoARS decisaoISS : Bool) : Bool := decisaoARS && decisaoISS

/-- Source: Portaria 343/2015 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Decision within 15 business days from the
emission of the final opinion of art. 26 n.º 2. -/
def decisaoPrazo (C : Cal) (emissaoParecerFinal : Nat) : Nat := addC C.biz emissaoParecerFinal 15

/-- When every party keeps its period (documents within 30 business days of notification, final opinion within 30
business days of their receipt), the decision is due at most 75 business days after the notification of art. 26
n.º 1, for every calendar. -/
theorem adesao_prazo_total (C : Cal) (notif rececaoDocs emissao : Nat)
    (hd : rececaoDocs ≤ documentosPrazo C notif) (hp : emissao ≤ parecerFinalPrazo C rececaoDocs) :
    decisaoPrazo C emissao ≤ addC C.biz notif 75 := by
  unfold decisaoPrazo documentosPrazo parecerFinalPrazo at *
  have h1 := addC_mono_s C.biz hp 15
  have h2 := addC_mono_s C.biz hd 45
  have e1 : addC C.biz rececaoDocs 45 = addC C.biz (addC C.biz rececaoDocs 30) 15 := addC_add _ _ 30 15
  have e2 : addC C.biz notif 75 = addC C.biz (addC C.biz notif 30) 45 := addC_add _ _ 30 45
  omega

end Law.Acts.Portaria_343_2015.P007
