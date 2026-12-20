import Law.Common

/-!
# DL 9/2015 (contrato de transporte rodoviário de passageiros), batch 007

## Articles formalized
Corpo: art. 4-A (30 working days' notification of general conditions to the AMT), 4-B (10 working days' notice of
multimodal conditions; the other alíneas as `Bool` duties), 5 (operator's notice periods n.º 2 a), c), d); stop
obligation n.os 4–5), 10 (seat right, free children up to four, four priority seats, duty to yield), 14 (baggage
loss compensation: proven loss capped at 1 500 €, unproven 7,50 €/kg, extra amounts, eighth-day loss rule,
indexed amounts as parameters), 16 (abandoned objects: 30 days / 24 hours, sale conditions, animals), 17 (refunds:
75 % voluntary, 90-minute full refund, revalidation, exclusions, > 250 km), 18 (50 % compensation for > 60 minutes
late arrival, passes pro rata, 4 € de minimis), 19 (delay certificate; 30 working days for the model), 20 n.º 2
(10 working days' price notice), 21 (five days' price notice), 27 (coima frames, halving for attempt/negligence),
28 (IMT / AMT competence, 10-day communication to ASAE), 29 (60/10/30 split of coima proceeds), 32 (exemption from
Reg. arts. 8, 11, 21; one renewal of four years), 33 (15 working days to approve the model).
Nothing triaged.

## Modelling choices and readings
* Money in `Cents`; percentages are applied exactly via `scaled` (units of 10⁻⁵ cent), nothing is rounded.
* "dias úteis": Monday–Friday not in a `holidays` list (parameter), counted strictly between the notice day and the
  day of application/entry into force (start day not counted, target day not counted). Plain "dias" (art. 5 n.º 2
  c), art. 21, art. 28 n.º 4) are calendar days via `Date.toDays`. "30 dias" of art. 16 is 720 hours.
* Art. 10 n.º 2 "de idade até quatro anos" is read as completed age ≤ 4 (inclusive).
* Art. 14: missing weight is in grams so 7,50 €/kg is exact (result in milli-cents). The n.º 1 amounts are indexed
  yearly (n.º 4), so the cap and the per-kg rate are parameters with the statutory base values as defaults.
  "oitavo dia a contar daquele em que deveria ter sido entregue" = due date + 8 calendar days.
* Art. 17 n.º 2 "até 75 %" is a ceiling (the refund owed is at most 75 %). Art. 17 n.º 5 is ambiguous on whether
  "existindo modos de transporte alternativos..." qualifies only the late purchase or also the pass-holder case;
  both readings are encoded (`Art17N5Reading`) and `art17_n5_readings_differ` gives the exact case.
* Art. 18 n.º 2: for passes the compensation base is "a parte do custo integral" attributable to the delayed trip,
  taken as an input.
* Art. 32: the initial exemption period is not stated in the article; "renovadas uma vez, por igual período de
  quatro anos" is read as initial period = renewal = four years (year arithmetic keeps month and day).
* Judgment facts ("motivo não imputável", "por razões imputáveis ao operador", "condições comprovadamente
  equivalentes", "meios adequados") are `Bool` inputs.

## Findings
* `art14_unproven_beats_proven_cap`: depends on the reading. By art. 14 n.º 1 a) a proven loss gives
  its value, «não podendo em caso algum exceder o montante de 1500 euros»; by b) an unproven one
  gives «uma importância calculada por estimativa, à razão de 7,50 euros por quilograma de peso
  bruto que faltar».
  - the cap is only that of a): above 200 kg of missing gross weight the estimate exceeds it, and
    whoever has a high loss obtains more by not proving it;
  - «em caso algum» caps every compensation of n.º 1, the estimate included: both stop at 1500
    euros. No defect.
  In practice it only matters for very heavy baggage.

