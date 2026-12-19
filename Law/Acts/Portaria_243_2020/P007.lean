import Law.Common

/-!
# Portaria 243/2020 batch 007 — Xylella fastidiosa: surveys, demarcated zones (eradication and
containment), removal of plants, planting in infected zones and movement of specified plants

## Articles formalized (text read from `data/dre.sqlite3`)
* `[corpo] art. 4`: scope of the national survey on suspicion (n.º 2), the 400 m plant survey after a
  vector is found infected in an area of unknown occurrence (n.º 5), regional authorities (n.º 6).
* `[corpo] art. 5`: eradication demarcated zone on official molecular confirmation — infected zone
  radius ≥ 50 m, buffer ≥ 2,5 km (n.º 1), update on every new location (n.º 3), the 400 m
  higher-risk band of the buffer (n.º 6).
* `[corpo] art. 5-A`: switch to containment when eradication is concluded impossible (n.º 1),
  buffer ≥ 5 km (n.º 2), 50 m immediate sampling radius (n.º 5 a)), 2 km containment strip
  (n.º 5 b) i)), 400 m higher-risk band (n.º 5 d)).
* `[corpo] art. 6`: which plants must be removed (n.º 1 a)–e)), heritage derogation (n.º 5), DGAV
  deferral of sampling after two clean years (n.os 6–7), destruction site (n.º 2), partial
  destruction (n.º 3), treatment before removal (n.º 4).
* `[corpo] art. 7`: the three cases in which planting of specified plants in infected zones may be
  authorised; the 2 km containment strip (n.º 2).
* `[corpo] art. 9`, `art. 10`: cumulative conditions for movement out of the area / infected →
  buffer (protected sites, 80 % plan; never-infected species, 95 % plan); revocation (art. 9 n.º 2).
* `[corpo] art. 11`: cumulative conditions for movement inside the area (n.º 1), operator duties
  (n.º 2), six-month retention (n.º 3), passport indication (n.º 4), fairs and markets ban (n.º 5).
* `[corpo] art. 12`: movement in the EU of plants never grown in a demarcated area (n.º 1) and the
  first-movement derogation for the listed species (n.º 2).

## Modelling choices
* Distances in metres (`Nat`). A point of the demarcated area is located by its distance `d` to the
  nearest infected plant; the infected-zone radius `r` and buffer width `w` are chosen by DGAV and
  must respect the statutory minimums (art. 5 n.º 1, art. 5-A n.º 2). "pelo menos 400 m" / "num raio
  de 50 metros" are encoded as the minimum area that must be covered.
* The containment strip (art. 5-A n.º 5 b) i), art. 7 n.º 2) is the part of the infected zone within
  2 km of the infected/buffer border: `d ≤ r ∧ r ≤ d + 2000`. "fora da faixa" is `d + 2000 < r`.
* Judgement facts (DGAV conclusions, "épocas adequadas", "impacto inaceitável", adequate treatments,
  designations) are `Bool` inputs.
* Sampling plans are described by their confidence (whole %) and design prevalence (basis points).
  The sample-size theorems use the standard binomial reading (detection probability
  `1 − 0,99ⁿ` for `n` plants at 1 % prevalence); this reading is not in the text.
* "Antes da remoção" (art. 6 n.º 4) is read as "not later than the removal day" (`≤`).
* "seis meses" (art. 11 n.º 3) is calendar months; a day that does not exist in the target month
  compares as the end of that month (key comparison).

## Theorems
* `containment_valid_is_eradication_valid`, `eradication_min_cover`, `containment_min_cover`:
  the containment minimum buffer (5 km) is twice the eradication one (2,5 km); every point within
  2 550 m (5 050 m) of an infected plant is necessarily demarcated.
* `strip_swallows_small_infected_zone`, `art7c_unavailable_small_zone`: if the infected-zone radius
  is ≤ 2 km, the whole infected zone is containment strip, so art. 7 c) never authorises planting.
