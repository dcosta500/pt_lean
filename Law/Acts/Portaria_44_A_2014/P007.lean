import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 44-A/2014: «Fatura da Sorte» (regulamento) and 2014 prize procurement, selected articles

## Articles formalized
* [decreto] 5: procurement through eSPap for prizes of 2014 and Q1 2015; car prizes of lot 33 (≤ 39 360,00 €)
  and lot 37 (≤ 51 660,00 €) for draws 1 Apr 2014 – 31 Mar 2015; value = PVP incl. taxes, net of Imposto do Selo.
* [anexo] 3: invoice eligibility (formal conditions, communication by the end of the 2nd month before the draw,
  late communication after the buyer's indication, one-year limit, no reuse in regular draws, indication by VAT
  payers and its date, opt-out and its reversal).
* [anexo] 4: one coupon per 10 € or fraction of the monthly sum; information deadlines (day 25 / last day of
  the previous month); scope of regular and extraordinary draws; semiannual restart of numbering.
* [anexo] 5: numbering order (ascending NIF, fractions by the first two NIF digits, rotating starting fraction,
  wrap-around).
* [anexo] 6: validity of participation (backup copy in the jury's custody before the draw), retention and
  destruction of personal data, extension for complaints/litigation.
* [anexo] 7: numbers extracted per draw, prize order in the extraordinary draw, redraw of duplicates,
  resumption after interruption (> 2 h: next day).
* [anexo] 8: jury of the concurso: simple majority, no deliberation if any member is absent.
* [anexo] 10: notification (repeat within 8 days, deemed notified on the 3rd business day), claim window
  (business days, from the business day after notification, lapse after 90 days), claim office, IGCP 10
  business days, AT 3 business days, carry-over of unclaimed prizes, incapable persons.
* [anexo] 12: complaint grounds, deadlines (150 days from the invoice / 10 days from the draw), contents.
* [anexo] 13: jury of complaints: majority, two members suffice if unanimous, incompatibility.
* [anexo] 16: transitional regime (invoices from 1 Jan 2014, first draw April 2014, April prize delivery
  extension, early retroactive opt-out until 25 Mar 2014, first extraordinary draw, first numbering restart).

## Modelling choices and readings
* Days are `Date.toDays` numbers where periods are counted; business days use `Law.Prazos.Cal.biz`
  (any holiday calendar). Months are indexed `y*12 + (m-1)`.
* 3 n.º 6: for a VAT-payer buyer the indication date *is* the communication date (literal), so the one-year
  limit (n.º 4) and the monthly cut-off (n.º 1) are tested on it.
* 3 n.º 7-9 and 16 n.º 4: one opt-out and at most one later reversal are modelled; the opt-out excludes invoices
  issued from its date (from 1 Jan 2014 if exercised by 25 Mar 2014); the reversal re-admits invoices issued from
  the first day of the second month after it.
* 3 n.º 4 "no prazo de um ano após a sua emissão": same calendar day of the next year, inclusive.
* 6 n.º 5: retention until 6 months after the term of DL 26-A/2014 art. 8 n.º 7 (that term is a parameter, it was
  not read); destruction "no prazo de seis meses" after the retention period, read as after the effective
  retention end (extended by n.º 6 when a complaint/process ends later).
* 7 n.º 5 (and 9 n.º 6, read from the DB): a coupon already awarded in a regular draw of the month may still win the
  extraordinary draw (`regular_winner_not_redrawn_in_extraordinary`); only duplicates within the same scope are redrawn.
* 13 n.º 3: the number of members is not in these articles (parameter); with all members present a majority
  decides, with fewer (but at least two) present only a unanimous vote decides. Whether 3 of 5 may deliberate is
  not said; read as "unanimity of those present".
* 10 n.º 7: "sorteio extraordinário imediatamente seguinte ao fim do prazo" is modelled at month level, with a
  `Bool` saying whether the extraordinary draw of the lapse month (June/December) takes place after the lapse.

## Findings
* `late_communication_no_complaint`, `late_communication_witness` (depends on the reading): 3
  n.º 2-4 make an invoice eligible if it is communicated «no prazo de um ano após a sua emissão»,
  but the complaint for a missing coupon must be filed within «150 dias a contar da data de emissão
  da fatura associada à reclamação» (12 n.º 2 a)) and presupposes a valid communication (12 n.º 1
  a)). If the 150 days bind every complaint, whatever the date of the communication, then for every
  invoice communicated more than 150 days after issue — which is still eligible — the remedy has
  lapsed before the communication, let alone before the coupon information is published (4 n.º 6).
  If they presuppose an invoice communicated in time and do not bind the complaint about a late one,
  that complaint is not barred and the defect disappears. `complaintTimely` encodes the first
  reading, which is the literal one; no definition encodes the second.

