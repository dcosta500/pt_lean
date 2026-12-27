import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 041: arts. 247 to 327

## Articles formalized
art. 247 (ISP on coloured gas oil: up to 10 000 000 € to PDR 2020 / Mar 2020; 30 000 000 € to the Fundo Ambiental, 3 %
AT retention), 248 (2022 supplement of 0,06 €/l for small users up to 2 000 l a year), 258 (2022 petrol / LPG discount
for small-scale fishing and sea-salt extraction, 30-day portaria deadline), 263 (25 municipal veterinarians by the end of
2022), 266 (TdC certification and parecer by 30 June of the next year), 269 (large rural fires: ≥ 4 500 ha or ≥ 10 % of
the concelho; exemptions and exclusions from TdC prior review), 270 n.º 3 (accessibility data by 2023-03-31),
273 (at least 20 sign-language interpreters in 2022), 280 (IRS art. 12.º-A window and sunset, withholding on half,
option deadline end of July 2022, art. 12.º-B cohorts, arts. 22/55/72 from 2023 income, +200 € on the art. 70 n.º 1
value for 2021 income), 285 (FEFSS: 2 p.p. of IRC; settlement plus 50 % advance), 291 (VAT authorizations: 1 MW
self-consumption condition, Council approval, one-year duration), 296 (soft-drinks tax to the SNS by circunscrição, 3 %
AT retention), 297 (ISP / CO2 add-on schedules for electricity production, CO2 price min(30 € − p, 5 €), CELE and
biofuel exclusions, revenue split), 300 (ISV regime for vehicles of Ukrainian temporary-protection beneficiaries),
308 (environmental IRS deduction authorization: 500 € per household), 309 (interior job-creation deduction
authorization: 20 % above the RMMG, capped at the coleta), 310 (startup gains regime up to 100 000 €), 314 (90-day
deadline for the forest contribution decree-law), 316 (SAF-T / ATCUD 120 % deduction, clawback plus 5 %, SMEs only),
321 (August deadlines), 324 (0,5 % IRS consignment to youth associations), 325 (JMJ donations: 140 % expense, 30 % IRS
deduction), 327 (child guarantee supplement: the gap up to the CIRS art. 78.º-A maximum).

Triaged: art. 256 (programme mandate with an aspirational 15 % target; nothing decidable).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`); percentages are kept exact with `Law.scaled` (10⁻⁵ cent).
* Values outside this batch (ISP and CO2 rates, the CIEC art. 92.º-A n.º 2 price, the CIRS art. 70 n.º 1 value, the
  CIRS art. 78.º-A maximum, the RMMG, the coleta, entry into force of this law) are parameters. Judgment facts
  (category of small farmer, "estritamente necessário", Council approval, despachos) are `Bool` inputs.
* Art. 248: the 2 000 l ceiling is read as an eligibility condition on annual consumption, and the supplement as
  0,06 € on every litre consumed. This gives a cliff at 2 001 l (`art248_degrau`); it is how the text is drafted.
* Art. 258: the discount per unit of petrol / LPG equals the per-litre gas-oil reduction (general rate minus the
  CIEC art. 93 n.º 3 b) rate); units of LPG (kg vs l) are not reconciled by the text and are not modelled. N.º 3 is
  read as extending the whole regime of n.º 1 and 2, including its "até à aprovação do regime" condition.
* Art. 263 and 273: "a nomeação de 25" / "pelo menos, 20" read as minimum counts by the end of 2022.
* Art. 269 n.º 2: one burnt area and the area of the concelho hit, both in ares. Compared with Lei 71/2018 art. 255
  n.º 4 (read in the DB), the definition is identical (`art269_igual_2019`). The 2022 exemption list of n.º 3 is longer
  (DFCI, PNGIFR, foreign deployments, school digitalisation) than the 2019 PIDFCI exemption.
* Art. 280 n.º 1: window = first qualifying year and four more; sunset after all effects for the 2023 cohort, i.e.
  through 2027. Under that literal reading a 2024 entrant would get only four years (`anos_coorte_2024`); CIRS
  art. 12.º-A itself (which may close entry) is not modelled. Not a finding.
* Art. 280 n.º 2: withholding at the despacho rate on half the income; exact only when the income in cents is even
  (`retencao12A_par`), otherwise rounded down at 10⁻⁵ cent.
* Art. 280 n.º 3–4: "até ao final de julho de 2022": 2022-07-31 is a Sunday, so the last day is
  2022-08-01; the alternative art. 60 CIRS period of
  n.º 4 is a `Bool` input.
* Art. 285 n.º 1: "dois pontos percentuais das taxas" applied to the taxable base = 2 % of the matéria coletável.
  N.º 2/3: year-Y transfer = (liquidated Y−1 − transferred Y−1) + 50 % of the budgeted consigned revenue of Y; over two
  years advance plus settlement equal the liquidated amount (`fefss_soma`).
* Art. 297: each alteration "a partir de 1 de janeiro de cada ano" is read as lasting until the next one, so the last
  listed percentage persists (100 % from 2025 for n.º 6 and n.º 10, 50 % from 2024 for n.º 8). N.º 1 states only 2022.
  Compared with Lei 75-B/2020 art. 389 (2021 Budget, read in the DB), every schedule for 2022 and later is the same
  (`art297_igual_2021`); n.º 2 keeps the 30 € reference and 5 € cap.
* Art. 297 n.º 2: price = min(30 € − p, 5 €), p from CIEC art. 92.º-A n.º 2; the text does not say what happens if
  p > 30 € (the formula turns negative, `precoCO2_negativo`). Not a finding: the CIEC price is not in this batch.
* Art. 300 n.º 4: "uma vez em cada 10 anos" read as: no previous exemption granted for this beneficiary in the
  10 preceding calendar years (by year). Day periods of n.º 6–7 are calendar days from cessation.
* Art. 309 n.º 2 a): "20 % dos gastos ... que excedam o valor da retribuição mínima" read two ways: 20 % of the part
  above the RMMG (A) or 20 % of the whole cost of jobs paid above the RMMG (B). They differ (`leituras309_diferem`).
  This is only the sense of an authorization: noted, not a finding.
* Art. 316: the deduction is 120 % of the costs; the clawback of n.º 4 adds back the extra 20 % plus 5 % of it, i.e.
  21 % of the costs (`acrescimo316_21pct`).
* Art. 321 n.º 4: first working day of September = first Monday–Friday from 1 September; public holidays are not
  modelled. The article states no year, so it is modelled for any year.
* Art. 327: supplement = max(0, maximum deduction − (family allowance + deduction obtained)); the sum then reaches the
  maximum exactly (`complemento_atinge_maximo`).
* Arts. 266, 280 n.os 3 and 4 and 327 n.º 4: a last day on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`). So do the ends of the periods of arts. 258
  n.º 4, 300 n.os 6 and 7 and 314, all consecutive days. For art. 300 the other reading: working
  days (Código do Procedimento Administrativo, art. 87). The release of art. 300 n.os 6 and 7 is
  illegal only once that period has passed, on the day `hoje`, without a request in time for an
  allowed destination. Art. 321 n.º 1: 31 August does not pass,
  because the text says "independentemente de ser útil". The 25 August of n.º 2 is written
  without passing, because the rule is for August 2022, when it is a Thursday. In a year in which it
  is a Sunday, `prazoDeclaracaoRemuneracoes` would have to pass it.

