import Law.Common

/-!
# Lei 76/2017 (Sistema de Defesa da Floresta contra Incêndios, anexo), selected articles

## Articles formalized
* 2 n.os 11-12: annual PNDFCI plan by 30 September (for the next year), balance by 21 March (previous year).
* 3 n.º 1: numeric definitions: aglomerado populacional (gaps of at most 50 m, 10 or more fogos), floresta /
  povoamento florestal (0,5 ha, 20 m wide, trees above 5 m, cover 10 %), and the classification of fires into
  agrícola / florestal / rural (s), t), u)).
* 4: the five-level rural fire risk index.
* 15: secondary fuel-management bands (widths per infrastructure, 50 m / PMDFCI 10-50 m around buildings, 100 m
  around aglomerados and parks), the works window (end of the previous critical period to 30 April), the câmara's
  31 May deadline, substitution by building owners (10-day reply, 5-day notice) and the 10-day access notice.
* 16: building conditions by hazard class (ban in alta / muito alta outside consolidated areas, 50 m or PMDFCI
  distance plus ignition measures plus ICNF opinion elsewhere, reduction to 10 m for listed uses, exemptions of
  n.os 6-7, plan expansions of n.º 8).
* 17: parcel sizes (20-50 ha; 1-20 ha in higher hazard) and the 50 ha cap on continuous even-aged monocultures.
* 18: primary bands at least 125 m wide; compartments preferably 500-10 000 ha.
* 21: 6-day communication, 10-day notification, execution after the deadline, 60 days to pay, then certidão.
* 26-B: mapping of burnt areas of 1 ha or more, reference date 31 December, upload by 31 January of the next year.
* 29: critical-period bans (balloons, rockets), authorisation for fireworks requested 15 days ahead, apiary
  fumigation, smoking and fire in forest spaces; extension of n.os 1, 2, 4 to risk levels 4-5; contrafogo exception.
* 30: one or two 6 kg extinguishers by mass (< / > 10 000 kg), spark arrestors, ban of certain machines at the
  maximum risk level, with the nylon-head and emergency exceptions.
* 32 n.os 5-6, 8: watchtower owners may cut obstructing trees after 15 April; GNR opinion within 30 m.
* 38: coima frames (140-5000 € individuals, 800-60 000 € legal persons) and the list of offences.
* 39: accessory sanctions only with offences l) and p), at most two years, 5-day communication.
* 40: 5-day remittance of the autos; instruction and decision competence by alínea of art. 38 n.º 2.
* 41: distribution of coima proceeds (60/20/10/10 and 60/20/20) and the municipal-revenue rule of n.º 4.

## Modelling choices and readings
* Lengths in centimetres, areas in square metres (1 ha = 10 000 m2), percentages as natural numbers.
* "não inferior a X" means `≥ X`; "superior a" strict. 3 t) "superior à área agrícola" is read as the burnt
  agricultural area (as in s)).
* Judgment facts (adequate measures, technical viability, ICNF opinion, câmara approval, PMDFCI widths) are inputs.
* 15 n.º 10: "outra amplitude" defined in the PMDFCI is modelled as an optional override of the 100 m width
  (the text does not say it must be larger).
* 15 n.º 6: the owner's reply is modelled as `ownerAgreed`; the text only regulates the case of no reply.
* 41 n.º 4: "o produto da coima previsto na alínea a) do n.º 1" is read as the 60 % share of 41 n.º 1 a) (the
  State's share), which then goes to the municipality.

## Findings
None. The competence for the accessory sanctions of alínea p) is in the notes, with the act that
revoked the text.

## Notes
* 3 n.º 1 s)-u) and 26-B (`incendio_classes_disjoint`, `incendio_gap`, `incendio_gap_example`,
  `gap_fire_not_mapped`): not a finding, because the rules are no longer in force. The annex
  republishes DL 124/2006, which DL 82/2021 art. 80 c) revoked from 2022-01-01; its art. 79 n.º 4
  keeps only the fuel-management duties and their contraordenações, not art. 3 nor art. 26-B. In the
  text, a fire with more forest than agricultural area, forest area ≤ 1 ha and total ≥ 1 ha (e.g.
  0,8 ha + 0,5 ha), or with equal areas up to 1 ha, is neither agrícola (s)) nor florestal (t)).
  That it also escapes the 26-B mapping duty depends on reading u) literally, as florestal or
  agrícola only.