## Notes (not findings)
* [decreto] 5 n.º 2-3 refer to "n.os 1 e 3" and "n.os 2 e 3" of art. 9 of the regulamento; in the current art. 9
  (vigor 2016-04-05, read from the DB) n.º 3 says the prizes are "Certificados do Tesouro Poupança Mais". The car
  rule is limited by its own text to draws of 1 Apr 2014 – 31 Mar 2015, so the stale reference changes nothing now.
* 10 n.º 1 sets no deadline for the AT's notification, while the right lapses 90 days after the draw (n.º 6): a
  notification sent late leaves no claim window. A drafting gap, not proven as a finding.
* 16 n.º 2 (first April 2014 draw: January invoices only) is narrower than the general rule plus 16 n.º 1, which
  would also admit February invoices communicated in February (`first_draw_special_narrower`); lex specialis.
* 16 n.º 5 agrees with 4 n.º 9 a) once one notes there were no regular draws before April 2014
  (`first_extraordinary_consistent`). 16 n.º 3 refers to 10 n.º 8, which in the current text (2016) is the IGCP
  deadline.
* 8 n.º 4-5, 13 n.º 4-7 (remuneration by despacho, budget, weekly meetings, minutes) are organisational.

## Left out
eSPap framework-agreement procedure (DL 37/2007), the content of the record (6 n.º 1-3) beyond validity, the
publicity of draws, the Imposto do Selo rate (stamp duty is an input).
-/

namespace Law.Acts.Portaria_44_A_2014.P007
open Law Law.Prazos

/-! ## Calendar helpers -/

/-- Month index `y*12 + (m-1)`. -/
def monthIdx (d : Date) : Nat := d.y * 12 + (d.m - 1)
/-- First day of month index `i`. -/
def monthFirst (i : Nat) : Date := ⟨i / 12, i % 12 + 1, 1⟩
/-- Last day of month index `i`. -/
def monthLast (i : Nat) : Date := ⟨i / 12, i % 12 + 1, Date.daysInMonth (i / 12) (i % 12 + 1)⟩
/-- Same calendar day one year later. -/
def oneYearAfter (d : Date) : Date := ⟨d.y + 1, d.m, d.d⟩

/-! ## [decreto] art. 5: 2014 car prizes -/

inductive CarLot | lot33 | lot37
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). Unit ceiling per framework lot
(AQ-VAM 2012): lot 33 ≤ 39 360,00 €, lot 37 ≤ 51 660,00 €. -/
def lotCeiling : CarLot → Cents
  | .lot33 => 3936000
  | .lot37 => 5166000

/-- Source: Portaria 44-A/2014 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). Draws covered: 1 Apr 2014 – 31 Mar 2015. -/
def carPrizeWindow (draw : Date) : Bool :=
  decide ((⟨2014, 4, 1⟩ : Date) ≤ draw) && decide (draw ≤ (⟨2015, 3, 31⟩ : Date))

