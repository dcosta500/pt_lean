import Law.Common

/-!
# DL 267/1980 (eleições para a Assembleia Legislativa Regional dos Açores), batch 001

## Articles formalized
art. 1 (capacidade eleitoral activa), 10 (imunidades dos candidatos), 23 (decisão sobre denominações, siglas e
símbolos), 27, 28, 29 (verificação, irregularidades, rejeição), 33, 35, 36 (recurso para o Tribunal Constitucional),
37 (publicação das listas), 38, 40 (substituição e desistência), 42, 44, 45, 45-A, 48, 49 (assembleias e mesas de voto),
52 (imunidades dos delegados), 53, 54 (cadernos e materiais), 55 (campanha), 61 (liberdade de reunião), 64 (tempos de
emissão).

## Modelling choices and readings
* Time limits are plain naturals supplied by the caller: `dias` / `horas` elapsed since the triggering event, or
  `diasAntes` = number of days before election day. No calendar, no business-day rule is applied (the text says
  "horas" and "dias" without qualification). Times of day are minutes after midnight.
* "maiores de 18 anos" (art. 1) is read as "18 years completed or more" (idade >= 18).
* "até X dias antes" is read as inclusive: diasAntes >= X. "No prazo de N horas" is read as elapsed <= N.
* Art. 23 n.º 4: the 48 hours run from the lodging of the appeal (the text gives no starting point).
* Art. 29 n.º 3: the shortfall in the number of candidates is the shortfall of the list as presented, separate from
  the ineligible candidates replaced under n.º 2.
* Art. 36 n.º 2: one acórdão per círculo that has at least one appeal.
* Art. 45 n.º 4: "força maior ou justa causa" are `Bool` inputs. The causes of n.º 5 only dispense if invoked in time
  (n.º 6); a cause invoked late does not dispense unless it also counts as justa causa.
* Art. 38 n.º 1 b): "que determine impossibilidade física ou psíquica" qualifies only "doença"
  and is a `Bool` input; death always allows the substitution.
* Art. 45-A n.º 3 "sensivelmente superior a 500" is a `Bool` input (judgment), not a numeric threshold.
  So is the limit on each resulting desk ("não ultrapasse sensivelmente esse número").
* Art. 48 n.os 2 and 5: the text gives no starting point for the two periods of 24 hours. They are
  counted from the proposal and from the lodging of the complaint.
* Art. 64: times are shared as exact fractions (numerator, denominator); the statute prescribes no rounding.
* Cross-references to articles outside the batch (art. 15, 30 n.º 5, 47 n.º 3, DL 406/74) are inputs or left out.

## Findings
None.

## Observed, not counted as findings (wrong cross-references in the DB's consolidated text)
The republication annexed to Lei Orgânica n.º 3/2026 (art. 4: "com a redação introduzida pela
presente lei e as necessárias correções materiais"; in force 2026-09-11) is the same electoral law
and cites the right article in each case. The errors exist only in the consolidated text, which this
module follows.
* `art52_n2_remissao_diverge`: art. 52 n.º 2 has "o direito consignado no n.º 5 do artigo 48.º", the
  24-hour decision on a complaint. Target: art. 49 n.º 5 (dispensa from work). Republication: "n.º 5
  do artigo 49.º".
* Art. 33 n.º 2 has "afixação das listas a que se refere o n.º 5 do artigo 30.º"; art. 30 has a
  single unnumbered paragraph. Target and republication: art. 31 n.º 5.
* Art. 35 n.º 4 has "nos termos do artigo 30.º" for the challenge to an admission; art. 30 is the
  posting of the decisions. Target and republication: art. 31 (reclamações).
* Art. 45 n.º 3 has "salvo nos casos previstos no n.º 3 do artigo 47.º", the credential of the
  delegados. Target and republication: art. 48 n.º 3 (too few qualified citizens).

## Republication differs from the consolidated text (art. 45 n.º 6)
The republication adds "sempre que o eleitor o possa fazer" to the rule that a cause is invoked
"até três dias antes da eleição". This module follows the consolidated text, without those words.

## Left out
Art. 1 n.º 2 is encoded as a theorem of independence. Art. 27 n.º 1 (posting copies, no condition), art. 45-A n.º 4
(reference to art. 48), art. 61 b) (limits left to public order and rest, wholly open-textured).
Duties with no condition or period to compute: art. 23 n.º 2 (edital), art. 35 n.º 5 (the appeal
goes up in the case file), art. 48 n.os 1 and 6 (communications to the câmara and to the juntas).
-/

namespace Law.Acts.DL_267_1980.P001

/-! ### Art. 1 -/

/-- Source: DL 267/1980 [decreto] art. 1 n.º 1 (vigor 1900-01-01). Active electoral capacity: Portuguese citizen aged 18 or more
(`outraNacionalidade` is carried only to state n.º 2). -/
def capacidadeActiva (portugues : Bool) (idadeAnos : Nat) (_outraNacionalidade : Bool) : Bool :=
  portugues && decide (18 ≤ idadeAnos)

