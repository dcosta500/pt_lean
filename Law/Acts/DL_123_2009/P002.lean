import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 123/2009 (ITED / ITUR): opposition to individual infrastructures, ITED professionals, training bodies,
# fines, accessory sanctions, titles and transitional rules

## Articles formalized
64 (opposition to an individual telecom infrastructure, dismantling); 67 (who may be an ITED designer); 69 (designer's
duties); 75 (professional title of the installer, tacit grant); 76 (installer's duties); 78 n.os 2, 3 and 79 (training
bodies); 83 (alteration of infrastructures); 89 (classification and fine frames); 90 (accessory sanctions); 91 n.os 6, 7
(split of the fines); 94-A (title revoked or suspended); 100 (ITUR transitional regime); 101 (agreement with the
professional associations); 103 (updating of ITED technicians).

## Units and conventions
* Money is `Cents` (`eur 500 = 50000`). Percentages of the fines are `Rate` in milli-percent and applied with
  `Law.scaled`, so no rounding is invented.
* Dates are `Law.Date`. The day of the event is not counted and the last day is inside the period.
* Administrative periods in days: «À contagem dos prazos administrativos previstos no presente
  decreto-lei aplicam-se as regras constantes do artigo 87.º do Código do Procedimento
  Administrativo» (art. 107, vigor 2017-08-01). They run in working days and an end on a day the
  service is closed moves (`fimPrazo`). These are the periods of arts. 69 n.º 1 c), 75 n.º 3,
  76 n.º 1 e), 78 n.º 2, 79 e), 83 n.º 2, 90 n.º 2 and 101. The year of art. 103 n.ºs 3 and 4 runs
  from date to date, and its end moves in the same way.
* Periods that are not administrative stay in continuous days: the 60 days of art. 64 n.º 1 a),
  between the interested person and the owners (CC art. 279 b) and e), `ccEnd`), the five days
  before the meeting of art. 64 n.º 4, and the 30 days of art. 100, which bound the application of
  a regime.
* The six months of art. 94-A n.º 4 and the year of art. 103 end on the same day of the month, or on
  its last day when that day does not exist (DL 47344/1966 [anexo] art. 279 c),
  `Law.Prazos.addMonths`). The six months are over when that day has passed: from 31 August, on 1
  March.
* Facts that the text leaves to judgment ("mesmos serviços e mesma tecnologia", "gravidade da infracção e a culpa",
  "danos para terceiros", habilitation of the technician) are `Bool` inputs.
* Data the statute takes from elsewhere (date of the "aviso" of artigo 106 n.º 2, date of entry into force) are parameters.

## Modelling choices and readings
* 64 n.º 1 a): the owners may oppose if they installed an equivalent collective infrastructure within 60 days of the
  communication; n.º 2 adds the vote of two thirds of the invested capital, only when the owners do not bear the cost
  (so, if they bear it, no vote at all is enough: `sem_oposicao_se_encargo`).
* 64 n.º 5: both conditions are cumulative ("cumulativamente").
* 67 n.º 2: the restriction to works up to class 2 applies to the technician who qualifies only through alínea d).
* 75 n.º 3: a refusal given after the 20 working days does not undo the tacit grant, which exists
  from the day after the last day of the period. An express grant gives the title from its own
  date. Other reading, of the CPA (DL 4/2015 [anexo] art. 130 n.º 2): there is no tacit grant if
  the notice of the decision is sent by the first working day after the end of the period.
* 90 n.º 2: the 60 days to claim seized objects are read as an administrative period, because the
  objects are claimed from ICP-ANACOM. If they are not one, they are continuous days.
* 89: the classification of n.os 5 and 6 is encoded as lists of (n.º, alínea); the alíneas "(Revogada.)" are not
  offences. n.º 4 is all "muito grave" (n.º 6, last words). The frame of n.os 8 and 10 for n.º 4 depends on the chapter of
  the matter: "capítulos ii, iii e iv" and "v e vi" are read as the chapters of this decree-law in which the provision
  concerned lies (artigo 87 is in chapter VII, artigo 105 in chapter VIII). The n.º 8 for n.º 1 is taken without chapter
  condition; all of artigos 6 to 26 lie in chapters II to IV, so both readings agree.
* 89 n.º 13: attempt and negligence halve both limits of the frame (Lei 99/2009 [corpo] art. 4,
  `quadroPorForma`). N.ºs 11, 12 and 14 (autarquias subject to the regime, duty not dispensed,
  saving of other regimes) are not computations and are left out.
* 90 n.º 1 b): "primeira parte da alínea s)" is a flag. "ambos" is read as n.os 2 and 3.
* 100 n.º 5: "entregues ... 30 dias após" is read as delivered on or after the 30th day; this makes the "sem prejuízo" of
  the end meaningful: the 30th day is covered by n.os 3 and 4 and by n.º 5 (`janela_100`).
* 101: the period ran in 2009, when art. 107 referred to «artigo 72.º do Código do Procedimento
  Administrativo» (DL 258/2009 [anexo] art. 107). It is counted by the present art. 107, of 2017,
  with the same result: that art. 72 (DL 442/1991 [anexo]) also left out «sábados, domingos e
  feriados».
* 79 f): «previamente» asks for a communication no later than the day of the training action, as
  `P001` reads the same words of 49 f). Other reading: strictly before that day.
* 103 n.º 4: the consequence "sob pena de revogação" is encoded as being liable to revocation.

## Findings
* 90 n.º 1 c) lists «alíneas f), g), h), o) e r) do n.º 1 e f) e i) do n.º 2, ambos do artigo
  anterior», but 89 n.º 1 r) is «(Revogada.)»: the sanction cites a provision that no longer has
  content (`privacao_refere_alinea_revogada`). The other cited alíneas still exist, so the sanction
  stays attached to them. The republication in DL 92/2017 (anexo 2) has the same text in both
  articles.

## Notes (not findings)
* 90 n.º 1 a) punishes with the loss of «objectos, equipamentos e dispositivos ilícitos» the offence
  of 89 n.º 2 z), which is now the connection to the network without the statement of
  responsibility. The equipment that does not conform is in alínea cc). The reference exists and has
  content, and the text does not prove that another alínea was meant.

