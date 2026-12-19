import Law.Common

/-!
# DR 9-A/2017 — BUPi georeferenced graphic representation (RGG) and special registration procedures, batch 007

## Articles formalized (all [decreto])
3 (electronic RGG: validation within 20 working days, 20 working days to correct or refusal),
4-A (public domain layers: 30-working-day update duty; overlap with public domain → 20 working days, then
automatic rectification; overlap between public-domain goods → managers notified),
7 (automatic adjustment: overlap < 1 % of the smaller RGG and thickness criterion ce < 0,05; minimum
georeferenceable unit ≤ 0,25 m²; otherwise conciliation under art. 16; same for gaps),
12 (ex officio promotion: trigger conditions, 20-working-day validation while procedures are suspended,
conditions for promotion to count as effected),
16 (administrative conciliation: 20 working days to correct or validation with geometry reserve, 10 working days
to create the procedure, 20 + 20 working days to the hearing, per-overlap outcome),
17 (ex officio initiative: trigger, 90 days, outcomes), 18 (special registration procedure: 30 days preliminary
analysis, 10 days to remedy, outcome), 19-E (summary rejection, 10 days to perfect, impugnation flow),
19-F (opposition within 10 days, decision within 10 days, notification within 5 days),
19-G (appeal within 30 days of notification), 19-I (who is notified; edital posting for 30 days).

## Modelling choices and readings
* Time is an abstract count of days elapsed since the stated trigger (`Nat`). Arts. 3, 4-A, 12 and 16 speak of
  "dias úteis"; arts. 17, 18, 19-E, 19-F, 19-G, 19-I speak of "dias". The unit is recorded in `Period.working`;
  converting calendar dates to working days (holidays) is left to the caller.
* A deadline is met when the act happens on or before the last day (`elapsed ≤ len`).
* Art. 7: areas in cm² and perimeters in cm (`Nat`). π is a parameter given as a fraction `piNum / piDen`
  (no reals in core Lean); ce = 4πA/P² < 0,05 is decided exactly as `80·piNum·A < piDen·P²`.
  "área sobreposta é inferior a 1 %, da RGG de menor área" → `100·overlap < smaller area`.
* Art. 7 n.º 6 is ambiguous at exactly 0,25 m²: "sobreposições inferiores à unidade mínima … cuja área seja igual
  ou inferior a 0,25 m2". Main reading: overlap ≤ 0,25 m² (the unit is "≤ 0,25 m²"); strict reading: < 0,25 m².
  `umg_readings_differ` shows they part exactly at 2 500 cm².
