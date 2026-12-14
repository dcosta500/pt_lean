import Law.Common

/-!
# Lei 13/1999 (Recenseamento eleitoral), batch 002

## Formalized
Criminal offences and the one coima of the Lei 13/1999: arts. 86, 87, 88, 89, 91, 92, 93, 94 (crimes), 98 (coima),
and art. 103 (deadline for the portaria approving the registration models).

## Modelling choices and readings
* A sentence is `Sentence.prison months` or `Sentence.fine days`. "pena de prisão até X ou com pena de multa até Y"
  is read as two alternative penalties (the court imposes one, not both), each bounded above. The text gives no lower
  bound (general minimums are outside the batch). "Até 1 ano" is 12 months.
* Each offence is a predicate over a record of the conduct. Where the statute says "indevidamente" or "que não procedam
  de acordo com a lei", the legal judgment is a `Bool` input (`unduly`, `breachesLegalDuties`), not decided here.
* Art. 87 n.º 3 ("A negligência é punida com multa até 120 dias") is read as applying to the conducts of both n.º 1 and
  n.º 2: the only penalty available is a fine, up to 120 days; prison is excluded.
* Art. 88 and art. 98 cover the same persons failing the same duties (art. 88 intentional, art. 98 negligent, the
  latter for "funcionários e agentes da administração eleitoral" and members of the commissions). The statute does not
  say how art. 87 n.º 3, art. 88 and art. 98 combine; `Frame`s are given for each and the combination is left to
  rules outside the batch.
* Art. 98: coima from 500 to 1000 euros, in cents (50 000 to 100 000), inclusive bounds.
* Art. 103 n.º 1: the portaria must be published within 30 days after the entry into force of the law (the entry-into-
  force date is a parameter, as is the publication date). n.º 2 (models obtained through SIGRE) is a Bool input.
* Art. 89 refers to the document of art. 37 n.os 4 and 5; art. 91 to the lists of art. 50. Those provisions are not in
  this batch, so the referred conditions are Bool inputs.

## Findings
None.

## Left out
Lower bounds of penalties and conversion of fines (Código Penal); the content of arts. 37 and 50; concurrence between
crime and contra-ordenação.
-/

namespace Law.Acts.Lei_13_1999.P002

/-- A sentence: months of prison or days of fine. -/
inductive Sentence where
  | prison (months : Nat)
  | fine (days : Nat)
  deriving DecidableEq, Repr

/-- Upper bounds of the alternative penalties of an offence; `none` means that penalty is unavailable. -/
structure Frame where
  maxPrisonMonths : Option Nat
  maxFineDays : Option Nat
  deriving DecidableEq, Repr

/-- A sentence is within a frame if it is of an available kind and does not exceed the bound. -/
def Frame.admits (f : Frame) : Sentence → Bool
  | .prison m => match f.maxPrisonMonths with | some k => decide (m ≤ k) | none => false
  | .fine d => match f.maxFineDays with | some k => decide (d ≤ k) | none => false

/-- "prisão até `m` meses ou multa até `d` dias". -/
def Frame.either (m d : Nat) : Frame := ⟨some m, some d⟩

/-- Fine-only frame (negligence). -/
def Frame.fineOnly (d : Nat) : Frame := ⟨none, some d⟩

/-! ## Art. 86.º — Atestado médico falso -/

/-- Conduct of art. 86. -/
structure FalseCertificate where
  isDoctor : Bool
  /-- "indevidamente": judgment input. -/
  unduly : Bool
  issuedCertificateOfPhysicalIncapacity : Bool
  /-- the certificate is for the purpose of registration in the electoral roll -/
  forRegistration : Bool

/-- Source: Lei 13/1999 [decreto] art. 86 (vigor 2008-10-26). Doctor unduly issuing a certificate of physical incapacity for registration. -/
def art86Offence (c : FalseCertificate) : Bool :=
  c.isDoctor && c.unduly && c.issuedCertificateOfPhysicalIncapacity && c.forRegistration

