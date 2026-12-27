import Law.Common
import Law.Prazos.Counting

/-!
# Madeira Regional Budget 1994 (DLR 11/1994/M), batch 007: contratos-programa, loans, guarantees, procurement,
# spending powers, subsidies

## Articles formalized
DLR 11/1994/M arts. 5 (contratos-programa with local authorities), 6 (reequilíbrio loans to local authorities),
9 (amortizable loans ceiling), 11 (active treasury operations ceiling), 12 (serviços e fundos autónomos: reporting,
guarantees, borrowing), 16 (dispensa de concurso), 17 (20 % excess over procurement thresholds), 19 (spending-power
limits), 22 (subsidy to honorary consuls), 24 (Porto Santo settlement subsidy), 27 (short-term borrowing of the
health bodies), 36 (1993 collections).

## Modelling choices and readings
* Money in escudos (`Int`); 1 conto = 1 000 escudos. Rates in milli-percent (`Law.Common.Rate`).
* Art. 12 n.º 3 refers to the guarantee limit of art. 10 n.º 2 (1,5 milhões de contos, outside the batch, read from
  the DB): defined locally as `art10_n2_nonFinancialGuaranteeLimit`.
* Art. 6 n.º 2 operations count against the art. 11 ceiling; art. 12 n.º 4 and art. 27 n.º 1 borrowings count
  against the art. 9 ceiling. Modelled as one shared total per ceiling (`art6_within_art11`, `art9_shared`).
* Art. 9: the State-Budget-for-1994 debt limits are an external `Bool` input; the BEI sub-ceiling (14 milhões de
  contos) is a part of the 19 milhões, not additional (`art9_external_le_total`).
* Art. 16 n.º 2: the exception for alínea i) covers only "obtenção de estudos", so i) is split in two cases;
  ordering studies (encomenda) still needs three consultations while obtaining them does not
  (`art16_studies_split`). Cases d) and g) always need three consultations when both concursos are dispensed.
  "Conveniência para o interesse da Região" and the factual alíneas are `Bool` inputs.
* Art. 17 n.º 2: the excess is read as up to 120 % of the art. 15 threshold, inclusive; the art. 15 thresholds are a
  parameter (that article is outside the batch).
* Art. 19: `none` in n.º 2 means the body is not listed. N.º 2 does not list organs with only administrative
  autonomy (`art19_n2_AA_unlisted`); without art. 21 of DL 211/79 (not read) this is a note, not a finding.
  Both columns of n.º 1 and the n.º 2 list are monotone along the hierarchy (`art19_n1_monotone`).
* Art. 22: the subsidy is a reimbursement, so it is capped by both 2 000 000$00 and the imposto automóvel actually
  paid. "Decorridos cinco anos" read as reached on the fifth anniversary of the acquisition (same day and month;
  a 29 February acquisition is not specially handled).
* Art. 24: «há mais de um ano na ilha» is read from date to date (DL 47344/1966 [anexo] art. 279
  c)): from the day after the one on which the year ends, and not only when a thirteenth month of
  service is complete.
* Art. 5 n.º 4 and art. 36 are by their text limited to 1993/1994 (spent rules); formalized anyway, since they are
  computable.

## Findings
None.

## Left out
Art. 5 n.º 1 (authorisation under Lei 1/87 art. 14 and DL 384/87, not read), art. 6 n.º 1 (who may contract),
art. 12 n.os 1 and 2 (reporting duties without deadline), art. 16 n.º 3 (reference to EU directives), art. 27 n.º 2
(limit left to a portaria: parameter).
-/

namespace Law.Acts.DLR_11_1994_M.P007

open Law

/-- Escudos per conto. -/
def conto : Int := 1000

/-! ### Art. 5 — contratos-programa -/

/-- A programme or project executed by a local authority of the Region (art. 5 n.º 2). -/
structure LocalProject where
  inPDR : Bool                 -- included in the Plano de Desenvolvimento Regional
  fundedFEDER_REGIS_ENVIREG : Bool
  start : Date
  assumedByRegion : Bool       -- assumed by the Region at the local authority's request (n.º 3)
  cost : Int                   -- escudos

