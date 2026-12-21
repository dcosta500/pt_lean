import Law.Common

/-!
# Portaria 43/2016 — national rules for the Internal Security Fund (FSI), batch 007

## Articles formalized (all, [corpo])
4 (subsidies, 75 % cap, exceptional 90 %), 5 (Technical Assistance up to 100 %, on invitation),
8 (delegation contract within 5 days of publication), 16 (return of the grant agreement in 15 calendar days,
extension), 19 (ineligible expenses, built land above 10 %), 20 (50 % pre-financing, 95 % interim ceiling,
5 % balance, payment conditions), 22 (reimbursement claims: from start, first within 90 days of
pre-financing, ≤ 90 days between claims), 23 (balance claim within 45 days of completion),
26 (document retention 5 years from programme closure), 29 (review of balance decision within the same window),
30 (suspension grounds, ≤ 30-day cure period, revocation), 33 (restitution, compensation, interest start),
35 (caducidade), 37 (default ≥ 5 working days, in-person by 18:00 / registered post by the last day).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentage caps are checked exactly by cross
  multiplication (`amount * 100000 ≤ base * rate`), with no rounding.
* Arts. 8, 22, 23 do not say whether days are calendar or working days (arts. 16, 30, 33, 35 say
  "corridos"/"seguidos"). Arts. 22 / 23 take the elapsed day count as an input (the caller counts); art. 8 is
  also given in its calendar reading (`delegationDeadlineCalendar` = 2016-03-16).
* Art. 19 c) "por um montante superior a 10 %": two readings are encoded — only the excess above 10 % is
  ineligible (`builtLandIneligibleExcess`) or the whole acquisition is (`builtLandIneligibleWhole`);
  `builtLand_readings_differ` gives the gap. The 10 % base ("total das despesas elegíveis do projeto") is an
  input, to avoid the circularity of the base containing the land itself.
* Art. 20 n.º 1 "Na medida das disponibilidades" (cash availability) is not modelled: the caps are ceilings.
* Art. 26 / 29 "cinco anos": calendar anniversary (`plusYears`, no 29 February normalisation).
* Art. 37 n.º 2 "até às 18:00 horas" read inclusively (18:00 is on time); platform submissions have no
  stated hour, only the last day.
* Judgment calls ("devidamente justificadas", "devidamente fundamentados", "deficiência grave") are Bool inputs.

## Findings
* `extension_does_not_save_from_caducidade` (depends on the reading): art. 35 a) makes the approval
  lapse on non-return of the grant agreement "no prazo de 15 dias seguidos a contar da notificação",
  while art. 16 n.º 3 lets the Autoridade Responsável extend that very period. If art. 35 a) counts
  only the initial 15 days, a beneficiary who returns the agreement within a granted extension
  complies with art. 16 and still loses the approval. If it counts the period of art. 16 as
  extended, the approval does not lapse and the defect disappears. `caducidade` encodes the first
  reading.

## Notes (not findings)
* Art. 19 c) excludes built land only "quando o terreno for necessário à execução do projeto"; land not needed
  for the project is not caught by c) at all (presumably ineligible under the specific regulations). Noted only.
* Art. 20 n.º 2 conditions (tax / social-security regularity, no FSI debts) are also suspension grounds
  under art. 30 n.º 1 d) and e): `payment_block_implies_suspension_ground` — consistent.
* Art. 29's review window coincides with art. 26's retention window (`review_window_eq_retention`).
* Art. 20: 50 % + interim to 95 % + 5 % never exceeds the FSI amount (`payments_le_total`).

## Left out
Art. 4 n.º 1-2 and art. 16 n.º 1, art. 26 n.º 2 (form of grants / documents, no decidable content beyond what is
encoded), art. 8 n.º 1 (designation of the delegated authority), art. 22 n.º 1 / 4 and art. 23 n.º 1
(platform forms, later eligibility review), art. 33 n.º 4 (debt certificate content).
-/

namespace Law.Acts.Portaria_43_2016.P007

open Law

/-- `amount` is at most `rate` (milli-percent) of `base`, exactly. -/
def withinPct (amount base : Cents) (rate : Rate) : Prop := amount * 100000 ≤ base * rate

