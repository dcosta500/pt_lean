import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 140/1999 (Rede Natura 2000, ZEC/ZPE): classification, land-use control, species protection, ringing,
# exceptional licences, fines revenue and restoration

## Articles formalized
* art. 5 n.ºs 1, 6: ZEC classification depends on EU approval of the SCI list; six years from recognition.
* art. 8 n.ºs 5, 7: revision of the sectoral plan; six-year adaptation term for existing plans.
* art. 9 n.ºs 2-6: activities that need the ICN/CCDR favourable opinion (al. a) to l)), the 45-working-day opinion
  term with suspension, silence = favourable, appeal within 30 days of an unfavourable opinion.
* art. 11 n.ºs 1-9: prohibitions on protected animal species, their commercial exceptions, captive specimens, hunting
  and fishing permissions, the A-III prior opinion (45 working days, silence = favourable).
* art. 15 n.ºs 1-4: ban on collecting, research/teaching and captive exceptions, 180-day notice for existing collections.
* art. 18 n.ºs 2-6, 8-11: ringing authorisation (natural persons only, content, one-year credential, 45 working days,
  silence = refusal), report within 30 days, rings supplied exclusively by the ICN.
* art. 20 n.ºs 1, 2, 4, 5, 7, 8: exceptional licences (three cumulative conditions + a purpose), content of the licence,
  one-year maximum, 45 working days, silence = refusal, report in 30 days.
* art. 24 n.ºs 1-3: competence (ICN or CCDR) and the 60/20/20 split of fine revenue.
* art. 25 n.ºs 1-3: restoration order, execution at the offender's cost, 20-day payment term and the executive title.

## Modelling choices and readings
* Periods in days counted from dates, on `calendario`:
  - the 30 days to appeal (art. 9 n.º 6) and the 20 days to pay (art. 25 n.º 3) run in an
    administrative procedure and are working days, `workingDays`. The act has no rule of its own,
    and the Código do Procedimento Administrativo applies: DL 4/2015 [anexo] art. 87 c). The dilação
    of its art. 88, for those who live outside the mainland, is not modelled;
  - the reports (arts. 18 n.º 8 and 20 n.º 7) and the notice of the existing collections (art. 15
    n.º 4) follow the Código Civil, art. 279: consecutive days, and an end on a Sunday or holiday
    passes to the next working day, `reportDeadline`. They are duties to inform, after the
    authorisation or without any request, and no procedure is open. The other reading, for arts. 18
    n.º 8 and 20 n.º 7: they are owed to the administration under this act, and run in working days
    by the same art. 87 c).
* The "dias úteis" of arts. 9, 11, 18 and 20 are given as the number of working days elapsed (net of
  suspension). A decision counts only from its own day on.
* The six years of arts. 5 n.º 6 and 8 n.º 7 end on the corresponding day (`addYears`). By the
  Código Civil, art. 279 e), an end on a Sunday or holiday would pass to the next working day.
* Arts. 18 n.º 6 and 20 n.º 5: an authorisation given after the 45 working days leaves the request
  `deemedRefused`, because the text only looks at the term. The other reading: the deemed refusal
  does not stop the ICN from granting the authorisation later, and that decision then holds.
* Art. 24 n.º 3, observation: art. 22 (vigor 2026-05-06, with effects from 1 January 2026) now
  punishes these infractions «nos termos da Lei-Quadro das Contraordenações Ambientais», and that
  law splits the fines in another way (Lei 50/2006 [corpo] art. 73 n.º 1: 45 %, 30 %, 15 % and
  10 %). Art. 24 n.º 3 still has 60/20/20 in the DB. `splitFine` follows it; the later law may
  prevail.
* Areas are in m² (1 ha = 10 000 m²). Percentages are tested exactly by integer cross-multiplication.
* Art. 9 n.º 2 chapeau: read as "(a special plan applies and has not yet been revised/altered) or (no special plan
  applies and the municipal plan report lacks the art. 8 n.º 3 a) grounds)".
* Art. 9 n.º 2 a): the exceptions for ampliação require BOTH conditions (increase of footprint not above 50 % of the
  initial footprint AND total extension area below 100 m²).
* Art. 9 n.º 2 h), i): "fora dos perímetros urbanos" is read as qualifying the whole item.
* Art. 9 n.º 2 c): continuity of land uses (similar occupations less than 500 m apart) is exposed as
  `similarOccupationsContinuous`; the continuous area is an input.
