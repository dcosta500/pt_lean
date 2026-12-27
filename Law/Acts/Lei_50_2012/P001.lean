import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 50/2012 (regime jurídico da atividade empresarial local), batch 001

## Articles formalized
Arts. 8, 12, 16, 18 (serviços municipalizados), 19, 22, 25, 44, 54, 55 n.º 5, 61, 62, 68 and 70.

## Modelling choices and readings
* Money is integer cents; rates are milli-percent (`Law.Rate`); dates are `Law.Date`; periods in
  months use `Law.Prazos.addMonths`.
* The law states no rule of its own for counting. The «15 dias» and the six months are continuous,
  and an end on a Sunday or holiday passes to the next working day (DL 47344/1966 [anexo] art. 279.º
  e), `passaFim`). The other reading, for the communications and deliberations as acts of an
  administrative procedure (CPA art. 87.º): 15 working days, and an end in months passes from
  Saturday too.
* «15 dias» is counted as fifteen days. The other reading: two weeks (art. 279.º d)), one day less.
* Where the text does not say what starts a period of 15 days, the natural event is a parameter:
  art. 8 n.º 4 (creation), art. 16 n.º 4 (the agreement), art. 18 n.º 3 (the extinction), art. 22
  n.º 2 (the constitution or participation), art. 25 n.º 7 (the opinion), art. 54 n.º 2 (the
  acquisition), art. 61 n.º 3 (the deliberation).
* Durations, antecedences and windows do not pass: the three-year mandate of art. 12 n.º 3, which
  runs to the end of its last day (art. 279.º c)); the 30 days of art. 44 n.º 1; the 12 months of
  art. 62 n.º 9 (the other reading: a period to open the competition, which passes); the year of
  art. 62 n.º 11, counted back from the deliberation (`Law.Prazos.mesesAntes`).
* The six months of art. 68 n.os 2 and 3 and of art. 70 n.os 1 and 6 only have an end set by the
  law, so an act done before the entry into force fulfils the duty (`ateSeisMeses`). The other
  reading: «No prazo de seis meses após a entrada em vigor» is a window that opens on the entry
  into force, and an earlier act does not count.
* Art. 68 n.º 3 asks each of its two acts only of the empresa local that has what to sell or what
  to leave.
* Facts left to judgment or to other articles (whether a society is under "influência dominante",
  whether a study is adequate, whether art. 66 applies) are `Bool` inputs.
* Art. 62 n.º 1 says "nos últimos três anos" in each of a) to d). `Leitura.soma` reads the three
  years together (sums of the three exercícios), `Leitura.cadaAno` reads that the situation holds in
  each of the three. `art62_cadaAno_implica_soma` and `art62_soma_nao_implica_cadaAno` show that
  `cadaAno` is strictly narrower.
* Art. 62 n.º 1 c) is encoded literally: operating result minus amortizações e depreciações is
  negative. Where «resultado operacional» is the accounting figure, from which they are already
  deducted, the letter deducts them twice. The law does not define it, so this is not a finding.
* Art. 62 n.º 16: for the entities of art. 58 n.º 3, only exercícios that begin on or after the
  start of the count (a parameter: the entry into force of Lei 69/2015 is not given in the DB text)
  enter the three years.
* Arts. 68 and 70 are transitional rules counted from the entry into force of the law, the parameter
  `entrada`: 1-9-2012 (`entradaEmVigor`, art. 72.º).
* Art. 70 n.º 4, «nos três anos imediatamente anteriores à entrada em vigor»: the last three closed
  exercícios (2009 to 2011 for calendar years), the only ones with accounts. The other reading: the
  exercícios begun in the 36 months before the entry into force (2010 to 2012, the last still
  running).

## What the theorems show
* Art. 62 n.º 1: the two readings of "últimos três anos" (above); the exemption of n.º 15 removes
  every ground.
* Art. 16 n.º 2: what may be handed to the municipality is the positive result minus the debt, never
  below zero (`resultadoEntregavel_le`, `entregavel_mais_retido`).
* Art. 25: the second remunerated member needs a three-year sum of proveitos of at least 15 million
  euros (`art25_limiar`).
* Art. 44: reincidence doubles the retention; demonstrating exercise of the company rights removes it.
* Art. 70 n.º 2: the duty arises only after the period, and adapting the statutes later does not
  remove it (`art70_adequacao_tardia_mantem_dever`).

## Findings
None.

## Left out
Art. 8 n.º 1, 2, 5; art. 12 n.º 2 (nomination by the câmara, with free dismissal) beyond the
mandate; art. 16 n.º 1 (budget attachment is encoded only as equality of totals); art. 19 n.º 2, 3
(only a Bool); art. 22 n.º 3, 4 (duties of the conservatória and of the DGAL); art. 25 n.º 1, 6
(competences of the fiscal único, except the 15-day report of n.º 7); art. 44 n.º 6; art. 55 n.º 1,
2, 3, 4 (internal control, balanced results, information, application of other articles); art. 62
n.º 4, 5, 10, 18 (cross-references and employment-law consequences) and the condition of n.º 6 that
the workers be assigned to, and needed for, the integrated activities; the six months of art. 70
n.º 3; art. 70 n.º 5.
-/

