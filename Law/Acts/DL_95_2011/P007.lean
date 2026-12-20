import Law.Common

/-!
# DL 95/2011 (pine wood nematode, NMP) — batch 007

## Articles formalized
All from `[decreto]`: 4, 5, 6, 7-A, 7-B, 14, 18, 19-A, 24, 25, 34.

## Modelling choices and readings
* Volumes are in dm³ (1 m³ = 1000 dm³), thicknesses in micrometres, temperatures in whole °C, periods in days
  counted from the event (art. 4) or as calendar dates (arts. 5, 6, 25). Judgment facts are `Bool` inputs.
* Art. 4 n.º 2 (wood yards > 10 m³) carries no "localizados na ZR" qualifier, unlike n.º 1; it is modelled without it.
  The n.º 10 exemption (owners acting directly) is read as removing only felling / pruning / transport from the
  n.º 1 obligations, not the yard obligation of n.º 2.
* Art. 4 n.os 6-8: the 30-day decision period is suspended from the scheduling of the inspection until its conclusion.
  `decision_horizon_le_45` bounds the whole period at 45 days when the inspection is concluded on the day it is held
  and notified on the day it is scheduled.
* Art. 6 n.º 9 b) "até 1 m3" is inclusive (≤ 1000 dm³). Retention "período mínimo de dois anos" (n.os 7, 8) is counted
  from the reception / supply date; the text does not name the start.
* Art. 7-A: the four consecutive years must each have an official survey with inspections and laboratory analyses;
  a year without such a survey breaks the run.
* Art. 7-B: 500 m is a *minimum* radius; ICNF may notify a larger one. Reduction to 100 m needs both conditions of n.º 2.
* Art. 18 n.º 1: "56º C durante trinta minutos consecutivos, em toda a madeira" is modelled on per-minute readings at
  the coldest point (core) of the load.
* Art. 18 n.º 3 b) (NP 4515, a norm for bark and chips) has, read literally, no scope restriction, so every HT would
  have to apply both NP 4487 and NP 4515; the scoped reading limits b) to bark / chips. Both are encoded
  (`norms_readings_differ`). Drafting slip, noted here, not a finding.
* Art. 19-A n.º 3 obliges unregistered repairers to comply with n.º 1 (re-treat and re-mark) while forbidding them to
  apply any mark: they must have the item marked by a registered operator. Not a contradiction (`unregistered_must_outsource_marking`).
* Art. 24: n.os 3-5 classify all 41 alíneas of n.º 1 into exactly one RJCE class (`classification_partition`).
  The RJCE amounts are outside this batch and are not encoded.
* Art. 24 n.º 1 m) cites "artigos 9.º e 10.º ... em violação do n.º 4 do artigo 7.º", while art. 7 n.º 4 (read from the
  DB) imposes arts. 6.º, 10.º and 11.º; art. 9 / 11 / 6 breaches are punished anyway under q) / t) / d)-j), so the
  mismatch removes no rule (note only).
* Art. 25 (vigor 1900-01-01, original text) still names AFN and DRAP and "formulário de manifestação de exploração
  florestal"; modelled as written.
* Art. 34 n.º 1 (competence in the Regions) is organisational; n.os 2-3 (revenue of coimas / taxes) are encoded.
  Art. 5 is mostly organisational; its five-year maximum periodicity and revision trigger are encoded.

## Findings
* `inverted_zone_gradation`: depends on the reading. Art. 24 n.º 1 k) (failure to fell symptomatic
  trees in the ZR, «exceto ZT e LI») is «muito grave» (n.º 5), and l) (the same failure in the ZT
  and the LI) is only «grave» (n.º 4).
  - the gradation follows the zone: it is inverted, because by art. 7 n.º 2 the holders in the ZT
    and the LI «Ficam especialmente sujeitos à obrigação» and the felling there is «de interesse
    público e de caráter urgente»;
  - the gradation follows the notification: alínea o) makes it «muito grave» not to fell in the ZT
    «após notificação para o efeito do ICNF, I. P.» (art. 7-B), and l) is left for the failure
    without it. No defect. Alínea o) does not name the LI. No theorem encodes this reading.

