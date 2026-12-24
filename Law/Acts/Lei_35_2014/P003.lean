import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.LTFP

/-!
# LTFP (Lei 35/2014, anexo): absences, sickness checks, holiday and Christmas pay, disciplinary procedure

## Articles formalized
130 (culpable refusal of leave), 134 (types of absence), 135 (absences charged to leave), 136, 137, 139, 140, 141
(medical verification of sickness), 151 (Christmas subsidy), 152 (pay during leave), 165 (public holidays), 166
(performance bonuses: preparatory decision), 179 (effects of criminal proceedings), 190 (defences and mitigating
circumstances), 200 (secrecy), 203 (nullities), 206 (reports and complaints), 209 (challenge to the instructor),
213 (end of the inquiry), 214 (notification of the accusation), 218 (defence evidence), 219 (final report),
220 (decision), 222 (notification of the decision).

## Modelling choices and readings
* Facts left to judgment are named `Bool` inputs. Money is in cents.
* Counting: art. 3 of the approving decree sends the periods of the LTFP to the CPA. By CPA 87 the
  day of the event is not counted (b), Saturdays, Sundays and holidays are skipped (c), and 24 or 48
  hours are one or two days (e). Except in 136 to 141, a `Nat` numbers the days that count, and the
  last day is trigger + n. `Law.Trabalho.LTFP` has the sum of all the phases (`Phases.ok`); here
  each rule has its trigger, conditions and exceptions.
* 136 to 141: times are hours (`Nat`; hour `t` is in the day `t / 24`, a `Date.toDays` number),
  since the exam and the summons have an hour. The periods are counted in days (`fimPrazo`), and
  the holidays are an argument (`C : Cal`).
* 136 n.º 2 c) and 139 n.º 4, 72 hours: CPA 87 e) names only 24 and 48 hours. The three readings are
  in `Leitura72`, an argument of each rule: three days, 72 hours of counted days, 72 running hours.
* 134 n.º 3: "menores ou deficientes" is read as qualifying descendants, adoptees and stepchildren only
  (`assistencia134`); `assistencia_leituras` gives the cases in which qualifying every relative would differ.
* 135 n.º 1 is computed in half-days. 135 n.º 4: "a correspondente proporção" in the year of admission is read by time
  (20 days for 12 months); read instead as 20/22 of the entitlement it allows less (`proporcao_leituras`).
* 136 n.º 2 c): the 72 hours run from the summons. 140 n.º 2 does not say what the 48 hours follow; both anchors are
  kept as `Inicio140`. In 140 n.º 1 the date of the exam is represented by its hour.
* 135 n.º 3: the notice of 24 hours is read as one counted day before the absence (CPA 87 e)), as
  `P004` counts notices. If a notice is not a "prazo" in the sense of art. 3 of the approving act,
  it can be read as 24 running hours, and a notice late on the day before is not in time; or by the
  Código Civil (arts. 279 d) and 296), where 24 hours are one calendar day, and it is in time.
* 139 n.ºs 1 to 5: the request is dated by its presentation for the 8 days of n.º 5 and by its receipt for the 24 hours
  of n.º 4, as written.
* 151 n.º 2: "tempo de serviço prestado" is the part of the year with the bond in force, less suspension for causes
  other than the worker's illness. The unit (days or months) is a parameter.
* 179 n.º 2: "com as necessárias adaptações" is read as dropping the jury/collective-court condition of n.º 1 for a
  conviction (any crime), keeping it for a committal order.
* 190 n.º 3: "inferior" is any lower step of the scale of 180 n.º 1. Cessação da comissão de serviço is outside that scale.
* 203 n.ºs 3 and 4 do not say what starts the 5 and the 10 days; notification of the refusal and lodging are used.
* 206 n.º 3: "cinco dias seguidos" are five consecutive days on which the worker was due to work.
* 218 n.º 8: "até 40 dias" is the total, not an addition.
* 219 n.º 5 speaks of "a remessa da decisão, nos termos do número anterior", but n.º 4 sends a copy of the process, not
  the decision. It is read as the copy of n.º 4, like the parallel rule of 214 n.º 6. This is a slip of drafting.
* 220 n.º 4: when several starting dates apply (new inquiries and an opinion), the latest is used.

## Findings
* 220 n.º 4 gives the 30 days for the decision only three starting dates: receipt of the process "quando a entidade
  competente para punir concorde com as conclusões do relatório final", the end of the period for new inquiries, and the
  end of the period for an opinion. An authority that disagrees with the report and decides at once has none
  (`sem_inicio_iff`), although n.º 1 ("concordando ou não") and the first words of n.º 4 allow that decision. The
  same n.º 4 does say that every decision is made "no prazo máximo de 30 dias", so the gap is in the starting date, not
  in the existence of a period. Taking the three listed dates as the only ones, no day can be shown to be late and the
  forfeiture of n.º 6 cannot be established for such a decision (`discordancia_nunca_caduca`). It depends on taking the
  three cases as exhaustive; counting from receipt by analogy closes the gap
  (`prazo_por_analogia_sem_data`) and leaves the other cases as they are (`prazo_por_analogia`), and
  the 18 months of 178 n.º 5 still apply.

## Other results worth knowing (not defects)
* `desconto13_exige_sete_meses`, `desconto13_deixa_nove`: the 13 days a year of 135 n.º 1 need seven months, and taken
  from an ordinary leave of 22 days they leave 9, while n.º 4 protects 20 days of leave.
* `medico_empregador_antes_do_prazo`: 137 n.º 1 b) counts 24 hours from the presentation of the
  request and 136 n.º 2 from its receipt. If the request is received on a later working day, the
  employer may name a doctor while social security is still in time; on the same day, both periods
  end together (`mesmo_dia_mesmo_fim`).
* `reavaliacao_cabe_em_oito_dias`: without tolerância de ponto, the 8 days of 139 n.º 5 hold the
  longest chain of 139 n.º 4 and 140 when the request is received within 24 hours (one day), in
  any reading of the 72 hours. `reavaliacao_pode_exceder`: with the 72 hours as three days, the 48
  hours counted from the notice, and the request received on a working day after those 24 hours,
  they may not.
* `cinco_faltas_na_passagem_de_ano`: the duty to report of 206 n.º 3 has no reference period, unlike 297 n.º 3 g).
* `parecer_sindical_consome_prazo`, `decisao_maximo_70`.

## Left out
The regimes other provisions supply: effects of absences in the Código do Trabalho (134 n.º 4 a)),
its limits on absences for bereavement, exams and family assistance (CT 251, 91, 252), which 134 n.º 2 does not repeat, 158 n.ºs 3 and 4
(166 n.º 2), the CPP rules on letters of request (218 n.º 6), the conditions a doctor must meet under 128 n.º 4.
218 n.ºs 4 and 9 and 206 n.º 5 (powers and form without a condition to decide).
-/

namespace Law.Acts.Lei_35_2014.P003

open Law.Trabalho.LTFP (Sancao rank)
open Law.Prazos (Cal Adequate addC addC_add addC_ge addC_lt addC_mono_s addC_succ cpaEnd cpa_ge_cont
  cpa_transfer_idle firstFrom_le_of opn_sub_biz pt roll_ge)

/-! ## 130 — refusal of leave -/

/-- Source: Lei 35/2014 [anexo] art. 130 (vigor 1900-01-01). Compensation when the employer prevents the leave: three
times the pay of the missing period, only if the employer is at fault. -/
def compensacaoFerias (obstou comCulpa : Bool) (remuneracaoPeriodoEmFalta : Cents) : Cents :=
  if obstou && comCulpa then 3 * remuneracaoPeriodoEmFalta else 0

/-- Source: Lei 35/2014 [anexo] art. 130 (vigor 1900-01-01). Besides the compensation, the missing leave must be taken
by 30 April of the calendar year after the one to which it belongs. -/
def limiteGozoFeriasEmFalta (ano : Nat) : Date := ⟨ano + 1, 4, 30⟩

/-! ## 134 — types of absence -/

/-- Source: Lei 35/2014 [anexo] art. 134 n.º 2 a) to n) (vigor 1900-01-01). The grounds of justified absence. -/
inductive Motivo
  | casamento | falecimento | provasEnsino | impossibilidadeNaoImputavel | assistenciaFamilia
  | deslocacaoEscola | representacaoColetiva | campanhaEleitoral | tratamentoOuConsulta | isolamentoProfilatico
  | doacaoSangueOuSocorrismo | metodosSelecao | contaFerias | outraLei
  deriving DecidableEq

/-- The facts on which the conditions written in 134 n.º 2 turn. -/
structure Factos134 where
  /-- a): position of the day in the consecutive days taken for the wedding (1 = first). -/
  diaCasamento : Nat := 1
  /-- e): the assistance is urgent and indispensable. -/
  inadiavelImprescindivel : Bool := false
  /-- f), i): the absence lasts only the time strictly necessary. -/
  estritamenteNecessario : Bool := false
  /-- f): minutes used in the quarter for this minor, this absence included. -/
  minutosEscolaTrimestrePorMenor : Nat := 0
  /-- g): the conditions of 316 are met. -/
  nosTermosDo316 : Bool := false
  /-- h): during the legal campaign period and within the electoral law. -/
  periodoLegalCampanha : Bool := false
  /-- i): cannot be done outside the normal working period. -/
  impossivelForaDoHorario : Bool := false
  /-- m): the conditions of 135 are met. -/
  nosTermosDo135 : Bool := false

