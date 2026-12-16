import Law.Common

/-!
# DLR 7/2012/M (Madeira regional real-estate regime), batch 013

## Articles formalized
* art. 6 (consulta prévia): when a service may go on to acquire/lease after asking the DRPA (n.º 3).
* art. 20 (listas provisórias): publication media (n.º 5) and the 30-day complaint period (n.º 6).
* art. 31 (prazo da cessão a título precário): 30-year cap, renewals by equal periods.
* art. 32 (restituição na cessão): 120-day notice, 30-day restitution, late-return indemnity, no compensation.
* art. 35 (reversão): grounds, no refund, two-year limit.
* art. 38 (arrendamento por ajuste direto): the grounds a) to f).
* art. 41 (denúncia): grounds, 120-day notice, eviction and loss of the art. 42 indemnity.
* art. 42 (indemnização): one rent per month of anticipation, cap 12 rents, capped improvement compensation,
  exclusion when an equivalent property is provided.
* art. 43 (antecipação de rendas): cap of two thirds of the term; denúncia during the prepaid period.
* art. 51 (casa de função, utilização): who may live there, sole use, liability for extraordinary repairs.
* art. 52 (casa de função, restituição): grounds, 90-day / one-year deadlines, eviction.
* art. 53 (despejo): 90-day deadline after notification for occupation without title; who orders it.
* art. 57 (procedimentos de venda): the procedures and the grounds for ajuste direto, incl. the 150 000 € ceiling.
* art. 60 (publicidade): minimum 20-day period for proposals; price and criteria in the notice.
* art. 61 (pagamento): cash or instalments, at most 15 years.
* art. 65 (propostas na hasta pública): value at least the base, 25 % cheque, form of delivery.
* art. 67 (praça): opening bid, minimum increment of 1 % of the base.
* art. 68 (adjudicação): 25 % on the spot net of the cheque, 5-day designation, 5 working days for the auto,
  30 days for the definitive decision.
* art. 69 (idoneidade): 10-day proof, extendable on justified motive.
* art. 70 (pagamento na hasta pública): 20 days, at most three semestral instalments, forfeiture.
* art. 78 (negociação): 5-day notice; negotiations may not worsen the offers overall.
* art. 79 (apreciação): adjudication decision notified within 10 days.
* art. 83 (permuta): special interest and the 50 % value cap.
* art. 85 (avaliações): 10-day binding information with tacit "no burden"; three-expert commission.

## Modelling choices and readings
* Money is `Cents` (`euro n` = n €). Calendar-day periods are `Date.addDays` from the triggering date (the trigger day
  is day 0); an act on the last day is in time. Working-day periods (art. 6 n.º 3, art. 68 n.º 4) are counts given as
  inputs, with no calendar. Year periods use `addYears` (same day and month; 29 February becomes 28 February).
* Facts left to judgment ("adequado", "interesse público devidamente fundamentado", "motivo devidamente justificado",
  "especial interesse", "globalmente menos favoráveis", "má utilização") are `Bool` inputs.
* Art. 6 n.º 3: once 30 working days pass without an answer the service may proceed; a later answer is ignored.
* Art. 32 n.º 3: "uma renda, ou fração de renda, por cada mês de atraso" is read with 30-day months, pro rata by day;
  the amount is returned in units of 1/30 cent, so it is exact.
* Art. 42 n.º 1: months of anticipation are whole months (an input). The improvement compensation is capped by the
  increase in rental value (n.º 2). Art. 41 n.º 3 removes the indemnity when the tenant does not leave in time.
* Art. 51 n.º 1: "parentes e afins em linha reta ou até 3.º grau da linha colateral" is read as applying the 3rd-degree
  limit to both kin and in-laws in the collateral line. The DB text lacks a comma after "economia comum"; it is read as
  a list.
* Art. 52 n.º 3 replaces the 90-day period of n.º 2 by one year from the death when the n.º 1 household lives there and
  has no other home.