## Findings
None.

## Notes (not findings)
* Art. 297 n.º 11: the CELE exclusion from the CO2 add-on covers n.º 3, 5, 7 and 9 but not n.º 1 (coal etc.), so coal
  used in CELE installations still pays the 100 % add-on (`cele_nao_isenta_n1`). Same structure in Lei 75-B/2020
  art. 389 n.º 12 (n.º 4, 6, 8, 10, again not n.º 1); a policy choice, not an error.
* Art. 297 n.º 13 vs n.º 15: n.º 13 splits revenue "decorrente da aplicação dos números anteriores" (which includes
  n.º 9) 50 % to the SEN, while n.º 15 consigns n.º 9 revenue to the Fundo Ambiental. Both readings send everything to
  the Fundo Ambiental; they differ only in whether half of the n.º 9 revenue goes to the SEN line
  (`leituras_n9_diferem`). The 2021 text has the same pair (art. 389 n.º 14 and 16).
* Art. 247: the 3 % retention on the 30 000 000 € is 900 000 € (`retencao247`).
* Art. 266: certification and parecer share the same deadline.
* Art. 316 n.º 4 refers to "respetivos períodos referidos nas alíneas a) e b)", but b) names only a date
  (2023-01-01), not a period; the ATCUD condition is modelled as a `Bool`.

## Left out
Art. 247 n.º 1 preferences and proportion of European funds (judgment); 258 n.º 4 portaria content; 269 n.º 3–4 detail
of each category (inputs); 270 n.º 1, 2, 4 (programmatic); 285 b) reference to mapa 5; 291 n.º 2 (content of the list);
296 n.º 3 capitation portaria; 297 n.º 14, 16; 300 n.º 3 documents beyond a `Bool`; 308 n.º 1 list of expenses;
309 b), 310 n.º 1, 2 a), b), d); 321 n.º 3 (same rule as n.º 1 for FCT/FGCT); 324 regulation; 327 n.º 2, 5, 6.
-/

namespace Law.Acts.Lei_12_2022.P041

open Law
open Law.Prazos (emFalta passaFim)

/-! ## Art. 247 -/

/-- Source: Lei 12/2022 [corpo] art. 247 n.º 1 (vigor 1900-01-01). In 2022 ISP revenue on coloured and marked gas oil is
consigned to the national counterpart of PDR 2020 / Mar 2020 up to 10 000 000 €. -/
def consignacaoPDR (ano : Nat) (receitaColorido : Cents) : Cents :=
  if ano = 2022 then max 0 (min receitaColorido 1000000000) else 0

/-- Source: Lei 12/2022 [corpo] art. 247 n.º 2 (vigor 1900-01-01). In 2022, 30 000 000 € a year of ISP on petrol, road
gas oil and coloured gas oil are consigned to the Fundo Ambiental. -/
def consignacaoFundoAmbiental (ano : Nat) : Cents := if ano = 2022 then 3000000000 else 0

/-- Source: Lei 12/2022 [corpo] art. 247 n.º 3 (vigor 1900-01-01). AT retains 3 % of the n.º 2 amount (10⁻⁵ cent). -/
def retencaoAT247 (ano : Nat) : Int := scaled (consignacaoFundoAmbiental ano) 3000

/-- Source: Lei 12/2022 [corpo] art. 247 n.º 2, n.º 3 (vigor 1900-01-01). Net amount for the Fundo Ambiental (10⁻⁵ cent). -/
def liquidoFundoAmbiental247 (ano : Nat) : Int :=
  consignacaoFundoAmbiental ano * 100000 - retencaoAT247 ano

theorem retencao247 : retencaoAT247 2022 = 90000000 * 100000 ∧
    liquidoFundoAmbiental247 2022 = 2910000000 * 100000 := by decide

theorem consignacaoPDR_teto (ano : Nat) (r : Cents) : consignacaoPDR ano r ≤ 1000000000 := by
  unfold consignacaoPDR; simp only [Cents] at *; split <;> omega

/-! ## Art. 248 -/

/-- Source: Lei 12/2022 [corpo] art. 248 (vigor 1900-01-01). In 2022, small farmers, family-farming holders, small
aquaculture and small-scale fishing using coloured gas oil with annual consumption up to 2 000 l are eligible. -/
def elegivel248 (ano : Nat) (categoriaElegivel : Bool) (consumoAnualLitros : Nat) : Bool :=
  ano == 2022 && categoriaElegivel && decide (consumoAnualLitros ≤ 2000)

/-- Source: Lei 12/2022 [corpo] art. 248 (vigor 1900-01-01). Supplement of 0,06 € per litre on top of the CIEC art. 93
n.º 3 c) reduced rate. -/
def majoracao248 (ano : Nat) (categoriaElegivel : Bool) (consumoAnualLitros : Nat) : Cents :=
  if elegivel248 ano categoriaElegivel consumoAnualLitros then 6 * (consumoAnualLitros : Int) else 0

theorem art248_teto (ano : Nat) (c : Bool) (l : Nat) : majoracao248 ano c l ≤ 12000 := by
  unfold majoracao248 elegivel248
  simp only [Cents]
  split
  · rename_i h; simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h; omega
  · omega

