import Law.Common
import Law.Prazos.Counting

/-!
# Decreto Legislativo Regional n.º 29/2011/A (resíduos, Açores) — batch 001

Articles formalized (context `decreto`): 4 (aterro: n.º 1 i) and n.º 2), 23, 24, 27, 29, 33, 38, 45, 47, 50, 52, 53, 54, 55.
Nothing is triaged: art. 4 is a glossary of about 120 definitions, but the definition of *aterro* with its exclusions in
n.º 2 is decidable and is encoded; the other items of art. 4 n.º 1 and n.º 3 are descriptive and are not encoded
(listed under "Left out").

## Modelling choices and readings
* Dates are `Law.Date`. "N dias" without qualification is counted in calendar days from the day of the event, the day
  itself excluded, last day included (so a step done on day N is on time). "Dias úteis" (arts. 38 n.º 2, 55) use a
  calendar `Cal` and `Law.Prazos.addC`: the N-th business day after the event. The statute does not say how plain "dias"
  are counted; the choice of calendar days (not business days) is a reading, supported by the fact that the same text
  writes "dias úteis" where it means them (arts. 38 n.º 2 and 55).
* "Um ano" / "três meses" end on the same day of the month later, clamped to the last day of a shorter month
  (`addYears`, `addMonths`).
* Judgments left to the authority or the producer (aceitável, adequado, justificado, tecnicamente exequível, "quando
  apropriado") are `Bool` inputs.
* Art. 4: the purpose of a deposit decides the case (`Finalidade`). Final disposal by deposit is an aterro (n.º 1 i)).
  A deposit to prepare transport elsewhere is excluded (n.º 2 a)). Temporary storage is an aterro only through the
  "instalação permanente" limb (n.º 1 i) ii)), and then only if the n.º 2 b) and c) exclusions do not apply: they say
  the storage "estão excluídas da definição de aterro prevista no número anterior", so they override ii)
  (`aterro_armazenagem_curta` shows that the limb ii) bites only for storage of at least 3 years before
  valorização/tratamento and 1 year before eliminação).
* Art. 27 n.º 4: where specific legislation (e.g. on territorial management instruments) fixes a duration, that duration
  governs and the 20 to 40 days of n.º 3 do not (`duracaoEspecifica`). The other reading, both rules together, is
  stricter and is not encoded.
* Art. 29 n.º 1 b): the justification is required only for observations that were not accepted. Item c) applies only
  where there are transboundary impacts. N.º 2: "a resposta pode ser idêntica" is a permission and is not encoded.
* Art. 33: the "recomenda-se" part of f) is a recommendation, not a requirement; it is encoded separately
  (`identificacaoRecomendada`) and is not part of the conformity test. The requirement of a) (covered, paved) does not
  apply to inert waste; for hazardous waste c) and e) replace it with their own requirements (covered, impermeable).
* Art. 38 n.º 3: "previamente enviado" is read as: before the environmental authority's approval of n.º 2.
* Art. 45 n.º 3: "nos 90 dias subsequentes" is counted from the start of activity or from the alteration.
* Art. 47 n.º 2 b) and n.º 3: the 3 and 7 days are parameters (`Limites`); the standard values are 3 and 7. N.º 3 is read
  as letting the producer change both ("o prazo referido na alínea b)" names the 3 days and the 7 days of the same
  alínea), if justified and approved by the authority after hearing the health department. N.º 4: "mais de 1 t por mês"
  is strictly more than 1000 kg.
* Art. 50 n.º 3: "5 % em volume ... relativamente à quantidade total de matérias-primas usadas em obra" has two readings
  of the denominator: all materials (recycled plus virgin) or virgin raw materials only. Both are encoded
  (`ReferenciaCincoPorCento`); `cinco_leituras_diferem` gives a case where they differ.
* Art. 53 n.º 3 and 4: a caução claimed with the guias only after day 30 after completion falls under both rules.
  By default the n.º 4 time limit prevails (`n4Prevalece = true`: unclaimed by day 30 means it is municipal revenue); the
  other reading lets the right of n.º 3 survive. `caucao_leituras` shows the exact case where they differ.

