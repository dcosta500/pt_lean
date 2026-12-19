import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 215-B/2004 (batch 020): motorway concession bases XXXV to LXXVII

Formalized (19), all from the annex (bases da concessão): XXXV, XXXVII, XXXVIII, XL, XLI, XLII, XLIV, L, LI,
LVIII, LIX, LXII, LXIII, LXIV, LXV, LXVIII, LXXV, LXXVI, LXXVII. None triaged.

## Units and time
* Money is `Cents` (5000 € = `500000`). Toll tariffs are in units of 10⁻⁵ € (0,05375 € = `5375`), because the
  reference tariff of base LXII n.º 8 has five decimals.
* Fixed periods in months/years use `addMonths` / `addYears` (art. 279 c) CC); periods in days use `addDays` or a
  day index (`Nat`, day 0 = the triggering event). Periods in "dias úteis" are counted on a business-day index,
  since holidays are not in the text.
* Judgments ("justificadamente", "substancialmente diferentes", "interesse público", "razoabilidade",
  "devidamente identificados") are `Bool` inputs.
* CPI (IPC) updates of the penalties (base LI n.º 2, LXXV n.º 7) and of the caução floor (LXVIII n.º 3) are not
  applied: the definitions give the base values, and updated values are parameters where the rule needs them.

## Readings chosen
* XXXV n.º 4 / XXXVII n.º 2: "até cinco anos após a data da abertura ao tráfego" is inclusive of the end date.
* XXXVIII n.º 4: "antecedência mínima de 15 dias" = request date + 15 days ≤ intended start.
* XL n.º 1: "escala não inferior a 1:2000" = scale denominator at most 2000.
* XLI n.º 4: the 50 km limit applies between consecutive service areas (positions in metres, sorted).
* LI n.º 1: closures excluded from the count (força maior, obstructing accidents, authority order) are removed
  before applying the limits; "fracção inteira de 1000" = floor of the excess divided by 1000.
* LI n.os 5 to 7: indices are exact fractions; the CONPOR index (n.º 5 b), formula only in the original document)
  is an input. Premium and fine are floored to cents (the text does not round).
* LXII n.º 5: nearest multiple of 0,05 €, ties rounded up (the text does not say). LXII n.º 2 heights in mm.
* LXIII n.º 2: the maximum updated tariff is floored to 10⁻⁵ € (the text does not round).
* LXV n.º 3: the title is valid up to and including the date two years after issue.
* LXVIII n.º 2: the caução is the sum, per Lanço, of 5 % of this year's works budget (Lanço under construction)
  or 1 % of its construction value (Lanço in service), floored by the (CPI-updated) minimum; at signature it is
  2 500 000 €. The floor of n.º 2 d) covers only values "determinado nos termos das alíneas anteriores", so the
  reduction of n.º 4 can take the caução below it (`reducao_n4_abaixo_do_minimo`); the opposite reading (floor
  always applies) is `caucaoAposAno6Limitada`. This is noted, not reported: n.º 4 plausibly releases the share
  of the Lanço of base II n.º 2 after its five-year defect liability (XXXVII n.º 2).
* LXXV n.º 5: the daily ceilings are cumulative per Lanço (`tectoAtrasoLanco`), and the global cap applies to the
  sum over Lanços. One late Lanço reaches the 7 500 000 € cap on day 147 (`tecto_global_atingido_dia_147`).
* LXXVII n.º 1: "a partir das 24 horas do dia em que ocorrer o 25.º aniversário" = from the day after the
  anniversary. n.º 4: "diferença entre o VAL das Receitas de Portagem … e o VAL Máximo" is read as VAL Máximo
  minus VAL of toll revenue (what is still to be earned); the text sets no floor, so the indemnity can be negative.

## Findings
1. Base LI n.º 7 a): «Prémio = 2% x P(índice t) x [(IS(índice t - 1) (ponderado) - IS(índice t) (LC))/IS(índice t)
   (LC)]». The premium divides by the current index, so it is undefined when the year has no accident with
   victims (`premio_indefinido_sem_acidentes`) and grows without bound as accidents approach zero
   (`premio_ilimitado`), while the symmetric fine never exceeds 2 % of toll revenue (`multa_le_2pct`).
2. Base LXIV n.º 9: «A detecção das infracções previstas no n.º 1 desta base» — n.º 1 lists the forms of payment
   and defines no infraction (those are in n.os 4, 6 and 7); read literally, n.º 9 authorises image detection of
   nothing (`deteccao_imagem_sem_objecto`).

## Notes (not findings)
* LXXV n.º 4 says the amount is fixed "de acordo com os critérios fixados no n.º 3", but n.º 3 sets criteria for
  the repair period; n.º 1 (gravity) still governs the amount.
* LXXV n.º 7 updates "os valores mínimos e máximo"; whether the daily ceilings and the global cap of n.º 5 are
  also updated is not said.

## Left out
Qualitative duties (XXXV n.º 2, XXXVII n.os 1 and 3, XXXVIII n.º 2 list, XLI n.os 1 to 3, L n.os 1, 2 list and 5
list, LVIII n.os 4 to 7, LXII n.º 6, LXIV n.os 1 to 3, 8, 10, 11, LXVIII n.os 5, 8, 10, 11, LXXVI n.os 9 to 12).
The class table of LXII n.º 1 and the CONPOR formula of LI n.º 5 b) are images in the original.
-/

namespace Law.Acts.DL_215_B_2004.P020
open Law Law.Date Law.Civil.GeralObrigacoes

