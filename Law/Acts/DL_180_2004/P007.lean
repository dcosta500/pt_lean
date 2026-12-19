import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 180/2004 (vessel traffic monitoring and information system) — batch 007:
# decreto arts. 2, 3; anexo arts. 4, 6-A, 9, 11, 12, 13, 14, 24, 25, 28, 29

## Formalized
* decreto art. 2: scope (gross tonnage ≥ 300 unless otherwise provided) and the exclusions of n.º 2 a)–c).
* decreto art. 3 aa)/bb): "embarcação de pesca nova" (contract after entry into force; contract before but delivery
  three or more years after; no contract and keel/identifiable stage/assembly of min(50 t, 1 %) after) and
  "existente". The other definitions only name instruments and bodies.
* anexo art. 4: pre-arrival notification deadlines (n.º 1: 24 h / departure from previous port / as soon as known;
  n.º 2: 72 h / before departure, for foreign ships eligible for expanded inspection); n.º 3 SafeSeaNet duty;
  n.º 4 routes dangerous-goods ships from outside the EU to art. 12.
* anexo art. 6-A: AIS (class A) for fishing vessels over 15 m with one of the links a)–c); when it may be switched off.
* anexo art. 9: VDR on ships bound for a national port; who receives VDR data; results published within 30 days.
* anexo art. 11: the shipper's declaration as a condition of loading (contents a)–e)); the weaker declaration for
  ships from outside the EU (a)–c)); retention for at least three months.
* anexo art. 12: dangerous-goods notifications on departure and on arrival from outside the EU; retention ≥ 1 month.
* anexo art. 14: exemptions for regular services (≤ 12 h programmed voyages, cumulative conditions a)–d), the
  3-hour ETA change, at least one month of operation, withdrawal).
* anexo art. 25: the two coima frames, halving for negligence, attempt, competence, and the 60/25/10/5 split.

## Triaged
anexo art. 13 and art. 24 (organisational), art. 28 and art. 29 (superseded transitional deadlines).

## Modelling choices and readings
* Times are integer hours (`Int`) for the notification rules; legal periods in months use `addMonths`
  (Código Civil art. 279 c), imported from `Law.Civil.GeralObrigacoes`); "30 dias" uses `Date.addDays`.
* "Logo que a informação seja conhecida" / "de imediato" are read as no tolerance: the deadline is the moment of
  knowledge.
* art. 4 n.º 1 b) says "o mais tardar no momento em que o navio largue" (≤ departure), n.º 2 b) says "antes de o navio
  largar" (< departure); modelled literally. Harmless drafting difference (note, not a finding).
* art. 2 n.º 2 b) "Embarcações de pesca e tradicionais bem como embarcações de recreio de comprimento inferior a 45 m":
  the length qualifier can attach to recreational craft only (`LengthReading.recreationalOnly`) or to all three
  (`LengthReading.all`). `art2_readings_differ_iff`: they differ exactly for fishing/traditional vessels of ≥ 45 m
  (with GT ≥ 300). Note only: the main consequences for fishing vessels come from articles that override the scope
  anyway ("salvo disposição em contrário", e.g. art. 6-A).
* art. 3 aa) iii): "após a data de entrada em vigor … se se verificar" is read as the event (keel laid, identifiable
  stage, assembly threshold reached) occurring after entry into force. The entry-into-force date is a parameter.
* Judgements (eligibility for expanded inspection under Directive 2009/16/CE art. 14, "serviço regular", the
  annex II VDR rules, the annex II AIS calendar, "circunstâncias excepcionais") are Bool inputs.
* art. 25 n.º 4 "especialmente atenuada": the attenuation rule lives in the RGCO and is not read here; the attempt
  keeps the consummated frame plus a marker.
* art. 25: amounts in cents (`Nat`); RGCO art. 17 limits are defined locally with their own `Source:` line.

