import Law.Common

/-!
# DL 41-A/2010 (transporte terrestre de mercadorias perigosas), batch 007

## Articles formalized
* 2.º e) «Unidade de transporte» (a motor vehicle with at most one trailer / semitrailer) and g) «Veículo»
  (motor vehicle with ≥ 4 wheels and design speed > 25 km/h, or any trailer, minus the rail / mobile machinery /
  tractor exception).
* 6.º, 7.º: validity of a national derogation (safety, national territory, small quantities without high/medium
  radioactivity, or local transport cases; IMTT board deliberation; ≤ 6 years; communication to the Commission).
* 10.º n.ºs 4–7: administrative sanctions on recognised training entities (only for breach of n.ºs 3 or 4;
  suspension at most one year).
* 13.º: the catalogue of obligations (as an enumeration used by art. 14.º) and its computable duties:
  3-month retention (1 c)), no passengers (4 i)), one trailer at most save DL 132/2017 cases (4 p)), 5 working
  days to notify the adviser's appointment (8 b)), annual report by 31 March of the following year (8 d)),
  5-year training records (8 e)), accident report within 20 working days (8 f)), copy to ANPC within 5 working
  days of its elaboration (8 g)).
* 14.º n.ºs 1–3, 10: classification of each art. 13.º obligation as RJCE grave / leve, and the reduced frame
  (50–150 € / 100–300 €) for documents not shown at the inspection but proven later.
* 15.º: non-resident offenders: immediate payment of the minimum or deposit of the maximum, seizure of
  documents, guias valid to the end of the first working day after the offence, vehicle immobilisation.
* 18.º: allocation of coima proceeds 20 / 20 / 60 %, the inspector's share reverting to the State when it
  cannot hold own revenue; Regions keep coimas applied under art. 23.º.
* 22.º n.ºs 1–4: transitional regimes (n.º 3 until 30 June 2015) and the pre-1997 tank/vehicle/wagon
  grandfathering.
* RJCE frames (DL 9/2021, art. 167, RJCE art. 18 a)–b)) are defined locally to compare with art. 14.º n.º 10.

## Modelling choices and readings
* Money in cents. Working-day deadlines are counted on a working-day index (`Nat`), not on calendar dates;
  the «1.º dia útil posterior» of art. 15.º n.º 5 is a parameter `nextWorkingDay`.
* Judgment facts («não se comprometa a segurança», «distâncias curtas», «controlos rigorosos»,
  «adequabilidade e proporcionalidade», «níveis de segurança exigidos») are `Bool` inputs.
* 2.º g): the proviso «desde que não atinjam uma velocidade superior a 40 km/h ao transportarem mercadorias
  perigosas» may qualify all three excluded classes (`vehicleA`) or only the tractors (`vehicleB`);
  `vehicle_readings_differ_iff` gives exactly the cases where it matters (rail-bound or mobile machinery
  faster than 40 km/h). Noted, not claimed: the transposed directive text has the same structure.
* 14.º n.º 10: «pessoa coletiva» gets one reduced frame whatever its RJCE size class.

## Theorems
* `art14_partition`: every obligation of art. 13.º is classified by exactly one of n.ºs 2 and 3 (no gap,
  no overlap), so n.º 1 («o incumprimento … constitui contra-ordenação») is fully graded.
* `reduced_below_base`, `reduced_overlap_cases`: both ends of the n.º 10 frame lie strictly below the base
  RJCE frame; the reduced maximum exceeds the base minimum only for a microempresa under the leve documents
  (13.º n.º 1 b), n.º 4 h): 300 € vs 250 €) and equals it only for a natural person there (150 €).
* `anpc_copy_bound`, `anpc_copy_bound_tight`: under 8 f) + 8 g) ANPC gets the accident report at most 25
  working days after the accident, and 25 is reached.
* `art6_radioactive_never`, `radioactive_via_art7`: the radioactivity exclusion binds art. 6.º only; a local
  short-distance transport of such matter can still get an art. 7.º derogation (as in the directive's
  structure; noted, not claimed).
