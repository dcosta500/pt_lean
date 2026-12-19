import Law.Common

/-!
# DL 45/2017 (instrumentos de medição) — batch 013: decreto arts. 6, 7, 8, 11, 18, 23, 27, 37, 42

Formalized:
* art. 6: the manufacturer's duties a) to l) as a checklist, with the conditional duties (e) "sempre que for
  considerado apropriado", i) non-conformity, j) risk) triggered only by their conditions, and the 10-year retention
  of the technical documentation and EU declaration of conformity (c)).
* art. 7: written mandate; duties 6 a) and b) cannot be delegated (n.º 2); the minimum content of a mandate (n.º 3).
* art. 8: an importer may place an instrument on the market only if it is conforming and no unresolved suspicion of
  non-conformity exists (n.º 1, n.º 2 e)); the importer checklist a) to o); 10-year retention (m)).
* art. 11: the duty to identify suppliers/recipients and to keep the record 10 years from each supply.
* art. 18: the two-week objection window before a notified body may start (n.º 5); IPQ's reaction to an IPAC report
  (restrict / suspend / withdraw, then inform; n.º 6) and reallocation of files (n.º 7).
* art. 23: the electronic channel and its fallback only when the platforms are unavailable (n.º 1-2); IPQ's 5-day
  deadline to ask IPAC for the accreditation certificate (n.º 3).
* art. 27: the national risk procedure: evaluation trigger (n.º 1), corrective demand (n.º 3), provisional measures if
  the operator misses the deadline (n.º 8), communications (n.º 4, 6, 9), and the 3-month deemed justification
  (n.º 12).
* art. 37: distribution of the fines (60 / 10 / 20 / 10 %).
* art. 42: the transitional permission for instruments placed on the market before 20 April 2016 under DL 71/2011.

Modelling choices and readings:
* "anos" / "meses" are calendar years / months with day clamping (`addMonths`); "duas semanas" is 14 days and
  "cinco dias" is 5 calendar days (`Date.addDays`). Activity under art. 18 n.º 5 may start once the 14 days following
  the notification have fully elapsed without objection (strictly after notification + 14 days).
* Judgments ("considerado apropriado", "motivos para crer", "apresentar um risco", "gravidade", "prazo razoável")
  are Bool inputs, or (for the gravity-graded measure of art. 18 n.º 6 and the art. 27 n.º 3 deadline) inputs chosen
  by the authority.
* art. 8 n.º 1 ("só podem colocar ... conformes") and n.º 2 e) (abstain while there are "motivos para crer" in a
  non-conformity) are conjoined: both must hold.
* art. 11 n.º 2: each supply event has its own 10-year period; the record of a given instrument is kept until the
  later of the two ends when the operator both received and supplied it.
* art. 37: shares are exact in `Rate` (milli-percent); `art37_shares_total` proves they exhaust the fine.

Notes (not findings):
* art. 42 n.º 2: the permission for model approvals granted without a term ends on 30 October 2016, before the
  decree was published (2017-04-27, DB header) and entered into force the next day (art. 44, read from the DB).
  `art42_2_spent_at_entry_into_force`: for those instruments the clause grants nothing from entry into force on; it
  is a transposition date carried over, harmless.
* art. 42 n.º 3: the reference to "o regulamento previsto no n.º 2 do artigo anterior" is art. 41 n.º 2 (the
  portaria with the specific regulation of legal metrological control, read from the DB); its entry into force is an
  input.
* The 10-year retention appears identically in art. 6 c), 7 n.º 3 a) and 8 m) (`retention_same_for_all_operators`).

Left out: the descriptive content of the duties (what the documentation must contain, annexes I-IV), the contents of
the communications in art. 27 n.º 10-11, and the effects of art. 21 of Regulation (CE) 765/2008 (art. 27 n.º 5).
-/

namespace Law.Acts.DL_45_2017.P013
open Law

/-- Calendar months with day clamping. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Calendar years with day clamping (29 February → 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Retention periods (arts. 6 c), 7 n.º 3 a), 8 m), 11 n.º 2) -/

