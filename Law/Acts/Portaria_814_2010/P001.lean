import Law.Common

/-!
# Portaria n.º 814/2010 (amendments to PRODER regulations), batch 001

The Portaria amends ten PRODER regulations; each of its articles (ctx `corpo`) rewrites some articles of one regulation
and leaves the rest as "..." (the text of the original is not in the DB). Article numbers inside a docstring text are
written "article" so that the citation line names only the article of the Portaria itself.

## Formalized (articles of the Portaria)
* art. 1 (Medida 2.1, zonas desfavorecidas): condicionalidade, who may benefit, stocking limit (`encabecamento`),
  annual applications, withdrawal without refund and its 10 working-day deadline.
* art. 3 (Acções 2.2.1, 2.2.2, 2.2.4, agro-ambientais): minimum requirements, stocking limit, conversion support,
  forage area paid, 5 % of unsown area, 30 working days to replace animals, maintenance periods, 20 % reduction rule,
  and the sanctions of article 26.
* art. 5 (Acção 1.1.1) and art. 13 (Acção 1.3.3): who may benefit (size), financial autonomy 20 % / 25 %, exemption for
  candidates with no previous activity, more recent accounts, VAN with REFI date, previous expenses.
* art. 6 (Acção 1.1.3): accounting, 40 working days for the opinion, readmission.
* art. 7 (Medidas 3.3 and 3.5): payment requests, 30 working days for the analysis.
* art. 8 (Acção 4.2.1): 45 working days for the decision, control until 24 months after the final payment.
* art. 9 (Acção 1.6.2), art. 11 (Acção 1.3.2), art. 12 (Acção 1.3.1): thresholds (5 000 euro, 5 ha, 750 ha, 50 %),
  support ceilings (150 000 and 2 500 000 euro), advance with a guarantee of 110 %, 35 working days, VAT.
* Rules repeated in several regulations are one definition citing all of those articles of the Portaria (notice at
  least 10 days ahead, publicity of the notice, publication of changed criteria, readmission, previous expenses,
  missing documents, control, guarantee, means of payment, date of a payment request).

## Modelling choices and readings
* Areas are in hundredths of a hectare (`cha`), livestock in hundredths of a CN (`cCN`), money in cents. Densities
  written "3,000 CN por hectare" are `300` cCN per hectare, so a holding of `a` cha may keep `a * d / 100` cCN, and the
  limit is tested by cross-multiplication (`cn * 100 ≤ d * a`) without rounding.
* Working days ("dias úteis") are not computed from a calendar: the caller gives the number of working days elapsed.
  "Dias seguidos" (art. 5, 8, 9, 11, 12, 13 notice) are calendar days between two `Date`s.
* "Subalínea ii) ..." of the stocking limits is not in the amending text (elided): its density is a parameter
  (`densidadeNaoAlterada`), not a number made up here.
* "Autonomia financeira" is read as equity over total assets (the statute does not define it).
* "Viabilidade económico-financeira, medida através do VAN": the threshold is not in the text, so viability is a `Bool`
  input; only the REFI reference date is encoded. The date is read as concurso -> opening date, período definido ->
  start of the period, período contínuo -> date of the application ("consoante a modalidade de submissão").
* Art. 5 n.º 4 of the Acção 1.1.1 regulation ("aplicável desde 1 de Janeiro de 2010") is read as: for applications
  submitted together with Acção 1.1.3, the rule on previous expenses covers expenses made on or after 2010-01-01.
* Art. 3, forage area "paga na proporção directa do efectivo ... até ao limite máximo de 1 ha por CN": read as the
  smaller of the declared forage area and 1 ha per eligible CN.
* Art. 26 n.º 11: the quotient "quantidades comercializadas / quantidades de referência" is capped at 1 (a reduction
  never raises support). Percentages of annex XI are a parameter (annex missing from the DB: "ver documento original").
* Readmission "de acordo com a hierarquização" in budget order: two readings (stop at the first request that does not
  fit, or skip it and go on); `readmitirParar_sublista` and `readmissao_leituras_diferem` show they differ.

## What the theorems show
* Stocking limit cliff: a mountain holding of exactly 2 ha may keep 6 CN, one of 2.01 ha only 4.02 CN
  (`art1_encabecamento_degrau`, for every size up to 3 ha).
* Art. 3: the three maintenance periods share 1 May to 30 June and sheep/goats are held 8 days longer than cattle
  (`manutencao_comum`, `manutencao_ovinos_depois_bovinos`).
* Art. 3 reduction: up to 20 % of the initial area costs only the proportional refund, one cha more means total refund
  and exclusion (`reducao_degrau`, `reducao_monotona`).
* Art. 3 annuity formula: a larger area than in a previous year never causes a refund for that year
  (`devolucao_area_maior_zero`).

## Findings
None.

## Left out
* The content of the annexes (all "ver documento original" or elided), text elided as "...", the organisational rules
  (who sends what to IFAP, secretariado técnico, LEADER definition, gestor proposal to the Minister).
-/

namespace Law.Acts.Portaria_814_2010.P001

open Law

/-! ## Units -/

/-- Area in hundredths of a hectare. -/
abbrev Cha := Nat
/-- Livestock in hundredths of a cabeça normal (CN). -/
abbrev CCN := Nat

/-- Whole euros as cents. -/
def eur (n : Int) : Cents := 100 * n

/-- Stocking is within `dens` cCN per hectare on `area` cha: `cn/100 ≤ (dens/100) * (area/100)`. -/
def dentroDaDensidade (dens area cn : Nat) : Bool := decide (cn * 100 ≤ dens * area)

