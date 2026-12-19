import Law.Common

/-!
# DL 138-A/1991 (reprivatização da Sociedade Financeira Portuguesa - Banco de Investimento, S. A.),
# articles 2, 3, 4, 5, 6, 8, 9, 13

## Articles formalized
* 2 (tranches): reserved tranche (workers, small subscribers, emigrants) up to 10% of capital; public competitive
  auction up to 10% plus what the reserved tranche did not sell; block lot of at most 80%; the block buyers take the
  leftovers of the public auction at its base price (n.º 4).
* 3 (limits): per-entity cap of 3% of capital in the non-block tranches (n.º 5), reduction of satisfiable proposals
  to that cap (n.º 6), when a rateio is needed (n.º 2), the 15-day deadline to publish the shareholder list (n.º 7).
* 4 (block shares): five-year indisponibility except among block members (n.º 2), nullity of promise/option
  contracts concluded before its end (n.º 3), no proxy voting (n.º 4), nullity of voting agreements with holders of
  other categories of shares (n.º 5).
* 5 (special-price shares): one-year intransmissibility from acquisition (n.º 3) and nullity of future-sale
  contracts (n.º 4), fractioned payment by workers within that year (n.º 2), voting restrictions: workers lose only
  proxy voting (n.º 5), small subscribers and emigrants lose the vote (n.º 7); workers' voting agreements (n.º 6).
* 6 (foreign entities in the process): 33% aggregate cap and 3% cap outside the block (n.º 1); the three nullities
  of agreements concluded before the acquisition (n.º 2 a)-c)).
* 8 (after the process): 33% cap on registration of voting shares to foreign entities while foreign ownership is
  not freed by law, and the two voting-clause rules of n.º 1 b), c).
* 9 (foreign entity, same entity): the non-exhaustive list of n.º 1 and the aggregation rule of n.º 2.
* 13 (company bodies): convocation of the general meeting within 30 days of the sale, meeting at the earliest
  legally permitted date, statutory amendments within 90 days of the conclusion of the reprivatization.

## Modelling choices and readings
* Shares are counted as `Nat`; a cap "x% do capital" on a quantity `q` of shares is `100 * q ≤ x * capital`.
* Dates are `Law.Date`; the five-year (art. 4) and one-year (art. 5) periods end on the same calendar day of the
  later year (`⟨y + k, m, d⟩`), compared by `Date` order. Art. 4 n.º 2 does not say when the five years start; it is
  read as from the acquisition (as art. 5 n.º 3 says expressly for its one-year period).
* "antes de iniciado ou terminado o período" (4 n.º 3, 5 n.º 4) is read as "before the end of the period", which
  covers both contracts concluded before it starts and during it.
* Art. 6 n.º 1 second clause, "não podendo as acções adquiridas fora do bloco por aquelas entidades exceder 3%", is
  read collectively (all foreign entities together, `foreignCapsOk`). The individual reading is already implied by
  art. 3 n.º 5 (`individual_reading_implied_by_art3`), and the two readings differ (`art6_readings_differ`).
* Prices, minimum/maximum quantities and the rateio method are left to a Council of Ministers resolution (3 n.ºs 1-4,
  4 n.º 1, 5 n.º 1); they are parameters. The rateio is modelled only as the condition that triggers it.
* Judgment facts (whether an entity is a "trabalhador" under Lei 11/90 art. 12, domination under CSC art. 486,
  whether an agreement "ponha em causa o controlo maioritário das entidades portuguesas", whether the foreign
  ownership restriction is still in force) are `Bool` inputs; Lei 11/90 and CSC arts. 167, 486 were not read.
* Art. 9 n.º 2 is read as: a participation (simple or reciprocal) of one entity in the other above 50% of the
  latter's capital, in either direction, or common domination by one shareholder.

## Findings
None.

## Notes
* Art. 2 n.º 4 obliges block buyers to take the leftovers of the public auction, which could clash with the 3%
  foreign cap outside the block (6 n.º 1) if the obligation fell on foreign members. It does not: the 33% aggregate
  cap forces Portuguese entities to hold at least 47% of capital inside the 80% block
  (`portuguese_share_of_full_block`), so the leftovers (at most 20%, `leftover_le_twenty_pct`) can be taken by them.