/-! ## Base XXXV — affected roads and services; Base XXXVII — quality -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXXV n.º 4 (vigor 1900-01-01). Years of liability for construction
defects, counted from the opening to traffic of the Lanço. -/
def anosResponsabilidadeVicios : Nat := 5

/-- Source: DL 215-B/2004 [anexo] art. Base XXXV n.º 4 (vigor 1900-01-01). The concessionária answers for a defect
in the works of n.os 1 and 3 detected on `deteccao`, the Lanço having opened on `abertura`. -/
def responsavelVicioObrasAfectadas (abertura deteccao : Date) : Bool :=
  decide (deteccao ≤ addYears abertura anosResponsabilidadeVicios)

/-- A damage or interruption arising from the construction. -/
structure Afectacao where
  /-- damage to a road "justificadamente" shown to be caused by the concessionária's works -/
  estragoViaCausadoPelasObras : Bool
  /-- an existing road interrupted by the construction, to be re-established -/
  viaInterrompida : Bool
  /-- damage to water, sewage, power, gas, telecom networks or other third-party property from the works -/
  danoBensTerceiros : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base XXXV n.os 1 e 5 (vigor 1900-01-01). The concessionária bears the cost
(repair, re-establishment, or indemnity). -/
def concessionariaSuporta (a : Afectacao) : Bool :=
  a.estragoViaCausadoPelasObras || a.viaInterrompida || a.danoBensTerceiros

/-- Source: DL 215-B/2004 [anexo] art. Base XXXV n.º 6 (vigor 1900-01-01). An imposition of the supervising entity
on how the damaged service is restored is enforceable unless it demands conditions substantially different from
the previous ones. -/
def imposicaoExigivel (substancialmenteDiferente : Bool) : Bool := !substancialmenteDiferente

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVII n.º 2 (vigor 1900-01-01). Liability for defects in the works of
the Lanço of base II n.º 2, detected up to five years after its opening to traffic. -/
def responsavelVicioLancoBaseII2 (abertura deteccao : Date) : Bool :=
  decide (deteccao ≤ addYears abertura anosResponsabilidadeVicios)

/-! ## Base XXXVIII — entry into service -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.º 3 (vigor 1900-01-01). Maximum length of the inspection. -/
def vistoriaMaxDiasUteis : Nat := 7

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.º 4 (vigor 1900-01-01). Minimum notice of the request. -/
def vistoriaAntecedenciaDias : Nat := 15

/-- One inspection (also the new one after finishing works, n.º 7). -/
structure Vistoria where
  pedido : Date
  inicioPretendido : Date
  duracaoDiasUteis : Nat
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.os 3, 4 e 7 (vigor 1900-01-01). Request sent at least 15 days
ahead and inspection not exceeding seven business days. -/
def vistoriaConforme (v : Vistoria) : Bool :=
  decide (addDays v.pedido vistoriaAntecedenciaDias ≤ v.inicioPretendido) && v.duracaoDiasUteis ≤ vistoriaMaxDiasUteis

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.os 5 e 6 (vigor 1900-01-01). Opening to traffic: favourable
inspection, MOP order, and the indispensable access to the existing network assured. -/
def aberturaPermitida (vistoriaFavoravel despachoMOP acessibilidadeAssegurada : Bool) : Bool :=
  vistoriaFavoravel && despachoMOP && acessibilidadeAssegurada

/-- Which document counts as the acceptance record. -/
inductive AutoRecepcao | autoVistoriaHomologado | autoAposAcabamentos
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.º 9 (vigor 1900-01-01). The acceptance record: the approved
favourable record, or the record after the inspection of finishing works when these were required (n.os 7, 8). -/
def autoRecepcao (acabamentosNecessarios : Bool) : AutoRecepcao :=
  if acabamentosNecessarios then .autoAposAcabamentos else .autoVistoriaHomologado

/-- Source: DL 215-B/2004 [anexo] art. Base XXXVIII n.º 10 (vigor 1900-01-01). Deadline to deliver the final
as-built project: one year from the last inspection. -/
def prazoProjectoDefinitivo (ultimaVistoria : Date) : Date := addYears ultimaVistoria 1

/-! ## Base XL — demarcation -/

/-- Source: DL 215-B/2004 [anexo] art. Base XL n.º 1 (vigor 1900-01-01). The plan's scale is admissible
(1:d with d ≤ 2000). -/
def escalaAdmissivel (denominador : Nat) : Bool := 0 < denominador && denominador ≤ 2000

/-- Source: DL 215-B/2004 [anexo] art. Base XL n.º 2 (vigor 1900-01-01). Deadline for the demarcation and plan:
one year from the inspection record allowing entry into service of the Lanço. -/
def prazoDemarcacao (autoVistoria : Date) : Date := addYears autoVistoria 1

/-! ## Base XLI, XLII, XLIV — service areas -/

/-- Source: DL 215-B/2004 [anexo] art. Base XLI n.º 4 (vigor 1900-01-01). Maximum distance between service areas,
in metres. -/
def distanciaMaxAreas : Nat := 50000

/-- Source: DL 215-B/2004 [anexo] art. Base XLI n.º 4 (vigor 1900-01-01). Consecutive service areas (positions in
metres, sorted) are at most 50 km apart. -/
def espacamentoConforme : List Nat → Bool
  | a :: b :: r => decide (b - a ≤ distanciaMaxAreas) && espacamentoConforme (b :: r)
  | _ => true

