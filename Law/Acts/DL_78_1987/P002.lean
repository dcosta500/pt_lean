import Law.Common
import Law.Prazos.Counting

/-!
# Código de Processo Penal (DL 78/1987): secrecy and publicity, acts, absences, nullities, witnesses, expert
# evidence, report of the crime, police measures, judge's acts in the inquiry

## Articles formalized
CPP 86 (secrecy of the inquiry), 87 (attendance of the public), 88 (media), 89 (access to the file), 91 (oath),
101 (recording and transcription), 117 (justifying an absence), 120 (nullities that must be argued), 123
(irregularities), 131 (capacity to testify), 134 (refusal to testify), 141 (first judicial interrogation), 154, 156,
157 (expert evidence), 165 (documents), 243, 245, 248 (transmission of the report of a crime), 250 (identification of
a suspect), 252 (correspondence), 252-A (cell location), 268 (acts of the juiz de instrução), 272 (notice of
interrogation).

## Modelling choices and readings
* Periods in hours are numbers on one clock; days are day numbers (`Law.Date.toDays`); months use
  `Law.Prazos.addMonths`. Periods in days are nominal (last day = trigger + n): CPP 104 sends the counting to civil
  procedure (suspension in court holidays, transfer of the last day), formalized in `Law.Prazos.Counting`.
* Facts left to judgment are named `Bool` inputs.
* CPP 86 n.º 3: the text does not say what happens without validation in 72 hours. We read it as: the secrecy operates
  from the decision of the Ministério Público and lapses at a refusal or at the end of the 72 hours.
* CPP 86 n.ºs 4 and 5: n.º 4 covers only secrecy "nos termos do número anterior" (decided by the Ministério Público);
  n.º 5 speaks of secrecy in general and is applied also to secrecy ordered by the judge under n.º 2.
* CPP 89 n.º 6: the three months are counted from the end of the periods of CPP 276.
* CPP 101 n.º 4, 156 n.º 4, 243 n.º 3 and 86 n.º 14 do not name the start of the period; we take the request, the
  request of the experts, the drawing up of the auto and the request to be heard.
* CPP 117 n.º 2: a communication of an unforeseeable impediment made before the appointed hour is accepted.
  `tarde_demais` shows that a foreseeable impediment learned of less than five days ahead cannot be communicated in
  time if "previsível" is not itself measured against the five days. This is a question of reading, not a finding.
* CPP 117 n.º 2: "sob pena de não justificação da falta" is attached to the content of the communication; we apply the
  same result to a communication or a proof given late.
* CPP 120 n.º 3: c) and d) are not applied to the special forms, which have no instruction (CPP 286 n.º 3).
* CPP 252-A n.º 3 does not repeat the 48 hours of n.º 2; both readings are given (`localizacao_leituras`).
* CPP 254 n.º 1 a) counts 48 hours to the presentation, CPP 141 n.º 1 to the interrogation (`prazo141_vs_254`).

## Findings
* CPP 248 n.º 3 allows, in urgent cases, "a transmissão a que se refere o número anterior" by any means of
  communication. The "número anterior" is n.º 2, on reports "manifestamente infundadas"; taken literally the urgent
  channel exists only for unfounded reports (`urgencia248_leituras`). Depends on the literal reading of the reference;
  the sensible one is to n.º 1.
* CPP 154 n.º 3 gives to the judge "o despacho previsto no número anterior" for an examination of a person who has not
  consented, but n.º 2 provides for no order (it is about passing information to the experts); the order is in n.º 1.
  Literally the reservation to the judge does not reach the order (`despacho154_leituras`). Depends on the literal
  reading; CPP 156 n.º 6 ("As perícias referidas no n.º 3 do artigo 154.º") points to n.º 1.

## Left out
Form of the texts of the oath, sealing and keeping of the tapes (101 n.º 3), style of writing (101 n.º 1), penalties
for false justification (117 n.º 7, Penal Code), rules on failure to return the file (89 n.º 5, civil procedure),
single auto for connected crimes beyond the bare permission (243 n.º 4). Also powers and style without a condition to
decide: summoning or checking on the doctor and reporting lawyers to their Ordem (117 n.ºs 4 and 8), content of the
statements and note of start and end of the recording (141 n.ºs 5 and 8), questions added by the authority (156 n.º 1),
reasoning of the report and clarifications asked of the experts (157 n.º 1).
-/

namespace Law.Acts.DL_78_1987.P002

open Law.Prazos (addMonths addC Cal)

/-! ## CPP 86 — publicity and secrecy -/

/-- Phase of the proceedings. -/
inductive Fase | inquerito | instrucao | julgamento
  deriving DecidableEq

/-- Persons with a role in the proceedings named in CPP 86 and 89. -/
inductive Sujeito | arguido | assistente | ofendido | lesado | responsavelCivil
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 86 n.ºs 2, 4, 5 (vigor 2026-12-01). Who may ask for secrecy or for its lifting:
arguido, assistente, ofendido. -/
def podeRequererSegredo : Sujeito → Bool
  | .arguido | .assistente | .ofendido => true
  | .lesado | .responsavelCivil => false

/-- Source: DL 78/1987 [corpo] art. 86 n.º 2 (vigor 2026-12-01). Secrecy ordered by the juiz de instrução: only in the
inquiry, at the request of one of the three, after hearing the Ministério Público, when publicity harms the rights of
those persons. The order cannot be appealed. -/
def segredoPeloJuiz (f : Fase) (requerente : Option Sujeito) (mpOuvido prejudicaDireitos : Bool) : Bool :=
  f = .inquerito && requerente.any podeRequererSegredo && mpOuvido && prejudicaDireitos

/-- Answer of the juiz de instrução to the decision of the Ministério Público, with its hour. -/
inductive Validacao | pendente | validada (h : Nat) | recusada (h : Nat)

/-- Source: DL 78/1987 [corpo] art. 86 n.º 3 (vigor 2026-12-01). Whether secrecy decided by the Ministério Público at
hour `d` is in force at hour `t`: inquiry phase, justified by the investigation or the rights of the parties, and
validated by the judge within 72 hours (reading: in force meanwhile, lapsing on refusal or at the end of 72 hours). -/
def segredoPeloMP (f : Fase) (justificado : Bool) (d : Nat) (v : Validacao) (t : Nat) : Bool :=
  f = .inquerito && justificado && decide (d ≤ t) &&
    match v with
    | .pendente => decide (t ≤ d + 72)
    | .validada h => decide (h ≤ d + 72) || decide (t ≤ d + 72)
    | .recusada h => decide (t < h) && decide (t ≤ d + 72)

/-- Source: DL 78/1987 [corpo] art. 86 n.º 1 (vigor 2026-12-01). The proceedings are public, under penalty of nullity,
unless secrecy is in force under n.º 2 or n.º 3 (the exceptions of this article). -/
def processoPublico (segredoJuiz segredoMP : Bool) : Bool := !(segredoJuiz || segredoMP)

/-- After 72 hours the secrecy stands exactly when it was justified and validated in time. -/
theorem segredo_apos_72h (j : Bool) (d : Nat) (v : Validacao) (t : Nat) (h : d + 72 < t) :
    segredoPeloMP .inquerito j d v t = true ↔ j = true ∧ ∃ k, v = .validada k ∧ k ≤ d + 72 := by
  have h1 : d ≤ t := by omega
  have h2 : ¬ t ≤ d + 72 := by omega
  cases v <;> simp [segredoPeloMP, h1, h2]

/-- Who imposed the secrecy. -/
inductive Origem | juiz | mp
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 86 n.ºs 4, 5 (vigor 2026-12-01). Whether the secrecy is lifted during the inquiry:
the Ministério Público may lift, on its own motion or on request, the secrecy that it decided (n.º 4); when one of the
three asks and it does not lift, the judge decides, without appeal (n.º 5). -/
def levantado (o : Origem) (mpLevanta : Bool) (requerente : Option Sujeito) (juizLevanta : Bool) : Bool :=
  if o = .mp && mpLevanta then true
  else requerente.any podeRequererSegredo && juizLevanta

/-- Secrecy ordered by the judge (n.º 2) ends during the inquiry only if a party asks: neither the Ministério Público
nor the judge can lift it on their own motion under these rules. -/
theorem segredo_do_juiz_so_a_pedido (mp jz : Bool) : levantado .juiz mp none jz = false := by
  cases mp <;> cases jz <;> decide

/-- Acts that the public may want to attend. -/
inductive Acto | debateInstrutorio | julgamento | outro
  deriving DecidableEq

/-- Rights that publicity carries. -/
inductive Direito
  /-- a) attendance by the public in general. -/
  | assistir (a : Acto)
  /-- b) narration or reproduction by the media. -/
  | narrar
  /-- c) consultation, copies on paper or digital, certificates, download. -/
  | consultar

/-- Source: DL 78/1987 [corpo] art. 86 n.º 6 (vigor 2026-12-01). Rights implied by publicity, "nos termos definidos
pela lei e … pelos artigos seguintes"; the public attends only the debate instrutório and the acts of the trial. -/
def direitoDaPublicidade (publico : Bool) : Direito → Bool
  | .assistir a => publico && (a = .debateInstrutorio || a = .julgamento)
  | .narrar | .consultar => publico

/-- Source: DL 78/1987 [corpo] art. 86 n.º 7 (vigor 2026-12-01). Publicity does not cover private-life data that are
not evidence. The authority specifies them by order and, if appropriate, orders their destruction or their delivery to
the person concerned. -/
def dadoPublico (publico vidaPrivada meioDeProva : Bool) : Bool := publico && (!vidaPrivada || meioDeProva)