/-- Source: Lei 35/2014 [anexo] art. 134 n.ºs 1, 2 and 6 (vigor 1900-01-01). Whether an absence is justified; an absence
with no listed ground (`none`), or outside the conditions of its ground, is unjustified. -/
def justificada (f : Factos134) : Option Motivo → Bool
  | none => false
  | some .casamento => 1 ≤ f.diaCasamento && f.diaCasamento ≤ 15
  | some .assistenciaFamilia => f.inadiavelImprescindivel
  | some .deslocacaoEscola => f.estritamenteNecessario && f.minutosEscolaTrimestrePorMenor ≤ 4 * 60
  | some .representacaoColetiva => f.nosTermosDo316
  | some .campanhaEleitoral => f.periodoLegalCampanha
  | some .tratamentoOuConsulta => f.impossivelForaDoHorario && f.estritamenteNecessario
  | some .contaFerias => f.nosTermosDo135
  | some _ => true

/-- The relatives of 134 n.º 3. -/
inductive Assistido | conjugeOuEquiparado | ascendente | descendente | adotandoOuAdotado | enteado
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 134 n.º 3 (vigor 1900-01-01). Alínea i) extended to assistance to relatives, when
the worker is shown to be the most suitable person; minority or disability is required of the younger relatives. -/
def assistencia134 (a : Assistido) (menorOuDeficiente pessoaMaisAdequada : Bool) : Bool :=
  pessoaMaisAdequada &&
    match a with
    | .conjugeOuEquiparado | .ascendente => true
    | _ => menorOuDeficiente

/-- The other reading of 134 n.º 3: "menores ou deficientes" qualifies every relative listed. -/
def assistencia134Estrita (_ : Assistido) (menorOuDeficiente pessoaMaisAdequada : Bool) : Bool :=
  pessoaMaisAdequada && menorOuDeficiente

/-- The two readings differ exactly for a spouse or ascendant who is neither a minor nor disabled. -/
theorem assistencia_leituras (a : Assistido) (md pa : Bool) :
    assistencia134 a md pa ≠ assistencia134Estrita a md pa ↔
      (a = .conjugeOuEquiparado ∨ a = .ascendente) ∧ md = false ∧ pa = true := by
  cases a <;> cases md <;> cases pa <;> decide

inductive Efeito134 | codigoDoTrabalho | semPerdaDeRemuneracao | artigo135
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 134 n.º 4 (vigor 1900-01-01). Which regime gives the effects of a justified absence:
a) to h) and n) the Código do Trabalho, i) to l) no loss of pay, m) article 135. -/
def efeitos134 : Motivo → Efeito134
  | .tratamentoOuConsulta | .isolamentoProfilatico | .doacaoSangueOuSocorrismo | .metodosSelecao =>
      .semPerdaDeRemuneracao
  | .contaFerias => .artigo135
  | _ => .codigoDoTrabalho

/-- Source: Lei 35/2014 [anexo] art. 134 n.º 5 (vigor 1900-01-01). Collective agreements may deal with the types and
length of absences only for the situations of n.º 2 g). -/
def podeSerObjetoDeIRCT (m : Motivo) : Bool := m = .representacaoColetiva

/-! ## 135 — absences charged to leave -/

/-- Source: Lei 35/2014 [anexo] art. 135 n.º 1 (vigor 1900-01-01). Half-days of absence charged to leave in each month of
one calendar year: at most 2 days a month and 13 days a year. Special laws may provide otherwise. -/
def dentroDosLimites135 (meiosDiasPorMes : List Nat) : Prop :=
  meiosDiasPorMes.length ≤ 12 ∧ (∀ m ∈ meiosDiasPorMes, m ≤ 2 * 2) ∧ meiosDiasPorMes.sum ≤ 2 * 13

inductive AnoFerias | proprio | seguinte

/-- Source: Lei 35/2014 [anexo] art. 135 n.º 2 (vigor 1900-01-01). The year whose leave bears the absences, at the choice
of the worker. -/
def anoImputado135 (anoDaFalta : Nat) : AnoFerias → Nat
  | .proprio => anoDaFalta
  | .seguinte => anoDaFalta + 1

/-- Source: Lei 35/2014 [anexo] art. 135 n.º 3 (vigor 1900-01-01). Notice in time: 24 hours (one
counted day, CPA 87 e)) before, or on the same day when that is not possible. -/
def comunicada135 (diasDeAntecedencia : Nat) (possivelCom24h noProprioDia : Bool) : Bool :=
  1 ≤ diasDeAntecedencia || (!possivelCom24h && noProprioDia)

/-- Source: Lei 35/2014 [anexo] art. 135 n.º 3 (vigor 1900-01-01). The absence needs authorisation, which may be refused
only if it is liable to harm the normal working of the service. -/
def recusaLicita135 (suscetivelDePrejuizo : Bool) : Bool := suscetivelDePrejuizo

/-- Source: Lei 35/2014 [anexo] art. 135 n.ºs 1 and 3 (vigor 1900-01-01). An absence is validly charged to leave. -/
def faltaPorContaDeFerias (meiosDiasPorMes : List Nat) (comunicadaEmTempo autorizada : Bool) : Prop :=
  dentroDosLimites135 meiosDiasPorMes ∧ comunicadaEmTempo = true ∧ autorizada = true

/-- Source: Lei 35/2014 [anexo] art. 135 n.º 4 (vigor 1900-01-01). Replacement of absences with loss of pay by `dias` days
of leave, one for one, by express notice of the worker (the article mentions no authorisation for this). 20 days of leave must remain, or in
the year of admission 20/12 for each of the `mesesAdmissao` months. `direito` is the leave entitlement. -/
def substituicaoPorFerias (perdaDeRemuneracao comunicacaoExpressa : Bool) (mesesAdmissao : Option Nat)
    (direito diasFalta dias : Nat) : Prop :=
  perdaDeRemuneracao = true ∧ comunicacaoExpressa = true ∧ dias ≤ diasFalta ∧
    match mesesAdmissao with
    | none => 20 + dias ≤ direito
    | some m => 20 * m + 12 * dias ≤ 12 * direito

/-- With the ordinary 22 days of leave (126 n.º 2), 135 n.º 4 lets the worker replace at most 2 days. -/
theorem substituicao_max_dois (falta dias : Nat) (h : substituicaoPorFerias true true none 22 falta dias) :
    dias ≤ 2 := by
  simp only [substituicaoPorFerias] at h; omega

private theorem soma_le (l : List Nat) (h : ∀ m ∈ l, m ≤ 4) : l.sum ≤ 4 * l.countP (0 < ·) := by
  induction l with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun m hm => h m (by simp [hm]))
    rw [List.sum_cons, List.countP_cons]
    by_cases h0 : 0 < a
    · simp [h0]; omega
    · simp [h0]; omega

/-- The yearly maximum of 13 days can only be used up by absences in at least seven different months. -/
theorem desconto13_exige_sete_meses (l : List Nat) (h : dentroDosLimites135 l) (h13 : l.sum = 2 * 13) :
    7 ≤ l.countP (0 < ·) := by
  have := soma_le l (fun m hm => h.2.1 m hm)
  omega

/-- Absences of n.º 1 can bring an ordinary leave of 22 days down to 9, less than half of the 20 days that n.º 4
protects: n.º 1 has no floor of its own. -/
theorem desconto13_deixa_nove :
    ∃ l, dentroDosLimites135 l ∧ 2 * 22 - l.sum = 2 * 9 :=
  ⟨[4, 4, 4, 4, 4, 4, 2], by unfold dentroDosLimites135; decide, by decide⟩

/-- In the year of admission, assuming an entitlement of 2 days per month of service (an assumption from the Código do
Trabalho, which is not in this batch; 126 n.º 2 gives 22 days a year), the largest number of days that can be replaced:
reading the proportion by time, and reading it as 20/22 of the entitlement. -/
def substituiveisPorTempo (m : Nat) : Nat := (12 * (2 * m) - 20 * m) / 12
def substituiveisPorDireito (m : Nat) : Nat := (22 * (2 * m) - 20 * (2 * m)) / 22

/-- Up to 10 months, the first reading always allows at least as much; they differ exactly from
3 months on. -/
theorem proporcao_leituras : ∀ m, m ≤ 10 →
    substituiveisPorDireito m ≤ substituiveisPorTempo m ∧
    (substituiveisPorDireito m ≠ substituiveisPorTempo m ↔ 3 ≤ m) := by decide

/-- `substituiveisPorTempo` is the maximum allowed by `substituicaoPorFerias`. -/
theorem substituiveisPorTempo_correto (m falta dias : Nat) (hf : dias ≤ falta) :
    substituicaoPorFerias true true (some m) (2 * m) falta dias ↔ dias ≤ substituiveisPorTempo m := by
  simp only [substituicaoPorFerias, substituiveisPorTempo, true_and]; omega

/-! ## 136, 137, 139, 140, 141 — medical verification of sickness (times in hours) -/

/-- The day of an hour, as a `Date.toDays` number. -/
def diaDaHora (t : Nat) : Nat := t / 24

/-- Source: Lei 35/2014 [decreto] art. 3 and DL 4/2015 [anexo] art. 87 b), c), e), f) (vigor
1900-01-01). Last hour of a period of `n` days set off by an event at hour `t`. A period of 24 or 48
hours is one of one or two days. -/
def fimPrazo (C : Cal) (t n : Nat) : Nat := cpaEnd C false (diaDaHora t) n * 24 + 23

/-- How "nas 72 horas seguintes" (136 n.º 2 c)) is counted: CPA 87 e) names only 24 and 48 hours. -/
inductive Leitura72
  /-- three days, by analogy with CPA 87 e) -/
  | tresDias
  /-- 72 hours that skip Saturdays, Sundays and holidays (CPA 87 c)) -/
  | horasUteis
  /-- 72 running hours, if the span set for the exam is not a "prazo" in the sense of art. 3 -/
  | horasSeguidas
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 136 n.º 2 c) (vigor 1900-01-01). Last hour for the exam after a
summons at hour `t`. In `horasUteis`, a summons on a day that does not count starts to run at the
first hour of the next one that does. -/
def limiteExame72 (C : Cal) (t : Nat) : Leitura72 → Nat
  | .tresDias => fimPrazo C t 3
  | .horasUteis =>
    addC C.biz (diaDaHora t) 3 * 24 + if C.biz (diaDaHora t) then t % 24 else 23
  | .horasSeguidas => t + 72

