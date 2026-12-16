import Law.Common

/-!
# DL 254/2012 — airport charges: consultation, complaints to INAC, unregulated airports, offences (arts. 71–73, 75–77)

Articles formalized:
- art. 71 (consultation of users and complaint to INAC): consultation regime (annual / per multiannual agreement /
  waived by the last consultation), 120-day lead time of the consultation, 60-day publication of the decision,
  duty to give reasons when there is no agreement, 15-day complaint window, liminary rejection, suspensive effect of
  the complaint (n.º 9), 30-day provisional decision, 120(+60)-day final decision, silence = rejection (n.º 13).
- art. 72 (information): 60-day deadline for users' information, confidentiality with the INAC exception, the
  list of eight items the operator must provide (n.º 5).
- art. 73 (new infrastructure): mandatory consultation before finalisation, 20-day response window.
- art. 75 (unregulated airports): notification at least 60 days before entry into force, INAC opinion until 30 days
  before entry into force, fees only after that opinion.
- art. 76 (information to INAC): 30-day maximum; the request suspends the art. 75 n.º 2 period.
- art. 77 (offences): classification of every listed infringement as muito grave / grave / leve.

Modelling choices:
- Time is a day count (`Nat`) on an abstract timeline; "até N dias antes de E" is `d + N ≤ E`.
- Judgments ("circunstâncias excecionais, devidamente justificadas", "devidamente fundamentadas", "casos excecionais
  devidamente justificados") are `Bool` inputs.
- art. 75 n.º 2 is a period counted backwards from entry into force; the art. 76 n.º 2 suspension is read as
  extending INAC's latest date by the number of suspended days (`parecerTimely`).
- art. 71 n.º 13: a final decision after the deadline is disregarded (the complaint is already tacitly rejected).
- art. 71 n.º 9 / n.º 11: a provisional decision authorising entry into force ends the suspension; otherwise the
  contested change waits for the final decision or the tacit rejection.
- Coima amounts come from the DL 10/2004 regime (not in this batch) and are left out: only the severity class is
  encoded.

Notes (not findings):
- `suspension_keeps_parecer_before_entry`: if the airport notifies on time and answers INAC within the 30 days of
  art. 76 n.º 1, the suspension of art. 75 n.º 2 can at most push INAC's opinion to the entry-into-force day itself;
  only an airport in breach of art. 76 can push it later (`late_answer_pushes_parecer_past_entry`).
- `user_info_breach_outranks_missing_consultation`: a user's failure to send forecasts within 60 days (art. 72 n.º 2)
  is muito grave, while the operator's failure to consult at all (art. 71 n.º 1/3) is only grave — a policy choice.
- `late_notification_lighter_than_none`: under art. 77 a late art. 75 notification is leve, a missing one grave.
- `silence_ends_suspension`: INAC silence cannot keep a contested change suspended beyond the final deadline + 1 day.
- `final_decision_can_follow_planned_entry`: a complaint filed later than 120 days before the planned entry can
  lawfully keep the change suspended past that date; n.º 15 (revenue adjustments) covers this and is not computed.
- art. 77 n.º 1 b) only covers the information to INAC under art. 71 n.º 4, not the copy to users.

Findings: none.

Left out: n.º 10, 14, 15, 16 of art. 71 (access to information, binding effect, later tariff adjustments — no
computable content); art. 72 n.º 1 list content beyond the enumeration; art. 77 cross-references to arts. 70 and 74
are kept as opaque constructors.
-/

namespace Law.Acts.DL_254_2012.P014

/-! ## Art. 71 — consultation and complaint -/

/-- How the consultation on charges is organised. -/
inductive ConsultationRegime
  | annual
  | perMultiannualAgreement
  | waivedByLastConsultation
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 71 n.º 1 (vigor 2025-04-30). Annual consultation unless the last consultation
decided otherwise; n.º 2: a multiannual agreement governs the consultations when it exists. -/
def consultationRegime (multiannualAgreement lastConsultationDecidedOtherwise : Bool) : ConsultationRegime :=
  if multiannualAgreement then .perMultiannualAgreement
  else if lastConsultationDecidedOtherwise then .waivedByLastConsultation
  else .annual

/-- Source: DL 254/2012 [corpo] art. 71 n.º 3 (vigor 2025-04-30). Minimum lead time (days) of the consultation
before the proposed changes enter into force. -/
def consultationLeadDays : Nat := 120

/-- Source: DL 254/2012 [corpo] art. 71 n.º 3 (vigor 2025-04-30). The consultation is timely if presented at least
120 days before entry into force, or if exceptional circumstances were duly justified to the users. -/
def consultationTimely (presentedDay entryDay : Nat) (exceptionalJustified : Bool) : Bool :=
  exceptionalJustified || decide (presentedDay + consultationLeadDays ≤ entryDay)

