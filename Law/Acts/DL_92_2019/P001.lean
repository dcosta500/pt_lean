import Law.Common

/-!
# Decreto-Lei 92/2019 (exotic species regime), batch 001

## Articles formalized
* art. 7 (45-day deadline for the licence, tacit approval), art. 10 (three-year validity, renewal request 60 days
  before expiry, carve-out for non-permanent exhibitions), art. 12 (revocation: notice of at least five days,
  revocation grounds, three-year bar on new requests), art. 17 (content of the national list, review at most every
  six years), art. 18 n.º 2, 3, 4, 5 (procedure for inclusion in the list), art. 27 (three-month eradication deadline,
  immobilisation of goods), art. 28 n.º 2, 3, 4, 8, 9 (action plans: six-month identification, approving body,
  destination of specimens), art. 30 (border procedures, 48 hours, who bears the costs), art. 33 (classification of
  the 19 contraordenações and the publicity rule), art. 38 n.º 1, 3 (transitional licences), art. 39 (ornamental plants).

## Modelling choices and readings
* Time spans in days (art. 7, 10 n.º 2, 18 n.º 2, 38 n.º 1) are counted with `Law.Date.toDays`; spans in months or years
  (art. 10 n.º 1, 12 n.º 5, 17 n.º 3, 27 n.º 1, 28 n.º 2, 39 n.º 1) use `addMonths`, which keeps the day of the month and
  clamps to the last day of a shorter month. The statute gives no rule for this clamping.
* Art. 7: "no prazo de 45 dias após a receção" is read as: a notification made up to day 45 (inclusive) after receipt is
  in time. A decision notified later does not undo the tacit approval (n.º 2 speaks of absence of notification in the
  period).
* Art. 10 n.º 2: "até 60 dias antes do termo" is read as: request day + 60 <= expiry day. The expiry day is
  the issue date plus three years (`addMonths 36`).
* Art. 12 n.º 5: "nos três anos seguintes" is read as: a request is barred while it is strictly before the date
  revocation + 3 calendar years; the anniversary itself is allowed.
* Art. 33 n.º 4: the fine is `Cents`; the "montante máximo da coima abstrata" is an input (it comes from Lei 50/2006
  and depends on the size of the company and on the gravity), not read from this act. "ultrapassa metade" is read as strictly more
  than half.
* Art. 30: "48 horas" is counted in whole hours from the notification; a decision exactly at 48 hours is in time.
* Art. 38 n.º 1 and 39 n.º 1: the "data de entrada em vigor do presente decreto-lei" is a parameter (`entryIntoForce`).
* Facts left to judgment ("medidas eficazes", "medidas adequadas", "falsas declarações") are `Bool` inputs.

## Findings
None.

## Left out
Art. 7 and 10 do not say whether the 45 days of art. 7 apply to renewals; art. 17 n.º 2 (publication on the ICNF site),
art. 18 n.º 1 (who may start the procedure, model form), art. 27 n.º 2, 3 (adequacy of the measures), art. 28 n.º 1, 5,
6, 7, 10 (open-textured or informational content), art. 30 n.º 5, 7, art. 38 n.º 2 (fee exemption is recorded only
as a predicate), and art. 36 (organisational, triaged).
-/

namespace Law.Acts.DL_92_2019.P001

open Law

/-- Add `k` calendar months, keeping the day of the month and clamping it to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 7: licence deadline and tacit approval -/

/-- The decision on the request. -/
inductive Decision | approve | refuse
  deriving DecidableEq, Repr

/-- Result of the licensing procedure. -/
inductive Outcome | licenceIssued | refused
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The licence is to be issued within 45 days of receipt of the request: a notification at day `n` after receipt is in time iff `n ≤ 45`. -/
def notifiedInTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 45

/-- Source: DL 92/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Outcome of the request: the decision notified in time prevails; if no decision was notified within the 45 days, there is tacit approval and the licence is issued. `notified` is the day of notification and the decision, if any. -/
def licensingOutcome (notified : Option (Nat × Decision)) : Outcome :=
  match notified with
  | some (n, d) => if notifiedInTime n then (match d with | .approve => .licenceIssued | .refuse => .refused)
                   else .licenceIssued
  | none => .licenceIssued

