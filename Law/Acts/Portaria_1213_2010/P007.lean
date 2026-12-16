import Law.Common

/-!
# Portaria 1213/2010 — LNG-supplied gas distribution licences (anexo I arts. 4, 5, 7, 10, 12, 15, 17, 18, 21, 22, 23; anexo II art. 2)

Formalized:
* anexo I art. 4 — correction period (≥ 5 days) and grounds for liminary rejection (n.º 2 discretionary
  for the DGEG, n.º 3 by the minister on public-interest grounds, a judgment input).
* anexo I art. 5 — the aviso period (strictly more than 6 and less than 7 months) and the route it announces
  (n.º 2 e): more than one interested party ⇒ limited tender, otherwise single declarant, art. 15).
* anexo I art. 7 n.º 2 — conformity check within 5 days after the end of the aviso period.
* anexo I art. 10 — invitations within 20 days of the end of the aviso (suspended under n.º 4), and
  candidature period ≥ 37 days from dispatch.
* anexo I art. 12 — proposal period ≥ 36 days; 15-year minimum projection horizon (n.º 4 c), d), g), n.º 5).
* anexo I art. 15 — single declarant: 44 days to complete the file; no reports/hearing except n.º 5.
* anexo I art. 17 n.º 3–4 — own funds ≥ 20 % of accumulated fixed-asset investment at each year end.
* anexo I art. 18 n.º 3 — tacit authorisation of write-offs after 30 days; n.º 1 a)/b) valve boundary.
* anexo I art. 21 — project submission period ≤ 6 months (extendable by DGEG), inspection ≤ 3 months
  after the declared start date.
* anexo I art. 22 — transfer conditions (50 % executed or bank guarantee; group exemption; 60 days notice).
* anexo I art. 23 — caução ≤ 20 % of maximum investment, proof within ≤ 90 days, reduction after 50 %,
  release within 60 days.
* anexo II art. 2 — weighted score `P = 60 % P₃ + 40 % P₆`.

Modelling choices:
* Days are abstract day numbers (`Nat`); the counting rule (calendar vs. working days, CPA rules) is not
  stated in these articles and is not applied here. Months use a local `addMonths` clamping to month end.
* Money in cents, rates in milli-percent (`Law.Common`). The anexo II score is kept exact, scaled by
  10 000 (percent × percent); criterion values are integer inputs (their own formulas are arts. 3–6 of
  anexo II, outside this batch).
* Judgment facts ("inoportunidade", "possível e adequado") are `Bool` inputs.

Notes (not findings):
* Single declarant (art. 15 n.º 3) gets exactly 44 days for the elements of art. 10 n.º 3 *and* art. 12
  n.º 4 ff., whereas in a tender the two phases give at least 37 + 36 = 73 days (`single_declarant_shorter`).
  A policy choice, not an inconsistency.
* Because `D` enters `P₃` and `P₆` with the same value (anexo II art. 2 n.º 3), the overall weights are
  C 15 %, D 20 %, E 25 %, F 40 % split 60/40 across years 3 and 6 (`score_expanded`).
* Art. 7 n.º 2 (5 days) fits inside art. 10 n.º 1 (20 days) (`conformity_before_invitation`).

Findings: none.

Left out: lists of documents (art. 10 n.º 3, art. 12 n.º 4, art. 22 n.º 4), content of the aviso
(art. 5 n.º 2 a)–f)), technical requirements of art. 17 n.º 1, n.º 5, and the asset list of art. 18 n.º 1
beyond the valve boundary.
-/

namespace Law.Acts.Portaria_1213_2010.P007

open Law

/-! ## Art. 4 — appraisal of the request -/

/-- Source: Portaria 1213/2010 [anexo] art. 4 n.º 1 (vigor 1900-01-01). A correction period fixed by the DGEG is valid iff it is not shorter than five days. -/
def correctionPeriodValid (days : Nat) : Bool := 5 ≤ days

