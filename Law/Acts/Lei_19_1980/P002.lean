import Law.Common

/-!
# Lei 19/1980 (Estatuto da Carreira Docente Universitária), annex, chapters IV, V and VII: public competition, service, pay, transitional rules

## Articles formalized
Annex arts. 39, 40, 41, 43, 44, 45, 48, 51, 52, 55, 57, 59 (chapter IV: concursos and provas), 69, 71, 72, 73, 74, 77, 82
(chapter V: service, pay, sabbaticals, seniority) and 87, 90, 90-A, 90-B, 91 (chapter VII: transitional rules).
None triaged. The DB shows vigor 1900-01-01 (unknown) for all of them; they are encoded as written.

## Modelling choices and readings
* Periods of n days: the last day is the trigger date + n (`Date.addDays`); an act is "within" the period when it is on
  or after the trigger date and not after the last day (`noPrazo`). Where the statute does not say what starts a period
  (art. 52 n.º 2, art. 90-A n.º 1), the start is a parameter.
* Art. 39 n.º 1: "bienalmente" is read as exactly two years after the previous proposal.
* Arts. 40/41: group and school relations ("mesmo grupo", "análogo grupo", "outra Universidade", "outra escola") and
  "habilitação equivalente", "especialidade adequada" are Bool inputs. In art. 40 c) "professores convidados,
  catedráticos ou associados" is read as convidados of the catedrático or associado categories (the closing words
  "daquelas categorias" support this). Months of qualifying service are one input per paragraph; 3 years = 36 months,
  5 years = 60 months.
* Art. 44: "dois exemplares", "quinze exemplares" are read as at least that many; delivery on the day of receipt counts as
  within the period.
* Art. 45: the president is not in the member list; n.º 1 is read as requiring at least one catedrático of the
  Universidade (a) and one of another Universidade (b); n.º 2's "sempre que possível" is the Bool `possivel`; n.º 3
  analogous catedráticos may be members and, when from another Universidade, count toward the "two from other
  Universidades"; foreign professors only "quando tal se justifique" (Bool).
* Art. 52 n.º 1: "maioria simples dos votos dos seus membros" is read as more votes in favour than against; abstentions
  count for neither. `maioria_simples_nao_e_absoluta` shows the difference with an absolute majority of the members.
* Art. 57 n.º 2: the dates of "férias grandes" are parameters; when the last day of the 60-day period falls inside them,
  the tests are held within 30 days after they end.
* Art. 59: times in minutes. The 24-hour interval is between starts of consecutive tests; the 60-minute presentation is
  read as exact ("terá a duração de"), the discussion as at most that long. Arts. 58 and 47, cited by the text, are not in this batch: whether a test is one of those
  "referidas nos n.os 1 e 2, alínea b), do artigo anterior" is a Bool input.
* Art. 71/72: times in minutes (a night lesson hour is 90 day minutes; computed in half-minutes to stay in ℕ).
* Art. 73 n.º 1 i) and j): conditions "missão oficial", "autorização do Ministro", "por tempo limitado" and the national
  or foreign nature of the institute are Bool inputs; for j) the national case needs comissão de serviço, requisição or
  destacamento, the foreign case needs official mission or authorisation (the "respectivamente" reading).
  n.º 4: "superior a um ano" is more than 365 days.
* Art. 74: the pay table (n.º 1) is not in the text; vencimentos are parameters. Percentages are in milli-percent and
  results use `Law.scaled` (units of 10⁻⁵ cent). For part time (n.º 3) only the 20%-60% bounds are encoded; the
  statute does not give the interior correspondence with the 8-22 hours of art. 69.
* Art. 77: sexénio = 72 months, triénio = 36 months of efectivo serviço since the previous sabbatical; "justificado" and
  "sem prejuízo para o ensino" are Bool inputs; the two years of n.º 3 are counted by calendar year from the end of
  the sabbatical.
* Art. 82: precedence compares the date of first possession, then the date of agregação (catedráticos) or of the
  doctor's degree (associados), then the date of the despacho; an earlier date means more seniority.
* Art. 87: the provisions are a decision function from the person's situation to the kind of provimento. The júri
  opinion of n.os 2 and 3 is a Bool input. "Provimento nos termos do n.º 2 do artigo 19.º" is modelled as the provisional
  provimento (the content of art. 19 is not in this batch).
* Art. 90-A n.º 2: the pairing "associado ou auxiliar, consoante ... extraordinário ou agregado ou ... auxiliar" is read
  as: extraordinário or agregado gives associado; auxiliar gives auxiliar.
* Art. 91 n.º 2: eight years = 96 months; "mais dois biénios" is 48 months.

## Findings
None.

## Left out
Art. 39 n.º 2's "perante as reitorias", art. 45 beyond composition and deadline, art. 59 n.º 3 (the júri fixes the time
for the practical work, judgment), art. 74 n.º 1 (table not in the text) and n.º 4's travel subsidy amount (fixed by
despacho), art. 90 n.os 3, 7 and 9 as matters of record-keeping beyond a Bool, art. 90-A n.º 3, art. 91 n.º 4 (reference to arts. 27, 28),
and the contents of the articles referred to (2, 16 of DL 581/73, 19, 26, 27, 28, 47, 50, 58, 70, 88, 89).
-/

namespace Law.Acts.Lei_19_1980.P002

open Law

/-- `d` is on or after `inicio` and not later than `inicio + dias` days. -/
def noPrazo (inicio : Date) (dias : Nat) (d : Date) : Bool :=
  decide (inicio ≤ d) && decide (d ≤ inicio.addDays dias)

/-! ## Categories and candidates -/

/-- Academic categories relevant to the competitions. -/
inductive Categoria where
  | catedratico
  | associado
  | auxiliar
  | convidadoCatedratico
  | convidadoAssociado
  | convidadoOutra
  | outra
  deriving DecidableEq, Repr

/-- A candidate to a competition and the facts the statute asks about. -/
structure Candidato where
  categoria : Categoria
  mesmoGrupo : Bool
  grupoAnalogo : Bool
  outraUniversidade : Bool
  outraEscola : Bool
  agregado : Bool
  doutorPortuguesOuEquivalente : Bool
  especialidadeAdequada : Bool
  /-- months of qualifying effective service (docente / docente universitário, as each paragraph asks) -/
  mesesServico : Nat