/-- Cliff: 2 000 l gives 120 €, 2 001 l gives nothing. -/
theorem art248_degrau : majoracao248 2022 true 2000 = 12000 ∧ majoracao248 2022 true 2001 = 0 := by decide

/-! ## Art. 258 -/

inductive Beneficiario258 | pequenaPesca | salMarinho | outro
  deriving DecidableEq, Repr

inductive Combustivel258 | gasolina | gpl
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 258 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Until the regime of Lei 114/2017
art. 220 n.º 3 is approved, in 2022 small-scale fishing (and, by n.º 3, sea-salt extraction) get a discount on petrol
(n.º 1) and LPG (n.º 2). -/
def abrangido258 (ano : Nat) (regimeAprovado : Bool) (b : Beneficiario258) (_c : Combustivel258) : Bool :=
  ano == 2022 && !regimeAprovado && (b == .pequenaPesca || b == .salMarinho)

/-- Source: Lei 12/2022 [corpo] art. 258 n.º 1, n.º 2 (vigor 1900-01-01). Discount equal to the reduction of the gas-oil
rate for fishing (CIEC art. 93 n.º 3 b)): general rate minus fishing rate, per unit, times quantity. -/
def desconto258 (ano : Nat) (regimeAprovado : Bool) (b : Beneficiario258) (c : Combustivel258)
    (taxaGasoleoGeral taxaGasoleoPesca : Int) (quantidade : Nat) : Int :=
  if abrangido258 ano regimeAprovado b c then (taxaGasoleoGeral - taxaGasoleoPesca) * quantidade else 0

/-- Source: Lei 12/2022 [corpo] art. 258 n.º 4 (vigor 1900-01-01). Regulating portaria within 30 days of entry into
force of this law. -/
def prazoPortaria258 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 30)

/-- The 30th day, 10 July 2022, is a Sunday. -/
example : prazoPortaria258 ⟨2022, 6, 10⟩ = ⟨2022, 7, 11⟩ := by decide +kernel

/-- Petrol and LPG get the same discount per unit. -/
theorem desconto258_igual_gasolina_gpl (a : Nat) (r : Bool) (b : Beneficiario258) (g p : Int) (q : Nat) :
    desconto258 a r b .gasolina g p q = desconto258 a r b .gpl g p q := rfl

/-! ## Art. 263 -/

/-- Source: Lei 12/2022 [corpo] art. 263 (vigor 1900-01-01). By the end of 2022 the Government appoints 25 municipal
veterinarians as local veterinary health authority (DL 116/98). Count of appointments made by `data`. -/
def cumpre263 (nomeacoes : Nat) (data : Date) : Bool :=
  decide (25 ≤ nomeacoes) && decide (data ≤ (⟨2022, 12, 31⟩ : Date))

/-! ## Art. 266 -/

/-- Source: Lei 12/2022 [corpo] art. 266 n.º 1, n.º 2 (vigor 1900-01-01). Deadline for the TdC certification (n.º 1) and,
while the LEO is not fully in force, the parecer (n.º 2) on the accounts of year `y`: 30 June of `y + 1`. -/
def prazoTdC266 (y : Nat) : Date := passaFim ⟨y + 1, 6, 30⟩

/-- 30 June 2024 is a Sunday. -/
example : prazoTdC266 2023 = ⟨2024, 7, 1⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 266 n.º 2 (vigor 1900-01-01). A parecer is due only while the LEO is not fully in
force; certification (n.º 1) is always due. Returns (certificação devida, parecer devido). -/
def deveres266 (leoPlenamenteEmVigor : Bool) : Bool × Bool := (true, !leoPlenamenteEmVigor)

/-- Source: Lei 12/2022 [corpo] art. 266 n.º 1, n.º 2 (vigor 1900-01-01). An act issued on `emissao` is on time. -/
def atempado266 (y : Nat) (emissao : Date) : Bool := decide (emissao ≤ prazoTdC266 y)

/-! ## Art. 269 -/

structure Incendio where
  rural : Bool
  areaArdidaAres : Nat
  areaConcelhoAres : Nat

/-- Source: Lei 12/2022 [corpo] art. 269 n.º 2 (vigor 1900-01-01). Large fire: rural, with burnt area ≥ 4 500 ha or
≥ 10 % of the area of the concelho hit (areas in ares). -/
def grandeIncendio (i : Incendio) : Bool :=
  i.rural && (decide (450000 ≤ i.areaArdidaAres) || decide (i.areaConcelhoAres ≤ 10 * i.areaArdidaAres))

/-- Source: Lei 71/2018 [corpo] art. 255 n.º 4 (vigor 1900-01-01). The 2019 definition: rural fires with burnt area
≥ 4 500 hectares or ≥ 10 % of the concelho hit. -/
def grandeIncendio2019 (i : Incendio) : Bool :=
  i.rural && (decide (4500 * 100 ≤ i.areaArdidaAres) || decide (i.areaConcelhoAres * 10 ≤ i.areaArdidaAres * 100))

theorem art269_igual_2019 (i : Incendio) : grandeIncendio i = grandeIncendio2019 i := by
  unfold grandeIncendio grandeIncendio2019
  have h : (i.areaConcelhoAres ≤ 10 * i.areaArdidaAres) ↔ (i.areaConcelhoAres * 10 ≤ i.areaArdidaAres * 100) := by
    omega
  simp only [Nat.reduceMul, h]

/-- Source: Lei 12/2022 [corpo] art. 269 n.º 1 (vigor 1900-01-01). For CCP art. 24 n.º 1 c) and LOPTC art. 45 n.º 5,
a large fire is an unforeseeable event, to the extent strictly necessary and for imperative urgency. -/
def acontecimentoImprevisivel (i : Incendio) (estritamenteNecessario urgenciaImperiosa : Bool) : Bool :=
  grandeIncendio i && estritamenteNecessario && urgenciaImperiosa