## Left out
64 n.º 3 as to the Código Civil rules of convocation; 67 n.os 4, 5, 69, 76 n.os 3 (approval of the model), 78 n.os 1, 4,
83 and 91 n.os 1 to 5 (competences, approvals, cooperation); 94-A n.º 3 (audiência prévia); 103 n.os 1 and 2 beyond the
deadline (who must train, associations' duty).
-/

namespace Law.Acts.DL_123_2009.P002

open Law
open Law.Prazos (addMonths calendario ccEnd cpaEnd emFalta roll)

/-- `n` euros in cents. -/
def eur (n : Nat) : Cents := (n : Int) * 100

/-- Last day of an administrative period of `n` days that starts with an event on `inicio`.

Source: DL 123/2009 [decreto] art. 107 (vigor 2017-08-01);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def fimPrazo (inicio : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays n)

/-- Delivery on `entrega` is within an administrative period of `n` days that starts on `inicio`. -/
def noPrazoDias (inicio entrega : Date) (n : Nat) : Bool := decide (entrega ≤ fimPrazo inicio n)

/-- An optional delivery date is within `n` days of `inicio`; a missing delivery never is. -/
def entregueNoPrazo (inicio : Date) (entrega : Option Date) (n : Nat) : Bool :=
  match entrega with
  | some e => noPrazoDias inicio e n
  | none => false

/-! ## Artigo 64: opposition to an individual infrastructure -/

/-- A collective-use infrastructure and whether it can ensure the same services and the same technology. -/
structure InfraColetiva where
  mesmosServicos : Bool
  mesmaTecnologia : Bool

/-- It ensures "os mesmos serviços e a mesma tecnologia". -/
def InfraColetiva.equivalente (c : InfraColetiva) : Bool := c.mesmosServicos && c.mesmaTecnologia

/-- Facts of a request to install an individual infrastructure (artigo 64). -/
structure Pedido64 where
  /-- Date of the communication of the intention by the condómino, tenant or occupant. -/
  comunicacao : Date
  /-- Collective infrastructure the building already has (alínea b). -/
  existente : Option InfraColetiva
  /-- Collective infrastructure installed after the communication, with its date of installation (alínea a). -/
  instalada : Option (InfraColetiva × Date)
  /-- The owners decided not to install it (n.º 2). -/
  decidiramNaoInstalar : Bool
  /-- The 60 days elapsed and the collective infrastructure is not available (n.º 2). -/
  decorridoPrazoSemDisponibilidade : Bool
  /-- The owners bear the cost of altering the existing infrastructure. -/
  encargoDosProprietarios : Bool
  /-- Invested capital of the condóminos (any unit). -/
  capitalInvestido : Nat
  /-- Invested capital represented by the condóminos who vote for the opposition. -/
  capitalOpositor : Nat

/-- Opposition is allowed when, after the communication, the owners installed within 60 days a
collective infrastructure ensuring the same services and technology.

Source: DL 123/2009 [decreto] art. 64 n.º 1 a) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
b) e e) (vigor 1900-01-01). -/
def oposicaoAlineaA (p : Pedido64) : Bool :=
  match p.instalada with
  | some (c, d) =>
      c.equivalente && decide (d ≤ Date.ofDays (ccEnd calendario p.comunicacao.toDays 60))
  | none => false

/-- Source: DL 123/2009 [decreto] art. 64 n.º 1 b) (vigor 1900-01-01). Opposition is allowed when the building already has a collective
infrastructure ensuring the same services and technology. -/
def oposicaoAlineaB (p : Pedido64) : Bool :=
  match p.existente with
  | some c => c.equivalente
  | none => false

/-- Source: DL 123/2009 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Opposition by a vote of at least two thirds of the invested capital,
when the owners decided not to install (or the 60 days elapsed without it) and the cost is not theirs. -/
def oposicaoPorDeliberacao (p : Pedido64) : Bool :=
  (p.decidiramNaoInstalar || p.decorridoPrazoSemDisponibilidade) && !p.encargoDosProprietarios
    && decide (3 * p.capitalOpositor ≥ 2 * p.capitalInvestido)

/-- Source: DL 123/2009 [decreto] art. 64 n.º 1, n.º 2 (vigor 1900-01-01). The owners or the administration may oppose only in the
cases of n.º 1 a), n.º 1 b) or, by the vote, n.º 2. -/
def podeOporSe (p : Pedido64) : Bool :=
  oposicaoAlineaA p || oposicaoAlineaB p || oposicaoPorDeliberacao p

/-- Who convenes the assembly that considers the proposal. -/
inductive Convocante
  | condominoInteressado
  | emRepresentacaoDeArrendatarioOuOcupante
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 64 n.º 3 (vigor 1900-01-01). The assembly is convened by the interested condómino, or by one
acting for the tenant or occupant who wants the service. -/
def convocanteLegitimo : Convocante → Bool
  | .condominoInteressado => true
  | .emRepresentacaoDeArrendatarioOuOcupante => true
  | .outro => false

/-- Source: DL 123/2009 [decreto] art. 64 n.º 4 (vigor 1900-01-01). A proposal communicated after the convocation is added to the
agenda if the convened are notified at least five days before the meeting. -/
def aditamentoValido (notificacao reuniao : Date) : Bool := decide (notificacao.addDays 5 ≤ reuniao)

/-- Source: DL 123/2009 [decreto] art. 64 n.º 5 (vigor 1900-01-01). The individual infrastructure must be dismantled when both a
collective one with the same technology and services is installed and damage to third parties from the installation is proven. -/
def desmontagemObrigatoria (coletivaEquivalenteInstalada : Bool) (danosComprovados : Bool) : Bool :=
  coletivaEquivalenteInstalada && danosComprovados

/-- With the cost on the owners and no equivalent collective infrastructure, no vote allows the opposition, even unanimous. -/
theorem sem_oposicao_se_encargo (p : Pedido64) (h : p.encargoDosProprietarios = true)
    (ha : oposicaoAlineaA p = false) (hb : oposicaoAlineaB p = false) : podeOporSe p = false := by
  simp [podeOporSe, oposicaoPorDeliberacao, h, ha, hb]

/-- The two-thirds threshold is exactly "pelo menos": 2 of 3 units is enough, 1 of 3 and 66 of 100 are not. -/
theorem limiar_dois_tercos :
    (3 * 2 ≥ 2 * 3) ∧ ¬ (3 * 1 ≥ 2 * 3) ∧ ¬ (3 * 66 ≥ 2 * 100) ∧ (3 * 67 ≥ 2 * 100) := by decide

/-- After a communication on 4 March 2026, the 60th day is Sunday, 3 May: a collective
infrastructure installed on Monday, 4 May, still supports opposition under alínea a), and one
installed on the 5th does not. -/
theorem fim_ao_domingo_passa :
    let p (d : Date) : Pedido64 :=
      ⟨⟨2026, 3, 4⟩, none, some (⟨true, true⟩, d), false, false, false, 0, 0⟩
    oposicaoAlineaA (p ⟨2026, 5, 4⟩) = true ∧ oposicaoAlineaA (p ⟨2026, 5, 5⟩) = false := by
  decide +kernel

/-! ## Artigo 67: who may be an ITED designer -/

/-- The ways to be an ITED designer (artigo 67 n.º 1). -/
structure Qualificacao67 where
  /-- a) engineer or technical engineer in a professional body, who is considered qualified under the law on the
  qualification required to subscribe projects. -/
  engenheiroHabilitado : Bool
  /-- b) engineer or technical engineer registered after the recognition of equivalent qualifications. -/
  reconhecimentoEquivalente : Bool
  /-- c) citizen of the EU/EEA with equivalent qualifications, providing services, with prior declaration to the Ordem. -/
  cidadaoUEcomDeclaracaoPrevia : Bool
  /-- d) other technician registered with ICP-ANACOM as ITED designer on the date the decree-law entered into force. -/
  inscritoAnacomNaEntradaEmVigor : Bool

/-- Source: DL 123/2009 [decreto] art. 67 n.º 1 (vigor 2013-09-08). A person may be an ITED designer through any of the four ways. -/
def podeSerProjetista (q : Qualificacao67) : Bool :=
  q.engenheiroHabilitado || q.reconhecimentoEquivalente || q.cidadaoUEcomDeclaracaoPrevia || q.inscritoAnacomNaEntradaEmVigor

/-- Source: DL 123/2009 [decreto] art. 67 n.º 2 (vigor 2013-09-08). A designer by alínea d) alone may subscribe projects only for
buildings whose estimated budget is up to class 2; the others have no such limit. `classe` is the class of the work. -/
def podeSubscrever (q : Qualificacao67) (classe : Nat) : Bool :=
  q.engenheiroHabilitado || q.reconhecimentoEquivalente || q.cidadaoUEcomDeclaracaoPrevia
    || (q.inscritoAnacomNaEntradaEmVigor && decide (classe ≤ 2))

