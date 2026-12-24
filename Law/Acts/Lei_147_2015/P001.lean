import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Civil.GeralObrigacoes

/-!
# Lei 147/2015: transitional rules of the decree and general rules of RJASR (annex I), part 1

## Articles formalized
Decree: 15.º (insurers in run-off), 16.º and 17.º (transitional deadlines of reporting and of the solvency report),
18.º (transitional own funds), 20.º (standard formula and the solvency capital requirement), 21.º (minimum capital
requirement), 22.º (partial group internal models), 24.º (transitional risk-free rates), 25.º (transitional deduction of
technical provisions), 26.º (phasing-in plan), 29.º (pension fund contracts), 30.º (registration and fit and proper
assessment of the persons concerned).
RJASR (annex I): 4.º (exclusions), 39.º (compulsory insurance), 43.º (registration of directors, supervisors and
key-function holders), 44.º (refusal of registration), 46.º (shareholders' agreements), 52.º (conditions for the
authorisation), 55.º (examination of the application).
Triaged: decree 13.º (a reporting duty of the ASF that expired on 2021-01-01).

## Modelling choices and readings
* Counting in the RJASR: [anexo] art. 13, «Salvo disposição especial, os prazos estabelecidos no
  presente regime e respetiva regulamentação são contados nos termos do Código do Procedimento
  Administrativo» (DL 4/2015 [anexo] art. 87). The day of the event is left out; the days of 43.º
  n.º 8 (30) and 46.º n.º 2 (15) leave out Saturdays, Sundays and holidays (`fimDias`); an end on a
  day the ASF is closed moves to the next working day (`fimDias`, `fimMeses`). `C` is any calendar.
* The decree has no counting rule. The periods of 16.º, 20.º n.º 5, 26.º n.º 3 and 30.º n.º 2 are
  for acts before the ASF, and adapt or complete the RJASR, so they are read as counted in the same
  way. The alternative is the Código Civil, arts. 279 and 296: the same day, moved only when it is a
  Sunday or a holiday, and not when it is a Saturday.
* Weeks are 7 calendar days and months end on the corresponding date (`addMonths`, Código Civil
  279.º c)). That this is so under the CPA, which only speaks of days and hours, is a reading.
* The date of 15.º n.º 1 a), 1 January 2016, for telling the ASF, moves in the same way: it was a
  Friday and a holiday, so the last day is Monday, 4 January. By the Código Civil it is the same if
  a Saturday is not a working day; if it is, as in `ccEnd`, the last day is Saturday, 2 January. The
  same date in the body of n.º 1 is when the company must have stopped writing contracts, and does
  not move.
* Publication of the report (17.º): no act before the ASF ends the period, so the rule is the
  Código Civil, arts. 279 e) and 296: an end on a Sunday or holiday passes to the next working day
  (`passaFim`). The other reading keeps the last day of the weeks, because the text counts them
  «até» a day and says nothing of moving it. For exercises that end on 31 December they differ
  only in 2017.
* The change of the contracts of existing funds (29.º) and the assessment of persons already
  performing functions, which the undertaking makes (30.º n.º 3), follow the same rule. Their
  definitions give the date without moving it, because neither period ended on a Sunday or holiday:
  14 September 2016 (the law has no date of entry into force, so it is the fifth day after its
  publication on 9 September 2015) was a Wednesday, and 1 April 2016 a Friday.
* Not moved: the periods in which a transitional rule is in force (15.º n.º 3, 17.º n.º 3, 18.º,
  20.º to 22.º, 24.º, 25.º). The date of 22.º, 31 March 2022, was a Thursday.
* Assessments left to the ASF or to other authorities ("essencial à gestão sã e prudente", "progressos significativos",
  "suficientes") are Boolean inputs. A `pode...` definition says that the legal conditions of a power are met.
* "Até 1 de janeiro de X" is read as including that day.
* Decree 15.º: n.º 3 gives a limit date for each of the two categories of n.º 1. A company that meets both a) and b) of
  n.º 1 is left open by the text; `continuaDL94B15` takes the more favourable of the two (either limit date still
  running), `continuaDL94B15Estrito` the less favourable. They differ (`leituras15_diferem`).
* Decree 16.º n.º 2: "com referência ao trimestre anterior" is read as: the deadline is counted from the end of the
  quarter the information refers to, and the year that selects the number of weeks is the year of that end date. The last
  line of 16.º n.º 1 ("até 1 de janeiro de 2020") is read as the end of the regime for periods up to the exercise
  of 2019; the 14 weeks of the exercise of 2019 end after that date (`prazo16_2019_depois_do_corte`).
* Decree 18.º: the cut-off "antes de 1 de janeiro de 2016 ou antes da data de entrada em vigor do ato delegado,
  consoante o que ocorrer primeiro" is the earlier of the two dates; the date of the delegated act is a parameter. n.º 2
  does not repeat the condition c) of n.º 1 (that the element would not be Tier 1 or Tier 2 otherwise), so an element
  that meets both lists satisfies both rules (`nivel1_e_nivel2_possiveis`).
* Decree 20.º n.º 1: "reduzidos em 80 %" in 2018 and "50 %" in 2019 are read as reductions of the parameter that
  applies without the derogation, not of the one for exposures in the national currency. Weights and percentages are
  kept exact, as numerators over a fixed denominator (sevenths in 20.º n.º 3, sixteenths in 24.º and 25.º).
* Decree 24.º and 25.º: the percentage is 100 % in 2016 and falls by one step at the end of each year to 0 % on
  1 January 2032, i.e. `(2032 - ano) / 16`. The difference of 24.º n.º 2 and 25.º n.º 1 is taken as a) minus b), as
  listed. The choice of the term structure (24.º n.º 5, 25.º n.º 4) is a parameter of the caller.
* RJASR 4.º n.º 2 a): "um dos montantes ... excedido durante três anos consecutivos" has two readings: the same amount
  exceeded in three consecutive years (`tresAnosMesmoMontante`), or in each of three consecutive years at least one of the
  two (`tresAnosQualquerMontante`). They differ (`leituras4_diferem`).
* RJASR 4.º n.º 3 a): "nenhum dos montantes ... tenha sido excedido durante três anos
  consecutivos" is read as the opposite of n.º 2 a): there were not three consecutive years of
  excess (`deixaDeAplicar4n3`). It can also be read as three consecutive years without any excess,
  and then one or two years of excess are enough to keep the entity in the regime.
* RJASR 43.º n.º 5: the refusal comes only after the day that the ASF set or, if the service is
  closed on it, after the next working day (13.º and CPA art. 87 f)).
* RJASR 39.º n.º 5 is applied also to the insurances brought in by n.º 6 ("regime previsto nos números anteriores").
* RJASR 43.º n.º 8: the registration is deemed made on the day after the 30 days when the ASF has not pronounced in
  them; the period runs from the receipt of the duly filed application or, if more information was requested, from the
  receipt of that information. A pronouncement from before the application was received is not about
  it and does not count; one between the application and the information does.
