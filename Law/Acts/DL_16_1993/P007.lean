import Law.Common

/-!
# DL 16/1993 (regime geral dos arquivos e do património arquivístico), batch 007

Articles formalized: 17, 31, 32, 35, 36, 37, 40, 41, 43, 48 (all of `[corpo]`).

Modelling choices and readings:
* Periods in days are computed on day numbers (`Date.toDays`), so `deadline = start + k`; periods in
  years/months use local `addYears`/`addMonths` (same day of month, clamped to the month's length).
  The statute does not say whether the start day counts; we take the plain `start + k` reading.
* Art. 17 n.º 1 limits ("imperativos de conservação", restrictions of the general access legislation)
  are judgment inputs (`Bool`). Art. 17 n.º 4 (private archives propose their own rules) is
  organisational and not modelled beyond this note.
* Art. 17 n.º 2 b) reads «Não sendo conhecida a data da morte» as: death is known to have occurred but
  its date is not; a person whose death is not known at all falls under neither a) nor b)
  (`nominative_never_without_death_knowledge`).
* Art. 32: the State's 30-day window and the municipality's window (30 days from the notification,
  which must come within 10 days of the communication) are compared in
  `municipal_window_after_state` / `municipal_window_bound`. The 30-day length of the municipal window
  is our reading: n.º 4 only says the period «para o exercício da preferência» starts at notification.
* Art. 37 «renovável por período de idêntica duração»: reading A = renewable once (max 2 years);
  reading B = renewable repeatedly. `abroad_cap_once` / `abroad_unbounded_repeated` show they diverge
  beyond 24 months.
* Art. 40 amounts are in escudos as printed («5000$00», «500000$00», «6000000$00»); no euro
  conversion is in the text. For legal persons only the maximum is printed; we take the 5000$00
  minimum as common to both.
* Art. 48: entry into force 30 days after publication; publication date 1993-01-23 is from the DR
  header shown in the DB («Série I-A de 1993-01-23»).

Notes (not findings):
* Art. 17 n.º 2: not knowing the date of death can open the documents earlier than knowing it.
  If death is known only as a fact, access needs 40 years since the document and 10 years since the
  death became known; if the date is known, 30 years since death. `unknown_date_can_open_earlier`
  shows a concrete case (document 1950, death 2000) where the b) route opens in 2011 and the a)
  route would open only in 2030. This follows from the literal text and is a design choice of the
  legislator rather than a contradiction, so it is recorded here, not as a finding.
* Art. 32 n.º 1 (30 days from the auction) and n.º 2 (intention declared when the hammer price is
  fixed) are read together: n.º 2 is the condition for preempting at auction, n.º 1 the window.

Findings: none.
-/

namespace Law.Acts.DL_16_1993.P007

open Law

/-- Same day/month `k` years later (calendar-year arithmetic). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `k` months later, day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 17 — access to archival documents -/

/-- Source: DL 16/1993 [corpo] art. 17 n.º 1 (vigor 2021-08-27). Access to documents in public archives is guaranteed save for conservation limits and general/special access-law restrictions (judgment inputs). -/
def generalAccess (conservationAllows restrictedByAccessLaw : Bool) : Bool :=
  conservationAllows && !restrictedByAccessLaw

/-- What is known about the person a nominative document concerns. -/
structure NominativeDoc where
  docDate : Date
  /-- the date of death, when known -/
  deathDate : Option Date
  /-- the moment the death became known (used when the date itself is unknown) -/
  deathKnownAt : Option Date

/-- Source: DL 16/1993 [corpo] art. 17 n.º 2 a) b) (vigor 2021-08-27). Documents with nominative data are accessible 30 years after death; if the date of death is unknown, 40 years after the document but not before 10 years after the death became known. -/
def nominativeAccessible (doc : NominativeDoc) (today : Date) : Bool :=
  match doc.deathDate with
  | some dd => decide (addYears dd 30 ≤ today)
  | none =>
    match doc.deathKnownAt with
    | some k => decide (addYears doc.docDate 40 ≤ today) && decide (addYears k 10 ≤ today)
    | none => false