/-- A designer who is so only by alínea d) cannot subscribe a project of class 3 or higher, but can one of class 2. -/
theorem so_alinea_d_limitado :
    podeSubscrever ⟨false, false, false, true⟩ 2 = true ∧ podeSubscrever ⟨false, false, false, true⟩ 3 = false := by decide

/-- Whoever may subscribe some work is a designer (n.º 2 only narrows what a designer may subscribe). -/
theorem subscrever_implica_projetista (q : Qualificacao67) (c : Nat) :
    podeSubscrever q c = true → podeSerProjetista q = true := by
  cases q with | mk a b c' d => cases a <;> cases b <;> cases c' <;> cases d <;> simp [podeSubscrever, podeSerProjetista]

/-! ## Artigos 69 and 76: duties of the designer and of the installer, 78 and 79: training bodies -/

/-- Continuing training: in each period of five years, at least 50 hours. -/
def formacaoQuinquenalCumprida (horas : Nat) : Bool := decide (50 ≤ horas)

/-- Facts to assess the duties of an ITED designer (artigo 69 n.º 1). -/
structure Projetista69 where
  /-- a) the project follows artigo 70 and the technical norms. -/
  projetoConforme : Bool
  /-- b) a termo de responsabilidade was issued. -/
  emitiuTermo : Bool
  /-- Date of the signature of the technical project. -/
  assinaturaProjeto : Date
  /-- Date on which the termo was submitted to ANACOM. -/
  submissaoAnacom : Option Date
  /-- Date on which the termo was submitted to the dono da obra. -/
  submissaoDonoDaObra : Option Date
  /-- d) follows the work (by himself or an agent), notes it in the livro de obra. -/
  acompanhouObra : Bool
  /-- d) final confirmation in the book that the installation follows the project. -/
  confirmacaoFinal : Bool
  /-- e) hours of training in the five-year period, at a body of artigo 77. -/
  horasFormacaoQuinquenio : Nat

/-- The termo goes to ANACOM and to the dono da obra within 10 days of the signature of the
technical project.

Source: DL 123/2009 [decreto] art. 69 n.º 1 c) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def termoProjetistaNoPrazo (p : Projetista69) : Bool :=
  entregueNoPrazo p.assinaturaProjeto p.submissaoAnacom 10
    && entregueNoPrazo p.assinaturaProjeto p.submissaoDonoDaObra 10

/-- Source: DL 123/2009 [decreto] art. 69 n.º 1 a), b), c), d), e) (vigor 2017-08-01). The designer meets all the duties: project per norms,
termo issued and submitted on time, work followed with final confirmation, 50 hours of training per five years. -/
def projetistaCumpre (p : Projetista69) : Bool :=
  p.projetoConforme && p.emitiuTermo && termoProjetistaNoPrazo p && p.acompanhouObra && p.confirmacaoFinal
    && formacaoQuinquenalCumprida p.horasFormacaoQuinquenio

/-- Facts to assess the duties of an ITED installer (artigo 76 n.º 1). -/
structure Instalador76 where
  /-- a) the title is up to date; `exigeTitulo` is false when the installer needs none ("nos casos aplicáveis"). -/
  exigeTitulo : Bool
  tituloAtualizado : Bool
  /-- b) only conforming equipment and materials. -/
  equipamentosConformes : Bool
  /-- c) installed per the project and the technical norms. -/
  instaladoConformeProjeto : Bool
  /-- d) termo de execução issued. -/
  emitiuTermo : Bool
  /-- Date of the conclusion of the installation. -/
  conclusao : Date
  /-- e) submission dates of the termo to ANACOM, dono da obra, diretor da obra, diretor de fiscalização, proprietário
  or administração (in this order). -/
  submissoes : List (Option Date)
  /-- f) hours of training in the five-year period. -/
  horasFormacaoQuinquenio : Nat

/-- The termo is submitted to the five recipients within 10 days of the conclusion of the
installation.

Source: DL 123/2009 [decreto] art. 76 n.º 1 e) (vigor 2017-08-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def termoInstaladorNoPrazo (i : Instalador76) : Bool :=
  decide (i.submissoes.length = 5) && i.submissoes.all (fun s => entregueNoPrazo i.conclusao s 10)

/-- Source: DL 123/2009 [decreto] art. 76 n.º 1 a), b), c), d), e), f) (vigor 2017-08-01). The installer meets all the duties of the list. -/
def instaladorCumpre (i : Instalador76) : Bool :=
  (!i.exigeTitulo || i.tituloAtualizado) && i.equipamentosConformes && i.instaladoConformeProjeto && i.emitiuTermo
    && termoInstaladorNoPrazo i && formacaoQuinquenalCumprida i.horasFormacaoQuinquenio

/-- Source: DL 123/2009 [decreto] art. 76 n.º 4 (vigor 2017-08-01). The ITED may be connected to public networks or used to provide
public electronic communications only after the termo de execução was issued and submitted to ANACOM. -/
def ligacaoPermitida (termoEmitido termoSubmetidoAnacom : Bool) : Bool := termoEmitido && termoSubmetidoAnacom

/-- Project signed on 2 March 2026: the termo is on time on 16 March (10th working day), not on
17. -/
theorem prazo_10_dias_projetista :
    let p (d : Date) : Projetista69 :=
      ⟨true, true, ⟨2026, 3, 2⟩, some ⟨2026, 3, 16⟩, some d, true, true, 50⟩
    termoProjetistaNoPrazo (p ⟨2026, 3, 16⟩) = true ∧
      termoProjetistaNoPrazo (p ⟨2026, 3, 17⟩) = false := by
  decide +kernel

/-- 49 hours of training in the five years do not meet artigos 69 n.º 1 e) and 76 n.º 1 f); 50 do. -/
theorem formacao_limiar : formacaoQuinquenalCumprida 49 = false ∧ formacaoQuinquenalCumprida 50 = true := by decide

/-- The certification of a training body, express or tacit, is communicated by electronic means to
the central service of the training ministry within 10 days.

Source: DL 123/2009 [decreto] art. 78 n.º 2 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def certificacaoComunicadaNoPrazo (certificacao comunicacao : Date) : Bool :=
  noPrazoDias certificacao comunicacao 10

/-- Source: DL 123/2009 [decreto] art. 78 n.º 3 (vigor 2013-09-08). The certification procedure starts only after payment of the fees due,
at the filing of the request: the start is the later of filing and payment, and there is none without payment. -/
def inicioProcedimentoCertificacao (apresentacao : Date) (pagamentoTaxas : Option Date) : Option Date :=
  pagamentoTaxas.map (fun p => if apresentacao ≤ p then p else apresentacao)

/-- Facts to assess the duties of a training body (artigo 79). -/
structure Formadora79 where
  /-- a) gives the ITED courses, continuing training included, per artigo 77. -/
  ministraCursos : Bool
  /-- b) uses only equipment and premises that meet the ICP-ANACOM requirements. -/
  equipamentosEInstalacoesConformes : Bool
  /-- c) the trainers are duly qualified. -/
  formadoresHabilitados : Bool
  /-- d) periodic calibration of the equipment, documented in a plan. -/
  calibracaoDocumentada : Bool
  /-- End date of a course and the date of the information to ICP-ANACOM on trainees with and without success. -/
  fimDoCurso : Date
  informacaoAprovados : Option Date
  /-- f) prior communication of each action: date of the communication, start of the action, and whether it gave
  place, date and time. -/
  comunicacaoPrevia : Option Date
  inicioDaAcao : Date
  indicouLocalDataHora : Bool

