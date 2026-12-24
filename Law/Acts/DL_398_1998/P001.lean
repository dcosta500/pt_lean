import Law.Common
import Law.Prazos.Counting
import Law.LGT.Deadlines
import Law.Fiscal.CIVA_LGT

/-!
# LGT (DL 398/1998, anexo): interest, payment, guarantees, duty to decide, cooperation, hearing,
# inspection, tax havens, general guidelines, indicators, effects of a favourable decision

## Articles formalized
35, 40, 44, 52, 53, 56, 59, 60, 61, 63, 63-D, 67, 68-A, 89, 100. None triaged.

## Units and counting
Days are `Date.toDays` numbers. Interest is returned exactly, as `principal (cents) · annual rate
(milli-percent) · days`, that is in units of 10⁻⁵ cent / 365: no article here fixes the day basis of the
year or a rounding, 365 is our choice. Rates come from outside the LGT and are parameters.
Procedural deadlines in days use `fimDias`: continuous (57.º n.º 3 LGT), first day excluded (279.º b) CC), end moved to
the next day on which the services are open (20.º n.º 1 CPPT). `C : Cal` is any calendar.
279.º d) CC ("quinze dias" = two weeks) applies only "em caso de dúvida" and is not applied to the 15 days of
60.º n.º 6; `audicao_15_ou_14` compares both counts.

## Readings chosen
* 35.º n.º 3: interest stops at the first of supply, correction or detection; n.º 4 makes the auto de notícia
  a supply date. N.º 5 (undue refund) names only supply and correction, and n.º 4 refers only to
  "o número anterior", so neither detection nor the auto stops interest on a refund. If both limits of
  n.º 7 apply, both cut the count.
* 40.º n.º 2: direct debit and bank transfer are taken as electronic; cash, cheque and postal order are not. For
  other means it is an input. N.º 6 lists no coimas: what is left after its three items is returned as `resto`.
* 44.º: only what the article says. The general limits of 4.º DL 73/1999 (five or eight years, month of payment) are
  not applied. The 30 days of n.º 4 run in the execution, so they are counted as in 20.º n.º 2 CPPT (CPC regime);
  whether judicial holidays suspend them is an input.
* 52.º n.º 4: the proviso on "atuação dolosa" is read as attached to both grounds, as the sentence is built.
* 52.º n.º 6: read a contrario, so a request for a new period still pending keeps the suspension after the expiry.
* 53.º n.º 1 names "recurso administrativo, impugnação ou oposição"; the reclamação graciosa appears only in n.º 2,
  so it counts only there. N.º 2 removes the three-year condition, not the proportion. N.º 3 applies an annual rate
  to the guaranteed value without giving a time: `tetoAnual` (one year) and `tetoProRata` (days held).
* 56.º n.º 2 a): the two years are measured back from the new request.
* 63-D n.º 2: the list is a ministerial decision guided by non-exhaustive criteria, so listing is an input.
* 100.º n.º 2 does not say when the 60 days start; the start is an input.

## Findings
* `juros_60_ou_90`: 100.º LGT includes indemnity interest in the reconstitution due within 60 days, 61.º n.º 3
  CPPT gives 90 days to pay the same interest. Depends on three readings: "nos termos e condições previstos na
  lei" (100.º n.º 1) does not refer to the CPPT deadline; "reposição da legalidade" (n.º 2) covers the payment of
  interest; the 60 days also run from the decision. If 61.º n.º 3 CPPT is a special rule, there is no conflict.

## Left out
35.º n.º 9 and 40.º n.º 4 (what the assessment and the payer must state, beyond keeping principal and interest
apart). 53.º n.º 3, final part, and n.º 4 (where the claim is made, budget entry). 59.º n.os 1, 2, 4, 6 and the items of
n.º 3 without a time or form (general duties). 63.º n.º 1 (list of powers) and the proportionality of n.º 4. 63-D n.º 3
(the request for review has no deadline or effect of its own).
-/

namespace Law.Acts.DL_398_1998.P001
open Law Law.Date Law.Prazos
open Law.LGT.Deadlines (addYears)

/-- End of a tax-procedure deadline of `n` days that starts to run from day `s` (57.º n.º 3 LGT, 279.º b) CC and
20.º n.º 1 CPPT): `s` excluded, continuous, moved to the next day the services are open. -/
def fimDias (C : Cal) (s n : Nat) : Nat := roll C.opn (s + n)

/-! ## Artigo 35.º: compensatory interest -/

