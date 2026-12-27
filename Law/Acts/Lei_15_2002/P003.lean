import Law.Common
import Law.Processo.Administrativo
import Law.Prazos.Auxiliares

/-!
# CPTA (Lei 15/2002 [anexo]), arts. 123–173: cautelares, recursos, execução de sentenças

## Articles formalized
123, 126, 128, 131, 132, 134, 136 (cautelares, prova antecipada, conflitos); 144, 146, 147, 148, 149,
151, 152 (recursos); 161, 162, 164, 165, 166, 169, 170, 171, 172, 173 (execução). None is triaged.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). The calendar is a parameter (`Cal`): which days fall in
  férias judiciais and on which days the courts are open. Procedural deadlines in days follow
  CPC (Lei 41/2013) art. 138: continuous, suspended in férias except in urgent processes, and the
  end moves to the next open day. Cautelar processes are urgent (CPTA 36 n.º 1 f)).
* Deadlines in months/years end on the corresponding day (CC 279 c), `addMonths`) and move to the
  next open day. No suspension in férias is applied to them.
* 123 n.º 1 a) and c) and n.º 2, 126 n.º 2, 136, 161 n.º 4, 164 n.º 2 and 170 n.º 2: the act is done
  in court, so the end also passes the férias judiciais (CC 279 e), second part, and 296;
  `Cal.emJuizo`). The request of 161 n.º 3 goes to the public entity, and they do not count. The
  other reading: the application may be filed during the judicial holidays, so they are not equated
  to Sundays.
* 123 n.º 2: whether the 90 days are suspended in férias (`susp`) is a parameter: they are a period
  for bringing an action, or one of the cautelar process, which is urgent.
* 134, 165 and 171: whether the anticipated evidence is urgent is a parameter (`urg`); the execution
  is counted as not urgent.
* 161 n.º 4: the three months are the Administration's, so the end passes from a Saturday, Sunday
  or holiday (CPA 87 f)) and silence exists only after it. The court is open from the refusal
  («Indeferida a pretensão»), notified or not, and the two months run from its notification (CPA
  160, CPTA 59 n.º 2); on the letter, they run from the refusal.
* 165 n.º 3 to n.º 5: an exequente who agrees «pode, desde logo, pedir» the compensation, but need
  not. The opposition is then decided (n.º 5) without the inquiries of n.º 4, which suppose that he
  does not agree.
* 126 n.º 2 fixes when the claim is late; one made before the notification of 125 n.º 1, once the
  measure has ceased, is accepted.
* 128: when the court finds the reasons of the resolution unfounded, the prohibition and the duty to
  prevent the execution return from that moment (n.º 3). On the letter of n.º 1, the resolution sent
  lifts them for good and only the execution is undue.
* 166 n.º 3: the 30 days to order the payment are the Administration's, for a fixed sum, and count
  in dias úteis like those of 170 n.º 1. Two other readings: a period of the process, suspended in
  férias, or consecutive days. Notified on 1 July 2026, the last day is 12 August, 16 September or
  31 July.
* "Prazo procedimental" (162, 170) is counted in dias úteis (CPA 87 b), c) and f),
  `Law.Prazos.cpaEnd`), with the national calendar (`Law.Prazos.calendario`): municipal holidays and
  tolerância de ponto are left out.
* 172 n.º 4: the 30 days of the CSTAF are dias úteis or continuous days (`fimOrdem172`). Continuous,
  an end on a Sunday or holiday passes to the next working day (CC 279 e)).
* What the statute leaves to judgment (urgência especial, identidade dos casos, gravidade dos danos,
  justo receio, ...) is a named `Bool`; the two sides of a weighing of damages are abstract `Int`s.
* Where the text does not say from when the court's own deadline runs (123 n.º 5, 131 n.º 1,
  165 n.º 5, 166 n.º 2, 171 n.º 4), the starting moment is a parameter called `inicio`.
* 123 n.º 1 c): if the law allows no new process, the case is read as lapsing at once.
* 132 n.º 4 makes the grant depend on the judgment "quanto a saber se" the damages of adoption are
  superior, without saying which answer leads to the grant. `criterio132_leituras` shows that taking
  the superiority as the condition of the *grant* yields exactly the opposite of 120 n.º 2. The
  coherent direction is used.
* 144 n.º 4 with 147: whether the extra 10 days are halved in urgent processes
  (`urgente_gravada_assimetria`), and how an odd number of days is halved (`metade_leituras`), are
  parameters.
* 164 n.º 4 d): issuing an administrative act is treated as an infungible performance.
* 161 n.º 4: the silence limb is read as fixed once three months have passed without a decision, so
  a later express refusal does not reopen the two months.

## Findings
* `remanescente_sem_ordem_literal`: depends on the reading. Art. 172 n.º 4 has the CSTAF issue the
  payment order «Quando não tenha sido requerida a compensação de créditos entre exequente e
  Administração obrigada». If asking for the set-off closes that way for the whole credit, a
  creditor of the State whose credit exceeds his debt is left with a balance for which n.º 4 gives
  no order. If n.º 4 is closed only for the part that is set off, he asks for the execution of the
  rest under art. 170 n.º 2 b), «A execução do seu crédito, nos termos dos n.os 3 e seguintes do
  artigo 172.º», and there is no gap; art. 170 n.º 2 lists the two requests and does not say that
  one excludes the other.

## Other results
`janela161_fecha_antes`, `invocacao_antecipa`, `resolucao_tardia_nao_sana`, `sancao_atinge_rmmg`,
`sta_contra_tca_fora`, `garantia_e_pedido_exclusivos`, `semPrazo_sem_transito`.

## Left out
Purely descriptive content of the rules, mentioned in the docstrings only: 131 n.º 3 (means of
hearing), 146 n.º 1's purposes beyond a `Bool`, 148 n.º 3 (access to the file), 152 n.º 2 (content of
the alegação), 165 n.º 4 / 166 n.º 2 / 171 n.º 3 (vista aos adjuntos). Whether the 15 days of
147 n.º 1 also displace the 30 days of 152 n.º 1, and whether 120 n.º 1 applies beside 132 n.º 4, are not
decided.
-/

namespace Law.Acts.Lei_15_2002.P003
open Law Law.Processo.Administrativo

/-! ## 0. Counting -/

/-- Court calendar: days in férias judiciais and days on which the courts are open. -/
structure Cal where
  ferias : Nat → Bool
  aberto : Nat → Bool

/-- Days that count among the `k` days after the event day `s` (event day excluded). In an urgent
process every day counts; otherwise days in férias judiciais do not. -/
def decorridos (c : Cal) (urg : Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => decorridos c urg s k + if urg || !c.ferias (s + k + 1) then 1 else 0

/-- Source: Lei 41/2013 [anexo] art. 138 n.º 1 (vigor 1900-01-01). An act on day `t` is within a
procedural deadline of `n` days from event day `s`: no open day before `t` already completed the
`n` counted days (this includes the transfer of the end to the next open day, n.º 2). -/
def aTempo (c : Cal) (urg : Bool) (s n t : Nat) : Prop :=
  ∀ k, s + k < t → c.aberto (s + k) = true → decorridos c urg s k < n

/-- An act on day `t` is within a deadline whose nominal last day is `fim`, moved to the next open
day when `fim` is closed. -/
def aTempoFim (c : Cal) (fim t : Nat) : Prop :=
  ∀ u, u < t → fim ≤ u → c.aberto u = false

/-- The calendar of an act in court: the days in férias judiciais are closed too.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def Cal.emJuizo (c : Cal) : Cal := { c with aberto := fun d => c.aberto d && !c.ferias d }

/-- Nominal last day of a period of `m` months from event day `s` (CC art. 279 c)). -/
def fimMeses (s m : Nat) : Nat := (addMonths (Date.ofDays s) m).toDays

example : Date.ofDays (fimMeses (Date.toDays ⟨2024, 2, 29⟩) 12) = ⟨2025, 2, 28⟩ := by decide +kernel

theorem decorridos_le (c : Cal) (urg : Bool) (s k : Nat) : decorridos c urg s k ≤ k := by
  induction k with
  | zero => simp [decorridos]
  | succ k ih => simp only [decorridos]; split <;> omega

/-- Whatever the calendar, an act up to calendar day `s + n` is in time. -/
theorem aTempo_minimo (c : Cal) (urg : Bool) (s n t : Nat) (h : t ≤ s + n) : aTempo c urg s n t := by
  intro k hk _
  have := decorridos_le c urg s k
  omega

theorem aTempoFim_antes (c : Cal) (fim t t' : Nat) (h : t' ≤ t) (ht : aTempoFim c fim t) :
    aTempoFim c fim t' := fun u hu => ht u (by omega)

/-! ## 1. Cautelares -/

/-- Deadline for using the main remedy: fixed by law (nominal last day), or none, in which case the
period of 123 n.º 2 runs from the trânsito em julgado of the decision (`none` = not yet final). -/
inductive PrazoMeio
  | legal (fim : Nat)
  | semPrazo (transito : Option Nat)

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 2 (vigor 2015-12-01). When the main remedy has no
deadline, it must be used within 90 days from the trânsito em julgado of the decision. `susp`: the
period is suspended in férias judiciais. -/
def meioATempo (c : Cal) (susp : Bool) : PrazoMeio → Nat → Prop
  | .legal fim, t => aTempoFim c.emJuizo fim t
  | .semPrazo none, _ => True
  | .semPrazo (some s), t => aTempo c.emJuizo (!susp) s 90 t

