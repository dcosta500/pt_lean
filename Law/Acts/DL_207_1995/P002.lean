import Law.Common

/-!
# DL 207/1995 (Código do Notariado), annex, batch P002

Formalized: arts. 178, 179 (recurso de recusa), 185, 186 (verbetes, monthly reports), 189 (emolumentos),
191 (documentos requisitados), 201 (imposto do selo de recibo), 203, 204 (communications of wills/donations).

Modelling choices and readings
* Time limits in hours (48 h) are counted on a continuous hour clock (`Hour := Nat`); limits in days use
  `Law.Date.addDays` (calendar days, no judicial-holiday suspension: the text says none).
* Art. 179 does not say when the 8 days start. Two readings (`SentenceClock`): from receipt of the process in
  court, or from the Ministério Público's parecer. `sentence_receipt_implies_parecer` shows the first is stricter.
* Art. 201 says "até ao dia 10 de cada mês" without saying which month's duty is due; we only encode the
  deadline for a given payment month (day 10 of it) and do not decide which collected duty falls in it.
* Art. 191 n.º 3 a) does not say when the 48 h start; we take the instant the requesting cartório collected the
  charges (a parameter).
* Art. 189: the table of emolumentos and the legal relief are inputs (`relief` functions); relief covers only the
  table emolumento (and, via `expenseRelief`, the transport expenses, which the text leaves open).
  "reduzidos a um quinto" is computed as integer division of cents (`/ 5`); the text gives no rounding.
* Judgment-dependent facts (certificate contains "todas as indicações necessárias") are `Bool` inputs.
* Art. 191 n.º 1 is "(Revogado)": nothing to encode.

Findings: none.

Left out: the content of the verbetes, of the relations and of the portaria; who the "entidade competente" is.
-/

namespace Law.Acts.DL_207_1995.P002

open Law

/-- Hours on a continuous clock. -/
abbrev Hour := Nat

/-- Deadline expressed as "within `n` hours after `start`" (inclusive). -/
def withinHours (n : Nat) (start act : Hour) : Bool := start ≤ act && act ≤ start + n

/-- The month after (year, month); December rolls over to January of the next year. -/
def monthlyDeadline (refY refM day : Nat) : Date :=
  if refM = 12 then ⟨refY + 1, 1, day⟩ else ⟨refY, refM + 1, day⟩

/-- Done on or before `deadline`. -/
def onOrBefore (done deadline : Date) : Bool := decide (done ≤ deadline)

/-! ## Art. 178 -/

/-- Decision of the notary on the recorded petition. -/
inductive Despacho | sustain | repair
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 178 n.º 1 (vigor 1900-01-01). The notary's despacho sustaining or repairing the refusal must be made within 48 hours of the petition and documents being autuados. -/
def despachoInTime (autuacao despachoAt : Hour) : Bool := withinHours 48 autuacao despachoAt

/-- Source: DL 207/1995 [anexo] art. 178 n.º 2 (vigor 1900-01-01). If the notary maintains the refusal (sustains it) he must send the process to court, completing its instruction; if he repairs it there is no remittance. -/
def mustRemitToCourt : Despacho → Bool
  | .sustain => true
  | .repair => false

/-! ## Art. 179 -/

/-- When the 8-day period for the sentence starts (the text is silent). -/
inductive SentenceClock | fromReceipt | fromParecer
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 179 (vigor 1900-01-01). Once received in court the process goes to the Ministério Público for a parecer, without any despacho, and is then judged by sentence within eight days (clock start per reading). -/
def sentenceInTime (r : SentenceClock) (received parecer sentence : Date) : Bool :=
  let start := match r with | .fromReceipt => received | .fromParecer => parecer
  decide (start.toDays ≤ sentence.toDays) && decide (sentence.toDays ≤ start.toDays + 8)