inductive Facto35
  /-- Assessment of all or part of the tax delayed. `declaracaoForaDoPrazo`: return filed late. -/
  | liquidacao (retardada declaracaoForaDoPrazo : Bool)
  /-- Delay in delivering tax payable in advance, or withheld or to be withheld. -/
  | entrega (retardada : Bool)
  /-- A refund was received; `superiorAoDevido`: higher than due. -/
  | reembolso (superiorAoDevido : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 35 n.os 1, 2, 6 (vigor 1999-01-01). Compensatory interest is due when, by a fact attributable to the taxpayer, assessment or delivery was delayed or an excessive refund received; a late return always counts as a delayed assessment. -/
def jurosDevidos35 (imputavel : Bool) : Facto35 → Bool
  | .liquidacao r fora => imputavel && (r || fora)
  | .entrega r => imputavel && r
  | .reembolso s => imputavel && s

/-- Events that may end the count (day numbers; `none` if the event did not happen). -/
structure Cessacao35 where
  suprimento : Option Nat := none
  correcao : Option Nat := none
  detecao : Option Nat := none
  /-- Auto de notícia, in case of inspection. -/
  auto : Option Nat := none

/-- Earliest of the events that happened. -/
def primeiro : List (Option Nat) → Option Nat
  | [] => none
  | none :: t => primeiro t
  | some a :: t => match primeiro t with
    | none => some a
    | some b => some (min a b)

/-- Source: DL 398/1998 [anexo] art. 35 n.os 3, 4, 5 (vigor 1999-01-01). Day on which the count ends, `none` while nothing has ended it: first of supply, correction, detection or auto de notícia; for an undue refund, first of supply or correction. -/
def fim35 (f : Facto35) (c : Cessacao35) : Option Nat :=
  match f with
  | .reembolso _ => primeiro [c.suprimento, c.correcao]
  | _ => primeiro [c.suprimento, c.correcao, c.detecao, c.auto]

/-- Source: DL 398/1998 [anexo] art. 35 n.os 3, 5, 7 (vigor 1999-01-01). Days of interest from `inicio` (end of the term for the return or for the delivery; for an undue refund, its receipt) to `fim`: at most 180 if the taxpayer's error is evident in the return; not beyond the 90th day after the end of the inspection (`conclusao`) if the fault was found in one. -/
def dias35 (inicio fim : Nat) (erroEvidenciado : Bool) (conclusao : Option Nat) : Nat :=
  let f := match conclusao with
    | some k => min fim (k + 90)
    | none => fim
  if erroEvidenciado then min (f - inicio) 180 else f - inicio

/-- Principal and interest, kept apart as n.º 9 requires. -/
structure Liquidacao35 where
  /-- Tax, scaled to the unit of the interest (cents · 100000 · 365). -/
  imposto : Int
  juros : Int

/-- Source: DL 398/1998 [anexo] art. 35 n.os 3, 8, 9, 10 (vigor 1999-01-01). Assessment of `imposto` (tax delayed, or refund in excess) with interest per day at `taxaLegal`, the rate of legal interest of 559.º n.º 1 CC. Unit of both fields: cent / 36 500 000. -/
def liquidar35 (imposto : Cents) (taxaLegal : Rate) (dias : Nat) : Liquidacao35 :=
  ⟨imposto * 36500000, imposto * taxaLegal * dias⟩

/-- Source: DL 398/1998 [anexo] art. 35 n.º 8 (vigor 1999-01-01). The interest is part of the tax debt: one debt, the sum of both. -/
def Liquidacao35.divida (l : Liquidacao35) : Int := l.imposto + l.juros

theorem dias35_180 (i f : Nat) (k : Option Nat) : dias35 i f true k ≤ 180 := by
  simp only [dias35, if_true]; omega

/-- For delayed tax (not for refunds) the 90-day limit of n.º 7 never shortens the count when the fault was detected,
or the auto drawn up, by the 90th day after the inspection: n.º 3 has already stopped it. -/
theorem limite90_inerte (f : Facto35) (c : Cessacao35) (i k e d : Nat) (b : Bool)
    (hf : ∀ s, f ≠ .reembolso s) (hd : c.detecao = some d ∨ c.auto = some d) (hk : d ≤ k + 90)
    (he : fim35 f c = some e) : dias35 i e b (some k) = dias35 i e b none := by
  have hle : e ≤ d := by
    cases f with
    | reembolso s => exact absurd rfl (hf s)
    | liquidacao _ _ | entrega _ =>
      obtain ⟨s, co, de, au⟩ := c
      cases s <;> cases co <;> cases de <;> cases au <;>
        simp [fim35, primeiro] at he hd <;> omega
  have : min e (k + 90) = e := by omega
  simp [dias35, this]

/-- The same dates, two counts: a fault detected on day `d` and corrected on a later day `k` costs interest up to
`d` if tax was delayed, up to `k` if an excessive refund was received. -/
theorem detecao_nao_para_reembolso (d k : Nat) (h : d < k) (r s : Bool) :
    fim35 (.entrega r) { detecao := some d, correcao := some k } = some d ∧
    fim35 (.reembolso s) { detecao := some d, correcao := some k } = some k := by
  simp [fim35, primeiro]; omega

/-! ## Artigo 40.º: means of payment and order of imputation -/

inductive Meio40
  | moedaCorrente | cheque | debitoEmConta | transferencia | valePostal
  /-- Other means used by the post or credit institutions. -/
  | outro (expressamenteAutorizado eletronico : Bool)
  | dacaoEmCumprimento (previstaNaLei : Bool)
  | compensacao (previstaNaLei : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 40 n.os 1, 2, 3 (vigor 2024-01-01). Whether a tax debt may be extinguished by the means: legal persons pay only by electronic means; giving in payment and set-off only where the law expressly provides. -/
def Meio40.admitido (pessoaColetiva : Bool) : Meio40 → Bool
  | .moedaCorrente | .cheque | .valePostal => !pessoaColetiva
  | .debitoEmConta | .transferencia => true
  | .outro a e => a && (!pessoaColetiva || e)
  | .dacaoEmCumprimento p | .compensacao p => p

/-- Amounts due, in cents. `tributo` includes compensatory interest. -/
structure Divida40 where
  mora : Nat
  encargos : Nat
  tributo : Nat
  coimas : Nat

/-- What a payment settles of each item; `resto` is the part the article assigns to nothing. -/
structure Imputacao40 where
  mora : Nat
  encargos : Nat
  tributo : Nat
  coimas : Nat
  resto : Nat

/-- Source: DL 398/1998 [anexo] art. 40 n.os 5, 6 (vigor 2024-01-01). Successive imputation of a payment `p` lower than what is due: late interest, other charges, tax, coimas; for traditional own resources of the EU (`recursosProprios`): tax, late interest, other charges. -/
def imputar40 (recursosProprios : Bool) (p : Nat) (d : Divida40) : Imputacao40 :=
  if recursosProprios then
    { tributo := min p d.tributo
      mora := min (p - d.tributo) d.mora
      encargos := min (p - d.tributo - d.mora) d.encargos
      coimas := 0
      resto := p - d.tributo - d.mora - d.encargos }
  else
    { mora := min p d.mora
      encargos := min (p - d.mora) d.encargos
      tributo := min (p - d.mora - d.encargos) d.tributo
      coimas := min (p - d.mora - d.encargos - d.tributo) d.coimas
      resto := p - d.mora - d.encargos - d.tributo - d.coimas }

/-- Nothing is lost or created by the imputation. -/
theorem imputar40_soma (r : Bool) (p : Nat) (d : Divida40) :
    let i := imputar40 r p d
    i.mora + i.encargos + i.tributo + i.coimas + i.resto = p := by
  cases r <;> simp [imputar40] <;> omega

/-- Under the ordinary order a payment up to the interest and charges leaves the whole tax unpaid, so late interest
keeps running on it; under the EU order the same payment reduces the tax first. -/
theorem imputar40_capital (p : Nat) (d : Divida40) :
    (imputar40 false p d).tributo ≤ (imputar40 true p d).tributo ∧
    (p ≤ d.mora + d.encargos → (imputar40 false p d).tributo = 0) := by
  simp only [imputar40]; constructor
  · simp; omega
  · intro h; simp; omega

/-! ## Artigo 44.º: late-payment interest -/

structure Mora44 where
  divida : Cents
  /-- End of the legal term for payment. -/
  prazoLegal : Nat
  pagamento : Nat
  /-- (issue of the citação, citação), if there was one. -/
  citacao : Option (Nat × Nat) := none
  /-- End of the term for spontaneous execution of a final court decision under which the tax should have been
  paid; `none` if the debt does not result from one. -/
  execucaoEspontanea : Option Nat := none

/-- Source: DL 398/1998 [anexo] art. 44 n.º 4 (vigor 2012-01-01). Last day of the 30 days counted from the citação; `suspende`: judicial holidays suspend the count. -/
def fim30 (C : Cal) (suspende : Bool) (citacao : Nat) : Nat := cpcEnd C (!suspende) citacao 30

/-- Source: DL 398/1998 [anexo] art. 44 n.os 2, 4 (vigor 2012-01-01). Day up to which interest is counted: payment, or the issue of the citação if payment comes within 30 days of the citação. -/
def Mora44.ate (C : Cal) (suspende : Bool) (m : Mora44) : Nat :=
  match m.citacao with
  | some (emissao, cit) => if m.pagamento ≤ fim30 C suspende cit then emissao else m.pagamento
  | none => m.pagamento

/-- Source: DL 398/1998 [anexo] art. 44 n.os 1, 2, 3, 4 (vigor 2012-01-01). Late interest on tax not paid in the legal term, at the general rate for debts to the State (`taxa`), doubled for the days after the end of the term for spontaneous execution of a final court decision. Unit: cent / 36 500 000. -/
def Mora44.juros (C : Cal) (suspende : Bool) (taxa : Rate) (m : Mora44) : Int :=
  if m.pagamento ≤ m.prazoLegal then 0 else
  let fim := m.ate C suspende
  match m.execucaoEspontanea with
  | none => m.divida * taxa * (fim - m.prazoLegal : Nat)
  | some x =>
    let corte := max x m.prazoLegal
    m.divida * taxa * ((min fim corte - m.prazoLegal : Nat) + 2 * (fim - corte : Nat))

theorem fim30_ge (C : Cal) (s : Bool) (c : Nat) : c + 30 ≤ fim30 C s c := by
  unfold fim30 cpcEnd
  split
  · exact roll_ge _ _
  · exact Nat.le_trans (addC_ge _ c 30) (roll_ge _ _)

/-- Paying one day after the 30 days of n.º 4 does not add one day of interest but more than thirty: every
day since the issue of the citação comes back. -/
theorem degrau_30_dias (C : Cal) (s : Bool) (taxa : Rate) (div : Cents) (lim emissao cit : Nat)
    (h1 : lim ≤ emissao) (h2 : emissao ≤ cit) :
    let m (p : Nat) : Mora44 := { divida := div, prazoLegal := lim, pagamento := p, citacao := some (emissao, cit) }
    ∃ k : Nat, 31 ≤ k ∧ (m (fim30 C s cit + 1)).juros C s taxa
      = (m (fim30 C s cit)).juros C s taxa + div * taxa * k := by
  have h := fim30_ge C s cit
  refine ⟨fim30 C s cit + 1 - emissao, by omega, ?_⟩
  simp only [Mora44.juros, Mora44.ate]
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega), if_pos (Nat.le_refl _), ← Int.mul_add]
  congr 1
  omega