## Left out
* RJCE coima amounts; art. 4 n.º 3/5 channel rules (electronic preferred, fallback any lawful means); art. 4 n.º 11
  (delegation by despacho); technical NP / NIMF 15 parameters beyond the 56 °C / 30 min rule.
-/

namespace Law.Acts.DL_95_2011.P007
open Law

/-! ## Art. 4 — official register -/

/-- Activities named in art. 4 n.º 1. -/
inductive Activity
  | felling | pruning | transport | processing | transformation | industrialBurning -- a) conifer wood
  | hostProductionOrTrade -- b) host conifers for planting
  | woodTreatment         -- c) i)
  | packagingTreatMark    -- c) ii) (also hives and nests)
  | packagingMakeMark     -- c) iii) (also hives and nests)
  deriving DecidableEq, Repr

/-- Receiving entities of art. 4 n.º 4. -/
inductive Entity | icnf | dgav deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 4 n.º 4 (vigor 2015-07-08). Entity receiving the form: ICNF for n.º 1 a), b); DGAV for n.º 1 c). -/
def activityEntity : Activity → Entity
  | .woodTreatment | .packagingTreatMark | .packagingMakeMark => .dgav
  | _ => .icnf

/-- Activities the owner exemption of art. 4 n.º 10 can cover. -/
def ownerExemptible : Activity → Bool
  | .felling | .pruning | .transport => true
  | _ => false

structure Operator where
  inZR : Bool
  activities : List Activity
  /-- Storage capacity of its conifer wood yard, dm³ (0 if none). -/
  yardCapacityDm3 : Nat
  /-- Owner / real-right holder / tenant with disposal powers felling, pruning or transporting its own trees directly. -/
  ownerActingDirectly : Bool
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 4 n.º 2 (vigor 2015-07-08). Yard holders must register when capacity exceeds 10 m³ (strictly). -/
def yardRegistrationRequired (capDm3 : Nat) : Bool := capDm3 > 10000

/-- Source: DL 95/2011 [decreto] art. 4 n.os 1, 10 (vigor 2015-07-08). Activities triggering registration, after the owner exemption. -/
def registrableActivities (op : Operator) : List Activity :=
  if op.inZR then op.activities.filter (fun a => !(op.ownerActingDirectly && ownerExemptible a)) else []

/-- Source: DL 95/2011 [decreto] art. 4 n.os 1, 2, 10 (vigor 2015-07-08). Whether the operator must be in the DGAV official register. -/
def registrationRequired (op : Operator) : Bool :=
  !(registrableActivities op).isEmpty || yardRegistrationRequired op.yardCapacityDm3

/-- Source: DL 95/2011 [decreto] art. 4 n.os 2, 4 (vigor 2015-07-08). Entities receiving the form (yards go to ICNF). -/
def receivingEntities (op : Operator) : List Entity :=
  let fromActs := (registrableActivities op).map activityEntity
  let all := if yardRegistrationRequired op.yardCapacityDm3 then .icnf :: fromActs else fromActs
  (if all.contains .icnf then [Entity.icnf] else []) ++ (if all.contains .dgav then [Entity.dgav] else [])

/-- Prior inspection data for art. 4 n.os 7-8 (days counted from receipt of the request). -/
structure Inspection where
  scheduledDay : Nat
  notifiedDay : Nat
  heldDay : Nat
  concludedDay : Nat
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 4 n.os 7-8 (vigor 2015-07-08). The inspection is lawfully set: scheduled within the 30 days, held at most 15 days after notification. -/
def inspectionLawful (i : Inspection) : Bool :=
  i.scheduledDay ≤ 30 && i.scheduledDay ≤ i.notifiedDay && i.heldDay ≤ i.notifiedDay + 15 &&
  i.notifiedDay ≤ i.heldDay && i.heldDay ≤ i.concludedDay