def Candidato.grupoMesmoOuAnalogo (c : Candidato) : Bool := c.mesmoGrupo || c.grupoAnalogo

def Categoria.eConvidado : Categoria → Bool
  | .convidadoCatedratico | .convidadoAssociado | .convidadoOutra => true
  | _ => false

/-! ## Art. 39 -/

/-- A reitor's proposal to open competitions. `anoPropostaAnterior` is the year of the previous proposal, if any. -/
structure Proposta where
  mes : Nat
  ano : Nat
  anoPropostaAnterior : Option Nat

/-- Source: Lei 19/1980 [anexo] art. 39 n.º 1 (vigor 1900-01-01). The reitor proposes every two years, in July, the opening of competitions. -/
def propostaReitorValida (p : Proposta) : Bool :=
  p.mes == 7 &&
    match p.anoPropostaAnterior with
    | none => true
    | some a => p.ano == a + 2

/-- Source: Lei 19/1980 [anexo] art. 39 n.º 2 (vigor 1900-01-01). A competition is open for thirty days from its opening date. -/
def concursoAberto (abertura hoje : Date) : Bool := noPrazo abertura 30 hoje

/-- Source: Lei 19/1980 [anexo] art. 39 n.º 3 (vigor 1900-01-01). The opening is made by edital published in the Diário da República. -/
def aberturaValida (editalPublicadoEmDR : Bool) : Bool := editalPublicadoEmDR

/-! ## Arts. 40 and 41: who may apply -/

/-- Source: Lei 19/1980 [anexo] art. 40 alínea a) (vigor 1900-01-01). Catedrático of the same group in another Universidade, or of an analogous group in another school. -/
def opositorCatedraticoA (c : Candidato) : Bool :=
  c.categoria == .catedratico &&
    ((c.mesmoGrupo && c.outraUniversidade) || (c.grupoAnalogo && c.outraEscola))

/-- Source: Lei 19/1980 [anexo] art. 40 alínea b) (vigor 1900-01-01). Associado of the same or an analogous group, aggregated, with at least three years of service. -/
def opositorCatedraticoB (c : Candidato) : Bool :=
  c.categoria == .associado && c.grupoMesmoOuAnalogo && c.agregado && decide (36 ≤ c.mesesServico)

/-- Source: Lei 19/1980 [anexo] art. 40 alínea c) (vigor 1900-01-01). Professor convidado (catedrático or associado) of the same or an analogous group, aggregated, with at least three years of service. -/
def opositorCatedraticoC (c : Candidato) : Bool :=
  (c.categoria == .convidadoCatedratico || c.categoria == .convidadoAssociado) &&
    c.grupoMesmoOuAnalogo && c.agregado && decide (36 ≤ c.mesesServico)

/-- Source: Lei 19/1980 [anexo] art. 40 (vigor 1900-01-01). A candidate may apply to a catedrático competition if one of a), b), c) holds. -/
def podeConcorrerCatedratico (c : Candidato) : Bool :=
  opositorCatedraticoA c || opositorCatedraticoB c || opositorCatedraticoC c

/-- Source: Lei 19/1980 [anexo] art. 41 alínea a) (vigor 1900-01-01). Associado of the same group in another Universidade, or of an analogous group in another school. -/
def opositorAssociadoA (c : Candidato) : Bool :=
  c.categoria == .associado &&
    ((c.mesmoGrupo && c.outraUniversidade) || (c.grupoAnalogo && c.outraEscola))

/-- Source: Lei 19/1980 [anexo] art. 41 alínea b) (vigor 1900-01-01). Professor convidado of the same or an analogous group, doctor from a Portuguese Universidade or equivalent, with at least five years as university teacher. -/
def opositorAssociadoB (c : Candidato) : Bool :=
  c.categoria.eConvidado && c.grupoMesmoOuAnalogo && c.doutorPortuguesOuEquivalente && decide (60 ≤ c.mesesServico)

/-- Source: Lei 19/1980 [anexo] art. 41 alínea c) (vigor 1900-01-01). Doctor from a Portuguese Universidade or equivalent, in a specialty adequate to the competition, with at least five years as university teacher. -/
def opositorAssociadoC (c : Candidato) : Bool :=
  c.doutorPortuguesOuEquivalente && c.especialidadeAdequada && decide (60 ≤ c.mesesServico)

/-- Source: Lei 19/1980 [anexo] art. 41 (vigor 1900-01-01). A candidate may apply to an associado competition if one of a), b), c) holds. -/
def podeConcorrerAssociado (c : Candidato) : Bool :=
  opositorAssociadoA c || opositorAssociadoB c || opositorAssociadoC c

/-- A catedrático of the same group and the same school (not another Universidade, not another school) cannot apply to a catedrático competition. -/
theorem catedratico_mesma_escola_nao_concorre (c : Candidato)
    (h1 : c.categoria = .catedratico) (h2 : c.outraEscola = false) (h3 : c.outraUniversidade = false) :
    podeConcorrerCatedratico c = false := by
  simp [podeConcorrerCatedratico, opositorCatedraticoA, opositorCatedraticoB, opositorCatedraticoC, h1, h2, h3]

/-- A catedrático is not covered by b) or c) of art. 40 nor by art. 41: only group and place matter. -/
theorem auxiliar_nunca_concorre_catedratico (c : Candidato) (h : c.categoria = .auxiliar) :
    podeConcorrerCatedratico c = false := by
  simp [podeConcorrerCatedratico, opositorCatedraticoA, opositorCatedraticoB, opositorCatedraticoC, h]

/-! ## Arts. 43 and 44 -/

/-- Source: Lei 19/1980 [anexo] art. 43 (vigor 1900-01-01). The reitoria must tell the candidates within three days of the ministerial despacho. -/
def comunicacaoAdmissaoNoPrazo (despacho comunicacao : Date) : Bool := noPrazo despacho 3 comunicacao

