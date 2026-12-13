import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 13/2002 and the Estatuto dos Tribunais Administrativos e Fiscais (ETAF) in its annex — batch 001

Unqualified articles below are those of the ETAF (ctx `anexo`).

## Formalized
Arts. 17 (judging formations; quorum of the Pleno; who may sit), 20 (mandate of the President of the STA),
29 (appeal to unify case law between the sections of the STA), 33 (presidents of the central administrative courts),
41 and 46 (judgment by all the judges of a court; singular judge in tax courts), 43 and 43-A (court presidents:
appointment, mandate, disciplinary power, delegation, necessary appeal), 58 (equivalence of categories and rise to
juiz de círculo), 62 (permuta), 66, 67, 69 (competitions and quotas for the STA and the central courts), 70 (filling
of vacancies in first-instance courts), 75, 76 (Conselho Superior: composition, mandate, quorum, convocation),
82 (inspectors) and 84 (challenge of decisions).

## Modelling choices
* Quantities of time are plain numbers: years or months as `Nat`, and days as day numbers (`Date.toDays`). Periods in
  days (arts. 29, 43-A n.º 8, 84 n.º 2) are read as continuous days, the day of the event excluded, with no transfer of
  an end on a closed day: the text gives no counting rule and the general regime depends on the kind of act. Only the
  20 "dias úteis" of arts. 66 n.º 6 and 69 n.º 5 use a calendar of working days (a parameter) through `addC`.
* Classifications and judgments the text leaves to the body (classificação "não inferior a Bom com distinção", "não
  inferior a Bom", "avaliação favorável", "casos devidamente justificados", "questão de direito nova") are `Bool` inputs.
  The scale of classifications is not in these articles, so it is not modelled.
* "Dois terços" of a body is `3 * presentes ≥ 2 * total` (`doisTercos`), with no rounding: a quorum of `n` members needs
  `⌈2n/3⌉` people present (`quorum_minimo`).
* Art. 67: the vacancies of each section are numbered from 0 in the order they fall vacant; each group of six uses the
  order "quatro juízes, um magistrado, um jurista" (the alínea a) is revoked).

## Readings
* Art. 20 n.º 1: "sem lugar a reeleição" is read as: an election to the same post of the incumbent is not admissible.
* Art. 33 n.º 3 sends the election of the presidents of the central courts to the rules of the STA "com as necessárias
  adaptações"; whether art. 20 n.º 2 (continuing in office until the successor takes office) is carried over is not
  said. `emFuncoesPresidenteTCA` takes it as a parameter.
* Art. 33 n.º 5: "a começar pelo mais antigo": the vice-presidents are tried in order of seniority; a tie goes to the
  first vice-president (the text does not say).
* Art. 75 n.º 1: the president counts as a member of the Conselho (11 members). Art. 76 n.º 2 ("dois terços dos seus
  membros") is computed on that total; if the 10 vogais alone were meant, the minimum quorum would be 7 and not 8
  (`quorum_conselho_leituras`).
* Art. 76 n.º 1: "a solicitação de pelo menos um terço dos seus membros" is read as an obligation of the president to
  convene (`deveConvocarExtraordinaria`).
* Art. 82 n.ºs 7 and 9 overlap for a disciplinary case against a judge of a central court: n.º 7 says an STA judge "é
  designado" and n.º 9 that one "pode ser designado". `designacao_n7_n9_tca` shows the two modalities differ for exactly
  that case; the function `designacaoInspetor` applies n.º 7 (the mandatory one) there, reading n.º 9 as the
  special designation for the specific case on top of the standing rule. No finding is claimed.

## Findings
None.

## Left out
Arts. 7 (one-off competition of 2002) and 89 (transitional regime) are triaged as spent. Parts of formalized articles
that are only organisational or open-textured: the lists of powers of arts. 43-A n.ºs 1 to 6 and 9, the course of art.
43 n.ºs 5 and 6, the factors of graduation and the composition of the juries (arts. 66 n.ºs 2 to 4, 69 n.ºs 2 to 4), art.
17 n.º 5, art. 29 n.º 2 b), art. 33 n.ºs 1, 3 and 6, art. 58 n.º 4, art. 67 n.º 4, art. 75 n.ºs 2, 4 and 6, art. 82
n.ºs 1 to 3, 5, 6 and 8 (apart from the quadro rule of n.º 5).
-/

namespace Law.Acts.Lei_13_2002.P001

open Law Law.Prazos

/-! ## Helpers -/

/-- `presentes` reach two thirds of `total` (no rounding: `3 * presentes ≥ 2 * total`). -/
def doisTercos (presentes total : Nat) : Bool := decide (2 * total ≤ 3 * presentes)