* `accessory_p_art39_icnf_art40_sgMAI`: not a finding, because the rules are no longer in force.
  Art. 39 n.º 1 gives the ICNF the accessory sanctions «cumulativamente com as coimas previstas nas
  alíneas l) e p)», and art. 40 n.º 4 a) gives «das sanções acessórias» in the cases of n.º 3 a),
  which include p), to the secretário-geral do MAI. DL 82/2021 art. 80 c) revoked DL 124/2006, which
  the annex republishes, and its art. 79 n.º 4 keeps only the provisions «relativas aos deveres de
  gestão de combustível na rede secundária de faixas de gestão de combustível e às contraordenações
  respetivas»; alínea p) is about arts. 28 and 29. The theorem remains: the two articles name
  different authorities.
* 3 j) «Floresta» and dd) «Povoamento florestal» have identical criteria.
* 15 n.º 6 says notice is given "nos termos previstos no artigo 21.º", but art. 21 has no notice rule.
* 21 n.º 2 lists art. 15 n.º 8 (which grants a faculty, no duty) and omits n.º 10 (whose duty sits in n.º 11).
  38 n.º 2 a) lists 15 n.º 9 (a right) and n.º 12 (the câmara's own duty); 38 n.º 2 e) lists 16 n.º 4 (a
  permission). 16 n.os 7 and 8 refer to art. 15 n.os 9 and 12 / 9, 10, 11, of which n.º 9 has no area. These look
  like renumbering slips; read literally they leave dead references (kept as written in `offenceAlinea`).
* 16 n.º 2 (ban in high hazard) is not listed in 38 n.º 2 e); building there also breaches 16 n.º 3 ("apenas"),
  so it is still punishable.
* 29 n.º 6 extends only n.os 1, 2 and 4 to risk levels 4-5 outside the critical period, not the smoking ban of
  n.º 5 (`smoking_not_extended_by_n6`).
* 30 n.º 1 a): a machine of exactly 10 000 kg is neither "inferior" nor "superior" (`extinguishers_gap_at_10000`).

## Left out
Art. 2 n.os 1-10 (competences), art. 3 n.º 2 and the qualitative definitions, art. 4 n.º 2, 17 n.os 1-2, 5-6,
18 n.os 1, 3-4, 32 n.os 1-4, 7 (organisation and planning content) are not encoded beyond the parts above.
-/

namespace Law.Acts.Lei_76_2017.P007

open Law

/-! ## Article 2 -/

/-- Source: Lei 76/2017 [anexo] art. 2 n.º 11 (vigor 1900-01-01). The PNDFCI plan and budget for year `y + 1` is presented by 30 September of `y`. -/
def planTimely (y : Nat) (presented : Date) : Bool :=
  presented.y == y && decide (presented ≤ ⟨y, 9, 30⟩)

/-- Source: Lei 76/2017 [anexo] art. 2 n.º 12 (vigor 1900-01-01). The balance and accounts of year `y - 1` are drawn up by 21 March of `y`. -/
def balanceTimely (y : Nat) (done : Date) : Bool :=
  done.y == y && decide (done ≤ ⟨y, 3, 21⟩)

/-! ## Article 3 -/

/-- Source: Lei 76/2017 [anexo] art. 3 n.º 1 a) (vigor 1900-01-01). Aglomerado populacional: buildings at most 50 m apart and 10 or more fogos. -/
def isAglomerado (maxGapCm fogos : Nat) : Bool :=
  decide (maxGapCm ≤ 5000) && decide (10 ≤ fogos)

/-- Source: Lei 76/2017 [anexo] art. 3 n.º 1 j) (vigor 1900-01-01). Floresta: area ≥ 0,5 ha, width ≥ 20 m, trees reaching (or able to reach) more than 5 m, cover ≥ 10 %. Same criteria as dd). -/
def isFloresta (areaM2 widthCm treeHeightCm coverPct : Nat) : Bool :=
  decide (5000 ≤ areaM2) && decide (2000 ≤ widthCm) && decide (500 < treeHeightCm) && decide (10 ≤ coverPct)