/-- Running hours never end later than counted hours, nor these later than three days. -/
theorem leituras72_ordem (C : Cal) (t : Nat) :
    limiteExame72 C t .horasSeguidas ≤ limiteExame72 C t .horasUteis ∧
    limiteExame72 C t .horasUteis ≤ limiteExame72 C t .tresDias := by
  have h1 := addC_ge C.biz (diaDaHora t) 3
  have h2 := roll_ge C.opn (addC C.biz (diaDaHora t) 3)
  simp only [limiteExame72, fimPrazo, cpaEnd, Bool.false_eq_true, ↓reduceIte, diaDaHora] at *
  constructor <;> split
  all_goals omega

/-- They do differ: after a summons on Friday, 8 January 2027 (day 740294), at 10h, the exam is due
by Monday at 10h, by Wednesday at 10h or by the end of Wednesday. -/
theorem leituras72_diferem :
    Date.toDays ⟨2027, 1, 8⟩ = 740294 ∧
    limiteExame72 pt (740294 * 24 + 10) .horasSeguidas = 740297 * 24 + 10 ∧
    limiteExame72 pt (740294 * 24 + 10) .horasUteis = 740299 * 24 + 10 ∧
    limiteExame72 pt (740294 * 24 + 10) .tresDias = 740299 * 24 + 23 :=
  ⟨by decide +kernel, rfl, rfl, rfl⟩

/-- Source: Lei 35/2014 [anexo] art. 136 n.º 1 (vigor 1900-01-01). The employer asks the social security services of the
area where the worker habitually lives for a doctor, and tells the worker on the same date. -/
def pedido136Regular (servicoDaResidenciaHabitual : Bool) (dataPedido dataInformacaoTrabalhador : Date) : Bool :=
  servicoDaResidenciaHabitual && dataPedido = dataInformacaoTrabalhador

/-- What the services did after receiving the request (hours). -/
structure Resposta136 where
  designacao : Nat
  /-- The doctor sits on the temporary-incapacity verification commissions. -/
  medicoDasComissoes : Bool
  comunicacaoEmpregador : Nat
  convocacao : Nat
  /-- The summons gives place, day and hour. -/
  indicaLocalDiaHora : Bool
  exame : Nat
  /-- The worker was told what a failure to attend means and that clinical information must be brought. -/
  avisoConsequencias : Nat

/-- Source: Lei 35/2014 [anexo] art. 136 n.º 2 a) to d) (vigor 1900-01-01). Within 24 hours of receipt the services name
the doctor, tell the employer, summon the worker and give the warning; the exam is in the 72 hours after the summons. -/
def cumpre136 (C : Cal) (l : Leitura72) (rececao : Nat) (r : Resposta136) : Prop :=
  r.designacao ≤ fimPrazo C rececao 1 ∧ r.medicoDasComissoes = true ∧
  r.comunicacaoEmpregador ≤ fimPrazo C rececao 1 ∧ r.convocacao ≤ fimPrazo C rececao 1 ∧
  r.indicaLocalDiaHora = true ∧ r.convocacao ≤ r.exame ∧
  r.exame ≤ limiteExame72 C r.convocacao l ∧ r.avisoConsequencias ≤ fimPrazo C rececao 1

/-- Source: Lei 35/2014 [anexo] art. 136 n.º 3 (vigor 1900-01-01). If they cannot do so, the services must tell the
employer within the same 24 hours. -/
def comunicaImpossibilidade136 (C : Cal) (rececao comunicacao : Nat) : Prop :=
  comunicacao ≤ fimPrazo C rececao 1

/-- Source: Lei 35/2014 [anexo] art. 136 n.º 2 d) (vigor 1900-01-01). Days of alleged sickness that count as leave: all
of them when the summoned worker fails to attend without an acceptable reason. -/
def diasConsideradosFerias (compareceu motivoAtendivel : Bool) (diasAlegadaDoenca : Nat) : Nat :=
  if !compareceu && !motivoAtendivel then diasAlegadaDoenca else 0

/-- The facts of 137 n.º 1 at a given hour. -/
structure Caso137 where
  /-- Hour at which the employer presented the request of 136 n.º 1. -/
  apresentacao : Nat
  /-- End of the period for the exam: 136 n.º 2 c), or 140 n.º 2 where it applies; `none` if there was no summons. -/
  limiteExame : Option Nat
  exameRealizado : Bool
  imputavelAoTrabalhador : Bool
  /-- The services said they could not act (136 n.º 3). -/
  comunicadaImpossibilidade : Bool
  /-- The services told the employer which doctor was named. -/
  medicoIndicado : Bool

/-- Source: Lei 35/2014 [anexo] art. 137 n.º 1 a) and b) (vigor 1900-01-01). Whether, at hour `t`, the employer may name
a doctor: the exam did not take place in time for a reason not attributable to the worker, or the services declared
themselves unable, or gave no doctor in the 24 hours after the request was presented. -/
def podeDesignarMedico (C : Cal) (c : Caso137) (t : Nat) : Bool :=
  (match c.limiteExame with
    | some l => l < t && !c.exameRealizado && !c.imputavelAoTrabalhador
    | none => false) ||
  c.comunicadaImpossibilidade || (!c.medicoIndicado && fimPrazo C c.apresentacao 1 < t)

/-- Source: Lei 35/2014 [anexo] art. 137 n.º 2 (vigor 1900-01-01). On the date of the naming the employer itself summons
the worker and gives the warning of 136 n.º 2 c) and d); the exam is in the 72 hours after the summons. -/
def cumpre137 (C : Cal) (l : Leitura72) (dataDesignacao dataConvocacao dataAviso : Date)
    (indicaLocalDiaHora : Bool) (convocacao exame : Nat) : Prop :=
  dataConvocacao = dataDesignacao ∧ dataAviso = dataDesignacao ∧ indicaLocalDiaHora = true ∧
  convocacao ≤ exame ∧ exame ≤ limiteExame72 C convocacao l

/-- If the request is received on a later day than that of its presentation, and the service is open
on that day, there is a moment at which the employer may already name a doctor although the services
are still within their 24 hours. -/
theorem medico_empregador_antes_do_prazo (C : Cal) (apresentacao rececao : Nat)
    (h : diaDaHora apresentacao < diaDaHora rececao) (ho : C.opn (diaDaHora rececao) = true) :
    ∃ t, t ≤ fimPrazo C rececao 1 ∧
      podeDesignarMedico C ⟨apresentacao, none, false, false, false, false⟩ t = true := by
  have h1 : addC C.biz (diaDaHora apresentacao) 1 ≤ diaDaHora rececao :=
    firstFrom_le_of _ _ _ _ h (opn_sub_biz C _ ho)
  have h2 : cpaEnd C false (diaDaHora apresentacao) 1 ≤ diaDaHora rececao := by
    simp only [cpaEnd, Bool.false_eq_true, ↓reduceIte]
    exact firstFrom_le_of C.opn _ _ _ h1 ho
  have h3 := cpa_ge_cont C (diaDaHora rececao) 1
  refine ⟨fimPrazo C rececao 1, Nat.le_refl _, ?_⟩
  simp only [podeDesignarMedico, fimPrazo]
  simp
  omega

/-- Two periods of the same length that start on the same day end together, whatever the hour. -/
theorem mesmo_dia_mesmo_fim (C : Cal) (a b n : Nat) (h : diaDaHora a = diaDaHora b) :
    fimPrazo C a n = fimPrazo C b n := by
  simp [fimPrazo, h]

/-- Source: Lei 35/2014 [anexo] art. 139 n.ºs 1 and 2 (vigor 1900-01-01). A request for reassessment by either party:
within 24 hours of knowing the result, told to the other party on the same date, and naming a doctor or waiving it. -/
def pedidoReavaliacaoRegular (C : Cal) (conhecimentoResultado pedido : Nat)
    (dataPedido dataComunicacao : Date) (indicaMedico prescinde : Bool) : Prop :=
  conhecimentoResultado ≤ pedido ∧ pedido ≤ fimPrazo C conhecimentoResultado 1 ∧
  dataComunicacao = dataPedido ∧
  (indicaMedico || prescinde) = true

/-- Source: Lei 35/2014 [anexo] art. 139 n.º 3 (vigor 1900-01-01). The other party may name its doctor in the 24 hours
after learning of the request. -/
def contraparteIndicaEmTempo (C : Cal) (conhecimentoPedido indicacao : Nat) : Prop :=
  conhecimentoPedido ≤ indicacao ∧ indicacao ≤ fimPrazo C conhecimentoPedido 1

/-- Source: Lei 35/2014 [anexo] art. 139 n.º 4 (vigor 1900-01-01). Within 24 hours of receiving the request the services
summon the worker, with the warning, for an exam in the following 72 hours. -/
def cumpre139n4 (C : Cal) (l : Leitura72) (rececao convocacao aviso exame : Nat) : Prop :=
  convocacao ≤ fimPrazo C rececao 1 ∧ aviso ≤ fimPrazo C rececao 1 ∧ convocacao ≤ exame ∧
  exame ≤ limiteExame72 C convocacao l

/-- Source: Lei 35/2014 [anexo] art. 139 n.º 5 (vigor 1900-01-01). Last hour for the commission to reassess and to tell
both the worker and the employer the result: 8 days from the presentation of the request. -/
def limiteReavaliacao (C : Cal) (apresentacao : Nat) : Nat := fimPrazo C apresentacao 8

