import Law.Common

/-!
# Estatuto da Carreira Docente as republished by DL 1/98 (anexo): duties, medical selection, zone staff,
# probation, service time, evaluation, bonuses, overtime, mobility, holidays, absences

## Articles formalized
ECD arts. 10 (n.ºs 3 and 4: short absences and notice), 23, 27 (n.º 2), 28, 32, 37, 46, 47, 49, 50, 53, 54, 55, 56,
57, 61, 69, 87, 88, 89, 93, 94, 95, 102. Nothing in the batch is triaged.

## Modelling choices and readings
* The text is the annex of DL 1/98 as held in the DB (vigor shown as 1900-01-01). It is formalized as written; whether
  later amendments of the statute replaced it is not decided here.
* Time limits ("10 dias úteis", "20 dias", "30 dias") are compared with an elapsed count supplied by the caller in the
  same unit; how days are counted (CPA rules, closed days) is outside this batch.
* Judgment matters (conveniência de serviço, motivos atendíveis, interesse do docente, acordo) are `Bool` inputs.
* Art. 10 n.º 2 (list of duties) is open-textured; only alínea m), read with n.ºs 3 and 4, is encoded.
* Art. 32 n.º 4: contracted service of at least one school year, if rated Satisfaz, counts towards probation up to
  two lective years. Since probation lasts one year (n.º 1), the two-year ceiling never bites
  (`contrato_um_ano_basta`); noted, not a finding.
* Art. 54: n.º 1 requires the minimum year "no escalão seguinte", n.º 2 "no escalão em que se encontre à data da
  aquisição"; the record keeps which escalão the minimum stay refers to.
* Art. 57 n.º 4 grants "a bonificação de um ano" for four lective years; the three-year ceiling only makes sense if the
  bonus repeats for each further four years, which is the reading encoded.
* Art. 87 n.º 2: "número inteiro correspondente a dois dias e meio por mês completo" is read as the integer part of
  2,5 × months (`feriasContratado`); the reading that rounds 2,5 × months up (`feriasContratadoArredondaCima`) differs
  for one month (`leituras_ferias_diferem`). "Arredondado para a unidade imediatamente superior" is read as ceiling.
* Art. 94 n.º 2: a day of absence is weekly lective hours / 5; a count of absent hours is converted with integer
  division (whole days), the remainder carrying on under n.º 3.
* Art. 102 n.º 4 refers to art. 94 "n.os 1 e 3", not n.º 2, although n.º 2 is what turns hours into days; the
  conversion of n.º 2 is used (drafting note, not a finding).
* Art. 61 gives rates only for "trabalho extraordinário diurno"; night overtime is not covered by this article.

## Findings
None.

## Other results
* `curta_duracao_e_substituicao_particao`: in pre-school and basic education the short absences of art. 10 n.º 3 and
  the absences that art. 27 n.º 2 b) sends to zone staff split all absences exactly, with no gap or overlap.
* `bonificacao_doutor_independente_do_caminho`: licenciado → mestre → doutor gives the same 6 years as
  licenciado → doutor directly (art. 54).
* `bonificacao_funcoes_teto`: art. 57 n.º 4 bonus reaches its ceiling of 3 years after 12 lective years.
* `interrupcoes_minimo_tres`: reaching the 30 days of art. 93 n.º 1 needs at least three periods.
* `faltas_ferias_degrau`: once four days are reached under art. 102 n.º 4, a single lective hour costs a full day.
-/

namespace Law.Acts.DL_1_1998.P013

/-- Levels of education used by the statute. -/
inductive Nivel where
  | preEscolar | ciclo1 | ciclo2 | ciclo3 | secundario
  deriving DecidableEq, Repr

/-! ### Art. 10 n.ºs 2 m), 3, 4 -/