/-! ## Article 1: Medida 2.1, Manutenção da Actividade Agrícola em Zonas Desfavorecidas -/

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 5: the beneficiary must meet, on the holding, the legal management requirements and the good agricultural and environmental conditions (Reg. 73/2009 and national law). -/
def cumpreCondicionalidade21 (requisitosLegaisGestao boasCondicoesAgroAmbientais : Bool) : Bool :=
  requisitosLegaisGestao && boasCondicoesAgroAmbientais

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 6: natural or collective persons of private nature who carry on agricultural activity may benefit. -/
def podeBeneficiar21 (naturezaPrivada exerceActividadeAgricola : Bool) : Bool :=
  naturezaPrivada && exerceActividadeAgricola

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 7 n.º 1 d) i) and iii): maximum stocking density in cCN per hectare of agricultural and agro-forestry area. 3,000 CN/ha (300) for holdings of at most 2 ha of SAU; 2,000 CN/ha (200) for mountain holdings of more than 2 ha; the other case (subalínea ii, elided) is the parameter `densidadeNaoAlterada`. -/
def densidadeMax21 (densidadeNaoAlterada : Nat) (sau : Cha) (zonaMontanha : Bool) : Nat :=
  if sau ≤ 200 then 300 else if zonaMontanha then 200 else densidadeNaoAlterada

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Same article: the declared livestock respects the limit of `densidadeMax21`. -/
def respeitaEncabecamento21 (densidadeNaoAlterada : Nat) (sau : Cha) (zonaMontanha : Bool) (cn : CCN) : Bool :=
  dentroDaDensidade (densidadeMax21 densidadeNaoAlterada sau zonaMontanha) sau cn

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 8 n.º 4: after the period of the previous number, beneficiaries meeting the eligibility criteria of its article 7 may apply annually, in succession or not. -/
def podeCandidatarAnualmente21 (periodoDoN3Findo criteriosArt7Cumpridos : Bool) : Bool :=
  periodoDoN3Findo && criteriosArt7Cumpridos

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 16 n.º 4: a beneficiary in the situation of article 8 n.º 3 who opts not to apply because from 2011 on he no longer meets the maximum stocking may withdraw from the commitment without returning what was received. `anoDoPedidoOmitido` is the year of the application not made. -/
def desistenciaSemDevolucao21 (naSituacaoN3Art8 optouNaoApresentar deixouCumprirEncabecamento : Bool)
    (anoDoPedidoOmitido : Nat) : Bool :=
  naSituacaoN3Art8 && optouNaoApresentar && deixouCumprirEncabecamento && decide (2011 ≤ anoDoPedidoOmitido)

/-- Source: Portaria 814/2010 [corpo] art. 1 (vigor 1900-01-01). Measure 2.1 regulation, its article 16 n.º 5: the withdrawal is communicated in writing to IFAP within 10 working days after the end of the application period; the period may be extended if IFAP accepts the justification (`prazoProrrogadoDU` is the new total, used only when accepted). -/
def pedidoDesistenciaTempestivo21 (diasUteisDesdeFimCandidatura : Nat) (justificacaoAceite : Bool)
    (prazoProrrogadoDU : Nat) : Bool :=
  decide (diasUteisDesdeFimCandidatura ≤ (if justificacaoAceite then max 10 prazoProrrogadoDU else 10))

/-- A mountain holding of exactly 2 ha may keep 6 CN, one of 2.01 ha only 4.02 CN: more land, fewer animals. -/
theorem art1_encabecamento_degrau (d sau : Nat) (h1 : 200 < sau) (h2 : sau < 300) :
    densidadeMax21 d sau true * sau / 100 < densidadeMax21 d 200 true * 200 / 100 := by
  have e1 : densidadeMax21 d sau true = 200 := by simp [densidadeMax21]; omega
  have e2 : densidadeMax21 d 200 true = 300 := by simp [densidadeMax21]
  rw [e1, e2]; omega

/-- The limit is the cross-multiplied inequality, so with `d` cCN/ha a holding of 1 ha (100 cha) may keep exactly `d` cCN. -/
theorem art1_um_hectare (d cn : Nat) :
    dentroDaDensidade d 100 cn = true ↔ cn ≤ d := by
  unfold dentroDaDensidade; simp only [decide_eq_true_eq]; omega

