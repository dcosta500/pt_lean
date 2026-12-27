import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Auxiliares

/-!
# DL 255/1999 (actividade transitária): licensing, requirements, liability, contra-ordenações

## Articles formalized
* 2: activity only with an alvará; alvarás non-transferable, term at most five years, renewal on proof that the
  access requirements are still met.
* 6 n.º 2: minimum share capital of 10 milhões de escudos at the start of activity.
* 7: compulsory civil-liability insurance of at least 20 milhões de escudos.
* 9: access requirement is permanent (proof on request); duty to communicate changes to the pacto social within
  30 days of their occurrence.
* 10: supervening lack of requirements must be cured within one year; otherwise the licence lapses.
* 16: indemnity claims prescribe 10 months after the conclusion of the contracted service.
* 19: coima frames (a)-(d), split by natural / legal person in (a); attempt and negligence punishable.
* 21: accessory interdiction after three infractions within one year; maximum two years; deposit of the licence.
* 22: split of the coima proceeds, 40 % DGTT / 60 % State.
* 24: licences issued under DL 43/83 lapse one year after this decree's entry into force; new title on proof of
  the access requirements and of the compulsory insurance.

## Modelling choices and readings
* Amounts are in escudos (`Escudos := Int`), exactly as in the DB text; no euro conversion is applied.
* Periods in months/years use art. 279 c) CC via `Law.Civil.GeralObrigacoes.addMonths`/`addYears`; the 30 days of
  art. 9 n.º 2 are counted as continuous calendar days (`Date.addDays`), the text giving no other rule.
* 16: the end of the prescription passes from a Sunday or holiday (Código Civil arts. 279 e) and
  296, `passaFim`), because the right is claimed by an act. The other reading: a prescription is a
  duration, and its end does not pass.
* 6 n.º 1 leaves the content of "capacidade financeira" to a portaria: a `Bool` input.
* 21 n.º 1: "três infracções ... durante o prazo de um ano, a contar da data da primeira decisão condenatória ... ou
  do pagamento voluntário da coima" is read in two ways: (A) the infraction that gave rise to the first decision
  counts as the first of the three, so two more committed in the year suffice; (B) three infractions committed
  within the year after that anchor are needed. `readingB_implies_readingA`, `readings_differ`.
* 22: the DGTT share is floored to the escudo and the State receives the remainder (rounding not stated).
* 24: the entry-into-force date of the decree is not in the article: parameter `eif`.

## Notes (not findings)
* Art. 9 n.º 2 (as amended, vigor 2013) names the Instituto da Mobilidade e dos Transportes, I. P., while arts. 2,
  20, 21 and 24 still name the DGTT (texts in force since 1900-01-01 in the DB); a successor-body naming
  difference, not a rule change.
* 19 b): the minimum for lack of insurance (750000$00) equals the maximum of 19 a) for an unlicensed natural
  person (`insurance_min_eq_unlicensed_singular_max`); different offences, so no inconsistency.

## Findings
None.

## Left out
* Art. 20 (competence for processing and applying coimas, register of sanctions): organisational, triaged.
* Art. 2 n.º 3 and 21 n.º 3 (registration duty, deposit of the licence) are recorded only as consequences.
* Art. 12 (identification) is referenced by 19 d) but not part of this batch; its content is not modelled.
-/

namespace Law.Acts.DL_255_1999.P007

open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears monthIndex monthIndex_addMonths)
open Law.Prazos (passaFim)

/-- Money in escudos, as stated in the 1999 text. -/
abbrev Escudos := Int

/-! ## Article 2 — licensing -/

/-- Source: DL 255/1999 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The transitário activity may be exercised only by
an undertaking holding an alvará. -/
def mayExercise (holdsAlvara : Bool) : Bool := holdsAlvara

/-- Source: DL 255/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Alvarás are "intransmissíveis": a transfer is
never valid, whatever the transferee. -/
def transferValid (_transfereeMeetsRequirements : Bool) : Bool := false