/-- Facts relevant to 123 n.º 1, as known on the day of assessment. -/
structure Estado123 where
  prazo : PrazoMeio
  /-- day on which the applicant used the appropriate main remedy -/
  uso : Option Nat
  /-- day since which the main process (or an incident on which it depends) has been stopped by the
  applicant's negligence -/
  paradoDesde : Option Nat
  /-- main process ended by extinção da instância -/
  instanciaExtinta : Bool
  /-- nominal last day for a new process, `none` if the law allows none -/
  prazoNovoProcesso : Option Nat
  novoProcesso : Option Nat
  direitoExtinto : Bool
  /-- final (transitada) decision ending the main process, unfavourable to the applicant -/
  decisaoFinalDesfavoravel : Bool
  /-- last day of the measure, when it was granted until a fixed day -/
  termoFinal : Option Nat
  condicaoResolutiva : Bool

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 1 a) (vigor 2015-12-01). On day `t` the deadline for the
main remedy has passed and the remedy was not used in time. -/
def causaA (c : Cal) (susp : Bool) (e : Estado123) (t : Nat) : Prop :=
  ¬ meioATempo c susp e.prazo t ∧ ∀ u, e.uso = some u → ¬ meioATempo c susp e.prazo u

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 1 b) (vigor 2015-12-01). The main remedy was used but the
process has been stopped for more than three months through the applicant's negligence. -/
def causaB (e : Estado123) (t : Nat) : Prop :=
  e.uso.isSome = true ∧ ∃ p, e.paradoDesde = some p ∧ fimMeses p 3 < t

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 1 c) (vigor 2015-12-01). The main process ended by extinção
da instância and no new process was brought within the period fixed for it. -/
def causaC (c : Cal) (e : Estado123) (t : Nat) : Prop :=
  e.uso.isSome = true ∧ e.instanciaExtinta = true ∧
    match e.prazoNovoProcesso with
    | none => True
    | some fim =>
      ¬ aTempoFim c.emJuizo fim t ∧ ∀ u, e.novoProcesso = some u → ¬ aTempoFim c.emJuizo fim u

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 1 (vigor 2015-12-01). Cautelar processes are extinguished
and decreed measures lapse in any of cases a) to f) (g) is revoked). -/
def caduca123 (c : Cal) (susp : Bool) (e : Estado123) (t : Nat) : Prop :=
  causaA c susp e t ∨ causaB e t ∨ causaC c e t ∨ e.direitoExtinto = true ∨
    e.decisaoFinalDesfavoravel = true ∨ (∃ f, e.termoFinal = some f ∧ f < t) ∨
    e.condicaoResolutiva = true

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 3 (vigor 2015-12-01). The court recognises the extinction or
lapse, of its own motion or on a reasoned request of any interested person, after hearing the
parties. -/
def reconhece123 (caducou oficioso pedidoFundamentadoInteressado partesOuvidas : Bool) : Bool :=
  caducou && (oficioso || pedidoFundamentadoInteressado) && partesOuvidas

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 4 (vigor 2015-12-01). The applicant of the measure, notified
on day `notif` of the request, answers within seven days (urgent process). -/
def resposta123 (c : Cal) (notif t : Nat) : Prop := aTempo c true notif 7 t

/-- Source: Lei 15/2002 [anexo] art. 123 n.º 5 (vigor 2015-12-01). The judge decides within five days
once the necessary inquiries are concluded (`inicio`). -/
def decisao123 (c : Cal) (inicio t : Nat) : Prop := aTempo c true inicio 5 t

/-- While the decision is not final, a remedy without its own deadline (e.g. against a null act)
can never be late, so case a) cannot occur on any day. -/
theorem semPrazo_sem_transito (c : Cal) (susp : Bool) (e : Estado123) (t : Nat)
    (h : e.prazo = .semPrazo none) : ¬ causaA c susp e t := by
  intro hA; apply hA.1; rw [h]; trivial

/-- Source: Lei 15/2002 [anexo] art. 126 n.º 1 (vigor 2015-12-01). The applicant answers for the
damage caused, with dolo or gross negligence, to the respondent and the contrainteressados
(without prejudice to the taxa sancionatória excecional of CPC 531). `podePedir126` checks only
the time of the claim, not these conditions. -/
def responde126 (danoAoRequeridoOuContrainteressado dolo negligenciaGrosseira : Bool) : Bool :=
  danoAoRequeridoOuContrainteressado && (dolo || negligenciaGrosseira)

/-- Source: Lei 15/2002 [anexo] art. 126 n.º 2 (vigor 2015-12-01). When the measures ceased (day
`cessacao`) for a cause other than the execution of a main decision favourable to the applicant, the
Administration or the injured third parties may claim the compensation within one year from the
notification of 125 n.º 1 (`notif`; `none`: not notified yet). -/
def podePedir126 (c : Cal) (cessouPorExecucaoFavoravel : Bool) (cessacao : Nat)
    (notif : Option Nat) (t : Nat) : Prop :=
  cessouPorExecucaoFavoravel = false ∧ cessacao ≤ t ∧
    ∀ n, notif = some n → aTempoFim c.emJuizo (fimMeses n 12) t

/-- Source: Lei 15/2002 [anexo] art. 126 n.º 3 (vigor 2015-12-01). Once the year of n.º 2 has
passed with no compensation claimed in it (`pedido`: the day of the claim), the release of the
guarantee, if there is one, is authorised. -/
def levantaGarantia126 (c : Cal) (garantia cessouPorExecucaoFavoravel : Bool) (cessacao : Nat)
    (pedido notif : Option Nat) (t : Nat) : Prop :=
  garantia = true ∧ cessouPorExecucaoFavoravel = false ∧ cessacao ≤ t ∧
    ∃ n, notif = some n ∧ ¬ aTempoFim c.emJuizo (fimMeses n 12) t ∧
      ∀ u, pedido = some u → ¬ aTempoFim c.emJuizo (fimMeses n 12) u

/-- The guarantee is never released on a day on which compensation can still be claimed. -/
theorem garantia_e_pedido_exclusivos (c : Cal) (garantia favoravel : Bool) (cessacao : Nat)
    (pedido notif : Option Nat) (t : Nat) :
    ¬ (podePedir126 c favoravel cessacao notif t ∧
      levantaGarantia126 c garantia favoravel cessacao pedido notif t) := by
  rintro ⟨⟨_, _, hprazo⟩, _, _, _, n, hn, hfora, _⟩
  exact hfora (hprazo n hn)

/-- The measure ceased on 2 March 2026 and the lapse was notified on 20 April: a claim of 1 April is
in time. -/
example (c : Cal) : podePedir126 c false (Date.toDays ⟨2026, 3, 2⟩)
    (some (Date.toDays ⟨2026, 4, 20⟩)) (Date.toDays ⟨2026, 4, 1⟩) := by
  refine ⟨rfl, by decide +kernel, fun n hn u hu hf => ?_⟩
  cases hn
  have hfim : Date.toDays ⟨2026, 4, 1⟩ ≤ fimMeses (Date.toDays ⟨2026, 4, 20⟩) 12 := by
    decide +kernel
  omega

/-- After the citação (moment `citacao`) neither the authority nor the beneficiaries may start or
continue execution at moment `t`, unless a reasoned resolution has been sent to the court
(`remessa`) and its reasons have not been found unfounded (`improcedencia`). It lasts while the
cautelar process is pending (`fimProcesso`: its last moment, `none` if pending).

Source: Lei 15/2002 [anexo] art. 128 n.º 1 e n.º 3 (vigor 2019-11-16). -/
def proibida128 (citacao : Nat) (remessa fimProcesso improcedencia : Option Nat) (t : Nat) : Prop :=
  citacao < t ∧ (∀ f, fimProcesso = some f → t ≤ f) ∧
    ¬ ∃ r, remessa = some r ∧ r ≤ t ∧ ∀ i, improcedencia = some i → t < i

/-- Source: Lei 15/2002 [anexo] art. 128 n.º 2 (vigor 2019-11-16). The authority must urgently
prevent the services or the interested persons from executing the act whenever execution is
prohibited. -/
def deveImpedir128 (citacao : Nat) (remessa fimProcesso improcedencia : Option Nat) (t : Nat) :
    Prop :=
  proibida128 citacao remessa fimProcesso improcedencia t

/-- Source: Lei 15/2002 [anexo] art. 128 n.º 3 (vigor 2019-11-16). Execution after the citação is undue
when the resolution is missing or the court finds its reasons unfounded, also for what was executed
before that finding. -/
def indevida128 (citacao : Nat) (remessa fimProcesso improcedencia : Option Nat) (t : Nat) : Prop :=
  proibida128 citacao remessa fimProcesso improcedencia t ∨
    (citacao < t ∧ (∀ f, fimProcesso = some f → t ≤ f) ∧ improcedencia.isSome = true)

/-- Resolution sent at moment 5 and found unfounded at moment 8: at 7 there is no prohibition,
though the execution turns out undue; at 10 the authority must prevent it again. -/
example : ¬ proibida128 1 (some 5) none (some 8) 7 ∧ indevida128 1 (some 5) none (some 8) 7 ∧
    deveImpedir128 1 (some 5) none (some 8) 10 := by
  simp [proibida128, indevida128, deveImpedir128]

/-- Source: Lei 15/2002 [anexo] art. 128 n.º 4 (vigor 2019-11-16). The interested person may ask the court
of the suspension process to declare acts of undue execution ineffective, until the decision of that
process is final (n.º 5: in the same file). -/
def podePedirIneficacia128 (execucaoIndevida : Prop) (transito : Option Nat) (t : Nat) : Prop :=
  execucaoIndevida ∧ ∀ f, transito = some f → t ≤ f

/-- Source: Lei 15/2002 [anexo] art. 128 n.º 6 (vigor 2019-11-16). The authority and the
contrainteressados are heard within five days; the decision is then immediate. -/
def audicao128 (c : Cal) (notif t : Nat) : Prop := aTempo c true notif 5 t