* `deposit_ge_payment`, `art18_total`, `art18_state_share`, `art22_n3_expired`.

## Findings
None.

## Notes (not findings; DB artefacts and harmless drafting)
* The DB consolidated art. 14.º keeps the old n.º 1, the fixed frames of n.ºs 4–8 and n.º 9 next to the new
  n.º 10. The republication annexed to DL 204/2026 (read from the DB) shows n.º 1 as the muito grave offence
  of uncertified training, n.ºs 4–9 «[Revogado.]» and a new n.º 11 («nos termos do RJCE»). Read literally, the
  DB text would give e.g. 13.º n.º 1 g) both an RJCE leve frame (n.º 3) and 500–1500 € (n.º 4), and n.º 8 / n.º
  10 would be near-duplicates; these stale paragraphs are a DB artefact and are not formalized.
* Likewise the DB art. 18.º n.º 1 (20/20/60) is the original text; the DL 204/2026 republication says the
  proceeds are «repartido nos termos do RJCE». Formalized as in the DB row, flagged here.
* 14.º n.º 10 still says «por força dos n.ºs 2 a 4»; with n.º 4 revoked the reference to it is dead but
  harmless (the three documents of n.º 10 are all graded by n.ºs 2–3).
* 10.º n.º 3 breaches carry both the n.º 5 administrative sanctions and an RJCE grave coima (14.º n.º 2);
  different kinds of sanction, so not a conflict.
* 13.º n.º 4 p) and 2.º e): a combination with two trailers is by definition not a «unidade de transporte»;
  the obligation is still meaningful as a ban (`unit_two_trailers`).
* Left out: art. 13.º duties that turn wholly on the annexes (classification, packaging, signalling) beyond their
  enumeration; art. 10.º n.ºs 1–3 (organisational).
-/

namespace Law.Acts.DL_41_A_2010.P007

open Law

/-! ## Art. 2.º — definitions -/

/-- Source: DL 41-A/2010 [decreto] art. 2 e) (vigor 2026-11-02). «Unidade de transporte»: a motor vehicle
with no trailer, or a motor vehicle plus one trailer or semitrailer. -/
def isTransportUnit (motorVehicle : Bool) (trailers : Nat) : Bool :=
  motorVehicle && decide (trailers ≤ 1)

theorem unit_two_trailers (m : Bool) : isTransportUnit m 2 = false := by
  cases m <;> rfl

structure VehicleFacts where
  motorised : Bool          -- «veículo a motor destinado a circular na via pública»
  isTrailer : Bool          -- «quaisquer reboques»
  wheels : Nat
  designSpeedKmh : Nat
  railBound : Bool          -- «veículos que se deslocam sobre carris»
  mobileMachinery : Bool    -- «máquinas móveis»
  agriForestTractor : Bool  -- «tractores agrícolas e florestais»
  speedWithDGKmh : Nat      -- speed reached when carrying dangerous goods
  deriving Repr

/-- Positive part of 2.º g): motor vehicle with ≥ 4 wheels and design speed > 25 km/h, or any trailer. -/
def vehicleBase (v : VehicleFacts) : Bool :=
  (v.motorised && decide (4 ≤ v.wheels) && decide (25 < v.designSpeedKmh)) || v.isTrailer

/-- Source: DL 41-A/2010 [decreto] art. 2 g) (vigor 2026-11-02). «Veículo», reading A: the 40 km/h proviso
qualifies all three excluded classes. -/
def vehicleA (v : VehicleFacts) : Bool :=
  vehicleBase v &&
    !((v.railBound || v.mobileMachinery || v.agriForestTractor) && decide (v.speedWithDGKmh ≤ 40))

