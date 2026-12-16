import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2060: 2025 fuel subsidy for small aquaculture and salt production, fruit-and-vegetable
# programmes (2025 extension), livestock and Douro distillation aid, DGAV fees, Entroncamento cultural
# facilities, orthographic agreement (diphthongs), RCM 33/2000 annex (logradouros)

## Articles formalized
* Portaria 254/2025 art. 4 (small aquaculture: `0,5 × kW × mean days × unit reduction`, mean over the
  establishments, cap 30 % of energy costs), art. 5 (salt production: same formula, days capped at 180, diesel
  equipment equated), art. 6 (deadline 2025-09-15, ordering by date of complete application, no payment below 25 €,
  only the most powerful engine, repayment cases, alternative channel), art. 7 (budget 758 000 €).
* Portaria 288/2025 art. 4 (in 2025 the deadline of Portaria 54-F/2023 art. 27 n.º 1 runs to 30 September).
* Portaria 289-A/2025 art. 4 (budget 2 100 000 €), art. 5 (36 € / 24 € per bovine by the 24-month age line, 12 € per
  ovine or caprine, registered on 2025-08-01).
* Portaria 313-A/2025 art. 2 (budget 15 000 000 €), art. 5 (1 125 €/ha scaled by the average productivity; own
  average over the last five production years, or RDD average for newcomers and growers who exceeded the yield),
  art. 6 (8 working days from entry into force; certificate dispensed by consent; missing documents bar approval),
  art. 7 (rateio only on growers above 5 ha), art. 8 (communication within 8 working days), art. 10 (records kept
  3 years from payment).
* Portaria 304-A/2026 art. 4 (variation above 20 % needs a joint dispatch; no fall in annual DGAV revenue), art. 6
  (0,15 € reduction per tested pig with carcass ≥ 25 kg, not for exempt controlled-housing pigs), art. 8 (declaration
  by the 10th of the following month; oficioso assessment from DGAV data or the 3-year average), art. 9 (payment
  within 15 days of notification; prepayment at border control posts).
* Regulamento 191/2026 art. 4 (elements one month before; no rehearsal booking without them), art. 6 (payment by the
  penultimate working day before; withdrawal 10 days ahead; ticket discounts 50 % / 20 % / 30 %), art. 10 (free use,
  request 180 days ahead, offered piece), art. 11 (minimum 2 weeks unless agreed), art. 27 (loans of 30 days
  renewable by an equal period; exit conditions).
* RAR 26/1991 Base VII (closed lists of oral and nasal diphthong graphemes; `am` only in verb forms).
* RCM 33/2000 art. 11 (logradouros: no annexes, no deposits, at most 40 % impermeabilized).

## Modelling choices and readings
* Money in cents. Portaria 254/2025: power in watts, the unit reduction `u` in 1/100 cent per litre, so the subsidy
  in cents is `W · days · u / 200 000` (K = 0,5 → /2, kW → /1000, 1/100 cent → /100). The art. 4 mean of days is
  kept as `sum / n` inside the same division. Divisions floor; the statute gives no rounding rule. The 25 € floor of
  art. 6 n.º 6 is compared to the floored amount, which equals comparing the exact one (25 € is a whole number of
  cents).
* Portaria 254/2025 art. 6 n.º 2 orders applications by date and art. 7 caps the total; neither says whether a claim
  that does not fit stops the queue or is skipped. Both readings are encoded (`allocStop`, `allocSkip`) and shown to
  differ (`alloc_readings_differ`); both keep within the budget (`allocSkip_le`, `allocStop_le`).
* Portaria 313-A/2025 art. 5 n.º 4: the 1 125 €/ha corresponds to the maximum yield of the RDD and "varia de acordo
  com a produtividade média"; read as proportional: `area × 1 125 € × productivity / maxYield`. Area in m².
  The own average of n.º 2 is taken over the last five years with production (most recent first), or all of them
  if fewer; the RDD average and maximum yield are parameters.
* Working days use `Law.Prazos` (`pt.biz`: weekdays that are not national holidays); start day excluded.
  Portaria 313-A/2025 entered into force on the working day after publication (art. 13, read from the DB), i.e.
  2025-09-16, so the application window of art. 6 n.º 5 closed on 2025-09-26 (`application_deadline_2025`).
