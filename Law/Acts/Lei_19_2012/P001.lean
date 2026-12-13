import Law.Common
import Law.Prazos.Counting

/-!
# Lei da Concorrência (Lei 19/2012), batch 001: AdC reports, complaints, procedural periods, notifications, searches and
# seizures, commitments, inquiry and instruction, trade secrets, evidence, interim measures, cross-border enforcement
# assistance, concentration concept, and merger-notification procedure

## Articles formalized (source: `Lei 19/2012 [corpo]`, consolidated text in `data/dre.sqlite3`)
Art. 5 (n.ºs 1-8), 6, 8, 14, 16, 18, 19, 20, 23, 24, 25, 29, 30, 31, 34, 35-C, 35-D, 36, 45, 47, 48, 51, 55.
(Art. 37 onwards, sanctions and leniency are in `Law/Concorrencia/Lei19_2012.lean`; nothing here is imported from it.)

## Modelling choices and readings
* Periods in "dias úteis" are plain counts; where a start/end day matters (art. 16 n.º 8-10, 45, 51, 55) the calendar is an
  arbitrary working-day predicate `c : Nat → Bool` over day numbers and the counting is `Law.Prazos.addC` / `next`
  ("the k-th working day after s", start excluded). Calendar-day periods are plain `Nat` additions on day numbers.
* Facts left to judgment ("fundamentadamente", "meramente dilatório", "irrelevantes", "gravidade", "motivo atendível") are
  `Bool` inputs.
* Art. 5 n.º 7: "decorridos 60 dias após a data da sua receção" is read as: tacit approval takes effect on day receção + 61;
  an express despacho counts only if it is given within the 60 days.
* Art. 16 n.º 8: the 7th-working-day presumption is applied only to the second part of n.º 2 (destination abroad); the
  first part of n.º 2 (branch in Portugal) falls under "os casos do n.º 1" (3rd working day).
* Art. 16 n.º 1: the "consentimento prévio" is required for e-mail and for SPNE; SPNE additionally needs the addressee's adhesion.
* Art. 14 n.º 3: the "máximo de 30 dias" is read as calendar days (the text says only "dias"); a request for more is read as
  capped at 30. Art. 55 n.º 1 "prazo razoável ... não inferior a 15 dias" is likewise read as calendar days.
* Art. 24 n.º 3 a)/b): "não prioritário" is an input; the articles are encoded as the text states them (a) is mandatory
  when there is a reasonable possibility, b) is allowed when there is none or the case is not a priority). The two overlap when there
  is a reasonable possibility but the case is not a priority (`art24_a_b_overlap`); this is resolved by the AdC's discretion
  to rank cases (art. 7), which this batch does not formalize, so it is recorded as a reading and not as a finding.
* Art. 29 n.º 6: "primeira parte da alínea a)" is read as the constatação of an infringement (not the second part, a
  practice declared justified under art. 10).
* Art. 36 n.º 4 c): "não exerçam os direitos de voto ... ou que apenas exerçam ..." is read as
  (no voting to determine competitive behaviour) or (voting only to prepare the disposal).
* Art. 45 n.º 2: an invitation to complete made after the 7 working days does not postpone the effect of the notification
  (the text is silent on that case).
* Art. 51 n.º 2: "pelo período de 20 dias úteis, iniciando-se ... e terminando no dia da comunicação": two readings,
  (A) the suspension never exceeds 20 working days, (B) it simply runs until the communication day. They differ when the
  communication comes later than the 20th working day (`art51_B_exceeds`).
* Art. 35-C n.ºs 1-3: the AdC is bound to execute (n.º 1) only where the requesting authority has certified the
  insufficiency of assets (n.º 2); otherwise it may (n.º 3). A request on a decision still open to ordinary appeal is not admissible (n.º 5).

## Findings
None. (The apparent overlap of art. 24 n.º 3 a) and b) is explained by the prioritisation discretion; see above.)

## Left out
Art. 5 n.ºs 1-4 (competence, statutes, financing, cooperation protocols) are only recorded as constants of the
organisation (`Art5.mayCelebrateProtocol`); art. 14 n.º 2 (criteria for fixing periods), art. 25 n.º 7 (guidelines),
art. 35-D n.º 5-7, 9, 14 (duty to cooperate, language, contact, payment in euros) are procedural duties without decidable condition and are
only captured where stated below; art. 30 n.º 1 and art. 31 n.ºs 2, 4 are encoded as the plain predicates they state.
-/

namespace Law.Acts.Lei_19_2012.P001

open Law
open Law.Prazos (addC next addMonths)

/-- Working-day calendar: `c d = true` iff day number `d` is a working day. -/
abbrev Cal := Nat → Bool

/-- Number of working days in the closed interval `[a, b]` (zero if `b < a`). -/
def countWD (c : Cal) (a b : Nat) : Nat := ((List.range (b + 1 - a)).filter (fun k => c (a + k))).length

theorem countWD_le (c : Cal) (a b : Nat) : countWD c a b ≤ b + 1 - a := by
  unfold countWD
  have h := List.length_filter_le (fun k => c (a + k)) (List.range (b + 1 - a))
  simpa using h

/-! ## Art. 5 — Autoridade da Concorrência -/

namespace Art5

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 1 (vigor 2022-09-16). The AdC ensures compliance with the competition rules, with
sanctioning, supervisory and regulatory powers (the three kinds of power the text lists). -/
inductive Power | sancionatorio | supervisao | regulamentacao
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 1 (vigor 2022-09-16). The powers of the AdC are exactly these three kinds. -/
def adcHasPower : Power → Bool := fun _ => true

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 2 (vigor 2022-09-16). The statutes are approved by decree-law (instrument kind). -/
inductive Instrument | decretoLei | lei | portaria | other
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 2 (vigor 2022-09-16). The statutes of the AdC are valid only if approved by decreto-lei. -/
def statutesApprovalValid : Instrument → Bool
  | .decretoLei => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 3 (vigor 2022-09-16). Financing comes from the sectoral regulators' contributions and from
fees charged (amounts "a definir nos estatutos"): the funding is the sum of the two streams. -/
def funding (prestacoesReguladores taxas : Nat) : Nat := prestacoesReguladores + taxas

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 4 (vigor 2022-09-16). Sectoral regulators and the AdC cooperate and "podendo" conclude
bilateral or multilateral protocols; the protocol is optional (a protocol exists only if both sides conclude it). -/
def mayCelebrateProtocol (parties : Nat) : Bool := 2 ≤ parties

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 5 (vigor 2022-09-16). Each year the AdC must prepare the activity report and annual accounts
for the previous calendar year: the year covered by the document submitted in year `y`. -/
def yearCovered (submissionYear : Nat) : Nat := submissionYear - 1

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 6 (vigor 2022-09-16). Last day for remitting the report to Government and Assembly:
30 April of the submission year. -/
def remitDeadline (submissionYear : Nat) : Date := ⟨submissionYear, 4, 30⟩

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 6 (vigor 2022-09-16). The remittance is valid and on time iff the board has approved the
documents, the fiscal único has given his opinion, and the sending date is on or before 30 April. -/
def remittanceOk (submissionYear : Nat) (approvedByCouncil withFiscalUnicoOpinion : Bool) (sent : Date) : Bool :=
  approvedByCouncil && withFiscalUnicoOpinion && sent.key ≤ (remitDeadline submissionYear).key

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 7 (vigor 2022-09-16). Day on which the report, balance and accounts count as approved:
the express despacho of the finance and economy members of Government if given within 60 days of receipt, otherwise tacit
approval after the 60 days have elapsed (read as receipt day + 61). -/
def approvalDay (received : Nat) (despacho : Option Nat) : Nat :=
  match despacho with
  | some d => if d ≤ received + 60 then d else received + 61
  | none => received + 61

/-- Source: Lei 19/2012 [corpo] art. 5 n.º 8 (vigor 2022-09-16). Last day for publication in the Diário da República and on the AdC site:
30 days after approval, express or tacit. -/
def publicationDeadline (received : Nat) (despacho : Option Nat) : Nat := approvalDay received despacho + 30

/-- Approval never takes later than receipt + 61 (the tacit date). -/
theorem approvalDay_le (received : Nat) (despacho : Option Nat) : approvalDay received despacho ≤ received + 61 := by
  unfold approvalDay
  cases despacho with
  | none => simp
  | some d => simp only; split <;> omega

/-- Publication is due at the latest 91 days after receipt, whatever the Government does. -/
theorem publicationDeadline_le (received : Nat) (despacho : Option Nat) :
    publicationDeadline received despacho ≤ received + 91 := by
  unfold publicationDeadline; have := approvalDay_le received despacho; omega

/-- An express despacho received after the 60 days is ignored: tacit approval has already happened. -/
theorem late_despacho_ignored (received d : Nat) (h : received + 60 < d) :
    approvalDay received (some d) = approvalDay received none := by
  unfold approvalDay; simp only; rw [if_neg (by omega)]

end Art5

/-! ## Art. 6 — Escrutínio pela Assembleia da República -/

namespace Art6

/-- Source: Lei 19/2012 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The Assembly holds at least one plenary debate on competition policy
in every legislative session. -/
def debateRequirementMet (debatesInSession : Nat) : Bool := 1 ≤ debatesInSession

/-- Source: Lei 19/2012 [corpo] art. 6 n.º 2 a) (vigor 1900-01-01). The hearing on the activity report must take place within the 30
days following its receipt: last day. -/
def hearingDeadline (reportReceived : Nat) : Nat := reportReceived + 30