/-- Source: Portaria 44-A/2014 [decreto] art. 5 n.º 2-5 (vigor 1900-01-01). A car is a valid prize when the draw is in
the window, the car belongs to the lot, and its PVP in Portugal incl. taxes (as referenced by sellers, n.º 4), which
is the prize value net of Imposto do Selo (n.º 5), does not exceed the lot ceiling. -/
def carQualifies (lot : CarLot) (draw : Date) (inLot : Bool) (pvpInclTaxes : Cents) : Bool :=
  carPrizeWindow draw && inLot && decide (pvpInclTaxes ≤ lotCeiling lot)

/-- Source: Portaria 44-A/2014 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The ceiling is the net prize; the gross
prize adds the stamp duty levied on it (amount computed under the Código do Imposto do Selo, an input). -/
def grossPrizeValue (netPrize stampDuty : Cents) : Cents := netPrize + stampDuty

/-- Source: Portaria 44-A/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The AT may entrust eSPap with the
procurement for prizes awarded in 2014 and in the first quarter of 2015 (via eSPap framework agreements). -/
def esPapDelegationCovers (prizeDate : Date) (viaFrameworkAgreement : Bool) : Bool :=
  viaFrameworkAgreement && decide ((⟨2014, 1, 1⟩ : Date) ≤ prizeDate) && decide (prizeDate ≤ (⟨2015, 3, 31⟩ : Date))

/-- Nothing qualifies after 31 March 2015, however cheap the car. -/
theorem no_car_after_window (lot : CarLot) (inLot : Bool) (p : Cents) :
    carQualifies lot ⟨2015, 4, 1⟩ inLot p = false := by
  have h : carPrizeWindow ⟨2015, 4, 1⟩ = false := by decide
  simp [carQualifies, h]

/-! ## [anexo] art. 3: invoice eligibility -/

structure Invoice where
  issue : Date
  inPortugal : Bool
  buyerIsIndividual : Bool
  allLegalElements : Bool
  hasBuyerNIF : Bool
  issuanceRequirementsMet : Bool
  /-- date of valid communication by the issuer (spontaneous, or after AT notice, n.º 2-3) -/
  issuerComm : Option Date
  buyerVatPayer : Bool
  /-- n.º 5 indication that the purchase is outside the business activity -/
  indication : Option Date
  usedInEarlierRegularDraw : Bool

/-- Opt-out (n.º 7) and its later reversal (n.º 9), dates of communication to the AT. -/
structure OptStatus where
  optOut : Option Date
  reversal : Option Date

/-- Source: Portaria 44-A/2014 [anexo] art. 3 n.º 5-6 (vigor 1900-01-01). Communication date used for the draw:
the issuer's communication; for a VAT-payer buyer, the day of the indication (none: not eligible). -/
def effectiveCommDate (inv : Invoice) : Option Date :=
  match inv.issuerComm with
  | none => none
  | some c => if inv.buyerVatPayer then inv.indication else some c

/-- Source: Portaria 44-A/2014 [anexo] art. 16 n.º 4 (vigor 1900-01-01). An opt-out communicated by 25 Mar 2014 covers
invoices issued from 1 Jan 2014; otherwise it takes effect from its own date (art. 3 n.º 8). -/
def optOutEffectiveFrom (o : Date) : Date :=
  if o ≤ (⟨2014, 3, 25⟩ : Date) then ⟨2014, 1, 1⟩ else o

/-- Source: Portaria 44-A/2014 [anexo] art. 3 n.º 7-9 (vigor 1900-01-01). The invoice is excluded by the buyer's
opt-out: issued on/after the opt-out's effect (n.º 8) and not re-admitted by a later reversal, which applies to
invoices issued from the first day of the second month after it (n.º 9). -/
def optedOut (s : OptStatus) (issue : Date) : Bool :=
  match s.optOut with
  | none => false
  | some o =>
    decide (optOutEffectiveFrom o ≤ issue) &&
    !(match s.reversal with
      | some r => decide (o ≤ r) && decide (monthFirst (monthIdx r + 2) ≤ issue)
      | none => false)