/-- Conduct touched by the secrecy. -/
inductive Conduta
  /-- attending an act or learning its content. -/
  | assistirOuConhecer (direitoOuDeverDeAssistir : Bool)
  /-- disclosing that the act took place or its terms, whatever the motive. -/
  | divulgar

/-- Source: DL 78/1987 [corpo] art. 86 n.º 8 (vigor 2026-12-01). Conduct forbidden by the secrecy, for parties and
participants and for anyone who had contact with the proceedings or knowledge of elements of them. -/
def proibidoPeloSegredo (segredo sujeitoOuParticipante teveContacto : Bool) (c : Conduta) : Bool :=
  segredo && (sujeitoOuParticipante || teveContacto) &&
    match c with
    | .assistirOuConhecer direito => !direito
    | .divulgar => true

/-- Source: DL 78/1987 [corpo] art. 86 n.º 9 (vigor 2026-12-01). The judicial authority may, with reasons, let certain
persons know the content of a secret act or document if this does not endanger the investigation and is convenient to
establish the truth (a) or indispensable to the exercise of rights (b). By n.º 10 these persons are identified in the
file, with the act or document, and stay bound by the secrecy. -/
def podeDarConhecimento (fundamentado poeEmCausa convenienteVerdade indispensavelDireitos : Bool) : Bool :=
  fundamentado && !poeEmCausa && (convenienteVerdade || indispensavelDireitos)

/-- Purposes of a certificate of secret content. -/
inductive FimCertidao | processoCriminal | disciplinarPublico | pedidoCivil | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 86 n.º 11 (vigor 2026-12-01). Certificate that the authority *may* allow: needed for
criminal proceedings, for public disciplinary proceedings or for the civil claim. -/
def certidaoPossivel (necessaria : Bool) (f : FimCertidao) : Bool := necessaria && f != .outro

/-- Source: DL 78/1987 [corpo] art. 86 n.º 12 (vigor 2026-12-01). Certificate that the authority *must* allow when the
case is about an accident caused by a land vehicle: a) secret act or document, for the civil claim and on a request
grounded on CPP 72 n.º 1 a); b) police report of the accident, for an out-of-court settlement in which the insurer to
which liability was transferred is interested. -/
def certidaoDevida (acidenteViacaoTerrestre : Bool) (f : FimCertidao) (pedidoFundado72n1a : Bool)
    (autoDeNoticiaPolicial composicaoExtrajudicialComSeguradora : Bool) : Bool :=
  acidenteViacaoTerrestre &&
    ((f = .pedidoCivil && pedidoFundado72n1a) || (autoDeNoticiaPolicial && composicaoExtrajudicialComSeguradora))

/-- Source: DL 78/1987 [corpo] art. 86 n.º 13 (vigor 2026-12-01). Public clarifications in spite of the secrecy:
necessary to restore the truth, harmless to the investigation, and a) at the request of persons publicly called into
question or b) for the safety of persons and property or public tranquillity. -/
def esclarecimentoPublico (necessarioVerdade prejudicaInvestigacao pedidoDoVisado segurancaOuTranquilidade : Bool) :
    Bool :=
  necessarioVerdade && !prejudicaInvestigacao && (pedidoDoVisado || segurancaOuTranquilidade)

/-- Source: DL 78/1987 [corpo] art. 86 n.º 14 (vigor 2026-12-01). When the clarifications confirm that the person is a
suspect, the person has the right to be heard at their request: last date, three months after the request. The period
must also be reasonable and respect the interests of the investigation. -/
def ultimoDiaAudicao (confirmadoSuspeito : Bool) (pedido : Option Date) : Option Date :=
  if confirmadoSuspeito then pedido.map (addMonths · 3) else none

/-! ## CPP 87 — attendance of the public -/

/-- Crimes named in CPP 87 n.º 3 and 88 n.º 2 c). -/
inductive Crime
  | traficoOrgaos | traficoPessoas | liberdadeSexual | honra | vidaPrivada | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 87 n.º 3 (vigor 2019-09-07). Crimes whose acts take place, as a rule, with
exclusion of the public. -/
def excluidoEmRegra (c : Crime) : Bool := c ∈ [.traficoOrgaos, .traficoPessoas, .liberdadeSexual]

/-- Content of the judge's order on the publicity of an act (own motion or request of the Ministério Público, arguido or
assistente). -/
inductive Despacho | nenhum | restringe | exclui | mantemPublico
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 87 n.º 2 (vigor 2019-09-07). An order that restricts or excludes must rest on concrete
facts that make presumable a serious harm to dignity, public morals or the normal course of the act, and must be revoked
as soon as the reasons cease: it stands only while they last. -/
def despachoSubsiste (factosConcretos danoGravePresumivel motivosPersistem : Bool) : Bool :=
  factosConcretos && danoGravePresumivel && motivosPersistem

/-- Source: DL 78/1987 [corpo] art. 87 n.ºs 1, 3, 5 (vigor 2019-09-07). Whether the act runs with exclusion of the public:
never for the reading of the sentence; for the crimes of n.º 3 unless the judge keeps it open or
merely restricts attendance ("em regra"); otherwise by a standing order of exclusion. -/
def comExclusao (c : Crime) (leituraSentenca : Bool) (d : Despacho) (subsiste : Bool) : Bool :=
  if leituraSentenca then false
  else if excluidoEmRegra c then !(d = .mantemPublico || (d = .restringe && subsiste))
  else d = .exclui && subsiste

/-- A person who wants to be present. `admitidoPelaRestricao` says whether an order that merely restricts attendance lets
this person in. -/
structure Pessoa where
  teveDeIntervir : Bool
  admitidoRazaoAtendivel : Bool
  idade : Nat
  comportamentoIndigno : Bool
  proibidoPeloJuiz : Bool
  admitidoPelaRestricao : Bool

/-- Source: DL 78/1987 [corpo] art. 87 n.º 6 (vigor 2019-09-07). Individual ban by the judge: a person under 18 or one
whose conduct endangers the dignity or discipline of the act. It is not a restriction or exclusion of publicity. -/
def proibicaoIndividual (p : Pessoa) : Bool := p.proibidoPeloJuiz && (decide (p.idade < 18) || p.comportamentoIndigno)

/-- Source: DL 78/1987 [corpo] art. 87 n.ºs 1, 4, 6 (vigor 2019-09-07). Who may be present at an act: those who had to
intervene; if the public is excluded, also those the judge admits for acceptable reasons, namely professional or
scientific; at an act that the law declares public, anyone not individually banned nor left out by a restriction. -/
def podeAssistir (actoPublicoPorLei : Bool) (c : Crime) (sentenca : Bool) (d : Despacho) (subsiste : Bool)
    (p : Pessoa) : Bool :=
  p.teveDeIntervir ||
    (actoPublicoPorLei && !proibicaoIndividual p &&
      if comExclusao c sentenca d subsiste then p.admitidoRazaoAtendivel
      else !(d = .restringe && subsiste) || p.admitidoPelaRestricao)

/-- The reading of a sentence is open to every person not individually banned, even in the crimes of n.º 3 and against an
order of exclusion. -/
theorem sentenca_sempre_aberta (c : Crime) (d : Despacho) (s : Bool) (p : Pessoa) (hd : d ≠ .restringe)
    (hp : proibicaoIndividual p = false) : podeAssistir true c true d s p = true := by
  simp [podeAssistir, comExclusao, hd, hp]

/-! ## CPP 88 — media -/

/-- Source: DL 78/1987 [corpo] art. 88 n.º 1 (vigor 2019-09-07). Narration of procedural acts, within the limits of the
law: acts not covered by secrecy, or whose course the public may attend. -/
def narracaoPermitida (segredo assistenciaPermitida : Bool) : Bool := !segredo || assistenciaPermitida

/-- What is published. -/
inductive Publicacao
  /-- n.º 2 a) procedural documents: before the first-instance sentence? by certificate stating its purpose? expressly
  authorised by the authority presiding over the phase? -/
  | pecas (antesSentenca certidaoComFim autorizacao : Bool)
  /-- n.º 2 b) images or sound of a procedural act. -/
  | imagemOuSom (autorizacao pessoaVisadaOpoe : Bool)
  /-- n.º 2 c) identity of the victim. -/
  | identidadeVitima (c : Crime) (consentimentoExpresso crimeAtravesDeOrgaoComunicacao : Bool)
  /-- n.º 3 narration of acts before the hearing: before the decision on its publicity? forbidden by the judge on the
  grounds of CPP 87 n.º 2? -/
  | narracaoPrevia (antesDecisaoPublicidade proibidaPeloJuiz : Bool)
  /-- n.º 4 intercepted conversations. -/
  | escutas (segredo intervenientesConsentem : Bool)

/-- Source: DL 78/1987 [corpo] art. 88 n.º 2 c) (vigor 2019-09-07). Crimes whose victims' identity is protected. -/
def vitimaProtegida (c : Crime) : Bool :=
  c ∈ [.traficoOrgaos, .traficoPessoas, .liberdadeSexual, .honra, .vidaPrivada]

/-- Source: DL 78/1987 [corpo] art. 88 n.ºs 2, 3, 4 (vigor 2019-09-07). Publications forbidden under penalty of simple
disobedience. -/
def desobediencia : Publicacao → Bool
  | .pecas antes certidao aut => antes && !certidao && !aut
  | .imagemOuSom aut opoe => !aut || opoe
  | .identidadeVitima c consente atraves => vitimaProtegida c && !consente && !atraves
  | .narracaoPrevia antes proibida => antes && proibida
  | .escutas segredo consentem => segredo || !consentem