* `infected_always_removed`, `same_species_removed_unless_heritage`, `deferral_needs_clean_years`.
* `art7c_preference_irrelevant`: "preferencialmente" in art. 7 c) is not a condition.
* `min_sample_80`, `min_sample_95`, `plan95_implies_plan80`: under the binomial reading, a 1 %
  / 80 % plan needs 161 plants, a 1 % / 95 % plan 299.
* `passport_indication_total`: art. 11 n.º 4 gives an indication for every art. 11 movement.

## Findings
None.

## Notes (not findings)
* Art. 7 opens without "1 -" but has a "2 -"; art. 11 n.º 1 a) cites "alínea a) do n.º 1 do
  artigo 7.º", which can only mean art. 7 a) (insect-proof site) — read so.
* Art. 7 c): in containment the species / resistant-variety condition is only a preference, so any
  specified plant may be authorised outside the strip (formalized as stated).
* Art. 5 uses "zona demarcada" and art. 5-A "área demarcada" for the same object.
* Art. 4 n.os 1, 3, 4, art. 5 n.os 2, 4, 5, 7, 8 and art. 5-A n.os 3, 4, 6, 7 are organisational
  (competence, publication, monitoring duties) and are not encoded beyond the triggers above.
-/

namespace Law.Acts.Portaria_243_2020.P007

/-! ## Art. 4 — national survey -/

/-- Source: Portaria 243/2020 [corpo] art. 4 n.º 5 (vigor 2025-09-06). Minimum radius (m) of the plant survey after the bacterium is confirmed in a vector in an area of unknown occurrence. -/
def vectorSurveyRadius : Nat := 400

/-- Source: Portaria 243/2020 [corpo] art. 4 n.º 5 (vigor 2025-09-06). Whether a plant at distance `d` (m) from the infected vector must be covered by the survey "logo que possível". -/
def vectorTriggeredSurvey (confirmedInVector unknownOccurrenceArea : Bool) (d : Nat) : Bool :=
  confirmedInVector && unknownOccurrenceArea && decide (d ≤ vectorSurveyRadius)

/-- What the survey must cover. -/
structure SurveyScope where
  hostPlants : Bool
  otherSuspectSpecies : Bool
  vectors : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 4 n.º 2 (vigor 2025-09-06). On suspicion of infection the survey extends from host plants to every suspect species and to the vectors. -/
def requiredScope (suspicion : Bool) : SurveyScope :=
  if suspicion then ⟨true, true, true⟩ else ⟨true, false, false⟩

inductive Region | continent | azores | madeira
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 4 n.º 6 (vigor 2025-09-06). Territorially competent authorities for the n.º 1 survey (always under DGAV coordination). -/
def surveyAuthorities : Region → List String
  | .continent => ["DGAV", "ICNF"]
  | .azores => ["Direção Regional da Agricultura, Alimentação e Veterinária"]
  | .madeira => ["Direção Regional de Agricultura e Desenvolvimento Regional",
                 "Instituto das Florestas e Conservação da Natureza, IP-RAM"]

/-! ## Art. 5 and 5-A — demarcated zones -/

/-- Infected-zone radius and buffer width (m) fixed by the DGAV despacho. -/
structure ZoneParams where
  infectedRadius : Nat
  bufferWidth : Nat
  deriving DecidableEq, Repr

inductive Zone | infected | buffer | outside
  deriving DecidableEq, Repr