* Judgment and external facts (impossibility of electronic notice, "manifestamente improcedente", "elementos
  essenciais", the Lei 78/2017 art. 5-A n.º 2 exception, pressupostos of Lei 65/2019 art. 1 n.º 1 b)) are inputs.

## Notes (not findings)
* Art. 7 n.º 5 (automatic adjustment by a dividing line) applies only "na situação prevista no número anterior"
  (n.º 4). Overlaps excluded by n.º 6 (≤ 0,25 m²) are excluded from conciliation but given no adjustment rule:
  `tiny_overlap_neither_adjusted_nor_conciliated`. Read as a tolerance (they are below what can be drawn in
  BUPi), so this is a note. Art. 16 n.º 1 ("polígonos não sujeitos a ajuste automático") read with its
  "nos termos do artigo 7.º" refers only to the n.º 3 cases.
* Art. 16: the longest path from the notification of n.º 6 to the conciliation hearing is 40 working days
  (`conciliation_hearing_bound`). Art. 19-F: from the end of the notice period to the notification of the
  decision at most 25 days (`justification_decision_bound`).
* Art. 19-E n.º 7 and 19-F n.º 2 both close the procedure on opposition; consistent.

## Findings
None.

## Left out
Art. 4-A n.º 1, 3-5, 7 (layers, protocols, IRN competence, content of the notice), art. 12 n.º 3, 5, 7, 10,
art. 16 n.º 3, 7-9, 11-12, 14, art. 18 n.º 6, art. 19-E n.º 4, art. 19-F n.º 5-6, art. 19-G n.º 2-3,
art. 19-I n.º 4: organisational / publicity content with nothing to decide.
-/

namespace Law.Acts.DR_9_A_2017.P007

/-- A statutory period: length and whether counted in working days ("dias úteis"). -/
structure Period where
  len : Nat
  working : Bool
  deriving DecidableEq, Repr

/-- An act done `elapsed` days after the trigger is in time iff `elapsed ≤ len`. -/
def Period.inTime (p : Period) (elapsed : Nat) : Bool := decide (elapsed ≤ p.len)

/-- Notification channel used by arts. 3 n.º 5, 4-A n.º 6, 16 n.º 2. -/
inductive Channel | electronic | registeredPost
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 3 n.º 5 (vigor 2026-09-22). Electronic notice, or registered post when electronic is impossible (same rule in art. 4-A n.º 6 and 16 n.º 2). -/
def channel (electronicImpossible : Bool) : Channel :=
  if electronicImpossible then .registeredPost else .electronic

/-! ## Art. 3 -/

/-- Source: DR 9-A/2017 [decreto] art. 3 n.º 4 (vigor 2026-09-22). Validation by the qualified technician within 20 working days of submission. -/
def art3ValidationPeriod : Period := ⟨20, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 3 n.º 5 (vigor 2026-09-22). Period to make corrections after the technician's notice: 20 working days. -/
def art3CorrectionPeriod : Period := ⟨20, true⟩

inductive RggValidation | validated | refused | pending
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 3 n.º 5 (vigor 2026-09-22). Outcome of the correction step: if corrections are needed and not made within 20 working days, validation is refused. `correctedAt = none` = never corrected; `elapsed` = working days since notice. -/
def art3Outcome (needsCorrection : Bool) (correctedAt : Option Nat) (elapsed : Nat) : RggValidation :=
  if !needsCorrection then .validated
  else match correctedAt with
    | some d => if art3CorrectionPeriod.inTime d then .validated
                else .refused
    | none => if elapsed ≤ art3CorrectionPeriod.len then .pending else .refused

/-- Late correction is never saved: once past 20 working days the RGG is refused. -/
theorem art3_late_refused (c : Option Nat) (e : Nat) (hc : ∀ d, c = some d → d > 20) (he : e > 20) :
    art3Outcome true c e = .refused := by
  unfold art3Outcome
  cases c with
  | none => simp [art3CorrectionPeriod]; omega
  | some d =>
    have := hc d rfl
    simp [art3CorrectionPeriod, Period.inTime]; omega

/-! ## Art. 4-A -/

/-- Source: DR 9-A/2017 [decreto] art. 4-A n.º 2 (vigor 2026-09-22). Public-domain managers update the layers within at most 30 working days after the originating fact. -/
def art4AUpdatePeriod : Period := ⟨30, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 4-A n.º 6 (vigor 2026-09-22). Period for the promoter / interested party to rectify an RGG overlapping the public domain: 20 working days. -/
def art4ARectifyPeriod : Period := ⟨20, true⟩

inductive PublicDomainAction
  | none                  -- no overlap, or the Lei 78/2017 art. 5-A n.º 2 case
  | awaitRectification    -- notice sent, within 20 working days
  | rectifiedByParty
  | autoRectified         -- n.º 8: boundaries made to coincide with the public domain
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 4-A n.º 6 (vigor 2026-09-22). Overlap of an RGG with public-domain goods, save the Lei 78/2017 art. 5-A n.º 2 cases, triggers a notice and 20 working days to rectify. -/
def art4ANoticeDue (overlapsPublicDomain lei78Art5AN2Case : Bool) : Bool :=
  overlapsPublicDomain && !lei78Art5AN2Case

/-- Source: DR 9-A/2017 [decreto] art. 4-A n.º 8 (vigor 2026-09-22). After 20 working days without rectification, the RGG is automatically rectified to the public-domain limit. -/
def art4AOutcome (overlapsPublicDomain lei78Art5AN2Case : Bool)
    (rectifiedAt : Option Nat) (elapsed : Nat) : PublicDomainAction :=
  if !art4ANoticeDue overlapsPublicDomain lei78Art5AN2Case then .none
  else match rectifiedAt with
    | some d => if art4ARectifyPeriod.inTime d then .rectifiedByParty else .autoRectified
    | none => if elapsed ≤ art4ARectifyPeriod.len then .awaitRectification else .autoRectified

/-- Source: DR 9-A/2017 [decreto] art. 4-A n.º 9 (vigor 2026-09-22). Overlap between public-domain goods: the managing entities are notified to resolve it (no period, no automatic rule). -/
def art4AManagersNotified (publicDomainGoodsOverlap : Bool) : Bool := publicDomainGoodsOverlap

/-- An overlap with the public domain always ends resolved in favour of the public domain once 20 working days
pass, whatever the party does afterwards. -/
theorem art4A_auto_after_period (r : Option Nat) (e : Nat) (hr : ∀ d, r = some d → d > 20) (he : e > 20) :
    art4AOutcome true false r e = .autoRectified := by
  unfold art4AOutcome art4ANoticeDue
  cases r with
  | none => simp [art4ARectifyPeriod]; omega
  | some d => have := hr d rfl; simp [art4ARectifyPeriod, Period.inTime]; omega

/-! ## Art. 7 -/

/-- Geometry of an overlap (or gap, n.º 7) between two RGG: areas in cm², perimeter of the overlap in cm. -/
structure Overlap where
  area : Nat            -- overlapping (or gap) area, cm²
  perimeter : Nat       -- perimeter of the overlap polygon, cm
  smallerRggArea : Nat  -- area of the smaller of the two RGG, cm²
  deriving Repr

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 6 (vigor 2026-09-22). Minimum georeferenceable unit: 0,25 m² = 2 500 cm². -/
def umgCm2 : Nat := 2500

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 4 (vigor 2026-09-22). Overlap below 1 % of the smaller RGG. -/
def belowOnePercent (o : Overlap) : Bool := decide (100 * o.area < o.smallerRggArea)

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 4 (vigor 2026-09-22). Thickness criterion ce = 4πA/P² < 0,05, i.e. 80·π·A < P², with π = piNum/piDen. -/
def thinSliver (piNum piDen : Nat) (o : Overlap) : Bool :=
  decide (80 * piNum * o.area < piDen * (o.perimeter * o.perimeter))

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 4 (vigor 2026-09-22). Both conditions of the automatic-adjustment exception. -/
def autoAdjustable (piNum piDen : Nat) (o : Overlap) : Bool :=
  belowOnePercent o && thinSliver piNum piDen o

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 6 (vigor 2026-09-22). Overlap below the minimum georeferenceable unit; main reading `≤ 0,25 m²`. -/
def belowUmg (o : Overlap) : Bool := decide (o.area ≤ umgCm2)

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 6 (vigor 2026-09-22). Strict reading ("inferiores à unidade mínima"): `< 0,25 m²`. -/
def belowUmgStrict (o : Overlap) : Bool := decide (o.area < umgCm2)

inductive OverlapTreatment
  | none            -- no overlap / gap
  | autoAdjusted    -- n.º 5: new longitudinal line splitting the area in equal parts
  | tolerated       -- n.º 6: excluded from n.º 3, no rule given
  | conciliation    -- n.º 3: procedure of art. 16
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 3 (vigor 2026-09-22). Treatment of a persisting overlap (or gap, n.º 7): exceptions of n.º 4/5 and n.º 6, otherwise art. 16 conciliation. -/
def treatment (piNum piDen : Nat) (o : Overlap) : OverlapTreatment :=
  if o.area = 0 then .none
  else if autoAdjustable piNum piDen o then .autoAdjusted
  else if belowUmg o then .tolerated
  else .conciliation

/-- Source: DR 9-A/2017 [decreto] art. 7 n.º 7 (vigor 2026-09-22). Gaps between polygons get the n.º 4 and n.º 6 exceptions (same `treatment`). -/
def gapTreatment (piNum piDen : Nat) (gap : Overlap) : OverlapTreatment := treatment piNum piDen gap

/-- Note: an overlap of ≤ 0,25 m² that is not a thin sliver gets neither the n.º 5 adjustment nor conciliation. -/
theorem tiny_overlap_neither_adjusted_nor_conciliated (pn pd : Nat) (o : Overlap)
    (h0 : o.area ≠ 0) (h : o.area ≤ 2500) (hn : autoAdjustable pn pd o = false) :
    treatment pn pd o = .tolerated := by
  simp [treatment, h0, hn, belowUmg, umgCm2, h]

/-- The two readings of n.º 6 differ only at exactly 0,25 m². -/
theorem umg_readings_differ (o : Overlap) : belowUmg o ≠ belowUmgStrict o ↔ o.area = 2500 := by
  simp [belowUmg, belowUmgStrict, umgCm2]; omega

/-- Shrinking an overlap (same perimeter and parcels) never takes it out of the n.º 4 exception. -/
theorem autoAdjustable_mono (pn pd : Nat) (o : Overlap) (a : Nat) (ha : a ≤ o.area)
    (h : autoAdjustable pn pd o = true) : autoAdjustable pn pd { o with area := a } = true := by
  simp [autoAdjustable, belowOnePercent, thinSliver] at *
  obtain ⟨h1, h2⟩ := h
  refine ⟨by omega, ?_⟩
  have : 80 * pn * a ≤ 80 * pn * o.area := Nat.mul_le_mul_left _ ha
  omega

/-- An overlap of 1 % or more of the smaller RGG and above 0,25 m² always goes to conciliation. -/
theorem large_overlap_conciliation (pn pd : Nat) (o : Overlap)
    (h1 : o.smallerRggArea ≤ 100 * o.area) (h2 : o.area > 2500) :
    treatment pn pd o = .conciliation := by
  have h0 : o.area ≠ 0 := by omega
  have hb : belowOnePercent o = false := by simp [belowOnePercent]; omega
  simp [treatment, h0, autoAdjustable, hb, belowUmg, umgCm2]; omega

/-! ## Art. 12 -/

/-- Source: DR 9-A/2017 [decreto] art. 12 n.º 2 (vigor 2026-09-22). Ex officio promotion of the RGG by the Lei 78/2017 art. 6 n.º 2 entities, in permit / prior-communication procedures, when the applicant did not present the RGG and the entity decides; or on the entity's own initiative. -/
def art12PromotionDue (isArt6N2Entity inPermitOrPriorCommunication applicantPresentedRgg
    entityDecidesFinally ownInitiative : Bool) : Bool :=
  isArt6N2Entity && ((inPermitOrPriorCommunication && !applicantPresentedRgg && entityDecidesFinally)
    || ownInitiative)

/-- Source: DR 9-A/2017 [decreto] art. 12 n.º 8 (vigor 2026-09-22). With a scheduled appointment with a qualified technician, the procedures are suspended until validation is communicated, which should occur within 20 working days. -/
def art12ValidationPeriod : Period := ⟨20, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 12 n.º 8 (vigor 2026-09-22). The administrative procedure is suspended until the validation (with or without reserves) is communicated. -/
def art12Suspended (appointmentScheduled validationCommunicated : Bool) : Bool :=
  appointmentScheduled && !validationCommunicated

/-- Source: DR 9-A/2017 [decreto] art. 12 n.º 9 (vigor 2026-09-22). Ex officio promotion of rústico / misto RGG counts as effected when it respects the attribute structure and boundary adjustments (a) and follows art. 9 n.º 3 (b). -/
def art12Effected (rusticoOrMisto respectsAttributesAndBoundaries followsArt9N3 : Bool) : Bool :=
  rusticoOrMisto && respectsAttributesAndBoundaries && followsArt9N3

/-! ## Art. 16 -/

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 2 (vigor 2026-09-22). Ex officio start: 20 working days to correct, else the RGG stays validated with geometry reserve for all parcels. -/
def art16CorrectionPeriod : Period := ⟨20, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 5 (vigor 2026-09-22). The conciliator creates the procedure in BUPi within 10 working days of the request (or its perfecting); may reject liminarily for lack of essential elements. -/
def art16CreationPeriod : Period := ⟨10, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 6 (vigor 2026-09-22). Non-requesting parties have 20 working days to correct boundaries or agree. -/
def art16AgreementPeriod : Period := ⟨20, true⟩

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 10 (vigor 2026-09-22). Hearing held within the 20 working days after the n.º 6 period ends. -/
def art16HearingWindow : Period := ⟨20, true⟩

inductive ConciliationResult
  | resolved            -- corrected or agreed (n.º 6, 9, 13)
  | validatedWithReserve -- n.º 2 / n.º 10: no agreement, validation kept with reserve
  | liminarRejection     -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 2 (vigor 2026-09-22). Ex officio procedure: correction within 20 working days resolves; otherwise geometry reserve. -/
def art16OfficioOutcome (correctedAt : Option Nat) : ConciliationResult :=
  match correctedAt with
  | some d => if art16CorrectionPeriod.inTime d then .resolved else .validatedWithReserve
  | none => .validatedWithReserve

/-- Source: DR 9-A/2017 [decreto] art. 16 n.º 13 (vigor 2026-09-22). Per overlap in a requested procedure: liminar rejection (n.º 5), resolved if corrected/agreed in the n.º 6 period or agreed at the hearing (n.º 10, 13), else validation with reserve (n.º 10). -/
def art16OverlapOutcome (missingEssentialElements rejected : Bool)
    (resolvedInPeriodAt : Option Nat) (agreedAtHearing : Bool) : ConciliationResult :=
  if missingEssentialElements && rejected then .liminarRejection
  else match resolvedInPeriodAt with
    | some d => if art16AgreementPeriod.inTime d then .resolved
                else if agreedAtHearing then .resolved else .validatedWithReserve
    | none => if agreedAtHearing then .resolved else .validatedWithReserve

/-- Latest hearing date counted from the n.º 6 notice: 20 + 20 = 40 working days. -/
theorem conciliation_hearing_bound (t : Nat) (h : t ≤ art16AgreementPeriod.len + art16HearingWindow.len) :
    t ≤ 40 := by simpa [art16AgreementPeriod, art16HearingWindow] using h

/-- Liminar rejection is only possible when essential elements are missing. -/
theorem art16_rejection_needs_missing (m r : Bool) (x : Option Nat) (a : Bool)
    (h : art16OverlapOutcome m r x a = .liminarRejection) : m = true := by
  cases m <;> simp [art16OverlapOutcome] at h ⊢
  cases x with
  | none => cases a <;> simp at h
  | some d => by_cases hd : art16AgreementPeriod.inTime d = true <;> cases a <;> simp [hd] at h

/-! ## Art. 17 -/

/-- Source: DR 9-A/2017 [decreto] art. 17 n.º 1 (vigor 2026-09-22). Trigger: parcel not described, or described without acquisition / ownership recognition / possession registration in force. -/
def art17Trigger (described hasRegistrationInForce : Bool) : Bool :=
  !described || !hasRegistrationInForce

/-- Source: DR 9-A/2017 [decreto] art. 17 n.º 1 (vigor 2026-09-22). Matrix holders have 90 days from the IRN notice. -/
def art17Period : Period := ⟨90, false⟩

inductive Art17Response
  | promoteSpecialRegistration (rggObtainedIfNonCadastral : Bool)  -- a)
  | declareOwner (indicatesOther : Bool)                            -- b)
  deriving DecidableEq, Repr

