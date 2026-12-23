import Law.Common
import Law.Prazos.Counting

/-!
# DL 30/2002, anexo (type-approval of two- and three-wheel motor vehicles and quadricycles), batch 007

## Articles formalized (all from the anexo, the Regulamento)
* art. 1 — scope: the vehicles covered and the exclusions a)–h) of n.º 3 (`inScope`).
* art. 2 — classification L1e–L7e (`isL1e` … `isL7e`).
* art. 3 — n.º 1/2 model and variant grouping (20 % / 30 % spreads), n.º 3 version, n.º 8 dual wheels.
* art. 8, 13 n.º 8, 15 n.º 3, 19 n.º 2 — the one-month notification periods; art. 15 n.º 2 six-month control;
  art. 16 six-month maximum ban; art. 19 n.º 1 a) small series (≤ 200/year), n.º 3 title, n.º 4 four-year validity;
  art. 19-A twelve-month window and three-month decision; art. 13 n.º 7 reference-number rule.
* art. 24 — speedometer dial graduation (n.º 2) and the accuracy relation (n.º 3 g), h)).

## Modelling choices
* Units: speed km/h, cylinder capacity cm³, power in W (4 kW = 4000), mass kg (excluding batteries, as art. 2
  n.º 2 says), wheel-pair distance mm. Art. 24 n.º 3 speeds are in tenths of km/h so that 0,1·V₂ is exact.
* `wheels` is the effective wheel count after art. 3 n.º 8 (dual wheels < 460 mm apart count as one); a side-car is a
  separate flag (art. 2 n.º 1 d)). One `powerW` field stands for the power measure each alínea names for the engine
  type ("potência nominal máxima contínua" for electric, "potência útil máxima" otherwise).
* L1e is not required to lack a side-car (the text does not say so); L3e/L4e split on the side-car.
* Mixed propulsion (art. 3 n.º 9) is not modelled in the classification: the text gives no rule for it.
* Art. 13 n.º 7 "com excepção dos n.os 19.1 e 45 a 51, inclusive": read as entry 19.1 and every entry whose main
  number is 45..51 (sub-entries included).
* Month periods use `Law.Prazos.addMonths` (CC 279 c) style end-of-month clamp); the Regulamento says nothing on
  counting, so this is a reading.
* Judgment-based items are `Bool` inputs: "comprometem a segurança" (art. 16), "o mais brevemente possível"
  (art. 8 n.º 3), the reasons for a 19-A request.

## Findings
* Art. 2 n.º 1 gives no category to an electric vehicle of more than 4 kW with a design speed up to
  45 km/h, though art. 1 n.º 1 brings «qualquer veículo a motor de duas ou três rodas» into scope.
  L1e and L2e stop at 4 kW; L3e, L4e and L5e need more than 50 cm3 «para os motores de combustão
  interna» or more than 45 km/h. `electric_two_wheeler_unclassified` proves it for two wheels; for
  three wheels it follows from `isL2e` and `isL5e`. The gap is only in the categories for type
  approval: the Código da Estrada (Lei 72/2013, art. 107 n.º 1) calls motociclo the two-wheeler
  «cuja potência máxima exceda 4 kW», but assigns no such category. The European rules on type
  approval are not in the DB and were not checked.
* Art. 2 n.º 2 (depends on the reading): by the numbers alone (mass, speed, engine), a light
  quadricycle L6e of up to 4 kW also meets the limits of L7e (`l6e_l7e_numeric_limits_overlap`),
  while art. 3 n.º 1 a) wants the vehicles of a model to belong «a uma única categoria». In the
  other reading there is no overlap: L6e must meet the technical requirements of L2e and L7e those
  of L5e, which the model does not encode, and L6e is the special category (DL 145/2000 art. 2 n.º
  2 divides the quadricycles into «Quadriciclos ligeiros» and «Quadriciclos motociclos»).

