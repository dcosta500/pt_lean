import Law.Common

/-!
# Decreto-Lei n.º 2/98, anexo (Código da Estrada, text of 1998): drivers' duties, two-wheelers, animals, pedestrians,
# vehicle definitions — batch 004

## Articles formalized
Art. 81 (alcohol and drugs), 82 (belts and helmets), 84 (earphones, speed-trap detectors), 85 (documents), 86 (lenses),
87 (forced stop), 88 (warning triangle), 89 (identification after an accident), 90 (rules for two-wheelers),
91 (passengers), 92 (cargo), 94 (lights failure), 97 (animals), 99 to 103 (pedestrians and drivers towards pedestrians),
105 (automóvel), 106 (classes and types), 107 (motociclo, ciclomotor, four-wheelers up to 400 kg), 110 (trailers),
113 (trailer and sidecar of two-wheelers), 114 (vehicle characteristics, approval, sanction).

## Modelling choices and readings
* Money is in escudos, as written (`20000$00` = 20 000). No conversion to euro: the rate is not in the text. A coima is a
  `Frame` (minimum, maximum). Each article yields `Option Frame`: `none` when there is no breach.
* Facts left to judgment (control of the animals, "prudência", "perigo de acidente", objects that "prejudiquem a condução")
  are `Bool` inputs. Rules that the text sends to a regulation (belts, the 30 m and 100 m of the sign are in the text, but
  not the sign itself) are inputs or are left out.
* Alcohol is measured in thousandths of g/l (0,5 g/l = 500). Breath alcohol (TAE) is in hundredths of mg/l, so that the
  conversion of art. 81 n.º 3 is the exact product `23 * tae` (1 mg/l = 2,3 g/l).
* Art. 81 n.º 2: the medical report is an alternative way of being "sob influência", independent of the measured rate. The
  higher frame of n.º 4 depends on the measured rate only (a report cannot raise the frame). Alcohol and drugs together
  are not addressed by the text; each gives its own frame.
* Art. 85: the documents of n.º 1 are required of drivers of motor vehicles (here: automóvel, motociclo, ciclomotor,
  tractor, other motor vehicle). N.º 2 applies to the kinds it names, among them the reboque, which is not a motor
  vehicle: for a reboque only the n.º 2 documents are required of its own account. N.º 3 applies to velocípedes and animal
  traction. The "oito dias" are counted in days from the notice (`presentedDays ≤ 8`); the authority indicated by the
  agent is assumed.
* Art. 87 n.º 4: "se outra não for especialmente aplicável" is the input `otherSpecialCoima`; when true this frame is
  not applied.
* Art. 88 n.º 2 b): "na faixa de rodagem ou na berma" is read as applying to the immobilised vehicle too (otherwise a car
  parked in a car park at night would need the sign). "Pavimento" of alínea a) is the roadway. The sign must be placed
  correctly (n.º 3) whenever it is placed, not only when it is obligatory.
* Art. 99 and 100: the places of n.º 1 are `designated` (passeios, pistas, passagens destinados aos peões), `verge`
  (berma), `roadway` and `track` (pistas of art. 78). Case b) of n.º 2 is "no designated place and no verge usable".
  The exception of n.º 4 for "cortejo ou formação organizada" is applied without requiring the lights of art. 102.
  Art. 100 n.º 1 (keep right) is applied only to designated places.
* Art. 106 n.º 2: the types are assigned in the order special, tractor, mixed, passengers, goods (a vehicle can satisfy
  several definitions literally).
* Art. 107: four wheels and tara up to 400 kg is a motociclo or ciclomotor "nos termos a fixar em regulamento": the
  regulation's choice is an input. A propulsion motor is needed for both categories (the second limb of n.º 1, "exceda a
  velocidade de 45 km/h", is read with a motor).
* Art. 110 n.º 8: the exceptions are applied as they fit each rule: the baggage trailer only lifts n.º 7; tourist trains and
  agricultural tractors under a local regulation lift both n.º 6 and n.º 7.
* Art. 114 n.º 3: the vehicles subject to approval are listed in the text; the rules of approval are in regulations.

## Findings
None. Arts. 106 and 107 are formalized here in the wording of 1998. Later wordings replaced it on
both points: DL 44/2005, and the republication of the Código da Estrada by Lei 72/2013.

## Notes (not findings)
* `tractor_ligeiro_e_pesado`, `classes_partem_sem_tractor` (art. 106 n.º 1): in the wording of 1998
  the pesados include «veículos tractores», with no weight limit, so a tractor vehicle of 3000 kg
  and 2 seats is in both classes; for all other vehicles the two classes partition exactly.
  Withdrawn as a finding: art. 106 n.º 1 b) of DL 44/2005 and of Lei 72/2013 [anexo] no longer has
  those words («Pesados - veículos com peso bruto superior a 3500 kg ou com lotação superior a nove
  lugares, incluindo o do condutor»).
* `electrico_lento_sem_categoria`, `combustao_motociclo_xor_ciclomotor` (art. 107 n.ºs 1 and 2): in
  the wording of 1998 a ciclomotor needs a «motor de combustão interna», so a two- or three-wheeler
  with an electric motor (read as having no "cilindrada") that does not exceed 45 km/h is neither a
  motociclo nor a ciclomotor; combustion vehicles are always exactly one. Withdrawn as a finding:
  art. 107 n.º 2 a) of DL 44/2005 covers the engine «cuja potência máxima não exceda 4 kW,
  tratando-se de motor eléctrico», and Lei 72/2013 [anexo] art. 107 n.º 2 keeps the 4 kW.

## Other results (not findings)
* `quatro_rodas_400kg_complementar`: art. 105 (tara above 400 kg) and art. 107 n.º 3 (up to 400 kg) split four-wheelers
  exactly at 400 kg.
* `alcool_degrau_800`, `alcool_mono`: the frame jumps at 0,8 g/l and never decreases with the rate. `tae_limite`: the
  smallest TAE (in hundredths of mg/l) that reaches 0,5 g/l is 22.
* `omissao_oito_dias_metade`: the late presentation of art. 85 n.º 4 halves both limits.
* `art85_n5_sem_beneficio`: the frame of n.º 5 equals the reduced frame of n.º 4, so presenting late changes nothing.