* RJASR 44.º n.º 2: "maioria dos membros" is more than half. The consequence in the exception is that the ASF sets a
  period to regularise, not that the refusal is extended to all.
* RJASR 52.º lists necessary conditions ("só pode ser concedida se"): meeting them is not sufficient.

## Findings
None.

## Other properties
* `rjasr_depois_do_limite15`, `aplicar_ambos_viola_requisitos`, `pct16_antitona`, `pct16_passo`: consistency of the
  transitional rules.

## Left out
* Decree 15.º n.º 1 effect on which supervision regime applies in other respects; 20.º n.º 7 beyond its date limit; 24.º
  n.º 2 b) (computing the effective annual rate); 25.º n.º 1 a) and b) (computing technical provisions); 55.º n.º 4, n.º 8
  and n.º 10 (content of the decision, purpose of the consultation, content of the notification); 43.º n.º 4, n.º 6, n.º 7,
  n.º 9, n.º 11, n.º 12 (procedure and regulation); 4.º n.º 1 a) to c) (exclusions that turn on the nature of the
  operation) and n.º 4 b) beyond a Boolean input.
-/

namespace Law.Acts.Lei_147_2015.P001
open Law
open Law.Civil.GeralObrigacoes (addMonths)
open Law.Prazos (Cal cpaEnd passaFim roll pt)

/-! ## Dates -/

/-- Shorthand for a date. -/
def dt (y m d : Nat) : Date := ⟨y, m, d⟩

/-- `t` is not after `limite` (the limit day is included). -/
def ate (t limite : Date) : Bool := decide (t ≤ limite)

/-- `t` is before `limite`. -/
def antes (t limite : Date) : Bool := decide (t < limite)

/-- The date itself or, if the service is closed on it, the next working day (CPA 87 f)). -/
def transferido (C : Cal) (t : Date) : Date := Date.ofDays (roll C.opn t.toDays)

/-- Last day of a period of `n` days counted from `t` by the CPA. -/
def fimDias (C : Cal) (t : Date) (n : Nat) : Date := Date.ofDays (cpaEnd C false t.toDays n)

/-- Last day of a period of `k` months counted from `t`, for an act before a service. -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Date := transferido C (addMonths t k)

/-- The earlier of two dates. -/
def minData (a b : Date) : Date := if a ≤ b then a else b

/-! ## Decree, art. 15.º: insurers in run-off -/

/-- Facts about an insurer or reinsurer relevant to 15.º. -/
structure Cessacao15 where
  /-- Day on which it stopped writing new contracts, if it did (n.º 1). -/
  deixouDeCelebrar : Option Date
  /-- It only administers its portfolio with a view to ceasing its activity (n.º 1). -/
  apenasAdministraCarteira : Bool
  /-- Day it told the ASF, with reasons, that it will cease before 2019-01-01 (n.º 1 a)). -/
  comunicouCessacao : Option Date
  /-- It is subject to recovery measures and an administrator was appointed (n.º 1 b)). -/
  recuperacaoComAdministrador : Bool
  /-- It does not belong to a group, or all companies of the group stopped writing new contracts (n.º 2 a)). -/
  grupoTodoCessou : Bool
  /-- It files an annual progress report (n.º 2 b)). -/
  relatorioAnual : Bool
  /-- It notified the ASF that it meets one of the conditions of n.º 1 (n.º 2 c)). -/
  notificouAsf : Bool
  /-- The day on which the ASF found the progress insufficient, if it did (n.º 3). -/
  progressoInsuficiente : Option Date

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Basic condition: it stopped writing new contracts
by 2016-01-01 and only runs off its portfolio. -/
def deixouAte2016 (e : Cessacao15) : Bool :=
  e.apenasAdministraCarteira && (match e.deixouDeCelebrar with | some d => ate d (dt 2016 1 1) | none => false)

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 1 a) (vigor 1900-01-01). Item a): it told the ASF
by 2016-01-01 that it will cease before 2019. The date was a holiday, so the notice is in time
until the next working day. -/
def enquadraA15 (C : Cal) (e : Cessacao15) : Bool :=
  deixouAte2016 e && (match e.comunicouCessacao with
    | some d => ate d (transferido C (dt 2016 1 1))
    | none => false)

/-- A company that stopped in 2015 and told the ASF on Monday, 4 January 2016, is in category a). -/
theorem comunicacao_a_4_de_janeiro (e : Cessacao15) (h : deixouAte2016 e = true)
    (hc : e.comunicouCessacao = some (dt 2016 1 4)) : enquadraA15 pt e = true := by
  have ht : ate (dt 2016 1 4) (transferido pt (dt 2016 1 1)) = true := by decide +kernel
  simp [enquadraA15, h, hc, ht]

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 1 b) (vigor 1900-01-01). Item b): it is under recovery measures with an
administrator. -/
def enquadraB15 (e : Cessacao15) : Bool := deixouAte2016 e && e.recuperacaoComAdministrador

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The extra conditions of n.º 2 (group, annual
report, notification). -/
def condicoes15n2 (e : Cessacao15) : Bool := e.grupoTodoCessou && e.relatorioAnual && e.notificouAsf

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 3 a) (vigor 1900-01-01). Day from which the RJASR applies to category a):
2019-01-01 or the earlier day on which the ASF finds the progress insufficient. -/
def limiteA15 (e : Cessacao15) : Date :=
  match e.progressoInsuficiente with
  | some d => minData (dt 2019 1 1) d
  | none => dt 2019 1 1

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 3 b) (vigor 1900-01-01). Day from which the RJASR applies to category b):
2021-01-01 or the earlier day on which the ASF finds the progress insufficient. -/
def limiteB15 (e : Cessacao15) : Date :=
  match e.progressoInsuficiente with
  | some d => minData (dt 2021 1 1) d
  | none => dt 2021 1 1

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Decreto-Lei 94-B/98 is still applied to
the company on day `t`: it is in category a) or b), meets n.º 2, and the RJASR does not yet apply to it under n.º 3. A
company in both categories is covered while either limit has not been reached (favourable reading). -/
def continuaDL94B15 (C : Cal) (e : Cessacao15) (t : Date) : Bool :=
  condicoes15n2 e && ((enquadraA15 C e && antes t (limiteA15 e)) ||
    (enquadraB15 e && antes t (limiteB15 e)))

/-- Source: Lei 147/2015 [decreto] art. 15 n.º 3 (vigor 1900-01-01). The same, but a company in both categories
stops being covered at the earlier of the two limits (strict reading). -/
def continuaDL94B15Estrito (C : Cal) (e : Cessacao15) (t : Date) : Bool :=
  condicoes15n2 e && (enquadraA15 C e || enquadraB15 e) &&
    (!enquadraA15 C e || antes t (limiteA15 e)) && (!enquadraB15 e || antes t (limiteB15 e))