/-- Source: Lei 76/2017 [anexo] art. 3 n.º 1 s) (vigor 1900-01-01). Incêndio agrícola: agricultural burnt area above forest burnt area and forest burnt area below 1 ha (areas in m2). -/
def isAgricola (forestM2 agriM2 : Nat) : Bool :=
  decide (forestM2 < agriM2) && decide (forestM2 < 10000)

/-- Source: Lei 76/2017 [anexo] art. 3 n.º 1 t) (vigor 1900-01-01). Incêndio florestal: forest above agricultural area with total below 1 ha, or forest area above 1 ha. -/
def isFlorestal (forestM2 agriM2 : Nat) : Bool :=
  (decide (agriM2 < forestM2) && decide (forestM2 + agriM2 < 10000)) || decide (10000 < forestM2)

/-- Source: Lei 76/2017 [anexo] art. 3 n.º 1 u) (vigor 1900-01-01). Incêndio rural: a florestal or agrícola fire in rural spaces. -/
def isRural (forestM2 agriM2 : Nat) : Bool :=
  isFlorestal forestM2 agriM2 || isAgricola forestM2 agriM2

/-- The two classes never overlap. -/
theorem incendio_classes_disjoint (f a : Nat) :
    ¬ (isAgricola f a = true ∧ isFlorestal f a = true) := by
  simp [isAgricola, isFlorestal]
  omega

/-- Not a finding (DL 124/2006 is revoked; see the notes of the header). Every fire with forest area
above agricultural area, forest area at most 1 ha and total at least 1 ha is neither florestal nor
agrícola, so not rural; equal areas up to 1 ha are never classified either. -/
theorem incendio_gap (f a : Nat) :
    ((a < f ∧ f ≤ 10000 ∧ 10000 ≤ f + a) ∨ (f = a ∧ f ≤ 10000)) → isRural f a = false := by
  intro h
  simp [isRural, isAgricola, isFlorestal]
  omega

/-- 0,8 ha of forest and 0,5 ha of agricultural land burnt: not a rural fire. -/
theorem incendio_gap_example : isRural 8000 5000 = false := by decide

/-! ## Article 4 -/

/-- Source: Lei 76/2017 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The five levels of the rural fire risk index. -/
inductive RiskLevel
  | reduzido | moderado | elevado | muitoElevado | maximo
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Numeric value 1-5 of each level. -/
def RiskLevel.toNat : RiskLevel → Nat
  | .reduzido => 1 | .moderado => 2 | .elevado => 3 | .muitoElevado => 4 | .maximo => 5

/-! ## Article 15 -/

/-- Infrastructures with a secondary band duty (15 n.º 1). -/
inductive Infra
  | viaria | ferroviaria | eletricaMATouAT | eletricaMT | gasoduto
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 1 a)-e) (vigor 1900-01-01). Minimum band width (cm): roads and railways 10 m; very high/high voltage 10 m per side beyond the conductors; medium voltage 7 m per side; gas pipelines 5 m per side from the axis. -/
def secondaryMinWidthCm : Infra → Nat
  | .viaria => 1000 | .ferroviaria => 1000 | .eletricaMATouAT => 1000 | .eletricaMT => 700 | .gasoduto => 500

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Duty met (in forest spaces defined in the PMDFCI). -/
def secondaryBandOk (inPmdfciForest : Bool) (i : Infra) (widthCm : Nat) : Bool :=
  !inPmdfciForest || decide (secondaryMinWidthCm i ≤ widthCm)

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 2 b) (vigor 1900-01-01). A PMDFCI band width is between 10 m and 50 m. -/
def pmdfciBuildingWidthValid (wCm : Nat) : Bool := decide (1000 ≤ wCm) && decide (wCm ≤ 5000)

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Required band around a building in rural spaces: 50 m if it covers forest, scrub or natural pasture, else the PMDFCI width. Also art. 16 n.º 6: neighbours of a building with a reduced band (16 n.º 5) are exempt. -/
def buildingBandRequiredCm (coversForest : Bool) (pmdfciCm : Nat) : Nat :=
  if coversForest then 5000 else pmdfciCm

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Building-band duty of the neighbouring holder met. With art. 16 n.º 6 exemption. -/
def buildingBandOk (neighbourOfReducedBuilding coversForest : Bool) (pmdfciCm widthCm : Nat) : Bool :=
  neighbourOfReducedBuilding || decide (buildingBandRequiredCm coversForest pmdfciCm ≤ widthCm)

