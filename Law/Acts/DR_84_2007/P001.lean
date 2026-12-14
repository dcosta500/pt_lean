import Law.Common
import Law.Prazos.Counting

/-!
# DR 84/2007 (regulation of the Lei de Estrangeiros): travel documents, visa files, opinions, proof of requirements

"LE" is Lei 23/2007 and "DR 13" an article of this regulation. "LE" definitions are helpers for comparison: they encode
only the sentence quoted.

## Articles formalized
DR 3, 4, 8-C, 12, 13, 17, 18-B, 20, 21, 23, 23-A, 23-B, 24-B, 31-A, 34, 35, 37, 40, 42, 42-A, 42-C, 42-F, 42-G, 42-H.

## Modelling choices and readings
* Periods in months and years use `Law.Prazos.addMonths` (CC 279 c)). Periods in days that run in the procedure are
  counted under CPA 87 (`cpaEnd`: first day excluded, only business days, end moved to an open day); the 90 days to
  take out health insurance (DR 12 n.º 4) are not a procedural act and are counted under CC 279 (`ccEnd`). Days are
  `Date.toDays` numbers and the calendar `C` is a parameter.
* The regulation does not say from when the 20 days of DR 21 n.º 4 run; the day of the request for the opinion is used.
  The same goes for the 5 days of DR 20 n.º 9 (the day of the grant is used).
* DR 23 n.ºs 2 to 5 are read as the proof of the exceptional situation (n.º 1) in the cases they cover. In n.º 2 the
  list "a); b); ou c)" is read as a) and one of b) or c); see `estudo23_leituras`.
  The reason: b) and c) are the two branches of LE 62 n.º 6 c), which b) cites, and there the
  school's acceptance is cumulative with the hosting or the lodging.
* DR 21 n.º 1 asks for proof of "alíneas a) e b)" of LE 57, which are alternatives there ("ou"); one is enough here.
* DR 42-G n.º 2 and 42-H n.º 2 are read literally, as cumulative lists; `recibos42G_leituras` gives the cases where a
  promise of contract without payslips matters.
* DR 12 n.º 1 f) is "sem prejuízo" of DR 13 n.º 4, which is about short-lived travel documents and not about means of
  subsistence; DR 13 n.ºs 1 g) and 2 (declaration of responsibility) are used where DR 12 n.º 3 c) needs them.
* Amounts (RMMG, the means required by Portaria 1563/2007), the minimum age for volunteers and every judgment left to
  the authorities are parameters.

## Findings
1. DR 13 n.º 4 (`excecao_falha`, `excecao_paradoxo`): the exception covers documents "cujo período de validade seja
   inferior a três meses", while the rule it relaxes (DR 4, DR 13 n.º 1 c)) asks for three months beyond the stay. A
   document with three months or more left, but less than three months beyond the stay, meets neither, although a
   document that expires earlier can be accepted. Depends on reading "período de validade" as the validity left on the
   day the visa is affixed; if it means the margin beyond the stay, there is no gap (`excecao_margem_cobre`).
2. DR 17 n.ºs 2 and 3 (`curta_acima_da_lei`, `multiplas_com_lei`): they allow validity up to five years "para efeitos"
   of LE 51 n.ºs 2 and 3, but the current LE 51 n.º 2 speaks of "um prazo de validade de um ano" and n.º 3 is revoked.
   Depends on reading one year as a maximum and on looking at national law only (the EU Visa Code
   is not in the DB). The formula "republicada em anexo à Lei n.º 29/2012" dates the DR's wording
   and does not fix the LE's version (the reference is dynamic): an implementing regulation does
   not outlive the rule it implements (CPA 143 n.º 1 and 145 n.º 2). Even read statically, the
   conflict with LE 51 n.º 2 in force stays.
3. DR 20 n.º 1 d) (`independente_impossivel`): the IEFP declaration that "a promessa ou contrato de trabalho" refers to an
   available offer is asked for without "quando aplicável" (contrast c)), so a self-employed applicant, who has no
   employment contract, can never complete the file. LE 54 n.º 1 c), the visa concerned, now covers only
   "atividade profissional independente". Reading d) as tied to a) removes the problem
   (`leituras20`), but n.º 6 sends the worker the documents "referidos nas alíneas a) ou b) e d)",
   which fits the literal reading.
4. DR 31-A n.º 2 (`semVisto_vazia`): a remote worker without the visa is sent to the procedure of "n.º 2 e seguintes" of
   LE 88 and 89 "na sua redação atual", but n.º 2 of both is revoked and what is left there defines no
   application without a visa. Depends on reading the reference as following later amendments.
5. DR 34 a) (`estudante_recusado`): a higher-education student must meet "os n.os 2 e 4" of LE 62, but n.º 2 is
   now about researchers (contract, hosting agreement, or admission with a research grant or a declaration of the
   institution). Literally, a student who meets n.º 4 with own resources is refused. Depends on applying n.º 2
   to students; if it binds only researchers the reference to it is merely empty.
6. DR 12 n.º 1 g) and 23-A n.º 2 (`regresso_sazonal_curta`, `regresso_sazonal_longa`): the return ticket is asked of every
   applicant except for residence visas, and for long seasonal work it "pode ser dispensada"; LE 52 n.º 2 exempts all
   seasonal workers, short and long. Depends on DR 12 n.º 1 applying together with the list of DR 17-A.

## Observations that are not findings
* DR 4 asks for three months beyond the stay where LE 9 n.º 2 only asks for more than the stay (`margem_vs_lei`).
* DR 40 n.º 2 says "três dias" and LE 14 n.º 1 "três dias úteis": the same under CPA 87 c), shorter under CC 279
  (`declaracao_cc_le`, `declaracao_exemplo`).
* DR 23 n.º 2 accepts a programme of exactly one year, DR 23-B does not (`um_ano_exato`):
  LE 54 n.º 1 gives the visa for a "período inferior a um ano", but its alínea f) says "igual ou
  inferior a um ano" for study programmes, which DR 23 n.º 2 follows; an extension is possible
  (LE 72 n.º 1 e)).
* DR 24-B n.º 2 counts unmarried partners (LE 100 n.º 1) as family, LE 58 n.º 5 refers only to LE 99 n.º 1
  (`familia24B_vs_lei`); LE 100 n.º 2 may justify it.