/-- A refusal notified after the 45 days does not prevent the tacit approval (reading of n.º 2). -/
theorem late_refusal_still_licensed (n : Nat) (h : 45 < n) :
    licensingOutcome (some (n, .refuse)) = .licenceIssued := by
  have : notifiedInTime n = false := by simp [notifiedInTime]; omega
  simp [licensingOutcome, this]

/-- Silence is the only way to a refusal: the licence is refused only by a refusal notified within the 45 days. -/
theorem refused_iff (x : Option (Nat × Decision)) :
    licensingOutcome x = .refused ↔ ∃ n, x = some (n, .refuse) ∧ n ≤ 45 := by
  cases x with
  | none => simp [licensingOutcome]
  | some p =>
    obtain ⟨n, d⟩ := p
    cases d <;> by_cases h : n ≤ 45 <;> simp [licensingOutcome, notifiedInTime, h]

/-! ## Art. 10: duration and renewal -/

/-- Source: DL 92/2019 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The licence is valid for three years from the issue date; this is the expiry date (three calendar years later). -/
def licenceExpiry (issue : Date) : Date := addMonths issue 36

/-- Source: DL 92/2019 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The three-year term and the renewal deadline do not apply to non-permanent exhibitions of wild animals (specific licence per event). -/
def termRulesApply (nonPermanentExhibition : Bool) : Bool := !nonPermanentExhibition

/-- Source: DL 92/2019 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The request is in time when made at least 60 days before expiry. -/
def renewalRequestInTime (request expiry : Date) : Bool := request.toDays + 60 ≤ expiry.toDays

/-- Source: DL 92/2019 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Renewal takes place when the request is in time and the maintenance of the requirements for issue is confirmed (`requirementsConfirmed`, a judgment of the authority). -/
def renewalGranted (request expiry : Date) (requirementsConfirmed : Bool) : Bool :=
  renewalRequestInTime request expiry && requirementsConfirmed

/-- A request in time is made strictly before the expiry, with at least 60 days left. -/
theorem renewal_in_time_leaves_60_days (r e : Date) (h : renewalRequestInTime r e = true) :
    r.toDays + 60 ≤ e.toDays := by
  simpa [renewalRequestInTime] using h

/-- Without confirmation of the requirements, a timely request is not enough. -/
theorem timely_request_not_enough (r e : Date) :
    renewalGranted r e false = false := by
  simp [renewalGranted]

/-- A licence issued on a leap day expires on 28 February three years later (clamping reading). -/
example : licenceExpiry ⟨2020, 2, 29⟩ = ⟨2023, 2, 28⟩ := by decide

/-! ## Art. 12: revocation -/

/-- Facts of the case for art. 12 n.º 1 and 2. -/
structure RevocationFacts where
  /-- an obligation of art. 11 n.º 2 was breached -/
  breachedObligation : Bool
  /-- the authority notified the offender to take the necessary actions -/
  notified : Bool
  /-- days given to act in the notification -/
  noticeDays : Nat
  /-- the offender took the actions in the period and communicated and evidenced them -/
  actedAndCommunicated : Bool
  /-- breach of the duty to report (art. 11 n.º 3) -/
  breachedReportingDuty : Bool
  /-- false declarations by the holder -/
  falseDeclarations : Bool

/-- Source: DL 92/2019 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The notification to avoid revocation must give a period of not less than five days. -/
def noticeValid (days : Nat) : Bool := 5 ≤ days

/-- Source: DL 92/2019 [decreto] art. 12 n.º 2, 3 (vigor 1900-01-01). Revocation is determined by: failure to comply with a valid notification after a breach (n.º 1 and 2) together with the reporting duty of art. 11 n.º 3 (read as an alternative, since "e" joins two failures that are each a ground), or false declarations (n.º 3). -/
def mustRevoke (f : RevocationFacts) : Bool :=
  f.falseDeclarations ||
  (f.breachedObligation && f.notified && noticeValid f.noticeDays && !f.actedAndCommunicated) ||
  f.breachedReportingDuty

