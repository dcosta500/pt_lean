import Law.Common

/-!
# DLR 10/2020/M — Madeira PRAHABITAR housing support (purchase and rental tracks), batch 007

## Articles formalized ([corpo])
6 (purchase support: amount capped by the typology limit and by charges net of other public support;
paid at the final deed; 20 / 60 business-day deadlines for promise and deed, else automatic caducidade),
8 (contract requirements: mention of the act and the portaria, IHM declaration, fiscal-compliance clause,
copies within 5 business days), 9 (7-year inalienability and permanent-residence ónus, cessation causes,
nullity of sales), 10 (20-year IHM preference right on onerous, voluntary or coercive, sale),
20 (rental support up to 2/3 of the monthly rent, net of other public support; 12-month periods; ends with
the lease; renegotiated rents not accepted), 22 (reassessment: 10 days to submit documents, effects from the
month after the communication), 23 (penalties: immediate cessation, 2-year bar, refund of all amounts
received + 10 % + default interest, prior hearing required), 29 (entry into force on publication of the
portaria; in force until 2030-12-31, still applied to proposals filed by then).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 28: the regulating instrument is a joint portaria of the regional finance and housing members —
  its date and every amount it fixes are parameters.
* Art. 4 (shown in the DB as revoked): 120-day validity of sale proposals — used only for the note on
  art. 8 n.º 3.

## Modelling choices and readings
* Money in integer cents. The portaria amount (art. 6 n.º 1, art. 20 n.º 1), the typology limit (art. 6 n.º 4),
  the charges borne by the beneficiary and other public support are inputs.
* "Dias úteis" periods are Nat inputs already counted in business days from the trigger the article names
  (holidays are not modelled). Art. 22 n.º 2 says "10 dias" without "úteis": the count is an input in whatever
  unit the reader adopts.
* Year periods (arts. 9 and 10) are computed by adding years to the calendar date (same day and month); the
  period is the half-open interval [start, start + n years).
* Art. 23 n.º 3 "+10 %" is computed exactly as 110/100 of the amount received, floored to the cent; default
  interest is an input. Art. 23 n.º 1 does not say from when the 2-year bar runs; its start date is an input.
* Art. 23 n.º 2 is an open list ("designadamente"): the listed cases are encoded, plus a free `otherBreach` flag.

## Findings
none.

## Notes (not findings)
* Art. 9 n.º 3 lets the ónus cease for a judicial sale enforcing the purchase loan, a tax or a social-security
  debt, but art. 10 still gives IHM a preference right on that coercive sale (`judicial_sale_free_of_onus_but_preference`).
  The 7-year ónus lies strictly inside the 20-year preference period (`onus_within_preference`).
* Art. 6 n.º 3 fixes the 20 / 60 business-day deadlines in the act itself, while art. 8 n.º 3 sends the same
  deadlines to the portaria "sem prejuízo do disposto no artigo 4.º do mesmo"; "do mesmo" grammatically
  points at the portaria, and art. 4 of the act (sale-proposal validity) is shown as revoked. The act's own
  deadlines are encoded.
* Art. 22 n.º 1 starts the reassessment "a requerimento do beneficiário", n.º 2 runs the 10 days from a
  notification by IHM; both are encoded as stated.
* Art. 20 n.º 3 limits the support by the vigency of art. 29, but art. 29 keeps the act applicable to proposals
  filed by 2030-12-31; whether rental support renews after that date depends on that saving clause.
* Art. 23 n.º 2 d) is revoked; n.º 2 e) refers to the 7-year period of art. 9 n.º 2 and is therefore excluded
  where the ónus has ceased under art. 9 n.º 3 (`invalidity_excuses_nonresidence`).
-/

namespace Law.Acts.DLR_10_2020_M.P007

open Law

/-! ## Calendar helpers -/

/-- Date `n` years after `t` (same day and month). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

theorem addYears_key (t : Date) (n : Nat) : (addYears t n).key = t.key + n * 10000 := by
  simp [addYears, Date.key]; rw [Nat.add_mul]; omega

/-- `d` lies in the half-open period of `n` years from `start`. -/
def withinYears (start d : Date) (n : Nat) : Prop := start ≤ d ∧ d < addYears start n

instance (start d : Date) (n : Nat) : Decidable (withinYears start d n) := by
  unfold withinYears; exact inferInstance

/-! ## Art. 6 — purchase support -/

/-- Source: DLR 10/2020/M [corpo] art. 6 n.º 3 (vigor 2022-08-15). Promise within 20 business days of notification of approval. -/
def promiseDeadlineBD : Nat := 20

/-- Source: DLR 10/2020/M [corpo] art. 6 n.º 3 (vigor 2022-08-15). Final deed within 60 business days of the same notification. -/
def deedDeadlineBD : Nat := 60