/-! ## Article 3: Acções 2.2.1, 2.2.2 and 2.2.4 (agro-environmental) -/

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 5: the beneficiary must comply on the supported holding with a) the legal management requirements and good conditions (Reg. 73/2009), d) the application conditions and doses of the pesticide decree; requirements b) and c) are elided and are the parameter `requisitosBeC`. -/
def cumpreRequisitosMinimos22 (requisitosLegaisEBoasCondicoes requisitosBeC dosagensFitossanitarias : Bool) : Bool :=
  requisitosLegaisEBoasCondicoes && requisitosBeC && dosagensFitossanitarias

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its articles 7 a) and 18-A a): natural or collective persons, public or private, who carry on agricultural activity may benefit (other alíneas elided: `outrasAlineas`). -/
def podeBeneficiar22 (exerceActividadeAgricola outrasAlineas : Bool) : Bool :=
  exerceActividadeAgricola || outrasAlineas

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its articles 8 n.º 1 d) i), 15 b) i) and 18-B i): maximum stocking in cCN per hectare, 2,000 CN/ha (200) for units where more than 50 % of the area is in mountain zones or of up to 2 ha, baldio included; the other case (subalínea ii, elided) is `densidadeNaoAlterada`. -/
def densidadeMax22 (densidadeNaoAlterada : Nat) (areaTotal areaMontanha : Cha) : Nat :=
  if 100 * areaMontanha > 50 * areaTotal || areaTotal ≤ 200 then 200 else densidadeNaoAlterada

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Same articles: the declared livestock respects `densidadeMax22`. -/
def respeitaEncabecamento22 (densidadeNaoAlterada : Nat) (areaTotal areaMontanha : Cha) (cn : CCN) : Bool :=
  dentroDaDensidade (densidadeMax22 densidadeNaoAlterada areaTotal areaMontanha) areaTotal cn

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 8 n.º 1 e): when the production unit uses baldio areas, it presents a declaration of the baldio's management body that the area is under one production mode and controlled by a recognised control body, limited to animals of the same mode unless proved segregated, and that the body answers for the requirements of article 5 and the commitments of article 9 n.º 1 b) iii). -/
def declaracaoBaldioOk (usaBaldio apresentaDeclaracao declaracaoCobreModoControloSegregacaoEResponsabilidade : Bool) : Bool :=
  !usaBaldio || (apresentaDeclaracao && declaracaoCobreModoControloSegregacaoEResponsabilidade)

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 20 n.º 5: the support is granted by the beneficiary signing an acceptance term, with the first payment request. -/
def apoioConcedido (assinouTermoAceitacao apresentouPrimeiroPedidoPagamento : Bool) : Bool :=
  assinouTermoAceitacao && apresentouPrimeiroPedidoPagamento

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 12 n.º 5: only beneficiaries who never received agro-environmental support for conversion to organic production are eligible. -/
def elegivelApoioConversao (jaBeneficiouConversaoBiologica : Bool) : Bool := !jaBeneficiouConversaoBiologica

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 12 n.º 8: the forage area of the unit (organic or integrated production) is paid in direct proportion to the own declared eligible livestock, horses excluded, at most 1 ha per CN (read as the smaller of the two). -/
def areaForrageiraPaga (areaForrageira : Cha) (cnProprioElegivelSemEquideos : CCN) : Cha :=
  min areaForrageira cnProprioElegivelSemEquideos

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 12 n.º 13: on parcels of temporary crops committed to no chemical weeding on at least 5 % of the parcel area, n.º 7 does not apply and are paid the eligible sown or planted area plus the eligible unsown area up to 5 % of the sown area (in cha, rounded down). -/
def areaPagaMondaNaoQuimica (semeadaElegivel naoSemeadaElegivel : Cha) : Cha :=
  semeadaElegivel + min naoSemeadaElegivel (semeadaElegivel * 5 / 100)

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 16 n.º 1 b): the beneficiary must tell IFAP of a reduction of supported animals, unless he replaces them within 30 working days (`substituicaoEmDU = none`: not replaced). -/
def deveComunicarReducaoAnimais (reduziuAnimais : Bool) (substituicaoEmDU : Option Nat) : Bool :=
  reduziuAnimais && !(match substituicaoEmDU with | some n => decide (n ≤ 30) | none => false)

/-- Kinds of livestock for the maintenance periods. -/
inductive EspecieManutencao
  | bovinosEEquideos | ovinosECaprinos | restante
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 16 n.º 3: period in which the declared CN must be kept each year, as month*100+day: cattle and horses 1 Feb to 1 Aug, sheep and goats 1 May to 9 Aug, the remaining stock 1 Jan to 30 Jun. -/
def periodoManutencao : EspecieManutencao → Nat × Nat
  | .bovinosEEquideos => (201, 801)
  | .ovinosECaprinos => (501, 809)
  | .restante => (101, 630)

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Same provision: the date (month `m`, day `d`) lies in the period in which the CN must be kept. -/
def emPeriodoManutencao (e : EspecieManutencao) (m d : Nat) : Bool :=
  decide ((periodoManutencao e).1 ≤ m * 100 + d ∧ m * 100 + d ≤ (periodoManutencao e).2)

theorem manutencao_comum (m d : Nat) (h1 : 501 ≤ m * 100 + d) (h2 : m * 100 + d ≤ 630) (e : EspecieManutencao) :
    emPeriodoManutencao e m d = true := by
  cases e <;> simp [emPeriodoManutencao, periodoManutencao] <;> omega

theorem manutencao_ovinos_depois_bovinos (m d : Nat) (h1 : 802 ≤ m * 100 + d) (h2 : m * 100 + d ≤ 809) :
    emPeriodoManutencao .ovinosECaprinos m d = true ∧ emPeriodoManutencao .bovinosEEquideos m d = false := by
  simp [emPeriodoManutencao, periodoManutencao]; omega

/-- Outcome of reducing area or livestock after the commitment started. -/
inductive ReducaoCompromisso
  | semReducao
  | admitidaComDevolucaoParcial
  | devolucaoTotalEExclusao
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 22 n.º 6 and its article 26 n.º 16: a reduction of area or livestock of up to 20 % of the initial area allows changing the application with refund of the corresponding support; above 20 % it means total refund and exclusion from the action (or the production mode in Acção 2.2.1). -/
def classificarReducao (reducao areaInicial : Cha) : ReducaoCompromisso :=
  if reducao = 0 then .semReducao
  else if 100 * reducao ≤ 20 * areaInicial then .admitidaComDevolucaoParcial
  else .devolucaoTotalEExclusao

/-- Severity order of the three outcomes. -/
def gravidade : ReducaoCompromisso → Nat
  | .semReducao => 0
  | .admitidaComDevolucaoParcial => 1
  | .devolucaoTotalEExclusao => 2

theorem reducao_monotona (a r1 r2 : Nat) (h : r1 ≤ r2) :
    gravidade (classificarReducao r1 a) ≤ gravidade (classificarReducao r2 a) := by
  unfold classificarReducao gravidade
  by_cases h1 : r1 = 0 <;> by_cases h2 : r2 = 0 <;> by_cases h3 : 100 * r1 ≤ 20 * a <;>
    by_cases h4 : 100 * r2 ≤ 20 * a <;> simp [h1, h2, h3, h4] <;> omega

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 22 n.º 6, 7 and its article 26 n.º 16: refund for a reduction, with a single previous annuity: up to 20 % the annuity paid minus the amount due (annuity times new area over old area, rounded down); above 20 % the whole annuity. -/
def devolucaoPorReducao (anuidadePaga : Cents) (reducao areaInicial : Cha) : Cents :=
  match classificarReducao reducao areaInicial with
  | .semReducao => 0
  | .admitidaComDevolucaoParcial =>
      anuidadePaga - anuidadePaga * ((areaInicial - reducao : Nat) : Int) / (areaInicial : Int)
  | .devolucaoTotalEExclusao => anuidadePaga

