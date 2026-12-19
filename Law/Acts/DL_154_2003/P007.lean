import Law.Common

/-!
# DL 154/2003 (Tratado de Porto Seguro: estatuto de igualdade) — batch 007: arts. 5, 9, 10, 26, 27, 28, 32, 34, 38, 39

Formalized (all ten articles; nothing is triaged):
* art. 5: requirements for the equality status (Brazilian citizen, civil capacity under Brazilian law, habitual
  residence in Portugal proven by a residence permit) and the extra requirements for political rights (three years of
  habitual residence, not deprived of the same rights in Brazil).
* art. 9: instruction of the application: forwarding to AIMA's central services, the 30-day period to complete it on
  pain of archiving, notification of an unfavourable proposal.
* art. 10: 30-day decision deadline from AIMA's presentation of the instructed and reported process to the Government.
* art. 26: ex officio registration when the authorities have the elements; mandatory request within 30 days of the
  extinction of the status by loss of Brazilian nationality.
* art. 27: ex officio annotation of death; who may request it; the 8-day duty of the civil registrar to send the
  bulletin to the Conservatória dos Registos Centrais when a Brazilian citizen dies in Portugal.
* art. 28: 8-day duty of the Government member to send the elements to the Conservatória dos Registos Centrais.
* art. 32: 8-day duty of the Ministério dos Negócios Estrangeiros to send the elements to the registry office.
* art. 34: registration within 8 days (assento) or 2 days (averbamento), from receipt of the elements or from
  presentation of the duly instructed request.
* art. 38: 8-day duty to communicate the listed facts to Brazil, with mention of plurinationality.
* art. 39: 8-day duty of the civil registry service to send the bulletin to the Ministério dos Negócios Estrangeiros.

Modelling choices and readings:
* Periods are counted as days elapsed since the trigger (`Date.toDays` difference): "no prazo de k dias" is met when
  the act happens at most k days after the trigger. Whether the days are calendar or working days depends on general
  counting rules outside this act and is not encoded.
* art. 5 n.º 2: "há, pelo menos, três anos" is measured at the date of assessment, from the start of habitual residence,
  as calendar years (29 February clamped). n.º 1's "residência habitual ... comprovada através de autorização de
  residência" is encoded as two Bool facts that must both hold.
* art. 9 n.º 2: the 30 days run from the notification; supplying the missing elements after day 30 (or never) leads to
  archiving. The adequacy of what is supplied is an input Bool.
* art. 10: the start is the presentation date; the precondition "devidamente instruído e relatado" is an input Bool, and
  without it the deadline does not run (`none`).
* art. 27 n.º 2 and art. 39 do not say when their 8 days start; the start is an input (naturally the drawing up of the
  death registration / of the registration whose bulletin is sent).
* art. 34 n.º 2: if both triggers exist, the article gives no rule to choose; the caller supplies the applicable one.

Theorems: political rights imply the equality status (`art5_political_implies_equality`), eligibility for political
rights is monotone in time and blocked by deprivation in Brazil; the end-to-end chain for a Brazilian who dies in
Portugal (art. 27 n.º 2 → art. 34 averbamento → art. 39 → art. 38) reaches the Brazilian Government at most 26 days
after the death is registered (`death_chain_bound`).

Notes (not findings): arts. 9 and 10 set no period for the instruction itself, so the act alone does not bound the time
from application to decision; art. 10 bounds only the last step. Art. 28 and art. 32 both have the heading "Dever de
comunicação"; they concern different flows (art. 26 facts vs facts of Portuguese citizens in Brazil, art. 31 n.º 1).

Findings: none.

Left out: the content of the elements to be sent, and the procedural "termos da lei processual administrativa" of
art. 9 n.º 3 (only the duty to notify is encoded).
-/

namespace Law.Acts.DL_154_2003.P007

open Law

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- An act at `act` is within a `k`-day period started at `trigger`. -/
def withinDays (k : Nat) (trigger act : Date) : Bool :=
  decide (trigger.toDays ≤ act.toDays) && decide (act.toDays ≤ trigger.toDays + k)

/-! ## Art. 5 — requirements -/

structure Applicant where
  brazilianCitizen : Bool
  /-- civilly capable under Brazilian law -/
  civillyCapable : Bool
  habitualResidencePT : Bool
  residencePermit : Bool
  residenceSince : Date
  /-- deprived of the corresponding political rights in Brazil -/
  deprivedPoliticalRightsBR : Bool