/-! ## Artigo 52.º: suspension of collection and guarantee -/

inductive Fundamento52
  | pagamentoEmPrestacoes
  /-- Reclamação, recurso, impugnação or oposição; `objeto`: it concerns the illegality or unenforceability of the
  debt under execution. -/
  | contestacao (objeto : Bool)
  /-- Dispute-resolution procedure of Convention 90/436/CEE. -/
  | convencao90_436
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 52 n.º 1 (vigor 2017-01-01). Grounds that suspend collection in the execution. -/
def Fundamento52.valido : Fundamento52 → Bool
  | .pagamentoEmPrestacoes | .convencao90_436 => true
  | .contestacao o => o

/-- Source: DL 398/1998 [anexo] art. 52 n.º 4 (vigor 2017-01-01). The administration may exempt, at the debtor's request: irreparable harm from the guarantee, or manifest lack of means shown by insufficient attachable assets, and no strong signs that the lack of assets is due to wilful conduct of the debtor. -/
def podeIsentar (requerida prejuizoIrreparavel faltaDeMeios fortesIndiciosDolo : Bool) : Bool :=
  requerida && (prejuizoIrreparavel || faltaDeMeios) && !fortesIndiciosDolo

/-- Source: DL 398/1998 [anexo] art. 52 n.º 5 (vigor 2017-01-01). Whether an exemption granted on `inicio` is valid on `t`: from the grant, one year; if the debt is being paid in instalments, as long as the authorized plan is being complied with (`planoCumprido`, on `t`). -/
def isencaoValida (emPrestacoes planoCumprido : Bool) (inicio t : Date) : Bool :=
  decide (inicio ≤ t) && (if emPrestacoes then planoCumprido else decide (t ≤ addYears inicio 1))

/-- Source: DL 398/1998 [anexo] art. 52 n.º 5 (vigor 2017-01-01). Last day for the administration to notify the debtor of the expiry date of a one-year exemption: 30 days before it. -/
def limiteAvisoCaducidade (inicio : Date) : Nat := (addYears inicio 1).toDays - 30

inductive NovoPedido52
  | naoSolicitado | pendente | indeferido | deferido
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 52 n.os 1, 2, 4, 5, 6 (vigor 2017-01-01). Whether collection is suspended: valid ground and either an adequate guarantee or an exemption; once the exemption has expired, the suspension is lifted if no new period was requested or it was refused. `isencao`: `none` if never granted, else (still valid, new request). -/
def suspensa52 (f : Fundamento52) (garantiaIdonea : Bool) (isencao : Option (Bool × NovoPedido52)) : Bool :=
  f.valido && (garantiaIdonea ||
    match isencao with
    | none => false
    | some (valida, pedido) => valida || (pedido != .naoSolicitado && pedido != .indeferido))

/-- Source: DL 398/1998 [anexo] art. 52 n.º 3 (vigor 2017-01-01). The administration may demand reinforcement when the guarantee becomes manifestly insufficient for the debt and additions. -/
def podeExigirReforco (prestada manifestamenteInsuficiente : Bool) : Bool := prestada && manifestamenteInsuficiente

/-- Source: DL 398/1998 [anexo] art. 52 n.º 7 (vigor 2017-01-01). Exceptional replacement of a guarantee already given: the debtor proves a legitimate interest and the tax creditor suffers no loss. -/
def podeSubstituir (prestada interesseLegitimoProvado prejuizoParaCredor : Bool) : Bool :=
  prestada && interesseLegitimoProvado && !prejuizoParaCredor