* Art. 11 n.º 1: the species scope (art. 2 n.º 1 a) birds, annexes B-II, B-IV) is an input flag; captive status
  (n.º 6) removes n.ºs 1 and 2. n.º 3 (all life stages) means no life-stage input exists for al. a), b) and n.º 2.
* Art. 11 n.º 7 b): requires the prior favourable opinion of the ICN (or the deemed one, n.º 9) AND consultation of the
  European Commission.
* Art. 15 n.º 2: the research/teaching exception is read as needing the purpose to be proven to the ICNF (n.º 3).
* Art. 24 n.º 3: shares of 20 % are rounded down to the cent; the remainder goes to the State, so the State gets at
  least 60 %.
* Silence is treated differently in the statute: favourable opinion (art. 9 n.º 5, art. 11 n.º 9) versus refusal
  (art. 18 n.º 6, art. 20 n.º 5); `silence_effects_differ`.

## Findings
None.

## Left out
Art. 5 n.ºs 2-5 (approval procedure, lists and publicity: organisational), art. 8 n.ºs 1-4, 6 (objectives, planning
duties of general character), art. 9 n.º 1 and 7 (open-textured duty; delegation of competence), art. 11 n.º 5 as a duty
on the legislator (reduced to a Boolean `huntingLawConforms`) and n.º 10 (surveillance duties), art. 18 n.ºs 1, 7,
art. 20 n.ºs 3, 6, 9, art. 15 n.º 3 procedure beyond the proof requirement.
-/

namespace Law.Acts.DL_140_1999.P001

open Law
open Law.Prazos (addMonths calendario ccEnd cpaEnd)

/-! ## Helpers -/

/-- Add `k` calendar years, clamping 29 February to the last day of the target month. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The last of `days` working days after `start`, in the administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def workingDays (start : Date) (days : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false start.toDays days)

/-- The last day of a duty to report, `days` consecutive days after `start`.
Source: DL 47344/1966 [anexo] art. 279 b) e e) (vigor 1900-01-01). -/
def reportDeadline (start : Date) (days : Nat) : Date :=
  Date.ofDays (ccEnd calendario start.toDays days)

/-- Outcome of a request for an opinion (parecer) that is subject to a 45-working-day term. -/
inductive ParecerStatus where
  | pending
  | favorable
  | unfavorable
  | deemedFavorable
  deriving DecidableEq, Repr

/-- Statutory term, in working days, for the opinions and authorisations of arts. 9, 11, 18, 20. -/
def parecerTermWorkdays : Nat := 45

/-- Working days that count against the term: elapsed days minus the suspended ones. -/
def effectiveWorkdays (elapsed suspended : Nat) : Nat := elapsed - suspended

/-- Source: DL 140/1999 [decreto] art. 9 n.º 3, 4, 5 (vigor 2005-02-25). Status of an opinion:
`issued = some (favourable, effective working day of issue)`; the term is 45 working days from the
request, suspended under n.º 4 (the caller passes net days); silence after the term equals a
favourable opinion; an opinion issued after the term is moot, and one of a later day does not count
yet. -/
def parecerStatus (issued : Option (Bool × Nat)) (effectiveElapsed : Nat) : ParecerStatus :=
  let silence := if parecerTermWorkdays < effectiveElapsed then .deemedFavorable else .pending
  match issued with
  | some (fav, d) =>
      if d ≤ parecerTermWorkdays ∧ d ≤ effectiveElapsed then
        (if fav then .favorable else .unfavorable)
      else silence
  | none => silence

/-- An unfavourable opinion of the 10th working day, seen on the 5th and on the 10th; one of the
50th, seen on the 10th and on the 46th. -/
example : parecerStatus (some (false, 10)) 5 = .pending ∧
    parecerStatus (some (false, 10)) 10 = .unfavorable ∧
    parecerStatus (some (false, 50)) 10 = .pending ∧
    parecerStatus (some (false, 50)) 46 = .deemedFavorable := by decide

/-! ## Art. 5 -/

/-- Source: DL 140/1999 [decreto] art. 5 n.º 1 (vigor 2005-02-25). A ZEC may be classified only after the EU bodies approved the list of sites of
Community importance containing the site. -/
def zecClassifiable (euApprovedSciList siteOnApprovedList : Bool) : Bool :=
  euApprovedSciList && siteOnApprovedList

