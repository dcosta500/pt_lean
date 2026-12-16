import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 131/2015 (Estatuto da Ordem dos Farmacêuticos), batch 015 — disciplinary sanctions

## Articles formalized (all from `Lei 131/2015 [anexo2]`)
* 101: graduation of sanctions — attenuating (n.º 2) and aggravating (n.º 3) circumstances, with the
  decidable ones computed: > 5 years of clean practice (seguidos ou interpolados), reincidence within five
  years of the prior conviction becoming final, accumulation, damage above half the alçada of the Relação.
* 103: suspension of sanctions below expulsion for 1–5 years; cessation on a new final conviction.
* 106: 30-day payment period for fines (art. 100 n.º 1 c)), suspension of inscription on default, lifted
  only after payment.
* 108: prescription of sanctions (2 / 4 / 5 years from the date the decision became inimpugnável).
* 113: preventive suspension: hearing (or no-show), 2/3 of members present, only for infractions punishable
  under art. 100 n.º 1 d)–e), at most 3 months, credited against a suspension sanction.
* 117: rehabilitation after expulsion: more than 5 years since trânsito em julgado, good conduct, reasoned
  request; full recovery of rights.
* The sanction ladder of art. 100 n.º 1 (outside the batch) is defined locally with its own source line.

## Modelling choices and readings
* Periods in years/months are kept in months; dates use `Law.Date`. "Cinco anos após o dia" is
  `plusYears` (same day and month, year + 5); a 29 February start gives an invalid date (not resolved).
* Art. 106 "30 dias" is counted as calendar days with `Date.addDays`; the statute does not say whether
  business days apply (art. 106 is silent; left as a modelling choice).
* Judgment facts (good conduct, confession, collaboration, repair, premeditation, conluio, the n.º 1
  weighing, the organ's decision of art. 106 n.º 2) are `Bool` inputs.
* 101 n.º 3 c)/d): reincidence needs the new infraction on or after the day the prior conviction became
  final; d) second limb "antes de ter sido punida a anterior" is read as "before the prior conviction became
  final" (reading `final`); under reading `decision` (date of the punishing decision) there is a window
  between decision and finality covered by neither aggravant (`readings_gap_decision`).
* The alçada of the Relação is a parameter (cents); its value is outside the batch.
* 113 n.º 1 "dois terços dos membros presentes" is read as yes votes ≥ 2/3 of those present.

## Notes (not findings)
* `clean_and_reincident_coexist`: since n.º 2 a) allows interpolated periods, a member can carry both the
  attenuant a) and the aggravant c); n.º 1 leaves the weighing to judgment.
* `preventive_not_credited_unless_suspension`: art. 113 n.º 3 credits preventive suspension only "na sanção
  de suspensão"; if the final sanction is a fine or lesser (art. 113 n.º 2 only requires *indícios* of a
  d)/e) infraction) the up to 3 months served are not credited. A policy gap, not a contradiction.
* `rehab_after_expulsion_prescribed`: art. 108 c) makes expulsion prescribe 5 years after the decision is
  inimpugnável, and art. 117 n.º 1 a) opens rehabilitation only after more than 5 years from trânsito em
  julgado; an expulsion "prescribing" is atypical, but read as prescription of execution it is harmless.
* Suspension sanctions may last up to 15 years (art. 100 n.º 1 d)) while their prescription is 5 years;
  prescription runs only until execution starts, so this is not a conflict.
* `of_prescription_ge_osae`: on the shared ladder the Farmacêuticos periods dominate the OSAE ones.

## Findings
None.

## Left out
* The open weighing of art. 101 n.º 1 (no formula); publicity of art. 117 n.º 2 (via art. 107).
-/

namespace Law.Acts.Lei_131_2015.P015

open Law

/-- Same day and month, `k` years later (calendar-year arithmetic). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## The sanction ladder -/

