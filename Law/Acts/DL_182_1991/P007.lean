import Law.Common

/-!
# DL 182/91 (reprivatização do Banco Fonsecas & Burnay, S. A.), batch 007

## Articles formalized
* [corpo] 2: phase 1, a single block of 12 700 000 sold + 3 700 000 new shares = 16 400 000 shares (80 % of the
  capital), public tender, individual or group bids for the whole block, the winner's duty to take up the unsold
  reserve at the block's unit price.
* [corpo] 3: phase 2, 4 100 000 shares (20 %) reserved for workers, small subscribers and emigrants; the worker
  qualification (art. 12 of Lei 11/90) is a `Bool` input.
* [corpo] 6: individual minimum/maximum quantities (fixed by the RCM: parameters), reduction of proposals to the
  maximum, rateio for small subscribers/emigrants (input), and the 15-day deadline to publish the list of ≥ 5 %
  shareholders.
* [corpo] 7: 80 % ceiling per entity, except through the art. 2 n.º 4 take-up.
* [corpo] 8: lock-ups of two thirds of the capital for 3 years and of 51 % for 5 years, extension to bonus shares,
  and the intra-group exception with its proviso.
* [corpo] 10: one-year lock-up of reserve shares (nullity of encumbrances and transfers, including promises/options),
  worker proxy-voting ban, no vote for small subscribers and emigrants during the lock-up.
* [corpo] 12: 35 % foreign ceiling split 29 % (block) / 6 % (reserve).
* [corpo] 14: registration ceiling 29 % of voting capital after phase 1, 35 % after phase 2; Portuguese members of
  the winning group must hold more than the foreign entities during the art. 8 lock-ups.
* [corpo] 15: definition of foreign entity (a)-d)) and of "same entity" (> 50 % participation or common control).
* [corpo] 17: the board convenes the general meeting within 30 days of the phase-1 operation.

## Modelling choices and readings
* Shares are counted as `Nat`. The total capital after the increase is not stated in the batch; it is derived as
  12 700 000 + 4 100 000 + 3 700 000 = 20 500 000, and `block_is_80_percent` / `reserve_is_20_percent` check that
  this matches the percentages of arts. 2 n.º 2 and 3 n.º 1. Percentages are compared by cross-multiplication.
* `alienated_equals_pre_increase_capital`: the shares sold (12,7 M + 4,1 M) equal the capital before the increase,
  consistent with art. 1 n.º 1 («totalidade do capital social», read in this session).
* Art. 8 n.os 1-2: the two lock-ups are read as nested (the 51 % locked for 5 years is part of the two thirds locked
  for 3 years). `art8_cumulative_reading_impossible` shows the cumulative reading needs 2/3 + 51 % > 80 % of the
  capital, more than the block itself. Years are added on the calendar (y + n, same month/day).
* Art. 8 n.º 4 vs art. 14 n.º 1 b): the exception is lost only if Portuguese members fall *below* the foreign
  members («inferior»), while 14 b) requires Portuguese holdings *superior* to foreign ones. An intra-group transfer
  ending in equality is free of the lock-up but still breaches 14 b) (`equality_exempt_from_lockup_but_breaches_14b`).
  Since 14 b) applies independently, the combined rule is clear; noted, not a finding. Moreover, as long as the group
  holds the whole block and foreigners respect the 29 % ceiling, the proviso can never trigger
  (`group_portuguese_majority_under_29_cap`).
* Art. 14 n.º 1 a) counts capital «com direito a voto»; the voting capital is an input, since art. 10 n.º 6 strips
  the vote from small subscribers'/emigrants' shares during the lock-up (so the denominator may be smaller).
* Art. 6 n.º 3: proposals below the minimum are read as not «em condições de serem satisfeitas» (allocated 0);
  proposals above the maximum are reduced to it. The rateio of n.º 2 is an input factor.
* Judgment/external facts (worker status, foreign status under 15 n.º 1 a)-d), domination under art. 486 CSC) are
  `Bool` inputs.

## Left out
* Art. 14 n.º 1 c) and the unnumbered paragraph after it (nullity of parassocial voting agreements; inapplicability
  of voting clauses in holding companies), 14 n.º 2 (board may ask for information), 15 n.º 3 (written declaration),
  10 n.º 5 and 12 n.º 2 (nullity of voting/option agreements) are qualitative nullity rules; the nullity of
  transfers and promises during the lock-up (10 n.os 1, 3) is modelled as `reserveTransferValid`.

## Findings
None.
-/