/-- A valid PMDFCI width never exceeds the 50 m forest band. -/
theorem pmdfci_band_le_forest_band (w : Nat) (h : pmdfciBuildingWidthValid w = true) :
    buildingBandRequiredCm false w ≤ buildingBandRequiredCm true w := by
  simp [pmdfciBuildingWidthValid, buildingBandRequiredCm] at *
  omega

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Works of n.º 2 in year `y` fall between the end of the previous critical period and 30 April. -/
def worksInWindow (y : Nat) (endCriticalPrev d : Date) : Bool :=
  decide (endCriticalPrev ≤ d) && decide (d ≤ ⟨y, 4, 30⟩)

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 6 (vigor 1900-01-01). Building owners may substitute the land holder: no intervention by 31 May, communication made, and either agreement or no reply within 10 days plus an on-site notice at least 5 days before the works. -/
def ownerMaySubstitute (y : Nat) (noInterventionByMay31 : Bool) (communicated : Date)
    (ownerAgreed : Bool) (noticePosted start : Date) : Bool :=
  noInterventionByMay31 && decide ((⟨y, 5, 31⟩ : Date) < communicated) &&
  (ownerAgreed ||
    (decide (communicated.addDays 10 ≤ noticePosted) && decide (noticePosted.addDays 5 ≤ start)))

/-- Without agreement, the earliest substitution start in 2025 is 16 June. -/
theorem earliest_substitution_2025 :
    ownerMaySubstitute 2025 true ⟨2025, 6, 1⟩ false ⟨2025, 6, 11⟩ ⟨2025, 6, 16⟩ = true ∧
    ownerMaySubstitute 2025 true ⟨2025, 6, 1⟩ false ⟨2025, 6, 11⟩ ⟨2025, 6, 15⟩ = false := by
  decide

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 10 (vigor 1900-01-01). Outer band around aglomerados in or next to PMDFCI forest spaces: at least 100 m unless the PMDFCI defines another amplitude. -/
def aglomeradoBandRequiredCm (pmdfciOverride : Option Nat) : Nat := pmdfciOverride.getD 10000

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 12 (vigor 1900-01-01). If non-compliance with n.º 11 is found by 30 April, the câmara must do the works by 31 May. -/
def camaraWorksDue (y : Nat) (nonComplianceFound : Date) : Option Date :=
  if nonComplianceFound ≤ ⟨y, 4, 30⟩ ∧ nonComplianceFound.y = y then some ⟨y, 5, 31⟩ else none

/-- Who must do the works around parks, industrial estates, logistics platforms, landfills. -/
inductive ParkResponsible | entidadeGestora | camaraMunicipal
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 13 (vigor 1900-01-01). 100 m band; the managing entity, or the câmara if there is none or it fails. -/
def parkResponsible (hasManager managerComplied : Bool) : ParkResponsible :=
  if hasManager && managerComplied then .entidadeGestora else .camaraMunicipal

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 13 (vigor 1900-01-01). Minimum band around parks etc. (cm). -/
def parkBandMinCm : Nat := 10000

/-- Source: Lei 76/2017 [anexo] art. 15 n.º 16 (vigor 1900-01-01). Access intervention preceded by an on-site notice at least 10 days before. -/
def accessNoticeOk (posted intervention : Date) : Bool := decide (posted.addDays 10 ≤ intervention)

/-! ## Article 16 -/

/-- Hazard classes of the PMDFCI map. -/
inductive Hazard | muitoBaixa | baixa | media | alta | muitoAlta
  deriving DecidableEq, Repr