/-- Source: Lei 19/2012 [corpo] art. 6 n.º 2 a) (vigor 1900-01-01). The hearing is on time iff held on or before the deadline. -/
def hearingOnTime (reportReceived held : Nat) : Bool := held ≤ hearingDeadline reportReceived

/-- Source: Lei 19/2012 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The members of the AdC board must appear before the committee for
the report hearing (a) and whenever asked to give information (b). -/
def mustAppear (reportHearing requestedForInformation : Bool) : Bool := reportHearing || requestedForInformation

end Art6

/-! ## Art. 8 — Processamento de denúncias -/

namespace Art8

/-- Outcome of a complaint. -/
inductive Outcome | opened | withoutMerit | withdrawn | reassessed
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 8 n.º 1 (vigor 2022-09-16). Every complaint is registered; a contra-ordenação or supervision
proceeding is opened if the elements in the complaint so determine. -/
def opensProceeding (elementsDetermineOpening : Bool) : Bool := elementsDetermineOpening

/-- Source: Lei 19/2012 [corpo] art. 8 n.º 2 (vigor 2022-09-16). The period the AdC gives the complainant to submit written
observations must be at least 10 working days. -/
def observationPeriodValid (workingDays : Nat) : Bool := 10 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 8 n.º 3 (vigor 2022-09-16). Observations received after the period need not be considered. -/
def mustConsider (receivedWithinPeriod : Bool) : Bool := receivedWithinPeriod

/-- Source: Lei 19/2012 [corpo] art. 8 n.ºs 4, 5, 7 (vigor 2022-09-16). Fate of a complaint the AdC thinks has no sufficient grounds:
withdrawn if the author withdraws at any time (n.º 7) or does not observe within the period (n.º 5); otherwise, if the
observations do not change the assessment, declared without relevant merit / not a priority by express decision (n.º 4). -/
def afterNotice (authorWithdraws submittedInTime assessmentChanged : Bool) : Outcome :=
  if authorWithdraws then .withdrawn
  else if !submittedInTime then .withdrawn
  else if assessmentChanged then .reassessed
  else .withoutMerit

/-- Source: Lei 19/2012 [corpo] art. 8 n.º 4 (vigor 2022-09-16). Only the express decision declaring the complaint without merit is
open to contentious challenge before the Tribunal da Concorrência, Regulação e Supervisão (as ação administrativa, arts. 91-93). -/
def challengeable : Outcome → Bool
  | .withoutMerit => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 8 n.º 6 (vigor 2022-09-16). The AdC rejects the complaints that do not give rise to a proceeding. -/
def rejected : Outcome → Bool
  | .withoutMerit => true
  | .withdrawn => true
  | _ => false

/-- Silence of the complainant always ends in withdrawal (when the author does not otherwise withdraw nor submit in time). -/
theorem silence_withdraws (changed : Bool) : afterNotice false false changed = .withdrawn := by
  simp [afterNotice]

/-- A withdrawal can never be challenged: only the merit decision can. -/
theorem withdrawn_not_challengeable : challengeable .withdrawn = false := rfl

/-- Withdrawal at any time wins over every other branch. -/
theorem withdraw_dominates (s c : Bool) : afterNotice true s c = .withdrawn := by simp [afterNotice]

end Art8

/-! ## Art. 14 — Regras gerais sobre prazos -/

namespace Art14

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 1 (vigor 2022-09-16). Absent a special provision, the period to request an act, raise
nullities, incidents or exercise other procedural powers is 10 working days. -/
def defaultPeriod : Nat := 10

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 1 (vigor 2022-09-16). The period in working days: the special one when the law provides one,
otherwise 10. -/
def period (special : Option Nat) : Nat := special.getD defaultPeriod

/-- A request for extension. -/
structure Extension where
  /-- Extensions already granted for this period. -/
  priorExtensions : Nat
  /-- The request was filed before the period ended. -/
  filedBeforeEnd : Bool
  /-- The request states sufficient grounds (judgment). -/
  sufficientlyReasoned : Bool
  /-- The AdC finds, with reasons, a merely dilatory intent (judgment). -/
  dilatory : Bool
  /-- Days requested. -/
  requestedDays : Nat

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 4 (vigor 2022-09-16). The AdC must refuse the extension when the request is merely
dilatory or is insufficiently reasoned. -/
def mustRefuse (r : Extension) : Bool := r.dilatory || !r.sufficientlyReasoned

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 3 (vigor 2022-09-16). A period, legal or fixed by the AdC, may be extended once, for at most 30
days, on a reasoned request made before it ends. -/
def mayGrant (r : Extension) : Bool := r.priorExtensions == 0 && r.filedBeforeEnd && !mustRefuse r

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 3 (vigor 2022-09-16). Days added by the extension: the request, capped at 30, if grantable. -/
def grantedDays (r : Extension) : Nat := if mayGrant r then min r.requestedDays 30 else 0

/-- Source: Lei 19/2012 [corpo] art. 14 n.º 5 (vigor 2022-09-16). The refusal decision of n.º 4 cannot be appealed. -/
def refusalAppealable : Bool := false

theorem grantedDays_le (r : Extension) : grantedDays r ≤ 30 := by
  unfold grantedDays; split <;> omega

/-- A second extension is never granted. -/
theorem no_second_extension (r : Extension) (h : 0 < r.priorExtensions) : grantedDays r = 0 := by
  unfold grantedDays mayGrant
  have : (r.priorExtensions == 0) = false := by simp; omega
  simp [this]

/-- A dilatory request is never granted, however well reasoned. -/
theorem dilatory_refused (r : Extension) (h : r.dilatory = true) : grantedDays r = 0 := by
  unfold grantedDays mayGrant mustRefuse; simp [h]

/-- After an extension the new deadline is at most 30 days later. -/
def newDeadline (oldEnd : Nat) (r : Extension) : Nat := oldEnd + grantedDays r

theorem newDeadline_le (oldEnd : Nat) (r : Extension) : newDeadline oldEnd r ≤ oldEnd + 30 := by
  unfold newDeadline; have := grantedDays_le r; omega

end Art14

/-! ## Art. 16 — Notificações -/

namespace Art16

/-- Channels of notification. -/
inductive Channel | registeredLetter | personal | email | spne
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 1 (vigor 2022-09-16). Registered letter to the seat/domicile or personal service are always
allowed; e-mail needs the addressee's prior consent; SPNE additionally needs his adhesion to the service (DL 93/2017). -/
def channelAllowed (ch : Channel) (priorConsent spneAdhesion : Bool) : Bool :=
  match ch with
  | .registeredLetter => true
  | .personal => true
  | .email => priorConsent
  | .spne => priorConsent && spneAdhesion

/-- Where the notification is carried out. -/
inductive Place | seatOrDomicile | branchInPT | headOfficeAbroad
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 2 (vigor 2022-09-16). Without seat or domicile in Portugal, notification is made at the branch,
agency or representation in Portugal or, failing those, at the statutory seat or domicile abroad. -/
def place (seatOrDomicileInPT hasBranchInPT : Bool) : Place :=
  if seatOrDomicileInPT then .seatOrDomicile else if hasBranchInPT then .branchInPT else .headOfficeAbroad

/-- Documents for which art. 16 n.º 3 allows asking another Member State's body to notify. -/
inductive ForeignDoc | notaIlicitude | decisaoFinal | outrosAtos | outrosDocumentos
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 3 (vigor 2022-09-16). The AdC may ask the competent body of another EU Member State to
notify when the document belongs to a proceeding applying arts. 9 and 11 together with arts. 101 or 102 TFEU (a-d); for c) only
other procedural acts "que devam ser notificados nos termos da lei". -/
def mayRequestForeignNotification (otherMemberState tfueProceeding legallyToBeNotified : Bool) (d : ForeignDoc) : Bool :=
  otherMemberState && tfueProceeding && (match d with | .outrosAtos => legallyToBeNotified | _ => true)

/-- Acts of the proceeding. -/
inductive Act | medidaCautelar | notaIlicitude | decisaoFinal | atoPessoal | outro
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 4 (vigor 2022-09-16). Notifications of interim measure, nota de ilicitude, final decision,
or relating to a personal act go always to the legal representative (or to the natural persons of art. 73 n.º 9). -/
def toLegalRepresentative : Act → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 5 (vigor 2022-09-16). If the addressee of an n.º 4 notification is not found or refuses to
receive it, he is notified by notice in one of the major national newspapers with a summary of the charge. -/
def notifiedByNewspaper (act : Act) (notFound refuses : Bool) : Bool :=
  toLegalRepresentative act && (notFound || refuses)