namespace Law.Acts.Lei_50_2012.P001

open Law
open Law.Prazos (addMonths emFalta mesesAntes passaFim)

/-- Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). `done` is within the `n` days
after `start`; an end on a Sunday or holiday passes to the next working day. -/
def withinDays (start done : Date) (n : Nat) : Bool :=
  decide (start ≤ done) && decide (done ≤ passaFim (start.addDays n))

/-- Source: DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). The same for `k` months. -/
def withinMonths (start done : Date) (k : Nat) : Bool :=
  decide (start ≤ done) && decide (done ≤ passaFim (addMonths start k))

/-- Source: Lei 50/2012 [corpo] art. 72 (vigor 1900-01-01). The law enters into force on the 1st of
the month after its publication, of 31-8-2012. -/
def entradaEmVigor : Date := ⟨2012, 9, 1⟩

/-! ## Artigo 8 -/

/-- The study required before creating municipalized services covers three aspects. -/
structure EstudoCriacao where
  economico : Bool
  tecnico : Bool
  financeiro : Bool

/-- Source: Lei 50/2012 [corpo] art. 8 n.º 3 (vigor 2015-07-17). The creation is preceded by a study of the economic, technical and financial aspects. -/
def estudoCompleto (e : EstudoCriacao) : Bool := e.economico && e.tecnico && e.financeiro

/-- Source: Lei 50/2012 [corpo] art. 8 n.º 4 (vigor 2015-07-17). The creation is communicated to the DGAL within 15 days. -/
def art8ComunicacaoNoPrazo (criacao comunicacao : Date) : Bool := withinDays criacao comunicacao 15

/-- Created on 14 March 2026: the 15th day is Sunday, the 29th, and passes to Monday. -/
example : art8ComunicacaoNoPrazo ⟨2026, 3, 14⟩ ⟨2026, 3, 30⟩ = true ∧
    art8ComunicacaoNoPrazo ⟨2026, 3, 14⟩ ⟨2026, 3, 31⟩ = false := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 8 n.º 3 (vigor 2015-07-17). The creation is regular only if the complete study was done on or before the creation date. -/
def art8CriacaoRegular (e : EstudoCriacao) (estudoFeitoEm criacao : Date) : Bool :=
  estudoCompleto e && decide (estudoFeitoEm ≤ criacao)

/-! ## Artigo 12 -/

/-- Source: Lei 50/2012 [corpo] art. 12 n.º 1 (vigor 2020-04-01). The council is one president and two vogais. -/
def conselhoComposto (presidentes vogais : Nat) : Bool := presidentes == 1 && vogais == 2

/-- Source: Lei 50/2012 [corpo] art. 12 n.º 3 (vigor 2020-04-01). The mandate lasts three years. -/
def fimMandato (nomeacao : Date) : Date := addMonths nomeacao 36

/-- Source: Lei 50/2012 [corpo] art. 12 n.º 2 (vigor 2020-04-01). A member is in office until the end of the three-year mandate, unless dismissed earlier (dismissal at any time by the câmara). -/
def emFuncoes (nomeacao hoje : Date) (exoneracao : Option Date) : Bool :=
  decide (nomeacao ≤ hoje) && decide (hoje ≤ fimMandato nomeacao) &&
    (match exoneracao with
     | none => true
     | some e => decide (hoje < e))

/-- Appointed on 15 March 2023: still in office on Sunday, 15 March 2026, and not on the 16th. -/
example : emFuncoes ⟨2023, 3, 15⟩ ⟨2026, 3, 15⟩ none = true ∧
    emFuncoes ⟨2023, 3, 15⟩ ⟨2026, 3, 16⟩ none = false := by
  decide

/-! ## Artigo 16 -/

/-- Source: Lei 50/2012 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The totals of receitas and despesas are inscribed in the municipal budget. -/
def totaisInscritos (receitas despesas inscritoReceitas inscritoDespesas : Int) : Bool :=
  inscritoReceitas == receitas && inscritoDespesas == despesas

/-- Source: Lei 50/2012 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Losses from operation are covered by the municipal budget. -/
def perdaCobertaPeloMunicipio (resultado : Int) : Int := if resultado < 0 then -resultado else 0

/-- Source: Lei 50/2012 [corpo] art. 16 n.º 2 (vigor 1900-01-01). A positive result goes to the municipality, except the part corresponding to sums owed to the services for services rendered and goods supplied. -/
def resultadoEntregavel (resultado dividas : Int) : Int :=
  if resultado ≤ 0 then 0 else if resultado ≤ dividas then 0 else resultado - dividas

/-- The part of a positive result that may not be handed over. -/
def resultadoRetido (resultado dividas : Int) : Int :=
  (if resultado ≤ 0 then 0 else resultado) - resultadoEntregavel resultado dividas

/-- Source: Lei 50/2012 [corpo] art. 16 n.º 3 (vigor 1900-01-01). The accounts are published on the municipality's website only after appraisal by the deliberative organ. -/
def contasPublicaveis (apreciadasPeloOrgaoDeliberativo : Bool) : Bool := apreciadasPeloOrgaoDeliberativo