inductive Art17Next
  | specialRegistration | notifyIndicatedPerson | ownerDeclared | unknownOwnerProcedure | waiting
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 17 n.º 2 (vigor 2026-09-22). Outcome: compliance within 90 days (a / b, n.º 3 notifies the indicated person); otherwise the unknown-owner procedure (DL 15/2019). Under a) for a non-cadastral matrix the RGG must be obtained first. -/
def art17Outcome (nonCadastral : Bool) (resp : Option (Art17Response × Nat)) (elapsed : Nat) : Art17Next :=
  match resp with
  | some (r, d) =>
    if !art17Period.inTime d then .unknownOwnerProcedure
    else match r with
      | .promoteSpecialRegistration rgg =>
          if nonCadastral && !rgg then .unknownOwnerProcedure else .specialRegistration
      | .declareOwner other => if other then .notifyIndicatedPerson else .ownerDeclared
  | none => if elapsed ≤ art17Period.len then .waiting else .unknownOwnerProcedure

/-! ## Art. 18 -/

/-- Source: DR 9-A/2017 [decreto] art. 18 n.º 1 (vigor 2026-09-22). Preliminary analysis within 30 days of the start, after checking RGG (non-cadastral rústico) or CGP (cadastral) in BUPi. -/
def art18AnalysisPeriod : Period := ⟨30, false⟩