/-- Source: DL 254/2012 [corpo] art. 71 n.º 5 (vigor 2025-04-30). The operator's decision must be published on its
website at least 60 days before entry into force. -/
def decisionPublicationTimely (publishedDay entryDay : Nat) : Bool :=
  decide (publishedDay + 60 ≤ entryDay)

/-- Source: DL 254/2012 [corpo] art. 71 n.º 6 (vigor 2025-04-30). Without agreement on the proposed changes the
operator must give reasons for its decision. -/
def mustGiveReasons (agreementReached : Bool) : Bool := !agreementReached

/-- Source: DL 254/2012 [corpo] art. 71 n.º 7 (vigor 2025-04-30). Users who disagree with a concrete change may
complain to INAC within 15 days of receiving the n.º 4 information. -/
def complaintTimely (receivedDay filedDay : Nat) : Bool :=
  decide (receivedDay ≤ filedDay ∧ filedDay ≤ receivedDay + 15)

/-- Source: DL 254/2012 [corpo] art. 71 n.º 8 (vigor 2025-04-30). INAC rejects liminarily complaints it considers
not duly reasoned or documented; admissible = disagreeing, timely (n.º 7) and duly reasoned. -/
def complaintAdmissible (disagrees : Bool) (receivedDay filedDay : Nat) (dulyReasoned : Bool) : Bool :=
  disagrees && complaintTimely receivedDay filedDay && dulyReasoned

/-- Source: DL 254/2012 [corpo] art. 71 n.º 11 (vigor 2025-04-30). Provisional decision on entry into force due
within 30 days of submission, unless the final decision can be taken in the same period (then `none`). -/
def provisionalDeadline (submittedDay : Nat) (finalWithin30 : Bool) : Option Nat :=
  if finalWithin30 then none else some (submittedDay + 30)

/-- Source: DL 254/2012 [corpo] art. 71 n.º 12 (vigor 2025-04-30). Final decision within 120 days of submission,
extendable by 60 days in duly justified exceptional cases. -/
def finalDeadline (submittedDay : Nat) (exceptional : Bool) : Nat :=
  submittedDay + 120 + (if exceptional then 60 else 0)

/-- An admissible complaint under examination by INAC. -/
structure Complaint where
  submittedDay : Nat
  exceptional : Bool
  /-- day of a provisional decision (n.º 11) authorising entry into force, if any -/
  provisionalAllowDay : Option Nat
  /-- day of the final decision, if any -/
  finalDay : Option Nat
  /-- whether the final decision upholds the complaint (blocks the change) -/
  finalUpholds : Bool

inductive ComplaintStatus
  | pending
  | decided
  | tacitlyRejected
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 71 n.º 13 (vigor 2025-04-30). Status on day `t`: decided if a final decision
was taken within the n.º 12 deadline by `t`; after the deadline without decision, the complaint is rejected. -/
def complaintStatus (c : Complaint) (t : Nat) : ComplaintStatus :=
  let dl := finalDeadline c.submittedDay c.exceptional
  match c.finalDay with
  | some d => if d ≤ dl && d ≤ t then .decided
              else if dl < t then .tacitlyRejected else .pending
  | none => if dl < t then .tacitlyRejected else .pending

/-- Source: DL 254/2012 [corpo] art. 71 n.º 9 (vigor 2025-04-30). The contested change does not take effect until
INAC has examined it: in force on day `t` iff past the planned entry and either uncontested, authorised by a
provisional decision (n.º 11), not upheld by the final decision, or tacitly rejected (n.º 13). -/
def changeInForce (plannedEntry t : Nat) : Option Complaint → Bool
  | none => decide (plannedEntry ≤ t)
  | some c =>
    decide (plannedEntry ≤ t) &&
    match complaintStatus c t with
    | .decided => !c.finalUpholds
    | .tacitlyRejected => true
    | .pending => match c.provisionalAllowDay with
                  | some p => decide (p ≤ t)
                  | none => false

/-- INAC silence cannot keep the change suspended: without a final decision, the change is in force on every day
after both the planned entry and the final deadline. -/
theorem silence_ends_suspension (c : Complaint) (plannedEntry t : Nat) (h0 : c.finalDay = none)
    (h1 : plannedEntry ≤ t) (h2 : finalDeadline c.submittedDay c.exceptional < t) :
    changeInForce plannedEntry t (some c) = true := by
  simp [changeInForce, complaintStatus, h0, h1, h2]

/-- A complaint filed less than 120 days before the planned entry lets INAC lawfully decide after that date
(even without the 60-day extension), so the change may stay suspended past its planned entry (n.º 9). -/
theorem final_decision_can_follow_planned_entry (s plannedEntry : Nat) (h : plannedEntry < s + 120) :
    plannedEntry < finalDeadline s false := by
  simp [finalDeadline]; omega