/-- Source: DL 398/1998 [anexo] art. 52 n.º 8 (vigor 2017-01-01). Reduction of a guarantee already given: partial annulment of the debt, partial payment under an authorized instalment plan, or a circumstance of n.º 4 (`circunstanciaN4`) arising later. -/
def podeReduzir (prestada anulacaoParcial pagamentoParcialEmPlano circunstanciaN4 : Bool) : Bool :=
  prestada && (anulacaoParcial || pagamentoParcialEmPlano || circunstanciaN4)

/-- On the a contrario reading of n.º 6 (it lifts the suspension only when no new period is requested or it is refused), a
pending request keeps the execution suspended with neither a guarantee nor a valid exemption. 170.º n.º 4 CPPT gives the
administration 10 days to decide a request for exemption. -/
theorem pedido_pendente_mantem (f : Fundamento52) (h : f.valido = true) :
    suspensa52 f false (some (false, .pendente)) = true ∧
    suspensa52 f false (some (false, .naoSolicitado)) = false := by
  simp [suspensa52, h]

/-! ## Artigo 53.º: compensation for an undue guarantee -/

inductive Meio53
  | recursoAdministrativo | impugnacaoJudicial | oposicao | reclamacaoGraciosa
  deriving DecidableEq, Repr

structure Garantia53 where
  /-- Bank guarantee or equivalent, offered to suspend the execution. -/
  bancariaOuEquivalente : Bool
  meio : Meio53
  /-- Verified in the proceedings: error attributable to the services in the assessment. -/
  erroDosServicos : Bool
  prestada : Date
  levantada : Date
  /-- Guaranteed debt in dispute and the part in which the debtor won. -/
  dividaGarantida : Nat
  vencida : Nat
  valorGarantido : Nat
  prejuizos : Nat

/-- Source: DL 398/1998 [anexo] art. 53 n.os 1, 2 (vigor 2003-01-01). Right to compensation: guarantee held for more than three years and success (total or partial) in an administrative appeal, impugnação or oposição; the period is not required if a reclamação graciosa or impugnação judicial establishes an error of the services in the assessment. -/
def Garantia53.temDireito (g : Garantia53) : Bool :=
  g.bancariaOuEquivalente && decide (0 < g.vencida) &&
    ((g.meio != .reclamacaoGraciosa && decide (addYears g.prestada 3 < g.levantada)) ||
     (g.erroDosServicos && (g.meio == .reclamacaoGraciosa || g.meio == .impugnacaoJudicial)))

/-- Source: DL 398/1998 [anexo] art. 53 n.º 3 (vigor 2003-01-01). Ceiling, first reading: the annual rate of indemnity interest applied once to the guaranteed value. Unit: cent / 36 500 000. -/
def Garantia53.tetoAnual (g : Garantia53) (taxa : Nat) : Nat := g.valorGarantido * taxa * 365

/-- Source: DL 398/1998 [anexo] art. 53 n.º 3 (vigor 2003-01-01). Ceiling, second reading: indemnity interest on the guaranteed value for the days the guarantee was held. Unit: cent / 36 500 000. -/
def Garantia53.tetoProRata (g : Garantia53) (taxa : Nat) : Nat :=
  g.valorGarantido * taxa * (g.levantada.toDays - g.prestada.toDays)

/-- Source: DL 398/1998 [anexo] art. 53 n.os 1, 2, 3 (vigor 2003-01-01). Compensation: the loss in proportion to the success, up to the ceiling `teto`. Unit: cent / (36 500 000 · `dividaGarantida`). -/
def Garantia53.indemnizacao (g : Garantia53) (teto : Nat) : Nat :=
  if g.temDireito then min (g.prejuizos * g.vencida * 36500000) (teto * g.dividaGarantida) else 0

theorem addYears_zero (t : Date) (h : t.d ≤ daysInMonth t.y t.m) : addYears t 0 = t := by
  simp [addYears, Nat.min_eq_left h]

/-- The two readings of the ceiling are far apart whenever n.º 1 requires the three years: for a guarantee held to
the third anniversary or later, one year of interest (365 days) stands against at least 1092 days, so it is less than half of the second ceiling. -/
theorem teto_leituras (g : Garantia53) (taxa : Nat) (hy : 1 ≤ g.prestada.y)
    (hd : g.prestada.d ≤ daysInMonth g.prestada.y g.prestada.m)
    (h : (addYears g.prestada 3).toDays ≤ g.levantada.toDays) :
    g.valorGarantido * taxa * 1092 ≤ g.tetoProRata taxa ∧ 2 * g.tetoAnual taxa ≤ g.tetoProRata taxa := by
  have k := Law.LGT.Deadlines.toDays_addYears_gap g.prestada 0 3 hy
  rw [addYears_zero _ hd, Nat.zero_add] at k
  have hb : 1092 ≤ g.levantada.toDays - g.prestada.toDays := by omega
  have := Nat.mul_le_mul_left (g.valorGarantido * taxa) hb
  simp only [Garantia53.tetoProRata, Garantia53.tetoAnual]
  omega

/-- An oposição never benefits from n.º 2: even with a proven error of the services, a guarantee held for three years
or less gives no compensation there, while in an impugnação it does. -/
theorem oposicao_sempre_tres_anos (g : Garantia53) (h : ¬ addYears g.prestada 3 < g.levantada) :
    ({ g with meio := .oposicao } : Garantia53).temDireito = false ∧
    ({ g with meio := .impugnacaoJudicial, erroDosServicos := true } : Garantia53).temDireito
      = (g.bancariaOuEquivalente && decide (0 < g.vencida)) := by
  simp [Garantia53.temDireito, h]

/-! ## Artigo 56.º: duty to decide -/

structure Pronuncia56 where
  data : Date
  mesmoAutor : Bool
  mesmoObjeto : Bool
  mesmosFundamentos : Bool

/-- Source: DL 398/1998 [anexo] art. 56 n.os 1, 2 (vigor 1900-01-01). Duty to decide a matter within its competence raised by a legally provided means by a taxpayer or a person with a legitimate interest, except if it decided less than two years before a request of the same author with the same object and grounds, or if the legal term for reviewing the tax act has passed. -/
def deverDeDecidir (competente meioPrevisto legitimidade : Bool) (pedido : Date)
    (anterior : Option Pronuncia56) (prazoRevisaoUltrapassado : Bool) : Bool :=
  competente && meioPrevisto && legitimidade && !prazoRevisaoUltrapassado &&
    match anterior with
    | none => true
    | some p => !(p.mesmoAutor && p.mesmoObjeto && p.mesmosFundamentos && decide (pedido < addYears p.data 2))

