import Law.Common

/-!
# Portaria 258/2013, annex (regulation on public financial support for health projects), batch 007

## Articles formalized
* 7: general eligibility of beneficiaries (a–e), with the three-year look-back on rescissions of public support.
* 9: mandatory contents of the opening notice (n.º 2 a–h) and the 30-day cap on the application period (n.º 2 f).
* 10: documents required with the application (n.º 5, and n.º 6 when there is training), training only as part of a
  wider project (n.º 4), and the 5-working-day correction window on pain of exclusion (n.º 7).
* 11: grounds for exclusion (n.º 1 a–d) and the 5-working-day hearing / regularisation window for b) and c) (n.º 2).
* 13: 15 working days for the consultative technical opinion (n.º 2).
* 14: composition of the selection committee (3 members, at most one external, only when justified; n.º 1–2),
  5 working days to answer the committee's requests on pain of exclusion (n.º 4), descending ranking (n.º 7).
* 15 and 33: signature of the contract within 5 working days of receipt, otherwise the procedure ends for that
  beneficiary and the next-ranked may be selected (15 n.º 4; 33); assignment of the contractual position (15 n.º 5).
* 18: reports due at most 30 days after the end of the period they cover (n.º 2).
* 21: grounds for reduction/suspension (n.º 1) and the 30-day cap on suspension, after which the funder may rescind
  (n.º 2).
* 22: grounds for rescission (n.º 1), refund of the amounts received with legal interest (n.º 2), and the
  20-working-day voluntary payment window before coercive collection (n.º 4).
* 25: refund of a negative annual balance within 30 working days of receipt of the communication, or carry-over
  when justified by delays not attributable to the beneficiary (n.º 5).
* 29: projects and applicants eligible for IPST support.
* 30: IPST intervention areas (n.º 1) and preferred target groups, incl. young people aged 18 to 34 (n.º 2).
* 34: distribution bands of the IPST envelope (n.º 2: 60–85 %, 5–15 %, 10–30 %) and the proportional split
  of the federations' share (n.º 4).

## Modelling choices and readings
* Working days are counted by the caller (a `Nat` of working days elapsed since the trigger); calendar-day periods
  (9 n.º 2 f, 18 n.º 2, 21) use `Date.toDays`. A period of N days is met when at most N days have elapsed.
* Judgments ("idoneidade", "devidamente fundamentados", "caso se justifique", "justifique fundadamente",
  "falsas declarações") are `Bool` inputs.
* 7 e): "nos três anos anteriores" is read as: the rescission date plus three years (same month/day) is after the
  application date.
* 11: 10 n.º 7 is read as qualifying 11 n.º 1 d): missing documents exclude only if not supplied within the
  5-working-day correction window (`excluded`). The literal reading of 11 n.º 1 d) alone (immediate exclusion) is
  `excludedLiteral`; the readings differ exactly when the documents were missing at submission and supplied in time
  (`art11_readings_differ`). For c), the hearing of n.º 2 lets the candidate prove regularisation within 5 working
  days; for b) the hearing does not cure, so `falseDeclaration` is the finding after the hearing.
* 21 n.º 1 b) "decorridos 30 dias": debts count once at least 30 days have passed since the funder's payment.
* 22 n.º 2: legal interest is simple interest at a parameter rate (milli-percent per year) on a 365-day year.
* 34 n.º 2: the three bands are read as a full distribution of the envelope (shares sum to 100 %). Shares are
  `Rate` in milli-percent (60 % = 60000). n.º 4 split is floored to whole cents.

## Notes (not findings)
* 34 n.º 2: the bands are jointly feasible, but tight at the top: giving a) its 85 % maximum forces b) and c) to
  their minima (5 % and 10 %) (`art34_a_max_forces_minima`); b) and c) can never both be at their maxima
  (`art34_b_c_not_both_max`).
* 34 n.º 4: with floor rounding the federations' split never exceeds the b) envelope (`art34_split_two_le`).
* 15 n.º 4 says "podendo a entidade beneficiária selecionar ... a entidade beneficiária que ficou graduada no lugar
  imediatamente seguinte"; the selecting party is evidently the funder (cf. 33). Drafting slip, no change of rule.
* 15 n.º 4 and 33 state the same 5-working-day rule (`art15_art33_agree`).
* 22 n.º 4 counts from "notificação do ato previsto no número anterior"; n.º 3 is the prior hearing, the act fixing
  the amount is that of n.º 2. Read as the notification of the rescission act; no rule changes.
