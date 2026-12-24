import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 19/2012 (Lei da Concorrência) — batch 002: inspections, leniency procedure, appeals

## Formalized
Arts. 64 (inspections: notice, powers, credential), 66 (regulations: public discussion), 76 (who may seek immunity or
reduction), 79 (individuals), 80-A (the leniency application), 80-B (summary application), 80-C (immunity procedure),
80-D (reduction procedure), 80-E (summary application procedure), 81 (confidentiality), 85 (appeal of interlocutory
decisions), 86-A (reaction in searches), 87 (appeal of the final decision), 88 (full jurisdiction), 89 (appeal of the
court decision), 89-A (execution), 101 (entry into force).

## Modelling choices
* "Dias úteis" are counted with `Law.Prazos.addC Law.Prazos.pt.biz` (Monday to Friday, not a compulsory holiday); the
  day on which the count starts is excluded, as in CC art. 279 b). Periods in plain "dias" (arts.
  80-C n.º 1, 80-E n.º 3) are read as calendar days added to the start (`Law.Date.addDays`).
* Instants (receipt of an application "data e hora") are `Nat` timestamps, only compared.
* Facts the text leaves to judgment ("casos especiais", "motivos decorrentes da proteção da investigação", "estritamente
  necessário", "valor adicional significativo") are `Bool` inputs.
* Art. 76 refers to "empresas, na aceção do artigo 3.º" and to art. 73 n.º 9 (responsibility of directors): these are
  `Bool` inputs, not restated.

## Readings
* Art. 64 n.º 2: "antecedência mínima de 10 dias úteis" counts back from the inspection: it is met
  when there are ten working days from the day of the notification, which counts, to the eve of the
  inspection.
* Art. 66 n.º 1: the public discussion of the draft lasts at least 30 working days counted from the day after the
  publication of the draft.
* Art. 79 n.º 1: the individual's benefit presupposes that the undertaking benefits (`exigeBeneficioEmpresa`); the text
  does not say so (it speaks of "a coima que lhes seria aplicada ... da dispensa ou redução da coima"), so the other
  reading is kept as a flag.
* Art. 80-C n.º 6: the 20 working days run from the application (80-A n.º 8) "ou nos termos do n.º 4", i.e. from the
  completion. As n.º 4 makes the application count from the 80-A n.º 8 moment, the two triggers coincide; the flag
  `desdeCompletamento` selects the other reading (count from the day of completion).
* Art. 86-A n.º 1: the 10 working days start from the later of the closing of the searches and the moment the
  interested party learns of the act ("ou da respetiva tomada de conhecimento"); `inicioBusca` uses the later, and
  `inicioBuscaMaisCedo` the earlier.
* Art. 87 n.º 1: the appeals follow, subsidiarily, the regime geral do ilícito de mera ordenação
  social (art. 83), whose art. 60 n.º 1 suspends the period to challenge the decision of the
  administrative authority on Saturdays, Sundays and holidays, so the 60 days are working days. The
  other reading: arts. 85 and 86-A say "dias úteis" and art. 87 does not, so they are continuous
  (Código Civil, art. 279).
* Art. 87 n.º 2: the 60 days run after the appeal is in, and the same regime sends their count to
  the processo penal and the processo civil, as in art. 89 (`cpcEnd`). Two other readings: working
  days, as art. 85 n.º 2 says for the interlocutory decisions; or continuous (Código Civil, art.
  279).
* Art. 89: the same regime sends the appeal from a court decision to the processo penal (its arts.
  41 n.º 1 and 74 n.º 4), and that to the processo civil (Código de Processo Penal, art. 104 n.º 1),
  so the period is suspended during the judicial holidays and ends on a working day (`cpcEnd`).
* Arts. 85 n.º 1 / 87 n.º 1 / 89: the appeal deadline runs from notification of the decision.

## Findings
None. See the "Other results" below.

## Other results
* `inspecao_aviso_pelo_menos_10_dias`: ten working days always cover at least ten calendar days.
* `uteis_mono`: later notification never gives an earlier deadline.
* `prazos_89_ordem`: the three appeal periods of art. 89 n.ºs 3 to 5 are 30, 20 and 10, strictly decreasing.
* `leituras_80C_n6_divergem`: for a completion later than the application the two readings of 80-C n.º 6 differ.
* `leituras_86A_divergem`: the earlier and later start of art. 86-A n.º 1 differ when knowledge comes later.
* `entrada_em_vigor_19_2012`: the Lei entered into force on 2012-07-07 (a Saturday).
* `regulamentoRegular`, a definition, requires the final publication in the 2.ª série.

## Left out
Art. 64 n.º 1 (general power), n.º 3 as a list of powers (kept as `PoderInspecao`), n.º 4 (duty, encoded as a predicate).
Art. 66 n.º 2 (reasoning report, kept as a flag). Art. 79 n.º 4 (contact between authorities in other Member States).
Art. 80-A n.º 6 d) (the failure "pode ser considerado" a breach: discretionary), n.º 9 (receipt document on request).
Art. 80-B n.ºs 5, 7, 8 (receipt document, information requests). Art. 81 n.º 1 and n.º 6 (reference to Lei 23/2018).
Art. 85 n.º 3 and art. 87 n.ºs 3, 4, 7, 8, 9 (procedural joinder, notifications, evidence, party status of the AdC).
Art. 89 n.º 6 (cross-reference). Art. 89-A n.º 1 and 3 (competence and the content of the executory title).
-/

namespace Law.Acts.Lei_19_2012.P002

open Law Law.Date Law.Prazos


/-! ## Counting helpers -/

/-- Day number (`Date.toDays`) of the `k`-th working day after `d`; `d` itself is not counted. -/
def uteis (d : Date) (k : Nat) : Nat := addC pt.biz d.toDays k

/-- Day number of the `k`-th calendar day after `d`; `d` itself is not counted. -/
def corridos (d : Date) (k : Nat) : Nat := d.toDays + k

