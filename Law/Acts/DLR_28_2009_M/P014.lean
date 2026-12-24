import Law.Common

/-!
# DLR 28/2009/M — Madeira industrial-activity regime, batch 014

## Articles formalized (all, [decreto])
59 (third-party complaints: 40-day opinion, 40-day decision, 20 days after consultations),
66 (date on which notifications and communications are deemed made; 17 h / non-working-day presumption),
67 (default 5-day period to communicate decisions of the coordinating entity),
70 (entry into force 30 days after publication, published 2009-09-25).

## Modelling choices and readings
* Periods of arts. 59 and 67: art. 68 says «Os prazos previstos no presente diploma contam-se nos
  termos do disposto do artigo 72.º do Código do Procedimento Administrativo». Under that article
  (CPA of 1991, DL 442/1991) the day of the event is not counted, the period «suspende-se nos
  sábados, domingos e feriados», and an end on a day when the service «não esteja aberto ao público,
  ou não funcione durante o período normal» passes to the next working day. DL 4/2015 revoked that
  Code; art. 87 of the CPA of 2015 keeps these rules.
* The day indices of art. 59 therefore number the working days, and a period of n days from t ends
  on t + n. An event on a closed day takes the index of the working day before it; an act on a
  closed day, that of the working day after it. The pronouncement of n.º 4 starts the 20 days, so
  `pronouncedOn` takes the earlier index. It also serves for the comparison with the end of the
  consultation in `consultationClose`: if the pronouncement is after that end, the end is the
  minimum with either index. A working day on which the service is closed has an index; if it is
  the last one, the end passes to the next index, and the module does not represent that.
* Art. 59 n.º 4: "ou, no caso de haver lugar a consultas, nos 20 dias subsequentes à pronúncia ou ao termo do
  respectivo prazo" — read as: the 20 days start at the earlier of the actual pronouncement and the end of the
  40-day consultation period (n.º 3 refers back to the n.º 2 period). Whether to consult is a judgment
  ("sempre que tal se justifique"), an input.
* Art. 59 n.º 2: the 40 days for the protecting entity to forward the complaint have no stated trigger; read as
  counted from the complaint's presentation to that entity.
* Art. 66: the day indices are calendar days, not those of art. 59, because a notice may be sent on
  a non-working day. The means of transmission is an enum; n.º 2 only displaces the electronic / fax
  dates (not registered letters). Working-day calendar and "next working day" are inputs (local
  holidays are outside the text).
* Art. 70: "no prazo de 30 dias a contar da data da sua publicação" read as publication date + 30
  calendar days (`Date.addDays`); publication date taken from the DB header (DR n.º 187/2009,
  2009-09-25). Art. 68 is not applied here: the rule of the CPA is for periods of the procedure,
  with acts before a service, and art. 68 itself is only in force once these 30 days end. To the
  letter they are also a period «previsto no presente diploma»; in working days the end would be
  later.

## Theorems
* `decision_deadline_with_consultation_le` / `consultation_can_exceed_40`: with consultations the decision deadline
  is at most consultation start + 60 working days, and can lie past the 40-day no-consultation
  deadline (no overall cap).
* `presumption_only_late_or_nonworking`: the n.º 2 presumption leaves timely electronic notices untouched.

## Findings
None. Note: art. 59 n.º 4 sets no time limit for the coordinating entity to launch consultations, so the overall
decision time is unbounded in the text; this follows from the judgment-based consultation step and is recorded as a
note, not a finding.

## Left out
Art. 59 n.º 1 (who receives a complaint, and on what), n.º 3 as to the notice to the industrial and
the «providências adequadas», and n.º 6 (inspection of the conditions imposed): no condition or
period to decide.
-/

namespace Law.Acts.DLR_28_2009_M.P014

/-! ## Art. 59 — complaints by third parties -/

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 2 (vigor 1900-01-01). Max days for the protecting entity to forward
the complaint (with opinion or decision) to the coordinating entity; also the consultation period of n.º 3. -/
def forwardDays : Nat := 40

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 2 (vigor 1900-01-01). Deadline (day index) for the protecting entity,
counted from the complaint's presentation to it. -/
def forwardDeadline (presentedToProtecting : Nat) : Nat := presentedToProtecting + forwardDays

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 3 (vigor 1900-01-01). Last day for a consulted entity to pronounce:
the n.º 2 period, counted from the consultation request. -/
def consultationEnd (consultedOn : Nat) : Nat := consultedOn + forwardDays

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 4 (vigor 1900-01-01). Days to decide without consultations, from the
complaint's presentation to the coordinating entity. -/
def decisionDays : Nat := 40

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 4 (vigor 1900-01-01). Days to decide after the pronouncement or the
end of the consultation period. -/
def postConsultationDays : Nat := 20