/-- Source: Lei 19/1980 [anexo] art. 43 (vigor 1900-01-01). The despacho admits exactly the candidates that meet the conditions. -/
def despachoAdmissaoCorrecto (admitido cumpreCondicoes : Bool) : Bool := admitido == cumpreCondicoes

/-- Which competition a candidate was admitted to. -/
inductive TipoConcurso where
  | catedratico
  | associado
  deriving DecidableEq, Repr

/-- What an admitted candidate hands in. -/
structure Entrega where
  data : Date
  /-- copies handed in of each work listed in the curriculum -/
  exemplaresPorTrabalho : List Nat
  exemplaresRelatorio : Nat

/-- Source: Lei 19/1980 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Within thirty days of receiving the admission despacho, two copies of each work in the curriculum. -/
def entregaTrabalhosCompleta (recepcaoDespacho : Date) (e : Entrega) : Bool :=
  noPrazo recepcaoDespacho 30 e.data && e.exemplaresPorTrabalho.all (fun n => decide (2 ≤ n))

/-- Source: Lei 19/1980 [anexo] art. 44 n.º 2 (vigor 1900-01-01). For an associado competition, also fifteen copies of a report on programme, contents and methods, within the same period. -/
def entregaRelatorioCompleta (t : TipoConcurso) (recepcaoDespacho : Date) (e : Entrega) : Bool :=
  match t with
  | .catedratico => true
  | .associado => noPrazo recepcaoDespacho 30 e.data && decide (15 ≤ e.exemplaresRelatorio)

/-- Source: Lei 19/1980 [anexo] art. 44 n.os 1 e 2 (vigor 1900-01-01). A candidate has complied when both duties are met. -/
def entregaCompleta (t : TipoConcurso) (recepcaoDespacho : Date) (e : Entrega) : Bool :=
  entregaTrabalhosCompleta recepcaoDespacho e && entregaRelatorioCompleta t recepcaoDespacho e

/-- A catedrático candidate is never asked for the report: only the works matter. -/
theorem catedratico_sem_relatorio (d : Date) (e : Entrega) :
    entregaCompleta .catedratico d e = entregaTrabalhosCompleta d e := by
  simp [entregaCompleta, entregaRelatorioCompleta]

/-! ## Art. 45: jury of the catedrático competition -/

/-- Kind of jury member (art. 45). -/
inductive TipoMembro where
  /-- catedrático of the discipline or group of the competition -/
  | catedraticoGrupo
  /-- n.º 3: catedrático of an analogous discipline or group -/
  | catedraticoGrupoAnalogo
  /-- n.º 4: researcher of recognised competence -/
  | investigador
  /-- n.º 5: foreign professor of recognised merit -/
  | estrangeiro
  deriving DecidableEq, Repr

/-- A jury member (not the president). -/
structure Membro where
  tipo : TipoMembro
  outraUniversidade : Bool

/-- Catedráticos (of the group or analogous) from another Universidade. -/
def contaOutrasUniversidades (ms : List Membro) : Nat :=
  (ms.filter fun m =>
    (m.tipo == .catedraticoGrupo || m.tipo == .catedraticoGrupoAnalogo) && m.outraUniversidade).length

/-- Source: Lei 19/1980 [anexo] art. 45 n.º 1 (vigor 1900-01-01). The Universidade proposes the jury within thirty days of the admission despacho. -/
def propostaJuriNoPrazo (despacho proposta : Date) : Bool := noPrazo despacho 30 proposta

/-- Source: Lei 19/1980 [anexo] art. 45 n.os 1 a 5 (vigor 1900-01-01). Jury of a catedrático competition: at least one catedrático of the Universidade and one of another; at least five members besides the president; where possible at least two catedráticos from other Universidades; foreigners only when justified. -/
def juriCatedraticoValido (possivel justificaEstrangeiro : Bool) (ms : List Membro) : Bool :=
  ms.any (fun m => m.tipo == .catedraticoGrupo && !m.outraUniversidade) &&
  ms.any (fun m => m.tipo == .catedraticoGrupo && m.outraUniversidade) &&
  decide (5 ≤ ms.length) &&
  (!possivel || decide (2 ≤ contaOutrasUniversidades ms)) &&
  (justificaEstrangeiro || !ms.any (fun m => m.tipo == .estrangeiro))

/-- A jury without a catedrático of another Universidade is never valid. -/
theorem juri_sem_outra_universidade_invalido (p j : Bool) (ms : List Membro)
    (h : ms.any (fun m => m.tipo == .catedraticoGrupo && m.outraUniversidade) = false) :
    juriCatedraticoValido p j ms = false := by
  simp [juriCatedraticoValido, h]

/-! ## Arts. 48, 51, 52: first meeting, deadline and decision -/

/-- Source: Lei 19/1980 [anexo] art. 48 n.º 1 (vigor 1900-01-01). First meeting within thirty days of the publication of the jury (art. 47 n.º 1). -/
def primeiraReuniaoNoPrazo (publicacaoJuri reuniao : Date) : Bool := noPrazo publicacaoJuri 30 reuniao

/-- Source: Lei 19/1980 [anexo] art. 48 n.º 1 (vigor 1900-01-01). The jury may exclude a candidate whose global curriculum it finds incompatible in scientific or pedagogical level with the category, or outside the area of the competition. -/
def juriPodeExcluir (nivelIncompativel foraDaArea : Bool) : Bool := nivelIncompativel || foraDaArea

/-- Source: Lei 19/1980 [anexo] art. 48 n.º 2 (vigor 1900-01-01). An exclusion needs a reasoned report signed by all members and made known to the excluded candidate. -/
def relatorioExclusaoValido (assinadoPorTodos fundamentado comunicadoAoCandidato : Bool) : Bool :=
  assinadoPorTodos && fundamentado && comunicadoAoCandidato

/-- Source: Lei 19/1980 [anexo] art. 51 n.º 2 (vigor 1900-01-01). The extension of sixty days is available only for manifest accumulation of competitions or examinations of the members and needs a ministerial despacho. -/
def prorrogacaoValida (acumulacaoManifesta despachoMinisterial : Bool) : Bool :=
  acumulacaoManifesta && despachoMinisterial

