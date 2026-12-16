import Law.Common

/-!
# DL 260/1990 (second-phase reprivatization of Companhia de Seguros Tranquilidade) — batch 007:
arts. 1, 2, 4, 5, 6, 7, 8, 11, 12

Formalized (all nine articles; nothing is triaged):
* art. 1: the stake approved for sale, 51 % of the share capital.
* art. 2: the reserved lots (at least 15 % of the shares sold for workers / small subscribers / emigrants; up to 40 %
  of the type-B shares sold under DL 108/89 for type-B holders), routing of the rest and of the unsold reserved shares
  to the public offer, the 10 % per-person cap on n.º 1 and n.º 3 acquisitions (excess null), the foreign limit by
  reference to art. 8 n.º 1 b), and the record date for type-B holders (eight days after the art. 10 resolution).
* art. 4: n.º 3 (workers' instalments within the lock-up period), n.º 4 (auction bids against the base price), n.º 5
  (type-B price = average public-offer price less 5 %, proposals satisfied if the offered price is not lower).
* art. 5: the 5 % cliff between a new offer (n.º 1 a)) and State retention up to 30 % (n.º 1 b)), the reduction of
  proposals with type-B lots reduced first, and the later sale of the retained stake (n.º 2).
* art. 6: one-year lock-up for n.º 1 acquisitions, the voting suspension (small subscribers, emigrants), the proxy ban
  (workers), nullity of workers' voting agreements.
* art. 7: non-transferability of the type-B acquisition right, five-year lock-up of type-B acquisitions above 0,5 % of
  the capital (inter vivos only), proxy ban and nullity of voting agreements.
* art. 8: the 30 % foreign cap on voting shares, the ban on conversion to bearer shares, nullity (including acts by
  Portuguese entities on behalf of foreign ones) and standing to have it declared.
* art. 11: the two-year no-trading period of DL 108/89 art. 6 n.º 2 reduced to one year.
* art. 12: the 60-day deadline to adapt the statutes after the reprivatization is concluded.

Modelling choices and readings:
* Shares and capital are counted in shares (`Nat`); percentages are milli-percent (`full = 100000`), compared by
  cross-multiplication, so no rounding is introduced.
* art. 2 n.º 2: the 40 % is of the shares sold under DL 108/89 (the type-B shares), not of the 51 % stake; that base is
  an input. That the two reserved lots come out of the shares being sold (`lot1 + lot2 ≤ sold`) is implicit, not in
  the text; `art2_lots_fit` shows it always holds when the minimum n.º 1 lot is used and the State held at most the
  part of the capital not already sold as type-B shares.
* art. 2 n.º 4: only n.º 1 and n.º 3 acquisitions count; shares bought under n.º 2 are outside the cap
  (`art2_cap_ignores_typeB_lot`). This is the text's choice (n.º 2 is bounded by art. 3 n.º 3), not a finding.
* art. 2 n.º 6 (who is a worker, by reference to Lei 11/90 art. 12) is an input Bool.
* art. 4 n.º 3: "ao longo do período de intransmissibilidade" is read as: every instalment falls due no later than
  the end of the one-year lock-up of art. 6 n.º 1. n.º 4: a bid below the base price is read as inadmissible.
* art. 4 n.º 5 refers to "a oferta pública de venda a que se refere o n.º 4 do artigo 3.º"; art. 3 n.º 4 (read from the
  DB) describes it as a "leilão competitivo" and art. 2 n.º 3 as an "oferta pública de transacção". Same operation
  under three names; a note, not a finding.
* "um ano" / "cinco anos" are calendar years (`addYears`, 29 February clamped); the period runs while
  `t < acquisition + k years`.
* art. 5 n.º 1 b): "aumentar até ao limite máximo de 30 % a participação do Estado" is read as: the State may keep a
  number of shares up to 30 % of the capital; when it keeps more than the remainder, accepted proposals are reduced by
  the difference, type-B allocations first, the other lots not below their minimum (the minimum is an input).
  `art5_remainder_above_cap` shows that if the remainder exceeds 30 % of the capital, neither alínea disposes of all of
  it: n.º 1 is permissive ("poderá") and the shares simply stay with the State, so this is recorded as a note.