/-- Smallest number of people present that makes `doisTercos` true for a body of `total`. -/
def quorumMinimo (total : Nat) : Nat := (2 * total + 2) / 3

theorem quorum_minimo (presentes total : Nat) :
    doisTercos presentes total = true ↔ quorumMinimo total ≤ presentes := by
  simp only [doisTercos, quorumMinimo, decide_eq_true_eq]; omega

/-- Last day of a period of `n` continuous days after the event on day `s`; the day of the event is excluded. -/
def fimDias (s n : Nat) : Nat := s + n

/-- An act on day `d` is in time when it is not before the event `s` and not after the last day of the period. -/
def emPrazo (s n d : Nat) : Bool := decide (s ≤ d ∧ d ≤ fimDias s n)

/-- Year in which a mandate that began in `inicio` and lasts `duracao` years ends. -/
def fimMandato (inicio duracao : Nat) : Nat := inicio + duracao

/-- A competition lasts two years, extendable by six months: valid after `meses` months when within 24, or, if it was
extended, within 30. -/
def concursoValido (meses : Nat) (prorrogado : Bool) : Bool :=
  decide (meses ≤ 24) || (prorrogado && decide (meses ≤ 30))

/-! ## Art. 17 — Formações de julgamento -/

/-- Source: Lei 13/2002 [anexo] art. 17 n.º 1 (vigor 2015-10-03). A section judges with the rapporteur and two judges. -/
def secaoComposicaoValida (relator : Bool) (outrosJuizes : Nat) : Bool := relator && outrosJuizes == 2

/-- Source: Lei 13/2002 [anexo] art. 17 n.º 2 (vigor 2015-10-03). The Pleno judges with the rapporteur and all the other judges in office in the section. -/
def plenoComposicaoValida (relator : Bool) (outrosJuizes emExercicioNaSecao : Nat) : Bool :=
  relator && decide (1 ≤ emExercicioNaSecao) && outrosJuizes == emExercicioNaSecao - 1

/-- Source: Lei 13/2002 [anexo] art. 17 n.º 3 (vigor 2015-10-03). The Pleno of the section works only with at least two thirds of the judges. -/
def plenoPodeFuncionar (presentes juizesDaSecao : Nat) : Bool := doisTercos presentes juizesDaSecao

/-- Source: Lei 13/2002 [anexo] art. 17 n.º 4 (vigor 2015-10-03). A judge who voted the decision under appeal may not sit in the Pleno, except in an appeal to unify case law or when needed to reach the quorum of n.º 3. -/
def plenoPodeIntervir (votouDecisaoRecorrida recursoUniformizacao necessarioParaQuorum : Bool) : Bool :=
  !votouDecisaoRecorrida || recursoUniformizacao || necessarioParaQuorum

/-- With `t` judges in the section and `e` of them excluded because they voted the decision under appeal, the others
reach the quorum of n.º 3 without the exception exactly when `3 * e ≤ t`. Beyond that the exception of n.º 4 must be
used. -/
theorem pleno_exclusao_e_quorum (t e : Nat) (h : e ≤ t) :
    plenoPodeFuncionar (t - e) t = true ↔ 3 * e ≤ t := by
  simp only [plenoPodeFuncionar, doisTercos, decide_eq_true_eq]; omega

/-! ## Art. 20 — Duração do mandato -/

/-- Source: Lei 13/2002 [anexo] art. 20 n.º 1 (vigor 1900-01-01). The mandate of the President and vice-presidents of the STA lasts five years, and an election that would be a re-election to the same post is not admissible. -/
def eleicaoPresidenciaSTAAdmissivel (ehReeleicaoParaOMesmoCargo : Bool) : Bool := !ehReeleicaoParaOMesmoCargo

/-- Source: Lei 13/2002 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Year in which a five-year mandate of the President or a vice-president of the STA ends. -/
def fimMandatoSTA (inicio : Nat) : Nat := fimMandato inicio 5

/-- Source: Lei 13/2002 [anexo] art. 20 n.º 2 (vigor 1900-01-01). The President and vice-presidents stay in office after five years until the successors take office. -/
def emFuncoesPresidenteSTA (anosDecorridos : Nat) (sucessoresTomaramPosse : Bool) : Bool :=
  decide (anosDecorridos < 5) || !sucessoresTomaramPosse

/-- There is no maximum: while the successors have not taken office the holder stays in office for any number of years. -/
theorem presidente_sta_sem_limite (anos : Nat) : emFuncoesPresidenteSTA anos false = true := by
  simp [emFuncoesPresidenteSTA]

/-! ## Art. 29 — Uniformização de jurisprudência entre as secções -/