/-- Grounds known for a request under art. 4. -/
structure Art4Facts where
  requestAnswered : Bool        -- the n.º 1 request for correction was complied with (true if none was made)
  legalIncompatible : Bool      -- incompatible with legal requirements
  overlapsConcession : Bool     -- overlaps areas covered by distribution concessions
  publicInterestObjection : Bool -- minister finds "inoportunidade ou inconveniência" (judgment)

/-- Source: Portaria 1213/2010 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The DGEG *may* reject liminarly ("poderá") on non-compliance or incompatibility. -/
def dgegMayReject (f : Art4Facts) : Bool :=
  !f.requestAnswered || f.legalIncompatible || f.overlapsConcession

/-- Source: Portaria 1213/2010 [anexo] art. 4 n.º 3 (vigor 1900-01-01). The minister, on DGEG proposal, rejects liminarly on public-interest grounds ("é ... indeferido"). -/
def ministerRejects (f : Art4Facts) : Bool := f.publicInterestObjection

/-- No liminary rejection (art. 5 n.º 1 precondition) is possible only when neither ground applies. -/
def noLiminaryGround (f : Art4Facts) : Bool := !dgegMayReject f && !ministerRejects f

/-! ## Art. 5 — the aviso -/

/-- Local month addition with clamping to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 1213/2010 [anexo] art. 5 n.º 1 (vigor 2013-05-28). The deadline fixed in the aviso must be more than six and less than seven months after publication. -/
def avisoDeadlineValid (published deadline : Date) : Bool :=
  decide (addMonths published 6 < deadline) && decide (deadline < addMonths published 7)

/-- Procedure that follows the aviso. -/
inductive Route | tender | singleDeclarant
  deriving DecidableEq, Repr

/-- Source: Portaria 1213/2010 [anexo] art. 5 n.º 2 e) (vigor 2013-05-28). More than one interested party (the initial declarant counts) ⇒ limited tender with prior qualification; otherwise the single-declarant route of art. 15. -/
def route (otherInterested : Nat) : Route :=
  if 1 + otherInterested > 1 then .tender else .singleDeclarant

/-- Source: Portaria 1213/2010 [anexo] art. 5 n.º 4 (vigor 2013-05-28). A common aviso for several poles is allowed only when possible and adequate (judgment input) and the procedures are individualised. -/
def commonAvisoAllowed (possibleAndAdequate individualised : Bool) : Bool :=
  possibleAndAdequate && individualised

/-! ## Art. 7 and art. 10 — conformity check and invitation to candidates -/

/-- Source: Portaria 1213/2010 [anexo] art. 7 n.º 2 (vigor 2013-05-28). Last day for the DGEG's conformity check: five days after the end of the aviso period. -/
def conformityDeadline (avisoEnd : Nat) : Nat := avisoEnd + 5

/-- Source: Portaria 1213/2010 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Last day to send the invitations: 20 days after the end of the aviso, extended by days suspended under n.º 4. -/
def invitationDeadline (avisoEnd suspendedDays : Nat) : Nat := avisoEnd + 20 + suspendedDays

/-- Source: Portaria 1213/2010 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Only days on which the procedure cannot proceed for reasons not attributable to the DGEG suspend the n.º 1 period. -/
def suspendedDays (blocked : List Bool) (attributableToDGEG : List Bool) : Nat :=
  ((blocked.zip attributableToDGEG).filter (fun p => p.1 && !p.2)).length

/-- Source: Portaria 1213/2010 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The candidature period must be at least 37 days from dispatch of the invitation. -/
def candidaturePeriodValid (days : Nat) : Bool := 37 ≤ days

/-! ## Art. 12 — proposals -/

/-- Source: Portaria 1213/2010 [anexo] art. 12 n.º 2 (vigor 2013-05-28). The proposal period must be at least 36 days from dispatch of the invitation. -/
def proposalPeriodValid (days : Nat) : Bool := 36 ≤ days

