import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 114/2017 (Orçamento do Estado para 2018), batch 031: arts. 165 to 283

## Articles formalized
art. 165 (reimbursement of lojas de cidadão, 6 000 000 € annual ceiling), 168 (passe 4-18@escola.tp: ages, exclusions,
25 % discount, start), 171 n.º 3 (no increase in the school-meal price) and the six-month period of n.º 1, 176 (immediate
transfer of compulsory deposits, 30 days after notification), 178 (UC frozen in 2018), 185 (scholarship for students
with incapacity of 60 % or more), 192 n.º 2 (99 % coverage trigger), 198 and 199 (capitation payments by local entities
to ACSS / regional health services, retention by DGAL), 210 (eligibility for the GPL solidarity tariff, unenforceable
exclusivity clauses), 215 (minimum electric vehicles and charging points), 218 (ISP consignment, 10 000 000 € cap,
proportional split), 219 (0,03 €/l increase for consumption up to 1000 l), 232 (IRC consignment to the FEFSS, phased
percentage points, advance and settlement), 234 (one quarter of pending internal results, autonomous payment,
cessation), 250 (soft-drinks tax: destination by circumscription, 3 % AT retention), 251 (coal for electricity: phased
percentage of the ISP and CO2 rates, 50/50 split, no pass-through in 2018), 265 (90-day deadline, extension and lapse of
tax benefits), 283 (ISP surcharge per litre, 30 000 000 € cap, 3 % retention).
Triaged: arts. 167, 175, 195, 202, 205 (programmatic mandates to the Government, see the triage file).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (`Rate`). Values the text takes from elsewhere (the SNS per-capita cost,
  the art. 39 Lei 73/2013 retention ceiling, the IRC rates, the ISP and CO2 rates, the automatic UC value, pass prices,
  Ação Social discounts) are inputs. Judgment facts ("carência socioeconómica", "comprovadamente") are `Bool` inputs.
* The entry into force of the law (1 January 2018, art. 333) is taken as the start of the unanchored
  periods of art. 171 n.º 1 ("no prazo de seis meses") and art. 265 n.º 1 ("a contar da entrada em
  vigor"). Months are added calendar-wise (same day number, clamped to the month's end); the periods
  in days (arts. 176 and 265) are consecutive days, by the Código Civil, art. 279. An end on a
  Sunday or holiday passes to the next working day, in the three. These are readings: the text does
  not say how the periods are counted. The other reading: working days, by the Código do
  Procedimento Administrativo, art. 87.
* Divisions the statute does not round (one quarter in art. 234, the twelfth-free capitation amounts of arts. 198/199,
  the proportional split of art. 218, the halves of arts. 232 and 251) use floor division; the remainder stays with
  the complementary share where there is one.
* Art. 168: the discount is the larger of 25 % and any higher Ação Social discount ("sem prejuízo dos descontos
  superiores"). The start of the 2018-2019 school year is an input (the text gives no date).
* Art. 210 a): the benefits listed after "nomeadamente" are examples of carência; the income limit is
  5808 € plus 50 % of 5808 € for each household member without income, counting at most 10 such members
  (`limite210_maximo`). Any other recognised carência is a `Bool` input.
* Art. 232: "o valor correspondente a 2 p. p. das taxas" is read as revenue × p.p. / rate, with a single rate input
  (chapter IV of the CIRC has several rates; the text does not say how they are combined). After 2021 the 2 p.p. of
  n.º 1 remain. N.º 4 may give a negative difference (consigned revenue on the 2018 assessment below the 50 % advance
  of n.º 3, `acerto232_pode_ser_negativo`); the text does not say whether the FEFSS then returns money. Not claimed as
  a defect: it needs actual revenue below half of the budgeted figure.
* Art. 234 n.º 2: the payment month in the art. 8 n.os 2-3 case is the 7th month of the period, i.e. start month + 6.
  N.º 1 says "em ou após 1 de janeiro de 2018" and n.º 2 "após 1 de janeiro de 2018": a drafting difference with no
  effect on the module (a period starting exactly on 1 January with a special period is not modelled separately).
  Under cessation (n.º 3) the whole amount goes to the last period of the group regime, an input of
  `periodoInclusao234`: a waiver told in March 2018 takes effect at the end of the 2017 period (CIRC
  art. 69 n.º 9, in the DB only as worded in 2023). The payment of n.º 2 is for a group that keeps
  the regime (`pagamentoAutonomo234`): with no group profit in 2018 there is no quarter to pay on.
  Whether it is due on the whole, if the last period is that of 2018, is not said.
* Arts. 178 and 251: the values after 2018 are those of this law alone. The budget for 2019 has its
  own articles: Lei 71/2018 art. 182 (the UC stays suspended in 2019) and art. 283 (the same
  percentages, but another split of the revenue).
* Art. 218: with no European funds there is no proportion, so `reparticao218` gives no split.
* Art. 251 n.º 2: after 2022 the percentage stays at 100 %. The pass-through ban of n.º 6 covers 2018 only, while the
  percentage rises from 2019 (`repercussao251_so_proibida_2018`).
* Art. 265: n.º 3 is read as prevailing over n.º 2: if the diploma is not in force on 1 July 2018 the benefits end on
  that date. If the diploma is in force by then but contains no norm corresponding to a given benefit, n.º 2 read
  literally sets no end to that benefit's extension and n.º 3 does not apply (`beneficio265_sem_norma_sem_termo`).
  Noted, not claimed: the more natural reading ends the extension with the diploma.
* Art. 283: whether the 3 % AT retention (n.º 3) is taken before the 30 000 000 € cap of n.º 1 (`fundo283`) or the cap
  applies to the gross product (`fundo283Alt`) is not said; the readings differ only when the net product is below
  the cap (`fundo283_leituras_coincidem`, `fundo283_leituras_diferem`). There the second reading
  allocates more than the product (`fundo283Alt_excede_iff`), which speaks for the first.
* Arts. 198 and 199 use the same capitation formula, including the SNS per-capita cost for the regions
  (`montante198_199_iguais`); they differ only in the creditor.

## Findings
None.

## Left out
Art. 165 n.º 2 (AMA instructs requests); art. 171 n.os 1-2 apart from the period (inspection and information duties);
art. 176 n.º 1 legal basis; art. 185 regulation by the minister; art. 192 n.º 1; art. 210 c) to g) (price fixed by the
minister, voluntary municipal accession, tender, one-year pilot); art. 218, the preference for
family farming and small-scale fishing («preferencialmente»); art. 232 n.º 1 opening clause; art.
234 n.º 4 (documentation); art. 250 n.os 2 to 4 (capitation regime for the regions, regional
adaptation); art. 251 n.os 4-5;
art. 283 n.º 2 (the surcharge is part of the art. 92 unit rates).
-/

