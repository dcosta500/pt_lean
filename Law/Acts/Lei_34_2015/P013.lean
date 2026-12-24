import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 34/2015 batch 013 — Estatuto das Estradas da Rede Rodoviária Nacional:
transitional rule and entry into force (decreto arts. 4, 6) and the statute (anexo arts. 3, 9, 11,
15, 27, 29, 32, 42, 47, 54, 59, 60, 63, 64, 65)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[decreto] art. 6`: entry into force 90 days after publication (2015-04-27) = 2015-07-26.
* `[decreto] art. 4`: one-year deadline to request regularisation of irregular non-road
  infrastructure (n.os 1–2); access survey one year after the OE 2017 enters into force, at no
  administrative cost to owners (n.º 4); coima frame for not regularising an access within one year
  of notification (n.º 6).
* `[anexo] art. 3`: the two decidable definitions: «reincidente» (kk), conviction less than five
  years before) and «zona de respeito» (vv), 150 m beyond the non aedificandi zone).
* `[anexo] art. 9`: what counts as a variante (n.os 1, 6), the fate of the declassified stretch
  (n.os 2–3), 90-day deadline for the criteria proposal (n.º 5).
* `[anexo] art. 11`: 180-day proposal deadline, five-yearly revision, 30-day tacit approval
  (n.os 2–3); the conservation split for re-establishment bridges (n.º 5 a)–c)).
* `[anexo] art. 15`: ban on third-party ducts where a CTR exists or can be installed (n.º 2),
  administrator of the CTR (n.os 3–4), 20-day tacit approval of the CTR regulation (n.º 7).
* `[anexo] art. 27`: modes of acquisition, usucapião after 20 years from opening (n.º 1 d)),
  60-day registration request (n.º 2 a)), servitudes by law or by IMT-approved agreement (n.º 4).
* `[anexo] art. 29`: yearly cadastre information due by 31 March (n.º 2).
* `[anexo] art. 32`: the non aedificandi zone: interim 200 m / 650 m (n.º 2), definitive table
  (n.º 8), links to IP/IC nodes as EN (n.º 9), the stronger protection at crossings (n.º 10),
  5-year lapse with a single equal extension decided at least one year ahead (n.os 5–6).
* `[anexo] art. 42`: which act (licence / authorisation / binding opinion) a work needs by area
  of jurisdiction (n.os 1–2, art. 41 read from the DB), the 2000 m² exemptions (n.os 3–4).
* `[anexo] art. 47`: opinion for special transport requested at least 15 days ahead (n.º 2).
* `[anexo] art. 54`: 20-day voluntary payment, then execução fiscal (n.os 5–6).
* `[anexo] art. 59`: municipal licence; road-administration opinion within 10 working days, tacit
  positive opinion (n.os 1–3).
* `[anexo] art. 60`: advertising criteria, pedestrian zone of at least 1,5 m (n.º 6).
* `[anexo] art. 63`: payment by compensation (n.º 3), revision at most every five years (n.º 4),
  update by 1 April with the CPI change (n.º 5), exemption of n.º 7 and its exclusion in n.º 8.
* `[anexo] art. 64`: five-year moratorium on interventions after provisional reception, with the
  public-interest exception (n.os 4–5).
* `[anexo] art. 65`: substitution only after notification and non-compliance (n.os 3–4), first
  georeferenced cadastre six months after entry into force (n.º 8).

## Modelling choices and readings
* Distances are whole metres (pedestrian zone in centimetres); areas whole m².
* Day periods are calendar days via `Date.addDays` (the act gives no counting rule). Periods in
  years and months end on the corresponding day, or on the last day of the month when there is none
  (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`).
* The years of decreto art. 4 n.os 4 and 6 are periods for an act, so an end on a Sunday or holiday
  passes to the next working day (art. 279 e), `passaFim`). The year of n.º 1 ends on Tuesday, 26
  July 2016. The other periods in years do not pass: they are elapsed times, durations or how often
  something is revised.
* «Há menos de cinco anos» (art. 3 kk)) and the first five years of art. 64 n.º 4 end before the day
  that completes them, which for a start on 29 February can be 28 February. The other reading: that
  day still counts.
* The statute is approved "em anexo" to the law, so its entry into force is the law's
  (decreto art. 6). The DB `vigor` of the anexo articles is 1900-01-01; it is cited as shown.
* The OE 2017 entry-into-force date (decreto art. 4 n.º 4) is not in this batch: a parameter.
* Working days (art. 59 n.º 2) are an input count; no holiday calendar is modelled.
* Judgment facts ("interesse para a circulação", "manifesto e indiscutível interesse público",
  "possa influenciar ... a fluidez do tráfego", visibility-zone membership) are `Bool` inputs.
* «Reincidente» (art. 3 kk)): "há menos de cinco anos" is measured from the earlier conviction to
  the date of the new act.
* Art. 32 n.º 8: "X m para cada lado do eixo ... e nunca a menos de Y m da zona da estrada" is read
  as the union of the strip of half-width X around the axis and the band of Y m beyond the road
  zone (plus the visibility zone where the alínea mentions it).