/-- Source: DL 95/2011 [decreto] art. 4 n.os 6-7 (vigor 2015-07-08). Last day for the decision: 30 days from receipt, plus the suspension from scheduling to conclusion of the inspection. -/
def decisionDeadlineDay : Option Inspection → Nat
  | none => 30
  | some i => 30 + (i.concludedDay - i.scheduledDay)

/-- With a lawful inspection notified when scheduled and concluded when held, the decision is due by day 45 at the latest. -/
theorem decision_horizon_le_45 (i : Inspection) (h : inspectionLawful i = true)
    (hn : i.notifiedDay = i.scheduledDay) (hc : i.concludedDay = i.heldDay) :
    decisionDeadlineDay (some i) ≤ 45 := by
  simp [inspectionLawful] at h
  simp [decisionDeadlineDay]
  omega

/-- The owner exemption never removes the yard obligation, nor treatment / packaging / nursery activities. -/
theorem owner_exemption_limited (op : Operator) (a : Activity) (hz : op.inZR = true)
    (ha : a ∈ op.activities) (hx : ownerExemptible a = false) : registrationRequired op = true := by
  have : a ∈ registrableActivities op := by
    simp [registrableActivities, hz, List.mem_filter, ha, hx]
  simp [registrationRequired]
  cases hl : registrableActivities op with
  | nil => rw [hl] at this; cases this
  | cons _ _ => simp

/-! ## Art. 5 — national action plan -/

/-- Source: DL 95/2011 [decreto] art. 5 n.os 2-3 (vigor 2015-07-08). A new (national or regional) plan is timely if elaborated within five years of the previous one. -/
def planTimely (previous next : Date) : Bool :=
  next.key ≤ (Date.mk (previous.y + 5) previous.m previous.d).key

/-- Source: DL 95/2011 [decreto] art. 5 n.º 2 (vigor 2015-07-08). The national plan must be revised whenever changes to its measures are justified (judgment input), and at least every five years. -/
def planRevisionDue (previous today : Date) (changesJustified : Bool) : Bool :=
  changesJustified || !planTimely previous today

/-! ## Art. 6 — felling, pruning and circulation manifest -/

inductive Act6 | fellingOrPruning | placingInCirculation deriving DecidableEq, Repr
inductive Party | fellingResponsible | woodSupplier | executor | carrier | declarant | receiver
  deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 6 n.º 3 (vigor 2015-07-08). Who must make the prior communication to ICNF (registered or not). -/
def communicationDuty : Act6 → Party
  | .fellingOrPruning => .fellingResponsible
  | .placingInCirculation => .woodSupplier

structure Movement where
  originInZR : Bool
  /-- Still on the way from the ZR entry point to the first destination. -/
  beforeFirstDestination : Bool
  volumeDm3 : Nat
  retailToFinalConsumer : Bool
  treatedArt15WithPassport : Bool
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 6 n.os 5, 9 (vigor 2015-07-08). Whether a movement of conifer wood must carry the manifest (exemptions a)-c)). -/
def manifestRequired (m : Movement) : Bool :=
  let exA := !m.originInZR && m.beforeFirstDestination
  let exB := m.retailToFinalConsumer && m.volumeDm3 ≤ 1000
  let exC := m.treatedArt15WithPassport
  !(exA || exB || exC)

/-- Source: DL 95/2011 [decreto] art. 6 n.os 7-8 (vigor 2015-07-08). Manifest copies kept by receivers / suppliers for at least two years from reception / supply. -/
def retentionCompliant (event keptUntil : Date) : Bool :=
  (Date.mk (event.y + 2) event.m event.d).key ≤ keptUntil.key

/-- Source: DL 95/2011 [decreto] art. 6 n.º 7 (vigor 2015-07-08). An economic agent may receive conifer wood only if accompanied by the manifest (unless exempt under n.º 9). -/
def receptionLawful (m : Movement) (hasManifest : Bool) : Bool :=
  hasManifest || !manifestRequired m

/-- The retail exemption stops at exactly 1 m³: 1001 dm³ of retail wood from the ZR needs a manifest. -/
theorem retail_cliff :
    manifestRequired ⟨true, false, 1000, true, false⟩ = false ∧
    manifestRequired ⟨true, false, 1001, true, false⟩ = true := by decide