/-- Source: DLR 10/2020/M [corpo] art. 6 n.º 3 (vigor 2022-08-15). Automatic caducidade of the right to support when the promise
(business days after notification, `none` = not signed) or the deed is late. `elapsed` = business days since notification now. -/
def purchaseRightLapsed (promiseAt deedAt : Option Nat) (elapsed : Nat) : Bool :=
  let late (deadline : Nat) : Option Nat → Bool
    | some k => decide (deadline < k)
    | none => decide (deadline < elapsed)
  late promiseDeadlineBD promiseAt || late deedDeadlineBD deedAt

/-- Source: DLR 10/2020/M [corpo] art. 6 n.º 1, n.º 4, n.º 5 (vigor 2022-08-15). Maximum purchase support: portaria amount (n.º 1),
capped by the typology limit for the household size (n.º 4) and by the charges net of other public support (n.º 5). -/
def maxPurchaseSupport (portariaAmount typologyLimit charges otherSupport : Cents) : Cents :=
  max 0 (min (min portariaAmount typologyLimit) (charges - otherSupport))

/-- Source: DLR 10/2020/M [corpo] art. 6 n.º 2 (vigor 2022-08-15). The support is paid only at the final deed of a home for
permanent residence (and only while the right has not lapsed under n.º 3). -/
def purchaseSupportPayable (atFinalDeed permanentResidence lapsed : Bool) : Bool :=
  atFinalDeed && permanentResidence && !lapsed

theorem purchase_total_within_charges (p t c o : Cents) (hc : o ≤ c) :
    maxPurchaseSupport p t c o + o ≤ c := by
  unfold maxPurchaseSupport; unfold Cents at *; omega

theorem purchase_within_typology (p t c o : Cents) (ht : 0 ≤ t) :
    maxPurchaseSupport p t c o ≤ t := by
  unfold maxPurchaseSupport; unfold Cents at *; omega

/-- Signing both contracts on time never lapses the right, whatever the current date. -/
theorem on_time_never_lapses (a b e : Nat) (ha : a ≤ 20) (hb : b ≤ 60) :
    purchaseRightLapsed (some a) (some b) e = false := by
  simp [purchaseRightLapsed, promiseDeadlineBD, deedDeadlineBD]; omega

/-- Even with the promise signed, no deed by business day 61 means caducidade. -/
theorem no_deed_after_60_lapses (a e : Nat) (he : 60 < e) :
    purchaseRightLapsed (some a) none e = true := by
  simp [purchaseRightLapsed, promiseDeadlineBD, deedDeadlineBD]; omega

/-! ## Art. 8 — contracts -/

/-- Source: DLR 10/2020/M [corpo] art. 8 n.º 4 (vigor 2022-08-15). Copies of each contract to IHM within 5 business days of signing. -/
def copyDeadlineBD : Nat := 5

/-- Source: DLR 10/2020/M [corpo] art. 8 n.º 1, n.º 2, n.º 5 (vigor 2022-08-15). A promise / final contract is accepted only if it
expressly mentions the act and the portaria, (final contract) incorporates the IHM declaration, and states compliance with tax duties. -/
def contractAccepted (isFinal mentionsActAndPortaria hasIhmDeclaration statesTaxCompliance : Bool) : Bool :=
  mentionsActAndPortaria && (!isFinal || hasIhmDeclaration) && statesTaxCompliance

/-- Source: DLR 10/2020/M [corpo] art. 8 n.º 4 (vigor 2022-08-15). Copy delivered on time (`delivered` = business days after signing). -/
def copyOnTime (delivered : Nat) : Bool := delivered ≤ copyDeadlineBD

/-! ## Art. 9 — ónus -/

/-- Source: DLR 10/2020/M [corpo] art. 9 n.º 1, n.º 2 (vigor 2022-08-15). Ónus period: seven years from the purchase. -/
def onusYears : Nat := 7

/-- Source: DLR 10/2020/M [corpo] art. 9 n.º 3 (vigor 2022-08-15). Causes that end the ónus early. -/
inductive OnusCessation where
  | death
  | invalidity
  | judicialSaleForPurchaseDebt
  | judicialSaleForTaxDebt
  | judicialSaleForSocialSecurityDebt
  deriving DecidableEq, Repr

/-- Source: DLR 10/2020/M [corpo] art. 9 n.º 1, n.º 2, n.º 3 (vigor 2022-08-15). The ónus binds on date `d` iff `d` is within seven
years of the purchase and no cessation cause has occurred. -/
def onusActive (purchase d : Date) (cessation : Option OnusCessation) : Bool :=
  decide (withinYears purchase d onusYears) && cessation.isNone

