import Law.Common

/-!
# Portaria 352/2012 — opening and transfer of pharmacies (INFARMED procedures), batch 007

## Articles formalized ([corpo])
4 (aviso: candidature deadline ≤ 20 days after publication), 8 (20-day pre-selection, grounds of liminary
exclusion, 5 business days to notify proposed exclusions), 11 (10 days to notify the selected candidate),
12 (25 000 € caução within 15 days), 13 (90 days for documents, fee or "não apresentados"),
14 (caducidade for missing caução/documents, passage to the next candidate after a sorteio),
15 (15-day document analysis from the document deadline; failure → caducidade), 17 (5-day notification,
return of caução, 10 + 10 days for a new designation request), 18 (one-year installation period, shorter
period in the aviso, ≤ 60-day extension, suspension on first vistoria request, cessation), 19 (vistoria: fee,
30 days, alvará within 10 days, restart with remaining time, 20 days to open, caducidade),
21 (30 + 10 days for the transfer aptitude decision), 23 (transfer: 6 months + ≤ 120 days for the vistoria
request, fee, 30 days, 20 days to open, caducidade), 27 (5-year bar on transfer requests),
28 (fee table and certificate/photocopy costs), 33 (transitional regime, refund of overpaid fees, 10 days).

## Modelling choices and readings
* Time is an abstract day index (`Day := Nat`); every "prazo de N dias" is `start + N`, with the deadline day
  itself still in time (`≤`). Whether a period counts calendar days or administrative business days is not
  settled by these articles and is left to the caller's day index; art. 8 n.º 3 says "dias úteis" explicitly
  and its input is a business-day index.
* Art. 18 n.º 2 "prazo de um ano": the length in days of that year (365/366, from the notification) is an
  input `anoDias`. Art. 23 n.º 1 "seis meses" is likewise an input `seisMesesDias`.
* Art. 18 n.º 6 / 19 n.º 6: the installation period is a total budget of days; time stops at the first
  vistoria request, and a failed vistoria gives back "a diferença entre o prazo total e aquele decorrido até ao
  primeiro pedido de vistoria" (`remainingAfterFailedVistoria`).
* Art. 28 n.º 4 a)/b): a certificate costs 35 € for its first 2 sheets and 25 € for each further block of up
  to 2 sheets (reading of "conjunto suplementar ... até 2 folhas").
* Judgment calls (falsas declarações, legal requirements of owners, "casos devidamente justificados",
  INFARMED's approval of a vistoria, of a designation, of an extension) are Bool inputs.

## Notes (not findings)
* Art. 13 n.º 2 makes the document filing conditional on paying "a quantia indicada na alínea d) do n.º 2 do
  artigo 28.º", which is the 350 € line described as the fee for registo/averbamento after a change of ownership.
  Read literally the selected candidate pays 350 €; we encode that (`art13_fee_is_ownership_change_line`).
  The rule stays operative, so this is recorded as a drafting oddity, not a finding.
* Art. 27 refers to "a parte final da alínea a) do n.º 1 do artigo 2.º"; the current art. 2 n.º 1 a) (read from
  the DB, vigor 2025-11-05) is the 3 500-inhabitant ratio with no such final part. The reference only lists a
  type of opening; the 5-year bar applies "independentemente", so nothing changes.
* Art. 23 n.º 7 (open in the new premises within 20 days) carries no consequence inside this Portaria, unlike
  art. 19 n.º 8 for new pharmacies (`art23_opening_delay_no_caducidade`). Sanctions elsewhere (DL 307/2007) were
  not read, so this is a note only.
* Art. 33 is a 2012 transitional rule (procedures pending at entry into force); its refund and 10-day payment
  rules are still computable and are encoded; the entry-into-force day is a parameter.

## Findings
None.

## Left out
Art. 4 n.º 1 / 2 (publication channels, list of contents), art. 8 n.º 4, art. 14 n.º 3 and art. 21 n.º 2
(procedural steps without a decidable condition beyond the deadlines encoded).
-/

namespace Law.Acts.Portaria_352_2012.P007

open Law

/-- Day index (days since an arbitrary origin). -/
abbrev Day := Nat

/-- Deadline helper: an act on day `d` is in time for a period of `n` days started on `start`. -/
def withinDays (start n d : Day) : Bool := d ≤ start + n

/-! ## Art. 4 — aviso de abertura -/