## Notes (not findings)
* Art. 24 n.º 3 a) "repetido com cada tipo de velocidade" is evidently "tipo de pneumático"; drafting slip.
* Art. 24 n.º 3 g) is implied by h) at the test speeds (`accuracy_h_implies_g`); g) adds a rule only at other speeds.
* Art. 24 n.º 2 c) "o valor deve ser de 10 mph ou 20 mph" is read as the numbered interval being 10 or 20 mph.
* Art. 19 n.º 4: the start date ("data em que a legislação nacional deva dar cumprimento") is a parameter.
* Art. 19-A n.º 1 unit limits come from anexo VI-B (not in this batch): a parameter.
* `asymmetric_trike_unclassified_if_not_sidecar` is not a finding by itself. L5e needs «três rodas
  simetricamente dispostas», but alínea d) gives a category (L4e) to the motorcycle «com side-car»,
  which the model keeps as two wheels and a flag. Whether another asymmetric three-wheeler is left
  without category depends on what counts as a side-car, which arts. 1 to 3 do not define.

## Left out
* Art. 3 n.os 4–7, 10, 11 (pure definitions), art. 13 n.os 1–6 and art. 15 n.os 1, 4 (procedure),
  art. 24 n.º 3 a)–f) test conditions other than the accuracy relation (only the 0,5 % instrument precision and
  roller diameters are encoded).
-/

namespace Law.Acts.DL_30_2002.P007

open Law

/-! ## Art. 2 — classification -/

inductive Engine | spark | otherICE | electric
  deriving DecidableEq, Repr

def Engine.isICE : Engine → Bool
  | .electric => false
  | _ => true

structure Vehicle where
  wheels : Nat        -- effective count after art. 3 n.º 8
  sidecar : Bool
  symmetric : Bool    -- three wheels "simetricamente dispostas"
  engine : Engine
  cc : Nat            -- cm³
  powerW : Nat        -- W
  vmax : Nat          -- maximum design speed, km/h
  massKg : Nat        -- unladen mass excluding batteries
  goods : Bool        -- designed for goods transport (L7e 550 kg ceiling)
  deriving DecidableEq, Repr

/-- Source: DL 30/2002 [anexo] art. 2 n.º 1 a) (vigor 2003-10-04). L1e moped: two wheels, ≤ 45 km/h, ICE ≤ 50 cm³ or electric ≤ 4 kW. -/
def isL1e (v : Vehicle) : Bool :=
  v.wheels == 2 && decide (v.vmax ≤ 45) &&
    (match v.engine with
     | .electric => decide (v.powerW ≤ 4000)
     | _ => decide (v.cc ≤ 50))

/-- Source: DL 30/2002 [anexo] art. 2 n.º 1 b) (vigor 2003-10-04). L2e: three wheels, ≤ 45 km/h, spark ≤ 50 cm³, other ICE or electric ≤ 4 kW. -/
def isL2e (v : Vehicle) : Bool :=
  v.wheels == 3 && decide (v.vmax ≤ 45) &&
    (match v.engine with
     | .spark => decide (v.cc ≤ 50)
     | _ => decide (v.powerW ≤ 4000))

/-- "cilindrada superior a 50 cm3, para os motores de combustão interna, e ou ... velocidade ... superior a 45 km/h". -/
def motoCriterion (v : Vehicle) : Bool :=
  (v.engine.isICE && decide (50 < v.cc)) || decide (45 < v.vmax)

/-- Source: DL 30/2002 [anexo] art. 2 n.º 1 c) (vigor 2003-10-04). L3e motorcycle without side-car. -/
def isL3e (v : Vehicle) : Bool := v.wheels == 2 && !v.sidecar && motoCriterion v

/-- Source: DL 30/2002 [anexo] art. 2 n.º 1 d) (vigor 2003-10-04). L4e motorcycle with side-car. -/
def isL4e (v : Vehicle) : Bool := v.wheels == 2 && v.sidecar && motoCriterion v

/-- Source: DL 30/2002 [anexo] art. 2 n.º 1 e) (vigor 2003-10-04). L5e tricycle: three symmetric wheels, > 50 cm³ ICE and/or > 45 km/h. -/
def isL5e (v : Vehicle) : Bool := v.wheels == 3 && v.symmetric && motoCriterion v

/-- Source: DL 30/2002 [anexo] art. 2 n.º 2 a) (vigor 2003-10-04). L6e light quadricycle: ≤ 350 kg, ≤ 45 km/h, engine limits i)–iii). -/
def isL6e (v : Vehicle) : Bool :=
  v.wheels == 4 && decide (v.massKg ≤ 350) && decide (v.vmax ≤ 45) &&
    (match v.engine with
     | .spark => decide (v.cc ≤ 50)
     | _ => decide (v.powerW ≤ 4000))

