import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 150/2015 (prevenção de acidentes graves com substâncias perigosas, "Seveso III") — batch 013

## Articles formalized
Context `decreto`: 3, 7, 9, 11, 12, 14, 15, 16, 18, 19, 20, 21, 22, 23, 24, 26, 27, 28, 30,
33, 37, 38. Nothing triaged.

## Modelling choices and readings
* Entry into force (art. 54, read in this session): "no dia seguinte ao da sua publicação"; publication in DR
  n.º 151/2015, Série I, 2015-08-05 (DB header), so 2015-08-06 (`entryIntoForce`).
* Periods in "dias" addressed to the administration (APA, ANPC, câmara municipal) are taken as a number of days
  already elapsed, `elapsed : Nat`, counted under whatever counting rule applies (the act does not fix one; art. 46
  n.º 11, read in this session, makes decision periods start with payment of the fees; art. 48 sends integrated
  SIR procedures to the SIR periods). `Law.Prazos.cpaEnd` can produce such counts. A suspension (pending additional
  elements) adds the suspended days to the period.
* Periods in months / years run from a date to the same day later, clamped to month end (`Law.Prazos.addMonths`);
  the last day counts. "Previamente a" an event = strictly before the event date. "Até à entrada em funcionamento"
  = on or before.
* Art. 3 d)/e): the tier depends on Annex I quantities, which are outside this batch: the aggregated quantity of each
  part (after note 4's addition rule) and the column 2 / column 3 thresholds are inputs. D) says "inferiores às
  quantidades indicadas na coluna 3 da parte 1 ou na coluna 3 da parte 2": read with e) prevailing (below column 3
  in both parts); `lowerLiteral_overlaps_upper` shows the literal "ou" would make some upper-tier sites also
  lower-tier (drafting, not a finding: e) and the rest of the act clearly treat the tiers as exclusive).
* Art. 3 f), k), m) (status existing / new / other) use the dates of construction start and of coming into scope or
  changing tier; "após" / "em data posterior à" entrada em vigor is read strictly (after 2015-08-06).
* Art. 7 n.º 2: a point outside the establishment is in the first zone if lethal effects are possible, else in the
  second if irreversible effects are possible. N.º 3: the portaria deadline (60 days after publication) is counted
  as calendar days, a duty of the Government, spent.
* Art. 9 n.º 7 (lapse four years "sobre a data da sua emissão") runs from an emission date, which a tacit approval
  (n.º 6) does not have: `lapsed_tacit_literal` vs `lapsed_tacit_formation` give the two readings. Note only: the
  general administrative-law equivalence of tacit approval to an express act (not read here) may close it.
* Art. 19 n.º 5 says "falta de emissão de parecer" for what n.º 1 calls "aprovação": read as the same act (note).
* Art. 20: the report due on 30 April of year Y covers year Y−1; n.º 3 / n.º 4 decide whether a new / other
  upper-tier establishment has an audit for its first year (cut-off 1 July, inclusive).
* Art. 21 n.º 1 c) does not restrict external plans to upper tier; art. 24 n.º 1 does ("estabelecimentos de nível
  superior"), and art. 24 n.º 9 lets ANPC dispense the plan (Bool input).
* Art. 27: "uma vez por ano" / "de dois em dois anos" / "de três em três anos" = the next exercise no later than one
  / two / three years after the previous one. N.º 3 requires "antecedência mínima de 10 dias"; n.º 2 (municipal
  exercises) says only "antecedência de 10 dias", read also as a minimum.
* Art. 28 n.º 2: for an uncontrolled incident only duties a) and d) apply. N.º 3: for operators of the Sistema
  Petrolífero Nacional the ENMC replaces the licensing entity as recipient of c) to e).
* Art. 30 n.º 4 d): reports due 2019-01-31 and every four years after (2023-01-31, 2027-01-31, …).
* Art. 37 n.º 3: maximum interval between site visits 1 year (upper) / 3 years (lower), lifted when IGAMAOT has a
  programme based on a systematic appraisal (then the programme's own frequency, an input, governs).
* Art. 38 n.º 3 ("prazo razoável") is a judgment left as an input.

## Findings
* `status_gap_at_entry`: depends on the reading. It is about an establishment that comes into scope,
  or changes tier, on the very day the decree-law enters into force and through the decree-law
  itself (e.g. Annex I categories that differ from DL 254/2007). Art. 3 f) requires coverage by
  DL 254/2007 «sem ter alterado o seu enquadramento como nível inferior ou nível superior»; k) ii)
  requires the change to come «após a entrada em vigor do presente decreto-lei» and m) «em data
  posterior à entrada em vigor do presente decreto-lei».
  - «após» and «em data posterior» are strict: that establishment is neither existing, new nor
    other, and has no deadline under arts. 12 n.º 2 d), 14 n.º 1 b), 18 n.º 1 b), 22 n.º 1 b), 23
    n.º 1 b), 24 n.º 2 b);
  - the day of entry into force counts, since the establishment only comes into scope with it: it is
    an «Outro estabelecimento» of m) (`status_gap_closed_inclusive`). No defect.

