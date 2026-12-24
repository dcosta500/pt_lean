import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei de Organização e Processo do Tribunal de Contas (Lei 98/1997): organisation, programmes, prior scrutiny, accounts, fines

## Articles formalized
15 n.º 5 (change of section), 17 (Vice-President), 18 (recruitment of judges: validity, preference, transitory service),
19 (eligibility and allocation of vacancies among recruitment areas), 23 (judges outside the establishment), 30 (support
services: pay rules and allowance), 37 to 40 (triennial and annual programmes), 43 (annual report), 45 to 48 (prior
scrutiny: effects before the visa, incidence, exclusions, dispensation), 51 and 52 (entities that render accounts, deadlines),
65 and 66 (fines), 70 (limitation), 72 and 73 (sessions, quorum), 81 (sending of the files).
Article 76 (permanent committee) is triaged as organisational.

## Modelling choices and readings
* Money is in cents. The unit of account (UC) is a parameter `uc` (cents). Fine frames are computed in half-UC (`Nat`)
  because halving 25 UC gives 12,5 UC; conversion to cents is `h * uc / 2` (floor, the text says nothing on rounding).
* Dates are `Law.Date` or day numbers (`Dia`), on `calendario`. The trigger day is not counted.
  - Arts. 37 to 40, 43, 47 and 52: the fixed dates and the periods in days follow the Código Civil,
    art. 279 (`passaFim`, `ccEnd`). An end on a Sunday or holiday passes to the next working day.
    The other reading for arts. 47 n.º 2 and 52 n.º 5: the act is made «em juízo», al. e) treats the
    judicial holidays as holidays, and an end in them passes to the first working day after them.
  - Art. 81 n.os 2 and 3: the Código de Processo Civil, art. 138 (`cpcEnd`), with suspension in the
    judicial holidays. Art. 80 says that «O processo no Tribunal de Contas rege-se pelo disposto na
    presente lei, pelo Regulamento do Tribunal e, supletivamente, pelo Código de Processo Civil»,
    and art. 81 is in that chapter. The other reading (`prazoRemessaProcessoSeguidos`): consecutive
    days, by the Código Civil, because it is the service that sends the file, which is not yet in
    the Court.
  - Durations and limitation periods (arts. 17, 18, 51 n.º 5 and 70) are not periods for an act and
    do not pass. The other reading for the five years of art. 51 n.º 5: an end on a Sunday or
    holiday passes to the next working day (al. e)).
* Art. 15 n.º 5: "três anos" is 36 completed months in the section.
* Art. 17 n.º 3: a majority is strictly more than half of the valid votes. N.º 4 gives no majority requirement for the
  second ballot; it is encoded as: more votes wins, tie goes to the more senior. The text does not say what happens with a
  tie for second place in the first ballot (left out).
* Art. 19: the DB text has two alíneas "b)"; the second one (masters or graduates with 10 years of
  public administration) is clearly alínea c) (alínea d) refers to "a alínea anterior" and the order
  of n.º 3 follows n.º 1). It is called `alineaC`. "idade superior a 35 anos" is 35 completed years
  plus one more (age in completed years > 35). The other reading: from the day after the 35th
  birthday. In `alineaC` the "3 daqueles anos" in leading or teaching functions are the sum of the
  two kinds. "classificação de Muito bom" is read as at least Muito bom; "superior a Bom" in a) is
  strictly above Bom. Facts such as "área adequada", "reconhecido mérito" are `Bool`. Art. 19 n.º 3:
  slots are filled round by round over the areas in the order a) to e); an area with no candidates
  left is skipped (the text does not say, this is the natural reading of "e assim sucessivamente").
* Art. 23: the limit of 25 % is `4 * extra ≤ places` (exact). Art. 23 n.º 1 creates one extra place per commissioned
  judge automatically, so the cap of n.º 4 can be exceeded by commissions alone (`alemQuadro_conflito`); the text does not
  say which prevails, so it is not a finding, but it means that n.º 4 can only work as a bar on the appointment.
* Art. 38: the text says the annual programme is approved "até 15 de Dezembro de cada ano" and concerns what happens "nesse
  ano"; the year it concerns is not stated. Only the deadline is encoded, in the year of approval. By `prazos_em_ordem` the
  three programme deadlines in the year before a triennium are in sequence.
* Art. 40 a): "cada ciclo de quatro anos" can be fixed blocks of four years or any four consecutive years (rolling). The two
  differ (`ciclos_diferem`: a control in the first year of one block and the last of the next leaves seven years without
  one). The thresholds of art. 40 d) and 51 n.º 3 ("receita ou despesa") are read as: dispensed only when both are below
  the limit.
* Art. 45 n.º 2: «Nos casos previstos no número anterior» are those that may take effect before the
  visa. The contracts of n.º 4 have no effect until the visa, and a refusal leaves them without any
  (`eficazNoDia`).
* Art. 45 n.º 4: the value is not said to include or exclude VAT, while art. 48 excludes it; `iva_leituras_diferem`. Here the
  value is the one given as input. N.º 3: what can be paid after the refusal is the executed value capped by the programme.
* Art. 46 n.º 1 b): "que impliquem despesa nos termos do artigo 48.º" is read as: not dispensed by art. 48. N.º 1 e) with
  n.º 3: the exceeding value is initial value + earlier modifications + this one; the narrower reading (this modification
  alone) is `modificacaoIsolada`, which implies the first (`isolada_implica_acumulada`).
* Art. 48: the dispensation applies if the contract is below 750 000 € without VAT and, when related
  contracts exist, their global value is below 950 000 € (the text says "o limite é 950 000", read
  as "inferior a" like n.º 1). The other reading: for related contracts only the second limit
  counts, and one of 800 000 € in a group of 900 000 € is dispensed too.
* Art. 51 n.º 5: the five years are counted from the end of the economic year of the account (the
  text gives no start), and end on 31 December of the fifth year after it.
* Art. 65: dolo and negligence are exclusive; special attenuation (n.º 7) halves the limits already adjusted by n.º 4 or 5.
  Payment before the requerimento (n.º 3) brings the fine to the minimum of the applicable frame.
* Art. 70: an interruption by citação restarts the whole period (the text says only "interrompe"), but never beyond the
  absolute limit of n.º 6, which is not extended by suspensions. The suspension of n.º 3 is the time until the hearing,
  capped at two years from its start; that of n.º 4 is an input.
* Art. 73 n.º 3: "só pode funcionar com dois juízes" is read as exactly two.
* Art. 81 n.º 3: "prorrogar os prazos até 45 dias" is read as an extension of the period to 45 days in total; the reading
  "up to 45 more days" is `prazoProrrogadoSomando` (`leituras81_diferem`).

## Findings
None. See the remarks in the readings above.