/-- Source: DL 92/2019 [decreto] art. 12 n.º 5 (vigor 1900-01-01). After revocation the offender cannot apply for a new licence during the three following years: barred while the request is before the date revocation + 3 calendar years. -/
def newRequestBarred (revocation request : Date) : Bool :=
  request.toDays < (addMonths revocation 36).toDays

/-- Source: DL 92/2019 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Revocation obliges the holder to comply with art. 6 n.º 1 b) (destination of the specimens): the obligation exists iff the licence is revoked. -/
def mustComplyArt6Obligation (revoked : Bool) : Bool := revoked

/-- False declarations are always a ground, whatever else happened (n.º 3). -/
theorem false_declarations_revoke (f : RevocationFacts) (h : f.falseDeclarations = true) :
    mustRevoke f = true := by
  simp [mustRevoke, h]

/-- A notice of less than five days is never a basis for the revocation of n.º 2 (unless another ground exists). -/
theorem short_notice_no_revocation (f : RevocationFacts) (h : f.noticeDays < 5)
    (h1 : f.falseDeclarations = false) (h2 : f.breachedReportingDuty = false) :
    mustRevoke f = false := by
  have : noticeValid f.noticeDays = false := by simp [noticeValid]; omega
  simp [mustRevoke, h1, h2, this]

/-- The bar is monotone: a later request that is barred implies every earlier request is barred. -/
theorem barred_antitone (rev a b : Date) (hab : a.toDays ≤ b.toDays) (h : newRequestBarred rev b = true) :
    newRequestBarred rev a = true := by
  simp [newRequestBarred] at *; omega

/-- Two readings of "três anos": calendar years against 3 x 365 days differ when a 29 February falls in between.
    A revocation on 2023-03-01 bars a request on 2026-02-28 under the 1095-day reading but not the calendar reading. -/
theorem three_years_reading_differs :
    newRequestBarred ⟨2023, 3, 1⟩ ⟨2026, 2, 28⟩ = true ∧
    (⟨2023, 3, 1⟩ : Date).toDays + 3 * 365 ≤ (⟨2026, 2, 28⟩ : Date).toDays := by
  decide

/-! ## Art. 17: national list of invasive species -/

/-- The four categories of species that art. 17 n.º 1 includes in the national list. -/
structure ListCriteria where
  /-- a) invasive in continental Portugal (scientific information) -/
  invasiveContinental : Bool
  /-- b) invasive in the Azores or Madeira (cf. art. 43 n.º 3) -/
  invasiveAutonomousRegion : Bool
  /-- c) ecological risk or invasive in a national norm or ratified international instrument -/
  riskOrInternational : Bool
  /-- d) of Union concern under Reg. (UE) 1143/2014 -/
  unionConcern : Bool

/-- Source: DL 92/2019 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The list (annex II) includes the exotic species in any of the four categories a) to d); a species meeting any of them belongs to the list. -/
def belongsToList (c : ListCriteria) : Bool :=
  c.invasiveContinental || c.invasiveAutonomousRegion || c.riskOrInternational || c.unionConcern

/-- Source: DL 92/2019 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The list is reviewed at intervals of at most six years (72 months); a review may occur at any time. `nextReview` is the date of the next review. -/
def reviewTimely (lastReview nextReview : Date) : Bool :=
  nextReview.toDays ≤ (addMonths lastReview 72).toDays

/-- An earlier review is always timely (the six years is only an upper bound). -/
theorem earlier_review_timely (last next : Date) (h : next.toDays ≤ (addMonths last 72).toDays) :
    reviewTimely last next = true := by
  simpa [reviewTimely] using h

/-! ## Art. 18: procedure for inclusion in the list -/

/-- Source: DL 92/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). For marine or transitional-water species the ICNF must hear the IPMA before notifying the draft decision. -/
def ipmaHearingRequired (marineOrTransitional : Bool) : Bool := marineOrTransitional