/-- Later notification never gives an earlier working-day deadline. -/
theorem uteis_mono (d d' : Date) (h : d.toDays ≤ d'.toDays) (k : Nat) : uteis d k ≤ uteis d' k :=
  addC_mono_s pt.biz h k

/-- A period of `k` working days is never shorter than `k` calendar days. -/
theorem uteis_ge_corridos (d : Date) (k : Nat) : corridos d k ≤ uteis d k := addC_ge pt.biz d.toDays k

/-! ## Art. 64 — inspections and audits -/

/-- The acts the AdC staff or mandated persons may carry out in an inspection.
Source: Lei 19/2012 [corpo] art. 64 n.º 3 a) to d) (vigor 2022-09-16). The four powers of the n.º 3 list. -/
inductive PoderInspecao
  | acederInstalacoes
  | inspecionarRegistos
  | copiarDocumentos
  | pedirEsclarecimentos
  deriving DecidableEq

/-- Persons who may be asked to cooperate (`terceiro` is anyone else). -/
inductive Colaborante
  | representanteLegal
  | trabalhador
  | colaborador
  | terceiro
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 64 n.º 4 (vigor 2022-09-16). Legal representatives, workers and collaborators
are bound to give all the cooperation necessary for the exercise of the n.º 3 powers; third parties are not named. -/
def obrigadoColaborar : Colaborante → Bool
  | .terceiro => false
  | _ => true

/-- Inspections are notified with at least 10 working days' notice: 10 from the day of the
notification, which counts, to the eve of the inspection («com a antecedência mínima de 10 dias
úteis relativamente à sua realização»).

Source: Lei 19/2012 [corpo] art. 64 n.º 2 (vigor 2022-09-16); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def avisoSuficiente (notificacao realizacao : Date) : Bool :=
  decide (addC pt.biz (notificacao.toDays - 1) 10 < realizacao.toDays)

/-- For an inspection on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    avisoSuficiente ⟨2026, 3, 15⟩ ⟨2026, 3, 27⟩ = false ∧
    avisoSuficiente ⟨2026, 3, 13⟩ ⟨2026, 3, 27⟩ = true := by decide +kernel

/-- An inspection as carried out. -/
structure Inspecao where
  notificacao : Date
  realizacao : Date
  /-- The persons carry a credential. -/
  credencial : Bool
  /-- The credential states the purpose of the diligence. -/
  credencialIndicaFinalidade : Bool

/-- Source: Lei 19/2012 [corpo] art. 64 n.º 5 (vigor 2022-09-16). Those who carry out the inspection must carry a
credential stating the purpose of the diligence. -/
def credencialRegular (i : Inspecao) : Bool := i.credencial && i.credencialIndicaFinalidade

/-- Source: Lei 19/2012 [corpo] art. 64 n.ºs 2, 3 and 5 (vigor 2022-09-16). An inspection is regular (the n.º 3 powers
may be used, the n.º 4 duty applies) when notified in time and carried out with a proper credential. -/
def inspecaoRegular (i : Inspecao) : Bool :=
  avisoSuficiente i.notificacao i.realizacao && credencialRegular i

/-- Source: Lei 19/2012 [corpo] art. 64 n.º 3 (vigor 2022-09-16). Any of the four powers may be used in a regular
inspection. -/
def podeExercer (i : Inspecao) (_ : PoderInspecao) : Bool := inspecaoRegular i

/-- Ten working days of notice always give at least ten calendar days. -/
theorem inspecao_aviso_pelo_menos_10_dias (n r : Date) (h : avisoSuficiente n r = true) :
    n.toDays + 10 ≤ r.toDays := by
  have h1 := addC_ge pt.biz (n.toDays - 1) 10
  unfold avisoSuficiente at h
  simp only [decide_eq_true_eq] at h
  omega

/-! ## Art. 66 — regulations -/

/-- A regulation with external effect and the steps of art. 66. -/
structure Regulamento where
  projetoNaPaginaEletronica : Bool
  inicioDiscussao : Date
  fimDiscussao : Date
  relatorioPreambularFundamenta : Bool
  publicadoNaSegundaSerie : Bool

/-- Source: Lei 19/2012 [corpo] art. 66 n.º 1 (vigor 1900-01-01). The draft is published on the AdC website for public
discussion for not less than 30 working days (counted from the day after publication of the draft). -/
def discussaoSuficiente (r : Regulamento) : Bool :=
  r.projetoNaPaginaEletronica && decide (uteis r.inicioDiscussao 30 ≤ r.fimDiscussao.toDays)

/-- Source: Lei 19/2012 [corpo] art. 66 n.º 2 (vigor 1900-01-01). The preamble report must give the reasons for the
options, namely by reference to the opinions expressed in the discussion (kept as a flag). -/
def relatorioRegular (r : Regulamento) : Bool := r.relatorioPreambularFundamenta

/-- Source: Lei 19/2012 [corpo] art. 66 n.º 3 (vigor 1900-01-01). Regulations with external effect are published in
the 2.ª série of the Diário da República. -/
def publicacaoRegular (r : Regulamento) : Bool := r.publicadoNaSegundaSerie

/-- Source: Lei 19/2012 [corpo] art. 66 n.ºs 1 to 3 (vigor 1900-01-01). All three requirements for an external
regulation are met. -/
def regulamentoRegular (r : Regulamento) : Bool :=
  discussaoSuficiente r && relatorioRegular r && publicacaoRegular r

/-- A regular discussion lasts at least 30 calendar days. -/
theorem discussao_pelo_menos_30_dias (r : Regulamento) (h : discussaoSuficiente r = true) :
    r.inicioDiscussao.toDays + 30 ≤ r.fimDiscussao.toDays := by
  have h1 := uteis_ge_corridos r.inicioDiscussao 30
  unfold discussaoSuficiente at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold corridos at h1
  omega

/-! ## Art. 76 — who may seek immunity or reduction -/