## Left out
Art. 15 n.ºs 1 to 4 and 6, art. 17 n.ºs 1 and 5, art. 18 n.ºs 1, 3 and 4 (composition of the jury, special competitions,
priority of magistrates), art. 23 n.ºs 2 and 3, art. 30 n.ºs 1 to 4 and n.º 2 a) to d), g) to n), art. 37 n.ºs 2 and 3,
art. 38 n.ºs 3 and 4 (repealed), art. 39 n.ºs 2 and 3, art. 40 b), c), e), f), art. 46 n.ºs 4 and 6, art. 51 n.ºs 1 and 2
(lists of entities), art. 52 n.ºs 1, 3 and 6, art. 65 n.º 1 and 6, art. 66 n.º 1 (lists of infractions), art. 72 n.ºs 3 and 4,
art. 81 n.ºs 1 and 4.
-/

namespace Law.Acts.Lei_98_1997.P001

open Law.Prazos (addMonths calendario ccEnd ccOpen cpcEnd passaFim roll)

/-- A day number, as given by `Date.toDays`. -/
abbrev Dia := Nat

/-- A day, or the next working day if it is a Sunday or a holiday.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def passaDia (d : Dia) : Dia := roll (ccOpen calendario) d

/-! ## Artigo 15 -/

/-- Source: Lei 98/1997 [corpo] art. 15 n.º 5 (vigor 2015-04-01). A judge may change section only after three years in the
same one (36 months), unless there are "razões ponderosas de natureza pessoal ou funcional" (a `Bool` input). -/
def podeMudarDeSecao (mesesNaSecao : Nat) (razoesPonderosas : Bool) : Bool :=
  razoesPonderosas || decide (36 ≤ mesesNaSecao)

/-! ## Artigo 17 -/

/-- Source: Lei 98/1997 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The term of the Vice-President is three years from the
election (re-election is allowed, so nothing limits the number of terms). -/
def fimMandatoVicePresidente (eleicao : Date) : Date := addMonths eleicao 36

/-- Source: Lei 98/1997 [corpo] art. 17 n.º 3 (vigor 1900-01-01). First ballot: elected is the judge with more than half of
the validly cast votes. -/
def eleitoNaPrimeiraVolta (votos validos : Nat) : Bool := decide (2 * votos > validos)

/-- Source: Lei 98/1997 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Second ballot between the two most voted: the one with
more votes is elected; on a tie the more senior (`aMaisAntigo`). Result is `true` when candidate A is elected. -/
def eleitoAnaSegundaVolta (votosA votosB : Nat) (aMaisAntigo : Bool) : Bool :=
  decide (votosA > votosB) || (decide (votosA = votosB) && aMaisAntigo)

/-- At most one candidate can have the absolute majority in the first ballot. -/
theorem no_maximo_um_eleito (a b validos : Nat) (h : a + b ≤ validos) :
    ¬ (eleitoNaPrimeiraVolta a validos = true ∧ eleitoNaPrimeiraVolta b validos = true) := by
  simp only [eleitoNaPrimeiraVolta, decide_eq_true_eq]
  omega

/-- The second ballot always elects exactly one of the two candidates when seniority is a strict order. -/
theorem segunda_volta_elege_um (a b : Nat) :
    eleitoAnaSegundaVolta a b true ≠ eleitoAnaSegundaVolta b a false := by
  simp only [eleitoAnaSegundaVolta]
  by_cases h1 : a > b <;> by_cases h2 : a = b <;> simp_all <;> omega

/-! ## Artigo 18 -/

/-- Source: Lei 98/1997 [corpo] art. 18 n.º 2 (vigor 2001-01-09). Last day of validity of a competition: one year from the
publication of the ranking list (the corresponding day of the next year, Código Civil art. 279.º c)). -/
def concursoValidoAte (publicacaoLista : Date) : Date := addMonths publicacaoLista 12

/-- Source: Lei 98/1997 [corpo] art. 18 n.º 2 (vigor 2001-01-09). The competition is valid on `dia`. -/
def concursoValido (publicacaoLista dia : Date) : Bool := decide (dia ≤ concursoValidoAte publicacaoLista)

/-- Source: Lei 98/1997 [corpo] art. 18 n.º 5 (vigor 2001-01-09). A judge in a regional section has preference for the first
vacancy in the head office after two years of functions (24 months). -/
def temPreferenciaNaSede (mesesNaSeccaoRegional : Nat) : Bool := decide (24 ≤ mesesNaSeccaoRegional)

/-- Source: Lei 98/1997 [corpo] art. 18 n.º 6 (vigor 2001-01-09). A judge of the head office may be sent to the regional
section only by decision of the plenário geral, in urgent need, with the judge's consent, and for at most six months. -/
def destacamentoRegionalValido (deliberacaoPlenario urgente anuencia : Bool) (inicio fim : Date) : Bool :=
  deliberacaoPlenario && urgente && anuencia && decide (fim ≤ addMonths inicio 6)

/-! ## Artigo 19 -/

/-- Classification of a magistrate or civil servant, only the points the text mentions. -/
inductive Classificacao
  | inferiorABom | bom | muitoBom | superiorAMuitoBom
  deriving DecidableEq

def Classificacao.rank : Classificacao → Nat
  | .inferiorABom => 0 | .bom => 1 | .muitoBom => 2 | .superiorAMuitoBom => 3

/-- Facts about a candidate to the curricular competition. -/
structure Candidato where
  /-- Age in completed years. -/
  idade : Nat
  /-- General requirements for the appointment of State officials. -/
  requisitosGerais : Bool
  -- alínea a)
  magistradoEmTribunalSuperior : Bool
  anosMagistratura : Nat
  classificacaoMagistrado : Classificacao
  juizTCMacau : Bool
  -- alínea b)
  doutorEmAreaAdequada : Bool
  -- alínea c)
  grauCEmAreaAdequada : Bool
  anosAdministracaoPublica : Nat
  classificacaoAP : Classificacao
  anosDirigenteDirectorGeral : Nat
  anosDocenciaSuperiorAfim : Nat
  -- alínea d)
  licenciadoDEmAreaC : Bool
  anosSubdirectorOuAuditorCoordenadorTC : Nat
  -- alínea e)
  grauEEmAreaAdequada : Bool
  reconhecidoMerito : Bool
  anosDireccaoEmpresas : Nat
  anosAdministracaoOuFiscalizacao : Nat

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 a) (vigor 1900-01-01). Magistrates in higher courts with at least 10 years in
the magistracy and a classification above Bom, or judges of the Tribunal de Contas of Macau. -/
def alineaA (c : Candidato) : Bool :=
  (c.magistradoEmTribunalSuperior && decide (10 ≤ c.anosMagistratura)
    && decide (Classificacao.bom.rank < c.classificacaoMagistrado.rank)) || c.juizTCMacau

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 b) (vigor 1900-01-01). Doctors in an adequate area. -/
def alineaB (c : Candidato) : Bool := c.doutorEmAreaAdequada

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 (second b), here c)) (vigor 1900-01-01). Masters or graduates with 10 years of
public administration, classification Muito bom, 3 of those years in leading functions or teaching. -/
def alineaC (c : Candidato) : Bool :=
  c.grauCEmAreaAdequada && decide (10 ≤ c.anosAdministracaoPublica)
    && decide (Classificacao.muitoBom.rank ≤ c.classificacaoAP.rank)
    && decide (3 ≤ c.anosDirigenteDirectorGeral + c.anosDocenciaSuperiorAfim)

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 d) (vigor 1900-01-01). Graduates in the areas of alínea c) with at least 5 years
as subdirector-geral or auditor-coordenador in the Tribunal de Contas. -/
def alineaD (c : Candidato) : Bool :=
  c.licenciadoDEmAreaC && decide (5 ≤ c.anosSubdirectorOuAuditorCoordenadorTC)

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 e) (vigor 1900-01-01). Masters or graduates of recognised merit with 10 years in
company management and 3 on boards. -/
def alineaE (c : Candidato) : Bool :=
  c.grauEEmAreaAdequada && c.reconhecidoMerito && decide (10 ≤ c.anosDireccaoEmpresas)
    && decide (3 ≤ c.anosAdministracaoOuFiscalizacao)

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Admission to the curricular competition: older than 35, the
general requirements, and at least one of the five profiles. -/
def podeApresentarSe (c : Candidato) : Bool :=
  decide (35 < c.idade) && c.requisitosGerais
    && (alineaA c || alineaB c || alineaC c || alineaD c || alineaE c)