/-- Source: DL 140/1999 [decreto] art. 5 n.º 6 (vigor 2005-02-25). Last day for classifying a recognised SCI as ZEC by regulatory decree: six years from recognition. -/
def zecClassificationDeadline (recognition : Date) : Date := addYears recognition 6

/-- Source: DL 140/1999 [decreto] art. 5 n.º 6 (vigor 2005-02-25). The classification decree is in time iff it is dated no later than the deadline. -/
def zecClassifiedInTime (recognition decree : Date) : Bool :=
  decide (decree ≤ zecClassificationDeadline recognition)

theorem zec_deadline_after_recognition (r : Date) :
    zecClassificationDeadline r = addYears r 6 := rfl

/-! ## Art. 8 -/

/-- Source: DL 140/1999 [decreto] art. 8 n.º 7 (vigor 2005-02-25). Last day to adapt existing special and municipal plans: six years after approval of the sectoral plan. -/
def planAdaptationDeadline (sectoralPlanApproved : Date) : Date := addYears sectoralPlanApproved 6

/-- Source: DL 140/1999 [decreto] art. 8 n.º 7 (vigor 2005-02-25). An adaptation is in time iff completed by the deadline. -/
def planAdaptedInTime (sectoralPlanApproved completed : Date) : Bool :=
  decide (completed ≤ planAdaptationDeadline sectoralPlanApproved)

/-- Source: DL 140/1999 [decreto] art. 8 n.º 5 (vigor 2005-02-25). The sectoral plan must be revised whenever the limits of the areas it covers change. -/
def sectoralPlanMustBeRevised (limitsOfCoveredAreasChanged : Bool) : Bool := limitsOfCoveredAreasChanged

/-! ## Art. 9 -/

/-- Kind of building work, for art. 9 n.º 2 a). -/
inductive WorkKind where
  | reconstruction
  | demolition
  | conservation
  /-- Extension: footprint increase (m²), initial footprint (m²), total area of the extension (m²). -/
  | extension (footprintIncrease initialFootprint totalExtensionArea : Nat)
  | other
  deriving DecidableEq, Repr

/-- Acts and activities listed in art. 9 n.º 2 (areas in m²). -/
inductive Activity where
  /-- al. a) civil construction; flag: outside urban perimeters. -/
  | construction (outsideUrban : Bool) (kind : WorkKind)
  /-- al. b) change of present land use, continuous area. -/
  | landUseChange (continuousArea : Nat)
  /-- al. c) change between agricultural and forestry uses, continuous area. -/
  | vegetationChange (agriForestSwitch : Bool) (continuousArea : Nat)
  /-- al. d) change of soil morphology; flag: arises from normal agricultural/forestry activity. -/
  | soilMorphology (normalAgriForestry : Bool)
  /-- al. e) wetlands or marine zones: change of use, change of configuration or topography. -/
  | wetlandMarine (altersUse altersConfiguration : Bool)
  | wasteDeposit          -- al. f)
  | roadWorks             -- al. g) new roads or widening
  | infrastructure (outsideUrban : Bool)   -- al. h)
  | motorisedOrCompetition (outsideUrban : Bool)  -- al. i)
  | climbing              -- al. j)
  | reintroduction        -- al. l)
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 c) (vigor 2005-02-25). Continuity: similar occupations less than 500 m apart are continuous. -/
def similarOccupationsContinuous (distanceMetres : Nat) : Bool := decide (distanceMetres < 500)