/-- With 1 000 cha initially and an annuity of 1 000 euro, a reduction of 20 % costs 200 euro, one of 20.1 % costs all. -/
theorem reducao_degrau :
    devolucaoPorReducao (eur 1000) 200 1000 = eur 200 ∧ devolucaoPorReducao (eur 1000) 201 1000 = eur 1000 := by
  decide

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 22 n.º 7: the amount a beneficiary is entitled to for an earlier year is the annuity then paid times the quotient between the area (or animals) found this year and that year; he returns the difference to what was paid (never negative). -/
def devolucaoAnuidadeAnterior (anuidadePaga : Cents) (areaAnoAnterior areaAnoActual : Cha) : Cents :=
  let devido := anuidadePaga * (areaAnoActual : Int) / (areaAnoAnterior : Int)
  max 0 (anuidadePaga - devido)

theorem devolucao_area_maior_zero (p : Int) (a0 a1 : Nat) (hp : 0 ≤ p) (h0 : 0 < a0) (h : a0 ≤ a1) :
    devolucaoAnuidadeAnterior p a0 a1 = 0 := by
  unfold devolucaoAnuidadeAnterior
  have : p ≤ p * (a1 : Int) / (a0 : Int) := by
    apply Int.le_ediv_of_mul_le (by exact_mod_cast h0)
    have : (a0 : Int) ≤ a1 := by exact_mod_cast h
    have := Int.mul_le_mul_of_nonneg_left this hp
    exact this
  show max 0 (p - p * (a1 : Int) / (a0 : Int)) = 0
  omega

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 4: the area or animals on which the support is lost in the year, by item of annex VIII (1: temporary-crop areas not wholly applied for; 2: permanent-crop parcels without the minimum density; 3: areas whose production was not for human consumption; 4 to 7: all animals of the breed in breach). -/
inductive AmbitoPerdaApoio
  | areasTemporariasNaoCandidatas
  | parcelasSemDensidadeMinima
  | areasProducaoNaoConsumoHumano
  | todosAnimaisDaRaca
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 4: item of annex VIII to the scope of the loss of support (items outside 1 to 7: none). -/
def ambitoPerdaAnexoVIII : Nat → Option AmbitoPerdaApoio
  | 1 => some .areasTemporariasNaoCandidatas
  | 2 => some .parcelasSemDensidadeMinima
  | 3 => some .areasProducaoNaoConsumoHumano
  | 4 | 5 | 6 | 7 => some .todosAnimaisDaRaca
  | _ => none

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 5 and 15: breach of any commitment of annex IX, or of the eligibility criteria (article 21 n.º 3), means total refund of the support received and exclusion from the action. -/
def devolucaoTotalPorIncumprimento (incumpriuAnexoIX incumpriuCriteriosElegibilidade : Bool) : Bool :=
  incumpriuAnexoIX || incumpriuCriteriosElegibilidade

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 8: breach of a commitment of annex XI reduces the support of the year by the percentage (milli-percent) set in the annex. -/
def apoioAposAnexoXI (apoio : Cents) (incumpriuAnexoXI : Bool) (pct : Rate) : Cents :=
  if incumpriuAnexoXI then apoio * (100000 - pct) / 100000 else apoio

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 11 and 12: breach of the marketing commitment reduces the support for the affected crop areas by the quotient of quantities marketed over reference quantities; no reduction if the failure is justified (stocks, serious natural disaster, weather event or fire affecting a significant part of the area). -/
def reducaoComercializacao (apoioCulturaAfectada : Cents) (qComercializada qReferencia : Nat) (justificada : Bool) : Cents :=
  if justificada || qReferencia == 0 || qReferencia ≤ qComercializada then apoioCulturaAfectada
  else apoioCulturaAfectada * (qComercializada : Int) / (qReferencia : Int)

/-- Source: Portaria 814/2010 [corpo] art. 3 (vigor 1900-01-01). Agro-environmental regulation, its article 26 n.º 14: the marketing reduction (n.º 11) is made after the annex XI reduction (n.º 8), so it applies to the already reduced amount of the affected crops. -/
def apoioFinalAgroAmbiental (apoioNaoAfectado apoioAfectado : Cents) (incumpriuAnexoXI : Bool) (pct : Rate)
    (qComercializada qReferencia : Nat) (justificada : Bool) : Cents :=
  apoioAposAnexoXI apoioNaoAfectado incumpriuAnexoXI pct
    + reducaoComercializacao (apoioAposAnexoXI apoioAfectado incumpriuAnexoXI pct) qComercializada qReferencia justificada

theorem comercializacao_justificada_sem_reducao (a : Cents) (q r : Nat) :
    reducaoComercializacao a q r true = a := by
  simp [reducaoComercializacao]

theorem comercializacao_nunca_aumenta (a : Cents) (q r : Nat) (ha : 0 ≤ a) (j : Bool) :
    reducaoComercializacao a q r j ≤ a := by
  unfold reducaoComercializacao
  split
  · exact Int.le_refl _
  · rename_i h
    have hr : 0 < r := by
      cases hq : r with
      | zero => simp [hq] at h
      | succ n => omega
    have hq : q < r := by
      by_cases c : r ≤ q
      · simp [c] at h
      · omega
    apply Int.ediv_le_of_le_mul (by exact_mod_cast hr)
    have : (q : Int) ≤ r := by exact_mod_cast Nat.le_of_lt hq
    have := Int.mul_le_mul_of_nonneg_left this ha
    exact this

/-! ## Rules repeated in several regulations -/

