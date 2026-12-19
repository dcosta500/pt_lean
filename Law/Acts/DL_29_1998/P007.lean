import Law.Common

/-!
# Decreto-Lei n.º 29/98 — Regulamento das Custas dos Processos Tributários — batch 007

## Articles formalized
Decreto: art. 1 (electronic-certificate surcharge 1/13 UC, exemption only if the legal provision is cited,
77 % / 23 % split of verba 4 revenue), 3 (n.º 1 documented advance of encargos; n.º 2 return of the abono),
4 (destination of revenue to the DGCI; 75 % reimbursement to the Brigada Fiscal), 6 (paper and cadernetas:
1/150 and 1/100 UC).
Anexo (Regulamento): art. 5 (valor atendível in impugnação), 9 (taxa de justiça: table input, half-UC floor of the
table, cap at the quantia exequenda, payer in the claims procedure), 10 (appeals: 1 – 20 UC), 12 (reduction to
one quarter), 13 (incidents: ½ – 10 UC), 14 (reductions to one third / three quarters by stage), 16 (initial
taxa: a quarter of the final, at least ½ UC; ½ UC if indeterminable), 17 (10 days; exemption in the claims
procedure), 18 (late payment: 5 days + surcharge 1 – 5 UC, fine 3× – 10× capped at 20 UC; claims procedure:
3 days, exclusion), 18-A (refund within six months), 20 (encargos; sheet formula; 2 UC internet; cap in
execution; reimbursement by the external creditor).
Triaged: decreto art. 2 (reference-only).

## Modelling choices and readings
* Money in cents (`Cents`); the UC is a parameter `uc`. Fractions of UC use integer division (truncation):
  the statute does not say how to round. Art. 20 n.º 2 is computed exactly in eighths of UC.
* The taxa de justiça table (art. 9 n.º 1) and the art. 1 emolument table are "ver tabela no documento
  original": the table value is an input. Art. 6 2) b) (cadastral cadernetas) is likewise missing; only the
  printed items are encoded.
* Days are calendar days via `Date.addDays`, the triggering day excluded. The statute does not say how its
  periods are counted (no suspension in judicial holidays is modelled). "Seis meses" (art. 18-A) uses a local
  month addition clamping the day to the end of the month.
* Art. 9: n.º 1 begins "Sem prejuízo do disposto no n.º 3": the execution cap prevails over the table, so in
  execution the taxa can be below the half-UC table floor of n.º 2 (`exec_cap_below_floor`). Note, not a
  finding: n.º 2 constrains the table itself and n.º 1 gives n.º 3 priority.
* Art. 14: a desistência before the Fazenda Pública position (n.º 1 a)) is also "antes do julgamento" (n.º 2 a))
  whenever the cutoff precedes the judgment (`impugnacao_cases_overlap`). The more specific and favourable
  n.º 1 a) (one third) is applied first. Note, not a finding. "Salvo o disposto na alínea i) do artigo 3.º" is
  a Bool input (that article is outside the batch and was not read).
* Art. 12 e) "sem prejuízo do disposto no artigo seguinte": incidents listed in art. 13 get the judge-fixed
  ½ – 10 UC frame instead of the one-quarter reduction.
* Art. 16 n.º 1 uses the final taxa as an input. Since the final taxa can end below ½ UC (execution cap,
  reductions), the initial taxa can exceed the final one (`initial_can_exceed_final`): note (the excess is a
  matter for the final account, not regulated here).
* Art. 18 n.º 2: "entre o triplo e o décuplo das quantias em dívida, com o limite de 20 UC". Read literally the
  frame is empty as soon as three times the debt exceeds 20 UC (`fine_frame_empty`), which already happens with an
  initial taxa of 4 UC (`fine_frame_empty_example`). Read as an overriding cap, the fine is then 20 UC. Note, not
  a finding: "com o limite" reads naturally as an overriding cap.