## Theorems
* `art4_n2_implies_n1`: meeting the 72-hour duty of n.º 2 always meets the 24-hour timing of n.º 1 (port known).
* `art4_n1_deadline_eq`: the n.º 1 deadline is `eta − min(duration, 24)`, so no cliff at 24 h.
* `newVessel_contract_blocks_iii`: with a pre-entry contract and delivery within three years the vessel is "existente"
  even if the keel is laid after entry into force (iii) applies only absent a contract).
* `assemblyThreshold_50t_iff`: the 50 t limb governs exactly when the estimated structural mass is ≥ 5 000 t.
* `ais_never_off_in_national_waters`, `ais_15m_not_covered`.
* `art11_n1_decl_suffices_n2`.
* `art25_within_rgco17`: every frame (dolo and negligence) stays inside RGCO art. 17's default limits.
* `art25_shares_sum`, `art25_dgrm_share`: the split adds to 100 %; DGRM, instructing and not raising the auto, gets 30 %.

## Findings
None.

## Notes / left out
* art. 13 names the "IPTM" as competent authority (n.º 1) and the "DGRM" in n.º 2 c); arts. 14, 25 use DGRM, art. 24
  n.º 2 still says IPTM. Naming left over from successive amendments; not a finding.
* art. 25 n.º 1 g) punishes the ship for "n.os 1 e 2 do artigo 9.º", but art. 9 n.º 2 describes data being made
  available to investigators, not a duty phrased on the ship. Left as an input; note only.
* Port-authority duties in arts. 11 n.ºs 5–6 and 12 n.º 3 have no coima in art. 25; not a finding (public bodies).
* art. 25 n.º 7 (sanction by reference to DL 45/2002) and n.º 8 (RGCO subsidiary) are references; not modelled.
-/

namespace Law.Acts.DL_180_2004.P007

open Law Date
open Law.Civil.GeralObrigacoes (addMonths)

/-! ## decreto art. 2 — scope -/

inductive VesselKind
  | fishing | traditional | recreational | warshipOrState | other
  deriving DecidableEq, Repr

structure Vessel where
  grossTonnage : Nat
  kind : VesselKind
  /-- length in centimetres -/
  lengthCm : Nat
  deriving Repr

inductive LengthReading | recreationalOnly | all
  deriving DecidableEq, Repr

/-- Source: DL 180/2004 [decreto] art. 2 n.º 2 b) (vigor 2012-03-08). Exclusion of fishing, traditional and
recreational craft "de comprimento inferior a 45 m", under the chosen attachment of the length qualifier. -/
def excludedB (r : LengthReading) (v : Vessel) : Bool :=
  match v.kind, r with
  | .recreational, _ => decide (v.lengthCm < 4500)
  | .fishing, .recreationalOnly | .traditional, .recreationalOnly => true
  | .fishing, .all | .traditional, .all => decide (v.lengthCm < 4500)
  | _, _ => false

/-- Source: DL 180/2004 [decreto] art. 2 n.º 1 (vigor 2012-03-08). Default scope: GT ≥ 300, minus the n.º 2 a)
(warships and non-commercial State ships) and n.º 2 b) exclusions; `override` is a provision "em contrário". -/
def inScope (r : LengthReading) (override : Bool) (v : Vessel) : Bool :=
  override || (decide (300 ≤ v.grossTonnage) && v.kind != .warshipOrState && !excludedB r v)

inductive CargoItem
  | bunkers | stores | onboardEquipment | cargo
  deriving DecidableEq, Repr

/-- Source: DL 180/2004 [decreto] art. 2 n.º 2 c) (vigor 2012-03-08). Bunkers are excluded on ships of GT < 1000;
ship's stores and on-board equipment are excluded on all ships. -/
def itemExcluded (gt : Nat) : CargoItem → Bool
  | .bunkers => decide (gt < 1000)
  | .stores | .onboardEquipment => true
  | .cargo => false

