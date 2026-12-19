import Law.Common

/-!
# DL 349/1998 (regimes de crédito à habitação própria), batch 007

## Articles formalized
4 (definitions: household, annual minimum wage ×14, income year, effort rate), 7 (progressive instalments, effect of
rate changes, fixed-rate renewal with 30-day opt-out, extraordinary amortization windows, 2-month information duty),
8 (access to and permanence in the subsidised regime, cumulative loans, 3 and 5 years), 11 (90 % loan-to-value cap,
effort-rate cap, cumulative loans, application documents), 12 (5-year ban on sale, repayment of subsidies + 10 %,
exceptions, "perda de emprego" > 6 months), 14 (youth regime: no holder over 30), 16 (youth regime: 100 % cap,
guarantor when the effort rate is exceeded), 17 (interim loans ≤ 20 % of price, ≤ 1 year), 23 (mortgage, substitution
only in the general regime, pledged securities ≥ 125 % of the balance), 29 (early-repayment fees, 1 % cap),
29.º-A (false declarations: general regime + repayment of subsidies + 25 %), 33 (transitional rule for DL 137/98,
90 days).

Art. 31 is triaged (`superseded`): its exemption ran only until 31-12-2000.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); 100 % = `100000`. Products such as "bonificações + 10 %"
  are kept exact in units of 10⁻⁵ cent (`scaled`); the statute does not round.
* 4 i): the effort rate is a ratio; "taxa de esforço ≤ t" is stated without division as
  `12 · prestação · 100000 ≤ t · rendimento anual` (`taxaEsforcoAte`). The cap `t` is fixed by portaria (parameter).
* 4 g) (corrected income) gives no formula ("relação ... a fixar"): not encoded.
* 7 n.º 3 b): the year's capital repayment is the balance divided by the remaining years; Int division truncates
  (the statute does not round). The unpaid share of the interest is added to the balance.
* 7 n.ºs 4-6: months are counted as an absolute month index; changes take effect "a partir do mês seguinte".
* 7 n.º 6: the 30 days are calendar days counted back from the end of the fixed-rate period; a declaration made
  exactly 30 days before is in time ("antecedência mínima").
* 7 n.º 8: "dois meses" counted back as calendar months; the day is clamped to the end of a shorter month.
* 8 n.º 2 b): the three years are completed years since the previous loan contract, and apply only to conservation
  works ("no caso de se destinarem a conservação").
* 12 n.º 1: the five years run from the loan concession; anniversaries are computed by adding 5 to the year (a
  29 February concession would yield an invalid date; not handled). 12 n.º 5: "mais de seis meses" is strict.
* 14: "nenhum dos titulares tenha mais de 30 anos" read on completed years: a holder aged 30 still qualifies.
* 16 b): the guarantor ("fiança") is read as lifting the effort-rate cap of 11 n.º 2 for youth loans; the text only
  says the borrowers "poderão ... oferecer fiança" when the cap is exceeded. The other reading (the guarantor is an
  extra security but the cap still binds) would make b) idle.
* 29 n.º 1 (operations already contracted): only the contractual fees, no cap; n.º 2 (new operations): ≤ 1 % of the
  capital repaid and expressly fixed in the contract.
* 33: the entry into force of DL 137/98 is not in this text; it is a parameter.

## Notes (not findings)
* 7 n.º 3 b): in the final year the capital repayment equals the whole balance, so any interest not paid that year is
  capitalised after the term (`progressivo_ultimo_ano_resto`). The parties choose how much interest is paid, so this
  is a drafting gap without consequence for the bonified regime, which uses constant instalments (11 n.º 5).
* 11 n.º 3 refers to "a portaria referida no n.º 2"; n.º 2 itself refers back to the portaria of n.º 1. Harmless.
* 8 n.º 3 b)/c) count five years from the "celebração do contrato", 12 n.º 1 from the "concessão de empréstimo";
  usually the same day.
* 29.º-A (+25 %) is always heavier than 12 n.º 2 (+10 %) for a positive subsidy (`falsasDeclaracoes_mais_gravoso`).

## Findings
None.

## Left out
Definitions with no decidable content (4 a), d), e), j), l)), the portaria-making powers (11 n.ºs 1, 5, 6; 12 n.º 8),
the free negotiation of interest (7 n.º 1, 11 n.º 4, 17 n.º 5).
-/