/-- Inputs of a new-building (or extension) project. -/
structure BuildingProject where
  insideConsolidated : Bool
  inExemptArt15Area : Bool   -- 16 n.º 7 (areas of art. 15 n.os 9 and 12)
  hazard : Hazard
  confinesForest : Bool
  boundaryDistanceCm : Nat   -- may include networks, roads, water bodies (16 n.º 4)
  pmdfciDistanceCm : Nat
  ignitionMeasures : Bool
  icnfFavourable : Bool
  listedUse : Bool           -- 16 n.º 5 uses (turismo, agricultural, forestry, ...)
  reductionApproved : Bool   -- câmara approval with conditions 16 n.º 5 a)-c)
  deriving Repr

/-- Source: Lei 76/2017 [anexo] art. 16 n.º 3 a) (vigor 1900-01-01). Distance to the boundary: 50 m next to forest, scrub, pasture; otherwise the PMDFCI dimension. Art. 16 n.º 5: for the listed uses it may be reduced down to 10 m. -/
def requiredDistanceCm (p : BuildingProject) : Nat :=
  let base := if p.confinesForest then 5000 else p.pmdfciDistanceCm
  if p.listedUse && p.reductionApproved then min base 1000 else base

/-- Source: Lei 76/2017 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Ban on new buildings in alta / muito alta hazard outside consolidated areas; art. 16 n.º 3 conditions elsewhere; art. 16 n.º 7 exemption. -/
def buildingAllowed (p : BuildingProject) : Bool :=
  if p.insideConsolidated || p.inExemptArt15Area then true
  else match p.hazard with
    | .alta | .muitoAlta => false
    | _ => decide (requiredDistanceCm p ≤ p.boundaryDistanceCm) && p.ignitionMeasures && p.icnfFavourable

/-- Outside consolidated and exempt areas, high hazard blocks building whatever the other inputs. -/
theorem high_hazard_blocks (p : BuildingProject) (h1 : p.insideConsolidated = false)
    (h2 : p.inExemptArt15Area = false) (h3 : p.hazard = .alta ∨ p.hazard = .muitoAlta) :
    buildingAllowed p = false := by
  rcases h3 with h | h <;> simp [buildingAllowed, h1, h2, h]

/-- The n.º 5 reduction never brings a 50 m forest band below 10 m. -/
theorem reduction_floor (p : BuildingProject) (h : p.confinesForest = true) :
    1000 ≤ requiredDistanceCm p := by
  unfold requiredDistanceCm; simp [h]; split <;> omega

/-- Source: Lei 76/2017 [anexo] art. 16 n.º 8 (vigor 1900-01-01). Plans may admit expansions in high hazard areas only if minimisation is viable, done through operative planning units, with binding ICNF opinion. -/
def expansionAdmissible (viable throughUOPG icnf : Bool) : Bool := viable && throughUOPG && icnf

/-! ## Articles 17, 18 -/

/-- Source: Lei 76/2017 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Parcel size: 20-50 ha in general, 1-20 ha in situations of higher hazard (m2). -/
def parcelSizeOk (higherHazard : Bool) (areaM2 : Nat) : Bool :=
  if higherHazard then decide (10000 ≤ areaM2) && decide (areaM2 ≤ 200000)
  else decide (200000 ≤ areaM2) && decide (areaM2 ≤ 500000)

/-- Source: Lei 76/2017 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Continuous even-aged monocultures in (re)afforestation at most 50 ha, compartmentalised by one of a)-c). -/
def monocultureOk (continuousM2 : Nat) (compartmentalised : Bool) : Bool :=
  decide (continuousM2 ≤ 500000) && compartmentalised

/-- Source: Lei 76/2017 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Primary band width at least 125 m. -/
def primaryBandOk (widthCm : Nat) : Bool := decide (12500 ≤ widthCm)

/-- Source: Lei 76/2017 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Preferred compartment size 500-10 000 ha (m2). -/
def compartmentPreferred (areaM2 : Nat) : Bool :=
  decide (5000000 ≤ areaM2) && decide (areaM2 ≤ 100000000)

/-! ## Article 21 -/

/-- Recipients of the art. 21 n.º 2 communication. -/
inductive Authority | camaraMunicipal | icnf
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Which breaches are communicated, and to whom: art. 15 n.os 1, 2, 8, 11, 13 to the câmara; arts. 17 and 18 to the ICNF. -/
def communicationRecipient (art n : Nat) : Option Authority :=
  if art = 15 ∧ n ∈ [1, 2, 8, 11, 13] then some .camaraMunicipal
  else if art = 17 ∨ art = 18 then some .icnf
  else none

