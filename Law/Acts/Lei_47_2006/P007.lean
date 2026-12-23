import Law.Common
import Law.Prazos.Counting

/-!
# Lei 47/2006 (school textbooks), batch 007: validity, certification calls, adoption, promotion, sanctions

## Articles formalized
* Art. 4 n.ºs 1 to 3 (validity period of textbooks; programmes released at least 20 months ahead; shorter period
  by despacho).
* Art. 10 n.ºs 1, 2, 4, 6 (certification call: application period of at least one month, ending at least six
  months before adoption starts; admission conditions; evaluation calendar of at most 12 weeks).
* Art. 16 n.ºs 2, 3 (adoption window: four weeks from the 2nd week of the 3rd term; must be reasoned and recorded).
* Art. 21 n.ºs 1, 3 (promotion window: two weeks, ending no later than the end of the 1st week of the 3rd term;
  promotion directed to the adopting organ; ban on promotion aimed at teachers).
* Art. 30 n.ºs 1, 2, 4 (economic contraordenações: gravity class of each offence; attempt and negligence).
* Art. 32 (split of coima proceeds: 60 % State, 20 % DGIDC, 20 % instructing service).

## Modelling choices and readings
* Weeks of the school calendar are integers relative to the 3rd term: week 1 is the first week of the 3rd term,
  week 0 and below are earlier weeks of the preceding terms. Intervals are inclusive.
* Art. 16 n.º 3: "duração de quatro semanas a partir da 2.ª semana do 3.º período" is weeks 2 to 5.
* Art. 21 n.º 1: "têm a duração de duas semanas" is read as at most two weeks (art. 30 n.º 2 e) sanctions only
  activities "que se prolonguem por mais de duas semanas").
* Art. 21 n.º 3: an offer of textbooks is, per "designadamente", one instance of conditioning promotion.
* Art. 4: the validity period equals the programme's period (6 years as a rule); a shorter period applies only when
  the n.º 3 condition (judgment input) holds and a despacho fixes a shorter period. The alternative of revising the
  programme is outside the computation.
* Months are counted by `addMonths` (same day; last day of the month if it does not exist). "Até 20 meses antes"
  (art. 4) and "pelo menos seis meses" ahead (art. 10) are counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Art. 32: the two 20 % shares are rounded down to the cent; the State takes the remainder, so the total is kept.
* Art. 30 n.º 1 refers to art. 22 (outside the batch, read from the DB): the ban on Ministry staff promoting
  textbooks inside schools. It is encoded only as a `Bool` input.
* RJCE coima frames are outside the text; only the gravity class is encoded.

## Findings
None.

## Notes (not findings)
* `promotion_ends_before_adoption`: the latest lawful promotion week (week 1) precedes the first adoption week
  (week 2), so art. 16 and art. 21 fit together.
* `art30e_matches_art21`: the art. 30 n.º 2 e) offence is exactly the breach of the art. 21 n.º 1 window.
* `art21_ban_wider_than_art30f`: art. 21 n.º 3 bans conditioning promotion aimed at teachers in general, while
  art. 30 n.º 2 f) punishes only promotion aimed at a "professor individualmente considerado". Promotion aimed at
  teachers as a group is prohibited but carries no coima of its own. Prohibitions without a coima are common, so
  this is recorded as a note.
* Art. 32 b) names the Direcção-Geral de Inovação e de Desenvolvimento Curricular, as the DB text has it; whatever
  body succeeded it is not stated in this text.

## Left out
Art. 4 n.º 3 "revisão do programa" alternative; art. 10 n.ºs 3, 5 (publicity, competence); art. 16 n.º 1
(definition); art. 21 n.º 2 (duty of transparency, no decidable condition); art. 29 and art. 37 are triaged.
-/

namespace Law.Acts.Lei_47_2006.P007

open Law.Prazos (mesesAntes)