inductive Isencao269
  /-- n.º 3: DFCI and structural prevention -/
  | combateIncendios
  /-- n.º 3: Plano Nacional de Gestão Integrada de Fogos Rurais -/
  | pngifr
  /-- n.º 3: logistic support of deployed national forces -/
  | forcasDestacadas
  /-- n.º 3: Medida 1, school digitalisation -/
  | digitalizacaoEscolas
  /-- n.º 4 a): decentralisation transfers -/
  | transferenciaDescentralizacao
  /-- n.º 4 b): acts under contracts-programme between local authorities / local SOEs -/
  | contratoProgramaLocal
  /-- n.º 4 c): delegation contracts and execution agreements (Lei 75/2013 anexo I) -/
  | delegacaoCompetencias
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 269 n.º 3, n.º 4 a), b), c) (vigor 1900-01-01). A contract otherwise subject to
LOPTC arts. 46 ff. goes to TdC prior review unless exempt (n.º 3) or excluded (n.º 4); successive and concomitant
review are kept in both cases. -/
def sujeitoFiscalizacaoPrevia (sujeitoLOPTC : Bool) (cat : Isencao269) : Bool :=
  sujeitoLOPTC && cat == .nenhuma

/-! ## Art. 270 -/

/-- Source: Lei 12/2022 [corpo] art. 270 n.º 3 (vigor 1900-01-01). Public bodies send the accessibility budget data
(questionnaire of the Estrutura de Missão / INR) by 31 March 2023. -/
def envioAtempado270 (envio : Date) : Bool := decide (envio ≤ (⟨2023, 3, 31⟩ : Date))

/-! ## Art. 273 -/

/-- Source: Lei 12/2022 [corpo] art. 273 (vigor 1900-01-01). In 2022 at least 20 Portuguese sign-language interpreters
are available for the national pool. -/
def cumpre273 (ano interpretes : Nat) : Bool := ano != 2022 || decide (20 ≤ interpretes)

/-! ## Art. 280 -/

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 1 (vigor 1900-01-01). CIRS art. 12.º-A applies to income of year `ano` for
a taxpayer first qualifying in `primeiro`: that year and the four following, and the regime ends once all effects for
the 2023 cohort are produced (through 2027). -/
def abrangido12A (primeiro ano : Nat) : Bool :=
  decide (primeiro ≤ ano ∧ ano ≤ primeiro + 4 ∧ ano ≤ 2023 + 4)

def anosAbrangidos12A (primeiro : Nat) : Nat :=
  ((List.range 10).filter fun k => abrangido12A primeiro (primeiro + k)).length

theorem anos_coortes_ate_2023 : anosAbrangidos12A 2022 = 5 ∧ anosAbrangidos12A 2023 = 5 := by decide

/-- Literal reading: a 2024 cohort (if CIRS art. 12.º-A admitted it) would get only four years. -/
theorem anos_coorte_2024 : anosAbrangidos12A 2024 = 4 := by decide

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 2 (vigor 1900-01-01). Withholding on art. 12.º-A income: the despacho rate
(CIRS arts. 99.º-F, 101.º) applied to half the income paid (10⁻⁵ cent). -/
def retencao12A (rendimento : Cents) (taxa : Rate) : Int := scaled rendimento taxa / 2

theorem retencao12A_par (r t : Int) (h : r % 2 = 0) :
    retencao12A r t = scaled (r / 2) t := by
  unfold retencao12A scaled
  obtain ⟨k, rfl⟩ : ∃ k, r = 2 * k := ⟨r / 2, by omega⟩
  rw [show 2 * k * t = 2 * (k * t) by rw [Int.mul_assoc]]
  rw [Int.mul_ediv_cancel_left _ (by decide), Int.mul_ediv_cancel_left _ (by decide)]

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 3, n.º 4 (vigor 1900-01-01). A taxpayer meeting art. 12.º-A in 2021 who
applied for RNH registration by 2022-03-31 may opt for art. 12.º-A: by substituting the art. 57 return already filed
(n.º 3) or by filing it (n.º 4), by the end of July 2022 (n.º 4 also allows another art. 60 CIRS period); opting cancels
the RNH registration. -/
def opcao12AValida (requisitos2021 : Bool) (pedidoRNH : Date) (declaracaoJaEntregue : Bool)
    (dataOpcao : Date) (prazoArt60 : Bool) : Bool :=
  requisitos2021 && decide (pedidoRNH ≤ (⟨2022, 3, 31⟩ : Date)) &&
    (decide (dataOpcao ≤ passaFim ⟨2022, 7, 31⟩) || (!declaracaoJaEntregue && prazoArt60))

/-- 31 July 2022 is a Sunday. -/
example : [⟨2022, 8, 1⟩, ⟨2022, 8, 2⟩].map (opcao12AValida true ⟨2022, 3, 31⟩ true · false) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 5, n.º 6 (vigor 1900-01-01). CIRS art. 12.º-B applies if the first year of
income after a study cycle is 2022 or later, or (remaining period) if the taxpayer opted for CIRS art. 2.º-B (Lei 2/2020
wording) for 2020 and 2021 income. -/
def aplica12B (primeiroAnoAposEstudos : Nat) (optou2B : Bool) : Bool :=
  decide (2022 ≤ primeiroAnoAposEstudos) || optou2B

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 7 (vigor 1900-01-01). The amendments to CIRS arts. 22, 55 and 72 apply to
income earned from 2023-01-01. -/
def aplicaNovaRedacao22_55_72 (anoRendimentos : Nat) : Bool := decide (2023 ≤ anoRendimentos)

/-- Source: Lei 12/2022 [corpo] art. 280 n.º 8 (vigor 1900-01-01). For IRS on 2021 income (liquidated in 2022), 200 € are
added to the CIRS art. 70 n.º 1 value; from 2022 income the article applies again unchanged. -/
def valorArt70 (anoRendimentos : Nat) (valorBase : Cents) : Cents :=
  if anoRendimentos = 2021 then valorBase + 20000 else valorBase

/-! ## Art. 285 -/

/-- Source: Lei 12/2022 [corpo] art. 285 n.º 1 (vigor 1900-01-01). FEFSS revenue: two percentage points of the CIRC
chapter IV rates, i.e. 2 % of the taxable base (10⁻⁵ cent). -/
def consignadoFEFSS (materiaColetavel : Cents) : Int := scaled materiaColetavel 2000

/-- Source: Lei 12/2022 [corpo] art. 285 n.º 2 a), b), n.º 3 (vigor 1900-01-01). Transfer in year Y (2022, and 2023 on
"com as necessárias adaptações"): IRC liquidated for Y − 1 less what was transferred in Y − 1, plus 50 % of the consigned
IRC budgeted for Y (10⁻⁵ cent). -/
def transferenciaFEFSS (liquidadoAnterior transferidoAnterior orcadoAtual : Cents) : Int :=
  (liquidadoAnterior - transferidoAnterior) * 100000 + scaled orcadoAtual 50000