namespace Law.Acts.Lei_114_2017.P031

open Law
open Law.Prazos (addMonths calendario ccEnd passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Source: Lei 114/2017 [corpo] art. 333 (vigor 1900-01-01). Entry into force of the law: 1 January 2018. -/
def entradaEmVigor : Date := ⟨2018, 1, 1⟩

/-- The last of `dias` consecutive days after `inicio`; an end on a Sunday or holiday passes to the
next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-! ## Art. 165 -/

/-- Source: Lei 114/2017 [corpo] art. 165 n.º 1 (vigor 1900-01-01). Annual ceiling of reimbursements to municipalities
managing lojas de cidadão: 6 000 000 €. -/
def teto165 : Cents := 6000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 165 n.º 1 (vigor 1900-01-01). Reimbursement to a municipality: the expenses
borne, if it is the managing entity, limited to what remains of the annual ceiling after transfers already made. -/
def reembolso165 (entidadeGestora : Bool) (despesas jaTransferido : Cents) : Cents :=
  if entidadeGestora then
    let resto := teto165 - jaTransferido
    let r := if despesas ≤ resto then despesas else resto
    if r ≤ 0 then 0 else r
  else 0

/-- The running total never exceeds the annual ceiling, and a reimbursement is never negative. -/
theorem reembolso165_teto (g : Bool) (d t : Cents) (ht : t ≤ teto165) :
    t + reembolso165 g d t ≤ teto165 ∧ 0 ≤ reembolso165 g d t := by
  unfold teto165 euro at ht
  cases g <;> simp only [reembolso165, teto165, euro, Bool.false_eq_true, ite_false, ite_true] <;>
    unfold Cents at * <;> constructor <;> (repeat' split) <;> omega

/-! ## Art. 168 -/

/-- A child or young person for the 4-18@escola.tp pass. -/
structure Jovem168 where
  idade : Nat
  frequentaEnsinoSuperior : Bool
  abrangidoTransporteEscolar : Bool

/-- Source: Lei 114/2017 [corpo] art. 168 n.º 1 (vigor 1900-01-01). Covered: from 4 years to 18 inclusive, not in
higher education, not covered by the school transport of DL 299/84. -/
def elegivel168 (j : Jovem168) : Bool :=
  decide (4 ≤ j.idade) && decide (j.idade ≤ 18) && !j.frequentaEnsinoSuperior && !j.abrangidoTransporteEscolar

/-- Source: Lei 114/2017 [corpo] art. 168 n.º 2 (vigor 1900-01-01). Discount: 25 %, or a higher Ação Social discount. -/
def desconto168 (descontoASE : Rate) : Rate := max 25000 descontoASE

/-- Source: Lei 114/2017 [corpo] art. 168 n.º 2 (vigor 1900-01-01). Pass price, in 10⁻⁵ cent, from the monthly pass
price in force. -/
def precoPasse168 (precoBase : Cents) (descontoASE : Rate) : Int :=
  scaled precoBase (100000 - desconto168 descontoASE)

/-- Source: Lei 114/2017 [corpo] art. 168 n.º 3 (vigor 1900-01-01). The regime applies from the start of the
2018-2019 school year. -/
def emVigor168 (inicioAnoLetivo2018_2019 data : Date) : Bool := decide (inicioAnoLetivo2018_2019 ≤ data)

/-- The pass never costs more than 75 % of the base price. -/
theorem precoPasse168_le (p : Cents) (d : Rate) (hp : 0 ≤ p) :
    precoPasse168 p d ≤ scaled p 75000 := by
  unfold precoPasse168 scaled desconto168
  unfold Cents Rate at *
  apply Int.mul_le_mul_of_nonneg_left _ hp
  have := Int.le_max_left 25000 d
  omega

/-! ## Art. 171 -/

/-- Source: Lei 114/2017 [corpo] art. 171 n.º 1 (vigor 1900-01-01). End of the six-month period for inspecting the
school canteens and publishing the results, counted from the entry into force (reading). -/
def prazo171 : Date := passaFim (addMonths entradaEmVigor 6)

/-- 1 July 2018 is a Sunday. -/
example : prazo171 = ⟨2018, 7, 2⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 171 n.º 3 (vigor 1900-01-01). The measures of n.os 1-2 may not raise the meal
price charged to students. -/
def respeita171n3 (precoAntes precoDepois : Cents) : Bool := decide (precoDepois ≤ precoAntes)

/-! ## Art. 176 -/

/-- Source: Lei 114/2017 [corpo] art. 176 n.º 1 (vigor 1900-01-01). Deposits held by CGD on 1 January 2004 and not yet
transferred go to IGFEJ immediately; no court order or other formality is a condition. -/
def transferenciaImediata176 (existiaNaCGDem2004 jaTransferido : Bool) : Bool :=
  existiaNaCGDem2004 && !jaTransferido

/-- Source: Lei 114/2017 [corpo] art. 176 n.º 2 (vigor 1900-01-01). Deadline for CGD to transfer later-identified
deposits: 30 consecutive days from the notification by IGFEJ or a court. -/
def prazo176 (notificacao : Date) : Date := fimDoPrazo notificacao 30

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : prazo176 ⟨2018, 6, 1⟩ = ⟨2018, 7, 2⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 176 n.º 2 (vigor 1900-01-01). Whether CGD complied. -/
def cumprido176 (notificacao transferencia : Date) : Bool := decide (transferencia ≤ prazo176 notificacao)

/-! ## Art. 178 -/

/-- Source: Lei 114/2017 [corpo] art. 178 (vigor 1900-01-01). UC applicable in a year: in 2018 the 2017 value, the
automatic update being suspended; otherwise the automatically updated value. -/
def ucAplicavel178 (ano : Nat) (ucAtualizacaoAutomatica uc2017 : Cents) : Cents :=
  if ano = 2018 then uc2017 else ucAtualizacaoAutomatica

/-! ## Art. 185 -/

/-- Source: Lei 114/2017 [corpo] art. 185 n.º 1 (vigor 1900-01-01). Eligibility in 2018-2019 for a scholarship:
enrolled in higher education with a proven incapacity of at least 60 %. -/
def elegivel185 (anoLetivoInicio : Nat) (inscritoEnsinoSuperior comprovado : Bool) (grauIncapacidade : Rate) : Bool :=
  anoLetivoInicio == 2018 && inscritoEnsinoSuperior && comprovado && decide (60000 ≤ grauIncapacidade)

/-- Source: Lei 114/2017 [corpo] art. 185 n.º 2 (vigor 1900-01-01). The scholarship equals the tuition actually paid. -/
def bolsa185 (anoLetivoInicio : Nat) (inscrito comprovado : Bool) (grau : Rate) (propinaPaga : Cents) : Cents :=
  if elegivel185 anoLetivoInicio inscrito comprovado grau then propinaPaga else 0

/-! ## Art. 192 -/

/-- Source: Lei 114/2017 [corpo] art. 192 n.º 2 (vigor 1900-01-01). The revision of list sizes starts when total
family-doctor coverage is at least 99 %. -/
def iniciaRevisao192 (utentesComMedico totalUtentes : Nat) : Bool :=
  decide (99 * totalUtentes ≤ 100 * utentesComMedico)

/-! ## Arts. 198 and 199 -/

/-- Where the local entity is. -/
inductive Localizacao where
  | continente | madeira | acores
  deriving DecidableEq, Repr

/-- Who receives the payment. -/
inductive Credor where
  | acss | servicoRegionalSaudeMadeira | servicoRegionalSaudeAcores
  deriving DecidableEq, Repr

/-- Source: Lei 114/2017 [corpo] art. 198 n.º 1 (vigor 1900-01-01). Mainland entities pay ACSS. Also art. 199 n.º 1:
entities of the autonomous regions pay their regional health service. -/
def credor198 : Localizacao → Credor
  | .continente => .acss
  | .madeira => .servicoRegionalSaudeMadeira
  | .acores => .servicoRegionalSaudeAcores

/-- Source: Lei 114/2017 [corpo] art. 198 n.º 2 (vigor 1900-01-01). Workers registered in SIIAL on 1 January 2018 ×
31,22 % of the SNS per-capita cost (INE), floored to the cent. -/
def montante198 (trabalhadoresSIIAL : Nat) (custoPerCapitaSNS : Cents) : Cents :=
  scaled ((trabalhadoresSIIAL : Int) * custoPerCapitaSNS) 31220 / 100000

/-- Source: Lei 114/2017 [corpo] art. 199 n.º 2 (vigor 1900-01-01). Same capitation formula for the regions, on the
SNS (not regional) per-capita cost. -/
def montante199 (trabalhadoresSIIAL : Nat) (custoPerCapitaSNS : Cents) : Cents :=
  scaled ((trabalhadoresSIIAL : Int) * custoPerCapitaSNS) 31220 / 100000

theorem montante198_199_iguais : montante198 = montante199 := rfl

/-- Source: Lei 114/2017 [corpo] art. 198 n.º 3 (vigor 1900-01-01). Also art. 199 n.º 3. DGAL retains from the
transfer, up to the art. 39 Lei 73/2013 limit (input); the rest stays owed for later retentions. Returns
(retained, still owed). -/
def retencao198 (emDivida limiteArt39 transferencia : Cents) : Cents × Cents :=
  let cap := min limiteArt39 transferencia
  let r := max 0 (min emDivida cap)
  (r, emDivida - r)

theorem retencao198_limite (e l t : Cents) (he : 0 ≤ e) :
    (retencao198 e l t).1 ≤ max 0 l ∧ (retencao198 e l t).1 + (retencao198 e l t).2 = e ∧
      0 ≤ (retencao198 e l t).2 := by
  simp only [retencao198, Int.min_def, Int.max_def]
  unfold Cents at *
  refine ⟨?_, by omega, ?_⟩ <;> (repeat' split) <;> omega

/-! ## Art. 210 -/

/-- Source: Lei 114/2017 [corpo] art. 210 n.º 2 a) (vigor 1900-01-01). Base annual household income: 5808 €. -/
def rendimentoBase210 : Cents := 5808 * euro

/-- Source: Lei 114/2017 [corpo] art. 210 n.º 2 a) (vigor 1900-01-01). Income limit: base plus 50 % per household
member without income, at most 10 such members. -/
def limite210 (semRendimento : Nat) : Cents :=
  rendimentoBase210 + (rendimentoBase210 / 2) * ((min semRendimento 10 : Nat) : Int)

/-- An applicant for the GPL solidarity tariff. -/
structure Requerente210 where
  pessoaSingular : Bool
  /-- CSI, RSI, subsídio social de desemprego, abono de família, pensão social de invalidez or de velhice. -/
  beneficiarioPrestacaoListada : Bool
  /-- Other carência socioeconómica recognised (judgment). -/
  outraCarencia : Bool
  rendimentoAnualAgregado : Cents
  elementosSemRendimento : Nat
  beneficiarioTarifaSocialEletricidade : Bool

/-- Source: Lei 114/2017 [corpo] art. 210 n.º 2 a) (vigor 1900-01-01). Also n.º 2 b): eligibility for the GPL
solidarity tariff (carência by listed benefit, income limit or other; or social electricity tariff). -/
def elegivel210 (r : Requerente210) : Bool :=
  (r.pessoaSingular &&
    (r.beneficiarioPrestacaoListada || r.outraCarencia ||
      decide (r.rendimentoAnualAgregado ≤ limite210 r.elementosSemRendimento)))
  || r.beneficiarioTarifaSocialEletricidade