## Notes (not findings)
* Art. 20 n.º 2 (as amended by DL 173/2026: 10 working days) and art. 21 (unamended in the DB, not revoked by
  DL 173/2026 art. 9: five days) both set the price-notice period for the same duty. Ten working days strictly
  between always imply more than five calendar days (`art20_implies_art21`), not conversely
  (`art21_not_implies_art20`): art. 21 is subsumed. Art. 27 n.º 1 d) sanctions only art. 21, but a breach of the
  10-working-day rule is still sanctioned through art. 27 n.º 1 a) via art. 5 n.º 2 a), which has the same period.
* Art. 4-A n.º 4 lists "alíneas b) e f) do n.º 3 do artigo 27.º" among obligations to coordinate; those alíneas are
  offence descriptions pointing to the Regulamento, not obligations. Harmless.
* Art. 18 has a cliff at 4 €: a base of 8,00 € pays nothing, 8,01 € pays 4,005 € (`art18_cliff`); no amount in
  (0, 4 €] is ever paid (`art18_no_small_payment`). This is the intended de minimis rule.
* Art. 27: halving for attempt/negligence (n.º 6) keeps every frame non-empty and in whole cents; n.º 4 frames lie
  strictly below the n.º 3 frames for the same kind of person (`art27_n4_below_n3`).

## Left out
Art. 4-A n.os 1, 2, 5 and art. 4-B alíneas other than c) are competences or qualitative duties (kept as `Bool`
fields where they condition the coima). Art. 17 n.º 7 / art. 27 n.º 3 refer to the content of Reg. (UE) 181/2011,
which is not in the DB; only the applicability switch and the coima frames are encoded.
-/

namespace Law.Acts.DL_9_2015.P007

open Law

/-! ## Working days -/

/-- Monday–Friday and not a listed holiday. -/
def isWorkingDay (holidays : List Date) (t : Date) : Bool :=
  t.weekday < 5 && !(holidays.contains t)

/-- Number of working days strictly between `a` and `b`. -/
def workingDaysBetween (holidays : List Date) (a b : Date) : Nat :=
  (List.range (b.toDays - a.toDays - 1)).countP
    (fun i => isWorkingDay holidays (Date.ofDays (a.toDays + 1 + i)))

theorem workingDaysBetween_le (h : List Date) (a b : Date) :
    workingDaysBetween h a b ≤ b.toDays - a.toDays - 1 := by
  unfold workingDaysBetween
  have := List.countP_le_length (l := List.range (b.toDays - a.toDays - 1))
    (p := fun i => isWorkingDay h (Date.ofDays (a.toDays + 1 + i)))
  simpa [List.length_range] using this

/-- At least `n` working days strictly between `notice` and `target`. -/
def workingNoticeOK (holidays : List Date) (n : Nat) (notice target : Date) : Bool :=
  decide (n ≤ workingDaysBetween holidays notice target)

/-- At least `n` calendar days from `notice` to `target`. -/
def calendarNoticeOK (n : Nat) (notice target : Date) : Bool :=
  decide (notice.toDays + n ≤ target.toDays)

/-! ## Art. 4-A, 4-B -/

/-- Source: DL 9/2015 [corpo] art. 4-A n.º 3 (vigor 2026-09-06). General conditions of carriage and their
amendments must be notified to the AMT at least 30 working days before they enter into force. -/
def art4A_notificationOK (holidays : List Date) (notified entryIntoForce : Date) : Bool :=
  workingNoticeOK holidays 30 notified entryIntoForce

/-- The duties of art. 4-B as judged facts, plus the dates for the timed duty of alínea c). -/
structure MultimodalOffer where
  transparency : Bool          -- a)
  jointConditions : Bool       -- b)
  accessibleCommunication : Bool -- c), form
  communicated : Date          -- c), date of communication
  applies : Date               -- c), date of application
  alternatives : Bool          -- d)
  responsibilities : Bool      -- e)
  singleContact : Bool         -- f)
  tariffs : Bool               -- g)
  paymentMeans : Bool          -- h)
  ownComplaintMeans : Bool     -- i)
  complaintsBook : Bool        -- j)