/-- Source: Portaria 44-A/2014 [anexo] art. 3 n.º 1-6 (vigor 1900-01-01). Eligibility for a regular draw held on
`draw`: purchase in Portugal by an individual, all legal elements, buyer NIF, issuance requirements; communicated
(possibly late, after the buyer's indication, n.º 2-3) within one year of issue (n.º 4) and by the end of the second
month before the draw month (n.º 1); not used in an earlier regular draw (n.º 4); not opted out. Also
art. 16 n.º 1: issued from 1 Jan 2014. -/
def regularEligible (inv : Invoice) (s : OptStatus) (draw : Date) : Bool :=
  inv.inPortugal && inv.buyerIsIndividual && inv.allLegalElements && inv.hasBuyerNIF &&
  inv.issuanceRequirementsMet && decide ((⟨2014, 1, 1⟩ : Date) ≤ inv.issue) &&
  !optedOut s inv.issue && !inv.usedInEarlierRegularDraw &&
  match effectiveCommDate inv with
  | none => false
  | some c => decide (c ≤ oneYearAfter inv.issue) && decide (monthIdx c + 2 ≤ monthIdx draw)

/-- Opt-out takes effect the same day; a reversal on 10 May 2015 only re-admits invoices from 1 July 2015, so
invoices issued from 10 May to 30 June remain excluded. -/
theorem optout_reversal_asymmetry :
    let s : OptStatus := ⟨some ⟨2015, 3, 10⟩, some ⟨2015, 5, 10⟩⟩
    optedOut s ⟨2015, 3, 10⟩ = true ∧ optedOut s ⟨2015, 5, 10⟩ = true ∧
    optedOut s ⟨2015, 6, 30⟩ = true ∧ optedOut s ⟨2015, 7, 1⟩ = false := by decide

/-! ## [anexo] art. 4: coupons -/

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 2 e 4 (vigor 1900-01-01). Monthly coupons per buyer: one per 10,00 €
or fraction of the sum of eligible invoices incl. taxes (in cents). -/
def coupons (totalCents : Nat) : Nat := (totalCents + 999) / 1000

theorem coupons_tight (t : Nat) : t ≤ 1000 * coupons t ∧ 1000 * coupons t < t + 1000 := by
  unfold coupons; omega

/-- Summing before rounding (n.º 4) never gives more coupons than rounding each invoice separately, and gives at
most one less per extra invoice. -/
theorem coupons_subadditive (a b : Nat) :
    coupons (a + b) ≤ coupons a + coupons b ∧ coupons a + coupons b ≤ coupons (a + b) + 1 := by
  unfold coupons; omega

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Invoice information for the draws of a month is
available by day 25 of the previous month. -/
def invoiceInfoDeadline (drawMonth : Nat) : Date :=
  let p := drawMonth - 1
  ⟨p / 12, p % 12 + 1, 25⟩

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 6-7 (vigor 1900-01-01). Coupon information (regular and extraordinary
draws) is available by the last day of the previous month. -/
def couponInfoDeadline (drawMonth : Nat) : Date := monthLast (drawMonth - 1)

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 8 (vigor 1900-01-01). Regular draws of a month cover invoices
communicated until the end of the second month before (and not used in earlier regular draws). -/
def regularCutoff (drawMonth : Nat) : Date := monthLast (drawMonth - 2)

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 9 (vigor 1900-01-01). The June extraordinary draw covers the coupons
of the regular draws of January–June, the December one those of July–December (month indices). -/
def extraordinaryCovers (extraMonth regularMonth : Nat) : Bool :=
  (extraMonth % 12 == 5 && regularMonth / 12 == extraMonth / 12 && regularMonth % 12 < 6) ||
  (extraMonth % 12 == 11 && regularMonth / 12 == extraMonth / 12 && 6 ≤ regularMonth % 12)

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 3 (vigor 1900-01-01) and art. 16 n.º 6. Numbering restarts every
semester; the first restart (June 2014) concerns the coupons of the July regular draws, so semesters are indexed by
draw month: January–June, July–December. -/
def numberingSemester (drawMonth : Nat) : Nat := drawMonth / 6

/-- Every regular draw covered by an extraordinary draw lies in the extraordinary draw's own numbering semester:
coupon numbers never collide within an extraordinary universe. -/
theorem extraordinary_single_semester (e i : Nat) (h : extraordinaryCovers e i = true) :
    numberingSemester i = numberingSemester e := by
  simp [extraordinaryCovers] at h
  unfold numberingSemester; omega

/-! ## [anexo] art. 5: numbering order -/

/-- Source: Portaria 44-A/2014 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Fraction of a (9-digit) NIF: its first two digits. -/
def nifPrefix (nif : Nat) : Nat := nif / 10000000

/-- Source: Portaria 44-A/2014 [anexo] art. 5 n.º 2-5 (vigor 1900-01-01). Fraction at which numbering starts in the
`k`-th regular draw (0-based), given the list of fractions in ascending order: the next fraction each draw, restarting
after the last. -/
def startFraction (fractions : List Nat) (k : Nat) : Option Nat := fractions[k % fractions.length]?

/-- Source: Portaria 44-A/2014 [anexo] art. 5 n.º 1, 4-6 (vigor 1900-01-01). Order of contributors (list of
`(nif, coupons)` in ascending NIF order) for the `k`-th draw: from the first contributor of the starting fraction,
continuing after the highest NIF with the lowest. -/
def numberingOrder (fractions : List Nat) (sorted : List (Nat × Nat)) (k : Nat) : List (Nat × Nat) :=
  match startFraction fractions k with
  | none => sorted
  | some f =>
    let i := sorted.findIdx (fun p => nifPrefix p.1 == f)
    sorted.drop i ++ sorted.take i

/-- Source: Portaria 44-A/2014 [anexo] art. 4 n.º 1 and art. 5 n.º 1 (vigor 1900-01-01). Sequential coupon numbers from
1: each contributor gets the range `[first, last]` of its coupons. -/
def assignNumbers : List (Nat × Nat) → Nat → List (Nat × Nat × Nat)
  | [], _ => []
  | (nif, c) :: rest, start => (nif, start, start + c - 1) :: assignNumbers rest (start + c)

theorem startFraction_periodic (fr : List Nat) (k : Nat) :
    startFraction fr (k + fr.length) = startFraction fr k := by
  simp [startFraction, Nat.add_mod_right]

theorem numberingOrder_length (fr : List Nat) (l : List (Nat × Nat)) (k : Nat) :
    (numberingOrder fr l k).length = l.length := by
  unfold numberingOrder; split
  · rfl
  · simp; omega

/-! ## [anexo] art. 6: validation and data retention -/

/-- Source: Portaria 44-A/2014 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Participation is valid when the other legal
conditions hold and the backup copy is held and archived by the jury before the draw starts (timestamps). -/
def participationValid (otherConditions heldByJury archivedSecurely : Bool) (backupAt drawStart : Nat) : Bool :=
  otherConditions && heldByJury && archivedSecurely && decide (backupAt < drawStart)

/-- Source: Portaria 44-A/2014 [anexo] art. 6 n.º 5-6 (vigor 1900-01-01). Personal data are kept until 6 months after
the term of DL 26-A/2014 art. 8 n.º 7 (`term`, a parameter), or until the end / res judicata of a complaint or
judicial process that ends later. -/
def retentionEnd (term : Date) (processEnd : Option Date) : Date :=
  let base := addMonths term 6
  match processEnd with
  | some p => if base.key < p.key then p else base
  | none => base

/-- Source: Portaria 44-A/2014 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Data must be destroyed within six months after
the retention period. -/
def destructionDeadline (term : Date) (processEnd : Option Date) : Date :=
  addMonths (retentionEnd term processEnd) 6

theorem retention_at_least_base (term : Date) (pe : Option Date) :
    (addMonths term 6).key ≤ (retentionEnd term pe).key := by
  unfold retentionEnd
  cases pe with
  | none => simp
  | some p => simp only; split <;> omega

/-! ## [anexo] art. 7: draw procedure -/

inductive DrawKind | regular | extraordinary
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [anexo] art. 7 n.º 3-4 (vigor 1900-01-01). Numbers extracted (excluding redraws): one in a
regular draw; three in an extraordinary draw plus one per prize carried over under art. 10 n.º 7. -/
def numbersExtracted : DrawKind → Nat → Nat
  | .regular, _ => 1
  | .extraordinary, carried => 3 + carried

inductive PrizeClass | first | second (rankByValue : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [anexo] art. 7 n.º 4 a)-b) (vigor 1900-01-01). Prize of the `i`-th number extracted
(0-based): the first three take the normal (first) prizes, the following ones the carried-over prizes as second prize,
in order of value. -/
def prizeFor : DrawKind → Nat → PrizeClass
  | .regular, _ => .first
  | .extraordinary, i => if i < 3 then .first else .second (i - 3)