/-- The victims protected by 88 n.º 2 c) include those of every crime heard without the public (87 n.º 3); the additions are
exactly the crimes against honour and private life. -/
theorem vitimas_87_88 (c : Crime) :
    vitimaProtegida c = true ↔ excluidoEmRegra c = true ∨ c = .honra ∨ c = .vidaPrivada := by
  cases c <;> decide

/-! ## CPP 89 — access to the file -/

/-- Source: DL 78/1987 [corpo] art. 89 n.ºs 1, 2 (vigor 2026-12-01). Access during the inquiry, on request, of the arguido,
assistente, ofendido, lesado and civilly liable party (consultation, copies or certificates, recordings of statements):
the Ministério Público can oppose only if the case is under secrecy and, with reasons, access may harm the investigation
or the rights of participants or victims; the judge then decides, without appeal. -/
def acessoNoInquerito (_quem : Sujeito) (requerido segredo mpOpoeFundamentadamente juizAutoriza : Bool) : Bool :=
  requerido && (!(segredo && mpOpoeFundamentadamente) || juizAutoriza)

/-- How the file is consulted. -/
inductive Modo | copiaNaSecretaria | exameForaDaSecretaria
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 89 n.ºs 3, 4 (vigor 2026-12-01). Mode of access: photocopies deposited in the
secretaria, without delaying the case and with the duty of secrecy remaining; free examination outside the secretaria
only once the case is public under CPP 86 n.ºs 1, 4, 5, on request and by an order that fixes the term. -/
def modosDeAcesso (publico requerido despachoComPrazo : Bool) : List Modo :=
  .copiaNaSecretaria :: if publico && requerido && despachoComPrazo then [.exameForaDaSecretaria] else []

/-- Source: DL 78/1987 [corpo] art. 89 n.º 6 (vigor 2026-12-01). Who gets full access after the end of the inquiry periods:
arguido, assistente, ofendido (not the lesado or the civilly liable party). -/
def acessoPleno : Sujeito → Bool
  | .arguido | .assistente | .ofendido => true
  | .lesado | .responsavelCivil => false

/-- Postponement ordered by the juiz de instrução. -/
structure Adiamento where
  requeridoPeloMP : Bool
  ate : Date
  prorrogadoAte : Option Date

/-- Source: DL 78/1987 [corpo] art. 89 n.º 6 (vigor 2026-12-01). Validity of the postponement: at the request of the
Ministério Público, up to three months after the end `fim` of the periods of CPP 276; extended once only, for the crimes of
CPP 1 i) to m), for the time objectively indispensable to finish the investigation. -/
def Adiamento.valido (a : Adiamento) (fim : Date) (criminalidadeIaM indispensavel : Bool) : Bool :=
  a.requeridoPeloMP && decide (a.ate ≤ addMonths fim 3) &&
    match a.prorrogadoAte with
    | none => true
    | some p => criminalidadeIaM && indispensavel && decide (a.ate ≤ p)

/-- Last day of the postponement. -/
def Adiamento.termo (a : Adiamento) : Date := a.prorrogadoAte.getD a.ate

/-- Source: DL 78/1987 [corpo] art. 89 n.º 6 (vigor 2026-12-01). Whether the person may see, on `hoje`, every element of a
file under secrecy, the periods of CPP 276 having ended on `fim`. -/
def consultaPlena (quem : Sujeito) (fim hoje : Date) (a : Option Adiamento) (criminalidadeIaM indispensavel : Bool) :
    Bool :=
  acessoPleno quem && decide (fim < hoje) &&
    match a with
    | none => true
    | some a => !a.valido fim criminalidadeIaM indispensavel || decide (a.termo < hoje)

/-- Outside the crimes of CPP 1 i) to m) no postponement can keep the file closed beyond three months after the end
of the inquiry periods. -/
theorem teto_adiamento (q : Sujeito) (fim hoje : Date) (a : Option Adiamento) (ind : Bool) (hq : acessoPleno q = true)
    (h0 : fim < hoje) (h : addMonths fim 3 < hoje) : consultaPlena q fim hoje a false ind = true := by
  cases a with
  | none => simp [consultaPlena, hq, h0]
  | some a =>
    obtain ⟨r, at', p⟩ := a
    cases p with
    | some p => simp [consultaPlena, Adiamento.valido, hq, h0]
    | none =>
      simp only [consultaPlena, Adiamento.valido, Adiamento.termo, hq, h0, Option.getD]
      by_cases h1 : at' ≤ addMonths fim 3
      · have : at' < hoje := Nat.lt_of_le_of_lt h1 h
        simp [this]
      · simp [h1]