/-- Source: DL 9/2015 [corpo] art. 4-B (vigor 2026-09-06). Operators offering integrated multimodal products comply
iff all alíneas a)–j) hold and the conditions are communicated at least 10 working days before application (c). -/
def art4B_compliant (holidays : List Date) (o : MultimodalOffer) : Bool :=
  o.transparency && o.jointConditions && o.accessibleCommunication &&
  workingNoticeOK holidays 10 o.communicated o.applies &&
  o.alternatives && o.responsibilities && o.singleContact && o.tariffs && o.paymentMeans &&
  o.ownComplaintMeans && o.complaintsBook

/-! ## Art. 5 -/

/-- Source: DL 9/2015 [corpo] art. 5 n.º 2 a) (vigor 2026-09-06). Prices and timetables published at least 10
working days before they apply. -/
def art5_pricesTimetablesOK (holidays : List Date) (published applies : Date) : Bool :=
  workingNoticeOK holidays 10 published applies

/-- Source: DL 9/2015 [corpo] art. 5 n.º 2 c) (vigor 2026-09-06). Rights and obligations (decree-law and general
conditions) published at least five (calendar) days before implementation. -/
def art5_rightsPublishedOK (published implemented : Date) : Bool :=
  calendarNoticeOK 5 published implemented

/-- Source: DL 9/2015 [corpo] art. 5 n.º 2 d) (vigor 2026-09-06). Temporary suppression of services announced at
least five working days ahead, unless the cause is not attributable to the operator. -/
def art5_suppressionNoticeOK (holidays : List Date) (notAttributable : Bool) (announced applies : Date) : Bool :=
  notAttributable || workingNoticeOK holidays 5 announced applies

/-- Source: DL 9/2015 [corpo] art. 5 n.º 4 (vigor 2026-09-06). The driver must stop at a stop when signalled, for
boarding or alighting; n.º 5: the duty to stop for boarding ceases when the vehicle is full and so signalled. -/
def art5_mustStop (signalled forBoarding fullAndSignalled : Bool) : Bool :=
  signalled && (!forBoarding || !fullAndSignalled)

/-- Source: DL 9/2015 [corpo] art. 5 n.º 5 (vigor 2026-09-06). A full vehicle must still stop to let passengers
alight when signalled. -/
theorem art5_full_still_stops_to_alight : art5_mustStop true false true = true := rfl

/-! ## Art. 10 -/

/-- Source: DL 9/2015 [corpo] art. 10 n.º 1 (vigor 2026-09-06). The ticket gives a seat unless the service uses
vehicles with standing capacity. -/
def art10_seatRight (standingCapacity : Bool) : Bool := !standingCapacity

/-- Source: DL 9/2015 [corpo] art. 10 n.º 2 (vigor 2026-09-06). Children aged up to four travel free if they do not
occupy a seat. -/
def art10_childFree (ageYears : Nat) (occupiesSeat : Bool) : Bool :=
  decide (ageYears ≤ 4) && !occupiesSeat

/-- Source: DL 9/2015 [corpo] art. 10 n.º 3 (vigor 2026-09-06). Number of priority seats (first benches from the
entrance) in vehicles with standing capacity. -/
def art10_prioritySeats (standingCapacity : Bool) : Nat := if standingCapacity then 4 else 0

/-- Source: DL 9/2015 [corpo] art. 10 n.º 4 (vigor 2026-09-06). Any passenger may sit in a vacant priority seat
but must yield it as soon as a passenger of the n.º 3 categories presents himself. -/
def art10_mustYield (occupantIsPriority priorityPassengerPresent : Bool) : Bool :=
  !occupantIsPriority && priorityPassengerPresent

/-! ## Art. 14 -/

/-- Source: DL 9/2015 [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). Base cap on proven baggage loss: 1 500 €. -/
def art14_baseCap : Cents := 150000
/-- Source: DL 9/2015 [corpo] art. 14 n.º 1 b) (vigor 1900-01-01). Base estimate: 7,50 € per kg of missing gross
weight. -/
def art14_basePerKg : Cents := 750

