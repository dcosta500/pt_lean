import Law.Common

/-!
# Portaria 139/2007 — Regulamento do registo das IPSS (batch 007)

## Articles formalized
* [decreto] art. 3 — entry into force 30 days after publication (DR of 2007-01-29).
* [anexo] art. 9 — date on which a registration counts as made.
* [anexo] art. 11 — provisional registration (optional, n.º 1; mandatory after 120 days of silence, n.º 2).
* [anexo] art. 12 — lapse of a provisional registration (120 days, extendable once by 120).
* [anexo] art. 13 — ex officio cancellation (supervening refusal ground; 2 years of inactivity,
  extendable by 1 year; prior opinion of the representative bodies in case b)).
* [anexo] art. 17 — filing deadline (60 days) and minimum number of signatories (≥ 2 × governing-body seats).
* [anexo] art. 23 — 60-day deadline to supply missing documents, on pain of discontinuance.
* [anexo] art. 25 — 30/60-day deadlines for the CDSS opinion and DGSS decision, and their interruption.

## Modelling choices
* Days are abstract day numbers (`Nat`, e.g. `Date.toDays`); periods are counted in calendar days
  from the triggering event. The Portaria says nothing on suspension at weekends or on CPA counting rules;
  those are left out.
* "Interrompem-se" (art. 25 n.º 3) is read in its technical sense: the period restarts in full from the
  end of the interrupting event (the date the requested elements/opinion arrive), given as an input.
* Judgment calls ("dúvidas", "casos devidamente fundamentados", refusal grounds of art. 10) are `Bool` inputs.
* Cross-references read in the DB (anexo arts. 6, 10, 22, 24) are only used for their wording; their
  content is not formalized here.

## Findings
* `late_branch_unreachable_if_procedure_ends` (art. 9 n.º 2 with art. 23 n.º 1; depends on the
  reading): art. 9 n.º 2 dates the constitution registration at the receipt of the documents
  requested under art. 23 n.º 1 «quando as instituições os não apresentem no prazo de 60 dias».
  Art. 23 n.º 1 (2019 wording) asks for them in 60 days «sob pena de não ser dado seguimento ao
  procedimento». First reading: after the 60 days the procedure ends. Then the late branch of art.
  9 n.º 2 is never reached. Second reading: the procedure only stops until the documents arrive.
  Then the two articles work together and the registration has the date of receipt. Art. 9 n.º 2
  itself supports the second reading, and so does the Código do Procedimento Administrativo (DL
  4/2015, anexo), art. 132 n.º 1, which declares «deserto» only the procedure «parado por mais de
  seis meses». Portaria 380/2019, which gave art. 23 this wording, is not in the DB, so the earlier
  wording was not checked.
* Art. 12 n.º 1 starts the 120-day lapse period at the «notificação referida no n.º 2 do artigo
  11.º». The cross-reference is wrong: art. 11 n.º 2 is about the case where «não tiver sido feita
  qualquer notificação». The notification meant is that of art. 11 n.º 3, «das diligências
  necessárias à conversão do registo provisório em definitivo», since art. 12 n.º 1 is about the
  «elementos necessários à conversão do registo em definitivo». The provisional registration
  lapses, and the 120 days run from that notification. The literal reading in the code only shows
  the error (`literal_reference_gives_n1_no_start`, `readings_differ_on_art11n1`).

## Notes (not findings)
* `art9_branches_differ`: the two branches of art. 9 n.º 2 give different dates when the documents
  arrive late.
* Art. 13 n.º 1 b): the two-year inactivity period can reach at most 3 years (`cancellation_window_bounds`).
* Art. 12 n.º 3: after lapse, a new provisional registration is excluded; encoded in `newProvisionalAllowed`.

## Left out
Art. 9 n.º 1 (registration by despacho of the director-general), the waiver of documents already
filed (art. 12 n.º 3), art. 23 n.º 2 (other elements that the CDSS may request) and the counting
rules of the CPA.
-/

namespace Law.Acts.Portaria_139_2007.P007

open Law

/-! ## Decreto art. 3 — entry into force -/

/-- Source: Portaria 139/2007 [decreto] art. 3 (vigor 1900-01-01). Publication date (DR n.º 20/2007, 2007-01-29, from the DB header). -/
def publication : Date := ⟨2007, 1, 29⟩

/-- Source: Portaria 139/2007 [decreto] art. 3 (vigor 1900-01-01). Enters into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

example : entryIntoForce = ⟨2007, 2, 28⟩ := by decide +kernel

/-! ## Anexo art. 9 — effective date of the registration -/

/-- Kind of act registered (art. 9 n.ºs 2–4). -/
inductive ActKind
  | constitution
  | foundationNeedingTutelage   -- fundações de solidariedade social que carecem de intervenção da entidade tutelar
  | other
  deriving DecidableEq, Repr

