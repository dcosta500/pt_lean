import Law.Common
import Law.Prazos.Counting

/-!
# DL 91/2020 (interoperability of the rail system): articles 8 to 55 (batch 007)

## Articles formalized
* 8: grounds for non-application of TSIs (ETI), which grounds need a communication and which a request to the
  Commission, the 1-year list (n.º 2), the time limit of ground b), provisional alternatives and the 4-month tacit
  approval (n.os 7, 8).
* 12: measures against non-compliant interoperability constituents, causes of non-conformity, 20-day term (n.º 3),
  restriction of harmonised standards (n.º 4), measures against the issuer of the declaration (n.º 5).
* 19: entry into service of fixed installations: conditions, dossier, 1-month completeness reply, 4-month decision,
  criteria for a new authorisation on renewal (n.º 10), review (1 month / 2 months).
* 19-A: temporary dispensation from authorisation (vigor 2026-11-12): conditions, 18-month cap, overrun.
* 22: vehicle placing on the market: authorisation precondition, where to file, dossier, tests (3 months),
  decision (4 months), disagreement periods (1 month), area after negative assessment, re-authorisation triggers.
* 23: IMT authorisation limited to the national network, 1-month completeness reply, transit to Spanish stations,
  link with art. 8, contents of the authorisation.
* 24: review (1 month / 2 months) and appeal routes.  25: tests (same rule as 22 n.os 7–8).
* 27: checks by the railway undertaking before use.  30: corrective measures, temporary measures, revocation,
  review with suspensive effect, consequences of revocation, partial exclusion.  31: arbitration outcome, 2-month
  appeal to the AMT.
* 32, 41: notifying authority, only accredited / compliant bodies, two-week objection window, restriction of
  notifications.  40: 5-day request to IPAC.
* 51, 52, 53: coima frames, negligence via RGCO (52 n.º 3 + DL 433/1982 art. 17 n.º 4), distribution of proceeds.
* 55: transitional validity of earlier authorisations and need for a new one on other networks.

## Modelling choices and readings
* Month periods end on the corresponding day (`Law.Prazos.addMonths`, CC art. 279 c)); the act says nothing about
  the calendar. Day periods (12 n.º 3, 32 n.º 7, 40 n.º 2, 41 n.º 4) are elapsed calendar days given by the caller;
  "duas semanas" = 14 days.
* Judgment facts ("pode ser afetado negativamente", "compromete a viabilidade", "risco grave", "se adequado") are
  `Bool` inputs. Duties of best effort ("fazer tudo o que estiver ao seu alcance") are encoded as the target date
  only; missing it is not a breach by itself.
* 8 n.º 8: the tacit approval needs a complete dossier and no explicit decision inside the 4 months.
* 32 n.º 7 / 41 n.º 4: a body may act as a notified body only once the two weeks have elapsed with no objection.
* 51: the act does not distinguish dolo from negligence, so (52 n.º 3) RGCO art. 17 n.º 4 halves the maximum for
  negligence. The minimum is not touched by n.º 4.

## Notes (not findings)
* 8 n.os 3 and 4 both apply to ground a): IMT communicates its decision and also submits a request for decision to
  the Commission (`art8_ground_a_both_channels`); ground b) is the only one decided without a Commission request, so
  the tacit approval of n.º 8 never concerns it (`art8_b_no_commission_request`).
* 12 n.º 4 speaks of "a decisão referida no n.º 1"; n.º 1 imposes measures, not a decision. Harmless.
* 19 n.º 1 requires authorisation "nos termos dos n.os 3 e 4"; n.º 3 is about guidance documents. Harmless.
* 22 n.º 5 d) refers to the area of use "referida no número anterior" (it is defined in n.º 2); 22 n.º 14 refers to
  "avaliações nos termos das alíneas a) e b) do n.º 5" (the assessments are in n.º 13 a) and b)); 22 n.º 19 speaks of
  "projeto de decisão da Agência" in an IMT procedure. Read in the obvious sense.
* 25 repeats 22 n.os 7–9 (`art25_same_as_art22`); 41 n.os 1–4 repeat 32 n.os 5–7 (`art41_same_window_as_art32`),
  41 n.º 3 omitting the "anexo técnico".
* 27 n.º 1 a) says "autorizado ... nos termos do disposto no artigo anterior": art. 26 (read from the DB) is the
  registration article; authorisation is in arts. 22–23. 30 n.º 18 sends new type authorisations to "artigo 27.º";
  type authorisation is art. 28 (read from the DB). Both are permissive or redundant, so notes.
