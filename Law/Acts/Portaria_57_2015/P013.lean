import Law.Common

/-!
# Portaria 57/2015 [anexo], batch 013: direct payments (RPB, greening, young farmers, cotton, small farmers)

## Articles formalized
Art. 3, 5, 5-A, 5-B, 9, 10, 12, 13, 14, 15, 18, 21, 23, 24, 25, 26, 27, 28, 29, 31, 34-A of the annex.

## Units and modelling choices
* Areas and numbers of rights are naturals in hundredths (`Centi`): 0,5 ha = 50, 90 rights = 9000.
* Money in `Law.Cents`; percentages in `Law.Rate` (milli-percent). Art. 5 deductions are kept exact, scaled by
  10^5 (cents × milli-percent), since no rounding is prescribed.
* Facts left to judgment ("parte importante", "devidamente verificada", "previsível", "devidamente fundamentado")
  and facts outside the act (national averages, national ceilings, PU deadlines, which fix by later notices) are
  `Bool`/`Date`/number inputs.
* Art. 5-A/5-B: convergence is one formula `convergir` with fraction `num/den`; the statutory fractions are 1/6 (2021)
  and 1/5 (2022). n.º 5 ("a fixação do aumento será ajustada") is modelled as using a smaller fraction; the
  reduction of rights above the average is a proportional fraction `k ≤ 1` of the excess (n.ºs 2-3), so the value
  never falls below the average ("até ao limite do valor médio").
* Art. 12 n.ºs 6-7: n.º 7 describes the farmers of alínea b) with the words of alínea a) ("que se instalem pela
  primeira vez"); the categories are read by alínea (a = young farmer, 5-year window of n.º 8; b = farmer starting
  activity, 2-year window of n.º 9). Drafting slip only, note.
* Art. 13 n.º 3 b) and g): "descontados" (masculine plural) agrees with "hectares ... declarados", so the subtraction
  applies to the second term of the minimum (`numDireitosG` vs. `numDireitosG_alt`; the other reading never gives
  more, theorem `leitura_alternativa_g_menor`). Note, not a finding.
* Art. 13 n.º 7 is read literally: if the remaining amount does not cover all alínea c) candidacies, none is served.
* Art. 15 n.º 8: the notice period of 10 working days is an input (number of working days between notice and start);
  no holiday calendar is modelled.
* Art. 26: the 5-year windows are counted in claim years, the installation year counting as year 1 unless the
  installation is after the PU deadline (n.º 3).

## Notes (not findings)
* Art. 12 n.º 2 / art. 27 n.º 1: the listed qualification levels skip level 3 (2, 4, 5 and 6-8), so a level-3
  qualification in areas 621-623 does not count by itself (`nivel3_nao_basta`); for young farmers art. 12 and art. 27
  require exactly the same competences (`competencia_12_jovem_eq_27`).
* Art. 23 n.º 3 (authorizations only while ratio ≥ 95,5 %) and art. 24 n.º 1 (reconversion only below 95 %) leave a
  band [95 %, 95,5 %) where changes are refused but no reconversion is imposed (`banda_95_955`): a deliberate buffer.
* Art. 21 n.º 7 allows soil work from 1 March on melliferous fallow (only EFA of art. 25 n.º 1 a) is excluded), while
  art. 25 n.º 3 forbids it until 31 July for EFA purposes (`pousio_melifero_dois_efeitos`); art. 21 n.º 7 is limited
  "para efeitos do presente artigo", so both hold for their own purposes. Not a conflict.
* Art. 5 n.º 1 a)/b): the boundary 300 000 euros belongs to both bands; harmless (the 100 % band starts above it).

## Findings
None.

## Left out
* The content of Reg. (UE) 1307/2013, 1306/2013, 639/2014, Desp. normativos 3/2015, 6/2015, 14/2014 and annexes
  II, III, V, VI (parameters or Bool inputs here).
-/

namespace Law.Acts.Portaria_57_2015.P013

open Law

/-- Hundredths (of a hectare or of a payment right). -/
abbrev Centi := Nat

/-! ## Art. 3 — minimum requirements -/

/-- Source: Portaria 57/2015 [anexo] art. 3 n.º 2 (vigor 2015-11-26). Minimum eligible area 0,5 ha (in hundredths). -/
def superficieMinima : Centi := 50

/-- Source: Portaria 57/2015 [anexo] art. 3 n.º 3 (vigor 2015-11-26). Coupled-support amount that overrides the area threshold: 100 euros. -/
def montanteMinimoAssociados : Cents := 10000

/-- Source: Portaria 57/2015 [anexo] art. 3 n.ºs 1-4 (vigor 2015-11-26). Eligibility for direct payments: active farmer, activity in national territory, and (Azores/Madeira, or area ≥ 0,5 ha before reductions, or coupled payments of the year ≥ 100 euros). -/
def elegivelPagamentosDiretos (ativo territorioNacional regiaoAutonoma : Bool)
    (area : Centi) (montanteAssociados : Cents) : Bool :=
  ativo && territorioNacional &&
    (regiaoAutonoma || decide (area ≥ superficieMinima) || decide (montanteAssociados ≥ montanteMinimoAssociados))

/-- n.º 4: in the autonomous regions area and amount are irrelevant. -/
theorem regiao_autonoma_sem_limiar (a a' : Centi) (m m' : Cents) :
    elegivelPagamentosDiretos true true true a m = elegivelPagamentosDiretos true true true a' m' := by
  simp [elegivelPagamentosDiretos]