/-- Source: DR 9-A/2017 [decreto] art. 18 n.º 2 (vigor 2026-09-22). 10 days to remedy deficiencies that are not refusal grounds (CRP art. 69 n.º 1 c/d) and cannot be remedied ex officio. -/
def art18RemedyPeriod : Period := ⟨10, false⟩

inductive Art18Result | registered | closed | extinguished | pending
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 18 n.º 4 (vigor 2026-09-22). Outcome: change of the Lei 65/2019 pressupostos → automatic extinction (n.º 7); refusal-ground deficiency or unremedied in 10 days → closed (n.º 5); otherwise registration (n.º 4). -/
def art18Outcome (pressupostosHold refusalGround hasRemediableDeficiency : Bool)
    (remediedAt : Option Nat) (elapsed : Nat) : Art18Result :=
  if !pressupostosHold then .extinguished
  else if refusalGround then .closed
  else if !hasRemediableDeficiency then .registered
  else match remediedAt with
    | some d => if art18RemedyPeriod.inTime d then .registered else .closed
    | none => if elapsed ≤ art18RemedyPeriod.len then .pending else .closed

/-- Source: DR 9-A/2017 [decreto] art. 18 n.º 7 (vigor 2026-09-22). Extinction prevails over everything else. -/
theorem art18_extinction_prevails (r h : Bool) (x : Option Nat) (e : Nat) :
    art18Outcome false r h x e = .extinguished := by simp [art18Outcome]