/-- For those crimes the statute sets no number: whatever the day, some single extension, if held indispensable, keeps the
file closed on that day. -/
theorem prorrogacao_sem_teto (q : Sujeito) (fim hoje : Date) (h : addMonths fim 3 ≤ hoje) :
    ∃ a : Adiamento, a.valido fim true true = true ∧ consultaPlena q fim hoje (some a) true true = false := by
  refine ⟨⟨true, addMonths fim 3, some hoje⟩, ?_, ?_⟩
  · have h' : addMonths fim 3 ≤ addMonths fim 3 := Nat.le_refl _
    simp [Adiamento.valido, h, h']
  · have h' : addMonths fim 3 ≤ addMonths fim 3 := Nat.le_refl _
    have h2 : ¬ hoje < hoje := Nat.lt_irrefl _
    simp [consultaPlena, Adiamento.valido, Adiamento.termo, h, h', h2]

/-! ## CPP 91 — oath and undertaking -/

inductive Papel | testemunha | perito | interprete
  deriving DecidableEq

inductive Autoridade | autoridadeJudiciaria | autoridadePoliciaCriminal
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 91 n.ºs 1, 2, 5, 6 (vigor 2007-09-15). Whether the oath (witnesses) or the undertaking
(experts, interpreters) must be given now: not by persons under 16, nor by experts and interpreters who are public
servants acting in their functions, nor again in the same phase of the same case. -/
def deveJurar (p : Papel) (idade : Nat) (funcionarioEmFuncoes jaPrestadoNestaFase : Bool) : Bool :=
  !jaPrestadoNestaFase && decide (16 ≤ idade) && !(p != .testemunha && funcionarioEmFuncoes)

/-- Source: DL 78/1987 [corpo] art. 91 n.º 3 (vigor 2007-09-15). Before whom: the oath only before the competent judicial
authority, the undertaking also before the competent criminal police authority. The authority first warns of the sanctions
for refusal or breach. -/
def perante : Papel → Autoridade → Bool
  | .testemunha, a => a = .autoridadeJudiciaria
  | .perito, _ | .interprete, _ => true

/-- Source: DL 78/1987 [corpo] art. 91 n.º 4 (vigor 2007-09-15). Refusing a due oath or undertaking counts as refusing to
testify or to perform the functions. -/
def recusaEquiparada (p : Papel) (idade : Nat) (funcionarioEmFuncoes jaPrestado recusaJurar : Bool) : Bool :=
  deveJurar p idade funcionarioEmFuncoes jaPrestado && recusaJurar

/-! ## CPP 101 — recording and transcription -/

/-- Means used by the clerk. -/
inductive Meio | escritaComum | estenografiaOuOutro | audioOuAudiovisual
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 101 n.ºs 2, 4 (vigor 2013-03-23). Whether the clerk must transcribe: for shorthand,
stenotype and other technical means, in the shortest time possible (no number), the presiding entity checking it before
signing; never for audio or audiovisual recording. -/
def transcricaoObrigatoria : Meio → Bool
  | .estenografiaOuOutro => true
  | .escritaComum | .audioOuAudiovisual => false

/-- Source: DL 78/1987 [corpo] art. 101 n.º 4 (vigor 2013-03-23). Last hour to hand a copy of the recording to a party to the
proceedings that asks for it, 48 hours after the request; none when the secrecy of justice prevents it. -/
def horaLimiteCopia (m : Meio) (sujeitoProcessual impedidoPeloSegredo : Bool) (pedido : Nat) : Option Nat :=
  if m = .audioOuAudiovisual && sujeitoProcessual && !impedidoPeloSegredo then some (pedido + 48) else none

/-- Source: DL 78/1987 [corpo] art. 101 n.ºs 4, 5 (vigor 2013-03-23). On appeal: a copy of the recording goes to the higher
court; the relator may, by reasoned order, ask for the transcription of all or part of the sentence when absolutely
indispensable to the good decision of the case. -/
def noRecurso (m : Meio) (indispensavel despachoFundamentado : Bool) : Bool × Bool :=
  (m = .audioOuAudiovisual, indispensavel && despachoFundamentado)

/-! ## CPP 117 — justifying an absence -/

/-- How the absent person proved the impediment. -/
inductive Prova
  /-- medical certificate stating the impossibility or grave inconvenience of attending, and its probable duration. -/
  | atestado (especificaImpossibilidade indicaDuracao : Bool)
  | outra

/-- An absence. Days are day numbers; `comunicadaNaHora` says that the communication of the day of the act was made by the
appointed hour. -/
structure Falta where
  /-- n.º 1: caused by a fact not imputable to the absent person that prevents attendance. -/
  naoImputavel : Bool
  previsivel : Bool
  diaActo : Nat
  comunicacao : Option Nat
  comunicadaNaHora : Bool
  indicaMotivo : Bool
  indicaLocal : Bool
  indicaDuracao : Bool
  doenca : Bool
  atestadoImpossivel : Bool
  prova : Option (Prova × Nat)
  motivoJustificadoProvaTardia : Bool
  testemunhas : Nat
  advogado : Bool

/-- Source: DL 78/1987 [corpo] art. 117 n.º 2 (vigor 2007-09-15). Time of the communication: five days before the act if the
impossibility is foreseeable; by the appointed day and hour if it is not. -/
def Falta.comunicadaATempo (f : Falta) : Bool :=
  match f.comunicacao with
  | none => false
  | some c =>
    if f.previsivel then decide (c + 5 ≤ f.diaActo)
    else decide (c < f.diaActo) || (c = f.diaActo && f.comunicadaNaHora)

/-- Source: DL 78/1987 [corpo] art. 117 n.º 2 (vigor 2007-09-15). Content of the communication, under penalty of the absence
not being justified: reason, place where the person can be found, foreseeable duration. -/
def Falta.conteudoCompleto (f : Falta) : Bool := f.indicaMotivo && f.indicaLocal && f.indicaDuracao

/-- Source: DL 78/1987 [corpo] art. 117 n.ºs 4, 5 (vigor 2007-09-15). Kind of proof: for illness, a medical certificate with
the required content, or any other means if the certificate is impossible to obtain; otherwise any proof. -/
def Falta.meioIdoneo (f : Falta) : Prova → Bool
  | .atestado impossibilidade duracao => !f.doenca || f.atestadoImpossivel || (impossibilidade && duracao)
  | .outra => !f.doenca || f.atestadoImpossivel

/-- Source: DL 78/1987 [corpo] art. 117 n.º 3 (vigor 2007-09-15). Time of the proof: with the communication; if the impediment
is unforeseeable and was communicated on the day and hour of the act, for a justified reason, up to the third business day
after. -/
def Falta.provaATempo (C : Cal) (f : Falta) : Bool :=
  match f.prova, f.comunicacao with
  | some (p, dia), some c =>
    f.meioIdoneo p &&
      (decide (dia ≤ c) ||
        (!f.previsivel && c = f.diaActo && f.comunicadaNaHora && f.motivoJustificadoProvaTardia &&
          decide (dia ≤ addC C.biz f.diaActo 3)))
  | _, _ => false

/-- Source: DL 78/1987 [corpo] art. 117 n.º 3 (vigor 2007-09-15). No more than three witnesses may be named. The text does not
say what happens to a longer list, so this does not enter `Falta.justificada`. -/
def Falta.testemunhasAdmissiveis (f : Falta) : Bool := decide (f.testemunhas ≤ 3)

/-- Source: DL 78/1987 [corpo] art. 117 n.ºs 1, 2, 3, 8 (vigor 2007-09-15). When the absence is justified. Lawyers are exempt
from the requirements of proof only. -/
def Falta.justificada (C : Cal) (f : Falta) : Bool :=
  f.naoImputavel && f.comunicadaATempo && f.conteudoCompleto && (f.advogado || f.provaATempo C)

/-- Source: DL 78/1987 [corpo] art. 117 n.º 6 (vigor 2007-09-15). When the person cannot attend but can make a statement, it
is taken at the day, hour and place that the judicial authority fixes, hearing the attending doctor if necessary. -/
def declaracaoNoutroLocal (impossivelComparecer impossivelDeclarar : Bool) : Bool :=
  impossivelComparecer && !impossivelDeclarar

/-- A foreseeable impediment that the person learns of less than five days before the act cannot be communicated in time, so
the absence is never justified, whatever the proof, lawyers included. This holds if "previsível" is taken without regard
to the five days. -/
theorem tarde_demais (C : Cal) (f : Falta) (conhecido : Nat) (hp : f.previsivel = true)
    (hk : f.diaActo < conhecido + 5) (hc : ∀ c, f.comunicacao = some c → conhecido ≤ c) :
    f.justificada C = false := by
  have : f.comunicadaATempo = false := by
    unfold Falta.comunicadaATempo
    split
    · rfl
    · rename_i c h
      have := hc c h
      simp [hp]; omega
  simp [Falta.justificada, this]

/-! ## CPP 120 — nullities that must be argued -/

/-- Defects named in CPP 120 n.º 2. -/
inductive Vicio
  /-- a) a form of procedure used when the law requires another; `especialForaDosCasos`: a special form outside its
  cases, which is the irremediable nullity of CPP 119 f). -/
  | formaErrada (especialForaDosCasos : Bool)
  /-- b) absence, for lack of notification, of the assistente or civil parties. -/
  | ausenciaPorFaltaDeNotificacao (comparenciaExigida : Bool)
  /-- c) no interpreter appointed. -/
  | faltaDeInterprete (obrigatorio : Bool)
  /-- d) insufficient inquiry or instruction: a legally mandatory act was not done. -/
  | insuficiencia (actoObrigatorioOmitido : Bool)
  /-- d) later omission of steps that could be thought essential to discover the truth. -/
  | omissaoDeDiligencia (essencial : Bool)
  /-- nullity laid down in another provision, not irremediable. -/
  | cominadaNoutraNorma

/-- Source: DL 78/1987 [corpo] art. 120 n.ºs 1, 2 (vigor 2026-09-01). Whether the defect is a nullity that the interested
persons must argue. -/
def dependeDeArguicao : Vicio → Bool
  | .formaErrada especial => !especial
  | .ausenciaPorFaltaDeNotificacao b | .faltaDeInterprete b | .insuficiencia b | .omissaoDeDiligencia b => b
  | .cominadaNoutraNorma => true

/-- Facts that select the moment for arguing the nullity. -/
structure Nulidade where
  interessadoAssiste : Bool
  faltaNotificacaoAssistentePartes : Bool
  respeitanteAoInquerito : Bool
  respeitanteAInstrucao : Bool
  processoEspecial : Bool
  instrucaoRequerida : Bool

/-- Last moment to argue, by alínea of CPP 120 n.º 3. -/
inductive Momento
  | antesDoFimDoActo
  | cincoDiasAposNotificacaoDaAudiencia
  | noRequerimentoDeInstrucao
  | fimDoPrazoParaRequererInstrucao
  | encerramentoDoDebate
  | inicioDaAudiencia
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 120 n.º 3 (vigor 2026-09-01). Moments that the alíneas a) to e) give for a nullity. In the
special forms there is no instruction (CPP 286 n.º 3), hence no request and no period for it, so c) and d) are applied only to
the ordinary form. -/
def momentos (n : Nulidade) : List Momento :=
  (if n.interessadoAssiste then [.antesDoFimDoActo] else []) ++
  (if n.faltaNotificacaoAssistentePartes then [.cincoDiasAposNotificacaoDaAudiencia] else []) ++
  (if n.respeitanteAoInquerito && !n.processoEspecial then
    [if n.instrucaoRequerida then .noRequerimentoDeInstrucao else .fimDoPrazoParaRequererInstrucao] else []) ++
  (if n.respeitanteAInstrucao && !n.processoEspecial then [.encerramentoDoDebate] else []) ++
  (if n.processoEspecial then [.inicioDaAudiencia] else [])

/-- Days of the case that fix the moments. -/
structure Calendario where
  acto : Nat
  notificacaoDespachoAudiencia : Nat
  requerimentoInstrucao : Nat
  fimPrazoInstrucao : Nat
  encerramentoDebate : Nat
  audiencia : Nat

/-- Source: DL 78/1987 [corpo] art. 120 n.º 3 (vigor 2026-09-01). Last day to argue: for a), the day of the act, before it
ends; for b), five days after the notification of the order that fixes the hearing; for e), right at the start of the
hearing. -/
def ultimoDia (k : Calendario) : Momento → Nat
  | .antesDoFimDoActo => k.acto
  | .cincoDiasAposNotificacaoDaAudiencia => k.notificacaoDespachoAudiencia + 5
  | .noRequerimentoDeInstrucao => k.requerimentoInstrucao
  | .fimDoPrazoParaRequererInstrucao => k.fimPrazoInstrucao
  | .encerramentoDoDebate => k.encerramentoDebate
  | .inicioDaAudiencia => k.audiencia

/-- The list of n.º 3 is not complete: no alínea covers a nullity of the ordinary form outside the inquiry and the
instruction (for example at the trial) in an act that the person did not attend, other than the case of b). The general
period of ten days of CPP 105 n.º 1 then applies. -/
theorem sem_momento_iff (n : Nulidade) :
    momentos n = [] ↔ n.processoEspecial = false ∧ n.interessadoAssiste = false ∧
      n.faltaNotificacaoAssistentePartes = false ∧ n.respeitanteAoInquerito = false ∧
      n.respeitanteAInstrucao = false := by
  obtain ⟨a, b, c, d, e, f⟩ := n
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide

/-- Alíneas a) and c) overlap: for an act of the inquiry that the person attended, one asks for the argument before the act ends
and the other allows it until the end of the period to request the instruction. The text gives no order between them. -/
theorem sobreposicao_a_c (f : Bool) :
    momentos ⟨true, false, true, false, false, f⟩ =
      [.antesDoFimDoActo, if f then .noRequerimentoDeInstrucao else .fimDoPrazoParaRequererInstrucao] := by
  cases f <;> decide

/-! ## CPP 123 — irregularities -/