* With every tranche at its maximum the tranches cover exactly the whole capital (`full_plan_covers_capital`), as
  art. 1 (sale of all the shares) requires; with lower reservations art. 2 alone does not allocate the rest.
* Block shares are locked five years, special-price shares one year (`special_lock_ends_before_block_lock`).
* DB text of art. 5 n.º 3 reads "ao abrido do n.º 1" (for "abrigo"); typo with no effect.
* The rules concern a single, long completed reprivatization (1991); they are encoded as written.

## Left out
Art. 8 n.º 2 and 9 n.º 3 (information requests and declarations, procedural); the content of the RCM.
-/

namespace Law.Acts.DL_138_A_1991.P007

open Law

/-! ## Article 2 -/

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The reserved tranche, the public auction and the
block lot are each within their cap: reserved ≤ 10%, public base ≤ 10% (n.º 2), block ≤ 80% (n.º 3) of capital. -/
structure Plan where
  capital : Nat
  reserved : Nat
  publicBase : Nat
  block : Nat

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Caps of the three tranches: 10%, 10% (n.º 2,
before the reserved leftovers are added) and 80% of the share capital. -/
def Plan.valid (p : Plan) : Prop :=
  100 * p.reserved ≤ 10 * p.capital ∧ 100 * p.publicBase ≤ 10 * p.capital ∧ 100 * p.block ≤ 80 * p.capital

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Shares sold in the reserved tranche given the
admissible demand `dR` (after the individual limits of art. 3). -/
def reservedSold (p : Plan) (dR : Nat) : Nat := min dR p.reserved

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Shares offered in the public auction: the public
base plus the reserved shares not acquired under n.º 1. -/
def publicOffered (p : Plan) (dR : Nat) : Nat := p.publicBase + (p.reserved - reservedSold p dR)

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Shares sold in the public auction given demand. -/
def publicSold (p : Plan) (dR dP : Nat) : Nat := min dP (publicOffered p dR)

/-- Source: DL 138-A/1991 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Leftovers of the public auction, which the block
buyers must acquire at the base price of the public auction. -/
def blockLeftover (p : Plan) (dR dP : Nat) : Nat := publicOffered p dR - publicSold p dR dP

/-- Every share of the reserved and public tranches ends up sold: to its tranche, to the public, or to the block
buyers under art. 2 n.º 4. -/
theorem nonblock_tranches_fully_sold (p : Plan) (dR dP : Nat) :
    reservedSold p dR + publicSold p dR dP + blockLeftover p dR dP = p.reserved + p.publicBase := by
  simp only [blockLeftover, publicSold, publicOffered, reservedSold]
  omega

/-- The block buyers' obligation of art. 2 n.º 4 never exceeds 20% of the capital. -/
theorem leftover_le_twenty_pct (p : Plan) (h : p.valid) (dR dP : Nat) :
    100 * blockLeftover p dR dP ≤ 20 * p.capital := by
  simp only [Plan.valid] at h
  simp only [blockLeftover, publicSold, publicOffered, reservedSold]
  omega

/-- A valid plan never offers more than the capital, and the plan with every tranche at its maximum covers exactly
the whole capital. -/
theorem full_plan_covers_capital (p : Plan) (h : p.valid) :
    100 * (p.reserved + p.publicBase + p.block) ≤ 100 * p.capital ∧
    (100 * p.reserved = 10 * p.capital → 100 * p.publicBase = 10 * p.capital →
      100 * p.block = 80 * p.capital → p.reserved + p.publicBase + p.block = p.capital) := by
  simp only [Plan.valid] at h
  constructor <;> omega

/-! ## Article 3 -/

/-- Source: DL 138-A/1991 [corpo] art. 3 n.º 5 (vigor 1991-04-30). No entity may acquire under n.ºs 1-3
(workers, small subscribers and emigrants, public) more than 3% of the capital. `acquired` is the total of the
entity, aggregating related entities per art. 9 n.º 2 (see `groupAcquired`). -/
def entityCapOk (capital acquired : Nat) : Prop := 100 * acquired ≤ 3 * capital