/-- Calendar months added to a date (same day, clamped to the end of the month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 4: validity of textbooks -/

/-- Source: Lei 47/2006 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Validity period of textbooks as a rule, in years. -/
def regraVigenciaAnos : Nat := 6

/-- Source: Lei 47/2006 [corpo] art. 4 n.ºs 1, 3 (vigor 1900-01-01). Validity period of a textbook: the programme's
period, unless the fast-science/outdated-programme condition holds and a ministerial despacho fixes a shorter one. -/
def vigenciaManual (periodoPrograma : Nat) (condicaoN3 : Bool) (despachoAnos : Option Nat) : Nat :=
  match despachoAnos with
  | some k => if condicaoN3 && k < periodoPrograma then k else periodoPrograma
  | none => periodoPrograma

/-- Source: Lei 47/2006 [corpo] art. 4 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Programmes are released at least 20 months before the start of the
school year they concern. -/
def programaDivulgadoATempo (divulgacao inicioAnoLectivo : Date) : Bool :=
  decide (divulgacao ≤ mesesAntes inicioAnoLectivo 20)

/-- A textbook never outlasts its programme. -/
theorem vigencia_le_programa (p : Nat) (c : Bool) (d : Option Nat) : vigenciaManual p c d ≤ p := by
  unfold vigenciaManual
  cases d with
  | none => exact Nat.le_refl _
  | some k =>
    simp only
    split
    · rename_i h; simp at h; omega
    · exact Nat.le_refl _

theorem vigencia_sem_condicao (p : Nat) (d : Option Nat) : vigenciaManual p false d = p := by
  cases d <;> simp [vigenciaManual]

/-! ## Art. 10: certification call -/

/-- Source: Lei 47/2006 [corpo] art. 10 n.ºs 1, 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The application period lasts at least one month and ends at
least six months before the adoption process starts. -/
def prazoCandidaturaValido (abertura termo inicioAdopcao : Date) : Bool :=
  decide (addMonths abertura 1 ≤ termo) && decide (termo ≤ mesesAntes inicioAdopcao 6)

/-- An end on 31 August for an adoption from 28 February: the last day was 28 August. -/
example : prazoCandidaturaValido ⟨2025, 6, 1⟩ ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 47/2006 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Admission conditions a) to d), all required. -/
structure Candidatura where
  desenvolvidoParaBasicoSecundario : Bool  -- a)
  declaracaoCaracteristicasMateriais : Bool -- b)
  atestacaoRevisaoLinguisticaCientifica : Bool -- c)
  pagamentoEfectuado : Bool -- d)

/-- Source: Lei 47/2006 [corpo] art. 10 n.º 4 (vigor 1900-01-01). An application is admissible iff a) to d) all hold. -/
def candidaturaAdmissivel (c : Candidatura) : Bool :=
  c.desenvolvidoParaBasicoSecundario && c.declaracaoCaracteristicasMateriais &&
    c.atestacaoRevisaoLinguisticaCientifica && c.pagamentoEfectuado

/-- Source: Lei 47/2006 [corpo] art. 10 n.º 6 (vigor 1900-01-01). The whole evaluation lasts at most 12 weeks from the
communication of acceptance. -/
def avaliacaoNoPrazo (comunicacaoAceitacao fimAvaliacao : Date) : Bool :=
  decide (fimAvaliacao ≤ comunicacaoAceitacao.addDays (12 * 7))

/-! ## Art. 16 and 21: adoption and promotion windows (weeks relative to the 3rd term) -/

/-- Source: Lei 47/2006 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Adoption runs four weeks from the 2nd week of the
3rd term of the preceding school year: weeks 2 to 5. -/
def semanaDeAdopcao (w : Int) : Bool := decide (2 ≤ w ∧ w ≤ 5)