/-- From the day the RJASR applies under n.º 3, the old decree no longer does. -/
theorem rjasr_depois_do_limite15 (C : Cal) (e : Cessacao15) (t : Date)
    (h : ate (limiteA15 e) t = true) (hB : ate (limiteB15 e) t = true) :
    continuaDL94B15 C e t = false := by
  simp only [continuaDL94B15, ate, antes, decide_eq_true_eq] at *
  have h1 : ¬ t < limiteA15 e := by
    intro c; exact absurd (Nat.lt_of_lt_of_le c h) (Nat.lt_irrefl _)
  have h2 : ¬ t < limiteB15 e := by
    intro c; exact absurd (Nat.lt_of_lt_of_le c hB) (Nat.lt_irrefl _)
  simp [h1, h2]

/-- A company that meets both items of n.º 1: the two readings differ in the period between the two limits. -/
def exemplo15 : Cessacao15 :=
  { deixouDeCelebrar := some (dt 2015 6 1), apenasAdministraCarteira := true,
    comunicouCessacao := some (dt 2015 12 1), recuperacaoComAdministrador := true,
    grupoTodoCessou := true, relatorioAnual := true, notificouAsf := true, progressoInsuficiente := none }

theorem leituras15_diferem :
    continuaDL94B15 pt exemplo15 (dt 2020 1 1) = true ∧
      continuaDL94B15Estrito pt exemplo15 (dt 2020 1 1) = false := by
  decide +kernel

/-! ## Decree, arts. 16.º and 17.º: transitional deadlines -/

/-- Periodicity of the information of 16.º. -/
inductive Periodicidade | anual | trimestral
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Weeks after the end of the exercise for the annual
information: 20, 18, 16 and 14 for the exercises of 2016 to 2019; none outside those years. -/
def semanasAnual (ano : Nat) : Option Nat :=
  if ano = 2016 then some 20 else if ano = 2017 then some 18 else if ano = 2018 then some 16
  else if ano = 2019 then some 14 else none

/-- Source: Lei 147/2015 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Weeks after the end of the quarter for the
quarterly information: 8, 7, 6 and 5 for 2016 to 2019; none outside those years. -/
def semanasTrimestral (ano : Nat) : Option Nat :=
  if ano = 2016 then some 8 else if ano = 2017 then some 7 else if ano = 2018 then some 6
  else if ano = 2019 then some 5 else none

/-- Source: Lei 147/2015 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Each deadline is extended by six weeks at group
level for participating undertakings, insurance holding companies and mixed financial holding companies. -/
def prorrogacaoGrupo : Nat := 6

/-- The day on which the weeks of 16.º end, counted from `fim`; `none` outside the years covered. -/
def fimSemanas16 (p : Periodicidade) (grupo : Bool) (fim : Date) : Option Date :=
  let semanas := match p with | .anual => semanasAnual fim.y | .trimestral => semanasTrimestral fim.y
  semanas.map fun s => fim.addDays (7 * (s + if grupo then prorrogacaoGrupo else 0))

/-- Source: Lei 147/2015 [decreto] art. 16 n.º 1, n.º 2, n.º 3; [anexo] art. 13 (vigor 1900-01-01).
Last day to give the ASF the information of art. 81.º n.ºs 1 to 5 of the RJASR for a period that
ends on `fim`, at the individual level or (with `grupo`) the group level; `none` outside the years
covered. -/
def limite16 (C : Cal) (p : Periodicidade) (grupo : Bool) (fim : Date) : Option Date :=
  (fimSemanas16 p grupo fim).map (transferido C)

/-- Source: Lei 147/2015 [decreto] art. 17 n.º 1, n.º 2 (vigor 1900-01-01). Last day to publish the
annual report on solvency and financial condition (art. 83.º RJASR) for the exercise that ends on
`fim`, individually or at group level (six weeks more); the weeks are those of the annual
information of 16.º. An end on a Sunday or holiday passes (Código Civil, art. 279 e)). -/
def limite17 (grupo : Bool) (fim : Date) : Option Date :=
  (fimSemanas16 .anual grupo fim).map passaFim

/-- The 18 weeks of 2017 end on Sunday, 6 May 2018, and the 24 of the group on Sunday, 17 June: both
pass to Monday. -/
example : limite17 false (dt 2017 12 31) = some (dt 2018 5 7) ∧
    limite17 true (dt 2017 12 31) = some (dt 2018 6 18) := by decide +kernel

/-- In the other three exercises nothing moves. -/
example : ∀ ano ∈ [2016, 2018, 2019], ∀ g ∈ [false, true],
    limite17 g (dt ano 12 31) = fimSemanas16 .anual g (dt ano 12 31) := by decide +kernel

/-- Source: Lei 147/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Disclosure is complete on `dia` if the total solvency
capital requirement is disclosed and the add-ons and specific parameters are either disclosed or the day is not after
2020-12-31. -/
def divulgacao17Completa (dia : Date) (totalDivulgado acrescimosDivulgados : Bool) : Bool :=
  totalDivulgado && (acrescimosDivulgados || ate dia (dt 2020 12 31))

/-- The annual information for the exercise of 2019 is due on 2020-04-07, after the 2020-01-01 mentioned in n.º 1:
that date cannot be a limit for the filing day. -/
theorem prazo16_2019_depois_do_corte :
    limite16 pt .anual false (dt 2019 12 31) = some (dt 2020 4 7) ∧
      decide (dt 2020 1 1 < dt 2020 4 7) = true := by
  decide +kernel

/-! ## Decree, art. 18.º: transitional own funds -/

/-- A basic own-funds element, as described in 18.º. -/
structure ElementoFP18 where
  emissao : Date
  /-- Accepted on 2015-12-31 as part of the available solvency margin, up to the maximum of 50 % of the required margin. -/
  aceiteAte50 : Bool
  /-- Accepted on 2015-12-31 as part of the available solvency margin, up to the maximum of 25 % of the required margin. -/
  aceiteAte25 : Bool
  /-- It would not be classified in Tier 1 or Tier 2 under art. 112.º RJASR. -/
  foraDosNiveis112 : Bool

/-- Source: Lei 147/2015 [decreto] art. 18 n.º 1 a) (vigor 1900-01-01). Issued before the earlier of 2016-01-01 and the
entry into force of the delegated act (a parameter). -/
def emitidoAntes18 (atoDelegado : Date) (e : ElementoFP18) : Bool := antes e.emissao (minData (dt 2016 1 1) atoDelegado)