/-! ## Art. 19-E -/

/-- Source: DR 9-A/2017 [decreto] art. 19-E n.º 2 (vigor 2026-09-22). 10 days to perfect the request (documents or complementary declaration), under penalty of summary rejection. -/
def art19EPerfectPeriod : Period := ⟨10, false⟩

/-- Source: DR 9-A/2017 [decreto] art. 19-E n.º 2 (vigor 2026-09-22). Perfecting is required (a / b) unless the registry can obtain the missing elements itself (n.º 3). -/
def art19EInviteDue (missingDocProof missingIdentification registryCanObtain : Bool) : Bool :=
  (missingDocProof || missingIdentification) && !registryCanObtain

inductive Art19EResult | proceeds | liminarRejection | pending
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 19-E n.º 1 (vigor 2026-09-22). Manifestly unfounded → may be rejected (input); invited and not perfected in 10 days → rejected. -/
def art19EOutcome (manifestlyUnfounded rejectOnThatGround inviteDue : Bool)
    (perfectedAt : Option Nat) (elapsed : Nat) : Art19EResult :=
  if manifestlyUnfounded && rejectOnThatGround then .liminarRejection
  else if !inviteDue then .proceeds
  else match perfectedAt with
    | some d => if art19EPerfectPeriod.inTime d then .proceeds else .liminarRejection
    | none => if elapsed ≤ art19EPerfectPeriod.len then .pending else .liminarRejection

