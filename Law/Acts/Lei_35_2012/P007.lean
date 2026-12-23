import Law.Common
import Law.Prazos.Counting

/-!
# Lei 35/2012 — compensation fund for the universal service of electronic communications, batch 007

## Articles formalized (all [corpo])
7 (who must contribute: ≥ 1 % of the sector's eligible turnover; USP providers; group = one company),
10 (allocation of net costs in proportion to eligible turnover, after the n.º 2 deductions; entity-level
split inside a group), 12 (payment within 20 working days, extension ≤ 10 working days, set-off for the
USP provider), 14 (transfer to the USP providers within 15 months of the year end; pro-rata payment of
what is available; late deposits within 10 working days; late-payment interest passed through),
15 (annual declaration by 30 June; cessation declarations within 15 working days), 17 (funding of
pre-tender net costs: cumulative conditions, preliminary calculation by end of October, request within
5 working days), 18 (extraordinary contribution 2013–2016: 1 % threshold, 3 % of turnover capped by the
pro-rata share of net costs), 20 (instalments: request ≥ 5 working days before the deadline, ≤ 5 years,
each ≥ 1/5, interest, guarantee, acceleration), 21 (transfer of the extraordinary contribution).

## Modelling choices and readings
* Money and turnover are non-negative cents as `Nat` (all amounts in these articles are non-negative);
  rates in milli-percent (`Rate` convention of `Law.Common`). Rounding is never specified: shares use
  floor division and the cap comparison of art. 18 is also stated exactly (cross-multiplied).
* Working-day periods use `Law.Prazos.addC` over a calendar `C : Cal` (`C.biz`), day numbers being
  `Date.toDays`; the law does not specify the counting regime beyond "dias úteis".
* "1 % do volume de negócios elegível global do setor" is the art. 9 weight `Vi / ΣVi`
  (Source line below; art. 9 n.º 2: a group's turnover is the sum of its entities'), tested as
  `ΣV ≤ 100·V` (≥ 1 %, inclusive).
* Art. 7 n.º 3 / 18 n.º 3: the list a)–d) of interdependence ties is open ("nomeadamente"); the
  "unidade económica" test is a judgment input, evaluated at 31 December of the relevant year.
* Art. 10 n.º 2: if the deductions exceed the net costs the text does not say what happens; `Nat`
  subtraction gives 0 to allocate (nothing is refunded). Note.
* Art. 14 n.º 1 / 21 n.º 1: "15 meses após o termo do ano civil" Y = 31 March of Y+2.
* Art. 15 n.º 4: for a cessation before 30 June the previous-year declaration is due "no prazo de
  15 dias úteis". Two readings: n.º 4 replaces n.º 1 for the ceasing company (R1), or both apply and
  the earlier date controls (R2). `cessation_readings_differ`: for every calendar they differ whenever
  the cessation falls in the 15 days before 30 June (R1 then ends after 30 June). Note, not a finding:
  either way a declaration is due within a few weeks.
* Art. 20 n.º 4: whether "o valor de cada prestação" includes the n.º 3 interest is not said; the
  1/5 floor is applied to the capital part. `instalments_at_most_five`: the 1/5 floor alone already
  implies at most five annual instalments, so the five-year cap adds nothing to a plan of annual
  instalments (note).

## Notes (not findings)
* Art. 7 n.º 2 (USP providers are included if they reach the n.º 1 threshold) adds nothing to n.º 1
  (`usp_clause_adds_nothing`); it is a clarification.
* Art. 7 n.º 1 obliges at most 100 companies in any year (`obliged_at_most_100`).
* Art. 10: with floor rounding the shares never exceed the amount to allocate (`shares_le_net`).
* Art. 12 n.ºs 2–3 use strict inequalities, so set-off cannot be authorised when compensation and
  contribution are equal (`setoff_unavailable_at_equality`); since the net position is the same with or
  without set-off (`setoff_preserves_net`) this changes nothing of substance.
* Art. 14 n.º 3: the pro-rata payment never gives a provider more than it is owed
  (`proRata_le_owed`).
* Art. 18 n.ºs 5–6: both limits are proportional to the entity's turnover, so the 3 % cap binds either
  for every contributing entity or for none (`extra_cap_uniform`); when it binds the fund collects less
  than the approved net costs. This is the statute's own design ("com os limites"). Art. 18 is limited
  by its text to the years 2013–2016 and is spent; it is encoded with that year condition.
