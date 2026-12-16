import Law.Common

/-!
# Estatuto da Carreira Docente (DL 41/2012, anexo): absences on account of holidays, unpaid leave,
# sabbatical, training dispensations, equiparação a bolseiro

## Articles formalized
ECD (anexo) arts. 102, 105, 106, 107, 108, 109, 110. Art. 134 (conselho científico para a avaliação de professores)
is triaged as organisational.

## Modelling choices and readings
* The text is the annex as held in the DB (vigor shown as 1900-01-01) and is formalized as written.
* Judgment matters and facts outside the text ("comprovadamente possível", "comprovadamente inviável ou insuficiente",
  conditions of the portarias, vacancies, school-year dates) are `Bool`/`Date` inputs.
* Art. 102 n.º 4 points to art. 94 n.º 5 (read from the DB): a day of absence is the weekly registered service
  divided by five. Absence and weekly service are given in the same unit; whole days are `absence * 5 / weekly`
  (integer division, the remainder carries over), so a weekly load not divisible by five is not truncated first.
  After the four-day limit each further partial absence is one full day (`faltas_ferias_degrau`).
* Art. 102 n.º 1: one day per month with a yearly cap of seven; the cap binds from the eighth month
  (`teto_anual_atinge_em_sete_meses`).
* Art. 105 n.º 3 "no prazo de três anos" is counted from the end of the previous leave, as calendar years (same
  month/day three years later). Read so, n.º 3 already implies the "em cada ano civil" of n.º 1
  (`prazo_tres_anos_implica_ano_civil`): a redundancy, not a finding.
* Art. 107 n.º 4: to return in the school year starting in September of year `Y`, the "ano lectivo anterior" starts in
  September of `Y - 1`, so the deadline is 30 September of `Y - 1`, eleven months before the return
  (`prazo_regresso_antecede`).
* Art. 109 n.º 2 ("preferencialmente na componente não lectiva") is a preference, not a condition: it is not encoded
  as a bar. Art. 109 n.º 5 (five consecutive or eight interpolated working days) is read as covering every dispensation
  of the article; a year's dispensation is described by its total days and whether they are consecutive.
* Art. 110 n.º 2: "é deduzido em 50 % na redução de tempo de serviço prevista no artigo 54.º" is read as: half the
  maximum bolseiro period is subtracted from the art. 54 reduction (which, in the DB, is one year for a master's
  and two for a doctorate), floored at zero. Months are the unit. A bolseiro period of four years absorbs the whole
  doctorate reduction (`bolseiro_absorve_reducao_doutor`).
* Art. 110 n.º 3: school years are indexed by the calendar year in which they start; a bolseiro period occupies
  school years `[ini, fim)`; "dois anos escolares de intervalo" means at least two whole school years strictly between.
* Arts. 108 and 110 n.º 1 leave conditions to portarias and to DL 272/88 and DL 282/89 (not read here): only the
  conditions stated in the articles themselves are encoded, plus a `Bool` for the delegated ones.

## Findings
None.

## Left out
Art. 108 n.º 2 (purpose of the sabbatical) is descriptive. Art. 134 is organisational (triaged).
-/

namespace Law.Acts.DL_41_2012.P014

open Law

/-! ### Art. 102 — faltas por conta do período de férias -/

/-- Source: DL 41/2012 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Yearly cap of working days of absence on account
of holidays. -/
def tetoAnualFaltasFerias : Nat := 7

/-- Source: DL 41/2012 [anexo] art. 102 n.º 1 (vigor 1900-01-01). A new day may be taken in a month if no such day was
taken that month and fewer than seven were taken this year. -/
def podeFaltarPorContaFerias (diasNoMes diasNoAno : Nat) : Bool :=
  diasNoMes == 0 && diasNoAno < tetoAnualFaltasFerias

/-- Maximum days reachable after `m` months taking one day per month (art. 102 n.º 1). -/
def maxDiasAposMeses (m : Nat) : Nat := min m tetoAnualFaltasFerias

theorem teto_anual_atinge_em_sete_meses (m : Nat) (h : 7 ≤ m) : maxDiasAposMeses m = 7 := by
  simp only [maxDiasAposMeses, tetoAnualFaltasFerias]; omega

