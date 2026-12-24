import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 254/2017 (immediate support after the Pedrógão Grande fire of June 2017), part 7

## Articles formalized
Corpo: 1 (scope, the six measures and their periods: 6 + up to 6 months total exemption, 50 % for 3 years,
6 months deferral; persons and firms directly or indirectly affected in the seven concelhos), 4 (eventual subsidy:
cap of 1 IAS per household member, 2 IAS with authorisation; single grant or maintenance up to 12 months; farmers
routed to art. 6), 6 (farmers: eligible losses reported to DRAP Centro by 15 July 2017, listed loss types, single
grant capped at 2,5 IAS, payment only after certification), 9 (accounts within 60 days of payment, with original
documents), 12 (the three contribution regimes and the months they cover), 21 (hirings eligible for the partial
exemption: 3-year window, earlier hirings included), 22 (cumulative conditions, including the headcount-above-average
test), 26 (deferred contributions paid from April 2018 in at most 12 equal monthly instalments; March 2018
notification; 10 working-day request for the instalment agreement), 27 (application deadlines, late-filing effect,
30-day decision), 30 (no default interest if paid within 30 days of a refusal), 31 (four axes, 3-year validity of
axes b)-d)), 32 (15-day deadline for the IEFP regulations), 35 (access to the training support, 20-day decision),
37 (training characteristics, exceptional minimum of 10 trainees), 38 (training grant of 30 % IAS split equally,
meal support on days of 3 h or more, transport up to 15 % IAS), 40 (one year, plus at most six months on three
cumulative conditions), 44 (training grant up to 1 IAS by the hours formula), 46 (Contrato-Emprego adaptations:
20 % uplift, eligibility), 47 (Estágios Profissionais adaptations: 90 % floor, 20 % uplift of the employment prize,
eligibility, extension to inserção internships).
Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Rate`). Percentages of money are floored to the cent (the statute does
  not say how to round); 2,5 IAS is `ias * 5 / 2`. The IAS, the meal allowance of public servants and the base
  amounts of Portarias 34/2017 and 131/2017 are parameters.
* Entry into force: art. 51 n.º 1 (outside the batch, defined locally): the day after publication; the DR is of
  2017-08-11, so 2017-08-12; effects from 2017-08-01.
* Calendar-day deadlines (9, 27, 30, 32, 35) use `Date.addDays`, excluding the trigger day. Whether a general
  working-day rule for administrative deadlines displaces them is not decided here. The art. 26 n.º 3 deadline is in
  working days, counted with an input calendar `isWorkingDay`.
* Months are indexed `y * 12 + m - 1` (`mIdx`). The 3-year partial exemption (12 b) runs for 36 months from the
  month the contract starts.
* 22 d): "superior à média" of the 12 previous months is `n * 12 > soma12` (exact, no rounding of the average).
* 27 n.º 1 b): the deadline counts from entry into force when the contract started before it, else from the start of
  the contract. 27 n.º 2: on late filing the support starts the month after filing and keeps its legal end.
* 46 b): the 20 % uplift is on the art. 10 n.º 1 base and the other uplifts (n.º 2, 3, 5 of Portaria 34/2017) are
  an input added on top ("cumuláveis"); the way those combine among themselves is in that Portaria (not read).
* 47 b): IEFP pays max(90 %, the rate resulting from the art. 15 n.º 3 uplift of Portaria 131/2017) of the grant.
* 37 n.º 4: the exception lowers the group minimum to 10; it never raises a lower general minimum.
* Judgement calls (carência, avaliação, autorização do dirigente, qualidade da formação) are `Bool` inputs.

## Notes (not findings)
* Art. 1 n.º 1 b)-d) and art. 12 a)/c) agree: Aug 2017 - Jan 2018 is exactly six months (`art12_seis_meses`).
* Art. 31 n.º 2 gives axes b)-d) a 3-year validity; art. 51 n.º 4 closes applications at the end of July 2020, which
  is three years counted from the effects date (1 Aug 2017), not from entry into force (`art31_51_tres_anos`).
* Art. 6 n.º 2 caps the farmers' subsidy at 2,5 IAS per grant, not per household member: above the art. 4 cap for a
  single person, below it for households of 3 or more (`limite_agricultor_vs_agregado`). Different measures.
* Art. 44: with Vb = 1 IAS the formula reaches the 1 IAS cap exactly at 130 hours per month (52·30/12); the cap bites
  only above that (`bolsa44_teto_sse_130h`).
* Art. 26 n.º 1: "prestações mensais e iguais" cannot always be exactly equal in cents (total not divisible by the
  number of instalments); modelled as the total split with equal instalments when divisible (`prestacoesValidas`).
* Art. 27 n.º 1 b) speaks of "produção de efeitos do contrato" and of "contratação" in the same sentence; one date
  (start of contract) is used for both.
* A late art. 12 a)/c) application filed in February 2018 or later yields no month at all (`isencao_tardia_nula`);
  that is what 27 n.º 2 says (remainder of the legal period), not a gap.

## Findings
None.

## Left out
The content of the IEFP regulations (32), the requirements of art. 34 (inputs), the instalment regime of art. 8 of
DL 213/2012 (26 n.º 4, reference only), the base amounts and other uplifts of Portarias 34/2017, 131/2017, 60-A/2015
and of DL 290/2009, the Código do Trabalho compensation of art. 305.
-/

namespace Law.Acts.Portaria_254_2017.P007
open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Common dates -/

/-- Source: Portaria 254/2017 [corpo] art. 51 n.º 1 (vigor 2019-10-25). Entry into force: the day after publication in DR of 2017-08-11. -/
def entradaEmVigor : Date := ⟨2017, 8, 12⟩

/-- Source: Portaria 254/2017 [corpo] art. 51 n.º 1 (vigor 2019-10-25). Effects from 1 August 2017. -/
def producaoEfeitos : Date := ⟨2017, 8, 1⟩

/-- Month index of a year and month. -/
def mIdx (y m : Nat) : Nat := y * 12 + m - 1

/-- Month index of a date. -/
def dIdx (t : Date) : Nat := mIdx t.y t.m

/-! ## Art. 1: scope -/

/-- The seven concelhos of art. 1 n.º 1, plus any other. -/
inductive Concelho
  | pedrogaoGrande | castanheiraDePera | figueiroDosVinhos | gois | pampilhosaDaSerra | penela | serta | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 254/2017 [corpo] art. 1 n.º 1 (vigor 1900-01-01). The fire: between 17 and 21 June 2017, in the listed concelhos. -/
def incendioAbrangido (c : Concelho) (dia : Date) : Bool :=
  c != .outro && decide (⟨2017, 6, 17⟩ ≤ dia) && decide (dia ≤ ⟨2017, 6, 21⟩)

/-- Source: Portaria 254/2017 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Persons and firms directly or indirectly affected by the fire in the listed concelhos are covered (each support then sets its own terms). -/
def abrangido (c : Concelho) (diretamente indiretamente : Bool) : Bool :=
  c != .outro && (diretamente || indiretamente)

/-- Source: Portaria 254/2017 [corpo] art. 1 n.º 1 b) (vigor 1900-01-01). Total exemption: six months, extendable after evaluation up to an equal period. -/
def isencaoTotalMeses (prorrogada : Bool) (mesesProrrogacao : Nat) : Nat :=
  6 + (if prorrogada then min mesesProrrogacao 6 else 0)

/-- Source: Portaria 254/2017 [corpo] art. 1 n.º 1 c) (vigor 1900-01-01). Partial exemption: 50 % of the employer rate, for three years (36 months). -/
def isencaoParcialTaxa (taxaEntidade : Rate) (mesesDesdeContrato : Nat) : Rate :=
  if mesesDesdeContrato < 36 then taxaEntidade - taxaEntidade / 2 else taxaEntidade

/-- Source: Portaria 254/2017 [corpo] art. 1 n.º 1 d) (vigor 1900-01-01). Deferral of six months for tourism firms indirectly affected. -/
def diferimentoMeses (turismo indiretamenteAfetada : Bool) : Nat :=
  if turismo && indiretamenteAfetada then 6 else 0

theorem isencaoTotal_max_12 (p : Bool) (k : Nat) : isencaoTotalMeses p k ≤ 12 := by
  unfold isencaoTotalMeses; cases p <;> simp <;> omega

/-! ## Art. 4: eventual subsidy -/

/-- Purpose of the eventual subsidy: art. 2 n.º 3 (general) or n.º 4 (farmers). -/
inductive Fim | geral | agricultor
  deriving DecidableEq, Repr

/-- Source: Portaria 254/2017 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Cap: 1 IAS per household member; n.º 3: up to 2 IAS per member when proven and authorised by the head of service. -/
def limiteSubsidio (ias : Cents) (membros : Nat) (excecaoAutorizada : Bool) : Cents :=
  (if excecaoAutorizada then 2 else 1) * ias * membros

/-- Source: Portaria 254/2017 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The amount is assessed case by case (input), bounded by the n.º 2-3 cap. -/
def subsidioGeral (avaliado ias : Cents) (membros : Nat) (exc : Bool) : Cents :=
  max 0 (min avaliado (limiteSubsidio ias membros exc))

/-- Source: Portaria 254/2017 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Single grant, or maintenance up to twelve months after the first grant. -/
def duracaoAdmissivel (unica : Bool) (mesesAposPrimeira : Nat) : Bool :=
  if unica then mesesAposPrimeira == 0 else mesesAposPrimeira ≤ 12

theorem subsidioGeral_le_limite (a ias : Cents) (n : Nat) (e : Bool) (h : 0 ≤ ias) :
    subsidioGeral a ias n e ≤ limiteSubsidio ias n e := by
  unfold subsidioGeral limiteSubsidio
  have : 0 ≤ (if e = true then (2:Int) else 1) * ias * (n : Int) := by
    apply Int.mul_nonneg; apply Int.mul_nonneg; split <;> omega; exact h; omega
  simp only [Cents] at *
  omega

/-! ## Art. 6: farmers -/

/-- Loss types of art. 6 n.º 1. -/
inductive TipoPrejuizo | animais | plantacoesPlurianuais | maquinas | equipamentos | espacosApoio | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 254/2017 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Eligible: listed loss types reported to DRAP Centro by 15 July 2017. -/
def prejuizoElegivel (t : TipoPrejuizo) (reportadoDRAP : Bool) (dataReporte : Date) : Bool :=
  t != .outro && reportadoDRAP && decide (dataReporte ≤ ⟨2017, 7, 15⟩)

/-- Source: Portaria 254/2017 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Single grant capped at 2,5 IAS. -/
def limiteAgricultor (ias : Cents) : Cents := ias * 5 / 2

/-- Source: Portaria 254/2017 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Paid (n.º 5) only on the amount DRAP certifies, capped by n.º 2; nothing without certification. -/
def subsidioAgricultor (certificado : Option Cents) (ias : Cents) : Cents :=
  match certificado with
  | none => 0
  | some v => max 0 (min v (limiteAgricultor ias))

/-- Source: Portaria 254/2017 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Value of the subsidy: farmers' subsidies (art. 2 n.º 4) follow art. 6, the others art. 4. -/
def subsidio (f : Fim) (avaliado : Cents) (certificado : Option Cents) (ias : Cents) (membros : Nat)
    (exc : Bool) : Cents :=
  match f with
  | .geral => subsidioGeral avaliado ias membros exc
  | .agricultor => subsidioAgricultor certificado ias

/-- The farmers' 2,5 IAS cap exceeds even the exceptional cap of a single-person household, but is below the
ordinary cap of a household of three or more. -/
theorem limite_agricultor_vs_agregado (ias : Cents) (h : 1 < ias) (n : Nat) (hn : 3 ≤ n) :
    limiteSubsidio ias 1 true < limiteAgricultor ias ∧ limiteAgricultor ias < limiteSubsidio ias n false := by
  unfold limiteSubsidio limiteAgricultor
  have h3 : ias * 3 ≤ ias * ((n : Nat) : Cents) :=
    Int.mul_le_mul_of_nonneg_left (by simp only [Cents] at *; omega) (by simp only [Cents] at *; omega)
  simp only [if_true, Bool.false_eq_true, if_false, Int.one_mul, Int.natCast_one, Int.mul_one]
  generalize ias * ((n : Nat) : Cents) = d at *
  simp only [Cents] at *
  omega

/-! ## Art. 9: accounts -/

/-- Source: Portaria 254/2017 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Accounts for the art. 2 n.º 3 subsidies within 60 days of payment; n.º 2: with the original expense and payment documents. -/
def prestacaoContasRegular (f : Fim) (pagamento entrega : Date) (comOriginais : Bool) : Bool :=
  match f with
  | .agricultor => true
  | .geral => decide (entrega ≤ pagamento.addDays 60) && comOriginais

/-! ## Art. 12: the three contribution regimes -/

inductive Regime | isencaoTotal | dispensaParcial | diferimento
  deriving DecidableEq, Repr

/-- Source: Portaria 254/2017 [corpo] art. 12 a) (vigor 1900-01-01). Months covered by the total exemption (a) and the deferral (c): remunerations of August 2017 to January 2018. -/
def mesAbrangidoAC (y m : Nat) : Bool :=
  mIdx 2017 8 ≤ mIdx y m && mIdx y m ≤ mIdx 2018 1

/-- Source: Portaria 254/2017 [corpo] art. 12 b) (vigor 1900-01-01). Partial dispensation: 50 % of the employer contribution for three years after the hiring of a worker unemployed by the fire. -/
def contribuicaoDevidaParcial (contribNormal : Cents) (mesesDesdeContrato : Nat) : Cents :=
  if mesesDesdeContrato < 36 then contribNormal - contribNormal / 2 else contribNormal

/-- Source: Portaria 254/2017 [corpo] art. 12 a) (vigor 1900-01-01). Total exemption: employer and self-employed contributions, if directly affected, for the covered months. -/
def isencaoTotalAplica (diretamenteAfetado : Bool) (y m : Nat) : Bool :=
  diretamenteAfetado && mesAbrangidoAC y m

/-- Art. 12 a)/c) cover exactly six months, matching the six months of art. 1 n.º 1 b) and d). -/
theorem art12_seis_meses :
    ((List.range 36).filter (fun i => mesAbrangidoAC (2017 + i / 12) (i % 12 + 1))).length
      = isencaoTotalMeses false 0 ∧
    isencaoTotalMeses false 0 = diferimentoMeses true true := by decide +kernel

/-! ## Art. 21-22: partial dispensation -/

/-- Source: Portaria 254/2017 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Hirings of fire-unemployed workers within 3 years of entry into force (to 2020-08-11), and also earlier hirings (n.º 1-2). -/
def contratacaoAbrangida (desempregoPorIncendio : Bool) (dataContratacao : Date) : Bool :=
  desempregoPorIncendio && decide (dataContratacao ≤ ⟨2020, 8, 11⟩)

/-- Source: Portaria 254/2017 [corpo] art. 22 (vigor 1900-01-01). Cumulative conditions; d) headcount in the month of the request above the average of the 12 previous months. -/
def condicoesDispensa (constituidaRegistada situacaoRegularizada semAtrasoRetribuicoes : Bool)
    (trabalhadoresMes soma12 : Nat) : Bool :=
  constituidaRegistada && situacaoRegularizada && semAtrasoRetribuicoes && decide (trabalhadoresMes * 12 > soma12)

/-- A firm with a constant workforce passes 22 d) by one net hire, and fails with none. -/
theorem dispensa_um_contrato_basta (n : Nat) :
    condicoesDispensa true true true (n + 1) (12 * n) = true ∧
    condicoesDispensa true true true n (12 * n) = false := by
  unfold condicoesDispensa; constructor <;> simp <;> omega

/-! ## Art. 26: payment of the deferred contributions -/

/-- Source: Portaria 254/2017 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Paid from April 2018, in at most 12 equal monthly instalments. -/
def prestacoesValidas (n : Nat) (total prestacao : Cents) : Bool :=
  1 ≤ n && n ≤ 12 && prestacao * n == total

/-- Source: Portaria 254/2017 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Month index of the k-th instalment (k from 0), starting April 2018. -/
def mesPrestacao (k : Nat) : Nat := mIdx 2018 4 + k

/-- Source: Portaria 254/2017 [corpo] art. 26 n.º 2 (vigor 1900-01-01). ISS notifies the total due in March 2018. -/
def notificacaoTempestiva (notif : Date) : Bool := notif.y == 2018 && notif.m == 3

/-- Source: Portaria 254/2017 [corpo] art. 26 n.º 3 (vigor 1900-01-01). The instalment agreement is requested within 10 working days after the notification. -/
def pedidoAcordoTempestivo (isWorkingDay : Date → Bool) (notif pedido : Date) : Bool :=
  decide (notif ≤ pedido) && dentroDeDiasUteis (porData isWorkingDay) notif 10 pedido

/-- Notified on Friday, 9 January 2026: the last day is Friday the 23rd, and Saturday is late. -/
example : [23, 24].map (fun d => pedidoAcordoTempestivo (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- With at most 12 instalments from April 2018, the deferred contributions are settled by March 2019. -/
theorem diferimento_liquidado_ate_marco_2019 (n : Nat) (t p : Cents) (h : prestacoesValidas n t p = true)
    (k : Nat) (hk : k < n) : mesPrestacao k ≤ mIdx 2019 3 := by
  unfold prestacoesValidas at h; simp at h
  unfold mesPrestacao mIdx; omega

/-! ## Art. 27: application -/

/-- Source: Portaria 254/2017 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Deadline: a) 30 days after entry into force for regimes a), c); b) 15 days after the contract starts, or after entry into force if it started earlier. -/
def prazoRequerimento : Regime → Date → Date
  | .isencaoTotal, _ => entradaEmVigor.addDays 30
  | .diferimento, _ => entradaEmVigor.addDays 30
  | .dispensaParcial, ini => if ini < entradaEmVigor then entradaEmVigor.addDays 15 else ini.addDays 15

/-- Source: Portaria 254/2017 [corpo] art. 12 (vigor 1900-01-01). Legal period of each regime as an interval of month indices. -/
def periodoLegal : Regime → Date → Nat × Nat
  | .isencaoTotal, _ => (mIdx 2017 8, mIdx 2018 1)
  | .diferimento, _ => (mIdx 2017 8, mIdx 2018 1)
  | .dispensaParcial, ini => (dIdx ini, dIdx ini + 35)

/-- Source: Portaria 254/2017 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Late filing: effects from the month after filing, for the remainder of the legal period. -/
def periodoEfetivo (r : Regime) (ini entrega : Date) : Nat × Nat :=
  let p := periodoLegal r ini
  if entrega ≤ prazoRequerimento r ini then p else (max p.1 (dIdx entrega + 1), p.2)

/-- Number of months covered. -/
def mesesEfetivos (r : Regime) (ini entrega : Date) : Nat :=
  let p := periodoEfetivo r ini entrega
  p.2 + 1 - p.1

/-- Source: Portaria 254/2017 [corpo] art. 27 n.º 4 (vigor 1900-01-01). ISS decides within 30 days of receiving the complete application. -/
def prazoDecisaoISS (rececaoCompleta : Date) : Date := rececaoCompleta.addDays 30

theorem prazo_ac : prazoRequerimento .isencaoTotal ⟨2017, 8, 1⟩ = ⟨2017, 9, 11⟩ := by decide +kernel

/-- A late application for the total exemption filed in February 2018 or later yields no month. -/
theorem isencao_tardia_nula (ini e : Date) (hm : e.m ≤ 12) (hm1 : 1 ≤ e.m)
    (h : mIdx 2018 2 ≤ dIdx e) : mesesEfetivos .isencaoTotal ini e = 0 := by
  have hp : prazoRequerimento .isencaoTotal ini = ⟨2017, 9, 11⟩ := by
    simp only [prazoRequerimento]; decide +kernel
  unfold mesesEfetivos periodoEfetivo
  rw [hp]
  unfold dIdx mIdx at h
  have : ¬ (e ≤ (⟨2017, 9, 11⟩ : Date)) := by
    show ¬ (e.key ≤ Date.key ⟨2017, 9, 11⟩)
    unfold Date.key; simp; omega
  simp [this, periodoLegal, dIdx, mIdx]; omega

/-- Filing late never adds months (compared with filing on time). -/
theorem tardio_nao_aumenta (r : Regime) (ini e : Date) :
    mesesEfetivos r ini e ≤ mesesEfetivos r ini (prazoRequerimento r ini) := by
  unfold mesesEfetivos periodoEfetivo
  have : prazoRequerimento r ini ≤ prazoRequerimento r ini := Nat.le_refl _
  simp only [this, if_true]
  split <;> simp <;> omega

/-! ## Art. 30 -/

/-- Source: Portaria 254/2017 [corpo] art. 30 (vigor 1900-01-01). After a refusal in regimes a), c), no default interest if the contributions are settled within 30 days of the notification. -/
def jurosMoraExigiveis (r : Regime) (notifIndeferimento regularizacao : Date) : Bool :=
  match r with
  | .dispensaParcial => true
  | _ => !decide (regularizacao ≤ notifIndeferimento.addDays 30)

/-! ## Art. 31-32: training and employment programme -/

inductive Eixo | qualificacaoLayoff | formacaoDesempregados | criacaoPostos | estagios
  deriving DecidableEq, Repr

/-- Source: Portaria 254/2017 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Target persons: a) workers in lay-off of firms gravely affected; b)-d) persons unemployed by the fire or resident in the affected concelhos. -/
def destinatario (e : Eixo) (layoffEmEmpresaAfetada desempregadoPorIncendio residente : Bool) : Bool :=
  match e with
  | .qualificacaoLayoff => layoffEmEmpresaAfetada
  | _ => desempregadoPorIncendio || residente

/-- Source: Portaria 254/2017 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Axes b)-d) are valid for three years, counted here from the effects date (to 2020-07-31, as art. 51 n.º 4 has it); axis a) has no such limit. -/
def eixoVigente (e : Eixo) (d : Date) : Bool :=
  match e with
  | .qualificacaoLayoff => true
  | _ => decide (d ≤ ⟨2020, 7, 31⟩)

/-- Source: Portaria 254/2017 [corpo] art. 51 n.º 4 (vigor 2019-10-25). Section IV applies to applications from entry into force to the end of July 2020. -/
def candidaturaSeccaoIV (d : Date) : Bool := decide (entradaEmVigor ≤ d) && decide (d ≤ ⟨2020, 7, 31⟩)

/-- The art. 51 n.º 4 closing date is three years from the effects date minus one day; counted from entry into
force, three years would run to 2020-08-11, so an application of 5 August 2020 falls between the readings. -/
theorem art31_51_tres_anos :
    Date.addDays ⟨2020, 7, 31⟩ 1 = ⟨producaoEfeitos.y + 3, producaoEfeitos.m, producaoEfeitos.d⟩ ∧
    Date.addDays ⟨2020, 8, 11⟩ 1 = ⟨entradaEmVigor.y + 3, entradaEmVigor.m, entradaEmVigor.d⟩ ∧
    candidaturaSeccaoIV ⟨2020, 8, 5⟩ = false := by decide

/-- Source: Portaria 254/2017 [corpo] art. 32 n.º 1 (vigor 2019-06-08). IEFP issues the programme regulations within 15 days of entry into force. -/
def prazoRegulamentosIEFP : Date := entradaEmVigor.addDays 15

/-! ## Art. 35, 37, 38, 40: training of workers in lay-off -/

/-- Source: Portaria 254/2017 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Access: training plan and art. 34 requirements filed at an IEFP centre in an affected concelho; n.º 5: the firm must be a lay-off beneficiary (checked with ISS). -/
def acessoApoioFormacao (planoFormacao requisitosArt34 : Bool) (centro : Concelho) (beneficiariaLayoff : Bool) : Bool :=
  planoFormacao && requisitosArt34 && centro != .outro && beneficiariaLayoff

/-- Source: Portaria 254/2017 [corpo] art. 35 n.º 4 (vigor 1900-01-01). IEFP decides within 20 days. -/
def prazoDecisaoIEFP (pedido : Date) : Date := pedido.addDays 20

/-- Source: Portaria 254/2017 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Training: in working hours, valorising (judgement), in SNQ modalities; n.º 2 diagnosis by a Centro Qualifica; n.º 3 trainers are the IEFP centres. -/
def formacaoConforme (horarioLaboral valorizacao modalidadeSNQ diagnosticoQualifica entidadeIEFP : Bool) : Bool :=
  horarioLaboral && valorizacao && modalidadeSNQ && diagnosticoQualifica && entidadeIEFP

/-- Source: Portaria 254/2017 [corpo] art. 37 n.º 4 (vigor 1900-01-01). In the affected concelhos a group may exceptionally have as few as 10 trainees. -/
def minimoFormandos (lugar : Concelho) (minimoGeral : Nat) : Nat :=
  if lugar != .outro then min 10 minimoGeral else minimoGeral

theorem minimoFormandos_nunca_sobe (c : Concelho) (g : Nat) : minimoFormandos c g ≤ g := by
  unfold minimoFormandos; split <;> omega

/-- Source: Portaria 254/2017 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Training grant of 30 % IAS, split equally between worker and employer (worker's half, floored). -/
def bolsaFormacaoLayoff (ias : Cents) : Cents × Cents :=
  let t := ias * 30 / 100
  (t / 2, t - t / 2)

/-- Source: Portaria 254/2017 [corpo] art. 38 n.º 2 a) (vigor 1900-01-01). Meal support at the public-servant rate on days with 3 hours or more of training. -/
def apoioAlimentacao (valorDiario : Cents) (horasPorDia : List Nat) : Cents :=
  valorDiario * ((horasPorDia.filter (fun h => 3 ≤ h)).length : Int)

/-- Source: Portaria 254/2017 [corpo] art. 38 n.º 2 b) (vigor 1900-01-01). Transport support up to 15 % IAS per month; n.º 3: all of art. 38 depends on compliance. -/
def apoioTransporte (custo ias : Cents) (cumpre : Bool) : Cents :=
  if cumpre then max 0 (min custo (ias * 15 / 100)) else 0

theorem bolsa_partes_somam (ias : Cents) :
    (bolsaFormacaoLayoff ias).1 + (bolsaFormacaoLayoff ias).2 = ias * 30 / 100 := by
  unfold bolsaFormacaoLayoff; simp only [Cents] at *; omega

/-- Source: Portaria 254/2017 [corpo] art. 40 n.º 1 (vigor 1900-01-01). One year; n.º 2: extension of at most six months if a) new plan, b) IEFP approval and c) addendum all hold. -/
def duracaoApoioMeses (novoPlano aprovacao aditamento : Bool) (prorrogacao : Nat) : Nat :=
  12 + (if novoPlano && aprovacao && aditamento then min prorrogacao 6 else 0)

theorem duracaoApoio_max_18 (a b c : Bool) (p : Nat) : duracaoApoioMeses a b c p ≤ 18 := by
  unfold duracaoApoioMeses; split <;> omega

/-! ## Art. 44: training grant of the unemployed -/

/-- Source: Portaria 254/2017 [corpo] art. 44 n.º 2 (vigor 2019-06-08). Vbp = Nhf × Vb × 12 / (52 × 30), Vb = 100 % IAS (floored to the cent); n.º 1: capped at 1 IAS. -/
def bolsa44 (ias nhf : Nat) : Nat := min ias (nhf * ias * 12 / (52 * 30))

/-- The cap binds exactly from 130 hours of training a month. -/
theorem bolsa44_teto_sse_130h (ias nhf : Nat) (h : 0 < ias) : bolsa44 ias nhf = ias ↔ 130 ≤ nhf := by
  unfold bolsa44
  constructor
  · intro hb
    apply Classical.byContradiction; intro hn
    have hlt : nhf * ias * 12 < ias * (52 * 30) := by
      have : nhf * ias < 130 * ias := Nat.mul_lt_mul_of_pos_right (by omega) h
      omega
    have : nhf * ias * 12 / (52 * 30) < ias := (Nat.div_lt_iff_lt_mul (by decide)).2 hlt
    omega
  · intro hn
    have : 130 * ias ≤ nhf * ias := Nat.mul_le_mul_right ias hn
    have : ias ≤ nhf * ias * 12 / (52 * 30) := (Nat.le_div_iff_mul_le (by decide)).2 (by omega)
    omega

/-! ## Art. 46-47: employment measures -/

/-- Source: Portaria 254/2017 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Contrato-Emprego adaptations apply to employers seated in an affected concelho (n.º 1), for jobs there, with fire-unemployed or resident persons registered with IEFP. -/
def contratoEmpregoElegivel (sede posto : Concelho) (desempregadoPorIncendio residente inscritoIEFP : Bool) : Bool :=
  sede != .outro && posto != .outro && (desempregadoPorIncendio || residente) && inscritoIEFP

/-- Source: Portaria 254/2017 [corpo] art. 46 n.º 1 b) (vigor 1900-01-01). The art. 10 n.º 1 support of Portaria 34/2017 is raised by 20 %, cumulative with the other uplifts (input). -/
def apoioContratoEmprego (base outrasMajoracoes : Cents) : Cents :=
  base + base * 20 / 100 + outrasMajoracoes

/-- Source: Portaria 254/2017 [corpo] art. 47 n.º 1 b) (vigor 2017-08-12). IEFP pays 90 % of the internship grant, unless the art. 15 n.º 3 uplift of Portaria 131/2017 gives more. -/
def comparticipacaoBolsaEstagio (taxaMajoradaP131 : Rate) : Rate := max 90000 taxaMajoradaP131

/-- Source: Portaria 254/2017 [corpo] art. 47 n.º 1 d) (vigor 2017-08-12). Employment prize raised by 20 %. -/
def premioEmprego (base : Cents) : Cents := base + base * 20 / 100

/-- Source: Portaria 254/2017 [corpo] art. 47 n.º 2 (vigor 2017-08-12). Applies to internship projects in an affected concelho with fire-unemployed or resident persons registered with IEFP, by employers seated there (n.º 1); n.º 3: also to inserção internships of persons with disabilities. -/
def estagioElegivel (sede projeto : Concelho) (desempregadoPorIncendio residente inscritoIEFP : Bool)
    (estagioProfissional insercaoDeficiencia : Bool) : Bool :=
  (estagioProfissional || insercaoDeficiencia) &&
  sede != .outro && projeto != .outro && (desempregadoPorIncendio || residente) && inscritoIEFP

theorem comparticipacao_min_90 (r : Rate) : 90000 ≤ comparticipacaoBolsaEstagio r := by
  unfold comparticipacaoBolsaEstagio; simp only [Rate] at *; omega

end Law.Acts.Portaria_254_2017.P007
