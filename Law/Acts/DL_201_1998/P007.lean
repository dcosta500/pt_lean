import Law.Common

/-!
# DL 201/1998 (ship construction contract regime), articles 5 to 34 (batch 007)

## Articles formalized
* 5: identification by a number only, allowed for ships under 100 t of displacement or used exclusively in
  inland waters.
* 17: alterations imposed by supervening technical rules: 30-day notice-and-proposal duty from the start of the
  new rule's vigência (n.º 1); without agreement the builder must still carry them out and the court fixes price and
  time (n.º 2).
* 19: trials (n.º 1 sources), 30-day advance notice of the trials programme (n.º 2), costs on the builder except
  crew costs (n.º 3).
* 22: owner withdraws the ship within 10 days of acceptance unless another period is agreed; on failure, the
  creditor-default (mora creditória) consequence of art. 21 n.º 3 applies.
* 24: one-year warranty from acceptance for construction defects; correction or replacement duty, at the yard or,
  when the ship cannot reach it or the trip is manifestly inconvenient, at a suitable place.
* 26: 30-day communication of defects from knowledge, on pain of lapse; recognition by the builder is equivalent.
* 30: rights lapse two years from delivery; for hidden vices the two years run from the owner's knowledge.
* 34: entry into force 30 days after publication (published 1998-07-10, so 1998-08-09).

## Modelling choices and readings
* Dates are `Law.Date`; day periods use `Date.addDays`, year periods add to the year field (a 29 February start
  is left to the caller). Deadlines are inclusive ("dentro de", "no prazo de").
* Judgments ("manifesto inconveniente", whether the parties agreed, whether a vice is hidden) are `Bool` inputs.
* 30 n.º 2: "vício oculto" is read as the owner's knowledge replacing delivery as the start of the two years.
* 22: "o disposto no n.º 3 do artigo anterior" is art. 21 n.º 3 (read from the DB: the owner who does not accept in
  time incurs mora creditória); the cross-reference is correct and is applied to late withdrawal.

## Notes (not findings)
* 24 counts from acceptance, 30 from delivery. Acceptance normally follows delivery closely, but if acceptance comes
  more than one year after delivery, the end of the warranty year lies beyond the two-year lapse of art. 30 for
  non-hidden defects (`warranty_end_after_lapse_if_late_acceptance`); with acceptance within a year of delivery the
  warranty always ends inside the lapse window (`warranty_inside_lapse_window`). The late case only arises under the
  owner's own mora creditória, so it is noted, not reported.
* 30 n.º 2 has no long-stop: a hidden vice learnt of any number of years after delivery still opens a fresh
  two-year window (`hidden_vice_no_longstop`). This is the usual civil-law design (the warranty of art. 24 limits
  which defects are covered), so it is a note.
* DB metadata: arts. 19 and 21 show vigor 1998-07-31, while art. 34 read with the publication date gives
  1998-08-09; the citations below keep the DB vigor values.

## Left out
* 19 n.º 1 (which trials: contract, law and administration; no decidable condition beyond membership), 24 n.º 2
  beyond the remedy choice, 26 n.º 1 "direitos conferidos nos artigos seguintes" (their content, arts. 27-29, is
  outside the batch).
-/

namespace Law.Acts.DL_201_1998.P007

open Law