/-- Source: DL 41-A/2010 [decreto] art. 2 g) (vigor 2026-11-02). «Veículo», reading B: the 40 km/h proviso
qualifies only the agricultural and forestry tractors. -/
def vehicleB (v : VehicleFacts) : Bool :=
  vehicleBase v &&
    !(v.railBound || v.mobileMachinery || (v.agriForestTractor && decide (v.speedWithDGKmh ≤ 40)))

/-- The readings differ exactly for base vehicles that are rail-bound or mobile machinery and reach more
than 40 km/h with dangerous goods (reading A covers them, reading B excludes them). -/
theorem vehicle_readings_differ_iff (v : VehicleFacts) :
    vehicleA v ≠ vehicleB v ↔
      (vehicleBase v = true ∧ (v.railBound || v.mobileMachinery) = true ∧ 40 < v.speedWithDGKmh) := by
  obtain ⟨m, t, w, ds, r, mm, tr, s⟩ := v
  simp only [vehicleA, vehicleB]
  generalize vehicleBase _ = b
  cases b <;> cases r <;> cases mm <;> cases tr <;> by_cases hs : s ≤ 40 <;> simp [hs] <;> omega

/-- Reading B always covers at most what reading A covers. -/
theorem vehicleB_imp_A (v : VehicleFacts) (h : vehicleB v = true) : vehicleA v = true := by
  obtain ⟨m, t, w, ds, r, mm, tr, s⟩ := v
  simp only [vehicleA, vehicleB] at *
  generalize vehicleBase _ = b at *
  cases b <;> cases r <;> cases mm <;> cases tr <;> by_cases hs : s ≤ 40 <;> simp_all

/-! ## Arts. 6.º and 7.º — derogations -/

structure DerogationFacts where
  safetyNotCompromised : Bool
  nationalOnly : Bool
  boardDeliberation : Bool       -- deliberação do conselho directivo do IMTT, I. P.
  periodMonths : Nat
  communicatedToCommission : Bool
  deriving Repr

/-- Common procedural conditions of 6.º n.º 2 and 7.º n.º 2: board deliberation, period not above six years,
communication to the European Commission. -/
def derogationProcedureOk (d : DerogationFacts) : Bool :=
  d.boardDeliberation && decide (d.periodMonths ≤ 6 * 12) && d.communicatedToCommission

/-- Source: DL 41-A/2010 [decreto] art. 6 n.ºs 1-2 (vigor 1900-01-01). Less severe provisions for national
transport of small quantities, never for high/medium radioactivity matter. -/
def art6Valid (d : DerogationFacts) (smallQuantities highMediumRadioactive : Bool) : Bool :=
  d.safetyNotCompromised && d.nationalOnly && smallQuantities && !highMediumRadioactive &&
    derogationProcedureOk d

inductive LocalCase
  | shortDistance                         -- 7.º n.º 1 a)
  | localRail (predefinedRoute industrialProcess strictControls : Bool)  -- 7.º n.º 1 b)
  deriving Repr

def localCaseOk : LocalCase → Bool
  | .shortDistance => true
  | .localRail r i c => r && i && c

/-- Source: DL 41-A/2010 [decreto] art. 7 n.ºs 1-2 (vigor 1900-01-01). Different provisions for national
local transport (short distances, or predefined local rail routes in a controlled industrial process). -/
def art7Valid (d : DerogationFacts) (c : LocalCase) : Bool :=
  d.safetyNotCompromised && d.nationalOnly && localCaseOk c && derogationProcedureOk d

theorem art6_radioactive_never (d : DerogationFacts) (s : Bool) : art6Valid d s true = false := by
  simp [art6Valid]

theorem derogation_max_six_years (d : DerogationFacts) (h : derogationProcedureOk d = true) :
    d.periodMonths ≤ 72 := by
  simp [derogationProcedureOk] at h; omega

/-- Art. 7.º has no radioactivity exclusion: a valid short-distance derogation exists irrespective of it. -/
theorem radioactive_via_art7 :
    ∃ d : DerogationFacts, art6Valid d true true = false ∧ art7Valid d .shortDistance = true :=
  ⟨⟨true, true, true, 72, true⟩, by decide, by decide⟩

