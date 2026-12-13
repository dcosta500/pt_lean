import Law.Common

/-!
# DL 15/1993 (drugs): search and expert examination, coercion, destruction, sanctions, deadlines

## Articles formalized
53 (search/expert examination: authorisation and refusal offence), 55 (treatment obligation as coercion measure, limit on
pre-trial detention), 62 n.º 4 (destruction deadlines), 67 (accessory sanctions in contra-ordenação proceedings),
70-A (annual report date), 71 n.º 2 (periodic update of the portaria), 76 (entry into force and regulation deadline).

## Modelling choices and readings
* Facts left to judgment (indícios, "se necessário", "necessidades cautelares de especial relevância", "sempre que possível",
  "revelem uma necessidade de intervenção") are Boolean inputs.
* Art. 53 n.º 3: the "sem prejuízo do n.º 1 do artigo anterior" carve-out is modelled by a Boolean `art52n1Applies`
  (the case in which art. 52 n.º 1 dispenses authorisation); we do not read art. 52 here.
* Art. 62 n.º 4: "No prazo de cinco dias após a junção do relatório" is counted in calendar days (the text says no
  working days); the order's compliance time ("não superior a 30 dias") is counted from the order, the text does not say
  from where else it could run.
* Art. 76 n.º 1: "30 dias após a sua publicação" is publication date + 30 calendar days (publication: 1993-01-22).
  The 60-day regulation period of n.º 2 is counted from the same date.
* Art. 71 n.º 2 is modelled only as a "due" predicate; "sempre que possível" is an input.

## Findings
None.

## Left out
Arts. 65 and 68 (triaged); art. 62 n.os 1–3, 5–8 (procedure / organisational); art. 53 n.os 1–2 (open-textured
operational duties are only reflected through the Boolean inputs of n.º 3 and n.º 4).
-/

namespace Law.Acts.DL_15_1993.P002

open Law

/-! ## Art. 53 -/

/-- Inputs for art. 53 n.º 3–4. -/
structure Search where
  /-- the person consents to the search / expert examination -/
  consent : Bool
  /-- art. 52 n.º 1 applies (carve-out of n.º 3, "sem prejuízo do que se refere no n.º 1 do artigo anterior") -/
  art52n1Applies : Bool
  /-- prior authorisation of the competent judicial authority was given -/
  judicialAuthorisation : Bool
  /-- the person was duly warned of the criminal consequences of the refusal -/
  warned : Bool
  /-- the person refuses to be submitted to the search or examination -/
  refuses : Bool

/-- Source: DL 15/1993 [decreto] art. 53 n.º 3 (vigor 1900-01-01). Without consent, the search/examination depends on prior
judicial authorisation, except where art. 52 n.º 1 applies. -/
def Search.lawful (s : Search) : Bool :=
  s.consent || s.art52n1Applies || s.judicialAuthorisation

/-- Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Refusal offence: warned person refuses a search or examination
authorised under n.º 3 (i.e. lacking consent, authorised by the judicial authority). -/
def Search.refusalOffence (s : Search) : Bool :=
  s.warned && s.refuses && !s.consent && s.judicialAuthorisation

/-- Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01). Penalty frame of the refusal: prison up to 2 years or fine up
to 240 days; `(maxPrisonYears, maxFineDays)`. -/
def refusalFrame : Nat × Nat := (2, 240)

/-- Source: DL 15/1993 [decreto] art. 53 n.º 4 (vigor 1900-01-01). A sentence is within the frame (prison in days, fine in days). -/
def refusalSentenceOk (prisonDays fineDays : Nat) : Bool :=
  (prisonDays == 0 && fineDays ≤ 240) || (fineDays == 0 && prisonDays ≤ 2 * 365)

/-- Without a warning or without authorisation, there is no refusal offence. -/
theorem no_offence_without_warning (s : Search) (h : s.warned = false) : s.refusalOffence = false := by
  simp [Search.refusalOffence, h]

theorem no_offence_without_authorisation (s : Search) (h : s.judicialAuthorisation = false) :
    s.refusalOffence = false := by
  simp [Search.refusalOffence, h]

/-- A person who refuses and is punished under n.º 4 was necessarily searched lawfully: the offence implies lawfulness. -/
theorem offence_implies_lawful (s : Search) (h : s.refusalOffence = true) : s.lawful = true := by
  simp [Search.refusalOffence, Search.lawful] at *
  simp [h]

/-- Art. 53 n.º 3–4 gap: someone who refuses where art. 52 n.º 1 applies but no authorisation was issued is not
covered by n.º 4 (which needs an authorisation "nos termos do número anterior"). -/
theorem art52_refusal_not_offence :
    ({ consent := false, art52n1Applies := true, judicialAuthorisation := false, warned := true, refuses := true } : Search).refusalOffence
      = false := by decide

/-! ## Art. 55 -/

/-- Source: DL 15/1993 [decreto] art. 55 n.º 1 (vigor 1900-01-01). The judge may impose the obligation of treatment if the
alleged crime carries a maximum prison term above three years (in years) and the defendant was found to be drug-dependent under art. 52. -/
def canImposeTreatment (maxPrisonYears : Nat) (toxicodependent : Bool) : Bool :=
  decide (maxPrisonYears > 3) && toxicodependent