namespace Law.Acts.DL_349_1998.P007

open Law

/-! ## Art. 4 — definitions -/

/-- Relation of a person to the head(s) of the household. -/
inductive Relacao
  | conjuge
  | uniaoFacto          -- "condições análogas às dos cônjuges, nos termos do artigo 2020.º do Código Civil"
  | ascendente1
  | descendente1
  | afim1
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 4 b) (vigor 2001-04-14). Membership of the household: spouses or de-facto
partners always; first-degree ascendants, descendants or in-laws only if living in "comunhão de mesa e habitação".
The same test applies to the single/widowed/divorced/separated head of c). -/
def membroAgregado (r : Relacao) (comunhaoMesaHabitacao : Bool) : Bool :=
  match r with
  | .conjuge | .uniaoFacto => true
  | .ascendente1 | .descendente1 | .afim1 => comunhaoMesaHabitacao
  | .outro => false

/-- Source: DL 349/1998 [corpo] art. 4 f) (vigor 2001-04-14). Gross annual household income is that of the civil year
before the application. -/
def anoRendimento (anoPedido : Nat) : Nat := anoPedido - 1

/-- Source: DL 349/1998 [corpo] art. 4 h) (vigor 2001-04-14). Annual national minimum wage: the highest monthly
minimum wage of the income year, known at the date of the application, times 14. -/
def salarioMinimoAnual (rmmgMaisElevado : Cents) : Cents := rmmgMaisElevado * 14

/-- Source: DL 349/1998 [corpo] art. 4 i) (vigor 2001-04-14). Effort rate = first-year monthly instalment / (annual
gross income / 12); "effort rate ≤ teto" stated without division (`teto` in milli-percent). -/
def taxaEsforcoAte (prestacaoMensal rendimentoAnual : Cents) (teto : Rate) : Prop :=
  prestacaoMensal * 12 * 100000 ≤ teto * rendimentoAnual

instance (p r : Cents) (t : Rate) : Decidable (taxaEsforcoAte p r t) := by
  unfold taxaEsforcoAte; infer_instance

/-! ## Art. 7 — loan conditions (amortization) -/

/-- Source: DL 349/1998 [corpo] art. 7 n.º 3 b) (vigor 2001-04-14). Progressive instalments: capital repaid in the
year = balance / years remaining to the term. -/
def reembolsoCapitalAnual (saldo : Cents) (anosRestantes : Nat) : Cents := saldo / (anosRestantes : Int)

/-- Source: DL 349/1998 [corpo] art. 7 n.º 3 b) (vigor 2001-04-14). Balance after one year of progressive
instalments: capital repaid is deducted, the unpaid part of the interest due is added to the capital. -/
def saldoAposAno (saldo : Cents) (anosRestantes : Nat) (jurosDevidos jurosPagos : Cents) : Cents :=
  saldo - reembolsoCapitalAnual saldo anosRestantes + (jurosDevidos - jurosPagos)

/-- In the final year the whole balance is repaid, so what remains is exactly the capitalised interest. -/
theorem progressivo_ultimo_ano_resto (saldo jd jp : Cents) :
    saldoAposAno saldo 1 jd jp = jd - jp := by
  simp [saldoAposAno, reembolsoCapitalAnual]

/-- Source: DL 349/1998 [corpo] art. 7 n.º 4 (vigor 2001-04-14). On a variable-rate change, the balance
(progressive) or the instalment (constant) changes from the month after the change (month index). -/
def mesEfeitoAlteracaoTaxa (mesAlteracao : Nat) : Nat := mesAlteracao + 1

/-- Rate regime of a fixed-rate loan after the end of a fixed-rate period. -/
inductive RegimeTaxa | fixa | variavel
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 7 n.º 6 (vigor 2001-04-14). At the end of a fixed-rate period the loan renews
automatically at the variable rate, unless the borrower declared expressly, at least 30 days before (day numbers),
the will to keep the fixed rate. -/
def regimeAposPeriodoFixo (diaFimPeriodo : Nat) (declaracaoManterFixa : Option Nat) : RegimeTaxa :=
  match declaracaoManterFixa with
  | some dia => if dia + 30 ≤ diaFimPeriodo then .fixa else .variavel
  | none => .variavel