## Left out
Art. 3 definitions without a decidable condition (a, b, c, g, h, i, j, l, n, p, r, s); art. 7 n.º 1 ("adequadas");
art. 11 n.º 5 and the content of n.º 4; art. 16 n.º 2, 3, 5 (content of the policy); art. 21 n.º 2, 3; art. 22 n.º 2,
3; art. 23 n.º 2; art. 24 n.º 7, 8, 10; art. 26 n.º 1, 2, 4–7; art. 30 n.º 1–3 and content; art. 33 n.º 1–3, 5 b);
art. 37 n.º 1, 2, 4–6.
-/

namespace Law.Acts.DL_150_2015.P013

open Law

abbrev addMonths := Law.Prazos.addMonths
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- Source: DL 150/2015 [decreto] art. 54 (vigor 1900-01-01). Publication date (DR n.º 151/2015, Série I, 2015-08-05). -/
def publication : Date := ⟨2015, 8, 5⟩

/-- Source: DL 150/2015 [decreto] art. 54 (vigor 1900-01-01). Entry into force on the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

example : entryIntoForce = ⟨2015, 8, 6⟩ := by decide +kernel

/-! ## Common vocabulary -/

inductive Tier | none | lower | upper
  deriving DecidableEq, Repr

inductive Authority | APA | IGAMAOT | ANPC | municipality | licensing | ENMC | emergency
  deriving DecidableEq, Repr

/-- Status of an establishment, art. 3 f), k), m). -/
inductive Status | existing | new | other
  deriving DecidableEq, Repr

/-! ## Art. 3 — tiers and status -/

/-- Aggregated quantity of one part of Annex I and its column 2 / column 3 thresholds (Annex I values are inputs). -/
structure PartReading where
  qty  : Nat
  col2 : Nat
  col3 : Nat

/-- Source: DL 150/2015 [decreto] art. 3 e) (vigor 1900-01-01). Upper tier: quantity ≥ column 3 of part 1 or of part 2. -/
def isUpper (p1 p2 : PartReading) : Bool := decide (p1.col3 ≤ p1.qty) || decide (p2.col3 ≤ p2.qty)

/-- Source: DL 150/2015 [decreto] art. 3 d) (vigor 1900-01-01). Lower tier: ≥ column 2 of a part and not upper tier (reading with e) prevailing). -/
def isLower (p1 p2 : PartReading) : Bool :=
  (decide (p1.col2 ≤ p1.qty) || decide (p2.col2 ≤ p2.qty)) && !isUpper p1 p2

/-- Source: DL 150/2015 [decreto] art. 3 d) (vigor 1900-01-01). Literal d): "inferiores às ... coluna 3 da parte 1 ou ... da parte 2". -/
def isLowerLiteral (p1 p2 : PartReading) : Bool :=
  (decide (p1.col2 ≤ p1.qty) || decide (p2.col2 ≤ p2.qty)) &&
  (decide (p1.qty < p1.col3) || decide (p2.qty < p2.col3))

/-- Source: DL 150/2015 [decreto] art. 3 d), e), o) (vigor 1900-01-01). Tier of an establishment. -/
def tierOf (p1 p2 : PartReading) : Tier :=
  if isUpper p1 p2 then .upper else if isLower p1 p2 then .lower else .none

theorem lower_upper_exclusive (p1 p2 : PartReading) : ¬ (isLower p1 p2 = true ∧ isUpper p1 p2 = true) := by
  simp [isLower]

/-- With column 2 ≤ column 3 (as in Annex I), an upper-tier site also meets the lower threshold: tiers are nested. -/
theorem upper_meets_col2 (p1 p2 : PartReading) (h1 : p1.col2 ≤ p1.col3) (h2 : p2.col2 ≤ p2.col3)
    (h : isUpper p1 p2 = true) : p1.col2 ≤ p1.qty ∨ p2.col2 ≤ p2.qty := by
  simp [isUpper] at h; omega

/-- The literal "ou" of d) overlaps with e): a site above column 3 in part 1 but below it in part 2. -/
theorem lowerLiteral_overlaps_upper :
    isLowerLiteral ⟨10, 1, 5⟩ ⟨0, 1, 5⟩ = true ∧ isUpper ⟨10, 1, 5⟩ ⟨0, 1, 5⟩ = true := by decide

/-- Facts deciding the status of art. 3 f), k), m). -/
structure History where
  coveredBy254 : Bool        -- covered by DL 254/2007
  tierUnchanged : Bool       -- tier under this DL equals tier under DL 254/2007
  constructionStart : Date
  /-- date the site came into scope or changed tier under this DL, if it did -/
  scopeOrTierChange : Option Date
  dueToInventoryModification : Bool