## Left out
Who issues forms and passes on documents (DR 3 n.ºs 3-4, 21 n.º 2, 24-B n.º 3, 35 n.ºs 1-3 and 5-8, 42-A n.ºs 4-8), the checks of
DR 13 n.º 1 without a measurable condition, DR 13 n.º 3 (presence of the applicant, at the
consul's discretion), and the advertising and selection channels of DR 20 n.ºs 3, 4, 6, 7 and 8.
-/

namespace Law.Acts.DR_84_2007.P001

open Law.Prazos (Cal cpaEnd ccEnd addMonths addC roll ccOpen firstFrom_hit firstFrom_ge firstFrom_le firstFrom_le_of
  addC_ge addC_succ roll_ge)

/-! ## Ports, minors -/

/-- Source: DR 84/2007 [corpo] art. 3 n.ºs 1 e 2 (vigor 1900-01-01). An access permit for the international zone of a port,
granted on `concessao`, may run to `fim` if that is not beyond the time strictly needed for its purpose (`necessario`), or,
when purpose and frequency justify it, up to one year. -/
def acessoPortoValido (concessao necessario fim : Date) (finalidadeEFrequenciaJustificam : Bool) : Bool :=
  decide (fim ≤ necessario) || (finalidadeEFrequenciaJustificam && decide (fim ≤ addMonths concessao 12))

/-- Source: DR 84/2007 [corpo] art. 8-C n.ºs 1 e 2 (vigor 1900-01-01). Whether the border authorities treat a person as
under 18: without documents and in doubt, yes, until the competent authorities determine the age, which then decides. -/
def tratadoComoMenor (semDocumentos duvida : Bool) (idadeDeterminada : Option Nat) : Bool :=
  match idadeDeterminada with
  | some i => decide (i < 18)
  | none => semDocumentos && duvida

/-! ## Validity of the travel document -/

/-- The document outlives the last day of the stay (or of the stay applied for) by at least three months. -/
def margemTresMeses (fimEstada validade : Date) : Bool := decide (addMonths fimEstada 3 ≤ validade)

/-- The circumstances DR 13 n.º 4 requires apart from the dates. -/
structure Excecao where
  /-- "razões urgentes de carácter humanitário ou de interesse nacional" or similar ("nomeadamente") -/
  razaoExcecional : Bool
  garantiaRegressoIntacta : Bool
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 13 n.º 4 (vigor 2022-10-30). Exceptionally a visa may be put in a document whose validity
left on the day `hoje` is under three months, if it outlives the visa and the guarantee of return is not compromised. -/
def vistoExcecional (x : Excecao) (hoje fimVisto validade : Date) : Bool :=
  x.razaoExcecional && x.garantiaRegressoIntacta && decide (validade < addMonths hoje 3) && decide (fimVisto < validade)

/-- The other reading of DR 13 n.º 4: less than three months of margin beyond the visa. -/
def vistoExcecionalMargem (x : Excecao) (fimVisto validade : Date) : Bool :=
  x.razaoExcecional && x.garantiaRegressoIntacta && decide (validade < addMonths fimVisto 3) &&
    decide (fimVisto < validade)

/-- Source: DR 84/2007 [corpo] art. 13 n.º 1 c) e n.º 4 (vigor 2022-10-30). The consular check of the document's validity: it must
exceed the end of the stay applied for by at least three months, unless the exceptional case applies. -/
def validadeNoPedido (x : Excecao) (hoje fim validade : Date) : Bool :=
  margemTresMeses fim validade || vistoExcecional x hoje fim validade

/-- Source: DR 84/2007 [corpo] art. 13 n.º 1 g) e n.º 2 (vigor 2022-10-30). A declaration of responsibility is accepted only with
proof of the financial capacity of the person who signs it. -/
def termoAceite (apresentado capacidadeFinanceiraProvada : Bool) : Bool := apresentado && capacidadeFinanceiraProvada

/-- Source: DR 84/2007 [corpo] art. 4 (vigor 1900-01-01). Validity of the document for entering and leaving Portugal: three months beyond
the intended stay, except on re-entry of a foreign resident or in the exceptional visa cases. -/
def validadeNaFronteira (reentradaResidente casoExcecional : Bool) (fimEstada validade : Date) : Bool :=
  reentradaResidente || casoExcecional || margemTresMeses fimEstada validade

/-- LE 9 n.º 2: "A validade do documento de viagem deve ser superior à duração da estada, salvo quando se tratar da
reentrada de um cidadão estrangeiro residente no País." -/
def validadeLE (reentradaResidente : Bool) (fimEstada validade : Date) : Bool :=
  reentradaResidente || decide (fimEstada < validade)

/-- Documents good under LE 9 n.º 2 but not under DR 4: exactly those that outlive the stay by less than three months. -/
theorem margem_vs_lei (fim v : Date) :
    (validadeLE false fim v = true ∧ validadeNaFronteira false false fim v = false) ↔
      (fim < v ∧ ¬ addMonths fim 3 ≤ v) := by
  simp [validadeLE, validadeNaFronteira, margemTresMeses]

/-- With three months or more left today, but not three months beyond the stay, no exceptional reason helps. -/
theorem excecao_falha (x : Excecao) (hoje fim v : Date) (h1 : addMonths hoje 3 ≤ v) (h2 : v < addMonths fim 3) :
    validadeNoPedido x hoje fim v = false := by
  have a : ¬ addMonths fim 3 ≤ v := Nat.not_le.mpr h2
  have b : ¬ v < addMonths hoje 3 := Nat.not_lt.mpr h1
  simp [validadeNoPedido, margemTresMeses, vistoExcecional, a, b]

/-- Same day, same one-month stay, same urgent reason: the document valid to 1 March is accepted, the one valid to
20 April is not. -/
theorem excecao_paradoxo :
    validadeNoPedido ⟨true, true⟩ ⟨2026, 1, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 3, 1⟩ = true ∧
    validadeNoPedido ⟨true, true⟩ ⟨2026, 1, 10⟩ ⟨2026, 2, 10⟩ ⟨2026, 4, 20⟩ = false := by decide

/-- On the margin reading, every document that outlives the visa passes by the rule or by the exception. -/
theorem excecao_margem_cobre (fim v : Date) (h : fim < v) :
    (margemTresMeses fim v || vistoExcecionalMargem ⟨true, true⟩ fim v) = true := by
  by_cases a : addMonths fim 3 ≤ v
  · simp [margemTresMeses, a]
  · have b : v < addMonths fim 3 := Nat.not_le.mp a
    simp [vistoExcecionalMargem, b, h]

/-! ## The documents of a visa application -/

inductive TipoVisto | escala | curtaDuracao | estadaTemporaria | residencia | procuraTrabalho
  deriving DecidableEq

inductive Documento
  /-- n.º 1 a): two photographs or a digital facial image -/
  | fotografias
  /-- n.º 1 b) -/
  | documentoViagem
  /-- n.º 1 c) -/
  | registoCriminal
  /-- n.º 1 e) -/
  | seguroViagem
  /-- n.º 1 f) -/
  | meiosSubsistencia
  /-- n.º 1 g) -/
  | transporteRegresso
  /-- the documents asked for that type of visa only -/
  | especificos
  /-- n.º 5 -/
  | autorizacaoParentalOuRepresentante
  deriving DecidableEq

