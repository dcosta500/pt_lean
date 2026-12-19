import Law.Common

/-!
# Varios batch 1843: DL 31/85 (seized vehicles), DL 178-A/2005 (intermediate conservatórias), DL 101/2009
# (non-professional use of plant-protection products), DL 49/2018 (Portuguese cooperation centres and project
# teams), DL 114-A/2024 (staff lists in the SG merger) and DR 26/2012 (teacher performance appraisal)

## Articles formalized
* DL 31/85 [corpo] art. 8 (reception exam by 2 technicians within 60 days of the information), art. 10-A
  (restitution grounds a)-c), request within 60 consecutive days of the occurrence), art. 13 (State contests within
  10 days; expert report within 15 days; the judicial claim does not block payment of the assessed amount nor
  delivery, subject to the art. 12 retention).
* DL 178-A/2005 [decreto] art. 22 (filing at a non-competent conservatória; presentation deadline measured there;
  forwarding within 24 hours when no conservatória is indicated; provisional certificate).
* DL 101/2009 [corpo] art. 2 b) (horta familiar: at most 500 m2), art. 4 (interior-plant line), art. 5 (garden and
  family-plot line: exclusions and packaging), art. 11 (accessory sanctions b)-d) at most two years from the final
  decision), art. 15 (entry into force 90 days after publication on 2009-05-11).
* DL 49/2018 [decreto] art. 7 (written contract, mandatory mentions, prior authorisation; 30 days to notify a change
  of the local law), art. 8 (recruitment: 10 days of publicity, cumulative requirements, age 18), art. 12 (insurance
  split 35 % / 65 %, worker share capped at the Portuguese general-regime contribution), anexo and anexo3 arts. 3-4
  (procurement threshold 50 000 EUR, fundo de maneio at most 5 000 EUR per month, coordinator acting as gestor).
* DL 114-A/2024 [corpo] art. 12 (nominal list notified and published within 20 days of entry into force).
* DR 26/2012 [corpo] art. 5 (appraisal cycles, half-period requirement, 180 days for fixed-term teachers, school
  that appraises), art. 20 (1-10 scale, conversion to qualitative mentions, 95 % lective-component condition),
  art. 21 (weights 60/20/20; external appraisal 70 % of the first dimension when classes are observed), art. 23
  (effects of each mention).

## Modelling choices and readings
* Deadlines are on day numbers (`Nat`), the trigger day not counted: on time when `act ≤ trigger + N`.
  DL 178-A/2005 art. 22 n.º 3 is in hours.
* DR 26/2012 scores are in hundredths (6,5 = 650). The art. 21 weighted sum is kept exact in "percent ×
  hundredths" (so 6,5 corresponds to 65 000). Percentile thresholds of art. 20 n.º 3 are inputs (the scores at the
  95th and 75th percentile of the universe fixed by despacho, n.ºs 4-5).
* DR 26/2012 art. 23 n.º 7 («ponderação de 50 % na classificação final prevista no artigo 21.º») is read as
  final = 50 % plan + 50 % art. 21 classification; the other half is not stated in the text.
* DL 49/2018 art. 12 n.º 3: the worker pays min(35 % of the premium, Portuguese contribution); Camões pays the rest
  (the text caps the worker share but does not say who bears the excess: reading). 35 % is floored to the cent.
* DL 49/2018 art. 8 n.º 1 a) «sem prejuízo do disposto na lei local»: a local minimum age, if any, replaces 18.
* DL 49/2018 anexo arts. 3 n.º 3 f) / 4 n.º 2 e): «superior a 50.000» goes through the gestor, «não exceda
  50.000» is done by the coordinator; together they cover every amount exactly once (`procurement_routes_partition`).
* DL 101/2009: hazard classifications, EPI need, endocrine-disruptor or candidate-for-substitution status are Bool
  inputs (they come from EU regulations not in the DB batch).
* DL 31/85 art. 13 n.º 5 «sem prejuízo do disposto no artigo 12.º»: art. 12 n.º 2 (read) gives the State a right of
  retention for the art. 11-12 credits; modelled as a Bool blocking delivery while unpaid.

## Findings
None.

