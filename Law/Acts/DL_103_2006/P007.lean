import Law.Common
import Law.Prazos.Counting

/-!
# DL 103/2006 — ERC fee regime (Regime de Taxas da ERC), batch 007

## Articles formalized (annex = Regime de Taxas)
* art. 6  — subcategories (alta/média/baixa) of the regulation and supervision fee per category, and the
  five population bands (escalões A–E) for local radio.
* art. 9  — acts subject to the licensing-title fee (licence vs authorisation) and the same five escalões.
* art. 11 — administrative charges: triggering outcomes, liable party, halving on settlement, discretionary
  reduction (≤ 50 %) and instalments (≤ 4) for regional/local media.
* art. 18 — four-year caducidade of the right to assess, with suspension during litigation.
* art. 19 — eight-year prescription, suspension, and cessation of the suspension after a stoppage of more
  than one year.
* art. 21 — prior hearing: when required/dispensed; the hearing period must be 8 to 15 working days.
* art. 23 — juros indemnizatórios: when due; rate = legal interest rate (parameter).
* art. 24 — collection schedule of the supervision fee (January + July in equal halves; January only below
  5 UC), 30-day period for the licensing-title fee.
* art. 26 — how the periods of the regime are counted and when they start.
* art. 29 — 90-day period for judicial impugnation.
* art. 30 — 8-day payment notice and late-payment interest.

## Modelling choices and readings
* Population bands are a function of the resident population of the municipality (art. 6 n.º 6: census
  available at the date of the facto tributário, art. 16). `escalao_titulos_eq_escalao_regulacao` checks
  that the band thresholds of art. 9 n.º 3 coincide with art. 6 n.º 5 (as art. 9 n.º 4 presupposes).
* Art. 6 n.º 8 (distribution): the alíneas overlap (a coverage of more than half the territory also covers
  two or more districts); we resolve by taking the highest subcategory first. A coverage that is neither
  more than half the territory, nor ≥ 2 districts / a whole Autonomous Region, nor exactly one district
  (e.g. part of an Autonomous Region only) is not placed by the text: `distribuicaoSubcat` returns `none`
  (`distribuicao_gap`). Note only: the Autonomous Regions have no districts, so this is a drafting gap
  of doubtful practical weight, not reported as a finding.
* Art. 6 n.º 3: a specialised daily-to-weekly regional publication falls in the residual "baixa" class.
* Art. 11: n.º 3 (halving on settlement) and n.º 4 (discretionary reduction) are not said to exclude each
  other; we let them stack (`encargo_reduction_floor`: n.º 4 alone leaves ≥ 50 %; with the n.º 3 halving the burden may reach 25 %). Rounding of the
  equal split is not stated; we keep exact values (share × 2·parties = amount).
* Arts. 18, 19 and 23 n.º 2 b): years counted on calendar dates (`Law.Prazos.addMonths`); a period
  started on 29 February ends on 28 February in a non-leap target year (Código Civil, art. 279 c)).
  Art. 19 n.º 3 read as: after a qualifying stoppage, the time before the
  "autuação" plus the time after the first year of stoppage counts (reading A; the alternative "after the
  whole stoppage" would never resume counting during an endless stoppage).
* Periods: art. 26 n.º 1 says «Os prazos referidos no presente Regime de Taxas são contados nos
  termos previstos no Código do Procedimento Administrativo». Under the CPA (art. 72 of the Code of
  1991, now art. 87 of that of 2015) the day of the event is not counted, the period is suspended on
  Saturdays, Sundays and holidays, and an end on a day when the service is closed passes to the next
  working day (`Law.Prazos.cpaEnd`, `C : Cal` is any calendar). Periods set at more than six months
  include those days: the years of arts. 18, 19 and 23 n.º 2 b) run by date. Their end is not
  transferred: none of them is for an act before a service.
* Art. 26 n.ºs 2 to 4 say when «os prazos» start (`inicioPrazos`). Arts. 24 n.º 4 and 30 n.º 1 name
  their own start, the notification; art. 29 n.º 3 names none, so it follows art. 26.
* Art. 29: art. 26 n.º 1 has no reservation for the judicial challenge, so its 90 days are counted
  under the CPA. The general rule for the challenge of taxes is the opposite (CPPT, DL 433/1999,
  art. 20 n.º 1: «de modo contínuo e nos termos do artigo 279.º do Código Civil»); the letter of the
  special regime is followed. Art. 2 supports it: the LGT and the CPPT apply only
  «subsidiariamente».