* Review periods: IMT has 2 months in 19 n.º 14 and 24 n.º 3, but 1 month in 30 n.º 11 (`review_periods_differ`).
* 55 n.º 1 "incluindo as autorizações emitidas até 16 de junho de 2019": validity under DL 27/2011 does not depend on
  the issue date, so the date plays no role in the rule.
* 51 maxima (3 740 € / 44 891 €) sit just under the RGCO general caps (`art51_within_rgco_caps`).

## Findings
none.

## Left out
* Notification channels (balcão único, IMI instrument), the contents of guidance documents (19 n.º 3), duties to
  inform the Commission / Agency / other Member States beyond who is informed, competence rules of 52 n.os 1–2.
-/

namespace Law.Acts.DL_91_2020.P007

open Law
open Law.Prazos (addMonths)

/-- `act` happens no later than `k` months after `start` (CC 279 c) month arithmetic). -/
def withinMonths (start act : Date) (k : Nat) : Bool := decide (act ≤ addMonths start k)

/-! ## Art. 8 — non-application of TSIs -/

/-- The five grounds of art. 8 n.º 1. -/
inductive Art8Ground
  | a_advancedProject | b_accident | c_renewalViability | d_thirdCountryGauge | e_isolatedNetwork
  deriving DecidableEq, Repr

/-- Facts on which the grounds of art. 8 n.º 1 turn. -/
structure Art8Facts where
  projectNewRenewalOrElement : Bool    -- a) new subsystem, renewal/adaptation, or element of art. 1 n.º 2
  advancedOrContractRunning : Bool     -- a) at the date of application of the TSI
  accidentOrDisaster : Bool            -- b)
  restorationPrecludesTSI : Bool       -- b) economically or technically
  renewalExtensionAdaptation : Bool    -- c) of existing subsystems
  tsiCompromisesViabilityOrCompat : Bool -- c)
  thirdCountryVehicleOtherGauge : Bool -- d)
  newOrRenewalProjectNational : Bool   -- e)
  networkEnclaveOrIsolated : Bool      -- e)
  deriving Repr

/-- Source: DL 91/2020 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Whether a given ground of non-application holds. -/
def art8_groundHolds (f : Art8Facts) : Art8Ground → Bool
  | .a_advancedProject => f.projectNewRenewalOrElement && f.advancedOrContractRunning
  | .b_accident => f.accidentOrDisaster && f.restorationPrecludesTSI
  | .c_renewalViability => f.renewalExtensionAdaptation && f.tsiCompromisesViabilityOrCompat
  | .d_thirdCountryGauge => f.thirdCountryVehicleOtherGauge
  | .e_isolatedNetwork => f.newOrRenewalProjectNational && f.networkEnclaveOrIsolated

/-- Source: DL 91/2020 [decreto] art. 8 n.º 1 (vigor 1900-01-01). IMT may authorise non-application iff some ground
holds. -/
def art8_mayAuthorise (f : Art8Facts) : Bool :=
  [Art8Ground.a_advancedProject, .b_accident, .c_renewalViability, .d_thirdCountryGauge, .e_isolatedNetwork].any
    (art8_groundHolds f)

/-- Source: DL 91/2020 [decreto] art. 8 n.º 1 b) (vigor 1900-01-01). Under ground b) the non-application is in force
only before the network is restored (days as indices). -/
def art8_bActive (today restorationDay : Nat) : Bool := decide (today < restorationDay)

/-- Source: DL 91/2020 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Ground a): the list of advanced projects is sent
within one year of the TSI's entry into force. -/
def art8_listOnTime (tsiInForce sent : Date) : Bool := withinMonths tsiInForce sent 12

/-- Source: DL 91/2020 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Grounds a) and b): IMT communicates its decision. -/
def art8_communicatesDecision : Art8Ground → Bool
  | .a_advancedProject | .b_accident => true
  | _ => false

/-- Source: DL 91/2020 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Grounds a), c), d), e): request for decision by the
Commission, with justification and alternative provisions. -/
def art8_requestsCommission : Art8Ground → Bool
  | .b_accident => false
  | _ => true

/-- Status of a request submitted to the Commission. -/
inductive RequestStatus | pending | granted | refused
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 8 n.º 8 (vigor 1900-01-01). With no decision within four months of the complete
dossier, the request is deemed granted. `decisionInTerm` = explicit decision given inside the term. -/
def art8_status (completeDossierOn today : Date) (dossierComplete : Bool) (decisionInTerm : Option Bool) :
    RequestStatus :=
  match decisionInTerm with
  | some true => .granted
  | some false => .refused
  | none => if dossierComplete && !(withinMonths completeDossierOn today 4) then .granted else .pending