* art. 7 n.º 2: "as acções ... quando excederem 0,5 % do capital social" can mean the whole holding is locked once
  it exceeds 0,5 % (`Art7Reading.whole`) or only the part above 0,5 % (`Art7Reading.excess`). Both are encoded;
  `art7_readings_differ` gives the case. The 0,5 % allowance is floored to whole shares under the excess reading.
* art. 8 n.º 1: whether the foreign limit is still in force ("enquanto não for ilimitada, por força de disposição
  legal") is an input Bool. n.º 2 (board may ask for information) carries no decidable condition and is not encoded.
* art. 11: the DL 108/89 period, read from the DB (DL 108/1989 [decreto] art. 6 n.º 2), is "dois anos"; it is defined
  locally with its own source line.
* art. 12: "no prazo máximo de 60 dias" = calendar days from the conclusion date (an input).

Findings: none.

Left out: art. 4 n.º 1 and n.º 2 (prices left to the Council of Ministers' weighting), art. 8 n.º 2.
-/

namespace Law.Acts.DL_260_1990.P007

open Law

/-- 100 % in milli-percent. -/
def full : Nat := 100000

/-- `k` calendar years after `t`; 29 February becomes 28 February in a common year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## Art. 1 -/

/-- Source: DL 260/1990 [corpo] art. 1 (vigor 1900-01-01). Stake of the State approved for sale: 51 % of the capital. -/
def stakeSoldPct : Nat := 51000

/-- The number of shares `sold` is the art. 1 stake of a capital of `cap` shares. -/
def isStake (cap sold : Nat) : Prop := sold * full = cap * stakeSoldPct

/-! ## Art. 2 -/

/-- Source: DL 260/1990 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Minimum lot for workers, small subscribers and emigrants: 15 % of the shares sold. -/
def lot1MinPct : Nat := 15000

/-- Source: DL 260/1990 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Maximum lot for type-B holders: 40 % of the shares sold under DL 108/89. -/
def lot2MaxPct : Nat := 40000

/-- Source: DL 260/1990 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Source: DL 260/1990 [corpo] art. 2 n.º 2 (vigor 1900-01-01).
Validity of the two reserved lots: `lot1 ≥ 15 %` of `sold`, `lot2 ≤ 40 %` of `typeBSold`, both out of `sold`. -/
def lotsValid (sold typeBSold lot1 lot2 : Nat) : Bool :=
  sold * lot1MinPct ≤ lot1 * full && lot2 * full ≤ typeBSold * lot2MaxPct && lot1 + lot2 ≤ sold

/-- Source: DL 260/1990 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Shares going to the public stock-exchange offer: the
unreserved shares plus the reserved shares not taken (`taken1`, `taken2`). -/
def publicOfferShares (sold lot1 lot2 taken1 taken2 : Nat) : Nat :=
  (sold - lot1 - lot2) + (lot1 - taken1) + (lot2 - taken2)

/-- Every share of the stake is either taken in a reserved lot or offered on the exchange. -/
theorem art2_all_shares_routed (sold lot1 lot2 taken1 taken2 : Nat)
    (h : lot1 + lot2 ≤ sold) (h1 : taken1 ≤ lot1) (h2 : taken2 ≤ lot2) :
    taken1 + taken2 + publicOfferShares sold lot1 lot2 taken1 taken2 = sold := by
  unfold publicOfferShares; omega

/-- With the minimum n.º 1 lot (15 % of the stake, rounded up to whole shares) and the largest n.º 2 lot, both lots fit
in the 51 % stake whenever the type-B shares and the stake together do not exceed the capital. -/
theorem art2_lots_fit (cap sold typeBSold lot1 lot2 : Nat) (hs : isStake cap sold) (hb : typeBSold + sold ≤ cap)
    (hl1 : lot1 * full < sold * lot1MinPct + full) (hl2 : lot2 * full ≤ typeBSold * lot2MaxPct) :
    lot1 + lot2 ≤ sold := by
  unfold isStake full stakeSoldPct lot1MinPct lot2MaxPct at *; omega

/-- Source: DL 260/1990 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Per-person cap on n.º 1 and n.º 3 acquisitions: 10 % of the capital. -/
def personCapPct : Nat := 10000

/-- Source: DL 260/1990 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Valid part of what one person acquires under n.º 1 and
n.º 3 (`acqN1N3`); n.º 2 acquisitions do not count. -/
def validAcquired (cap acqN1N3 : Nat) : Nat := min acqN1N3 (cap * personCapPct / full)

/-- Source: DL 260/1990 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Acquisitions beyond the cap are null. -/
def nullAcquired (cap acqN1N3 : Nat) : Nat := acqN1N3 - validAcquired cap acqN1N3

theorem art2_valid_within_cap (cap a : Nat) : validAcquired cap a * full ≤ cap * personCapPct := by
  unfold validAcquired full personCapPct; omega

/-- A type-B holder can hold more than 10 % of the capital in total out of this sale, because n.º 2 acquisitions are
outside the n.º 4 cap: 10 % through n.º 3 plus a type-B allocation. -/
theorem art2_cap_ignores_typeB_lot :
    ∃ cap acqN1N3 acqN2, nullAcquired cap acqN1N3 = 0 ∧
      (validAcquired cap acqN1N3 + acqN2) * full > cap * personCapPct :=
  ⟨1000, 100, 50, by decide, by decide⟩

/-- Source: DL 260/1990 [corpo] art. 2 n.º 7 (vigor 1900-01-01). Record date of type-B holders: eight days after the
publication of the art. 10 resolution. -/
def typeBRecordDate (resolutionPublished : Date) : Date := resolutionPublished.addDays 8

/-- Source: DL 260/1990 [corpo] art. 2 n.º 6 (vigor 1900-01-01). Who may buy from the n.º 1 lot: workers in the sense of
Lei 11/90 art. 12 (an input), small subscribers and emigrants (the latter "eventualmente", i.e. if the resolution opens
the lot to them, an input). -/
def eligibleLot1 (isWorker isSmallSubscriber isEmigrant emigrantsAdmitted : Bool) : Bool :=
  isWorker || isSmallSubscriber || (isEmigrant && emigrantsAdmitted)

/-! ## Art. 8 (used by art. 2 n.º 5) -/

/-- Source: DL 260/1990 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Foreign cap on voting shares: 30 % of the capital. -/
def foreignCapPct : Nat := 30000

/-- Source: DL 260/1990 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Source: DL 260/1990 [corpo] art. 8 n.º 3 (vigor 1900-01-01).
Who counts for the foreign limit: foreign entities, entities with a foreign majority of capital or votes, and
Portuguese entities acting in their own name on their account. -/
def countsAsForeign (foreign foreignMajority onBehalfOfForeign : Bool) : Bool :=
  foreign || foreignMajority || onBehalfOfForeign

/-- Source: DL 260/1990 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Source: DL 260/1990 [corpo] art. 2 n.º 5 (vigor 1900-01-01).
Whether registering `newVoting` voting shares to a counted entity is allowed, given `foreignVoting` already registered
to the set of those entities, while the limit is in force. -/
def foreignRegistrationAllowed (limitInForce counted : Bool) (cap foreignVoting newVoting : Nat) : Bool :=
  !limitInForce || !counted || (foreignVoting + newVoting) * full ≤ cap * foreignCapPct

/-- Source: DL 260/1990 [corpo] art. 8 n.º 3 (vigor 1900-01-01). A deal in breach of n.º 1 b) is null. -/
def art8DealNull (limitInForce counted : Bool) (cap foreignVoting newVoting : Nat) : Bool :=
  !foreignRegistrationAllowed limitInForce counted cap foreignVoting newVoting

/-- Source: DL 260/1990 [corpo] art. 8 n.º 1 a) (vigor 1900-01-01). Conversion into bearer shares is barred while the
limit is in force. -/
def bearerConversionAllowed (limitInForce : Bool) : Bool := !limitInForce