/-- Two readings of art. 179: if the parecer is not before receipt and not after the sentence, a sentence in time
counted from receipt is also in time counted from the parecer (the receipt reading is the stricter one). -/
theorem sentence_receipt_implies_parecer (received parecer sentence : Date)
    (h1 : received.toDays ≤ parecer.toDays) (h2 : parecer.toDays ≤ sentence.toDays)
    (h : sentenceInTime .fromReceipt received parecer sentence = true) :
    sentenceInTime .fromParecer received parecer sentence = true := by
  simp [sentenceInTime] at h ⊢
  omega

/-- The converse fails: a sentence 10 days after receipt, 5 days after the parecer, is in time only under the
parecer reading. -/
theorem sentence_readings_differ :
    ∃ r p s : Date, sentenceInTime .fromReceipt r p s = false ∧ sentenceInTime .fromParecer r p s = true :=
  ⟨⟨2020, 1, 1⟩, ⟨2020, 1, 6⟩, ⟨2020, 1, 11⟩, by decide, by decide⟩

/-! ## Art. 185 -/

/-- Source: DL 207/1995 [anexo] art. 185 n.º 1 (vigor 1996-05-12). The statistical verbetes for reference month (y, m) must be sent by the 10th of the following month. -/
def verbeteDeadline (refY refM : Nat) : Date := monthlyDeadline refY refM 10

/-- Source: DL 207/1995 [anexo] art. 185 n.º 1 (vigor 1996-05-12). Verbetes are on time if sent on or before the 10th of the month after the month they refer to. -/
def verbetesOnTime (refY refM : Nat) (sent : Date) : Bool := onOrBefore sent (verbeteDeadline refY refM)

/-- Note placed on an instrument: the verbete numbers (in numerals) and whether the note is initialled. -/
structure VerbeteNote where
  numbers : List Nat
  initialled : Bool

/-- Source: DL 207/1995 [anexo] art. 185 n.º 2 (vigor 1996-05-12). An instrument from which a verbete is to be extracted must carry a note, in numerals, of the verbete(s) corresponding to it, initialled. -/
def instrumentNoteOk (verbeteRequired : Bool) (note : Option VerbeteNote) : Bool :=
  !verbeteRequired || (match note with
    | some n => !n.numbers.isEmpty && n.initialled
    | none => false)

/-! ## Art. 186 -/

/-- Source: DL 207/1995 [anexo] art. 186 n.º 1 (vigor 2004-01-01). The monthly reports (to the DGI, the conservatórias and the RNPC) are due by the 15th of the month after the month they refer to. -/
def reportDeadline (refY refM : Nat) : Date := monthlyDeadline refY refM 15

/-- Source: DL 207/1995 [anexo] art. 186 n.º 1 (vigor 2004-01-01). A monthly report is on time if sent on or before the 15th of the month following the reference month. -/
def reportOnTime (refY refM : Nat) (sent : Date) : Bool := onOrBefore sent (reportDeadline refY refM)

/-- Source: DL 207/1995 [anexo] art. 186 n.º 1 a) (vigor 2004-01-01). A procuração is reported to the DGI (with its substabelecimentos) when it confers powers to alienate real property and the principal, by renouncing revocation or an equivalent clause, can no longer revoke it. -/
def procuracaoReportableToDGI (alienatesRealProperty cannotRevoke : Bool) : Bool :=
  alienatesRealProperty && cannotRevoke

/-- Source: DL 207/1995 [anexo] art. 186 n.º 1 a) (vigor 2004-01-01). The DGI relations must be sent on informatic support (the paper relations are replaced by them). -/
def dgiRelationValid (onInformaticSupport : Bool) : Bool := onInformaticSupport

/-- Source: DL 207/1995 [anexo] art. 186 n.º 1 c) (vigor 2004-01-01). Copies of the titles of constitution, modification or extinction go to the RNPC only for legal persons not subject to commercial registration. -/
def rnpcCopyRequired (subjectToCommercialRegistry : Bool) : Bool := !subjectToCommercialRegistry

