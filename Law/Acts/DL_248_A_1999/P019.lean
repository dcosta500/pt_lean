import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# DL 248-A/1999 (batch 019): motorway concession bases — goods, term, shareholders, works

## Articles formalized
Fifteen, all in the annex (bases da concessão): VII, IX, XI, XII, XIII, XIV, XV, XXIII, XXV (n.º 3
and 4), XXVII, XXX, XXXI, XXXII, XXXIII, XXXIV. Triaged (1): base I (definitions).

## Units and time
* Money is in cents (`Cents`); the rate 6,08 % is milli-percent (`6080`).
* The periods of the bases «contam-se em dias ou meses seguidos de calendário, salvo quando
  contenham a indicação de dias úteis, caso em que apenas se contam os dias em que os serviços da
  Administração Pública se encontrem abertos ao público em Lisboa» (base LXXXVI-A). The base does
  not say what happens to an end on a closed day, so CC arts. 279 e) and 296 apply: the end of a
  period for an act, and a fixed last day, move off a Sunday or a holiday (`fimPrazo`; bases VII,
  XIV, XV, XXIII, XXV and XXVII n.º 1). Other reading: base LXXXVI-A is the whole rule, and no end
  moves. Durations, notices in advance and the term of the concession do not move.
* Calendar periods in days are counted on `Law.Date` via `addDays`; months and years use
  `Law.Civil.GeralObrigacoes.addMonths` / `addYears` (art. 279 c) CC). Periods in "dias úteis" and the day-by-day
  approval periods of bases XXVII and XXX are counted on a day index (`Nat`, day 0 = the triggering
  event). For "dias úteis" the index is that of the days on which the services are open in Lisboa,
  so neither the municipal holiday nor a "tolerância de ponto" counts.
  An index has no dates, so a moved end is not seen on it. The periods to refuse in calendar days
  (bases XII n.º 3, XIV n.º 1, XXX n.º 1 and XXXI n.º 2) then give the tacit approval too early when
  the last day is a Sunday or a holiday: the refusal would still be in time on the next working day.
* Tacit authorisations ("consideram-se tacitamente concedidas se não forem recusadas, por escrito,
  no prazo de N dias") use one helper `tacita`: granted after day N with no written refusal on or
  before it. On day N the grantor can still refuse.
* Judgments ("comprovadamente tenham perdido função económica", "no entender do Concedente", "infundadamente
  recusado", "imputável ao Concedente") are `Bool` inputs.

## Readings chosen
* Base VII n.º 8: "os últimos cinco anos de duração da Concessão" start at the 25th anniversary of the signature
  (term of base IX n.º 1); if the term is extended under base IX n.º 3 the window would move, which is left to the
  caller (`ultimosCincoAnosDesde` takes the start date).
* Base IX n.º 3: the "valor atualizado líquido, a dezembro de 2012, à taxa de 6,08 %" of the amounts received is an
  input already discounted (the cash-flow series is outside the text). The extension lasts the days strictly needed
  (input), capped at the third anniversary after the 30-year term (`fimConcessao`, cap via `minDate`).
* Base IX n.º 11 b) refers to n.os "4, 5, 9 e 10"; n.º 10 (recourse to arbitration) seems an odd target once the
  arbitration has been decided, but it changes no computable rule (note, not a finding).
* Base XI: "acções necessárias para assegurar o domínio" = a sale after which the members no longer dominate
  (`retemDominio = false`). During the lock-up (n.os 2 and 3) a sale to a third party is void even if authorised:
  n.º 3 gives no authorisation escape for third parties (`lockup_terceiro_nulo`).
* Base XI n.º 2, XIII n.º 1 and XIV n.º 4: "até três anos após a data de entrada em serviço do último Lanço" =
  on or before `addYears ultimoLanco 3`.
* Base XIII n.º 2 states no sanction of nullity (n.º 1 does); `alteracaoParassocialValida` says only whether the
  required authorisation exists.
* Base XXIII n.os 4 and 5: the right arises if the delay before works start exceeds 45 days, or if some delay occurs
  after works start and the total (pre-start days included, n.º 5) exceeds 15 days. Consequence
  (`xxiii_cliff_primeiro_dia_apos_inicio`): 16 to 45 pre-start days give no right, but then a single day of delay
  after start does. This is the evident design of n.º 5 (note, not a finding).
* Base XXV n.º 3 b): "a contar da data referida na alínea anterior" can mean the Data de
  Assinatura (named in a)) or the start-of-works date limit of a). Both readings are encoded
  (`LeituraXXV`); they differ by 22 months and both stay within the 80-month limit of c)
  (`xxv_leituras_diferem`, `xxv_leituras_compativeis_c`). The two theorems compare the months
  counted from the signature, before any end moves; the dates are in `limitePrimeiroLanco`.