/-- Source: DL 91/2020 [decreto] art. 8 n.º 7 (vigor 1900-01-01). While the Commission decision is pending, IMT may
apply the alternative provisions immediately. -/
def art8_mayApplyAlternatives (s : RequestStatus) : Bool := s != .refused

/-- Source: DL 91/2020 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Who decides: the Agency (after consulting IMT) when
the authorisation is its responsibility, IMT otherwise. -/
inductive Art8Decider | agencyAfterConsultingIMT | imt
  deriving DecidableEq, Repr
def art8_decider (agencyResponsible : Bool) : Art8Decider :=
  if agencyResponsible then .agencyAfterConsultingIMT else .imt

theorem art8_ground_a_both_channels :
    art8_communicatesDecision .a_advancedProject = true ∧ art8_requestsCommission .a_advancedProject = true :=
  ⟨rfl, rfl⟩

theorem art8_b_no_commission_request (g : Art8Ground) :
    art8_requestsCommission g = false ↔ g = .b_accident := by
  cases g <;> decide

/-- Every ground is followed by at least one step towards the Commission. -/
theorem art8_every_ground_reported (g : Art8Ground) :
    art8_communicatesDecision g || art8_requestsCommission g := by
  cases g <;> rfl

/-- An explicit refusal inside the term is never overridden by the tacit approval. -/
theorem art8_refusal_stands (c t : Date) (k : Bool) : art8_status c t k (some false) = .refused := rfl

/-! ## Art. 12 — non-compliant interoperability constituents -/

/-- Source: DL 91/2020 [decreto] art. 12 n.º 2 a)–c) (vigor 1900-01-01). Causes of non-conformity to be specified. -/
inductive NonConformityCause | essentialRequirements | wrongApplicationOfSpecs | specDeficiency
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). Wrong application of European specifications is
a possible cause only if their application was invoked. -/
def art12_causeAdmissible (specsInvoked : Bool) : NonConformityCause → Bool
  | .wrongApplicationOfSpecs => specsInvoked
  | _ => true

/-- Source: DL 91/2020 [decreto] art. 12 n.os 1–2 (vigor 1900-01-01). IMT must restrict (prohibit / withdraw / recall)
a constituent with an EC declaration, placed on the market, unlikely to meet the essential requirements. -/
def art12_mustAct (hasECDeclaration placedOnMarket unlikelyToComply : Bool) : Bool :=
  hasECDeclaration && placedOnMarket && unlikelyToComply

/-- Source: DL 91/2020 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The Agency decision is due at most 20 days after
the start of the process. -/
def art12_agencyDecisionOnTime (daysSinceStart : Nat) : Bool := daysSinceStart ≤ 20

/-- Source: DL 91/2020 [decreto] art. 12 n.º 4 (vigor 1900-01-01). If the cause is a deficiency of a harmonised
standard, IMT must restrict or suppress it (Reg. 1025/2012 art. 11). -/
def art12_mustRestrictStandard (c : NonConformityCause) (harmonisedStandard : Bool) : Bool :=
  c == .specDeficiency && harmonisedStandard

/-- Source: DL 91/2020 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Measures against whoever issued an EC declaration
of conformity for a constituent that proves non-compliant. -/
def art12_measuresAgainstIssuer (hasECConformityDecl nonCompliant : Bool) : Bool :=
  hasECConformityDecl && nonCompliant

/-! ## Art. 19 — entry into service of fixed installations -/

/-- Documentary evidence of art. 19 n.º 4 a)–e). -/
structure Art19Dossier where
  verificationDeclarations : Bool  -- a) art. 16
  technicalCompatibility : Bool    -- b)
  safeIntegration : Bool           -- c)
  agencyApproval : Bool            -- d) only for ERTMS / GSM-R trackside
  changeConformity : Bool          -- e) only for changes after the approval
  deriving Repr

/-- Source: DL 91/2020 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Dossier complete: a)–c) always, d) when the CCS
subsystem involves ETCS / GSM-R, e) when the tender specification changed after the approval. -/
def art19_dossierComplete (d : Art19Dossier) (ertmsTrackside changedAfterApproval : Bool) : Bool :=
  d.verificationDeclarations && d.technicalCompatibility && d.safeIntegration &&
  (!ertmsTrackside || d.agencyApproval) && (!changedAfterApproval || d.changeConformity)

/-- Source: DL 91/2020 [decreto] art. 19 n.º 1 (vigor 1900-01-01). CCS trackside, energy and infrastructure subsystems
enter service only if they allow compliance with the essential requirements and are authorised. -/
def art19_mayEnterService (meetsEssentialRequirements authorised : Bool) : Bool :=
  meetsEssentialRequirements && authorised