/-- Source: DL 150/2015 [decreto] art. 3 f) (vigor 1900-01-01). Existing establishment. -/
def isExisting (h : History) : Bool :=
  h.coveredBy254 && decide (h.constructionStart < entryIntoForce) && h.tierUnchanged

/-- Source: DL 150/2015 [decreto] art. 3 k) ii) (vigor 1900-01-01). New by coming into scope / tier change after entry into force, due to modifications changing the inventory. -/
def isNewByChange (h : History) : Bool :=
  match h.scopeOrTierChange with
  | some d => decide (entryIntoForce < d) && h.dueToInventoryModification
  | none => false

/-- Source: DL 150/2015 [decreto] art. 3 k) (vigor 1900-01-01). New establishment: construction started after entry into force (i) or k) ii). -/
def isNew (h : History) : Bool := decide (entryIntoForce < h.constructionStart) || isNewByChange h

/-- Source: DL 150/2015 [decreto] art. 3 m) (vigor 1900-01-01). Other establishment: into scope / tier change after entry into force, not due to inventory modifications. -/
def isOther (h : History) : Bool :=
  match h.scopeOrTierChange with
  | some d => decide (entryIntoForce < d) && !h.dueToInventoryModification
  | none => false

theorem newByChange_other_exclusive (h : History) : ¬ (isNewByChange h = true ∧ isOther h = true) := by
  unfold isNewByChange isOther
  cases h.scopeOrTierChange <;> simp
  intro _ h1 _; simp [h1]

/-- Finding that depends on the reading: if «em data posterior à entrada em vigor» is strict, a site
built in 2000, outside DL 254/2007, brought into scope by this DL on its entry-into-force day (or a
DL 254/2007 site whose tier changes that day) is neither existing, new nor other. No defect if the
day counts. -/
theorem status_gap_at_entry :
    let h1 : History := ⟨false, true, ⟨2000, 1, 1⟩, some entryIntoForce, false⟩
    let h2 : History := ⟨true, false, ⟨2000, 1, 1⟩, some entryIntoForce, false⟩
    (isExisting h1 = false ∧ isNew h1 = false ∧ isOther h1 = false) ∧
    (isExisting h2 = false ∧ isNew h2 = false ∧ isOther h2 = false) := by decide

/-- Inclusive reading of "após"/"em data posterior" ("on or after"), for comparison. -/
def isOtherInclusive (h : History) : Bool :=
  match h.scopeOrTierChange with
  | some d => decide (entryIntoForce ≤ d) && !h.dueToInventoryModification
  | none => false

/-- The reading without the defect: if the day of entry into force counts, the site is an «Outro
estabelecimento». -/
theorem status_gap_closed_inclusive :
    isOtherInclusive ⟨false, true, ⟨2000, 1, 1⟩, some entryIntoForce, false⟩ = true := by decide

/-! ## Art. 7 — hazard zones -/

inductive Zone | first | second | noZone
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Zone of a point: outside the establishment, lethal effects possible → first; irreversible → second. -/
def zoneOf (outsideEstablishment lethalPossible irreversiblePossible : Bool) : Zone :=
  if !outsideEstablishment then .noZone
  else if lethalPossible then .first
  else if irreversiblePossible then .second
  else .noZone

/-- Source: DL 150/2015 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Deadline for the methodology portaria: 60 days after publication. -/
def zonePortariaDeadline : Date := publication.addDays 60

theorem zone_inside_none (l i : Bool) : zoneOf false l i = .noZone := by simp [zoneOf]

/-! ## Art. 9 — location-compatibility procedure -/

/-- Source: DL 150/2015 [decreto] art. 9 n.º 2, n.º 3 a) (vigor 1900-01-01). Decision period: 50 days, extended by days suspended awaiting additional elements. -/
def decisionDeadline9 (suspendedDays : Nat) : Nat := 50 + suspendedDays

/-- Source: DL 150/2015 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Tacit approval: no decision issued within the n.º 2 period. -/
def tacitApproval9 (decisionDay : Option Nat) (today suspendedDays : Nat) : Bool :=
  decide (decisionDeadline9 suspendedDays < today) &&
  (match decisionDay with
   | none => true
   | some d => decide (decisionDeadline9 suspendedDays < d))

/-- Source: DL 150/2015 [decreto] art. 9 n.º 3 a) (vigor 1900-01-01). APA may ask for additional elements only once, within 15 days. -/
def mayRequestElements9 (priorRequests day : Nat) : Bool := priorRequests == 0 && decide (day ≤ 15)

/-- Source: DL 150/2015 [decreto] art. 9 n.º 3 b) (vigor 1900-01-01). Liminar rejection within 15 days when the gaps cannot be remedied. -/
def mayRejectLiminarly9 (gapsRemediable : Bool) (day : Nat) : Bool := !gapsRemediable && decide (day ≤ 15)