/-- The two readings of n.º 2 b) differ exactly for fishing/traditional vessels of ≥ 45 m with GT ≥ 300. -/
theorem art2_readings_differ_iff (v : Vessel) :
    inScope .recreationalOnly false v ≠ inScope .all false v ↔
      (v.kind = .fishing ∨ v.kind = .traditional) ∧ 4500 ≤ v.lengthCm ∧ 300 ≤ v.grossTonnage := by
  rcases v with ⟨gt, k, l⟩
  cases k <;> simp [inScope, excludedB] <;> omega

/-! ## decreto art. 3 aa)/bb) — new and existing fishing vessels -/

/-- Assembly threshold of aa) iii): "pelo menos 50 t ou 1 % do peso estimado …, consoante o valor que for menor"
(kilograms). Source: DL 180/2004 [decreto] art. 3 aa) (vigor 2012-03-08). -/
def assemblyThresholdKg (estimatedKg : Nat) : Nat := min 50000 (estimatedKg / 100)

structure FishingBuild where
  contract : Option Date
  delivery : Option Date
  /-- dates of the events of aa) iii): keel laid, identifiable construction stage, assembly threshold reached -/
  keelLaid : Option Date
  stageBegun : Option Date
  assemblyReached : Option Date

def after (e : Date) : Option Date → Bool
  | some d => decide (e < d)
  | none => false

/-- Source: DL 180/2004 [decreto] art. 3 aa) (vigor 2012-03-08). "Embarcação de pesca nova" given the entry into force
`e`: i) contract after `e`; ii) contract up to `e` and delivery three or more years after `e`; iii) no contract and a
construction event after `e`. bb) "existente" is the negation. -/
def isNewFishingVessel (e : Date) (b : FishingBuild) : Bool :=
  match b.contract with
  | some c =>
      decide (e < c) ||
        (decide (c ≤ e) && match b.delivery with
          | some d => decide (addMonths e 36 ≤ d)
          | none => false)
  | none => after e b.keelLaid || after e b.stageBegun || after e b.assemblyReached

/-- Source: DL 180/2004 [decreto] art. 3 bb) (vigor 2012-03-08). -/
def isExistingFishingVessel (e : Date) (b : FishingBuild) : Bool := !isNewFishingVessel e b

/-- With a contract signed before entry into force and delivery less than three years after it, the vessel is
existing, whatever the date of the keel (iii) only applies "na ausência de um contrato"). -/
theorem newVessel_contract_blocks_iii (e c d : Date) (keel : Date) (hc : c ≤ e) (hd : d < addMonths e 36) :
    isExistingFishingVessel e ⟨some c, some d, some keel, some keel, some keel⟩ = true := by
  have h1 : ¬ e < c := fun h => by
    have a : e.key < c.key := h
    have b : c.key ≤ e.key := hc
    omega
  have h2 : ¬ addMonths e 36 ≤ d := fun h => by
    have a : (addMonths e 36).key ≤ d.key := h
    have b : d.key < (addMonths e 36).key := hd
    omega
  simp [isExistingFishingVessel, isNewFishingVessel, h1, h2]

theorem assemblyThreshold_50t_iff (m : Nat) :
    assemblyThresholdKg m = 50000 ↔ 5000000 ≤ m := by
  unfold assemblyThresholdKg; omega

/-! ## anexo art. 4 — pre-arrival notification (times in hours) -/

structure Arrival where
  eta : Int
  departurePrev : Int
  /-- port of call known at departure and not changed during the voyage -/
  portKnown : Bool
  /-- moment the port of call became known (used only if `portKnown = false`) -/
  knownAt : Int

/-- Source: DL 180/2004 [anexo] art. 4 n.º 1 (vigor 2012-03-08). Latest moment for the annex I n.º 1 notification:
a) 24 h before arrival; b) departure from the previous port if the voyage is under 24 h; c) when the port becomes
known. -/
def deadline41 (a : Arrival) : Int :=
  if !a.portKnown then a.knownAt
  else if a.eta - a.departurePrev < 24 then a.departurePrev
  else a.eta - 24