/-- n.º 1 sets no deadline for the resolution, but sending it later does not cure what was executed
between the citação and the sending, even if its reasons are upheld. -/
theorem resolucao_tardia_nao_sana (cit r t : Nat) (f : Option Nat) (h1 : cit < t) (h2 : t < r)
    (h3 : ∀ x, f = some x → t ≤ x) :
    indevida128 cit (some r) f none t := by
  left
  refine ⟨h1, h3, ?_⟩
  rintro ⟨r', hr, hle, _⟩
  cases hr
  omega

/-- When the provisional measure is being considered. -/
inductive Momento131 | despachoLiminar | pendencia (alteracaoSuperveniente : Bool)

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 1 (vigor 2015-12-01). The judge may provisionally decree the
requested or a more adequate measure, on request or ex officio, given special urgency capable of
producing a facto consumado: in the liminar order or (n.º 2) during the process on the ground of a
supervening change of the factual or legal premises. -/
def podeDecretarProvisorio (urgenciaEspecial riscoFactoConsumado : Bool) : Momento131 → Bool
  | .despachoLiminar => urgenciaEspecial && riscoFactoConsumado
  | .pendencia alt => urgenciaEspecial && riscoFactoConsumado && alt

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 1 (vigor 2015-12-01). The provisional decree is due within 48
hours (both moments in hours). Counted to the letter; CC 279 d) and CPA 87 e) read 48 hours as two
days. -/
def decreto131ATempo (inicioHoras tHoras : Nat) : Prop := tHoras ≤ inicioHoras + 48

/-- Decisions taken under art. 131. -/
inductive Decisao131 | decretamento | levantamentoOuAlteracao

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 4 (vigor 2015-12-01). The provisional decree cannot be
challenged; decisions on its lifting or alteration can, in general terms (n.º 7). -/
def impugnavel131 : Decisao131 → Bool
  | .decretamento => false
  | .levantamentoOuAlteracao => true

/-- Source: Lei 15/2002 [anexo] art. 120 n.º 2 (vigor 2019-11-16). A measure is refused when the damage of
granting it exceeds that of refusing it and cannot be avoided or mitigated by other measures. -/
def recusa120 (danosConcessao danosRecusa : Int) (evitavelPorOutras : Bool) : Prop :=
  danosConcessao > danosRecusa ∧ evitavelPorOutras = false

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 6 (vigor 2015-12-01). During the process, on a reasoned
request of the respondents, the provisional measure is lifted or altered under the test of
120 n.º 2, after hearing the applicant and taking the evidence considered necessary. -/
def levanta131 (pendente requerimentoFundamentado requerenteOuvido provaProduzida : Bool)
    (danosConcessao danosRecusa : Int) (evitavelPorOutras : Bool) : Prop :=
  pendente = true ∧ requerimentoFundamentado = true ∧ requerenteOuvido = true ∧
    provaProduzida = true ∧ recusa120 danosConcessao danosRecusa evitavelPorOutras

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 6 (vigor 2015-12-01). The applicant is heard for five days. -/
def audicao131 (c : Cal) (notif t : Nat) : Prop := aTempo c true notif 5 t

/-- Source: Lei 15/2002 [anexo] art. 131 n.º 5 (vigor 2015-12-01). The decree is notified at once to those
who must comply; on non-compliance 128 n.os 4 to 6 apply: the interested person may ask for a
declaration of ineffectiveness until the decision is final. -/
def incumprimento131 (incumpriu : Prop) (transito : Option Nat) (t : Nat) : Prop :=
  podePedirIneficacia128 incumpriu transito t

/-- Source: Lei 15/2002 [anexo] art. 132 n.º 1 (vigor 2015-12-01). Art. 132 governs cautelar processes
on contract-formation procedures that fall outside arts. 100 to 103-B. -/
def ambito132 (formacaoDeContrato abrangidoPor100a103B : Bool) : Bool :=
  formacaoDeContrato && !abrangidoPor100a103B

/-- Source: Lei 15/2002 [anexo] art. 132 n.º 3 (vigor 2015-12-01). The authority and the
contrainteressados answer within seven days (the application must already carry all the evidence,
n.º 2). -/
def resposta132 (c : Cal) (citacao t : Nat) : Prop := aTempo c true citacao 7 t

/-- Direction of the test in 132 n.º 4: the superiority of the damage of adoption bars the grant
(as in 120 n.º 2), or is the condition of the grant. -/
inductive Leitura132 | obsta | condicao
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 132 n.º 4 (vigor 2015-12-01). The grant depends on the court's
judgment of probability whether the damage of adopting the measure is superior to that of not
adopting it, with no other measure able to avoid or mitigate it. -/
def concede132 (l : Leitura132) (danosAdocao danosNaoAdocao : Int) (evitavelPorOutras : Bool) : Prop :=
  match l with
  | .obsta => ¬ (danosAdocao > danosNaoAdocao ∧ evitavelPorOutras = false)
  | .condicao => danosAdocao > danosNaoAdocao ∧ evitavelPorOutras = false

/-- The text does not state the direction; with `condicao` the measure would be granted exactly when
120 n.º 2 orders its refusal, with `obsta` exactly when it does not. -/
theorem criterio132_leituras (a n : Int) (e : Bool) :
    (concede132 .condicao a n e ↔ recusa120 a n e) ∧
    (concede132 .obsta a n e ↔ ¬ recusa120 a n e) := ⟨Iff.rfl, Iff.rfl⟩

/-- Source: Lei 15/2002 [anexo] art. 132 n.º 5 (vigor 2015-12-01). When the illegality of specifications in
the procedure documents, invoked as ground of the main process, is shown, the judge may order their
immediate correction and so decide the merits, under art. 121. -/
def podeCorrigir132 (ilegalidadeDemonstrada fundamentoDoPrincipal requisitos121 : Bool) : Bool :=
  ilegalidadeDemonstrada && fundamentoDoPrincipal && requisitos121

/-- Kinds of evidence in 134 n.º 1. -/
inductive Prova134 | depoimento | pericial | inspecao | outra
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 134 n.º 1 (vigor 2003-02-22). Testimony, expert evidence or
inspection may be taken before the process is brought if there is justified fear that it will become
impossible or very difficult; n.º 6 extends n.os 1 to 4 to processes already brought, so the stage
is irrelevant. -/
def provaAntecipada (justoReceio : Bool) (p : Prova134) : Bool := justoReceio && p != .outra

/-- The application for anticipated evidence. -/
structure Requerimento134 where
  duplicados : Nat
  pessoasACitarOuNotificar : Nat
  justificaNecessidade : Bool
  factosPrecisos : Bool
  meiosDeProva : Bool
  haPessoasAOuvir : Bool
  identificaPessoasAOuvir : Bool
  pedidoEFundamentosDaCausa : Bool
  indicaContraQuem : Bool

/-- Source: Lei 15/2002 [anexo] art. 134 n.º 2 (vigor 2003-02-22). Required content: one copy for each
person to be cited or notified, justification, facts, means of proof, persons to be heard (if any),
the claim and grounds, and the person or body against whom the evidence is to be used. -/
def requerimento134Regular (r : Requerimento134) : Bool :=
  decide (r.pessoasACitarOuNotificar ≤ r.duplicados) && r.justificaNecessidade && r.factosPrecisos &&
    r.meiosDeProva && (!r.haPessoasAOuvir || r.identificaPessoasAOuvir) &&
    r.pedidoEFundamentosDaCausa && r.indicaContraQuem

/-- Source: Lei 15/2002 [anexo] art. 134 n.º 3 (vigor 2003-02-22). The person or body is notified to take
part or to oppose within three days. `urg`: whether the process is urgent. -/
def oposicao134 (c : Cal) (urg : Bool) (notif t : Nat) : Prop := aTempo c urg notif 3 t

/-- Source: Lei 15/2002 [anexo] art. 134 n.º 4 (vigor 2003-02-22). If the notification could not be made in
time, the person is notified that the evidence was taken (day `notif`) and may ask within seven days
for it to be repeated, if possible. -/
def podePedirRepeticao134 (c : Cal) (urg notificadoATempo repeticaoPossivel : Bool) (notif t : Nat) :
    Prop :=
  notificadoATempo = false ∧ repeticaoPossivel = true ∧ aTempo c urg notif 7 t

/-- Source: Lei 15/2002 [anexo] art. 134 n.º 5 (vigor 2003-02-22). Court competent for what follows: if the
main case runs in another court the file is sent there and the judge of the action is exclusively
competent. (Courts are numbers.) -/
def tribunal134 (tribunalDaProva : Nat) (tribunalDaCausa : Option Nat) : Nat :=
  tribunalDaCausa.getD tribunalDaProva

/-- Source: Lei 15/2002 [anexo] art. 136 (vigor 1900-01-01). Resolution of a conflict may be requested by
any interested person or the Ministério Público within one year from the day on which the last of the
decisions became unchallengeable (`none`: not yet, so the period is not running). -/
def podePedir136 (c : Cal) (interessado ministerioPublico : Bool) (ultimaInimpugnavel : Option Nat)
    (t : Nat) : Prop :=
  (interessado = true ∨ ministerioPublico = true) ∧
    ∀ s, ultimaInimpugnavel = some s → aTempoFim c.emJuizo (fimMeses s 12) t

/-- The year ends on 5 August 2025, in the férias judiciais: the request may still be made on
1 September. -/
theorem pedido136_depois_das_ferias (c : Cal)
    (h : ∀ d, Date.toDays ⟨2025, 8, 5⟩ ≤ d → d < Date.toDays ⟨2025, 9, 1⟩ → c.ferias d = true) :
    podePedir136 c true false (some (Date.toDays ⟨2024, 8, 5⟩)) (Date.toDays ⟨2025, 9, 1⟩) := by
  refine ⟨.inl rfl, fun s hs u hu hf => ?_⟩
  cases hs
  have e : fimMeses (Date.toDays ⟨2024, 8, 5⟩) 12 = Date.toDays ⟨2025, 8, 5⟩ := by decide +kernel
  rw [e] at hf
  simp [Cal.emJuizo, h u hf hu]