/-- Add whole years to a date (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem key_addYears (t : Date) (k : Nat) : (addYears t k).key = t.key + 10000 * k := by
  simp only [addYears, Date.key]; rw [Nat.add_mul]; omega

/-! ## Art. 5 — identification number -/

/-- Source: DL 201/1998 [corpo] art. 5 (vigor 1900-01-01). Ships under 100 t displacement, or used exclusively in
inland waters, may be identified by a number from the competent public service alone. -/
def numberOnlyIdAllowed (displacementTonnes : Nat) (inlandWatersOnly : Bool) : Bool :=
  decide (displacementTonnes < 100) || inlandWatersOnly

/-- Exactly 100 t is not "inferior a 100 t": such a sea-going ship needs full identification. -/
theorem art5_cliff_at_100 :
    numberOnlyIdAllowed 99 false = true ∧ numberOnlyIdAllowed 100 false = false := by decide

/-! ## Art. 17 — alterations imposed by new rules -/

/-- Source: DL 201/1998 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Last day for the builder to notify the owner and
propose price (and, if needed, new delivery date): 30 days from the start of the new rule's vigência. -/
def alterationNoticeDeadline (ruleInForce : Date) : Date := ruleInForce.addDays 30

/-- Source: DL 201/1998 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The builder's notice is timely. -/
def alterationNoticeTimely (ruleInForce notice : Date) : Bool :=
  decide (notice ≤ alterationNoticeDeadline ruleInForce)

/-- Outcome of an imposed alteration. -/
inductive AlterationOutcome
  | agreedTerms        -- parties agree price and date
  | builderAltersCourtFixes  -- builder must alter; court fixes price and time
  deriving DecidableEq, Repr

/-- Source: DL 201/1998 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Without agreement the builder must still carry
out the imposed alterations, and the court fixes the price and time modifications. The alteration is made in
both cases (it is imposed by law). -/
def alterationOutcome (partiesAgree : Bool) : AlterationOutcome :=
  if partiesAgree then .agreedTerms else .builderAltersCourtFixes

/-! ## Art. 19 — trials -/

/-- Source: DL 201/1998 [corpo] art. 19 n.º 2 (vigor 1998-07-31). The builder must inform the owner of the trials
programme at least 30 days before: the notice is timely iff notice + 30 days ≤ first trial. -/
def trialsNoticeTimely (notice firstTrial : Date) : Bool :=
  decide (notice.addDays 30 ≤ firstTrial)

/-- Cost items of the trials. -/
inductive TrialCost
  | crew
  | other
  deriving DecidableEq, Repr

/-- Source: DL 201/1998 [corpo] art. 19 n.º 3 (vigor 1998-07-31). Trial costs are borne by the builder, except
crew costs. Returns `true` when the builder pays. -/
def builderPays : TrialCost → Bool
  | .crew => false
  | .other => true

/-- Source: DL 201/1998 [corpo] art. 19 n.º 3 (vigor 1998-07-31). Builder's share of the trial costs (cents). -/
def builderTrialCost (crewCost otherCost : Cents) : Cents := otherCost + (if builderPays .crew then crewCost else 0)

theorem builderTrialCost_ignores_crew (c₁ c₂ o : Cents) :
    builderTrialCost c₁ o = builderTrialCost c₂ o := by
  simp [builderTrialCost, builderPays]

/-! ## Arts. 21 n.º 3 and 22 — acceptance and withdrawal -/

/-- Source: DL 201/1998 [corpo] art. 21 n.º 3 (vigor 1998-07-31). An owner who does not accept the ship in due
time incurs mora creditória (civil law). Used by art. 22. -/
def creditorDefault (dueDate actual : Date) : Bool := decide (dueDate < actual)

/-- Source: DL 201/1998 [corpo] art. 22 (vigor 1900-01-01). Last day to withdraw the ship from the yard: 10 days
after acceptance, unless another period was agreed. -/
def withdrawalDeadline (acceptance : Date) (agreedDays : Option Nat) : Date :=
  acceptance.addDays (agreedDays.getD 10)

/-- Source: DL 201/1998 [corpo] art. 22 (vigor 1900-01-01). Late withdrawal triggers the mora creditória of
art. 21 n.º 3. -/
def lateWithdrawalDefault (acceptance withdrawal : Date) (agreedDays : Option Nat) : Bool :=
  creditorDefault (withdrawalDeadline acceptance agreedDays) withdrawal

/-! ## Art. 24 — warranty -/

/-- Source: DL 201/1998 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Last day of the one-year warranty for
construction defects, counted from acceptance. -/
def warrantyEnd (acceptance : Date) : Date := addYears acceptance 1

/-- Source: DL 201/1998 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A breakdown is covered when it results from a
construction defect and occurs within the warranty year. -/
def warrantyCovers (acceptance breakdown : Date) (constructionDefect : Bool) : Bool :=
  constructionDefect && decide (acceptance ≤ breakdown) && decide (breakdown ≤ warrantyEnd acceptance)

/-- Where the warranty repair is done. -/
inductive RepairPlace
  | builderYard
  | suitablePlace
  deriving DecidableEq, Repr

/-- Source: DL 201/1998 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Repair or replacement at the builder's yard,
unless the ship cannot reach it or the trip is manifestly inconvenient, then at a suitable place. -/
def repairPlace (cannotReachYard manifestInconvenience : Bool) : RepairPlace :=
  if cannotReachYard || manifestInconvenience then .suitablePlace else .builderYard

/-! ## Art. 26 — communication of defects -/

/-- Source: DL 201/1998 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Last day to communicate a defect: 30 days after
the owner learns of it. -/
def communicationDeadline (knowledge : Date) : Date := knowledge.addDays 30

/-- Source: DL 201/1998 [corpo] art. 26 n.º 1-2 (vigor 1900-01-01). The owner's defect rights survive iff the
defect was communicated within 30 days of knowledge, or the builder recognised it (equivalent to communication). -/
def communicationOk (knowledge : Date) (communication : Option Date) (builderRecognised : Bool) : Bool :=
  builderRecognised ||
    match communication with
    | some c => decide (c ≤ communicationDeadline knowledge)
    | none => false

/-- Recognition by the builder saves the rights whatever the owner did. -/
theorem recognition_suffices (k : Date) (c : Option Date) : communicationOk k c true = true := by
  simp [communicationOk]

/-! ## Art. 30 — lapse -/

/-- Source: DL 201/1998 [corpo] art. 30 n.º 1-2 (vigor 1900-01-01). Start of the two-year lapse period: delivery,
or the owner's knowledge for a hidden vice. -/
def lapseStart (delivery knowledge : Date) (hiddenVice : Bool) : Date :=
  if hiddenVice then knowledge else delivery

/-- Source: DL 201/1998 [corpo] art. 30 n.º 1-2 (vigor 1900-01-01). Last day to exercise the defect rights. -/
def lapseEnd (delivery knowledge : Date) (hiddenVice : Bool) : Date :=
  addYears (lapseStart delivery knowledge hiddenVice) 2

/-- Source: DL 201/1998 [corpo] art. 30 n.º 1-2 (vigor 1900-01-01). Rights exercised on `exercise` are not lapsed. -/
def rightsAlive (delivery knowledge exercise : Date) (hiddenVice : Bool) : Bool :=
  decide (exercise ≤ lapseEnd delivery knowledge hiddenVice)

/-- Arts. 26 + 30 combined: rights can be enforced iff communicated in time (or recognised) and exercised before
lapse. -/
def defectRightsEnforceable (delivery knowledge exercise : Date) (communication : Option Date)
    (builderRecognised hiddenVice : Bool) : Bool :=
  communicationOk knowledge communication builderRecognised && rightsAlive delivery knowledge exercise hiddenVice

/-- If acceptance is within a year of delivery, the warranty year ends no later than the two-year lapse of
art. 30 n.º 1. -/
theorem warranty_inside_lapse_window (delivery acceptance k : Date)
    (h : acceptance.key ≤ (addYears delivery 1).key) :
    (warrantyEnd acceptance).key ≤ (lapseEnd delivery k false).key := by
  simp only [warrantyEnd, lapseEnd, lapseStart, Bool.false_eq_true, ite_false, key_addYears] at *
  omega

/-- With acceptance more than a year after delivery, the end of the warranty year falls after the lapse of
non-hidden defect rights. -/
theorem warranty_end_after_lapse_if_late_acceptance (delivery acceptance k : Date)
    (h : (addYears delivery 1).key < acceptance.key) :
    (lapseEnd delivery k false).key < (warrantyEnd acceptance).key := by
  simp only [warrantyEnd, lapseEnd, lapseStart, Bool.false_eq_true, ite_false, key_addYears] at *
  omega

/-- Hidden vices have no long-stop: however many years after delivery the owner learns of one, prompt
communication and exercise keep the rights enforceable. -/
theorem hidden_vice_no_longstop (delivery : Date) (n : Nat) :
    let k := addYears delivery n
    defectRightsEnforceable delivery k k (some (communicationDeadline k)) false true = true := by
  simp only [defectRightsEnforceable, communicationOk, rightsAlive, lapseEnd, lapseStart, ite_true,
    Bool.false_or, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨Nat.le_refl _, ?_⟩
  show (addYears delivery n).key ≤ (addYears (addYears delivery n) 2).key
  rw [key_addYears (addYears delivery n) 2]; omega

/-! ## Art. 34 — entry into force -/

/-- Source: DL 201/1998 [corpo] art. 34 (vigor 1900-01-01). Entry into force 30 days after publication (DR I-A
n.º 157 of 1998-07-10). -/
def entryIntoForce : Date := (⟨1998, 7, 10⟩ : Date).addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨1998, 8, 9⟩ := by decide

end Law.Acts.DL_201_1998.P007
