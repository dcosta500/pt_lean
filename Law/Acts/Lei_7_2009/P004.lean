import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Tempo
import Law.Trabalho.Compensacao
import Law.Trabalho.Contraordenacoes

/-!
# Código do Trabalho (Lei 7/2009, annex), arts. 263–348: pay, occasional assignment, suspension,
# temporary closure, unpaid leave, pre-retirement, sanctions, credits, retirement

## Articles formalized
263 (Christmas allowance), 269 (holidays), 278 (time of payment), 289 and 293 (cedência ocasional),
296 (suspension by a fact concerning the worker), 302 and 304 (training and duties in a crisis),
309 (pay during closure), 311–313 and 316 (closure attributable to the employer: notice, security,
forbidden acts, crimes), 317 (unpaid leave), 318, 320, 321 (pre-retirement), 324 (late pay),
330 and 331 (disciplinary sanctions, abusive sanctions), 334 (joint liability of group companies),
337 (prescription and proof of credits), 338-A (outsourcing after dismissal), 348 (retirement or 70).

## Modelling choices and readings
* Money is in cents (ℕ); 1 % = 1000. Dates are `Law.Date`, or their day number where a calendar `C`
  (`Law.Prazos.Cal`) is needed. Months follow CC art. 279.º c) (`addMonths`).
* "decorridos N dias", "há mais de N meses": the N-th day itself is still inside the period.
  The 15 days of 312 n.º 3 are counted as 15 calendar days, not as the two weeks of CC art. 279.º d).
* Short periods for acts ("no prazo de cinco dias") follow CC art. 279.º: first day excluded, an end
  on a Sunday or holiday moves on (`ccEnd`). Minimum advance notices are plain calendar days.
* 263 n.º 2: "proporcional ao tempo de serviço" is by days of the civil year; days of a suspension
  due to the worker are taken out.
* 269 n.º 2: the value of the time off is compared at the hourly pay.
* 289 n.º 1 d): "renovável por iguais períodos" means each renewal lasts as long as the first period.
* 296 n.º 1: the month is counted as a period of CC art. 279.º b), c): the first day of the impediment is
  not counted, so one that starts on 5 January must last beyond 5 February.
* 296 n.º 5 only refers to the cases laid down elsewhere: one input.
* 311 n.º 2: "que determine ou possa determinar a paralisação" qualifies the lock-out and the refusal
  of work, not the case where the activity simply stops.
* 312 n.º 3: "após a sua constituição" is read as the constitution of the security (caução).
* 312 n.º 4: the top-up is the difference between what the new situation requires and the security
  given; pay for the closure grows in proportion to the daily pay and to the days.
* 313 n.º 1 e): a payment is pro rata when it is right to the cent.
* Criminal penalties need intent (CP art. 13.º), and an act that is both crime and
  contra-ordenação is punished as a crime (RGCO art. 20.º).
* 317 n.º 3: the text does not say at which date the 24 months and the three years are measured; the
  reference date is an input.
* 331 n.º 6 b): the 12 months are applied to the indemnity that replaces reinstatement (n.º 4).
* 337 n.º 1: "a partir do dia seguinte" is read as saying what CC art. 279.º b) says (the day of the end
  is not counted), so the last day is the anniversary of the end (`ultimoDiaCredito`). Interruption,
  suspension and the transfer of an end falling on a Sunday or holiday are not modelled.
* 324 n.º 1 makes the whole of art. 313.º applicable, including its n.º 3 (coima for negligence).
* 348 n.º 3: for a worker who turns 70 the 30 days are counted from the birthday.

## Findings
* `sem_sancao_reforco_doloso`: art. 312 n.º 6 fines only the "violação não dolosa" of the duty to
  top up the security (n.º 4), and leaves intent to art. 316 n.º 1, which punishes who closes "sem
  ter dado cumprimento ao disposto nos artigos 311.º e 312.º". The duty to top up for a pay rise or
  a longer closure arises after the closure. If art. 316 looks only at the duties existing when the
  employer closes, failing to top up by negligence costs a very serious coima and doing so on
  purpose costs nothing. A reading of art. 316 that covers later breaches removes the gap.

## Observations (not claimed as errors)
* `cinco_anos_so_com_divisor`: an assignment reaches five years only if its period divides 60 months.
* `dia_de_vencimento_nao_util`: pay due on a non-working day has to be paid before.
* `crise_protege_mais`: below 4/3 of the minimum wage, 75 % under art. 309 n.º 1 a) is less than the
  amount guaranteed in a business crisis (art. 305.º n.º 1 a)).
* `rendimento_309`: earnings from other work bring no gain until they exceed the pay due.
* `sem_sancao_leitura_ambos`: if art. 316 n.º 1 needed a breach of both articles, an intentional
  breach of one of them alone would have no sanction; the reading "either" is the coherent one.
* `renuncia_so_colectivo`: the two-thirds waiver of 312 n.º 2 names only collective dismissal.
* `minimos_320_diferem`: the two readings of the floor of 320 n.º 1 differ exactly when the reduced
  work pays less than 25 %.
* `aumento_pequeno_pior`: under 320 n.º 2 a raise below inflation updates the pension less than no
  raise at all.
* `representante_ate_seis_anos`: for a workers' representative with up to six years (or fractions)
  the 12-month floor of 331 n.º 6 b) absorbs the whole range of art. 392.º n.º 3.
* `aviso_tardio_348`: an employer who misses the 60-day notice stays bound for one more period only.

## Left out
Duties without a decidable condition are inputs: orientation of training (302 n.º 1), content of the
information of 311 n.º 3, proportionality (330 n.º 1). 312 n.º 5 and 317 n.º 4 refer to other regimes;
321 n.ºs 1–2 are permissions. Amounts of coimas are in `Law.Trabalho.Contraordenacoes`.
-/

namespace Law.Acts.Lei_7_2009.P004
open Law Law.Date Law.Prazos
open Law.Trabalho.Contraordenacoes (Grav Culpa)

/-! ## Common pieces -/

/-- `t` is more than `k` months after `d`. -/
def maisDe (k : Nat) (d t : Date) : Bool := decide ((addMonths d k).toDays < t.toDays)

/-- `t` is on or after `d` and at most `k` months after it. -/
def dentroDe (k : Nat) (d t : Date) : Bool := decide (d.toDays ≤ t.toDays) && !maisDe k d t

/-- "declaração expressa, por escrito, de dois terços dos trabalhadores abrangidos". -/
def doisTercos (declaram abrangidos : Nat) : Bool := decide (2 * abrangidos ≤ 3 * declaram)

/-- What a breach leads to. `crime`: prison up to so many years, alternative fine up to so many days. -/
inductive Sancao
  | nenhuma
  | coima (g : Grav)
  | crime (prisaoAnos : Nat) (multaDias : Option Nat)
  deriving DecidableEq

/-! ## Art. 263 — Christmas allowance -/

def diasAno (y : Nat) : Nat := if isLeap y then 366 else 365

/-- A worker's civil year: admission and end of the contract if they fall in it, and days of
suspension of the contract by a fact concerning the worker. -/
structure AnoCivil where
  ano : Nat
  admissao : Option Date
  cessacao : Option Date
  diasSuspensos : Nat

def AnoCivil.diasServico (a : AnoCivil) : Nat :=
  ((a.cessacao.getD ⟨a.ano, 12, 31⟩).toDays + 1) - (a.admissao.getD ⟨a.ano, 1, 1⟩).toDays - a.diasSuspensos

/-- Source: Lei 7/2009 [anexo] art. 263 n.º 2 (vigor 2013-01-29). The three cases of a proportional allowance: year of admission, year of the end of the contract, suspension due to the worker. -/
def AnoCivil.proporcional (a : AnoCivil) : Bool :=
  a.admissao.isSome || a.cessacao.isSome || decide (0 < a.diasSuspensos)

/-- Source: Lei 7/2009 [anexo] art. 263 n.ºs 1, 2 (vigor 2013-01-29). One month of pay `r`, or the part for the days served; in units of 1/`diasAno` cent. -/
def subsidioNatal (a : AnoCivil) (r : Nat) : Nat :=
  if a.proporcional then r * a.diasServico else r * diasAno a.ano

