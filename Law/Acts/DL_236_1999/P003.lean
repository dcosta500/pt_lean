import Law.Common
import Law.Prazos.Counting

/-!
# DL 236/1999 (Estatuto dos Militares das Forças Armadas), Livros II and III: promotion conditions, ingress, courses, leave

## Articles formalized
254 (special promotion conditions, engineer and human/financial-resources officers, Air Force), 255 (technical
officers, Air Force), 260 (ingress as sargento and seniority date), 263 (minimum time in each sargento rank), 265
(sargentos applying to officer courses), 274 (special promotion conditions of sargentos), 279 (the same for the Air
Force special sargento corps), 287 n.º 1 (praças da Armada: promotion to cabo), 289 (praças da Armada: courses for
sargento or officer), 301 (RC/RV soldiers in treatment when passing to the reserve), 308 (licença registada, RC), 310
(holidays, RV), 313 (licença registada, RV).

## Modelling choices and readings
* Facts the text leaves to judgment ("eficiência comprovada", "reconhecida competência", "quando aplicável", "salvo
  se necessidades da Força Aérea impuserem", "sem inconveniente para o serviço", "grave prejuízo") are `Bool` inputs.
* "Além das mencionadas no artigo 218.º" (254, 255): the promotion conditions are cumulative with art. 218, whose
  satisfaction is an input `art218`. Art. 254/255 only add conditions; they do not decide the promotion by themselves.
* Years of service are whole years (`Nat`); the statute states no rounding. Where a duration is "durante N anos" the
  encoding is `N ≤ anos`; where no duration is stated (254 n.º 2, 255 n.º 2, 279 n.º 2) only the service itself is
  required (0 years).
* 254 n.º 6 a) / 255 n.º 6 a): the exception "salvo se necessidades ... impuserem o exercício de outras funções
  essenciais" is read as excusing only the requirement that the four years be spent in command or chefia functions;
  the four years in a unit of the stated level are still required.
* 255 n.º 3 c): "quinhentas horas de voo nos postos de alferes e tenente" is read as the total over both ranks. 255
  n.º 6 b): "como oficial superior" is the total hours in the superior-officer ranks.
* 260 n.º 3 and 4: "antecipada de tantos anos quantos os que ... exceder três (dois) anos" is read as the number of
  complete years of excess, with the course and the stage measured in months. n.º 4 is read as replacing the threshold
  of three years by two when the secondary school certificate is required (it is the special rule), not as a second
  anticipation added to the first. The anticipation is applied to the date of n.º 3 whether it is the 1 October rule or
  "a data fixada no presente Estatuto" (the text attaches "sendo antecipada" to both).
* 263: the 15 and 20 years are counted as effective service since ingress in the category (n.º 2) and are an extra
  requirement on top of the rank minima of n.º 1. Sargento-mor has no further rank, so it has no minimum time.
* 265, 289: the listed conditions are introduced by "designadamente", so they are necessary but not sufficient: the
  input `outrasCondicoes` carries any others. "Não superior a" is read as `≤`.
* 274 n.º 1, 2 and 3 refer to "alínea a) do artigo 264.º", "alínea b) do artigo 264.º" and "artigo
  264.º" for the minimum time in rank. Art. 264 (curso de promoção a sargento-chefe) has no alíneas
  and no time; the times are in art. 263 n.º 1 a) and b). The encoding reads these references as
  art. 263 (see the notes).
* 279 "para além das mencionadas no artigo 264.º": the course of 264 is the course of n.º 4 b), which is encoded
  here; the rank times of art. 263 are not repeated in 279 (see `promocao274_usa_tempos263` for 274).
* 287 n.º 2 (applying arts. 229 to 231 to praças) only points to other provisions and is not encoded.
* 301 n.º 2: "até à data da homologação" is inclusive of that date; the three years are counted from the date the
  impediment arose with `addMonths 36`, inclusive of the anniversary. n.º 3: the sentence "enquanto não ocorrer a
  alta hospitalar ou a transferência para unidade hospitalar civil não possa ser concedida sem grave prejuízo" is read
  as: assistance ends on discharge, or on a transfer to a civil hospital that is possible without grave prejudice.
* 308, 313: "pode ser concedida" is discretionary, so the encoding gives what the statute permits (`some` extension of
  service, equal to the leave) and never forces a grant. "Por cada período de três anos" (308) is read as fixed
  periods: the input is what was already taken in the current period. 313 has no period, so the 30 days are the total
  for the engagement.

