import Law.Common

/-!
# DLR 28/2001/M — MPE-Madeira Parques Empresariais: concession, capital, statutes (batch 007)

## Articles formalized
* decreto art. 2 (25-year public-service concession; subconcession limits), art. 3 (public capital,
  type A/B shares, Region floor of 10 %, Region-appointed director, nullity);
* anexo II (statutes) art. 4 (capital 1 000 000 €, 200 000 shares of 5 €, 51/49 split, 40 % paid up,
  remainder within three years), art. 9 (pre-emption ladder and deadlines), art. 10 (redemption of
  shares: grounds, 90-day assembly deadline, price, six half-yearly instalments), art. 15 (10-day
  registration for attendance), art. 16 (mesa: three-year terms, substitution of the chair),
  art. 18 (first-call quorum), art. 21 (board: 3 or 5 members, convening, casting vote),
  art. 24 (fiscal único: ROC, three-year term);
* anexo III (concession bases) Base VII (25 years from signature), Base XL (suspension stops the
  clock; guarantees extended within three months; insurance cost halved), Base XLII (redemption by
  the grantor: clock keeps running; one cumulative year extinguishes the concession).

## Modelling choices and readings
* Percentages are `Rate` (milli-percent). Concession time is counted in days of *running* time;
  the 25 years are a parameter `termDays` of the calendar computation (the statute counts in years).
* "um ano, seguido ou interpolado" (Base XLII) is modelled as a cumulative count of 365 days.
* Calendar months (art. 9 n.º 4, Base XL) use `addMonths`, keeping the day of month; end-of-month
  clamping is not stated by the text and is left out.
* Judgment facts ("estabilizada a concessão", "de modo significativo", grounds of art. 10 n.º 1 c), d))
  are `Bool` inputs.

## Findings
* Anexo II art. 9 n.º 7 against decreto art. 3 n.º 5: depends on the reading. The Region is
  «autorizado a transmitir, no total ou em parte e por uma ou mais vezes, sem subordinação ao
  consentimento e direito de preferência da Sociedade e dos demais accionistas», its shares, while
  «A Região manterá sempre uma participação no capital social», which may go down to 10 % only «se
  estiver estabilizada a concessão e garantido o cumprimento dos seus objectivos». If art. 9 n.º 7
  is an authorisation of its own, it allows a total transfer, which leaves the Region below every
  reading of the art. 3 n.º 5 floor (`art9_total_transfer_breaks_art3_floor`). If it only waives
  the consent and the pre-emption of the others (the heading is «Dos direitos de preferência»),
  the floor still limits the transfer and there is no conflict. Decreto art. 1 n.º 2 does not
  settle it: the company «rege-se por este diploma, pelos seus estatutos (anexo II), que dele
  fazem parte integrante».

## Notes (not findings)
* anexo II art. 9 n.º 1 excepts «as transmissões permitidas nos termos do n.º 4 do artigo 9.º», but
  n.º 4 regulates the Company's pre-emption deadline and permits no transfer; the free transfer is
  in n.º 7, which applies on its own terms, so the slip changes nothing.
* art. 9 n.º 5 (type A: 20 days) and n.º 6 (others: 30 days) both run from the end of the same
  two-month period, so the third tier's window overlaps the second's (`art9_windows_overlap`).
* decreto art. 2 n.º 5 lets the contract fix how the 25 years count; Base VII (which the contract must
  follow, art. 2 n.º 3) fixes the signature date. Consistent.
* art. 18 n.º 1 only regulates the first call «enquanto as entidades públicas detenham a maioria»;
  otherwise the statute is silent (general company law applies), modelled as `none`.

## Left out
Art. 2 n.º 1–4, 6 (object, contract amendment), art. 3 n.º 2 (definition reserved to DLR),
art. 21 n.º 3–4, 8–9 (delegation, proxies, postal vote), art. 16 n.º 2 (competences).
-/

namespace Law.Acts.DLR_28_2001_M.P007

open Law

/-! ## Calendar helper -/

/-- Add `k` calendar months keeping the day of month (no end-of-month clamping). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-! ## Concession term (decreto art. 2 n.º 5, Base VII, Base XL, Base XLII) -/

/-- Source: DLR 28/2001/M [decreto] art. 2 n.º 5 (vigor 2020-08-11). The concession is granted for 25 years. -/
def concessionYears : Nat := 25