/-! ## Art. 7-A — exclusion of an LI -/

structure YearSurvey where
  /-- Official survey with inspections and laboratory analyses held that year. -/
  officialSurveyWithLab : Bool
  nmpDetected : Bool
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 7-A (vigor 2015-07-08). The unit stops being an LI after four consecutive years of official surveys without detection (history newest first). -/
def liExcluded (history : List YearSurvey) : Bool :=
  history.length ≥ 4 && (history.take 4).all (fun y => y.officialSurveyWithLab && !y.nmpDetected)

/-- A year without official survey within the last four blocks the exclusion. -/
theorem unsurveyed_year_blocks (y1 y2 y3 : YearSurvey) (rest : List YearSurvey) (d : Bool) :
    liExcluded (y1 :: y2 :: y3 :: ⟨false, d⟩ :: rest) = false := by
  simp [liExcluded, List.take, List.all]

/-! ## Art. 7-B — detection in the ZT -/

/-- Source: DL 95/2011 [decreto] art. 7-B n.os 1-2 (vigor 2015-07-08). Minimum felling radius around each infected tree: 500 m, or 100 m with inadmissible impacts and alternative measures. -/
def minRadiusM (inadmissibleImpacts alternativeMeasures : Bool) : Nat :=
  if inadmissibleImpacts && alternativeMeasures then 100 else 500

/-- Source: DL 95/2011 [decreto] art. 7-B n.º 1 (vigor 2015-07-08). After ICNF notification, every host conifer (with or without symptoms) within the notified radius must be felled and its residues eliminated. -/
def fellingObligation (notified isHost : Bool) (notifiedRadiusM distanceM : Nat) : Bool :=
  notified && isHost && distanceM ≤ notifiedRadiusM

/-- Source: DL 95/2011 [decreto] art. 7-B n.os 1-2 (vigor 2015-07-08). A notified radius is lawful only if not below the minimum. -/
def notifiedRadiusLawful (inadmissibleImpacts alternativeMeasures : Bool) (r : Nat) : Bool :=
  minRadiusM inadmissibleImpacts alternativeMeasures ≤ r

/-- Impacts alone do not allow the reduction; alternative measures are also required. -/
theorem reduction_needs_both (b : Bool) : minRadiusM true false = 500 ∧ minRadiusM false b = 500 := by
  cases b <;> decide

/-! ## Art. 14 — scope of chapter III (NIMF 15) -/

inductive Kind | packaging | hiveOrNest | unprocessedWood deriving DecidableEq, Repr
inductive Dest | withinZR | toZT | mainlandMadeira | toZI | otherMS | thirdCountry deriving DecidableEq, Repr

structure Consignment where
  kind : Kind
  conifer : Bool
  processed : Bool
  fromZR : Bool
  dest : Dest
  /-- Thickness of the thickest wooden component, micrometres. -/
  maxThicknessUm : Nat
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 14 n.os 1, 3, 4 (vigor 2015-07-08). Packaging / hives / nests covered by the NIMF 15 measures (thin ≤ 6 mm items excluded). -/
def packagingInScope (c : Consignment) : Bool :=
  let a := c.fromZR && !c.processed &&
    ((c.kind == .packaging && c.conifer && c.dest != .thirdCountry) ||
     (c.kind == .hiveOrNest && (c.dest == .toZT || c.dest == .toZI || c.dest == .otherMS)))
  let b := c.kind == .packaging && !c.processed && c.dest == .thirdCountry
  (a || b) && c.maxThicknessUm > 6000

/-- Source: DL 95/2011 [decreto] art. 14 n.º 2 (vigor 2015-07-08). Unprocessed conifer wood (incl. bark, chips) from the ZR is covered when sent out of the ZR or between the mainland and Madeira. -/
def woodInScope (c : Consignment) : Bool :=
  c.kind == .unprocessedWood && c.conifer && !c.processed && c.fromZR && c.dest != .withinZR