/-- Source: DL 78/1987 [corpo] art. 123 n.º 1 (vigor 1900-01-01). Whether an irregularity is argued in time: in the act itself if
the person attended; otherwise within the three days after the day on which the person was first notified for any step of
the case or took part in an act of it (`primeiroContacto`; `none` while this has not happened). -/
def irregularidadeATempo (assistiu arguidaNoActo : Bool) (primeiroContacto : Option Nat) (dia : Nat) : Bool :=
  if assistiu then arguidaNoActo
  else match primeiroContacto with
    | none => true
    | some c => decide (dia ≤ c + 3)

/-- Source: DL 78/1987 [corpo] art. 123 n.º 1 (vigor 1900-01-01). What falls: the act itself and the later steps that the
irregularity can affect, only if argued in time by an interested person. -/
def invalido (arguidaATempo proprioActo termoSubsequente podeAfectar : Bool) : Bool :=
  arguidaATempo && (proprioActo || (termoSubsequente && podeAfectar))

/-- Source: DL 78/1987 [corpo] art. 123 n.º 2 (vigor 1900-01-01). Repair on the court's own motion, when the irregularity becomes
known, if it can affect the value of the act: no argument and no period needed. -/
def reparacaoOficiosa (conhecida podeAfectarValor : Bool) : Bool := conhecida && podeAfectarValor

/-! ## CPP 131 and 134 — witnesses -/

/-- Source: DL 78/1987 [corpo] art. 131 n.º 1 (vigor 2019-02-10). Capacity to testify: mental aptitude to testify about the
facts to be proved, with no minimum age; who has it can refuse only in the cases that the law provides. -/
def deveDepor (aptidaoMental recusaPrevistaNaLei : Bool) : Bool := aptidaoMental && !recusaPrevistaNaLei

/-- Source: DL 78/1987 [corpo] art. 131 n.º 2 (vigor 2019-02-10). The judicial authority checks physical or mental aptitude
when needed to assess credibility and possible without delaying the normal course of the case. -/
def verificaAptidao (necessaria semRetardamento : Bool) : Bool := necessaria && semRetardamento

/-- Source: DL 78/1987 [corpo] art. 131 n.ºs 3, 4 (vigor 2019-02-10). An expert examination of the personality is possible for a
witness under 18 in crimes against the sexual freedom and self-determination of minors. Ordered before the testimony, it
does not prevent it. -/
def periciaPersonalidade (idade : Nat) (crimeSexualContraMenores : Bool) : Bool :=
  decide (idade < 18) && crimeSexualContraMenores

/-- Relation of the witness to the arguido. -/
inductive Relacao
  | descendente | ascendente | irmao | adoptante | adoptado | conjuge
  | afim (grau : Nat)
  | exConjuge
  /-- living, or having lived, with the arguido in conditions like those of spouses, of either sex. -/
  | uniao
  /-- c) member of the organ of an accused legal person or equivalent entity. -/
  | membroDeOrgao (representaNoProcesso : Bool)
  | outra

/-- Source: DL 78/1987 [corpo] art. 134 n.º 1 (vigor 2022-03-21). Who may refuse to testify. For former spouses and present or
past partners, only about facts that took place during the marriage or the cohabitation. -/
def podeRecusar (r : Relacao) (factoDuranteCasamentoOuCoabitacao : Bool) : Bool :=
  match r with
  | .descendente | .ascendente | .irmao | .adoptante | .adoptado | .conjuge => true
  | .afim g => decide (g ≤ 2)
  | .exConjuge | .uniao => factoDuranteCasamentoOuCoabitacao
  | .membroDeOrgao representa => !representa
  | .outra => false

/-- Source: DL 78/1987 [corpo] art. 134 n.º 2 (vigor 2022-03-21). The entity that takes the testimony must warn these persons of
the right to refuse, under penalty of nullity. -/
def depoimentoNulo (r : Relacao) (facto advertido : Bool) : Bool := podeRecusar r facto && !advertido

/-- Present partners are treated as former spouses, not as spouses: the two differ exactly for facts before the
cohabitation. -/
theorem uniao_vs_conjuge (f : Bool) : podeRecusar .uniao f ≠ podeRecusar .conjuge f ↔ f = false := by
  cases f <;> decide

/-- A child under 16 with mental aptitude must testify, but without an oath: capacity has no age limit and the oath starts at
16. -/
theorem menor_depoe_sem_juramento (idade : Nat) (fase : Bool) (h : idade < 16) :
    deveDepor true false = true ∧ deveJurar .testemunha idade false fase = false := by
  refine ⟨by decide, ?_⟩
  have : ¬ 16 ≤ idade := by omega
  simp [deveJurar, this]

/-! ## CPP 141 — first judicial interrogation -/

/-- Source: DL 78/1987 [corpo] art. 141 n.º 1 (vigor 2013-03-23). An arrested arguido who is not to be tried at once is
interrogated by the juiz de instrução at most 48 hours after the arrest, as soon as presented with the detailed reasons of the
arrest and the evidence for it. -/
def interrogatorioATempo (julgadoDeImediato : Bool) (detencao interrogatorio : Nat) : Bool :=
  julgadoDeImediato || decide (interrogatorio ≤ detencao + 48)

/-- Source: DL 78/1987 [corpo] art. 254 n.º 1 a) (vigor 1998-09-15). The arrest serves to present the person to the judge within 48
hours. -/
def apresentacaoATempo (detencao apresentacao : Nat) : Bool := decide (apresentacao ≤ detencao + 48)

/-- The two rules measure different events: interrogation in time implies presentation in time, but a person presented up to
the 48th hour and interrogated after it satisfies only CPP 254. -/
theorem prazo141_vs_254 (d a i : Nat) (h : a ≤ i) :
    (interrogatorioATempo false d i = true → apresentacaoATempo d a = true) ∧
      (apresentacaoATempo d a = true ∧ interrogatorioATempo false d i = false ↔ a ≤ d + 48 ∧ d + 48 < i) := by
  simp [interrogatorioATempo, apresentacaoATempo]; omega

/-- Persons who could be in the room. -/
inductive Presente | juiz | ministerioPublico | defensor | funcionarioDeJustica | guarda | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 141 n.º 2 (vigor 2013-03-23). Who may be present: the judge, who alone interrogates, the
Ministério Público, the defender and the clerk; a guard only if safety requires the person to be kept in sight. -/
def presencaAdmitida (segurancaExigeGuarda : Bool) : Presente → Bool
  | .juiz | .ministerioPublico | .defensor | .funcionarioDeJustica => true
  | .guarda => segurancaExigeGuarda
  | .outro => false

/-- Source: DL 78/1987 [corpo] art. 141 n.º 3 (vigor 2013-03-23). Not answering, or answering falsely, the questions on identity
(name, parents, place and date of birth, civil status, occupation, residence, workplace) may bring criminal liability, of which
the arguido must be warned. On the facts there is the right to silence (n.º 4 b)). -/
def podeResponderPenalmente (perguntaDeIdentificacao naoRespondeuOuMentiu : Bool) : Bool :=
  perguntaDeIdentificacao && naoRespondeuOuMentiu

/-- Information that the judge gives, by alínea of n.º 4. -/
inductive Informacao | direitos | usoDasDeclaracoes | motivosDetencao | factosImputados | elementosDoProcesso
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 141 n.º 4 (vigor 2013-03-23). What the judge must communicate: a) to d) always; e) the elements
that support the facts, unless this endangers the investigation, hampers the discovery of the truth or creates danger to the
life, physical or mental integrity or freedom of participants or victims. -/
def informacaoDevida (poeEmCausaInvestigacao dificultaVerdade criaPerigo : Bool) : Informacao → Bool
  | .elementosDoProcesso => !poeEmCausaInvestigacao && !dificultaVerdade && !criaPerigo
  | _ => true

/-- Source: DL 78/1987 [corpo] art. 141 n.º 4 (vigor 2013-03-23). Which information must appear in the auto: all except a). -/
def constaDoAuto (i : Informacao) : Bool := i != .direitos

/-- Source: DL 78/1987 [corpo] art. 141 n.º 4 b) (vigor 2013-03-23). Statements of an arguido who, informed, does not stay silent may
be used in the case, even if the trial is held in absence or the arguido is silent there, subject to the free assessment of
the evidence. -/
def declaracoesUtilizaveis (informado exerceuSilencio : Bool) : Bool := informado && !exerceuSilencio

/-- Source: DL 78/1987 [corpo] art. 141 n.º 7 (vigor 2013-03-23). Means of documenting: audio or audiovisual as a rule; others only
when those are not available, which the auto must state. By n.º 9 the rules of CPP 101 apply, with the copy in 48 hours. -/
def documentacaoRegular (m : Meio) (audioDisponivel constaIndisponibilidade : Bool) : Bool :=
  m = .audioOuAudiovisual || (!audioDisponivel && constaIndisponibilidade)

/-- Source: DL 78/1987 [corpo] art. 141 n.º 6 (vigor 2013-03-23). Ministério Público and defender do not interfere during the
interrogation (they may argue nullities, and the judge may let them ask for clarifications); after it they may ask for questions,
put only if the judge finds them relevant, by a decision without appeal. -/
def perguntaFormulada (findoInterrogatorio requerida juizConsideraRelevante : Bool) : Bool :=
  findoInterrogatorio && requerida && juizConsideraRelevante

/-! ## CPP 154, 156, 157 — expert evidence -/

/-- Judicial authority that signs the order. -/
inductive Autor | juiz | ministerioPublico
  deriving DecidableEq