/-- Source: DL 207/1995 [anexo] art. 186 n.º 2 (vigor 2004-01-01). An obligation, not arising from the Code, to send reports, notes, maps or information to any entity is valid only if it concerns elements of the cartório archive and is imposed on notaries by portaria of the Minister of Justice. -/
def otherSubmissionObligationValid (concernsArchiveElements imposedByPortariaOfJusticeMinister : Bool) : Bool :=
  concernsArchiveElements && imposedByPortariaOfJusticeMinister

/-- The monthly deadline falls strictly after every date of the reference month. -/
theorem monthlyDeadline_after_reference (refY refM day : Nat) (d : Date)
    (hy : d.y = refY) (hm : d.m = refM) (hd : d.d ≤ 31) (hday : 1 ≤ day) :
    d < monthlyDeadline refY refM day := by
  show d.key < (monthlyDeadline refY refM day).key
  unfold monthlyDeadline Date.key
  split <;> simp_all <;> omega

/-- The 10th-day verbete deadline always precedes the 15th-day report deadline of the same month. -/
theorem verbete_before_report (y m : Nat) : verbeteDeadline y m < reportDeadline y m := by
  show (verbeteDeadline y m).key < (reportDeadline y m).key
  unfold verbeteDeadline reportDeadline monthlyDeadline Date.key
  split <;> simp

/-- With a day of month up to 28 the deadline is a real calendar date. -/
theorem monthlyDeadline_valid (y m day : Nat) (hm1 : 1 ≤ m) (hm2 : m ≤ 12) (h1 : 1 ≤ day) (h2 : day ≤ 28) :
    (monthlyDeadline y m day).valid = true := by
  have hdim : ∀ yy mm, 28 ≤ Date.daysInMonth yy mm := by
    intro yy mm
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  unfold monthlyDeadline
  split
  · have := hdim (y + 1) 1
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq]
    omega
  · have := hdim y (m + 1)
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq]
    omega

/-! ## Art. 189 -/

/-- Charges of one notarial act, before relief. -/
structure Charges where
  tableEmolument : Cents
  /-- emolumento due for the notary leaving the cartório -/
  exitEmolument : Cents
  /-- emolumento due for an act outside regulation hours -/
  outsideHoursEmolument : Cents
  /-- transport expenses of the staff -/
  transportExpenses : Cents

/-- Circumstances of the act. -/
structure ActContext where
  outsideCartorio : Bool
  outsideRegulationHours : Bool

/-- Source: DL 207/1995 [anexo] art. 189 n.º 1, 2, 3 (vigor 1997-01-05). Total charged: the table emolument after gratuitousness/reduction/exemption (`relief`); for acts outside the cartório the exit emolument (never relieved, n.º 3) plus transport expenses (after `expenseRelief`); for acts outside regulation hours the outside-hours emolument (never relieved). -/
def totalCharge (relief expenseRelief : Cents → Cents) (c : Charges) (a : ActContext) : Cents :=
  relief c.tableEmolument
  + (if a.outsideCartorio then c.exitEmolument + expenseRelief c.transportExpenses else 0)
  + (if a.outsideRegulationHours then c.outsideHoursEmolument else 0)

/-- A relief never reduces the exit and outside-hours emolumentos: whatever the relief (even total exemption,
`fun _ => 0`), the total is at least those emolumentos when they are due (art. 189 n.º 3), assuming relief yields
non-negative amounts. -/
theorem relief_cannot_touch_exit_emoluments (relief expenseRelief : Cents → Cents) (c : Charges) (a : ActContext)
    (h1 : 0 ≤ relief c.tableEmolument) (h2 : 0 ≤ expenseRelief c.transportExpenses) :
    (if a.outsideCartorio then c.exitEmolument else 0)
      + (if a.outsideRegulationHours then c.outsideHoursEmolument else 0)
      ≤ totalCharge relief expenseRelief c a := by
  unfold totalCharge
  rcases a with ⟨x, y⟩
  cases x <;> cases y <;> simp <;> (try unfold Cents at *) <;> omega