/-- Source: Lei 147/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). On day `t` the element is included in Tier 1 of the
basic own funds: until 2026-01-01, issued before the cut-off, accepted up to 50 %, and not otherwise Tier 1 or Tier 2. -/
def nivel1_18 (atoDelegado : Date) (e : ElementoFP18) (t : Date) : Bool :=
  ate t (dt 2026 1 1) && emitidoAntes18 atoDelegado e && e.aceiteAte50 && e.foraDosNiveis112

/-- Source: Lei 147/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). On day `t` the element is included in Tier 2 of the
basic own funds: until 2026-01-01, issued before the cut-off, accepted up to 25 % (no condition on art. 112.º). -/
def nivel2_18 (atoDelegado : Date) (e : ElementoFP18) (t : Date) : Bool :=
  ate t (dt 2026 1 1) && emitidoAntes18 atoDelegado e && e.aceiteAte25

/-- Taken literally, an element accepted under both limits is placed in both tiers. -/
theorem nivel1_e_nivel2_possiveis :
    ∃ a e t, nivel1_18 a e t = true ∧ nivel2_18 a e t = true :=
  ⟨dt 2016 1 1, ⟨dt 2010 1 1, true, true, true⟩, dt 2020 1 1, by decide⟩

/-- Both transitional tiers stop after 2026-01-01. -/
theorem nivel18_termina (a : Date) (e : ElementoFP18) (t : Date) (h : dt 2026 1 1 < t) :
    nivel1_18 a e t = false ∧ nivel2_18 a e t = false := by
  have : ate t (dt 2026 1 1) = false := by
    simp only [ate, decide_eq_false_iff_not]
    intro c; exact absurd (Nat.lt_of_lt_of_le h c) (Nat.lt_irrefl _)
  simp [nivel1_18, nivel2_18, this]

/-! ## Decree, art. 20.º: standard formula and solvency capital requirement -/

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Parameter for the concentration and spread
sub-modules on exposures to Member-State governments in another Member State's currency, in hundredths: up to 2017 that
of the national currency (times 100), in 2018 the ordinary one reduced by 80 % (times 20), in 2019 reduced by 50 % (times
50), from 2020 not reduced (times 100). -/
def parametro20 (padrao nacional : Int) (ano : Nat) : Int :=
  if ano ≤ 2017 then 100 * nacional else if ano = 2018 then 20 * padrao else if ano = 2019 then 50 * padrao else 100 * padrao

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The weighted average applies to shares acquired
by 2016-01-01. -/
def acaoAbrangida20 (aquisicao : Date) : Bool := ate aquisicao (dt 2016 1 1)

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Weight, in sevenths, of the parameter that applies
the art. 125.º n.ºs 5 to 7 treatment: 0 in 2016, one more at the end of each year, 7 (100 %) on 2023-01-01. -/
def peso20Setimos (ano : Nat) : Nat := min 7 (ano - 2016)

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 2, n.º 3 (vigor 1900-01-01). Weighted average of the parameter with and
without art. 125.º n.ºs 5 to 7, in sevenths. -/
def media20Setimos (comRegime semRegime : Int) (ano : Nat) : Int :=
  (peso20Setimos ano : Int) * comRegime + (7 - peso20Setimos ano : Int) * semRegime

theorem peso20_zero_2016 : peso20Setimos 2016 = 0 := by decide
theorem peso20_cem_2023 : ∀ ano, 2023 ≤ ano → peso20Setimos ano = 7 := by
  intro a h; simp only [peso20Setimos]; omega

/-- In 2016 the average is the parameter without the regime and from 2023 the one with it. -/
theorem media20_extremos (c s : Int) :
    media20Setimos c s 2016 = 7 * s ∧ ∀ a, 2023 ≤ a → media20Setimos c s a = 7 * c := by
  refine ⟨by simp [media20Setimos, peso20Setimos], ?_⟩
  intro a h
  have : peso20Setimos a = 7 := peso20_cem_2023 a h
  simp [media20Setimos, this]

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). The deadline of 2017-12-31 is available to a company
with sufficient solvency margin on 2016-01-01 that does not meet the solvency capital requirement in the first year. -/
def elegivel20n4 (margemSuficiente2016 cumpreSCRPrimeiroAno : Bool) : Bool := margemSuficiente2016 && !cumpreSCRPrimeiroAno

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 5; [anexo] art. 13 (vigor 1900-01-01). Quarterly
progress report to the ASF: next one due three months after the previous one. `anterior` is the day
on which the previous period ended, before any transfer: otherwise the dates would slide. -/
def proximoRelatorio20 (C : Cal) (anterior : Date) : Date := fimMeses C anterior 3

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 4, n.º 6 (vigor 1900-01-01). On day `t` the company is still given until
2017-12-31: it is eligible, and no report has shown a lack of significant progress. -/
def dilacao20Ativa (elegivel semProgressoSignificativo : Bool) (t : Date) : Bool :=
  elegivel && !semProgressoSignificativo && ate t (dt 2017 12 31)

/-- Source: Lei 147/2015 [decreto] art. 20 n.º 7 (vigor 1900-01-01). The ASF may require, until 2017-12-31, that the
percentages of art. 147.º n.º 6 RJASR apply only to the standard-formula requirement. -/
def podeExigir20n7 (dia : Date) : Bool := ate dia (dt 2017 12 31)

/-! ## Decree, art. 21.º: minimum capital requirement -/

/-- Source: Lei 147/2015 [decreto] art. 21 (vigor 1900-01-01). The company had sufficient solvency margin on
2015-12-31 but not enough eligible basic own funds for the minimum capital requirement: the transitional rule applies. -/
def aplica21 (margemSuficiente2015 fundosMCRSuficientes : Bool) : Bool := margemSuficiente2015 && !fundosMCRSuficientes

/-- Source: Lei 147/2015 [decreto] art. 21 (vigor 1900-01-01). The authorisation may be revoked: the rule applies and on
day `t` (from 2016-12-31) art. 146.º RJASR is still not met. -/
def revogavel21 (aplica : Bool) (cumpre146 : Bool) (t : Date) : Bool := aplica && !cumpre146 && !antes t (dt 2016 12 31)

/-! ## Decree, art. 22.º: partial internal models -/

/-- Source: Lei 147/2015 [decreto] art. 22 (vigor 1900-01-01). A top insurance parent may apply by 2022-03-31 for a
group internal model for a part of the group, if the companies of that part and the parent are in the same Member
State and the part is distinct with a substantially different risk profile. -/
def podePedirModeloParcial22 (pedido : Date) (empresaMaeDeTopo mesmoEstado parteDistinta perfilDiferente : Bool) : Bool :=
  ate pedido (dt 2022 3 31) && empresaMaeDeTopo && mesmoEstado && parteDistinta && perfilDiferente