/-- Source: Lei 50/2012 [corpo] art. 16 n.º 4 (vigor 1900-01-01). The agreement distributing losses or profits of intermunicipalized services is communicated to the DGAL within 15 days. -/
def art16AcordoComunicadoNoPrazo (acordo comunicacao : Date) : Bool := withinDays acordo comunicacao 15

theorem resultadoEntregavel_le (r d : Int) (hd : 0 ≤ d) : 0 ≤ resultadoEntregavel r d ∧ resultadoEntregavel r d ≤ max r 0 := by
  unfold resultadoEntregavel; split <;> (try split) <;> omega

theorem entregavel_mais_retido (r d : Int) :
    resultadoEntregavel r d + resultadoRetido r d = (if r ≤ 0 then 0 else r) := by
  unfold resultadoRetido; split <;> omega

/-! ## Artigo 18 -/

/-- Source: Lei 50/2012 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The extinction deliberation names the alternative organisational solution, with studies and grounds. -/
def art18Instruida (alternativa estudos fundamentacao : Bool) : Bool := alternativa && estudos && fundamentacao

/-- Source: Lei 50/2012 [corpo] art. 18 n.º 2 (vigor 1900-01-01). If the extinction is an externalisation, the studies must show economic and financial viability. -/
def art18Externalizacao (externalizacao viabilidadeDemonstrada : Bool) : Bool :=
  !externalizacao || viabilidadeDemonstrada

/-- Source: Lei 50/2012 [corpo] art. 18 n.º 3 (vigor 1900-01-01). The extinction is communicated to the DGAL within 15 days. -/
def art18ComunicacaoNoPrazo (extincao comunicacao : Date) : Bool := withinDays extincao comunicacao 15

/-! ## Artigo 19 -/

/-- Facts about a company and its public participants relevant to art. 19 n.º 1. -/
structure Sociedade where
  constituidaOuParticipada : Bool
  maioriaCapitalOuVotos : Bool
  designaOuDestituiMaioriaOrgaos : Bool
  outroControloDeGestao : Bool

/-- Source: Lei 50/2012 [corpo] art. 19 n.º 1 (vigor 1900-01-01). A company is an empresa local if the public participants can exercise a dominant influence by one of the three requirements a) to c). -/
def empresaLocal (s : Sociedade) : Bool :=
  s.constituidaOuParticipada && (s.maioriaCapitalOuVotos || s.designaOuDestituiMaioriaOrgaos || s.outroControloDeGestao)

/-- Who exercises the dominant influence. -/
inductive Dominante
  | umMunicipio
  | doisOuMaisMunicipiosOuAssociacao
  | areaMetropolitana
  deriving DecidableEq, Repr

inductive Natureza
  | municipal
  | intermunicipal
  | metropolitana
  deriving DecidableEq, Repr

/-- Source: Lei 50/2012 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The nature of the empresa local follows who exercises the dominant influence. -/
def natureza : Dominante → Natureza
  | .umMunicipio => .municipal
  | .doisOuMaisMunicipiosOuAssociacao => .intermunicipal
  | .areaMetropolitana => .metropolitana

/-- Source: Lei 50/2012 [corpo] art. 19 n.º 5 (vigor 1900-01-01). The name carries E. M., E. I. M. or E. M. T. according to the nature. -/
def indicacaoDeNatureza : Natureza → String
  | .municipal => "E. M."
  | .intermunicipal => "E. I. M."
  | .metropolitana => "E. M. T."

/-- Source: Lei 50/2012 [corpo] art. 19 n.º 6 (vigor 1900-01-01). Only limited-liability empresas locais may be constituted. -/
def art19Constituivel (responsabilidadeLimitada : Bool) : Bool := responsabilidadeLimitada

/-- Source: Lei 50/2012 [corpo] art. 19 n.º 3 (vigor 1900-01-01). A one-person company must also satisfy all other requirements of the commercial law. -/
def art19Unipessoal (observaLeiComercial : Bool) : Bool := observaLeiComercial

theorem indicacoes_distintas :
    indicacaoDeNatureza .municipal ≠ indicacaoDeNatureza .intermunicipal ∧
    indicacaoDeNatureza .municipal ≠ indicacaoDeNatureza .metropolitana ∧
    indicacaoDeNatureza .intermunicipal ≠ indicacaoDeNatureza .metropolitana := by decide

/-! ## Artigo 22 -/

/-- Source: Lei 50/2012 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Constituting an empresa local or acquiring a dominant participation is for the deliberative organs, on proposal of the executive organs. -/
def art22Competencia (deliberativo propostaDoExecutivo : Bool) : Bool := deliberativo && propostaDoExecutivo

/-- Source: Lei 50/2012 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Constitution or participation is communicated within 15 days to the IGF and the DGAL, and to the sector regulator when there is one. -/
def art22Comunicacao (constituicao : Date) (igf dgal : Option Date) (haRegulador : Bool) (regulador : Option Date) : Bool :=
  (match igf with | some d => withinDays constituicao d 15 | none => false) &&
  (match dgal with | some d => withinDays constituicao d 15 | none => false) &&
  (!haRegulador || (match regulador with | some d => withinDays constituicao d 15 | none => false))