/-- Source: DL 255/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). An alvará is issued for a term not exceeding five
years (term counted in months). -/
def termValid (termMonths : Nat) : Bool := termMonths ≤ 60

/-- Source: DL 255/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Expiry of an alvará issued on `issue` for
`termMonths` months (art. 279 c) CC). -/
def alvaraExpiry (issue : Date) (termMonths : Nat) : Date := addMonths issue termMonths

/-- Source: DL 255/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Renewal requires proof that the access
requirements are still met; the renewed term is again subject to the five-year ceiling. -/
def renewalValid (requirementsProven : Bool) (newTermMonths : Nat) : Bool :=
  requirementsProven && termValid newTermMonths

/-- Latest possible expiry of a single alvará: five years from issue. -/
theorem expiry_le_five_years (issue : Date) (k : Nat) (h : termValid k = true) :
    monthIndex (alvaraExpiry issue k) ≤ monthIndex (addYears issue 5) := by
  simp only [termValid, decide_eq_true_eq] at h
  simp only [alvaraExpiry, addYears, monthIndex_addMonths]; omega

/-! ## Articles 6 and 7 — financial capacity and insurance -/

/-- Source: DL 255/1999 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Minimum share capital at the start of activity:
10 milhões de escudos. -/
def minShareCapital : Escudos := 10000000

/-- Source: DL 255/1999 [corpo] art. 6 n.º 1-2 (vigor 1900-01-01). Financial capacity: the portaria terms of
n.º 1 (input) and a share capital at the start of activity not below the n.º 2 minimum. -/
def financialCapacity (portariaTermsMet : Bool) (shareCapitalAtStart : Escudos) : Bool :=
  portariaTermsMet && decide (minShareCapital ≤ shareCapitalAtStart)

/-- Source: DL 255/1999 [corpo] art. 7 (vigor 1900-01-01). Minimum amount of the compulsory civil-liability
insurance: 20 milhões de escudos. -/
def minInsurance : Escudos := 20000000

/-- Source: DL 255/1999 [corpo] art. 7 (vigor 1900-01-01). The insurance must cover damage to clients or third
parties and its amount may not be below the minimum. -/
def insuranceCompliant (coversClientsAndThirdParties : Bool) (amount : Escudos) : Bool :=
  coversClientsAndThirdParties && decide (minInsurance ≤ amount)

/-! ## Articles 9 and 10 — permanence of requirements -/

/-- Source: DL 255/1999 [corpo] art. 9 n.º 1 (vigor 2013-01-27). The access requirement is of permanent
verification: the undertaking breaches it if, when asked, it does not prove the requirement is met. -/
def proofDutyMet (requested provenWhenRequested : Bool) : Bool := !requested || provenWhenRequested

/-- Source: DL 255/1999 [corpo] art. 9 n.º 2 (vigor 2013-01-27). Last day to communicate a change to the pacto
social (administration, management, seat), 30 days from its occurrence. -/
def communicationDeadline (occurrence : Date) : Date := occurrence.addDays 30

/-- Source: DL 255/1999 [corpo] art. 9 n.º 2 (vigor 2013-01-27). Communication is timely if made by the deadline;
`none` means no communication. -/
def communicationTimely (occurrence : Date) (communicated : Option Date) : Bool :=
  match communicated with
  | some c => decide (c.toDays ≤ (communicationDeadline occurrence).toDays)
  | none => false

/-- Source: DL 255/1999 [corpo] art. 10 n.º 1 (vigor 2013-01-27). Deadline to cure a supervening lack of access
requirements: one year from its occurrence. -/
def cureDeadline (occurrence : Date) : Date := addYears occurrence 1