/-- Source: Lei 131/2015 [anexo2] art. 100 n.º 1 (vigor 2024-03-01). a) advertência; b) repreensão registada;
c) multa (RGCO limits, amount in cents); d) suspensão até 15 anos (months); e) expulsão. -/
inductive Sanction
  | adv | repreensao | multa (c : Int) | susp (m : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Source: Lei 131/2015 [anexo2] art. 100 n.º 1 d) (vigor 2024-03-01). Suspension of at most 15 years. -/
def Sanction.validSusp : Sanction → Prop
  | .susp m => 1 ≤ m ∧ m ≤ 180
  | _ => True

def Sanction.rank : Sanction → Nat
  | .adv => 0 | .repreensao => 1 | .multa _ => 2 | .susp _ => 3 | .expulsao => 4

/-! ## Art. 101 — graduation -/

/-- Inputs for the circumstances of art. 101. -/
structure Facts where
  /-- lengths (months) of the periods of effective practice without any disciplinary sanction -/
  cleanPeriods : List Nat
  confession : Bool
  collaboration : Bool
  repair : Bool
  premeditation : Bool
  conluio : Bool
  /-- date of the new infraction -/
  infraction : Date
  /-- date on which the prior conviction became final, if there is one -/
  priorFinal : Option Date
  /-- the two infractions were committed at the same moment -/
  sameMoment : Bool
  /-- committed while serving a sanction or during the suspension of a sanction -/
  duringSanction : Bool
  /-- damage caused (cents) -/
  damage : Int

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 2 a) (vigor 1900-01-01). More than five years (60 months),
"seguidos ou interpolados", of practice without any sanction. -/
def cleanPractice (f : Facts) : Prop := Law.Profissoes.Ordens.sumL f.cleanPeriods > 60

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 2 (vigor 1900-01-01). Attenuating circumstances a)–d). -/
def attenuating (f : Facts) : Prop :=
  cleanPractice f ∨ f.confession = true ∨ f.collaboration = true ∨ f.repair = true

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 3 c) (vigor 1900-01-01). Reincidence: infraction before five
years have passed after the day the prior conviction became final (and not before that day). -/
def reincidence (f : Facts) : Prop :=
  match f.priorFinal with
  | some p => p ≤ f.infraction ∧ f.infraction < plusYears p 5
  | none => False

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 3 d) (vigor 1900-01-01). Accumulation: same moment, or
committed before the prior one was punished (reading `final`: before the conviction became final). -/
def accumulation (f : Facts) : Prop :=
  f.sameMoment = true ∨
    (match f.priorFinal with
     | some p => f.infraction < p
     | none => False)

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 3 f) (vigor 1900-01-01). Considerable damage: exceeds half
the alçada of the tribunais da relação (`alcadaRel`, cents). -/
def considerableDamage (alcadaRel : Int) (f : Facts) : Prop := 2 * f.damage > alcadaRel

/-- Source: Lei 131/2015 [anexo2] art. 101 n.º 3 (vigor 1900-01-01). Aggravating circumstances a)–f). -/
def aggravating (alcadaRel : Int) (f : Facts) : Prop :=
  f.premeditation = true ∨ f.conluio = true ∨ reincidence f ∨ accumulation f ∨
    f.duringSanction = true ∨ considerableDamage alcadaRel f

/-- Under reading `final`, every new infraction committed before the five years after the prior conviction
became final is aggravated by c) or d), and never by both. -/
theorem reincidence_accumulation_partition (f : Facts) (p : Date) (hp : f.priorFinal = some p)
    (hs : f.sameMoment = false) (h : f.infraction < plusYears p 5) :
    (reincidence f ∨ accumulation f) ∧ ¬ (reincidence f ∧ accumulation f) := by
  unfold reincidence accumulation
  rw [hp, hs]
  simp only [date_le_iff, date_lt_iff, Date.key, plusYears, Bool.false_eq_true, false_or] at *
  omega