/-! ## 2. Recursos -/

/-- Half of `n` days, rounded up (`teto`) or down; 147 n.º 2 does not say which. -/
def metade (teto : Bool) (n : Nat) : Nat := if teto then (n + 1) / 2 else n / 2

/-- Source: Lei 15/2002 [anexo] art. 147 n.º 2 (vigor 2004-01-01). Deadlines during the appeal are halved in
urgent processes. -/
def prazoNoRecurso (urg teto : Bool) (n : Nat) : Nat := if urg then metade teto n else n

/-- The rounding matters exactly for odd periods. Among the periods of 144, 146 and 149 the only odd
one is the five days of 149 n.º 4 (two or three days). -/
theorem metade_leituras (n : Nat) : metade true n = metade false n ↔ n % 2 = 0 := by
  simp only [metade, if_true]
  simp only [Bool.false_eq_true, if_false]; omega

/-- Source: Lei 15/2002 [anexo] art. 144 n.º 1 (vigor 2015-12-01). Days for lodging the appeal, from
the notification of the decision: 30, plus 10 when it seeks reappraisal of recorded evidence
(n.º 4); in urgent processes 15 (Lei 15/2002 art. 147 n.º 1). `acrescimoMetade`: the extra 10 days are
halved in urgent processes. -/
def diasInterposicao (urg gravada acrescimoMetade : Bool) : Nat :=
  (if urg then 15 else 30) +
    (if gravada then (if urg && acrescimoMetade then 5 else 10) else 0)

/-- Source: Lei 15/2002 [anexo] art. 144 n.º 3 (vigor 2015-12-01). Days for the respondent's allegations,
from notification: 30, plus 10 with recorded evidence (n.º 4), halved in urgent processes by
147 n.º 2. -/
def diasResposta (urg gravada teto : Bool) : Nat :=
  prazoNoRecurso urg teto (30 + if gravada then 10 else 0)

/-- Source: Lei 15/2002 [anexo] art. 144 n.º 1 (vigor 2015-12-01). An appeal lodged on day `t` against a
decision notified on day `notif` is in time. -/
def recursoATempo (c : Cal) (urg gravada acrescimoMetade : Bool) (notif t : Nat) : Prop :=
  aTempo c urg notif (diasInterposicao urg gravada acrescimoMetade) t

/-- Source: Lei 15/2002 [anexo] art. 144 n.º 2 (vigor 2015-12-01). The application is addressed to the
court that gave the decision, includes or attaches the allegations, states the defects and
formulates conclusions. -/
def requerimento144Regular (dirigidoAoTribunalRecorrido alegacao vicios conclusoes : Bool) : Bool :=
  dirigidoAoTribunalRecorrido && alegacao && vicios && conclusoes

/-- In an urgent process with recorded evidence, if the extra 10 days for lodging are not halved the
appellant has 25 days and the respondent 20; halving them restores equality, as in every other
case. -/
theorem urgente_gravada_assimetria (urg gravada m teto : Bool) :
    diasInterposicao urg gravada m = diasResposta urg gravada teto +
      (if urg && gravada && !m then 5 else 0) := by
  cases urg <;> cases gravada <;> cases m <;> cases teto <;> decide

/-- How the appeal goes up. -/
inductive Subida147 | imediataNoProcessoOuApenso | imediataEmSeparado

/-- Source: Lei 15/2002 [anexo] art. 147 n.º 1 (vigor 2004-01-01). Appeals in urgent processes go up at
once: in the main process or apenso in which the decision was given if the process is finished in
the court below, otherwise separately. (n.º 2: they are judged with priority in the session
immediately after the file is ready for decision.) -/
def subida147 (processoFindo : Bool) : Subida147 :=
  if processoFindo then .imediataNoProcessoOuApenso else .imediataEmSeparado

/-- Source: Lei 15/2002 [anexo] art. 146 n.º 1 (vigor 1900-01-01). The Ministério Público is notified, when
it is neither appellant nor respondent, to comment on the merits if it wishes; it may do so in
defence of fundamental rights, especially relevant public interests or the values of 9 n.º 2. -/
def mpPodePronunciar146 (mpRecorrente mpRecorrido direitosFundamentais interessePublicoRelevante
    valores9n2 : Bool) : Bool :=
  !mpRecorrente && !mpRecorrido && (direitosFundamentais || interessePublicoRelevante || valores9n2)

/-- Source: Lei 15/2002 [anexo] art. 146 n.º 4 (vigor 1900-01-01). The relator must invite the appellant to
present, complete or clarify the conclusions when, in an appeal against a judgment in an
impugnation process, he merely repeated the defects of the act with no conclusions, or with
conclusions from which the contested facts or rules cannot be deduced. -/
def deveConvidar146 (processoImpugnatorio limitouSeAReafirmar semConclusoes naoDedutiveis : Bool) :
    Bool :=
  processoImpugnatorio && limitouSeAReafirmar && (semConclusoes || naoDedutiveis)

/-- Source: Lei 15/2002 [anexo] art. 146 n.º 4 (vigor 1900-01-01). The affected part of the appeal is heard
unless the appellant was invited and did not respond within the 10 days. -/
def conheceParteAfetada146 (convidado respondeuATempo : Bool) : Bool := !convidado || respondeuATempo

/-- Source: Lei 15/2002 [anexo] art. 146 (vigor 1900-01-01). Steps of art. 146, each with its own
10 days from notification: the MP (n.º 1), the parties on its opinion (n.º 2), the appellant on
preliminary questions (n.º 3), the appellant on the conclusions (n.º 4), the other party (n.º 5). -/
inductive Passo146 | mp | partesSobreMp | questoesPrevias | conclusoes | parteContraria

/-- Source: Lei 15/2002 [anexo] art. 146 (vigor 1900-01-01). When each step takes place. -/
def temLugar146 (mpEParte mpPronunciouSe haQuestoesPrevias convidado aditou : Bool) : Passo146 → Bool
  | .mp => !mpEParte
  | .partesSobreMp => !mpEParte && mpPronunciouSe
  | .questoesPrevias => haQuestoesPrevias
  | .conclusoes => convidado
  | .parteContraria => convidado && aditou

/-- Source: Lei 15/2002 [anexo] art. 146 (vigor 1900-01-01). An act in one of the steps on day `t` is
within its 10 days (halved in urgent processes, 147 n.º 2). -/
def passo146ATempo (c : Cal) (urg : Bool) (notif t : Nat) : Prop :=
  aTempo c urg notif (prazoNoRecurso urg false 10) t

/-- Courts of appeal in the administrative jurisdiction. -/
inductive Tribunal | sta | tca
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 148 n.º 1 (vigor 2019-11-16). The president of the STA or TCA may have
all the judges of the section sit when necessary or convenient for uniform case law. -/
def podeAmpliar148 (necessario conveniente : Bool) : Bool := necessario || conveniente

/-- Source: Lei 15/2002 [anexo] art. 148 n.º 2 (vigor 2019-11-16). The extended judgment may be
requested by the parties; the relator or the adjuntos must propose it whenever n.º 1 is met,
«designadamente» when a solution contrary to earlier case law on the same legislation and
fundamental question may prevail. -/
def devemPropor148 (necessario conveniente possivelVencimentoContraJurisprudencia mesmaLegislacao
    mesmaQuestao : Bool) : Bool :=
  podeAmpliar148 necessario conveniente ||
    (possivelVencimentoContraJurisprudencia && mesmaLegislacao && mesmaQuestao)

/-- Source: Lei 15/2002 [anexo] art. 148 n.º 1 (vigor 2019-11-16). Quorum of two thirds of the `n` judges
of the section, as a least number of judges present. -/
def quorum148 (n : Nat) : Nat := (2 * n + 2) / 3

/-- `quorum148` is the least number that reaches two thirds. -/
theorem quorum148_iff (n p : Nat) : quorum148 n ≤ p ↔ 2 * n ≤ 3 * p := by
  unfold quorum148; omega

/-- Source: Lei 15/2002 [anexo] art. 148 n.º 4 (vigor 2019-11-16). Series of the Diário da República in
which the judgment is published: first for the STA, second for the TCA. -/
def serie148 : Tribunal → Nat
  | .sta => 1
  | .tca => 2

/-- What the court below did, for art. 149. -/
inductive Situacao149
  /-- n.º 1: the judgment is declared null -/
  | sentencaNula
  /-- n.º 2: merits decided but some questions left undecided -/
  | questoesPorConhecer (recursoProcede nadaObsta : Bool)
  /-- n.º 3: the claim was not decided -/
  | pedidoNaoConhecido (motivoNaoProcede nadaObsta : Bool)

/-- Source: Lei 15/2002 [anexo] art. 149 n.º 1 (vigor 2015-12-01). The appeal court decides the object of
the case itself, in fact and law, even if it declares the judgment null; it decides omitted
questions (n.º 2) or the merits not reached (n.º 3) in the same judgment that revokes the decision,
under the conditions of each case. -/
def conhece149 : Situacao149 → Bool
  | .sentencaNula => true
  | .questoesPorConhecer procede nadaObsta => procede && nadaObsta
  | .pedidoNaoConhecido naoProcede nadaObsta => naoProcede && nadaObsta

/-- Source: Lei 15/2002 [anexo] art. 149 n.º 4 (vigor 2015-12-01). In those situations evidence judged
necessary is taken, after the parties are heard for five days (halved in urgent processes). -/
def audicaoProva149 (c : Cal) (urg teto : Bool) (notif t : Nat) : Prop :=
  aTempo c urg notif (prazoNoRecurso urg teto 5) t