/-- Thick unprocessed conifer packaging from the ZR is in scope whatever the destination. -/
theorem conifer_packaging_always_in_scope (d : Dest) (t : Nat) (ht : t > 6000) :
    packagingInScope ⟨.packaging, true, false, true, d, t⟩ = true := by
  cases d <;> simp [packagingInScope, ht]

/-! ## Art. 18 — treatment requirements -/

def htMinTempC : Nat := 56
def htMinMinutes : Nat := 30

/-- Longest run of consecutive readings at or above `t`. -/
def longestRun (t : Nat) (xs : List Nat) : Nat :=
  (xs.foldl (fun (p : Nat × Nat) x =>
    let cur := if x ≥ t then p.1 + 1 else 0
    (cur, max p.2 cur)) (0, 0)).2

/-- Source: DL 95/2011 [decreto] art. 18 n.º 1 (vigor 2015-07-08). HT is compliant if the core reaches at least 56 °C for 30 consecutive minutes (per-minute core readings). -/
def htCompliant (coreReadings : List Nat) : Bool :=
  longestRun htMinTempC coreReadings ≥ htMinMinutes

inductive Target | coniferWood | packaging deriving DecidableEq, Repr
inductive Method | ht | otherISPM15 deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 18 n.os 1, 2, 5 (vigor 2015-07-08). Conifer wood only by HT; packaging by HT or another NIMF 15 method once DGAV has set its conditions. -/
def methodAllowed (t : Target) (m : Method) (dgavConditionsPublished : Bool) : Bool :=
  match t, m with
  | _, .ht => true
  | .packaging, .otherISPM15 => dgavConditionsPublished
  | .coniferWood, .otherISPM15 => false

inductive Form | solid | barkOrChips deriving DecidableEq, Repr
inductive Norm | np4487 | np4515 deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 18 n.º 3 (vigor 2015-07-08). Literal reading: a) NP 4487 except bark/chips; b) NP 4515 for every HT. -/
def htNormsLiteral (f : Form) : List Norm :=
  (if f == .solid then [Norm.np4487] else []) ++ [Norm.np4515]

/-- Source: DL 95/2011 [decreto] art. 18 n.º 3 (vigor 2015-07-08). Scoped reading: NP 4515 (bark and chips norm) only for bark/chips. -/
def htNormsScoped : Form → List Norm
  | .solid => [.np4487]
  | .barkOrChips => [.np4515]

/-- The readings coincide for bark / chips and differ for solid wood and packaging. -/
theorem norms_readings_differ :
    htNormsLiteral .barkOrChips = htNormsScoped .barkOrChips ∧
    htNormsLiteral .solid ≠ htNormsScoped .solid := by decide

/-- 29 minutes at temperature are not enough; 30 are. -/
theorem ht_cliff : htCompliant (List.replicate 29 60) = false ∧ htCompliant (List.replicate 30 56) = true := by
  decide

/-! ## Art. 19-A — repaired packaging -/

structure Repair where
  components : Nat
  replaced : Nat
  /-- Repairer registered and authorised for treatment and marking or manufacture and marking. -/
  repairerRegistered : Bool
  /-- Every new component previously treated by an authorised operator and marked by the repairer. -/
  newComponentsTreatedMarked : Bool
  distinctOperatorMarks : Nat
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 19-A n.º 2 (vigor 2015-07-08). Cumulative conditions dispensing full re-treatment of repaired packaging. -/
def partialRepairExempt (r : Repair) : Bool :=
  r.replaced * 3 ≤ r.components && r.repairerRegistered && r.newComponentsTreatedMarked &&
  r.distinctOperatorMarks ≤ 2

/-- Source: DL 95/2011 [decreto] art. 19-A n.º 1 (vigor 2015-07-08). Otherwise the item must be fully re-treated and re-marked, with the old mark removed. -/
def fullRetreatmentRequired (r : Repair) : Bool := !partialRepairExempt r

/-- Source: DL 95/2011 [decreto] art. 19-A n.º 3 (vigor 2015-07-08). Only registered repairers may apply a mark. -/
def repairerMayMark (r : Repair) : Bool := r.repairerRegistered