inductive Party | ministerioPublico | company | otherInterested | uninterested
  deriving DecidableEq, Repr

/-- Source: DL 260/1990 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Who may have the nullity declared: the Ministério
Público, or any interested party including the company. -/
def mayInvokeNullity : Party → Bool
  | .uninterested => false
  | _ => true

/-! ## Art. 4 -/

/-- Source: DL 260/1990 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Type-B price discount: 5 % below the average public-offer price. -/
def typeBDiscountPct : Nat := 5000

/-- Source: DL 260/1990 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Type-B price × 100000, exact (`avg` in cents). -/
def typeBPriceScaled (avg : Nat) : Nat := avg * (full - typeBDiscountPct)

/-- Source: DL 260/1990 [corpo] art. 4 n.º 5 (vigor 1900-01-01). A type-B proposal (offering at most `offered`, art. 3
n.º 3) is satisfied iff the offered price is not lower than the fixed price. -/
def typeBProposalSatisfied (avg offered : Nat) : Bool := typeBPriceScaled avg ≤ offered * full

theorem art4_offer_at_average_satisfied (avg offered : Nat) (h : avg ≤ offered) :
    typeBProposalSatisfied avg offered = true := by
  unfold typeBProposalSatisfied typeBPriceScaled full typeBDiscountPct
  simp only [decide_eq_true_eq]; omega

