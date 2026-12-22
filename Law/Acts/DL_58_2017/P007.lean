import Law.Common
import Law.Prazos.Counting

/-!
# DL 58/2017 (ascensores e componentes de segurança para ascensores), batch 007

## Articles formalized
* 2 (âmbito): the three classes of lifts covered (n.º 1), safety components of annex III (n.º 2), the eleven
  exclusions of n.º 3 (speed ≤ 0,15 m/s, construction-site hoists, cableways, …) and the EU-specific-law carve-out
  of n.º 4 (`inScope`).
* 3 (definições): the definition of «ascensor» (b), with the 15º inclination threshold and the second limb
  (perfectly defined path) (`isAscensor`), and the closed list of «operadores económicos» (q).
* 8, 9 (deveres de instaladores e fabricantes): CE marking only after conformity has been demonstrated (c), the
  10-year retention period (d), the triggered duties to take corrective measures and to inform authorities (i/j,
  j/k).
* 10 (mandatários): duties that cannot be delegated (n.º 2) and the minimum content of a mandate (n.º 3).
* 11 (importadores): the placing-on-market condition (n.º 1, n.º 2 a)–b)), the 10-year retention period (n.º 2 j)).
* 14: the 10-year retention of supply-chain records, counted from receipt or from supply depending on the record.
* 21: the two-week standstill before a notified body may start (n.º 5), the IPQ reaction to an IPAC report (n.º 6),
  the reassignment of files (n.º 7) and the scope of the publicity duty of n.º 8.
* 26: the five-day period for IPQ to ask IPAC for the accreditation certificate (n.º 3) and the fallback channel
  (n.º 2).
* 32: corrective demand (n.º 3), provisional measures on failure within the deadline (n.º 8), communication to the
  Commission (n.ºs 6 and 9) and the three-month deemed-justified rule (n.º 12).

## Modelling choices
* Speed in mm/s (0,15 m/s = 150 mm/s); inclination in whole degrees.
* "10 anos" and "três meses" are counted with `Law.Prazos.addMonths` (CC-style corresponding day, clamped to the
  end of the month). "Duas semanas" (art. 21 n.º 5) and "cinco dias" (art. 26 n.º 3) are counted as calendar days
  with `Date.addDays`; the act says nothing about the counting regime and no other regime is applied here.
* Judgement facts ("motivos para crer", "apresentar um risco", "medidas corretivas adequadas") are `Bool` inputs.

## Notes (not findings)
* Art. 3 b): under the reading that motion along rigid guides is itself "um trajeto perfeitamente definido no
  espaço", the second limb absorbs the first and the 15º threshold is never decisive (`threshold_idle_reading_wide`);
  under the narrower reading (second limb only for unguided devices) it is decisive (`threshold_decisive_narrow`).
  The text does not settle it.
* Art. 14 n.º 2: an operator who both received and supplied a component runs two separate 10-year clocks;
  the later one governs the last record (`records_retention_order`).
* Art. 10 n.º 2 and n.º 3 do not overlap: the minimum mandate never contains a non-delegable duty
  (`minimum_mandate_valid`).

## Findings
* Art. 21 n.º 8 entrusts IPQ with publicising the harmonised standards «aplicáveis no âmbito da
  Diretiva n.º 2014/30/UE», whereas art. 1 says the decree transposes «a Diretiva n.º 2014/33/UE».
  The number is wrong: 2014/30/UE is the directive on electromagnetic compatibility, transposed by
  DL 31/2017 (art. 1). Only the wrong number is claimed. That the duty does not reach the standards
  on lifts is not claimed: n.º 8 applies «Para efeitos do presente decreto-lei», so the directive
  meant is the one of art. 1. `publicity_directive_ne_transposed` only shows that the two numbers
  differ. The presumption of conformity of art. 15 rests on JOUE publication, so it is unaffected.

## Left out
* Annexes I, III–XII (essential requirements, list of safety components, procedures) are not in this batch.
* The informational content of the duties in art. 8 e)–h), k)–l), art. 9 e)–i), l)–m), art. 11 n.º 2 c)–i), k)–l),
  and art. 32 n.ºs 10–11 (content of the information) is modelled only where it carries a condition or period.