structure Pedido where
  tipo : TipoVisto
  idade : Nat
  /-- minor subject to parental responsibilities, or "maior acompanhado" -/
  menorOuAcompanhado : Bool
  /-- diplomatic, service, special or official passport -/
  passaporteOficial : Bool
  /-- national of a State of the CPLP mobility agreement, or of one to which it was extended (LE 52-A) -/
  cplp : Bool
  /-- declaration of responsibility accepted under DR 13 n.º 2 -/
  termoResponsabilidade : Bool
  /-- n.º 2: the authority used its power to waive proof of means -/
  meiosDispensados : Bool
  /-- n.º 4: waiving insurance may protect national interests of foreign or development policy or similar -/
  interesseNacional : Bool
  /-- n.º 4: the mission decided, case by case, to make the exception -/
  excecaoSeguro : Bool
  /-- n.º 6: the applicant proved that insurance cannot be obtained -/
  seguroImpossivel : Bool
  /-- n.º 6: the exemption ("podem ser isentos") was granted -/
  isencaoSeguro : Bool

/-- DR 12 n.º 4: the mission's exception to the travel insurance applies to this applicant. -/
def excecaoSeguroAplica (p : Pedido) : Bool := p.excecaoSeguro && (p.passaporteOficial || p.interesseNacional)

/-- Source: DR 84/2007 [corpo] art. 12 n.ºs 1 a 7 (vigor 2024-01-18). Whether a document must be in the file of a visa application, with
the criminal record limited to long-stay and job-seeking visas and to applicants of 16 or more, and all the waivers. -/
def exigido (p : Pedido) : Documento → Bool
  | .fotografias => true
  | .documentoViagem => true
  | .registoCriminal =>
      (p.tipo == .estadaTemporaria || p.tipo == .residencia || p.tipo == .procuraTrabalho) && decide (16 ≤ p.idade)
  | .seguroViagem => !(p.cplp || excecaoSeguroAplica p || (p.seguroImpossivel && p.isencaoSeguro))
  | .meiosSubsistencia => !((p.passaporteOficial && p.meiosDispensados) || (p.cplp && p.termoResponsabilidade))
  | .transporteRegresso => !(p.tipo == .residencia || p.cplp)
  | .especificos => !p.cplp
  | .autorizacaoParentalOuRepresentante => p.menorOuAcompanhado

/-- Source: DR 84/2007 [corpo] art. 12 n.º 1 c) (vigor 2024-01-18). Whether a country may issue the criminal record certificate: that of
nationality, or one where the applicant has lived for more than a year on the day `hoje`. -/
def paisRegistoCriminal (nacionalidade : Bool) (resideDesde : Option Date) (hoje : Date) : Bool :=
  nacionalidade || match resideDesde with
    | some d => decide (addMonths d 12 < hoje)
    | none => false

/-- Source: DR 84/2007 [corpo] art. 12 n.º 4 (vigor 2024-01-18). When travel insurance was waived by the mission, last day to take out
adequate health insurance: 90 days after entry. -/
def fimSeguroSaude (C : Cal) (p : Pedido) (entrada : Nat) : Option Nat :=
  if excecaoSeguroAplica p then some (ccEnd C entrada 90) else none

/-- LE 52 n.º 2: the return ticket is asked for temporary-stay, job-seeking and short-stay visas, "com a exceção dos requerentes de
visto de curta duração para trabalho sazonal ou estada temporária para o mesmo fim". -/
def regressoLE (t : TipoVisto) (sazonal : Bool) : Bool :=
  (t == .estadaTemporaria || t == .procuraTrabalho || t == .curtaDuracao) && !sazonal

/-- Every short-stay seasonal applicant outside the CPLP regime must bring the return ticket under DR 12, not under LE 52. -/
theorem regresso_sazonal_curta (p : Pedido) (ht : p.tipo = .curtaDuracao) (hc : p.cplp = false) :
    exigido p .transporteRegresso = true ∧ regressoLE p.tipo true = false := by
  simp [exigido, regressoLE, ht, hc]

/-! ## Short-stay visas -/

inductive Entradas | uma | duas | multiplas
  deriving DecidableEq

structure VistoCurto where
  entradas : Entradas
  inicio : Date
  fim : Date
  /-- issued "para efeitos do n.º 3 do artigo 51.º" of the LE -/
  aoAbrigo51n3 : Bool

/-- Source: DR 84/2007 [corpo] art. 17 n.ºs 1 a 3 (vigor 1900-01-01). Terms of a short-stay visa: proof of the purpose and conditions of the
stay, validity of at most five years and, for the multiple-entry visa of n.º 3, of at least six months. -/
def vistoCurtoOk (provaObjetivoECondicoes : Bool) (v : VistoCurto) : Bool :=
  provaObjetivoECondicoes && decide (v.fim ≤ addMonths v.inicio 60) &&
    (!v.aoAbrigo51n3 || (v.entradas == .multiplas && decide (addMonths v.inicio 6 ≤ v.fim)))

/-- LE 51 n.º 2: "O visto pode ser concedido com um prazo de validade de um ano", read as a maximum. -/
def validadeCurtaLE (v : VistoCurto) : Bool := decide (v.fim ≤ addMonths v.inicio 12)

/-- Any visa of more than one and up to five years meets DR 17 n.º 2 and exceeds LE 51 n.º 2. -/
theorem curta_acima_da_lei (v : VistoCurto) (hn : v.aoAbrigo51n3 = false) (h1 : addMonths v.inicio 12 < v.fim)
    (h2 : v.fim ≤ addMonths v.inicio 60) : vistoCurtoOk true v = true ∧ validadeCurtaLE v = false := by
  have a : ¬ v.fim ≤ addMonths v.inicio 12 := Nat.not_le.mpr h1
  simp [vistoCurtoOk, validadeCurtaLE, hn, h2, a]

/-- Of the multiple-entry visas of DR 17 n.º 3, only those of six to twelve months also respect LE 51 n.º 2. -/
theorem multiplas_com_lei (v : VistoCurto) (hn : v.aoAbrigo51n3 = true)
    (h : vistoCurtoOk true v = true ∧ validadeCurtaLE v = true) :
    v.entradas = .multiplas ∧ addMonths v.inicio 6 ≤ v.fim ∧ v.fim ≤ addMonths v.inicio 12 := by
  simp [vistoCurtoOk, validadeCurtaLE, hn] at h
  exact ⟨h.1.2.1, h.1.2.2, h.2⟩

/-! ## Remote work -/

inductive Situacao | subordinado | independente
  deriving DecidableEq

structure ProvaRemota where
  contratoTrabalho : Bool
  promessaTrabalho : Bool
  declaracaoEmpregador : Bool
  contratoSociedade : Bool
  contratoServicos : Bool
  propostaServicos : Bool
  documentoServicosPrestados : Bool
  /-- income from the professional activity in each of the last three months -/
  rend1 : Cents
  rend2 : Cents
  rend3 : Cents
  residenciaFiscal : Bool