/-- Source: DL 255/1999 [corpo] art. 10 n.º 1 e 3 (vigor 2013-01-27). The licence lapses on `today` if the
one-year period has run out (`today` after the deadline) without the lack being cured by the deadline. -/
def licenceLapsed (occurrence today : Date) (curedOn : Option Date) : Bool :=
  let dl := cureDeadline occurrence
  decide (dl < today) &&
    match curedOn with
    | some c => !decide (c ≤ dl)
    | none => true

/-- Curing within the year always prevents the lapse. -/
theorem cured_in_time_no_lapse (occ today c : Date) (h : c ≤ cureDeadline occ) :
    licenceLapsed occ today (some c) = false := by
  simp [licenceLapsed, h]

/-- Before the year has run out the licence never lapses, cured or not. -/
theorem no_lapse_within_year (occ today : Date) (cur : Option Date) (h : ¬ cureDeadline occ < today) :
    licenceLapsed occ today cur = false := by
  simp [licenceLapsed, h]

/-! ## Article 16 — prescription -/

/-- Source: DL 255/1999 [corpo] art. 16 (vigor 1900-01-01). The indemnity right arising from the
transitário's liability prescribes 10 months after the conclusion of the contracted service; last
day of the period, passed from a Sunday or holiday. -/
def prescriptionEnd (serviceConcluded : Date) : Date := passaFim (addMonths serviceConcluded 10)

/-- Source: DL 255/1999 [corpo] art. 16 (vigor 1900-01-01). The right is prescribed on `today` once the period
has ended. -/
def prescribed (serviceConcluded today : Date) : Bool := decide (prescriptionEnd serviceConcluded < today)

/-- The ten months from 9 May 2024 end on Sunday, 9 March 2025: the last day is Monday, the 10th. -/
example : prescribed ⟨2024, 5, 9⟩ ⟨2025, 3, 10⟩ = false ∧
    prescribed ⟨2024, 5, 9⟩ ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-! ## Article 19 — contra-ordenações -/

/-- Offences of art. 19 n.º 1. -/
inductive Offence
  | unlicensed       -- a)
  | noInsurance      -- b)
  | noCommunication  -- c) art. 9 n.º 2
  | noIdentification -- d) art. 12
  deriving DecidableEq, Repr

/-- Offender type, relevant only for a). -/
inductive Offender
  | singular
  | collective
  deriving DecidableEq, Repr

/-- Source: DL 255/1999 [corpo] art. 19 n.º 1 a)-d) (vigor 1900-01-01). Coima frame (min, max) in escudos. -/
def coimaFrame : Offence → Offender → Escudos × Escudos
  | .unlicensed, .singular => (250000, 750000)
  | .unlicensed, .collective => (1000000, 3000000)
  | .noInsurance, _ => (750000, 2500000)
  | .noCommunication, _ => (50000, 150000)
  | .noIdentification, _ => (50000, 150000)

/-- Source: DL 255/1999 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable: the
offence is punishable whether consummated or attempted, intentional or negligent. -/
def punishable (_attempted _negligent : Bool) : Bool := true

/-- A coima is lawful if within the frame. -/
def coimaLawful (o : Offence) (p : Offender) (c : Escudos) : Bool :=
  decide ((coimaFrame o p).1 ≤ c ∧ c ≤ (coimaFrame o p).2)

theorem frames_wellformed : ∀ o p, (coimaFrame o p).1 ≤ (coimaFrame o p).2 := by
  intro o p; cases o <;> cases p <;> decide

/-- For unlicensed activity, the collective frame lies entirely above the singular one. -/
theorem collective_above_singular :
    (coimaFrame .unlicensed .singular).2 < (coimaFrame .unlicensed .collective).1 := by decide

/-- 19 b) starts exactly where 19 a) ends for a natural person. -/
theorem insurance_min_eq_unlicensed_singular_max :
    (coimaFrame .noInsurance .singular).1 = (coimaFrame .unlicensed .singular).2 := by decide

/-! ## Article 21 — accessory sanction -/

/-- Source: DL 255/1999 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Maximum duration of the interdiction: two years
(24 months). -/
def maxInterdictionMonths : Nat := 24

