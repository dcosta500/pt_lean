import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 159/2015, anexo II (Estatuto da Ordem dos Biólogos): discipline, record, preventive suspension, appeal

## Articles formalized
* 88 (prescrição das sanções): 1 year for advertência / repreensão registada, 3 years for suspensão; the period
  runs from the day after the decision becomes definitive.
* 89 (cadastro): which sanctions are recorded (all but advertência, plus accessory sanctions and criminal
  convictions) and the elimination of suspensions up to two years five years after they were served.
* 91 (formas do processo): choice inquérito / disciplinar / liminary archiving, conversion, provisional
  suspension of the process (n.ºs 6–9) with the caução band 3–5 × annual quota (6–10 × for legal persons),
  10 working days to pay, continuation on failure, archiving and refund on compliance.
* 93 (suspensão preventiva): two-thirds of the members in office, only for infractions punishable under
  art. 79 n.º 1 d) or e), at most three months, always deducted from the suspension.
* 106 n.º 2 (recurso): 30 days from notification of the decision.

## Modelling choices and readings
* The sanction scale of art. 79 n.º 1 (outside the batch, read from the DB: vigor 2024-03-01) is defined locally as
  `Sanction`, durations in months. Art. 79 d) "de seis meses a dois anos" and e) "de dois a 10 anos" both include
  24 months; we keep both bands inclusive as written.
* Periods in years/months are counted in months (`Nat`); calendar periods (88 n.º 2, 106 n.º 2) on day numbers
  (`Law.Date.toDays`). How the last day is counted (CC art. 279, suspension in judicial holidays) is not in these
  articles: the end day is `start + n` and the act is timely on or before it, except in 106 n.º 2.
* 106 n.º 2: the appeal is an act in court, so the end of the 30 days passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the
  application may be filed during the judicial holidays, so they are not equated to Sundays.
* 89 n.º 4 "após o decurso do prazo de cinco anos a contar do seu cumprimento": eliminated once ≥ 60 months have
  elapsed since the suspension was served.
* 91 n.º 7 a) "no prazo de 10 dias úteis": counted with `Law.Prazos.addC` over a working-day predicate given as a
  parameter. The measures b)–d) are imposed "nos termos e prazo que forem definidos": their compliance is a `Bool`.
* Judgment facts (whether facts are "minimamente concretizados", "manifestamente inviável", "grau de culpa elevado",
  "prova bastante") are `Bool` inputs. 91 n.º 6 and 93 n.º 1 say "pode": the outputs are permissions, not duties.
* 93 n.º 3: when the final sanction is a suspension, the remaining time is `m - min(prev, m)`.

## Notes (not findings)
* 91 n.º 6 places the provisional suspension "no âmbito do processo de inquérito" and calls the member "arguido",
  while n.º 8 speaks of "continuação do processo disciplinar suspenso": a drafting slip; we read n.º 8 as
  continuing whichever process was suspended.
* 93 n.º 3 deduction can never exceed a d)/e) suspension (≥ 6 months > 3): `preventive_fits_in_d_or_e`. Only if the
  final sanction is a shorter c) suspension can the deduction consume it entirely (`preventive_can_absorb_c`).
* 88 n.º 1 b): the 3-year period applies to every suspension, so a suspension e) of more than three years has a
  prescription period shorter than its own length (`prescription_shorter_than_long_suspension`). It matters only
  where execution is deferred (art. 86 n.º 2: registration suspended), a case the statute does not address.

## Findings
* `cadastro_lighter_sanction_kept_longer`: depends on the reading. By art. 89 n.º 1 the record has
  «as sanções disciplinares, salvo a de advertência», so also the repreensão registada. N.º 4 only
  erases «As sanções de suspensão do exercício profissional até dois anos», five years after they
  are served.
  - n.º 4 is the only elimination rule (no other in arts. 76–106 of the annex, checked by epigraph;
    art. 78 sends only procedure to the LTFP): the repreensão stays for good, and the heavier
    suspension does not;
  - if the heavier sanction is erased after five years, so is the lighter one, a fortiori. No
    defect.

## Left out
Art. 89 n.ºs 2–3 (who manages the record, communication of convictions) are organisational; 106 n.º 1 (subjection
to administrative jurisdiction) has nothing to compute.
-/

namespace Law.Acts.Lei_159_2015.P015

/-! ### Sanction scale (art. 79 n.º 1, outside the batch) -/