/-- Source: Lei 7/2009 [anexo] art. 263 n.ºs 1, 3 (vigor 2013-01-29). Due by 15 December and in full; otherwise a very serious contra-ordenação. -/
def sancao263 (a : AnoCivil) (r pagoAte15Dez : Nat) : Option Grav :=
  if subsidioNatal a r ≤ pagoAte15Dez * diasAno a.ano then none else some .mg

/-- Source: Lei 7/2009 [anexo] art. 263 n.º 1 (vigor 2013-01-29). Last day for payment: 15 December of the year. -/
def prazoNatal (ano : Nat) : Date := ⟨ano, 12, 15⟩

theorem div_succ_passo (z k : Nat) : (z + 1) / k = z / k + if (z + 1) % k = 0 then 1 else 0 := by
  rw [Nat.succ_div]; simp [Nat.dvd_iff_mod_eq_zero]

theorem diasAno_soma (z : Nat) : diasAno (z + 1) + z / 4 + (z + 1) / 100 + z / 400 =
    365 + (z + 1) / 4 + z / 100 + (z + 1) / 400 := by
  have h1 : (z + 1) % 400 = 0 → (z + 1) % 100 = 0 := by omega
  have h2 : (z + 1) % 100 = 0 → (z + 1) % 4 = 0 := by omega
  rw [div_succ_passo z 4, div_succ_passo z 100, div_succ_passo z 400]
  unfold diasAno isLeap
  generalize z / 4 = a, z / 100 = b, z / 400 = c
  by_cases h4 : (z + 1) % 4 = 0 <;> by_cases h100 : (z + 1) % 100 = 0 <;>
    by_cases h400 : (z + 1) % 400 = 0 <;> simp_all <;> omega

theorem dias_do_ano (y : Nat) (h : 1 ≤ y) :
    (⟨y, 12, 31⟩ : Date).toDays + 1 = (⟨y, 1, 1⟩ : Date).toDays + diasAno y := by
  obtain ⟨z, rfl⟩ : ∃ z, y = z + 1 := ⟨y - 1, by omega⟩
  have e := diasAno_soma z
  have a : (⟨z + 1, 12, 31⟩ : Date).toDays =
      365 * (z + 1) + (z + 1) / 4 - (z + 1) / 100 + (z + 1) / 400 + 305 := by simp [toDays]
  have b : (⟨z + 1, 1, 1⟩ : Date).toDays = 365 * z + z / 4 - z / 100 + z / 400 + 306 := by simp [toDays]
  have l1 : z / 100 ≤ z / 4 := Nat.div_le_div_left (by decide) (by decide)
  have l2 : (z + 1) / 100 ≤ (z + 1) / 4 := Nat.div_le_div_left (by decide) (by decide)
  rw [a, b]
  generalize diasAno (z + 1) = D, (z + 1) / 4 = p, (z + 1) / 100 = q, (z + 1) / 400 = r,
    z / 4 = p', z / 100 = q', z / 400 = r' at *
  omega

/-- The proportional formula has no jump: a year served from 1 January to 31 December gives exactly
the full month, even when it is the year of admission and of the end of the contract. -/
theorem natal_ano_inteiro (y r : Nat) (h : 1 ≤ y) :
    subsidioNatal ⟨y, some ⟨y, 1, 1⟩, some ⟨y, 12, 31⟩, 0⟩ r = r * diasAno y := by
  have := dias_do_ano y h
  simp only [subsidioNatal, AnoCivil.proporcional, AnoCivil.diasServico, Option.isSome, Option.getD]
  simp only [Bool.true_or, ↓reduceIte]
  congr 1; omega

/-! ## Art. 269 — holidays -/

/-- Source: Lei 7/2009 [anexo] art. 269 n.º 1 (vigor 2023-05-01). The pay of a holiday is due, and the employer may not offset it with overtime: hours asked in exchange (`compensadas`) are a breach. -/
def feriadoRespeitado (retribuicaoPaga : Bool) (compensadas : Nat) : Bool :=
  retribuicaoPaga && compensadas == 0

inductive Contrapartida
  /-- time off, in half-minutes -/
  | descanso (meiosMinutos : Nat)
  /-- extra pay: milli-percent × minutes of the hourly pay -/
  | acrescimo (pct_min : Nat)
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 269 n.º 2 (vigor 2023-05-01). Normal work on a holiday (`min` minutes) in a firm not obliged to close: time off of half the hours or 50 % more pay, at the employer's choice. -/
def trabalhoNormalFeriado (obrigadaASuspender empregadorEscolheDescanso : Bool) (min : Nat) :
    Option Contrapartida :=
  if obrigadaASuspender then none
  else if empregadorEscolheDescanso then some (.descanso min) else some (.acrescimo (50000 * min))

/-- What the worker received covers what is due: time off in half-minutes, extra pay in milli-percent × minutes. -/
def Contrapartida.satisfeita (meiosMinutosGozados acrescimoPago : Nat) : Contrapartida → Bool
  | .descanso d => decide (d ≤ meiosMinutosGozados)
  | .acrescimo a => decide (a ≤ acrescimoPago)

/-- Source: Lei 7/2009 [anexo] art. 269 n.º 3 (vigor 2023-05-01). Breach of n.º 1 (`respeitado` = `feriadoRespeitado`), or of n.º 2 when something is due (`devida` = `trabalhoNormalFeriado`) and was not given: serious contra-ordenação. -/
def sancao269 (respeitado : Bool) (devida : Option Contrapartida) (meiosMinutosGozados acrescimoPago : Nat) :
    Option Grav :=
  if respeitado && devida.all (·.satisfeita meiosMinutosGozados acrescimoPago) then none else some .grave

/-- A holiday worked within the normal schedule earns the same supplement per minute as overtime on a
holiday during the first 100 hours of overtime of the year, and half of it afterwards. -/
theorem feriado_normal_e_suplementar (c m : Nat) :
    trabalhoNormalFeriado false false m =
      some (.acrescimo (if c < Law.Trabalho.Tempo.annualThr then Law.Trabalho.Tempo.rateR c * m
        else Law.Trabalho.Tempo.rateR c / 2 * m)) := by
  unfold trabalhoNormalFeriado Law.Trabalho.Tempo.rateR
  by_cases h : c < Law.Trabalho.Tempo.annualThr <;> simp [h]

/-! ## Art. 278 — time of payment -/

inductive PeriodoRetribuicao | semana | quinzena | mes | outro (dias : Nat)
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 278 n.º 1 (vigor 2023-05-01). Pay falls due for fixed and equal periods: the week, the fortnight or the calendar month, unless agreement or usage sets another one. -/
def periodoAdmitido (p : PeriodoRetribuicao) (estipulacaoOuUso : Bool) : Bool :=
  match p with
  | .outro _ => estipulacaoOuUso
  | _ => true

/-- Source: Lei 7/2009 [anexo] art. 278 n.º 3 (vigor 2023-05-01). Variable pay computed over more than 15 days: the worker may demand fortnightly instalments. -/
def podeExigirQuinzenas (variavel : Bool) (diasCalculo : Nat) : Bool := variavel && decide (15 < diasCalculo)

/-- Last day ≤ `x` on which `p` holds, looking back at most `f` days. -/
def ultimo (p : Nat → Bool) : Nat → Nat → Nat
  | 0, x => x
  | f + 1, x => if p x then x else ultimo p f (x - 1)

/-- Source: Lei 7/2009 [anexo] art. 278 n.ºs 2, 4 (vigor 2023-05-01). Last day to pay: the due date if it is a working day, else the working day before it. -/
def ultimoDiaPagamento (C : Cal) (vencimento : Nat) : Nat := ultimo C.biz W vencimento

/-- Source: Lei 7/2009 [anexo] art. 278 n.ºs 2, 4 (vigor 2023-05-01). The money is available by the due date, on a working day, during the working hours or right after them. -/
def pagamentoRegular (C : Cal) (vencimento disponivel : Nat) (noHorarioOuLogoApos : Bool) : Bool :=
  decide (disponivel ≤ vencimento) && C.biz disponivel && noHorarioOuLogoApos