* Base XXX n.º 2: on a restart, the 60 days run again from the reply to the request; on a suspension, the days
  between request and reply are added. A request after day 60 has no effect (approval already tacit). Consequence
  (`xxx_pedido_cedo_custa_mais`): a request on day 20 delays approval by 20 days more than one on day 21. Intended
  design (note).
* Base XXXIII n.º 1: "a partir do terceiro ano após o TMDA ter atingido" = from calendar year `Y + 3`, where `Y` is the
  year the threshold was reached. "Atingido" = TMDA ≥ threshold.
* Base XXXIII n.º 10: "nível de serviço C até um TMDA de 60 000 … e de um nível de serviço D a partir daqueles
  limiares": at exactly the threshold both phrases apply; we take D from the threshold ("a partir de"). The 4-lane
  ceiling equals the 6-lane widening trigger (`xxxiii_teto4_igual_gatilho6`), an observation only.

## Findings
None.

## Left out
Base XXV n.º 1 table of lanço dates ("ver documento original"; data gap, the rest of the base is formalized). Base VII
n.os 1 to 4 (domain classification). Base IX n.º 6 contents of the information and n.º 7 (reasonable period). Base XV
a), d), e), g) (immediate information, judgment) and n.os 2 and 3. Base XXX n.º 4 and 7. Base XXXI n.os 3 and 4. Base
XXXIII n.os 3 to 9 (procurement procedure). Base XXXIV n.os 1 to 4, 6 and 7 (qualitative duties).
-/

namespace Law.Acts.DL_248_A_1999.P019
open Law Law.Date Law.Civil.GeralObrigacoes
open Law.Prazos (pt ccEnd ccOpen roll)

/-! ## Helpers -/

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate; split
  · assumption
  · show b.key ≤ b.key; exact Nat.le_refl _

/-- Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). The last day of a period for an
act: a Sunday or a holiday passes to the next open day. -/
def fimPrazo (d : Date) : Date := ofDays (roll (ccOpen pt) d.toDays)

/-- Tacit authorisation: granted after day `prazo` (of whatever kind) from the request, if no
written refusal was given on or before that day. `recusa` is the day of the written refusal, if
any. -/
def tacita (prazo : Nat) (recusa : Option Nat) (decorridos : Nat) : Bool :=
  decide (prazo < decorridos) &&
    match recusa with
    | none => true
    | some r => decide (prazo < r)

/-- An authorisation exists when granted expressly or tacitly. -/
def autorizado (expressa : Bool) (prazo : Nat) (recusa : Option Nat) (decorridos : Nat) : Bool :=
  expressa || tacita prazo recusa decorridos

theorem tacita_recusa_tempestiva_impede (prazo r d : Nat) (h : r ≤ prazo) :
    tacita prazo (some r) d = false := by
  unfold tacita; simp; omega

/-- In a period of 30 days: nothing is granted on day 30, on which a refusal still counts, and
silence grants on day 31. -/
example :
    tacita 30 none 30 = false ∧ tacita 30 none 31 = true ∧ tacita 30 (some 30) 31 = false := by
  decide

/-! ## Base VII — goods of the concession -/

/-- Source: DL 248-A/1999 [anexo] art. Base VII n.º 6 (vigor 2015-06-19). Movable goods may be alienated only with
immediate replacement by goods of identical or better condition, unless they demonstrably lost economic function. -/
def alienacaoMovelPermitida (substituicaoImediataEquivalente perdeuFuncaoEconomica : Bool) : Bool :=
  substituicaoImediataEquivalente || perdeuFuncaoEconomica

/-- Source: DL 248-A/1999 [anexo] art. Base VII n.º 8 (vigor 2015-06-19). Start of the last five years of the
30-year term (25th anniversary of the signature). -/
def ultimosCincoAnosDesde (assinatura : Date) : Date := addYears assinatura 25

/-- Source: DL 248-A/1999 [anexo] art. Base VII n.º 7 (vigor 2015-06-19); Base VII n.º 8 (vigor 2015-06-19).
Communication of a deal under n.º 6 is timely: within 30 days after the deal, except in the last five years, when it
must precede the deal by at least 30 days. -/
def comunicacaoTempestiva (inicioUltimos5 negocio comunicacao : Date) : Bool :=
  if inicioUltimos5 ≤ negocio then decide (comunicacao.toDays + 30 ≤ negocio.toDays)
  else decide (comunicacao.toDays ≤ ccEnd pt negocio.toDays 30)