/-- On the mainland, a holding below 0,5 ha with less than 100 euros of coupled support is excluded. -/
theorem continente_pequena_excluida (a : Centi) (m : Cents) (ha : a < 50) (hm : m < 10000) :
    elegivelPagamentosDiretos true true false a m = false := by
  unfold Cents Centi at *
  simp [elegivelPagamentosDiretos, superficieMinima, montanteMinimoAssociados]
  omega

/-! ## Art. 5 — reduction of payments -/

/-- Source: Portaria 57/2015 [anexo] art. 5 n.º 1 a) (vigor 2018-01-26). Upper threshold 300 000 euros. -/
def limiar300k : Cents := 30000000

/-- Source: Portaria 57/2015 [anexo] art. 5 n.º 1 b) (vigor 2018-01-26). Lower threshold 150 000 euros. -/
def limiar150k : Cents := 15000000

/-- Source: Portaria 57/2015 [anexo] art. 5 n.ºs 2-3 (vigor 2018-01-26). Amount on which deductions are computed: base payment minus permanent-labour salaries of the previous year, only if declared to IFAP by the end of the PU period. -/
def baseReducao (montante salarios : Cents) (declaradoNoPrazo : Bool) : Cents :=
  if declaradoNoPrazo then (if montante ≥ salarios then montante - salarios else 0) else montante

/-- Source: Portaria 57/2015 [anexo] art. 5 n.º 1 (vigor 2018-01-26). Deduction, scaled by 10^5 (cents × milli-percent): 100 % above 300 000 euros, 5 % between 150 000 and 300 000 euros. -/
def deducaoScaled (b : Cents) : Int :=
  (if b > limiar300k then (b - limiar300k) * 100000 else 0) +
  (if b > limiar150k then ((if b > limiar300k then limiar300k else b) - limiar150k) * 5000 else 0)

/-- Source: Portaria 57/2015 [anexo] art. 5 n.ºs 1-3 (vigor 2018-01-26). Base payment after the deduction, scaled by 10^5. -/
def pagamentoBaseReduzidoScaled (montante salarios : Cents) (declarado : Bool) : Int :=
  montante * 100000 - deducaoScaled (baseReducao montante salarios declarado)

/-- Without salaries to subtract, the base payment after reduction never exceeds 292 500 euros. -/
theorem teto_efetivo (m : Cents) :
    pagamentoBaseReduzidoScaled m 0 false ≤ 29250000 * 100000 := by
  unfold pagamentoBaseReduzidoScaled baseReducao deducaoScaled limiar300k limiar150k
  unfold Cents at *
  simp only [Bool.false_eq_true, if_false]
  split <;> split <;> (try split) <;> omega

/-- The deduction is monotone in the base: declaring salaries can only lower it. -/
theorem deducao_monotona (b b' : Cents) (h : b ≤ b') : deducaoScaled b ≤ deducaoScaled b' := by
  unfold deducaoScaled limiar300k limiar150k
  unfold Cents at *
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: Portaria 57/2015 [anexo] art. 5 n.º 4 (vigor 2018-01-26). Transfers of rights are assessed under art. 60 of Reg. 1306/2013 when the transferor's rights in the previous PU exceed 150 000 euros. -/
def transferenciaAvaliada (direitosDetidos : Cents) : Bool := decide (direitosDetidos > limiar150k)

/-! ## Art. 5-A / 5-B — internal convergence -/

/-- Source: Portaria 57/2015 [anexo] art. 5-A n.º 1, art. 5-B n.º 1 (vigor 2022-02-03). Statutory increase fraction (num, den) for rights below the national average: 1/6 in 2021, 1/5 in 2022; rights held on 31 December of the previous year. -/
def fracaoConvergencia (ano : Nat) : Option (Nat × Nat) :=
  if ano = 2021 then some (1, 6) else if ano = 2022 then some (1, 5) else none

/-- Source: Portaria 57/2015 [anexo] art. 5-A n.ºs 1-5, art. 5-B n.ºs 1-5 (vigor 2022-02-03). New unit value times `den`: below average `v` rises by `num/den` of the gap (n.º 1, possibly adjusted down under n.º 5); above average it is cut by `kNum/kDen` of the excess over the average (n.ºs 2-3). -/
def convergirScaled (v media : Cents) (num den kNum kDen : Nat) : Int :=
  if v < media then v * den + (media - v) * num
  else v * den - ((v - media) * kNum * den) / kDen

/-- Rights below the average rise but never overshoot the average. -/
theorem convergir_abaixo (v media : Cents) (num den kN kD : Nat) (h : v < media) (hf : num ≤ den) :
    v * den ≤ convergirScaled v media num den kN kD ∧ convergirScaled v media num den kN kD ≤ media * den := by
  unfold Cents at *
  unfold convergirScaled
  simp only [h, if_true]
  have h1 : (0 : Int) ≤ (media - v) * num := Int.mul_nonneg (by omega) (by omega)
  have h2 : (media - v) * num ≤ (media - v) * den :=
    Int.mul_le_mul_of_nonneg_left (by exact_mod_cast hf) (by omega)
  constructor
  · omega
  · have : v * (den : Int) + (media - v) * den = media * den := by
      rw [← Int.add_mul]; congr 1; omega
    omega

