import Law.Common

/-!
# Decreto-Lei n.º 177/99 (audiotexto e serviços de valor acrescentado baseados no envio de mensagem) — batch 007

## Articles formalized
Context `corpo`: 4 (registo), 5 (início da prestação, comunicação de alterações), 8 (indicativos
de acesso), 10 (barramento), 13 (suspensão e revogação), 14 (contraordenações e coimas), 15 n.º 3 (destino das
coimas), 16 (direito transitório). Nothing triaged.

## Modelling choices and readings
* Money in cents (`Law.Cents`); coima frames are closed intervals `[lo, hi]`.
* Facts the statute leaves to the caller (a document was attached, a violation occurred, ANACOM could not notify the
  provider) are `Bool` inputs.
* Art. 4 n.º 5 ("prazo de 10 dias") and art. 8 n.º 4 ("prazo máximo de 15 dias"), art. 13 n.º 1 ("prazo não superior a
  10 dias") and art. 16 (15, 90, 45 dias): the statute does not say how these are counted; they are encoded as calendar
  days with `Date.addDays` (a reading). Art. 5 n.º 4 says "dias úteis": business days are Monday to Friday minus a
  caller-supplied holiday predicate. A deadline day itself counts.
* Art. 4 n.º 6: tacit approval is decided at a given date `today`: if no decision was issued by the end of the
  10-day period, the request is tacitly granted. Tacit approval does not look at the n.º 4 interdictions
  (`tacit_ignores_interdiction`); this is how silence-as-consent works, not a finding.
* Art. 8 n.º 4: silence on an access code request gives no tacit approval, only access to the administrative courts
  after 15 days (`code_silence_no_grant`), in contrast with art. 4 n.º 6.
* Art. 10 n.º 4: time in whole hours since the consumer's request; costs incurred after hour 24 cannot be charged.
* Art. 14 n.º 2: "sem atribuição de indicativo de acesso pelo ICP-ANACOM, fora dos casos previstos no n.º 5 do
  artigo 8.º"; art. 8 n.º 5 is itself "sem prejuízo do disposto no n.º 2", so the foreign-numbering exception never
  covers the n.º 2 categories (`foreign_numbering_never_for_specific`).
* Art. 14 n.º 7 (tentativa and negligência punishable) is encoded as "both are punishable"; this article sets no
  separate frame for them, and the frames of n.ºs 4 to 6 are used as stated.
* Art. 16: the entry-in-force date of the diploma is an input. The article is a 1999 transitional rule whose deadlines
  have long expired; it is formalized because it is a rule with triggers, not because it still applies.

## Notes (not findings)
* Art. 4 n.º 4 a), b), d) refer to a registration "suspenso ... nos termos do artigo 13.º", but the art. 13 in force
  only suspends the *use of the access code* (n.º 1) and revokes code and registration (n.º 3); n.º 2 is revoked. The
  "suspenso" branch therefore cannot be triggered by art. 13 as it stands (dead but harmless). Likewise art. 13 n.º 5
  speaks of "cancelamento do seu registo" while n.º 3 says "revoga".
* Art. 4 n.º 7 (EU/EEA-established entities: no registration, but subject to arts. 5 to 9-A) and n.º 8 (non-established
  message-VAS providers: "exclusivamente" art. 8 n.º 2) overlap for an EU-established message-VAS provider that does not
  establish in Portugal (`n7_n8_overlap`). The word "exclusivamente" makes n.º 8 the special rule, which art. 8 n.º 5
  confirms (DL 7/2004 art. 10 instead of arts. 9 and 9-A); encoded that way (`obligationsRegime`).
* Art. 15 n.º 3: shares 60 % / 40 % add up to the whole coima.