/-- Source: Lei 98/1997 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Order of the appointments: with `cnt[i]` ranked candidates in
area `i` (0 = a) to 4 = e)), vacancies are given round by round, one per area in the order a) to e), skipping areas without
candidates left. Each pair is (round, area), i.e. the `round`-th ranked candidate of the area. -/
def ordemNomeacao (cnt : List Nat) : List (Nat × Nat) :=
  (List.range (cnt.foldl max 0)).flatMap fun r =>
    (List.range 5).filterMap fun i => if r < cnt.getD i 0 then some (r, i) else none

example : ordemNomeacao [3, 0, 2, 1, 0] = [(0, 0), (0, 2), (0, 3), (1, 0), (1, 2), (2, 0)] := by decide

/-- The first vacancies, with candidates in every area, go one to each area in the order a) to e). -/
example : (ordemNomeacao [2, 2, 2, 2, 2]).take 6 = [(0, 0), (0, 1), (0, 2), (0, 3), (0, 4), (1, 0)] := by decide

/-! ## Artigo 23 -/

/-- Source: Lei 98/1997 [corpo] art. 23 n.º 1 (vigor 2001-01-09). Each judge appointed in commission to another post creates
automatically one place outside the establishment. -/
def lugaresAlemQuadroCriados (juizesEmComissao : Nat) : Nat := juizesEmComissao

/-- Source: Lei 98/1997 [corpo] art. 23 n.º 4 (vigor 2001-01-09). The places outside the establishment may not exceed 25 %
of the places of the establishment. -/
def alemQuadroDentroDoLimite (alemQuadro lugaresQuadro : Nat) : Bool := decide (4 * alemQuadro ≤ lugaresQuadro)

/-- With 8 places in the establishment and 3 judges in commission, n.º 1 creates 3 places outside it, n.º 4 allows 2. -/
theorem alemQuadro_conflito :
    alemQuadroDentroDoLimite (lugaresAlemQuadroCriados 3) 8 = false := by decide

/-! ## Artigo 30 -/

/-- Source: Lei 98/1997 [corpo] art. 30 n.º 2 e) (vigor 1900-01-01). The pay of auditors and consultants is equal to that of
a juiz de direito. -/
def remuneracaoAuditorConsultorValida (rem remJuizDeDireito : Law.Cents) : Bool := rem == remJuizDeDireito

/-- Source: Lei 98/1997 [corpo] art. 30 n.º 2 f) (vigor 1900-01-01). The pay of the técnico verificador is not below that of
the control and inspection services of the Administration (`minimoInspeccao`). -/
def remuneracaoTecnicoVerificadorValida (rem minimoInspeccao : Law.Cents) : Bool := decide (minimoInspeccao ≤ rem)

/-- Source: Lei 98/1997 [corpo] art. 30 n.º 5 (vigor 1900-01-01). Until the decree-law of n.º 2 enters into force, the
President may give the staff of the Direcção-Geral a monthly availability allowance of up to 20 % of the gross pay. -/
def suplementoDisponibilidadeValido (decretoLeiEmVigor : Bool) (vencimentoIliquido suplemento : Law.Cents) : Bool :=
  !decretoLeiEmVigor && decide (0 ≤ suplemento) && decide (100 * suplemento ≤ 20 * vencimentoIliquido)

/-! ## Artigos 37 a 40, 43: programmes and report -/

/-- Source: Lei 98/1997 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Last day to approve the triennial programme: 30 October of
the year before the first year of the triennium. -/
def prazoProgramaTrienal (anoInicioTrienio : Nat) : Date :=
  passaFim ⟨anoInicioTrienio - 1, 10, 30⟩

/-- The programme for 2023 to 2025: 30 October 2022 was a Sunday. -/
example : prazoProgramaTrienal 2023 = ⟨2022, 10, 31⟩ := by decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The programme was approved in time. -/
def programaTrienalEmTempo (anoInicioTrienio : Nat) (aprovacao : Date) : Bool :=
  decide (aprovacao ≤ prazoProgramaTrienal anoInicioTrienio)

/-- Source: Lei 98/1997 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Last day for the first section to approve its annual
programme: 15 December of the year of approval. -/
def prazoProgramaAnual (anoAprovacao : Nat) : Date := passaFim ⟨anoAprovacao, 12, 15⟩

/-- Source: Lei 98/1997 [corpo] art. 38 n.º 2 (vigor 1900-01-01). The dispensation from prior scrutiny can be revoked at
any time if an audit finds the internal control system unreliable. -/
def dispensaRevogavel (faltaDeFiabilidadeConstatada : Bool) : Bool := faltaDeFiabilidadeConstatada

/-- Source: Lei 98/1997 [corpo] art. 38 n.º 1 a) (vigor 1900-01-01). A body is dispensed in the year if it is on the list
of the annual programme and the dispensation was not revoked. -/
def dispensadoDeFiscalizacaoPreviaNoAno (naRelacao revogada : Bool) : Bool := naRelacao && !revogada

/-- Source: Lei 98/1997 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Last day for the second section to decide the areas of
responsibility: 15 November of the year in which the triennial programme was approved. -/
def prazoAreasResponsabilidade (anoAprovacaoTrienal : Nat) : Date :=
  passaFim ⟨anoAprovacaoTrienal, 11, 15⟩

inductive Atribuicao
  | consenso | sorteio
  deriving DecidableEq

/-- Source: Lei 98/1997 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Areas of responsibility go to each judge by lot when there is
no consensus. -/
def atribuicaoAreas (haConsenso : Bool) : Atribuicao := if haConsenso then .consenso else .sorteio