def complies41 (a : Arrival) (t : Int) : Prop := t ≤ deadline41 a

/-- Source: DL 180/2004 [anexo] art. 4 n.º 2 (vigor 2012-03-08). Foreign ship (any tonnage) eligible for an expanded
inspection: notify 72 h before the ETA or, for a voyage under 72 h, before leaving the previous port (strict). -/
def complies42 (a : Arrival) (t : Int) : Prop :=
  if a.eta - a.departurePrev < 72 then t < a.departurePrev else t ≤ a.eta - 72

/-- Source: DL 180/2004 [anexo] art. 4 n.º 2 (vigor 2012-03-08). Who is bound by n.º 2. -/
def bound42 (foreign eligibleExpanded boundForNationalPort : Bool) : Bool :=
  foreign && eligibleExpanded && boundForNationalPort

/-- Source: DL 180/2004 [anexo] art. 4 n.º 4 (vigor 2012-03-08). Ships from outside the EU carrying dangerous or
polluting goods to a national port follow the art. 12 notification regime. -/
def followsArt12 (fromOutsideEU carriesDG : Bool) : Bool := fromOutsideEU && carriesDG

/-- Source: DL 180/2004 [anexo] art. 4 n.º 3 (vigor 2012-03-08). The port authority enters into SafeSeaNet the
n.ºs 1–2 information and the ATA/ATD of every foreign ship "imediatamente". -/
def safeSeaNetOk (received entered : Int) : Prop := entered ≤ received

theorem art4_n1_deadline_eq (a : Arrival) (h : a.portKnown = true) (hd : a.departurePrev ≤ a.eta) :
    deadline41 a = a.eta - min (a.eta - a.departurePrev) 24 := by
  unfold deadline41; simp [h]; split <;> omega

theorem art4_n2_implies_n1 (a : Arrival) (t : Int) (h : a.portKnown = true) (hd : a.departurePrev ≤ a.eta) :
    complies42 a t → complies41 a t := by
  unfold complies42 complies41 deadline41; simp [h]; split <;> split <;> omega

/-! ## anexo art. 6-A — AIS on fishing vessels -/

structure FishingAIS where
  lengthOverallCm : Nat
  portugueseFlag : Bool
  operatesInPTWaters : Bool
  landsInPTPort : Bool

/-- Source: DL 180/2004 [anexo] art. 6-A n.º 1 (vigor 2012-03-08). AIS class A required when length overall
> 15 m and one of a)–c) holds; `calendarDue` is the annex II I.4 schedule (not in this batch). -/
def mustCarryAIS (calendarDue : Bool) (v : FishingAIS) : Bool :=
  calendarDue && decide (1500 < v.lengthOverallCm) &&
    (v.portugueseFlag || v.operatesInPTWaters || v.landsInPTPort)

/-- Source: DL 180/2004 [anexo] art. 6-A n.º 2 (vigor 2012-03-08). The AIS may be off only outside national waters,
in exceptional circumstances, when the master deems it necessary for the vessel's safety or security. -/
def aisMayBeOff (inNationalWaters exceptional masterDeemsNecessary : Bool) : Bool :=
  !inNationalWaters && exceptional && masterDeemsNecessary

theorem ais_never_off_in_national_waters (e m : Bool) : aisMayBeOff true e m = false := by
  simp [aisMayBeOff]

theorem ais_15m_not_covered (c a b d : Bool) : mustCarryAIS c ⟨1500, a, b, d⟩ = false := by
  simp [mustCarryAIS]

/-! ## anexo art. 9 — VDR -/

/-- Source: DL 180/2004 [anexo] art. 9 n.º 1 (vigor 2012-03-08). VDR required on ships bound for a national port, under
the annex II section II rules (`annexRequires`). -/
def mustCarryVDR (boundForNationalPort annexRequires : Bool) : Bool := boundForNationalPort && annexRequires