* The DB "vigor 1900-01-01" of several articles is a DB artefact.

## Findings
None.

## Left out
Art. 15 n.º 3 (sanction: sends to Lei 5/2004 art. 108 / 113 n.º 2 mm), not read here) and n.º 5 (CSC
liquidation rules) are only a `Bool` breach flag / not encoded; the interest rates of art. 13 n.º 1
(LGT) and art. 20 n.º 3 (CC art. 559 n.º 1) are parameters.
-/

namespace Law.Acts.Lei_35_2012.P007

open Law Law.Prazos

/-! ## Turnover, weight and obligation to contribute (arts. 7, 9) -/

/-- Sum of a list of amounts. -/
def lsum : List Nat → Nat
  | [] => 0
  | v :: vs => v + lsum vs

/-- Source: Lei 35/2012 [corpo] art. 9 n.º 2 (vigor 1900-01-01). A company made of several entities
has as eligible turnover the sum of its entities' eligible turnovers. -/
def groupTurnover (entities : List Nat) : Nat := lsum entities

/-- Interdependence ties between legally distinct entities (art. 7 n.º 3 a)–d), art. 18 n.º 3 a)–d)),
assessed at 31 December of the relevant year. The list is open ("nomeadamente"): `economicUnit`
is the judgment that the entities otherwise form an economic unit. -/
structure Ties where
  majorityCapital : Bool
  majorityVotes : Bool
  appointMajority : Bool
  managementPower : Bool
  economicUnit : Bool

/-- Source: Lei 35/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Entities are one single company when
they form an economic unit or have one of the interdependence ties a)–d) on 31 December of the cost year. -/
def Ties.singleCompany (t : Ties) : Bool :=
  t.economicUnit || t.majorityCapital || t.majorityVotes || t.appointMajority || t.managementPower

/-- Source: Lei 35/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). A company offering public networks or
publicly available services in Portugal must contribute iff its eligible turnover in the cost year is
≥ 1 % of the sector's global eligible turnover (`total`), i.e. `total ≤ 100·v`. -/
def obliged (v total : Nat) : Bool := decide (total ≤ 100 * v)

/-- Source: Lei 35/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The USP provider(s) are included among
the contributors provided their eligible turnover reaches the n.º 1 threshold. -/
def obligedIncludingUsp (isUsp : Bool) (v total : Nat) : Bool :=
  obliged v total || (isUsp && decide (total ≤ 100 * v))

theorem usp_clause_adds_nothing (isUsp : Bool) (v total : Nat) :
    obligedIncludingUsp isUsp v total = obliged v total := by
  cases isUsp <;> simp [obligedIncludingUsp, obliged]

/-- Number of obliged companies in a list of company turnovers. -/
def obligedCount (total : Nat) : List Nat → Nat
  | [] => 0
  | v :: vs => (if total ≤ 100 * v then 1 else 0) + obligedCount total vs

theorem obligedCount_mul_le (total : Nat) :
    ∀ l : List Nat, obligedCount total l * total ≤ 100 * lsum l
  | [] => by simp [obligedCount, lsum]
  | v :: vs => by
    have ih := obligedCount_mul_le total vs
    simp only [obligedCount, lsum]
    split
    · rw [Nat.add_mul, Nat.one_mul, Nat.mul_add]; omega
    · rw [Nat.zero_add, Nat.mul_add]; omega

/-- Art. 7 n.º 1 with the art. 9 total (sum over every company of the sector): at most 100 companies
are ever obliged to contribute. -/
theorem obliged_at_most_100 (l : List Nat) (h : 0 < lsum l) :
    obligedCount (lsum l) l ≤ 100 := by
  have := obligedCount_mul_le (lsum l) l
  exact Nat.le_of_mul_le_mul_right (by omega) h

/-! ## Allocation of the net costs (art. 10) -/

/-- Source: Lei 35/2012 [corpo] art. 10 n.º 2 a)–e) (vigor 2015-09-11). Amounts deducted from the net
costs: remuneration paid to the State under the USP contract, contractual fines, fund income, interest of
arts. 11 n.º 7 and 13 n.º 1, other revenues assigned by law (the last four only if available in the fund
when the levying procedure starts). -/
structure Deductions where
  stateRemuneration : Nat
  finesAvailable : Nat
  fundIncomeAvailable : Nat
  interestAvailable : Nat
  otherRevenueAvailable : Nat