/-- Recipients of a notification. -/
inductive Recipient | legalRepresentative | addressee | lawyer
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 16 n.ºs 4, 6 (vigor 2022-09-16). Recipients: the legal representative for n.º 4 acts, the addressee
otherwise; and in every case also the lawyer or defender when constituted or appointed. -/
def recipients (act : Act) (hasLawyer : Bool) : List Recipient :=
  (if toLegalRepresentative act then [Recipient.legalRepresentative] else [Recipient.addressee]) ++
  (if hasLawyer then [Recipient.lawyer] else [])

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 8 (vigor 2022-09-16). A postal notification is presumed made on the 3rd working day after
registration, or on the 7th for a destination abroad (second part of n.º 2). -/
def presumedPostal (c : Cal) (registered : Nat) (p : Place) : Nat :=
  addC c registered (if p == .headOfficeAbroad then 7 else 3)

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 9 (vigor 2022-09-16). An electronic notification is presumed made on the 3rd working day after
sending, unless made through SPNE, in which case art. 8 DL 93/2017 applies (its date is the input `spneDate`). -/
def presumedElectronic (c : Cal) (sent : Nat) (viaSpne : Bool) (spneDate : Nat) : Nat :=
  if viaSpne then spneDate else addC c sent 3

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 10 (vigor 2022-09-16). With several notifications (n.º 6), the period for the later
procedural act starts on the working day after the date of the last notification. -/
def periodStart (c : Cal) (notificationDates : List Nat) : Nat := next c (notificationDates.foldl max 0)

/-- Source: Lei 19/2012 [corpo] art. 16 n.º 11 (vigor 2022-09-16). The absence of the representative (or natural person) at an act to
which he was duly notified does not prevent the contra-ordenação proceeding from continuing. -/
def mayProceed (dulyNotified absent : Bool) : Bool := dulyNotified || (absent && false)

theorem postal_abroad_later (c : Cal) (r : Nat) : presumedPostal c r .seatOrDomicile ≤ presumedPostal c r .headOfficeAbroad := by
  unfold presumedPostal
  simp only [beq_iff_eq, reduceCtorEq, if_false, if_true]
  exact Law.Prazos.addC_mono_k c r (by omega)

/-- The presumed delivery is at least 3 days after registration, whatever the calendar. -/
theorem postal_ge (c : Cal) (r : Nat) (p : Place) : r + 3 ≤ presumedPostal c r p := by
  unfold presumedPostal
  have h3 := Law.Prazos.addC_ge c r 3
  have h7 := Law.Prazos.addC_ge c r 7
  split <;> omega

/-- The later period always starts strictly after the last notification. -/
theorem periodStart_gt (c : Cal) (a b : Nat) : b < periodStart c [a, b] ∨ a < periodStart c [a, b] := by
  left
  unfold periodStart
  have := Law.Prazos.next_gt c (max (max 0 a) b)
  simp only [List.foldl]
  omega

/-- Absence is irrelevant: the process continues whenever the notification was duly made. -/
theorem absence_irrelevant (n a : Bool) : mayProceed n a = n := by
  unfold mayProceed; simp

end Art16

/-! ## Art. 18 — Poderes de busca, exame, recolha e apreensão -/

namespace Art18

/-- The powers of art. 18 n.º 1 a)-g). -/
inductive Diligence
  | access | inspect | copy | seal | explanations | question | collaboration
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 2 (vigor 2022-09-16). Diligences a) to d) (access, inspection, copies, sealing) depend on
authorization of the competent judicial authority. -/
def needsJudicialAuth : Diligence → Bool
  | .access | .inspect | .copy | .seal => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 5 (vigor 2022-09-16). AdC staff carrying out diligences a) to f) must carry a credential
stating the purpose and, where applicable, the judicial order. -/
def needsCredential : Diligence → Bool
  | .collaboration => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 11 (vigor 2022-09-16). A record (auto) notified to the company is drawn up for diligences
a) to d) and f). -/
def needsAuto : Diligence → Bool
  | .explanations | .collaboration => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 3 (vigor 2022-09-16). The judicial order must be given within 48 hours of the reasoned request. -/
def orderOnTime (hoursTaken : Nat) : Bool := hoursTaken ≤ 48

/-- Judicial authorities that can refuse. -/
inductive Authority | ministerioPublico | juizInstrucao
  deriving DecidableEq, Repr

/-- Remedy against a refusal. -/
inductive Remedy | reclamacaoSuperior | recursoRelacao
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 4 (vigor 2022-09-16). Against refusal by the Ministério Público: reclamação to the immediate
hierarchical superior; against refusal by the juiz de instrução: appeal to the Relação, which decides finally. -/
def remedy : Authority → Remedy
  | .ministerioPublico => .reclamacaoSuperior
  | .juizInstrucao => .recursoRelacao

/-- Whom the credential/order is notified to. -/
inductive Mode | legalRepresentative | presentWorker | affixed
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 18 n.ºs 6, 8 (vigor 2022-09-16). Notification is made to the legal representative, in his absence to any
employee present; if neither is at the premises or the notification is refused, by affixing a copy in a visible place. -/
def noticeMode (repPresent workerPresent refused : Bool) : Mode :=
  if refused then .affixed
  else if repPresent then .legalRepresentative
  else if workerPresent then .presentWorker
  else .affixed

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 9 (vigor 2022-09-16). The company must submit to the authorized diligences (those needing
authorization only if it was given). -/
def mustSubmit (d : Diligence) (authorized : Bool) : Bool := !needsJudicialAuth d || authorized

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 9 (vigor 2022-09-16). The AdC may obtain police assistance, including preparatory or
preventive, when the company opposes an authorized diligence. -/
def mayUsePolice (d : Diligence) (authorized opposes : Bool) : Bool := mustSubmit d authorized && opposes

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 10 (vigor 2022-09-16). When the AdC continues copying at its own or other premises it must
notify the company of the seizure record, with a copy of the data collected, and return the objects seized. -/
def mustNotifySeizureRecord (continuedElsewhere : Bool) : Bool := continuedElsewhere

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 7 (vigor 2022-09-16). The AdC may be accompanied by police, the persons of art. 35-A and other
accompanying persons authorized or appointed by it. -/
def mayAccompany (isPolice isArt35A authorizedOrAppointed : Bool) : Bool := isPolice || isArt35A || authorizedOrAppointed

/-- Source: Lei 19/2012 [corpo] art. 18 n.º 1 (vigor 2022-09-16). The listed powers belong to the AdC when exercising sanctioning powers
(not supervision): the powers are available only then. -/
def powerAvailable (sanctioning : Bool) (_d : Diligence) : Bool := sanctioning

/-- Questioning (f) and asking for explanations (e) need no judicial authorization. -/
theorem questioning_free : needsJudicialAuth .question = false ∧ needsJudicialAuth .explanations = false := ⟨rfl, rfl⟩

/-- Exactly the four intrusive diligences need authorization; the credential is wanted for everything but g). -/
theorem auth_implies_credential (d : Diligence) (h : needsJudicialAuth d = true) : needsCredential d = true := by
  cases d <;> simp_all [needsJudicialAuth, needsCredential]

/-- Authorization-requiring diligences always get an auto (n.º 11). -/
theorem auth_implies_auto (d : Diligence) (h : needsJudicialAuth d = true) : needsAuto d = true := by
  cases d <;> simp_all [needsJudicialAuth, needsAuto]

/-- Without authorization, an intrusive diligence cannot be imposed on the company. -/
theorem no_submit_without_auth (d : Diligence) (h : needsJudicialAuth d = true) : mustSubmit d false = false := by
  simp [mustSubmit, h]

end Art18

/-! ## Art. 19 — Busca domiciliária -/

namespace Art19

/-- Kind of place searched. -/
inductive Place | home | lawyerOffice | doctorOffice | rocOffice | other
  deriving DecidableEq, Repr

/-- A home-search order and its execution. -/
structure Search where
  /-- Fundada suspeita that evidence is at the home of partners, board members or employees (judgment). -/
  wellFoundedSuspicion : Bool
  /-- Serious violation of arts. 9, 11, 12 or 101/102 TFEU. -/
  seriousInfringement : Bool
  /-- The warrant is requested by the AdC. -/
  requestedByAdc : Bool
  /-- Authorized by order of the juiz de instrução. -/
  orderedByJudge : Bool
  /-- Hours the judge took to decide. -/
  hoursToDecide : Nat
  /-- The order identifies object and purpose, start date and the possibility of judicial challenge. -/
  orderContentComplete : Bool
  /-- Place. -/
  place : Place
  /-- The place is an inhabited house or a closed dependency of one. -/
  inhabited : Bool
  /-- Start of the search, minutes after midnight. -/
  startMin : Nat
  /-- End of the search, minutes after midnight. -/
  endMin : Nat
  /-- The juiz de instrução is present. -/
  judgePresent : Bool
  /-- The judge warned the Ordem previously (for lawyer, doctor, ROC offices). -/
  orderWarned : Bool

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 1 (vigor 2022-09-16). A home search without notice requires well-founded suspicion of evidence of a
serious violation, and authorization by order of the juiz de instrução on the AdC's request. -/
def authorizable (s : Search) : Bool :=
  s.wellFoundedSuspicion && s.seriousInfringement && s.requestedByAdc && s.orderedByJudge

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 4 (vigor 2022-09-16). The order must be issued within 48 hours and identify object, purpose,
start date and the possibility of judicial challenge. -/
def orderValid (s : Search) : Bool := s.hoursToDecide ≤ 48 && s.orderContentComplete

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 6 (vigor 2022-09-16). Search in an inhabited house or closed dependency: between 07:00 and 21:00,
on pain of nullity. -/
def hoursOk (s : Search) : Bool := !s.inhabited || (7 * 60 ≤ s.startMin && s.startMin ≤ s.endMin && s.endMin ≤ 21 * 60)

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 7 (vigor 2022-09-16). A search of a lawyer's, doctor's or ROC's office must be carried out
in the presence of the juiz de instrução, who warns the Ordem beforehand, on pain of nullity. -/
def professionalGuaranteesOk (s : Search) : Bool :=
  match s.place with
  | .lawyerOffice | .doctorOffice | .rocOffice => s.judgePresent && s.orderWarned
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 19 n.ºs 1, 4, 6, 7, 8 (vigor 2022-09-16). The search is lawful (not null) iff authorized, ordered validly,
within hours and with the professional guarantees. -/
def lawful (s : Search) : Bool := authorizable s && orderValid s && hoursOk s && professionalGuaranteesOk s

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 5 (vigor 2022-09-16). Of art. 18 the home search borrows diligences a), b), c) and g) of n.º 1
(and n.ºs 4-9, 11): sealing, explanations and questioning are not available. -/
def borrowsFromArt18 : Art18.Diligence → Bool
  | .access | .inspect | .copy | .collaboration => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 2 (vigor 2022-09-16). The request must state gravity, relevance of the evidence sought,