/-- Source: DL 16/1993 [corpo] art. 17 n.º 3 (vigor 2021-08-27). Sensitive data of legal persons are communicable 30 years after extinction, unless the law sets a shorter period (`otherLawYears`). -/
def legalPersonPeriodYears (otherLawYears : Option Nat) : Nat :=
  match otherLawYears with
  | some k => min k 30
  | none => 30

/-- Source: DL 16/1993 [corpo] art. 17 n.º 3 (vigor 2021-08-27). Whether sensitive legal-person data are communicable on `today`. -/
def legalPersonDataCommunicable (extinction : Date) (otherLawYears : Option Nat) (today : Date) : Bool :=
  decide (addYears extinction (legalPersonPeriodYears otherLawYears) ≤ today)

/-- If neither the date nor the fact of death is known, n.º 2 never opens the documents. -/
theorem nominative_never_without_death_knowledge (d : Date) (today : Date) :
    nominativeAccessible ⟨d, none, none⟩ today = false := rfl

/-- Not knowing the date of death can open the file 19 years earlier than knowing it. -/
theorem unknown_date_can_open_earlier :
    nominativeAccessible ⟨⟨1950, 1, 1⟩, none, some ⟨2000, 6, 1⟩⟩ ⟨2011, 1, 1⟩ = true ∧
    nominativeAccessible ⟨⟨1950, 1, 1⟩, some ⟨2000, 6, 1⟩, none⟩ ⟨2029, 12, 31⟩ = false := by
  decide

/-- The legal-person period never exceeds 30 years. -/
theorem legalPerson_period_le_30 (o : Option Nat) : legalPersonPeriodYears o ≤ 30 := by
  cases o <;> simp [legalPersonPeriodYears, Nat.min_le_right]

/-! ## Art. 31 — alienation and change of holder -/

/-- Source: DL 16/1993 [corpo] art. 31 n.º 1 n.º 2 (vigor 1900-01-01). The intention to alienate a classified (or being-classified) archival good must be communicated, stating price and conditions, including sales at public auction. -/
def mustCommunicateIntent (classifiedOrPending : Bool) (_atAuction : Bool) : Bool :=
  classifiedOrPending

/-- Source: DL 16/1993 [corpo] art. 31 n.º 3 (vigor 1900-01-01). The alienation is voidable (anulável) when made without the required communication. -/
def alienationVoidable (classifiedOrPending intentCommunicated : Bool) : Bool :=
  mustCommunicateIntent classifiedOrPending false && !intentCommunicated

/-- How the claimant learned of the alienation. -/
inductive Knowledge where
  | auctionPublicity
  | actual (onDay : Nat)

/-- Source: DL 16/1993 [corpo] art. 31 n.º 3 n.º 4 (vigor 1900-01-01). Voidability may be argued within one year of knowledge; publicity of the auction does not start the period (`none` = period not running). -/
def annulmentDeadline : Knowledge → Option Date
  | .auctionPublicity => none
  | .actual d => some (addYears (Date.ofDays d) 1)

/-- Source: DL 16/1993 [corpo] art. 31 n.º 5 (vigor 1900-01-01). The effective alienation or change of holder must be communicated within the following 30 days (day number of the last day). -/
def holderChangeCommDeadline (eventDay : Nat) : Nat := eventDay + 30

/-! ## Art. 32 — right of pre-emption -/

/-- Source: DL 16/1993 [corpo] art. 32 n.º 1 (vigor 1900-01-01). The State may pre-empt within 30 days of the art. 31 n.º 1 communication or of the auction. -/
def stateWindowEnd (triggerDay : Nat) : Nat := triggerDay + 30

/-- Source: DL 16/1993 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Having pre-empted, the State must pay the price within two months, unless otherwise agreed (`agreedDeadline`). -/
def statePaymentDeadline (exercise : Date) (agreedDeadline : Option Date) : Date :=
  agreedDeadline.getD (addMonths exercise 2)

/-- Source: DL 16/1993 [corpo] art. 32 n.º 2 (vigor 1900-01-01). At auction the intention to pre-empt is declared when the hammer price is fixed, provided the communication came at least 10 days before. -/
def auctionPreemptionAvailable (communicationDay auctionDay : Nat) (declaredAtHammer : Bool) : Bool :=
  declaredAtHammer && decide (communicationDay + 10 ≤ auctionDay)

