import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 71/2018 (Orçamento do Estado para 2019), batch 034: arts. 181 to 251

## Articles formalized
art. 181 (judicial deposits: immediate transfer, 30-day notice, forfeiture), 182 (UC update suspended in 2019),
185 (seized vehicles: 30-day despacho, any phase, no charge for SGPVE, report by 15 December 2019), 186 (citizen
shops: 6 000 000 € annual cap, DGTF opinion only with a space component), 191 (ProMuseus floor of 500 000 €), 195
(at least 100 pre-school rooms), 200 (housing complement up to 40 % of the IAS), 204 (scholarship for students with
incapacity of 60 % or more), 217 (list-size review at 99 % coverage), 225 and 226 (capitation payment of local
entities to the health services, retention up to the art. 39 ceiling with carry-over), 227 (arrears settlement plans),
234 (PART: 104 M€ from 1 April, 60 % to tariff reduction, minimum co-participation by year, deadlines), 235 (AML
transfer of 24 980 003 €, sequential deduction, duodécimos by the 15th), 242 n.º 2 (ERSE 30 days), 249 (ISP
consignment up to 10 000 000 €, proportional split), 250 (0,06 €/l uplift up to 2000 l), 251 (fishing petrol
discount).

Triaged (see `results/triage/Lei_71_2018_034.jsonl`): 189, 205, 237, 246 (superseded: programme deadlines limited to
2019 or 2020), 211 (organisational: mandate to amend a portaria), 219 (open-textured: "reforçar as medidas").

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`). Values from other acts (IAS, the UC, the per-capita SNS cost, the
  art. 39 Lei 73/2013 retention ceiling, the IEC art. 93 rates, the maximum licenciatura tuition, the date of entry into
  force of CPP art. 185 n.º 4) are parameters.
* Entry into force of Lei 71/2018 is 1 January 2019 (art. 351, read from the DB); art. 185 n.º 1's 30 days run from it.
* Day periods ("no prazo de 30 dias", arts. 181, 185 and 242) are consecutive days, by the Código
  Civil, art. 279, and an end on a Sunday or holiday passes to the next working day (`fimDoPrazo`).
  The other reading of arts. 181 and 242: working days, by the Código do Procedimento
  Administrativo, art. 87. That of art. 185, a despacho of the judicial authorities in criminal
  proceedings: a period of the process, suspended in the judicial holidays, by the Código de
  Processo Civil, art. 138.
* Art. 225/226 n.º 2: amount = workers x 31,22 % x per-capita cost, kept exact in 10⁻⁵ cent (the text sets no rounding).
  N.º 3: each retention takes the amount plus the debt carried over, up to the ceiling; the rest is carried to the next
  retention.
* Art. 235 n.º 3: the deduction is applied, per municipality, sequentially over FEF, variable IRS share, IRC derrama and
  IMI "até esgotar o valor necessário"; the per-municipality share (n.º 5) is a table missing from the DB ("ver
  documento original"), so it is an input. The total 24 980 003 € is not divisible into twelve whole-cent duodécimos
  (`duodecimo235_resto`); the text says nothing on the remainder.
* Art. 249: "na proporção dos montantes dos fundos europeus envolvidos" is read as a split of the consigned amount
  between PDR 2020 and Mar 2020 in the ratio of the European funds.
* Art. 250: the uplift is per litre on the whole consumption of a beneficiary with annual consumption up to 2000 l;
  above 2000 l there is none, so the article has a cliff (`majoracao250_degrau`). Not a finding: the text sets the
  ceiling as an eligibility condition.
* Judgment calls and administrative acts (authorizations, notifications, "meio de prova relevante") are `Bool` inputs.
* Art. 235 n.º 7: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
* Art. 185 n.º 10: the report "até 15 de dezembro de 2019", a Sunday, may be presented on the 16th
  (Código Civil, art. 279 e), `passaFim`). The dates of arts. 227, 232, 234 and 251 fall on working
  days.

## Findings
None.

## Left out
Art. 181 none; 185 n.os 3 to 7 (content of communications, platform use, protocol); 186 n.º 2 (procedure); 191 n.º 1;
217 n.º 1; 234 n.os 2 a), b), d), 3, 4, 6, 7 (criteria and competences without numbers); 235 n.os 1, 4, 5 (missing table),
6; 242 n.º 1; 251: the content of the portaria.
-/

namespace Law.Acts.Lei_71_2018.P034

open Law
open Law.Prazos (calendario ccEnd passaFim)

/-- Source: Lei 71/2018 [corpo] art. 351 (vigor 1900-01-01). The law enters into force on 1 January 2019. -/
def entradaEmVigor : Date := ⟨2019, 1, 1⟩

/-- The last of `dias` consecutive days after `inicio`; an end on a Sunday or holiday passes to the
next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-! ## Art. 181 -/

/-- Source: Lei 71/2018 [corpo] art. 181 n.º 1 (vigor 1900-01-01). A compulsory deposit at CGD is transferred at once to
the IGFEJ account, with no formality or court order, if it existed at CGD on 1 January 2004 and was not yet transferred. -/
def transferenciaImediata181 (existiaEm2004 jaTransferido : Bool) : Bool := existiaEm2004 && !jaTransferido

/-- Source: Lei 71/2018 [corpo] art. 181 n.º 2 (vigor 1900-01-01). For deposits found later, CGD must transfer within
30 days of the notification by IGFEJ or the court. -/
def prazoTransferencia181 (notificacao : Date) : Date := fimDoPrazo notificacao 30

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : prazoTransferencia181 ⟨2019, 6, 7⟩ = ⟨2019, 7, 8⟩ := by decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 181 n.º 3 (vigor 1900-01-01). Amounts deposited at CGD or in court custody to the
order of a judicial process are forfeited to IGFEJ when the process was eliminated after the conservation periods. -/
def perdidoAFavorIGFEJ (depositadoCGDouTribunal processoEliminado prazosConservacaoDecorridos : Bool) : Bool :=
  depositadoCGDouTribunal && processoEliminado && prazosConservacaoDecorridos

/-! ## Art. 182 -/

/-- Source: Lei 71/2018 [corpo] art. 182 (vigor 1900-01-01). In 2019 the automatic UC update of RCP art. 5 n.º 2 stays
suspended: the custas value is the 2018 one, whatever the automatic update would give. -/
def valorUC (ano : Nat) (valor2018 valorAtualizado : Cents) : Cents :=
  if ano = 2019 then valor2018 else valorAtualizado

theorem valorUC_2019_ignora_atualizacao (v a a' : Cents) : valorUC 2019 v a = valorUC 2019 v a' := rfl

/-! ## Art. 185 -/

/-- Source: Lei 71/2018 [corpo] art. 185 n.º 1 (vigor 1900-01-01). Deadline for the despacho sending seized vehicles,
boats and aircraft to the GAB: 30 days after the law's entry into force. -/
def prazoDespacho185 : Date := fimDoPrazo entradaEmVigor 30

theorem prazoDespacho185_valor : prazoDespacho185 = ⟨2019, 1, 31⟩ := by decide +kernel

inductive Bem185 where
  | automovel | embarcacao | aeronave | outro
  deriving DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 185 n.º 1, n.º 2 (vigor 1900-01-01). The remessa covers vehicles, boats and
aircraft seized in criminal proceedings before the entry into force of CPP art. 185 n.º 4 (as amended by Lei 114/2017),
whatever the phase of the proceedings (the phase is therefore not an input). -/
def abrangidoRemessa185 (bem : Bem185) (processoPenal : Bool) (apreensao vigorCPP185n4 : Date) : Bool :=
  bem != .outro && processoPenal && decide (apreensao < vigorCPP185n4)

/-- Source: Lei 71/2018 [corpo] art. 185 n.º 4 (vigor 1900-01-01). The judicial authority must inform the GAB once a good
reported as relevant evidence stops being so. -/
def deveInformarGAB (comunicadoProvaRelevante deixouDeSerProva : Bool) : Bool :=
  comunicadoProvaRelevante && deixouDeSerProva

/-- Source: Lei 71/2018 [corpo] art. 185 n.º 8, n.º 9 (vigor 1900-01-01). No amount is due for the use of the SGPVE by
IGFEJ and the n.º 5 entities, nor to IGFEJ for administering it. -/
def montanteDevidoSGPVE : Cents := 0

/-- Source: Lei 71/2018 [corpo] art. 185 n.º 10 (vigor 1900-01-01). IGFEJ reports to the Justice member by 15 December
2019. -/
def prazoRelatorio185 : Date := passaFim ⟨2019, 12, 15⟩

/-- 15 December 2019 is a Sunday. -/
example : prazoRelatorio185 = ⟨2019, 12, 16⟩ := by decide +kernel

/-! ## Art. 186 -/

/-- Source: Lei 71/2018 [corpo] art. 186 n.º 1 (vigor 1900-01-01). Annual cap on reimbursement transfers to
municipalities managing citizen shops: 6 000 000 €. -/
def tetoLojasCidadao : Cents := 600000000

/-- Source: Lei 71/2018 [corpo] art. 186 n.º 1 (vigor 1900-01-01). The year's transfers respect the cap. -/
def respeitaTeto186 (transferidoNoAno : Cents) : Bool := decide (transferidoNoAno ≤ tetoLojasCidadao)

/-- Source: Lei 71/2018 [corpo] art. 186 n.º 3 (vigor 1900-01-01). A protocol needs the DGTF opinion only if the
reimbursed expenses include a price component for the use of the space. -/
def sujeitoParecerDGTF (incluiComponenteEspaco : Bool) : Bool := incluiComponenteEspaco

/-! ## Arts. 191, 195 -/

/-- Source: Lei 71/2018 [corpo] art. 191 n.º 2 (vigor 1900-01-01). In 2019 ProMuseus gets at least 500 000 €, in addition
to the DGPC and Ministry of Culture budget. -/
def cumpre191 (financiamentoAdicional : Cents) : Bool := decide (50000000 ≤ financiamentoAdicional)

/-- Source: Lei 71/2018 [corpo] art. 195 (vigor 1900-01-01). In 2019 at least 100 new pre-school rooms are created. -/
def cumpre195 (novasSalas : Nat) : Bool := decide (100 ≤ novasSalas)

/-! ## Art. 200 -/

/-- Source: Lei 71/2018 [corpo] art. 200 (vigor 1900-01-01). The monthly housing complement is at most 40 % of the IAS
(compared exactly in 10⁻⁵ cent). -/
def complementoValido200 (complementoMensal ias : Cents) : Bool :=
  decide (0 ≤ complementoMensal ∧ complementoMensal * 100000 ≤ scaled ias 40000)

/-! ## Art. 204 -/

/-- Source: Lei 71/2018 [corpo] art. 204 n.º 1 (vigor 1900-01-01). In 2019/2020 students with a proven incapacity of
60 % or more are eligible for a scholarship. -/
def elegivel204 (incapacidade : Rate) (comprovada : Bool) : Bool := comprovada && decide (60000 ≤ incapacidade)

/-- Source: Lei 71/2018 [corpo] art. 204 n.º 2 (vigor 1900-01-01). The scholarship equals the tuition actually paid, up to
the maximum licenciatura tuition; nothing if not eligible. -/
def bolsa204 (incapacidade : Rate) (comprovada : Bool) (propinaPaga propinaMaxLicenciatura : Cents) : Cents :=
  if elegivel204 incapacidade comprovada then min propinaPaga propinaMaxLicenciatura else 0

theorem bolsa204_limites (i : Rate) (c : Bool) (p m : Cents) (hp : 0 ≤ p) (hm : 0 ≤ m) :
    0 ≤ bolsa204 i c p m ∧ bolsa204 i c p m ≤ p ∧ bolsa204 i c p m ≤ m := by
  unfold bolsa204
  unfold Cents at *
  split <;> omega

/-! ## Art. 217 -/

/-- Source: Lei 71/2018 [corpo] art. 217 n.º 2 (vigor 1900-01-01). The review of list size per family doctor starts when
total coverage is 99 % or more. -/
def iniciaRevisaoListas (cobertura : Rate) : Bool := decide (99000 ≤ cobertura)

/-! ## Arts. 225, 226 -/

/-- Source: Lei 71/2018 [corpo] art. 225 n.º 2 (vigor 1900-01-01). Amount due to ACSS by a mainland local entity:
workers registered in SIIAL on 1 January 2019 x 31,22 % of the SNS per-capita cost (INE), in 10⁻⁵ cent. -/
def montante225 (trabalhadores : Nat) (custoPerCapita : Cents) : Int :=
  scaled ((trabalhadores : Int) * custoPerCapita) 31220

/-- Source: Lei 71/2018 [corpo] art. 226 n.º 2 (vigor 1900-01-01). Amount due to the regional health service by a local
entity of Madeira or the Azores: same capitation formula. -/
def montante226 (trabalhadores : Nat) (custoPerCapita : Cents) : Int :=
  scaled ((trabalhadores : Int) * custoPerCapita) 31220

theorem montante225_eq_226 : montante225 = montante226 := rfl

/-- Source: Lei 71/2018 [corpo] art. 225 n.º 3, art. 226 n.º 3 (vigor 1900-01-01). DGAL retains from the State Budget
transfers the amount due plus the debt carried over, up to the art. 39 Lei 73/2013 ceiling (an input); returns
(retained, carried to the next retention). -/
def retencao225 (devido emDivida limite39 : Int) : Int × Int :=
  let total := devido + emDivida
  let r := max 0 (min total limite39)
  (r, total - r)

theorem retencao225_conserva (d e l : Int) :
    (retencao225 d e l).1 + (retencao225 d e l).2 = d + e := by
  unfold retencao225; simp only; omega

theorem retencao225_teto (d e l : Int) (hl : 0 ≤ l) :
    0 ≤ (retencao225 d e l).1 ∧ (retencao225 d e l).1 ≤ l := by
  unfold retencao225; simp only; omega

/-! ## Art. 227 -/

/-- Source: Lei 71/2018 [corpo] art. 227 n.º 1, n.º 2 (vigor 1900-01-01). An SNS EPE with arrears on 31 December 2018
may present a settlement plan to DGO by 28 February 2019; the plan needs prior authorization of the Finance and sector
members. -/
def planoValido227 (eEPEdoSNS emAtrasoEm2018 : Bool) (apresentacao : Date)
    (autorizacaoFinancas autorizacaoSetorial : Bool) : Bool :=
  eEPEdoSNS && emAtrasoEm2018 && decide (apresentacao ≤ ⟨2019, 2, 28⟩) &&
    autorizacaoFinancas && autorizacaoSetorial

/-! ## Art. 234 -/

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 1 (vigor 1900-01-01). PART 2019 funding consigned to the Fundo Ambiental:
104 million euros. -/
def verbaPART2019 : Cents := 10400000000

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 1 (vigor 1900-01-01). The 2019 PART funding is available from 1 April. -/
def partDisponivel (d : Date) : Bool := decide ((⟨2019, 4, 1⟩ : Date) ≤ d)

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 2 (vigor 1900-01-01). The Finance and Environment despacho is due by
31 January 2019. -/
def prazoDespachoPART : Date := ⟨2019, 1, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 2 c) (vigor 1900-01-01). At least 60 % of a transport authority's funds
go exclusively to fare reduction; the rest may go to service and network. -/
def aplicacaoValida234 (verba reducaoTarifaria outros : Cents) : Bool :=
  decide (0 ≤ reducaoTarifaria ∧ 0 ≤ outros ∧ reducaoTarifaria + outros ≤ verba ∧
    reducaoTarifaria * 100000 ≥ scaled verba 60000)

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 5 a), b), c) (vigor 1900-01-01). Minimum co-participation of transport
authorities, by year: 2,5 % in 2019, 10 % in 2020, 20 % from 2021 (none stated before 2019). -/
def comparticipacaoMinima (ano : Nat) : Rate :=
  if ano < 2019 then 0
  else if ano = 2019 then 2500
  else if ano = 2020 then 10000
  else 20000

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 5 (vigor 1900-01-01). Access to PART requires a co-participation of at
least the year's minimum share of the State transfer. -/
def acessoPART (ano : Nat) (verbaTransferida comparticipacao : Cents) : Bool :=
  decide (comparticipacao * 100000 ≥ scaled verbaTransferida (comparticipacaoMinima ano))

theorem comparticipacaoMinima_monotona (a b : Nat) (h : a ≤ b) :
    comparticipacaoMinima a ≤ comparticipacaoMinima b := by
  unfold comparticipacaoMinima
  by_cases h1 : a < 2019 <;> by_cases h2 : a = 2019 <;> by_cases h3 : a = 2020 <;>
    by_cases h4 : b < 2019 <;> by_cases h5 : b = 2019 <;> by_cases h6 : b = 2020 <;>
    simp [h1, h2, h3, h4, h5, h6] <;> omega

/-- The 2021 minimum is eight times the 2019 one. -/
theorem comparticipacao_2021_vs_2019 :
    comparticipacaoMinima 2021 = 8 * comparticipacaoMinima 2019 := by decide

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 8 (vigor 1900-01-01). Intermunicipal communities set the use of their PART
funds by 1 April 2019. -/
def prazoCIM234 : Date := ⟨2019, 4, 1⟩

/-- Source: Lei 71/2018 [corpo] art. 234 n.º 9 (vigor 1900-01-01). PART implementation may not worsen the operating
deficit of public companies. -/
def respeitaDefice234 (deficeAntes deficeDepois : Cents) : Bool := decide (deficeDepois ≤ deficeAntes)

/-! ## Art. 235 -/

/-- Source: Lei 71/2018 [corpo] art. 235 n.º 2 (vigor 1900-01-01). 2019 transfers to the AML for its transport-authority
competences: 24 980 003 €. -/
def transferenciaAML2019 : Cents := 2498000300

/-- The total does not split into twelve whole-cent duodécimos (remainder 8 cents). -/
theorem duodecimo235_resto : transferenciaAML2019 % 12 = 8 := by decide

/-- Source: Lei 71/2018 [corpo] art. 235 n.º 7 (vigor 1900-01-01). Each monthly duodécimo, from January 2019, is due by
the 15th of the month. -/
def prazoDuodecimo235 (mes : Nat) : Date := passaFim ⟨2019, mes, 15⟩

/-- 15 September 2019 is a Sunday. -/
example : prazoDuodecimo235 9 = ⟨2019, 9, 16⟩ := by decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 235 n.º 3 a), b), c), d) (vigor 1900-01-01). Per municipality, the needed amount is
deducted in order from the transfers of FEF, variable IRS share, IRC derrama and IMI, each up to what is available,
until the amount is exhausted. Returns the four deductions. -/
def deducao235 (necessario fef irs derrama imi : Int) : Int × Int × Int × Int :=
  let d1 := max 0 (min necessario fef)
  let r1 := necessario - d1
  let d2 := max 0 (min r1 irs)
  let r2 := r1 - d2
  let d3 := max 0 (min r2 derrama)
  let r3 := r2 - d3
  let d4 := max 0 (min r3 imi)
  (d1, d2, d3, d4)

/-- With non-negative inputs, the sequential deduction takes exactly the needed amount, or everything available if
that is less. -/
theorem deducao235_total (n f i d m : Int) (hn : 0 ≤ n) (hf : 0 ≤ f) (hi : 0 ≤ i) (hd : 0 ≤ d) (hm : 0 ≤ m) :
    let r := deducao235 n f i d m
    r.1 + r.2.1 + r.2.2.1 + r.2.2.2 = min n (f + i + d + m) := by
  unfold deducao235; simp only; omega

/-- A later source is touched only once the earlier ones are exhausted: if FEF covers the need, nothing is deducted from
the IRS share. -/
theorem deducao235_ordem (n f i d m : Int) (h : n ≤ f) : (deducao235 n f i d m).2.1 = 0 := by
  unfold deducao235; simp only; omega

/-! ## Art. 242 -/

/-- Source: Lei 71/2018 [corpo] art. 242 n.º 2 (vigor 1900-01-01). ERSE completes the cost-benefit analysis within 30
days after consulting the Fuel Council and the Competition Authority. -/
def prazoERSE242 (consulta : Date) : Date := fimDoPrazo consulta 30

/-! ## Art. 249 -/

/-- Source: Lei 71/2018 [corpo] art. 249 (vigor 1900-01-01). In 2019 the ISP collected on coloured and marked diesel is
consigned up to 10 000 000 €. -/
def consignado249 (receitaISPcolorido : Cents) : Cents := max 0 (min receitaISPcolorido 1000000000)

/-- Source: Lei 71/2018 [corpo] art. 249 (vigor 1900-01-01). The consigned amount is split between PDR 2020 and Mar 2020
in the ratio of the European funds involved. -/
def reparticaoValida249 (receita partePDR parteMar fundosPDR fundosMar : Cents) : Bool :=
  decide (partePDR + parteMar = consignado249 receita ∧ partePDR * fundosMar = parteMar * fundosPDR)

theorem consignado249_teto (r : Cents) : 0 ≤ consignado249 r ∧ consignado249 r ≤ 1000000000 := by
  unfold consignado249 Cents at *; omega

/-! ## Art. 250 -/

inductive Beneficiario250 where
  | pequenoAgricultor | pequenoAquicultor | pequenaPescaArtesanalCosteira | outro
  deriving DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 250 (vigor 1900-01-01). In 2019 small farmers, aquaculturists and artisanal and
coastal fishers using coloured diesel with annual consumption up to 2000 l get an uplift of 0,06 € per litre. -/
def majoracao250 (b : Beneficiario250) (litros : Nat) : Cents :=
  if b != .outro && litros ≤ 2000 then 6 * (litros : Int) else 0

/-- Cliff at the 2000 l ceiling: 120 € at 2000 l, nothing at 2001 l. -/
theorem majoracao250_degrau :
    majoracao250 .pequenoAgricultor 2000 = 12000 ∧ majoracao250 .pequenoAgricultor 2001 = 0 := by decide

/-! ## Art. 251 -/

/-- Source: Lei 71/2018 [corpo] art. 251 n.º 1 (vigor 1900-01-01). While the regime of Lei 114/2017 art. 220 n.º 3 is
not approved, small artisanal/coastal fishing and small aquaculture get, in 2019, a per-litre discount on petrol equal
to the rate reduction applicable to fishing diesel under IEC art. 93 n.º 3 b) (rates are inputs, cents per litre). -/
def descontoGasolina251 (regimeAprovado beneficiario : Bool) (taxaNormalGasoleo taxaReduzidaPesca : Cents) : Cents :=
  if !regimeAprovado && beneficiario then taxaNormalGasoleo - taxaReduzidaPesca else 0

/-- Source: Lei 71/2018 [corpo] art. 251 n.º 2 (vigor 1900-01-01). The implementing portaria is due by 31 January
2019. -/
def prazoPortaria251 : Date := ⟨2019, 1, 31⟩

end Law.Acts.Lei_71_2018.P034
