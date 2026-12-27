import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto Legislativo Regional n.º 29/2011/A (resíduos, Açores) — batch 004

## Formalized
Articles formalized (context `decreto`): 178, 179, 185 (n.º 1 to 3, 7, 8, 10), 187, 193, 194, 201, 202, 203, 206, 219,
221, 222, 223, 226, 227 (n.º 5 only).
Triaged: 228 (organisational: allocation of competence to instruct processes).

## Modelling choices and readings
* Periods in "dias" start on the day after the trigger; a period that ends on a given day is met by
  acting on that day. The diploma gives no rule on which days count, so this is a reading. "Dias
  úteis" (art. 194 n.º 6, 202 n.º 5) and the periods of the administrative procedure (art. 194
  n.º 2, 221 n.os 2 to 4, 223 n.º 3) are working days of the national calendar (CPA art. 87;
  `fimDiasUteis`). The other reading counts calendar days where the text writes only "dias".
* The other periods and dates for an act (art. 178 n.º 2, 201 n.os 5 to 7, 203 n.º 5, 219 n.º 2, 226
  n.º 2, 227 n.º 5) are calendar days, the end passed from a Sunday or holiday (Código Civil
  art. 279 e)). For the fees the other reading is that of the tax procedure (LGT art. 57 n.º 3, CPPT
  art. 20 n.º 1), where a Saturday also passes; for art. 226 n.º 2, working days (CPA art. 87).
* Advance notices (art. 187 n.º 2, 206 n.º 3, 222 n.º 2), the five years of art. 219 n.º 1 and 1
  March (art. 193) do not move. Azores regional and municipal holidays are not in the calendar.
* Amounts in cents (`Cents`). Where a rate or a unit price is set by another instrument (portaria, despacho, ERSARA) it
  is an input parameter. Where the statute does not say how to round, the result is exact or the truncation is stated.
* Art. 178: costs are the five heads named ("nomeadamente" makes the list open; `outros` collects the rest). The
  exemption of n.º 3 depends on art. 177 n.º 4 (not in this batch): a `Bool` input.
* Art. 179 n.º 3: "por mais de doze horas" may qualify only the uncovered keeping or also the abandonment on the
  holding. The parameter `limiteAbrangeAbandono` selects the reading. `n3_readings_differ` gives the exact case.
* Art. 185: only the checkable parts: which title is needed (n.º 1), what must accompany the request (n.º 2, 3), the
  duties of n.º 7 (the 10 % tolerance of f) is exact: no gain or loss is counted when
  |retomada − referência| ≤ 10 % of the reference), the formulas of n.º 8 and 10. In n.º 10 the DB text reads
  "ST = TT + (CC x 0,9 + TTM)CR" with the division sign lost; as ST is "por tonelada de resíduos retomados" and CR is
  in tonnes, it is encoded as division, like n.º 8. Quantities in kg for CR, prices in cents; results are per tonne
  and truncated to a cent (not stated by the statute).
* Art. 193: "arredondamento para a casa decimal imediatamente superior" is read as rounding up to a multiple of a step
  (parameter `passo`, in cents). Which decimal place is meant is not clear (cent, tenth of a euro, euro), so it is an
  input. The IPC is in milli-percent and may be negative (then the rate is lowered, still rounded up).
* Art. 194: the 8 business days of n.º 6 end on the 8th business day after notification. N.º 3 and 8 are encoded as
  "the amount due is unchanged by exemption / challenge". N.º 4 (means of payment) is left out.
* Art. 201: amounts are in 1/2000 of a cent (unit rate in cents per tonne × kg, with the 50 % raise as ×3/2) so
  that no rounding is needed. N.º 6 and 7 both give a payment deadline for a fee assessed by indirect methods
  (30 days after notification vs end of the month after liquidation). Default reading: n.º 6 is the special rule
  for indirect assessment and n.º 7 for the others (`prazoPagamento201`); `n6_n7_differ` shows the cases.
* Art. 203 n.º 5: two equal half-yearly instalments; if the total is odd the second takes the extra cent.
  N.º 7 refers to art. 201 n.º 4 to 7: the same deadlines are used. N.º 9: 50 % off, on request, up to 50 t/year.
* Art. 202: the rate per package is not in the text. Only liability, due moment, document, and the 1 % retention and
  30-business-day transfer are encoded.
* Art. 221 n.º 3: the period of n.º 2 is suspended from the notification of the request for further
  elements until they are delivered; the suspended days are the working days between the two dates.
  The text gives no consequence to the lack of decision within 60 days (contrast with art. 223
  n.º 4); none is invented.
* Art. 222 n.º 2: "no prazo de 120 dias antes do termo" has two readings: a request filed at least 120 days before
  expiry (`antecedenciaMinima`), or at any time in the 120 days before expiry (`janela`). `leituras_222_diferem`.
* Art. 223: silence for 15 working days after the joint request is deferral (n.º 4); on the 15th day
  it is still pending.
* Art. 226 n.º 1: "podem ficar dispensados": only the necessary conditions are encoded (non-hazardous recovery,
  adhesion to an authorized platform, the four certifications). The conditions of art. 78 n.º 2 are not in this batch.
  The 5 days of n.º 2 are counted from the day ERSARA accepts the certification (not stated, a reading).
* Art. 219 n.º 1: the five years run from the date of the record.

## Findings
None. (The overlap of 201 n.º 6 and 7 and the two readings of 222 n.º 2 are recorded as readings, since each has a
natural resolution.)

## Left out
185 n.º 4, 5, 6, 9; 194 n.º 4; 202 n.º 4; 203 n.º 8; 221 n.º 2 k) (open item); 227 n.º 1 to 4 (competence).
-/

namespace Law.Acts.DLR_29_2011_A.P004