/-- Date arithmetic: add `k` months, clamping the day to the end of the target month. -/
def addMeses (t : Date) (k : Nat) : Date :=
  let tot := t.m - 1 + k
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 814/2010 [corpo] art. 5, 8, 9, 11, 12, 13 (vigor 1900-01-01). Support requests are submitted by concurso, defined period or continuous period; the opening periods are published by the managing authority at least 10 consecutive days before the start of the submission period. -/
def antecedenciaAvisoOk (divulgacao inicioSubmissao : Date) : Bool :=
  decide (divulgacao.toDays + 10 ≤ inicioSubmissao.toDays)

/-- Source: Portaria 814/2010 [corpo] art. 5, 8, 11, 12, 13 (vigor 1900-01-01). Notices of opening and announcements of periods are approved by the manager after hearing the management committee and published at www.proder.pt and in two media; among other things the notice states the selection criteria with their factors and formulas (`indicaCriteriosSelecao`; in the regulation of article 12 that item is in an elided alínea). -/
def avisoDivulgadoCorrectamente (aprovadoPeloGestorAposAudicao indicaCriteriosSelecao publicadoNoSitePRODER : Bool)
    (orgaosComunicacaoSocial : Nat) : Bool :=
  aprovadoPeloGestorAposAudicao && indicaCriteriosSelecao && publicadoNoSitePRODER && decide (2 ≤ orgaosComunicacaoSocial)

/-- Source: Portaria 814/2010 [corpo] art. 5, 6, 8, 9, 11, 12, 13 (vigor 1900-01-01). A change to the selection criteria, approved by the legal procedure, is made known on the PRODER site. -/
def alteracaoCriteriosEficaz (aprovadaPeloProcedimentoLegal divulgadaNoSite : Bool) : Bool :=
  aprovadaPeloProcedimentoLegal && divulgadaNoSite

/-- A support request that was favourably opined but not approved for budget insufficiency. -/
structure PedidoHierarquizado where
  custoApoio : Nat
  parecerFavoravel : Bool
  naoAprovadoPorInsuficienciaOrcamental : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 5, 6, 11, 12, 13 (vigor 1900-01-01). Readmission: requests with a favourable opinion not approved for budget insufficiency may, by decision of the manager and if budget is available, be approved in the order of the ranking of the concurso or period. -/
def podeSerReadmitido (p : PedidoHierarquizado) (decisaoDoGestor disponibilidadeOrcamental : Bool) : Bool :=
  p.parecerFavoravel && p.naoAprovadoPorInsuficienciaOrcamental && decisaoDoGestor && disponibilidadeOrcamental

/-- Readmission in ranking order, first reading: stop at the first request that does not fit the budget. -/
def readmitirParar (disp : Nat) : List Nat → List Nat
  | [] => []
  | c :: cs => if c ≤ disp then c :: readmitirParar (disp - c) cs else []

/-- Readmission in ranking order, second reading: skip a request that does not fit and go on. -/
def readmitirSaltar (disp : Nat) : List Nat → List Nat
  | [] => []
  | c :: cs => if c ≤ disp then c :: readmitirSaltar (disp - c) cs else readmitirSaltar disp cs

theorem readmitirParar_sublista : ∀ (l : List Nat) (d : Nat), (readmitirParar d l).Sublist (readmitirSaltar d l)
  | [], d => by simp [readmitirParar, readmitirSaltar]
  | c :: cs, d => by
      unfold readmitirParar readmitirSaltar
      split
      · exact (readmitirParar_sublista cs (d - c)).cons₂ c
      · exact List.nil_sublist _

theorem readmissao_leituras_diferem : readmitirParar 10 [8, 5, 2] = [8] ∧ readmitirSaltar 10 [8, 5, 2] = [8, 2] := by
  decide

/-- Source: Portaria 814/2010 [corpo] art. 5, 9, 11, 12, 13 (vigor 1900-01-01). Expenses before the application are eligible if made after the closing date of the last concurso or period to which they relate and the operation was not concluded before approval; the notice may exceptionally extend the eligibility period (read as an earlier start date `inicioAlargadoPeloAviso`, within the temporal limits of the programme; it does not lift the "not concluded" condition). For applications submitted together with Acção 1.1.3 (Acção 1.1.1 only) the rule applies since 2010-01-01 (read as: only expenses from that date). -/
def despesaAnteriorElegivel (dataDespesa encerramentoUltimoConcurso : Date) (operacaoConcluidaAntesAprovacao : Bool)
    (inicioAlargadoPeloAviso : Option Date) (pedidoSimultaneoComAccao113 : Bool) : Bool :=
  (decide (encerramentoUltimoConcurso < dataDespesa) ||
      (match inicioAlargadoPeloAviso with | some d => decide (d ≤ dataDespesa) | none => false))
    && !operacaoConcluidaAntesAprovacao
    && (!pedidoSimultaneoComAccao113 || decide (⟨2010, 1, 1⟩ ≤ dataDespesa))

/-- Source: Portaria 814/2010 [corpo] art. 7, 8, 9, 12 (vigor 1900-01-01). When the technical secretariat or the DRAP asks for complementary documents or elements, failure to deliver them or to answer is ground for not approving the request. -/
def fundamentoNaoAprovacaoPorFaltaDeElementos (elementosSolicitados entregues respondeu : Bool) : Bool :=
  elementosSolicitados && (!entregues || !respondeu)

/-- Source: Portaria 814/2010 [corpo] art. 8, 9, 12 (vigor 1900-01-01). The operation is subject to control from the date of the financing contract and, besides that, until 24 months after the final payment. -/
def sujeitoAControlo (dataContrato : Date) (pagamentoFinal : Option Date) (hoje : Date) : Bool :=
  decide (dataContrato ≤ hoje) &&
    (match pagamentoFinal with | none => true | some p => decide (hoje ≤ addMeses p 24))