## Findings
None.

## Notes (not findings)
* `ref274_a_b_correspondem_a_263`: art. 274 n.º 1 and n.º 2 cite «alínea a)» and «alínea b) do
  artigo 264.º», but art. 264 consists of two numbers without alíneas and states no time. The words
  fit art. 263 n.º 1 a) (3 years as segundo-sargento, promotion to primeiro) and b) (5 years as
  primeiro-sargento, promotion to ajudante) exactly; the theorem checks that correspondence.
  Withdrawn as a finding: this Estatuto is no longer in force, save that DL 90/2015 art. 14 keeps
  the minimum times of arts. 217 and 263 and art. 287 n.º 1 a) «até que o militar seja promovido
  ao posto imediato». Art. 274, which has the wrong references, is not among them. DL 90/2015 art.
  23 a) revoked «O Decreto-Lei n.º 236/99, de 25 de junho, com exceção dos n.os 1 a 3 e 5 do seu
  artigo 9.º-A e dos seus artigos 11.º a 14.º, 16.º e 18.º a 28.º […]», which are articles of the
  decree and not of the Estatuto annexed to it. The DRE base still shows it as in force.

## Other theorems
`global_chefe_binds`, `global_mor_binds` (263 n.º 2 is a real constraint), `idade_limite_*` (265, 289),
`anosAntecipacao_secundario_*` (260), `assistencia_sem_limite_mas_posto_limitado` (301: the assistance of n.º 1 has no
time bound while the maintenance of rank in n.º 2 does).

## Left out
Ranking of graduates by course and marks (260 n.º 1), courses regulated elsewhere (260 n.º 5, 265 n.º 2), the content
of the courses, and art. 264 itself (not in this batch).
-/

namespace Law.Acts.DL_236_1999.P003

open Law (Date)
open Law.Prazos (addMonths)

/-! ## Service records shared by the promotion conditions -/

/-- Service in a rank, as the promotion articles describe it. -/
structure Servico where
  /-- Whole years of effective service in the rank. -/
  anos : Nat
  /-- Served in the kind of unit or organ the article names. -/
  emUnidadeAdequada : Bool
  /-- "eficiência comprovada" or "reconhecida competência", as the article requires. -/
  competenciaComprovada : Bool
  /-- In the functions proper to the speciality and rank. -/
  funcoesProprias : Bool

/-- Service of at least `minAnos` years in a suitable unit, with the required competence (no check on the functions). -/
def Servico.base (s : Servico) (minAnos : Nat) : Bool :=
  decide (minAnos ≤ s.anos) && s.emUnidadeAdequada && s.competenciaComprovada

/-- As `base`, and in the functions proper to the speciality and rank. -/
def Servico.completo (s : Servico) (minAnos : Nat) : Bool :=
  s.base minAnos && s.funcoesProprias

/-! ## Arts. 254 and 255: officers of the Air Force -/

/-- Ranks for which arts. 254 and 255 state special conditions. -/
inductive PostoOficial where
  | tenente | capitao | major | tenenteCoronel | coronel | majorGeneral
  deriving DecidableEq, Repr

/-- Facts used by art. 254 (engineer and human-resources/financial officers). -/
structure Oficial254 where
  /-- Service in the rank below the target (alferes, tenente, capitão or major as the target requires). -/
  servico : Servico
  /-- "quando aplicável" (n.º 2 and n.º 3 a)): the service requirement applies to this officer. -/
  aplicavel : Bool
  cursoBasicoComando : Bool
  cursoGeralGuerraAerea : Bool
  cursoSuperiorGuerraAerea : Bool
  medico : Bool
  grauGeneralistaOuEspecialista : Bool
  grauConsultor : Bool
  /-- Coronel n.º 6 a): the four years were in command or chefia functions. -/
  funcoesComandoOuChefia : Bool
  /-- Coronel n.º 6 a): needs of the Air Force imposed other essential functions needing the speciality. -/
  outrasFuncoesEssenciais : Bool
  /-- Major-general n.º 7 a): years as coronel or tenente-coronel in command, direction or chefia functions. -/
  anosComandoComoCoronelOuTC : Nat
  /-- Major-general n.º 7 a): that service was with "reconhecida competência". -/
  comandoComCompetencia : Bool

