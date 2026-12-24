import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 139 to 203: capitalisation, treasury, guarantees, public debt, housing, security

## Articles formalized (Lei 2/2020 [decreto])
* 139 (FEFSS transfers, FNRE cap EUR 50 000 000, onerosity for IGFSS buildings), 142 (information exchange deadlines),
  145 (10 % unemployment-subsidy majoration), 158 (leasing commitments cap), 159 (treasury advances of EU funds:
  caps, compensation, settlement by end of 2021), 160 (treasury unity: scope, exceptions, sanctions),
  161 (ceilings for State guarantees), 162 and 163 (carry-over of chapter 60 and 70 balances), 166 (net direct debt
  increase of EUR 20 000 000 000 and what counts), 168 (IHRU loans), 168-A and 168-B (rent moratorium, loans,
  shopping-centre rents, claim for support), 170 (borrowing authorisation formula, 50 years), 171 (currency exposure 15 %),
  172 (floating debt EUR 25 000 000 000), 174 (debt management, extra EUR 1 000 000 000), 183 and 184 (validity of
  residence permit and refugee travel document in 2020), 193 (Polícia Judiciária recruitment), 197 (fire-brigade transfers
  between prior year and +5,43 %), 197-A (emergency support split 50/25/25), 202 (extension to 31 December 2020),
  203 (fuel-management network in 2020: deadlines, doubled fines, substitution by municipalities, FEF retention, credit line).

## Modelling choices and readings
* Money is `Cents` (EUR amounts are `eur n`); percentages are plain `Nat` percent unless the statute needs finer grain
  (art. 197 uses milli-percent, 5,43 % = 5430). Rounding is always down to the cent; the statute is silent.
* "Até <data>" deadlines are read as inclusive: the date named is the last valid day. For an act, an
  end on a Sunday or holiday passes to the next working day (Código Civil, art. 279 e), `fimDoPrazo`
  and `passaFim`).
* Art. 139 n.º 1: only a positive annual balance is transferred (a deficit is not a transfer); the alienation receipts are
  always transferred.
* Art. 142 n.º 3: "até 60 dias após o prazo de entrega" is the IRS filing deadline plus 60 days; "até ao final do segundo mês
  seguinte" to a change is the last day of the month two months after the month of the change.
* Art. 145: the majoration of n.º 1 a) requires that the person is a holder, the partner is also a holder and there are
  children; n.º 3 keeps the majoration of the remaining holder only if it had it before (the text
  says "mantém-se"), without asking again for the children. «Neste último caso» is read as the
  subsídio de desemprego only: a partner who stops holding the subsídio por cessação de atividade
  needs no more than that.
  The agregado monoparental concept (external decree-law) is an input. The majoration is 10 % of the daily amount.
* Art. 159 n.º 3: the compensation between the two ceilings is an authorised, signed transfer; nothing in the text bounds it
  except that neither ceiling can become negative, which we require. Art. 159 n.º 11: "ano económico a que se reportam"
  is the calendar year of the operation.
* Art. 160: the exclusions of n.º 3 and the dispensation of n.º 5 are read as applying to every entity subject to the principle,
  including those of n.º 4 (which apply it "nos termos do n.º 1"). The retention of n.º 8 b) is capped at one twelfth of the
  budget allocation or transfer after taking out personnel expenses (the other reading, one twelfth minus personnel
  expenses, is not used). "Segundo mês seguinte" is the month two months after the one of the verification.
* Art. 161: n.º 3 BEI guarantees count inside the n.º 1 ceiling (the text says "enquadrando-se no limite fixado no n.º 1").
  Each other paragraph has its own, separate ceiling.
* Art. 163: 14 and 21 February 2021 are Sundays, so the ends pass to the 15th and the 22nd, the
  dates of art. 162. The other reading of n.º 1: «cujo pagamento seja realizável até 14 de fevereiro
  de 2021» is a requirement of the expense, not a period, and does not pass.
* Art. 166 n.º 2 and 3: only debt owed to creditors outside central government counts, and only of the two listed kinds.
* Art. 168-A n.º 2: "rendimento disponível restante do agregado desça, por essa razão, abaixo do IAS" is read as: the
  remaining disposable income (after the missed rent) is below the IAS, while it was not below it with the rent received.
  The IAS is a parameter.
* Art. 168-A n.º 5: before 25 July 2020, when the article entered into force, and after 31 December
  2020 the contractual rent is due (statute silent). `shoppingCentreRentDue` follows the text. The
  Acórdão do Tribunal Constitucional n.º 468/2022, in the note of the DRE, declared the n.º 5
  unconstitutional «com força obrigatória geral», «na medida em que determina [...] a isenção de
  pagamento da remuneração mensal fixa ou mínima devida pelos lojistas além de uma redução
  proporcional à redução da faturação mensal, até ao limite de 50/prct. do valor daquela», when the
  shop has a fall in monthly sales.
* Art. 168-B n.º 2: the 60 days are read as consecutive, and the end passes (Código Civil, art.
  279.º b) and e)). The Portaria 91/2020 counts that way the same 60 days of its art. 7 n.º 2; its
  art. 8 n.º 2 is only about the periods of the Portaria. The other reading: working days, by art.
  87 of the Código do Procedimento Administrativo.
* Art. 183: the two-year/three-year validity is read as applying to titles issued or renewed in 2020. When the issue day
  does not exist in the expiry year (29 February) the last day of that month is used.
* Art. 197-A: the three parts are shares of the emergency fund; part a) is proportional to the salary cost estimated at
  70 % of the global expense of each AHB, part c) to each AHB's running costs.