/-- Source: DL 150/2015 [decreto] art. 9 n.º 4 (vigor 1900-01-01). After a request, APA must reject if gaps remain once the elements are received, or if the operator's submission period lapsed without them. -/
def mustRejectAfterRequest9 (received gapsRemain submissionPeriodLapsed : Bool) : Bool :=
  (received && gapsRemain) || (!received && submissionPeriodLapsed)

/-- Source: DL 150/2015 [decreto] art. 9 n.º 4 (vigor 1900-01-01). That rejection is due within 5 days of receipt of the elements. -/
def rejectionOnTime9 (daysSinceReceipt : Nat) : Bool := decide (daysSinceReceipt ≤ 5)

/-- Favourable outcome of the procedure. -/
inductive Approval | express (emission : Date) | tacit (formation : Date)

/-- Source: DL 150/2015 [decreto] art. 9 n.º 7 (vigor 1900-01-01). A favourable decision lapses once four years have passed since its emission without construction or operation having started (literal: tacit approvals have no emission). -/
def lapsed9 (a : Approval) (started : Bool) (today : Date) : Bool :=
  match a with
  | .express e => !started && decide (addYears e 4 < today)
  | .tacit _ => false

/-- Reading counting the four years from the formation of the tacit approval. -/
def lapsed9Formation (a : Approval) (started : Bool) (today : Date) : Bool :=
  match a with
  | .express e | .tacit e => !started && decide (addYears e 4 < today)

theorem lapsed_tacit_literal (f t : Date) : lapsed9 (.tacit f) false t = false := rfl

theorem lapsed_tacit_formation :
    lapsed9Formation (.tacit ⟨2016, 1, 1⟩) false ⟨2030, 1, 1⟩ = true := by decide

/-- Source: DL 150/2015 [decreto] art. 9 n.º 8 (vigor 1900-01-01). Extension may be requested before the lapse, with reasons and information on maintained conditions. -/
def extensionRequestAdmissible9 (emission request : Date) (reasonsAndInfo : Bool) : Bool :=
  decide (request ≤ addYears emission 4) && reasonsAndInfo

inductive SpecialRegime | none | aia | explosives
  deriving DecidableEq, Repr

inductive Route9 | standalone | integratedInAIA | replacedBySafetyDistances
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 9 n.º 9, n.º 10 (vigor 1900-01-01). AIA projects integrate the procedure; explosives projects with only P1a/P1b substances replace the opinion by the safety-distance assessment; with other substances, case by case. -/
def route9 (r : SpecialRegime) (onlyP1aP1b caseByCaseAccepted : Bool) : Route9 :=
  match r with
  | .none => .standalone
  | .aia => .integratedInAIA
  | .explosives => if onlyP1aP1b || caseByCaseAccepted then .replacedBySafetyDistances else .standalone

theorem tacit9_not_before_deadline (d : Option Nat) (s t : Nat) (h : t ≤ 50 + s) :
    tacitApproval9 d t s = false := by
  simp [tacitApproval9, decisionDeadline9]; omega

/-! ## Art. 11 — public participation -/

inductive Decision11 | art8n1 | art10n1a | art10n1b | art10n4
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Public participation is required for art. 8 n.º 1 projects and art. 10 n.º 1 b) and n.º 4 decisions. -/
def participationRequired : Decision11 → Bool
  | .art8n1 | .art10n1b | .art10n4 => true
  | .art10n1a => false

/-- Source: DL 150/2015 [decreto] art. 11 n.º 2 (vigor 2026-06-28). The consultation lasts 15 days. -/
def consultationPeriodOk (days : Nat) : Bool := days == 15

/-- Source: DL 150/2015 [decreto] art. 11 n.º 3 (vigor 2026-06-28). Elements disclosed; b) only when applicable. -/
structure Disclosure where
  object : Bool
  aiaOrConsultation : Bool
  aiaApplicable : Bool
  authorityAndHowTo : Bool
  natureOfDecision : Bool
  datesAndPlaces : Bool
  modalities : Bool

/-- Source: DL 150/2015 [decreto] art. 11 n.º 3 (vigor 2026-06-28). Disclosure complete: a), c)–f) and b) where applicable. -/
def disclosureComplete (d : Disclosure) : Bool :=
  d.object && (!d.aiaApplicable || d.aiaOrConsultation) && d.authorityAndHowTo &&
  d.natureOfDecision && d.datesAndPlaces && d.modalities

/-- Source: DL 150/2015 [decreto] art. 11 n.º 4 (vigor 2026-06-28). Access to the documentation within 5 days after it is deemed conforming (art. 9 n.º 5). -/
def accessOnTime11 (daysAfterConformity : Nat) : Bool := decide (daysAfterConformity ≤ 5)