/-- Source: DL 1/1998 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Ceiling, in lective days, of a short absence
(5 in pre-school and 1st cycle, 10 in 2nd and 3rd cycles); `none` for secondary, where alínea m) does not apply. -/
def limiteCurtaDuracao : Nivel → Option Nat
  | .preEscolar | .ciclo1 => some 5
  | .ciclo2 | .ciclo3 => some 10
  | .secundario => none

/-- Source: DL 1/1998 [anexo] art. 10 n.º 2 m) (vigor 1900-01-01). An unforeseen absence of `dias` lective days is
covered by the duty of accompanying activities iff it is short under n.º 3. -/
def ausenciaCurtaDuracao (n : Nivel) (dias : Nat) : Bool :=
  match limiteCurtaDuracao n with
  | some l => dias ≤ l
  | none => false

/-- Source: DL 1/1998 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The teacher must be warned at least on the day before
the activities start (day numbers). -/
def avisoAtempado (diaAviso diaInicio : Nat) : Bool := diaAviso + 1 ≤ diaInicio

/-! ### Art. 23 -/

/-- Source: DL 1/1998 [anexo] art. 23 n.ºs 2 e 3 (vigor 1900-01-01). The selection exam is always eliminatory, and an
appeal has no suspensive effect: failure excludes regardless of any pending appeal. -/
def excluidoPorExameMedico (apto : Bool) (_recursoPendente : Bool) : Bool := !apto

/-- Source: DL 1/1998 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Appeal to the regional medical board within 10 working
days; the appellant bears the costs. -/
def recursoJuntaTempestivo (diasUteisDecorridos : Nat) : Bool := diasUteisDecorridos ≤ 10

inductive Parte where | recorrente | administracao deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Who bears the costs of the appeal. -/
def encargosRecurso : Parte := .recorrente

theorem recurso_nao_suspende (r : Bool) : excluidoPorExameMedico false r = true := rfl

/-! ### Art. 27 n.º 2 -/

/-- Source: DL 1/1998 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Whether zone staff replace an absent teacher: annual
absence (a); temporary absence over 5 or 10 lective days by level (b); any temporary absence in secondary (c). -/
def substituicaoQZP (n : Nivel) (anual : Bool) (dias : Nat) : Bool :=
  anual ||
  match n with
  | .preEscolar | .ciclo1 => dias > 5
  | .ciclo2 | .ciclo3 => dias > 10
  | .secundario => true

/-- In basic and pre-school education every non-annual absence is either short (art. 10) or replaced (art. 27). -/
theorem curta_duracao_e_substituicao_particao (n : Nivel) (h : n ≠ .secundario) (d : Nat) :
    ausenciaCurtaDuracao n d = !substituicaoQZP n false d := by
  cases n <;> simp only [ausenciaCurtaDuracao, limiteCurtaDuracao, substituicaoQZP, Bool.false_or] <;>
    first | exact absurd rfl h | (by_cases hd : d ≤ 5 <;> by_cases he : d ≤ 10 <;> simp [hd, he] <;> omega)

/-! ### Art. 28 -/

inductive Autor where | despachoConjuntoFinancasEducacao | despachoMinistroEducacao deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Who revises the staff tables: joint order if the
revision increases the global totals, Minister of Education alone otherwise. -/
def autorRevisaoQuadros (aumentaTotais : Bool) : Autor :=
  if aumentaTotais then .despachoConjuntoFinancasEducacao else .despachoMinistroEducacao

/-- Source: DL 1/1998 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Systematic use of contracted teachers for more than
four years indicates the need for revision. -/
def indicadorRevisao (sistematico : Bool) (anosContratados : Nat) : Bool := sistematico && anosContratados > 4

/-! ### Art. 32 -/

/-- Source: DL 1/1998 [anexo] art. 32 n.ºs 1 e 3 (vigor 1900-01-01). Probation lasts one year (the first year of the
entry step). -/
def duracaoProbatorio : Nat := 1