## Left out
Art. 84 n.º 1 exception details left to regulation; art. 94 n.º 1 (reference to art. 62); art. 106 n.º 3 and art. 107
n.º 3 regulations; art. 114 n.º 1 (reference to regulation); the content of the sign of art. 88 n.º 4.
-/

namespace Law.Acts.DL_2_1998.P004

/-- A coima frame in escudos. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- The frame when there is a breach, `none` otherwise. -/
def fine (breach : Bool) (f : Frame) : Option Frame := if breach then some f else none

/-! ## Art. 81 -/

/-- Source: DL 2/1998 [anexo] art. 81 n.º 3 (vigor 1900-01-01). TAE in hundredths of mg/l to TAS in thousandths of g/l:
1 mg/l of breath equals 2,3 g/l of blood. -/
def taeToTas (tae : Nat) : Nat := 23 * tae

/-- Source: DL 2/1998 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Under the influence of alcohol: blood rate at least
0,5 g/l (500), or considered so by a medical report. -/
def influencedByAlcohol (tas : Nat) (medicalReport : Bool) : Bool := decide (500 ≤ tas) || medicalReport

/-- Source: DL 2/1998 [anexo] art. 81 n.º 4 (vigor 1900-01-01). Coima frame for driving under alcohol: 20000$00 to
100000$00, or 40000$00 to 200000$00 when the rate is at least 0,8 g/l. -/
def alcoholFrame (tas : Nat) : Frame :=
  if 800 ≤ tas then ⟨40000, 200000⟩ else ⟨20000, 100000⟩

/-- Source: DL 2/1998 [anexo] art. 81 n.ºs 1, 2 e 4 (vigor 1900-01-01). Coima of the driver under alcohol, given the
measured rate and the medical report. -/
def art81Alcohol (tas : Nat) (medicalReport : Bool) : Option Frame :=
  fine (influencedByAlcohol tas medicalReport) (alcoholFrame tas)

/-- Source: DL 2/1998 [anexo] art. 81 n.ºs 1 e 5 (vigor 1900-01-01). Coima of the driver under narcotics or
psychotropics: 40000$00 to 200000$00. -/
def art81Drugs (underInfluenceOfDrugs : Bool) : Option Frame :=
  fine underInfluenceOfDrugs ⟨40000, 200000⟩

theorem alcool_degrau_800 : alcoholFrame 799 ≠ alcoholFrame 800 ∧ alcoholFrame 800 = ⟨40000, 200000⟩ := by decide

theorem alcool_mono (a b : Nat) (h : a ≤ b) :
    (alcoholFrame a).lo ≤ (alcoholFrame b).lo ∧ (alcoholFrame a).hi ≤ (alcoholFrame b).hi := by
  unfold alcoholFrame; split <;> split <;> simp <;> omega

theorem tae_limite : influencedByAlcohol (taeToTas 22) false = true ∧ influencedByAlcohol (taeToTas 21) false = false := by
  decide

theorem relatorio_sem_taxa : art81Alcohol 0 true = some ⟨20000, 100000⟩ := by decide

theorem alcool_alto_igual_drogas : art81Alcohol 800 false = art81Drugs true := by decide

/-! ## Art. 82 -/

/-- Source: DL 2/1998 [anexo] art. 82 n.º 1 (vigor 1900-01-01). Breach of the duty to use belts: occupant of an
automóvel without belt, unless regulation exempts. -/
def seatbeltBreach (inAutomovel wearsBelt exemptByRegulation : Bool) : Bool :=
  inAutomovel && !wearsBelt && !exemptByRegulation

/-- Source: DL 2/1998 [anexo] art. 82 n.ºs 2 e 3 (vigor 1900-01-01). Breach of the helmet duty: rider or passenger of a
motociclo (with or without sidecar) or ciclomotor without an approved, adjusted and fastened helmet; vehicles with a
rigid box are excepted. -/
def helmetBreach (onMotoOrMoped approvedModel adjusted fastened rigidBox : Bool) : Bool :=
  onMotoOrMoped && !rigidBox && !(approvedModel && adjusted && fastened)

/-- Source: DL 2/1998 [anexo] art. 82 n.º 4 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for the belt breach. -/
def art82Belt (inAutomovel wearsBelt exemptByRegulation : Bool) : Option Frame :=
  fine (seatbeltBreach inAutomovel wearsBelt exemptByRegulation) ⟨20000, 100000⟩

/-- Source: DL 2/1998 [anexo] art. 82 n.º 5 (vigor 1900-01-01). Coima 10000$00 to 50000$00 for the helmet breach. -/
def art82Helmet (onMotoOrMoped approvedModel adjusted fastened rigidBox : Bool) : Option Frame :=
  fine (helmetBreach onMotoOrMoped approvedModel adjusted fastened rigidBox) ⟨10000, 50000⟩

theorem capacete_caixa_rigida (m a j f : Bool) : helmetBreach m a j f true = false := by
  simp [helmetBreach]

theorem capacete_nenhum_falha_um (m a j f r : Bool) (h : (a && j && f) = false) :
    helmetBreach m a j f r = (m && !r) := by
  simp [helmetBreach, h]

/-! ## Art. 84 -/

/-- Source: DL 2/1998 [anexo] art. 84 n.ºs 1 e 2 (vigor 1900-01-01). Use of sound headphones or radiotelephone earpieces
while the vehicle moves, except during driving lessons and the exam. -/
def earphonesBreach (usedWhileMoving drivingLessonOrExam : Bool) : Bool := usedWhileMoving && !drivingLessonOrExam

/-- Source: DL 2/1998 [anexo] art. 84 n.º 4 (vigor 1900-01-01). Coima 5000$00 to 25000$00 for the earphones breach. -/
def art84Earphones (usedWhileMoving drivingLessonOrExam : Bool) : Option Frame :=
  fine (earphonesBreach usedWhileMoving drivingLessonOrExam) ⟨5000, 25000⟩

/-- The sanction of art. 84 n.º 5: coima, loss of the objects, and the measures of the agent. -/
structure DetectorSanction where
  coima : Frame
  forfeiture : Bool
  removalAndSeizureNow : Bool
  livreteSeized : Bool
  art169n4Applies : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 84 n.ºs 3 e 5 (vigor 1900-01-01). Installing or using devices that reveal or disturb