* Art. 30: the 8 days run from the notification; the input is a number of days counted under the
  CPA.
* Art. 23 n.º 2 a): the 30th day after the decision is the moment from which interest runs, not the
  end of a period for an act of the taxpayer; it is an input in calendar days. To the letter of art.
  26 n.º 1 it may also be a period counted under the CPA.
* Values outside the text (UC, encargo amounts fixed by portaria, legal interest rate) are parameters.

## Findings
None.

## Left out
Triaged: decreto art. 4 (2006-only transitional rule), decreto art. 5 (Government review clause).
-/

namespace Law.Acts.DL_103_2006.P007
open Law
open Law.Prazos (Cal addMonths cpaEnd)

/-! ## Art. 6 — subcategories -/

inductive Subcat | alta | media | baixa
  deriving DecidableEq, Repr

inductive Escalao | A | B | C | D | E
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 6 n.º 5 (vigor 2022-01-01). Population band (escalão A–E) of a local
radio programme service, by resident population of the municipality (census per n.º 6). -/
def escalaoRegulacao (pop : Nat) : Escalao :=
  if pop > 140000 then .A
  else if pop > 70000 then .B
  else if pop > 35000 then .C
  else if pop > 5000 then .D
  else .E

def Escalao.rank : Escalao → Nat
  | .A => 4 | .B => 3 | .C => 2 | .D => 1 | .E => 0

/-- More population never yields a lower band. -/
theorem escalao_monotone (p q : Nat) (h : p ≤ q) :
    (escalaoRegulacao p).rank ≤ (escalaoRegulacao q).rank := by
  unfold escalaoRegulacao
  repeat' split
  all_goals (simp only [Escalao.rank]; omega)

inductive PressKind | geral | especializada | doutrinaria
  deriving DecidableEq, Repr

inductive Scope | nacional | regional | local | internacional
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 6 n.º 3 (vigor 2022-01-01). Press subcategory: news agencies and
national daily-to-weekly general publications are alta; regional general / national specialised
daily-to-weekly are média; everything else (incl. doctrinal) is baixa. -/
def imprensaSubcat (agencia : Bool) (kind : PressKind) (diariaASemanal : Bool) (scope : Scope) : Subcat :=
  if agencia then .alta
  else match kind, diariaASemanal, scope with
    | .geral, true, .nacional => .alta
    | .geral, true, .regional => .media
    | .especializada, true, .nacional => .media
    | _, _, _ => .baixa

/-- Source: DL 103/2006 [anexo] art. 6 n.º 4 (vigor 2022-01-01). Radio subcategory by scope; local radio
is baixa and is further banded by `escalaoRegulacao`. -/
def radioSubcat : Scope → Subcat
  | .nacional => .alta
  | .regional | .internacional => .media
  | .local => .baixa

/-- Source: DL 103/2006 [anexo] art. 6 n.º 7 (vigor 2022-01-01). Television subcategory: generalist with
national coverage is alta; thematic, regional/local and international services are média. -/
def televisaoSubcat (generalista : Bool) (scope : Scope) : Subcat :=
  if generalista && scope == .nacional then .alta else .media

/-- Television never falls in baixa. -/
theorem televisao_never_baixa (g : Bool) (s : Scope) : televisaoSubcat g s ≠ .baixa := by
  unfold televisaoSubcat; split <;> simp

/-- Source: DL 103/2006 [anexo] art. 6 n.º 8 (vigor 2022-01-01). Distribution subcategory by coverage
(highest alínea first); `none` when the coverage fits no alínea. -/
def distribuicaoSubcat (maisDeMetadeTerritorio : Bool) (distritos : Nat) (regiaoAutonoma : Bool) :
    Option Subcat :=
  if maisDeMetadeTerritorio then some .alta
  else if distritos ≥ 2 || regiaoAutonoma then some .media
  else if distritos == 1 then some .baixa
  else none

/-- Coverage of only part of an Autonomous Region (no district, not a whole RA) is unclassified. -/
theorem distribuicao_gap : distribuicaoSubcat false 0 false = none := rfl