/-- Source: DL 150/2015 [decreto] art. 11 n.º 6 (vigor 2026-06-28). Plans/programmes associated with art. 8 n.º 1 a) / art. 10 n.º 1 b) projects and outside DL 232/2007 are also subject. -/
def planParticipationRequired (associatedWithProject underDL232 : Bool) : Bool :=
  associatedWithProject && !underDL232

/-! ## Art. 12 — hazard-zone register -/

inductive ZoneCase | existingUpper | existingLower | substantialNoIncrease | other
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Last day for the zone proposal: 1 year (existing upper), 2 years (existing lower) from entry into force; start of operation (substantial change without increased hazard); 18 months from coming into scope (other). -/
def zoneProposalDeadline (c : ZoneCase) (scopeDate operationStart : Date) : Date :=
  match c with
  | .existingUpper => addYears entryIntoForce 1
  | .existingLower => addYears entryIntoForce 2
  | .substantialNoIncrease => operationStart
  | .other => addMonths scopeDate 18

def zoneProposalOnTime (c : ZoneCase) (scopeDate operationStart sent : Date) : Bool :=
  decide (sent ≤ zoneProposalDeadline c scopeDate operationStart)

theorem zone_existing_deadlines :
    zoneProposalDeadline .existingUpper default default = ⟨2016, 8, 6⟩ ∧
    zoneProposalDeadline .existingLower default default = ⟨2017, 8, 6⟩ := by decide

/-! ## Art. 14 / 15 / 16 — notification and major-accident prevention policy -/

/-- Source: DL 150/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Notification on time: new → before construction (or inventory-changing alteration) starts; other → within 6 months of coming into scope. Existing ones are not covered by n.º 1. -/
def notificationOnTime (s : Status) (constructionOrAlterationStart scopeDate sent : Date) : Option Bool :=
  match s with
  | .new => some (decide (sent < constructionOrAlterationStart))
  | .other => some (decide (sent ≤ addMonths scopeDate 6))
  | .existing => none

/-- Source: DL 150/2015 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Update required (before the event) on: substantial change altering notified info; reclassification changing tier; change of annex II a)–c) info. -/
def notificationUpdateRequired (substantialChange infoChanges reclassification tierChanges annexIIabcChange : Bool) : Bool :=
  (substantialChange && infoChanges) || (reclassification && tierChanges) || annexIIabcChange

/-- Source: DL 150/2015 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Prior notice of closure goes to APA and IGAMAOT, and to ANPC for upper tier. -/
def closureRecipients (t : Tier) : List Authority :=
  [.APA, .IGAMAOT] ++ (if t = .upper then [.ANPC] else [])

/-- Source: DL 150/2015 [decreto] art. 15 n.º 1, n.º 2 (vigor 1900-01-01). APA verifies within 15 days, plus days suspended after its single request for elements. -/
def verificationDeadline15 (suspendedDays : Nat) : Nat := 15 + suspendedDays

/-- Source: DL 150/2015 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Only one request for additional elements. -/
def mayRequestElements15 (priorRequests : Nat) : Bool := priorRequests == 0

/-- Source: DL 150/2015 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The policy is due within the art. 14 notification period. -/
def policyOnTime (s : Status) (constructionOrAlterationStart scopeDate written : Date) : Option Bool :=
  notificationOnTime s constructionOrAlterationStart scopeDate written

/-- Source: DL 150/2015 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Review due five years after the last one, and at each substantial change. -/
def policyReviewDue (lastReview today : Date) (substantialChange : Bool) : Bool :=
  decide (addYears lastReview 5 ≤ today) || substantialChange

/-- Source: DL 150/2015 [decreto] art. 16 n.º 5, n.º 6 (vigor 1900-01-01). A full safety management system is required, except that lower tier may use other proportionate means. -/
def fullSMSRequired (t : Tier) : Bool := t == .upper

/-! ## Art. 18 / 19 — safety report -/

/-- Source: DL 150/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Safety report on time (upper tier only): new → before construction / upper-tier alteration; other → within 18 months of coming into scope. -/
def safetyReportOnTime (t : Tier) (s : Status) (constructionStart scopeDate sent : Date) : Option Bool :=
  if t ≠ .upper then none else
  match s with
  | .new => some (decide (sent < constructionStart))
  | .other => some (decide (sent ≤ addMonths scopeDate 18))
  | .existing => none

inductive ReviewTrigger | substantialChange | periodic | accident | newFacts
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 18 n.º 2 b) (vigor 1900-01-01). Periodic review due five years from submission of the last review. -/
def safetyReportPeriodicDue (lastReviewSubmitted : Date) : Date := addYears lastReviewSubmitted 5

/-- Source: DL 150/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Review triggered on: substantial change (beforehand), five years elapsed, accident, new facts / APA request. -/
def safetyReviewTriggered (lastReviewSubmitted today : Date) (substantialChange accident newFactsOrRequest : Bool) : Bool :=
  substantialChange || decide (safetyReportPeriodicDue lastReviewSubmitted ≤ today) || accident || newFactsOrRequest