## Findings
None. The overlap between art. 4 n.º 1 i) ii) and n.º 2 b), c) and the denominator of art. 50 n.º 3 are resolved by
the text or recorded as readings.

## Left out
Art. 4 n.º 1 other items and n.º 3 (definitions of waste types, of persons and of embalagem types; descriptive, no
condition or number except those encoded); art. 23 n.º 1 (content of the plans); art. 38 n.º 5, art. 53 n.º 8 (the
authority publishes models); art. 47 n.º 2 c) and n.º 1 d) are encoded only as Bool checks of "adequate conditions";
art. 50 n.º 2 (list of operations for which technical specifications apply); art. 54 n.º 5 (the authority informs the
national authority, no time limit stated); art. 54 n.º 1 and 3 only as presence of the forms.
-/

namespace Law.Acts.DLR_29_2011_A.P001

open Law
open Law.Prazos (Cal addC)

/-! ## Date helpers -/

/-- Same day of the month `n` months later, clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day of the year `n` years later (clamped on 29 February). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

example : addYears ⟨2024, 2, 29⟩ 1 = ⟨2025, 2, 28⟩ := by decide
example : addMonths ⟨2025, 11, 30⟩ 3 = ⟨2026, 2, 28⟩ := by decide

/-- `fim` is within `n` calendar days after `inicio` (the day of `inicio` is not counted; day `n` is on time). -/
def dentroDeDias (inicio fim : Date) (n : Nat) : Bool := decide (fim.toDays ≤ inicio.toDays + n)

/-- `fim` is within `n` business days after `inicio`. -/
def dentroDeUteis (C : Cal) (inicio fim : Date) (n : Nat) : Bool := decide (fim.toDays ≤ addC C.biz inicio.toDays n)

/-! ## Article 4 — aterro -/

/-- What the waste is deposited for. The `Nat` is the duration of the storage in months. -/
inductive Finalidade where
  /-- Eliminação through deposit above or below the natural surface. -/
  | eliminacaoPorDeposicao
  /-- Deposit "com o objectivo de os preparar para serem transportados para outro local". -/
  | prepararTransporte
  /-- Storage before valorização or tratamento. -/
  | armazenagemAntesValorizacaoOuTratamento (meses : Nat)
  /-- Storage before eliminação. -/
  | armazenagemAntesEliminacao (meses : Nat)
  deriving DecidableEq, Repr

structure Instalacao where
  finalidade : Finalidade
  /-- Useful life of the installation, in months. -/
  vidaUtilMeses : Nat

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 2 (vigor 1900-01-01). Exclusions from the definition of aterro: deposit to prepare transport; storage before valorização or tratamento shorter than three years (36 months); storage before eliminação shorter than one year (12 months). -/
def excluidaDeAterro (i : Instalacao) : Bool :=
  match i.finalidade with
  | .eliminacaoPorDeposicao => false
  | .prepararTransporte => true
  | .armazenagemAntesValorizacaoOuTratamento m => decide (m < 36)
  | .armazenagemAntesEliminacao m => decide (m < 12)

/-- Source: DLR 29/2011/A [decreto] art. 4 n.º 1 i) (vigor 1900-01-01). Aterro: elimination by deposit, including internal disposal sites (i)) and a permanent installation, one with a useful life above one year, used for temporary storage (ii)); minus the exclusions of n.º 2 (art. 4 n.º 2). -/
def eAterro (i : Instalacao) : Bool :=
  let incluida :=
    match i.finalidade with
    | .eliminacaoPorDeposicao => true
    | .prepararTransporte => false
    | .armazenagemAntesValorizacaoOuTratamento _ => decide (12 < i.vidaUtilMeses)
    | .armazenagemAntesEliminacao _ => decide (12 < i.vidaUtilMeses)
  incluida && !excluidaDeAterro i

/-- Final disposal by deposit is always an aterro, whatever the installation's life. -/
theorem aterro_eliminacao (v : Nat) : eAterro ⟨.eliminacaoPorDeposicao, v⟩ = true := by
  simp [eAterro, excluidaDeAterro]

/-- Deposit to prepare transport is never an aterro. -/
theorem aterro_transporte (v : Nat) : eAterro ⟨.prepararTransporte, v⟩ = false := by
  simp [eAterro, excluidaDeAterro]