/-- The average of the last three months is at least four minimum monthly wages (written without division). -/
def rendimentoRemoto (rmmg : Cents) (p : ProvaRemota) : Bool := decide (3 * (4 * rmmg) ≤ p.rend1 + p.rend2 + p.rend3)

/-- Source: DR 84/2007 [corpo] art. 18-B (vigor 2022-10-30). File for the temporary-stay visa for remote work: one document of the
link (a promise of contract or a written proposal is enough), the income and the tax residence. -/
def remotoEstadaTemporaria (rmmg : Cents) (s : Situacao) (p : ProvaRemota) : Bool :=
  (match s with
    | .subordinado => p.contratoTrabalho || p.promessaTrabalho || p.declaracaoEmpregador
    | .independente => p.contratoSociedade || p.contratoServicos || p.propostaServicos || p.documentoServicosPrestados) &&
  rendimentoRemoto rmmg p && p.residenciaFiscal

/-- The document of the link for the residence visa (DR 31-A n.º 1 a) and b)). -/
def vinculoResidencia (s : Situacao) (p : ProvaRemota) : Bool :=
  match s with
  | .subordinado => p.contratoTrabalho || p.declaracaoEmpregador
  | .independente => p.contratoSociedade || p.contratoServicos || p.documentoServicosPrestados

/-- Source: DR 84/2007 [corpo] art. 31-A n.º 1 (vigor 2022-10-30). File for the residence visa for remote work: same income and tax
residence, but neither a promise of contract nor a proposal counts. -/
def remotoResidencia (rmmg : Cents) (s : Situacao) (p : ProvaRemota) : Bool :=
  vinculoResidencia s p && rendimentoRemoto rmmg p && p.residenciaFiscal

/-- Revoked paragraphs of LE 88 (employees) and LE 89 (self-employed) in the text of 2026-09-11. -/
def revogadosLE : Situacao → List Nat
  | .subordinado => [2, 3, 6]
  | .independente => [2, 5]

/-- Source: DR 84/2007 [corpo] art. 31-A n.º 2 (vigor 2022-10-30). Without the visa, a remote worker uses the procedure opened by n.º 2 of
LE 88 or 89, as it now stands, with the file of n.º 1. The route exists only while that paragraph is in force. -/
def semVisto (rmmg : Cents) (s : Situacao) (p : ProvaRemota) : Bool :=
  !(revogadosLE s).contains 2 && remotoResidencia rmmg s p

/-- With the current LE no file, however complete, opens the route of DR 31-A n.º 2. -/
theorem semVisto_vazia (rmmg : Cents) (s : Situacao) (p : ProvaRemota) : semVisto rmmg s p = false := by
  cases s <;> simp [semVisto, revogadosLE]

/-- A file good for residence is good for temporary stay; the converse fails exactly when the only document of the link is a promise
of employment contract or a proposal of services contract. -/
theorem remoto_comparacao (rmmg : Cents) (s : Situacao) (p : ProvaRemota) :
    (remotoResidencia rmmg s p = true → remotoEstadaTemporaria rmmg s p = true) ∧
    ((remotoEstadaTemporaria rmmg s p = true ∧ remotoResidencia rmmg s p = false) ↔
      (rendimentoRemoto rmmg p = true ∧ p.residenciaFiscal = true ∧ vinculoResidencia s p = false ∧
        (match s with | .subordinado => p.promessaTrabalho | .independente => p.propostaServicos) = true)) := by
  cases p with
  | mk a b c d e f g r1 r2 r3 t =>
    cases s <;> simp only [remotoResidencia, remotoEstadaTemporaria, vinculoResidencia] <;>
      generalize rendimentoRemoto rmmg _ = r <;>
      cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases t <;> cases r <;> simp

/-! ## Temporary work, research, exceptional cases, courses -/

structure Pedido20 where
  contratoOuPromessaTrabalho : Bool
  contratoSociedadeOuServicos : Bool
  profissaoRegulada : Bool
  declaracaoQualificacoes : Bool
  declaracaoIEFP : Bool
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 20 n.º 1 (vigor 1900-01-01). File for the temporary-stay visa for temporary work, read literally:
a) or b); c) if the profession is regulated; and always d), the IEFP declaration about the employment contract or promise. -/
def pedido20 (p : Pedido20) : Bool :=
  (p.contratoOuPromessaTrabalho || p.contratoSociedadeOuServicos) && (!p.profissaoRegulada || p.declaracaoQualificacoes) &&
    p.declaracaoIEFP

/-- The other reading: d) is asked only of those who rely on a). -/
def pedido20SoSubordinado (p : Pedido20) : Bool :=
  ((p.contratoOuPromessaTrabalho && p.declaracaoIEFP) || p.contratoSociedadeOuServicos) &&
    (!p.profissaoRegulada || p.declaracaoQualificacoes)

/-- The IEFP declares that "a promessa ou contrato de trabalho" refers to an available offer, so it presupposes one (`h`). Then no
applicant without an employment contract or promise can complete the literal file. -/
theorem independente_impossivel (p : Pedido20) (h : p.declaracaoIEFP = true → p.contratoOuPromessaTrabalho = true)
    (hi : p.contratoOuPromessaTrabalho = false) : pedido20 p = false := by
  cases hd : p.declaracaoIEFP
  · simp [pedido20, hd]
  · simp [h hd] at hi

/-- The readings differ exactly for self-employment files that are complete except for the IEFP declaration. -/
theorem leituras20 (p : Pedido20) : pedido20 p ≠ pedido20SoSubordinado p ↔
    (p.contratoSociedadeOuServicos = true ∧ p.declaracaoIEFP = false ∧
      (p.profissaoRegulada = false ∨ p.declaracaoQualificacoes = true)) := by
  rcases p with ⟨a, b, c, d, e⟩; revert a b c d e; decide

/-- Source: DR 84/2007 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Day on which the IEFP publishes an offer of temporary employment: 30 days after
the employer submitted it. -/
def publicacaoOferta (C : Cal) (apresentacao : Nat) : Nat := cpaEnd C false apresentacao 30

inductive Divulgacao | mantem | podeSuspender | suspensa
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Publication of an offer may be suspended if the employer asks and is always
suspended once the post is filled. -/
def divulgacao (pedidoEmpregador preenchida : Bool) : Divulgacao :=
  if preenchida then .suspensa else if pedidoEmpregador then .podeSuspender else .mantem

/-- Source: DR 84/2007 [corpo] art. 20 n.º 9 (vigor 1900-01-01). Last day for the consular directorate-general to register the visa and tell the
IEFP that it was granted: five days. -/
def fimInformacaoIEFP (C : Cal) (concessao : Nat) : Nat := cpaEnd C false concessao 5

inductive Parecer | favoravel | negativo
  deriving DecidableEq

inductive Efeito | pendente | favoravel | negativo
  deriving DecidableEq