/-- Source: DL 349/1998 [corpo] art. 7 n.º 6 (vigor 2001-04-14). Apart from the yearly progressive steps, the
instalments of a fixed-rate loan may change only from the month after the one in which the fixed period ends. -/
def prestacaoPodeAlterar (mesFimPeriodo mes : Nat) : Bool := mesFimPeriodo + 1 ≤ mes

/-- Source: DL 349/1998 [corpo] art. 7 n.º 7 (vigor 2001-04-14). Extraordinary repayments on a fixed-rate loan only
on the day a fixed period ends with renewal at a fixed rate, or from that day on if the borrower moves to the
variable rate. -/
def amortizacaoExtraordinariaPermitida (dia diaFimPeriodo : Nat) (regime : RegimeTaxa) : Bool :=
  match regime with
  | .fixa => dia == diaFimPeriodo
  | .variavel => diaFimPeriodo ≤ dia

/-- Calendar date `k` months earlier, day clamped to the length of the target month. -/
def mesesAntes (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 349/1998 [corpo] art. 7 n.º 8 (vigor 2001-04-14). The lender must inform the borrower of the
variable-rate options at least two months before the end of the fixed-rate period (and copy the DGT or the regional
processing entity). -/
def informacaoTempestiva (dataInformacao fimPeriodo : Date) : Bool :=
  decide (dataInformacao ≤ mesesAntes fimPeriodo 2)

/-- Example: for a fixed period ending on 2025-03-31 the bank's last day (2025-01-31) leaves the borrower 29 days
before his own 30-day deadline (2025-03-01). -/
example : mesesAntes ⟨2025, 3, 31⟩ 2 = ⟨2025, 1, 31⟩ ∧
    Date.toDays ⟨2025, 3, 31⟩ - 30 - Date.toDays (mesesAntes ⟨2025, 3, 31⟩ 2) = 29 := by decide

/-! ## Art. 8 — access and permanence in the subsidised regime -/

/-- Purpose of the loan (8 n.º 1 a)). -/
inductive Finalidade
  /-- i) acquisition or construction of permanent own home, garage included. -/
  | aquisicaoConstrucao (garagemFraccaoAutonoma : Bool)
  /-- ii) ordinary and extraordinary conservation works. -/
  | conservacao
  /-- iii) improvement works. -/
  | beneficiacao (edificioConcluidoAteRGEU impostasPorLei : Bool)
  /-- iv) works on common parts (art. 9). -/
  | partesComuns
  /-- Any other purpose (secondary home, letting, …). -/
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 8 n.º 1 a) (vigor 2001-04-14). Eligible purposes; the garage must not be an
autonomous unit; improvement works only in buildings finished before the RGEU and imposed by law. -/
def finalidadeElegivel : Finalidade → Bool
  | .aquisicaoConstrucao garagemFraccao => !garagemFraccao
  | .conservacao => true
  | .beneficiacao preRGEU impostas => preRGEU && impostas
  | .partesComuns => true
  | .outra => false

/-- The second loan of a cumulative pair (8 n.º 2). -/
inductive Cumulativo
  /-- a) acquisition together with works (art. 22 n.º 3). -/
  | aquisicaoComObras
  /-- b) later works loan: evaluated and completion proven by the lender; for conservation works, at least 3 years
  since the previous loan contract. -/
  | obrasPosteriores (avaliadas conclusaoComprovada conservacao : Bool) (anosDesdeContratoAnterior : Nat)
  /-- c) construction loan and loan for its completion. -/
  | conclusaoConstrucao
  /-- d) home loan and loan for works on common parts. -/
  | partesComuns
  /-- Any other combination. -/
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 8 n.º 2 (vigor 2001-04-14). Cumulative loans admitted in the subsidised
regime. -/
def cumulativoAdmitido : Cumulativo → Bool
  | .aquisicaoComObras => true
  | .obrasPosteriores av comp cons anos => av && comp && (!cons || decide (3 ≤ anos))
  | .conclusaoConstrucao => true
  | .partesComuns => true
  | .outro => false