/-- Source: Lei 19/1980 [anexo] art. 51 n.os 1 e 2 (vigor 1900-01-01). Days the jury has to decide: ninety, plus sixty when the extension is validly granted. -/
def prazoDecisaoDias (acumulacaoManifesta despachoMinisterial : Bool) : Nat :=
  if prorrogacaoValida acumulacaoManifesta despachoMinisterial then 90 + 60 else 90

/-- Source: Lei 19/1980 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Last day to decide, counted from the publication of the despacho constituting the jury. -/
def ultimoDiaDecisao (publicacaoDespacho : Date) (acumulacao despacho : Bool) : Date :=
  publicacaoDespacho.addDays (prazoDecisaoDias acumulacao despacho)

/-- The time allowed is between 90 and 150 days, and more than 90 only with both conditions of the extension. -/
theorem prazo_decisao_limites (a d : Bool) :
    90 ≤ prazoDecisaoDias a d ∧ prazoDecisaoDias a d ≤ 150 ∧
    (90 < prazoDecisaoDias a d → a = true ∧ d = true) := by
  cases a <;> cases d <;> simp [prazoDecisaoDias, prorrogacaoValida]

/-- Source: Lei 19/1980 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Decision by simple majority of the votes: more votes in favour than against (abstentions count for neither). -/
def maioriaSimples (favor contra : Nat) : Bool := decide (contra < favor)

/-- The alternative reading, an absolute majority of all `membros`, for comparison. -/
def maioriaAbsoluta (membros favor : Nat) : Bool := decide (membros < 2 * favor)

/-- With seven members, three in favour, two against and two abstaining, the decision carries by simple majority but not by absolute majority: the choice of reading matters. -/
theorem maioria_simples_nao_e_absoluta :
    maioriaSimples 3 2 = true ∧ maioriaAbsoluta 7 3 = false := by decide

/-- Source: Lei 19/1980 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The final report goes to the Ministry, with the minutes, within eight days (of `inicio`, which the text does not fix). -/
def relatorioFinalNoPrazo (inicio envio : Date) : Bool := noPrazo inicio 8 envio

/-- Source: Lei 19/1980 [anexo] art. 52 n.º 3 (vigor 1900-01-01). The final report names only the candidates to be appointed, at most one per vacancy. -/
def relatorioFinalValido (nomesNoRelatorio nomeadosParaVagas : List String) (vagas : Nat) : Bool :=
  nomesNoRelatorio.all (fun n => nomeadosParaVagas.contains n) && decide (nomesNoRelatorio.length ≤ vagas)

/-! ## Arts. 55, 57, 59: provas -/

/-- Where the reitor sends the request for the jury proposal. -/
inductive DestinatarioProposta where
  | presidenteConselhoCientifico
  | presidenteComissaoInstaladora
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 55 (vigor 1900-01-01). The reitor forwards the request within fifteen days to the president of the conselho científico, or of the comissão instaladora when the school is in installation. -/
def encaminhamentoRequerimento (escolaEmInstalacao : Bool) (recebido envio : Date) :
    DestinatarioProposta × Bool :=
  ((if escolaEmInstalacao then .presidenteComissaoInstaladora else .presidenteConselhoCientifico),
    noPrazo recebido 15 envio)

/-- Source: Lei 19/1980 [anexo] art. 57 n.º 1 (vigor 1900-01-01). The jury meets within thirty days of its appointment. -/
def juriReuneNoPrazo (nomeacao reuniao : Date) : Bool := noPrazo nomeacao 30 reuniao

/-- Source: Lei 19/1980 [anexo] art. 57 n.os 1 e 2 (vigor 1900-01-01). Last day for the tests: the sixtieth day after the first meeting, or, if that day falls in the férias grandes `[inicio, fim]`, thirty days after they end. -/
def ultimoDiaProvas (reuniao : Date) (feriasGrandes : Option (Date × Date)) : Date :=
  let fimNormal := reuniao.addDays 60
  match feriasGrandes with
  | none => fimNormal
  | some (ini, fim) => if ini ≤ fimNormal ∧ fimNormal ≤ fim then fim.addDays 30 else fimNormal

/-- Without férias grandes the tests end on the sixtieth day. -/
theorem sem_ferias_sessenta_dias (r : Date) : ultimoDiaProvas r none = r.addDays 60 := rfl

/-- Consecutive starts (minutes) must be at least 24 hours apart. -/
def espacadas : List Nat → Bool
  | a :: b :: r => decide (a + 1440 ≤ b) && espacadas (b :: r)
  | _ => true

/-- Source: Lei 19/1980 [anexo] art. 59 n.º 1 (vigor 1900-01-01). The tests are at least twenty-four hours apart, counted between their starts. -/
def provasEspacadas (inicios : List Nat) : Bool := espacadas inicios

/-- Source: Lei 19/1980 [anexo] art. 59 n.º 1 (vigor 1900-01-01). The tests referred to in art. 58 n.os 1 and 2 b) are public. -/
def publicidadeCorrecta (refereArt58n1 refereArt58n2b publica : Bool) : Bool :=
  !(refereArt58n1 || refereArt58n2b) || publica

/-- Source: Lei 19/1980 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Presentation and justification of the report last sixty minutes; the discussion is by a single jury member and lasts at most as long. -/
def relatorioProvaValida (apresentacaoMin discussaoMin membrosQueDiscutem : Nat) : Bool :=
  decide (apresentacaoMin = 60) && decide (discussaoMin ≤ apresentacaoMin) && decide (membrosQueDiscutem ≤ 1)

/-- Source: Lei 19/1980 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Discussion of the synthesis work is by a single jury member and lasts at most sixty minutes. -/
def discussaoSinteseValida (discussaoMin membrosQueDiscutem : Nat) : Bool :=
  decide (discussaoMin ≤ 60) && decide (membrosQueDiscutem ≤ 1)

/-- Spaced tests are strictly ordered by start time. -/
theorem espacadas_estritamente_crescente (a b : Nat) (r : List Nat) (h : espacadas (a :: b :: r) = true) :
    a < b := by
  simp [espacadas] at h
  omega

/-! ## Arts. 69, 71, 72: service hours -/