/-- The two situations of art. 189 n.º 4. -/
inductive ConversionCase
  /-- transformation or modification of an EIRL into a sociedade unipessoal por quotas, at any time -/
  | eirlToSUQ
  /-- sociedade por quotas into SUQ in the case of art. 270.º-A n.º 2 CSC, within 12 months after the date of concentration of quotas -/
  | quotasToSUQ (concentration : Date)

/-- Whether `act` is within the 12 months following `concentration` (same calendar day one year later, inclusive). -/
def within12Months (concentration act : Date) : Bool :=
  decide (concentration ≤ act) && decide (act ≤ ⟨concentration.y + 1, concentration.m, concentration.d⟩)

/-- Source: DL 207/1995 [anexo] art. 189 n.º 4 (vigor 1997-01-05). The emolument under n.º 1 is reduced to a fifth for the EIRL-to-SUQ act at any time, and for the quotas-to-SUQ act (art. 270.º-A n.º 2 CSC) only within 12 months of the concentration of quotas; otherwise the full emolument. -/
def emolumentAfterSUQReduction (e : Cents) (c : ConversionCase) (act : Date) : Cents :=
  match c with
  | .eirlToSUQ => e / 5
  | .quotasToSUQ conc => if within12Months conc act then e / 5 else e

/-- The reduction never increases a non-negative emolument. -/
theorem suq_reduction_le (e : Cents) (c : ConversionCase) (act : Date) (h : 0 ≤ e) :
    emolumentAfterSUQReduction e c act ≤ e := by
  unfold emolumentAfterSUQReduction
  cases c with
  | eirlToSUQ => simp; unfold Cents at *; omega
  | quotasToSUQ conc =>
    by_cases h3 : within12Months conc act = true
    · simp [h3]; unfold Cents at *; omega
    · simp [h3]

/-- Cliff of the quotas-to-SUQ reduction: an act on the concentration date's first anniversary still gets it, the next day does not
(for any emolument of at least 5 cents, the reduction is strict). -/
theorem suq_cliff :
    emolumentAfterSUQReduction 10000 (.quotasToSUQ ⟨2023, 3, 1⟩) ⟨2024, 3, 1⟩ = 2000 ∧
    emolumentAfterSUQReduction 10000 (.quotasToSUQ ⟨2023, 3, 1⟩) ⟨2024, 3, 2⟩ = 10000 := by
  decide

/-! ## Art. 191 -/

/-- Who asks for the document. -/
inductive Requester | notarialCartorio | otherService
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 191 n.º 2 (vigor 2003-09-22). A document sent to be joined to a process must bear the account and the note that it enters the rule of costs (if any) and is to be paid in due course to the cartório. -/
def documentMarkingOk (destinedToProcess hasAccount hasCostsNote : Bool) : Bool :=
  !destinedToProcess || (hasAccount && hasCostsNote)

/-- Source: DL 207/1995 [anexo] art. 191 n.º 3 a), b) (vigor 2003-09-22). Requested-document charges are collected by the requesting service and remitted (cost and dispatch expenses) to the requested one within 48 hours, by cheque or deposit; the statute states the 48 h expressly for the cartório and "nos mesmos termos" for other services. -/
def remittanceInTime (_ : Requester) (collected remitted : Hour) : Bool := withinHours 48 collected remitted

/-! ## Art. 201 -/

/-- Source: DL 207/1995 [anexo] art. 201 (vigor 1900-01-01). Imposto do selo de recibo is paid by guia (in triplicate, approved model) by the 10th of each month, at the Fazenda Pública treasury; this is the deadline in payment month (y, m). -/
def stampDutyDeadline (y m : Nat) : Date := ⟨y, m, 10⟩

/-- Source: DL 207/1995 [anexo] art. 201 (vigor 1900-01-01). The payment is valid if made by the day-10 deadline of the month, on a guia in three copies, and a duplicate is kept in the cartório archive. -/
def stampDutyPaymentOk (y m : Nat) (paid : Date) (guiaCopies : Nat) (duplicateArchived : Bool) : Bool :=
  onOrBefore paid (stampDutyDeadline y m) && guiaCopies == 3 && duplicateArchived

/-! ## Art. 203 -/