/-- Source: DL 150/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). A review that finds no update needed must be justified. -/
def mustJustifyNoUpdate (reviewed updateNeeded : Bool) : Bool := reviewed && !updateNeeded

/-- The cases of art. 18 that send a report to APA. -/
inductive SRCase | n1a | n1b | n2a | n2b | n2c | n2d
  deriving DecidableEq, Repr


/-- Source: DL 150/2015 [decreto] art. 19 n.º 1, n.º 3 (vigor 1900-01-01). Approval period: 80 days, plus days suspended after the single request for elements. -/
def approvalDeadline19 (suspendedDays : Nat) : Nat := 80 + suspendedDays

/-- Source: DL 150/2015 [decreto] art. 19 n.º 3 (vigor 1900-01-01). APA may ask for additional elements once, within 30 days. -/
def mayRequestElements19 (priorRequests day : Nat) : Bool := priorRequests == 0 && decide (day ≤ 30)

/-- Source: DL 150/2015 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Tacit approval when no decision is issued within the n.º 1 period. -/
def tacitApproval19 (decisionDay : Option Nat) (today suspendedDays : Nat) : Bool :=
  decide (approvalDeadline19 suspendedDays < today) &&
  (match decisionDay with
   | none => true
   | some d => decide (approvalDeadline19 suspendedDays < d))

/-- Source: DL 150/2015 [decreto] art. 19 n.º 6 (vigor 1900-01-01). The operator may ask for mere conformity verification only for an update before a substantial change (art. 18 n.º 2 a)) expected to decrease hazards. -/
def conformityRequestAdmissible (c : SRCase) (hazardDecreaseExpected : Bool) : Bool :=
  c == .n2a && hazardDecreaseExpected

/-- Source: DL 150/2015 [decreto] art. 19 n.º 7, n.º 9 (vigor 1900-01-01). Conformity verification result communicated within 40 days. -/
def conformityOnTime (day : Nat) : Bool := decide (day ≤ 40)

/-- Source: DL 150/2015 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Refusal of a conformity request is communicated within the 30-day period of n.º 3. -/
def conformityRefusalOnTime (day : Nat) : Bool := decide (day ≤ 30)

/-- Source: DL 150/2015 [decreto] art. 19 n.º 10 (vigor 1900-01-01). For art. 18 n.º 1 a) and n.º 2 a), works may start only after approval, conformity decision or tacit approval (else licences are null). -/
def mayStartWorks19 (c : SRCase) (approved conformity tacit : Bool) : Bool :=
  match c with
  | .n1a | .n2a => approved || conformity || tacit
  | _ => true

/-- Source: DL 150/2015 [decreto] art. 19 n.º 11 (vigor 1900-01-01). For art. 18 n.º 1 b) and n.º 2 b)–d), an unfavourable decision allows IGAMAOT to prohibit operation. -/
def prohibitionAvailable19 (c : SRCase) (unfavourable : Bool) : Bool :=
  match c with
  | .n1b | .n2b | .n2c | .n2d => unfavourable
  | _ => false

/-- N.º 10 and n.º 11 split the cases of art. 18 exactly: each case is gated before works or exposed to prohibition, never both. -/
theorem art19_cases_partition (c : SRCase) :
    (mayStartWorks19 c false false false = false) ↔ ¬ (prohibitionAvailable19 c true = true) := by
  cases c <;> decide

/-! ## Art. 20 — annual audit -/

/-- Source: DL 150/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Audit report on year Y−1 due by 30 April of year Y. -/
def auditReportDeadline (reportYear : Nat) : Date := ⟨reportYear + 1, 4, 30⟩

/-- Source: DL 150/2015 [decreto] art. 20 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Audit required for reference year Y (upper tier): new → in operation by 1 July of Y; other → safety report submitted by 1 July of Y; existing → always. -/
def auditRequired (t : Tier) (s : Status) (refYear : Nat) (operationStart safetyReportSubmitted : Date) : Bool :=
  t == .upper &&
  match s with
  | .existing => true
  | .new => decide (operationStart ≤ ⟨refYear, 7, 1⟩)
  | .other => decide (safetyReportSubmitted ≤ ⟨refYear, 7, 1⟩)

/-- A new upper-tier site starting on 2 July has no audit for that year; its first report (on the next year) is due 30 April two years later. -/
theorem audit_july_cliff :
    auditRequired .upper .new 2024 ⟨2024, 7, 1⟩ default = true ∧
    auditRequired .upper .new 2024 ⟨2024, 7, 2⟩ default = false ∧
    auditRequired .upper .new 2025 ⟨2024, 7, 2⟩ default = true ∧
    auditReportDeadline 2025 = ⟨2026, 4, 30⟩ := by decide

/-! ## Art. 21–24 — emergency plans -/