/-- Source: DL 138-A/1991 [corpo] art. 3 n.º 6 (vigor 1991-04-30). A satisfiable proposal above the 3% cap is
reduced to it (3% of the capital, rounded down to whole shares). -/
def reduceToCap (capital proposal : Nat) : Nat := min proposal (3 * capital / 100)

theorem reduceToCap_ok (capital proposal : Nat) : entityCapOk capital (reduceToCap capital proposal) := by
  simp only [entityCapOk, reduceToCap]
  have := Nat.div_mul_le_self (3 * capital) 100
  omega

/-- Source: DL 138-A/1991 [corpo] art. 3 n.º 2 (vigor 1991-04-30). A rateio by number of subscribers takes place
when the admissible proposals of small subscribers and emigrants exceed the shares available to them. -/
def rateioNeeded (proposals : List Nat) (available : Nat) : Bool := decide (available < proposals.sum)

/-- Source: DL 138-A/1991 [corpo] art. 3 n.º 7 (vigor 1991-04-30). Last day (day number) for the company to publish
the list of its shareholders: 15 days after the end of the reprivatization process. -/
def shareholderListDeadline (processEndDay : Nat) : Nat := processEndDay + 15

/-! ## Article 4 -/

/-- Source: DL 138-A/1991 [corpo] art. 4 n.º 2 (vigor 1900-01-01). End of the five-year indisponibility of block
shares (read as counted from the acquisition). -/
def blockLockEnd (acq : Date) : Date := ⟨acq.y + 5, acq.m, acq.d⟩

def inBlockLock (acq t : Date) : Bool := decide (t < blockLockEnd acq)

/-- Source: DL 138-A/1991 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A transfer of block shares at date `t` is allowed
if it is between shareholders of the block or the five-year period is over. -/
def blockTransferAllowed (acq t : Date) (betweenBlockMembers : Bool) : Bool :=
  betweenBlockMembers || !inBlockLock acq t

/-- Source: DL 138-A/1991 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A promise, option or similar contract for a future
sale of block shares is null if concluded before the end of the five years, unless between block shareholders. -/
def blockFutureSaleNull (acq contractDate : Date) (betweenBlockMembers : Bool) : Bool :=
  !betweenBlockMembers && inBlockLock acq contractDate

/-- Source: DL 138-A/1991 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The vote of block shares may be exercised by a
proxy only after the indisponibility period; in person it is always allowed. -/
def blockVoteAllowed (acq meeting : Date) (byProxy : Bool) : Bool := !byProxy || !inBlockLock acq meeting

/-- Source: DL 138-A/1991 [corpo] art. 4 n.º 5 (vigor 1900-01-01). An agreement by holders of block shares with
holders of other categories of shares to vote in a given way is null for meetings held during the period. -/
def blockVotingAgreementNull (acq meeting : Date) (counterpartyHoldsOtherCategory : Bool) : Bool :=
  counterpartyHoldsOtherCategory && inBlockLock acq meeting

/-! ## Article 5 -/

/-- Buyers at special price (art. 5 n.º 1). -/
inductive SpecialBuyer | worker | smallSubscriber | emigrant
  deriving DecidableEq, Repr

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 3 (vigor 1900-01-01). End of the one-year intransmissibility of shares
bought at special price, counted from the date of acquisition. -/
def specialLockEnd (acq : Date) : Date := ⟨acq.y + 1, acq.m, acq.d⟩

def inSpecialLock (acq t : Date) : Bool := decide (t < specialLockEnd acq)

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A charge on, or a business transferring (even with
future effect) special-price shares concluded at `t` is null if `t` is within the one-year period. -/
def specialTransferNull (acq t : Date) : Bool := inSpecialLock acq t

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 4 (vigor 1900-01-01). A promise, option or similar contract for the
future sale of those shares is null if concluded before the end of the one-year period. -/
def specialFutureSaleNull (acq contractDate : Date) : Bool := inSpecialLock acq contractDate

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A worker's fractioned payment schedule must
fall within the intransmissibility period (other conditions are left to the RCM). -/
def workerInstalmentsOk (acq lastInstalment : Date) : Bool := decide (lastInstalment ≤ specialLockEnd acq)

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Voting of special-price shares at a meeting:
workers may not vote through another person during the period (n.º 5); small subscribers and emigrants have no vote
at all during the period (n.º 7). -/
def specialVoteAllowed (b : SpecialBuyer) (acq meeting : Date) (byProxy : Bool) : Bool :=
  match b with
  | .worker => !byProxy || !inSpecialLock acq meeting
  | .smallSubscriber | .emigrant => !inSpecialLock acq meeting