/-- Source: Lei 13/2002 [anexo] art. 29 n.º 1 (vigor 2019-11-11). The Plenário of the STA hears appeals to unify case law when two acórdãos of the two sections contradict each other. -/
def competePlenarioUniformizacao (contradicaoEntreAcordaosDasDuasSecoes : Bool) : Bool :=
  contradicaoEntreAcordaosDasDuasSecoes

/-- Source: Lei 13/2002 [anexo] art. 29 n.º 2 a) (vigor 2019-11-11). Only the Ministério Público at the STA may bring the appeal, within 30 days of the trânsito em julgado of the acórdão em oposição (day numbers; the event day is excluded). -/
def recursoUniformizacaoSTATempestivo (ehMPjuntoDoSTA : Bool) (transito entrega : Nat) : Bool :=
  ehMPjuntoDoSTA && emPrazo transito 30 entrega

/-! ## Art. 33 — Presidência dos tribunais centrais administrativos -/

/-- Judge's category as far as art. 33 n.º 2 needs it. -/
inductive CategoriaTCA where
  | conselheiro
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 33 n.º 2 (vigor 2004-01-01). The president of a central administrative court is elected from the judges with the category of conselheiro who work in the court, unless there are none. -/
def elegivelPresidenteTCA (categoria : CategoriaTCA) (haConselheirosNoTribunal : Bool) : Bool :=
  decide (categoria = .conselheiro) || !haConselheirosNoTribunal

/-- Source: Lei 13/2002 [anexo] art. 33 n.º 4 (vigor 2004-01-01). A five-year mandate of the president and vice-presidents with no re-election; `aplicaArt20n2` says whether the continuation in office until the successor takes possession (the STA rule, via n.º 3 "com as necessárias adaptações") is applied. -/
def emFuncoesPresidenteTCA (anosDecorridos : Nat) (sucessoresTomaramPosse aplicaArt20n2 : Bool) : Bool :=
  decide (anosDecorridos < 5) || (aplicaArt20n2 && !sucessoresTomaramPosse)

/-- Source: Lei 13/2002 [anexo] art. 33 n.º 4 (vigor 2004-01-01). An election of the president or a vice-president of a central court to the same post of the incumbent is not admissible. -/
def eleicaoPresidenciaTCAAdmissivel (ehReeleicaoParaOMesmoCargo : Bool) : Bool := !ehReeleicaoParaOMesmoCargo

/-- Source: Lei 13/2002 [anexo] art. 33 n.º 5 (vigor 2004-01-01). The president is replaced by the vice-presidents, beginning with the older one; result 1 or 2 is the vice-president who replaces, `none` if neither is available. A tie in seniority goes to vice-president 1. -/
def substitutoPresidenteTCA (antiguidade1 antiguidade2 : Nat) (disponivel1 disponivel2 : Bool) : Option Nat :=
  if antiguidade2 > antiguidade1 then
    (if disponivel2 then some 2 else if disponivel1 then some 1 else none)
  else
    (if disponivel1 then some 1 else if disponivel2 then some 2 else none)

/-- The older available vice-president replaces the president: if the older is available, it is the one chosen. -/
theorem substituto_mais_antigo (a1 a2 : Nat) (h : a2 < a1) :
    substitutoPresidenteTCA a1 a2 true true = some 1 := by
  simp [substitutoPresidenteTCA, Nat.not_lt_of_gt h]

/-! ## Arts. 41 and 46 — Julgamento com todos os juízes -/

/-- Source: Lei 13/2002 [anexo] art. 41 n.º 1 (vigor 2019-11-11); Lei 13/2002 [anexo] art. 46 n.º 2 (vigor 2019-11-11). The president may order judgment by all the judges of the court when a new question of law raising serious difficulties arises and may arise in other disputes; the quorum is two thirds of the judges. -/
def julgamentoPorTodosOsJuizes (questaoNova dificuldadesSerias podeColocarSeNoutrosLitigios presidenteDetermina : Bool) : Bool :=
  questaoNova && dificuldadesSerias && podeColocarSeNoutrosLitigios && presidenteDetermina

/-- Source: Lei 13/2002 [anexo] art. 41 n.º 1 (vigor 2019-11-11); Lei 13/2002 [anexo] art. 46 n.º 2 (vigor 2019-11-11). Quorum of the judgment by all the judges: two thirds of the judges of the court. -/
def quorumTodosOsJuizes (presentes juizesDoTribunal : Nat) : Bool := doisTercos presentes juizesDoTribunal