/-- Source: Lei 15/2002 [anexo] art. 149 n.º 5 (vigor 2015-12-01). In the situation of n.º 4 the relator
hears the parties for 10 days before the decision (halved in urgent processes). -/
def audicaoFinal149 (c : Cal) (urg teto : Bool) (notif t : Nat) : Prop :=
  aTempo c urg notif (prazoNoRecurso urg teto 10) t

/-- An appeal from an administrative court of first instance (151). -/
structure Recurso151 where
  decisaoDeMerito : Bool
  /-- all the parties raise only questions of law in their allegations -/
  soQuestoesDeDireito : Bool
  /-- value of the case in cents; `none` = undetermined -/
  valor : Option Cents
  /-- process on administrative acts in public employment matters, or related to public or private
  forms of social protection -/
  empregoPublicoOuProtecaoSocial : Bool

/-- Source: Lei 15/2002 [anexo] art. 151 n.º 1 (vigor 2019-11-16). The STA is competent (revista per
saltum) for appeals from merits decisions that raise only questions of law, in cases worth more than
500 000 euros or of undetermined value, except in the matters of n.º 2. -/
def perSaltum151 (r : Recurso151) : Bool :=
  r.decisaoDeMerito && r.soQuestoesDeDireito && !r.empregoPublicoOuProtecaoSocial &&
    match r.valor with
    | none => true
    | some v => decide (50000000 < v)

/-- Source: Lei 15/2002 [anexo] art. 151 n.º 4 (vigor 2019-11-16). Court and kind of appeal (`true` =
revista, n.º 3; `false` = apelação under art. 149): the relator at the STA sends the case down, by a
definitive decision, when the questions go beyond the revista. -/
def julgamento151 (r : Recurso151) (relatorEntendeExcederRevista : Bool) : Tribunal × Bool :=
  if perSaltum151 r && !relatorEntendeExcederRevista then (.sta, true) else (.tca, false)

/-- Source: Lei 15/2002 [anexo] art. 151 n.º 5 (vigor 2019-11-16). A complaint to the conferência is
available when the relator admits the appeal; the decision of n.º 4 is definitive. -/
def reclamacao151 (relatorAdmitiu : Bool) : Bool := relatorAdmitiu

/-- A request for admission of a recurso para uniformização de jurisprudência (152). -/
structure Pedido152 where
  parteOuMp : Bool
  impugnado : Tribunal
  fundamento : Tribunal
  /-- the judgment relied on is earlier than the impugned one -/
  fundamentoAnterior : Bool
  mesmaQuestaoFundamental : Bool
  contradicao : Bool
  /-- the impugned judgment agrees with the STA's most recently consolidated case law -/
  conformeJurisprudenciaConsolidada : Bool

/-- Source: Lei 15/2002 [anexo] art. 152 n.º 1 a) (vigor 2019-11-16). Pairs of judgments covered: a TCA
judgment against an earlier one of a TCA or of the STA; or (b)) two STA judgments. -/
def par152 (p : Pedido152) : Bool :=
  match p.impugnado, p.fundamento with
  | .tca, _ => p.fundamentoAnterior
  | .sta, .sta => true
  | .sta, .tca => false

/-- Source: Lei 15/2002 [anexo] art. 152 n.º 1 (vigor 2019-11-16). The parties and the Ministério Público
may ask, within 30 days from the trânsito em julgado of the impugned judgment, for admission of the
appeal on contradiction over the same fundamental question of law; it is not admitted if the
judgment agrees with the STA's most recently consolidated case law (n.º 3). -/
def admite152 (c : Cal) (urg : Bool) (p : Pedido152) (transito t : Nat) : Prop :=
  p.parteOuMp = true ∧ par152 p = true ∧ p.mesmaQuestaoFundamental = true ∧ p.contradicao = true ∧
    p.conformeJurisprudenciaConsolidada = false ∧ aTempo c urg transito 30 t

/-- Source: Lei 15/2002 [anexo] art. 152 n.º 6 (vigor 2019-11-16). Effect of a decision (by the pleno da
secção, published in the 1.ª série, n.º 4) that finds the contradiction: it annuls and replaces the
impugned judgment. It does not touch decisions earlier than the impugned one (n.º 5), nor the case
itself when the Ministério Público, which must appeal even when not a party, is not a party
(n.º 7). -/
def substituiAcordao152 (contradicaoVerificada recursoDoMpNaoParte : Bool) : Bool :=
  contradicaoVerificada && !recursoDoMpNaoParte

/-- A contradiction between a STA judgment and a TCA judgment cannot found the appeal when the STA
judgment is the impugned one, whatever the dates: only the TCA side can be attacked. -/
theorem sta_contra_tca_fora (c : Cal) (urg : Bool) (p : Pedido152) (tr t : Nat)
    (h1 : p.impugnado = .sta) (h2 : p.fundamento = .tca) : ¬ admite152 c urg p tr t := by
  intro h; have := h.2.1; simp [par152, h1, h2] at this

/-! ## 3. Extensão e execução das sentenças -/

/-- Facts for the extension of the effects of a judgment (161 n.os 1, 2 and 5). -/
structure Extensao161 where
  /-- the final judgment annulled or declared null an unfavourable act, or recognised a favourable
  legal situation -/
  sentencaFavoravel : Bool
  /-- the interested person received an act of identical content or is in the same legal situation
  (whether or not he went to court) -/
  mesmaSituacao : Bool
  /-- there is a final judgment about him -/
  sentencaPropriaTransitada : Bool
  casosPerfeitamenteIdenticos : Bool
  /-- final judgments of higher courts in the same sense -/
  noMesmoSentido : Nat
  /-- mass processes: selected cases (art. 48) decided in that sense by final judgment -/
  massa : Bool
  selecionadosNoMesmoSentido : Nat
  /-- final judgments in the opposite sense -/
  contrarias : Nat
  contraDoutrinaUniformizadaSTA : Bool
  /-- there are contrainteressados who took no part in the original process -/
  contrainteressadosAusentes : Bool
  /-- he used the proper judicial remedy in due time and that process is pending -/
  viaJudicialPendente : Bool

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 2 a) (vigor 2019-11-16). Five final judgments of higher courts
in the same sense or, in mass processes, three selected cases so decided. -/
def pressupostoA161 (e : Extensao161) : Bool :=
  decide (5 ≤ e.noMesmoSentido) || (e.massa && decide (3 ≤ e.selecionadosNoMesmoSentido))

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 2 b) (vigor 2019-11-16). No greater number of final judgments in
the opposite sense, and no contradiction with STA doctrine settled in an appeal for uniformização.
The comparison is with the judgments of the limb of a) that is met (the larger, if both are). -/
def pressupostoB161 (e : Extensao161) : Bool :=
  let aFavor := max (if 5 ≤ e.noMesmoSentido then e.noMesmoSentido else 0)
    (if e.massa then e.selecionadosNoMesmoSentido else 0)
  decide (e.contrarias ≤ aFavor) && !e.contraDoutrinaUniformizadaSTA

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 1 (vigor 2019-11-16). The effects may be extended to the
interested person: n.º 1 conditions, the cumulative requirements of n.º 2 and, when absent
contrainteressados exist, the pending process of n.º 5. -/
def podeEstender161 (e : Extensao161) : Bool :=
  e.sentencaFavoravel && e.mesmaSituacao && !e.sentencaPropriaTransitada &&
    e.casosPerfeitamenteIdenticos && pressupostoA161 e && pressupostoB161 e &&
    (!e.contrainteressadosAusentes || e.viaJudicialPendente)

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 3 (vigor 2019-11-16). The request to the public entity sued in
that process is made within one year from the day the judgment became final. -/
def requerimento161ATempo (c : Cal) (transito t : Nat) : Prop :=
  transito ≤ t ∧ aTempoFim c (fimMeses transito 12) t

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 6 (vigor 2019-11-16). The author of a pending impugnation whose
act is annulled by a judgment given in another process may use n.os 3 and 4 to have that judgment
executed. -/
def podeUsarN3N4_161 (processoImpugnatorioPendente atoAnuladoNoutroProcesso : Bool) : Bool :=
  processoImpugnatorioPendente && atoAnuladoNoutroProcesso

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 4 (vigor 2019-11-16). Last day of the three months
for the Administration to decide a request made on day `pedido`.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def fimDecisao161 (pedido : Nat) : Nat := Prazos.roll Prazos.calendario.opn (fimMeses pedido 3)

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 4 (vigor 2019-11-16). Day from which the two months
run: the notification of the refusal (`notificacao`), or the end of the three months without a
decision, whichever is first. -/
def abertura161 (pedido : Nat) (notificacao : Option Nat) : Nat :=
  match notificacao with
  | some d => min d (fimDecisao161 pedido)
  | none => fimDecisao161 pedido

/-- An express refusal: its day and, once made, the day of its notification. -/
structure Indeferimento161 where
  dia : Nat
  notificacao : Option Nat

/-- Source: Lei 15/2002 [anexo] art. 161 n.º 4 (vigor 2019-11-16). Once the request is refused, or
after the last day of the three months, he may ask the court that gave the judgment, within two
months, for the extension of its effects and its execution in his favour. -/
def acao161ATempo (c : Cal) (pedido : Nat) (indeferimento : Option Indeferimento161) (t : Nat) :
    Prop :=
  ((∃ i, indeferimento = some i ∧ i.dia ≤ t) ∨ fimDecisao161 pedido < t) ∧
    aTempoFim c.emJuizo
      (fimMeses (abertura161 pedido (indeferimento.bind (·.notificacao))) 2) t

