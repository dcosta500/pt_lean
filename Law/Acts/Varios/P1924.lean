import Law.Common

/-!
# Varios batch 1924 — Lei 25-A/2025, Lei 65/2026, Portarias 552/2001, 39/2004, 1450/2008, 1449/2008, 441/2009

## Articles formalized (all 24 in the batch)
* Lei 25-A/2025 [decreto] arts. 9, 12: installation committee of a parish to be restored (31 May / 1 July 2025,
  odd composition with 4–5 citizens); restoration without extinction (several junta presidents, chaired by the one
  of the parish with most voters).
* Lei 65/2026 [corpo] arts. 8, 9, 12: entry into force (day after publication 2026-11-05; arts. 5–6 sixty days after
  publication), VAT application from the following quarter, the 90-day guarantee deadline for certified traders,
  January 2027 declaration / monthly returns, 60-day DGEG regulation deadline.
* Portaria 552/2001 [corpo] arts. 6, 7, 10: prize share 50–70 % of issued capital, payment channel by prize value
  (physical and online tickets), payment deadline announced ≥ 30 days ahead, claims until then, lapse after.
* Portaria 39/2004 [anexo] arts. 5, 15, 17, 19, 20: 65 % prize pool, 26/22/22/30 % split, prize categories by
  errors, roll-over rules (n.os 6–11), equal shares rounded down, merge rule (n.º 13); cancelled games count as
  correct, ≥ 6 cancelled ⇒ annulment, 90-day refund; control by sampling below 5 000 €; payment channels, start and
  90-day lapse; claim deadlines 12 / 60 days.
* Portaria 1450/2008 [decreto] art. 3: classification of territorial posts by headcount (A > 50, B 30–50, C < 30).
* Portaria 1449/2008 [anexo] arts. 5, 13, 17, 21: triennial elections, tie-break by rank then seniority, election
  date ≥ 60 days before the end of the mandates, 48-hour communication, 3-year mandate from the day after
  publication, first process within 90 days.
* Portaria 441/2009 [decreto] arts. 6, 7, 10, 11, 12, 13: application window (20 working days) and documents,
  30-working-day remission, 5-year (or longer) obligations, contract (10 working days, 5 % guarantee, lapse),
  payment requests (30 April 2012, ≤ 2 partial up to 75 %, March / September windows), controls (100 % / ≥ 10 %).

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentages kept exact (10⁻⁵ cent) except where the text rounds
  (Portaria 39/2004 art. 5 n.º 12: shares rounded down to the cent).
* "Dias úteis" are taken as already-counted working days (inputs). Calendar periods use `Date.addDays`; "48 horas"
  is kept in hours. Year anniversaries are `⟨y+k, m, d⟩` (29 February not treated).
* Lei 65/2026 art. 12 n.º 2 "no prazo de 60 dias após a publicação": in force on publication + 60 days.
  Art. 9 "após a sua entrada em vigor" read as the law's entry into force (the alternative is noted below).
* Portaria 39/2004 art. 5 roll-over: amounts that go to "the next" Super 14 are returned as `carry`, with the
  destination contest (next normal / second subsequent / next after the annulled one) as a separate value.
  n.º 7 with both 2nd and 3rd missing would be circular; n.º 8 governs that case.
* Portaria 441/2009 art. 12 n.º 4: a request is paid in the earliest window whose cut-off it meets.
* Judgment / external facts (imputability, presence of a document, ranks, publication dates not in the text)
  are inputs.

## Notes (not findings)
* Lei 65/2026: art. 6 (adding art. 12.º-F of DL 31/2006) enters into force on 2027-01-04; certified traders must give
  the guarantee by 2027-02-04 (`guarantee_deadline_value`), 31 days later. On the reading that art. 9 "sua entrada em
  vigor" means art. 12.º-F's, the regulation deadline (2027-03-05) falls after that guarantee deadline
  (`regulation_after_guarantee_alt_reading`); on the law reading it is 2027-01-05, before it. Noted only.
