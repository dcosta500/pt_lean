import Law.Prazos.Auxiliares

/-!
# DL 61/2013, anexo II (CRS): enhanced review of high-value accounts, deadlines, change of circumstances, self-certifications

## Articles formalized (DL 61/2013 [anexo2])
* art. 8 n.º 1 to 15: enhanced review of high-value pre-existing individual accounts (electronic search, paper search,
  account-manager inquiry, outcomes, undocumented accounts, accounts that become high-value, re-application, change of
  circumstances).
* art. 9: deadline for pre-existing high-value individual accounts.
* art. 18 n.º 1 and 2: deadlines for pre-existing entity accounts (USD 250 000 threshold).
* art. 19 n.º 1 and 2: change of circumstances for pre-existing entity accounts, and the fall-back when verification fails.
* art. 23 n.º 1 to 3: use of self-certifications and the 90-day exception for new accounts.
* art. 29 n.º 1 to 3: "alteração de circunstâncias" and the residence-address test.

## Modelling choices and readings
* Member States are an abstract type `MS`; the indicia of art. 6 n.º 7 a) to e) are one `Bool` per Member State, and
  indicium f) ("posta restante" / "ao cuidado de") is a separate flag (art. 8 n.º 8 treats it apart).
  It is an indicium only when no other address is on record (art. 6 n.º 7 f)).
* Facts left to judgment are `Bool` inputs: that the "condicionalismos" of art. 6 n.º 11 are met and the institution
  chose that procedure (`optsArt6n11`), that a self-certification is "incorreto ou não fiável", that circumstances are
  "exceptional and duly proven", that the self-certification is obtained "em tempo oportuno".
* Art. 8 n.º 3 a)-e): the five-year look-back is applied to the date the document was obtained,
  counted back from the review date as 60 months (`Law.Prazos.mesesAntes`): from 29 February 2028
  it reaches 28 February 2023.
* Art. 8 n.º 3 e) "exceto para uma conta de depósito" is read as the type of the account under
  review, as art. 6 n.º 11 a) puts it ("contas financeiras que não são contas de depósito"). The
  other reading is the account that receives the order.
* Art. 19 n.º 2 and art. 29 n.º 2 say "até ao último dia do ano civil ... ou até 90 dias após" the notice. The text does
  not say whether the earlier or later date applies. Both are defined (`deadlineEarlier`, `deadlineLater`); the
  `...Reading` definitions use the later one (the reading that gives the institution more time), and
  `deadline_readings_differ` / `deadline_earlier_le_later` show where they differ. The "ano civil relevante" is a parameter.
* The 90 days of art. 19 n.º 2, art. 23 n.º 2 and art. 29 n.º 2 are consecutive (the decree says
  "dias úteis" when it wants them, art. 5 n.º 7), and an end on a Sunday or holiday passes to the
  next working day (Código Civil art. 279 e), `Law.Prazos.fimDoPrazo`). The end of the calendar year
  in art. 19 n.º 2 and art. 29 n.º 2 is not passed, like the ends of the reviews below; the other
  reading passes it too.
* The ends of the reviews do not pass: 31 December 2016 (art. 9) and 2017 (art. 18 n.º 1), and "no
  decurso do ano civil subsequente" (art. 8 n.º 10, art. 18 n.º 2). They are internal work that must
  be ready on that date, and not an act towards another. The other reading passes an end on a Sunday
  or holiday (31 December 2017 is a Sunday) to the next working day.
* Art. 23 n.º 3 applies only once the self-certification can no longer be obtained in time for the
  duties of the opening period; while it can, n.º 2 rules and the account keeps the procedures for
  new accounts.
* Amounts for art. 18 are USD in minor units (cents of a dollar); "exceda" is strict.
* Not modelled: the content of the definitions of "conta de elevado valor", "pessoa sujeita a comunicação", etc. (other
  articles); those are `Bool` inputs.

## Findings
None. The earlier/later ambiguity above is a gap in drafting, not an inconsistency (art. 19 n.º 2 and art. 29 n.º 2 use
the same wording, so the two articles agree under either reading).

## Left out
Art. 8 n.º 14 is reduced to a compliance predicate over a list of change cases (the statute states only a duty to have
procedures).
-/