/-- The three kinds of applicant of art. 76. -/
inductive Requerente
  /-- a): `empresaNaAcecaoArt3` is true when it was an undertaking (art. 3) at the time of the application. -/
  | empresa (empresaNaAcecaoArt3 : Bool)
  /-- b): member of the administrative body, or person responsible for direction or internal supervision of an area
  where an infraction is committed, responsible under art. 73 n.º 9. -/
  | pessoaSingular (membroOuResponsavel responsavelArt73n9 : Bool)
  /-- c): association of undertakings carrying on an economic activity and taking part in the infraction on its own
  account and not on behalf of its members. -/
  | associacao (exerceAtividadeEconomica participaPorContaPropria : Bool)

/-- Source: Lei 19/2012 [corpo] art. 76 a) to c) (vigor 2022-09-16). Who may benefit from immunity from, or reduction
of, the fine. -/
def podeBeneficiar : Requerente → Bool
  | .empresa e => e
  | .pessoaSingular m r => m && r
  | .associacao a p => a && p

/-! ## Art. 79 — individuals -/

/-- The position of an individual (current or former director, member of the administrative body, or person
responsible for direction or internal supervision) in a leniency case. -/
structure PessoaSingular where
  /-- Is such a person (n.º 1). -/
  abrangida : Bool
  /-- Cooperates fully and continuously with the AdC (art. 77 n.º 2 a)). -/
  cooperaComAdC : Bool
  /-- Applied on their own behalf (n.º 2). -/
  pedidoIndividual : Bool
  /-- The immunity application of art. 77 n.º 1 meets the conditions there (n.º 3 a)). -/
  pedidoDispensaCumpreArt77n1 : Bool
  /-- The application predates the moment they were told by the competent authorities of the opening of the
  proceedings or inquiry (n.º 3 c)). -/
  pedidoAnteriorAoConhecimentoDaAbertura : Bool
  /-- Cooperates fully and continuously with the authority conducting the proceedings until their end (n.º 3 d)). -/
  cooperaComAutoridadeAteAoFim : Bool

/-- Source: Lei 19/2012 [corpo] art. 79 n.º 1 (vigor 2022-09-16). The individual benefits from immunity or reduction
of the fine, without a personal application, if the cooperation is full and continuous. `exigeBeneficioEmpresa`
selects the reading in which the undertaking must itself benefit (the text does not say so). -/
def beneficiaSemPedido (exigeBeneficioEmpresa empresaBeneficia : Bool) (p : PessoaSingular) : Bool :=
  p.abrangida && p.cooperaComAdC && (!exigeBeneficioEmpresa || empresaBeneficia)

/-- Source: Lei 19/2012 [corpo] art. 79 n.º 2 (vigor 2022-09-16). An individual who applies on their own benefits from
arts. 77 and 78 with the necessary adaptations. -/
def aplicaArts77e78 (p : PessoaSingular) : Bool := p.abrangida && p.pedidoIndividual

/-- Source: Lei 19/2012 [corpo] art. 79 n.º 3 a) to d) (vigor 2022-09-16). Exemption from any administrative or
contraordenacional sanction for the same facts (art. 9 or art. 101 TFUE): all four conditions are cumulative. -/
def dispensaOutrasSancoes (p : PessoaSingular) : Bool :=
  p.abrangida && p.pedidoDispensaCumpreArt77n1 && p.cooperaComAdC && p.pedidoAnteriorAoConhecimentoDaAbertura &&
    p.cooperaComAutoridadeAteAoFim

/-- Without the undertaking's benefit the two readings of n.º 1 differ for an individual who cooperates. -/
theorem leituras_79_n1_divergem (p : PessoaSingular) (h1 : p.abrangida = true) (h2 : p.cooperaComAdC = true) :
    beneficiaSemPedido false false p = true ∧ beneficiaSemPedido true false p = false := by
  simp [beneficiaSemPedido, h1, h2]

/-! ## Art. 80-A — the application -/

/-- Languages of a leniency application. -/
inductive Lingua | portugues | ingles | outraOficialUE | outra
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 80-A n.º 7 (vigor 1900-01-01). The application is in Portuguese or, exceptionally
and by agreement between applicant and AdC, in another official language of the European Union. -/
def linguaPedidoValida (l : Lingua) (acordoComAdC : Bool) : Bool :=
  match l with
  | .portugues => true
  | .outraOficialUE => acordoComAdC
  | _ => false

/-- The content of the written application (n.º 2) and the evidence (n.º 3). -/
structure Requerimento where
  /-- a) States whether it is for immunity only, or for immunity or reduction. -/
  objetoIndicado : Bool
  /-- b) Identification, capacity (art. 76 a), b) or c)) and contacts. -/
  requerenteIdentificado : Bool
  qualidadeIndicada : Bool
  /-- b) The applicant is a legal person. -/
  pessoaColetiva : Bool
  /-- b) Current members of the administrative body, and those during the infraction, with addresses. -/
  administradoresIdentificados : Bool
  /-- c) Precise and detailed information on the infraction. -/
  informacaoSobreInfracao : Bool
  /-- d) Identification and contacts of the other persons involved. -/
  visadosIdentificados : Bool
  /-- e) Other jurisdictions where an application was or is being made. -/
  outrasJurisdicoes : Bool
  /-- f) Any other relevant information. -/
  outrasInformacoes : Bool
  /-- The items appear successively and individually, in the order a) to f). -/
  ordemSucessiva : Bool
  /-- n.º 3: evidence in the applicant's possession or control, with a list. -/
  provasApresentadas : Bool
  listagemDasProvas : Bool

/-- Source: Lei 19/2012 [corpo] art. 80-A n.ºs 2 and 3 (vigor 1900-01-01). The application contains every item a) to f)
(the administrators for a legal person), in order, with the evidence and its list. -/
def requerimentoCompleto (r : Requerimento) : Bool :=
  r.objetoIndicado && r.requerenteIdentificado && r.qualidadeIndicada &&
    (!r.pessoaColetiva || r.administradoresIdentificados) && r.informacaoSobreInfracao && r.visadosIdentificados &&
    r.outrasJurisdicoes && r.outrasInformacoes && r.ordemSucessiva && r.provasApresentadas && r.listagemDasProvas