* Art. 18 n.º 3: the surcharge in the claims procedure is "de igual montante" without the 1 – 5 UC bounds of n.º 1.
* Left out: decreto art. 3 n.º 3 (the DGCI to set up a fund within 180 days: a spent one-off obligation whose
  start date the text does not give); art. 18 n.º 5 (start of the CPPT remittance periods) is encoded only as the
  start date.
-/

namespace Law.Acts.DL_29_1998.P007
open Law

/-! ### Decreto, art. 1 -/

/-- Source: DL 29/1998 [decreto] art. 1 (vigor 2022-12-17). Surcharge of 1/13 UC per certificate requested
electronically (when authorised), on top of the table emoluments. -/
def electronicSurcharge (uc : Cents) (certs : Nat) (electronic authorised : Bool) : Cents :=
  if electronic && authorised then (certs : Int) * (uc / 13) else 0

/-- Source: DL 29/1998 [decreto] art. 1 (vigor 2022-12-17). An emolument exemption is considered only if the
request cites the legal provision granting it. -/
def exemptionConsidered (exemptByLaw provisionCited : Bool) : Bool := exemptByLaw && provisionCited

/-- Source: DL 29/1998 [decreto] art. 1 (vigor 2022-12-17). Verba 4 revenue split: 77 % to DGITA, 23 % to DGCI
(exact, units of 10⁻⁵ cent). -/
def verba4Split (rev : Cents) : Int × Int := (scaled rev 77000, scaled rev 23000)

theorem verba4_split_exhaustive (rev : Cents) :
    (verba4Split rev).1 + (verba4Split rev).2 = scaled rev 100000 := by
  simp [verba4Split, scaled]; omega

/-! ### Decreto, art. 3 -/

/-- Source: DL 29/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The DGCI advances the art. 20 encargos; the
expense is processed only if documented by a despacho of the judge or of the chefe da repartição de finanças. -/
def advanceProcessable (despachoJuiz despachoChefe : Bool) : Bool := despachoJuiz || despachoChefe

/-- Source: DL 29/1998 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The abono to the person in charge of a private
sale must be returned when the sale is annulled for a fact imputable to that person. -/
def abonoReturnable (saleAnnulled imputable : Bool) : Bool := saleAnnulled && imputable

/-! ### Decreto, art. 4 -/

inductive Beneficiary | dgci | other deriving DecidableEq, Repr

/-- Source: DL 29/1998 [decreto] art. 4 n.º 1 (vigor 2004-01-01). Revenue collected in the tax services (taxa,
emolumentos, reembolsos, actos avulsos) goes to the DGCI unless it concerns matters of the tax courts or a
contrary provision exists. -/
def revenueBeneficiary (courtMatter contraryProvision : Bool) : Beneficiary :=
  if courtMatter || contraryProvision then .other else .dgci

/-- Source: DL 29/1998 [decreto] art. 4 n.º 2 (vigor 2004-01-01). Reimbursement to the GNR Brigada Fiscal: 75 %
of its expenses and actos avulsos in the instruction of contra-ordenação cases where the law gives it
competence (exact, units of 10⁻⁵ cent). -/
def brigadaReimbursement (expenses : Cents) (competent : Bool) : Int :=
  if competent then scaled expenses 75000 else 0

/-! ### Decreto, art. 6 -/

/-- Source: DL 29/1998 [decreto] art. 6 (vigor 2012-01-01). Paper and cadernetas charged to the interested party:
1/150 UC per prédio of the matriz, 1/150 UC per lauda of other certificates, 1/100 UC per urban caderneta
(cadastral cadernetas: table missing). -/
def paperCharge (uc : Cents) (matrizPredios laudas urbanas : Nat) : Cents :=
  (matrizPredios : Int) * (uc / 150) + (laudas : Int) * (uc / 150) + (urbanas : Int) * (uc / 100)