/-- The information on trainees, per course, goes to ICP-ANACOM within 15 days of the end of the
course.

Source: DL 123/2009 [decreto] art. 79 e) (vigor 2013-09-08); DL 123/2009 [decreto] art. 107 (vigor
2017-08-01). -/
def informacaoFormandosNoPrazo (f : Formadora79) : Bool :=
  entregueNoPrazo f.fimDoCurso f.informacaoAprovados 15

/-- Source: DL 123/2009 [decreto] art. 79 f) (vigor 2013-09-08). Each training action is
communicated to ICP-ANACOM beforehand, at the latest on its day, with place, date and time. -/
def comunicacaoPreviaValida (f : Formadora79) : Bool :=
  match f.comunicacaoPrevia with
  | some c => decide (c ≤ f.inicioDaAcao) && f.indicouLocalDataHora
  | none => false

/-- Source: DL 123/2009 [decreto] art. 79 a), b), c), d), e), f) (vigor 2013-09-08). The training body meets all its duties. -/
def formadoraCumpre (f : Formadora79) : Bool :=
  f.ministraCursos && f.equipamentosEInstalacoesConformes && f.formadoresHabilitados && f.calibracaoDocumentada
    && informacaoFormandosNoPrazo f && comunicacaoPreviaValida f

/-! ## Artigo 75: professional title of the installer -/

/-- A decision of ICP-ANACOM on a request for the title: date and whether it grants it. -/
abbrev Decisao75 := Date × Bool

/-- Source: DL 123/2009 [decreto] art. 75 n.º 1 (vigor 2013-09-08). Practising as an installer of the kinds in the subalíneas i) and ii) of
the previous artigo depends on holding a valid title issued by ICP-ANACOM; the other installers need none here. -/
def podeExercer (categoriaIouII : Bool) (tituloValido : Bool) : Bool := !categoriaIouII || tituloValido

/-- Outside the n.º 2 case, ICP-ANACOM has 20 days from the regular filing (with the certificate
of qualifications) to decide. The request is tacitly granted when that period has ended by `hoje`
without a decision inside it.

Source: DL 123/2009 [decreto] art. 75 n.º 3 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def deferimentoTacito (pedidoRegular : Bool) (entrega : Date) (decisao : Option Decisao75)
    (hoje : Date) : Bool :=
  pedidoRegular && decide (fimPrazo entrega 20 < hoje)
    && decisao.all (fun d => decide (fimPrazo entrega 20 < d.1))

/-- Source: DL 123/2009 [decreto] art. 75 n.º 3 (vigor 2013-09-08). The proofs of submission of the request and of payment of the fee
count, for all legal effects, as the title during the tacit grant. -/
def valeComoTitulo (tacito : Bool) (comprovativoPedido comprovativoTaxa : Bool) : Bool :=
  tacito && comprovativoPedido && comprovativoTaxa

/-- The applicant holds the title on `hoje`: by an express grant already given or, outside the
EU/EEA recognition case, tacitly. In the recognition case the title is issued with the deferral
decision under the other law, so only an express grant counts.

Source: DL 123/2009 [decreto] art. 75 n.º 2 e n.º 3 (vigor 2013-09-08). -/
def temTitulo (reconhecimentoUE pedidoRegular : Bool) (entrega : Date)
    (decisao : Option Decisao75) (hoje : Date) (comprovativos : Bool) : Bool :=
  decisao.any (fun d => d.2 && decide (d.1 ≤ hoje)) ||
    (!reconhecimentoUE &&
      valeComoTitulo (deferimentoTacito pedidoRegular entrega decisao hoje)
        comprovativos comprovativos)

/-- Source: DL 123/2009 [decreto] art. 75 n.º 4 (vigor 2013-09-08). References to installers habilitados by ICP-ANACOM include the
professionals of the subalínea iii), unless the provision says otherwise. -/
def referenciaAbrangeSubalineaIII (contrarioNaNorma : Bool) : Bool := !contrarioNaNorma

/-- Request filed on 2 March 2026: 30 March is still inside ANACOM's time (20th working day), and
the tacit grant exists from 31 March. -/
theorem tacito_depois_de_20_dias_uteis :
    deferimentoTacito true ⟨2026, 3, 2⟩ none ⟨2026, 3, 30⟩ = false ∧
      deferimentoTacito true ⟨2026, 3, 2⟩ none ⟨2026, 3, 31⟩ = true := by
  decide +kernel

/-- A refusal on 25 March 2026 is in time and excludes the tacit grant. In continuous days the
period would have ended on 22 March. -/
theorem recusa_no_prazo_exclui_tacito :
    deferimentoTacito true ⟨2026, 3, 2⟩ (some (⟨2026, 3, 25⟩, false)) ⟨2026, 4, 10⟩ = false := by
  decide +kernel

/-- An express grant gives the title from its date, not before. -/
theorem titulo_desde_a_decisao :
    temTitulo false true ⟨2026, 3, 2⟩ (some (⟨2026, 3, 20⟩, true)) ⟨2026, 3, 19⟩ true = false ∧
      temTitulo false true ⟨2026, 3, 2⟩ (some (⟨2026, 3, 20⟩, true)) ⟨2026, 3, 20⟩ true = true := by
  decide +kernel

/-- Without the proofs of n.º 3, a grant given late still gives no title before its date. -/
example :
    temTitulo false true ⟨2026, 3, 2⟩ (some (⟨2026, 4, 15⟩, true)) ⟨2026, 4, 10⟩ false = false := by
  decide +kernel

/-- A refusal given after the 20 working days does not undo the tacit grant (reading in the
header). -/
theorem recusa_tardia_nao_desfaz :
    deferimentoTacito true ⟨2026, 3, 2⟩ (some (⟨2026, 3, 31⟩, false)) ⟨2026, 4, 10⟩ = true := by
  decide +kernel

/-- A decision of 2 April does not make the grant tacit on 25 March, when the 20 working days are
still running. -/
theorem sem_deferimento_tacito_antes_do_fim :
    deferimentoTacito true ⟨2026, 3, 2⟩ (some (⟨2026, 4, 2⟩, false)) ⟨2026, 3, 25⟩ = false := by
  decide +kernel

/-! ## Artigo 83: alteration of infrastructures in buildings -/

/-- Facts of an alteration of telecom infrastructures in a building (artigo 83). -/
structure Alteracao83 where
  /-- A simplified technical project was made before the alteration. -/
  projetoSimplificadoPrevio : Bool
  projetistaHabilitado : Bool
  instaladorHabilitado : Bool
  /-- Done per the ITED manual. -/
  conformeManual : Bool
  /-- Date of conclusion of the project, of the installation. -/
  conclusaoProjeto : Date
  conclusaoInstalacao : Date
  /-- Dates of delivery of the designer's termo to: dono de obra or administração, requesting condóminos, ICP-ANACOM. -/
  termosProjetista : List (Option Date)
  /-- Same for the installer's termo. -/
  termosInstalador : List (Option Date)