/-- Source: Lei 159/2015 [anexo2] art. 79 n.º 1 (vigor 2024-03-01). The disciplinary sanctions a)–e); suspension
lengths in months. -/
inductive Sanction
  | advertencia
  | repreensao
  | suspC (months : Nat)
  | suspD (months : Nat)
  | suspE (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 79 n.º 1 (vigor 2024-03-01). Bands: c) ≤ 6 months, d) 6–24, e) 24–120. -/
def Sanction.wellFormed : Sanction → Bool
  | .suspC m => 0 < m && m ≤ 6
  | .suspD m => 6 ≤ m && m ≤ 24
  | .suspE m => 24 ≤ m && m ≤ 120
  | _ => true

def Sanction.isSuspension : Sanction → Bool
  | .suspC _ | .suspD _ | .suspE _ => true
  | _ => false

def Sanction.length : Sanction → Nat
  | .suspC m | .suspD m | .suspE m => m
  | _ => 0

/-! ### Art. 88: prescription of sanctions -/

/-- Source: Lei 159/2015 [anexo2] art. 88 n.º 1 (vigor 1900-01-01). Prescription period in months: 12 for
advertência and repreensão registada, 36 for any suspension. -/
def prescriptionMonths : Sanction → Nat
  | .advertencia | .repreensao => 12
  | _ => 36

/-- Source: Lei 159/2015 [anexo2] art. 88 n.º 2 (vigor 1900-01-01). The period starts the day after the decision
becomes definitive (day numbers). -/
def prescriptionStart (definitiveDay : Nat) : Nat := definitiveDay + 1

/-- Source: Lei 159/2015 [anexo2] art. 88 n.º 1 (vigor 1900-01-01). Prescribed once the full period, counted from
the start of art. 88 n.º 2, has elapsed (`monthsSinceStart` = whole months since the start). -/
def prescribed (s : Sanction) (monthsSinceStart : Nat) : Bool :=
  prescriptionMonths s ≤ monthsSinceStart

/-- Heavier class, longer prescription: every suspension prescribes later than either non-suspensive sanction. -/
theorem suspension_prescribes_later (s t : Sanction) (hs : s.isSuspension = true) (ht : t.isSuspension = false) :
    prescriptionMonths t < prescriptionMonths s := by
  cases s <;> cases t <;> simp_all [Sanction.isSuspension, prescriptionMonths]

/-- A well-formed e) suspension longer than three years outlasts its own prescription period. -/
theorem prescription_shorter_than_long_suspension (m : Nat) (h : 36 < m) :
    prescriptionMonths (.suspE m) < (Sanction.suspE m).length := by
  simp [prescriptionMonths, Sanction.length]; omega

/-! ### Art. 89: the record (cadastro) -/

/-- Source: Lei 159/2015 [anexo2] art. 89 n.º 1 (vigor 1900-01-01). Every disciplinary sanction except advertência
is entered in the record (accessory sanctions and, by n.º 3, criminal convictions are also entered). -/
def recorded : Sanction → Bool
  | .advertencia => false
  | _ => true

/-- Source: Lei 159/2015 [anexo2] art. 89 n.º 4 (vigor 1900-01-01). Suspensions up to two years are eliminated
from the record once five years have run since they were served. -/
def eliminated (s : Sanction) (monthsSinceServed : Nat) : Bool :=
  s.isSuspension && decide (s.length ≤ 24) && decide (60 ≤ monthsSinceServed)

/-- Source: Lei 159/2015 [anexo2] art. 89 n.ºs 1 and 4 (vigor 1900-01-01). Whether the sanction appears in the
record `k` months after it was served. -/
def inRecord (s : Sanction) (k : Nat) : Bool := recorded s && !eliminated s k

/-- Every well-formed c) or d) suspension is eventually erased; an e) suspension only when it is exactly 24 months. -/
theorem elimination_scope (s : Sanction) (hw : s.wellFormed = true) :
    (inRecord s 60 = false ∧ s.isSuspension = true) ↔
      (∃ m, s = .suspC m) ∨ (∃ m, s = .suspD m) ∨ s = .suspE 24 := by
  cases s with
  | advertencia => simp [inRecord, recorded, Sanction.isSuspension]
  | repreensao => simp [inRecord, recorded, eliminated, Sanction.isSuspension]
  | suspC m =>
    simp [Sanction.wellFormed] at hw
    simp [inRecord, recorded, eliminated, Sanction.isSuspension, Sanction.length]; omega
  | suspD m =>
    simp [Sanction.wellFormed] at hw
    simp [inRecord, recorded, eliminated, Sanction.isSuspension, Sanction.length]; omega
  | suspE m =>
    simp [Sanction.wellFormed] at hw
    simp [inRecord, recorded, eliminated, Sanction.isSuspension, Sanction.length]; omega