/-- Source: Portaria 1213/2010 [anexo] art. 12 n.º 4 c) (vigor 2013-05-28). Projections (consumers, network sizing, operating costs, summary table) must span at least 15 years after the licence; same minimum in n.º 4 d), g), n.º 5. -/
def projectionHorizonValid (years : Nat) : Bool := 15 ≤ years

/-- Source: Portaria 1213/2010 [anexo2] art. 2 n.º 5 (vigor 2013-05-28). Proposals' detailed projections must cover at least 15 years. -/
def annexIIHorizonValid (years : Nat) : Bool := 15 ≤ years

/-! ## Art. 15 — single declarant -/

/-- Source: Portaria 1213/2010 [anexo] art. 15 n.º 3 (vigor 1900-01-01). The single declarant must file all elements within 44 days of dispatch of the DGEG notice. -/
def singleDeclarantDeadline (noticeSent : Nat) : Nat := noticeSent + 44

/-- Source: Portaria 1213/2010 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Preliminary report, hearing and final report take place only in a tender; for a single declarant only the n.º 5 hearing before a rejection proposal. -/
def reportsAndHearing (r : Route) (rejectionProposed : Bool) : Bool :=
  match r with
  | .tender => true
  | .singleDeclarant => rejectionProposed

/-- Source: Portaria 1213/2010 [anexo] art. 15 n.º 5 (vigor 1900-01-01). The DGEG may propose rejection when the bid would be excluded in a tender or on public-interest grounds (judgment inputs). -/
def mayProposeRejection (wouldBeExcluded publicInterestObjection : Bool) : Bool :=
  wouldBeExcluded || publicInterestObjection

/-- In a tender the two phases give at least 73 days; the single declarant gets 44 for the same elements. -/
theorem single_declarant_shorter (c p : Nat)
    (hc : candidaturePeriodValid c = true) (hp : proposalPeriodValid p = true) :
    singleDeclarantDeadline 0 < c + p := by
  simp [candidaturePeriodValid, proposalPeriodValid, singleDeclarantDeadline] at *
  omega

/-- The art. 7 n.º 2 check always falls before the art. 10 n.º 1 invitation deadline. -/
theorem conformity_before_invitation (e s : Nat) :
    conformityDeadline e < invitationDeadline e s := by
  simp [conformityDeadline, invitationDeadline]; omega

/-! ## Art. 17 — financial requirement -/

/-- Components of own financial resources (art. 17 n.º 4 a)–e)), in cents. -/
structure OwnFunds where
  shareCapital : Cents
  subordinatedLoans : Cents
  suprimentos : Cents
  accessoryContributions : Cents
  sharePremiums : Cents

/-- Source: Portaria 1213/2010 [anexo] art. 17 n.º 4 (vigor 2013-05-28). Own financial resources are the sum of the five listed items. -/
def OwnFunds.total (o : OwnFunds) : Cents :=
  o.shareCapital + o.subordinatedLoans + o.suprimentos + o.accessoryContributions + o.sharePremiums

/-- Source: Portaria 1213/2010 [anexo] art. 17 n.º 3 (vigor 2013-05-28). At each civil-year end, own funds ≥ 20 % of accumulated fixed-asset investment (exact: 100 000 · funds ≥ 20 000 · investment). -/
def financialRequirementMet (o : OwnFunds) (accumulatedInvestment : Cents) : Bool :=
  decide (o.total * 100000 ≥ scaled accumulatedInvestment 20000)

/-- Source: Portaria 1213/2010 [anexo] art. 17 n.º 3 (vigor 2013-05-28). The requirement must hold at every year end of the licence. -/
def financialRequirementAllYears (years : List (OwnFunds × Cents)) : Bool :=
  years.all (fun p => financialRequirementMet p.1 p.2)

/-- More investment never makes the requirement easier to meet. -/
theorem financial_antitone (o : OwnFunds) (i j : Cents) (h : i ≤ j)
    (hj : financialRequirementMet o j = true) : financialRequirementMet o i = true := by
  simp only [financialRequirementMet, scaled, decide_eq_true_eq] at *
  unfold Cents at *; omega

/-! ## Art. 18 — assets -/

