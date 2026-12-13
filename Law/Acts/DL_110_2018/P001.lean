import Law.Common

/-!
# DL 110/2018 (Código da Propriedade Industrial) — procedural rules: representation, priority proof, formal
# examination, translations, international applications, compulsory licences, SPCs, utility models, designs

## Articles formalized
Decreto-lei: 5 (statistical report), 16 (entry into force).
Anexo (CPI): 10 (who may act, notifications, irregular acts), 14 (proof of priority), 18 (suspension of the study),
62 (documents of a patent application, English filing), 65 (biological material: deposit and access), 67 and 129
(formal examination of patents / utility models), 68 and 130 (search report), 79 (European applications filed in
Portugal), 88 (transformation of a European application), 92 (international applications), 97 (independent
inventions in an international application), 112 and 113 (compulsory licences), 118 (supplementary protection
certificates), 126 (utility-model application), 132 (utility-model examination), 186, 187, 191, 192 (designs).

## Modelling choices and readings
* Calendar: deadlines "de N meses a contar de" are `addMonths` on `Law.Date` (same day-of-month N months later, clamped
  to the last day of a shorter month). Weekend / holiday carry-over and the CPI rules on continuous counting (art. 27,
  not in this batch) are not modelled; the CPI module `Law/PropriedadeIndustrial/CPI.lean` keeps a month-only table of the
  same deadlines and is not duplicated here.
* The repeated "notify, answer, notify again" pattern of arts. 67, 129, 118, 132 and 187 is one engine (`cureRun`):
  each round has its own period (and, where the text allows, a single extension). A late or missing answer is `silent`
  (refusal); an in-time answer that is insufficient moves to the next round, and when there is none the result is
  `exhausted`. Whether an answer is sufficient is a judgment of INPI and is a `Bool` input.
* Facts that are judgment calls (the description is "sufficient", the cause is "prejudicial", a flag is "disrespectful")
  are inputs. Grounds of refusal that are judgments in the statute are `Bool` inputs of `Features192`.
* art. 118 n.º 6 "não satisfizerem as condições ... UE, nem preencherem as condições ... Código": two readings
  (`Reading118.both`, `Reading118.either`), see `reading118_both_le_either`, `reading118_differ`.
* art. 191 n.ºs 2 and 3: n.º 2 already limits INPI's analysis to the grounds "invocados pelo reclamante"; read that way
  n.º 3 is redundant (`ReadingN2.onlyInvoked`); if n.º 2 meant all grounds, n.º 3 is what carves out n.ºs 4 and 5 of art.
  192 (`ReadingN2.allGrounds`). They differ exactly on non-invoked grounds 192 n.ºs 1–3 (`n2_readings_differ`).
* art. 112: the statute does not say from when INPI's two months to decide (n.º 4) and the experts' two months (n.º 5)
  run; the start date is an input. art. 113 n.º 2: the three months run "da data da notificação"; notifications go to
  both parties and may be on different days, so both the party's own date and the later date are given
  (`appealDeadlineOwn_le_last`).
* art. 10 n.º 2 is encoded as: the person promoting the act must himself be an AOPI, lawyer or solicitor (the party in
  person cannot).
* art. 62 n.º 6 a) "de preferência" 150 words is a soft limit: `abstractWithinPreferredLength` is not a validity test.
* Entry into force (art. 16): "30 dias após a publicação" is `publication + 30` days, with publication on 2018-12-10
  (the date in the DR header). The art. 6 date (in the decree-law, not the CPI) is a parameter for art. 5.

## Findings
None. Observations that are not defects: art. 186 n.º 1 limits a multiple application to 100 products but only the
different-class case has a notification (n.º 2), so the consequence of more than 100 products in one class is not
stated there (art. 185, outside this batch, may say it).

## Left out
Art. 10 n.º 3's choice between a Portuguese address and an electronic one is not ranked by the text (`notificationAddress` prefers the
Portuguese address as one reading; the text only says "a morada ..., o endereço ... ou o número"). Art. 118 n.ºs 8 and 12 (same rules
for extensions; notification and publication of corrections) add no new condition. Art. 187 n.º 8 and art. 191 n.º 7 (notification of
the refusal/decision) are procedural.
Art. 62 n.º 3–5 (quality of claims, description and drawings: open-textured), the contents of the art. 61 n.º 3 minimum
elements and of art. 12 (other batches), art. 113 n.ºs 3–4 publication mechanics beyond the effect condition, the
fees themselves (portaria).
-/

namespace Law.Acts.DL_110_2018.P001

open Law

/-! ## Calendar helpers -/

