import Law.Common

/-!
# DL 321-A/90 (transformação e reprivatização do Banco Português do Atlântico, S. A.), batch 007

## Articles formalized
* [decreto] 4: capital 20 000 000 000$00 = 20 000 000 shares of 1 000$00; increase up to 30 000 000 000$00 only after
  phase 1; shares must be nominative or bearer-registered while the foreign limitation lasts.
* [decreto] 5: statutes effective towards third parties without registration; registration due within 30 days after
  entry into force (entry into force read from art. 17 in this session: day after publication).
* [decreto] 7: phase 1 sells 6 600 000 shares (33 %); 1 650 000 (25 %) reserved for workers / small subscribers /
  emigrants; 1 320 000 (20 %) for depositors and holders of BPA, E. P. títulos de participação / obrigações; the
  rest, plus unsold reserved shares, go to a public offering on the stock exchange; foreign purchases capped
  globally by art. 12 n.º 1 a).
* [decreto] 8: RCM min/max per category (parameters), reduction to the maximum, rateio (input), 10 % per-entity cap.
* [decreto] 11: one-year lock-up of the art. 7 n.º 2 reserve shares (nullity), no vote for small subscribers /
  emigrants, no proxy vote for workers, nullity of worker voting agreements, all during the lock-up.
* [decreto] 12: while foreign holding is limited, foreign registrations capped at 5 % of the voting shares not held
  by the State; nullity of foreign-controlled voting agreements; inapplicability of voting clauses (c).
* [decreto] 13: foreign entity (a)/b), same entity (> 50 % participation or common controller).
* [decreto] 14: State golden veto and board seat while the State holds ≥ 5 %; accounts to the Finance Ministry
  ≥ 30 days before the annual general meeting.
* [decreto] 16: general meeting within 30 days after publication (1990-10-15, from the DB header).
* [anexo] 6, 8, 10, 14, 15 (statutes): 3-year renewable mandates; 1 vote per 100 shares and participation threshold
  (with CSC art. 379 n.º 3 grouping as input); 8-day transfer freeze; who may represent a shareholder and the
  ≤ 8-day proxy deadline; monthly board meeting, majority quorum, one represented director; profit share ≤ 1 % of
  profit after the legal reserve.

## Modelling choices and readings
* Shares as `Nat`; escudos as `Nat` (no centavos needed). Percentages by cross-multiplication.
* Art. 8 n.º 5 «10 % do capital da sociedade» is read against the 20 000 000 shares of art. 4 n.º 1 (the increase of
  art. 4 n.º 2 only comes after phase 1).
* Art. 12 n.º 1 a) denominator («acções com direito de voto de que o Estado não seja titular») is an input, since
  art. 11 n.º 2 removes the vote from part of the reserve shares during the lock-up. With the full phase-1 float
  (6 600 000) the foreign global cap is 330 000 shares (`foreign_cap_after_phase1`), far below the 10 % individual
  cap of 2 000 000, so for foreign buyers the art. 8 n.º 5 cap never binds (`foreign_cap_below_individual_cap`).
* Day counts use `Date.toDays`. Anexo art. 8 n.º 3: the «oito dias que precedem a reunião» are M−8 … M−1.
* Anexo art. 14 n.º 3 is read as: a director may represent at most one other director at a meeting.
* Judgment / external facts (worker status under Lei 11/90 art. 12, domination under CSC art. 486, majority vote
  outcome, State representative's vote) are `Bool` inputs; RCM quantities are parameters.

## Notes (not findings)
* Art. 7 n.º 6 defines workers «para os efeitos do n.º 1», but workers are only mentioned in n.º 2: a cross-reference
  slip; the reserve and art. 11 still operate, worker status is an input here.
* Anexo art. 15 n.º 1 (remuneration committee for 4-year periods) does not align with the 3-year mandates of anexo
  art. 6 n.º 3; harmless, no conflict in a decidable rule.
* Arithmetic is consistent: 33 % of 20 M = 6,6 M; 25 % and 20 % of 6,6 M = 1,65 M and 1,32 M; capital = shares ×
  nominal (`capital_consistent`, `phase1_shares_consistent`).

## Left out
* Art. 12 n.º 1 b)-c), n.º 2 and art. 13 n.º 3 (qualitative nullity / information / declaration rules) are recorded
  only as Bool predicates where decidable; art. 14 n.º 2 (powers of the State director) is a pure reference.