/-- Source: Lei 7/2009 [anexo] art. 278 n.º 5 (vigor 2023-05-01). The employer is in default when the worker cannot dispose of the money on the due date for a reason not attributable to the worker. -/
def emMora (vencimento disponivel : Nat) (imputavelAoTrabalhador : Bool) : Bool :=
  decide (vencimento < disponivel) && !imputavelAoTrabalhador

/-- Source: Lei 7/2009 [anexo] art. 278 n.º 6 (vigor 2023-05-01). Breach of n.º 2, 3 or 4 is serious; the other paragraphs carry no coima. -/
def sancao278 (numero : Nat) : Option Grav := if 2 ≤ numero ∧ numero ≤ 4 then some .grave else none

theorem ultimo_le (p : Nat → Bool) (f x : Nat) : ultimo p f x ≤ x := by
  induction f generalizing x with
  | zero => exact Nat.le_refl _
  | succ f ih =>
    simp only [ultimo]; split
    · exact Nat.le_refl _
    · exact Nat.le_trans (ih _) (Nat.sub_le _ _)

theorem ultimo_maior (p : Nat → Bool) (f x z : Nat) (hz : z ≤ x) (hp : p z = true) :
    z ≤ ultimo p f x := by
  induction f generalizing x with
  | zero => exact hz
  | succ f ih =>
    simp only [ultimo]; split
    · exact hz
    · rename_i hx
      have : z ≠ x := by intro h; subst h; exact hx hp
      exact ih _ (by omega)

/-- `ultimoDiaPagamento` is the latest day allowed: every regular payment is made on or before it. -/
theorem pagamento_ate_ultimo_dia (C : Cal) (v d : Nat) (b : Bool)
    (h : pagamentoRegular C v d b = true) : d ≤ ultimoDiaPagamento C v := by
  simp only [pagamentoRegular, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ultimo_maior _ _ _ _ h.1.1 h.1.2

/-- N.º 4 accepts availability "na data do vencimento", but n.º 2 wants a working day: pay due on a
Saturday, Sunday or holiday must be paid strictly before. -/
theorem dia_de_vencimento_nao_util (C : Cal) (v d : Nat) (b : Bool) (hv : C.biz v = false)
    (h : pagamentoRegular C v d b = true) : d < v := by
  simp only [pagamentoRegular, Bool.and_eq_true, decide_eq_true_eq] at h
  apply Nat.lt_of_le_of_ne h.1.1
  intro e; subst e; simp [hv] at h

/-! ## Arts. 289, 293 — cedência ocasional -/

structure Cedencia where
  contratoSemTermo : Bool
  /-- companies in a relation of reciprocal holdings, control or group -/
  sociedadesColigadas : Bool
  estruturasComuns : Bool
  trabalhadorConcorda : Bool
  /-- initial period, in months -/
  meses : Nat
  renovacoes : Nat
  /-- an IRCT regulates condition a), b) or d): whether its own condition is met -/
  irctA : Option Bool := none
  irctB : Option Bool := none
  irctD : Option Bool := none

/-- Source: Lei 7/2009 [anexo] art. 289 n.º 1 d) (vigor 1900-01-01). At most one year, renewable for equal periods up to five years in all. -/
def duracaoLegal (meses renovacoes : Nat) : Bool :=
  decide (0 < meses ∧ meses ≤ 12 ∧ meses * (renovacoes + 1) ≤ 60)

/-- Source: Lei 7/2009 [anexo] art. 289 n.ºs 1, 2 (vigor 1900-01-01). The four cumulative conditions; a collective agreement may regulate all of them except the worker's consent. -/
def Cedencia.licita (c : Cedencia) : Bool :=
  c.irctA.getD c.contratoSemTermo &&
  c.irctB.getD (c.sociedadesColigadas || c.estruturasComuns) &&
  c.trabalhadorConcorda &&
  c.irctD.getD (duracaoLegal c.meses c.renovacoes)

/-- Source: Lei 7/2009 [anexo] art. 289 n.º 3 (vigor 1900-01-01). An assignment outside these conditions is a serious contra-ordenação. -/
def sancao289 (c : Cedencia) : Option Grav := if c.licita then none else some .grave

/-- With equal periods the five years are reached only if the period divides 60 months: a 7-month
assignment has to stop at 56 months, a 12-month one can reach 60. -/
theorem cinco_anos_so_com_divisor (m : Nat) (h0 : 0 < m) (h12 : m ≤ 12) :
    (∃ k, duracaoLegal m k = true ∧ m * (k + 1) = 60) ↔ m ∣ 60 := by
  constructor
  · rintro ⟨k, _, h⟩; exact ⟨k + 1, h.symm⟩
  · rintro ⟨q, hq⟩
    cases q with
    | zero => omega
    | succ k => exact ⟨k, by simp [duracaoLegal]; omega, hq.symm⟩

inductive Obrigacao | segurancaESaude | outra
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 293 n.º 1 (vigor 1900-01-01). Number of workers of the user firm for rules that depend on it: assigned workers count only for the organisation of health and safety services. -/
def trabalhadoresDoCessionario (o : Obrigacao) (proprios cedidos : Nat) : Nat :=
  match o with
  | .segurancaESaude => proprios + cedidos
  | .outra => proprios

/-- Source: Lei 7/2009 [anexo] art. 293 n.ºs 2, 3 (vigor 1900-01-01). The user firm tells the works council within five working days of the start of the use; failing that, a minor contra-ordenação. Without a works council (`haComissao = false`) there is nobody to tell. -/
def sancao293 (C : Cal) (haComissao : Bool) (inicio : Nat) (comunicacao : Option Nat) : Option Grav :=
  if !haComissao then none else match comunicacao with
  | some d => if d ≤ addC C.biz inicio 5 then none else some .leve
  | none => some .leve

/-! ## Art. 296 — suspension by a fact concerning the worker -/

/-- Source: Lei 7/2009 [anexo] art. 296 n.ºs 1, 3 (vigor 1900-01-01). Day on which the contract is suspended by an impediment not attributable to the worker: when it has lasted more than a month, or earlier, on the day `previsivel` when it becomes foreseeable that it will. `inicio`, `fim`: first and last day of the impediment. -/
def inicioSuspensao (inicio : Date) (fim previsivel : Option Nat) : Option Nat :=
  let mes := (addMonths inicio 1).toDays
  let passaUmMes := match fim with | some f => decide (mes < f) | none => true
  let previu := match previsivel with
    | some p => decide (p ≤ mes) && (match fim with | some f => decide (p ≤ f) | none => true)
    | none => false
  if previu then some (max inicio.toDays (previsivel.getD 0))
  else if passaUmMes then some (mes + 1) else none

/-- Source: Lei 7/2009 [anexo] art. 296 n.º 2 (vigor 1900-01-01). Victim of domestic violence entitled to a transfer under art. 195.º n.º 1: may suspend at once if there is no other establishment, or while the employer postpones the transfer (195.º n.º 2). -/
def vitimaPodeSuspender (condicoes195n1 existeOutroEstabelecimento transferenciaAdiada
    transferenciaFeita : Bool) : Bool :=
  condicoes195n1 && (!existeOutroEstabelecimento || (transferenciaAdiada && !transferenciaFeita))

/-- Source: Lei 7/2009 [anexo] art. 296 n.º 4 (vigor 1900-01-01). A suspended contract lapses on the day it is certain that the impediment is definitive. -/
def caducidadeNaSuspensao (suspensao certezaDefinitivo : Option Nat) : Option Nat :=
  match suspensao, certezaDefinitivo with
  | some s, some d => if s ≤ d then some d else none
  | _, _ => none

/-- Source: Lei 7/2009 [anexo] art. 296 n.ºs 1, 5 (vigor 1900-01-01). An impediment attributable to the worker suspends the contract only in the cases laid down by law. -/
def impedimentoSuspende (imputavel previstoNaLei : Bool) (inicio : Date) (fim previsivel : Option Nat) : Bool :=
  if imputavel then previstoNaLei else (inicioSuspensao inicio fim previsivel).isSome

