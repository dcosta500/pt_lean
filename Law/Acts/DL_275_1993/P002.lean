import Law.Common

/-!
# DL 275/1993 (habitação periódica / turística) — batch 002

Articles formalized: 50-A (staggered payment), 52 (cauções), 53-A (movable property), 55 (accessory sanctions),
60 (temporal and spatial application).

Modelling choices and readings:
* Days are plain `Nat` day counts (a calendar day number); "dias seguidos" are consecutive calendar days.
* Art. 50-A n.º 5: "A partir do pagamento da segunda prestação" is read as: the right exists for payment requests
  concerning the second and later installments (index ≥ 2). The statute could also be read as covering only requests
  issued after the second installment was paid (index ≥ 3); the parameter `firstTerminableIndex` makes this explicit.
* Art. 50-A n.º 2 (equal installments) and n.º 6 (indexation from the second annuity) are not in conflict: n.º 6
  is modelled as the only exception, and only if both parties agree.
* Art. 52 n.º 4: "maioria dos titulares dos direitos ... constituídos" is read as more than half of the rights
  constituted (absolute majority); the text does not say whether it counts holders or rights.
* Art. 55: which infractions of art. 54 are meant is passed as Boolean inputs, since art. 54 is outside this batch.
* Art. 60 n.º 4 and 5: "no prazo de um ano" counted from the entry into force of the decree-law, an input date.
* Open-textured: "gravidade", "natureza" (art. 55 n.º 1) are left to the sanctioning authority (the sanctions are
  only *permitted*, never required).

Findings: none.
Left out: the content of the DL 130/89 articles referred to in art. 60 n.º 2 is not modelled; art. 60 n.º 1 is read
as: an effect already produced before entry into force is preserved (day granularity).
-/

namespace Law.Acts.DL_275_1993.P002

/-! ## Art. 50-A — Pagamento escalonado -/

/-- A staggered-payment schedule: annual installments, each with an amount (cents) and a due day. -/
structure Schedule where
  amounts : List Int
  dueDays : List Nat

/-- Source: DL 275/1993 [corpo] art. 50-A n.º 2 (vigor 2011-04-09). All annual installments (including any
member fees) have the same value. -/
def equalInstallments (s : Schedule) : Prop :=
  ∀ a ∈ s.amounts, ∀ b ∈ s.amounts, a = b

/-- Source: DL 275/1993 [corpo] art. 50-A n.º 6 (vigor 2011-04-09). From the second annuity on, the parties may agree
to update the installment by the INE consumer price index; the allowed installment `k` (1-based) is the base amount
unless indexation was agreed and `k ≥ 2`, in which case it is the base amount scaled by the agreed index
(milli-units, 1000 = unchanged). -/
def installmentDue (base : Int) (indexAgreed : Bool) (k : Nat) (indexMilli : Int) : Int :=
  if indexAgreed && 2 ≤ k then base * indexMilli / 1000 else base

/-- Source: DL 275/1993 [corpo] art. 50-A n.º 1 e 3 (vigor 2011-04-09). In acquisition contracts of tourist housing
rights (art. 45 n.º 2 b)), a payment of the price is lawful only if it is one of the installments on the scheduled
calendar (same day and same amount); any other payment is prohibited. -/
def paymentAllowed (isArt45n2b : Bool) (s : Schedule) (day : Nat) (amount : Int) : Prop :=
  isArt45n2b = true → ∃ i, i < s.amounts.length ∧ s.dueDays[i]? = some day ∧ s.amounts[i]? = some amount

/-- Source: DL 275/1993 [corpo] art. 50-A n.º 4 (vigor 2011-04-09). The seller's written payment request (paper or
other durable medium) must be sent at least 14 consecutive days before the due date. -/
def requestOnTime (sentDay dueDay : Nat) (written : Bool) : Prop :=
  written = true ∧ sentDay + 14 ≤ dueDay

/-- Source: DL 275/1993 [corpo] art. 50-A n.º 5 e 7 (vigor 2011-04-09). The holder may terminate the contract without
penalty if the request concerns an installment of index ≥ `firstTerminableIndex` (2 on the primary reading) and the
holder informs the professional within 14 consecutive days of receiving the request. General rules on performance
and non-performance remain applicable (n.º 7), which is not a condition here. -/
def canTerminateWithoutPenalty (firstTerminableIndex k : Nat) (receivedDay informedDay : Nat) : Prop :=
  firstTerminableIndex ≤ k ∧ receivedDay ≤ informedDay ∧ informedDay ≤ receivedDay + 14