/-- Reading `decision`: d) runs only until the punishing decision `dec` (before finality `p`). Then an
infraction on a day in `[dec, p)` gets neither c) nor d). -/
def accumulationDecision (f : Facts) (dec : Date) : Prop :=
  f.sameMoment = true ∨ f.infraction < dec

theorem readings_gap_decision (f : Facts) (dec p : Date) (hp : f.priorFinal = some p)
    (hs : f.sameMoment = false) (h1 : dec ≤ f.infraction) (h2 : f.infraction < p) :
    ¬ reincidence f ∧ ¬ accumulationDecision f dec ∧ accumulation f := by
  unfold reincidence accumulation accumulationDecision
  rw [hp, hs]
  simp only [date_le_iff, date_lt_iff, Date.key, plusYears, Bool.false_eq_true, false_or] at *
  omega

/-- Interpolated clean periods let the attenuant a) and the aggravant c) hold together. -/
theorem clean_and_reincident_coexist :
    ∃ f : Facts, cleanPractice f ∧ reincidence f := by
  refine ⟨⟨[120], false, false, false, false, false, ⟨2022, 6, 1⟩, some ⟨2020, 1, 1⟩, false, false, 0⟩,
    ?_, ?_⟩
  · unfold cleanPractice; decide
  · unfold reincidence; decide

/-! ## Art. 103 — suspension of sanctions -/

/-- Source: Lei 131/2015 [anexo2] art. 103 n.º 1 (vigor 1900-01-01). Only sanctions below expulsion, for
1–5 years (12–60 months), on a judgment of culpability and conduct (`merited`). -/
def maySuspend (s : Sanction) (months : Nat) (merited : Bool) : Prop :=
  s ≠ .expulsao ∧ 12 ≤ months ∧ months ≤ 60 ∧ merited = true

/-- Source: Lei 131/2015 [anexo2] art. 103 n.º 2 (vigor 1900-01-01). The suspension ceases on a final
conviction in a new disciplinary process during the period (dates of start, end and new conviction). -/
def suspensionCeases (start finish : Date) (newConviction : Option Date) : Prop :=
  match newConviction with
  | some c => start ≤ c ∧ c < finish
  | none => False

theorem expulsion_never_suspended (m : Nat) (b : Bool) : ¬ maySuspend .expulsao m b := by
  simp [maySuspend]

/-! ## Art. 106 — payment of fines -/

/-- Source: Lei 131/2015 [anexo2] art. 106 n.º 1 (vigor 1900-01-01). Fines under art. 100 n.º 1 c) are due
within 30 days from the start of effects of the sanction. -/
def fineDue (effectStart : Date) : Date := effectStart.addDays 30

/-- Source: Lei 131/2015 [anexo2] art. 106 n.º 2 (vigor 1900-01-01). Inscription suspended when the fine is
still unpaid after the deadline, by decision of the competent organ (`decided`). -/
def inscriptionSuspended (effectStart today : Date) (paidOn : Option Date) (decided : Bool) : Prop :=
  fineDue effectStart < today ∧ decided = true ∧
    (match paidOn with
     | some d => today ≤ d
     | none => True)

/-- Source: Lei 131/2015 [anexo2] art. 106 n.º 3 (vigor 1900-01-01). The suspension may be lifted only after
payment of the amount due. -/
def mayLift (today : Date) (paidOn : Option Date) : Prop :=
  match paidOn with
  | some d => d ≤ today
  | none => False

/-- Paying within the 30 days excludes the suspension of art. 106 n.º 2. -/
theorem timely_payment_protects (e t d : Date) (b : Bool) (h : d ≤ fineDue e) :
    ¬ inscriptionSuspended e t (some d) b := by
  simp only [inscriptionSuspended, date_le_iff, date_lt_iff] at *
  omega

/-! ## Art. 108 — prescription of sanctions -/