/-- A deal of 1 May 2026: day 30 is Sunday 31 May. -/
example : comunicacaoTempestiva ⟨2040, 1, 1⟩ ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ = true ∧
    comunicacaoTempestiva ⟨2040, 1, 1⟩ ⟨2026, 5, 1⟩ ⟨2026, 6, 2⟩ = false := by decide +kernel

/-- Source: DL 248-A/1999 [anexo] art. Base VII n.º 8 (vigor 2015-06-19). The concedente's reasoned opposition
is timely if made within 10 days after receipt of the communication. -/
def oposicaoTempestiva (rececao oposicao : Date) : Bool :=
  decide (rececao.toDays ≤ oposicao.toDays) && decide (oposicao.toDays ≤ ccEnd pt rececao.toDays 10)

/-- A communication received on 26 March 2026: day 10 is Easter Sunday, and the opposition may still
come on 6 April. -/
example : oposicaoTempestiva ⟨2026, 3, 26⟩ ⟨2026, 4, 6⟩ = true ∧
    oposicaoTempestiva ⟨2026, 3, 26⟩ ⟨2026, 4, 7⟩ = false := by decide +kernel

/-- In the last five years, a communication made after the deal is never timely; before, it is. -/
theorem vii_regimes_opostos (i n c : Date) (hc : n.toDays < c.toDays)
    (hc' : c.toDays ≤ ccEnd pt n.toDays 30) :
    comunicacaoTempestiva i n c = !decide (i ≤ n) := by
  unfold comunicacaoTempestiva; split <;> simp_all <;> omega

/-! ## Base IX — term of the concession and its extension -/

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 1 (vigor 2015-06-19). The term (30 years) ends at 24h of the
thirtieth anniversary of the signature. -/
def termoBase (assinatura : Date) : Date := addYears assinatura 30

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 3 (vigor 2015-06-19). Target amount, in cents
(27 519 194,25 €). -/
def montanteAlvo : Cents := 2751919425

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 3 (vigor 2015-06-19). Discount rate for the NPV, 6,08 %
(milli-percent), reference date December 2012. -/
def taxaAtualizacao : Rate := 6080

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 3 (vigor 2015-06-19). The term is extended when the NPV (at
December 2012, 6,08 %) of the amounts received under base LXV-C n.º 3 plus the benefits of base XVIII-A falls short
of 27 519 194,25 € plus the benefits granted under base LXV-BC. All inputs already discounted. -/
def haProrrogacao (vRecebido vBeneficiosXVIIIA vBeneficiosLXVBC : Cents) : Bool :=
  decide (vRecebido + vBeneficiosXVIIIA < montanteAlvo + vBeneficiosLXVBC)

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 3 (vigor 2015-06-19); Base IX n.º 4 (vigor 2015-06-19). Amount
still to recover at the end of the base term (0 if none). -/
def valorARecuperar (vRecebido vBeneficiosXVIIIA vBeneficiosLXVBC : Cents) : Cents :=
  max 0 (montanteAlvo + vBeneficiosLXVBC - (vRecebido + vBeneficiosXVIIIA))

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 4 (vigor 2015-06-19). During the extension the concessionária
receives 80 % of the net toll revenues (exact, units of 10⁻⁵ cent). -/
def quotaReceitasProrrogacao (receitasLiquidas : Cents) : Int := scaled receitasLiquidas 80000

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 4 (vigor 2015-06-19). Maximum extension, in years. -/
def maxProrrogacaoAnos : Nat := 3

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 4 (vigor 2015-06-19). Latest possible end: base term plus the
maximum extension of three years. -/
def tetoConcessao (assinatura : Date) : Date := addYears assinatura (30 + maxProrrogacaoAnos)

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 4 (vigor 2015-06-19); Base IX n.º 9 (vigor 2015-06-19). End of
the concession: the base term, or, if extended, the day the amount is recovered (`diasNecessarios` after the base
term), but never later than the third anniversary after the base term. -/
def fimConcessao (assinatura : Date) (prorroga : Bool) (diasNecessarios : Nat) : Date :=
  if prorroga then minDate (addDays (termoBase assinatura) diasNecessarios) (tetoConcessao assinatura)
  else termoBase assinatura

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 5 (vigor 2015-06-19). No payment by the concedente during the
extension. -/
def pagamentoConcedente (emProrrogacao : Bool) (devido : Cents) : Cents :=
  if emProrrogacao then 0 else devido

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 6 (vigor 2015-06-19). The extension information is due at least
180 days before the base term. -/
def informacaoTempestiva (assinatura submissao : Date) : Bool :=
  decide (submissao.toDays + 180 ≤ (termoBase assinatura).toDays)

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 10 (vigor 2015-06-19). The concedente must go to arbitration when
the information concluded for an extension, the parties dispute it, and 45 days from receipt passed unresolved. -/
def recursoArbitragem (concluiuProrrogacao disputa resolvida : Bool) (diasDesdeRececao : Nat) : Bool :=
  concluiuProrrogacao && disputa && !resolvida && decide (45 ≤ diasDesdeRececao)

/-- Source: DL 248-A/1999 [anexo] art. Base IX n.º 11 (vigor 2015-06-19). Pending arbitration, the term runs until
the arbitral decision, capped at the maximum of n.º 4. -/
def fimPendenteArbitragem (assinatura decisao : Date) : Date :=
  minDate decisao (tetoConcessao assinatura)

/-- Whatever the inputs, the concession never runs past 33 years from the signature when extended. -/
theorem ix_extensao_limitada (s : Date) (d : Nat) :
    fimConcessao s true d ≤ tetoConcessao s := by
  rw [fimConcessao, if_pos rfl]; exact minDate_le_right _ _

/-- Extension happens exactly when something is left to recover. -/
theorem ix_prorroga_iff_resto (a b c : Cents) :
    haProrrogacao a b c = true ↔ 0 < valorARecuperar a b c := by
  unfold haProrrogacao valorARecuperar montanteAlvo; simp only [Cents] at *; simp; omega

/-! ## Base XI — shareholder structure -/

/-- Source: DL 248-A/1999 [anexo] art. Base XI n.º 2 (vigor 1900-01-01). Lock-up: up to three years after the
last lanço enters service. -/
def emLockup (ultimoLanco d : Date) : Bool := decide (d ≤ addYears ultimoLanco 3)

/-- A share sale by a member of the Agrupamento. -/
structure Alienacao where
  adquirenteMembro : Bool
  /-- buyer is in a relation of domínio with the members -/
  adquirenteEmDominio : Bool
  /-- after the sale the members still dominate the concessionária -/
  retemDominio : Bool
  autorizada : Bool

/-- Source: DL 248-A/1999 [anexo] art. Base XI n.º 1 (vigor 1900-01-01); Base XI n.º 3 (vigor 1900-01-01); Base XI
n.º 4 (vigor 1900-01-01). Validity of a share sale: during the lock-up, only to members and with prior authorisation
(sales to third parties void); afterwards, a sale to a non-dominated third party of shares needed for domínio is void
unless authorised under n.º 1. -/
def alienacaoValida (lockup : Bool) (a : Alienacao) : Bool :=
  if lockup then a.adquirenteMembro && a.autorizada
  else if !a.adquirenteMembro && !a.adquirenteEmDominio && !a.retemDominio then a.autorizada
  else true

/-- Source: DL 248-A/1999 [anexo] art. Base XI n.º 5 (vigor 1900-01-01). Tacit authorisation period, in business
days. -/
def prazoTacitoXI : Nat := 20

theorem lockup_terceiro_nulo (a : Alienacao) (h : a.adquirenteMembro = false) :
    alienacaoValida true a = false := by
  simp [alienacaoValida, h]

/-! ## Base XII — capital -/

/-- Source: DL 248-A/1999 [anexo] art. Base XII n.º 1 (vigor 1900-01-01). Share capital, in cents
(56 200 000 €). -/
def capitalSocial : Cents := 5620000000

/-- Source: DL 248-A/1999 [anexo] art. Base XII n.º 3 (vigor 1900-01-01). A capital reduction requires prior
consent, express or tacit (no written refusal within 60 days). -/
def reducaoCapitalPermitida (consentimentoExpresso : Bool) (recusa : Option Nat) (diasDecorridos : Nat) : Bool :=
  autorizado consentimentoExpresso 60 recusa diasDecorridos

/-! ## Base XIII — statutes and shareholders' agreement -/

/-- Source: DL 248-A/1999 [anexo] art. Base XIII n.º 1 (vigor 2015-06-19); Base XIII n.º 3 (vigor 2015-06-19).
Statute amendments during the lock-up are void without prior authorisation (express, or tacit after 20 business
days). -/
def alteracaoEstatutosValida (lockup expressa : Bool) (recusa : Option Nat) (diasUteis : Nat) : Bool :=
  !lockup || autorizado expressa 20 recusa diasUteis

/-- Source: DL 248-A/1999 [anexo] art. Base XIII n.º 2 (vigor 2015-06-19); Base XIII n.º 3 (vigor 2015-06-19).
Amendments to the shareholders' agreement touching the domínio mechanisms need prior authorisation during the
lock-up. -/
def alteracaoParassocialValida (lockup tocaDominio expressa : Bool) (recusa : Option Nat) (diasUteis : Nat) :
    Bool :=
  !(lockup && tocaDominio) || autorizado expressa 20 recusa diasUteis

/-! ## Base XIV — encumbrance of shares -/

/-- Source: DL 248-A/1999 [anexo] art. Base XIV n.º 1 (vigor 2015-06-19); Base XIV n.º 2 (vigor 2015-06-19); Base
XIV n.º 4 (vigor 2015-06-19). Validity of an encumbrance of members' shares: while the base applies (lock-up), it
needs authorisation (tacit after 60 days) unless in favour of the financing banks. -/
def oneracaoValida (lockup aFavorBancos expressa : Bool) (recusa : Option Nat) (dias : Nat) : Bool :=
  !lockup || aFavorBancos || autorizado expressa 60 recusa dias

/-- Source: DL 248-A/1999 [anexo] art. Base XIV n.º 2 (vigor 2015-06-19). Encumbrances for the banks must be
communicated within 30 days. -/
def comunicacaoOneracaoTempestiva (oneracao comunicacao : Date) : Bool :=
  decide (comunicacao.toDays ≤ ccEnd pt oneracao.toDays 30)

/-- Encumbered on 1 May 2026: day 30 is Sunday 31 May. -/
example : comunicacaoOneracaoTempestiva ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ = true ∧
    comunicacaoOneracaoTempestiva ⟨2026, 5, 1⟩ ⟨2026, 6, 2⟩ = false := by decide +kernel

/-! ## Base XV — information duties -/

/-- Source: DL 248-A/1999 [anexo] art. Base XV n.º 1 b) (vigor 2015-06-19). Audited half-year report due by
30 September. -/
def prazoRelatorioSemestral (ano : Nat) : Date := fimPrazo ⟨ano, 9, 30⟩