/-- An impediment that lasts more than a month always suspends the contract, at the latest on the day
after the month; the forecast of n.º 3 can only bring that day forward. -/
theorem suspensao_no_maximo_apos_um_mes (i : Date) (f : Nat) (p : Option Nat)
    (h : (addMonths i 1).toDays < f) (hi : i.toDays ≤ (addMonths i 1).toDays) :
    ∃ d, inicioSuspensao i (some f) p = some d ∧ d ≤ (addMonths i 1).toDays + 1 := by
  cases p with
  | none => exact ⟨_, by simp [inicioSuspensao, h], Nat.le_refl _⟩
  | some q =>
    by_cases hq : q ≤ (addMonths i 1).toDays
    · have : q ≤ f := by omega
      exact ⟨max i.toDays q, by simp [inicioSuspensao, hq, this], by omega⟩
    · exact ⟨_, by simp [inicioSuspensao, h, hq], Nat.le_refl _⟩

/-! ## Arts. 302, 304 — training and worker's duties in a business crisis -/

/-- Source: Lei 7/2009 [anexo] art. 302 n.ºs 1 to 3 (vigor 1900-01-01). The training plan is drawn up by the employer and aims at the viability of the firm and the jobs, or at better employability; it follows consultation of the workers and an opinion of their representatives, for which the employer gives at least five days. -/
def planoFormacaoValido (viabilidadeEPostos empregabilidade planoDoEmpregador consultaTrabalhadores
    pedidoParecer : Bool)
    (prazoDias : Nat) : Bool :=
  (viabilidadeEPostos || empregabilidade) && planoDoEmpregador && consultaTrabalhadores && pedidoParecer && decide (5 ≤ prazoDias)

/-- Source: Lei 7/2009 [anexo] art. 302 n.º 4 (vigor 1900-01-01). Only a breach of n.ºs 2 and 3 (plan, consultation, opinion, time given) is a contra-ordenação, a minor one. -/
def sancao302 (planoDoEmpregador consultaTrabalhadores pedidoParecer : Bool) (prazoDias : Nat) : Option Grav :=
  if planoDoEmpregador && consultaTrabalhadores && pedidoParecer && decide (5 ≤ prazoDias) then none else some .leve

/-- Source: Lei 7/2009 [anexo] art. 304 n.º 1 a) (vigor 1900-01-01). Contributions on the pay earned and on the compensation, at the rate `taxa` (not in this article). -/
def contribuicao304 (retribuicao compensacao taxa : Nat) : Nat := (retribuicao + compensacao) * taxa

/-- Source: Lei 7/2009 [anexo] art. 304 n.º 1 b) (vigor 1900-01-01). Paid work outside the firm is reported to the employer within five days of its start. -/
def comunicouActividade (C : Cal) (inicio : Nat) (comunicacao : Option Nat) : Bool :=
  match comunicacao with
  | some d => decide (d ≤ ccEnd C inicio 5)
  | none => false

structure Incumprimento304 where
  /-- did paid work outside without reporting it in time -/
  naoComunicou : Bool
  /-- did not attend the training of the plan of art. 302.º -/
  faltouFormacao : Bool
  justificado : Bool

structure Consequencia304 where
  perdeCompensacao : Bool
  /-- cents to give back -/
  restitui : Nat
  infraccaoGrave : Bool
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 304 n.º 1 c) and n.º 2 (vigor 1900-01-01). An unjustified breach of b) or c) loses the compensation and is a serious disciplinary offence; only for b) is the compensation already received (`recebido`) given back. -/
def consequencia304 (i : Incumprimento304) (recebido : Nat) : Consequencia304 :=
  let falta := (i.naoComunicou || i.faltouFormacao) && !i.justificado
  ⟨falta, if i.naoComunicou && !i.justificado then recebido else 0, falta⟩

/-! ## Art. 309 — pay during closure or reduced activity (no business crisis) -/

inductive Causa309
  | fortuitoOuForcaMaior
  /-- attributable to the employer or in the employer's interest -/
  | empregador
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 309 n.º 1 (vigor 1900-01-01). Closure or reduced activity outside a business crisis (for which see art. 305.º). Pay kept: 75 % for fortuitous events or force majeure, all of it when due to the employer. Milli-percent. -/
def taxa309 : Causa309 → Nat
  | .fortuitoOuForcaMaior => 75000
  | .empregador => 100000

/-- Source: Lei 7/2009 [anexo] art. 309 n.ºs 1, 2 (vigor 1900-01-01). Pay due for a period of pay `r`, less what the worker earns from other work taken up because of the closure. In 10⁻⁵ cent. -/
def retribuicao309 (c : Causa309) (r outra : Nat) : Nat := taxa309 c * r - 100000 * outra

/-- Source: Lei 7/2009 [anexo] art. 309 n.º 3 (vigor 1900-01-01). Paying less than n.º 1 (after the deduction) is a serious contra-ordenação. -/
def sancao309 (c : Causa309) (r outra pago : Nat) : Option Grav :=
  if retribuicao309 c r outra ≤ 100000 * pago then none else some .grave

/-- The worker's total income is the larger of the two amounts: other work brings no gain until it
pays more than the 75 % or 100 % due. -/
theorem rendimento_309 (c : Causa309) (r outra : Nat) :
    retribuicao309 c r outra + 100000 * outra = max (taxa309 c * r) (100000 * outra) := by
  unfold retribuicao309; omega

/-- In a business crisis the full-time worker is guaranteed the larger of 2/3 of the pay and the
minimum wage `rmmg` (art. 305.º n.º 1 a)). Art. 309.º sets no such floor for force majeure, and its
75 % is less than that guarantee exactly for pay below 4/3 of the minimum wage. -/
theorem crise_protege_mais (r rmmg : Nat) :
    3 * retribuicao309 .fortuitoOuForcaMaior r 0 < 100000 * max (2 * r) (3 * rmmg) ↔ 3 * r < 4 * rmmg := by
  simp only [retribuicao309, taxa309]; omega

/-! ## Arts. 311, 312 — closure attributable to the employer -/

structure Encerramento where
  decisaoDoEmpregador : Bool
  actividadeCessa : Bool
  interdicaoDeAcesso : Bool
  recusaDeTrabalho : Bool
  podeParalisar : Bool
  /-- procedure started for collective dismissal, extinction of the post, or crisis reduction/suspension -/
  procedimentoIniciado : Bool
  paraFerias : Bool

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 2 (vigor 1900-01-01). Closure attributable to the employer: by its decision the activity stops, or access is barred or work refused so that the firm is or may be paralysed. -/
def Encerramento.imputavel (e : Encerramento) : Bool :=
  e.decisaoDoEmpregador &&
    (e.actividadeCessa || ((e.interdicaoDeAcesso || e.recusaDeTrabalho) && e.podeParalisar))

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 1 (vigor 1900-01-01). The regime applies when none of the listed procedures was started and the closure is not for holidays. -/
def Encerramento.regime311 (e : Encerramento) : Bool :=
  e.imputavel && !e.procedimentoIniciado && !e.paraFerias

inductive Destinatario | comissaoDeTrabalhadores | comissoesSindicais
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 3 (vigor 1900-01-01). Besides the workers, the employer informs the works council or, if there is none, the inter-union or union committees. -/
def destinatario311 (haComissaoTrabalhadores haComissoesSindicais : Bool) : Option Destinatario :=
  if haComissaoTrabalhadores then some .comissaoDeTrabalhadores
  else if haComissoesSindicais then some .comissoesSindicais else none

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 3 (vigor 1900-01-01). Notice with the grounds, expected length and consequences, at least 15 days before the closure or, if that is not feasible, as soon as possible. -/
def informacao311 (conteudoCompleto todosOsDestinatarios quinzeDiasInviavel logoQuePossivel : Bool)
    (informacao encerramento : Nat) : Bool :=
  conteudoCompleto && todosOsDestinatarios &&
    (decide (informacao + 15 ≤ encerramento) || (quinzeDiasInviavel && logoQuePossivel))

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 4 (vigor 1900-01-01). The works council may give its opinion within 10 days, counted here from the information it receives. -/
def prazoParecer311 (C : Cal) (informacao : Nat) : Nat := ccEnd C informacao 10