/-- Order for an expert examination. -/
structure DespachoPericia where
  autor : Autor
  indicaObjecto : Bool
  indicaQuesitos : Bool
  indicaInstituicaoOuPeritos : Bool
  /-- physical or mental characteristics of a person. -/
  sobreCaracteristicasPessoais : Bool
  consentimento : Bool

/-- Source: DL 78/1987 [corpo] art. 154 n.º 1 (vigor 2013-03-23). Contents of the order: object, questions, and the institution,
laboratory or names of the experts. -/
def DespachoPericia.completo (d : DespachoPericia) : Bool :=
  d.indicaObjecto && d.indicaQuesitos && d.indicaInstituicaoOuPeritos

/-- Source: DL 78/1987 [corpo] art. 154 n.ºs 1, 2 (vigor 2013-03-23). Whether a paragraph provides for the order of the examination:
n.º 1 does; n.º 2 is about passing to the experts the relevant information and its updates (with new questions if the object
changes). -/
def numeroPreveDespacho (n : Nat) : Bool := n == 1

/-- Source: DL 78/1987 [corpo] art. 154 n.º 3 (vigor 2013-03-23). Competence for the order, `n` being the paragraph to which "o despacho
previsto no número anterior" points: the judge, who weighs the need for the examination against personal integrity and privacy, when
it is about physical or mental characteristics of a person who did not consent. -/
def DespachoPericia.competente (n : Nat) (d : DespachoPericia) : Bool :=
  !(numeroPreveDespacho n && d.sobreCaracteristicasPessoais && !d.consentimento) || d.autor = .juiz

/-- Finding. Taken literally (n.º 2) the reservation to the judge is empty; read as n.º 1 it works. The readings differ exactly for
an examination of a person who did not consent ordered by the Ministério Público. -/
theorem despacho154_leituras (d : DespachoPericia) :
    d.competente 2 = true ∧
      (d.competente 1 = false ↔
        d.sobreCaracteristicasPessoais = true ∧ d.consentimento = false ∧ d.autor = .ministerioPublico) := by
  obtain ⟨a, _, _, _, s, c⟩ := d
  cases a <;> cases s <;> cases c <;> simp [DespachoPericia.competente, numeroPreveDespacho]

/-- Who is notified of the order. -/
inductive Notificado | ministerioPublico | arguido | assistente | partesCivis
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 154 n.ºs 4, 5 (vigor 2013-03-23). Last day to notify the order: three days before the examination, to
the Ministério Público when it is not the author, the arguido, the assistente and the civil parties. No notice in the inquiry when
there are reasons to believe that knowledge by the arguido, assistente or civil parties could harm its purposes, nor in urgency or
danger in delay. -/
def ultimoDiaNotificarPericia (autor : Autor) (inquerito prejudicaInquerito urgenciaOuPerigo : Bool) (diaPericia : Int)
    (n : Notificado) : Option Int :=
  if (inquerito && prejudicaInquerito) || urgenciaOuPerigo then none
  else if n = .ministerioPublico && autor = .ministerioPublico then none
  else some (diaPericia - 3)

/-- Source: DL 78/1987 [corpo] art. 156 n.º 2 (vigor 2013-03-23). Presence of the arguido and the assistente at the examination: if the
authority that ordered it allows, unless the examination may offend modesty. The authority attends whenever possible and
convenient. -/
def presencaNaPericia (permitida ofendePudor : Bool) : Bool := permitida && !ofendePudor

/-- Source: DL 78/1987 [corpo] art. 156 n.ºs 3, 4 (vigor 2013-03-23). Last day to provide the steps or clarifications that the experts must
request when the order lacks an element of CPP 154 n.º 1: five days after the request. When the order is complete a request is
optional and has no period here (`none`). -/
def ultimoDiaEsclarecimentos (d : DespachoPericia) (pedidoDosPeritos : Nat) : Option Nat :=
  if d.completo then none else some (pedidoDosPeritos + 5)

/-- Source: DL 78/1987 [corpo] art. 156 n.º 5 (vigor 2013-03-23). Elements learned by the expert are used only within the object and purposes
of the examination. -/
def usoPeloPerito (dentroDoObjecto dentroDasFinalidades : Bool) : Bool := dentroDoObjecto && dentroDasFinalidades

/-- Source: DL 78/1987 [corpo] art. 156 n.º 6 (vigor 2013-03-23). Examinations of CPP 154 n.º 3 are made by a doctor or another legally
authorised person and cannot endanger the health of the person. -/
def periciaPessoalAdmissivel (medicoOuAutorizado perigoParaSaude : Bool) : Bool := medicoOuAutorizado && !perigoParaSaude

/-- Where a blood or body-cell sample is to be used. -/
inductive UsoAmostra | processoEmCurso | outroProcesso (jaInstaurado : Bool) | foraDeProcesso

/-- Source: DL 78/1987 [corpo] art. 156 n.º 7 (vigor 2013-03-23). Blood and cell samples and their analyses serve only the current case or another
one already started, and while necessary; when no longer necessary they are destroyed, by order of the judge. -/
def usoAmostraAdmitido (aindaNecessaria : Bool) : UsoAmostra → Bool
  | .processoEmCurso => aindaNecessaria
  | .outroProcesso ja => aindaNecessaria && ja
  | .foraDeProcesso => false

/-- Term for the report. -/
inductive Relatorio
  /-- n.º 2: drawn up right after the examination. -/
  | imediato
  /-- n.º 3: term fixed in days, with an extension (0 if none). -/
  | comPrazo (dias prorrogacao : Nat) (especialComplexidade pedidoFundamentado : Bool)
  /-- n.º 4: authorised up to the opening of the hearing. -/
  | ateAudiencia (indispensavelParaAcusacaoOuPronuncia autorizado : Bool)

/-- Source: DL 78/1987 [corpo] art. 157 n.ºs 2, 3, 4 (vigor 2007-09-15). Whether the term is lawful: at most 60 days, plus at most 30 in cases of
special complexity at the reasoned request of the experts; up to the opening of the hearing if the authority allows and the results are
not indispensable to decide on the accusation or the pronúncia. -/
def Relatorio.valido : Relatorio → Bool
  | .imediato => true
  | .comPrazo d p complexo pedido => decide (d ≤ 60) && (p = 0 || (decide (p ≤ 30) && complexo && pedido))
  | .ateAudiencia indispensavel autorizado => !indispensavel && autorizado

/-- Source: DL 78/1987 [corpo] art. 157 n.ºs 2, 3, 4 (vigor 2007-09-15). Last day to present the report of an examination that ended on day `fim`,
the hearing opening on day `audiencia`. -/
def Relatorio.ultimoDia (fim audiencia : Nat) : Relatorio → Nat
  | .imediato => fim
  | .comPrazo d p _ _ => fim + d + p
  | .ateAudiencia _ _ => audiencia

/-- A report needed for the accusation or the pronúncia comes at most 90 days after the examination, and at most 60 without
special complexity; a longer wait is possible only under n.º 4. -/
theorem relatorio_max (fim aud : Nat) (r : Relatorio) (h : r.valido = true) (hl : fim + 60 < r.ultimoDia fim aud) :
    (r.ultimoDia fim aud ≤ fim + 90 ∧ ∃ d p, r = .comPrazo d p true true) ∨ r = .ateAudiencia false true := by
  cases r with
  | imediato => simp only [Relatorio.ultimoDia] at hl; omega
  | comPrazo d p c q =>
    left
    simp [Relatorio.valido, Relatorio.ultimoDia] at h hl ⊢
    obtain ⟨h1, h2⟩ := h
    rcases h2 with h2 | ⟨⟨h2, h3⟩, h4⟩
    · omega
    · exact ⟨by omega, h3, h4⟩
  | ateAudiencia i a => right; simp [Relatorio.valido] at h; simp [h]

/-- Kinds of examination by several experts. -/
inductive TipoPericia | simples | interdisciplinar | colegial
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 157 n.º 5 (vigor 2007-09-15). Whether each expert presents a separate report: with more than one expert, when
they disagree or the examination is interdisciplinary; a collegial one may instead have a winning and a losing opinion. -/
def relatoriosSeparados (peritos : Nat) (t : TipoPericia) (discordancia opiniaoVencidaNoMesmoRelatorio : Bool) : Bool :=
  decide (1 < peritos) &&
    match t with
    | .simples => discordancia
    | .interdisciplinar => true
    | .colegial => discordancia && !opiniaoVencidaNoMesmoRelatorio

/-! ## CPP 165 — documents -/

inductive Altura | inqueritoOuInstrucao | ateEncerramentoAudiencia | depoisDoEncerramento
  deriving DecidableEq

/-- What is joined to the file: a document, or an opinion of lawyers, jurists or technicians. -/
inductive Junto | documento | parecer
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 165 n.ºs 1, 3 (vigor 1900-01-01). When a document may be joined: during the inquiry or the instruction and, if
that was not possible, until the hearing closes; opinions, always until the hearing closes. -/
def juncaoATempo (j : Junto) (possivelAntes : Bool) : Altura → Bool
  | .inqueritoOuInstrucao => true
  | .ateEncerramentoAudiencia => j = .parecer || !possivelAntes
  | .depoisDoEncerramento => false

/-- Source: DL 78/1987 [corpo] art. 165 n.ºs 2, 3 (vigor 1900-01-01). The other side can always answer; the term that the court may grant for it is at
most eight days. -/
def prazoContraditorioValido (dias : Nat) : Bool := decide (dias ≤ 8)

/-! ## CPP 243, 245, 248 — transmission of the report of a crime -/