/-- Source: Portaria 352/2012 [corpo] art. 4 n.º 3 (vigor 2025-11-05). The candidature deadline fixed in the
aviso may not exceed 20 days counted from the publication of the aviso in the Diário da República. -/
def avisoDeadlineValid (publicacao dataLimite : Day) : Bool :=
  publicacao ≤ dataLimite && dataLimite ≤ publicacao + 20

/-! ## Art. 8 — pre-selection -/

/-- Source: Portaria 352/2012 [corpo] art. 8 n.º 1 (vigor 2025-11-05). Last day for the jury's pre-selection:
20 days from the candidature deadline. -/
def preselectionDeadline (dataLimite : Day) : Day := dataLimite + 20

/-- Facts about a candidate relevant to liminary exclusion. -/
structure Candidate where
  meetsOwnerRequirements : Bool   -- requisitos legais das proprietárias de farmácia
  submittedOn            : Day
  fullDocumentation      : Bool   -- documentação exigida no art. 7.º
  falseStatements        : Bool
  paidApplicationFee     : Bool   -- quantia do art. 28 n.º 2 a), paid with the application
  deriving Repr

/-- Source: Portaria 352/2012 [corpo] art. 8 n.º 2 (vigor 2025-11-05). Liminary exclusion: any of a)–e). -/
def liminarlyExcluded (dataLimite : Day) (c : Candidate) : Bool :=
  !c.meetsOwnerRequirements || dataLimite < c.submittedOn || !c.fullDocumentation ||
  c.falseStatements || !c.paidApplicationFee

/-- Source: Portaria 352/2012 [corpo] art. 8 n.º 3 (vigor 2025-11-05). Candidates proposed for exclusion are
notified for the hearing within the 5 business days after the pre-selection ends (business-day index). -/
def hearingNotificationInTime (preselectionEndBD notifBD : Nat) : Bool :=
  preselectionEndBD < notifBD && notifBD ≤ preselectionEndBD + 5

/-- A candidate submitting by the deadline with everything in order is never excluded. -/
theorem compliant_not_excluded (dl : Day) (c : Candidate)
    (h1 : c.meetsOwnerRequirements = true) (h2 : c.submittedOn ≤ dl) (h3 : c.fullDocumentation = true)
    (h4 : c.falseStatements = false) (h5 : c.paidApplicationFee = true) :
    liminarlyExcluded dl c = false := by
  have : ¬ dl < c.submittedOn := Nat.not_lt.mpr h2
  simp [liminarlyExcluded, h1, h3, h4, h5, this]

/-- Arts. 4 n.º 3 + 8 n.º 1: pre-selection ends at most 40 days after the aviso is published. -/
theorem preselection_within_40 (pub dl : Day) (h : avisoDeadlineValid pub dl = true) :
    preselectionDeadline dl ≤ pub + 40 := by
  unfold avisoDeadlineValid at h
  have h2 : dl ≤ pub + 20 := by simp_all
  unfold preselectionDeadline Day at *; omega

/-! ## Arts. 11–15 — selected candidate: caução, documents, caducidade -/

/-- Source: Portaria 352/2012 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The selected candidate is notified
within 10 days after the publication of the homologation in the Diário da República. -/
def selectionNotificationInTime (homologacaoPub notif : Day) : Bool :=
  homologacaoPub ≤ notif && notif ≤ homologacaoPub + 10

/-- Source: Portaria 352/2012 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Caução of 25 000 €. -/
def caucaoAmount : Cents := 2500000

/-- Source: Portaria 352/2012 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Caução in time: amount of at least
25 000 €, provided within 15 days of the notification. -/
def caucaoInTime (notif : Day) (amount : Cents) (paidOn : Option Day) : Bool :=
  match paidOn with
  | some d => decide (caucaoAmount ≤ amount) && withinDays notif 15 d
  | none   => false

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 2 (vigor 2019-02-02). Fee table (cents), lines a)–e). -/
inductive FeeLine | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 2 (vigor 2019-02-02). a) 100 € candidature analysis;
b) 250 € transfer documents; c) 600 € vistoria; d) 350 € ownership registo/averbamento; e) 150 € other
averbamentos, substitute pharmacist or works. -/
def fee : FeeLine → Cents
  | .a => 10000
  | .b => 25000
  | .c => 60000
  | .d => 35000
  | .e => 15000