/-- Source: Lei 35/2014 [anexo] art. 140 n.º 1 (vigor 1900-01-01). A worker summoned outside the home who justifiably
cannot travel must tell whoever summoned him by the date of the exam or, if that was not possible, in the next 24 hours. -/
def informouImpossibilidade (C : Cal) (exame comunicacao : Nat) (possivelAteAoExame : Bool) :
    Prop :=
  comunicacao ≤ (if possivelAteAoExame then exame else fimPrazo C exame 1)

/-- What the 48 hours of 140 n.º 2 follow. -/
inductive Inicio140 | comunicacao | dataInicial

/-- Source: Lei 35/2014 [anexo] art. 140 n.º 2 (vigor 1900-01-01). Last hour of the new exam, within the following 48
hours, counted from the worker's notice or from the original date. -/
def limiteNovoExame (C : Cal) (exame comunicacao : Nat) : Inicio140 → Nat
  | .comunicacao => fimPrazo C comunicacao 2
  | .dataInicial => fimPrazo C exame 2

/-- Source: Lei 35/2014 [anexo] art. 140 n.º 2 (vigor 1900-01-01). The new exam is at home when the nature of the
impediment makes it necessary. -/
def novoExameNoDomicilio (necessarioPelaNaturezaDoImpedimento : Bool) : Bool := necessarioPelaNaturezaDoImpedimento

/-- Without tolerância de ponto the end of a period is the last hour of its `n`-th counted day. -/
theorem fimPrazo_sem_tolerancia (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (t n : Nat) : fimPrazo C t (n + 1) = addC C.biz (diaDaHora t) (n + 1) * 24 + 23 := by
  rw [fimPrazo, cpa_transfer_idle C ht ha]

/-- `a` counted days and then `b` are at most `a + b`. -/
theorem dias_seguidos (C : Cal) {x y : Nat} (a b : Nat) (h : y ≤ addC C.biz x a) :
    addC C.biz y b ≤ addC C.biz x (a + b) := by
  rw [addC_add]
  exact addC_mono_s _ h b

/-- The day of an act done within a period of `n + 1` days. -/
theorem dia_em_prazo (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz) {t x n : Nat}
    (h : x ≤ fimPrazo C t (n + 1)) : diaDaHora x ≤ addC C.biz (diaDaHora t) (n + 1) := by
  rw [fimPrazo_sem_tolerancia C ht ha] at h
  unfold diaDaHora at *
  omega

/-- The longest chain the article allows (summons in 24 h, exam in 72 h, notice in 24 h, new exam in
48 h: seven days) ends within the 8 days of 139 n.º 5 if the request is received within 24 hours of
its presentation, whichever way the 72 hours are counted and whatever the 48 hours follow. There is
no tolerância de ponto on the way: it can move the end of each step. -/
theorem reavaliacao_cabe_em_oito_dias (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (l : Leitura72) (ap rec conv av ex com novo : Nat) (p : Bool) (i : Inicio140)
    (hr : rec ≤ fimPrazo C ap 1) (h4 : cumpre139n4 C l rec conv av ex)
    (h1 : informouImpossibilidade C ex com p) (hn : novo ≤ limiteNovoExame C ex com i) :
    novo ≤ limiteReavaliacao C ap := by
  obtain ⟨hc, _, _, he⟩ := h4
  have l72 := leituras72_ordem C conv
  have he' : ex ≤ fimPrazo C conv 3 := by
    cases l
    · exact he
    · exact Nat.le_trans he l72.2
    · exact Nat.le_trans he (Nat.le_trans l72.1 l72.2)
  have d2 := dias_seguidos C 1 1 (dia_em_prazo C ht ha hr)
  have d3 := dias_seguidos C 2 3 (Nat.le_trans (dia_em_prazo C ht ha hc) d2)
  have d5 := Nat.le_trans (dia_em_prazo C ht ha he') d3
  have hcom : diaDaHora com ≤ addC C.biz (diaDaHora ex) 1 := by
    cases p
    · exact dia_em_prazo C ht ha h1
    · have h1' : com ≤ ex := h1
      have := addC_ge C.biz (diaDaHora ex) 1
      unfold diaDaHora at *
      omega
  have d6 := Nat.le_trans hcom (dias_seguidos C 5 1 d5)
  have d7 : diaDaHora novo ≤ addC C.biz (diaDaHora ap) 8 := by
    cases i
    · exact Nat.le_trans (dia_em_prazo C ht ha hn) (dias_seguidos C 6 2 d6)
    · refine Nat.le_trans (dia_em_prazo C ht ha hn) (Nat.le_trans (dias_seguidos C 5 2 d5) ?_)
      exact Nat.le_of_lt (addC_lt _ _ 7)
  have e : limiteReavaliacao C ap = addC C.biz (diaDaHora ap) 8 * 24 + 23 :=
    fimPrazo_sem_tolerancia C ht ha ap 7
  unfold diaDaHora at *
  omega

theorem fimPrazo_ge (C : Cal) (t n : Nat) : t ≤ fimPrazo C t n := by
  have := cpa_ge_cont C (diaDaHora t) n
  unfold fimPrazo diaDaHora at *
  omega

/-- If the request is received on a working day after those 24 hours, the chain can overrun the 8
days with every step in time (72 hours as three days, 48 hours counted from the notice). -/
theorem reavaliacao_pode_exceder (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (ap rec : Nat) (hr : fimPrazo C ap 1 < rec) (hb : C.biz (diaDaHora rec) = true) :
    ∃ conv av ex com, cumpre139n4 C .tresDias rec conv av ex ∧
      informouImpossibilidade C ex com false ∧
      limiteReavaliacao C ap < limiteNovoExame C ex com .comunicacao := by
  have ge := fimPrazo_ge C
  have dia : ∀ t n, diaDaHora (fimPrazo C t (n + 1)) = addC C.biz (diaDaHora t) (n + 1) :=
    fun t n => by
      rw [fimPrazo_sem_tolerancia C ht ha]
      unfold diaDaHora
      omega
  let ex := fimPrazo C (fimPrazo C rec 1) 3
  let com := fimPrazo C ex 1
  refine ⟨fimPrazo C rec 1, rec, ex, com, ⟨Nat.le_refl _, ge _ _, ge _ _, Nat.le_refl _⟩,
    Nat.le_refl _, ?_⟩
  have h7 : addC C.biz (diaDaHora com) 2 = addC C.biz (diaDaHora rec) 7 := by
    rw [dia, dia, dia, ← addC_add, ← addC_add, ← addC_add]
  have h1 : addC C.biz (diaDaHora ap) 1 < diaDaHora rec := by
    have e : fimPrazo C ap 1 = addC C.biz (diaDaHora ap) 1 * 24 + 23 :=
      fimPrazo_sem_tolerancia C ht ha ap 0
    unfold diaDaHora at *
    omega
  have h2 : addC C.biz (diaDaHora ap) 2 ≤ diaDaHora rec := firstFrom_le_of _ _ _ _ h1 hb
  have h9 := addC_mono_s C.biz h2 7
  rw [← addC_add] at h9
  have h8 := addC_lt C.biz (diaDaHora ap) 8
  have e8 : limiteReavaliacao C ap = addC C.biz (diaDaHora ap) 8 * 24 + 23 :=
    fimPrazo_sem_tolerancia C ht ha ap 7
  have e2 : fimPrazo C com 2 = addC C.biz (diaDaHora com) 2 * 24 + 23 :=
    fimPrazo_sem_tolerancia C ht ha com 1
  simp only [Nat.reduceAdd] at h9 h8
  simp only [limiteNovoExame]
  omega

/-- What a doctor might tell the employer. -/
inductive Informacao | aptoOuNaoApto | diagnostico | tratamento | outra
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 141 n.ºs 1 and 2 (vigor 1900-01-01). The doctor may tell the employer only whether
the worker is fit for the activity, and must do so in the 24 hours after the verification. -/
def comunicacao141Regular (C : Cal) (verificacao comunicacao : Nat) (conteudo : List Informacao) :
    Prop :=
  .aptoOuNaoApto ∈ conteudo ∧ (∀ i ∈ conteudo, i = .aptoOuNaoApto) ∧
  verificacao ≤ comunicacao ∧ comunicacao ≤ fimPrazo C verificacao 1

/-! ## 151 — Christmas subsidy -/

/-- The calendar year of a worker, in equal units (days or months). -/
structure AnoDeServico where
  /-- Units in the year (365, 366 or 12). -/
  unidadesAno : Nat
  /-- Units in which the bond was in force. -/
  vinculo : Nat
  /-- Units of suspension because of the worker's illness. -/
  suspensoDoenca : Nat
  /-- Units of suspension for other causes. -/
  suspensoOutro : Nat
  admissaoNoAno : Bool
  cessacaoNoAno : Bool

/-- The numbers are those of one year; without admission or termination in it the bond covers the whole year. -/
def AnoDeServico.valido (a : AnoDeServico) : Prop :=
  0 < a.unidadesAno ∧ a.vinculo ≤ a.unidadesAno ∧ a.suspensoDoenca + a.suspensoOutro ≤ a.vinculo ∧
  (a.admissaoNoAno = false → a.cessacaoNoAno = false → a.vinculo = a.unidadesAno)

/-- Source: Lei 35/2014 [anexo] art. 151 n.ºs 1 and 2 (vigor 1900-01-01). Christmas subsidy times `unidadesAno` (exact,
no rounding rule is given): one month of base pay, or the part for the service of the year in the year of admission, in
the year the contract ends, and on suspension for a cause other than the worker's illness. -/
def natalVezesAno (baseMensal : Cents) (a : AnoDeServico) : Int :=
  if a.admissaoNoAno || a.cessacaoNoAno || 0 < a.suspensoOutro then
    baseMensal * ((a.vinculo - a.suspensoOutro : Nat) : Int)
  else baseMensal * (a.unidadesAno : Int)

/-- Source: Lei 35/2014 [anexo] art. 151 n.º 1 (vigor 1900-01-01). It must be paid in November of the year. -/
def pagoEmTempo151 (ano : Nat) (pagamento : Date) : Bool := pagamento.y = ano && pagamento.m = 11

/-! ## 152 — pay during leave -/

/-- Source: Lei 35/2014 [anexo] art. 152 n.ºs 1 and 4 (vigor 1900-01-01). Pay for the leave period: what would be received
in actual service, less the meal allowance. The days added by 126 n.ºs 4 and 5 or taken away under the Código do
Trabalho do not change it. -/
def remuneracaoFerias (remuneracaoEmServico subsidioRefeicao : Cents) (_diasAcrescidos _diasReduzidos : Nat) : Cents :=
  remuneracaoEmServico - subsidioRefeicao

/-- Source: Lei 35/2014 [anexo] art. 152 n.ºs 2, 3 and 4 (vigor 1900-01-01). Leave subsidy: one month of base pay, whatever
the days of leave and even if the contract was suspended because of the worker's illness. -/
def subsidioFerias (baseMensal : Cents) (_suspensoPorDoenca : Bool) (_diasAcrescidos _diasReduzidos : Nat) : Cents :=
  baseMensal

/-- Source: Lei 35/2014 [anexo] art. 152 n.º 2 (vigor 1900-01-01). Year and month in which the subsidy is paid in full:
June or, if the right is acquired later than June, the month before the one in which leave is taken. -/
def mesSubsidioFerias (ano mesAquisicao : Nat) (gozo : Date) : Nat × Nat :=
  if mesAquisicao ≤ 6 then (ano, 6)
  else if gozo.m = 1 then (gozo.y - 1, 12) else (gozo.y, gozo.m - 1)

/-! ## 165 — public holidays -/

/-- Source: Lei 35/2014 [anexo] art. 165 n.º 1 (vigor 1900-01-01). The pay for public holidays is kept, and overtime may
not be demanded to make up for them. -/
def remuneracaoFeriado (remuneracaoDoDia : Cents) : Cents := remuneracaoDoDia

/-- 165 n.º 1, "sem que o empregador público os possa compensar com trabalho suplementar". -/
def compensacaoComSuplementarLicita : Bool := false

inductive Compensacao165 | descanso | acrescimo
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 165 n.º 2 (vigor 1900-01-01). Who chooses: what the parties agree and, without
agreement, the employer. -/
def escolha165 (acordo : Option Compensacao165) (empregador : Compensacao165) : Compensacao165 :=
  acordo.getD empregador

/-- Source: Lei 35/2014 [anexo] art. 165 n.º 2 (vigor 1900-01-01). For work on a compulsory holiday in a service legally
exempt from closing: rest of half the minutes worked (first component, in half-minutes) or 50 % more pay for the work
of that day (second component, `scaled`). -/
def compensacao165 (dispensadoDeSuspender feriadoObrigatorio : Bool) (c : Compensacao165) (minutos : Nat)
    (remuneracaoDoTrabalho : Cents) : Nat × Int :=
  if dispensadoDeSuspender && feriadoObrigatorio then
    match c with
    | .descanso => (minutos, 0)
    | .acrescimo => (0, scaled remuneracaoDoTrabalho 50000)
  else (0, 0)

/-! ## 166 — performance bonuses -/

/-- Source: Lei 35/2014 [anexo] art. 166 n.º 1 (vigor 1900-01-01). The decision of the head of the service: within 15 days
of the start of the execution of the budget, with reasons, fixing the posts and the careers and categories that may have
bonuses, with the available amount divided among these groups. -/
def decisaoPremiosRegular (inicioExecucao decisao : Nat) (fundamentada fixaCargos fixaCarreirasECategorias : Bool)
    (verbaDisponivel : Cents) (porUniverso : List Cents) : Prop :=
  decisao ≤ inicioExecucao + 15 ∧ fundamentada = true ∧ fixaCargos = true ∧ fixaCarreirasECategorias = true ∧
  (∀ v ∈ porUniverso, 0 ≤ v) ∧ porUniverso.sum ≤ verbaDisponivel

/-- Source: Lei 35/2014 [anexo] art. 166 n.º 2 (vigor 1900-01-01). Bonuses follow 158 n.ºs 3 to 5; only n.º 5 is a
condition that can be decided: the decision is made public by posting it in the service and on its web page. -/
def publicidadePremios (afixada paginaEletronica : Bool) : Bool := afixada && paginaEletronica

/-! ## 179 — criminal proceedings (times in days) -/

inductive ActoPenal | pronunciaOuEquivalente | condenacao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 179 n.ºs 1 and 2 (vigor 1900-01-01). Last day for the court
registry to hand the Ministério Público a copy for the worker's service: 24 hours (one day) after
the act becomes final. The committal order is sent
only for crimes tried by a jury or a collective court, a conviction for any crime. -/
def limiteRemessa179 (trabalhadorEmFuncoesPublicas juriOuColetivo : Bool) (a : ActoPenal) (transito : Nat) :
    Option Nat :=
  if trabalhadorEmFuncoesPublicas && (a = .condenacao || juriOuColetivo) then
    some (transito + 1)
  else none

/-- Source: Lei 35/2014 [anexo] art. 179 n.º 3 (vigor 1900-01-01). A criminal conviction does not prevent disciplinary
action when the offence is also a disciplinary one. -/
def acaoDisciplinarPossivel (_condenadoEmProcessoPenal tambemInfracaoDisciplinar : Bool) : Bool :=
  tambemInfracaoDisciplinar

/-- Source: Lei 35/2014 [anexo] art. 179 n.º 4 (vigor 1900-01-01). Facts that may be a criminal offence must be reported
to the Ministério Público. -/
def noticiaObrigatoria (passivelDeInfracaoPenal : Bool) : Bool := passivelDeInfracaoPenal

/-! ## 190 — defences and mitigating circumstances -/

/-- Source: Lei 35/2014 [anexo] art. 190 n.º 1 a) to e) (vigor 1900-01-01). Circumstances that exclude liability. -/
structure Dirimentes where
  coacaoFisica : Bool := false
  privacaoAcidentalInvoluntaria : Bool := false
  legitimaDefesaPropriaOuAlheia : Bool := false
  naoExigibilidade : Bool := false
  exercicioDireitoOuDever : Bool := false

/-- Source: Lei 35/2014 [anexo] art. 190 n.º 1 (vigor 1900-01-01). Any one of them excludes disciplinary liability. -/
def excluiResponsabilidade (d : Dirimentes) : Bool :=
  d.coacaoFisica || d.privacaoAcidentalInvoluntaria || d.legitimaDefesaPropriaOuAlheia || d.naoExigibilidade ||
  d.exercicioDireitoOuDever

/-- Source: Lei 35/2014 [anexo] art. 190 n.º 2 a) to e) (vigor 1900-01-01). Special mitigating circumstances. -/
structure Atenuantes where
  anosDeServico : Nat := 0
  /-- Time of service beyond those complete years. -/
  fracaoAdicional : Bool := false
  exemplarComportamentoEZelo : Bool := false
  confissaoEspontanea : Bool := false
  /-- c) relevant services to the Portuguese people and merit in the defence of freedom and democracy. -/
  servicosRelevantesEDefesaDaLiberdade : Bool := false
  provocacao : Bool := false
  /-- e) well-meant compliance with an order to which no obedience was due. -/
  acatamentoBemIntencionado : Bool := false