/-! ## Decree, arts. 24.º and 25.º: transitional adjustments -/

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Percentage in sixteenths: 16 (100 %) in 2016 and
before, one less each year, 0 from 2032. The same schedule applies to art. 25.º n.º 3. -/
def pct16 (ano : Nat) : Nat := if ano ≤ 2016 then 16 else if ano ≥ 2032 then 0 else 2032 - ano

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 3 (vigor 1900-01-01). The schedule of the deduction of technical
provisions: the same as that of 24.º n.º 3. -/
def pct25_16 (ano : Nat) : Nat := pct16 ano

theorem pct16_2016 : pct16 2016 = 16 := by decide
theorem pct16_2032 : pct16 2032 = 0 := by decide
theorem pct16_antitona (a b : Nat) (h : a ≤ b) : pct16 b ≤ pct16 a := by
  simp only [pct16]; repeat' split
  all_goals omega
theorem pct16_passo (a : Nat) (h1 : 2016 ≤ a) (h2 : a < 2032) : pct16 (a + 1) + 1 = pct16 a := by
  simp only [pct16]; repeat' split
  all_goals omega

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 1 (vigor 1900-01-01). A liability qualifies for the transitional rates
adjustment: Life, contract made before 2016-01-01 (not a renewal on or after it), technical provisions under arts.
81.º to 87.º of the old decree on 2015-12-31, and no matching adjustment. -/
def passivoElegivel24 (vida : Bool) (celebracao : Date) (renovacaoApos2016 : Bool) (provisoesDL94 aplicaCongruencia : Bool) : Bool :=
  vida && antes celebracao (dt 2016 1 1) && !renovacaoApos2016 && provisoesDL94 && !aplicaCongruencia

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 2, n.º 3 (vigor 1900-01-01). The adjustment to the risk-free rate in
year `ano`, in sixteenths of milli-percent: `pct16 ano` times (rate of 2015-12-31 minus effective annual rate). -/
def ajustamento24Sedecimos (ano : Nat) (taxa2015 taxaEfetiva : Int) : Int := (pct16 ano : Int) * (taxa2015 - taxaEfetiva)

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 5 (vigor 1900-01-01). If the volatility adjustment applies, the relevant
term structure of b) is the adjusted one. -/
def curvaRelevante24 {α : Type} (aplicaVA : Bool) (base ajustada : α) : α := if aplicaVA then ajustada else base

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Requirements on the company applying the adjustment:
eligible liabilities are left out of the volatility adjustment, art. 25.º is not applied, and the application is
disclosed with the quantified impact. -/
def requisitos24 (foraDoAjVolatilidade naoAplica25 divulga : Bool) : Bool := foraDoAjVolatilidade && naoAplica25 && divulga

/-- Source: Lei 147/2015 [decreto] art. 24 n.º 1, n.º 4, n.º 6 (vigor 1900-01-01). The company may apply the adjustment:
the ASF has approved it beforehand, the liability qualifies and the requirements are met. -/
def podeAplicar24 (aprovadoAsf passivoElegivel requisitos : Bool) : Bool := aprovadoAsf && passivoElegivel && requisitos

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 1, n.º 3 (vigor 1900-01-01). Transitional deduction of technical
provisions in year `ano`, in sixteenths: `pct25_16 ano` times (provisions under the RJASR on 2016-01-01 minus those under
the old decree on 2015-12-31). -/
def deducao25Sedecimos (ano : Nat) (provRJASR provDL94 : Int) : Int := (pct25_16 ano : Int) * (provRJASR - provDL94)

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 5 (vigor 1900-01-01). The amounts may be recalculated with ASF approval
or on its initiative every two years, or sooner if the risk profile changes significantly. -/
def podeRecalcular25 (aprovadoOuIniciativaAsf : Bool) (mesesDesdeUltimo : Nat) (perfilAlterado : Bool) : Bool :=
  aprovadoOuIniciativaAsf && (decide (24 ≤ mesesDesdeUltimo) || perfilAlterado)

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 6 (vigor 1900-01-01). The ASF may limit the deduction where it could
lower the financial requirements compared with those of the old decree on 2015-12-31. -/
def podeLimitar25 (reduzRequisitos : Bool) : Bool := reduzRequisitos

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 7 (vigor 1900-01-01). Requirements on the company applying the deduction:
art. 24.º is not applied; if it would not meet the solvency capital requirement without the deduction it files an annual
report; the application is disclosed with the quantified impact. -/
def requisitos25 (naoAplica24 incumpriria relatorioAnual divulga : Bool) : Bool :=
  naoAplica24 && (!incumpriria || relatorioAnual) && divulga

/-- Source: Lei 147/2015 [decreto] art. 25 n.º 1, n.º 2, n.º 7 (vigor 1900-01-01). The company may apply the deduction:
the ASF has approved it beforehand and the requirements are met. -/
def podeAplicar25 (aprovadoAsf requisitos : Bool) : Bool := aprovadoAsf && requisitos

/-- The two regimes exclude each other (24.º n.º 6 b), 25.º n.º 7 a)): a company that applies both fails the requirements of
each. -/
theorem aplicar_ambos_viola_requisitos (f d inc rel d2 : Bool) :
    requisitos24 f (!true) d = false ∧ requisitos25 (!true) inc rel d2 = false := by
  simp [requisitos24, requisitos25]

/-! ## Decree, art. 26.º: phasing-in plan -/

/-- Source: Lei 147/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The immediate-information duty arises when a company
applying 24.º or 25.º finds it would not meet the solvency capital requirement without them. -/
def deveInformar26 (aplica24ou25 incumpririaSemRegime : Bool) : Bool := aplica24ou25 && incumpririaSemRegime

/-- Source: Lei 147/2015 [decreto] art. 26 n.º 3; [anexo] art. 13 (vigor 1900-01-01). Last day to
give the ASF the phasing-in plan: two months from the finding of non-compliance. -/
def limitePlano26 (C : Cal) (verificacao : Date) : Date := fimMeses C verificacao 2

/-- Source: Lei 147/2015 [decreto] art. 26 n.º 3; [anexo] art. 13 (vigor 1900-01-01). The plan is
filed on time: from the day the breach is verified, because the plan is about that breach, to the
last day. -/
def planoTempestivo26 (C : Cal) (verificacao entrega : Date) : Bool :=
  ate verificacao entrega && ate entrega (limitePlano26 C verificacao)

/-- Source: Lei 147/2015 [decreto] art. 26 n.º 6 (vigor 1900-01-01). The ASF must revoke the approval when the annual report
shows that compliance at the end of the transitional period is not expected. -/
def deveRevogar26 (aplica24ou25 relatorioEvidenciaIncumprimento : Bool) : Bool := aplica24ou25 && relatorioEvidenciaIncumprimento

/-! ## Decree, art. 29.º: pension fund contracts -/