* Portaria 304-A/2026 art. 4 n.º 3 "variação ... superior a 20 %" is relative to the base fee: exactly 20 % stays with
  the agriculture minister (`twenty_percent_single`). The oficioso 3-year average floors.
* Regulamento 191/2026: "um mês antes" is computed on the date label (month − 1, same day number; day clamping not
  treated). Calendar-day periods count from the trigger day excluded. Art. 6 b) does not say whether discounts stack;
  each is encoded alone. Art. 27 n.º 1 "renováveis por igual período" is read as one renewal (max 60 days); the
  repeated-renewal reading is `loanMaxRepeated`.

## Notes (not findings)
* Portaria 288/2025 art. 4: the DB has only the current text of Portaria 54-F/2023 art. 27 n.º 1 (vigor 2026-09-12),
  which already sets 30 September of the year before execution; for a 2026 programme the 2025 extension and the
  current general deadline coincide (`extension_matches_current_rule`). The 2025 wording that was extended is not in
  the DB.
* Portaria 254/2025 art. 4 has no 180-day cap on days, art. 5 does (`aq_vs_sal_day_cap`): a design difference
  (art. 4 days come from production records, art. 5 from the applicant's declaration).
* Portaria 304-A/2026 art. 6 n.º 2: the reduction applies only to pigs with carcass ≥ 25 kg, although n.º 1 also makes
  slaughterhouses test solipeds; the base fee is in an annex not in this batch, so whether 0,15 € can exceed it is
  not decided (amounts kept as `Int`).
* Regulamento 191/2026 art. 10 n.º 3 «180 dias (6 meses)»: the two are not equal (six calendar months are 181-184 days),
  harmless since 180 days is the operative figure (`days180_ne_six_months`).
* Regulamento 191/2026 art. 6 b): the parenthetical «(maiores de 65 anos)» describes card holders; eligibility is
  taken as holding the card.
* Portaria 313-A/2025 art. 7 makes the aid non-monotone in area once rateio applies: a 5 ha grower can receive more
  than a grower with slightly more area (`rateio_cliff`). This is the stated design.

## Findings
1. Portaria 313-A/2025 art. 7 «procede-se à redução proporcional do montante individual a conceder aos viticultores
   com área superior a 5 ha» against art. 2 «A dotação orçamental ... é de 15 000 000 €»: when the eligible claims of
   growers with ≤ 5 ha alone exceed the dotação, no reduction of the larger growers can bring the total within it,
   and the portaria has no rule for that case (`rateio_infeasible`). Depends on reading art. 7 as exempting the
   ≤ 5 ha claims from any reduction and art. 2 as a hard ceiling.

## Left out
Purely organisational paragraphs: Portaria 254/2025 art. 6 n.º 3-5; Portaria 304-A/2026 art. 4 n.º 4, art. 8 n.º 2
and 5, art. 9 n.º 2 and 5 (reference to DL 103/2026); Regulamento 191/2026 art. 4 n.º 1-6, 8-10, 12-16 (duties
and descriptions), art. 6 a) n.º 1-4 (table not in the text, discretionary free use), art. 10 n.º 2 and 4;
Portaria 313-A/2025 art. 6 n.º 1-2 and art. 10 n.º 1 (channel and controls); RAR 26/1991 Base VII examples and
2.º a)-c) (spelling of particular words).
-/

namespace Law.Acts.Varios.P2060

open Law Law.Prazos

/-- Calendar-label year shift (29 February not treated). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Portaria 254/2025 — fuel subsidy for small aquaculture and salt production -/

/-- Source: Portaria 254/2025 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Small aquaculture subsidy in cents:
`0,5 × kW × (sum of days / establishments) × u`, power in W, `u` in 1/100 cent per litre. -/
def aqFormula (powerW sumDays nEst u : Nat) : Nat :=
  powerW * sumDays * u / (200000 * nEst)

/-- Source: Portaria 254/2025 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Salt-production subsidy in cents, days
declared for the previous year capped at 180. n.º 3: equipment running on diesel uses the same formula. -/
def salFormula (powerW declaredDays u : Nat) : Nat :=
  powerW * min declaredDays 180 * u / 200000