/-- `t` plus `n` calendar months: same day of the month, clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` plus `n` years. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Adding more months never gives an earlier date (for valid days of month). -/
theorem addMonths_mono (t : Date) (n k : Nat) (h : n ≤ k) : addMonths t n ≤ addMonths t k := by
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · exact Nat.le_refl _
  have h1 := daysInMonth_le ((t.y * 12 + (t.m - 1) + n) / 12) ((t.y * 12 + (t.m - 1) + n) % 12 + 1)
  have h2 := daysInMonth_le ((t.y * 12 + (t.m - 1) + k) / 12) ((t.y * 12 + (t.m - 1) + k) % 12 + 1)
  show (addMonths t n).key ≤ (addMonths t k).key
  unfold addMonths Date.key
  simp only []
  omega

/-- A day-of-month in 1..31 and a month in 1..12 (what the calendar lemmas need). -/
def okDate (t : Date) : Prop := 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31

/-- Adding the same number of months to a later date never gives an earlier date. -/
theorem addMonths_mono_date (t u : Date) (n : Nat) (ht : okDate t) (hu : okDate u) (h : t ≤ u) :
    addMonths t n ≤ addMonths u n := by
  obtain ⟨t1, t2, t3⟩ := ht
  obtain ⟨u1, u2, u3⟩ := hu
  have h1 := daysInMonth_le ((t.y * 12 + (t.m - 1) + n) / 12) ((t.y * 12 + (t.m - 1) + n) % 12 + 1)
  have h2 := daysInMonth_le ((u.y * 12 + (u.m - 1) + n) / 12) ((u.y * 12 + (u.m - 1) + n) % 12 + 1)
  have hk : t.key ≤ u.key := h
  unfold Date.key at hk
  show (addMonths t n).key ≤ (addMonths u n).key
  rcases Nat.lt_or_ge (t.y * 12 + (t.m - 1) + n) (u.y * 12 + (u.m - 1) + n) with hlt | hge
  · unfold addMonths Date.key
    simp only []
    omega
  · have heq : t.y * 12 + (t.m - 1) + n = u.y * 12 + (u.m - 1) + n := by omega
    unfold addMonths Date.key
    simp only [heq]
    omega

/-- `d` falls inside the period of `months` months that starts at `start`. -/
def within (start : Date) (months : Nat) (d : Date) : Prop := d ≤ addMonths start months

instance (s : Date) (n : Nat) (d : Date) : Decidable (within s n d) := by unfold within; infer_instance

/-- Monotone: lengthening a period never makes an in-time act late. -/
theorem within_mono (s : Date) (n k : Nat) (d : Date) (h : n ≤ k) (hw : within s n d) : within s k d := by
  unfold within at *
  exact Nat.le_trans hw (addMonths_mono s n k h)

/-- A translation / correction answer is in time when it exists and falls inside the period. -/
def inTime (start : Date) (months : Nat) (d : Option Date) : Bool :=
  match d with
  | some x => decide (within start months x)
  | none => false

/-! ## The notify-and-answer engine used by arts. 67, 118, 129, 132, 187 -/

/-- One notification round: when INPI notified, when (if ever) the applicant answered, whether the answer sufficed,
and whether the single allowed extension was granted. -/
structure Round where
  notified : Date
  response : Option Date
  adequate : Bool
  extended : Bool

inductive CureResult
  | accepted   -- an in-time answer cured everything
  | silent     -- no answer, or an answer after the period
  | exhausted  -- in-time but insufficient answers and no further notification is provided for / issued
  deriving DecidableEq, Repr

/-- `ps` lists, for each possible round, the base period and the maximum extension in months. -/
def cureRun : List (Nat × Nat) → List Round → CureResult
  | [], _ => .exhausted
  | _ :: _, [] => .exhausted
  | (base, ext) :: ps, r :: rs =>
      match r.response with
      | none => .silent
      | some d =>
          if d ≤ addMonths r.notified (base + (if r.extended then ext else 0)) then
            (if r.adequate then .accepted else cureRun ps rs)
          else .silent

/-- An answer after the period of the first round is a failure, whatever else happens. -/
theorem cureRun_late (p : Nat × Nat) (ps : List (Nat × Nat)) (r : Round) (rs : List Round) (d : Date)
    (hr : r.response = some d) (hl : ¬ d ≤ addMonths r.notified (p.1 + (if r.extended then p.2 else 0))) :
    cureRun (p :: ps) (r :: rs) = .silent := by
  obtain ⟨b, e⟩ := p
  simp [cureRun, hr, hl]

/-- Only as many rounds as the statute provides for can matter. -/
theorem cureRun_truncate (ps : List (Nat × Nat)) (rs : List Round) :
    cureRun ps rs = cureRun ps (rs.take ps.length) := by
  induction ps generalizing rs with
  | nil => simp [cureRun]
  | cons p ps ih =>
      cases rs with
      | nil => simp [cureRun]
      | cons r rs =>
          obtain ⟨b, e⟩ := p
          simp only [cureRun, List.length_cons, List.take_succ_cons]
          cases r.response with
          | none => rfl
          | some d =>
              simp only [ih rs]

/-- Longest time (months) the rounds of `ps` can take, with every extension used. -/
def maxMonths (ps : List (Nat × Nat)) : Nat := (ps.map fun p => p.1 + p.2).foldl (· + ·) 0

/-! ## Decreto-lei, arts. 5 and 16 -/

/-- Date of publication of DL 110/2018 in the Diário da República. -/
def publication : Date := ⟨2018, 12, 10⟩

/-- Source: DL 110/2018 [decreto] art. 5 (vigor 1900-01-01). The DGPJ report is due after one year from the entry into force of art. 6 n.º 1 (a parameter). -/
def statisticalReportMayBePresented (entryArt6 today : Date) : Prop := addYears entryArt6 1 < today

instance (e t : Date) : Decidable (statisticalReportMayBePresented e t) := by
  unfold statisticalReportMayBePresented; infer_instance

/-- Groups of provisions with a distinct entry into force in art. 16. -/
inductive Provision
  | art4            -- art. 4 of the decree-law
  | tradeSecrets    -- CPI provisions on trade secrets
  | otherCPI        -- the remaining CPI provisions and the amendment to the LOSJ (Lei 62/2013)
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [decreto] art. 16 n.º 1, 2, 3 (vigor 1900-01-01). Date from which each group of provisions is in force. -/
def entryIntoForce : Provision → Date
  | .art4 => Date.addDays publication 30
  | .tradeSecrets => ⟨2019, 1, 1⟩
  | .otherCPI => ⟨2019, 7, 1⟩

/-- Source: DL 110/2018 [decreto] art. 16 n.º 1, 2, 3 (vigor 1900-01-01). A provision is in force on `d` iff its entry date is not after `d`. -/
def inForce (p : Provision) (d : Date) : Prop := entryIntoForce p ≤ d

/-- art. 4 first, then trade secrets, then the rest of the CPI; art. 4 is in force on 2019-01-09, so a week after
the trade-secret rules start nothing else of the CPI is in force yet. -/
theorem entry_order :
    entryIntoForce .art4 = ⟨2019, 1, 9⟩ ∧ entryIntoForce .tradeSecrets < entryIntoForce .otherCPI
      ∧ entryIntoForce .tradeSecrets < entryIntoForce .art4 := by
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

/-- The art. 4 rule is in force 8 days after the trade-secret rules but 173 days before the rest of the CPI. -/
theorem otherCPI_not_before_art4 (d : Date) (h : inForce .otherCPI d) : inForce .art4 d := by
  unfold inForce at *
  have : entryIntoForce .art4 ≤ entryIntoForce .otherCPI := by decide
  exact Nat.le_trans this h

/-! ## Art. 10 — who may promote acts -/

/-- A person who wants to act in a proceeding before INPI. -/
structure Actor where
  isInterested : Bool          -- the interested party / right-holder himself
  establishedInPT : Bool       -- established or domiciled in Portugal
  isAOPI : Bool                -- agente oficial da propriedade industrial
  isLawyerOrSolicitor : Bool   -- advogado ou solicitador (constituído)
  hasProcuracao : Bool

/-- Source: DL 110/2018 [anexo] art. 10 n.º 1 a) b) c) d) (vigor 1900-01-01). Who may promote the acts and terms of a proceeding. -/
def canPromote (a : Actor) : Bool :=
  (a.isInterested && a.establishedInPT)
  || (a.establishedInPT && !a.isAOPI && !a.isLawyerOrSolicitor && a.hasProcuracao)
  || (a.isInterested && !a.establishedInPT)
  || a.isAOPI
  || a.isLawyerOrSolicitor

/-- Source: DL 110/2018 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Annulment, nullity and lapse proceedings before INPI need an AOPI, lawyer or solicitor. -/
def canPromoteRestricted (a : Actor) : Bool :=
  canPromote a && (a.isAOPI || a.isLawyerOrSolicitor)

/-- Source: DL 110/2018 [anexo] art. 10 n.º 3 (vigor 1900-01-01). A party established abroad acting in person must give a Portuguese address, or an e-mail address or fax number. -/
def contactRequirementMet (a : Actor) (hasPTAddress hasEmailOrFax : Bool) : Bool :=
  if a.isInterested && !a.establishedInPT then hasPTAddress || hasEmailOrFax else true

/-- Source: DL 110/2018 [anexo] art. 10 n.º 6, 7 (vigor 1900-01-01). Notifications go to the last mandatary that intervened, unless the applicant says otherwise; with no mandatary they go to the party. -/
def notificationRecipient (mandataries : List Nat) (applicantOverride : Option Nat) : Option Nat :=
  match applicantOverride with
  | some m => some m
  | none => mandataries.getLast?

/-- Source: DL 110/2018 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The persons referred to in n.ºs 1 to 3 (those who may promote acts) can always inspect the file and, on request, obtain authenticated copies. -/
def mayInspectFileAndGetCopies (a : Actor) : Bool := canPromote a

/-- Source: DL 110/2018 [anexo] art. 10 n.º 5 (vigor 1900-01-01). In the n.º 3 cases notifications are sent, for all legal purposes, to the Portuguese address, e-mail or fax indicated (a Portuguese address if given, otherwise the electronic one). -/
def notificationAddress (ptAddress electronicAddress : Option Nat) : Option Nat :=
  match ptAddress with
  | some a => some a
  | none => electronicAddress

/-- Effect of an irregular or omitted act (n.º 8). -/
structure ActEffect where
  effective : Bool
  keepsDate : Bool
  keepsPriority : Bool
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 10 n.º 8 (vigor 1900-01-01). The party is notified to cure within one month, non-extendable; failing that the act is ineffective, but the filing date and priorities are not lost. -/
def irregularAct (notified : Date) (cured : Option Date) : ActEffect :=
  ⟨inTime notified 1 cured, true, true⟩

/-- A foreigner acting in person is the only non-professional who can act without a procuração in Portugal... and
conversely, outside Portugal only the interested person or a professional can promote acts. -/
theorem abroad_only_self_or_professional (a : Actor) (h : a.establishedInPT = false) :
    canPromote a = true ↔ (a.isInterested = true ∨ a.isAOPI = true ∨ a.isLawyerOrSolicitor = true) := by
  obtain ⟨i, e, p, l, c⟩ := a
  simp at h
  subst h
  cases i <;> cases p <;> cases l <;> simp [canPromote]

/-- In Portugal a third party who is no professional can act only with a procuração. -/
theorem local_third_party_needs_procuracao (a : Actor) (hi : a.isInterested = false) (he : a.establishedInPT = true)
    (hp : a.isAOPI = false) (hl : a.isLawyerOrSolicitor = false) : canPromote a = a.hasProcuracao := by
  obtain ⟨i, e, p, l, c⟩ := a
  simp at hi he hp hl
  subst hi he hp hl
  cases c <;> simp [canPromote]

/-- An act under n.º 2 can never be promoted by a party acting alone. -/
theorem restricted_needs_professional (a : Actor) (h : canPromoteRestricted a = true) :
    a.isAOPI = true ∨ a.isLawyerOrSolicitor = true := by
  simp [canPromoteRestricted] at h
  exact h.2

/-- Irregularities never cost the filing date or the priority, only the act. -/
theorem irregularAct_keeps (n : Date) (c : Option Date) :
    (irregularAct n c).keepsDate = true ∧ (irregularAct n c).keepsPriority = true := by
  simp [irregularAct]

/-! ## Translations and extensions (arts. 62 n.º 7, 126 n.º 4) -/

/-- Portuguese translation of a document filed in English: one month from notification, extendable once by the same period. -/
def translationInTime (notified : Date) (extended : Bool) (delivered : Option Date) : Bool :=
  inTime notified (1 + if extended then 1 else 0) delivered

/-- The extension can only help: an in-time translation stays in time. -/
theorem translationInTime_mono (n : Date) (d : Option Date) (h : translationInTime n false d = true) :
    translationInTime n true d = true := by
  cases d with
  | none => simp [translationInTime, inTime] at h
  | some x =>
      simp only [translationInTime, inTime, decide_eq_true_eq] at h ⊢
      exact within_mono n _ _ x (by simp) h

/-! ## Art. 14 — proof of the right of priority -/

/-- Source: DL 110/2018 [anexo] art. 14 n.º 1, 2 (vigor 1900-01-01). Deadline to present the copy of the first application: two months from the notification, extendable once by one month. -/
def priorityProofDeadline (notified : Date) (extended : Bool) : Date :=
  addMonths notified (2 + if extended then 1 else 0)

/-- Source: DL 110/2018 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The priority claimed is kept iff the documents are presented in time (INPI only asks when it wants proof). -/
def priorityKept (inpiRequested : Bool) (notified : Date) (extended : Bool) (delivered : Option Date) : Bool :=
  !inpiRequested || inTime notified (2 + if extended then 1 else 0) delivered

/-- Source: DL 110/2018 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Presenting the copy within the deadlines costs no fee (fee in cents). -/
def priorityProofFee (inTimeOK : Bool) (ordinaryFee : Int) : Int := if inTimeOK then 0 else ordinaryFee

theorem priorityKept_extension_helps (n : Date) (d : Option Date) :
    priorityKept true n false d = true → priorityKept true n true d = true := by
  cases d with
  | none => simp [priorityKept, inTime]
  | some x =>
      simp only [priorityKept, inTime, Bool.not_true, Bool.false_or, decide_eq_true_eq]
      intro h
      exact within_mono n _ _ x (by simp) h

/-- A missing document always loses the priority once INPI has asked for proof. -/
theorem priority_lost_if_nothing (n : Date) (e : Bool) : priorityKept true n e none = false := by
  simp [priorityKept, inTime]

/-! ## Art. 18 — suspension of the study -/

/-- Source: DL 110/2018 [anexo] art. 18 n.º 1 (vigor 1900-01-01). A suspension on request lasts at most six months, cannot be extended, and needs the other party's agreement where there is one. -/
def requestSuspensionValid (hasCounterparty counterpartyAgrees : Bool) (months : Nat) (isExtension : Bool) : Bool :=
  decide (months ≤ 6) && !isExtension && (!hasCounterparty || counterpartyAgrees)

/-- Source: DL 110/2018 [anexo] art. 18 n.º 2 (vigor 1900-01-01). While a prejudicial cause exists (on request or ex officio) the study may be suspended for exactly that period; whether it is prejudicial is a judgment. -/
def suspendedByCause (causeIsPrejudicial : Bool) (causeStart causeEnd t : Date) : Bool :=
  causeIsPrejudicial && decide (causeStart ≤ t) && decide (t ≤ causeEnd)

theorem request_suspension_cap (c a : Bool) (m : Nat) (e : Bool) (h : requestSuspensionValid c a m e = true) : m ≤ 6 := by
  simp [requestSuspensionValid] at h
  exact h.1.1

/-- A suspension granted on request cannot be renewed, but the n.º 2 suspension has no length limit: for any bound
there is a cause longer than it. -/
theorem cause_suspension_unbounded (N : Nat) :
    ∃ s e : Date, s ≤ e ∧ suspendedByCause true s e e = true ∧ N < e.key - s.key := by
  refine ⟨⟨2000, 1, 1⟩, ⟨2000 + N + 1, 1, 1⟩, ?_, ?_, ?_⟩
  · show Date.key _ ≤ Date.key _
    simp only [Date.key]; omega
  · have h1 : (⟨2000, 1, 1⟩ : Date) ≤ ⟨2000 + N + 1, 1, 1⟩ := by
      show Date.key _ ≤ Date.key _
      simp only [Date.key]; omega
    have h2 : ∀ x : Date, x ≤ x := fun x => Nat.le_refl x.key
    simp [suspendedByCause, h1, h2]
  · simp only [Date.key]; omega

/-! ## Art. 62 — documents of the patent application -/

inductive Lang
  | pt | en | other
  deriving DecidableEq, Repr

/-- The elements of art. 62 n.º 1 and their languages. -/
structure PatentDocs where
  hasClaims : Bool
  hasDescription : Bool
  drawingsNeeded : Bool       -- needed "para a perfeita compreensão da descrição" (judgment)
  hasDrawings : Bool
  hasAbstract : Bool
  claimsLang : Lang
  descriptionLang : Lang
  abstractLang : Lang

/-- Source: DL 110/2018 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Claims, description, necessary drawings and abstract must be attached. -/
def docsComplete (d : PatentDocs) : Bool :=
  d.hasClaims && d.hasDescription && d.hasAbstract && (!d.drawingsNeeded || d.hasDrawings)

/-- Source: DL 110/2018 [anexo] art. 62 n.º 1, 7 (vigor 1900-01-01). The elements must be in Portuguese, or in English subject to a later Portuguese translation. -/
def languagesAcceptable (d : PatentDocs) : Bool :=
  d.claimsLang != .other && d.descriptionLang != .other && d.abstractLang != .other

/-- Source: DL 110/2018 [anexo] art. 62 n.º 7 (vigor 1900-01-01). INPI must notify for a Portuguese translation iff some element is in English. -/
def translationRequired (d : PatentDocs) : Bool :=
  d.claimsLang == .en || d.descriptionLang == .en || d.abstractLang == .en

/-- Source: DL 110/2018 [anexo] art. 62 n.º 7 (vigor 1900-01-01). The application is rejected unless the translation arrives within one month (extendable once by one month). -/
def translationSaves62 (d : PatentDocs) (notified : Date) (extended : Bool) (delivered : Option Date) : Bool :=
  !translationRequired d || translationInTime notified extended delivered

/-- Source: DL 110/2018 [anexo] art. 62 n.º 6 a) (vigor 1900-01-01). The abstract preferably has no more than 150 words (soft limit, not a validity condition). -/
def abstractWithinPreferredLength (words : Nat) : Bool := decide (words ≤ 150)

/-- Source: DL 110/2018 [anexo] art. 62 n.º 6 b) (vigor 1900-01-01). The abstract never counts for the scope of protection. -/
def abstractCountsForScope : Bool := false

/-- An all-Portuguese application never needs a translation. -/
theorem portuguese_needs_no_translation (d : PatentDocs) (h1 : d.claimsLang = .pt) (h2 : d.descriptionLang = .pt)
    (h3 : d.abstractLang = .pt) (n : Date) (e : Bool) (x : Option Date) : translationSaves62 d n e x = true := by
  simp [translationSaves62, translationRequired, h1, h2, h3]

/-! ## Art. 65 — biological material -/

/-- Source: DL 110/2018 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Where the material is not public and cannot be described so that it can be carried out, the description is sufficient only if it was deposited by the filing date in a recognised institution, the application gives the known characteristics, and names the institution and number. -/
def depositSufficiency (materialPublic describableEnough : Bool) (depositDate filing : Date) (recognised infoGiven institutionAndNumberGiven : Bool)
    (ordinarilySufficient : Bool) : Bool :=
  if !materialPublic && !describableEnough then
    decide (depositDate ≤ filing) && recognised && infoGiven && institutionAndNumberGiven
  else ordinarilySufficient

inductive AccessStage
  | beforePublication
  | betweenPublicationAndGrant
  | afterGrant
  deriving DecidableEq, Repr

structure SampleRequester where
  entitledByNationalLaw : Bool
  isIndependentExpert : Bool

/-- Source: DL 110/2018 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Who is entitled to a sample at each stage; between publication and grant, if the depositor asked, only an independent expert. -/
def sampleEntitled (stage : AccessStage) (depositorAskedExpertOnly : Bool) (r : SampleRequester) : Bool :=
  match stage with
  | .beforePublication => r.entitledByNationalLaw
  | .betweenPublicationAndGrant => if depositorAskedExpertOnly then r.isIndependentExpert else true
  | .afterGrant => true

/-- Source: DL 110/2018 [anexo] art. 65 n.º 3 (vigor 1900-01-01). The sample is handed over only if the requester undertakes not to pass it on and to use it only experimentally (unless waived). -/
def sampleDelivered (entitled undertakingGiven undertakingWaived : Bool) : Bool :=
  entitled && (undertakingGiven || undertakingWaived)

/-- Source: DL 110/2018 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Where the application is refused or withdrawn, at the depositor's request access is limited to an independent expert for 20 years from the filing date. -/
def expertOnlyAfterRefusal (refusedOrWithdrawn depositorRequested : Bool) (filing today : Date) : Bool :=
  refusedOrWithdrawn && depositorRequested && decide (today ≤ addYears filing 20)

/-- Source: DL 110/2018 [anexo] art. 65 n.º 5 (vigor 1900-01-01). The depositor's expert-only requests must come before the technical preparations for publication are concluded. -/
def expertRequestTimely (requestDate preparationsConcluded : Date) : Bool := decide (requestDate ≤ preparationsConcluded)

/-- Source: DL 110/2018 [anexo] art. 65 n.º 6, 7 (vigor 1900-01-01). A new deposit is allowed when the material is no longer available, under the Budapest Treaty conditions, with a signed declaration of identity. -/
def newDepositValid (materialUnavailable underBudapestConditions signedIdentityDeclaration : Bool) : Bool :=
  materialUnavailable && underBudapestConditions && signedIdentityDeclaration

/-- After the grant, access is open to everybody who gives the undertaking, independently of any request by the depositor. -/
theorem after_grant_open (b : Bool) (r : SampleRequester) : sampleEntitled .afterGrant b r = true := rfl

/-- The depositor's request can take away access from somebody who had it before publication: a person entitled
under national law (not an expert) is entitled before publication but not between publication and grant. -/
theorem depositor_request_narrows :
    ∃ r : SampleRequester, sampleEntitled .beforePublication true r = true
      ∧ sampleEntitled .betweenPublicationAndGrant true r = false :=
  ⟨⟨true, false⟩, rfl, rfl⟩

/-- Without a depositor request, access never narrows from one stage to the next. -/
theorem access_widens (r : SampleRequester) :
    (sampleEntitled .beforePublication false r = true → sampleEntitled .betweenPublicationAndGrant false r = true)
    ∧ (sampleEntitled .betweenPublicationAndGrant false r = true → sampleEntitled .afterGrant false r = true) :=
  ⟨fun _ => rfl, fun _ => rfl⟩

/-! ## Arts. 67 and 129 — formal examination; arts. 68 and 130 — search report -/

/-- Rounds of arts. 67 and 129: two months (improrrogável), then one month (improrrogável). -/
def formalExamRounds : List (Nat × Nat) := [(2, 0), (1, 0)]

/-- Source: DL 110/2018 [anexo] art. 67 n.º 1 (vigor 1900-01-01). The formal examination of a patent application is made within two months of filing. -/
def patentFormalExamDue (filing : Date) : Date := addMonths filing 2

/-- Source: DL 110/2018 [anexo] art. 67 n.º 2, 3, 4, 5 (vigor 1900-01-01). Whether a patent application with defects is published (cured in the two-month and, if still insufficient, the one-month round) or refused. -/
def patentFormalExamPublished (defects : Bool) (rounds : List Round) : Bool :=
  !defects || cureRun formalExamRounds rounds == .accepted

/-- Source: DL 110/2018 [anexo] art. 129 n.º 1 (vigor 1900-01-01). The formal examination of a utility-model application is made within two months of filing. -/
def umFormalExamDue (filing : Date) : Date := addMonths filing 2

/-- Source: DL 110/2018 [anexo] art. 129 n.º 2, 3, 4, 5 (vigor 1900-01-01). Same engine for utility models: two months, then one month, both improrrogável; otherwise refusal. -/
def umFormalExamPublished (defects : Bool) (rounds : List Round) : Bool :=
  !defects || cureRun formalExamRounds rounds == .accepted

/-- The search must follow the formal examination and be made at most 10 months after filing. -/
def searchTimely (filing examDate searchDate : Date) : Bool :=
  decide (examDate ≤ searchDate) && decide (within filing 10 searchDate)

/-- Source: DL 110/2018 [anexo] art. 68 n.º 1, 2 (vigor 1900-01-01). Patent search report: after the formal examination, within 10 months of filing; the report is non-binding. -/
def patentSearchTimely (filing examDate searchDate : Date) : Bool := searchTimely filing examDate searchDate

/-- Source: DL 110/2018 [anexo] art. 130 n.º 1, 2 (vigor 1900-01-01). Utility-model search report: same rule, 10 months from filing, non-binding. -/
def umSearchTimely (filing examDate searchDate : Date) : Bool := searchTimely filing examDate searchDate

/-- Source: DL 110/2018 [anexo] art. 68 n.º 2 (vigor 1900-01-01). The search report does not bind (patentability remains for the examination). -/
def searchReportBinding : Bool := false

/-- The applicant's total time to cure formal defects is at most three months after the first notification (plus the
gap before the second one). -/
theorem formal_exam_max_three_months : maxMonths formalExamRounds = 3 := by decide

/-- Arts. 67 and 129 are the same rule. -/
theorem patent_um_formal_same (d : Bool) (r : List Round) : patentFormalExamPublished d r = umFormalExamPublished d r := rfl

/-- A first answer after the two months ends the application, even if a second round was planned. -/
theorem formal_exam_late_first_answer (r : Round) (rs : List Round) (d : Date) (hr : r.response = some d)
    (hl : ¬ d ≤ addMonths r.notified 2) : patentFormalExamPublished true (r :: rs) = false := by
  have := cureRun_late (2, 0) [(1, 0)] r rs d hr (by simpa using hl)
  simp [patentFormalExamPublished, formalExamRounds, this]

/-! ## Art. 79 — European applications filed in Portugal -/

/-- Source: DL 110/2018 [anexo] art. 79 n.º 1 (vigor 1900-01-01). May be written in any language of the European Patent Convention. -/
def epLanguageAllowed (isEpcLanguage : Bool) : Bool := isEpcLanguage

/-- Source: DL 110/2018 [anexo] art. 79 n.º 2 (vigor 1900-01-01). A Portuguese translation of description, claims, abstract and a copy of the drawings is required if the language is not Portuguese, unless the application claims the priority of an earlier Portuguese application. -/
def epTranslationRequired (inPortuguese claimsPortuguesePriority : Bool) : Bool :=
  !inPortuguese && !claimsPortuguesePriority

/-- Source: DL 110/2018 [anexo] art. 79 n.º 3 (vigor 1900-01-01). The translation is due at INPI within one month from the filing date of the European application in Portugal. -/
def epTranslationDeadline (filing : Date) : Date := addMonths filing 1

/-- Source: DL 110/2018 [anexo] art. 79 n.º 2, 3 (vigor 1900-01-01). The translation duty is met when none is required or it is delivered within the month. -/
def epTranslationSatisfied (inPortuguese claimsPortuguesePriority : Bool) (filing : Date) (delivered : Option Date) : Bool :=
  !epTranslationRequired inPortuguese claimsPortuguesePriority || inTime filing 1 delivered

/-- Claiming a Portuguese priority removes the translation duty entirely. -/
theorem ep_priority_exempts (p : Bool) (f : Date) (d : Option Date) : epTranslationSatisfied p true f d = true := by
  simp [epTranslationSatisfied, epTranslationRequired]

/-! ## Art. 88 — transformation of a European application -/

inductive EPStatus
  | pending | withdrawn | deemedWithdrawn | refused | revoked
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 88 n.º 1, 2, 3 (vigor 1900-01-01). Transformation is possible in the cases of the EPC, and also when the application was withdrawn, deemed withdrawn or refused, or the patent revoked. -/
def transformationPossible (casePermittedByEPC : Bool) (s : EPStatus) : Bool :=
  casePermittedByEPC || s != .pending

/-- Source: DL 110/2018 [anexo] art. 88 n.º 4 (vigor 1900-01-01). The application is a national application from the day INPI receives the request. -/
def nationalFrom (requestReceived : Date) : Date := requestReceived

/-- Source: DL 110/2018 [anexo] art. 88 n.º 5 (vigor 1900-01-01). The national application gets the date of the European one (and its priority) unless the EPC does not allow it (then the statute gives no date). -/
def attributedFilingDate (epDate : Date) (attributionAdmissibleUnderEPC : Bool) : Option Date :=
  if attributionAdmissibleUnderEPC then some epDate else none

/-- Source: DL 110/2018 [anexo] art. 88 n.º 6 (vigor 1900-01-01). Refused if, within two months of the request, the national fees are not paid or, where required, the Portuguese translation is not filed. -/
def transformedApplicationRefused (requestReceived : Date) (feesPaid : Option Date) (translationRequired : Bool)
    (translationFiled : Option Date) : Bool :=
  !inTime requestReceived 2 feesPaid || (translationRequired && !inTime requestReceived 2 translationFiled)

theorem transformation_after_withdrawal (c : Bool) :
    transformationPossible c .withdrawn = true ∧ transformationPossible c .refused = true
      ∧ transformationPossible c .revoked = true := by
  simp [transformationPossible]

/-- The two-month window is the same for fees and translation: a late translation refuses even if fees were paid. -/
theorem transformed_late_translation (r : Date) (f : Option Date) (t : Option Date) (h : inTime r 2 t = false) :
    transformedApplicationRefused r f true t = true := by
  simp [transformedApplicationRefused, h]

/-! ## Art. 92 — international applications -/

inductive Venue
  | inpi | epo | wipo
  deriving DecidableEq, Repr

inductive IntLang
  | pt | fr | en | de | other
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Applicants domiciled in Portugal may file at INPI, the EPO or WIPO; for other applicants the article says nothing (`none`). -/
def venueAllowed (domiciledInPT : Bool) (_v : Venue) : Option Bool := if domiciledInPT then some true else none

/-- Source: DL 110/2018 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Without a claimed priority from an earlier Portuguese application the application must be filed at INPI, or it has no effects in Portugal. -/
def effectsInPortugal (claimsPortuguesePriority : Bool) (v : Venue) : Bool :=
  claimsPortuguesePriority || v == .inpi

/-- Source: DL 110/2018 [anexo] art. 92 n.º 4, 5 (vigor 1900-01-01). The transmission fee is due on top of the PCT fees and must be paid within one month of receipt. -/
def transmissionFeeInTime (received : Date) (paid : Option Date) : Bool := inTime received 1 paid

/-- Source: DL 110/2018 [anexo] art. 92 n.º 6 (vigor 1900-01-01). Applications filed at INPI as receiving office may be in Portuguese, French, English or German. -/
def receivingOfficeLanguageOk (l : IntLang) : Bool := l != .other

/-- Source: DL 110/2018 [anexo] art. 92 n.º 7, 8 (vigor 1900-01-01). A Portuguese-language application needs a translation into one of the other languages within one month of receipt; later it can still be supplied against the PCT surcharge. -/
def otherLanguageTranslationStatus (l : IntLang) (received : Date) (delivered : Option Date) : Option Bool :=
  -- none: no duty; some false: in time; some true: delivered late, surcharge due (or missing)
  if l == .pt then some (!inTime received 1 delivered) else none

/-- Source: DL 110/2018 [anexo] art. 92 n.º 9 (vigor 1900-01-01). A Portuguese translation of description, claims, abstract and drawings is required unless the application claims the priority of an earlier Portuguese application for the same invention. -/
def portugueseTranslationRequired (claimsPortuguesePriorityForSameInvention : Bool) : Bool :=
  !claimsPortuguesePriorityForSameInvention

/-- Filing at the EPO or WIPO is allowed (n.º 1) but produces effects in Portugal only with a Portuguese priority (n.º 2). -/
theorem epo_wipo_need_priority (v : Venue) (hv : v ≠ .inpi) :
    venueAllowed true v = some true ∧ (effectsInPortugal false v = false) := by
  cases v <;> simp_all [venueAllowed, effectsInPortugal]

/-- Language permitted at INPI is exactly the four PCT languages named. -/
theorem lang_four : ∀ l : IntLang, receivingOfficeLanguageOk l = true ↔ l ≠ .other := by
  intro l; cases l <;> simp [receivingOfficeLanguageOk]

/-! ## Art. 97 — independent inventions -/

inductive IndepOutcome
  | applyCode       -- the decision was not well founded: the Code applies to the application
  | partWithoutEffect
  | divided
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 97 n.º 1, 2, 3 (vigor 1900-01-01). After re-examination: not well founded, the Code applies; well founded, the part not searched/examined has no effect unless division is requested within two months of the notification. -/
def indepOutcome (decisionWellFounded : Bool) (notified : Date) (divisionRequest : Option Date) : IndepOutcome :=
  if !decisionWellFounded then .applyCode
  else if inTime notified 2 divisionRequest then .divided else .partWithoutEffect

/-- Source: DL 110/2018 [anexo] art. 97 n.º 4 (vigor 1900-01-01). Each divisional application owes the fees of a national patent application. -/
def divisionalFeesDue (nDivisionals : Nat) (nationalFee : Nat) : Nat := nDivisionals * nationalFee

theorem indep_late_division (n : Date) (d : Date) (h : ¬ within n 2 d) :
    indepOutcome true n (some d) = .partWithoutEffect := by
  simp [indepOutcome, inTime, h]

/-! ## Arts. 112 and 113 — compulsory licences -/

/-- Source: DL 110/2018 [anexo] art. 112 n.º 2 (vigor 1900-01-01). Requests are examined in the order in which they were filed (smaller sequence number first). -/
def mustBeExaminedBefore (seqA seqB : Nat) : Bool := decide (seqA < seqB)

/-- Source: DL 110/2018 [anexo] art. 112 n.º 3 (vigor 1900-01-01). The patent holder has two months from the notification to answer. -/
def holderResponseDeadline (notified : Date) : Date := addMonths notified 2

/-- Source: DL 110/2018 [anexo] art. 112 n.º 4 (vigor 1900-01-01). INPI decides within two months; the statute does not say from what event, so the start is an input. -/
def inpiDecisionDeadline (start : Date) : Date := addMonths start 2

/-- Source: DL 110/2018 [anexo] art. 112 n.º 5 (vigor 1900-01-01). If granted, both parties have one month from notification to name an expert. -/
def expertNominationDeadline (notified : Date) : Date := addMonths notified 1

/-- Source: DL 110/2018 [anexo] art. 112 n.º 5 (vigor 1900-01-01). The experts agree the conditions and compensation within two months (start not stated; input). -/
def expertsAgreementDeadline (start : Date) : Date := addMonths start 2

/-- Source: DL 110/2018 [anexo] art. 113 n.º 2 (vigor 1900-01-01). A party's appeal deadline: three months from its own notification. -/
def appealDeadlineOwn (ownNotified : Date) : Date := addMonths ownNotified 3

/-- Source: DL 110/2018 [anexo] art. 113 n.º 2 (vigor 1900-01-01). Alternative reading: three months from the later of the two parties' notifications. -/
def appealDeadlineLast (notifiedA notifiedB : Date) : Date :=
  addMonths (if notifiedA ≤ notifiedB then notifiedB else notifiedA) 3

/-- Source: DL 110/2018 [anexo] art. 113 n.º 3 (vigor 1900-01-01). A favourable decision takes effect only after res judicata and registration at INPI with the fees paid. -/
def licenceEffective (favourable resJudicata registered feesPaid : Bool) : Bool :=
  favourable && resJudicata && registered && feesPaid

theorem appealDeadlineOwn_le_last (a b : Date) (ha : okDate a) (hb : okDate b) :
    appealDeadlineOwn a ≤ appealDeadlineLast a b := by
  unfold appealDeadlineOwn appealDeadlineLast
  split
  · exact addMonths_mono_date a b 3 ha hb ‹_›
  · exact Nat.le_refl _

/-- No stage of the licence process can take effect before registration. -/
theorem licence_needs_registration (f j r p : Bool) (h : licenceEffective f j r p = true) : r = true := by
  simp [licenceEffective] at h
  exact h.1.2

/-! ## Art. 118 — supplementary protection certificates -/

/-- Rounds of art. 118 n.º 3: two months, and "se justifique" a second with the same period. -/
def spcRounds : List (Nat × Nat) := [(2, 0), (2, 0)]

/-- Source: DL 110/2018 [anexo] art. 118 n.º 1 (vigor 1900-01-01). The examination is made within 12 months of the filing date. -/
def spcExamDue (filing : Date) : Date := addMonths filing 12

/-- Source: DL 110/2018 [anexo] art. 118 n.º 2, 3, 4, 5 (vigor 1900-01-01). Granted at once if the conditions are met; otherwise one or two notifications of two months; a refusal if the applicant does not comply. -/
def spcGranted (conditionsMetAtFirstExam : Bool) (rounds : List Round) : Bool :=
  conditionsMetAtFirstExam || cureRun spcRounds rounds == .accepted

inductive Reading118
  | both    -- refusal only if the product fails EU law and the Code
  | either  -- refusal if it fails either
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 118 n.º 6 (vigor 1900-01-01). Refusal of the certificate "sem prejuízo do n.º 3" when the conditions of EU law and of the Code are not satisfied, on either reading of "nem". -/
def spcRefusedOutright (rd : Reading118) (failsEU failsCode : Bool) : Bool :=
  match rd with
  | .both => failsEU && failsCode
  | .either => failsEU || failsCode

/-- Source: DL 110/2018 [anexo] art. 118 n.º 7 (vigor 1900-01-01). The publication must contain applicant, patent number, title, authorisation number and date and identification of the product, the first EEA authorisation if any, and the notice of grant with validity or refusal. -/
def spcPublicationComplete (applicant patentNo title ptAuthorisation firstEEAapplicable firstEEAauthorisation notice : Bool) : Bool :=
  applicant && patentNo && title && ptAuthorisation && (!firstEEAapplicable || firstEEAauthorisation) && notice

/-- Source: DL 110/2018 [anexo] art. 118 n.º 9 (vigor 1900-01-01). On a grounded request INPI may correct the validity period when the date of the first EEA authorisation in the application was wrong. -/
def spcCorrectOnRequest (requestGrounded firstAuthorisationDateWrong : Bool) : Bool :=
  requestGrounded && firstAuthorisationDateWrong

/-- Source: DL 110/2018 [anexo] art. 118 n.º 10 (vigor 1900-01-01). INPI may correct the period of its own motion if it miscounted. -/
def spcCorrectExOfficio (countingError : Bool) : Bool := countingError

/-- Source: DL 110/2018 [anexo] art. 118 n.º 11 (vigor 1900-01-01). The certificate may be declared null ex officio if the basic patent lapsed before the end of its term or was annulled. -/
def spcNullExOfficioPossible (basicPatentLapsedEarly basicPatentAnnulled : Bool) : Bool :=
  basicPatentLapsedEarly || basicPatentAnnulled

/-- The "both" reading is never wider than the "either" reading. -/
theorem reading118_both_le_either (a b : Bool) :
    spcRefusedOutright .both a b = true → spcRefusedOutright .either a b = true := by
  cases a <;> cases b <;> simp [spcRefusedOutright]

/-- They differ exactly when only one of the two conditions fails. -/
theorem reading118_differ (a b : Bool) :
    spcRefusedOutright .both a b ≠ spcRefusedOutright .either a b ↔ a ≠ b := by
  cases a <;> cases b <;> simp [spcRefusedOutright]

/-- At most two in-time notifications of two months: four months after the first notification. -/
theorem spc_max_four_months : maxMonths spcRounds = 4 := by decide

/-! ## Art. 126 — utility-model application -/

structure UMRequest where
  inPortuguese : Bool
  applicantDataGiven : Bool    -- name/firm, nationality, domicile/seat
  residentInPT : Bool
  hasNIF : Bool
  emailExists : Bool
  emailGiven : Bool
  titleGiven : Bool
  inventorNameAndCountry : Bool
  priorityClaimed : Bool
  priorityDataGiven : Bool     -- country, date and number of the first application
  alsoAppliedForPatent : Bool
  patentMentioned : Bool
  signed : Bool

/-- Source: DL 110/2018 [anexo] art. 126 n.º 1 a) b) c) d) e) f) (vigor 1900-01-01). The request, in Portuguese, must indicate or contain all the listed items (NIF only for residents, e-mail only if one exists, priority data only if claimed, the patent mention only if there was a patent application). -/
def umRequestComplete (r : UMRequest) : Bool :=
  r.inPortuguese && r.applicantDataGiven && (!r.residentInPT || r.hasNIF) && (!r.emailExists || r.emailGiven)
  && r.titleGiven && r.inventorNameAndCountry && (!r.priorityClaimed || r.priorityDataGiven)
  && (!r.alsoAppliedForPatent || r.patentMentioned) && r.signed

/-- Source: DL 110/2018 [anexo] art. 126 n.º 3 (vigor 1900-01-01). Minimum elements for a filing date: the applicant data of n.º 1 a) plus a description enabling a skilled person to carry out the invention, or, when priority is claimed, the number, date and office of the earlier application. -/
def umMinimumElements (r : UMRequest) (hasEnablingDescription priorityReferenceGiven : Bool) : Bool :=
  r.applicantDataGiven && (!r.residentInPT || r.hasNIF) && (!r.emailExists || r.emailGiven)
  && (hasEnablingDescription || (r.priorityClaimed && priorityReferenceGiven))

/-- Source: DL 110/2018 [anexo] art. 126 n.º 4 (vigor 1900-01-01). The document of n.º 3 may be in English; INPI notifies for a Portuguese translation within one month (extendable once by one month), or the application is rejected. -/
def umTranslationSaves (notified : Date) (extended : Bool) (delivered : Option Date) : Bool :=
  translationInTime notified extended delivered

/-- Source: DL 110/2018 [anexo] art. 126 n.º 2 (vigor 1900-01-01). Fancy names for the invention are never claimed. -/
def fancyNameIsClaimed : Bool := false

/-- A priority claim without its data makes the request incomplete, even if everything else is there. -/
theorem priority_data_needed (r : UMRequest) (h : r.priorityClaimed = true) (h2 : r.priorityDataGiven = false) :
    umRequestComplete r = false := by
  simp [umRequestComplete, h, h2]

/-- The minimum elements are never harder to meet than the whole request (given a description). -/
theorem minimum_of_complete (r : UMRequest) (h : umRequestComplete r = true) :
    umMinimumElements r true false = true := by
  simp [umRequestComplete, umMinimumElements] at *
  exact ⟨⟨h.1.1.1.1.1.1.1.2, h.1.1.1.1.1.1.2⟩, h.1.1.1.1.1.2⟩

/-! ## Art. 132 — examination of the utility model -/

/-- Rounds of art. 132 n.ºs 5–6: two months, two months, and "caso se justifique" a third of the same length. -/
def umExamRounds : List (Nat × Nat) := [(2, 0), (2, 0), (2, 0)]

inductive UMExamResult
  | granted | refused | partialOrRefusal
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 132 n.º 2 (vigor 1900-01-01). The examination report is due one month after the end of the opposition period when there was none. -/
def umReportDue (oppositionEnd : Date) : Date := addMonths oppositionEnd 1

/-- Source: DL 110/2018 [anexo] art. 132 n.º 4, 5, 6, 7, 8, 9 (vigor 1900-01-01). Grant if grantable at once or cured in up to three two-month rounds; no answer in time, refusal; insufficient answers, notice of refusal or partial grant. -/
def umExamResult (grantableAtOnce : Bool) (rounds : List Round) : UMExamResult :=
  if grantableAtOnce then .granted
  else match cureRun umExamRounds rounds with
    | .accepted => .granted
    | .silent => .refused
    | .exhausted => .partialOrRefusal

/-- Total time the applicant can have, counted from the first notification. -/
theorem um_exam_max_six_months : maxMonths umExamRounds = 6 := by decide

/-- An utility model can be granted from a late answer never: an answer after two months leaves only refusal. -/
theorem um_exam_late_first (r : Round) (rs : List Round) (d : Date) (hr : r.response = some d)
    (hl : ¬ d ≤ addMonths r.notified 2) : umExamResult false (r :: rs) = .refused := by
  have := cureRun_late (2, 0) [(2, 0), (2, 0)] r rs d hr (by simpa using hl)
  simp [umExamResult, umExamRounds, this]

/-! ## Art. 186 — multiple design applications -/

/-- Source: DL 110/2018 [anexo] art. 186 n.º 1 (vigor 1900-01-01). A multiple application has at most 100 products, all in the same Locarno class (classes given per product). -/
def multipleApplicationAdmissible (classes : List Nat) : Bool :=
  decide (classes.length ≤ 100) && classes.all (fun c => c == classes.head!)

/-- Source: DL 110/2018 [anexo] art. 186 n.º 2, 3 (vigor 1900-01-01). When the products are not all in one class the applicant is notified to divide (and may divide on his own initiative); each divisional keeps the date and priority. -/
def mustDivide (classes : List Nat) : Bool := !classes.all (fun c => c == classes.head!)

/-- Source: DL 110/2018 [anexo] art. 186 n.º 4 (vigor 1900-01-01). A divisional application may contain only what the initial one contained. -/
def divisionalWithinInitial (divisionalProducts initialProducts : List Nat) : Bool :=
  divisionalProducts.all (fun p => initialProducts.contains p)

/-- Source: DL 110/2018 [anexo] art. 186 n.º 5 (vigor 1900-01-01). Each design may be separated or assigned independently of the rest. -/
def eachDesignSeparable : Bool := true

/-- Source: DL 110/2018 [anexo] art. 186 n.º 6 (vigor 1900-01-01). Products that are not designs are reformulated as a patent or utility model keeping the filing date of the initial application. -/
def reformulatedFilingDate (initial : Date) : Date := initial

/-- Admissible means: at most 100 products and no division needed. -/
theorem admissible_iff (cs : List Nat) :
    multipleApplicationAdmissible cs = true ↔ cs.length ≤ 100 ∧ mustDivide cs = false := by
  simp [multipleApplicationAdmissible, mustDivide]

/-- The only trigger for notification is the class: 101 products in one class are not admissible but also not
caught by n.º 2 (the article names no remedy for that case). -/
theorem over100_same_class_not_notified :
    multipleApplicationAdmissible (List.replicate 101 7) = false ∧ mustDivide (List.replicate 101 7) = false := by
  decide

/-! ## Art. 187 — formal and ex officio examination of designs -/

inductive Exam187
  | published (withheldProducts : Bool)  -- published; `true` if with a mention of products with unresolved objections
  | refused
  deriving DecidableEq, Repr

/-- The single round of art. 187 n.º 3–4: one month, extendable once by an equal period. -/
def designExamRounds : List (Nat × Nat) := [(1, 1)]

/-- Source: DL 110/2018 [anexo] art. 187 n.º 1, 2 (vigor 1900-01-01). Formal requirements and the absolute refusal grounds are examined within one month of filing. -/
def designExamDue (filing : Date) : Date := addMonths filing 1

/-- Source: DL 110/2018 [anexo] art. 187 n.º 3, 4, 5, 6, 7 (vigor 1900-01-01). With objections, notification for one month (once extendable); cured: publication; irregularities that remain: refusal; objections that remain for only some products: publication for the others with a mention. -/
def designExamResult (hasObjections : Bool) (rounds : List Round) (formalIrregularityRemains : Bool)
    (unresolvedPerProduct : List Bool) : Exam187 :=
  if !hasObjections then .published false
  else match cureRun designExamRounds rounds with
    | .accepted => .published false
    | .silent => .refused
    | .exhausted =>
        if formalIrregularityRemains || (!unresolvedPerProduct.isEmpty && unresolvedPerProduct.all id) then .refused
        else .published (unresolvedPerProduct.any id)

/-- Source: DL 110/2018 [anexo] art. 187 n.º 9 (vigor 1900-01-01). After the opposition periods INPI may still raise the formal or n.º 2 objections, with the same notification and periods. -/
def lateObjectionNotifiable (oppositionPeriodsOver : Bool) : Bool := oppositionPeriodsOver

/-- Silence ends in refusal whenever there were objections. -/
theorem design_silence_refuses (r : Round) (rs : List Round) (h : r.response = none) (f : Bool) (u : List Bool) :
    designExamResult true (r :: rs) f u = .refused := by
  simp [designExamResult, designExamRounds, cureRun, h]

/-- One product with an unresolved objection among several: the others are published with the mention. -/
theorem design_partial_publication (r : Round) (d : Date) (hr : r.response = some d)
    (hin : d ≤ addMonths r.notified (1 + if r.extended then 1 else 0)) (hbad : r.adequate = false) :
    designExamResult true [r] false [true, false] = .published true := by
  simp [designExamResult, designExamRounds, cureRun, hr, hin, hbad]

/-! ## Art. 191 — subsequent formalities for designs -/

inductive Decision191
  | granted | refused | partiallyGranted
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 191 n.º 1, 4, 5, 6 (vigor 1900-01-01). Without opposition the registration is granted; with an opposition it is refused if upheld for all products, granted if dismissed, partly granted if upheld only for some. -/
def decision191 (oppositionFiled : Bool) (products upheldFor : Nat) : Decision191 :=
  if !oppositionFiled || upheldFor = 0 || products = 0 then .granted
  else if products ≤ upheldFor then .refused
  else .partiallyGranted

/-- Source: DL 110/2018 [anexo] art. 191 n.º 2 (vigor 1900-01-01). INPI analyses the grounds invoked within one month from the end of the discussion. -/
def analysisDue (discussionEnd : Date) : Date := addMonths discussionEnd 1

/-- The grounds of art. 192, grouped as the text does. -/
inductive Ground192
  | n1 | n2 | n3 | n4 | n5
  deriving DecidableEq, Repr

inductive ReadingN2
  | onlyInvoked  -- n.º 2 itself limits INPI to the invoked grounds
  | allGrounds   -- n.º 2 covers all grounds; n.º 3 carves out n.ºs 4 and 5
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 191 n.º 2, 3 (vigor 1900-01-01). Which grounds INPI looks at after an opposition: n.ºs 4 and 5 of art. 192 only when invoked. -/
def analysedAfterOpposition (rd : ReadingN2) (g : Ground192) (invoked : Bool) : Bool :=
  match rd, g with
  | .onlyInvoked, _ => invoked
  | .allGrounds, .n4 => invoked
  | .allGrounds, .n5 => invoked
  | .allGrounds, _ => true

theorem n2_readings_differ (g : Ground192) (inv : Bool) :
    analysedAfterOpposition .onlyInvoked g inv ≠ analysedAfterOpposition .allGrounds g inv
      ↔ (g = .n1 ∨ g = .n2 ∨ g = .n3) ∧ inv = false := by
  cases g <;> cases inv <;> simp [analysedAfterOpposition]

/-- Relative grounds are never analysed unless invoked, on both readings. -/
theorem relative_grounds_need_invocation (rd : ReadingN2) (g : Ground192) (hg : g = .n4 ∨ g = .n5) :
    analysedAfterOpposition rd g false = false := by
  rcases hg with rfl | rfl <;> cases rd <;> rfl

/-- A partial grant needs the opposition to succeed for some but not all products. -/
theorem partial_iff (o : Bool) (p u : Nat) :
    decision191 o p u = .partiallyGranted ↔ o = true ∧ 0 < u ∧ 0 < p ∧ u < p := by
  unfold decision191
  cases o
  · simp
  · by_cases h1 : u = 0 <;> by_cases h2 : p = 0 <;> by_cases h3 : p ≤ u <;> simp [h1, h2, h3] <;> omega

/-! ## Art. 192 — grounds for refusing a design -/

/-- Facts about a design relevant for the absolute grounds of n.ºs 1 to 3. -/
structure Features192 where
  stateSymbols : Bool              -- n.º 1 a): symbols, arms, emblems, Red Cross, Paris art. 6ter signs
  stateSymbolsAuthorised : Bool
  highSymbolicValue : Bool         -- n.º 1 b)
  highSymbolicAuthorised : Bool
  symbolUsualAndDistinctive : Bool -- usual in language / trade and accompanied by elements giving singular character
  contraryToLawOrMorals : Bool     -- n.º 1 c)
  flagOnly : Bool                  -- n.º 2
  containsFlag : Bool              -- n.º 3
  flagMisleadsAboutOfficialOrigin : Bool
  flagDisrespectful : Bool

/-- Source: DL 110/2018 [anexo] art. 192 n.º 1, 2, 3 (vigor 1900-01-01). Absolute grounds (refused whether or not anybody invokes them). -/
def absoluteRefusal (f : Features192) : Bool :=
  (f.stateSymbols && !f.stateSymbolsAuthorised)
  || (f.highSymbolicValue && !f.highSymbolicAuthorised && !f.symbolUsualAndDistinctive)
  || f.contraryToLawOrMorals
  || f.flagOnly
  || (f.containsFlag && (f.flagMisleadsAboutOfficialOrigin || f.flagDisrespectful))

/-- Grounds that are applied only when invoked by an interested person (n.ºs 4 and 5). -/
structure Relative192 where
  conditionsOfArts175to179Unmet : Bool   -- a)
  breachOfArts57or58 : Bool              -- b)
  interferesWithEarlierDesign : Bool     -- c)
  distinctiveSignRightToProhibit : Bool  -- d)
  unauthorisedUseOfCopyrightWork : Bool  -- e)
  namesOrLikenessWithoutAuthorisation : Bool  -- f)
  disrespectToPersons : Bool             -- f) "ainda que obtida"
  badFaith : Bool                        -- g)
  unfairCompetitionIntended : Bool       -- n.º 5
  unfairCompetitionPossible : Bool       -- n.º 5

/-- Source: DL 110/2018 [anexo] art. 192 n.º 4 a) b) c) d) e) f) g), n.º 5 (vigor 1900-01-01). Relative grounds, applied only on invocation. -/
def relativeRefusal (r : Relative192) (invokedByInterested : Bool) : Bool :=
  invokedByInterested &&
    (r.conditionsOfArts175to179Unmet || r.breachOfArts57or58 || r.interferesWithEarlierDesign
     || r.distinctiveSignRightToProhibit || r.unauthorisedUseOfCopyrightWork
     || r.namesOrLikenessWithoutAuthorisation || r.disrespectToPersons || r.badFaith
     || r.unfairCompetitionIntended || r.unfairCompetitionPossible)

/-- Source: DL 110/2018 [anexo] art. 192 n.º 1, 2, 3, 4, 5 (vigor 1900-01-01). The design is refused on an absolute ground, or on a relative ground that was invoked. -/
def designRefused (f : Features192) (r : Relative192) (invoked : Bool) : Bool :=
  absoluteRefusal f || relativeRefusal r invoked

theorem relative_needs_invocation (r : Relative192) : relativeRefusal r false = false := by
  simp [relativeRefusal]

theorem absolute_needs_no_invocation (f : Features192) (r : Relative192) (h : absoluteRefusal f = true) (i : Bool) :
    designRefused f r i = true := by
  simp [designRefused, h]

/-- n.º 5 refuses on intended or possible unfair competition "independentemente da sua intenção": whenever
intention implies possibility, the intention limb adds no case. -/
theorem unfair_intent_redundant (r : Relative192) (h : r.unfairCompetitionIntended = true → r.unfairCompetitionPossible = true)
    (others : Bool) :
    (others || r.unfairCompetitionIntended || r.unfairCompetitionPossible)
      = (others || r.unfairCompetitionPossible) := by
  cases others <;> cases hi : r.unfairCompetitionIntended <;> cases hp : r.unfairCompetitionPossible <;> simp_all

/-- Authorisation of a flag in a design is never mentioned in n.ºs 2–3: a design that is only the flag is refused
whatever the authorisation facts are. -/
theorem flag_only_always_refused (f : Features192) (h : f.flagOnly = true) : absoluteRefusal f = true := by
  simp [absoluteRefusal, h]

end Law.Acts.DL_110_2018.P001