* Art. 42 n.º 3: "construções integradas em operações de loteamento, bem como as infraestruturas
  de utilização coletiva com uma área de construção inferior a 2000 m2" admits two readings
  (threshold qualifying only the infrastructures, or both); both are encoded and
  `art42_n3_readings_differ` gives the exact cases where they differ.

## Notes (not findings)
* Art. 32 n.º 6 starts the 5-year count of pre-existing studies "à data da publicação deste"
  (2015-04-27), not at entry into force (2015-07-26): a study approved in between has its count
  start before its own constitution (`art32_n6_count_precedes_constitution`). A few weeks of
  difference; kept as a note.
* Art. 32 n.º 8 a) (autoestradas) lacks the "ou dentro da zona de servidão de visibilidade" clause
  that b)–d) carry; harmless, as other rules govern visibility zones.
* The definitive zone is not always inside the interim one: for a road zone wider than 180 m to
  each side of the axis, the 20 m band of n.º 8 a) reaches past 200 m (`definitive_within_interim`
  states the condition). Physically unrealistic; note only.
* Art. 63 n.º 8 excludes from the n.º 7 exemption fees that n.º 7 never covered (n.º 7 exempts only
  occupation/use fees): redundant (`art63_n8_redundant`). "variante homóloga" (n.º 5) is a slip for
  "variação homóloga"; a negative CPI change lowers fees (`art63_update_can_decrease`).
* Art. 64 n.º 4 makes the moratorium conditional on "Cumpridos os requisitos previstos nos n.os 2
  e 3": read literally, when the manager did not inform/coordinate, there is no moratorium at all
  (`art64_no_moratorium_without_coordination`). This is the plain sense (the protection is the
  reward for coordination), so it is not reported as a finding.
* Art. 42 n.º 4 lists "industrial, comercial, lúdicas e outras" activities but not "habitacional"
  (which n.º 2 b) lists); "e outras" plausibly covers it.
* The coima frames of decreto art. 4 n.º 6 overlap (1 000–2 500 €) (`art4_frames_overlap`).

## Findings
None.

## Left out
Purely organisational parts (art. 15 n.os 5, 6, 8; art. 29 n.os 1, 3; art. 42 n.os 7–9; art. 59
n.os 4–6; art. 64 n.os 1–3 beyond the moratorium trigger), and the remaining definitions of art. 3.
-/

namespace Law.Acts.Lei_34_2015.P013

open Law
open Law.Prazos (addMonths calendario ccOpen passaFim roll roll_ge)

/-! ## Date helpers -/

/-- `a` is on or before `b`. -/
def onOrBefore (a b : Date) : Bool := decide (a.toDays ≤ b.toDays)

/-- Generic tacit-approval outcome: an explicit decision taken within the period prevails;
otherwise the request is approved once `period` units have elapsed; before that, pending. -/
def tacitOutcome (period elapsed : Nat) (decisionInTime : Option Bool) : Option Bool :=
  match decisionInTime with
  | some v => some v
  | none => if period ≤ elapsed then some true else none

theorem tacitOutcome_silence_approves (p e : Nat) (h : p ≤ e) :
    tacitOutcome p e none = some true := by
  simp [tacitOutcome, h]

/-! ## Decreto art. 6 — entry into force -/

/-- Source: Lei 34/2015 [decreto] art. 6 (vigor 1900-01-01). Publication date (DR n.º 81/2015, 2015-04-27), start of the 90-day period. -/
def publication : Date := ⟨2015, 4, 27⟩

/-- Source: Lei 34/2015 [decreto] art. 6 (vigor 1900-01-01). The law (and the annexed statute) enters into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 7, 26⟩ := by decide +kernel

/-! ## Decreto art. 4 — transitional rule -/

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 2 (vigor 2017-01-01). A situation is irregular when, against the applicable law, it lacks the title for the private use. -/
def irregular (titleRequiredByLaw hasTitle : Bool) : Bool := titleRequiredByLaw && !hasTitle

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 1 (vigor 2017-01-01). Deadline to request regularisation: one year from the law's entry into force. -/
def regularisationRequestDeadline : Date := addMonths entryIntoForce 12