theorem art4_satisfied_monotone (avg o o' : Nat) (h : o ≤ o') :
    typeBProposalSatisfied avg o = true → typeBProposalSatisfied avg o' = true := by
  unfold typeBProposalSatisfied typeBPriceScaled full typeBDiscountPct
  simp only [decide_eq_true_eq]; omega

/-- Source: DL 260/1990 [corpo] art. 4 n.º 4 (vigor 1900-01-01). An auction bid is admissible if not below the base price. -/
def auctionBidAdmissible (basePrice bid : Nat) : Bool := basePrice ≤ bid

/-! ## Art. 6 -/

/-- Source: DL 260/1990 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Lock-up of n.º 1 acquisitions: one year. -/
def art6LockYears : Nat := 1

/-- Source: DL 260/1990 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Whether `t` falls in the lock-up after acquisition `acq`. -/
def art6InLock (acq t : Date) : Bool := decide (t < addYears acq art6LockYears)

/-- Source: DL 260/1990 [corpo] art. 6 n.º 1 (vigor 1900-01-01). An encumbrance or transfer (even with future effect)
of n.º 1 shares concluded at `t` is null if within the lock-up. -/
def art6DealNull (acq t : Date) : Bool := art6InLock acq t

inductive N1Acquirer | worker | smallSubscriber | emigrant
  deriving DecidableEq, Repr

/-- Source: DL 260/1990 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Source: DL 260/1990 [corpo] art. 6 n.º 3 (vigor 1900-01-01).
Whether n.º 1 shares may be voted at a meeting on `t`: small subscribers and emigrants not at all during the
lock-up; workers not by proxy during the lock-up. -/
def art6MayVote (who : N1Acquirer) (acq t : Date) (byProxy : Bool) : Bool :=
  match who with
  | .worker => !(art6InLock acq t && byProxy)
  | _ => !art6InLock acq t

/-- Source: DL 260/1990 [corpo] art. 6 n.º 4 (vigor 1900-01-01). A worker's agreement to vote in a given way at a
meeting held on `meeting` is null if the meeting falls in the lock-up. -/
def art6VotingAgreementNull (who : N1Acquirer) (acq meeting : Date) : Bool :=
  who == .worker && art6InLock acq meeting

/-- Source: DL 260/1990 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Workers' instalments are admissible if each falls due
no later than the end of the art. 6 n.º 1 lock-up. -/
def workerInstalmentsOk (acq : Date) (dueDates : List Date) : Bool :=
  dueDates.all fun d => decide (d ≤ addYears acq art6LockYears)