inductive InternalPlan | full | simplified | noPlan
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 21 n.º 1 a), b) (vigor 1900-01-01). Internal plan by tier: upper → internal plan; lower → simplified internal plan. -/
def internalPlanOf : Tier → InternalPlan
  | .upper => .full
  | .lower => .simplified
  | .none => .noPlan

/-- Source: DL 150/2015 [decreto] art. 21 n.º 1 c) (vigor 1900-01-01); art. 24 n.º 1, n.º 9 (vigor 1900-01-01). External plan by the municipality for upper-tier sites unless ANPC dispenses it. -/
def externalPlanRequired (t : Tier) (anpcDispensed : Bool) : Bool := t == .upper && !anpcDispensed

/-- Source: DL 150/2015 [decreto] art. 21 n.º 4, n.º 5 (vigor 1900-01-01). Plans reviewed at least every three years, and before a substantial change enters into operation. -/
def planReviewDue (lastReview today : Date) (substantialChangePending : Bool) : Bool :=
  decide (addYears lastReview 3 ≤ today) || substantialChangePending

/-- Shared shape: new → before entry into operation; other → within 18 months of coming into scope. -/
def beforeOperationOr18Months (s : Status) (operationStart scopeDate done : Date) : Option Bool :=
  match s with
  | .new => some (decide (done < operationStart))
  | .other => some (decide (done ≤ addMonths scopeDate 18))
  | .existing => none

/-- Source: DL 150/2015 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Internal plan of an upper-tier site on time. -/
def internalPlanOnTime (t : Tier) (s : Status) (operationStart scopeDate done : Date) : Option Bool :=
  if t = .upper then beforeOperationOr18Months s operationStart scopeDate done else none

/-- Source: DL 150/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Simplified internal plan of a lower-tier site on time. -/
def simplifiedPlanOnTime (t : Tier) (s : Status) (operationStart scopeDate done : Date) : Option Bool :=
  if t = .lower then beforeOperationOr18Months s operationStart scopeDate done else none

/-- Source: DL 150/2015 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Information for the external plan sent to ANPC on time (upper tier). -/
def externalInfoOnTime (t : Tier) (s : Status) (operationStart scopeDate sent : Date) : Option Bool :=
  if t = .upper then beforeOperationOr18Months s operationStart scopeDate sent else none

/-- Source: DL 150/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Update of that information due before a substantial change enters into operation, or when the plan is updated under art. 21 n.º 4. -/
def externalInfoUpdateDue (substantialChangePending planBeingUpdated : Bool) : Bool :=
  substantialChangePending || planBeingUpdated

/-- Source: DL 150/2015 [decreto] art. 24 n.º 4 (vigor 1900-01-01). ANPC analyses within 80 days, plus days suspended after a single request. -/
def anpcAnalysisDeadline (suspendedDays : Nat) : Nat := 80 + suspendedDays

/-- Source: DL 150/2015 [decreto] art. 24 n.º 6 (vigor 1900-01-01). The municipality draws up / revises the external plan within 120 days from receiving the information. -/
def externalPlanOnTime (daysSinceReceipt : Nat) : Bool := decide (daysSinceReceipt ≤ 120)

/-- Source: DL 150/2015 [decreto] art. 24 n.º 5 (vigor 1900-01-01). After analysis ANPC forwards to the municipality if adequate and sufficient, else asks the operator to resubmit (informing APA). -/
def anpcOutcome (adequateAndSufficient : Bool) : List Authority :=
  if adequateAndSufficient then [.municipality] else [.APA]

/-! ## Art. 26 — domino effect -/

/-- Source: DL 150/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Within 30 days of APA's communication the operator sends its group the information; the map c) is mandatory only for upper tier. -/
def dominoInfoOk (t : Tier) (daysSinceAPACommunication : Nat) (activities inventory map : Bool) : Bool :=
  decide (daysSinceAPACommunication ≤ 30) && activities && inventory && (map || t != .upper)

/-! ## Art. 27 — exercises -/

inductive Exercise | internal | simplified | jointDomino | external
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 27 n.º 1, n.º 2 (vigor 1900-01-01). Maximum years between exercises: internal 1, simplified 2, joint domino 3, external (municipality) 3. -/
def exerciseInterval : Exercise → Nat
  | .internal => 1
  | .simplified => 2
  | .jointDomino => 3
  | .external => 3

def exerciseOnTime (e : Exercise) (last next : Date) : Bool := decide (next ≤ addYears last (exerciseInterval e))