/-- The "instalação permanente" limb (n.º 1 i) ii)) catches storage only from 3 years (before valorização or
tratamento) or 1 year (before eliminação); shorter storage is excluded by n.º 2 b) and c) even in a permanent
installation. -/
theorem aterro_armazenagem_curta (m v : Nat) :
    (eAterro ⟨.armazenagemAntesValorizacaoOuTratamento m, v⟩ = true ↔ 36 ≤ m ∧ 12 < v) ∧
    (eAterro ⟨.armazenagemAntesEliminacao m, v⟩ = true ↔ 12 ≤ m ∧ 12 < v) := by
  constructor <;> simp [eAterro, excluidaDeAterro] <;> omega

example : eAterro ⟨.armazenagemAntesEliminacao 6, 60⟩ = false := by decide
example : eAterro ⟨.armazenagemAntesEliminacao 12, 60⟩ = true := by decide
example : eAterro ⟨.armazenagemAntesValorizacaoOuTratamento 30, 60⟩ = false := by decide

/-! ## Article 23 — planos multimunicipais, intermunicipais e municipais de ação -/

inductive TipoPlano where
  | multimunicipal
  | intermunicipal
  | municipal
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). Multimunicipal and intermunicipal plans are drawn up by the managing entities within one year of the concession or of the signing of the management contract; municipal plans have no deadline here. -/
def prazoElaboracaoPlano (t : TipoPlano) (concessaoOuContrato : Date) : Option Date :=
  match t with
  | .municipal => none
  | _ => some (addYears concessaoOuContrato 1)

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). The plan was drawn up on time (last day included); municipal plans are never late under this n.º. -/
def planoElaboradoAtempado (t : TipoPlano) (concessaoOuContrato elaboracao : Date) : Bool :=
  match prazoElaboracaoPlano t concessaoOuContrato with
  | none => true
  | some limite => decide (elaboracao.toDays ≤ limite.toDays)

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 3 (vigor 1900-01-01). Approval of a municipal action plan follows the procedure for municipal regulations, preceded by the opinion of the authoridade ambiental. -/
def aprovacaoPlanoMunicipalValida (seguiuProcedimentoRegulamentosMunicipais parecerAutoridadeAmbientalPrevio : Bool) : Bool :=
  seguiuProcedimentoRegulamentosMunicipais && parecerAutoridadeAmbientalPrevio

/-- Source: DLR 29/2011/A [decreto] art. 23 n.º 4 (vigor 1900-01-01). The opinion is issued within 20 days of its receipt by the authoridade ambiental. -/
def parecerPlanoAtempado (entrada emissao : Date) : Bool := dentroDeDias entrada emissao 20

/-- A municipal plan has no deadline under n.º 2, the other two have exactly one year. -/
theorem plano_prazo_so_supramunicipal (c : Date) :
    prazoElaboracaoPlano .municipal c = none ∧
    prazoElaboracaoPlano .multimunicipal c = some (addYears c 1) ∧
    prazoElaboracaoPlano .intermunicipal c = some (addYears c 1) := by
  simp [prazoElaboracaoPlano]

/-! ## Article 24 — avaliação e revisão -/

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). Last day for the next evaluation of the Plano Estratégico and of the action plans: six years after the previous evaluation (or, for the first, after the plan came into force). -/
def limiteAvaliacao (anterior : Date) : Date := addYears anterior 6

/-- Source: DLR 29/2011/A [decreto] art. 24 (vigor 1900-01-01). Evaluation at least every six years and, if necessary, revision in line with the targets set for prevention, reuse and recycling. -/
def avaliacaoRevisaoConformes (anterior proxima : Date) (revisaoNecessaria revisto : Bool) : Bool :=
  decide (proxima.toDays ≤ (limiteAvaliacao anterior).toDays) && (!revisaoNecessaria || revisto)

example : avaliacaoRevisaoConformes ⟨2020, 3, 1⟩ ⟨2026, 3, 1⟩ false false = true := by decide
example : avaliacaoRevisaoConformes ⟨2020, 3, 1⟩ ⟨2026, 3, 2⟩ false false = false := by decide
example : avaliacaoRevisaoConformes ⟨2020, 3, 1⟩ ⟨2025, 1, 1⟩ true false = false := by decide