/-- Source: DL 349/1998 [corpo] art. 8 n.º 1 (vigor 2001-04-14). Cumulative access conditions: eligible purpose,
seller not an ascendant/descendant of the applicant, and no other housing loan unless an admitted cumulative loan. -/
def acessoBonificado (f : Finalidade) (vendedorAscendenteDescendente : Bool)
    (outroEmprestimo : Option Cumulativo) : Bool :=
  finalidadeElegivel f && !vendedorAscendenteDescendente &&
    (match outroEmprestimo with
     | none => true
     | some c => cumulativoAdmitido c)

/-- Events during the life of a subsidised loan (8 n.º 3), with completed years since the loan contract. -/
structure Permanencia where
  outroEmprestimoHabitacao : Bool       -- a) any other housing loan in any regime
  garantiaOutraFinalidade : Option Nat  -- b) property given as security for another purpose, years since contract
  procuracaoAlienarOnerar : Option Nat  -- c) power of attorney to sell or encumber, years since contract
  deriving Repr

/-- Source: DL 349/1998 [corpo] art. 8 n.º 3 (vigor 2001-04-14). Permanence is lost by another housing loan, or by
giving the home as security for another purpose, or issuing a power of attorney to sell/encumber it, within five
years of the acquisition/construction contract. -/
def violaPermanencia (p : Permanencia) : Bool :=
  p.outroEmprestimoHabitacao ||
    (match p.garantiaOutraFinalidade with | some a => decide (a < 5) | none => false) ||
    (match p.procuracaoAlienarOnerar with | some a => decide (a < 5) | none => false)

/-- Credit regime. -/
inductive Regime | bonificado | geral
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 8 n.º 4 (vigor 2001-04-14). Failure of the conditions of n.ºs 1-3 moves the
borrower immediately to the general regime (false-declaration rules aside). -/
def regimeArt8 (acesso : Bool) (p : Permanencia) : Regime :=
  if acesso && !violaPermanencia p then .bonificado else .geral

/-! ## Art. 11 / 16 — amount, effort rate, application -/

/-- Source: DL 349/1998 [corpo] art. 11 n.º 2 (vigor 2001-04-14). Loan amount ≤ `pct` % (90 % in the general
subsidised regime) of the lower of the lender's valuation and the transaction value. -/
def dentroLimiteFinanciamento (pct : Int) (montante avaliacao transacao : Cents) : Prop :=
  montante * 100 ≤ pct * min avaliacao transacao

/-- Source: DL 349/1998 [corpo] art. 11 n.º 2 (vigor 2001-04-14). Subsidised loan: 90 % cap and first instalment
within the effort-rate cap of the portaria. -/
def montanteAdmissivel (montante avaliacao transacao prestacao rendimento : Cents) (teto : Rate) : Prop :=
  dentroLimiteFinanciamento 90 montante avaliacao transacao ∧ taxaEsforcoAte prestacao rendimento teto

/-- Source: DL 349/1998 [corpo] art. 16 a) (vigor 1900-01-01). Youth subsidised loan: the cap of 11 n.º 2 is raised
to 100 %; under b) an effort rate above the cap may be covered by a guarantor (ascendants or, exceptionally, other
suitable persons), which under d) does not affect the subsidy. -/
def montanteAdmissivelJovem (montante avaliacao transacao prestacao rendimento : Cents) (teto : Rate)
    (fianca : Bool) : Prop :=
  dentroLimiteFinanciamento 100 montante avaliacao transacao ∧
    (taxaEsforcoAte prestacao rendimento teto ∨ fianca = true)

/-- Every amount admissible in the general subsidised regime is admissible in the youth regime. -/
theorem jovem_alarga (m a t p r : Cents) (teto : Rate) (f : Bool) (ha : 0 ≤ min a t) :
    montanteAdmissivel m a t p r teto → montanteAdmissivelJovem m a t p r teto f := by
  intro ⟨h1, h2⟩
  refine ⟨?_, Or.inl h2⟩
  unfold dentroLimiteFinanciamento at *
  unfold Cents at *
  generalize min a t = k at *
  omega

/-- The transaction value binds whenever it is below the valuation. -/
theorem limite_pela_transacao (m a t : Cents) (h : t ≤ a) :
    dentroLimiteFinanciamento 90 m a t ↔ m * 100 ≤ 90 * t := by
  unfold dentroLimiteFinanciamento
  rw [Int.min_eq_right h]