* Art. 65 n.º 1: "cheque de montante correspondente a 25 %" is read as at least 25 % (`4 * cheque ≥ value`).
* Art. 67: the valid proposals passed in are those at or above the base (art. 65 n.º 1); bidding opens at the highest of
  them, or at the base when there is none.
* Art. 70 n.º 2: "até um máximo de três prestações semestrais": 1 to 3 instalments.
* Art. 83 n.º 1 b): "não exceda em 50 % o valor dos imóveis dados em permuta": acquired ≤ 150 % of given.

## Theorems
* `cession_total_unbounded`: art. 31 caps each period, not the total; renewals have no limit.
* `indemnity_le_cap`: art. 42 indemnity never exceeds 12 rents plus the rental-value increase.
* `lease_vs_sale_occupation_gap`: an occupant of 6 to 10 years may get an ajuste-direto lease (art. 38 e)) but not a
  sale on art. 57 n.º 4 e).
* `opening_ge_base`, `opening_ge_each`: art. 67 opening bid.
* `provisional_due_nonneg`: with an exact 25 % cheque, the art. 68 n.º 3 top-up is never negative.
* `instalments_within_cap`: the art. 70 n.º 2 schedule always fits the 15-year cap of art. 61 n.º 2.
* `late_notice_shortens_family_period`: under art. 52 n.º 3 (counted from death) the family of a deceased worker can
  have a later-starting but earlier-ending period than the 90 days of n.º 2 counted from notification, when the
  service notifies late. Noted, not a finding: n.º 3 is a fixed period from a fact the household knows.
* `permuta_boundary`: the 50 % cap of art. 83 is inclusive.

## Findings
None.

## Notes / left out
* Art. 31: the renewals are unlimited in number (`cession_total_unbounded`); the text says so ("por iguais períodos").
* Art. 52 n.º 4 applies art. 53 "com as devidas adaptações"; whether that adds the 90-day notice of art. 53 n.º 1 after
  the art. 52 period is left open (eviction under art. 52 is modelled as due when the art. 52 period ends).
* Art. 38 n.º 3 sends to "artigos 81.º e seguintes" (sale by ajuste direto), with adaptations: a note, not a defect.
* Art. 20 n.ºs 1 to 4, art. 65 n.ºs 2 to 4, art. 78 n.ºs 2, 4, 5, art. 79 n.ºs 1 to 3, 5, 6 and art. 85 n.ºs 1, 3
  are procedure/content with nothing to decide beyond the booleans modelled.
* Interest on instalments (art. 61 n.º 1) uses the State's deferral rates, which are not in the text: not modelled.
-/

namespace Law.Acts.DLR_7_2012_M.P013

open Law

def euro (n : Int) : Cents := n * 100

/-- Same day and month `k` years later; a 29 February that does not exist becomes 28 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- An act on `act` is in time for a period of `k` days from `start` (start day = day 0). -/
def withinDays (start act : Date) (k : Nat) : Bool := decide (act ≤ start.addDays k)

/-! ## Art. 6 — consulta prévia -/

/-- Source: DLR 7/2012/M [corpo] art. 6 n.º 3 (vigor 1900-01-01). Working days the DRPA has to answer. -/
def consultaDeadlineWorkingDays : Nat := 30

/-- DRPA answer: `none` = no answer yet; `some (available, workingDay)` = answer on that working day. -/
abbrev DrpaAnswer := Option (Bool × Nat)

/-- Source: DLR 7/2012/M [corpo] art. 6 n.º 1-3 (vigor 1900-01-01). A RAM service / public institute may move on to
the procedures of the following articles only after asking the DRPA (with the type, location and area), and then only
if the DRPA says no suitable property is available, or 30 working days pass with no answer. -/
def mayProceedAfterConsulta (askedWithCharacteristics : Bool) (answer : DrpaAnswer) (workingDaysElapsed : Nat) : Bool :=
  askedWithCharacteristics &&
    match answer with
    | some (available, day) =>
        if day ≤ consultaDeadlineWorkingDays then !available
        else decide (consultaDeadlineWorkingDays ≤ workingDaysElapsed)
    | none => decide (consultaDeadlineWorkingDays ≤ workingDaysElapsed)