/-- 5 ha in m². -/
def fiveHectares : Nat := 50000

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 a) (vigor 2005-02-25). Building work caught: outside urban perimeters, except reconstruction, demolition, conservation and an extension
whose footprint increase is not above 50 % of the initial footprint and whose total extension area is below 100 m². -/
def constructionCaught (outsideUrban : Bool) (kind : WorkKind) : Bool :=
  outsideUrban &&
    match kind with
    | .reconstruction | .demolition | .conservation => false
    | .extension inc init total => !(decide (2 * inc ≤ init) && decide (total < 100))
    | .other => true

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 a)-l) (vigor 2005-02-25). Whether the activity is on the list of art. 9 n.º 2. -/
def activityCaught : Activity → Bool
  | .construction o k => constructionCaught o k
  | .landUseChange a => decide (fiveHectares < a)
  | .vegetationChange sw a => sw && decide (fiveHectares < a)
  | .soilMorphology normal => !normal
  | .wetlandMarine u c => u || c
  | .wasteDeposit => true
  | .roadWorks => true
  | .infrastructure o => o
  | .motorisedOrCompetition o => o
  | .climbing => true
  | .reintroduction => true

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 (chapeau) (vigor 2005-02-25). The opinion regime applies until the applicable special plans are revised, and in areas without special plan when the
municipal plan report lacks the art. 8 n.º 3 a) grounds. -/
def opinionRegimeApplies (coveredBySpecialPlan specialPlanRevised municipalReportHasGrounds : Bool) : Bool :=
  if coveredBySpecialPlan then !specialPlanRevised else !municipalReportHasGrounds

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 (vigor 2005-02-25). The activity needs the favourable opinion of the ICN or competent CCDR. -/
def needsFavorableOpinion (coveredBySpecialPlan specialPlanRevised municipalReportHasGrounds : Bool)
    (a : Activity) : Bool :=
  opinionRegimeApplies coveredBySpecialPlan specialPlanRevised municipalReportHasGrounds && activityCaught a

/-- Source: DL 140/1999 [decreto] art. 9 n.º 3, 4, 5 (vigor 2005-02-25). Status of the art. 9 opinion: 45 working days from the request, the term suspended during the n.º 4 period (elapsed minus suspended). -/
def art9OpinionStatus (issued : Option (Bool × Nat)) (elapsedWorkdays suspendedWorkdays : Nat) : ParecerStatus :=
  parecerStatus issued (effectiveWorkdays elapsedWorkdays suspendedWorkdays)

/-- Source: DL 140/1999 [decreto] art. 9 n.º 2 (vigor 2005-02-25). The act may proceed if no opinion
is needed, or if it is (expressly or tacitly) favourable. -/
def mayProceed (needed : Bool) (s : ParecerStatus) : Bool :=
  !needed || s == .favorable || s == .deemedFavorable

/-- Source: DL 140/1999 [decreto] art. 9 n.º 6 (vigor 2005-02-25). Appeal to the Minister lies only
against unfavourable opinions, within 30 working days of the notification. -/
def appealAdmissible (s : ParecerStatus) (notified appealDate : Date) : Bool :=
  s == .unfavorable && decide (appealDate ≤ workingDays notified 30)

/-- Notified on Friday, 12 September 2025: the 30 working days end on 24 October. -/
example : appealAdmissible .unfavorable ⟨2025, 9, 12⟩ ⟨2025, 10, 24⟩ = true ∧
    appealAdmissible .unfavorable ⟨2025, 9, 12⟩ ⟨2025, 10, 27⟩ = false := by decide +kernel

theorem extension_boundary :
    constructionCaught true (.extension 50 100 99) = false ∧
    constructionCaught true (.extension 50 100 100) = true ∧
    constructionCaught true (.extension 51 100 10) = true := by decide

/-- Larger suspension never brings the deemed approval forward. -/
theorem suspension_delays_approval (e s s' : Nat) (h : s ≤ s') :
    art9OpinionStatus none e s' = .deemedFavorable → art9OpinionStatus none e s = .deemedFavorable := by
  unfold art9OpinionStatus parecerStatus effectiveWorkdays parecerTermWorkdays
  simp only
  intro h1
  split at h1 <;> simp_all
  omega

theorem silence_after_term_is_favorable (e : Nat) (h : 45 < e) :
    art9OpinionStatus none e 0 = .deemedFavorable := by
  simp [art9OpinionStatus, parecerStatus, effectiveWorkdays, parecerTermWorkdays, h]

/-- A tacit approval can never be appealed (appeal only against unfavourable opinions). -/
theorem no_appeal_against_silence (n d : Date) : appealAdmissible .deemedFavorable n d = false := by
  simp [appealAdmissible]

/-! ## Art. 11 -/

/-- Characteristics of an animal species/specimen relevant to arts. 11 and 15. -/
structure Species where
  /-- Bird of art. 2 n.º 1 a) or animal of annexes B-II / B-IV. -/
  protectedAnimal : Bool
  annexA2 : Bool
  annexA3 : Bool
  annexD : Bool
  aquaculture : Bool
  /-- Specimen proven to be bred in captivity (n.º 6). -/
  provenCaptive : Bool