/-- Source: Lei 13/2002 [anexo] art. 46 n.º 1 (vigor 2019-11-11). A tax court works with a singular judge, who judges both facts and law of the cases assigned to him. -/
def tributarioJulgaComJuizSingular (juizesNaFormacao : Nat) : Bool := juizesNaFormacao == 1

/-! ## Art. 43 — Presidente do tribunal -/

/-- Judge's category as far as art. 43 n.º 4 needs it. -/
inductive CategoriaPresidente where
  | desembargador
  | juizDeDireito
  | outra
  deriving DecidableEq, Repr

/-- Data of a judge being considered as president of the courts of a geographical zone. -/
structure CandidatoPresidente where
  categoria : CategoriaPresidente
  funcoesEfetivas : Bool
  /-- classification not lower than Bom com distinção -/
  classificacaoBomComDistincao : Bool
  anosServicoEfetivoNosTribunaisAdministrativos : Nat

/-- Source: Lei 13/2002 [anexo] art. 43 n.º 4 (vigor 2025-07-25). Presidents are appointed in comissão de serviço from judges who either are effective desembargadores, or effective juízes de Direito with ten years of effective service in the administrative courts, in both cases classified not lower than Bom com distinção. -/
def elegivelPresidenteTribunal (c : CandidatoPresidente) : Bool :=
  c.funcoesEfetivas && c.classificacaoBomComDistincao &&
    (match c.categoria with
     | .desembargador => true
     | .juizDeDireito => decide (10 ≤ c.anosServicoEfetivoNosTribunaisAdministrativos)
     | .outra => false)

/-- Source: Lei 13/2002 [anexo] art. 43 n.º 3 (vigor 2025-07-25). The appointment of the president is preceded by the hearing of the judges of the zone; with the eligibility of n.º 4 it makes the appointment regular. -/
def nomeacaoPresidenteRegular (c : CandidatoPresidente) (ouvidosJuizesDaZona : Bool) : Bool :=
  elegivelPresidenteTribunal c && ouvidosJuizesDaZona

/-- Source: Lei 13/2002 [anexo] art. 43 n.º 1 (vigor 2025-07-25). Year in which a mandate of the president of the courts of a zone ends: three years, and with the renewal of n.º 2 three more. -/
def fimMandatoPresidenteTribunal (inicio : Nat) (renovado : Bool) : Nat :=
  fimMandato inicio (if renovado then 6 else 3)

/-- Source: Lei 13/2002 [anexo] art. 43 n.º 2 (vigor 2025-07-25). The mandate may be renewed once, for the same period, after a favourable evaluation by the Conselho Superior; the renewal also needs the prior hearing of n.º 3. -/
def renovacaoPresidenteAdmissivel (renovacoesJaFeitas : Nat) (avaliacaoFavoravel ouvidosJuizesDaZona : Bool) : Bool :=
  decide (renovacoesJaFeitas = 0) && avaliacaoFavoravel && ouvidosJuizesDaZona

/-- A president can serve at most six years: a renewal is never admissible after a renewal. -/
theorem presidente_no_maximo_seis_anos (r : Nat) (a o : Bool) (h : 1 ≤ r) :
    renovacaoPresidenteAdmissivel r a o = false := by
  simp [renovacaoPresidenteAdmissivel]; omega

/-! ## Art. 43-A — Competência do presidente do tribunal -/

/-- Outcome of the president's disciplinary power over a worker. -/
inductive AcaoDisciplinar where
  | aplicaPena
  | instauraProcesso
  | semCompetencia
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 43-A n.º 3 d) (vigor 2023-08-29). The president exercises disciplinary action over the workers of the courts of the zone for a penalty less serious than a multa; in the other cases he opens the disciplinary proceeding if the infraction took place in one of those courts. -/
def acaoDisciplinarPresidente (trabalhadorEmServicoNaZona penaInferiorAMulta infracaoOcorreuNumDosTribunais : Bool) : AcaoDisciplinar :=
  if !trabalhadorEmServicoNaZona then .semCompetencia
  else if penaInferiorAMulta then .aplicaPena
  else if infracaoOcorreuNumDosTribunais then .instauraProcesso
  else .semCompetencia

/-- Groups of competences of the president (n.ºs 2 to 5 of the same article). -/
inductive GrupoCompetencia where
  | representacaoEDirecao
  | funcionais
  | gestaoProcessual
  | administrativas
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 43-A n.º 7 (vigor 2023-08-29). Only the administrative competences of n.º 5 may be delegated in the administrator. -/
def delegavelNoAdministrador (g : GrupoCompetencia) : Bool := decide (g = .administrativas)