theorem regularisationRequestDeadline_eq : regularisationRequestDeadline = ⟨2016, 7, 26⟩ := by
  decide +kernel

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 1 (vigor 2017-01-01). Who must request regularisation (non-road infrastructure manager, irregular installation, statute road under the road administration's jurisdiction) and whether a request filed on `filed` is timely. -/
def regularisationRequestTimely (nonRoadManager onStatuteRoad underJurisdiction : Bool)
    (titleRequiredByLaw hasTitle : Bool) (filed : Date) : Option Bool :=
  if nonRoadManager && onStatuteRoad && underJurisdiction && irregular titleRequiredByLaw hasTitle
  then some (onOrBefore filed regularisationRequestDeadline)
  else none   -- no duty under n.º 1

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 4 (vigor 2017-01-01). Deadline of the access survey: one year from the entry into force of the OE 2017 (a parameter). -/
def accessSurveyDeadline (oe2017EntryIntoForce : Date) : Date :=
  passaFim (addMonths oe2017EntryIntoForce 12)

/-- In force on 1 January 2017, the year ends on a holiday, 1 January 2018. A budget in force on 29
February 2024 would give 28 February 2025. -/
example : [⟨2017, 1, 1⟩, ⟨2024, 2, 29⟩].map accessSurveyDeadline =
    [⟨2018, 1, 2⟩, ⟨2025, 2, 28⟩] := by
  decide +kernel

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 4 (vigor 2017-01-01). Administrative cost charged to the owner for regularising an access without title: none. -/
def accessRegularisationCostToOwner : Cents := 0

inductive Offender | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 6 (vigor 2017-01-01). Coima frame (min, max) in cents for not regularising an access: 500–2 500 € natural persons, 1 000–5 000 € legal persons. -/
def accessCoimaFrame : Offender → Cents × Cents
  | .singular => (50000, 250000)
  | .coletiva => (100000, 500000)

/-- Source: Lei 34/2015 [decreto] art. 4 n.º 6 (vigor 2017-01-01); DL 47344/1966 [anexo] art. 279
c) e e) (vigor 1900-01-01). The offence is committed when one year after notification has passed
without regularisation by then; an end on a Sunday or holiday passes to the next working day. -/
def accessOffence (notification : Date) (regularisedOn : Option Date) (today : Date) : Bool :=
  let dl := roll (ccOpen calendario) (addMonths notification 12).toDays
  decide (dl < today.toDays) &&
    match regularisedOn with
    | some r => decide (dl < r.toDays)
    | none => true

/-- Notified on 29 February 2024, the year ends on Friday, 28 February 2025. Notified on 31 August
2024, it ends on Sunday, 31 August 2025, and passes to 1 September. -/
example : accessOffence ⟨2024, 2, 29⟩ none ⟨2025, 3, 1⟩ = true ∧
    accessOffence ⟨2024, 8, 31⟩ (some ⟨2025, 9, 1⟩) ⟨2025, 9, 2⟩ = false ∧
    accessOffence ⟨2024, 8, 31⟩ none ⟨2025, 9, 2⟩ = true := by
  decide +kernel

theorem art4_frames_overlap :
    (accessCoimaFrame .coletiva).1 ≤ (accessCoimaFrame .singular).2 ∧
    (accessCoimaFrame .singular).1 < (accessCoimaFrame .coletiva).1 ∧
    (accessCoimaFrame .singular).2 < (accessCoimaFrame .coletiva).2 := by decide

/-- Regularising within the year always avoids the offence. -/
theorem art4_timely_regularisation_no_offence (n r t : Date)
    (h : r.toDays ≤ (addMonths n 12).toDays) : accessOffence n (some r) t = false := by
  have : r.toDays ≤ roll (ccOpen calendario) (addMonths n 12).toDays :=
    Nat.le_trans h (roll_ge _ _)
  simp [accessOffence]
  intro _; omega

/-! ## Anexo art. 3 — definitions with a decidable content -/

/-- Source: Lei 34/2015 [anexo] art. 3 kk) (vigor 1900-01-01). «Reincidente»: convicted of an infraction to the statute less than five years before the new act. -/
def reincidente (lastConviction : Option Date) (newAct : Date) : Bool :=
  match lastConviction with
  | some c =>
      decide (c.toDays ≤ newAct.toDays) && decide (newAct.toDays < (addMonths c 60).toDays)
  | none => false

/-- Convicted on 29 February 2024, the five years are complete on 28 February 2029. -/
example : reincidente (some ⟨2024, 2, 29⟩) ⟨2029, 2, 27⟩ = true ∧
    reincidente (some ⟨2024, 2, 29⟩) ⟨2029, 2, 28⟩ = false := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 3 vv) (vigor 1900-01-01). Width (m) of the zona de respeito beyond the outer limit of the non aedificandi zone. -/
def respectZoneWidth : Nat := 150

/-- Source: Lei 34/2015 [anexo] art. 3 vv) (vigor 1900-01-01). A point at `d` metres beyond the outer limit of the non aedificandi zone lies in the zona de respeito. -/
def inRespectZone (d : Nat) : Bool := 0 < d && d ≤ respectZoneWidth

/-! ## Anexo art. 9 — variantes -/

structure Intervention where
  /-- builds a new route replacing an existing stretch -/
  replacesStretch : Bool
  /-- mere rectification or reconstruction of the alignment -/
  rectificationOrReconstruction : Bool
  /-- changes the functional characteristics of the existing road -/
  changesFunctionalCharacteristics : Bool

/-- Source: Lei 34/2015 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Rectifications, reconstructions and interventions that do not change the functional characteristics are not variantes. -/
def isVariante (i : Intervention) : Bool :=
  i.replacesStretch && !i.rectificationOrReconstruction && i.changesFunctionalCharacteristics