namespace Law.Acts.DL_182_1991.P007

open Law

/-! ## Share counts (arts. 2, 3) -/

/-- Source: DL 182/1991 [corpo] art. 2 n.º 1 (vigor 1991-05-31). Existing shares sold in phase 1. -/
def phase1Sold : Nat := 12700000

/-- Source: DL 182/1991 [corpo] art. 2 n.º 1 (vigor 1991-05-31). New shares offered for subscription (capital increase). -/
def phase1New : Nat := 3700000

/-- Source: DL 182/1991 [corpo] art. 2 n.º 1 (vigor 1991-05-31). The single block of phase 1. -/
def blockShares : Nat := 16400000

/-- Source: DL 182/1991 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Shares sold in phase 2, reserved for workers,
small subscribers and emigrants. -/
def reserveShares : Nat := 4100000

/-- Total capital after the increase, derived from arts. 2 n.º 1 and 3 n.º 1 (block + reserve). -/
def totalShares : Nat := blockShares + reserveShares

/-- `s` shares are at most `p` % of the capital. -/
def withinPct (s p : Nat) : Prop := s * 100 ≤ p * totalShares

instance (s p : Nat) : Decidable (withinPct s p) := by unfold withinPct; infer_instance

theorem block_composition : phase1Sold + phase1New = blockShares := by decide

/-- Art. 2 n.º 2: the block is exactly 80 % of the capital. -/
theorem block_is_80_percent : blockShares * 100 = 80 * totalShares := by decide

/-- Art. 3 n.º 1: the reserve is exactly 20 % of the capital. -/
theorem reserve_is_20_percent : reserveShares * 100 = 20 * totalShares := by decide

/-- Shares sold by the State (both phases) equal the capital before the increase: the whole pre-existing capital
is reprivatized (art. 1 n.º 1). -/
theorem alienated_equals_pre_increase_capital :
    phase1Sold + reserveShares = totalShares - phase1New := by decide

/-! ## Phase 1 tender (art. 2) -/

/-- A bid in the phase-1 public tender. -/
structure Bid where
  /-- number of bidders presenting together (1 = individual) -/
  members : Nat
  /-- shares ordered -/
  ordered : Nat

/-- Source: DL 182/1991 [corpo] art. 2 n.º 3 (vigor 1991-05-31). A bid is admissible when it comes from one bidder
or a group and orders the whole block. -/
def bidAdmissible (b : Bid) : Bool := b.members ≥ 1 && b.ordered == blockShares

/-- Source: DL 182/1991 [corpo] art. 2 n.º 4 (vigor 1991-05-31). The winner must take up the reserve shares not
acquired by workers, small subscribers and emigrants, at the block unit price; returns (shares, total price). -/
def winnerTakeUp (reserveSold : Nat) (blockUnitPrice : Cents) : Nat × Cents :=
  let n := reserveShares - reserveSold
  (n, (n : Int) * blockUnitPrice)

/-! ## Phase 2 reserve (arts. 3, 6) -/

/-- Categories entitled to the reserve. -/
inductive ReserveBuyer | worker | smallSubscriber | emigrant
  deriving DecidableEq, Repr

/-- Source: DL 182/1991 [corpo] art. 3 n.º 2 (vigor 1900-01-01). A worker for the reserve is whoever qualifies under
art. 12 of Lei 11/90 (input). -/
def isWorker (qualifiesUnderLei11_90Art12 : Bool) : Bool := qualifiesUnderLei11_90Art12

/-- Source: DL 182/1991 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Source: DL 182/1991 [corpo] art. 6 n.º 2 (vigor 1900-01-01).
Source: DL 182/1991 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Allocation of a reserve proposal: below the RCM
minimum it cannot be satisfied; otherwise it is reduced to the maximum; for small subscribers and emigrants the
result is further scaled by the rateio (numerator/denominator, input; 1/1 if no rateio). -/
def allocate (b : ReserveBuyer) (requested minQ maxQ rateioNum rateioDen : Nat) : Nat :=
  if requested < minQ then 0
  else
    let capped := min requested maxQ
    match b with
    | .worker => capped
    | _ => if rateioDen = 0 then capped else capped * rateioNum / rateioDen

theorem allocate_le_max (b : ReserveBuyer) (r mn mx k : Nat) :
    allocate b r mn mx k k ≤ mx := by
  unfold allocate
  split
  · omega
  · cases b <;> simp only []
    all_goals first
      | omega
      | (split
         · omega
         · rename_i h
           have : min r mx * k / k = min r mx := Nat.mul_div_cancel _ (Nat.pos_of_ne_zero h)
           omega)