/-- Rights above the average are cut but never below the average (proportional fraction at most 1). -/
theorem convergir_acima (v media : Cents) (num den kN kD : Nat) (h : media ≤ v) (hk : kN ≤ kD) (hd : 0 < kD) :
    media * den ≤ convergirScaled v media num den kN kD := by
  unfold Cents at *
  unfold convergirScaled
  have hn : ¬ v < media := by omega
  simp only [hn, if_false]
  have hx : (0 : Int) ≤ (v - media) * den := Int.mul_nonneg (by omega) (by omega)
  have hle : (v - media) * kN * den ≤ (v - media) * den * kD := by
    rw [Int.mul_assoc, Int.mul_comm (kN : Int) den, ← Int.mul_assoc]
    exact Int.mul_le_mul_of_nonneg_left (by exact_mod_cast hk) hx
  have hdiv : ((v - media) * kN * den) / kD ≤ (v - media) * den :=
    Int.ediv_le_of_le_mul (by omega) hle
  have : v * (den : Int) - (v - media) * den = media * den := by
    rw [← Int.sub_mul]; congr 1; omega
  omega

/-! ## Art. 9 — first allocation -/

/-- Source: Portaria 57/2015 [anexo] art. 9 n.ºs 2-3 (vigor 2015-11-26). Sale or lease clause between active farmers applies when the deed/contract is dated between 15 May 2014 and the last date for the first-allocation request. -/
def clausulaContratualAplica (dataContrato ultimaData : Date) (ambosAtivos : Bool) : Bool :=
  ambosAtivos && decide (Date.mk 2014 5 15 ≤ dataContrato) && decide (dataContrato ≤ ultimaData)

/-- Who holds the rights covered by the clause. -/
inductive Titular | cedente | cessionario
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 9 n.º 2 b), n.º 3 b), n.º 4 (vigor 2015-11-26). Rights under the clause are allocated to the seller/landlord and transferred automatically to the buyer/tenant; on termination of the lease they return to the landlord unless expired. -/
def titularClausula (arrendamento contratoCessado caducados : Bool) : Option Titular :=
  if arrendamento && contratoCessado then (if caducados then none else some .cedente) else some .cessionario

/-- Calculation method for landlords who had RPU rights temporarily transferred in 2013. -/
inductive MetodoCalculo | geral | senhorioRPU2013
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 9 n.ºs 1, 5, 6, 8 (vigor 2015-11-26). Method: n.º 5 (2014 payments/hectares of the leased RPU rights) only for landlords with PU 2013 and temporary RPU transfers in 2013, for leases ending before 1 June 2019, absent written agreement of both parties for the general method. -/
def metodoCalculo (senhorioPU2013ComTransferencia : Bool) (fimContrato : Date) (acordoEscrito : Bool) : MetodoCalculo :=
  if senhorioPU2013ComTransferencia && decide (fimContrato < Date.mk 2019 6 1) && !acordoEscrito then .senhorioRPU2013
  else .geral

/-- Source: Portaria 57/2015 [anexo] art. 9 n.ºs 9-10 (vigor 2015-11-26). Reference year for the initial unit value: 2013 when 2014 direct payments fell below 90 % of 2013 owing to force majeure/exceptional circumstance, communicated with evidence by the last day of PU 2015. -/
def anoReferenciaValor (pag2014 pag2013 : Cents) (forcaMaior : Bool) (comunicacao ultimoDiaPU2015 : Date) : Nat :=
  if forcaMaior && decide (pag2014 * 100 < pag2013 * 90) && decide (comunicacao ≤ ultimoDiaPU2015) then 2013 else 2014

/-- Source: Portaria 57/2015 [anexo] art. 9 n.º 11 (vigor 2015-11-26). Deadline for IFAP to inform the definitive value and number of rights for each year up to 2019. -/
def prazoInformacaoIFAP : Date := ⟨2016, 4, 1⟩

/-! ## Art. 10 — additional force-majeure cases -/

/-- Source: Portaria 57/2015 [anexo] art. 10 a)-c) (vigor 2016-02-12). National cases of force majeure on top of Reg. 1306/2013 art. 2(2): professional incapacity over six months duly verified; unforeseeable expropriation of the whole or an important part; land consolidation or public land-planning intervention. -/
def forcaMaiorNacional (mesesIncapacidade : Nat) (incapacidadeVerificada : Bool)
    (expropriacaoTotalOuParteImportante expropriacaoPrevisivel : Bool) (emparcelamento : Bool) : Bool :=
  (incapacidadeVerificada && decide (mesesIncapacidade > 6)) ||
  (expropriacaoTotalOuParteImportante && !expropriacaoPrevisivel) || emparcelamento

/-- Exactly six months of incapacity is not enough ("superior a seis meses"). -/
theorem incapacidade_seis_meses_nao_basta :
    forcaMaiorNacional 6 true false false false = false := by decide

/-! ## Art. 12 / art. 27 — competences and access to the national reserve -/

/-- Competences and training of a farmer (art. 12 n.º 2, art. 27 n.º 1). -/
structure Competencias where
  /-- qualification level (QNQ) -/
  nivel : Nat
  /-- the qualification is in areas 621/622/623 (levels 2-5) or agricultural/forestry/animal higher education (6-8) -/
  areaAgricola : Bool
  cursoEmpresarioAgricola : Bool
  outraFormacaoDR : Bool
  /-- 50 h UFCD 7580 (ref. 621312) or 4436 (ref. 623166) -/
  ufcd50h : Bool
  /-- 150 h of other units of the same references, excluding annex V -/
  outras150h : Bool
  aconselhamentoAgricola : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 12 n.º 2 (vigor 2022-02-03). Competence for national reserve applicants of n.º 1 a)/b); level 2 counts only for young farmers (alínea e)). -/