## Notes (not findings)
* DL 31/85 art. 13 n.º 1 «apuramento indemnizatório a que se refere o n.º 3» means art. 11 n.º 3 (n.º 5 of the same
  article says so expressly); art. 13 n.º 3 is about expert evidence. Drafting slip, no change of rule.
* DL 101/2009 art. 5 n.º 2 a) exempts ready-to-apply products from the 1 l / 1 kg cap for gardens, art. 4 b) has no
  such exemption for interior plants (`garden_allows_large_ready_to_apply`): a deliberate difference.
* DR 26/2012 art. 20 n.º 3: every score gets exactly one mention, and the mention never falls when the score rises
  (`mention_monotone`); without 95 % of the lective component the best mention is Bom (`no_95_caps_at_bom`).
* DR 26/2012 art. 23 n.º 7 refers only to the Insuficiente plan of n.º 6; the Regular plan of n.º 5 gets no weight.
* DL 49/2018 anexo and anexo3 arts. 3-4 are identical texts (same DB act, two contexts); one definition cites both.

## Left out
Pure competence and composition rules (DGPE drafting the auto, the expert indicated by the Government member,
ASAE/RJCE in DL 101/2009 art. 12, the functional lists of gestor/coordenador without a decidable condition,
DL 114-A/2024 art. 9 selection criteria by unit). DL 178-A/2005 art. 21 only conditions its application on another
act's regulation. Triaged: DL 178-A/2005 art. 21, DL 101/2009 art. 12, DL 114-A/2024 art. 9.
-/

namespace Law.Acts.Varios.P1843

open Law

/-! ## DL 31/85 — seized vehicles -/

/-- Source: DL 31/1985 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Reception exam lawful: two specialist technicians,
within 60 days of the information given to the competent entity. -/
def receptionExamLawful (informed examDay technicians : Nat) : Bool :=
  technicians == 2 && examDay ≤ informed + 60

/-- Restitution grounds of art. 10-A n.º 1. -/
inductive RestitutionGround
  | illegalityDetected            -- a)
  | finalContraryCourtDecision    -- b) transitada em julgado, recurso contencioso
  | ownerDiedDuringRegularization -- c)
  deriving DecidableEq, Repr

/-- Source: DL 31/1985 [corpo] art. 10-A n.ºs 1-2 (vigor 1997-01-24). A vehicle declared abandoned or lost in favour
of the State may be restored when a ground applies and restitution is requested within 60 consecutive days after the
occurrence; for c) the request must come from the heirs and the death must fall within the customs-regularisation
period. -/
def restitutionAdmissible (g : RestitutionGround) (occurrence request : Nat)
    (requestedByHeirs deathWithinRegularizationPeriod : Bool) : Bool :=
  request ≤ occurrence + 60 &&
  match g with
  | .illegalityDetected => true
  | .finalContraryCourtDecision => true
  | .ownerDiedDuringRegularization => requestedByHeirs && deathWithinRegularizationPeriod

/-- Source: DL 31/1985 [corpo] art. 13 n.º 2 (vigor 2023-07-15). The State may contest the judicial-fixing claim
within 10 days. -/
def stateContestOnTime (notified contest : Nat) : Bool := contest ≤ notified + 10

/-- Source: DL 31/1985 [corpo] art. 13 n.º 3 (vigor 2023-07-15). Expert report (arbitramento, if ordered) presented
within at most 15 days. -/
def expertReportOnTime (ordered presented : Nat) : Bool := presented ≤ ordered + 15

/-- Source: DL 31/1985 [corpo] art. 13 n.º 5 (vigor 2023-07-15); DL 31/1985 [corpo] art. 12 n.º 2 (vigor 2023-07-15).
Delivery of the vehicle (and receipt of the assessed amount) after definitive restitution: a pending judicial claim
does not block it; only the State's retention for unpaid art. 11-12 credits does. -/
def deliveryAllowed (_judicialClaimPending retentionInvoked creditsUnpaid : Bool) : Bool :=
  !(retentionInvoked && creditsUnpaid)

theorem judicial_claim_never_blocks (r c : Bool) :
    deliveryAllowed true r c = deliveryAllowed false r c := rfl

/-! ## DL 178-A/2005 — intermediate conservatórias -/