/-- The extension can only lengthen the final deadline, by exactly 60 days. -/
theorem extension_adds_sixty (s : Nat) : finalDeadline s true = finalDeadline s false + 60 := by
  simp [finalDeadline]

/-! ## Art. 72 — information -/

/-- Source: DL 254/2012 [corpo] art. 72 n.º 2 (vigor 1900-01-01). Users must provide the n.º 1 information
(traffic, fleet, projects, needs) within 60 days of the operator's request. -/
def userInfoTimely (requestDay deliveryDay : Nat) : Bool :=
  decide (deliveryDay ≤ requestDay + 60)

inductive Recipient
  | inac
  | thirdParty
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 72 n.º 3 (vigor 1900-01-01). Users' information may not be disclosed to third
parties without the holders' consent; n.º 4: disclosure to INAC is always allowed. -/
def disclosureAllowed (r : Recipient) (holderConsent : Bool) : Bool :=
  r == .inac || holderConsent

/-- The items of art. 72 n.º 5 a)–h). -/
inductive ChargeInfoItem
  | servicesAndInfrastructure | methodology | costStructure | revenueAndCost
  | publicFunding | forecasts | actualUse | investmentOutcomes
  deriving DecidableEq, Repr

def ChargeInfoItem.all : List ChargeInfoItem :=
  [.servicesAndInfrastructure, .methodology, .costStructure, .revenueAndCost,
   .publicFunding, .forecasts, .actualUse, .investmentOutcomes]

/-- Source: DL 254/2012 [corpo] art. 72 n.º 5 (vigor 1900-01-01). The operator's information to each user (per
airport, aerodrome or network) is complete only if every item a)–h) is provided. -/
def chargeInfoComplete (provided : List ChargeInfoItem) : Bool :=
  ChargeInfoItem.all.all (fun i => provided.contains i)

/-! ## Art. 73 — new infrastructure -/

/-- Source: DL 254/2012 [corpo] art. 73 n.º 3 (vigor 1900-01-01). Users have 20 days from the communication of
new-infrastructure projects to comment; n.º 1: consultation before the projects are finalised is mandatory. -/
def newInfraCommentTimely (communicatedDay commentDay : Nat) : Bool :=
  decide (communicatedDay ≤ commentDay ∧ commentDay ≤ communicatedDay + 20)

/-- Source: DL 254/2012 [corpo] art. 73 n.º 1 (vigor 1900-01-01). Compliance: users consulted before finalisation,
at a stage allowing suggestions (n.º 2, judgment input). -/
def newInfraConsultationOk (consultedBeforeFinalisation stageAllowsSuggestions : Bool) : Bool :=
  consultedBeforeFinalisation && stageAllowsSuggestions

/-! ## Arts. 75–76 — unregulated airports -/

/-- Source: DL 254/2012 [corpo] art. 75 n.º 1 (vigor 1900-01-01). Unregulated airports open to commercial traffic
notify INAC of their charges, exemptions and reductions at least 60 days before entry into force. -/
def notificationTimely (notifiedDay entryDay : Nat) : Bool :=
  decide (notifiedDay + 60 ≤ entryDay)

/-- Source: DL 254/2012 [corpo] art. 76 n.º 2 (vigor 1900-01-01). Days by which an INAC information request
suspends the art. 75 n.º 2 period: from the request to the delivery of the information. -/
def suspensionDays (requestDay deliveryDay : Nat) : Nat := deliveryDay - requestDay

/-- Source: DL 254/2012 [corpo] art. 75 n.º 2 (vigor 1900-01-01). INAC's prior opinion is due until 30 days before
entry into force, extended by the art. 76 n.º 2 suspension. -/
def parecerTimely (parecerDay entryDay suspension : Nat) : Bool :=
  decide (parecerDay + 30 ≤ entryDay + suspension)

/-- Source: DL 254/2012 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Charges may be established only after INAC's
prior opinion. -/
def chargesLawfullyEstablished (parecerDay : Option Nat) (fixationDay : Nat) : Bool :=
  match parecerDay with
  | some p => decide (p ≤ fixationDay)
  | none => false

/-- Source: DL 254/2012 [corpo] art. 76 n.º 1 (vigor 1900-01-01). Unregulated airports send INAC the requested
information within at most 30 days. -/
def infoToInacTimely (requestDay deliveryDay : Nat) : Bool :=
  decide (deliveryDay ≤ requestDay + 30)

/-- If the airport answers INAC within the 30 days of art. 76 n.º 1, the suspended art. 75 n.º 2 period never lets
INAC's opinion come after the entry-into-force day. -/
theorem suspension_keeps_parecer_before_entry (p e q d : Nat) (hq : q ≤ d)
    (hd : infoToInacTimely q d = true) (hp : parecerTimely p e (suspensionDays q d) = true) : p ≤ e := by
  simp [infoToInacTimely, parecerTimely, suspensionDays] at *; omega