/-- Consultation data: when the consultation was launched and when (if ever) the consulted entity pronounced. -/
structure Consultation where
  consultedOn : Nat
  pronouncedOn : Option Nat

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 3–4 (vigor 1900-01-01). Start of the 20-day decision period: the
pronouncement if made within the period, otherwise the end of the consultation period. -/
def consultationClose (c : Consultation) : Nat :=
  match c.pronouncedOn with
  | some p => min p (consultationEnd c.consultedOn)
  | none => consultationEnd c.consultedOn

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 4 (vigor 1900-01-01). Decision deadline (day index): filing + 40
without consultations; with consultations, 20 days after pronouncement / end of the consultation period. -/
def decisionDeadline (presentedToCoordinator : Nat) (consult : Option Consultation) : Nat :=
  match consult with
  | none => presentedToCoordinator + decisionDays
  | some c => consultationClose c + postConsultationDays

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 5 (vigor 1900-01-01). Who must be informed of the decision; the
park management company only if the establishment lies in a business park. -/
inductive Recipient
  | complainant | industrial | consultedEntity | parkManager
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 59 n.º 5 (vigor 1900-01-01). Whether a party must be notified of the
decision on the complaint. -/
def mustBeInformed (inBusinessPark : Bool) (wasConsulted : Bool) : Recipient → Bool
  | .complainant => true
  | .industrial => true
  | .consultedEntity => wasConsulted
  | .parkManager => inBusinessPark

/-- With consultations, the decision is due at most 60 days after the consultation was launched. -/
theorem decision_deadline_with_consultation_le (f : Nat) (c : Consultation) :
    decisionDeadline f (some c) ≤ c.consultedOn + 60 := by
  obtain ⟨o, pr⟩ := c
  unfold decisionDeadline consultationClose consultationEnd forwardDays postConsultationDays
  cases pr <;> simp <;> omega

/-- Consultations can push the decision beyond the 40-day no-consultation deadline: nothing in n.º 4 caps the
total. E.g. consultation launched on day 30 after filing, no pronouncement: deadline is day 90. -/
theorem consultation_can_exceed_40 :
    decisionDeadline 0 (some ⟨30, none⟩) = 90 ∧ decisionDeadline 0 none = 40 := by decide

/-! ## Art. 66 — date of notifications and communications -/

/-- Source: DLR 28/2009/M [decreto] art. 66 n.º 1 (vigor 1900-01-01). Means of transmission. -/
inductive Means
  | electronic        -- e-mail or other written electronic transmission
  | fax
  | registeredLetter
  | registeredLetterAR -- with acknowledgment of receipt
  deriving DecidableEq, Repr

/-- Relevant dates (day indices) of a transmission. -/
structure Transmission where
  means : Means
  sentOn : Nat            -- expedição (electronic)
  faxReportOn : Nat       -- date of the successful transmission report (fax)
  postalDate : Nat        -- date indicated by the postal services
  arSignedOn : Nat        -- date the acknowledgment of receipt was signed
  /-- local hour (0–23) at the place of receipt when sent -/
  hourAtReceipt : Nat

/-- Source: DLR 28/2009/M [decreto] art. 66 n.º 1 (vigor 1900-01-01). Date on which the notice is deemed made. -/
def deemedDateN1 (t : Transmission) : Nat :=
  match t.means with
  | .electronic => t.sentOn
  | .fax => t.faxReportOn
  | .registeredLetter => t.postalDate
  | .registeredLetterAR => t.arSignedOn

/-- Source: DLR 28/2009/M [decreto] art. 66 n.º 2 (vigor 1900-01-01). Electronic or fax notices made after 17 h local
time at the place of receipt, or on a non-working day there, are presumed made at 10 h of the next working day.
`isWorkingDay` and `nextWorkingDay` describe the local calendar at the place of receipt. Returns (day, hour) or the
n.º 1 date with the actual hour. -/
def deemedMoment (isWorkingDay : Nat → Bool) (nextWorkingDay : Nat → Nat) (t : Transmission) : Nat × Nat :=
  let d := deemedDateN1 t
  let electronicLike := t.means == .electronic || t.means == .fax
  if electronicLike && (t.hourAtReceipt ≥ 17 || !isWorkingDay d) then (nextWorkingDay d, 10)
  else (d, t.hourAtReceipt)

/-- The presumption leaves registered letters and timely electronic notices on a working day untouched. -/
theorem presumption_only_late_or_nonworking (wd : Nat → Bool) (nx : Nat → Nat) (t : Transmission)
    (h : t.means = .registeredLetter ∨ t.means = .registeredLetterAR ∨
      (t.hourAtReceipt < 17 ∧ wd (deemedDateN1 t) = true)) :
    (deemedMoment wd nx t).1 = deemedDateN1 t := by
  unfold deemedMoment
  rcases h with h | h | ⟨h1, h2⟩
  · simp [h]
  · simp [h]
  · have : ¬ (t.hourAtReceipt ≥ 17) := by omega
    simp [this, h2]

/-! ## Art. 67 — general period -/

/-- Source: DLR 28/2009/M [decreto] art. 67 (vigor 1900-01-01). Period (days) for the coordinating entity to
communicate a decision to the applicant: a special provision prevails, otherwise five days. -/
def communicationDays (special : Option Nat) : Nat := special.getD 5

/-! ## Art. 70 — entry into force -/

/-- Source: DLR 28/2009/M [decreto] art. 70 (vigor 1900-01-01). Publication date (DR n.º 187/2009, Série I). -/
def publication : Date := ⟨2009, 9, 25⟩

/-- Source: DLR 28/2009/M [decreto] art. 70 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Entry into force falls on 2009-10-25. -/
theorem entryIntoForce_eq : entryIntoForce = ⟨2009, 10, 25⟩ := by decide +kernel

end Law.Acts.DLR_28_2009_M.P014