def competente12 (c : Competencias) (jovem : Bool) : Bool :=
  (c.areaAgricola && (decide (c.nivel ∈ [4, 5, 6, 7, 8]) || (jovem && decide (c.nivel = 2)))) ||
  c.cursoEmpresarioAgricola || c.outraFormacaoDR || (c.ufcd50h && (c.outras150h || c.aconselhamentoAgricola))

/-- Source: Portaria 57/2015 [anexo] art. 27 n.º 1 (vigor 2021-02-12). Competence for the young-farmer payment. -/
def competente27 (c : Competencias) : Bool :=
  (c.areaAgricola && decide (c.nivel ∈ [2, 4, 5, 6, 7, 8])) ||
  c.cursoEmpresarioAgricola || c.outraFormacaoDR || (c.ufcd50h && (c.outras150h || c.aconselhamentoAgricola))

/-- Source: Portaria 57/2015 [anexo] art. 12 n.ºs 4, 11, art. 27 n.º 2 (vigor 2022-02-03). Legal persons: enough that one young farmer in capital and management (or one controlling partner) meets the requirement, demonstrated by the PU amendment deadline. -/
def competentePessoaColetiva (membros : List Competencias) (req : Competencias → Bool)
    (dataDemonstracao limiteAlteracaoPU : Date) : Bool :=
  membros.any req && decide (dataDemonstracao ≤ limiteAlteracaoPU)

/-- For young farmers, art. 12 n.º 2 and art. 27 n.º 1 require exactly the same competences. -/
theorem competencia_12_jovem_eq_27 (c : Competencias) : competente12 c true = competente27 c := by
  cases c with
  | mk n a b o u h s =>
    simp only [competente12, competente27, Bool.true_and]
    cases a <;> by_cases h2 : n = 2 <;> simp [h2]

/-- Level 3 never suffices by itself (the lists skip it). -/
theorem nivel3_nao_basta (j : Bool) :
    competente12 ⟨3, true, false, false, false, false, false⟩ j = false ∧
    competente27 ⟨3, true, false, false, false, false, false⟩ = false := by
  cases j <;> decide

/-- A level-2 qualification serves a young farmer but not a farmer starting activity. -/
theorem nivel2_so_jovem :
    competente12 ⟨2, true, false, false, false, false, false⟩ true = true ∧
    competente12 ⟨2, true, false, false, false, false, false⟩ false = false := by decide

/-- Source: Portaria 57/2015 [anexo] art. 12 n.ºs 8-9 (vigor 2022-02-03). Start of agricultural activity no more than `anos` years before the application (5 for young farmers, 2 for farmers starting activity). -/
def inicioDentroDe (inicio pedido : Date) (anos : Nat) : Bool :=
  decide (inicio ≤ pedido) && decide (pedido ≤ Date.mk (inicio.y + anos) inicio.m inicio.d)

/-- Categories of applicants to the national reserve (art. 12). -/
inductive Categoria
  | jovem              -- n.º 1 a)
  | inicioAtividade    -- n.º 1 b)
  | forcaMaior         -- n.º 1 c)
  | jovemRPU2014       -- n.º 5 a)
  | menos05ha2013      -- n.º 5 b)
  | rpuSemAtivacao2013 -- n.º 5 d)
  | compraInvestimento -- n.º 5 e)
  | decisaoJudicial    -- n.º 10
  | vulneravelExcesso  -- n.º 12 a)
  | vulneravelSemDireitos -- n.º 12 b)
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 12 n.ºs 1, 2, 5, 8, 9, 10, 12, 13 (vigor 2022-02-03). Access to the national reserve: n.º 1 a)/b) need competence and the 5- or 2-year start window; n.º 5 cases only for 2015 applications; n.º 12 only in 2022, in a vulnerable zone and not common land. `condicao` is the category's own factual condition (e.g. n.º 12 a) excess hectares in 2018, 2019 and 2020). -/
def acessoReserva (cat : Categoria) (ativo : Bool) (anoPedido : Nat) (competente : Bool)
    (inicio pedido : Date) (zonaVulneravel baldio : Bool) (condicao : Bool) : Bool :=
  match cat with
  | .jovem => ativo && competente && inicioDentroDe inicio pedido 5 && condicao
  | .inicioAtividade => ativo && competente && inicioDentroDe inicio pedido 2 && condicao
  | .forcaMaior => ativo && condicao
  | .jovemRPU2014 | .menos05ha2013 | .rpuSemAtivacao2013 | .compraInvestimento =>
      decide (anoPedido = 2015) && condicao
  | .decisaoJudicial => condicao
  | .vulneravelExcesso | .vulneravelSemDireitos =>
      decide (anoPedido = 2022) && zonaVulneravel && !baldio && condicao

/-- n.º 12 is spent outside 2022. -/
theorem vulneravel_so_2022 (c : Categoria) (h : c = .vulneravelExcesso ∨ c = .vulneravelSemDireitos)
    (a : Bool) (y : Nat) (hy : y ≠ 2022) (k : Bool) (i p : Date) (z b cond : Bool) :
    acessoReserva c a y k i p z b cond = false := by
  rcases h with rfl | rfl <;> simp [acessoReserva, hy]

/-! ## Art. 13 — allocation from the national reserve -/

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 1 (vigor 2022-02-03). Unit value: national average of the allocation year, except for n.º 1 c) (force majeure) applicants, whose value is not fixed here. -/
def valorDireitoReserva (cat : Categoria) (mediaNacional : Cents) : Option Cents :=
  if cat = .forcaMaior then none else some mediaNacional