participation of the undertaking and reasonableness of the suspicion: all four are required. -/
def requestComplete (gravity relevance participation reasonableSuspicion : Bool) : Bool :=
  gravity && relevance && participation && reasonableSuspicion

/-- Source: Lei 19/2012 [corpo] art. 19 n.º 3 (vigor 2022-09-16). The judge may order the AdC to supply the information needed to
control proportionality: only the judge, never the AdC, is the one who may require it. -/
def judgeMayRequireInfo (actorIsJudge : Bool) : Bool := actorIsJudge

/-- A search outside the 07:00-21:00 window of an inhabited house is never lawful. -/
theorem night_search_unlawful (s : Search) (hi : s.inhabited = true) (h : s.endMin > 21 * 60) : lawful s = false := by
  unfold lawful hoursOk
  simp [hi]
  intros
  omega

/-- A search of a lawyer's office without the judge present is never lawful. -/
theorem lawyer_needs_judge (s : Search) (hp : s.place = .lawyerOffice) (h : s.judgePresent = false) : lawful s = false := by
  unfold lawful professionalGuaranteesOk
  simp [hp, h]

/-- Sealing and questioning are not available in a home search by n.º 5. -/
theorem no_seal_at_home : borrowsFromArt18 .seal = false ∧ borrowsFromArt18 .question = false := ⟨rfl, rfl⟩

end Art19

/-! ## Art. 20 — Apreensão -/

namespace Art20

/-- A seizure by the AdC. -/
structure Seizure where
  /-- Previously authorized or ordered by the judicial authority (n.º 1). -/
  priorAuthorization : Bool
  /-- Made during a search. -/
  duringSearch : Bool
  /-- Urgency or danger in delay. -/
  urgent : Bool
  /-- Hours until validation by the judicial authority (none if not validated). -/
  validatedAfterHours : Option Nat

/-- Source: Lei 19/2012 [corpo] art. 20 n.ºs 1-3 (vigor 1900-01-01). The AdC may seize during searches or in case of urgency; a seizure not
previously authorized or ordered must be validated by the judicial authority within 72 hours. -/
def lawful (s : Seizure) : Bool :=
  s.priorAuthorization ||
  ((s.duringSearch || s.urgent) && (match s.validatedAfterHours with | some h => h ≤ 72 | none => false))

/-- Source: Lei 19/2012 [corpo] art. 20 n.ºs 4, 5 (vigor 1900-01-01). In a lawyer's or doctor's office, documents covered by professional
(medical) secrecy cannot be seized, on pain of nullity, unless they are themselves the object or an element of the infringement. -/
def professionalSeizureAllowed (inLawyerOrDoctorOffice coveredBySecret objectOrElementOfInfringement : Bool) : Bool :=
  !(inLawyerOrDoctorOffice && coveredBySecret) || objectOrElementOfInfringement

/-- Source: Lei 19/2012 [corpo] art. 20 n.ºs 4 (vigor 1900-01-01). A seizure in a lawyer's or doctor's office must respect the
safeguards of art. 19 n.ºs 7 and 8: judge present and the Ordem warned. -/
def officeSeizureGuaranteesOk (judgePresent orderWarned : Bool) : Bool := judgePresent && orderWarned

/-- Source: Lei 19/2012 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Seizure at banks of documents under bank secrecy is carried out by the
juiz de instrução when he has well-founded reasons to believe they relate to an infringement and are of great interest for
the truth or evidence, even if they do not belong to the visado (so ownership is not a parameter). -/
def bankSeizureOrderable (relatedToInfringement greatInterest : Bool) : Bool := relatedToInfringement && greatInterest

/-- Persons who may help with the examination of bank records. -/
inductive Helper | police | adcTechnician | other
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 20 n.ºs 7, 8 (vigor 1900-01-01). The judge examines the bank documentation personally, assisted when
necessary by police and qualified AdC technicians, all of whom are bound by secrecy on what has no interest for the proof. -/
def mayAssistExamination : Helper → Bool
  | .other => false
  | _ => true

/-- Source: Lei 19/2012 [corpo] art. 20 n.º 8 (vigor 1900-01-01). Examination is valid only if made personally by the judge. -/
def examinationValid (byJudgePersonally : Bool) : Bool := byJudgePersonally

/-- A seizure validated after more than 72 hours is not lawful unless previously authorized. -/
theorem late_validation_unlawful (s : Seizure) (hp : s.priorAuthorization = false) (h : 72 < (s.validatedAfterHours.getD 0)) :
    lawful s = false := by
  unfold lawful
  rcases s with ⟨a, b, c, v⟩
  cases v <;> simp_all

/-- Privileged documents may be seized in a lawyer's office only if they are the object or element of the infringement. -/
theorem privileged_only_if_object (x : Bool) (h : professionalSeizureAllowed true true x = true) : x = true := by
  simpa [professionalSeizureAllowed] using h

end Art20

/-! ## Art. 23 — Decisão de imposição de condições no inquérito -/

namespace Art23

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The AdC may accept commitments proposed by the visado when suitable to eliminate the
competitive effects of the practice, ending the proceeding by imposing conditions. -/
def mayAcceptCommitments (proposedByVisado suitableToEliminateEffects : Bool) : Bool := proposedByVisado && suitableToEliminateEffects

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Either side may break off the talks at any time and the proceeding then continues.
Result: the proceeding continues unless a decision with conditions has been adopted. -/
def proceedingContinues (talksBroken decisionAdopted : Bool) : Bool := talksBroken || !decisionAdopted

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Before a decision, the AdC publishes a summary on its site and in two major newspapers
at the company's expense and sets at least 20 working days for third-party observations. -/
def consultationValid (onWebsite twoNewspapers : Bool) (workingDays : Nat) : Bool := onWebsite && twoNewspapers && 20 ≤ workingDays

/-- Contents of the decision, n.º 5. -/
structure Content where
  identifiesVisado : Bool
  factsImputed : Bool
  inquiryObject : Bool
  objections : Bool
  conditions : Bool
  obligations : Bool
  /-- There are applicable deadlines for conditions and obligations. -/
  deadlinesApply : Bool
  deadlinesStated : Bool
  monitoringMode : Bool

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 5 (vigor 1900-01-01). The decision must identify the visado, the facts, the object, the objections, the
conditions, the obligations, the deadlines (if any apply) and the monitoring mode. -/
def contentComplete (c : Content) : Bool :=
  c.identifiesVisado && c.factsImputed && c.inquiryObject && c.objections && c.conditions && c.obligations &&
  (!c.deadlinesApply || c.deadlinesStated) && c.monitoringMode

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 6 (vigor 1900-01-01). Acceptance of commitments does not conclude that there is an infringement
but makes compliance binding on the addressees. -/
def concludesInfringement : Bool := false

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 6 (vigor 1900-01-01). Whether the commitments are binding: after an adopted decision. -/
def bindsAddressees (decisionAdopted : Bool) : Bool := decisionAdopted

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 7 (vigor 1900-01-01). The AdC may reopen a proceeding ended with conditions when the facts changed
substantially, the conditions are not complied with, or the decision relied on false, inexact or incomplete information
(without prejudice to sanctions). -/
def mayReopen (substantialChange conditionsBreached falseInformation : Bool) : Bool :=
  substantialChange || conditionsBreached || falseInformation

/-- Source: Lei 19/2012 [corpo] art. 23 n.º 8 (vigor 1900-01-01). The AdC is competent to monitor compliance; the visado is not. -/
def monitorsCompliance (isAdc : Bool) : Bool := isAdc

theorem no_reopen_without_ground : mayReopen false false false = false := rfl

/-- Breach of conditions alone is enough to reopen. -/
theorem breach_reopens (a c : Bool) : mayReopen a true c = true := by simp [mayReopen]

/-- Breaking off the talks always leaves the proceeding alive. -/
theorem break_off_continues (d : Bool) : proceedingContinues true d = true := by simp [proceedingContinues]

end Art23

/-! ## Art. 24 — Decisão do inquérito -/

namespace Art24

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 1 (vigor 1900-01-01). The inquiry should if possible be closed within 18 months of the decision to open the
proceeding: the target date. -/
def inquiryTarget (opened : Date) : Date := addMonths opened 18

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 2 (vigor 1900-01-01). If the deadline cannot be met, the board must inform the visado of that and of the
time needed. -/
def mustInformVisado (canMeetDeadline : Bool) : Bool := !canMeetDeadline