namespace Law.Acts.DL_61_2013.P005

open Law
open Law.Prazos (fimDoPrazo mesesAntes)

/-! ### Shared deadline helper (art. 19 n.º 2, art. 29 n.º 2) -/

/-- The earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-- The later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Last day of the given calendar year. -/
def endOfYear (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Deadline reading 1: the earlier of the end of the relevant calendar year and the end of the 90
days after notice/detection. -/
def deadlineEarlier (relevantYear : Nat) (notice : Date) : Date :=
  minDate (endOfYear relevantYear) (fimDoPrazo notice 90)

/-- Deadline reading 2: the later of the end of the relevant calendar year and the end of the 90
days after notice/detection. -/
def deadlineLater (relevantYear : Nat) (notice : Date) : Date :=
  maxDate (endOfYear relevantYear) (fimDoPrazo notice 90)

theorem minDate_le_maxDate (a b : Date) : minDate a b ≤ maxDate a b := by
  unfold minDate maxDate
  by_cases h : a ≤ b
  · simp [h]
  · have h2 : ¬ a.key ≤ b.key := h
    have h' : b ≤ a := by
      show b.key ≤ a.key
      omega
    simp [h, h']

theorem deadline_earlier_le_later (y : Nat) (n : Date) :
    deadlineEarlier y n ≤ deadlineLater y n :=
  minDate_le_maxDate _ _

/-- Ninety days from 8 December 2025 end on Sunday, 8 March 2026, and pass to Monday the 9th. -/
example : deadlineLater 2025 ⟨2025, 12, 8⟩ = ⟨2026, 3, 9⟩ ∧
    deadlineEarlier 2026 ⟨2025, 12, 8⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- The two readings give different deadlines: notice on 2020-03-01 for calendar year 2020. -/
theorem deadline_readings_differ :
    deadlineEarlier 2020 ⟨2020, 3, 1⟩ ≠ deadlineLater 2020 ⟨2020, 3, 1⟩ := by decide +kernel

/-! ### Art. 8: enhanced review of high-value accounts -/

/-- Kinds of paper documents listed in art. 8 n.º 3 a) to e). -/
inductive PaperDoc
  | proofOfStatus        -- a) documentos comprovativos mais recentes
  | openingContract      -- b) documentação ou contrato de abertura de conta mais recente
  | amlKyc               -- c) documentação AML/KYC ou outros fins regulatórios mais recente
  | powerOfAttorney      -- d) procuração ou autorização de assinatura válida
  | standingOrder        -- e) ordens de transferência permanentes válidas
  deriving DecidableEq, Repr

/-- A document held by the institution. -/
structure PaperItem where
  kind : PaperDoc
  obtained : Date
  /-- already recorded in the current master file ("na medida em que não constem desse ficheiro") -/
  inMasterFile : Bool
  /-- for a)-c): it is the most recent of its kind; for d)-e): it is valid -/
  mostRecentOrValid : Bool

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 3 (vigor 2016-10-16). Obtained within the last five years before the review date. -/
def withinFiveYears (obtained reviewOn : Date) : Bool :=
  decide (mesesAntes reviewOn 60 ≤ obtained) && decide (obtained ≤ reviewOn)

/-- Reviewed on 29 February 2028, the five years reach back to 28 February 2023. -/
example : [27, 28].map (fun d => withinFiveYears ⟨2023, 2, d⟩ ⟨2028, 2, 29⟩) = [false, true] := by
  decide

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 3 a) a e) (vigor 2016-10-16). A paper document must be examined for a
high-value account: not already in the master file, obtained in the last five years, most recent/valid, and standing
orders only for accounts that are not deposit accounts. -/
def paperItemInScope (isDeposit : Bool) (reviewOn : Date) (it : PaperItem) : Bool :=
  !it.inMasterFile && withinFiveYears it.obtained reviewOn && it.mostRecentOrValid &&
    (match it.kind with
     | .standingOrder => !isDeposit
     | _ => true)