/-! ## Art. 10.º — sanctions on recognised training entities -/

inductive TrainingSanction
  | advertencia                 -- a) advertência escrita
  | anulacao                    -- b) anulação da validade de actos do processo formativo
  | suspensao (months : Nat)    -- c) suspensão do reconhecimento
  | revogacao                   -- d) revogação do reconhecimento
  deriving Repr

/-- Source: DL 41-A/2010 [decreto] art. 10 n.ºs 4-6 (vigor 1900-01-01). A sanction of n.º 5 is lawful only
for breach of n.º 3 (independence, equal treatment) or n.º 4 (prior notice of each course to IMTT), applied
by IMTT under adequacy and proportionality; suspension at most one year. -/
def trainingSanctionLawful (breachN3 breachN4 proportionate : Bool) : TrainingSanction → Bool
  | .suspensao m => (breachN3 || breachN4) && proportionate && decide (0 < m ∧ m ≤ 12)
  | _ => (breachN3 || breachN4) && proportionate

/-- Source: DL 41-A/2010 [decreto] art. 10 n.º 4 (vigor 1900-01-01). The entity must inform IMTT before
each training course (index of days: notice strictly before the start). -/
def priorNoticeOk (noticeDay courseStartDay : Nat) : Bool := decide (noticeDay < courseStartDay)

theorem no_sanction_without_breach (p : Bool) (s : TrainingSanction) :
    trainingSanctionLawful false false p s = false := by
  cases s <;> simp [trainingSanctionLawful]

/-! ## Art. 13.º — obligations -/

/-- The obligations of art. 13.º (alíneas as characters; alínea k) does not exist in n.º 4). -/
inductive Obl
  | n1 (c : Char) | n2 (c : Char) | n3 | n4 (c : Char) | n5 (c : Char) | n6 | n7 | n8 (c : Char)
  | n9 | n10 | n11 | n12 | n13 | n14
  deriving DecidableEq, Repr

/-- Source: DL 41-A/2010 [decreto] art. 13 n.ºs 1-14 (vigor 2026-11-02). The full list of obligations. -/
def allObl : List Obl :=
  ("abcdefghij".toList.map Obl.n1) ++ ("abcde".toList.map Obl.n2) ++ [Obl.n3] ++
  ("abcdefghijlmnop".toList.map Obl.n4) ++ ("ab".toList.map Obl.n5) ++ [Obl.n6, Obl.n7] ++
  ("abcdefg".toList.map Obl.n8) ++ [Obl.n9, Obl.n10, Obl.n11, Obl.n12, Obl.n13, Obl.n14]

theorem allObl_length : allObl.length = 48 := by decide

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 1 c) (vigor 2026-11-02). Copy of the transport document and
supplementary documentation kept for at least three months. -/
def retentionOk (monthsKept : Nat) : Bool := decide (3 ≤ monthsKept)

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 4 i), p) (vigor 2026-11-02). No passengers besides the crew;
no more than one trailer or semitrailer save the DL 132/2017 situations. -/
def carrierLoadOk (nonCrewPassengers trailers : Nat) (dl132Exception : Bool) : Bool :=
  decide (nonCrewPassengers = 0) && (decide (trailers ≤ 1) || dl132Exception)

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 8 b) (vigor 2026-11-02). Written notice to IMTT of the safety
adviser's appointment or release within five working days of the act (working-day index). -/
def adviserNoticeOk (actWD noticeWD : Nat) : Bool := decide (noticeWD ≤ actWD + 5)

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 8 d) (vigor 2026-11-02). Annual safety report for year `y`
done at the latest on 31 March of year `y + 1`. -/
def annualReportOk (y : Nat) (done : Date) : Bool := decide (done ≤ ⟨y + 1, 3, 31⟩)

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 8 e) (vigor 2026-11-02). Training records and written
emergency procedures kept for at least five years. -/
def trainingRecordsOk (yearsKept : Nat) : Bool := decide (5 ≤ yearsKept)