/-- Source: Lei 147/2015 [decreto] art. 29 (vigor 1900-01-01). Last day for the managing entities to have the contracts and
management regulations of existing pension funds changed: one year from the entry into force of the law. -/
def limiteAdaptacao29 (entradaEmVigor : Date) : Date := addMonths entradaEmVigor 12

/-! ## Decree, art. 30.º: persons subject to registration -/

/-- Source: Lei 147/2015 [decreto] art. 30 n.º 1 (vigor 1900-01-01). A person already registered at the effective date keeps
the registration until the end of the mandate then running. -/
def mantemRegisto30 (registadaNaData : Bool) (fimMandato t : Date) : Bool := registadaNaData && ate t fimMandato

/-- Source: Lei 147/2015 [decreto] art. 30 n.º 2; [anexo] art. 13 (vigor 1900-01-01). Last day to
ask the ASF for registration, for a person not registered but already performing functions subject
to registration: two months after the publication of the regulatory norm of art. 43.º n.º 12
RJASR. -/
def limitePedidoRegisto30 (C : Cal) (publicacaoNorma : Date) : Date := fimMeses C publicacaoNorma 2

/-- Source: Lei 147/2015 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Last day for the assessment of qualification and
fitness of persons already performing functions: three months after the effective date. -/
def limiteAvaliacao30 (efeitos : Date) : Date := addMonths efeitos 3

/-! ## RJASR, art. 4.º: exclusions -/

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 1 d) (vigor 1900-01-01). Thresholds for the funeral-benefit entities: gross
annual premiums 1 000 000 € and gross technical provisions 5 000 000 €, in cents. -/
def limitePremios4 : Cents := 100000000

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 1 d) (vigor 1900-01-01). Threshold for gross technical provisions. -/
def limiteProvisoes4 : Cents := 500000000

/-- A year of the entity's activity. -/
structure Ano4 where
  premios : Cents
  provisoes : Cents

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 1 d) (vigor 1900-01-01). A threshold is exceeded in the year. -/
def excedePremios (a : Ano4) : Bool := decide (limitePremios4 < a.premios)

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 1 d) (vigor 1900-01-01). The provisions threshold is exceeded in the year. -/
def excedeProvisoes (a : Ano4) : Bool := decide (limiteProvisoes4 < a.provisoes)

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 1 d) (vigor 1900-01-01). The entity is excluded from the regime: it only
guarantees death benefits not above the average cost of a funeral, or in kind, and in the year neither amount is exceeded
(the exceptions of n.ºs 2 and 3 are applied separately). -/
def excluida4d (soPrestacoesFuneral : Bool) (a : Ano4) : Bool := soPrestacoesFuneral && !excedePremios a && !excedeProvisoes a

/-- Three consecutive `true` values in a list. -/
def tresConsecutivos : List Bool → Bool
  | a :: b :: c :: r => (a && b && c) || tresConsecutivos (b :: c :: r)
  | _ => false

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 2 a) (vigor 1900-01-01). First reading of "um dos montantes ... excedido durante
três anos consecutivos": the same amount is exceeded in three consecutive years. -/
def tresAnosMesmoMontante (anos : List Ano4) : Bool :=
  tresConsecutivos (anos.map excedePremios) || tresConsecutivos (anos.map excedeProvisoes)

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 2 a) (vigor 1900-01-01). Second reading: in each of three consecutive years at
least one of the amounts is exceeded. -/
def tresAnosQualquerMontante (anos : List Ano4) : Bool :=
  tresConsecutivos (anos.map fun a => excedePremios a || excedeProvisoes a)

/-- The two readings differ: premiums exceeded in years 1 and 3 and provisions in year 2. -/
def exemplo4 : List Ano4 :=
  [⟨limitePremios4 + 1, 0⟩, ⟨0, limiteProvisoes4 + 1⟩, ⟨limitePremios4 + 1, 0⟩]

theorem leituras4_diferem :
    tresAnosMesmoMontante exemplo4 = false ∧ tresAnosQualquerMontante exemplo4 = true := by decide

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The regime applies to an entity of n.º 1 d) if a threshold
was exceeded for three consecutive years (the reading is a parameter), or it operates in another Member State through a
branch or freedom to provide services, or it applies for authorisation and estimates that it will exceed one of the amounts
in the five years after it. -/
def aplicaPorN2 (tresAnos : Bool) (sucursalOuLPS : Bool) (pedidoComEstimativaExcesso : Bool) : Bool :=
  tresAnos || sucursalOuLPS || pedidoComEstimativaExcesso

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 3 (vigor 1900-01-01). The regime ceases to apply to an entity of n.º 1 d) for
which the ASF verifies that neither amount was exceeded for three consecutive years and that none is expected to be
exceeded in the next five. -/
def deixaDeAplicar4n3 (verificadoAsf : Bool) (excedeuTresAnos esperaExcederCincoAnos : Bool) : Bool :=
  verificadoAsf && !excedeuTresAnos && !esperaExcederCincoAnos

/-- Source: Lei 147/2015 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Roadside assistance is outside the regime if the event
is in Portuguese territory, the liability is limited to the listed operations, and the provider is not an undertaking
subject to the regime. The territorial condition is lifted by n.º 5 for sub-items i) and ii) in the member-card case. -/
def assistencia4Excluida (ocorreEmPortugal : Bool) (soOperacoesListadas : Bool) (prestadorSujeitoRegime : Bool)
    (membroComReciprocidade : Bool) (operacaoI_ou_II : Bool) : Bool :=
  (ocorreEmPortugal || (membroComReciprocidade && operacaoI_ou_II)) && soOperacoesListadas && !prestadorSujeitoRegime

/-! ## RJASR, art. 39.º: compulsory insurance -/

/-- Source: Lei 147/2015 [anexo] art. 39 n.º 2, n.º 5, n.º 6 (vigor 1900-01-01). The communication regime applies to an
insurance that is compulsory, or one of the alternative ways to meet a legal obligation other than a security deposit, and
not to one whose compulsory cover or minimum capital cannot be determined. -/
def abrangido39 (obrigatorio modalidadeAlternativa usadoComoCaucao coberturaIndeterminavel : Bool) : Bool :=
  (obrigatorio || (modalidadeAlternativa && !usadoComoCaucao)) && !coberturaIndeterminavel

/-- Source: Lei 147/2015 [anexo] art. 39 n.º 2, art. 13 (vigor 1900-01-01). Last day to communicate
the general and special terms to the ASF: one month from the start of marketing, from the effect of
the change, or from the supervening legal change. -/
def limiteComunicacao39 (C : Cal) (gatilho : Date) : Date := fimMeses C gatilho 1

/-- Source: Lei 147/2015 [anexo] art. 39 n.º 2, art. 13 (vigor 1900-01-01). The communication is on
time (before the event or within the month after it). -/
def comunicacaoTempestiva39 (C : Cal) (gatilho comunicacao : Date) : Bool :=
  ate comunicacao (limiteComunicacao39 C gatilho)