/-- Source: Lei 34/2015 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Building a variante declassifies the replaced stretch. -/
def declassifiesStretch (i : Intervention) : Bool := isVariante i

inductive StretchFate | staysClassified | deliverToMunicipality | mayBeAlienated | keptByState
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 9 n.os 2-3 (vigor 1900-01-01). Fate of the replaced stretch: delivered to the municipality if it stays in road use (after the variante opens); may be alienated (option for neighbours) if of no interest for traffic. -/
def stretchFate (i : Intervention) (keepsRoadFunction variantOpen : Bool) : StretchFate :=
  if !declassifiesStretch i then .staysClassified
  else if keepsRoadFunction then (if variantOpen then .deliverToMunicipality else .keptByState)
  else .mayBeAlienated

/-- Source: Lei 34/2015 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Deadline for the road administration's proposal of urban-variante criteria: 90 days after the statute's entry into force. -/
def varianteCriteriaProposalDeadline : Date := entryIntoForce.addDays 90

theorem rectification_never_declassifies (i : Intervention)
    (h : i.rectificationOrReconstruction = true) : stretchFate i true true = .staysClassified := by
  simp [stretchFate, declassifiesStretch, isVariante, h]

/-! ## Anexo art. 11 — segmentation and conservation -/

/-- Source: Lei 34/2015 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Deadline for the segmentation proposal: 180 days after entry into force. -/
def segmentationProposalDeadline : Date := entryIntoForce.addDays 180

/-- Source: Lei 34/2015 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The segmentation is revised every five years. -/
def segmentationRevisionDue (approved : Date) : Date := addMonths approved 60

/-- Approved on 29 February 2024, the revision is due on 28 February 2029. -/
example : segmentationRevisionDue ⟨2024, 2, 29⟩ = ⟨2029, 2, 28⟩ := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The proposal is tacitly approved 30 days after its presentation to IMT. -/
def segmentationApproval (daysSincePresentation : Nat) (decisionInTime : Option Bool) :
    Option Bool := tacitOutcome 30 daysSincePresentation decisionInTime

/-- How the statute road crosses the re-established road. -/
inductive Crossing | statuteRoadBelow | statuteRoadAbove
  deriving DecidableEq, Repr

/-- Parts of the bridge (obra de arte) of a re-establishment. -/
inductive BridgePart
  | structure_       -- the obra de arte itself
  | deckEquipment    -- equipment carried on the bridge (pavement, joints, parapets, signs …)
  | equipmentBelow   -- equipment installed under the bridge
  deriving DecidableEq, Repr

inductive Party | statuteRoadManager | restoredRoadManager
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 11 n.º 5 a)-b) (vigor 1900-01-01). Who conserves each part of a re-establishment bridge. -/
def conservationResponsible : Crossing → BridgePart → Party
  -- a): statute road passes below; the deck carries the restored road
  | .statuteRoadBelow, .structure_ => .statuteRoadManager
  | .statuteRoadBelow, .deckEquipment => .restoredRoadManager
  | .statuteRoadBelow, .equipmentBelow => .statuteRoadManager  -- its own road (n.º 4)
  -- b): statute road passes above
  | .statuteRoadAbove, .structure_ => .statuteRoadManager
  | .statuteRoadAbove, .deckEquipment => .statuteRoadManager
  | .statuteRoadAbove, .equipmentBelow => .restoredRoadManager

/-- Source: Lei 34/2015 [anexo] art. 11 n.º 5 c) (vigor 1900-01-01). Any alteration of the bridge needs prior agreement of the manager of the restored road. -/
def bridgeAlterationAllowed (restoredManagerAgreed : Bool) : Bool := restoredManagerAgreed

/-- The structure is always the statute-road manager's; each manager conserves the equipment of
the road it carries. -/
theorem conservation_split :
    (∀ c, conservationResponsible c .structure_ = .statuteRoadManager) ∧
    conservationResponsible .statuteRoadBelow .deckEquipment = .restoredRoadManager ∧
    conservationResponsible .statuteRoadAbove .equipmentBelow = .restoredRoadManager := by
  refine ⟨?_, rfl, rfl⟩; intro c; cases c <;> rfl

/-! ## Anexo art. 15 — canal técnico rodoviário -/

/-- Source: Lei 34/2015 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Third parties may not use the road domain for other electronic-communications ducts whenever a CTR exists or can be installed. -/
def thirdPartyDuctAllowed (ctrExistsOrInstallable : Bool) : Bool := !ctrExistsOrInstallable

inductive CtrAdmin | roadAdministration | concessionaire
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 15 n.os 3-4 (vigor 1900-01-01). The road administration administers the CTR unless the concession contract assigns it to the concessionaire; for concession roads without such assignment, IMT may delegate it only with a favourable binding AMT opinion. -/
def ctrAdministrator (contractAssignsToConcessionaire delegatedByImt amtFavourable : Bool) :
    Option CtrAdmin :=
  if contractAssignsToConcessionaire then some .concessionaire
  else if delegatedByImt then (if amtFavourable then some .roadAdministration else none)
  else some .roadAdministration