/-- Prohibited conduct under art. 11 n.º 1. -/
inductive Conduct where
  | captureKillHold
  /-- Disturbance; flag: significant effect w.r.t. the objectives of the diploma. -/
  | disturb (significantEffect : Bool)
  | nestsEggs
  | breedingRestSites
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 11 n.º 1, 3, 4, 6 (vigor 2013-11-13). Whether a conduct is prohibited by art. 11 n.º 1: only for protected animals that are not proven captive;
al. a) does not apply to annex D species when hunting legislation permits; al. b) needs a significant effect. -/
def prohibitedN1 (sp : Species) (huntingLawPermits : Bool) : Conduct → Bool
  | .captureKillHold => sp.protectedAnimal && !sp.provenCaptive && !(sp.annexD && huntingLawPermits)
  | .disturb sig => sp.protectedAnimal && !sp.provenCaptive && sig
  | .nestsEggs => sp.protectedAnimal && !sp.provenCaptive
  | .breedingRestSites => sp.protectedAnimal && !sp.provenCaptive

/-- Source: DL 140/1999 [decreto] art. 11 n.º 5 (vigor 2013-11-13). The four conditions the hunting legislation must guarantee for annex D species. -/
def huntingLawConforms (noHarmToConservation reasonableUse compatibleWithObjectives avoidsBreedingSeason : Bool) : Bool :=
  noHarmToConservation && reasonableUse && compatibleWithObjectives && avoidsBreedingSeason

/-- Source: DL 140/1999 [decreto] art. 11 n.º 2, 6, 7, 8, 9 (vigor 2013-11-13). Commercial acts (exposure for sale, sale, offer, exchange, holding or transport for sale, purchase) with specimens
taken from the wild are prohibited, except: specimens legally obtained before the entry into force of DL 75/91 (as amended)
and DL 226/97; proven captive; A-II birds legally taken or acquired; A-III birds legally taken or acquired with the ICN
opinion (45 working days, silence favourable) and consultation of the Commission; annex D when hunting law permits; aquaculture
species when fishing law permits. -/
def commercialActProhibited (sp : Species) (takenFromWild legallyObtainedBeforeOldDecrees
    legallyTakenOrAcquired huntingPermitsAct fishingPermitsAct commissionConsulted : Bool)
    (icnOpinion : ParecerStatus) : Bool :=
  sp.protectedAnimal && takenFromWild && !legallyObtainedBeforeOldDecrees && !sp.provenCaptive
    && !(sp.annexA2 && legallyTakenOrAcquired)
    && !(sp.annexA3 && legallyTakenOrAcquired && commissionConsulted &&
          (icnOpinion == .favorable || icnOpinion == .deemedFavorable))
    && !(sp.annexD && huntingPermitsAct)
    && !(sp.aquaculture && fishingPermitsAct)

/-- Source: DL 140/1999 [decreto] art. 11 n.º 8, 9 (vigor 2013-11-13). Status of the A-III ICN opinion: 45 working days, silence is a favourable opinion. -/
def a3OpinionStatus (issued : Option (Bool × Nat)) (elapsedWorkdays : Nat) : ParecerStatus :=
  parecerStatus issued elapsedWorkdays

theorem captive_never_prohibited (sp : Species) (h : sp.provenCaptive = true) (p : Bool) (c : Conduct)
    (t l a b f k : Bool) (o : ParecerStatus) :
    prohibitedN1 sp p c = false ∧ commercialActProhibited sp t l a b f k o = false := by
  cases c <;> simp [prohibitedN1, commercialActProhibited, h]

/-- An annex A-III bird legally taken is NOT shielded by silence alone: the Commission must also have been consulted. -/
theorem a3_needs_commission (sp : Species) (h3 : sp.annexA3 = true) (hp : sp.protectedAnimal = true)
    (h2 : sp.annexA2 = false) (hd : sp.annexD = false) (haq : sp.aquaculture = false)
    (hc : sp.provenCaptive = false) :
    commercialActProhibited sp true false true false false false .deemedFavorable = true := by
  simp [commercialActProhibited, h3, hp, h2, hd, haq, hc]