/-- Source: DL 30/2002 [anexo] art. 2 n.º 2 b) (vigor 2003-10-04). L7e quadricycle: ≤ 400 kg (550 kg goods), ≤ 15 kW. -/
def isL7e (v : Vehicle) : Bool :=
  v.wheels == 4 && decide (v.massKg ≤ (if v.goods then 550 else 400)) && decide (v.powerW ≤ 15000)

def classified (v : Vehicle) : Bool :=
  isL1e v || isL2e v || isL3e v || isL4e v || isL5e v || isL6e v || isL7e v

/-- For combustion-engined two-wheelers without side-car the split L1e / L3e is exhaustive and exclusive. -/
theorem ice_two_wheeler_exactly_one (v : Vehicle) (hw : v.wheels = 2) (hs : v.sidecar = false)
    (he : v.engine ≠ .electric) : (isL1e v = true) ≠ (isL3e v = true) := by
  cases v with
  | mk w s sy e cc p vm m g =>
    simp only at hw hs he
    subst hw; subst hs
    cases e with
    | electric => exact absurd rfl he
    | spark =>
      simp only [isL1e, isL3e, motoCriterion, Engine.isICE]
      by_cases h1 : vm ≤ 45 <;> by_cases h2 : cc ≤ 50 <;> simp [h1, h2] <;> omega
    | otherICE =>
      simp only [isL1e, isL3e, motoCriterion, Engine.isICE]
      by_cases h1 : vm ≤ 45 <;> by_cases h2 : cc ≤ 50 <;> simp [h1, h2] <;> omega

/-- **Finding.** An electric two-wheeler above 4 kW whose design speed is ≤ 45 km/h is in scope
(art. 1 n.º 1) but fits no category of art. 2: not L1e (power), not L3e/L4e (no cylinder capacity,
speed ≤ 45). -/
theorem electric_two_wheeler_unclassified (v : Vehicle) (hw : v.wheels = 2) (he : v.engine = .electric)
    (hp : 4000 < v.powerW) (hv : v.vmax ≤ 45) : classified v = false := by
  cases v with
  | mk w s sy e cc p vm m g =>
    simp only at hw he hp hv
    subst hw; subst he
    simp [classified, isL1e, isL2e, isL3e, isL4e, isL5e, isL6e, isL7e, motoCriterion, Engine.isICE]
    omega

/-- An asymmetric three-wheeler with a > 50 cm³ engine is neither L2e (cylinder/power limits) nor
L5e («simetricamente dispostas»). A motorcycle with side-car is not this case: it is L4e, with
`wheels = 2`. -/
theorem asymmetric_trike_unclassified_if_not_sidecar (v : Vehicle) (hw : v.wheels = 3)
    (hs : v.symmetric = false) (he : v.engine = .spark) (hc : 50 < v.cc) :
    classified v = false := by
  cases v with
  | mk w s sy e cc p vm m g =>
    simp only at hw hs he hc
    subst hw; subst hs; subst he
    simp [classified, isL1e, isL2e, isL3e, isL4e, isL5e, isL6e, isL7e]
    omega

/-- **Finding, depends on the reading.** Every L6e vehicle with power ≤ 4 kW (all non-spark L6e)
also meets the numeric limits of L7e. The technical requirements of L2e and L5e, which may set the
two apart, are not modelled. -/
theorem l6e_l7e_numeric_limits_overlap (v : Vehicle) (h6 : isL6e v = true)
    (hp : v.powerW ≤ 4000) : isL7e v = true := by
  cases v with
  | mk w s sy e cc p vm m g =>
    simp only at hp
    simp only [isL6e, isL7e, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h6 ⊢
    obtain ⟨⟨⟨hw, hm⟩, _⟩, _⟩ := h6
    refine ⟨⟨hw, ?_⟩, by omega⟩
    cases g <;> simp <;> omega

/-- An overlap in the numbers only: a 300 kg, 45 km/h, 3 kW electric quadricycle is within the
numeric limits of both categories. The technical requirements are not modelled. -/
example : isL6e ⟨4, false, true, .electric, 0, 3000, 45, 300, false⟩ = true ∧
    isL7e ⟨4, false, true, .electric, 0, 3000, 45, 300, false⟩ = true := by decide

/-! ## Art. 1 — scope -/

structure ScopeFacts where
  forPedestrianControl : Bool   -- b) condução apeada
  forDisabled : Bool            -- c)
  forCompetition : Bool         -- d)
  alreadyRegistered : Bool      -- e) matriculado à data de entrada em vigor
  agricultural : Bool           -- f)
  offRoadRecreationTrike1F2R : Bool  -- g) three wheels, one front two rear, primarily off-road recreation
  pedalAssisted : Bool          -- h)
  assistCutoffKmh : Nat         -- h) speed at which assistance is cut
  cutsWhenNotPedalling : Bool   -- h) "ou antes, se o ciclista deixar de pedalar"
  deriving DecidableEq, Repr