/-- Source: Lei 98/1997 [corpo] art. 40 (vigor 1900-01-01). Last day for the second section to approve its annual
programme: 15 December of the year of approval. -/
def prazoProgramaAnual2aSeccao (anoAprovacao : Nat) : Date := passaFim ⟨anoAprovacao, 12, 15⟩

/-- The three deadlines in the year before a triennium follow each other, from 1998 to 2047:
triennial programme (30 October), areas of responsibility (15 November), annual programmes (15
December). -/
theorem prazos_em_ordem :
    ∀ k < 50, prazoProgramaTrienal (1998 + k + 1) < prazoAreasResponsabilidade (1998 + k) ∧
      prazoAreasResponsabilidade (1998 + k) < prazoProgramaAnual (1998 + k) ∧
      prazoProgramaAnual (1998 + k) = prazoProgramaAnual2aSeccao (1998 + k) := by
  decide +kernel

/-- Is there a control of the entity in the four years starting at `s`? -/
def controladaNoCiclo (anosControlo : List Nat) (s : Nat) : Bool :=
  anosControlo.any fun y => decide (s ≤ y ∧ y < s + 4)

/-- Source: Lei 98/1997 [corpo] art. 40 a) (vigor 1900-01-01). Reading A of "pelo menos uma vez em cada ciclo de quatro
anos": every block of four years (`inicio`, `inicio + 4`, ...) up to `blocos` blocks has a control. -/
def cicloFixoCumprido (anosControlo : List Nat) (inicio blocos : Nat) : Bool :=
  (List.range blocos).all fun k => controladaNoCiclo anosControlo (inicio + 4 * k)

/-- Source: Lei 98/1997 [corpo] art. 40 a) (vigor 1900-01-01). Reading B: every window of four consecutive years starting
between `inicio` and `fim` has a control. -/
def cicloMovelCumprido (anosControlo : List Nat) (inicio fim : Nat) : Bool :=
  (List.range (fim + 1 - inicio)).all fun k => controladaNoCiclo anosControlo (inicio + k)

/-- Rolling cycles are stricter than fixed blocks. -/
theorem movel_implica_fixo (anos : List Nat) (inicio blocos : Nat)
    (h : cicloMovelCumprido anos inicio (inicio + 4 * blocos) = true) :
    cicloFixoCumprido anos inicio blocos = true := by
  simp only [cicloMovelCumprido, cicloFixoCumprido, List.all_eq_true, List.mem_range] at *
  intro k hk
  have := h (4 * k) (by omega)
  exact this

/-- A control in year 0 and in year 7 satisfies the fixed blocks of years 0..3 and 4..7 but not the rolling reading
(the window 1..4 has none): seven years without control. -/
theorem ciclos_diferem :
    cicloFixoCumprido [0, 7] 0 2 = true ∧ cicloMovelCumprido [0, 7] 0 4 = false := by decide

/-- Source: Lei 98/1997 [corpo] art. 40 d) (vigor 1900-01-01). An entity is dispensed from sending its accounts when both its
revenue and its expenditure are below the limits set in the annual programme. -/
def dispensadaPorValor (receita despesa limiteReceita limiteDespesa : Law.Cents) : Bool :=
  decide (receita < limiteReceita) && decide (despesa < limiteDespesa)

/-- Source: Lei 98/1997 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Last day to publish and present the annual report on the
activity of `ano`: 31 May of the following year. -/
def prazoRelatorioAnual (ano : Nat) : Date := passaFim ⟨ano + 1, 5, 31⟩

/-- Source: Lei 98/1997 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Last day for the judges of the regional sections to send
their report to the President: 30 April of the following year. -/
def prazoRelatorioRegional (ano : Nat) : Date := passaFim ⟨ano + 1, 4, 30⟩

/-- The regional report is due before the report of the Court, for the years 1998 to 2047. -/
theorem relatorio_regional_antes :
    ∀ k < 50, prazoRelatorioRegional (1998 + k) < prazoRelatorioAnual (1998 + k) := by
  decide +kernel

/-! ## Artigos 45 a 48: prior scrutiny -/

/-- Source: Lei 98/1997 [corpo] art. 48 n.º 1 (vigor 2020-07-25). Limit of the dispensation: 750 000 euros, without VAT
(in cents). -/
def limiteDispensa : Law.Cents := 75000000

/-- Source: Lei 98/1997 [corpo] art. 48 n.º 2 (vigor 2020-07-25). Limit of the global value of related contracts: 950 000
euros (in cents). -/
def limiteGlobal : Law.Cents := 95000000

/-- Source: Lei 98/1997 [corpo] art. 48 n.ºs 1 and 2 (vigor 2020-07-25). A contract of art. 46 n.º 1 b) or c) is dispensed
from prior scrutiny if its value without VAT is below 750 000 € and, when it is or seems related to other acts or
contracts, their global value is below 950 000 €. -/
def dispensadoArt48 (valorSemIVA : Law.Cents) (valorGlobalRelacionados : Option Law.Cents) : Bool :=
  decide (valorSemIVA < limiteDispensa) &&
    (match valorGlobalRelacionados with
     | none => true
     | some g => decide (g < limiteGlobal))

/-- Two related contracts of 700 000 € each are not dispensed, because together they reach 950 000
€. A single one of 749 999,99 € is. -/
theorem fraccionamento :
    dispensadoArt48 70000000 (some 140000000) = false ∧ dispensadoArt48 74999999 none = true := by decide

/-- Between the two limits the split does change the result: two related contracts of 450 000 € are
dispensed, and a single one of 900 000 € is not. -/
example : dispensadoArt48 45000000 (some 90000000) = true ∧
    dispensadoArt48 90000000 none = false := by decide

/-- A dispensed contract, whose value is part of the global value, is below 950 000 €. -/
theorem dispensa_abaixo_950 (v g : Law.Cents) (hvg : v ≤ g) (h : dispensadoArt48 v (some g) = true) : v < limiteGlobal := by
  simp only [dispensadoArt48, Bool.and_eq_true, decide_eq_true_eq] at h
  exact Int.lt_of_le_of_lt hvg h.2

/-- Source: Lei 98/1997 [corpo] art. 46 n.º 1 b) (vigor 2011-12-17). Contracts for public works, supply of goods and
services and other patrimonial acquisitions that imply expenditure under art. 48 (not dispensed), when the law requires them
to be in writing, are subject to prior scrutiny. -/
def sujeitoAlineaB (reduzidoAEscritoPorLei dispensado : Bool) : Bool := reduzidoAEscritoPorLei && !dispensado

/-- Source: Lei 98/1997 [corpo] art. 46 n.º 1 c) (vigor 2011-12-17). Drafts of contracts of value at least equal to the
limit fixed in the budget laws (`limiteOrcamento`), whose charges, or part of them, are payable on signing. -/
def sujeitoAlineaC (valorMinuta limiteOrcamento : Law.Cents) (encargosNaCelebracao : Bool) : Bool :=
  decide (limiteOrcamento ≤ valorMinuta) && encargosNaCelebracao

