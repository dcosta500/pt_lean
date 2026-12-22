import Law.Common

/-!
# Varios — batch 2030

## Articles formalized
* Portaria 262/2016 [corpo] arts. 2, 3 (pharmacies' specific remuneration for generic price reduction:
  per-package fee, quarterly savings S and costs C, automatic discount and credit notes).
* Portaria 170/2017 [corpo] art. 4 (application in time of amended arts. 1, 5, 9 of Portaria 280/2013 and
  staggered online consultation of enforcement proceedings by date of filing).
* Portaria 181/2017 [corpo] arts. 1, 2, 7 (online civil-registry certificate: 6-month access, unlimited for
  death; 48-hour payment window; 6-month roll-out of non-marriage certificates).
* Portaria 301-A/2018 [corpo] arts. 2, 2-A (ISP rates for petrol and diesel; extraordinary reduction until
  2022-04-30).
* Portaria 314-A/2018 [corpo] arts. 3, 4-A (2019 price revision: 5 % cap on reductions; 2019 submission and
  entry-into-force dates).
* Portaria 288/2019 [corpo] arts. 9, 22 (CFS curriculum credit rules; transitional adaptation deadline).
* Portaria 150/2020 [decreto] art. 4; [anexo] arts. 8, 9, 14, 18 (entry into force; minimum scores; exam
  weighting and validity; disability certificate threshold and documents; placement and publication).
* Portaria 303/2020 [decreto] arts. 4, 5, 7, 9, 10, 11 (VAT bad-debt prior-authorisation procedure:
  six-month filing windows, 2-day / 10-day / 8-day periods, automatic rejection, cancellation cut-off).

Triaged: Portaria 150/2020 [anexo] art. 4 (`organisational`: deadlines fixed by DGES despacho).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Portaria 262/2016's S = Σ (PRh·T − PRn·T)·E is kept
  exact in units of 10⁻⁵ cent (cents × milli-percent). C excludes VAT (art. 3 n.º 3): the 0,35 € fee includes
  VAT at the medicine's rate (art. 2 n.º 2), so C = 35·N/(1+iva) cents; the Portaria gives no rounding, we floor
  (in 10⁻⁵ cent). The VAT rate is a parameter.
* Portaria 262/2016 art. 3 n.º 4 says that when S − C is negative "haverá um desconto automático"
  but never states its amount. We encode the amount as the deficit C − S (the only number the
  article computes), shared in proportion to each pharmacy's remuneration (n.º 5), i.e. to its
  fee-earning packages; the other reading is in the findings.