inductive ImpugnationPath | proceeds | closedByOpposition | sentToCourt
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 19-E n.º 5 (vigor 2026-09-22). Impugnation of the rejection: repaired → proceeds; otherwise the last titular is notified (n.º 6), opposition closes (n.º 7), none sends to court (n.º 8). -/
def art19EImpugnation (repaired opposition : Bool) : ImpugnationPath :=
  if repaired then .proceeds else if opposition then .closedByOpposition else .sentToCourt

/-! ## Art. 19-F, 19-G -/

/-- Source: DR 9-A/2017 [decreto] art. 19-F n.º 1 (vigor 1900-01-01). Opposition within 10 days after the notice period ends. -/
def art19FOppositionPeriod : Period := ⟨10, false⟩

/-- Source: DR 9-A/2017 [decreto] art. 19-F n.º 3 (vigor 1900-01-01). Without opposition, decision within 10 days. -/
def art19FDecisionPeriod : Period := ⟨10, false⟩

/-- Source: DR 9-A/2017 [decreto] art. 19-F n.º 4 (vigor 1900-01-01). Interested parties and the Ministério Público notified of the decision within 5 days. -/
def art19FNotifyPeriod : Period := ⟨5, false⟩

inductive Art19FResult | closedByOpposition | decision
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 19-F n.º 2 (vigor 1900-01-01). A timely opposition closes the procedure; otherwise a decision is given. -/
def art19FOutcome (oppositionAt : Option Nat) : Art19FResult :=
  match oppositionAt with
  | some d => if art19FOppositionPeriod.inTime d then .closedByOpposition else .decision
  | none => .decision