/-- Source: Lei 98/1997 [corpo] art. 46 n.º 1 d) (vigor 2011-12-17). Objective modifications to contracts already visaed that
increase the financial charges or responsibilities (any increase). -/
def sujeitoAlineaD (agravamento : Law.Cents) : Bool := decide (0 < agravamento)

/-- Source: Lei 98/1997 [corpo] art. 46 n.º 1 e) and n.º 3 (vigor 2011-12-17). Objective modifications to contracts not
visaed that increase the charges by more than the value of art. 48: the value is the sum of the initial value, the earlier
modifications and this one. -/
def sujeitoAlineaE (valorInicial modificacoesAnteriores agravamento : Law.Cents) : Bool :=
  decide (0 < agravamento) && decide (limiteDispensa < valorInicial + modificacoesAnteriores + agravamento)

/-- The narrower reading of alínea e): the increase alone exceeds the art. 48 value. -/
def modificacaoIsolada (agravamento : Law.Cents) : Bool := decide (limiteDispensa < agravamento)

theorem isolada_implica_acumulada (ini ant ag : Law.Cents) (h1 : 0 ≤ ini) (h2 : 0 ≤ ant)
    (h : modificacaoIsolada ag = true) : sujeitoAlineaE ini ant ag = true := by
  simp only [modificacaoIsolada, sujeitoAlineaE, limiteDispensa, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  have h' : (75000000 : Int) < ag := h
  have h1' : (0 : Int) ≤ ini := h1
  have h2' : (0 : Int) ≤ ant := h2
  show (0 : Int) < ag ∧ (75000000 : Int) < ini + ant + ag
  constructor <;> omega

/-- A series of small modifications eventually triggers alínea e) although none does alone. -/
theorem modificacoes_acumuladas :
    modificacaoIsolada 10000000 = false ∧ sujeitoAlineaE 70000000 0 10000000 = true := by decide

/-- Source: Lei 98/1997 [corpo] art. 47 n.º 1 a) (vigor 2023-10-07). Excluded from prior scrutiny: acts and contracts of the
entities of art. 2 n.º 2 a) to c), not within the final part of art. 5 n.º 1 c), of value below 5 000 000 € (in cents), and
acts of the Government that create no budgetary or treasury charge and concern only the tutelage and management of those
entities. -/
def excluidoAlineaA (entidadeArt2n2abc parteFinalArt5c : Bool) (valor : Law.Cents) (actoGovernoSemEncargos : Bool) : Bool :=
  (entidadeArt2n2abc && !parteFinalArt5c && decide (valor < 500000000)) || actoGovernoSemEncargos

/-- The other exclusions of art. 47 n.º 1 b) to j) as facts about the act. -/
structure Exclusoes47 where
  tituloDefinitivoDeMinutaVisada : Bool
  arrendamentoEServicosCorrentes : Bool
  trabalhosAMaisOuErrosEmObraVisada : Bool
  recuperacaoDeCreditosDoEstado : Bool
  servicosSaudeSocialEducacaoISFL : Bool
  habitacaoAcessivelOuEstudantil : Bool
  delegacaoEntreAutarquias : Bool
  contratoInteradministrativo : Bool
  previstoNaLei : Bool

/-- Source: Lei 98/1997 [corpo] art. 47 n.º 1 (vigor 2023-10-07). The act is excluded from prior scrutiny. -/
def excluidoDeFiscalizacaoPrevia (a : Bool) (e : Exclusoes47) : Bool :=
  a || e.tituloDefinitivoDeMinutaVisada || e.arrendamentoEServicosCorrentes || e.trabalhosAMaisOuErrosEmObraVisada
    || e.recuperacaoDeCreditosDoEstado || e.servicosSaudeSocialEducacaoISFL || e.habitacaoAcessivelOuEstudantil
    || e.delegacaoEntreAutarquias || e.contratoInteradministrativo || e.previstoNaLei

/-- Source: Lei 98/1997 [corpo] art. 47 n.º 2 (vigor 2023-10-07). Extra works and corrections of errors (alínea d) must be sent
to the Court within 60 days of the start of their execution. -/
def remessaAlineaDEmTempo (inicioExecucao remessa : Dia) : Bool :=
  decide (remessa ≤ ccEnd calendario inicioExecucao 60)

/-- Execution since 13 August 2025: the 60 days end on Sunday, 12 October, and pass to the 13th. -/
example : remessaAlineaDEmTempo (Date.toDays ⟨2025, 8, 13⟩) (Date.toDays ⟨2025, 10, 13⟩) = true ∧
    remessaAlineaDEmTempo (Date.toDays ⟨2025, 8, 13⟩) (Date.toDays ⟨2025, 10, 14⟩) = false := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 45 n.º 4 and n.º 5 (vigor 2011-12-17). May the act, contract or instrument produce effects
before the visa? Not if its value exceeds 950 000 €, except contracts by direct award for imperious urgency (n.º 5). Below
that value, n.º 1 allows effects (not payments). -/
def podeProduzirEfeitosAntesDoVisto (valor : Law.Cents) (ajusteDirectoUrgenciaImperiosa : Bool) : Bool :=
  decide (valor ≤ 95000000) || ajusteDirectoUrgenciaImperiosa

/-- 800 000 € without VAT is 984 000 € with 23 % VAT: whether the 950 000 € of art. 45 n.º 4 includes VAT (the text is silent,
while art. 48 excludes it) changes whether the contract may take effect before the visa. -/
theorem iva_leituras_diferem :
    podeProduzirEfeitosAntesDoVisto 80000000 false = true ∧ podeProduzirEfeitosAntesDoVisto 98400000 false = false := by
  decide

inductive EstadoVisto
  | pendente | concedido | recusado
  deriving DecidableEq

/-- Source: Lei 98/1997 [corpo] art. 45 n.º 1 and n.º 3 (vigor 2011-12-17). Amount that can be paid: nothing while the visa is
pending; everything executed once granted; after a refusal only what was executed between the contract and the notification,
up to the programme established in the contract for that period. -/
def montantePagavel (e : EstadoVisto) (executadoAteNotificacao programadoNoPeriodo : Law.Cents) : Law.Cents :=
  match e with
  | .pendente => 0
  | .concedido => executadoAteNotificacao
  | .recusado => min executadoAteNotificacao programadoNoPeriodo

/-- The decision on the visa, with its day. -/
inductive DecisaoVisto
  | pendente
  | concedido (dia : Dia)
  /-- The day is that of the notification to the service. -/
  | recusado (notificacao : Dia)