/-- Source: DL 248-A/1999 [anexo] art. Base XV n.º 1 c) (vigor 2015-06-19). Accounts for the previous year due by
31 May. -/
def prazoContas (ano : Nat) : Date := fimPrazo ⟨ano, 5, 31⟩

/-- Last day of quarter `q` (1–4) of year `ano`. -/
def fimTrimestre (ano q : Nat) : Date :=
  match q with
  | 1 => ⟨ano, 3, 31⟩
  | 2 => ⟨ano, 6, 30⟩
  | 3 => ⟨ano, 9, 30⟩
  | _ => ⟨ano, 12, 31⟩

/-- Source: DL 248-A/1999 [anexo] art. Base XV n.º 1 f) (vigor 2015-06-19). Traffic report due within 30 days of
the end of each quarter. -/
def prazoTrafego (ano q : Nat) : Date := fimPrazo (addDays (fimTrimestre ano q) 30)

/-- Source: DL 248-A/1999 [anexo] art. Base XV n.º 1 h) (vigor 2015-06-19). Financial-condition information due
within three months after each calendar half-year (`s` = 1 or 2). -/
def prazoInfoFinanceira (ano s : Nat) : Date :=
  fimPrazo (addMonths (if s = 1 then ⟨ano, 6, 30⟩ else ⟨ano, 12, 31⟩) 3)