/-- Source: DL 9/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Compensation for lost baggage, in milli-cents:
proven loss up to the cap; otherwise the per-kg estimate on missing grams. `cap`/`perKg` are the yearly indexed
values (n.º 4). -/
def art14_lossCompensation (cap perKg : Cents) (provenLoss : Option Cents) (missingGrams : Nat) : Int :=
  match provenLoss with
  | some q => (min q cap) * 1000
  | none => perKg * missingGrams

/-- Source: DL 9/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Total claim adds the ticket price and the baggage
carriage charge (milli-cents). -/
def art14_totalClaim (cap perKg : Cents) (provenLoss : Option Cents) (missingGrams : Nat)
    (ticket baggageCarriage : Cents) : Int :=
  art14_lossCompensation cap perKg provenLoss missingGrams + (ticket + baggageCarriage) * 1000

/-- Source: DL 9/2015 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Baggage is lost at `now` if the eighth day after
the due date has passed and it was not delivered by then. -/
def art14_isLost (due now : Date) (deliveredOn : Option Date) : Bool :=
  let limit := (Date.addDays due 8).toDays
  decide (limit < now.toDays) &&
    match deliveredOn with
    | none => true
    | some d => decide (limit < d.toDays)

/-- Source: DL 9/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The proven branch never exceeds the cap. -/
theorem art14_proven_capped (q : Cents) (g : Nat) :
    art14_lossCompensation art14_baseCap art14_basePerKg (some q) g ≤ art14_baseCap * 1000 := by
  simp only [art14_lossCompensation, art14_baseCap]
  have := Int.min_le_right q 150000
  omega

/-- Source: DL 9/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Finding that depends on the reading:
if the 1500 € cap is only that of alínea a), with more than 200 kg missing, not proving the loss
yields more than the cap, whatever the proven amount. No defect if «em caso algum» also covers b).
-/
theorem art14_unproven_beats_proven_cap (q : Cents) (g : Nat) (hg : 200000 < g) :
    art14_lossCompensation art14_baseCap art14_basePerKg (some q) g
      < art14_lossCompensation art14_baseCap art14_basePerKg none g := by
  simp only [art14_lossCompensation, art14_baseCap, art14_basePerKg]
  have := Int.min_le_right q 150000
  omega

/-! ## Art. 16 -/

inductive AbandonedKind | ordinary | perishable | animal
  deriving DecidableEq, Repr

/-- Source: DL 9/2015 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Minimum custody in hours: 30 days, or 24 hours for
perishables (n.º 3); animals go to the collection centre (n.º 4), no custody period. -/
def art16_minCustodyHours : AbandonedKind → Option Nat
  | .ordinary => some (30 * 24)
  | .perishable => some 24
  | .animal => none

/-- Source: DL 9/2015 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Public auction is allowed once custody has ended
without claim, after a newspaper notice and notice to the identified owner; n.º 3: perishables after 24 hours with
no notices; n.º 4: animals are sent to the collection centre and never auctioned. -/
def art16_saleAllowed (k : AbandonedKind) (hoursElapsed : Nat) (reclaimed newspaperNotice ownerIdentified
    ownerNotified : Bool) : Bool :=
  !reclaimed &&
  match k with
  | .animal => false
  | .perishable => decide (24 ≤ hoursElapsed)
  | .ordinary => decide (720 ≤ hoursElapsed) && newspaperNotice && (!ownerIdentified || ownerNotified)

/-! ## Art. 17 -/

/-- Source: DL 9/2015 [corpo] art. 17 n.º 2 (vigor 2026-09-06). Voluntary non-use: on regular services with reserved
seats, if requested at least three hours (180 min) before departure, the passenger may recover up to 75 %; otherwise
(n.º 1) nothing. Returns the ceiling in 10⁻⁵ cent. -/
def art17_voluntaryRefundCap (regular reservedSeat : Bool) (minutesBeforeDeparture : Int) (price : Cents) : Int :=
  if regular && reservedSeat && decide (180 ≤ minutesBeforeDeparture) then scaled price 75000 else 0