/-- Ways of presenting the application. -/
inductive Forma
  | correio
  | correioEletronico (assinaturaAvancada validacaoCronologica : Bool)
  | formularioEletronico (naoFicaNaPosseDoRequerente : Bool)
  | entregaPresencial
  | outraForma
  | declaracoesOrais

/-- Source: Lei 19/2012 [corpo] art. 80-A n.ºs 4 and 5 (vigor 1900-01-01). The written application is filed at the seat
of the AdC in any way ("nomeadamente" the four listed, which carry their own conditions: e-mail needs an advanced
electronic signature and time validation; the electronic form must not leave the application in the applicant's
possession); oral statements made at the seat may replace it. -/
def formaAdmitida (naSedeDaAdC : Bool) : Forma → Bool
  | .correioEletronico a v => naSedeDaAdC && a && v
  | .formularioEletronico n => naSedeDaAdC && n
  | _ => naSedeDaAdC

/-- Source: Lei 19/2012 [corpo] art. 80-A n.º 6 b) (vigor 1900-01-01). The recording of the oral statements is deemed
approved if the applicant does not respond within the period set by the AdC. -/
def gravacaoAprovada (pronunciouNoPrazo aprovouExpressamente : Bool) : Bool :=
  !pronunciouNoPrazo || aprovouExpressamente

/-- Source: Lei 19/2012 [corpo] art. 80-A n.º 8 (vigor 1900-01-01). The application is made at the date and hour of its
receipt at the AdC's seat (not when it is sent). -/
def momentoDoPedido (_envio rececaoNaSede : Nat) : Nat := rececaoNaSede

/-! ## Art. 80-B — summary application -/

/-- Source: Lei 19/2012 [corpo] art. 80-B n.º 1 (vigor 1900-01-01). A summary application may be accepted in special
cases, on a reasoned request, if the applicant applied to the European Commission and the infraction affects the
territory of more than three Member States. -/
def pedidoSumarioAdmissivel (casoEspecial requerimentoFundamentado pedidoNaComissao : Bool) (estadosAfetados : Nat) :
    Bool :=
  casoEspecial && requerimentoFundamentado && pedidoNaComissao && decide (3 < estadosAfetados)

/-- Source: Lei 19/2012 [corpo] art. 80-B n.º 2 (vigor 1900-01-01). The summary form is in Portuguese or English or,
exceptionally and by agreement, another official EU language. -/
def linguaSumarioValida (l : Lingua) (acordoComAdC : Bool) : Bool :=
  match l with
  | .portugues | .ingles => true
  | .outraOficialUE => acordoComAdC
  | .outra => false

/-- The six items of the summary application (n.º 3), each briefly described. -/
structure Sumario where
  nomeEEndereco : Bool
  outrosParticipantes : Bool
  produtosETerritorios : Bool
  duracaoENatureza : Bool
  estadosComProvas : Bool
  outrosPedidosDeClemencia : Bool

/-- Source: Lei 19/2012 [corpo] art. 80-B n.º 3 a) to f) (vigor 1900-01-01). The summary application has a brief
description of each of the six items. -/
def sumarioCompleto (s : Sumario) : Bool :=
  s.nomeEEndereco && s.outrosParticipantes && s.produtosETerritorios && s.duracaoENatureza && s.estadosComProvas &&
    s.outrosPedidosDeClemencia

/-- Source: Lei 19/2012 [corpo] art. 80-B n.º 4 (vigor 1900-01-01). The written form may be replaced by oral statements,
to which art. 80-A n.º 6 a) and b) apply: only a) and b), not c) and d). -/
def declaracoesOraisSumario_aplica80A6 : Char → Bool
  | 'a' | 'b' => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 80-B n.º 6 (vigor 1900-01-01). When the AdC receives a summary application on a
cartel for which the Commission has received a complete one, the Commission is the applicant's main interlocutor until
its decision to investigate all or part of the case. -/
def comissaoEInterlocutorPrincipal (comissaoRecebeuPedidoCompleto decisaoDeInstrucaoTomada : Bool) : Bool :=
  comissaoRecebeuPedidoCompleto && !decisaoDeInstrucaoTomada

/-! ## Arts. 80-C, 80-D, 80-E — procedure -/

/-- A period for the applicant to complete the application: at least `minimo` days unless the AdC grants another
period for reasons of protecting the investigation or cooperation with other European competition authorities. -/
def prazoCompletarAdmissivel (minimo dias : Nat) (motivoDiferente : Bool) : Bool :=
  decide (minimo ≤ dias) || motivoDiferente

/-- Source: Lei 19/2012 [corpo] art. 80-C n.ºs 1 and 3 (vigor 1900-01-01). The period to complete an immunity
application (marker) is not less than 15 days, unless the AdC grants a different one for reasons of protection of the
investigation or of cooperation with other authorities. -/
def prazoCompletarDispensa (dias : Nat) (motivoDiferente : Bool) : Bool := prazoCompletarAdmissivel 15 dias motivoDiferente

/-- Information needed to obtain a place in the order of applications. -/
structure InformacaoMarcador where
  nomeEEndereco : Bool
  participantes : Bool
  produtoETerritorio : Bool
  estimativaDeDuracao : Bool
  naturezaDoComportamento : Bool
  outrosPedidosAOutrasAutoridades : Bool
  justificacaoDoPedido : Bool

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 2 (vigor 1900-01-01). To keep the place in the order of applications the
applicant states name and address, participants, product and territory, estimate of duration, nature of conduct, other
applications made or planned, and justifies the request. -/
def marcadorValido (i : InformacaoMarcador) : Bool :=
  i.nomeEEndereco && i.participantes && i.produtoETerritorio && i.estimativaDeDuracao && i.naturezaDoComportamento &&
    i.outrosPedidosAOutrasAutoridades && i.justificacaoDoPedido

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 4 (vigor 1900-01-01). An application completed in the extra period is
deemed made at the date and hour of art. 80-A n.º 8 (the original receipt); otherwise there is no such moment. -/
def momentoPedidoCompletado (momentoOriginal : Nat) (completouNoPrazo : Bool) : Option Nat :=
  if completouNoPrazo then some momentoOriginal else none