/-- Source: DL 154/2003 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Equality status: Brazilian, civilly capable, habitual residence proven by residence permit. -/
def equalityEligible (a : Applicant) : Bool :=
  a.brazilianCitizen && a.civillyCapable && a.habitualResidencePT && a.residencePermit

/-- Source: DL 154/2003 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Three years of habitual residence in Portugal at date `d`. -/
def threeYearsResidence (a : Applicant) (d : Date) : Bool :=
  decide (addYears a.residenceSince 3 ≤ d)

/-- Source: DL 154/2003 [corpo] art. 5 n.º 2 e n.º 3 (vigor 1900-01-01). Political rights: n.º 1 + three years' residence, and not deprived of the same rights in Brazil. -/
def politicalRightsEligible (a : Applicant) (d : Date) : Bool :=
  equalityEligible a && threeYearsResidence a d && !a.deprivedPoliticalRightsBR

theorem art5_political_implies_equality (a : Applicant) (d : Date) :
    politicalRightsEligible a d = true → equalityEligible a = true := by
  simp only [politicalRightsEligible, Bool.and_eq_true]; intro h; exact h.1.1

theorem art5_deprived_never (a : Applicant) (d : Date) (h : a.deprivedPoliticalRightsBR = true) :
    politicalRightsEligible a d = false := by
  simp [politicalRightsEligible, h]