structure AccidentCase where
  inNationalWaters : Bool
  involvesPTFlag : Bool
  safetyInvestigation : Bool
  dgamInquiry : Bool
  involvesOtherMSFlag : Bool
  otherMSRequests : Bool

/-- Source: DL 180/2004 [anexo] art. 9 n.º 2 (vigor 2012-03-08). Data go to the investigation body (Directive
2009/18/CE art. 8) for a safety investigation after an accident in national waters or involving a PT-flag ship. -/
def toInvestigationBody (c : AccidentCase) : Bool :=
  c.safetyInvestigation && (c.inNationalWaters || c.involvesPTFlag)

/-- Source: DL 180/2004 [anexo] art. 9 n.º 2 (vigor 2012-03-08). Data go to the local DGAM organ for an inquiry after
an accident in national waters. -/
def toDGAM (c : AccidentCase) : Bool := c.dgamInquiry && c.inNationalWaters

/-- Source: DL 180/2004 [anexo] art. 9 n.º 4 (vigor 2012-03-08). Other Member State whose flag ship is involved in the
n.º 2 accident, on request. -/
def toOtherMS (c : AccidentCase) : Bool :=
  (toInvestigationBody c || toDGAM c) && c.involvesOtherMSFlag && c.otherMSRequests

/-- Source: DL 180/2004 [anexo] art. 9 n.º 3 (vigor 2012-03-08). Results published within the 30 days after the
process is finalised. -/
def resultsPublishedInTime (finalised published : Date) : Prop :=
  finalised ≤ published ∧ published ≤ finalised.addDays 30

/-- An accident abroad involving a PT-flag ship: the investigation body gets the data, the DGAM does not. -/
theorem vdr_abroad_pt_flag (c : AccidentCase) (h1 : c.inNationalWaters = false) (h2 : c.involvesPTFlag = true)
    (h3 : c.safetyInvestigation = true) : toInvestigationBody c = true ∧ toDGAM c = false := by
  simp [toInvestigationBody, toDGAM, h1, h2, h3]

/-! ## anexo art. 11 — shipper's declaration -/

structure Declaration where
  annexI3 : Bool          -- a)
  safetyDataSheet : Bool  -- b)
  emergencyContact : Bool -- c)
  containerMarks : Bool   -- d)
  stowageStatement : Bool -- e)

structure Consignment where
  marpolAnnexI : Bool     -- substances of MARPOL annex I
  inTanksOrContainers : Bool
  inContainers : Bool

/-- Source: DL 180/2004 [anexo] art. 11 n.º 1 (vigor 2012-03-08). Contents required in the declaration: a), c) always;
b) for MARPOL annex I substances; d) for portable tanks/containers; e) for containers. -/
def declComplete (g : Consignment) (d : Declaration) : Bool :=
  d.annexI3 && d.emergencyContact && (!g.marpolAnnexI || d.safetyDataSheet) &&
    (!g.inTanksOrContainers || d.containerMarks) && (!g.inContainers || d.stowageStatement)

/-- Source: DL 180/2004 [anexo] art. 11 n.º 1 (vigor 2012-03-08). Dangerous/polluting goods may be delivered or loaded
in a national port (any ship size) only if a complete declaration was received before acceptance on board. -/
def mayLoad (g : Consignment) (d : Option Declaration) (receivedAt acceptedAt : Int) : Bool :=
  match d with
  | some d => declComplete g d && decide (receivedAt < acceptedAt)
  | none => false

/-- Source: DL 180/2004 [anexo] art. 11 n.º 2 (vigor 2012-03-08). Ships from outside the EU calling with dangerous or
polluting goods must hold a declaration with a), b), c). -/
def nonEUDeclOk (g : Consignment) (d : Declaration) : Bool :=
  d.annexI3 && d.emergencyContact && (!g.marpolAnnexI || d.safetyDataSheet)

/-- Source: DL 180/2004 [anexo] art. 11 n.º 6 (vigor 2012-03-08). The port authority keeps the declaration for at
least three months (from `start`, the date it holds it; the text gives no start). -/
def declRetentionOk (start keptUntil : Date) : Prop := addMonths start 3 ≤ keptUntil