/-- What happens to the documents of an application not completed in time. -/
inductive DestinoDocumentos | devolvidos | cooperacaoNosTermosDoArt69n1i
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 5 (vigor 1900-01-01). If not completed in the period, the application is
rejected; the documents are returned, or treated as cooperation (art. 69 n.º 1 i)) if the applicant asks within 10
working days of the AdC's notification. -/
def destinoDocumentosRejeitado (notificacao : Date) (pedidoDeCooperacaoEm : Option Nat) : DestinoDocumentos :=
  match pedidoDeCooperacaoEm with
  | some d => if d ≤ uteis notificacao 10 then .cooperacaoNosTermosDoArt69n1i else .devolvidos
  | none => .devolvidos

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 6 (vigor 1900-01-01). Last day (day number) of the 20 working days within
which the AdC tells the applicant whether the application meets art. 77 n.º 1 and grants conditional immunity. They run
from the application of art. 80-A n.º 8 or, if `desdeCompletamento`, from the day the application was completed
(n.º 4). -/
def prazoConcederDispensaCondicional (desdeCompletamento : Bool) (apresentacao completamento : Date) : Nat :=
  uteis (if desdeCompletamento then completamento else apresentacao) 20

/-- The two readings of n.º 6 coincide in the date only if the application is completed the day it is made; a later
completion gives a later deadline. -/
theorem prazo_80C6_completamento_nao_antecipa (a c : Date) (h : a.toDays ≤ c.toDays) :
    prazoConcederDispensaCondicional false a c ≤ prazoConcederDispensaCondicional true a c := by
  unfold prazoConcederDispensaCondicional
  simp only [Bool.false_eq_true, if_false, if_true]
  exact uteis_mono a c h 20

-- `decide` counts the working days one by one; without the option: maximum recursion depth
-- reached.
set_option maxRecDepth 10000 in
/-- A concrete case: application on Monday 2024-03-04, completed on 2024-03-25. -/
theorem leituras_80C_n6_divergem :
    prazoConcederDispensaCondicional false ⟨2024, 3, 4⟩ ⟨2024, 3, 25⟩ <
      prazoConcederDispensaCondicional true ⟨2024, 3, 4⟩ ⟨2024, 3, 25⟩ := by
  decide

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 7 (vigor 1900-01-01). If after analysis immunity is not available because
the conditions of art. 77 n.º 1 are not met, the applicant is notified; this is the notification from which the 10 working
days of n.º 8 run. -/
def dispensaIndisponivel (cumpreArt77n1 : Bool) : Bool := !cumpreArt77n1

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 8 (vigor 1900-01-01). Within 10 working days of that notification, an
applicant who sought immunity only may withdraw the application and the evidence, or ask the AdC to consider them for
art. 78 (reduction). -/
def podeRetirarOuConverter (soDispensa : Bool) (notificacao : Date) (data : Nat) : Bool :=
  soDispensa && decide (data ≤ uteis notificacao 10)

/-- Source: Lei 19/2012 [corpo] art. 80-C n.º 9 (vigor 1900-01-01). The AdC does not consider another immunity
application on the same infraction before taking a position on an existing one. -/
def podeApreciarOutroPedidoDeDispensa (existePedidoAnterior jaTomouPosicao : Bool) : Bool :=
  !existePedidoAnterior || jaTomouPosicao

/-- Source: Lei 19/2012 [corpo] art. 80-D n.º 1 (vigor 2022-09-16). The marker rules of art. 80-C n.ºs 1 to 5 (period of
at least 15 days or another for the stated reasons; art. 80-C n.º 2 information; deemed date; rejection) apply to the
reduction application; this is the period rule. -/
def prazoCompletarReducao (dias : Nat) (motivoDiferente : Bool) : Bool := prazoCompletarDispensa dias motivoDiferente

/-- The AdC's preliminary conclusion on a reduction application. -/
inductive ConclusaoLiminar | intencaoDeConcederReducao | intencaoDeNaoConceder
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 80-D n.ºs 2 and 3 (vigor 2022-09-16). Preliminary conclusion: significant added
value of the evidence (art. 78) leads to the intention to grant a reduction (with the range stated); otherwise to the
intention not to grant. -/
def conclusaoLiminar (valorAdicionalSignificativo : Bool) : ConclusaoLiminar :=
  if valorAdicionalSignificativo then .intencaoDeConcederReducao else .intencaoDeNaoConceder

/-- Source: Lei 19/2012 [corpo] art. 80-D n.ºs 2 and 3 (vigor 2022-09-16). The applicant is informed at the latest by
the date of the decision of art. 24 n.º 3 a). -/
def comunicacaoLiminarTempestiva (dataComunicacao dataDecisaoArt24n3a : Nat) : Bool :=
  decide (dataComunicacao ≤ dataDecisaoArt24n3a)

/-- Source: Lei 19/2012 [corpo] art. 80-D n.º 3 (vigor 2022-09-16). After a notice of intention not to grant a reduction,
the applicant may withdraw or, within 10 working days of notification, ask for the evidence to be treated as cooperation
(art. 69 n.º 1 i)). -/
def pedidoDeCooperacaoTempestivo (notificacao : Date) (data : Nat) : Bool := decide (data ≤ uteis notificacao 10)