/-- Source: Lei 13/1999 [decreto] art. 86 (vigor 2008-10-26). Prison up to 6 months or fine up to 60 days. -/
def art86Frame : Frame := .either 6 60

/-! ## Art. 87.º — Violação de deveres relativos à inscrição -/

/-- Conducts of art. 87 n.º 1 (members of the registration commissions). -/
inductive Art87Act where
  /-- a) refuses to register a voter who applied -/
  | refuseRegistration
  /-- b) undue registration or transfer -/
  | unduePlacement
  /-- c) undue deletion -/
  | undueDeletion
  deriving DecidableEq, Repr

/-- Conduct of art. 87. -/
structure RegistrationDuty where
  isCommissionMember : Bool
  isElectoralAdministrationMember : Bool
  /-- n.º 1 act, if any -/
  act : Option Art87Act
  /-- n.º 2: refuses the mandatory ex officio deletions -/
  refusesMandatoryOfficialDeletions : Bool
  /-- the act was committed by negligence (n.º 3) -/
  negligent : Bool

/-- Source: Lei 13/1999 [decreto] art. 87 n.º 1 a) b) c) e n.º 2 (vigor 1900-01-01). The facts that make the conduct an offence (before n.º 3). -/
def art87Offence (c : RegistrationDuty) : Bool :=
  (c.isCommissionMember && c.act.isSome) ||
  ((c.isElectoralAdministrationMember || c.isCommissionMember) && c.refusesMandatoryOfficialDeletions)

/-- Source: Lei 13/1999 [decreto] art. 87 n.º 1, 2 e 3 (vigor 1900-01-01). Prison up to 12 months or fine up to 120 days; if negligent, fine up to 120 days only. -/
def art87Frame (c : RegistrationDuty) : Frame :=
  if c.negligent then .fineOnly 120 else .either 12 120

/-! ## Art. 88.º — Violação de deveres relativos ao recenseamento -/

/-- Conduct of art. 88. -/
structure RollDuty where
  isElectoralAdministrationMember : Bool
  isCommissionMember : Bool
  /-- does not proceed as the law prescribes in the functions legally entrusted: judgment input -/
  breachesLegalDuties : Bool

/-- Source: Lei 13/1999 [decreto] art. 88 (vigor 2008-10-26). Member of the electoral administration or of a commission not acting as the law prescribes. -/
def art88Offence (c : RollDuty) : Bool :=
  (c.isElectoralAdministrationMember || c.isCommissionMember) && c.breachesLegalDuties

/-- Source: Lei 13/1999 [decreto] art. 88 (vigor 2008-10-26). Prison up to 6 months or fine up to 60 days. -/
def art88Frame : Frame := .either 6 60

/-! ## Art. 89.º — Falsidade de declaração formal -/

/-- Conduct of art. 89. -/
structure ForeignerDeclaration where
  isForeignCitizenVoter : Bool
  /-- false statements in the document of art. 37 n.os 4 and 5 -/
  falseStatementsInArt37Document : Bool
  /-- with a view to obtaining registration -/
  toObtainRegistration : Bool

/-- Source: Lei 13/1999 [decreto] art. 89 (vigor 1900-01-01). Foreign citizen voter making false statements in the art. 37 n.os 4 and 5 document to obtain registration. -/
def art89Offence (c : ForeignerDeclaration) : Bool :=
  c.isForeignCitizenVoter && c.falseStatementsInArt37Document && c.toObtainRegistration

/-- Source: Lei 13/1999 [decreto] art. 89 (vigor 1900-01-01). Prison up to 6 months or fine up to 60 days. -/
def art89Frame : Frame := .either 6 60

/-! ## Art. 91.º — Não cumprimento do dever de informação -/

/-- Conduct of art. 91. -/
structure InformationDuty where
  /-- responsible for sending the lists of citizens provided in art. 50 -/
  responsibleForArt50Lists : Bool
  failsToSend : Bool

