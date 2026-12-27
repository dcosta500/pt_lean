import Law.Common
import Law.Prazos.Counting

/-!
# Estatuto do Agente da Cooperação (Lei 13/2004): deadlines, contracts, social protection, project team

## Articles formalized
Lei 13/2004 [decreto] art. 5 (employer's answer to the recruitment request, tacit approval), 11 (duration and
renewal of cooperation contracts, advisers, humanitarian aid), 12 (renewal notice and tacit authorization),
13 (cessation, rescission: reimbursement and indemnity), 15 (transport and baggage), 17 (social protection:
voluntary social insurance, who registers and pays, contribution base, emigrant benefits), 19 (guarantees of
public employees: holidays on return, seniority, leave for the partner), 23 n.º 2 (school admission support:
beneficiary class); [anexo] art. 3 (project manager: procurement above 50 000 €) and 4 (project coordinator:
5 000 € monthly petty cash, procurement up to 50 000 € without authorization).

## Modelling choices and readings
* Art. 5: "dias úteis" are counted with `addC C.biz` of `Law.Prazos.Counting` (start day excluded). The shorter
  period of n.º 3 ("imperativa urgência") is an optional input, used only when it is actually shorter than 10.
  A refusal without grounds (n.º 2 "deverá ser devidamente fundamentada") is kept as its own outcome
  (`defectiveRefusal`): the text does not say it counts as consent.
* Art. 11 and 12 count in months / calendar days on abstract numbers; art. 12 states no counting rule, so the
  30-day periods are nominal (notice day + 30).
* Art. 11 n.º 1, renewal "até ao seu termo ou por período idêntico ao do contrato inicial": a renewal is allowed
  if it does not go past the extended project term, or if it equals the initial duration.
* Art. 13 n.º 3: reimbursement = expenses × months remaining / months of the (initial or renewal) period, exact
  integer division of cents is not said by the statute; we keep the exact pair and also a floor version.
  n.º 4: indemnity = max(months remaining, 3) × monthly pay and allowances, plus travel/baggage costs.
* Art. 19 n.º 1 b): annual holiday entitlement is a parameter (LTFP, outside the batch); proportionality is by
  months of service out of 12, floor.
* "há mais de dois anos" (art. 19 n.º 3, 23 n.º 2) is counted from the day the couple began to live
  together to the day of assessment, from date to date (DL 47344/1966 [anexo] art. 279 c)): from the
  day after the one on which the two years end. The same `partnerQualifies` is used for both.

## Notes (not findings)
* Art. 12 n.º 2 speaks of renewal of the "requisição" and communication to the "IPAD", and art. 17 n.ºs 5 and 8
  still name the IPAD, while art. 15 n.º 4 and 11 n.º 4 name the Camões, I. P.: unrevised names, no rule changes.
* Art. 12 sets no consequence for a notice given less than 30 days before expiry; then the employer's 30-day
  window ends after the contract has lapsed (`late_notice_window_past_expiry`). With a timely notice the window
  always closes no later than expiry (`timely_notice_window_before_expiry`).
* Art. 11 n.º 1: a renewal "por período idêntico ao do contrato inicial" may run beyond the extended project term
  (`identical_renewal_can_exceed_project`), against the first words of n.º 1 (contracts last the project). Read
  as an alternative the statute allows; noted, not a finding.
* Art. 13 n.º 4: the 3-month floor applies even when the contract had days left (`indemnity_floor_at_end`).
* Anexo art. 3 f) / 4 e): the 50 000 € threshold splits procurement with no gap or overlap
  (`procurement_split_exact`).

## Findings
None.

## Left out
Art. 17 n.º 9–10 (private insurance conditions by portaria; authorization of insurance contracts), art. 19 n.º 1
a) (right to apply to promotion competitions), art. 23 n.º 1 (equivalence by Ministry of Education rules), the
other functions listed in anexo art. 3 n.º 3 and 4 n.º 2 (no decidable condition).
-/

namespace Law.Acts.Lei_13_2004.P007

open Law Law.Prazos

/-! ## Art. 5 — answer of the employer -/

/-- Kind of cooperation action. -/
inductive Action where
  | ordinary
  | humanitarian
  deriving DecidableEq, Repr