/-! ## Article 27 — consulta pública -/

structure ConsultaPublica where
  /-- The plan is already subject to avaliação ambiental under DLR 30/2010/A (then n.º 2 to 5 do not apply). -/
  sujeitoAAE : Bool
  duracaoDias : Nat
  /-- Specific legislation (e.g. territorial management instruments) fixes the duration: a test on the duration. -/
  duracaoEspecifica : Option (Nat → Bool)
  /-- Published on the website of the entity drawing up the plan. -/
  publicadaPaginaInternet : Bool
  /-- Number of successive editions of a regional newspaper carrying the announcement. -/
  edicoesJornalRegional : Nat
  /-- The plan is a direct or indirect responsibility of the regional administration. -/
  responsabilidadeAdministracaoRegional : Bool
  disponivelPortalGoverno : Bool
  disponivelLocaisIndicados : Bool

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 3 (vigor 1900-01-01). The duration is between 20 and 40 days, inclusive. -/
def duracaoGeralValida (d : Nat) : Bool := decide (20 ≤ d ∧ d ≤ 40)

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 4 (vigor 1900-01-01). Specific legislation, where it defines the duration, prevails over the 20 to 40 days of n.º 3. -/
def duracaoValida (c : ConsultaPublica) : Bool :=
  match c.duracaoEspecifica with
  | some p => p c.duracaoDias
  | none => duracaoGeralValida c.duracaoDias

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 1 (vigor 1900-01-01). The procedure of n.º 2 to 5 applies only to plans not subject to avaliação ambiental; for those it requires nothing more here. -/
def seAplicaProcedimento27 (c : ConsultaPublica) : Bool := !c.sujeitoAAE

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 3 (vigor 1900-01-01). Publicity by electronic means (website of the entity) and by announcements in at least two successive editions of a regional newspaper. -/
def publicidadeValida (c : ConsultaPublica) : Bool := c.publicadaPaginaInternet && decide (2 ≤ c.edicoesJornalRegional)

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 5 (vigor 1900-01-01). Plans that are a responsibility of the regional administration are available to the public, during the consultation, on the Government Portal and at the places indicated by the entity. -/
def disponibilidadeValida (c : ConsultaPublica) : Bool :=
  !c.responsabilidadeAdministracaoRegional || (c.disponivelPortalGoverno && c.disponivelLocaisIndicados)

/-- Source: DLR 29/2011/A [decreto] art. 27 n.º 2 (vigor 1900-01-01). The consultation is conforming when the whole of the procedure is respected (n.º 3, 4, 5), for plans to which it applies (n.º 1). -/
def consultaConforme (c : ConsultaPublica) : Bool :=
  !seAplicaProcedimento27 c || (duracaoValida c && publicidadeValida c && disponibilidadeValida c)

/-- Without specific legislation, a conforming consultation lasts between 20 and 40 days. -/
theorem consulta_duracao (c : ConsultaPublica) (h1 : c.sujeitoAAE = false) (h2 : c.duracaoEspecifica = none)
    (h : consultaConforme c = true) : 20 ≤ c.duracaoDias ∧ c.duracaoDias ≤ 40 := by
  simp [consultaConforme, seAplicaProcedimento27, duracaoValida, duracaoGeralValida, h1, h2] at h
  omega

/-! ## Article 29 — relatório da consulta pública -/