* Lei 65/2026 art. 8 n.º 2 (monthly returns from 2027-01-01) matches art. 12 n.º 1 (first quarter after entry
  into force begins 2027-01-01) (`monthly_from_first_applicable_quarter`).
* Portaria 39/2004 art. 20 n.º 5: own prize "igual ou superior a 5000" but accumulation only with prizes "superior a
  5000"; a smaller prize accumulated with one of exactly 5 000 € keeps 60 days (`claim_gap_at_exactly_5000`). Edge
  drafting difference, noted.
* Portaria 39/2004 art. 5: the four shares sum to 100 % (`split_sums_to_100`); roll-over conserves the pool
  (`rollover_conserves`); after the n.º 13 merge the two categories' shares are equal.
* Portaria 552/2001 art. 7 and Portaria 39/2004 art. 19 tiers partition all prize values (`tier_partition`).
* Portaria 1450/2008 art. 3: the three post types partition every headcount (`post_type_partition`).
* Lei 25-A/2025 arts. 9 and 12: exactly one of 4 / 5 citizens gives an odd committee (`committee12_unique`).
* Portaria 441/2009 art. 12 n.º 2 (30 April 2012) is a spent deadline; encoded with its date.

## Findings
None.

## Left out
Competences (Lei 25-A/2025 art. 9 n.º 4, art. 12 n.º 3), ticket printing (Portaria 552/2001 art. 6 n.os 2–5),
identification procedures for AML, the content of cross-referenced provisions (Reg. (CE) 968/2006 art. 14, CIVA,
DL 31/2006 art. 12.º-F beyond its entry into force).
-/

namespace Law.Acts.Varios.P1924
open Law

/-! ## Lei 25-A/2025 — installation committees -/

/-- Source: Lei 25-A/2025 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Committee of a parish to be restored: the
    president of the junta to be extinguished, one member per represented list, 4 or 5 citizens; odd total. -/
def committee9Valid (lists citizens : Nat) : Bool :=
  4 ≤ citizens && citizens ≤ 5 && (1 + lists + citizens) % 2 == 1

/-- Source: Lei 25-A/2025 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Constituted by 2025-05-31, takes office by
    2025-07-01 (n.º 1: one committee per parish to be restored). -/
def committee9Timely (constituted possession : Date) : Bool :=
  constituted ≤ ⟨2025, 5, 31⟩ && possession ≤ ⟨2025, 7, 1⟩ && constituted ≤ possession

/-- Source: Lei 25-A/2025 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Restoration without extinction: the presidents
    of the `presidents` source juntas, one member per list represented in the assemblies, 4 or 5 citizens; odd total. -/
def committee12Valid (presidents lists citizens : Nat) : Bool :=
  1 ≤ presidents && 4 ≤ citizens && citizens ≤ 5 && (presidents + lists + citizens) % 2 == 1

/-- Source: Lei 25-A/2025 [decreto] art. 12 n.º 2 a) (vigor 1900-01-01). The chair is the president of the parish
    with the largest electorate: index of the maximum in the list of electorates (first on ties, not settled). -/
def chairIndex : List Nat → Nat
  | [] => 0
  | x :: xs =>
    let i := chairIndex xs
    if (xs.getD i 0) > x then i + 1 else 0