/-- Source: DL 182/1991 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The list of shareholders with ≥ 5 % must be
published within 15 days after the end of the reprivatization. -/
def shareholderListDeadline (endOfProcess : Date) : Date := endOfProcess.addDays 15

/-- Source: DL 182/1991 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Holders that must appear on the list: ≥ 5 % of the
capital. -/
def mustBeListed (held : Nat) : Bool := held * 100 ≥ 5 * totalShares

/-! ## Per-entity ceiling (art. 7) -/

/-- Source: DL 182/1991 [corpo] art. 7 (vigor 1900-01-01). No entity may acquire more than 80 % of the capital,
except through the take-up obligation of art. 2 n.º 4. -/
def holdingAllowed (held : Nat) (viaArt2n4TakeUp : Bool) : Bool :=
  viaArt2n4TakeUp || held * 100 ≤ 80 * totalShares

/-- A single winner of the whole block sits exactly at the 80 % ceiling, so any take-up under art. 2 n.º 4 needs
the exception. -/
theorem block_winner_at_ceiling :
    holdingAllowed blockShares false = true ∧ holdingAllowed (blockShares + 1) false = false := by decide

/-! ## Lock-ups (arts. 8, 10) -/

/-- Calendar addition of whole years. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: DL 182/1991 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Source: DL 182/1991 [corpo] art. 8 n.º 2 (vigor 1900-01-01).
Nested reading: shares equal to 51 % of the capital are locked 5 years, a further tranche up to two thirds is locked
3 years. Returns the lock-up length in years of the `k`-th block share (0-based, in the holder's ordering of locked
tranches), 0 if free. -/
def blockLockYears (k : Nat) : Nat :=
  if k * 100 < 51 * totalShares then 5
  else if k * 3 < 2 * totalShares then 3
  else 0

/-- Source: DL 182/1991 [corpo] art. 8 n.º 3 (vigor 1900-01-01). A block share (or a share allotted by reason of it,
which follows the same term) acquired at `acq` with lock `years` is disposable at `t` once the period has ended. -/
def blockShareDisposable (acq t : Date) (years : Nat) : Bool := decide (addYears acq years ≤ t)

/-- Source: DL 182/1991 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Intra-group transactions within the winning
group are exempt from the lock-up, unless afterwards the Portuguese members hold fewer shares than the foreign ones. -/
def intraGroupExempt (portugueseAfter foreignAfter : Nat) : Bool := !(portugueseAfter < foreignAfter)

/-- Under the cumulative reading of art. 8 n.os 1-2, the locked shares (2/3 + 51 % of the capital) would exceed the
whole block (80 %), so only the nested reading is possible. -/
theorem art8_cumulative_reading_impossible :
    ∀ a b : Nat, a * 3 ≥ 2 * totalShares → b * 100 ≥ 51 * totalShares → a + b > blockShares := by
  intro a b ha hb
  simp only [totalShares, blockShares, reserveShares] at *
  omega

/-- Under the nested reading, the two thirds fit in the block, so part of the block (≈ 13,3 % of the capital) is
never locked. -/
theorem two_thirds_fits_in_block : 2 * totalShares < 3 * blockShares := by decide

/-- Source: DL 182/1991 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Source: DL 182/1991 [corpo] art. 10 n.º 2 (vigor 1900-01-01).
Source: DL 182/1991 [corpo] art. 10 n.º 3 (vigor 1900-01-01). A transfer, encumbrance, promise or option on a
reserve share (or a share allotted by reason of it) is valid only if concluded once the one-year lock-up has ended. -/
def reserveTransferValid (acq concluded : Date) : Bool := decide (addYears acq 1 ≤ concluded)

/-- Source: DL 182/1991 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Source: DL 182/1991 [corpo] art. 10 n.º 6 (vigor 1900-01-01).
Voting on a reserve share at date `t`: workers vote only in person during the lock-up; small subscribers and
emigrants do not vote during it. -/
def reserveVoteAllowed (b : ReserveBuyer) (acq t : Date) (byProxy : Bool) : Bool :=
  if addYears acq 1 ≤ t then true
  else match b with
    | .worker => !byProxy
    | _ => false

/-! ## Foreign ceilings (arts. 12, 14, 15) -/