/-- Source: DL 1/1998 [anexo] art. 32 n.º 4 (vigor 1900-01-01). Years of contracted service counted towards probation:
only if at least one school year, rated Satisfaz, up to two lective years. -/
def tempoContratoContado (qualificado satisfaz : Bool) (anosContrato : Nat) : Nat :=
  if qualificado && satisfaz && anosContrato ≥ 1 then min anosContrato 2 else 0

/-- Source: DL 1/1998 [anexo] art. 32 n.ºs 1 e 4 (vigor 1900-01-01). Probation is completed when counted contracted
time plus time served in probation reaches one year. -/
def probatorioConcluido (qualificado satisfaz : Bool) (anosContrato anosEmProbatorio : Nat) : Bool :=
  tempoContratoContado qualificado satisfaz anosContrato + anosEmProbatorio ≥ duracaoProbatorio

theorem contrato_um_ano_basta (a : Nat) (h : a ≥ 1) :
    probatorioConcluido true true a 0 = true := by
  simp only [probatorioConcluido, tempoContratoContado, duracaoProbatorio, Bool.true_and,
    decide_eq_true h, if_true]
  simp; omega

/-- Source: DL 1/1998 [anexo] art. 32 n.º 5 (vigor 1900-01-01). For teachers with "habilitação própria" provisionally
appointed, service until acquiring the professional qualification counts as probation if rated Satisfaz. -/
def tempoHabilitacaoPropriaContado (satisfaz : Bool) (anosAteHabilitacao : Nat) : Nat :=
  if satisfaz then anosAteHabilitacao else 0

/-- Source: DL 1/1998 [anexo] art. 32 n.º 6 (vigor 1900-01-01). After Não satisfaz at the end of probation the teacher is
dismissed and may neither apply nor be contracted for two school years. -/
structure EfeitoNaoSatisfaz where
  exonerado : Bool
  podeCandidatarOuSerContratado : Bool
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 32 n.º 6 (vigor 1900-01-01). Effect, `anos` school years after the rating. -/
def efeitoFimProbatorio (naoSatisfaz : Bool) (anos : Nat) : EfeitoNaoSatisfaz :=
  if naoSatisfaz then ⟨true, anos ≥ 2⟩ else ⟨false, true⟩

/-! ### Art. 37 -/

inductive Periodo where
  | servico | licencaSV90 | licencaSVAno | licencaConjuge | licencaSVLonga | perdaAntiguidade
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 37 (vigor 1900-01-01). Periods not counted as effective service for progression. -/
def excluidoProgressao : Periodo → Bool
  | .servico => false
  | _ => true

/-- Source: DL 1/1998 [anexo] art. 37 (vigor 1900-01-01). Days of service counted for progression. -/
def tempoProgressao (ps : List (Periodo × Nat)) : Nat :=
  ((ps.filter fun p => !excluidoProgressao p.1).map Prod.snd).foldr (· + ·) 0

/-! ### Arts. 46, 47, 50, 53 (evaluation) -/

/-- Source: DL 1/1998 [anexo] art. 46 n.ºs 1 e 2 (vigor 1900-01-01). The third member is the one designated by the
teacher, or, if none is designated, one co-opted by the other two; the commission works either way. -/
def terceiroMembro {α : Type} (designadoPeloDocente : Option α) (cooptado : α) : α :=
  designadoPeloDocente.getD cooptado

/-- Source: DL 1/1998 [anexo] art. 46 n.º 3 (vigor 1900-01-01). Appeal to the regional director within 30 days. -/
def recursoComissaoTempestivo (dias : Nat) : Bool := dias ≤ 30

/-- Source: DL 1/1998 [anexo] art. 47 n.º 2 (vigor 1900-01-01). Written complaint against Não satisfaz within 20 days
of the written notice. -/
def reclamacaoTempestiva (dias : Nat) : Bool := dias ≤ 20