/-- Source: DL 215-B/2004 [anexo] art. Base XLII n.º 1 (vigor 1900-01-01). Subconcession or contracting of a service
area is lawful only with prior approval of the contract by the concedente. -/
def contratoAreaServicoValido (aprovadoPreviamente : Bool) : Bool := aprovadoPreviamente

/-- Source: DL 215-B/2004 [anexo] art. Base XLII n.os 4 e 5 (vigor 1900-01-01). The concedente may terminate the
operating contract on `data` only for non-compliance and not before six months after notifying both the
concessionária and the operator. -/
def rescisaoAreaServicoPossivel (incumprimento : Bool) (notificacao data : Date) : Bool :=
  incumprimento && decide (addMonths notificacao 6 ≤ data)

/-- Source: DL 215-B/2004 [anexo] art. Base XLIV (vigor 1900-01-01). The service area opened in time: at the latest
six months after entry into service of its Lanço. -/
def areaServicoNoPrazo (entradaServicoLanco funcionamento : Date) : Bool :=
  decide (funcionamento ≤ addMonths entradaServicoLanco 6)

/-! ## Base L — operation and maintenance -/

/-- Source: DL 215-B/2004 [anexo] art. Base L n.os 2 e 5 (vigor 1900-01-01). Deadline to submit the operation and
maintenance manual and the quality control plan: six months from signature of the concession contract. -/
def prazoManualEPlano (assinatura : Date) : Date := addMonths assinatura 6

/-- Source: DL 215-B/2004 [anexo] art. Base L n.º 3 (vigor 1900-01-01). Day (0 = submission) on which the manual is
tacitly approved: 60 days, suspended from a request for alteration (made within the 60 days) until the
alteration is made. `alteracao = some (pedido, feita)`. -/
def diaAprovacaoTacitaManual (alteracao : Option (Nat × Nat)) : Nat :=
  match alteracao with
  | none => 60
  | some (pedido, feita) => if pedido ≤ 60 then 60 + (feita - pedido) else 60

/-- Source: DL 215-B/2004 [anexo] art. Base L n.º 4 (vigor 1900-01-01). An alteration of the manual is authorised
(expressly, or tacitly if not refused within 30 business days of the request). -/
def alteracaoManualAutorizada (autorizadaExpressamente recusadaDentroPrazo : Bool) (diaUtil : Nat) : Bool :=
  autorizadaExpressamente || (!recusadaDentroPrazo && decide (30 < diaUtil))

/-! ## Base LI — closures and accident indices -/

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 1 (vigor 1900-01-01). Annual daytime closure allowance (7 h–21 h),
in lane × km × hour. -/
def limiteDiurno : Nat := 22500

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 1 (vigor 1900-01-01). Annual night-time closure allowance. -/
def limiteNocturno : Nat := 35000

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 1 (vigor 1900-01-01). Daytime period: from 7 to 21 hours. -/
def horaDiurna (h : Nat) : Bool := 7 ≤ h && h < 21

/-- One lane closure. -/
structure Encerramento where
  /-- lane × km × hour -/
  vkh : Nat
  diurno : Bool
  /-- força maior, accident obstructing or endangering traffic, or imposed by the authorities -/
  motivoExcluido : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 1 (vigor 1900-01-01). Counted closures in one period. -/
def contados (diurno : Bool) : List Encerramento → Nat
  | [] => 0
  | e :: r => (if e.diurno == diurno && !e.motivoExcluido then e.vkh else 0) + contados diurno r

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.os 1 e 2 (vigor 1900-01-01). Annual penalty, before CPI revision:
10 000 € (day) or 5 000 € (night) per whole 1 000 lane×km×h above the allowance; none during the Período Inicial. -/
def penalizacaoEncerramentos (aposPeriodoInicial : Bool) (es : List Encerramento) : Cents :=
  if aposPeriodoInicial then
    (((contados true es - limiteDiurno) / 1000 : Nat) : Int) * 1000000 +
    (((contados false es - limiteNocturno) / 1000 : Nat) : Int) * 500000
  else 0

/-- An excess of less than 1 000 lane×km×h in each period costs nothing. -/
theorem sem_penalizacao_abaixo_fraccao (es : List Encerramento)
    (hd : contados true es < limiteDiurno + 1000) (hn : contados false es < limiteNocturno + 1000) :
    penalizacaoEncerramentos true es = 0 := by
  simp only [penalizacaoEncerramentos, limiteDiurno, limiteNocturno] at *
  have h1 : (contados true es - 22500) / 1000 = 0 := by omega
  have h2 : (contados false es - 35000) / 1000 = 0 := by omega
  simp [h1, h2]

/-- A fraction: `num / den`. -/
structure Indice where
  num : Nat
  den : Nat
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 5 a) (vigor 1900-01-01). IS_t(LC) = N_t × 10⁸ / (L × TMDA_t × 365);
`L` in km. -/
def isLC (N L TMDA : Nat) : Indice := ⟨N * 10 ^ 8, L * TMDA * 365⟩

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 5 c) (vigor 1900-01-01). IS_{t-1}(ponderado) =
60 % × IS_{t-1}(LC) + 40 % × IS_{t-1}(CONPOR). -/
def isPonderado (lc conpor : Indice) : Indice :=
  ⟨60 * lc.num * conpor.den + 40 * conpor.num * lc.den, 100 * lc.den * conpor.den⟩