inductive Categoria
  | imprensa | radio | televisao | distribuicao | moveis | sitios | aPedido | plataformas
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 6 n.º 9-12 (vigor 2022-01-01). Fixed subcategory of the categories
with a single class: mobile and editorial sites are alta; on-demand AV and video-sharing are baixa. -/
def subcatFixa : Categoria → Option Subcat
  | .moveis | .sitios => some .alta
  | .aPedido | .plataformas => some .baixa
  | _ => none

/-! ## Art. 9 — licensing-title fee -/

inductive Titulo | licenca | autorizacao
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 9 n.º 2 (vigor 2009-04-01). Attribution or renewal of a title is
subject to the fee; the title is a licence when the activity uses the terrestrial hertzian spectrum,
otherwise an authorisation. -/
def tituloSujeito (hertziano : Bool) : Titulo := if hertziano then .licenca else .autorizacao

/-- Source: DL 103/2006 [anexo] art. 9 n.º 3 (vigor 2009-04-01). Population bands for the licensing-title
fee of local hertzian radio (census per art. 6 n.º 6, by n.º 4). -/
def escalaoTitulos (pop : Nat) : Escalao :=
  if 140000 < pop then .A
  else if 70000 < pop ∧ pop ≤ 140000 then .B
  else if 35000 < pop ∧ pop ≤ 70000 then .C
  else if 5000 < pop ∧ pop ≤ 35000 then .D
  else .E

/-- The art. 9 bands coincide with the art. 6 bands for every population. -/
theorem escalao_titulos_eq_escalao_regulacao (pop : Nat) :
    escalaoTitulos pop = escalaoRegulacao pop := by
  unfold escalaoTitulos escalaoRegulacao
  repeat' split
  all_goals first | rfl | (exfalso; omega)

/-! ## Art. 11 — administrative charges -/

inductive Desfecho
  | condenatoria | coimaOuAdmoestacao | suspensaoOuRevogacao | arquivamento | acordo
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 11 n.º 1 (vigor 2009-04-01). Procedures ending in a condemnatory
decision, a coima/admonition, or suspension/revocation of a title give rise to charges. -/
def encargoDevido : Desfecho → Bool
  | .condenatoria | .coimaOuAdmoestacao | .suspensaoOuRevogacao => true
  | _ => false

/-- Source: DL 103/2006 [anexo] art. 11 n.º 2 (vigor 2009-04-01). The liable party is the entity subject
to the unfavourable decision, whether or not it is a media operator. -/
def responsavel (entidadeVisada : α) (_operadorComunicacaoSocial : Bool) : α := entidadeVisada

/-- Source: DL 103/2006 [anexo] art. 11 n.º 3 (vigor 2009-04-01). On extinction by agreement, the charge is
halved and split equally: each of `partes` parties owes `amount / (2·partes)`; returned as the exact
numerator over the denominator `2·partes`. -/
def quotaAcordo (amount : Cents) (partes : Nat) : Cents × Nat := (amount, 2 * partes)

/-- Source: DL 103/2006 [anexo] art. 11 n.º 4 (vigor 2009-04-01). A reduction (milli-percent) and number of
instalments the ERC may grant: only on a reasoned request by a regional/local media organ proving economic
insufficiency, reduction ≤ 50 %, instalments 1 to 4. -/
def concessaoValida (requerimentoFundamentado regionalOuLocal provaInsuficiencia : Bool)
    (reducao : Rate) (prestacoes : Nat) : Bool :=
  (reducao == 0 && prestacoes == 1) ||
  (requerimentoFundamentado && regionalOuLocal && provaInsuficiencia &&
    0 ≤ reducao && reducao ≤ 50000 && 1 ≤ prestacoes && prestacoes ≤ 4)

/-- Source: DL 103/2006 [anexo] art. 11 n.º 4 (vigor 2009-04-01). Amount due after a reduction, exact in
units of 10⁻⁵ cent. -/
def encargoReduzido (amount : Cents) (reducao : Rate) : Int := scaled amount (100000 - reducao)

/-- A valid n.º 4 reduction leaves at least half of the charge due (exact, 10⁻⁵ cent units). Combined with
the n.º 3 halving on settlement, the text allows a payer's burden to fall to a quarter. -/
theorem encargo_reduction_floor (amount r : Int) (ha : 0 ≤ amount)
    (hv : concessaoValida true true true r 1 = true) :
    amount * 100000 ≤ 2 * encargoReduzido amount r := by
  unfold concessaoValida at hv; simp at hv
  have h50 : r ≤ 50000 := by
    rcases hv with h | ⟨_, h⟩
    · subst h; decide
    · exact h
  unfold encargoReduzido scaled
  have : amount * r ≤ amount * 50000 := Int.mul_le_mul_of_nonneg_left h50 ha
  simp only [Int.mul_sub]; omega