/-- Source: Lei 35/2014 [anexo] art. 190 n.º 2 (vigor 1900-01-01). Whether some special mitigating circumstance exists;
alínea a) needs more than 10 years of exemplary service. -/
def temAtenuanteEspecial (a : Atenuantes) : Bool :=
  ((10 < a.anosDeServico || (a.anosDeServico = 10 && a.fracaoAdicional)) && a.exemplarComportamentoEZelo) ||
  a.confissaoEspontanea || a.servicosRelevantesEDefesaDaLiberdade || a.provocacao || a.acatamentoBemIntencionado

/-- `s'` is a lower step than `s` in the scale of 180 n.º 1. -/
def inferior (s' s : Sancao) : Bool :=
  match rank s', rank s with
  | some a, some b => a < b
  | _, _ => false

/-- Source: Lei 35/2014 [anexo] art. 190 n.º 3 (vigor 1900-01-01). Sanctions that may be applied when `s` would be due:
`s` itself or, if mitigating circumstances substantially reduce the worker's guilt, a lower one. -/
def aplicavel190 (existemAtenuantes diminuemSubstancialmenteACulpa : Bool) (s s' : Sancao) : Bool :=
  s' = s || (existemAtenuantes && diminuemSubstancialmenteACulpa && inferior s' s)

/-- The power of n.º 3 has no effect on a written reprimand, the lowest step, nor on cessação da comissão de serviço,
which 180 n.º 1 leaves outside the scale. -/
theorem atenuacao_sem_efeito_iff (s : Sancao) :
    (∀ s', aplicavel190 true true s s' = true → s' = s) ↔ s = .repreensao ∨ s = .ccs := by
  constructor
  · intro h
    cases s
    · exact .inl rfl
    · exact absurd (h .repreensao (by decide)) (by decide)
    · exact absurd (h .repreensao (by decide)) (by decide)
    · exact absurd (h .repreensao (by decide)) (by decide)
    · exact .inr rfl
  · rintro (h | h) s' <;> subst h <;> cases s' <;> decide

/-! ## 200 — secrecy of the disciplinary process -/

inductive Fase | instrucao | defesa | posDefesa
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 200 n.º 1 (vigor 1900-01-01). The process is secret until the accusation, which opens
the defence phase. -/
def secreto (f : Fase) : Bool := f = .instrucao

/-- Source: Lei 35/2014 [anexo] art. 200 n.º 1 (vigor 1900-01-01). While it is secret, the worker may be allowed to
examine it, at his request and on condition of not divulging its contents. -/
def exameNaFaseSecreta (requerido condicaoDeNaoDivulgar deferido : Bool) : Bool :=
  requerido && condicaoDeNaoDivulgar && deferido

/-- Source: Lei 35/2014 [anexo] art. 200 n.º 2 (vigor 1900-01-01). A refusal is told to the worker within 3 days. -/
def limiteComunicacaoIndeferimento (indeferimento : Nat) : Nat := indeferimento + 3

/-- Source: Lei 35/2014 [anexo] art. 200 n.ºs 3 and 4 (vigor 1900-01-01). Certificates may be issued, despite the secrecy,
to defend legally protected interests and on a request that states the purpose; the instructor authorises them until
the end of the defence phase. Their publication may be forbidden. -/
def instrutorPodeAutorizarCertidao (f : Fase) (defesaDeInteresseProtegido requerimentoIndicaFim : Bool) : Bool :=
  f ≠ .posDefesa && defesaDeInteresseProtegido && requerimentoIndicaFim

/-- Source: Lei 35/2014 [anexo] art. 200 n.º 4 (vigor 1900-01-01). The certificate is free when the worker asks for it. -/
def custoCertidao (requeridaPeloTrabalhador : Bool) (emolumento : Cents) : Cents :=
  if requeridaPeloTrabalhador then 0 else emolumento

/-- Source: Lei 35/2014 [anexo] art. 200 n.º 5 (vigor 1900-01-01). A worker who divulges secret matter faces a new
disciplinary procedure. -/
def novoProcedimentoPorDivulgacao (divulgouMateriaSecreta : Bool) : Bool := divulgouMateriaSecreta

/-! ## 203 — nullities -/

inductive Nulidade | faltaAudienciaEmArtigosDeAcusacao | omissaoDiligenciasEssenciais | outra
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 203 n.ºs 1 and 2 (vigor 1900-01-01). Whether a nullity is cured: the two of n.º 1
never are; any other is if the worker did not complain of it by the final decision. -/
def suprida (n : Nulidade) (reclamadaAteDecisaoFinal : Bool) : Bool :=
  match n with
  | .outra => !reclamadaAteDecisaoFinal
  | _ => false

/-- Source: Lei 35/2014 [anexo] art. 203 n.º 3 (vigor 1900-01-01). Appeal to the member of the Government against the refusal
of evidence, lodged within 5 days. -/
def recursoProvaEmTempo (notificacaoIndeferimento interposicao : Nat) : Prop :=
  interposicao ≤ notificacaoIndeferimento + 5

inductive Resultado | pendente | procedente | improcedente
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 203 n.º 4 (vigor 1900-01-01). State of that appeal on day `hoje`: it goes up at once
and succeeds unless an express refusal is given within 10 days. `decisao` is the day of the decision and whether it
refuses the appeal. -/
def estadoRecurso203 (interposicao : Nat) (decisao : Option (Nat × Bool)) (hoje : Nat) : Resultado :=
  match decisao with
  | some (d, indefere) =>
      if d ≤ hoje ∧ d ≤ interposicao + 10 then (if indefere then .improcedente else .procedente)
      else if interposicao + 10 < hoje then .procedente else .pendente
  | none => if interposicao + 10 < hoje then .procedente else .pendente

/-- After the 10 days the appeal fails exactly when an express refusal was given in time; a late refusal has no effect. -/
theorem recurso203_falha_iff (i hoje : Nat) (dec : Option (Nat × Bool)) (h : i + 10 < hoje) :
    estadoRecurso203 i dec hoje = .improcedente ↔ ∃ d, dec = some (d, true) ∧ d ≤ i + 10 := by
  rcases dec with _ | ⟨d, b⟩
  · simp [estadoRecurso203, h]
  · by_cases hd : d ≤ i + 10
    · have : d ≤ hoje := by omega
      cases b <;> simp [estadoRecurso203, hd, this]
    · simp [estadoRecurso203, hd, h]
      omega

/-! ## 206 — reports and complaints -/

/-- Source: Lei 35/2014 [anexo] art. 206 n.ºs 1 and 2 (vigor 1900-01-01). Anyone who knows of the offence may report it to
any superior of the worker; a receiver without power to open the procedure sends the report at once to whoever has it. -/
def remeteImediatamente (recetorCompetenteParaInstaurar : Bool) : Bool := !recetorCompetenteParaInstaurar

/-- Five consecutive days in `faltas`, a list of working days of the worker numbered in order. -/
def cincoSeguidos (faltas : List Nat) : Bool :=
  faltas.any fun d => (List.range 5).all fun i => faltas.contains (d + i)

/-- Source: Lei 35/2014 [anexo] art. 206 n.º 3 (vigor 1900-01-01). The superior must report at once to the head of the
service a worker absent without justification for 5 consecutive days or 10 interpolated ones. `faltas` lists each such
day once; the article gives no period within which they must fall. -/
def participacaoPorFaltas (faltas : List Nat) : Bool := cincoSeguidos faltas || 10 ≤ faltas.length

/-- The related ground (297 n.º 3 g), outside this batch) for dismissal, which needs the 5
or 10 days to fall "dentro do mesmo ano civil". `ano` gives the calendar year of each day. -/
def fundamento297g (ano : Nat → Nat) (a : Nat) (faltas : List Nat) : Bool :=
  participacaoPorFaltas (faltas.filter fun d => ano d = a)

/-- Every worker in the situation of 297 n.º 3 g) must be reported under 206 n.º 3. -/
theorem fundamento_implica_participacao (ano : Nat → Nat) (a : Nat) (f : List Nat)
    (h : fundamento297g ano a f = true) : participacaoPorFaltas f = true := by
  unfold fundamento297g participacaoPorFaltas at *
  simp only [Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | h
  · left
    unfold cincoSeguidos at *
    simp only [List.any_eq_true, List.all_eq_true, List.contains_iff_mem, List.mem_filter] at h ⊢
    obtain ⟨d, hd, hall⟩ := h
    exact ⟨d, hd.1, fun i hi => (hall i hi).1⟩
  · right
    exact Nat.le_trans h (List.length_filter_le _ _)

/-- The converse fails: five consecutive days across New Year (days 0 to 2 in one year, 3 and 4 in the next) must be
reported but meet 297 n.º 3 g) in neither year. The list in 297 is only of examples ("nomeadamente"). -/
theorem cinco_faltas_na_passagem_de_ano :
    participacaoPorFaltas [0, 1, 2, 3, 4] = true ∧
    ∀ a, a ≤ 1 → fundamento297g (fun d => if d ≤ 2 then 0 else 1) a [0, 1, 2, 3, 4] = false := by decide