/-- Decisions at the end of the inquiry. -/
inductive Decision | instrucao | arquivamento | transacao | compromissos
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Decision options a)-d): start the instruction (reasonable possibility of an infringement
decision), archive (no grounds, e.g. non-priority or no reasonable possibility), settlement, or commitments under art. 23. -/
def allowed (d : Decision) (reasonablePossibility priority otherNoGrounds infringementFoundBySettlement commitmentsAccepted : Bool) : Bool :=
  match d with
  | .instrucao => reasonablePossibility
  | .arquivamento => !reasonablePossibility || !priority || otherNoGrounds
  | .transacao => infringementFoundBySettlement
  | .compromissos => commitmentsAccepted

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 4 (vigor 1900-01-01). When the inquiry came from a complaint and the AdC finds no grounds to proceed, it informs the
complainant of the reasons and sets a reasonable period of at least 10 working days for written observations. -/
def complainantPeriodValid (cameFromComplaint : Bool) (workingDays : Nat) : Bool := !cameFromComplaint || 10 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 5 (vigor 1900-01-01). If the complainant observes in time and the observations do not reveal sufficient grounds, the file is
archived by express decision, challengeable before the TCRS. `none`: case the text does not regulate (no observations). -/
def archivedByExpressDecision (observedInTime observationsRevealGrounds : Bool) : Option Bool :=
  if observedInTime then some (!observationsRevealGrounds) else none

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 6 (vigor 1900-01-01). Archiving decisions and decisions imposing conditions and commitments are notified to the visado
and, if there is one, to the complainant: number of notifications. -/
def notificationsCount (hasComplainant : Bool) : Nat := if hasComplainant then 2 else 1

/-- Source: Lei 19/2012 [corpo] art. 24 n.º 7 (vigor 1900-01-01). When arts. 101 and 102 TFEU are being investigated, the AdC informs the European Commission of
decisions b), c) and d) of n.º 3 (not of the opening of the instruction). -/
def informCommission (d : Decision) (tfue : Bool) : Bool :=
  tfue && (match d with | .instrucao => false | _ => true)

/-- The instruction (a) and the archive (b) are both permitted when there is a reasonable possibility but the case is not a priority. -/
theorem art24_a_b_overlap (o s c : Bool) :
    allowed .instrucao true false o s c = true ∧ allowed .arquivamento true false o s c = true := by
  simp [allowed]

/-- A case with a reasonable possibility and priority cannot be archived on the stated grounds alone. -/
theorem priority_possible_not_archived (s c : Bool) : allowed .arquivamento true true false s c = false := by
  simp [allowed]

theorem commission_not_told_of_instruction (t : Bool) : informCommission .instrucao t = false := by
  simp [informCommission]

end Art24

/-! ## Art. 25 — Instrução do processo -/

namespace Art25

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 1 (vigor 1900-01-01). With the nota de ilicitude the AdC gives the visado a reasonable period of at least 30 working days to respond in writing
and request further evidence. -/
def responsePeriodValid (workingDays : Nat) : Bool := 30 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 2 (vigor 1900-01-01). In the written response the visado may ask for it to be complemented by an oral hearing. -/
def oralHearingMayBeRequested (respondedInWriting : Bool) : Bool := respondedInWriting

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 3 (vigor 1900-01-01). The AdC may refuse, by reasoned decision, further evidence manifestly irrelevant or with a dilatory purpose. -/
def mayRefuseEvidence (manifestlyIrrelevant dilatory reasoned : Bool) : Bool := (manifestlyIrrelevant || dilatory) && reasoned

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 4 (vigor 1900-01-01). The AdC may carry out complementary evidence (n.º 1 of art. 17-A, n.º 1 of art. 18) even after the response and the oral hearing. -/
def complementaryEvidenceAllowed (_afterResponse _afterHearing : Bool) : Bool := true

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 5 (vigor 1900-01-01). The visado is notified of the added evidence and given a reasonable period of at least 10 working days to respond. -/
def addedEvidencePeriodValid (workingDays : Nat) : Bool := 10 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 6 (vigor 1900-01-01). If the new evidence substantially changes the facts or their legal qualification, the AdC issues a new nota de ilicitude
(restarting the n.º 1 and n.º 2 rights). -/
def newNotaRequired (factsChangedSubstantially qualificationChanged : Bool) : Bool := factsChangedSubstantially || qualificationChanged

/-- Source: Lei 19/2012 [corpo] art. 25 n.º 7 (vigor 1900-01-01). The AdC adopts guidelines on the investigation and procedure, including access to the file and confidentiality
(a regulatory power, not a condition). -/
def guidelinesAreRegulatory : Bool := true

/-- The response period of art. 25 n.º 1 is three times as long as the 10-working-day default of art. 14 n.º 1. -/
theorem response_triple_default : 30 = 3 * Art14.defaultPeriod := rfl

/-- A response period valid under n.º 1 is also valid for the n.º 5 period. -/
theorem n1_period_enough_for_n5 (d : Nat) (h : responsePeriodValid d = true) : addedEvidencePeriodValid d = true := by
  simp [responsePeriodValid, addedEvidencePeriodValid] at *; omega

end Art25

/-! ## Art. 29 — Conclusão da instrução -/

namespace Art29

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 1 (vigor 1900-01-01). The instruction should if possible end within 12 months of the notification of the nota de ilicitude: the target date. -/
def instructionTarget (nota : Date) : Date := addMonths nota 12

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 2 (vigor 1900-01-01). If that period cannot be met, the board informs the visado of this and of the time needed. -/
def mustInformVisado (canMeet : Bool) : Bool := !canMeet

/-- Final decisions of n.º 3 (b is repealed). -/
inductive Final
  | constatarPratica (justified : Bool)
  | compromissos
  | encerrar

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 3 (vigor 1900-01-01). After the instruction the AdC may find a restrictive practice (even if it ceased and, where applicable, consider it justified under art. 10),
accept commitments with conditions, or close the file without conditions; alínea b) is repealed. -/
def permitted (_f : Final) : Bool := true

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 3 a), 6 (vigor 1900-01-01). Fines and other sanctions can follow only a finding of infringement of the first part of a) (i.e. a
practice found and not declared justified). -/
def finesAllowed : Final → Bool
  | .constatarPratica justified => !justified
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 4 (vigor 1900-01-01). When an infringement is found the AdC may require the visado to end it by conduct or structural measures proportionate to the
infringement and indispensable for ending it or its effects. -/
def mayImposeMeasures (infringementFound proportionate indispensable : Bool) : Bool := infringementFound && proportionate && indispensable

/-- A candidate measure. -/
structure Measure where
  efficacy : Nat
  burden : Nat

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 5 (vigor 1900-01-01). Between two equally effective measures the AdC must choose the less burdensome: a chosen measure is admissible iff no equally
effective measure in the list is less burdensome. -/
def admissible (m : Measure) (ms : List Measure) : Bool :=
  ms.all (fun m' => m'.efficacy != m.efficacy || m.burden ≤ m'.burden)

/-- Source: Lei 19/2012 [corpo] art. 29 n.º 7 (vigor 1900-01-01). When arts. 101 and 102 TFEU are investigated, the AdC informs the European Commission of the decisions in a), c) and d) of n.º 3. -/
def informCommission (f : Final) (tfue : Bool) : Bool :=
  tfue && (match f with | .constatarPratica _ => true | .compromissos => true | .encerrar => true)

/-- A practice declared justified carries no fine. -/
theorem justified_no_fine : finesAllowed (.constatarPratica true) = false := rfl

/-- Closing the file or accepting commitments carries no fine. -/
theorem commitments_no_fine : finesAllowed .compromissos = false ∧ finesAllowed .encerrar = false := ⟨rfl, rfl⟩