instance (a b : Cents) (r : Rate) : Decidable (withinPct a b r) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-! ## Art. 4 / 5 — co-financing rates -/

/-- Kind of FSI action, for the applicable rate ceiling. -/
inductive Action where
  | regular
  | technicalAssistance
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2016 [corpo] art. 4 n.º 3-4 (vigor 1900-01-01). FSI ceiling: 75 % of eligible expenses;
90 % for specific actions / strategic priorities in duly justified exceptional cases.
Source: Portaria 43/2016 [corpo] art. 5 (vigor 1900-01-01). Technical Assistance: up to 100 %, only on invitation. -/
def maxRate (a : Action) (specificOrPriority exceptionalJustified invited : Bool) : Option Rate :=
  match a with
  | .regular => some (if specificOrPriority && exceptionalJustified then 90000 else 75000)
  | .technicalAssistance => if invited then some 100000 else none

/-- Grant admissible: an applicable ceiling exists and the grant is within it of eligible expenses. -/
def grantAdmissible (a : Action) (sp ej inv : Bool) (eligible grant : Cents) : Prop :=
  match maxRate a sp ej inv with
  | some r => 0 ≤ grant ∧ withinPct grant eligible r
  | none => False

/-- Source: Portaria 43/2016 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Beneficiary share: the remaining cost. -/
def beneficiaryShare (eligible grant : Cents) : Cents := eligible - grant

/-- Without both conditions of n.º 4, the regular ceiling stays 75 %. -/
theorem regular_needs_both (sp ej : Bool) (h : ¬ (sp = true ∧ ej = true)) (inv : Bool) :
    maxRate .regular sp ej inv = some 75000 := by
  cases sp <;> cases ej <;> simp_all [maxRate]

/-- The rate ceilings are ordered 75 % < 90 % < 100 %. -/
theorem rate_ladder (sp ej inv : Bool) (r : Rate) (h : maxRate .regular sp ej inv = some r) :
    75000 ≤ r ∧ r < 100000 := by
  cases sp <;> cases ej <;> simp [maxRate] at h <;> subst h <;> decide

/-- Technical Assistance outside an invitation has no admissible grant. -/
theorem ta_without_invitation (sp ej : Bool) (e g : Cents) :
    ¬ grantAdmissible .technicalAssistance sp ej false e g := by
  simp [grantAdmissible, maxRate]

/-! ## Art. 8 — delegation contract -/

/-- Publication date of Portaria 43/2016 (DR n.º 50/2016, Série I, 2016-03-11, as shown in the DB). -/
def publication : Date := ⟨2016, 3, 11⟩

/-- Source: Portaria 43/2016 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Delegation contract between the Autoridade
Responsável and the Autoridade Delegada within 5 days of publication (elapsed days counted by the caller). -/
def delegationTimely (daysAfterPublication : Nat) : Bool := daysAfterPublication ≤ 5

/-- Calendar-day reading of art. 8 n.º 2. -/
def delegationDeadlineCalendar : Date := publication.addDays 5

example : delegationDeadlineCalendar = ⟨2016, 3, 16⟩ := by decide +kernel

/-! ## Art. 16 / 35 — grant agreement and caducidade -/

/-- Source: Portaria 43/2016 [corpo] art. 16 n.º 2-3 (vigor 1900-01-01). Return of the signed grant agreement
within 15 calendar days of notification, plus any extension granted in a duly reasoned case. -/
def agreementReturnTimely (daysAfterNotification : Nat) (extensionDays : Nat) : Bool :=
  daysAfterNotification ≤ 15 + extensionDays

/-- Source: Portaria 43/2016 [corpo] art. 35 (vigor 1900-01-01). Approval lapses if (a) the agreement is not
returned within 15 calendar days of notification, or (b) the project start is delayed by more than 30 calendar
days without the delay being justified and communicated within that period. `returnedDay = none`: never returned. -/
def caducidade (returnedDay : Option Nat) (startDelayDays : Nat) (delayJustifiedAndCommunicatedIn30 : Bool) :
    Bool :=
  let a := match returnedDay with
    | none => true
    | some d => decide (15 < d)
  let b := decide (30 < startDelayDays) && !delayJustifiedAndCommunicatedIn30
  a || b