/-- A request of 9 February 2026 is decided until Monday, 11 May: on that day there is no silence
yet. -/
example (c : Cal) : Date.ofDays (fimDecisao161 (Date.toDays ⟨2026, 2, 9⟩)) = ⟨2026, 5, 11⟩ ∧
    ¬ acao161ATempo c (Date.toDays ⟨2026, 2, 9⟩) none (Date.toDays ⟨2026, 5, 11⟩) := by
  refine ⟨by decide +kernel, fun h => ?_⟩
  rcases h.1 with ⟨d, hd, _⟩ | hfim
  · cases hd
  · exact absurd hfim (by decide +kernel)

/-- Asked on 10 February 2026, refused on 2 March and notified on the 20th: the two months end on 20
May. -/
example : Date.ofDays (fimMeses (abertura161 (Date.toDays ⟨2026, 2, 10⟩)
    (some (Date.toDays ⟨2026, 3, 20⟩))) 2) = ⟨2026, 5, 20⟩ := by
  decide +kernel

/-- In the same case he may already act on 10 March, before the notification. -/
example (c : Cal) : acao161ATempo c (Date.toDays ⟨2026, 2, 10⟩)
    (some ⟨Date.toDays ⟨2026, 3, 2⟩, some (Date.toDays ⟨2026, 3, 20⟩)⟩)
    (Date.toDays ⟨2026, 3, 10⟩) := by
  have fim : Date.toDays ⟨2026, 3, 10⟩ ≤ fimMeses (abertura161 (Date.toDays ⟨2026, 2, 10⟩)
      (some (Date.toDays ⟨2026, 3, 20⟩))) 2 := by
    decide +kernel
  exact ⟨.inl ⟨_, rfl, by decide +kernel⟩,
    fun u hu hf => absurd (Nat.lt_of_lt_of_le hu fim) (Nat.not_lt.mpr hf)⟩

/-- Refused and notified on 9 June 2025: the two months end on 9 August, in the férias judiciais,
and the request may still be made on 1 September. -/
theorem pedido161_depois_das_ferias (c : Cal) (pedido : Nat)
    (hp : Date.toDays ⟨2025, 6, 9⟩ ≤ fimDecisao161 pedido)
    (h : ∀ d, Date.toDays ⟨2025, 8, 9⟩ ≤ d → d < Date.toDays ⟨2025, 9, 1⟩ → c.ferias d = true) :
    acao161ATempo c pedido
      (some ⟨Date.toDays ⟨2025, 6, 9⟩, some (Date.toDays ⟨2025, 6, 9⟩)⟩)
      (Date.toDays ⟨2025, 9, 1⟩) := by
  have a : abertura161 pedido (some (Date.toDays ⟨2025, 6, 9⟩)) = Date.toDays ⟨2025, 6, 9⟩ :=
    Nat.min_eq_left hp
  have e : fimMeses (Date.toDays ⟨2025, 6, 9⟩) 2 = Date.toDays ⟨2025, 8, 9⟩ := by decide +kernel
  simp only [acao161ATempo, Option.bind_some]
  rw [a, e]
  refine ⟨.inl ⟨_, rfl, by decide +kernel⟩, fun u hu hf => ?_⟩
  simp [Cal.emJuizo, h u hf hu]

/-- n.º 2 a) and n.º 3 together: if the year counted from a given judgment has already expired on the
day `quinta` on which the fifth judgment becomes final, then (outside mass processes, with the
requirement checked on the day of the request) that judgment can never be extended: no day is both
in time and after the fifth judgment. Only a later judgment of the series can serve. -/
theorem janela161_fecha_antes (c : Cal) (transito quinta t : Nat)
    (h : ¬ aTempoFim c (fimMeses transito 12) quinta) (hq : quinta ≤ t) :
    ¬ requerimento161ATempo c transito t :=
  fun hr => h (aTempoFim_antes c _ _ _ hq hr.2)

/-- Source: Lei 15/2002 [anexo] art. 162 n.º 1 (vigor 2015-12-01). Last day for the Administration to execute
spontaneously a judgment ordering it to do something or hand over a thing: the period fixed by the
judgment itself (`fixado`, its last day) or 90 procedural days from `inicio`, the trânsito em
julgado, or the notification giving the appeal merely devolutive effect (art. 160). -/
def fimCumprimento162 (inicio : Nat) (fixado : Option Nat) : Nat :=
  fixado.getD (Prazos.cpaEnd Prazos.calendario false inicio 90)

/-- From 2 March 2026, with Good Friday, 1 May, Corpo de Deus and 10 June on the way, the 90 dias
úteis end on 10 July, 130 days later. -/
example : fimCumprimento162 (Date.toDays ⟨2026, 3, 2⟩) none = Date.toDays ⟨2026, 7, 10⟩ := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 162 n.º 1 (vigor 2015-12-01). On day `t` the Administration is in breach:
the period has passed, the judgment is not executed and there is no legitimate cause of
non-execution (art. 163). -/
def incumpre162 (inicio : Nat) (fixado : Option Nat) (executada causaLegitima : Bool) (t : Nat) : Prop :=
  fimCumprimento162 inicio fixado < t ∧ executada = false ∧ causaLegitima = false

/-- Source: Lei 15/2002 [anexo] art. 162 n.º 2 (vigor 2015-12-01). Organ bound to execute: if the competent one
was extinguished or lost the competence, its successor or the organ now competent. -/
def orgao162 (competente : Nat) (extintoOuSemCompetencia : Bool) (sucessorOuNovo : Nat) : Nat :=
  if extintoOuSemCompetencia then sucessorOuNovo else competente

/-- Source: Lei 15/2002 [anexo] art. 164 n.º 1 (vigor 2015-12-01). Who may ask for execution, before the court
that gave the judgment in first instance: the interested person, and the Ministério Público when it
was the author or the values of 9 n.º 2 are at stake. -/
def legitimidade164 (interessado mp mpAutor valores9n2 : Bool) : Bool :=
  interessado || (mp && (mpAutor || valores9n2))

/-- Source: Lei 15/2002 [anexo] art. 164 n.º 2 (vigor 2015-12-01). Start of the year for the
petition: the notification that a legitimate cause is invoked, if made within the period of 162
n.º 1 (last day `fim`), otherwise the end of that period.
Source: Lei 15/2002 [anexo] art. 163 n.º 3 (vigor 2015-12-01). -/
def inicio164 (fim : Nat) (invocacaoNotificada : Option Nat) : Nat :=
  match invocacaoNotificada with
  | some d => if d ≤ fim then d else fim
  | none => fim

/-- Source: Lei 15/2002 [anexo] art. 164 n.º 2 (vigor 2015-12-01). The petition is filed within
one year from that start, unless a special law provides otherwise: from the day of the
notification on, or once the period has passed. It supposes that the judgment is not executed. The
same year applies to the request for compensation by an exequente who accepts the legitimate cause
(n.º 6). -/
def peticao164ATempo (c : Cal) (fim : Nat) (invocacaoNotificada : Option Nat) (t : Nat) : Prop :=
  ((∃ d, invocacaoNotificada = some d ∧ d ≤ fim ∧ d ≤ t) ∨ fim < t) ∧
    aTempoFim c.emJuizo (fimMeses (inicio164 fim invocacaoNotificada) 12) t

/-- Period ended on 10 July 2026: a cause invoked on 1 October changes nothing for a petition of 1
September. -/
example (c : Cal) : peticao164ATempo c (Date.toDays ⟨2026, 7, 10⟩)
    (some (Date.toDays ⟨2026, 10, 1⟩)) (Date.toDays ⟨2026, 9, 1⟩) := by
  refine ⟨.inr (by decide +kernel), fun u hu hf => ?_⟩
  have hfim : Date.toDays ⟨2026, 9, 1⟩ ≤ fimMeses (inicio164 (Date.toDays ⟨2026, 7, 10⟩)
      (some (Date.toDays ⟨2026, 10, 1⟩))) 12 := by
    decide +kernel
  omega

/-- Because 163 n.º 3 requires the cause to be notified within the period of 162 n.º 1, invoking it
never delays the start of the creditor's year: it brings it forward, by up to 90 dias úteis counted
from the notification. -/
theorem invocacao_antecipa (inicio i : Nat) (h0 : inicio ≤ i)
    (h : i ≤ fimCumprimento162 inicio none) :
    inicio164 (fimCumprimento162 inicio none) (some i) ≤
      inicio164 (fimCumprimento162 inicio none) none ∧
    inicio164 (fimCumprimento162 inicio none) none ≤
      Prazos.cpaEnd Prazos.calendario false
        (inicio164 (fimCumprimento162 inicio none) (some i)) 90 := by
  simp only [inicio164, if_pos h]
  simp only [fimCumprimento162, Option.getD_none, Prazos.cpaEnd, Bool.false_eq_true,
    ↓reduceIte] at *
  exact ⟨h, Prazos.roll_mono _ (Prazos.addC_mono_s _ h0 90)⟩

/-- What was ordered by the judgment, for the requests of 164 n.º 4. -/
inductive Prestacao164
  | coisa
  | facto (fungivel : Bool)
  | atoAdministrativoDevido (vinculado : Bool)

/-- Requests of 164 n.º 4. -/
inductive Pedido164 | entregaJudicial | prestacaoPorOutrem | sentencaSubstitutiva | prazoComSancao

/-- Source: Lei 15/2002 [anexo] art. 164 n.º 4 (vigor 2015-12-01). Requests open to the exequente, who must
specify the acts and operations due and may add late-payment compensation: a) judicial delivery of a
thing; b) performance by another, if fungible; c) a judgment with the effects of an omitted act, if
legally due and of bound content; d) a time limit with a compulsory monetary sanction, if the
performance is infungible (issuing an administrative act is treated as infungible). He may also ask
for non-conforming acts to be declared null or annulled (n.º 3). -/
def admite164 : Prestacao164 → Pedido164 → Bool
  | .coisa, .entregaJudicial => true
  | .facto true, .prestacaoPorOutrem => true
  | .facto false, .prazoComSancao => true
  | .atoAdministrativoDevido v, .sentencaSubstitutiva => v
  | .atoAdministrativoDevido _, .prazoComSancao => true
  | _, _ => false