/-! ### Anexo, art. 5 -/

inductive ImpugnationObject
  | liquidation (annulmentSought : Cents)
  | patrimonialValue (contested : Cents)
  | indeterminable (fixedByJudge : Cents)

/-- Source: DL 29/1998 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Value of one impugnação for costs. -/
def impugnationValue : ImpugnationObject → Cents
  | .liquidation a => a
  | .patrimonialValue v => v
  | .indeterminable f => f

/-- Source: DL 29/1998 [anexo] art. 5 n.º 1 c) (vigor 1900-01-01). The value fixed for an indeterminable act must
lie between 1 UC and 50 UC. -/
def indeterminableValueOk (uc f : Cents) : Prop := uc ≤ f ∧ f ≤ 50 * uc

/-- Source: DL 29/1998 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Joined impugnações: the sum of the claims. -/
def joinedValue (objs : List ImpugnationObject) : Cents := (objs.map impugnationValue).foldr (· + ·) 0

/-! ### Anexo, art. 9 -/

/-- Source: DL 29/1998 [anexo] art. 9 n.º 2 (vigor 2012-01-01). The minimum taxa in the table may not be below
half of 1 UC. -/
def tableFloorOk (uc tableMin : Cents) : Prop := uc / 2 ≤ tableMin

/-- Source: DL 29/1998 [anexo] art. 9 n.º 1 n.º 3 (vigor 2012-01-01). Taxa de justiça in the 1st instance and
tax offices: the table value on the valor atendível, capped in execução fiscal at the quantia exequenda. -/
def taxaJustica (tableValue : Cents) (execution : Bool) (quantiaExequenda : Cents) : Cents :=
  if execution then min tableValue quantiaExequenda else tableValue

/-- In execution, the cap can take the taxa below the half-UC table floor (n.º 1 gives n.º 3 priority). -/
theorem exec_cap_below_floor (uc tv qe : Cents) (hfl : tableFloorOk uc tv) (hq : qe < uc / 2) :
    taxaJustica tv true qe < uc / 2 := by
  unfold tableFloorOk at hfl; unfold Cents at *; simp only [taxaJustica, if_true]; omega

inductive Payer | parties | reclaimingCreditors deriving DecidableEq, Repr

/-- Source: DL 29/1998 [anexo] art. 9 n.º 4 (vigor 2012-01-01). In the verification and ranking of claims in
execução fiscal an initial taxa (per the table) is due by the reclaiming creditor(s). -/
def initialTaxaPayer (claimsProcedure : Bool) : Payer :=
  if claimsProcedure then .reclaimingCreditors else .parties

/-! ### Anexo, art. 10 and 13 -/

/-- Source: DL 29/1998 [anexo] art. 10 (vigor 1900-01-01). Taxa in judicial appeals (n.º 2: including appeals
from 1st-instance decisions in the art. 1 n.º 2 processes), fixed by the judge between 1 UC and 20 UC. -/
def appealTaxaOk (uc f : Cents) (judicialAppeal fromArt1n2Process : Bool) : Prop :=
  (judicialAppeal || fromArt1n2Process) = true → uc ≤ f ∧ f ≤ 20 * uc

/-- Source: DL 29/1998 [anexo] art. 13 (vigor 1900-01-01). Taxa in the listed incidental questions (and others of
indeterminable economic utility): fixed between half of 1 UC and 10 UC. -/
def incidentTaxaOk (uc f : Cents) : Prop := uc / 2 ≤ f ∧ f ≤ 10 * uc

/-! ### Anexo, art. 12 -/

inductive Proceeding
  | assistencia | anulacaoVenda | accaoCautelar | concursoCredores
  | otherIncident            -- art. 12 e), not one of the art. 13 cases
  | art13Incident            -- the questions listed in art. 13
  | principal