detection or recording instruments: coima 20000$00 to 100000$00 and loss of the objects; the agent removes and seizes at
once, or, if impossible, seizes the livrete until removal and seizure, and then art. 169 n.º 4 applies. -/
def art84Detector (installedOrUsed removalPossible : Bool) : Option DetectorSanction :=
  if installedOrUsed then
    some { coima := ⟨20000, 100000⟩, forfeiture := true, removalAndSeizureNow := removalPossible,
           livreteSeized := !removalPossible, art169n4Applies := !removalPossible }
  else none

theorem detector_perda_sempre (r : Bool) :
    ∃ s, art84Detector true r = some s ∧ s.forfeiture = true := by
  exact ⟨_, rfl, rfl⟩

theorem detector_livrete_sse_impossivel (r : Bool) :
    ∃ s, art84Detector true r = some s ∧ (s.livreteSeized = true ↔ r = false) := by
  cases r <;> exact ⟨_, rfl, by decide⟩

/-! ## Art. 85 -/

/-- Kinds of vehicle for the documents of art. 85. -/
inductive VKind
  | automovel | motociclo | ciclomotor | tractorAgroFlorestal | reboque | outroMotor | velocipede | tracaoAnimal
  deriving DecidableEq, Repr

/-- Documents of art. 85. -/
inductive Doc
  | identificacao | carta | seguro | registoPropriedade | livrete | fichaInspeccao
  deriving DecidableEq, Repr

/-- Motor vehicles for art. 85 n.º 1. -/
def VKind.isMotor : VKind → Bool
  | .automovel | .motociclo | .ciclomotor | .tractorAgroFlorestal | .outroMotor => true
  | _ => false

/-- Source: DL 2/1998 [anexo] art. 85 n.ºs 1, 2 e 3 (vigor 1900-01-01). Documents the driver must carry: n.º 1 (identity,
licence, insurance) for motor vehicles; n.º 2 (title, livrete, inspection card when mandatory) for automóvel, motociclo,
ciclomotor, agricultural or forestry tractor and reboque; n.º 3 (identity only) for velocípede and animal traction. -/
def requiredDocs (k : VKind) (inspectionMandatory : Bool) : List Doc :=
  (if k.isMotor then [Doc.identificacao, Doc.carta, Doc.seguro] else []) ++
  (match k with
   | .automovel | .motociclo | .ciclomotor | .tractorAgroFlorestal | .reboque =>
       [Doc.registoPropriedade, Doc.livrete] ++ (if inspectionMandatory then [Doc.fichaInspeccao] else [])
   | _ => []) ++
  (match k with
   | .velocipede | .tracaoAnimal => [Doc.identificacao]
   | _ => [])

/-- Some required document is not carried. -/
def missingDoc (k : VKind) (inspectionMandatory : Bool) (carried : Doc → Bool) : Bool :=
  (requiredDocs k inspectionMandatory).any (fun d => !carried d)

/-- Source: DL 2/1998 [anexo] art. 85 n.ºs 4 e 5 (vigor 1900-01-01). Coima for not carrying the documents: for the n.ºs 1 and
2 documents 10000$00 to 50000$00, or 5000$00 to 25000$00 if presented within eight days (`presentedDays`) to the authority
indicated; for the n.º 3 document 5000$00 to 25000$00. -/
def art85Coima (k : VKind) (inspectionMandatory : Bool) (carried : Doc → Bool) (presentedDays : Option Nat) :
    Option Frame :=
  match k with
  | .velocipede | .tracaoAnimal => fine (missingDoc k inspectionMandatory carried) ⟨5000, 25000⟩
  | _ =>
    fine (missingDoc k inspectionMandatory carried)
      (match presentedDays with
       | some d => if d ≤ 8 then ⟨5000, 25000⟩ else ⟨10000, 50000⟩
       | none => ⟨10000, 50000⟩)

theorem velocipede_so_identificacao (i : Bool) : requiredDocs .velocipede i = [Doc.identificacao] := by
  cases i <;> rfl

theorem omissao_oito_dias_metade :
    (⟨5000, 25000⟩ : Frame).lo * 2 = (⟨10000, 50000⟩ : Frame).lo ∧
    (⟨5000, 25000⟩ : Frame).hi * 2 = (⟨10000, 50000⟩ : Frame).hi := by decide

theorem art85_n5_sem_beneficio (i : Bool) (c : Doc → Bool) (p q : Option Nat) :
    art85Coima .velocipede i c p = art85Coima .velocipede i c q := rfl

theorem art85_cliff_oito_dias (i : Bool) (c : Doc → Bool) (h : missingDoc .automovel i c = true) :
    art85Coima .automovel i c (some 8) = some ⟨5000, 25000⟩ ∧
    art85Coima .automovel i c (some 9) = some ⟨10000, 50000⟩ := by
  simp [art85Coima, fine, h]

/-! ## Art. 86 -/

/-- Source: DL 2/1998 [anexo] art. 86 n.ºs 1 e 2 (vigor 1900-01-01). A driver whose licence is annotated with lenses,
prostheses or other devices must use them while driving; breach: coima 10000$00 to 50000$00. -/
def art86 (annotated driving usesDevices : Bool) : Option Frame :=
  fine (annotated && driving && !usesDevices) ⟨10000, 50000⟩

/-! ## Art. 87 -/

/-- Source: DL 2/1998 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Duty after forced immobilisation: park properly at once or,
if that is not viable, take the vehicle off the roadway or as near as possible to its right limit, and promote its quick
removal. -/
def art87n1Compliant (parkedAtOnce parkingViable removedFromRoadway nearRightLimit promotedRemoval : Bool) : Bool :=
  parkedAtOnce || (!parkingViable && (removedFromRoadway || nearRightLimit) && promotedRemoval)

/-- Source: DL 2/1998 [anexo] art. 87 n.º 2 (vigor 1900-01-01). While the vehicle is neither parked nor removed, the driver
must signal its presence with the devices of the Código. -/
def art87n2Compliant (parkedOrRemoved signalled : Bool) : Bool := parkedOrRemoved || signalled

/-- Source: DL 2/1998 [anexo] art. 87 n.º 3 (vigor 1900-01-01). Repair on the public road is a breach unless indispensable
for removal or, for easy repairs, indispensable to continue the journey. -/
def art87n3Breach (repairsOnRoad indispensableToRemoval easyRepairToContinue : Bool) : Bool :=
  repairsOnRoad && !(indispensableToRemoval || easyRepairToContinue)

