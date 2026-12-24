import Law.Common

/-!
# Lei 66-B/2012 (Orçamento do Estado para 2013), batch 005: transitional rules, authorisation laws, exemptions

## Articles formalized
* art. 221 (caixa postal eletrónica): duty and deadline (end of January 2013).
* art. 225 (RGIT art. 29): the amendment does not apply to reduction procedures started up to 2012-12-31.
* art. 232 (RFAI 2009): stays in force until 2013-12-31.
* art. 239 (imposto sobre transações financeiras): maximum rates the authorised decree may fix.
* art. 241 (IVA de caixa): turnover ceiling, excluded operations, minimum stay, year-end settlement of unpaid invoices.
* art. 244 (EBF / CFI): numerical limits of the authorisation (RFAI, new-company deduction, contractual benefits).
* art. 247 (Schuldscheindarlehen): exemption and the verification deadline.
* art. 251 (IPSS and Santa Casa): the 2013 VAT refund (50 %, or the full amount in the n.º 2 exception).
* art. 261 (crédito à habitação bonificado): who loses the benefit in 2013, the 50 % anticipation, the deadline for the portaria.
* art. 262 (norma interpretativa): the 5 % IRS share is deducted from the revenue collected in the region.

## Modelling choices and readings
* Dates are `Law.Date`; "até ao fim do mês de janeiro de 2013" is 2013-01-31 inclusive; "até 31 de dezembro" is inclusive.
* Rates are milli-percent (`Law.Rate`): 0,3 % = 300 for the authorisation cap of art. 239, 50 % = 50000. In 251 and 262 the
  amounts are in units of 10^-5 cent (`Law.scaled`), because the statute gives no rounding.
* Authorisation laws (239, 241, 244) bind the Government's later decree. They are encoded as conformity tests on the
  parameters of the decree, not as a tax rule. Only the numerical limits and the decidable conditions are encoded; the
  "sentido e extensão" items that only list subjects (antiabuso, sanctions, control mechanisms) are left out.
* Art. 239 n.º 2 f): an operation can be both high-frequency and on derivatives, in which case two caps (0,1 % and 0,3 %)
  seem to apply. Reading A (default) applies the stricter one; reading B applies the cap of any one applicable category.
  `rateReadingsDiffer` shows the rates on which they differ.
* Art. 244 n.º 2 d): «com um limite até (euro) 10 000» does not say whether the limit is on the
  capital contribution taken into account or on the deduction. Both readings are defined;
  `limit_readings_differ` gives a case where they differ.
* Art. 244 n.º 2 a) ii): "percentagem de dedução situada entre os 25 % e os 50 %" is read as inclusive.
* Art. 244 n.º 2 b): «investimentos de montante igual ou superior a (euro) 3 000 000» is read as
  fixing the minimum amount at exactly 3 000 000 euros (the decree may not set another threshold).
* Art. 247: "nos 60 dias posteriores" to the payment date is read as up to and including the 60th day after it.
* Art. 251 n.º 1: the repristination covers only alíneas a) and b) of art. 2 n.º 1 of DL 20/90, input `alineaAouB`. Outside
  2013 the article gives no refund rule, so the function returns `none`.
* Art. 261 n.º 3: "decréscimo anual ... é antecipado em 50 %" is read as: the decrease scheduled for the class is brought
  forward by 50 % of its amount (the terms are fixed by portaria, n.º 4). The income class of the household (1 to 4 for
  classes i to iv of table I of Portaria 1177/2000) and the financial assets are inputs. The text speaks of "durante o ano
  de 2013" only in n.º 1; n.ºs 2 and 3 are read as under the same year.
* Art. 261 n.º 5 (data cross-checking) and art. 262's reference to Lei 2/2007 art. 19 n.º 1 c) are not decided here.

## Findings
None.

## Left out
Nothing wholly; see the omissions under the modelling choices.
-/

namespace Law.Acts.Lei_66_B_2012.P005

open Law

/-! ### Art. 221 -/

/-- Last day for the electronic mailbox: end of January 2013. -/
def caixaPostalDeadline : Date := ⟨2013, 1, 31⟩