/-- Source: DL 236/1999 [anexo] art. 254 n.º 2, 3, 4, 5, 6 and 7 (vigor 1900-01-01). The special conditions of promotion
of engineer and human/financial-resources officers to each rank (service, courses, medical degrees). Not including art. 218. -/
def condicoes254 (p : PostoOficial) (f : Oficial254) : Bool :=
  match p with
  | .tenente => !f.aplicavel || f.servico.completo 0
  | .capitao => (!f.aplicavel || f.servico.completo 3) && f.cursoBasicoComando
  | .major =>
      f.servico.completo 2 && f.cursoGeralGuerraAerea && (!f.medico || f.grauGeneralistaOuEspecialista)
  | .tenenteCoronel => f.servico.base 2 && f.servico.funcoesProprias
  | .coronel =>
      f.servico.base 4 && (f.funcoesComandoOuChefia || f.outrasFuncoesEssenciais)
        && (!f.medico || f.grauConsultor)
  | .majorGeneral =>
      decide (1 ≤ f.anosComandoComoCoronelOuTC) && f.comandoComCompetencia && f.cursoSuperiorGuerraAerea

/-- Source: DL 236/1999 [anexo] art. 254 n.º 1 (vigor 1900-01-01). The conditions of art. 254 are added to those of art.
218, which is an input. -/
def promocao254 (art218 : Bool) (p : PostoOficial) (f : Oficial254) : Bool :=
  art218 && condicoes254 p f

/-- Facts used by art. 255 (technical officers). -/
structure Tecnico255 where
  servico : Servico
  cursoBasicoComando : Bool
  cursoGeralGuerraAerea : Bool
  /-- The officer is of the navigator speciality. -/
  navegador : Bool
  /-- Flight hours logged as alferes and tenente together (n.º 3 c)). -/
  horasAlferesTenente : Nat
  /-- Flight hours logged as capitão (n.º 4 c)). -/
  horasCapitao : Nat
  /-- Flight hours logged as major (n.º 5 b)). -/
  horasMajor : Nat
  /-- Flight hours logged as superior officer (n.º 6 b)). -/
  horasOficialSuperior : Nat
  funcoesComandoOuChefia : Bool
  outrasFuncoesEssenciais : Bool

/-- Source: DL 236/1999 [anexo] art. 255 n.º 2, 3, 4, 5 and 6 (vigor 1900-01-01). The special conditions of promotion of
technical officers to tenente, capitão, major, tenente-coronel and coronel, with the flight hours of navigators. There is
no condition for major-general in this article (`none`). -/
def condicoes255 (p : PostoOficial) (f : Tecnico255) : Option Bool :=
  match p with
  | .tenente => some (f.servico.completo 0)
  | .capitao =>
      some (f.servico.completo 3 && f.cursoBasicoComando
        && (!f.navegador || decide (500 ≤ f.horasAlferesTenente)))
  | .major =>
      some (f.servico.completo 2 && f.cursoGeralGuerraAerea
        && (!f.navegador || decide (400 ≤ f.horasCapitao)))
  | .tenenteCoronel =>
      some (f.servico.completo 2 && (!f.navegador || decide (250 ≤ f.horasMajor)))
  | .coronel =>
      some (f.servico.base 4 && (f.funcoesComandoOuChefia || f.outrasFuncoesEssenciais)
        && (!f.navegador || decide (400 ≤ f.horasOficialSuperior)))
  | .majorGeneral => none

/-- Source: DL 236/1999 [anexo] art. 255 n.º 1 (vigor 1900-01-01). The conditions of art. 255 are added to those of art.
218; a rank with no condition in the article (`none`) is decided by art. 218 alone. -/
def promocao255 (art218 : Bool) (p : PostoOficial) (f : Tecnico255) : Bool :=
  art218 && (condicoes255 p f).getD true

/-! ## Sargentos -/

/-- Ranks of the sargento category, in ascending order. -/
inductive PostoSargento where
  | segundo | primeiro | ajudante | chefe | mor
  deriving DecidableEq, Repr

/-- Position in the hierarchy (0 for segundo-sargento). -/
def PostoSargento.idx : PostoSargento → Nat
  | .segundo => 0 | .primeiro => 1 | .ajudante => 2 | .chefe => 3 | .mor => 4

/-- The next rank, if any. -/
def PostoSargento.proximo : PostoSargento → Option PostoSargento
  | .segundo => some .primeiro | .primeiro => some .ajudante | .ajudante => some .chefe
  | .chefe => some .mor | .mor => none