inductive Regime | eradication | containment
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 1 (vigor 2025-05-13). Minimum infected-zone radius (m) around a plant detected as infected. -/
def minInfectedRadius : Nat := 50

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 1 (vigor 2025-05-13). Minimum buffer width (m) of an eradication demarcated zone (2,5 km). -/
def minBufferEradication : Nat := 2500

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 2 (vigor 2025-05-13). Minimum buffer width (m) of a containment demarcated area (5 km); infected radius ≥ 50 m. -/
def minBufferContainment : Nat := 5000

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 1 (vigor 2025-05-13). An eradication zone respects the minimums (radius ≥ 50 m, buffer ≥ 2,5 km). -/
def eradicationValid (p : ZoneParams) : Prop :=
  minInfectedRadius ≤ p.infectedRadius ∧ minBufferEradication ≤ p.bufferWidth

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 2 (vigor 2025-05-13). A containment area respects the minimums (radius ≥ 50 m, buffer ≥ 5 km). -/
def containmentValid (p : ZoneParams) : Prop :=
  minInfectedRadius ≤ p.infectedRadius ∧ minBufferContainment ≤ p.bufferWidth

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 1 (vigor 2025-05-13). Zone of a point at distance `d` (m) from the nearest infected plant: infected zone, then buffer around it. -/
def classify (p : ZoneParams) (d : Nat) : Zone :=
  if d ≤ p.infectedRadius then .infected
  else if d ≤ p.infectedRadius + p.bufferWidth then .buffer
  else .outside

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 1 (vigor 2025-05-13). A zone must be defined "de imediato" on official confirmation of the bacterium in plants by molecular analysis. -/
def zoneMustBeDefined (officialConfirmation molecularAnalysis inPlants : Bool) : Bool :=
  officialConfirmation && molecularAnalysis && inPlants

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 3 (vigor 2025-05-13). The zone must be updated (with map and parish lists) whenever presence is confirmed at a new location. -/
def zoneMustBeUpdated (confirmedAtNewLocation : Bool) : Bool := confirmedAtNewLocation

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 1 (vigor 2025-05-13). Regime of an area: containment once DGAV concludes eradication is not possible, else eradication. -/
def regimeOf (eradicationImpossible : Bool) : Regime :=
  if eradicationImpossible then .containment else .eradication

/-- Source: Portaria 243/2020 [corpo] art. 5 n.º 6 (vigor 2025-05-13). Width (m) of the higher-risk band of the buffer next to the infected zone; same 400 m in art. 5-A n.º 5 d). -/
def highRiskBand : Nat := 400

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 5 d) (vigor 2025-05-13). A buffer point is in the higher-risk band if within 400 m of the infected zone (also art. 5 n.º 6). -/
def inHighRiskBand (p : ZoneParams) (d : Nat) : Bool :=
  classify p d == .buffer && decide (d ≤ p.infectedRadius + highRiskBand)

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 5 a) (vigor 2025-05-13). Immediate sampling radius (m) around infected plants in a containment area. -/
def containmentImmediateSamplingRadius : Nat := 50

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 5 a) (vigor 2025-05-13). A plant at distance `d` must be sampled at once if specified of an infected species or symptomatic/suspect. -/
def containmentImmediateSampling (d : Nat) (sameSpeciesAsDetected symptomaticOrSuspect : Bool) : Bool :=
  decide (d ≤ containmentImmediateSamplingRadius) && (sameSpeciesAsDetected || symptomaticOrSuspect)

/-- Source: Portaria 243/2020 [corpo] art. 7 n.º 2 (vigor 2025-05-13). Width (m) of the containment strip from the infected/buffer border (also art. 5-A n.º 5 b) i), "pelo menos"). -/
def containmentStrip : Nat := 2000

/-- Source: Portaria 243/2020 [corpo] art. 5-A n.º 5 b) i) (vigor 2025-05-13). A point of the infected zone lies in the containment strip if within 2 km of the infected/buffer border. -/
def inStrip (p : ZoneParams) (d : Nat) : Prop :=
  d ≤ p.infectedRadius ∧ p.infectedRadius ≤ d + containmentStrip

/-- Source: Portaria 243/2020 [corpo] art. 7 n.º 2 (vigor 2025-05-13). "fora da faixa de contenção": inside the infected zone, more than 2 km from its border. -/
def outsideStrip (p : ZoneParams) (d : Nat) : Prop := d + containmentStrip < p.infectedRadius

instance (p : ZoneParams) (d : Nat) : Decidable (outsideStrip p d) := by
  unfold outsideStrip; infer_instance