/-- Source: Lei 34/2015 [anexo] art. 15 n.º 7 (vigor 1900-01-01). IMT must assess the CTR regulation within 20 days, or it is tacitly approved. -/
def ctrRegulationApproval (daysSincePresentation : Nat) (decisionInTime : Option Bool) :
    Option Bool := tacitOutcome 20 daysSincePresentation decisionInTime

/-! ## Anexo art. 27 — constitution of the road domain -/

inductive AcquisitionMode
  | affectation | utilityChange | dominialMutation | usucapion | purchase
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 27 n.º 1 d) (vigor 1900-01-01). Usucapião is available 20 years after the road opened to traffic. -/
def usucapionAvailable (opening today : Date) : Bool :=
  decide ((addMonths opening 240).toDays ≤ today.toDays)

/-- Opened on 29 February 2080, the twenty years are complete on 28 February 2100. -/
example : usucapionAvailable ⟨2080, 2, 29⟩ ⟨2100, 2, 28⟩ = true ∧
    usucapionAvailable ⟨2080, 2, 29⟩ ⟨2100, 2, 27⟩ = false := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Whether a mode of acquisition operates (usucapião needs the 20 years; the others their own conditions, here inputs). -/
def acquisitionOperates (m : AcquisitionMode) (opening today : Date) (otherConditionsMet : Bool) :
    Bool :=
  match m with
  | .usucapion => usucapionAvailable opening today
  | _ => otherConditionsMet

/-- Source: Lei 34/2015 [anexo] art. 27 n.º 2 a) (vigor 1900-01-01). Deadline to request registration of the affectation: 60 days from opening to traffic. -/
def registrationRequestDeadline (opening : Date) : Date := opening.addDays 60

inductive ServitudeSource | law | agreement
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 27 n.º 4 (vigor 1900-01-01). Road servitudes arise by law, or by agreement with the owner approved by IMT. -/
def servitudeConstituted : ServitudeSource → Bool → Bool
  | .law, _ => true
  | .agreement, imtApproved => imtApproved

/-! ## Anexo art. 29 — cadastre -/

/-- Source: Lei 34/2015 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Managers and the road administration send the cadastre information to IMT by 31 March of each year. -/
def cadastreInfoDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: Lei 34/2015 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Information sent on `d` is timely for that year. -/
def cadastreInfoTimely (d : Date) : Bool := decide (d ≤ cadastreInfoDeadline d.y)

/-! ## Anexo art. 32 — zona de servidão non aedificandi -/

/-- Road classes of art. 32 n.º 8 a)-d) (links to IP/IC nodes are EN, n.º 9). -/
inductive RoadClass | autoestrada | ip | ic | en
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 9 (vigor 1900-01-01). Links to IP and IC nodes are treated as EN. -/
def effectiveClass (c : RoadClass) (isNodeLinkOfIpIc : Bool) : RoadClass :=
  if isNodeLinkOfIpIc then .en else c

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 8 a)-d) (vigor 1900-01-01). Half-width (m) of the zone on each side of the axis. -/
def axisHalfWidth : RoadClass → Nat
  | .autoestrada => 50 | .ip => 50 | .ic => 35 | .en => 20

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 8 a)-d) (vigor 1900-01-01). Minimum distance (m) of the zone limit from the road zone. -/
def minFromRoadZone : RoadClass → Nat
  | .autoestrada => 20 | .ip => 20 | .ic => 15 | .en => 5

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 8 b)-d) (vigor 1900-01-01). Whether the alínea also includes the visibility servitude zone (absent for autoestradas). -/
def includesVisibilityZone : RoadClass → Bool
  | .autoestrada => false | _ => true

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 8 e) (vigor 1900-01-01). Radius (m) around the intersection of the axes at a node, whatever the classes. -/
def nodeRadius : Nat := 150

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Interim zone before the parcel plan: 200 m each side of the axis and 650 m around each node. -/
def interimHalfWidth : Nat := 200

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Interim radius (m) around each node. -/
def interimNodeRadius : Nat := 650

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 8 (vigor 1900-01-01). A point at `dAxis` m from the axis, with the road zone extending `zoneHalf` m from the axis, lies in the definitive non aedificandi zone. -/
def inDefinitiveZone (c : RoadClass) (zoneHalf dAxis : Nat) (inVisibilityZone : Bool) : Bool :=
  decide (dAxis ≤ axisHalfWidth c) || decide (dAxis ≤ zoneHalf + minFromRoadZone c) ||
    (includesVisibilityZone c && inVisibilityZone)

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Interim membership by distance from the axis. -/
def inInterimZone (dAxis : Nat) : Bool := decide (dAxis ≤ interimHalfWidth)

