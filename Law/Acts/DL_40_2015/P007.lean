import Law.Common

/-!
# DL 40/2015, batch 007: ANAC (civil aviation authority) — transition, board, single auditor, regulation, powers

## Articles formalized
* [decreto] art. 7 n.ºs 2, 3, 9, 12 (transition): internal regulations within 90 days of entry into force; INAC staff
  with a public-employment bond choose, within 90 days of the approval of those regulations, between keeping the bond
  and the private employment contract; limited-duration modalities are excluded; opting for the private contract
  ends the public contract.
* [anexo] art. 14 n.ºs 2–4 (cooling-off): two-year ban after the mandate, compensation of 1/2 of the monthly salary,
  the three exclusions, and the refund on breach.
* [anexo] art. 15 n.ºs 2–4 (board): quorum of a majority of members, majority of those present, casting vote of the
  chair, no abstentions.
* [anexo] art. 21 n.ºs 3, 4, 6 (single auditor): four-year non-renewable mandate, re-appointment only four years after
  the previous mandate ended, monthly pay of 1/4 of the board chair's, paid 12 times a year.
* [anexo] art. 22 n.º 2: 30-day period for the auditor's opinions from receipt, save imperative urgency.
* [anexo] art. 30 n.º 3: public consultation of at least 15 working days unless a shorter period is justified by urgency.
* [anexo] art. 36 n.º 2: confirmation of a preventive suspension/closure by the board within five working days, or it lapses.

## Modelling choices and readings
* Day periods are day offsets (`Nat`) from the stated trigger; working-day periods are counted in working days.
* Judgment facts ("urgência imperiosa", "motivos de urgência, devidamente fundamentados", "outra função ou atividade
  remunerada", pension option) are `Bool` inputs.
* Art. 14 n.º 3 a) "Se, e enquanto": the exclusion is per month (only months with other paid activity lose it).
* Art. 14 n.º 4: the CPI update coefficient is a parameter in milli-units (1000 = no update); amounts in cents.
* Art. 15: members present all vote for or against (n.º 4); the chair's casting vote applies only on a tie and only
  "quando tenha direito de voto".
* Art. 21 n.º 6: the quarter of the chair's salary is floored to the cent.

## Findings
None.

## Notes (not findings)
* Art. 14 n.º 3 c): a member whose mandate ends early (other than by lapse of term) gets no compensation, but n.º 2 still
  binds him to the two-year ban (`earlyEnd_banned_without_compensation`). This is the statutory design, not a gap.
* Art. 15: the quorum plus the casting vote make every vote decisive when the chair votes (`decided_when_chair_votes`).
* Decreto art. 7 n.º 5 applies the regime of the other ANAC workers to staff who keep the public bond; a policy choice.
  If regulations are approved on time the option window closes at most 180 days after entry into force
  (`option_deadline_bound`).
* Art. 21 n.º 3 "não sendo renovável, sem prejuízo do disposto no número seguinte": a new mandate is possible only after
  a four-year gap (`no_immediate_reappointment`).
* Left out: decreto art. 7 n.ºs 1, 4, 6–8, 10, 11 (maintenance of situations, no computable condition); art. 14 n.ºs 1, 5
  (exclusivity, judgment-based); art. 15 n.ºs 1, 5 (meeting frequency, minutes); art. 21 n.ºs 1, 2, 5, 7; art. 22
  n.ºs 1, 3; art. 30 n.ºs 1, 2, 4–6; art. 36 n.ºs 1, 3. Art. 35 is triaged (competence only).
-/

namespace Law.Acts.DL_40_2015.P007

open Law

/-! ## Decreto art. 7 — transition -/

/-- Source: DL 40/2015 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Internal regulations must be approved within 90 days of entry into force (day offset from entry into force). -/
def regulationsDeadline : Nat := 90

/-- Source: DL 40/2015 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Regulations approved on day `d` after entry into force are on time. -/
def regulationsOnTime (approvalDay : Nat) : Bool := approvalDay ≤ regulationsDeadline

/-- Modality under which an INAC worker with a public-employment bond exercises functions. -/
inductive Modality
  | permanent
  | mobility
  | publicInterestAssignment   -- cedência de interesse público
  | serviceCommission          -- comissão de serviço
  | otherLimitedDuration
  deriving DecidableEq, Repr