/-! ## Art. 7 -/

/-- Source: DL 260/1990 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Any transfer of the type-B acquisition right is null. -/
def art7RightTransferNull (isTransferOfRight : Bool) : Bool := isTransferOfRight

/-- Source: DL 260/1990 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Lock-up of large type-B acquisitions: five years. -/
def art7LockYears : Nat := 5

/-- Source: DL 260/1990 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Threshold: 0,5 % of the capital. -/
def art7ThresholdPct : Nat := 500

def art7InLock (acq t : Date) : Bool := decide (t < addYears acq art7LockYears)

inductive Art7Reading | whole | excess
  deriving DecidableEq, Repr

/-- Source: DL 260/1990 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Locked shares out of `acquired` n.º 2 shares, under
each reading of "quando excederem 0,5 % do capital social". -/
def art7Locked (r : Art7Reading) (cap acquired : Nat) : Nat :=
  if cap * art7ThresholdPct < acquired * full then
    match r with
    | .whole => acquired
    | .excess => acquired - cap * art7ThresholdPct / full
  else 0

/-- Source: DL 260/1990 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Whether `n` of the `acquired` shares may be encumbered or
disposed of at `t`: always mortis causa or after five years; otherwise only out of the free shares. -/
def art7MayDispose (r : Art7Reading) (cap acquired : Nat) (acq t : Date) (interVivos : Bool) (n : Nat) : Bool :=
  !interVivos || !art7InLock acq t || decide (n ≤ acquired - art7Locked r cap acquired)

/-- Source: DL 260/1990 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Source: DL 260/1990 [corpo] art. 7 n.º 4 (vigor 1900-01-01).
Votes attached to locked shares may not be cast by a representative during the five years, and agreements binding
their votes at meetings within that period are null. -/
def art7MayVoteByProxy (r : Art7Reading) (cap acquired : Nat) (acq t : Date) (sharesVoted : Nat) : Bool :=
  !art7InLock acq t || decide (sharesVoted ≤ acquired - art7Locked r cap acquired)

def art7VotingAgreementNull (r : Art7Reading) (cap acquired : Nat) (acq meeting : Date) : Bool :=
  art7InLock acq meeting && decide (0 < art7Locked r cap acquired)

/-- The two readings of art. 7 n.º 2 differ on any holding above 0,5 %: 600 shares out of 100 000 (0,6 %) are
all locked on one reading, only 100 on the other. -/
theorem art7_readings_differ :
    art7Locked .whole 100000 600 = 600 ∧ art7Locked .excess 100000 600 = 100 := by decide

/-- Both readings agree at or below the threshold (nothing is locked). -/
theorem art7_readings_agree_below (cap a : Nat) (h : a * full ≤ cap * art7ThresholdPct) :
    art7Locked .whole cap a = 0 ∧ art7Locked .excess cap a = 0 := by
  unfold art7Locked; simp [show ¬ (cap * art7ThresholdPct < a * full) by omega]

/-! ## Art. 5 -/

/-- Source: DL 260/1990 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Cliff between the two options: 5 % of the capital. -/
def art5CliffPct : Nat := 5000

/-- Source: DL 260/1990 [corpo] art. 5 n.º 1 b) (vigor 1900-01-01). Maximum State participation: 30 % of the capital. -/
def stateMaxPct : Nat := 30000

inductive Art5Option | newOffer | stateRetains
  deriving DecidableEq, Repr

/-- Source: DL 260/1990 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Which option the Government may use when `remainder`
shares are left unsold (none if all were sold). -/
def art5Option (cap remainder : Nat) : Option Art5Option :=
  if remainder = 0 then none
  else if remainder * full < cap * art5CliffPct then some .newOffer
  else some .stateRetains