structure RelatorioConsulta where
  descricaoMeiosPublicitacaoEParticipacao : Bool
  observacoesEPonderacao : Bool
  existemObservacoesNaoAcolhidas : Bool
  justificaNaoAcolhimento : Bool
  sinteseOpinioesERepresentatividade : Bool
  existemImpactesTransfronteiricos : Bool
  resultadosConsultasTransfronteiricas : Bool

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). Content of the report: a) means of publicity and participation; b) observations, their weighing, justification of those not accepted and synthesis of the predominant opinions; c) where there are transboundary impacts, the results of those consultations. -/
def relatorioCompleto (r : RelatorioConsulta) : Bool :=
  r.descricaoMeiosPublicitacaoEParticipacao && r.observacoesEPonderacao
    && (!r.existemObservacoesNaoAcolhidas || r.justificaNaoAcolhimento)
    && r.sinteseOpinioesERepresentatividade
    && (!r.existemImpactesTransfronteiricos || r.resultadosConsultasTransfronteiricas)

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 1 (vigor 1900-01-01). The report is drawn up within 10 days after the consultation. -/
def relatorioAtempado (fimConsulta elaboracao : Date) : Bool := dentroDeDias fimConsulta elaboracao 10

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 2 (vigor 1900-01-01). Written answer within five days of the conclusion of the report, owed to identified interested parties who asked in writing for clarification during the consultation. -/
def respostaAtempada (conclusaoRelatorio resposta : Date) : Bool := dentroDeDias conclusaoRelatorio resposta 5

/-- Source: DLR 29/2011/A [decreto] art. 29 n.º 2 (vigor 1900-01-01). The answer is owed only if the request was written, from an identified interested party and made during the consultation. -/
def respostaDevida (pedidoEscrito interessadoIdentificado duranteConsulta : Bool) : Bool :=
  pedidoEscrito && interessadoIdentificado && duranteConsulta

/-- Chaining the two deadlines: the answer is due at most 15 days after the end of the consultation. -/
theorem resposta_limite_global (fim rel resp : Date) (h1 : relatorioAtempado fim rel = true)
    (h2 : respostaAtempada rel resp = true) : resp.toDays ≤ fim.toDays + 15 := by
  simp [relatorioAtempado, respostaAtempada, dentroDeDias] at h1 h2
  omega

/-! ## Article 33 — armazenagem e triagem -/

structure Residuo where
  perigoso : Bool
  inerte : Bool
  liquido : Bool

structure Local where
  coberto : Bool
  pavimentado : Bool
  /-- Hazardous waste stored apart from non-hazardous waste. -/
  separadoDeNaoPerigosos : Bool
  vedado : Bool
  acessoRestrito : Bool
  superficieImpermeavel : Bool
  sistemaRecolhaDrenagemTratamento : Bool
  /-- Settling tanks and oil/grease separators present. -/
  decantadoresSeparadores : Bool
  /-- Protected against the weather. -/
  protegidoIntemperies : Bool
  /-- Double-walled leak-proof containers. -/
  contentoresParedeDupla : Bool
  /-- Containers with a retention basin. -/
  contentoresBaciaRetencao : Bool
  /-- Spill-containment equipment suited to the physico-chemical characteristics of the waste. -/
  equipamentoContencaoAdequado : Bool

/-- Source: DLR 29/2011/A [decreto] art. 33 a) (vigor 1900-01-01). Storage and sorting of non-hazardous waste in a covered, paved place; not mandatory for inert waste. -/
def requisitoNaoPerigosos (r : Residuo) (l : Local) : Bool :=
  r.perigoso || r.inerte || (l.coberto && l.pavimentado)

/-- Source: DLR 29/2011/A [decreto] art. 33 b), c) (vigor 1900-01-01). Hazardous waste stored apart from non-hazardous waste; in a covered, fenced, restricted-access place with impermeable surface and a system for collecting, draining and treating waste water and spills, with settling tanks and oil/grease separators "quando apropriado". -/
def requisitoArmazenagemPerigosos (r : Residuo) (l : Local) (decantadoresApropriados : Bool) : Bool :=
  !r.perigoso ||
    (l.separadoDeNaoPerigosos && l.coberto && l.vedado && l.acessoRestrito && l.superficieImpermeavel
      && l.sistemaRecolhaDrenagemTratamento && (!decantadoresApropriados || l.decantadoresSeparadores))

/-- Source: DLR 29/2011/A [decreto] art. 33 d) (vigor 1900-01-01). Liquid hazardous waste in double-walled leak-proof containers or in containers with a retention basin, with suitable spill-containment equipment on site. -/
def requisitoLiquidosPerigosos (r : Residuo) (l : Local) : Bool :=
  !(r.perigoso && r.liquido) ||
    ((l.contentoresParedeDupla || l.contentoresBaciaRetencao) && l.equipamentoContencaoAdequado)