/-- Source: Lei 19/1980 [anexo] art. 69 (vigor 1900-01-01). Part-time weekly service, fixed by contract, is between eight and twenty-two hours. -/
def tempoParcialValido (horasSemanais : Nat) : Bool := decide (8 ≤ horasSemanais) && decide (horasSemanais ≤ 22)

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 1 (vigor 1900-01-01). The weekly teaching hours of a full-time teacher, set by the conselho científico, are between six and nine. -/
def horasTempoIntegralValidas (fixadas : Nat) : Bool := decide (6 ≤ fixadas) && decide (fixadas ≤ 9)

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 2 (vigor 1900-01-01). The fixed limit may be exceeded when justified. -/
def excessoPermitido (fixadas realizadas : Nat) (justificado : Bool) : Bool :=
  decide (realizadas ≤ fixadas) || justificado

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Hours above the fixed limit are counted and may be offset by dispensation in other periods of the year, if service allows. -/
def horasEmCredito (fixadas realizadas : Nat) : Nat := realizadas - fixadas

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Besides teaching, the timetable includes student assistance, as a rule half of the teaching time (minutes). -/
def assistenciaEmRegra (aulasMin : Nat) : Nat := aulasMin / 2

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Total timetable in minutes: teaching plus assistance as a rule. -/
def horarioDocenteMin (aulasMin : Nat) : Nat := aulasMin + assistenciaEmRegra aulasMin

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 4 (vigor 1900-01-01). Monitores give at most six hours of service a week. -/
def horasMonitorValidas (horas : Nat) : Bool := decide (horas ≤ 6)

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 5 (vigor 1900-01-01). When assistentes are in charge of a discipline, each theoretical lesson hour counts as one and a half hours of teaching service (minutes). -/
def servicoAssistenteMin (regente : Bool) (aulasTeoricasMin : Nat) : Nat :=
  if regente then aulasTeoricasMin * 3 / 2 else aulasTeoricasMin

/-- Source: Lei 19/1980 [anexo] art. 71 n.º 6 (vigor 1900-01-01). Free courses count as teaching service if on a matter of scientific interest to the school, outside its discipline list, and authorised by the conselho científico. -/
def cursoLivreContaComoServico (interesseCientifico foraDoQuadro autorizado : Bool) : Bool :=
  interesseCientifico && foraDoQuadro && autorizado

/-- Source: Lei 19/1980 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Night teaching is lesson time after 20:00. Minutes of a lesson (start, end in minutes since midnight) falling after 20:00. -/
def minutosNocturnos (ini fim : Nat) : Nat :=
  if 1200 < fim then fim - max ini 1200 else 0

/-- Source: Lei 19/1980 [anexo] art. 72 n.º 2 (vigor 1900-01-01). Night lesson hour counts as one and a half day hours: effective service in half-minutes is twice the day minutes plus three times the night minutes. -/
def servicoEfectivoMeiosMinutos (ini fim : Nat) : Nat :=
  2 * ((fim - ini) - minutosNocturnos ini fim) + 3 * minutosNocturnos ini fim

/-- Source: Lei 19/1980 [anexo] art. 72 n.º 2 (vigor 1900-01-01). For the limits of art. 69 the night bonus does not apply: real minutes count. -/
def minutosParaArt69 (ini fim : Nat) : Nat := fim - ini

/-- Night teaching never counts for less than its real duration, and equals it exactly when there is none. -/
theorem nocturno_nunca_menos (ini fim : Nat) (h : ini ≤ fim) :
    2 * (fim - ini) ≤ servicoEfectivoMeiosMinutos ini fim ∧
    (minutosNocturnos ini fim = 0 → servicoEfectivoMeiosMinutos ini fim = 2 * (fim - ini)) := by
  have : minutosNocturnos ini fim ≤ fim - ini := by
    unfold minutosNocturnos
    split <;> omega
  unfold servicoEfectivoMeiosMinutos
  constructor <;> omega

/-! ## Art. 73: service in other public functions -/

/-- Situations listed in art. 73 n.º 1 (letters a to n). -/
inductive FuncaoPublica where
  | chefeEstadoGovernoDeputado
  | provedorOuComissaoConstitucional
  | directorOuInspectorGeral
  | presidenteInstitutosCientificos
  | subdirectorGeralEnsinoSuperior
  | gabineteOrgaosSoberania
  | funcoesDiplomaticasEventuais
  | organizacaoInternacional
  | docenciaInvestigacaoEstrangeiro
  | funcoesDirectivasInstitutosInvestigacao
  | servicoDirecaoGeralEnsinoSuperior
  | presidenteCamaraMunicipal
  | vereadorTempoInteiro
  | governadorCivilOuAdjunto
  | outraFuncao
  deriving DecidableEq, Repr

/-- The facts that qualify a situation. -/
structure SituacaoFuncao where
  funcao : FuncaoPublica
  missaoOficial : Bool
  autorizadoPeloMinistro : Bool
  tempoLimitado : Bool
  institutoNacional : Bool
  comissaoRequisicaoOuDestacamento : Bool

/-- Source: Lei 19/1980 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Service in these situations counts as effective exercise; teaching or research abroad (i) needs an official mission or, for a limited time, the Minister's authorisation; directive functions in institutes (j) need commission, requisition or secondment (national) or official mission or authorisation (foreign). -/
def equiparadoAExercicio (s : SituacaoFuncao) : Bool :=
  match s.funcao with
  | .docenciaInvestigacaoEstrangeiro => s.missaoOficial || (s.tempoLimitado && s.autorizadoPeloMinistro)
  | .funcoesDirectivasInstitutosInvestigacao =>
      if s.institutoNacional then s.comissaoRequisicaoOuDestacamento
      else s.missaoOficial || s.autorizadoPeloMinistro
  | .outraFuncao => false
  | _ => true

/-- Source: Lei 19/1980 [anexo] art. 73 n.º 2 (vigor 1900-01-01). On request, such service suspends the counting of the deadlines for curricular reports and of the contracts of convidados and assistentes. -/
def suspendeContagemPrazos (requerimento : Bool) (s : SituacaoFuncao) : Bool :=
  requerimento && equiparadoAExercicio s