-/

namespace Law.Acts.DL_58_2017.P007

open Law

/-! ## Art. 2 — scope -/

/-- What the lift is intended to carry (art. 2 n.º 1). -/
inductive Carriage | persons | personsAndGoods | goodsOnly
  deriving DecidableEq, Repr

/-- The exclusions of art. 2 n.º 3 b)–k) (a) is the speed test, kept numeric). -/
inductive Excluded
  | constructionSiteHoist | cableway | militaryOrPolice | workPlatform | mineShaft | theatre
  | inMeansOfTransport | machineAccessOnly | rackRailway | escalator
  deriving DecidableEq, Repr

structure Apparatus where
  /-- installed permanently in a building or construction (n.º 1) -/
  permanent : Bool
  carriage : Carriage
  /-- for goods-only lifts: carrier accessible without difficulty to persons (n.º 1 c)) -/
  carrierAccessible : Bool
  /-- for goods-only lifts: controls inside or within reach of a person inside (n.º 1 c)) -/
  controlsWithinReach : Bool
  /-- rated speed in mm/s -/
  speedMmS : Nat
  exclusion : Option Excluded
  /-- the risk in question is (wholly or partly) covered by specific EU law (n.º 4) -/
  riskUnderSpecificEU : Bool

/-- Source: DL 58/2017 [decreto] art. 2 n.º 3 a) (vigor 1900-01-01). Speed limit for exclusion: 0,15 m/s = 150 mm/s. -/
def speedExclusionMmS : Nat := 150

/-- Source: DL 58/2017 [decreto] art. 2 n.º 1 a)-c) (vigor 1900-01-01). The classes of permanently installed lifts
covered; goods-only lifts only if the carrier is accessible and has controls within reach. -/
def coveredClass (a : Apparatus) : Bool :=
  a.permanent &&
  match a.carriage with
  | .persons | .personsAndGoods => true
  | .goodsOnly => a.carrierAccessible && a.controlsWithinReach

/-- Source: DL 58/2017 [decreto] art. 2 n.º 3 a)-k) (vigor 1900-01-01). Apparatus excluded from the decree. -/
def excluded (a : Apparatus) : Bool :=
  decide (a.speedMmS ≤ speedExclusionMmS) || a.exclusion.isSome

/-- Source: DL 58/2017 [decreto] art. 2 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). The decree applies to the risk in
question iff the lift is of a covered class, not excluded, and the risk is not covered by specific EU law. -/
def inScope (a : Apparatus) : Bool :=
  coveredClass a && !excluded a && !a.riskUnderSpecificEU

/-- Source: DL 58/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Safety components are covered when listed in
annex III and intended for a lift referred to in n.º 1. -/
def componentInScope (listedAnnexIII forCoveredLift riskUnderSpecificEU : Bool) : Bool :=
  listedAnnexIII && forCoveredLift && !riskUnderSpecificEU

/-- The exclusions override the inclusion: any exclusion of n.º 3 takes the apparatus out of scope. -/
theorem excluded_out (a : Apparatus) (h : excluded a = true) : inScope a = false := by
  simp [inScope, h]

/-- Exactly 0,15 m/s is excluded ("igual ou inferior"); any faster lift of a covered class with no other
exclusion is in scope. -/
theorem speed_cliff (a : Apparatus) (hc : coveredClass a = true) (hx : a.exclusion = none)
    (he : a.riskUnderSpecificEU = false) : inScope a = true ↔ 150 < a.speedMmS := by
  simp [inScope, excluded, hc, hx, he, speedExclusionMmS]

/-- A goods-only lift whose controls are out of reach of a person in the carrier is never covered. -/
theorem goods_only_needs_controls (a : Apparatus) (hg : a.carriage = .goodsOnly)
    (h : a.controlsWithinReach = false) : inScope a = false := by
  simp [inScope, coveredClass, hg, h]

/-! ## Art. 3 — definitions -/

/-- Source: DL 58/2017 [decreto] art. 3 b) (vigor 1900-01-01). Inclination threshold of the first limb: > 15º. -/
def inclinationThresholdDeg : Nat := 15