/-- Source: Portaria 254/2025 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Also art. 5 n.º 2. Ceiling: 30 % of the
energy costs declared for the previous year (cents). -/
def cap30 (costs : Nat) : Nat := costs * 30 / 100

/-- Source: Portaria 254/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Also art. 4 n.º 2. The award is the
formula amount limited to 30 % of the declared energy costs. -/
def award (formula costs : Nat) : Nat := min formula (cap30 costs)

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 6 (vigor 1900-01-01). An award below 25 € is not paid. -/
def payable (a : Nat) : Nat := if a < 2500 then 0 else a

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 7 (vigor 1900-01-01). With several petrol/LPG engines only the
one with the largest registered propulsive power counts. -/
def subsidisedPower (engines : List Nat) : Nat := engines.foldl max 0

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Applications to the DGRM by 2025-09-15;
n.º 9: by e-mail or other legal means if the BMar is unavailable. -/
def applicationValid (submitted : Date) (viaBMar bmarUnavailable : Bool) : Bool :=
  decide (submitted ≤ ⟨2025, 9, 15⟩) && (viaBMar || bmarUnavailable)

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Repayment (total or partial) is owed if the
beneficiary stops being owner/holder, or the vessel/establishment loses its licence or the vessel is scrapped,
within the period covered. -/
def mustRepay (lostOwnership lostLicence scrapped : Bool) : Bool :=
  lostOwnership || lostLicence || scrapped

/-- Source: Portaria 254/2025 [corpo] art. 7 (vigor 2025-12-30). Budget ceiling 758 000 €. -/
def budget254 : Nat := 75800000

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 2 (vigor 1900-01-01). With art. 7: allocation in order of
complete submission; reading A: the first claim that does not fit stops the queue. -/
def allocStop (rem : Nat) : List Nat → List Nat
  | [] => []
  | a :: as => if a ≤ rem then a :: allocStop (rem - a) as else 0 :: as.map (fun _ => 0)

/-- Source: Portaria 254/2025 [corpo] art. 6 n.º 2 (vigor 1900-01-01). With art. 7: reading B: a claim that does
not fit is skipped and later smaller claims may still be paid. -/
def allocSkip (rem : Nat) : List Nat → List Nat
  | [] => []
  | a :: as => if a ≤ rem then a :: allocSkip (rem - a) as else 0 :: allocSkip rem as

theorem map_zero_sum (l : List Nat) : (l.map (fun _ => 0)).sum = 0 := by
  induction l with
  | nil => rfl
  | cons a as ih => simp [List.map, List.sum_cons, ih]

theorem allocSkip_le (rem : Nat) (l : List Nat) : (allocSkip rem l).sum ≤ rem := by
  induction l generalizing rem with
  | nil => simp [allocSkip]
  | cons a as ih =>
    unfold allocSkip
    split
    · have := ih (rem - a); simp only [List.sum_cons]; omega
    · have := ih rem; simp only [List.sum_cons]; omega

theorem allocStop_le (rem : Nat) (l : List Nat) : (allocStop rem l).sum ≤ rem := by
  induction l generalizing rem with
  | nil => simp [allocStop]
  | cons a as ih =>
    unfold allocStop
    split
    · have := ih (rem - a); simp only [List.sum_cons]; omega
    · simp only [List.sum_cons, map_zero_sum]; omega

/-- The two queue readings differ: 700 000 € paid, then a 100 000 € claim does not fit, then a 30 000 € one. -/
theorem alloc_readings_differ :
    allocStop budget254 [70000000, 10000000, 3000000] = [70000000, 0, 0] ∧
    allocSkip budget254 [70000000, 10000000, 3000000] = [70000000, 0, 3000000] := by decide

/-- The award never exceeds 30 % of the declared energy costs. -/
theorem award_le_cap (f c : Nat) : award f c ≤ c * 30 / 100 := Nat.min_le_right _ _

/-- Salt production: days above 180 add nothing. -/
theorem sal_days_saturate (p u d : Nat) (h : 180 ≤ d) : salFormula p d u = salFormula p 180 u := by
  simp [salFormula, Nat.min_eq_right h]