/-- Source: Lei 47/2006 [corpo] art. 16 n.º 2 (vigor 1900-01-01). An adoption decision is valid when taken by the
coordination organ, reasoned, recorded in the Ministry grids, and within the n.º 3 window. -/
def adopcaoValida (pelaOrgaoCoordenacao fundamentada registadaEmGrelhas : Bool) (semana : Int) : Bool :=
  pelaOrgaoCoordenacao && fundamentada && registadaEmGrelhas && semanaDeAdopcao semana

/-- Source: Lei 47/2006 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Promotion inside schools lasts at most two weeks and
ends no later than the end of the 1st week of the 3rd term (weeks `inicio..fim`, inclusive). -/
def promocaoNoPeriodo (inicio fim : Int) : Bool :=
  decide (inicio ≤ fim ∧ fim - inicio + 1 ≤ 2 ∧ fim ≤ 1)

/-- Target of a promotional activity. -/
inductive Destinatario
  | orgaoCompetente
  | professorIndividual
  | professoresColectivo
  | outro
  deriving DecidableEq, Repr

def Destinatario.saoProfessores : Destinatario → Bool
  | .professorIndividual | .professoresColectivo => true
  | _ => false

/-- Source: Lei 47/2006 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Banned: promotion aimed at teachers that may condition
the adoption decision (an offer of textbooks or other resources being one instance). -/
def promocaoProibidaN3 (d : Destinatario) (susceptivelCondicionar ofertaManuais : Bool) : Bool :=
  d.saoProfessores && (susceptivelCondicionar || ofertaManuais)

/-- Source: Lei 47/2006 [corpo] art. 21 n.ºs 1, 3 (vigor 1900-01-01). A promotion is lawful iff it is within the window,
directed to the adopting organ and not a banned teacher-targeted activity. -/
def promocaoLicita (inicio fim : Int) (d : Destinatario) (susceptivelCondicionar ofertaManuais : Bool) : Bool :=
  promocaoNoPeriodo inicio fim && d == .orgaoCompetente &&
    !promocaoProibidaN3 d susceptivelCondicionar ofertaManuais

theorem promotion_ends_before_adoption (i f a : Int) (hp : promocaoNoPeriodo i f = true)
    (ha : semanaDeAdopcao a = true) : f < a := by
  simp [promocaoNoPeriodo, semanaDeAdopcao] at hp ha
  omega

/-! ## Art. 30: contraordenações -/

inductive Gravidade | leve | grave
  deriving DecidableEq, Repr

/-- Facts of a case relevant to art. 30. -/
structure Factos where
  violaArt22 : Bool                       -- n.º 1 (ban of art. 22)
  incumpreDeclaracaoMateriais : Bool      -- n.º 2 a)
  atestacaoFalsa : Bool                   -- n.º 2 b)
  semPrecoNaCapa : Bool                   -- n.º 2 c)
  precoMaximoViolado : Bool               -- n.º 2 d)
  promocaoSemanas : Option (Int × Int)     -- n.º 2 e): weeks of in-school promotion, if any
  promocaoAProfessorIndividual : Bool     -- n.º 2 f)
  susceptivelCondicionar : Bool           -- n.º 2 f)

/-- Source: Lei 47/2006 [corpo] art. 22 (vigor 1900-01-01). Ban on Ministry of Education staff promoting textbooks
inside schools (used as the art. 30 n.º 1 predicate). -/
def violacaoArt22 (pessoalDoME promoveDentroDaEscola : Bool) : Bool := pessoalDoME && promoveDentroDaEscola

/-- Source: Lei 47/2006 [corpo] art. 30 n.º 2 e) (vigor 1900-01-01). Promotion longer than two weeks or after the end
of the 1st week of the 3rd term. -/
def infraccaoPromocaoForaDoPeriodo (inicio fim : Int) : Bool :=
  decide (fim - inicio + 1 > 2 ∨ fim > 1)