* Month periods use `addMonths` (same day k months later, clamped to the month's last day); a period "de seis
  meses contados a partir de X" ends on `addMonths X 6` (inclusive). Day periods use `Date.addDays`.
* Portaria 170/2017 art. 4 n.º 4: "findos há menos de seis meses" is measured at the consultation date `t`:
  `t < addMonths fim 6`.
* Portaria 181/2017 art. 7: entry into force 2017-06-01 is read from art. 6.
* Portaria 301-A/2018 art. 2-A states only the end ("Até 30 de abril de 2022"); its start is taken as the DB
  vigor of art. 2-A (2022-02-01).
* Portaria 314-A/2018 art. 3: a revised PVP is admissible in 2019 iff 100·novo ≥ 95·máximo; the clamp to the
  floor rounds up to a whole cent (rounding not stated).
* Portaria 150/2020 [decreto] art. 4 n.º 1: "dia útil seguinte" = next Monday–Friday that is not a holiday;
  holidays are an input. Publication 2020-06-22 (DR n.º 119/2020) as shown by the DB.
* Portaria 303/2020 arts. 7 and 11: the response deadline is that of CIVA (DL 102/2008 [anexo4]) art. 78-B
  n.º 6, i.e. the end of the deadline for the periodic return of art. 78-C n.º 1, which is a parameter here.
* Judgment facts ("salvo as exceções previstas na lei", the agent's view that conditions are met, school-year end,
  institutional pre-requisites) are `Bool`/`Date` inputs.

## Theorems
* `desconto_nulo_se_poupanca_cobre`, `desconto_excede_remuneracao_se_poupanca_negativa`,
  `poupanca_negativa_possivel`, `quotaDesconto_le_total` (Portaria 262/2016 art. 3).
* `bandas_cobrem`, `bandas_disjuntas`, `consulta_antitona` (Portaria 170/2017 art. 4 n.º 4: the four bands
  cover every valid filing date without overlap; older proceedings never open earlier).
* `reducao_extraordinaria` (Portaria 301-A/2018 art. 2-A: exactly 20 € / 10 € per 1000 l below art. 2).
* `pvpRevisto_admissivel`, `pvpRevisto_neutro` (Portaria 314-A/2018 art. 3); `antecedencia_4A`.
* `alinea_a_redundante` (Portaria 288/2019 art. 9: with the 120-credit rule, the 30-credit work-context floor
  and the 70 % technical floor, the 30 % general cap holds automatically).
* `vigor_150_2020_sem_feriados`, `minimo_mais_alto_restringe` (Portaria 150/2020).
* `resultadoMantido_falso_nos_concursos_desde_2021` (finding, Portaria 150/2020 anexo art. 18
  n.º 6).
* `prazo_pedido_igual_civa`, `indeferimento_iff_tardio`, `retificacao_pode_ultrapassar_prazo`
  (Portaria 303/2020).

## Findings
* Portaria 262/2016 art. 3 n.º 4 (depends on the reading): the amount of the "desconto automático"
  is not stated. If it is the whole deficit C − S (`desconto`), whenever S < 0 (average reference
  prices rose year on year) pharmacies refund more than the whole specific remuneration they
  received (`desconto_excede_remuneracao_se_poupanca_negativa`, `poupanca_negativa_possivel`). If it
  cannot pass the remuneration received, to which n.º 5 makes it «proporcional», the defect
  disappears; no definition encodes that limit, and the article does not say which holds.
* Portaria 150/2020 [anexo] art. 18 n.º 6: «mantido no sítio da Internet da DGES até 31 de dezembro
  de 2020» is a fixed date in a regulation that applies "a partir da candidatura ... do ano letivo
  de 2020-2021, inclusive" ([decreto] art. 4 n.º 2) with annual vacancies (anexo art. 5). The defect
  is only the date: the duty to publish and keep the results stays in the later contests, where the
  date can be read as 31 December of the year of the contest.
  `resultadoMantido_falso_nos_concursos_desde_2021` shows only that the date, as written, comes
  before their results.

## Notes (not findings)
* Portaria 303/2020 art. 4 n.º 1 repeats CIVA art. 78-B n.º 1's six-month window (`prazo_pedido_igual_civa`).
* Portaria 303/2020 arts. 7 n.º 2 / 11 n.º 2 let a response be amended for 8 days after submission, which can
  run past the CIVA art. 78-B n.º 6 response deadline (`retificacao_pode_ultrapassar_prazo`); it only amends
  information filed in time, so it is noted, not claimed.
* Spent rules formalized anyway: Portaria 301-A/2018 art. 2-A (until 2022-04-30), Portaria 314-A/2018 arts. 3
  and 4-A (2019 only), Portaria 181/2017 art. 7, Portaria 170/2017 art. 4, Portaria 288/2019 art. 22.

## Left out
* Portaria 262/2016 art. 2 n.º 3 (how the average reduction of the reference price is measured) and
  art. 3 n.º 1 (quarterly computation).
* Portaria 181/2017 art. 1 n.os 1 and 3, art. 2 n.º 1 (what the online certificate is; access code;
  request on the site).
* Portaria 150/2020 anexo art. 8 n.º 3 (conditions published on the site), art. 9 n.º 1 and art. 18
  n.os 1 and 5 (competence; reasons for an exclusion), art. 18 n.os 2 and 7 (labels of the result;
  contents of the lists).
* Portaria 303/2020 art. 4 n.º 3 and art. 9 n.º 3 (contents of the requests, without a condition to
  decide).
-/

namespace Law.Acts.Varios.P2030
open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem le_key {a b : Date} : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_key {a b : Date} : a < b ↔ a.key < b.key := Iff.rfl

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-! ## Portaria 262/2016 arts. 2 and 3 -/

/-- Source: Portaria 262/2016 [corpo] art. 2 n.ºs 1-2 (vigor 2018-07-01). Fee (cents, VAT included) for one package: 35 when dispensed at a price ≤ the 4th lowest price of its homogeneous group, else 0. -/
def taxaEmbalagem (pvp quartoPrecoMaisBaixo : Cents) : Cents :=
  if pvp ≤ quartoPrecoMaisBaixo then 35 else 0

/-- One medicine line in the quarterly computation. -/
structure LinhaS where
  prHomologo : Cents      -- PR t_h
  prAnalise : Cents       -- PR t_n
  taxaComp : Rate         -- reimbursement rate in t_n (milli-percent)
  embalagens : Nat        -- packages dispensed in t_n
  grupoEmAmbos : Bool     -- homogeneous group in force in both t_n and t_h
  deriving Repr

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 2 (vigor 2018-07-01). Savings S = Σ [(PRh·T) − (PRn·T)]·E over groups in force in both quarters (units 10⁻⁵ cent). -/
def poupanca (ls : List LinhaS) : Int :=
  ((ls.filter (·.grupoEmAmbos)).map
    (fun l => (l.prHomologo * l.taxaComp - l.prAnalise * l.taxaComp) * (l.embalagens : Int))).sum

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 3 (vigor 2018-07-01). Costs C: the fees paid for `n` packages in the quarter, excluding VAT at rate `iva` (units 10⁻⁵ cent, floored). -/
def custos (n : Nat) (iva : Rate) : Int :=
  35 * 100000 * 100000 * (n : Int) / (100000 + iva)

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 4 (vigor 2018-07-01). Automatic discount when S − C < 0, read as the deficit C − S. -/
def desconto (s c : Int) : Int := if s - c < 0 then c - s else 0

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 5 (vigor 2018-07-01). A pharmacy's share of the discount, proportional to its specific remuneration (packages `proprias` out of `total`). -/
def quotaDesconto (descontoTotal proprias total : Nat) : Nat :=
  descontoTotal * proprias / total

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 4 (vigor 2018-07-01). The discount is applied in the month after the one in which the difference is computed: (year, month). -/
def mesDesconto (apuramento : Date) : Nat × Nat :=
  if apuramento.m = 12 then (apuramento.y + 1, 1) else (apuramento.y, apuramento.m + 1)

/-- Source: Portaria 262/2016 [corpo] art. 3 n.º 6 (vigor 2018-07-01). Credit notes are due at most one month after the discount is made. -/
def notaCreditoTempestiva (efetivacao emissao : Date) : Bool :=
  efetivacao ≤ emissao && emissao ≤ addMonths efetivacao 1

theorem desconto_nulo_se_poupanca_cobre (s c : Int) (h : c ≤ s) : desconto s c = 0 := by
  unfold desconto; split <;> omega

/-- Finding (depends on the reading): if the discount is the whole deficit C − S, with negative
savings it exceeds the remuneration paid (C). If it is limited to that remuneration, it does not. -/
theorem desconto_excede_remuneracao_se_poupanca_negativa (s c : Int) (hs : s < 0) (hc : 0 ≤ c) :
    desconto s c > c := by
  unfold desconto; split <;> omega

/-- S < 0 is reachable: a reference price that rose year on year. -/
theorem poupanca_negativa_possivel :
    poupanca [⟨1000, 1100, 69000, 10, true⟩] < 0 := by decide

theorem quotaDesconto_le_total (d p t : Nat) (h : p ≤ t) : quotaDesconto d p t ≤ d := by
  unfold quotaDesconto
  rcases Nat.eq_zero_or_pos t with ht | ht
  · subst ht; simp
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm t d]; exact Nat.mul_le_mul_left d h)