/-- Source: Lei 15/2002 [anexo] art. 164 n.º 5 (vigor 2015-12-01). If the Administration invoked a legitimate
cause, the petition must set out the reasons for disagreeing, if any, and attach a copy of the
notification. -/
def peticao164Regular (causaInvocada discorda razoes copiaNotificacao : Bool) : Bool :=
  !causaInvocada || (copiaNotificacao && (!discorda || razoes))

/-- Source: Lei 15/2002 [anexo] art. 165 n.º 1 (vigor 1900-01-01). The entity notified of the petition executes
the judgment or opposes within 20 days; the opposition may rest on a legitimate cause of
non-execution or on the judgment having been executed meanwhile. -/
def resposta165 (c : Cal) (notif t : Nat) : Prop := aTempo c false notif 20 t

/-- Source: Lei 15/2002 [anexo] art. 165 n.º 2 (vigor 1900-01-01). Receiving the opposition suspends the
execution. -/
def suspensa165 (oposicaoRecebida oposicaoDecidida : Bool) : Bool := oposicaoRecebida && !oposicaoDecidida

/-- Source: Lei 15/2002 [anexo] art. 165 n.º 2 (vigor 1900-01-01). The exequente, notified of the opposition,
replies within 10 days. -/
def replica165 (c : Cal) (notif t : Nat) : Prop := aTempo c false notif 10 t

/-- What follows the opposition. -/
inductive Seguimento
  | indemnizacao
  | instrucaoEDecisao
  /-- the opposition is decided (165 n.º 5) without the inquiries of 165 n.º 4; if a legitimate
  cause is upheld, the parties are then notified to agree on the compensation (166 n.º 1) -/
  | decisaoSemInstrucao
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 165 n.º 3 a n.º 5 (vigor 1900-01-01). An exequente who agrees
may at once ask for the compensation of art. 166, which supposes a legitimate cause of
non-execution (`invocaCausa`); if he does not, the opposition is decided. If he replies, or lets
the period pass, the court first orders the inquiries it considers necessary. -/
def seguimento165 (invocaCausa concorda pedeIndemnizacao : Bool) : Seguimento :=
  if !concorda then .instrucaoEDecisao
  else if invocaCausa && pedeIndemnizacao then .indemnizacao
  else .decisaoSemInstrucao

/-- Source: Lei 15/2002 [anexo] art. 165 n.º 5 (vigor 1900-01-01). The opposition is decided within 20 days. -/
def decisao165 (c : Cal) (inicio t : Nat) : Prop := aTempo c false inicio 20 t

/-- Source: Lei 15/2002 [anexo] art. 166 n.º 1 (vigor 1900-01-01). When the opposition on a legitimate cause is
upheld, the parties are notified to agree on the compensation within 20 days; the court may extend
the period (`prorrogacao` more days) if an agreement is foreseeable soon. -/
def acordo166 (c : Cal) (oposicaoCausaLegitimaProcedente acordoPrevisivel : Bool) (prorrogacao notif t : Nat) :
    Prop :=
  oposicaoCausaLegitimaProcedente = true ∧
    aTempo c false notif (20 + if acordoPrevisivel then prorrogacao else 0) t

/-- Source: Lei 15/2002 [anexo] art. 166 n.º 2 (vigor 1900-01-01). With no agreement, after the necessary
inquiries the court fixes the compensation within at most 20 days. -/
def fixacao166 (c : Cal) (inicio t : Nat) : Prop := aTempo c false inicio 20 t

/-- Source: Lei 15/2002 [anexo] art. 166 n.º 3 (vigor 1900-01-01). Last of the 30 dias úteis for the
Administration to order the payment, from the agreement or from the notification of the decision
fixing the compensation (day `inicio`). -/
def fimPagamento166 (inicio : Nat) : Nat := Prazos.cpaEnd Prazos.calendario false inicio 30

/-- Source: Lei 15/2002 [anexo] art. 166 n.º 3 (vigor 1900-01-01). If payment is not ordered in that
period, execution for payment of a fixed sum follows. -/
def converte166 (inicio : Nat) (pagamentoOrdenado : Option Nat) (t : Nat) : Prop :=
  fimPagamento166 inicio < t ∧ ∀ p, pagamentoOrdenado = some p → fimPagamento166 inicio < p

/-- Notified on 1 July 2026: the payment is ordered until 12 August. -/
example : Date.ofDays (fimPagamento166 (Date.toDays ⟨2026, 7, 1⟩)) = ⟨2026, 8, 12⟩ := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 169 n.º 2 (vigor 2015-12-01). Admissible daily amount `x` of the compulsory
sanction: between 5% and 10% of the highest national minimum wage in force (`rmmg`, cents), fixed by
criteria of reasonableness. -/
def montanteDiario169 (rmmg x : Cents) : Prop :=
  scaled rmmg 5000 ≤ 100000 * x ∧ 100000 * x ≤ scaled rmmg 10000

/-- Source: Lei 15/2002 [anexo] art. 169 n.º 4 (vigor 2015-12-01). On day `t` the sanction has ceased for a
holder: full execution, withdrawal of the request, or the end or suspension of his functions. -/
def cessa169 (execucaoIntegral desistencia cessacaoOuSuspensaoFuncoes : Option Nat) (t : Nat) : Prop :=
  (∃ d, execucaoIntegral = some d ∧ d ≤ t) ∨ (∃ d, desistencia = some d ∧ d ≤ t) ∨
    ∃ d, cessacaoOuSuspensaoFuncoes = some d ∧ d ≤ t

/-- Source: Lei 15/2002 [anexo] art. 169 n.º 1 (vigor 2015-12-01). Amount owed by each individually identified
holder of the organ on day `t`: `x` per day of delay beyond the time limit `limite`, until
cessation. `limite` is a period fixed by the court: its last day, already passed from a Sunday, a
holiday or the férias. -/
def devido169 (x : Cents) (limite : Nat) (cessacao : Option Nat) (t : Nat) : Cents :=
  ((min t (cessacao.getD t) - limite : Nat) : Int) * x

/-- Position of a member of a collegial organ in the vote. -/
inductive Voto169
  | presente (aFavorDaExecucao registadoEmAta : Bool)
  | ausente (comunicouPorEscritoVontadeDeExecutar : Bool)

/-- Source: Lei 15/2002 [anexo] art. 169 n.º 3 (vigor 2015-12-01). Members of a collegial organ not covered by the
sanction: those who voted for full and immediate execution and had the vote recorded in the minutes,
and absentees who told the president in writing that they wished to execute. -/
def isento169 : Voto169 → Bool
  | .presente aFavor emAta => aFavor && emAta
  | .ausente comunicou => comunicou

/-- Source: Lei 15/2002 [anexo] art. 169 n.º 5 (vigor 2015-12-01). The court settles the amounts every three
months from the start of the sanction and finally once it has ceased; the exequente may ask for it.
(n.º 6: the holder may oppose with causes of justification or excuse; n.º 7: the sums go to the
endowment of 172 n.º 3.) -/
def liquida169 (inicio : Nat) (cessacao : Option Nat) (t : Nat) : Prop :=
  (∃ k, 1 ≤ k ∧ t = fimMeses inicio (3 * k)) ∨ (∃ d, cessacao = some d ∧ d ≤ t)

/-- With any admissible daily amount, a delay of 20 days costs a holder at least one full monthly
minimum wage, and a delay of 10 days or less never more than one. -/
theorem sancao_atinge_rmmg (rmmg x : Int) (n : Nat) (h : montanteDiario169 rmmg x) :
    (20 ≤ n → rmmg ≤ n * x) ∧ (n ≤ 10 → n * x ≤ rmmg) := by
  simp only [montanteDiario169, scaled] at h
  obtain ⟨h1, h2⟩ := h
  have h3 : (100000 * x : Int) ≤ rmmg * 10000 := h2
  have hx : 0 ≤ x := by omega
  constructor
  · intro hn
    have := Int.mul_le_mul_of_nonneg_right (Int.ofNat_le.mpr hn) hx
    omega
  · intro hn
    have := Int.mul_le_mul_of_nonneg_right (Int.ofNat_le.mpr hn) hx
    omega

/-- Source: Lei 15/2002 [anexo] art. 170 n.º 1 (vigor 2015-12-01). Last day for the Administration to pay
spontaneously a fixed sum it was ordered to pay: the period fixed by the judgment or 30 procedural
days from `inicio` (art. 160). -/
def fimPagamento170 (inicio : Nat) (fixado : Option Nat) : Nat :=
  fixado.getD (Prazos.cpaEnd Prazos.calendario false inicio 30)

/-- From 2 March 2026 the 30 dias úteis end on 14 April: Good Friday does not count. -/
example : fimPagamento170 (Date.toDays ⟨2026, 3, 2⟩) none = Date.toDays ⟨2026, 4, 14⟩ := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 170 n.º 2 (vigor 2015-12-01). If it did not, the interested person has one
year from the end of that period to ask for execution. -/
def peticao170ATempo (c : Cal) (inicio : Nat) (fixado : Option Nat) (pago : Bool) (t : Nat) : Prop :=
  pago = false ∧ fimPagamento170 inicio fixado < t ∧
    aTempoFim c.emJuizo (fimMeses (fimPagamento170 inicio fixado) 12) t

/-- Source: Lei 15/2002 [anexo] art. 170 n.º 2 a) (vigor 2015-12-01). Set-off is available against debts to the
same public legal person or the same ministry; b) the other request is execution under 172 n.os 3
and following. -/
def compensavel170 (mesmaPessoaColetiva mesmoMinisterio : Bool) : Bool :=
  mesmaPessoaColetiva || mesmoMinisterio