/-- Source: Lei 47/2006 [corpo] art. 30 n.ºs 1, 2 (vigor 2021-07-28). Gravest economic contraordenação class
committed, if any: n.º 2 offences are grave, the n.º 1 offence is leve. -/
def gravidade (x : Factos) : Option Gravidade :=
  let promoE := match x.promocaoSemanas with
    | some (i, f) => infraccaoPromocaoForaDoPeriodo i f
    | none => false
  if x.incumpreDeclaracaoMateriais || x.atestacaoFalsa || x.semPrecoNaCapa || x.precoMaximoViolado || promoE ||
      (x.promocaoAProfessorIndividual && x.susceptivelCondicionar) then some .grave
  else if x.violaArt22 then some .leve
  else none

/-- Source: Lei 47/2006 [corpo] art. 30 n.º 4 (vigor 2021-07-28). Attempt and negligence are punishable: the offence
class does not depend on intent or completion. -/
def punivel (x : Factos) (_tentativa _negligencia : Bool) : Bool := (gravidade x).isSome

/-- For well-formed intervals, the art. 30 n.º 2 e) offence is exactly the breach of the art. 21 n.º 1 window. -/
theorem art30e_matches_art21 (i f : Int) (h : i ≤ f) :
    infraccaoPromocaoForaDoPeriodo i f = !promocaoNoPeriodo i f := by
  unfold infraccaoPromocaoForaDoPeriodo promocaoNoPeriodo
  by_cases h1 : f - i + 1 > 2 ∨ f > 1
  · have : ¬ (i ≤ f ∧ f - i + 1 ≤ 2 ∧ f ≤ 1) := by omega
    simp [h1, this]
  · have : (i ≤ f ∧ f - i + 1 ≤ 2 ∧ f ≤ 1) := by omega
    simp [h1, this]

/-- Teacher-group promotion banned by art. 21 n.º 3 does not match art. 30 n.º 2 f) (individual teacher only). -/
theorem art21_ban_wider_than_art30f :
    promocaoProibidaN3 .professoresColectivo true false = true ∧
    gravidade { violaArt22 := false, incumpreDeclaracaoMateriais := false, atestacaoFalsa := false,
                semPrecoNaCapa := false, precoMaximoViolado := false, promocaoSemanas := some (0, 1),
                promocaoAProfessorIndividual := false, susceptivelCondicionar := true } = none := by
  decide

/-! ## Art. 32: proceeds of coimas -/

/-- Source: Lei 47/2006 [corpo] art. 32 (vigor 1900-01-01). Shares in milli-percent: State, DGIDC, instructing service. -/
def quotaEstado : Rate := 60000
def quotaDGIDC : Rate := 20000
def quotaServicoInstrutor : Rate := 20000

/-- Source: Lei 47/2006 [corpo] art. 32 (vigor 1900-01-01). Split of a coima (cents): the 20 % shares rounded down,
the State takes the rest. Returns (State, DGIDC, instructing service). -/
def repartirCoima (c : Cents) : Cents × Cents × Cents :=
  let dgidc := c * quotaDGIDC / 100000
  let servico := c * quotaServicoInstrutor / 100000
  (c - dgidc - servico, dgidc, servico)

theorem quotas_somam_100 : quotaEstado + quotaDGIDC + quotaServicoInstrutor = 100000 := by decide

theorem repartir_conserva (c : Cents) :
    (repartirCoima c).1 + (repartirCoima c).2.1 + (repartirCoima c).2.2 = c := by
  simp only [repartirCoima, quotaDGIDC, quotaServicoInstrutor]; unfold Cents at *; omega

/-- The State never receives less than its 60 %. -/
theorem estado_recebe_pelo_menos_60 (c : Cents) :
    c * quotaEstado ≤ (repartirCoima c).1 * 100000 := by
  simp only [repartirCoima, quotaEstado, quotaDGIDC, quotaServicoInstrutor]
  unfold Cents at *
  omega

end Law.Acts.Lei_47_2006.P007