/-- Source: Lei 114/2017 [corpo] art. 210 n.º 2 f) (vigor 1900-01-01). The tariff is attributed automatically to
beneficiaries of the social electricity tariff. -/
def atribuicaoAutomatica210 (r : Requerente210) : Bool := r.beneficiarioTarifaSocialEletricidade

/-- Source: Lei 114/2017 [corpo] art. 210 n.º 2 h) (vigor 1900-01-01). Exclusive-distribution clauses cannot be
opposed within the solidarity tariff. -/
def clausulaExclusividadeOponivel210 (noAmbitoTarifaSolidaria : Bool) : Bool := !noAmbitoTarifaSolidaria

/-- The income limit is at most six times the base (34 848 €), reached at 10 members without income. -/
theorem limite210_maximo (n : Nat) : limite210 n ≤ 6 * rendimentoBase210 ∧ limite210 10 = 3484800 := by
  unfold limite210 rendimentoBase210 euro
  unfold Cents
  refine ⟨?_, by decide⟩
  rcases Nat.le_total n 10 with h | h
  · rw [Nat.min_eq_left h]; omega
  · rw [Nat.min_eq_right h]; omega

/-- Members without income beyond the tenth do not raise the limit. -/
theorem limite210_estavel (n : Nat) (h : 10 ≤ n) : limite210 n = limite210 10 := by
  simp only [limite210, Nat.min_eq_right h]
  rfl