/-- Source: DL 91/2020 [decreto] art. 19 n.os 5, 9 (vigor 1900-01-01). Within one month of receipt IMT says the dossier
is complete or asks for more. -/
def art19_completenessReplyOnTime (received reply : Date) : Bool := withinMonths received reply 1

/-- Source: DL 91/2020 [decreto] art. 19 n.os 7, 11 (vigor 1900-01-01). Decision within four months of receiving all
the necessary information. -/
def art19_decisionOnTime (allInfo decision : Date) : Bool := withinMonths allInfo decision 4

/-- Source: DL 91/2020 [decreto] art. 19 n.º 10 a)–d) (vigor 1900-01-01). On renewal/adaptation a new authorisation is
needed if any criterion holds. -/
def art19_newAuthorisationNeeded (safetyMayBeAffected requiredByTSI requiredByNationalPlan paramsChanged : Bool) :
    Bool :=
  safetyMayBeAffected || requiredByTSI || requiredByNationalPlan || paramsChanged

/-- Source: DL 91/2020 [decreto] art. 19 n.º 13 (vigor 1900-01-01). Review request within one month of receiving the
refusal. -/
def art19_reviewRequestOnTime (refusalReceived request : Date) : Bool := withinMonths refusalReceived request 1

/-- Source: DL 91/2020 [decreto] art. 19 n.º 14 (vigor 1900-01-01). IMT confirms or alters within two months. -/
def art19_reviewMonths : Nat := 2

/-- Source: DL 91/2020 [decreto] art. 19 n.º 15 (vigor 1900-01-01). After a confirmed refusal the applicant may
challenge it administratively and/or judicially. -/
def art19_mayChallenge (refused reviewConfirmedRefusal : Bool) : Bool := refused && reviewConfirmedRefusal

theorem art19_ertms_needs_agency (d : Art19Dossier) (c : Bool) (h : art19_dossierComplete d true c = true) :
    d.agencyApproval = true := by
  cases d; cases c <;> simp_all [art19_dossierComplete]

/-! ## Art. 19-A — temporary dispensation -/

/-- Facts of art. 19-A n.º 1. -/
structure Art19AFacts where
  isInfrastructureManager : Bool
  structuralFixedSubsystemRenewedOrModified : Bool
  mustProceedWithoutInterruption : Bool
  reversalImpracticableShown : Bool
  deriving Repr

/-- Source: DL 91/2020 [decreto] art. 19-A n.º 1 (vigor 2026-11-12). When the infrastructure manager may ask the AMT
for a temporary dispensation. -/
def art19A_mayRequest (f : Art19AFacts) : Bool :=
  f.isInfrastructureManager && f.structuralFixedSubsystemRenewedOrModified &&
  f.mustProceedWithoutInterruption && f.reversalImpracticableShown

/-- Source: DL 91/2020 [decreto] art. 19-A n.º 3 (vigor 2026-11-12). The term fixed by the AMT never exceeds 18 months
from issue. -/
def art19A_termValid (issued expiry : Date) : Bool := withinMonths issued expiry 18

/-- Source: DL 91/2020 [decreto] art. 19-A n.º 4 (vigor 2026-11-12). Overrun of the term (still operating, no
authorisation under art. 19) triggers immediate temporary safety measures by the AMT. -/
def art19A_measuresDue (expiry today : Date) (stillOperating authorisedUnderArt19 : Bool) : Bool :=
  decide (expiry < today) && stillOperating && !authorisedUnderArt19

/-- Source: DL 91/2020 [decreto] art. 19-A n.º 2 (vigor 2026-11-12). Same dossier as art. 19 n.º 4, except items that
by the nature of the request cannot be provided. -/
def art19A_dossierComplete (d : Art19Dossier) (ertmsTrackside changedAfterApproval : Bool)
    (impossible : Art19Dossier) : Bool :=
  art19_dossierComplete
    { verificationDeclarations := d.verificationDeclarations || impossible.verificationDeclarations,
      technicalCompatibility := d.technicalCompatibility || impossible.technicalCompatibility,
      safeIntegration := d.safeIntegration || impossible.safeIntegration,
      agencyApproval := d.agencyApproval || impossible.agencyApproval,
      changeConformity := d.changeConformity || impossible.changeConformity }
    ertmsTrackside changedAfterApproval

/-- The dispensation dossier is never stricter than the full dossier of art. 19. -/
theorem art19A_dossier_lighter (d i : Art19Dossier) (e c : Bool) (h : art19_dossierComplete d e c = true) :
    art19A_dossierComplete d e c i = true := by
  cases d; cases i; cases e <;> cases c <;> simp_all [art19A_dossierComplete, art19_dossierComplete]

/-! ## Art. 22 — authorisation to place a vehicle on the market -/