/-- Without the regional/local + insufficiency conditions no reduction or instalments can be granted. -/
theorem no_concession_for_national (rf ins : Bool) (r : Int) (n : Nat)
    (h : concessaoValida rf false ins r n = true) : r = 0 ∧ n = 1 := by
  unfold concessaoValida at h; simp at h; omega

/-! ## Arts. 18–19 — caducidade and prescription -/

/-- Source: DL 103/2006 [anexo] art. 18 n.º 1-2 (vigor 1900-01-01). The assessment is validly notified iff
notified within four years of the facto tributário, extended by the days of suspension (litigation on which
the assessment depends, or reclamação/impugnação pending). -/
def liquidacaoTempestiva (facto notificacao : Date) (diasSuspensao : Nat) : Bool :=
  notificacao.toDays ≤ (addMonths facto (12 * 4)).toDays + diasSuspensao

/-- Source: DL 103/2006 [anexo] art. 19 n.º 1-3 (vigor 1900-01-01). Days of the prescription period counted
so far: all days if no suspending act; only the days before the autuação while suspended; and, after a
stoppage of more than one year not imputable to the taxpayer, also the days after that first year.
`antes` = days facto→autuação, `depois` = days since autuação, `paragem` = start (days after autuação) of a
non-imputable stoppage still running. -/
def diasContados (suspenso : Bool) (antes depois : Nat) (paragem : Option Nat) : Nat :=
  if !suspenso then antes + depois
  else match paragem with
    | some s => if depois > s + 365 then antes + (depois - (s + 365)) else antes
    | none => antes

/-- Source: DL 103/2006 [anexo] art. 19 n.º 1 (vigor 1900-01-01). The debt is prescribed once the counted
days exceed eight years from the facto tributário.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescrita (facto : Date) (contados : Nat) : Bool :=
  (addMonths facto (12 * 8)).toDays - facto.toDays < contados

/-- Facto tributário on 10 March 2016, without suspension: 10 March 2024 is still inside the eight
years. -/
example :
    let dias (hoje : Date) : Nat := hoje.toDays - Date.toDays ⟨2016, 3, 10⟩
    prescrita ⟨2016, 3, 10⟩ (diasContados false 0 (dias ⟨2024, 3, 10⟩) none) = false ∧
    prescrita ⟨2016, 3, 10⟩ (diasContados false 0 (dias ⟨2024, 3, 11⟩) none) = true := by
  decide

/-- The four-year caducidade horizon never exceeds the eight-year prescription horizon. -/
theorem caducidade_before_prescricao (t : Date) :
    (addMonths t (12 * 4)).toDays ≤ (addMonths t (12 * 8)).toDays := by
  have hm : (t.m - 1 + 12 * 8) % 12 = (t.m - 1 + 12 * 4) % 12 := by omega
  have hy : t.y + (t.m - 1 + 12 * 8) / 12 = t.y + (t.m - 1 + 12 * 4) / 12 + 4 := by omega
  simp only [addMonths, hm, hy]
  generalize t.y + (t.m - 1 + 12 * 4) / 12 = y
  generalize (t.m - 1 + 12 * 4) % 12 + 1 = m
  have hd : Date.daysInMonth y m ≤ Date.daysInMonth (y + 4) m + 1 := by
    unfold Date.daysInMonth
    split
    · split
      all_goals
        split
        all_goals omega
    all_goals omega
  unfold Date.toDays
  simp only
  split <;> omega

/-- A suspension stops the clock: while suspended and with no qualifying stoppage, the count is frozen. -/
theorem suspension_freezes (a d₁ d₂ : Nat) :
    diasContados true a d₁ none = diasContados true a d₂ none := rfl

/-! ## Art. 21 — prior hearing -/