/-! ## Art. 215 -/

/-- Source: Lei 114/2017 [corpo] art. 215 (vigor 1900-01-01). 2018 targets met: at least 200 electric vehicles in the
Public Administration and at least 250 new charging points. -/
def cumpre215 (veiculosIntroduzidos2018 pontosCarregamento2018 : Nat) : Bool :=
  decide (200 ≤ veiculosIntroduzidos2018) && decide (250 ≤ pontosCarregamento2018)

/-- Source: Lei 114/2017 [corpo] art. 215 (vigor 1900-01-01). ECO.mob objective: 1200 electric vehicles in the State
fleet by 2019. -/
def cumpreEcoMob215 (veiculosParqueEstado2019 : Nat) : Bool := decide (1200 ≤ veiculosParqueEstado2019)

/-! ## Art. 218 -/

/-- Source: Lei 114/2017 [corpo] art. 218 (vigor 1900-01-01). Cap on the consigned ISP revenue from coloured diesel:
10 000 000 €. -/
def teto218 : Cents := 10000000 * euro

/-- Source: Lei 114/2017 [corpo] art. 218 (vigor 1900-01-01). Consigned amount: the 2018 revenue, up to the cap. -/
def consignado218 (receita : Cents) : Cents := max 0 (min receita teto218)