## Findings
None.
-/

namespace Law.Acts.DL_321_A_1990.P007

open Law

/-! ## Capital (art. 4) -/

/-- Source: DL 321-A/1990 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Share capital in escudos. -/
def capitalEsc : Nat := 20000000000

/-- Source: DL 321-A/1990 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Number of shares. -/
def capitalShares : Nat := 20000000

/-- Source: DL 321-A/1990 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Nominal value per share in escudos. -/
def nominalEsc : Nat := 1000

theorem capital_consistent : capitalShares * nominalEsc = capitalEsc := by decide

/-- Source: DL 321-A/1990 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A capital increase to `newCapital` escudos is
allowed only after phase 1 and up to 30 000 000 000$00. -/
def capitalIncreaseAllowed (phase1Done : Bool) (newCapital : Nat) : Bool :=
  phase1Done && newCapital ≤ 30000000000

/-- Form of the shares. -/
inductive ShareForm | nominative | bearerRegistered | bearerUnregistered
  deriving DecidableEq, Repr

/-- Source: DL 321-A/1990 [decreto] art. 4 n.º 3 (vigor 1900-01-01). While the foreign-acquisition limitation lasts,
shares must be nominative or bearer shares under registration (they may also be book-entry). -/
def shareFormAllowed (foreignLimitationInForce : Bool) (f : ShareForm) : Bool :=
  !foreignLimitationInForce || f != .bearerUnregistered

/-! ## Registration and first meeting (arts. 5, 16) -/

/-- Publication date of DL 321-A/90 (DR n.º 238/1990, 1.º suplemento, 1990-10-15, from the DB header). -/
def publication : Date := ⟨1990, 10, 15⟩

/-- Source: DL 321-A/1990 [decreto] art. 17 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DL 321-A/1990 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Registration of the transformation and statutes
(not a condition of effect towards third parties) must be requested within the 30 days after entry into force. -/
def registrationTimely (requested : Date) : Bool :=
  decide (entryIntoForce.toDays < requested.toDays ∨ entryIntoForce.toDays = requested.toDays) &&
  decide (requested.toDays ≤ entryIntoForce.toDays + 30)

/-- Source: DL 321-A/1990 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Effect towards third parties is independent of
registration. -/
def effectiveTowardsThirdParties (_registered : Bool) : Bool := true

/-- Source: DL 321-A/1990 [decreto] art. 16 (vigor 1900-01-01). The general meeting convened by the decree must meet
within 30 days after publication. -/
def firstMeetingTimely (meeting : Date) : Bool := decide (meeting.toDays ≤ publication.toDays + 30)

theorem registration_last_day :
    registrationTimely ⟨1990, 11, 15⟩ = true ∧ registrationTimely ⟨1990, 11, 16⟩ = false := by decide

theorem first_meeting_last_day :
    firstMeetingTimely ⟨1990, 11, 14⟩ = true ∧ firstMeetingTimely ⟨1990, 11, 15⟩ = false := by decide

/-! ## Phase 1 (art. 7) -/

/-- Source: DL 321-A/1990 [decreto] art. 7 n.º 1 (vigor 1990-11-30). Shares sold in phase 1 (33 % of capital). -/
def phase1Shares : Nat := 6600000

/-- Source: DL 321-A/1990 [decreto] art. 7 n.º 2 (vigor 1990-11-30). Reserve for workers, small subscribers and
possibly emigrants (25 % of phase 1). -/
def reserveWorkersSmall : Nat := 1650000

/-- Source: DL 321-A/1990 [decreto] art. 7 n.º 3 (vigor 1990-11-30). Reserve for depositors and resident holders of
títulos de participação or obrigações of BPA, E. P. (20 % of phase 1). -/
def reserveDepositors : Nat := 1320000

theorem phase1_shares_consistent :
    phase1Shares * 100 = 33 * capitalShares ∧
    reserveWorkersSmall * 100 = 25 * phase1Shares ∧
    reserveDepositors * 100 = 20 * phase1Shares := by decide