/-- Inputs to the number of rights (hundredths). -/
structure DadosNumero where
  declaradosPU : Centi
  detidos : Centi
  direitosDecisao : Centi
  direitosReserva2014 : Centi
  declarados2014 : Centi
  declarados2015 : Centi
  haEscritura : Centi
  atribuidosArt7n3 : Centi
  declaradosVulneravel2022 : Centi

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 3 g) (vigor 2022-02-03). n.º 5 e) purchasers: lesser of deed hectares and PU 2015 hectares less rights from art. 7 n.º 3 of Desp. normativo 3/2015 (grammatical reading). -/
def numDireitosG (d : DadosNumero) : Centi := min d.haEscritura (d.declarados2015 - d.atribuidosArt7n3)

/-- Alternative reading of n.º 3 g): subtract after the minimum. -/
def numDireitosG_alt (d : DadosNumero) : Centi := min d.haEscritura d.declarados2015 - d.atribuidosArt7n3

/-- The alternative reading never gives more rights, and can give fewer. -/
theorem leitura_alternativa_g_menor (d : DadosNumero) : numDireitosG_alt d ≤ numDireitosG d := by
  unfold numDireitosG_alt numDireitosG; unfold Centi at *; omega

/-- Source: Portaria 57/2015 [anexo] art. 13 n.ºs 2, 3 (vigor 2022-02-03). Number of rights by category, in hundredths; "detidos" includes rights from the first allocation, which come first (n.º 2). -/
def numDireitos (cat : Categoria) (d : DadosNumero) : Option Centi :=
  match cat with
  | .jovem | .inicioAtividade => some (d.declaradosPU - d.detidos)
  | .decisaoJudicial => some (min d.direitosDecisao (d.declaradosPU - d.detidos))
  | .jovemRPU2014 => some (min d.declaradosPU (max 9000 d.direitosReserva2014))
  | .menos05ha2013 => some 50
  | .rpuSemAtivacao2013 => some (min d.declarados2014 d.declarados2015)
  | .compraInvestimento => some (numDireitosG d)
  | .vulneravelExcesso => some (d.declaradosVulneravel2022 - d.detidos)
  | .vulneravelSemDireitos => some d.declaradosVulneravel2022
  | .forcaMaior => none

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 10 (vigor 2022-02-03). Cap: hectares held in ownership or under a lease of at least five years; on common land, the number of rights of use of the baldio. -/
def limitarNumero (n : Centi) (haProprios haArrendados5anos : Centi) (direitosBaldio : Option Centi) : Centi :=
  let n1 := min n (haProprios + haArrendados5anos)
  match direitosBaldio with
  | some b => min n1 b
  | none => n1

/-- Source: Portaria 57/2015 [anexo] art. 13 n.ºs 8-9 (vigor 2022-02-03). Year in which a final court/administrative decision may be served: the same year if dated by the last PU day, otherwise the following year. -/
def anoAtribuicaoDecisao (dataDecisao ultimoDiaPU : Date) : Nat :=
  if dataDecisao ≤ ultimoDiaPU then ultimoDiaPU.y else ultimoDiaPU.y + 1

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 5 (vigor 2022-02-03). Shortfall covered by a linear reduction of existing rights when the reserve does not cover n.º 4 candidacies. -/
def reducaoLinearNecessaria (necessidade disponivel : Cents) : Cents :=
  if necessidade > disponivel then necessidade - disponivel else 0

/-- Source: Portaria 57/2015 [anexo] art. 13 n.ºs 6-7 (vigor 2022-02-03). Alínea c) candidacies are served after those of n.º 4, only if what remains covers all of them. -/
def servirForcaMaior (restante necessidadeC : Cents) : Bool := decide (restante ≥ necessidadeC)

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 11 (vigor 2022-02-03). Common land: local grazing with at least 0,2 LU (CN) of ruminants/equines per hectare; LU in hundredths, area in hundredths of ha. -/
def encabecamentoBaldioOK (centiCN : Nat) (area : Centi) : Bool := decide (5 * centiCN ≥ area)

/-- Species groups for the retention period. -/
inductive Especie | bovino | ovino | caprino | equideo
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 13 n.º 12 (vigor 2022-02-03). Retention period: 1 January-30 April for cattle, sheep and goats; 1 January-31 December for equines. -/
def periodoRetencao (ano : Nat) : Especie → Date × Date
  | .equideo => (⟨ano, 1, 1⟩, ⟨ano, 12, 31⟩)
  | _ => (⟨ano, 1, 1⟩, ⟨ano, 4, 30⟩)

/-- 0,2 CN/ha: 20 hectares of common land need 4 CN. -/
theorem encabecamento_exemplo : encabecamentoBaldioOK 400 2000 = true ∧ encabecamentoBaldioOK 399 2000 = false := by
  decide

/-! ## Art. 14 — rights unused because of force majeure -/

/-- Source: Portaria 57/2015 [anexo] art. 14 n.ºs 1-2 (vigor 1900-01-01). Rights not activated for two consecutive years owing to art. 10 force majeure do not revert to the reserve if a reasoned, evidenced request is filed by the end of the second year's PU period. -/
def direitosNaoRevertem (anosConsecutivosSemAtivar : Nat) (forcaMaior fundamentadoComProva : Bool)
    (dataPedido fimPU2ano : Date) : Bool :=
  forcaMaior && decide (anosConsecutivosSemAtivar = 2) && fundamentadoComProva && decide (dataPedido ≤ fimPU2ano)

/-! ## Art. 15 — eligibility of parcels -/