/-- Source: DL 178-A/2005 [decreto] art. 22 n.ºs 1-2 (vigor 1900-01-01). A vehicle request may be lodged at a
conservatória do registo predial without competence for vehicle acts; the registration presentation deadline
(art. 42 n.º 1 RRA, a parameter) is judged at the intermediate conservatória. -/
def presentationTimely (lodgedAtIntermediate rraDeadline : Nat) (intermediateLacksCompetence : Bool) : Bool :=
  intermediateLacksCompetence && lodgedAtIntermediate ≤ rraDeadline

/-- Source: DL 178-A/2005 [decreto] art. 22 n.º 3 (vigor 1900-01-01). When the applicant did not indicate the
competent conservatória, the intermediate one forwards the papers within 24 hours (times in hours). -/
def forwardingOnTime (applicantIndicated : Bool) (receivedHour sentHour : Nat) : Bool :=
  applicantIndicated || sentHour ≤ receivedHour + 24

/-- Source: DL 178-A/2005 [decreto] art. 22 n.ºs 4-6 (vigor 1900-01-01). Duties of the intermediate conservatória:
collect and remit the fee, note the presentation with the destination, issue a provisional certificate. -/
def intermediateDutiesMet (feeCollectedAndRemitted presentationNoted provisionalCertificateIssued : Bool) : Bool :=
  feeCollectedAndRemitted && presentationNoted && provisionalCertificateIssued

/-! ## DL 101/2009 — non-professional plant-protection products -/

/-- Source: DL 101/2009 [corpo] art. 2 b) (vigor 2023-10-22). Horta familiar: outdoor space at or near the home, at
most 500 m2, run by the household for its own consumption. -/
def isHortaFamiliar (areaM2 : Nat) (atOrNearHome householdRun ownConsumption : Bool) : Bool :=
  areaM2 ≤ 500 && atOrNearHome && householdRun && ownConsumption

/-- A product as relevant to arts. 4-5 (classifications are external inputs). Volumes in ml, weights in g. -/
structure Product where
  toxClassExempt : Bool          -- isento de classificação toxicológica
  endocrineDisruptor : Bool
  candidateForSubstitution : Bool
  readyToApply : Bool
  noContactPackaging : Bool      -- art. 4 a), when a calda is needed
  liquid : Bool
  contentMl : Nat                -- volume (liquids) or weight in g (solids)
  mentionsNonProfessional : Bool
  mentionsInteriorLine : Bool
  mentionsGardenLine : Bool
  dangerWithBadPictogram : Bool  -- art. 5 n.º 1 a)
  listedHazardStatement : Bool   -- art. 5 n.º 1 b)
  needsEpiBeyondGloves : Bool    -- art. 5 n.º 1 c)
  bannedCoformulant : Bool       -- art. 5 n.º 1 d)
  attentionWithGhs02or07 : Bool  -- art. 5 n.º 2 b) trigger
  aerosolOrMonodose : Bool
  childLockAndTactile : Bool
  dosingSystem : Bool
  needsCalda : Bool

/-- Source: DL 101/2009 [corpo] art. 4 (vigor 2023-10-22). Authorised for non-professional use on interior plants:
toxicologically exempt, no endocrine disruptor or candidate for substitution, and cumulatively a)-c) (ready to apply
or no-contact packaging; at most 1 l / 1 kg; the two mentions). -/
def interiorAuthorized (p : Product) : Bool :=
  p.toxClassExempt && !p.endocrineDisruptor && !p.candidateForSubstitution &&
  (p.readyToApply || p.noContactPackaging) && p.contentMl ≤ 1000 &&
  p.mentionsNonProfessional && p.mentionsInteriorLine

/-- Source: DL 101/2009 [corpo] art. 5 n.ºs 1-2 (vigor 2023-10-22). Authorised for non-professional use in gardens and
family plots: none of the exclusions a)-e) of n.º 1, and the packaging conditions a)-d) of n.º 2 (1 l / 1 kg cap
except ready-to-apply; child lock + tactile mark for liquid ATENÇÃO/GHS02-07 products except aerosols and monodose;
dosing system when a calda is needed; mentions). -/
def gardenAuthorized (p : Product) : Bool :=
  !p.dangerWithBadPictogram && !p.listedHazardStatement && !p.needsEpiBeyondGloves &&
  !p.bannedCoformulant && !p.endocrineDisruptor && !p.candidateForSubstitution &&
  (p.readyToApply || p.contentMl ≤ 1000) &&
  (!(p.liquid && p.attentionWithGhs02or07) || p.aerosolOrMonodose || p.childLockAndTactile) &&
  (!p.needsCalda || p.dosingSystem) &&
  p.mentionsNonProfessional && p.mentionsGardenLine