/-- Source: DL 150/2015 [decreto] art. 27 n.º 2, n.º 3 (vigor 1900-01-01). Exercises notified at least 10 days in advance (to APA, ANPC, IGAMAOT, and the municipality for operators' exercises). -/
def exerciseNoticeOk (daysInAdvance : Nat) : Bool := decide (10 ≤ daysInAdvance)

def exerciseNoticeRecipients (e : Exercise) : List Authority :=
  [.APA, .ANPC, .IGAMAOT] ++ (if e = .external then [] else [.municipality])

/-! ## Art. 28 — accidents -/

inductive Event | majorAccident | uncontrolledIncident
  deriving DecidableEq, Repr

inductive Duty28 | activatePlans | alertEmergency | inform24h | report10d | updateReport
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 28 n.º 1, n.º 2 (vigor 2026-06-28). Duties: all of a)–e) for a major accident; only a) and d) for an uncontrolled incident reasonably expected to lead to one. -/
def duties28 : Event → List Duty28
  | .majorAccident => [.activatePlans, .alertEmergency, .inform24h, .report10d, .updateReport]
  | .uncontrolledIncident => [.activatePlans, .report10d]

/-- Source: DL 150/2015 [decreto] art. 28 n.º 1 c), d), n.º 3 (vigor 2026-06-28). Recipients of c)–e): APA, ANPC, IGAMAOT and the licensing entity, replaced by ENMC for Sistema Petrolífero Nacional operators. -/
def recipients28 (petroleumSystemOperator : Bool) : List Authority :=
  [.APA, .ANPC, .IGAMAOT, if petroleumSystemOperator then .ENMC else .licensing]

/-- Source: DL 150/2015 [decreto] art. 28 n.º 1 c), d) (vigor 2026-06-28). Information within 24 hours; accident report within 10 days of the occurrence. -/
def info24hOnTime (hoursAfter : Nat) : Bool := decide (hoursAfter ≤ 24)
def report10dOnTime (daysAfter : Nat) : Bool := decide (daysAfter ≤ 10)

theorem incident_duties_subset (d : Duty28) (h : d ∈ duties28 .uncontrolledIncident) :
    d ∈ duties28 .majorAccident := by
  simp [duties28] at *; rcases h with h | h <;> simp [h]

/-! ## Art. 30 — public information -/

/-- Source: DL 150/2015 [decreto] art. 30 n.º 4 c) (vigor 1900-01-01). For upper-tier sites the municipality disseminates self-protection information at least every five years, and on substantial changes. -/
def disseminationDue (lastDissemination today : Date) (substantialChange : Bool) : Bool :=
  decide (addYears lastDissemination 5 ≤ today) || substantialChange

/-- Source: DL 150/2015 [decreto] art. 30 n.º 4 d) (vigor 1900-01-01). k-th report to ANPC due 31 January 2019 + 4k years. -/
def anpcReportDue (k : Nat) : Date := ⟨2019 + 4 * k, 1, 31⟩

/-! ## Art. 33 — information to the European Commission -/

/-- Source: DL 150/2015 [decreto] art. 33 n.º 5 a) (vigor 1900-01-01). Notification of a qualifying major accident as soon as possible, at most one year after it. -/
def ecNotificationOnTime (accident sent : Date) : Bool := decide (sent ≤ addYears accident 1)

/-- Source: DL 150/2015 [decreto] art. 33 n.º 6 b) (vigor 1900-01-01). Communication may be suspended only to let judicial proceedings conclude when it could affect them. -/
def ecSuspensionAllowed (judicialProceedingsPending couldAffectThem : Bool) : Bool :=
  judicialProceedingsPending && couldAffectThem

/-- Source: DL 150/2015 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Implementation report to the Commission every four years. -/
def ecReportIntervalYears : Nat := 4

/-! ## Art. 37 / 38 — inspections -/

/-- Source: DL 150/2015 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Maximum years between site visits: 1 (upper), 3 (lower); none fixed when a systematic-appraisal programme exists. -/
def maxVisitInterval (t : Tier) (systematicProgramme : Bool) : Option Nat :=
  if systematicProgramme then none else
  match t with
  | .upper => some 1
  | .lower => some 3
  | .none => none

def visitOnTime (t : Tier) (systematicProgramme : Bool) (last next : Date) : Bool :=
  match maxVisitInterval t systematicProgramme with
  | some n => decide (next ≤ addYears last n)
  | none => true

/-- Source: DL 150/2015 [decreto] art. 37 n.º 7 (vigor 1900-01-01). Follow-up inspection within six months of detecting an important non-compliance. -/
def followUpOnTime (detected followUp : Date) : Bool := decide (followUp ≤ addMonths detected 6)

/-- Source: DL 150/2015 [decreto] art. 38 n.º 2, n.º 3 (vigor 1900-01-01). Report communicated within four months of the inspection; it sets a reasonable period (judgment input) for the measures. -/
def inspectionReportOnTime (inspection communicated : Date) : Bool :=
  decide (communicated ≤ addMonths inspection 4)

theorem upper_visits_tighter (p : Bool) (a b : Nat)
    (ha : maxVisitInterval .upper p = some a) (hb : maxVisitInterval .lower p = some b) : a < b := by
  cases p <;> simp [maxVisitInterval] at ha hb; omega

end Law.Acts.DL_150_2015.P013