/-- Source: Lei 13/1999 [decreto] art. 91 (vigor 1900-01-01). Person responsible for sending the art. 50 lists who does not do so. -/
def art91Offence (c : InformationDuty) : Bool := c.responsibleForArt50Lists && c.failsToSend

/-- Source: Lei 13/1999 [decreto] art. 91 (vigor 1900-01-01). Prison up to 6 months or fine up to 60 days. -/
def art91Frame : Frame := .either 6 60

/-! ## Art. 92.º — Falsificação dos cadernos de recenseamento -/

/-- Ways of tampering with the registration books. -/
inductive Tampering where
  | alter | corrupt | replace | suppress
  deriving DecidableEq, Repr

/-- Source: Lei 13/1999 [decreto] art. 92 (vigor 1900-01-01). Anyone who in any way alters, vitiates, replaces or suppresses the books: any tampering is an offence. -/
def art92Offence (t : Option Tampering) : Bool := t.isSome

/-- Source: Lei 13/1999 [decreto] art. 92 (vigor 1900-01-01). Prison up to 3 years (36 months) or fine up to 360 days. -/
def art92Frame : Frame := .either 36 360

/-! ## Art. 93.º — Impedimento à verificação de inscrição -/

/-- Conduct of art. 93. -/
structure DisplayDuty where
  isCommissionMember : Bool
  /-- does not display the copies of the books -/
  failsToDisplayCopies : Bool
  /-- prevents a citizen from consulting them -/
  obstructsConsultation : Bool
  /-- the omission or obstruction concerns the legal period ("no prazo legal previsto") -/
  withinLegalPeriod : Bool

/-- Source: Lei 13/1999 [decreto] art. 93 (vigor 1900-01-01). Commission member not displaying the copies or obstructing their consultation within the legal period. -/
def art93Offence (c : DisplayDuty) : Bool :=
  c.isCommissionMember && (c.failsToDisplayCopies || c.obstructsConsultation) && c.withinLegalPeriod

/-- Source: Lei 13/1999 [decreto] art. 93 (vigor 1900-01-01). Prison up to 6 months or fine up to 60 days. -/
def art93Frame : Frame := .either 6 60

/-! ## Art. 94.º — Recusa de passagem ou falsificação de certidões -/

/-- Conduct of art. 94. -/
structure CertificateDuty where
  isCommissionMember : Bool
  /-- refuses a certificate to a voter who is registered -/
  refusesToRegisteredVoter : Bool
  issuesFalseCertificate : Bool

/-- Source: Lei 13/1999 [decreto] art. 94 (vigor 1900-01-01). Commission member refusing a certificate to a registered voter or issuing a false one. -/
def art94Offence (c : CertificateDuty) : Bool :=
  c.isCommissionMember && (c.refusesToRegisteredVoter || c.issuesFalseCertificate)

/-- Source: Lei 13/1999 [decreto] art. 94 (vigor 1900-01-01). Prison up to 6 months or fine up to 60 days. -/
def art94Frame : Frame := .either 6 60

/-! ## Art. 98.º — Incumprimento negligente (coima) -/

/-- Conduct of art. 98. -/
structure NegligentNonCompliance where
  isOfficialOrAgentOfElectoralAdministration : Bool
  isCommissionMember : Bool
  /-- fails, through negligence, to perform the functions as the law prescribes: judgment input -/
  negligentlyFailsDuties : Bool

/-- Source: Lei 13/1999 [decreto] art. 98 (vigor 2008-10-26). Official, agent or commission member who negligently fails the duties prescribed by the law. -/
def art98Offence (c : NegligentNonCompliance) : Bool :=
  (c.isOfficialOrAgentOfElectoralAdministration || c.isCommissionMember) && c.negligentlyFailsDuties

/-- Source: Lei 13/1999 [decreto] art. 98 (vigor 2008-10-26). Coima from 500 to 1000 euros (cents, inclusive). -/
def art98CoimaAdmits (amount : Cents) : Bool := decide (50000 ≤ amount ∧ amount ≤ 100000)

/-! ## Art. 103.º — Modelos de recenseamento -/