/-- Which electronically searchable fields exist (art. 8 n.º 4 a) to f)). -/
structure ElectronicFields where
  residenceStatus : Bool      -- a)
  addresses : Bool            -- b)
  phones : Bool               -- c)
  standingOrders : Bool       -- d)
  careOfOrHoldMail : Bool     -- e)
  powerOfAttorney : Bool      -- f)

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 2 e n.º 4 (vigor 2016-10-16). The electronic data contain all fields a) to f)
(d only matters for accounts that are not deposit accounts), so the paper search is not required. -/
def electronicDataComplete (isDeposit : Bool) (f : ElectronicFields) : Bool :=
  f.residenceStatus && f.addresses && f.phones && (isDeposit || f.standingOrders) && f.careOfOrHoldMail &&
    f.powerOfAttorney

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 3 (vigor 2016-10-16). The paper search (master file and associated documents) is
required exactly when the electronic databases do not contain all the n.º 4 information. -/
def paperSearchRequired (isDeposit : Bool) (f : ElectronicFields) : Bool :=
  !electronicDataComplete isDeposit f

/-- Documents to examine under art. 8 n.º 3. -/
def documentsToExamine (isDeposit : Bool) (f : ElectronicFields) (reviewOn : Date) (items : List PaperItem) :
    List PaperItem :=
  if paperSearchRequired isDeposit f then items.filter (paperItemInScope isDeposit reviewOn) else []

/-- Results of the electronic/paper search of the account. -/
structure Findings (MS : Type) where
  /-- some indicium a) to e) of art. 6 n.º 7 points to this Member State -/
  indicium : MS → Bool
  /-- indicium f): "posta restante" / "ao cuidado de" address -/
  careOfOrHoldMail : Bool
  /-- another address is recorded for the holder -/
  otherAddress : Bool

/-- No indicium a) to e) for any Member State in `states`. -/
def noIndiciaAtoE {MS : Type} (fi : Findings MS) (states : List MS) : Bool :=
  states.all (fun s => !fi.indicium s)

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 5 (vigor 2016-10-16). A high-value account assigned to a relationship manager
(and the financial accounts aggregated with it) is treated as reportable if the manager has actual knowledge that the
holder is a reportable person. -/
def managerKnowledgeMakesReportable (assignedToManager managerKnowsReportable : Bool) : Bool :=
  assignedToManager && managerKnowsReportable

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 7 e n.º 13 (vigor 2016-10-16). The account is treated as reportable for Member
State `s` when an indicium points to `s`, unless the institution opts for the art. 6 n.º 11 procedure for that State
(its conditions being met). -/
def reportableForState {MS : Type} (fi : Findings MS) (optsArt6n11 : MS → Bool) (s : MS) : Bool :=
  fi.indicium s && !optsArt6n11 s

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 6 (vigor 2016-10-16). No further measures are needed when
the enhanced review finds none of the indicia of art. 6 n.º 7 (f) being one only with no other
address on record) and n.º 5 does not apply, until a change of circumstances. -/
def noFurtherMeasures {MS : Type} (fi : Findings MS) (states : List MS) (managerRule : Bool) : Bool :=
  noIndiciaAtoE fi states && !(fi.careOfOrHoldMail && !fi.otherAddress) && !managerRule