/-- Source: DL 2/1998 [anexo] art. 87 n.º 4 (vigor 1900-01-01). Coima 5000$00 to 25000$00 for breach of n.ºs 1 to 3, if
no other coima is specially applicable. -/
def art87Coima (breach1 breach2 breach3 otherSpecialCoima : Bool) : Option Frame :=
  fine ((breach1 || breach2 || breach3) && !otherSpecialCoima) ⟨5000, 25000⟩

/-! ## Art. 88 -/

/-- Source: DL 2/1998 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Motor vehicles in circulation must carry the warning sign,
except those with only two or three wheels and motocultivadores. -/
def mustCarrySign (wheels : Nat) (motocultivador : Bool) : Bool :=
  !(decide (wheels = 2) || decide (wheels = 3)) && !motocultivador

/-- A scene of obstruction for art. 88 n.º 2. -/
structure Obstruction where
  night : Bool              -- from dusk to dawn
  vehicleOnRoadway : Bool
  vehicleOnVerge : Bool
  loadOnRoadway : Bool
  loadOnVerge : Bool
  visibleMeters : Nat       -- distance from which the vehicle or load is visible
  lightingAllows100m : Bool -- lighting lets it be recognised at 100 m

/-- Source: DL 2/1998 [anexo] art. 88 n.º 2 (vigor 1900-01-01). The sign is obligatory: by day when a vehicle (wholly or
partly) or a fallen load on the roadway is not visible at 100 m; from dusk to dawn whenever a vehicle or load is on the
roadway or the verge, unless lighting allows recognition at 100 m. -/
def signObligatory (o : Obstruction) : Bool :=
  if o.night then
    (o.vehicleOnRoadway || o.vehicleOnVerge || o.loadOnRoadway || o.loadOnVerge) && !o.lightingAllows100m
  else
    (o.vehicleOnRoadway || o.loadOnRoadway) && decide (o.visibleMeters < 100)

/-- Source: DL 2/1998 [anexo] art. 88 n.º 3 (vigor 1900-01-01). Placement: vertical to the pavement and the axis of the
roadway, never less than 30 m behind the vehicle or load, and visible from at least 100 m. -/
def signPlacedRight (vertical : Bool) (metersBehind visibleFrom : Nat) : Bool :=
  vertical && decide (30 ≤ metersBehind) && decide (100 ≤ visibleFrom)

/-- Source: DL 2/1998 [anexo] art. 88 n.º 5 (vigor 1900-01-01). Coima 10000$00 to 50000$00 for a vehicle that should carry
the sign and does not. -/
def art88n5 (mustCarry carries : Bool) : Option Frame := fine (mustCarry && !carries) ⟨10000, 50000⟩

/-- Source: DL 2/1998 [anexo] art. 88 n.º 6 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for not using the sign when
obligatory (n.º 2) or placing it wrongly (n.º 3). -/
def art88n6 (o : Obstruction) (used : Bool) (vertical : Bool) (metersBehind visibleFrom : Nat) : Option Frame :=
  fine ((signObligatory o && !used) || (used && !signPlacedRight vertical metersBehind visibleFrom)) ⟨20000, 100000⟩

theorem sinal_dia_visibilidade_100 (o : Obstruction) (h : o.night = false) (hv : o.vehicleOnRoadway = true) :
    signObligatory { o with visibleMeters := 99 } = true ∧ signObligatory { o with visibleMeters := 100 } = false := by
  simp [signObligatory, h, hv]

theorem sinal_berma_so_de_noite (o : Obstruction) (hr : o.vehicleOnRoadway = false) (lr : o.loadOnRoadway = false)
    (hv : o.vehicleOnVerge = true) (hl : o.lightingAllows100m = false) :
    signObligatory { o with night := true } = true ∧ signObligatory { o with night := false } = false := by
  simp [signObligatory, hr, lr, hv, hl]

theorem sinal_30m_cliff : signPlacedRight true 29 100 = false ∧ signPlacedRight true 30 100 = true := by decide

/-! ## Art. 89 -/

/-- Source: DL 2/1998 [anexo] art. 89 n.º 1 (vigor 1900-01-01). After an accident the driver gives the others his own
identification, the owner's, the insurer's and the policy number, and shows the documents when asked. -/
def art89Compliant (gaveOwnId gaveOwnerId gaveInsurer gavePolicy asked showedDocs : Bool) : Bool :=
  gaveOwnId && gaveOwnerId && gaveInsurer && gavePolicy && (!asked || showedDocs)

/-- Source: DL 2/1998 [anexo] art. 89 n.º 2 (vigor 1900-01-01). Coima 20000$00 to 100000$00. -/
def art89Coima (involvedInAccident compliant : Bool) : Option Frame :=
  fine (involvedInAccident && !compliant) ⟨20000, 100000⟩

/-! ## Art. 90 -/

/-- Two-wheeled kinds of art. 90, 91 and 92. -/
inductive Wheeler
  | motociclo | ciclomotor | velocipede
  deriving DecidableEq, Repr

/-- The conduct of the rider, n.º 1 of art. 90. -/
structure RiderConduct where
  handsOffHandlebar : Bool
  signallingManoeuvre : Bool
  feetOffPedals : Bool
  towed : Bool
  frontWheelUp : Bool
  sideBySide : Bool
  specialLane : Bool
  causesDangerOrObstruction : Bool

/-- Source: DL 2/1998 [anexo] art. 90 n.º 1 (vigor 1900-01-01). Forbidden: hands off the handlebar (except to signal a
manoeuvre), feet off pedals or supports, being towed, raising the front wheel, riding side by side (except on a special
lane without danger or obstruction). -/
def art90n1Breach (c : RiderConduct) : Bool :=
  (c.handsOffHandlebar && !c.signallingManoeuvre) || c.feetOffPedals || c.towed || c.frontWheelUp ||
    (c.sideBySide && !(c.specialLane && !c.causesDangerOrObstruction))

/-- Source: DL 2/1998 [anexo] art. 90 n.º 2 (vigor 1900-01-01). Cyclists keep as near as possible to the verges or
sidewalks, even where two or more lines are possible. -/
def art90n2Breach (k : Wheeler) (nearestToEdge : Bool) : Bool := decide (k = .velocipede) && !nearestToEdge