/-- Source: DL 349/1998 [corpo] art. 11 n.º 3 (vigor 2001-04-14). A cumulative loan: its instalment plus the
instalment of the existing loan must stay within the effort-rate cap. -/
def cumulativoDentroTaxaEsforco (prestacaoNova prestacaoExistente rendimento : Cents) (teto : Rate) : Prop :=
  taxaEsforcoAte (prestacaoNova + prestacaoExistente) rendimento teto

/-- Source: DL 349/1998 [corpo] art. 11 n.º 7 (vigor 2001-04-14). Cumulative formal conditions: application with
household declaration and last IRS assessment (or official substitute), and sworn declaration of no other loan plus
authorisation to access information. -/
def requisitosFormais (requerimentoInstruido declaracaoCompromissoHonra : Bool) : Bool :=
  requerimentoInstruido && declaracaoCompromissoHonra

/-! ## Art. 12 — sale of the home -/

/-- Same day, `k` years later. -/
def anosDepois (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Source: DL 349/1998 [corpo] art. 12 n.º 4 (vigor 2001-04-14). Justified reasons for an early sale: a) job
mobility or change of household size, with the proceeds applied to a new permanent home up to its price;
b) job loss or death of a holder. -/
structure MotivoAlienacao where
  mobilidadeOuDimensao : Bool
  produtoAfectoNovaHPP : Bool
  perdaEmprego : Bool
  morteTitular : Bool
  deriving Repr

/-- Source: DL 349/1998 [corpo] art. 12 n.º 5 (vigor 2001-04-14). "Perda de emprego": available for work and
unemployed and registered at the job centre for more than six months. -/
def perdaEmprego (disponivel inscrito : Bool) (mesesDesemprego : Nat) : Bool :=
  disponivel && inscrito && decide (6 < mesesDesemprego)

/-- Source: DL 349/1998 [corpo] art. 12 n.º 4 (vigor 2001-04-14). Whether the sale is excused. -/
def motivoJustificado (m : MotivoAlienacao) : Bool :=
  (m.mobilidadeOuDimensao && m.produtoAfectoNovaHPP) || m.perdaEmprego || m.morteTitular

/-- Source: DL 349/1998 [corpo] art. 12 n.º 1 (vigor 2001-04-14). Sale within five years of the loan concession is
barred (also after early total repayment, n.º 6), unless excused under n.º 4. -/
def alienacaoVedada (concessao alienacao : Date) (m : MotivoAlienacao) : Bool :=
  decide (alienacao < anosDepois concessao 5) && !motivoJustificado m

/-- Source: DL 349/1998 [corpo] art. 12 n.º 2 (vigor 2001-04-14). On a barred early sale the borrowers repay the
subsidies received plus 10 % (exact, units of 10⁻⁵ cent); n.º 3: the lender passes it to the State. -/
def reembolsoAlienacao (concessao alienacao : Date) (m : MotivoAlienacao) (bonificacoes : Cents) : Int :=
  if alienacaoVedada concessao alienacao m then scaled bonificacoes 110000 else 0

/-- Who receives the proof and the repayment. -/
inductive Entidade | instituicaoCredito | DGT
  deriving DecidableEq, Repr

/-- Source: DL 349/1998 [corpo] art. 12 n.º 7 (vigor 2001-04-14). After early total repayment the proof of n.º 4 and
the repayment go to the Direcção-Geral do Tesouro instead of the lender. -/
def entidadeReembolso (amortizacaoTotalAntecipada : Bool) : Entidade :=
  if amortizacaoTotalAntecipada then .DGT else .instituicaoCredito

/-! ## Art. 29.º-A — false declarations -/

/-- Source: DL 349/1998 [corpo] art. 29-A (vigor 1900-01-01). False declarations: immediate move to the general
regime and repayment to the State of all subsidies received plus 25 % (exact, units of 10⁻⁵ cent). -/
def falsasDeclaracoes (bonificacoes : Cents) : Regime × Int :=
  (.geral, scaled bonificacoes 125000)

