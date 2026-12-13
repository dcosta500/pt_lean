import Law.Common

/-!
# Lei 81/2021, Anexo II (Código Mundial Antidopagem), Parte 1: artigos 13, 14 e 17

## Articles formalized
13 (appeals: where, by whom, deadlines, WADA's direct appeal, costs), 14 (notification, confidentiality, public
disclosure, annual statistics), 17 (ten-year limitation period).

## Modelling choices and readings
* Dates are compared through `Date.toDays`, so every deadline is an inequality on natural numbers and `omega`
  decides it. Deadlines are inclusive ("no prazo de ... dias a contar" lets the last day count).
* 13.2.3.1 / 13.2.3.2: roles are an enumeration (`Role`); the National Anti-Doping Organisation (NADO) role means the one
  of the country of residence, nationality or licence. The IOC/IPC may appeal only if the decision can affect the
  Games (a literal reading of 13.2.3.1 e)). 13.2.3.6 (provisional suspension: only the person suspended) overrides the
  lists, including the extra parties a national rule may add.
* 13.2.3.2, last paragraph: WADA, IOC, IPC and the international federation may appeal to CAS against the decision of
  the national appeal body; the text does not repeat the "Games" condition for the IOC/IPC here (see
  `casAgainstNationalBody_olimpico`). It is encoded literally.
* 13.2.2: when no national appeal body is installed or available, the athlete/other person may go to CAS. The text
  gives that right only to the person, so for the other parties the route is left empty (`appealForum`).
* 13.3: the "prazo oportuno fixado pela AMA" is an input (`deadlinePassed`); the reasonableness of WADA's choice is a Bool.
* 13.2.3.5: "o último dos prazos" is read as the later of the two 21-day periods.
* 14.1.3: whether the basic data (name, country, sport, level) are also required when the violation is not under 2.1
  is open; `requiredFields` follows the literal alternative ("ou"), `requiredFieldsAlt` the other reading
  (`requiredFields_leituras`).
* 14.3.5: "um mês" is the same day of the following month (clamped to its last day).
* 14.4: "uma vez por ano" is read as at least one report in each calendar year.
* 17: the period ends on the tenth anniversary of the day of the violation. A violation on 29 February has its
  anniversary on a date that may not exist; comparing by `Date.key` makes 28 February the last day of a window ending on
  "29 February" in a non-leap year (`prescricao_29_fev`).

## Findings
None. The IOC/IPC asymmetry above and the 14.1.3 reading are ambiguities of drafting, not contradictions.