/-- Source: Lei 98/1997 [corpo] art. 45 n.os 1, 2, 4, 5 (vigor 2011-12-17). Is the act effective on
`dia`? What may take effect before the visa stays effective up to and including the day on which a
refusal is notified. The rest has no effect before the visa. -/
def eficazNoDia (valor : Law.Cents) (ajusteDirectoUrgenciaImperiosa : Bool) (visto : DecisaoVisto)
    (dia : Dia) : Bool :=
  let antes := podeProduzirEfeitosAntesDoVisto valor ajusteDirectoUrgenciaImperiosa
  match visto with
  | .pendente => antes
  | .concedido v => antes || decide (v ≤ dia)
  | .recusado n => antes && decide (dia ≤ n)

/-- A contract of 2 000 000 €, without urgency, has no effect while the visa is pending or after a
refusal. -/
theorem sem_efeitos_antes_do_visto (d n : Dia) :
    eficazNoDia 200000000 false .pendente d = false ∧
      eficazNoDia 200000000 false (.recusado n) d = false ∧
      eficazNoDia 200000000 true .pendente d = true := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [eficazNoDia, podeProduzirEfeitosAntesDoVisto]

/-! ## Artigos 51 e 52: accounts -/

/-- Source: Lei 98/1997 [corpo] art. 51 n.ºs 3 and 4 (vigor 2015-04-01). The entity does not have to send its accounts if it is
below the value limits fixed by the plenary or if the second section dispensed it for the year on the grounds of reliability
of its internal control or of the selection criteria. -/
def dispensadaDeRemeterContas (abaixoDoLimitePorValor dispensaDeliberada : Bool) : Bool :=
  abaixoDoLimitePorValor || dispensaDeliberada

/-- Source: Lei 98/1997 [corpo] art. 51 n.º 5 (vigor 2015-04-01). Accounts of `ano` that were
dispensed may still be verified on `dia`, and the entity audited, by decision of the second section,
during five years (counted here from the end of that economic year). -/
def podeVerificarContaDispensada (deliberacao : Bool) (ano : Nat) (dia : Date) : Bool :=
  deliberacao && decide (dia ≤ ⟨ano + 5, 12, 31⟩)

/-- Accounts of 2018: until 31 December 2023. -/
example : podeVerificarContaDispensada true 2018 ⟨2023, 12, 31⟩ = true ∧
    podeVerificarContaDispensada true 2018 ⟨2024, 6, 30⟩ = false := by decide

inductive CasoContas
  /-- Accounts of the economic year. -/
  | anual (ano : Nat)
  /-- Consolidated accounts of the economic year. -/
  | consolidada (ano : Nat)
  /-- Accounts due after the replacement (day number of the replacement) of the persons responsible. -/
  | substituicao (diaSubstituicao : Dia)

/-- Source: Lei 98/1997 [corpo] art. 52 n.º 4 and n.º 5 (vigor 2015-04-01). Last day to send the
accounts: 30 April of the next year (30 June for consolidated accounts); 45 days from the
replacement in the cases of n.ºs 2 and 3; or the next working day. -/
def prazoRemessaContas : CasoContas → Dia
  | .anual ano => passaDia (Date.toDays ⟨ano + 1, 4, 30⟩)
  | .consolidada ano => passaDia (Date.toDays ⟨ano + 1, 6, 30⟩)
  | .substituicao d => ccEnd calendario d 45

/-- The accounts of 2022 were due on Tuesday, 2 May 2023: 30 April was a Sunday and 1 May a holiday.
The consolidated ones of 2023 were due on 1 July 2024. -/
example : prazoRemessaContas (.anual 2022) = Date.toDays ⟨2023, 5, 2⟩ ∧
    prazoRemessaContas (.consolidada 2023) = Date.toDays ⟨2024, 7, 1⟩ := by decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 52 n.º 2 (vigor 2015-04-01). When in one economic year the responsible person, or all of
them in a collegiate administration, is replaced, accounts are rendered for each gerência: one more than the replacements. -/
def numeroDeContasNoAno (substituicoesTotais : Nat) : Nat := substituicoesTotais + 1

/-- Source: Lei 98/1997 [corpo] art. 52 n.º 7 (vigor 2015-04-01). The unjustified failure to send the accounts by the deadlines of
n.ºs 4 and 5 may lead to an audit (`remessa = none` means not yet sent). Until the deadline
ends there is no failure, whatever the day of a later sending. -/
def auditoriaPorFaltaDeContasPossivel (caso : CasoContas) (remessa : Option Dia) (hoje : Dia) (justificada : Bool) : Bool :=
  !justificada &&
    decide (prazoRemessaContas caso < hoje) &&
    (match remessa with
     | none => true
     | some r => decide (prazoRemessaContas caso < r))

/-- Accounts of 2022 sent on 2 May 2023 are in time. Those sent only on 1 June do not count as a
failure on 15 April. -/
example :
    auditoriaPorFaltaDeContasPossivel (.anual 2022) (some (Date.toDays ⟨2023, 5, 2⟩))
        (Date.toDays ⟨2023, 6, 1⟩) false = false ∧
      auditoriaPorFaltaDeContasPossivel (.anual 2022) (some (Date.toDays ⟨2023, 6, 1⟩))
        (Date.toDays ⟨2023, 4, 15⟩) false = false ∧
      auditoriaPorFaltaDeContasPossivel (.anual 2022) (some (Date.toDays ⟨2023, 6, 1⟩))
        (Date.toDays ⟨2023, 5, 3⟩) false = true := by decide +kernel

/-- Consolidated accounts are never due before the others. -/
theorem consolidada_depois_da_anual (ano : Nat) :
    prazoRemessaContas (.anual ano) ≤ prazoRemessaContas (.consolidada ano) := by
  apply Law.Prazos.roll_mono
  simp [Date.toDays]

/-! ## Artigos 65 e 66: fines -/

/-- Form of the fault. -/
inductive FormaCulpa
  | dolo | negligencia
  /-- No distinction made: the base frame of n.º 2. -/
  | semQualificacao
  deriving DecidableEq

/-- Source: Lei 98/1997 [corpo] art. 65 n.ºs 2, 4, 5 and 7 (vigor 2015-04-01). Fine frame (minimum, maximum) in half-UC: 25 to 180
UC; with dolo the minimum is a third of the maximum (60 UC); with negligence the maximum is halved (90 UC); with special
attenuation both limits are halved. -/
def quadroMulta65 (c : FormaCulpa) (atenuacaoEspecial : Bool) : Nat × Nat :=
  let base : Nat × Nat :=
    match c with
    | .dolo => (2 * 180 / 3, 2 * 180)
    | .negligencia => (2 * 25, 2 * 180 / 2)
    | .semQualificacao => (2 * 25, 2 * 180)
  if atenuacaoEspecial then (base.1 / 2, base.2 / 2) else base

/-- Half-UC to cents, floor. -/
def meiasUCemCentimos (uc : Law.Cents) (h : Nat) : Law.Cents := (h : Int) * uc / 2