def Deductions.total (d : Deductions) : Nat :=
  d.stateRemuneration + d.finesAvailable + d.fundIncomeAvailable + d.interestAvailable +
    d.otherRevenueAvailable

/-- Source: Lei 35/2012 [corpo] art. 10 n.º 2 (vigor 2015-09-11). Net costs to allocate after the
deductions (0 if the deductions exceed the costs; the text is silent on that case). -/
def netToAllocate (netCosts : Nat) (d : Deductions) : Nat := netCosts - d.total

/-- Source: Lei 35/2012 [corpo] art. 10 n.º 1 (vigor 2015-09-11). Share of an obliged company (or of an
entity of an obliged company, n.º 3) with eligible turnover `v`, when `S` is the total eligible turnover
of all contributors: `net · v / S` (floor; rounding not specified). -/
def share (net v S : Nat) : Nat := net * v / S

/-- Source: Lei 35/2012 [corpo] art. 10 n.º 3 (vigor 2015-09-11). Each legally autonomous entity of an
obliged company pays in proportion to its own turnover, even if its own weight is below 1 %; entities of a
non-obliged company pay nothing. -/
def entityShare (companyObliged : Bool) (net vEntity S : Nat) : Nat :=
  if companyObliged then share net vEntity S else 0

theorem sum_div_le (S : Nat) (hS : 0 < S) :
    ∀ l : List Nat, lsum (l.map (· / S)) ≤ lsum l / S
  | [] => by simp [lsum]
  | a :: as => by
    have ih := sum_div_le S hS as
    simp only [List.map, lsum]
    apply (Nat.le_div_iff_mul_le hS).2
    have h1 : a / S * S ≤ a := Nat.div_mul_le_self a S
    have h2 : lsum as / S * S ≤ lsum as := Nat.div_mul_le_self _ S
    have h3 : lsum (as.map (· / S)) * S ≤ lsum as / S * S := Nat.mul_le_mul_right S ih
    rw [Nat.add_mul]; omega

theorem lsum_map_mul (net : Nat) : ∀ l : List Nat, lsum (l.map (net * ·)) = net * lsum l
  | [] => by simp [lsum]
  | a :: as => by simp only [List.map, lsum, lsum_map_mul net as, Nat.mul_add]

/-- Art. 10 n.º 1: with floor rounding the shares of all contributors never exceed the amount to allocate. -/
theorem shares_le_net (net : Nat) (l : List Nat) (h : 0 < lsum l) :
    lsum (l.map (fun v => share net v (lsum l))) ≤ net := by
  have := sum_div_le (lsum l) h (l.map (net * ·))
  rw [List.map_map, lsum_map_mul, Nat.mul_div_cancel _ h] at this
  exact this

/-! ## Payment and set-off (art. 12) -/

/-- Source: Lei 35/2012 [corpo] art. 12 n.ºs 1 e 4 (vigor 1900-01-01). Payment deadline: 20 working days
after notification (day `notif`) of the art. 11 n.º 5 decision, extended on request, exceptionally and on
grounds (`extensionGranted`, ICP-ANACOM judgment), by at most 10 working days. -/
def paymentDeadline (C : Cal) (notif : Nat) (extensionGranted : Bool) (ext : Nat) : Nat :=
  addC C.biz notif (20 + (if extensionGranted then min ext 10 else 0))

theorem paymentDeadline_le_30 (C : Cal) (notif : Nat) (g : Bool) (ext : Nat) :
    paymentDeadline C notif g ext ≤ addC C.biz notif 30 := by
  unfold paymentDeadline
  apply addC_mono_k
  split <;> omega

/-- Source: Lei 35/2012 [corpo] art. 12 n.ºs 2–3 (vigor 1900-01-01). Flows of a USP provider that is also
a contributor: (paid to the fund, received from the fund). With ICP-ANACOM's authorisation, compensation
above the contribution → no payment and the compensation is reduced by the contribution (n.º 2);
compensation below the contribution → the contribution is paid net of the compensation (n.º 3). -/
def uspFlows (authorised : Bool) (comp contrib : Nat) : Nat × Nat :=
  if authorised && decide (contrib < comp) then (0, comp - contrib)
  else if authorised && decide (comp < contrib) then (contrib - comp, 0)
  else (contrib, comp)