/-! ## Portaria 170/2017 art. 4 -/

/-- Provisions of Portaria 280/2013 whose application date art. 4 fixes. -/
inductive Disposicao280 | art1 | revogacaoArt2 | art5 | art9
  deriving DecidableEq, Repr

/-- Source: Portaria 170/2017 [corpo] art. 4 n.ºs 1-3 (vigor 1900-01-01). Start of application: arts. 1 and revocation of 2 on 2017-07-01; art. 5 on 2017-09-01; art. 9 on 2017-09-18. -/
def inicioAplicacao : Disposicao280 → Date
  | .art1 | .revogacaoArt2 => ⟨2017, 7, 1⟩
  | .art5 => ⟨2017, 9, 1⟩
  | .art9 => ⟨2017, 9, 18⟩

/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 a) (vigor 1900-01-01). Filed since 2013-09-01. -/
def emA (t : Date) : Prop := (⟨2013, 9, 1⟩ : Date) ≤ t
/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 b) (vigor 1900-01-01). Filed 2012-05-13 … 2013-08-31. -/
def emB (t : Date) : Prop := (⟨2012, 5, 13⟩ : Date) ≤ t ∧ t ≤ ⟨2013, 8, 31⟩
/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 c) (vigor 1900-01-01). Filed 2009-03-31 … 2012-05-12. -/
def emC (t : Date) : Prop := (⟨2009, 3, 31⟩ : Date) ≤ t ∧ t ≤ ⟨2012, 5, 12⟩
/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 d) (vigor 1900-01-01). Filed before 2009-03-31. -/
def emD (t : Date) : Prop := t < ⟨2009, 3, 31⟩