/-- Inputs to art. 9: day of receipt of the request, of late documents (art. 23 n.º 1),
of the tutelary decision, and of the deferring despacho. -/
structure Art9Input where
  kind : ActKind
  requestReceived : Nat
  /-- Day the documents requested under art. 23 n.º 1 were received, if any were requested. -/
  docsReceived : Option Nat
  /-- Day the art. 23 n.º 1 notification was made (start of its 60-day period). -/
  docsNotified : Nat
  tutelaryDecision : Nat
  deferralDespacho : Nat

/-- Source: Portaria 139/2007 [anexo] art. 23 n.º 1 (vigor 2019-11-01). Documents are on time if received within 60 days of the CDSS notification. -/
def docsOnTime (notified received : Nat) : Bool := received ≤ notified + 60

/-- Source: Portaria 139/2007 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Constitution: request date, or receipt of the art. 23 n.º 1 documents when not supplied within 60 days. Also n.ºs 3–4 for the other kinds. -/
def registrationDate (i : Art9Input) : Nat :=
  match i.kind with
  | .constitution =>
      match i.docsReceived with
      | some r => if docsOnTime i.docsNotified r then i.requestReceived else r
      | none => i.requestReceived
  | .foundationNeedingTutelage => i.tutelaryDecision
  | .other => i.deferralDespacho

/-- Source: Portaria 139/2007 [anexo] art. 23 n.º 1 (vigor 2019-11-01). The first reading of
the finding: the procedure continues only if the missing documents are supplied within 60 days. In
the second reading it stops until they arrive. -/
def procedureContinues (notified : Nat) (received : Option Nat) : Bool :=
  match received with
  | some r => docsOnTime notified r
  | none => false

/-- Whenever the documents arrive late, the art. 9 n.º 2 late branch dates the registration
strictly after the request date (taking documents to arrive after the request). -/
theorem art9_branches_differ (i : Art9Input) (r : Nat) (hk : i.kind = .constitution)
    (hd : i.docsReceived = some r) (hlate : i.docsNotified + 60 < r) (hreq : i.requestReceived < r) :
    registrationDate i ≠ i.requestReceived := by
  unfold registrationDate docsOnTime
  rw [hk, hd]
  have : ¬ (r ≤ i.docsNotified + 60) := by omega
  simp [this]
  omega

/-- Finding, if the procedure ends after the 60 days of art. 23 n.º 1: any constitution procedure
that continues uses the request date, and the late branch of art. 9 n.º 2 is never reached. -/
theorem late_branch_unreachable_if_procedure_ends (i : Art9Input) (hk : i.kind = .constitution)
    (hc : i.docsReceived.isSome → procedureContinues i.docsNotified i.docsReceived = true) :
    registrationDate i = i.requestReceived := by
  unfold registrationDate
  rw [hk]
  cases h : i.docsReceived with
  | none => rfl
  | some r =>
    have := hc (by simp [h])
    simp [h, procedureContinues] at this
    simp [this]

/-! ## Anexo arts. 11–12 — provisional registration and its lapse -/

/-- Source: Portaria 139/2007 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Provisional registration *may* be made when there are doubts on art. 6 n.º 2 d) (viability and social interest). -/
def provisionalAllowedN1 (doubtsViability : Bool) : Bool := doubtsViability

/-- Source: Portaria 139/2007 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Provisional registration *must* be made when, with doubts on art. 10 a)/b), no notification reached the institution within 120 days of receipt at the CDSS. -/
def provisionalMandatoryN2 (doubtsArt10ab : Bool) (received : Nat) (notified : Option Nat) : Bool :=
  doubtsArt10ab &&
    match notified with
    | none => true
    | some n => received + 120 < n

/-- Which paragraph of art. 11 the provisional registration was made under. -/
inductive ProvisionalBasis | n1 | n2
  deriving DecidableEq, Repr

/-- Notifications relevant to the lapse period. -/
structure LapseFacts where
  basis : ProvisionalBasis
  /-- A (late) notification about the art. 10 doubts, i.e. the one art. 11 n.º 2 speaks of. -/
  art11n2Notice : Option Nat
  /-- Notification of the steps needed for conversion (art. 11 n.º 3). -/
  art11n3Notice : Option Nat

/-- Reading of art. 12 n.º 1's cross-reference. -/
inductive Reading | literal | n3
  deriving DecidableEq, Repr

/-- Source: Portaria 139/2007 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Start of the 120-day lapse period: "notificação referida no n.º 2 do artigo 11.º", literally (only n.º 2 registrations) or read as the n.º 3 notification. -/
def lapseStart (rd : Reading) (f : LapseFacts) : Option Nat :=
  match rd with
  | .literal => match f.basis with
      | .n2 => f.art11n2Notice
      | .n1 => none
  | .n3 => f.art11n3Notice

/-- Source: Portaria 139/2007 [anexo] art. 12 n.º 2 (vigor 1900-01-01). 120 days, extendable once by 120 in duly justified cases. -/
def lapsePeriod (extended : Bool) : Nat := if extended then 240 else 120