/-- Source: DLR 28/2001/M [anexo3] art. Base VII (vigor 1900-01-01). 25 years counted from the signature of the concession contract. -/
def concessionNominalEnd (signed : Date) : Date :=
  ⟨signed.y + concessionYears, signed.m, signed.d⟩

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). Suspension suspends the counting of the term: the end date moves by the total suspended days. -/
def concessionEnd (signed : Date) (suspendedDays : Nat) : Date :=
  Date.addDays (concessionNominalEnd signed) suspendedDays

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). Suspension is lawful by agreement or notice when there is a relevant change of circumstances (not one party's change of mind) or a force majeure that does not wholly or definitively prevent the concession's objectives. -/
def suspensionGrounds (byAgreementOrNotice relevantChange unilateralChangeOfMind
    forceMajeure forceMajeureTotalOrDefinitive : Bool) : Bool :=
  byAgreementOrNotice &&
    ((relevantChange && !unilateralChangeOfMind) || (forceMajeure && !forceMajeureTotalOrDefinitive))

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). After the suspension ends, guarantees and insurance must be extended within three calendar months; returns (deadline, extension length in days = suspension length). -/
def guaranteeExtension (suspensionEnded : Date) (suspendedDays : Nat) : Date × Nat :=
  (addMonths suspensionEnded 3, suspendedDays)

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). The insurance premium against suspension losses is borne in equal parts by grantor and concessionaire. -/
def insuranceSplitOk (premium grantorPays concessionairePays : Cents) : Prop :=
  grantorPays = concessionairePays ∧ grantorPays + concessionairePays = premium

/-- Source: DLR 28/2001/M [anexo3] art. Base XLII (vigor 1900-01-01). Redemption (resgate) is allowed when the concessionaire significantly jeopardises the concession's objectives. -/
def resgateAllowed (significantlyJeopardises : Bool) : Bool := significantlyJeopardises

/-- Source: DLR 28/2001/M [anexo3] art. Base XLII (vigor 1900-01-01). Resgate does not interrupt the term; one year (365 days), continuous or interpolated, under resgate extinguishes the concession. -/
def extinctByResgate (cumulativeResgateDays : Nat) : Bool := 365 ≤ cumulativeResgateDays

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). Running concession time: only suspension stops the clock; days under resgate keep counting (Base XLII). -/
def runningDays (elapsedDays suspendedDays _resgateDays : Nat) : Nat := elapsedDays - suspendedDays

/-- Source: DLR 28/2001/M [anexo3] art. Base XL (vigor 1900-01-01). The concession has expired when the running time (elapsed minus suspended days) reaches the term. -/
def expired (termDays elapsedDays suspendedDays resgateDays : Nat) : Bool :=
  termDays ≤ runningDays elapsedDays suspendedDays resgateDays

/-- Source: DLR 28/2001/M [anexo3] art. Base XLII (vigor 1900-01-01). The concession ends either at term or after one cumulative year under resgate. -/
def concessionEnded (termDays elapsedDays suspendedDays resgateDays : Nat) : Bool :=
  expired termDays elapsedDays suspendedDays resgateDays || extinctByResgate resgateDays

