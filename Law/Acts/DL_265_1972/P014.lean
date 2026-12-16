import Law.Common

/-!
# DL 265/1972 (Regulamento Geral das Capitanias) — batch 014

## Articles formalized ([decreto])
201 (one-third gratuity to the crew of a State vessel that finds or sweeps up an anchor; who pays),
203 (48-hour period to declare found anchors; forfeiture of the finder's share),
205 (sea reports presented within 48 hours; discharge barred until confirmed, save urgency / force majeure),
240 (delivery of collected revenue: by day 10 of the following month, or within 2 days for very large sums),
241 (number of copies of delivery slips; dispatch of duplicates / quadruplicates by day 15 of the following month;
booking within the fiscal year of collection),
250 (entry into force ninety days after publication on 1972-07-31).

## Modelling choices and readings
* Money in cents (`Law.Cents`). The one-third share is kept exact: we model the share `s` of value `v` through
  `3 * s = v` when `v` is divisible by 3 and otherwise give `v / 3` (floor); the statute does not say how to round.
* Art. 201 n.º 1 takes the value "fixado nos termos do artigo 199.º". Art. 199 n.º 1 (read from the DB) gives the
  finder "um terço do seu valor, depois de deduzidas as despesas feitas". Whether that deduction is part of
  "fixing the value" (and so applies to the crew under art. 201) is not settled; both readings are encoded
  (`crewShareDeducting`, `crewShareGross`) and `crew_readings_differ` shows they part exactly when expenses > 0.
  The valuation procedure itself (one or three experts, art. 199 n.º 2) is an input (the agreed value).
* Art. 201 n.º 2: payer is the owner "quando a ele tiver direito", or the State "no caso do artigo anterior"
  (art. 200: owner did not pay within 90 days and lost the anchor to the State). Owner entitlement is an input.
* Art. 203: the 48 hours are counted from finding / sweeping (the text gives no other trigger); elapsed hours are
  an input. We apply the forfeiture also to the crew share of art. 201, since art. 203 speaks of "quem os rocegou
  ou achou" without exception; the criminal sanction is out of scope.
* Art. 205 n.º 1: the 48 hours have no stated trigger in the text (arrival is the natural one); elapsed hours are an
  input. Urgency / force majeure (n.º 3) are Bool inputs.
* Art. 240 n.º 2 b) "cobranças muito vultosas" is a judgment call: Bool input. "Dois dias" counted as calendar days.
* Art. 241 n.º 3 a) "até ao dia 15 do mês seguinte a que respeite a receita".

## Notes (not findings)
* Art. 240 n.º 1 ("No fim de cada mês, ou sempre que o aconselhe o montante") is ordered by n.º 2 a)/b) deadlines;
  the duplicate dispatch deadline of art. 241 (day 15) falls after the delivery deadline (day 10)
  (`dispatch_after_delivery`), so the sequence is coherent.
* Art. 241 n.º 3 c) refers to the "6.ª Repartição da Direcção-Geral da Contabilidade Pública", an organ of 1972.

## Findings
None.

## Left out
Art. 240 n.º 3-5 and art. 241 n.º 1-2 beyond the copy count (bookkeeping / place of payment, no decidable
condition), the confirmation procedure of sea reports under the Commercial Code (art. 205 n.º 2).
-/

namespace Law.Acts.DL_265_1972.P014

open Law

/-! ## Art. 199 (outside the batch, used by art. 201) -/

/-- Source: DL 265/1972 [decreto] art. 199 n.º 1 (vigor 1900-01-01). A third of the value after deducting the
expenses incurred (floor; negative net counts as 0). -/
def thirdAfterExpenses (value expenses : Cents) : Cents :=
  (max 0 (value - expenses)) / 3

/-! ## Art. 201 -/

/-- Source: DL 265/1972 [decreto] art. 201 n.º 1 (vigor 1900-01-01). Crew share, reading A: the value is fixed as in
art. 199, expenses deducted, and the crew gets one third. -/
def crewShareDeducting (value expenses : Cents) : Cents := thirdAfterExpenses value expenses

/-- Source: DL 265/1972 [decreto] art. 201 n.º 1 (vigor 1900-01-01). Crew share, reading B: one third of the
assessed value, without deducting expenses. -/
def crewShareGross (value : Cents) : Cents := (max 0 value) / 3