open Law
open Law.Prazos (mesesAntes passaFim fimDiasUteis calendario uteisEntre)

/-! ## Calendar helpers -/

/-- Last day of the month of `d`. -/
def endOfMonth (d : Date) : Date := ⟨d.y, d.m, Date.daysInMonth d.y d.m⟩

/-- Last day of the month after the month of `d`. -/
def endOfNextMonth (d : Date) : Date :=
  if d.m = 12 then ⟨d.y + 1, 1, 31⟩ else ⟨d.y, d.m + 1, Date.daysInMonth d.y (d.m + 1)⟩

/-- Same day of the month `n` months later, clamped to the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day `n` years later, clamped to the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- `a` is on or before `b`. -/
def onTime (a b : Date) : Bool := decide (a ≤ b)

/-- Ceiling of `x / p` for `p > 0`. -/
def ceilDiv (x p : Int) : Int := (x + p - 1) / p

theorem ceilDiv_ge (x p : Int) (hp : 0 < p) : x ≤ ceilDiv x p * p := by
  unfold ceilDiv
  have h1 := Int.ediv_add_emod (x + p - 1) p
  have h2 := Int.emod_lt_of_pos (x + p - 1) hp
  have h3 := Int.emod_nonneg (x + p - 1) (Int.ne_of_gt hp)
  rw [Int.mul_comm] at h1
  generalize (x + p - 1) / p * p = t at *
  omega

theorem ceilDiv_lt (x p : Int) (hp : 0 < p) : ceilDiv x p * p < x + p := by
  unfold ceilDiv
  have h1 := Int.ediv_add_emod (x + p - 1) p
  have h3 := Int.emod_nonneg (x + p - 1) (Int.ne_of_gt hp)
  rw [Int.mul_comm] at h1
  generalize (x + p - 1) / p * p = t at *
  omega

/-! ## Art. 178 — Financiamento do SIRERCA -/

/-- Cost heads of the service rendered, per animal species (art. 178 n.º 1 b): "nomeadamente". -/
structure CustosSirerca where
  administrativos : Cents
  recolha : Cents
  analise : Cents
  transporte : Cents
  eliminacao : Cents
  outros : Cents := 0

def CustosSirerca.total (c : CustosSirerca) : Cents :=
  c.administrativos + c.recolha + c.analise + c.transporte + c.eliminacao + c.outros

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 1 a) b) (vigor 1900-01-01). The fee fixed per species must not exceed the costs of the service. -/
def taxaSirercaValida (taxa : Cents) (c : CustosSirerca) : Bool := decide (taxa ≤ c.total)

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 3 (vigor 1900-01-01). Slaughterhouses are exempt for animals from holdings meeting art. 177 n.º 4; otherwise the fee is the fixed one. -/
def taxaSirercaDevida (taxa : Cents) (explorHabilitada : Bool) : Cents := if explorHabilitada then 0 else taxa

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 2 (vigor 1900-01-01). Last day to pay: 60 days
after the last day of the month of slaughter, passed from a Sunday or holiday. -/
def prazoTaxaSirerca (abate : Date) : Date := passaFim ((endOfMonth abate).addDays 60)

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 2 (vigor 1900-01-01). Payment on or before the last day is on time. -/
def pagoNoPrazoSirerca (abate pagamento : Date) : Bool := onTime pagamento (prazoTaxaSirerca abate)

/-- Same deadline for all slaughters of one month. -/
theorem prazoSirerca_mesmo_mes (a b : Date) (hy : a.y = b.y) (hm : a.m = b.m) :
    prazoTaxaSirerca a = prazoTaxaSirerca b := by
  unfold prazoTaxaSirerca endOfMonth; rw [hy, hm]

/-- A slaughter on the last day of a month has exactly 60 days; on the first day of a 31-day month, 90 days. -/
example : (prazoTaxaSirerca ⟨2025, 1, 31⟩) = (Date.addDays ⟨2025, 1, 31⟩ 60) := by
  decide +kernel
example : (prazoTaxaSirerca ⟨2025, 1, 1⟩).toDays - (Date.toDays ⟨2025, 1, 1⟩) = 90 := by
  decide +kernel

/-- For a slaughter of April 2025 the 60th day is Sunday 29 June. -/
example : prazoTaxaSirerca ⟨2025, 4, 10⟩ = ⟨2025, 6, 30⟩ := by
  decide +kernel

/-- The exempt fee is never positive and never above the fixed fee (when it is non-negative). -/
theorem taxaSirerca_limites (t : Int) (h : 0 ≤ t) (e : Bool) :
    0 ≤ taxaSirercaDevida t e ∧ taxaSirercaDevida t e ≤ t := by
  cases e <;> simp [taxaSirercaDevida, h]

/-! ## Art. 179 — Proibição de abandono e enterramento de animais -/

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 1 (vigor 1900-01-01). Forbidden: introducing in urban waste the carcass (or parts) of a pet or farm animal weighing more than 10 kg (grams). -/
def proibidoEmResiduosUrbanos (companhiaOuCriacao : Bool) (pesoGramas : Nat) : Bool :=
  companhiaOuCriacao && decide (pesoGramas > 10000)

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 2 (vigor 1900-01-01). Burial forbidden in protection zones of springs and boreholes or, if no zone is defined, within less than 100 m (distance in millimetres). -/
def enterramentoProibido (zonaProtecaoDefinida : Bool) (naZona : Bool) (distanciaMm : Nat) : Bool :=
  if zonaProtecaoDefinida then naZona else decide (distanciaMm < 100000)

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 3 (vigor 1900-01-01). Forbidden: abandoning farm-animal carcasses on the holding, and keeping carcasses, parts or by-products uncovered for more than twelve hours; the 12 hours qualify the abandonment too if `limiteAbrangeAbandono`. -/
def n3Proibido (limiteAbrangeAbandono : Bool) (abandonoNaExploracao descoberto : Bool) (horas : Nat) : Bool :=
  (abandonoNaExploracao && (!limiteAbrangeAbandono || decide (horas > 12))) || (descoberto && decide (horas > 12))

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 4 (vigor 1900-01-01). Forbidden: abandoning carcasses, parts or by-products on public roads, watercourses, the coast or sea. -/
def abandonoLocalProibido (viaPublica linhaAgua orlaCosteira aguasMar : Bool) : Bool :=
  viaPublica || linhaAgua || orlaCosteira || aguasMar