/-- An unregistered repairer always owes full re-treatment and re-marking (n.º 1) but may not mark (n.º 3). -/
theorem unregistered_must_outsource_marking (r : Repair) (h : r.repairerRegistered = false) :
    fullRetreatmentRequired r = true ∧ repairerMayMark r = false := by
  simp [fullRetreatmentRequired, partialRepairExempt, repairerMayMark, h]

/-- Exactly one third replaced still qualifies; one more component does not. -/
theorem third_cliff :
    partialRepairExempt ⟨9, 3, true, true, 2⟩ = true ∧ partialRepairExempt ⟨9, 4, true, true, 2⟩ = false := by
  decide

/-! ## Art. 24 — contraordenações -/

/-- Alíneas of art. 24 n.º 1. -/
inductive Al
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w | x | y | z
  | aa | bb | cc | dd | ee | ff | gg | hh | ii | jj | kk | ll | mm | nn | oo
  deriving DecidableEq, Repr

open Al in
def allAl : List Al :=
  [a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p, q, r, s, t, u, v, w, x, y, z,
   aa, bb, cc, dd, ee, ff, gg, hh, ii, jj, kk, ll, mm, nn, oo]

inductive Grav | leve | grave | muitoGrave deriving DecidableEq, Repr

def Grav.rank : Grav → Nat
  | .leve => 1 | .grave => 2 | .muitoGrave => 3

open Al in
/-- Source: DL 95/2011 [decreto] art. 24 n.º 3 (vigor 2021-07-28). Alíneas that are contraordenações económicas leves. -/
def leveList : List Al := [a, b, c, f, g, i, j, w]

open Al in
/-- Source: DL 95/2011 [decreto] art. 24 n.º 4 (vigor 2021-07-28). Alíneas that are contraordenações económicas graves. -/
def graveList : List Al := [d, e, l, m, n, q, s, t, u, x, y, aa, bb, cc, gg, hh, ii, jj, nn, oo]

open Al in
/-- Source: DL 95/2011 [decreto] art. 24 n.º 5 (vigor 2021-07-28). Alíneas that are contraordenações económicas muito graves. -/
def muitoGraveList : List Al := [h, k, o, p, r, v, z, dd, ee, ff, kk, ll, mm]

/-- Source: DL 95/2011 [decreto] art. 24 n.os 1, 3-5 (vigor 2021-07-28). RJCE class of each infraction of n.º 1. -/
def classify (al : Al) : Option Grav :=
  if leveList.contains al then some .leve
  else if graveList.contains al then some .grave
  else if muitoGraveList.contains al then some .muitoGrave
  else none

/-- Every alínea of n.º 1 is in exactly one of the lists of n.os 3-5 (41 alíneas, 8 + 20 + 13). -/
theorem classification_partition :
    allAl.length = 41 ∧
    allAl.all (fun al =>
      [leveList.contains al, graveList.contains al, muitoGraveList.contains al].count true == 1) = true := by
  decide

/-- Source: DL 95/2011 [decreto] art. 24 n.º 2 (vigor 2021-07-28). For dd), hh), jj) knowledge via an official notice from another Member State or third country does not bar punishment; for the others the article is silent (input). -/
def punishable (al : Al) (knownViaForeignNotice otherwisePunishable : Bool) : Bool :=
  (classify al).isSome &&
    (!knownViaForeignNotice || [Al.dd, .hh, .jj].contains al || otherwisePunishable)

inductive Culpability | intent | negligence | attempt deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 24 n.º 6 (vigor 2021-07-28). Attempt and negligence are punishable (under the RJCE), alongside intent. -/
def culpabilityPunishable : Culpability → Bool := fun _ => true

/-- Finding that depends on the reading: if the gradation follows the zone, failing to fell
symptomatic trees outside the ZT and the LI (k) ranks above the same failure inside them (l), the
zones of art. 7 n.º 2. No defect if it follows the notification, which makes the failure in the ZT
«muito grave» (o). -/
theorem inverted_zone_gradation :
    classify .k = some .muitoGrave ∧ classify .l = some .grave ∧
    Grav.rank .grave < Grav.rank .muitoGrave := by decide