/-- Source: DL 16/1993 [corpo] art. 32 n.º 4 (vigor 1900-01-01). The management body must notify the interested municipality within 10 days of the communication. -/
def municipalNotificationTimely (communicationDay notificationDay : Nat) : Bool :=
  decide (communicationDay ≤ notificationDay) && decide (notificationDay ≤ communicationDay + 10)

/-- Source: DL 16/1993 [corpo] art. 32 n.º 4 (vigor 1900-01-01). The municipal pre-emption period runs from the notification (length read as the 30 days of n.º 1). -/
def municipalWindowEnd (notificationDay : Nat) : Nat := notificationDay + 30

/-- Who acquires by pre-emption. -/
inductive Preemptor where
  | state | municipality | managementBodyForMunicipality
  deriving DecidableEq, Repr

/-- Source: DL 16/1993 [corpo] art. 32 n.º 3 n.º 5 (vigor 1900-01-01). The State has priority; then municipalities for goods suitable for municipal archives; if the notification came too late for the municipality to act under n.º 2, the management body exercises the right. -/
def preemptor (stateExercises municipalSuitable municipalExercises notifiedTooLate : Bool) :
    Option Preemptor :=
  if stateExercises then some .state
  else if municipalSuitable && notifiedTooLate then some .managementBodyForMunicipality
  else if municipalSuitable && municipalExercises then some .municipality
  else none

/-- With a timely notification, the municipal window never closes before the State's. -/
theorem municipal_window_after_state (c n : Nat) (h : municipalNotificationTimely c n = true) :
    stateWindowEnd c ≤ municipalWindowEnd n := by
  simp [municipalNotificationTimely, stateWindowEnd, municipalWindowEnd] at *; omega

/-- ... and closes at most 40 days after the communication. -/
theorem municipal_window_bound (c n : Nat) (h : municipalNotificationTimely c n = true) :
    municipalWindowEnd n ≤ c + 40 := by
  simp [municipalNotificationTimely, municipalWindowEnd] at *; omega

/-- The State's choice always prevails. -/
theorem state_first (a b c : Bool) : preemptor true a b c = some .state := rfl

/-! ## Arts. 35–37 — export -/

/-- Source: DL 16/1993 [corpo] art. 35 n.º 1 (vigor 1900-01-01). The ministerial authorisation must be given within 60 days of filing the request. -/
def exportDecisionDeadline (filingDay : Nat) : Nat := filingDay + 60

/-- Source: DL 16/1993 [corpo] art. 35 n.º 2 (vigor 1900-01-01). With no decision when the 60 days end, the authorisation is deemed granted (tacit approval). -/
def exportTacitlyAuthorised (filingDay today : Nat) (decided : Bool) : Bool :=
  !decided && decide (exportDecisionDeadline filingDay < today)

/-- Source: DL 16/1993 [corpo] art. 36 n.º 1 (vigor 1900-01-01). The declared value is an irrevocable offer to sell to the State at that price. -/
def stateOfferPrice (declaredValue : Cents) : Cents := declaredValue

/-- Source: DL 16/1993 [corpo] art. 36 n.º 2 (vigor 1900-01-01). If definitive export is refused, the State has three months from notification of the refusal to pay the price. -/
def refusalPaymentDeadline (refusalNotified : Date) : Date := addMonths refusalNotified 3

/-- Reading of «renovável por período de idêntica duração». -/
inductive RenewalReading where
  | once | repeated
  deriving DecidableEq, Repr

/-- Source: DL 16/1993 [corpo] art. 37 (vigor 1900-01-01). A classified good may stay abroad uninterruptedly for at most one year, renewable for an equal period. -/
def abroadAllowed (r : RenewalReading) (renewals monthsAbroad : Nat) : Bool :=
  (r == .repeated || decide (renewals ≤ 1)) && decide (monthsAbroad ≤ 12 * (1 + renewals))