/-- Source: DLR 11/1994/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Regional co-financing cap: 25 %. -/
def art5_coFinancingRate : Rate := 25000

/-- Source: DLR 11/1994/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Eligible project and regional share at most
25 % of its cost (compared exactly: `100 * share ≤ 25 * cost`). -/
def art5_coFinancingOk (p : LocalProject) (share : Int) : Bool :=
  p.inPDR && p.fundedFEDER_REGIS_ENVIREG && 0 ≤ share && share * 100000 ≤ p.cost * art5_coFinancingRate

/-- Source: DLR 11/1994/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Cut-off date for the dispensation. -/
def art5_cutoff : Date := ⟨1993, 12, 31⟩

/-- Source: DLR 11/1994/M [corpo] art. 5 n.os 2 e 3 (vigor 1900-01-01). Whether a contrato-programa or acordo de
colaboração is needed: dispensed if started by 31-12-1993 or assumed by the Region. -/
def art5_contractRequired (p : LocalProject) : Bool :=
  !(decide (p.start ≤ art5_cutoff)) && !p.assumedByRegion

/-- Source: DLR 11/1994/M [corpo] art. 5 n.º 4 (vigor 1900-01-01). A 1993 contract not ended in 1993 stays in force
in 1994 without formalities; charges unpaid by the 1993 budget are rescheduled to 1994. Returns
(in force in 1994, amount rescheduled to the 1994 budget). -/
def art5_contract1993 (signedYear endYear : Nat) (charges paid1993 : Int) : Bool × Int :=
  if signedYear = 1993 ∧ endYear ≠ 1993 then (true, max 0 (charges - paid1993)) else (false, 0)

theorem art5_contract_iff (p : LocalProject) :
    art5_contractRequired p = true ↔ art5_cutoff < p.start ∧ p.assumedByRegion = false := by
  unfold art5_contractRequired
  show (!(decide (p.start.key ≤ art5_cutoff.key)) && !p.assumedByRegion) = true ↔
    art5_cutoff.key < p.start.key ∧ p.assumedByRegion = false
  cases p.assumedByRegion <;> simp

/-! ### Arts. 6 and 11 — active treasury operations -/

/-- Source: DLR 11/1994/M [corpo] art. 11 (vigor 1900-01-01). Ceiling of active operations: 3 milhões de contos. -/
def art11_ceiling : Int := 3000000 * conto

/-- Source: DLR 11/1994/M [corpo] art. 11 (vigor 1900-01-01). Total active operations within the ceiling. -/
def art11_ok (total : Int) : Bool := decide (total ≤ art11_ceiling)

/-- An active operation for a reequilíbrio financeiro contract (art. 6 n.º 2). -/
structure ReequilibrioOp where
  months : Nat
  interestCharged : Bool
  repaymentDue : Bool
  significantlyBetterThanBanks : Bool   -- judgment: "condições significativamente mais vantajosas"
  amount : Int

/-- Source: DLR 11/1994/M [corpo] art. 6 n.º 2 (vigor 1900-01-01). The operation must last more than one year,
carry interest and a repayment duty, be significantly more favourable than bank terms, and fit (together with the
other active operations) in the art. 11 ceiling. -/
def art6_opOk (op : ReequilibrioOp) (otherActiveOps : Int) : Bool :=
  decide (op.months > 12) && op.interestCharged && op.repaymentDue && op.significantlyBetterThanBanks &&
    art11_ok (otherActiveOps + op.amount)

theorem art6_within_art11 (op : ReequilibrioOp) (other : Int) (h : art6_opOk op other = true) :
    other + op.amount ≤ 3000000000 := by
  simp [art6_opOk, art11_ok, art11_ceiling, conto] at h
  omega

theorem art6_one_year_excluded (op : ReequilibrioOp) (other : Int) (h : op.months = 12) :
    art6_opOk op other = false := by
  simp [art6_opOk, h]