/-- End of the one-year window opened by the first final decision or voluntary payment (`anchor`). -/
def windowEnd (anchor : Date) : Date := addYears anchor 1

/-- Number of infractions committed in the window `[anchor, anchor + 1 year]`. -/
def inWindow (anchor : Date) (infractions : List Date) : Nat :=
  (infractions.filter (fun d => decide (anchor ≤ d ∧ d ≤ windowEnd anchor))).length

/-- Source: DL 255/1999 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Reading A: the infraction that led to the first
decision counts, so two further infractions in the year suffice. -/
def interdictionAvailableA (anchor : Date) (laterInfractions : List Date) : Bool :=
  decide (2 ≤ inWindow anchor laterInfractions)

/-- Source: DL 255/1999 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Reading B: three infractions committed within
the year after the anchor. -/
def interdictionAvailableB (anchor : Date) (laterInfractions : List Date) : Bool :=
  decide (3 ≤ inWindow anchor laterInfractions)

/-- Source: DL 255/1999 [corpo] art. 21 n.º 1-3 (vigor 1900-01-01). The interdiction is lawful only if available
(under the chosen reading), at most two years long, and it entails deposit of the licence with the DGTT. -/
def interdictionLawful (available : Bool) (months : Nat) (licenceDeposited : Bool) : Bool :=
  available && decide (months ≤ maxInterdictionMonths) && licenceDeposited

theorem readingB_implies_readingA (a : Date) (l : List Date) :
    interdictionAvailableB a l = true → interdictionAvailableA a l = true := by
  simp only [interdictionAvailableA, interdictionAvailableB, decide_eq_true_eq]; omega

/-- Two later infractions inside the window: available under reading A, not under B. -/
theorem readings_differ :
    interdictionAvailableA ⟨2000, 1, 10⟩ [⟨2000, 3, 1⟩, ⟨2000, 6, 1⟩] = true ∧
    interdictionAvailableB ⟨2000, 1, 10⟩ [⟨2000, 3, 1⟩, ⟨2000, 6, 1⟩] = false := by decide

/-! ## Article 22 — proceeds of coimas -/

/-- Source: DL 255/1999 [corpo] art. 22 a)-b) (vigor 1900-01-01). Split of the proceeds: 40 % to the DGTT
(floored), the remainder (60 %) to the State. -/
def proceedsSplit (total : Escudos) : Escudos × Escudos :=
  let dgtt := total * 40 / 100
  (dgtt, total - dgtt)

theorem split_exhaustive (t : Escudos) : (proceedsSplit t).1 + (proceedsSplit t).2 = t := by
  simp only [proceedsSplit, Escudos] at *; omega

/-- When the total is a multiple of 5 the split is exact: the State gets exactly 60 %. -/
theorem split_exact (k : Int) : (proceedsSplit (5 * k)).2 * 100 = 5 * k * 60 := by
  simp only [proceedsSplit, Escudos] at *; omega

/-! ## Article 24 — licences under DL 43/83 -/

/-- Source: DL 255/1999 [corpo] art. 24 (vigor 1900-01-01). Licences issued under DL 43/83 lapse one year after
the entry into force `eif` of this decree. -/
def oldLicenceValid (eif today : Date) : Bool := decide (today ≤ addYears eif 1)

/-- Source: DL 255/1999 [corpo] art. 24 (vigor 1900-01-01). A new title is issued to holders who prove the access
requirements and the possession of the compulsory insurance. -/
def newTitleIssued (heldOldLicence requirementsProven insuranceProven : Bool) : Bool :=
  heldOldLicence && requirementsProven && insuranceProven

/-- Without proof of the art. 7 insurance no new title is issued, whatever else is shown. -/
theorem no_title_without_insurance (o r : Bool) : newTitleIssued o r false = false := by
  cases o <;> cases r <;> rfl

end Law.Acts.DL_255_1999.P007