/-- Under reading A no stay beyond 24 months is lawful; under B any length is with enough renewals. -/
theorem abroad_cap_once (k m : Nat) (h : abroadAllowed .once k m = true) : m ≤ 24 := by
  simp [abroadAllowed] at h; omega

theorem abroad_unbounded_repeated (m : Nat) : abroadAllowed .repeated m m = true := by
  simp [abroadAllowed]; omega

/-! ## Arts. 40–41 — contra-ordenações -/

/-- Offences of art. 40 n.º 1 a)–f) and n.º 2. -/
inductive Offence where
  | unlawfulAlienation       -- n.º 1 a)
  | lateHolderChange         -- n.º 1 b)
  | misuseRestrictedInfo     -- n.º 1 c)
  | unjustifiedOpposition    -- n.º 1 d)
  | unauthorisedTempExport   -- n.º 1 e)
  | conservationRules        -- n.º 1 f)
  | negligentDeterioration   -- n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 16/1993 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Coima frame in escudos: 5000$00 to 500000$00 for natural persons, up to 6000000$00 for legal persons (minimum read as common). -/
def coimaFrame (legalPerson : Bool) : Nat × Nat :=
  if legalPerson then (5000, 6000000) else (5000, 500000)

/-- Source: DL 16/1993 [corpo] art. 40 n.º 1 n.º 2 (vigor 1900-01-01). Every listed offence (including n.º 2 negligent deterioration) carries the n.º 1 frame. -/
def offenceFrame (_o : Offence) (legalPerson : Bool) : Nat × Nat := coimaFrame legalPerson

/-- Source: DL 16/1993 [corpo] art. 40 n.º 3 (vigor 1900-01-01). Negligence and attempt are punishable. -/
def punishable (_o : Offence) (intentional negligent attempted : Bool) : Bool :=
  intentional || negligent || attempted

/-- Source: DL 16/1993 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Whether a coima amount lies within the frame. -/
def coimaWithinFrame (legalPerson : Bool) (amount : Nat) : Bool :=
  decide ((coimaFrame legalPerson).1 ≤ amount) && decide (amount ≤ (coimaFrame legalPerson).2)

/-- The legal-person ceiling is 12 times the natural-person ceiling. -/
theorem legal_ceiling_12x : (coimaFrame true).2 = 12 * (coimaFrame false).2 := rfl

/-- Source: DL 16/1993 [corpo] art. 41 (vigor 1900-01-01). Accessory interdiction of profession/activity or suspension of licences, ordered on gravity and fault (judgment input), for at most two years (24 months). -/
def accessorySanctionLawful (justifiedByGravityAndFault : Bool) (months : Nat) : Bool :=
  justifiedByGravityAndFault && decide (months ≤ 24)

/-! ## Art. 43 — goods in danger -/

/-- Source: DL 16/1993 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Transfer to public archives on deposit may be ordered when precautionary measures are insufficient or conservation measures are not complied with in time; the deposit lasts at most five years. -/
def depositOrderLawful (measuresInsufficient measuresNotComplied : Bool) (depositYears : Nat) : Bool :=
  (measuresInsufficient || measuresNotComplied) && decide (depositYears ≤ 5)

/-- Source: DL 16/1993 [corpo] art. 43 n.º 4 (vigor 1900-01-01). For goods merely susceptible of classification, the classification (or pre-classification) process must open within 10 days of the deposit (`none` = not required). -/
def classificationOpeningDeadline (merelySusceptible : Bool) (depositDay : Nat) : Option Nat :=
  if merelySusceptible then some (depositDay + 10) else none

/-! ## Art. 48 — entry into force -/

/-- Publication date, from the DR header in the DB («Série I-A de 1993-01-23»). -/
def publication : Date := ⟨1993, 1, 23⟩

/-- Source: DL 16/1993 [corpo] art. 48 (vigor 1900-01-01). The decree enters into force 30 days after publication. -/
def entryIntoForce (pub : Date) : Date := Date.addDays pub 30

theorem entryIntoForce_date : entryIntoForce publication = ⟨1993, 2, 22⟩ := by decide +kernel

end Law.Acts.DL_16_1993.P007