* 21 n.º 2 adds a rescission ground (suspension beyond 30 days) on top of the 22 n.º 1 list
  (`rescissionAllowed`).
* 34 n.º 6 (non-reimbursable support) does not clash with 25 n.º 5 or 22 n.º 2: those return unspent balances and
  amounts lost by rescission.

## Left out
9 n.º 1 and 10 n.º 1–3 (publication and platform), 13 n.º 1, 14 n.º 3, 5, 6, 8, 9 (competence and procedure),
15 n.º 1–3 (contract parties and contents), 18 n.º 1, 3, 25 n.º 1–4 (financing modality), 34 n.º 1, 3, 5
(annual envelope, purposes of the federations' share, judgment factors).
-/

namespace Law.Acts.Portaria_258_2013.P007

open Law

/-- A period of `n` (working or calendar) days is met when at most `n` days have elapsed. -/
def withinDays (n elapsed : Nat) : Bool := elapsed ≤ n

/-! ## Art. 7 — general eligibility -/

/-- Source: Portaria 258/2013 [anexo] art. 7 (vigor 1900-01-01). Facts on an applicant entity. -/
structure Entity where
  /-- a) regularly constituted and registered/licensed/authorised where legally required. -/
  regularlyConstituted : Bool
  /-- b) suitability, organisational capacity and means (judgment). -/
  capable : Bool
  /-- c) organised accounting under the applicable law. -/
  organisedAccounts : Bool
  /-- d) in one of the impediments of art. 55 of the Código dos Contratos Públicos. -/
  cppImpediment : Bool
  /-- e) date of the last rescission of public financial support for breach, if any. -/
  lastRescission : Option Date

/-- Source: Portaria 258/2013 [anexo] art. 7 e) (vigor 1900-01-01). A rescission falls within the three years
before `t`. -/
def rescindedWithin3Years (r t : Date) : Bool :=
  r ≤ t && t.key < (Date.mk (r.y + 3) r.m r.d).key

/-- Source: Portaria 258/2013 [anexo] art. 7 (vigor 1900-01-01). Only entities meeting a)–e) may be financed. -/
def eligible (e : Entity) (applicationDate : Date) : Bool :=
  e.regularlyConstituted && e.capable && e.organisedAccounts && !e.cppImpediment &&
  (match e.lastRescission with
   | none => true
   | some r => !rescindedWithin3Years r applicationDate)

/-! ## Art. 9 — opening notice -/

/-- Source: Portaria 258/2013 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Mandatory contents of the notice. -/
structure Notice where
  modalityAndMaxDuration : Bool   -- a)
  objectAndAreas : Bool           -- b)
  globalAmount : Bool             -- c)
  financingModality : Bool        -- d)
  maxPercentage : Bool            -- e)
  publication : Date
  deadline : Date                 -- f)
  deliveryModality : Bool         -- g)
  selectionCriteria : Bool        -- h)

/-- Source: Portaria 258/2013 [anexo] art. 9 n.º 2 f) (vigor 1900-01-01). The application period may not exceed
30 days from publication of the notice. -/
def periodOk (n : Notice) : Bool :=
  n.publication ≤ n.deadline && withinDays 30 (n.deadline.toDays - n.publication.toDays)

/-- Source: Portaria 258/2013 [anexo] art. 9 n.º 2 (vigor 1900-01-01). The notice contains every mandatory item
a)–h) and respects the 30-day cap. -/
def noticeValid (n : Notice) : Bool :=
  n.modalityAndMaxDuration && n.objectAndAreas && n.globalAmount && n.financingModality &&
  n.maxPercentage && n.deliveryModality && n.selectionCriteria && periodOk n

/-! ## Art. 10 and 11 — application, correction and exclusion -/

/-- Source: Portaria 258/2013 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Training is fundable only inside a wider
project and with complementary relevance to the base project. -/
def trainingFundable (partOfWiderProject complementaryRelevance : Bool) : Bool :=
  partOfWiderProject && complementaryRelevance

/-- Source: Portaria 258/2013 [anexo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). Documents supplied with the
application. -/
structure Documents where
  generalDocs : Bool              -- n.º 5 a)–i) and those required by the notice
  hasTraining : Bool
  trainingDocs : Bool             -- n.º 6 a)–c)

/-- Source: Portaria 258/2013 [anexo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). The application is fully instructed;
training documents are needed only when the project includes training. -/
def docsComplete (d : Documents) : Bool :=
  d.generalDocs && (!d.hasTraining || d.trainingDocs)