/-- Effect on the day `hoje` of an opinion due by `fim`: one issued in time has its own sense; with none by then, silence is favourable. -/
def efeitoParecer (fim : Nat) (emitido : Option (Nat × Parecer)) (hoje : Nat) : Efeito :=
  let silencio := if fim < hoje then Efeito.favoravel else .pendente
  match emitido with
  | some (dia, p) =>
      if dia ≤ fim ∧ dia ≤ hoje then (match p with | .favoravel => .favoravel | .negativo => .negativo) else silencio
  | none => silencio

/-- Source: DR 84/2007 [corpo] art. 21 n.º 1 (vigor 2024-01-18). File for the research, teaching or highly qualified visa: proof of LE 57 a) (admission to a
recognised research centre) or of LE 57 b) (contract, promise or proposal for teaching or highly qualified work). -/
def pedido21 (provaAlineaA provaAlineaB : Bool) : Bool := provaAlineaA || provaAlineaB

/-- Source: DR 84/2007 [corpo] art. 21 n.ºs 3 e 4 (vigor 2024-01-18). Opinion of the science ministry on a visa for highly qualified activity: compulsory
only when it is doubtful that the activity qualifies (`none` otherwise), due in 20 days, silence being favourable. -/
def parecerMCTES (C : Cal) (altamenteQualificada duvida : Bool) (pedido : Nat) (emitido : Option (Nat × Parecer))
    (hoje : Nat) : Option Efeito :=
  if altamenteQualificada && duvida then some (efeitoParecer (cpaEnd C false pedido 20) emitido hoje) else none

/-- A programme from `inicio` to `termo` lasts one year or less. -/
def ateUmAno (inicio termo : Date) : Bool := decide (termo ≤ addMonths inicio 12)
/-- A course from `inicio` to `termo` lasts less than one year. -/
def menosDeUmAno (inicio termo : Date) : Bool := decide (termo < addMonths inicio 12)

/-- The grounds of DR 23 with the documents each one needs. -/
inductive Caso23
  /-- n.º 1: any other exceptional situation, such as bilateral agreements on working holidays -/
  | outro (comprovativoExcecionalidade : Bool)
  /-- n.º 2: study programme or student exchange -/
  | estudo (inicio termo : Date) (matricula acolhimentoFamilia alojamento : Bool)
  /-- n.º 3: professional traineeship in a company or officially recognised training body -/
  | estagio (admissao programa : Bool) (contratoECalendarioNecessarios contratoECalendario : Bool)
  /-- n.º 4: volunteering; `idadeMinima` is fixed by portaria -/
  | voluntariado (idade idadeMinima : Nat) (admissaoPorOrganizacaoReconhecida : Bool)
  /-- n.º 5: international commitments on freedom to provide services -/
  | servicos (contratoComConsumidorFinal certificadoHabilitacoes : Bool)

/-- Source: DR 84/2007 [corpo] art. 23 n.ºs 1 a 5 (vigor 1900-01-01). Whether the file for a temporary-stay visa in an exceptional case is complete. -/
def pedido23 : Caso23 → Bool
  | .outro c => c
  | .estudo i t m f a => ateUmAno i t && m && (f || a)
  | .estagio a p n c => a && p && (!n || c)
  | .voluntariado i m a => decide (m ≤ i) && a
  | .servicos c h => c && h

/-- If instead any single one of a), b) and c) were enough in n.º 2, the result would change
exactly when enrolment is proved without family or housing, or family or housing without
enrolment. -/
theorem estudo23_leituras (i t : Date) (m f a : Bool) :
    (ateUmAno i t && (m || f || a)) ≠ pedido23 (.estudo i t m f a) ↔
      ateUmAno i t = true ∧ ((m = false ∧ (f || a) = true) ∨ (m = true ∧ (f || a) = false)) := by
  simp only [pedido23]; generalize ateUmAno i t = u; revert u m f a; decide

/-- The documents of DR 17-A n.º 1 for seasonal work. -/
structure ProvaSazonal where
  /-- a): contract or promise with place, hours, type of work, duration, pay and paid holidays -/
  contrato : Bool
  /-- b) -/
  seguroAcidentes : Bool
  /-- c): health insurance or proof of adequate protection -/
  seguroSaude : Bool
  /-- d): housing lease or loan, or the employer's declaration -/
  alojamento : Bool
  /-- d): the housing conditions are already in the contract or promise -/
  alojamentoNoContrato : Bool
  /-- e) -/
  profissaoRegulada : Bool
  declaracaoQualificacoes : Bool

/-- Source: DR 84/2007 [corpo] art. 23-A n.ºs 1 e 2 (vigor 1900-01-01). File for the temporary-stay visa for seasonal work of more than 90 days: the
documents of the short seasonal visa and the return ticket, unless the authority waives it. -/
def pedidoSazonalLongo (dias : Nat) (p : ProvaSazonal) (regresso regressoDispensado : Bool) : Bool :=
  decide (90 < dias) && p.contrato && p.seguroAcidentes && p.seguroSaude && (p.alojamentoNoContrato || p.alojamento) &&
    (!p.profissaoRegulada || p.declaracaoQualificacoes) && (regresso || regressoDispensado)

/-- Without a ticket and without a waiver the file fails under DR 23-A, though LE 52 n.º 2 asks for no ticket. -/
theorem regresso_sazonal_longa (dias : Nat) (p : ProvaSazonal) :
    pedidoSazonalLongo dias p false false = false ∧ regressoLE .estadaTemporaria true = false := by
  simp [pedidoSazonalLongo, regressoLE]

/-- Source: DR 84/2007 [corpo] art. 23-B (vigor 2022-10-31). File for the temporary-stay visa for a course: admission by an officially recognised
school or training body to a course of less than one year, and proof of means and of housing. -/
def pedidoCurso (inicio termo : Date) (admissaoReconhecida meios alojamento : Bool) : Bool :=
  menosDeUmAno inicio termo && admissaoReconhecida && meios && alojamento

/-- A programme of exactly one year fits DR 23 n.º 2 and not DR 23-B, whatever the other documents. -/
theorem um_ano_exato (i : Date) (m a : Bool) :
    pedido23 (.estudo i (addMonths i 12) true true a) = true ∧ pedidoCurso i (addMonths i 12) true m a = false := by
  have h : ¬ addMonths i 12 < addMonths i 12 := Nat.lt_irrefl _
  have h' : addMonths i 12 ≤ addMonths i 12 := Nat.le_refl _
  simp [pedido23, ateUmAno, pedidoCurso, menosDeUmAno, h, h']

/-! ## Family members, students -/

inductive Laco
  /-- LE 99 n.º 1 a) to g) -/
  | conjuge | filhoMenorOuIncapaz | menorAdotado | filhoMaiorEstudanteEmPortugal | filhoMaiorEstudante90A
  | ascendenteACargo | irmaoMenorSobTutela
  /-- LE 100 n.º 1 a) and b) -/
  | parceiroUniaoFacto | filhoDoParceiro
  /-- anyone else -/
  | outro
  deriving DecidableEq