/-- Art. 4 has no 180-day cap: one establishment, 365 days, 10 kW, 30 cents/L gives 547,50 € for aquaculture
against 270 € for salt production with the same figures. -/
theorem aq_vs_sal_day_cap : aqFormula 10000 365 1 3000 = 54750 ∧ salFormula 10000 365 3000 = 27000 := by decide

/-- The 25 € floor is a cliff: 24,99 € is paid as nothing, 25 € in full. -/
theorem payable_cliff : payable 2499 = 0 ∧ payable 2500 = 2500 := by decide

theorem payable_mono (a b : Nat) (h : a ≤ b) : payable a ≤ payable b := by
  unfold payable; split <;> split <;> omega

/-! ## Portaria 288/2025 — 2025 deadline for operational programmes -/

/-- Source: Portaria 54-F/2023 [decreto] art. 27 n.º 1 (vigor 2026-09-12). Operational programmes are submitted
by 30 September of the year before execution starts (current text, read from the DB). -/
def programmeDeadline (execYear : Nat) : Date := ⟨execYear - 1, 9, 30⟩

/-- Source: Portaria 288/2025 [decreto] art. 4 (vigor 1900-01-01). Exceptionally in 2025 the deadline of
art. 27 n.º 1 runs to 30 September 2025. -/
def deadline2025 : Date := ⟨2025, 9, 30⟩

/-- Source: Portaria 288/2025 [decreto] art. 4 (vigor 1900-01-01). A 2025 submission is timely by 2025-09-30. -/
def timely2025 (submitted : Date) : Bool := decide (submitted ≤ deadline2025)

theorem extension_matches_current_rule : programmeDeadline 2026 = deadline2025 := rfl

/-! ## Portaria 289-A/2025 — flat aid per head of livestock -/

/-- Source: Portaria 289-A/2025 [corpo] art. 4 (vigor 2025-11-14). Global allocation 2 100 000 €. -/
def budget289A : Nat := 210000000

/-- Source: Portaria 289-A/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Animals registered in SNIRA in the
producer's name on 2025-08-01. -/
inductive Head
  | bovineMeat (ageMonths : Nat)
  | ovine
  | caprine

/-- Source: Portaria 289-A/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). 36 € per beef bovine aged ≥ 24 months,
24 € below, 12 € per ovine or caprine; only animals registered in the producer's name on 2025-08-01 count
(n.º 1: flat, non-repayable aid). -/
def perHead (registeredOn20250801 : Bool) : Head → Nat
  | .bovineMeat age => if !registeredOn20250801 then 0 else if 24 ≤ age then 3600 else 2400
  | .ovine | .caprine => if registeredOn20250801 then 1200 else 0

/-- Source: Portaria 289-A/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Aid of a producer (cents). -/
def herdAid (herd : List Head) : Nat := (herd.map (perHead true)).sum

/-- Source: Portaria 289-A/2025 [corpo] art. 10 (vigor 1900-01-01). If approved claims exceed the art. 4
allocation, each payment is reduced proportionally. -/
def reduce289A (aid totalApproved : Nat) : Nat :=
  if totalApproved ≤ budget289A then aid else aid * budget289A / totalApproved

/-- Turning 24 months raises the bovine rate by half. -/
theorem bovine_age_cliff : perHead true (.bovineMeat 23) = 2400 ∧ perHead true (.bovineMeat 24) = 3600 := by decide

/-- The allocation covers exactly 175 000 small ruminants (or 58 333 adult bovines) before reduction. -/
theorem budget289A_heads : 175000 * 1200 = budget289A ∧ 58333 * 3600 ≤ budget289A ∧ budget289A < 58334 * 3600 := by
  decide

theorem reduce289A_le (a t : Nat) : reduce289A a t ≤ a := by
  unfold reduce289A; split
  · exact Nat.le_refl a
  · rename_i h
    have hb : budget289A ≤ t := by unfold budget289A at *; omega
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm t a]
    exact Nat.mul_le_mul_left a hb

/-! ## Portaria 313-A/2025 — Douro distillation aid -/

/-- Source: Portaria 313-A/2025 [corpo] art. 2 (vigor 1900-01-01). Global allocation 15 000 000 €. -/
def budget313A : Nat := 1500000000