/-- The two readings of n.º 3 differ exactly for an abandonment on the holding lasting at most 12 hours (without uncovered keeping). -/
theorem n3_readings_differ :
    n3Proibido false true false 1 = true ∧ n3Proibido true true false 1 = false := by decide

theorem n3_readings_agree_after_12h (a d : Bool) (h : Nat) (hh : h > 12) :
    n3Proibido false a d h = n3Proibido true a d h := by
  unfold n3Proibido; simp [hh]

/-- Exactly 10 kg is allowed, one gram more is forbidden. -/
theorem residuosUrbanos_corte :
    proibidoEmResiduosUrbanos true 10000 = false ∧ proibidoEmResiduosUrbanos true 10001 = true := by decide

/-- Exactly 100 m without a defined zone is allowed. -/
theorem enterramento_100m :
    enterramentoProibido false false 99999 = true ∧ enterramentoProibido false false 100000 = false := by decide

/-- If a protection zone is defined, the 100 m rule is not applied: a burial 1 m from a spring outside the zone is allowed. -/
theorem enterramento_zona_prevalece : enterramentoProibido true false 1000 = false := by decide

/-! ## Art. 185 — Entidade gestora do sistema integrado -/

inductive TituloEntidadeGestora | autorizacao | licenca
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 1 (vigor 2016-10-07). Authorization if the entity holds a national licence for an integrated system, otherwise a licence. -/
def tituloNecessario (temLicencaNacional : Bool) : TituloEntidadeGestora :=
  if temLicencaNacional then .autorizacao else .licenca

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 2 n.º 3 (vigor 2016-10-07). The request goes to the environmental authority with the national licence (authorization) or the caderno de encargos (licence). -/
def pedidoCompleto (t : TituloEntidadeGestora) (comLicencaNacional comCadernoEncargos : Bool) : Bool :=
  match t with
  | .autorizacao => comLicencaNacional
  | .licenca => comCadernoEncargos

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 7 f) (vigor 2016-10-07). Efficiency gains or losses are not counted when the taken-back quantity deviates from the reference load by at most 10 %, up or down (kg). -/
def desvioIgnorado (retomadaKg referenciaKg : Nat) : Bool :=
  decide ((if retomadaKg ≥ referenciaKg then retomadaKg - referenciaKg else referenciaKg - retomadaKg) * 10 ≤ referenciaKg)

/-- Duties of n.º 7 a) to g), as facts. -/
structure DeveresGestora where
  articulacaoRedes : Bool
  promocaoReciclagem : Bool
  sensibilizacao : Bool
  reporteSRIR : Bool
  pagamentoAtempado : Bool
  desvioNaoContabilizado : Bool
  monitorizacao : Bool

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 7 (vigor 2016-10-07). The activity complies only if all seven requirements a) to g) are met. -/
def cumpreRequisitos (d : DeveresGestora) : Bool :=
  d.articulacaoRedes && d.promocaoReciclagem && d.sensibilizacao && d.reporteSRIR && d.pagamentoAtempado &&
    d.desvioNaoContabilizado && d.monitorizacao

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 8 (vigor 2016-10-07). CTM = (PC × 0,9) / CR, in cents per tonne; PC in cents, CR in kg per container; truncated to the cent. -/
def custoTransporteMaritimo (pcCents : Nat) (crKg : Nat) : Nat := pcCents * 900 / crKg

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 10 (vigor 2016-10-07). ST = TT + (CC × 0,9 + TTM) / CR in cents per tonne (division sign read, see header); CC, TTM in cents, CR in kg. -/
def subsidioTransporte (tt cc ttm : Nat) (crKg : Nat) : Nat := tt + (cc * 900 + ttm * 1000) / crKg

/-- The 10 % tolerance is symmetric and includes the boundary. -/
theorem desvio_fronteira :
    desvioIgnorado 110 100 = true ∧ desvioIgnorado 90 100 = true ∧ desvioIgnorado 111 100 = false ∧
    desvioIgnorado 89 100 = false := by decide

/-- A larger reference container load lowers the maritime cost per tonne (never raises it). -/
theorem ctm_antitono (pc cr1 cr2 : Nat) (h : cr1 ≤ cr2) (h0 : 0 < cr1) :
    custoTransporteMaritimo pc cr2 ≤ custoTransporteMaritimo pc cr1 := by
  unfold custoTransporteMaritimo
  exact Nat.div_le_div_left h h0

/-- The subsidy never falls below the land transport cost. -/
theorem subsidio_ge_terrestre (tt cc ttm cr : Nat) : tt ≤ subsidioTransporte tt cc ttm cr := by
  unfold subsidioTransporte; exact Nat.le_add_right _ _

/-- Authorization requires only the national licence, licence only the caderno: a complete request for one title is not for the other. -/
theorem pedido_titulo_diferem :
    pedidoCompleto .autorizacao true false = true ∧ pedidoCompleto .licenca true false = false := by decide

/-! ## Art. 187 — Embaladores -/

/-- Elements of the written contract (n.º 1 a) to d)). -/
structure ContratoEmbalagens where
  identificacao : Bool
  quantidadePrevista : Bool
  termosControlo : Bool
  contrapartidas : Bool