/-- Source: Portaria 139/2007 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The provisional registration has lapsed on day `today` if the conversion elements were not supplied within the period. -/
def lapsed (rd : Reading) (f : LapseFacts) (extended : Bool) (elementsSupplied : Option Nat)
    (today : Nat) : Bool :=
  match lapseStart rd f with
  | none => false
  | some s =>
    let deadline := s + lapsePeriod extended
    match elementsSupplied with
    | some e => decide (deadline < e) && decide (deadline < today)
    | none => decide (deadline < today)

/-- Source: Portaria 139/2007 [anexo] art. 12 n.º 3 (vigor 1900-01-01). After lapse, renewal needs a new request and no new provisional registration is allowed. -/
def newProvisionalAllowed (previouslyLapsed : Bool) : Bool := !previouslyLapsed

/-- Finding: with the reference to art. 11 n.º 2 as printed, the period of a registration made
under n.º 1 has no start. It shows the error in the reference: under n.º 3, the notification meant,
the registration lapses. -/
theorem literal_reference_gives_n1_no_start (f : LapseFacts) (h : f.basis = .n1) (ext : Bool)
    (e : Option Nat) (today : Nat) : lapsed .literal f ext e today = false := by
  simp [lapsed, lapseStart, h]

/-- The two readings differ for an art. 11 n.º 1 registration notified under n.º 3. -/
theorem readings_differ_on_art11n1 :
    let f : LapseFacts := ⟨.n1, none, some 0⟩
    lapsed .literal f false none 121 = false ∧ lapsed .n3 f false none 121 = true := by
  decide

/-- The lapse deadline is at most 240 days after the notification. -/
theorem lapse_deadline_bound (ext : Bool) : 120 ≤ lapsePeriod ext ∧ lapsePeriod ext ≤ 240 := by
  cases ext <;> decide

/-! ## Anexo art. 13 — ex officio cancellation -/

/-- Source: Portaria 139/2007 [anexo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Inactivity period: two years, extendable by one in duly justified cases. -/
def inactivityYears (extended : Bool) : Nat := if extended then 3 else 2

/-- Source: Portaria 139/2007 [anexo] art. 13 n.ºs 1 e 3 (vigor 1900-01-01). Cancellation: (a) supervening refusal ground, or (b) inactivity for the period, preceded by the opinion of the representative bodies. -/
def cancelled (supervRefusalGround : Bool) (yearsInactive : Nat) (extended : Bool)
    (representativeOpinionGiven : Bool) : Bool :=
  supervRefusalGround || (decide (inactivityYears extended ≤ yearsInactive) && representativeOpinionGiven)

theorem cancellation_window_bounds (y : Nat) (ext op : Bool) :
    (cancelled false y ext op = true → 2 ≤ y) ∧ (3 ≤ y → cancelled false y ext true = true) := by
  cases ext <;> simp [cancelled, inactivityYears] <;> omega

/-! ## Anexo art. 17 — request -/

/-- Source: Portaria 139/2007 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Request filed at the CDSS of the seat within 60 days of the act subject to registration. -/
def requestOnTime (actDay filedDay : Nat) : Bool := actDay ≤ filedDay && filedDay ≤ actDay + 60

/-- Source: Portaria 139/2007 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Constitution of an associação de solidariedade social: signed by members not fewer than twice the governing-body seats. -/
def enoughSignatories (governingSeats signatories : Nat) : Bool := 2 * governingSeats ≤ signatories

/-! ## Anexo art. 25 — deadlines for opinion and decision -/

/-- Source: Portaria 139/2007 [anexo] art. 25 n.ºs 1–2 (vigor 1900-01-01). 30 days for the CDSS opinion / DGSS decision; 60 days for the registration of the act of constitution. -/
def opinionPeriod (isConstitution : Bool) : Nat := if isConstitution then 60 else 30

/-- Source: Portaria 139/2007 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Deadline: period counted from receipt, restarting in full after the last interruption (elements requested under arts. 23–24, opinions of other entities, submission to the minister). -/
def opinionDeadline (isConstitution : Bool) (received : Nat) (lastInterruptionEnd : Option Nat) : Nat :=
  match lastInterruptionEnd with
  | none => received + opinionPeriod isConstitution
  | some t => max received t + opinionPeriod isConstitution

/-- An interruption never shortens the deadline. -/
theorem interruption_never_shortens (c : Bool) (r t : Nat) :
    opinionDeadline c r none ≤ opinionDeadline c r (some t) := by
  simp [opinionDeadline]; omega

/-- Without interruptions, the CDSS opinion plus the DGSS decision on a constitution end exactly 120 days
after receipt at the CDSS — the same day the art. 11 n.º 2 silence window closes. -/
theorem constitution_chain_fits_120 (r : Nat) :
    opinionDeadline true (opinionDeadline true r none) none = r + 120 := by
  simp [opinionDeadline, opinionPeriod]

end Law.Acts.Portaria_139_2007.P007