theorem containment_valid_is_eradication_valid (p : ZoneParams) :
    containmentValid p → eradicationValid p := by
  unfold containmentValid eradicationValid minBufferContainment minBufferEradication
  omega

/-- Every point within 2 550 m of an infected plant is inside any valid eradication zone. -/
theorem eradication_min_cover (p : ZoneParams) (d : Nat) (h : eradicationValid p)
    (hd : d ≤ minInfectedRadius + minBufferEradication) : classify p d ≠ .outside := by
  unfold eradicationValid minInfectedRadius minBufferEradication at *
  unfold classify
  split <;> (try split) <;> simp_all <;> omega

/-- Every point within 5 050 m of an infected plant is inside any valid containment area. -/
theorem containment_min_cover (p : ZoneParams) (d : Nat) (h : containmentValid p)
    (hd : d ≤ minInfectedRadius + minBufferContainment) : classify p d ≠ .outside := by
  unfold containmentValid minInfectedRadius minBufferContainment at *
  unfold classify
  split <;> (try split) <;> simp_all <;> omega

/-- If the infected radius is at most 2 km, the containment strip is the whole infected zone. -/
theorem strip_swallows_small_infected_zone (p : ZoneParams) (d : Nat)
    (hr : p.infectedRadius ≤ containmentStrip) (hd : d ≤ p.infectedRadius) : inStrip p d := by
  unfold inStrip containmentStrip at *; omega

/-! ## Art. 6 — removal and destruction in an eradication infected zone -/

/-- Facts about one plant in an eradication infected zone. -/
structure PlantFacts where
  knownInfected : Bool               -- n.º 1 a)
  symptomaticOrSuspect : Bool        -- n.º 1 b)
  sameSpeciesAsInfected : Bool       -- n.º 1 c)
  otherSpeciesInfectedInArea : Bool  -- n.º 1 d)
  specifiedSusceptible : Bool        -- n.º 1 e)
  sampledImmediately : Bool          -- n.º 1 e)
  dgavDeferredSampling : Bool        -- n.º 6 decision
  speciesCleanTwoYears : Bool        -- n.º 6: not detected infected in the area in the last two years
  heritageOrSpecialValue : Bool      -- n.º 5: designated historic / special value / protected
  annualTestNegative : Bool          -- n.º 5 a)
  vectorTreated : Bool               -- n.º 5 b)
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 6 (vigor 2025-05-13). DGAV deferral of immediate sampling is valid only for species not detected infected in the area in the last two years. -/
def validDeferral (f : PlantFacts) : Bool := f.dgavDeferredSampling && f.speciesCleanTwoYears

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 1 (vigor 2025-05-13). Plant falls under one of the removal categories a)–e) (e) subject to the n.º 6 deferral). -/
def removalCategory (f : PlantFacts) : Bool :=
  f.knownInfected || f.symptomaticOrSuspect || f.sameSpeciesAsInfected ||
  f.otherSpeciesInfectedInArea ||
  (f.specifiedSusceptible && !f.sameSpeciesAsInfected && !f.otherSpeciesInfectedInArea &&
    !f.sampledImmediately && !validDeferral f)

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 5 (vigor 2025-05-13). Heritage derogation: a non-infected plant of special value need not be removed if tested annually negative and treated against vectors. -/
def heritageDerogation (f : PlantFacts) : Bool :=
  !f.knownInfected && f.heritageOrSpecialValue && f.annualTestNegative && f.vectorTreated

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 1 (vigor 2025-05-13). The plant must be removed immediately (n.º 1, minus the n.º 5 derogation). -/
def mustRemove (f : PlantFacts) : Bool := removalCategory f && !heritageDerogation f

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 7 (vigor 2025-05-13). Plants whose sampling was deferred under n.º 6 must be surveyed annually. -/
def annualSurveyRequired (f : PlantFacts) : Bool := validDeferral f