/-- Source: DLR 29/2011/A [decreto] art. 187 n.º 1 (vigor 1900-01-01). The transfer of responsibility needs a written contract with all four mandatory elements. -/
def contratoValido (escrito : Bool) (c : ContratoEmbalagens) : Bool :=
  escrito && c.identificacao && c.quantidadePrevista && c.termosControlo && c.contrapartidas

/-- Source: DLR 29/2011/A [decreto] art. 187 n.º 2 (vigor 1900-01-01). A copy is deposited up to 10 days before the start of the contract. -/
def depositoAtempado (deposito inicio : Date) : Bool := onTime (deposito.addDays 10) inicio

theorem deposito_fronteira :
    depositoAtempado ⟨2025, 3, 1⟩ ⟨2025, 3, 11⟩ = true ∧ depositoAtempado ⟨2025, 3, 2⟩ ⟨2025, 3, 11⟩ = false := by decide

/-! ## Art. 193 — Actualização das taxas -/

/-- Source: DLR 29/2011/A [decreto] art. 193 (vigor 1900-01-01). New fee = old fee raised by the previous year's regional CPI excluding housing (milli-percent), rounded up to a multiple of `passo` cents (reading, see header). -/
def taxaActualizada (taxa : Cents) (ipc : Rate) (passo : Cents) : Cents :=
  ceilDiv (taxa * (100000 + ipc)) (100000 * passo) * passo

/-- Source: DLR 29/2011/A [decreto] art. 193 (vigor 1900-01-01). The update takes effect automatically on 1 March of each year. -/
def dataActualizacao (ano : Nat) : Date := ⟨ano, 3, 1⟩

/-- Rounding is upwards: the updated fee is at least the exact one and less than one step above it. -/
theorem taxaActualizada_arredonda_para_cima (taxa ipc passo : Int) (hp : 0 < passo) :
    taxa * (100000 + ipc) ≤ taxaActualizada taxa ipc passo * 100000 ∧
    taxaActualizada taxa ipc passo * 100000 < taxa * (100000 + ipc) + 100000 * passo := by
  have hp' : 0 < 100000 * passo := by omega
  have a := ceilDiv_ge (taxa * (100000 + ipc)) (100000 * passo) hp'
  have b := ceilDiv_lt (taxa * (100000 + ipc)) (100000 * passo) hp'
  unfold taxaActualizada
  generalize ceilDiv (taxa * (100000 + ipc)) (100000 * passo) = q at *
  constructor
  · calc _ ≤ q * (100000 * passo) := a
      _ = q * passo * 100000 := by rw [Int.mul_assoc, Int.mul_comm passo 100000]
  · calc q * passo * 100000 = q * (100000 * passo) := by rw [Int.mul_assoc, Int.mul_comm passo 100000]
      _ < _ := b

/-- With a zero CPI and a step of one cent the fee is unchanged. -/
theorem taxaActualizada_ipc_zero (taxa : Int) : taxaActualizada taxa 0 1 = taxa := by
  unfold taxaActualizada ceilDiv
  have : (taxa * (100000 + 0) + 100000 * 1 - 1) / (100000 * 1) = taxa := by omega
  rw [this]; simp

/-! ## Art. 194 — Pagamento das taxas -/

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 1 n.º 2 (vigor 1900-01-01). A licensing request is
rejected outright without proof of payment, except a vistoria request, where proof may follow up to
10 working days after the payment slip is issued. -/
def requerimentoRejeitado (vistoria : Bool) (comprovativo : Option Date) (emissaoGuia hoje : Date) : Bool :=
  match comprovativo with
  | some _ => false
  | none => if vistoria then !onTime hoje (fimDiasUteis emissaoGuia 10) else true

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 3 (vigor 1900-01-01). Licensing fees have no exemptions and are due in full on transmission, renewal or extension, with no separate fee for annotation. -/
def taxaLicencaDevida (base : Cents) (_isencaoSubjectiva _isencaoObjectiva _averbamento : Bool) : Cents := base

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 5 (vigor 1900-01-01). The fee is not refundable when the service was not provided at the booked date and time for reasons attributable to the applicant; other cases are not regulated here. -/
def naoReembolsavel (servicoNaoPrestadoNaData : Bool) (razoesImputaveisRequerente : Bool) : Bool :=
  servicoNaoPrestadoNaData && razoesImputaveisRequerente

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 6 (vigor 1900-01-01). Last day to pay an overdue fee: the 8th business day after the registered-letter notification. -/
def prazoPagamentoDivida (notificacao : Date) : Date := fimDiasUteis notificacao 8

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 7 (vigor 1900-01-01). A certidão de dívida is extracted when the full amount is not paid by the deadline. -/
def extraiCertidao (devido pago : Cents) (dataPagamento : Option Date) (prazo : Date) : Bool :=
  match dataPagamento with
  | none => true
  | some d => decide (pago < devido) || !onTime d prazo

/-- Elements of the certidão (n.º 7 a) to f)). -/
structure ElementosCertidao where
  entidadeCredoraEResponsavel : Bool
  dataEmissao : Bool
  sujeitoPassivo : Bool
  naturezaEMotivo : Bool
  montantePorExtenso : Bool
  jurosMora : Bool

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 7 (vigor 1900-01-01). The certidão is valid as enforcement title with all six elements. -/
def certidaoCompleta (e : ElementosCertidao) : Bool :=
  e.entidadeCredoraEResponsavel && e.dataEmissao && e.sujeitoPassivo && e.naturezaEMotivo && e.montantePorExtenso && e.jurosMora

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 8 (vigor 1900-01-01). A complaint or appeal against the assessment does not suspend the payment deadline. -/
def prazoAposImpugnacao (prazo : Date) (_reclamou : Bool) : Date := prazo