inductive Authority | agency | imt
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 22 n.os 3, 4 (vigor 1900-01-01). Agency mandatory if the area of use covers more
than one Member State; otherwise the applicant chooses Agency or IMT. -/
def art22_mayFileWith (moreThanOneMemberState : Bool) : Authority → Bool
  | .agency => true
  | .imt => !moreThanOneMemberState

/-- Source: DL 91/2020 [decreto] art. 22 n.º 1 (vigor 1900-01-01). A vehicle is placed on the market only after the
authorisation is issued. -/
def art22_mayPlace (authorisationIssued : Bool) : Bool := authorisationIssued

/-- Evidence of art. 22 n.º 5 a)–d). -/
structure Art22Dossier where
  mobileSubsystemsPlaced : Bool
  subsystemVehicleCompat : Bool
  safeIntegration : Bool
  vehicleNetworkCompat : Bool
  deriving Repr

/-- Source: DL 91/2020 [decreto] art. 22 n.os 2, 5 (vigor 1900-01-01). Request complete: area of use stated and the
four items of evidence. -/
def art22_requestComplete (areaSpecified : Bool) (d : Art22Dossier) : Bool :=
  areaSpecified && d.mobileSubsystemsPlaced && d.subsystemVehicleCompat && d.safeIntegration && d.vehicleNetworkCompat

/-- Source: DL 91/2020 [decreto] art. 22 n.os 7, 8 (vigor 1900-01-01). Tests should take place within three months of
the applicant's request (best-effort target for the infrastructure manager). -/
def art22_testsTargetMet (request tests : Date) : Bool := withinMonths request tests 3

/-- Source: DL 91/2020 [decreto] art. 22 n.º 16 (vigor 1900-01-01). Tests requested by IMT: same three-month target,
counted from IMT's request. -/
def art22_imtTestsTargetMet (imtRequest tests : Date) : Bool := withinMonths imtRequest tests 3

/-- Source: DL 91/2020 [decreto] art. 22 n.º 10 (vigor 1900-01-01). Decision within four months of all information. -/
def art22_decisionOnTime (allInfo decision : Date) : Bool := withinMonths allInfo decision 4

/-- Source: DL 91/2020 [decreto] art. 22 n.º 18 (vigor 1900-01-01). Without agreement, a final decision within one
month, unless referred to arbitration in that month. -/
def art22_finalDecisionDue (start today : Date) (agreement referredToArbitration : Bool) : Bool :=
  !agreement && !referredToArbitration && !(withinMonths start today 1)

/-- Source: DL 91/2020 [decreto] art. 22 n.º 20 (vigor 1900-01-01). If the appeal body agrees with the negative
assessment, the area of use excludes the negatively assessed parts. -/
def art22_areaAfterAppeal (requested : List Nat) (negative : Nat → Bool) (appealAgrees : Bool) : List Nat :=
  if appealAgrees then requested.filter (fun p => !negative p) else requested

/-- Source: DL 91/2020 [decreto] art. 22 n.º 22 a)–c) (vigor 1900-01-01). On renewal/upgrade of an authorised vehicle a
new authorisation is required iff a parameter of art. 23 n.º 8 b) changed outside the TSI range, overall safety may be
adversely affected, or the TSIs require it. -/
def art22_newAuthorisationRequired (paramChanged outsideRange safetyMayBeAffected requiredByTSI : Bool) : Bool :=
  (paramChanged && outsideRange) || safetyMayBeAffected || requiredByTSI

/-- Source: DL 91/2020 [decreto] art. 22 n.os 23, 24 (vigor 1900-01-01). Extended area: the dossier is complemented for
the additional area; the updated authorisation covers old and new parts. -/
def art22_updatedArea (current extra : List Nat) (extraDossierComplete : Bool) : List Nat :=
  if extraDossierComplete then current ++ extra else current

theorem art22_area_subset (r : List Nat) (n : Nat → Bool) (a : Bool) (p : Nat)
    (h : p ∈ art22_areaAfterAppeal r n a) : p ∈ r := by
  unfold art22_areaAfterAppeal at h
  cases a
  · simpa using h
  · exact (List.mem_filter.mp h).1

/-- A parameter change inside the TSI range alone never forces a new authorisation. -/
theorem art22_in_range_change_free : art22_newAuthorisationRequired true false false false = false := rfl

/-! ## Art. 23 — authorisations limited to the national network -/

/-- Source: DL 91/2020 [decreto] art. 23 n.º 1 (vigor 1900-01-01). IMT may issue the authorisation when the area is
limited to the national network and the applicant asks. -/
def art23_imtMayIssue (nationalOnly requested : Bool) : Bool := nationalOnly && requested