/-- Source: DL 248-A/1999 [anexo] art. Base XV n.º 1 i) (vigor 2015-06-19). Annual activity report due in the first
quarter. -/
def prazoRelatorioAnual (ano : Nat) : Date := fimPrazo ⟨ano, 3, 31⟩

/-- 31 May 2026, 30 July 2028, 30 September 2029 and 31 March 2030 are Sundays. -/
example : prazoContas 2026 = ⟨2026, 6, 1⟩ ∧ prazoTrafego 2028 2 = ⟨2028, 7, 31⟩ ∧
    prazoInfoFinanceira 2029 1 = ⟨2029, 10, 1⟩ ∧ prazoRelatorioSemestral 2029 = ⟨2029, 10, 1⟩ ∧
    prazoRelatorioAnual 2030 = ⟨2030, 4, 1⟩ := by
  decide +kernel

/-- The b) report and the h) information for the first half-year share the 30 September deadline; for the second
half, h) is due 31 March, the same day as the i) report. -/
theorem xv_prazos_coincidem :
    prazoInfoFinanceira 2025 1 = prazoRelatorioSemestral 2025 ∧
    prazoInfoFinanceira 2025 2 = prazoRelatorioAnual 2026 := by decide +kernel

/-! ## Base XXIII — expropriations -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXIII n.º 3 (vigor 2015-06-19). Expropriated property is to be
delivered within 180 days of the parcel plans' presentation. -/
def prazoEntrega (plantas : Date) : Date := fimPrazo (addDays plantas 180)