## Left out
13.1.1, 13.1.2 (scope of review, CAS not bound by the discretion of the first body: no decidable condition), 13.5
(prompt notification of the appeal decision, no deadline), 14.1.1 (form of notification left to the ADO's rules),
14.1.4 (regular status reports, no period), 14.2.1 (reasoned decision; only the language rule is encoded),
14.5 (ADAMS reporting content and timing are delegated to the International Standards), 14.6 (privacy: "necessário e
adequado" is a judgment).
-/

namespace Law.Acts.Lei_81_2021.P005

open Law

/-! ## Artigo 13 -/

/-- Who may be a party to an appeal. -/
inductive Role
  | subject          -- o praticante desportivo ou outra pessoa objeto da decisão
  | otherParty       -- a outra parte do caso
  | intFederation    -- a federação desportiva internacional
  | nado             -- a ONAD do país de residência ou nacionalidade/licença
  | olympicCommittee -- o COI ou o CPI
  | wada             -- a AMA
  | laboratory       -- laboratório acreditado
  | otherAdo         -- qualquer outra organização antidopagem
  deriving DecidableEq, Repr

/-- Where an appeal may be lodged. -/
inductive Forum
  | cas
  | nationalBody
  | art4_4          -- the AUT (therapeutic use exemption) appeal procedure
  deriving DecidableEq, Repr

/-- Facts about a decision that decide who may appeal it. -/
structure Case where
  /-- the decision can affect the Olympic or Paralympic Games, including eligibility -/
  affectsGames : Bool
  /-- the decision imposes a provisional suspension (13.2.3.6) -/
  imposesProvisionalSuspension : Bool

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.3.1 (vigor 1900-01-01). Who may appeal to CAS in international cases (13.2.1): the six listed parties; the IOC/IPC only if the decision can affect the Games; with a provisional suspension only the person (13.2.3.6). -/
def canAppealInternational (c : Case) (r : Role) : Bool :=
  if c.imposesProvisionalSuspension then r == Role.subject
  else match r with
    | .subject | .otherParty | .intFederation | .nado | .wada => true
    | .olympicCommittee => c.affectsGames
    | .laboratory | .otherAdo => false

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.3.2 (vigor 1900-01-01). Who may appeal to the national appeal body (13.2.2): at least the same parties, plus those the NADO's rules add (`extra`); with a provisional suspension only the person (13.2.3.6). -/
def canAppealNational (extra : Role → Bool) (c : Case) (r : Role) : Bool :=
  if c.imposesProvisionalSuspension then r == Role.subject
  else canAppealInternational c r || extra r

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.3.2 (vigor 1900-01-01). After the national appeal body decides, WADA, the IOC/IPC and the international federation may appeal to CAS (stated without the Games condition). -/
def casAgainstNationalBody (r : Role) : Bool :=
  r == Role.wada || r == Role.olympicCommittee || r == Role.intFederation

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2 (vigor 1900-01-01). Forum for appeals of the decisions listed in 13.2: international cases (13.2.1) only CAS; other cases (13.2.2) the national body, or CAS for the person if there is no body installed or available. -/
def appealForum (extra : Role → Bool) (c : Case) (international bodyAvailable : Bool)
    (r : Role) (f : Forum) : Bool :=
  if international then f == Forum.cas && canAppealInternational c r
  else if bodyAvailable then f == Forum.nationalBody && canAppealNational extra c r
  else f == Forum.cas && r == Role.subject

/-- Other decisions with their own appeal rule. -/
inductive OtherKind
  | aut                    -- 13.4
  | signatoryNonCompliance -- 13.6
  | labAccreditation       -- 13.7
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 4 (vigor 1900-01-01). AUT decisions are appealable exclusively under article 4.4; 13.6 (non-compliance notice of a signatory) and 13.7 (WADA suspending or revoking a laboratory's accreditation) go to CAS. -/
def otherKindForum : OtherKind → Forum
  | .aut => Forum.art4_4
  | .signatoryNonCompliance => Forum.cas
  | .labAccreditation => Forum.cas

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 7 (vigor 1900-01-01). Only the laboratory concerned may appeal a WADA decision suspending or revoking its accreditation. -/
def canAppealLabDecision (r : Role) : Bool := r == Role.laboratory

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). A decision stays in force while the appeal is pending, unless the appeal body orders otherwise. -/
def decisionInForce (appealPending appealBodyOrdersOtherwise : Bool) : Bool :=
  !(appealPending && appealBodyOrdersOtherwise)

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 1.3 (vigor 1900-01-01). WADA, having a right of appeal under article 13, may go straight to CAS when no other party appealed a final decision of the anti-doping organisation's process. -/
def wadaMayAppealDirectly (wadaHasRightOfAppeal otherPartyAppealedFinalDecision : Bool) : Bool :=
  wadaHasRightOfAppeal && !otherPartyAppealedFinalDecision

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.3.5 (vigor 1900-01-01). Last day (as a day count) for WADA to appeal: the later of 21 days after the last day any other party could have appealed and 21 days after WADA receives the complete file. -/
def wadaDeadlineDays (lastDayOthers fileReceived : Date) : Nat :=
  max (lastDayOthers.toDays + 21) (fileReceived.toDays + 21)

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.3.5 (vigor 1900-01-01). WADA's appeal filed on `filing` is in time. -/
def wadaAppealInTime (lastDayOthers fileReceived filing : Date) : Bool :=
  filing.toDays ≤ wadaDeadlineDays lastDayOthers fileReceived

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 2.4 (vigor 1900-01-01). A cross-appeal or other subsequent appeal must be filed at the latest with the party's response. -/
def crossAppealInTime (filing response : Date) : Bool :=
  filing.toDays ≤ response.toDays

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). WADA may appeal directly to CAS, as if no violation had been found, when the anti-doping organisation has not decided within the time limit set by WADA. -/
def wadaMayAppealForDelay (adoDecided : Bool) (deadlinePassed : Bool) : Bool :=
  !adoDecided && deadlinePassed

/-- Source: Lei 81/2021 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). The anti-doping organisation reimburses WADA's procedure costs and lawyers' fees iff CAS finds a violation and WADA acted reasonably in appealing directly. -/
def adoReimbursesWada (casFoundViolation wadaActedReasonably : Bool) : Bool :=
  casFoundViolation && wadaActedReasonably