/-! ## Art. 20 — listas provisórias -/

/-- Source: DLR 7/2012/M [corpo] art. 20 n.º 5 (vigor 1900-01-01). The lists must be published in the JORAM, in a
regional newspaper of wide circulation and on a public website. -/
def listsDulyPublished (joram newspaper website : Bool) : Bool := joram && newspaper && website

/-- Source: DLR 7/2012/M [corpo] art. 20 n.º 6 (vigor 1900-01-01). A complaint against the homologation of the
provisional lists is timely within 30 days from their publication in the JORAM. -/
def listComplaintTimely (joramPublication complaint : Date) : Bool := withinDays joramPublication complaint 30

/-! ## Art. 31 — prazo da cessão a título precário -/

/-- Source: DLR 7/2012/M [corpo] art. 31 (vigor 1900-01-01). A precarious cession is for at most 30 years. -/
def cessionPeriodOk (years : Nat) : Bool := decide (years ≤ 30)

/-- Source: DLR 7/2012/M [corpo] art. 31 (vigor 1900-01-01). It may be renewed by a period equal to the original one
whenever the grounds that justified it still hold. -/
def cessionRenewalOk (originalYears renewalYears : Nat) (groundsStillHold : Bool) : Bool :=
  cessionPeriodOk originalYears && groundsStillHold && renewalYears == originalYears

/-- Total duration after `k` renewals of a cession of `years` years. -/
def cessionTotal (years k : Nat) : Nat := years * (k + 1)

theorem cession_total_unbounded (N : Nat) :
    ∃ k, cessionRenewalOk 30 30 true = true ∧ N < cessionTotal 30 k :=
  ⟨N, by decide, by unfold cessionTotal; omega⟩

/-! ## Art. 32 — restituição na cessão -/

/-- Source: DLR 7/2012/M [corpo] art. 32 n.º 1 (vigor 1900-01-01). The cessionário must tell the DRPA it is leaving
at least 120 days in advance. -/
def vacateNoticeOk (notice vacate : Date) : Bool := decide (notice.addDays 120 ≤ vacate)

/-- Source: DLR 7/2012/M [corpo] art. 32 n.º 2 (vigor 1900-01-01). After the declaration of breach or inconvenience,
the property is returned free of burdens within 30 days of notification; no compensation is due. -/
def restitutionTimely (notification returned : Date) : Bool := withinDays notification returned 30

/-- Source: DLR 7/2012/M [corpo] art. 32 n.º 2 (vigor 1900-01-01). Compensation to the cessionário on restitution. -/
def restitutionCompensation : Cents := 0

/-- Source: DLR 7/2012/M [corpo] art. 32 n.º 3 (vigor 1900-01-01). Late-return indemnity to the RAM: one rent (or
fraction) per month of delay, read pro rata with 30-day months; result in units of 1/30 cent. -/
def lateReturnIndemnity30 (monthlyRent : Cents) (daysLate : Nat) : Int := monthlyRent * daysLate

/-- Source: DLR 7/2012/M [corpo] art. 32 n.º 4 (vigor 1900-01-01). Failure to return under n.º 2 lets the DRPA use the
eviction of art. 53. -/
def mayUseEviction32 (notification today : Date) (returned : Bool) : Bool :=
  !returned && decide (notification.addDays 30 < today)

/-! ## Art. 35 — reversão -/

/-- Source: DLR 7/2012/M [corpo] art. 35 n.º 1 (vigor 1900-01-01). Grounds for reversion: the property is not given
the purpose of the cession, or the cessionário culpably breaches its conditions. -/
def reversionGround (purposeNotPursued culpableBreach : Bool) : Bool := purposeNotPursued || culpableBreach

/-- Source: DLR 7/2012/M [corpo] art. 35 n.º 2 (vigor 1900-01-01). Reversion may be exercised only within two years of
official knowledge of the fact. -/
def reversionTimely (officialKnowledge exercise : Date) : Bool := decide (exercise ≤ addYears officialKnowledge 2)