/-- Source: Portaria 814/2010 [corpo] art. 9, 12 (vigor 1900-01-01). Control actions may be made without notice; the beneficiary is notified to comment on the visit report within 10 working days. -/
def respostaRelatorioVisitaTempestiva (diasUteisDesdeNotificacao : Nat) : Bool := decide (diasUteisDesdeNotificacao ≤ 10)

/-- Source: Portaria 814/2010 [corpo] art. 9, 12 (vigor 1900-01-01). When the financing contract allows an advance on the investment, the guarantee corresponds to 110 % of the advance (cents; exact equality `100 * caucao = 110 * adiantamento`). -/
def caucaoAdiantamentoCorrecta (adiantamento caucao : Cents) : Bool := decide (100 * caucao = 110 * adiantamento)

/-- Source: Portaria 814/2010 [corpo] art. 7, 9, 12 (vigor 1900-01-01). Only payment requests for expenses paid by bank transfer, debit to account or cheque, proved by the bank statement, are accepted (art. 7 further requires, when applicable, compliance with the clause of its article 9 j); `cumpreClausulaContratual` is true if the clause does not apply or is met). -/
def despesaAceiteParaPagamento (transferencia debitoEmConta cheque : Bool) (extractoBancario cumpreClausulaContratual : Bool) : Bool :=
  (transferencia || debitoEmConta || cheque) && extractoBancario && cumpreClausulaContratual

/-- Source: Portaria 814/2010 [corpo] art. 7, 8, 9, 12 (vigor 1900-01-01). A payment request is made by electronic form on the IFAP site, subject to electronic confirmation; the date of sending is the date of submission. -/
def dataApresentacaoPedidoPagamento (dataEnvio : Date) : Date := dataEnvio

theorem controlo_no_pagamento_final (c p : Date) (h : c ≤ p) (hm1 : 1 ≤ p.m) (hm2 : p.m ≤ 12) (hd : p.d ≤ 31) :
    sujeitoAControlo c (some p) p = true := by
  have hle : p ≤ addMeses p 24 := by
    show p.key ≤ (addMeses p 24).key
    unfold addMeses Date.key
    simp only
    have h2 : 2 ≤ (p.m - 1 + 24) / 12 := by omega
    have h3 : 1 ≤ (p.m - 1 + 24) % 12 + 1 := by omega
    have h4 : p.y + 2 ≤ p.y + (p.m - 1 + 24) / 12 := by omega
    have h5 : 0 ≤ min p.d (Date.daysInMonth (p.y + (p.m - 1 + 24) / 12) ((p.m - 1 + 24) % 12 + 1)) := Nat.zero_le _
    omega
  simp [sujeitoAControlo, hle]
  exact h

/-! ## Articles 5 and 13: Acções 1.1.1 and 1.3.3, size, financial autonomy and viability -/

/-- Source: Portaria 814/2010 [corpo] art. 5 (vigor 1900-01-01). Acção 1.1.1 regulation, its article 5: natural or collective persons who carry on agricultural activity or processing or marketing of agricultural products, and complementary groupings and other collective persons not farming but formed exclusively of farmers and with the sole aim of operations for their members, provided they are SMEs or have fewer than 750 employees or turnover below 200 million euro. -/
def podeBeneficiar111 (exerceActividadeAgricolaOuTransformacao : Bool) (agrupamentoDeAgricultores : Bool)
    (pme : Bool) (empregados : Nat) (volumeNegocios : Cents) : Bool :=
  (exerceActividadeAgricolaOuTransformacao || agrupamentoDeAgricultores) &&
    (pme || decide (empregados < 750) || decide (volumeNegocios < eur 200000000))

/-- Moment of the financial autonomy indicator. -/
inductive Indicador
  | preProjecto | posProjecto
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 5, 13 (vigor 1900-01-01). Financial autonomy (equity over assets, read) before and after the project must be at least 20 % and 25 %; the pre-project indicator is based on the year before the application. -/
def autonomiaFinanceiraOk (capitaisProprios activo : Int) (i : Indicador) : Bool :=
  decide ((match i with | .preProjecto => 20 | .posProjecto => 25) * activo ≤ 100 * capitaisProprios)

/-- Source: Portaria 814/2010 [corpo] art. 5, 13 (vigor 1900-01-01). The applicant undertakes that the shareholders' loans that help to meet the indicator are integrated in equity before signing the contract (pre-project indicator) or before the last payment (post-project). -/
def suprimentosIntegradosATempo (i : Indicador) (antesAssinaturaContrato antesUltimoPagamento : Bool) : Bool :=
  match i with | .preProjecto => antesAssinaturaContrato | .posProjecto => antesUltimoPagamento

/-- Source: Portaria 814/2010 [corpo] art. 5, 13 (vigor 1900-01-01). The pre-project indicator may be proved with more recent information, if it refers to a date before the application and the balance sheets and results are certified by a ROC. -/
def informacaoMaisRecenteAdmitida (dataReferencia dataPedido : Date) (certificadaPorROC : Bool) : Bool :=
  decide (dataReferencia < dataPedido) && certificadaPorROC

/-- Source: Portaria 814/2010 [corpo] art. 5, 13 (vigor 1900-01-01). The autonomy requirement does not apply to applicants with no activity until the date of the application who bear with equity at least 25 % of the total investment cost. -/
def dispensaAutonomiaFinanceira (semActividadeAteAoPedido : Bool) (capitaisProprios custoTotalInvestimento : Cents) : Bool :=
  semActividadeAteAoPedido && decide (25 * custoTotalInvestimento ≤ 100 * capitaisProprios)

/-- Source: Portaria 814/2010 [corpo] art. 5, 13 (vigor 1900-01-01). The financial autonomy condition as a whole: both indicators, or the exemption, and the loans integrated. -/
def situacaoEconomicaEquilibrada (autPre autPos suprimentosPre suprimentosPos dispensada : Bool) : Bool :=
  dispensada || (autPre && autPos && suprimentosPre && suprimentosPos)