/-- Source: Portaria 57/2015 [anexo] art. 15 n.º 1 (vigor 2018-01-26). Subparcels must be at the farmer's disposal on 31 May and eligible all calendar year, save force majeure. -/
def subparcelaElegivel (disponivel31Maio elegivelTodoAno forcaMaior : Bool) : Bool :=
  disponivel31Maio && (elegivelTodoAno || forcaMaior)

/-- Source: Portaria 57/2015 [anexo] art. 15 n.ºs 8-9 (vigor 2018-01-26). Non-agricultural activities on n.º 2 subparcels: at most 30 days, notified to IFAP at least 10 working days in advance with subparcels, start date, duration and purpose. -/
def atividadeNaoAgricolaPermitida (duracaoDias diasUteisAntecedencia : Nat) (comunicacaoCompleta : Bool) : Bool :=
  decide (duracaoDias ≤ 30) && decide (diasUteisAntecedencia ≥ 10) && comunicacaoCompleta

/-! ## Art. 18 — windfall profits -/

/-- Source: Portaria 57/2015 [anexo] art. 18 n.ºs 1, 2, 4, 5 (vigor 2015-11-26). Windfall clause applies: sale/lease/lease end after 31 May 2014 (lease of at least one year), eligible area 2015 down by more than 35 % on 2014, no art. 9 n.ºs 2-3 clause, decrease not due to changed eligibility criteria. -/
def ganhosExcecionaisAplica (dataFacto : Date) (arrendamento : Bool) (duracaoArrendamentoAnos : Nat)
    (area2014 area2015 : Centi) (clausulaArt9 alteracaoCriterios : Bool) : Bool :=
  decide (Date.mk 2014 5 31 < dataFacto) && (!arrendamento || decide (duracaoArrendamentoAnos ≥ 1)) &&
  decide ((area2014 - area2015) * 100 > 35 * area2014) && !clausulaArt9 && !alteracaoCriterios

/-- Source: Portaria 57/2015 [anexo] art. 18 n.ºs 3-4 (vigor 2015-11-26). Amount reverting to the reserve: the whole increase, i.e. value after the decrease minus value without it. -/
def reverteReserva (valorApos valorSemDiminuicao : Cents) : Cents :=
  if valorApos > valorSemDiminuicao then valorApos - valorSemDiminuicao else 0

/-- A decrease of exactly 35 % does not trigger the clause. -/
theorem trinta_e_cinco_exato :
    ganhosExcecionaisAplica ⟨2015, 1, 1⟩ false 0 10000 6500 false false = false ∧
    ganhosExcecionaisAplica ⟨2015, 1, 1⟩ false 0 10000 6499 false false = true := by decide

/-! ## Art. 21 — crop diversification -/

/-- Source: Portaria 57/2015 [anexo] art. 21 n.ºs 1-2 (vigor 2018-01-26). Control period: 1 May-31 July of the PU year. -/
def periodoDiversificacao (ano : Nat) : Date × Date := (⟨ano, 5, 1⟩, ⟨ano, 7, 31⟩)

/-- Source: Portaria 57/2015 [anexo] art. 21 n.ºs 5, 7 (vigor 2018-01-26). Soil work on fallow on date `d` (year `ano`) for diversification: free outside 1 Feb-31 Jul; from 1 March if IQFP ≤ 3, IFAP informed at least 15 days ahead, PU already submitted, and the parcel is not EFA fallow (art. 25 n.º 1 a)). -/
def mobilizacaoPousioPermitida21 (ano : Nat) (d : Date) (iqfp diasAntecedencia : Nat)
    (puSubmetido efaPousio : Bool) : Bool :=
  !(decide (Date.mk ano 2 1 ≤ d) && decide (d ≤ Date.mk ano 7 31)) ||
  (decide (Date.mk ano 3 1 ≤ d) && decide (iqfp ≤ 3) && decide (diasAntecedencia ≥ 15) && puSubmetido && !efaPousio)

/-- Source: Portaria 57/2015 [anexo] art. 21 n.º 7 b) (vigor 2018-01-26). After informing IFAP of soil work, no PU amendment may be filed later than that date. -/
def alteracaoPUPermitida (dataAlteracao dataInformacao : Date) : Bool := decide (dataAlteracao ≤ dataInformacao)

/-! ## Art. 23 / 24 — permanent grassland -/

/-- Source: Portaria 57/2015 [anexo] art. 23 n.ºs 1-3 (vigor 2016-12-17). Change of use of permanent grassland: exempt parcels need only prior notice; otherwise IFAP authorization, given only while the ratio is ≥ 95,5 % of the national reference (milli-percent). -/
def alteracaoUsoAutorizavel (isentaReconversao : Bool) (racio : Rate) : Bool :=
  isentaReconversao || decide (racio ≥ 95500)

/-- Source: Portaria 57/2015 [anexo] art. 23 n.º 4 (vigor 2016-12-17). Exchange requests sent to IFAP within 30 days of formalization. -/
def pedidoPermutaTempestivo (formalizacao envio : Date) : Bool :=
  decide (formalizacao ≤ envio) && decide (envio ≤ formalizacao.addDays 30)

/-- Source: Portaria 57/2015 [anexo] art. 24 n.º 1 (vigor 1900-01-01). National reconversion when the annual ratio is below 95 % of the reference; target 98 %. -/
def reconversaoNacional (racio : Rate) : Option Rate := if racio < 95000 then some 98000 else none

/-- Source: Portaria 57/2015 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Reconverted grassland must stay so for the five years after the triggering fact. -/
def anosPermanenciaPrado : Nat := 5