/-- A ready-to-apply product above 1 l can be authorised for gardens, never for interior plants. -/
theorem garden_allows_large_ready_to_apply :
    ∃ p : Product, gardenAuthorized p = true ∧ interiorAuthorized p = false ∧ p.contentMl > 1000 :=
  ⟨{ toxClassExempt := true, endocrineDisruptor := false, candidateForSubstitution := false,
     readyToApply := true, noContactPackaging := true, liquid := true, contentMl := 5000,
     mentionsNonProfessional := true, mentionsInteriorLine := true, mentionsGardenLine := true,
     dangerWithBadPictogram := false, listedHazardStatement := false, needsEpiBeyondGloves := false,
     bannedCoformulant := false, attentionWithGhs02or07 := false, aerosolOrMonodose := false,
     childLockAndTactile := true, dosingSystem := true, needsCalda := false }, rfl, rfl, by decide⟩

/-- Interior authorisation always respects the 1 l / 1 kg cap. -/
theorem interior_cap (p : Product) (h : interiorAuthorized p = true) : p.contentMl ≤ 1000 := by
  simp [interiorAuthorized] at h
  omega

inductive AccessorySanction
  | lossOfObjects        -- a)
  | professionBan        -- b)
  | establishmentClosure -- c)
  | authorizationSuspension -- d)
  deriving DecidableEq, Repr

/-- Source: DL 101/2009 [corpo] art. 11 n.ºs 1-2 (vigor 1900-01-01). Accessory sanctions b)-d) last at most two years
(24 months) from the final conviction; loss of objects a) has no duration. Applied with a coima and according to
gravity and fault (judgment, input). -/
def accessorySanctionLawful (s : AccessorySanction) (months : Nat) (withCoima justifiedByGravityAndFault : Bool) :
    Bool :=
  withCoima && justifiedByGravityAndFault &&
  match s with
  | .lossOfObjects => true
  | _ => months ≤ 24

/-- Publication date of DL 101/2009 (DR n.º 90/2009, Série I, 2009-05-11, from the DB header). -/
def dl101_2009_publication : Date := ⟨2009, 5, 11⟩

/-- Source: DL 101/2009 [corpo] art. 15 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def dl101_2009_entryIntoForce : Date := dl101_2009_publication.addDays 90

theorem dl101_2009_in_force_date : dl101_2009_entryIntoForce = ⟨2009, 8, 9⟩ := by decide +kernel

/-! ## DL 49/2018 — Portuguese cooperation centres -/

/-- Mandatory mentions of art. 7 n.º 5 a)-k). -/
structure ContractMentions where
  (parties workplaceHours object pay holidaysAndBonuses socialProtection taxRegime duties
    incompatibilities startDates localLaw : Bool)

def ContractMentions.all (c : ContractMentions) : Bool :=
  c.parties && c.workplaceHours && c.object && c.pay && c.holidaysAndBonuses && c.socialProtection &&
  c.taxRegime && c.duties && c.incompatibilities && c.startDates && c.localLaw

/-- Source: DL 49/2018 [decreto] art. 7 n.ºs 4-5 (vigor 1900-01-01). A centre employment contract (or amendment) is
lawful when previously authorised by the Camões board, in writing, with every mention a)-k). -/
def centreContractLawful (priorAuthorization written : Bool) (m : ContractMentions) : Bool :=
  priorAuthorization && written && m.all

/-- Source: DL 49/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). A change in the local law identified in the
contract is notified in writing within 30 days of the day it takes effect. -/
def localLawChangeNotifiedOnTime (changeEffective notified : Nat) (inWriting : Bool) : Bool :=
  inWriting && notified ≤ changeEffective + 30

/-- Candidate for a centre post (art. 8 n.º 1). -/
structure Candidate where
  age : Nat
  qualificationsAndExperience : Bool
  fit : Bool
  barredFromFunctions : Bool
  portugueseAndLocalLanguage : Bool