/-- Points along the gas path relevant to the asset classes of art. 18 n.º 1 a)/b). -/
inductive GasPoint | lngEquipment | networkInletValve | networkPipe | clientCutValve | clientInstallation
  deriving DecidableEq, Repr

/-- Asset class. -/
inductive AssetClass | lngPlant | network | notAffected
  deriving DecidableEq, Repr

/-- Source: Portaria 1213/2010 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Valve boundaries: LNG equipment up to the network inlet valve exclusive (a); network from the inlet valve inclusive to the clients' main cut valves exclusive (b). -/
def assetClass : GasPoint → AssetClass
  | .lngEquipment => .lngPlant
  | .networkInletValve => .network
  | .networkPipe => .network
  | .clientCutValve => .notAffected
  | .clientInstallation => .notAffected

/-- Source: Portaria 1213/2010 [anexo] art. 18 n.º 3 (vigor 1900-01-01). A write-off request is authorised if the DGEG approves, or tacitly if it has not objected within 30 days of receipt. -/
def writeOffAuthorised (received today : Nat) (approved objected : Bool) : Bool :=
  approved || (!objected && decide (received + 30 < today))

/-- Source: Portaria 1213/2010 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Alienating or encumbering licence assets requires prior ministerial authorisation. -/
def mayAlienate (ministerAuthorised : Bool) : Bool := ministerAuthorised

/-! ## Art. 21 — infrastructure project -/

/-- Source: Portaria 1213/2010 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The submission period fixed in the licence may not exceed six months, unless the DGEG authorises a longer one on justified request (n.º 2). -/
def projectPeriodValid (months : Nat) (dgegExtension : Bool) : Bool :=
  months ≤ 6 || dgegExtension

/-- Source: Portaria 1213/2010 [anexo] art. 21 n.º 5 (vigor 1900-01-01). The inspection must take place at the latest three months after the start date stated in the declaration. -/
def inspectionInTime (declaredStart inspection : Date) : Bool :=
  decide (inspection ≤ addMonths declaredStart 3)

/-! ## Art. 22 — transfer of the licence -/

/-- Facts of a transfer request (amounts in cents, share in milli-percent). -/
structure TransferRequest where
  executedShare : Rate          -- share of infrastructure executed
  guaranteeAmount : Cents       -- autonomous first-demand bank guarantee offered by the transferee (0 if none)
  remainingInvestment : Cents   -- updated investment of the infrastructure still to execute
  groupTransfer : Bool          -- transferee in a domination relationship with the holder
  noticeDays : Nat              -- days between request and intended transfer date
  ministerAuthorises : Bool

/-- Source: Portaria 1213/2010 [anexo] art. 22 n.º 2 (vigor 1900-01-01). May be requested after ≥ 50 % executed, or with a guarantee covering the remaining investment; n.º 3 exempts group transfers. -/
def transferRequestable (t : TransferRequest) : Bool :=
  t.groupTransfer || decide (t.executedShare ≥ 50000) ||
    decide (t.guaranteeAmount ≥ t.remainingInvestment)

/-- Source: Portaria 1213/2010 [anexo] art. 22 n.º 4 (vigor 1900-01-01). The request must be filed at least 60 days before the intended transfer; the minister's express authorisation is needed (n.º 1). -/
def transferAllowed (t : TransferRequest) : Bool :=
  transferRequestable t && decide (60 ≤ t.noticeDays) && t.ministerAuthorises

/-- The 60-day notice is not waived by the group exemption of n.º 3, which reaches only n.º 2. -/
theorem group_still_needs_notice (t : TransferRequest) (h : t.noticeDays < 60) :
    transferAllowed t = false := by
  simp [transferAllowed]; intro _; omega

/-! ## Art. 23 — performance bond -/

/-- Source: Portaria 1213/2010 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The bond fixed by the DGEG may not exceed 20 % of the maximum investment (exact comparison). -/
def bondValid (bond maxInvestment : Cents) : Bool :=
  decide (0 ≤ bond) && decide (bond * 100000 ≤ scaled maxInvestment 20000)