/-- Amounts the security has to cover, in cents. -/
structure Garantido where
  emMora : Nat
  retribuicaoDiaria : Nat
  diasEncerramento : Nat
  despedimentoColectivo : Nat
  /-- compensation for other dismissals -/
  outrosDespedimentos : Nat

/-- Source: Lei 7/2009 [anexo] art. 312 n.ºs 1, 2 (vigor 1900-01-01). Security for pay in arrears, pay for the closure and dismissal compensation; two thirds of the workers may waive, in writing, the part for collective dismissal. -/
def caucao (g : Garantido) (declaram abrangidos : Nat) : Nat :=
  g.emMora + g.retribuicaoDiaria * g.diasEncerramento + g.outrosDespedimentos +
    (if doisTercos declaram abrangidos then 0 else g.despedimentoColectivo)

/-- Source: Lei 7/2009 [anexo] art. 312 n.º 4 (vigor 1900-01-01). Top-up when pay, the length of the closure or the establishments covered increase: what the new situation requires beyond the security already given. -/
def reforco (prestada : Nat) (novo : Garantido) (declaram abrangidos : Nat) : Nat :=
  caucao novo declaram abrangidos - prestada

inductive Prestacao312
  | emMora
  | outra (vencimento : Nat)

/-- Source: Lei 7/2009 [anexo] art. 312 n.º 3 (vigor 1900-01-01). The security is used once 15 days have passed since the payment was missed or, for pay already in arrears, since the security was given. -/
def caucaoUtilizavel (p : Prestacao312) (constituicao hoje : Nat) : Bool :=
  match p with
  | .emMora => decide (constituicao + 15 < hoje)
  | .outra v => decide (v + 15 < hoje)

/-- Even a unanimous declaration leaves the compensation for other dismissals (extinction of the post,
for instance) secured: n.º 1 speaks of "compensações por despedimento", the waiver of n.º 2 only of
"despedimento colectivo". -/
theorem renuncia_so_colectivo (g : Garantido) (n : Nat) :
    caucao g n n = g.emMora + g.retribuicaoDiaria * g.diasEncerramento + g.outrosDespedimentos := by
  have : doisTercos n n = true := by simp [doisTercos]; omega
  simp [caucao, this]

/-! ## Arts. 313, 316, 324 — forbidden acts and crimes -/

/-- Acts listed in art. 313 n.º 1, with the facts that make them forbidden. -/
inductive Acto
  /-- a) profits, dividends, shareholder loans and interest, redemption of quotas -/
  | distribuirLucrosOuSuprimentos
  /-- b) percentage of their pay received by the corporate officers and by the workers -/
  | remunerarCorposSociais (pctCorpos pctTrabalhadores : Nat)
  /-- c) buying from or selling to corporate officers the firm's own shares or quotas -/
  | transaccionarParticipacoesProprias
  /-- d) payment to a creditor -/
  | pagarCredor (comPreferenciaSobreTrabalhadores permiteActividade : Bool)
  /-- e) payment to a worker of pay `retribuicao`, out of `disponivel`, total pay `total` -/
  | pagarTrabalhador (pago retribuicao disponivel total : Nat)
  /-- f) -/
  | liberalidade
  /-- g) giving up rights with economic value -/
  | renunciarDireitos
  /-- h) loan contract: the firm is the borrower (mutuária) or the lender (mutuante) -/
  | mutuo (empresaMutuante : Bool)
  /-- i) taking cash out -/
  | levantamento (alheioAActividade : Bool)

/-- The payment equals the pro rata share, to the cent. -/
def rateado (pago retribuicao disponivel total : Nat) : Bool :=
  decide (pago * total < disponivel * retribuicao + total ∧ disponivel * retribuicao < pago * total + total)

/-- Source: Lei 7/2009 [anexo] art. 313 n.º 1 a) to i) (vigor 2023-05-01). Whether an act is among those the employer may not do during the closure. -/
def Acto.listado : Acto → Bool
  | .distribuirLucrosOuSuprimentos => true
  | .remunerarCorposSociais c t => decide (t < c)
  | .transaccionarParticipacoesProprias => true
  | .pagarCredor pref act => !pref && !act
  | .pagarTrabalhador p r d t => !rateado p r d t
  | .liberalidade => true
  | .renunciarDireitos => true
  | .mutuo mutuante => mutuante
  | .levantamento alheio => alheio

/-- Source: Lei 7/2009 [anexo] art. 313 n.º 2 (vigor 2023-05-01). Only the prohibitions of d) to g) can be lifted by the workers. -/
def Acto.dispensavel : Acto → Bool
  | .pagarCredor .. | .pagarTrabalhador .. | .liberalidade | .renunciarDireitos => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 313 n.ºs 1, 2 (vigor 2023-05-01). Forbidden: listed, and not lifted by a written declaration of two thirds of the workers covered. -/
def proibido (a : Acto) (declaram abrangidos : Nat) : Bool :=
  a.listado && !(a.dispensavel && doisTercos declaram abrangidos)

/-- Source: Lei 7/2009 [anexo] art. 313 n.º 3, art. 316 n.º 2 (vigor 2023-05-01, 1900-01-01). A forbidden act: serious contra-ordenação by negligence; with intent, prison up to three years (unless a heavier penalty applies). `encerramento`: the closure is one of art. 311.º n.º 1 (or of art. 315.º). -/
def sancao313 (encerramento : Bool) (a : Acto) (declaram abrangidos : Nat) : Culpa → Sancao
  | .neg => if encerramento && proibido a declaram abrangidos then .coima .grave else .nenhuma
  | .dolo => if encerramento && proibido a declaram abrangidos then .crime 3 none else .nenhuma

/-- While the workers are paid nothing, no corporate officer may be paid anything, and the workers
cannot waive it. -/
theorem sem_salarios_sem_gerencia (pct n m : Nat) (h : 0 < pct) :
    proibido (.remunerarCorposSociais pct 0) n m = true := by
  simp [proibido, Acto.listado, Acto.dispensavel, h]

/-- Duties broken in a closure of art. 311 or 315. -/
structure Faltas where
  /-- no proper information under 311 n.º 3 -/
  informacao : Bool
  /-- no security under 312 n.º 1 -/
  caucao : Bool
  /-- no top-up under 312 n.º 4 after a pay rise or a longer closure -/
  reforco : Bool
  deriving DecidableEq

def Faltas.alguma (f : Faltas) : Bool := f.informacao || f.caucao || f.reforco

/-- Readings of "sem ter dado cumprimento ao disposto nos artigos 311.º e 312.º" (316 n.º 1). -/
inductive Leitura316
  /-- any duty of either article, whenever it arises -/
  | qualquerDever
  /-- any duty of either article that already exists when the employer closes -/
  | aoEncerrar
  /-- both articles have to be broken -/
  | ambosOsArtigos
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 316 n.º 1 (vigor 1900-01-01). The employer who closes, temporarily or for good, in a case of art. 311.º or 315.º (`caso`) without complying with arts. 311.º and 312.º. -/
def crime316 (l : Leitura316) (caso : Bool) (f : Faltas) : Bool :=
  caso && match l with
    | .qualquerDever => f.alguma
    | .aoEncerrar => f.informacao || f.caucao
    | .ambosOsArtigos => f.informacao && (f.caucao || f.reforco)

/-- Source: Lei 7/2009 [anexo] art. 311 n.º 5, art. 312 n.º 6, art. 316 n.º 1 (vigor 1900-01-01). Breach of 311 n.º 3 or 312 n.ºs 1, 4: very serious contra-ordenação if "não dolosa"; with intent, prison up to two years or fine up to 240 days. For a closure of art. 311.º or 315.º. -/
def sancaoEncerramento (l : Leitura316) (f : Faltas) : Culpa → Sancao
  | .neg => if f.alguma then .coima .mg else .nenhuma
  | .dolo => if crime316 l true f then .crime 2 (some 240) else .nenhuma

