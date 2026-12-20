import Law.Common
import Law.Prazos.Counting

/-!
# Lei 52/2018 (prevention and control of Legionella), batch 007

## Articles formalized
* [decreto] art. 2 — scope: the five heat-transfer equipment kinds of n.º 1 a) (only if they can generate
  aerosols), b) public therapeutic/recreational water systems, c) building water networks, d) sprinklers, fountains
  and other aerosol generators with water between 20 ºC and 45 ºC; aerosol = particles < 10 µm (n.º 2); exclusions
  of n.º 3 for c) and d) only (≥ 50 % residential, ≥ 50 % offices, unless in commercial common zones / retail units
  with sales area ≥ 2000 m²; not of public access); exclusions never apply to art. 10 (n.º 4).
* art. 5 — registration of n.º 1 a) equipment: 30 days from start of operation or alteration, 15 days after
  suspension / closure / re-entry, completeness (annex I) as an input.
* art. 6 — the Plan: risk analysis (5 aspects), 9 mandatory components, 3 record items, revision triggers,
  5-year minimum retention.
* art. 8 — audits of n.º 1 a) equipment every three years by an IPAC / EA-MLA accredited body.
* art. 9 — high-risk results: communication to the local health authority within 48 hours of detection, with the
  form and the analysis bulletin.
* art. 10 — cluster / surto (≥ 2 cases + linkage), the environmental investigation, sampling by USP technicians
  or (if insufficient) accredited labs, preliminary report within two weeks of the first notification, final
  report within 30 days of the conclusion.
* art. 18 — precautionary measures (trigger and six-month limit).
* art. 19 — classification of the offences (grave / leve under the RJCE), negligence, 15-day communication to DGS.
* art. 20 — subsidiary (and solidary) liability of administrators, presumption of insufficiency, group extension.
* art. 21 — accessory sanctions; b)–d) capped at two years from the final decision.
* art. 22 — split of the coimas 10 / 10 / 20 / 60 %, a quarter of the 20 % to DGS when it collaborates.
* art. 26 — transitional deadlines (platform 6 months after entry into force; existing equipment 6 months after
  the public announcement; Plan 3 months after the art. 7 n.º 1 despacho; first audit 6 months after the platform).
* art. 27 — regulation within 30 days of publication (2018-08-20, from the DB header).

Triaged: art. 17 (competence to instruct and decide; DGS technical collaboration).

## Modelling choices and readings
* Days are counted with `Date.addDays` from the trigger (start day excluded); months/years with
  `Law.Prazos.addMonths` (CC 279 c)); 48 hours are counted in hours from detection.
* Art. 2 n.º 1 d) "entre 20ºC e 45ºC" is read inclusively; temperatures are in tenths of ºC. Particle size is in
  nanometres (n.º 2: "inferior a 10 (mi)m" = `< 10000`).
* Art. 2 n.º 3 a)/b) "que disponham de uma área de venda igual ou superior a 2000 m2": reading A (adopted) attaches
  the threshold only to the retail units; reading B to all three places. They differ exactly for commercial common
  zones with sales area < 2000 m² (`excl_threshold_readings_differ`).
* Art. 19 amounts are not here: the article sends them to the RJCE (DL 9/2021), outside this batch; only the
  classification and the negligence/communication rules are encoded.
* Judgment elements (linkage of cases, "perigo para a saúde pública", imputability, "gravidade da conduta") are
  `Bool` inputs.

## Findings
* `leve_c_cites_platform_not_registration`: art. 19 n.º 2 c) punishes «o incumprimento dos prazos para o registo
  de equipamentos, nos termos dos n.os 2 e 3 do artigo 5.º e do n.º 2 do artigo 26.º». Art. 26 n.º 2 sets no
  registration deadline: it is the six-month deadline for the platform to enter into operation (an obligation of
  the administration). The registration deadline for existing equipment is art. 26 n.º 3, which is
  not cited: the reference is wrong. It does not follow that the late registration of existing
  equipment is outside the leve offence, since c) itself describes the conduct («prazos para o
  registo de equipamentos»).