/-- In the band [95 %, 95,5 %) non-exempt changes are refused but no reconversion is imposed. -/
theorem banda_95_955 (r : Rate) (h1 : 95000 ≤ r) (h2 : r < 95500) :
    alteracaoUsoAutorizavel false r = false ∧ reconversaoNacional r = none := by
  unfold Rate at *
  simp [alteracaoUsoAutorizavel, reconversaoNacional]
  omega

/-- Whenever reconversion is triggered, change-of-use authorizations are already refused. -/
theorem reconversao_implica_recusa (r : Rate) (h : (reconversaoNacional r).isSome) :
    alteracaoUsoAutorizavel false r = false := by
  unfold reconversaoNacional at h
  unfold Rate at *
  simp [alteracaoUsoAutorizavel]
  split at h <;> simp_all <;> omega

/-! ## Art. 25 — ecological focus areas -/

/-- EFA types of art. 25 n.º 1. -/
inductive TipoSIE | pousio | galeriaRipicola | elementoOrizicultura | bosquete | agroflorestal
  | florestacao | fixadorasAzoto | pousioMelifero
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 25 n.º 5 (vigor 2021-02-12). Weighted EFA area, times 2: factor 1,5 for copses (b) iii)) and melliferous fallow (f)), 1 otherwise. -/
def areaPonderadaX2 (t : TipoSIE) (area : Centi) : Nat :=
  if t = .bosquete ∨ t = .pousioMelifero then 3 * area else 2 * area

/-- Source: Portaria 57/2015 [anexo] art. 25 n.º 1 e) (vigor 2021-02-12). Nitrogen-fixing crops count only on IQFP 1 or 2 parcels, and in mixtures the other crops must be under 50 % (permille). -/
def fixadorasElegiveis (iqfp : Nat) (outrasCulturasPermil : Nat) : Bool :=
  decide (1 ≤ iqfp) && decide (iqfp ≤ 2) && decide (outrasCulturasPermil < 500)

/-- Source: Portaria 57/2015 [anexo] art. 25 n.ºs 10, 12 (vigor 2021-02-12). Melliferous fallow: at least four annex VI species, the least represented at least 10 % of the parcel, and melliferous plants at least 80 % of the cover when other herbaceous plants are present (shares in permille). -/
def pousioMeliferoOK (numEspecies menorEspeciePermil : Nat) (outrasHerbaceas : Bool) (meliferasPermil : Nat) : Bool :=
  decide (numEspecies ≥ 4) && decide (menorEspeciePermil ≥ 100) && (!outrasHerbaceas || decide (meliferasPermil ≥ 800))

/-- Source: Portaria 57/2015 [anexo] art. 25 n.ºs 2, 3 (vigor 2021-02-12). Fallow/melliferous fallow counts as EFA only if identified in that year's PU and not tilled, cropped, grazed (or, for melliferous, harvested) between 1 February and 31 July; `d` is a date on which such an act occurred. -/
def intervencaoPermitidaSIE (ano : Nat) (d : Date) : Bool :=
  !(decide (Date.mk ano 2 1 ≤ d) && decide (d ≤ Date.mk ano 7 31))

/-- Source: Portaria 57/2015 [anexo] art. 25 n.ºs 6, 8 (vigor 2021-02-12). Plant-protection products are banned on EFA fallow (1 Feb-31 Jul), nitrogen-fixing crops (sowing to harvest) and melliferous fallow (whole time), save EU basic substances. -/
def fitofarmacoPermitido (t : TipoSIE) (ano : Nat) (d sementeira colheita : Date) (substanciaBase : Bool) : Bool :=
  substanciaBase ||
  match t with
  | .pousio => intervencaoPermitidaSIE ano d
  | .fixadorasAzoto => !(decide (sementeira ≤ d) && decide (d ≤ colheita))
  | .pousioMelifero => false
  | _ => true

/-- Melliferous fallow that is EFA: on 1 April art. 21 n.º 7 allows soil work (for diversification) while
art. 25 n.º 3 forbids it (for EFA). Both apply, each for its own purpose. -/
theorem pousio_melifero_dois_efeitos :
    mobilizacaoPousioPermitida21 2020 ⟨2020, 4, 1⟩ 2 15 true false = true ∧
    intervencaoPermitidaSIE 2020 ⟨2020, 4, 1⟩ = false := by decide

/-- Weighting raises the counted area of copses by half. -/
theorem bosquete_ponderado (a : Centi) : areaPonderadaX2 .bosquete a = 3 * a := by
  simp [areaPonderadaX2]

/-! ## Art. 26 — young farmers payment -/

/-- Source: Portaria 57/2015 [anexo] art. 26 n.ºs 4, 5 (vigor 2020-01-25). Maximum age (in the year of the first young-farmer PU for legal persons). -/
def idadeMaxima : Nat := 40

/-- Source: Portaria 57/2015 [anexo] art. 26 n.ºs 2, 3, 6 (vigor 2020-01-25). Effective first installation year (earliest official date): the installation year is not counted if after the PU deadline. -/
def anoInstalacaoEfetivo (instalacao prazoPUAnoInstalacao : Date) : Nat :=
  if prazoPUAnoInstalacao < instalacao then instalacao.y + 1 else instalacao.y

/-- Source: Portaria 57/2015 [anexo] art. 26 n.ºs 1, 2, 4, 5, 7 (vigor 2020-01-25). Young-farmer payment in `anoPedido`: RPB rights, competence (art. 27), age ≤ 40, first application within five years of installation, and claim year within five years of the first application. -/
def pagamentoJovemElegivel (direitosRPB competente : Bool) (idade : Nat)
    (anoInst anoPrimeiroPedido anoPedido : Nat) : Bool :=
  direitosRPB && competente && decide (idade ≤ idadeMaxima) &&
  decide (anoInst ≤ anoPrimeiroPedido) && decide (anoPrimeiroPedido < anoInst + 5) &&
  decide (anoPrimeiroPedido ≤ anoPedido) && decide (anoPedido < anoPrimeiroPedido + 5)