theorem resgate_does_not_stop_clock (t e s r r' : Nat) :
    expired t e s r = expired t e s r' := rfl

/-- More suspension never makes the concession expire earlier. -/
theorem suspension_monotone (t e s s' r : Nat) (h : s ≤ s')
    (hx : expired t e s' r = true) : expired t e s r = true := by
  simp only [expired, runningDays, decide_eq_true_eq] at *; omega

/-! ## Subconcession (decreto art. 2 n.º 7–9) -/

/-- Scope of a proposed subconcession. -/
inductive SubScope
  | individualPark
  | generalActivities
  deriving DecidableEq, Repr

/-- Source: DLR 28/2001/M [decreto] art. 2 n.º 7 (vigor 2020-08-11). Only individual parks may be subconceded; general activities may not. Also n.º 8 (Government agreement and immediate re-assumption clause) and n.º 9 (no effects beyond the concession term), with end dates as day numbers. -/
def subconcessionLawful (scope : SubScope) (governmentAgreement reassumptionClause : Bool)
    (subEnd concessionEndDay : Nat) : Bool :=
  scope == .individualPark && governmentAgreement && reassumptionClause &&
    decide (subEnd ≤ concessionEndDay)

theorem subconcession_general_never (g r : Bool) (a b : Nat) :
    subconcessionLawful .generalActivities g r a b = false := by
  simp [subconcessionLawful]

/-! ## Capital and shareholders (decreto art. 3; anexo II art. 4) -/

/-- Share classes (decreto art. 3 n.º 4). -/
inductive ShareType
  | A
  | B
  deriving DecidableEq, Repr

/-- Source: DLR 28/2001/M [decreto] art. 3 n.º 4 (vigor 1900-01-01). Private entities may hold only type B shares (anexo II art. 6 n.º 3–4 restricts type A to public bodies). -/
def mayHold (isPrivate : Bool) (t : ShareType) : Bool :=
  !isPrivate || t == .B

/-- Source: DLR 28/2001/M [decreto] art. 3 n.º 5 (vigor 1900-01-01). The Region always keeps a stake; it may go down to 10 % of capital only if the concession is stabilised and its objectives secured. Weakest reading for the non-stabilised case: still at least 10 %. -/
def regionStakeOkWeak (_stabilised : Bool) (stake : Rate) : Prop := 10000 ≤ stake

/-- Source: DLR 28/2001/M [decreto] art. 3 n.º 5 (vigor 1900-01-01). Strict reading: before stabilisation the Region may not reduce its stake at all (below its current stake); after, down to 10 %. -/
def regionStakeOkStrict (stabilised : Bool) (current stake : Rate) : Prop :=
  if stabilised then 10000 ≤ stake else current ≤ stake

/-- Source: DLR 28/2001/M [decreto] art. 3 n.º 7 (vigor 1900-01-01). An election of the corporate bodies is null unless it elects the director indicated by the Region (n.º 6), whatever the Region's stake. -/
def electionValid (includesRegionDirector : Bool) : Bool := includesRegionDirector

/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 1 (vigor 1900-01-01). Share capital in cents: 1 000 000 €. -/
def capitalCents : Cents := 100000000

/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 1 (vigor 1900-01-01). 200 000 shares of nominal value 5 €. -/
def shareCount : Nat := 200000
/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 1 (vigor 1900-01-01). Nominal value per share, cents. -/
def nominalCents : Cents := 500

/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 1 (vigor 1900-01-01). Initial subscription: Region 51 %, Instituto de Desenvolvimento Empresarial 49 % (as rates). -/
def initialSplit : Rate × Rate := (51000, 49000)

/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 2 (vigor 1900-01-01). 40 % of capital paid up at start. -/
def initialPaidRate : Rate := 40000

/-- Source: DLR 28/2001/M [anexo2] art. 4 n.º 2 (vigor 1900-01-01). The rest is called in cash by the board within at most three years of the company's definitive registration. -/
def fullPaymentDeadline (registration : Date) : Date :=
  ⟨registration.y + 3, registration.m, registration.d⟩

theorem capital_consistent : (shareCount : Int) * nominalCents = capitalCents := by decide

theorem split_sums_to_whole : initialSplit.1 + initialSplit.2 = 100000 := by decide

/-- Initial paid-up capital is 400 000 € and the remaining 600 000 € is to be called. -/
theorem paid_and_outstanding :
    capitalCents * initialPaidRate = 40000000 * 100000 ∧
    capitalCents * (100000 - initialPaidRate) = 60000000 * 100000 := by decide

/-- Region shares at subscription: 102 000 of the 200 000. -/
theorem region_initial_shares : shareCount * 51 / 100 = 102000 := by decide

/-! ## Pre-emption (anexo II art. 9) -/

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 7 (vigor 1900-01-01). Transfers by the Region are free of consent and pre-emption; any other shareholder's transfer is subject to the pre-emption ladder of n.º 1. -/
def preemptionApplies (sellerIsRegion : Bool) : Bool := !sellerIsRegion

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 4 (vigor 1900-01-01). The Company has two months from receipt of the notice (n.º 3) to declare whether it pre-empts, at the notified price and terms. -/
def companyDeadline (noticeReceived : Date) : Date := addMonths noticeReceived 2

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 5 (vigor 1900-01-01). Type A holders: 20 days from the end of the Company's two-month period. -/
def typeADeadline (noticeReceived : Date) : Date :=
  Date.addDays (companyDeadline noticeReceived) 20

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 6 (vigor 1900-01-01). Remaining holders: 30 days from the end of the same two-month period. -/
def othersDeadline (noticeReceived : Date) : Date :=
  Date.addDays (companyDeadline noticeReceived) 30

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 1 (vigor 1900-01-01). Allocation of `offered` shares: Company first, then type A holders (n.º 2, n.º 5), then the other holders (n.º 6); returns (company, typeA total, others total). Pro-rata splitting inside a tier is left to the holders' stakes. -/
def allocate (offered companyTakes typeADemand othersDemand : Nat) : Nat × Nat × Nat :=
  let c := min companyTakes offered
  let a := min typeADemand (offered - c)
  let o := min othersDemand (offered - c - a)
  (c, a, o)

theorem allocate_le_offered (n c a o : Nat) :
    let r := allocate n c a o
    r.1 + r.2.1 + r.2.2 ≤ n := by
  simp only [allocate]; omega

/-- Others only receive shares if the Company and type A holders together did not cover everything. -/
theorem others_only_residual (n c a o : Nat) (h : min c n + min a (n - min c n) = n) :
    (allocate n c a o).2.2 = 0 := by
  simp only [allocate]; omega

/-- Note: the type A and the third-tier windows both start at the end of the same two-month period
(n.º 5, n.º 6): e.g. for a notice received 2024-03-01, the Company decides by 2024-05-01, type A
holders by 2024-05-21 and the others by 2024-05-31, so the others' window covers the type A one. -/
theorem art9_windows_overlap :
    companyDeadline ⟨2024, 3, 1⟩ = ⟨2024, 5, 1⟩ ∧
    typeADeadline ⟨2024, 3, 1⟩ = ⟨2024, 5, 21⟩ ∧
    othersDeadline ⟨2024, 3, 1⟩ = ⟨2024, 5, 31⟩ := by decide +kernel

/-! ### Finding (depends on the reading): art. 9 n.º 7 vs art. 3 n.º 5 -/

/-- Source: DLR 28/2001/M [anexo2] art. 9 n.º 7 (vigor 1900-01-01). The Region may transfer any
amount up to its whole stake («no total ou em parte»), read as an authorisation of its own,
without the floor of decreto art. 3 n.º 5. -/
def art9n7Authorised (stake transferred : Rate) : Prop := 0 ≤ transferred ∧ transferred ≤ stake

/-- A total transfer leaves the Region below both readings of the floor. A conflict only if art. 9
n.º 7 is an authorisation of its own; if it only waives consent and pre-emption, the floor still
applies. -/
theorem art9_total_transfer_breaks_art3_floor (stake : Rate) (stab : Bool) (hs : 10000 ≤ stake) :
    art9n7Authorised stake stake ∧
      ¬ regionStakeOkWeak stab (stake - stake) ∧
      ¬ regionStakeOkStrict stab stake (stake - stake) := by
  unfold art9n7Authorised regionStakeOkWeak regionStakeOkStrict
  unfold Rate at *
  cases stab <;> simp <;> omega

/-! ## Redemption of shares (anexo II art. 10) -/

/-- Grounds of anexo II art. 10 n.º 1. -/
inductive AmortGround
  | agreement        -- a)
  | seizure          -- b) penhora, arresto, arrolamento, apreensão, venda judicial (or imminent)
  | breachOrDisloyal -- c) breach / disloyal conduct causing serious disruption and relevant loss
  | misuseOfInfo     -- d) harmful use of information
  deriving DecidableEq, Repr