## Notes (not findings)
* Art. 3 (outside the batch, read in this session) cites "auditorias nos termos do artigo 7.º" and "situação de risco
  nos termos do artigo 8.º", one article off (audits are art. 8, risk art. 9); art. 19 cites the right articles.
* Art. 26: the first audit (platform + 6 months) can fall before the registration deadline of existing equipment
  (announcement + 6 months) (`first_audit_before_registration_example`), and before the Plan exists if the art. 7
  despacho comes late, while art. 8 n.º 2 has the audit assess "o Plano em vigor". Coordination issue, not a rule
  conflict.
* Art. 2 n.º 3 a) and b) both apply to a building exactly 50 % residential and 50 % offices: harmless.
* Art. 21 n.º 3 (publicity under the RJCE) is a reference only.

## Left out
Content of annex I, the risk portaria of art. 9, RJCE amounts, the despacho of art. 7.
-/

namespace Law.Acts.Lei_52_2018.P007

open Law Law.Date

/-! ## Art. 2 — scope -/

inductive HeatKind | coolingTower | evapCondenser | industrialProcess | cogeneration | humidifier
  deriving DecidableEq, Repr

/-- The kind of installation, by alínea of art. 2 n.º 1. -/
inductive Kind
  | heat (k : HeatKind)     -- a)
  | publicWater             -- b)
  | buildingNetwork         -- c)
  | sprinkler               -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 52/2018 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Water aerosol: suspended particles from water
micro-droplets with size below 10 µm (size in nanometres). -/
def isAerosol (fromWaterDroplets : Bool) (sizeNm : Nat) : Bool := fromWaterDroplets && decide (sizeNm < 10000)

structure Installation where
  kind : Kind
  /-- can generate water aerosols (art. 2 n.º 2) -/
  aerosols : Bool
  /-- associated with HVAC or air-treatment units (n.º 1 a)) -/
  hvac : Bool
  /-- in a space of public access and use -/
  publicAccess : Bool
  /-- uses water for therapeutic or recreational purposes (n.º 1 b)) -/
  therapeuticOrRecreational : Bool
  /-- water temperature in tenths of ºC (n.º 1 d)) -/
  tempDeci : Int
  /-- share of the building's area used for housing / offices, in percent -/
  residentialPct : Nat
  officePct : Nat
  /-- installed in common zones of a conjunto comercial / grande superfície comercial -/
  commercialCommonZone : Bool
  /-- installed in an autonomous unit for retail trade -/
  retailUnit : Bool
  /-- sales area in m² -/
  salesArea : Nat

/-- Source: Lei 52/2018 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The alíneas of n.º 1, before exclusions. -/
def inN1 (i : Installation) : Bool :=
  match i.kind with
  | .heat _ => i.hvac && i.aerosols
  | .publicWater => i.publicAccess && i.therapeuticOrRecreational && i.aerosols
  | .buildingNetwork => true
  | .sprinkler => i.aerosols && decide (200 ≤ i.tempDeci) && decide (i.tempDeci ≤ 450)

/-- Reading A of the "2000 m2" qualifier: only retail units need the threshold. -/
def commercialExceptionA (i : Installation) : Bool :=
  i.commercialCommonZone || (i.retailUnit && decide (2000 ≤ i.salesArea))

/-- Reading B: the threshold qualifies every place listed. -/
def commercialExceptionB (i : Installation) : Bool :=
  (i.commercialCommonZone || i.retailUnit) && decide (2000 ≤ i.salesArea)

/-- Source: Lei 52/2018 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Exclusion of c) and d) networks/systems in
predominantly residential (a) or office (b) buildings (≥ 50 % of area) unless in commercial common zones or
retail units with ≥ 2000 m² sales area (reading A), or not of public access (c). -/
def excluded (i : Installation) : Bool :=
  match i.kind with
  | .buildingNetwork | .sprinkler =>
      (decide (50 ≤ i.residentialPct) && !commercialExceptionA i)
      || (decide (50 ≤ i.officePct) && !commercialExceptionA i)
      || !i.publicAccess
  | _ => false