/-- Source: Lei 13/2002 [anexo] art. 43-A n.º 8 (vigor 2023-08-29). Acts and regulations of the president are subject to necessary appeal to the Conselho Superior within 30 days (day numbers, event day excluded). -/
def recursoNecessarioPresidenteTempestivo (notificacaoOuPublicacao entrega : Nat) : Bool :=
  emPrazo notificacaoOuPublicacao 30 entrega

/-! ## Art. 58 — Categoria e direitos dos juízes -/

/-- Posts of the administrative and tax jurisdiction named in art. 58. -/
inductive PostoAdm where
  | presidenteSTA | vicePresidenteSTA | juizSTA
  | presidenteTCA | vicePresidenteTCA | juizTCA
  | juizTAC | juizTT
  deriving DecidableEq, Repr

/-- Posts of the courts of general jurisdiction to which they are equated. -/
inductive PostoJudicial where
  | presidenteSTJ | vicePresidenteSTJ | juizSTJ
  | presidenteRelacao | vicePresidenteRelacao | juizRelacao
  | juizDeDireito
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 58 n.ºs 1 a 3 (vigor 2008-01-15). Honras, precedências, categorias, direitos, vencimentos e abonos: STA judges as STJ judges, central court judges as Relação judges, judges of the TAC and tax courts as juízes de direito. -/
def equiparacao : PostoAdm → PostoJudicial
  | .presidenteSTA => .presidenteSTJ
  | .vicePresidenteSTA => .vicePresidenteSTJ
  | .juizSTA => .juizSTJ
  | .presidenteTCA => .presidenteRelacao
  | .vicePresidenteTCA => .vicePresidenteRelacao
  | .juizTCA => .juizRelacao
  | .juizTAC => .juizDeDireito
  | .juizTT => .juizDeDireito

/-- Source: Lei 13/2002 [anexo] art. 58 n.º 5 (vigor 2008-01-15). Judges of the administrative and tax courts rise to juiz de círculo after five years of service in those courts classified Bom com distinção. -/
def ascendeAJuizDeCirculo (anosServicoComBomComDistincao : Nat) : Bool := decide (5 ≤ anosServicoComBomComDistincao)

/-- Judges of the TAC and of the tax courts have the same equivalence. -/
theorem tac_e_tt_equiparados : equiparacao .juizTAC = equiparacao .juizTT := rfl

/-! ## Art. 62 — Permuta -/