/-- Outcome of the accident regime for year t. -/
inductive Resultado
  | premio (c : Nat)
  | multa (c : Nat)
  | nenhum
  /-- the premium condition holds but the formula divides by IS_t(LC) = 0 -/
  | indefinido
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.os 6 e 7 (vigor 1900-01-01). With `P` the net toll revenue of year t
(cents), `ist` = IS_t(LC), `isp` = IS_{t-1}(ponderado): premium 2 % × P × (isp − ist)/ist when ist < isp; fine
2 % × P × (ist − isp)/ist when ist > isp. With isp = a/b and ist = c/d, (isp − ist)/ist = (ad − bc)/(bc). -/
def resultadoSinistralidade (P : Nat) (ist isp : Indice) : Resultado :=
  let ad := isp.num * ist.den
  let bc := isp.den * ist.num
  if bc < ad then
    if bc = 0 then .indefinido else .premio (2 * P * (ad - bc) / (100 * bc))
  else if ad < bc then .multa (2 * P * (bc - ad) / (100 * bc))
  else .nenhum

/-- Source: DL 215-B/2004 [anexo] art. Base LI n.º 8 (vigor 1900-01-01). Payment deadline for year t. -/
def prazoPagamentoSinistralidade (t : Nat) : Date := ⟨t + 1, 5, 31⟩

/-- Finding 1a: a year with no accident with victims (and a positive weighted index) meets the premium condition,
but the premium formula has a zero denominator. -/
theorem premio_indefinido_sem_acidentes (P L TMDA : Nat) (isp : Indice)
    (hL : 0 < L) (hT : 0 < TMDA) (hn : 0 < isp.num) :
    resultadoSinistralidade P (isLC 0 L TMDA) isp = .indefinido := by
  have hpos : 0 < isp.num * (L * TMDA * 365) :=
    Nat.mul_pos hn (Nat.mul_pos (Nat.mul_pos hL hT) (by decide))
  simp [resultadoSinistralidade, isLC, hpos]

/-- Finding 1b: the premium is unbounded. With P = 1 000,00 € and IS_t = 1, a weighted index of k + 2 gives a premium
of 20 € × (k + 1), i.e. 2 % × P × (k + 1). -/
theorem premio_ilimitado (k : Nat) :
    resultadoSinistralidade 100000 ⟨1, 1⟩ ⟨k + 2, 1⟩ = .premio (2000 * (k + 1)) := by
  have h1 : 1 < k + 2 := by omega
  simp [resultadoSinistralidade, h1]
  omega

/-- Finding 1c: the fine never exceeds 2 % of net toll revenue. -/
theorem multa_le_2pct (P : Nat) (ist isp : Indice) (m : Nat)
    (h : resultadoSinistralidade P ist isp = .multa m) : 100 * m ≤ 2 * P := by
  simp only [resultadoSinistralidade] at h
  split at h
  · split at h <;> simp at h
  · split at h
    · rename_i _ hlt
      simp only [Resultado.multa.injEq] at h
      subst h
      have hbc : 0 < isp.den * ist.num := by omega
      have h1 := Nat.div_mul_le_self (2 * P * (isp.den * ist.num - isp.num * ist.den)) (100 * (isp.den * ist.num))
      have h2 : 2 * P * (isp.den * ist.num - isp.num * ist.den) ≤ 2 * P * (isp.den * ist.num) :=
        Nat.mul_le_mul_left _ (Nat.sub_le _ _)
      have h3 : (2 * P * (isp.den * ist.num - isp.num * ist.den) / (100 * (isp.den * ist.num))) * 100 *
          (isp.den * ist.num) ≤ 2 * P * (isp.den * ist.num) := by
        rw [Nat.mul_assoc]; exact Nat.le_trans h1 h2
      have h4 := Nat.le_of_mul_le_mul_right h3 hbc
      rw [Nat.mul_comm] at h4; exact h4
    · simp at h

/-! ## Base LVIII, LIX — approvals -/

/-- Kinds of project contracts for base LVIII n.º 2. -/
inductive ContratoProjecto | financiamento | outro
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LVIII n.º 2 (vigor 1900-01-01). Approval period: 120 days for financing
contracts, 60 days otherwise, from receipt of the fully documented request. -/
def prazoAprovacaoContrato : ContratoProjecto → Nat
  | .financiamento => 120
  | .outro => 60

/-- Source: DL 215-B/2004 [anexo] art. Base LVIII n.os 1, 2 e 3 (vigor 1900-01-01). The act (substitution,
modification, assignment, rescission, or a deal on the same matters) is valid on day `dia` (0 = receipt of the
complete request): express approval, or tacit approval once the period, extended by the days spent awaiting
clarifications, has run. Without approval it is null. -/
def actoContratoProjectoValido (k : ContratoProjecto) (aprovadoExpressamente recusado : Bool)
    (diasEsclarecimento dia : Nat) : Bool :=
  aprovadoExpressamente || (!recusado && decide (prazoAprovacaoContrato k + diasEsclarecimento ≤ dia))

/-- Documents of base LIX n.º 1. -/
inductive DocLIX | seguro | garantiaConcedente | garantiaACE
  deriving DecidableEq, Repr

/-- Acts on such a document. -/
inductive AcaoDoc | suspensao | substituicao | cancelamento | modificacao
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LIX n.º 1 (vigor 1900-01-01). Express authorisation is needed, on pain
of nullity, except for cancellation or suspension of an insurance for non-payment of premiums. -/
def careceAutorizacao (d : DocLIX) (a : AcaoDoc) (faltaPagamentoPremio : Bool) : Bool :=
  match d, a with
  | .seguro, .cancelamento | .seguro, .suspensao => !faltaPagamentoPremio
  | _, _ => true