/-- Source: Lei 98/1997 [corpo] art. 65 n.º 3 (vigor 2015-04-01). Fine to pay (in half-UC) when the person pays the minimum
before the requerimento of art. 89 enters: the minimum of the frame. -/
def pagamentoVoluntarioMulta65 (c : FormaCulpa) (atenuacaoEspecial : Bool) : Nat :=
  (quadroMulta65 c atenuacaoEspecial).1

/-- Source: Lei 98/1997 [corpo] art. 65 n.º 8 (vigor 2015-04-01). The Court may waive the fine when the guilt is slight and
either there is no reposição or it has been made. -/
def podeDispensarMulta65 (culpaDiminuta haReposicao reposicaoEfectuada : Bool) : Bool :=
  culpaDiminuta && (!haReposicao || reposicaoEfectuada)

/-- Source: Lei 98/1997 [corpo] art. 65 n.º 9 (vigor 2015-04-01). The first or second section may relieve the responsibility for
an infraction punishable only by a fine when: only negligence is shown; no earlier recommendation to correct; first time
the author was censured. -/
def podeRelevarResponsabilidade65 (primeiraOuSegundaSeccao soMulta soNegligencia semRecomendacaoPrevia primeiraCensura : Bool) : Bool :=
  primeiraOuSegundaSeccao && soMulta && soNegligencia && semRecomendacaoPrevia && primeiraCensura

/-- Source: Lei 98/1997 [corpo] art. 66 n.ºs 2 and 3 (vigor 2015-04-01). Fine frame (minimum, maximum) in half-UC for the other
infractions: 5 to 40 UC; with negligence the maximum is halved. -/
def quadroMulta66 (negligencia : Bool) : Nat × Nat :=
  (2 * 5, if negligencia then 2 * 40 / 2 else 2 * 40)

/-- Source: Lei 98/1997 [corpo] art. 66 n.º 3 (vigor 2015-04-01). Negligent infractions of art. 66 may be relieved under art. 65
n.º 9. -/
def podeRelevar66 (negligencia condicoesDoN9 : Bool) : Bool := negligencia && condicoesDoN9

/-- In every case of art. 65 the minimum does not exceed the maximum. -/
theorem quadro65_ordenado (c : FormaCulpa) (a : Bool) : (quadroMulta65 c a).1 ≤ (quadroMulta65 c a).2 := by
  cases c <;> cases a <;> decide

/-- The attenuated minimum is not below half of the ordinary one, and the attenuated maximum does
not go above the ordinary one. The attenuated minimum itself is half of the ordinary one: 30 UC for
60 with dolo, and 12,5 UC for 25 in the other cases. -/
theorem atenuacao_limites (c : FormaCulpa) :
    (quadroMulta65 c false).1 / 2 ≤ (quadroMulta65 c true).1 ∧ (quadroMulta65 c true).2 ≤ (quadroMulta65 c false).2 := by
  cases c <;> decide

/-- Dolo and negligence overlap: a dolosa fine of 60 UC (minimum) is within the negligent frame (25 to 90 UC) and a negligent
infraction can be fined up to 90 UC, above the dolo minimum. -/
theorem dolo_negligencia_sobrepoem :
    (quadroMulta65 .dolo false).1 ≤ (quadroMulta65 .negligencia false).2 := by decide

/-- A negligent infraction of art. 66 has a maximum (20 UC) below the minimum of art. 65 (25 UC). -/
theorem multa66_negligente_abaixo_do_minimo65 :
    (quadroMulta66 true).2 < (quadroMulta65 .semQualificacao false).1 := by decide

/-- Paying early never costs more than the lowest possible fine, and with dolo it is 60 UC, with negligence 25 UC. -/
theorem pagamento_voluntario :
    pagamentoVoluntarioMulta65 .dolo false = 120 ∧ pagamentoVoluntarioMulta65 .negligencia false = 50 := by decide

/-! ## Artigo 70: limitation -/

inductive Responsabilidade
  | reintegratoria | sancionatoria
  deriving DecidableEq

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 1 (vigor 2015-04-01). Limitation period in months: 10 years for reintegratory and 5
years for sanctioning financial liability. -/
def mesesPrescricao : Responsabilidade → Nat
  | .reintegratoria => 120
  | .sancionatoria => 60

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 2 (vigor 2015-04-01). Start: the date of the infraction or, if it cannot be
determined, the last day of the gerência. -/
def inicioPrescricao (dataInfraccao : Option Date) (ultimoDiaGerencia : Date) : Date :=
  dataInfraccao.getD ultimoDiaGerencia

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 3 (vigor 2015-04-01). Days of suspension: from the entry of the account or the start
of the audit until the hearing of the person responsible (`fim`, the hearing or today), at most two years. -/
def diasSuspensao (inicioSusp fim : Dia) : Nat :=
  min (fim - inicioSusp) (Date.toDays (addMonths (Date.ofDays inicioSusp) 24) - inicioSusp)

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 1 to n.º 4 (vigor 2015-04-01). Last day of the period without interruption: the end
of the period counted from the start, plus the days of suspension under n.º 3 and n.º 4. -/
def fimPrazoPrescricao (r : Responsabilidade) (inicio : Date) (suspensaoN3 suspensaoN4 : Nat) : Dia :=
  Date.toDays (addMonths inicio (mesesPrescricao r)) + suspensaoN3 + suspensaoN4

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 6 (vigor 2015-04-01). Absolute limit: the period plus half of it. -/
def limiteAbsolutoPrescricao (r : Responsabilidade) (inicio : Date) : Dia :=
  Date.toDays (addMonths inicio (mesesPrescricao r * 3 / 2))

/-- Source: Lei 98/1997 [corpo] art. 70 n.º 5 (vigor 2015-04-01). Last day on which the procedure is not time-barred. A citação
within the period restarts it (counted from the citação), but never past the absolute limit of n.º 6; a citação after the
end of the period revives nothing. -/
def ultimoDiaSemPrescricao (r : Responsabilidade) (inicio : Date) (suspensaoN3 suspensaoN4 : Nat)
    (citacao : Option Dia) : Dia :=
  let normal := fimPrazoPrescricao r inicio suspensaoN3 suspensaoN4
  let efectivo :=
    match citacao with
    | none => normal
    | some c =>
      if c ≤ normal then Date.toDays (addMonths (Date.ofDays c) (mesesPrescricao r)) else normal
  min efectivo (limiteAbsolutoPrescricao r inicio)

/-- Source: Lei 98/1997 [corpo] art. 70 (vigor 2015-04-01). The procedure is time-barred on day `hoje`. -/
def prescrito (r : Responsabilidade) (inicio : Date) (suspensaoN3 suspensaoN4 : Nat) (citacao : Option Dia) (hoje : Dia) : Bool :=
  decide (ultimoDiaSemPrescricao r inicio suspensaoN3 suspensaoN4 citacao < hoje)