theorem committee12_unique (p l : Nat) (hp : 1 ≤ p) :
    (committee12Valid p l 4 = true ∧ committee12Valid p l 5 = false) ∨
    (committee12Valid p l 4 = false ∧ committee12Valid p l 5 = true) := by
  have hp' : (1 ≤ p) = True := by simp [hp]
  rcases Nat.mod_two_eq_zero_or_one (p + l) with h | h
  · have h4 : (p + l + 4) % 2 = 0 := by omega
    have h5 : (p + l + 5) % 2 = 1 := by omega
    right; simp [committee12Valid, h4, h5, hp']
  · have h4 : (p + l + 4) % 2 = 1 := by omega
    have h5 : (p + l + 5) % 2 = 0 := by omega
    left; simp [committee12Valid, h4, h5, hp']

theorem committee9_is_committee12_single (l c : Nat) : committee9Valid l c = committee12Valid 1 l c := by
  simp [committee9Valid, committee12Valid]

example : chairIndex [120, 900, 300] = 1 := by decide

/-! ## Lei 65/2026 — entry into force and transitional rules -/

/-- Source: Lei 65/2026 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Publication date (DR n.º 215/2026). -/
def publication65 : Date := ⟨2026, 11, 5⟩

/-- Source: Lei 65/2026 [corpo] art. 12 n.º 1 (vigor 1900-01-01). In force the day after publication. -/
def inForce65 : Date := publication65.addDays 1

/-- Source: Lei 65/2026 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Arts. 5 and 6 enter into force 60 days after
    publication. -/
def inForceArts5and6 : Date := publication65.addDays 60

/-- First day of the quarter after `t`. -/
def nextQuarterStart (t : Date) : Date :=
  let q := (t.m - 1) / 3
  if q ≥ 3 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, 3 * (q + 1) + 1, 1⟩

/-- Source: Lei 65/2026 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The law applies to fuel supplies and construction
    services whose VAT becomes chargeable from the quarter after entry into force. -/
def appliesToSupply (chargeable : Date) : Bool := nextQuarterStart inForce65 ≤ chargeable

/-- Source: Lei 65/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Traders certified when art. 6 enters into force give
    the art. 12.º-F guarantee within 90 days of the law's entry into force. -/
def guaranteeDeadline : Date := inForce65.addDays 90

/-- Source: Lei 65/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Compliance of a trader: `none` if not certified at
    art. 6's entry into force (outside n.º 1), else whether the guarantee was given by the deadline. -/
def transitionalGuaranteeOk (certifiedAtArt6 : Bool) (given : Option Date) : Option Bool :=
  if certifiedAtArt6 then some (match given with | some d => d ≤ guaranteeDeadline | none => false) else none

/-- Source: Lei 65/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Taxpayers under CIVA art. 75.º-A n.º 1 on the
    quarterly regime at entry into force: art. 32.º declaration during January 2027; monthly returns from 2027-01-01.
    Returns whether the declaration date complies. -/
def declarationTimely (covered quarterlyAtEntry : Bool) (filed : Date) : Bool :=
  !(covered && quarterlyAtEntry) || (filed.y == 2027 && filed.m == 1)

/-- Source: Lei 65/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Start of the monthly return obligation. -/
def monthlyReturnsFrom : Date := ⟨2027, 1, 1⟩

/-- Source: Lei 65/2026 [corpo] art. 9 (vigor 1900-01-01). DGEG approves the art. 12.º-F n.º 8 regulation within 60
    days after the law's entry into force. -/
def regulationDeadline : Date := inForce65.addDays 60

/-- Alternative reading of art. 9: 60 days after art. 12.º-F (art. 6) enters into force. -/
def regulationDeadlineAlt : Date := inForceArts5and6.addDays 60

theorem inForce_dates : inForce65 = ⟨2026, 11, 6⟩ ∧ inForceArts5and6 = ⟨2027, 1, 4⟩ := by decide +kernel

theorem guarantee_deadline_value : guaranteeDeadline = ⟨2027, 2, 4⟩ := by decide +kernel

theorem monthly_from_first_applicable_quarter : nextQuarterStart inForce65 = monthlyReturnsFrom := by decide +kernel

theorem regulation_after_guarantee_alt_reading :
    regulationDeadline = ⟨2027, 1, 5⟩ ∧ regulationDeadline < guaranteeDeadline ∧
    regulationDeadlineAlt = ⟨2027, 3, 5⟩ ∧ guaranteeDeadline < regulationDeadlineAlt := by decide +kernel

/-! ## Portaria 552/2001 — Lotaria Instantânea -/

/-- Source: Portaria 552/2001 [corpo] art. 6 n.º 1 (vigor 2025-12-30). Prize share of each issue between 50 % and
    70 % of issued capital (milli-percent). -/
def prizeShareValid (r : Rate) : Bool := 50000 ≤ r && r ≤ 70000

/-- Payment channel by value. -/
inductive Channel
  | mediator        -- paid at any mediator (physical) / credited to player card (online)
  | transfer        -- bank transfer
  | transferWithId  -- bank transfer after identification
  | departamento    -- Departamento de Jogos, transfer after identification
  deriving DecidableEq, Repr

/-- Source: Portaria 552/2001 [corpo] art. 7 n.º 1 (vigor 2017-07-28). Physical-ticket channel by prize value
    (cents): ≤ 150 € mediator; 150–2 000 € transfer; 2 000–5 000 € transfer after identification; ≥ 5 000 € DJ.
    n.º 2 a)–d) uses the same thresholds for online tickets. -/