/-- Source: DL 29/1998 [anexo] art. 12 (vigor 1900-01-01). Proceedings whose taxa is reduced to one quarter;
art. 13 incidents are excluded ("sem prejuízo do disposto no artigo seguinte"). -/
def quarterReduced : Proceeding → Bool
  | .assistencia | .anulacaoVenda | .accaoCautelar | .concursoCredores | .otherIncident => true
  | _ => false

/-- Source: DL 29/1998 [anexo] art. 12 (vigor 1900-01-01). Taxa after the art. 12 reduction (art. 13 incidents are
handled by `incidentTaxaOk`). -/
def taxaAfterArt12 (p : Proceeding) (t : Cents) : Cents := if quarterReduced p then t / 4 else t

/-! ### Anexo, art. 14 -/

/-- Inputs for the impugnação stage reduction. Days are day numbers. -/
structure ImpugnacaoEnd where
  petitionRejected : Bool
  desistDay : Option Nat
  fpPositionDay : Option Nat   -- day the Fazenda Pública position was presented, if it was
  fpDeadlineEnd : Nat          -- end of the period for that position
  judgmentDay : Nat
  art3iException : Bool        -- "salvo o disposto na alínea i) do artigo 3.º"

/-- Cutoff of n.º 1 a): the presentation of the FP position or, failing it, the end of its period. -/
def ImpugnacaoEnd.cutoff (e : ImpugnacaoEnd) : Nat := e.fpPositionDay.getD e.fpDeadlineEnd

/-- Source: DL 29/1998 [anexo] art. 14 n.º 1 a) (vigor 2016-07-02). One third: petition not received or
desistência before the FP position (or before the end of its period), save art. 3 i). -/
def impThird (e : ImpugnacaoEnd) : Bool :=
  !e.art3iException && (e.petitionRejected || match e.desistDay with
    | some d => decide (d < e.cutoff)
    | none => false)

/-- Source: DL 29/1998 [anexo] art. 14 n.º 2 a) (vigor 2016-07-02). Three quarters: desistência before judgment. -/
def impThreeQuarters (e : ImpugnacaoEnd) : Bool :=
  match e.desistDay with
  | some d => decide (d < e.judgmentDay)
  | none => false

/-- Source: DL 29/1998 [anexo] art. 14 n.º 1 a) n.º 2 a) (vigor 2016-07-02). Reduced impugnação taxa; the more
specific one-third case is applied first. -/
def impugnacaoTaxa (e : ImpugnacaoEnd) (t : Cents) : Cents :=
  if impThird e then t / 3 else if impThreeQuarters e then 3 * t / 4 else t

/-- Every early desistência (n.º 1 a)) also falls under n.º 2 a) when the cutoff precedes judgment. -/
theorem impugnacao_cases_overlap (e : ImpugnacaoEnd) (d : Nat) (hd : e.desistDay = some d)
    (hc : e.cutoff ≤ e.judgmentDay) (h : d < e.cutoff) : impThreeQuarters e = true := by
  simp [impThreeQuarters, hd]; omega

/-- Source: DL 29/1998 [anexo] art. 14 n.º 1 b) n.º 2 c) (vigor 2016-07-02). Execution: one third if paid within
30 days after citação; three quarters if paid in instalments with the plan punctually and fully complied. -/
def executionTaxa (citacao : Nat) (paidDay : Option Nat) (instalmentsComplied : Bool) (t : Cents) : Cents :=
  match paidDay with
  | some p => if p ≤ citacao + 30 then t / 3 else if instalmentsComplied then 3 * t / 4 else t
  | none => if instalmentsComplied then 3 * t / 4 else t

theorem impugnacaoTaxa_le (e : ImpugnacaoEnd) (t : Cents) (h : 0 ≤ t) : impugnacaoTaxa e t ≤ t := by
  unfold Cents at *; unfold impugnacaoTaxa; split
  · omega
  · split <;> omega

/-! ### Anexo, art. 16 -/