## Findings
* Art. 5 n.º 4 "qualquer alteração aos elementos previamente fornecidos e mencionados no n.º 2" has
  two readings, and the act does not choose (`addressChange_readings_differ`,
  `address_change_not_offence_narrow`):
  - narrow, one description: the duty covers only the n.º 2 elements (service description, technical
    project, support provider). An unreported change of the name, address or contacts given under
    n.º 1 and art. 4 n.º 3 b) is neither a breach of n.º 4 nor the grave contraordenação of art. 14
    n.º 2;
  - wide, the elements "previamente fornecidos" and those "mencionados no n.º 2": it is both, and
    the gap disappears.
  N.º 5 does not decide between them. It has two conditions, and its example of not reaching the
  provider "na morada ou através dos demais contactos" illustrates the second one ("impossibilidade
  de regularizar a situação"), not the missing communication.

## Left out
Art. 4 n.º 3 is encoded only as completeness of the application; art. 5 n.º 6 (website list) and art. 15 n.ºs 1, 2, 4
(competence, instruction, publicity) are organisational; art. 13 n.º 5 (publicity, communication to the support
provider) and n.º 6 (administrative cooperation) are encoded only as the trigger of the cooperation duty; art. 14 n.º 8
only points to Lei 99/2009 for accessory sanctions.
-/

namespace Law.Acts.DL_177_1999.P007

open Law

/-! ## Calendar helpers -/

/-- Monday to Friday and not a holiday (holidays are supplied by the caller). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !holiday t

/-- The next business day after `t` (searching at most `fuel` days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay holiday u then u else nextBusinessDay holiday u fuel

/-- `k` business days after `t`. -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBusinessDay holiday (addBusinessDays holiday t k) 30

/-- An act on `act` is on time for `deadline` (the deadline day counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 4 — Registo -/

inductive PersonKind | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 4 n.º 1 (vigor 2013-01-23). Registration with ICP-ANACOM is required to provide
the services of the diploma, save for the EU/EEA-established entities of n.º 7. -/
def registrationRequired (providesServices euEeaEstablishedExempt : Bool) : Bool :=
  providesServices && !euEeaEstablishedExempt

/-- Source: DL 177/1999 [corpo] art. 4 n.º 7 (vigor 2013-01-23). No registration for entities legally established in
an EU/EEA Member State for audiotext or message-based value-added services that wish to exercise the same activity
in Portugal. -/
def n7Exempt (establishedInEuEea sameActivityThere : Bool) : Bool := establishedInEuEea && sameActivityThere

/-- Source: DL 177/1999 [corpo] art. 4 n.º 2 (vigor 2013-01-23). Who may be registered: natural persons with activity
opened at the tax office; legal persons legally constituted. -/
def mayBeRegistered (k : PersonKind) (activityOpenedAtTaxOffice legallyConstituted : Bool) : Bool :=
  match k with
  | .natural => activityOpenedAtTaxOffice
  | .legal => legallyConstituted

/-- Contents of a registration application (art. 4 n.º 3). -/
structure RegApplication where
  kind : PersonKind
  idDocCopy : Bool
  startOfActivityProof : Bool
  commercialRegisterExtract : Bool
  permanentCertificateCode : Bool
  nameAddressContacts : Bool

/-- Source: DL 177/1999 [corpo] art. 4 n.º 3 (vigor 2013-01-23). The application is complete: a) ID copy and proof
of start of activity (natural person) or commercial register extract or permanent-certificate access code (legal
person); b) name, address and other contacts. -/
def applicationComplete (a : RegApplication) : Bool :=
  (match a.kind with
   | .natural => a.idDocCopy && a.startOfActivityProof
   | .legal => a.commercialRegisterExtract || a.permanentCertificateCode)
  && a.nameAddressContacts

/-- Facts relevant to the interdictions of art. 4 n.º 4 (and art. 13 n.º 4). -/
structure InterdictionFacts where
  kind : PersonKind
  /-- a) own registration suspended or revoked under art. 13. -/
  ownRegSuspendedOrRevoked : Bool
  /-- b) natural person who was a partner or officer of a legal person whose registration was suspended/revoked. -/
  wasPartnerOrOfficerOfSanctioned : Bool
  /-- c) legal person that participates in, controls, or is participated/controlled by an a) person. -/
  linkedToSanctioned : Bool
  /-- d) legal person whose partners or officers had or have such a role in a sanctioned legal person. -/
  hasPartnerOrOfficerFromSanctioned : Bool