inductive Entidade | autoridadeJudiciaria | orgaoPoliciaCriminal | outraEntidadePolicial | outra
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 243 n.º 1 (vigor 2007-09-15). Duty to draw up an auto de notícia: a judicial authority, a criminal police body or
another police entity that witnesses a crime of mandatory report. -/
def deveLevantarAuto (e : Entidade) (presenciou denunciaObrigatoria : Bool) : Bool :=
  e != .outra && presenciou && denunciaObrigatoria

/-- Source: DL 78/1987 [corpo] art. 243 n.ºs 1, 2 (vigor 2007-09-15). Required contents and signatures: a) facts; b) day, hour, place and
circumstances; c) what could be found about the identity of agents and victims and the known evidence; signed by who drew it up and who
ordered it. -/
def autoRegular (factos diaHoraLocalCircunstancias identificacaoEProva assinadoPorQuemLevantou assinadoPorQuemMandou : Bool) :
    Bool :=
  factos && diaHoraLocalCircunstancias && identificacaoEProva && assinadoPorQuemLevantou && assinadoPorQuemMandou

/-- Source: DL 78/1987 [corpo] art. 243 n.º 3 (vigor 2007-09-15). Last day to send the auto, drawn up on day `levantado`, to the Ministério
Público: as soon as possible and never more than 10 days. It counts as a report of the crime. By n.º 4 one auto may serve connected
crimes. -/
def ultimoDiaRemeterAuto (levantado : Nat) : Nat := levantado + 10

/-- Source: DL 78/1987 [corpo] art. 245 (vigor 2007-09-15). Last day to transmit to the Ministério Público a report made on day `denuncia` to another
entity: as soon as possible and never more than 10 days; nothing to transmit if it was made to the Ministério Público. -/
def ultimoDiaTransmitirDenuncia (feitaAoMP : Bool) (denuncia : Nat) : Option Nat :=
  if feitaAoMP then none else some (denuncia + 10)

/-- Source: DL 78/1987 [corpo] art. 248 n.ºs 1, 2 (vigor 2007-09-15). Last day for the criminal police body to transmit the news of a crime, known by
itself or by report on day `noticia`: never more than 10 days, also when the news is manifestly unfounded. -/
def ultimoDiaComunicarCrime (noticia : Nat) (_manifestamenteInfundada : Bool) : Nat := noticia + 10

/-- Source: DL 78/1987 [corpo] art. 248 n.º 3 (vigor 2007-09-15). Whether the transmission may use any available means of communication: in urgency. With
`literal`, "a transmissão a que se refere o número anterior" is that of n.º 2, of manifestly unfounded news; otherwise that of n.º 1. -/
def qualquerMeio (literal urgente infundada : Bool) : Bool := urgente && (!literal || infundada)

/-- Source: DL 78/1987 [corpo] art. 248 n.º 3 (vigor 2007-09-15). An oral communication must be followed by a written one. -/
def deveSeguirEscrito (comunicacaoOral : Bool) : Bool := comunicacaoOral

/-- Finding. The two readings of n.º 3 differ exactly for urgent news that is not manifestly unfounded: literally, only there is the urgent
channel denied. -/
theorem urgencia248_leituras (u i : Bool) :
    qualquerMeio true u i ≠ qualquerMeio false u i ↔ u = true ∧ i = false := by
  cases u <;> cases i <;> decide

/-! ## CPP 250 — identification of a suspect -/

/-- Grounds of suspicion. -/
inductive Suspeita
  | praticaDeCrimes | extradicaoOuExpulsaoPendente | entradaOuPermanenciaIrregular | mandadoDeDetencao

/-- Source: DL 78/1987 [corpo] art. 250 n.ºs 1, 2 (vigor 1999-01-01). When the police may identify a person: found in a place that is public, open to the
public or under police surveillance, well-founded suspicion on one of the listed grounds, and after proving their own capacity, stating the
circumstances that ground the duty and the ways of identification. -/
def identificacaoLegitima (lugarPublicoAbertoOuVigiado : Bool) (suspeitaFundada : Option Suspeita)
    (provouQualidade comunicouCircunstancias indicouMeios : Bool) : Bool :=
  lugarPublicoAbertoOuVigiado && suspeitaFundada.isSome && provouQualidade && comunicouCircunstancias && indicouMeios

inductive Documento
  | bilheteIdentidade | passaporte | tituloResidencia | substitutoDoPassaporte
  /-- n.º 4: original or certified copy with full name, signature and photograph? -/
  | outro (originalOuCopiaAutenticada nomeAssinaturaFotografia : Bool)

/-- Source: DL 78/1987 [corpo] art. 250 n.º 3 (vigor 1999-01-01). Documents of first choice: identity card or passport for Portuguese citizens;
residence title, identity card, passport or its substitute for foreigners. -/
def documentoPrincipal (portugues : Bool) : Documento → Bool
  | .bilheteIdentidade | .passaporte => true
  | .tituloResidencia | .substitutoDoPassaporte => !portugues
  | .outro _ _ => false

/-- Source: DL 78/1987 [corpo] art. 250 n.ºs 3, 4 (vigor 1999-01-01). Identification by document: one of n.º 3 or, only when none of those can be presented (`impossivelApresentarPrincipal`), an original
or certified copy with full name, signature and photograph. -/
def identificaPorDocumento (portugues impossivelApresentarPrincipal : Bool) (d : Documento) : Bool :=
  documentoPrincipal portugues d ||
    match d with
    | .outro original conteudo => impossivelApresentarPrincipal && original && conteudo
    | _ => false

/-- Ways of identification for a person without any identification document. -/
inductive MeioSubsidiario
  /-- a) contact with a person who brings the documents. -/
  | pessoaTrazDocumentos
  /-- b) going, with the police, to where the documents are. -/
  | deslocacaoAcompanhada
  /-- c) recognition by a person who vouches for the data. -/
  | reconhecimento (reconhecedorIdentificadoPorDocumento garanteDados : Bool)

/-- Source: DL 78/1987 [corpo] art. 250 n.º 5 (vigor 1999-01-01). Ways open to a suspect without any identification document; in c) the other person must
be identified under n.º 3 or n.º 4. -/
def meioSubsidiarioValido (portadorDeDocumento : Bool) : MeioSubsidiario → Bool
  | .pessoaTrazDocumentos | .deslocacaoAcompanhada => !portadorDeDocumento
  | .reconhecimento identificado garante => !portadorDeDocumento && identificado && garante

/-- Source: DL 78/1987 [corpo] art. 250 n.º 6 (vigor 1999-01-01). Holding at the nearest police station at hour `h`, having entered at hour `entrada`: only if
identification under n.ºs 3, 4 and 5 is impossible, for the time strictly indispensable and never more than six hours. Fingerprints,
photographs and the like are taken only in case of need. -/
def retencaoLegitima (legitima impossivelPor3a5 aindaIndispensavel : Bool) (entrada h : Nat) : Bool :=
  legitima && impossivelPor3a5 && aindaIndispensavel && decide (entrada ≤ h) && decide (h ≤ entrada + 6)

/-- Source: DL 78/1987 [corpo] art. 250 n.º 7 (vigor 1999-01-01). The acts at the station are always put in an auto; the identification evidence is
destroyed, in the presence of the person, if the person asks and the suspicion is not confirmed. -/
def destruirProvas (pedidoDoIdentificando suspeitaConfirmada : Bool) : Bool := pedidoDoIdentificando && !suspeitaConfirmada

/-- Source: DL 78/1987 [corpo] art. 250 n.ºs 8, 9 (vigor 1999-01-01). What the police may ask of any useful person and of the suspect (for the suspect, subject to
CPP 59): information on a crime and on evidence that could be lost. And the person being identified may always contact someone
trusted. The pair is (request allowed, contact allowed). -/
def informacoesEContacto (pessoaUtil suspeito regras59Respeitadas identificando : Bool) : Bool × Bool :=
  ((pessoaUtil && !suspeito) || (suspeito && regras59Respeitadas), identificando)

/-! ## CPP 252 and 252-A — correspondence and cell location -/

/-- Source: DL 78/1987 [corpo] art. 252 n.ºs 1, 2 (vigor 1900-01-01). Whether the police may open what was seized. Correspondence goes intact to the judge; a
closed parcel or valuables may be opened at once only with the authorisation of the judge, informed by the fastest means, when there is
good reason to believe that it holds information useful to the investigation that may be lost by delay. -/
def aberturaImediata (encomendaOuValorFechado fundadasRazoes perdaEmCasoDeDemora juizAutoriza : Bool) : Bool :=
  encomendaOuValorFechado && fundadasRazoes && perdaEmCasoDeDemora && juizAutoriza

/-- Source: DL 78/1987 [corpo] art. 252 n.º 3 (vigor 1900-01-01). Whether correspondence stopped by the police at hour `ordem` in the post or telecommunications
station is still held at hour `t`: the reasons of n.º 2 exist, and within 48 hours the judge confirms by reasoned order
(`convalidacao`), or else it is sent to the addressee. -/
def remessaSuspensa (razoes : Bool) (ordem : Nat) (convalidacao : Option Nat) (t : Nat) : Bool :=
  razoes && decide (ordem ≤ t) &&
    (decide (t ≤ ordem + 48) || convalidacao.any fun c => decide (c ≤ ordem + 48))