/-- Plans presented on 30 June 2026: day 180 is Sunday 27 December. -/
example : prazoEntrega ⟨2026, 6, 30⟩ = ⟨2026, 12, 28⟩ := by decide +kernel

/-- Source: DL 248-A/1999 [anexo] art. Base XXIII n.º 4 (vigor 2015-06-19); Base XXIII n.º 5 (vigor 2015-06-19).
Right to financial rebalancing for a delivery delay not imputable to the concessionária that prevents works:
more than 45 days before works start, or, once delay occurs after works start, more than 15 days in all (consecutive
or not), counting the pre-start days. -/
def direitoReequilibrioXXIII (imputavelConcessionaria impedeObras : Bool) (diasAntes diasDepois : Nat) : Bool :=
  !imputavelConcessionaria && impedeObras &&
    (decide (45 < diasAntes) || (decide (0 < diasDepois) && decide (15 < diasAntes + diasDepois)))

theorem xxiii_cliff_primeiro_dia_apos_inicio :
    direitoReequilibrioXXIII false true 40 0 = false ∧ direitoReequilibrioXXIII false true 40 1 = true := by
  decide

/-! ## Base XXV — execution programme -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 a) (vigor 2015-06-19). Works on the first lanço start within
22 months of the signature. -/
def limiteInicioObras (assinatura : Date) : Date := fimPrazo (addMonths assinatura 22)

/-- 22 months after this signature is a Sunday. -/
example : limiteInicioObras ⟨2026, 1, 7⟩ = ⟨2027, 11, 8⟩ := by decide +kernel

/-- The two readings of "a contar da data referida na alínea anterior" in n.º 3 b). -/
inductive LeituraXXV | assinatura | limiteInicioObras
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 b) (vigor 2015-06-19). Months from the signature to the
deadline for the first lanço to enter service (43 months from the date referred to in a)), before
any end moves. -/
def mesesPrimeiroLanco : LeituraXXV → Nat
  | .assinatura => 43
  | .limiteInicioObras => 22 + 43

/-- Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 c) (vigor 2015-06-19). Months from the signature by which all
motorways must be in service. -/
def mesesTotalidade : Nat := 80

/-- Deadline for the first lanço. In the second reading the 43 months start on the limit of a),
which may already have moved.

Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 b) (vigor 2015-06-19); DL 47344/1966 [anexo] art.
279 e) (vigor 1900-01-01). -/
def limitePrimeiroLanco (l : LeituraXXV) (assinatura : Date) : Date :=
  match l with
  | .assinatura => fimPrazo (addMonths assinatura 43)
  | .limiteInicioObras => fimPrazo (addMonths (limiteInicioObras assinatura) 43)

/-- Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 c) (vigor 2015-06-19). Deadline for all motorways. -/
def limiteTotalidade (assinatura : Date) : Date := fimPrazo (addMonths assinatura mesesTotalidade)

/-- Signatures for which the end of the months is a Sunday. -/
example : limitePrimeiroLanco .assinatura ⟨2026, 1, 5⟩ = ⟨2029, 8, 6⟩ ∧
    limitePrimeiroLanco .limiteInicioObras ⟨2026, 1, 8⟩ = ⟨2031, 6, 9⟩ ∧
    limiteTotalidade ⟨2026, 1, 5⟩ = ⟨2032, 9, 6⟩ := by decide +kernel

/-- Signed on 7 January 2026: a) ends on 8 November 2027, already moved, and 43 months later is
Sunday, 8 June 2031. -/
example : limitePrimeiroLanco .limiteInicioObras ⟨2026, 1, 7⟩ = ⟨2031, 6, 9⟩ := by decide +kernel