/-- Source: Portaria 44-A/2014 [anexo] art. 7 n.º 5 (vigor 1900-01-01). A number is annulled and redrawn if its coupon
already won in the same month (regular) or in the same extraordinary draw. -/
def mustRedraw : DrawKind → (wonRegularThisMonth wonThisExtraordinary : Bool) → Bool
  | .regular, w, _ => w
  | .extraordinary, _, w => w

inductive Resumption | asSoonAsPossible | nextDay
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [anexo] art. 7 n.º 6 (vigor 1900-01-01). After a breakdown / force majeure the draw resumes
as soon as possible, or the next day if the interruption exceeds two hours; numbers already drawn stay valid. -/
def resumption (interruptionMinutes : Nat) : Resumption :=
  if interruptionMinutes > 120 then .nextDay else .asSoonAsPossible

theorem regular_winner_not_redrawn_in_extraordinary :
    mustRedraw .extraordinary true false = false := rfl

/-! ## [anexo] art. 8 and 13: juries -/

/-- Source: Portaria 44-A/2014 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Jury of the concurso: simple majority, and no
deliberation if any member is absent. -/
def concursoJuryDecides (members present yes : Nat) : Bool :=
  present == members && decide (present < 2 * yes)

/-- Source: Portaria 44-A/2014 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Jury of complaints: majority; may deliberate
with two members present if unanimous (reading: with fewer than all members, at least two, unanimity of those present). -/
def complaintsJuryDecides (members present yes : Nat) : Bool :=
  (present == members && decide (present < 2 * yes)) ||
  (decide (2 ≤ present) && decide (present < members) && yes == present)