/-- Source: DL 215-B/2004 [anexo] art. Base LIX n.º 2 (vigor 1900-01-01). Tacit authorisation: not refused within 30
business days of the request (`diaUtil` counts business days since the request). -/
def autorizacaoTacitaLIX (recusadaDentroPrazo : Bool) (diaUtil : Nat) : Bool :=
  !recusadaDentroPrazo && decide (30 < diaUtil)

/-- Source: DL 215-B/2004 [anexo] art. Base LIX n.º 3 (vigor 1900-01-01). The insurer gave at least 45 days' notice
of cancelling or suspending the policy for non-payment. -/
def avisoSeguradoraTempestivo (aviso efeito : Date) : Bool := decide (addDays aviso 45 ≤ efeito)

/-! ## Base LXII, LXIII — tariffs and tolls -/

/-- A vehicle, for the special rule of base LXII n.º 2. -/
structure VeiculoLXII where
  ligeiroPassageirosOuMisto : Bool
  eixos : Nat
  pesoBrutoKg : Nat
  lotacao : Nat
  /-- height measured vertically over the first axle, in mm -/
  alturaMm : Nat
  /-- permanent or engageable four-wheel drive -/
  traccaoQuatroRodas : Bool
  pagamentoAutomatico : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXII n.º 2 (vigor 2005-02-18). The vehicle pays the class 1 tariff. -/
def pagaClasse1 (v : VeiculoLXII) : Bool :=
  v.ligeiroPassageirosOuMisto && v.eixos == 2 && decide (2300 < v.pesoBrutoKg) && decide (v.pesoBrutoKg ≤ 3500) &&
  decide (5 ≤ v.lotacao) && decide (1100 ≤ v.alturaMm) && decide (v.alturaMm < 1300) &&
  !v.traccaoQuatroRodas && v.pagamentoAutomatico

/-- Source: DL 215-B/2004 [anexo] art. Base LXII n.os 1 e 3 (vigor 2005-02-18). Tariffs of classes 1 to 4 (any unit)
are increasing and classes 2, 3, 4 are at most 1,75, 2,25 and 2,5 times class 1. -/
def tarifasConformes (t1 t2 t3 t4 : Nat) : Bool :=
  decide (t1 ≤ t2) && decide (t2 ≤ t3) && decide (t3 ≤ t4) &&
  decide (100 * t2 ≤ 175 * t1) && decide (100 * t3 ≤ 225 * t1) && decide (10 * t4 ≤ 25 * t1)

/-- Source: DL 215-B/2004 [anexo] art. Base LXII n.º 4 (vigor 2005-02-18). Unrounded toll in units of 10⁻¹³ €:
tariff (10⁻⁵ €/km) × length (m) × (1 + VAT), VAT in milli-percent. -/
def taxaExacta (tarifa metros iva : Nat) : Nat := tarifa * metros * (100000 + iva)

/-- Source: DL 215-B/2004 [anexo] art. Base LXII n.º 5 (vigor 2005-02-18). Toll in cents, rounded to the nearest
multiple of 0,05 € (5 × 10¹¹ units of 10⁻¹³ €; ties up). -/
def taxaArredondada (x : Nat) : Nat := (x + 250000000000) / 500000000000 * 5

/-- The rounding moves the toll by at most 2,5 cents. -/
theorem arredondamento_max_meio (x : Nat) :
    taxaArredondada x * 100000000000 ≤ x + 250000000000 ∧
    x < taxaArredondada x * 100000000000 + 250000000000 := by
  simp only [taxaArredondada]; omega

/-- Source: DL 215-B/2004 [anexo] art. Base LXII n.º 8 (vigor 2005-02-18). Class 1 reference tariff at December
1998, 0,05375 € per km before VAT, in 10⁻⁵ €. -/
def tarifaReferencia1998 : Nat := 5375

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.º 2 (vigor 1900-01-01). Maximum updated class 1 tariff
td = tv × (0,90 × IPC(p)/IPC(p−n) + 0,10), floored to the unit of `tv`; `ipcP` = IPC(p), `ipcPn` = IPC(p−n). -/
def tarifaMaxActualizada (tv ipcP ipcPn : Nat) : Nat := tv * (90 * ipcP + 10 * ipcPn) / (100 * ipcPn)

/-- With non-negative inflation the maximum never falls below the tariff in force. -/
theorem actualizacao_nao_diminui (tv a b : Nat) (hb : 0 < b) (h : b ≤ a) : tv ≤ tarifaMaxActualizada tv a b := by
  unfold tarifaMaxActualizada
  rw [Nat.le_div_iff_mul_le (by omega)]
  exact Nat.mul_le_mul_left tv (by omega)

/-- Only 90 % is indexed: with non-negative inflation, td / tv ≤ IPC(p) / IPC(p−n). -/
theorem actualizacao_abaixo_ipc (tv a b : Nat) (h : b ≤ a) :
    tarifaMaxActualizada tv a b * (100 * b) ≤ tv * (100 * a) := by
  unfold tarifaMaxActualizada
  exact Nat.le_trans (Nat.div_mul_le_self _ _) (Nat.mul_le_mul_left tv (by omega))

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.º 1 (vigor 1900-01-01). Updates may take effect only in the first
month of the calendar year. -/
def mesActualizacaoPermitido (d : Date) : Bool := d.m == 1

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.os 3 e 4 (vigor 1900-01-01). The updated tolls were communicated
in time: by 15 November of the previous year, or, for a (sub)Lanço entering service for the first time, at least
60 days before its entry into service. -/
def comunicacaoTempestiva (novoLanco : Bool) (comunicacao vigencia : Date) : Bool :=
  if novoLanco then decide (addDays comunicacao 60 ≤ vigencia)
  else decide (comunicacao ≤ ⟨vigencia.y - 1, 11, 15⟩)

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.º 5 (vigor 1900-01-01). Deadline for the concedente to object
and state the maximum tolls: 30 days from receipt. -/
def prazoObjeccaoConcedente (recepcao : Date) : Date := addDays recepcao 30

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.º 6 (vigor 1900-01-01). Deadline for the concessionária's
reservation, in business days from receipt of the concedente's communication. -/
def prazoReservaDiasUteis : Nat := 5