/-! ## Artigo 59.º: cooperation -/

/-- Source: DL 398/1998 [anexo] art. 59 n.º 3 b) (vigor 2025-07-01). Last day for publishing a general guideline on the interpretation of tax rules, 30 days from day `emissao` (the article does not name the starting event; the issue of the guideline is our reading). -/
def limitePublicacaoOrientacao (C : Cal) (emissao : Nat) : Nat := fimDias C emissao 30

/-- Duties of the administration in n.º 3 for which n.os 5 and 7 fix the electronic form. -/
inductive Alinea59 | a | b | c | d | e | f | g | h | i | j | l | m | n | o
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 59 n.os 5, 7 (vigor 2025-07-01). Items of n.º 3 to be carried out by electronic means: a), b), e), f), i) (publication) and m), n) (communications). -/
def Alinea59.viaEletronica : Alinea59 → Bool
  | .a | .b | .e | .f | .i | .m | .n => true
  | _ => false

/-- The return obligations of n.º 3 o): 57.º and 113.º CIRS, 120.º and 121.º CIRC; `outra` for any other. -/
inductive Declaracao59 | cirs57 | cirs113 | circ120 | circ121 | outra
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 59 n.º 3 o) (vigor 2025-07-01). Last day for making the digital form available on the Portal das Finanças: 90 days before the deadline of the return. -/
def limiteFormulario (d : Declaracao59) (limite : Nat) : Option Nat :=
  if d = .outra then none else some (limite - 90)

/-- Source: DL 398/1998 [anexo] art. 59 n.º 8 (vigor 2025-07-01). Deadline of the return when the form became available on `disponivel`: extended by the days of delay of the administration. -/
def limiteProrrogado (d : Declaracao59) (limite disponivel : Nat) : Nat :=
  if d = .outra then limite else limite + (disponivel + 90 - limite)

/-- The extension gives every covered taxpayer exactly the 90 days: the new deadline is the later of the original one
and the 90th day after the form became available. -/
theorem prorrogacao_garante_90 (d : Declaracao59) (h : d ≠ .outra) (limite disponivel : Nat) :
    limiteProrrogado d limite disponivel = max limite (disponivel + 90) := by
  simp [limiteProrrogado, h]; omega

/-! ## Artigo 60.º: right to be heard -/

inductive Resultado60 | deferimentoTotal | indeferimentoParcial | indeferimentoTotal
  deriving DecidableEq, Repr

structure Liquidacao60 where
  baseadaNaDeclaracao : Bool
  oficiosa : Bool
  valoresObjetivosLegais : Bool
  notificadoParaDeclarar : Bool
  declarouAposNotificacao : Bool
  /-- Already heard in a phase of n.º 1 b) to e). -/
  ouvidoAntes : Bool
  /-- New facts are invoked on which the taxpayer has not yet pronounced. -/
  factosNovos : Bool

inductive Fase60
  | antesDaLiquidacao (l : Liquidacao60)
  | decisaoDePedido (r : Resultado60)
  | revogacaoDeBeneficioOuAto
  | metodosIndiretos (haRelatorioDeInspecao : Bool)
  | conclusaoDoRelatorio

/-- Source: DL 398/1998 [anexo] art. 60 n.os 2, 3 (vigor 1900-01-01). Hearing before the assessment is waived: assessment based on the taxpayer's return; official assessment on objective legal values after an unanswered notice to file; or taxpayer already heard in a phase of b) to e), unless new facts are invoked. -/
def Liquidacao60.dispensada (l : Liquidacao60) : Bool :=
  l.baseadaNaDeclaracao ||
  (l.oficiosa && l.valoresObjetivosLegais && l.notificadoParaDeclarar && !l.declarouAposNotificacao) ||
  (l.ouvidoAntes && !l.factosNovos)

/-- Source: DL 398/1998 [anexo] art. 60 n.os 1, 2, 3 (vigor 1900-01-01). Whether the taxpayer must be heard: before assessment (unless waived), total or partial refusal of a request, revocation of a benefit or act, decision to use indirect methods without an inspection report, and conclusion of the inspection report; unless the law provides otherwise. -/
def audicaoObrigatoria (leiEmSentidoDiverso : Bool) (f : Fase60) : Bool :=
  !leiEmSentidoDiverso &&
    match f with
    | .antesDaLiquidacao l => !l.dispensada
    | .decisaoDePedido r => r != .deferimentoTotal
    | .revogacaoDeBeneficioOuAto => true
    | .metodosIndiretos rel => !rel
    | .conclusaoDoRelatorio => true

/-- Source: DL 398/1998 [anexo] art. 60 n.os 4, 6 (vigor 1900-01-01). Periods the administration may fix for the hearing, oral or written: 15 days, or up to 25 if the matter is complex. -/
def prazoAudicaoValido (complexa : Bool) (dias : Nat) : Prop :=
  dias = 15 ∨ (complexa = true ∧ 15 < dias ∧ dias ≤ 25)

/-- Source: DL 398/1998 [anexo] art. 60 n.os 4, 5, 6, 7 (vigor 1900-01-01). The hearing was regular: period fixed by registered letter to the tax domicile, draft decision and its reasons communicated, valid period, and new elements raised by the taxpayer (if any) dealt with in the reasons of the decision. -/
def audicaoRegular (cartaRegistadaDomicilioFiscal projetoComunicado fundamentacaoComunicada complexa : Bool)
    (dias : Nat) (elementosNovos tidosEmConta : Bool) : Prop :=
  cartaRegistadaDomicilioFiscal = true ∧ projetoComunicado = true ∧ fundamentacaoComunicada = true ∧
  prazoAudicaoValido complexa dias ∧ (elementosNovos = true → tidosEmConta = true)

theorem opn_weekend (C : Cal) (z : Nat) (h : 5 ≤ wd z) : C.opn z = false := by
  have : ¬ wd z < 5 := by omega
  simp [Cal.opn, Cal.biz, this]