/-- Source: DL 267/1980 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Holding another nationality does not take away active
electoral capacity. -/
theorem capacidadeActiva_indep_outra (p : Bool) (i : Nat) (a b : Bool) :
    capacidadeActiva p i a = capacidadeActiva p i b := rfl

/-! ### Art. 10 -/

/-- Source: DL 267/1980 [decreto] art. 10 n.º 1 (vigor 2000-07-15). A candidate may be held in preventive detention only in
flagrante delito for a crime punishable by more than three years (36 months) of prison. -/
def prisaoPreventivaCandidato (flagrante : Bool) (penaMaxMeses : Nat) : Bool :=
  flagrante && decide (36 < penaMaxMeses)

/-- Source: DL 267/1980 [decreto] art. 10 n.º 2 (vigor 2000-07-15). Once a candidate is indicted (despacho de pronúncia or
equivalent), the case may proceed only after the results are proclaimed. -/
def processoPodeSeguir (candidatoPronunciado resultadosProclamados : Bool) : Bool :=
  !candidatoPronunciado || resultadosProclamados

/-! ### Art. 23, 27, 28, 29 -/

/-- Source: DL 267/1980 [decreto] art. 23 n.º 1 (vigor 2000-07-15). The Tribunal Constitucional (in secção) rules on the
day after the coalition is presented: `diasAposApresentacao` must be exactly 1. -/
def decisaoDenominacaoNoDia (diasAposApresentacao : Nat) : Bool := diasAposApresentacao == 1