/-! ## Artigo 25 -/

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 2 (vigor 1900-01-01). An empresa local always has a general meeting and a single auditor. -/
def art25OrgaosObrigatorios (temAssembleiaGeral temFiscalUnico : Bool) : Bool := temAssembleiaGeral && temFiscalUnico

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 5 (vigor 1900-01-01). The single auditor is a ROC or a SROC. -/
def art25FiscalUnicoValido (roc sroc : Bool) : Bool := roc || sroc

/-- Five million euros in cents. -/
def limiarProveitos : Int := 500000000

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 3 e 4 (vigor 1900-01-01). One member of the management body may be remunerated; two if the average annual proveitos of the last three years are at least five million euros (compared as the sum of three years against three times the threshold, so no rounding is needed). -/
def maxRemunerados (p1 p2 p3 : Int) : Nat :=
  if 3 * limiarProveitos ≤ p1 + p2 + p3 then 2 else 1

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 3 e 4 (vigor 1900-01-01). The number of remunerated members of the management body is within the limit. -/
def art25RemuneracaoValida (remunerados : Nat) (p1 p2 p3 : Int) : Bool :=
  decide (remunerados ≤ maxRemunerados p1 p2 p3)

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 8 (vigor 1900-01-01). Members of the general meeting are not remunerated. -/
def art25AssembleiaRemunerada : Bool := false

/-- Source: Lei 50/2012 [corpo] art. 25 n.º 7 (vigor 1900-01-01). The opinions of n.º 6 a) to c) go to the IGF within 15 days. -/
def art25ParecerComunicado (parecer comunicacao : Date) : Bool := withinDays parecer comunicacao 15

theorem art25_limiar (p1 p2 p3 : Int) :
    maxRemunerados p1 p2 p3 = 2 ↔ 3 * limiarProveitos ≤ p1 + p2 + p3 := by
  unfold maxRemunerados; split <;> simp_all

theorem art25_monotono (p1 p2 p3 q1 q2 q3 : Int) (h : p1 + p2 + p3 ≤ q1 + q2 + q3) :
    maxRemunerados p1 p2 p3 ≤ maxRemunerados q1 q2 q3 := by
  unfold maxRemunerados
  by_cases h1 : 3 * limiarProveitos ≤ p1 + p2 + p3 <;> by_cases h2 : 3 * limiarProveitos ≤ q1 + q2 + q3 <;>
    simp [h1, h2] <;> simp only [limiarProveitos] at * <;> omega

/-! ## Artigo 44 -/

/-- The kind of public participant. -/
inductive Participante
  | municipio
  | associacaoOuAreaMetropolitana
  deriving DecidableEq, Repr

/-- Consequence of a failure to supply information. -/
inductive Sancao
  | nenhuma
  | retencaoDuodecimoFGM (taxa : Rate)
  | suspensaoTransferencias
  deriving DecidableEq, Repr

/-- Source: Lei 50/2012 [corpo] art. 44 n.º 1 (vigor 1900-01-01). The periodicity and terms of information are set by the DGAL at least 30 days in advance. -/
def art44PrazoDefinidoValido (definicao limite : Date) : Bool := decide (definicao.addDays 30 ≤ limite)

/-- Source: Lei 50/2012 [corpo] art. 44 n.º 2 a 5 e 7 (vigor 1900-01-01). While the information duty is unmet: a municipality has 10 % (20 % on reincidence) of the monthly FGM current transfers withheld; an association or metropolitan area has transfers suspended; none if the participant shows it used its company rights. The sanction ends when the duty is met (`incumprimento = false`). -/
def sancaoInformacao (p : Participante) (incumprimento reincidente demonstrouDireitosSocietarios : Bool) : Sancao :=
  if !incumprimento || demonstrouDireitosSocietarios then .nenhuma
  else match p with
    | .municipio => .retencaoDuodecimoFGM (if reincidente then 20000 else 10000)
    | .associacaoOuAreaMetropolitana => .suspensaoTransferencias

/-- Source: Lei 50/2012 [corpo] art. 44 n.º 2 e 4 (vigor 1900-01-01). The amount withheld from a monthly instalment (duodécimo), in units of 10⁻⁵ cent as in `Law.scaled`. -/
def valorRetido (duodecimo : Int) (taxa : Rate) : Int := scaled duodecimo taxa

theorem art44_reincidencia_dobra (inc dem : Bool) (h : inc = true) (hd : dem = false) :
    sancaoInformacao .municipio inc true dem = .retencaoDuodecimoFGM 20000 ∧
    sancaoInformacao .municipio inc false dem = .retencaoDuodecimoFGM 10000 := by
  subst h; subst hd; decide

theorem art44_demonstracao_afasta (p : Participante) (inc rei : Bool) :
    sancaoInformacao p inc rei true = .nenhuma := by
  unfold sancaoInformacao; simp

theorem art44_cumprimento_afasta (p : Participante) (rei dem : Bool) :
    sancaoInformacao p false rei dem = .nenhuma := by
  unfold sancaoInformacao; simp

/-! ## Artigo 54 -/