/-- Source: DL 2/1998 [anexo] art. 90 n.º 3 (vigor 1900-01-01). Coima 5000$00 to 25000$00 for breach of n.ºs 1 and 2. -/
def art90Coima (k : Wheeler) (c : RiderConduct) (nearestToEdge : Bool) : Option Frame :=
  fine (art90n1Breach c || art90n2Breach k nearestToEdge) ⟨5000, 25000⟩

/-! ## Art. 91 -/

/-- Source: DL 2/1998 [anexo] art. 91 n.ºs 1 e 2 (vigor 1900-01-01). Motociclos and ciclomotores: no passengers under 7,
unless the vehicle has a rigid box not meant only for cargo; velocípedes: no passengers. -/
def art91Breach (k : Wheeler) (passengerAges : List Nat) (rigidBox boxOnlyForCargo : Bool) : Bool :=
  match k with
  | .velocipede => !passengerAges.isEmpty
  | _ => passengerAges.any (fun a => decide (a < 7)) && !(rigidBox && !boxOnlyForCargo)

/-- Source: DL 2/1998 [anexo] art. 91 n.º 3 (vigor 1900-01-01). Coima 10000$00 to 50000$00. -/
def art91Coima (k : Wheeler) (passengerAges : List Nat) (rigidBox boxOnlyForCargo : Bool) : Option Frame :=
  fine (art91Breach k passengerAges rigidBox boxOnlyForCargo) ⟨10000, 50000⟩

theorem velocipede_nenhum_passageiro (a : Nat) (l : List Nat) (r b : Bool) :
    art91Breach .velocipede (a :: l) r b = true := by simp [art91Breach]

theorem moto_adulto_livre (r b : Bool) : art91Breach .motociclo [30] r b = false := by simp [art91Breach]

theorem moto_idade_7_cliff :
    art91Breach .motociclo [6] false false = true ∧ art91Breach .motociclo [7] false false = false := by decide

/-! ## Art. 92 -/

/-- Source: DL 2/1998 [anexo] art. 92 n.ºs 1 e 2 (vigor 1900-01-01). Cargo on a motociclo, ciclomotor or velocípede only in
a trailer or cargo box; objects that harm driving or endanger people, things or traffic are forbidden. -/
def art92Breach (carriesCargo inTrailerOrBox objectsHarmful : Bool) : Bool :=
  (carriesCargo && !inTrailerOrBox) || objectsHarmful

/-- Source: DL 2/1998 [anexo] art. 92 n.º 3 (vigor 1900-01-01). Coima 10000$00 to 50000$00. -/
def art92Coima (carriesCargo inTrailerOrBox objectsHarmful : Bool) : Option Frame :=
  fine (art92Breach carriesCargo inTrailerOrBox objectsHarmful) ⟨10000, 50000⟩

/-! ## Art. 94 -/

/-- Source: DL 2/1998 [anexo] art. 94 n.ºs 2 e 3 (vigor 1900-01-01). A velocípede with failed lights must be led by hand;
breach: coima 5000$00 to 25000$00. (N.º 1, the reference to art. 62 for motociclos and ciclomotores, is not encoded.) -/
def art94 (lightsFailed ledByHand : Bool) : Option Frame := fine (lightsFailed && !ledByHand) ⟨5000, 25000⟩

/-! ## Art. 97 -/

/-- The situation of a driver of animals or of an animal-drawn vehicle. -/
structure AnimalDriver where
  keepsControl : Bool              -- n.º 1, domínio sobre a marcha
  avoidsHindrance : Bool           -- n.º 1, evita impedimento ou perigo
  onBridgeTunnelOrCrossing : Bool
  atWalkingPace : Bool
  cattleEntersRoad : Bool
  entryIndicated : Bool
  entryByDesignatedPath : Bool
  lightingRequiredByArt59 : Bool
  whiteLanternBothWays : Bool

/-- Source: DL 2/1998 [anexo] art. 97 n.ºs 1 a 4 (vigor 1900-01-01). Breach of any of: control and no hindrance (n.º 1); walk
on bridges, tunnels and level crossings (n.º 2); signal the entry of cattle and use designated paths (n.º 3); white
lantern visible both ways when art. 59 requires lights (n.º 4). -/
def art97Breach (d : AnimalDriver) : Bool :=
  !d.keepsControl || !d.avoidsHindrance ||
  (d.onBridgeTunnelOrCrossing && !d.atWalkingPace) ||
  (d.cattleEntersRoad && !(d.entryIndicated && d.entryByDesignatedPath)) ||
  (d.lightingRequiredByArt59 && !d.whiteLanternBothWays)

/-- Source: DL 2/1998 [anexo] art. 97 n.º 5 (vigor 1900-01-01). Coima 5000$00 to 25000$00 for breach of n.ºs 1 to 4. -/
def art97Coima (d : AnimalDriver) : Option Frame := fine (art97Breach d) ⟨5000, 25000⟩

/-- Source: DL 2/1998 [anexo] art. 97 n.º 6 (vigor 1900-01-01). The owner who lets an animal roam on the public road so as
to impede or endanger traffic: coima 5000$00 to 25000$00. -/
def art97Owner (letsRoam impedesOrEndangers : Bool) : Option Frame :=
  fine (letsRoam && impedesOrEndangers) ⟨5000, 25000⟩

/-! ## Art. 99 -/

/-- Where a pedestrian walks. -/
inductive Place
  | designated | verge | roadway | track
  deriving DecidableEq, Repr

/-- A pedestrian situation. -/
structure Ped where
  place : Place
  designatedAvailable : Bool      -- passeios, pistas, passagens usable
  vergeAvailable : Bool
  crossing : Bool                 -- n.º 2 a)
  carriesDangerousObjects : Bool  -- n.º 2 c)
  vehiclesProhibited : Bool       -- n.º 2 d)
  organised : Bool                -- n.º 2 e): formação sob monitor or cortejo
  prudent : Bool
  trafficAllowsTrack : Bool
  hindersTrackUsers : Bool
  duskToDawn : Bool
  visibilityOrTrafficAdvise : Bool
  singleFile : Bool

/-- Case b) of n.º 2: no place of n.º 1 exists or can be used. -/
def Ped.noPlace (p : Ped) : Bool := !p.designatedAvailable && !p.vergeAvailable

/-- Source: DL 2/1998 [anexo] art. 99 n.º 2 (vigor 1900-01-01). A pedestrian may use the roadway, prudently and without
harming vehicles, in cases a) to e). -/
def Ped.roadwayCase (p : Ped) : Bool :=
  p.crossing || p.noPlace || p.carriesDangerousObjects || p.vehiclesProhibited || p.organised