/-- Source: DLR 7/2012/M [corpo] art. 35 n.º 1 (vigor 1900-01-01). Refund on reversion: none of the amounts paid nor of
improvements that cannot be removed without damage; removable improvements may be taken back. -/
def reversionRefund : Cents := 0

/-! ## Art. 38 — arrendamento por ajuste direto -/

structure LeaseDirect where
  noOffersInNegotiation : Bool
  auctionDeserted : Bool
  tenantPublicSector : Bool
  tenantPublicUtilityForOwnEnds : Bool
  yearsOccupied : Nat
  tenantIsOccupant : Bool
  publicInterestReasoned : Bool

/-- Source: DLR 7/2012/M [corpo] art. 38 n.º 1 a)-f) (vigor 1900-01-01). Grounds for a lease by ajuste direto
(e): occupied for more than five years by the tenant itself). -/
def leaseDirectAllowed (l : LeaseDirect) : Bool :=
  l.noOffersInNegotiation || l.auctionDeserted || l.tenantPublicSector || l.tenantPublicUtilityForOwnEnds ||
  (decide (5 < l.yearsOccupied) && l.tenantIsOccupant) || l.publicInterestReasoned

/-! ## Arts. 41-43 — denúncia, indemnização, antecipação de rendas -/

/-- Source: DLR 7/2012/M [corpo] art. 41 n.º 1-2 (vigor 1900-01-01). The RAM may terminate a lease early, without
court action, for its services or other public-interest purposes, with the member's authorisation and 120 days'
notice by the DRPA. -/
def denunciaValid (forPublicPurpose authorised : Bool) (notification effective : Date) : Bool :=
  forPublicPurpose && authorised && decide (notification.addDays 120 ≤ effective)

/-- Source: DLR 7/2012/M [corpo] art. 41 n.º 3 (vigor 1900-01-01). A tenant still there 120 days after notification is
subject to immediate eviction without court action and loses the art. 42 indemnity. -/
def denunciaDefault (notification : Date) (vacated : Option Date) : Bool :=
  match vacated with
  | some d => !(withinDays notification d 120)
  | none => true

/-- Source: DLR 7/2012/M [corpo] art. 42 n.º 1-3 (vigor 1900-01-01). Indemnity on public-interest denúncia: one rent
per month of anticipation, at most 12, plus compensation for authorised non-amortised improvements raising rental
value, capped by that increase; nothing if the RAM provides a functionally identical property, or (art. 41 n.º 3) if
the tenant did not leave in time. -/
def denunciaIndemnity (monthlyRent : Cents) (monthsAnticipation : Nat) (improvementComp rentalValueIncrease : Cents)
    (equivalentProvided defaulted : Bool) : Cents :=
  if equivalentProvided || defaulted then 0
  else monthlyRent * (min monthsAnticipation 12 : Nat) + max 0 (min improvementComp rentalValueIncrease)

theorem indemnity_le_cap (r : Cents) (m : Nat) (c inc : Cents) (e d : Bool) (hr : 0 ≤ r) (hinc : 0 ≤ inc) :
    denunciaIndemnity r m c inc e d ≤ 12 * r + inc := by
  unfold denunciaIndemnity
  split
  · unfold Cents at *; omega
  · have hm : ((min m 12 : Nat) : Int) ≤ 12 := by omega
    have : r * ((min m 12 : Nat) : Int) ≤ r * 12 := Int.mul_le_mul_of_nonneg_left hm hr
    unfold Cents at *; omega

/-- Source: DLR 7/2012/M [corpo] art. 43 n.º 1 (vigor 1900-01-01). Rent may be prepaid, with authorisation, for at
most two thirds of the contract term. -/
def prepaymentOk (authorised : Bool) (prepaidMonths termMonths : Nat) : Bool :=
  authorised && decide (3 * prepaidMonths ≤ 2 * termMonths)