/-- Source: Lei 131/2015 [anexo2] art. 108 (vigor 1900-01-01). Months, from the date the decision became
inimpugnável: a) 24 (advertência, repreensão registada); b) 48 (multa); c) 60 (suspensão, expulsão). -/
def prescriptionMonths : Sanction → Nat
  | .adv => 24 | .repreensao => 24 | .multa _ => 48 | .susp _ => 60 | .expulsao => 60

theorem prescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    prescriptionMonths s ≤ prescriptionMonths t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, prescriptionMonths]

/-- Map to the OSAE ladder (Law.Profissoes.Ordens; expulsão ↦ interdição definitiva). -/
def toOsae : Sanction → Law.Profissoes.Ordens.OsaeSanction
  | .adv => .adv | .repreensao => .repreensao | .multa c => .multa c | .susp m => .susp m
  | .expulsao => .interdicao

/-- The Farmacêuticos periods are never shorter than the OSAE ones on the shared ladder. -/
theorem of_prescription_ge_osae (s : Sanction) :
    Law.Profissoes.Ordens.osaeSanctionPrescription (toOsae s) ≤ prescriptionMonths s := by
  cases s <;> simp [toOsae, Law.Profissoes.Ordens.osaeSanctionPrescription, prescriptionMonths]

/-! ## Art. 113 — preventive suspension -/

/-- Source: Lei 131/2015 [anexo2] art. 113 n.ºs 1–3 (vigor 2024-03-01). After hearing (or no-show), by 2/3
of members present, only on indications of an infraction punishable with a sanction of art. 100 n.º 1 d)–e)
(`indicated`), for at most 3 months. -/
def preventiveOk (heardOrNoShow : Bool) (present yes : Nat) (indicated : Sanction) (months : Nat) : Prop :=
  heardOrNoShow = true ∧ 3 * yes ≥ 2 * present ∧ 3 ≤ indicated.rank ∧ months ≤ 3

/-- Source: Lei 131/2015 [anexo2] art. 113 n.º 3 (vigor 2024-03-01). Preventive months are always deducted
from a suspension sanction; nothing is deducted from other sanctions. -/
def afterCredit (final : Sanction) (preventive : Nat) : Sanction :=
  match final with
  | .susp m => .susp (m - preventive)
  | s => s

theorem preventive_not_credited_unless_suspension (s : Sanction) (p : Nat)
    (h : ∀ m, s ≠ .susp m) : afterCredit s p = s := by
  cases s <;> simp_all [afterCredit]

/-- Preventive suspension is excluded for infractions punishable only up to multa. -/
theorem preventive_needs_grave (b : Bool) (n y m : Nat) (c : Int) :
    ¬ preventiveOk b n y (.multa c) m ∧ ¬ preventiveOk b n y .repreensao m ∧ ¬ preventiveOk b n y .adv m := by
  simp [preventiveOk, Sanction.rank]

/-! ## Art. 117 — rehabilitation -/

/-- Source: Lei 131/2015 [anexo2] art. 117 n.º 1 (vigor 2024-03-01). An expelled member may be rehabilitated
on a reasoned request if more than five years have passed since trânsito em julgado and good conduct is shown. -/
def rehabEligible (s : Sanction) (transit today : Date) (goodConduct reasonedRequest : Bool) : Prop :=
  s = .expulsao ∧ plusYears transit 5 < today ∧ goodConduct = true ∧ reasonedRequest = true

/-- Rehabilitation only opens after the 60-month prescription period of the expulsion (art. 108 c)) has
run, both counted from the same final decision. -/
theorem rehab_after_expulsion_prescribed (s : Sanction) (t d : Date) (g r : Bool)
    (h : rehabEligible s t d g r) :
    s = .expulsao ∧ prescriptionMonths s = 60 ∧ plusYears t (prescriptionMonths s / 12) < d := by
  obtain ⟨hs, h1, _, _⟩ := h
  subst hs
  exact ⟨rfl, rfl, h1⟩

end Law.Acts.Lei_131_2015.P015