/-- Source: DL 91/2020 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Completeness reply within one month. -/
def art23_completenessReplyOnTime (received reply : Date) : Bool := withinMonths received reply 1

/-- Source: DL 91/2020 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Valid without extension for transit to Spanish
stations near the border with similar network characteristics, after consulting the Spanish authority. -/
def art23_validForSpanishStation (similarNetwork nearBorder spanishConsulted : Bool) : Bool :=
  similarNetwork && nearBorder && spanishConsulted

/-- Source: DL 91/2020 [decreto] art. 23 n.º 6 (vigor 1900-01-01). With non-application of TSIs (national area), IMT
issues only after the art. 8 procedure. -/
def art23_mayIssueWithTSIExemption (nationalOnly tsiNotApplied art8Done : Bool) : Bool :=
  nationalOnly && (!tsiNotApplied || art8Done)

/-- Source: DL 91/2020 [decreto] art. 23 n.º 8 a)–d) (vigor 1900-01-01). Mandatory contents of the authorisation. -/
structure Art23Contents where
  areasOfUse : Bool
  parameterValues : Bool
  conformity : Bool
  conditionsAndRestrictions : Bool
  deriving Repr
def art23_contentsComplete (c : Art23Contents) : Bool :=
  c.areasOfUse && c.parameterValues && c.conformity && c.conditionsAndRestrictions

/-- IMT never issues where art. 22 n.º 3 makes the Agency mandatory. -/
theorem art23_consistent_with_art22 (n r : Bool) (h : art23_imtMayIssue n r = true) :
    art22_mayFileWith (!n) .imt = true := by
  cases n <;> cases r <;> simp_all [art23_imtMayIssue, art22_mayFileWith]

/-! ## Art. 24 — refusals -/

/-- Source: DL 91/2020 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Review request within one month of the refusal. -/
def art24_reviewRequestOnTime (refusalReceived request : Date) : Bool := withinMonths refusalReceived request 1

/-- Source: DL 91/2020 [decreto] art. 24 n.º 3 (vigor 1900-01-01). IMT confirms or alters within two months. -/
def art24_reviewMonths : Nat := 2

/-- Appeal routes after a refusal. -/
inductive Art24Appeal | appealBodyReg2016_796 | amt
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 24 n.os 4, 5 (vigor 1900-01-01). Refusal: appeal body of Reg. 2016/796 art. 55;
IMT refusal confirmed on review: appeal to the AMT. -/
def art24_appealAvailable (refused imtRefusalConfirmed : Bool) : Art24Appeal → Bool
  | .appealBodyReg2016_796 => refused
  | .amt => refused && imtRefusalConfirmed

/-! ## Art. 25 — tests -/

/-- Source: DL 91/2020 [decreto] art. 25 n.os 1, 2 (vigor 1900-01-01). Tests for the evidence of 22 n.º 5 b), d):
three-month target from the applicant's request. -/
def art25_testsTargetMet (request tests : Date) : Bool := withinMonths request tests 3

theorem art25_same_as_art22 (r t : Date) : art25_testsTargetMet r t = art22_testsTargetMet r t := rfl

/-! ## Art. 27 — checks before use -/

/-- Source: DL 91/2020 [decreto] art. 27 n.º 1 a)–c) (vigor 1900-01-01). Before use in its area the railway undertaking
must have checked authorisation and registration, route compatibility and integration in the train. -/
def art27_mayUse (authorisedAndRegistered routeCompatible integratedInTrain : Bool) : Bool :=
  authorisedAndRegistered && routeCompatible && integratedInTrain

/-- Source: DL 91/2020 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Tests within three months of the request (target). -/
def art27_testsTargetMet (request tests : Date) : Bool := withinMonths request tests 3

/-! ## Art. 30 — vehicles not meeting essential requirements -/

/-- Source: DL 91/2020 [decreto] art. 30 n.º 3 (vigor 1900-01-01). The undertaking must inform Agency, IMT and safety
authorities when it has evidence the non-compliance existed at authorisation (n.º 2: optional otherwise). -/
def art30_mustInform (evidenceAtAuthorisation : Bool) : Bool := evidenceAtAuthorisation

/-- Source: DL 91/2020 [decreto] art. 30 n.º 6 (vigor 1900-01-01). Temporary safety measures may be applied when the
corrective measures fail and the non-compliance creates a serious safety risk. -/
def art30_mayApplyTemporaryMeasures (correctiveFailed seriousRisk : Bool) : Bool := correctiveFailed && seriousRisk