/-- Source: DL 321-A/1990 [decreto] art. 7 n.º 4 (vigor 1990-11-30). Shares going to the public offering on the stock
exchange: the non-reserved shares plus the reserved shares not acquired. -/
def publicOfferShares (soldWorkersSmall soldDepositors : Nat) : Nat :=
  (phase1Shares - reserveWorkersSmall - reserveDepositors)
  + (reserveWorkersSmall - soldWorkersSmall) + (reserveDepositors - soldDepositors)

/-- If both reserves are fully taken up, 3 630 000 shares (55 % of phase 1) go to the exchange; the public offering
plus what the reserves sold always equals the whole phase 1. -/
theorem public_offer_accounting (a b : Nat) (ha : a ≤ reserveWorkersSmall) (hb : b ≤ reserveDepositors) :
    publicOfferShares a b + a + b = phase1Shares ∧
    publicOfferShares reserveWorkersSmall reserveDepositors = 3630000 := by
  unfold publicOfferShares phase1Shares reserveWorkersSmall reserveDepositors at *
  omega

/-- Source: DL 321-A/1990 [decreto] art. 7 n.º 6 (vigor 1990-11-30). Worker = person defined in art. 12 of Lei 11/90
(input). -/
def isWorker (qualifiesUnderLei11_90Art12 : Bool) : Bool := qualifiesUnderLei11_90Art12

/-! ## Acquisition limits (arts. 7 n.º 5, 8, 12) -/

/-- Buyer categories of art. 8. -/
inductive Buyer | worker | smallSubscriber | emigrant | depositor | publicGeneral
  deriving DecidableEq, Repr

/-- Source: DL 321-A/1990 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Individual ceiling: 10 % of the capital. -/
def entityCap : Nat := capitalShares / 10

/-- Source: DL 321-A/1990 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Source: DL 321-A/1990 [decreto] art. 8 n.º 2
(vigor 1900-01-01). Source: DL 321-A/1990 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Source: DL 321-A/1990 [decreto]
art. 8 n.º 4 (vigor 1900-01-01). Source: DL 321-A/1990 [decreto] art. 8 n.º 5 (vigor 1900-01-01).
Allocation of a proposal: workers have only an RCM maximum; other categories also an RCM minimum (below it the
proposal is not satisfied); small subscribers / emigrants are scaled by the rateio (num/den, input); everything is
then reduced to 10 % of the capital, counting what the entity already acquired under art. 8. -/
def allocate (b : Buyer) (requested minQ maxQ rateioNum rateioDen alreadyAcquired : Nat) : Nat :=
  let base :=
    match b with
    | .worker => min requested maxQ
    | _ => if requested < minQ then 0 else min requested maxQ
  let rated :=
    match b with
    | .smallSubscriber | .emigrant => if rateioDen = 0 then base else base * rateioNum / rateioDen
    | _ => base
  min rated (entityCap - alreadyAcquired)

theorem allocate_respects_entity_cap (b : Buyer) (r mn mx n d a : Nat) :
    a + allocate b r mn mx n d a ≤ max a entityCap := by
  have h : ∀ x, a + min x (entityCap - a) ≤ max a entityCap := by intro x; omega
  exact h _

/-- Source: DL 321-A/1990 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Source: DL 321-A/1990 [decreto] art. 7 n.º 5
(vigor 1990-11-30). While foreign holding is not made unlimited by law, a registration to foreign entities is allowed
only if foreign holdings stay within 5 % of the voting shares not held by the State (a); this is also the global cap
on foreign purchases in phase 1 (art. 7 n.º 5). -/
def foreignRegistrationAllowed (unlimitedByLaw : Bool) (foreignAfter votingNonState : Nat) : Bool :=
  unlimitedByLaw || foreignAfter * 100 ≤ 5 * votingNonState

/-- Source: DL 321-A/1990 [decreto] art. 12 n.º 1 (vigor 1900-01-01). (b) a parassocial agreement making the vote of
Portuguese-held shares depend on a foreign entity is null; (c) in holding companies with foreign participation,
clauses subjecting the vote on these shares to anything beyond the legal majority do not apply. -/
def votingAgreementValid (unlimitedByLaw dependsOnForeignWill : Bool) : Bool :=
  unlimitedByLaw || !dependsOnForeignWill

/-- With the whole phase-1 float voting, the foreign cap is 330 000 shares. -/
theorem foreign_cap_after_phase1 :
    foreignRegistrationAllowed false 330000 phase1Shares = true ∧
    foreignRegistrationAllowed false 330001 phase1Shares = false := by decide