inductive Decisao | liquidacao | indeferimentoReclamacao
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 21 n.º 1-2 (vigor 1900-01-01). Hearing is due before an assessment or
a (total/partial) rejection of a complaint/appeal, unless the assessment rests on the taxpayer's own act or
procedure, or the decision is favourable to it. -/
def audicaoExigida (d : Decisao) (iniciativaSujeitoPassivo favoravel : Bool) : Bool :=
  match d with
  | .liquidacao => !iniciativaSujeitoPassivo && !favoravel
  | .indeferimentoReclamacao => !favoravel

/-- Source: DL 103/2006 [anexo] art. 21 n.º 5 (vigor 1900-01-01). The hearing period fixed in the
registered letter must be between 8 and 15 working days. -/
def prazoAudicaoValido (diasUteis : Nat) : Bool := 8 ≤ diasUteis && diasUteis ≤ 15

/-! ## Art. 23 — compensatory interest -/

/-- Source: DL 103/2006 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Compensatory interest after a favourable
decision of a complaint/impugnation finding an ERC material error causing overpayment, or when the
assessment is annulled for breach of law or declared null. -/
def jurosArt23n1 (decisaoFavoravel erroMaterialERC pagamentoExcessivo anuladaOuNula : Bool) : Bool :=
  (decisaoFavoravel && erroMaterialERC && pagamentoExcessivo) || anuladaOuNula

/-- Source: DL 103/2006 [anexo] art. 23 n.º 2 a) (vigor 1900-01-01). After annulment at the ERC's own
initiative, interest runs from the 30th day after the decision while no credit note has been processed. -/
def jurosAnulacaoOficiosa (diasAposDecisao : Nat) (notaCreditoProcessada : Bool) : Bool :=
  30 ≤ diasAposDecisao && !notaCreditoProcessada

/-- Source: DL 103/2006 [anexo] art. 23 n.º 2 b) (vigor 1900-01-01). Interest when a revision requested by
the taxpayer is made more than one year after the request, unless the delay is not imputable to the ERC. -/
def jurosRevisaoTardia (pedido revisao : Date) (atrasoNaoImputavelERC : Bool) : Bool :=
  (addMonths pedido 12).toDays < revisao.toDays && !atrasoNaoImputavelERC

/-- A request of 29 February 2024: the year ends on 28 February 2025. -/
example : jurosRevisaoTardia ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ false = false ∧
    jurosRevisaoTardia ⟨2024, 2, 29⟩ ⟨2025, 3, 1⟩ false = true := by
  decide

/-- Kind of interest running on a given day (art. 23 n.º 3-4). -/
inductive TipoJuro | indemnizatorio | mora | nenhum
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 23 n.º 3-4 (vigor 1900-01-01). Which interest runs on day `dia` given
the last day `fimExecucao` of the spontaneous-execution period. -/
def tipoJuro (dia fimExecucao : Nat) (pedidoMora : Bool) : TipoJuro :=
  if dia ≤ fimExecucao then .indemnizatorio
  else if pedidoMora then .mora else .nenhum

/-- Source: DL 103/2006 [anexo] art. 23 n.º 5 (vigor 1900-01-01). Rate of compensatory interest = legal
interest rate (CC art. 559 n.º 1), a parameter. -/
def taxaJurosIndemnizatorios (taxaLegal : Rate) : Rate := taxaLegal

/-! ## Art. 24 — payment -/

/-- Source: DL 103/2006 [anexo] art. 24 n.º 2-3 (vigor 2022-01-01). Collection of the supervision fee:
below 5 UC once in January; otherwise two equal instalments in January and July. Returns (month, amount in
half-cents) pairs to keep the halves exact. -/
def cobrancaTRS (montante uc : Cents) : List (Nat × Int) :=
  if montante < 5 * uc then [(1, 2 * montante)] else [(1, montante), (7, montante)]

/-- The schedule always collects the full amount (in half-cents). -/
theorem cobranca_total (m uc : Int) :
    ((cobrancaTRS m uc).map Prod.snd).foldl (· + ·) 0 = 2 * m := by
  unfold cobrancaTRS; split <;> simp <;> omega

/-- Cliff at exactly 5 UC: one cent below → single January payment; at 5 UC → two instalments. -/
theorem cobranca_cliff (uc : Int) :
    (cobrancaTRS (5 * uc - 1) uc).length = 1 ∧ (cobrancaTRS (5 * uc) uc).length = 2 := by
  have h : 5 * uc - 1 < 5 * uc := by omega
  refine ⟨?_, ?_⟩ <;> simp [cobrancaTRS, h]