/-- Source: Lei 50/2012 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Acquiring local participations is subject to prior review by the Tribunal de Contas, whatever the amount. -/
def art54FiscalizacaoPrevia (_montante : Int) : Bool := true

/-- Source: Lei 50/2012 [corpo] art. 54 n.º 2 (vigor 1900-01-01). The acquisition is communicated to the IGF and the DGAL within 15 days. -/
def art54Comunicacao (aquisicao : Date) (igf dgal : Option Date) : Bool :=
  (match igf with | some d => withinDays aquisicao d 15 | none => false) &&
  (match dgal with | some d => withinDays aquisicao d 15 | none => false)

/-! ## Artigo 55 -/

/-- Source: Lei 50/2012 [corpo] art. 55 n.º 5 (vigor 2022-06-28). Art. 41 n.º 1 does not apply to a participant in a multimunicipal water or sanitation and solid-waste system holding less than 10 % of the share capital (capital share in milli-percent). -/
def art41n1Aplica (multimunicipal : Bool) (participacao : Rate) : Bool :=
  !(multimunicipal && decide (participacao < 10000))

/-! ## Artigo 61 -/

/-- Source: Lei 50/2012 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Selling all or part of the capital is for the deliberative organ, on proposal of the executive organ. -/
def art61Alienacao (deliberativo propostaDoExecutivo : Bool) : Bool := deliberativo && propostaDoExecutivo

/-- Source: Lei 50/2012 [corpo] art. 61 n.º 2 (vigor 1900-01-01). Dissolution, transformation, integration, merger or internalisation needs prior deliberation of the organs competent to constitute the company. -/
def art61DeliberacaoPrevia (deliberacaoDosOrgaosCompetentes : Bool) : Bool := deliberacaoDosOrgaosCompetentes

/-- Source: Lei 50/2012 [corpo] art. 61 n.º 3 (vigor 1900-01-01). The deliberations are communicated to the DGAL and the IGF (and to the regulator when there is one) within 15 days, with the integration or internalisation plan where there is one. -/
def art61Comunicacao (deliberacao : Date) (dgal igf : Option Date) (haRegulador : Bool) (regulador : Option Date)
    (haPlano planoIncluido : Bool) : Bool :=
  (match dgal with | some d => withinDays deliberacao d 15 | none => false) &&
  (match igf with | some d => withinDays deliberacao d 15 | none => false) &&
  (!haRegulador || (match regulador with | some d => withinDays deliberacao d 15 | none => false)) &&
  (!haPlano || planoIncluido)

/-! ## Artigo 62 -/

/-- One financial year of an empresa local, in cents. -/
structure Exercicio where
  inicio : Date
  vendas : Int
  gastos : Int
  subsidios : Int
  receitas : Int
  resultadoOperacional : Int
  amortizacoes : Int
  resultadoLiquido : Int

/-- The last three exercícios. -/
structure Trienio where
  e1 : Exercicio
  e2 : Exercicio
  e3 : Exercicio

/-- How "nos últimos três anos" is read. -/
inductive Leitura
  | soma
  | cadaAno
  deriving DecidableEq, Repr

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 a) (vigor 2025-01-01). Sales and services do not cover at least 50 % of total costs. -/
def criterioA (l : Leitura) (t : Trienio) : Bool :=
  match l with
  | .soma => decide (2 * (t.e1.vendas + t.e2.vendas + t.e3.vendas) < t.e1.gastos + t.e2.gastos + t.e3.gastos)
  | .cadaAno => decide (2 * t.e1.vendas < t.e1.gastos) && decide (2 * t.e2.vendas < t.e2.gastos) && decide (2 * t.e3.vendas < t.e3.gastos)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 b) (vigor 2025-01-01). Operating subsidies from the participant exceed 50 % of receitas. -/
def criterioB (l : Leitura) (t : Trienio) : Bool :=
  match l with
  | .soma => decide (t.e1.receitas + t.e2.receitas + t.e3.receitas < 2 * (t.e1.subsidios + t.e2.subsidios + t.e3.subsidios))
  | .cadaAno => decide (t.e1.receitas < 2 * t.e1.subsidios) && decide (t.e2.receitas < 2 * t.e2.subsidios) && decide (t.e3.receitas < 2 * t.e3.subsidios)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 c) (vigor 2025-01-01). Operating result minus amortizações e depreciações is negative. -/
def criterioC (l : Leitura) (t : Trienio) : Bool :=
  match l with
  | .soma => decide ((t.e1.resultadoOperacional - t.e1.amortizacoes) + (t.e2.resultadoOperacional - t.e2.amortizacoes) + (t.e3.resultadoOperacional - t.e3.amortizacoes) < 0)
  | .cadaAno => decide (t.e1.resultadoOperacional - t.e1.amortizacoes < 0) && decide (t.e2.resultadoOperacional - t.e2.amortizacoes < 0) && decide (t.e3.resultadoOperacional - t.e3.amortizacoes < 0)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 d) (vigor 2025-01-01). The net result is negative. -/