/-- Source: Portaria 352/2012 [corpo] art. 13 n.º 2 (vigor 2025-11-05). Fee due with the documents: the
amount of art. 28 n.º 2 d) (literal reading of the cross-reference). -/
def documentsFee : Cents := fee .d

/-- Source: Portaria 352/2012 [corpo] art. 13 n.º 1 (vigor 2025-11-05). Documents a)–e) count as presented
only if all filed within 90 days of the notification and the n.º 2 fee was paid simultaneously ("sob pena de se
considerarem os documentos como não apresentados"). -/
def documentsPresented (notif : Day) (allDocs : Bool) (filedOn : Option Day) (feePaid : Cents) : Bool :=
  match filedOn with
  | some d => allDocs && withinDays notif 90 d && decide (documentsFee ≤ feePaid)
  | none   => false

/-- Source: Portaria 352/2012 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The installation right lapses if the
caução is not provided within the art. 12 period or the art. 13 documents are not presented in time. -/
def rightLapsesArt14 (caucaoOk docsOk : Bool) : Bool := !caucaoOk || !docsOk

/-- Source: Portaria 352/2012 [corpo] art. 14 n.º 2 (vigor 1900-01-01). After a lapse, if a sorteio took place,
the right passes to the next candidate in the ranking of art. 10 n.º 6, and so on; otherwise nobody inherits it.
`ranking` is that list; `failed` the candidates whose right has lapsed. -/
def nextHolder (sorteio : Bool) (ranking : List Nat) (failed : Nat → Bool) : Option Nat :=
  if sorteio then ranking.find? (fun c => !failed c) else
    match ranking with
    | c :: _ => if failed c then none else some c
    | []     => none

/-- Source: Portaria 352/2012 [corpo] art. 15 n.º 1 (vigor 1900-01-01). INFARMED analyses the documents within
15 days of the document deadline (notification + 90 days). -/
def documentAnalysisDeadline (notif : Day) : Day := notif + 90 + 15

/-- Source: Portaria 352/2012 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Failure to meet the legal requirements
for opening and operation also makes the right lapse. Combined with art. 14 n.º 1. -/
def rightLapses (caucaoOk docsOk meetsLegalRequirements : Bool) : Bool :=
  rightLapsesArt14 caucaoOk docsOk || !meetsLegalRequirements

/-- Caução paid late (day 16 after notification) makes the right lapse whatever else holds. -/
theorem late_caucao_lapses (notif : Day) (amt : Cents) (docs req : Bool) :
    rightLapses (caucaoInTime notif amt (some (notif + 16))) docs req = true := by
  simp [rightLapses, rightLapsesArt14, caucaoInTime, withinDays]

/-- Documents filed on time without the n.º 2 fee are "não apresentados", hence the right lapses. -/
theorem docs_without_fee_lapse (notif d : Day) (c req : Bool) (paid : Cents) (h : paid < documentsFee) :
    rightLapses c (documentsPresented notif true (some d) paid) req = true := by
  have : ¬ documentsFee ≤ paid := Int.not_le.mpr h
  simp [rightLapses, rightLapsesArt14, documentsPresented, this]

/-- The art. 13 n.º 2 cross-reference lands on the ownership-change line (350 €), not on any document-analysis
line for an opening procedure. -/
theorem art13_fee_is_ownership_change_line : documentsFee = 35000 ∧ documentsFee ≠ fee .a ∧
    documentsFee ≠ fee .b := by decide

/-! ## Art. 17 — notification of the holder; designation -/

/-- Source: Portaria 352/2012 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Notification of the installation period
and of the designation decision within 5 days of the art. 15 n.º 1 deliberation; per n.º 2 the caução is
returned on that same occasion. -/
def holderNotificationInTime (deliberacao notif : Day) : Bool :=
  deliberacao ≤ notif && notif ≤ deliberacao + 5

/-- Source: Portaria 352/2012 [corpo] art. 17 n.º 3 (vigor 1900-01-01). If none of the proposed designations
is approved, the holder must file a new request within 10 days, and (n.º 4) INFARMED decides within 10 days. -/
def designationDeadlines (notif : Day) (anyApproved : Bool) : Option (Day × Day) :=
  if anyApproved then none else some (notif + 10, notif + 10 + 10)

/-! ## Arts. 18–19 — installation, vistoria, alvará -/

/-- Source: Portaria 352/2012 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Installation period: one year from the
art. 17 n.º 1 notification (`anoDias` = length of that year), or (n.º 3) a shorter period fixed in the aviso in
justified cases, plus (n.º 4) an extension of at most 60 days granted on a reasoned request. -/
def installationBudget (anoDias : Nat) (shorterInAviso : Option Nat) (extension : Nat) : Nat :=
  let base := match shorterInAviso with
    | some k => min k anoDias
    | none   => anoDias
  base + min extension 60

/-- Source: Portaria 352/2012 [corpo] art. 19 n.º 6 (vigor 2025-11-05). After a failed vistoria the period
restarts with the difference between the total period and the time elapsed until the first vistoria request
(art. 18 n.º 6: the period is suspended by that request). -/
def remainingAfterFailedVistoria (budget elapsedToFirstRequest : Nat) : Nat :=
  budget - elapsedToFirstRequest

/-- Source: Portaria 352/2012 [corpo] art. 18 n.º 5 (vigor 1900-01-01). The holder's right ceases (and a new
procedure is opened) if the period runs out without a vistoria request. `usedDays` = days of the period consumed
without a pending vistoria request (time is suspended while a request is pending, n.º 6). -/
def rightCeasesArt18 (budget usedDays : Nat) (vistoriaRequested : Bool) : Bool :=
  !vistoriaRequested && budget < usedDays