/-- Source: DL 49/2018 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Local simplified competition, published for 10 days;
candidates must be 18 or older (or the local-law minimum, if any), qualified, fit, not barred, and master both
languages. -/
def recruitmentLawful (publicityDays : Nat) (localMinAge : Option Nat) (c : Candidate) : Bool :=
  publicityDays ≥ 10 && c.age ≥ localMinAge.getD 18 && c.qualificationsAndExperience && c.fit &&
  !c.barredFromFunctions && c.portugueseAndLocalLanguage

/-- Source: DL 49/2018 [decreto] art. 12 n.ºs 2-3 (vigor 1900-01-01). Worker share of the insurance premium (cents):
35 % (floored to the cent), capped at what the worker would pay in the Portuguese general regime. Only when the local
regime lacks the protection and insurance is possible. -/
def workerInsuranceShare (premium ptContribution : Cents) : Cents :=
  min (premium * 35 / 100) ptContribution

/-- Source: DL 49/2018 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Camões share: the rest of the premium (reading). -/
def camoesInsuranceShare (premium ptContribution : Cents) : Cents :=
  premium - workerInsuranceShare premium ptContribution

/-- The worker never pays more than 35 % nor more than the Portuguese contribution; Camões pays at least 65 %. -/
theorem insurance_shares (p c : Cents) :
    workerInsuranceShare p c ≤ c ∧ 100 * workerInsuranceShare p c ≤ 35 * p ∧
    65 * p ≤ 100 * camoesInsuranceShare p c := by
  unfold camoesInsuranceShare workerInsuranceShare
  unfold Cents at *
  refine ⟨Int.min_le_right _ _, ?_, ?_⟩ <;>
  · have h1 := Int.min_le_left (p * 35 / 100) c
    omega

inductive ProcurementRoute | coordinatorDirect | viaGestorAtExecutora
  deriving DecidableEq, Repr

/-- Source: DL 49/2018 [anexo] art. 3 n.º 3 f) (vigor 1900-01-01); DL 49/2018 [anexo] art. 4 n.º 2 e) (vigor
1900-01-01); DL 49/2018 [anexo3] art. 3 n.º 3 f) (vigor 1900-01-01); DL 49/2018 [anexo3] art. 4 n.º 2 e) (vigor
1900-01-01). Purchases up to 50 000 EUR are made by the coordinator without prior authorisation; above, the gestor
promotes the procedure at the executing entity (amounts in cents). -/
def procurementRoute (amount : Cents) : ProcurementRoute :=
  if amount ≤ 5000000 then .coordinatorDirect else .viaGestorAtExecutora

/-- Every amount falls in exactly one route, with the cut at 50 000 EUR. -/
theorem procurement_routes_partition (a : Cents) :
    (procurementRoute a = .coordinatorDirect ↔ a ≤ 5000000) ∧
    (procurementRoute a = .viaGestorAtExecutora ↔ 5000000 < a) := by
  unfold procurementRoute
  unfold Cents at *
  by_cases h : a ≤ 5000000
  · simp [h]
  · simp [h]
    omega

/-- Source: DL 49/2018 [anexo] art. 4 n.º 2 d) (vigor 1900-01-01); DL 49/2018 [anexo3] art. 4 n.º 2 d) (vigor
1900-01-01). Fundo de maneio of the local account: only when essential, at most 5 000 EUR per month (cents). -/
def fundoManeioLawful (essential : Bool) (monthly : Cents) : Bool :=
  essential && monthly ≤ 500000

/-- Source: DL 49/2018 [anexo] art. 4 n.º 2 k) (vigor 1900-01-01); DL 49/2018 [anexo3] art. 4 n.º 2 k) (vigor
1900-01-01). The coordinator exercises the gestor's functions when the team has no gestor post. -/
def coordinatorActsAsGestor (teamHasGestorPost : Bool) : Bool := !teamHasGestorPost

/-! ## DL 114-A/2024 — nominal staff list -/

/-- Source: DL 114-A/2024 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The approved nominal list is notified to each
worker and published on the SG website within 20 days of the entry into force of the decree-law (a parameter). -/
def nominalListOnTime (entryIntoForce notifiedAndPublished : Nat) : Bool :=
  notifiedAndPublished ≤ entryIntoForce + 20