/-- LE 58 n.º 5: "membros da família do requerente de um visto de residência, na aceção do n.º 1 do artigo 99.º". -/
def familiaLE58 : Laco → Bool
  | .parceiroUniaoFacto | .filhoDoParceiro | .outro => false
  | _ => true

/-- Source: DR 84/2007 [corpo] art. 24-B n.º 2 (vigor 2024-01-18). Family members who may apply to accompany: those of LE 99 n.º 1 and LE 100 n.º 1. -/
def familia24B : Laco → Bool
  | .outro => false
  | _ => true

/-- Source: DR 84/2007 [corpo] art. 24-B n.º 1 b) (vigor 2024-01-18). Months of resources to be proved: the stay applied for or 12 months, whichever is less. -/
def mesesRecursos (mesesPedidos : Nat) : Nat := min mesesPedidos 12

/-- Source: DR 84/2007 [corpo] art. 24-B n.º 1 (vigor 2024-01-18). File to accompany an applicant for a residence visa: proof of the family tie and stable and
regular resources for applicant and family; `necessidade m` is the amount the Portaria 1563/2007 requires for `m` months. -/
def pedido24B (l : Laco) (provaLaco estaveisERegulares : Bool) (recursos : Cents) (necessidade : Nat → Cents)
    (mesesPedidos : Nat) : Bool :=
  familia24B l && provaLaco && estaveisERegulares && decide (necessidade (mesesRecursos mesesPedidos) ≤ recursos)

/-- The regulation goes beyond LE 58 n.º 5 exactly for the unmarried partner and the partner's children. -/
theorem familia24B_vs_lei (l : Laco) :
    (familia24B l = true ∧ familiaLE58 l = false) ↔ (l = .parceiroUniaoFacto ∨ l = .filhoDoParceiro) := by
  cases l <;> decide

/-- What LE 62 n.ºs 2 and 4 look at. -/
structure Prova62 where
  /-- n.º 2: employment contract or hosting agreement with a research centre or higher-education institution -/
  contratoOuConvencao : Bool
  /-- n.º 2: admitted to a research centre or higher-education institution -/
  admitido : Bool
  /-- n.º 2: research grant -/
  bolsaInvestigacao : Bool
  /-- n.º 2: declaration of the institution guaranteeing admission and living costs -/
  termoInstituicao : Bool
  /-- n.º 4: meets the conditions of admission, or was accepted, for a programme of studies -/
  aceiteNoPrograma : Bool
  /-- n.º 4 -/
  recursosSuficientes : Bool

/-- LE 62 n.º 2 (in the current text, about "O investigador que requeira visto para investigação"). -/
def cond62n2 (p : Prova62) : Bool := p.contratoOuConvencao || (p.admitido && (p.bolsaInvestigacao || p.termoInstituicao))
/-- LE 62 n.º 4 (higher-education student). -/
def cond62n4 (p : Prova62) : Bool := p.aceiteNoPrograma && p.recursosSuficientes

/-- Source: DR 84/2007 [corpo] art. 34 (vigor 1900-01-01). File for the residence visa of a third-country student living as a student in another Member
State who will do or complete part of the programme in Portugal: LE 62 n.ºs 2 and 4, read literally, and an exchange
programme or admission as a student in a Member State for at least two years (24 months). -/
def pedido34 (resideComoEstudanteNaUE parteOuConclusaoDoPrograma : Bool) (p : Prova62) (programaIntercambio : Bool)
    (mesesAdmissaoUE : Nat) : Bool :=
  resideComoEstudanteNaUE && parteOuConclusaoDoPrograma && cond62n2 p && cond62n4 p &&
    (programaIntercambio || decide (24 ≤ mesesAdmissaoUE))

/-- A student accepted in the programme, with own resources but no research contract, grant or declaration, meets the student
rule (n.º 4) and is refused under DR 34 a) whatever else is proved. -/
theorem estudante_recusado (r c i : Bool) (m : Nat) (adm : Bool) :
    cond62n4 ⟨false, adm, false, false, true, true⟩ = true ∧
    pedido34 r c ⟨false, adm, false, false, true, true⟩ i m = false := by
  simp [cond62n4, pedido34, cond62n2]

/-! ## Opinions, issue of visas, waiver, special visa -/

/-- Days for the opinion (LE 53 n.º 9): seven for short-stay visas, 20 for the others. -/
def diasParecer (t : TipoVisto) : Nat := if t == .curtaDuracao then 7 else 20

/-- Source: DR 84/2007 [corpo] art. 35 n.º 4 (vigor 2024-01-18). Effect of the opinion of the AIMA or of the UCFE: due 7 or 20 days from the day that body
received the request; silence is favourable and only a negative opinion binds (LE 53 n.º 9). -/
def parecerVisto (C : Cal) (t : TipoVisto) (rececao : Nat) (emitido : Option (Nat × Parecer)) (hoje : Nat) : Efeito :=
  efeitoParecer (cpaEnd C false rececao (diasParecer t)) emitido hoje

/-- Both opinions together, where both are required (LE 53 n.º 1): a negative one blocks; the way is clear only when both are favourable. -/
def parecerConjunto (aima ucfe : Efeito) : Efeito :=
  if aima = .negativo ∨ ucfe = .negativo then .negativo
  else if aima = .favoravel ∧ ucfe = .favoravel then .favoravel else .pendente

/-- Each body has its own clock, so if neither answers the visa is clear only after the later of the two ends. -/
theorem silencio_conjunto (C : Cal) (t : TipoVisto) (ra ru hoje : Nat) :
    parecerConjunto (parecerVisto C t ra none hoje) (parecerVisto C t ru none hoje) = .favoravel ↔
      max (cpaEnd C false ra (diasParecer t)) (cpaEnd C false ru (diasParecer t)) < hoje := by
  simp only [parecerVisto, efeitoParecer, parecerConjunto, Nat.max_lt]
  by_cases h1 : cpaEnd C false ra (diasParecer t) < hoje <;>
    by_cases h2 : cpaEnd C false ru (diasParecer t) < hoje <;> simp [h1, h2]

inductive EstadoVisto | porEmitir | emitido | caducado | emissaoEmAtraso
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 37 (vigor 1900-01-01). A consular visa must be issued within 90 days of being granted; after that it lapses if it
was not issued because the applicant did not appear, and otherwise the service is late but the grant stands. -/
def estadoVisto (C : Cal) (concessao : Nat) (emissao : Option Nat) (requerenteNaoCompareceu : Bool) (hoje : Nat) :
    EstadoVisto :=
  let fim := cpaEnd C false concessao 90
  let semEmissao := if hoje ≤ fim then EstadoVisto.porEmitir
    else if requerenteNaoCompareceu then .caducado else .emissaoEmAtraso
  match emissao with
  | some e => if e ≤ hoje ∧ (e ≤ fim ∨ requerenteNaoCompareceu = false) then .emitido else semEmissao
  | none => semEmissao