/-- Source: DL 41-A/2010 [decreto] art. 13 n.º 8 f), g) (vigor 2026-11-02). Accident report drawn up within
20 working days of the accident; copy sent to ANPC within 5 working days of its elaboration. -/
def accidentReportOk (accidentWD reportWD sentWD : Nat) : Bool :=
  decide (accidentWD ≤ reportWD ∧ reportWD ≤ accidentWD + 20 ∧ reportWD ≤ sentWD ∧ sentWD ≤ reportWD + 5)

theorem anpc_copy_bound (a r s : Nat) (h : accidentReportOk a r s = true) : s ≤ a + 25 := by
  simp [accidentReportOk] at h; omega

theorem anpc_copy_bound_tight (a : Nat) : accidentReportOk a (a + 20) (a + 25) = true := by
  simp [accidentReportOk]

/-! ## Art. 14.º — classification and the document reduction -/

inductive Cls | leve | grave
  deriving DecidableEq, Repr

/-- Source: DL 41-A/2010 [decreto] art. 14 n.º 2 (vigor 2026-11-02). RJCE grave: 13.º n.º 1 a), i); n.º 4
b), l), o); n.º 8 a), c); n.ºs 9, 10, 14 (the art. 10.º n.º 3 duties are handled separately). -/
def isGrave : Obl → Bool
  | .n1 c => c == 'a' || c == 'i'
  | .n4 c => c == 'b' || c == 'l' || c == 'o'
  | .n8 c => c == 'a' || c == 'c'
  | .n9 | .n10 | .n14 => true
  | _ => false

/-- Source: DL 41-A/2010 [decreto] art. 14 n.º 3 (vigor 2026-11-02). RJCE leve: 13.º n.º 1 b)–h), j); n.º 2
a)–e); n.º 3; n.º 4 a), c)–j), m), n), p); n.º 5 a), b); n.ºs 6, 7; n.º 8 b), d)–g); n.ºs 11, 12, 13. -/
def isLeve : Obl → Bool
  | .n1 c => ('b' ≤ c && c ≤ 'h') || c == 'j'
  | .n2 c => 'a' ≤ c && c ≤ 'e'
  | .n3 => true
  | .n4 c => c == 'a' || ('c' ≤ c && c ≤ 'j') || c == 'm' || c == 'n' || c == 'p'
  | .n5 c => c == 'a' || c == 'b'
  | .n6 | .n7 => true
  | .n8 c => c == 'b' || ('d' ≤ c && c ≤ 'g')
  | .n11 | .n12 | .n13 => true
  | _ => false

/-- Source: DL 41-A/2010 [decreto] art. 14 n.ºs 1-3 (vigor 2026-11-02). The class of each breach. -/
def classify (o : Obl) : Option Cls :=
  if isGrave o then some .grave else if isLeve o then some .leve else none

/-- Every art. 13.º obligation is in exactly one of n.ºs 2 and 3. -/
theorem art14_partition : allObl.all (fun o => isGrave o != isLeve o) = true := by decide

theorem art14_total : allObl.all (fun o => (classify o).isSome) = true := by decide

/-- Agent for RJCE frames. -/
inductive Agent | singular | micro | pequena | media | grande
  deriving DecidableEq, Repr

def Agent.isLegal : Agent → Bool
  | .singular => false
  | _ => true

/-- Source: DL 9/2021 [decreto] art. 167 (RJCE art. 18 a)-b), vigor 2021-01-29). Coima frames (cents) of the
leve and grave classes by agent. -/
def rjce : Cls → Agent → Nat × Nat
  | .leve, .singular => (15000, 50000)
  | .leve, .micro => (25000, 150000)
  | .leve, .pequena => (60000, 400000)
  | .leve, .media => (125000, 800000)
  | .leve, .grande => (150000, 1200000)
  | .grave, .singular => (65000, 150000)
  | .grave, .micro => (170000, 300000)
  | .grave, .pequena => (400000, 800000)
  | .grave, .media => (800000, 1600000)
  | .grave, .grande => (1200000, 2400000)