/-- Source: DL 30/2002 [anexo] art. 1 n.º 3 h) (vigor 2003-10-04). Pedal-assisted cycle: ≤ 0,25 kW continuous, assistance cut by 25 km/h or on stopping pedalling. -/
def isPedelec (v : Vehicle) (f : ScopeFacts) : Bool :=
  f.pedalAssisted && v.engine == .electric && decide (v.powerW ≤ 250) &&
    decide (f.assistCutoffKmh ≤ 25) && f.cutsWhenNotPedalling

/-- Source: DL 30/2002 [anexo] art. 1 n.º 1, n.º 2, n.º 3 (vigor 2003-10-04). The Regulamento applies to two- and
three-wheel motor vehicles and to quadricycles, except the vehicles in n.º 3 a)–h) (a: design speed ≤ 6 km/h). -/
def inScope (v : Vehicle) (f : ScopeFacts) : Bool :=
  (v.wheels == 2 || v.wheels == 3 || (v.wheels == 4 && (isL6e v || isL7e v))) &&
  !(decide (v.vmax ≤ 6) || f.forPedestrianControl || f.forDisabled || f.forCompetition ||
    f.alreadyRegistered || f.agricultural || f.offRoadRecreationTrike1F2R || isPedelec v f)

/-- Source: DL 30/2002 [anexo] art. 1 n.º 3 (vigor 2003-10-04). Components for excluded vehicles are still covered
when intended for mounting on covered vehicles ("salvo se se destinarem a serem montados..."). -/
def componentInScope (forExcludedVehicleOnly : Bool) (alsoForCoveredVehicle : Bool) : Bool :=
  !forExcludedVehicleOnly || alsoForCoveredVehicle

/-- Source: DL 30/2002 [anexo] art. 1 n.º 4 (vigor 2003-10-04). Individual approvals are outside the Regulamento, but a
component approval granted under it must be accepted in them. -/
def individualApprovalMustAccept (componentApprovedUnderRegulamento : Bool) : Bool :=
  componentApprovedUnderRegulamento

/-! ## Art. 3 — model, variant, version, dual wheels -/

/-- Spread between the lowest and highest value of the group, as a percentage of the lowest, is ≤ `pct`. -/
def spreadOk (pct lo hi : Nat) : Bool := decide (lo ≤ hi) && decide (100 * (hi - lo) ≤ pct * lo)

structure Version where
  bodyForm : Nat
  massRunning : Nat
  massMaxTech : Nat
  cycle : Nat           -- two/four-stroke, spark/compression
  cc : Nat
  cylinders : Nat       -- number and layout code
  powerW : Nat
  electricMode : Nat
  gearbox : Nat
  deriving DecidableEq, Repr

def minMax (f : Version → Nat) (vs : List Version) : Nat × Nat :=
  (vs.foldl (fun a v => min a (f v)) (vs.head?.map f |>.getD 0),
   vs.foldl (fun a v => max a (f v)) 0)

def sameAll (f : Version → Nat) (vs : List Version) : Bool :=
  match vs with
  | [] => true
  | v :: rest => rest.all (fun w => f w == f v)

/-- Source: DL 30/2002 [anexo] art. 3 n.º 2 (vigor 2003-10-04). A group of versions forms one variant: same body,
cycle, cylinders, electric mode, gearbox; mass spreads ≤ 20 % and cc / power spreads ≤ 30 % of the lowest value. -/
def isVariant (vs : List Version) : Bool :=
  sameAll (·.bodyForm) vs && sameAll (·.cycle) vs && sameAll (·.cylinders) vs &&
  sameAll (·.electricMode) vs && sameAll (·.gearbox) vs &&
  (let p := minMax (·.massRunning) vs; spreadOk 20 p.1 p.2) &&
  (let p := minMax (·.massMaxTech) vs; spreadOk 20 p.1 p.2) &&
  (let p := minMax (·.cc) vs; spreadOk 30 p.1 p.2) &&
  (let p := minMax (·.powerW) vs; spreadOk 30 p.1 p.2)