/-- With the "posta restante" mention and another address on record, nothing more is needed; without
that address, the account is not dispensed. -/
example : [true, false].map (fun other =>
    noFurtherMeasures (⟨fun _ => false, true, other⟩ : Findings Unit) [()] false) =
      [true, false] := by
  decide

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 8 (vigor 2016-10-16). Only the "posta restante"/"ao cuidado de" indicium is
found, with no other address and no indicium a) to e): a self-certification or supporting document must be obtained. -/
def selfCertRequired {MS : Type} (fi : Findings MS) (states : List MS) : Bool :=
  fi.careOfOrHoldMail && !fi.otherAddress && noIndiciaAtoE fi states

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 9 (vigor 2016-10-16). If the self-certification or document required by n.º 8
cannot be obtained, the account is reported to the AT as an undocumented account. -/
def reportAsUndocumented {MS : Type} (fi : Findings MS) (states : List MS) (obtained : Bool) : Bool :=
  selfCertRequired fi states && !obtained

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 10 (vigor 2016-10-16). A pre-existing individual account that was not
high-value on 2015-12-31 but becomes high-value on the last day of a later calendar year must be reviewed by the end of
the following calendar year; `none` when the rule does not apply. -/
def becameHighValueDeadline (highValueOn2015 : Bool) (becameHighValueYear : Nat) : Option Date :=
  if !highValueOn2015 && 2015 < becameHighValueYear then some (endOfYear (becameHighValueYear + 1)) else none

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 11 (vigor 2016-10-16). Reporting in year `y`: from the year the account is
identified as reportable, annually, unless the holder has ceased to be a reportable person
(`ceasedYear` = first year in which the holder no longer is). -/
def mustReportInYear (identifiedYear : Nat) (ceasedYear : Option Nat) (y : Nat) : Bool :=
  decide (identifiedYear ≤ y) &&
    (match ceasedYear with
     | none => true
     | some c => decide (y < c))

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 12 (vigor 2016-10-16). The enhanced review is repeated if it was never applied or
while the account is undocumented; once applied to a documented account it is not repeated (the account-manager inquiry
of n.º 5 continues every year). -/
def reapplyEnhancedReview (alreadyApplied undocumented : Bool) : Bool :=
  !alreadyApplied || undocumented

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 12 (vigor 2016-10-16). The inquiry of account managers (n.º 5) is not
dispensed by an earlier review. -/
def managerInquiryEveryYear (assignedToManager : Bool) : Bool := assignedToManager

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 13 (vigor 2016-10-16). After a change of circumstances that associates an
indicium with the account, it is treated as reportable for each Member State with an indicium (same exception as n.º 7). -/
def reportableAfterChange {MS : Type} (fi : Findings MS) (optsArt6n11 : MS → Bool) (s : MS) : Bool :=
  reportableForState fi optsArt6n11 s

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 14 (vigor 2016-10-16). The institution's procedures guarantee that account
managers identify every change of circumstances (over a list of cases). -/
def managerProceduresCompliant {α : Type} (isChange identified : α → Bool) (cases : List α) : Bool :=
  cases.all (fun c => !isChange c || identified c)

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 15 (vigor 2016-10-16). A new mailing address in a Member State notified to the
account manager is a change of circumstances; if the institution opts for the art. 6 n.º 11 procedure it must then obtain
adequate documentation. -/
def newAddressIsChange (notifiedToManager : Bool) : Bool := notifiedToManager

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 15 (vigor 2016-10-16). Documentation from the holder is mandatory when the new
address was notified to the manager and the institution opts for art. 6 n.º 11. -/
def mustObtainDocumentation (notifiedToManager optsArt6n11 : Bool) : Bool :=
  notifiedToManager && optsArt6n11

/-- Source: DL 61/2013 [anexo2] art. 8 n.º 1 (vigor 2016-10-16). The electronic search must cover every indicium of art. 6
n.º 7 a) to f): the search is adequate when it checks all six. -/
def electronicSearchCoversIndicia (checked : Fin 6 → Bool) : Bool :=
  (List.finRange 6).all checked

/-- With an indicium f) only, no state is treated as reportable under n.º 7: the n.º 8 path (self-certification) is
exclusive of the n.º 7 path. -/
theorem selfCert_excludes_reportable {MS : Type} (fi : Findings MS) (states : List MS)
    (h : selfCertRequired fi states = true) (opts : MS → Bool) (s : MS) (hs : s ∈ states) :
    reportableForState fi opts s = false := by
  unfold selfCertRequired noIndiciaAtoE at h
  simp only [Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true'] at h
  have := h.2 s hs
  simp [reportableForState, this]

/-- Undocumented-account reporting only happens on the "posta restante" path. -/
theorem undocumented_implies_selfCertRequired {MS : Type} (fi : Findings MS) (states : List MS) (o : Bool)
    (h : reportAsUndocumented fi states o = true) : selfCertRequired fi states = true := by
  unfold reportAsUndocumented at h
  simp only [Bool.and_eq_true] at h
  exact h.1

/-- n.º 6 and n.º 8 do not overlap: "posta restante" with no other address blocks the
no-further-measures case. -/
theorem selfCert_not_noFurtherMeasures {MS : Type} (fi : Findings MS) (states : List MS) (m : Bool)
    (h : selfCertRequired fi states = true) : noFurtherMeasures fi states m = false := by
  unfold selfCertRequired at h
  unfold noFurtherMeasures
  simp only [Bool.and_eq_true] at h
  simp [h.1.1, h.1.2]

/-- With no indicium a) to e) and no knowledge of the manager, an account either needs nothing more
(n.º 6) or needs the self-certification of n.º 8: none is left without an outcome. -/
theorem noFurtherMeasures_eq_not_selfCert {MS : Type} (fi : Findings MS) (states : List MS)
    (h : noIndiciaAtoE fi states = true) :
    noFurtherMeasures fi states false = !selfCertRequired fi states := by
  simp [noFurtherMeasures, selfCertRequired, h]