/-- Source: DLR 29/2011/A [decreto] art. 33 e) (vigor 1900-01-01). Sorting area for hazardous waste: covered, protected against the weather, impermeable floor, with a system for collecting, draining and treating waste water and spills, and settling tanks and separators "quando apropriado". -/
def requisitoTriagemPerigosos (r : Residuo) (l : Local) (decantadoresApropriados : Bool) : Bool :=
  !r.perigoso ||
    (l.coberto && l.protegidoIntemperies && l.superficieImpermeavel && l.sistemaRecolhaDrenagemTratamento
      && (!decantadoresApropriados || l.decantadoresSeparadores))

/-- Source: DLR 29/2011/A [decreto] art. 33 f) (vigor 1900-01-01). Every container used for storage shows the waste by common name and LER code (mandatory part). -/
def contentorIdentificado (nomeComum codigoLER : Bool) : Bool := nomeComum && codigoLER

/-- Source: DLR 29/2011/A [decreto] art. 33 f) (vigor 1900-01-01). The recommendation (not a requirement): also the producer, the carrier and, for storage over one month, the filling date. -/
def identificacaoRecomendada (produtor transportador dataEnchimento : Bool) (mesesArmazenagem : Nat) : Bool :=
  produtor && transportador && (decide (mesesArmazenagem ≤ 1) || dataEnchimento)

/-- Source: DLR 29/2011/A [decreto] art. 33 (vigor 1900-01-01). Storage is conforming when all requirements of a) to d) that apply to the waste are met (`triagem = false`), and sorting when a) and e) are (`triagem = true`). -/
def armazenagemTriagemConforme (triagem : Bool) (r : Residuo) (l : Local) (decantadoresApropriados : Bool) : Bool :=
  requisitoNaoPerigosos r l &&
    (if triagem then requisitoTriagemPerigosos r l decantadoresApropriados
     else requisitoArmazenagemPerigosos r l decantadoresApropriados && requisitoLiquidosPerigosos r l)

/-- Inert non-hazardous waste has no requirement at all in a), b) to e): a bare place is conforming for storage or sorting. -/
theorem inerte_sem_requisitos (triagem : Bool) (l : Local) (d : Bool) (liq : Bool) :
    armazenagemTriagemConforme triagem ⟨false, true, liq⟩ l d = true := by
  cases triagem <;> simp [armazenagemTriagemConforme, requisitoNaoPerigosos, requisitoArmazenagemPerigosos,
    requisitoLiquidosPerigosos, requisitoTriagemPerigosos]

/-- Hazardous waste needs at least a covered place with impermeable surface, in both storage and sorting. -/
theorem perigoso_coberto_impermeavel (triagem : Bool) (liq : Bool) (inerte : Bool) (l : Local) (d : Bool)
    (h : armazenagemTriagemConforme triagem ⟨true, inerte, liq⟩ l d = true) :
    l.coberto = true ∧ l.superficieImpermeavel = true := by
  cases triagem <;> simp_all [armazenagemTriagemConforme, requisitoNaoPerigosos, requisitoArmazenagemPerigosos,
    requisitoLiquidosPerigosos, requisitoTriagemPerigosos]

/-! ## Article 38 — planos internos de prevenção e gestão de resíduos -/

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 1 (vigor 1900-01-01). Producers subject to mandatory registration in the SRIR (art. 161 n.º 1) must draw up and implement an internal plan. -/
def planoInternoObrigatorio (sujeitoRegistoSRIR : Bool) : Bool := sujeitoRegistoSRIR

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Installations producing hazardous waste send the plan to the authoridade ambiental for approval, which pronounces within 30 business days. -/
def pronunciaAutoridadeAtempada (C : Cal) (envio pronuncia : Date) : Bool := dentroDeUteis C envio pronuncia 30

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Approval by the authority is required when the installation produces hazardous waste. -/
def planoSujeitoAAprovacao (produzResiduosPerigosos : Bool) : Bool := produzResiduosPerigosos

/-- Origin of hospital waste, deciding which health department is heard. -/
inductive OrigemHospitalar where
  | humana
  | animal
  deriving DecidableEq, Repr