/-- Source: DL 45/2017 [decreto] art. 6 c) (vigor 1900-01-01). Manufacturer keeps technical documentation and the EU
declaration of conformity for 10 years from placing the instrument on the market. -/
def manufacturerRetentionYears : Nat := 10

/-- Source: DL 45/2017 [decreto] art. 7 n.º 3 a) (vigor 1900-01-01). Mandatary keeps the declaration and the
documentation at the authority's disposal for 10 years from placing on the market. -/
def mandataryRetentionYears : Nat := 10

/-- Source: DL 45/2017 [decreto] art. 8 n.º 2 m) (vigor 1900-01-01). Importer keeps documentation and declaration for
10 years from placing on the market. -/
def importerRetentionYears : Nat := 10

/-- The documents placed on the market at `placed` must still be kept on `asOf` (end date inclusive). -/
def mustRetainDocs (years : Nat) (placed asOf : Date) : Bool :=
  decide (placed ≤ asOf) && decide (asOf ≤ addYears placed years)

theorem retention_same_for_all_operators :
    manufacturerRetentionYears = mandataryRetentionYears ∧
    mandataryRetentionYears = importerRetentionYears := ⟨rfl, rfl⟩

/-- Source: DL 45/2017 [decreto] art. 11 n.º 1 (vigor 1900-01-01). On the market surveillance authority's request,
an operator must identify who supplied it and/or to whom it supplied the instrument. -/
def mustIdentify (authorityRequested : Bool) : Bool := authorityRequested

/-- Source: DL 45/2017 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Record kept 10 years from the date the instrument
was supplied to the operator (a)) and, separately, from the date the operator supplied it (b)). -/
def identificationRetentionYears : Nat := 10

/-- Source: DL 45/2017 [decreto] art. 11 n.º 2 a), b) (vigor 1900-01-01). Must the record about one instrument still
be kept on `asOf`? `receivedOn` / `suppliedOn` are the two supply events, if they happened. -/
def mustKeepIdentificationRecord (receivedOn suppliedOn : Option Date) (asOf : Date) : Bool :=
  let within : Option Date → Bool
    | some t => decide (t ≤ asOf) && decide (asOf ≤ addYears t identificationRetentionYears)
    | none => false
  within receivedOn || within suppliedOn

/-- When the operator both received and supplied the instrument, the record survives until 10 years after the
supply onwards (the later event), even after the period counted from receipt has ended. -/
theorem art11_later_event_governs (r s a : Date) (hra : r ≤ a) (hsa : s ≤ a)
    (hs : a ≤ addYears s 10) :
    mustKeepIdentificationRecord (some r) (some s) a = true := by
  simp [mustKeepIdentificationRecord, identificationRetentionYears, hsa, hs, hra]

/-! ## Art. 6 — manufacturer's duties -/

/-- Facts and conduct relevant to the manufacturer's duties under art. 6. -/
structure ManufacturerCase where
  designedConforming : Bool        -- a)
  conformityAssessed : Bool        -- b) documentation + art. 13 procedure
  declarationAndMarkings : Bool    -- b) EU declaration, CE and supplementary metrology marking
  docsRetained : Bool              -- c)
  seriesProcedures : Bool          -- d)
  samplingAppropriate : Bool       -- e) judgment: "sempre que for considerado apropriado"
  samplingDone : Bool              -- e)
  identificationOnInstrument : Bool  -- f) (or on the accompanying document if size/nature prevents)
  contactDetails : Bool            -- g)
  declarationAndPtInstructions : Bool -- h)
  believesNonConforming : Bool     -- i) "considerem ou tenham motivos para crer"
  correctiveTaken : Bool           -- i)
  presentsRisk : Bool              -- j)
  authoritiesInformed : Bool       -- j)
  reasonedRequest : Bool           -- k)
  infoProvided : Bool              -- k)
  cooperationRequested : Bool      -- l)
  cooperated : Bool                -- l)