def lotteryChannel (v : Cents) : Channel :=
  if v ≤ 15000 then .mediator
  else if v < 200000 then .transfer
  else if v < 500000 then .transferWithId
  else .departamento

/-- Source: Portaria 552/2001 [corpo] art. 7 n.º 3 (vigor 2017-07-28). Prizes of incapable persons are paid only to
    their legal representatives. -/
def lotteryPayeeOk (winnerIncapable paidToLegalRep : Bool) : Bool := !winnerIncapable || paidToLegalRep

/-- Source: Portaria 552/2001 [corpo] art. 10 n.º 1 (vigor 2025-12-30). The payment deadline must be publicised at
    least 30 days in advance. -/
def deadlinePublicityOk (announced deadline : Date) : Bool := announced.addDays 30 ≤ deadline

/-- Source: Portaria 552/2001 [corpo] art. 10 n.º 2 (vigor 2025-12-30). A claim to the jury is admissible up to the
    deadline, after a refused presentation, with name, address, game and ground given; n.º 3 the right lapses after. -/
def lotteryClaimAdmissible (claim deadline : Date) (refused hasNameAddress hasGame hasReason : Bool) : Bool :=
  refused && claim ≤ deadline && hasNameAddress && hasGame && hasReason

/-- Source: Portaria 552/2001 [corpo] art. 10 n.º 3 (vigor 2025-12-30). Right to the prize lapses after the deadline. -/
def lotteryPrizeLapsed (today deadline : Date) : Bool := deadline < today

/-! ## Portaria 39/2004 — Totobola regulation -/

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 1 (vigor 2021-09-11). 65 % of receipts go to prizes (exact). -/
def prizePool (receipts : Cents) : Int := scaled receipts 65000

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 2 (vigor 2021-09-11). Split of the net pool: 1.º 26 %, 2.º 22 %,
    3.º 22 %, Super 14 30 %. -/
def split : List Rate := [26000, 22000, 22000, 30000]

theorem split_sums_to_100 : split.foldl (· + ·) 0 = 100000 := by decide

/-- Prize category. -/
inductive Category | first | second | third | super14
  deriving DecidableEq, Repr

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 3 (vigor 2021-09-11). Categories won by a bet with `errors` wrong
    results in the 13 base games (art. 15 n.º 7: cancelled games count as correct) and `hit14` on the 14th. -/
def categories (errors : Nat) (hit14 : Bool) : List Category :=
  match errors with
  | 0 => if hit14 then [.first, .super14] else [.first]
  | 1 => [.second]
  | 2 => [.third]
  | _ => []

/-- Amounts for the four categories in this contest, and amount carried to a future Super 14. -/
structure Allocation where
  a1 : Int
  a2 : Int
  a3 : Int
  aS : Int
  carry : Int
  deriving Repr

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 6 (vigor 2021-09-11). Roll-over with n.os 7, 8, 9, 11: given the
    category amounts and which categories have winners. No 1st ⇒ 1st carried; no 2nd ⇒ to 3rd and vice versa; neither
    ⇒ both to 1st; none of the three ⇒ all carried; no Super 14 ⇒ carried. -/