/-- Source: DL 1/1998 [anexo] art. 47 n.º 3 (vigor 1900-01-01). The commission decides within 10 days of receipt. -/
def decisaoReclamacaoTempestiva (dias : Nat) : Bool := dias ≤ 10

/-- Source: DL 1/1998 [anexo] art. 47 n.º 4 (vigor 1900-01-01). Appeal to the Minister within 30 days. -/
def recursoReclamacaoTempestivo (dias : Nat) : Bool := dias ≤ 30

/-- Source: DL 1/1998 [anexo] art. 50 n.º 5 (vigor 1900-01-01). Appeal against extraordinary evaluation within 30 days. -/
def recursoExtraordinariaTempestivo (dias : Nat) : Bool := dias ≤ 30

/-- Source: DL 1/1998 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Appeal against the decision of n.º 1 within 30 days. -/
def recursoArt53Tempestivo (dias : Nat) : Bool := dias ≤ 30

inductive Mencao where | naoSatisfaz | satisfaz | bom | muitoBom deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Who may request extraordinary evaluation: a Bom rating,
15 years of effective teaching service, and no Não satisfaz ever. -/
def podeRequererExtraordinaria (temBom : Bool) (anosServico : Nat) (algumaNaoSatisfaz : Bool) : Bool :=
  temBom && anosServico ≥ 15 && !algumaNaoSatisfaz

/-- Source: DL 1/1998 [anexo] art. 50 n.ºs 2 e 3 (vigor 1900-01-01). Result is Bom or Muito bom; Muito bom gives two
years of bonus service for progression. -/
def bonificacaoExtraordinaria (m : Mencao) : Nat := if m = .muitoBom then 2 else 0

/-- Source: DL 1/1998 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Admissible results of extraordinary evaluation. -/
def resultadoExtraordinariaValido (m : Mencao) : Bool := m = .bom || m = .muitoBom

/-! ### Arts. 54 to 57 (qualifications) -/

inductive Grau where | licenciatura | mestrado | doutoramento deriving DecidableEq, Repr

inductive EscalaoMinimo where | seguinte | actual deriving DecidableEq, Repr

structure Bonificacao where
  anos : Nat
  umAnoNoEscalao : EscalaoMinimo
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 54 n.ºs 1 a 3 (vigor 1900-01-01). Bonus for a career teacher (professionally qualified
or exempted) acquiring a relevant master's or doctorate: master after licenciatura 4 years (one year in the next step);
doctorate after licenciatura 6 or after master 2 years (one year in the current step). -/
def bonificacaoGrau : Grau → Grau → Option Bonificacao
  | .licenciatura, .mestrado => some ⟨4, .seguinte⟩
  | .licenciatura, .doutoramento => some ⟨6, .actual⟩
  | .mestrado, .doutoramento => some ⟨2, .actual⟩
  | _, _ => none

theorem bonificacao_doutor_independente_do_caminho :
    ((bonificacaoGrau .licenciatura .mestrado).map (·.anos)).getD 0 +
      ((bonificacaoGrau .mestrado .doutoramento).map (·.anos)).getD 0 =
    ((bonificacaoGrau .licenciatura .doutoramento).map (·.anos)).getD 0 := by decide

/-- Source: DL 1/1998 [anexo] art. 55 n.ºs 1 e 3 (vigor 1900-01-01). A career teacher acquiring a relevant licenciatura
(or a DESE under LBSE art. 13 n.ºs 4 and 6) moves to the step they would hold had they entered with that degree
(`escalaoComLicenciatura`, a parameter), and must serve one full year there. -/
def escalaoAposLicenciatura (relevante : Bool) (escalaoActual escalaoComLicenciatura : Nat) : Nat × Nat :=
  if relevante then (escalaoComLicenciatura, 1) else (escalaoActual, 0)

inductive AreaFuncoes where
  | educacaoEspecial | administracaoEscolar | administracaoEducacional | animacaoSocioCultural
  | educacaoAdultos | orientacaoEducativa | supervisaoPedagogica | gestaoAnimacaoFormacao
  | comunicacaoEducacional | inspeccao
  deriving DecidableEq, Repr