theorem art5_political_monotone (a : Applicant) (d d' : Date) (hd : d ≤ d')
    (h : politicalRightsEligible a d = true) : politicalRightsEligible a d' = true := by
  simp only [politicalRightsEligible, threeYearsResidence, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨⟨h.1.1, ?_⟩, h.2⟩
  rw [le_iff] at *; omega

/-- Example: residence from 2021-03-01 gives political rights on 2024-03-01 but not on 2024-02-29. -/
example : threeYearsResidence ⟨true, true, true, true, ⟨2021, 3, 1⟩, false⟩ ⟨2024, 2, 29⟩
    = false := by decide

/-! ## Art. 9 — instruction -/

/-- Source: DL 154/2003 [corpo] art. 9 n.º 1 (vigor 2023-10-29). The application is forwarded to AIMA's central services unless filed there. -/
def mustForwardToCentral (filedAtCentralServices : Bool) : Bool := !filedAtCentralServices

inductive InstructionState | proceeds | archived
  deriving DecidableEq, Repr

/-- Source: DL 154/2003 [corpo] art. 9 n.º 2 (vigor 2023-10-29). Incomplete application: the applicant has 30 days from notification to complete it, on pain of archiving. -/
def art9State (complete : Bool) (notified : Date) (supplied : Option Date) (adequate : Bool) :
    InstructionState :=
  if complete then .proceeds else
  match supplied with
  | some s => if withinDays 30 notified s && adequate then .proceeds else .archived
  | none => .archived

/-- Source: DL 154/2003 [corpo] art. 9 n.º 3 (vigor 2023-10-29). The reasoned proposal must be notified to the applicant when not favourable. -/
def mustNotifyProposal (favourable : Bool) : Bool := !favourable

theorem art9_late_archived (n s : Date) (adequate : Bool) (h : n.toDays + 30 < s.toDays) :
    art9State false n (some s) adequate = .archived := by
  have : withinDays 30 n s = false := by
    simp only [withinDays, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  simp [art9State, this]

/-! ## Art. 10 — decision deadline -/

/-- Source: DL 154/2003 [corpo] art. 10 (vigor 2023-10-29). Decision within 30 days of AIMA's presentation of the duly instructed and reported process; `none` when the process is not yet instructed and reported. -/
def decisionTimely (instructedAndReported : Bool) (presented decision : Date) : Option Bool :=
  if instructedAndReported then some (withinDays 30 presented decision) else none

/-! ## Arts. 26–28 — registration -/

inductive RegFact
  | attribution | politicalRights | extinctionLossBrazilianNationality | extinctionOther
  deriving DecidableEq, Repr

/-- Source: DL 154/2003 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Registration is made ex officio when the authorities have the necessary elements. -/
def registeredExOfficio (authoritiesHaveElements : Bool) : Bool := authoritiesHaveElements

/-- Source: DL 154/2003 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The holder must request registration of extinction by loss of Brazilian nationality within 30 days of the facts. -/
def requestMandatory (f : RegFact) : Bool := f == .extinctionLossBrazilianNationality

/-- Source: DL 154/2003 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Compliance with the mandatory request: `true` when not mandatory, else request made within 30 days of the facts. -/
def art26Compliant (f : RegFact) (occurred : Date) (request : Option Date) : Bool :=
  if requestMandatory f then
    match request with
    | some r => withinDays 30 occurred r
    | none => false
  else true

inductive Relation
  | spouse | deFactoPartner | descendant | ascendant | sibling | nephewNiece | heir | other
  deriving DecidableEq, Repr

/-- Source: DL 154/2003 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Who may request the annotation of a beneficiary's death (besides the ex officio annotation). -/
def mayRequestDeathAnnotation : Relation → Bool
  | .other => false
  | _ => true

/-- Source: DL 154/2003 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Death of a Brazilian citizen in Portugal: the registrar sends the bulletin to the Conservatória dos Registos Centrais within 8 days (start given). -/
def art27BulletinTimely (diedInPortugal : Bool) (start sent : Date) : Bool :=
  !diedInPortugal || withinDays 8 start sent

/-- Source: DL 154/2003 [corpo] art. 28 (vigor 2023-10-29). The Government member sends the elements for art. 26 n.º 1 registration to the Conservatória dos Registos Centrais within 8 days of the facts. -/
def art28Timely (verified sent : Date) : Bool := withinDays 8 verified sent

/-! ## Arts. 32, 34 — registration of Portuguese citizens -/

/-- Source: DL 154/2003 [corpo] art. 32 (vigor 1900-01-01). The Ministério dos Negócios Estrangeiros sends the elements to the registry office within 8 days of receipt. -/
def art32Timely (received sent : Date) : Bool := withinDays 8 received sent

inductive RegKind | assento | averbamento
  deriving DecidableEq, Repr

/-- Source: DL 154/2003 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Registration period: 8 days for an assento, 2 for an averbamento. -/
def registrationPeriod : RegKind → Nat
  | .assento => 8
  | .averbamento => 2

/-- Source: DL 154/2003 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The period runs from receipt of the elements (ex officio) or presentation of the duly instructed request. -/
def art34Timely (k : RegKind) (startReceiptOrRequest registered : Date) : Bool :=
  withinDays (registrationPeriod k) startReceiptOrRequest registered

/-! ## Arts. 38, 39 — communication to Brazil -/

inductive CommFact
  | attributionBR | extinctionBR | lossPortugueseNationalityPT | deathBeneficiaryInBrazil | otherFact
  deriving DecidableEq, Repr

/-- Source: DL 154/2003 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Facts the Portuguese Government must communicate to the Brazilian Government. -/
def mustCommunicate : CommFact → Bool
  | .otherFact => false
  | _ => true

/-- Source: DL 154/2003 [corpo] art. 38 n.º 1 e n.º 2 (vigor 1900-01-01). Communication within 8 days of receipt of the bulletin, mentioning plurinationality when it exists. -/
def art38Compliant (received sent : Date) (plurinational mentioned : Bool) : Bool :=
  withinDays 8 received sent && (!plurinational || mentioned)

/-- Source: DL 154/2003 [corpo] art. 39 (vigor 1900-01-01). The registry service sends the bulletin to the Ministério dos Negócios Estrangeiros within 8 days (start given). -/
def art39Timely (start sent : Date) : Bool := withinDays 8 start sent

/-- End-to-end: a Brazilian dying in Portugal; death registered at `r`, bulletin to the central registry (art. 27
n.º 2), annotation (art. 34, averbamento), bulletin to MNE (art. 39), communication to Brazil (art. 38). If every step
is on time, Brazil is told at most 26 days after `r`. -/
theorem death_chain_bound (r b a m c : Date)
    (h27 : art27BulletinTimely true r b = true) (h34 : art34Timely .averbamento b a = true)
    (h39 : art39Timely a m = true) (h38 : art38Compliant m c false false = true) :
    c.toDays ≤ r.toDays + 26 := by
  simp only [art27BulletinTimely, art34Timely, art39Timely, art38Compliant, registrationPeriod, withinDays,
    Bool.not_true, Bool.false_or, Bool.not_false, Bool.and_eq_true,
    decide_eq_true_eq] at *
  omega

end Law.Acts.DL_154_2003.P007