/-- Source: DL 177/1999 [corpo] art. 4 n.º 4 (vigor 2013-01-23). Registration is barred in cases a) to d). -/
def registrationInterdicted (f : InterdictionFacts) : Bool :=
  f.ownRegSuspendedOrRevoked ||
  (f.kind == .natural && f.wasPartnerOrOfficerOfSanctioned) ||
  (f.kind == .legal && (f.linkedToSanctioned || f.hasPartnerOrOfficerFromSanctioned))

/-- Source: DL 177/1999 [corpo] art. 4 n.º 5 (vigor 2013-01-23). The decision on the registration request is due
within 10 days of receipt of the n.º 3 elements (calendar days, a reading). -/
def regDecisionDeadline (receipt : Date) : Date := receipt.addDays 10

inductive RegStatus | granted | refused | tacitlyGranted | pending
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 4 n.º 6 (vigor 2013-01-23). Status at `today`: an express decision issued within
the period stands (`some (date, granted?)`); if the period has run out with no decision, the request is tacitly
granted. A decision issued after the period comes too late: tacit approval has already formed. -/
def regStatus (receipt today : Date) (decision : Option (Date × Bool)) : RegStatus :=
  let dl := regDecisionDeadline receipt
  match decision with
  | some (d, ok) =>
    if d ≤ dl ∧ d ≤ today then (if ok then .granted else .refused)
    else if dl < today then .tacitlyGranted else .pending
  | none => if dl < today then .tacitlyGranted else .pending

/-- Tacit approval does not depend on the n.º 4 interdictions: whatever the facts, an applicant left without a
decision past the period is tacitly registered (the n.º 6 rule has no interdiction input). -/
theorem tacit_ignores_interdiction (f : InterdictionFacts) (receipt today : Date)
    (h : regDecisionDeadline receipt < today) (_hf : registrationInterdicted f = true) :
    regStatus receipt today none = .tacitlyGranted := by
  simp [regStatus, h]

/-- An express refusal within the period always prevails over tacit approval. -/
theorem timely_refusal_prevails (receipt today d : Date)
    (h1 : d ≤ regDecisionDeadline receipt) (h2 : d ≤ today) :
    regStatus receipt today (some (d, false)) = .refused := by
  simp [regStatus, h1, h2]

/-- Which obligations of the diploma apply to a provider (art. 4 n.ºs 7 and 8). -/
inductive Regime
  /-- the full regime: registration, arts. 5 to 9-A. -/
  | full
  /-- n.º 7: no registration, but arts. 5 to 9-A. -/
  | noRegistration
  /-- n.º 8: exclusively art. 8 n.º 2. -/
  | onlySpecificCode
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 4 n.º 8 (vigor 2013-01-23). Message-based VAS providers targeting Portugal
without establishing there are subject exclusively to art. 8 n.º 2; otherwise n.º 7 or the full regime applies. -/
def obligationsRegime (messageVas establishedInPortugal establishedInEuEea : Bool) : Regime :=
  if messageVas && !establishedInPortugal then .onlySpecificCode
  else if establishedInEuEea && !establishedInPortugal then .noRegistration
  else .full

/-- n.ºs 7 and 8 both describe an EU-established message-VAS provider not established in Portugal; n.º 8
("exclusivamente") prevails. -/
theorem n7_n8_overlap :
    n7Exempt true true = true ∧ obligationsRegime true false true = .onlySpecificCode := by decide

/-! ## Art. 5 — Início da prestação e comunicação de alterações -/

/-- Source: DL 177/1999 [corpo] art. 5 n.º 1 (vigor 2013-01-23). Prior communication to ICP-ANACOM, before starting,
with name, address and other contacts, accompanied by the general conditions of the services. -/
def priorCommunicationOk (sentBeforeStart nameAddressContacts generalConditions : Bool) : Bool :=
  sentBeforeStart && nameAddressContacts && generalConditions