/-- Source: Lei 147/2015 [anexo] art. 39 n.º 3, art. 13 (vigor 1900-01-01). Last day for the ASF to
check legal conformity: three months from the communication. -/
def limiteVerificacao39 (C : Cal) (comunicacao : Date) : Date := fimMeses C comunicacao 3

/-- Source: Lei 147/2015 [anexo] art. 39 n.º 4 (vigor 1900-01-01). The terms are published on the ASF website once their
legal conformity is recognised. -/
def divulgaveis39 (conformidadeReconhecida : Bool) : Bool := conformidadeReconhecida

/-- Insurances that are not obligatory and not alternative ways of meeting an obligation are outside the regime. -/
theorem fora39 : abrangido39 false false false false = false := by decide

/-- A security-deposit insurance is excluded even if it is an alternative modality. -/
theorem caucao_fora39 : abrangido39 false true true false = false := by decide

/-! ## RJASR, art. 43.º: registration -/

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 1 (vigor 2021-07-01). The registration must be requested before the person is
appointed. -/
def pedidoPrevio43 (pedido designacao : Date) : Bool := antes pedido designacao

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 2 (vigor 2021-07-01). The statutory auditor can be registered only if, besides
n.º 1, adequate resources and the specific independence requirements are met. -/
def registoRoc43 (requisitosGerais meiosAdequados independencia : Bool) : Bool := requisitosGerais && meiosAdequados && independencia

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 3 (vigor 2021-07-01). The person may perform the functions if registered, or if
the ASF exceptionally authorised transitional performance before registration. -/
def podeExercer43 (registado autorizadoTransitoriamente : Bool) : Bool := registado || autorizadoTransitoriamente

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 5 (vigor 2021-07-01). Registration is refused when
the applicant, notified to cure deficiencies in a reasonable period, did not do so by the day set,
passed to the next working day if the ASF is closed on it. On `hoje` that day is over. -/
def recusaPorInsuficiencia43 (C : Cal) (insuficiente : Bool) (prazoFixado hoje : Date)
    (supriuEm : Option Date) : Bool :=
  let fim := transferido C prazoFixado
  insuficiente && antes fim hoje && !supriuEm.any fun d => ate d fim

/-- With a period until 30 June 2027 and a document still missing: no refusal on the 10th nor on the
30th, but only from 1 July. -/
example : recusaPorInsuficiencia43 pt true (dt 2027 6 30) (dt 2027 6 10) none = false ∧
    recusaPorInsuficiencia43 pt true (dt 2027 6 30) (dt 2027 6 30) none = false ∧
    recusaPorInsuficiencia43 pt true (dt 2027 6 30) (dt 2027 7 1) none = true := by decide +kernel

/-- With a period until Sunday, 27 June 2027, a document handed in on Monday is still in time. -/
example :
    recusaPorInsuficiencia43 pt true (dt 2027 6 27) (dt 2027 6 29) (some (dt 2027 6 28)) = false ∧
    recusaPorInsuficiencia43 pt true (dt 2027 6 27) (dt 2027 6 29) none = true := by
  decide +kernel

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 8 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). Day
the 30 days end: counted from the receipt of the duly instructed application or, if more information
was requested, from its receipt. -/
def limiteTacito43 (C : Cal) (rececaoInstruido : Date) (rececaoComplementar : Option Date) : Date :=
  fimDias C (rececaoComplementar.getD rececaoInstruido) 30

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 8 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). On
day `hoje` the registration is deemed made: the ASF did not pronounce from the receipt of the
application to the end of the period, and the period is over. -/
def registoTacito43 (C : Cal) (rececaoInstruido : Date)
    (rececaoComplementar pronuncia : Option Date) (hoje : Date) : Bool :=
  let lim := limiteTacito43 C rececaoInstruido rececaoComplementar
  antes lim hoje && !pronuncia.any fun p => ate rececaoInstruido p && ate p lim

/-- Source: Lei 147/2015 [anexo] art. 43 n.º 10 (vigor 2021-07-01). The definitive registration of the appointment with the
commercial registry depends on the registration with the ASF. -/
def podeRegistoComercial43 (registoAsf outrosRequisitos : Bool) : Bool := registoAsf && outrosRequisitos

/-- No tacit registration if the ASF pronounced on the application within the period. -/
theorem sem_tacito_se_pronunciou (C : Cal) (r : Date) (c : Option Date) (p hoje : Date)
    (hr : ate r p = true) (h : ate p (limiteTacito43 C r c) = true) :
    registoTacito43 C r c (some p) hoje = false := by
  simp [registoTacito43, hr, h]

/-! ## RJASR, art. 44.º: refusal of registration -/

/-- Consequence of a refusal of registration. -/
inductive Consequencia44
  | soAsPessoas
  | asfFixaPrazoParaRegularizar
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 44 n.º 2 (vigor 1900-01-01). The refusal covers only the persons that do not meet the
requirements, unless that is the case for the majority of the members of the body or the legal or statutory requirements for
its normal operation are no longer met, in which case the ASF sets a period to regularise. -/
def consequencia44 (membros faltosos : Nat) (funcionamentoNormalSemFaltosos : Bool) : Consequencia44 :=
  if membros < 2 * faltosos || !funcionamentoNormalSemFaltosos then .asfFixaPrazoParaRegularizar else .soAsPessoas

theorem todos_faltosos_regularizar (n : Nat) (h : 0 < n) (f : Bool) :
    consequencia44 n n f = .asfFixaPrazoParaRegularizar := by
  simp only [consequencia44]
  have : n < 2 * n := by omega
  simp [this]

/-- Exactly half of the members failing is not "a maioria": the refusal stays with the persons, if the body can still
operate. -/
theorem metade_nao_e_maioria : consequencia44 4 2 true = .soAsPessoas := by decide

/-! ## RJASR, art. 46.º: shareholders' agreements -/

/-- Who may ask for the registration. -/
inductive Requerente46 | parte | empresa | terceiro
  deriving DecidableEq, Repr

/-- Source: Lei 147/2015 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Any party to the agreement or the company may ask. -/
def podeRequerer46 : Requerente46 → Bool
  | .parte => true
  | .empresa => true
  | .terceiro => false

/-- Source: Lei 147/2015 [anexo] art. 46 n.º 2, art. 13 (vigor 1900-01-01). The request is made
within 15 days after the agreement, which must exist to be registered. -/
def pedidoNoPrazo46 (C : Cal) (celebracao pedido : Date) : Bool :=
  ate celebracao pedido && ate pedido (fimDias C celebracao 15)