theorem setoff_preserves_net (a : Bool) (comp contrib : Nat) :
    ((uspFlows a comp contrib).2 : Int) - (uspFlows a comp contrib).1 = (comp : Int) - contrib := by
  unfold uspFlows
  cases a <;> simp only [Bool.false_and, Bool.true_and]
  · rfl
  · by_cases h1 : contrib < comp
    · simp [h1]; omega
    · by_cases h2 : comp < contrib
      · simp [h1, h2]; omega
      · simp [h1, h2]

theorem setoff_unavailable_at_equality (x : Nat) : uspFlows true x x = uspFlows false x x := by
  simp [uspFlows]

/-! ## Transfers to the USP providers (art. 14) -/

/-- Source: Lei 35/2012 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The compensation for cost year `y` is
transferred by 15 months after the end of `y`, i.e. by 31 March of `y + 2` (later only if contributions
are paid late). -/
def transferDeadline (y : Nat) : Date := ⟨y + 2, 3, 31⟩

/-- Source: Lei 35/2012 [corpo] art. 14 n.ºs 2–3 (vigor 1900-01-01). Late contributions do not delay
payment of what is available; with several providers the available amount is split in proportion to what
each is owed (`owed` / `totalOwed`). -/
def proRata (available owed totalOwed : Nat) : Nat :=
  if available ≥ totalOwed then owed else available * owed / totalOwed

theorem proRata_le_owed (available owed totalOwed : Nat) : proRata available owed totalOwed ≤ owed := by
  unfold proRata
  split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    exact Nat.mul_le_mul_right _ (by omega : available ≤ totalOwed)

/-- Source: Lei 35/2012 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Amounts deposited after the n.º 1
deadline are transferred within 10 working days of their receipt (day `received`). -/
def lateDepositTransferBy (C : Cal) (received : Nat) : Nat := addC C.biz received 10

/-- Source: Lei 35/2012 [corpo] art. 14 n.º 5 (vigor 1900-01-01). When non-payment of contributions
prevents the transfer by the n.º 1 deadline, the late-payment interest (art. 13 n.º 1) actually received is
also paid to the provider(s). -/
def lateTransferAmount (delayedByNonPayment : Bool) (amount interestReceived : Nat) : Nat :=
  amount + (if delayedByNonPayment then interestReceived else 0)

/-! ## Information duties (art. 15) -/

/-- Source: Lei 35/2012 [corpo] art. 15 n.ºs 1–2 (vigor 2015-09-11). The declaration of turnover for
calendar year `y` (with the imputation to the calendar year when the fiscal year differs) is due by
30 June of `y + 1`. -/
def declarationDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: Lei 35/2012 [corpo] art. 15 n.º 3 (vigor 2015-09-11). Failing to declare on time is a breach of
the information duty (sanctioned under Lei 5/2004 as the article indicates). -/
def declarationBreach (filedDay : Option Nat) (deadlineDay : Nat) : Bool :=
  match filedDay with
  | none => true
  | some d => decide (deadlineDay < d)

/-- Source: Lei 35/2012 [corpo] art. 15 n.º 4 (vigor 2015-09-11). On cessation (day `c`) the declaration
for the current year is due within 15 working days. -/
def cessationCurrentDeadline (C : Cal) (c : Nat) : Nat := addC C.biz c 15

/-- Source: Lei 35/2012 [corpo] art. 15 n.º 4 (vigor 2015-09-11). A previous-year declaration is also due
on cessation iff it occurs before 30 June (`june30` = day number of 30 June of the cessation year). -/
def cessationPreviousDue (c june30 : Nat) : Bool := decide (c < june30)

/-- Reading R1: n.º 4 alone governs the previous-year declaration of a ceasing company. -/
def prevDeadlineR1 (C : Cal) (c : Nat) : Nat := addC C.biz c 15

/-- Reading R2: n.º 1 and n.º 4 both apply; the earlier deadline controls. -/
def prevDeadlineR2 (C : Cal) (c june30 : Nat) : Nat := min june30 (addC C.biz c 15)

theorem cessation_readings_differ (C : Cal) (c june30 : Nat) (h1 : c < june30) (h2 : june30 < c + 15) :
    cessationPreviousDue c june30 = true ∧ prevDeadlineR2 C c june30 = june30 ∧
      june30 < prevDeadlineR1 C c := by
  have := addC_ge C.biz c 15
  refine ⟨by simp [cessationPreviousDue, h1], ?_, ?_⟩
  · unfold prevDeadlineR2; omega
  · unfold prevDeadlineR1; omega