def criterioD (l : Leitura) (t : Trienio) : Bool :=
  match l with
  | .soma => decide (t.e1.resultadoLiquido + t.e2.resultadoLiquido + t.e3.resultadoLiquido < 0)
  | .cadaAno => decide (t.e1.resultadoLiquido < 0) && decide (t.e2.resultadoLiquido < 0) && decide (t.e3.resultadoLiquido < 0)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1, 3, 14 e 15 (vigor 2025-01-01). Dissolution is mandatory if one of a) to d) holds; a) only after the exploration phase starts (n.º 3) and not for companies mainly in teaching and vocational training (n.º 14); none of n.º 1 for companies mainly in the activities of n.º 15. -/
def dissolucaoObrigatoria (l : Leitura) (t : Trienio) (faseExploracao principalEnsinoFormacao isentaN15 : Bool) : Bool :=
  !isentaN15 &&
  ((criterioA l t && faseExploracao && !principalEnsinoFormacao) || criterioB l t || criterioC l t || criterioD l t)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 16 (vigor 2025-01-01). For the entities of art. 58 n.º 3 only exercícios beginning on or after the start of the count are in the three years. -/
def contagemArt58 (inicioContagem : Date) (t : Trienio) : Bool :=
  decide (inicioContagem ≤ t.e1.inicio) && decide (inicioContagem ≤ t.e2.inicio) && decide (inicioContagem ≤ t.e3.inicio)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 e 16 (vigor 2025-01-01). Mandatory dissolution for an entity of art. 58 n.º 3: the three years must all fall in the counted period. -/
def dissolucaoObrigatoriaArt58 (inicioContagem : Date) (l : Leitura) (t : Trienio) (a b c : Bool) : Bool :=
  contagemArt58 inicioContagem t && dissolucaoObrigatoria l t a b c

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 1 e 2 (vigor 2025-01-01). The dissolution deliberation
is due within six months of the situation (also for the regimes of arts. 63 to 65). -/
def art62PrazoDeliberacao (situacao deliberacao : Date) : Bool :=
  withinMonths situacao deliberacao 6

/-- A situation of 1 November 2025: 1 May 2026 is a holiday, so Saturday the 2nd is in time. -/
example : art62PrazoDeliberacao ⟨2025, 11, 1⟩ ⟨2026, 5, 2⟩ = true ∧
    art62PrazoDeliberacao ⟨2025, 11, 1⟩ ⟨2026, 5, 3⟩ = false := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 11 (vigor 2025-01-01). Art. 62 n.º 6 to 10 apply only to
permanent workers admitted at least one year before the dissolution deliberation. -/
def art62TrabalhadorAbrangido (contratoSemTermo : Bool) (admissao deliberacao : Date) : Bool :=
  contratoSemTermo && decide (admissao ≤ mesesAntes deliberacao 12)

/-- For a deliberation of 28 February 2025, admission on 29 February 2024 is one day short. -/
example : art62TrabalhadorAbrangido true ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = false ∧
    art62TrabalhadorAbrangido true ⟨2024, 2, 28⟩ ⟨2025, 2, 28⟩ = true := by
  decide

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 6, 7 e 11 (vigor 2025-01-01). A cedência agreement of a
company in liquidation, for a covered worker, made within six months after the dissolution
deliberation (otherwise void). -/
def art62AcordoCedenciaValido (contratoSemTermo emLiquidacao : Bool)
    (admissao deliberacao acordo : Date) : Bool :=
  emLiquidacao && art62TrabalhadorAbrangido contratoSemTermo admissao deliberacao &&
    withinMonths deliberacao acordo 6

/-- Deliberation of 1 November 2025: an agreement of 2 May 2026 is valid; one for a worker admitted
three months before the deliberation is not. -/
example : art62AcordoCedenciaValido true true ⟨2020, 1, 6⟩ ⟨2025, 11, 1⟩ ⟨2026, 5, 2⟩ = true ∧
    art62AcordoCedenciaValido true true ⟨2025, 8, 1⟩ ⟨2025, 11, 1⟩ ⟨2026, 5, 2⟩ = false := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 8, 9, 11 e 13 (vigor 2025-01-01). While dissolution or
liquidation is pending, a covered seconded worker may apply to a public-employment-only competition
opened within 12 months of the agreement, for posts matching the work being done. -/
def art62PodeCandidatar (contratoSemTermo cedenciaN6 postoCorrespondeAFuncoes emPendencia : Bool)
    (admissao deliberacao acordo abertura : Date) : Bool :=
  art62TrabalhadorAbrangido contratoSemTermo admissao deliberacao && cedenciaN6 &&
    postoCorrespondeAFuncoes && emPendencia &&
    decide (acordo ≤ abertura) && decide (abertura ≤ addMonths acordo 12)