/-- Finding (depends on the reading): an extension under art. 16 n.º 3 does not prevent caducidade
if art. 35 a) counts only the initial 15 days. If it counts the extended period, there is no
caducidade. -/
theorem extension_does_not_save_from_caducidade :
    agreementReturnTimely 20 10 = true ∧ caducidade (some 20) 0 false = true := by decide

/-- For every day after 15, any extension that covers it leaves art. 35 a) triggered, if art. 35 a)
counts only the initial 15 days. -/
theorem extension_gap (d ext : Nat) (h1 : 15 < d) (h2 : d ≤ 15 + ext) :
    agreementReturnTimely d ext = true ∧ caducidade (some d) 0 false = true := by
  simp [agreementReturnTimely, caducidade]; omega

/-- A justified and communicated delay never triggers b). -/
theorem justified_delay_safe (k : Nat) (d : Option Nat) :
    caducidade d k true = caducidade d 0 true := by
  cases d <;> simp [caducidade]

/-! ## Art. 19 — ineligible expenses -/

/-- Expense categories relevant to art. 19. -/
inductive Expense where
  | debitInterest
  | unbuiltLand
  | builtLand (neededForProject : Bool)
  | vat (recoverable : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2016 [corpo] art. 19 a) b) d) (vigor 1900-01-01). Wholly ineligible categories: debit
interest, unbuilt land, recoverable VAT. -/
def whollyIneligible : Expense → Bool
  | .debitInterest => true
  | .unbuiltLand => true
  | .vat recoverable => recoverable
  | _ => false

/-- Source: Portaria 43/2016 [corpo] art. 19 c) (vigor 1900-01-01). Reading 1: of built land needed for the
project, the part above 10 % of total eligible expenses is ineligible. -/
def builtLandIneligibleExcess (needed : Bool) (landCost totalEligible : Cents) : Cents :=
  if needed then max 0 (landCost - totalEligible / 10) else 0

/-- Source: Portaria 43/2016 [corpo] art. 19 c) (vigor 1900-01-01). Reading 2: if the land cost exceeds 10 % of
total eligible expenses, the whole acquisition is ineligible. -/
def builtLandIneligibleWhole (needed : Bool) (landCost totalEligible : Cents) : Cents :=
  if needed && decide (landCost * 10 > totalEligible) then landCost else 0

/-- The two readings of c) differ by the 10 % allowance itself (e.g. land 150 on a base of 1 000). -/
theorem builtLand_readings_differ :
    builtLandIneligibleExcess true 150 1000 = 50 ∧ builtLandIneligibleWhole true 150 1000 = 150 := by decide

/-- At or under 10 % both readings make the land fully eligible. -/
theorem builtLand_under_cap (l t : Cents) (h : l * 10 ≤ t) (ht : t % 10 = 0) :
    builtLandIneligibleExcess true l t = 0 ∧ builtLandIneligibleWhole true l t = 0 := by
  unfold Cents at *
  have h1 : l - t / 10 ≤ 0 := by omega
  have h2 : ¬ (l * 10 > t) := by omega
  simp [builtLandIneligibleExcess, builtLandIneligibleWhole, h2]
  omega

/-! ## Art. 20 — payments -/

/-- A payment schedule, in cents, against the amount financed by the FSI. -/
structure Payments where
  financed : Cents
  prefinancing : Cents
  reimbursed : Cents
  balance : Cents
  deriving Repr

/-- Source: Portaria 43/2016 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Pre-financing ≤ 50 % (after the start
date is communicated), pre-financing + reimbursements ≤ 95 %, balance ≤ the remaining 5 % (after the balance is
approved). -/
def Payments.valid (p : Payments) (startCommunicated balanceApproved : Bool) : Prop :=
  0 ≤ p.prefinancing ∧ 0 ≤ p.reimbursed ∧ 0 ≤ p.balance ∧
  (p.prefinancing > 0 → startCommunicated = true) ∧
  withinPct p.prefinancing p.financed 50000 ∧
  withinPct (p.prefinancing + p.reimbursed) p.financed 95000 ∧
  withinPct p.balance p.financed 5000 ∧
  (p.balance > 0 → balanceApproved = true)