/-- Source: DL 91/2020 [decreto] art. 30 n.º 8 (vigor 1900-01-01). Revocation or amendment after measures of n.os 6/7
and a review of their effectiveness, with evidence an essential requirement was unmet at authorisation. -/
def art30_mayRevoke (measuresApplied effectivenessReviewed unmetAtAuthorisation : Bool) : Bool :=
  measuresApplied && effectivenessReviewed && unmetAtAuthorisation

/-- Source: DL 91/2020 [decreto] art. 30 n.º 10 (vigor 1900-01-01). Review request within one month of receipt; the
revocation is suspended while the review is pending. -/
def art30_reviewRequestOnTime (received request : Date) : Bool := withinMonths received request 1
def art30_revocationEffective (reviewRequestedInTime reviewDecided revocationConfirmed : Bool) : Bool :=
  !reviewRequestedInTime || (reviewDecided && revocationConfirmed)

/-- Source: DL 91/2020 [decreto] art. 30 n.º 11 (vigor 1900-01-01). IMT confirms or alters within one month. -/
def art30_reviewMonths : Nat := 1

/-- Source: DL 91/2020 [decreto] art. 30 n.os 16, 17 (vigor 1900-01-01). Effects of revocation: vehicle authorisation
→ stop use, no extension of area; type authorisation → vehicles of the type not placed, or withdrawn. -/
def art30_mayUseVehicle (vehicleAuthRevoked : Bool) : Bool := !vehicleAuthRevoked
def art30_mayExtendArea (vehicleAuthRevoked : Bool) : Bool := !vehicleAuthRevoked
def art30_typeVehicleMayStay (typeAuthRevoked : Bool) : Bool := !typeAuthRevoked

/-- Source: DL 91/2020 [decreto] art. 30 n.º 19 (vigor 1900-01-01). Non-compliance limited to part of the area and
existing at authorisation: the authorisation is amended to exclude those parts. -/
def art30_amendedArea (area : List Nat) (nonCompliantPart : Nat → Bool) (existedAtAuthorisation : Bool) :
    List Nat :=
  if existedAtAuthorisation then area.filter (fun p => !nonCompliantPart p) else area

theorem art30_revocation_suspended (d c : Bool) (h : d = false) : art30_revocationEffective true d c = false := by
  subst h; rfl

theorem review_periods_differ : art19_reviewMonths = art24_reviewMonths ∧ art30_reviewMonths < art24_reviewMonths :=
  ⟨rfl, by decide⟩

/-! ## Art. 31 — temporary safety measures -/

/-- Source: DL 91/2020 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The temporary measures of art. 30 n.º 6 are
suspended if arbitration concludes no limitation or revocation is needed. -/
def art31_measuresStay (arbitrationConcluded noLimitationNeeded : Bool) : Bool :=
  !(arbitrationConcluded && noLimitationNeeded)

/-- Source: DL 91/2020 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Appeal to the AMT within two months of notification
of the confirmed IMT decision. -/
def art31_amtAppealOnTime (notified appeal : Date) : Bool := withinMonths notified appeal 2

/-! ## Arts. 32, 40, 41 — notified bodies -/

/-- Source: DL 91/2020 [decreto] art. 32 n.º 5 (vigor 1900-01-01). IPQ may notify only bodies accredited under art. 34
n.os 2–3. -/
def art32_mayNotify (accredited : Bool) : Bool := accredited

/-- Source: DL 91/2020 [decreto] art. 32 n.º 7 (vigor 1900-01-01). A notified body may act only if no objection is raised
in the two weeks after notification. -/
def art32_mayOperate (notified objection : Bool) (daysSinceNotification : Nat) : Bool :=
  notified && !objection && daysSinceNotification > 14

/-- Source: DL 91/2020 [decreto] art. 32 n.º 10 (vigor 1900-01-01). A body that no longer meets arts. 33–35 or fails its
duties: IPQ must restrict, suspend or withdraw the notification. -/
def art32_mustActOnNotification (stillMeetsRequirements fulfilsDuties : Bool) : Bool :=
  !stillMeetsRequirements || !fulfilsDuties

/-- Source: DL 91/2020 [decreto] art. 40 n.º 2 (vigor 1900-01-01). IPQ asks IPAC for the accreditation certificate
within five days of the submission. -/
def art40_requestOnTime (daysSinceSubmission : Nat) : Bool := daysSinceSubmission ≤ 5

/-- Source: DL 91/2020 [decreto] art. 41 n.os 1, 4 (vigor 1900-01-01). Only bodies meeting arts. 33–35 are notified;
they act only with no objection within two weeks. -/
def art41_mayOperate (meetsRequirements objection : Bool) (daysSinceNotification : Nat) : Bool :=
  meetsRequirements && !objection && daysSinceNotification > 14