/-- Whatever was transferred in year Y (`adiantamento`), it plus the settlement part of the Y + 1 transfer equals the IRC
liquidated for Y: the two-step scheme neither loses nor double-counts revenue. -/
theorem fefss_soma (liq adiantamento orcSeguinte : Int) :
    adiantamento * 100000 + (transferenciaFEFSS liq adiantamento orcSeguinte - scaled orcSeguinte 50000)
      = liq * 100000 := by
  unfold transferenciaFEFSS; rw [Int.sub_mul]; omega

/-! ## Art. 291 -/

/-- Source: Lei 12/2022 [corpo] art. 291 n.º 4 (vigor 1900-01-01). Sense of the reverse-charge authorization: VAT persons
with (total or partial) deduction rights become liable when buying self-consumption electricity from units of at most
1 MW, sold by self-consumers in the normal regime only because of those sales. -/
def autoliquidacaoAutoconsumo (adquirenteComDeducao : Bool) (potenciaKW : Nat)
    (vendedorNormalSoPorTransmissoes : Bool) : Bool :=
  adquirenteComDeducao && decide (potenciaKW ≤ 1000) && vendedorNormalSoPorTransmissoes

/-- Source: Lei 12/2022 [corpo] art. 291 n.º 5, n.º 6 (vigor 1900-01-01). The authorizations last the 2022 economic year;
the n.º 3–4 one may be used only after Council approval of the derogation (Directive 2006/112/CE art. 395). -/
def autorizacao291Utilizavel (autoconsumo : Bool) (ano : Nat) (aprovacaoConselho : Bool) : Bool :=
  ano == 2022 && (!autoconsumo || aprovacaoConselho)

/-! ## Art. 296 -/

inductive Circunscricao | continente | madeira | acores
  deriving DecidableEq, Repr

inductive DestinoSaude | acss | srsMadeira | srsAcores
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 296 n.º 2 (vigor 1900-01-01). Soft-drinks tax revenue goes to the SNS (ACSS) or the
regional health services, by the circunscrição of release for consumption. -/
def destino296 : Circunscricao → DestinoSaude
  | .continente => .acss
  | .madeira => .srsMadeira
  | .acores => .srsAcores

/-- Source: Lei 12/2022 [corpo] art. 296 n.º 4 (vigor 1900-01-01). AT retains 3 % of the tax product (10⁻⁵ cent). -/
def retencaoAT296 (produto : Cents) : Int := scaled produto 3000

/-- Source: Lei 12/2022 [corpo] art. 296 n.º 2, n.º 4 (vigor 1900-01-01). Amount left for health (10⁻⁵ cent). -/
def consignadoSaude296 (produto : Cents) : Int := produto * 100000 - retencaoAT296 produto

theorem consignadoSaude296_97 (p : Cents) : consignadoSaude296 p = scaled p 97000 := by
  unfold consignadoSaude296 retencaoAT296 scaled; simp only [Cents] at *; omega

/-! ## Art. 297 -/

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 1 (vigor 1900-01-01). NC 2701, 2702, 2704 used for electricity,
cogeneration or town gas by principal-activity entities: 100 % of the ISP and CO2 add-on rates in 2022 (no other year
is set here). -/
def pctCarvao (ano : Nat) : Option Rate := if ano = 2022 then some 100000 else none

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 3, n.º 4 (vigor 1900-01-01). NC 2710 19 61–69 on the mainland: 75 % in 2022,
100 % from 2023. -/
def pctFuelContinente (ano : Nat) : Rate := if ano ≤ 2022 then 75000 else 100000

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 5, n.º 6 a), b), c) (vigor 1900-01-01). NC 2710 19 41–49 and 61–69 in the
autonomous regions: 37,5 % in 2022, 50 % 2023, 75 % 2024, 100 % 2025 (persisting). -/
def pctRegioes (ano : Nat) : Rate :=
  if ano ≤ 2022 then 37500 else if ano = 2023 then 50000 else if ano = 2024 then 75000 else 100000

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 7, n.º 8 a), b) (vigor 1900-01-01). NC 2711 outside the regions: 20 % in
2022, 40 % 2023, 50 % 2024 (persisting). -/
def pctGasNatural (ano : Nat) : Rate :=
  if ano ≤ 2022 then 20000 else if ano = 2023 then 40000 else 50000

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 9, n.º 10 a), b), c) (vigor 1900-01-01). ARCE installations: CO2 add-on at
10 % in 2022, 30 % 2023, 65 % 2024, 100 % 2025. -/
def pctARCE (ano : Nat) : Rate :=
  if ano ≤ 2022 then 10000 else if ano = 2023 then 30000 else if ano = 2024 then 65000 else 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 1, n.º 3 (vigor 1900-01-01). 2021 Budget: coal etc. 75 % in 2021, 100 %
from 2022. -/
def pctCarvao2021 (ano : Nat) : Rate := if ano ≤ 2021 then 75000 else 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 4, n.º 5 a), b) (vigor 1900-01-01). 2021 Budget: fuel oil on the
mainland 50 % in 2021, 75 % 2022, 100 % 2023. -/
def pctFuelContinente2021 (ano : Nat) : Rate :=
  if ano ≤ 2021 then 50000 else if ano = 2022 then 75000 else 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 6, n.º 7 a), b), c), d) (vigor 1900-01-01). 2021 Budget: regions 25 %
in 2021, 37,5 % 2022, 50 % 2023, 75 % 2024, 100 % 2025. -/
def pctRegioes2021 (ano : Nat) : Rate :=
  if ano ≤ 2021 then 25000 else if ano = 2022 then 37500 else if ano = 2023 then 50000
  else if ano = 2024 then 75000 else 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 8, n.º 9 a), b) (vigor 1900-01-01). 2021 Budget: NC 2711 20 % in 2021
(and 2022), 40 % 2023, 50 % 2024. -/
def pctGasNatural2021 (ano : Nat) : Rate :=
  if ano ≤ 2022 then 20000 else if ano = 2023 then 40000 else 50000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 10, n.º 11 a), b), c), d) (vigor 1900-01-01). 2021 Budget: ARCE 5 % in