/-- Source: Portaria 43/2016 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Payments only if tax and social-security
situation is regular and there are no FSI debts. -/
def paymentAllowed (taxRegular ssRegular fsiDebts : Bool) : Bool := taxRegular && ssRegular && !fsiDebts

/-- The three tranches never exceed the FSI amount. -/
theorem payments_le_total (p : Payments) (s b : Bool) (h : p.valid s b) :
    p.prefinancing + p.reimbursed + p.balance ≤ p.financed := by
  obtain ⟨_, _, _, _, _, h2, h3, _⟩ := h
  unfold withinPct at *; unfold Cents at *; omega

/-! ## Art. 22 / 23 — reimbursement and balance claims -/

/-- Source: Portaria 43/2016 [corpo] art. 22 n.º 1-3 (vigor 1900-01-01). Claims (as day numbers) are admissible
if none precedes the project start, the first comes within 90 days of the pre-financing payment, and no gap
between consecutive claims exceeds 90 days. -/
def claimsCompliant (start prefinPaid : Nat) : List Nat → Bool
  | [] => true
  | c :: cs => decide (start ≤ c) && decide (c ≤ prefinPaid + 90) && gapsOk start c cs
where
  gapsOk (start prev : Nat) : List Nat → Bool
    | [] => true
    | c :: cs => decide (start ≤ c) && decide (prev ≤ c) && decide (c ≤ prev + 90) && gapsOk start c cs

/-- Source: Portaria 43/2016 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Balance claim within 45 days of project
completion. -/
def balanceClaimTimely (daysAfterCompletion : Nat) : Bool := daysAfterCompletion ≤ 45

example : claimsCompliant 0 10 [100, 190, 280] = true := by decide
example : claimsCompliant 0 10 [100, 191] = false := by decide

/-! ## Art. 26 / 29 — retention and review -/

/-- Same day `k` years later (no 29 February normalisation). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: Portaria 43/2016 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Documents kept until 5 years after programme
closure, or until a longer date notified before that term. -/
def retentionEnd (closure : Date) (longerNotified : Option Date) : Date :=
  match longerNotified with
  | some d => if plusYears closure 5 < d then d else plusYears closure 5
  | none => plusYears closure 5

/-- Source: Portaria 43/2016 [corpo] art. 29 (vigor 1900-01-01). The balance decision may be reviewed until
5 years after programme closure, or a longer date indicated for document retention. -/
def reviewEnd (closure : Date) (longerNotified : Option Date) : Date :=
  match longerNotified with
  | some d => if plusYears closure 5 < d then d else plusYears closure 5
  | none => plusYears closure 5

/-- Review is possible exactly as long as documents must be kept. -/
theorem review_window_eq_retention (c : Date) (l : Option Date) : reviewEnd c l = retentionEnd c l := by
  cases l <;> rfl

/-! ## Art. 30 — suspension -/

/-- Facts relevant to art. 30 n.º 1. -/
structure SuspensionFacts where
  seriousAccountingDeficiency : Bool   -- a)
  noSpecificBankAccount : Bool         -- b)
  costOpacityInAuditReport : Bool      -- c)
  taxOrSsIrregular : Bool              -- d)
  fsiDebts : Bool                      -- e)
  publicityBreach : Bool               -- f)
  changedAddressOrAccount : Bool       -- g)
  daysSinceChange : Nat
  changeCommunicated : Bool
  requestedElementsLate : Bool         -- h)
  deriving Repr

/-- Source: Portaria 43/2016 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Grounds for suspending payments; g) arises
once 30 calendar days pass after a change of domicile/seat/account without communication. -/
def suspensionGround (f : SuspensionFacts) : Bool :=
  f.seriousAccountingDeficiency || f.noSpecificBankAccount || f.costOpacityInAuditReport ||
  f.taxOrSsIrregular || f.fsiDebts || f.publicityBreach ||
  (f.changedAddressOrAccount && !f.changeCommunicated && decide (30 < f.daysSinceChange)) ||
  f.requestedElementsLate