/-- An airport that breaches art. 76 n.º 1 (answers after 31 days) can push the opinion deadline past entry. -/
theorem late_answer_pushes_parecer_past_entry :
    parecerTimely 101 100 (suspensionDays 0 31) = true ∧ infoToInacTimely 0 31 = false := by decide

/-! ## Art. 77 — offences -/

inductive Severity
  | leve
  | grave
  | muitoGrave
  deriving DecidableEq, Repr

def Severity.rank : Severity → Nat
  | .leve => 1 | .grave => 2 | .muitoGrave => 3

/-- The infringements listed in art. 77. -/
inductive Infraction
  -- n.º 1
  | noChargeInfoToUsers          -- a) art. 72 n.º 5
  | noConsultationResultToInac   -- b) art. 71 n.º 4
  | userInfoNotProvided          -- c) art. 72 n.º 2
  | userInfoDisclosed            -- d) art. 72 n.º 3
  | obstructionOfInac            -- e)
  | breachArt70n3n4              -- f) art. 70 n.º 3 and 4
  | noInfoToInacUnregulated      -- g) art. 76
  -- n.º 2
  | refusalAgreementNegotiation  -- a) art. 74 n.º 1
  | noConsultation               -- b) art. 71 n.º 1 and 3
  | publicationUnder60Days       -- c) art. 71 n.º 5
  | noNewInfraConsultation       -- d) art. 73 n.º 1 / users refusing negotiations (n.º 4)
  | noNotificationUnregulated    -- e) art. 75 n.º 1, no notification
  -- n.º 3
  | lateNotificationUnregulated  -- a) art. 75 n.º 1, 60-day period missed
  | chargesWithoutParecer        -- b) art. 75 n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 254/2012 [corpo] art. 77 (vigor 1900-01-01). Severity under the civil aviation offences regime:
n.º 1 muito graves, n.º 2 graves, n.º 3 leves. -/
def Infraction.severity : Infraction → Severity
  | .noChargeInfoToUsers | .noConsultationResultToInac | .userInfoNotProvided | .userInfoDisclosed
  | .obstructionOfInac | .breachArt70n3n4 | .noInfoToInacUnregulated => .muitoGrave
  | .refusalAgreementNegotiation | .noConsultation | .publicationUnder60Days
  | .noNewInfraConsultation | .noNotificationUnregulated => .grave
  | .lateNotificationUnregulated | .chargesWithoutParecer => .leve

/-- Source: DL 254/2012 [corpo] art. 77 n.º 2 e) and n.º 3 a) (vigor 1900-01-01). Offence (if any) arising from the
art. 75 n.º 1 notification: none → grave; under 60 days → leve; timely → none. -/
def art75NotificationInfraction (notifiedDay : Option Nat) (entryDay : Nat) : Option Infraction :=
  match notifiedDay with
  | none => some .noNotificationUnregulated
  | some n => if notificationTimely n entryDay then none else some .lateNotificationUnregulated

/-- Source: DL 254/2012 [corpo] art. 77 n.º 2 b) and c) (vigor 1900-01-01). Offences of the operator in the art. 71
procedure: consultation missing or untimely (n.º 1/3) and publication under 60 days (n.º 5). -/
def art71Infractions (consulted : Bool) (presentedDay publishedDay entryDay : Nat) (exceptionalJustified : Bool) :
    List Infraction :=
  (if consulted && consultationTimely presentedDay entryDay exceptionalJustified then [] else [.noConsultation]) ++
  (if decisionPublicationTimely publishedDay entryDay then [] else [.publicationUnder60Days])

/-- A late art. 75 notification is strictly lighter than a missing one. -/
theorem late_notification_lighter_than_none (n e : Nat) (h : notificationTimely n e = false) :
    ∃ i j, art75NotificationInfraction (some n) e = some i ∧ art75NotificationInfraction none e = some j ∧
      i.severity.rank < j.severity.rank := by
  refine ⟨.lateNotificationUnregulated, .noNotificationUnregulated, ?_, rfl, by decide⟩
  simp [art75NotificationInfraction, h]

/-- A user's failure to send forecasts in time is punished more severely than the operator's failure to consult. -/
theorem user_info_breach_outranks_missing_consultation :
    Infraction.noConsultation.severity.rank < Infraction.userInfoNotProvided.severity.rank := by decide

/-- Missing the 120-day consultation lead time (without justified exceptional circumstances) is a grave offence even
if the consultation took place. -/
theorem untimely_consultation_is_offence (p u e : Nat) (h : e < p + 120) :
    Infraction.noConsultation ∈ art71Infractions true p u e false := by
  simp [art71Infractions, consultationTimely, consultationLeadDays]; omega

end Law.Acts.DL_254_2012.P014