structure Hoist where
  servesDefinedLevels : Bool
  hasCarrier : Bool
  rigidGuides : Bool
  inclinationDeg : Nat
  /-- moves along a perfectly defined path in space (second limb) -/
  definedPath : Bool

/-- Source: DL 58/2017 [decreto] art. 3 b) (vigor 1900-01-01). «Ascensor»: either a carrier on rigid guides
inclined more than 15º serving defined levels, or a hoist moving along a perfectly defined path, even without
rigid guides. -/
def isAscensor (h : Hoist) : Bool :=
  (h.servesDefinedLevels && h.hasCarrier && h.rigidGuides && decide (inclinationThresholdDeg < h.inclinationDeg))
  || h.definedPath

/-- Wide reading: guided motion is itself a perfectly defined path. -/
def wideReading (h : Hoist) : Prop := h.rigidGuides = true → h.definedPath = true

/-- Under the wide reading the 15º threshold never decides whether a guided hoist is an ascensor. -/
theorem threshold_idle_reading_wide (h : Hoist) (hw : wideReading h) (hg : h.rigidGuides = true) :
    isAscensor h = true := by
  simp [isAscensor, hw hg]

/-- Under the narrow reading (guided hoists do not use the second limb) the threshold is decisive. -/
theorem threshold_decisive_narrow :
    isAscensor ⟨true, true, true, 15, false⟩ = false ∧ isAscensor ⟨true, true, true, 16, false⟩ = true := by
  decide

inductive Role | installer | manufacturer | authorisedRep | importer | distributor | user | notifiedBody
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 3 q) (vigor 1900-01-01). «Operadores económicos»: installer, manufacturer,
authorised representative, importer and distributor. -/
def economicOperator : Role → Bool
  | .installer | .manufacturer | .authorisedRep | .importer | .distributor => true
  | _ => false

/-! ## Retention periods (arts. 8, 9, 10, 11, 14) -/

/-- Source: DL 58/2017 [decreto] art. 8 d) (vigor 1900-01-01). Installers keep the technical documentation,
EU declaration and approval decisions for 10 years from the placing on the market of the lift. -/
def installerRetentionYears : Nat := 10

/-- Source: DL 58/2017 [decreto] art. 9 d) (vigor 1900-01-01). Manufacturers keep the same documents for 10 years
from the placing on the market of the safety component. -/
def manufacturerRetentionYears : Nat := 10

/-- Source: DL 58/2017 [decreto] art. 11 n.º 2 j) (vigor 1900-01-01). Importers keep a copy of the EU declaration
and approval decisions for 10 years from the placing on the market of the component. -/
def importerRetentionYears : Nat := 10

/-- Source: DL 58/2017 [decreto] art. 10 n.º 3 a) (vigor 1900-01-01). The mandate must let the representative keep
the documents at the authority's disposal for 10 years from the placing on the market. -/
def mandateRetentionYears : Nat := 10

/-- End of a retention period of `years` counted from `start` (corresponding day, clamped). -/
def retentionEnd (start : Date) (years : Nat) : Date := Law.Prazos.addMonths start (12 * years)

/-- Source: DL 58/2017 [decreto] art. 8 d) (vigor 1900-01-01). Installer must still hold the documents on `d`. -/
def installerMustHold (placed d : Date) : Bool :=
  decide (placed ≤ d) && decide (d.toDays ≤ (retentionEnd placed installerRetentionYears).toDays)

/-- All four document-retention periods of arts. 8, 9, 10 and 11 coincide. -/
theorem retention_periods_aligned :
    installerRetentionYears = manufacturerRetentionYears ∧ manufacturerRetentionYears = importerRetentionYears ∧
    importerRetentionYears = mandateRetentionYears := by decide

/-- The record kinds of art. 14 n.º 1: who supplied the operator, and to whom it supplied. -/
inductive RecordKind | receivedFrom | suppliedTo
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Supply-chain records are kept for 10 years. -/
def recordRetentionYears : Nat := 10