/-- Source: Portaria 352/2012 [corpo] art. 19 n.º 2 (vigor 2025-11-05). The vistoria request counts only if the
art. 28 n.º 2 c) fee (600 €) is paid with it. -/
def vistoriaRequestValid (feePaid : Cents) : Bool := decide (fee .c ≤ feePaid)

/-- Source: Portaria 352/2012 [corpo] art. 19 n.º 3 (vigor 2025-11-05). INFARMED's deadlines: vistoria within 30
days of the request; (n.º 4) alvará within 10 days of a passed vistoria. -/
def vistoriaDeadlines (request vistoria : Day) : Day × Day := (request + 30, vistoria + 10)

/-- Source: Portaria 352/2012 [corpo] art. 19 n.º 7 (vigor 2025-11-05). The pharmacy must open within 20 days of
the notification that the alvará was issued; otherwise (n.º 8) the right lapses and a new procedure opens. -/
def rightLapsesArt19 (alvaraNotif : Day) (openedOn : Option Day) : Bool :=
  match openedOn with
  | some d => !withinDays alvaraNotif 20 d
  | none   => true

/-- The longest possible installation period is one year plus 60 days. -/
theorem installation_budget_max (ano k e : Nat) (s : Option Nat) (h : s = none ∨ s = some k) :
    installationBudget ano s e ≤ ano + 60 := by
  rcases h with h | h <;> subst h <;> simp [installationBudget] <;> omega

/-- A failed vistoria never extends the overall period: time used before plus time remaining equals the
budget (when the first request came in time). -/
theorem restart_preserves_budget (b u : Nat) (h : u ≤ b) :
    u + remainingAfterFailedVistoria b u = b := by
  simp [remainingAfterFailedVistoria]; omega

/-- A request filed on the last day leaves zero days after a failed vistoria. -/
theorem last_day_request_leaves_nothing (b : Nat) : remainingAfterFailedVistoria b b = 0 := by
  simp [remainingAfterFailedVistoria]

/-! ## Arts. 21, 23 — transfer of location -/

/-- Source: Portaria 352/2012 [corpo] art. 21 n.º 1 (vigor 2025-11-05). Aptitude decision within 30 days of the
documents being filed, then notification to the owner within 10 days. -/
def aptitudeDeadlines (filed decision : Day) : Day × Day := (filed + 30, decision + 10)

/-- Source: Portaria 352/2012 [corpo] art. 23 n.º 1 (vigor 2025-11-05). Vistoria to the new premises must be
requested within six months (`seisMesesDias`) of the aptitude decision/selection, extendable (n.º 2) by up to 120
days; the request counts only with the 600 € fee (n.º 3); otherwise (n.º 8) the transfer authorisation lapses. -/
def transferAuthorisationLapses (decision : Day) (seisMesesDias extension : Nat)
    (requestOn : Option Day) (feePaid : Cents) : Bool :=
  match requestOn with
  | some d => !(decide (d ≤ decision + seisMesesDias + min extension 120) && vistoriaRequestValid feePaid)
  | none   => true