/-- Source: Portaria 44-A/2014 [anexo] art. 13 n.º 2 (vigor 1900-01-01). No member may have intervened in the draw. -/
def complaintsJuryMemberEligible (priorInterventionInDraw : Bool) : Bool := !priorInterventionInDraw

theorem concurso_absence_blocks (m yes : Nat) (h : 0 < m) :
    concursoJuryDecides m (m - 1) yes = false := by
  simp [concursoJuryDecides]; omega

theorem complaints_two_present (m : Nat) (h : 2 < m) :
    complaintsJuryDecides m 2 2 = true ∧ complaintsJuryDecides m 2 1 = false := by
  simp [complaintsJuryDecides]; omega

/-! ## [anexo] art. 10: delivery of prizes (days = `Date.toDays`) -/

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 2 (vigor 2016-04-05). Repeated notification due within 8 days of the
return of the unsigned receipt; the addressee is deemed notified on the 3rd business day after the postal registration. -/
def repeatNotificationDeadline (returnDay : Nat) : Nat := returnDay + 8
def deemedNotified (C : Cal) (registrationDay : Nat) : Nat := addC C.biz registrationDay 3

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 6 (vigor 2016-04-05). The right lapses 90 days after the draw. -/
def prizeLapsed (drawDay today : Nat) : Bool := decide (drawDay + 90 < today)

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 4 e 6 (vigor 2016-04-05). A claim day is valid if it is a business
day, from the business day after the notification, and before the right lapses (office hours 9h-15h not modelled). -/
def claimDayValid (C : Cal) (notifiedDay drawDay claimDay : Nat) : Bool :=
  C.biz claimDay && decide (next C.biz notifiedDay ≤ claimDay) && !prizeLapsed drawDay claimDay