/-- Source: DL 182/1991 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Foreign ceiling in the reprivatization, in % of
the capital: 29 for the block, 6 for the reserve, 35 overall. -/
def foreignCapBlockPct : Nat := 29
/-- Source: DL 182/1991 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Reserve fraction of the foreign ceiling. -/
def foreignCapReservePct : Nat := 6
/-- Source: DL 182/1991 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Overall foreign ceiling. -/
def foreignCapPct : Nat := 35

/-- Source: DL 182/1991 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Foreign acquisitions are within art. 12. -/
def foreignAcquisitionOk (inBlock inReserve : Nat) : Bool :=
  decide (withinPct inBlock foreignCapBlockPct) && decide (withinPct inReserve foreignCapReservePct)

theorem foreign_split_consistent :
    foreignCapBlockPct + foreignCapReservePct = foreignCapPct ∧ foreignCapBlockPct ≤ 80 ∧ foreignCapReservePct ≤ 20 := by
  decide

/-- Source: DL 182/1991 [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). Registration ceiling for foreign entities, in
% of the voting capital: 29 after phase 1, 35 once phase 2 is carried out. -/
def foreignRegistrationCapPct (phase2Done : Bool) : Nat := if phase2Done then 35 else 29

/-- Source: DL 182/1991 [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). A registration is admissible if total foreign
holdings stay within the ceiling of the voting capital. -/
def foreignRegistrationOk (phase2Done : Bool) (foreignVoting votingCapital : Nat) : Bool :=
  foreignVoting * 100 ≤ foreignRegistrationCapPct phase2Done * votingCapital

/-- Source: DL 182/1991 [corpo] art. 14 n.º 1 b) (vigor 1900-01-01). During the art. 8 lock-ups (5 years at most
from acquisition), the Portuguese acquirers of the block must hold more capital than the foreign entities. -/
def portugueseMajorityOk (acq t : Date) (portuguese foreign : Nat) : Bool :=
  if addYears acq 5 ≤ t then true else decide (portuguese > foreign)

/-- Equal holdings: the intra-group transfer is exempt from the lock-up (art. 8 n.º 4) yet breaches art. 14 n.º 1 b). -/
theorem equality_exempt_from_lockup_but_breaches_14b (acq t : Date) (n : Nat) (h : t < addYears acq 5) :
    intraGroupExempt n n = true ∧ portugueseMajorityOk acq t n n = false := by
  unfold intraGroupExempt portugueseMajorityOk
  have : ¬ (addYears acq 5 ≤ t) := by
    intro h'; unfold LE.le LT.lt Date.instLE Date.instLT at *; simp only at *; omega
  simp [this]

/-- If the group holds the whole block and its foreign members respect the 29 % ceiling, the Portuguese members
hold at least 51 % of the capital, strictly more than the foreign members: the art. 8 n.º 4 proviso cannot trigger. -/
theorem group_portuguese_majority_under_29_cap (p f : Nat)
    (hblock : p + f = blockShares) (hcap : withinPct f foreignCapBlockPct) :
    p * 100 ≥ 51 * totalShares ∧ intraGroupExempt p f = true ∧ p > f := by
  simp only [withinPct, foreignCapBlockPct, totalShares, blockShares, reserveShares, intraGroupExempt] at *
  refine ⟨by omega, ?_, by omega⟩
  simp; omega

/-- Source: DL 182/1991 [corpo] art. 15 n.º 1 (vigor 1991-05-31). Foreign entity: foreign natural person, legal
person with main or effective seat abroad, company under foreign law, or Portuguese-seated company dominated
(art. 486 CSC) by one of those. -/
def isForeign (foreignNational seatAbroad foreignLaw dominatedByForeign : Bool) : Bool :=
  foreignNational || seatAbroad || foreignLaw || dominatedByForeign

/-- Source: DL 182/1991 [corpo] art. 15 n.º 2 (vigor 1991-05-31). Two entities count as one when one holds more than
50 % of the other's capital (simple or reciprocal participation, in milli-percent) or both are dominated by the same
shareholder. -/
def sameEntity (participationAinB participationBinA : Rate) (commonDominantShareholder : Bool) : Bool :=
  participationAinB > 50000 || participationBinA > 50000 || commonDominantShareholder

/-! ## General meeting (art. 17) -/

/-- Source: DL 182/1991 [corpo] art. 17 (vigor 1900-01-01). The board must convene the general meeting (to elect the
corporate bodies) within 30 days after the phase-1 operation. -/
def gmConveningDeadline (phase1Operation : Date) : Date := phase1Operation.addDays 30

end Law.Acts.DL_182_1991.P007