def rollover (p1 p2 p3 pS : Int) (w1 w2 w3 wS : Bool) : Allocation :=
  if !w1 && !w2 && !w3 then ⟨0, 0, 0, 0, p1 + p2 + p3 + pS⟩          -- n.º 9 / 10
  else
    let (b1, b2, b3) :=
      if !w2 && !w3 then (p1 + p2 + p3, 0, 0)                          -- n.º 8
      else if !w2 then (p1, 0, p2 + p3)                                -- n.º 7
      else if !w3 then (p1, p2 + p3, 0)                                -- n.º 7
      else (p1, p2, p3)
    let c1 := if w1 then 0 else b1                                     -- n.º 6
    let cS := if wS && w1 then 0 else pS                               -- n.º 11
    ⟨if w1 then b1 else 0, b2, b3, if wS && w1 then pS else 0, c1 + cS⟩

theorem rollover_conserves (p1 p2 p3 pS : Int) (w1 w2 w3 wS : Bool) :
    let a := rollover p1 p2 p3 pS w1 w2 w3 wS
    a.a1 + a.a2 + a.a3 + a.aS + a.carry = p1 + p2 + p3 + pS := by
  cases w1 <;> cases w2 <;> cases w3 <;> cases wS <;> simp [rollover] <;> omega

/-- Destination of carried amounts. -/
inductive Destination | nextNormal | secondSubsequent | nextAfterAnnulled
  deriving DecidableEq, Repr

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 11 (vigor 2021-09-11). Normal contests carry to the next normal
    Super 14; extraordinary ones to the second subsequent contest, except annulled contests (next one). Same rule in
    n.os 6 and 10. -/
def destination (extraordinary annulled : Bool) : Destination :=
  if !extraordinary then .nextNormal else if annulled then .nextAfterAnnulled else .secondSubsequent

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 12 (vigor 2021-09-11). Equal shares per winning bet, rounded down
    to the cent. -/
def share (amount : Cents) (winners : Nat) : Cents := amount / (winners : Int)

/-- Source: Portaria 39/2004 [anexo] art. 5 n.º 13 (vigor 2021-09-11). If a category's share is below the next lower
    category's, both amounts are pooled and split equally among both categories' winners. Returns the two shares. -/
def mergedShares (aHi : Cents) (nHi : Nat) (aLo : Cents) (nLo : Nat) : Cents × Cents :=
  if share aHi nHi < share aLo nLo then
    let s := share (aHi + aLo) (nHi + nLo); (s, s)
  else (share aHi nHi, share aLo nLo)

theorem merged_not_inverted (aHi aLo : Cents) (nHi nLo : Nat) :
    (mergedShares aHi nHi aLo nLo).2 ≤ (mergedShares aHi nHi aLo nLo).1 := by
  unfold mergedShares
  split
  · exact Int.le_refl _
  · next h => exact Int.not_lt.mp h

/-- Source: Portaria 39/2004 [anexo] art. 15 n.º 6 (vigor 2017-07-28). A game is cancelled if not played, postponed
    past the contest date, or started before the backup copy is handed to the jury. -/
def gameCancelled (notPlayed postponed startedBeforeBackup : Bool) : Bool :=
  notPlayed || postponed || startedBeforeBackup

/-- Source: Portaria 39/2004 [anexo] art. 15 n.º 7 (vigor 2017-07-28). Errors counted only on games not cancelled
    (predictions on cancelled games count as correct); n.º 1/3 the result is the one at the end of regular time or at
    suspension. Input: list of (cancelled, predictionCorrect). -/
def errorCount (games : List (Bool × Bool)) : Nat :=
  (games.filter (fun g => !g.1 && !g.2)).length

/-- Source: Portaria 39/2004 [anexo] art. 15 n.º 9 (vigor 2017-07-28). Six or more cancelled games annul the contest. -/
def contestAnnulled (cancelled : Nat) : Bool := 6 ≤ cancelled