/-- Source: DL 103/2006 [anexo] art. 24 n.º 4 (vigor 2022-01-01), with art. 26 n.º 1. The
licensing-title fee is due within 30 days of notification of the attribution/renewal decision; the
title is issued only after payment.

«no prazo de 30 dias a contar da data da notificação da decisão» has two readings. Here the
notification only fixes the end, and whoever paid before it is not late. In the other, a
payment made before it does not count. -/
def pagamentoTituloTempestivo (C : Cal) (notificacao pagamento : Date) : Bool :=
  decide (pagamento.toDays ≤ cpaEnd C false notificacao.toDays 30)

/-- Source: DL 103/2006 [anexo] art. 24 n.º 4 (vigor 2022-01-01). Title issuance requires payment. -/
def tituloEmitido (pago : Bool) : Bool := pago

/-! ## Art. 26 — periods -/

/-- Source: DL 103/2006 [anexo] art. 26 n.ºs 2 to 4 (vigor 1900-01-01). The cases that decide when
the periods start. -/
inductive SituacaoPreparo
  /-- n.º 2: no advance payment («preparo») is due, or the one made is enough -/
  | suficienteOuNaoExigivel
  /-- n.º 3: the advance payment is not enough; date of the notice to pay the rest of the fee -/
  | insuficiente (notificacaoComplemento : Date)
  /-- n.º 4: payment on delivery («à cobrança»); date of the notice by «aviso postal» -/
  | aCobranca (avisoPostal : Date)
  deriving DecidableEq, Repr

/-- Source: DL 103/2006 [anexo] art. 26 n.ºs 2 to 4 (vigor 1900-01-01). Event from which the periods
of the regime are counted. -/
def inicioPrazos (liquidacao : Date) : SituacaoPreparo → Date
  | .suficienteOuNaoExigivel => liquidacao
  | .insuficiente notificacaoComplemento => notificacaoComplemento
  | .aCobranca avisoPostal => avisoPostal

/-! ## Art. 29 — impugnation -/

/-- Source: DL 103/2006 [anexo] art. 29 n.º 3, with art. 26 (vigor 1900-01-01). Judicial impugnation
is timely within 90 days, counted under the CPA from the event of art. 26 n.ºs 2 to 4.

There is nothing to challenge before the liquidation. In the cases of n.ºs 3 and 4 the period starts
later, with the notification, but the act already exists and the text does not prevent a challenge
before it. -/
def impugnacaoTempestiva (C : Cal) (liquidacao : Date) (preparo : SituacaoPreparo)
    (apresentacao : Date) : Bool :=
  decide (liquidacao.toDays ≤ apresentacao.toDays) &&
    decide (apresentacao.toDays ≤ cpaEnd C false (inicioPrazos liquidacao preparo).toDays 90)

/-- The 90 days are never fewer than 124 calendar days, whatever the holidays. -/
theorem impugnacao_124_dias (C : Cal) (liquidacao : Date) (preparo : SituacaoPreparo)
    (apresentacao : Date) (h0 : liquidacao.toDays ≤ apresentacao.toDays)
    (h : apresentacao.toDays ≤ (inicioPrazos liquidacao preparo).toDays + 124) :
    impugnacaoTempestiva C liquidacao preparo apresentacao = true := by
  have := Law.Prazos.cpa_weekend_floor C (inicioPrazos liquidacao preparo).toDays 90 (by decide)
  simp only [impugnacaoTempestiva, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-! ## Art. 30 — non-payment -/

/-- Source: DL 103/2006 [anexo] art. 30 n.º 1-2, with art. 26 n.º 1 (vigor 1900-01-01). After notice
of non-payment, the debtor has 8 days; if the amount is not fully paid within them, execution
follows and default interest (legal rate) is due. `pagoNoDia` numbers the days counted under the
CPA; `none` means still unpaid. -/
def moraEExecucao (montanteEmFalta : Cents) (pagoNoDia : Option Nat) : Bool :=
  0 < montanteEmFalta &&
    match pagoNoDia with
    | some d => d > 8
    | none => true

/-- Full payment within the 8 days avoids both execution and default interest. -/
theorem pay_within_eight (m : Cents) (d : Nat) (h : d ≤ 8) : moraEExecucao m (some d) = false := by
  unfold moraEExecucao; simp; omega

end Law.Acts.DL_103_2006.P007