/-- Source: DL 30/2002 [anexo] art. 3 n.º 1 (vigor 2003-10-04). Same model: one category, same manufacturer, frame,
propulsion principle and manufacturer type designation. -/
def sameModel (cat1 cat2 mfr1 mfr2 frame1 frame2 prop1 prop2 type1 type2 : Nat) : Bool :=
  cat1 == cat2 && mfr1 == mfr2 && frame1 == frame2 && prop1 == prop2 && type1 == type2

/-- Source: DL 30/2002 [anexo] art. 3 n.º 3 (vigor 2003-10-04). A version states exactly one value for running mass,
maximum mass, net power and cylinder capacity, and one set of anexo VI-A test results. -/
def isVersion (nMassRunning nMassMax nPower nCc nTestSets : Nat) : Bool :=
  nMassRunning == 1 && nMassMax == 1 && nPower == 1 && nCc == 1 && nTestSets == 1

/-- The 20 % spread is not transitive: two acceptable pairs need not form one variant. -/
theorem spread_not_transitive :
    spreadOk 20 100 120 = true ∧ spreadOk 20 120 144 = true ∧ spreadOk 20 100 144 = false := by decide

/-- Source: DL 30/2002 [anexo] art. 3 n.º 8 (vigor 2003-10-04). Two wheels on one axle with contact centres < 460 mm apart count as one. -/
def isDualWheel (distMm : Nat) : Bool := decide (distMm < 460)

/-- Effective wheel count: each wheel position is a single wheel (`none`) or a pair at the given distance. -/
def effectiveWheels (positions : List (Option Nat)) : Nat :=
  positions.foldl (fun n p => match p with
    | none => n + 1
    | some d => if isDualWheel d then n + 1 else n + 2) 0

example : effectiveWheels [none, some 459] = 2 ∧ effectiveWheels [none, some 460] = 3 := by decide

/-! ## Notification and control periods (arts. 8, 13, 15, 16, 19, 19-A) -/

/-- Source: DL 30/2002 [anexo] art. 8 n.º 1 (vigor 2003-10-04). DGV sends each vehicle type-approval certificate
(granted or refused) to the other Member States within one month. -/
def art8Deadline (decision : Date) : Date := Law.Prazos.addMonths decision 1

def onTime (deadline sent : Date) : Bool := decide (sent ≤ deadline)

/-- Source: DL 30/2002 [anexo] art. 8 n.º 2 (vigor 2003-10-04). The monthly list of system/component approvals
granted or refused in month `m` of year `y`; it covers exactly the decisions dated in that month. -/
def inMonthlyList (y m : Nat) (decision : Date) : Bool := decision.y == y && decision.m == m

/-- Source: DL 30/2002 [anexo] art. 8 n.º 3 (vigor 2003-10-04). On request, a copy is sent "o mais brevemente possível" (judgment input). -/
def art8n3Complied (requested sentAsSoonAsPossible : Bool) : Bool := !requested || sentAsSoonAsPossible

/-- Coordinates of a certificate-of-conformity entry, e.g. 19.1 = ⟨19, 1⟩, 45 = ⟨45, 0⟩. -/
structure Entry where
  main : Nat
  sub : Nat
  deriving DecidableEq, Repr

def entryExempt (e : Entry) : Bool := (e.main == 19 && e.sub == 1) || (45 ≤ e.main && e.main ≤ 51)

/-- Source: DL 30/2002 [anexo] art. 13 n.º 7 (vigor 2003-10-04). The information-document reference number changes
only if the changes require amending at least one anexo IV entry other than 19.1 and 45 to 51. -/
def referenceNumberMustChange (changedEntries : List Entry) : Bool :=
  changedEntries.any (fun e => !entryExempt e)

/-- Source: DL 30/2002 [anexo] art. 13 n.º 8 (vigor 2003-10-04). Cessation of production: notify other Member States within one month. -/
def art13n8Deadline (cessation : Date) : Date := Law.Prazos.addMonths cessation 1

/-- Source: DL 30/2002 [anexo] art. 13 n.º 2, n.º 6 (vigor 2003-10-04). The holder must notify DGV of final
cessation or of any change to the information document, when DGV issued the approval. -/
def mustNotifyDGV (dgvIssued ceasedOrChanged : Bool) : Bool := dgvIssued && ceasedOrChanged