/-- Without any proof of payment a plain licensing request is always rejected; a vistoria request
only after the 10 working days. -/
theorem requerimento_sem_prova :
    requerimentoRejeitado false none ⟨2025, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    requerimentoRejeitado true none ⟨2025, 1, 1⟩ ⟨2025, 1, 15⟩ = false ∧
    requerimentoRejeitado true none ⟨2025, 1, 1⟩ ⟨2025, 1, 16⟩ = true := by
  decide +kernel

/-- Eight working days after Monday 6 January 2025 end on Thursday 16 January; after 14 April, with
Good Friday and 25 April not counting, on 28 April. -/
theorem oito_dias_uteis : prazoPagamentoDivida ⟨2025, 1, 6⟩ = ⟨2025, 1, 16⟩ ∧
    prazoPagamentoDivida ⟨2025, 4, 14⟩ = ⟨2025, 4, 28⟩ := by
  decide +kernel

/-- Paying in full on the last day avoids the certidão; one cent short or one day late does not. -/
theorem certidao_fronteira :
    extraiCertidao 100 100 (some ⟨2025, 1, 16⟩) ⟨2025, 1, 16⟩ = false ∧
    extraiCertidao 100 99 (some ⟨2025, 1, 16⟩) ⟨2025, 1, 16⟩ = true ∧
    extraiCertidao 100 100 (some ⟨2025, 1, 17⟩) ⟨2025, 1, 16⟩ = true := by decide

/-! ## Art. 201 — Taxa de gestão regional de resíduos -/

inductive Operacao | incineracao | coIncineracao | aterro | tratamentoMecanicoBiologico | outra
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 1 (vigor 1900-01-01). Liable are operators carrying out incineration, co-incineration, landfill or mechanical-biological treatment. -/
def sujeitoTaxaGestao (o : Operacao) : Bool := o != .outra

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 1 (vigor 1900-01-01). The fee is due from the issue of the title (or its extension to the Azores), provided the licensed operation is running. -/
def taxaGestaoDevida (o : Operacao) (inicioTitulo hoje : Date) (emFuncionamento : Bool) : Bool :=
  sujeitoTaxaGestao o && onTime inicioTitulo hoje && emFuncionamento

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 2 n.º 3 (vigor 1900-01-01). Annual fee on the quantity managed: unit rate (cents per tonne) × kg, the recyclable fraction raised by 50 %; result in 1/2000 cent. -/
def taxaGestaoAnual (taxaPorTonelada : Nat) (kgNaoReciclavel kgReciclavel : Nat) : Nat :=
  taxaPorTonelada * (2 * kgNaoReciclavel + 3 * kgReciclavel)

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 5 (vigor 1900-01-01). Liquidation and electronic
notification by the end of May of the year following the one assessed, passed from a Sunday or
holiday. -/
def prazoLiquidacao (anoReferencia : Nat) : Date := passaFim ⟨anoReferencia + 1, 5, 31⟩

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 5 (vigor 1900-01-01). Notification is on time up to the end of May. -/
def liquidacaoAtempada (anoReferencia : Nat) (notificacao : Date) : Bool := onTime notificacao (prazoLiquidacao anoReferencia)

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 6 (vigor 1900-01-01). Fee assessed by indirect methods: payment within 30 days of notification. -/
def prazoIndireto (notificacao : Date) : Date := passaFim (notificacao.addDays 30)

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 7 (vigor 1900-01-01). Payment up to the end of the month after the liquidation. -/
def prazoGeral (liquidacao : Date) : Date := passaFim (endOfNextMonth liquidacao)

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 6 n.º 7 (vigor 1900-01-01). Payment deadline, with n.º 6 as special rule for indirect assessment (reading, see header); the liquidation and its notification are taken as the same day. -/
def prazoPagamento201 (indireto : Bool) (liquidacao : Date) : Date :=
  if indireto then prazoIndireto liquidacao else prazoGeral liquidacao

/-- The 50 % raise: the fee is at least the unraised one and at most 1.5 times it. -/
theorem taxaGestao_agravamento (r a b : Nat) :
    r * (2 * (a + b)) ≤ taxaGestaoAnual r a b ∧ taxaGestaoAnual r a b ≤ r * (3 * (a + b)) := by
  unfold taxaGestaoAnual
  constructor
  · exact Nat.mul_le_mul_left r (by omega)
  · exact Nat.mul_le_mul_left r (by omega)

/-- Liability starts with the title, not with the operation: a title not yet operating gives no fee. -/
theorem taxaGestao_exige_funcionamento (o : Operacao) (i h : Date) :
    taxaGestaoDevida o i h false = false := by simp [taxaGestaoDevida]

/-- N.º 6 and 7 give different dates for the same liquidation, in both directions. -/
theorem n6_n7_differ :
    prazoIndireto ⟨2025, 6, 1⟩ = ⟨2025, 7, 1⟩ ∧ prazoGeral ⟨2025, 6, 1⟩ = ⟨2025, 7, 31⟩ ∧
    prazoIndireto ⟨2025, 6, 30⟩ = ⟨2025, 7, 30⟩ ∧ prazoGeral ⟨2025, 6, 30⟩ = ⟨2025, 7, 31⟩ ∧
    prazoIndireto ⟨2025, 1, 31⟩ = ⟨2025, 3, 3⟩ ∧ prazoGeral ⟨2025, 1, 31⟩ = ⟨2025, 2, 28⟩ := by
  decide +kernel

/-! ## Art. 202 — Taxas aplicáveis a categorias específicas de embalagens -/

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 1 (vigor 1900-01-01). Operators introducing non-reusable packaging into consumption owe the fee; reusable packaging is not covered. -/
def sujeitoTaxaEmbalagem (naoReutilizavel : Bool) : Bool := naoReutilizavel