/-- FINDING. If art. 316 n.º 1 covers only the duties that exist at the closure, the one breach that
is fined when negligent and free when intentional is the failure to top up the security. -/
theorem sem_sancao_reforco_doloso (f : Faltas) :
    (sancaoEncerramento .aoEncerrar f .neg = .coima .mg ∧ sancaoEncerramento .aoEncerrar f .dolo = .nenhuma)
      ↔ f = ⟨false, false, true⟩ := by
  obtain ⟨a, b, c⟩ := f; cases a <;> cases b <;> cases c <;> decide

/-- Read as requiring a breach of both articles, 316 n.º 1 would leave without sanction every
intentional breach of only one of them. -/
theorem sem_sancao_leitura_ambos (f : Faltas) :
    (sancaoEncerramento .ambosOsArtigos f .neg = .coima .mg ∧
      sancaoEncerramento .ambosOsArtigos f .dolo = .nenhuma)
      ↔ f.informacao ≠ (f.caucao || f.reforco) := by
  obtain ⟨a, b, c⟩ := f; cases a <;> cases b <;> cases c <;> decide

/-- With the widest reading intent is punished exactly when negligence is. -/
theorem leitura_larga_sem_lacuna (f : Faltas) :
    sancaoEncerramento .qualquerDever f .dolo = .nenhuma ↔
      sancaoEncerramento .qualquerDever f .neg = .nenhuma := by
  obtain ⟨a, b, c⟩ := f; cases a <;> cases b <;> cases c <;> decide

/-- Source: Lei 7/2009 [anexo] art. 324 n.ºs 1, 3 (vigor 1900-01-01). An employer who is late with pay is under art. 313.º; breaking its prohibitions with intent is punished with prison up to three years (unless a heavier penalty applies); by negligence, with the serious contra-ordenação of art. 313.º n.º 3, which n.º 1 also makes applicable. -/
def sancao324 (faltaPagamentoPontual : Bool) (a : Acto) (declaram abrangidos : Nat) : Culpa → Sancao
  | .neg => if faltaPagamentoPontual && proibido a declaram abrangidos then .coima .grave else .nenhuma
  | .dolo => if faltaPagamentoPontual && proibido a declaram abrangidos then .crime 3 none else .nenhuma

/-- Source: Lei 7/2009 [anexo] art. 324 n.º 2 (vigor 1900-01-01). Disposal of the firm's assets while pay is late (from `inicioFalta` until `fimFalta`), or in the six months before, can be annulled under art. 314.º: always if free of charge, and if for consideration when it reduces the security of the workers' credits. -/
def anulavel324 (inicioFalta : Date) (fimFalta : Option Date) (acto : Date)
    (gratuito diminuiGarantia : Bool) : Bool :=
  decide (inicioFalta.toDays ≤ (addMonths acto 6).toDays) &&
    (match fimFalta with | some f => decide (acto.toDays ≤ f.toDays) | none => true) &&
    (gratuito || diminuiGarantia)

/-! ## Art. 317 — unpaid leave -/

structure PedidoLicenca where
  dias : Nat
  /-- course run by a school or training body, or programme approved and supervised by an authority -/
  cursoElegivel : Bool
  pedido : Nat
  inicio : Nat
  /-- date at which seniority and the last 24 months are measured -/
  referencia : Date
  admissao : Date
  /-- last adequate training, or leave for the same purpose, given to the worker -/
  ultimaFormacaoOuLicenca : Option Date
  dimensao : Law.Trabalho.Tempo.Size
  /-- substitution needed but not adequately possible (d) -/
  substituicaoAdequadaImpossivel : Bool
  /-- management, supervisory or qualified staff (e) -/
  quadroOuQualificado : Bool
  /-- cannot be replaced without serious harm to the firm (e) -/
  semSubstituicaoSemPrejuizoSerio : Bool

/-- Source: Lei 7/2009 [anexo] art. 317 n.º 2 (vigor 1900-01-01). Right to an unpaid leave of more than 60 days for an eligible course; other leaves depend on the employer (n.º 1). -/
def PedidoLicenca.temDireito (p : PedidoLicenca) : Bool := decide (60 < p.dias) && p.cursoElegivel

/-- Source: Lei 7/2009 [anexo] art. 317 n.º 3 a) to e) (vigor 1900-01-01). Grounds for refusal: training or leave in the last 24 months; less than three years of service; request made less than 90 days before; micro or small firm with no adequate substitute; key staff who cannot be replaced. -/
def PedidoLicenca.podeRecusar (p : PedidoLicenca) : Bool :=
  (match p.ultimaFormacaoOuLicenca with | some u => dentroDe 24 u p.referencia | none => false) ||
  decide (p.referencia.toDays < (addMonths p.admissao 36).toDays) ||
  decide (p.inicio < p.pedido + 90) ||
  ((p.dimensao == .micro || p.dimensao == .pequena) && p.substituicaoAdequadaImpossivel) ||
  (p.quadroOuQualificado && p.semSubstituicaoSemPrejuizoSerio)

/-- Source: Lei 7/2009 [anexo] art. 317 n.ºs 1, 2, 3, 5 (vigor 1900-01-01). Refusal of a leave the worker is entitled to, without one of the grounds: serious contra-ordenação. -/
def sancao317 (p : PedidoLicenca) (concedida : Bool) : Option Grav :=
  if p.temDireito && !p.podeRecusar && !concedida then some .grave else none

/-! ## Arts. 318, 320, 321 — pre-retirement -/

/-- Source: Lei 7/2009 [anexo] art. 318 (vigor 1900-01-01). Reduction or suspension of work agreed with a worker aged 55 or more, with a monthly payment by the employer. -/
def ePreReforma (idade : Nat) (acordo reducaoOuSuspensao prestacaoMensal : Bool) : Bool :=
  decide (55 ≤ idade) && acordo && reducaoOuSuspensao && prestacaoMensal

/-- Readings of the floor in 320 n.º 1 when work is only reduced. -/
inductive LeituraMinimo
  /-- the pay for the work done replaces the 25 % -/
  | substitui
  /-- both floors apply -/
  | cumula
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 320 n.º 1 (vigor 1900-01-01). Four times the minimum initial payment: 25 % of pay `r`, or the pay for the reduced work (`trabalho`) when work is only reduced. -/
def minimo320 (l : LeituraMinimo) (r : Nat) (trabalho : Option Nat) : Nat :=
  match trabalho, l with
  | none, _ => r
  | some w, .substitui => 4 * w
  | some w, .cumula => max r (4 * w)

/-- Source: Lei 7/2009 [anexo] art. 320 n.º 1 (vigor 1900-01-01). The initial payment `p` lies between the minimum and the pay at the date of the agreement. -/
def montanteInicialValido (l : LeituraMinimo) (r : Nat) (trabalho : Option Nat) (p : Nat) : Bool :=
  decide (minimo320 l r trabalho ≤ 4 * p ∧ p ≤ r)

/-- The readings differ exactly when the reduced work pays less than 25 % of the former pay. -/
theorem minimos_320_diferem (r w : Nat) :
    minimo320 .substitui r (some w) ≠ minimo320 .cumula r (some w) ↔ 4 * w < r := by
  simp only [minimo320]; omega

/-- Source: Lei 7/2009 [anexo] art. 320 n.º 2 (vigor 1900-01-01). Yearly update (milli-percent): as agreed; else the raise the worker would have had at work; else, with no raise (`aumento = 0`), the rate of inflation (which may be negative). -/
def actualizacao320 (estipulada : Option Rate) (aumento : Nat) (inflacao : Rate) : Rate :=
  match estipulada with
  | some e => e
  | none => if aumento = 0 then inflacao else aumento

/-- A raise below inflation gives the pre-retired worker less than no raise at all. -/
theorem aumento_pequeno_pior (a : Nat) (i : Rate) (ha : 0 < a) :
    actualizacao320 none a i < actualizacao320 none 0 i ↔ (a : Int) < i := by
  have : a ≠ 0 := by omega
  simp [actualizacao320, this]

/-- Source: Lei 7/2009 [anexo] art. 321 n.º 3 (vigor 1900-01-01). Non-payment through the employer's fault, or a default of more than 30 days whatever the fault: the worker may return to full work or terminate the contract. -/
def podeRegressarOuResolver (faltaCulposa : Bool) (diasMora : Nat) : Bool :=
  faltaCulposa || decide (30 < diasMora)