/-- A provisional suspension can be appealed only by the person suspended, whatever the lists say. -/
theorem provisional_suspension_only_subject (g : Bool) (r : Role) :
    canAppealInternational ⟨g, true⟩ r = true → r = Role.subject := by
  intro h
  cases r <;> simp_all [canAppealInternational]

theorem provisional_suspension_only_subject_national (extra : Role → Bool) (g : Bool) (r : Role) :
    canAppealNational extra ⟨g, true⟩ r = true → r = Role.subject := by
  intro h
  cases r <;> simp_all [canAppealNational]

/-- The IOC/IPC needs the Games link at first instance (13.2.3.1 e)) but not against the national body's decision
(13.2.3.2, last paragraph): the literal text is asymmetric. -/
theorem casAgainstNationalBody_olimpico :
    canAppealInternational ⟨false, false⟩ Role.olympicCommittee = false ∧
    casAgainstNationalBody Role.olympicCommittee = true := by decide

/-- WADA's window never closes before 21 days after the others' last day, and never before 21 days after it gets the file. -/
theorem wada_deadline_bounds (a b : Date) :
    a.toDays + 21 ≤ wadaDeadlineDays a b ∧ b.toDays + 21 ≤ wadaDeadlineDays a b := by
  unfold wadaDeadlineDays; omega

/-- Because the deadline runs from WADA's receipt of the file, it has no upper bound: a late receipt postpones it. -/
theorem wada_deadline_unbounded (a : Date) (n : Nat) :
    ∃ b : Date, n ≤ wadaDeadlineDays a b := by
  refine ⟨⟨n, 3, 1⟩, ?_⟩
  unfold wadaDeadlineDays Date.toDays
  simp only [show ¬ (3 ≤ 2) from by decide, if_false]
  omega

/-- In a national case with no body available, only the person has a forum at all. -/
theorem no_body_only_subject (extra : Role → Bool) (c : Case) (r : Role) (f : Forum) :
    appealForum extra c false false r f = true → r = Role.subject ∧ f = Forum.cas := by
  intro h
  cases r <;> cases f <;> simp_all [appealForum]

/-! ## Artigo 14 -/

/-- Data of an anti-doping rule violation notification (14.1.3). -/
inductive NoticeField
  | athleteName | country | sportAndDiscipline | competitiveLevel | inOrOutOfCompetition
  | collectionDate | analyticalResult | otherInfoRequiredByStandard
  | ruleViolated | basisOfAllegation
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 1.3 (vigor 1900-01-01). Contents of the notification: for a violation of article 2.1 the athlete, country, sport and discipline, level, in/out of competition, collection date, laboratory result and what the Testing standard requires; otherwise the rule violated and the basis of the allegation. -/
def requiredFields (isArticle2_1 : Bool) : List NoticeField :=
  if isArticle2_1 then
    [.athleteName, .country, .sportAndDiscipline, .competitiveLevel, .inOrOutOfCompetition,
     .collectionDate, .analyticalResult, .otherInfoRequiredByStandard]
  else [.ruleViolated, .basisOfAllegation]

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 1.3 (vigor 1900-01-01). Alternative reading: the athlete's data are always required and only the test-specific items are replaced by the rule and basis. -/
def requiredFieldsAlt (isArticle2_1 : Bool) : List NoticeField :=
  if isArticle2_1 then requiredFields true
  else [.athleteName, .country, .sportAndDiscipline, .competitiveLevel, .ruleViolated, .basisOfAllegation]