/-- Standing orders are never reviewed on paper for deposit accounts. -/
theorem standingOrder_never_in_scope_for_deposit (reviewOn : Date) (it : PaperItem)
    (h : it.kind = PaperDoc.standingOrder) : paperItemInScope true reviewOn it = false := by
  simp [paperItemInScope, h]

/-- If the electronic data are complete, no paper document needs to be examined (n.º 2). -/
theorem complete_electronic_no_paper (isDeposit : Bool) (f : ElectronicFields) (d : Date) (items : List PaperItem)
    (h : electronicDataComplete isDeposit f = true) : documentsToExamine isDeposit f d items = [] := by
  simp [documentsToExamine, paperSearchRequired, h]

/-- n.º 12: an undocumented account is re-reviewed every year, even after a first review. -/
theorem undocumented_always_reapplied (applied : Bool) : reapplyEnhancedReview applied true = true := by
  simp [reapplyEnhancedReview]

/-- n.º 12: a documented account reviewed once is not reviewed again. -/
theorem documented_not_reapplied : reapplyEnhancedReview true false = false := by decide

/-! ### Art. 9 -/

/-- Source: DL 61/2013 [anexo2] art. 9 (vigor 2016-10-16). The review of pre-existing high-value individual accounts must
be completed by 2016-12-31. -/
def highValueReviewDeadline : Date := ⟨2016, 12, 31⟩

/-- Source: DL 61/2013 [anexo2] art. 9 (vigor 2016-10-16). The review is on time if completed on or before the deadline. -/
def highValueReviewOnTime (completedOn : Date) : Bool := decide (completedOn ≤ highValueReviewDeadline)

/-- Accounts that become high-value later (art. 8 n.º 10) always get a later deadline than art. 9. -/
theorem becameHighValue_deadline_after_art9 (hv : Bool) (y : Nat) (d : Date)
    (h : becameHighValueDeadline hv y = some d) : highValueReviewDeadline < d := by
  unfold becameHighValueDeadline at h
  split at h
  · rename_i hc
    simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at hc
    injection h with h
    subst h
    show highValueReviewDeadline.key < (endOfYear (y + 1)).key
    simp only [Date.key, highValueReviewDeadline, endOfYear]
    omega
  · cases h

/-! ### Art. 18 -/

/-- Source: DL 61/2013 [anexo2] art. 18 n.º 1 e n.º 2 (vigor 2016-10-16). Threshold USD 250 000, in USD cents. -/
def entityThreshold : Int := 250000 * 100

/-- Source: DL 61/2013 [anexo2] art. 18 n.º 1 e n.º 2 (vigor 2016-10-16). Deadline for a pre-existing entity account: if the
balance on 2015-12-31 exceeds the threshold, 2017-12-31; otherwise, if it first exceeds it on 31 December of year `y`
(later than 2015), the end of year `y + 1`. `firstExceedYear` is the first such year, if any. -/
def entityReviewDeadline (balance2015 : Int) (firstExceedYear : Option Nat) : Option Date :=
  if entityThreshold < balance2015 then some ⟨2017, 12, 31⟩
  else match firstExceedYear with
    | some y => if 2015 < y then some (endOfYear (y + 1)) else none
    | none => none

/-- A balance of exactly USD 250 000 does not exceed the threshold, so n.º 1 does not apply to it. -/
theorem threshold_exact_not_exceeded :
    entityReviewDeadline (250000 * 100) none = none := by decide