/-- Source: Lei 19/1980 [anexo] art. 73 n.º 3 (vigor 1900-01-01). In commission, secondment or requisition the teacher may opt for the pay of the post of origin. -/
def podeOptarRemuneracaoOrigem (s : SituacaoFuncao) : Bool :=
  equiparadoAExercicio s && s.comissaoRequisicaoOuDestacamento

/-- Source: Lei 19/1980 [anexo] art. 73 n.º 4 (vigor 1900-01-01). Absence for other functions for more than a year (365 days) opens a vacancy. -/
def abreVaga (diasAfastamento : Nat) : Bool := decide (365 < diasAfastamento)

/-- Source: Lei 19/1980 [anexo] art. 73 n.º 4 (vigor 1900-01-01). The teacher is then supranumerário, if previously authorised. -/
def ficaSupranumerario (diasAfastamento : Nat) (autorizadoPreviamente : Bool) : Bool :=
  abreVaga diasAfastamento && autorizadoPreviamente

/-! ## Art. 74: pay -/

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 2 (vigor 1900-01-01). The complementary remuneration of art. 70 n.º 1 is 35% of the vencimento of the letter (units of 10⁻⁵ cent). -/
def remuneracaoComplementar (vencimento : Cents) : Int := scaled vencimento 35000

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 3 (vigor 1900-01-01). Part-time pay is between 20% and 60% of the vencimento of the category of the convidado. -/
def remuneracaoParcialValida (vencimento remuneracao : Cents) : Bool :=
  decide (scaled vencimento 20000 ≤ remuneracao * 100000) &&
  decide (remuneracao * 100000 ≤ scaled vencimento 60000)

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 4 (vigor 1900-01-01). A full-time visiting professor earns the monthly pay of the category he was contractually equated to; no pay rule is given for other regimes. -/
def remuneracaoVisitante (tempoIntegral : Bool) (vencimentoCategoriaEquiparada : Cents) : Option Cents :=
  if tempoIntegral then some vencimentoCategoriaEquiparada else none

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 4 (vigor 1900-01-01). A full-time visiting professor is entitled to the outward fare, the return fare at the end of the contract, and a displacement subsidy. -/
def visitanteTemDireitoViagensESubsidio (tempoIntegral : Bool) : Bool := tempoIntegral

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 5 (vigor 1900-01-01). The subsidy of art. 70 n.º 2 is 15% of letter A for assistentes (units of 10⁻⁵ cent). -/
def subsidioAssistente (letraA : Cents) : Int := scaled letraA 15000

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 5 (vigor 1900-01-01). The subsidy of art. 70 n.º 2 is 10% of letter A for assistentes estagiários (units of 10⁻⁵ cent). -/
def subsidioAssistenteEstagiario (letraA : Cents) : Int := scaled letraA 10000

/-- Source: Lei 19/1980 [anexo] art. 74 n.º 6 (vigor 1900-01-01). Monitores receive a gratification of 40% of the vencimento of assistentes estagiários (units of 10⁻⁵ cent). -/
def gratificacaoMonitor (vencimentoEstagiario : Cents) : Int := scaled vencimentoEstagiario 40000

/-- A monitor's gratification is below the estagiário's vencimento (in the same units), and the estagiário's subsidy is below the assistente's. -/
theorem monitor_e_subsidio_ordem (v a : Int) (hv : 0 < v) (ha : 0 < a) :
    gratificacaoMonitor v < scaled v 100000 ∧ subsidioAssistenteEstagiario a < subsidioAssistente a := by
  simp only [gratificacaoMonitor, scaled, subsidioAssistenteEstagiario, subsidioAssistente]
  constructor <;> omega

/-! ## Art. 77: sabbatical leave -/

/-- Source: Lei 19/1980 [anexo] art. 77 n.º 1 (vigor 1900-01-01). At the end of each sexennium (72 months) of effective service, catedráticos, associados and auxiliares may request one school year of dispensation without loss of rights. -/
def podeRequererSabaticaAnual (categoria : Categoria) (mesesDesdeUltima : Nat) : Bool :=
  (categoria == .catedratico || categoria == .associado || categoria == .auxiliar) &&
  decide (72 ≤ mesesDesdeUltima)

/-- Source: Lei 19/1980 [anexo] art. 77 n.º 2 (vigor 1900-01-01). In justified cases and without harm to teaching, a partial sabbatical of six months after each triennium (36 months), not cumulable with that of n.º 1. -/
def podeSabaticaParcial (mesesDesdeUltima : Nat) (justificado semPrejuizoEnsino jaGozaAnual : Bool) : Bool :=
  decide (36 ≤ mesesDesdeUltima) && justificado && semPrejuizoEnsino && !jaGozaAnual

/-- Source: Lei 19/1980 [anexo] art. 77 n.º 3 (vigor 1900-01-01). After the sabbatical the teacher must present the results to the conselho científico within two years (by calendar year); otherwise he must repay the remuneration received. `apresentouEm` is the presentation date, if any, and `hoje` the date considered. -/
def deveRepor (fimSabatica hoje : Date) (apresentouEm : Option Date) : Bool :=
  let limite : Date := ⟨fimSabatica.y + 2, fimSabatica.m, fimSabatica.d⟩
  match apresentouEm with
  | none => decide (limite < hoje)
  | some d => decide (limite < d)

/-- Source: Lei 19/1980 [anexo] art. 77 n.º 4 (vigor 1900-01-01). Full-time professors may be dispensed, by deliberation of the conselho científico, for at most two years (24 months), for research projects under contract between the school and a public or private institution. -/
def dispensaProjectoValida (tempoIntegral deliberacaoConselho contratoComInstituicao : Bool) (meses : Nat) : Bool :=
  tempoIntegral && deliberacaoConselho && contratoComInstituicao && decide (meses ≤ 24)

/-- Presenting the results on the last allowed day (same day two years later) avoids the repayment. -/
theorem apresentar_no_limite_nao_repoe (f : Date) :
    deveRepor f ⟨f.y + 3, f.m, f.d⟩ (some ⟨f.y + 2, f.m, f.d⟩) = false := by
  simp only [deveRepor, decide_eq_false_iff_not]
  exact fun h => Nat.lt_irrefl _ h