/-- Source: DL 177/1999 [corpo] art. 5 n.º 2 (vigor 2013-01-23). The access-code request contains a) the detailed
service description, c) the technical project, d) the support service provider (b is revoked). -/
def codeRequestComplete (serviceDescription technicalProject supportProvider : Bool) : Bool :=
  serviceDescription && technicalProject && supportProvider

/-- Elements a provider may have given ICP-ANACOM. -/
inductive Element
  | nameAddressContacts   -- art. 5 n.º 1 / art. 4 n.º 3 b)
  | generalConditions     -- art. 5 n.º 1
  | serviceDescription    -- art. 5 n.º 2 a)
  | technicalProject      -- art. 5 n.º 2 c)
  | supportProvider       -- art. 5 n.º 2 d)
  deriving DecidableEq, Repr

/-- Elements "mencionados no n.º 2". -/
def inN2 : Element → Bool
  | .serviceDescription | .technicalProject | .supportProvider => true
  | _ => false

/-- Readings of "elementos previamente fornecidos e mencionados no n.º 2". -/
inductive N4Reading
  /-- one conjunctive description: elements previously given that are listed in n.º 2. -/
  | narrow
  /-- two classes: elements previously given (any) and the n.º 2 elements. -/
  | wide
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 5 n.º 4 (vigor 2013-01-23). Whether a change to element `e` must be communicated. -/
def changeMustBeCommunicated (r : N4Reading) (e : Element) (previouslyGiven : Bool) : Bool :=
  match r with
  | .narrow => previouslyGiven && inN2 e
  | .wide => previouslyGiven || inN2 e

/-- Source: DL 177/1999 [corpo] art. 5 n.º 4 (vigor 2013-01-23). Deadline: five business days after the fact; for an
entity in free provision of services absent from Portugal at that date, five business days after it resumes provision. -/
def changeDeadline (holiday : Date → Bool) (fact : Date) (freeProvisionAbsent : Bool) (resumption : Date) : Date :=
  addBusinessDays holiday (if freeProvisionAbsent then resumption else fact) 5

/-- A change on a Friday (2026-12-11), with no holidays, must be reported by the next Friday. -/
example : changeDeadline (fun _ => false) ⟨2026, 12, 11⟩ false ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-- Source: DL 177/1999 [corpo] art. 5 n.º 5 (vigor 2013-01-23). Without the n.º 4 communication and with the situation
impossible to regularise for more than 90 days, ICP-ANACOM may recover the access codes and revoke the registration
(where there is one). -/
def mayRecoverCodes (communicationMissing : Bool) (daysUnregularisable : Nat) : Bool :=
  communicationMissing && decide (90 < daysUnregularisable)

/-- Finding that depends on the reading. The two readings of art. 5 n.º 4 differ exactly on elements
given but not listed in n.º 2 (name, address, contacts, general conditions). -/
theorem addressChange_readings_differ (e : Element) :
    changeMustBeCommunicated .narrow e true ≠ changeMustBeCommunicated .wide e true ↔ inN2 e = false := by
  cases e <;> decide

/-! ## Art. 8 — Indicativos de acesso -/

/-- Source: DL 177/1999 [corpo] art. 8 n.º 2 (vigor 2013-01-23). A specific access code is mandatory for a) erotic or
sexual content, b) more than one message or periodic/continued messages with added price per message, c) fundraising
for donations under a differentiated tax regime. -/
def specificCodeRequired (erotic multiOrPeriodicPremium taxedDonations : Bool) : Bool :=
  erotic || multiOrPeriodicPremium || taxedDonations

/-- Source: DL 177/1999 [corpo] art. 8 n.º 3 (vigor 2013-01-23). Audiotext providers use access codes within the limits
of the attribution act. -/
def codeUseCompliant (withinAttributionLimits : Bool) : Bool := withinAttributionLimits

/-- Source: DL 177/1999 [corpo] art. 8 n.º 4 (vigor 2013-01-23). Access codes are attributed within 15 days of receipt
of the art. 5 n.º 2 elements. -/
def codeDeadline (receipt : Date) : Date := receipt.addDays 15