/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 a)-d) (vigor 1900-01-01). Date from which a proceeding filed on `inst` is open to consultation: 2017-05-29 / 2017-09-01 / 2017-12-01 / 2018-03-01. -/
def dataConsulta (inst : Date) : Date :=
  if (⟨2013, 9, 1⟩ : Date) ≤ inst then ⟨2017, 5, 29⟩
  else if (⟨2012, 5, 13⟩ : Date) ≤ inst then ⟨2017, 9, 1⟩
  else if (⟨2009, 3, 31⟩ : Date) ≤ inst then ⟨2017, 12, 1⟩
  else ⟨2018, 3, 1⟩

/-- State of an enforcement proceeding at the consultation date. -/
inductive EstadoProcesso
  | pendente
  | findo (fim : Date) (arquivado : Bool)

/-- Source: Portaria 170/2017 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Covered proceedings: pending, or finished less than six months before `t` and not yet archived. -/
def abrangido (e : EstadoProcesso) (t : Date) : Bool :=
  match e with
  | .pendente => true
  | .findo fim arq => !arq && t < addMonths fim 6

/-- Source: Portaria 170/2017 [corpo] art. 4 n.ºs 4-5 (vigor 1900-01-01). Consultation on date `t`: a covered proceeding from its band date, or earlier if the enforcement agent considers conditions met. -/
def consultavel (inst t : Date) (e : EstadoProcesso) (agenteAntecipa : Bool) : Bool :=
  abrangido e t && (dataConsulta inst ≤ t || agenteAntecipa)

theorem bandas_cobrem (t : Date) (h : t.valid = true) : emA t ∨ emB t ∨ emC t ∨ emD t := by
  have := daysInMonth_le_31 t.y t.m
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [emA, emB, emC, emD, le_key, lt_key, Date.key]
  omega

theorem bandas_disjuntas (t : Date) :
    ¬ (emA t ∧ emB t) ∧ ¬ (emB t ∧ emC t) ∧ ¬ (emC t ∧ emD t) ∧ ¬ (emA t ∧ emC t) ∧
    ¬ (emA t ∧ emD t) ∧ ¬ (emB t ∧ emD t) := by
  simp only [emA, emB, emC, emD, le_key, lt_key, Date.key]
  omega

/-- Proceedings filed earlier never become consultable earlier. -/
theorem consulta_antitona (i j : Date) (h : i ≤ j) : dataConsulta j ≤ dataConsulta i := by
  unfold dataConsulta
  repeat' split
  all_goals simp only [le_key, Date.key] at *
  all_goals omega

/-! ## Portaria 181/2017 arts. 1, 2 and 7 -/

/-- Source: Portaria 181/2017 [corpo] art. 1 n.ºs 2, 4 (vigor 2023-09-01). Access on date `t` to an online certificate issued on `emissao`: six months, except the death certificate, unlimited. -/
def acessoAtivo (obito : Bool) (emissao t : Date) : Bool :=
  emissao ≤ t && (obito || t ≤ addMonths emissao 6)

/-- Source: Portaria 181/2017 [corpo] art. 1 n.ºs 2, 4 (vigor 2023-09-01). Date at which the information shown is frozen: issue date, except death certificates (permanently updated, i.e. as at `t`). -/
def informacaoReportadaA (obito : Bool) (emissao t : Date) : Date :=
  if obito then t else emissao

/-- Source: Portaria 181/2017 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Any citizen may request, save legal exceptions. -/
def podePedir (excecaoLegal : Bool) : Bool := !excecaoLegal

/-- Source: Portaria 181/2017 [corpo] art. 2 n.ºs 3-4 (vigor 1900-01-01). Request cancelled unless paid by credit card at once or within 48 hours of the payment reference (`horasPagamento` = hours from reference to payment, none if unpaid). -/
def pedidoCancelado (pagoCartao : Bool) (horasPagamento : Option Nat) (horasDecorridas : Nat) : Bool :=
  !pagoCartao &&
    (match horasPagamento with
     | some h => decide (48 < h)
     | none => decide (48 < horasDecorridas))

/-- Source: Portaria 181/2017 [corpo] art. 6 (vigor 1900-01-01). Entry into force on 2017-06-01. -/
def vigor181 : Date := ⟨2017, 6, 1⟩

/-- Registry types. -/
inductive TipoRegisto | nascimento | casamento | obito | maternidade | perfilhacao
  deriving DecidableEq, Repr

/-- Source: Portaria 181/2017 [corpo] art. 7 (vigor 1900-01-01). Latest date for the online certificate to be available: marriage at entry into force; other types within 6 months of it. -/
def prazoDisponibilizacao : TipoRegisto → Date
  | .casamento => vigor181
  | _ => addMonths vigor181 6