/-- Source: DL 30/2002 [anexo] art. 15 n.º 2 (vigor 2003-10-04). Conformity control within six months of receipt of the request. -/
def art15ControlDeadline (receipt : Date) : Date := Law.Prazos.addMonths receipt 6

/-- Source: DL 30/2002 [anexo] art. 15 n.º 3 (vigor 2003-10-04). Withdrawal of an approval, with reasons, notified within one month. -/
def art15WithdrawalDeadline (withdrawal : Date) : Date := Law.Prazos.addMonths withdrawal 1

/-- Source: DL 30/2002 [anexo] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). DGV may ban entry into service/use of an
approved type that endangers road safety, for at most six months; the reasoned decision goes "imediatamente" to the
Commission and Member States. -/
def art16BanLawful (endangersSafety notifiedImmediately : Bool) (start stop : Date) : Bool :=
  endangersSafety && notifiedImmediately && decide (start ≤ stop) &&
    decide (stop ≤ Law.Prazos.addMonths start 6)

/-- Source: DL 30/2002 [anexo] art. 19 n.º 1 (vigor 2003-10-04). Exemption from specific-directive requirements:
small series ≤ 200 units per year per type, or armed forces, security forces, civil protection. -/
def art19Exemptable (unitsPerYear : Nat) (forForces : Bool) : Bool :=
  decide (unitsPerYear ≤ 200) || forForces

theorem small_series_cliff : art19Exemptable 200 false = true ∧ art19Exemptable 201 false = false := by decide

/-- Source: DL 30/2002 [anexo] art. 19 n.º 2 (vigor 2003-10-04). Exemptions notified within one month of grant; the other States decide within three months. -/
def art19NotifyDeadline (grant : Date) : Date := Law.Prazos.addMonths grant 1

/-- Source: DL 30/2002 [anexo] art. 19 n.º 2 (vigor 2003-10-04). Period for the other Member States' acceptance decision, counted from the notification. -/
def art19AcceptanceDeadline (notified : Date) : Date := Law.Prazos.addMonths notified 3

/-- Source: DL 30/2002 [anexo] art. 19 n.º 3 (vigor 2003-10-04). Certificates for exempted vehicles may not be titled 'certificado de homologação CE'. -/
def art19TitleOk (exempted : Bool) (title : String) : Bool :=
  !exempted || title != "certificado de homologação CE"

/-- Source: DL 30/2002 [anexo] art. 19 n.º 4 (vigor 2003-10-04). National certificates issued before 27 June 1999
stay valid for four years from the date national law had to comply with the directives (parameter). -/
def art19NationalCertValid (issued complianceDate today : Date) : Bool :=
  decide (issued < ⟨1999, 6, 27⟩) && decide (today < Law.Prazos.addMonths complianceDate 48)

/-- Source: DL 30/2002 [anexo] art. 19 n.º 6, n.º 7 (vigor 2003-10-04). Vehicles put on the market under the
derogation may be used without time limit; components for them have no time limit either. -/
def art19UseAllowed (placedDuringPeriod : Bool) : Bool := placedDuringPeriod

/-- Source: DL 30/2002 [anexo] art. 19-A n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2005-01-15). End-of-series derogation:
on the manufacturer's request, a new vehicle of a type whose approval expired may be registered within 12 months of
expiry, if it was in the Community with a CoC issued while the approval was valid, not yet registered, and within
the authorised number of units (anexo VI-B, parameter). -/
def art19ARegistrable (requested authorised inCommunity validCoCWhenIssued : Bool)
    (expiry registration : Date) (unitsSoFar unitsAuthorised : Nat) : Bool :=
  requested && authorised && inCommunity && validCoCWhenIssued &&
    decide (expiry ≤ registration) && decide (registration ≤ Law.Prazos.addMonths expiry 12) &&
    decide (unitsSoFar < unitsAuthorised)

/-- Source: DL 30/2002 [anexo] art. 19-A n.º 5 (vigor 2005-01-15). DGV decides within three months whether to authorise, and for how many units. -/
def art19ADecisionDeadline (request : Date) : Date := Law.Prazos.addMonths request 3