inductive Formacao where
  | licenciatura | dese | cursoEspecializado | mestrado | doutoramento
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 56 n.ºs 1 e 2 (vigor 1900-01-01). Qualification for other educational functions: a
career teacher completing with success any listed course or degree in one of the ten areas (the `AreaFuncoes` type
lists exactly the areas of n.º 1). -/
def qualificadoOutrasFuncoes (integradoCarreira aproveitamento : Bool) (_f : Formacao) (_a : AreaFuncoes) : Bool :=
  integradoCarreira && aproveitamento

/-- Source: DL 1/1998 [anexo] art. 56 n.º 3 (vigor 1900-01-01). A licenciatura or DESE in such an area moves the teacher
to the step of entry with licenciatura, with one full year there; other qualifications do not move the step. -/
def escalaoAposQualificacao (f : Formacao) (escalaoActual escalaoComLicenciatura : Nat) : Nat × Nat :=
  escalaoAposLicenciatura (f = .licenciatura || f = .dese) escalaoActual escalaoComLicenciatura

/-- Source: DL 1/1998 [anexo] art. 57 n.ºs 1 e 2 (vigor 1900-01-01). A qualified teacher elected or designated must
serve unless excused by ministerial order; refusing yields Não satisfaz at the next evaluation. -/
def mencaoForcadaPorRecusa (qualificado eleitoOuDesignado escusado recusou : Bool) : Option Mencao :=
  if qualificado && eleitoOuDesignado && !escusado && recusou then some .naoSatisfaz else none

/-- Source: DL 1/1998 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Management posts involving authority are reserved to
Portuguese nationals. -/
def podeExercerCargoAutoridade (envolveAutoridade portugues : Bool) : Bool := !envolveAutoridade || portugues

/-- Source: DL 1/1998 [anexo] art. 57 n.º 4 (vigor 1900-01-01). One year of bonus per four lective years (consecutive or
not) of other educational functions, at most three years. -/
def bonificacaoOutrasFuncoes (anosLectivos : Nat) : Nat := min (anosLectivos / 4) 3

theorem bonificacao_funcoes_teto (n : Nat) :
    bonificacaoOutrasFuncoes n ≤ 3 ∧ (n ≥ 12 → bonificacaoOutrasFuncoes n = 3) := by
  unfold bonificacaoOutrasFuncoes; omega

/-! ### Art. 61 -/

/-- Source: DL 1/1998 [anexo] art. 61 (vigor 1900-01-01). Supplement over the normal hourly pay `r` (cents) for `h`
weekly daytime overtime hours: 25 % for the first hour, 50 % for the others (units 10⁻⁵ cent). -/
def acrescimoExtraordinario (r : Cents) (h : Nat) : Int :=
  scaled r 25000 * (min h 1 : Nat) + scaled r 50000 * (h - 1 : Nat)

theorem acrescimo_formula (r : Cents) (h : Nat) (hh : h ≥ 1) :
    acrescimoExtraordinario r h = r * (50000 * h - 25000) := by
  unfold acrescimoExtraordinario scaled Cents at *
  have h1 : min h 1 = 1 := by omega
  have h2 : ((h - 1 : Nat) : Int) = (h : Int) - 1 := by omega
  rw [h1, h2]
  simp only [Int.natCast_one, Int.mul_one, Int.mul_sub]
  rw [Int.mul_assoc, Int.mul_comm 50000 (h : Int), ← Int.mul_assoc]
  generalize r * (h : Int) = x
  omega

/-! ### Art. 69 -/

/-- Source: DL 1/1998 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Requisition/secondment periods last two school years. -/
def duracaoPeriodoMobilidade : Nat := 2