/-- Source: Lei 76/2017 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Communication within at most six days. -/
def communicationTimely (detected communicated : Date) : Bool :=
  decide (communicated ≤ detected.addDays 6)

/-- Source: Lei 76/2017 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Notification of the responsible within at most 10 days. -/
def notificationTimely (communicated notified : Date) : Bool :=
  decide (notified ≤ communicated.addDays 10)

/-- Source: Lei 76/2017 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Execution by the authority once the fixed deadline passed without the works. -/
def authorityMayExecute (deadline d : Date) (worksDone : Bool) : Bool :=
  !worksDone && decide (deadline < d)

/-- Source: Lei 76/2017 [anexo] art. 21 n.º 5 (vigor 1900-01-01). After the 60-day payment period (art. 21 n.º 4) without payment, a certidão de dívida is issued. -/
def mayIssueCertidao (paymentNotified d : Date) (paid : Bool) : Bool :=
  !paid && decide (paymentNotified.addDays 60 < d)

/-! ## Article 26-B -/

/-- Source: Lei 76/2017 [anexo] art. 26-B n.º 2 (vigor 1900-01-01). Burnt areas of rural fires of 1 ha or more are mapped. -/
def mustBeMapped (forestM2 agriM2 : Nat) : Bool :=
  isRural forestM2 agriM2 && decide (10000 ≤ forestM2 + agriM2)

/-- Source: Lei 76/2017 [anexo] art. 26-B n.º 4 (vigor 1900-01-01). Upload of the mapping for reference year `y` (31 December) to the SGIF by 31 January of `y + 1`. -/
def uploadTimely (y : Nat) (uploaded : Date) : Bool := decide (uploaded ≤ ⟨y + 1, 1, 31⟩)

/-- Not a finding (DL 124/2006 is revoked; see the notes of the header). With u) read literally, a
1,3 ha fire (0,8 ha forest, 0,5 ha agricultural) is not mapped, but with the areas swapped it is. -/
theorem gap_fire_not_mapped : mustBeMapped 8000 5000 = false ∧ mustBeMapped 5000 8000 = true := by decide

/-! ## Article 29 -/

/-- Acts regulated by art. 29. -/
inductive FireAct
  | balaoMecha | foguete | pirotecnia | fumigacaoApiario (sparkRetention : Bool) | fumarOuLume | contrafogo
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 29 n.º 6 (vigor 1900-01-01). Restrictions of n.os 1, 2, 4 apply in the critical period or at risk levels muito elevado / máximo. -/
def restrictions124 (critical : Bool) (r : RiskLevel) : Bool := critical || decide (4 ≤ r.toNat)

/-- Source: Lei 76/2017 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Lawfulness of each act: n.º 1 balloons and rockets banned; n.º 2 other fireworks need authorisation; n.º 4 apiary fumigation needs spark retention; n.º 5 no smoking or fire in forest spaces during the critical period; n.º 7 contrafogo excepted. -/
def fireActLawful (critical : Bool) (r : RiskLevel) (inForestSpace authorised : Bool) : FireAct → Bool
  | .balaoMecha | .foguete => !restrictions124 critical r
  | .pirotecnia => !restrictions124 critical r || authorised
  | .fumigacaoApiario sr => !restrictions124 critical r || sr
  | .fumarOuLume => !(critical && inForestSpace)
  | .contrafogo => true

/-- Source: Lei 76/2017 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Authorisation requested at least 15 days in advance. -/
def authorisationRequestTimely (requested event : Date) : Bool := decide (requested.addDays 15 ≤ event)

/-- Smoking in a forest space outside the critical period is not restricted by art. 29 even at risk level máximo. -/
theorem smoking_not_extended_by_n6 :
    fireActLawful false .maximo true false .fumarOuLume = true ∧
    fireActLawful false .maximo true false .foguete = false := by decide

/-! ## Article 30 -/