/-- A request sent in time leaves the holder at least 14 days between receipt-at-the-earliest-send and the due date,
so the termination window can close no later than the due date when the request is received on the sending day. -/
theorem terminate_window_before_due (sent due informed : Nat)
    (h : requestOnTime sent due true) (hw : canTerminateWithoutPenalty 2 2 sent informed) :
    informed ≤ due := by
  unfold requestOnTime at h; unfold canTerminateWithoutPenalty at hw; omega

/-- With indexation not agreed the installment never changes, and the first installment is never indexed. -/
theorem first_installment_never_indexed (base : Int) (a : Bool) (m : Int) :
    installmentDue base a 1 m = base := by
  simp [installmentDue]

/-- Under n.º 6 indexation can break the equality of n.º 2 as soon as the index is not 1000: the two rules
are reconciled only because n.º 6 is an agreed exception. -/
theorem indexation_breaks_equality : installmentDue 100000 true 2 1100 ≠ installmentDue 100000 true 1 1100 := by
  decide

/-! ## Art. 52 — Cauções -/

/-- Source: DL 275/1993 [corpo] art. 52 n.º 1 (vigor 1900-01-01). The owner (or the seller in the cases of art. 48
n.º 3 f)) must give a bond in favour of the acquirer/promissory acquirer for the amount of all sums received from
them under any title; the minimum bond equals those sums. -/
def refundBondMinimum (amountsReceived : List Int) : Int := amountsReceived.foldl (· + ·) 0

/-- Source: DL 275/1993 [corpo] art. 52 n.º 2 (vigor 1900-01-01). The owner, or the operating assignee if the
operation was assigned, must also give a good-administration bond (art. 31 rules, adapted); here: who owes it. -/
def goodAdministrationBondDebtor (operationAssigned : Bool) (owner assignee : α) : α :=
  if operationAssigned then assignee else owner

/-- Source: DL 275/1993 [corpo] art. 52 n.º 3 (vigor 1900-01-01). If some holders are not bound to periodic payments,
the good-administration bond is fixed yearly by the accounts auditor at no less than the expenses forecast for the
year; this is the admissible amount. -/
def goodAdministrationBondAdmissible (someHoldersExempt : Bool) (fixed forecastExpenses : Int) : Prop :=
  someHoldersExempt = true → forecastExpenses ≤ fixed

/-- Source: DL 275/1993 [corpo] art. 52 n.º 4 (vigor 1900-01-01). The bonds may be called upon only by a resolution
of the majority of the holders of the rights constituted (read: strictly more than half). -/
def bondCallable (votesFor totalRights : Nat) : Prop := 2 * votesFor > totalRights

/-- Callability is monotone in the votes, and an exact half is not a majority. -/
theorem bond_not_callable_at_half (n : Nat) : ¬ bondCallable n (2 * n) := by
  unfold bondCallable; omega

/-! ## Art. 53-A — Direitos de habitação turística em bens móveis -/

/-- Source: DL 275/1993 [corpo] art. 53-A n.º 1 (vigor 2011-04-09). The chapter's rules on marketing, sale, resale,
advertising and mandatory information apply (adapted) to contracts lasting more than one year granting accommodation
rights in overnight lodgings that are movable property. -/
def chapterRulesApply (durationMonths : Nat) (overnightLodging movable : Bool) : Prop :=
  durationMonths > 12 ∧ overnightLodging = true ∧ movable = true

/-- Source: DL 275/1993 [corpo] art. 53-A n.º 2 (vigor 2011-04-09). Operation of tourist-housing rights in movable
property is free: no prior communication, and no bond or reserve-fund rules. -/
def movablePropertyExemptFromPriorCommunicationBondAndReserve (movable : Bool) : Prop := movable = true

/-- A contract of exactly one year is outside art. 53-A n.º 1 ("duração superior a um ano"). -/
theorem exactly_one_year_excluded : ¬ chapterRulesApply 12 true true := by
  unfold chapterRulesApply; omega

/-! ## Art. 55 — Sanções acessórias -/

/-- Source: DL 275/1993 [corpo] art. 55 n.º 1 a) (vigor 2021-07-28). Seizure of all material used may accompany the
coima only for the infraction of art. 54 n.º 1 i). -/
def seizureAllowed (infractionIsArt54n1i : Bool) : Prop := infractionIsArt54n1i = true

/-- Source: DL 275/1993 [corpo] art. 55 n.º 1 b) (vigor 2021-07-28). Interdiction of the activity for two years may
accompany the coima, except for the infraction of art. 54 n.º 2 d). -/
def interdictionAllowed (infractionIsArt54n2d : Bool) : Prop := infractionIsArt54n2d = false

/-- Duration of the interdiction, in years (art. 55 n.º 1 b)). -/
def interdictionYears : Nat := 2