/-- Source: DLR 10/2020/M [corpo] art. 9 n.º 1, n.º 4 (vigor 2022-08-15). An inter vivos sale on date `d` is null when the ónus is
active (judicial sales for the listed debts end the ónus, so they are not caught). -/
def saleNull (purchase d : Date) (cessation : Option OnusCessation) (interVivos : Bool) : Bool :=
  interVivos && onusActive purchase d cessation

/-! ## Art. 10 — preference -/

/-- Source: DLR 10/2020/M [corpo] art. 10 (vigor 2022-08-15). IHM preference period: first 20 years from acquisition. -/
def preferenceYears : Nat := 20

/-- Source: DLR 10/2020/M [corpo] art. 10 (vigor 2022-08-15). IHM has a preference right on an onerous sale (voluntary or coercive)
on date `d` within 20 years of acquisition. -/
def ihmPreference (acquisition d : Date) (onerous : Bool) : Bool :=
  onerous && decide (withinYears acquisition d preferenceYears)

theorem onus_within_preference (p d : Date) (c : Option OnusCessation) :
    onusActive p d c = true → ihmPreference p d true = true := by
  simp only [onusActive, ihmPreference, withinYears, Bool.and_eq_true, decide_eq_true_eq, Bool.true_and]
  intro ⟨⟨h1, h2⟩, _⟩
  refine ⟨h1, ?_⟩
  show d.key < (addYears p preferenceYears).key
  have : d.key < (addYears p onusYears).key := h2
  rw [addYears_key] at *; simp [onusYears, preferenceYears] at *; omega

/-- A judicial sale for the purchase loan in year 3 is not null (art. 9 n.º 3), yet IHM may pre-empt it (art. 10). -/
theorem judicial_sale_free_of_onus_but_preference :
    saleNull ⟨2023, 1, 10⟩ ⟨2026, 1, 10⟩ (some .judicialSaleForPurchaseDebt) true = false ∧
    ihmPreference ⟨2023, 1, 10⟩ ⟨2026, 1, 10⟩ true = true := by decide

/-- A voluntary sale in year 10 is valid (ónus over) but still subject to IHM preference. -/
theorem year10_sale_valid_with_preference :
    saleNull ⟨2023, 1, 10⟩ ⟨2033, 1, 10⟩ none true = false ∧
    ihmPreference ⟨2023, 1, 10⟩ ⟨2033, 1, 10⟩ true = true := by decide

/-! ## Art. 20 — rental support -/

/-- Source: DLR 10/2020/M [corpo] art. 20 n.º 2, n.º 5 (vigor 2024-02-03). Admissible monthly rental support `s`: non-negative,
at most 2/3 of the monthly rent, and with other public support for the same lease not above the rent. -/
def rentSupportAdmissible (s rent other : Cents) : Prop :=
  0 ≤ s ∧ 3 * s ≤ 2 * rent ∧ s + other ≤ rent

/-- Source: DLR 10/2020/M [corpo] art. 20 n.º 2, n.º 5 (vigor 2024-02-03). Largest admissible support (floor to the cent). -/
def maxRentSupport (rent other : Cents) : Cents :=
  max 0 (min (2 * rent / 3) (rent - other))

/-- Source: DLR 10/2020/M [corpo] art. 20 n.º 3 (vigor 2024-02-03). Initial (and renewal) period, in months. -/
def rentSupportPeriodMonths : Nat := 12

/-- Source: DLR 10/2020/M [corpo] art. 20 n.º 3, n.º 4, n.º 6 (vigor 2024-02-03). Support continues in month `m` (months since start)
iff the lease is not renegotiated upward (n.º 6), the lease is still running (n.º 4), and either the initial 12 months are not over or
the last annual reassessment (art. 22) was favourable. -/
def rentSupportContinues (m : Nat) (leaseRunning renegotiatedIncrease reassessedFavourably : Bool) : Bool :=
  !renegotiatedIncrease && leaseRunning && (decide (m < rentSupportPeriodMonths) || reassessedFavourably)

theorem maxRentSupport_admissible (rent other : Cents) (hr : 0 ≤ rent) (hor : other ≤ rent) :
    rentSupportAdmissible (maxRentSupport rent other) rent other := by
  unfold rentSupportAdmissible maxRentSupport; unfold Cents at *
  omega

/-- Other public support up to one third of the rent does not reduce the regional support. -/
theorem small_other_support_no_reduction (rent other : Cents) (ho : 0 ≤ other)
    (h : 3 * other ≤ rent) : maxRentSupport rent other = 2 * rent / 3 := by
  unfold maxRentSupport; unfold Cents at *; omega

theorem lease_end_stops_support (m : Nat) (r f : Bool) :
    rentSupportContinues m false r f = false := by
  simp [rentSupportContinues]

/-! ## Art. 22 — reassessment -/