/-- Source: Portaria 313-A/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Average productivity over the last five
years, or over the years with production if fewer (yields of production years, most recent first). -/
def ownAverage (hist : List Nat) : Nat :=
  let h := hist.take 5
  if h.length = 0 then 0 else h.sum / h.length

/-- Source: Portaria 313-A/2025 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Growers starting in 2025, or who
exceeded the yield per hectare in any earlier year, use the RDD average. -/
def productivityUsed (hist : List Nat) (startsIn2025 exceededYield : Bool) (rddAverage : Nat) : Nat :=
  if startsIn2025 || exceededYield then rddAverage else ownAverage hist

/-- Source: Portaria 313-A/2025 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Also n.º 1. 1 125 €/ha at the RDD
maximum yield, varying with the average productivity; area in m², result in cents. -/
def aid313A (areaM2 productivity maxYield : Nat) : Nat :=
  areaM2 * 112500 * productivity / (10000 * maxYield)

theorem aid313A_le_flat (a p m : Nat) (hp : p ≤ m) : aid313A a p m ≤ a * 112500 / 10000 := by
  unfold aid313A
  rcases Nat.eq_zero_or_pos m with hm | hm
  · subst hm; simp
  · apply Nat.le_div_iff_mul_le (by decide) |>.mpr
    have h1 : a * 112500 * p / (10000 * m) * (10000 * m) ≤ a * 112500 * p := Nat.div_mul_le_self _ _
    have h2 : a * 112500 * p ≤ a * 112500 * m := Nat.mul_le_mul_left _ hp
    have h3 : 0 < m := hm
    have : a * 112500 * p / (10000 * m) * 10000 * m ≤ a * 112500 * m := by
      rw [Nat.mul_assoc _ 10000 m]; omega
    exact Nat.le_of_mul_le_mul_right (by rw [Nat.mul_assoc] at this ⊢; exact this) h3

/-- Source: Portaria 313-A/2025 [corpo] art. 13 (vigor 1900-01-01). In force on the working day after
publication (published 2025-09-15). -/
def entryIntoForce313A : Nat := addC pt.biz (Date.toDays ⟨2025, 9, 15⟩) 1

/-- Source: Portaria 313-A/2025 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Applications close 8 working days
after entry into force. -/
def applicationDeadline313A : Nat := addC pt.biz entryIntoForce313A 8

theorem application_deadline_2025 :
    entryIntoForce313A = Date.toDays ⟨2025, 9, 16⟩ ∧ applicationDeadline313A = Date.toDays ⟨2025, 9, 26⟩ := by
  decide

/-- Source: Portaria 313-A/2025 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Also n.º 2 and 4. The tax/social
security certificate is dispensed if the applicant consents to consultation; failing to deliver requested
documents is ground for non-approval. -/
def application313AComplete (submittedDay : Nat) (certificate consent requestedDocsDelivered : Bool) : Bool :=
  decide (submittedDay ≤ applicationDeadline313A) && (certificate || consent) && requestedDocsDelivered

/-- Source: Portaria 313-A/2025 [corpo] art. 7 (vigor 1900-01-01). Rateio: if eligible claims exceed the
dotação, only growers with more than 5 ha (50 000 m²) are reduced proportionally. Claims are
`(area m², amount)`; the result is the amount paid to each. -/
def rateio (claims : List (Nat × Nat)) : List Nat :=
  let small := ((claims.filter (fun c => c.1 ≤ 50000)).map Prod.snd).sum
  let large := ((claims.filter (fun c => 50000 < c.1)).map Prod.snd).sum
  if small + large ≤ budget313A then claims.map Prod.snd
  else claims.map (fun c => if c.1 ≤ 50000 then c.2 else c.2 * (budget313A - small) / large)

/-- Finding: whatever reduction is applied to the > 5 ha growers, if the ≤ 5 ha claims (never reduced under
art. 7) already exceed the dotação, the total paid exceeds it. -/
theorem rateio_infeasible (smallTotal largePaid : Nat) (h : budget313A < smallTotal) :
    budget313A < smallTotal + largePaid := by omega

