import Law.Common

/-!
# Portaria 242/2013 — Programa "Agora Nós" (youth volunteering), regulation in the annex, batch 007

## Articles formalized ([anexo])
1 n.º 2 (youth volunteering: volunteers aged 14 to 30), 3 n.º 2 (short actions ≤ 15 consecutive days,
long actions > 15), 4 (addressees: promoting entities and volunteers aged 14–30; no employment or
self-employment relation with the promoter), 8 n.º 1 (complementary training open to young people with at
least 200 volunteering hours, within budget), 9 n.º 1 (minimum registration lead time 30/40/40/50 days by
duration and by more than 100 volunteers), 10 (validation notice within 5 business days of entry),
12 (tie-breakers: more training hours, then earlier entry; long actions need ≥ 5 h of general training),
13 n.º 2 (acceptance confirmed at least 5 business days before the start), 18 (promoter duties: social
insurance only when not covered by a mandatory regime, compliance checklist, evaluation report within
20 business days of conclusion), 19 (cancellation only for grave AND repeated non-compliance after a summary
inquiry with hearing closed within 10 business days; 2-year registration bar and cancellation of registered
actions), 20 g) (IPDJ sends the volunteer list at least 3 business days before the start), 20 h)
(substitutions bounded by available candidates).

Nothing triaged. Art. 1 n.º 1, 3 n.ºs 1, 3, 4, 8 n.º 2, 9 n.º 2, 12 n.º 1, 13 n.º 1, 19 n.º 1 a)–c) and the
remaining alíneas of art. 20 are objectives, principles, form contents or competences with no decidable
condition; they are summarised by the formalized definitions or left as `Bool` inputs.

## Modelling choices and readings
* Ages are whole years at the relevant moment; "entre os 14 e os 30 anos" is read inclusively.
* "Dias úteis" periods are `Nat` inputs already counted in business days (no holiday calendar).
  Calendar lead times (art. 9) are counted in days between registration and planned start.
* Art. 12 n.º 2: tie-breakers are applied only between candidates equally meeting the specific requirements
  (n.º 1, a judgment input); entry dates are compared by `Date.key`.
* Art. 19 n.º 4: "dois anos a contar da data da decisão" is read as up to (excluding) the same calendar day
  two years later.

## Findings
None. Theorems: `lead_monotone_size`, `lead_monotone_duration`, `short_large_eq_long_small` (art. 9 table),
`ages_agree` (art. 1 n.º 2 = art. 4 n.º 1 b)), `confirmation_before_list` (art. 13 n.º 2 vs 20 g)),
`cancel_needs_both`, `tiebreak_total`.

## Notes (not findings)
* Art. 10 counts the 5 business days from entry of the "candidaturas", while art. 9 speaks of "registo de
  ações": read as the same filing.
* Art. 20 l) cites "Lei n.º 71/98, de 3 de setembro"; art. 1 n.º 2 cites the same law "de 3 de novembro".
  Same law number; the date slip changes no rule.
* Art. 9 n.º 1 b) and c) share 40 days, so the table is not strictly ordered between a large short action
  and a small long action (`short_large_eq_long_small`); harmless.
* Art. 18 n.º 1 m)/n) and art. 9 n.º 2 refer to arts. 5, 7, 16, 17 (not in this batch, not read): those
  contents are opaque inputs.
-/

namespace Law.Acts.Portaria_242_2013.P007

open Law

/-! ## Ages and addressees -/

/-- Source: Portaria 242/2013 [anexo] art. 1 n.º 2 (vigor 1900-01-01). Youth volunteering: activity by young people aged 14 to 30 (inclusive), under Lei 71/98 and DL 389/99 (`underLegalRegime`). -/
def isYouthVolunteering (age : Nat) (underLegalRegime : Bool) : Bool :=
  14 ≤ age && age ≤ 30 && underLegalRegime

/-- Source: Portaria 242/2013 [anexo] art. 4 n.º 1 b), n.º 2 (vigor 1900-01-01). A young volunteer is an addressee if aged 14–30 and the activity does not stem from an employment or self-employment relation with the promoter. -/
def isEligibleVolunteer (age : Nat) (employedByPromoter selfEmployedForPromoter : Bool) : Bool :=
  14 ≤ age && age ≤ 30 && !employedByPromoter && !selfEmployedForPromoter

/-- The age windows of art. 1 n.º 2 and art. 4 n.º 1 b) coincide. -/
theorem ages_agree (age : Nat) :
    isYouthVolunteering age true = isEligibleVolunteer age false false := by
  simp [isYouthVolunteering, isEligibleVolunteer]

/-- Any labour link with the promoter excludes the volunteer, whatever the age. -/
theorem labour_excludes (age : Nat) (s : Bool) : isEligibleVolunteer age true s = false := by
  simp [isEligibleVolunteer]

/-! ## Duration classes and registration lead times -/

inductive Duration | short | long
  deriving DecidableEq, Repr