theorem art41_same_window_as_art32 (o : Bool) (d : Nat) : art41_mayOperate true o d = art32_mayOperate true o d := rfl

theorem art32_not_before_two_weeks (n o : Bool) (d : Nat) (h : d ≤ 14) : art32_mayOperate n o d = false := by
  simp [art32_mayOperate]; omega

/-! ## Arts. 51–53 — contraordenações -/

/-- Source: DL 91/2020 [decreto] art. 51 a)–n) (vigor 1900-01-01). The fourteen infractions. -/
inductive Art51Infraction
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 51 (vigor 1900-01-01). Coima frame in cents: 1 250–3 740 € (pessoa singular),
7 482–44 891 € (pessoa coletiva), the same for every infraction a)–n). -/
def art51_frame (_ : Art51Infraction) (collective : Bool) : Cents × Cents :=
  if collective then (748200, 4489100) else (125000, 374000)

/-- Source: DL 433/1982 [corpo] art. 17 n.os 1, 2 (vigor 2002-01-01). RGCO general maxima: 3 740,98 € (singular),
44 891,81 € (coletiva). -/
def rgcoMax (collective : Bool) : Cents := if collective then 4489181 else 374098

/-- Source: DL 91/2020 [decreto] art. 52 n.º 3 (vigor 1900-01-01) with DL 433/1982 [corpo] art. 17 n.º 4 (vigor
2002-01-01). Art. 51 does not distinguish dolo from negligence, so negligence is punished up to half the maximum. -/
def art51_frameNegligent (inf : Art51Infraction) (collective : Bool) : Cents × Cents :=
  ((art51_frame inf collective).1, (art51_frame inf collective).2 / 2)

/-- Source: DL 91/2020 [decreto] art. 53 a)–e) (vigor 1900-01-01). Shares of the proceeds, milli-percent: State 60 %,
IMT 26 %, the entity that drew up the auto 10 %, IPAC 2 %, IPQ 2 %. -/
def art53_shares : List Rate := [60000, 26000, 10000, 2000, 2000]

/-- Each beneficiary's part of a coima, exact (units of 10⁻⁵ cent). -/
def art53_parts (coima : Cents) : List Int := art53_shares.map (scaled coima)

theorem art53_sums_to_whole : art53_shares.foldl (· + ·) 0 = 100000 := by
  simp only [art53_shares, List.foldl]; rfl

theorem art53_parts_sum (x : Cents) : (art53_parts x).foldl (· + ·) 0 = x * 100000 := by
  unfold Cents at *; simp only [art53_parts, art53_shares, scaled, List.map, List.foldl]; omega

/-- The two frames do not overlap: a gap of 3 742 € separates them. -/
theorem art51_frames_disjoint (inf inf' : Art51Infraction) :
    (art51_frame inf false).2 < (art51_frame inf' true).1 := by
  simp [art51_frame]

theorem art51_within_rgco_caps (inf : Art51Infraction) (c : Bool) : (art51_frame inf c).2 ≤ rgcoMax c := by
  cases c <;> simp [art51_frame, rgcoMax]

/-- The halved negligent maximum stays above the minimum, so the negligent frame is never empty. -/
theorem art51_negligent_frame_nonempty (inf : Art51Infraction) (c : Bool) :
    (art51_frameNegligent inf c).1 ≤ (art51_frameNegligent inf c).2 := by
  cases c <;> simp [art51_frameNegligent, art51_frame]

/-! ## Art. 55 — transitional regime -/

/-- Legal basis of an earlier authorisation. -/
inductive EarlierBasis | dl27_2011 | ricAgreement | rivAgreement | otherInternational | none
  deriving DecidableEq, Repr

/-- Source: DL 91/2020 [decreto] art. 55 n.º 1 (vigor 1900-01-01). Authorisations under DL 27/2011 (including those
issued up to 16 June 2019) and under international agreements (RIC, RIV) stay valid on their original terms. -/
def art55_staysValid : EarlierBasis → Bool
  | .none => false
  | _ => true

/-- Source: DL 91/2020 [decreto] art. 55 n.º 2 (vigor 1900-01-01). On a network not covered by the earlier
authorisation, a new placing-on-the-market authorisation (art. 21) is needed. -/
def art55_mayOperateOn (b : EarlierBasis) (networkCovered newAuthorisation : Bool) : Bool :=
  (art55_staysValid b && networkCovered) || newAuthorisation

theorem art55_uncovered_needs_new (b : EarlierBasis) (h : art55_mayOperateOn b false false = true) : False := by
  cases b <;> simp [art55_mayOperateOn, art55_staysValid] at h

end Law.Acts.DL_91_2020.P007