/-- Who pays the gratuity. -/
inductive Payer | owner | state
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 201 n.º 2 (vigor 1900-01-01). The owner pays when entitled to the anchor;
in the case of art. 200 (owner lost the right) the State pays. -/
def gratuityPayer (ownerEntitled : Bool) : Payer :=
  if ownerEntitled then .owner else .state

/-! ## Art. 203 -/

/-- Source: DL 265/1972 [decreto] art. 203 (vigor 1900-01-01). Declaration period, in hours. -/
def manifestHours : Nat := 48

/-- Source: DL 265/1972 [decreto] art. 203 (vigor 1900-01-01). A found or swept anchor not declared at the maritime
office within 48 hours is deemed concealed. -/
def concealed (declared : Bool) (hoursToDeclaration : Nat) : Bool :=
  !declared || hoursToDeclaration > manifestHours

/-- Source: DL 265/1972 [decreto] art. 203 (vigor 1900-01-01). The finder's share is forfeited if the anchor is
deemed concealed. -/
def shareAfterManifest (share : Cents) (declared : Bool) (hoursToDeclaration : Nat) : Cents :=
  if concealed declared hoursToDeclaration then 0 else share

/-- Source: DL 265/1972 [decreto] art. 201 n.º 1 (vigor 1900-01-01). Crew share of a State vessel under reading A,
subject to the art. 203 forfeiture. -/
def crewGratuity (value expenses : Cents) (declared : Bool) (hours : Nat) : Cents :=
  shareAfterManifest (crewShareDeducting value expenses) declared hours

/-! ## Art. 205 -/

/-- Source: DL 265/1972 [decreto] art. 205 n.º 1 (vigor 1900-01-01). Sea report presented to the maritime or
consular authority within 48 hours. -/
def seaReportOnTime (hoursToPresentation : Nat) : Bool := hoursToPresentation ≤ 48

/-- Source: DL 265/1972 [decreto] art. 205 n.º 3 (vigor 1900-01-01). Discharge may start only once the sea report
is confirmed, save urgency or force majeure. -/
def mayDischarge (reportConfirmed urgency forceMajeure : Bool) : Bool :=
  reportConfirmed || urgency || forceMajeure

/-! ## Art. 240 -/

/-- Source: DL 265/1972 [decreto] art. 240 n.º 2 a) (vigor 1900-01-01). Ordinary delivery deadline: day 10 of the
month following collection. -/
def ordinaryDeliveryDeadline (collected : Date) : Date :=
  if collected.m = 12 then ⟨collected.y + 1, 1, 10⟩ else ⟨collected.y, collected.m + 1, 10⟩

/-- Source: DL 265/1972 [decreto] art. 240 n.º 2 b) (vigor 1900-01-01). Delivery deadline: for very large
collections, at most two days after receipt; otherwise day 10 of the following month. -/
def deliveryDeadline (collected : Date) (veryLarge : Bool) : Date :=
  if veryLarge then collected.addDays 2 else ordinaryDeliveryDeadline collected

/-- Source: DL 265/1972 [decreto] art. 240 n.º 2 (vigor 1900-01-01). Delivery on `paid` is timely. -/
def deliveryTimely (collected paid : Date) (veryLarge : Bool) : Bool :=
  decide (paid ≤ deliveryDeadline collected veryLarge)

/-! ## Art. 241 -/

/-- Kind of revenue. -/
inductive Revenue | state | other
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 241 n.º 1 (vigor 1900-01-01). Delivery slips: quadruplicate for State
revenue, triplicate for the rest. -/
def slipCopies : Revenue → Nat
  | .state => 4
  | .other => 3

/-- Source: DL 265/1972 [decreto] art. 241 n.º 3 (vigor 1900-01-01). Copies returned to the maritime office after the
receiving entity keeps the original: duplicate to the administrative council, triplicate to file, quadruplicate
(when any) to the 6.ª Repartição. -/
def returnedCopies (r : Revenue) : Nat := slipCopies r - 1