/-- Finding that depends on the reading: if art. 89 n.º 4 is the only elimination rule, the
repreensão registada stays in the record for good, while any suspension of up to two years (strictly
heavier, art. 79 n.º 1 c)/d)) is erased five years after it is served. No defect if n.º 4 also
covers, a fortiori, the lighter sanction. -/
theorem cadastro_lighter_sanction_kept_longer :
    (∀ k, inRecord .repreensao k = true) ∧
    (∀ s : Sanction, s.isSuspension = true → s.length ≤ 24 → ∀ k, 60 ≤ k → inRecord s k = false) := by
  refine ⟨fun k => by simp [inRecord, recorded, eliminated, Sanction.isSuspension], ?_⟩
  intro s hs hl k hk
  simp [inRecord, eliminated, hs, hl, hk]

/-! ### Art. 91: forms of the process and provisional suspension -/

inductive Outcome
  | archiveLiminarily
  | inquiry
  | disciplinary
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 91 n.ºs 2, 3 and 5 (vigor 1900-01-01). Manifestly unviable participation is
archived (with the notice of art. 76 n.º 2); concretized facts imputable to an identified member open a disciplinary
process; otherwise an inquiry. -/
def initialForm (manifestlyUnfounded identifiedOffender factsConcretized : Bool) : Outcome :=
  if manifestlyUnfounded then .archiveLiminarily
  else if identifiedOffender && factsConcretized then .disciplinary
  else .inquiry

/-- Source: Lei 159/2015 [anexo2] art. 91 n.º 4 (vigor 1900-01-01). Conversion of the inquiry into a disciplinary
process is proposed once the offender is identified or the facts are minimally concretized, and they may constitute
an infraction. -/
def proposeConversion (offenderIdentified factsMinimallyConcretized mayBeInfraction : Bool) : Bool :=
  (offenderIdentified || factsMinimallyConcretized) && mayBeInfraction

/-- Source: Lei 159/2015 [anexo2] art. 91 n.º 6 (vigor 1900-01-01). Inputs of the provisional suspension. -/
structure ProvSuspCase where
  inInquiry : Bool
  sufficientProof : Bool
  /-- the infraction is abstractly punishable only with advertência or repreensão registada -/
  abstractPenalty : Sanction
  priorProvSuspSameType : Bool
  highCulpability : Bool

/-- Source: Lei 159/2015 [anexo2] art. 91 n.º 6 a)–b) (vigor 1900-01-01). The organ may suspend the process
provisionally (a permission). -/
def provSuspAllowed (c : ProvSuspCase) : Bool :=
  c.inInquiry && c.sufficientProof && !c.abstractPenalty.isSuspension &&
    !c.priorProvSuspSameType && !c.highCulpability

/-- Source: Lei 159/2015 [anexo2] art. 91 n.º 7 a) (vigor 1900-01-01). The caução band, in cents, from the annual
quota: 3–5 × for natural persons, 6–10 × for legal persons or equivalent. -/
def cauçãoBand (annualQuota : Cents) (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (6 * annualQuota, 10 * annualQuota) else (3 * annualQuota, 5 * annualQuota)

def cauçãoValid (annualQuota amount : Cents) (legalPerson : Bool) : Bool :=
  let b := cauçãoBand annualQuota legalPerson
  decide (b.1 ≤ amount) && decide (amount ≤ b.2)

/-- Source: Lei 159/2015 [anexo2] art. 91 n.º 7 a) (vigor 1900-01-01). Last day to pay: 10 working days after
notification (`workday` is the working-day calendar, a parameter). -/
def paymentDeadline (workday : Nat → Bool) (notifiedDay : Nat) : Nat :=
  Law.Prazos.addC workday notifiedDay 10

inductive ProvSuspResult
  | archivedWithRefund (refund : Cents)
  | processContinues
  deriving DecidableEq, Repr