/-- Source: DL 92/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The IPMA may pronounce itself, if it wishes, in at most ten days. -/
def ipmaResponseInTime (days : Nat) : Bool := days ≤ 10

/-- The recipients of the decision to open or close the procedure and of its publicity. -/
inductive Recipient | interested | registeredHolder | icnfWebsite
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The (reasoned) decision to open or archive is notified to the interested party and to the registered holders (art. 6 c)) and published on the ICNF site, indicating the effects of the next article. -/
def decisionRecipients : List Recipient := [.interested, .registeredHolder, .icnfWebsite]

/-- How the draft decision is submitted to those concerned. -/
inductive DraftConsultation | priorHearing | publicConsultation
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The draft decision is subject to prior hearing of the interested parties or, when applicable (`consultationApplicable`), public consultation. -/
def draftConsultation (consultationApplicable : Bool) : DraftConsultation :=
  if consultationApplicable then .publicConsultation else .priorHearing

/-- Form of the final decision. -/
inductive FinalDecisionForm | decretoLei
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 18 n.º 5 (vigor 1900-01-01). The final decision on inclusion belongs to the Government, as a decree-law, on the proposal of the member of Government for nature conservation. -/
def finalDecisionForm : FinalDecisionForm := .decretoLei

/-- Source: DL 92/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The procedure for a marine species is regular only if the IPMA was heard (before the draft) in time or did not answer within ten days (it pronounces "querendo"); `ipmaHeard` is whether the IPMA was asked, `ipmaDays` the days it took, if it answered. -/
def marineStepRegular (marineOrTransitional ipmaHeard : Bool) (ipmaDays : Option Nat) : Bool :=
  !marineOrTransitional || (ipmaHeard && (match ipmaDays with | none => true | some d => ipmaResponseInTime d))

/-- Not asking the IPMA makes a marine procedure irregular. -/
theorem marine_without_ipma_irregular (d : Option Nat) : marineStepRegular true false d = false := by
  simp [marineStepRegular]

/-! ## Art. 27: preventive measures -/

/-- Source: DL 92/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Eradication measures must be applied within three months of the early detection of a new invasive species: the last day. -/
def eradicationDeadline (detection : Date) : Date := addMonths detection 3

/-- Source: DL 92/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Compliance: effective measures (`effective`, judgment) applied on or before the deadline. -/
def eradicationCompliant (detection applied : Date) (effective : Bool) : Bool :=
  effective && applied.toDays ≤ (eradicationDeadline detection).toDays

/-- What the authorities do with goods in which listed species are found. -/
inductive GoodsAction | immobilise | releaseAfterVerification | cleanDisinfectOrDestroy
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Goods on the market or in circulation in which specimens of listed species are detected are immobilised and isolated until it is verified and guaranteed that they contain no propagule able to survive or reproduce; when this guarantee is impossible, they are cleaned, disinfected or destroyed. -/
def goodsAction (listedSpeciesFound guaranteeObtained guaranteeImpossible : Bool) : Option GoodsAction :=
  if !listedSpeciesFound then none
  else if guaranteeObtained then some .releaseAfterVerification
  else if guaranteeImpossible then some .cleanDisinfectOrDestroy
  else some .immobilise

/-- Source: DL 92/2019 [decreto] art. 27 n.º 3 (vigor 1900-01-01). In recreational and sporting activities in inland waters, the authorities must subject boats and other materials to prevention and control measures (against listed species): the duty exists iff the activity is in inland waters. -/
def mustControlBoats (inlandWaters : Bool) : Bool := inlandWaters

/-! ## Art. 28: action plans -/

/-- Source: DL 92/2019 [decreto] art. 28 n.º 2 (vigor 1900-01-01). The ICNF must identify on its site, up to six months after the first occurrence in national territory, the annex II species subject to control, containment or eradication plans, the competent entities and the deadline for the plan: the last day. -/
def identificationDeadline (firstOccurrence : Date) : Date := addMonths firstOccurrence 6