/-- Concrete instance: 14 000 claims of 1 ha each at the full 1 125 €/ha already exceed the 15 M€ dotação. -/
theorem rateio_infeasible_example : budget313A < 14000 * aid313A 10000 1 1 := by decide

/-- Cliff: once rateio applies, a grower with 6 ha can receive less than one with 5 ha (here 3 371,83 € against
5 625 €), because only claims above 5 ha are reduced. -/
theorem rateio_cliff :
    rateio [(50000, 562500), (40000, 900000000), (60000, 675000), (1000000, 1199325000)] =
      [562500, 900000000, 337183, 599100316] := by decide

/-- Source: Portaria 313-A/2025 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The IVDP communicates approved
quantities, amount and rateio within 8 working days of the application (n.º 2: no prior hearing). -/
def communicationDeadline (C : Cal) (applicationDay : Nat) : Nat := addC C.biz applicationDay 8

/-- Source: Portaria 313-A/2025 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Beneficiaries, winemakers and
distillers must grant access (a) and keep documents for three years from payment (b). -/
def recordsCompliant (grantsAccess : Bool) (payment keptUntil : Date) : Bool :=
  grantsAccess && decide (plusYears payment 3 ≤ keptUntil)

/-! ## Portaria 304-A/2026 — DGAV fees -/

/-- Who must approve a reduction/increase factor. -/
inductive Approver | agriculture | jointAgricultureFinance
  deriving DecidableEq, Repr

/-- Source: Portaria 304-A/2026 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Also n.º 1. A variation of the fee
above 20 % needs a joint dispatch of agriculture and finance; otherwise the agriculture member approves. -/
def approver (base adjusted : Int) : Approver :=
  if 100 * (adjusted - base).natAbs > 20 * base.natAbs then .jointAgricultureFinance else .agriculture

/-- Source: Portaria 304-A/2026 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Also n.º 5. A factor applies only
when its conditions hold and the DGAV validated it in advance, and the factors as a whole may not lower annual
DGAV revenue below the previous calendar year. -/
def factorAllowed (conditionsMet dgavValidated : Bool) (revenue prevRevenue : Int) : Bool :=
  conditionsMet && dgavValidated && decide (prevRevenue ≤ revenue)

theorem twenty_percent_single : approver 10000 12000 = .agriculture ∧ approver 10000 12001 = .jointAgricultureFinance ∧
    approver 10000 8000 = .agriculture ∧ approver 10000 7999 = .jointAgricultureFinance := by decide

/-- Source: Portaria 304-A/2026 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Also n.º 3. When the operator does
the Trichinella tests, the base fee for pigs with carcass ≥ 25 kg falls by 0,15 € per tested animal, except for
pigs exempt as coming from officially recognised controlled-housing holdings. -/
def pigFee (base : Int) (carcassKg : Nat) (operatorTests exemptControlledHousing : Bool) : Int :=
  if operatorTests && 25 ≤ carcassKg && !exemptControlledHousing then base - 15 else base

/-- Source: Portaria 304-A/2026 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Fee declaration in +SIPACE by the
10th of the month after the period (period given by year and month). -/
def declarationDeadline (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩

/-- Source: Portaria 304-A/2026 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Also n.º 3. Oficioso assessment
when no timely declaration: DGAV data if any, else the mean fee of the same period in the 3 previous years. -/
def officialAssessment (dgavData : Option Int) (y1 y2 y3 : Int) : Int :=
  match dgavData with
  | some v => v
  | none => (y1 + y2 + y3) / 3

/-- Source: Portaria 304-A/2026 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The DGAV may assess oficiosamente
only when the declaration or supporting elements were not submitted by the deadline. -/
def mayAssessOfficially (y m : Nat) (submitted : Option Date) : Bool :=
  match submitted with
  | none => true
  | some d => decide (declarationDeadline y m < d)

/-- Source: Portaria 304-A/2026 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Also n.º 3-4. Payment within 15 days of
notification of the invoice (calendar days, day numbers); border-control fees are paid before the control. -/
def paymentDeadline (notified : Nat) : Nat := notified + 15

/-- Source: Portaria 304-A/2026 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Border control post fees are paid
before the official control is performed; other fees within the n.º 1 period. -/
def paymentTimely (borderControl : Bool) (notified paid controlDay : Nat) : Bool :=
  if borderControl then decide (paid < controlDay) else decide (paid ≤ paymentDeadline notified)

theorem december_declaration : declarationDeadline 2026 12 = ⟨2027, 1, 10⟩ := rfl

/-! ## Regulamento 191/2026 — Entroncamento cultural facilities -/

/-- Calendar-label month subtraction (day clamping not treated). -/
def minusOneMonth (t : Date) : Date := if t.m = 1 then ⟨t.y - 1, 12, t.d⟩ else ⟨t.y, t.m - 1, t.d⟩

/-- Source: Regulamento 191/2026 [decreto] art. 4 n.º 7 (vigor 1900-01-01). The technical elements a)-i) must be
delivered up to one month before the event; n.º 11: no rehearsal or set-up is booked without them. -/
def elementsTimely (delivered event : Date) : Bool := decide (delivered ≤ minusOneMonth event)