/-- Protection rank used by n.º 10 (higher = wider zone). -/
def protectionRank : RoadClass → Nat
  | .autoestrada => 3 | .ip => 2 | .ic => 1 | .en => 0

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 10 (vigor 1900-01-01). At crossings and junctions the zone of the road with the higher protection applies. -/
def crossingClass (a b : RoadClass) : RoadClass :=
  if protectionRank b ≤ protectionRank a then a else b

/-- The classes are nested: a higher rank never has a narrower zone. -/
theorem zone_monotone_in_rank : ∀ a b : RoadClass, protectionRank a ≤ protectionRank b →
    axisHalfWidth a ≤ axisHalfWidth b ∧ minFromRoadZone a ≤ minFromRoadZone b := by
  intro a b; cases a <;> cases b <;> decide

/-- The interim node circle (650 m) and strip (200 m) exceed every definitive value. -/
theorem interim_exceeds_definitive : ∀ c : RoadClass,
    axisHalfWidth c < interimHalfWidth ∧ nodeRadius < interimNodeRadius := by
  intro c; cases c <;> decide

/-- The definitive zone (ignoring visibility) lies within the interim strip exactly when the road
zone does not reach past 200 − Y m from the axis. -/
theorem definitive_within_interim (c : RoadClass) (zoneHalf dAxis : Nat)
    (hz : zoneHalf + minFromRoadZone c ≤ interimHalfWidth)
    (h : inDefinitiveZone c zoneHalf dAxis false = true) : inInterimZone dAxis = true := by
  cases c <;>
    simp_all [inDefinitiveZone, inInterimZone, axisHalfWidth, minFromRoadZone,
      includesVisibilityZone, interimHalfWidth] <;> omega

theorem definitive_can_exceed_interim :
    inDefinitiveZone .autoestrada 190 205 false = true ∧ inInterimZone 205 = false := by decide

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 5 (vigor 1900-01-01). The servitude lapses five years after constitution, or ten if IMT extended it once. -/
def servitudeLapse (constituted : Date) (extended : Bool) : Date :=
  addMonths constituted (if extended then 120 else 60)

/-- Constituted on 29 February 2024, the servitude lapses on 28 February 2029. -/
example : servitudeLapse ⟨2024, 2, 29⟩ false = ⟨2029, 2, 28⟩ := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 5 (vigor 1900-01-01). The single extension is valid only if decided at least one year before the term, with grounds and just compensation. -/
def extensionValid (constituted decision : Date) (alreadyExtended grounded compensated : Bool) :
    Bool :=
  !alreadyExtended && grounded && compensated &&
    decide (decision.toDays ≤ (addMonths constituted 48).toDays)

/-- Constituted on 29 February 2096, the term is 28 February 2101: the last day to extend it, one
year ahead, is 28 February 2100. -/
example : extensionValid ⟨2096, 2, 29⟩ ⟨2100, 2, 28⟩ false true true = true ∧
    extensionValid ⟨2096, 2, 29⟩ ⟨2100, 3, 1⟩ false true true = false := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 32 n.º 6 (vigor 1900-01-01). For prior studies approved before entry into force, the count starts at the statute's publication. -/
def lapseCountStart (studyApproved : Date) : Date :=
  if studyApproved.toDays < entryIntoForce.toDays then publication else studyApproved

theorem art32_n6_count_precedes_constitution :
    (lapseCountStart ⟨2015, 7, 1⟩).toDays < (Date.toDays ⟨2015, 7, 1⟩) := by decide +kernel

/-! ## Anexo art. 42 — works by third parties -/

/-- Areas of jurisdiction of art. 41 a)-c) (read from the DB), or outside. -/
inductive Area | publicDomain | servitudeZone | respectZone | outside
  deriving DecidableEq, Repr

inductive Requirement | licence | authorisation | bindingOpinion | none_
  deriving DecidableEq, Repr

structure Works where
  area : Area
  interferesWithRoadZone : Bool     -- soil, subsoil or airspace of the road zone (n.º 1)
  outsideRoadZone : Bool            -- n.º 2 a)
  mayAffectTraffic : Bool           -- n.º 2 b): may influence fluidity / safety
  inLoteamento : Bool               -- n.º 3
  collectiveInfra : Bool            -- n.º 3
  constructionArea : Nat            -- m², n.º 3
  isActivity : Bool                 -- n.º 4: industrial, commercial, leisure and other activities
  occupiedArea : Nat                -- m² occupied in the respect zone, n.º 4

/-- Source: Lei 34/2015 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Opinion exemption, reading A: the 2000 m² limit qualifies only collective-use infrastructures. -/
def n3ExemptA (w : Works) : Bool :=
  w.inLoteamento || (w.collectiveInfra && decide (w.constructionArea < 2000))

/-- Source: Lei 34/2015 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Opinion exemption, reading B: the 2000 m² limit qualifies both loteamento constructions and infrastructures. -/
def n3ExemptB (w : Works) : Bool :=
  (w.inLoteamento || w.collectiveInfra) && decide (w.constructionArea < 2000)