/-! ## DR 26/2012 — teacher performance appraisal -/

/-- Source: DR 26/2012 [corpo] art. 5 n.ºs 2-3 (vigor 1900-01-01). A career teacher is appraised if effective
service covers at least half of the period (the escalão); otherwise he may request curricular weighting until the
end of the cycle. -/
def careerTeacherAppraised (servedDays periodDays : Nat) : Bool := 2 * servedDays ≥ periodDays

/-- Source: DR 26/2012 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Curricular-weighting request admissible. -/
def curricularWeightingAdmissible (servedDays periodDays requestDay cycleEnd : Nat) : Bool :=
  !careerTeacherAppraised servedDays periodDays && requestDay ≤ cycleEnd

/-- Source: DR 26/2012 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The appraisal of career teachers concludes at the end
of the school year before the one in which the cycle ends (school years indexed by number). -/
def appraisalConclusionYear (cycleEndSchoolYear : Nat) : Nat := cycleEndSchoolYear - 1

/-- Source: DR 26/2012 [corpo] art. 5 n.º 5 (vigor 1900-01-01). A fixed-term teacher's cycle requires at least 180
days of lective service actually given (possibly over several contracts, n.º 6). -/
def fixedTermCycleComplete (lectiveDaysPerContract : List Nat) : Bool :=
  lectiveDaysPerContract.foldl (· + ·) 0 ≥ 180

/-- Source: DR 26/2012 [corpo] art. 5 n.ºs 6-7 (vigor 1900-01-01). Appraising school when the 180 days come from
several contracts `(school, endDay)`: the one whose contract ends last; on a tie the teacher chooses among the
schools ending last (`none` if the choice is not one of them). -/
def appraisingSchool (contracts : List (Nat × Nat)) (teacherChoice : Nat) : Option Nat :=
  let last := contracts.foldl (fun m c => max m c.2) 0
  match contracts.filter (fun c => c.2 == last) with
  | [c] => some c.1
  | cs => if cs.any (fun c => c.1 == teacherChoice) then some teacherChoice else none

example : appraisingSchool [(1, 100), (2, 200)] 1 = some 2 := by decide
example : appraisingSchool [(1, 200), (2, 200)] 1 = some 1 := by decide

inductive Mention | insuficiente | regular | bom | muitoBom | excelente
  deriving DecidableEq, Repr

def Mention.rank : Mention → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3 | .excelente => 4

/-- Source: DR 26/2012 [corpo] art. 20 n.ºs 1, 3 and 6 (vigor 1900-01-01). Qualitative mention from the final score
(hundredths, scale 1-10): Excelente if ≥ 95th percentile score, ≥ 9 and classes observed; Muito Bom if ≥ 75th
percentile score and ≥ 8; Bom if ≥ 6,5; Regular if ≥ 5; else Insuficiente. MB and E also require 95 % of the
distributed lective component (n.º 6). -/
def mention (score p95 p75 : Nat) (classesObserved lective95 : Bool) : Mention :=
  if lective95 && score ≥ p95 && score ≥ 900 && classesObserved then .excelente
  else if lective95 && score ≥ p75 && score ≥ 800 then .muitoBom
  else if score ≥ 650 then .bom
  else if score ≥ 500 then .regular
  else .insuficiente

/-- A higher score never yields a lower mention (other inputs fixed). -/
theorem mention_monotone (s t p95 p75 : Nat) (o l : Bool) (h : s ≤ t) :
    (mention s p95 p75 o l).rank ≤ (mention t p95 p75 o l).rank := by
  unfold mention
  repeat' split
  all_goals simp_all [Mention.rank]
  all_goals omega

/-- Without 95 % of the lective component the best possible mention is Bom. -/
theorem no_95_caps_at_bom (s p95 p75 : Nat) (o : Bool) :
    (mention s p95 p75 o false).rank ≤ 2 := by
  unfold mention
  simp only [Bool.false_and, Bool.false_eq_true, if_false]
  repeat' split
  all_goals simp [Mention.rank]