/-! ### Art. 260: ingress and seniority -/

/-- Facts for ingress as sargento. -/
structure Ingresso260 where
  /-- n.º 1: passed the course of the QP sargentos (or equivalent) suited to the class, arm, service or speciality. -/
  cursoAprovado : Bool
  /-- n.º 2: passed the suitable tirocínio or technical-military stage. -/
  tirocinioAprovado : Bool
  /-- n.º 2: level of the vocational certification held (the text requires at least 3). -/
  nivelQualificacao : Nat

/-- Source: DL 236/1999 [anexo] art. 260 n.º 1 and 2 (vigor 2003-09-04). One enters as segundo-sargento through the
course (n.º 1), or through the tirocínio/stage with approval and at least level 3 certification (n.º 2). -/
def ingressoSegundoSargento (f : Ingresso260) : Bool :=
  f.cursoAprovado || (f.tirocinioAprovado && decide (3 ≤ f.nivelQualificacao))

/-- Source: DL 236/1999 [anexo] art. 260 n.º 2 (vigor 2003-09-04). The tirocínio is attended with the graduation of
segundo-sargento, or the rank already held if higher (`none` = no previous sargento rank). -/
def graduacaoTirocinio (postoAtual : Option PostoSargento) : PostoSargento :=
  match postoAtual with
  | none => .segundo
  | some p => if 0 < p.idx then p else .segundo

/-- Source: DL 236/1999 [anexo] art. 260 n.º 3 and 4 (vigor 2003-09-04). Years by which the seniority is brought
forward: complete years by which the course plus stage (in months) exceeds three years, or two years if the secondary
school certificate is required for the course. -/
def anosAntecipacao (duracaoMeses : Nat) (exigeSecundario : Bool) : Nat :=
  (duracaoMeses - 12 * (if exigeSecundario then 2 else 3)) / 12

/-- Source: DL 236/1999 [anexo] art. 260 n.º 3 and 4 (vigor 2003-09-04). Seniority date in the rank of segundo-sargento:
1 October of the year the course ends (or the date the Statute fixes, `dataFixada`), brought forward by
`anosAntecipacao` years. -/
def antiguidadeSegundoSargento (anoConclusao : Nat) (duracaoMeses : Nat) (exigeSecundario : Bool)
    (dataFixada : Option Date) : Date :=
  let base : Date := match dataFixada with
    | some d => d
    | none => ⟨anoConclusao, 10, 1⟩
  ⟨base.y - anosAntecipacao duracaoMeses exigeSecundario, base.m, base.d⟩

/-- Requiring the secondary certificate never brings the date forward less. -/
theorem anosAntecipacao_secundario_ge (d : Nat) :
    anosAntecipacao d false ≤ anosAntecipacao d true := by
  unfold anosAntecipacao
  simp
  omega

/-- ... and brings it forward by at most one more year. -/
theorem anosAntecipacao_secundario_le (d : Nat) :
    anosAntecipacao d true ≤ anosAntecipacao d false + 1 := by
  unfold anosAntecipacao
  simp
  omega

/-- A course and stage of up to three years (two with the secondary certificate) never bring the date forward. -/
theorem sem_antecipacao_ate_limite (d : Nat) (s : Bool) (h : d ≤ 12 * (if s then 2 else 3)) :
    anosAntecipacao d s = 0 := by
  unfold anosAntecipacao
  have : d - 12 * (if s then 2 else 3) = 0 := by omega
  rw [this]

/-! ### Art. 263: minimum time in each rank -/

/-- Source: DL 236/1999 [anexo] art. 263 n.º 1 (vigor 1900-01-01). Minimum years in each rank for access to the next
(segundo 3, primeiro 5, ajudante 5, chefe 4); sargento-mor has none. -/
def tempoMinimoPosto : PostoSargento → Option Nat
  | .segundo => some 3 | .primeiro => some 5 | .ajudante => some 5 | .chefe => some 4 | .mor => none

/-- Source: DL 236/1999 [anexo] art. 263 n.º 2 (vigor 1900-01-01). Minimum years of effective service since ingress as
sargento for access to a rank: 15 for sargento-chefe and 20 for sargento-mor, none for the others. -/
def tempoGlobalMinimo : PostoSargento → Option Nat
  | .chefe => some 15 | .mor => some 20 | _ => none