/-- After 48 hours without confirmation, or with one given late, the correspondence is never held. -/
theorem remessa_sem_convalidacao (r : Bool) (o t : Nat) (c : Option Nat) (ht : o + 48 < t)
    (hc : ∀ k, c = some k → o + 48 < k) : remessaSuspensa r o c t = false := by
  have h : ¬ t ≤ o + 48 := by omega
  cases c with
  | none => simp [remessaSuspensa, h]
  | some k =>
    have := hc k rfl
    have h2 : ¬ k ≤ o + 48 := by omega
    simp [remessaSuspensa, h, h2]

/-- Source: DL 78/1987 [corpo] art. 252-A n.º 1 (vigor 2007-09-15). Judicial authorities and criminal police authorities may get cell location data when
necessary to avert danger to life or of grave harm to physical integrity. -/
def podeObterLocalizacao (_a : Autoridade) (necessariaContraPerigoVidaOuIntegridadeGrave : Bool) : Bool :=
  necessariaContraPerigoVidaOuIntegridadeGrave

/-- Judge who receives the communication. -/
inductive Destinatario | juizDoProcesso | juizDaSedeDaEntidadeCompetente
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 252-A n.ºs 2, 3 (vigor 2007-09-15). To whom the collection is communicated: the judge, if it concerns a case in progress;
otherwise the judge of the seat of the entity competent for the criminal investigation. -/
def destinatario (processoEmCurso : Bool) : Destinatario :=
  if processoEmCurso then .juizDoProcesso else .juizDaSedeDaEntidadeCompetente

/-- Source: DL 78/1987 [corpo] art. 252-A n.ºs 2, 3 (vigor 2007-09-15). Maximum hours for the communication: 48 with a case in progress. Without one, n.º 3 says
only "a comunicação deve ser dirigida ao juiz": with `mesmoPrazo` the 48 hours apply too, otherwise n.º 3 sets no number. -/
def horasComunicacao (mesmoPrazo processoEmCurso : Bool) : Option Nat :=
  if processoEmCurso || mesmoPrazo then some 48 else none

/-- Source: DL 78/1987 [corpo] art. 252-A n.º 4 (vigor 2007-09-15). Nullity of the collection: the conditions of n.º 1 are missing, or the communication was not
made, went to the wrong judge or came too late. `comunicacao` gives the judge and the hours elapsed. -/
def localizacaoNula (mesmoPrazo processoEmCurso : Bool) (pressupostos : Bool)
    (comunicacao : Option (Destinatario × Nat)) : Bool :=
  !pressupostos ||
    match comunicacao with
    | none => true
    | some (j, h) => j != destinatario processoEmCurso ||
        (horasComunicacao mesmoPrazo processoEmCurso).any fun m => decide (m < h)

/-- The two readings of n.º 3 differ exactly when there is no case in progress and an otherwise regular communication took more than 48
hours: null under one, valid under the other. -/
theorem localizacao_leituras (curso : Bool) (j : Destinatario) (h : Nat) :
    localizacaoNula true curso true (some (j, h)) ≠ localizacaoNula false curso true (some (j, h)) ↔
      curso = false ∧ j = .juizDaSedeDaEntidadeCompetente ∧ 48 < h := by
  cases curso <;> cases j <;> simp [localizacaoNula, destinatario, horasComunicacao]

/-! ## CPP 268 — acts of the juiz de instrução in the inquiry -/

/-- Grounds in n.º 1 e) for declaring the loss of seized goods. -/
structure PerdaDeBens where
  inqueritoArquivado : Bool
  processoAutonomoInstaurado : Bool
  pessoasNaoIdentificadas : Bool
  renunciaramAOpor : Bool
  valorDiminuto : Bool
  /-- CPP 186 n.º 3: goods not collected within 60 days of the notice. -/
  nosTermosDo186n3 : Bool

inductive ActoInquerito
  | primeiroInterrogatorio
  /-- `tir`: termo de identidade e residência (CPP 196). -/
  | medidaCoaccaoOuGarantia (tir : Bool)
  /-- lawyer's office, doctor's office or bank, under CPP 177 n.º 5, 180 n.º 1, 181. -/
  | buscaEscritorioConsultorioBanco
  | primeiroConhecimentoCorrespondencia
  | perda (p : PerdaDeBens)
  | outroReservadoPorLei
  | outro

/-- Source: DL 78/1987 [corpo] art. 268 n.º 1 (vigor 2026-09-01). Acts of the inquiry that only the juiz de instrução may do. The termo de identidade e residência
is the exception in b): the Ministério Público may apply it. -/
def exclusivoDoJuiz : ActoInquerito → Bool
  | .primeiroInterrogatorio | .buscaEscritorioConsultorioBanco | .primeiroConhecimentoCorrespondencia
  | .perda _ | .outroReservadoPorLei => true
  | .medidaCoaccaoOuGarantia tir => !tir
  | .outro => false

/-- Source: DL 78/1987 [corpo] art. 268 n.º 1 e) (vigor 2026-09-01). When the loss to the State may be declared, with express mention of the legal provisions: the inquiry
was closed without accusation and no autonomous proceedings were started because the affected persons could not be identified, waived
opposition or the goods are of small value; or under CPP 186 n.º 3 (read as a separate case). -/
def PerdaDeBens.admissivel (p : PerdaDeBens) : Bool :=
  (p.inqueritoArquivado && !p.processoAutonomoInstaurado &&
    (p.pessoasNaoIdentificadas || p.renunciaramAOpor || p.valorDiminuto)) || p.nosTermosDo186n3

inductive Requerente268 | ministerioPublico | autoridadePoliciaCriminal | arguido | assistente | outro
  deriving DecidableEq

/-- Source: DL 78/1987 [corpo] art. 268 n.º 2 (vigor 2026-09-01). Who may ask the judge for the acts of n.º 1: the Ministério Público, the arguido, the assistente and, in urgency or
danger in delay, the criminal police authority. -/
def podeRequerer268 (urgenciaOuPerigo : Bool) : Requerente268 → Bool
  | .ministerioPublico | .arguido | .assistente => true
  | .autoridadePoliciaCriminal => urgenciaOuPerigo
  | .outro => false

/-- Source: DL 78/1987 [corpo] art. 268 n.º 3 (vigor 2026-09-01). Requests of the Ministério Público and of the criminal police authority need no formalities. -/
def semFormalidades : Requerente268 → Bool
  | .ministerioPublico | .autoridadePoliciaCriminal => true
  | _ => false

/-- Source: DL 78/1987 [corpo] art. 268 n.º 4 (vigor 2026-09-01). Last hour for the judge to decide: 24 hours after the request, on the information sent with it; the file itself is
called for only if the judge finds it indispensable. -/
def horaLimiteDecisao (requerimento : Nat) : Nat := requerimento + 24

/-! ## CPP 272 — interrogation as arguido and notice -/

/-- Source: DL 78/1987 [corpo] art. 272 n.º 1 (vigor 2007-09-15). Duty to interrogate as arguido a determined person against whom the inquiry runs with well-founded suspicion, unless
the person cannot be notified. -/
def interrogatorioObrigatorio (pessoaDeterminada suspeitaFundada notificacaoPossivel : Bool) : Bool :=
  pessoaDeterminada && suspeitaFundada && notificacaoPossivel

/-- Situation of a step (interrogation, confrontation or recognition) conducted by the Ministério Público with the arguido. -/
structure Diligencia where
  arguidoPreso : Bool
  interrogatorioDo143 : Bool
  extremaUrgencia : Bool
  receioParaMeiosDeProva : Bool
  arguidoPrescinde : Bool

/-- Source: DL 78/1987 [corpo] art. 272 n.º 3 b) (vigor 2007-09-15). Cases without the 24 hours: the interrogation of CPP 143; extreme urgency with good reason to fear that delay harms the
securing of evidence; waiver by the arguido. -/
def Diligencia.semAntecedencia (d : Diligencia) : Bool :=
  d.interrogatorioDo143 || (d.extremaUrgencia && d.receioParaMeiosDeProva) || d.arguidoPrescinde

/-- Source: DL 78/1987 [corpo] art. 272 n.ºs 2, 3 (vigor 2007-09-15). Minimum notice, in hours, to the arguido of the day, hour and place: 24, but optional if the arguido is in prison (a) and none in the
cases of b). -/
def Diligencia.horasArguido (d : Diligencia) : Nat := if d.arguidoPreso || d.semAntecedencia then 0 else 24

/-- Source: DL 78/1987 [corpo] art. 272 n.º 4 (vigor 2007-09-15). Minimum notice, in hours, to the defender, if there is one: 24, except in the cases of n.º 3 b) (not that of a)). -/
def Diligencia.horasDefensor (d : Diligencia) : Nat := if d.semAntecedencia then 0 else 24

/-- The notice to the defender is never shorter than that of the arguido, and is longer exactly when the arguido is in prison and
no case of n.º 3 b) applies. -/
theorem defensor_vs_arguido (d : Diligencia) :
    d.horasArguido ≤ d.horasDefensor ∧
      (d.horasArguido < d.horasDefensor ↔ d.arguidoPreso = true ∧ d.semAntecedencia = false) := by
  unfold Diligencia.horasArguido Diligencia.horasDefensor
  cases d.arguidoPreso <;> cases d.semAntecedencia <;> decide

/-- A waiver by the arguido alone also removes the 24 hours of the defender, who has no say: n.º 4 excepts all of n.º 3 b). -/
theorem renuncia_do_arguido_vincula_defensor (d : Diligencia) (h : d.arguidoPrescinde = true) : d.horasDefensor = 0 := by
  simp [Diligencia.horasDefensor, Diligencia.semAntecedencia, h]

end Law.Acts.DL_78_1987.P002