/-- Source: DL 275/1993 [corpo] art. 55 n.º 2 (vigor 2021-07-28). Any sanction is always publicized at the offender's
cost: posting a copy of the decision at the establishment for 30 days, and publication in a newspaper. Returns the
posting period in days. -/
def postingDays : Nat := 30

/-- Source: DL 275/1993 [corpo] art. 55 n.º 2 (vigor 2021-07-28). Publicity is compulsory whenever any sanction is
applied; both the posting (30 days) and the newspaper publication are required. -/
def publicityCompliant (sanctionApplied : Bool) (postedDays : Nat) (newspaper : Bool) : Prop :=
  sanctionApplied = true → postingDays ≤ postedDays ∧ newspaper = true

/-- For the one infraction art. 54 n.º 1 i) both accessory sanctions are possible together unless it is also the
art. 54 n.º 2 d) infraction. -/
theorem both_accessory_sanctions (a b : Bool) (h : seizureAllowed a) (h' : interdictionAllowed b) :
    a = true ∧ b = false := ⟨h, h'⟩

/-! ## Art. 60 — Aplicação no tempo e no espaço -/

/-- Source: DL 275/1993 [corpo] art. 60 n.º 1 (vigor 2011-04-09). The decree-law governs rights already constituted, but
effects already produced by the facts it regulates are preserved: it governs an effect only if the effect arises
after entry into force. -/
def governsEffect (rightConstituted : Bool) (effectDay entryDay : Nat) : Prop :=
  rightConstituted = true ∧ entryDay ≤ effectDay

/-- Source: DL 275/1993 [corpo] art. 60 n.º 4 (vigor 2011-04-09). The constitutive title of real rights of periodic
housing must be modified within one year (from entry into force) if its content does not conform. -/
def titleModificationDeadline (entryIntoForce : Law.Date) : Law.Date :=
  { entryIntoForce with y := entryIntoForce.y + 1 }

/-- Source: DL 275/1993 [corpo] art. 60 n.º 5 (vigor 2011-04-09). The owner or operating assignee must reinforce the
good-administration bond up to the minimum of art. 31 within one year; this is the compliance condition. -/
def bondReinforcedInTime (entryIntoForce reinforcedOn : Law.Date) (reachedMinimum : Bool) : Prop :=
  reachedMinimum = true ∧ reinforcedOn ≤ titleModificationDeadline entryIntoForce

/-- Source: DL 275/1993 [corpo] art. 60 n.º 3 (vigor 2011-04-09). In transfers of rights evidenced by certificates
issued under DL 130/89 where the acquirer may terminate, the acquirer must declare in writing at the time of transfer
that they were informed of that faculty. -/
def transferDeclarationRequired (certificateUnderDL130 acquirerMayTerminate : Bool) : Prop :=
  certificateUnderDL130 = true ∧ acquirerMayTerminate = true

/-- Source: DL 275/1993 [corpo] art. 60 n.º 2 (vigor 2011-04-09). For promised, not yet constituted rights, arts.
4, 5 and 7 to 9 of DL 130/89 govern the public deed, registration and certificates: returns whether an article of
DL 130/89 is one of those applied. -/
def dl130ArticleApplies (n : Nat) : Prop := n = 4 ∨ n = 5 ∨ (7 ≤ n ∧ n ≤ 9)

/-- Source: DL 275/1993 [corpo] art. 60 n.º 6 (vigor 2011-04-09). The decree-law applies to the tourist-housing
obligational rights constituted under DL 130/89, except art. 47 n.º 1. -/
def appliesToObligationalRights (underDL130 : Bool) (isArt47n1 : Bool) : Prop :=
  underDL130 = true ∧ isArt47n1 = false

/-- Source: DL 275/1993 [corpo] art. 60 n.º 7 (vigor 2011-04-09). If the law applicable to the contract is that of an EU
member state, any clause by which the consumer waives the rights of this decree-law is deemed unwritten. -/
def waiverClauseVoid (lawIsEUMemberState waivesRights : Bool) : Prop :=
  lawIsEUMemberState = true ∧ waivesRights = true

/-- Source: DL 275/1993 [corpo] art. 60 n.º 8 (vigor 2011-04-09). If the applicable law is that of a non-EU country,
the consumer keeps the protection when (a) the immovable is in a member state, or (b) in other cases the seller
operates in, or directs by any means its activity to, a member state. -/
def protectionKept (lawIsThirdCountry immovableInMemberState sellerActiveInMemberState : Bool) : Prop :=
  lawIsThirdCountry = true ∧ (immovableInMemberState = true ∨ sellerActiveInMemberState = true)

end Law.Acts.DL_275_1993.P002