inductive Opcao321 | regressa | resolve
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 321 n.º 3 (vigor 1900-01-01). On termination, the indemnity of art. 322.º n.ºs 2 and 3: the payments up to the legal retirement age, at the amount of the date of termination. Return to work keeps seniority and gives no indemnity. -/
def indemnizacao321 (faltaCulposa : Bool) (diasMora : Nat) (o : Opcao321)
    (prestacao mesesAteIdadeLegal : Nat) : Option Nat :=
  if podeRegressarOuResolver faltaCulposa diasMora then
    some (match o with | .regressa => 0 | .resolve => prestacao * mesesAteIdadeLegal)
  else none

/-! ## Art. 330 — applying a disciplinary sanction -/

/-- Source: Lei 7/2009 [anexo] art. 330 n.º 2 (vigor 1900-01-01). Last day to apply the sanction: three months after the decision (moved on if it is a Sunday or holiday); after it the sanction lapses. -/
def prazoAplicacao (C : Cal) (decisao : Date) : Nat := roll (ccOpen C) (addMonths decisao 3).toDays

/-- Source: Lei 7/2009 [anexo] art. 330 n.ºs 1, 2 (vigor 1900-01-01). Valid application: proportional to the offence and the fault, no other sanction for the same offence, and within the three months. -/
def aplicacaoValida (C : Cal) (decisao : Date) (aplicacao : Nat) (proporcional : Bool)
    (outrasPelaMesmaInfraccao : Nat) : Bool :=
  proporcional && outrasPelaMesmaInfraccao == 0 &&
    decide (decisao.toDays ≤ aplicacao ∧ aplicacao ≤ prazoAplicacao C decisao)

/-- Source: Lei 7/2009 [anexo] art. 330 n.ºs 2, 3, 4 (vigor 1900-01-01). A sanction applied out of time, or a pecuniary sanction not handed over in full to the social-security budget, is a serious contra-ordenação. -/
def sancao330 (C : Cal) (decisao : Date) (aplicacao sancaoPecuniaria entregue : Nat) : Option Grav :=
  if aplicacao ≤ prazoAplicacao C decisao ∧ sancaoPecuniaria ≤ entregue then none else some .grave

/-! ## Art. 331 — abusive sanctions -/

/-- Source: Lei 7/2009 [anexo] art. 331 n.º 1 a) to e) (vigor 2019-10-01). Conduct of the worker for which a sanction is abusive. -/
inductive Motivo331
  /-- a) legitimate complaint about working conditions -/
  | reclamacao
  /-- b) refusal of an order not owed obedience -/
  | recusaDeOrdem
  /-- c) holding or standing for office in a workers' representative body -/
  | representacao
  /-- d) claiming to be a victim of harassment, or being a witness in such a case -/
  | assedio
  /-- e) exercising or invoking rights or guarantees -/
  | direitos
  deriving DecidableEq

structure Facto331 where
  motivo : Motivo331
  dia : Date
  /-- the fact is a complaint or other exercise of rights on equality, non-discrimination or harassment -/
  igualdadeOuAssedio : Bool

/-- Source: Lei 7/2009 [anexo] art. 331 n.º 2 (vigor 2019-10-01). Presumption: a dismissal or sanction said to punish an offence comes up to six months after the fact, or up to one year for equality, non-discrimination and harassment. -/
def presumeAbusiva (f : Facto331) (sancao : Date) : Bool :=
  dentroDe 6 f.dia sancao || (f.igualdadeOuAssedio && dentroDe 12 f.dia sancao)

/-- Source: Lei 7/2009 [anexo] art. 331 n.ºs 1, 2 (vigor 2019-10-01). Abusive: shown to be motivated by the fact, or presumed so and the presumption not rebutted. -/
def abusiva (motivadaPeloFacto ilidida : Bool) (f : Facto331) (sancao : Date) : Bool :=
  motivadaPeloFacto || (presumeAbusiva f sancao && !ilidida)

inductive SancaoDisciplinar
  /-- amount of the pecuniary sanction -/
  | pecuniaria (x : Nat)
  /-- pay lost by the suspension -/
  | suspensao (x : Nat)
  | outra

/-- Source: Lei 7/2009 [anexo] art. 331 n.ºs 3, 5, 6 a) (vigor 2019-10-01). Indemnity: the damage under the general rules, at least 10 times the pecuniary sanction or the pay lost, and 20 times for a workers' representative (case c). -/
def indemnizacao331 (m : Motivo331) (s : SancaoDisciplinar) (dano : Nat) : Nat :=
  let k := if m = .representacao then 20 else 10
  match s with
  | .pecuniaria x | .suspensao x => max dano (k * x)
  | .outra => dano

/-- Source: Lei 7/2009 [anexo] art. 331 n.ºs 4, 6 b) (vigor 2019-10-01). Abusive dismissal, instead of reinstatement: the indemnity of art. 392.º n.º 3 (`d` = 30 to 60 days per year or fraction, at least six months), and at least 12 months for a workers' representative. `s` = seniority in days; in 1/10950 cent. -/
def indemnizacaoDespedimento331 (m : Motivo331) (d base s : Nat) : Nat :=
  let i := Law.Trabalho.Compensacao.ind392 d base s
  if m = .representacao then max i (12 * base * Law.Trabalho.Compensacao.den) else i

/-- Source: Lei 7/2009 [anexo] art. 331 n.º 7 (vigor 2019-10-01). Applying an abusive sanction is a very serious contra-ordenação. -/
def sancao331 (eAbusiva : Bool) : Option Grav := if eAbusiva then some .mg else none

/-- For a workers' representative the court's range of 30 to 60 days per year has no effect up to six
years (or fractions) of service: even 60 days give the 12 months. From the seventh year they give more. -/
theorem representante_ate_seis_anos (base s : Nat) (hb : 0 < base) :
    indemnizacaoDespedimento331 .representacao 60 base s = 12 * base * Law.Trabalho.Compensacao.den
      ↔ Law.Trabalho.Compensacao.yearsCeil s ≤ 6 := by
  simp only [indemnizacaoDespedimento331, Law.Trabalho.Compensacao.ind392, ↓reduceIte,
    Law.Trabalho.Compensacao.den]
  generalize Law.Trabalho.Compensacao.yearsCeil s = y
  have e1 : 60 * base * (y * 365) = base * y * 21900 := by
    rw [show 60 * base * (y * 365) = base * y * (60 * 365) by
      simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]]
  have e2 : 12 * base * (30 * 365) = base * 6 * 21900 := by omega
  have e3 : 6 * base * (30 * 365) = base * 3 * 21900 := by omega
  rw [e1, e2, e3]
  constructor
  · intro h
    apply Nat.le_of_not_lt; intro hy
    have := Nat.mul_le_mul_left base (show 7 ≤ y from hy)
    omega
  · intro h
    have := Nat.mul_le_mul_left base h
    omega

/-! ## Arts. 334, 337 — credits -/

/-- Source: Lei 7/2009 [anexo] art. 334 (vigor 1900-01-01). A company in a relation of reciprocal holdings, control or group with the employer is jointly liable for employment credits due for more than three months. -/
def respondeSolidariamente (creditoLaboral relacaoDeGrupo : Bool) (vencimento hoje : Date) : Bool :=
  creditoLaboral && relacaoDeGrupo && maisDe 3 vencimento hoje

/-- Source: Lei 7/2009 [anexo] art. 337 n.º 1 (vigor 2023-05-01). Last day to claim an employment credit: one year counted from the day after the contract ended. -/
def ultimoDiaCredito (cessacao : Date) : Date := addMonths cessacao 12

/-- Source: Lei 7/2009 [anexo] art. 337 n.º 1 (vigor 2023-05-01). Credits of either party lapse after that day; nothing runs while the contract lasts (`none`). -/
def prescrito (cessacao : Option Date) (hoje : Date) : Bool :=
  match cessacao with
  | some c => maisDe 12 c hoje
  | none => false