/-- Source: DL 248-A/1999 [anexo] art. Base XXV n.º 3 (vigor 2015-06-19); Base XXV n.º 4 (vigor 2015-06-19). The
concessionária is in breach of a deadline only if the date is passed and the delay is not imputable to the concedente
(including its unilateral modifications). -/
def incumprimentoPrazo (limite efetiva : Date) (imputavelConcedente : Bool) : Bool :=
  decide (limite < efetiva) && !imputavelConcedente

/-- In months from the signature, before any end moves. -/
theorem xxv_leituras_compativeis_c (l : LeituraXXV) : mesesPrimeiroLanco l ≤ mesesTotalidade := by
  cases l <;> decide

/-- In months from the signature, before any end moves. -/
theorem xxv_leituras_diferem :
    mesesPrimeiroLanco .limiteInicioObras = mesesPrimeiroLanco .assinatura + 22 := rfl

/-! ## Base XXVII — programme of studies -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXVII n.º 1 (vigor 2010-05-06). The programme of studies is submitted
within 30 days of the signature. -/
def prazoProgramaEstudos (assinatura : Date) : Date := fimPrazo (addDays assinatura 30)

/-- Signed on 1 May 2026: day 30 is Sunday 31 May. -/
example : prazoProgramaEstudos ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 248-A/1999 [anexo] art. Base XXVII n.º 3 (vigor 2010-05-06). Last business day
(from delivery) of the period: 30 business days, plus the business days suspended by clarification
requests. Without a decision, the programme is tacitly approved after it. -/
def diaAprovacaoTacitaXXVII (diasSuspensos : Nat) : Nat := 30 + diasSuspensos

/-! ## Base XXX — approval of studies and projects -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXX n.º 1 (vigor 2015-06-19); Base XXX n.º 2 (vigor 2015-06-19); Base
XXX n.º 3 (vigor 2015-06-19).

Last day of the period, after which silence approves, counted from the start (presentation, or for
estudos prévios receipt of the MAOTE opinion). `pedido = some (p, r)`: request for corrections on
day `p`, answered on day `r ≥ p`. A request within 20 days restarts the 60 days from the answer; a
later one suspends them. -/
def diaAprovacaoTacitaXXX (pedido : Option (Nat × Nat)) : Nat :=
  match pedido with
  | none => 60
  | some (p, r) =>
    if 60 ≤ p then 60
    else if p ≤ 20 then r + 60
    else 60 + (r - p)

/-- Source: DL 248-A/1999 [anexo] art. Base XXX n.º 5 (vigor 2015-06-19); Base XXX n.º 6 (vigor 2015-06-19). Right
to rebalancing for substantial route changes: new tunnels or a route outside the proposal corridor, with a cost
increase or revenue loss. -/
def modificacaoSubstancial (tuneisNovos foraCorredor aumentoCustos perdaReceitas : Bool) : Bool :=
  (tuneisNovos || foraCorredor) && (aumentoCustos || perdaReceitas)

/-- The period never ends before day 60. -/
theorem xxx_nunca_antes_60 (o : Option (Nat × Nat)) : 60 ≤ diaAprovacaoTacitaXXX o := by
  unfold diaAprovacaoTacitaXXX; split
  · exact Nat.le_refl _
  · split
    · exact Nat.le_refl _
    · split <;> omega

/-- A request on day 20 costs exactly 20 more days than one on day 21 with the same reply time. -/
theorem xxx_pedido_cedo_custa_mais (x : Nat) :
    diaAprovacaoTacitaXXX (some (20, 20 + x)) = diaAprovacaoTacitaXXX (some (21, 21 + x)) + 20 := by
  simp [diaAprovacaoTacitaXXX]; omega

/-! ## Base XXXI — execution of works -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXI n.º 2 (vigor 2015-06-19). Approval of the cadernos de encargos,
tacit after 30 days without written refusal. -/
def cadernosAprovados (expressa : Bool) (recusa : Option Nat) (dias : Nat) : Bool :=
  autorizado expressa 30 recusa dias

/-- Source: DL 248-A/1999 [anexo] art. Base XXXI n.º 1 (vigor 2015-06-19); Base XXXI n.º 2 (vigor 2015-06-19). Works
may start only once the execution project and the cadernos de encargos are approved. -/
def obraPodeIniciar (projetoExecucaoAprovado cadernosOk : Bool) : Bool := projetoExecucaoAprovado && cadernosOk