/-- Source: DLR 28/2001/M [anexo2] art. 10 n.º 2 (vigor 1900-01-01). The general meeting deciding the redemption must be held within 90 days of the board's knowledge of the fact. -/
def amortMeetingTimely (knowledge meeting : Date) : Bool :=
  knowledge.toDays ≤ meeting.toDays && meeting.toDays ≤ knowledge.toDays + 90

/-- Source: DLR 28/2001/M [anexo2] art. 10 n.º 3 (vigor 1900-01-01). Consideration: the agreed amount in case a); otherwise nominal value, or the last-balance value if lower. -/
def amortPrice (g : AmortGround) (agreed nominal balanceValue : Cents) : Cents :=
  match g with
  | .agreement => agreed
  | _ => min nominal balanceValue

/-- Source: DLR 28/2001/M [anexo2] art. 10 n.º 4 (vigor 1900-01-01). Payment by deposit in six half-yearly instalments, unless the general meeting decides otherwise. -/
def amortInstalments (otherTermsResolved : Bool) : Option Nat :=
  if otherTermsResolved then none else some 6

/-- Source: DLR 28/2001/M [anexo2] art. 10 n.º 4 (vigor 1900-01-01). Default schedule: the last instalment falls 30 months (five half-years) after the first. -/
def lastInstalmentMonthsAfterFirst : Nat := (6 - 1) * 6

theorem amort_price_le_nominal (g : AmortGround) (h : g ≠ .agreement) (a n b : Cents) :
    amortPrice g a n b ≤ n := by
  cases g <;> simp_all [amortPrice, Int.min_le_left]

/-! ## General meeting (anexo II art. 15, 16, 18) -/