/-- Excelente always comes with a score of at least 9; Muito Bom with at least 8. -/
theorem top_mentions_floor (s p95 p75 : Nat) (o l : Bool) :
    (mention s p95 p75 o l = .excelente → s ≥ 900) ∧ (mention s p95 p75 o l = .muitoBom → s ≥ 800) := by
  unfold mention
  constructor <;> intro h <;> repeat' (split at h)
  all_goals simp_all
  all_goals omega

/-- Source: DR 26/2012 [corpo] art. 21 n.ºs 1-3 (vigor 1900-01-01). Final classification as an exact weighted sum
(percent × hundredths): 60 % scientific-pedagogical, 20 % participation, 20 % training; with class observation the
first dimension is 70 % external, 30 % internal (so 42 % / 18 % of the total). -/
def finalWeighted (sciInternal sciExternal participation training : Nat) (classesObserved : Bool) : Nat :=
  (if classesObserved then 42 * sciExternal + 18 * sciInternal else 60 * sciInternal) +
  20 * participation + 20 * training

/-- The weighted sum is a true average: components within [1, 10] give a final within [1, 10]. -/
theorem final_within_scale (i e p t : Nat) (o : Bool)
    (hi : 100 ≤ i ∧ i ≤ 1000) (he : 100 ≤ e ∧ e ≤ 1000) (hp : 100 ≤ p ∧ p ≤ 1000) (ht : 100 ≤ t ∧ t ≤ 1000) :
    10000 ≤ finalWeighted i e p t o ∧ finalWeighted i e p t o ≤ 100000 := by
  unfold finalWeighted
  cases o <;> simp <;> omega

/-- Source: DR 26/2012 [corpo] art. 23 n.º 7 (vigor 1900-01-01). After an Insuficiente, the training plan weighs 50 %
in the art. 21 final classification (reading: half plan, half art. 21 result; both in the same units). -/
def finalWithTrainingPlan (art21Final planScore : Nat) : Nat := (art21Final + planScore) / 2

/-- How the cycle's time counts for progression (art. 23 n.ºs 4-6). -/
inductive TimeCount | counts | afterOneYearPlan | doesNotCount
  deriving DecidableEq, Repr

/-- Effects of a mention. -/
structure Effects where
  bonusMonths : Nat
  noVacancyNeeded : Bool
  time : TimeCount
  restartCycle : Bool
  definitiveAppointment : Bool

/-- Source: DR 26/2012 [corpo] art. 23 n.ºs 1-6 (vigor 1900-01-01). Excelente: 12 months' bonus; Muito Bom: 6 months;
either at the 4th or 6th escalão removes the vacancy requirement; ≥ Bom: time counts and a probationary appointment
becomes definitive; Regular: time counts only after a successful one-year plan; Insuficiente: time lost, cycle
restarts, one-year plan with observed classes. -/
def effects (m : Mention) (escalao : Nat) (probationary : Bool) : Effects :=
  let top := m == .excelente || m == .muitoBom
  { bonusMonths := match m with | .excelente => 12 | .muitoBom => 6 | _ => 0
    noVacancyNeeded := top && (escalao == 4 || escalao == 6)
    time := match m with
      | .insuficiente => .doesNotCount | .regular => .afterOneYearPlan | _ => .counts
    restartCycle := m == .insuficiente
    definitiveAppointment := probationary && m.rank ≥ 2 }

/-- The progression bonus never decreases with the mention. -/
theorem bonus_monotone (m n : Mention) (e : Nat) (p : Bool) (h : m.rank ≤ n.rank) :
    (effects m e p).bonusMonths ≤ (effects n e p).bonusMonths := by
  cases m <;> cases n <;> simp_all [effects, Mention.rank]

/-- Consequence of two consecutive Insuficiente mentions (art. 23 n.ºs 8-9). -/
inductive TwoInsufficientConsequence | inquiryOpened | barredFromCompetitions (schoolYears : Nat)
  deriving DecidableEq, Repr

/-- Source: DR 26/2012 [corpo] art. 23 n.ºs 8-9 (vigor 1900-01-01). Two consecutive Insuficiente: career teachers are
subject to an inquiry; fixed-term teachers cannot enter any recruitment competition for the next three school years. -/
def twoInsufficient (careerTeacher : Bool) : TwoInsufficientConsequence :=
  if careerTeacher then .inquiryOpened else .barredFromCompetitions 3

end Law.Acts.Varios.P1843