/-- Source: Lei 13/2004 [decreto] art. 5 n.º 1, n.º 3 (vigor 2018-06-22). Period (business days) for the employer to
answer the request of art. 4 n.º 2: 15, or 10 for humanitarian aid, or a shorter period fixed under imperative
urgency. -/
def answerPeriod (a : Action) (urgentFixed : Option Nat) : Nat :=
  match a with
  | .ordinary => 15
  | .humanitarian =>
    match urgentFixed with
    | some k => if k < 10 then k else 10
    | none => 10

/-- Source: Lei 13/2004 [decreto] art. 5 n.º 1, n.º 3 (vigor 2018-06-22). Last day of the answer period, business
days counted from the request day (excluded). -/
def answerDeadline (C : Cal) (a : Action) (urgentFixed : Option Nat) (request : Nat) : Nat :=
  addC C.biz request (answerPeriod a urgentFixed)

/-- The employer's answer, if any, with its day. -/
inductive Answer where
  | none
  | consent (day : Nat)
  | refusal (day : Nat) (grounded : Bool)

inductive Outcome where
  | consented
  | tacitApproval
  | refused
  /-- Refusal without the grounds required by n.º 2: the text does not say what follows. -/
  | defectiveRefusal
  deriving DecidableEq, Repr

/-- Source: Lei 13/2004 [decreto] art. 5 n.º 1, n.º 2 (vigor 2018-06-22). An answer within the period decides; no
answer within the period means "deferimento tácito"; a refusal must be grounded. -/
def answerOutcome (deadline : Nat) : Answer → Outcome
  | .none => .tacitApproval
  | .consent d => if d ≤ deadline then .consented else .tacitApproval
  | .refusal d g =>
    if d ≤ deadline then (if g then .refused else .defectiveRefusal) else .tacitApproval

/-- Humanitarian aid never has a longer period than ordinary actions. -/
theorem humanitarian_period_shorter (u : Option Nat) :
    answerPeriod .humanitarian u < answerPeriod .ordinary none := by
  unfold answerPeriod; cases u with
  | none => decide
  | some k => simp only; split <;> omega

/-- A late refusal, however grounded, does not stop the tacit approval. -/
theorem late_refusal_tacit (dl d : Nat) (g : Bool) (h : dl < d) :
    answerOutcome dl (.refusal d g) = .tacitApproval := by
  simp [answerOutcome]; omega

/-! ## Art. 11 — duration of contracts (months) -/

/-- Source: Lei 13/2004 [decreto] art. 11 n.º 1 (vigor 2018-06-22). The initial contract lasts the project, unless
the contracting entity fixes a shorter duration. -/
def initialDuration (project : Nat) (shorter : Option Nat) : Nat :=
  match shorter with
  | some k => min k project
  | none => project

/-- Source: Lei 13/2004 [decreto] art. 11 n.º 1 (vigor 2018-06-22). A renewal needs an extension of the project and
runs up to the (extended) project term or for the same period as the initial contract.
`remaining` = months from the end of the current contract to the extended project term. -/
def renewalAllowed (projectExtended : Bool) (initial remaining r : Nat) : Bool :=
  projectExtended && (decide (r ≤ remaining) || r == initial)

/-- Source: Lei 13/2004 [decreto] art. 11 n.º 2, n.º 3 (vigor 2018-06-22). After the contracts and renewals end, a
new contract with the same agent needs a different project or a different category in the same project (also for
advisers, "com as devidas adaptações"). -/
def newContractAllowed (distinctProject differentCategory : Bool) : Bool :=
  distinctProject || differentCategory

/-- Source: Lei 13/2004 [decreto] art. 11 n.º 3 (vigor 2018-06-22). Advisers ("assessores da cooperação"): at most
three years (36 months), extendable up to the same period. -/
def adviserOk (initial extension : Nat) : Bool :=
  decide (initial ≤ 36) && decide (extension ≤ 36)

/-- Source: Lei 13/2004 [decreto] art. 11 n.º 4 (vigor 2018-06-22). Humanitarian aid contracts: at most six months,
unless justified by the promoter/executor and approved by the minister on proposal of the Camões, I. P. -/
def humanitarianOk (months : Nat) (justified approved : Bool) : Bool :=
  decide (months ≤ 6) || (justified && approved)