/-- Source: DL 177/1999 [corpo] art. 8 n.º 4 (vigor 2013-01-23). After the deadline without attribution, the applicant
may sue in the administrative courts for the act due; there is no tacit attribution. -/
def mayGoToCourt (receipt today : Date) (attributed : Bool) : Bool :=
  !attributed && decide (codeDeadline receipt < today)

/-- Source: DL 177/1999 [corpo] art. 8 n.º 5 (vigor 2013-01-23). Providing the services in Portugal with numbering of
another EU/EEA State where the provider is established is allowed, without prejudice to n.º 2, if arts. 9 and 9-A are
met in Portuguese or, for non-established message-VAS providers, art. 10 of DL 7/2004. -/
def foreignNumberingAllowed (establishedInThatState specificCodeCase nonEstablishedMessageVas
    arts9and9AInPortuguese dl7_2004Art10 : Bool) : Bool :=
  establishedInThatState && !specificCodeCase &&
  (if nonEstablishedMessageVas then dl7_2004Art10 else arts9and9AInPortuguese)

theorem foreign_numbering_never_for_specific (a c d e : Bool) :
    foreignNumberingAllowed a true c d e = false := by
  simp [foreignNumberingAllowed]

/-- Silence on a code request never yields a code, unlike silence on a registration request (art. 4 n.º 6). -/
theorem code_silence_no_grant (receipt today : Date) (h : codeDeadline receipt < today)
    (h' : regDecisionDeadline receipt < today) :
    mayGoToCourt receipt today false = true ∧ regStatus receipt today none = .tacitlyGranted := by
  simp [mayGoToCourt, regStatus, h, h']

/-! ## Art. 10 — Barramento -/

/-- Source: DL 177/1999 [corpo] art. 10 n.ºs 1 e 2 (vigor 2009-04-09). Access to audiotext is barred by default, free
of charge, and opened (generically or selectively) only on the client's express request; televoting audiotext is
open from the start of the support-service contract. -/
def audiotextAccessOpen (televoto clientRequestedActivation : Bool) : Bool :=
  televoto || clientRequestedActivation

/-- Source: DL 177/1999 [corpo] art. 10 n.º 3 (vigor 2009-04-09). On the consumer's request, message-based VAS must be
barred, free of charge, whether or not there is (or was) a contract with the VAS provider. -/
def messageVasBarringDue (consumerRequested : Bool) : Bool := consumerRequested

/-- Source: DL 177/1999 [corpo] art. 10 n.º 4 (vigor 2009-04-09). Barring within 24 hours of the request; costs
incurred `h` hours after the request may be charged to the consumer only if `h ≤ 24` (and never for the barring). -/
def costChargeable (hoursSinceRequest : Nat) : Bool := decide (hoursSinceRequest ≤ 24)

/-- Once the 24 hours are over, nothing more can be charged, whether or not the barring was done. -/
theorem no_charge_after_24 (h : Nat) (hh : 24 < h) : costChargeable h = false := by
  simp [costChargeable]; omega

/-! ## Art. 13 — Suspensão e revogação -/

/-- Source: DL 177/1999 [corpo] art. 13 n.º 1 (vigor 2013-01-23). On breach of art. 6 n.º 2 (incl. code conditions and
limits) or absence of the oral message of art. 9 n.º 2, ICP-ANACOM must suspend the code and set a correction period
of at most 10 days. -/
def suspensionDue (art6n2Breach noOralMessage : Bool) : Bool := art6n2Breach || noOralMessage

/-- Source: DL 177/1999 [corpo] art. 13 n.º 1 (vigor 2013-01-23). The correction period fixed is admissible iff it does
not exceed 10 days. -/
def correctionPeriodOk (days : Nat) : Bool := decide (days ≤ 10)

inductive SanctionOutcome | none | suspended | revoked
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 13 n.º 3 (vigor 2013-01-23). Failure to carry out the measures in the period fixed
leads to revocation of the code and of the registration, if any. -/
def art13Outcome (art6n2Breach noOralMessage : Bool) (correctedInTime : Bool) : SanctionOutcome :=
  if suspensionDue art6n2Breach noOralMessage then
    (if correctedInTime then .suspended else .revoked)
  else .none

/-- Source: DL 177/1999 [corpo] art. 13 n.º 4 (vigor 2013-01-23). Registration or new codes are barred for providers
whose code was revoked under n.º 3 (whether or not they had a registration). -/
def newCodeOrRegistrationBarred (o : SanctionOutcome) : Bool := o == .revoked

/-- Source: DL 177/1999 [corpo] art. 13 n.º 6 (vigor 2013-01-23). For unregistered providers using other EU/EEA
numbering that fail to comply, ICP-ANACOM must turn to administrative cooperation with the home State. -/
def cooperationDue (unregistered foreignNumbering failedMeasures : Bool) : Bool :=
  unregistered && foreignNumbering && failedMeasures

/-- Art. 13 n.º 4 reaches a revoked provider that never had a registration, which art. 4 n.º 4 a) (based on a
suspended or revoked registration) does not. -/
theorem art13n4_wider (k : PersonKind) :
    newCodeOrRegistrationBarred (art13Outcome true false false) = true ∧
    registrationInterdicted ⟨k, false, false, false, false⟩ = false := by
  cases k <;> decide

/-! ## Art. 14 — Contraordenações e coimas -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Offences of art. 14 n.ºs 1 to 3, by provision breached. -/
inductive Offence
  | art9A_6
  | noAccessCode (art8n5Case : Bool)
  | art4_1 | art5_1 | art5_4
  | art6_2a | art6_2c | art6_2d | art6_2e
  | art7_3 | art8_3
  | art9_1 | art9_2 | art9_3
  | art9A_1 | art9A_2 | art9A_4 | art9A_5
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 14 n.ºs 1 a 3 (vigor 2013-01-23). Gravity of each offence; providing services
without an ICP-ANACOM access code is an offence only outside the art. 8 n.º 5 cases. -/
def gravity : Offence → Option Gravity
  | .art9A_6 => some .leve
  | .noAccessCode true => none
  | .noAccessCode false => some .grave
  | .art4_1 | .art5_1 | .art5_4 | .art6_2a | .art6_2c | .art6_2d | .art6_2e | .art7_3 | .art8_3 => some .grave
  | .art9_1 | .art9_2 | .art9_3 | .art9A_1 | .art9A_2 | .art9A_4 | .art9A_5 => some .muitoGrave

/-- Source: DL 177/1999 [corpo] art. 14 n.º 7 (vigor 2013-01-23). Attempt and negligence are punishable. -/
def attemptPunishable : Bool := true
/-- Source: DL 177/1999 [corpo] art. 14 n.º 7 (vigor 2013-01-23). Negligence is punishable. -/
def negligencePunishable : Bool := true

inductive Agent | natural | micro | small | medium | large
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 177/1999 [corpo] art. 14 n.ºs 4, 5 e 6 (vigor 2013-01-23). Coima frames by gravity and agent. -/
def frame : Gravity → Agent → Frame
  | .leve, .natural => ⟨50000, 250000⟩
  | .leve, .micro => ⟨75000, 500000⟩
  | .leve, .small => ⟨150000, 1000000⟩
  | .leve, .medium => ⟨300000, 2000000⟩
  | .leve, .large => ⟨500000, 5000000⟩
  | .grave, .natural => ⟨150000, 750000⟩
  | .grave, .micro => ⟨250000, 1000000⟩
  | .grave, .small => ⟨500000, 2500000⟩
  | .grave, .medium => ⟨1000000, 5000000⟩
  | .grave, .large => ⟨2500000, 10000000⟩
  | .muitoGrave, .natural => ⟨500000, 2000000⟩
  | .muitoGrave, .micro => ⟨750000, 5000000⟩
  | .muitoGrave, .small => ⟨1500000, 7500000⟩
  | .muitoGrave, .medium => ⟨2500000, 10000000⟩
  | .muitoGrave, .large => ⟨5000000, 20000000⟩

/-- A coima `c` (cents) is within the legal frame of offence `o` committed by `a`. -/
def coimaAdmissible (o : Offence) (a : Agent) (c : Cents) : Bool :=
  match gravity o with
  | some g => decide ((frame g a).lo ≤ c ∧ c ≤ (frame g a).hi)
  | none => false

def Gravity.rank : Gravity → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

def Agent.rank : Agent → Nat
  | .natural => 0 | .micro => 1 | .small => 2 | .medium => 3 | .large => 4

/-- Every frame is non-empty. -/
theorem frames_nonempty : ∀ g a, (frame g a).lo < (frame g a).hi := by
  intro g a; cases g <;> cases a <;> decide

/-- Both limits strictly increase with gravity, for every agent. -/
theorem frames_mono_gravity : ∀ g g' a, g.rank < g'.rank →
    (frame g a).lo < (frame g' a).lo ∧ (frame g a).hi < (frame g' a).hi := by
  intro g g' a; cases g <;> cases g' <;> cases a <;> decide

/-- Both limits strictly increase with the size of the agent, for every gravity. -/
theorem frames_mono_agent : ∀ g a a', a.rank < a'.rank →
    (frame g a).lo < (frame g a').lo ∧ (frame g a).hi < (frame g a').hi := by
  intro g a a'; cases g <;> cases a <;> cases a' <;> decide

/-- Adjacent gravities overlap for every agent: a grave minimum never exceeds the leve maximum, nor a muito grave
minimum the grave maximum, so frames do not partition the amounts. -/
theorem frames_overlap : ∀ a, (frame .grave a).lo ≤ (frame .leve a).hi ∧
    (frame .muitoGrave a).lo ≤ (frame .grave a).hi := by
  intro a; cases a <;> decide

/-- Providing services without an ANACOM code under the art. 8 n.º 5 exception is not an offence. -/
theorem art8n5_not_offence (a : Agent) (c : Cents) : coimaAdmissible (.noAccessCode true) a c = false := rfl

/-- Finding that depends on the reading of art. 5 n.º 4. Under the narrow reading, an unreported
change of address is not a breach of art. 5 n.º 4, so not the grave offence of art. 14 n.º 2; under
the wide reading it is. -/
theorem address_change_not_offence_narrow :
    changeMustBeCommunicated .narrow .nameAddressContacts true = false ∧
    changeMustBeCommunicated .wide .nameAddressContacts true = true ∧
    gravity .art5_4 = some .grave := by decide

/-! ## Art. 15 — Destino das coimas -/

/-- Source: DL 177/1999 [corpo] art. 15 n.º 3 (vigor 2013-01-23). Share of the coima going to the State (milli-percent). -/
def stateShare : Rate := 60000
/-- Source: DL 177/1999 [corpo] art. 15 n.º 3 (vigor 2013-01-23). Share of the coima going to ICP-ANACOM. -/
def anacomShare : Rate := 40000

/-- The two shares exhaust every coima exactly. -/
theorem shares_exhaust (c : Cents) : scaled c stateShare + scaled c anacomShare = c * 100000 := by
  simp only [scaled, stateShare, anacomShare]; omega

/-! ## Art. 16 — Direito transitório (1999, spent) -/

/-- Source: DL 177/1999 [corpo] art. 16 n.º 1 (vigor 2013-01-23). New access codes for providers under DL 329/90 or
registered under DL 381-A/97 whose services fit art. 2, within 15 days of entry into force. -/
def transitionalCodeDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 15

/-- Source: DL 177/1999 [corpo] art. 16 n.º 2 (vigor 2013-01-23). Audiotext providers implement the new codes within
90 days of their attribution. -/
def implementationDeadline (attribution : Date) : Date := attribution.addDays 90

/-- Source: DL 177/1999 [corpo] art. 16 n.º 3 (vigor 2013-01-23). Compliance with art. 9 n.º 2 within 45 days of entry
into force. -/
def oralMessageDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 45

end Law.Acts.DL_177_1999.P007