/-- Source: DL 236/1999 [anexo] art. 263 n.º 1 and 2 (vigor 1900-01-01). May a sargento of rank `atual`, with
`anosNoPosto` in it and `anosServico` of effective service since ingress, be promoted to the next rank as far as the
minimum times go? -/
def acessoPostoImediato (atual : PostoSargento) (anosNoPosto anosServico : Nat) : Bool :=
  match tempoMinimoPosto atual, atual.proximo with
  | some m, some alvo =>
      decide (m ≤ anosNoPosto) && (match tempoGlobalMinimo alvo with
        | some g => decide (g ≤ anosServico)
        | none => true)
  | _, _ => false

/-- The minimum time in the ranks segundo, primeiro and ajudante (13 years) is less than the 15 years of n.º 2: the
global time is a real extra requirement for sargento-chefe. -/
theorem global_chefe_binds :
    (3 + 5 + 5 < 15) ∧ acessoPostoImediato .ajudante 5 13 = false ∧ acessoPostoImediato .ajudante 5 15 = true := by
  decide

/-- Likewise 3 + 5 + 5 + 4 = 17 years of minima against 20 for sargento-mor. -/
theorem global_mor_binds :
    (3 + 5 + 5 + 4 < 20) ∧ acessoPostoImediato .chefe 4 17 = false ∧ acessoPostoImediato .chefe 4 20 = true := by
  decide

/-! ### Art. 265: sargentos applying to officer courses -/

/-- Source: DL 236/1999 [anexo] art. 265 n.º 1 (vigor 1900-01-01). Effective age limit for sargentos applying to an
officer course: that of the course, never more than 38. -/
def idadeLimite265 (idadeMaxCurso : Nat) : Nat := min idadeMaxCurso 38

/-- Source: DL 236/1999 [anexo] art. 265 n.º 1 (vigor 1900-01-01). A sargento up to sargento-ajudante may apply if he
has the qualifications, is within the age limit and passes and is selected; the list is not exhaustive ("designadamente")
so `outrasCondicoes` stands for any others. -/
def podeConcorrerOficial (posto : PostoSargento) (habilitacoes : Bool) (idade idadeMaxCurso : Nat)
    (aprovado selecionado outrasCondicoes : Bool) : Bool :=
  decide (posto.idx ≤ PostoSargento.ajudante.idx) && habilitacoes && decide (idade ≤ idadeLimite265 idadeMaxCurso)
    && aprovado && selecionado && outrasCondicoes

theorem idade_limite_265_le (n : Nat) : idadeLimite265 n ≤ 38 := by
  unfold idadeLimite265; omega

/-- A sargento-chefe or sargento-mor cannot apply, whatever else holds. -/
theorem chefe_mor_nao_concorrem (p : PostoSargento) (h : PostoSargento.ajudante.idx < p.idx)
    (a b c d _e : Bool) (i m : Nat) : podeConcorrerOficial p a i m b c d = false := by
  unfold podeConcorrerOficial
  simp [Nat.not_le.mpr h]

/-! ### Art. 274: special promotion conditions of sargentos -/

/-- Facts used by art. 274. -/
structure Sargento274 where
  /-- Years in the current rank. -/
  anosNoPosto : Nat
  /-- Years of effective service since ingress as sargento. -/
  anosServico : Nat
  /-- n.º 1: years of the current rank spent in units, schools, instruction centres and technical organs of the services. -/
  anosNoPostoEmLocaisAdequados : Nat
  /-- Passed the promotion course for the target rank (n.º 2 a), n.º 3). -/
  cursoPromocaoAprovado : Bool
  /-- n.º 2 b): years of effective service in units, practical schools, centres, establishments or organs of the arm/service. -/
  anosServicoEmUnidades : Nat
  /-- n.º 4: consecutive months as sargento-chefe in functions of adjunct to a battalion commander (or equivalent) or chefia in technical activities. -/
  mesesSeguidosFuncoesAdjuntoOuChefia : Nat