/-! ### Arts. 9, 12 n.º 4 and 27 — borrowing ceiling -/

/-- Source: DLR 11/1994/M [corpo] art. 9 (vigor 1900-01-01). Amortizable-loan ceiling: 19 milhões de contos. -/
def art9_ceiling : Int := 19000000 * conto

/-- Source: DLR 11/1994/M [corpo] art. 9 (vigor 1900-01-01). Part that may be external loans from the BEI:
14 milhões de contos. -/
def art9_externalBEI : Int := 14000000 * conto

/-- Borrowing that counts against the art. 9 ceiling. -/
structure Borrowing where
  regionalGovernment : Int      -- art. 9 loans (escudos)
  externalBEI : Int             -- of which external loans from the BEI
  servicesCredit : Int          -- art. 12 n.º 4: credit of regional services and SFA, incl. leasing
  healthShortTerm : Int         -- art. 27 n.º 1: Centro Hospitalar do Funchal and Centro Regional de Saúde

/-- Source: DLR 11/1994/M [corpo] art. 9 (vigor 1900-01-01). Art. 9 ceiling, BEI sub-ceiling, and the
State-Budget-1994 debt limits (external input); arts. 12 n.º 4 and 27 n.º 1 borrowings concur for the same ceiling. -/
def art9_ok (b : Borrowing) (withinStateBudgetLimits : Bool) : Bool :=
  withinStateBudgetLimits && decide (0 ≤ b.externalBEI) && decide (b.externalBEI ≤ b.regionalGovernment) &&
    decide (b.externalBEI ≤ art9_externalBEI) &&
    decide (b.regionalGovernment + b.servicesCredit + b.healthShortTerm ≤ art9_ceiling)

/-- Source: DLR 11/1994/M [corpo] art. 12 n.º 4 (vigor 1900-01-01). Credit of any form (incl. leasing) by regional
services and SFA needs prior authorisation of the Secretário Regional das Finanças and concurs for the art. 9 limit. -/
def art12_n4_creditOk (authorised : Bool) (b : Borrowing) (stateLimits : Bool) : Bool :=
  authorised && art9_ok b stateLimits

/-- Source: DLR 11/1994/M [corpo] art. 27 n.º 1 (vigor 1900-01-01). Short-term loans of the two health bodies:
to cover treasury deficits, within the portaria limit (n.º 2, parameter), no net increase of regional public debt,
and concurring for the art. 9 limit. -/
def art27_loanOk (forTreasuryDeficit : Bool) (portariaLimit : Int) (netDebtIncrease : Int)
    (b : Borrowing) (stateLimits : Bool) : Bool :=
  forTreasuryDeficit && decide (b.healthShortTerm ≤ portariaLimit) && decide (netDebtIncrease ≤ 0) &&
    art9_ok b stateLimits

theorem art9_external_le_total (b : Borrowing) (s : Bool) (h : art9_ok b s = true)
    (hs : 0 ≤ b.servicesCredit) (hh : 0 ≤ b.healthShortTerm) :
    b.externalBEI ≤ b.regionalGovernment ∧ b.regionalGovernment ≤ 19000000000 := by
  simp [art9_ok, art9_ceiling, art9_externalBEI, conto] at h
  omega

/-- Every escudo borrowed by services or health bodies reduces the room for the Government's own loans. -/
theorem art9_shared (b : Borrowing) (s : Bool) (h : art9_ok b s = true) :
    b.regionalGovernment ≤ 19000000000 - b.servicesCredit - b.healthShortTerm := by
  simp [art9_ok, art9_ceiling, art9_externalBEI, conto] at h
  omega

/-! ### Art. 12 n.º 3 — guarantees by SFA -/

/-- Source: DLR 11/1994/M [corpo] art. 10 n.º 2 (vigor 1900-01-01). Limit for avales or other guarantees on
non-financial operations: 1,5 milhões de contos. -/
def art10_n2_nonFinancialGuaranteeLimit : Int := 1500000 * conto