/-- Counting the 15 days as the two weeks of 279.º d) CC never ends later, for any calendar, and ends on the same day
whenever the period starts to run from a Saturday or a Sunday (`z`: some open day in the following weeks). -/
theorem audicao_15_ou_14 (C : Cal) (s z : Nat) (h1 : s + 15 ≤ z) (h2 : z < s + 14 + W) (hz : C.opn z = true) :
    fimDias C s 14 ≤ fimDias C s 15 ∧ (5 ≤ wd s → fimDias C s 14 = fimDias C s 15) := by
  refine ⟨roll_mono _ (by omega), fun h => ?_⟩
  have h14 : C.opn (s + 14) = false := opn_weekend C _ (by unfold wd at *; omega)
  apply Nat.le_antisymm (roll_mono _ (by omega))
  have hle := firstFrom_le_of C.opn W (s + 14) z (by omega) hz
  rcases firstFrom_hit C.opn W (s + 14) with hh | hh
  · refine firstFrom_le_of C.opn W (s + 15) _ ?_ hh
    have hg := firstFrom_ge C.opn W (s + 14)
    have he : firstFrom C.opn W (s + 14) ≠ s + 14 := fun he => by rw [he, h14] at hh; cases hh
    show s + 15 ≤ firstFrom C.opn W (s + 14)
    omega
  · omega

/-! ## Artigo 61.º: competence -/

structure Remessa61 where
  /-- Last hour (hours counted on the scale of the input) for sending the file. -/
  limiteHora : Nat
  /-- Day on which the request counts as filed. -/
  apresentadoEm : Nat
  /-- The interested party must be notified of the transfer. -/
  notificarInteressado : Bool

/-- Source: DL 398/1998 [anexo] art. 61 n.os 2, 3 (vigor 2012-01-01). A body without competence (by matter or territory) must send the file to the competent one within 48 hours of the declaration of incompetence; the request counts as filed on the day of its first registration; the interested party is notified. -/
def remessa61 (horaDeclaracao diaPrimeiroRegisto : Nat) : Remessa61 :=
  ⟨horaDeclaracao + 48, diaPrimeiroRegisto, true⟩

inductive Arguente61 | administracao | interessado
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 61 n.º 1 (vigor 2012-01-01). Who raises incompetence: the administration must, of its own motion (`true`); the interested parties may (`false`). -/
def Arguente61.obrigado : Arguente61 → Bool
  | .administracao => true
  | .interessado => false

inductive Orgao61
  | doDomicilioDoSujeito | doDomicilioDoRepresentanteLegal | servicoFinancasLisboa3
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 61 n.os 4, 5 (vigor 2012-01-01). Competent body in case of doubt: tax domicile of the taxpayer, else of the legal representative; non-residents without permanent establishment and without tax representative: Serviço de Finanças de Lisboa 3. `none`: the article gives no answer. -/
def orgaoCompetente (residente estabelecimentoEstavel representanteFiscal : Bool)
    (temDomicilioFiscal representanteLegalComDomicilio : Bool) : Option Orgao61 :=
  if !residente && !estabelecimentoEstavel && !representanteFiscal then some .servicoFinancasLisboa3
  else if temDomicilioFiscal then some .doDomicilioDoSujeito
  else if representanteLegalComDomicilio then some .doDomicilioDoRepresentanteLegal
  else none

/-! ## Artigo 63.º: inspection -/

/-- What is known about an external inspection of a taxpayer already subject to an earlier external one. -/
structure NovaInspecao63 where
  mesmoSujeito : Bool
  mesmoImposto : Bool
  mesmoPeriodo : Bool
  /-- Reasoned decision based on new facts, by the head of the service. -/
  decisaoDirigenteMaximoFactosNovos : Bool
  /-- It aims only at consultation, collection of documents or elements, or confirmation of the conditions of
  rights the taxpayer invokes before the administration. -/
  apenasConsultaRecolhaOuConfirmacao : Bool
  /-- It is directed at a third party with whom the taxpayer has economic relations. -/
  dirigidaATerceiro : Bool

/-- Source: DL 398/1998 [anexo] art. 63 n.º 4 (vigor 2023-01-01). Whether another external procedure is allowed: for the same taxpayer, tax and period only with a reasoned decision of the head of the service based on new facts, except mere consultation, collection or confirmation; inspections of third parties are not affected. -/
def NovaInspecao63.admitida (n : NovaInspecao63) : Bool :=
  !(n.mesmoSujeito && n.mesmoImposto && n.mesmoPeriodo) || n.decisaoDirigenteMaximoFactosNovos ||
    n.apenasConsultaRecolhaOuConfirmacao || n.dirigidaATerceiro

/-- What a measure of n.º 1 involves. -/
inductive Implicacao63
  | habitacaoDoContribuinte
  /-- Professional secrecy or another legally regulated duty of secrecy, other than the next two. -/
  | segredoProfissionalOuOutroSigilo
  | sigiloBancario
  | sigiloContratoDeSeguro
  | vidaIntima
  | direitosDePersonalidadeOuLiberdades
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 63 n.º 5 (vigor 2023-01-01). When refusing to cooperate is legitimate: the home, professional or other secrecy (not bank or insurance-contract secrecy, dealt with under n.º 3), intimate life, personality rights and other rights and freedoms. -/
def recusaLegitima : Implicacao63 → Bool
  | .habitacaoDoContribuinte | .segredoProfissionalOuOutroSigilo | .vidaIntima
  | .direitosDePersonalidadeOuLiberdades => true
  | .sigiloBancario | .sigiloContratoDeSeguro | .nenhuma => false

/-- Source: DL 398/1998 [anexo] art. 63 n.os 2, 3, 6 (vigor 2023-01-01). Whether the measure may go ahead: protected professional or other secrecy always needs judicial authorization; on the other grounds of n.º 5 the court of the district must authorize if the taxpayer objects; bank and insurance secrecy follow 63.º-A to 63.º-C (`regime63AaC`: their conditions are met). -/
def diligenciaRealizavel (i : Implicacao63) (oposicao autorizacaoJudicial regime63AaC : Bool) : Bool :=
  match i with
  | .segredoProfissionalOuOutroSigilo => autorizacaoJudicial
  | .sigiloBancario | .sigiloContratoDeSeguro => regime63AaC
  | .habitacaoDoContribuinte | .vidaIntima | .direitosDePersonalidadeOuLiberdades =>
      !oposicao || autorizacaoJudicial
  | .nenhuma => true