/-! ## Art. 15 -/

/-- Source: DL 140/1999 [decreto] art. 15 n.º 1, 2, 3 (vigor 2013-11-13). Collecting specimens (alive or dead, parts, products, nests, eggs) of the protected species is prohibited, except annex D
species when hunting law permits, and except research or teaching collections whose purpose was proven to the ICNF, or proven captive specimens. -/
def collectingProhibited (coveredBy11or12 annexD huntingLawPermits researchOrTeaching purposeProven provenCaptive : Bool) : Bool :=
  coveredBy11or12 && !(annexD && huntingLawPermits) && !(researchOrTeaching && purposeProven) && !provenCaptive

/-- Source: DL 140/1999 [decreto] art. 15 n.º 4 (vigor 2013-11-13). Last day for existing collection holders to notify the ICN: 180 days from the entry into force of the diploma (a parameter). -/
def collectionNoticeDeadline (entryIntoForce : Date) : Date := reportDeadline entryIntoForce 180

/-- Source: DL 140/1999 [decreto] art. 15 n.º 4 (vigor 2013-11-13). A notice is in time iff given by the deadline. -/
def collectionNoticeInTime (entryIntoForce notice : Date) : Bool :=
  decide (notice ≤ collectionNoticeDeadline entryIntoForce)

theorem unproven_research_collection_prohibited :
    collectingProhibited true false false true false false = true := by decide

/-! ## Art. 18 -/

/-- Source: DL 140/1999 [decreto] art. 18 n.º 2 (vigor 2005-02-25). Until the portaria of n.º 1 is in force, ringing is lawful only by a natural person holding prior ICN authorisation. -/
def ringingAllowed (naturalPerson hasAuthorisation : Bool) : Bool := naturalPerson && hasAuthorisation

/-- Source: DL 140/1999 [decreto] art. 18 n.º 3 (vigor 2005-02-25). The request must contain all five elements: personal identification, species, place, technical grounds, past experience. -/
def ringingRequestComplete (identification species place grounds experience : Bool) : Bool :=
  identification && species && place && grounds && experience

/-- Source: DL 140/1999 [decreto] art. 18 n.º 4 (vigor 2005-02-25). A credential's validity must not exceed one year from issue. -/
def credentialValidityOk (issued validUntil : Date) : Bool := decide (validUntil ≤ addYears issued 1)

/-- Outcome of an authorisation request. -/
inductive AuthStatus where
  | pending
  | granted
  | refused
  | deemedRefused
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 18 n.º 5, 6 (vigor 2005-02-25). Ringing authorisation: due
within 45 working days; when not granted in that term the request is deemed refused. A decision of a
later day does not count yet. -/
def ringingAuthStatus (decision : Option Bool) (decisionWorkday : Nat) (elapsedWorkdays : Nat) :
    AuthStatus :=
  let silence := if parecerTermWorkdays < elapsedWorkdays then .deemedRefused else .pending
  match decision with
  | some g =>
      if decisionWorkday ≤ parecerTermWorkdays ∧ decisionWorkday ≤ elapsedWorkdays then
        (if g then .granted else .refused)
      else silence
  | none => silence

/-- Granted on the 10th working day, seen on the 5th and on the 10th; granted on the 50th, seen on
the 10th and on the 46th. -/
example : ringingAuthStatus (some true) 10 5 = .pending ∧
    ringingAuthStatus (some true) 10 10 = .granted ∧
    ringingAuthStatus (some true) 50 10 = .pending ∧
    ringingAuthStatus (some true) 50 46 = .deemedRefused := by decide

/-- Source: DL 140/1999 [decreto] art. 18 n.º 8 (vigor 2005-02-25). The ringing report is due within 30 days of the end of the credential's validity. -/
def ringingReportDeadline (validUntil : Date) : Date := reportDeadline validUntil 30

/-- A credential valid until 12 September 2025: the 30 days end on Sunday, 12 October. -/
example : ringingReportDeadline ⟨2025, 9, 12⟩ = ⟨2025, 10, 13⟩ := by decide +kernel

/-- Source: DL 140/1999 [decreto] art. 18 n.º 8, 9 (vigor 2005-02-25). A new credential requires that the report for the previous one was delivered (n.º 9); the report is in time by the n.º 8 deadline. -/
def newCredentialAllowed (reportDelivered : Bool) : Bool := reportDelivered