/-- The two readings of art. 17 n.º 5. -/
inductive Art17N5Reading
  | alternativesOnlyForLatePurchase  -- pass ∨ (late purchase ∧ alternatives)
  | alternativesForBoth              -- (pass ∨ late purchase) ∧ alternatives
  deriving DecidableEq, Repr

/-- Source: DL 9/2015 [corpo] art. 17 n.º 5 (vigor 2026-09-06). Exclusion of the n.º 3 full refund. -/
def art17_n5_excluded (r : Art17N5Reading) (passHolder boughtAfterDisclosure alternativesExist : Bool) : Bool :=
  match r with
  | .alternativesOnlyForLatePurchase => passHolder || (boughtAfterDisclosure && alternativesExist)
  | .alternativesForBoth => (passHolder || boughtAfterDisclosure) && alternativesExist

/-- Source: DL 9/2015 [corpo] art. 17 n.º 3 (vigor 2026-09-06). Full refund when departure is delayed more than 90
minutes for reasons attributable to the operator, unless excluded by n.º 5. -/
def art17_fullRefund (r : Art17N5Reading) (operatorFault : Bool) (departureDelayMin : Nat)
    (passHolder boughtAfterDisclosure alternativesExist : Bool) : Bool :=
  operatorFault && decide (90 < departureDelayMin) &&
    !art17_n5_excluded r passHolder boughtAfterDisclosure alternativesExist

/-- Source: DL 9/2015 [corpo] art. 17 n.º 4 (vigor 2026-09-06). Free revalidation instead of the n.º 3 refund, if
requested at least 30 minutes before departure or after the suppression was announced. -/
def art17_revalidationAllowed (minutesBeforeDeparture : Int) (afterSuppressionAnnounced : Bool) : Bool :=
  decide (30 ≤ minutesBeforeDeparture) || afterSuppressionAnnounced

/-- Source: DL 9/2015 [corpo] art. 17 n.º 7 (vigor 2026-09-06). Services over 250 km: Reg. art. 19 applies. -/
def art17_regArt19Applies (distanceKm : Nat) : Bool := decide (250 < distanceKm)

/-- Source: DL 9/2015 [corpo] art. 17 n.º 6 (vigor 2026-09-06). A refunded ticket can no longer be used. -/
def art17_ticketUsable (refunded : Bool) : Bool := !refunded

/-- Source: DL 9/2015 [corpo] art. 17 n.º 5 (vigor 2026-09-06). The readings differ exactly for a pass holder (or a
late purchaser) when no equivalent alternative exists: e.g. a pass holder with no alternative. -/
theorem art17_n5_readings_differ :
    art17_fullRefund .alternativesOnlyForLatePurchase true 91 true false false = false ∧
    art17_fullRefund .alternativesForBoth true 91 true false false = true := by decide

theorem art17_n5_readings_agree_with_alternatives (p b : Bool) :
    art17_n5_excluded .alternativesOnlyForLatePurchase p b true =
    art17_n5_excluded .alternativesForBoth p b true := by
  cases p <;> cases b <;> rfl

/-! ## Art. 18 -/

/-- Source: DL 9/2015 [corpo] art. 18 n.º 1 (vigor 2026-09-06). 50 % compensation (10⁻⁵ cent) for arrival delays
over 60 minutes attributable to the operator, if no art. 17 refund was taken; n.º 2: for passes the base is the
attributable part of the pass cost; n.º 3: nothing if informed before purchase / travelled knowing the delay, or if
the amount is ≤ 4 €. -/
def art18_compensation (refundTaken operatorFault : Bool) (arrivalDelayMin : Nat) (base : Cents)
    (informedOrKnew : Bool) : Int :=
  let amt := scaled base 50000
  if !refundTaken && operatorFault && decide (60 < arrivalDelayMin) && !informedOrKnew
      && decide (400 * 100000 < amt) then amt else 0