/-- The documents of 14.º n.º 10: 13.º n.º 1 b) and n.º 4 b), h). -/
def isDocumentObl : Obl → Bool
  | .n1 'b' | .n4 'b' | .n4 'h' => true
  | _ => false

/-- Source: DL 41-A/2010 [decreto] art. 14 n.º 10 (vigor 2026-11-02). Reduced frame 50–150 € (natural) /
100–300 € (legal person) when the document was not shown at the inspection but its existence is proven by
the end of the hearing-and-defence period. -/
def reducedFrame (a : Agent) : Nat × Nat := if a.isLegal then (10000, 30000) else (5000, 15000)

/-- Source: DL 41-A/2010 [decreto] art. 14 n.ºs 2, 3, 10 (vigor 2026-11-02). Applicable coima frame. -/
def coimaFrame (o : Obl) (a : Agent) (notShown provenInTime : Bool) : Option (Nat × Nat) :=
  match classify o with
  | none => none
  | some c => if isDocumentObl o && notShown && provenInTime then some (reducedFrame a) else some (rjce c a)

def allAgents : List Agent := [.singular, .micro, .pequena, .media, .grande]

/-- The reduction is a real one: both ends of the reduced frame lie strictly below those of the base RJCE
frame, for every n.º 10 document and every agent. -/
theorem reduced_below_base :
    allObl.all (fun o => !isDocumentObl o ||
      allAgents.all (fun a => match classify o with
        | some c => decide ((reducedFrame a).1 < (rjce c a).1 ∧ (reducedFrame a).2 < (rjce c a).2)
        | none => false)) = true := by decide

/-- The reduced frame overlaps the base frame (reduced maximum above the base minimum) only for a
microempresa under the leve documents 13.º n.º 1 b) and n.º 4 h) (300 € > 250 €); it touches it
(150 € = 150 €) only for a natural person there. Elsewhere the reduced maximum is below the base minimum. -/
theorem reduced_overlap_cases :
    allObl.all (fun o => !isDocumentObl o || allAgents.all (fun a => match classify o with
        | some c =>
            (decide ((rjce c a).1 < (reducedFrame a).2) == (c == .leve && a == .micro)) &&
            (decide ((reducedFrame a).2 = (rjce c a).1) == (c == .leve && a == .singular))
        | none => false)) = true := by decide

/-! ## Art. 15.º — offenders without establishment or domicile in Portugal -/

inductive Art15Outcome
  | notApplicable          -- domiciled / established in Portugal
  | paidMinimum            -- n.º 1
  | deposited              -- n.ºs 2-3
  | documentsSeized        -- n.ºs 4-5 (provisional seizure, guias de substituição)
  | vehicleImmobilised     -- n.º 7
  deriving DecidableEq, Repr

/-- Source: DL 41-A/2010 [decreto] art. 15 n.ºs 1-4, 7 (vigor 1900-01-01). Outcome at the inspection. -/
def art15Outcome (domiciledOrEstablished paysNow depositsNow declaresIntentButCannot : Bool) :
    Art15Outcome :=
  if domiciledOrEstablished then .notApplicable
  else if paysNow then .paidMinimum
  else if depositsNow then .deposited
  else if declaresIntentButCannot then .documentsSeized
  else .vehicleImmobilised

/-- Source: DL 41-A/2010 [decreto] art. 15 n.ºs 1-2 (vigor 1900-01-01). Amount due on the spot: the legal
minimum if paid voluntarily, otherwise a deposit equal to the maximum. -/
def art15Amount (frame : Nat × Nat) : Art15Outcome → Nat
  | .paidMinimum => frame.1
  | .deposited => frame.2
  | _ => 0