/-- A sanctioning infraction of 31 January 2020: five years end on 31 January 2025, the absolute limit is 31 July 2027. -/
example :
    fimPrazoPrescricao .sancionatoria ⟨2020, 1, 31⟩ 0 0 = Date.toDays ⟨2025, 1, 31⟩ ∧
    limiteAbsolutoPrescricao .sancionatoria ⟨2020, 1, 31⟩ = Date.toDays ⟨2027, 7, 31⟩ := by decide +kernel

/-- A citação on the last day restarts five years, but the absolute limit caps it at 31 July 2027, 30 months after the
original end. -/
theorem citacao_no_ultimo_dia_limitada :
    ultimoDiaSemPrescricao .sancionatoria ⟨2020, 1, 31⟩ 0 0 (some (Date.toDays ⟨2025, 1, 31⟩))
      = Date.toDays ⟨2027, 7, 31⟩ := by decide +kernel

/-- A citação after the end does not revive the procedure. -/
theorem citacao_tardia_nao_revive :
    prescrito .sancionatoria ⟨2020, 1, 31⟩ 0 0 (some (Date.toDays ⟨2025, 2, 1⟩)) (Date.toDays ⟨2025, 2, 2⟩) = true := by
  decide +kernel

/-- The suspension of n.º 3 is never more than two years. -/
theorem suspensao_max_dois_anos (a b : Dia) :
    diasSuspensao a b ≤ Date.toDays (addMonths (Date.ofDays a) 24) - a := Nat.min_le_right _ _

/-! ## Artigos 72, 73: sessions and quorum -/

/-- Source: Lei 98/1997 [corpo] art. 72 n.º 1 (vigor 1900-01-01). The plenary meets when the President calls it or when at
least one third of its members ask for it. -/
def plenarioConvocavelPorMembros (pedem membros : Nat) : Bool := decide (membros ≤ 3 * pedem)

/-- Source: Lei 98/1997 [corpo] art. 72 n.º 2 (vigor 1900-01-01). The sections meet in plenary at least once a week. -/
def reuniaoSemanalCumprida (reunioesNaSemana : Nat) : Bool := decide (1 ≤ reunioesNaSemana)

/-- Source: Lei 98/1997 [corpo] art. 73 n.º 1 (vigor 1900-01-01). The plenaries, general or of a section, work and decide with
more than half of their members. -/
def plenarioTemQuorum (presentes membros : Nat) : Bool := decide (2 * presentes > membros)

/-- Smallest quorum of a plenary. -/
def quorumMinimo (membros : Nat) : Nat := membros / 2 + 1

theorem quorum_iff (presentes membros : Nat) :
    plenarioTemQuorum presentes membros = true ↔ quorumMinimo membros ≤ presentes := by
  simp only [plenarioTemQuorum, quorumMinimo, decide_eq_true_eq]
  omega

/-- Source: Lei 98/1997 [corpo] art. 73 n.º 2 (vigor 1900-01-01). The subsections of the first and second sections work and
decide only with all their members. -/
def subseccaoTemQuorum (presentes membros : Nat) : Bool := decide (presentes = membros)

/-- Source: Lei 98/1997 [corpo] art. 73 n.º 2 (vigor 1900-01-01). In the subsections the President votes only to break a tie
(votes for and against among the other members). -/
def presidenteVota (votosFavor votosContra : Nat) : Bool := decide (votosFavor = votosContra)

/-- Source: Lei 98/1997 [corpo] art. 73 n.º 3 (vigor 1900-01-01). The daily visa session works with two judges. -/
def sessaoDeVistoFunciona (juizes : Nat) : Bool := decide (juizes = 2)

/-- Source: Lei 98/1997 [corpo] art. 73 n.º 4 (vigor 1900-01-01). Without quorum the President may designate judges of other
sections; this is the number needed to reach the quorum. -/
def juizesAdesignarParaQuorum (presentes membros : Nat) : Nat := quorumMinimo membros - presentes

theorem designados_dao_quorum (presentes membros : Nat) (h : presentes ≤ quorumMinimo membros) :
    plenarioTemQuorum (presentes + juizesAdesignarParaQuorum presentes membros) membros = true := by
  rw [quorum_iff]
  simp only [juizesAdesignarParaQuorum]
  omega

/-! ## Artigo 81: sending of the files -/

/-- Source: Lei 98/1997 [corpo] art. 81 n.º 2 (vigor 2006-09-03). Last day to send the files of
acts and contracts that take effect before the visa: 20 days from the start of the effects,
suspended in the judicial holidays. -/
def prazoRemessaProcesso (inicioEfeitos : Dia) : Dia := cpcEnd calendario false inicioEfeitos 20

/-- Source: Lei 98/1997 [corpo] art. 81 n.º 2 (vigor 2006-09-03). Other reading: the 20 days are
consecutive. -/
def prazoRemessaProcessoSeguidos (inicioEfeitos : Dia) : Dia := ccEnd calendario inicioEfeitos 20

/-- Effects from 10 July 2025: 15 September with the suspension, and 30 July with consecutive
days. -/
theorem contagens81_diferem :
    prazoRemessaProcesso (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 9, 15⟩ ∧
      prazoRemessaProcessoSeguidos (Date.toDays ⟨2025, 7, 10⟩) = Date.toDays ⟨2025, 7, 30⟩ := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 81 n.º 3 (vigor 2006-09-03). Last day after the extension
granted by the President, at the request of the service and for a reason that justifies it, up to 45
days (reading: 45 days in total from the start). -/
def prazoProrrogado (inicioEfeitos : Dia) (diasPedidos : Nat) (razaoJustificada : Bool) : Dia :=
  if razaoJustificada then cpcEnd calendario false inicioEfeitos (max 20 (min diasPedidos 45))
  else prazoRemessaProcesso inicioEfeitos

/-- Source: Lei 98/1997 [corpo] art. 81 n.º 3 (vigor 2006-09-03). Other reading: the extension is up
to 45 days added to the 20. -/
def prazoProrrogadoSomando (inicioEfeitos : Dia) (diasExtraPedidos : Nat)
    (razaoJustificada : Bool) : Dia :=
  if razaoJustificada then cpcEnd calendario false inicioEfeitos (20 + min diasExtraPedidos 45)
  else prazoRemessaProcesso inicioEfeitos

/-- The readings differ: with effects from 12 September 2025, asking for 45 days gives 27 October,
or 17 November if they are added to the 20. -/
theorem leituras81_diferem :
    prazoProrrogado (Date.toDays ⟨2025, 9, 12⟩) 45 true = Date.toDays ⟨2025, 10, 27⟩ ∧
      prazoProrrogadoSomando (Date.toDays ⟨2025, 9, 12⟩) 45 true = Date.toDays ⟨2025, 11, 17⟩ := by
  decide +kernel

/-- Source: Lei 98/1997 [corpo] art. 81 n.º 2 (vigor 2006-09-03). The files were sent in time. -/
def remessaProcessoEmTempo (inicioEfeitos remessa : Dia) : Bool := decide (remessa ≤ prazoRemessaProcesso inicioEfeitos)

end Law.Acts.Lei_98_1997.P001