/-- The false-declaration sanction always exceeds the early-sale repayment for a positive subsidy amount. -/
theorem falsasDeclaracoes_mais_gravoso (c a : Date) (m : MotivoAlienacao) (b : Cents) (hb : 0 < b) :
    reembolsoAlienacao c a m b < (falsasDeclaracoes b).2 := by
  unfold reembolsoAlienacao falsasDeclaracoes scaled
  unfold Cents at *
  split <;> omega

/-! ## Art. 14 / 17 — youth regime -/

/-- Source: DL 349/1998 [corpo] art. 14 (vigor 2001-04-14). Youth subsidised regime: households meeting arts. 8
and 9 where no holder is over 30 (completed years) at loan approval. -/
def acessoJovem (condicoesArt8e9 : Bool) (idadesTitulares : List Nat) : Bool :=
  condicoesArt8e9 && idadesTitulares.all (· ≤ 30)

/-- Source: DL 349/1998 [corpo] art. 17 n.ºs 1-2 (vigor 2001-04-14). Interim loan for the deposit: ≤ 20 % of the
price, term ≤ one year (12 months), backed by an authentic copy of the promissory contract (art. 410 CC). -/
def intercalarAdmissivel (montante preco : Cents) (prazoMeses : Nat) (contratoPromessa : Bool) : Prop :=
  montante * 100 ≤ 20 * preco ∧ prazoMeses ≤ 12 ∧ contratoPromessa = true

/-- Source: DL 349/1998 [corpo] art. 17 n.ºs 4, 6 (vigor 2001-04-14). The interim loan is repaid when the final loan
contract is signed; the borrower bears its interest up to that date: days of interest borne. -/
def diasJurosIntercalar (diaConcessao diaContratoDefinitivo : Nat) : Nat := diaContratoDefinitivo - diaConcessao

/-! ## Art. 23 — guarantees -/

/-- Source: DL 349/1998 [corpo] art. 23 n.º 3 (vigor 2009-12-10). Substituting the mortgage by another mortgage,
pledge of listed securities or (exceptionally) another guarantee is possible only in the general regime. -/
def substituicaoGarantiaPermitida (r : Regime) : Bool := r == .geral

/-- Source: DL 349/1998 [corpo] art. 23 n.º 4 (vigor 2009-12-10). Pledged securities must be worth at least 125 % of
the balance at every moment; otherwise the pledge must be reinforced (mortgage or new securities). -/
def penhorSuficiente (valorTitulos saldo : Cents) : Prop := 100 * valorTitulos ≥ 125 * saldo

/-- Source: DL 349/1998 [corpo] art. 23 n.º 4 b) (vigor 2009-12-10). Minimum extra value to restore 125 %, expressed
in hundredths of a cent (exact). -/
def reforcoNecessario (valorTitulos saldo : Cents) : Int := max 0 (125 * saldo - 100 * valorTitulos)

theorem reforco_zero_sse_suficiente (v s : Cents) :
    reforcoNecessario v s = 0 ↔ penhorSuficiente v s := by
  unfold reforcoNecessario penhorSuficiente
  unfold Cents at *
  constructor <;> intro h <;> omega

/-! ## Art. 29 — early repayment fees -/

/-- Source: DL 349/1998 [corpo] art. 29 (vigor 1900-01-01). n.º 1: operations already contracted bear only the fees
provided in the contract; n.º 2: new subsidised loans bear at most 1 % of the capital repaid, and only if expressly
fixed in the contract. -/
def comissaoAdmissivel (operacaoNova previstaContrato : Bool) (comissao capitalAmortizado : Cents) : Prop :=
  previstaContrato = true ∧ (operacaoNova = true → comissao * 100 ≤ capitalAmortizado)

/-! ## Art. 33 — transitional rule for DL 137/98 -/

/-- Source: DL 349/1998 [corpo] art. 33 (vigor 1900-01-01). The listed rules of DL 328-B/86 as amended by
DL 137/98 do not apply to new operations whose loan was authorised by the lender up to the entry into force of
DL 137/98 (parameter), provided the contract is signed within 90 days of that date. -/
def regimeAnteriorAplicavel (vigorDL137 autorizacao contrato : Date) : Bool :=
  decide (autorizacao ≤ vigorDL137) && decide (contrato ≤ vigorDL137.addDays 90)

end Law.Acts.DL_349_1998.P007