inductive ClaimOffice | ownDomicile | representativeDomicile | lisbon
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 4-5 (vigor 2016-04-05). Where to claim: own direção de finanças;
if resident abroad, the representative's, or Lisbon when there is none. -/
def claimOffice (residentAbroad hasRepresentative : Bool) : ClaimOffice :=
  if !residentAbroad then .ownDomicile else if hasRepresentative then .representativeDomicile else .lisbon

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 8 e 10 b) (vigor 2016-04-05). Deadlines from the claim: AT to IGCP
within 3 business days; IGCP issues the savings title by the 10th business day after the claim. -/
def atToIgcpDeadline (C : Cal) (claimDay : Nat) : Nat := addC C.biz claimDay 3
def igcpIssueDeadline (C : Cal) (claimDay : Nat) : Nat := addC C.biz claimDay 10

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 10 a) e 11 (vigor 2016-04-05). Who may claim: the winner or a
representative, identified; for an incapable winner only the legal representative. -/
def mayClaim (identified isWinner isRepresentative isLegalRepresentative winnerIncapable : Bool) : Bool :=
  identified && (if winnerIncapable then isLegalRepresentative else isWinner || isRepresentative)

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 10 d) (vigor 2016-04-05). Address for the proof of issue: the one
indicated, or the fiscal domicile. -/
def proofAddress (indicated : Option String) (fiscalDomicile : String) : String := indicated.getD fiscalDomicile

/-- Source: Portaria 44-A/2014 [anexo] art. 10 n.º 7 (vigor 2016-04-05). Month index of the extraordinary draw that
receives an unclaimed prize as second prize: the first June/December from the lapse month, skipping the lapse month's
own draw if it took place before the lapse. -/
def carryOverMonth (lapseMonth : Nat) (sameMonthDrawAfterLapse : Bool) : Nat :=
  let r := lapseMonth % 12
  if (r == 5 || r == 11) && sameMonthDrawAfterLapse then lapseMonth
  else if r < 5 then lapseMonth + (5 - r)
  else if r < 11 then lapseMonth + (11 - r)
  else lapseMonth + 6

theorem igcp_after_at (C : Cal) (d : Nat) : atToIgcpDeadline C d < igcpIssueDeadline C d :=
  addC_strict C.biz d (by decide)

/-! ## [anexo] art. 12: complaints -/

inductive Ground | noCoupon | noPrize
  deriving DecidableEq, Repr

/-- Source: Portaria 44-A/2014 [anexo] art. 12 n.º 1-2 (vigor 1900-01-01). Admissibility: direct, personal and
legitimate interest; ground a) needs a validly communicated invoice with all legal requirements, ground b) a winning
coupon; filed in writing on the Portal within 150 days of the invoice's issue (a) or 10 days of the draw (b). -/
def complaintTimely : Ground → (issueDay drawDay filedDay : Nat) → Bool
  | .noCoupon, i, _, f => decide (f ≤ i + 150)
  | .noPrize, _, d, f => decide (f ≤ d + 10)

structure ComplaintContents where
  nameAddressNif : Bool
  drawMonth : Bool
  coupon : Bool
  invoiceData : Bool
  grounds : Bool