/-- Source: DL 215-B/2004 [anexo] art. Base LXIII n.os 5 e 7 (vigor 1900-01-01). Applicable maximum toll: the
concedente's figure when it objected in time, until a final decision says otherwise. -/
def taxaMaximaAplicavel (comunicada : Nat) (objeccaoConcedente : Option Nat) (decisaoFinal : Option Nat) : Nat :=
  match decisaoFinal with
  | some d => d
  | none => objeccaoConcedente.getD comunicada

/-! ## Base LXIV — payment and fines -/

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.º 4 (vigor 1900-01-01). Minimum fine, 25 €. -/
def multaMinima : Cents := 2500

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.º 4 (vigor 1900-01-01). Maximum fine, five times the minimum. -/
def multaMaxima : Cents := 5 * multaMinima

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.os 4 e 5 (vigor 1900-01-01). Base toll for the fine: the toll due,
or, when it depends on the route and cannot be determined, the maximum at that barrier. -/
def taxaBaseMulta (taxaDeterminada : Option Cents) (maximoBarreira : Cents) : Cents :=
  taxaDeterminada.getD maximoBarreira

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.º 4 (vigor 1900-01-01). Fine for non-payment: ten times the toll,
between 25 € and 125 €. -/
def multaFaltaPagamento (taxa : Cents) : Cents := max multaMinima (min (10 * taxa) multaMaxima)

theorem multa_entre_limites (taxa : Cents) :
    multaMinima ≤ multaFaltaPagamento taxa ∧ multaFaltaPagamento taxa ≤ multaMaxima := by
  simp only [multaFaltaPagamento, multaMaxima, multaMinima, Cents, Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- From a toll of 12,50 € the fine is capped and no longer grows with the toll. -/
theorem multa_saturada (taxa : Cents) (h : 1250 ≤ taxa) : multaFaltaPagamento taxa = 12500 := by
  simp only [multaFaltaPagamento, multaMaxima, multaMinima, Cents, Int.max_def, Int.min_def] at *
  split <;> split <;> omega

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.º 6 (vigor 1900-01-01). A user without a transit ticket pays twice
the maximum charged at the barrier, and no fine. -/
def pagamentoSemTitulo (maximoBarreira : Cents) : Cents := 2 * maximoBarreira

/-- Numbered paragraphs of base LXIV that define infractions (n.os 4, 6, 7). -/
inductive InfracaoLXIV | faltaPagamento | semTitulo | passagemSemPagamento
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.os 1, 4, 6 e 7 (vigor 1900-01-01). Infractions provided for in
paragraph `n`: n.º 1 only lists the forms of payment. -/
def infracoesPrevistasNoNumero : Nat → List InfracaoLXIV
  | 4 => [.faltaPagamento]
  | 6 => [.semTitulo]
  | 7 => [.passagemSemPagamento]
  | _ => []

/-- Source: DL 215-B/2004 [anexo] art. Base LXIV n.º 9 (vigor 1900-01-01). Image detection is authorised for
"as infracções previstas no n.º 1 desta base" (literal reading). -/
def deteccaoImagemAutorizada (i : InfracaoLXIV) : Bool := (infracoesPrevistasNoNumero 1).contains i

/-- Finding 2: read literally, n.º 9 authorises image detection of no infraction. -/
theorem deteccao_imagem_sem_objecto (i : InfracaoLXIV) : deteccaoImagemAutorizada i = false := by
  cases i <;> rfl

/-! ## Base LXV — exemptions -/

/-- Categories of base LXV n.º 1. -/
inductive CategoriaIsencao
  /-- a) i) to viii): the eight listed office holders -/
  | altaEntidade
  /-- b) GNR / PSP command, GNR traffic brigade -/
  | comandoGNRPSP
  /-- c) firefighters, ambulances, equivalent emergency vehicles -/
  | emergencia
  /-- d) military or security forces -/
  | militarSeguranca
  /-- e) concessionária's vehicles or vehicles at its service -/
  | concessionaria
  /-- f) IEP and IGF -/
  | fiscalizacao
  deriving DecidableEq, Repr

/-- A vehicle claiming exemption. -/
structure PedidoIsencao where
  categoria : CategoriaIsencao
  devidamenteIdentificado : Bool
  emColuna : Bool
  emFuncoesFiscalizacao : Bool
  /-- issue date of the exemption title, if any -/
  emissaoTitulo : Option Date
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXV n.º 3 (vigor 1900-01-01). The title is valid two years (renewable). -/
def tituloValido (emissao data : Date) : Bool := decide (emissao ≤ data) && decide (data ≤ addYears emissao 2)