/-- Source: Portaria 352/2012 [corpo] art. 23 n.º 7 (vigor 2025-11-05). The pharmacy must open in the new
premises within 20 days of the notification of the alvará with the averbamento (n.º 4: vistoria within 30 days). -/
def transferOpeningInTime (alvaraNotif openedOn : Day) : Bool := withinDays alvaraNotif 20 openedOn

/-- Art. 23: once the vistoria is requested in time with the fee, the transfer authorisation cannot lapse under
this article — whatever the opening date of n.º 7 (which is not an input of n.º 8), unlike art. 19 n.º 8. -/
theorem art23_opening_delay_no_caducidade (dec d : Day) (m e : Nat) (f : Cents)
    (h1 : d ≤ dec + m) (h2 : fee .c ≤ f) :
    transferAuthorisationLapses dec m e (some d) f = false := by
  have h3 : d ≤ dec + m + min e 120 := by unfold Day at *; omega
  simp [transferAuthorisationLapses, vistoriaRequestValid, h2, h3]

/-! ## Art. 27 — five-year bar -/

/-- Source: Portaria 352/2012 [corpo] art. 27 (vigor 1900-01-01). A transfer may be requested only after five
years from opening, whatever the kind of opening. `fiveYearsAfter` = the day five years after the opening. -/
def transferRequestAllowed (fiveYearsAfter request : Day) : Bool := fiveYearsAfter ≤ request

/-! ## Art. 28 — fees and copy costs -/

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 4 (vigor 2019-02-02). Certificate or descriptive declaration:
35 € up to 2 sheets, plus 25 € per further set of up to 2 sheets (a, b); certified copies 1 € per sheet (c);
plain photocopies 0,50 € per sheet (d). -/
def certidaoCost (folhas : Nat) : Cents :=
  if folhas = 0 then 0 else 3500 + 2500 * (((folhas - 2) + 1) / 2 : Nat)

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 4 c) (vigor 2019-02-02). Certified copy of documents. -/
def certifiedCopyCost (folhas : Nat) : Cents := 100 * folhas

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 4 d) (vigor 2019-02-02). Plain photocopy. -/
def photocopyCost (folhas : Nat) : Cents := 50 * folhas

/-- Source: Portaria 352/2012 [corpo] art. 28 n.º 3 (vigor 2019-02-02). Cancellation of registos/averbamentos is
free; n.º 1: payment of the due amount is a condition for the procedure to continue. -/
def procedureMayContinue (isCancellation : Bool) (due paid : Cents) : Bool :=
  isCancellation || decide (due ≤ paid)

/-- Certificate cost table for 1–6 sheets: 35, 35, 60, 60, 85, 85 €. -/
theorem certidao_table :
    (List.range 6).map (fun n => certidaoCost (n + 1)) = [3500, 3500, 6000, 6000, 8500, 8500] := by decide

/-- A successful opening procedure costs the applicant 100 + 350 + 600 = 1 050 € in fees (art. 8 n.º 2 e),
art. 13 n.º 2, art. 19 n.º 2), with one vistoria. -/
theorem opening_fees_total : fee .a + documentsFee + fee .c = 105000 := by decide

/-! ## Art. 33 — transitional -/

/-- Source: Portaria 352/2012 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Pending procedures follow the rules in
force when they started; (n.º 2) fee-bearing acts performed after entry into force follow art. 28 n.º 2.
Returns whether the art. 28 n.º 2 amounts apply to an act. -/
def newFeesApply (entryIntoForce actDay : Day) : Bool := entryIntoForce ≤ actDay

/-- Source: Portaria 352/2012 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Fees already paid above the new amount
are refunded at the end of the procedure (the excess only). -/
def refundExcess (paid due : Cents) : Cents := if due < paid then paid - due else 0

/-- Source: Portaria 352/2012 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Applicants who have not paid must pay
within 10 days of receiving INFARMED's notification. -/
def transitionalPaymentInTime (receipt paidOn : Day) : Bool := withinDays receipt 10 paidOn

/-- Refund plus the new fee never exceeds what was paid, and restores it exactly when there was an excess. -/
theorem refund_sound (paid due : Cents) (h : 0 ≤ due) (hp : 0 ≤ paid) :
    refundExcess paid due ≤ paid ∧ (due < paid → refundExcess paid due + due = paid) := by
  unfold refundExcess Cents at *
  constructor
  · by_cases hlt : due < paid
    · rw [if_pos hlt]; omega
    · rw [if_neg hlt]; omega
  · intro hlt; simp [hlt]

end Law.Acts.Portaria_352_2012.P007