/-- Where a judge sits, as far as permuta needs it. -/
inductive Lugar where
  | tacOuTributario
  | superior (tribunal secao : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Permuta is allowed between judges of the TAC and tax courts, and in the higher courts between judges of different sections of the same court. -/
def lugaresPermutaveis (a b : Lugar) : Bool :=
  match a, b with
  | .tacOuTributario, .tacOuTributario => true
  | .superior t1 s1, .superior t2 s2 => t1 == t2 && s1 != s2
  | _, _ => false

/-- Source: Lei 13/2002 [anexo] art. 62 n.ºs 1 e 2 (vigor 1900-01-01). Permuta needs permutable places, no harm to the rights of third parties or the progress of the cases, and more than two years of service in the post for each judge; the Conselho Superior may in justified cases authorise it without the time requirement. -/
def permutaAdmissivel (a b : Lugar) (anosA anosB : Nat)
    (prejudicaTerceiros prejudicaAndamento dispensaTempoAutorizada : Bool) : Bool :=
  lugaresPermutaveis a b && !prejudicaTerceiros && !prejudicaAndamento &&
    ((decide (2 < anosA) && decide (2 < anosB)) || dispensaTempoAutorizada)

/-- A judge of a higher court cannot swap with a judge of a first-instance court. -/
theorem sem_permuta_entre_graus (t s : Nat) : lugaresPermutaveis (.superior t s) .tacOuTributario = false := rfl

/-! ## Arts. 66, 67 and 69 — Concursos e quotas -/

/-- Origin of a candidate to the STA (art. 66 n.º 1). -/
inductive OrigemSTA where
  | juizTCA
  | procuradorGeralAdjunto
  | jurista
  deriving DecidableEq, Repr

/-- A candidate to a place at the STA. -/
structure CandidatoSTA where
  origem : OrigemSTA
  anosServicoNosTCA : Nat
  anosComoProcuradorGeralAdjunto : Nat
  /-- years of functions in the administrative and tax jurisdiction, at the Conselho Consultivo da PGR or as auditor jurídico -/
  anosFuncoesNaJurisdicaoOuConselhoConsultivo : Nat
  anosExperienciaDireitoPublico : Nat

/-- Source: Lei 13/2002 [anexo] art. 66 n.º 1 (vigor 2023-08-29). Who may apply to the STA: judges of the central courts with five years in those courts; procuradores-gerais-adjuntos with five years in the category who held for ten years the functions listed; jurists with at least 20 years of proven experience in public law. -/
def candidatavelSTA (c : CandidatoSTA) : Bool :=
  match c.origem with
  | .juizTCA => decide (5 ≤ c.anosServicoNosTCA)
  | .procuradorGeralAdjunto =>
      decide (5 ≤ c.anosComoProcuradorGeralAdjunto) && decide (10 ≤ c.anosFuncoesNaJurisdicaoOuConselhoConsultivo)
  | .jurista => decide (20 ≤ c.anosExperienciaDireitoPublico)

/-- Source: Lei 13/2002 [anexo] art. 66 n.º 5 (vigor 2023-08-29). Deliberations of the jury are by simple majority; in a tie the president's vote decides (`votoPresidenteFavor`). -/
def deliberacaoJuri (favor contra : Nat) (votoPresidenteFavor : Bool) : Bool :=
  if contra < favor then true else if favor < contra then false else votoPresidenteFavor

/-- In a tie the president's vote decides the deliberation. -/
theorem juri_empate_decide_presidente (n : Nat) (v : Bool) : deliberacaoJuri n n v = v := by
  simp [deliberacaoJuri]

/-- Source: Lei 13/2002 [anexo] art. 66 n.º 6 (vigor 2023-08-29). The Conselho Superior asks each law school to name a professor within 20 working days (`util` is the calendar of working days; the request day is excluded). Last day to answer. -/
def prazoIndicacaoProfessorSTA (util : Nat → Bool) (pedido : Nat) : Nat := addC util pedido 20

/-- Source: Lei 13/2002 [anexo] art. 66 n.º 7 (vigor 2023-08-29). The competition is opened for each section and is valid for two years, extendable by up to six months. -/
def concursoSTAValido (meses : Nat) (prorrogado : Bool) : Bool := concursoValido meses prorrogado

/-- Class of a vacancy at the STA in art. 67 n.º 1. -/
inductive ClasseVaga where
  | juizes
  | magistradoPGA
  | jurista
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 67 n.º 1 (vigor 2025-07-25). In each group of six vacancies of a section, in this order: four judges (candidates of the classes of the alínea a) of the previous article and of alínea a) of art. 66 n.º 1, the first preferred), one magistrate (class c) of the competition rule) and one jurist (class d) of the competition rule). `posicao` counts the section's vacancies from 0. -/
def classeDaVaga (posicao : Nat) : ClasseVaga :=
  match posicao % 6 with
  | 4 => .magistradoPGA
  | 5 => .jurista
  | _ => .juizes

/-- Source: Lei 13/2002 [anexo] art. 67 n.ºs 2 e 3 (vigor 2025-07-25). If the order cannot be observed, candidates of another class are appointed (the order to be restored as soon as possible, within four years); but a vacancy of the jurist class that is not filled by a jurist cannot be filled by others. -/
def vagaPodeSerPreenchidaPorOutraClasse (classe : ClasseVaga) (impossivelObservarAOrdem : Bool) : Bool :=
  impossivelObservarAOrdem && decide (classe ≠ .jurista)

/-- Source: Lei 13/2002 [anexo] art. 67 n.º 2 (vigor 2025-07-25). The order is to be restored as soon as possible, but only within a period of four years. -/
def restabelecimentoDaOrdemAindaPossivel (anosDesdeODesvio : Nat) : Bool := decide (anosDesdeODesvio ≤ 4)

/-- Source: Lei 13/2002 [anexo] art. 67 n.º 5 (vigor 2025-07-25). The number of conselheiros appointed under the jurist class may not exceed one fifth of the legal quadro. -/
def juristasDentroDoTeto (juristas quadro : Nat) : Bool := decide (5 * juristas ≤ quadro)

/-- In every group of six vacancies the order is four judges, a magistrate and a jurist. -/
theorem grupo_de_seis :
    (List.range 6).map classeDaVaga =
      [.juizes, .juizes, .juizes, .juizes, .magistradoPGA, .jurista] := by decide

/-- The quota (one jurist in six) is below the cap of one fifth, but the cap is higher than the quota: with a quadro of
30 the quota gives 5 jurists and the cap allows 6 (so the cap matters only if jurists fill vacancies of other classes
under n.º 2). -/
theorem teto_acima_da_quota :
    juristasDentroDoTeto 5 30 = true ∧ juristasDentroDoTeto 6 30 = true ∧ juristasDentroDoTeto 7 30 = false := by decide

/-- A candidate to the central administrative courts (art. 69 n.º 1). -/
structure CandidatoTCA where
  /-- judge of the TAC or of the tax courts -/
  juizTACouTT : Bool
  anosServicoNesses : Nat
  /-- classification not lower than Bom com distinção -/
  classificacaoBomComDistincao : Bool