theorem art11_n1_decl_suffices_n2 (g : Consignment) (d : Declaration) :
    declComplete g d = true → nonEUDeclOk g d = true := by
  simp only [declComplete, nonEUDeclOk, Bool.and_eq_true]; intro h; exact h.1.1

/-! ## anexo art. 12 — dangerous-goods notifications -/

/-- Source: DL 180/2004 [anexo] art. 12 n.º 1 (vigor 2012-03-08). Leaving a national port with dangerous or polluting
goods (any size): notify the port authority before departure. -/
def complies121 (departure t : Int) : Prop := t < departure

/-- Source: DL 180/2004 [anexo] art. 12 n.º 2 (vigor 2012-03-08). From outside the EU to a national port: at the latest
at departure from the loading port, or, if the destination is not known then, as soon as it is known. -/
def complies122 (departureLoading : Int) (destKnown : Bool) (knownAt t : Int) : Prop :=
  if destKnown then t ≤ departureLoading else t ≤ knownAt

/-- Source: DL 180/2004 [anexo] art. 12 n.º 3 (vigor 2012-03-08). Information kept at least one month after departure. -/
def art12RetentionOk (departure keptUntil : Date) : Prop := addMonths departure 1 ≤ keptUntil

/-! ## anexo art. 14 — exemptions for regular services -/

structure ExemptionCase where
  regularService : Bool
  /-- between national ports (n.º 1); otherwise international with a Member State (n.º 2) -/
  domestic : Bool
  /-- n.º 2: requested by, or to, the other Member State -/
  memberStateRequest : Bool
  plannedVoyageHours : Nat
  serviceStart : Date
  plannedServiceEnd : Date
  shipListKept : Bool        -- n.º 3 a)
  infoOnRequest : Bool       -- n.º 3 b)
  system24h : Bool           -- n.º 3 c)
  etaChangesNotified : Bool  -- n.º 3 d)

/-- Source: DL 180/2004 [anexo] art. 14 n.º 3 d) (vigor 2012-03-08). An ETA change (in minutes) must be notified when
it is three hours or more. -/
def etaChangeMustBeNotified (changeMinutes : Nat) : Bool := decide (180 ≤ changeMinutes)

/-- Source: DL 180/2004 [anexo] art. 14 n.º 4 (vigor 2012-03-08). A service is regular only if intended to operate for
at least one month. -/
def atLeastOneMonth (c : ExemptionCase) : Bool := decide (addMonths c.serviceStart 1 ≤ c.plannedServiceEnd)

/-- Source: DL 180/2004 [anexo] art. 14 n.ºs 1–3, 5 (vigor 2012-03-08). The DGRM may grant (and must withdraw when any
condition fails) the exemption from arts. 4 and 12: regular service of at least a month, domestic or with the other
Member State's request, programmed voyages of at most 12 h, and a)–d) cumulatively. -/
def exemptionAllowed (c : ExemptionCase) : Bool :=
  c.regularService && atLeastOneMonth c && (c.domestic || c.memberStateRequest) &&
    decide (c.plannedVoyageHours ≤ 12) &&
    c.shipListKept && c.infoOnRequest && c.system24h && c.etaChangesNotified

theorem exemption_13h_never (c : ExemptionCase) (h : 12 < c.plannedVoyageHours) :
    exemptionAllowed c = false := by
  simp [exemptionAllowed]; intros; omega

/-! ## anexo art. 25 — coimas -/

inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- n.º 1 a)–i) and n.º 2 a)–b). -/
inductive Offence
  | n1a | n1b | n1c | n1d | n1e | n1f | n1g | n1h | n1i
  | n2a | n2b
  deriving DecidableEq, Repr

def Offence.inN1 : Offence → Bool
  | .n2a | .n2b => false
  | _ => true