/-- Source: Lei 19/2012 [corpo] art. 80-D n.º 4 (vigor 2022-09-16). No decision on a reduction application before the AdC
has taken a position on any existing immunity application on the same infraction. -/
def podeDecidirReducao (existePedidoDeDispensa jaTomouPosicaoSobreDispensa : Bool) : Bool :=
  !existePedidoDeDispensa || jaTomouPosicaoSobreDispensa

/-- Source: Lei 19/2012 [corpo] art. 80-E n.ºs 1 and 2 (vigor 2022-09-16). The AdC may ask the applicant to complete a
summary application once the Commission says it does not investigate (all or part of) the case, or earlier if strictly
necessary to characterise the case or to attribute investigative competence to the AdC. -/
def podePedirCompletamentoSumario (comissaoNaoInstrui estritamenteNecessario : Bool) : Bool :=
  comissaoNaoInstrui || estritamenteNecessario

/-- Source: Lei 19/2012 [corpo] art. 80-E n.ºs 3 and 4 (vigor 2022-09-16). The period to complete the summary application is
not less than 15 days, unless the AdC grants another for the reasons stated in n.º 4. -/
def prazoCompletarSumario (dias : Nat) (motivoDiferente : Bool) : Bool := prazoCompletarAdmissivel 15 dias motivoDiferente

/-- Source: Lei 19/2012 [corpo] art. 80-E n.º 5 (vigor 2022-09-16). At the end of the period the application is rejected if
not completed, or if a translation of a summary filed in English was not provided. -/
def sumarioRejeitado (completou pedidoEmIngles traducaoApresentada : Bool) : Bool :=
  !completou || (pedidoEmIngles && !traducaoApresentada)

/-- Source: Lei 19/2012 [corpo] art. 80-E n.º 6 (vigor 2022-09-16). If the AdC begins to investigate and the summary
sought immunity only and immunity is not available, the applicant is told it may withdraw or complete the application
for reduction. -/
def informaRetirarOuCompletar (adcIniciouInvestigacao soDispensa dispensaDisponivel : Bool) : Bool :=
  adcIniciouInvestigacao && soDispensa && !dispensaDisponivel

/-- Source: Lei 19/2012 [corpo] art. 80-E n.º 7 (vigor 2022-09-16). The completed application is deemed made at the date
and hour of the summary application, if it covers the same product or service, territory and duration as the one filed
with the Commission (possibly updated); otherwise there is no such effect (the text is silent). -/
def momentoPedidoCompletadoSumario (momentoSumario : Nat) (completouNoPrazo mesmoProdutoETerritorio mesmaDuracao : Bool) :
    Option Nat :=
  if completouNoPrazo && mesmoProdutoETerritorio && mesmaDuracao then some momentoSumario else none

/-- Which provisions govern the instruction of the completed application. -/
inductive InstrucaoAplicavel | art80Cn6a9 | art80Dn1a3
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 80-E n.º 8 (vigor 2022-09-16). A completed immunity application is handled under
art. 80-C n.ºs 6 to 9; a completed reduction application under art. 80-D n.ºs 1 to 3. -/
def instrucaoAplicavel (pedidoDeDispensa : Bool) : InstrucaoAplicavel :=
  if pedidoDeDispensa then .art80Cn6a9 else .art80Dn1a3

/-! ## Art. 81 — confidentiality -/

/-- Classification of a leniency file. -/
inductive Classificacao | confidencial | regidaPelaLei23_2018
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 1 (vigor 2022-09-16). The application and all documents and information for
immunity or reduction are classified confidential, except as provided in n.º 6 (requests for evidence from a court in a
damages action, governed by art. 14 n.º 5 a) of Lei 23/2018). -/
def classificar (pedidoDeProvaEmAcaoDeIndemnizacao : Bool) : Classificacao :=
  if pedidoDeProvaEmAcaoDeIndemnizacao then .regidaPelaLei23_2018 else .confidencial

/-- Purposes for which a visado may see the leniency file. -/
inductive FinalidadeAcesso
  | art25n1
  | impugnacaoRepartiçaoCartel
  | recursoDecisaoDeInfracao
  | outra
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 2 (vigor 2022-09-16). Visados have access to the application and documents
for art. 25 n.º 1, for a challenge to the allocation of a joint fine among cartel members, or for an appeal against a
finding of infringement; not for other purposes. -/
def visadoTemAcesso : FinalidadeAcesso → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 2 (vigor 2022-09-16). Even with access, no reproduction unless the applicant
authorises it. -/
def reproducaoPermitida (autorizadaPeloRequerente : Bool) : Bool := autorizadaPeloRequerente

/-- Categories of information in n.º 3. -/
inductive CategoriaInformacao
  | preparadaPorOutrosParaOPedido
  | elaboradaPelaAdCParaOsVisados
  | outra
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 3 (vigor 2022-09-16). The two categories cannot be used before the courts until
the AdC closes the leniency proceedings for all visados (e.g. by a decision under arts. 28 and 29). Other information is
not restricted by this number. -/
def utilizavelPerantTribunais (c : CategoriaInformacao) (adcEncerrouParaTodos : Bool) : Bool :=
  match c with
  | .outra => true
  | _ => adcEncerrouParaTodos

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 4 (vigor 2022-09-16). Third-party access needs the applicant's authorisation,
without prejudice to the right of access under Lei 23/2018. -/
def terceiroTemAcesso (autorizacaoDoRequerente direitoDeAcessoLei23_2018 : Bool) : Bool :=
  autorizacaoDoRequerente || direitoDeAcessoLei23_2018

/-- Who asks for a copy of oral statements. -/
inductive Interessado | requerente | terceiro
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 5 (vigor 2022-09-16). The applicant is not given copies of their oral
statements and third parties may not have access to them. -/
def acessoACopiaDeDeclaracoesOrais : Interessado → Bool := fun _ => false