example : prazoDisponibilizacao .nascimento = ⟨2017, 12, 1⟩ := by decide

/-! ## Portaria 301-A/2018 arts. 2 and 2-A -/

inductive Combustivel | gasolina | gasoleo
  deriving DecidableEq, Repr

/-- Source: Portaria 301-A/2018 [corpo] art. 2 n.ºs 1-2 (vigor 1900-01-01). ISP rates (cents per 1000 l): unleaded petrol € 526,64; diesel € 343,15. -/
def ispBase : Combustivel → Cents
  | .gasolina => 52664
  | .gasoleo => 34315

/-- Source: Portaria 301-A/2018 [corpo] art. 2-A n.ºs 1-2 (vigor 2022-02-01). Reduced rates until 2022-04-30 (cents per 1000 l): petrol € 506,64; diesel € 333,15. -/
def ispReduzida : Combustivel → Cents
  | .gasolina => 50664
  | .gasoleo => 33315

/-- Source: Portaria 301-A/2018 [corpo] art. 2-A n.º 1 (vigor 2022-02-01). Reduction period: from the article's vigor (2022-02-01) until 2022-04-30. -/
def periodoReducao (d : Date) : Bool := (⟨2022, 2, 1⟩ : Date) ≤ d && d ≤ (⟨2022, 4, 30⟩ : Date)

/-- Source: Portaria 301-A/2018 [corpo] art. 2-A n.ºs 1-2 (vigor 2022-02-01). Applicable ISP rate on date `d`. -/
def taxaISP (c : Combustivel) (d : Date) : Cents :=
  if periodoReducao d then ispReduzida c else ispBase c

theorem reducao_extraordinaria (c : Combustivel) :
    ispBase c - ispReduzida c = (match c with | .gasolina => 2000 | .gasoleo => 1000) := by
  cases c <;> decide

/-! ## Portaria 314-A/2018 arts. 3 and 4-A -/

/-- Source: Portaria 314-A/2018 [corpo] art. 3 (vigor 2018-12-15). In 2019 the annual revision cannot cut the maximum PVP by more than 5 %. -/
def revisaoAdmissivel (ano : Nat) (pvpMax novo : Cents) : Bool :=
  ano != 2019 || decide (95 * pvpMax ≤ 100 * novo)

/-- Source: Portaria 314-A/2018 [corpo] art. 3 (vigor 2018-12-15). Revised price: the computed one, floored in 2019 at 95 % of the current maximum (rounded up to a cent). -/
def pvpRevisto (ano : Nat) (pvpMax calculado : Cents) : Cents :=
  if ano = 2019 then max calculado ((95 * pvpMax + 99) / 100) else calculado

theorem pvpRevisto_admissivel (ano : Nat) (p c : Cents) :
    revisaoAdmissivel ano p (pvpRevisto ano p c) = true := by
  unfold revisaoAdmissivel pvpRevisto
  by_cases h : ano = 2019
  · subst h; simp only [if_true, bne_self_eq_false, Bool.false_or, decide_eq_true_eq]
    unfold Cents at *
    omega
  · simp [h]

theorem pvpRevisto_neutro (ano : Nat) (p c : Cents) (h : revisaoAdmissivel ano p c = true) :
    pvpRevisto ano p c = c := by
  unfold revisaoAdmissivel at h; unfold pvpRevisto
  by_cases ha : ano = 2019
  · subst ha
    simp only [bne_self_eq_false, Bool.false_or, decide_eq_true_eq] at h
    simp only [if_true]
    unfold Cents at *
    omega
  · simp [ha]

inductive TipoMedicamento | naoGenerico | generico
  deriving DecidableEq, Repr

/-- Source: Portaria 314-A/2018 [corpo] art. 4-A a)-b) (vigor 2018-12-15). 2019 deadline for price lists: 2019-01-15 (non-generics), 2019-02-15 (generics). -/
def prazoListagens : TipoMedicamento → Date
  | .naoGenerico => ⟨2019, 1, 15⟩
  | .generico => ⟨2019, 2, 15⟩

/-- Source: Portaria 314-A/2018 [corpo] art. 4-A a)-b) (vigor 2018-12-15). 2019 entry into force of those prices: 2019-02-01 (non-generics), 2019-03-01 (generics). -/
def vigorPrecos : TipoMedicamento → Date
  | .naoGenerico => ⟨2019, 2, 1⟩
  | .generico => ⟨2019, 3, 1⟩

/-- Source: Portaria 314-A/2018 [corpo] art. 4-A (vigor 2018-12-15). Submission timely in 2019. -/
def listagemTempestiva (t : TipoMedicamento) (submissao : Date) : Bool := submissao ≤ prazoListagens t

