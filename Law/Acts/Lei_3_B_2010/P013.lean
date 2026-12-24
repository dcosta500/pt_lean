import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 3-B/2010 (Orçamento do Estado para 2010), batch 013: arts. 2 to 72

## Articles formalized
art. 2 (cativações: rates per paragraph, exceptions of n.os 7 to 9, descativação), 4 (shares of the proceeds of sale and
encumbrance of State property, remainder to the State), 5 (Programa de Gestão do Património Imobiliário: deadlines and
disciplinary consequence), 8 (suspension of reorganisations and creation of services until 2010-12-31), 10 n.º 2
(30 000 000 € ceiling), 12 (retention of transfers, 5 % ceiling for the regions, reinforcement plan), 19 (negotiation
ceiling of the remuneratory position), 21 (careers not yet revised: transitions, applicable regime, deadline of n.º 4),
23 (one hire per two exits, cost ceiling, opinion, local authorities), 27 (semester data loading and 10 % retention),
30 (relevant monthly pay for the CGA pension part, 12 × IAS cap, scope in time), 37 (0,1 % FEF retention), 51 (reduced
default-interest rates), 60 (ceilings), 61 (leasing ceiling), 62 (ceilings on advances of EU funds), 65 (substitution of
BPN guarantees), 66 (exit of the State as a shareholder), 68 (use of chapter 60 balances), 71 (net borrowing ceiling),
72 (IHRU loans and their imputation to the art. 71 ceiling).
Triaged (`superseded`, text limited to 2010): arts. 33, 42, 55.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Rate`). A share `r` of a base `b` is respected when
  `x * 100000 ≤ b * r` (exact, no rounding: the text does not say how to round).
* Judgments and administrative acts ("razões excepcionais", "devidamente fundamentadas", despachos, pareceres,
  authorisations, "reduzida liquidez") are `Bool` inputs.
* Art. 2: each paragraph gives a captive rate for a budget line described by its rubric, budget type, entity and
  financing flags. The exceptions of n.º 8 apply only to n.os 3 to 6; n.º 9 takes the Assembly's transfers to autonomous
  entities out of the n.º 8 b) exception. N.º 3 itself also excludes SNS and higher education; that duplicates n.º 8 c)
  and d) and changes nothing (`n3_exclusao_propria_redundante`). N.º 5 is "adicionalmente à cativação referida no n.º 2",
  but n.º 2 excludes rubric 020214, the only rubric n.º 5 touches, so on any one line there is never an n.º 2 cativação
  to add to (`n5_nunca_soma_a_n2`): a drafting slip with no effect on the amounts, not a finding.
  DL 72-A/2010, art. 3 n.º 2, later froze another 7,5 % of chapter 50. It is not in these rates.
* Arts. 5, 27 and 65: an act not yet done is only missing when its last day has passed (`emFalta`).
* Art. 4: the ceilings of n.os 1 to 4 are alternatives selected by the case (n.º 1 opens with "Sem prejuízo do disposto
  nos números seguintes", so n.os 2 to 4 prevail where they apply). N.º 7 lets the finance minister exceed the n.º 1 and
  n.º 4 ceilings only; the module then sets no statutory ceiling other than 100 % of the proceeds.
* Art. 8 n.º 3: «Do disposto dos números anteriores não pode resultar um aumento do número de cargos
  de dirigentes» binds only what n.os 1 and 2 govern, that is, until 31 December 2010. The other
  reading: the limit has no date of its own and goes on after that day.
* Art. 19: the ceiling is counted from the position of the pay currently received; n.º 4 reduces the two-position margin
  by the number of positions gained under art. 48 of Lei 12-A/2008 during the two-year period (saturating at zero).
* Art. 23 n.º 1: "um trabalhador por, pelo menos, duas saídas" is read as `2 × hires ≤ exits`. The
  n.º 2 exception lifts only this ratio; the cost ceiling of n.º 3 binds every recruitment "a que se
  referem os números anteriores". Two later acts of 2010 change its effect, and the module does not
  apply them. Lei 12-A/2010, art. 9, forbade opening competitions for candidates without a permanent
  public employment, except with an authorisation, so the ratio is no longer enough. DL 72-A/2010,
  art. 39 n.º 2, says that placements in «mobilidade especial» are not exits.
* Art. 27: the loading for each half-year is due on 15 January and 15 July, or on the next working
  day (Código Civil, art. 279 e)). Failure is a loading after that day (or none), and the retention
  falls in the following month. Lei 57/2011, art. 6 n.º 2, later created its own quarterly loading,
  without revoking this article in words; the module does not say which one applies after it.
* Art. 30 n.º 1: "deduzida da percentagem da quota ..., com um limite máximo correspondente a 12 vezes o IAS": the main
  reading caps the pay after deducting the contribution (`remuneracao30`); the alternative caps first and deducts after
  (`remuneracao30Alt`). They differ whenever the gross pay exceeds 12 × IAS (`art30_leituras_diferem`) and the main reading
  is never lower (`art30_principal_nao_inferior`). The revalorisation of DL 187/2007 is applied outside (input).
  N.º 2: "após publicação" is strictly after the publication date 2010-04-28 shown in the DB header.
* Art. 51: the reduced rates apply to plans concluded on or before 2010-12-31; the text gives no rate for other cases
  (`none`).
* Art. 62 n.º 3: with authorisation the two ceilings of n.º 2 may be compensated, so only their sum binds.
* Art. 65 n.º 2: "no prazo de cinco dias a contar da data da autorização" is a duty to report
  between organs of the State, not a step of an administrative procedure: consecutive days, by the
  Código Civil, art. 279. The other reading: working days, by the Código do Procedimento
  Administrativo. The substitution is valid without the notice.
* Art. 71: the ceiling is that of the article alone. Art. 79, in batch 014, adds 9 146 200 000 € to
  it.
* Art. 72 n.º 2: the IHRU loans count inside the art. 71 ceiling (`art72_concorre_para_art71`).

## Findings
None.

## Left out
Art. 2 n.os 11, 12 (redistribution and choice of projects); art. 4 n.º 6; art. 8 n.os 4, 5 (budget
changes); art. 10 n.os 1, 3; art. 12 n.º 3 (refers to Lei 2/2007: an input); art. 21 n.os 1 b) i)
and iii), 2, 3; art. 23 n.os 6, 8, 9, 10, 13; art. 27 n.os 1 to 3 (content of the data); art. 33,
42, 55 (triaged); art. 60 n.os 1 a), b) and 2; art. 62 n.º 5; art. 66 n.os 2, 3.
-/

namespace Law.Acts.Lei_3_B_2010.P013

open Law
open Law.Prazos (calendario ccEnd passaFim)

/-- `x` is at most the share `r` (milli-percent) of `base`, exactly. -/
def withinShare (x base : Cents) (r : Rate) : Prop := x * 100000 ≤ base * r

instance (x base : Cents) (r : Rate) : Decidable (withinShare x base r) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- One euro in cents. -/
def euro : Cents := 100

/-- On the day `hoje`, the last day has passed and the act was not done by it. -/
def emFalta (limite hoje : Date) (ato : Option Date) : Bool :=
  decide (limite < hoje) && !(ato.any fun a => decide (a ≤ limite))

/-- Nothing is missing until the last day has passed. -/
theorem nada_em_falta_no_prazo (limite hoje : Date) (ato : Option Date) (h : ¬ limite < hoje) :
    emFalta limite hoje ato = false := by
  simp [emFalta, h]

/-! ## Art. 2: cativações -/

/-- Rubrics singled out by art. 2. -/
inductive Rubrica where
  | r020213 | r020214 | r020220 | r020225 | outra
  deriving DecidableEq, Repr

/-- The entities named in n.º 8 (and n.º 9 for the Assembly). -/
inductive Ambito2 where
  | presidencia
  /-- Assembleia da República; the flag marks verbas transferred to autonomous entities (n.º 9). -/
  | assembleia (transferenciaEntidadeAutonoma : Bool)
  | sns
  | ensinoSuperior
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 8 (vigor 1900-01-01). Entities exempt from the cativações of n.os 3 to 6;
the Assembly's transfers to autonomous entities stay covered (n.º 9). -/
def exempcaoN8 : Ambito2 → Bool
  | .presidencia => true
  | .assembleia transf => !transf
  | .sns => true
  | .ensinoSuperior => true
  | .outro => false

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 9 (vigor 1900-01-01). Assembly transfers to entities with financial or
administrative autonomy are covered by the cativações of the article. -/
theorem n9_transferencias_ar_abrangidas : exempcaoN8 (.assembleia true) = false := rfl

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 40 % of the Lei de Programação Militar verbas. -/
def taxaN1 : Rate := 40000

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 2 (vigor 1900-01-01). 12,5 % of chapter 50 expenditure in national
financing, except rubric 020214. Not subject to n.º 8. -/
def taxaN2 (financiamentoNacional : Bool) (r : Rubrica) : Rate :=
  if financiamentoNacional && r != .r020214 then 12500 else 0

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Reserve of 2,5 % of the functioning verbas of central
administration services, except SNS and higher education (and the n.º 8 entities). -/
def taxaN3 (a : Ambito2) : Rate :=
  if a == .sns || a == .ensinoSuperior || exempcaoN8 a then 0 else 2500

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Functioning budgets: 25 % of the initial dotações of
020213, 020220, 020225 (a) and 40 % of 020214 (b), subject to n.º 8. -/
def taxaN4 (a : Ambito2) : Rubrica → Rate
  | r => if exempcaoN8 a then 0 else
    match r with
    | .r020213 | .r020220 | .r020225 => 25000
    | .r020214 => 40000
    | .outra => 0

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 5 (vigor 1900-01-01). PIDDAC budgets: 25 % of rubric 020214, except
community financing, except the Lei de Programação de Instalações e Equipamentos das Forças de Segurança (n.º 7) and
the n.º 8 entities. -/
def taxaN5 (a : Ambito2) (r : Rubrica) (financiamentoComunitario lpief : Bool) : Rate :=
  if r == .r020214 && !financiamentoComunitario && !lpief && !exempcaoN8 a then 25000 else 0

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 6 (vigor 1900-01-01). 1,5 % of the certain and permanent pay and variable
allowances in functioning budgets, subject to n.º 8. -/
def taxaN6 (a : Ambito2) : Rate := if exempcaoN8 a then 0 else 1500

/-- Source: Lei 3-B/2010 [decreto] art. 2 n.º 10 (vigor 1900-01-01). Release of the verbas of n.os 1 to 6 only for
exceptional reasons and with authorisation of the finance minister. -/
def descativacaoPermitida (razoesExcepcionais autorizacaoFinancas : Bool) : Bool :=
  razoesExcepcionais && autorizacaoFinancas

/-- N.º 3's own exclusion of SNS and higher education gives the same rate as n.º 8 alone. -/
theorem n3_exclusao_propria_redundante (a : Ambito2) :
    taxaN3 a = (if exempcaoN8 a then 0 else 2500) := by
  cases a <;> simp [taxaN3, exempcaoN8]

/-- On any line, n.º 5 bites only on rubric 020214, where n.º 2 is zero: there is never an n.º 2 cativação to add to. -/
theorem n5_nunca_soma_a_n2 (a : Ambito2) (r : Rubrica) (fn fc l : Bool) :
    taxaN5 a r fc l ≠ 0 → taxaN2 fn r = 0 := by
  cases r <;> simp [taxaN5, taxaN2]

/-- The Presidency is still subject to n.os 1 and 2, but to none of n.os 3 to 6. -/
theorem presidencia_so_n1_n2 (r : Rubrica) (fc l : Bool) :
    taxaN3 .presidencia = 0 ∧ taxaN4 .presidencia r = 0 ∧ taxaN5 .presidencia r fc l = 0 ∧
      taxaN6 .presidencia = 0 ∧ taxaN2 true .r020213 = 12500 := by
  cases r <;> simp [taxaN3, taxaN4, taxaN5, taxaN6, taxaN2, exempcaoN8]

/-! ## Art. 4: proceeds of sale and encumbrance of State property -/

/-- The cases of art. 4 n.os 1 to 4. -/
inductive Caso4 where
  /-- n.º 1: owner service or same ministry, investment expenditure, or a) security equipment, b) Casa Pia. -/
  | n1
  /-- n.º 2: Defence, Justice, Health for the listed purposes. -/
  | n2
  /-- n.º 3: Turismo de Portugal, property given as guarantee or acquired in court. -/
  | n3
  /-- n.º 4: Internal Administration, security forces facilities. -/
  | n4
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Up to 50 %.
Source: Lei 3-B/2010 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Up to 100 %.
Source: Lei 3-B/2010 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Up to 100 %.
Source: Lei 3-B/2010 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Up to 75 %.
Source: Lei 3-B/2010 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Higher percentages than n.os 1 and 4 may be fixed in
special justified cases if the proceeds go to investment or facilities of the services. -/
def tetoAfetacao4 (c : Caso4) (casoEspecialN7 destinoInvestimento : Bool) : Rate :=
  match c with
  | .n1 => if casoEspecialN7 && destinoInvestimento then 100000 else 50000
  | .n2 => 100000
  | .n3 => 100000
  | .n4 => if casoEspecialN7 && destinoInvestimento then 100000 else 75000

/-- Source: Lei 3-B/2010 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The remainder of the proceeds is State revenue. -/
def receitaEstado4 (produto afetado : Cents) : Cents := produto - afetado

/-- An allocation within the ceiling leaves a non-negative remainder for the State. -/
theorem receita4_nao_negativa (c : Caso4) (e i : Bool) (produto afetado : Cents) (hp : 0 ≤ produto)
    (h : withinShare afetado produto (tetoAfetacao4 c e i)) : 0 ≤ receitaEstado4 produto afetado := by
  unfold withinShare at h
  unfold receitaEstado4
  have ht : tetoAfetacao4 c e i ≤ 100000 := by
    cases c <;> cases e <;> cases i <;> simp [tetoAfetacao4]
  have : produto * tetoAfetacao4 c e i ≤ produto * 100000 := Int.mul_le_mul_of_nonneg_left ht hp
  unfold Cents Rate at *
  omega

/-! ## Art. 5: Programa de Gestão do Património Imobiliário Público -/

/-- The 2010-06-30 deadline of art. 5. -/
def prazo5 : Date := ⟨2010, 6, 30⟩

/-- Source: Lei 3-B/2010 [decreto] art. 5 n.os 1, 2, 4 (vigor 1900-01-01). On `hoje` there is a
breach, with disciplinary penalties, if the programme (a), the registration information (b) or the
plans of n.º 2 were not delivered by the deadline, or if the information of c) or d) is missing:
`false` means that it was already due on `hoje` and was not given. -/
def violacao5 (entregaA entregaB entregaN2 : Option Date) (hoje : Date)
    (informacaoSemestralC informacaoD : Bool) : Bool :=
  emFalta prazo5 hoje entregaA || emFalta prazo5 hoje entregaB || emFalta prazo5 hoje entregaN2 ||
    !informacaoSemestralC || !informacaoD

/-- With nothing delivered, there is no breach on 1 June nor on 30 June 2010, and there is one on 1
July. -/
example : violacao5 none none none ⟨2010, 6, 1⟩ true true = false ∧
    violacao5 none none none ⟨2010, 6, 30⟩ true true = false ∧
    violacao5 none none none ⟨2010, 7, 1⟩ true true = true := by decide

/-! ## Art. 8: reorganisation of services -/

/-- End of the suspension period of art. 8. -/
def fim8 : Date := ⟨2010, 12, 31⟩

/-- Source: Lei 3-B/2010 [decreto] art. 8 n.os 1, 3 (vigor 1900-01-01). Reorganisations are
suspended until 2010-12-31, unless indispensable to comply with the law or they reduce expenditure.
In that period they may not increase the number of senior posts, unless expenditure decreases. -/
def reorganizacaoPermitida (d : Date)
    (indispensavelLei diminuiDespesa aumentaDirigentes : Bool) : Bool :=
  decide (fim8 < d) ||
    ((indispensavelLei || diminuiDespesa) && (!aumentaDirigentes || diminuiDespesa))

/-- Source: Lei 3-B/2010 [decreto] art. 8 n.os 2, 3 (vigor 1900-01-01). Until 2010-12-31 a new
service needs compensation by extinction or rationalisation in the same ministry with lower
expenditure, with the same senior-posts limit. -/
def criacaoPermitida (d : Date)
    (compensadaMesmoMinisterio diminuiDespesa aumentaDirigentes : Bool) : Bool :=
  decide (fim8 < d) ||
    (compensadaMesmoMinisterio && diminuiDespesa && (!aumentaDirigentes || diminuiDespesa))

/-- More senior posts without lower expenditure: not allowed on 31 December 2010, and free in March
2011. -/
example : reorganizacaoPermitida ⟨2010, 12, 31⟩ true false true = false ∧
    reorganizacaoPermitida ⟨2011, 3, 1⟩ true false true = true ∧
    criacaoPermitida ⟨2011, 3, 1⟩ false false true = true := by decide

/-- A creation allowed in 2010 always reduces expenditure, so n.º 3 never stops it on the senior-posts count. -/
theorem criacao2010_dirigentes_livres (d : Date) (h : ¬ fim8 < d) (c dd a : Bool)
    (hp : criacaoPermitida d c dd a = true) : criacaoPermitida d c dd true = true := by
  cases c <;> cases dd <;> simp_all [criacaoPermitida]

/-! ## Art. 10 -/

/-- Source: Lei 3-B/2010 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Use of 2009 unpaid commitments of the measure
«Promoção das energias renováveis...» up to 30 000 000 €. -/
def utilizacao10Permitida (montante : Cents) (compromissoNaoPago2009DaMedida : Bool) : Bool :=
  compromissoNaoPago2009DaMedida && decide (montante ≤ 30000000 * euro)

/-! ## Art. 12: retention of transfers -/

/-- Recipients of the transfers of art. 12 n.º 1. -/
inductive Destinatario12 where
  | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Transfers may be retained for due and payable debts
to the listed creditors (CGA, ADSE, SNS, social security, DGTF, taxes, EU funds).
Source: Lei 3-B/2010 [decreto] art. 12 n.º 2 (vigor 1900-01-01). For the regions, at most 5 % of the annual transfer.
Source: Lei 3-B/2010 [decreto] art. 12 n.º 3 (vigor 1900-01-01). For local authorities, only as Lei 2/2007 provides
(input `permitidoLei2_2007`). -/
def retencao12Permitida (dest : Destinatario12) (debitoVencidoExigivelCredorListado permitidoLei2_2007 : Bool)
    (retencao transferenciaAnual : Cents) : Bool :=
  debitoVencidoExigivelCredorListado &&
  match dest with
  | .organismoAutonomo => true
  | .regiaoAutonoma => decide (withinShare retencao transferenciaAnual 5000)
  | .autarquia => permitidoLei2_2007

/-- Source: Lei 3-B/2010 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances of duodécimos
refused while required information is not given on time for a reason attributable to the competent bodies. -/
def retencao12n4 (informacaoTempestiva imputavel situacaoSanada : Bool) : Bool :=
  !informacaoTempestiva && imputavel && !situacaoSanada

/-- Source: Lei 3-B/2010 [decreto] art. 12 n.º 5 (vigor 1900-01-01). A reinforcement request based on new commitments or
lower own revenue may be authorised only after a plan reducing the corresponding expenditure is presented. -/
def reforco12Autorizavel (novosCompromissosOuMenosReceita planoReducaoApresentado : Bool) : Bool :=
  !novosCompromissosOuMenosReceita || planoReducaoApresentado

/-! ## Art. 19: negotiation of the remuneratory position -/

/-- Source: Lei 3-B/2010 [decreto] art. 19 n.º 2 (vigor 1900-01-01). For a worker already in public employment applying
to the same category, the employer may not propose more than the second position after the one of the current pay.
Source: Lei 3-B/2010 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The ceiling holds for two years in same-category
procedures.
Source: Lei 3-B/2010 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Positions gained under art. 48 of Lei 12-A/2008 in that
period reduce the margin by the same number. `none` = no ceiling from this article. -/
def posicaoMaxima19 (mesmaCategoria dentroDoisAnos : Bool) (posicaoAtual ganhosArt48 : Nat) : Option Nat :=
  if mesmaCategoria && dentroDoisAnos then some (posicaoAtual + (2 - ganhosArt48)) else none

/-- Two or more positions gained under art. 48 exhaust the margin: no position above the current one may be offered. -/
theorem margem19_esgotada (p k : Nat) (hk : 2 ≤ k) : posicaoMaxima19 true true p k = some p := by
  simp [posicaoMaxima19]; omega

/-! ## Art. 21: careers not yet revised -/

/-- Matters of art. 21 n.º 1 a) on which transitions happen before revision. -/
inductive Materia21 where
  | modalidadeConstituicao | mobilidadeGeral | outra
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 21 n.º 1 a) (vigor 1900-01-01). Transitions through the nominal list happen only
after the revision of the career, except on the form of the employment relationship and general mobility. -/
def transicaoExecutavel21 (revista : Bool) (m : Materia21) : Bool :=
  revista || m == .modalidadeConstituicao || m == .mobilidadeGeral

/-- Source: Lei 3-B/2010 [decreto] art. 21 n.º 1 b) ii) (vigor 1900-01-01). Until the revision, the careers are governed
by the rules applicable on 2008-12-31 (with the listed amendments). `none` once revised. -/
def dataRegime21 (revista : Bool) : Option Date := if revista then none else some ⟨2008, 12, 31⟩

/-- Source: Lei 3-B/2010 [decreto] art. 21 n.º 1 b) iv) (vigor 1900-01-01). Art. 110 n.º 3 of Lei 12-A/2008 does not apply
before the revision, and afterwards only to procedures pending when the revision starts. -/
def aplica110n3 (revisaoEmVigor pendenteNoInicio : Bool) : Bool := revisaoEmVigor && pendenteNoInicio

/-- Source: Lei 3-B/2010 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Adaptation of the statutes of independent regulators
must be completed by 2010-12-31. -/
def adaptacaoReguladoresTempestiva (conclusao : Date) : Bool := decide (conclusao ≤ ⟨2010, 12, 31⟩)

/-! ## Art. 23: admissions -/

/-- Source: Lei 3-B/2010 [decreto] art. 23 n.º 1 (vigor 1900-01-01). One hire per at least two exits.
Source: Lei 3-B/2010 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Exceptionally, a favourable opinion may allow more.
Source: Lei 3-B/2010 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Monthly charges of the hires may not exceed those of the
leavers.
Source: Lei 3-B/2010 [decreto] art. 23 n.º 11 (vigor 1900-01-01). Same rule for local authorities (opinion by the
entities of DL 209/2009).
Source: Lei 3-B/2010 [decreto] art. 23 n.º 12 (vigor 1900-01-01). Workers transferred to local authorities with
decentralised competences are not counted (pass them out of `admitidos`). -/
def recrutamento23Permitido (admitidos saidas : Nat) (encargosAdmitidos encargosSaidos : Cents)
    (excepcaoFundamentada : Bool) : Bool :=
  (decide (2 * admitidos ≤ saidas) || excepcaoFundamentada) && decide (encargosAdmitidos ≤ encargosSaidos)

/-- Source: Lei 3-B/2010 [decreto] art. 23 n.º 4 (vigor 1900-01-01). The proposal must include elements a) to e).
Source: Lei 3-B/2010 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Otherwise it is not assessed and is returned
(`true` = assessed). -/
def proposta23Apreciada (a b c d e outraInfoLegal : Bool) : Bool := a && b && c && d && e && outraInfoLegal

/-- Source: Lei 3-B/2010 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Until 2010-12-31, admissions to the permanent
military staff and of militarised, police and security staff need a favourable opinion of finance and public
administration. -/
def admissaoMilitar23Permitida (d : Date) (parecerFavoravel : Bool) : Bool :=
  decide (⟨2010, 12, 31⟩ < d) || parecerFavoravel

/-- With a single exit no hire is possible without the exception. -/
theorem uma_saida_sem_recrutamento (n : Nat) (ea es : Cents) (h : 1 ≤ n) :
    recrutamento23Permitido n 1 ea es false = false := by
  simp [recrutamento23Permitido]; omega

/-- The exception lifts the ratio but never the cost ceiling of n.º 3. -/
theorem excepcao_nao_afasta_custo (n s : Nat) (ea es : Cents) (h : es < ea) :
    recrutamento23Permitido n s ea es true = false := by
  simp [recrutamento23Permitido]; omega

/-! ## Art. 27: data on staff -/

/-- Source: Lei 3-B/2010 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Half-yearly loading due by 15 January and 15 July
(`primeiro` = the January loading), or by the next working day. -/
def prazo27 (ano : Nat) (primeiro : Bool) : Date :=
  passaFim (if primeiro then ⟨ano, 1, 15⟩ else ⟨ano, 7, 15⟩)

/-- Kind of service under art. 27 n.º 5. -/
inductive Servico27 where
  | fundoAutonomo | integrado
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 27 n.º 4 (vigor 1900-01-01). On `hoje` the loading is late
if the deadline has passed and it was not made by then. -/
def atraso27 (ano : Nat) (primeiro : Bool) (carregamento : Option Date) (hoje : Date) : Bool :=
  emFalta (prazo27 ano primeiro) hoje carregamento

/-- Source: Lei 3-B/2010 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Failure: 10 % of the next month's duodécimo
(autonomous services and funds) or of each credit-release request of the next month (integrated services); the base is
the input. Returns the month of retention and the amount in units of 10⁻⁵ cent. -/
def retencao27 (ano : Nat) (primeiro : Bool) (carregamento : Option Date) (hoje : Date)
    (base : Cents) : Option (Nat × Int) :=
  if atraso27 ano primeiro carregamento hoje then
    some (if primeiro then 2 else 8, scaled base 10000)
  else none

/-- Source: Lei 3-B/2010 [decreto] art. 27 n.º 5 a) (vigor 1900-01-01). Autonomous services also have DGO analysis of
their requests blocked until the situation is remedied. -/
def bloqueioDGO27 (s : Servico27) (incumprimento sanado : Bool) : Bool :=
  s == .fundoAutonomo && incumprimento && !sanado

/-- The first deadline after the law is Thursday, 15 July 2010: that day there is no delay, and on
the 16th there is one. -/
theorem atraso27_no_prazo :
    atraso27 2010 false none ⟨2010, 7, 15⟩ = false ∧
      atraso27 2010 false (some ⟨2010, 7, 16⟩) ⟨2010, 7, 16⟩ = true := by
  decide +kernel

/-- 15 January and 15 July 2012 are Sundays: a loading on Monday, the 16th, is on time. -/
example : atraso27 2012 true (some ⟨2012, 1, 16⟩) ⟨2012, 2, 1⟩ = false ∧
    atraso27 2012 false (some ⟨2012, 7, 16⟩) ⟨2012, 8, 1⟩ = false := by decide +kernel

/-- The retention always falls in February or August. -/
theorem retencao27_mes (ano : Nat) (p : Bool) (c : Option Date) (hoje : Date) (b : Cents)
    (m : Nat) (x : Int) (h : retencao27 ano p c hoje b = some (m, x)) : m = 2 ∨ m = 8 := by
  unfold retencao27 at h
  split at h
  · cases p <;> simp_all
  · simp at h

/-! ## Art. 30: relevant monthly pay for the CGA pension part -/

/-- Source: Lei 3-B/2010 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Pay relevant under the Estatuto da Aposentação, minus
the contribution percentage `quota`, capped at 12 × IAS (cap applied after deduction). Units of 10⁻⁵ cent. -/
def remuneracao30 (remuneracao ias : Cents) (quota : Rate) : Int :=
  min (remuneracao * (100000 - quota)) (12 * ias * 100000)

/-- Alternative reading of art. 30 n.º 1: cap the gross pay at 12 × IAS, then deduct the contribution. -/
def remuneracao30Alt (remuneracao ias : Cents) (quota : Rate) : Int :=
  min remuneracao (12 * ias) * (100000 - quota)

/-- The two readings of art. 30 n.º 1 differ, e.g. gross pay 6 000 €, IAS 400 €, contribution 10 %. -/
theorem art30_leituras_diferem :
    remuneracao30 600000 40000 10000 ≠ remuneracao30Alt 600000 40000 10000 := by decide

/-- The main reading is never below the alternative one (for a contribution between 0 and 100 %). -/
theorem art30_principal_nao_inferior (r ias : Cents) (q : Rate) (hq0 : 0 ≤ q) (hq : q ≤ 100000) (hias : 0 ≤ ias) :
    remuneracao30Alt r ias q ≤ remuneracao30 r ias q := by
  unfold remuneracao30 remuneracao30Alt
  unfold Cents Rate at *
  have hf : 0 ≤ 100000 - q := by omega
  by_cases h : r ≤ 12 * ias
  · rw [Int.min_eq_left h]
    have h2 : r * (100000 - q) ≤ 12 * ias * 100000 :=
      Int.le_trans (Int.mul_le_mul_of_nonneg_right h hf)
        (Int.mul_le_mul_of_nonneg_left (by omega) (by omega))
    rw [Int.min_eq_left h2]; exact Int.le_refl _
  · have h' : 12 * ias ≤ r := by omega
    rw [Int.min_eq_right h']
    apply Int.le_min.mpr
    constructor
    · exact Int.mul_le_mul_of_nonneg_right h' hf
    · exact Int.mul_le_mul_of_nonneg_left (by omega) (by omega)

/-- Publication date of Lei 3-B/2010 (DB header: Diário da República n.º 82/2010, 2010-04-28). -/
def publicacao : Date := ⟨2010, 4, 28⟩

/-- Source: Lei 3-B/2010 [decreto] art. 30 n.º 2 (vigor 1900-01-01). N.º 1 applies to voluntary retirements not depending
on incapacity with requests received by CGA after publication, and to other retirements with a determining act after
that date. -/
def aplica30 (voluntariaSemIncapacidade : Bool) (recepcaoPedido atoDeterminante : Date) : Bool :=
  if voluntariaSemIncapacidade then decide (publicacao < recepcaoPedido)
  else decide (publicacao < atoDeterminante)

/-! ## Art. 37 -/

/-- Source: Lei 3-B/2010 [decreto] art. 37 (vigor 1900-01-01). 0,1 % of the FEF of each mainland municipality is retained
as own revenue of DGAL (units of 10⁻⁵ cent; zero outside the mainland). -/
def retencaoFEF (continente : Bool) (fef : Cents) : Int := if continente then scaled fef 100 else 0

/-! ## Art. 51 -/

/-- Source: Lei 3-B/2010 [decreto] art. 51 (vigor 1900-01-01). Default interest on the guaranteed debt in instalment plans
concluded by 2010-12-31: 1 % a year with a bank guarantee, 3 % with a first-degree voluntary mortgage on property not
used in the business. -/
def jurosMora51 (celebracao : Date) (garantiaBancaria hipotecaPrimeiroGrauNaoAfeto : Bool) : Option Rate :=
  if celebracao ≤ ⟨2010, 12, 31⟩ then
    if garantiaBancaria then some 1000
    else if hipotecaPrimeiroGrauNaoAfeto then some 3000 else none
  else none

/-! ## Art. 60, 61 -/

/-- Source: Lei 3-B/2010 [decreto] art. 60 n.º 1 c) (vigor 1900-01-01). Transfer of the variable IRS share for March to
December 2009 to the municipalities of the Azores (≤ 5 671 839 €) and Madeira (≤ 8 085 960 €). -/
def transferenciaIRS60Permitida (acores : Bool) (montante : Cents) : Bool :=
  decide (montante ≤ (if acores then 5671839 else 8085960) * euro)

/-- Source: Lei 3-B/2010 [decreto] art. 60 n.º 1 d) (vigor 1900-01-01). Settlement of the netted balance of debts and
credits up to 2009-12-31 between the State and regions/municipalities, up to 7 500 000 €. -/
def liquidacaoSaldo60Permitida (montante : Cents) : Bool := decide (montante ≤ 7500000 * euro)

/-- Source: Lei 3-B/2010 [decreto] art. 61 (vigor 1900-01-01). Instalments under public-investment leasing contracts up
to 90 142 000 €. -/
def locacao61Permitida (encargos : Cents) : Bool := decide (encargos ≤ 90142000 * euro)

/-! ## Art. 62: advances of EU funds -/

/-- Source: Lei 3-B/2010 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Ceilings at each moment: a) FEDER, community
initiatives, Cohesion Fund 1 300 000 000 €; b) FEOGA-Orientação, FEADER, IFOP, EFF 430 000 000 €.
Source: Lei 3-B/2010 [decreto] art. 62 n.º 3 (vigor 1900-01-01). With authorisation the two ceilings may be compensated.
Source: Lei 3-B/2010 [decreto] art. 62 n.º 4 (vigor 1900-01-01). Advances made up to 2009 are included (they are part of
the stocks `a` and `b`). -/
def antecipacoes62Permitidas (a b : Cents) (compensacaoAutorizada : Bool) : Bool :=
  if compensacaoAutorizada then decide (a + b ≤ (1300000000 + 430000000) * euro)
  else decide (a ≤ 1300000000 * euro) && decide (b ≤ 430000000 * euro)

/-- Compensation lets the agricultural/fisheries advances exceed their own ceiling. -/
theorem compensacao62_util :
    antecipacoes62Permitidas (1000000000 * euro) (500000000 * euro) true = true ∧
      antecipacoes62Permitidas (1000000000 * euro) (500000000 * euro) false = false := by decide

/-- Source: Lei 3-B/2010 [decreto] art. 62 n.º 6 (vigor 1900-01-01). Social-security-backed advances for ESF programmes,
counting those since 2007, at most 300 000 000 € at each moment. -/
def antecipacaoFSE62Permitida (stockDesde2007 : Cents) : Bool := decide (stockDesde2007 ≤ 300000000 * euro)

/-- Source: Lei 3-B/2010 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Treasury operations for QCA III / QREN regularised by
the end of the 2011 budget year.
Source: Lei 3-B/2010 [decreto] art. 62 n.º 7 (vigor 1900-01-01). Same deadline for the ESF advances. -/
def regularizacao62Tempestiva (d : Date) : Bool := decide (d ≤ ⟨2011, 12, 31⟩)

/-! ## Art. 65, 66 -/

/-- Source: Lei 3-B/2010 [decreto] art. 65 n.os 1, 2 (vigor 1900-01-01). Substitution of guaranteed
operations or beneficiary only if the guarantor's exposure decreases, with finance authorisation
preceded by a Banco de Portugal opinion. -/
def substituicao65Valida (exposicaoAntes exposicaoDepois : Cents)
    (parecerBdP autorizacao : Bool) : Bool :=
  decide (exposicaoDepois < exposicaoAntes) && parecerBdP && autorizacao

/-- Source: Lei 3-B/2010 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Last day to give notice of the
substitution to the Assembly. -/
def prazoConhecimento65 (autorizacao : Date) : Date :=
  Date.ofDays (ccEnd calendario autorizacao.toDays 5)

/-- Source: Lei 3-B/2010 [decreto] art. 65 n.º 2 (vigor 1900-01-01). On `hoje` the notice to the
Assembly is missing. -/
def conhecimento65EmFalta (autorizacao hoje : Date) (comunicacaoAR : Option Date) : Bool :=
  emFalta (prazoConhecimento65 autorizacao) hoje comunicacaoAR

/-- Authorised on Tuesday, 1 June 2010: the fifth day is Sunday, the 6th, and the period ends on the
7th. -/
example : prazoConhecimento65 ⟨2010, 6, 1⟩ = ⟨2010, 6, 7⟩ := by decide +kernel

/-- Source: Lei 3-B/2010 [decreto] art. 66 n.º 1 (vigor 1900-01-01). The State may leave a company where it holds at most
10 % of the capital, worth at most 2 500 €, with reduced liquidity, and with negative results or no dividends in the
last five years, if a) the holding was forfeited / came by succession, prescription or extinction of a member, or b) it
came from conversion of claims in recovery or insolvency. -/
def exoneracao66Permitida (participacao : Rate) (valor : Cents) (reduzidaLiquidez
    resultadosNegativosOuSemDividendos5Anos origemA origemB : Bool) : Bool :=
  decide (participacao ≤ 10000) && decide (valor ≤ 2500 * euro) && reduzidaLiquidez &&
    resultadosNegativosOuSemDividendos5Anos && (origemA || origemB)

/-! ## Art. 68: chapter 60 balances -/

/-- The four economic headings of art. 68 n.º 1. -/
inductive Rubrica68 where
  | transferenciasCorrentes | subsidios | ativosFinanceiros | outrasDespesasCorrentes | outra
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2010 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Balances of the four headings of chapter 60 of the
2010 budget may pay expenses payable by 2011-02-15 if the obligation arose by 2010-12-31 and its amount was then known
or estimable.
Source: Lei 3-B/2010 [decreto] art. 68 n.º 2 (vigor 1900-01-01). The special account must be closed by 2011-02-15. -/
def saldo68Utilizavel (r : Rubrica68) (pagamento constituicao : Date) (quantiaConhecidaOuEstimavel : Bool) : Bool :=
  r != .outra && decide (pagamento ≤ ⟨2011, 2, 15⟩) && decide (constituicao ≤ ⟨2010, 12, 31⟩) &&
    quantiaConhecidaOuEstimavel

/-! ## Art. 71, 72: borrowing -/

/-- Source: Lei 3-B/2010 [decreto] art. 71 n.º 1 (vigor 1900-01-01). Net global direct borrowing up to 17 414 000 000 €.
Source: Lei 3-B/2010 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Operations of the year before entry into force count.
Source: Lei 3-B/2010 [decreto] art. 72 n.º 2 (vigor 1900-01-01). IHRU loans of art. 72 n.º 1 a) count too. -/
def endividamento71Permitido (antesVigencia depoisVigencia emprestimosIHRU : Cents) : Bool :=
  decide (antesVigencia + depoisVigencia + emprestimosIHRU ≤ 17414000000 * euro)

/-- Source: Lei 3-B/2010 [decreto] art. 72 n.º 1 a) (vigor 1900-01-01). IHRU may borrow up to 50 000 000 € for active
operations. -/
def emprestimoIHRU72Permitido (montante : Cents) : Bool := decide (montante ≤ 50000000 * euro)

/-- IHRU loans reduce the room left for other borrowing under art. 71. -/
theorem art72_concorre_para_art71 (a d i : Cents) (h : endividamento71Permitido a d i = true) :
    a + d ≤ 17414000000 * euro - i := by
  simp [endividamento71Permitido] at h; unfold euro Cents at *; omega

end Law.Acts.Lei_3_B_2010.P013