/-- The two registration failures (a, b) and the change-communication failure (c) are all leves. -/
theorem registration_breaches_leve :
    classify .a = some .leve ∧ classify .b = some .leve ∧ classify .c = some .leve := by decide

/-! ## Art. 25 — accessory sanctions -/

inductive Accessory | a | b | c | d | e | f | g | h | i deriving DecidableEq, Repr

structure AccFacts where
  /-- Gravity of the infraction and culpability justify it (judgment). -/
  gravityAndGuiltJustify : Bool
  /-- a), b): instruments / goods belong to the agent. -/
  ownedByAgent : Bool
  usedOrResultingFromInfraction : Bool
  /-- c): profession needs a public title / authorisation, is related to the infraction, and flagrant abuse or manifest grave breach of duties. -/
  professionTitled : Bool
  professionRelated : Bool
  flagrantAbuseOrGraveBreach : Bool
  /-- d): infraction committed in / because of the subsidised forestry activity. -/
  forestrySubsidyActivity : Bool
  /-- e): during / because of a fair or market. -/
  atFair : Bool
  /-- f): during / because of public procurement acts or the activities mentioned. -/
  procurementRelated : Bool
  /-- g): licensed establishment, activity covered by this DL, infraction in that activity. -/
  licensedEstablishmentActivity : Bool
  /-- h): in / because of the felling licence activity. -/
  fellingLicenceActivity : Bool
  deriving Repr

/-- Source: DL 95/2011 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Whether each accessory sanction is available alongside the coima. -/
def accessoryAvailable (s : Accessory) (f : AccFacts) : Bool :=
  f.gravityAndGuiltJustify &&
  match s with
  | .a | .b => f.ownedByAgent && f.usedOrResultingFromInfraction
  | .c => f.professionTitled && f.professionRelated && f.flagrantAbuseOrGraveBreach
  | .d => f.forestrySubsidyActivity
  | .e => f.atFair
  | .f => f.procurementRelated
  | .g => f.licensedEstablishmentActivity
  | .h => f.fellingLicenceActivity
  | .i => true

/-- Source: DL 95/2011 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Sanctions c)-i) last at most two years from the final conviction; forfeitures a), b) have no term. -/
def accessoryEndLawful (s : Accessory) (finalDecision endDate : Date) : Bool :=
  match s with
  | .a | .b => true
  | _ => endDate.key ≤ (Date.mk (finalDecision.y + 2) finalDecision.m finalDecision.d).key

/-- Source: DL 95/2011 [decreto] art. 25 n.os 3-4 (vigor 1900-01-01). Communication of c) to the professional body when legally required; publicity by edicts when the conduct caused a grave risk of NMP dispersal. -/
def mustCommunicateToOrder (s : Accessory) (legallyRequired : Bool) : Bool := s == .c && legallyRequired

/-- Source: DL 95/2011 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Publicity (edicts by AFN and DRAP) of a final coima decision when the conduct caused a grave risk of NMP dispersal. -/
def publicityRequired (graveDispersalRisk finalDecision : Bool) : Bool := graveDispersalRisk && finalDecision

/-! ## Art. 34 — Autonomous Regions -/

inductive Place | mainland | azores | madeira deriving DecidableEq, Repr
inductive Revenue | regionOwn | regionOwnSubjectToSharing deriving DecidableEq, Repr

/-- Source: DL 95/2011 [decreto] art. 34 n.º 2 (vigor 2015-07-08). Coimas applied in the Regions are their own revenue (mainland allocation not set here). -/
def coimaRevenue : Place → Option Revenue
  | .mainland => none
  | _ => some .regionOwn

/-- Source: DL 95/2011 [decreto] art. 34 n.º 3 (vigor 2015-07-08). Taxes applied in the Regions are their own revenue, subject to the sharing regime of the legislation referred to in art. 31. -/
def taxRevenue : Place → Option Revenue
  | .mainland => none
  | _ => some .regionOwnSubjectToSharing

end Law.Acts.DL_95_2011.P007