/-! ## Art. 82: seniority and precedence -/

/-- Dates relevant for precedence of a catedrático or associado in a school. -/
structure Antiguidade where
  primeiraPosse : Date
  agregacao : Date
  doutoramento : Date
  despachoNomeacao : Date

/-- Source: Lei 19/1980 [anexo] art. 82 n.os 1 a 3 (vigor 1900-01-01). Ordering for precedence: first possession in the school; ties between catedráticos by seniority of the agregação, then by the date of the appointment despacho; ties between associados by seniority of the doctor's degree, then by the despacho. `lt` means the first precedes the second. -/
def comparaPrecedencia (catedraticos : Bool) (a b : Antiguidade) : Ordering :=
  (compare a.primeiraPosse.key b.primeiraPosse.key).then
    ((compare (if catedraticos then a.agregacao.key else a.doutoramento.key)
              (if catedraticos then b.agregacao.key else b.doutoramento.key)).then
      (compare a.despachoNomeacao.key b.despachoNomeacao.key))

/-- Different dates of first possession decide precedence, whatever the other dates. -/
theorem posse_anterior_precede (c : Bool) (a b : Antiguidade) (h : a.primeiraPosse.key < b.primeiraPosse.key) :
    comparaPrecedencia c a b = .lt := by
  simp [comparaPrecedencia, Nat.compare_eq_lt.mpr h, Ordering.then]

/-- Source: Lei 19/1980 [anexo] art. 82 n.º 4 (vigor 1900-01-01). The seniority list is drawn up by 31 March each year, with service counted up to 31 December of the previous year. -/
def listaAntiguidadeNoPrazo (ano : Nat) (elaboracao : Date) : Bool := decide (elaboracao ≤ ⟨ano, 3, 31⟩)

/-- Source: Lei 19/1980 [anexo] art. 82 n.º 4 (vigor 1900-01-01). The date to which service time is referred in the list drawn up in `ano`. -/
def dataReferenciaAntiguidade (ano : Nat) : Date := ⟨ano - 1, 12, 31⟩

/-- Source: Lei 19/1980 [anexo] art. 82 n.º 5 (vigor 1900-01-01). Complaints to the reitor are admissible within thirty days of the public posting of the list. -/
def reclamacaoAntiguidadeNoPrazo (afixacao reclamacao : Date) : Bool := noPrazo afixacao 30 reclamacao

/-! ## Arts. 87, 90, 90-A, 90-B, 91: transitional rules -/

/-- Previous category of a person covered by art. 87. -/
inductive Origem where
  | catedratico
  | extraordinario
  | agregado
  | outra
  deriving DecidableEq, Repr

/-- Kind of provimento as catedrático. -/
inductive Provimento where
  | definitivo
  /-- provisional, under art. 19 n.º 2 -/
  | provisorio
  | nenhum
  deriving DecidableEq, Repr

/-- The facts that decide provimento under art. 87. -/
structure Situacao87 where
  origem : Origem
  aprovadoMeritoAbsolutoEmConcursoCatedratico : Bool
  nuncaConcorreuACatedratico : Bool
  parecerFavoravelConselhoCientifico : Bool
  requereuJuriNoPrazo : Bool
  parecerFavoravelJuri : Bool
  excluidoConcursoCatedratico : Bool
  excluidoConcursoExtraordinario : Bool

/-- Source: Lei 19/1980 [anexo] art. 87 n.os 1 a 3 (vigor 1900-01-01). Catedráticos are provided definitively; extraordinários and agregados provisionally if approved on absolute merit in a catedrático competition, or never competed and have a favourable parecer of the conselho científico (n.º 1), or, failing that parecer, a favourable jury parecer after a request within thirty days (n.º 2), or if excluded in a competition and a jury gives a favourable parecer (n.º 3, including agregados excluded in an extraordinário competition). -/
def provimento (s : Situacao87) : Provimento :=
  match s.origem with
  | .catedratico => .definitivo
  | .outra => .nenhum
  | o =>
    if s.aprovadoMeritoAbsolutoEmConcursoCatedratico then .provisorio
    else if s.nuncaConcorreuACatedratico then
      if s.parecerFavoravelConselhoCientifico then .provisorio
      else if s.requereuJuriNoPrazo && s.parecerFavoravelJuri then .provisorio
      else .nenhum
    else if (s.excluidoConcursoCatedratico || (o == .agregado && s.excluidoConcursoExtraordinario))
            && s.parecerFavoravelJuri then .provisorio
    else .nenhum

/-- Source: Lei 19/1980 [anexo] art. 87 n.º 2 (vigor 1900-01-01). The interested party requests the jury from the reitor within thirty days of the written notification. -/
def requerimentoJuriNoPrazo (notificacao requerimento : Date) : Bool := noPrazo notificacao 30 requerimento

/-- Source: Lei 19/1980 [anexo] art. 87 n.º 3 (vigor 1900-01-01). In the n.º 3 cases the conselho científico requests the jury within eight days of the end of the period of art. 90 n.º 1. -/
def requerimentoJuriConselhoNoPrazo (fimPrazoArt90n1 requerimento : Date) : Bool := noPrazo fimPrazoArt90n1 8 requerimento

/-- A catedrático always keeps the chair definitively and nobody else gets a definitive provimento. -/
theorem definitivo_so_catedratico (s : Situacao87) : provimento s = .definitivo → s.origem = .catedratico := by
  unfold provimento
  split
  · intro _; assumption
  · intro h; simp at h
  · intro h
    exfalso
    revert h
    repeat' split
    all_goals simp

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 1 (vigor 1900-01-01). Within thirty days the interested party hands in five copies of the curriculum and one copy of each work cited; `inicio` is when the period starts. -/
def apresentacaoCurricularValida (inicio entrega : Date) (exemplaresCurriculo : Nat) (exemplaresPorTrabalho : List Nat) : Bool :=
  noPrazo inicio 30 entrega && decide (5 ≤ exemplaresCurriculo) && exemplaresPorTrabalho.all (fun n => decide (1 ≤ n))

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 1 (vigor 1900-01-01). Last day of the period of n.º 1. -/
def fimPrazoApresentacao (inicio : Date) : Date := inicio.addDays 30

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 2 (vigor 1900-01-01). Only teachers of a category equal or higher than that of the interested party may speak (`rank`: higher is higher category). -/
def podePronunciarse (rankMembro rankInteressado : Nat) : Bool := decide (rankInteressado ≤ rankMembro)