/-- Source: Lei 114/2017 [corpo] art. 218 (vigor 1900-01-01). Split between PDR 2020 and MAR 2020 in
proportion to the European funds; returns (PDR, MAR), or `none` when there are no funds. -/
def reparticao218 (consignado fundosPDR fundosMAR : Cents) : Option (Cents × Cents) :=
  if fundosPDR + fundosMAR ≤ 0 then none
  else
    let pdr := consignado * fundosPDR / (fundosPDR + fundosMAR)
    some (pdr, consignado - pdr)

theorem consignado218_teto (r : Cents) : 0 ≤ consignado218 r ∧ consignado218 r ≤ teto218 := by
  unfold consignado218 teto218 euro
  simp only [Int.min_def, Int.max_def]
  unfold Cents
  constructor <;> (repeat' split) <;> omega

/-! ## Art. 219 -/

/-- Source: Lei 114/2017 [corpo] art. 219 (vigor 1900-01-01). Increase of 0,03 €/l (3 cents) for small farmers,
aquaculturists and small fishing using coloured diesel with annual consumption up to 1000 l. -/
def majoracao219 (pequenoUtilizador : Bool) (consumoAnualLitros : Nat) : Cents :=
  if pequenoUtilizador && decide (consumoAnualLitros ≤ 1000) then 3 * (consumoAnualLitros : Int) else 0

/-- Cliff: at 1000 l the increase is 30 €, at 1001 l it is nothing. -/
theorem majoracao219_degrau : majoracao219 true 1000 = 3000 ∧ majoracao219 true 1001 = 0 := by decide

/-- The increase is never above 30 €. -/
theorem majoracao219_max (b : Bool) (n : Nat) : majoracao219 b n ≤ 30 * euro := by
  unfold majoracao219 euro
  unfold Cents
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    omega
  · omega

/-! ## Art. 232 -/

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 2 (vigor 1900-01-01). Percentage points of the IRC rates consigned to the
FEFSS: 0,5 (2018), 1 (2019), 1,5 (2020), 2 (2021 and after, n.º 1); nothing before 2018. -/
def pp232 (ano : Nat) : Rate :=
  if ano < 2018 then 0 else if ano = 2018 then 500 else if ano = 2019 then 1000
  else if ano = 2020 then 1500 else 2000

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 1 (vigor 1900-01-01). Consigned revenue: IRC revenue × p.p. / rate. -/
def consignada232 (ano : Nat) (receitaIRC : Cents) (taxaIRC : Rate) : Cents :=
  if taxaIRC ≤ 0 then 0 else receitaIRC * pp232 ano / taxaIRC

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 3 (vigor 1900-01-01). Also n.º 5: in-year transfer of 50 % of the
consignment computed on the budgeted IRC revenue (mapa I). -/
def antecipada232 (ano : Nat) (receitaOrcamentada : Cents) (taxa : Rate) : Cents :=
  consignada232 ano receitaOrcamentada taxa / 2

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 4 (vigor 1900-01-01). Also n.º 5: next-year settlement, the consignment
on the assessed IRC minus the advance. -/
def acerto232 (ano : Nat) (receitaLiquidada receitaOrcamentada : Cents) (taxa : Rate) : Cents :=
  consignada232 ano receitaLiquidada taxa - antecipada232 ano receitaOrcamentada taxa

/-- Source: Lei 114/2017 [corpo] art. 232 n.º 5 (vigor 1900-01-01). Total transferred in a year: this year's advance
plus the settlement of the previous year (from 2019). -/
def transferenciaNoAno232 (ano : Nat) (orcAno liquidadaAnterior orcAnterior : Cents) (taxa : Rate) : Cents :=
  antecipada232 ano orcAno taxa + (if 2019 ≤ ano then acerto232 (ano - 1) liquidadaAnterior orcAnterior taxa else 0)

/-- Advance plus settlement equal the consignment on the assessed revenue. -/
theorem antecipada_acerto232 (a : Nat) (l o : Cents) (t : Rate) :
    antecipada232 a o t + acerto232 a l o t = consignada232 a l t := by
  unfold acerto232; unfold Cents; omega

/-- The consigned percentage points never decrease. -/
theorem pp232_monotona (a b : Nat) (h : a ≤ b) : pp232 a ≤ pp232 b := by
  unfold pp232
  unfold Rate
  (repeat' split) <;> omega

/-- The settlement can be negative (assessed revenue under half the budgeted figure). -/
theorem acerto232_pode_ser_negativo : acerto232 2018 100000 300000 21000 < 0 := by decide

/-! ## Art. 234 -/

/-- Source: Lei 114/2017 [corpo] art. 234 n.º 1 (vigor 1900-01-01). Also n.º 3: internal results
included in the group's taxable profit: one quarter of the pending results, or all of them if the
group regime ceases or is renounced. `periodoInclusao234` gives the period. -/
def incluido234 (pendente : Cents) (cessacao : Bool) : Cents :=
  if cessacao then pendente else pendente / 4

/-- Source: Lei 114/2017 [corpo] art. 234 n.º 1 (vigor 1900-01-01). Also n.º 3: start of the period
in which the results are included: the first on or after 1 January 2018, or, on cessation or waiver
during it, the last period in which the group regime applies («no último período de tributação em
que aquele regime se aplique»). -/
def periodoInclusao234 (primeiroPeriodo : Date) (ultimoDoRegime : Option Date) : Date :=
  ultimoDoRegime.getD primeiroPeriodo

/-- 400 000 € pending and a waiver told in March 2018, with effect at the end of the 2017 period:
the whole amount goes to 2017. -/
example : periodoInclusao234 ⟨2018, 1, 1⟩ (some ⟨2017, 1, 1⟩) = ⟨2017, 1, 1⟩ ∧
    incluido234 40000000 true = 40000000 := by
  decide

/-- Source: Lei 114/2017 [corpo] art. 234 n.º 1 (vigor 1900-01-01). Remainder that stays under the transitional regime. -/
def remanescente234 (pendente : Cents) (cessacao : Bool) : Cents := pendente - incluido234 pendente cessacao

/-- Source: Lei 114/2017 [corpo] art. 234 n.º 2 (vigor 1900-01-01). Autonomous payment on account (10⁻⁵ cent): the
art. 87 n.º 1 rate (input) on the results included under n.º 1, for a group that keeps the regime.
-/
def pagamentoAutonomo234 (pendente : Cents) (taxaArt87 : Rate) : Int := scaled (incluido234 pendente false) taxaArt87

/-- Source: Lei 114/2017 [corpo] art. 234 n.º 2 (vigor 1900-01-01). (year, month) of the payment: July 2018, or the
7th month of the first period starting after 1 January 2018 in the art. 8 n.os 2-3 cases. -/
def mesPagamento234 (periodoEspecial : Bool) (inicioPeriodo : Date) : Nat × Nat :=
  if periodoEspecial then let d := addMonths inicioPeriodo 6; (d.y, d.m) else (2018, 7)

/-- Without cessation, the included quarter and the remainder add up to the pending results, and the remainder is at least three times the quarter. -/
theorem incluido234_quarto (p : Cents) :
    incluido234 p false + remanescente234 p false = p ∧ 3 * incluido234 p false ≤ remanescente234 p false := by
  unfold remanescente234 incluido234
  simp only [Bool.false_eq_true, ite_false]
  unfold Cents at *
  omega

/-! ## Art. 250 -/

/-- Health service receiving the soft-drinks tax. -/
inductive Destino250 where
  | sns | srsMadeira | srsAcores
  deriving DecidableEq, Repr

/-- Source: Lei 114/2017 [corpo] art. 250 n.º 1 (vigor 1900-01-01). Destination by the circumscription where the
drinks are released for consumption. -/
def destino250 : Localizacao → Destino250
  | .continente => .sns
  | .madeira => .srsMadeira
  | .acores => .srsAcores

/-- Source: Lei 114/2017 [corpo] art. 250 n.º 5 (vigor 1900-01-01). AT retains 3 % of the tax product (10⁻⁵ cent);
returns (AT retention, amount consigned to health). -/
def reparticao250 (produto : Cents) : Int × Int := (scaled produto 3000, scaled produto 97000)

/-! ## Art. 251 -/

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 1 (vigor 1900-01-01). Products NC 2701, 2702, 2704 used in electricity,
cogeneration or town-gas production by entities whose main activity that is. -/
def abrangido251 (codigoNC : Nat) (usoProducao atividadePrincipal : Bool) : Bool :=
  (codigoNC == 2701 || codigoNC == 2702 || codigoNC == 2704) && usoProducao && atividadePrincipal

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 2 (vigor 1900-01-01). Also n.º 1: percentage of the ISP and CO2 rates
applied: 10 % (2018), 25 % (2019), 50 % (2020), 75 % (2021), 100 % (2022 on); not applicable before 2018. -/
def percentagem251 (ano : Nat) : Option Rate :=
  if ano < 2018 then none else if ano = 2018 then some 10000 else if ano = 2019 then some 25000
  else if ano = 2020 then some 50000 else if ano = 2021 then some 75000 else some 100000

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 1 (vigor 1900-01-01). Rate due (10⁻⁵ of the rate unit) on a covered
product, from the full ISP or CO2 rate. -/
def taxaDevida251 (ano : Nat) (taxaPlena : Int) : Option Int := (percentagem251 ano).map (scaled taxaPlena)

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 3 (vigor 1900-01-01). Split of the revenue: 50 % to the Fundo para a
Sustentabilidade Sistémica do Setor Energético, 50 % to the Fundo Ambiental; returns (FSSSSE, Fundo Ambiental). -/
def reparticao251 (receita : Cents) : Cents × Cents := (receita / 2, receita - receita / 2)

/-- Source: Lei 114/2017 [corpo] art. 251 n.º 6 (vigor 1900-01-01). Pass-through to final consumers is barred in 2018. -/
def repercussaoPermitida251 (ano : Nat) : Bool := ano != 2018

/-- From 2019 the percentage is higher than in 2018 and pass-through is no longer barred. -/
theorem repercussao251_so_proibida_2018 (a : Nat) (h : 2019 ≤ a) :
    repercussaoPermitida251 a = true ∧ ∃ p, percentagem251 a = some p ∧ 10000 < p := by
  unfold repercussaoPermitida251 percentagem251
  refine ⟨by simp; omega, ?_⟩
  repeat (first | (split; rename_i hh; first | omega | skip) | exact ⟨_, rfl, by decide⟩)

/-! ## Art. 265 -/

/-- Source: Lei 114/2017 [corpo] art. 265 n.º 1 (vigor 1900-01-01). Deadline for the Government's bill: 90 days from
the entry into force. -/
def prazo265 : Date := fimDoPrazo entradaEmVigor 90

/-- The 90th day is Easter Sunday, 1 April 2018. -/
example : prazo265 = ⟨2018, 4, 2⟩ := by decide +kernel

/-- Source: Lei 114/2017 [corpo] art. 265 n.º 3 (vigor 1900-01-01). Date at which the diploma must be in force. -/
def dataLimite265 : Date := ⟨2018, 7, 1⟩

/-- Source: Lei 114/2017 [corpo] art. 265 n.º 2 (vigor 1900-01-01). Also n.º 3: whether a benefit of art. 226 n.º 1
Lei 42/2016 is still in force on day `d`, given the diploma's entry into force (if any) and whether it contains a
norm corresponding to the benefit. -/
def beneficioVigente265 (entradaDiploma : Option Date) (temNormaCorrespondente : Bool) (d : Date) : Bool :=
  match entradaDiploma with
  | some e =>
    if e ≤ dataLimite265 then (if temNormaCorrespondente then decide (d < e) else true)
    else decide (d < dataLimite265)
  | none => decide (d < dataLimite265)

/-- Literal reading: a diploma in force by 1 July 2018 with no corresponding norm leaves the benefit extended on every
later day. -/
theorem beneficio265_sem_norma_sem_termo (e d : Date) (h : e ≤ dataLimite265) :
    beneficioVigente265 (some e) false d = true := by
  simp [beneficioVigente265, h]

/-- Without a diploma in force on 1 July 2018 the benefit is not in force from that day. -/
theorem beneficio265_caduca (e : Option Date) (b : Bool) (d : Date)
    (he : ∀ x, e = some x → dataLimite265 < x) (hd : dataLimite265 ≤ d) :
    beneficioVigente265 e b d = false := by
  unfold beneficioVigente265
  have hd' : ¬ d < dataLimite265 := by
    show ¬ (d.key < dataLimite265.key); have : dataLimite265.key ≤ d.key := hd; omega
  cases e with
  | none => simp [hd']
  | some x =>
    have hx := he x rfl
    have : ¬ x ≤ dataLimite265 := by
      show ¬ (x.key ≤ dataLimite265.key); have : dataLimite265.key < x.key := hx; omega
    simp [this, hd']

/-! ## Art. 283 -/

/-- Source: Lei 114/2017 [corpo] art. 283 n.º 1 (vigor 1900-01-01). Surcharge per litre in micro-euros: 0,007 €/l on
petrol (7000), 0,0035 €/l on road and coloured diesel (3500); product in micro-euros. -/
def produto283 (litrosGasolina litrosGasoleo : Nat) : Int := 7000 * (litrosGasolina : Int) + 3500 * (litrosGasoleo : Int)

/-- Source: Lei 114/2017 [corpo] art. 283 n.º 1 (vigor 1900-01-01). Annual cap of the consignment to the DL 63/2004
fund: 30 000 000 €, in micro-euros. -/
def teto283 : Int := 30000000 * 1000000

/-- Source: Lei 114/2017 [corpo] art. 283 n.º 3 (vigor 1900-01-01). AT retention: 3 % of the product of the surcharge
(exact, since the product is a multiple of 100 micro-euros). -/
def retencao283 (produto : Int) : Int := produto * 3 / 100

/-- Source: Lei 114/2017 [corpo] art. 283 n.º 1 (vigor 1900-01-01). Also n.º 3: amount to the fund, reading "retention
first, then the cap". -/
def fundo283 (produto : Int) : Int := min (produto - retencao283 produto) teto283

/-- Source: Lei 114/2017 [corpo] art. 283 n.º 1 (vigor 1900-01-01). Amount to the fund, reading "cap on the gross
product". -/
def fundo283Alt (produto : Int) : Int := min produto teto283

/-- The two readings coincide whenever the product net of retention reaches the cap. -/
theorem fundo283_leituras_coincidem (p : Int) (h : teto283 ≤ p - retencao283 p) :
    fundo283 p = fundo283Alt p := by
  unfold fundo283 fundo283Alt
  unfold retencao283 teto283 at *
  simp only [Int.min_def]
  (repeat' split) <;> omega

/-- Below the cap they differ, e.g. on 10 000 000 l of petrol (70 000 € of surcharge, 2 100 € of retention). -/
theorem fundo283_leituras_diferem :
    fundo283 (produto283 10000000 0) = 67900000000 ∧ fundo283Alt (produto283 10000000 0) = 70000000000 := by
  decide

/-- Under the second reading, the fund and the 3 % of the AT add up to more than the product exactly
when 97 % of it is below the cap. The product is a multiple of 100 micro-euros. -/
theorem fundo283Alt_excede_iff (centena : Int) (h : 0 < centena) :
    100 * centena < fundo283Alt (100 * centena) + retencao283 (100 * centena) ↔
      97 * centena < teto283 := by
  unfold fundo283Alt retencao283 teto283
  omega

end Law.Acts.Lei_114_2017.P031