/-- Source: DL 29/1998 [anexo] art. 16 (vigor 1900-01-01). Initial taxa: a quarter of the final taxa, but not
below half of 1 UC; half of 1 UC when the value is indeterminable. -/
def initialTaxa (uc finalTaxa : Cents) (indeterminable : Bool) : Cents :=
  if indeterminable then uc / 2 else max (finalTaxa / 4) (uc / 2)

/-- With a final taxa below half a UC (e.g. execution cap), the initial taxa exceeds the final one. -/
theorem initial_can_exceed_final (uc ft : Cents) (h : ft < uc / 2) (ind : Bool) :
    ft < initialTaxa uc ft ind := by
  unfold Cents at *; unfold initialTaxa; split <;> omega

/-! ### Anexo, art. 17 – 18-A -/

/-- Source: DL 29/1998 [anexo] art. 17 n.º 1 (vigor 2016-07-02). The initial taxa is paid within 10 days of the
presentation of the petition. -/
def initialDeadline (petition : Date) : Date := petition.addDays 10

/-- Source: DL 29/1998 [anexo] art. 17 n.º 2 (vigor 2016-07-02). Exemption in the claims procedure only if its
legal grounds are invoked in the claim and the supporting proofs are attached. -/
def claimsExemption (grounds invoked proofsAttached : Bool) : Bool := grounds && invoked && proofsAttached

/-- Source: DL 29/1998 [anexo] art. 18 n.º 1 (vigor 2016-07-02). Surcharge for late payment: equal to the omitted
taxa, but between 1 UC and 5 UC. -/
def lateSurcharge (uc omitted : Cents) : Cents := max uc (min omitted (5 * uc))

/-- Source: DL 29/1998 [anexo] art. 18 n.º 1 (vigor 2016-07-02). Notified party pays within five days. -/
def lateDeadline (notification : Date) : Date := notification.addDays 5

/-- Source: DL 29/1998 [anexo] art. 18 n.º 2 (vigor 2016-07-02). Literal fine frame if the n.º 1 sums are not paid:
between 3× and 10× the sums owed, limited to 20 UC. -/
def fineOk (uc owed f : Cents) : Prop := 3 * owed ≤ f ∧ f ≤ 10 * owed ∧ f ≤ 20 * uc

/-- Source: DL 29/1998 [anexo] art. 18 n.º 2 (vigor 2016-07-02). Fine range under the reading where the 20 UC
limit overrides the multiple: (min, max). -/
def fineRangeCapped (uc owed : Cents) : Cents × Cents := (min (3 * owed) (20 * uc), min (10 * owed) (20 * uc))

theorem fine_frame_empty (uc owed f : Cents) (h : 20 * uc < 3 * owed) : ¬ fineOk uc owed f := by
  unfold fineOk; unfold Cents at *; omega

/-- An initial taxa of 4 UC (owed: 4 UC + 4 UC surcharge = 8 UC) already empties the literal frame. -/
theorem fine_frame_empty_example (uc f : Cents) (hu : 0 < uc) :
    ¬ fineOk uc (4 * uc + lateSurcharge uc (4 * uc)) f := by
  apply fine_frame_empty
  unfold Cents at *; simp only [lateSurcharge]; omega

/-- Source: DL 29/1998 [anexo] art. 18 n.º 3 n.º 4 (vigor 2016-07-02). Claims procedure: spontaneous payment of the
omitted taxa plus an equal surcharge within three days after the art. 17 n.º 1 term; otherwise the claimant is
excluded (the claim counts as not lodged). -/
def claimantExcluded (petition : Date) (omitted paid : Cents) (paidOn : Option Date) : Bool :=
  match paidOn with
  | some d => !(decide (d ≤ (initialDeadline petition).addDays 3) && decide (2 * omitted ≤ paid))
  | none => true