inductive DestructionSite | onSite | designatedNearbyInInfectedZone | elsewhere
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 2 (vigor 2025-05-13). Destruction on site or at a designated nearby place in the infected zone; elsewhere only if transported closed/netted to the nearest such place. -/
def destructionSiteOk (s : DestructionSite) (closedOrNettedTransport shortestDistance : Bool) : Bool :=
  match s with
  | .onSite | .designatedNearbyInInfectedZone => true
  | .elsewhere => closedOrNettedTransport && shortestDistance

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 3 (vigor 2025-05-13). Destruction may be limited to branches and foliage iff wood is treated, roots removed/devitalised and the wood carries no leaves or branches. -/
def partialDestructionOk (woodTreated rootsRemovedOrDevitalised woodFreeOfLeavesAndBranches : Bool) : Bool :=
  woodTreated && rootsRemovedOrDevitalised && woodFreeOfLeavesAndBranches

/-- Source: Portaria 243/2020 [corpo] art. 6 n.º 4 (vigor 2025-05-13). Vector treatment must precede removal (read as not later than the removal day). -/
def treatmentOrderOk (treatment removal : Date) : Bool := treatment.toDays ≤ removal.toDays

theorem infected_always_removed (f : PlantFacts) (h : f.knownInfected = true) :
    mustRemove f = true := by
  simp [mustRemove, removalCategory, heritageDerogation, h]

/-- Same-species plants go whatever their health status, unless the heritage derogation holds. -/
theorem same_species_removed_unless_heritage (f : PlantFacts) (h : f.sameSpeciesAsInfected = true)
    (hh : heritageDerogation f = false) : mustRemove f = true := by
  simp [mustRemove, removalCategory, h, hh]

/-- A DGAV deferral without two clean years does not spare an unsampled specified plant. -/
theorem deferral_needs_clean_years (f : PlantFacts)
    (hs : f.specifiedSusceptible = true) (hc : f.sameSpeciesAsInfected = false)
    (ho : f.otherSpeciesInfectedInArea = false) (hn : f.sampledImmediately = false)
    (hy : f.speciesCleanTwoYears = false) (hh : heritageDerogation f = false) :
    mustRemove f = true := by
  simp [mustRemove, removalCategory, validDeferral, hs, hc, ho, hn, hy, hh]

/-! ## Art. 7 — planting in infected zones -/

/-- Source: Portaria 243/2020 [corpo] art. 7 (vigor 2025-05-13). Planting of specified susceptible plants in an infected zone may be authorised only in cases a), b) (eradication, ≥ 2 clean years, replanting) or c) (containment, outside the strip; the variety condition is only "preferencialmente"). -/
def plantingAuthorisable (reg : Regime) (p : ZoneParams) (d : Nat)
    (insectProofIndemneSite : Bool) (speciesCleanSurveyYears : Nat) (replantedInInfectedZone : Bool)
    (_preferredVarietyOrSpecies : Bool) : Bool :=
  insectProofIndemneSite ||
  (reg == .eradication && decide (2 ≤ speciesCleanSurveyYears) && replantedInInfectedZone) ||
  (reg == .containment && decide (outsideStrip p d))

/-- "preferencialmente" in art. 7 c) does not condition the authorisation. -/
theorem art7c_preference_irrelevant (p : ZoneParams) (d : Nat) (a : Bool) (y : Nat) (r : Bool) :
    plantingAuthorisable .containment p d a y r true = plantingAuthorisable .containment p d a y r false := rfl

/-- With an infected radius ≤ 2 km, only case a) (insect-proof site) can authorise planting in containment. -/
theorem art7c_unavailable_small_zone (p : ZoneParams) (d y : Nat) (r v : Bool)
    (hr : p.infectedRadius ≤ containmentStrip) :
    plantingAuthorisable .containment p d false y r v = false := by
  have : ¬ outsideStrip p d := by unfold outsideStrip containmentStrip at *; omega
  simp [plantingAuthorisable, this]

/-! ## Sampling plans (art. 9 f), 10 e), 12 n.º 2 b)) -/