/-- Source: DL 1/1998 [anexo] art. 69 n.ºs 1 e 3 (vigor 1900-01-01). After `k` successive renewals of the initial
period, total years away; a vacancy opens when that exceeds four years. -/
def abreVaga (renovacoes : Nat) : Bool := duracaoPeriodoMobilidade * (renovacoes + 1) > 4

theorem vaga_na_segunda_renovacao (k : Nat) : abreVaga k = true ↔ k ≥ 2 := by
  simp [abreVaga, duracaoPeriodoMobilidade]; omega

/-- Source: DL 1/1998 [anexo] art. 69 n.º 2 (vigor 1900-01-01). It may end at any time for service convenience or on a
reasoned request of the teacher. -/
def podeCessarMobilidade (conveniencia requerimentoFundamentado : Bool) : Bool :=
  conveniencia || requerimentoFundamentado

/-! ### Arts. 87 to 89 (holidays) -/

/-- Source: DL 1/1998 [anexo] art. 87 n.º 3 (vigor 1900-01-01). A month counts as complete if more than 15 days were
served; argument is the list of days served in each month up to 31 August. -/
def mesesCompletos (dias : List Nat) : Nat := (dias.filter (· > 15)).length

/-- Source: DL 1/1998 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Holiday days of a contracted teacher in service at the
end of the lective year with less than one year of teaching: ⌈⌊2,5 × months⌋ × 0,733⌉ (integer-part reading). -/
def feriasContratado (meses : Nat) : Nat := ((5 * meses / 2) * 733 + 999) / 1000

/-- Source: DL 1/1998 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Alternative reading rounding 2,5 × months up first. -/
def feriasContratadoArredondaCima (meses : Nat) : Nat := (((5 * meses + 1) / 2) * 733 + 999) / 1000

/-- Source: DL 1/1998 [anexo] art. 87 n.ºs 1 e 2 (vigor 1900-01-01). Applicability of the special formula of n.º 2. -/
def aplicaFormulaContratado (contratado emServicoFimAno : Bool) (mesesDocencia : Nat) : Bool :=
  contratado && emServicoFimAno && mesesDocencia < 12

theorem leituras_ferias_diferem :
    feriasContratado 1 = 2 ∧ feriasContratadoArredondaCima 1 = 3 := by decide

theorem ferias_doze_meses : feriasContratado 12 = 22 := by decide

/-- Source: DL 1/1998 [anexo] art. 88 n.ºs 1 e 2 (vigor 1900-01-01). Holidays fall between two lective years, in one
period or two, one of the two lasting at least 8 consecutive working days (lengths in working days). -/
def marcacaoFeriasValida (entreAnosLectivos : Bool) (periodos : List Nat) : Bool :=
  entreAnosLectivos &&
  match periodos with
  | [_] => true
  | [a, b] => a ≥ 8 || b ≥ 8
  | _ => false

/-- Source: DL 1/1998 [anexo] art. 89 (vigor 1900-01-01). Carrying holidays into the next calendar year: for service
convenience or teacher interest, with management agreement, up to 30 working days in total. -/
def acumulacaoFeriasValida (conveniencia interesse acordo : Bool) (diasUteisTotais : Nat) : Bool :=
  (conveniencia || interesse) && acordo && diasUteisTotais ≤ 30

/-! ### Art. 93 -/

/-- Source: DL 1/1998 [anexo] art. 93 n.ºs 1 e 2 (vigor 1900-01-01). Interruptions of teaching activity: at most 30
days per school year in total, each at most 10 days. -/
def interrupcoesValidas (ps : List Nat) : Bool := ps.all (· ≤ 10) && ps.foldr (· + ·) 0 ≤ 30

theorem soma_le_dez_vezes (ps : List Nat) (h : ps.all (· ≤ 10) = true) :
    ps.foldr (· + ·) 0 ≤ 10 * ps.length := by
  induction ps with
  | nil => simp
  | cons a t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.foldr_cons, List.length_cons]
    have := ih h.2; omega