/-- Source: DLR 7/2012/M [corpo] art. 43 n.º 2 (vigor 1900-01-01). During the prepaid period the RAM may terminate only
if it returns the prepaid rents with monetary correction (art. 42 indemnity still applies). -/
def denunciaAllowedDuringPrepayment (inPrepaidPeriod refundsWithCorrection : Bool) : Bool :=
  !inPrepaidPeriod || refundsWithCorrection

/-! ## Arts. 51-53 — casa de função, despejo -/

inductive Resident where
  | spouseOrPartner          -- cônjuge / união de facto
  | economiaComum
  | kinStraight (deg : Nat)  -- parentes em linha reta
  | inLawStraight (deg : Nat)
  | kinCollateral (deg : Nat)
  | inLawCollateral (deg : Nat)
  | legalDuty                -- obrigação de convivência ou de alimentos
  | other

/-- Source: DLR 7/2012/M [corpo] art. 51 n.º 1 (vigor 1900-01-01). Who may live in a casa de função besides the
worker: spouse/partner, economia comum, kin and in-laws in the straight line, or up to the 3rd collateral degree, and
those owed cohabitation or maintenance by law, court decision or non-housing contract. -/
def mayReside : Resident → Bool
  | .spouseOrPartner | .economiaComum | .legalDuty => true
  | .kinStraight _ | .inLawStraight _ => true
  | .kinCollateral d | .inLawCollateral d => decide (d ≤ 3)
  | .other => false

/-- Source: DLR 7/2012/M [corpo] art. 51 n.º 2 (vigor 1900-01-01). Use other than housing of those persons is
forbidden. -/
def useAllowed (housingOnly : Bool) (residents : List Resident) : Bool := housingOnly && residents.all mayReside

/-- Source: DLR 7/2012/M [corpo] art. 51 n.º 4 (vigor 1900-01-01). Extraordinary repairs are paid by the allocating
service unless caused by misuse (then the worker, under n.º 3). -/
def extraordinaryRepairsByService (misuse : Bool) : Bool := !misuse

structure ReturnGrounds where
  retirement : Bool
  dismissal : Bool
  death : Bool
  professionalChange : Bool
  mobilityElsewhere : Bool

/-- Source: DLR 7/2012/M [corpo] art. 52 n.º 1 (vigor 1900-01-01). Grounds for return of the casa de função, without
retention or compensation for improvements. -/
def mustReturn (g : ReturnGrounds) : Bool :=
  g.retirement || g.dismissal || g.death || g.professionalChange || g.mobilityElsewhere

/-- Source: DLR 7/2012/M [corpo] art. 52 n.º 2-3 (vigor 1900-01-01). Deadline for return: 90 days from notification;
one year from the death when the worker died and the art. 51 n.º 1 household lives there without other home. -/
def returnDeadline (notification : Date) (deathWithHousehold : Option Date) : Date :=
  match deathWithHousehold with
  | some death => addYears death 1
  | none => notification.addDays 90

/-- Source: DLR 7/2012/M [corpo] art. 52 n.º 4 (vigor 1900-01-01). Once the deadline passes without return, the head
of service must order immediate eviction without court action. -/
def casaEvictionDue (g : ReturnGrounds) (notification : Date) (deathWithHousehold : Option Date) (today : Date)
    (returned : Bool) : Bool :=
  mustReturn g && !returned && decide (returnDeadline notification deathWithHousehold < today)

/-- With a death on 2024-01-10 and a notification on 2024-12-01, the one-year family period ends before the 90 days
an ordinary occupant notified the same day would have. -/
theorem late_notice_shortens_family_period :
    returnDeadline ⟨2024, 12, 1⟩ (some ⟨2024, 1, 10⟩) < returnDeadline ⟨2024, 12, 1⟩ none := by
  decide

inductive Owner where
  | ram
  | institute

/-- Source: DLR 7/2012/M [corpo] art. 53 n.º 1 (vigor 1900-01-01). Occupation without title: immediate eviction,
without court action, if not vacated within 90 days of notification. -/
def evictionAvailable (notification today : Date) (vacated : Bool) : Bool :=
  !vacated && decide (notification.addDays 90 < today)