/-- Source: DL 260/1990 [corpo] art. 5 n.º 1 b) (vigor 1900-01-01). The State may keep `retained` shares only up to 30 %
of the capital. -/
def stateRetentionAllowed (cap retained : Nat) : Bool := retained * full ≤ cap * stateMaxPct

/-- Source: DL 260/1990 [corpo] art. 5 n.º 1 b) (vigor 1900-01-01). Reduction of accepted proposals when the State keeps
more than the remainder: first from the type-B allocations, then from the other lots down to their minimum.
Returns `(cut from type-B, cut from others)`, or `none` if the minimum lots would be breached. -/
def proposalReduction (remainder retained typeBAllocated othersAllocated othersMin : Nat) : Option (Nat × Nat) :=
  let cut := retained - remainder
  let fromB := min cut typeBAllocated
  let rest := cut - fromB
  if rest ≤ othersAllocated - othersMin then some (fromB, rest) else none

/-- Source: DL 260/1990 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Shares retained under n.º 1 b) may be sold at any
time, wholly or partly, but only by public offer on the stock exchange. -/
def retainedSaleAllowed (retained n : Nat) (byPublicExchangeOffer : Bool) : Bool :=
  byPublicExchangeOffer && n ≤ retained

/-- The 5 % cliff: one share either side of the threshold switches the available option. -/
theorem art5_cliff : art5Option 100000 4999 = some .newOffer ∧ art5Option 100000 5000 = some .stateRetains := by
  decide

/-- If more than 30 % of the capital is left unsold, n.º 1 b) cannot absorb it (the State may keep at most 30 %) and
n.º 1 a) is not available: part of the remainder has no route under art. 5 n.º 1. -/
theorem art5_remainder_above_cap (cap remainder retained : Nat) (h : cap * stateMaxPct < remainder * full)
    (hr : stateRetentionAllowed cap retained = true) :
    art5Option cap remainder = some .stateRetains ∧ retained < remainder := by
  unfold stateRetentionAllowed at hr
  simp only [decide_eq_true_eq] at hr
  unfold art5Option
  unfold stateMaxPct full art5CliffPct at *
  refine ⟨?_, by omega⟩
  rw [if_neg (by omega), if_neg (by omega)]

/-- The type-B lot is cut first: others are touched only once the type-B allocations are exhausted. -/
theorem art5_typeB_cut_first (rem ret b o m fb r : Nat)
    (h : proposalReduction rem ret b o m = some (fb, r)) (hr : 0 < r) : fb = b := by
  unfold proposalReduction at h
  simp only at h
  split at h
  · simp only [Option.some.injEq, Prod.mk.injEq] at h; omega
  · simp at h

/-! ## Art. 11 -/

/-- Source: DL 108/1989 [decreto] art. 6 n.º 2 (vigor 1989-04-13). Original no-trading period for type-B shares acquired
under its n.º 1 a) and b): two years. -/
def dl108LockYearsOriginal : Nat := 2

/-- Source: DL 260/1990 [corpo] art. 11 (vigor 1900-01-01). That period is reduced to one year. -/
def dl108LockYears : Nat := 1

/-- Source: DL 260/1990 [corpo] art. 11 (vigor 1900-01-01). Whether type-B shares acquired on `acq` under DL 108/89
art. 6 n.º 1 a) or b) may be traded on `t`. -/
def dl108MayTrade (acq t : Date) : Bool := decide (addYears acq dl108LockYears ≤ t)

theorem art11_shortens : dl108LockYears < dl108LockYearsOriginal := by decide

/-! ## Art. 12 -/

/-- Source: DL 260/1990 [corpo] art. 12 (vigor 1900-01-01). Deadline to adapt the statutes: 60 days after the conclusion. -/
def statutesDeadline (concluded : Date) : Date := concluded.addDays 60

/-- Source: DL 260/1990 [corpo] art. 12 (vigor 1900-01-01). Compliance with the 60-day deadline. -/
def statutesAdaptedInTime (concluded adapted : Date) : Bool := decide (adapted ≤ statutesDeadline concluded)

end Law.Acts.DL_260_1990.P007