/-- Source: DL 40/2015 [decreto] art. 7 n.ºs 2–3 (vigor 1900-01-01). Only workers with a public bond outside limited-duration modalities must opt. -/
def mustOpt (publicBond : Bool) (m : Modality) : Bool :=
  publicBond && m == Modality.permanent

/-- Source: DL 40/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Last day (offset from entry into force) to opt: 90 days after approval of the regulations. -/
def optionDeadline (approvalDay : Nat) : Nat := approvalDay + 90

/-- Source: DL 40/2015 [decreto] art. 7 n.ºs 2, 12 (vigor 1900-01-01). Opting for the private contract (by written agreement) ends the public contract and creates a new bond with ANAC. -/
def publicContractEnds (mustOpt choosesPrivate writtenAgreement : Bool) : Bool :=
  mustOpt && choosesPrivate && writtenAgreement

theorem option_deadline_bound (a : Nat) (h : regulationsOnTime a = true) :
    optionDeadline a ≤ 180 := by
  simp [regulationsOnTime, regulationsDeadline, optionDeadline] at *; omega

theorem limited_duration_never_opts (b : Bool) (m : Modality) (h : m ≠ Modality.permanent) :
    mustOpt b m = false := by
  cases b <;> cases m <;> simp_all [mustOpt]

/-! ## Anexo art. 14 — cooling-off -/

/-- Source: DL 40/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Length of the post-mandate ban, in months. -/
def banMonths : Nat := 24

/-- How the mandate ended. -/
inductive MandateEnd
  | termExpired
  | other
  deriving DecidableEq, Repr

/-- Source: DL 40/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Month `k` (0-based) after cessation falls in the ban. -/
def inBan (k : Nat) : Bool := k < banMonths

/-- Source: DL 40/2015 [anexo] art. 14 n.ºs 2–3 (vigor 1900-01-01). Compensation for month `k`: half the monthly salary, unless other paid activity that month, pension chosen, or early end. -/
def compensation (salary : Cents) (k : Nat) (otherPaid pensionChosen : Bool) (e : MandateEnd) : Cents :=
  if inBan k && !otherPaid && !pensionChosen && e == MandateEnd.termExpired then salary / 2 else 0

/-- Source: DL 40/2015 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Refund on breach of the ban: all net remunerations in office plus all net compensations, updated by the CPI coefficient (milli-units). -/
def refundOnBreach (netRemunerations netCompensations : Cents) (cpiCoeffMilli : Int) : Cents :=
  (netRemunerations + netCompensations) * cpiCoeffMilli / 1000

theorem compensation_le_half (s : Cents) (hs : 0 ≤ s) (k : Nat) (o p : Bool) (e : MandateEnd) :
    compensation s k o p e ≤ s / 2 := by
  unfold compensation
  split
  · exact Int.le_refl _
  · unfold Cents at *; omega

theorem compensation_zero_after_ban (s : Cents) (k : Nat) (h : 24 ≤ k) (o p : Bool) (e : MandateEnd) :
    compensation s k o p e = 0 := by
  have : inBan k = false := by simp [inBan, banMonths]; omega
  simp [compensation, this]

theorem earlyEnd_banned_without_compensation (s : Cents) (k : Nat) (h : k < 24) (o p : Bool) :
    inBan k = true ∧ compensation s k o p MandateEnd.other = 0 := by
  refine ⟨by simp [inBan, banMonths]; omega, ?_⟩
  simp [compensation]

/-- With no CPI update, the refund is at least everything received as compensation. -/
theorem refund_ge_compensations (r c : Cents) (hr : 0 ≤ r) :
    c ≤ refundOnBreach r c 1000 := by
  unfold refundOnBreach Cents at *
  rw [Int.mul_ediv_cancel _ (by decide)]; omega

/-! ## Anexo art. 15 — board deliberations -/

/-- Source: DL 40/2015 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def quorum (members present : Nat) : Bool := 2 * present > members