/-- Source: DL 45/2017 [decreto] art. 6 a)-l) (vigor 1900-01-01). The manufacturer placing an instrument on the
market or in service complies with all its duties; the conditional duties bind only when their trigger holds. -/
def manufacturerCompliant (c : ManufacturerCase) : Bool :=
  c.designedConforming && c.conformityAssessed && c.declarationAndMarkings && c.docsRetained &&
  c.seriesProcedures && (!c.samplingAppropriate || c.samplingDone) && c.identificationOnInstrument &&
  c.contactDetails && c.declarationAndPtInstructions && (!c.believesNonConforming || c.correctiveTaken) &&
  (!c.presentsRisk || c.authoritiesInformed) && (!c.reasonedRequest || c.infoProvided) &&
  (!c.cooperationRequested || c.cooperated)

/-! ## Art. 7 — mandataries -/

/-- The manufacturer's duties, by alínea of art. 6. -/
inductive Art6Duty | a | b | c | d | e | f | g | h | i | j | k | l
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Duties 6 a) (design/manufacture conformity) and
6 b) (assessment, declaration, marking) cannot be the object of a mandate. -/
def delegable : Art6Duty → Bool
  | .a | .b => false
  | _ => true

/-- A mandate as written. -/
structure Mandate where
  inWriting : Bool
  coversRetention : Bool     -- n.º 3 a)
  coversInfoOnRequest : Bool -- n.º 3 b)
  coversCooperation : Bool   -- n.º 3 c)
  delegated : List Art6Duty

/-- Source: DL 45/2017 [decreto] art. 7 n.º 1-3 (vigor 1900-01-01). A valid mandate is written, delegates no
non-delegable duty and enables at least the acts of n.º 3 a)-c). -/
def mandateValid (m : Mandate) : Bool :=
  m.inWriting && m.delegated.all delegable && m.coversRetention && m.coversInfoOnRequest &&
  m.coversCooperation

/-- A mandate covering the design duty is never valid, whatever else it says. -/
theorem art7_design_never_delegable (m : Mandate) (h : Art6Duty.a ∈ m.delegated) :
    mandateValid m = false := by
  have : m.delegated.all delegable = false := by
    rw [List.all_eq_false]; exact ⟨_, h, by simp [delegable]⟩
  simp [mandateValid, this]

/-! ## Art. 8 — importers -/

/-- Facts relevant to an importer's placing on the market. -/
structure ImporterCase where
  conforming : Bool                 -- n.º 1
  suspectsNonConformity : Bool      -- n.º 2 e) "considerem ou tenham motivos para crer"
  conformityRestored : Bool         -- n.º 2 e)
  procedureChecked : Bool           -- a)
  docsChecked : Bool                -- b)
  markingAndDeclaration : Bool      -- c)
  art6fgChecked : Bool              -- d)
  contactDetails : Bool             -- g)
  ptInstructions : Bool             -- h)
  storageSafe : Bool                -- i)

/-- Source: DL 45/2017 [decreto] art. 8 n.º 1 e n.º 2 a)-e), g)-i) (vigor 1900-01-01). The importer may place the
instrument on the market: it is conforming, no unresolved suspicion of non-conformity, and the checks are done. -/
def importerMayPlace (c : ImporterCase) : Bool :=
  c.conforming && (!c.suspectsNonConformity || c.conformityRestored) && c.procedureChecked &&
  c.docsChecked && c.markingAndDeclaration && c.art6fgChecked && c.contactDetails && c.ptInstructions &&
  c.storageSafe

/-- Ongoing post-market duties of the importer. -/
structure ImporterAfterMarket where
  presentsRisk : Bool
  informedManufacturerAndAuthority : Bool   -- f)
  samplingAppropriate : Bool
  samplingDone : Bool                       -- j)
  believesNonConforming : Bool
  correctiveTaken : Bool                    -- k)
  otherStatesInformed : Bool                -- l)
  docsRetained : Bool                       -- m)
  reasonedRequest : Bool
  infoProvided : Bool                       -- n)
  cooperated : Bool                         -- o)