/-- Source: Lei 52/2018 [decreto] art. 2 n.ºs 1, 3, 4 (vigor 1900-01-01). Whether the law applies, and for art. 10
(cluster/surto) the n.º 3 exclusions are disregarded (n.º 4). -/
def applies (i : Installation) (forArt10 : Bool) : Bool :=
  inN1 i && (forArt10 || !excluded i)

/-- The exclusions only ever touch alíneas c) and d). -/
theorem excluded_only_c_d (i : Installation) (h : excluded i = true) :
    i.kind = .buildingNetwork ∨ i.kind = .sprinkler := by
  unfold excluded at h; split at h <;> simp_all

/-- n.º 4: anything within n.º 1 is covered for art. 10, excluded or not. -/
theorem art10_ignores_exclusions (i : Installation) (h : inN1 i = true) : applies i true = true := by
  simp [applies, h]

/-- The two readings of the 2000 m² qualifier differ exactly on common commercial zones with a smaller area. -/
theorem excl_threshold_readings_differ (i : Installation) :
    commercialExceptionA i ≠ commercialExceptionB i ↔ i.commercialCommonZone = true ∧ i.salesArea < 2000 := by
  unfold commercialExceptionA commercialExceptionB
  cases i.commercialCommonZone <;> cases i.retailUnit <;> by_cases h : 2000 ≤ i.salesArea <;> simp [h] <;> omega

/-! ## Art. 5 — registration -/

/-- Source: Lei 52/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Registration within 30 days of start of operation
or alteration of the equipment. -/
def regDeadline (startOrAlteration : Date) : Date := startOrAlteration.addDays 30

/-- Source: Lei 52/2018 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Suspension, closure and re-entry into operation
registered within 15 days after the occurrence. -/
def eventDeadline (occurrence : Date) : Date := occurrence.addDays 15

/-- Source: Lei 52/2018 [decreto] art. 5 n.ºs 1, 2 (vigor 1900-01-01). Only n.º 1 a) equipment is registered; the
registration is compliant if made by the deadline with all annex-I information. -/
def regCompliant (k : Kind) (trigger : Date) (registered : Option Date) (annexIComplete : Bool) : Bool :=
  match k with
  | .heat _ =>
      match registered with
      | some d => decide (d ≤ regDeadline trigger) && annexIComplete
      | none => false
  | _ => true

/-! ## Art. 6 — the Plan -/

/-- Source: Lei 52/2018 [decreto] art. 6 n.º 3 a)–i) and n.º 4 a)–c) (vigor 1900-01-01). The Plan's components;
the risk analysis must cover the five aspects of n.º 2. -/
structure Plan where
  riskAnalysisAspects : Fin 5 → Bool   -- n.º 2 a)–e)
  inventory : Bool                     -- n.º 3 b)
  responsibilities : Bool              -- c)
  criticalPoints : Bool                -- d)
  maintenanceProgramme : Bool          -- e)
  cleaningProgramme : Bool             -- f)
  monitoringProgramme : Bool           -- g)
  healthSurveillance : Bool            -- h)
  recordDates : Bool                   -- n.º 4 a)
  recordSignature : Bool               -- n.º 4 b)
  recordAudits : Bool                  -- n.º 4 c)

/-- Source: Lei 52/2018 [decreto] art. 6 n.ºs 2, 3, 4 (vigor 1900-01-01). The Plan is complete iff every element is
present. -/
def Plan.complete (p : Plan) : Bool :=
  (List.finRange 5).all p.riskAnalysisAspects && p.inventory && p.responsibilities && p.criticalPoints
  && p.maintenanceProgramme && p.cleaningProgramme && p.monitoringProgramme && p.healthSurveillance
  && p.recordDates && p.recordSignature && p.recordAudits