/-- Source: Lei 66-B/2012 [corpo] art. 221 (vigor 1900-01-01). A taxpayer who on 2012-12-31 met the conditions of LGT
n.º 9 of its art. 19 must have completed the mailbox set-up and communicated it to the tax authority by 2013-01-31. -/
def caixaPostalCompliant (preenchiaEm2012 : Bool) (criacaoConcluida comunicacao : Option Date) : Bool :=
  !preenchiaEm2012 ||
    (match criacaoConcluida, comunicacao with
     | some c, some m => decide (c ≤ caixaPostalDeadline) && decide (m ≤ caixaPostalDeadline)
     | _, _ => false)

/-- A taxpayer not in the situation of the article is never in breach of it. -/
theorem caixaPostal_not_bound (c m : Option Date) : caixaPostalCompliant false c m = true := by
  simp [caixaPostalCompliant]

/-- A bound taxpayer who never communicates is in breach. -/
theorem caixaPostal_needs_communication (c : Option Date) :
    caixaPostalCompliant true c none = false := by
  cases c <;> simp [caixaPostalCompliant]

/-! ### Art. 225 -/

/-- Source: Lei 66-B/2012 [corpo] art. 225 (vigor 1900-01-01). The amendment of the RGIT art. 29 applies to a
reduction procedure only if it was started after 2012-12-31. -/
def newRgitArt29Applies (inicio : Date) : Bool := decide (⟨2012, 12, 31⟩ < inicio)

theorem rgit29_old_regime_on_last_day : newRgitArt29Applies ⟨2012, 12, 31⟩ = false := by decide
theorem rgit29_new_regime_first_day : newRgitArt29Applies ⟨2013, 1, 1⟩ = true := by decide

/-! ### Art. 232 -/

/-- Source: Lei 66-B/2012 [corpo] art. 232 (vigor 1900-01-01). RFAI 2009 stays in force until 2013-12-31 inclusive. -/
def rfai2009InForce (d : Date) : Bool := decide (d ≤ ⟨2013, 12, 31⟩)

/-! ### Art. 239 -/

inductive TransactionKind where
  /-- n.º 2 f) i): the generality of the taxed operations. -/
  | general
  /-- n.º 2 f) ii): high-frequency operations. -/
  | highFrequency
  /-- n.º 2 f) iii): transactions on derivative instruments. -/
  | derivative
  deriving DecidableEq, Repr

/-- Cap of each category in milli-percent: 0,3 %, 0,1 %, 0,3 %. -/
def ittCap : TransactionKind → Rate
  | .general => 300
  | .highFrequency => 100
  | .derivative => 300

/-- Source: Lei 66-B/2012 [corpo] art. 239 n.º 2 f) (vigor 1900-01-01). A rate fixed by the authorised decree for an
operation is lawful if it does not exceed the cap of each category the operation belongs to (reading A: the stricter
one prevails). -/
def ittRateConforms (kinds : List TransactionKind) (rate : Rate) : Bool :=
  decide (0 ≤ rate) && kinds.all (fun k => decide (rate ≤ ittCap k))

/-- Reading B: it is enough that the rate respects the cap of one of the categories the operation belongs to. -/
def ittRateConformsLax (kinds : List TransactionKind) (rate : Rate) : Bool :=
  decide (0 ≤ rate) && kinds.any (fun k => decide (rate ≤ ittCap k))

/-- A high-frequency derivative operation (both categories) with a rate of 0,2 % conforms under reading B only. -/
theorem rateReadingsDiffer :
    ittRateConforms [.highFrequency, .derivative] 200 = false ∧
    ittRateConformsLax [.highFrequency, .derivative] 200 = true := by decide

/-- Whatever the operation, no rate above 0,3 % ever conforms. -/
theorem itt_never_above_point_three (kinds : List TransactionKind) (r : Int) (h : 300 < r) :
    ittRateConformsLax kinds r = false := by
  unfold ittRateConformsLax
  have h2 : kinds.any (fun k => decide (r ≤ ittCap k)) = false := by
    rw [List.any_eq_false]
    intro k _
    cases k <;> simp [ittCap] <;> omega
  simp [h2]

/-! ### Art. 241 -/