/-- Source: DL 58/2017 [decreto] art. 14 n.º 2 a)-b) (vigor 1900-01-01). End of retention of a record: 10 years
from the date the component was supplied to the operator (a) or the date the operator supplied it (b). -/
def recordRetentionEnd (k : RecordKind) (receivedOn suppliedOn : Date) : Date :=
  match k with
  | .receivedFrom => retentionEnd receivedOn recordRetentionYears
  | .suppliedTo => retentionEnd suppliedOn recordRetentionYears

/-- Source: DL 58/2017 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Only economic operators are bound to identify,
on request of the market surveillance authority, their suppliers and customers. -/
def mustIdentifyChain (r : Role) (requested : Bool) : Bool := economicOperator r && requested

/-- The two clocks of art. 14 n.º 2: an operator that received a component and supplied it later must keep the
"supplied to" record at least as long as the "received from" record (same day of month in both). -/
theorem records_retention_order :
    (recordRetentionEnd .receivedFrom ⟨2020, 3, 10⟩ ⟨2021, 6, 10⟩).toDays
      < (recordRetentionEnd .suppliedTo ⟨2020, 3, 10⟩ ⟨2021, 6, 10⟩).toDays := by decide

/-! ## Arts. 8 and 9 — conditional duties -/

/-- Source: DL 58/2017 [decreto] art. 8 c) (vigor 1900-01-01); art. 9 c). The EU declaration and CE marking are made
only when conformity has previously been demonstrated by the conformity assessment of point b). -/
def mayAffixCE (assessmentDone conformityDemonstrated : Bool) : Bool :=
  assessmentDone && conformityDemonstrated

/-- Source: DL 58/2017 [decreto] art. 8 i)-j) (vigor 1900-01-01). Installer's triggered duties: corrective measures
when it considers or has reason to believe the lift is non-conforming; immediate information of the authorities
when the lift presents a risk. Returns (must take corrective measures, must inform authorities). -/
def installerTriggered (reasonToBelieveNonConforming presentsRisk : Bool) : Bool × Bool :=
  (reasonToBelieveNonConforming, presentsRisk)

/-- Source: DL 58/2017 [decreto] art. 9 j)-k) (vigor 1900-01-01). Manufacturer's triggered duties: corrective
measures (or withdrawal/recall when necessary) on reason to believe non-conformity; information of the
authorities when the component presents a risk. Returns (corrective, withdraw or recall, inform). -/
def manufacturerTriggered (reasonToBelieveNonConforming withdrawalNecessary presentsRisk : Bool) :
    Bool × Bool × Bool :=
  (reasonToBelieveNonConforming, reasonToBelieveNonConforming && withdrawalNecessary, presentsRisk)

theorem no_CE_without_assessment (c : Bool) : mayAffixCE false c = false := rfl

/-! ## Art. 10 — authorised representatives -/

inductive Duty
  | ensureDesignConformity   -- art. 8 a) / 9 a)
  | draftTechnicalDoc        -- art. 8 b) / 9 b), drafting
  | runAssessment            -- art. 8 b) / 9 b), procedure
  | keepDocuments            -- art. 8 d) / 9 d)
  | supplyInformation        -- art. 8 k) / 9 l)
  | cooperate                -- art. 8 l) / 9 m)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Duties that cannot be the object of a mandate:
art. 8 a)/9 a) and the drafting of the technical documentation under art. 8 b)/9 b). -/
def delegable : Duty → Bool
  | .ensureDesignConformity | .draftTechnicalDoc => false
  | _ => true

/-- Source: DL 58/2017 [decreto] art. 10 n.º 3 a)-c) (vigor 1900-01-01). Acts the mandate must at least allow. -/
def mandatoryInMandate : List Duty := [.keepDocuments, .supplyInformation, .cooperate]

/-- Source: DL 58/2017 [decreto] art. 10 n.ºs 1-3 (vigor 1900-01-01). A written mandate is valid iff it contains
the minimum acts of n.º 3 and no non-delegable duty of n.º 2. -/
def mandateValid (written : Bool) (acts : List Duty) : Bool :=
  written && mandatoryInMandate.all (acts.contains ·) && acts.all delegable