/-- Source: DL 398/1998 [anexo] art. 63 n.º 7 (vigor 2023-01-01). Documents that must accompany the notification of the credit institution or other entity: copy of the reasoned decision; where the taxpayer, relatives or related third parties must be heard first, also a copy of the notice for that hearing. -/
def notificacaoInstruida (audicaoPreviaObrigatoria copiaDecisao copiaNotificacaoAudicao : Bool) : Bool :=
  copiaDecisao && (!audicaoPreviaObrigatoria || copiaNotificacaoAudicao)

/-- Source: DL 398/1998 [anexo] art. 63 n.º 8 (vigor 2023-01-01). Last day for credit institutions, financial companies and other entities to comply: 10 business days, counted here from the notification of n.º 7. -/
def limiteResposta63 (C : Cal) (notificacao : Nat) : Nat := addC C.biz notificacao 10

/-! ## Artigo 63.º-D: clearly more favourable tax regimes -/

/-- Facts about a jurisdiction at the time of the operation. -/
structure Jurisdicao63D where
  /-- On the list approved by portaria. -/
  naLista : Bool
  /-- Rate of a tax identical or similar to IRC; `none` if there is no such tax. -/
  taxa : Option Rate
  estadoMembroUE : Bool
  estadoMembroEEE : Bool
  /-- Bound to administrative cooperation in tax matters equivalent to that of the EU. -/
  cooperacaoEquivalente : Bool

/-- Source: DL 398/1998 [anexo] art. 63-D n.º 2 a), n.º 5 (vigor 2018-01-01). No tax identical or similar to IRC, or a rate below 60 % of the rate of 87.º n.º 1 CIRC (`taxaIRC`). -/
def semImpostoOuTaxaBaixa (taxaIRC : Rate) : Option Rate → Bool
  | none => true
  | some t => decide (100 * t < 60 * taxaIRC)

/-- Source: DL 398/1998 [anexo] art. 63-D n.º 2 (vigor 2018-01-01). Criteria that the opinion and the list must consider, not exhaustive: a) tax or rate; b) rules on the tax base that diverge significantly from international standards; c) special regimes that reduce tax substantially; d) no effective access to or exchange of information. Whether any of them is met. -/
def algumCriterio63D (taxaIRC : Rate) (j : Jurisdicao63D)
    (baseDivergente regimesEspeciais semTrocaDeInformacoes : Bool) : Bool :=
  semImpostoOuTaxaBaixa taxaIRC j.taxa || baseDivergente || regimesEspeciais || semTrocaDeInformacoes

/-- Source: DL 398/1998 [anexo] art. 63-D n.os 1, 5, 6 (vigor 2018-01-01). Whether the jurisdiction counts as clearly more favourable for a rule: listed, or, if not listed, no tax or low rate, and the rule refers expressly to n.º 5 and there are special relations (63.º n.º 4 a) to g) CIRC); n.º 5 does not apply to EU States, nor to EEA States with equivalent cooperation. -/
def regimeMaisFavoravel (taxaIRC : Rate) (j : Jurisdicao63D) (remissaoExpressa relacoesEspeciais : Bool) : Bool :=
  j.naLista ||
    (semImpostoOuTaxaBaixa taxaIRC j.taxa && remissaoExpressa && relacoesEspeciais &&
      !(j.estadoMembroUE || (j.estadoMembroEEE && j.cooperacaoEquivalente)))

/-- Source: DL 398/1998 [anexo] art. 63-D n.º 4 (vigor 2018-01-01). Changes to the list have effect only for the future: whether a jurisdiction listed on `entrada` and removed on `saida` counts as listed for a fact on `facto`. -/
def listadaEm (entrada : Date) (saida : Option Date) (facto : Date) : Bool :=
  decide (entrada ≤ facto) && match saida with
    | none => true
    | some s => decide (facto < s)