/-- Source: Lei 159/2015 [anexo2] art. 91 n.ºs 7–9 (vigor 1900-01-01). Compliance with all measures archives the
process and returns the caução; any failure (including late payment) continues the process. -/
def provSuspResult (workday : Nat → Bool) (notifiedDay paidDay : Nat) (paid : Cents)
    (otherMeasuresMet : Bool) : ProvSuspResult :=
  if paidDay ≤ paymentDeadline workday notifiedDay && otherMeasuresMet then .archivedWithRefund paid
  else .processContinues

/-- The two bands never overlap for a positive quota: the most a natural person pays is less than the least a
legal person pays. -/
theorem caução_bands_disjoint (q a : Cents) (hq : 0 < q) :
    ¬ (cauçãoValid q a false = true ∧ cauçãoValid q a true = true) := by
  rintro ⟨h1, h2⟩
  simp only [cauçãoValid, cauçãoBand, Bool.false_eq_true, ite_false, ite_true, Bool.and_eq_true,
    decide_eq_true_eq] at h1 h2
  unfold Cents at *; omega

/-- Only infractions abstractly punishable with advertência or repreensão registada can be suspended. -/
theorem provSusp_never_for_suspension (c : ProvSuspCase) (h : c.abstractPenalty.isSuspension = true) :
    provSuspAllowed c = false := by
  simp [provSuspAllowed, h]

/-- Paying within the 10 working days and meeting the other measures always returns the whole caução. -/
theorem compliance_refunds (w : Nat → Bool) (n p : Nat) (a : Cents) (h : p ≤ paymentDeadline w n) :
    provSuspResult w n p a true = .archivedWithRefund a := by
  simp [provSuspResult, h]

/-! ### Art. 93: preventive suspension -/

/-- Source: Lei 159/2015 [anexo2] art. 93 n.ºs 1–2 (vigor 1900-01-01). Preventive suspension may be ordered after
hearing (or non-appearance of the notified arguido), by two thirds of the organ's members in office, only for
infractions punishable with art. 79 n.º 1 d) or e), for at most three months. -/
def preventiveAllowed (heardOrAbsent : Bool) (votesFor membersInOffice : Nat) (indicatedPenalty : Sanction)
    (months : Nat) : Bool :=
  let deOrE := match indicatedPenalty with
    | .suspD _ | .suspE _ => true
    | _ => false
  heardOrAbsent && decide (3 * votesFor ≥ 2 * membersInOffice) && deOrE && decide (months ≤ 3)

/-- Source: Lei 159/2015 [anexo2] art. 93 n.º 3 (vigor 1900-01-01). Months of a final suspension still to serve
after deducting the preventive suspension. -/
def remainingSuspension (final : Sanction) (preventiveMonths : Nat) : Nat :=
  final.length - min preventiveMonths final.length

/-- When the final sanction is the d)/e) suspension the preventive suspension was meant for, the whole
preventive period is deducted. -/
theorem preventive_fits_in_d_or_e (final : Sanction) (hw : final.wellFormed = true)
    (hde : (∃ m, final = .suspD m) ∨ (∃ m, final = .suspE m)) (p : Nat) (hp : p ≤ 3) :
    remainingSuspension final p + p = final.length := by
  rcases hde with ⟨m, rfl⟩ | ⟨m, rfl⟩ <;>
    simp [Sanction.wellFormed] at hw <;> simp [remainingSuspension, Sanction.length] <;> omega

/-- If the final sanction is a short c) suspension, the deduction can consume it entirely. -/
theorem preventive_can_absorb_c :
    preventiveAllowed true 2 3 (.suspD 12) 3 = true ∧ remainingSuspension (.suspC 1) 3 = 0 := by decide

/-! ### Art. 106: judicial review -/

/-- Source: Lei 159/2015 [anexo2] art. 106 n.º 2 (vigor 1900-01-01). Appeal to the administrative courts against
disciplinary sanctions and coimas of the Order: within 30 days of notification of the decision. -/
def appealTimely (notifiedDay filedDay : Nat) : Bool :=
  notifiedDay ≤ filedDay && filedDay ≤ Prazos.ccEndJuizo Prazos.calendario notifiedDay 30

/-- The 30 days end on 6 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [Date.toDays ⟨2025, 9, 1⟩, Date.toDays ⟨2025, 9, 2⟩].map
    (appealTimely (Date.toDays ⟨2025, 7, 7⟩)) = [true, false] := by
  decide +kernel

end Law.Acts.Lei_159_2015.P015