/-- Source: DL 215-B/2004 [anexo] art. Base LXV n.os 1, 2 e 3 (vigor 1900-01-01). The vehicle is exempt on `data`:
its category's condition holds and, except for c) and d), it carries a valid exemption title. -/
def isento (p : PedidoIsencao) (data : Date) : Bool :=
  let condicao := match p.categoria with
    | .emergencia => p.devidamenteIdentificado
    | .militarSeguranca => p.emColuna
    | .fiscalizacao => p.emFuncoesFiscalizacao
    | _ => true
  let precisaTitulo := match p.categoria with
    | .emergencia | .militarSeguranca => false
    | _ => true
  condicao && (!precisaTitulo || (match p.emissaoTitulo with
    | some e => tituloValido e data
    | none => false))

/-- Source: DL 215-B/2004 [anexo] art. Base LXV n.º 4 (vigor 1900-01-01). An exemption outside n.º 1 may be granted
only for the motorway's own service and with prior IEP authorisation. -/
def isencaoAdicionalPermitida (servicoProprio autorizacaoIEP : Bool) : Bool := servicoProprio && autorizacaoIEP

/-! ## Base LXVIII — caução -/

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.º 2 a) e d) (vigor 1900-01-01). Caução at signature and base
floor, 2 500 000 €. -/
def caucaoInicial : Cents := 250000000

/-- A Lanço for the caução. -/
structure LancoCaucao where
  emServico : Bool
  /-- works budget for this year (Lanço under construction) -/
  orcamentoAno : Cents
  /-- value of the construction works (Lanço in service) -/
  valorObras : Cents
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.º 2 b) e c) (vigor 1900-01-01). Sum of the per-Lanço shares,
×100 (exact): 5 % of the year's budget, or 1 % of construction value once in service. -/
def caucaoBase100 : List LancoCaucao → Int
  | [] => 0
  | l :: r => (if l.emServico then l.valorObras else 5 * l.orcamentoAno) + caucaoBase100 r

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.º 2 b), c) e d) (vigor 1900-01-01). Caução while Lanços are in
construction or in service, with the floor `minimo` (2 500 000 € updated per n.º 3), floored to cents. -/
def caucao (minimo : Cents) (ls : List LancoCaucao) : Cents := max minimo (caucaoBase100 ls / 100)

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.º 4 (vigor 1900-01-01). In the 6th year after entry into service
of the Lanço of base II n.º 2, the caução is reduced by 1 % of its construction value (literal reading: no floor). -/
def caucaoAposAno6 (c valorObrasLancoII2 : Cents) : Cents := c - valorObrasLancoII2 / 100

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.os 2 d) e 4 (vigor 1900-01-01). Alternative reading: the floor
also limits the n.º 4 reduction. -/
def caucaoAposAno6Limitada (minimo c valorObrasLancoII2 : Cents) : Cents := max minimo (c - valorObrasLancoII2 / 100)

/-- At the floor, the literal n.º 4 reduction (1 % of a 100 M€ Lanço) leaves the caução 1 M€ below it. -/
theorem reducao_n4_abaixo_do_minimo :
    caucaoAposAno6 (caucao caucaoInicial []) 10000000000 = 150000000 ∧
    caucaoAposAno6Limitada caucaoInicial (caucao caucaoInicial []) 10000000000 = caucaoInicial := by
  decide

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.os 6 e 7 (vigor 1900-01-01). Tacit approval of the caução terms
or of a guarantor: not refused in writing within 45 days. -/
def aprovacaoTacitaCaucao (recusadaPorEscrito : Bool) (pedido data : Date) : Bool :=
  !recusadaPorEscrito && decide (addDays pedido 45 < data)

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.º 9 (vigor 1900-01-01). Deadline to replenish the caução after
the concedente uses it. -/
def prazoReposicaoCaucao (utilizacao : Date) : Date := addDays utilizacao 30

/-- Source: DL 215-B/2004 [anexo] art. Base LXVIII n.os 1 a) e 12 (vigor 1900-01-01). The concessionária may lift the
caução from one year after the end of the concession. -/
def caucaoLevantavel (termo data : Date) : Bool := decide (addYears termo 1 ≤ data)

/-! ## Base LXXV — non-compliance fines -/

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 1 (vigor 1900-01-01). Fine frame, 5 000 € to 100 000 €
(base values, before CPI update). -/
def multaContratualNoQuadro (m : Cents) : Bool := decide (500000 ≤ m) && decide (m ≤ 10000000)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 2 (vigor 1900-01-01). A fine may be applied only after a notice
to repair and failure to repair (fully) within the period set. -/
def multaContratualAplicavel (notificadoParaReparar reparadoNoPrazo reparacaoIntegral : Bool) : Bool :=
  notificadoParaReparar && !(reparadoNoPrazo && reparacaoIntegral)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 5 (vigor 1900-01-01). Ceiling for day `d` (1-based) of delay of
one Lanço. -/
def tectoDiario (d : Nat) : Cents :=
  if d ≤ 15 then 1500000 else if d ≤ 30 then 2500000 else if d ≤ 60 then 5000000 else 6250000

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 5 (vigor 1900-01-01). Accumulated ceiling for `n` days of delay
of one Lanço. -/
def tectoAtrasoLanco : Nat → Cents
  | 0 => 0
  | n + 1 => tectoAtrasoLanco n + tectoDiario (n + 1)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 5 (vigor 1900-01-01). Global cap for all Lanços, 7 500 000 €. -/
def tectoGlobalAtraso : Cents := 750000000

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 5 (vigor 1900-01-01). Maximum delay fines given the days of
delay of each Lanço. -/
def multaAtrasoMaxima (atrasos : List Nat) : Cents :=
  min tectoGlobalAtraso (atrasos.foldl (fun s n => s + tectoAtrasoLanco n) 0)