/-- Annual turnover ceiling, 500 000 euros in cents. -/
def ivaCaixaCeiling : Cents := 50000000

/-- Source: Lei 66-B/2012 [corpo] art. 241 n.º 1, n.º 2 a) (vigor 1900-01-01). The optional cash-accounting VAT regime is
for taxpayers of art. 2 n.º 1 a) of the CIVA, not exempt, with annual turnover up to 500 000 euros inclusive. -/
def ivaCaixaEligible (sujeitoPassivoAlineaA isento : Bool) (volumeNegocios : Cents) : Bool :=
  sujeitoPassivoAlineaA && !isento && decide (volumeNegocios ≤ ivaCaixaCeiling)

/-- Kinds of operation excluded by n.º 2 b) i) to iv). -/
inductive IvaCaixaExclusion where
  | importacaoExportacao
  | intracomunitariaBens
  | intracomunitariaServicos
  | destinatarioDevedor
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 241 n.º 2 b) (vigor 1900-01-01). The regime covers all operations of those
taxpayers in national territory except the four listed kinds; `exclusoes` lists the kinds the operation falls under. -/
def ivaCaixaCovers (exclusoes : List IvaCaixaExclusion) : Bool := exclusoes.isEmpty

/-- Source: Lei 66-B/2012 [corpo] art. 241 n.º 2 c) (vigor 1900-01-01). Minimum stay in the regime of two years. -/
def ivaCaixaMayLeave (anosNoRegime : Nat) : Bool := decide (2 ≤ anosNoRegime)

/-- Source: Lei 66-B/2012 [corpo] art. 241 n.º 2 d) (vigor 1900-01-01). In the last period of each calendar year, the tax
on invoices still unpaid becomes due; each invoice is its VAT and whether it has been paid. -/
def ivaDueAtYearEnd (faturas : List (Cents × Bool)) : Cents :=
  (faturas.filter (fun f => !f.2)).foldl (fun acc f => acc + f.1) 0

theorem ivaDueAtYearEnd_paid_nothing (l : List Cents) :
    ivaDueAtYearEnd (l.map (fun c => (c, true))) = 0 := by
  unfold ivaDueAtYearEnd
  have : (l.map (fun c => (c, true))).filter (fun f => !f.2) = [] := by
    induction l with
    | nil => rfl
    | cons a t ih => simp_all
  rw [this]; rfl

/-- The ceiling is a cliff: one cent over, the taxpayer is out. -/
theorem ivaCaixa_cliff :
    ivaCaixaEligible true false 50000000 = true ∧ ivaCaixaEligible true false 50000001 = false := by decide

/-! ### Art. 244 -/

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 a) i), ii) (vigor 1900-01-01). The RFAI moved to the CFI must run to
2017-12-31, with an annual deduction rate between 25 % and 50 % (inclusive). -/
def rfaiConforms (fim : Date) (taxaDeducao : Rate) : Bool :=
  decide (fim = ⟨2017, 12, 31⟩) && decide (25000 ≤ taxaDeducao) && decide (taxaDeducao ≤ 50000)

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 a) v) (vigor 1900-01-01). The extra reinvestment deduction is a
percentage of up to 10 % of the retained profits reinvested and of capital contributions made up to 2017-12-31. -/
def reinvestmentDeductionConforms (taxa : Rate) (dataEntrada : Date) : Bool :=
  decide (0 ≤ taxa) && decide (taxa ≤ 10000) && decide (dataEntrada ≤ ⟨2017, 12, 31⟩)

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 b) (vigor 1900-01-01). Contractual tax benefits are extended to
investments of 3 000 000 euros or more: the threshold fixed by the decree. -/
def contractualBenefitThresholdConforms (limiar : Cents) : Bool := decide (limiar = 300000000)

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 b) (vigor 1900-01-01). An investment benefits if it reaches the threshold. -/
def contractualBenefitApplies (montante : Cents) : Bool := decide (300000000 ≤ montante)