/-- Source: DLR 10/2020/M [corpo] art. 22 n.º 2 (vigor 1900-01-01). Documents due within 10 days of the notification. -/
def reassessmentDocsDeadline : Nat := 10

/-- Source: DLR 10/2020/M [corpo] art. 22 n.º 1, n.º 2 (vigor 1900-01-01). Reassessment can run only after the initial 12 months
(art. 20 n.º 3) and on the beneficiary's request; documents count as submitted on time within 10 days. -/
def reassessmentDocsOnTime (monthsElapsed : Nat) (requested : Bool) (daysAfterNotification : Nat) : Bool :=
  decide (rentSupportPeriodMonths ≤ monthsElapsed) && requested && decide (daysAfterNotification ≤ reassessmentDocsDeadline)

/-- Source: DLR 10/2020/M [corpo] art. 22 n.º 3 (vigor 1900-01-01). The result takes effect in the month following the written
communication: returns (year, month). -/
def reassessmentEffectMonth (communication : Date) : Nat × Nat :=
  if communication.m = 12 then (communication.y + 1, 1) else (communication.y, communication.m + 1)

theorem reassessment_effect_strictly_later (c : Date) :
    c.y * 12 + c.m < (reassessmentEffectMonth c).1 * 12 + (reassessmentEffectMonth c).2 := by
  unfold reassessmentEffectMonth; split <;> simp <;> omega

/-! ## Art. 23 — penalties -/

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 2 (vigor 1900-01-01). Breaches listed (open list; d) revoked). `inOnusPeriod` is
art. 9 n.º 2 period with the ónus still active (art. 9 n.º 3). -/
structure Breaches where
  falseDeclarations : Bool
  docsNotSubmittedWhenRequested : Bool
  rentReceiptsNotDelivered : Bool
  purchasedHomeNotResidence : Bool
  inOnusPeriod : Bool
  rentedHomeNotResidenceDuringLease : Bool
  otherBreach : Bool

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 2 (vigor 1900-01-01). Whether the beneficiary is in breach. -/
def inBreach (b : Breaches) : Bool :=
  b.falseDeclarations || b.docsNotSubmittedWhenRequested || b.rentReceiptsNotDelivered ||
  (b.purchasedHomeNotResidence && b.inOnusPeriod) || b.rentedHomeNotResidenceDuringLease || b.otherBreach

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 1, n.º 4 (vigor 1900-01-01). Penalties apply only on breach and after the prior hearing. -/
def penaltiesApply (b : Breaches) (priorHearingHeld : Bool) : Bool := inBreach b && priorHearingHeld

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 1 (vigor 1900-01-01). Bar on applying to any regional housing programme: 2 years. -/
def barYears : Nat := 2

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 1 (vigor 1900-01-01). Applicant barred on date `d` (bar start is an input). -/
def barred (barStart d : Date) : Bool := decide (withinYears barStart d barYears)

/-- Source: DLR 10/2020/M [corpo] art. 23 n.º 3 (vigor 1900-01-01). Debt to IHM: all amounts received + 10 % (floored) + default interest. -/
def debtOnBreach (received interest : Cents) : Cents := received * 110 / 100 + interest

theorem debt_at_least_received (r i : Cents) (hr : 0 ≤ r) (hi : 0 ≤ i) : r ≤ debtOnBreach r i := by
  unfold debtOnBreach; unfold Cents at *; omega

theorem no_penalty_without_hearing (b : Breaches) : penaltiesApply b false = false := by
  simp [penaltiesApply]

/-- Non-residence in the purchased home after the ónus has ceased (e.g. invalidity, art. 9 n.º 3) is not breach e). -/
theorem invalidity_excuses_nonresidence (p d : Date) :
    inBreach ⟨false, false, false, true, onusActive p d (some .invalidity), false, false⟩ = false := by
  simp [inBreach, onusActive]

/-! ## Art. 29 — vigency -/

/-- Source: DLR 10/2020/M [corpo] art. 29 (vigor 1900-01-01). Last day of vigency. -/
def vigencyEnd : Date := ⟨2030, 12, 31⟩

/-- Source: DLR 10/2020/M [corpo] art. 29 (vigor 1900-01-01). The act applies to a proposal filed on `filed` iff it was filed between
the publication of the portaria (entry into force) and 2030-12-31; it keeps applying to such proposals after that date. -/
def actAppliesToProposal (portariaPublished filed : Date) : Bool :=
  decide (portariaPublished ≤ filed) && decide (filed ≤ vigencyEnd)

theorem filed_after_2030_excluded (p f : Date) (h : vigencyEnd < f) : actAppliesToProposal p f = false := by
  simp only [actAppliesToProposal, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; intro h'; exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)

end Law.Acts.DLR_10_2020_M.P007