/-- Source: Lei 13/2002 [anexo] art. 69 n.º 1 (vigor 2025-07-25). Judges of the TAC and tax courts with five years of service in those courts and classification not lower than Bom com distinção may apply to the central administrative courts. -/
def candidatavelTCA (c : CandidatoTCA) : Bool :=
  c.juizTACouTT && decide (5 ≤ c.anosServicoNesses) && c.classificacaoBomComDistincao

/-- Source: Lei 13/2002 [anexo] art. 69 n.º 5 (vigor 2025-07-25). The Conselho Superior asks each law school to name a professor within 20 working days (`util` is the calendar of working days). Last day to answer. -/
def prazoIndicacaoProfessorTCA (util : Nat → Bool) (pedido : Nat) : Nat := addC util pedido 20

/-- Source: Lei 13/2002 [anexo] art. 69 n.º 6 (vigor 2025-07-25). The competition is valid for two years, extendable by up to six months. -/
def concursoTCAValido (meses : Nat) (prorrogado : Bool) : Bool := concursoValido meses prorrogado

/-! ## Art. 70 — Provimento nos tribunais de primeira instância -/

/-- Way of filling a vacancy in a TAC or tax court. -/
inductive ViaProvimento where
  | transferencia
  | concurso
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 70 (vigor 1900-01-01). Vacancies in the TAC and tax courts are filled by transfer of judges of any of those courts with more than two years of service in their present place, or by competition. -/
def provimentoAdmissivel (via : ViaProvimento) (juizDeTACouTT : Bool) (anosNoLugar : Nat) : Bool :=
  match via with
  | .transferencia => juizDeTACouTT && decide (2 < anosNoLugar)
  | .concurso => true

/-! ## Arts. 75 and 76 — Conselho Superior dos Tribunais Administrativos e Fiscais -/

/-- Members of the Conselho by way of designation. -/
structure ComposicaoConselho where
  designadosPelaRepublica : Nat
  eleitosPelaAssembleia : Nat
  juizesEleitosPelosPares : Nat

/-- Source: Lei 13/2002 [anexo] art. 75 n.º 1 (vigor 1900-01-01). The Conselho is presided over by the President of the STA and has as vogais two named by the President of the Republic, four elected by the Assembleia da República and four judges elected by their peers. -/
def composicaoRegular (c : ComposicaoConselho) : Bool :=
  c.designadosPelaRepublica == 2 && c.eleitosPelaAssembleia == 4 && c.juizesEleitosPelosPares == 4

/-- Source: Lei 13/2002 [anexo] art. 75 n.º 1 (vigor 1900-01-01). Number of members, the president included. -/
def totalMembros (c : ComposicaoConselho) : Nat :=
  1 + c.designadosPelaRepublica + c.eleitosPelaAssembleia + c.juizesEleitosPelosPares

/-- Source: Lei 13/2002 [anexo] art. 75 n.º 3 (vigor 1900-01-01). The elected members have a mandate of four years, with at most one re-election: a person who has already served two mandates cannot be elected again. -/
def podeSerEleitoMembro (mandatosJaCumpridos : Nat) : Bool := decide (mandatosJaCumpridos ≤ 1)

/-- Source: Lei 13/2002 [anexo] art. 75 n.º 5 (vigor 1900-01-01). Electors of the judges' vogais are all the judges serving in the administrative and tax jurisdiction; eligible are only those who are there definitively appointed or in comissão de serviço. -/
def capacidadeEleitoral (servePrestaServicoNaJurisdicao providoDefinitivoOuComissao : Bool) : Bool × Bool :=
  (servePrestaServicoNaJurisdicao, servePrestaServicoNaJurisdicao && providoDefinitivoOuComissao)

/-- Source: Lei 13/2002 [anexo] art. 76 n.º 2 (vigor 1900-01-01). The Conselho works only with two thirds of its members present. -/
def conselhoPodeFuncionar (presentes membros : Nat) : Bool := doisTercos presentes membros

/-- Source: Lei 13/2002 [anexo] art. 76 n.º 1 (vigor 1900-01-01). The president must convene an extraordinary meeting when at least one third of the members ask for it (he may also do so on his own initiative). -/
def deveConvocarExtraordinaria (pedidos membros : Nat) : Bool := decide (membros ≤ 3 * pedidos)

/-- With the president counted among the members (11) the minimum quorum is 8; counting only the ten vogais it would be 7. -/
theorem quorum_conselho_leituras : quorumMinimo 11 = 8 ∧ quorumMinimo 10 = 7 := by decide