/-- Source: Lei 34/2015 [anexo] art. 42 n.os 1-4 (vigor 1900-01-01). The act required from the road administration, by area (`readingA` selects the n.º 3 reading). -/
def requirement (w : Works) (readingA : Bool) : Requirement :=
  match w.area with
  | .publicDomain => if w.interferesWithRoadZone then .licence else .none_
  | .servitudeZone => if w.outsideRoadZone then .authorisation else .none_
  | .respectZone =>
      let n3 := if readingA then n3ExemptA w else n3ExemptB w
      let n4 := w.isActivity && decide (w.occupiedArea < 2000)
      if w.mayAffectTraffic && !n3 && !n4 then .bindingOpinion else .none_
  | .outside => .none_

/-- Source: Lei 34/2015 [anexo] art. 42 n.º 5 (vigor 1900-01-01). Licences, authorisations and opinions of other entities issued in breach of n.os 1-2 are null. -/
def otherEntityActNull (requiredAct : Requirement) (roadAdminActObtained : Bool) : Bool :=
  (requiredAct == .licence || requiredAct == .authorisation) && !roadAdminActObtained

/-- The two readings of n.º 3 differ exactly for loteamento constructions of 2000 m² or more. -/
theorem art42_n3_readings_differ (w : Works) :
    n3ExemptA w ≠ n3ExemptB w ↔ (w.inLoteamento = true ∧ 2000 ≤ w.constructionArea) := by
  cases h1 : w.inLoteamento <;> cases h2 : w.collectiveInfra <;>
    by_cases h3 : w.constructionArea < 2000 <;> simp [n3ExemptA, n3ExemptB, h1, h2, h3] <;> omega

/-! ## Anexo art. 47 — special transport -/

/-- Source: Lei 34/2015 [anexo] art. 47 n.º 2 (vigor 1900-01-01). The opinion must be requested at least 15 days before the intended use. -/
def specialTransportRequestTimely (request use : Date) : Bool :=
  decide (request.toDays + 15 ≤ use.toDays)

/-! ## Anexo art. 54 — neighbouring owners -/

/-- Source: Lei 34/2015 [anexo] art. 54 n.º 6 (vigor 1900-01-01). Voluntary-payment deadline: 20 days from notification. -/
def ownerPaymentDeadline (notification : Date) : Date := notification.addDays 20

/-- Source: Lei 34/2015 [anexo] art. 54 n.os 5-6 (vigor 1900-01-01). Execução fiscal is available once the administration substituted the owner, paid, notified, and 20 days passed without payment. -/
def fiscalEnforcementAvailable (substitutedAndPaid paid : Bool) (notification today : Date) :
    Bool :=
  substitutedAndPaid && !paid && decide ((ownerPaymentDeadline notification).toDays < today.toDays)

/-! ## Anexo art. 59 — advertising licence -/

/-- Source: Lei 34/2015 [anexo] art. 59 n.os 2-3 (vigor 1900-01-01). Road-administration opinion on an advertising licence: given within 10 working days, else deemed positive. -/
def advertisingOpinion (workingDaysSinceReceipt : Nat) (opinionInTime : Option Bool) :
    Option Bool := tacitOutcome 10 workingDaysSinceReceipt opinionInTime

/-- Source: Lei 34/2015 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Advertising visible from statute roads needs a municipal licence. -/
def advertisingAllowed (visibleFromStatuteRoad municipalLicence : Bool) : Bool :=
  !visibleFromStatuteRoad || municipalLicence

/-! ## Anexo art. 60 — advertising criteria -/

structure AdCriteria where
  interferesWithVisibilityOrSigns : Bool  -- n.º 1
  rigidObstacleInRunoffPath : Bool        -- n.º 2
  dazzlingLight : Bool                    -- n.º 3
  onSignsOrSafetyEquipment : Bool         -- n.º 4
  obstructsDrainage : Bool                -- n.º 5
  pedestrianZoneCm : Nat                  -- n.º 6, free pedestrian width in cm

/-- Source: Lei 34/2015 [anexo] art. 60 n.º 6 (vigor 1900-01-01). Minimum free pedestrian zone: 1,5 m (150 cm). -/
def minPedestrianZoneCm : Nat := 150

/-- Source: Lei 34/2015 [anexo] art. 60 n.os 1-6 (vigor 1900-01-01). An advertisement meets all general criteria. -/
def adMeetsCriteria (a : AdCriteria) : Bool :=
  !a.interferesWithVisibilityOrSigns && !a.rigidObstacleInRunoffPath && !a.dazzlingLight &&
    !a.onSignsOrSafetyEquipment && !a.obstructsDrainage &&
    decide (minPedestrianZoneCm ≤ a.pedestrianZoneCm)

/-! ## Anexo art. 63 — fees -/

/-- Source: Lei 34/2015 [anexo] art. 63 n.º 3 (vigor 2017-01-01). Cash still due after total or partial compensation by property ceded and works carried out. -/
def feeCashDue (fee propertyValue worksValue : Cents) : Cents :=
  max 0 (fee - propertyValue - worksValue)