/-- Source: DL 9/2015 [corpo] art. 18 n.º 3 b) (vigor 2026-09-06). Cliff at the 4 € threshold. -/
theorem art18_cliff :
    art18_compensation false true 61 800 false = 0 ∧
    art18_compensation false true 61 801 false = 801 * 50000 := by decide

/-- Source: DL 9/2015 [corpo] art. 18 n.º 3 b) (vigor 2026-09-06). No payment in (0, 4 €]. -/
theorem art18_no_small_payment (r f : Bool) (d : Nat) (b : Cents) (i : Bool) :
    art18_compensation r f d b i = 0 ∨ 400 * 100000 < art18_compensation r f d b i := by
  unfold art18_compensation
  simp only []
  by_cases h : (!r && f && decide (60 < d) && !i && decide (400 * 100000 < scaled b 50000)) = true
  · right
    rw [if_pos h]
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.2
  · left; rw [if_neg h]

/-! ## Art. 19, 33 -/

/-- Source: DL 9/2015 [corpo] art. 19 n.º 1 (vigor 2026-09-06). On request, the operator must certify delays over
one hour (relative to scheduled journey time) or a suppression. -/
def art19_certificateDue (requested suppressed : Bool) (delayMin : Nat) : Bool :=
  requested && (suppressed || decide (60 < delayMin))

/-- Publication date of DL 9/2015 (DR n.º 10/2015, Série I de 2015-01-15, as in the DB header). -/
def publication : Date := ⟨2015, 1, 15⟩

/-- Source: DL 9/2015 [corpo] art. 19 n.º 2 (vigor 2026-09-06). Operators communicate the certificate model to the
transport authorities within 30 working days of publication. -/
def art19_modelCommunicatedInTime (holidays : List Date) (communicated : Date) : Bool :=
  decide (publication.toDays ≤ communicated.toDays) &&
    decide (workingDaysBetween holidays publication communicated < 30)

/-- Source: DL 9/2015 [corpo] art. 33 (vigor 2026-09-06). Authorities approve the model within 15 working days of
its submission. -/
def art33_approvedInTime (holidays : List Date) (submitted approved : Date) : Bool :=
  decide (submitted.toDays ≤ approved.toDays) &&
    decide (workingDaysBetween holidays submitted approved < 15)

/-! ## Art. 20, 21 -/

/-- Source: DL 9/2015 [corpo] art. 20 n.º 2 (vigor 2026-09-06). Prices and changes disclosed at least 10 working
days before application. -/
def art20_priceNoticeOK (holidays : List Date) (disclosed applies : Date) : Bool :=
  workingNoticeOK holidays 10 disclosed applies

/-- Source: DL 9/2015 [corpo] art. 21 (vigor 1900-01-01). Prices and changes disclosed at least five days before
they start. -/
def art21_priceNoticeOK (disclosed starts : Date) : Bool :=
  calendarNoticeOK 5 disclosed starts

theorem art20_implies_art21 (h : List Date) (a b : Date) (hok : art20_priceNoticeOK h a b = true) :
    art21_priceNoticeOK a b = true := by
  simp only [art20_priceNoticeOK, workingNoticeOK, decide_eq_true_eq] at hok
  have := workingDaysBetween_le h a b
  simp only [art21_priceNoticeOK, calendarNoticeOK, decide_eq_true_eq]
  omega

/-- Monday 2026-12-07 to Monday 2026-12-14: seven calendar days but only four working days in between. -/
theorem art21_not_implies_art20 :
    art21_priceNoticeOK ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ = true ∧
    art20_priceNoticeOK [] ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ = false := by decide +kernel

/-! ## Art. 27 -/

inductive Offence
  | operatorDuties      -- n.º 1
  | passengerDuties     -- n.º 2
  | regulationGeneral   -- n.º 3
  | regulationNonRegularIntl -- n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 9/2015 [corpo] art. 27 n.º 1 (vigor 2026-09-06). Coima frame (min, max) in cents: n.º 1 and n.º 3