/-- Source: Portaria 39/2004 [anexo] art. 15 n.º 11 (vigor 2017-07-28). Refund on annulment within
90 days of the annulment date, otherwise the right lapses. Without an annulment there is no
refund: «Na situação de anulação de um concurso». -/
def refundTimely (annulment request : Date) : Bool :=
  decide (annulment ≤ request) && decide (request ≤ annulment.addDays 90)

/-- Annulled on 10 May 2026: a request of the 9th does not count. -/
example : refundTimely ⟨2026, 5, 10⟩ ⟨2026, 5, 9⟩ = false ∧
    refundTimely ⟨2026, 5, 10⟩ ⟨2026, 5, 10⟩ = true := by decide +kernel

/-- Control mode. -/
inductive Control | sampling | jury
  deriving DecidableEq, Repr

/-- Source: Portaria 39/2004 [anexo] art. 17 n.º 5 (vigor 2013-03-23). Winning bets below 5 000 € are checked by
    sampling, from 5 000 € directly by the jury; n.º 4 the backup copy prevails in case of doubt. -/
def controlMode (v : Cents) : Control := if v < 500000 then .sampling else .jury

/-- Source: Portaria 39/2004 [anexo] art. 19 n.º 3 (vigor 2017-07-28). Terminal-receipt channel: ≤ 150 € mediator
    (b); 150–2 000 € transfer (c); 2 000–5 000 € transfer after identification (e); ≥ 5 000 € DJ (f, n.º 2).
    n.º 6 uses the same thresholds online. Same function as Portaria 552/2001 art. 7. -/
def totobolaChannel (v : Cents) : Channel := lotteryChannel v

theorem tier_partition (v : Cents) :
    (lotteryChannel v = .mediator ↔ v ≤ 15000) ∧
    (lotteryChannel v = .transfer ↔ 15000 < v ∧ v < 200000) ∧
    (lotteryChannel v = .transferWithId ↔ 200000 ≤ v ∧ v < 500000) ∧
    (lotteryChannel v = .departamento ↔ 500000 ≤ v) := by
  unfold lotteryChannel
  unfold Cents at *
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;> simp [h1, h2, h3] <;> omega

/-- Source: Portaria 39/2004 [anexo] art. 20 n.º 5 (vigor 2017-07-28). Claim period from the last game: 12 days for
    prizes ≥ 5 000 €, 60 for others, except 12 when accumulated with prizes > 5 000 €. -/
def claimDays (v : Cents) (otherAccumulated : Cents) : Nat :=
  if 500000 ≤ v then 12 else if otherAccumulated > 500000 then 12 else 60

/-- Source: Portaria 39/2004 [anexo] art. 20 n.º 7 (vigor 2017-07-28). Claims are admissible only within the period
    (lapse); n.º 6 for annulled contests it runs from the annulment date. n.º 1–2 require a refused presentation. -/
def claimAdmissible (refused : Bool) (start filed : Date) (v other : Cents) : Bool :=
  refused && filed ≤ start.addDays (claimDays v other)

/-- Source: Portaria 39/2004 [anexo] art. 19 n.º 4 (vigor 2017-07-28). Day (counted from the last game) on which
    payment may start: next day for prizes < 5 000 €; n.º 5 after the claim period for ≥ 5 000 €. -/
def paymentStartDay (v : Cents) (other : Cents) : Nat :=
  if v < 500000 then 1 else claimDays v other + 1

/-- Source: Portaria 39/2004 [anexo] art. 19 n.º 8 (vigor 2017-07-28). The right lapses 90 days after the last game;
    n.º 7 prizes of incapable persons only to legal representatives. -/
def totobolaPayable (daysSinceLastGame : Nat) (v other : Cents) (incapable paidToRep : Bool) : Bool :=
  paymentStartDay v other ≤ daysSinceLastGame && daysSinceLastGame ≤ 90 && (!incapable || paidToRep)