/-- A balance above the threshold in 2015 always gets the n.º 1 deadline, whatever happens later. -/
theorem entity_above_2015 (b : Int) (y : Option Nat) (h : entityThreshold < b) :
    entityReviewDeadline b y = some ⟨2017, 12, 31⟩ := by
  simp [entityReviewDeadline, h]

/-- n.º 2: the review deadline falls in the calendar year after the year in which the threshold was exceeded. -/
theorem entity_later_exceed_deadline_year (b : Int) (y : Nat) (d : Date) (hb : b ≤ entityThreshold)
    (h : entityReviewDeadline b (some y) = some d) : d.y = y + 1 := by
  unfold entityReviewDeadline at h
  have : ¬ entityThreshold < b := by omega
  simp only [this, if_false] at h
  split at h
  · injection h with h; subst h; rfl
  · cases h

/-! ### Art. 19 -/

/-- Source: DL 61/2013 [anexo2] art. 19 n.º 1 (vigor 2017-08-25). After a change of circumstances, if the institution knows
or has reason to presume that the self-certification or document of a pre-existing entity account is incorrect or
unreliable, it must review the account status under art. 17. -/
def mustReviewEntityAccount (changeOfCircumstances knowsIncorrect hasReasonToPresume : Bool) : Bool :=
  changeOfCircumstances && (knowsIncorrect || hasReasonToPresume)

/-- Source: DL 61/2013 [anexo2] art. 19 n.º 2 (vigor 2017-08-25). Deadline for the procedures of n.º 1 (reading: the later of
the end of the relevant calendar year and 90 days after notice; see the module header). -/
def art19DeadlineReading (relevantYear : Nat) (notice : Date) : Date := deadlineLater relevantYear notice

/-- Source: DL 61/2013 [anexo2] art. 19 n.º 2 a) (vigor 2017-08-25). Whether the holder is a reportable person: with a valid
self-certification (or reasonable documentation) the answer follows it; if verification is impossible the holder is
treated as reportable for both jurisdictions. -/
def art19HolderReportable (verified certSaysReportable : Bool) : Bool :=
  if verified then certSaysReportable else true

/-- Status of an entity account holder. -/
inductive EntityStatus
  | financialInstitution
  | activeNfe
  | passiveNfe
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [anexo2] art. 19 n.º 2 b) (vigor 2017-08-25). The holder's status: as established by the additional
documentation or self-certification; if verification is impossible, passive ENF. -/
def art19HolderStatus (verified : Bool) (established : EntityStatus) : EntityStatus :=
  if verified then established else .passiveNfe

/-- Source: DL 61/2013 [anexo2] art. 19 n.º 2 c) (vigor 2017-08-25). Whether a controlling person of a passive ENF is a
reportable person: follow the verified self-certification or documentation; if verification is impossible, rely on the
indicia of art. 6 n.º 7 in the institution's records. -/
def art19ControllingPersonReportable (verified certSaysReportable indiciaInRecords : Bool) : Bool :=
  if verified then certSaysReportable else indiciaInRecords

/-- Failing verification, the holder is always treated as reportable (n.º 2 a)), whatever the certification said. -/
theorem art19_unverified_reportable (c : Bool) : art19HolderReportable false c = true := by
  simp [art19HolderReportable]

/-! ### Art. 23 -/

/-- Source: DL 61/2013 [anexo2] art. 23 n.º 1 (vigor 2026-06-08). A self-certification or supporting document cannot be used
if the institution knows or has reason to consider it incorrect or unreliable. -/
def selfCertUsable (knowsIncorrect hasReasonToConsiderIncorrect : Bool) : Bool :=
  !(knowsIncorrect || hasReasonToConsiderIncorrect)

/-- Source: DL 61/2013 [anexo2] art. 23 n.º 2 (vigor 2026-06-08). In exceptional, duly proven circumstances in which a
self-certification for a new account cannot be obtained or validated at opening, it must be obtained and validated as soon
as possible and in any case within 90 days of opening and in time to meet the due-diligence and reporting obligations for
the reporting period in which the account was opened. -/
def newAccountSelfCertDeadlineMet (exceptionalProven : Bool) (openedOn obtainedAndValidatedOn : Date)
    (inTimeForReporting : Bool) : Bool :=
  exceptionalProven && decide (obtainedAndValidatedOn ≤ fimDoPrazo openedOn 90) &&
    inTimeForReporting