/-- Source: DL 236/1999 [anexo] art. 274 n.º 1, 2, 3 and 4 (vigor 1900-01-01). Special conditions of promotion to
primeiro-sargento, sargento-ajudante, sargento-chefe and sargento-mor, together with the minimum times of art. 263, which
the text calls "artigo 264.º" (see the notes); there are no special conditions for the entry
rank. -/
def promocao274 (alvo : PostoSargento) (f : Sargento274) : Bool :=
  match alvo with
  | .segundo => false
  | .primeiro =>
      acessoPostoImediato .segundo f.anosNoPosto f.anosServico
        && decide (3 ≤ f.anosNoPostoEmLocaisAdequados)
  | .ajudante =>
      acessoPostoImediato .primeiro f.anosNoPosto f.anosServico
        && f.cursoPromocaoAprovado && decide (2 ≤ f.anosServicoEmUnidades)
  | .chefe =>
      acessoPostoImediato .ajudante f.anosNoPosto f.anosServico && f.cursoPromocaoAprovado
  | .mor =>
      acessoPostoImediato .chefe f.anosNoPosto f.anosServico
        && decide (12 ≤ f.mesesSeguidosFuncoesAdjuntoOuChefia)

/-- Source: DL 236/1999 [anexo] art. 274 n.º 1 and 2 (vigor 1900-01-01). Not a finding (the Estatuto
was revoked by DL 90/2015): the "alínea a)" and "alínea b)" cited as of art. 264 correspond to art.
263 n.º 1 a) (3 years as segundo-sargento, for primeiro-sargento) and b) (5 years as
primeiro-sargento, for sargento-ajudante). -/
theorem ref274_a_b_correspondem_a_263 :
    tempoMinimoPosto .segundo = some 3 ∧ PostoSargento.segundo.proximo = some .primeiro ∧
    tempoMinimoPosto .primeiro = some 5 ∧ PostoSargento.primeiro.proximo = some .ajudante := by
  decide

/-- The reading of 274 depends on art. 263: with the minimum time unmet, no special condition suffices. -/
theorem promocao274_usa_tempos263 (alvo : PostoSargento) (f : Sargento274)
    (h : acessoPostoImediato (match alvo with
          | .primeiro => .segundo | .ajudante => .primeiro | .chefe => .ajudante | _ => .chefe)
          f.anosNoPosto f.anosServico = false) (hn : alvo ≠ .segundo) :
    promocao274 alvo f = false := by
  cases alvo <;> simp_all [promocao274]

/-! ### Art. 279: special promotion conditions, Air Force special corps -/

/-- Facts used by art. 279. -/
structure SargentoFA279 where
  /-- Service in the rank below the target (as segundo-, primeiro-sargento, sargento-ajudante or sargento-chefe). -/
  servico : Servico
  cursoPromocaoChefe : Bool

/-- Source: DL 236/1999 [anexo] art. 279 n.º 2, 3, 4 and 5 (vigor 1900-01-01). Special conditions of promotion of the
Air Force special sargentos (operators, mechanics, support and services): service in the previous rank of 0, 3, 3
(with the course for chefe) and 2 years for primeiro-sargento, ajudante, chefe and mor. -/
def promocao279 (alvo : PostoSargento) (f : SargentoFA279) : Bool :=
  match alvo with
  | .segundo => false
  | .primeiro => f.servico.completo 0
  | .ajudante => f.servico.completo 3
  | .chefe => f.servico.completo 3 && f.cursoPromocaoChefe
  | .mor => f.servico.completo 2

/-- The years of service in art. 279 (3, 3, 2) are fewer than the minimum times in rank of art. 263 (5, 5, 4) for the same
ranks: they are never what delays a promotion under the 263 minima. -/
theorem servico279_menor_que_tempo263 :
    (3 < 5) ∧ (2 < 4) ∧ tempoMinimoPosto .primeiro = some 5 ∧ tempoMinimoPosto .ajudante = some 5
      ∧ tempoMinimoPosto .chefe = some 4 := by
  decide

/-! ## Arts. 287 and 289: praças da Armada -/

/-- Classes of praças named in art. 287 n.º 1 b). -/
inductive ClassePraca where
  | musicos | mergulhadores | fuzileiros | outra
  deriving DecidableEq, Repr

/-- Facts for promotion to cabo. -/
structure Praca287 where
  /-- Years of effective service as primeiro-marinheiro, in any form of service. -/
  anosComoPrimeiroMarinheiro : Nat
  /-- Months of embarkation as primeiro-marinheiro. -/
  mesesEmbarque : Nat
  classe : ClassePraca
  especializacaoHelicopteros : Bool
  especializacaoConducaoAutomoveis : Bool