/-- Source: DL 45/2017 [decreto] art. 8 n.º 2 f), j)-o) (vigor 1900-01-01). Post-market compliance of the importer;
risk-triggered duties f) and l) bind only on risk, k) only on (believed) non-conformity. -/
def importerAfterMarketCompliant (c : ImporterAfterMarket) : Bool :=
  (!c.presentsRisk || (c.informedManufacturerAndAuthority && c.otherStatesInformed)) &&
  (!c.samplingAppropriate || c.samplingDone) && (!c.believesNonConforming || c.correctiveTaken) &&
  c.docsRetained && (!c.reasonedRequest || c.infoProvided) && c.cooperated

theorem art8_suspicion_blocks (c : ImporterCase) (h1 : c.suspectsNonConformity = true)
    (h2 : c.conformityRestored = false) : importerMayPlace c = false := by
  simp [importerMayPlace, h1, h2]

/-! ## Art. 18 — notifying authority -/

/-- Source: DL 45/2017 [decreto] art. 18 n.º 5 (vigor 1900-01-01). A body may start the notified activities only if
no objection was raised by the Commission or the Member States in the two weeks following notification. -/
def mayStartNotifiedActivity (notifiedOn asOf : Date) (objectionWithinTwoWeeks : Bool) : Bool :=
  !objectionWithinTwoWeeks && decide (Date.addDays notifiedOn 14 < asOf)

/-- IPQ's measures under art. 18 n.º 6. -/
inductive NotificationMeasure | restrict | suspend | withdraw
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 18 n.º 6-7 (vigor 1900-01-01). Once IPAC reports a breach of art. 21, IPQ must
take one of the three measures (chosen by gravity), inform the Commission and Member States, and have the files
handled by another notified body (n.º 7, also on cessation of activity). -/
def ipqActedCorrectly (ipacReportedBreach ceasedActivity : Bool) (measure : Option NotificationMeasure)
    (informed filesReallocated : Bool) : Bool :=
  (!ipacReportedBreach || (measure.isSome && informed)) &&
  (!(measure.isSome || ceasedActivity) || filesReallocated)

/-- Before day 15 after notification the body can never start, even without objections. -/
theorem art18_no_start_within_window (n a : Date) (o : Bool)
    (h : a ≤ Date.addDays n 14) : mayStartNotifiedActivity n a o = false := by
  simp only [mayStartNotifiedActivity, Bool.and_eq_false_iff]
  right; simp only [decide_eq_false_iff_not]
  intro hlt; exact absurd h (Nat.not_le.mpr hlt)

/-! ## Art. 23 — notification request -/

/-- Source: DL 45/2017 [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). The request goes through the Balcão do
Empreendedor form; another legal means is admissible only when the platforms are unavailable. -/
def requestChannelValid (viaBalcao platformsUnavailable otherLegalMeans : Bool) : Bool :=
  viaBalcao || (platformsUnavailable && otherLegalMeans)

/-- Source: DL 45/2017 [decreto] art. 23 n.º 3 (vigor 1900-01-01). IPQ asks IPAC for the accreditation certificate
within five days after the submission of the form. -/
def ipqRequestDeadline (submittedOn : Date) : Date := Date.addDays submittedOn 5

def ipqRequestTimely (submittedOn requestedOn : Date) : Bool :=
  decide (requestedOn ≤ ipqRequestDeadline submittedOn)

/-! ## Art. 27 — national risk procedure -/

/-- Source: DL 45/2017 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The authority must evaluate the instrument against
all relevant requirements when it has sufficient reason to believe it presents public-interest risks. -/
def mustEvaluate (sufficientReasonToBelieveRisk : Bool) : Bool := sufficientReasonToBelieveRisk

/-- Source: DL 45/2017 [decreto] art. 27 n.º 3, 4, 6 (vigor 1900-01-01). After a finding of non-compliance the
authority must demand corrective action within a deadline it sets, tell the notified body, and, if the
non-conformity is not limited to Portugal, tell the Commission and the Member States. -/
def authorityStepsAfterFinding (nonCompliant notOnlyNational demanded toldNotifiedBody toldEU : Bool) : Bool :=
  !nonCompliant || (demanded && toldNotifiedBody && (!notOnlyNational || toldEU))