theorem claim_gap_at_exactly_5000 : claimDays 100000 500000 = 60 ∧ claimDays 500000 0 = 12 := by decide

theorem large_prize_window_nonempty (v o : Cents) (h : 500000 ≤ v) :
    totobolaPayable 13 v o false false = true ∧ totobolaPayable 12 v o false false = false := by
  have h' : ¬ v < 500000 := by unfold Cents at *; omega
  simp [totobolaPayable, paymentStartDay, claimDays, h', h]

/-! ## Portaria 1450/2008 — GNR territorial posts -/

/-- Post type. -/
inductive PostType | A | B | C
  deriving DecidableEq, Repr

/-- Source: Portaria 1450/2008 [decreto] art. 3 n.º 1 a) (vigor 1900-01-01). Territorial post type by headcount:
    A > 50 (sargento-chefe / sargento-ajudante), B 30–50 (sargento-ajudante / primeiro-sargento),
    C < 30 (primeiro-sargento / segundo-sargento). -/
def postType (headcount : Nat) : PostType :=
  if headcount > 50 then .A else if 30 ≤ headcount then .B else .C

theorem post_type_partition (n : Nat) :
    (postType n = .A ↔ 50 < n) ∧ (postType n = .B ↔ 30 ≤ n ∧ n ≤ 50) ∧ (postType n = .C ↔ n < 30) := by
  unfold postType
  by_cases h1 : n > 50 <;> by_cases h2 : 30 ≤ n <;> simp [h1, h2] <;> omega

/-! ## Portaria 1449/2008 — GNR representatives' elections -/

/-- Source: Portaria 1449/2008 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Elections every three years. -/
def electionYearDue (lastElectionYear year : Nat) : Bool := year == lastElectionYear + 3

/-- Source: Portaria 1449/2008 [anexo] art. 5 n.º 6 (vigor 1900-01-01). Tie: the candidate of higher rank, then
    greater seniority, is elected. `true` if candidate a wins over b on a tie (rank and seniority as larger = higher). -/
def tieWinnerA (rankA senA rankB senB : Nat) : Bool :=
  rankA > rankB || (rankA == rankB && senA > senB)

/-- Source: Portaria 1449/2008 [anexo] art. 5 n.º 7 (vigor 1900-01-01). The election date is fixed at least 60 days
    before the end of the representatives' functions. -/
def electionDateOk (election cessation : Date) : Bool := election.addDays 60 ≤ cessation

/-- Source: Portaria 1449/2008 [anexo] art. 13 (vigor 1900-01-01). Units communicate results to CARI within 48 h. -/
def resultsCommunicatedOk (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 48

/-- Source: Portaria 1449/2008 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Mandates start (and the previous ones end)
    the day after publication of results in the Ordem à Guarda. -/
def mandateStart (publication : Date) : Date := publication.addDays 1

/-- Source: Portaria 1449/2008 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Three-year mandate. -/
def mandateEnd (publication : Date) : Date :=
  let s := mandateStart publication; ⟨s.y + 3, s.m, s.d⟩

/-- Source: Portaria 1449/2008 [anexo] art. 21 (vigor 1900-01-01). First electoral process concluded within 90 days
    of entry into force (date an input). -/
def firstProcessTimely (inForce concluded : Date) : Bool := concluded ≤ inForce.addDays 90

theorem tie_break_antisymmetric (ra sa rb sb : Nat) :
    ¬ (tieWinnerA ra sa rb sb = true ∧ tieWinnerA rb sb ra sa = true) := by
  unfold tieWinnerA
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  omega

/-! ## Portaria 441/2009 — aid scheme -/

/-- Source: Portaria 441/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Application at the DRAP within 20 working
    days of publication; n.º 2 with commitment declaration, start-of-activity declaration and quotes. -/
def applicationValid (workingDaysSincePublication : Nat) (commitment startActivity quotes : Bool) : Bool :=
  workingDaysSincePublication ≤ 20 && commitment && startActivity && quotes

/-- Source: Portaria 441/2009 [decreto] art. 7 n.º 2 (vigor 1900-01-01). DRAP remits applications with binding opinion
    to the GPP within 30 working days counted from the end of the art. 6 n.º 1 period. Input: working days since
    publication; total limit 20 + 30. -/
def remissionTimely (workingDaysSincePublication : Nat) : Bool := workingDaysSincePublication ≤ 20 + 30

/-- Source: Portaria 441/2009 [decreto] art. 10 a) (vigor 1900-01-01). No lease, sale or charge (a) and activity
    maintained (b) for five years from the contract, or until the end of the operation if later. -/