/-- Source: DL 41/2012 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Holiday years (offset from the year of the absence)
from which the absence may be deducted: only the same year for a probationary teacher; otherwise the article sets no
restriction and the caller's general rule applies (`none`). -/
def anosDescontoFaltasFerias (periodoProbatorio : Bool) : Option (List Nat) :=
  if periodoProbatorio then some [0] else none

/-- How the request for art. 102 was made. -/
inductive PedidoFalta where
  /-- Written request made `diasUteisAntecedencia` working days in advance. -/
  | escrito (diasUteisAntecedencia : Nat)
  /-- Same-day oral notice, with flags for the conditions of n.º 3. -/
  | oralNoProprioDia (escritoImpossivelComprovado : Bool) (reduzidoAEscritoNoRegresso : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 102 n.º 3 (vigor 1900-01-01). Written authorisation requested at least three
working days ahead or, where that is shown to be impossible, oral notice on the day, put in writing on the day of
return. -/
def pedidoRegular : PedidoFalta → Bool
  | .escrito a => 3 ≤ a
  | .oralNoProprioDia imp red => imp && red

/-- Source: DL 41/2012 [anexo] art. 94 n.º 5 (vigor 1900-01-01). Whole days of absence for `ausencia` units of absence
when the weekly registered service is `semanal` units: one day = `semanal / 5`. -/
def diasFalta (semanal ausencia : Nat) : Nat := if semanal = 0 then 0 else ausencia * 5 / semanal

/-- State for art. 102 n.º 4: absence units counted proportionally, and whole days charged after the limit. -/
structure EstadoFaltasFerias where
  unidades : Nat
  diasInteiros : Nat
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 102 n.º 4 (vigor 1900-01-01). Days charged so far. -/
def diasDescontados (semanal : Nat) (s : EstadoFaltasFerias) : Nat :=
  diasFalta semanal s.unidades + s.diasInteiros

/-- Source: DL 41/2012 [anexo] art. 102 n.º 4 (vigor 1900-01-01). A partial absence of `u` units: computed under
art. 94 n.º 5 until four days are reached, then counted as a full day. -/
def registarFaltaFerias (semanal : Nat) (s : EstadoFaltasFerias) (u : Nat) : EstadoFaltasFerias :=
  if diasDescontados semanal s ≥ 4 then { s with diasInteiros := s.diasInteiros + 1 }
  else { s with unidades := s.unidades + u }

theorem faltas_ferias_degrau (semanal : Nat) (s : EstadoFaltasFerias) (h4 : diasDescontados semanal s ≥ 4)
    (u : Nat) : diasDescontados semanal (registarFaltaFerias semanal s u) = diasDescontados semanal s + 1 := by
  have h4' : 4 ≤ diasFalta semanal s.unidades + s.diasInteiros := h4
  simp only [registarFaltaFerias, diasDescontados, h4', if_true]; omega

/-! ### Art. 105 — licença sem vencimento até 90 dias -/

/-- Date three calendar years later (same month and day). -/
def tresAnosDepois (t : Date) : Date := ⟨t.y + 3, t.m, t.d⟩

/-- Source: DL 41/2012 [anexo] art. 105 n.ºs 1, 2 e 3 (vigor 1900-01-01). The leave may be granted to a teacher with a
definitive post in the quadros and at least three years of effective teaching service, for 30, 60 or 90 consecutive
days, if no previous leave of this kind ended less than three years before the request. -/
def licenca90Admissivel (quadroDefinitivo : Bool) (anosServico dias : Nat) (pedido : Date)
    (fimLicencaAnterior : Option Date) : Bool :=
  quadroDefinitivo && 3 ≤ anosServico && (dias == 30 || dias == 60 || dias == 90) &&
    (match fimLicencaAnterior with
     | none => true
     | some f => decide (tresAnosDepois f ≤ pedido))

/-- Source: DL 41/2012 [anexo] art. 105 n.º 4 (vigor 1900-01-01). Return to service only after the whole leave. -/
def podeRegressarLicenca90 (diasConcedidos diasGozados : Nat) : Bool := diasConcedidos ≤ diasGozados

theorem prazo_tres_anos_implica_ano_civil (q : Bool) (a d : Nat) (p f : Date)
    (hm : p.m ≤ 12) (hd : p.d ≤ 31)
    (h : licenca90Admissivel q a d p (some f) = true) : f.y < p.y := by
  simp only [licenca90Admissivel, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 : (tresAnosDepois f).key ≤ p.key := h.2
  simp only [tresAnosDepois, Date.key] at h2
  omega

/-! ### Art. 106 — licença sem vencimento por um ano -/

/-- Source: DL 41/2012 [anexo] art. 106 n.º 1 (vigor 1900-01-01). The one-year leave must start and end with the
school year. -/
def licencaAnoValida (inicio fim inicioAnoEscolar fimAnoEscolar : Date) : Bool :=
  inicio == inicioAnoEscolar && fim == fimAnoEscolar

/-- Source: DL 41/2012 [anexo] art. 106 n.º 2 (vigor 1900-01-01). The leave counts for retirement, survivors' pension
and ADSE only if the teacher keeps paying the contributions on the pay received when it was granted. -/
def licencaAnoContaAposentacao (mantemDescontos : Bool) : Bool := mantemDescontos

/-! ### Art. 107 — licença sem vencimento de longa duração -/

/-- Source: DL 41/2012 [anexo] art. 107 n.ºs 1 e 2 (vigor 1900-01-01). Long unpaid leave: definitive post, at least
five years of effective teaching service, start and end on the school-year dates. -/
def licencaLongaAdmissivel (quadroDefinitivo : Bool) (anosServico : Nat)
    (inicio fim inicioAnoEscolar fimAnoEscolarFinal : Date) : Bool :=
  quadroDefinitivo && 5 ≤ anosServico && inicio == inicioAnoEscolar && fim == fimAnoEscolarFinal

/-- Source: DL 41/2012 [anexo] art. 107 n.º 4 (vigor 1900-01-01). Deadline for the return request when the teacher
wants to return in the school year starting in September of `anoRegresso`: end of September of the previous school
year. -/
def prazoRequerimentoRegresso (anoRegresso : Nat) : Date := ⟨anoRegresso - 1, 9, 30⟩

theorem prazo_regresso_antecede (Y : Nat) (h : 1 ≤ Y) :
    prazoRequerimentoRegresso Y < (⟨Y, 9, 1⟩ : Date) := by
  show (prazoRequerimentoRegresso Y).key < (⟨Y, 9, 1⟩ : Date).key
  simp only [prazoRequerimentoRegresso, Date.key]; omega

/-- Outcome of a return request under art. 107. -/
inductive ResultadoRegresso where
  | regressaVaga | aguardaVaga | requerimentoForaPrazo
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 107 n.ºs 3, 4 e 6 (vigor 1900-01-01). A timely request returns the teacher to an
existing vacancy in the quadro de origem, otherwise to the first one arising (the teacher stays on leave meanwhile);
a late request is not valid for that school year. -/
def regressoQuadro (pedido : Date) (anoRegresso : Nat) (haVaga : Bool) : ResultadoRegresso :=
  if pedido ≤ prazoRequerimentoRegresso anoRegresso then
    (if haVaga then .regressaVaga else .aguardaVaga)
  else .requerimentoForaPrazo

/-- Source: DL 41/2012 [anexo] art. 107 n.ºs 5 e 6 (vigor 1900-01-01). With no vacancy in the quadro de origem the
teacher may apply to a concurso; if not placed, the teacher remains on long unpaid leave. -/
def situacaoAposConcurso (colocado : Bool) : Bool := !colocado  -- true = remains on leave

/-! ### Art. 108 — licença sabática -/

/-- Source: DL 41/2012 [anexo] art. 108 n.º 1 (vigor 1900-01-01). Sabbatical (one school year) may be granted to a
teacher definitively appointed to a quadro post, rated at least Bom, with at least eight years of uninterrupted
effective teaching, under the conditions of the portaria (`condicoesPortaria`). -/
def sabaticaElegivel (nomeadoDefinitivo avaliacaoBomOuSuperior : Bool) (anosIninterruptos : Nat)
    (condicoesPortaria : Bool) : Bool :=
  nomeadoDefinitivo && avaliacaoBomOuSuperior && 8 ≤ anosIninterruptos && condicoesPortaria

/-! ### Art. 109 — dispensas para formação -/

inductive IniciativaFormacao where | servicos | docente deriving DecidableEq, Repr
inductive PeriodoFormacao where | interrupcaoLectiva | componenteNaoLectiva | componenteLectiva
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 109 n.ºs 3 e 4 (vigor 1900-01-01). Teacher-initiated training: allowed in
lective interruptions; in the non-lective component only when interruptions are shown to be unworkable or
insufficient, without hour limit for educadores de infância and up to ten hours per school year otherwise
(`horasJaUsadas + horas`). Service-initiated training is not barred by these numbers (n.º 2 states a preference). -/
def formacaoAutorizada (ini : IniciativaFormacao) (per : PeriodoFormacao) (interrupcoesInviaveis educadorInfancia : Bool)
    (horasJaUsadas horas : Nat) : Bool :=
  match ini, per with
  | .servicos, _ => true
  | .docente, .interrupcaoLectiva => true
  | .docente, .componenteNaoLectiva => interrupcoesInviaveis && (educadorInfancia || horasJaUsadas + horas ≤ 10)
  | .docente, .componenteLectiva => false

/-- Source: DL 41/2012 [anexo] art. 109 n.º 5 (vigor 1900-01-01). Yearly ceiling of the dispensation: five consecutive
or eight interpolated working days per school year. -/
def dispensaDentroDoTeto (diasUteis : Nat) (seguidos : Bool) : Bool :=
  if seguidos then diasUteis ≤ 5 else diasUteis ≤ 8

/-! ### Art. 110 — equiparação a bolseiro -/

/-- Source: DL 41/2012 [anexo] art. 54 n.ºs 1 e 2 (vigor 2023-12-30). Reduction, in months, of the service time for
the next escalão: one year for a master's degree, two for a doctorate (conditions of art. 54 left to the caller). -/
def reducaoArt54Meses (doutor : Bool) : Nat := if doutor then 24 else 12

/-- Source: DL 41/2012 [anexo] art. 110 n.º 2 (vigor 1900-01-01). The art. 54 reduction less 50 % of the maximum
bolseiro period (part-time included), floored at zero, in months. -/
def reducaoEfetivaMeses (reducao periodoBolseiroMeses : Nat) : Nat := reducao - periodoBolseiroMeses / 2

theorem bolseiro_absorve_reducao_doutor (p : Nat) (h : 48 ≤ p) :
    reducaoEfetivaMeses (reducaoArt54Meses true) p = 0 := by
  simp only [reducaoEfetivaMeses, reducaoArt54Meses, if_true]; omega

/-- Source: DL 41/2012 [anexo] art. 110 n.º 3 (vigor 1900-01-01). At least two whole school years between a bolseiro
period occupying school years `[ini, fim)` and a sabbatical in school year `s`, before or after. -/
def intervaloSabaticaOk (ini fim s : Nat) : Bool :=
  decide (s + 1 + 2 ≤ ini) || decide (fim + 2 ≤ s)

/-- Source: DL 41/2012 [anexo] art. 110 n.º 4 (vigor 1900-01-01). Years of effective service owed to the Ministry:
the whole period of equiparação granted. -/
def anosServicoDevidos (periodoEquiparacaoAnos : Nat) : Nat := periodoEquiparacaoAnos

/-- Consequences of art. 110 n.º 5. -/
structure ConsequenciaBolseiro where
  podeNovaEquiparacao : Bool
  reporVencimentos : Bool
  deriving DecidableEq, Repr

/-- Source: DL 41/2012 [anexo] art. 110 n.º 5 (vigor 1900-01-01). Failing the service obligation bars a new
equiparação and obliges repayment of all pay received during the equiparação. -/
def consequenciaBolseiro (anosPrestados periodoEquiparacaoAnos : Nat) : ConsequenciaBolseiro :=
  if anosServicoDevidos periodoEquiparacaoAnos ≤ anosPrestados then ⟨true, false⟩ else ⟨false, true⟩

end Law.Acts.DL_41_2012.P014