/-- Source: Portaria 258/2013 [anexo] art. 11 (vigor 1900-01-01). Facts relevant to exclusion. -/
structure Candidature where
  onTime : Bool                         -- 11 n.º 1 a)
  falseDeclaration : Bool               -- 11 n.º 1 b), as found after the hearing of n.º 2
  financiallyRegular : Bool             -- 11 n.º 1 c), at submission
  /-- 11 n.º 2: working days after the notice of intention to exclude in which regularisation was proved. -/
  regularisedAfter : Option Nat
  docs : Documents                      -- 11 n.º 1 d), at submission
  /-- 10 n.º 7: working days after the correction notice in which the omissions were supplied. -/
  suppliedAfter : Option Nat

/-- Source: Portaria 258/2013 [anexo] art. 10 n.º 7 (vigor 1900-01-01). Omissions supplied within 5 working days. -/
def suppliedInTime (c : Candidature) : Bool :=
  match c.suppliedAfter with
  | some k => withinDays 5 k
  | none => false

/-- Source: Portaria 258/2013 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Regularisation proved within 5 working days. -/
def regularisedInTime (c : Candidature) : Bool :=
  match c.regularisedAfter with
  | some k => withinDays 5 k
  | none => false

/-- Source: Portaria 258/2013 [anexo] art. 11 n.º 1, n.º 2 (vigor 1900-01-01). Exclusion, with 10 n.º 7 qualifying
d) and the n.º 2 window curing c). -/
def excluded (c : Candidature) : Bool :=
  !c.onTime || c.falseDeclaration ||
  (!c.financiallyRegular && !regularisedInTime c) ||
  (!docsComplete c.docs && !suppliedInTime c)

/-- Source: Portaria 258/2013 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Literal reading of n.º 1 d) alone:
documents missing at submission exclude at once. -/
def excludedLiteral (c : Candidature) : Bool :=
  !c.onTime || c.falseDeclaration ||
  (!c.financiallyRegular && !regularisedInTime c) || !docsComplete c.docs

/-- A late application is excluded whatever else holds (11 n.º 1 a) has no cure). -/
theorem art11_late_always_excluded (c : Candidature) (h : c.onTime = false) : excluded c = true := by
  simp [excluded, h]

/-- The two readings of 11 n.º 1 d) differ exactly when documents were missing and supplied within 5 working days
(and no other ground applies). -/
theorem art11_readings_differ (c : Candidature) :
    excluded c ≠ excludedLiteral c ↔
      (c.onTime = true ∧ c.falseDeclaration = false ∧
       (c.financiallyRegular || regularisedInTime c) = true ∧
       docsComplete c.docs = false ∧ suppliedInTime c = true) := by
  unfold excluded excludedLiteral
  generalize c.onTime = a, c.falseDeclaration = b, c.financiallyRegular = f,
    regularisedInTime c = r, docsComplete c.docs = d, suppliedInTime c = s
  cases a <;> cases b <;> cases f <;> cases r <;> cases d <;> cases s <;> decide

/-! ## Art. 13 and 14 — appraisal and selection -/

/-- Source: Portaria 258/2013 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The consultative opinion is due within 15
working days of receipt of the request. -/
def opinionTimely (workingDaysElapsed : Nat) : Bool := withinDays 15 workingDaysElapsed

/-- Source: Portaria 258/2013 [anexo] art. 14 n.º 1, n.º 2 (vigor 1900-01-01). Selection committee composition. -/
structure Committee where
  members : Nat
  external : Nat
  externalJustified : Bool

/-- Source: Portaria 258/2013 [anexo] art. 14 n.º 1, n.º 2 (vigor 1900-01-01). Exactly 3 members; at most one from
an external entity, and only when the programme's specificities justify it. -/
def committeeValid (k : Committee) : Bool :=
  k.members == 3 && k.external ≤ 1 && (k.external == 0 || k.externalJustified)

/-- Source: Portaria 258/2013 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Excluded for not answering the committee's
request within 5 working days. -/
def excludedForNoAnswer (answeredAfter : Option Nat) : Bool :=
  match answeredAfter with
  | some k => !withinDays 5 k
  | none => true

/-- Source: Portaria 258/2013 [anexo] art. 14 n.º 7 (vigor 1900-01-01). The classification list is in decreasing
order of score from the highest. -/
def rankedDescending : List Nat → Bool
  | a :: b :: rest => b ≤ a && rankedDescending (b :: rest)
  | _ => true

/-! ## Art. 15 and 33 — contract -/