/-! ## Pre-tender net costs (art. 17) -/

/-- Source: Lei 35/2012 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The preliminary calculation of the net
costs of year `y` is due by the end of October of `y + 1`. -/
def prelimDeadline (y : Nat) : Date := ⟨y + 1, 10, 31⟩

/-- Facts of a claim for pre-tender net costs of cost year `year`. -/
structure PreTenderClaim where
  year : Nat
  /-- n.º 1 a): net costs found excessive by ICP-ANACOM after audit (its judgment). -/
  auditedExcessive : Bool
  /-- day on which the preliminary calculation was sent (n.º 3), if ever. -/
  prelimSent : Option Nat
  /-- day of notification of the final approval decision (n.º 4). -/
  approvalNotified : Nat
  /-- day on which the provider asked the Government for compensation (n.º 1 b), n.º 4), if ever. -/
  requested : Option Nat

/-- Source: Lei 35/2012 [corpo] art. 17 n.ºs 3 e 6 (vigor 1900-01-01). The preliminary calculation was
sent in time: by the end of October of the following year, a deadline not applicable to years before 2011. -/
def prelimInTime (k : PreTenderClaim) : Bool :=
  decide (k.year < 2011) ||
    match k.prelimSent with
    | none => false
    | some d => decide (d ≤ (prelimDeadline k.year).toDays)

/-- Source: Lei 35/2012 [corpo] art. 17 n.ºs 1, 4 e 5 (vigor 1900-01-01). The fund finances the pre-tender
net costs iff, cumulatively, they were found excessive after audit, the provider requested compensation
within 5 working days of notification of the approval, and the preliminary calculation was sent in time. -/
def preTenderFunded (C : Cal) (k : PreTenderClaim) : Bool :=
  k.auditedExcessive && prelimInTime k &&
    match k.requested with
    | none => false
    | some r => decide (r ≤ addC C.biz k.approvalNotified 5)

/-- Source: Lei 35/2012 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The amount compensated is the amount
approved by ICP-ANACOM (0 if not funded). -/
def preTenderAmount (C : Cal) (k : PreTenderClaim) (approved : Nat) : Nat :=
  if preTenderFunded C k then approved else 0

/-! ## Extraordinary contribution (art. 18) -/

/-- Source: Lei 35/2012 [corpo] art. 18 n.ºs 1–2 e 4 (vigor 2015-09-11). A company owes the extraordinary
contribution for year `y` iff `y ∈ {2013, …, 2016}` and its eligible turnover that year is not below 1 % of
the sector's (applies art. 7 n.º 2; the company is a group under n.º 3). -/
def extraObliged (y v total : Nat) : Bool :=
  decide (2013 ≤ y ∧ y ≤ 2016) && obliged v total

/-- Source: Lei 35/2012 [corpo] art. 18 n.º 7 (vigor 2015-09-11). Net costs considered: the approved costs
(art. 17 n.º 2) less the art. 19 n.º 4 interest and the other assigned revenues available in the fund. -/
def extraNet (approved interest otherRevenue : Nat) : Nat := approved - (interest + otherRevenue)

/-- Source: Lei 35/2012 [corpo] art. 18 n.ºs 5–6 (vigor 2015-09-11). Each entity pays 3 % of its eligible
turnover `v`, never more than its pro-rata share of the net costs among all contributors (`S` = their total
turnover). -/
def extraContribution (net v S : Nat) : Nat := min (3 * v / 100) (share net v S)

/-- Art. 18 n.ºs 5–6 (exact values): the 3 % limit is below the pro-rata share for one entity iff it is for
the whole set of contributors, so the cap binds for every contributing entity or for none. -/
theorem extra_cap_uniform (net v S : Nat) (hv : 0 < v) :
    (3 * v * S ≤ 100 * (net * v)) ↔ (3 * S ≤ 100 * net) := by
  have e1 : 3 * v * S = v * (3 * S) := by rw [Nat.mul_comm 3 v, Nat.mul_assoc]
  have e2 : 100 * (net * v) = v * (100 * net) := by
    rw [Nat.mul_comm net v, ← Nat.mul_assoc, Nat.mul_comm 100 v, Nat.mul_assoc]
  rw [e1, e2]
  exact Nat.mul_le_mul_left_iff hv

theorem extra_le_share (net v S : Nat) : extraContribution net v S ≤ share net v S := Nat.min_le_right _ _