def obligationsEnd (contract operationEnd : Date) : Date :=
  let five : Date := ⟨contract.y + 5, contract.m, contract.d⟩
  if five < operationEnd then operationEnd else five

/-- Source: Portaria 441/2009 [decreto] art. 10 a) (vigor 1900-01-01). A disposal at `d` breaches a) unless after
    the obligation period or previously approved by the DRAP. -/
def disposalBreach (contract operationEnd d : Date) (approved : Bool) : Bool :=
  !approved && d ≤ obligationsEnd contract operationEnd

/-- Source: Portaria 441/2009 [decreto] art. 11 n.º 2 (vigor 1900-01-01). IFAP sends the contract within 10 working
    days of receiving the approved application. -/
def contractSentTimely (workingDays : Nat) : Bool := workingDays ≤ 10

/-- Source: Portaria 441/2009 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Guarantee of 5 % of the aid (exact). -/
def guaranteeAmount (aid : Cents) : Int := scaled aid 5000

/-- Source: Portaria 441/2009 [decreto] art. 11 n.º 4 (vigor 1900-01-01). The grant lapses if the contract (with the
    guarantee, n.º 3) is not returned within the IFAP period for reasons imputable to the beneficiary. -/
def grantLapses (returnedInTime : Bool) (imputable : Bool) : Bool := !returnedInTime && imputable

/-- Source: Portaria 441/2009 [decreto] art. 12 n.º 2 (vigor 2026-05-07). Payment requests by 2012-04-30; n.º 3 at
    most two partial requests, jointly ≤ 75 % of the approved aid. -/
def paymentRequestsValid (lastRequest : Date) (partials : List Cents) (approved : Cents) : Bool :=
  lastRequest ≤ ⟨2012, 4, 30⟩ && partials.length ≤ 2 &&
    decide (100 * partials.foldl (· + ·) 0 ≤ 75 * approved)

/-- Source: Portaria 441/2009 [decreto] art. 12 n.º 4 (vigor 2026-05-07). Payment window (year, month): requests up to
    30 April of year y paid in September y; requests after that and up to 30 October paid in March y+1; requests after
    30 October paid in September y+1. -/
def paymentWindow (r : Date) : Nat × Nat :=
  if r ≤ ⟨r.y, 4, 30⟩ then (r.y, 9)
  else if r ≤ ⟨r.y, 10, 30⟩ then (r.y + 1, 3)
  else (r.y + 1, 9)

/-- Source: Portaria 441/2009 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Administrative controls on 100 % of requests;
    n.º 3 on-the-spot controls on at least 10 % of the amount requested. -/
def controlsOk (requests checkedAdmin : Nat) (amountRequested amountOnSpot : Cents) : Bool :=
  checkedAdmin == requests && decide (10 * amountRequested ≤ 100 * amountOnSpot)

theorem last_payment_window : paymentWindow ⟨2012, 4, 30⟩ = (2012, 9) := by decide +kernel

theorem obligations_at_least_five_years (c e : Date) :
    (⟨c.y + 5, c.m, c.d⟩ : Date) ≤ obligationsEnd c e := by
  unfold obligationsEnd
  show _ ≤ (if _ then _ else _)
  split
  · next h => exact Nat.le_of_lt h
  · exact Nat.le_refl _

end Law.Acts.Varios.P1924