/-- Source: Portaria 1213/2010 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The proof period fixed by the DGEG may not exceed 90 days from the award/licence communication. -/
def bondProofPeriodValid (days : Nat) : Bool := days ≤ 90

/-- Source: Portaria 1213/2010 [anexo] art. 23 n.º 5 (vigor 1900-01-01). The bond may be reduced once ≥ 50 % of the minimum commitments are met (share in milli-percent). -/
def bondReducible (commitmentsMet : Rate) : Bool := decide (commitmentsMet ≥ 50000)

/-- Source: Portaria 1213/2010 [anexo] art. 23 n.º 5 (vigor 1900-01-01). Release at the latest 60 days after full compliance. -/
def bondReleaseDeadline (fullCompliance : Nat) : Nat := fullCompliance + 60

/-- Source: Portaria 1213/2010 [anexo] art. 23 n.º 4 (vigor 1900-01-01). The DGEG may forfeit the bond, without court decision, on breach of award obligations or minimum commitments. -/
def bondForfeitable (breach : Bool) : Bool := breach

/-! ## Anexo II art. 2 — score -/

/-- Criterion values of bidder i (arts. 3–6 of anexo II give each; here they are inputs). -/
structure Criteria where
  c3 : Int
  c6 : Int
  d : Int
  e3 : Int
  e6 : Int
  f3 : Int
  f6 : Int

/-- Source: Portaria 1213/2010 [anexo2] art. 2 n.º 2 (vigor 2013-05-28). Year-3 partial score ×100: 15 C₃ + 20 D + 25 E₃ + 40 F₃. -/
def p3 (k : Criteria) : Int := 15 * k.c3 + 20 * k.d + 25 * k.e3 + 40 * k.f3

/-- Source: Portaria 1213/2010 [anexo2] art. 2 n.º 2 (vigor 2013-05-28). Year-6 partial score ×100: 15 C₆ + 20 D + 25 E₆ + 40 F₆ (D same value, n.º 3). -/
def p6 (k : Criteria) : Int := 15 * k.c6 + 20 * k.d + 25 * k.e6 + 40 * k.f6

/-- Source: Portaria 1213/2010 [anexo2] art. 2 n.º 2 (vigor 2013-05-28). Final score ×10 000: 60 P₃ + 40 P₆. -/
def score (k : Criteria) : Int := 60 * p3 k + 40 * p6 k

/-- Source: Portaria 1213/2010 [anexo2] art. 2 n.º 4 (vigor 2013-05-28). Proposals are ranked by decreasing final score: a ranks before b iff its score is higher. -/
def ranksBefore (a b : Criteria) : Bool := decide (score b < score a)

/-- Effective weights (×10 000): C 9/6, D 20, E 15/10, F 24/16 — D keeps its full 20 %. -/
theorem score_expanded (k : Criteria) :
    score k = 900 * k.c3 + 600 * k.c6 + 2000 * k.d + 1500 * k.e3 + 1000 * k.e6
      + 2400 * k.f3 + 1600 * k.f6 := by
  simp only [score, p3, p6]; omega

/-- Weights are normalised: equal criterion values v give score 10 000 · v (i.e. P = v). -/
theorem score_normalised (v : Int) : score ⟨v, v, v, v, v, v, v⟩ = 10000 * v := by
  simp only [score, p3, p6]; omega

/-- Raising any criterion never lowers the score (all weights positive). -/
theorem score_mono (a b : Criteria) (h1 : a.c3 ≤ b.c3) (h2 : a.c6 ≤ b.c6) (h3 : a.d ≤ b.d)
    (h4 : a.e3 ≤ b.e3) (h5 : a.e6 ≤ b.e6) (h6 : a.f3 ≤ b.f3) (h7 : a.f6 ≤ b.f6) :
    score a ≤ score b := by
  rw [score_expanded, score_expanded]; omega

end Law.Acts.Portaria_1213_2010.P007