/-- The foreign global cap (≤ 5 % of the non-State voting shares, at most the 6 600 000 sold) is below the 10 %
individual cap: for foreign buyers in phase 1 the art. 8 n.º 5 cap never binds. -/
theorem foreign_cap_below_individual_cap (f v : Nat) (hv : v ≤ phase1Shares)
    (h : foreignRegistrationAllowed false f v = true) : f < entityCap := by
  simp [foreignRegistrationAllowed] at h
  unfold entityCap capitalShares phase1Shares at *
  omega

/-! ## Foreign / same entity (art. 13) -/

/-- Source: DL 321-A/1990 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Foreign entity: (a) incorporated under foreign
law, or (b) seated in Portugal and dominated (CSC art. 486, input) by an (a) entity; the list is open
(«nomeadamente»), so `otherwiseForeign` is an input. -/
def isForeign (foreignLaw dominatedByForeign otherwiseForeign : Bool) : Bool :=
  foreignLaw || dominatedByForeign || otherwiseForeign

/-- Source: DL 321-A/1990 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Two entities count as one if one holds (simple
or reciprocal participation) more than 50 % of the other's capital (`participation` in milli-percent), or they are
dominated by the same shareholder. -/
def sameEntity (participation : Rate) (commonController : Bool) : Bool :=
  decide (participation > 50000) || commonController

/-! ## Reserve lock-up (art. 11) -/

/-- Source: DL 321-A/1990 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Lock-up end: one year after acquisition. -/
def lockupEnd (acq : Date) : Date := ⟨acq.y + 1, acq.m, acq.d⟩

/-- Source: DL 321-A/1990 [decreto] art. 11 n.º 1 (vigor 1900-01-01). An encumbrance or transfer (even with future
effect) of a reserve share made at `t` is valid only once the one-year period has elapsed. -/
def reserveTransferValid (acq t : Date) : Bool := decide (lockupEnd acq ≤ t)

/-- Source: DL 321-A/1990 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Source: DL 321-A/1990 [decreto] art. 11 n.º 3
(vigor 1900-01-01). Voting with an art. 7 n.º 2 reserve share during the lock-up: small subscribers and emigrants
cannot vote; workers can vote only in person. `byProxy` = vote through another person. -/
def reserveVoteAllowed (b : Buyer) (acq meeting : Date) (byProxy : Bool) : Bool :=
  if lockupEnd acq ≤ meeting then true
  else match b with
    | .smallSubscriber | .emigrant => false
    | .worker => !byProxy
    | _ => true

/-- Source: DL 321-A/1990 [decreto] art. 11 n.º 4 (vigor 1900-01-01). A worker's agreement to vote in a given sense
at meetings held during the lock-up is null. -/
def workerVotingAgreementValid (acq meeting : Date) : Bool := decide (lockupEnd acq ≤ meeting)

/-! ## State's special rights (art. 14) -/

/-- Matters subject to the State veto. -/
inductive Matter | merger | division | transformation | dissolution | statutesAmendment | other
  deriving DecidableEq, Repr

/-- Source: DL 321-A/1990 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The State's special rights apply while it
holds at least 5 % of the capital. -/
def stateRightsApply (stateShares totalShares : Nat) : Bool := decide (stateShares * 100 ≥ 5 * totalShares)

/-- Source: DL 321-A/1990 [decreto] art. 14 n.º 1 (vigor 1900-01-01). (a) A resolution on merger, division,
transformation, dissolution or amendment of the statutes (incl. capital increase / reduction) is taken only if
otherwise approved and not voted against by the State's representative. -/
def resolutionTaken (m : Matter) (approvedByMajority stateVotedAgainst : Bool)
    (stateShares totalShares : Nat) : Bool :=
  approvedByMajority &&
  (m == .other || !stateRightsApply stateShares totalShares || !stateVotedAgainst)

/-- Source: DL 321-A/1990 [decreto] art. 14 n.º 1 (vigor 1900-01-01). (b) The board must send the management report
and accounts to the Ministry of Finance at least 30 days before the annual general meeting. -/
def accountsSentTimely (stateShares totalShares : Nat) (sent agm : Date) : Bool :=
  !stateRightsApply stateShares totalShares || decide (sent.toDays + 30 ≤ agm.toDays)