/-- Source: Lei 76/2017 [anexo] art. 30 n.º 1 a) (vigor 1900-01-01). Number of 6 kg extinguishers: one below 10 000 kg, two above; none for small portable machines; undefined at exactly 10 000 kg. -/
def extinguishersRequired (massKg : Nat) (smallPortable : Bool) : Option Nat :=
  if smallPortable then some 0
  else if massKg < 10000 then some 1
  else if 10000 < massKg then some 2
  else none

/-- Source: Lei 76/2017 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Equipment compliance during the critical period in rural spaces (extinguishers and spark arrestors, art. 30 n.º 1 b)). -/
def equipmentOk (critical inRural smallPortable sparkArrestor : Bool) (massKg extinguishers : Nat) : Bool :=
  !(critical && inRural) ||
    ((match extinguishersRequired massKg smallPortable with
      | some k => decide (k ≤ extinguishers)
      | none => decide (1 ≤ extinguishers)) && (smallPortable || sparkArrestor))

theorem extinguishers_gap_at_10000 : extinguishersRequired 10000 false = none := by decide

/-- Machines regulated by art. 30 n.os 3-4. -/
inductive Machine | motorrocadora (nylonHead : Bool) | cortaMatos | destrocador | outra
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 30 n.º 3 (vigor 1900-01-01). At risk level máximo, work in forest spaces with motorroçadoras, corta-matos, destroçadores is banned; art. 30 n.º 4 excepts nylon-head motorroçadoras and emergency work. -/
def machineWorkBanned (r : RiskLevel) (inForestSpace emergency : Bool) : Machine → Bool
  | .motorrocadora nylon => r == .maximo && inForestSpace && !emergency && !nylon
  | .cortaMatos | .destrocador => r == .maximo && inForestSpace && !emergency
  | .outra => false

/-! ## Article 32 -/

/-- Source: Lei 76/2017 [anexo] art. 32 n.º 6 (vigor 1900-01-01). The watchtower manager may cut obstructing trees if the owner, notified (art. 32 n.º 5), has not removed them by 15 April. -/
def watchtowerMayCut (notified removed : Bool) (d : Date) : Bool :=
  notified && !removed && decide ((⟨d.y, 4, 15⟩ : Date) < d)

/-- Source: Lei 76/2017 [anexo] art. 32 n.º 8 (vigor 1900-01-01). Equipment that may interfere, at the watchtower or within 30 m, needs a prior GNR opinion. -/
def needsGnrOpinion (mayInterfere : Bool) (distanceCm : Nat) : Bool :=
  mayInterfere && decide (distanceCm ≤ 3000)

/-! ## Article 38 -/

/-- Offenders. -/
inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Coima frame (cents): 140-5000 € individuals, 800-60 000 € legal persons. -/
def coimaFrame : Person → Cents × Cents
  | .singular => (14000, 500000)
  | .coletiva => (80000, 6000000)

/-- In-force alíneas of art. 38 n.º 2. -/
inductive Alinea | a | d | e | f | h | i | l | o | p | q | r
  deriving DecidableEq, Repr

/-- A breached provision: an article paragraph (optionally an alínea), or the annex criteria. -/
inductive Provision
  | art (article n : Nat) (al : Option Char)
  | anexoCriterios
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Which alínea makes the breach an offence; `inArt16n7` marks the n.º 7 situations excluded from the 16 n.º 4 offence. -/
def offenceAlinea (inArt16n7 : Bool) : Provision → Option Alinea
  | .anexoCriterios => some .d
  | .art article n al =>
    if article = 15 ∧ n ∈ [1, 2, 9, 10, 11, 12, 13, 14] then some .a
    else if article = 16 ∧ n = 3 then some .e
    else if article = 16 ∧ n = 4 then (if inArt16n7 then none else some .e)
    else if article = 17 ∧ n ∈ [3, 4, 6] then some .f
    else if article = 19 ∧ n ∈ [1, 2] then some .h
    else if article = 22 ∧ ((n = 2 ∧ (al = some 'a' ∨ al = some 'b')) ∨ n = 3 ∨ n = 4) then some .i
    else if article = 26 ∧ n ∈ [1, 2, 3, 4, 5] then some .l
    else if article = 27 ∧ n ∈ [2, 3, 4] then some .o
    else if article = 28 ∧ n ∈ [1, 2, 6] then some .p
    else if article = 29 then some .p
    else if article = 30 then some .q
    else if article = 36 then some .r
    else none