/-- The two readings of 14.1.3 differ exactly for violations other than article 2.1. -/
theorem requiredFields_leituras :
    requiredFields true = requiredFieldsAlt true ∧ requiredFields false ≠ requiredFieldsAlt false := by decide

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 1.2 (vigor 1900-01-01). The result-managing organisation notifies the athlete's NADO, the international federation and WADA at the same time as the athlete or other person. -/
def simultaneousNotification (athlete nado federation wada : Date) : Bool :=
  nado.toDays == athlete.toDays && federation.toDays == athlete.toDays && wada.toDays == athlete.toDays

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 1.5 (vigor 1900-01-01). A recipient of the information may pass it on only to those who need to know, until the result-managing organisation has disclosed it publicly under 14.3. -/
def mayPassOnInformation (recipientNeedsToKnow publiclyDisclosed : Bool) : Bool :=
  recipientNeedsToKnow || publiclyDisclosed

/-- Language of a decision. -/
inductive Lang | english | french | other
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 2.1 (vigor 1900-01-01). Decisions notified under 14.2.1 must carry full reasons (including why the maximum sanction was not imposed, where applicable) and, if not in English or French, a summary in one of them. -/
def decisionNeedsSummary (l : Lang) : Bool := l == Lang.other

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 2.2 (vigor 1900-01-01). An anti-doping organisation with a right to appeal may, within 15 days of the decision, ask for the complete case file. -/
def mayRequestCaseFile (hasRightToAppeal : Bool) (decision request : Date) : Bool :=
  hasRightToAppeal && request.toDays ≤ decision.toDays + 15

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.1 (vigor 1900-01-01). Once the athlete and the organisations of 14.1.2 are notified, identity, substance or method, nature of the violation and provisional suspension status may be disclosed (a permission). -/
def mayDiscloseAfterNotification (athleteNotified adosNotified : Bool) : Bool :=
  athleteNotified && adosNotified