/-- Source: DL 15/1993 [decreto] art. 55 n.º 4 (vigor 1900-01-01). Pre-trial detention is not imposed on a defendant with a
treatment programme under way, unless concrete precautionary needs of special relevance exist. -/
def pretrialDetentionAllowed (inTreatment : Bool) (specialPrecautionaryNeeds : Bool) : Bool :=
  !inTreatment || specialPrecautionaryNeeds

/-- Exactly three years maximum is not enough for n.º 1. -/
theorem treatment_threshold_strict : canImposeTreatment 3 true = false ∧ canImposeTreatment 4 true = true := by decide

/-- Without a treatment programme art. 55 n.º 4 does not restrict detention. -/
theorem detention_free_without_treatment (n : Bool) : pretrialDetentionAllowed false n = true := by simp [pretrialDetentionAllowed]

/-! ## Art. 62 n.º 4 -/

/-- Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01). Latest date of the order to destroy the remaining drug:
five days after the lab report is joined. -/
def destructionOrderDeadline (reportJoined : Date) : Date := reportJoined.addDays 5

/-- Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01). Latest date for carrying out the order: not more than 30 days
after the order. -/
def destructionExecutionDeadline (orderDate : Date) : Date := orderDate.addDays 30

/-- Source: DL 15/1993 [decreto] art. 62 n.º 4 (vigor 1900-01-01). Both deadlines respected. -/
def destructionOnTime (reportJoined orderDate executedDate : Date) : Bool :=
  orderDate ≤ destructionOrderDeadline reportJoined && executedDate ≤ destructionExecutionDeadline orderDate

example : destructionOnTime ⟨2024, 1, 10⟩ ⟨2024, 1, 15⟩ ⟨2024, 2, 14⟩ = true := by decide +kernel
example : destructionOnTime ⟨2024, 1, 10⟩ ⟨2024, 1, 16⟩ ⟨2024, 2, 14⟩ = false := by decide +kernel

/-! ## Art. 67 -/

/-- Accessory sanctions of art. 67 n.º 1. -/
structure AccessorySanctions where
  /-- apprehension of objects used in the offence (n.º 1 proper) -/
  seizure : Bool
  /-- revocation or suspension of the authorisation (a) -/
  authorisationRevoked : Bool
  /-- ban from profession or activity (b), in months, 0 = none -/
  banMonths : Nat

/-- Source: DL 15/1993 [decreto] art. 67 n.º 1 (vigor 1900-01-01). Admissible accessory sanctions: the ban is at most three years
(36 months); the sanctions presuppose a contra-ordenação proceeding. -/
def AccessorySanctions.admissible (a : AccessorySanctions) (inContraOrdenacaoProceeding : Bool) : Bool :=
  (!(a.seizure || a.authorisationRevoked || decide (a.banMonths > 0)) || inContraOrdenacaoProceeding) &&
    decide (a.banMonths ≤ 36)

/-- Source: DL 15/1993 [decreto] art. 67 n.º 2 (vigor 1900-01-01). If the same fact is also a crime, the agent is punished for
the crime, but the accessory sanctions of the contra-ordenação may still apply. Returns
`(punishedAsCrime, accessoryStillApplicable)`. -/
def concurrence (alsoCrime : Bool) : Bool × Bool := (alsoCrime, true)

theorem ban_limit_three_years (a : AccessorySanctions) (h : a.admissible true = true) : a.banMonths ≤ 36 := by
  simp [AccessorySanctions.admissible] at h
  exact h

theorem accessory_survives_crime : (concurrence true).2 = true := rfl

/-! ## Art. 70-A -/

/-- Source: DL 15/1993 [decreto] art. 70-A n.º 1 (vigor 1996-09-08). The Government's annual report on drug dependence is due
to the Assembleia da República by 31 March of each year. -/
def annualReportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: DL 15/1993 [decreto] art. 70-A n.º 1 (vigor 1996-09-08). Report delivered on time. -/
def annualReportOnTime (year : Nat) (delivered : Date) : Bool := delivered ≤ annualReportDeadline year

/-! ## Art. 71 -/

/-- Source: DL 15/1993 [decreto] art. 71 n.º 2 (vigor 2023-10-01). The portaria must be updated, where possible, every six
months, or as soon as scientific developments or consumption indicators show a need to intervene. -/
def portariaUpdateDue (monthsSinceLastUpdate : Nat) (possible needShown : Bool) : Bool :=
  needShown || (decide (monthsSinceLastUpdate ≥ 6) && possible)

theorem update_due_when_need (m : Nat) (p : Bool) : portariaUpdateDue m p true = true := by simp [portariaUpdateDue]

/-! ## Art. 76 -/

/-- Publication date of DL 15/93 (DR 18/1993, 1993-01-22). -/
def publication : Date := ⟨1993, 1, 22⟩

/-- Source: DL 15/1993 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 15/1993 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Regulation of arts. 2 n.os 4 and 5, 5 to 20 and 65 within 60
days after publication. -/
def regulationDeadline : Date := publication.addDays 60

theorem entry_date : entryIntoForce = ⟨1993, 2, 21⟩ := by decide +kernel

theorem regulation_date : regulationDeadline = ⟨1993, 3, 23⟩ := by decide +kernel

/-- The regulation deadline falls after entry into force: the regulated provisions are in force for 30 days
before the regulation is due. -/
theorem regulation_after_entry : entryIntoForce < regulationDeadline := by decide +kernel

end Law.Acts.DL_15_1993.P002