inductive TipoCredito | violacaoDeFerias | sancaoAbusiva | trabalhoSuplementar | outro
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 337 n.º 2 (vigor 2023-05-01). Compensation for denied holidays, indemnity for an abusive sanction and overtime pay, due for more than five years, can be proved only by a suitable document. -/
def soProvaDocumental (t : TipoCredito) (vencimento hoje : Date) : Bool :=
  decide (t ≠ .outro) && maisDe 60 vencimento hoje

inductive Titular | trabalhador | empregador
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 337 n.º 3 (vigor 2023-05-01). A worker's credit cannot be waived (remissão abdicativa), except in a court settlement; the rule does not cover the employer's credits. -/
def remissaoPossivel (t : Titular) (transacaoJudicial : Bool) : Bool :=
  match t with
  | .trabalhador => transacaoJudicial
  | .empregador => true

/-! ## Art. 338-A — outsourcing after dismissal -/

inductive Cessacao | despedimentoColectivo | extincaoDoPosto | outra
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 338-A n.º 1 (vigor 1900-01-01). No external services for needs that were met by a worker whose contract ended in the last 12 months by collective dismissal or extinction of the post. -/
def terceirizacaoProibida (mesmasNecessidades : Bool) (c : Cessacao) (cessacao aquisicao : Date) : Bool :=
  mesmasNecessidades && decide (c ≠ .outra) && dentroDe 12 cessacao aquisicao

/-- Source: Lei 7/2009 [anexo] art. 338-A n.º 2 (vigor 1900-01-01). Very serious contra-ordenação, charged to the beneficiary of the services. -/
def sancao338A (mesmasNecessidades : Bool) (c : Cessacao) (cessacao aquisicao : Date) : Option Grav :=
  if terceirizacaoProibida mesmasNecessidades c cessacao aquisicao then some .mg else none

/-! ## Art. 348 — old-age retirement or 70 years -/

inductive Facto348
  /-- old-age retirement: day each party learned of it -/
  | reforma (empregadorSoube trabalhadorSoube : Nat)
  /-- 70th birthday without retirement -/
  | setentaSemReforma (aniversario : Nat)

/-- Source: Lei 7/2009 [anexo] art. 348 n.ºs 1, 3 (vigor 1900-01-01). Day from which the 30 days run: both parties know of the retirement, or the worker turns 70 without having retired. -/
def Facto348.dia : Facto348 → Nat
  | .reforma e t => max e t
  | .setentaSemReforma a => a

/-- Source: Lei 7/2009 [anexo] art. 348 n.ºs 1, 3 (vigor 1900-01-01). The contract is deemed fixed-term if the worker is still at work once the 30 days have passed. -/
def passaATermo (f : Facto348) (ultimoDiaAoServico : Nat) : Bool := decide (f.dia + 30 < ultimoDiaAoServico)

/-- Source: Lei 7/2009 [anexo] art. 348 n.º 2 b) (vigor 1900-01-01). End of the `k`-th period (from 0): six months, renewed for equal successive periods without limit. `t` = the day the 30 days end. -/
def fimPeriodo348 (t : Date) (k : Nat) : Date := addMonths t (6 * k + 6)

/-- Source: Lei 7/2009 [anexo] art. 348 n.º 2 c) (vigor 1900-01-01). Notice to let the contract lapse: 60 days for the employer, 15 for the worker. -/
def aviso348 : Titular → Nat
  | .empregador => 60
  | .trabalhador => 15

/-- Source: Lei 7/2009 [anexo] art. 348 n.º 2 b), c) (vigor 1900-01-01). A notice given on day `aviso` ends the contract at the end of period `k` if it respects the advance. -/
def caducaNoPeriodo (quem : Titular) (t : Date) (aviso k : Nat) : Bool :=
  decide (aviso + aviso348 quem ≤ (fimPeriodo348 t k).toDays)

structure Regime348 where
  exigeFormaEscrita : Bool
  /-- maximum number of renewals, if any -/
  limiteRenovacoes : Option Nat
  /-- compensation for lapse, in cents -/
  compensacao : Nat

/-- Source: Lei 7/2009 [anexo] art. 348 n.º 2 a), b), d) (vigor 1900-01-01). Departures from the ordinary fixed-term contract: no written form, no maximum, no compensation when it lapses. -/
def regime348 : Regime348 := ⟨false, none, 0⟩

theorem seis_meses_entre_fins (t : Date) (k : Nat) (hd : 1 ≤ t.d) (hd' : t.d ≤ 31) :
    (fimPeriodo348 t k).toDays + 178 ≤ (fimPeriodo348 t (k + 1)).toDays := by
  obtain ⟨y, m, d⟩ := t
  simp only at hd hd'
  simp only [fimPeriodo348, addMonths]
  rw [show m - 1 + (6 * (k + 1) + 6) = (m - 1 + (6 * k + 6)) + 6 by omega]
  have hn : 6 ≤ m - 1 + (6 * k + 6) := by omega
  generalize m - 1 + (6 * k + 6) = n at hn
  obtain ⟨q, r, hr, rfl⟩ : ∃ q r, r < 12 ∧ n = 12 * q + r := ⟨n / 12, n % 12, by omega, by omega⟩
  have e1 : (12 * q + r) / 12 = q := by omega
  have e2 : (12 * q + r) % 12 = r := by omega
  rw [e1, e2]
  generalize hY : y + q = Y
  have : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 ∨ r = 5 ∨ r = 6 ∨ r = 7 ∨ r = 8 ∨ r = 9 ∨ r = 10 ∨ r = 11 := by
    omega
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  all_goals first
    | rw [show (12 * q + 0 + 6) / 12 = q by omega, show (12 * q + 0 + 6) % 12 = 6 by omega]
    | rw [show (12 * q + 1 + 6) / 12 = q by omega, show (12 * q + 1 + 6) % 12 = 7 by omega]
    | rw [show (12 * q + 2 + 6) / 12 = q by omega, show (12 * q + 2 + 6) % 12 = 8 by omega]
    | rw [show (12 * q + 3 + 6) / 12 = q by omega, show (12 * q + 3 + 6) % 12 = 9 by omega]
    | rw [show (12 * q + 4 + 6) / 12 = q by omega, show (12 * q + 4 + 6) % 12 = 10 by omega]
    | rw [show (12 * q + 5 + 6) / 12 = q by omega, show (12 * q + 5 + 6) % 12 = 11 by omega]
    | rw [show (12 * q + 6 + 6) / 12 = q + 1 by omega, show (12 * q + 6 + 6) % 12 = 0 by omega]
    | rw [show (12 * q + 7 + 6) / 12 = q + 1 by omega, show (12 * q + 7 + 6) % 12 = 1 by omega]
    | rw [show (12 * q + 8 + 6) / 12 = q + 1 by omega, show (12 * q + 8 + 6) % 12 = 2 by omega]
    | rw [show (12 * q + 9 + 6) / 12 = q + 1 by omega, show (12 * q + 9 + 6) % 12 = 3 by omega]
    | rw [show (12 * q + 10 + 6) / 12 = q + 1 by omega, show (12 * q + 10 + 6) % 12 = 4 by omega]
    | rw [show (12 * q + 11 + 6) / 12 = q + 1 by omega, show (12 * q + 11 + 6) % 12 = 5 by omega]
  all_goals
    try rw [show y + (q + 1) = Y + 1 by omega]
    try rw [hY]
    simp only [toDays, daysInMonth]
    cases isLeap Y <;> cases isLeap (Y + 1) <;> simp [Nat.min_def] <;> (repeat' split) <;> omega

/-- An employer (or worker) who misses the notice for one period is bound for the next one only: a
notice given by the end of period `k` always serves for the end of period `k + 1`. -/
theorem aviso_tardio_348 (quem : Titular) (t : Date) (aviso k : Nat) (hd : 1 ≤ t.d) (hd' : t.d ≤ 31)
    (h : aviso ≤ (fimPeriodo348 t k).toDays) : caducaNoPeriodo quem t aviso (k + 1) = true := by
  have := seis_meses_entre_fins t k hd hd'
  cases quem <;> simp only [caducaNoPeriodo, aviso348, decide_eq_true_eq] <;> omega

end Law.Acts.Lei_7_2009.P004