/-- Source: Lei 35/2014 [anexo] art. 206 n.º 4 (vigor 1900-01-01). The head of the service may treat the absence as
justified for disciplinary purposes, and close the report, when the worker proves reasons the head finds acceptable. -/
def podeArquivarParticipacao (provaDeMotivos consideradosAtendiveis : Bool) : Bool :=
  provaDeMotivos && consideradosAtendiveis

/-- Source: Lei 35/2014 [anexo] art. 206 n.º 6 (vigor 1900-01-01). The punishing authority reports the matter as a crime when
the report is unfounded and wilfully made to harm the worker, or contains defamatory or insulting matter. A
disciplinary procedure may be opened as well. -/
def participaCriminalmente (infundada dolosaParaPrejudicar difamatoriaOuInjuriosa : Bool) : Bool :=
  (infundada && dolosaParaPrejudicar) || difamatoriaOuInjuriosa

/-! ## 209 — challenge to the instructor -/

inductive Parentesco
  | linhaReta
  | colateral (grau : Nat)

/-- Relative in the direct line, or in the collateral line up to the 3rd degree. -/
def parenteProximo : Parentesco → Bool
  | .linhaReta => true
  | .colateral g => g ≤ 3

structure Circunstancias209 where
  /-- a) directly or indirectly affected by the offence. -/
  atingidoPelaInfracao : Bool := false
  /-- b) kinship of the instructor with the worker, the reporter, any offended worker or private person, or anyone who
  lives with one of them in economia comum. -/
  parentescosInstrutor : List Parentesco := []
  /-- c) pending court case with the instructor and the worker or the reporter as parties. -/
  processoPendente : Bool := false
  /-- d) creditor or debtor of the worker or the reporter. -/
  credorOuDevedor : Bool := false
  /-- d) kinship, with the worker or the reporter, of the people of whom the instructor is creditor or debtor. -/
  parentescosDosCredoresOuDevedores : List Parentesco := []
  /-- e) serious enmity or great intimacy between the worker and the instructor, or between the instructor and the
  reporter or the offended person. -/
  inimizadeGraveOuGrandeIntimidade : Bool := false
  /-- Opening words: another circumstance on which the instructor's impartiality may reasonably be doubted. -/
  outraCircunstancia : Bool := false

/-- Source: Lei 35/2014 [anexo] art. 209 n.º 1 a) to e) (vigor 1900-01-01). Grounds for challenging the instructor; the
list is of examples ("designadamente"). -/
def haFundamentoSuspeicao (c : Circunstancias209) : Bool :=
  c.atingidoPelaInfracao || c.parentescosInstrutor.any parenteProximo || c.processoPendente || c.credorOuDevedor ||
  c.parentescosDosCredoresOuDevedores.any parenteProximo || c.inimizadeGraveOuGrandeIntimidade || c.outraCircunstancia