/-- Lead time between deadline and entry into force: 17 days for non-generics, 14 for generics. -/
theorem antecedencia_4A :
    (vigorPrecos .naoGenerico).toDays - (prazoListagens .naoGenerico).toDays = 17 ∧
    (vigorPrecos .generico).toDays - (prazoListagens .generico).toDays = 14 := by decide

/-! ## Portaria 288/2019 arts. 9 and 22 -/

/-- Credits and semesters of a CFS curriculum. -/
structure CurriculoCFS where
  semestres : Nat
  geral : Nat
  tecnica : Nat
  contexto : Nat
  semestresContexto : Nat
  adicional : Nat
  semestresAdicional : Nat
  deriving Repr

/-- Source: Portaria 288/2019 [corpo] art. 9 n.ºs 1-3 (vigor 1900-01-01). Curriculum check: as a rule 4 semesters / 120 credits; general ≤ 30 % of 90; technical ≥ 70 % of 90; work context ≥ 1 semester, 30 credits; additional ≤ 1 semester, 30 credits. -/
def curriculoValido (c : CurriculoCFS) (excecaoRegra : Bool) : Bool :=
  (excecaoRegra || (c.semestres == 4 && c.geral + c.tecnica + c.contexto == 120)) &&
  decide (100 * c.geral ≤ 30 * 90) && decide (70 * 90 ≤ 100 * c.tecnica) &&
  decide (1 ≤ c.semestresContexto) && decide (30 ≤ c.contexto) &&
  decide (c.semestresAdicional ≤ 1) && decide (c.adicional ≤ 30)

/-- Under the 120-credit rule, alínea a) follows from alíneas b) and c). -/
theorem alinea_a_redundante (g t ctx : Nat) (h : g + t + ctx = 120) (hc : 30 ≤ ctx)
    (ht : 70 * 90 ≤ 100 * t) : 100 * g ≤ 30 * 90 := by omega

/-- Source: Portaria 288/2019 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Adaptation of current CFS done by the end of school year 2019-2020 (end date an input). -/
def adaptacaoTempestiva (conclusao fimAnoLetivo2019_2020 : Date) : Bool := conclusao ≤ fimAnoLetivo2019_2020

inductive RegulamentoAplicavel | interno | anterior
  deriving DecidableEq, Repr

/-- Source: Portaria 288/2019 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Until the UPM internal regulation is in force, the existing regulation applies. -/
def regulamentoUPM (regInternoEmVigor : Bool) : RegulamentoAplicavel :=
  if regInternoEmVigor then .interno else .anterior

/-! ## Portaria 150/2020 -/

/-- Source: Portaria 150/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). First working day (Mon–Fri, not a holiday) after `t`. -/
def diaUtilSeguinte (feriado : Date → Bool) (t : Date) : Date :=
  (((List.range 14).map (fun k => t.addDays (k + 1))).find?
    (fun d => decide (d.weekday < 5) && !feriado d)).getD (t.addDays 1)

/-- Source: Portaria 150/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Entry into force: working day after publication (2020-06-22). -/
def vigor150 (feriado : Date → Bool) : Date := diaUtilSeguinte feriado ⟨2020, 6, 22⟩

theorem vigor_150_2020_sem_feriados : vigor150 (fun _ => false) = ⟨2020, 6, 23⟩ := by decide

/-- Source: Portaria 150/2020 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The regulation governs the candidacy for the school year starting in `anoInicio` from 2020-2021 inclusive. -/
def regulamentoAplicaAo (anoInicio : Nat) : Bool := 2020 ≤ anoInicio

/-- Scores of a candidate (scale 0-200). -/
structure Classificacoes where
  final : Nat
  provasB : List Nat
  provasC : List Nat
  deriving Repr

/-- Source: Portaria 150/2020 [anexo] art. 8 n.ºs 1-2 (vigor 1900-01-01). Eligibility for a pair: every score ≥ the minimum (95, or a higher one set by the institution) and pre-requisites met. -/
def elegivel (minimoInstituicao : Nat) (c : Classificacoes) (preRequisitos : Bool) : Bool :=
  let m := max 95 minimoInstituicao
  decide (m ≤ c.final) && c.provasB.all (m ≤ ·) && c.provasC.all (m ≤ ·) && preRequisitos