/-- A sampling plan: confidence (whole %) of detecting a design prevalence (basis points). -/
structure SamplingPlan where
  confidencePct : Nat
  designPrevalenceBp : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 9 n.º 1 f) (vigor 2025-05-13). Plan capable of identifying 1 % infected plants with at least `c` % confidence (80 % here, 95 % in art. 10 e)). -/
def planMeets (c : Nat) (s : SamplingPlan) : Bool :=
  decide (c ≤ s.confidencePct) && decide (s.designPrevalenceBp ≤ 100)

/-- Binomial reading (not in the text): `n` plants detect 1 % prevalence with ≥ `c` % confidence iff `0,99ⁿ ≤ 1 − c/100`. -/
def binomialDetects (n c : Nat) : Prop := 99 ^ n * 100 ≤ (100 - c) * 100 ^ n

instance (n c : Nat) : Decidable (binomialDetects n c) := by unfold binomialDetects; infer_instance

theorem min_sample_80 : binomialDetects 161 80 ∧ ¬ binomialDetects 160 80 := by
  unfold binomialDetects; decide

set_option exponentiation.threshold 400 in
theorem min_sample_95 : binomialDetects 299 95 ∧ ¬ binomialDetects 298 95 := by
  unfold binomialDetects; decide

theorem plan95_implies_plan80 (s : SamplingPlan) : planMeets 95 s = true → planMeets 80 s = true := by
  simp [planMeets]; omega

/-! ## Art. 9 — movement from authorised protected sites -/

structure ProtectedSiteFacts where
  wholeCycleInProtectedSite : Bool
  monthsInProtectedSite : Nat
  inspectionsPerYear : Nat
  noBacteriumNorVectorsDuringGrowth : Bool
  vectorTreated : Bool
  closedTransport : Bool
  plan : SamplingPlan
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 9 n.º 1 (vigor 2025-05-13). Cumulative conditions a)–f) for movement out of the area or infected → buffer of plants from an authorised protected site. -/
def art9Authorisable (f : ProtectedSiteFacts) : Bool :=
  (f.wholeCycleInProtectedSite || decide (12 ≤ f.monthsInProtectedSite)) &&
  decide (2 ≤ f.inspectionsPerYear) && f.noBacteriumNorVectorsDuringGrowth && f.vectorTreated &&
  f.closedTransport && planMeets 80 f.plan

/-- Source: Portaria 243/2020 [corpo] art. 9 n.º 2 (vigor 2025-05-13). Detection of the bacterium or damage to the physical protection revokes the site and suspends movements. -/
def art9SiteRevoked (bacteriumDetected protectionDamaged : Bool) : Bool :=
  bacteriumDetected || protectionDamaged

/-! ## Art. 10 — movement of species never detected infected in the area -/

structure NeverInfectedFacts where
  registeredOperator : Bool
  surveyYearsSinceEstablishment : Nat
  neverDetectedInfected : Bool
  inCommissionDatabase : Bool
  vectorTreated : Bool
  lotPlan : SamplingPlan
  lotTreatedBeforeMovement : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 10 (vigor 2025-05-13). Cumulative conditions a)–f): registered operator, three years of official surveys never detecting infection, EC database, treatments, 95 % plan. -/
def art10Authorisable (f : NeverInfectedFacts) : Bool :=
  f.registeredOperator && decide (3 ≤ f.surveyYearsSinceEstablishment) && f.neverDetectedInfected &&
  f.inCommissionDatabase && f.vectorTreated && planMeets 95 f.lotPlan && f.lotTreatedBeforeMovement

/-! ## Art. 11 — movement inside the demarcated area -/

/-- Movement kinds by origin/destination zone: art. 9/10 (outward) or art. 11 (inward/internal). -/
inductive MoveRegime | outward | internal | notCovered
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 1 (vigor 2025-05-13). Within infected, within buffer and buffer → infected are art. 11; out of the area and infected → buffer are art. 9/10. -/
def moveRegime : Zone → Zone → MoveRegime
  | .infected, .infected | .buffer, .buffer | .buffer, .infected => .internal
  | .infected, .outside | .buffer, .outside | .infected, .buffer => .outward
  | .outside, _ => .notCovered