/-- Source: Portaria 44-A/2014 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Required contents per ground. -/
def contentsComplete (g : Ground) (c : ComplaintContents) : Bool :=
  c.nameAddressNif && c.grounds &&
  match g with
  | .noCoupon => c.drawMonth && c.invoiceData
  | .noPrize => c.coupon

/-- Source: Portaria 44-A/2014 [anexo] art. 12 n.º 1-3 (vigor 1900-01-01). Admissible complaint. -/
def complaintAdmissible (g : Ground) (interest premiseHolds viaPortal : Bool) (c : ComplaintContents)
    (issueDay drawDay filedDay : Nat) : Bool :=
  interest && premiseHolds && viaPortal && contentsComplete g c && complaintTimely g issueDay drawDay filedDay

/-- FINDING (depends on the reading): if the 150 days of art. 12 n.º 2 a) bind every complaint, an
invoice communicated more than 150 days after issue can never ground a timely complaint for a
missing coupon (the complaint presupposes the communication). If they presuppose an invoice
communicated in time, there is no such defect. -/
theorem late_communication_no_complaint (issue comm filed draw : Nat) (hlate : issue + 150 < comm)
    (hafter : comm ≤ filed) : complaintTimely .noCoupon issue draw filed = false := by
  simp [complaintTimely]; omega

/-- ... while such an invoice is still eligible (art. 3 n.º 4): issued 2 Jan 2015, communicated 30 Jun 2015. -/
theorem late_communication_witness :
    let issue : Date := ⟨2015, 1, 2⟩
    let comm : Date := ⟨2015, 6, 30⟩
    comm ≤ oneYearAfter issue ∧ issue.toDays + 150 < comm.toDays := by decide

/-! ## [anexo] art. 16: transitional regime -/

/-- Source: Portaria 44-A/2014 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The first draw (April 2014) covers invoices
issued in January 2014 validly communicated by the end of February. -/
def firstDrawEligible (issue comm : Date) : Bool :=
  issue.y == 2014 && issue.m == 1 && decide (comm ≤ (⟨2014, 2, 28⟩ : Date))

/-- Source: Portaria 44-A/2014 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Prizes of the April 2014 draws may be
delivered until the 20th business day after the art. 10 n.º 8 deadline. -/
def april2014DeliveryDeadline (C : Cal) (claimDay : Nat) : Nat := addC C.biz (igcpIssueDeadline C claimDay) 20

/-- Source: Portaria 44-A/2014 [anexo] art. 16 n.º 2 e 5 (vigor 1900-01-01). Regular draws exist only from April 2014;
the first extraordinary draw (June 2014) covers the regular draws of April–June 2014. -/
def regularDrawsHeld (month : Nat) : Bool := decide (2014 * 12 + 3 ≤ month)
def firstExtraordinaryCovers (month : Nat) : Bool := decide (2014 * 12 + 3 ≤ month ∧ month ≤ 2014 * 12 + 5)

/-- 16 n.º 2 is narrower than the general cut-off plus 16 n.º 1: a February invoice communicated in February meets
the general rule for April 2014 but not the special one. -/
theorem first_draw_special_narrower :
    let issue : Date := ⟨2014, 2, 1⟩
    let comm : Date := ⟨2014, 2, 2⟩
    (decide ((⟨2014, 1, 1⟩ : Date) ≤ issue) && decide (monthIdx comm + 2 ≤ monthIdx ⟨2014, 4, 10⟩)) = true ∧
    firstDrawEligible issue comm = false := by decide

theorem first_extraordinary_consistent :
    ∀ m : Fin 24, firstExtraordinaryCovers (2013 * 12 + m) =
      (extraordinaryCovers (2014 * 12 + 5) (2013 * 12 + m) && regularDrawsHeld (2013 * 12 + m)) := by decide

end Law.Acts.Portaria_44_A_2014.P007