inductive Interveniente | trabalhador | participante | ofendido
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 209 n.º 1 (vigor 1900-01-01). The worker and the reporter may raise the challenge. -/
def podeDeduzirSuspeicao (i : Interveniente) (c : Circunstancias209) : Bool :=
  (i = .trabalhador || i = .participante) && haFundamentoSuspeicao c

/-- Source: Lei 35/2014 [anexo] art. 209 n.º 2 (vigor 1900-01-01). The entity that ordered the
procedure decides, with reasons, within 48 hours: two days from the day of the challenge. -/
def decisaoSuspeicaoRegular (deducao decisao : Nat) (fundamentada : Bool) : Prop :=
  decisao ≤ deducao + 2 ∧ fundamentada = true

/-! ## 213 — end of the inquiry -/

structure ConclusaoInstrutor where
  factosConstituemInfracao : Bool
  trabalhadorAutor : Bool
  /-- Limitation, or another reason for which liability is not to be exacted. -/
  prescricaoOuOutroMotivo : Bool

inductive PecaFinal | relatorioComPropostaDeArquivamento | acusacao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 213 n.ºs 1 and 2 (vigor 1900-01-01). What the instructor must prepare once the inquiry
ends, and the last day: a report proposing to close the case within 5 days, sent at once to the entity that ordered
the procedure, or otherwise the accusation within 10 days. -/
def termoInstrucao (fimInstrucao : Nat) (c : ConclusaoInstrutor) : PecaFinal × Nat :=
  if !c.factosConstituemInfracao || !c.trabalhadorAutor || c.prescricaoOuOutroMotivo then
    (.relatorioComPropostaDeArquivamento, fimInstrucao + 5)
  else (.acusacao, fimInstrucao + 10)

/-- Source: Lei 35/2014 [anexo] art. 213 n.º 3 (vigor 1900-01-01). What the accusation must contain. -/
def acusacaoCompleta (factos tempoModoLugar atenuantesEAgravantes preceitosLegais sancoesAplicaveis : Bool) : Bool :=
  factos && tempoModoLugar && atenuantesEAgravantes && preceitosLegais && sancoesAplicaveis

/-! ## 214 — notification of the accusation -/

inductive FormaNotificacao | pessoal | cartaRegistadaComAviso | avisoDiarioRepublica
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 214 n.ºs 1 and 2 (vigor 1900-01-01). In person; if not possible, by registered letter
with acknowledgement; if neither is possible, by notice in the 2nd series of the Diário da República. -/
def formaNotificacao (pessoalPossivel cartaPossivel : Bool) : FormaNotificacao :=
  if pessoalPossivel then .pessoal else if cartaPossivel then .cartaRegistadaComAviso else .avisoDiarioRepublica

/-- Source: Lei 35/2014 [anexo] art. 214 n.º 1 (vigor 1900-01-01). Last day for the copy of the
accusation: 48 hours, which are two days. -/
def limiteCopiaAcusacao (acusacao : Nat) : Nat := acusacao + 2

/-- Source: Lei 35/2014 [anexo] art. 214 n.ºs 1, 2 and 4 (vigor 1900-01-01). Shortest and longest period, in days, that may be
set for the written defence: 10 to 20; up to 60 if the process is complex and the entity that ordered it authorises;
30 to 60 from publication when notified by notice in the Diário da República. -/
def prazoDefesa (f : FormaNotificacao) (complexo autorizado : Bool) : Nat × Nat :=
  match f with
  | .avisoDiarioRepublica => (30, 60)
  | _ => if complexo && autorizado then (10, 60) else (10, 20)

/-- Source: Lei 35/2014 [anexo] art. 214 n.º 3 (vigor 1900-01-01). The notice says only that a disciplinary procedure is
pending against the worker and the period for the defence. -/
def avisoRegular (mencionaPendencia indicaPrazo contemOutraMencao : Bool) : Bool :=
  mencionaPendencia && indicaPrazo && !contemOutraMencao

/-- The sanctions of 214 n.º 5 and 219 n.º 4: dismissal (despedimento disciplinar or demissão) and cessação da comissão de
serviço. -/
def sancaoExpulsivaOuCessacao (s : Sancao) : Bool := s = .despedimento || s = .ccs

structure Destinatarios where
  comissaoTrabalhadores : Bool
  associacaoSindical : Bool
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 214 n.ºs 5 and 6 (vigor 1900-01-01). Who else receives the copy of the accusation,
within the period of n.º 1, when `suscetiveis` (sanctions that may be applied) includes one of those sanctions: the
workers' commission and, for a union representative, also the union; nobody if the worker objected in writing during
the inquiry. -/
def copiaAcusacaoA (suscetiveis : List Sancao) (representanteSindical opostoPorEscritoNaInstrucao : Bool) :
    Destinatarios :=
  let d := suscetiveis.any sancaoExpulsivaOuCessacao && !opostoPorEscritoNaInstrucao
  ⟨d, d && representanteSindical⟩

/-! ## 218 — evidence offered by the worker -/

structure Testemunha where
  facto : Nat
  resideNoLugarDoProcesso : Bool
  /-- The worker undertook to bring the witness. -/
  compromissoDeApresentar : Bool

/-- Source: Lei 35/2014 [anexo] art. 218 n.º 1 (vigor 1900-01-01). The instructor may refuse, with reasons, steps that are
manifestly irrelevant and unnecessary (both are required). -/
def podeRecusarDiligencia (fundamentado manifestamenteImpertinente manifestamenteDesnecessaria : Bool) : Bool :=
  fundamentado && manifestamenteImpertinente && manifestamenteDesnecessaria

/-- Source: Lei 35/2014 [anexo] art. 218 n.º 2 (vigor 1900-01-01). No more than three witnesses are heard on each fact. -/
def respeitaLimiteTestemunhas (ts : List Testemunha) : Prop := ∀ f, ts.countP (·.facto = f) ≤ 3

/-- Source: Lei 35/2014 [anexo] art. 218 n.º 2 (vigor 1900-01-01). A witness may be heard through another administrative
authority if living elsewhere and if the worker does not undertake to bring the witness. -/
def ouvidaPorSolicitacao (t : Testemunha) : Bool := !t.resideNoLugarDoProcesso && !t.compromissoDeApresentar

/-- Source: Lei 35/2014 [anexo] art. 218 n.º 3 (vigor 1900-01-01). Witnesses may be refused when the instructor finds the
facts alleged by the worker sufficiently proved. -/
def podeRecusarInquiricao (factosAlegadosSuficientementeProvados : Bool) : Bool := factosAlegadosSuficientementeProvados

/-- Source: Lei 35/2014 [anexo] art. 218 n.ºs 5 and 7 (vigor 1900-01-01). The worker is notified of the hearing of witnesses
and the worker's lawyer may attend and take part. -/
def inquiricaoRegular (trabalhadorNotificado advogadoQuisIntervir advogadoAdmitido : Bool) : Bool :=
  trabalhadorNotificado && (!advogadoQuisIntervir || advogadoAdmitido)

/-- Source: Lei 35/2014 [anexo] art. 218 n.º 8 (vigor 1900-01-01). Longest period, in days, to hear the witnesses and gather
the other evidence: 20, or up to 40 by order when the hearings through another authority require it. -/
def prazoProva (ts : List Testemunha) (despacho exigidoPorEssasDiligencias : Bool) : Nat :=
  if despacho && exigidoPorEssasDiligencias && ts.any ouvidaPorSolicitacao then 40 else 20

/-- A worker who undertakes to bring every witness living elsewhere removes the only ground for going beyond 20 days. -/
theorem sem_prorrogacao_se_apresenta (ts : List Testemunha) (d e : Bool)
    (h : ∀ t ∈ ts, t.resideNoLugarDoProcesso = false → t.compromissoDeApresentar = true) : prazoProva ts d e = 20 := by
  have : ts.any ouvidaPorSolicitacao = false := by
    rw [List.any_eq_false]
    intro t ht
    cases hr : t.resideNoLugarDoProcesso
    · simp [ouvidaPorSolicitacao, h t ht hr]
    · simp [ouvidaPorSolicitacao, hr]
  simp [prazoProva, this]

/-! ## 219 — final report -/

/-- Source: Lei 35/2014 [anexo] art. 219 n.ºs 1 and 2 (vigor 1900-01-01). Last day of the final report: 5 days after the end
of the defence phase, or the longer period set by the deciding entity for a complex process, up to 20 days in all. -/
def limiteRelatorio (fimDefesa : Nat) (complexo : Bool) (prorrogadoPara : Option Nat) : Nat :=
  match prorrogadoPara with
  | some total => if complexo then fimDefesa + max 5 (min total 20) else fimDefesa + 5
  | none => fimDefesa + 5

/-- Source: Lei 35/2014 [anexo] art. 219 n.º 1 (vigor 1900-01-01). The report states whether the offences exist, their
classification and gravity and any sums to be repaid, and proposes either a sanction or closing the case. -/
def relatorioCompleto (existenciaMaterial qualificacaoEGravidade haImportanciasARepor indicaImportanciasEDestino
    propoeSancao propoeArquivamento : Bool) : Bool :=
  existenciaMaterial && qualificacaoEGravidade && (!haImportanciasARepor || indicaImportanciasEDestino) &&
  (propoeSancao != propoeArquivamento)

/-- Source: Lei 35/2014 [anexo] art. 219 n.º 3 (vigor 1900-01-01). Last day for sending the
process to the entity that ordered it: 24 hours (one day) after the report. -/
def limiteRemessa219 (relatorio : Nat) : Nat := relatorio + 1