/-- Submission modality. -/
inductive Modalidade
  | concurso | periodoDefinido | periodoContinuo
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 5, 11, 13 (vigor 1900-01-01). Economic and financial viability is measured by the VAN discounted at the ECB refinancing rate in force at the opening of the concurso, the start of the period or the date of the application, according to the modality (read in that order). Art. 11 requires it only for the investments of its own article 5 a) ii), c) and d) (`investimentoAbrangido`). -/
def dataReferenciaREFI (m : Modalidade) (aberturaConcurso inicioPeriodo dataPedido : Date) : Date :=
  match m with | .concurso => aberturaConcurso | .periodoDefinido => inicioPeriodo | .periodoContinuo => dataPedido

/-- Source: Portaria 814/2010 [corpo] art. 5, 11, 13 (vigor 1900-01-01). Viability condition: the project is viable by VAN at the REFI of that date; `vanViavel` is the judgement of viability, the statute fixes no threshold. -/
def viabilidadeExigidaCumprida (investimentoAbrangido vanViavel : Bool) : Bool := !investimentoAbrangido || vanViavel

/-- Source: Portaria 814/2010 [corpo] art. 5, 6, 9, 11, 13 (vigor 1900-01-01). The beneficiary must have organised or simplified accounting as legally required (Acção 1.3.2 only when promoting the investments of its own article 5 a) ii), c), d): `exigivel`). -/
def contabilidadeRegular (exigivel temContabilidadeOrganizadaOuSimplificada : Bool) : Bool :=
  !exigivel || temContabilidadeOrganizadaOuSimplificada

/-- Source: Portaria 814/2010 [corpo] art. 5 (vigor 1900-01-01). Acção 1.1.1 regulation, its article 11 n.º 2: the support levels are set in the notice and cannot exceed the maximum levels of Reg. 1698/2005 (rates in milli-percent). -/
def nivelApoioAdmissivel (nivelFixadoNoAviso maximoRegulamento : Rate) : Bool := decide (nivelFixadoNoAviso ≤ maximoRegulamento)

/-- Source: Portaria 814/2010 [corpo] art. 5 (vigor 1900-01-01). Acção 1.1.1 regulation, its article 25 n.º 1 b): investments to meet recently introduced EU norms are eligible only for component one and, for component two, only for microenterprises under the Nitrates Directive when new vulnerable zones, an enlargement or a change of the action plan is involved, for at most 36 months after the obligation enters into force on the promoter. -/
def investimentoNormaRecenteElegivel (componenteUm componenteDois microempresa directivaNitratosNovaZonaOuAlteracao : Bool)
    (mesesDesdeEntradaEmVigor : Nat) : Bool :=
  componenteUm || (componenteDois && microempresa && directivaNitratosNovaZonaOuAlteracao && decide (mesesDesdeEntradaEmVigor ≤ 36))

/-- Source: Portaria 814/2010 [corpo] art. 5 (vigor 1900-01-01). Acção 1.1.1 regulation, its annex II, item 4.2: equipment for the production and use of renewable energy for own consumption is an eligible expense of component one. -/
def despesaEnergiaRenovavelProprioConsumoElegivel (equipamentoEnergiasRenovaveis consumoProprio : Bool) : Bool :=
  equipamentoEnergiasRenovaveis && consumoProprio

/-- Source: Portaria 814/2010 [corpo] art. 13 (vigor 1900-01-01). Acção 1.3.3 regulation, its article 7 n.º 1 b): meet the legal conditions for the activity, in particular have licensing in order. -/
def condicoesLegaisActividade133 (cumpreCondicoesLegais licenciamentoRegularizado : Bool) : Bool :=
  cumpreCondicoesLegais && licenciamentoRegularizado

/-- Autonomy 20 % of assets: 20 euro of equity on 100 euro of assets is enough before the project but not after it. -/
theorem autonomia_pre_pos_diferem :
    autonomiaFinanceiraOk (eur 20) (eur 100) .preProjecto = true ∧
    autonomiaFinanceiraOk (eur 20) (eur 100) .posProjecto = false := by decide

/-! ## Article 6: Acção 1.1.3, Instalação de Jovens Agricultores -/

/-- Source: Portaria 814/2010 [corpo] art. 6 (vigor 1900-01-01). Acção 1.1.3 regulation, its article 10 n.º 3: without prejudice to n.º 2, the opinion is issued within 40 working days from the submission of the request and sent to the managing authority. -/
def parecerEmitidoEmPrazo113 (diasUteisDesdeApresentacao : Nat) : Bool := decide (diasUteisDesdeApresentacao ≤ 40)

/-! ## Article 7: Medidas 3.3 and 3.5 (LEADER) -/

/-- Source: Portaria 814/2010 [corpo] art. 7 (vigor 1900-01-01). Medidas 3.3 and 3.5 regulation, its article 20 n.º 1: the technical secretariat analyses the payment requests and issues the report within 30 working days of their submission. -/
def analisePagamentoEmPrazo (diasUteisDesdeApresentacao : Nat) : Bool := decide (diasUteisDesdeApresentacao ≤ 30)

/-- Source: Portaria 814/2010 [corpo] art. 7 (vigor 1900-01-01). Medidas 3.3 and 3.5 regulation, its article 19 n.º 7: for component two the last payment request of the triennium is compulsorily to settle the advance, if one was granted. -/
def ultimoPedidoDoTrienioRegularizaAdiantamento (adiantamentoConcedido ultimoPedidoDoTrienio : Bool) (regularizaAdiantamento : Bool) : Bool :=
  !(adiantamentoConcedido && ultimoPedidoDoTrienio) || regularizaAdiantamento

/-- Source: Portaria 814/2010 [corpo] art. 9 (vigor 1900-01-01). Acção 1.6.2 regulation, its article 19 n.º 1: the technical secretariat analyses payment requests and reports within 30 working days. Same deadline as `analisePagamentoEmPrazo`. -/
def analisePagamentoAlqueva (diasUteisDesdeApresentacao : Nat) : Bool := analisePagamentoEmPrazo diasUteisDesdeApresentacao