/-- Source: DL 267/1980 [decreto] art. 23 n.º 3 (vigor 2000-07-15). Appeal to the
plenário: only a mandatário of a list, presented in any círculo by any coalition or party, within 24
hours of the posting of the edital. -/
def recursoDenominacaoAdmissivel (ehMandatario : Bool) (horasAposAfixacao : Nat) : Bool :=
  ehMandatario && decide (horasAposAfixacao ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 23 n.º 4 (vigor 2000-07-15). The plenário decides the appeal within 48 hours (counted
from the lodging of the appeal). -/
def decisaoPlenarioTempestiva (horasAposRecurso : Nat) : Bool := decide (horasAposRecurso ≤ 48)

/-- Source: DL 267/1980 [decreto] art. 27 n.º 2 (vigor 2000-07-15). The judge verifies the process, the documents and the
eligibility within the two days after the end of the filing period. -/
def verificacaoTempestiva (diasAposTermo : Nat) : Bool := decide (diasAposTermo ≤ 2)

/-- Source: DL 267/1980 [decreto] art. 28 (vigor 2000-07-15). A procedural irregularity must be remedied within two days of
notification of the mandatário. -/
def irregularidadeSanadaEmTempo (diasAposNotificacao : Nat) : Bool := decide (diasAposNotificacao ≤ 2)

/-- Source: DL 267/1980 [decreto] art. 29 n.º 1 (vigor 2000-07-15). Ineligible candidates are rejected. -/
def candidatoRejeitado (elegivel : Bool) : Bool := !elegivel

/-- Situation of a list after the judge's verification (art. 29 n.os 2 and 3). `diasSubstituicao` / `diasCompletamento`
are the days after notification at which the mandatário replaced / completed (`none` if never). -/
structure SituacaoLista where
  inelegiveis : Nat
  diasSubstituicao : Option Nat
  candidatosEmFalta : Nat
  diasCompletamento : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 29 n.os 2 e 3 (vigor 2000-07-15). The whole list is rejected if ineligible candidates
are not replaced within two days, or if an incomplete list is not completed within two days. -/
def listaRejeitada (s : SituacaoLista) : Bool :=
  (decide (0 < s.inelegiveis) && !(match s.diasSubstituicao with | some d => decide (d ≤ 2) | none => false)) ||
  (decide (0 < s.candidatosEmFalta) && !(match s.diasCompletamento with | some d => decide (d ≤ 2) | none => false))

/-- Source: DL 267/1980 [decreto] art. 29 n.º 4 (vigor 2000-07-15). After the periods of n.os 2 and 3, the judge makes the
requested rectifications within 48 hours. -/
def rectificacaoTempestiva (horasAposPrazos : Nat) : Bool := decide (horasAposPrazos ≤ 48)

/-- A list with nothing wrong is never rejected. -/
theorem listaRejeitada_limpa (s : SituacaoLista) (h1 : s.inelegiveis = 0) (h2 : s.candidatosEmFalta = 0) :
    listaRejeitada s = false := by
  simp [listaRejeitada, h1, h2]

/-- A replacement made on the second day is in time; on the third, the list is rejected. -/
theorem listaRejeitada_dia2_dia3 :
    listaRejeitada ⟨1, some 2, 0, none⟩ = false ∧ listaRejeitada ⟨1, some 3, 0, none⟩ = true := by decide

/-! ### Art. 33, 35, 36, 37 -/

/-- Source: DL 267/1980 [decreto] art. 33 n.os 1 e 2 (vigor 2000-07-15). Appeal to the Tribunal Constitucional against the
judge's final decisions on candidacies, within two days of the posting of the lists
(cited as "n.º 5 do artigo 30.º"; the posting is in art. 31 n.º 5, see the header). -/
def recursoCandidaturaTempestivo (decisaoFinalSobreCandidaturas : Bool) (diasAposAfixacao : Nat) : Bool :=
  decisaoFinalSobreCandidaturas && decide (diasAposAfixacao ≤ 2)

/-- Means of filing an appeal. -/
inductive MeioRecurso | entregaNoTribunal | correioElectronico | fax
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 35 n.os 1 e 2 (vigor 2006-09-01). The appeal, with grounds, is filed at the court that
decided; by e-mail or fax the evidence may follow later, otherwise it must accompany the filing. -/
def recursoCompleto (m : MeioRecurso) (comFundamentos provasJuntas : Bool) : Bool :=
  comFundamentos && (match m with | .entregaNoTribunal => provasJuntas | _ => true)

/-- Who takes part in the answer to an appeal. -/
inductive Interveniente | mandatario | candidatos | partidosProponentes | impugnante
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 35 n.os 3 e 4 (vigor 2006-09-01). Who is notified: against
admission, only the mandatário of the list; against non-admission, the entity that challenged the
admission, if any. -/
def notificadosParaResponder (contraAdmissao houveImpugnante : Bool) : List Interveniente :=
  if contraAdmissao then [.mandatario]
  else if houveImpugnante then [.impugnante] else []

/-- Source: DL 267/1980 [decreto] art. 35 n.os 3 e 4 (vigor 2006-09-01). Who may answer: against
admission, the mandatário, the candidates or the proposing parties. -/
def podemResponder (contraAdmissao houveImpugnante : Bool) : List Interveniente :=
  if contraAdmissao then [.mandatario, .candidatos, .partidosProponentes]
  else if houveImpugnante then [.impugnante] else []

/-- Against admission, the candidates may answer although the court does not notify them. -/
theorem candidatos_respondem_sem_notificacao (houveImpugnante : Bool) :
    .candidatos ∈ podemResponder true houveImpugnante ∧
      .candidatos ∉ notificadosParaResponder true houveImpugnante := by
  simp [podemResponder, notificadosParaResponder]

/-- Source: DL 267/1980 [decreto] art. 35 n.os 3 e 4 (vigor 2006-09-01). The answer is due within 24 hours of notification. -/
def respostaTempestiva (horasAposNotificacao : Nat) : Bool := decide (horasAposNotificacao ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 36 n.º 1 (vigor 2000-07-15). The plenário decides definitively within 48 hours of
receiving the records, and communicates the decision to the judge by telecópia on the same day. -/
def decisaoRecursoTempestiva (horasAposRecepcao : Nat) (comunicadaNoMesmoDia : Bool) : Bool :=
  decide (horasAposRecepcao ≤ 48) && comunicadaNoMesmoDia

/-- Source: DL 267/1980 [decreto] art. 36 n.º 2 (vigor 2000-07-15). One single acórdão per círculo, deciding all appeals of
that círculo; `recursos` lists the círculo of each appeal. -/
def numeroAcordaos (recursos : List Nat) : Nat := recursos.eraseDups.length

/-- Three appeals in two círculos need two acórdãos, not three. -/
theorem numeroAcordaos_exemplo : numeroAcordaos [1, 1, 2] = 2 := by decide

/-- Source: DL 267/1980 [decreto] art. 37 n.º 1 (vigor 2000-07-15). Definitively admitted lists are posted at once and sent
to the CNE, the Regional Government member and the mayors, who publish them within 24 hours. -/
def publicacaoCamaraTempestiva (horasAposEnvio : Nat) : Bool := decide (horasAposEnvio ≤ 24)

/-- Where the lists subject to the vote are published on election day. -/
inductive LocalEdital | portaAssembleia | interiorAssembleia
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 37 n.º 2 (vigor 2000-07-15). On election day the lists are published again at the door
and inside every voting assembly. -/
def locaisPublicacaoDiaEleicao : List LocalEdital := [.portaAssembleia, .interiorAssembleia]

/-! ### Art. 38, 40 -/

/-- Reasons for substituting a candidate. -/
inductive MotivoSubstituicao
  | eliminacaoPorRecursoInelegibilidade
  | morte
  | doenca (determinaImpossibilidade : Bool)
  | desistencia
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 38 n.º 1 (vigor 2000-07-15). Candidates may be substituted only for the three listed
reasons and until fifteen days before the election. -/
def substituicaoAdmissivel (m : MotivoSubstituicao) (diasAntes : Nat) : Bool :=
  decide (15 ≤ diasAntes) &&
  (match m with
   | .eliminacaoPorRecursoInelegibilidade => true
   | .morte => true
   | .doenca determinaImpossibilidade => determinaImpossibilidade
   | .desistencia => true
   | .outro => false)

/-- Death needs no proof of incapacity: only the fifteen days limit the substitution. -/
theorem substituicao_por_morte_iff (diasAntes : Nat) :
    substituicaoAdmissivel .morte diasAntes = true ↔ 15 ≤ diasAntes := by
  simp [substituicaoAdmissivel]

/-- Source: DL 267/1980 [decreto] art. 38 n.º 2 (vigor 2000-07-15). Substitution is optional unless art. 15 requires it
(`obrigadaPorArt15`), and substitutes go after the last of the suplentes. -/
def substituicaoFacultativa (obrigadaPorArt15 : Bool) : Bool := !obrigadaPorArt15

/-- Source: DL 267/1980 [decreto] art. 38 n.º 2 (vigor 2000-07-15). List after substitution: the substitutes are appended
after the last suplente. -/
def listaAposSubstituicao {α : Type} (lista substitutos : List α) : List α := lista ++ substitutos

/-- Source: DL 267/1980 [decreto] art. 40 n.º 1 (vigor 2000-07-15). Withdrawal of a list is lawful until 48 hours before
election day. -/
def desistenciaListaLicita (horasAntes : Nat) : Bool := decide (48 ≤ horasAntes)

/-- Source: DL 267/1980 [decreto] art. 40 n.º 2 (vigor 2000-07-15). Withdrawal is communicated by the proposing party to the
judge, who communicates it to the Regional Government member. -/
def desistenciaListaComunicada (peloPartido aoJuiz juizAoGoverno : Bool) : Bool :=
  peloPartido && aoJuiz && juizAoGoverno

/-- Source: DL 267/1980 [decreto] art. 40 n.º 3 (vigor 2000-07-15). A candidate may withdraw by a declaration signed by him
with notarised signature; the list stays valid either way. -/
def desistenciaCandidatoLicita (declaracaoSubscrita assinaturaReconhecidaNotario : Bool) : Bool :=
  declaracaoSubscrita && assinaturaReconhecidaNotario

/-- Source: DL 267/1980 [decreto] art. 40 n.º 3 (vigor 2000-07-15). Validity of the list after a candidate's withdrawal. -/
def listaValidaAposDesistenciaCandidato (listaValida : Bool) : Bool := listaValida

/-! ### Art. 42, 44, 45, 45-A -/

/-- Source: DL 267/1980 [decreto] art. 42 (vigor 2000-07-15). Voting assemblies meet on election day at 8 a.m. (minutes
after midnight). -/
def horaAberturaAssembleia : Nat := 8 * 60

/-- Source: DL 267/1980 [decreto] art. 44 n.º 1 (vigor 2020-08-22). Mayors announce day, hour, places and splits by edital until
the 15th day before the election. -/
def editalAssembleiasTempestivo (diasAntes : Nat) : Bool := decide (15 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 44 n.º 2 (vigor 2020-08-22). If an assembly is split, the edital also gives the civil
identification number of the citizens voting at each one. -/
def editalCompleto (desdobrada : Bool) (contemDiaHoraLocais contemNumerosIdentificacao : Bool) : Bool :=
  contemDiaHoraLocais && (!desdobrada || contemNumerosIdentificacao)

/-- Composition of a mesa (art. 45 n.º 2). -/
structure Mesa where
  presidentes : Nat
  suplentes : Nat
  secretarios : Nat
  escrutinadores : Nat
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 45 n.º 2 (vigor 2000-07-15). A president, his deputy and three vogais: one secretary
and two scrutineers. -/
def mesaComposta (m : Mesa) : Bool := m = ⟨1, 1, 1, 2⟩

/-- Source: DL 267/1980 [decreto] art. 45 n.º 3 (vigor 2000-07-15). A mesa member must
belong to the assembly and must be able to read and write Portuguese. The exception is cited as
art. 47 n.º 3; the case is in art. 48 n.º 3 (see the header). -/
def podeSerMembroMesa (pertenceAssembleia excecaoArt47n3 sabeLerEscreverPortugues : Bool) : Bool :=
  (pertenceAssembleia || excecaoArt47n3) && sabeLerEscreverPortugues

/-- Grounds of impediment (art. 45 n.º 5), each with its required proof where the text asks for it. -/
structure Impedimento where
  idadeAnos : Nat
  doencaComprovadaDelegadoSaude : Bool
  mudouMunicipioComprovadoJunta : Bool
  ausenteDaIlhaComprovado : Bool
  actividadeInadiavelComprovada : Bool
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 45 n.º 5 (vigor 2000-07-15). A justifying cause exists: over 65, proven illness,
proven change of municipality, proven absence from the island or proven unpostponable professional activity. -/
def causaJustificativa (i : Impedimento) : Bool :=
  decide (65 < i.idadeAnos) || i.doencaComprovadaDelegadoSaude || i.mudouMunicipioComprovadoJunta ||
  i.ausenteDaIlhaComprovado || i.actividadeInadiavelComprovada

/-- Source: DL 267/1980 [decreto] art. 45 n.os 4 e 6 (vigor 2000-07-15). Serving is compulsory unless force majeure, just
cause, or a listed cause invoked before the mayor at least three days before the election. -/
def dispensadoDeServir (forcaMaior justaCausa : Bool) (i : Impedimento) (diasAntesInvocacao : Nat) : Bool :=
  forcaMaior || justaCausa || (causaJustificativa i && decide (3 ≤ diasAntesInvocacao))

/-- Source: DL 267/1980 [decreto] art. 45 n.º 7 (vigor 2000-07-15). The mayor immediately replaces the member by another
elector belonging to the voting assembly. -/
def substitutoValido (pertenceAssembleia : Bool) : Bool := pertenceAssembleia

/-- A listed cause invoked less than three days before does not dispense by itself. -/
theorem causa_tardia_nao_dispensa (i : Impedimento) (dias : Nat) (h : dias < 3) :
    dispensadoDeServir false false i dias = false := by
  simp [dispensadoDeServir, Nat.not_le.mpr h]

/-- Source: DL 267/1980 [decreto] art. 45-A n.º 1 (vigor 1900-01-01). Early-voting-in-mobility desks: 18 on the mainland (one per
district capital), 19 in the Azores (one per concelho), 2 in Madeira. -/
def mesasMobilidade : Nat × Nat × Nat := (18, 19, 2)

/-- Source: DL 267/1980 [decreto] art. 45-A n.º 2 (vigor 1900-01-01). A desk with no registered early voter by the legal
deadline may be dispensed by the Regional Government member. -/
def mesaPodeSerDispensada (eleitoresRegistados : Nat) (determinadoPeloGoverno : Bool) : Bool :=
  decide (eleitoresRegistados = 0) && determinadoPeloGoverno

/-- Source: DL 267/1980 [decreto] art. 45-A n.º 3 (vigor 1900-01-01). When a desk has noticeably more than 500 voters, the mayor
may order splits within 24 hours of the communication by the Regional Government member, so that no
resulting desk noticeably exceeds that number. -/
def podeDesdobrarMesa (sensivelmenteMaisDe500 : Bool) (horasAposComunicacao : Nat)
    (nenhumaExcedeSensivelmente500 : Bool) : Bool :=
  sensivelmenteMaisDe500 && decide (horasAposComunicacao ≤ 24) && nenhumaExcedeSensivelmente500

/-! ### Art. 48 -/

/-- Source: DL 267/1980 [decreto] art. 48 n.º 1 (vigor 2020-08-22). The delegados meet until the 24th day before the election to
choose the mesa; if the assembly is split, one delegado per list attends. -/
def reuniaoDelegadosTempestiva (diasAntes : Nat) : Bool := decide (24 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 48 n.º 1 (vigor 2020-08-22). Maximum delegates per list at the meeting when the assembly
was split (`none` = no limit). -/
def maxDelegadosPorLista (desdobrada : Bool) : Option Nat := if desdobrada then some 1 else none

/-- Source: DL 267/1980 [decreto] art. 48 n.º 2 (vigor 2020-08-22). Without agreement,
the delegado of each list proposes in writing to the mayor on the 23rd or 22nd day before the
election. -/
def propostaTempestiva (diasAntes : Nat) : Bool := diasAntes == 23 || diasAntes == 22

/-- Source: DL 267/1980 [decreto] art. 48 n.º 2 (vigor 2020-08-22). Citizens that the delegado of
each list proposes for `lugares` vacant places: two per place. -/
def cidadaosPropostos (lugares : Nat) : Nat := 2 * lugares

/-- How a vacant place is filled. -/
inductive Preenchimento | sorteio | nomeacaoPresidenteCamara
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 48 n.º 2 (vigor 2020-08-22). Draw among the proposed
citizens; if the delegados proposed nobody, the mayor appoints. -/
def preenchimento (propostos : Nat) : Preenchimento :=
  if propostos = 0 then .nomeacaoPresidenteCamara else .sorteio

/-- Source: DL 267/1980 [decreto] art. 48 n.º 2 (vigor 2020-08-22). The draw takes place within 24
hours of the proposal. -/
def sorteioTempestivo (horasAposProposta : Nat) : Bool := decide (horasAposProposta ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 48 n.º 3 (vigor 2020-08-22). Where qualified citizens are demonstrably insufficient, the
mayors appoint from those on the electoral roll of the same freguesia. -/
def presidenteCamaraNomeia (insuficienciaComprovada : Bool) : Bool := insuficienciaComprovada

/-- Source: DL 267/1980 [decreto] art. 48 n.º 4 (vigor 2020-08-22). The names are published by edital within 48 hours; any elector
may complain to the mayor within two days, only for breach of the legal requirements. -/
def reclamacaoAdmissivel (diasAposEdital : Nat) (fundadaEmPreterioDeRequisitos : Bool) : Bool :=
  decide (diasAposEdital ≤ 2) && fundadaEmPreterioDeRequisitos

/-- Source: DL 267/1980 [decreto] art. 48 n.º 4 (vigor 2020-08-22). The edital is posted within 48 hours. -/
def editalMembrosTempestivo (horas : Nat) : Bool := decide (horas ≤ 48)

/-- Source: DL 267/1980 [decreto] art. 48 n.º 5 (vigor 2020-08-22). The authority decides the
complaint within 24 hours. -/
def decisaoReclamacaoTempestiva (horasAposReclamacao : Nat) : Bool :=
  decide (horasAposReclamacao ≤ 24)

/-- Source: DL 267/1980 [decreto] art. 48 n.º 5 (vigor 2020-08-22). A new draw is required whenever
the complaint is upheld; the text does not make it depend on the 24 hours. -/
def novoSorteioAposReclamacao (reclamacaoAtendida : Bool) : Bool := reclamacaoAtendida

/-- A complaint upheld after the 24 hours still leads to a new draw. -/
theorem atendida_fora_do_prazo_exige_sorteio (horas : Nat) (h : 24 < horas) :
    decisaoReclamacaoTempestiva horas = false ∧ novoSorteioAposReclamacao true = true := by
  simp [decisaoReclamacaoTempestiva, novoSorteioAposReclamacao, Nat.not_le.mpr h]

/-- Source: DL 267/1980 [decreto] art. 48 n.º 6 (vigor 2020-08-22). The alvará is issued until the 12th day before the election. -/
def alvaraTempestivo (diasAntes : Nat) : Bool := decide (12 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 48 n.º 7 (vigor 2020-08-22). A designated member who justifies impossibility at least three
days before the election is replaced immediately by the mayor under n.º 2. -/
def substituicaoPorImpossibilidade (justificadaAteDiasAntes : Nat) : Bool := decide (3 ≤ justificadaAteDiasAntes)

/-- Regime of mesa designation. -/
inductive RegimeMesa | normal | votoAntecipadoMobilidade
  deriving DecidableEq, Repr

/-- Who receives the complaint of n.º 4. -/
inductive AutoridadeReclamacao | presidenteCamara | membroGovernoRegional
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 48 n.º 8 d) (vigor 2020-08-22). For early voting in mobility,
complaints go to the Regional Government member instead of the mayor. -/
def autoridadeDaReclamacao : RegimeMesa → AutoridadeReclamacao
  | .normal => .presidenteCamara
  | .votoAntecipadoMobilidade => .membroGovernoRegional

/-- Source: DL 267/1980 [decreto] art. 48 n.º 8 a) (vigor 2020-08-22). Place of the delegados'
meeting: junta de freguesia, or the municipality seat for early voting in mobility. -/
def localReuniao : RegimeMesa → String
  | .normal => "sede da junta de freguesia"
  | .votoAntecipadoMobilidade => "sede do município"

/-- Electoral roll from which the mayor appoints the missing members (n.º 3). -/
inductive RecenseamentoNomeacao | mesmaFreguesia | freguesiasDoConcelho
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 48 n.º 8 b) (vigor 2020-08-22). For early voting in mobility,
the missing members come from any freguesia of the concelho, not only from the same freguesia. -/
def recenseamentoParaNomeacao : RegimeMesa → RecenseamentoNomeacao
  | .normal => .mesmaFreguesia
  | .votoAntecipadoMobilidade => .freguesiasDoConcelho

/-- Where the edital with the names of the members (n.º 4) is posted. -/
inductive LocalEditalMembros | portaJuntaFreguesia | camaraMunicipal
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 48 n.º 8 c) (vigor 2020-08-22). For early voting in mobility,
the edital is posted at the câmara municipal instead of the junta de freguesia. -/
def localEditalMembros : RegimeMesa → LocalEditalMembros
  | .normal => .portaJuntaFreguesia
  | .votoAntecipadoMobilidade => .camaraMunicipal

/-- Source: DL 267/1980 [decreto] art. 48 n.º 9 (vigor 2020-08-22). The mayor may set up more than one early-voting desk when
the art. 45-A n.º 3 condition holds. -/
def podeConstituirMaisMesasMobilidade (sensivelmenteMaisDe500 : Bool) : Bool := sensivelmenteMaisDe500

/-! ### Art. 49, 52, 53, 54 -/

/-- Source: DL 267/1980 [decreto] art. 49 n.º 1 (vigor 2020-08-22). The mesa may not be constituted before the appointed hour or
at another place; otherwise all its acts and the election are void. Returns whether the acts are valid. -/
def actosValidos (horaConstituicao horaMarcada : Nat) (localCorrecto : Bool) : Bool :=
  decide (horaMarcada ≤ horaConstituicao) && localCorrecto

/-- Source: DL 267/1980 [decreto] art. 49 n.º 2 (vigor 2020-08-22). After the mesa is constituted an edital is posted giving
names, civil ID numbers and the number of registered electors. -/
def editalMesaCompleto (nomes numerosId numeroInscritos : Bool) : Bool := nomes && numerosId && numeroInscritos

/-- Source: DL 267/1980 [decreto] art. 49 n.º 3 (vigor 2020-08-22). Mesa members must be present one hour before the opening
(minutes after midnight). -/
def horaLimitePresencaMesa (horaMarcada : Nat) : Nat := horaMarcada - 60

/-- Source: DL 267/1980 [decreto] art. 49 n.º 4 (vigor 2020-08-22). If one hour after the hour
set for the opening the mesa cannot be formed because members are absent, the junta president names
substitutes by unanimous agreement of the delegados present. -/
def podeDesignarSubstitutos (minutosAposAbertura : Nat) (impossivelConstituir acordoUnanimeDelegados : Bool) : Bool :=
  decide (60 ≤ minutosAposAbertura) && impossivelConstituir && acordoUnanimeDelegados

/-- Source: DL 267/1980 [decreto] art. 49 n.º 4 (vigor 2020-08-22). A substitute is an elector of
recognised standing ("reconhecida idoneidade") registered in that assembly or section. -/
def substitutoDeAusenteElegivel (reconhecidaIdoneidade inscritoNaAssembleia : Bool) : Bool :=
  reconhecidaIdoneidade && inscritoNaAssembleia

/-- Source: DL 267/1980 [decreto] art. 49 n.º 4 (vigor 2020-08-22). Once substitutes are named, the
designation of the members who did not appear has no effect. -/
def designacaoAnteriorSubsiste (substitutosDesignados compareceu : Bool) : Bool :=
  !substitutosDesignados || compareceu

/-- Source: DL 267/1980 [decreto] art. 49 n.º 5 (vigor 2020-08-22). Mesa members are excused from work on election day and the
next day (0 or 1 days after), keeping all rights including pay, on proof of the capacity. -/
def dispensaDoEmprego (diasAposEleicao : Nat) (fazProva : Bool) : Bool :=
  decide (diasAposEleicao ≤ 1) && fazProva

/-- Source: DL 267/1980 [decreto] art. 52 n.º 1 (vigor 1900-01-01). During the voting assembly a delegado may be detained only in
flagrante delito for a crime punishable by more than three years (36 months). -/
def delegadoPodeSerDetido (flagrante : Bool) (penaMaxMeses : Nat) : Bool :=
  flagrante && decide (36 < penaMaxMeses)

/-- Rights a remission could point to. -/
inductive Direito | decisaoReclamacao24h | dispensaDoEmprego
  deriving DecidableEq, Repr

/-- Source: DL 267/1980 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Right granted to delegados read literally: "o direito
consignado no n.º 5 do artigo 48.º" (the 24-hour decision on a complaint, art. 48 n.º 5). -/
def art52_n2_literal : Direito := .decisaoReclamacao24h

/-- Intended right: dispensa of art. 49 n.º 5, which the republication (LO 3/2026, annex) cites. -/
def art52_n2_pretendido : Direito := .dispensaDoEmprego

/-- The remission of the consolidated text and that of the republication differ (see the header). -/
theorem art52_n2_remissao_diverge : art52_n2_literal ≠ art52_n2_pretendido := by decide

/-- Source: DL 267/1980 [decreto] art. 53 n.os 1 e 2 (vigor 1900-01-01). On request the recenseamento commission gives each mesa two
authenticated copies; if the assembly is split, only the sheets of the voters of each section. -/
def foliosFornecidos {α : Type} (desdobrada : Bool) (pertenceASeccao : α → Bool) (folhas : List α) : List α :=
  if desdobrada then folhas.filter pertenceASeccao else folhas

/-- Source: DL 267/1980 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Number of copies to provide. -/
def copiasPorMesa : Nat := 2

/-- Source: DL 267/1980 [decreto] art. 53 n.º 3 (vigor 1900-01-01). The copies must be
obtained no later than two days before the election. -/
def copiasTempestivas (diasAntes : Nat) : Bool := decide (2 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Delegados may consult the copies at any time. -/
def delegadoPodeConsultar (_momento : Nat) : Bool := true

/-- Source: DL 267/1980 [decreto] art. 54 n.os 1 e 2 (vigor 2026-09-11). The mayor hands over the minutes book and the ballots with
braille matrices to each mesa president at least three days before the election. -/
def entregaMateriaisTempestiva (diasAntes : Nat) : Bool := decide (3 ≤ diasAntes)

/-- Source: DL 267/1980 [decreto] art. 54 n.º 3 (vigor 2026-09-11). On receipt the president checks integrity and quantity and signs
an auto de verificação e conservação. -/
def recepcaoRegular (verificouIntegridadeEQuantidade assinouAuto : Bool) : Bool :=
  verificouIntegridadeEQuantidade && assinouAuto

/-! ### Art. 55 -/

/-- Source: DL 267/1980 [decreto] art. 55 (vigor 2000-07-15). The campaign starts on the 14th day before election day and ends at
24:00 of the antevéspera, so day `diasAntes` is a campaign day iff 2 ≤ diasAntes ≤ 14. -/
def diaDeCampanha (diasAntes : Nat) : Bool := decide (2 ≤ diasAntes) && decide (diasAntes ≤ 14)

/-- The campaign covers exactly 13 calendar days; the véspera and election day are outside. -/
theorem campanha_13_dias : ((List.range 30).filter diaDeCampanha).length = 13 := by decide

theorem vespera_fora_da_campanha : diaDeCampanha 1 = false ∧ diaDeCampanha 0 = false := by decide

/-! ### Art. 61 -/

/-- Source: DL 267/1980 [decreto] art. 61 a) (vigor 2000-07-15). The notice of a rally in a public place is given by the party's competent organ. -/
def avisoReuniaoValido (feitoPeloOrgaoDoPartido : Bool) : Bool := feitoPeloOrgaoDoPartido

/-- Source: DL 267/1980 [decreto] art. 61 c) (vigor 2000-07-15). The auto is copied to the CNE president and to the party organ. -/
def autoCopiadoAosDestinatarios (aoPresidenteCNE aoOrgaoDoPartido : Bool) : Bool := aoPresidenteCNE && aoOrgaoDoPartido

/-- Source: DL 267/1980 [decreto] art. 61 d) (vigor 2000-07-15). An order changing a route is written, given to the party organ and
communicated to the CNE. -/
def ordemAlteracaoTrajectoValida (porEscrito aoOrgaoDoPartido comunicadaCNE : Bool) : Bool :=
  porEscrito && aoOrgaoDoPartido && comunicadaCNE