/-! ## Art. 82 — Inspeção -/

/-- Category of a candidate to inspector. -/
inductive CategoriaInspetor where
  | conselheiro
  | desembargador
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 82 n.º 4 (vigor 2025-07-25). An inspector is appointed in comissão de serviço for three years, renewable, from the conselheiros or the desembargadores with seniority not lower than five years. -/
def elegivelInspetor (categoria : CategoriaInspetor) (anosAntiguidade : Nat) : Bool :=
  match categoria with
  | .conselheiro => true
  | .desembargador => decide (5 ≤ anosAntiguidade)
  | .outra => false

/-- Source: Lei 13/2002 [anexo] art. 82 n.º 4 (vigor 2025-07-25). Year in which a three-year comissão of inspector ends, with each renewal adding three years. -/
def fimComissaoInspetor (inicio renovacoes : Nat) : Nat := fimMandato inicio (3 * (renovacoes + 1))

/-- Source: Lei 13/2002 [anexo] art. 82 n.º 5 (vigor 2025-07-25). The appointment of an inspector raises the quadro of the court of origin by one place for each inspector, to be extinguished when they return to effective service. -/
def quadroDoTribunalDeOrigem (quadroLegal inspetoresNomeadosDoTribunal : Nat) : Nat := quadroLegal + inspetoresNomeadosDoTribunal

/-- Whose conduct is under inspection. -/
inductive AlvoInspecao where
  | juizSTA
  | juizTCA
  | juizPrimeiraInstancia
  deriving DecidableEq, Repr

/-- Kind of proceeding. -/
inductive TipoProcesso where
  | inspecao
  | inquerito
  | disciplinar
  deriving DecidableEq, Repr

/-- How an STA judge is designated as inspector. -/
inductive Designacao where
  | obrigatorioJuizSTA
  | facultativoJuizSTA
  | semRegraEspecial
  deriving DecidableEq, Repr

/-- Source: Lei 13/2002 [anexo] art. 82 n.º 7 (vigor 2025-07-25). An inspection, inquiry or disciplinary proceeding against a judge of the STA or of a central court is conducted by a judge of the STA (a retired conselheiro with his agreement may be named). -/
def designacaoN7 (alvo : AlvoInspecao) (_tipo : TipoProcesso) : Designacao :=
  match alvo with
  | .juizSTA | .juizTCA => .obrigatorioJuizSTA
  | .juizPrimeiraInstancia => .semRegraEspecial

/-- Source: Lei 13/2002 [anexo] art. 82 n.º 9 (vigor 2025-07-25). In a disciplinary proceeding against a first-instance judge or a judge of a central court an STA judge may be designated for that purpose. -/
def designacaoN9 (alvo : AlvoInspecao) (tipo : TipoProcesso) : Designacao :=
  match alvo, tipo with
  | .juizPrimeiraInstancia, .disciplinar | .juizTCA, .disciplinar => .facultativoJuizSTA
  | _, _ => .semRegraEspecial

/-- Where n.º 7 gives an obligation and n.º 9 a faculty, the case is a disciplinary proceeding against a judge of a
central court. -/
theorem designacao_n7_n9_tca (a : AlvoInspecao) (t : TipoProcesso) :
    (designacaoN7 a t = .obrigatorioJuizSTA ∧ designacaoN9 a t = .facultativoJuizSTA) ↔
      (a = .juizTCA ∧ t = .disciplinar) := by
  cases a <;> cases t <;> simp [designacaoN7, designacaoN9]

/-- The designation applied: n.º 7, where it has a rule, otherwise n.º 9. -/
def designacaoInspetor (alvo : AlvoInspecao) (tipo : TipoProcesso) : Designacao :=
  match designacaoN7 alvo tipo with
  | .semRegraEspecial => designacaoN9 alvo tipo
  | d => d

/-! ## Art. 84 — Recursos -/

/-- Source: Lei 13/2002 [anexo] art. 84 n.º 1 (vigor 1900-01-01). Deliberations of the Conselho concerning magistrates are challenged before the Secção de Contencioso Administrativo of the STA. -/
def impugnavelNaSecaoCA (deliberacaoRespeitaAMagistrado : Bool) : Bool := deliberacaoRespeitaAMagistrado

/-- Source: Lei 13/2002 [anexo] art. 84 n.º 2 (vigor 1900-01-01). Decisions of the president of the Conselho taken under delegated competence are challengeable before the same Section, and administratively before the Conselho within 15 days (day numbers, event day excluded). -/
def impugnacaoAdministrativaTempestiva (notificacao entrega : Nat) : Bool := emPrazo notificacao 15 entrega

end Law.Acts.Lei_13_2002.P001