/-- Outcome after a suspension. -/
inductive SuspensionOutcome where
  | noSuspension
  | suspended
  | revoked
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2016 [corpo] art. 30 n.º 2 (vigor 1900-01-01). A cure period of at most 30 calendar days
may be granted; if the situation persists at its end, the approval is revoked. `curePeriod` must be ≤ 30. -/
def suspensionOutcome (ground : Bool) (curePeriod daysElapsed : Nat) (persists : Bool) : Option SuspensionOutcome :=
  if 30 < curePeriod then none
  else if !ground then some .noSuspension
  else if curePeriod < daysElapsed && persists then some .revoked
  else some .suspended

/-- Payment blocks of art. 20 n.º 2 are always suspension grounds under art. 30 n.º 1 d) / e). -/
theorem payment_block_implies_suspension_ground (f : SuspensionFacts)
    (h : paymentAllowed (!f.taxOrSsIrregular) (!f.taxOrSsIrregular) f.fsiDebts = false) :
    suspensionGround f = true := by
  cases h1 : f.taxOrSsIrregular <;> cases h2 : f.fsiDebts <;> simp_all [paymentAllowed, suspensionGround]

/-- A cure period above 30 days is not available. -/
theorem cure_period_capped (g p : Bool) (c e : Nat) (h : 30 < c) : suspensionOutcome g c e p = none := by
  simp [suspensionOutcome, h]

/-! ## Art. 33 — restitution -/

/-- Source: Portaria 43/2016 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Restitution is due on withdrawal,
revocation, undue receipt or unjustified support. -/
def restitutionDue (withdrawal revocation undue unjustified : Bool) : Bool :=
  withdrawal || revocation || undue || unjustified

/-- Source: Portaria 43/2016 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Restitution first by set-off against FSI
credits already established; the remainder goes to notification under n.º 3. -/
def remainderAfterSetOff (owed fsiCredits : Cents) : Cents := max 0 (owed - max 0 fsiCredits)

/-- Source: Portaria 43/2016 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Interest (legal rate for tax debts) runs from
the end of the 30 calendar days after notification; on revocation, from the notification of the decision. -/
def interestStart (notification : Date) (revocation : Bool) : Date :=
  if revocation then notification else notification.addDays 30

/-- Revocation cases start interest 30 days earlier (example notified 2016-12-15). -/
example : interestStart ⟨2016, 12, 15⟩ false = ⟨2017, 1, 14⟩ ∧ interestStart ⟨2016, 12, 15⟩ true = ⟨2016, 12, 15⟩ := by
  decide +kernel

/-! ## Art. 37 — default periods and form of acts -/

/-- Source: Portaria 43/2016 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Absent a special period, the period set by the
Autoridade Responsável must be at least 5 working days. -/
def periodSetValid (specialPeriod : Bool) (workingDays : Nat) : Bool := specialPeriod || decide (5 ≤ workingDays)

/-- Way an act is performed. -/
inductive Submission where
  | platform (day : Nat)
  | inPerson (day : Nat) (minuteOfDay : Nat)
  | registeredPost (day : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2016 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Off-platform acts: in person before the
Autoridade Responsável until 18:00, or sent by registered post, in both cases by the last day of the period. -/
def submissionTimely (lastDay : Nat) : Submission → Bool
  | .platform d => decide (d ≤ lastDay)
  | .inPerson d m => decide (d ≤ lastDay) && (decide (d < lastDay) || decide (m ≤ 18 * 60))
  | .registeredPost d => decide (d ≤ lastDay)

/-- On the last day, registered post is timely at any hour, in person only until 18:00. -/
theorem post_vs_inperson_last_day (L : Nat) :
    submissionTimely L (.registeredPost L) = true ∧ submissionTimely L (.inPerson L (18 * 60 + 1)) = false := by
  simp [submissionTimely]

end Law.Acts.Portaria_43_2016.P007