/-- The designer and the installer deliver their termos to the dono de obra or the administration,
to the requesting condóminos and to ICP-ANACOM within 10 days of the respective conclusion.

Source: DL 123/2009 [decreto] art. 83 n.º 2 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def termosEntreguesNoPrazo (a : Alteracao83) : Bool :=
  decide (a.termosProjetista.length = 3)
    && a.termosProjetista.all (fun s => entregueNoPrazo a.conclusaoProjeto s 10)
    && decide (a.termosInstalador.length = 3)
    && a.termosInstalador.all (fun s => entregueNoPrazo a.conclusaoInstalacao s 10)

/-- Source: DL 123/2009 [decreto] art. 83 n.º 1, n.º 2 (vigor 2013-09-08). The alteration complies with the artigo: simplified project made
beforehand by a qualified designer, installation by a qualified installer, per the ITED manual, and the termos delivered. -/
def alteracaoConforme (a : Alteracao83) : Bool :=
  a.projetoSimplificadoPrevio && a.projetistaHabilitado && a.instaladorHabilitado && a.conformeManual && termosEntreguesNoPrazo a

/-! ## Artigo 89: classification and frames of the fines -/

/-- Size of the offender, as in the frames of n.os 7 to 10. -/
inductive Porte
  | pessoaSingular
  | microempresa
  | pequenaEmpresa
  | mediaEmpresa
  | grandeEmpresa
  deriving DecidableEq, Repr

inductive Gravidade
  | grave
  | muitoGrave
  deriving DecidableEq, Repr

/-- A fine frame: minimum and maximum, in cents. -/
structure Intervalo where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- An offence is the pair (n.º of artigo 89, alínea). -/
abbrev Infracao := Nat × String

/-- Source: DL 123/2009 [decreto] art. 89 n.º 7 (vigor 2017-08-01). Frames of the "graves" of n.º 1, by size of the offender. -/
def quadroN7 : Porte → Intervalo
  | .pessoaSingular => ⟨eur 500, eur 7500⟩
  | .microempresa => ⟨eur 1000, eur 10000⟩
  | .pequenaEmpresa => ⟨eur 2000, eur 25000⟩
  | .mediaEmpresa => ⟨eur 4000, eur 50000⟩
  | .grandeEmpresa => ⟨eur 10000, eur 1000000⟩

/-- Source: DL 123/2009 [decreto] art. 89 n.º 8 (vigor 2017-08-01). Frames of the "muito graves" of n.º 1 and of n.º 4 on matter of chapters
II, III and IV. -/
def quadroN8 : Porte → Intervalo
  | .pessoaSingular => ⟨eur 1000, eur 20000⟩
  | .microempresa => ⟨eur 2000, eur 50000⟩
  | .pequenaEmpresa => ⟨eur 6000, eur 150000⟩
  | .mediaEmpresa => ⟨eur 10000, eur 450000⟩
  | .grandeEmpresa => ⟨eur 20000, eur 5000000⟩

/-- Source: DL 123/2009 [decreto] art. 89 n.º 9 (vigor 2017-08-01). Frames of the "graves" of n.os 2 and 3. -/
def quadroN9 : Porte → Intervalo
  | .pessoaSingular => ⟨eur 500, eur 5000⟩
  | .microempresa => ⟨eur 750, eur 7500⟩
  | .pequenaEmpresa => ⟨eur 1500, eur 15000⟩
  | .mediaEmpresa => ⟨eur 3000, eur 50000⟩
  | .grandeEmpresa => ⟨eur 7500, eur 250000⟩

/-- Source: DL 123/2009 [decreto] art. 89 n.º 10 (vigor 2017-08-01). Frames of the "muito graves" of n.os 2 and 3 and of n.º 4 on matter of
chapters V and VI. -/
def quadroN10 : Porte → Intervalo
  | .pessoaSingular => ⟨eur 1000, eur 10000⟩
  | .microempresa => ⟨eur 1500, eur 15000⟩
  | .pequenaEmpresa => ⟨eur 4000, eur 50000⟩
  | .mediaEmpresa => ⟨eur 8000, eur 250000⟩
  | .grandeEmpresa => ⟨eur 16000, eur 1000000⟩

/-- The alíneas of n.º 1 that are in force ("b)" and "r)" are "(Revogada.)"). -/
def existentesN1 : List String := ["a", "c", "d", "e", "f", "g", "h", "i", "j", "l", "m", "n", "o", "p", "q"]
/-- The alíneas of n.º 2 in force. -/
def existentesN2 : List String :=
  ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "n", "o", "r", "s", "u", "x", "z", "aa", "bb", "cc", "dd", "ee"]
/-- The alíneas of n.º 3 in force. -/
def existentesN3 : List String := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "n", "o", "q", "r", "s", "u", "x", "z"]
/-- The alíneas of n.º 4. -/
def existentesN4 : List String := ["a", "b", "c"]

/-- Source: DL 123/2009 [decreto] art. 89 n.º 5 (vigor 2017-08-01). The "contraordenações graves": d) and i) of n.º 1; d), i), j) and dd) of
n.º 2; d), h) and i) of n.º 3. -/
def graves : List Infracao :=
  [(1, "d"), (1, "i"), (2, "d"), (2, "i"), (2, "j"), (2, "dd"), (3, "d"), (3, "h"), (3, "i")]

/-- Source: DL 123/2009 [decreto] art. 89 n.º 6 (vigor 2017-08-01). The "contraordenações muito graves": the listed alíneas of n.os 1, 2 and
3 (n.º 4 is entirely muito grave and is handled in `gravidade`). -/
def muitoGraves : List Infracao :=
  [(1, "a"), (1, "c"), (1, "e"), (1, "f"), (1, "g"), (1, "h"), (1, "j"), (1, "l"), (1, "m"), (1, "n"), (1, "o"), (1, "p"), (1, "q"),
   (2, "a"), (2, "b"), (2, "c"), (2, "e"), (2, "f"), (2, "g"), (2, "h"), (2, "n"), (2, "o"), (2, "r"), (2, "s"), (2, "u"), (2, "x"),
   (2, "z"), (2, "aa"), (2, "bb"), (2, "cc"), (2, "ee"),
   (3, "a"), (3, "b"), (3, "c"), (3, "e"), (3, "f"), (3, "g"), (3, "j"), (3, "n"), (3, "o"), (3, "q"), (3, "r"), (3, "s"), (3, "u"),
   (3, "x"), (3, "z")]

/-- Source: DL 123/2009 [decreto] art. 89 n.º 5, n.º 6 (vigor 2017-08-01). The gravity of an offence; `none` for an alínea that is not an
offence in force. -/
def gravidade (i : Infracao) : Option Gravidade :=
  if graves.contains i then some .grave
  else if muitoGraves.contains i || (i.1 == 4 && existentesN4.contains i.2) then some .muitoGrave
  else none

/-- Source: DL 123/2009 [decreto] art. 89 n.º 7, n.º 8, n.º 9, n.º 10 (vigor 2017-08-01). The fine frame for an offence of gravity `g` of n.º
`par`, committed by an offender of size `p`; `capitulo` is the chapter of the matter, used only for n.º 4. `none` when the
artigo gives no frame. -/
def quadro (g : Gravidade) (par : Nat) (capitulo : Nat) (p : Porte) : Option Intervalo :=
  match g, par with
  | .grave, 1 => some (quadroN7 p)
  | .muitoGrave, 1 => some (quadroN8 p)
  | .muitoGrave, 4 =>
      if capitulo = 2 ∨ capitulo = 3 ∨ capitulo = 4 then some (quadroN8 p)
      else if capitulo = 5 ∨ capitulo = 6 then some (quadroN10 p)
      else none
  | .grave, 2 => some (quadroN9 p)
  | .grave, 3 => some (quadroN9 p)
  | .muitoGrave, 2 => some (quadroN10 p)
  | .muitoGrave, 3 => some (quadroN10 p)
  | _, _ => none