/-- One Lanço late by 146 days stays under the global cap; on day 147 the cap binds. -/
theorem tecto_global_atingido_dia_147 :
    tectoAtrasoLanco 146 < tectoGlobalAtraso ∧ tectoGlobalAtraso ≤ tectoAtrasoLanco 147 := by
  decide +kernel

/-- Every daily ceiling lies within the general frame of n.º 1. -/
theorem tecto_diario_no_quadro (d : Nat) : multaContratualNoQuadro (tectoDiario d) = true := by
  unfold tectoDiario multaContratualNoQuadro
  split <;> (try split) <;> (try split) <;> decide

/-- Source: DL 215-B/2004 [anexo] art. Base LXXV n.º 6 (vigor 1900-01-01). The concedente may draw on the caução once
10 business days pass after fixing and notifying the fine without voluntary payment. -/
def usoCaucaoParaMulta (pagoVoluntariamente : Bool) (diasUteisDesdeNotificacao : Nat) : Bool :=
  !pagoVoluntariamente && decide (10 < diasUteisDesdeNotificacao)

/-! ## Base LXXVI — força maior -/

/-- Events of base LXXVI n.º 2 (illustrative) and others. -/
inductive Evento
  | guerra | hostilidades | invasao | subversao | tumultos | rebeliao | terrorismo
  | epidemia | radiacaoAtomica | fogo | raio | inundacao | ciclone | sismo | outroCataclismo | outro
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVI n.º 7 (vigor 1900-01-01). Events never under the insurable regime. -/
def excluidoRegimeSeguravel : Evento → Bool
  | .guerra | .subversao | .tumultos | .hostilidades | .invasao | .rebeliao | .terrorismo | .radiacaoAtomica => true
  | _ => false

/-- One event. -/
structure CasoFM where
  evento : Evento
  imprevisivelEIrresistivel : Bool
  independenteVontadeConcessionaria : Bool
  /-- a natural event whose impact the motorway must bear under the approved projects, within their limits -/
  suportadoPeloProjecto : Bool
  /-- normally insurable in EU markets by commercially acceptable policies since at least six months before -/
  seguravelHaSeisMeses : Bool
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVI n.os 1 e 3 (vigor 1900-01-01). The event is força maior. -/
def eForcaMaior (c : CasoFM) : Bool :=
  c.imprevisivelEIrresistivel && c.independenteVontadeConcessionaria && !c.suportadoPeloProjecto

/-- Regime applicable. -/
inductive RegimeFM
  | nenhum
  /-- n.º 4: exoneration to the extent compliance was prevented; rebalancing or resolution -/
  | geral
  /-- n.º 6: no exoneration to the extent insurance proceeds allow compliance; rebalancing only for the excess -/
  | seguravel
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVI n.os 4, 6 e 7 (vigor 1900-01-01). Regime for the event. -/
def regimeFM (c : CasoFM) : RegimeFM :=
  if !eForcaMaior c then .nenhum
  else if c.seguravelHaSeisMeses && !excluidoRegimeSeguravel c.evento then .seguravel
  else .geral

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVI n.º 8 (vigor 1900-01-01). Without agreement on rebalancing vs
resolution within 120 days of the event, either party may go to arbitration. -/
def arbitragemFM (acordo : Bool) (ocorrencia data : Date) : Bool :=
  !acordo && decide (addDays ocorrencia 120 < data)

/-- War is never under the insurable regime, even if insurable. -/
theorem guerra_regime_geral (c : CasoFM) (h : c.evento = .guerra) (hf : eForcaMaior c = true) :
    regimeFM c = .geral := by
  simp [regimeFM, hf, h, excluidoRegimeSeguravel]

/-! ## Base LXXVII — redemption -/

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVII n.º 1 (vigor 1900-01-01). Redemption may take effect on `data`:
public interest, from the end of the day of the 25th anniversary of signature, and at least one year after
notifying the intention. -/
def resgatePossivel (interessePublico : Bool) (assinatura notificacao data : Date) : Bool :=
  interessePublico && decide (addDays (addYears assinatura 25) 1 ≤ data) && decide (addYears notificacao 1 ≤ data)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVII n.os 2 e 3 (vigor 1900-01-01). The concedente takes over a
contract on exploitation and conservation: concluded before the notification, or later with prior MOP
authorisation. -/
def concedenteAssumeContrato (celebracao notificacao : Date) (autorizacaoMOP : Bool) : Bool :=
  decide (celebracao < notificacao) || autorizacaoMOP

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVII n.º 4 (vigor 1900-01-01). Indemnity: VAL Máximo − VAL of toll
revenue at the redemption date, less projected operation, maintenance, major repair and widening outlays and
less overdue unperformed obligations. -/
def indemnizacaoResgate (valMaximo valReceitas custosProjectados obrigacoesVencidas : Cents) : Cents :=
  valMaximo - valReceitas - custosProjectados - obrigacoesVencidas

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVII n.º 5 (vigor 1900-01-01). Without agreement on the indemnity
within 90 days of receipt of the notification, an arbitral committee of three experts decides. -/
def comissaoArbitralResgate (acordo : Bool) (recepcao data : Date) : Bool :=
  !acordo && decide (addDays recepcao 90 < data)

/-- Source: DL 215-B/2004 [anexo] art. Base LXXVII n.º 6 (vigor 1900-01-01). The caução and other guarantees are
released one year after redemption. -/
def libertacaoGarantiasResgate (resgate : Date) : Date := addYears resgate 1

end Law.Acts.DL_215_B_2004.P020