/-! ## Base XXXII — work programme -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXII n.º 1 (vigor 2010-05-06). A proposed change to the work programme
is admissible only if justified and it postpones neither the first-lanço date nor the all-motorways date. -/
def alteracaoProgramaAdmissivel (justificada : Bool) (primeiroAtual primeiroNovo totalAtual totalNovo : Date) :
    Bool :=
  justificada && decide (primeiroNovo ≤ primeiroAtual) && decide (totalNovo ≤ totalAtual)

/-- Source: DL 248-A/1999 [anexo] art. Base XXXII n.º 2 (vigor 2010-05-06). The period fixed for the recovery plan
may not exceed 15 business days. -/
def prazoPlanoValido (diasUteisFixados : Nat) : Bool := decide (diasUteisFixados ≤ 15)

/-- Source: DL 248-A/1999 [anexo] art. Base XXXII n.º 2 (vigor 2010-05-06). The concedente decides on the plan
within 15 business days of its presentation. -/
def prazoPronunciaConcedente : Nat := 15

/-- Source: DL 248-A/1999 [anexo] art. Base XXXII n.º 3 (vigor 2010-05-06). The concedente may impose its own
recovery plan if the plan was not presented in time or, in its view, does not recover the delay. -/
def podeImporPlano (apresentadoNoPrazo recuperaAtraso : Bool) : Bool := !apresentadoNoPrazo || !recuperaAtraso

/-- Source: DL 248-A/1999 [anexo] art. Base XXXII n.º 5 (vigor 2010-05-06). Rebalancing when the delay is imputable
to the concedente. -/
def reequilibrioXXXII (atrasoImputavelConcedente : Bool) : Bool := atrasoImputavelConcedente

/-! ## Base XXXIII — additional lanes -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 1 (vigor 2015-06-19). TMDA that triggers widening, by number
of lanes (4 → 38 000, 6 → 60 000; none otherwise). -/
def gatilhoAlargamento : Nat → Option Nat
  | 4 => some 38000
  | 6 => some 60000
  | _ => none

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 1 (vigor 2015-06-19). An extra lane per direction is due in
year `ano` if the TMDA reached the trigger in a year `anoAtingido` with `anoAtingido + 3 ≤ ano`. -/
def alargamentoDevido (vias : Nat) (anoAtingido : Option Nat) (ano : Nat) : Bool :=
  match gatilhoAlargamento vias, anoAtingido with
  | some _, some y => decide (y + 3 ≤ ano)
  | _, _ => false

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 1 (vigor 2015-06-19). Whether a TMDA reaches the trigger. -/
def atingeGatilho (vias tmda : Nat) : Bool :=
  match gatilhoAlargamento vias with
  | some g => decide (g ≤ tmda)
  | none => false

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 2 (vigor 2015-06-19). No availability deduction (base
LXV-B) on the affected segments while widening works run. -/
def deducaoDisponibilidade (emObrasAlargamento : Bool) (deducao : Cents) : Cents :=
  if emObrasAlargamento then 0 else deducao

inductive NivelServico | C | D
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 10 (vigor 2015-06-19). TMDA ceiling for level C when the
concedente does not widen (4 lanes → 60 000, 6 lanes → 90 000). -/
def tetoNivelC : Nat → Option Nat
  | 4 => some 60000
  | 6 => some 90000
  | _ => none

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIII n.º 10 (vigor 2015-06-19). Service level owed when the concedente
chose not to widen: C below the ceiling, D from it. -/
def nivelExigido (vias tmda : Nat) : Option NivelServico :=
  match tetoNivelC vias with
  | some t => some (if tmda < t then .C else .D)
  | none => none

/-- For both sections the level-C ceiling is above the widening trigger, so not widening keeps level C owed over a
band of traffic. -/
theorem xxxiii_banda_nivel_C :
    nivelExigido 4 38000 = some .C ∧ nivelExigido 4 59999 = some .C ∧
    nivelExigido 6 60000 = some .C ∧ nivelExigido 6 89999 = some .C ∧
    atingeGatilho 4 38000 = true ∧ atingeGatilho 6 60000 = true := by decide

theorem xxxiii_teto4_igual_gatilho6 : tetoNivelC 4 = gatilhoAlargamento 6 := rfl

/-! ## Base XXXIV — affected roads -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIV n.º 5 (vigor 1900-01-01). The concessionária answers for defects
in restored roads detected up to five years after the lanço opened to traffic. -/
def responsavelVicioRestabelecimento (aberturaLanco detecao : Date) : Bool :=
  decide (detecao ≤ addYears aberturaLanco 5)

end Law.Acts.DL_248_A_1999.P019