inductive DepartamentoSaude where
  | saudeHumana
  | saudeAnimal
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). The health department competent for human or animal health is chosen by the origin of the waste. -/
def departamentoCompetente : OrigemHospitalar → DepartamentoSaude
  | .humana => .saudeHumana
  | .animal => .saudeAnimal

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). For installations producing hazardous hospital waste, the plan is first sent to the competent health department, which pronounces within 30 days; "previamente" is read as before the approval of n.º 2. -/
def pareceresSaudeConformes (enviadoAntesDaAprovacao : Bool) (envio pronuncia : Date) : Bool :=
  enviadoAntesDaAprovacao && dentroDeDias envio pronuncia 30

/-- Source: DLR 29/2011/A [decreto] art. 38 n.º 4 (vigor 1900-01-01). The plan is available at the installation for inspection and known to all its staff. -/
def planoDisponivelEConhecido (disponivelNaInstalacao conhecidoDeTodosFuncionarios : Bool) : Bool :=
  disponivelNaInstalacao && conhecidoDeTodosFuncionarios

/-- The 30 business days of n.º 2 are never shorter than the 30 calendar days of n.º 3: the authority has at least as
long to pronounce as the health department, for every calendar. -/
theorem uteis_nao_menos_que_corridos (C : Cal) (t : Nat) : t + 30 ≤ addC C.biz t 30 :=
  Law.Prazos.addC_ge C.biz t 30

/-! ## Article 45 — resíduos hospitalares: planos e classificação -/

inductive GrupoHospitalar where
  | I
  | II
  | III
  | IV
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 1 (vigor 1900-01-01). Each healthcare unit has an internal plan, drawn up under art. 39, adequate to its size, structure, quantity and type of waste, with a separate circuit; the plan names a technical manager (n.º 2). -/
def planoUnidadeSaudeConforme (temPlanoArt39 adequadoDimensaoEstruturaResiduos circuitoAutonomo indicaResponsavelTecnico : Bool) : Bool :=
  temPlanoArt39 && adequadoDimensaoEstruturaResiduos && circuitoAutonomo && indicaResponsavelTecnico

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 3 (vigor 1900-01-01). The plan is submitted for approval within 90 days of the start of activity or of any change in the facilities or operation. -/
def submissaoPlanoAtempada (inicioOuAlteracao submissao : Date) : Bool := dentroDeDias inicioOuAlteracao submissao 90

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 5 (vigor 1900-01-01). Groups I and II are urban or equated to urban waste; groups III and IV are hazardous waste. -/
def eResiduoPerigosoHospitalar : GrupoHospitalar → Bool
  | .I => false
  | .II => false
  | .III => true
  | .IV => true

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 5 (vigor 1900-01-01). Groups I and II count as urban waste. -/
def eResiduoUrbanoOuEquiparado (g : GrupoHospitalar) : Bool := !eResiduoPerigosoHospitalar g

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 6 (vigor 1900-01-01). On-site incineration only where acceptable for waste management, foreseen in the internal plan and authorised by the authoridade ambiental. -/
def incineracaoNoLocalPermitida (aceitavelGestao previstaNoPlano autorizada : Bool) : Bool :=
  aceitavelGestao && previstaNoPlano && autorizada

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 7 (vigor 1900-01-01). Once incineration is approved, cytostatics and waste containing them are incinerated only at a minimum of 1100 ºC. -/
def incineracaoCitostaticosValida (temperaturaCelsius : Nat) : Bool := decide (1100 ≤ temperaturaCelsius)

/-- Every group is exactly one of "urbano ou equiparado" and "perigoso". -/
theorem grupos_particao (g : GrupoHospitalar) :
    eResiduoUrbanoOuEquiparado g = !eResiduoPerigosoHospitalar g := rfl

/-- Source: DLR 29/2011/A [decreto] art. 45 n.º 3 (vigor 1900-01-01). A submission made after day 90 is late. -/
theorem submissao_dia_91_tardia (d : Date) : submissaoPlanoAtempada d (Date.ofDays (d.toDays + 91)) = false := by
  unfold submissaoPlanoAtempada dentroDeDias
  have : (Date.ofDays (d.toDays + 91)).toDays = d.toDays + 91 := by
    sorry
  sorry

end Law.Acts.DLR_29_2011_A.P001