/-- The event that triggers a communication. -/
inductive CommTrigger
  /-- death of testator or donor, known by the Conservatória dos Registos Centrais -/
  | deathKnown
  /-- judicial decision, after it becomes final -/
  | judicialDecision

/-- Items present in a communication. -/
structure CommContent where
  deathDate : Bool
  civilRegistry : Bool
  instrumentDate : Bool
  processId : Bool
  dispositivePart : Bool
  decisionDate : Bool
  finalityDate : Bool

/-- Source: DL 207/1995 [anexo] art. 203 n.º 1 (vigor 2007-09-29). Required content: for a death, the date of death, the civil-registry office where it was registered and the date of the will or donation deed; for a judicial decision, the process, the dispositive part, the decision date and the date it became final. -/
def commContentOk : CommTrigger → CommContent → Bool
  | .deathKnown, c => c.deathDate && c.civilRegistry && c.instrumentDate
  | .judicialDecision, c => c.processId && c.dispositivePart && c.decisionDate && c.finalityDate

/-- Source: DL 207/1995 [anexo] art. 203 n.º 2 (vigor 2007-09-29). The communication is made electronically within 48 hours after the Conservatória dos Registos Centrais knows the fact, or after the decision becomes final (`triggerAt`). -/
def commInTime (electronic : Bool) (triggerAt sentAt : Hour) : Bool :=
  electronic && withinHours 48 triggerAt sentAt

/-! ## Art. 204 -/

/-- Kind of disposition. -/
inductive Disposition | forTheSoul | publicInterestCharge
  deriving DecidableEq, Repr

/-- Receiving entity. -/
inductive Recipient | diocesanOrdinary | municipalChamber
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 204 n.º 1 (vigor 1900-01-01). Certificates are sent only of wills and donation deeds containing dispositions for the soul or charges of public interest. -/
def mustSendCertificate (isWillOrDonation hasSoulDisposition hasPublicInterestCharge : Bool) : Bool :=
  isWillOrDonation && (hasSoulDisposition || hasPublicInterestCharge)

/-- Source: DL 207/1995 [anexo] art. 204 n.º 2 (vigor 1900-01-01). Dispositions for the soul go to the ordinário of the diocese of the place where the inheritance is opened; public-interest charges to the câmara municipal of the concelho. -/
def recipientOf : Disposition → Recipient
  | .forTheSoul => .diocesanOrdinary
  | .publicInterestCharge => .municipalChamber

/-- Source: DL 207/1995 [anexo] art. 204 n.º 3 (vigor 1900-01-01). The certificates are exempt from emolumentos and may be partial or narrative provided they contain all indications needed for their purpose (`hasAllNeededIndications` is a judgment input). -/
def certificateEmolument (partialOrNarrative hasAllNeededIndications : Bool) : Option Cents :=
  if partialOrNarrative && !hasAllNeededIndications then none else some 0

/-- Source: DL 207/1995 [anexo] art. 204 n.º 4 (vigor 1900-01-01). Certificates are sent by the 15th of the month following the one in which the death of the testator or donor was annotated. -/
def certificateDeadline (annotY annotM : Nat) : Date := monthlyDeadline annotY annotM 15

/-- Source: DL 207/1995 [anexo] art. 204 n.º 4 (vigor 1900-01-01). Sent on time if on or before that deadline. -/
def certificateOnTime (annotY annotM : Nat) (sent : Date) : Bool := onOrBefore sent (certificateDeadline annotY annotM)

/-- Source: DL 207/1995 [anexo] art. 204 n.º 5 (vigor 1900-01-01). Receiving entities must return a receipt by registered mail, unless the certificate was delivered under a protocol. -/
def receiptRequired (deliveredUnderProtocol : Bool) : Bool := !deliveredUnderProtocol

/-- Art. 204 n.º 4 and art. 186 n.º 1 share the day-15 deadline. -/
theorem certificate_deadline_is_report_deadline (y m : Nat) : certificateDeadline y m = reportDeadline y m := rfl

end Law.Acts.DL_207_1995.P002