/-- Source: DR 84/2007 [corpo] art. 40 n.º 1 (vigor 2024-01-18). No residence or temporary-stay visa is needed by a third-country national who lives in a
Member State, is regularly employed there or in another by a company established in the EU, keeps that job and comes to provide services. -/
def dispensaVisto (nacionalPaisTerceiro residenteUE empregadoRegularEmEmpresaUE mantemVinculo prestarServicos : Bool) : Bool :=
  nacionalPaisTerceiro && residenteUE && empregadoRegularEmEmpresaUE && mantemVinculo && prestarServicos

/-- Source: DR 84/2007 [corpo] art. 40 n.º 2 (vigor 2024-01-18). Last day to make the declaration of entry to the security force: three days after entry,
counted under CPA 87, which suspends the period on Saturdays, Sundays and holidays. -/
def fimDeclaracaoEntrada (C : Cal) (entrada : Nat) : Nat := cpaEnd C false entrada 3

/-- Source: DR 84/2007 [corpo] art. 40 n.º 3 (vigor 2024-01-18). Once the circumstances of n.º 1 are proved, the AIMA extends the stay for as long as the
posting lasts (in days). -/
def prorrogacaoDestacamento (circunstanciasProvadas : Bool) (diasDestacamento : Nat) : Option Nat :=
  if circunstanciasProvadas then some diasDestacamento else none

/-- If the three days were continuous (CC 279), the declaration would never be due later than on the count in business days of LE 14
n.º 1, in any calendar. -/
theorem declaracao_cc_le (C : Cal) (s : Nat) : ccEnd C s 3 ≤ fimDeclaracaoEntrada C s := by
  have h0 : ccEnd C s 3 = roll (ccOpen C) (s + 3) := by
    simp [ccEnd, Law.Prazos.ccEff]
  have h1 : roll (ccOpen C) (s + 3) ≤ roll (ccOpen C) (addC C.biz s 3) :=
    Law.Prazos.roll_mono _ (addC_ge C.biz s 3)
  have h2 : roll (ccOpen C) (addC C.biz s 3) ≤ roll C.opn (addC C.biz s 3) := by
    refine Law.Prazos.roll_sub C.opn (ccOpen C) ?_ _
    intro z hz
    have hb := Law.Prazos.opn_sub_biz C z hz
    simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hb
    have hw : (Law.Prazos.wd z == 6) = false := by
      have := hb.1; simp; omega
    simp [ccOpen, Law.Prazos.isSun, hw, hb.2]
  rw [h0]
  unfold fimDeclaracaoEntrada cpaEnd
  exact Nat.le_trans h1 h2

/-- Entry on Friday 11 December 2026: Monday 14 on the continuous count, Wednesday 16 on the count in business days. -/
theorem declaracao_exemplo :
    Date.ofDays (ccEnd Law.Prazos.pt (Date.toDays ⟨2026, 12, 11⟩) 3) = ⟨2026, 12, 14⟩ ∧
    Date.ofDays (fimDeclaracaoEntrada Law.Prazos.pt (Date.toDays ⟨2026, 12, 11⟩)) = ⟨2026, 12, 16⟩ := by
  decide +kernel

inductive Suporte | documentoViagem | impressoProprio
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 42 n.ºs 1 e 2 (vigor 1900-01-01). Where the sticker of the special visa goes: the travel document, or a separate form if
the person has no valid one. -/
def suporteVistoEspecial (documentoValido : Bool) : Suporte := if documentoValido then .documentoViagem else .impressoProprio

/-- Source: DR 84/2007 [corpo] art. 42 n.º 3 (vigor 1900-01-01). What the special visa allows: one entry and a stay of up to 15 days. -/
def usoVistoEspecial (entradas diasPermanencia : Nat) : Bool := decide (entradas ≤ 1) && decide (diasPermanencia ≤ 15)

/-! ## Proof of requirements before the AIMA -/

inductive Origem
  /-- obtained by the AIMA from the databases of the competent services -/
  | oficiosa
  /-- documents of DR 42-B to 42-U, to be presented by the applicant -/
  | requerente
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 42-A n.ºs 1 e 2 (vigor 1900-01-01). Who supplies the proof for extensions of stay, residence permits and their
renewal, and long-term resident status: the AIMA, unless the databases cannot be consulted. -/
def origemProva (consultaPossivel : Bool) : Origem := if consultaPossivel then .oficiosa else .requerente

/-- Source: DR 84/2007 [corpo] art. 42-A n.º 3 (vigor 1900-01-01). When the AIMA could not obtain the information, whether it told the applicant in time
which documents to add: within 15 days of the submission. The text attaches no consequence to a late notice. -/
def avisoEmPrazo (C : Cal) (submissao aviso : Nat) : Bool := decide (aviso ≤ cpaEnd C false submissao 15)

inductive FonteRegisto | consultaSistema | certificado
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 42-C (vigor 1900-01-01). Proof of a criminal record abroad: consultation of the system of the country of nationality, or
of one of residence for more than a year, and only if that is not possible a certificate from such a country. -/
def provaAntecedentes (nacionalidade : Bool) (resideDesde : Option Date) (hoje : Date) (consultaPossivel : Bool) :
    FonteRegisto → Bool
  | .consultaSistema => paisRegistoCriminal nacionalidade resideDesde hoje && consultaPossivel
  | .certificado => paisRegistoCriminal nacionalidade resideDesde hoje && !consultaPossivel

/-- What is to be proved in DR 42-F. -/
inductive Informacao | meiosSubsistencia | capacidadeFinanceira | recursosEstaveis | rendimentosMedios
  deriving DecidableEq

/-- The elements of DR 42-F n.º 1. -/
inductive Elemento
  | vinculoLaboral | atividadeIndependente | bolsa | contratoFormacao | cartaConvite | convencaoOuVoluntariado
  | reformaOuPensao | aplicacoesFinanceiras | contratoSociedade | empresaIncubada | meiosEInvestimento
  deriving DecidableEq

inductive Via
  /-- proved as another article of the regulation says -/
  | nosTermosDe (artigos : List String)
  /-- social security system, national or of the paying country; failing that a certificate of its official body -/
  | segurancaSocialOuCertidao
  /-- document of the body that pays the income of the investment -/
  | documentoEntidadePagadora
  /-- databases of the IRN -/
  | basesIRN
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 42-F n.º 1 (vigor 1900-01-01). How each source of means is proved. -/
def viaElemento : Elemento → Via
  | .vinculoLaboral => .nosTermosDe ["42-G"]
  | .atividadeIndependente => .nosTermosDe ["42-H"]
  | .bolsa => .nosTermosDe ["42-J"]
  | .contratoFormacao => .nosTermosDe ["42-K"]
  | .cartaConvite => .nosTermosDe ["42-J", "42-K"]
  | .convencaoOuVoluntariado => .nosTermosDe ["42-J", "42-K"]
  | .reformaOuPensao => .segurancaSocialOuCertidao
  | .aplicacoesFinanceiras => .documentoEntidadePagadora
  | .contratoSociedade => .basesIRN
  | .empresaIncubada => .nosTermosDe ["42-Q"]
  | .meiosEInvestimento => .nosTermosDe ["42-R"]