/-- Source: DL 2/1998 [anexo] art. 99 n.ºs 1 a 4 (vigor 1900-01-01). Breach: using a verge when a designated place is
available, the roadway outside the cases of n.º 2 or imprudently (n.º 2), the pistas of art. 78 outside cases b), c), e) or
against traffic (n.º 3), or not walking in single file on the roadway at night or when visibility or traffic advise, except in
cortejo or formation (n.º 4). -/
def art99Breach (p : Ped) : Bool :=
  match p.place with
  | .designated => false
  | .verge => p.designatedAvailable
  | .roadway =>
      !(p.roadwayCase && p.prudent) ||
      ((p.duskToDawn || p.visibilityOrTrafficAdvise) && !p.singleFile && !p.organised)
  | .track =>
      !((p.noPlace || p.carriesDangerousObjects || p.organised) && p.trafficAllowsTrack && !p.hindersTrackUsers)

/-- Source: DL 2/1998 [anexo] art. 99 n.º 5 (vigor 1900-01-01). Coima 1000$00 to 5000$00 for breach of n.ºs 1 to 4. -/
def art99Coima (p : Ped) : Option Frame := fine (art99Breach p) ⟨1000, 5000⟩

/-- Source: DL 2/1998 [anexo] art. 99 n.º 6 (vigor 1900-01-01). Whoever, in breach of the duties of care and protection,
does not prevent minors under 16 in their charge from playing on the roadway: coima 5000$00 to 25000$00. -/
def art99Minors (age : Nat) (inCharge dutyBreached playsOnRoadway : Bool) : Option Frame :=
  fine (decide (age < 16) && inCharge && dutyBreached && playsOnRoadway) ⟨5000, 25000⟩

theorem atravessar_sempre_pode (p : Ped) (h : p.place = .roadway) (hc : p.crossing = true) (hp : p.prudent = true)
    (hf : p.singleFile = true) : art99Breach p = false := by
  simp [art99Breach, h, Ped.roadwayCase, hc, hp, hf]

theorem pista_exige_caso_b_c_e (p : Ped) (h : p.place = .track) (hb : art99Breach p = false) :
    (p.noPlace = true ∨ p.carriesDangerousObjects = true ∨ p.organised = true) := by
  simp only [art99Breach, h] at hb
  revert hb
  cases p.noPlace <;> cases p.carriesDangerousObjects <;> cases p.organised <;> simp

theorem berma_com_passeio_infrator (p : Ped) (h : p.place = .verge) (hd : p.designatedAvailable = true) :
    art99Breach p = true := by simp [art99Breach, h, hd]

/-! ## Art. 100 -/

/-- Side of the road or of the place. -/
inductive Side
  | left | right
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 100 n.ºs 1 a 3 (vigor 1900-01-01). Breach: not keeping right in a designated place
(except in the n.º 2 d) cases of art. 99); on the roadway in cases b) and c) not keeping to the left unless that endangers
safety; in cases b), c) and e) not keeping as near as possible to the roadway limit. -/
def art100Breach (place : Place) (caseB caseC caseD caseE : Bool) (side : Side) (nearLimit leftUnsafe : Bool) : Bool :=
  (decide (place = .designated) && !caseD && decide (side ≠ .right)) ||
  (decide (place = .roadway) && (caseB || caseC) && decide (side ≠ .left) && !leftUnsafe) ||
  (decide (place = .roadway) && (caseB || caseC || caseE) && !nearLimit)

/-- Source: DL 2/1998 [anexo] art. 100 n.º 4 (vigor 1900-01-01). Coima 1000$00 to 5000$00. -/
def art100Coima (place : Place) (caseB caseC caseD caseE : Bool) (side : Side) (nearLimit leftUnsafe : Bool) :
    Option Frame :=
  fine (art100Breach place caseB caseC caseD caseE side nearLimit leftUnsafe) ⟨1000, 5000⟩

theorem esquerda_inseguro_livre (b c d e : Bool) (n : Bool) :
    art100Breach .roadway b c d e .right n true = (decide True && (b || c || e) && !n) := by
  simp [art100Breach]

/-! ## Art. 101 -/

/-- Source: DL 2/1998 [anexo] art. 101 n.º 3 (vigor 1900-01-01). Crossing is allowed only at specially marked crossings or,
when none exists within less than 50 m (`nearestCrossing` in metres, `none` if there is none), perpendicular to the road
axis. -/
def mayCrossHere (atMarkedCrossing : Bool) (nearestCrossing : Option Nat) (perpendicular : Bool) : Bool :=
  atMarkedCrossing || ((match nearestCrossing with | none => true | some d => decide (50 ≤ d)) && perpendicular)

/-- Source: DL 2/1998 [anexo] art. 101 n.ºs 1, 2 e 4 (vigor 1900-01-01). Duties: make sure the crossing is safe given the
distance and speed of vehicles (n.º 1), cross as fast as possible (n.º 2), do not stop on the roadway or use sidewalks to
harm traffic (n.º 4). -/
def art101DutiesBreach (checkedSafe crossedQuickly stopsOrObstructs : Bool) : Bool :=
  !checkedSafe || !crossedQuickly || stopsOrObstructs

/-- Source: DL 2/1998 [anexo] art. 101 n.º 5 (vigor 1900-01-01). Coima 1000$00 to 5000$00 for breach of n.ºs 1 to 4. -/
def art101Coima (checkedSafe crossedQuickly stopsOrObstructs atMarkedCrossing perpendicular : Bool)
    (nearestCrossing : Option Nat) : Option Frame :=
  fine (art101DutiesBreach checkedSafe crossedQuickly stopsOrObstructs ||
        !mayCrossHere atMarkedCrossing nearestCrossing perpendicular) ⟨1000, 5000⟩

theorem atravessar_50m_cliff :
    mayCrossHere false (some 49) true = false ∧ mayCrossHere false (some 50) true = true := by decide

theorem atravessar_oblíquo_nunca_sem_passadeira (a : Bool) (n : Option Nat) :
    mayCrossHere a n false = a := by simp [mayCrossHere]

/-! ## Art. 102 -/