/-- Source: DL 140/1999 [decreto] art. 18 n.º 8 (vigor 2005-02-25). The report is timely iff delivered by the deadline. -/
def ringingReportInTime (validUntil delivered : Date) : Bool := decide (delivered ≤ ringingReportDeadline validUntil)

/-- Source: DL 140/1999 [decreto] art. 18 n.º 10 (vigor 2005-02-25). Only the ICN may supply metal rings, except those for annex D birds resulting from captive breeding. -/
def mayBeSuppliedByOthers (annexDBird capturBred : Bool) : Bool := annexDBird && capturBred

/-- Source: DL 140/1999 [decreto] art. 18 n.º 11 (vigor 2005-02-25). A metal ring must carry an individual number and mention the competent ICN service. -/
def ringValid (hasIndividualNumber mentionsIcnService : Bool) : Bool := hasIndividualNumber && mentionsIcnService

theorem legal_person_cannot_ring (a : Bool) : ringingAllowed false a = false := by simp [ringingAllowed]

/-- Silence means opposite things in art. 9 (approval) and art. 18/20 (refusal) after the same 45 working days. -/
theorem silence_effects_differ :
    art9OpinionStatus none 46 0 = .deemedFavorable ∧ ringingAuthStatus none 0 46 = .deemedRefused := by decide

/-! ## Art. 20 -/

/-- Purposes of art. 20 n.º 1 a)-i). -/
inductive Purpose where
  | protectFloraFauna | preventSeriousDamage | publicHealthSafety | beneficialForEnvironment
  | researchEducation | repopulation | breeding | taxidermy | judiciousExploitationOfBirds
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 20 n.º 1 (vigor 2005-02-25). A licence may be granted only if there is no satisfactory alternative, the populations stay at a favourable conservation status,
and the act pursues one of the listed purposes. The act must be one prohibited by arts. 11, 12, 19 or the means of art. 13 a), b). -/
def licensable (coveredProhibition noSatisfactoryAlternative favourableStatusKept : Bool)
    (purposes : List Purpose) : Bool :=
  coveredProhibition && noSatisfactoryAlternative && favourableStatusKept && !purposes.isEmpty

/-- Source: DL 140/1999 [decreto] art. 20 n.º 2 (vigor 2005-02-25). The licence document must state purpose, species, duration (at most one year), parishes and municipalities, methods and means; the number of specimens
when possible (al. e)) and other limits as necessary (al. g)) are not blocking when impossible/unnecessary. -/
def licenceContentOk (purpose species durationStated areas methods : Bool) (issued validUntil : Date)
    (countPossible countStated : Bool) : Bool :=
  purpose && species && durationStated && decide (validUntil ≤ addYears issued 1) && areas && methods
    && (!countPossible || countStated)

/-- Source: DL 140/1999 [decreto] art. 20 n.º 4, 5 (vigor 2005-02-25). Licence request: 45 working days; no grant within the term is a deemed refusal. -/
def licenceAuthStatus (decision : Option Bool) (decisionWorkday elapsedWorkdays : Nat) : AuthStatus :=
  ringingAuthStatus decision decisionWorkday elapsedWorkdays

/-- Source: DL 140/1999 [decreto] art. 20 n.º 7 (vigor 2005-02-25). Report on specimens taken, nests/eggs removed, places and methods is due within 30 days of the end of the licence. -/
def licenceReportDeadline (licenceEnd : Date) : Date := reportDeadline licenceEnd 30

/-- Source: DL 140/1999 [decreto] art. 20 n.º 7, 8 (vigor 2005-02-25). Report delivered by the
deadline, and not before the licence ends: «Findo o período de duração das licenças». -/
def licenceReportInTime (licenceEnd delivered : Date) : Bool :=
  decide (licenceEnd ≤ delivered) && decide (delivered ≤ licenceReportDeadline licenceEnd)

/-- A licence that ends on 30 June 2026: a report of 29 June does not count. -/
example : licenceReportInTime ⟨2026, 6, 30⟩ ⟨2026, 6, 29⟩ = false ∧
    licenceReportInTime ⟨2026, 6, 30⟩ ⟨2026, 6, 30⟩ = true ∧
    licenceReportInTime ⟨2026, 6, 30⟩ ⟨2026, 7, 30⟩ = true := by decide +kernel