/-- Source: DL 41-A/2010 [decreto] art. 15 n.º 5 (vigor 1900-01-01). Guias de substituição valid to the end
of the first working day after the offence; on that date the provisional seizure becomes effective. -/
def guiaValidUntil (nextWorkingDay : Date → Date) (offence : Date) : Date := nextWorkingDay offence

theorem deposit_ge_payment (f : Nat × Nat) (h : f.1 ≤ f.2) :
    art15Amount f .paidMinimum ≤ art15Amount f .deposited := h

/-- With a 14.º n.º 10 document offence, the on-the-spot deposit is the base RJCE maximum, never the reduced
one (the reduction depends on later proof). -/
theorem art15_document_deposit :
    art15Amount (rjce .grave .singular) .deposited = 150000 ∧ (reducedFrame .singular).2 = 15000 := by
  decide

/-! ## Art. 18.º — proceeds of coimas -/

/-- Shares of the proceeds (cents, exact), in the order instructing entity, inspecting entity, State. -/
structure Split where
  instructing : Int
  inspecting : Int
  state : Int
  deriving Repr

/-- Source: DL 41-A/2010 [decreto] art. 18 n.º 1 a)-c) (vigor 1900-01-01). 20 % instructing entity, 20 %
inspecting entity (to the State when it cannot hold own revenue), 60 % State; amounts in 10⁻⁵ cent. -/
def art18Split (x : Cents) (inspectorOwnRevenue : Bool) : Split :=
  if inspectorOwnRevenue then ⟨scaled x 20000, scaled x 20000, scaled x 60000⟩
  else ⟨scaled x 20000, 0, scaled x 80000⟩

/-- Source: DL 41-A/2010 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Coimas applied under art. 23.º are own
revenue of the Autonomous Regions (whole amount, in cents). -/
def art18RegionShare (x : Cents) (appliedUnderArt23 : Bool) : Cents := if appliedUnderArt23 then x else 0

theorem art18_total (x : Cents) (b : Bool) :
    (art18Split x b).instructing + (art18Split x b).inspecting + (art18Split x b).state = scaled x 100000 := by
  cases b <;> simp [art18Split, scaled] <;> omega

theorem art18_state_share (x : Cents) (hx : 0 ≤ x) :
    (art18Split x true).state ≤ (art18Split x false).state := by
  unfold Cents at *
  simp [art18Split, scaled]; omega

/-! ## Art. 22.º — transitional provisions -/

/-- Source: DL 41-A/2010 [decreto] art. 22 n.ºs 1-2 (vigor 1900-01-01). Despacho 23 721/2006 (resp. 2338/2001)
stays in force until the IMTT deliberation executing 10.º n.º 1 (resp. the ANPC despacho of 13.º n.º 8 f)) is
approved. -/
def oldDespachoInForce (replacementApproved : Bool) : Bool := !replacementApproved

/-- Source: DL 41-A/2010 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Despachos 7560/2004 and 15 162/2004 in force
until 30 June 2015. -/
def art22n3InForce (d : Date) : Bool := decide (d ≤ ⟨2015, 6, 30⟩)

theorem art22_n3_expired : art22n3InForce snapshot = false := by decide

/-- Source: DL 41-A/2010 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Pre-1997 tanks, vehicles and wagons not
meeting annexes i/ii may still be used in purely national transport if built and approved under the
Portuguese rules applicable on 31 Dec 1996 and they keep the required safety level. -/
def grandfathered (built : Date) (nationalOnly approvedUnderNational1996 safetyMaintained : Bool) : Bool :=
  decide (built < ⟨1997, 1, 1⟩) && nationalOnly && approvedUnderNational1996 && safetyMaintained

theorem grandfather_cutoff : grandfathered ⟨1996, 12, 31⟩ true true true = true ∧
    grandfathered ⟨1997, 1, 1⟩ true true true = false := by decide

end Law.Acts.DL_41_A_2010.P007