/-- Source: DL 92/2019 [decreto] art. 28 n.º 2 (vigor 1900-01-01). The identification is in time if made on or before the deadline. -/
def identificationInTime (firstOccurrence identified : Date) : Bool :=
  identified.toDays ≤ (identificationDeadline firstOccurrence).toDays

/-- Scope of an action plan. -/
inductive PlanScope | national | local
  deriving DecidableEq, Repr

/-- Who approves a plan. -/
inductive Approver | conselhoDeMinistros | icnf
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 28 n.º 3, 4 (vigor 1900-01-01). National plans are approved by Resolução do Conselho de Ministros; local plans by the ICNF. -/
def planApprover : PlanScope → Approver
  | .national => .conselhoDeMinistros
  | .local => .icnf

/-- Possible destinations of a specimen apprehended or captured. -/
inductive Destination | eliminate | other
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 28 n.º 8 (vigor 1900-01-01). Specimens of listed species apprehended in an inspection or collected or captured in a control, containment or eradication plan are eliminated, unless a control plan provides another destination that does not allow their spread, or they are needed for scientific purposes under this decree-law. -/
def specimenDestination (planOtherDestinationNoSpread scientificNeed : Bool) : Destination :=
  if planOtherDestinationNoSpread || scientificNeed then .other else .eliminate

/-- Source: DL 92/2019 [decreto] art. 28 n.º 9 (vigor 1900-01-01). Collection or capture of marine or transitional-water listed species must be framed in control or containment plans, which may provide a destination other than elimination once the risk of dispersal is safeguarded. -/
def marineCollectionLawful (inControlOrContainmentPlan : Bool) : Bool := inControlOrContainmentPlan

/-- Source: DL 92/2019 [decreto] art. 28 n.º 9 (vigor 1900-01-01). For marine species the other destination requires that the risk of dispersal is safeguarded (`dispersalSafeguarded`) and that the plan so provides. -/
def marineSpecimenDestination (planProvidesOther dispersalSafeguarded : Bool) : Destination :=
  if planProvidesOther && dispersalSafeguarded then .other else .eliminate

/-- Without a plan provision or scientific need, elimination is the rule. -/
theorem eliminate_by_default : specimenDestination false false = .eliminate := rfl

/-- Elimination is the destination exactly when neither exception holds. -/
theorem eliminate_iff (a b : Bool) :
    specimenDestination a b = .eliminate ↔ (a = false ∧ b = false) := by
  cases a <;> cases b <;> simp [specimenDestination]

/-- Dispersal risk not safeguarded: elimination, whatever the plan provides (marine case). -/
theorem marine_no_safeguard (p : Bool) : marineSpecimenDestination p false = .eliminate := by
  simp [marineSpecimenDestination]

/-! ## Art. 30: border procedures -/

/-- Situations of art. 30. -/
inductive BorderCase
  | pifListedSpecimens        -- n.º 1: live specimens or viable propagules of listed species in goods presented at a PIF
  | customsPassengerTerminal  -- n.º 2: customs controls at passenger terminals, ports and airports
  | pifAccidental             -- n.º 3: accidental presence (stowaways, contaminants) in goods at a PIF
  | customsNotPresentedAtPif  -- n.º 4: customs clearance, goods not presented at a PIF
  deriving DecidableEq, Repr

/-- The options the importer, representative or holder has to choose from. -/
inductive Option48h | destroy | returnToOrigin | cleanAndDisinfect
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 30 n.º 1 a 4 (vigor 1900-01-01). Rejection by the competent authority when the species found is on the national list. -/
def rejected (_ : BorderCase) (listed : Bool) : Bool := listed

/-- Source: DL 92/2019 [decreto] art. 30 n.º 1 a 4 (vigor 1900-01-01). Options offered for the decision: destroy or return to the country of origin (n.º 1, 2, 3, 4); in the accidental case of n.º 3 the goods may also be cleaned and disinfected if there is a guarantee that they remain free of the stowaway or contaminating specimens and viable propagules. -/
def options (c : BorderCase) (guaranteeFree : Bool) : List Option48h :=
  match c with
  | .pifAccidental => if guaranteeFree then [.destroy, .returnToOrigin, .cleanAndDisinfect] else [.destroy, .returnToOrigin]
  | _ => [.destroy, .returnToOrigin]