/-- An adviser can serve at most 72 months under one contract with its extension. -/
theorem adviser_total_le (i e : Nat) (h : adviserOk i e = true) : i + e ≤ 72 := by
  simp [adviserOk] at h; omega

/-- The "identical period" branch can carry a renewal past the extended project term. -/
theorem identical_renewal_can_exceed_project :
    renewalAllowed true 24 6 24 = true ∧ 24 > 6 := by decide

/-! ## Art. 12 — renewal notice (days) -/

/-- Source: Lei 13/2004 [decreto] art. 12 n.º 1 (vigor 2018-06-22). The promoter/executor, with the agent's written
agreement, must notify the employer at least 30 days before the contract lapses. -/
def renewalNoticeOk (writtenAgreement : Bool) (notice expiry : Nat) : Bool :=
  writtenAgreement && decide (notice + 30 ≤ expiry)

/-- Source: Lei 13/2004 [decreto] art. 12 n.º 2 (vigor 2018-06-22). The renewal is tacitly authorized unless the
employer communicates a grounded refusal within 30 days of the notice. -/
def renewalAuthorized (notice : Nat) (refusal : Option (Nat × Bool)) : Bool :=
  match refusal with
  | some (d, grounded) => !(decide (d ≤ notice + 30) && grounded)
  | none => true

theorem timely_notice_window_before_expiry (a : Bool) (n e : Nat) (h : renewalNoticeOk a n e = true) :
    n + 30 ≤ e := by
  simp [renewalNoticeOk] at h; omega

/-- With a late notice (10 days before expiry) the employer's window closes 20 days after the contract lapsed. -/
theorem late_notice_window_past_expiry :
    renewalNoticeOk true 90 100 = false ∧ 90 + 30 = 100 + 20 := by decide

/-! ## Art. 13 — cessation -/

inductive Cessation where
  | term
  | agreement (written : Bool)
  | impossibility (days : Nat)
  | rescission (byAgent justCause : Bool)

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 1, n.º 2 (vigor 2018-06-22). Causes that end the contract: term of the
initial period or renewal; written agreement; supervening impossibility for more than 60 days; rescission with
just cause by either party (rescission without just cause still ends it, with the effects of n.ºs 3–4). -/
def ends : Cessation → Bool
  | .term => true
  | .agreement w => w
  | .impossibility d => decide (d > 60)
  | .rescission _ _ => true

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 3 (vigor 2018-06-22). Rescission by the agent without just cause, or by
the entity with just cause, makes the agent reimburse expenses. -/
def agentReimburses (byAgent justCause : Bool) : Bool :=
  (byAgent && !justCause) || (!byAgent && justCause)

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 4 (vigor 2018-06-22). Rescission by the agent with just cause, or by
the entity without just cause, gives the agent an indemnity. -/
def agentIndemnified (byAgent justCause : Bool) : Bool :=
  (byAgent && justCause) || (!byAgent && !justCause)

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 3 (vigor 2018-06-22). Reimbursement of travel, baggage and allowances
in proportion to the months missing to complete the period; floor of the exact quotient (rounding unstated). -/
def reimbursement (expenses : Nat) (monthsLeft periodMonths : Nat) : Nat :=
  expenses * (min monthsLeft periodMonths) / periodMonths

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 4 (vigor 2018-06-22). Indemnity equal to pay and allowances due until
the term, not less than three months, plus travel and baggage expenses. -/
def indemnity (monthlyPay monthsLeft travel : Nat) : Nat :=
  monthlyPay * max monthsLeft 3 + travel

/-- Source: Lei 13/2004 [decreto] art. 13 n.º 5 (vigor 2018-06-22). Cessation other than by mere lapse of the term must
be communicated to the IPAD. -/
def mustCommunicate : Cessation → Bool
  | .term => false
  | _ => true

/-- Every rescission has exactly one of the two money consequences. -/
theorem rescission_exactly_one (a j : Bool) :
    agentReimburses a j = !agentIndemnified a j := by
  cases a <;> cases j <;> rfl

theorem reimbursement_le (e l p : Nat) : reimbursement e l p ≤ e := by
  unfold reimbursement
  rcases Nat.eq_zero_or_pos p with h | h
  · simp [h]
  · have h1 : e * min l p ≤ p * e := by
      rw [Nat.mul_comm p e]; exact Nat.mul_le_mul_left e (Nat.min_le_right l p)
    exact Nat.div_le_of_le_mul h1