/-- Source: Regulamento 191/2026 [decreto] art. 4 n.º 11 (vigor 1900-01-01). Rehearsal/set-up bookings require
the n.º 7 elements. -/
def rehearsalBookable (elementsDelivered : Bool) : Bool := elementsDelivered

/-- Latest day `< d` satisfying `biz`, searching at most `fuel` days back. -/
def prevBiz (biz : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | fuel + 1, d => if biz (d - 1) then d - 1 else prevBiz biz fuel (d - 1)

/-- Source: Regulamento 191/2026 [decreto] art. 6 n.º 5 (vigor 1900-01-01). The fee is paid by the penultimate
working day before the cession day. -/
def feePaymentDeadline (biz : Nat → Bool) (cession : Nat) : Nat :=
  prevBiz biz 64 (prevBiz biz 64 cession)

/-- Source: Regulamento 191/2026 [decreto] art. 6 n.º 6 (vigor 1900-01-01). A user who withdraws without
10 days' notice still owes the fees. -/
def owesFeesOnWithdrawal (noticeDay cessionDay : Nat) : Bool := decide (cessionDay < noticeDay + 10)

/-- Source: Regulamento 191/2026 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Fee table is differentiated by paid
or free entry (the table itself is not in the text). -/
def feeFor (paidEntryFee freeEntryFee : Nat) (paidEntry : Bool) : Nat :=
  if paidEntry then paidEntryFee else freeEntryFee

/-- Ticket categories with a special tariff. -/
inductive Tariff | normal | seniorCard | municipalStaff
  deriving DecidableEq

/-- Source: Regulamento 191/2026 [decreto] art. 6 b) (vigor 1900-01-01). Holders of the Cartão Municipal do Idoso
pay 50 % less, municipal staff 20 % less, in events whose box office the Município manages. -/
def ticketPrice (price : Nat) (municipalBoxOffice : Bool) : Tariff → Nat
  | .normal => price
  | .seniorCard => if municipalBoxOffice then price * 50 / 100 else price
  | .municipalStaff => if municipalBoxOffice then price * 80 / 100 else price

/-- Source: Regulamento 191/2026 [decreto] art. 6 b) (vigor 1900-01-01). Festival single ticket: 30 % off the
sum of the single-show prices. -/
def festivalTicket (prices : List Nat) : Nat := prices.sum * 70 / 100

theorem festival_le_sum (ps : List Nat) : festivalTicket ps ≤ ps.sum := by
  unfold festivalTicket; omega

/-- Source: Regulamento 191/2026 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Also n.º 1. Use of the Galeria is
free; requests enter at least 180 days before the planned use (day numbers). -/
def galleryRequestTimely (request use : Nat) : Bool := decide (request + 180 ≤ use)

/-- Source: Regulamento 191/2026 [decreto] art. 10 n.º 5 (vigor 1900-01-01). An exhibition requires offering one
piece to the municipal collection, unless a superior decision waives it. -/
def pieceOwed (waived : Bool) : Bool := !waived