/-- Source: DLR 28/2001/M [anexo2] art. 15 n.º 1 (vigor 1900-01-01). A voting shareholder may attend if the shares were registered in its name (or in a book-entry account) at least 10 days before the meeting. -/
def mayAttend (hasVote : Bool) (registered meeting : Date) : Bool :=
  hasVote && decide (registered.toDays + 10 ≤ meeting.toDays)

/-- Source: DLR 28/2001/M [anexo2] art. 15 n.º 2 (vigor 1900-01-01). Holders of non-voting preference shares attend only with the chair's authorisation, revocable by the assembly. -/
def nonVotingMayAttend (chairAuthorised assemblyRevoked : Bool) : Bool :=
  chairAuthorised && !assemblyRevoked

/-- Source: DLR 28/2001/M [anexo2] art. 16 n.º 1 (vigor 1900-01-01). The mesa (chair, vice-chair, secretary) is elected for three-year terms, re-eligible. Also n.º 3: the vice-chair convenes when the chair is absent or impeded. -/
def mesaTermYears : Nat := 3

/-- Officers who may convene the general meeting. -/
inductive MesaOfficer
  | chair
  | viceChair
  | secretary
  deriving DecidableEq, Repr

/-- Source: DLR 28/2001/M [anexo2] art. 16 n.º 2 (vigor 1900-01-01). The chair convenes; by n.º 3 the vice-chair does so when the chair is absent or impeded. -/
def mayConvene (o : MesaOfficer) (chairAbsentOrImpeded : Bool) : Bool :=
  match o with
  | .chair => true
  | .viceChair => chairAbsentOrImpeded
  | .secretary => false

/-- Source: DLR 28/2001/M [anexo2] art. 18 n.º 1 (vigor 1900-01-01). First call while public entities hold the majority: shares present ≥ 51 % of capital and more than half of them type A. `none` when public entities lack the majority (the article is silent). Also n.º 2: second call always quorate. Shares as counts. -/
def quorate (secondCall publicMajority : Bool) (capital present presentA : Nat) : Option Bool :=
  if secondCall then some true
  else if publicMajority then
    some (decide (100 * present ≥ 51 * capital) && decide (2 * presentA > present))
  else none

/-- On first call type A shares present must exceed 25.5 % of capital. -/
theorem first_call_needs_type_A (cap p a : Nat) (h : quorate false true cap p a = some true) :
    200 * a > 51 * cap := by
  simp [quorate] at h; omega

/-- The Region's initial 51 % alone meets the first-call quorum if its shares are type A. -/
theorem region_alone_quorate :
    quorate false true shareCount 102000 102000 = some true := by decide

/-! ## Board and audit (anexo II art. 21, 24) -/

/-- Source: DLR 28/2001/M [anexo2] art. 21 n.º 1 (vigor 1900-01-01). The board has three or five members, elected for three-year terms, re-eligible; by n.º 2 one member is indicated by the Regional Government. -/
def boardValid (size : Nat) (hasGovernmentMember : Bool) : Bool :=
  (size == 3 || size == 5) && hasGovernmentMember

/-- Source: DLR 28/2001/M [anexo2] art. 21 n.º 5 (vigor 1900-01-01). Besides the normal quarterly meeting, the board meets when convened by the chair or by two directors. -/
def boardConvened (byChair : Bool) (directorsCalling : Nat) : Bool :=
  byChair || 2 ≤ directorsCalling

/-- Source: DLR 28/2001/M [anexo2] art. 21 n.º 6 (vigor 1900-01-01). Written notice with agenda at least eight working days before the meeting (working days counted by the caller). -/
def boardNoticeOk (workingDaysBefore : Nat) : Bool := 8 ≤ workingDaysBefore

/-- Source: DLR 28/2001/M [anexo2] art. 21 n.º 7 (vigor 1900-01-01). Majority of votes cast; the chair has a casting vote on a tie. -/
def boardPasses (votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  votesAgainst < votesFor || (votesFor == votesAgainst && chairVotesFor)

theorem board_tie_decided_by_chair (n : Nat) (c : Bool) :
    boardPasses n n c = c := by
  cases c <;> simp [boardPasses]

/-- Source: DLR 28/2001/M [anexo2] art. 24 n.º 1 (vigor 1900-01-01). Audit by a fiscal único plus an alternate, elected for three years, re-eligible; by n.º 2 both must be ROC or ROC firms. -/
def auditValid (fiscalIsROC alternateIsROC : Bool) (termYears : Nat) : Bool :=
  fiscalIsROC && alternateIsROC && termYears == 3

end Law.Acts.DLR_28_2001_M.P007