theorem indemnity_floor (m l t : Nat) : 3 * m + t ≤ indemnity m l t := by
  unfold indemnity
  have : 3 ≤ max l 3 := Nat.le_max_right l 3
  have := Nat.mul_le_mul_left m this
  rw [Nat.mul_comm 3 m]; omega

/-- With no full month left, the agent still gets three months. -/
theorem indemnity_floor_at_end (m t : Nat) : indemnity m 0 t = 3 * m + t := by
  simp [indemnity, Nat.mul_comm]

/-- Impossibility of exactly 60 days does not end the contract. -/
theorem impossibility_cliff : ends (.impossibility 60) = false ∧ ends (.impossibility 61) = true := by decide

/-! ## Art. 15 — transport -/

/-- Source: Lei 13/2004 [decreto] art. 15 n.º 3 (vigor 2018-06-22). Excess baggage covered up to 30 kg. -/
def coveredBaggageKg (excessKg : Nat) : Nat := min excessKg 30

inductive Payer where
  | promoter
  | portugueseState
  | receivingEntity
  deriving DecidableEq, Repr

/-- Source: Lei 13/2004 [decreto] art. 15 n.º 1, n.º 4 (vigor 2018-06-22). Transport and baggage at start and end are
paid by the promoter/executor; when pay is borne by the receiving State (art. 14 n.º 3) the Portuguese State, via
the Camões, I. P., pays if the receiving entity does not. `art14n3` = remuneration borne by the receiving entity. -/
def transportPayer (art14n3 receiverPays : Bool) : Payer :=
  if art14n3 then (if receiverPays then .receivingEntity else .portugueseState) else .promoter

/-- Source: Lei 13/2004 [decreto] art. 15 n.º 2 (vigor 2018-06-22). Air travel, economy class, cheapest fare for the
season and destination: a fare is eligible if economy and not above the cheapest fare. -/
def fareEligible (air economy : Bool) (fare cheapest : Nat) : Bool :=
  air && economy && decide (fare ≤ cheapest)

/-! ## Art. 17 — social protection -/

/-- Source: Lei 13/2004 [decreto] art. 17 n.º 1, n.º 2 (vigor 2018-06-22). Agents not covered by a compulsory scheme,
or covered but not contributing, are compulsorily enrolled in voluntary social insurance during the contract;
others keep their compulsory scheme. -/
def mustEnrolSSV (inCompulsoryScheme contributing : Bool) : Bool :=
  !inCompulsoryScheme || !contributing

/-- Source: Lei 13/2004 [decreto] art. 17 n.º 3, n.º 4, n.º 5 (vigor 2018-06-22). Who registers the agent in the SSV
and bears contributions: the promoter/executor, or the Portuguese State in the case of art. 14 n.º 3. -/
def ssvResponsible (art14n3 : Bool) : Payer :=
  if art14n3 then .portugueseState else .promoter

/-- Source: Lei 13/2004 [decreto] art. 17 n.º 6, n.º 7 (vigor 2018-06-22). Contribution base: for agents in the
general employee or public service scheme, the pay just before the contract (updated); for SSV enrolment, three
times the national minimum wage (parameter). -/
def contributionBase (ssv : Bool) (priorPayUpdated minWage : Cents) : Cents :=
  if ssv then 3 * minWage else priorPayUpdated

/-- Source: Lei 13/2004 [decreto] art. 17 n.º 11 (vigor 2018-06-22). Contracts longer than two years (24 months)
extend the benefits for emigrants to the agent. -/
def emigrantBenefits (contractMonths : Nat) : Bool := decide (contractMonths > 24)

/-! ## Art. 19 and 23 — public employees, family -/

/-- Source: Lei 13/2004 [decreto] art. 19 n.º 1 b) (vigor 2018-06-22). Holidays in the year of return (proportional to
service in the year of joining) and in the next year (proportional to service in the year of return), plus
accumulated holidays. `annual` = full yearly entitlement (parameter). -/
def holidaysOnReturn (annual monthsJoinYear monthsReturnYear accumulated : Nat) : Nat × Nat :=
  (annual * min monthsJoinYear 12 / 12 + accumulated, annual * min monthsReturnYear 12 / 12)