2021, 10 % 2022, 30 % 2023, 65 % 2024, 100 % 2025. -/
def pctARCE2021 (ano : Nat) : Rate :=
  if ano ≤ 2021 then 5000 else if ano = 2022 then 10000 else if ano = 2023 then 30000
  else if ano = 2024 then 65000 else 100000

/-- The 2022 Budget keeps, for every year from 2022 on, exactly the schedules announced by the 2021 Budget. -/
theorem art297_igual_2021 :
    pctCarvao 2022 = some (pctCarvao2021 2022) ∧
    ∀ ano, 2022 ≤ ano →
      pctFuelContinente ano = pctFuelContinente2021 ano ∧ pctRegioes ano = pctRegioes2021 ano ∧
      pctGasNatural ano = pctGasNatural2021 ano ∧ pctARCE ano = pctARCE2021 ano := by
  refine ⟨by decide, ?_⟩
  intro ano h
  unfold pctFuelContinente pctFuelContinente2021 pctRegioes pctRegioes2021 pctGasNatural pctGasNatural2021
    pctARCE pctARCE2021
  have h1 : ¬ ano ≤ 2021 := by omega
  by_cases h2 : ano ≤ 2022
  · have : ano = 2022 := by omega
    subst this; decide
  · have h3 : ano ≠ 2022 := by omega
    simp [h1, h2, h3]

/-- The 2022 Budget's step-ups are all non-decreasing over time. -/
theorem art297_monotono (a b : Nat) (h : a ≤ b) :
    pctFuelContinente a ≤ pctFuelContinente b ∧ pctRegioes a ≤ pctRegioes b ∧
    pctGasNatural a ≤ pctGasNatural b ∧ pctARCE a ≤ pctARCE b := by
  unfold pctFuelContinente pctRegioes pctGasNatural pctARCE
  simp only [Rate]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> (repeat' split) <;> omega

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 2 (vigor 1900-01-01). CO2 price for the n.º 1 add-on, cents per tonne:
30 € reference minus the CIEC art. 92.º-A n.º 2 price `p`, at most 5 €. -/
def precoCO2 (p : Cents) : Cents := min (3000 - p) 500

theorem precoCO2_teto (p : Cents) : precoCO2 p ≤ 500 := by unfold precoCO2; simp only [Cents] at *; omega

theorem precoCO2_cinco_iff (p : Cents) : precoCO2 p = 500 ↔ p ≤ 2500 := by unfold precoCO2; simp only [Cents] at *; omega

theorem precoCO2_negativo (p : Cents) (h : 3000 < p) : precoCO2 p < 0 := by unfold precoCO2; simp only [Cents] at *; omega

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 1, n.º 3, n.º 5, n.º 7, n.º 9 (vigor 1900-01-01). Reduced rate: percentage
of the full CIEC art. 92 / 92.º-A rate (10⁻⁵ of the rate's unit). -/
def taxaReduzida (pct : Rate) (taxaPlena : Int) : Int := scaled taxaPlena pct

inductive Numero297 | n1 | n3 | n5 | n7 | n9
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 11, n.º 12 (vigor 1900-01-01). The CO2 add-on does not apply to products of
n.º 3, 5, 7 and 9 used in CELE installations (incl. optional exclusion); n.º 3–10 do not apply to biofuels, biomethane,
green hydrogen and other renewable gases. Returns whether the reduced CO2 add-on of this article applies. -/
def adicionamentoAplica (n : Numero297) (cele renovavel : Bool) : Bool :=
  !(cele && n != .n1) && !(renovavel && n != .n1)

theorem cele_nao_isenta_n1 : adicionamentoAplica .n1 true false = true ∧
    adicionamentoAplica .n3 true false = false := by decide

/-- Source: Lei 12/2022 [corpo] art. 297 n.º 13 a), b), n.º 15 (vigor 1900-01-01). Share of mainland revenue for the SEN
line of the Fundo Ambiental. Reading A: n.º 13 covers all preceding numbers, n.º 9 included (50 %). Reading B: n.º 15 is
special for n.º 9 revenue (0 % to the SEN line). -/
def partilhaSEN (n : Numero297) (leituraEspecialN15 : Bool) : Rate :=
  if n = .n9 && leituraEspecialN15 then 0 else 50000

theorem leituras_n9_diferem : partilhaSEN .n9 false ≠ partilhaSEN .n9 true ∧
    ∀ n, n ≠ .n9 → partilhaSEN n false = partilhaSEN n true := by
  refine ⟨by decide, ?_⟩
  intro n h; cases n <;> simp_all [partilhaSEN]

/-! ## Art. 300 -/

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 1, n.º 8 (vigor 1900-01-01). Beneficiaries of RCM 29-A/2022 temporary
protection (requested from 2022-02-24) owning or holding a vehicle registered in Ukraine. -/
def elegivel300 (beneficiarioRCM veiculoUcraniano : Bool) (pedidoProtecao : Date) : Bool :=
  beneficiarioRCM && veiculoUcraniano && decide ((⟨2022, 2, 24⟩ : Date) ≤ pedidoProtecao)

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 1, n.º 5 (vigor 1900-01-01). Circulation without the CISV art. 20 DAV while
the temporary residence permit is valid, also after an exemption refusal. -/
def circulaSemDAV (elegivel arValida _isencaoIndeferida : Bool) : Bool := elegivel && arValida

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). ISV exemption on release for
consumption, requested by DAV while the permit is valid, with the temporary residence title and registration documents;
one car or motorcycle per beneficiary once in 10 years (CISV arts. 47, 49, 50 not applicable). -/
def isencao300 (elegivel arValida documentos : Bool) (anoPedido : Nat) (ultimaIsencao : Option Nat) : Bool :=
  elegivel && arValida && documentos &&
    match ultimaIsencao with
    | none => true
    | some a => decide (a + 10 ≤ anoPedido)

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 6, n.º 7 (vigor 1900-01-01). After the permit ends, 30 days to act. -/
def prazo300 (cessacao : Date) : Date := passaFim (cessacao.addDays 30)

inductive Papel300 | proprietario | detentor
  deriving DecidableEq, Repr