/-- Source: Lei 52/2018 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Revision is due whenever the risk analysis
requires it, in particular on significant changes, ineffective measures, or new risk information. -/
def revisionDue (riskAnalysisRequires significantChange ineffective newInfo : Bool) : Bool :=
  riskAnalysisRequires || significantChange || ineffective || newInfo

/-- Source: Lei 52/2018 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Documents and records kept at least five
years: may be discarded only from this date on. -/
def retainUntil (recordDate : Date) : Date := Law.Prazos.addMonths recordDate 60

/-! ## Art. 8 — audits -/

/-- Source: Lei 52/2018 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Audits every three years, by a body accredited by
IPAC or by an EA-MLA signatory. -/
def nextAuditDue (lastAudit : Date) : Date := Law.Prazos.addMonths lastAudit 36

def auditValid (k : Kind) (accreditedIPAC accreditedEAMLA : Bool) : Bool :=
  match k with
  | .heat _ => accreditedIPAC || accreditedEAMLA
  | _ => true

/-! ## Art. 9 — risk procedure -/

/-- Source: Lei 52/2018 [decreto] art. 9 n.ºs 2, 3 (vigor 1900-01-01). In high risk, results and measures are
communicated to the local health authority within 48 hours of detection (hours), with the form and bulletin. -/
def riskCommCompliant (highRisk : Bool) (detectionH : Nat) (communicatedH : Option Nat)
    (formFilled bulletinAttached : Bool) : Bool :=
  if highRisk then
    match communicatedH with
    | some c => decide (c ≤ detectionH + 48) && formFilled && bulletinAttached
    | none => false
  else true

/-! ## Art. 10 — cluster / surto -/

/-- Source: Lei 52/2018 [decreto] art. 10 n.º 1 a), b) (vigor 2019-06-22). Cluster: ≥ 2 clinical cases apparently
linked in space with close onset dates; surto: ≥ 2 cases intimately linked in time and space. -/
def isCluster (cases : Nat) (linkedInSpace closeOnset : Bool) : Bool :=
  decide (2 ≤ cases) && linkedInSpace && closeOnset

def isSurto (cases : Nat) (linkedTimeAndSpace : Bool) : Bool := decide (2 ≤ cases) && linkedTimeAndSpace

/-- Source: Lei 52/2018 [decreto] art. 10 n.º 1 (vigor 2019-06-22). An environmental investigation is required in a
cluster or surto. -/
def investigationRequired (cases : Nat) (linkedInSpace closeOnset linkedTimeAndSpace : Bool) : Bool :=
  isCluster cases linkedInSpace closeOnset || isSurto cases linkedTimeAndSpace

/-- Source: Lei 52/2018 [decreto] art. 10 n.º 3 c) (vigor 2019-06-22). Who collects the samples. -/
inductive Sampler | uspTechnicians | accreditedLab deriving DecidableEq, Repr

def sampler (uspTechniciansInsufficient : Bool) : Sampler :=
  if uspTechniciansInsufficient then .accreditedLab else .uspTechnicians

/-- Source: Lei 52/2018 [decreto] art. 10 n.º 5 (vigor 2019-06-22). Preliminary report within two weeks of the
notification of the first cases. -/
def preliminaryReportDue (firstNotification : Date) : Date := firstNotification.addDays 14

/-- Source: Lei 52/2018 [decreto] art. 10 n.º 6 (vigor 2019-06-22). Final report within 30 days after the conclusion
of the investigation. -/
def finalReportDue (conclusion : Date) : Date := conclusion.addDays 30

/-- A single case is never a cluster nor a surto, whatever the linkage. -/
theorem single_case_no_investigation (a b c : Bool) (n : Nat) (h : n ≤ 1) :
    investigationRequired n a b c = false := by
  have : ¬ (2 ≤ n) := by omega
  simp [investigationRequired, isCluster, isSurto, this]