/-- Source: DLR 7/2012/M [corpo] art. 53 n.º 2 (vigor 1900-01-01). Eviction is ordered by the member for património
(RAM property) or the member for tutela (institute property): `true` = património. -/
def evictionByPatrimonio : Owner → Bool
  | .ram => true
  | .institute => false

/-! ## Arts. 57-61 — venda -/

inductive SaleProcedure where
  | auction
  | negotiation
  | directAward

structure SaleDirect where
  value : Cents
  noOffersInNegotiation : Bool
  auctionDeserted : Bool
  urgentRuinWithRecovery : Bool
  yearsOccupied : Nat
  buyerIsOccupant : Bool
  buyerCoOwner : Bool
  yearsLitigation : Nat
  buyerMainParty : Bool
  buyerPublicSector : Bool
  buyerPublicUtilityForOwnEnds : Bool
  buyerFundOwnedBySeller : Bool
  exceptionalPublicInterest : Bool

/-- Source: DLR 7/2012/M [corpo] art. 57 n.º 4 a) (vigor 2017-08-04). Value ceiling for sale by ajuste direto. -/
def directSaleCeiling : Cents := euro 150000

/-- Source: DLR 7/2012/M [corpo] art. 57 n.º 1, 4 a)-k) (vigor 2017-08-04). Sale is by auction, negotiation, or
ajuste direto; the last only on the listed grounds. -/
def directSaleAllowed (s : SaleDirect) : Bool :=
  decide (s.value ≤ directSaleCeiling) || s.noOffersInNegotiation || s.auctionDeserted ||
  s.urgentRuinWithRecovery || (decide (10 < s.yearsOccupied) && s.buyerIsOccupant) || s.buyerCoOwner ||
  (decide (5 < s.yearsLitigation) && s.buyerMainParty) || s.buyerPublicSector || s.buyerPublicUtilityForOwnEnds ||
  s.buyerFundOwnedBySeller || s.exceptionalPublicInterest

/-- Source: DLR 7/2012/M [corpo] art. 57 n.º 1 (vigor 2017-08-04). Whether a procedure is admissible. -/
def saleProcedureAllowed (s : SaleDirect) : SaleProcedure → Bool
  | .auction | .negotiation => true
  | .directAward => directSaleAllowed s

def occupantOnly (years : Nat) (value : Cents) : SaleDirect :=
  { value, noOffersInNegotiation := false, auctionDeserted := false, urgentRuinWithRecovery := false,
    yearsOccupied := years, buyerIsOccupant := true, buyerCoOwner := false, yearsLitigation := 0,
    buyerMainParty := false, buyerPublicSector := false, buyerPublicUtilityForOwnEnds := false,
    buyerFundOwnedBySeller := false, exceptionalPublicInterest := false }

def occupantLease (years : Nat) : LeaseDirect :=
  { noOffersInNegotiation := false, auctionDeserted := false, tenantPublicSector := false,
    tenantPublicUtilityForOwnEnds := false, yearsOccupied := years, tenantIsOccupant := true,
    publicInterestReasoned := false }

/-- An occupant of 6 to 10 years of a property above 150 000 € may get a direct lease (art. 38 e)) but not a direct
sale (art. 57 n.º 4 e)). -/
theorem lease_vs_sale_occupation_gap (y : Nat) (v : Cents) (h1 : 5 < y) (h2 : y ≤ 10) (hv : euro 150000 < v) :
    leaseDirectAllowed (occupantLease y) = true ∧ directSaleAllowed (occupantOnly y v) = false := by
  unfold euro at hv
  simp [leaseDirectAllowed, occupantLease, directSaleAllowed, occupantOnly, directSaleCeiling, euro]
  unfold Cents at *
  omega