/-- Source: DL 236/1999 [anexo] art. 287 n.º 1 b) (vigor 2003-09-04). Embarkation time is not required of musicians,
divers and marines, nor of those specialised in helicopters or in driving motor vehicles. -/
def isentoEmbarque (f : Praca287) : Bool :=
  (match f.classe with | .outra => false | _ => true)
    || f.especializacaoHelicopteros || f.especializacaoConducaoAutomoveis

/-- Source: DL 236/1999 [anexo] art. 287 n.º 1 (vigor 2003-09-04). Special conditions of promotion to cabo: four years of
effective service as primeiro-marinheiro and 18 months of embarkation, unless exempt. -/
def condicoesCabo (f : Praca287) : Bool :=
  decide (4 ≤ f.anosComoPrimeiroMarinheiro) && (isentoEmbarque f || decide (18 ≤ f.mesesEmbarque))

/-- Category an praça aims to enter. -/
inductive CategoriaDestino where
  | sargento | oficial
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 289 b) (vigor 2003-09-04). Absolute age limit: 34 for sargento, 38 for oficial. -/
def idadeAbsoluta289 : CategoriaDestino → Nat
  | .sargento => 34 | .oficial => 38

/-- Source: DL 236/1999 [anexo] art. 289 a), b), c) (vigor 2003-09-04). A praça of the Navy may apply to the courses
for sargento or oficial if he has the qualifications, is not older than the course's limit (never over 34 or 38), passes
the admission tests and is selected; the list is "designadamente", so `outrasCondicoes` stands for any other. -/
def pracaPodeConcorrer (dest : CategoriaDestino) (habilitacoes : Bool) (idade idadeMaxCurso : Nat)
    (aprovado selecionado outrasCondicoes : Bool) : Bool :=
  habilitacoes && decide (idade ≤ min idadeMaxCurso (idadeAbsoluta289 dest)) && aprovado && selecionado
    && outrasCondicoes

theorem idade_limite_289_sargento (idade m : Nat) (a b c d : Bool)
    (h : 34 < idade) : pracaPodeConcorrer .sargento a idade m b c d = false := by
  unfold pracaPodeConcorrer idadeAbsoluta289
  have : ¬ idade ≤ min m 34 := by omega
  simp [this]

theorem idade_limite_289_oficial (idade m : Nat) (a b c d : Bool)
    (h : 38 < idade) : pracaPodeConcorrer .oficial a idade m b c d = false := by
  unfold pracaPodeConcorrer idadeAbsoluta289
  have : ¬ idade ≤ min m 38 := by omega
  simp [this]

/-! ## Art. 301: RC and RV soldiers in treatment when passing to the reserve -/

/-- Source: DL 236/1999 [anexo] art. 301 n.º 1 (vigor 2003-09-04). A RC/RV soldier in treatment or on hospital leave from
illness or accident in service, when passing to the reserve, keeps medical, drug and hospital assistance from the military
health services until the date (inclusive) on which the competent medical board's decision defining the clinical
situation is homologated (`none` = not yet homologated). -/
def assistenciaServico (emTratamentoPorServico : Bool) (hoje : Date) (homologacao : Option Date) : Bool :=
  emTratamentoPorServico && (match homologacao with | none => true | some h => decide (hoje ≤ h))

/-- Source: DL 236/1999 [anexo] art. 301 n.º 2 (vigor 2003-09-04). The soldier of n.º 1 keeps rank and form of service
until the homologation date (inclusive), for at most three years from the date the impediment arose. -/
def mantemPostoEForma (impedimento hoje : Date) (homologacao : Option Date) : Bool :=
  decide (hoje ≤ addMonths impedimento 36) && (match homologacao with | none => true | some h => decide (hoje ≤ h))

/-- Source: DL 236/1999 [anexo] art. 301 n.º 3 (vigor 2003-09-04). A RC/RV soldier on hospital leave for illness or
accident unrelated to service gets the assistance of n.º 1, unless he declares otherwise, until discharge or a transfer to a
civil hospital, which counts only if it can be done without grave prejudice to his clinical recovery. -/
def assistenciaSemRelacao (declaracaoContraria altaOcorreu transferido gravePrejuizo : Bool) : Bool :=
  !declaracaoContraria && !altaOcorreu && !(transferido && !gravePrejuizo)