/-- Source: Lei 19/2012 [corpo] art. 81 n.º 7 (vigor 2022-09-16). Statements are exchanged with other national competition
authorities (art. 12 of Regulation 1/2003) only with the applicant's consent, or when the receiving authority has also
received an application from the same applicant on the same infraction and the applicant could not withdraw the
information given to it when the statement was sent. -/
def declaracoesTransmissiveis (consentimento receptoraTambemRecebeuPedido requerentePodiaRetirar : Bool) : Bool :=
  consentimento || (receptoraTambemRecebeuPedido && !requerentePodiaRetirar)

/-! ## Arts. 85, 86-A, 87, 88, 89, 89-A — appeals and execution -/

/-- Source: Lei 19/2012 [corpo] art. 85 n.º 1 (vigor 2022-09-16). An interlocutory decision of the AdC may be appealed
within 20 working days of notification, not extendable. -/
def recursoInterlocutorioTempestivo (notificacao : Date) (interposicao : Nat) : Bool :=
  decide (interposicao ≤ uteis notificacao 20)

/-- Source: Lei 19/2012 [corpo] art. 85 n.º 2 (vigor 2022-09-16). The AdC sends the appeal to the Ministério Público within
20 working days, not extendable. -/
def remessaAoMPTempestiva (interposicao : Date) (remessa : Nat) : Bool :=
  decide (remessa ≤ uteis interposicao 20)

/-- Source: Lei 19/2012 [corpo] art. 85 n.º 4 (vigor 2022-09-16). The court decides by despacho unless it concludes a
trial hearing is needed. -/
def decidePorDespacho (necessitaAudiencia : Bool) : Bool := !necessitaAudiencia

/-- Source: Lei 19/2012 [corpo] art. 86-A n.º 1 (vigor 1900-01-01). Incidents, nullities and requests in searches go to
the judicial authority that authorised the act, within 10 working days after the searches end or the person learns of
them. The count starts at the later of the two (reading). -/
def inicioBusca (encerramento conhecimento : Date) : Nat := max encerramento.toDays conhecimento.toDays

/-- Source: Lei 19/2012 [corpo] art. 86-A n.º 1 (vigor 1900-01-01). Same, with the earlier of the two starting events (the
other reading). -/
def inicioBuscaMaisCedo (encerramento conhecimento : Date) : Nat := min encerramento.toDays conhecimento.toDays

/-- Source: Lei 19/2012 [corpo] art. 86-A n.º 1 (vigor 1900-01-01). The request is timely if addressed to the authority
that authorised the act and made within 10 working days of the start (count from the later event). -/
def requerimentoBuscaTempestivo (encerramento conhecimento : Date) (dirigidoAQuemAutorizou : Bool) (data : Nat) : Bool :=
  dirigidoAQuemAutorizou && decide (data ≤ addC pt.biz (inicioBusca encerramento conhecimento) 10)

/-- With a later knowledge date, the earlier-event reading gives a strictly earlier last day. -/
theorem leituras_86A_divergem :
    addC pt.biz (inicioBuscaMaisCedo ⟨2024, 3, 4⟩ ⟨2024, 3, 25⟩) 10 <
      addC pt.biz (inicioBusca ⟨2024, 3, 4⟩ ⟨2024, 3, 25⟩) 10 := by
  decide

/-- Decisions in a search. -/
inductive DecisaoBusca | adcExecucaoDoDespacho | ministerioPublicoValidade | juizDeInstrucaoValidade
  deriving DecidableEq

/-- Means of reaction. -/
inductive Meio | recursoArt85 | reclamacaoHierarquica | recursoParaRelacao
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 86-A n.ºs 2 to 4 (vigor 1900-01-01). Appeal under art. 85 against the AdC's
decisions on execution; complaint to the immediate hierarchical superior against the Ministério Público's decisions on the
validity of its acts; appeal to the Relação (art. 89 n.º 4) against the investigating judge's decisions on the validity of
its acts. -/
def meioDeReacao : DecisaoBusca → Meio
  | .adcExecucaoDoDespacho => .recursoArt85
  | .ministerioPublicoValidade => .reclamacaoHierarquica
  | .juizDeInstrucaoValidade => .recursoParaRelacao

/-- Source: Lei 19/2012 [corpo] art. 86-A n.º 4 (vigor 1900-01-01). The appeal against the investigating judge's decision
has merely devolutive effect, and the Relação decides in last instance; the 20-day period of art. 89 n.º 4 applies. -/
def recursoDoJuizTemEfeitoSuspensivo : Bool := false

/-- Source: Lei 19/2012 [corpo] art. 87 n.º 1 (vigor 2022-09-16). The visado may appeal a final decision of the AdC within
60 days of notification.
Source: DL 433/1982 [corpo] art. 60 n.º 1 (vigor 1995-10-01), through art. 83. Working days. -/
def impugnacaoTempestiva (notificacao : Date) (interposicao : Nat) : Bool :=
  decide (interposicao ≤ addC calendario.biz notificacao.toDays 60)

/-- From 24 February 2025, the 60 working days leave out Good Friday, 25 April and 1 May: the last
day is Thursday, 22 May. -/
example : [⟨2025, 5, 22⟩, ⟨2025, 5, 23⟩].map (fun d : Date =>
    impugnacaoTempestiva ⟨2025, 2, 24⟩ d.toDays) = [true, false] := by decide +kernel

/-- Source: Lei 19/2012 [corpo] art. 87 n.º 2 (vigor 2022-09-16). The AdC sends the file to the
Ministério Público within 60 days of the appeal, not extendable.
Source: Lei 41/2013 [anexo] art. 138 n.os 1-2 (vigor 1900-01-01), through art. 83. -/
def remessaDosAutosTempestiva (interposicao : Date) (remessa : Nat) : Bool :=
  decide (remessa ≤ cpcEnd calendario false interposicao.toDays 60)

/-- Lodged on 1 July 2026, the 60 days stop from 16 July to 31 August: the last day is 16 October.
-/
example : [16, 17].map (fun d =>
    remessaDosAutosTempestiva ⟨2026, 7, 1⟩ (toDays ⟨2026, 10, d⟩)) = [true, false] := by
  decide +kernel