/-- Source: Portaria 242/2013 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Short actions last ≤ 15 consecutive days; long actions more than 15. -/
def durationClass (consecutiveDays : Nat) : Duration :=
  if consecutiveDays ≤ 15 then .short else .long

/-- Source: Portaria 242/2013 [anexo] art. 9 n.º 1 a)–d) (vigor 1900-01-01). Minimum days between registration on the platform and the planned start: 30 / 40 (short, ≤100 / >100 volunteers), 40 / 50 (long). -/
def minLeadDays : Duration → (volunteers : Nat) → Nat
  | .short, n => if n ≤ 100 then 30 else 40
  | .long,  n => if n ≤ 100 then 40 else 50

/-- Source: Portaria 242/2013 [anexo] art. 9 n.º 1 (vigor 1900-01-01). A registration is timely if made at least the minimum lead time before the planned start. -/
def registrationTimely (consecutiveDays volunteers daysBeforeStart : Nat) : Bool :=
  minLeadDays (durationClass consecutiveDays) volunteers ≤ daysBeforeStart

theorem lead_monotone_size (d : Duration) (a b : Nat) (h : a ≤ b) :
    minLeadDays d a ≤ minLeadDays d b := by
  cases d <;> simp only [minLeadDays] <;> split <;> split <;> omega

theorem lead_monotone_duration (n : Nat) : minLeadDays .short n + 10 = minLeadDays .long n := by
  simp only [minLeadDays]; split <;> rfl

/-- The table is only weakly ordered across classes: (short, >100) and (long, ≤100) both need 40 days. -/
theorem short_large_eq_long_small : minLeadDays .short 101 = minLeadDays .long 100 := rfl

/-- The 15-day boundary is a cliff of 10 days of lead time. -/
theorem fifteen_day_cliff : registrationTimely 15 50 30 = true ∧ registrationTimely 16 50 30 = false := by
  decide

/-! ## Validation, confirmation and list deadlines (business days) -/

/-- Source: Portaria 242/2013 [anexo] art. 10 (vigor 1900-01-01). IPDJ must notify validation within at most 5 business days of the filing's entry. -/
def validationOnTime (businessDaysAfterEntry : Nat) : Bool := businessDaysAfterEntry ≤ 5

/-- Source: Portaria 242/2013 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The volunteer must confirm acceptance at least 5 business days before the action starts. -/
def confirmationOnTime (businessDaysBeforeStart : Nat) : Bool := 5 ≤ businessDaysBeforeStart

/-- Source: Portaria 242/2013 [anexo] art. 20 g) (vigor 1900-01-01). IPDJ must give the promoter the volunteer list (insurance data, contacts, tasks, hours) at least 3 business days before the start. -/
def listOnTime (businessDaysBeforeStart : Nat) : Bool := 3 ≤ businessDaysBeforeStart

/-- The latest permitted confirmation always precedes the latest permitted list, so IPDJ can send a list of
confirmed volunteers on time: every on-time confirmation day is also an on-time list day, with 2 days slack. -/
theorem confirmation_before_list (k : Nat) (h : confirmationOnTime k = true) :
    listOnTime (k - 2) = true := by
  simp [confirmationOnTime, listOnTime] at *; omega

/-! ## Training and selection -/

/-- Source: Portaria 242/2013 [anexo] art. 8 n.º 1 (vigor 1900-01-01). The Complementary Training Plan is for young people with at least 200 volunteering hours, within the budget limits. -/
def eligibleComplementaryTraining (volunteeringHours : Nat) (withinBudget : Bool) : Bool :=
  200 ≤ volunteeringHours && withinBudget

/-- Source: Portaria 242/2013 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Long actions require at least 5 hours of general volunteering training. -/
def mayJoin (d : Duration) (generalTrainingHours : Nat) : Bool :=
  match d with
  | .short => true
  | .long => 5 ≤ generalTrainingHours

structure Candidate where
  meetsRequirements : Bool   -- art. 12 n.º 1 (judgment input)
  trainingHours : Nat
  entry : Date
  deriving Repr

/-- Source: Portaria 242/2013 [anexo] art. 12 n.º 1, n.º 2 a) b) (vigor 1900-01-01). `a` ranks before `b`: meets the specific requirements when `b` does not; else more training hours; else earlier entry on the platform. -/
def ranksBefore (a b : Candidate) : Bool :=
  if a.meetsRequirements != b.meetsRequirements then a.meetsRequirements
  else if a.trainingHours != b.trainingHours then decide (a.trainingHours > b.trainingHours)
  else decide (a.entry.key < b.entry.key)

/-- The tie-breakers decide between any two candidates except those with identical requirements status,
hours and entry date (same day): the regulation leaves that residual tie open. -/
theorem tiebreak_total (a b : Candidate) :
    ranksBefore a b = true ∨ ranksBefore b a = true ∨
      (a.meetsRequirements = b.meetsRequirements ∧ a.trainingHours = b.trainingHours ∧
        a.entry.key = b.entry.key) := by
  unfold ranksBefore
  have hs : b.trainingHours = a.trainingHours ↔ a.trainingHours = b.trainingHours := eq_comm
  cases ha : a.meetsRequirements <;> cases hb : b.meetsRequirements <;> simp [hs] <;>
    (by_cases h : a.trainingHours = b.trainingHours <;> simp [h] <;> omega)