theorem days180_ne_six_months :
    Date.toDays ⟨2027, 7, 1⟩ - Date.toDays ⟨2027, 1, 1⟩ = 181 ∧
    Date.toDays ⟨2027, 3, 1⟩ - Date.toDays ⟨2026, 9, 1⟩ = 181 ∧
    Date.toDays ⟨2027, 1, 1⟩ - Date.toDays ⟨2026, 7, 1⟩ = 184 := by decide

/-- Source: Regulamento 191/2026 [decreto] art. 11 (vigor 1900-01-01). Exhibitions last at least two weeks unless
the parties agree otherwise. -/
def exhibitionPeriodOk (days : Nat) (agreedOtherwise : Bool) : Bool := decide (14 ≤ days) || agreedOtherwise

/-- Source: Regulamento 191/2026 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Records stay with the requesting
service up to 30 days, renewable once by an equal period on written request. -/
def loanAllowed (days : Nat) (renewalRequested : Bool) : Bool :=
  decide (days ≤ 30) || (renewalRequested && decide (days ≤ 60))

/-- Repeated-renewal reading of art. 27 n.º 1: `k` renewals allow `30 (k+1)` days. -/
def loanMaxRepeated (renewals : Nat) : Nat := 30 * (renewals + 1)

/-- Source: Regulamento 191/2026 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Archive items leave only on a
requisition signed by the producing/requesting service head (internal use), or, for use outside the municipal
services, with authorisation of the top manager after the archive's technical opinion. -/
def mayLeaveArchive (externalUse signedRequisition authorised technicalOpinion : Bool) : Bool :=
  if externalUse then authorised && technicalOpinion else signedRequisition

theorem loan_readings_differ : loanAllowed 90 true = false ∧ 90 ≤ loanMaxRepeated 2 := by decide

/-! ## RAR 26/1991 Base VII — diphthongs -/

/-- Oral diphthong graphemes of Base VII 1.º. -/
inductive OralDiph | ai | ei | eiAc | ui | au | eu | euAc | iu | ou
  deriving DecidableEq, Repr

/-- Source: RAR 26/1991 [anexo] art. Base VII 1.º (vigor 1900-01-01). Oral diphthongs fall in two graphic groups
by their second element, `i` (ai, ei, éi, ui) or `u` (au, eu, éu, iu, ou). -/
def secondElementIsI : OralDiph → Bool
  | .ai | .ei | .eiAc | .ui => true
  | _ => false

/-- Source: RAR 26/1991 [anexo] art. Base VII 1.º Obs. (vigor 1900-01-01). Exceptional `ae` only in Caetano/
Caetana and derivatives; `ao` only in the contraction of `a` with masculine `o`/`os`. -/
def aeAoAllowed (isAe inCaetanoFamily isContractionAO : Bool) : Bool :=
  if isAe then inCaetanoFamily else isContractionAO

/-- Nasal diphthong graphemes of Base VII 3.º. -/
inductive NasalDiph | ae | ai | ao | oe | am | em
  deriving DecidableEq, Repr

/-- Source: RAR 26/1991 [anexo] art. Base VII 3.º b) (vigor 1900-01-01). `am` (always unstressed) is used only in
verb inflections; the other nasal diphthongs are not so restricted. -/
def nasalAllowed (inVerbInflection stressed : Bool) : NasalDiph → Bool
  | .am => inVerbInflection && !stressed
  | _ => true

theorem oral_groups :
    ([OralDiph.ai, .ei, .eiAc, .ui, .au, .eu, .euAc, .iu, .ou].filter secondElementIsI).length = 4 := by decide

/-! ## RCM 33/2000 art. 11 — logradouros -/

/-- Source: RCM 33/2000 [anexo] art. 11 (vigor 1900-01-01). A logradouro is compliant if no annexes/sheds are
built, no waste, rubble, materials, coops or pigsties are placed, and at most 40 % of its area is
impermeabilized (11.2). -/
def logradouroCompliant (areaM2 impermeableM2 : Nat) (annexBuilt depositOrPens : Bool) : Bool :=
  !annexBuilt && !depositOrPens && decide (100 * impermeableM2 ≤ 40 * areaM2)

theorem logradouro_40 : logradouroCompliant 100 40 false false = true ∧
    logradouroCompliant 100 41 false false = false := by decide

end Law.Acts.Varios.P2060