/-- Source: DLR 11/1994/M [corpo] art. 12 n.º 3 (vigor 1900-01-01). Guarantees in favour of third parties by SFA and
public institutes need prior authorisation of the Secretário Regional das Finanças and obey the art. 10 n.º 2
limit (total guarantees counted against it). -/
def art12_n3_guaranteeOk (authorised : Bool) (totalUnderArt10n2 : Int) : Bool :=
  authorised && decide (totalUnderArt10n2 ≤ art10_n2_nonFinancialGuaranteeLimit)

/-! ### Art. 16 — dispensa de concurso -/

/-- The circumstances of art. 16 n.º 1; alínea i) split into ordering (`i_order`) and obtaining (`i_obtain`). -/
inductive Circ
  | a | b | c | d | e | f | g | h | i_order | i_obtain
  deriving DecidableEq, Repr

/-- Source: DLR 11/1994/M [corpo] art. 16 n.º 1 d) (vigor 1900-01-01). The last concurso for the same purpose by
the same service, held less than a year ago, was deserted or had only unacceptable bids. -/
def art16_d_holds (sameServiceSamePurpose lessThanYearAgo desertedOrUnacceptable : Bool) : Bool :=
  sameServiceSamePurpose && lessThanYearAgo && desertedOrUnacceptable

/-- Source: DLR 11/1994/M [corpo] art. 16 n.º 1 (vigor 1900-01-01). Dispensation possible when the regional
interest is verified and some listed circumstance occurs. -/
def art16_dispensable (regionalInterest : Bool) (present : List Circ) : Bool :=
  regionalInterest && !present.isEmpty

/-- Required procedure after dispensation decisions. -/
inductive Procedure
  | publicTender | limitedTender | threeConsultations | noConsultationRequired
  deriving DecidableEq, Repr

/-- Source: DLR 11/1994/M [corpo] art. 16 n.º 2 (vigor 1900-01-01). Cases exempt from the three-entity
consultation: a), b), c), e), f), h) and i) as to obtaining studies. -/
def art16_noConsultCase : Circ → Bool
  | .a | .b | .c | .e | .f | .h | .i_obtain => true
  | _ => false

/-- Source: DLR 11/1994/M [corpo] art. 16 n.º 2 (vigor 1900-01-01). If the public concurso is dispensed a limited
one is due, unless also dispensed; then consultation of three entities, save in the exempt cases. -/
def art16_procedure (publicDispensed limitedDispensed : Bool) (ground : Circ) : Procedure :=
  if !publicDispensed then .publicTender
  else if !limitedDispensed then .limitedTender
  else if art16_noConsultCase ground then .noConsultationRequired
  else .threeConsultations

theorem art16_studies_split :
    art16_procedure true true .i_order = .threeConsultations ∧
    art16_procedure true true .i_obtain = .noConsultationRequired := by decide

theorem art16_d_g_always_consult (k : Circ) (hc : k = .d ∨ k = .g) :
    art16_procedure true true k = .threeConsultations := by
  rcases hc with rfl | rfl <;> decide

/-! ### Art. 17 — adjudication value and 20 % excess -/

/-- Source: DLR 11/1994/M [corpo] art. 17 n.º 1 (vigor 1900-01-01). The value compared with the art. 15 thresholds is
the final award value without VAT. -/
def art17_relevantValue (awardWithVAT vat : Int) : Int := awardWithVAT - vat

/-- Source: DLR 11/1994/M [corpo] art. 17 n.º 2 (vigor 1900-01-01). The award may exceed the threshold by up to
20 % in exceptional, reasoned cases with authorisation of the Plenário do Conselho do Governo, when a) prices were
expected within the limit and b) cancelling and reopening would bring high costs (cumulative). -/
def art17_awardOk (threshold value : Int) (exceptionalReasoned plenaryAuth expectedWithin highCostOfReopening : Bool) :
    Bool :=
  decide (value ≤ threshold) ||
    (exceptionalReasoned && plenaryAuth && expectedWithin && highCostOfReopening &&
      decide (value * 100 ≤ threshold * 120))