theorem minimum_mandate_valid : mandateValid true mandatoryInMandate = true := by decide

theorem drafting_kills_mandate (acts : List Duty) : mandateValid true (.draftTechnicalDoc :: acts) = false := by
  simp [mandateValid, delegable]

/-! ## Art. 11 — importers -/

structure ImportCheck where
  manufacturerAssessed : Bool    -- n.º 2 a) i)
  technicalDocDrafted : Bool     -- n.º 2 a) ii)
  ceAndDeclaration : Bool        -- n.º 2 a) iii)
  identificationOk : Bool        -- n.º 2 a) iv) (art. 9 g), h))
  conforming : Bool              -- n.º 1
  reasonToBelieveNonConforming : Bool  -- n.º 2 b)

/-- Source: DL 58/2017 [decreto] art. 11 n.º 1, n.º 2 a)-b) (vigor 1900-01-01). An importer may place a safety
component on the market only if it conforms, the four prior checks hold, and it has no reason to believe the
component is non-conforming. -/
def importerMayPlace (c : ImportCheck) : Bool :=
  c.conforming && c.manufacturerAssessed && c.technicalDocDrafted && c.ceAndDeclaration && c.identificationOk
  && !c.reasonToBelieveNonConforming

theorem suspicion_blocks (c : ImportCheck) (h : c.reasonToBelieveNonConforming = true) :
    importerMayPlace c = false := by simp [importerMayPlace, h]

/-! ## Art. 21 — notifying authority -/

/-- Source: DL 58/2017 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Standstill: two weeks after notification. -/
def standstillDays : Nat := 14

/-- Source: DL 58/2017 [decreto] art. 21 n.º 5 (vigor 1900-01-01). A body may start the notified activities on `d`
only if the two weeks following notification have passed without objection by the Commission or Member States. -/
def mayStartActivities (notified d : Date) (objectionRaised : Bool) : Bool :=
  !objectionRaised && decide ((notified.addDays standstillDays).toDays < d.toDays)

inductive NotifAction | restrict | suspend | withdraw
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 21 n.º 6 (vigor 1900-01-01). When IPAC reports that a notified body no longer
meets art. 22 or fails its obligations, IPQ must restrict, suspend or withdraw the notification (which one is left to
"consoante o caso") and inform the Commission and the other Member States. -/
def ipqMustAct (ipacReportedFailure : Bool) (choice : NotifAction) : Option NotifAction :=
  if ipacReportedFailure then some choice else none

/-- Source: DL 58/2017 [decreto] art. 21 n.º 7 (vigor 1900-01-01). Files must be reassigned to another notified body
on restriction, suspension, withdrawal or cessation of activity. -/
def mustReassignFiles (action : Option NotifAction) (ceased : Bool) : Bool := action.isSome || ceased

/-- Directives, by number (year, number). -/
structure Directive where
  year : Nat
  num : Nat
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 21 n.º 8 (vigor 1900-01-01). IPQ publicises the harmonised standards
applicable under Diretiva 2014/30/UE (as written). -/
def publicityDirective : Directive := ⟨2014, 30⟩

/-- Source: DL 58/2017 [decreto] art. 1 (vigor 1900-01-01). The decree transposes Diretiva 2014/33/UE. -/
def transposedDirective : Directive := ⟨2014, 33⟩

/-- Source: DL 58/2017 [decreto] art. 21 n.º 8 (vigor 1900-01-01). Whether the IPQ publicity duty covers the
harmonised standards applicable under directive `d`. -/
def publicityCovers (d : Directive) : Bool := d == publicityDirective

/-- Finding: the directive that art. 21 n.º 8 cites is not the one that the decree transposes (art.
1). Only the wrong number is claimed, not that the duty misses the standards on lifts. -/
theorem publicity_directive_ne_transposed : publicityCovers transposedDirective = false := by decide

/-! ## Art. 26 — application for notification -/

/-- Source: DL 58/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). IPQ asks IPAC for the accreditation certificate
within five days after submission of the form. -/
def ipqRequestDays : Nat := 5