/-- Source: DL 138-A/1991 [corpo] art. 5 n.º 6 (vigor 1900-01-01). An agreement by a worker holding such shares to
vote in a given way is null for general meetings held during the period. -/
def workerVotingAgreementNull (acq meeting : Date) : Bool := inSpecialLock acq meeting

/-- The special-price lock always ends before the block lock. -/
theorem special_lock_ends_before_block_lock (acq : Date) : specialLockEnd acq < blockLockEnd acq := by
  show (specialLockEnd acq).key < (blockLockEnd acq).key
  simp only [specialLockEnd, blockLockEnd, Date.key]
  omega

/-- Small subscribers and emigrants are restricted at least as much as workers: whenever they may vote, so may a
worker in the same position; in person during the period only the worker votes. -/
theorem worker_vote_weakest (b : SpecialBuyer) (acq meeting : Date) (byProxy : Bool) :
    specialVoteAllowed b acq meeting byProxy = true →
      specialVoteAllowed .worker acq meeting byProxy = true := by
  cases b <;> cases byProxy <;> simp [specialVoteAllowed]

/-! ## Article 6 -/

/-- Source: DL 138-A/1991 [corpo] art. 6 n.º 1 (vigor 1991-04-30). In the reprivatization, foreign entities together
may not acquire more than 33% of the capital, nor more than 3% outside the block (collective reading). -/
def foreignCapsOk (capital foreignTotal foreignOutsideBlock : Nat) : Prop :=
  100 * foreignTotal ≤ 33 * capital ∧ 100 * foreignOutsideBlock ≤ 3 * capital

/-- Individual reading of the 3% clause of art. 6 n.º 1: each foreign entity at most 3% outside the block. -/
def foreignOutsideIndividualOk (capital : Nat) (perEntity : List Nat) : Prop :=
  ∀ x ∈ perEntity, 100 * x ≤ 3 * capital

/-- The individual reading adds nothing to art. 3 n.º 5 (non-block purchases are exactly those of art. 3 n.ºs 1-3). -/
theorem individual_reading_implied_by_art3 (capital : Nat) (perEntity : List Nat)
    (h : ∀ x ∈ perEntity, entityCapOk capital x) : foreignOutsideIndividualOk capital perEntity := h

/-- The readings differ: two foreign entities at 2% each outside the block (capital 100) satisfy the individual
reading but not the collective one. -/
theorem art6_readings_differ :
    foreignOutsideIndividualOk 100 [2, 2] ∧ ¬ foreignCapsOk 100 4 [2, 2].sum := by
  refine ⟨?_, ?_⟩
  · intro x hx; simp at hx; omega
  · simp [foreignCapsOk]

/-- With the full 80% block, the foreign caps force Portuguese entities to hold at least 47% of the capital inside
the block, so the leftovers of art. 2 n.º 4 can always be taken by Portuguese block members. -/
theorem portuguese_share_of_full_block (capital block foreignInBlock foreignOut : Nat)
    (hb : 100 * block = 80 * capital) (hf : foreignInBlock ≤ block)
    (hc : foreignCapsOk capital (foreignInBlock + foreignOut) foreignOut) :
    47 * capital ≤ 100 * (block - foreignInBlock) := by
  simp only [foreignCapsOk] at hc
  omega

/-- Agreements of art. 6 n.º 2. -/
inductive PreAgreement
  /-- a) parassocial agreement; `mixed`: between Portuguese and foreign entities; `afterAcq`: meant to apply after the
  acquisition; `amongBlockBuyers`, `keepsPortugueseControl`: the exception. -/
  | parasocial (mixed afterAcq amongBlockBuyers keepsPortugueseControl : Bool)
  /-- b) undertaking to contribute the shares to be acquired to a company (ordinary or holding). -/
  | contribution
  /-- c) promise/option giving a foreign entity the right to acquire shares that go to Portuguese entities. -/
  | optionToForeign
  deriving DecidableEq, Repr