inductive DocumentoDeclaracao | iaba | iva
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). The fee is due on introduction into consumption, declared, assessed and paid with the IABA when it applies, otherwise with the IVA. -/
def documentoDaTaxa (iabaAplicavel : Bool) : DocumentoDeclaracao := if iabaAplicavel then .iaba else .iva

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 6 (vigor 1900-01-01). The collecting entity keeps 1 % of the revenue (truncated to the cent). -/
def retencaoCobranca (receita : Cents) : Cents := receita / 100

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 5 n.º 6 (vigor 1900-01-01). Amount transferred to the Region: revenue less the retention. -/
def montanteTransferido (receita : Cents) : Cents := receita - retencaoCobranca receita

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 5 (vigor 1900-01-01). Last day for the transfer:
the 30th working day after receipt. -/
def prazoTransferencia (recebimento : Date) : Date := fimDiasUteis recebimento 30

/-- Retention plus transfer is always the whole revenue, and the retention is at most 1 %. -/
theorem retencao_soma (r : Int) (_h : 0 ≤ r) :
    retencaoCobranca r + montanteTransferido r = r ∧ retencaoCobranca r * 100 ≤ r := by
  unfold montanteTransferido retencaoCobranca
  have := Int.ediv_add_emod r 100
  have := Int.emod_nonneg r (by decide : (100:Int) ≠ 0)
  have := Int.emod_lt_of_pos r (by decide : (0:Int) < 100)
  show (r / 100 + (r - r / 100) = r) ∧ (r / 100 * 100 ≤ r)
  constructor <;> omega

/-! ## Art. 203 — Taxas de regulação -/

inductive BaseRegulacao | habitantes | quantidade
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 2 (vigor 1900-01-01). Basis of the annual regulation fee: residents for urban solid waste, quantity managed for specific waste flows. -/
def baseRegulacao (residuosSolidosUrbanos : Bool) : BaseRegulacao := if residuosSolidosUrbanos then .habitantes else .quantidade

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 3 (vigor 1900-01-01). Due from the issue of the title or extension, whether or not the operation is running. -/
def taxaRegulacaoDevida (inicioTitulo hoje : Date) (_emFuncionamento : Bool) : Bool := onTime inicioTitulo hoje

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 5 (vigor 1900-01-01). Population-based fee: rate per resident × residents of the last census. -/
def taxaPorHabitantes (taxaPorHabitante : Cents) (habitantes : Nat) : Cents := taxaPorHabitante * habitantes

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 5 n.º 6 (vigor 1900-01-01). Instalments (month, amount): two equal ones in January and July, or on request a single one in January. -/
def prestacoes (total : Cents) (umaPrestacao : Bool) : List (Nat × Cents) :=
  if umaPrestacao then [(1, total)] else [(1, total - total / 2), (7, total / 2)]

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 5 (vigor 1900-01-01). Each instalment is paid within 30 days of notification. -/
def prazoPrestacao (notificacao : Date) : Date := passaFim (notificacao.addDays 30)

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 7 (vigor 1900-01-01). Quantity-based fee: liquidation and payment follow art. 201 n.º 4 to 7. -/
def prazoPagamentoRegulacaoQuantidade (indireto : Bool) (liquidacao : Date) : Date := prazoPagamento201 indireto liquidacao

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 9 (vigor 1900-01-01). Managers of up to 50 t (50 000 kg) per year, on request to ERSARA, get 50 % off the fee. -/
def taxaComBonificacao (taxa : Int) (kgAno : Nat) (pedido : Bool) : Int :=
  if pedido && decide (kgAno ≤ 50000) then taxa - taxa / 2 else taxa

/-- The instalments always add up to the total. -/
theorem prestacoes_soma (t : Int) (b : Bool) : ((prestacoes t b).map Prod.snd).foldl (· + ·) 0 = t := by
  unfold prestacoes; split <;> simp <;> omega

/-- Regulation fee vs management fee: with a title but no operation, 203 is due and 201 is not. -/
theorem regulacao_sem_funcionamento :
    taxaRegulacaoDevida ⟨2025, 1, 1⟩ ⟨2025, 6, 1⟩ false = true ∧
    taxaGestaoDevida .aterro ⟨2025, 1, 1⟩ ⟨2025, 6, 1⟩ false = false := by decide

/-- The discount applies exactly at 50 t and not above, and only on request. -/
theorem bonificacao_fronteira :
    taxaComBonificacao 1000 50000 true = 500 ∧ taxaComBonificacao 1000 50001 true = 1000 ∧
    taxaComBonificacao 1000 10 false = 1000 := by decide

/-- The discounted fee is never above the full fee and at least half of it (non-negative fees). -/
theorem bonificacao_limites (t : Int) (h : 0 ≤ t) (k : Nat) (p : Bool) :
    t / 2 ≤ taxaComBonificacao t k p ∧ taxaComBonificacao t k p ≤ t := by
  unfold taxaComBonificacao; split <;> omega

/-! ## Art. 206 — Tarifas para deposição de resíduos em aterros -/

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 2 (vigor 1900-01-01). Minimum years of post-closure maintenance and control costs to be covered: 30, or 5 for inert-waste landfills. -/
def anosMinimosPosEncerramento (aterroInertes : Bool) : Nat := if aterroInertes then 5 else 30

/-- Components of the cost the tariffs must cover (n.º 2). -/
structure CustosAterro where
  instalacao : Cents
  exploracao : Cents
  garantiaFinanceira : Cents
  encerramento : Cents
  posEncerramento : Cents