/-- How the offence was committed (89 n.º 13). -/
inductive Forma
  | dolo
  | negligencia
  | tentativa
  deriving DecidableEq, Repr

/-- The frame for the form of the offence: attempt and negligence halve the minimum and the maximum.
Every limit is a whole number of euros, so the halves are exact in cents.

Source: DL 123/2009 [decreto] art. 89 n.º 13 (vigor 2017-08-01); Lei 99/2009 [corpo] art. 4 (vigor
1900-01-01). -/
def quadroPorForma (f : Forma) (g : Gravidade) (par capitulo : Nat) (p : Porte) :
    Option Intervalo :=
  match f with
  | .dolo => quadro g par capitulo p
  | .negligencia | .tentativa => (quadro g par capitulo p).map fun q => ⟨q.min / 2, q.max / 2⟩

/-- A very serious offence of n.º 2 by a small company: 4000 € to 50 000 € with intent, 2000 € to
25 000 € by negligence. -/
theorem negligencia_reduz_a_metade :
    quadroPorForma .dolo .muitoGrave 2 0 .pequenaEmpresa = some ⟨eur 4000, eur 50000⟩ ∧
      quadroPorForma .negligencia .muitoGrave 2 0 .pequenaEmpresa =
        some ⟨eur 2000, eur 25000⟩ := by
  decide

/-- The halves lose no cent in any of the four tables. -/
theorem metades_exatas :
    ∀ q ∈ [quadroN7, quadroN8, quadroN9, quadroN10], ∀ p : Porte,
      2 * ((q p).min / 2) = (q p).min ∧ 2 * ((q p).max / 2) = (q p).max := by
  intro q hq p
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hq
  rcases hq with rfl | rfl | rfl | rfl <;> cases p <;> decide

/-- Source: DL 123/2009 [decreto] art. 89 n.º 3 i), n.º 1 (vigor 2017-08-01). Opposing an individual infrastructure outside the
situations of artigo 64 (n.º 1 a), b) and n.º 2) is the offence of 89 n.º 3 i). -/
def contraOrdenacaoOposicaoIndevida (p : Pedido64) (opos : Bool) : Bool := opos && !podeOporSe p

/-- Every alínea in force of n.os 1 to 4 has exactly one gravity: n.os 5 and 6 are a partition. -/
theorem classificacao_total_e_exclusiva :
    (∀ a ∈ existentesN1, (graves.contains (1, a) || muitoGraves.contains (1, a)) = true ∧
        !(graves.contains (1, a) && muitoGraves.contains (1, a)) = true) ∧
    (∀ a ∈ existentesN2, (graves.contains (2, a) || muitoGraves.contains (2, a)) = true ∧
        !(graves.contains (2, a) && muitoGraves.contains (2, a)) = true) ∧
    (∀ a ∈ existentesN3, (graves.contains (3, a) || muitoGraves.contains (3, a)) = true ∧
        !(graves.contains (3, a) && muitoGraves.contains (3, a)) = true) := by decide

/-- Every alínea listed in n.os 5 and 6 is an offence in force of the corresponding n.º. -/
theorem listas_so_com_alineas_existentes :
    (∀ i ∈ graves ++ muitoGraves,
      (i.1 = 1 ∧ i.2 ∈ existentesN1) ∨ (i.1 = 2 ∧ i.2 ∈ existentesN2) ∨ (i.1 = 3 ∧ i.2 ∈ existentesN3)) := by decide

/-- In each table the minimum and the maximum do not decrease with the size of the offender, and the minimum is below the maximum. -/
theorem quadros_monotonos :
    ∀ q ∈ [quadroN7, quadroN8, quadroN9, quadroN10],
      (∀ p, (q p).min < (q p).max) ∧
      (q .pessoaSingular).min ≤ (q .microempresa).min ∧ (q .microempresa).min ≤ (q .pequenaEmpresa).min ∧
      (q .pequenaEmpresa).min ≤ (q .mediaEmpresa).min ∧ (q .mediaEmpresa).min ≤ (q .grandeEmpresa).min ∧
      (q .pessoaSingular).max ≤ (q .microempresa).max ∧ (q .microempresa).max ≤ (q .pequenaEmpresa).max ∧
      (q .pequenaEmpresa).max ≤ (q .mediaEmpresa).max ∧ (q .mediaEmpresa).max ≤ (q .grandeEmpresa).max := by
  intro q hq
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hq
  rcases hq with rfl | rfl | rfl | rfl <;>
    refine ⟨fun p => ?_, ?_⟩ <;> first
      | (cases p <;> decide)
      | decide

/-- For the same size, the frame of a "muito grave" is above that of a "grave" (minimum and maximum), both for n.º 1 (n.os 7, 8)
and for n.os 2 and 3 (n.os 9, 10). -/
theorem muito_grave_acima_de_grave (p : Porte) :
    (quadroN7 p).min ≤ (quadroN8 p).min ∧ (quadroN7 p).max ≤ (quadroN8 p).max ∧
    (quadroN9 p).min ≤ (quadroN10 p).min ∧ (quadroN9 p).max ≤ (quadroN10 p).max := by
  cases p <;> decide

/-- An offence of n.º 4 on matter outside chapters II to VI has no frame (reading in the header: the chapter of the provision
concerned; artigos 87 and 105, to which n.º 4 a) and b) refer, are in chapters VII and VIII). -/
theorem n4_fora_dos_capitulos_sem_quadro (p : Porte) (c : Nat) (h : c = 1 ∨ c ≥ 7) :
    quadro .muitoGrave 4 c p = none := by
  have h1 : ¬ (c = 2 ∨ c = 3 ∨ c = 4) := by omega
  have h2 : ¬ (c = 5 ∨ c = 6) := by omega
  simp [quadro, h1, h2]

/-- In chapters II to IV the n.º 4 offences have the frame of n.º 8, in V and VI that of n.º 10, and the second is lower for every size. -/
theorem n4_quadros_por_capitulo (p : Porte) :
    quadro .muitoGrave 4 3 p = some (quadroN8 p) ∧ quadro .muitoGrave 4 5 p = some (quadroN10 p) ∧
    (quadroN10 p).max ≤ (quadroN8 p).max := by
  cases p <;> decide

/-! ## Artigo 90: accessory sanctions -/

/-- The accessory sanctions of n.º 1. -/
inductive Sancao
  | perdaDeObjetos
  | interdicaoDaAtividade
  | privacaoDeConcursos
  deriving DecidableEq, Repr

/-- Offences to which n.º 1 b) (interdiction of the activity) applies; the alínea s) of n.º 2 only in its first part. -/
def alvosInterdicao : List Infracao :=
  [(2, "e"), (2, "n"), (2, "o"), (2, "s"), (2, "u"), (2, "x"), (3, "e"), (3, "i"), (3, "j"), (3, "o"), (3, "q"), (3, "u")]