/-- Source: Lei 19/2012 [corpo] art. 87 n.º 5 (vigor 2022-09-16). The court may decide by despacho without a hearing unless
the AdC, the Ministério Público or the visado object. -/
def decisaoSemAudienciaAdmissivel (oposicaoAdC oposicaoMP oposicaoVisado : Bool) : Bool :=
  !(oposicaoAdC || oposicaoMP || oposicaoVisado)

/-- Source: Lei 19/2012 [corpo] art. 87 n.º 6 (vigor 2022-09-16). The Ministério Público's withdrawal of the charge only
takes effect with the AdC's agreement. -/
def desistenciaDaAcusacaoEficaz (mpDesiste concordanciaAdC : Bool) : Bool := !mpDesiste || concordanciaAdC

/-- The kinds of sanction in a decision appealed to the court. -/
inductive Sancao | coima | sancaoPecuniariaCompulsoria | outra
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 88 n.º 1 (vigor 1900-01-01). The Tribunal da Concorrência, Regulação e Supervisão has
full jurisdiction over appeals from decisions imposing a coima or a sanção pecuniária compulsória, and may reduce or
increase it. -/
def plenaJurisdicao : Sancao → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 88 n.º 1 (vigor 1900-01-01). The court may increase (not only reduce) the amount fixed
by the AdC, for a coima or a sanção pecuniária compulsória. -/
def tribunalPodeAumentar (s : Sancao) : Bool := plenaJurisdicao s

/-- Source: Lei 19/2012 [corpo] art. 88 n.º 2 (vigor 1900-01-01). A decision of the AdC that imposes sanctions must mention
the court's power to reduce or increase. -/
def decisaoRegular (aplicaSancao mencionaPoderDoTribunal : Bool) : Bool := !aplicaSancao || mencionaPoderDoTribunal

/-- Parties to the appeal. -/
inductive Sujeito | ministerioPublico | adc | visado
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 89 n.º 2 (vigor 2022-09-16). The Ministério Público and, independently, the AdC may
appeal any sentence or order that is not mere expediente (including nullities, preliminary questions and interim
measures); the visado may appeal. -/
def temLegitimidade : Sujeito → (mereExpediente : Bool) → Bool
  | .visado, _ => true
  | _, mereExpediente => !mereExpediente

/-- Court decisions for the purposes of the periods of art. 89 n.ºs 3 to 5. -/
inductive DecisaoJudicial | decisaoDoArt88 | decisaoDosArts85e86 | demais
  deriving DecidableEq

/-- Source: Lei 19/2012 [corpo] art. 89 n.ºs 3, 4 and 5 (vigor 2022-09-16). Days to appeal, and to reply to the appeal: 30
for the decision of art. 88; 20 for those of arts. 85 and 86; 10 for all others. -/
def prazoRecurso : DecisaoJudicial → Nat
  | .decisaoDoArt88 => 30
  | .decisaoDosArts85e86 => 20
  | .demais => 10

/-- Source: Lei 19/2012 [corpo] art. 89 n.ºs 3, 4 and 5 (vigor 2022-09-16). An appeal or a reply is timely if made within
the period counted from notification.
Source: DL 78/1987 [corpo] art. 104 n.º 1 (vigor 2007-09-15). Counted as in the processo civil. -/
def recursoOuRespostaTempestivo (d : DecisaoJudicial) (notificacao : Date) (data : Nat) : Bool :=
  decide (data ≤ cpcEnd calendario false notificacao.toDays (prazoRecurso d))

/-- From 7 July 2025, 8 of the 10 days run until the judicial holidays, and the last two are 1 and 2
September. -/
example : [⟨2025, 9, 2⟩, ⟨2025, 9, 3⟩].map (fun d : Date =>
    recursoOuRespostaTempestivo .demais ⟨2025, 7, 7⟩ d.toDays) = [true, false] := by
  decide +kernel

/-- The three appeal periods of art. 89 are strictly ordered. -/
theorem prazos_89_ordem :
    prazoRecurso .decisaoDoArt88 > prazoRecurso .decisaoDosArts85e86 ∧
      prazoRecurso .decisaoDosArts85e86 > prazoRecurso .demais := by decide

/-- Source: Lei 19/2012 [corpo] art. 89-A n.º 2 (vigor 1900-01-01). Compulsory collection of fines under art. 179 CPA only
after notification of the addressee and the end of the period of voluntary payment. -/
def cobrancaCoercivaPermitida (notificado prazoDePagamentoVoluntarioDecorrido : Bool) : Bool :=
  notificado && prazoDePagamentoVoluntarioDecorrido

/-- Source: Lei 19/2012 [corpo] art. 89-A n.º 4 (vigor 1900-01-01). For arts. 101 and 102 TFUE decisions to be enforced in
another Member State, the AdC may ask that State's competent body when the undertaking is not established in Portugal, or
when, after reasonable efforts, the AdC has ascertained that it has not enough assets in Portugal. -/
def pode_pedir_execucao_noutro_estado (decisaoArts101ou102 empresaNaoEstabelecida certificouSemAtivosAposEsforcos : Bool) :
    Bool :=
  decisaoArts101ou102 && (empresaNaoEstabelecida || certificouSemAtivosAposEsforcos)

/-! ## Art. 101 — entry into force -/

/-- Source: Lei 19/2012 [corpo] art. 101 (vigor 1900-01-01). The Lei enters into force 60 days after its publication. -/
def entradaEmVigor (publicacao : Date) : Date := addDays publicacao 60

/-- Published in the Diário da República on 2012-05-08, the Lei entered into force on Saturday 2012-07-07. -/
theorem entrada_em_vigor_19_2012 :
    entradaEmVigor ⟨2012, 5, 8⟩ = ⟨2012, 7, 7⟩ ∧ (entradaEmVigor ⟨2012, 5, 8⟩).weekday = 5 := by decide

end Law.Acts.Lei_19_2012.P002