/-- Source: DLR 7/2012/M [corpo] art. 60 n.º 2-3 (vigor 1900-01-01). An auction/negotiation notice must fix the
reference price and award criteria, be on a public website, and give at least 20 days for proposals. -/
def saleNoticeOk (fixesPriceAndCriteria onWebsite : Bool) (proposalDays : Nat) : Bool :=
  fixesPriceAndCriteria && onWebsite && decide (20 ≤ proposalDays)

/-- Source: DLR 7/2012/M [corpo] art. 61 n.º 2 (vigor 2017-08-04). Instalment payment may not exceed 15 years
(180 months), on a plan authorised by the member for património. -/
def instalmentPlanOk (authorised : Bool) (months : Nat) : Bool := authorised && decide (months ≤ 15 * 12)

/-! ## Arts. 65-70 — hasta pública -/

/-- Source: DLR 7/2012/M [corpo] art. 65 n.º 1-3 (vigor 1900-01-01). A written proposal is valid if at least the base,
with a cheque of 25 % of its value, in a double sealed envelope, delivered by hand or registered mail. -/
def proposalValid (base value cheque : Cents) (doubleEnvelope handOrRegistered : Bool) : Bool :=
  decide (base ≤ value) && decide (value ≤ 4 * cheque) && doubleEnvelope && handOrRegistered

/-- Source: DLR 7/2012/M [corpo] art. 67 n.º 1 (vigor 1900-01-01). Bidding opens at the highest valid proposal, or at
the base if there is none. `validProposals` are the values of valid proposals (each ≥ base). -/
def openingBid (base : Cents) (validProposals : List Cents) : Cents := validProposals.foldl max base

theorem foldl_max_ge_init (b : Int) (l : List Int) : b ≤ l.foldl max b := by
  induction l generalizing b with
  | nil => simp
  | cons x xs ih => simp only [List.foldl]; exact Int.le_trans (Int.le_max_left b x) (ih _)

theorem opening_ge_base (b : Cents) (l : List Cents) : b ≤ openingBid b l := foldl_max_ge_init b l

theorem opening_ge_each (b : Cents) (l : List Cents) (x : Cents) (hx : x ∈ l) : x ≤ openingBid b l := by
  unfold openingBid
  induction l generalizing b with
  | nil => simp at hx
  | cons y ys ih =>
    simp only [List.foldl]
    rcases List.mem_cons.mp hx with h | h
    · subst h; exact Int.le_trans (Int.le_max_right b x) (foldl_max_ge_init _ _)
    · exact ih _ h

/-- Source: DLR 7/2012/M [corpo] art. 67 n.º 2 (vigor 1900-01-01). The minimum increment, set by the commission, is
at least 1 % of the base. -/
def minIncrementOk (base increment : Cents) : Bool := decide (base ≤ 100 * increment)

/-- Source: DLR 7/2012/M [corpo] art. 68 n.º 2-3 (vigor 1900-01-01). Amount due on the spot by the provisional
awardee, in quarter-cents: 25 % of the price, less the cheque that went with a written proposal. -/
def provisionalDueQuarter (price : Cents) (cheque : Option Cents) : Int :=
  price - 4 * (cheque.getD 0)

/-- With a cheque of exactly 25 % of the proposal and a price at least the proposal (art. 67), the top-up is never
negative. -/
theorem provisional_due_nonneg (price proposal cheque : Cents) (h : 4 * cheque = proposal) (hp : proposal ≤ price) :
    0 ≤ provisionalDueQuarter price (some cheque) := by
  unfold provisionalDueQuarter; simp only [Option.getD]; unfold Cents at *; omega

/-- Source: DLR 7/2012/M [corpo] art. 68 n.º 2, 4, 5 (vigor 1900-01-01). Time limits after the auction: person to be
designated within 5 days; auto within 5 working days (count given); definitive decision notified within 30 days of
the provisional award. -/
def awardStepsTimely (provisional : Date) (designation : Option Date) (autoWorkingDays : Nat) (definitiveNotice : Date) :
    Bool :=
  (match designation with | some d => withinDays provisional d 5 | none => true) &&
  decide (autoWorkingDays ≤ 5) && withinDays provisional definitiveNotice 30