/-- Offences to which n.º 1 c) (deprivation of the right to take part in tenders) applies. -/
def alvosPrivacao : List Infracao := [(1, "f"), (1, "g"), (1, "h"), (1, "o"), (1, "r"), (2, "f"), (2, "i")]

/-- Source: DL 123/2009 [decreto] art. 90 n.º 1 (vigor 2013-09-08). Sanction `s` may be applied to the offence `i` when the gravity and the
culpa justify it (`justifica`). `primeiraParteS` says that the offence of n.º 2 s) is the one of its first part. Alínea a): loss of
the illicit objects, for 89 n.º 2 z); b) interdiction; c) deprivation. -/
def sancaoAplicavel (s : Sancao) (i : Infracao) (justifica : Bool) (primeiraParteS : Bool) : Bool :=
  justifica &&
    (match s with
     | .perdaDeObjetos => i == (2, "z")
     | .interdicaoDaAtividade => alvosInterdicao.contains i && (i != (2, "s") || primeiraParteS)
     | .privacaoDeConcursos => alvosPrivacao.contains i)

/-- Source: DL 123/2009 [decreto] art. 90 n.º 1 b), c) (vigor 2013-09-08). The interdiction and the deprivation last at most two years
(24 months). -/
def duracaoAdmissivel (s : Sancao) (meses : Nat) : Bool :=
  match s with
  | .perdaDeObjetos => true
  | _ => decide (meses ≤ 24)

/-- Seized objects that, after notification of the interested parties, are not claimed within 60
days are lost to the State. `reclamacao` is the date of the claim; one made after the last day does
not prevent the loss.

Source: DL 123/2009 [decreto] art. 90 n.º 2 (vigor 2013-09-08); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01). -/
def perdidoPorNaoReclamacao (notificacao hoje : Date) (reclamacao : Option Date) : Bool :=
  emFalta (fimPrazo notificacao 60) hoje reclamacao

/-- A claim inside the period keeps the objects, whatever the day. -/
theorem reclamacao_no_prazo_evita_perda (n hoje r : Date) (h : r ≤ fimPrazo n 60) :
    perdidoPorNaoReclamacao n hoje (some r) = false := by
  simp [perdidoPorNaoReclamacao, emFalta, h]

/-- Notified on 2 March 2026: the 60th working day is 27 May. A claim of the 28th is late. -/
example :
    fimPrazo ⟨2026, 3, 2⟩ 60 = ⟨2026, 5, 27⟩ ∧
      perdidoPorNaoReclamacao ⟨2026, 3, 2⟩ ⟨2026, 6, 8⟩ (some ⟨2026, 5, 28⟩) = true := by
  decide +kernel

/-- Source: DL 123/2009 [decreto] art. 90 n.º 4 (vigor 2013-09-08). A title attributed by ICP-ANACOM is suspended for the same period as
the interdiction applied to its holder (in months; none if there is no such title). -/
def suspensaoDoTitulo (interdicaoMeses : Option Nat) (tituloDoAnacom : Bool) : Option Nat :=
  if tituloDoAnacom then interdicaoMeses else none

/-- The deprivation of n.º 1 c) refers to alínea r) of 89 n.º 1, which is "(Revogada.)": it is not among the alíneas in force
and has no gravity and no fine frame. All the other targets of n.º 1 b) and c) exist and are offences. -/
theorem privacao_refere_alinea_revogada :
    ((1, "r") ∈ alvosPrivacao) ∧ ("r" ∉ existentesN1) ∧ gravidade (1, "r") = none ∧
    (∀ i ∈ alvosPrivacao, i ≠ (1, "r") → (gravidade i).isSome = true) ∧
    (∀ i ∈ alvosInterdicao, (gravidade i).isSome = true) := by decide

/-- The interdiction of the activity cannot be applied to an offence not in its list, nor that of n.º 2 s) outside the first part. -/
theorem interdicao_so_nos_alvos :
    sancaoAplicavel .interdicaoDaAtividade (2, "s") true false = false ∧
    sancaoAplicavel .interdicaoDaAtividade (2, "s") true true = true ∧
    sancaoAplicavel .interdicaoDaAtividade (1, "a") true true = false ∧
    sancaoAplicavel .perdaDeObjetos (2, "z") false true = false := by decide

/-! ## Artigo 91 n.os 6 and 7: destination of the fines -/

/-- Source: DL 123/2009 [decreto] art. 91 n.º 6, n.º 7 (vigor 2013-09-08). Shares of a fine (State, ICP-ANACOM, local authority) in
milli-percent: 60 % / 40 %, or 60 % / 20 % / 20 % when the proceedings began from a participation of a local authority. -/
def reparticaoCoimas (participacaoAutarquia : Bool) : Rate × Rate × Rate :=
  if participacaoAutarquia then (60000, 20000, 20000) else (60000, 40000, 0)

/-- The shares add to 100 % and so account for every cent, without rounding, in both cases. -/
theorem reparticao_total (b : Bool) (c : Cents) :
    (let r := reparticaoCoimas b
     scaled c r.1 + scaled c r.2.1 + scaled c r.2.2 = scaled c 100000) := by
  cases b <;> simp [reparticaoCoimas, scaled] <;> omega

/-- The State receives 60 % in both cases. -/
theorem estado_sempre_60 (b : Bool) : (reparticaoCoimas b).1 = 60000 := by cases b <;> rfl

/-! ## Artigo 94-A: title revoked or suspended -/

/-- Source: DL 123/2009 [decreto] art. 94-A n.º 1 (vigor 2013-09-08). The title is revoked when any element proving the requirements for its
issue is false. -/
def revogadoPorFalsidade (elementoFalso : Bool) : Bool := elementoFalso

/-- The measures of n.º 2. -/
inductive Medida94A
  | suspensao (meses : Nat)
  | revogacaoTotal
  | revogacaoParcial
  deriving DecidableEq, Repr

/-- Source: DL 123/2009 [decreto] art. 94-A n.º 2 (vigor 2013-09-08). ICP-ANACOM may suspend (up to six months) or revoke, totally or
partly, the title or certification, when the designer, installer or training body seriously or repeatedly breaches the duties of
artigos 43, 49, 69, 76 and 79; `artigoViolado` is that artigo. Which measure fits depends on the gravity and the culpa. -/
def medidaAdmissivel (grave reiterado : Bool) (artigoViolado : Nat) (m : Medida94A) : Bool :=
  (grave || reiterado) && [43, 49, 69, 76, 79].contains artigoViolado &&
    (match m with
     | .suspensao n => decide (n ≤ 6)
     | _ => true)

/-- After a revocation no new title may be issued before six months have elapsed from its date. The
same day six months later is still inside them.

Source: DL 123/2009 [decreto] art. 94-A n.º 4 (vigor 2013-09-08). -/
def novoTituloPermitido (revogacao hoje : Date) : Bool := decide (addMonths revogacao 6 < hoje)

/-- Source: DL 123/2009 [decreto] art. 94-A n.º 1, n.º 2, n.º 5 (vigor 2013-09-08). The infringer is notified to hand in the title
voluntarily at ICP-ANACOM, under pain of seizure, when it is revoked for falsity or a measure of n.º 2 is applied. -/
def notificadoParaEntregar (revogadoPorFalso : Bool) (medidaN2Aplicada : Bool) : Bool := revogadoPorFalso || medidaN2Aplicada