/-- Source: Lei 147/2015 [anexo] art. 46 n.º 1 (vigor 1900-01-01). A voting agreement between shareholders of an undertaking
supervised by the ASF is effective only if registered. -/
def eficaz46 (relativoAoVoto empresaSujeitaAsf registado : Bool) : Bool :=
  !(relativoAoVoto && empresaSujeitaAsf) || registado

theorem nao_registado_ineficaz : eficaz46 true true false = false := by decide

/-! ## RJASR, art. 52.º: conditions for the authorisation -/

/-- Facts on an application for authorisation. Money in cents. -/
structure Pedido52 where
  sociedadeAnonima : Bool
  objetoExclusivo : Bool
  capitalSocial : Cents
  capitalSubscritoERealizado : Bool
  acionistasQualificadosIdoneos : Bool
  sedeEAdministracaoEmPortugal : Bool
  programaAtividades : Bool
  fundosBaseSuficientesParaPisoMCR : Bool
  fundosElegiveisParaSCR : Bool
  fundosBaseParaMCR : Bool
  sistemaGovernacao : Bool
  relacoesEstreitas : Bool
  semEntravesRelacoes : Bool
  semEntravesPaisTerceiro : Bool
  /-- It will cover the liability branch of art. 8.º j), beyond the liability of the carrier, which
  l) leaves out. -/
  cobreRamoJ : Bool
  representantesSinistros : Bool

/-- Source: Lei 147/2015 [anexo] art. 52 (vigor 1900-01-01). All conditions a) to l) are met: the minimum capital of art. 60.º
(a parameter) is covered and, if there are close links, no obstacle exists; if the insurer covers the liability branch
of art. 8.º j), other than the liability of the carrier, claims representatives were appointed. -/
def cumpre52 (minimo60 : Cents) (p : Pedido52) : Bool :=
  p.sociedadeAnonima && p.objetoExclusivo && decide (minimo60 ≤ p.capitalSocial) && p.capitalSubscritoERealizado &&
  p.acionistasQualificadosIdoneos && p.sedeEAdministracaoEmPortugal && p.programaAtividades &&
  p.fundosBaseSuficientesParaPisoMCR && p.fundosElegiveisParaSCR && p.fundosBaseParaMCR && p.sistemaGovernacao &&
  (!p.relacoesEstreitas || (p.semEntravesRelacoes && p.semEntravesPaisTerceiro)) &&
  (!p.cobreRamoJ || p.representantesSinistros)

/-- Source: Lei 147/2015 [anexo] art. 52 (vigor 1900-01-01). The authorisation may be granted only if the conditions are
met; the ASF may still refuse. -/
def podeConceder52 (minimo60 : Cents) (p : Pedido52) (asfDecideConceder : Bool) : Bool := asfDecideConceder && cumpre52 minimo60 p

theorem concessao_exige_condicoes (m : Cents) (p : Pedido52) (b : Bool) (h : podeConceder52 m p b = true) :
    cumpre52 m p = true := by
  simp only [podeConceder52, Bool.and_eq_true] at h; exact h.2

theorem sem_capital_minimo_sem_concessao (m : Cents) (p : Pedido52) (b : Bool) (h : p.capitalSocial < m) :
    podeConceder52 m p b = false := by
  have : decide (m ≤ p.capitalSocial) = false := by
    simp only [decide_eq_false_iff_not]; exact Int.not_le.mpr h
  simp [podeConceder52, cumpre52, this]

/-! ## RJASR, art. 55.º: examination of the application -/

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 1 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). Last
day for the ASF to tell the applicants' representative of the irregularities: one month from the
application. -/
def limiteInformarIrregularidades55 (C : Cal) (requerimento : Date) : Date :=
  fimMeses C requerimento 1

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 1 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). Last
day to cure the irregularities: one month from the information. -/
def limiteSuprir55 (C : Cal) (informadoEm : Date) : Date := fimMeses C informadoEm 1

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 1 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). The
application lapses and is filed away: the ASF informed the applicants, the period to cure is over on
`hoje`, and they did not cure by then.

Applicants who had cured before they were informed do not lose the application: the text gives the
month «para as suprir, sob pena de caducidade», and nothing is left to cure. -/
def caducou55 (C : Cal) (informadoEm supridoEm : Option Date) (hoje : Date) : Bool :=
  informadoEm.any fun i =>
    antes (limiteSuprir55 C i) hoje && !supridoEm.any fun s => ate s (limiteSuprir55 C i)

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 3 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). Last
day for the ASF's decision on conformity: three months from the day the application is correctly and
completely instructed. -/
def limiteDecisao55 (C : Cal) (instruidoEm : Date) : Date := fimMeses C instruidoEm 3

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 5 (vigor 2021-07-01). The ASF must consult the supervisory authority of the other
Member State before authorising a subsidiary of, or an undertaking controlled by the same person as, an authorised insurer,
reinsurer, credit institution, investment firm or UCITS manager there. -/
def deveConsultarEstadoMembro55 (filialDeAutorizada filialDaMaeDeAutorizada controladaPelaMesmaPessoa : Bool) : Bool :=
  filialDeAutorizada || filialDaMaeDeAutorizada || controladaPelaMesmaPessoa

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 6 (vigor 2021-07-01). The same for the Banco de Portugal or the CMVM and
credit institutions, investment firms and fund managers authorised or registered in Portugal. -/
def deveConsultarAutoridadeNacional55 (filialDeAutorizada filialDaMaeDeAutorizada controladaPelaMesmaPessoa : Bool) : Bool :=
  filialDeAutorizada || filialDaMaeDeAutorizada || controladaPelaMesmaPessoa

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 7 (vigor 2021-07-01), art. 13 (vigor 1900-01-01). Last
day for the Banco de Portugal or the CMVM to answer the consultation: two months from it. -/
def limiteConsulta55 (C : Cal) (consulta : Date) : Date := fimMeses C consulta 2

/-- Source: Lei 147/2015 [anexo] art. 55 n.º 9 (vigor 2021-07-01). The ASF notifies EIOPA and the host authority if it wishes
to authorise an undertaking whose activity partly rests on services or establishment in another Member State and may
probably be relevant to that State's market. -/
def deveNotificarEiopa55 (baseadoEmOutroEstado relevanteParaMercado pretendeAutorizar : Bool) : Bool :=
  baseadoEmOutroEstado && relevanteParaMercado && pretendeAutorizar

/-- Without prior information from the ASF the application cannot lapse. -/
theorem sem_informacao_nao_caduca (C : Cal) (s : Option Date) (h : Date) :
    caducou55 C none s h = false := rfl

/-- Applicants told of the irregularities on 27 November 2026: the month to cure ends on Sunday 27
December, and they may still cure them on Monday. -/
theorem suprir55_transferido : limiteSuprir55 pt (dt 2026 11 27) = dt 2026 12 28 := by
  decide +kernel

end Law.Acts.Lei_147_2015.P001