/-- Source: DL 58/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Last day for the IPQ request (calendar days). -/
def ipqRequestDeadline (submitted : Date) : Date := submitted.addDays ipqRequestDays

/-- Source: DL 58/2017 [decreto] art. 26 n.ºs 1-2 (vigor 1900-01-01). The application goes through the Balcão do
Empreendedor form; another legal channel (e.g. the IPQ portal form) is admissible only when the platforms are
unavailable. -/
def channelAdmissible (viaBalcao platformsUnavailable : Bool) : Bool := viaBalcao || platformsUnavailable

/-! ## Art. 32 — national risk procedure -/

/-- Source: DL 58/2017 [decreto] art. 32 n.º 1 (vigor 1900-01-01). The authority must evaluate the lift or component
when it has sufficient grounds to consider that it presents a risk to health or safety of persons (or property). -/
def mustEvaluate (sufficientGroundsOfRisk : Bool) : Bool := sufficientGroundsOfRisk

/-- Who the corrective demand of art. 32 n.º 3 is addressed to. -/
inductive Product | lift | component
  deriving DecidableEq, Repr

/-- Source: DL 58/2017 [decreto] art. 32 n.º 3 a)-b) (vigor 1900-01-01). On non-compliance found in the evaluation,
corrective measures are demanded of the installer (lift) or of the economic operator concerned (component), within a
deadline set by the authority; withdrawal/recall is an option only for components. -/
def correctiveAddressee (p : Product) (operatorConcerned : Role) : Role :=
  match p with
  | .lift => .installer
  | .component => operatorConcerned

/-- For a lift the demand always goes to the installer, whoever else is in the chain. -/
theorem lift_demand_installer (r : Role) : correctiveAddressee .lift r = .installer := rfl

/-- Source: DL 58/2017 [decreto] art. 32 n.º 8 a)-b) (vigor 1900-01-01). Provisional measures (prohibit, restrict,
withdraw/recall) are due once non-compliance was found and the operator did not take adequate corrective measures
within the deadline set under n.º 3 (`deadline` set by the authority). -/
def provisionalMeasuresDue (nonCompliant correctedAdequately : Bool) (deadline today : Date) : Bool :=
  nonCompliant && !correctedAdequately && decide (deadline.toDays < today.toDays)

/-- Source: DL 58/2017 [decreto] art. 32 n.ºs 6 and 9 (vigor 1900-01-01). The Commission and other Member States are
informed of the evaluation when the non-compliance is not limited to national territory (n.º 6), and always and
immediately of provisional measures (n.º 9). -/
def mustInformCommission (notLimitedToNational provisionalTaken : Bool) : Bool :=
  notLimitedToNational || provisionalTaken

/-- Source: DL 58/2017 [decreto] art. 32 n.º 12 (vigor 1900-01-01). Objection window: three months from receipt of
the information of n.º 9. -/
def objectionMonths : Nat := 3

/-- Source: DL 58/2017 [decreto] art. 32 n.º 12 (vigor 1900-01-01). A provisional measure is deemed justified on
`d` if three months have run from receipt of the information with no objection by Member States or the Commission. -/
def deemedJustified (received d : Date) (objection : Bool) : Bool :=
  !objection && decide ((Law.Prazos.addMonths received objectionMonths).toDays ≤ d.toDays)

/-- No provisional measure before the authority's own deadline has expired. -/
theorem no_measures_within_deadline (n c : Bool) (dl t : Date) (h : t.toDays ≤ dl.toDays) :
    provisionalMeasuresDue n c dl t = false := by
  simp [provisionalMeasuresDue]; intro _ _; omega

/-- Any objection, at any time within the window, prevents the deemed justification. -/
theorem objection_blocks (r d : Date) : deemedJustified r d true = false := rfl

/-- Deemed justification is monotone in time. -/
theorem deemed_mono (r d d' : Date) (o : Bool) (h : d.toDays ≤ d'.toDays)
    (hj : deemedJustified r d o = true) : deemedJustified r d' o = true := by
  simp [deemedJustified] at *; exact ⟨hj.1, by omega⟩

end Law.Acts.DL_58_2017.P007