theorem minimo_mais_alto_restringe (m₁ m₂ : Nat) (h : m₁ ≤ m₂) (c : Classificacoes) (p : Bool)
    (he : elegivel m₂ c p = true) : elegivel m₁ c p = true := by
  simp only [elegivel, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at *
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := he
  refine ⟨⟨⟨by omega, fun x hx => ?_⟩, fun x hx => ?_⟩, h4⟩
  · have := h2 x hx; omega
  · have := h3 x hx; omega

/-- Source: Portaria 150/2020 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Weight of the knowledge exams in the application grade: 20 % to 30 % (milli-percent). -/
def ponderacaoValida (p : Rate) : Bool := decide (20000 ≤ p) && decide (p ≤ 30000)

/-- Source: Portaria 150/2020 [anexo] art. 9 n.ºs 2, 4 (vigor 1900-01-01). Exam scores usable only at the organising institution / network, in the exam year and the two following years. -/
def provaUtilizavel (mesmaInstituicaoOuRede : Bool) (anoProva anoCandidatura : Nat) : Bool :=
  mesmaInstituicaoOuRede && decide (anoProva ≤ anoCandidatura) && decide (anoCandidatura ≤ anoProva + 2)

/-- Documents of the online application. -/
inductive Documento
  | cursoPortugues | provasB | provasC | preReqDocumental | fichaPreReq
  | cursoEstrangeiro | equivalencia | provasHomologas | atestadoIncapacidade | comprovativoEmigrante
  | comprovativoResidencia
  deriving DecidableEq, Repr

/-- Source: Portaria 150/2020 [anexo] art. 14 n.º 3 (vigor 1900-01-01). The disability priority needs a multi-purpose certificate assessing incapacity ≥ 60 %. -/
def atestadoValido (incapacidadePct : Nat) : Bool := decide (60 ≤ incapacidadePct)

/-- Source: Portaria 150/2020 [anexo] art. 14 n.ºs 1-5 (vigor 1900-01-01). Documents required given the candidate's situation. -/
def documentosExigidos (estrangeiro substituiProvas preReqDoc preReqProvas
    priorDeficiencia priorEmigrante priorResidencia : Bool) : List Documento :=
  (if estrangeiro then [.cursoEstrangeiro, .equivalencia] else [.cursoPortugues]) ++
  [.provasB, .provasC] ++
  (if estrangeiro && substituiProvas then [.provasHomologas] else []) ++
  (if preReqDoc then [.preReqDocumental] else []) ++
  (if preReqProvas then [.fichaPreReq] else []) ++
  (if priorDeficiencia then [.atestadoIncapacidade] else []) ++
  (if priorEmigrante then [.comprovativoEmigrante] else []) ++
  (if priorResidencia then [.comprovativoResidencia] else [])

/-- Source: Portaria 150/2020 [anexo] art. 18 n.ºs 3-4 (vigor 1900-01-01). Placement: the first `vagas` admitted in ranking order; seats left by those who do not enrol go, in order, to the next admitted candidates. -/
def colocacao {α : Type} (ordenacao : List α) (vagas : Nat) (matricula : α → Bool) : List α :=
  let primeira := ordenacao.take vagas
  let livres := (primeira.filter (fun a => !matricula a)).length
  primeira.filter matricula ++ (ordenacao.drop vagas).take livres

/-- Source: Portaria 150/2020 [anexo] art. 18 n.º 6 (vigor 1900-01-01). Results stay on the DGES site until 2020-12-31. -/
def resultadoMantido (t : Date) : Bool := t ≤ (⟨2020, 12, 31⟩ : Date)

/-- Finding (fixed date): for any contest of school year 2021-2022 or later, the results come after
31 December 2020. It does not mean that the duty to keep them published has ended. -/
theorem resultadoMantido_falso_nos_concursos_desde_2021 (anoInicio : Nat) (t : Date)
    (_ha : regulamentoAplicaAo anoInicio = true) (hy : 2021 ≤ anoInicio) (ht : anoInicio ≤ t.y) :
    resultadoMantido t = false := by
  simp only [resultadoMantido, decide_eq_false_iff_not, le_key, Date.key]
  omega

/-! ## Portaria 303/2020 -/

/-- Source: DL 102/2008 [anexo4] art. 78-B n.º 1 (vigor 2020-04-01). CIVA: prior-authorisation request within six months of the credit becoming doubtful. -/
def civaPrazoPedido (duvidoso : Date) : Date := addMonths duvidoso 6

/-- Source: Portaria 303/2020 [decreto] art. 4 n.º 1 (vigor 2021-07-23). Supplier's request filed within six months from the date the credits become doubtful. -/
def prazoPedidoFornecedor (duvidoso : Date) : Date := addMonths duvidoso 6

/-- Source: Portaria 303/2020 [decreto] art. 4 n.ºs 1-2 (vigor 2021-07-23). Request admissible: timely, and all invoices of the same acquirer certified by the same ROC / certified accountant. -/
def pedidoFornecedorAdmissivel (duvidoso submissao : Date) (faturas : List (Nat × Nat)) : Bool :=
  duvidoso ≤ submissao && submissao ≤ prazoPedidoFornecedor duvidoso &&
  (match faturas with
   | [] => false
   | f :: fs => fs.all (· == f))

theorem prazo_pedido_igual_civa (d : Date) : prazoPedidoFornecedor d = civaPrazoPedido d := rfl

/-- Source: Portaria 303/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). AT confirms provisional acceptance within two days of submission. -/
def prazoAceitacaoProvisoria (submissao : Date) : Date := submissao.addDays 2