/-- Source: DL 140/1999 [decreto] art. 20 n.º 8 (vigor 2005-02-25). A new licence depends on delivery of the previous report. -/
def newLicenceAllowed (reportDelivered : Bool) : Bool := reportDelivered

theorem no_purpose_no_licence (a b c : Bool) : licensable a b c [] = false := by simp [licensable]

/-! ## Art. 24 -/

/-- Authority that handles contra-ordenações. -/
inductive Authority where
  | icn
  | ccdr
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 24 n.º 1, 2 (vigor 2005-02-25). ICN handles infractions located in the part of a Natura 2000 site/ZEC/ZPE that lies inside a protected area; the CCDR handles the rest
(Natura areas outside protected areas, and the remainder of the national territory). -/
def competentAuthority (inNaturaZone insideProtectedArea : Bool) : Authority :=
  if inNaturaZone && insideProtectedArea then .icn else .ccdr

/-- Revenue split of a fine. -/
structure FineSplit where
  state : Cents
  inspectingEntity : Cents
  processingEntity : Cents
  deriving DecidableEq, Repr

/-- Source: DL 140/1999 [decreto] art. 24 n.º 3 (vigor 2005-02-25). Revenue of the art. 22 fines: 60 % State, 20 % inspecting entity, 20 % processing entity (20 % shares rounded down, rest to the State). -/
def splitFine (total : Cents) : FineSplit :=
  { state := total - total * 20 / 100 - total * 20 / 100
    inspectingEntity := total * 20 / 100
    processingEntity := total * 20 / 100 }

theorem split_sums (t : Cents) :
    let s := splitFine t
    s.state + s.inspectingEntity + s.processingEntity = t := by
  simp [splitFine]

theorem split_state_at_least_60 (t : Int) : 60 * t ≤ 100 * (splitFine t).state := by
  show 60 * t ≤ 100 * (t - t * 20 / 100 - t * 20 / 100)
  have h1 : t * 20 / 100 * 100 ≤ t * 20 := Int.ediv_mul_le _ (by decide)
  omega

theorem split_exact_example : splitFine 10000 = ⟨6000, 2000, 2000⟩ := by decide

theorem everything_has_one_authority (z p : Bool) :
    competentAuthority z p = .icn ∨ competentAuthority z p = .ccdr := by
  unfold competentAuthority; split <;> simp

theorem protected_area_outside_natura_is_ccdr (p : Bool) : competentAuthority false p = .ccdr := by
  simp [competentAuthority]

/-! ## Art. 25 -/

/-- Source: DL 140/1999 [decreto] art. 25 n.º 2 (vigor 2005-02-25). After notification of the restoration order, the authority may carry out the work at the offender's cost if the obligation was not
fulfilled in the fixed term. -/
def mayRestoreAtOffendersCost (notified : Bool) (fixedDeadline today : Date) : Bool :=
  notified && decide (fixedDeadline < today)

/-- Source: DL 140/1999 [decreto] art. 25 n.º 3 (vigor 2005-02-25). Costs unpaid 20 working days
after the notification may be collected by tax enforcement. -/
def costsCollectibleByTaxEnforcement (costNotified today : Date) (paid : Bool) : Bool :=
  !paid && decide (workingDays costNotified 20 < today)

/-- Notified on Monday, 15 September 2025: the 20 working days end on 13 October. -/
example : costsCollectibleByTaxEnforcement ⟨2025, 9, 15⟩ ⟨2025, 10, 13⟩ false = false ∧
    costsCollectibleByTaxEnforcement ⟨2025, 9, 15⟩ ⟨2025, 10, 14⟩ false = true := by decide +kernel

/-- Source: DL 140/1999 [decreto] art. 25 n.º 3 (vigor 2005-02-25). The expense note is a sufficient enforceable title iff it states debtor's name and address, origin of debt, the amount in words and the date
from which default interest runs. -/
def expenseNoteIsTitle (name domicile origin amountInWords interestStart : Bool) : Bool :=
  name && domicile && origin && amountInWords && interestStart

theorem no_cost_recovery_when_paid (n t : Date) : costsCollectibleByTaxEnforcement n t true = false := by
  simp [costsCollectibleByTaxEnforcement]

end Law.Acts.DL_140_1999.P001