theorem art17_cap (t v : Int) (e p a b : Bool) (h : art17_awardOk t v e p a b = true) (ht : 0 ≤ t) :
    v * 100 ≤ t * 120 := by
  simp [art17_awardOk] at h
  omega

/-- Without either cumulative condition, no excess is allowed. -/
theorem art17_needs_both (t v : Int) (e p : Bool) (hv : t < v) :
    art17_awardOk t v e p false true = false ∧ art17_awardOk t v e p true false = false := by
  simp [art17_awardOk]
  omega

/-! ### Art. 19 — spending-power limits -/

/-- A spending limit: up to an amount (escudos), or unlimited. -/
inductive Limit
  | upTo (n : Int)
  | unlimited
  deriving DecidableEq, Repr

def Limit.le : Limit → Limit → Bool
  | .upTo a, .upTo b => decide (a ≤ b)
  | _, .unlimited => true
  | .unlimited, .upTo _ => false

/-- Authorising bodies of art. 19. -/
inductive Body
  | directorRegional | adminAutonomy | adminFinAutonomy | secretarioRegional | presidente | conselho
  deriving DecidableEq, Repr

/-- Source: DLR 11/1994/M [corpo] art. 19 n.º 1 (vigor 1900-01-01). Limits for DL 211/79 art. 20 n.º 1 and n.º 2
(first and second component). -/
def art19_n1 : Body → Limit × Limit
  | .directorRegional   => (.upTo 940000, .upTo 4680000)
  | .adminAutonomy      => (.upTo 2400000, .upTo 23400000)
  | .adminFinAutonomy   => (.upTo 4700000, .upTo 46800000)
  | .secretarioRegional => (.upTo 46800000, .upTo 120000000)
  | .presidente         => (.upTo 120000000, .unlimited)
  | .conselho           => (.unlimited, .unlimited)

/-- Source: DLR 11/1994/M [corpo] art. 19 n.º 2 (vigor 1900-01-01). Limits for DL 211/79 art. 21; `none` = body not
listed. -/
def art19_n2 : Body → Option Limit
  | .directorRegional   => some (.upTo 3500000)
  | .adminFinAutonomy   => some (.upTo 3500000)
  | .secretarioRegional => some (.upTo 46800000)
  | .presidente         => some (.upTo 120000000)
  | .conselho           => some .unlimited
  | .adminAutonomy      => none

/-- Source: DLR 11/1994/M [corpo] art. 19 n.º 1 (vigor 1900-01-01). May the body authorise `x` under the given
component? -/
def art19_mayAuthorise (l : Limit) (x : Int) : Bool := Limit.le (.upTo x) l

def bodyRank : Body → Nat
  | .directorRegional => 0 | .adminAutonomy => 1 | .adminFinAutonomy => 2
  | .secretarioRegional => 3 | .presidente => 4 | .conselho => 5

def allBodies : List Body :=
  [.directorRegional, .adminAutonomy, .adminFinAutonomy, .secretarioRegional, .presidente, .conselho]

/-- Both columns of n.º 1 increase along the hierarchy. -/
theorem art19_n1_monotone :
    allBodies.all (fun x => allBodies.all (fun y =>
      !(decide (bodyRank x ≤ bodyRank y)) ||
        ((art19_n1 x).1.le (art19_n1 y).1 && (art19_n1 x).2.le (art19_n1 y).2))) = true := by decide

/-- In each row the second limit of n.º 1 is at least the first. -/
theorem art19_n1_second_ge_first :
    allBodies.all (fun x => (art19_n1 x).1.le (art19_n1 x).2) = true := by decide

/-- N.º 2 does not list organs with only administrative autonomy (note). -/
theorem art19_n2_AA_unlisted : art19_n2 .adminAutonomy = none := rfl

/-! ### Art. 22 — honorary consuls -/

/-- Source: DLR 11/1994/M [corpo] art. 22 n.º 1 (vigor 1900-01-01). Subsidy ceiling: 2 000 000$00. -/
def art22_cap : Int := 2000000