/-- A worker admitted three months before the deliberation may not apply; one admitted a full year
before may. -/
example : art62PodeCandidatar true true true true
      ⟨2025, 8, 1⟩ ⟨2025, 11, 1⟩ ⟨2025, 12, 1⟩ ⟨2026, 3, 2⟩ = false ∧
    art62PodeCandidatar true true true true
      ⟨2024, 11, 1⟩ ⟨2025, 11, 1⟩ ⟨2025, 12, 1⟩ ⟨2026, 3, 2⟩ = true := by
  decide

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 11 (vigor 2025-01-01). A covered worker who forms a
permanent public employment relationship is owed no compensation for the former post. -/
def art62CompensacaoAfastada (trabalhadorAbrangido constituiEmpregoPublico : Bool) : Bool :=
  trabalhadorAbrangido && constituiEmpregoPublico

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 12 (vigor 2025-01-01). A dissolution deliberation implying integration or internalisation comes with a plan listing the activities, the posts and the budget availability. -/
def art62PlanoCompleto (implicaIntegracao atividades postos disponibilidades : Bool) : Bool :=
  !implicaIntegracao || (atividades && postos && disponibilidades)

/-- Source: Lei 50/2012 [corpo] art. 62 n.º 17 (vigor 2025-01-01). In a mandatory dissolution, transferring fixed assets to the municipality during the adjustment period requires no VAT adjustment unless the deduction was exercised fraudulently or abusively (then the general rules, not decided here, apply). -/
def art62IsentoRegularizacaoIVA (dissolucaoObrigatoria transmissaoParaMunicipio duranteRegularizacao fraudulentoOuAbusivo : Bool) : Bool :=
  dissolucaoObrigatoria && transmissaoParaMunicipio && duranteRegularizacao && !fraudulentoOuAbusivo

theorem art62_cadaAno_implica_soma (t : Trienio) :
    (criterioA .cadaAno t = true → criterioA .soma t = true) ∧
    (criterioB .cadaAno t = true → criterioB .soma t = true) ∧
    (criterioC .cadaAno t = true → criterioC .soma t = true) ∧
    (criterioD .cadaAno t = true → criterioD .soma t = true) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> intro h <;> simp [criterioA, criterioB, criterioC, criterioD] at h ⊢ <;> omega

theorem art62_cadaAno_implica_dissolucao_soma (t : Trienio) (a b c : Bool)
    (h : dissolucaoObrigatoria .cadaAno t a b c = true) : dissolucaoObrigatoria .soma t a b c = true := by
  obtain ⟨hA, hB, hC, hD⟩ := art62_cadaAno_implica_soma t
  unfold dissolucaoObrigatoria at *
  revert hA hB hC hD h
  generalize criterioA .cadaAno t = a1
  generalize criterioA .soma t = a2
  generalize criterioB .cadaAno t = b1
  generalize criterioB .soma t = b2
  generalize criterioC .cadaAno t = c1
  generalize criterioC .soma t = c2
  generalize criterioD .cadaAno t = d1
  generalize criterioD .soma t = d2
  revert a b c a1 a2 b1 b2 c1 c2 d1 d2
  decide

private def ex (v g : Int) : Exercicio :=
  ⟨⟨2020, 1, 1⟩, v, g, 0, 0, 0, 0, 0⟩

/-- Criterion a) can hold on the sum without holding in every year: sales 0, 60, 60 against costs 100 each. -/
theorem art62_soma_nao_implica_cadaAno :
    ∃ t : Trienio, criterioA .soma t = true ∧ criterioA .cadaAno t = false :=
  ⟨⟨ex 0 100, ex 60 100, ex 60 100⟩, by decide, by decide⟩

theorem art62_isencao_n15 (l : Leitura) (t : Trienio) (a b : Bool) :
    dissolucaoObrigatoria l t a b true = false := by
  simp [dissolucaoObrigatoria]

theorem art62_a_exige_exploracao (l : Leitura) (t : Trienio) (b c : Bool)
    (hB : criterioB l t = false) (hC : criterioC l t = false) (hD : criterioD l t = false) :
    dissolucaoObrigatoria l t false b c = false := by
  simp [dissolucaoObrigatoria, hB, hC, hD]

/-! ## Artigo 68 -/

/-- Source: Lei 50/2012 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Until liquidation closes or the positions are sold, a company in which an empresa local has (or can have) a dominant position is itself an empresa local. -/
def art68ConsideradaEmpresaLocal (posicaoDominante liquidacaoEncerrada posicoesAlienadas : Bool) : Bool :=
  posicaoDominante && !liquidacaoEncerrada && !posicoesAlienadas

/-- Source: DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). The act was done by the end of
the six months from the entry into force, before it included. -/
def ateSeisMeses (entrada : Date) (ato : Option Date) : Bool :=
  ato.any fun d => decide (d ≤ passaFim (addMonths entrada 6))

/-- Source: Lei 50/2012 [corpo] art. 68 n.º 2 (vigor 1900-01-01). Within six months of entry into
force those companies are dissolved or the holdings sold in full. -/
def art68DissolvidaOuAlienada (entrada : Date) (dissolucao alienacao : Option Date) : Bool :=
  ateSeisMeses entrada dissolucao || ateSeisMeses entrada alienacao

/-- The six months from the entry into force end on Friday, 1 March 2013. A sale of 31 August 2012,
before the law was in force, fulfils the duty. -/
example : [⟨2012, 8, 31⟩, ⟨2013, 3, 1⟩, ⟨2013, 3, 2⟩].map (fun d =>
    art68DissolvidaOuAlienada entradaEmVigor none (some d)) = [true, true, false] := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Within the same six months the