/-- Source: DL 40/2015 [anexo] art. 15 n.ºs 2–4 (vigor 1900-01-01). Approval: quorum, all present vote (no abstentions), majority of present, chair's casting vote on a tie when entitled to vote. -/
def approved (members present yes no : Nat) (chairVotes chairYes : Bool) : Bool :=
  quorum members present && yes + no == present &&
    (yes > no || (yes == no && chairVotes && chairYes))

/-- Source: DL 40/2015 [anexo] art. 15 n.ºs 2–4 (vigor 1900-01-01). Rejection under the same rules. -/
def rejected (members present yes no : Nat) (chairVotes chairYes : Bool) : Bool :=
  quorum members present && yes + no == present &&
    (no > yes || (yes == no && chairVotes && !chairYes))

theorem not_both (m p y n : Nat) (cv cy : Bool) :
    ¬ (approved m p y n cv cy = true ∧ rejected m p y n cv cy = true) := by
  cases cv <;> cases cy <;> simp [approved, rejected] <;> omega

theorem decided_when_chair_votes (m p y n : Nat) (cy : Bool)
    (hq : quorum m p = true) (hv : y + n = p) :
    approved m p y n true cy = true ∨ rejected m p y n true cy = true := by
  cases cy <;> simp_all [approved, rejected] <;> omega

/-- Without the chair's vote, an even split stays undecided. -/
theorem tie_undecided_without_chair (m p y : Nat) (cy : Bool) :
    approved m p y y false cy = false ∧ rejected m p y y false cy = false := by
  simp [approved, rejected]

/-! ## Anexo art. 21 — single auditor -/

/-- Source: DL 40/2015 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Mandate length, in years. -/
def auditorMandateYears : Nat := 4

/-- Source: DL 40/2015 [anexo] art. 21 n.ºs 3–4 (vigor 1900-01-01). Eligible for a new mandate: never served, or at least four years since the previous one ended. -/
def auditorEligible (yearsSincePreviousEnd : Option Nat) : Bool :=
  match yearsSincePreviousEnd with
  | none => true
  | some y => 4 ≤ y

/-- Source: DL 40/2015 [anexo] art. 21 n.º 6 (vigor 1900-01-01). Monthly pay: 1/4 of the board chair's monthly salary. -/
def auditorMonthly (chairMonthly : Cents) : Cents := chairMonthly / 4

/-- Source: DL 40/2015 [anexo] art. 21 n.º 6 (vigor 1900-01-01). Annual pay: 12 monthly payments. -/
def auditorAnnual (chairMonthly : Cents) : Cents := 12 * auditorMonthly chairMonthly

theorem no_immediate_reappointment (y : Nat) (h : y < 4) : auditorEligible (some y) = false := by
  simp [auditorEligible]; omega

theorem auditorAnnual_le (c : Cents) : auditorAnnual c ≤ 3 * c := by
  unfold auditorAnnual auditorMonthly Cents at *; omega

/-! ## Anexo art. 22 — auditor's opinions -/

/-- Source: DL 40/2015 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Opinion deadline (day offset from receipt of the documents): 30 days, none fixed under imperative urgency. -/
def opinionDeadline (imperativeUrgency : Bool) : Option Nat :=
  if imperativeUrgency then none else some 30

/-! ## Anexo art. 30 — public consultation -/

/-- Source: DL 40/2015 [anexo] art. 30 n.º 3 (vigor 1900-01-01). Consultation period valid: at least 15 working days, or shorter if justified urgency. -/
def consultationValid (workingDays : Nat) (justifiedUrgency : Bool) : Bool :=
  15 ≤ workingDays || justifiedUrgency

theorem short_consultation_needs_urgency (d : Nat) (h : d < 15) (u : Bool)
    (hv : consultationValid d u = true) : u = true := by
  cases u <;> simp_all [consultationValid]; omega

/-! ## Anexo art. 36 — preventive measures -/

/-- Source: DL 40/2015 [anexo] art. 36 n.º 2 (vigor 1900-01-01). A preventive suspension/closure (n.º 1 c)) survives only if the board confirms it within five working days. -/
def measureSurvives (confirmedAfterWorkingDays : Option Nat) : Bool :=
  match confirmedAfterWorkingDays with
  | none => false
  | some d => d ≤ 5

theorem unconfirmed_lapses : measureSurvives none = false := rfl

end Law.Acts.DL_40_2015.P007