/-- Source: DL 92/2019 [decreto] art. 30 n.º 1 a 4 (vigor 1900-01-01). The decision is in time when taken not later than 48 hours after the notification. -/
def decisionInTime (hoursAfterNotification : Nat) : Bool := hoursAfterNotification ≤ 48

/-- Source: DL 92/2019 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Customs suspend the release of goods in which suspected live exotic specimens or viable propagules are found and that were not presented at a PIF; the suspension applies as soon as the suspicion exists, before identification. -/
def customsSuspendsRelease (c : BorderCase) (suspectedExotic : Bool) : Bool :=
  match c with
  | .customsNotPresentedAtPif => suspectedExotic
  | _ => false

/-- Who bears the costs. -/
inductive CostBearer | importerOrRepresentative | holder
  deriving DecidableEq, Repr

/-- Source: DL 92/2019 [decreto] art. 30 n.º 6 (vigor 1900-01-01). The costs of stay, euthanasia, destruction, re-dispatch, cleaning, disinfection or other measures fall on the importer or representative of the goods or on the holder of the specimens: the holder in the passenger-terminal case (n.º 2), the importer or representative otherwise. -/
def costBearer : BorderCase → CostBearer
  | .customsPassengerTerminal => .holder
  | _ => .importerOrRepresentative

/-- Cleaning and disinfection is offered only in the accidental-presence case with a guarantee. -/
theorem clean_only_accidental (c : BorderCase) (g : Bool) (h : Option48h.cleanAndDisinfect ∈ options c g) :
    c = .pifAccidental ∧ g = true := by
  cases c <;> cases g <;> simp [options] at h ⊢

/-- A non-listed species is never rejected under art. 30, at any border case. -/
theorem unlisted_not_rejected (c : BorderCase) : rejected c false = false := rfl

/-! ## Art. 33: contraordenações -/

/-- Gravity classes of the contraordenações ambientais (Lei 50/2006). -/
inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The 19 offences listed in art. 33; the names carry the alínea. -/
inductive Infraction
  -- n.º 1 (muito grave)
  | n1a_introduceListedSpecies
  | n1b_repopulateListedSpecies
  | n1c_tradeListedSpeciesAsOrnamentalOrPet
  | n1d_breedersAndNurseriesObligations
  | n1e_securityConditionsOfListedSpecies
  | n1f_renaturalisationOrEliminationAtEnd
  -- n.º 2 (grave)
  | n2a_sanitaryWelfareSecurityConditions
  | n2b_noMarkingOfExoticFauna
  | n2c_destinationAfterCessationOrRevocation
  | n2d_unauthorisedIntroductionOfUnlistedSpecies
  | n2e_quarantineMeasures
  | n2f_holdTransportListedAsOrnamentalOrPet
  | n2g_noRetentionAndReturnOfCaptured
  | n2h_confinedAquacultureConditions
  -- n.º 3 (leve)
  | n3a_noLicence
  | n3b_obstructInspection
  | n3c_noRegisterOrNotUpdated
  | n3d_noWarningNoticeInShops
  | n3e_noReportingOfEscape
  deriving DecidableEq, Repr

/-- All 19 infractions. -/
def Infraction.all : List Infraction :=
  [.n1a_introduceListedSpecies, .n1b_repopulateListedSpecies, .n1c_tradeListedSpeciesAsOrnamentalOrPet,
   .n1d_breedersAndNurseriesObligations, .n1e_securityConditionsOfListedSpecies, .n1f_renaturalisationOrEliminationAtEnd,
   .n2a_sanitaryWelfareSecurityConditions, .n2b_noMarkingOfExoticFauna, .n2c_destinationAfterCessationOrRevocation,
   .n2d_unauthorisedIntroductionOfUnlistedSpecies, .n2e_quarantineMeasures, .n2f_holdTransportListedAsOrnamentalOrPet,
   .n2g_noRetentionAndReturnOfCaptured, .n2h_confinedAquacultureConditions,
   .n3a_noLicence, .n3b_obstructInspection, .n3c_noRegisterOrNotUpdated, .n3d_noWarningNoticeInShops,
   .n3e_noReportingOfEscape]