/-- Source: DL 265/1972 [decreto] art. 241 n.º 3 a) (vigor 1900-01-01). Duplicates (and, by c), quadruplicates)
are dispatched by day 15 of the month following the month of the revenue. -/
def dispatchDeadline (revenueMonth : Date) : Date :=
  if revenueMonth.m = 12 then ⟨revenueMonth.y + 1, 1, 15⟩ else ⟨revenueMonth.y, revenueMonth.m + 1, 15⟩

/-- Source: DL 265/1972 [decreto] art. 241 n.º 4 (vigor 1900-01-01). Booking must fall within the fiscal (here:
calendar) year in which the revenue was collected. -/
def bookingInYear (collected booked : Date) : Bool := booked.y == collected.y

/-! ## Art. 250 -/

/-- Source: DL 265/1972 [decreto] art. 250 (vigor 1900-01-01). Publication date (DG n.º 177/1972, 1.º supl.). -/
def publication : Date := ⟨1972, 7, 31⟩

/-- Source: DL 265/1972 [decreto] art. 250 (vigor 1900-01-01). Entry into force ninety days after publication. -/
def entryIntoForce : Date := publication.addDays 90

/-! ## Theorems -/

/-- The two readings of art. 201 n.º 1 coincide when there are no expenses, and reading A is never more. -/
theorem crew_readings_agree_no_expenses (v : Cents) :
    crewShareDeducting v 0 = crewShareGross v := by
  simp [crewShareDeducting, thirdAfterExpenses, crewShareGross]

theorem crew_deducting_le_gross (v e : Cents) (he : 0 ≤ e) :
    crewShareDeducting v e ≤ crewShareGross v := by
  unfold crewShareDeducting thirdAfterExpenses crewShareGross
  unfold Cents at *
  omega

/-- The readings differ, e.g. value 300 €, expenses 30 €: 90 € vs 100 €. -/
theorem crew_readings_differ :
    crewShareDeducting 30000 3000 = 9000 ∧ crewShareGross 30000 = 10000 := by decide

/-- The share never exceeds a third of the value. -/
theorem share_le_third (v e : Cents) (he : 0 ≤ e) (hv : 0 ≤ v) :
    3 * crewShareDeducting v e ≤ v := by
  unfold crewShareDeducting thirdAfterExpenses
  unfold Cents at *
  omega

/-- Late or missing declaration zeroes the crew share whatever the value. -/
theorem late_declaration_forfeits (v e : Cents) (h : Nat) (hl : h > 48) (d : Bool) :
    crewGratuity v e d h = 0 := by
  simp [crewGratuity, shareAfterManifest, concealed, manifestHours, hl]

/-- A declaration at exactly 48 hours keeps the share. -/
theorem declaration_at_48_keeps (v e : Cents) :
    crewGratuity v e true 48 = crewShareDeducting v e := by
  simp [crewGratuity, shareAfterManifest, concealed, manifestHours]

/-- Without confirmation, urgency or force majeure, discharge is barred. -/
theorem no_discharge_unconfirmed : mayDischarge false false false = false := rfl

/-- The two-day rule for very large sums is the stricter one, including across a year end. -/
theorem veryLarge_deadlines :
    deliveryDeadline ⟨2024, 12, 30⟩ true = ⟨2025, 1, 1⟩ ∧
    deliveryDeadline ⟨2024, 12, 30⟩ false = ⟨2025, 1, 10⟩ ∧
    deliveryDeadline ⟨2024, 3, 2⟩ true = ⟨2024, 3, 4⟩ := by decide

/-- The duplicate dispatch deadline (art. 241) always falls after the ordinary delivery deadline (art. 240). -/
theorem dispatch_after_delivery (t : Date) :
    ordinaryDeliveryDeadline t < dispatchDeadline t := by
  unfold ordinaryDeliveryDeadline dispatchDeadline
  split <;> show Date.key _ < Date.key _ <;> simp only [Date.key] <;> omega

/-- State revenue produces one more returned copy (the quadruplicate for Contabilidade Pública). -/
theorem state_extra_copy : returnedCopies .state = returnedCopies .other + 1 := rfl

/-- Entry into force: 29 October 1972. -/
theorem entry_into_force_date : entryIntoForce = ⟨1972, 10, 29⟩ := by decide +kernel

end Law.Acts.DL_265_1972.P014