/-- Source: DL 138-A/1991 [corpo] art. 6 n.º 2 (vigor 1991-04-30). Nullity of the listed agreements when concluded
before the acquisition in the reprivatization process. -/
def preAgreementNull (concludedBeforeAcq : Bool) : PreAgreement → Bool
  | .parasocial mixed afterAcq amongBlock keepsCtl =>
      concludedBeforeAcq && mixed && afterAcq && !(amongBlock && keepsCtl)
  | .contribution => concludedBeforeAcq
  | .optionToForeign => concludedBeforeAcq

/-! ## Article 8 -/

/-- Source: DL 138-A/1991 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). While foreign acquisition is not freed by law,
a registration to a foreign entity is refused if foreign voting shares would exceed 33% of the voting capital. -/
def foreignRegistrationAllowed (restrictionInForce : Bool) (votingCapital foreignVotingAfter : Nat) : Bool :=
  !restrictionInForce || decide (100 * foreignVotingAfter ≤ 33 * votingCapital)

/-- Source: DL 138-A/1991 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). A parassocial agreement making the vote of
Portuguese-held shares depend on the will of foreign entities is null while the restriction is in force. -/
def foreignControlledVoteNull (restrictionInForce voteDependsOnForeign : Bool) : Bool :=
  restrictionInForce && voteDependsOnForeign

/-- Source: DL 138-A/1991 [corpo] art. 8 n.º 1 c) (vigor 1900-01-01). In a company holding shares of the bank in
which foreign entities participate, a clause subjecting the vote of those shares to anything other than the legal
majority does not apply while the restriction is in force. -/
def holdingVoteClauseApplies (restrictionInForce foreignParticipates requiresMoreThanLegalMajority : Bool) : Bool :=
  !(restrictionInForce && foreignParticipates && requiresMoreThanLegalMajority)

/-! ## Article 9 -/

/-- Kinds of entity relevant to art. 9 n.º 1. -/
inductive EntityKind
  /-- natural person -/
  | individual (foreignNationality : Bool)
  /-- legal person; `seatAbroad`: seat or principal domicile outside the territory -/
  | legalPerson (seatAbroad portugueseNationality : Bool)
  /-- company or similar entity constituted under foreign law -/
  | foreignLawCompany
  /-- company seated in Portugal; `dominatedByForeign`: dominated (CSC art. 486) by an entity of a)-c) -/
  | portugueseCompany (dominatedByForeign : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 138-A/1991 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Foreign entity. The list is non-exhaustive
("nomeadamente"): `otherwiseForeign` captures any other case so qualified. -/
def isForeign (otherwiseForeign : Bool) : EntityKind → Bool
  | .individual f => f || otherwiseForeign
  | .legalPerson abroad pt => (abroad && !pt) || otherwiseForeign
  | .foreignLawCompany => true
  | .portugueseCompany dom => dom || otherwiseForeign

/-- Source: DL 138-A/1991 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Two entities count as one if one holds (simple or
reciprocal participation) more than 50% of the other's capital, or both are dominated by the same shareholder. -/
def sameEntity (aInB capB bInA capA : Nat) (commonDominator : Bool) : Bool :=
  decide (capB < 2 * aInB) || decide (capA < 2 * bInA) || commonDominator

/-- Source: DL 138-A/1991 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Acquisitions of a group of entities counted as
one, to be tested against the caps of arts. 3 n.º 5 and 6 n.º 1. -/
def groupAcquired (members : List Nat) : Nat := members.sum

/-! ## Article 13 -/

/-- Source: DL 138-A/1991 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Last day (day number) to convene the general
meeting that elects the company bodies: 30 days after the sale of the shares. -/
def gaConvocationDeadline (saleDay : Nat) : Nat := saleDay + 30

/-- Source: DL 138-A/1991 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The meeting is held at the earliest date the law
permits after the convocation; `minNotice` (days) is outside this act. -/
def gaMeetingDay (convocationDay minNotice : Nat) : Nat := convocationDay + minNotice

/-- Source: DL 138-A/1991 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Last day for the statutory amendments: 90 days
after the conclusion of the reprivatization. -/
def statuteAdaptationDeadline (conclusionDay : Nat) : Nat := conclusionDay + 90

end Law.Acts.DL_138_A_1991.P007