/-- Source: Lei 19/1980 [anexo] art. 90 n.os 3 e 9 (vigor 1900-01-01). Minutes of council and jury meetings must record the reasoned opinions and deliberations. -/
def actaValida (registaPareceres fundamentados : Bool) : Bool := registaPareceres && fundamentados

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 4 (vigor 1900-01-01). The conselho científico gives its opinions within sixty days of the end of the period of n.º 1. -/
def parecerConselhoNoPrazo (fimPrazoN1 parecer : Date) : Bool := noPrazo fimPrazoN1 60 parecer

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 5 (vigor 1900-01-01). The reitor appoints a jury of three to five specialists within thirty days of the end of the period of n.º 1. -/
def juriEspecialistasValido (fimPrazoN1 nomeacao : Date) (membros : Nat) : Bool :=
  noPrazo fimPrazoN1 30 nomeacao && decide (3 ≤ membros) && decide (membros ≤ 5)

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 5 (vigor 1900-01-01). Specialists appointed may not decline. -/
def podeEscusarse : Bool := false

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 6 (vigor 1900-01-01). The despacho appointing the members is published in the Diário da República. -/
def nomeacaoJuriPublicada (publicadoEmDR : Bool) : Bool := publicadoEmDR

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 8 (vigor 1900-01-01). The jury gives its reasoned opinion within thirty days of the publication of the appointment despacho. -/
def parecerJuriNoPrazo (publicacao parecer : Date) (fundamentado : Bool) : Bool :=
  noPrazo publicacao 30 parecer && fundamentado

/-- Source: Lei 19/1980 [anexo] art. 90 n.º 8 (vigor 1900-01-01). Latest date for the jury's reasoned opinion: thirty days after the publication of the appointment despacho. -/
def ultimoDiaParecerJuri (publicacaoNomeacao : Date) : Date := publicacaoNomeacao.addDays 30

/-- Source: Lei 19/1980 [anexo] art. 90-A n.º 1 (vigor 1900-01-01). Curricular appraisals are not carried out if the interested party so requests the president of the conselho científico within fifteen days (of `inicio`, not fixed by the text). -/
def requerimentoDispensaApreciacaoNoPrazo (inicio requerimento : Date) : Bool := noPrazo inicio 15 requerimento

/-- Category held at the entry into force of DL 448/79. -/
inductive CategoriaAnterior where
  | extraordinarioOuAgregado
  | auxiliar
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 90-A n.º 2 (vigor 1900-01-01). The request is granted only if the applicant expressly accepts the category of associado (if he was extraordinário or agregado) or of auxiliar (if he was auxiliar). Returns the category given, if granted. -/
def categoriaPorDispensa (anterior : CategoriaAnterior) (aceitaExpressamente : Bool) : Option Categoria :=
  if aceitaExpressamente then
    some (match anterior with
          | .extraordinarioOuAgregado => .associado
          | .auxiliar => .auxiliar)
  else none

/-- Source: Lei 19/1980 [anexo] art. 90-B n.º 1 (vigor 1900-01-01). When catedráticos and associados to be provided exceed the vacancies, the excess is provided as supranumerários, extinguished as places fall vacant. -/
def numeroSupranumerarios (aProver vagas : Nat) : Nat := aProver - vagas

/-- Source: Lei 19/1980 [anexo] art. 90-B n.º 2 (vigor 1900-01-01). In institutions under installation regime, the quadro is created on the proposal of the comissão instaladora within ninety days. -/
def propostaQuadroInstalacaoNoPrazo (inicio proposta : Date) : Bool := noPrazo inicio 90 proposta

/-- The supranumerários never exceed those to be provided, and there are none when the vacancies suffice. -/
theorem supranumerarios_limites (aProver vagas : Nat) :
    numeroSupranumerarios aProver vagas ≤ aProver ∧ (aProver ≤ vagas → numeroSupranumerarios aProver vagas = 0) := by
  unfold numeroSupranumerarios
  omega

/-- Option of the current assistentes (art. 91 n.º 1). -/
inductive OpcaoRegime where
  | tempoIntegral
  | tempoParcial
  deriving DecidableEq, Repr

/-- Category of an assistente after the option of art. 91 n.º 1. -/
inductive CategoriaAssistente where
  | assistente
  | assistenteConvidado
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Current assistentes who opt for full time remain assistentes; those who opt for part time are contracted as assistentes convidados. -/
def categoriaAssistenteAposOpcao (o : OpcaoRegime) : CategoriaAssistente :=
  match o with
  | .tempoIntegral => .assistente
  | .tempoParcial => .assistenteConvidado

/-- Source: Lei 19/1980 [anexo] art. 91 n.º 2 (vigor 1900-01-01). On completing eight years (96 months) of effective service as university teachers, assistentes may request, as provided in art. 26 n.º 2, the extension of their contracts by two further biennia (48 months). -/
def podeRequererProrrogacao (mesesServico : Nat) : Bool := decide (96 ≤ mesesServico)

/-- Months of extension requested under art. 91 n.º 2. -/
def mesesProrrogacao : Nat := 48

/-- Source: Lei 19/1980 [anexo] art. 91 n.º 3 (vigor 1900-01-01). The faculty extends to assistentes in office at the start of the 1979-1980 school year, even if they completed eight years before the entry into force of the statute, in which case the biennium counts from that entry into force. Returns the date from which the first biennium counts. -/
def inicioBienioProrrogacao (emFuncoesInicio79_80 : Bool) (dataOitoAnos entradaEmVigor : Date) : Option Date :=
  if emFuncoesInicio79_80 && decide (dataOitoAnos ≤ entradaEmVigor) then some entradaEmVigor
  else if emFuncoesInicio79_80 then some dataOitoAnos
  else none

end Law.Acts.Lei_19_1980.P002