/-- Source: Lei 34/2015 [anexo] art. 63 n.º 4 (vigor 2017-01-01). The fee list is revised at least every five years. -/
def feeRevisionDue (lastRevision : Date) : Date := addMonths lastRevision 60

/-- Last revised on 29 February 2024, the list is due by 28 February 2029. -/
example : feeRevisionDue ⟨2024, 2, 29⟩ = ⟨2029, 2, 28⟩ := by
  decide +kernel

/-- Source: Lei 34/2015 [anexo] art. 63 n.º 5 (vigor 2017-01-01). Updated fee, exact in 10⁻⁵ cent: fee × (1 + CPI change), CPI change in milli-percent. -/
def updatedFeeScaled (fee : Cents) (cpiChange : Rate) : Int := fee * 100000 + scaled fee cpiChange

/-- Source: Lei 34/2015 [anexo] art. 63 n.º 5 (vigor 2017-01-01). The yearly update is due by 1 April. -/
def feeUpdateDeadline (year : Nat) : Date := ⟨year, 4, 1⟩

inductive Payer | localAuthority | municipalService | publicCapitalCompany | other
  deriving DecidableEq, Repr

inductive FeeKind
  | roadZoneOccupation | servitudeZoneOccupation
  | processing | opinion | extraordinaryInspection | revalidation | otherFee
  deriving DecidableEq, Repr

/-- Source: Lei 34/2015 [anexo] art. 63 n.º 7 (vigor 2017-01-01). Exemption: local authorities, municipal services and wholly public companies, for occupation/use fees of the road and servitude zones, in water, effluent and waste works within their competence. -/
def exemptN7 (p : Payer) (k : FeeKind) (sanitationWorkOwnCompetence : Bool) : Bool :=
  (p != .other) && (k == .roadZoneOccupation || k == .servitudeZoneOccupation) &&
    sanitationWorkOwnCompetence

/-- Source: Lei 34/2015 [anexo] art. 63 n.os 6-8 (vigor 2017-01-01). A fee is due unless exempt under n.º 7, and n.º 8 keeps processing, opinion, inspection and revalidation fees due. -/
def feeDue (p : Payer) (k : FeeKind) (sanitationWorkOwnCompetence : Bool) : Bool :=
  let excludedN8 := k == .processing || k == .opinion || k == .extraordinaryInspection ||
    k == .revalidation
  excludedN8 || !exemptN7 p k sanitationWorkOwnCompetence

theorem art63_n8_redundant : ∀ p k s, feeDue p k s = !exemptN7 p k s := by
  intro p k s; cases p <;> cases k <;> cases s <;> decide

theorem art63_update_can_decrease : updatedFeeScaled 10000 (-1000) < 10000 * 100000 := by decide

theorem art63_compensation_bounded (f a b : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    0 ≤ feeCashDue f a b ∧ (0 ≤ f → feeCashDue f a b ≤ f) := by
  unfold feeCashDue Cents at *; omega

/-! ## Anexo art. 64 — coordination of works -/

/-- Source: Lei 34/2015 [anexo] art. 64 n.os 4-5 (vigor 1900-01-01). Whether an intervention on the platform is allowed: within five years of provisional reception of new or deeply improved roads (n.os 2-3 complied with) only for manifest public interest with restoration and repaving. -/
def platformInterventionAllowed (coordinationComplied newOrDeepWorks : Bool)
    (reception today : Date) (manifestPublicInterest restorationAssured : Bool) : Bool :=
  if coordinationComplied && newOrDeepWorks &&
      decide (today.toDays < (addMonths reception 60).toDays)
  then manifestPublicInterest && restorationAssured
  else true

/-- Received on 29 February 2024, the five years are complete on 28 February 2029. -/
example : platformInterventionAllowed true true ⟨2024, 2, 29⟩ ⟨2029, 2, 27⟩ false false = false ∧
    platformInterventionAllowed true true ⟨2024, 2, 29⟩ ⟨2029, 2, 28⟩ false false = true := by
  decide +kernel

theorem art64_no_moratorium_without_coordination (deep : Bool) (r t : Date) :
    platformInterventionAllowed false deep r t false false = true := by
  simp [platformInterventionAllowed]

/-! ## Anexo art. 65 — non-road infrastructure managers -/

/-- Source: Lei 34/2015 [anexo] art. 65 n.os 3-4 (vigor 1900-01-01). The road manager may substitute itself only after notifying the works, with a deadline, and the deadline passing without compliance. -/
def substitutionAllowed (notified complied : Bool) (deadline today : Date) : Bool :=
  notified && !complied && decide (deadline.toDays < today.toDays)

/-- Source: Lei 34/2015 [anexo] art. 65 n.º 8 (vigor 1900-01-01). First georeferenced cadastre due six months after the statute's entry into force. -/
def firstCadastreDeadline : Date := addMonths entryIntoForce 6

theorem firstCadastreDeadline_eq : firstCadastreDeadline = ⟨2016, 1, 26⟩ := by decide +kernel

end Law.Acts.Lei_34_2015.P013