* Art. 203: the deadlines of n.º 1 and the doubling of fines apply only in 2020; 15 March and 31 May
  are Sundays and pass. The five days of n.º 3 to answer the municipality run in an administrative
  procedure: working days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`), and the
  substitution is possible only after the last one. The other reading: consecutive days.
  Incumprimento of a work exists only after its deadline has elapsed. The threshold of the Diretiva
  (n.º 10) and the base fine frames of the external decree-law are parameters.

* Art. 203 n.º 3, not a finding: the municipalities guarantee «todos os trabalhos» by 31 May, the
  last day also for the works of n.º 1 b), whose default is known only later
  (`Art203.infrastructure_default_after_municipal_deadline`). But those works belong to the entities
  responsible for roads, railways, power lines and gas pipelines (DL 124/2006, art. 15 n.º 1). N.º 3
  replaces only «proprietários e outros produtores florestais em incumprimento», and n.º 11 extends
  to those entities only n.ºs 5 and 6. The owners are in n.º 1 a), and can be replaced in time
  (`Art203.owner_substitution_possible`).

## Findings
None.

## Left out
Reporting duties (arts. 159 n.º 8 and 9, 161 n.º 6), competence rules, "o Governo adotará" style authorisations without
a bound (art. 174 n.º 1 and 2 are encoded only as the list of authorised operations), the Madeira hospital reference of
art. 161 n.º 7 b), art. 203 n.º 5, 6, 11, 13, 15 and 16 (cooperation, other regimes, exemption from
prior review), art. 142 n.º 1 and 4
to 6 (publication of lists and data cooperation without a decidable condition).
-/

namespace Law.Acts.Lei_2_2020.P003
open Law
open Law.Prazos (calendario ccEnd cpaEnd passaFim)

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- EUR amount in cents. -/
def eur (n : Int) : Cents := n * 100

/-- Last day of the month `k` months after month `m` of year `y`. -/
def endOfMonthAfter (y m k : Nat) : Date :=
  let t := y * 12 + (m - 1) + k
  ⟨t / 12, t % 12 + 1, Date.daysInMonth (t / 12) (t % 12 + 1)⟩

/-! ## Art. 139 -/
namespace Art139

/-- Source: Lei 2/2020 [decreto] art. 139 n.º 1 (vigor 1900-01-01). Amount transferred to the FEFSS: the positive annual balance of the previdential system plus the receipts from alienation of assets. -/
def transferToFEFSS (annualBalance alienationReceipts : Cents) : Cents :=
  max 0 annualBalance + alienationReceipts

/-- Source: Lei 2/2020 [decreto] art. 139 n.º 2 (vigor 1900-01-01). The total FEFSS investment in the FNRE may not exceed EUR 50 000 000. -/
def fnreParticipationOk (totalInvestment : Cents) : Bool := decide (totalInvestment ≤ eur 50000000)

/-- Source: Lei 2/2020 [decreto] art. 139 n.º 4 (vigor 1900-01-01). The onerosity rules apply to every building owned by IGFSS that is used by another public entity without a lease, until a lease is signed. -/
def onerosityApplies (ownedByIGFSS usedByOtherPublicEntity hasLease : Bool) : Bool :=
  ownedByIGFSS && usedByOtherPublicEntity && !hasLease

end Art139

/-! ## Art. 142 -/
namespace Art142

/-- Source: Lei 2/2020 [decreto] art. 142 n.º 2 (vigor 1900-01-01). Social security and CGA send the benefits paid in year `y - 1` to AT by the end of February of year `y`. -/
def benefitsDeadline (year : Nat) : Date := passaFim ⟨year, 2, Date.daysInMonth year 2⟩

/-- Source: Lei 2/2020 [decreto] art. 142 n.º 2 (vigor 1900-01-01). Whether the benefits report of year `y` was sent in time. -/
def benefitsSentInTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ benefitsDeadline year)

/-- 28 February 2021 is a Sunday: the data of 2020 may still be sent on Monday, 1 March. -/
example : [1, 2].map (fun d => benefitsSentInTime 2021 ⟨2021, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 142 n.º 3 (vigor 1900-01-01). AT sends the IRS income of the previous year at most 60 days after the filing deadline. -/
def incomeDeadline (irsFilingDeadline : Date) : Date := fimDoPrazo irsFilingDeadline 60

/-- Source: Lei 2/2020 [decreto] art. 142 n.º 3 (vigor 1900-01-01). After any change of the income, AT sends it by the end of the second month following the change. -/
def changeDeadline (change : Date) : Date := passaFim (endOfMonthAfter change.y change.m 2)

/-- Source: Lei 2/2020 [decreto] art. 142 n.º 3 (vigor 1900-01-01). Whether AT sent the data in time, either the first annual send or a send after a change. -/
def incomeSentInTime (irsFilingDeadline sent : Date) (change : Option Date) : Bool :=
  match change with
  | none => decide (sent ≤ incomeDeadline irsFilingDeadline)
  | some c => decide (sent ≤ changeDeadline c)

end Art142

/-! ## Art. 145 -/
namespace Art145

/-- A claimant for the majoration. -/
structure Claimant where
  /-- holds subsídio de desemprego or subsídio por cessação de atividade -/
  holder : Bool
  /-- the spouse or de facto partner also holds one of those subsidies -/
  partnerHolds : Bool
  /-- there are dependent children or equivalent -/
  hasChildren : Bool
  /-- member of an agregado monoparental (concept of the external decree-law) and sole parent -/
  singleParent : Bool
  /-- the partner stopped holding the subsídio por cessação de atividade, or stopped holding the
  subsídio de desemprego and now has the subsequent social subsidy or, still unemployed, no benefit
  -/
  partnerCeasedAndCovered : Bool
  /-- the claimant already had the majoration under n.º 1 a) -/
  hadMajoration : Bool
  deriving Repr

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 1 (vigor 1900-01-01). Condition a): both partners hold the subsidy and have dependent children. -/
def conditionA (c : Claimant) : Bool := c.holder && c.partnerHolds && c.hasChildren

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 1 (vigor 1900-01-01). Condition b): the sole parent of a single-parent household holds the subsidy. -/
def conditionB (c : Claimant) : Bool := c.holder && c.singleParent

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 3 (vigor 1900-01-01). The majoration is kept for the remaining holder when the partner ceased to hold and is covered by the social subsidy or has no benefit. -/
def kept (c : Claimant) : Bool := c.holder && !c.partnerHolds && c.partnerCeasedAndCovered && c.hadMajoration

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 1 (vigor 1900-01-01). Substantive entitlement to the majoration (n.º 1 a), b) and n.º 3). -/
def entitled (c : Claimant) : Bool := conditionA c || conditionB c || kept c

/-- When the claimant's case stands on the entry into force of the law. -/
inductive Case
  | receivingAtEntryIntoForce
  | requestPendingAtEntryIntoForce
  | requestedWhileLawInForce
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 6 (vigor 1900-01-01). The majoration applies to beneficiaries receiving the subsidy at entry into force, with a pending request, or who request it while the law is in force. -/
def inScope : Case → Bool
  | .other => false
  | _ => true

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 5 (vigor 1900-01-01). The majoration depends on a request and on proof of the conditions. -/
def granted (c : Claimant) (k : Case) (requested proved : Bool) : Bool :=
  entitled c && inScope k && requested && proved

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 1 (vigor 1900-01-01). Daily amount after the 10 % majoration (rounded down to the cent). -/
def majoredDaily (daily : Cents) : Cents := daily * 110 / 100

/-- Source: Lei 2/2020 [decreto] art. 145 n.º 2 (vigor 1900-01-01). Daily amount paid to one beneficiary: each partner gets 10 % of his or her own amount when granted. -/
def dailyPaid (c : Claimant) (k : Case) (requested proved : Bool) (daily : Cents) : Cents :=
  if granted c k requested proved then majoredDaily daily else daily

/-- The majoration is exactly 10 % of the daily amount whenever that amount is a multiple of 10 cents. -/
theorem majoration_is_ten_percent (d : Int) (h : d % 10 = 0) : majoredDaily d - d = d / 10 := by
  show d * 110 / 100 - d = d / 10; omega

/-- Nobody is ever paid less than the unmajored amount (for non-negative amounts). -/
theorem dailyPaid_ge (c : Claimant) (k : Case) (r p : Bool) (d : Int) (h : 0 ≤ d) : d ≤ dailyPaid c k r p d := by
  unfold dailyPaid; split
  · show d ≤ d * 110 / 100; omega
  · exact Int.le_refl _

end Art145

/-! ## Art. 158 -/
namespace Art158

/-- Source: Lei 2/2020 [decreto] art. 158 (vigor 1900-01-01). Lease-type public investment instalments to be paid may not exceed EUR 101 668 000 in total. -/
def leaseCommitmentOk (instalments : Cents) : Bool := decide (instalments ≤ eur 101668000)

end Art158

/-! ## Art. 159 -/
namespace Art159

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 2 (vigor 1900-01-01). Ceiling for advances on programmes cofinanced by FEDER, FSE, FC and European initiatives: EUR 2 600 000 000. -/
def capStructural : Cents := eur 2600000000

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 2 (vigor 1900-01-01). Ceiling for advances on programmes cofinanced by FEOGA, FEADER, IFOP, the maritime and fisheries funds and FEP: EUR 550 000 000. -/
def capAgricultural : Cents := eur 550000000

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 3 (vigor 1900-01-01). A compensation `t` between the ceilings, authorised by the member of Government responsible for the compensating fund, raises one ceiling by `t` and lowers the other by `t`; none is negative. -/
def limitsAfterCompensation (authorised : Bool) (t : Cents) : Cents × Cents :=
  if authorised && -capStructural ≤ t && t ≤ capAgricultural then (capStructural + t, capAgricultural - t)
  else (capStructural, capAgricultural)

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 4 (vigor 1900-01-01). The advances counted against the ceilings include those made and not settled until 2019. -/
def countedAdvances (new unsettledUpTo2019 : Cents) : Cents := new + unsettledUpTo2019

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 2 (vigor 1900-01-01). Whether the advances respect the two ceilings, after an authorised compensation `t`. -/
def withinLimits (authorised : Bool) (t : Cents) (structural agricultural : Cents) : Bool :=
  let l := limitsAfterCompensation authorised t
  decide (structural ≤ l.1) && decide (agricultural ≤ l.2)

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 1 (vigor 1900-01-01). Specific treasury operations for the closing of QCA III and QREN, Portugal 2020, CAP, FEP and FEAC are settled by the end of 2021. -/
def settlementDeadline : Date := ⟨2021, 12, 31⟩

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 6 (vigor 1900-01-01). Advances on account of EU transfers for FSE programmes, counting those made since 2007, may not exceed EUR 43 200 000 at any moment. -/
def fseAdvanceOk (advancesSince2007 : Cents) : Bool := decide (advancesSince2007 ≤ eur 43200000)

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 7 (vigor 1900-01-01). The active operations of n.º 6 are settled by the end of 2021. -/
def fseSettlementDeadline : Date := ⟨2021, 12, 31⟩

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 10 (vigor 1900-01-01). IFAP may use specific treasury operations to buy goods from public storage intervention up to EUR 15 000 000. -/
def ifapOk (amount : Cents) : Bool := decide (amount ≤ eur 15000000)

/-- Source: Lei 2/2020 [decreto] art. 159 n.º 11 (vigor 1900-01-01). The IFAP operations are settled by the end of the year they refer to if the advance is made under this law, or by the end of 2021 if made on account of European funds. -/
def ifapDeadline (operationYear : Nat) (underThisLaw : Bool) : Date :=
  if underThisLaw then ⟨operationYear, 12, 31⟩ else ⟨2021, 12, 31⟩

private theorem aux1 (c a t : Int) : (c + t) + (a - t) = c + a := by omega
private theorem aux2 (c a t : Int) (h : t ≤ a) : c + t ≤ c + a := by omega
private theorem aux3 (c a : Int) (h : 0 ≤ a) : c ≤ c + a := by omega

/-- A compensation moves headroom between the ceilings but never creates any: the sum is unchanged. -/
theorem compensation_preserves_total (a : Bool) (t : Int) :
    (limitsAfterCompensation a t).1 + (limitsAfterCompensation a t).2 = capStructural + capAgricultural := by
  unfold limitsAfterCompensation
  split
  · exact aux1 _ _ _
  · rfl

/-- Compensation can raise the structural-funds ceiling to at most the sum of both ceilings. -/
theorem structural_cap_le_total (a : Bool) (t : Int) :
    (limitsAfterCompensation a t).1 ≤ capStructural + capAgricultural := by
  unfold limitsAfterCompensation
  split
  · next h =>
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact aux2 _ _ _ h.2
  · exact aux3 _ _ (by decide)

end Art159

/-! ## Art. 160 -/
namespace Art160

inductive Kind
  | integratedService
  | autonomousServiceOrFund
  | highEducation
  | nonFinancialPublicEnterprise
  | other
  deriving DecidableEq, Repr

structure Entity where
  kind : Kind
  /-- IGFSS for the purposes of n.º 4 of the LEO budget article -/
  isIGFSS : Bool
  /-- exempted by another specific legal provision -/
  exemptedByOtherLaw : Bool
  /-- dispensed by the Government in the budget-execution decree-law -/
  dispensed : Bool
  deriving Repr

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 1 (vigor 1900-01-01). The kinds of entity covered by the principle: integrated services, autonomous services and funds (n.º 1), higher-education institutions and non-financial public enterprises (n.º 4). -/
def coveredKind : Kind → Bool
  | .other => false
  | _ => true

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 3 (vigor 1900-01-01). Excluded from the principle: IGFSS, and bodies exempted by an isolated legal provision. -/
def excluded (e : Entity) : Bool := e.isIGFSS || e.exemptedByOtherLaw

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 5 (vigor 1900-01-01). The entity must deposit its availabilities in State treasury accounts unless it is excluded or dispensed. -/
def mustComply (e : Entity) : Bool := coveredKind e.kind && !excluded e && !e.dispensed

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 6 (vigor 1900-01-01). Income earned through
non-compliance, or on dispensed availabilities, is general State revenue of the current year, save
what the budget-execution decree-law says. -/
def incomeIsStateRevenue (nonCompliant dispensed : Bool) : Bool := nonCompliant || dispensed

/-- Sanctions of n.º 8, cumulative or alternative, that the member of Government responsible for finance may apply. -/
structure Sanctions where
  extraCativation : Cents
  retention : Cents
  blockTemporaryIncrease : Bool

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 8 (vigor 1900-01-01). Largest additional cativation: 5 % of the allocation for goods and services. -/
def maxCativation (goodsServicesAllocation : Cents) : Cents := goodsServicesAllocation * 5 / 100

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 8 (vigor 1900-01-01). Largest retention: one twelfth of the allocation or transfer, excluding personnel expenses. -/
def maxRetention (allocationOrTransfer personnelExpenses : Cents) : Cents := (allocationOrTransfer - personnelExpenses) / 12

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 8 (vigor 1900-01-01). The sanctions are lawful only on
a DGO proposal grounded on non-compliance and within the bounds of a), b). The consequences for
non-financial public enterprises that are not reclassified are set apart, by n.º 9. -/
def sanctionsLawful (dgoProposal nonCompliance : Bool) (s : Sanctions) (goodsServices allocation personnel : Cents) : Bool :=
  dgoProposal && nonCompliance && decide (0 ≤ s.extraCativation) && decide (s.extraCativation ≤ maxCativation goodsServices)
    && decide (0 ≤ s.retention) && decide (s.retention ≤ maxRetention allocation personnel)

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 8 (vigor 1900-01-01). The retention is made in the second month after the DGO verification, while the non-compliance lasts. -/
def retentionFirstMonth (verificationYear verificationMonth : Nat) : Nat × Nat :=
  let t := verificationYear * 12 + (verificationMonth - 1) + 2
  (t / 12, t % 12 + 1)

/-- Source: Lei 2/2020 [decreto] art. 160 n.º 8 (vigor 1900-01-01). A retention is due in a month if the retention has started and the non-compliance continues. -/
def retentionDue (verificationYear verificationMonth y m : Nat) (stillNonCompliant : Bool) : Bool :=
  stillNonCompliant && decide ((retentionFirstMonth verificationYear verificationMonth).1 * 12 + (retentionFirstMonth verificationYear verificationMonth).2 ≤ y * 12 + m)

/-- IGFSS is never bound by the principle, whatever else holds. -/
theorem igfss_never_bound (e : Entity) (h : e.isIGFSS = true) : mustComply e = false := by
  simp [mustComply, excluded, h]

end Art160

/-! ## Art. 161 -/
namespace Art161

inductive Line
  /-- n.º 1: guarantees by the State, net annual flows -/
  | general
  /-- n.º 2 a): credit insurance, financial credit, bail insurance, investment insurance -/
  | insurance
  /-- n.º 2 b): Fundo de Contragarantia Mútuo -/
  | contraGuarantee
  /-- n.º 4: other public-law bodies, net annual flows -/
  | otherPublicBodies
  /-- n.º 5: IGFSS for IPSS cooperation -/
  | igfssIpss
  /-- n.º 7 a): Madeira debt refinancing -/
  | madeiraRefinancing
  /-- n.º 7 b): Madeira new Central Hospital -/
  | madeiraHospital
  /-- n.º 8: Azores debt refinancing -/
  | azoresRefinancing
  /-- n.º 9: African Development Bank group -/
  | afdb
  /-- n.º 10: SOFID -/
  | sofid
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 161 n.º 1 (vigor 2020-07-25). Ceiling of each line of guarantees: 1: EUR 4 000 000 000; 2 a): 4 250 000 000; 2 b): 2 600 000 000; 4: 14 000 000 000; 5: 48 500 000; 7 a): 299 000 000; 7 b): 158 700 000; 8: 100 000 000; 9: 400 000 000; 10: 25 000 000. -/
def cap : Line → Cents
  | .general => eur 4000000000
  | .insurance => eur 4250000000
  | .contraGuarantee => eur 2600000000
  | .otherPublicBodies => eur 14000000000
  | .igfssIpss => eur 48500000
  | .madeiraRefinancing => eur 299000000
  | .madeiraHospital => eur 158700000
  | .azoresRefinancing => eur 100000000
  | .afdb => eur 400000000
  | .sofid => eur 25000000

/-- Amount granted per line, plus the personal guarantees to EIB-financed investments (n.º 3). -/
structure Granted where
  used : Line → Cents
  eibPersonal : Cents

/-- Source: Lei 2/2020 [decreto] art. 161 n.º 3 (vigor 2020-07-25). The EIB personal guarantees count inside the general ceiling of n.º 1; every other line has its own separate ceiling. -/
def within (g : Granted) : Bool :=
  decide (g.used .general + g.eibPersonal ≤ cap .general) &&
  [Line.insurance, .contraGuarantee, .otherPublicBodies, .igfssIpss, .madeiraRefinancing, .madeiraHospital,
    .azoresRefinancing, .afdb, .sofid].all fun l => decide (g.used l ≤ cap l)

private theorem aux4 (u e c : Int) (h : u + e ≤ c) (hn : 0 ≤ u) : e ≤ c := by omega

/-- The EIB guarantees can never exceed the general ceiling by themselves. -/
theorem eib_inside_general (g : Granted) (h : within g = true) (hn : 0 ≤ g.used .general) : g.eibPersonal ≤ cap .general := by
  simp only [within, Bool.and_eq_true, decide_eq_true_eq] at h
  exact aux4 _ _ _ h.1 hn

end Art161

/-! ## Art. 162 and 163 -/
namespace Art162

/-- Source: Lei 2/2020 [decreto] art. 162 n.º 1 (vigor 1900-01-01). A balance of chapter 60 (Ministério das Finanças) in the five listed economic classifications may be used for expenses payable until 15 February 2021 if the obligation was constituted by 31 December 2020 and the amount was then known or estimable. -/
def mayUseBalance (obligationConstituted payable : Date) (amountKnownOrEstimable : Bool) : Bool :=
  decide (obligationConstituted ≤ (⟨2020, 12, 31⟩ : Date)) && decide (payable ≤ (⟨2021, 2, 15⟩ : Date)) && amountKnownOrEstimable

/-- Source: Lei 2/2020 [decreto] art. 162 n.º 2 (vigor 1900-01-01). The special account for these payments is closed by 22 February 2021. -/
def accountCloseDeadline : Date := ⟨2021, 2, 22⟩

/-- Source: Lei 2/2020 [decreto] art. 162 n.º 2 (vigor 1900-01-01). Whether the special account was closed in time. -/
def accountClosedInTime (closed : Date) : Bool := decide (closed ≤ accountCloseDeadline)

end Art162

namespace Art163

/-- Source: Lei 2/2020 [decreto] art. 163 n.º 1 (vigor 1900-01-01). A balance of "Transferências correntes" of chapter 70 may be used for expenses payable until 14 February 2021 if the obligation was constituted by 31 December 2020 and the amount was then known or estimable. -/
def mayUseBalance (obligationConstituted payable : Date) (amountKnownOrEstimable : Bool) : Bool :=
  decide (obligationConstituted ≤ (⟨2020, 12, 31⟩ : Date)) &&
    decide (payable ≤ passaFim ⟨2021, 2, 14⟩) && amountKnownOrEstimable

/-- Source: Lei 2/2020 [decreto] art. 163 n.º 2 (vigor 1900-01-01). The special account for these payments is closed by 21 February 2021. -/
def accountCloseDeadline : Date := passaFim ⟨2021, 2, 21⟩

/-- Source: Lei 2/2020 [decreto] art. 163 n.º 2 (vigor 1900-01-01). Whether the special account was closed in time. -/
def accountClosedInTime (closed : Date) : Bool := decide (closed ≤ accountCloseDeadline)

/-- The dates written for chapter 70 are one day before those of chapter 60, but both are Sundays
and pass: the account closes on the same day, and the same expenses may be paid. -/
theorem same_ends_as_chapter_60 (obligation payable : Date) (known : Bool) :
    accountCloseDeadline = Art162.accountCloseDeadline ∧
    mayUseBalance obligation payable known = Art162.mayUseBalance obligation payable known := by
  have fim : passaFim ⟨2021, 2, 14⟩ = ⟨2021, 2, 15⟩ := by decide +kernel
  exact ⟨by decide +kernel, by simp [mayUseBalance, Art162.mayUseBalance, fim]⟩

end Art163

/-! ## Art. 166 -/
namespace Art166

/-- Source: Lei 2/2020 [decreto] art. 166 n.º 1 (vigor 2020-07-25). Ceiling of the increase of net global direct debt: EUR 20 000 000 000. -/
def limit : Cents := eur 20000000000

/-- Debt of another entity that may count towards the net global direct debt (n.º 2). -/
structure EntityDebt where
  amount : Cents
  /-- n.º 2 a): debt from the financing of other entities (e.g. public enterprises) included in central government -/
  financingOfCentralGovEntity : Bool
  /-- n.º 2 b): public-enterprise debt recognised as public debt under the European (Maastricht) rules -/
  recognisedAsPublicDebt : Bool
  /-- whether the creditor is itself part of central government -/
  creditorInCentralGov : Bool

/-- Source: Lei 2/2020 [decreto] art. 166 n.º 3 (vigor 2020-07-25). Debt of kinds a) and b) counts only if it was incurred with institutions outside central government (consolidated basis). -/
def counts (d : EntityDebt) : Bool :=
  (d.financingOfCentralGovEntity || d.recognisedAsPublicDebt) && !d.creditorInCentralGov

/-- Source: Lei 2/2020 [decreto] art. 166 n.º 2 (vigor 2020-07-25). Net global direct debt incurred: State loans through IGCP plus the debt of the entities that count. -/
def netGlobalDirectDebt (stateLoans : Cents) (others : List EntityDebt) : Cents :=
  stateLoans + (others.filter counts).foldl (fun s d => s + d.amount) 0

/-- Source: Lei 2/2020 [decreto] art. 166 n.º 4 (vigor 2020-07-25). The increase may not exceed EUR 20 000 000 000, plus any anticipation of financing admitted by law. -/
def increaseOk (increase anticipation : Cents) : Bool := decide (increase ≤ limit + anticipation)

/-- Debt owed to another part of central government never counts. -/
theorem intragovernment_never_counts (d : EntityDebt) (h : d.creditorInCentralGov = true) : counts d = false := by
  simp [counts, h]

end Art166

/-! ## Art. 168 -/
namespace Art168

/-- Source: Lei 2/2020 [decreto] art. 168 n.º 1 (vigor 1900-01-01). IHRU may borrow up to EUR 50 000 000 for active operations and housing promotion and rehabilitation. -/
def ihruLimit : Cents := eur 50000000

/-- Source: Lei 2/2020 [decreto] art. 168 n.º 2 (vigor 1900-01-01). The IHRU loans count within the global ceiling of the net direct debt increase. -/
def globalUsage (otherIncrease ihruLoans : Cents) : Cents := otherIncrease + ihruLoans

/-- Source: Lei 2/2020 [decreto] art. 168 n.º 1 (vigor 1900-01-01). IHRU's loans respect its own limit and, counted in, the global limit. -/
def ihruOk (otherIncrease ihruLoans anticipation : Cents) : Bool :=
  decide (ihruLoans ≤ ihruLimit) && Art166.increaseOk (globalUsage otherIncrease ihruLoans) anticipation

/-- Source: Lei 2/2020 [decreto] art. 168 n.º 3 (vigor 1900-01-01). For these financings the maximum period of use of the capital is five years. -/
def utilisationPeriodOk (years : Nat) : Bool := decide (years ≤ 5)

/-- IHRU's whole limit, counted in the global limit, still leaves EUR 19 950 000 000 for other debt. -/
theorem global_room_after_ihru : Art166.limit - ihruLimit = eur 19950000000 := by decide

end Art168

/-! ## Art. 168-A and 168-B -/
namespace Art168A

/-- Source: Lei 2/2020 [decreto] art. 168-A n.º 1 (vigor 2020-07-25). A residential tenant (or, for students without work income, the guarantor) with a proven drop in income who cannot pay the rent of the permanent residence may ask IHRU for a rent moratorium. -/
def tenantMayAsk (isResidentialTenantOrStudentGuarantor permanentResidence incomeDropProven unableToPay : Bool) : Bool :=
  isResidentialTenantOrStudentGuarantor && permanentResidence && incomeDropProven && unableToPay

/-- Source: Lei 2/2020 [decreto] art. 168-A n.º 2 (vigor 2020-07-25). A residential landlord with a proven drop in income whose tenant did not resort to IHRU may ask for an interest-free loan when the household's disposable income falls below the IAS because of the unpaid rent. -/
def landlordMayAsk (incomeDropProven tenantUsedIHRU : Bool)
    (disposableIncomeWithRent disposableIncomeWithoutRent ias : Cents) : Bool :=
  incomeDropProven && !tenantUsedIHRU && decide (ias ≤ disposableIncomeWithRent) &&
    decide (disposableIncomeWithoutRent < ias)

/-- A household already below the IAS with the rent received did not fall below it «por essa razão».
-/
theorem below_ias_with_rent_no_loan (drop used : Bool) (withRent withoutRent ias : Int)
    (h : withRent < ias) : landlordMayAsk drop used withRent withoutRent ias = false := by
  have : ¬ ias ≤ withRent := by omega
  simp [landlordMayAsk, this]

/-- Source: Lei 2/2020 [decreto] art. 168-A n.º 2 (vigor 2020-07-25). The loan compensates the monthly rent due and unpaid and bears no interest. -/
def landlordLoan (unpaidMonthlyRent : Cents) : Cents := unpaidMonthlyRent

/-- Source: Lei 2/2020 [decreto] art. 168-A n.º 4 (vigor 2020-07-25). The IHRU regulation (approved by its board, subject to homologation) takes full effect from the date of its publication on the Portal da Habitação. -/
def regulationInEffect (boardApproved homologated : Bool) (published d : Date) : Bool :=
  boardApproved && homologated && decide (published ≤ d)

/-- Source: Lei 2/2020 [decreto] art. 168-A n.º 5 (vigor 2020-07-25). In shopping-centre operation
contracts, from the entry into force of the article until 31 December 2020 no minimum rent is due:
only the variable rent on the tenant's sales. The Tribunal Constitucional declared part of this
exemption unconstitutional (see the header). -/
def shoppingCentreRentDue (period : Date) (variableComponent contractualRent : Cents) : Cents :=
  if (⟨2020, 7, 25⟩ : Date) ≤ period ∧ period ≤ (⟨2020, 12, 31⟩ : Date) then variableComponent
  else contractualRent

end Art168A

namespace Art168B

/-- Source: Lei 2/2020 [decreto] art. 168-B n.º 1 (vigor 2020-07-25). The financial support is granted on a declaration on honour by the person, or by a certified accountant, that one of the situations holds; the requirements are verified afterwards. -/
def grantedProvisionally (declarationOnHonour accountantDeclaration : Bool) : Bool := declarationOnHonour || accountantDeclaration

/-- Source: Lei 2/2020 [decreto] art. 168-B n.º 2 (vigor 2020-07-25). The proof of income drop must be delivered and validated within 60 days of the request. -/
def proofDeadline (submitted : Date) : Date := fimDoPrazo submitted 60

/-- A request of 29 July 2020: the 60th day is Sunday, 27 September, and passes to Monday. -/
example : proofDeadline ⟨2020, 7, 29⟩ = ⟨2020, 9, 28⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 168-B n.º 3 (vigor 2020-07-25). Amounts already paid must be repaid when, within the period of n.º 2, IHRU finds false declarations or an error in the declaration. -/
def mustRepay (submitted foundOn : Date) (falseOrError : Bool) : Bool :=
  falseOrError && decide (foundOn ≤ proofDeadline submitted)

end Art168B

/-! ## Art. 170 -/
namespace Art170

/-- Source: Lei 2/2020 [decreto] art. 170 n.º 2 (vigor 1900-01-01). Amortisations made by the FRDP with privatisation receipts are not counted in b). -/
def countedAmortisations (amortisations frdpFromPrivatisations : Cents) : Cents := amortisations - frdpFromPrivatisations

/-- Source: Lei 2/2020 [decreto] art. 170 n.º 1 (vigor 1900-01-01). Ceiling of the net proceeds of the borrowing authorised: a) the net debt increase limits of arts. 166 and 174, b) the amortisations of the year, c) other debt-reducing operations at market cost. -/
def issuanceCap (limit166 limit174 amortisations frdpFromPrivatisations otherReduction : Cents) : Cents :=
  (limit166 + limit174) + countedAmortisations amortisations frdpFromPrivatisations + otherReduction

/-- Source: Lei 2/2020 [decreto] art. 170 n.º 1 (vigor 1900-01-01). Whether the net proceeds are within the ceiling. -/
def issuanceOk (proceeds limit166 limit174 amortisations frdpFromPrivatisations otherReduction : Cents) : Bool :=
  decide (proceeds ≤ issuanceCap limit166 limit174 amortisations frdpFromPrivatisations otherReduction)

/-- Source: Lei 2/2020 [decreto] art. 170 n.º 3 (vigor 1900-01-01). The maturity of loans and debt operations may not exceed 50 years. -/
def maturityOk (years : Nat) : Bool := decide (years ≤ 50)

/-- Privatisation amortisations by the FRDP shrink the ceiling one for one. -/
theorem frdp_exclusion_lowers_cap (l6 l4 a o f : Int) (h : 0 ≤ f) :
    issuanceCap l6 l4 a f o ≤ issuanceCap l6 l4 a 0 o := by
  show (l6 + l4) + (a - f) + o ≤ (l6 + l4) + (a - 0) + o; omega

/-- With the statutory limits the cap is never below the net increase authorised,
EUR 21 000 000 000. -/
theorem cap_at_least_net_increase (a f o : Int) (ha : f ≤ a) (ho : 0 ≤ o) :
    eur 21000000000 ≤ issuanceCap Art166.limit (eur 1000000000) a f o := by
  show (21000000000 * 100 : Int) ≤ (20000000000 * 100 + 1000000000 * 100) + (a - f) + o; omega

end Art170

/-! ## Art. 171 -/
namespace Art171

/-- A liability in a currency other than the euro, with the amount in euro. -/
structure Liability where
  amount : Cents
  riskCovered : Bool

/-- Source: Lei 2/2020 [decreto] art. 171 n.º 2 (vigor 1900-01-01). Currency exposure: the financial liabilities, including those of derivatives tied to loans, whose exchange risk is not covered. -/
def exposure (ls : List Liability) : Cents :=
  (ls.filter fun l => !l.riskCovered).foldl (fun s l => s + l.amount) 0

/-- Source: Lei 2/2020 [decreto] art. 171 n.º 1 (vigor 1900-01-01). The exposure in currencies other than the euro may never exceed 15 % of the total direct public debt of the State. -/
def exposureOk (ls : List Liability) (totalDirectDebt : Cents) : Bool :=
  decide (exposure ls * 100 ≤ totalDirectDebt * 15)

end Art171

/-! ## Art. 172 -/
namespace Art172

/-- Source: Lei 2/2020 [decreto] art. 172 (vigor 1900-01-01). Floating debt is issued by the member of Government for finance; the accumulated outstanding issues may not exceed EUR 25 000 000 000 at any moment. -/
def issueAllowed (byFinanceMinister : Bool) (outstanding newIssue : Cents) : Bool :=
  byFinanceMinister && decide (outstanding + newIssue ≤ eur 25000000000)

end Art172

/-! ## Art. 174 -/
namespace Art174

/-- Source: Lei 2/2020 [decreto] art. 174 n.º 4 (vigor 1900-01-01). Net global direct debt needed for the market-liquidity and derivative operations of n.º 3 is limited to EUR 1 000 000 000, on top of the art. 166 limit. -/
def extraLimit : Cents := eur 1000000000

/-- Source: Lei 2/2020 [decreto] art. 174 n.º 4 (vigor 1900-01-01). Total ceiling of net global direct debt increase when the n.º 3 operations are used. -/
def combinedLimit : Cents := Art166.limit + extraLimit

/-- Source: Lei 2/2020 [decreto] art. 174 n.º 4 (vigor 1900-01-01). The ordinary debt stays under the art. 166 limit and the n.º 3 operations under their own EUR 1 000 000 000. -/
def withinLimits (ordinaryIncrease operationsIncrease anticipation : Cents) : Bool :=
  Art166.increaseOk ordinaryIncrease anticipation && decide (operationsIncrease ≤ extraLimit)

/-- Debt-management operations the Government may carry out (n.º 1 and 2). -/
inductive Operation
  | replaceModality
  | reinforceAmortisation
  | earlyRepayment
  | conversion
  | repoOfGovernmentDebt
  | cashCollateralForDerivatives
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 174 n.º 1 (vigor 1900-01-01). The operations of n.º 1 a) to d)
go through the member of Government for finance, and conversion also needs market conditions that
advise it. For those of n.º 2 a) and b) the text says only «O Governo». -/
def authorised (op : Operation)
    (byGovernment byFinanceMinister marketConditionsAdvise : Bool) : Bool :=
  match op with
  | .other => false
  | .conversion => byFinanceMinister && marketConditionsAdvise
  | .repoOfGovernmentDebt | .cashCollateralForDerivatives => byGovernment
  | _ => byFinanceMinister

/-- The two limits add up to EUR 21 000 000 000. -/
theorem combined_limit_value : combinedLimit = eur 21000000000 := by decide

end Art174

/-! ## Art. 183 and 184 -/
namespace Art183

/-- Date `years` years later; 29 February in a non-leap target year becomes the last day of February. -/
def addYears (t : Date) (years : Nat) : Date :=
  ⟨t.y + years, t.m, min t.d (Date.daysInMonth (t.y + years) t.m)⟩

/-- Source: Lei 2/2020 [decreto] art. 183 (vigor 1900-01-01). In 2020 the temporary residence permit is valid for two years from issue and renewable for successive three-year periods; other years follow the general law (none stated here). -/
def validityYears (year : Nat) (renewal : Bool) : Option Nat :=
  if year = 2020 then some (if renewal then 3 else 2) else none

/-- Source: Lei 2/2020 [decreto] art. 183 (vigor 1900-01-01). Expiry date of a temporary residence permit issued or renewed on `issued`. -/
def expiry (issued : Date) (renewal : Bool) : Option Date :=
  (validityYears issued.y renewal).map (addYears issued)

end Art183

namespace Art184

/-- Source: Lei 2/2020 [decreto] art. 184 (vigor 1900-01-01). In 2020 the travel document for refugees is valid for five years from issue. -/
def expiry (issued : Date) : Option Date :=
  if issued.y = 2020 then some (Art183.addYears issued 5) else none

end Art184

/-! ## Art. 193 -/
namespace Art193

/-- Source: Lei 2/2020 [decreto] art. 193 n.º 1 (vigor 1900-01-01). The open recruitment may enlarge its admissions and build a recruitment reserve valid for two years. -/
def reserveExpiry (constituted : Date) : Date := Art183.addYears constituted 2

/-- Source: Lei 2/2020 [decreto] art. 193 n.º 2 (vigor 1900-01-01). In 2020 the Government opens competitions at Polícia Judiciária for the hiring of 30 scientific-police specialists. -/
def competitionsCompliant (openedPositionsIn2020 : Nat) : Bool := decide (30 ≤ openedPositionsIn2020)

end Art193

/-! ## Art. 197 -/
namespace Art197

/-- Source: Lei 2/2020 [decreto] art. 197 n.º 2 (vigor 1900-01-01). Reference budget for 2020 under the law on the financing of the AHB: EUR 28 091 804. -/
def referenceBudget : Cents := eur 28091804

/-- Source: Lei 2/2020 [decreto] art. 197 n.º 3 (vigor 1900-01-01). The transfer to an AHB may not be lower than that of the previous year. -/
def minTransfer (previous : Cents) : Cents := previous

/-- Source: Lei 2/2020 [decreto] art. 197 n.º 3 (vigor 1900-01-01). The transfer to an AHB may not exceed the previous year's by more than 5,43 % (milli-percent 5430), rounded down. -/
def maxTransfer (previous : Cents) : Cents := previous * (100000 + 5430) / 100000

/-- Source: Lei 2/2020 [decreto] art. 197 n.º 3 (vigor 1900-01-01). Whether the transfer to the AHB respects the floor and the cap. -/
def transferOk (previous transfer : Cents) : Bool := decide (minTransfer previous ≤ transfer) && decide (transfer ≤ maxTransfer previous)

/-- Source: Lei 2/2020 [decreto] art. 197 n.º 1 (vigor 1900-01-01). In 2020 ANEPC may transfer to the AHB the budget allocations for civil-protection missions; only in that year. -/
def mayTransferMissions (year : Nat) : Bool := decide (year = 2020)

/-- The permitted range is never empty for a non-negative previous transfer. -/
theorem range_nonempty (p : Int) (h : 0 ≤ p) : minTransfer p ≤ maxTransfer p := by
  show p ≤ p * (100000 + 5430) / 100000; omega

/-- An AHB that received nothing the year before can only receive nothing. -/
theorem zero_stays_zero : transferOk 0 0 = true ∧ transferOk 0 1 = false := by decide

/-- A larger previous transfer never lowers the cap. -/
theorem maxTransfer_mono (a b : Int) (h : a ≤ b) : maxTransfer a ≤ maxTransfer b := by
  show a * (100000 + 5430) / 100000 ≤ b * (100000 + 5430) / 100000; omega

end Art197

/-! ## Art. 197-A -/
namespace Art197A

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 2 (vigor 2020-07-25). The minimum size of the emergency fund is three monthly instalments of the permanent funding budgeted for 2020. -/
def minimumFund (monthlyPermanentFunding : Cents) : Cents := 3 * monthlyPermanentFunding

/-- An AHB's data: global expense and running costs. -/
structure AHB where
  globalExpense : Cents
  runningCosts : Cents

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 3 (vigor 2020-07-25). Salary cost taken to be 70 % of the global expense of the AHB. -/
def salaryCost (a : AHB) : Cents := a.globalExpense * 70 / 100

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 3 (vigor 2020-07-25). Part a): 50 % of the fund to support salaries, proportional to the salary cost. -/
def salaryPart (fund : Cents) (all : List AHB) (a : AHB) : Cents :=
  (fund * 50 / 100) * salaryCost a / ((all.map salaryCost).foldl (· + ·) 0)

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 3 (vigor 2020-07-25). Part b): 25 % of the fund split equally among all AHB. -/
def equalPart (fund : Cents) (all : List AHB) : Cents := (fund * 25 / 100) / all.length

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 3 (vigor 2020-07-25). Part c): 25 % of the fund in proportion to the running costs of each AHB. -/
def runningPart (fund : Cents) (all : List AHB) (a : AHB) : Cents :=
  (fund * 25 / 100) * a.runningCosts / ((all.map (·.runningCosts)).foldl (· + ·) 0)

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 3 (vigor 2020-07-25). Amount of the emergency fund that an AHB receives. -/
def allocation (fund : Cents) (all : List AHB) (a : AHB) : Cents :=
  salaryPart fund all a + equalPart fund all + runningPart fund all a

/-- Source: Lei 2/2020 [decreto] art. 197-A n.º 1 (vigor 2020-07-25). The emergency plan applies from July 2020. -/
def planApplies (d : Date) : Bool := decide ((⟨2020, 7, 1⟩ : Date) ≤ d)

/-- The equal parts together never exceed their quarter of the fund (rounding is down), so the split never over-pays. -/
theorem equal_parts_within_quarter (fund : Int) (all : List AHB) (h : all ≠ []) :
    (all.length : Int) * equalPart fund all ≤ fund * 25 / 100 := by
  unfold equalPart
  have : (0 : Int) < all.length := by
    have := List.length_pos_iff.mpr h; omega
  exact Int.mul_ediv_self_le (by omega)

end Art197A

/-! ## Art. 202 -/
namespace Art202

/-- Source: Lei 2/2020 [decreto] art. 202 (vigor 1900-01-01). Articles 1 to 3 and 6 of the 2017 decree-law on forest fire prevention (135-A/2017) stay in force until 31 December 2020; any other article is outside this extension. -/
def extended (articleNumber : Nat) (d : Date) : Bool :=
  (articleNumber == 1 || articleNumber == 2 || articleNumber == 3 || articleNumber == 6) && decide (d ≤ (⟨2020, 12, 31⟩ : Date))

end Art202

/-! ## Art. 203 -/
namespace Art203

/-- Which work of the fuel-management duty. -/
inductive Work
  /-- the works of the secondary network (n.º 2, 10 and 13 of the decree-law's duty article) -/
  | secondaryNetwork
  /-- the works of n.º 1 of that article: roads, railways, power lines and gas pipelines -/
  | infrastructure
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 1 (vigor 1900-01-01). In 2020, regardless of an approved PMDFCI, the secondary-network works are done by 15 March and the n.º 1 works by 31 May. -/
def deadline (year : Nat) : Work → Option Date
  | .secondaryNetwork => if year = 2020 then some (passaFim ⟨2020, 3, 15⟩) else none
  | .infrastructure => if year = 2020 then some (passaFim ⟨2020, 5, 31⟩) else none

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 2 (vigor 1900-01-01). During 2020 the fines of the decree-law's fine article are doubled: the bounds of a frame become twice the ordinary ones. -/
def fineBound (year : Nat) (ordinary : Cents) : Cents := if year = 2020 then 2 * ordinary else ordinary

/-- First day on which whoever must do a work is in default of it: the day after the deadline. -/
def defaultFrom (w : Work) : Option Date := (deadline 2020 w).map fun d => d.addDays 1

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 3 (vigor 1900-01-01). Municipalities must substitute owners in default, after communication and, failing a response in five days, by notice posted at the site; they guarantee all works by 31 May 2020. -/
def municipalDeadline : Date := passaFim ⟨2020, 5, 31⟩

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 3 (vigor 1900-01-01). Earliest day of substitution:
the day of the communication if the owner responds (or is otherwise reached), or the day after the
five working days to respond, when the notice is posted. -/
def earliestSubstitution (communication : Date) (ownerResponded : Bool) : Date :=
  if ownerResponded then communication else (fimDiasUteis communication 5).addDays 1

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 3 (vigor 1900-01-01). A municipal substitution of an
owner on `day` is lawful if the owner is in default of the works of n.º 1 a) on that day, the
substitution is not before the earliest day, and it is done by the municipal deadline. N.º 3 does
not reach the works of n.º 1 b) (see the header). -/
def substitutionInTime (communication day : Date) (ownerResponded : Bool) : Bool :=
  match defaultFrom .secondaryNetwork with
  | none => false
  | some f => decide (f ≤ day) && decide (earliestSubstitution communication ownerResponded ≤ day) && decide (day ≤ municipalDeadline)

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 4 (vigor 1900-01-01). The owners must allow access and reimburse the municipality's expenses: the amount owed is the expense incurred. -/
def reimbursement (expense : Cents) : Cents := expense

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 7 (vigor 1900-01-01). PMDFCI must be approved or updated by 31 March 2020. -/
def pmdfciInTime (approvedOrUpdated : Date) : Bool := decide (approvedOrUpdated ≤ (⟨2020, 3, 31⟩ : Date))

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 8 (vigor 1900-01-01). On non-compliance 20 % of the monthly twelfth of the current FEF transfers is retained the following month. -/
def fefRetention (annualCurrentTransfers : Cents) : Cents := (annualCurrentTransfers / 12) * 20 / 100

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 8 (vigor 1900-01-01). The retention is made in the month after the non-compliance. -/
def retentionMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 9 (vigor 1900-01-01). If those responsible do not pay the expense, a debt certificate is issued that is an enforcement title for the CPPT. -/
def certificateIsEnforcementTitle (expensePaid : Bool) : Bool := !expensePaid

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 10 (vigor 1900-01-01). In 2020 municipalities, ICNF,
Infraestruturas de Portugal and the Águas de Portugal group may use direct award up to the
Directive's threshold, without the limits of the public-contracts code on the repeated use of direct
award, for the fuel-management works of DL 124/2006. -/
def directAwardAllowed (year : Nat) (entityListed fuelManagementWorks : Bool)
    (value threshold : Cents) : Bool :=
  decide (year = 2020) && entityListed && fuelManagementWorks && decide (value ≤ threshold)

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 12 (vigor 1900-01-01). The credit line of reimbursable subsidies to municipalities totals EUR 5 000 000. -/
def creditLineOk (grantedTotal : Cents) : Bool := decide (grantedTotal ≤ eur 5000000)

/-- Source: Lei 2/2020 [decreto] art. 203 n.º 14 (vigor 1900-01-01). DL 22/2018, on the credit line
for the fuel-management network, is extended for 2020. Lei 71/2018, art. 163 n.º 15, had extended it
for 2019. -/
def extensionOf2018Regime (year : Nat) : Bool := decide (2018 ≤ year ∧ year ≤ 2020)

/-- 15 March and 31 May 2020 are Sundays. The infrastructure works are due on the last day of the
municipal guarantee. -/
theorem deadlines_order : deadline 2020 .secondaryNetwork = some ⟨2020, 3, 16⟩ ∧
    municipalDeadline = ⟨2020, 6, 1⟩ ∧
    deadline 2020 .infrastructure = some municipalDeadline := by
  decide +kernel

/-- A default in the infrastructure works is known only after the municipal deadline. N.º 3 does not
have the municipalities replace those who must do them, so this is no defect. -/
theorem infrastructure_default_after_municipal_deadline :
    (defaultFrom .infrastructure).any (fun d => decide (municipalDeadline < d)) = true := by
  decide +kernel

/-- An owner told on Wednesday, 1 April 2020, who does not respond may do so until the 8th and be
replaced from the 9th to 1 June. -/
theorem owner_substitution_possible :
    [⟨2020, 4, 8⟩, ⟨2020, 4, 9⟩, ⟨2020, 6, 1⟩, ⟨2020, 6, 2⟩].map
      (fun day => substitutionInTime ⟨2020, 4, 1⟩ day false) = [false, true, true, false] := by
  decide +kernel

end Art203

end Law.Acts.Lei_2_2020.P003