/-- Grounds put forward by the entity in 171. -/
inductive Fundamento171
  | facto (superveniente modificativoOuExtintivo : Bool)
  | faltaDeVerbaOuCabimento

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 1 (vigor 2015-12-01). Opposition may rest on a supervening fact
that modifies or extinguishes the obligation; lack of budget funds is not a ground (n.º 5), though
it may exclude the unlawfulness of the spontaneous non-execution for art. 159. -/
def fundaOposicao171 : Fundamento171 → Bool
  | .facto superveniente modificativoOuExtintivo => superveniente && modificativoOuExtintivo
  | .faltaDeVerbaOuCabimento => false

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 1 (vigor 2015-12-01). The entity pays or opposes within 20 days of
the notification; lack of funds must be reported to the court within the same period (n.º 6). -/
def resposta171 (c : Cal) (notif t : Nat) : Prop := aTempo c false notif 20 t

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 2 (vigor 2015-12-01). The opposition suspends the execution and the
exequente answers within 10 days. -/
def replica171 (c : Cal) (notif t : Nat) : Prop := aTempo c false notif 10 t

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 4 (vigor 2015-12-01). The opposition is decided within 20 days
(after the inquiries of n.º 3, held if the exequente replied or did not agree in time). -/
def decisao171 (c : Cal) (inicio t : Nat) : Prop := aTempo c false inicio 20 t

/-- Outcome of a report of lack of funds. -/
inductive Resultado171 | pagamentoEscalonado | regime172

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 6 (vigor 2015-12-01). When funds are lacking the court invites the
parties to agree on payment by instalments within 20 days; without agreement 172 n.os 3 to 9 apply
(n.º 7). -/
def resultado171 (acordoEm20Dias : Bool) : Resultado171 :=
  if acordoEm20Dias then .pagamentoEscalonado else .regime172

/-- Source: Lei 15/2002 [anexo] art. 171 n.º 6 (vigor 2015-12-01). The 20 days for the agreement. -/
def acordo171 (c : Cal) (convite t : Nat) : Prop := aTempo c false convite 20 t

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 1 (vigor 2015-12-01). The claim is upheld when, within the period for
opposition, the Administration neither executes nor opposes, or its allegation of supervening facts
is judged unfounded. -/
def provimento172 (executou deduziuOposicao alegacaoImprocedente : Bool) : Bool :=
  (!executou && !deduziuOposicao) || (deduziuOposicao && alegacaoImprocedente)

/-- Debtor entity, for 172 n.º 7. -/
inductive Devedor | estado | indiretaOuAutonoma
  deriving DecidableEq

/-- The CSTAF has to issue the payment order: for the State, only if no set-off was requested; for
an entity of the indirect or autonomous Administration, once execution under the civil procedure
law has been tried without obtaining payment, and the registry then notifies the CSTAF at once,
even if not asked. `creditoPorPagar`: some credit is left after any set-off.

Source: Lei 15/2002 [anexo] art. 172 n.º 4, n.º 7 e n.º 8 (vigor 2015-12-01). -/
def ordemCSTAF (d : Devedor) (compensacaoRequerida execucaoCivilEsgotada creditoPorPagar : Bool) :
    Bool :=
  creditoPorPagar &&
    match d with
    | .estado => !compensacaoRequerida
    | .indiretaOuAutonoma => execucaoCivilEsgotada

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 4 (vigor 2015-12-01). Last day for the CSTAF to issue the order: 30
days from being informed, in dias úteis or calendar days according to the reading.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def fimOrdem172 (uteis : Bool) (conhecimento : Nat) : Nat :=
  if uteis then Prazos.cpaEnd Prazos.calendario false conhecimento 30
  else Prazos.ccEnd Prazos.calendario conhecimento 30

/-- Informed on 11 May 2026, day 30 is 10 June, a holiday: the order is due on the 11th in calendar
days and on the 24th in dias úteis. -/
example : [false, true].map (fimOrdem172 · (Date.toDays ⟨2026, 5, 11⟩)) =
    [Date.toDays ⟨2026, 6, 11⟩, Date.toDays ⟨2026, 6, 24⟩] := by
  decide +kernel

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 2 (vigor 2015-12-01). What the decreed set-off pays: the exequente's
debt to the Administration, in whole or in part, up to his credit. -/
def compensado172 (credito divida : Cents) : Cents := min credito divida

/-- A creditor of the State who asks for set-off and whose credit exceeds his debt keeps a
positive balance, and n.º 4, if closed for the whole credit, gives no payment order for it. If it
is closed only for the part set off, 170 n.º 2 b) lets him ask for the execution of the rest. -/
theorem remanescente_sem_ordem_literal (credito divida : Int) (civil : Bool)
    (h : divida < credito) :
    0 < credito - compensado172 credito divida ∧ ordemCSTAF .estado true civil true = false := by
  refine ⟨?_, rfl⟩
  unfold compensado172; omega

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 3 (vigor 2015-12-01). Minimum yearly endowment: the sums awarded in
the previous year, each with its late-payment interest. -/
def dotacaoMinima172 (condenacoesAnoAnterior : List (Cents × Cents)) : Cents :=
  (condenacoesAnoAnterior.map fun p => p.1 + p.2).sum

/-- Alternatives of the exequente when the endowment is insufficient. -/
inductive Alternativa172 | execucaoQuantiaCerta | prazoComSancaoPecuniaria

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 6 (vigor 2015-12-01). On insufficient endowment (the CSTAF also asks for
extraordinary credits, n.º 5) the exequente is notified at once and may choose between a) execution
for a fixed sum under the civil procedure law and b) a time limit with a compulsory sanction on the
holders of the competent organ. -/
def alternativas172 (saldoDotacao credito : Cents) : List Alternativa172 :=
  if saldoDotacao < credito then [.execucaoQuantiaCerta, .prazoComSancaoPecuniaria] else []

/-- Forms of exercising the State's right of recourse. -/
inductive Regresso172 | descontoNasTransferencias | inscricaoOficiosa | acaoDeRegresso

/-- Source: Lei 15/2002 [anexo] art. 172 n.º 9 (vigor 2015-12-01). When the State budget paid in the situation of
n.º 8, the State has recourse, interest included, against the entity: a) deduction from the next
year's transfers, b) (indirect Administration only) compulsory entry in its budget, c) an action. -/
def regresso172 (administracaoIndireta : Bool) : Regresso172 → Bool
  | .inscricaoOficiosa => administracaoIndireta
  | _ => true

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 1 (vigor 2015-12-01). Duties created by the annulment of an act, without
prejudice to issuing a new act within the limits of res judicata. -/
inductive Dever173
  /-- restore the situation that would exist had the act not been performed -/
  | reconstituirSituacao
  /-- fulfil duties left unfulfilled on the basis of the act, by reference to the law and facts of the
  moment when it should have acted -/
  | cumprirDeveresOmitidos

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 2 (vigor 2015-12-01). The Administration may have to issue an act with
retroactive effect only if it imposes no duties, charges, burdens or exposure to sanctions and
restricts no legally protected rights or interests. -/
def podeRetroagir173 (impoeDeveresOuSancoes restringeDireitos : Bool) : Bool :=
  !impoeDeveresOuSancoes && !restringeDireitos

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 2 (vigor 2015-12-01). Consequent acts and factual situations are to be
annulled, reformed, replaced or altered, with no time limit, when keeping them is incompatible with
executing the annulment, save the protection of n.º 3. -/
def deveRemover173 (incompativelComExecucao protegidaPeloN3 : Bool) : Bool :=
  incompativelComExecucao && !protegidaPeloN3

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 3 (vigor 2015-12-01). Good-faith beneficiary of a consequent act
performed (day `ato`) more than one year before the reference day `ref` (the text does not name it). -/
def beneficiario173 (boaFe : Bool) (ato ref : Nat) : Prop := boaFe = true ∧ fimMeses ato 12 < ref

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 3 (vigor 2015-12-01). That beneficiary is compensated for damage
suffered through the annulment. -/
def indemnizado173 (boaFe dano : Bool) (ato ref : Nat) : Prop :=
  beneficiario173 boaFe ato ref ∧ dano = true

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 3 (vigor 2015-12-01). His legal situation cannot be called in question
if the damage is hard or impossible to repair and the disproportion between his interest in keeping
it and the interest in execution is manifest. -/
def situacaoIntocavel173 (boaFe danoIrreparavelOuDificil desproporcaoManifesta : Bool) (ato ref : Nat) :
    Prop :=
  beneficiario173 boaFe ato ref ∧ danoIrreparavelOuDificil = true ∧ desproporcaoManifesta = true

/-- Where the reinstated worker is placed. -/
inductive Colocacao173 | lugarVagoCategoriaEquivalente | lugarACriar
  deriving DecidableEq

/-- Source: Lei 15/2002 [anexo] art. 173 n.º 4 (vigor 2015-12-01). When third parties with a legitimate interest hold
incompatible situations under an act more than one year old, the worker who obtained the annulment is
placed in a vacant post of equal or equivalent category or, if not immediately possible, in a post to
be created; otherwise (`none`) this paragraph does not apply. -/
def colocacao173 (trabalhadorObteveAnulacao terceirosInteresseLegitimo atoDosTerceirosHaMaisDeUmAno
    vagaImediata : Bool) : Option Colocacao173 :=
  if trabalhadorObteveAnulacao && terceirosInteresseLegitimo && atoDosTerceirosHaMaisDeUmAno then
    some (if vagaImediata then .lugarVagoCategoriaEquivalente else .lugarACriar)
  else none

end Law.Acts.Lei_15_2002.P003