/-- Source: DL 267/1980 [decreto] art. 61 e) (vigor 2000-07-15). Public places are divided equally among competitors in the
círculo: each of `n` gets the fraction 1/n. -/
def partilhaLugaresPublicos (concorrentes : Nat) : Nat × Nat := (1, concorrentes)

/-- Source: DL 267/1980 [decreto] art. 61 f) (vigor 2000-07-15). Police presence at party meetings may be requested only by the
party's organ; if it does not request, it is responsible for public order. -/
def podePedirAgentes (eOrgaoOrganizador : Bool) : Bool := eOrgaoOrganizador

/-- Source: DL 267/1980 [decreto] art. 61 f) (vigor 2000-07-15). The organ is responsible for order when it did not request. -/
def organoResponsavelPelaOrdem (pediuAgentes : Bool) : Bool := !pediuAgentes

/-- Source: DL 267/1980 [decreto] art. 61 g) (vigor 2000-07-15). During the campaign the time limit of DL 406/74 art. 11 is extended
to 02:00 (minutes after midnight, next day). -/
def limiteHorarioCampanha : Nat := 2 * 60

/-- Source: DL 267/1980 [decreto] art. 61 h) (vigor 2000-07-15). The appeal of DL 406/74 art. 14 n.º 1 is lodged with the Tribunal
Constitucional within 48 hours. -/
def recursoReuniaoTempestivo (horas : Nat) : Bool := decide (horas ≤ 48)