/-- The works window (15 n.º 3) and the access duty (15 n.º 15) are not offences. -/
theorem works_window_and_access_not_offences (b : Bool) :
    offenceAlinea b (.art 15 3 none) = none ∧ offenceAlinea b (.art 15 15 none) = none := by
  constructor <;> rfl

/-! ## Article 39 -/

/-- Source: Lei 76/2017 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Accessory sanctions (loss of subsidies, suspension of licences) may be added by the ICNF only to offences l) and p). -/
def accessoryAllowed (al : Alinea) : Bool := al == .l || al == .p

/-- Source: Lei 76/2017 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Duration at most two years from the final decision. -/
def accessoryDurationOk (finalDecision endD : Date) : Bool :=
  decide (endD ≤ { finalDecision with y := finalDecision.y + 2 })

/-- Source: Lei 76/2017 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Communication of the subsidy ban within five days. -/
def accessoryCommunicationTimely (decision communicated : Date) : Bool :=
  decide (communicated ≤ decision.addDays 5)

/-! ## Article 40 -/

/-- Entities in the coima procedure. -/
inductive Entity | autuante | icnf | sgMAI
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Autos remitted within five days of the facts. -/
def autoRemittanceTimely (facts remitted : Date) : Bool := decide (remitted ≤ facts.addDays 5)

/-- Source: Lei 76/2017 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Instruction: the autuante for a), d), h), o), p); the ICNF otherwise. -/
def instructor : Alinea → Entity
  | .a | .d | .h | .o | .p => .autuante
  | _ => .icnf

/-- Source: Lei 76/2017 [anexo] art. 40 n.º 4 (vigor 1900-01-01). Application of coimas and accessory sanctions: SG MAI for the n.º 3 a) cases, ICNF otherwise. -/
def applier (al : Alinea) : Entity :=
  if instructor al = .autuante then .sgMAI else .icnf

/-- Source: Lei 76/2017 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Authority art. 39 names for accessory sanctions. -/
def accessoryAuthority39 (al : Alinea) : Option Entity :=
  if accessoryAllowed al then some .icnf else none

/-- For p) offences, art. 39 names the ICNF and art. 40 n.º 4 a) the SG MAI. Not a finding: DL
82/2021 art. 80 c) revoked DL 124/2006, and art. 79 n.º 4 does not keep alínea p). -/
theorem accessory_p_art39_icnf_art40_sgMAI :
    accessoryAuthority39 .p = some .icnf ∧ applier .p = .sgMAI := by decide

/-- For l) offences the two articles agree. -/
theorem accessory_competence_agree_l : accessoryAuthority39 .l = some (applier .l) := by decide

/-! ## Article 41 -/

/-- Recipients of coima proceeds. -/
inductive Recipient | estado | instrutor | autuante | aplicador | icnf | municipio
  deriving DecidableEq, Repr

/-- Source: Lei 76/2017 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Shares (%) for a), d), o), p): State 60, instructor 20, autuante 10, applier 10; art. 41 n.º 2 otherwise: State 60, autuante 20, ICNF 20; art. 41 n.º 4: if the câmara is autuante and instructor, the n.º 1 a) share is municipal revenue. -/
def shares (al : Alinea) (camaraAutuanteEInstrutora : Bool) : List (Recipient × Nat) :=
  if al = .a ∨ al = .d ∨ al = .o ∨ al = .p then
    [(if camaraAutuanteEInstrutora then .municipio else .estado, 60),
     (.instrutor, 20), (.autuante, 10), (.aplicador, 10)]
  else [(.estado, 60), (.autuante, 20), (.icnf, 20)]

/-- Every distribution adds up to 100 %. -/
theorem shares_total (al : Alinea) (b : Bool) : ((shares al b).map Prod.snd).sum = 100 := by
  cases al <;> cases b <;> decide

/-- Under n.º 4 the municipality (State share + instructor + autuante) receives 90 % of an a) coima. -/
theorem municipality_gets_90 :
    (((shares .a true).filter (fun x => x.1 ≠ .aplicador)).map Prod.snd).sum = 90 := by decide

end Law.Acts.Lei_76_2017.P007