/-- Source: DL 92/2019 [decreto] art. 33 n.º 1, 2, 3 (vigor 2019-07-11). Classification of each offence: n.º 1 a) to f) muito grave; n.º 2 a) to h) grave; n.º 3 a) to e) leve, punishable under Lei 50/2006. -/
def Infraction.gravity : Infraction → Gravity
  | .n1a_introduceListedSpecies | .n1b_repopulateListedSpecies | .n1c_tradeListedSpeciesAsOrnamentalOrPet
  | .n1d_breedersAndNurseriesObligations | .n1e_securityConditionsOfListedSpecies
  | .n1f_renaturalisationOrEliminationAtEnd => .muitoGrave
  | .n2a_sanitaryWelfareSecurityConditions | .n2b_noMarkingOfExoticFauna | .n2c_destinationAfterCessationOrRevocation
  | .n2d_unauthorisedIntroductionOfUnlistedSpecies | .n2e_quarantineMeasures | .n2f_holdTransportListedAsOrnamentalOrPet
  | .n2g_noRetentionAndReturnOfCaptured | .n2h_confinedAquacultureConditions => .grave
  | .n3a_noLicence | .n3b_obstructInspection | .n3c_noRegisterOrNotUpdated | .n3d_noWarningNoticeInShops
  | .n3e_noReportingOfEscape => .leve

/-- Source: DL 92/2019 [decreto] art. 33 n.º 4 (vigor 2019-07-11). A conviction is published (art. 38 of Lei 50/2006) when the offence is muito grave, or grave and the concrete fine exceeds half of the abstract maximum applicable (`maxFine`); never for leve offences. -/
def published (g : Gravity) (fine maxFine : Cents) : Bool :=
  match g with
  | .muitoGrave => true
  | .grave => decide (maxFine < 2 * fine)
  | .leve => false

/-- There are exactly 19 offences, 6 muito graves, 8 graves and 5 leves, and `all` lists each once. -/
theorem counts :
    Infraction.all.length = 19 ∧
    (Infraction.all.filter (·.gravity == .muitoGrave)).length = 6 ∧
    (Infraction.all.filter (·.gravity == .grave)).length = 8 ∧
    (Infraction.all.filter (·.gravity == .leve)).length = 5 := by
  decide

/-- Muito grave offences are published whatever the fine, leves never. -/
theorem publication_by_gravity (fine m : Cents) :
    published .muitoGrave fine m = true ∧ published .leve fine m = false := by
  simp [published]

/-- Cliff for grave offences: a fine of exactly half the maximum is not published, one cent more is. -/
theorem grave_publication_cliff (m : Int) (h : m % 2 = 0) :
    published .grave (m / 2) m = false ∧ published .grave (m / 2 + 1) m = true := by
  constructor
  · show decide (m < 2 * (m / 2)) = false
    rw [decide_eq_false_iff_not]; omega
  · show decide (m < 2 * (m / 2 + 1)) = true
    rw [decide_eq_true_eq]; omega

/-- Unlicensed commercial, scientific or pedagogical holding is only leve (art. 33 n.º 3 a)), so its conviction is never published, whatever the fine. -/
theorem no_licence_never_published (fine m : Cents) :
    published Infraction.n3a_noLicence.gravity fine m = false := rfl

/-! ## Art. 38: transitional licences (DL 565/99) -/

/-- Source: DL 92/2019 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Holders of valid licences under art. 8 n.º 4 and art. 9 of DL 565/99 must ask for the new licences (arts. 5 and 21) within 90 days after entry into force: the last day. -/
def transitionalRequestDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DL 92/2019 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The request is in time if made after entry into force and no later than the 90th day. -/
def transitionalRequestInTime (entryIntoForce request : Date) : Bool :=
  entryIntoForce.toDays ≤ request.toDays && request.toDays ≤ (transitionalRequestDeadline entryIntoForce).toDays