/-! ## Payment of the extraordinary contribution in instalments (art. 20) -/

/-- The request for instalments must be made at least 5 working days before the payment deadline
(day `deadline`, art. 12 applied by n.º 1): 5 from the day of the request, which counts, to the eve
of the deadline («até cinco dias úteis antes da data limite para pagamento»).

Source: Lei 35/2012 [corpo] art. 20 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def instalmentRequestInTime (C : Cal) (request deadline : Nat) : Bool :=
  decide (addC C.biz (request - 1) 5 < deadline)

/-- For a deadline on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let deadline := Date.toDays ⟨2026, 3, 20⟩
    instalmentRequestInTime pt (Date.toDays ⟨2026, 3, 15⟩) deadline = false ∧
    instalmentRequestInTime pt (Date.toDays ⟨2026, 3, 13⟩) deadline = true := by decide +kernel

/-- Source: Lei 35/2012 [corpo] art. 20 n.º 4 (vigor 1900-01-01). A plan of annual capital instalments is
admissible iff it pays the whole contribution within five years and no instalment is below one fifth of the
contribution. -/
def planOk (total : Nat) (plan : List Nat) : Bool :=
  decide (lsum plan = total) && decide (plan.length ≤ 5) && plan.all (fun p => decide (total ≤ 5 * p))

theorem len_mul_le (total : Nat) :
    ∀ plan : List Nat, plan.all (fun p => decide (total ≤ 5 * p)) = true →
      plan.length * total ≤ 5 * lsum plan
  | [] => by simp
  | p :: ps => by
    intro h
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have ih := len_mul_le total ps h.2
    simp only [List.length_cons, lsum, Nat.succ_mul, Nat.mul_add]
    omega

/-- Art. 20 n.º 4: the one-fifth floor alone already limits a plan to at most five instalments. -/
theorem instalments_at_most_five (total : Nat) (plan : List Nat) (ht : 0 < total)
    (hsum : lsum plan = total) (hmin : plan.all (fun p => decide (total ≤ 5 * p)) = true) :
    plan.length ≤ 5 := by
  have := len_mul_le total plan hmin
  rw [hsum] at this
  exact Nat.le_of_mul_le_mul_right this ht

/-- Outstanding capital after the first `k` instalments. -/
def outstanding (total : Nat) (plan : List Nat) (k : Nat) : Nat := total - lsum (plan.take k)

/-- Source: Lei 35/2012 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Interest added to instalment `k + 1`:
the outstanding capital at the CC art. 559 n.º 1 rate `r` (parameter, milli-percent), in 10⁻⁵ cent. -/
def instalmentInterest (r : Rate) (total : Nat) (plan : List Nat) (k : Nat) : Int :=
  scaled (outstanding total plan k : Int) r

/-- Source: Lei 35/2012 [corpo] art. 20 n.º 5 (vigor 1900-01-01). The bank guarantee or surety insurance
must equal the amount still owed; it is released as instalments are paid. -/
def guaranteeRequired (total : Nat) (plan : List Nat) (k : Nat) : Nat := outstanding total plan k

/-- Source: Lei 35/2012 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Amount immediately due after a missed
instalment (number `k + 1`): every remaining instalment falls due at once. -/
def dueOnDefault (total : Nat) (plan : List Nat) (k : Nat) : Nat := outstanding total plan k

/-! ## Transfer of the extraordinary contribution (art. 21) -/

/-- Source: Lei 35/2012 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The compensation of the net costs
approved in year `y` is transferred by 15 months after the end of `y` (31 March of `y + 2`). -/
def extraTransferDeadline (y : Nat) : Date := ⟨y + 2, 3, 31⟩

/-- Source: Lei 35/2012 [corpo] art. 21 n.ºs 2 e 4 (vigor 1900-01-01). Every instalment after the first,
and every deposit after the n.º 1 deadline (art. 14 n.º 4), is passed on within 10 working days of its
receipt in the fund. -/
def extraInstalmentTransferBy (C : Cal) (received : Nat) : Nat := addC C.biz received 10

/-- Source: Lei 35/2012 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Amount transferred: the instalment or
contribution plus, where applicable, the art. 13 n.º 1 late-payment interest and the art. 20 n.º 3
instalment interest. -/
def extraTransferAmount (amount lateInterest instalmentInterest : Nat) : Nat :=
  amount + lateInterest + instalmentInterest

end Law.Acts.Lei_35_2012.P007