inductive ProvaMeios
  /-- n.º 1: an element proved by its own route (`viaElemento`) -/
  | elemento (e : Elemento)
  /-- n.º 2: declaration of the body named in n.º 1 -/
  | declaracaoEntidade (e : Elemento)
  /-- n.º 3: income declaration to a national or foreign tax administration -/
  | declaracaoRendimentos
  /-- n.º 3: payslips of the last `meses` months -/
  | recibos (meses : Nat)
  /-- n.º 4: official certificate of income from movable or immovable property or intellectual property -/
  | certidaoRendimentosBens
  /-- n.º 5: official certificate of bank balances or credit-card limit -/
  | certidaoSaldosOuPlafond
  /-- n.º 6: company certificate or its access code -/
  | certidaoIRN
  deriving DecidableEq

/-- Source: DR 84/2007 [corpo] art. 42-F n.ºs 1 a 6 (vigor 1900-01-01). Whether a piece of evidence may prove the information sought. `acesso` is whether the information of
n.º 1 could be accessed; `prorrogacao` whether the request is an extension of stay. The substitutes of n.ºs 2 and 6 need the
lack of access, property income does not prove average monthly income, and bank balances serve only for the means of an extension. -/
def provaMeiosAdmitida (i : Informacao) (prorrogacao acesso : Bool) : ProvaMeios → Bool
  | .elemento _ => acesso
  | .declaracaoEntidade _ => !acesso
  | .declaracaoRendimentos => true
  | .recibos m => decide (3 ≤ m)
  | .certidaoRendimentosBens => i != .rendimentosMedios
  | .certidaoSaldosOuPlafond => i == .meiosSubsistencia && prorrogacao
  | .certidaoIRN => !acesso

structure ProvaLaboral where
  /-- social security or tax databases give the information -/
  consulta : Bool
  /-- further elements are needed although the databases were consulted -/
  elementosComplementares : Bool
  promessa : Bool
  contrato : Bool
  /-- months covered by the payslips, counted back from the request -/
  mesesRecibos : Nat
  declaracaoEmpregador : Bool

/-- Source: DR 84/2007 [corpo] art. 42-G n.ºs 1 a 3 (vigor 1900-01-01). Proof of an employment relationship. In Portugal: consultation of social security or of
the tax authority; if that fails or more is needed, the contract or promise and the payslips of the last three months. Remote work for abroad:
contract or declaration of the employer. -/
def provaVinculo (remoto : Bool) (p : ProvaLaboral) : Bool :=
  if remoto then p.contrato || p.declaracaoEmpregador
  else (p.consulta && !p.elementosComplementares) || ((p.promessa || p.contrato) && decide (3 ≤ p.mesesRecibos))

/-- Reading in which the payslips go only with the contract, not with a promise. -/
def provaVinculoPromessa (p : ProvaLaboral) : Bool :=
  (p.consulta && !p.elementosComplementares) || p.promessa || (p.contrato && decide (3 ≤ p.mesesRecibos))

/-- The readings of n.º 2 differ exactly when the databases do not settle the matter and there is a promise without three months of payslips,
the usual position of someone who has not started work. -/
theorem recibos42G_leituras (p : ProvaLaboral) : provaVinculo false p ≠ provaVinculoPromessa p ↔
    ((p.consulta && !p.elementosComplementares) = false ∧ p.promessa = true ∧ p.mesesRecibos < 3) := by
  by_cases h : 3 ≤ p.mesesRecibos
  · have h' : ¬ p.mesesRecibos < 3 := by omega
    cases h1 : p.promessa <;> cases h2 : p.contrato <;> simp [provaVinculo, provaVinculoPromessa, h, h', h1, h2]
  · have h' : p.mesesRecibos < 3 := by omega
    cases h1 : p.promessa <;> simp [provaVinculo, provaVinculoPromessa, h, h', h1]

/-- Source: DR 84/2007 [corpo] art. 42-G n.º 4 (vigor 1900-01-01). Registration as a job seeker is proved by consulting the IEFP system. -/
def provaInscricaoEmprego (constaNoSistemaIEFP : Bool) : Bool := constaNoSistemaIEFP

structure ProvaIndependente where
  /-- social security and tax databases both give the information -/
  consultaSegSocial : Bool
  consultaAT : Bool
  contratoServicos : Bool
  promessaServicos : Bool
  declaracaoInicio : Bool
  /-- months covered by the receipts -/
  mesesRecibos : Nat
  contratoSociedade : Bool
  documentoServicosPrestados : Bool

/-- Source: DR 84/2007 [corpo] art. 42-H n.ºs 1 a 3 (vigor 1900-01-01). Proof of self-employment. In Portugal: consultation of social security and of the tax
authority; if that fails, the services contract or promise, the declaration of start of activity and the receipts of the last six months.
Remote work for abroad: company contract, services contract or document showing services provided. -/
def provaIndependente (remoto : Bool) (p : ProvaIndependente) : Bool :=
  if remoto then p.contratoSociedade || p.contratoServicos || p.documentoServicosPrestados
  else (p.consultaSegSocial && p.consultaAT) ||
    ((p.contratoServicos || p.promessaServicos) && p.declaracaoInicio && decide (6 ≤ p.mesesRecibos))

/-- Source: DR 84/2007 [corpo] art. 42-H n.ºs 4 e 5 (vigor 1900-01-01). Amateur sport: consultation of the federation's database or, if that is not possible, its
declaration. -/
def provaDesportoAmador (consultaPossivel constaNaBase declaracaoFederacao : Bool) : Bool :=
  if consultaPossivel then constaNaBase else declaracaoFederacao

/-- For remote work, the documents of the link accepted for the residence visa (DR 31-A) are exactly those accepted later by the AIMA
(DR 42-G n.º 3, 42-H n.º 3); so the promise or proposal accepted for the temporary-stay visa (DR 18-B) is not enough there. -/
theorem remoto_visto_e_residencia (p : ProvaRemota) (l : ProvaLaboral) (i : ProvaIndependente)
    (h1 : l.contrato = p.contratoTrabalho) (h2 : l.declaracaoEmpregador = p.declaracaoEmpregador)
    (h3 : i.contratoSociedade = p.contratoSociedade) (h4 : i.contratoServicos = p.contratoServicos)
    (h5 : i.documentoServicosPrestados = p.documentoServicosPrestados) :
    provaVinculo true l = vinculoResidencia .subordinado p ∧
    provaIndependente true i = vinculoResidencia .independente p := by
  simp [provaVinculo, provaIndependente, vinculoResidencia, h1, h2, h3, h4, h5]

end Law.Acts.DR_84_2007.P001