/-- Source: Portaria 303/2020 [decreto] art. 5 n.ºs 2-3 (vigor 1900-01-01). Automatic rejection unless the ROC / accountant confirms the certification within 10 days of submission. -/
def indeferimentoAutomatico (submissao : Date) (confirmacao : Option Date) : Bool :=
  match confirmacao with
  | none => true
  | some c => !(c ≤ submissao.addDays 10)

theorem indeferimento_iff_tardio (s c : Date) :
    indeferimentoAutomatico s (some c) = true ↔ s.addDays 10 < c := by
  simp only [indeferimentoAutomatico, Bool.not_eq_true', decide_eq_false_iff_not, le_key, lt_key]
  omega

/-- Source: Portaria 303/2020 [decreto] art. 7 n.º 1 (vigor 1900-01-01). After notification the acquirer may, until the CIVA art. 78-B n.º 6 deadline (an input), flag paid / not-in-default invoices or a different amount, with documentary proof. -/
def respostaAdquirenteTempestiva (notificacao submissao prazoCiva786 : Date) (comProva : Bool) : Bool :=
  notificacao ≤ submissao && submissao ≤ prazoCiva786 && comProva

/-- Source: Portaria 303/2020 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The acquirer may amend its response within eight days of submitting it; afterwards it is final. -/
def alteracaoAdquirentePermitida (submissao alteracao : Date) : Bool :=
  submissao ≤ alteracao && alteracao ≤ submissao.addDays 8

/-- The 8-day amendment window can end after the CIVA response deadline. -/
theorem retificacao_pode_ultrapassar_prazo :
    let prazo : Date := ⟨2021, 9, 15⟩
    respostaAdquirenteTempestiva prazo prazo prazo true = true ∧
    alteracaoAdquirentePermitida prazo ⟨2021, 9, 23⟩ = true ∧ prazo < ⟨2021, 9, 23⟩ := by
  decide

/-- Source: Portaria 303/2020 [decreto] art. 9 n.ºs 1-2 (vigor 1900-01-01). Acquirer's request within six months of the (total or partial) payment, all invoices from the same supplier prior-authorisation request. -/
def pedidoAdquirenteAdmissivel (pagamento submissao : Date) (pedidosOrigem : List Nat) : Bool :=
  pagamento ≤ submissao && submissao ≤ addMonths pagamento 6 &&
  (match pedidosOrigem with
   | [] => false
   | p :: ps => ps.all (· == p))

/-- Source: Portaria 303/2020 [decreto] art. 10 n.º 1 (vigor 1900-01-01). AT confirms provisional acceptance of the acquirer's request within two days. -/
def prazoAceitacaoAdquirente (submissao : Date) : Date := submissao.addDays 2

/-- Source: Portaria 303/2020 [decreto] art. 10 n.ºs 2-3 (vigor 1900-01-01). Any change requires cancelling and replacing the request, and cancellation is possible only before the supplier is notified. -/
def alteracaoPedidoAdquirente (anulacao : Date) (notificacaoFornecedor : Option Date) : Bool :=
  match notificacaoFornecedor with
  | none => true
  | some n => anulacao < n

/-- Source: Portaria 303/2020 [decreto] art. 11 n.º 1 (vigor 1900-01-01). After notification the supplier may validate or not, until the CIVA art. 78-B n.º 6 deadline (an input), with documentary proof. -/
def respostaFornecedorTempestiva (notificacao submissao prazoCiva786 : Date) (comProva : Bool) : Bool :=
  notificacao ≤ submissao && submissao ≤ prazoCiva786 && comProva

/-- Source: Portaria 303/2020 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The supplier may amend within eight days of submission; afterwards final. -/
def alteracaoFornecedorPermitida (submissao alteracao : Date) : Bool :=
  submissao ≤ alteracao && alteracao ≤ submissao.addDays 8

end Law.Acts.Varios.P2030