/-- The veto survives the planned capital increase: if the State keeps its 13 400 000 shares after phase 1 and the
capital grows to 30 000 000 shares, it still holds ≥ 5 %. -/
theorem veto_survives_increase : stateRightsApply (capitalShares - phase1Shares) 30000000 = true := by decide

/-! ## Statutes (anexo) -/

/-- Source: DL 321-A/1990 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Source: DL 321-A/1990 [anexo] art. 6 n.º 4
(vigor 1900-01-01). Mandate of three years, renewable any number of times; members stay in office until their
successors are elected. Returns whether a member elected in `electedYear` is still in office in `year`. -/
def inOffice (electedYear year : Nat) (successorElected : Bool) : Bool :=
  decide (electedYear ≤ year) && (decide (year < electedYear + 3) || !successorElected)

/-- Source: DL 321-A/1990 [anexo] art. 8 n.º 2 (vigor 1900-01-01). One vote per 100 shares. -/
def votes (shares : Nat) : Nat := shares / 100

/-- Source: DL 321-A/1990 [anexo] art. 8 n.º 1 (vigor 1900-01-01). A shareholder may attend if entitled to at least
one vote, or through a grouping under CSC art. 379 n.º 3 (input). -/
def mayAttend (shares : Nat) (grouped : Bool) : Bool := decide (votes shares ≥ 1) || grouped

theorem attendance_threshold : mayAttend 99 false = false ∧ mayAttend 100 false = true := by decide

/-- Source: DL 321-A/1990 [anexo] art. 8 n.º 3 (vigor 1900-01-01). A transfer at `t` counts for attendance at a
meeting on first call at `m` unless made during the eight days preceding it. -/
def transferCounts (t m : Date) : Bool := decide (t.toDays + 8 < m.toDays)

/-- Possible representatives of a shareholder. -/
inductive Representative | director | spouse | ascendant | descendant | otherShareholder | other
  deriving DecidableEq, Repr

/-- Source: DL 321-A/1990 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Admissible representatives. -/
def representativeAllowed (r : Representative) : Bool := r != .other

/-- Source: DL 321-A/1990 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The notice may fix a deadline of at most eight
days before the meeting for receipt of proxies; `fixedDays = 0` means none fixed. -/
def proxyTimely (fixedDays : Nat) (received meeting : Date) : Bool :=
  decide (fixedDays ≤ 8) && decide (received.toDays + fixedDays ≤ meeting.toDays)

/-- A deadline above eight days is not valid, so a proxy cannot be rejected on its basis. -/
def proxyDeadlineValid (fixedDays : Nat) : Bool := decide (fixedDays ≤ 8)

/-- Source: DL 321-A/1990 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The board meets at least once a month. -/
def monthlyMeetingDone (meetingsThisMonth : Nat) : Bool := decide (meetingsThisMonth ≥ 1)

/-- Source: DL 321-A/1990 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Source: DL 321-A/1990 [anexo] art. 14 n.º 3
(vigor 1900-01-01). The board may deliberate only with a majority of its members present; each director present may
represent at most one other director (`maxRepresentedByOne`). -/
def boardMayDeliberate (members present maxRepresentedByOne : Nat) : Bool :=
  decide (present * 2 > members) && decide (maxRepresentedByOne ≤ 1)

/-- Source: DL 321-A/1990 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Maximum global profit share for directors:
1 % of the year's profit after deducting the legal reserve, in units of 10⁻⁵ cent (`scaled`). -/
def maxProfitShare (profit legalReserve : Cents) : Int := scaled (profit - legalReserve) 1000

/-- Source: DL 321-A/1990 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Source: DL 321-A/1990 [anexo] art. 15 n.º 2
(vigor 1900-01-01). A remuneration set by the general meeting or its committee, with a profit-share rate
(milli-percent of distributable profit after the legal reserve), is admissible if the rate is at most 1 %. -/
def profitShareAllowed (rate : Rate) : Bool := decide (0 ≤ rate ∧ rate ≤ 1000)

theorem profit_share_monotone (p₁ p₂ r : Cents) (h : p₁ ≤ p₂) :
    maxProfitShare p₁ r ≤ maxProfitShare p₂ r := by
  unfold maxProfitShare scaled; unfold Cents at *; omega

end Law.Acts.DL_321_A_1990.P007