/-- At most five claim years per young farmer. -/
theorem jovem_max_cinco_anos (r c : Bool) (i a0 a f : Nat) (h : pagamentoJovemElegivel r c i a0 f a = true) :
    a < f + 5 := by
  simp [pagamentoJovemElegivel] at h; omega

/-- Late installation (after the PU deadline) shifts the window by one year. -/
theorem instalacao_tardia :
    anoInstalacaoEfetivo ⟨2019, 6, 1⟩ ⟨2019, 5, 15⟩ = 2020 ∧
    anoInstalacaoEfetivo ⟨2019, 5, 1⟩ ⟨2019, 5, 15⟩ = 2019 := by decide

/-! ## Art. 28 — young farmers payment amount -/

/-- Source: Portaria 57/2015 [anexo] art. 28 n.º 3 (vigor 1900-01-01). At most 90 activated rights count (hundredths). -/
def maxDireitosJovem : Centi := 9000

/-- Source: Portaria 57/2015 [anexo] art. 28 n.ºs 1-3 (vigor 1900-01-01). Annual amount as (numerator, denominator) in cents: rights (≤ 90) × 25 % × (RPB ceiling 2015 / direct-payments ceiling 2015) × national ceiling 2019 / eligible hectares declared 2015. Rights and hectares in hundredths. -/
def montanteJovem (direitosAtivados : Centi) (tetoRPB2015 tetoDiretos2015 tetoNacional2019 : Cents)
    (haDeclarados2015 : Centi) : Int × Int :=
  ((min direitosAtivados maxDireitosJovem : Nat) * 25 * tetoRPB2015 * tetoNacional2019,
   100 * tetoDiretos2015 * haDeclarados2015)

/-- Rights beyond 90 add nothing. -/
theorem montante_jovem_teto (d : Centi) (h : d ≥ 9000) (a b c : Cents) (e : Centi) :
    montanteJovem d a b c e = montanteJovem 9000 a b c e := by
  unfold Centi at *; simp [montanteJovem, maxDireitosJovem, Nat.min_eq_right h]

/-! ## Art. 29 — cotton -/

/-- Districts where cotton is eligible. -/
inductive Distrito | beja | casteloBranco | evora | faro | portalegre | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 57/2015 [anexo] art. 29 n.ºs 1-5 (vigor 1900-01-01). Cotton-specific payment per eligible hectare: irrigated, kept to boll opening and harvested, catalogued variety, at least 100 000 plants/ha, not more than two consecutive years on the subparcel (counting this one), in Beja, Castelo Branco, Évora, Faro or Portalegre. -/
def algodaoElegivel (regadio mantidoAteCapsulas colhido variedadeCatalogo : Bool)
    (plantasPorHa anosConsecutivos : Nat) (dist : Distrito) : Bool :=
  regadio && mantidoAteCapsulas && colhido && variedadeCatalogo &&
  decide (plantasPorHa ≥ 100000) && decide (anosConsecutivos ≤ 2) && decide (dist ≠ .outro)

/-- A third consecutive year on the same subparcel is excluded. -/
theorem algodao_terceiro_ano : algodaoElegivel true true true true 120000 3 .beja = false := by decide

/-! ## Art. 31 — small farmers scheme -/

/-- Source: Portaria 57/2015 [anexo] art. 31 n.ºs 1-4 (vigor 1900-01-01). Participation in the small farmers scheme in `ano`: in 2015 automatic below 500 euros estimated (unless withdrawn by 9 June 2015) or by opting in in PU 2015; any withdrawal ends participation for later years. -/
def pequenaAgricultura (estimativa2015 : Cents) (dataRetirada2015 : Option Date) (optouPU2015 : Bool)
    (anoRetiradaPosterior : Option Nat) (ano : Nat) : Bool :=
  let auto := decide (estimativa2015 < 50000)
  let retirou2015 := auto && (match dataRetirada2015 with
    | some d => decide (d ≤ Date.mk 2015 6 9) | none => false)
  let entrou := (auto && !retirou2015) || (!auto && optouPU2015)
  entrou && decide (ano ≥ 2015) &&
    (match anoRetiradaPosterior with
     | some r => decide (r > 2015) && decide (ano < r)
     | none => true)

/-- A late withdrawal (after 9 June 2015) has no effect in 2015. -/
theorem retirada_tardia : pequenaAgricultura 40000 (some ⟨2015, 6, 10⟩) false none 2015 = true := by decide

/-! ## Art. 34-A — redistributive payment -/

/-- Source: Portaria 57/2015 [anexo] art. 34-A n.ºs 1-2 (vigor 2022-02-03). Eligible hectares paid under the redistributive payment (hundredths): first 5 ha activated with RPB rights, first 10 ha in 2022. -/
def haRedistributivo (ano : Nat) (haAtivadosRPB : Centi) : Centi :=
  min haAtivadosRPB (if ano = 2022 then 1000 else 500)

/-- The 2022 cap doubles the general one. -/
theorem redistributivo_2022_dobro (h : Centi) : haRedistributivo 2022 h ≤ 1000 ∧ haRedistributivo 2021 h ≤ 500 := by
  unfold Centi at *; simp [haRedistributivo]; omega

end Law.Acts.Portaria_57_2015.P013