structure Frame where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- Source: DL 180/2004 [anexo] art. 25 n.ºs 1–3 (vigor 2012-03-08). Frames in cents: n.º 1 2 200–3 700 € (natural) and
10 000–44 000 € (legal); n.º 2 400–2 500 € and 2 500–30 000 €; negligence halves both limits. -/
def frame (o : Offence) (p : Person) (negligent : Bool) : Frame :=
  let f : Frame := match o.inN1, p with
    | true, .natural => ⟨220000, 370000⟩
    | true, .legal => ⟨1000000, 4400000⟩
    | false, .natural => ⟨40000, 250000⟩
    | false, .legal => ⟨250000, 3000000⟩
  if negligent then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: DL 180/2004 [anexo] art. 25 n.º 4 (vigor 2012-03-08). Attempt: the consummated frame, "especialmente
atenuada" (the flag; the attenuation rule is outside this batch). -/
def attemptFrame (o : Offence) (p : Person) (negligent : Bool) : Frame × Bool := (frame o p negligent, true)

inductive Instructor | dgrm | portAuthority
  deriving DecidableEq, Repr

/-- Source: DL 180/2004 [anexo] art. 25 n.º 5 (vigor 2012-03-08). Instruction and decision: DGRM, except n.º 1 a)
(port authority). -/
def instructor : Offence → Instructor
  | .n1a => .portAuthority
  | _ => .dgrm

/-- Source: DL 180/2004 [anexo] art. 25 n.º 6 (vigor 2012-03-08). Split (milli-percent): State 60 %, instructing entity
25 %, entity raising the auto 10 %, DGRM 5 %. -/
def shareState : Rate := 60000
/-- Source: DL 180/2004 [anexo] art. 25 n.º 6 b) (vigor 2012-03-08). -/
def shareInstructor : Rate := 25000
/-- Source: DL 180/2004 [anexo] art. 25 n.º 6 c) (vigor 2012-03-08). -/
def shareAuto : Rate := 10000
/-- Source: DL 180/2004 [anexo] art. 25 n.º 6 d) (vigor 2012-03-08). -/
def shareDGRM : Rate := 5000

/-- DGRM's total share in milli-percent, given who instructs and whether DGRM raised the auto. -/
def dgrmTotalShare (o : Offence) (dgrmRaisedAuto : Bool) : Rate :=
  shareDGRM + (if instructor o = .dgrm then shareInstructor else 0) + (if dgrmRaisedAuto then shareAuto else 0)

theorem art25_shares_sum : shareState + shareInstructor + shareAuto + shareDGRM = 100000 := by decide

theorem art25_dgrm_share (o : Offence) (h : o ≠ .n1a) : dgrmTotalShare o false = 30000 := by
  cases o <;> simp_all [dgrmTotalShare, instructor, shareDGRM, shareInstructor]

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–3 (vigor 2002-01-01). RGCO default limits (cents): natural 3,74–3 740,98 €,
legal max 44 891,81 €; negligence maxima 1 870,49 € and 22 445,91 €. -/
def rgcoMinNat : Nat := 374
/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). -/
def rgcoMaxNat : Nat := 374098
/-- Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). -/
def rgcoMaxLeg : Nat := 4489181
/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). -/
def rgcoNegMaxNat : Nat := 187049
/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). -/
def rgcoNegMaxLeg : Nat := 2244591

/-- Every art. 25 frame lies within the RGCO art. 17 default limits, with and without negligence, and is non-empty. -/
theorem art25_within_rgco17 (o : Offence) (p : Person) (neg : Bool) :
    let f := frame o p neg
    f.min ≤ f.max ∧
    (p = .natural → rgcoMinNat ≤ f.min ∧ f.max ≤ (if neg then rgcoNegMaxNat else rgcoMaxNat)) ∧
    (p = .legal → f.max ≤ (if neg then rgcoNegMaxLeg else rgcoMaxLeg)) := by
  cases o <;> cases p <;> cases neg <;> decide

end Law.Acts.DL_180_2004.P007