/-- A suspension of seven months is not admissible, one of six is; a grave breach of an artigo not in the list is not. -/
theorem suspensao_max_seis_meses :
    medidaAdmissivel true false 76 (.suspensao 6) = true ∧ medidaAdmissivel true false 76 (.suspensao 7) = false ∧
    medidaAdmissivel true false 70 .revogacaoTotal = false ∧ medidaAdmissivel false false 76 .revogacaoTotal = false := by decide

/-- Revoked on 31 August 2020: a new title is possible on 1 March 2021 but not on 28 February;
revoked on 15 March: possible on 16 September, not on the 15th. -/
theorem seis_meses_exatos :
    novoTituloPermitido ⟨2020, 8, 31⟩ ⟨2021, 2, 28⟩ = false ∧ novoTituloPermitido ⟨2020, 8, 31⟩ ⟨2021, 3, 1⟩ = true ∧
    novoTituloPermitido ⟨2020, 3, 15⟩ ⟨2020, 9, 15⟩ = false ∧
    novoTituloPermitido ⟨2020, 3, 15⟩ ⟨2020, 9, 16⟩ = true := by decide

/-! ## Artigo 100: transitional regime of the ITUR -/

/-- Last day of the transitional window: 30 days after the publication of the "aviso" of artigo 106 n.º 2 (ITUR manual). -/
def fimJanelaTransitoria (aviso : Date) : Date := aviso.addDays 30

/-- Source: DL 123/2009 [decreto] art. 100 n.º 1 (vigor 1900-01-01). Alterations of private ITUR made up to 30 days after the aviso must
provide space for fibre equipment and cabling, its entry and its connection to existing infrastructures by more than one
electronic communications company. -/
def n1Aplica (alteracao aviso : Date) : Bool := decide (alteracao ≤ fimJanelaTransitoria aviso)

/-- Source: DL 123/2009 [decreto] art. 100 n.º 1, n.º 2 (vigor 1900-01-01). The alteration meets the requirements: space, entry and connection
for more than one company, and interconnections with spaces suited to the number of cables and of buildings. -/
def alteracaoItur (privada espaco entradaELigacaoVariasEmpresas interligacoesAdequadas : Bool) : Bool :=
  !privada || (espaco && entradaELigacaoVariasEmpresas && interligacoesAdequadas)

/-- Source: DL 123/2009 [decreto] art. 100 n.º 3 (vigor 1900-01-01). The regime of n.os 1 and 2 also applies to private ITUR whose licensing
processes are filed after the entry into force and up to 30 days after the aviso. -/
def n3Aplica (entradaEmVigor entrega aviso : Date) : Bool :=
  decide (entradaEmVigor < entrega) && decide (entrega ≤ fimJanelaTransitoria aviso)

/-- Source: DL 123/2009 [decreto] art. 100 n.º 4 (vigor 1900-01-01). Public ITUR whose processes are filed in the same window must have
tubing suited to fibre, copper pairs and coaxial cabling, for more than one company. -/
def n4Cumpre (fibra paresCobre coaxial maisDeUmaEmpresa : Bool) : Bool := fibra && paresCobre && coaxial && maisDeUmaEmpresa

/-- Source: DL 123/2009 [decreto] art. 100 n.º 5 (vigor 1900-01-01). The ITUR design and installation regime of chapter V is mandatory for
subdivisions and urbanisation works whose processes are filed 30 days after the aviso or later. -/
def n5Obrigatorio (entrega aviso : Date) : Bool := decide (fimJanelaTransitoria aviso ≤ entrega)

/-- A process filed after the entry into force is always under n.º 3/4 or n.º 5, never neither; on the 30th day after the aviso it is
under both (hence the "sem prejuízo" of n.º 5). -/
theorem janela_100 (v e a : Date) (hv : v < e) :
    (n3Aplica v e a = true ∨ n5Obrigatorio e a = true) ∧
    (n3Aplica v e a = true ∧ n5Obrigatorio e a = true → e.key = (fimJanelaTransitoria a).key) := by
  have hv' : v.key < e.key := hv
  have h1 : n3Aplica v e a = true ↔ e.key ≤ (fimJanelaTransitoria a).key := by
    simp only [n3Aplica, Bool.and_eq_true, decide_eq_true_eq]
    exact ⟨fun h => h.2, fun h => ⟨hv', h⟩⟩
  have h2 : n5Obrigatorio e a = true ↔ (fimJanelaTransitoria a).key ≤ e.key := by
    simp only [n5Obrigatorio, decide_eq_true_eq]
    exact Iff.rfl
  rw [h1, h2]
  omega

/-! ## Artigo 101: agreement with the professional associations -/

/-- ICP-ANACOM and the professional associations must agree, within 30 days of the entry into
force of the decree-law, the terms of the supply of the information of the other provisions.

Source: DL 123/2009 [decreto] art. 101 (vigor 1900-01-01); DL 123/2009 [decreto] art. 107 (vigor
2017-08-01). -/
def acordoNoPrazo (entradaEmVigor acordo : Date) : Bool :=
  noPrazoDias entradaEmVigor acordo 30

/-! ## Artigo 103: updating of ITED technicians -/

/-- The training actions must be done within one year of the publication of the aviso of artigo 106
n.º 2. The last day is inside and, if the service is closed on it, passes to the next working day.

Source: DL 123/2009 [decreto] art. 103 n.ºs 3 e 4 (vigor 1900-01-01); DL 123/2009 [decreto] art. 107
(vigor 2017-08-01); DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01). -/
def prazoFormacaoFim (aviso : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths aviso 12).toDays)

/-- Aviso of 29 February 2024: the year ends on Friday, 28 February 2025. -/
example : prazoFormacaoFim ⟨2024, 2, 29⟩ = ⟨2025, 2, 28⟩ := by
  decide +kernel

/-- A technician not covered by a professional association must prove to ICP-ANACOM, within that
year, that the training was done, otherwise the registration is liable to revocation. `prova` is the
date of the proof, `hoje` the date of the assessment: nothing is missing before the year has ended.

Source: DL 123/2009 [decreto] art. 103 n.ºs 3 e 4 (vigor 1900-01-01). -/
def inscricaoSujeitaARevogacao (naoAbrangidoPorAssociacao : Bool) (aviso hoje : Date)
    (prova : Option Date) : Bool :=
  naoAbrangidoPorAssociacao && emFalta (prazoFormacaoFim aviso) hoje prova

/-- Aviso of 10 January 2020: the year ends on Sunday, 10 January 2021, so the proof of the 11th is
in time and that of the 12th is not. Without proof, or with one of a later day, the registration is
exposed from the 12th. -/
theorem prazo_um_ano :
    inscricaoSujeitaARevogacao true ⟨2020, 1, 10⟩ ⟨2021, 1, 11⟩ none = false ∧
    inscricaoSujeitaARevogacao true ⟨2020, 1, 10⟩ ⟨2021, 1, 12⟩ none = true ∧
    inscricaoSujeitaARevogacao true ⟨2020, 1, 10⟩ ⟨2021, 1, 11⟩ (some ⟨2021, 1, 12⟩) = false ∧
    inscricaoSujeitaARevogacao true ⟨2020, 1, 10⟩ ⟨2022, 1, 1⟩ (some ⟨2021, 1, 11⟩) = false ∧
    inscricaoSujeitaARevogacao true ⟨2020, 1, 10⟩ ⟨2022, 1, 1⟩ (some ⟨2021, 1, 12⟩) = true := by
  decide +kernel

end Law.Acts.DL_123_2009.P002