inductive Destino300
  /-- CISV art. 32 n.º 1 a), b) -/
  | a | b
  /-- CISV art. 32 c), d) -/
  | c | d
  /-- reexpedição / reexportação -/
  | reexpedicao
  /-- release for consumption with exemption -/
  | consumoIsento
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 6, n.º 7 (vigor 1900-01-01). Destinations allowed after cessation: the
owner, one of CISV art. 32 n.º 1 a)–d), or exempt release if holding an SEF residence permit and the n.º 3 b)
documents; the holder, re-dispatch / re-export, or c)/d) if expressly authorized by the owner. -/
def destinoPermitido (p : Papel300) (dest : Destino300) (autorizacaoResidenciaSEF documentosB autorizadoProprietario : Bool) :
    Bool :=
  match p, dest with
  | .proprietario, .a | .proprietario, .b | .proprietario, .c | .proprietario, .d => true
  | .proprietario, .consumoIsento => autorizacaoResidenciaSEF && documentosB
  | .proprietario, .reexpedicao => false
  | .detentor, .reexpedicao => true
  | .detentor, .c | .detentor, .d => autorizadoProprietario
  | .detentor, _ => false

/-- Source: Lei 12/2022 [corpo] art. 300 n.º 6, n.º 7 (vigor 1900-01-01). On the day `hoje` the
release for consumption is illegal: 30 days from cessation have passed without a request for an
allowed destination. -/
def introducaoIlegal (p : Papel300) (cessacao hoje : Date) (pedido : Option (Date × Destino300))
    (sef docs aut : Bool) : Bool :=
  emFalta (prazo300 cessacao) hoje
    ((pedido.filter fun x => destinoPermitido p x.2 sef docs aut).map Prod.fst)

/-- Permit ended on 2 December 2022: the 30th day is Sunday, 1 January 2023, a holiday. Without a
request, nothing is illegal on 2 January. -/
example : [⟨2023, 1, 2⟩, ⟨2023, 1, 3⟩].map
    (fun h => introducaoIlegal .proprietario ⟨2022, 12, 2⟩ h none false false false) =
    [false, true] := by
  decide +kernel

/-- Seen on 1 February: a request of 2 January was in time, one of 3 January was not. -/
example : [⟨2023, 1, 2⟩, ⟨2023, 1, 3⟩].map (fun d =>
    introducaoIlegal .proprietario ⟨2022, 12, 2⟩ ⟨2023, 2, 1⟩ (some (d, .a)) false false false) =
    [false, true] := by
  decide +kernel

/-! ## Art. 308 -/

/-- Source: Lei 12/2022 [corpo] art. 308 n.º 2, n.º 3 (vigor 1900-01-01). Sense of the authorization: deduction from the
IRS coleta (CIRS art. 78.º-F) of part of the VAT on environmental expenses for personal use, at most 500 € per
household. -/
def deducaoAmbiental (parteIVA : Cents) (utilizacaoPessoal : Bool) : Cents :=
  if utilizacaoPessoal then max 0 (min parteIVA 50000) else 0

theorem deducaoAmbiental_teto (v : Cents) (u : Bool) : deducaoAmbiental v u ≤ 50000 := by
  unfold deducaoAmbiental; simp only [Cents] at *; split <;> omega

/-! ## Art. 309 -/

/-- Source: Lei 12/2022 [corpo] art. 309 n.º 2 a) (vigor 1900-01-01). Reading A: 20 % of job-creation costs above the
RMMG, capped at the period's coleta (10⁻⁵ cent). -/
def deducaoInteriorA (gastos rmmg coleta : Cents) : Int :=
  min (scaled (max 0 (gastos - rmmg)) 20000) (coleta * 100000)

/-- Source: Lei 12/2022 [corpo] art. 309 n.º 2 a) (vigor 1900-01-01). Reading B: 20 % of the whole cost of jobs paid
above the RMMG, capped at the coleta (10⁻⁵ cent). -/
def deducaoInteriorB (gastos rmmg coleta : Cents) : Int :=
  min (if rmmg < gastos then scaled gastos 20000 else 0) (coleta * 100000)

theorem leituras309_diferem : deducaoInteriorA 200000 100000 1000000 ≠ deducaoInteriorB 200000 100000 1000000 := by
  decide

/-- Source: Lei 12/2022 [corpo] art. 309 n.º 3, n.º 4 (vigor 1900-01-01). The authorization is used only after EU
approval of the extended regional-aid regime, and within the 2022 economic year. -/
def autorizacao309Utilizavel (ano : Nat) (aprovacaoUE : Bool) : Bool := ano == 2022 && aprovacaoUE

/-! ## Art. 310 -/

/-- Source: Lei 12/2022 [corpo] art. 310 n.º 2 c), n.º 3 (vigor 1900-01-01). The special regime for CIRS art. 2 n.º 3
b) 7) gains is limited to gains not above 100 000 €; authorization valid in 2022. -/
def regimeStartupAplica (ano : Nat) (ganho : Cents) : Bool := ano == 2022 && decide (ganho ≤ 10000000)

/-! ## Art. 314 -/

/-- Source: Lei 12/2022 [corpo] art. 314 (vigor 1900-01-01). Decree-law on the forest contribution within 90 days of
entry into force. -/
def prazo314 (entradaEmVigor : Date) : Date := passaFim (entradaEmVigor.addDays 90)

/-- The 90th day, 10 July 2022, is a Sunday. -/
example : prazo314 ⟨2022, 4, 11⟩ = ⟨2022, 7, 11⟩ := by decide +kernel

/-! ## Art. 316 -/

/-- Source: Lei 12/2022 [corpo] art. 316 n.º 1 a), b), n.º 3, n.º 5, n.º 6 (vigor 1900-01-01). The 120 % increase is
available to SMEs (DL 372/2007), for costs from periods starting on or after 2022-01-01, if the SAF-T implementation is
completed by the end of the 2023 period (a) or ATCUD appears on all documents from 2023-01-01 (b), and no other benefit
of the same nature is used on the same costs. -/
def majoracao316Elegivel (pme : Bool) (inicioPeriodo : Date) (condicaoCumprida outroBeneficio : Bool) : Bool :=
  pme && decide ((⟨2022, 1, 1⟩ : Date) ≤ inicioPeriodo) && condicaoCumprida && !outroBeneficio

/-- Source: Lei 12/2022 [corpo] art. 316 n.º 1, n.º 2 (vigor 1900-01-01). Deductible amount: 120 % of the costs (or of
depreciation for wasting assets) (10⁻⁵ cent). -/
def gastoMajorado316 (elegivel : Bool) (gastos : Cents) : Int :=
  if elegivel then scaled gastos 120000 else gastos * 100000