/-- Cap of 10 000 euros in cents. -/
def newCompanyLimit : Cents := 1000000

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 d) (vigor 1900-01-01). Largest deduction the decree may give a new
company (reading A: the 10 000 euro limit applies to the capital contributions taken into account): 20 % of the
contributions of the first three years, up to the limit, and never above the IRS/IRC collection. Units: 10^-5 cent. -/
def newCompanyMaxDeductionA (exercicio : Nat) (entradas coleta : Cents) : Int :=
  if 1 ≤ exercicio ∧ exercicio ≤ 3 then
    min (scaled (min entradas newCompanyLimit) 20000) (coleta * 100000)
  else 0

/-- Reading B: the 10 000 euro limit applies to the deduction itself. -/
def newCompanyMaxDeductionB (exercicio : Nat) (entradas coleta : Cents) : Int :=
  if 1 ≤ exercicio ∧ exercicio ≤ 3 then
    min (min (scaled entradas 20000) (newCompanyLimit * 100000)) (coleta * 100000)
  else 0

/-- With 100 000 euros contributed and ample collection, A allows 2 000 euros and B allows 10 000 euros. -/
theorem limit_readings_differ :
    newCompanyMaxDeductionA 1 10000000 100000000 = 20000000000 ∧
    newCompanyMaxDeductionB 1 10000000 100000000 = 1000000 * 100000 := by decide

/-- Reading A is never more generous than reading B. -/
theorem newCompanyA_le_B (e : Nat) (x c : Cents) :
    newCompanyMaxDeductionA e x c ≤ newCompanyMaxDeductionB e x c := by
  unfold newCompanyMaxDeductionA newCompanyMaxDeductionB scaled newCompanyLimit
  split <;> omega

/-- Source: Lei 66-B/2012 [corpo] art. 244 n.º 2 d) (vigor 1900-01-01). Contributions only count in the first three years
of activity: no deduction after that. -/
theorem newCompany_none_after_three (x c : Cents) : newCompanyMaxDeductionA 4 x c = 0 := by
  simp [newCompanyMaxDeductionA]

/-! ### Art. 247 -/

/-- Last day by which the IGCP must verify non-residence: the payment date, or 60 days later when the beneficial owner
is not then known. -/
def schuldscheinVerificationDeadline (pagamento : Date) (beneficiarioConhecido : Bool) : Date :=
  if beneficiarioConhecido then pagamento else pagamento.addDays 60

/-- Source: Lei 66-B/2012 [corpo] art. 247 n.º 1, n.º 2 (vigor 1900-01-01). Interest on Schuldschein loans of the IGCP is
exempt from IRS or IRC if the creditor is a non-resident without a permanent establishment to which the loan is imputed,
and the IGCP verified this by the deadline. -/
def schuldscheinExempt (credorNaoResidente semEstabelecimentoEstavel : Bool) (pagamento : Date)
    (beneficiarioConhecido : Bool) (verificacao : Option Date) : Bool :=
  credorNaoResidente && semEstabelecimentoEstavel &&
    (match verificacao with
     | some v => decide (v ≤ schuldscheinVerificationDeadline pagamento beneficiarioConhecido)
     | none => false)

theorem schuldschein_needs_verification (a b : Bool) (p : Date) (k : Bool) :
    schuldscheinExempt a b p k none = false := by
  simp [schuldscheinExempt]

/-- Unknown beneficial owner: the deadline is exactly 60 days after payment (example of 2013-03-15). -/
theorem schuldschein_deadline_example :
    schuldscheinVerificationDeadline ⟨2013, 3, 15⟩ false = ⟨2013, 5, 14⟩ := by decide

/-! ### Art. 251 -/

/-- Source: Lei 66-B/2012 [corpo] art. 251 n.º 1, n.º 2 (vigor 1900-01-01). In 2013 the refund of the VAT paid by the
entities of DL 20/90 art. 2 n.º 1 a), b) is 50 % of the VAT borne, or the full VAT where the operation is covered by art.
130 n.º 2 of Lei 55-A/2010. Result in units of 10^-5 cent; `none` outside 2013 or outside those alíneas, where this
article gives no rule. -/
def ipssIvaRefund (ano : Nat) (alineaAouB excecaoArt130n2 : Bool) (ivaSuportado : Cents) : Option Int :=
  if ano = 2013 ∧ alineaAouB then
    some (if excecaoArt130n2 then scaled ivaSuportado 100000 else scaled ivaSuportado 50000)
  else none