/-- Events that start the 20-day period of 14.3.2. -/
inductive PublicationTrigger
  | appealDecision        -- decision under 13.2.1 or 13.2.2
  | appealWaived
  | hearingWaived         -- article 8
  | notContestedInTime
  | resolvedUnder10_8
  | newSanctionUnder10_14_3
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.7 (vigor 1900-01-01). Mandatory disclosure is not required for a minor, a protected person or a recreational athlete. -/
def disclosureMandatory (minor protectedPerson recreational : Bool) : Bool :=
  !(minor || protectedPerson || recreational)

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.2 (vigor 1900-01-01). Last day (day count) for the mandatory public disclosure of the disposition: 20 days after the trigger event; the same period applies to the results of appeal decisions. -/
def disclosureDeadlineDays (_t : PublicationTrigger) (event : Date) : Nat := event.toDays + 20

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.2 (vigor 1900-01-01). The disclosure made on `published` is in time, or not required at all (14.3.7). -/
def disclosureCompliant (minor protectedPerson recreational : Bool) (t : PublicationTrigger)
    (event published : Date) : Bool :=
  !disclosureMandatory minor protectedPerson recreational
    || published.toDays ≤ disclosureDeadlineDays t event

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.4 (vigor 1900-01-01). After a finding of no violation the decision and its facts may be published only with the consent of the person concerned (the fact of the appeal may be disclosed). -/
def mayPublishNoViolationDecision (consent : Bool) : Bool := consent

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.4 (vigor 1900-01-01). With the consent the organisation must publish the decision, in full or in the redacted form the person approves. -/
def mustPublishNoViolationDecision (consent : Bool) : Bool := consent

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.5 (vigor 1900-01-01). The same day of the next month, clamped to the length of that month. -/
def oneMonthLater (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.5 (vigor 1900-01-01). The publication must stay on the organisation's site for one month or the duration of any suspension, whichever ends last (`suspensionEnd = none` when no suspension). -/
def retentionEndKey (published : Date) (suspensionEnd : Option Date) : Nat :=
  match suspensionEnd with
  | none => (oneMonthLater published).key
  | some e => max (oneMonthLater published).key e.key

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 3.6 (vigor 1900-01-01). No public comment on the specific facts of a pending case, except as 14.3.1 and 14.3.3 allow or in reply to public comments attributable to the athlete, the person or their entourage. -/
def mayCommentOnPendingCase (pending allowedBy14_3_1_or_3 replyToAthleteSideComments : Bool) : Bool :=
  !pending || allowedBy14_3_1_or_3 || replyToAthleteSideComments

/-- Source: Lei 81/2021 [anexo2] art. 14 n.º 4 (vigor 1900-01-01). Anti-doping organisations must publish a general statistical report at least once a year and send a copy to WADA (read as one report in each calendar year). -/
def statisticalReportCompliant (reportYears : List Nat) (year : Nat) (copySentToWada : Bool) : Bool :=
  reportYears.contains year && copySentToWada

/-- The retention period is never shorter than a month nor than the suspension. -/
theorem retention_bounds (p : Date) (e : Date) :
    (oneMonthLater p).key ≤ retentionEndKey p (some e) ∧ e.key ≤ retentionEndKey p (some e) := by
  unfold retentionEndKey
  exact ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩

/-- A minor, protected person or recreational athlete is never in breach of 14.3.2, however late. -/
theorem exempt_never_late (t : PublicationTrigger) (e p : Date) :
    disclosureCompliant true false false t e p = true := by
  simp [disclosureCompliant, disclosureMandatory]

/-! ## Artigo 17 -/

/-- Source: Lei 81/2021 [anexo2] art. 17 (vigor 1900-01-01). Proceedings may be started only if the person was notified under article 7, or a reasonable attempt at notification was made, within 10 years of the day the violation was allegedly committed (the tenth anniversary included). -/
def mayStartProceedings (violation : Date) (notified attempted : Option Date) (attemptReasonable : Bool) : Bool :=
  let limit := violation.key + 100000
  (match notified with | some n => n.key ≤ limit | none => false)
  || (attemptReasonable && (match attempted with | some a => a.key ≤ limit | none => false))

/-- Within the period, a reasonable attempt is as good as a notification. -/
theorem attempt_as_good_as_notice (v n : Date) :
    mayStartProceedings v none (some n) true = mayStartProceedings v (some n) none false := by
  simp [mayStartProceedings]

/-- Notification on the tenth anniversary is in time; one day later (when it is a real date) is not. -/
theorem prescricao_aniversario :
    mayStartProceedings ⟨2015, 6, 10⟩ (some ⟨2025, 6, 10⟩) none false = true ∧
    mayStartProceedings ⟨2015, 6, 10⟩ (some ⟨2025, 6, 11⟩) none false = false := by decide

/-- For a violation on 29 February 2016 the anniversary key is 2026-02-29, so 28 February 2026 is the last day. -/
theorem prescricao_29_fev :
    mayStartProceedings ⟨2016, 2, 29⟩ (some ⟨2026, 2, 28⟩) none false = true ∧
    mayStartProceedings ⟨2016, 2, 29⟩ (some ⟨2026, 3, 1⟩) none false = false := by decide

/-- Without a notification or a reasonable attempt in time, no proceedings, whatever else happened. -/
theorem no_notice_no_proceedings (v : Date) :
    mayStartProceedings v none none true = false := by
  simp [mayStartProceedings]

end Law.Acts.Lei_81_2021.P005