def CustosAterro.total (c : CustosAterro) : Cents :=
  c.instalacao + c.exploracao + c.garantiaFinanceira + c.encerramento + c.posEncerramento

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 2 (vigor 1900-01-01). Tariffs cover installation, operation, financial guarantee, closure and post-closure costs, the latter planned for at least the minimum years. -/
def tarifasCobremCustos (receitaPrevista : Cents) (c : CustosAterro) (anosPosEncerramento : Nat) (aterroInertes : Bool) : Bool :=
  decide (c.total ≤ receitaPrevista) && decide (anosMinimosPosEncerramento aterroInertes ≤ anosPosEncerramento)

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The tariff and its grounds are communicated to ERSARA up to
one month before it applies. -/
def comunicacaoTarifarioAtempada (comunicacao aplicacao : Date) : Bool :=
  onTime comunicacao (mesesAntes aplicacao 1)

theorem inertes_prazo_menor : anosMinimosPosEncerramento true < anosMinimosPosEncerramento false := by decide

/-- For a tariff that applies from 28 February, the last day is 28 January. -/
theorem tarifario_fronteira :
    comunicacaoTarifarioAtempada ⟨2025, 1, 28⟩ ⟨2025, 2, 28⟩ = true ∧
    comunicacaoTarifarioAtempada ⟨2025, 1, 31⟩ ⟨2025, 2, 28⟩ = false ∧
    comunicacaoTarifarioAtempada ⟨2025, 3, 1⟩ ⟨2025, 3, 31⟩ = false := by decide

/-! ## Art. 219 — Dever de informação e registos -/

/-- Source: DLR 29/2011/A [decreto] art. 219 n.º 1 (vigor 1900-01-01). Electronic records of transactions, complaints and accesses/anomalies are kept for five years from the record. -/
def conservadoAte (registo : Date) : Date := addYears registo 5

/-- Source: DLR 29/2011/A [decreto] art. 219 n.º 1 (vigor 1900-01-01). A record may be discarded only after the five years; the kept formats must be electronic. -/
def conservacaoCumprida (registo hoje : Date) (formatoElectronico : Bool) (aindaConservado : Bool) : Bool :=
  formatoElectronico && (aindaConservado || decide (conservadoAte registo < hoje))

/-- Source: DLR 29/2011/A [decreto] art. 219 n.º 2 (vigor 1900-01-01). Records are supplied electronically to ERSARA within five days of the request. -/
def entregaRegistosAtempada (pedido entrega : Date) : Bool :=
  onTime entrega (passaFim (pedido.addDays 5))

theorem conservacao_29_fevereiro : conservadoAte ⟨2024, 2, 29⟩ = ⟨2029, 2, 28⟩ := by decide

theorem entrega_fronteira :
    entregaRegistosAtempada ⟨2025, 1, 1⟩ ⟨2025, 1, 6⟩ = true ∧
    entregaRegistosAtempada ⟨2025, 1, 1⟩ ⟨2025, 1, 7⟩ = false := by
  decide +kernel

/-! ## Art. 221 — Autorização de acesso ao mercado regional -/

/-- Elements of the caderno de encargos (n.º 2 a) to j); k) "outros" is optional). -/
structure CadernoEncargos where
  modelos : Bool
  caracterizacaoEntidade : Bool
  recursos : Bool
  especificacoesPlataforma : Bool
  regulamento : Bool
  controloTransaccoes : Bool
  articulacaoFluxos : Bool
  planoPromocao : Bool
  minutaContrato : Bool
  propostaValidade : Bool

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 2 (vigor 1900-01-01). The request must come with the caderno containing items a) to j); g) is needed only "caso aplicável" (`fluxosAplicavel`). -/
def cadernoCompleto (c : CadernoEncargos) (fluxosAplicavel : Bool) : Bool :=
  c.modelos && c.caracterizacaoEntidade && c.recursos && c.especificacoesPlataforma && c.regulamento &&
    c.controloTransaccoes && (!fluxosAplicavel || c.articulacaoFluxos) && c.planoPromocao && c.minutaContrato &&
    c.propostaValidade

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 2 n.º 3 (vigor 1900-01-01). Last day for ERSARA's
decision: 60 working days after the request, plus the working days between the notification asking
for more elements and their delivery (`suspensao`). -/
def prazoDecisao (pedido : Date) (suspensao : Option (Date × Date)) : Date :=
  match suspensao with
  | none => fimDiasUteis pedido 60
  | some (notif, entrega) =>
    fimDiasUteis pedido (60 + uteisEntre calendario.biz notif.toDays entrega.toDays)

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 4 (vigor 1900-01-01). Outright rejection if the
elements requested are not delivered within 60 working days of the notification, or are
deficient. -/
def indeferidoLiminarmente (notificacao hoje : Date) (entrega : Option Date) (deficiente : Bool) : Bool :=
  match entrega with
  | none => !onTime hoje (fimDiasUteis notificacao 60)
  | some e => !onTime e (fimDiasUteis notificacao 60) || deficiente

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 5 (vigor 1900-01-01). Authorization depends on compliance with the diploma and on the adequacy of the model to the waste management plans (judgment, Bool). -/
def autorizacaoConcedivel (cumpreDiploma modeloAdequado : Bool) : Bool := cumpreDiploma && modeloAdequado

theorem decisao_sem_suspensao_e_com_suspensao :
    prazoDecisao ⟨2025, 1, 1⟩ none = ⟨2025, 3, 26⟩ ∧
    prazoDecisao ⟨2025, 1, 1⟩ (some (⟨2025, 1, 10⟩, ⟨2025, 1, 20⟩)) = ⟨2025, 4, 3⟩ := by
  decide +kernel