/-! ## Promoter duties -/

/-- Source: Portaria 242/2013 [anexo] art. 18 n.º 1 f) (vigor 1900-01-01). The promoter must enrol the volunteer in voluntary social insurance only when not covered by a mandatory social security regime. -/
def socialInsuranceRequired (coveredByMandatoryRegime : Bool) : Bool := !coveredByMandatoryRegime

/-- Source: Portaria 242/2013 [anexo] art. 18 n.º 1 n) (vigor 1900-01-01). The evaluation report is due within at most 20 business days after the actions end. -/
def reportOnTime (businessDaysAfterConclusion : Nat) : Bool := businessDaysAfterConclusion ≤ 20

structure PromoterConduct where
  executesAsProposed : Bool           -- a)
  reportsChanges : Bool               -- b)
  providesMeans : Bool                -- c)
  mandatoryInsurance : Bool           -- d) (DL 389/99 art. 16)
  liabilityInsuranceAdequate : Bool   -- e) judgment: "adequado e proporcional"
  coveredByMandatoryRegime : Bool     -- f) condition
  enrolledVoluntarySocialInsurance : Bool -- f)
  reimbursesExpenses : Bool           -- g)
  identifiesVolunteers : Bool         -- h)
  givesSpecificTraining : Bool        -- i)
  publicisesProgramme : Bool          -- j)
  issuesCertificate : Bool            -- k)
  allowsMonitoring : Bool             -- l)
  reportsExclusions : Bool            -- m)
  reportBusinessDays : Nat            -- n)

/-- Source: Portaria 242/2013 [anexo] art. 18 n.º 1 a)–n), n.º 2 (vigor 1900-01-01). All promoter duties are met (also applied to IPDJ when it acts as promoter). -/
def promoterCompliant (c : PromoterConduct) : Bool :=
  c.executesAsProposed && c.reportsChanges && c.providesMeans && c.mandatoryInsurance &&
  c.liabilityInsuranceAdequate &&
  (!socialInsuranceRequired c.coveredByMandatoryRegime || c.enrolledVoluntarySocialInsurance) &&
  c.reimbursesExpenses && c.identifiesVolunteers && c.givesSpecificTraining && c.publicisesProgramme &&
  c.issuesCertificate && c.allowsMonitoring && c.reportsExclusions && reportOnTime c.reportBusinessDays

/-- A late report alone breaches art. 18. -/
theorem late_report_breach (c : PromoterConduct) (h : 20 < c.reportBusinessDays) :
    promoterCompliant c = false := by
  have : reportOnTime c.reportBusinessDays = false := by simp [reportOnTime]; omega
  simp [promoterCompliant, this]

/-! ## Cancellation by IPDJ -/

/-- Source: Portaria 242/2013 [anexo] art. 19 n.º 1 d), n.ºs 2–3 (vigor 1900-01-01). IPDJ may cancel ongoing actions only for grave AND repeated non-compliance, after a written summary inquiry with hearing, concluded within 10 business days of its opening. -/
def mayCancel (grave repeated writtenInquiry heardPromoter : Bool) (inquiryBusinessDays : Nat) : Bool :=
  grave && repeated && writtenInquiry && heardPromoter && inquiryBusinessDays ≤ 10

theorem cancel_needs_both (r w h : Bool) (k : Nat) :
    mayCancel true false w h k = false ∧ mayCancel false r w h k = false := by
  cases r <;> simp [mayCancel]

/-- Source: Portaria 242/2013 [anexo] art. 19 n.º 4 (vigor 1900-01-01). After a cancellation decision the promoter cannot register actions for two years from the decision date. -/
def registrationBarred (decision today : Date) : Bool :=
  decide (decision.key ≤ today.key) && decide (today.key < ({ decision with y := decision.y + 2 } : Date).key)

/-- Source: Portaria 242/2013 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Cancellation also cancels every action already registered by that promoter. -/
def registeredActionSurvives (promoterHadCancellation : Bool) : Bool := !promoterHadCancellation

example : registrationBarred ⟨2024, 3, 1⟩ ⟨2026, 2, 28⟩ = true := by decide
example : registrationBarred ⟨2024, 3, 1⟩ ⟨2026, 3, 1⟩ = false := by decide

/-! ## Substitutions -/

/-- Source: Portaria 242/2013 [anexo] art. 20 h) (vigor 1900-01-01). IPDJ makes the needed substitutions only to the extent of candidates available for the action on the platform. -/
def substitutions (needed available : Nat) : Nat := min needed available

theorem substitutions_bounded (n a : Nat) : substitutions n a ≤ n ∧ substitutions n a ≤ a :=
  ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩

end Law.Acts.Portaria_242_2013.P007