/-- Source: Portaria 258/2013 [anexo] art. 15 n.º 4 (vigor 1900-01-01). The procedure ends for the beneficiary if
it does not sign within 5 working days of receipt. -/
def procedureEnds15 (signedAfter : Option Nat) : Bool :=
  match signedAfter with
  | some k => !withinDays 5 k
  | none => true

/-- Source: Portaria 258/2013 [anexo] art. 33 (vigor 1900-01-01). Same rule for IPST: signature within 5 working
days of receipt, on pain of the procedure ending for the beneficiary. -/
def procedureEnds33 (signedAfter : Option Nat) : Bool :=
  match signedAfter with
  | some k => decide (5 < k)
  | none => true

theorem art15_art33_agree (s : Option Nat) : procedureEnds15 s = procedureEnds33 s := by
  cases s with
  | none => rfl
  | some k =>
    simp only [procedureEnds15, procedureEnds33, withinDays]
    by_cases h : k ≤ 5
    · simp [h]
    · simp [h]; omega

/-- Source: Portaria 258/2013 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Candidate the funder may select after the
procedure ended for the one at position `i` of the ranking: the one graded immediately after. -/
def fallbackCandidate {α : Type} (ranking : List α) (i : Nat) : Option α := ranking[i + 1]?

/-- Source: Portaria 258/2013 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Assignment of the contractual position needs
duly reasoned grounds and the funder's approval. -/
def assignmentAllowed (reasoned approved : Bool) : Bool := reasoned && approved

/-! ## Art. 18 — reports -/

/-- Source: Portaria 258/2013 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Interim and final reports are due at most
30 days after the end of the period they cover. -/
def reportTimely (periodEnd delivered : Date) : Bool :=
  delivered.toDays ≤ periodEnd.toDays + 30

/-! ## Art. 21 and 22 — reduction, suspension, rescission -/

/-- Source: Portaria 258/2013 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Grounds for reduction or suspension. -/
structure ReductionFacts where
  /-- a) partial non-execution or distortion without compromising the main objectives. -/
  partialNonExecution : Bool
  mainObjectivesCompromised : Bool
  /-- b) debts on approved costs, and days since the funder paid those expenses. -/
  debtsOnApprovedCosts : Bool
  daysSinceFunderPayment : Nat
  /-- c) organisational or accounting deficiencies endangering execution. -/
  seriousDeficiencies : Bool

/-- Source: Portaria 258/2013 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The funder may reduce or suspend. -/
def mayReduceOrSuspend (f : ReductionFacts) : Bool :=
  (f.partialNonExecution && !f.mainObjectivesCompromised) ||
  (f.debtsOnApprovedCosts && 30 ≤ f.daysSinceFunderPayment) ||
  f.seriousDeficiencies

/-- Source: Portaria 258/2013 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Grounds for rescission a)–d). -/
structure RescissionFacts where
  objectivesOrObligationsBreached : Bool   -- a)
  legalFiscalBreachImputable : Bool        -- b)
  fundsMisused : Bool                      -- c)
  falseOrRefusedInformation : Bool         -- d)

/-- Source: Portaria 258/2013 [anexo] art. 21 n.º 2, art. 22 n.º 1 (vigor 1900-01-01). The funder may rescind on
an art. 22 n.º 1 ground, or when a suspension exceeds 30 days. -/
def rescissionAllowed (g : RescissionFacts) (suspensionDays : Nat) : Bool :=
  g.objectivesOrObligationsBreached || g.legalFiscalBreachImputable || g.fundsMisused ||
  g.falseOrRefusedInformation || !withinDays 30 suspensionDays

/-- Source: Portaria 258/2013 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Refund on rescission: amounts received plus
simple legal interest (`rate` in milli-percent per year, 365-day year), floored to cents. -/
def refundDue (received : Cents) (rate : Rate) (days : Nat) : Cents :=
  received + received * rate * days / (100000 * 365)

/-- Source: Portaria 258/2013 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Coercive collection (art. 155 CPA) applies
when the refund is not paid voluntarily within 20 working days of the notification. -/
def coerciveCollection (paidAfter : Option Nat) : Bool :=
  match paidAfter with
  | some k => !withinDays 20 k
  | none => true

theorem art22_refund_ge_received (received : Cents) (rate : Rate) (days : Nat)
    (h1 : 0 ≤ received) (h2 : 0 ≤ rate) : received ≤ refundDue received rate days := by
  unfold refundDue
  simp only [Cents, Rate] at *
  have : 0 ≤ received * rate * (days : Int) :=
    Int.mul_nonneg (Int.mul_nonneg h1 h2) (Int.natCast_nonneg _)
  exact Int.le_add_of_nonneg_right (Int.ediv_nonneg this (by decide))