/-- Source: DL 2/1998 [anexo] art. 102 n.º 1 (vigor 1900-01-01). A cortejo or organised formation on the roadway from dusk
to dawn, or when visibility advises, must show at least one white light to the front and one red light to the rear, both on
the left side. -/
def art102Breach (onRoadway duskToDawn visibilityAdvises whiteFront redRear bothOnLeft : Bool) : Bool :=
  onRoadway && (duskToDawn || visibilityAdvises) && !(whiteFront && redRear && bothOnLeft)

/-- Source: DL 2/1998 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Coima 5000$00 to 25000$00. -/
def art102Coima (onRoadway duskToDawn visibilityAdvises whiteFront redRear bothOnLeft : Bool) : Option Frame :=
  fine (art102Breach onRoadway duskToDawn visibilityAdvises whiteFront redRear bothOnLeft) ⟨5000, 25000⟩

/-! ## Art. 103 -/

/-- Source: DL 2/1998 [anexo] art. 103 n.º 1 (vigor 1900-01-01). At a marked crossing, even when the signal lets the driver
go, he must let through pedestrians who have already started to cross. -/
def art103n1Breach (approachingMarkedCrossing pedestrianStarted yielded : Bool) : Bool :=
  approachingMarkedCrossing && pedestrianStarted && !yielded

/-- Source: DL 2/1998 [anexo] art. 103 n.º 2 (vigor 1900-01-01). When turning, even without a marked crossing, the driver
must slow down and, if necessary, stop to let pedestrians crossing the road he enters pass. -/
def art103n2Breach (turning pedestrianCrossingRoadEntered reducedSpeed needsToStop stopped : Bool) : Bool :=
  turning && pedestrianCrossingRoadEntered && !(reducedSpeed && (!needsToStop || stopped))

/-- Source: DL 2/1998 [anexo] art. 103 n.º 3 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for breach of n.ºs 1 and 2. -/
def art103Coima (breach1 breach2 : Bool) : Option Frame := fine (breach1 || breach2) ⟨20000, 100000⟩

/-! ## Art. 105 and 107 vehicle model -/

/-- Engine of a vehicle. -/
inductive Engine
  | none
  | combustion (cm3 : Nat)
  | other
  deriving DecidableEq, Repr

/-- Features of a vehicle used by art. 105, 106 and 107. Speeds are km/h by construction, tara in kg. -/
structure Vehicle where
  engine : Engine
  wheels : Nat
  taraKg : Nat
  maxSpeedKmh : Nat
  destinedForPublicRoad : Bool
  onRails : Bool

/-- Has a propulsion motor. -/
def Vehicle.motorised (v : Vehicle) : Bool := decide (v.engine ≠ Engine.none)

/-- Source: DL 2/1998 [anexo] art. 105 (vigor 1900-01-01). Automóvel: motor of propulsion, at least four wheels, tara above
400 kg, maximum speed by construction above 25 km/h, meant for the public road without rails. -/
def isAutomovel (v : Vehicle) : Bool :=
  v.motorised && decide (4 ≤ v.wheels) && decide (400 < v.taraKg) && decide (25 < v.maxSpeedKmh) &&
    v.destinedForPublicRoad && !v.onRails

/-! ## Art. 106 -/

/-- Source: DL 2/1998 [anexo] art. 106 n.º 1 a) (vigor 1900-01-01). Ligeiro: gross weight up to 3500 kg and at most nine
seats including the driver. -/
def isLigeiro (pbKg seats : Nat) : Bool := decide (pbKg ≤ 3500) && decide (seats ≤ 9)

/-- Source: DL 2/1998 [anexo] art. 106 n.º 1 b) (vigor 1900-01-01). Pesado: gross weight above 3500 kg, or more than nine
seats including the driver, and tractor vehicles. -/
def isPesado (pbKg seats : Nat) (tractorVehicle : Bool) : Bool :=
  decide (3500 < pbKg) || decide (9 < seats) || tractorVehicle

/-- Types of automóvel by use. -/
inductive UseType
  | passageiros | mercadorias | misto | tractor | especial
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 106 n.º 2 (vigor 1900-01-01). Type by use, checked in the order special function,
tractor (traction without useful load), mixed (people and cargo), passengers, goods; `none` if it carries neither. -/
def useType (specialFunction constructedForTraction carriesPeople carriesCargo : Bool) : Option UseType :=
  if specialFunction then some .especial
  else if constructedForTraction then some .tractor
  else if carriesPeople && carriesCargo then some .misto
  else if carriesPeople then some .passageiros
  else if carriesCargo then some .mercadorias
  else none

