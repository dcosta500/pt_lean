import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 50/2016 (Regulamento do regime de apoio à aquicultura, Mar 2020), part 7

## Articles formalized
Anexo: 5 (eligibility of operations: not concluded, in the PO zone, typology, 5 000 € floor for productive
investment, exclusions), 7 (beneficiary eligibility: financial capacity with the art. 13 exemption, licences, market
report and viability study above 50 000 €), 8 (eligible expenses: 8 % cap on ancillary costs of innovation operations,
watchman housing ≤ 40 000 € and ≤ 500 €/m², the 20 % and 8 % caps of n.os 2 and 3, exclusions of n.º 4, manager's
discretion of n.º 5), 9 (support rates 50 / 60 / 75 / 100 / 30 %), 13 (final score formulas, 50-point floor,
25 000 € and 100 000 € waivers, ranking and tie-break), 14 (40 / 60 / 5 working-day deadlines, 2 500 000 € ministerial
competence, rejection for missing documents), 15 (30 working days to accept, on pain of lapse), 17 (advance ≤ 50 %,
guarantee, availability cap, total payments ≤ aid), 18 (start within 90 days, finish within 3 years, extension).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Rate`, 1 % = 1000). Scores are integer points; final scores are kept ×10
  (`pfX10`) so the weights 0,3 / 0,4 / 0,5 stay exact.
* Judgement calls (market prospects, "motivo justificado", "imprescindíveis", EU-law compliance timing, significant
  environmental impact) are `Bool` inputs.
* "Dias úteis" are counted with an input calendar, and a period ends on its last one. Art. 18 n.º
  1 a) says "90 dias" without qualification: read as calendar days; the general counting rules of
  other acts are not applied here. "Três anos" adds three to the calendar year.
* Art. 9: precedence is 100 % (n.º 2 c)) > 75 % (b), "sem prejuízo da alínea seguinte" in a)) > 60 % (a)) > 50 %;
  n.º 3 (non-SME undertakings, 30 %) is read as overriding n.º 2 for undertakings. A public-law body is not an
  undertaking. Whether a non-SME producer organisation gets 75 % or 30 % is not settled by the text; we apply n.º 3.
* Art. 13: n.º 4 (AE waived below 25 000 €, PF = AT) is read as overriding n.º 2 c) for productive operations below
  25 000 € (both waivers then apply: PF = AT). The 50-point floor of n.º 3 applies to each component actually
  assessed. `pf_ge_50_of_components` shows the floor on PF itself is implied.
* Art. 7 n.º 1 / 18 n.º 1 f): "exceto nos casos em que essa apreciação não é exigida, nos termos do artigo 13.º".
  Narrow reading: only the case of art. 13 n.º 2 c) (productive operation below 100 000 €). Wide reading: every case in
  which art. 13 does not include VE in the score (innovation and advisory operations too). `capacidade_leituras_diferem`.
  Not a finding: anexo I itself (not in this batch) may settle it.
* Art. 8 n.º 1 d) xiii): "desde que ... não exceda" read as an eligibility condition (above either ceiling the item
  is not eligible), not as a cap on the eligible amount.
* Art. 8 n.º 1 d) xxi) cites "alínea c) do n.º 3 do artigo 4.º", which in the current art. 4 is modernisation, while
  income diversification is alínea e). Read literally the rule is still coherent (structures for diversification
  within modernisation operations), so this is a note; the predicate takes the cited typology as is.

## Findings
* Art. 8 n.os 2 and 3 cap the eligible expense of subalínea xv) and of subalíneas xvi), xvii) and
  xviii) «da alínea c)» of n.º 1. Alínea c) has no subalíneas; the listed items are in alínea d), as
  n.º 4 b) ii) («subalínea xv) da alínea d) do n.º 1») and the base of the same two caps
  («subalíneas i) a xiv) da alínea d)») say. Only the reference is wrong: the caps of 20 %
  (refrigerated vehicles) and 8 % (audits, supervision, guarantees) do apply.
  `capsN2N3_literal_vazio` and `capsN2N3_leituras_diferem` compare them with the letter alone.

## Left out
Anexos I, II and III (financial-capacity test and score scales), the typologies of art. 4 and art. 6 (only used as
inputs), the general rules of DL 159/2014 and of the EU regulations cited, the content of the avisos, the internal
procedure of art. 14 n.os 1, 4, 5, 7.
-/

namespace Law.Acts.Portaria_50_2016.P007

open Law
open Law.Prazos (calendario dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Typology of operation (art. 4 of the Regulamento): n.º 1 innovation, n.º 2 a) creation of advisory services,
n.º 2 b) purchase of advisory services, n.º 3 productive investment (with its alínea letter). -/
inductive Tipologia where
  | inovacao
  | criacaoServicos
  | aquisicaoAconselhamento
  | produtivo (alinea : Char)
  deriving DecidableEq, Repr

def Tipologia.isProdutivo : Tipologia → Bool
  | .produtivo _ => true
  | _ => false

/-! ## Art. 5 — eligibility of operations -/

/-- Source: Portaria 50/2016 [anexo] art. 5 n.º 1 d) (vigor 1900-01-01). Minimum eligible investment of productive
operations: 5 000 €. -/
def investimentoMinimoProdutivo : Cents := 500000

/-- Facts about an operation relevant to art. 5. -/
structure Operacao where
  tipologia : Tipologia
  concluidaNaCandidatura : Bool      -- materially concluded or fully executed at application
  naZonaPO : Bool
  visaObjetivosArt2 : Bool
  investimentoElegivel : Cents
  cumprimentoExigenciaUEObrigatoria : Bool  -- n.º 2 a)
  envolveOGM : Bool                          -- n.º 2 b)
  areaMarinhaProtegida : Bool
  impacteNegativoNaoAtenuavel : Bool        -- n.º 2 c), as determined by the competent authorities
  deriving Repr

/-- Source: Portaria 50/2016 [anexo] art. 5 n.os 1 e 2 (vigor 1900-01-01). An operation is eligible when it is not
concluded at application (payments are irrelevant), lies in the PO zone, pursues art. 2 objectives within an art. 4
typology, has at least 5 000 € of eligible investment if productive, and is not excluded by n.º 2. -/
def operacaoElegivel (o : Operacao) : Bool :=
  !o.concluidaNaCandidatura && o.naZonaPO && o.visaObjetivosArt2
  && (!o.tipologia.isProdutivo || decide (investimentoMinimoProdutivo ≤ o.investimentoElegivel))
  && !o.cumprimentoExigenciaUEObrigatoria && !o.envolveOGM
  && !(o.areaMarinhaProtegida && o.impacteNegativoNaoAtenuavel)

/-! ## Art. 13 — selection (defined before art. 7, which refers to it) -/

/-- Source: Portaria 50/2016 [anexo] art. 13 n.º 2 c) (vigor 1900-01-01). Below 100 000 € the economic-financial
appraisal (VE) of productive operations is not required. -/
def limiarVE : Cents := 10000000

/-- Source: Portaria 50/2016 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Below 25 000 € the strategic appraisal (AE)
is not required. -/
def limiarAE : Cents := 2500000

/-- Source: Portaria 50/2016 [anexo] art. 13 n.º 2 a) e c) (vigor 1900-01-01). VE is part of the score only for
productive operations of at least 100 000 €. -/
def exigeVE (t : Tipologia) (inv : Cents) : Bool := t.isProdutivo && decide (limiarVE ≤ inv)

/-- Source: Portaria 50/2016 [anexo] art. 13 n.º 4 (vigor 1900-01-01). AE is required only from 25 000 €. -/
def exigeAE (inv : Cents) : Bool := decide (limiarAE ≤ inv)

/-- Source: Portaria 50/2016 [anexo] art. 13 n.os 1, 2 e 4 (vigor 1900-01-01). Final score ×10:
n.os 1–2 of art. 4: PF = 0,5 AT + 0,5 AE; n.º 3: PF = 0,3 AT + 0,3 VE + 0,4 AE, or 0,5 AT + 0,5 AE below 100 000 €;
any operation below 25 000 €: PF = AT. -/
def pfX10 (t : Tipologia) (inv : Cents) (sAT sVE sAE : Int) : Int :=
  if !exigeAE inv then 10 * sAT
  else if exigeVE t inv then 3 * sAT + 3 * sVE + 4 * sAE
  else 5 * sAT + 5 * sAE

/-- Source: Portaria 50/2016 [anexo] art. 13 n.º 3 (vigor 1900-01-01). An application is excluded when any assessed
component (AT always; VE and AE when required) is below 50 points. -/
def excluida (t : Tipologia) (inv : Cents) (sAT sVE sAE : Int) : Bool :=
  decide (sAT < 50) || (exigeVE t inv && decide (sVE < 50)) || (exigeAE inv && decide (sAE < 50))

/-- Source: Portaria 50/2016 [anexo] art. 13 n.os 5 e 6 (vigor 1900-01-01). Within a typology, application `a`
ranks ahead of `b` when it has a higher score, or an equal score and was submitted first (`entrada` = order number). -/
def precede (pfA pfB : Int) (entradaA entradaB : Nat) : Bool :=
  decide (pfA > pfB) || (decide (pfA = pfB) && decide (entradaA < entradaB))

/-- If every assessed component reaches 50 points, so does the final score: n.º 3 needs no separate PF floor. -/
theorem pf_ge_50_of_components (t : Tipologia) (inv sAT sVE sAE : Int)
    (h : excluida t inv sAT sVE sAE = false) : 500 ≤ pfX10 t inv sAT sVE sAE := by
  unfold excluida at h
  unfold pfX10
  cases hA : exigeAE inv <;> cases hV : exigeVE t inv <;> simp_all <;> omega

/-- Cliff at 25 000 €: the same operation with a weak strategic appraisal passes just below the threshold and is
excluded at it. -/
theorem cliff_AE_25000 :
    excluida .inovacao 2499999 80 0 40 = false ∧ excluida .inovacao 2500000 80 0 40 = true := by decide

/-- Below 25 000 € a productive operation is scored on AT alone even though n.º 2 c) would give 0,5 AT + 0,5 AE
(the n.º 4 precedence reading matters). -/
theorem n4_prevalece_sobre_n2c :
    pfX10 (.produtivo 'a') 2000000 60 0 100 = 600 ∧ 5 * 60 + 5 * 100 ≠ (600 : Int) := by decide

/-- Ranking is strict: no application precedes itself, and of two distinct entries with equal score exactly one
precedes. -/
theorem precede_total (p : Int) (a b : Nat) (h : a ≠ b) :
    (precede p p a b || precede p p b a) = true ∧ !(precede p p a a) = true := by
  unfold precede
  by_cases hab : a < b <;> simp_all <;> omega

/-! ## Art. 7 — eligibility of beneficiaries -/

/-- Source: Portaria 50/2016 [anexo] art. 7 n.º 2 e) ii) (vigor 2018-11-28). Above 50 000 € a start-up aquaculture
firm must also present a viability study with environmental assessment. -/
def limiarEstudoViabilidade : Cents := 5000000

/-- Source: Portaria 50/2016 [anexo] art. 7 n.º 1 (vigor 2018-11-28). Narrow reading of the exemption: the financial
capacity test is waived only in the case of art. 13 n.º 2 c). -/
def capacidadeExigidaEstrita (t : Tipologia) (inv : Cents) : Bool :=
  !(t.isProdutivo && decide (inv < limiarVE))

/-- Source: Portaria 50/2016 [anexo] art. 7 n.º 1 (vigor 2018-11-28). Wide reading of the exemption: the test is
required only when art. 13 includes VE in the score. -/
def capacidadeExigidaAmpla (t : Tipologia) (inv : Cents) : Bool := exigeVE t inv

/-- Facts about a beneficiary relevant to art. 7 n.º 2. -/
structure Beneficiario where
  capacidadeEquilibrada : Bool       -- anexo I
  novoEstabelecimento : Bool
  autorizacaoInstalacao : Bool
  modernizacao : Bool
  licencaExploracao : Bool
  alteracaoAplicavel : Bool
  autorizacaoAlteracao : Bool
  propriedadeAplicavel : Bool
  propriedadeOuUso : Bool
  inicioAtividadeAquicola : Bool
  relatorioComercializacao : Bool
  planoEmpresarial : Bool
  estudoViabilidade : Bool
  deriving Repr

/-- Source: Portaria 50/2016 [anexo] art. 7 n.os 1 e 2 (vigor 2018-11-28). Beneficiary eligibility (the art. 13
DL 159/2014 criteria are a separate input `criteriosGerais`); `capacidadeExigida` selects the reading of n.º 1. -/
def beneficiarioElegivel (criteriosGerais capacidadeExigida : Bool) (t : Tipologia) (inv : Cents)
    (b : Beneficiario) : Bool :=
  criteriosGerais
  && (!capacidadeExigida || b.capacidadeEquilibrada)
  && (!b.novoEstabelecimento || b.autorizacaoInstalacao)
  && (!b.modernizacao || b.licencaExploracao)
  && (!b.alteracaoAplicavel || b.autorizacaoAlteracao)
  && (!b.propriedadeAplicavel || b.propriedadeOuUso)
  && (!(b.inicioAtividadeAquicola && t.isProdutivo) ||
       (b.relatorioComercializacao && b.planoEmpresarial
        && (!decide (limiarEstudoViabilidade < inv) || b.estudoViabilidade)))

/-- The two readings of the art. 7 n.º 1 exemption differ for an innovation operation: the narrow reading requires
the financial-capacity test, the wide one does not. -/
theorem capacidade_leituras_diferem :
    capacidadeExigidaEstrita .inovacao 20000000 = true ∧ capacidadeExigidaAmpla .inovacao 20000000 = false := by
  decide

/-- For productive operations the two readings coincide. -/
theorem capacidade_leituras_produtivo (c : Char) (inv : Cents) :
    capacidadeExigidaEstrita (.produtivo c) inv = capacidadeExigidaAmpla (.produtivo c) inv := by
  unfold capacidadeExigidaEstrita capacidadeExigidaAmpla exigeVE
  simp only [Tipologia.isProdutivo, Bool.true_and]
  by_cases h : inv < limiarVE <;> simp [h]
  unfold Cents at *
  omega

/-! ## Art. 8 — eligible expenses -/

/-- Source: Portaria 50/2016 [anexo] art. 8 n.º 1 a) vii) (vigor 2021-08-21). In innovation operations, guarantees,
audits, insurance, studies and technical projects are eligible up to 8 % of the other eligible expenses. -/
def acessoriasInovacaoElegivel (acessorias restantes : Cents) : Cents :=
  max 0 (min acessorias (restantes * 8 / 100))

/-- Source: Portaria 50/2016 [anexo] art. 8 n.º 1 d) xiii) (vigor 2021-08-21). Watchman housing is eligible only
inside the establishment, at a total cost ≤ 40 000 € and ≤ 500 €/m² (`custo` in cents, `area` in m²). -/
def vigilanteElegivel (dentroDoEstabelecimento : Bool) (custo : Cents) (area : Nat) : Bool :=
  dentroDoEstabelecimento && decide (custo ≤ 4000000) && decide (custo ≤ 50000 * (area : Int))

/-- Source: Portaria 50/2016 [anexo] art. 8 n.º 1 d) xxi) (vigor 2021-08-21). Diversification structures are an
eligible item only in operations under the cited "alínea c) do n.º 3 do artigo 4.º". -/
def diversificacaoRendimentoElegivel (t : Tipologia) : Bool := t == .produtivo 'c'

/-- Productive-operation expense amounts (cents) for the caps of art. 8 n.os 2 and 3. -/
structure DespesasProdutivas where
  baseIaXIV : Cents      -- items i) to xiv) of n.º 1 d)
  veiculosXV : Cents     -- item xv) of n.º 1 d)
  estudosXVIaXVIII : Cents  -- items xvi) to xviii) of n.º 1 d)
  deriving Repr

/-- Source: Portaria 50/2016 [anexo] art. 8 n.os 2 e 3 (vigor 2021-08-21). Intended reading (cross-reference to
alínea d)): vehicles ≤ 20 % and audits / supervision / guarantees ≤ 8 % of items i) to xiv). Returns the eligible
amounts of xv) and of xvi)–xviii). -/
def capsN2N3 (d : DespesasProdutivas) : Cents × Cents :=
  (max 0 (min d.veiculosXV (d.baseIaXIV * 20 / 100)),
   max 0 (min d.estudosXVIaXVIII (d.baseIaXIV * 8 / 100)))

/-- Source: Portaria 50/2016 [anexo] art. 8 n.os 2 e 3 (vigor 2021-08-21). Literal reading: the caps target
subalíneas of alínea c) of n.º 1, which has none, so nothing is capped. -/
def capsN2N3Literal (d : DespesasProdutivas) : Cents × Cents :=
  (max 0 d.veiculosXV, max 0 d.estudosXVIaXVIII)

/-- By the letter alone, with its wrong alínea, the caps would never reduce anything. -/
theorem capsN2N3_literal_vazio (d : DespesasProdutivas) (h1 : 0 ≤ d.veiculosXV) (h2 : 0 ≤ d.estudosXVIaXVIII) :
    capsN2N3Literal d = (d.veiculosXV, d.estudosXVIaXVIII) := by
  unfold capsN2N3Literal
  simp only [Prod.mk.injEq]
  unfold Cents at *
  omega

/-- Finding: n.os 2 and 3 cite alínea c) instead of d). 100 000 € of base items with 50 000 € of
vehicles and 30 000 € of studies gives 20 000 € and 8 000 € eligible; the letter alone would give
the full amounts. -/
theorem capsN2N3_leituras_diferem :
    capsN2N3 ⟨10000000, 5000000, 3000000⟩ = (2000000, 800000) ∧
    capsN2N3Literal ⟨10000000, 5000000, 3000000⟩ = (5000000, 3000000) := by decide

/-- Under the intended reading, the eligible vehicle amount never exceeds 20 % of the base. -/
theorem veiculos_cap (d : DespesasProdutivas) (h : 0 ≤ d.baseIaXIV) :
    (capsN2N3 d).1 ≤ d.baseIaXIV * 20 / 100 := by
  unfold capsN2N3
  simp only
  unfold Cents at *
  omega

/-- Expense categories excluded by art. 8 n.º 4. -/
inductive Exclusao where
  | telemoveisEscritorio | areasNaoAbrangidas | normasEuropeiasObrigatorias
  | transporteExterno (veiculoXV : Bool) | encargosFuncionamento | ovosLarvasJuvenis
  | preFinanciamento | normasEuropeiasNaoInstalacao (instalacaoOuAmpliacao : Bool)
  deriving DecidableEq, Repr

/-- Source: Portaria 50/2016 [anexo] art. 8 n.º 4 (vigor 2021-08-21). Whether a category is ineligible for the given
typology: a) applies to innovation operations, b) to productive ones; vehicles of n.º 1 d) xv) and the installation
or extension of establishments are the stated exceptions. -/
def naoElegivel (t : Tipologia) : Exclusao → Bool
  | .telemoveisEscritorio => t == .inovacao || t.isProdutivo
  | .areasNaoAbrangidas => t == .inovacao || t.isProdutivo
  | .normasEuropeiasObrigatorias => t == .inovacao
  | .transporteExterno xv => t.isProdutivo && !xv
  | .encargosFuncionamento => t.isProdutivo
  | .ovosLarvasJuvenis => t.isProdutivo
  | .preFinanciamento => t.isProdutivo
  | .normasEuropeiasNaoInstalacao inst => t.isProdutivo && !inst

/-- Source: Portaria 50/2016 [anexo] art. 8 n.º 5 (vigor 2021-08-21). Other expenses may be eligible when
indispensable to the operation's objectives and approved by the manager. -/
def outraDespesaElegivel (imprescindivel aprovadaGestor : Bool) : Bool := imprescindivel && aprovadaGestor

/-! ## Art. 9 — support rates -/

/-- Facts about the executing beneficiary relevant to art. 9. -/
structure PerfilTaxa where
  organismoDireitoPublico : Bool
  organizacaoProdutores : Bool
  coletivoArt6n2b : Bool       -- collective beneficiary of art. 6 n.º 2 b)
  interesseColetivo : Bool
  inovador : Bool
  empresa : Bool
  pme : Bool
  deriving Repr

/-- Source: Portaria 50/2016 [anexo] art. 9 n.os 1 a 3 (vigor 1900-01-01). Public support rate (milli-percent):
30 % for non-SME undertakings; otherwise 100 % (public body, or collective-interest innovative operation by an
art. 6 n.º 2 b) collective beneficiary), 75 % (producer organisation), 60 % (art. 6 n.º 2 b) collective), 50 %. -/
def taxaApoio (p : PerfilTaxa) : Rate :=
  if p.empresa && !p.pme && !p.organismoDireitoPublico then 30000
  else if p.organismoDireitoPublico || (p.interesseColetivo && p.coletivoArt6n2b && p.inovador) then 100000
  else if p.organizacaoProdutores then 75000
  else if p.coletivoArt6n2b then 60000
  else 50000

/-- The rate is always one of the five stated values, hence between 30 % and 100 %. -/
theorem taxaApoio_valores (p : PerfilTaxa) :
    taxaApoio p = 30000 ∨ taxaApoio p = 50000 ∨ taxaApoio p = 60000 ∨ taxaApoio p = 75000 ∨
    taxaApoio p = 100000 := by
  unfold taxaApoio
  split <;> (try split) <;> (try split) <;> (try split) <;> simp

/-- Under the n.º 3 precedence reading, a non-SME producer organisation that is an undertaking gets 30 %, not 75 %. -/
theorem op_naoPME_30 :
    taxaApoio ⟨false, true, true, false, false, true, false⟩ = 30000 := by decide

/-- Source: Portaria 50/2016 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Support amount in units of 10⁻⁵ cent. -/
def apoio (p : PerfilTaxa) (despesaElegivel : Cents) : Int := scaled despesaElegivel (taxaApoio p)

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 50/2016 [anexo] art. 14 n.º 6 (vigor 1900-01-01). Operations with eligible investment of at
least 2 500 000 € are decided by the member of Government for the sea; otherwise by the manager. -/
def decisaoMinisterial (inv : Cents) : Bool := decide (250000000 ≤ inv)

/-- Source: Portaria 50/2016 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents, or
not answering within the set period, is a ground for rejection. -/
def fundamentoIndeferimento (pedidoFeito entregouNoPrazo : Bool) : Bool := pedidoFeito && !entregouNoPrazo

/-- Source: Portaria 50/2016 [anexo] art. 14 n.º 3 (vigor 1900-01-01). The intermediate body's opinion is due within
40 working days of the application deadline. -/
def parecerNoPrazo (cal : Date → Bool) (dataLimite emissao : Date) : Bool :=
  dentroDeDiasUteis (porData cal) dataLimite 40 emissao

/-- Source: Portaria 50/2016 [anexo] art. 14 n.º 8 (vigor 1900-01-01). Decision within 60 working days of the
application deadline, communicated to applicants within 5 working days of issuance. -/
def decisaoNoPrazo (cal : Date → Bool) (dataLimite decisao comunicacao : Date) : Bool :=
  dentroDeDiasUteis (porData cal) dataLimite 60 decisao && decide (decisao ≤ comunicacao) &&
    dentroDeDiasUteis (porData cal) decisao 5 comunicacao

/-- Source: Portaria 50/2016 [anexo] art. 14 n.º 9 (vigor 1900-01-01). Approval decisions reach IFAP within 5
working days of issuance. -/
def comunicacaoIFAPNoPrazo (cal : Date → Bool) (decisao comunicacao : Date) : Bool :=
  decide (decisao ≤ comunicacao) &&
    dentroDeDiasUteis (porData cal) decisao 5 comunicacao

/-! ## Art. 15 — acceptance -/

/-- Source: Portaria 50/2016 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance is
submitted within 30 working days (of notification), save a justified reason not attributable to the beneficiary and
accepted by the manager. -/
def aprovacaoCaduca (cal : Date → Bool) (notificacao submissao : Option Date) (motivoJustificadoAceite : Bool)
    (hoje : Date) : Bool :=
  !motivoJustificadoAceite &&
  match notificacao, submissao with
  | some n, some s => !dentroDeDiasUteis (porData cal) n 30 s
  | some n, none => !dentroDeDiasUteis (porData cal) n 30 hoje
  | none, _ => false

/-- With the national holidays, each period ends on a Friday. On Saturday the opinion, the decision
and its notices are late, and the approval has lapsed. -/
example :
    let util := fun t : Date => calendario.biz t.toDays
    [⟨2026, 3, 6⟩, ⟨2026, 3, 7⟩].map (parecerNoPrazo util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 4, 10⟩, ⟨2026, 4, 11⟩].map (fun d => decisaoNoPrazo util ⟨2026, 1, 15⟩ d d) =
      [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (decisaoNoPrazo util ⟨2026, 1, 9⟩ ⟨2026, 1, 9⟩) =
      [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (comunicacaoIFAPNoPrazo util ⟨2026, 1, 9⟩) =
      [true, false] ∧
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (aprovacaoCaduca util (some ⟨2026, 1, 9⟩) none false) =
      [false, true] := by
  decide +kernel

/-! ## Art. 17 — advance payments -/

/-- Source: Portaria 50/2016 [anexo] art. 17 n.os 1 a 3 (vigor 1900-01-01). Maximum advance: none before acceptance
or without a guarantee to IFAP; otherwise up to 50 % of the support, limited by Mar 2020 availability. -/
def adiantamentoMaximo (aceitacaoSubmetida garantia : Bool) (apoioTotal disponivel : Cents) : Cents :=
  if aceitacaoSubmetida && garantia then max 0 (min (apoioTotal * 50 / 100) disponivel) else 0

/-- Source: Portaria 50/2016 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Advances plus reimbursements may not exceed the
total public aid. -/
def pagamentosDentroDoLimite (adiantamentos reembolsos apoioTotal : Cents) : Bool :=
  decide (adiantamentos + reembolsos ≤ apoioTotal)

/-- The advance never exceeds half of the aid. -/
theorem adiantamento_le_metade (a g : Bool) (apoioTotal disp : Cents) (h : 0 ≤ apoioTotal) :
    adiantamentoMaximo a g apoioTotal disp ≤ apoioTotal * 50 / 100 := by
  unfold adiantamentoMaximo
  unfold Cents at *
  split <;> omega

/-! ## Art. 18 — obligations -/

/-- Source: Portaria 50/2016 [anexo] art. 18 n.º 1 a) e n.º 2 (vigor 1900-01-01). Execution must start within 90 days
and be concluded within three years of submitting the acceptance; both periods may be extended for a justified
reason not attributable to the beneficiary (`prorrogacaoAceite`, new dates as inputs). -/
def prazosExecucaoOK (aceitacao inicio conclusao : Date) (prorrogacaoAceite : Bool)
    (inicioProrrogado conclusaoProrrogada : Date) : Bool :=
  let limI := if prorrogacaoAceite then inicioProrrogado else aceitacao.addDays 90
  let limC := if prorrogacaoAceite then conclusaoProrrogada else addYears aceitacao 3
  decide (inicio ≤ limI) && decide (conclusao ≤ limC)

/-- Source: Portaria 50/2016 [anexo] art. 18 n.º 1 f) (vigor 1900-01-01). By the last payment claim the beneficiary
must prove a balanced financial situation (anexo III), unless the art. 13 exemption applies (`exigida`). -/
def situacaoFinanceiraOK (exigida comprovadaAteUltimoPedido : Bool) : Bool := !exigida || comprovadaAteUltimoPedido

/-- Source: Portaria 50/2016 [anexo] art. 18 n.º 1 b) a e), g) e h) (vigor 1900-01-01). The remaining obligations,
as inputs; h) applies only to innovation operations. -/
def obrigacoesOK (t : Tipologia) (garantias aplicacaoIntegral financiamentoAssegurado requisitosMantidos metas
    divulgacaoAmbiente : Bool) : Bool :=
  garantias && aplicacaoIntegral && financiamentoAssegurado && requisitosMantidos && metas
  && (t != .inovacao || divulgacaoAmbiente)

/-- Without extension, an execution started on day 91 is late. -/
theorem inicio_dia91_tardio :
    prazosExecucaoOK ⟨2017, 1, 2⟩ (Date.addDays ⟨2017, 1, 2⟩ 91) ⟨2018, 1, 1⟩ false ⟨2017, 1, 2⟩ ⟨2017, 1, 2⟩
      = false := by decide

end Law.Acts.Portaria_50_2016.P007