/-- Source: DLR 11/1994/M [corpo] art. 22 n.os 1 e 2 (vigor 1900-01-01). Maximum subsidy: reimbursement of the
imposto automóvel paid on a vehicle for consular service, by a consul seated in the Region, at most 2 000 000$00. -/
def art22_maxSubsidy (seatedInRegion forConsularService : Bool) (iaPaid : Int) : Int :=
  if seatedInRegion && forConsularService then max 0 (min iaPaid art22_cap) else 0

/-- Source: DLR 11/1994/M [corpo] art. 22 n.º 3 (vigor 1900-01-01). End of the five-year lock (anniversary). -/
def art22_lockEnd (acq : Date) : Date := ⟨acq.y + 5, acq.m, acq.d⟩

/-- Source: DLR 11/1994/M [corpo] art. 22 n.º 3 (vigor 1900-01-01). The vehicle may be sold, and another subsidy for
the same purpose granted, only once five years have elapsed since acquisition. -/
def art22_freeAt (acq t : Date) : Bool := decide (art22_lockEnd acq ≤ t)

theorem art22_subsidy_bounds (s f : Bool) (ia : Int) :
    0 ≤ art22_maxSubsidy s f ia ∧ art22_maxSubsidy s f ia ≤ 2000000 ∧
      art22_maxSubsidy s f ia ≤ max 0 ia := by
  unfold art22_maxSubsidy art22_cap
  split <;> omega

/-- The lock still runs the day before the fifth anniversary. -/
theorem art22_locked_before : art22_freeAt ⟨1994, 6, 1⟩ ⟨1999, 5, 31⟩ = false ∧
    art22_freeAt ⟨1994, 6, 1⟩ ⟨1999, 6, 1⟩ = true := by decide

/-! ### Art. 24 — Porto Santo -/

/-- Source: DLR 11/1994/M [corpo] art. 24 n.º 2 (vigor 1900-01-01). Subsidy rate: 30 % of the salary. -/
def art24_rate : Rate := 30000

/-- Source: DLR 11/1994/M [corpo] art. 24 n.os 1 e 2 (vigor 1900-01-01). Settlement subsidy for staff serving in
Porto Santo for more than one year: 30 % of the table salary (exact, in units of 10⁻⁵ escudo). -/
def art24SubsidyScaled (inPortoSantoSince today : Date) (salary : Int) : Int :=
  if Law.Prazos.addMonths inPortoSantoSince 12 < today then scaled salary art24_rate else 0

/-- Nothing up to the day the year ends, the full 30 % from any later day. -/
theorem art24_cliff (since last later : Date) (s : Int)
    (h : ¬ Law.Prazos.addMonths since 12 < last) (h' : Law.Prazos.addMonths since 12 < later) :
    art24SubsidyScaled since last s = 0 ∧ art24SubsidyScaled since later s = s * 30000 := by
  simp [art24SubsidyScaled, h, h', scaled, art24_rate]

/-- In Porto Santo since 10 January 2025: the subsidy is due from 11 January 2026 on. -/
example : [10, 11].map (fun d => art24SubsidyScaled ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩ 1000) =
    [0, 30000000] := by
  decide

/-! ### Art. 36 — 1993 collections -/

/-- Source: DLR 11/1994/M [corpo] art. 36 (vigor 1900-01-01). Deposit deadline for 1993 collections. -/
def art36_depositDeadline : Date := ⟨1994, 3, 31⟩

/-- Source: DLR 11/1994/M [corpo] art. 36 (vigor 1900-01-01). Revenue deposited by 31-03-1994 relating to
collections made in 1993 may be booked as of 31-12-1993. -/
def art36_bookableIn1993 (collectionYear : Nat) (deposit : Date) : Bool :=
  collectionYear == 1993 && decide (deposit ≤ art36_depositDeadline)

example : art36_bookableIn1993 1993 ⟨1994, 3, 31⟩ = true ∧ art36_bookableIn1993 1993 ⟨1994, 4, 1⟩ = false := by
  decide

end Law.Acts.DLR_11_1994_M.P007