theorem classes_partem_sem_tractor (pb seats : Nat) :
    (isLigeiro pb seats = true ↔ isPesado pb seats false = false) := by
  unfold isLigeiro isPesado
  simp only [Bool.or_false, Bool.and_eq_true, Bool.or_eq_false_iff, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- Not a finding: the overlap is only in the wording of 1998 (DL 44/2005 no longer has it). -/
theorem tractor_ligeiro_e_pesado : ∃ pb seats, isLigeiro pb seats = true ∧ isPesado pb seats true = true :=
  ⟨3000, 2, by decide, by decide⟩

/-! ## Art. 107 -/

/-- Source: DL 2/1998 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Motociclo: two or three wheels with a motor of more than
50 cm3, or that by construction exceeds 45 km/h. -/
def isMotociclo (v : Vehicle) : Bool :=
  (decide (v.wheels = 2) || decide (v.wheels = 3)) &&
  (match v.engine with
   | .combustion cc => decide (50 < cc) || decide (45 < v.maxSpeedKmh)
   | .other => decide (45 < v.maxSpeedKmh)
   | .none => false)

/-- Source: DL 2/1998 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Ciclomotor: two or three wheels, speed not above 45 km/h,
internal combustion engine of at most 50 cm3. -/
def isCiclomotor (v : Vehicle) : Bool :=
  (decide (v.wheels = 2) || decide (v.wheels = 3)) && decide (v.maxSpeedKmh ≤ 45) &&
  (match v.engine with
   | .combustion cc => decide (cc ≤ 50)
   | _ => false)

/-- Categories a four-wheeler up to 400 kg can be put in. -/
inductive LightCat
  | motociclo | ciclomotor
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 107 n.º 3 (vigor 1900-01-01). Four-wheelers with tara up to 400 kg are motociclos or
ciclomotores according to their characteristics "nos termos a fixar em regulamento": the regulation's answer is `reg`. -/
def fourWheelCat (v : Vehicle) (reg : Option LightCat) : Option LightCat :=
  if v.wheels = 4 ∧ v.taraKg ≤ 400 then reg else none

theorem combustao_motociclo_xor_ciclomotor (w cc s : Nat) (hw : w = 2 ∨ w = 3) (d r : Bool) :
    (isMotociclo ⟨.combustion cc, w, 0, s, d, r⟩ = true) ≠ (isCiclomotor ⟨.combustion cc, w, 0, s, d, r⟩ = true) := by
  rcases hw with rfl | rfl <;> simp [isMotociclo, isCiclomotor] <;> omega

/-- Not a finding: the gap is only in the wording of 1998. Art. 107 n.º 2 of DL 44/2005 covers
electric motors up to 4 kW. -/
theorem electrico_lento_sem_categoria (s : Nat) (hs : s ≤ 45) (d r : Bool) (w : Nat) :
    isMotociclo ⟨.other, w, 0, s, d, r⟩ = false ∧ isCiclomotor ⟨.other, w, 0, s, d, r⟩ = false := by
  have : ¬ (45 < s) := by omega
  simp [isMotociclo, isCiclomotor, this]

theorem quatro_rodas_400kg_complementar (e : Engine) (t s : Nat) (d r : Bool) (he : e ≠ Engine.none) (hs : 25 < s)
    (hd : d = true) (hr : r = false) (reg : Option LightCat) (hreg : reg ≠ none) :
    isAutomovel ⟨e, 4, t, s, d, r⟩ = true ↔ fourWheelCat ⟨e, 4, t, s, d, r⟩ reg = none := by
  unfold fourWheelCat
  by_cases h : t ≤ 400
  · have : ¬ (400 < t) := by omega
    simp [isAutomovel, Vehicle.motorised, he, hs, hd, hr, h, this, hreg]
  · have : 400 < t := by omega
    simp [isAutomovel, Vehicle.motorised, he, hs, hd, hr, h, this]

/-! ## Art. 110 -/

/-- Source: DL 2/1998 [anexo] art. 110 n.ºs 6 e 8 (vigor 1900-01-01). More than one trailer per motor vehicle is forbidden,
except for tourist trains and agricultural or forestry tractors under a local regulation. -/
def art110n6Breach (trailers : Nat) (touristTrain agriTractorLocalReg : Bool) : Bool :=
  decide (1 < trailers) && !(touristTrain || agriTractorLocalReg)

/-- Source: DL 2/1998 [anexo] art. 110 n.ºs 7 e 8 (vigor 1900-01-01). Trailers are forbidden in public passenger transport,
except one baggage trailer on a heavy vehicle assigned to passenger transport, trailers in tourist trains, and (local
regulation) trailers of agricultural or forestry tractors. -/
def art110n7Breach (trailers : Nat) (publicPassengerTransport heavyPassengerVehicle baggageTrailer touristTrain
    agriTractorLocalReg : Bool) : Bool :=
  publicPassengerTransport && decide (1 ≤ trailers) &&
    !((decide (trailers = 1) && heavyPassengerVehicle && baggageTrailer) || touristTrain || agriTractorLocalReg)

/-- Source: DL 2/1998 [anexo] art. 110 n.º 9 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for breach of n.ºs 6 and 7. -/
def art110Coima (trailers : Nat) (publicPassengerTransport heavyPassengerVehicle baggageTrailer touristTrain
    agriTractorLocalReg : Bool) : Option Frame :=
  fine (art110n6Breach trailers touristTrain agriTractorLocalReg ||
        art110n7Breach trailers publicPassengerTransport heavyPassengerVehicle baggageTrailer touristTrain agriTractorLocalReg)
    ⟨20000, 100000⟩

theorem bagagem_dois_reboques_infraccao :
    art110Coima 2 true true true false false = some ⟨20000, 100000⟩ := by decide

theorem bagagem_um_reboque_livre : art110Coima 1 true true true false false = none := by decide

/-! ## Art. 113 -/

/-- Source: DL 2/1998 [anexo] art. 113 n.º 1 (vigor 1900-01-01). Motociclos, ciclomotores and velocípedes may tow, at the
rear, one single-axle trailer for cargo. -/
def mayTowTrailer (axles : Nat) (forCargo : Bool) : Bool := decide (axles = 1) && forCargo

/-- Source: DL 2/1998 [anexo] art. 113 n.º 2 (vigor 1900-01-01). Only motociclos of more than 125 cm3 may have a sidecar,
for one passenger. -/
def maySidecar (k : Wheeler) (cm3 passengers : Nat) : Bool :=
  decide (k = .motociclo) && decide (125 < cm3) && decide (passengers ≤ 1)

theorem sidecar_ciclomotor_nunca (cm3 p : Nat) : maySidecar .ciclomotor cm3 p = false := by simp [maySidecar]

/-! ## Art. 114 -/

/-- Source: DL 2/1998 [anexo] art. 114 n.º 2 (vigor 1900-01-01). A system, component or accessory that does not work counts
as missing, unless the failure is occasional, unforeseeable and duly justified. -/
def equivalentToMissing (notWorking occasionalUnforeseeableJustified : Bool) : Bool :=
  notWorking && !occasionalUnforeseeableJustified

/-- Source: DL 2/1998 [anexo] art. 114 n.º 4 (vigor 1900-01-01). Manufacturer or seller who puts on the market unapproved
vehicles, systems, components or accessories, or in breach of manufacturing norms: coima 100000$00 to 500000$00 (pessoa
singular) or 200000$00 to 1000000$00 (pessoa colectiva), with loss of the objects, which are seized on detection. -/
def art114Sanction (breach legalPerson : Bool) : Option (Frame × Bool) :=
  if breach then some (if legalPerson then ⟨200000, 1000000⟩ else ⟨100000, 500000⟩, true) else none

theorem art114_dobro_colectiva :
    (⟨200000, 1000000⟩ : Frame).lo = 2 * (⟨100000, 500000⟩ : Frame).lo ∧
    (⟨200000, 1000000⟩ : Frame).hi = 2 * (⟨100000, 500000⟩ : Frame).hi := by decide

theorem art114_perda_sempre (l : Bool) : ∃ f, art114Sanction true l = some (f, true) := ⟨_, rfl⟩

end Law.Acts.DL_2_1998.P004