empresas locais sell in full their holdings in other companies and leave associations, foundations
and cooperatives. -/
def art68Desinvestimento (entrada : Date) (temParticipacoes participaEmAssociacoes : Bool)
    (alienacaoSociedades saidaAssociacoes : Option Date) : Bool :=
  (!temParticipacoes || ateSeisMeses entrada alienacaoSociedades) &&
    (!participaEmAssociacoes || ateSeisMeses entrada saidaAssociacoes)

/-- With no holding to sell, leaving the associations is enough; with one, it is not. -/
example : art68Desinvestimento entradaEmVigor false true none (some ⟨2013, 3, 1⟩) = true ∧
    art68Desinvestimento entradaEmVigor true true none (some ⟨2013, 3, 1⟩) = false ∧
    art68Desinvestimento entradaEmVigor false false none none = true := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 68 n.º 4 (vigor 1900-01-01). Acquisition by the public entity of a holding in the empresa local: may be for value or free, gives no third-party pre-emption right, and leaves the company's contracts and licences unaffected. -/
def art68AquisicaoDaLugarAPreferencia : Bool := false

/-! ## Artigo 70 -/

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 1 (vigor 1900-01-01). Pre-existing entities and
companies adapt their statutes within six months of entry into force. -/
def art70EstatutosAdequados (entrada adequacao : Date) : Bool :=
  ateSeisMeses entrada (some adequacao)

/-- Statutes adapted on the eve of the entry into force are adapted. -/
example : art70EstatutosAdequados entradaEmVigor ⟨2012, 8, 31⟩ = true := by decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 2 (vigor 1900-01-01). On the day `hoje` the participant
must dissolve or sell in full: the period is over and the statutes were not adapted within it
(`adequacao` is the date they were, if ever). -/
def art70DeveDissolverOuAlienar (entrada hoje : Date) (adequacao : Option Date) : Bool :=
  emFalta (passaFim (addMonths entrada 6)) hoje adequacao

/-- Statutes adapted on 1 June 2013, after the end on 1 March: the duty remains. -/
example : art70DeveDissolverOuAlienar entradaEmVigor ⟨2013, 6, 2⟩ (some ⟨2013, 6, 1⟩) = true ∧
    art70DeveDissolverOuAlienar entradaEmVigor ⟨2013, 6, 2⟩ (some ⟨2013, 3, 1⟩) = false := by
  decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 3 (vigor 1900-01-01). Within six months of entry into force the participant must decide to dissolve or sell in full when the entity is in a situation of art. 62 n.º 1 or art. 66 (art. 66 is an input). -/
def art70DeveDeterminarN3 (situacaoArt62n1 situacaoArt66 : Bool) : Bool := situacaoArt62n1 || situacaoArt66

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 4 (vigor 1900-01-01). The check of art. 25 n.º 4 and
art. 62 n.º 1 a) to d) covers the three immediately previous years: here, a yearly exercício closed
by the entry into force and among the last three so closed. -/
def art70ExercicioAbrangido (inicioExercicio entrada : Date) : Bool :=
  decide (addMonths inicioExercicio 12 ≤ entrada) &&
    decide (entrada < addMonths inicioExercicio 48)

/-- Of the calendar years 2008 to 2012, those of 2009, 2010 and 2011 are covered. -/
example : [2008, 2009, 2010, 2011, 2012].map (fun ano =>
    art70ExercicioAbrangido ⟨ano, 1, 1⟩ entradaEmVigor) = [false, true, true, true, false] := by
  decide

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 6 (vigor 1900-01-01). Municipalities adapt their
municipalized services to chapter II within six months of entry into force. -/
def art70ServicosAdaptados (entrada adaptacao : Date) : Bool :=
  ateSeisMeses entrada (some adaptacao)

/-- The same for the municipalized services. -/
example : art70ServicosAdaptados entradaEmVigor ⟨2012, 8, 31⟩ = true := by decide +kernel

/-- Source: Lei 50/2012 [corpo] art. 70 n.º 7 (vigor 1900-01-01). The workers of art. 62 n.º 8 do not count towards the hiring limits of the State Budget law. -/
def art70ContaParaLimitesContratacao : Bool := false

theorem art70_dever_so_apos_prazo (entrada hoje : Date) (adequacao : Option Date)
    (h : art70DeveDissolverOuAlienar entrada hoje adequacao = true) :
    passaFim (addMonths entrada 6) < hoje := by
  simp only [art70DeveDissolverOuAlienar, emFalta, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- Adapting the statutes after the period does not undo the duty to dissolve or sell. -/
theorem art70_adequacao_tardia_mantem_dever (entrada hoje adequacao : Date)
    (hPrazo : passaFim (addMonths entrada 6) < hoje)
    (hTarde : passaFim (addMonths entrada 6) < adequacao) :
    art70DeveDissolverOuAlienar entrada hoje (some adequacao) = true := by
  have h : ¬ adequacao ≤ passaFim (addMonths entrada 6) := Nat.not_le.mpr hTarde
  simp [art70DeveDissolverOuAlienar, emFalta, hPrazo, h]

end Law.Acts.Lei_50_2012.P001