/-- The assistance of n.º 1 has no time limit of its own, but the maintenance of rank of n.º 2 does: three years and a
day after the impediment, with no homologation, assistance continues and rank is no longer kept. -/
theorem assistencia_sem_limite_mas_posto_limitado :
    assistenciaServico true ⟨2004, 1, 2⟩ none = true ∧
    mantemPostoEForma ⟨2001, 1, 1⟩ ⟨2004, 1, 2⟩ none = false ∧
    mantemPostoEForma ⟨2001, 1, 1⟩ ⟨2004, 1, 1⟩ none = true := by
  decide

/-- Past the homologation date neither the assistance of n.º 1 nor the maintenance of rank continues. -/
theorem fim_na_homologacao (imp hoje h : Date) (hh : h < hoje) :
    assistenciaServico true hoje (some h) = false ∧ mantemPostoEForma imp hoje (some h) = false := by
  have : ¬ hoje ≤ h := by
    intro hle
    have := Nat.lt_of_lt_of_le hh hle
    exact Nat.lt_irrefl _ this
  simp [assistenciaServico, mantemPostoEForma, this]

/-! ## Arts. 308, 310, 313: leave of RC and RV soldiers -/

/-- Source: DL 236/1999 [anexo] art. 310 (vigor 1900-01-01). Soldiers in RV are entitled to 22 working days of holidays,
to be taken during the contract: `true` if the days taken are within the 22 and the contract is in force. -/
def feriasRVValidas (diasUteisGozados : Nat) (duranteVigenciaContrato : Bool) : Bool :=
  decide (diasUteisGozados ≤ 22) && duranteVigenciaContrato

/-- Common shape of licença registada: on request, within the limit counting what was already granted, and with no
inconvenience for the service; the service is then extended by the same period. Returns that extension. -/
def licencaRegistada (limite jaConcedido pedido : Nat) (requerida semInconveniente : Bool) : Option Nat :=
  if requerida && semInconveniente && decide (jaConcedido + pedido ≤ limite) then some pedido else none

/-- Source: DL 236/1999 [anexo] art. 313 n.º 1 (vigor 1900-01-01). Licença registada of a RV soldier: up to 30 days,
consecutive or not, on his request and without inconvenience for the service; service is extended by the same period.
Result: the extension in days, if the licence may be granted. -/
def licencaRegistadaRV (diasJaConcedidos diasPedidos : Nat) (requerida semInconveniente : Bool) : Option Nat :=
  licencaRegistada 30 diasJaConcedidos diasPedidos requerida semInconveniente

/-- Source: DL 236/1999 [anexo] art. 308 n.º 1 (vigor 1900-01-01). Licença registada of a RC soldier: up to three months,
consecutive or not, in each period of three years, on his request and without inconvenience for the service; service is
extended by the same period. Result: the extension in months, if the licence may be granted. -/
def licencaRegistadaRC (mesesJaNoPeriodo mesesPedidos : Nat) (requerida semInconveniente : Bool) : Option Nat :=
  licencaRegistada 3 mesesJaNoPeriodo mesesPedidos requerida semInconveniente

/-- Source: DL 236/1999 [anexo] art. 313 n.º 2 (vigor 1900-01-01). Licença registada cannot be imposed on a RV soldier,
except in the situations of art. 47 of the RLSM (second part of n.º 1 and n.º 2), which is an input. -/
def licencaRVImponivel (situacaoArt47RLSM : Bool) : Bool := situacaoArt47RLSM

/-- Source: DL 236/1999 [anexo] art. 308 n.º 2 (vigor 1900-01-01). Licença registada cannot be imposed on a RC soldier,
except in the situations of art. 47 of the RLSM (second part of n.º 1 and n.º 2), which is an input. -/
def licencaRCImponivel (situacaoArt47RLSM : Bool) : Bool := situacaoArt47RLSM

/-- A granted licence is never longer than the limit, and extends service by exactly its length. -/
theorem licencaRegistada_limite (l j p : Nat) (r s : Bool) (e : Nat)
    (h : licencaRegistada l j p r s = some e) : e = p ∧ j + p ≤ l := by
  unfold licencaRegistada at h
  split at h
  · rename_i hc
    simp at hc
    simp at h
    exact ⟨h.symm, hc.2⟩
  · simp at h

/-- A RV soldier who already had 30 days gets nothing more. -/
theorem rv_esgotada (p : Nat) (hp : 0 < p) (r s : Bool) : licencaRegistadaRV 30 p r s = none := by
  unfold licencaRegistadaRV licencaRegistada
  have : ¬ (30 + p ≤ 30) := by omega
  simp [this]

end Law.Acts.DL_236_1999.P003