theorem indeferimento_fronteira :
    indeferidoLiminarmente ⟨2025, 1, 1⟩ ⟨2025, 3, 27⟩ (some ⟨2025, 3, 26⟩) false = false ∧
    indeferidoLiminarmente ⟨2025, 1, 1⟩ ⟨2025, 3, 27⟩ (some ⟨2025, 3, 27⟩) false = true ∧
    indeferidoLiminarmente ⟨2025, 1, 1⟩ ⟨2025, 1, 2⟩ (some ⟨2025, 1, 2⟩) true = true ∧
    indeferidoLiminarmente ⟨2025, 1, 1⟩ ⟨2025, 3, 27⟩ none false = true := by
  decide +kernel

/-! ## Art. 222 — Validade e renovação da autorização -/

inductive LeituraRenovacao | antecedenciaMinima | janela
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 2 (vigor 1900-01-01). Renewal request timing: at least 120 days before expiry, or at any time in the 120 days before expiry, according to the reading. -/
def renovacaoAtempada (l : LeituraRenovacao) (pedido termo : Date) : Bool :=
  match l with
  | .antecedenciaMinima => onTime (pedido.addDays 120) termo
  | .janela => onTime (pedido.addDays 0) termo && onTime (Date.ofDays (termo.toDays - 120)) pedido

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 3 n.º 4 (vigor 1900-01-01). A change to the platform needs a renewal request; ERSARA may require a new authorization request if the result is substantially different (judgment, Bool). -/
def exigeNovoPedido (alteracaoPedida : Bool) (substancialmenteDiferente : Bool) : Bool := alteracaoPedida && substancialmenteDiferente

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 5 (vigor 1900-01-01). Revocable at any time on breach of the terms or when a requirement of the diploma stops being met. -/
def revogavel (incumprimentoTermos requisitoDeixouDeSeVerificar : Bool) : Bool := incumprimentoTermos || requisitoDeixouDeSeVerificar

theorem leituras_222_diferem :
    renovacaoAtempada .antecedenciaMinima ⟨2025, 6, 1⟩ ⟨2025, 12, 31⟩ = true ∧
    renovacaoAtempada .janela ⟨2025, 6, 1⟩ ⟨2025, 12, 31⟩ = false ∧
    renovacaoAtempada .antecedenciaMinima ⟨2025, 11, 1⟩ ⟨2025, 12, 31⟩ = false ∧
    renovacaoAtempada .janela ⟨2025, 11, 1⟩ ⟨2025, 12, 31⟩ = true := by decide

/-! ## Art. 223 — Transmissão -/

inductive EstadoTransmissao | pendente | deferido | indeferido
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 223 n.º 1 n.º 2 (vigor 1900-01-01). The authorization is transmissible if the platform keeps working as authorized; the joint request needs the declaration a) and the identification b). -/
def transmissaoAdmissivel (plataformaContinua requerimentoConjunto declaracao identificacao : Bool) : Bool :=
  plataformaContinua && requerimentoConjunto && declaracao && identificacao

/-- Source: DLR 29/2011/A [decreto] art. 223 n.º 3 n.º 4 (vigor 1900-01-01). ERSARA decides within
15 working days of the joint request; silence after that is deferral. -/
def estadoTransmissao (requerimento hoje : Date) (decisao : Option Bool) : EstadoTransmissao :=
  match decisao with
  | some true => .deferido
  | some false => .indeferido
  | none => if onTime hoje (fimDiasUteis requerimento 15) then .pendente else .deferido

theorem silencio_defere :
    estadoTransmissao ⟨2025, 1, 1⟩ ⟨2025, 1, 22⟩ none = .pendente ∧
    estadoTransmissao ⟨2025, 1, 1⟩ ⟨2025, 1, 23⟩ none = .deferido := by
  decide +kernel

/-- Silence never produces a refusal. -/
theorem silencio_nunca_indefere (r h : Date) : estadoTransmissao r h none ≠ .indeferido := by
  simp only [estadoTransmissao]
  split <;> simp

/-! ## Art. 226 — Mecanismos de incentivo administrativo -/

/-- Source: DLR 29/2011/A [decreto] art. 226 n.º 1 (vigor 1900-01-01). A user of an authorized platform may be dispensed from licensing non-hazardous recovery if the platform manager certifies normas, operações, características/quantidade and ambiental/health safeguards. -/
def dispensaPossivel (residuoNaoPerigoso aderiuPlataformaAutorizada normas operacoes caracteristicas salvaguardas : Bool) : Bool :=
  residuoNaoPerigoso && aderiuPlataformaAutorizada && normas && operacoes && caracteristicas && salvaguardas

/-- Source: DLR 29/2011/A [decreto] art. 226 n.º 2 (vigor 1900-01-01). ERSARA tells the environmental authority within 5 days (from acceptance). -/
def comunicacaoAutoridadeAtempada (aceitacao comunicacao : Date) : Bool :=
  onTime comunicacao (passaFim (aceitacao.addDays 5))

theorem dispensa_exclui_perigosos (a b c d : Bool) :
    dispensaPossivel false true a b c d = false := by simp [dispensaPossivel]

/-! ## Art. 227 — Fiscalização e inspecção -/

/-- Source: DLR 29/2011/A [decreto] art. 227 n.º 5 (vigor 1900-01-01). Authorities that learn of facts pointing to a contra-ordenação must report to the competent inspectorate within 10 days. -/
def noticiaAtempada (conhecimento noticia : Date) : Bool :=
  onTime noticia (passaFim (conhecimento.addDays 10))

theorem noticia_fronteira :
    noticiaAtempada ⟨2025, 1, 1⟩ ⟨2025, 1, 11⟩ = true ∧
    noticiaAtempada ⟨2025, 1, 1⟩ ⟨2025, 1, 12⟩ = false ∧
    noticiaAtempada ⟨2025, 1, 2⟩ ⟨2025, 1, 13⟩ = true := by
  decide +kernel

end Law.Acts.DLR_29_2011_A.P004