/-- Source: Lei 12/2022 [corpo] art. 316 n.º 4 (vigor 1900-01-01). On failure, the increases wrongly deducted are added
back, plus 5 % of that amount. -/
def acrescimo316 (majoracoesIndevidas : Int) : Int := majoracoesIndevidas * 105 / 100

/-- The clawback equals 21 % of the costs that were increased. -/
theorem acrescimo316_21pct (g : Cents) :
    acrescimo316 (gastoMajorado316 true g - g * 100000) = scaled g 21000 := by
  unfold acrescimo316 gastoMajorado316 scaled; simp only [Cents, Rate] at *; simp only [ite_true]; omega

/-! ## Art. 321 -/

/-- Source: Lei 12/2022 [corpo] art. 321 n.º 1, n.º 3 (vigor 1900-01-01). Contributory and SS-debt obligations (and
FCT / FGCT ones) due in August are extended to 31 August, working day or not, without surcharge. -/
def prazoAgosto (original : Date) : Date := if original.m = 8 then ⟨original.y, 8, 31⟩ else original

/-- Source: Lei 12/2022 [corpo] art. 321 n.º 2 (vigor 1900-01-01). Remuneration statements (CRC art. 40) due in August:
until 25 August. -/
def prazoDeclaracaoRemuneracoes (original : Date) : Date :=
  if original.m = 8 then ⟨original.y, 8, max 25 original.d⟩ else original

/-- Source: Lei 12/2022 [corpo] art. 321 n.º 4 (vigor 1900-01-01). First working day (Monday–Friday) of September. -/
def primeiroDiaUtilSetembro (y : Nat) : Date :=
  let d1 : Date := ⟨y, 9, 1⟩
  if d1.weekday = 5 then ⟨y, 9, 3⟩ else if d1.weekday = 6 then ⟨y, 9, 2⟩ else d1

/-- Source: Lei 12/2022 [corpo] art. 321 n.º 4 (vigor 1900-01-01). Contraordenação, hearing, defence, coima-reduction
and clarification deadlines ending in August move to the first working day of September. -/
def prazoContraordenacional (original : Date) : Date :=
  if original.m = 8 then primeiroDiaUtilSetembro original.y else original

/-- Source: Lei 12/2022 [corpo] art. 321 n.º 5 (vigor 1900-01-01). Inspection deadlines under the contributory regimes do
not run during August. -/
def prazoInspecaoCorre (d : Date) : Bool := d.m != 8

example : primeiroDiaUtilSetembro 2022 = ⟨2022, 9, 1⟩ := by decide
example : primeiroDiaUtilSetembro 2024 = ⟨2024, 9, 2⟩ := by decide

/-- The n.º 2 extension never goes past the n.º 1 one. -/
theorem declaracao_antes_31 (o : Date) (h : o.m = 8) (hd : o.d ≤ 31) :
    prazoDeclaracaoRemuneracoes o ≤ prazoAgosto o := by
  unfold prazoDeclaracaoRemuneracoes prazoAgosto
  simp only [h, ite_true]
  show Date.key _ ≤ Date.key _
  simp only [Date.key]; omega

/-! ## Art. 324 -/

/-- Source: Lei 12/2022 [corpo] art. 324 (vigor 1900-01-01). Consignment of 0,5 % of the IRS liquidated to youth or
student associations (10⁻⁵ cent). -/
def consignacaoJuvenil (irsLiquidado : Cents) : Int := scaled irsLiquidado 500

/-! ## Art. 325 -/

/-- Source: Lei 12/2022 [corpo] art. 325 n.º 1, n.º 5 (vigor 1900-01-01). Donations to the Fundação JMJ – Lisboa 2023
count as IRC / IRS cat. B expense at 140 %, until the event ends (10⁻⁵ cent). -/
def gastoDonativoJMJ (eventoConcluido : Bool) (donativo : Cents) : Int :=
  if eventoConcluido then 0 else scaled donativo 140000

/-- Source: Lei 12/2022 [corpo] art. 325 n.º 2, n.º 5 (vigor 1900-01-01). Resident individuals deduct 30 % of the
donation from the IRS coleta, if not booked as an expense (10⁻⁵ cent). -/
def deducaoDonativoJMJ (eventoConcluido residente contabilizadoGasto : Bool) (donativo : Cents) : Int :=
  if !eventoConcluido && residente && !contabilizadoGasto then scaled donativo 30000 else 0

/-- The two benefits never apply to the same donation. -/
theorem jmj_nao_cumula (r : Bool) (d : Cents) : deducaoDonativoJMJ false r true d = 0 := by
  simp [deducaoDonativoJMJ]

/-! ## Art. 327 -/

/-- Source: Lei 12/2022 [corpo] art. 327 n.º 1 (vigor 1900-01-01). Children and young people up to 17 inclusive receiving
family allowance. -/
def elegivel327 (idade : Nat) (abonoFamilia : Bool) : Bool := abonoFamilia && decide (idade ≤ 17)

/-- Source: Lei 12/2022 [corpo] art. 327 n.º 1, n.º 3 (vigor 1900-01-01). Supplement: the shortfall of (family
allowance + IRS deduction obtained) below the maximum CIRS art. 78.º-A deduction with its increases. -/
def complemento327 (idade : Nat) (abonoFamilia : Bool) (maximoDeducao abono deducao : Cents) : Cents :=
  if elegivel327 idade abonoFamilia then max 0 (maximoDeducao - (abono + deducao)) else 0

/-- Source: Lei 12/2022 [corpo] art. 327 n.º 4 (vigor 1900-01-01). Transfer in the first quarter of the year after the
IRS liquidation. -/
def prazoTransferencia327 (anoLiquidacao : Nat) : Date := passaFim ⟨anoLiquidacao + 1, 3, 31⟩

/-- 31 March 2024 is Easter Sunday. -/
example : prazoTransferencia327 2023 = ⟨2024, 4, 1⟩ := by decide +kernel

theorem complemento_atinge_maximo (i : Nat) (m a d : Cents) (h : elegivel327 i true = true) :
    a + d + complemento327 i true m a d = max (a + d) m := by
  unfold complemento327; rw [if_pos h]; simp only [Cents] at *; omega

end Law.Acts.Lei_12_2022.P041