/-- Source: DLR 7/2012/M [corpo] art. 69 n.º 1-2 (vigor 1900-01-01). Proof of regular tax and social-security status
within 10 days of the provisional award, plus any extension granted for a justified motive. -/
def regularStatusTimely (provisional proof : Date) (justified : Bool) (extensionDays : Nat) : Bool :=
  withinDays provisional proof (10 + if justified then extensionDays else 0)

/-- Source: DLR 7/2012/M [corpo] art. 70 n.º 1-2 (vigor 1900-01-01). The remaining 75 % is paid within 20 days of the
definitive notice (cash), or in at most three semestral instalments, the first within 20 days. -/
def remainderPaymentOk (definitiveNotice firstPayment : Date) (instalments : Nat) : Bool :=
  withinDays definitiveNotice firstPayment 20 && decide (1 ≤ instalments) && decide (instalments ≤ 3)

/-- Source: DLR 7/2012/M [corpo] art. 70 n.º 3 (vigor 1900-01-01). Failure to pay forfeits all rights in the property
and all amounts already paid (amount kept by the seller). -/
def forfeitedOnDefault (paidSoFar : Cents) (defaulted : Bool) : Cents := if defaulted then paidSoFar else 0

/-- Months from the first to the last instalment under art. 70 n.º 2. -/
def instalmentSpanMonths (instalments : Nat) : Nat := 6 * (instalments - 1)

theorem instalments_within_cap (n : Nat) (h : n ≤ 3) : instalmentSpanMonths n + 1 ≤ 15 * 12 := by
  unfold instalmentSpanMonths; omega

/-! ## Arts. 78-79 — negociação -/

/-- Source: DLR 7/2012/M [corpo] art. 78 n.º 1, 3 (vigor 1900-01-01). Admitted bidders are notified at least 5 days
before the session; the negotiated terms may not be globally less favourable than the initial offer. -/
def negotiationOk (notice session : Date) (globallyLessFavourable : Bool) : Bool :=
  decide (notice.addDays 5 ≤ session) && !globallyLessFavourable

/-- Source: DLR 7/2012/M [corpo] art. 79 n.º 4 (vigor 1900-01-01). All bidders are notified of the award decision
within 10 days. -/
def awardNoticeTimely (decision notice : Date) : Bool := withinDays decision notice 10

/-! ## Art. 83 — permuta -/

/-- Source: DLR 7/2012/M [corpo] art. 83 n.º 1 a)-b) (vigor 1900-01-01). Exchange requires (cumulatively) special
interest and that the acquired property be worth no more than 150 % of the property given. -/
def permutaAllowed (specialInterest : Bool) (acquired given : Cents) : Bool :=
  specialInterest && decide (2 * acquired ≤ 3 * given)

theorem permuta_boundary (g : Cents) :
    permutaAllowed true (3 * g) (2 * g) = true ∧ permutaAllowed true (3 * g + 1) (2 * g) = false := by
  simp [permutaAllowed]; unfold Cents at *; omega

/-! ## Art. 85 — avaliações -/

/-- Source: DLR 7/2012/M [corpo] art. 85 n.º 2 (vigor 1900-01-01). Sector burdens on a property being valued: the
competent entity's binding answer within 10 days of the DRPA notification counts; silence means no burden exists or
will exist. `answer` = (date, burden exists). -/
def burdenDeemed (notification : Date) (answer : Option (Date × Bool)) : Bool :=
  match answer with
  | some (d, b) => withinDays notification d 10 && b
  | none => false

/-- Source: DLR 7/2012/M [corpo] art. 85 n.º 4 (vigor 1900-01-01). A commission of three expert valuers (appointed by
the Diretor Regional do Património) values classified or off-market property, or where the IMI valuation justifiably
fails; returns the number of experts, 0 when the ordinary valuation applies. -/
def valuationCommissionSize (classifiedOrOffMarket imiFails : Bool) : Nat :=
  if classifiedOrOffMarket || imiFails then 3 else 0

end Law.Acts.DLR_7_2012_M.P013