/-- Source: DL 29/1998 [anexo] art. 18 n.º 5 (vigor 2016-07-02). Start of the CPPT remittance periods: the end of
the art. 17 term or, where there was a notification under n.º 1, the end of that term. -/
def remittanceStart (petition : Date) (notification : Option Date) : Date :=
  match notification with
  | some n => lateDeadline n
  | none => initialDeadline petition

/-- Adds `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 29/1998 [anexo] art. 18-A (vigor 2013-01-01). The unused initial taxa is refunded if requested
within six months of the issue of the document (with the original); otherwise it reverts to the tax
administration. -/
def refundDue (issued request : Date) (originalDelivered unused : Bool) : Bool :=
  unused && originalDelivered && decide (request ≤ addMonths issued 6)

example : addMonths ⟨2024, 8, 31⟩ 6 = ⟨2025, 2, 28⟩ := by decide

/-! ### Anexo, art. 20 -/

/-- Source: DL 29/1998 [anexo] art. 20 n.º 1 (vigor 2016-07-02). Encargos included in costs: a) DGCI advances,
b) payments by other entities, c) remuneration of incidental intervenors, d) transport and allowances,
e)–f) postal/telecom and recording media (these last computed under n.º 2). -/
structure Encargos where
  dgciAdvances : Cents
  otherEntities : Cents
  intervenors : Cents
  transport : Cents

/-- Source: DL 29/1998 [anexo] art. 20 n.º 2 (vigor 2016-07-02). Paper, copies and expediente plus e) and f), in
eighths of UC: 6/8 UC for the first 50 sheets (or fraction), plus 1/8 UC per further 25 sheets or fraction. -/
def sheetsEighths (sheets : Nat) : Nat :=
  if sheets = 0 then 0 else 6 + (sheets - 50 + 24) / 25

/-- Source: DL 29/1998 [anexo] art. 20 n.º 2 n.º 4 (vigor 2016-07-02). The n.º 2 reimbursement in cents, capped in
execução fiscal at the expenses actually incurred. -/
def sheetsReimbursement (uc : Cents) (sheets : Nat) (execution : Bool) (actual : Cents) : Cents :=
  let r := uc * (sheetsEighths sheets : Int) / 8
  if execution then min r actual else r

/-- Source: DL 29/1998 [anexo] art. 20 n.º 3 (vigor 2016-07-02). Internet publicity of the sale: 2 UC. -/
def internetSaleFee (uc : Cents) (advertised : Bool) : Cents := if advertised then 2 * uc else 0

/-- Source: DL 29/1998 [anexo] art. 20 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 2016-07-02). Total encargos. -/
def totalEncargos (uc : Cents) (e : Encargos) (sheets : Nat) (execution : Bool) (actual : Cents)
    (advertised : Bool) : Cents :=
  e.dgciAdvances + e.otherEntities + e.intervenors + e.transport
    + sheetsReimbursement uc sheets execution actual + internetSaleFee uc advertised

/-- Source: DL 29/1998 [anexo] art. 20 n.º 5 (vigor 2016-07-02). When a debt to an external entity in execução
fiscal is annulled, that creditor reimburses the AT for the encargos of the execution. -/
def externalCreditorOwes (externalDebt annulled : Bool) (encargos : Cents) : Cents :=
  if externalDebt && annulled then encargos else 0

theorem sheetsEighths_mono (a b : Nat) (h : a ≤ b) : sheetsEighths a ≤ sheetsEighths b := by
  unfold sheetsEighths
  split <;> split <;> omega

/-- Flat 6/8 UC up to 50 sheets, then a cliff of 1/8 UC at sheet 51 (and every 25 sheets after). -/
theorem sheets_cliff : sheetsEighths 1 = 6 ∧ sheetsEighths 50 = 6 ∧ sheetsEighths 51 = 7
    ∧ sheetsEighths 75 = 7 ∧ sheetsEighths 76 = 8 := by decide

end Law.Acts.DL_29_1998.P007