/-! ### Art. 64 -/

/-- Source: DL 267/1980 [decreto] art. 64 n.º 1 (vigor 2000-07-15). Share (numerator, denominator) of party `i` of the reserved time
of the Azores centre of RTP and Region-based private radios: proportional to its number of candidates. -/
def quotaProporcional (candidatos : List Nat) (i : Nat) : Nat × Nat :=
  (candidatos.getD i 0, candidatos.sum)

/-- Source: DL 267/1980 [decreto] art. 64 n.º 2 (vigor 2000-07-15). Eligibility for equal time on the other stations: the party
presented candidates in some círculo covered wholly or mostly by the broadcast (`cobertos` has one entry per círculo
in which it presented candidates). -/
def temDireitoIgualdade (cobertos : List Bool) : Bool := cobertos.any id

/-- Source: DL 267/1980 [decreto] art. 64 n.º 2 (vigor 2000-07-15). Equal share among the `n` entitled parties and coalitions. -/
def quotaIgual (n : Nat) : Nat × Nat := (1, n)

/-- Source: DL 267/1980 [decreto] art. 64 n.º 3 (vigor 2000-07-15). The CNE organises as many series of broadcasts as parties and
coalitions entitled, by draw among equals, at least three days before the campaign opens. -/
def numeroSeriesEmissao (comDireito : Nat) : Nat := comDireito

/-- Source: DL 267/1980 [decreto] art. 64 n.º 3 (vigor 2000-07-15). Deadline for organising and communicating the series. -/
def organizacaoTempestiva (diasAntesAberturaCampanha : Nat) : Bool := decide (3 ≤ diasAntesAberturaCampanha)

/-- Proportional shares are monotone in the number of candidates (same denominator). -/
theorem quotaProporcional_mono (cs : List Nat) (i j : Nat) (h : cs.getD i 0 ≤ cs.getD j 0) :
    (quotaProporcional cs i).1 ≤ (quotaProporcional cs j).1 ∧ (quotaProporcional cs i).2 = (quotaProporcional cs j).2 :=
  ⟨h, rfl⟩

/-- A party with no candidates gets nothing, so it is outside n.º 1 (which requires having presented candidates). -/
theorem quotaProporcional_sem_candidatos (cs : List Nat) (i : Nat) (h : cs.getD i 0 = 0) :
    (quotaProporcional cs i).1 = 0 := h

end Law.Acts.DL_267_1980.P001