theorem interrupcoes_minimo_tres (ps : List Nat) (h : interrupcoesValidas ps = true)
    (h30 : ps.foldr (· + ·) 0 = 30) : ps.length ≥ 3 := by
  simp only [interrupcoesValidas, Bool.and_eq_true] at h
  have := soma_le_dez_vezes ps h.1; omega

/-! ### Arts. 94, 95, 102 (absences) -/

/-- Source: DL 1/1998 [anexo] art. 94 n.ºs 2 e 3 (vigor 1900-01-01). Whole days of absence from `horas` absent hours
accumulated in the lective year, a day being weekly lective hours / 5. -/
def diasFalta (horasSemanais horas : Nat) : Nat := horas * 5 / horasSemanais

theorem dia_de_falta (w : Nat) (hw : w > 0) (h5 : w % 5 = 0) : diasFalta w (w / 5) = 1 := by
  unfold diasFalta
  have : w / 5 * 5 = w := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero h5)
  rw [this, Nat.div_self hw]

inductive Ausencia where | exames | reuniaoAvaliacao | outraReuniaoPedagogica deriving DecidableEq, Repr

inductive Desconto where | dias (n : Nat) | temposLectivos (n : Nat) deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 95 n.ºs 1 e 2 (vigor 1900-01-01). Exams and pupil-evaluation meetings: one day;
other pedagogical meetings: two lective periods. -/
def descontoAusencia : Ausencia → Desconto
  | .exames | .reuniaoAvaliacao => .dias 1
  | .outraReuniaoPedagogica => .temposLectivos 2

/-- Source: DL 1/1998 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Up to 12 working days per year on account of holidays. -/
def faltasFeriasPermitidas (diasNoAno : Nat) : Bool := diasNoAno ≤ 12

/-- Source: DL 1/1998 [anexo] art. 102 n.ºs 2 e 3 (vigor 1900-01-01). More than two days in a month on bridge days needs
written authorisation requested at least five days ahead, refusable for service convenience. -/
def faltaPonteAdmitida (diasPonteNoMes antecedencia : Nat) (autorizado : Bool) : Bool :=
  diasPonteNoMes ≤ 2 || (antecedencia ≥ 5 && autorizado)

/-- State for art. 102 n.º 4: hours counted proportionally and whole days charged after the four-day limit. -/
structure EstadoFaltas where
  horas : Nat
  diasInteiros : Nat
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 102 n.º 4 (vigor 1900-01-01). Days charged so far. -/
def diasDescontados (w : Nat) (s : EstadoFaltas) : Nat := diasFalta w s.horas + s.diasInteiros

/-- Source: DL 1/1998 [anexo] art. 102 n.º 4 (vigor 1900-01-01). A partial absence of `h` lective hours: computed under
art. 94 until four days are reached, then counted as a full day. -/
def registarFalta (w : Nat) (s : EstadoFaltas) (h : Nat) : EstadoFaltas :=
  if diasDescontados w s ≥ 4 then { s with diasInteiros := s.diasInteiros + 1 }
  else { s with horas := s.horas + h }

theorem faltas_ferias_degrau (w : Nat) (s : EstadoFaltas) (h4 : diasDescontados w s ≥ 4) (h : Nat) :
    diasDescontados w (registarFalta w s h) = diasDescontados w s + 1 := by
  have h4' : 4 ≤ diasFalta w s.horas + s.diasInteiros := h4
  simp only [registarFalta, diasDescontados, h4', if_true]; omega

inductive Vinculo where | quadroDefinitivo | contratado deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 102 n.ºs 5 e 6 (vigor 1900-01-01). Holiday years from which these absences may be
deducted: same or next year at the option of a permanent teacher; same year only for a contracted teacher. -/
def anosDesconto : Vinculo → List Nat
  | .quadroDefinitivo => [0, 1]
  | .contratado => [0]

end Law.Acts.DL_1_1998.P013