/-- Among equally effective measures only the least burdensome is admissible. -/
theorem admissible_least (m m' : Measure) (hm : m' ∈ [m, m']) (he : m'.efficacy = m.efficacy) (ha : admissible m [m, m'] = true) :
    m.burden ≤ m'.burden := by
  simp [admissible, he] at ha
  exact ha

end Art29

/-! ## Art. 30 — Segredos de negócio -/

namespace Art30

/-- The undertaking's answer to a request to identify confidential information. -/
structure Claim where
  identified : Bool
  reasoned : Bool
  /-- A non-confidential copy with concise but complete description of what was omitted. -/
  nonConfidentialCopy : Bool

/-- Source: Lei 19/2012 [corpo] art. 30 n.º 2 (vigor 2022-09-16). After searches (art. 17-A, art. 18 n.º 1 a-f) the AdC gives the visado at least 10 working days to identify, with reasons, the information it considers confidential trade secrets,
with a non-confidential copy. -/
def identificationPeriodValid (workingDays : Nat) : Bool := 10 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 30 n.º 3 (vigor 2022-09-16). Before attaching documents with possible trade secrets, the AdC gives the undertaking the opportunity to respond as in n.º 2. -/
def mustOfferOpportunity (mayBeTradeSecret : Bool) : Bool := mayBeTradeSecret

/-- Source: Lei 19/2012 [corpo] art. 30 n.º 4 (vigor 2022-09-16). If the undertaking fails to identify the information, to give reasons, or to supply the non-confidential copy, the information is considered not confidential
(any one failure suffices). -/
def considerNonConfidential (c : Claim) : Bool := !c.identified || !c.reasoned || !c.nonConfidentialCopy

/-- Source: Lei 19/2012 [corpo] art. 30 n.ºs 1, 4 (vigor 2022-09-16). The AdC protects a claimed trade secret only when the claim is complete (all three conditions). -/
def protectedAsSecret (c : Claim) : Bool := !considerNonConfidential c

/-- Source: Lei 19/2012 [corpo] art. 30 n.º 5 (vigor 2022-09-16). The AdC may accept the classification provisionally and revise it, in whole or part, until the final decision is definitively consolidated. -/
def mayRevise (finalDecisionConsolidated : Bool) : Bool := !finalDecisionConsolidated

/-- Source: Lei 19/2012 [corpo] art. 30 n.º 6 (vigor 2022-09-16). At any stage the AdC may remove from the file information it considers irrelevant: returned to the visado or, if digital, destroyed, with notice
to the holder. `true` = destroyed, `false` = returned. -/
def destroyedNotReturned (digital : Bool) : Bool := digital

/-- A complete claim is protected, any missing element withdraws the protection. -/
theorem protected_iff (c : Claim) : protectedAsSecret c = true ↔ (c.identified = true ∧ c.reasoned = true ∧ c.nonConfidentialCopy = true) := by
  rcases c with ⟨a, b, d⟩; cases a <;> cases b <;> cases d <;> simp [protectedAsSecret, considerNonConfidential]

end Art30

/-! ## Art. 31 — Prova -/

namespace Art31

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Facts legally relevant to the existence of the infringement, the punishability, the sanction or the fine are the object of proof. -/
def isObjectOfProof (relevantToInfringement relevantToPunishability relevantToSanction relevantToFine : Bool) : Bool :=
  relevantToInfringement || relevantToPunishability || relevantToSanction || relevantToFine

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Evidence not prohibited by law is admissible (in particular evidence obtained in compliance with art. 18). -/
def admissible (prohibitedByLaw : Bool) : Bool := !prohibitedByLaw

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Confidential information (trade secrets) may be used by the AdC, including as evidence, provided the defence rights of the visado are safeguarded. -/
def mayUseConfidentialAsEvidence (defenceRightsGuaranteed : Bool) : Bool := defenceRightsGuaranteed

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 4 (vigor 1900-01-01). Evidence is freely assessed by the AdC under experience rules, except where the law provides otherwise. -/
def freelyAssessed (lawFixesProbativeValue : Bool) : Bool := !lawFixesProbativeValue

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 5 (vigor 1900-01-01). Information from supervision or other sanctioning proceedings may be used as evidence in a pending or future sanctioning proceeding
only if the undertakings were previously told of that possibility in the information requests and diligences. -/
def crossUseAllowed (toldInAdvance : Bool) : Bool := toldInAdvance

/-- Source: Lei 19/2012 [corpo] art. 31 n.º 6 (vigor 1900-01-01). The AdC may at any stage remove from the file information irrelevant to the object of the investigation; digital documents are destroyed,
others returned, with notice to the holder. -/
def mayRemoveIrrelevant (irrelevant : Bool) : Bool := irrelevant

/-- Evidence obtained in breach of a legal prohibition is never admissible. -/
theorem prohibited_inadmissible : admissible true = false := rfl

/-- Cross-use of evidence without prior warning is never allowed. -/
theorem cross_use_needs_warning : crossUseAllowed false = false := rfl

end Art31

/-! ## Art. 34 — Medidas cautelares -/

namespace Art34

/-- Source: Lei 19/2012 [corpo] art. 34 n.º 1 (vigor 2022-09-16). Interim measures may be ordered at any time when the investigation shows the practice is about to cause serious and irreparable (or hard to repair) harm to competition,
on a prima facie finding of infringement, in compliance with proportionality. -/
def mayOrder (imminentSeriousHarm primaFacie proportionate : Bool) : Bool := imminentSeriousHarm && primaFacie && proportionate

/-- Source: Lei 19/2012 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Interim measures last at most 90 days unless extended by a duly reasoned decision (necessary and adequate), then until revoked or until the final decision. -/
def inForce (days : Nat) (extensionJustified necessaryAndAdequate revokedOrFinalDecision : Bool) : Bool :=
  !revokedOrFinalDecision && (days ≤ 90 || (extensionJustified && necessaryAndAdequate))

/-- Moment of the hearing of those concerned. -/
inductive Hearing | before | after
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 34 n.ºs 3, 5 (vigor 2022-09-16). The visados are heard before the measures are adopted, except when this would seriously risk their objective or effectiveness, or in urgent
cases adopted ex officio, in which case they are heard afterwards. -/
def hearing (seriousRisk urgent : Bool) : Hearing := if seriousRisk || urgent then .after else .before

/-- Source: Lei 19/2012 [corpo] art. 34 n.ºs 4, 6 (vigor 2022-09-16). If the market is subject to sectoral regulation the AdC requests the prior opinion of the regulator (also in the urgent case, before the decision). -/
def mustRequestOpinion (regulatedMarket : Bool) : Bool := regulatedMarket

/-- Source: Lei 19/2012 [corpo] art. 34 n.º 4 (vigor 2022-09-16). The regulator, if it wishes, has at most 5 working days to issue the opinion. -/
def opinionTimely (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: Lei 19/2012 [corpo] art. 34 n.º 7 (vigor 2022-09-16). In TFEU 101/102 investigations the AdC informs the European Competition Network of the interim measures adopted. -/
def informNetwork (tfue : Bool) : Bool := tfue

/-- Without the extension, an interim measure that lasted 91 days is not in force. -/
theorem day91_needs_extension : inForce 91 false false false = false := by decide

/-- There is no upper bound on a justified extension: any duration is in force while unrevoked. -/
theorem justified_extension_unbounded (d : Nat) : inForce d true true false = true := by simp [inForce]

/-- Urgency alone moves the hearing after the decision. -/
theorem urgent_after (s : Bool) : hearing s true = .after := by simp [hearing]

end Art34

/-! ## Art. 35-C — Execução a pedido de autoridade nacional de concorrência -/

namespace Art35C

/-- Regime of the AdC's duty. -/
inductive Regime | obligation | discretion | notAdmissible
  deriving DecidableEq, Repr

/-- Source: Lei 19/2012 [corpo] art. 35-C n.ºs 1-3, 5 (vigor 1900-01-01). The AdC enforces at the request of the requesting authority fines or periodic penalties on arts. 101/102 TFEU: a decision still open to ordinary appeal
cannot be the object of a request (n.º 5); the duty exists only if the requesting authority made reasonable efforts at home and certified insufficient assets in its State (n.º 2); in the other cases the AdC may enforce
(n.º 3). -/
def regime (ordinaryAppealPossible reasonableEffortsAndInsufficientAssetsCertified : Bool) : Regime :=
  if ordinaryAppealPossible then .notAdmissible
  else if reasonableEffortsAndInsufficientAssetsCertified then .obligation
  else .discretion

/-- Source: Lei 19/2012 [corpo] art. 35-C n.º 4 (vigor 1900-01-01). The requirement of art. 35-D n.º 2 d) (information showing reasonable efforts at home) does not apply in the discretionary cases of n.º 3. -/
def effortsInfoRequired : Regime → Bool
  | .obligation => true
  | _ => false

/-- Source: Lei 19/2012 [corpo] art. 35-C n.º 6 (vigor 1900-01-01). Prescription periods for enforcement are governed by the law of the requesting authority's Member State (true) and not Portuguese law. -/
def prescriptionByRequestingStateLaw : Bool := true

theorem appealable_never_admissible (c : Bool) : regime true c = .notAdmissible := by simp [regime]

theorem obligation_needs_certification : regime false false ≠ .obligation := by simp [regime]

end Art35C

/-! ## Art. 35-D — Princípios gerais de cooperação -/

namespace Art35D

/-- Uniform instrument contents (n.º 1 a-e). -/
structure Instrument where
  addressee : Bool
  facts : Bool
  actSummary : Bool
  requestedAuthority : Bool
  deadline : Bool
  -- n.º 2 extras for art. 35-C
  decisionBasis : Bool
  finalDate : Bool
  amount : Bool
  effortsInfo : Bool

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 1 (vigor 1900-01-01). The uniform instrument must contain: addressee data, a summary of facts, a summary of the act, the requested authority's details, and the deadline. -/
def baseComplete (i : Instrument) : Bool := i.addressee && i.facts && i.actSummary && i.requestedAuthority && i.deadline

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 2 (vigor 1900-01-01). For art. 35-C requests the instrument must also contain the decision allowing enforcement, the date it became final, the amount, and evidence of reasonable efforts (the last one
not required in the n.º 3 discretionary cases: art. 35-C n.º 4). -/
def enforcementComplete (i : Instrument) (regime : Art35C.Regime) : Bool :=
  baseComplete i && i.decisionBasis && i.finalDate && i.amount && (!Art35C.effortsInfoRequired regime || i.effortsInfo)

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 8, 9 (vigor 1900-01-01). The AdC need not carry out the request if it does not meet the requirements, or if the AdC can show reasonable grounds that it would be manifestly contrary to national public order
(the AdC then contacts the requesting authority before refusing or asking for more information). -/
def mayRefuse (requirementsMet manifestlyContraryToPublicOrderShown : Bool) : Bool := !requirementsMet || manifestlyContraryToPublicOrderShown

/-- Source: Lei 19/2012 [corpo] art. 35-D n.ºs 3, 4 (vigor 1900-01-01). The uniform instrument is the sole basis for the measures of the AdC (provided n.º 1 is met) and needs no recognition, supplement or replacement. -/
def instrumentSufficient (requirementsMet : Bool) : Bool := requirementsMet

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 5 (vigor 1900-01-01). The AdC must take all necessary measures unless it invokes the n.º 8 refusal. -/
def mustAct (refuses : Bool) : Bool := !refuses

/-- Source: Lei 19/2012 [corpo] art. 35-D n.ºs 6, 7 (vigor 1900-01-01). The instrument and a translation of the act are sent in Portuguese unless the two authorities agree otherwise for the case. -/
def languageOk (inPortuguese agreedOtherLanguage : Bool) : Bool := inPortuguese || agreedOtherLanguage

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 10 (vigor 1900-01-01). The AdC may ask the requesting authority to bear fully all additional reasonable costs of its measures. -/
def mayChargeRequesting (reasonableAdditionalCost : Bool) : Bool := reasonableAdditionalCost

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 11 (vigor 1900-01-01). The AdC and the AT may recover their total costs from the amount of fines collected on behalf of the requesting authority: at most the lesser of costs and amount collected. -/
def recoverFromCollected (costs collected : Nat) : Nat := min costs collected

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 12 (vigor 1900-01-01). If the AT cannot collect, the AdC or the AT may ask the requesting authority to bear the costs incurred. -/
def mayAskRequestingToBear (collectionFailed : Bool) : Bool := collectionFailed

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 13 (vigor 1900-01-01). The AdC and the AT may also recover the costs from the debtor against whom the fine is enforceable. -/
def mayRecoverFromDebtor (enforceable : Bool) : Bool := enforceable

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 14 (vigor 1900-01-01). The AT collects the sums due in euros under national law: the currency of collection is always euro. -/
def collectionCurrencyIsEuro : Bool := true

/-- Source: Lei 19/2012 [corpo] art. 35-D n.º 15 (vigor 1900-01-01). Conversion into euros uses the exchange rate on the date on which the fine or penalty was imposed (rate as numerator/denominator). -/
def convertToEuro (amount : Nat) (rateNum rateDen : Nat) : Nat := amount * rateNum / rateDen

theorem recover_le_collected (c k : Nat) : recoverFromCollected c k ≤ k := Nat.min_le_right c k

theorem recover_le_costs (c k : Nat) : recoverFromCollected c k ≤ c := Nat.min_le_left c k

/-- In the n.º 3 discretionary case the instrument need not carry evidence of efforts. -/
theorem discretion_no_efforts (i : Instrument) (h : (baseComplete i && i.decisionBasis && i.finalDate && i.amount) = true) :
    enforcementComplete i .discretion = true := by
  simp [enforcementComplete, Art35C.effortsInfoRequired] at *
  simpa [Bool.and_assoc] using h

end Art35D

/-! ## Art. 36 — Concentração de empresas -/

namespace Art36

/-- A transaction. -/
structure Operation where
  /-- Lasting change of control over the whole or part of one or more undertakings. -/
  lastingChangeOfControl : Bool
  /-- Merger of previously independent undertakings or parts (n.º 1 a). -/
  merger : Bool
  /-- Direct or indirect acquisition of control by undertakings or persons already controlling one (n.º 1 b). -/
  acquisitionOfControl : Bool
  /-- Creation of a joint venture (n.º 2). -/
  jointVenture : Bool
  /-- The joint venture performs on a lasting basis all functions of an autonomous economic entity. -/
  jvAutonomous : Bool
  /-- Insolvency administrator acquisition in an insolvency proceeding (n.º 4 a). -/
  insolvencyAdmin : Bool
  /-- Holding only as security (n.º 4 b). -/
  securityHolding : Bool
  /-- Credit/financial/insurance acquirer, target with different object (n.º 4 c). -/
  financialAcquirerDifferentObject : Bool
  /-- Acquisition is merely temporary for resale. -/
  temporaryForResale : Bool
  /-- Acquisition on a lasting basis. -/
  lasting : Bool
  /-- Votes exercised to determine competitive behaviour. -/
  votesDetermineBehaviour : Bool
  /-- Votes exercised only to prepare disposal. -/
  votesOnlyForDisposal : Bool
  /-- Months until disposal of the holding. -/
  monthsToDispose : Nat
  /-- Extra months granted by the AdC on proof that disposal was not possible for a valid reason (0 if none). -/
  extensionMonths : Nat

/-- Source: Lei 19/2012 [corpo] art. 36 n.º 1 (vigor 1900-01-01). A concentration is a lasting change of control, resulting from a merger of previously independent undertakings or an acquisition of control (a and b). -/
def basicConcentration (o : Operation) : Bool := o.lastingChangeOfControl && (o.merger || o.acquisitionOfControl)

/-- Source: Lei 19/2012 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Creation of a joint venture is a concentration (as acquisition of control, n.º 1 b) when the JV lastingly performs all functions of an autonomous economic entity. -/
def jvConcentration (o : Operation) : Bool := o.jointVenture && o.jvAutonomous && o.lastingChangeOfControl

/-- Source: Lei 19/2012 [corpo] art. 36 n.º 4 c) (vigor 1900-01-01). The exception for temporary holdings of credit institutions, financial companies and insurers: the acquisition is temporary and for resale, not lasting, voting is not used
to determine behaviour (or only to prepare disposal), and the disposal occurs within one year, extendable by the AdC on proof. -/
def financialException (o : Operation) : Bool :=
  o.financialAcquirerDifferentObject && o.temporaryForResale && !o.lasting &&
  (!o.votesDetermineBehaviour || o.votesOnlyForDisposal) && o.monthsToDispose ≤ 12 + o.extensionMonths

/-- Source: Lei 19/2012 [corpo] art. 36 n.º 4 (vigor 1900-01-01). The three exceptions: insolvency administrator, security holding, the financial exception. -/
def excepted (o : Operation) : Bool := o.insolvencyAdmin || o.securityHolding || financialException o

/-- Source: Lei 19/2012 [corpo] art. 36 n.ºs 1-4 (vigor 1900-01-01). An operation is a concentration iff it meets n.º 1 (or n.º 2) and is not within the n.º 4 exceptions. -/
def isConcentration (o : Operation) : Bool := (basicConcentration o || jvConcentration o) && !excepted o

/-- Source: Lei 19/2012 [corpo] art. 36 n.º 3 (vigor 1900-01-01). Control: any act that gives the lasting possibility, alone or jointly, to exercise decisive influence on an undertaking, e.g. acquiring capital, assets rights, or rights/contracts giving a decisive influence
on the bodies. -/
def hasControl (lasting decisiveInfluencePossible : Bool) (acquiresCapital acquiresAssetRights acquiresInfluenceRights : Bool) : Bool :=
  lasting && decisiveInfluencePossible && (acquiresCapital || acquiresAssetRights || acquiresInfluenceRights)

/-- Excepted operations are never concentrations. -/
theorem excepted_not_concentration (o : Operation) (h : excepted o = true) : isConcentration o = false := by
  simp [isConcentration, h]

/-- A lasting holding by a bank never benefits from the financial exception. -/
theorem lasting_no_financial_exception (o : Operation) (h : o.lasting = true) : financialException o = false := by
  simp [financialException, h]

/-- Disposal after 12 months with no extension granted defeats the exception. -/
theorem late_disposal_no_exception (o : Operation) (h : 12 < o.monthsToDispose) (e : o.extensionMonths = 0) :
    financialException o = false := by
  simp [financialException, e]
  intro _ _ _ _; omega

end Art36

/-! ## Art. 45 — Produção de efeitos da notificação -/

namespace Art45

/-- Source: Lei 19/2012 [corpo] art. 45 n.ºs 1, 2 (vigor 1900-01-01). Day on which the notification takes effect: the day it is presented with proof of the fee (art. 94) (n.º 1); if the information is incomplete or inexact and the AdC invites the notifier within 7 working days to
complete it, the day the AdC receives the missing information (n.º 2). `none` while it has not taken effect. -/
def effectDate (c : Cal) (presented : Nat) (feeProofAttached complete : Bool) (inviteDay completionReceived : Option Nat) : Option Nat :=
  if !feeProofAttached then none
  else if complete then some presented
  else match inviteDay with
    | some i => if i ≤ addC c presented 7 then completionReceived else some presented
    | none => some presented

/-- Source: Lei 19/2012 [corpo] art. 45 n.º 3 (vigor 1900-01-01). On reasoned request by the notifier the AdC may waive information not essential at that point for starting the instruction. -/
def mayWaive (reasonedRequest essentialNow : Bool) : Bool := reasonedRequest && !essentialNow

/-- Source: Lei 19/2012 [corpo] art. 45 n.º 4 (vigor 1900-01-01). A waiver does not prevent the AdC from requesting the information until a decision is adopted. -/
def mayStillRequest (decisionAdopted : Bool) : Bool := !decisionAdopted

/-- Without the proof of the fee, the notification never takes effect. -/
theorem no_fee_no_effect (c : Cal) (p : Nat) (k : Bool) (i r : Option Nat) : effectDate c p false k i r = none := by
  simp [effectDate]

/-- A complete notification with fee proof takes effect the day it is presented. -/
theorem complete_effective (c : Cal) (p : Nat) (i r : Option Nat) : effectDate c p true true i r = some p := by
  simp [effectDate]

/-- The effect never precedes the presentation, provided the completion arrives after it. -/
theorem effect_after_presentation (c : Cal) (p : Nat) (k : Bool) (i : Option Nat) (r : Nat) (hr : p ≤ r) (d : Nat)
    (h : effectDate c p true k i (some r) = some d) : p ≤ d := by
  unfold effectDate at h
  cases k <;> cases i <;> simp at h <;> (try split at h) <;> simp_all <;> omega

end Art45

/-! ## Art. 47 — Intervenção no procedimento -/

namespace Art47

/-- Source: Lei 19/2012 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Admitted to intervene are holders of subjective rights or legally protected interests who may be affected by the operation and who submit to the AdC expressly reasoned observations. -/
def admittedToIntervene (affected : Bool) (observationsExpressAndReasoned : Bool) : Bool := affected && observationsExpressAndReasoned

/-- Source: Lei 19/2012 [corpo] art. 47 n.º 2 (vigor 1900-01-01). Last working day for publishing the essential elements of the operation in two major newspapers at the notifier's expense: 5 working days after the notification takes effect. -/
def publicationDeadline (c : Cal) (effect : Nat) : Nat := addC c effect 5

/-- Source: Lei 19/2012 [corpo] art. 47 n.º 2 (vigor 1900-01-01). The period for observations fixed by the AdC must be at least 10 working days. -/
def observationPeriodValid (workingDays : Nat) : Bool := 10 ≤ workingDays

/-- Source: Lei 19/2012 [corpo] art. 47 n.º 3 (vigor 1900-01-01). Not submitting observations in time extinguishes the right to take part in the prior hearing (art. 54 n.º 1), unless the AdC considers the intervention relevant to the instruction and not
harmful to the express decision within the legal time. -/
def mayTakePartInHearing (observedInTime relevantToInstruction noHarmToDecisionDeadline : Bool) : Bool :=
  observedInTime || (relevantToInstruction && noHarmToDecisionDeadline)

theorem silent_excluded_unless_relevant : mayTakePartInHearing false false true = false := rfl

/-- The publication deadline is at least 5 days after the effect. -/
theorem publication_ge (c : Cal) (e : Nat) : e + 5 ≤ publicationDeadline c e := Law.Prazos.addC_ge c e 5

end Art47

/-! ## Art. 48 — Direito à informação -/

namespace Art48

/-- Source: Lei 19/2012 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Persons with direct interest, or who show a legitimate interest, have the right to information in the procedure under the CPA and n.º 2. -/
def hasRightToInformation (directInterest legitimateInterestShown : Bool) : Bool := directInterest || legitimateInterestShown

/-- Source: Lei 19/2012 [corpo] art. 48 n.º 2 (vigor 1900-01-01). Between the end of the observation period (art. 47) and the start of the hearing (art. 54), those persons other than the notifier are only entitled to information on the progress of the procedure. -/
def onlyProgressInformation (isNotifier betweenObservationAndHearing : Bool) : Bool := !isNotifier && betweenObservationAndHearing

/-- Source: Lei 19/2012 [corpo] art. 48 n.º 3 (vigor 1900-01-01). In the n.º 2 situation the prior hearing must last at least 20 days, unless the AdC gave the counter-interested full access to the file (trade secrets aside). -/
def hearingLengthOk (days : Nat) (fullAccessGranted : Bool) (listedCompany : Bool) (shorterChosenByAdc : Bool) : Bool :=
  fullAccessGranted || 20 ≤ days || (listedCompany && shorterChosenByAdc)

/-- Source: Lei 19/2012 [corpo] art. 48 n.º 4 (vigor 1900-01-01). For operations involving undertakings whose shares are admitted to trading on a regulated market the AdC may apply a period shorter than the n.º 3 minimum. -/
def mayShortenHearing (listedCompany : Bool) : Bool := listedCompany

/-- With full file access no minimum applies. -/
theorem full_access_no_minimum (d : Nat) (l s : Bool) : hearingLengthOk d true l s = true := by simp [hearingLengthOk]

/-- Without full access, a short hearing is valid only for listed companies and when the AdC chose it. -/
theorem short_hearing_needs_listing (d : Nat) (h : d < 20) (s : Bool) : hearingLengthOk d false false s = false := by
  simp [hearingLengthOk]; omega

end Art48

/-! ## Art. 51 — Compromissos -/

namespace Art51

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 1 (vigor 1900-01-01). The notifier may at any time offer commitments to ensure effective competition is maintained. -/
def mayOfferCommitments : Bool := true

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 2 (vigor 1900-01-01). Start of the suspension of the decision deadline: the first working day after the commitments are submitted. -/
def suspensionStart (c : Cal) (submitted : Nat) : Nat := next c submitted

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 2 (vigor 1900-01-01). Reading B: working days suspended = every working day from the start up to and including the day the notifier is told of acceptance or refusal. -/
def suspendedB (c : Cal) (submitted communication : Nat) : Nat := countWD c (suspensionStart c submitted) communication

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 2 (vigor 1900-01-01). Reading A: the same, but never more than the 20 working days the text names. -/
def suspendedA (c : Cal) (submitted communication : Nat) : Nat := min 20 (suspendedB c submitted communication)

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 3 (vigor 1900-01-01). During the suspension the AdC may request information (arts. 49 n.ºs 3-6) to assess the commitments: a day is within the window if between start and end. -/
def mayRequestInformation (c : Cal) (submitted communication today : Nat) : Bool :=
  suspensionStart c submitted ≤ today && today ≤ communication

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 4 (vigor 1900-01-01). The AdC refuses the commitments when they are merely dilatory, or the conditions or obligations are insufficient, inadequate or of uncertain feasibility. -/
def mustRefuse (dilatory insufficient inadequate uncertain : Bool) : Bool := dilatory || insufficient || inadequate || uncertain

/-- Source: Lei 19/2012 [corpo] art. 51 n.º 5 (vigor 1900-01-01). Against refusal there is only reclamação; appeal is not admitted. -/
def refusalAppealable : Bool := false

theorem suspendedA_le (c : Cal) (s k : Nat) : suspendedA c s k ≤ 20 := Nat.min_le_left _ _

theorem suspendedA_le_B (c : Cal) (s k : Nat) : suspendedA c s k ≤ suspendedB c s k := Nat.min_le_right _ _

/-- If the communication comes 30 consecutive working days after the start, reading B suspends 30 working days while A suspends 20. -/
theorem art51_B_exceeds :
    suspendedB (fun _ => true) 0 30 = 30 ∧ suspendedA (fun _ => true) 0 30 = 20 := by
  decide

end Art51

/-! ## Art. 55 — Articulação com autoridades reguladoras setoriais -/

namespace Art55

/-- Source: Lei 19/2012 [corpo] art. 55 n.º 1 (vigor 2022-09-16). For a concentration affecting a sectorally regulated market, before a decision ending the procedure the AdC requests the regulator's opinion, fixing a reasonable period of at least 15 days. -/
def requestValid (regulatedMarket : Bool) (periodDays : Nat) : Bool := !regulatedMarket || 15 ≤ periodDays

/-- Source: Lei 19/2012 [corpo] art. 55 n.º 3 (vigor 2022-09-16). End of the suspension: the day the AdC receives the opinion or, failing that, the end of the period set by the AdC (sent day + period). -/
def suspensionEnd (sent periodDays : Nat) (received : Option Nat) : Nat :=
  match received with
  | some r => min r (sent + periodDays)
  | none => sent + periodDays

/-- Source: Lei 19/2012 [corpo] art. 55 n.ºs 2, 3 (vigor 2022-09-16). Working days of suspension of the decision deadline when the opinion is binding: from the first working day after the request is sent until the end of the suspension; none if the opinion is not binding. -/
def suspendedDays (c : Cal) (binding : Bool) (sent periodDays : Nat) (received : Option Nat) : Nat :=
  if binding then countWD c (next c sent) (suspensionEnd sent periodDays received) else 0

/-- Source: Lei 19/2012 [corpo] art. 55 n.º 4 (vigor 2022-09-16). Failure to issue a binding opinion within the period does not prevent the AdC from deciding: it may decide once the opinion arrived or the period elapsed (a non-binding opinion never blocks). -/
def mayDecide (binding opinionReceived periodElapsed : Bool) : Bool := !binding || opinionReceived || periodElapsed

/-- Source: Lei 19/2012 [corpo] art. 55 n.º 5 (vigor 2022-09-16). The AdC's procedure does not affect the regulators' own legal powers over the concentration: a sectoral regulator keeps them whatever the AdC does. -/
def regulatorKeepsPowers (_adcDecision : Bool) : Bool := true

theorem suspensionEnd_le (s p : Nat) (r : Option Nat) : suspensionEnd s p r ≤ s + p := by
  unfold suspensionEnd; cases r <;> simp <;> omega

/-- The suspension never exceeds the period fixed by the AdC (in days) plus nothing: its length is bounded by the period. -/
theorem suspendedDays_le (c : Cal) (b : Bool) (s p : Nat) (r : Option Nat) :
    suspendedDays c b s p r ≤ s + p + 1 - next c s := by
  unfold suspendedDays
  split
  · have := countWD_le c (next c s) (suspensionEnd s p r)
    have h2 := suspensionEnd_le s p r
    omega
  · omega

/-- A non-binding opinion never suspends the deadline. -/
theorem nonbinding_no_suspension (c : Cal) (s p : Nat) (r : Option Nat) : suspendedDays c false s p r = 0 := by
  simp [suspendedDays]

/-- Non-binding opinions never block a decision. -/
theorem nonbinding_never_blocks (r e : Bool) : mayDecide false r e = true := by simp [mayDecide]

end Art55

end Law.Acts.Lei_19_2012.P001