750–3 740 € (natural) / 1 500–7 500 € (legal person); n.º 2 50–250 €; n.º 4 200–1 000 € / 400–2 000 €. -/
def art27_baseFrame (o : Offence) (legalPerson : Bool) : Cents × Cents :=
  match o, legalPerson with
  | .operatorDuties, false => (75000, 374000)
  | .operatorDuties, true => (150000, 750000)
  | .passengerDuties, _ => (5000, 25000)
  | .regulationGeneral, false => (75000, 374000)
  | .regulationGeneral, true => (150000, 750000)
  | .regulationNonRegularIntl, false => (20000, 100000)
  | .regulationNonRegularIntl, true => (40000, 200000)

/-- Source: DL 9/2015 [corpo] art. 27 n.º 6 (vigor 2026-09-06). Attempt and negligence are always punishable, with
both limits halved. -/
def art27_frame (o : Offence) (legalPerson attemptOrNegligence : Bool) : Cents × Cents :=
  let f := art27_baseFrame o legalPerson
  if attemptOrNegligence then (f.1 / 2, f.2 / 2) else f

theorem art27_frames_nonempty_exact (o : Offence) (lp an : Bool) :
    (art27_frame o lp an).1 < (art27_frame o lp an).2 ∧
    (art27_baseFrame o lp).1 % 2 = 0 ∧ (art27_baseFrame o lp).2 % 2 = 0 := by
  cases o <;> cases lp <;> cases an <;> decide

theorem art27_n4_below_n3 (lp : Bool) :
    (art27_baseFrame .regulationNonRegularIntl lp).2 < (art27_baseFrame .regulationGeneral lp).2 ∧
    (art27_baseFrame .regulationNonRegularIntl lp).1 < (art27_baseFrame .regulationGeneral lp).1 := by
  cases lp <;> decide

/-! ## Art. 28 -/

inductive Authority | IMT | AMT
  deriving DecidableEq, Repr

/-- Source: DL 9/2015 [corpo] art. 28 n.º 1 (vigor 2026-09-06). IMT instructs art. 27 n.º 2 (passenger) offences;
n.º 2: AMT processes all the others. -/
def art28_competent : Offence → Authority
  | .passengerDuties => .IMT
  | _ => .AMT

/-- Source: DL 9/2015 [corpo] art. 28 n.º 4 (vigor 2026-09-06). AMT coimas on ASAE-supervised entities are
communicated to ASAE within 10 days after the decision becomes final. -/
def art28_asaeCommunicationInTime (asaeSupervised : Bool) (final communicated : Date) : Bool :=
  !asaeSupervised || (decide (final.toDays ≤ communicated.toDays) &&
    decide (communicated.toDays ≤ final.toDays + 10))

/-! ## Art. 29 -/

/-- Source: DL 9/2015 [corpo] art. 29 (vigor 1900-01-01). Proceeds of coimas (10⁻⁵ cent): 60 % State, 10 % entity
that drew up the report, 30 % entity applying the coima. -/
def art29_split (coima : Cents) : Int × Int × Int :=
  (scaled coima 60000, scaled coima 10000, scaled coima 30000)

theorem art29_split_total (c : Cents) :
    (art29_split c).1 + (art29_split c).2.1 + (art29_split c).2.2 = c * 100000 := by
  simp only [art29_split, scaled]; omega

/-! ## Art. 32 -/

/-- Source: DL 9/2015 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Domestic regular services are exempt from Reg.
arts. 8, 11 and 21. -/
def art32_exemptRegArticle (domesticRegular : Bool) (regArt : Nat) : Bool :=
  domesticRegular && [8, 11, 21].contains regArt

/-- Source: DL 9/2015 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The exemption runs four years and may be renewed
once for another four years, on communication to the European Commission. -/
def art32_exemptionInForce (start t : Date) (renewedAndCommunicated : Bool) : Bool :=
  let end1 : Date := ⟨start.y + 4, start.m, start.d⟩
  let end2 : Date := ⟨start.y + 8, start.m, start.d⟩
  decide (start ≤ t) && (decide (t < end1) || (renewedAndCommunicated && decide (t < end2)))

end Law.Acts.DL_9_2015.P007