/-- Source: Lei 35/2014 [anexo] art. 219 n.º 3 (vigor 1900-01-01). Last day for the
entity that ordered the procedure to send the process on to the one that can decide, when it cannot decide itself:
"dois dias" after receiving it. -/
def limiteRemessaAoCompetente219 (recebidoPelaEntidade : Nat) (competenteParaDecidir : Bool) : Option Nat :=
  if competenteParaDecidir then none else some (recebidoPelaEntidade + 2)

/-- Source: Lei 35/2014 [anexo] art. 219 n.ºs 4 and 5 (vigor 1900-01-01). Who receives a full copy of the process when one of
the gravest sanctions is proposed, unless the worker objected in writing during the inquiry. -/
def copiaProcessoA (proposta : Sancao) (representanteSindical opostoPorEscritoNaInstrucao : Bool) : Destinatarios :=
  copiaAcusacaoA [proposta] representanteSindical opostoPorEscritoNaInstrucao

/-- Source: Lei 35/2014 [anexo] art. 219 n.º 4 (vigor 1900-01-01). They may add a reasoned opinion within 5 days. -/
def limiteParecerSindical (apresentacao : Nat) : Nat := apresentacao + 5

/-! ## 220 — decision (times in days) -/

/-- A step ordered before the decision: the day of the order and the last day of the period it sets. -/
structure Passo where
  despacho : Nat
  termo : Nat

/-- The way to a decision. -/
structure Percurso where
  /-- Day on which the competent entity received the process. -/
  rececao : Nat
  /-- It agrees with the conclusions of the final report. -/
  concorda : Bool
  novasDiligencias : Option Passo := none
  /-- Opinion of the superior or of units of the service (n.º 2). -/
  parecer : Option Passo := none

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 1 (vigor 1900-01-01). The analysis starts once the opinion of 219 n.º 4 is added
or its 5 days have passed, where that opinion applies. -/
def podeAnalisar (apresentadoAEstruturas : Option Nat) (parecerJunto : Bool) (hoje : Nat) : Bool :=
  match apresentadoAEstruturas with
  | none => true
  | some a => parecerJunto || limiteParecerSindical a < hoje

/-- Source: Lei 35/2014 [anexo] art. 220 n.ºs 2 and 3 (vigor 1900-01-01). The orders for new inquiries or for an opinion are
made within 30 days of receipt (n.º 3). -/
def despachosEmTempo (p : Percurso) : Prop :=
  (∀ s, p.novasDiligencias = some s → s.despacho ≤ p.rececao + 30) ∧
  (∀ s, p.parecer = some s → s.despacho ≤ p.rececao + 30)

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 2 (vigor 1900-01-01). The period for the opinion is at most 10 days. -/
def prazoParecerRegular (p : Percurso) : Prop := ∀ s, p.parecer = some s → s.termo ≤ s.despacho + 10

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 4 a), b) and c) (vigor 1900-01-01). The starting dates of the 30 days for the
decision that apply to the case, exactly as listed. -/
def datasIniciais (p : Percurso) : List Nat :=
  (if p.concorda then [p.rececao] else []) ++ (p.novasDiligencias.map (·.termo)).toList ++
  (p.parecer.map (·.termo)).toList

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 4 (vigor 1900-01-01). Last day for the decision: 30 days from the latest
applicable starting date, or `none` if the article gives no starting date. -/
def limiteDecisao (p : Percurso) : Option Nat := (datasIniciais p).max?.map (· + 30)

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 6 (vigor 1900-01-01). The right to apply the sanction lapses if an order of n.º 3
was late or the decision (made on day `d`) is later than n.º 4 allows. -/
def caducou (p : Percurso) (d : Nat) : Prop :=
  ¬ despachosEmTempo p ∨ ∃ l, limiteDecisao p = some l ∧ l < d

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 4 (vigor 1900-01-01). Reasons are always required when the decision does not
agree with the proposal of the report. -/
def fundamentacaoSuficiente (concordante fundamentada : Bool) : Bool := concordante || fundamentada

/-- Source: Lei 35/2014 [anexo] art. 220 n.º 5 (vigor 1900-01-01). Whether a fact may be relied on in the decision: it is in
the accusation or in the worker's answer, or it excludes or mitigates the worker's liability. -/
def factoInvocavel (naAcusacao naRespostaDoTrabalhador excluiDirimeOuAtenua : Bool) : Bool :=
  naAcusacao || naRespostaDoTrabalhador || excluiDirimeOuAtenua

/-- FINDING. Article 220 n.º 4 gives no starting date exactly when the entity disagrees with the report and orders
neither new inquiries nor an opinion. -/
theorem sem_inicio_iff (p : Percurso) :
    limiteDecisao p = none ↔ p.concorda = false ∧ p.novasDiligencias = none ∧ p.parecer = none := by
  rcases p with ⟨r, c, n, o⟩
  cases c <;> cases n <;> cases o <;> simp [limiteDecisao, datasIniciais]

/-- FINDING (reading: the three dates of n.º 4 are exhaustive). Hence the lapse of n.º 6 cannot be established when the
entity simply disagrees, however late the decision; the 30 days exist but have no starting date. -/
theorem discordancia_nunca_caduca (rececao d : Nat) : ¬ caducou ⟨rececao, false, none, none⟩ d := by
  simp [caducou, despachosEmTempo, limiteDecisao, datasIniciais]

/-- An entity that agrees, with the same facts, loses the right after 30 days. -/
theorem concordancia_caduca_iff (rececao d : Nat) : caducou ⟨rececao, true, none, none⟩ d ↔ rececao + 30 < d := by
  simp [caducou, despachosEmTempo, limiteDecisao, datasIniciais]

/-- The reading by analogy: the date of receipt is used when n.º 4 gives none. -/
def limiteDecisaoPorAnalogia (p : Percurso) : Nat := (limiteDecisao p).getD (p.rececao + 30)

/-- That reading changes only the case without a starting date. -/
theorem prazo_por_analogia (p : Percurso) (l : Nat) (h : limiteDecisao p = some l) :
    limiteDecisaoPorAnalogia p = l := by simp [limiteDecisaoPorAnalogia, h]

/-- Where n.º 4 gives no starting date, that reading ends the period 30 days after receipt. -/
theorem prazo_por_analogia_sem_data (p : Percurso) (h : limiteDecisao p = none) :
    limiteDecisaoPorAnalogia p = p.rececao + 30 := by
  simp [limiteDecisaoPorAnalogia, h]

/-- Without new inquiries, a decision that has not lapsed comes at most 70 days after receipt if there is a starting date. -/
theorem decisao_maximo_70 (p : Percurso) (d : Nat) (hn : p.novasDiligencias = none) (hs : limiteDecisao p ≠ none)
    (hp : prazoParecerRegular p) (h : ¬ caducou p d) : d ≤ p.rececao + 70 := by
  rcases p with ⟨r, c, n, o⟩
  simp only at hn; subst hn
  simp only [caducou, not_or, Classical.not_not] at h
  obtain ⟨⟨_, h2⟩, h3⟩ := h
  cases o with
  | none =>
    cases c
    · simp [limiteDecisao, datasIniciais] at hs
    · simp [limiteDecisao, datasIniciais] at h3 ⊢; omega
  | some s =>
    have a1 := h2 s rfl
    have a2 := hp s rfl
    cases c
    · simp [limiteDecisao, datasIniciais] at h3 a1 ⊢; omega
    · simp [limiteDecisao, datasIniciais] at h3 a1 ⊢; omega

/-- The 5 days of the workers' structures run inside the 30 days of an entity that agrees with the report: if they send
no opinion and the process was shown to them more than 24 days after receipt, no valid decision is possible. 219 n.º 4
sets no date for showing it to them. -/
theorem parecer_sindical_consome_prazo (rececao apresentacao d : Nat) (h : rececao + 24 < apresentacao)
    (ha : podeAnalisar (some apresentacao) false d = true) : caducou ⟨rececao, true, none, none⟩ d := by
  rw [concordancia_caduca_iff]
  simp [podeAnalisar, limiteParecerSindical] at ha
  omega

/-! ## 222 — notification of the decision -/

/-- Source: Lei 35/2014 [anexo] art. 222 n.º 1 (vigor 1900-01-01). The decision is notified in the ways of the accusation. -/
def formaNotificacaoDecisao (pessoalPossivel cartaPossivel : Bool) : FormaNotificacao :=
  formaNotificacao pessoalPossivel cartaPossivel

/-- Sanctions that imply suspension or cessation of functions. -/
def implicaSuspensaoOuCessacao (s : Sancao) : Bool := s = .suspensao || sancaoExpulsivaOuCessacao s

/-- Source: Lei 35/2014 [anexo] art. 222 n.º 2 (vigor 1900-01-01). Most days by which the notification may be put off: 30,
with authorisation of the deciding entity, for a sanction implying suspension or cessation of functions whose execution
would harm the service more than the worker's staying; otherwise none. -/
def adiamentoMaximo (s : Sancao) (autorizado inconvenientesMaisGraves : Bool) : Nat :=
  if implicaSuspensaoOuCessacao s && autorizado && inconvenientesMaisGraves then 30 else 0

/-- Source: Lei 35/2014 [anexo] art. 222 n.ºs 3 and 4 (vigor 1900-01-01). Others who are told: the instructor, on the same
date; the reporter, on the same date and if he asked; the workers' commission and the union when the process had been
presented to the workers' structures. -/
structure Notificados where
  instrutor : Bool
  participante : Bool
  comissaoTrabalhadoresESindicato : Bool
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 222 n.ºs 3 and 4 (vigor 1900-01-01). See `Notificados`. -/
def outrosNotificados (participanteRequereu apresentadoAEstruturas : Bool) : Notificados :=
  ⟨true, participanteRequereu, apresentadoAEstruturas⟩

end Law.Acts.Lei_35_2014.P003