/-- From the end of the notice period, the decision is notified at most 10 + 10 + 5 = 25 days later. -/
theorem justification_decision_bound (t : Nat)
    (h : t ≤ art19FOppositionPeriod.len + art19FDecisionPeriod.len + art19FNotifyPeriod.len) : t ≤ 25 := by
  simpa [art19FOppositionPeriod, art19FDecisionPeriod, art19FNotifyPeriod] using h

/-- Source: DR 9-A/2017 [decreto] art. 19-G n.º 1 (vigor 1900-01-01). Appeal from the registrar's decision to the 1st-instance court within 30 days of notification. -/
def art19GAppealPeriod : Period := ⟨30, false⟩

/-- Source: DR 9-A/2017 [decreto] art. 19-G n.º 1 (vigor 1900-01-01). Appeal admissible iff filed (at the registry, n.º 3) within 30 days of notification. -/
def art19GAppealTimely (daysSinceNotification : Nat) : Bool := art19GAppealPeriod.inTime daysSinceNotification

/-! ## Art. 19-I -/

inductive TitularStatus | known | absentUnknownPlace | deceased
  deriving DecidableEq, Repr

inductive NoticeMode | none | personal | edital | heirs
  deriving DecidableEq, Repr

/-- Source: DR 9-A/2017 [decreto] art. 19-I n.º 2 (vigor 1900-01-01). The last titular is notified (n.º 1: restoring / new chain of title and missing title with his intervention); edital if absent in unknown place, heirs (no habilitação) if deceased. -/
def art19INotice (chainOfTitle missingTitleWithTitular : Bool) (s : TitularStatus) : NoticeMode :=
  if !(chainOfTitle && missingTitleWithTitular) then .none
  else match s with
    | .known => .personal
    | .absentUnknownPlace => .edital
    | .deceased => .heirs

/-- Source: DR 9-A/2017 [decreto] art. 19-I n.º 3 (vigor 1900-01-01). Edital notices are posted for 30 days (registry, parish of the parcel, and when justified parish of last residence). -/
def art19IEditalPeriod : Period := ⟨30, false⟩

end Law.Acts.DR_9_A_2017.P007