/-- Source: DL 45/2017 [decreto] art. 27 n.º 8-9 (vigor 1900-01-01). Provisional measures (ban, restriction,
withdrawal, recall) are due when the operator has not taken adequate corrective action by the deadline set under
n.º 3; they are then notified at once to the Commission and the Member States. -/
def provisionalMeasuresDue (deadline asOf : Date) (correctiveTaken : Bool) : Bool :=
  !correctiveTaken && decide (deadline < asOf)

/-- Source: DL 45/2017 [decreto] art. 27 n.º 12 (vigor 1900-01-01). A provisional measure is deemed justified if no
Member State or the Commission objected within three months from receipt of the n.º 9 information. -/
def deemedJustified (receivedOn asOf : Date) (objectionWithinThreeMonths : Bool) : Bool :=
  !objectionWithinThreeMonths && decide (addMonths receivedOn 3 < asOf)

theorem art27_no_provisional_if_corrected (d a : Date) :
    provisionalMeasuresDue d a true = false := by simp [provisionalMeasuresDue]

/-! ## Art. 37 — distribution of fines -/

/-- Recipients of fine proceeds. -/
inductive FineRecipient | estado | autuante | asae | ipq
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 37 a)-d) (vigor 1900-01-01). Share of the fine proceeds (milli-percent):
60 % State, 10 % entity that drew up the report, 20 % ASAE, 10 % IPQ. -/
def fineShare : FineRecipient → Rate
  | .estado => 60000
  | .autuante => 10000
  | .asae => 20000
  | .ipq => 10000

/-- The four shares exhaust the fine exactly. -/
theorem art37_shares_total :
    fineShare .estado + fineShare .autuante + fineShare .asae + fineShare .ipq = 100000 := by decide

theorem art37_amounts_total (f : Cents) :
    scaled f (fineShare .estado) + scaled f (fineShare .autuante) + scaled f (fineShare .asae) +
      scaled f (fineShare .ipq) = f * 100000 := by
  simp only [scaled, fineShare]; omega

/-! ## Art. 42 — transitional rule -/

/-- Source: DL 45/2017 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Cut-off for placing on the market under the old
regime: before 20 April 2016. -/
def oldRegimeCutoff : Date := ⟨2016, 4, 20⟩

/-- Source: DL 45/2017 [decreto] art. 42 n.º 2 (vigor 1900-01-01). End of the permission for model approvals granted
without a term. -/
def unlimitedApprovalEnd : Date := ⟨2016, 10, 30⟩

/-- Source: DL 45/2017 [decreto] art. 42 n.º 1-2 (vigor 1900-01-01). An instrument placed on the market before
20 April 2016 and conforming to DL 71/2011 may still be made available / put into service on `asOf` until its model
approval expires (`approvalExpiry = none`: approval without term, then until 30 October 2016). -/
def transitionalPermission (placedOn : Date) (conformsDL71 : Bool) (approvalExpiry : Option Date)
    (asOf : Date) : Bool :=
  decide (placedOn < oldRegimeCutoff) && conformsDL71 &&
  decide (asOf ≤ (approvalExpiry.getD unlimitedApprovalEnd))

/-- Source: DL 45/2017 [decreto] art. 42 n.º 3 (vigor 1900-01-01). DL 71/2011 art. 16 n.º 3 stays in force until the
specific regulation of art. 41 n.º 2 enters into force. -/
def oldArt16_3InForce (art41RegulationInForce : Bool) : Bool := !art41RegulationInForce

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Entry into force the day after publication; publication
2017-04-27 (DR n.º 82/2017, DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2017, 4, 27⟩ 1

/-- art. 42 n.º 2 is spent at entry into force: no instrument with an approval without term benefits from it on any
date on or after the decree's entry into force. -/
theorem art42_2_spent_at_entry_into_force (p : Date) (c : Bool) (a : Date) (h : entryIntoForce ≤ a) :
    transitionalPermission p c none a = false := by
  have he : entryIntoForce = ⟨2017, 4, 28⟩ := by decide
  rw [he] at h
  simp only [transitionalPermission, Option.getD, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; intro h2
  have h3 : a.key ≤ 20161030 := h2
  have h4 : 20170428 ≤ a.key := h
  omega

end Law.Acts.DL_45_2017.P013