/-- Source: Lei 13/2004 [decreto] art. 19 n.º 2 (vigor 2018-06-22). Service as agent counts for all legal purposes
as if served in the original post. -/
def countedService (originalPost cooperation : Nat) : Nat := originalPost + cooperation

/-- Source: Lei 13/2004 [decreto] art. 19 n.º 3 (vigor 2018-06-22); Lei 13/2004 [decreto] art. 23 n.º 2 (vigor 1900-01-01).
A spouse, or a partner living with the agent in a similar situation for more than two years. -/
def partnerQualifies (spouse : Bool) (cohabitingSince : Option Date) (today : Date) : Bool :=
  spouse || cohabitingSince.any fun d => decide (addMonths d 24 < today)

/-- Source: Lei 13/2004 [decreto] art. 19 n.º 3 (vigor 2018-06-22). Leave without pay to accompany the agent may be
granted (discretion: `granted`) to a qualifying partner holding a public employment bond. -/
def accompanyLeave (spouse : Bool) (cohabitingSince : Option Date) (today : Date)
    (publicBond granted : Bool) : Bool :=
  partnerQualifies spouse cohabitingSince today && publicBond && granted

theorem holidays_le_annual (a j r acc : Nat) :
    (holidaysOnReturn a j r acc).2 ≤ a ∧ (holidaysOnReturn a j r acc).1 ≤ a + acc := by
  unfold holidaysOnReturn
  have h1 : a * min r 12 ≤ a * 12 := Nat.mul_le_mul_left a (Nat.min_le_right r 12)
  have h2 : a * min j 12 ≤ a * 12 := Nat.mul_le_mul_left a (Nat.min_le_right j 12)
  have h3 := Nat.div_le_div_right (c := 12) h1
  have h4 := Nat.div_le_div_right (c := 12) h2
  simp only [Nat.mul_div_cancel a (by decide : 0 < 12)] at h3 h4
  constructor <;> simp only <;> omega

/-- Up to the last day of the two years, a partner does not qualify. -/
theorem partner_exactly_two_years_out (since today : Date) (h : ¬ addMonths since 24 < today) :
    partnerQualifies false (some since) today = false := by
  simp [partnerQualifies, h]

/-- Living together since 10 January 2024: qualifies from 11 January 2026 on. -/
example : [10, 11].map (fun d => partnerQualifies false (some ⟨2024, 1, 10⟩) ⟨2026, 1, d⟩) =
    [false, true] := by decide

/-! ## Anexo I art. 3 and 4 — project team -/

/-- Source: Lei 13/2004 [anexo] art. 4 n.º 2 d) (vigor 2018-06-22). Petty cash managed by the coordinator: at most
5 000 € a month (cents). -/
def pettyCashOk (monthly : Cents) : Bool := decide (0 ≤ monthly ∧ monthly ≤ 500000)

/-- Who conducts a procurement. -/
inductive Procurer where
  | coordinatorAlone
  | managerOnCoordinatorProposal
  deriving DecidableEq, Repr

/-- Source: Lei 13/2004 [anexo] art. 3 n.º 3 f) (vigor 2018-06-22); Lei 13/2004 [anexo] art. 4 n.º 2 e) (vigor 2018-06-22).
Up to 50 000 € the coordinator buys without prior authorization; above it the manager promotes the procedure on
the coordinator's proposal. Without a manager post (art. 4 n.º 2 k)) the coordinator exercises the manager's
functions. -/
def procurer (amount : Cents) : Procurer :=
  if amount ≤ 5000000 then .coordinatorAlone else .managerOnCoordinatorProposal

/-- Source: Lei 13/2004 [anexo] art. 4 n.º 2 k) (vigor 2018-06-22). The person acting as manager. -/
def actingManagerIsCoordinator (teamHasManager : Bool) : Bool := !teamHasManager

/-- Exactly one rule applies to each amount: "não exceda 50.000" vs "superior a 50.000". -/
theorem procurement_split_exact (x : Cents) :
    (procurer x = .coordinatorAlone ↔ x ≤ 5000000) ∧
    (procurer x = .managerOnCoordinatorProposal ↔ 5000000 < x) := by
  unfold procurer; constructor <;> split <;> simp_all <;> omega

end Law.Acts.Lei_13_2004.P007