/-- Opened on 8 December 2025, the 90 days end on Monday, 9 March 2026. -/
example : [9, 10].map (fun d =>
    newAccountSelfCertDeadlineMet true ⟨2025, 12, 8⟩ ⟨2026, 3, d⟩ true) = [true, false] := by
  decide +kernel

/-- Which set of due-diligence procedures applies to a new account. -/
inductive Procedures
  | newAccount
  | preExistingAccount
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [anexo2] art. 23 n.º 3 (vigor 2026-06-08). The pre-existing account
procedures apply when, in exceptional, duly proven circumstances, the self-certification cannot be
obtained in time for the duties of the opening period (`obtainableInTime` false), until it is
obtained and validated. -/
def proceduresForNewAccount
    (exceptionalProven obtainableInTime selfCertObtainedAndValid : Bool) : Procedures :=
  if exceptionalProven && !obtainableInTime && !selfCertObtainedAndValid then .preExistingAccount
  else .newAccount

/-- While it can still be obtained in time, the account keeps the procedures for new accounts. -/
example : proceduresForNewAccount true true false = .newAccount ∧
    proceduresForNewAccount true false false = .preExistingAccount ∧
    proceduresForNewAccount true false true = .newAccount := by
  decide

/-- A validation after the end of the 90 days never meets n.º 2. -/
theorem selfCert_after_90_day_end_fails (o v : Date) (e t : Bool) (h : fimDoPrazo o 90 < v) :
    newAccountSelfCertDeadlineMet e o v t = false := by
  have : ¬ v ≤ fimDoPrazo o 90 := by
    have h2 : (fimDoPrazo o 90).key < v.key := h
    show ¬ v.key ≤ (fimDoPrazo o 90).key
    omega
  simp [newAccountSelfCertDeadlineMet, this]

/-! ### Art. 29 -/

/-- Source: DL 61/2013 [anexo2] art. 29 n.º 1 (vigor 2016-10-16). "Alteração de circunstâncias": a) any change that adds
information relevant to, or conflicting with, a person's status; b) any change or addition of information on the account
(including adding or replacing a holder, or on an associated account under arts. 25 to 27) that affects the holder's status. -/
def isChangeOfCircumstances (addsRelevantOrConflictingInfo changeOrAdditionOnAccount affectsStatus : Bool) : Bool :=
  addsRelevantOrConflictingInfo || (changeOrAdditionOnAccount && affectsStatus)

/-- Source: DL 61/2013 [anexo2] art. 29 n.º 2 (vigor 2016-10-16). When the institution relied on the residence-address test
(art. 6 n.º 1) and, after a change of circumstances, knows or has reason to presume the original proofs are incorrect or
unreliable, it must obtain a self-certification and new proofs. -/
def mustObtainNewCertAndProofs (reliedOnAddressTest change knows hasReason : Bool) : Bool :=
  reliedOnAddressTest && change && (knows || hasReason)

/-- Source: DL 61/2013 [anexo2] art. 29 n.º 2 (vigor 2016-10-16). Deadline for the self-certification and new proofs (reading:
the later of the end of the calendar year and 90 days after notice; see the module header). -/
def art29DeadlineReading (relevantYear : Nat) (notice : Date) : Date := deadlineLater relevantYear notice

/-- Source: DL 61/2013 [anexo2] art. 29 n.º 3 (vigor 2016-10-16). If the self-certification and new proofs are not obtained by
the n.º 2 deadline, the electronic-records search of art. 6 n.º 7 to 11 applies. -/
def fallbackToElectronicSearch (obtainedByDeadline : Bool) : Bool := !obtainedByDeadline

/-- Art. 19 n.º 2 and art. 29 n.º 2 give the same deadline under the chosen reading. -/
theorem art19_art29_same_deadline (y : Nat) (n : Date) : art19DeadlineReading y n = art29DeadlineReading y n := rfl

end Law.Acts.DL_61_2013.P005