/-! ## Art. 18 — precautionary measures -/

inductive Measure | suspension | closure | seizure deriving DecidableEq, Repr

/-- Source: Lei 52/2018 [decreto] art. 18 (vigor 1900-01-01). Measures (suspension, closure, seizure by sealing)
may be ordered when needed for the instruction or on danger to public health / workplace / public-use safety,
for a period of six months: a measure ordered on `d` with end `e` is lawful iff triggered and `e ≤ d + 6 months`. -/
def measureLawful (neededForInstruction danger : Bool) (ordered endDate : Date) : Bool :=
  (neededForInstruction || danger) && decide (endDate ≤ Law.Prazos.addMonths ordered 6)

/-! ## Art. 19 — offences -/

inductive Breach
  | plan          -- n.º 1 a)
  | audits        -- n.º 1 b)
  | riskProcedure -- n.º 1 c)
  | noRegistration -- n.º 1 d)
  | clusterMeasures -- n.º 1 e)
  | maintenanceProgramme -- n.º 2 a)
  | incompleteRegistration -- n.º 2 b)
  | lateRegistration -- n.º 2 c)
  | recordsRetention -- n.º 2 d)
  deriving DecidableEq, Repr

inductive Grav | grave | leve deriving DecidableEq, Repr

/-- Source: Lei 52/2018 [decreto] art. 19 n.ºs 1, 2 (vigor 2021-07-28). RJCE class of each breach. -/
def classOf : Breach → Grav
  | .plan | .audits | .riskProcedure | .noRegistration | .clusterMeasures => .grave
  | _ => .leve

/-- Source: Lei 52/2018 [decreto] art. 19 n.ºs 3, 4 (vigor 2021-07-28). Negligence is punishable; convictions are
communicated to DGS within 15 days after the decision becomes final. -/
def negligencePunishable : Bool := true
def dgsCommunicationDue (finalDecision : Date) : Date := finalDecision.addDays 15

/-- Provisions relevant to art. 19 n.º 2 c). -/
inductive Prov | a5n2 | a5n3 | a26n2 | a26n3 deriving DecidableEq, Repr

inductive Addressee | operator | administration deriving DecidableEq, Repr

/-- Source: Lei 52/2018 [decreto] art. 26 n.ºs 2, 3 (vigor 1900-01-01); art. 5 n.ºs 2, 3 (vigor 1900-01-01). Who is
bound, and whether the provision sets a deadline for registering equipment. -/
def addressee : Prov → Addressee
  | .a26n2 => .administration
  | _ => .operator

def setsRegistrationDeadline : Prov → Bool
  | .a26n2 => false
  | _ => true

/-- Source: Lei 52/2018 [decreto] art. 19 n.º 2 c) (vigor 2021-07-28). The provisions whose registration deadlines
are cited, as written. -/
def leveCCites : List Prov := [.a5n2, .a5n3, .a26n2]

/-- FINDING: of the provisions cited by art. 19 n.º 2 c), art. 26 n.º 2 sets no registration deadline and binds the
administration; the operator's registration deadline for existing equipment (art. 26 n.º 3) is not cited. -/
theorem leve_c_cites_platform_not_registration :
    Prov.a26n2 ∈ leveCCites ∧ setsRegistrationDeadline .a26n2 = false ∧ addressee .a26n2 = .administration ∧
    Prov.a26n3 ∉ leveCCites ∧ setsRegistrationDeadline .a26n3 = true ∧ addressee .a26n3 = .operator := by
  decide

/-! ## Art. 20 — liability of administrators -/

/-- Source: Lei 52/2018 [decreto] art. 20 n.ºs 1, 3 (vigor 1900-01-01). Subsidiary liability of a (de facto)
administrator for a coima: a) facts during the mandate or before, if the insufficiency of assets is imputable
(presumed on insolvency or dissolution with closed liquidation); b) earlier facts whose final decision was notified
during the mandate, if non-payment is imputable. -/
def subsidiarilyLiable (factInOrBeforeMandate insufficiencyImputable insolventOrLiquidated : Bool)
    (decisionNotifiedInMandate nonPaymentImputable : Bool) : Bool :=
  (factInOrBeforeMandate && (insufficiencyImputable || insolventOrLiquidated))
  || (decisionNotifiedInMandate && nonPaymentImputable)