/-- Source: Lei 13/1999 [decreto] art. 103 n.º 1 (vigor 2008-10-26). The portaria approving the models must be published within 30 days after the law's entry into force. -/
def art103Deadline (entryIntoForce : Law.Date) : Law.Date := entryIntoForce.addDays 30

/-- Source: Lei 13/1999 [decreto] art. 103 n.º 1 e 2 (vigor 2008-10-26). Portaria published by the deadline (dates compared by `key`), and models obtained through SIGRE. -/
def art103Compliant (entryIntoForce published : Law.Date) (modelsViaSIGRE : Bool) : Bool :=
  decide (published.key ≤ (art103Deadline entryIntoForce).key) && modelsViaSIGRE

/-! ## Theorems -/

/-- Negligence under art. 87 n.º 3 excludes prison. -/
theorem art87_negligent_no_prison (c : RegistrationDuty) (h : c.negligent = true) (m : Nat) :
    (art87Frame c).admits (.prison m) = false := by
  simp [art87Frame, h, Frame.fineOnly, Frame.admits]

/-- Anything admitted for a negligent act is admitted for the intentional one: n.º 3 only narrows the frame. -/
theorem art87_negligent_frame_narrower (c : RegistrationDuty) (s : Sentence)
    (h : c.negligent = true) (hs : (art87Frame c).admits s = true) :
    (art87Frame { c with negligent := false }).admits s = true := by
  cases s <;> simp_all [art87Frame, Frame.fineOnly, Frame.either, Frame.admits]

/-- The negligence frame of art. 87 n.º 3 is a fine of at most 120 days, while art. 98 is a coima: a registration
member who negligently breaches duties can fall within both art. 87 n.º 3 and art. 98 (the text gives no rule between them). -/
theorem art87_art98_overlap :
    ∃ (a : RegistrationDuty) (b : NegligentNonCompliance),
      art87Offence a = true ∧ a.negligent = true ∧ art98Offence b = true ∧
      a.isCommissionMember = b.isCommissionMember := by
  refine ⟨⟨true, false, some .undueDeletion, false, true⟩, ⟨false, true, true⟩, ?_⟩
  decide

/-- Intentional breach in art. 88 has a strictly lower prison cap than art. 87 n.º 1 (6 against 12 months), though the
persons covered overlap: the same refusal to delete ex officio is punished with the higher frame in art. 87. -/
theorem art88_lower_than_art87 (m : Nat) (h : art88Frame.admits (.prison m) = true) :
    (art87Frame ⟨true, true, none, true, false⟩).admits (.prison m) = true := by
  simp_all [art88Frame, art87Frame, Frame.either, Frame.admits]
  omega

/-- Falsifying the books (art. 92) has the widest frame of the crimes in the batch: every sentence admitted by arts. 86,
88, 89, 91, 93, 94 or by art. 87 (intentional) is admitted by art. 92. -/
theorem art92_widest (s : Sentence) :
    (art86Frame.admits s = true → art92Frame.admits s = true) ∧
    (art88Frame.admits s = true → art92Frame.admits s = true) ∧
    (art89Frame.admits s = true → art92Frame.admits s = true) ∧
    (art91Frame.admits s = true → art92Frame.admits s = true) ∧
    (art93Frame.admits s = true → art92Frame.admits s = true) ∧
    (art94Frame.admits s = true → art92Frame.admits s = true) ∧
    ((art87Frame ⟨true, true, none, true, false⟩).admits s = true → art92Frame.admits s = true) := by
  cases s <;> simp [art86Frame, art88Frame, art89Frame, art91Frame, art93Frame, art94Frame, art92Frame,
    art87Frame, Frame.either, Frame.admits] <;> omega

/-- The art. 98 coima admits exactly the amounts between 500 and 1000 euros. -/
theorem art98_bounds (a : Cents) : art98CoimaAdmits a = true ↔ 50000 ≤ a ∧ a ≤ 100000 := by
  simp [art98CoimaAdmits]

end Law.Acts.Lei_13_1999.P002