/-- Source: DL 92/2019 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Until ICNF issues the new licence, the old licence granted under DL 565/99 remains valid, without prejudice to the regime for invasive species of Union concern (`unionConcernRegimeDisplaces`: that regime overrides). -/
def oldLicenceStillValid (oldValid newIssued unionConcernRegimeDisplaces : Bool) : Bool :=
  oldValid && !newIssued && !unionConcernRegimeDisplaces

/-- Source: DL 92/2019 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The issue of the transitional licences follows section I of chapter II and arts. 21 and 22 and is exempt from the fees of art. 42. -/
def transitionalFeeExempt (isTransitionalLicence : Bool) : Bool := isTransitionalLicence

/-- Once the new licence is issued, the old one no longer holds by this rule. -/
theorem old_licence_ends_with_new (v u : Bool) : oldLicenceStillValid v true u = false := by
  simp [oldLicenceStillValid]

/-! ## Art. 39: ornamental plants held without commercial purposes -/

/-- Facts about a plant specimen for art. 39. -/
structure OrnamentalPlant where
  /-- ornamental plant of an exotic species on the national list -/
  listedExotic : Bool
  /-- introduced in nature and kept without commercial purposes under DL 565/99 -/
  keptNonCommerciallyUnderOldRegime : Bool
  /-- identified there as invasive or of ecological risk -/
  identifiedAsInvasiveInOldRegime : Bool
  /-- held in a botanical garden -/
  inBotanicalGarden : Bool
  /-- botanical garden keeps it confined or with adequate measures against spread (n.º 2) -/
  confinedOrAdequateMeasures : Bool

/-- Source: DL 92/2019 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The inform-and-eradicate duty applies to owners and holders of listed ornamental plants introduced in nature and kept without commercial purposes under DL 565/99, not identified there as invasive or of ecological risk. -/
def informAndEradicateDuty (p : OrnamentalPlant) : Bool :=
  p.listedExotic && p.keptNonCommerciallyUnderOldRegime && !p.identifiedAsInvasiveInOldRegime

/-- Source: DL 92/2019 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Specimens held in botanical gardens are excepted from the duty of n.º 1, if kept in a confined space or with measures to prevent spread (art. 21 n.º 1 a)); their commercialisation or transfer is forbidden. -/
def exceptedFromDuty (p : OrnamentalPlant) : Bool := p.inBotanicalGarden && p.confinedOrAdequateMeasures

/-- Source: DL 92/2019 [decreto] art. 39 n.º 1, 2 (vigor 1900-01-01). The duty to inform ICNF and eradicate applies to the plant when n.º 1 covers it and no n.º 2 exception applies. -/
def mustInformAndEradicate (p : OrnamentalPlant) : Bool := informAndEradicateDuty p && !exceptedFromDuty p

/-- Source: DL 92/2019 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Commercialisation or transfer of a plant kept in a botanical garden under the exception is forbidden. -/
def commerceOrTransferAllowed (p : OrnamentalPlant) : Bool := !exceptedFromDuty p

/-- Source: DL 92/2019 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Deadline to inform and eradicate: six months from entry into force. -/
def eradicationDutyDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 6

/-- Source: DL 92/2019 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Until the end of the eradication period, owners and holders must adopt adequate preventive measures against repopulation and new introductions: the duty runs while the date is not after the deadline. -/
def preventiveMeasuresDuty (entryIntoForce today : Date) : Bool :=
  today.toDays ≤ (eradicationDutyDeadline entryIntoForce).toDays

/-- A botanical garden that does not confine or adopt measures gets no exception. -/
theorem garden_without_measures_no_exception (p : OrnamentalPlant) (h : p.confinedOrAdequateMeasures = false) :
    exceptedFromDuty p = false := by
  simp [exceptedFromDuty, h]

end Law.Acts.DL_92_2019.P001