example : art19ARegistrable true true true true ⟨2024, 1, 31⟩ ⟨2025, 1, 31⟩ 0 10 = true ∧
    art19ARegistrable true true true true ⟨2024, 1, 31⟩ ⟨2025, 2, 1⟩ 0 10 = false := by decide

/-! ## Art. 24 — speedometer -/

inductive SpeedoClass | motoOrTrike | moped
  deriving DecidableEq, Repr

def allowedStep (s : Nat) : Bool := s == 1 || s == 2 || s == 5 || s == 10

/-- Source: DL 30/2002 [anexo] art. 24 n.º 1, n.º 2 a), b) (vigor 1900-01-01). Dial graduation: scale step 1/2/5/10
km/h; motorcycles/tricycles numbered every ≤ 20 km/h (≤ 30 km/h if top value > 200); mopeds top value ≤ 80 km/h,
numbered every ≤ 10 km/h, 45 km/h (25 for reduced-performance mopeds) clearly marked; range covers the
manufacturer's maximum speed. -/
def dialOk (c : SpeedoClass) (top step numberInterval vmaxMfr : Nat) (marksRef reducedPerf : Bool) : Bool :=
  allowedStep step && decide (vmaxMfr ≤ top) &&
  match c with
  | .motoOrTrike => decide (numberInterval ≤ (if top ≤ 200 then 20 else 30))
  | .moped => decide (top ≤ 80) && decide (numberInterval ≤ 10) && marksRef &&
      decide ((if reducedPerf then 25 else 45) ≤ top)

/-- Source: DL 30/2002 [anexo] art. 24 n.º 2 c) (vigor 1900-01-01). Imperial markets: mph scale step 1/2/5/10, numbered interval 10 or 20 mph. -/
def mphDialOk (imperialMarket : Bool) (step numberInterval : Nat) : Bool :=
  !imperialMarket || (allowedStep step && (numberInterval == 10 || numberInterval == 20))

/-- The moped dial ceiling (80 km/h) never conflicts with n.º 1: every L1e/L2e has design speed ≤ 45 km/h, so a
dial topping at 80 with steps of 10 and a 45 mark satisfies both. -/
theorem moped_dial_always_possible (v : Vehicle) (h : isL1e v = true ∨ isL2e v = true) :
    dialOk .moped 80 10 10 v.vmax true false = true := by
  have hv : v.vmax ≤ 45 := by
    rcases h with h | h
    · simp only [isL1e, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1.2
    · simp only [isL2e, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1.2
  simp [dialOk, allowedStep]; omega

/-- Source: DL 30/2002 [anexo] art. 24 n.º 3 g), h) (vigor 1900-01-01). Accuracy at the anexo VII test speeds, speeds
in tenths of km/h: indicated V₁ never below real V₂, and V₁ − V₂ ≤ 0,1·V₂ + 4 km/h. -/
def accuracyOk (v1 v2 : Nat) : Bool := decide (v2 ≤ v1) && decide (10 * (v1 - v2) ≤ v2 + 400)

/-- Source: DL 30/2002 [anexo] art. 24 n.º 3 f) (vigor 1900-01-01). Test rig: instrument precision 0,5 % (in
milli-percent ≤ 500); rollers ≥ 2 m, or ≥ 400 mm for moped speedometers. -/
def rigOk (precisionMilliPct rollerMm : Nat) (onRollers moped : Bool) : Bool :=
  decide (precisionMilliPct ≤ 500) && (!onRollers || decide ((if moped then 400 else 2000) ≤ rollerMm))

/-- Indication g) ("nunca inferior à velocidade real") is already contained in h) at the test speeds. -/
theorem accuracy_h_implies_g (v1 v2 : Nat) (h : accuracyOk v1 v2 = true) : v2 ≤ v1 := by
  simp only [accuracyOk, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1

/-- The tolerated over-reading grows with real speed: whatever passes at V₂ passes at any higher V₂ with the same
absolute error. -/
theorem accuracy_tolerance_monotone (v2 e k : Nat) (h : accuracyOk (v2 + e) v2 = true) :
    accuracyOk (v2 + k + e) (v2 + k) = true := by
  simp only [accuracyOk, Bool.and_eq_true, decide_eq_true_eq] at h ⊢; omega

/-- At 50 km/h real (500 tenths) the indicated speed may range from 50 to 59 km/h. -/
example : accuracyOk 590 500 = true ∧ accuracyOk 591 500 = false := by decide

end Law.Acts.DL_30_2002.P007