/-! ## Article 8: Acção 4.2.1, Formação Especializada -/

/-- Source: Portaria 814/2010 [corpo] art. 8 (vigor 1900-01-01). Acção 4.2.1 regulation, its article 14 n.º 4: the manager decides after hearing the management committee and the decision is communicated to the applicants by the technical secretariat within 45 working days of the end of the application period. -/
def decisaoComunicadaEmPrazo421 (diasUteisDesdeFimCandidatura : Nat) : Bool := decide (diasUteisDesdeFimCandidatura ≤ 45)

/-! ## Articles 9, 11, 12: Acções 1.6.2, 1.3.2, 1.3.1 -/

/-- Source: Portaria 814/2010 [corpo] art. 11, 12 (vigor 1900-01-01). Total eligible cost of the proposed investments, as found in the analysis of the request, must not be less than 5 000 euro. -/
def custoMinimoElegivelOk (custoTotalElegivel : Cents) : Bool := decide (eur 5000 ≤ custoTotalElegivel)

/-- Source: Portaria 814/2010 [corpo] art. 11 (vigor 1900-01-01). Acção 1.3.2 regulation, its annex III: the maximum support is 150 000 euro per beneficiary. -/
def apoioMaximo132 (apoio : Cents) : Cents := min apoio (eur 150000)

/-- Source: Portaria 814/2010 [corpo] art. 12 (vigor 1900-01-01). Acção 1.3.1 regulation, its annex V: the maximum support is 2 500 000 euro per beneficiary. -/
def apoioMaximo131 (apoio : Cents) : Cents := min apoio (eur 2500000)

/-- Source: Portaria 814/2010 [corpo] art. 11, 12 (vigor 1900-01-01). Annex on eligible expenses: VAT cannot be considered eligible when the beneficiary is a public entity, nor in the other situations of the alíneas (elided, `outrasSituacoesExcluidas`). -/
def ivaElegivel (beneficiarioEntidadePublica outrasSituacoesExcluidas : Bool) : Bool :=
  !beneficiarioEntidadePublica && !outrasSituacoesExcluidas

/-- Source: Portaria 814/2010 [corpo] art. 12 (vigor 1900-01-01). Acção 1.3.1 regulation, its annex II n.º 2.6: expenses on goods consumed in the production process (annual containers, substrates, seeds, others) are not eligible. -/
def despesaBemConsumivelElegivel (consumidoNoProcessoProdutivo : Bool) : Bool := !consumidoNoProcessoProdutivo

/-- Type of investment under Acção 1.3.1. -/
inductive TipoInvestimento131
  | beneficiacaoPovoamentos | parqueRecolhaMateriasPrimas | modernizacaoViveiros | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 12 (vigor 1900-01-01). Acção 1.3.1 regulation, its article 9 n.º 1 d), g), i), j): by type, a stand improvement needs forest management plan (PGF) coverage of at least 5 ha; a collection park needs at least 750 ha with PGF; a nursery needs at least 50 % of its production in species of compulsory certification and every plant to complete one growing cycle; every investment has a total eligible cost of at least 5 000 euro. -/
def condicoesInvestimento131 (t : TipoInvestimento131) (areaComPGF : Cha) (percentagemCertificacaoObrigatoria : Nat)
    (todasPlantasCompletamCiclo : Bool) (custoTotalElegivel : Cents) : Bool :=
  custoMinimoElegivelOk custoTotalElegivel &&
  (match t with
   | .beneficiacaoPovoamentos => decide (500 ≤ areaComPGF)
   | .parqueRecolhaMateriasPrimas => decide (75000 ≤ areaComPGF)
   | .modernizacaoViveiros => decide (50 ≤ percentagemCertificacaoObrigatoria) && todasPlantasCompletamCiclo
   | .outro => true)

/-- Source: Portaria 814/2010 [corpo] art. 12 (vigor 1900-01-01). Acção 1.3.1 regulation, its articles 5 c) and 8 e): nursery modernisation covers exclusively forest nurseries, and the applicant must be registered with the Autoridade Florestal Nacional as supplier of forest reproductive material. -/
def modernizacaoViveiroElegivel (viveiroExclusivamenteFlorestal registadoComoFornecedorMFR : Bool) : Bool :=
  viveiroExclusivamenteFlorestal && registadoComoFornecedorMFR

/-- Source: Portaria 814/2010 [corpo] art. 12 (vigor 1900-01-01). Acção 1.3.1 regulation, its article 17 n.º 6: the manager decides, after hearing the management committee, within 35 working days of receiving the opinion, and the DRAP communicate it. -/
def decisaoComunicadaEmPrazo131 (diasUteisDesdeParecer : Nat) : Bool := decide (diasUteisDesdeParecer ≤ 35)

/-- The support ceiling of Acção 1.3.1 is not binding below it and binds exactly at it. -/
theorem apoioMaximo131_limita (a : Cents) : apoioMaximo131 a ≤ eur 2500000 := by
  exact Int.min_le_right _ _

theorem apoioMaximo132_limita (a : Cents) : apoioMaximo132 a ≤ eur 150000 := by
  exact Int.min_le_right _ _

/-- A nursery of 100 % certified species passes only if every plant completes a cycle; a collection park needs 750 ha. -/
theorem condicoes131_exemplos :
    condicoesInvestimento131 .modernizacaoViveiros 0 100 false (eur 5000) = false ∧
    condicoesInvestimento131 .parqueRecolhaMateriasPrimas 74999 0 false (eur 5000) = false ∧
    condicoesInvestimento131 .parqueRecolhaMateriasPrimas 75000 0 false (eur 5000) = true := by
  decide

end Law.Acts.Portaria_814_2010.P001