/-- Source: Lei 52/2018 [decreto] art. 20 n.ºs 2, 4 (vigor 1900-01-01). Joint (solidary) liability when several
persons caused the insufficiency; extension to the parent / dominant company. -/
def solidary (culpablePersons : Nat) : Bool := decide (2 ≤ culpablePersons)
def extendsToParent (groupOrDominance : Bool) : Bool := groupOrDominance

/-! ## Art. 21 — accessory sanctions -/

inductive Accessory | loss | interdiction | suspension | deprivation deriving DecidableEq, Repr

/-- Source: Lei 52/2018 [decreto] art. 21 n.º 2 (vigor 2021-07-28). Sanctions b)–d) last at most two years from the
final decision; a) (loss of objects) has no duration. -/
def maxEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  match s with
  | .loss => none
  | _ => some (Law.Prazos.addMonths finalDecision 24)

/-! ## Art. 22 — split of the coimas -/

/-- Source: Lei 52/2018 [decreto] art. 22 (vigor 1900-01-01). Shares in milli-percent: auto 10 %, platform 10 %,
instructing entity 20 % (a quarter of which goes to DGS if it collaborates), State 60 %. -/
structure Split where
  auto : Rate
  platform : Rate
  instructing : Rate
  dgs : Rate
  state : Rate

def split (dgsCollaborates : Bool) : Split :=
  if dgsCollaborates then ⟨10000, 10000, 15000, 5000, 60000⟩ else ⟨10000, 10000, 20000, 0, 60000⟩

theorem split_sums_100 (b : Bool) :
    let s := split b; s.auto + s.platform + s.instructing + s.dgs + s.state = 100000 := by
  cases b <;> decide

/-- DGS's share is exactly a quarter of the instructing entity's 20 %, taken out of it. -/
theorem dgs_quarter :
    4 * (split true).dgs = (split false).instructing ∧
    (split true).instructing + (split true).dgs = (split false).instructing := by decide

/-! ## Art. 26 — transitional deadlines -/

/-- Source: Lei 52/2018 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Platform in operation within six months of
entry into force. -/
def platformDue (entryIntoForce : Date) : Date := Law.Prazos.addMonths entryIntoForce 6

/-- Source: Lei 52/2018 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Existing equipment registered within six months
of the public announcement of the platform's operation. -/
def existingRegDue (announcement : Date) : Date := Law.Prazos.addMonths announcement 6

/-- Source: Lei 52/2018 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Plan within three months of the publication of
the despacho of art. 7 n.º 1. -/
def transitionalPlanDue (despacho : Date) : Date := Law.Prazos.addMonths despacho 3

/-- Source: Lei 52/2018 [decreto] art. 26 n.º 5 (vigor 1900-01-01). First audit of a) equipment within six months of
the platform entering into operation. -/
def firstAuditDue (platformStart : Date) : Date := Law.Prazos.addMonths platformStart 6

/-- With a two-month lag between platform start and announcement, the first audit falls due two months before the
existing equipment must even be registered. -/
theorem first_audit_before_registration_example :
    firstAuditDue ⟨2019, 1, 1⟩ < existingRegDue ⟨2019, 3, 1⟩ := by decide

/-! ## Art. 27 — regulation -/

/-- Source: Lei 52/2018 [decreto] art. 27 (vigor 1900-01-01). The Government regulates within 30 days of publication
(DR n.º 159/2018 of 2018-08-20). -/
def publication : Date := ⟨2018, 8, 20⟩
def regulationDue : Date := publication.addDays 30

end Law.Acts.Lei_52_2018.P007