structure InternalMoveFacts where
  registeredOperator : Bool
  insectProofIndemneSite : Bool   -- art. 7 a), required for infected-zone sites
  annualOfficialTestingNegative : Bool
  vectorTreated : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 1 (vigor 2025-05-13). Cumulative conditions a)–c); in an infected zone the site must also meet art. 7 a). -/
def art11Authorisable (siteZone : Zone) (f : InternalMoveFacts) : Bool :=
  f.registeredOperator && (siteZone != .infected || f.insectProofIndemneSite) &&
  f.annualOfficialTestingNegative && f.vectorTreated

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 2 (vigor 2025-05-13). Duties (map displayed, written information, signed undertaking) of operators in the zone that produce under n.º 1 or sell plants from the free zone there. -/
def art11OperatorCompliant (producesUnderN1 receivesFromFreeZoneForSale mapDisplayed buyersInformed
    undertakingSigned : Bool) : Bool :=
  !(producesUnderN1 || receivesFromFreeZoneForSale) || (mapDisplayed && buyersInformed && undertakingSigned)

/-- `k` calendar months after `t` (day kept; may exceed the month length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.m - 1 + k
  ⟨t.y + i / 12, i % 12 + 1, t.d⟩

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 3 (vigor 2025-05-13). Sellers keep the undertakings at least six months: discarding is allowed only from `signed` + 6 months. -/
def mayDiscardUndertaking (signed today : Date) : Bool :=
  (addMonths signed 6).key ≤ today.key

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 4 (vigor 2025-05-13). Additional passport indication next to the traceability code. -/
def passportIndication : Zone → Zone → Option String
  | .infected, .infected => some "Zona infetada - XYLEFA"
  | .buffer, .buffer | .buffer, .infected => some "Zona-tampão - XYLEFA"
  | _, _ => none

/-- Source: Portaria 243/2020 [corpo] art. 11 n.º 5 (vigor 2025-05-13). In fairs and markets of the zone, sale of any specified plant for planting is prohibited. -/
def saleAllowedInZone (atFairOrMarket specifiedForPlanting : Bool) : Bool :=
  !(atFairOrMarket && specifiedForPlanting)

theorem passport_indication_total (a b : Zone) :
    moveRegime a b = .internal → (passportIndication a b).isSome = true := by
  cases a <;> cases b <;> simp [moveRegime, passportIndication]

theorem discard_example :
    mayDiscardUndertaking ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false ∧
    mayDiscardUndertaking ⟨2025, 8, 31⟩ ⟨2026, 3, 1⟩ = true := by decide

/-! ## Art. 12 — plants never grown in a demarcated area -/

inductive Species
  | coffea | lavandulaAngustifolia | lavandulaDentata | lavandulaIntermedia | lavandulaLatifolia
  | lavandulaStoechas | neriumOleander | oleaEuropaea | polygalaMyrtifolia | prunusDulcis
  | salviaRosmarinus | other
  deriving DecidableEq, Repr

/-- Source: Portaria 243/2020 [corpo] art. 12 n.º 2 (vigor 2025-05-13). Species subject to the stricter first-movement rule (plants for planting other than seeds). -/
def listedSpecies (s : Species) : Bool := s != .other

/-- Source: Portaria 243/2020 [corpo] art. 12 (vigor 2025-05-13). Plants never grown in a demarcated area: registered operator site with annual inspections and risk-based testing (n.º 1); for the listed species, first movement needs annual inspections and an 80 % / 1 % plan (n.º 2). -/
def art12MayMove (s : Species) (isSeed firstMovement : Bool)
    (registeredOperator annualInspections riskBasedTesting : Bool) (plan : SamplingPlan) : Bool :=
  if listedSpecies s && !isSeed && firstMovement then annualInspections && planMeets 80 plan
  else registeredOperator && annualInspections && riskBasedTesting

end Law.Acts.Portaria_243_2020.P007