/-! ## Art. 25 — negative balance -/

/-- Source: Portaria 258/2013 [anexo] art. 25 n.º 5 (vigor 1900-01-01). Outcome for a debit balance. -/
inductive BalanceOutcome
  | carriedOver
  | refundedInTime
  | overdue
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2013 [anexo] art. 25 n.º 5 (vigor 1900-01-01). The debit balance is returned within 30
working days of receipt of the communication, unless the beneficiary justifies that it stems from non-imputable
delays in actions carried into the next year, in which case it may carry over. -/
def balanceOutcome (justifiedNonImputableDelay : Bool) (refundedAfter : Option Nat) : BalanceOutcome :=
  if justifiedNonImputableDelay then .carriedOver
  else match refundedAfter with
    | some k => if withinDays 30 k then .refundedInTime else .overdue
    | none => .overdue

/-! ## Art. 29, 30 — IPST projects -/

/-- Source: Portaria 258/2013 [anexo] art. 29 (vigor 1900-01-01). Applicant types for IPST support. -/
inductive Applicant
  | privateNonProfit
  | federationOfNonProfits
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2013 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Intervention areas for blood donation. -/
inductive Area
  | information
  | awareness
  | education
  | collectionSessions
  deriving DecidableEq, Repr

/-- Source: Portaria 258/2013 [anexo] art. 29, art. 30 n.º 1 (vigor 1900-01-01). IPST may support annual projects,
or projects shorter than a year in a blood-donation area, from private non-profits or their federations. Any
`Area` value is one of the four areas of art. 30 n.º 1. -/
def ipstEligible (a : Applicant) (durationMonths : Nat) (_area : Area) : Bool :=
  a != .other && (durationMonths == 12 || durationMonths < 12)

/-- Source: Portaria 258/2013 [anexo] art. 30 n.º 2 b) (vigor 1900-01-01). Preferred target group: young people
aged 18 to 34 (inclusive). -/
def youngTarget (age : Nat) : Bool := 18 ≤ age && age ≤ 34

/-! ## Art. 34 — distribution of the IPST envelope -/

/-- Source: Portaria 258/2013 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Shares (milli-percent) of the envelope for
a) annual projects of non-profits, b) annual projects of federations, c) projects shorter than a year. -/
structure Allocation where
  a : Rate
  b : Rate
  c : Rate

/-- Source: Portaria 258/2013 [anexo] art. 34 n.º 2 (vigor 1900-01-01). a) 60–85 %, b) 5–15 %, c) 10–30 %, summing
to the whole envelope. -/
def allocationValid (x : Allocation) : Prop :=
  60000 ≤ x.a ∧ x.a ≤ 85000 ∧ 5000 ≤ x.b ∧ x.b ≤ 15000 ∧ 10000 ≤ x.c ∧ x.c ≤ 30000 ∧
  x.a + x.b + x.c = 100000

theorem art34_feasible : allocationValid ⟨70000, 10000, 20000⟩ := by
  unfold allocationValid; decide

theorem art34_a_max_forces_minima (x : Allocation) (h : allocationValid x) (ha : x.a = 85000) :
    x.b = 5000 ∧ x.c = 10000 := by
  unfold allocationValid Rate at *; omega

theorem art34_b_c_not_both_max (x : Allocation) (h : allocationValid x) :
    ¬ (x.b = 15000 ∧ x.c = 30000) := by
  unfold allocationValid Rate at *; omega

/-- Source: Portaria 258/2013 [anexo] art. 34 n.º 4 (vigor 1900-01-01). With several federations, the b) amount is
split in proportion to the number of member non-profits (floored to cents). -/
def federationShare (bAmount : Nat) (members totalMembers : Nat) : Nat :=
  bAmount * members / totalMembers

theorem art34_split_two_le (s n1 n2 : Nat) :
    federationShare s n1 (n1 + n2) + federationShare s n2 (n1 + n2) ≤ s := by
  unfold federationShare
  rcases Nat.eq_zero_or_pos (n1 + n2) with h | h
  · simp [h]
  · have key : (s * n1 / (n1 + n2) + s * n2 / (n1 + n2)) * (n1 + n2) ≤ s * (n1 + n2) := by
      rw [Nat.add_mul, Nat.mul_add s n1 n2]
      exact Nat.add_le_add (Nat.div_mul_le_self (s * n1) (n1 + n2)) (Nat.div_mul_le_self (s * n2) (n1 + n2))
    exact Nat.le_of_mul_le_mul_right key h

end Law.Acts.Portaria_258_2013.P007