/-- The threshold follows the Portuguese rate: when the IRC rate falls from `r` to `r'`, exactly the unlisted
jurisdictions with a rate from 60 % of `r'` up to 60 % of `r` leave n.º 5, without any change in their own law. -/
theorem descida_irc_liberta (r r' t : Rate) :
    (semImpostoOuTaxaBaixa r (some t) = true ∧ semImpostoOuTaxaBaixa r' (some t) = false) ↔
      60 * r' ≤ 100 * t ∧ 100 * t < 60 * r := by
  simp only [semImpostoOuTaxaBaixa, decide_eq_true_eq, decide_eq_false_iff_not, Rate] at *
  omega

/-- General IRC rate of 87.º n.º 1 CIRC for tax periods starting in year `ano` from 2026 on (3.º Lei 64/2025): 19 % in
2026, 18 % in 2027, 17 % from 2028. -/
def taxaIRCPeriodo (ano : Nat) : Rate :=
  if ano ≤ 2026 then 19000 else if ano = 2027 then 18000 else 17000

/-- The 17 % now printed in 87.º n.º 1 CIRC applies only to periods starting in 2028 or later. If 63-D is read with the
rate in force for each period, the threshold moves from 11,4 % (2026) to 10,8 % (2027) and 10,2 % (2028). -/
theorem limiar_por_ano (t : Rate) :
    (semImpostoOuTaxaBaixa (taxaIRCPeriodo 2026) (some t) = true ↔ t < 11400) ∧
    (semImpostoOuTaxaBaixa (taxaIRCPeriodo 2027) (some t) = true ↔ t < 10800) ∧
    (semImpostoOuTaxaBaixa (taxaIRCPeriodo 2028) (some t) = true ↔ t < 10200) := by
  simp [semImpostoOuTaxaBaixa, taxaIRCPeriodo, Rate] at *
  omega

/-- N.º 6 protects EU States only from n.º 5: an EU State put on the list is covered, whatever its rate. -/
theorem ue_na_lista (taxaIRC : Rate) (j : Jurisdicao63D) (h : j.estadoMembroUE = true) (a b : Bool) :
    regimeMaisFavoravel taxaIRC j a b = j.naLista := by
  simp [regimeMaisFavoravel, h]

/-! ## Artigo 67.º: right to information -/

inductive Informacao67
  /-- Stage of the procedure and expected date of conclusion. -/
  | faseEDataPrevisivel
  /-- Existence and content of denunciations and identity of their author. -/
  | denuncia (dolosa confirmada : Bool)
  /-- The taxpayer's own specific tax situation. -/
  | situacaoTributaria (propria : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 398/1998 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Information the taxpayer is entitled to. -/
def Informacao67.devida : Informacao67 → Bool
  | .faseEDataPrevisivel => true
  | .denuncia dolosa confirmada => dolosa && !confirmada
  | .situacaoTributaria propria => propria

/-- Source: DL 398/1998 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Last day for giving the information: 10 days from a written request; `none`: no period for other requests, or nothing due. -/
def limiteInformacao (C : Cal) (i : Informacao67) (porEscrito : Bool) (pedido : Nat) : Option Nat :=
  if i.devida && porEscrito then some (fimDias C pedido 10) else none

/-! ## Artigo 68.º-A: general guidelines -/

/-- Source: DL 398/1998 [anexo] art. 68-A n.os 1, 2 (vigor 2021-02-27). Whether a general guideline can be invoked against the party: always against the administration, whatever its form; not against a taxpayer who acted on a plausible and good-faith interpretation if the guideline was not yet in force at the taxable event. -/
def orientacaoInvocavel (contraAdministracao interpretacaoPlausivelBoaFe : Bool) (vigencia facto : Date) : Bool :=
  contraAdministracao || !(interpretacaoPlausivelBoaFe && decide (facto < vigencia))

/-- Source: DL 398/1998 [anexo] art. 68-A n.º 3 (vigor 2021-02-27). Duty to convert binding rulings or other answers into a circular: relevant question of law, decided in the same sense in three requests, or foreseeably so. -/
def deveConverterEmCircular (questaoDeDireitoRelevante : Bool) (pedidosNoMesmoSentido : Nat) (previsivel : Bool) : Bool :=
  questaoDeDireitoRelevante && (decide (3 ≤ pedidosNoMesmoSentido) || previsivel)

/-- Source: DL 398/1998 [anexo] art. 68-A n.º 4 c) (vigor 2021-02-27). Repeated case law of the higher courts: five final decisions in the same sense and no greater number of final decisions in the opposite sense. -/
def jurisprudenciaReiterada (noMesmoSentido emSentidoContrario : Nat) : Bool :=
  decide (5 ≤ noMesmoSentido) && decide (emSentidoContrario ≤ noMesmoSentido)

/-- Source: DL 398/1998 [anexo] art. 68-A n.º 4 (vigor 2021-02-27). Duty to review a guideline: matter decided by a higher court in a summary decision (656.º CPC), judgment of the Supremo Tribunal Administrativo unifying case law, or repeated case law. -/
def deveRever (decisaoSumaria acordaoUniformizacao : Bool) (noMesmoSentido emSentidoContrario : Nat) : Bool :=
  decisaoSumaria || acordaoUniformizacao || jurisprudenciaReiterada noMesmoSentido emSentidoContrario

/-- Case law can be "reiterada" in both senses at once, exactly when the higher courts are evenly split with at least
five final decisions on each side; the duty to review then arises whichever side the guideline takes. -/
theorem reiterada_nos_dois_sentidos (a b : Nat) :
    (jurisprudenciaReiterada a b = true ∧ jurisprudenciaReiterada b a = true) ↔ a = b ∧ 5 ≤ a := by
  simp [jurisprudenciaReiterada]; omega

/-! ## Artigo 89.º: activity indicators below normal -/

/-- Source: DL 398/1998 [anexo] art. 89 n.os 1, 2 (vigor 1999-01-01). Whether indirect methods may be applied in year `i` because the taxable matter `mt` is below that given by the objective indicators: the Minister of Finance has defined them (`indicadores`), the deviation is that of 87.º n.º 1 c), the return gives no justifying reasons, and on the date of application more than three years have passed since the activity began. -/
def metodosIndiretos89 (mt : Nat → Int) (indicadores : Option (Nat → Int)) (i : Nat)
    (razoesNaDeclaracao : Bool) (inicioAtividade aplicacao : Date) : Bool :=
  match indicadores with
  | none => false
  | some ind => Law.Fiscal.CIVA_LGT.art87c mt ind i && !razoesNaDeclaracao &&
      decide (addYears inicioAtividade 3 < aplicacao)

/-! ## Artigo 100.º: effects of a decision in favour of the taxpayer -/

inductive Decisao100
  | reclamacaoOuRecursoAdministrativo
  | processoJudicial
  deriving DecidableEq, Repr

/-- What the administration must do; `juros`: indemnity interest is included when the legal conditions hold. -/
structure Reconstituicao100 where
  plenaReconstituicao : Bool
  juros : Bool
  /-- Last day, when n.º 2 fixes one. -/
  limite : Option Nat

/-- Source: DL 398/1998 [anexo] art. 100 n.os 1, 2 (vigor 2021-02-27). A total or partial decision for the taxpayer obliges the administration to restore fully the situation without the illegality, with indemnity interest where the law provides it; in the tax procedure within 60 days of `inicio` (the article does not name the event). -/
def reconstituicao (C : Cal) (d : Decisao100) (procedencia condicoesJuros : Bool) (inicio : Nat) : Reconstituicao100 :=
  if procedencia then
    ⟨true, condicoesJuros, if d = .reclamacaoOuRecursoAdministrativo then some (fimDias C inicio 60) else none⟩
  else ⟨false, false, none⟩

/-- Source: DL 433/1999 [anexo] art. 61 n.º 3 (vigor 1900-01-01). Last day for assessing and paying indemnity interest recognised in a decision of the administration: 90 days from the decision. -/
def limiteJurosCPPT (C : Cal) (decisao : Nat) : Nat := fimDias C decisao 90

/-- FINDING (depends on the readings in the header). "plena reconstituição …, compreendendo o pagamento de juros indemnizatórios" (100.º n.º 1) "deve ser
executada no prazo de 60 dias" (n.º 2), but 61.º n.º 3 CPPT says that the same interest is paid "no prazo de 90 dias". If
both run from the decision, interest paid from the day after the first limit to the second is late under the LGT
and in time under the CPPT. `z`: some open day between the two limits. -/
theorem juros_60_ou_90 (C : Cal) (decisao z : Nat) (h1 : decisao + 60 ≤ z) (h2 : z < decisao + 90)
    (hz : C.opn z = true) :
    ∃ l, (reconstituicao C .reclamacaoOuRecursoAdministrativo true true decisao).limite = some l ∧
      l < limiteJurosCPPT C decisao := by
  refine ⟨fimDias C decisao 60, by simp [reconstituicao], ?_⟩
  have a : fimDias C decisao 60 ≤ z := firstFrom_le_of C.opn W _ z h1 hz
  have b : decisao + 90 ≤ limiteJurosCPPT C decisao := roll_ge _ _
  omega

end Law.Acts.DL_398_1998.P001