theorem ipssRefund_exception_doubles (iva : Cents) :
    ipssIvaRefund 2013 true true iva = some (2 * (iva * 50000)) := by
  simp [ipssIvaRefund, scaled]; omega

theorem ipssRefund_other_years (a : Nat) (h : a ≠ 2013) (x y : Bool) (i : Cents) : ipssIvaRefund a x y i = none := by
  simp [ipssIvaRefund, h]

/-! ### Art. 261 -/

/-- Financial assets threshold: 100 000 euros in cents. -/
def habitacaoPatrimonioLimit : Cents := 10000000

/-- Source: Lei 66-B/2012 [corpo] art. 261 n.º 1, n.º 2 (vigor 1900-01-01). During 2013 the subsidised-housing-credit
benefits cease for holders of financial assets above 100 000 euros and for households in income classes iii and iv
(`classe` 3 or 4) of table I of Portaria 1177/2000. -/
def habitacaoBenefitCeases (ano : Nat) (patrimonioFinanceiro : Cents) (classe : Nat) : Bool :=
  decide (ano = 2013) && (decide (habitacaoPatrimonioLimit < patrimonioFinanceiro) || decide (classe = 3) || decide (classe = 4))

/-- Source: Lei 66-B/2012 [corpo] art. 261 n.º 3 (vigor 1900-01-01). For classes i and ii the scheduled annual decrease of
the subsidy is anticipated by 50 %: the extra decrease brought forward, in units of 10^-5 cent. -/
def habitacaoAnticipatedDecrease (classe : Nat) (decrescimoAnual : Cents) : Int :=
  if classe = 1 ∨ classe = 2 then scaled decrescimoAnual 50000 else 0

/-- Source: Lei 66-B/2012 [corpo] art. 261 n.º 4 (vigor 1900-01-01). The portaria fixing the terms of the decrease is to be
approved by 2013-01-15. -/
def habitacaoPortariaOnTime (aprovacao : Date) : Bool := decide (aprovacao ≤ ⟨2013, 1, 15⟩)

/-- The patrimony threshold is a cliff: exactly 100 000 euros keeps the benefit (if the class is i or ii). -/
theorem habitacao_threshold_cliff :
    habitacaoBenefitCeases 2013 10000000 1 = false ∧ habitacaoBenefitCeases 2013 10000001 1 = true := by decide

/-- Classes i and ii both lose benefit only through the patrimony test; iii and iv always lose it. -/
theorem habitacao_classes_iii_iv_always (p : Cents) (c : Nat) (h : c = 3 ∨ c = 4) :
    habitacaoBenefitCeases 2013 p c = true := by
  rcases h with rfl | rfl <;> simp [habitacaoBenefitCeases]

/-- No cessation outside 2013 under this article. -/
theorem habitacao_only_2013 (a : Nat) (h : a ≠ 2013) (p : Cents) (c : Nat) :
    habitacaoBenefitCeases a p c = false := by
  simp [habitacaoBenefitCeases, h]

/-! ### Art. 262 -/

/-- Source: Lei 66-B/2012 [corpo] art. 262 (vigor 1900-01-01). The 5 % variable IRS share of local authorities of the
autonomous regions is deducted from the IRS collected in the region (the State pays it directly to the authorities):
the share, in units of 10^-5 cent. -/
def localShareOfRegionalIrs (cobradaNaRegiao : Cents) : Int := scaled cobradaNaRegiao 5000

/-- Source: Lei 66-B/2012 [corpo] art. 262 (vigor 1900-01-01). Regional revenue left after the deduction of the share,
in units of 10^-5 cent. -/
def regionalIrsAfterShare (cobradaNaRegiao : Cents) : Int :=
  cobradaNaRegiao * 100000 - localShareOfRegionalIrs cobradaNaRegiao

theorem regionalShare_partition (c : Cents) :
    localShareOfRegionalIrs c + regionalIrsAfterShare c = c * 100000 := by
  unfold regionalIrsAfterShare; omega

end Law.Acts.Lei_66_B_2012.P005
