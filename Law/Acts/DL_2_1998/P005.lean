import Law.Common

/-!
# DL 2/1998 (annex: Código da Estrada, text of the 1998 reprint) — registration, driving titles, sanctions — batch 005

Articles formalized (all in context `anexo`): 117, 118, 119 (matrícula, livrete, cancelamento); 122, 123, 124, 125,
126, 127 (títulos de condução, categories, ages, restrictions); 129, 130 (novos exames, caducidade); 131 (seguro);
139, 141, 142, 144 (inibição de conduzir); 146, 147 (classification of graves / muito graves); 148, 149 (cassação,
interdição); 152, 153, 154, 155 (identification, voluntary payment, non-residents, procedure).

## Modelling choices and readings
* Amounts are in escudos (`Esc`, plain `Int`): `50000$00` is `50000`. The frames are `Frame lo hi`.
  "Se sanção mais grave não for aplicável por força de outra disposição legal" is an input `moreSevere : Bool`.
* Durations of inibição are in months (`MFrame`), as the statute states months and years only.
* Regulation-dependent rules ("nos termos de regulamento") are inputs, never invented: art. 117 n.º 3 and 4, art. 119 n.º 1
  (when a vehicle counts as destroyed), art. 122 n.º 8, art. 125 n.º 2, art. 126 n.º 7, art. 130 n.º 1 b).
* Art. 117: tractocarros, máquinas and motocultivadores follow n.º 3 only (input `regulationRequires`); the other motor
  vehicles and trailers follow n.º 1 and 2. "Tractor ou reboque agrícola ou florestal" in n.º 6: "agrícola ou florestal"
  is read as qualifying both; every tractor is taken as agricultural/forestal. A trailer of exactly 300 kg is exempt.
* Art. 118: the n.º 6 coima has three alternative triggers; each is an offence of its own.
* Art. 119: the destruction/disappearance trigger for n.º 1 and n.º 2 is the same input; n.º 5 makes a cancellation granted at
  the owner's request depend on there being no uncancelled encumbrance (it does not remove the owner's duty under n.º 2).
* Art. 122 n.º 4/5: a title is provisional while the holder was not already legally able to drive (any category), during
  the first 24 months, and beyond them while a procedure instituted in the first 24 months has no final decision; n.º 6
  excludes agricultural licences. After the final decision the statute fixes no status; art. 130 n.º 1 a) covers the
  effective ban (caducidade). We read: no longer provisional.
* Art. 123: A1 holders count as holders of a (restricted) category A for n.º 3. "Cujos valores excedam os previstos para
  a categoria B" (B+E) is read as: the set is not within B. Entitlements are modelled as a one-step closure of the held
  habilitations (`entitles`), following n.º 3 to 8.
* Art. 124: licence categories I, II, III form a chain (n.º 6, 7); the required category of an agricultural vehicle is `agriRequired`.
* Art. 125 n.º 4: licences of alíneas d), e), f) are valid only for holders without habitual residence in Portugal; the
  alíneas a) to c) are not limited.
* Art. 126: "idade mínima" counts completed years. A candidate must also satisfy the prerequisites of n.º 4 and 5 through the habilitations they hold (`entitles`).
* Art. 127: ages are compared on dates (`olderThan`): "idade até 65 anos" is read as "not older than 65 years" (including the
  65th birthday); "maior de 21 anos" as strictly older than 21 years. In n.º 2 the power/weight ratio is compared as
  power in W > 160 · weight in kg (0,16 kW/kg); a motorcycle with sidecar is restricted by the ratio alone, without the 25 kW test,
  exactly as the text is worded. The "peso" is an input.
* Art. 129: "fundadas dúvidas" is an input; n.º 2 is encoded as one sufficient ground.
* Art. 130: caducidade b) is under the regulation; "escalões etários" skipped are an input count.
* Art. 131 n.º 2: a trailer has no frame of its own (n.º 1 covers trailers, n.º 2 names only motociclo, automóvel and "outro
  veículo a motor"); we model `none` for a trailer and do not call it a finding because the trailer is normally covered with the towing vehicle.
* Art. 141: "pode não ser aplicada" and "podem ser reduzidos" are court choices (inputs); the condition is no grave or muito
  grave contra-ordenação practised in the last five years. Art. 144 n.º 2 discounts time served for the three-year window; the five years of art. 141 have no such discount.
* Art. 144: months are used (3 years = 36 months); the time served is subtracted from the time elapsed.
* Art. 146/147: classification is by `Act` (kind, place, magnitude). Excess of speed is in km/h; the alcohol rate is in mg/l of blood
  (0,8 g/l = 800); that an alcohol rate is an offence at all depends on art. 81 of the Code and is an input (the `alcohol` act exists).
* Art. 152 n.º 2: the owner is discharged only by proof of abusive use or by identifying a third party within the 15 days of n.º 1.
* Art. 154: when the offender declares willingness but cannot pay at the spot, the documents are seized (n.º 3); when
  nothing is paid, deposited or declared, the vehicle is seized (n.º 5). The case "documents seized and still not paid" is not
  said to lead to vehicle seizure and is not modelled as such.

## Findings
None.

## Left out
Art. 117 n.º 5, 118 n.º 1 and 4 (issue of the livrete, plate format by regulation), 119 n.º 4 and 6 (communications between
authorities, discretionary re-registration), 122 n.º 3 and 8 (issue, validity and registers), 124 n.º 1 and 2, 125 n.º 2, 3 and 6
(regulation, professional licences), 126 n.º 7 (regulation), 127 n.º 3 (restrictions fixed by the medical exam), 129 n.º 1 (the
authority's power is only encoded together with the n.º 2 ground), 148 n.º 5 and 6 and 149 n.º 3 (procedure, special exam by
regulation), 154 n.º 6 (the seized vehicle answers like the deposit) are organisational or refer to regulations.
-/

namespace Law.Acts.DL_2_1998.P005

open Law

/-! ## Common vocabulary -/

/-- Escudos, the unit of the 1998 text (`50000$00`). -/
abbrev Esc := Int

/-- A coima frame in escudos. -/
structure Frame where
  lo : Esc
  hi : Esc
  deriving DecidableEq, Repr

/-- A sanction frame in months. -/
structure MFrame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Vehicle kinds relevant to registration and driving titles. -/
inductive VKind
  | ciclomotor | motociclo | automovel | tractor | outroMotor | reboque
  | tractocarro | maquina | motocultivador
  deriving DecidableEq, Repr

/-- A vehicle: kind, whether it moves on rails, whether it is agricultural or forestal, and gross weight in kg. -/
structure Vehicle where
  kind : VKind
  onRails : Bool := false
  agroForestal : Bool := false
  grossWeightKg : Nat := 0
  deriving DecidableEq, Repr

/-- Gravity of a contra-ordenação (art. 146 and 147 for grave and muito grave). -/
inductive Gravity
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-! ## Art. 117 — Obrigatoriedade de matrícula -/

/-- Source: DL 2/1998 [anexo] art. 117 n.º 1, 2, 3 (vigor 1900-01-01). Whether a vehicle in circulation is subject to
matrícula: motor vehicles and trailers, except vehicles on rails and trailers of at most 300 kg (n.º 2); tractocarros,
machines and motocultivadores only where the regulation says so (n.º 3, input `regulationRequires`). -/
def subjectToRegistration (regulationRequires : Bool) (v : Vehicle) : Bool :=
  if v.onRails then false
  else match v.kind with
    | .tractocarro | .maquina | .motocultivador => regulationRequires
    | .reboque => decide (300 < v.grossWeightKg)
    | _ => true

/-- Source: DL 2/1998 [anexo] art. 117 n.º 4 (vigor 1900-01-01). A vehicle that must be presented at customs by the
entity admitting, importing, assembling or making it may leave without registration under the regulation's conditions
(`dispensed` is that condition being met). -/
def mustBeRegistered (regulationRequires dispensed : Bool) (v : Vehicle) : Bool :=
  subjectToRegistration regulationRequires v && !dispensed

/-- Source: DL 2/1998 [anexo] art. 117 n.º 6 (vigor 1900-01-01). The reduced coima applies to ciclomotor, tractocarro,
tractor and agricultural or forestal trailer. -/
def reduced117 (v : Vehicle) : Bool :=
  match v.kind with
  | .ciclomotor | .tractocarro | .tractor => true
  | .reboque => v.agroForestal
  | _ => false

/-- Source: DL 2/1998 [anexo] art. 117 n.º 6 (vigor 1900-01-01). Coima for putting an unregistered vehicle into
circulation: 50000$00 to 250000$00, or 25000$00 to 125000$00 for the reduced class. -/
def frame117 (v : Vehicle) : Frame :=
  if reduced117 v then ⟨25000, 125000⟩ else ⟨50000, 250000⟩

/-- Source: DL 2/1998 [anexo] art. 117 n.º 6 (vigor 1900-01-01). The offence: circulating a vehicle that must be
registered and is not; the sanction is the frame, if any. -/
def sanction117 (regulationRequires dispensed registered : Bool) (v : Vehicle) : Option Frame :=
  if mustBeRegistered regulationRequires dispensed v && !registered then some (frame117 v) else none

theorem frame117_reduced_is_half (v : Vehicle) (h : reduced117 v = true) :
    (frame117 v).lo * 2 = 50000 ∧ (frame117 v).hi * 2 = 250000 := by
  simp [frame117, h]

theorem trailer_300_exempt_301_not :
    subjectToRegistration false ⟨.reboque, false, false, 300⟩ = false ∧
    subjectToRegistration false ⟨.reboque, false, false, 301⟩ = true := by decide

/-- A vehicle on rails is never subject to registration, whatever the regulation says. -/
theorem rails_never_registered (r : Bool) (v : Vehicle) (h : v.onRails = true) :
    subjectToRegistration r v = false := by
  simp [subjectToRegistration, h]

/-! ## Art. 118 — Livrete e chapas de matrícula -/

/-- Facts about a registered vehicle's livrete and plates. -/
structure Livrete where
  lostOrIllegible : Bool
  replacementRequested : Bool
  annotatedByUnauthorised : Bool
  platesAsRegulated : Bool
  circulating : Bool
  characteristicsMatch : Bool
  deriving DecidableEq, Repr

/-- The offences of art. 118. -/
inductive Offence118
  | n5NoReplacement
  | n6Annotation
  | n6Plates
  | n6Mismatch
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 118 n.º 2, 3, 4, 5, 6 (vigor 1900-01-01). The offences committed: failing to request
a duplicate or replacement of a lost or illegible livrete (n.º 2, coima n.º 5); annotating it without competence (n.º 3),
vehicle without regulated plates (n.º 4), circulating with characteristics that differ from the livrete (n.º 6). -/
def offences118 (f : Livrete) : List Offence118 :=
  (if f.lostOrIllegible && !f.replacementRequested then [Offence118.n5NoReplacement] else []) ++
  (if f.annotatedByUnauthorised then [Offence118.n6Annotation] else []) ++
  (if !f.platesAsRegulated then [Offence118.n6Plates] else []) ++
  (if f.circulating && !f.characteristicsMatch then [Offence118.n6Mismatch] else [])

/-- Source: DL 2/1998 [anexo] art. 118 n.º 5, 6 (vigor 1900-01-01). Coima frames: 5000$00 to 25000$00 (n.º 5);
10000$00 to 50000$00 (n.º 6, "se sanção mais grave não for aplicável", input `moreSevere`). -/
def frame118 (moreSevere : Bool) : Offence118 → Option Frame
  | .n5NoReplacement => some ⟨5000, 25000⟩
  | _ => if moreSevere then none else some ⟨10000, 50000⟩

theorem compliant_no_offence118 :
    offences118 ⟨false, false, false, true, true, true⟩ = [] := by decide

/-- Lost livrete without a request, plus a mismatch, gives two separate offences. -/
theorem two_offences118 :
    offences118 ⟨true, false, false, true, true, false⟩ = [.n5NoReplacement, .n6Mismatch] := by decide

/-! ## Art. 119 — Cancelamento da matrícula -/

/-- Facts for art. 119. -/
structure Cancel where
  destroyedOrDisappeared : Bool
  ownerWishesToStopUsing : Bool
  uncancelledEncumbrance : Bool
  ownerRequested : Bool
  insurerInvolved : Bool
  insurerCommunicatedAndSentDocuments : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 119 n.º 1 (vigor 1900-01-01). The registration must be cancelled ex officio when the
vehicle is destroyed or has disappeared (as defined by regulation). -/
def cancelExOfficio (c : Cancel) : Bool := c.destroyedOrDisappeared

/-- Source: DL 2/1998 [anexo] art. 119 n.º 2 (vigor 1900-01-01). The owner must request cancellation in the cases of n.º 1. -/
def ownerMustRequest (c : Cancel) : Bool := c.destroyedOrDisappeared

/-- Source: DL 2/1998 [anexo] art. 119 n.º 2 (vigor 1900-01-01). The owner may also request it when no longer wishing to
use the vehicle on the public road. -/
def ownerMayRequest (c : Cancel) : Bool := c.destroyedOrDisappeared || c.ownerWishesToStopUsing

/-- Source: DL 2/1998 [anexo] art. 119 n.º 5 (vigor 1900-01-01). Cancellation at the owner's request depends on there
being no uncancelled or non-lapsed encumbrance (checked ex officio). -/
def cancellationGranted (c : Cancel) : Bool :=
  c.ownerRequested && ownerMayRequest c && !c.uncancelledEncumbrance

/-- Source: DL 2/1998 [anexo] art. 119 n.º 2, 3, 7 (vigor 1900-01-01). The offender is the owner who does not request
cancellation when he must (n.º 2), or the insurer that intervened and did not communicate and send the livrete and
título (n.º 3); coima 10000$00 to 50000$00 unless a more severe sanction applies (n.º 7). -/
def sanction119 (moreSevere : Bool) (c : Cancel) : List Frame :=
  if moreSevere then []
  else (if ownerMustRequest c && !c.ownerRequested then [⟨10000, 50000⟩] else []) ++
       (if c.insurerInvolved && !c.insurerCommunicatedAndSentDocuments then [⟨10000, 50000⟩] else [])

/-- An encumbrance blocks the cancellation but not the owner's duty: the owner who must request and does not is
still fined, and one who requests under an encumbrance is not fined but obtains no cancellation. -/
theorem encumbrance_blocks_cancellation_not_duty :
    (cancellationGranted ⟨true, false, true, true, false, false⟩ = false) ∧
    (sanction119 false ⟨true, false, true, true, false, false⟩ = []) ∧
    (sanction119 false ⟨true, false, true, false, false, false⟩ = [⟨10000, 50000⟩]) := by decide

/-! ## Art. 122 — Títulos de condução -/

/-- Source: DL 2/1998 [anexo] art. 122 n.º 1, 2 (vigor 1900-01-01). Carta for automóveis and motociclos above 50 cm3;
licença for motociclos of at most 50 cm3 and the other motor vehicles. -/
inductive TitleType | carta | licenca
  deriving DecidableEq, Repr

def titleFor (k : VKind) (cc : Nat) : TitleType :=
  match k with
  | .automovel => .carta
  | .motociclo => if 50 < cc then .carta else .licenca
  | _ => .licenca

/-- Facts about a driving title for n.º 4 and 5. -/
structure TitleFacts where
  alreadyHabilitated : Bool
  agriculturalLicence : Bool
  monthsSinceIssue : Nat
  proceedingInFirstTwoYears : Bool
  finalDecision : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 122 n.º 4, 5, 6 (vigor 1900-01-01). The title is provisional if its holder was not
already legally habilitated (n.º 4) and it is not an agricultural licence (n.º 6), during the first 24 months, and beyond
them while a procedure for a crime or contra-ordenação with proibição or inibição instituted in those 24 months has no
final decision (n.º 5). -/
def provisional (t : TitleFacts) : Bool :=
  !t.alreadyHabilitated && !t.agriculturalLicence &&
    (decide (t.monthsSinceIssue < 24) || (t.proceedingInFirstTwoYears && !t.finalDecision))

/-- Source: DL 2/1998 [anexo] art. 122 n.º 9, 10 (vigor 1900-01-01). A change of domicile must be communicated within 30
days; a later communication is the offence of n.º 10 (coima 10000$00 to 50000$00). -/
def lateDomicileNotice (days : Nat) : Bool := decide (30 < days)

/-- Source: DL 2/1998 [anexo] art. 122 n.º 7, 9, 10 (vigor 1900-01-01). Coima frame for annotating a title without
competence or late domicile notice, unless a more severe sanction applies. -/
def sanction122 (moreSevere unauthorisedAnnotation : Bool) (days : Nat) : Option Frame :=
  if moreSevere then none
  else if unauthorisedAnnotation || lateDomicileNotice days then some ⟨10000, 50000⟩ else none

theorem domicile_30_days_ok : lateDomicileNotice 30 = false ∧ lateDomicileNotice 31 = true := by decide

/-- A holder who was already habilitated, and the holder of an agricultural licence, never has a provisional title. -/
theorem never_provisional (t : TitleFacts) (h : t.alreadyHabilitated = true ∨ t.agriculturalLicence = true) :
    provisional t = false := by
  rcases h with h | h <;> simp [provisional, h]

/-- After 24 months without any proceeding the title is no longer provisional. -/
theorem definitive_after_two_years (t : TitleFacts) (h24 : 24 ≤ t.monthsSinceIssue)
    (hp : t.proceedingInFirstTwoYears = false) : provisional t = false := by
  have : ¬ t.monthsSinceIssue < 24 := by omega
  simp [provisional, this, hp]

/-- A pending procedure keeps the title provisional indefinitely (until a final decision). -/
theorem provisional_while_pending (t : TitleFacts) (h1 : t.alreadyHabilitated = false)
    (h2 : t.agriculturalLicence = false) (hp : t.proceedingInFirstTwoYears = true)
    (hf : t.finalDecision = false) : provisional t = true := by
  simp [provisional, h1, h2, hp, hf]

/-! ## Art. 123 — Carta de condução -/

/-- Categories of carta (n.º 1 and 2). -/
inductive Cat | A1 | A | B | BE | C | CE | D | DE
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 123 n.º 1 B (vigor 1998-01-31). A set of light car and trailer is within category B
iff the trailer weighs at most 750 kg or the whole set weighs at most 3500 kg with the trailer not heavier than the tare of
the towing vehicle. -/
def withinB (trailerGross combinedGross tara : Nat) : Bool :=
  decide (trailerGross ≤ 750) || (decide (combinedGross ≤ 3500) && decide (trailerGross ≤ tara))

/-- Source: DL 2/1998 [anexo] art. 123 n.º 1 B + E (vigor 1998-01-31). A set of light car and trailer is of category B+E
iff its values exceed those of category B. -/
def isBE (trailerGross combinedGross tara : Nat) : Bool := !withinB trailerGross combinedGross tara

/-- Source: DL 2/1998 [anexo] art. 123 n.º 1 C, C + E, D, D + E (vigor 1998-01-31). Heavy vehicle with a trailer: the
trailer of at most 750 kg stays in C (goods) or D (passengers); above 750 kg the set is C+E or D+E. -/
def heavyCat (passengers : Bool) (trailerGross : Nat) : Cat :=
  if passengers then (if trailerGross ≤ 750 then .D else .DE) else (if trailerGross ≤ 750 then .C else .CE)

/-- Source: DL 2/1998 [anexo] art. 123 n.º 1 A and n.º 2 (vigor 1998-01-31). Motorcycle above 50 cm3 is category A; the
subcategory A1 is at most 125 cm3 and at most 11 kW. -/
def isA1 (cc : Nat) (kw : Nat) : Bool := decide (cc ≤ 125) && decide (kw ≤ 11)

/-- Habilitations granted by a carta, directly or by the extensions of n.º 3 to 8. -/
inductive Hab
  | cat (c : Cat)
  | lowMoto        -- ciclomotores and motociclos up to 50 cm3 (n.º 3)
  | tractorLight   -- n.º 4 a): tractors up to 6000 kg
  | maquinaLight   -- n.º 4 b): light machines, motocultivadores, tractocarros, light industrial machines
  | tricycle       -- n.º 4 c): three-wheel motociclos and ciclomotores
  | tractorOther   -- n.º 5 c): other tractors, machines
  | tractorTrailer6000 -- n.º 6: tractor with trailer up to 6000 kg combined
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 123 n.º 3 to 8 (vigor 1998-01-31). Whether the holder of the habilitations `held` is
entitled to `h`: B by C (n.º 5 a); B+E by C+E or D+E (n.º 7); D+E by D and C+E together (n.º 8); low motorcycles by A
(or its restriction A1) (n.º 3); the n.º 4 vehicles by B (hence by C); other tractors by C (n.º 5 c); tractor with
trailer by B+E (hence C+E, D+E) (n.º 6). -/
def entitles (held : Hab → Bool) : Hab → Bool
  | .cat .B => held (.cat .B) || held (.cat .C)
  | .cat .BE => held (.cat .BE) || held (.cat .CE) || held (.cat .DE)
  | .cat .DE => held (.cat .DE) || (held (.cat .D) && held (.cat .CE))
  | .cat c => held (.cat c)
  | .lowMoto => held .lowMoto || held (.cat .A) || held (.cat .A1)
  | .tractorLight => held .tractorLight || held (.cat .B) || held (.cat .C)
  | .maquinaLight => held .maquinaLight || held (.cat .B) || held (.cat .C)
  | .tricycle => held .tricycle || held (.cat .B) || held (.cat .C)
  | .tractorOther => held .tractorOther || held (.cat .C)
  | .tractorTrailer6000 =>
      held .tractorTrailer6000 || held (.cat .BE) || held (.cat .CE) || held (.cat .DE)

/-- Source: DL 2/1998 [anexo] art. 123 n.º 9, 10 (vigor 1998-01-31). Coima for driving a vehicle of a category without
habilitation: 40000$00 to 200000$00 (n.º 9); for the holder of B or B+E driving an agricultural or forestal vehicle or
machine not covered: 20000$00 to 100000$00 (n.º 10). -/
def frame123 (needed : Hab) (held : Hab → Bool) (holdsBorBE agriOrForestalMachine : Bool) : Option Frame :=
  if entitles held needed then none
  else if holdsBorBE && agriOrForestalMachine then some ⟨20000, 100000⟩
  else some ⟨40000, 200000⟩

theorem C_entitles_B (held : Hab → Bool) (h : held (.cat .C) = true) : entitles held (.cat .B) = true := by
  simp [entitles, h]

theorem CE_entitles_BE (held : Hab → Bool) (h : held (.cat .CE) = true) : entitles held (.cat .BE) = true := by
  simp [entitles, h]

theorem DE_entitles_BE (held : Hab → Bool) (h : held (.cat .DE) = true) : entitles held (.cat .BE) = true := by
  simp [entitles, h]

theorem D_and_CE_entitle_DE (held : Hab → Bool) (h1 : held (.cat .D) = true) (h2 : held (.cat .CE) = true) :
    entitles held (.cat .DE) = true := by
  simp [entitles, h1, h2]

/-- D alone, or C+E alone, does not give D+E. -/
theorem D_alone_not_DE : entitles (fun h => h == .cat .D) (.cat .DE) = false := by decide
theorem CE_alone_not_DE : entitles (fun h => h == .cat .CE) (.cat .DE) = false := by decide

/-- A holder of B alone is not entitled to C, nor to other tractors. -/
theorem B_alone_not_C : entitles (fun h => h == .cat .B) (.cat .C) = false ∧
    entitles (fun h => h == .cat .B) .tractorOther = false := by decide

/-- A holder of B+E is entitled to tractor-with-trailer up to 6000 kg combined, but not to a plain B+E holder's C. -/
theorem BE_tractor6000 : entitles (fun h => h == .cat .BE) .tractorTrailer6000 = true := by decide

/-- A holder of C is entitled to everything B gives, including the n.º 4 vehicles. -/
theorem C_entitles_n4 : entitles (fun h => h == .cat .C) .tractorLight = true ∧
    entitles (fun h => h == .cat .C) .tricycle = true ∧ entitles (fun h => h == .cat .C) .maquinaLight = true := by decide

/-- A carta of category C does not entitle to the combination C+E. -/
theorem C_alone_not_CE : entitles (fun h => h == .cat .C) (.cat .CE) = false := by decide

/-- Category-A holders may ride the lighter motorcycles. -/
theorem A_entitles_lowMoto : entitles (fun h => h == .cat .A) .lowMoto = true := by decide

/-! ## Art. 124 — Licença de condução -/

/-- Habilitations granted by a licença (n.º 1 to 7). -/
inductive LicHab
  | ciclomotor | moto50 | agriI | agriII | agriIII | industrialUpTo2500
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 124 n.º 4 to 7 (vigor 1900-01-01). Whether a holder of licences `held` is entitled to
`h`: ciclomotores by a motociclo ≤ 50 cm3 licence (n.º 4); category I by II or III (n.º 6, 7); II by III (n.º 7);
industrial machines up to 2500 kg by category I, hence by II and III (n.º 5, 6, 7). -/
def entitlesLic (held : LicHab → Bool) : LicHab → Bool
  | .ciclomotor => held .ciclomotor || held .moto50
  | .moto50 => held .moto50
  | .agriI => held .agriI || held .agriII || held .agriIII
  | .agriII => held .agriII || held .agriIII
  | .agriIII => held .agriIII
  | .industrialUpTo2500 => held .industrialUpTo2500 || held .agriI || held .agriII || held .agriIII

/-- Agricultural or forestal vehicles by the n.º 3 descriptions; weights in kg. -/
inductive AgriVeh
  | motocultivadorSemiReboque
  | tractocarro (gross : Nat)
  | tractorSimples (maxWeight : Nat)
  | tractorComReboque (combinedGross : Nat)
  | maquinaLigeira
  | maquinaPesada
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 124 n.º 3 (vigor 1900-01-01). The category (1, 2 or 3 for I, II, III) required for an
agricultural or forestal vehicle: I motocultivador with semi-trailer and tractocarro up to 2500 kg; II tractor up to 3500 kg,
tractor with trailer up to 6000 kg combined, light machine, tractocarro above 2500 kg; III tractors and heavy machines (the rest). -/
def agriRequired : AgriVeh → Nat
  | .motocultivadorSemiReboque => 1
  | .tractocarro g => if g ≤ 2500 then 1 else 2
  | .tractorSimples w => if w ≤ 3500 then 2 else 3
  | .tractorComReboque w => if w ≤ 6000 then 2 else 3
  | .maquinaLigeira => 2
  | .maquinaPesada => 3

/-- Source: DL 2/1998 [anexo] art. 124 n.º 3, 6, 7 (vigor 1900-01-01). A licence of category `c` (1, 2, 3) covers a vehicle
iff `c` is at least the required category. -/
def agriCovers (c : Nat) (v : AgriVeh) : Bool := decide (agriRequired v ≤ c)

/-- Source: DL 2/1998 [anexo] art. 124 n.º 8 (vigor 1900-01-01). Coima 20000$00 to 100000$00 for the holder of a licence
valid only for ciclomotores driving a motociclo ≤ 50 cm3, or the holder of an agricultural licence
driving a vehicle of a category it does not cover. -/
def sanction124 (held : LicHab → Bool) (needed : LicHab) : Option Frame :=
  if entitlesLic held needed then none else some ⟨20000, 100000⟩

theorem agriRequired_mono_tractorSimples (w w' : Nat) (h : w ≤ w') :
    agriRequired (.tractorSimples w) ≤ agriRequired (.tractorSimples w') := by
  simp only [agriRequired]; split <;> split <;> omega

theorem agriRequired_mono_tractorComReboque (w w' : Nat) (h : w ≤ w') :
    agriRequired (.tractorComReboque w) ≤ agriRequired (.tractorComReboque w') := by
  simp only [agriRequired]; split <;> split <;> omega

theorem agriRequired_mono_tractocarro (w w' : Nat) (h : w ≤ w') :
    agriRequired (.tractocarro w) ≤ agriRequired (.tractocarro w') := by
  simp only [agriRequired]; split <;> split <;> omega

/-- Chain of categories: III covers I and II. -/
theorem agri_chain (v : AgriVeh) (c c' : Nat) (h : c ≤ c') (hc : agriCovers c v = true) :
    agriCovers c' v = true := by
  simp [agriCovers] at *; omega

/-- A plain tractor of 4000 kg needs category III, whereas a tractor of 4000 kg with a trailer up to 6000 kg combined
needs only II: the n.º 3 table is not monotone in "adding a trailer". -/
theorem simple_tractor_vs_with_trailer :
    agriRequired (.tractorSimples 4000) = 3 ∧ agriRequired (.tractorComReboque 6000) = 2 := by decide

/-- A holder of a ≤ 50 cm3 motociclo licence is entitled to ciclomotores; the holder of a ciclomotor-only licence is not
entitled to the motociclo (n.º 8, first limb). -/
theorem moto50_gives_ciclomotor : entitlesLic (fun h => h == .moto50) .ciclomotor = true := by decide
theorem ciclomotor_only_not_moto50 : entitlesLic (fun h => h == .ciclomotor) .moto50 = false := by decide

/-! ## Art. 125 — Outros títulos -/

/-- Titles of n.º 1. -/
inductive OtherTitle
  | licencaEspecial | cartaMacau | licencaEEE | licencaConvencao | licencaReciprocidade | licencaInternacional
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 125 n.º 4 (vigor 1900-01-01). The licences of alíneas d), e), f) (treaty, reciprocity,
international) are valid for driving only for those without habitual residence in Portugal. -/
def residenceRestricted : OtherTitle → Bool
  | .licencaConvencao | .licencaReciprocidade | .licencaInternacional => true
  | _ => false

/-- Source: DL 2/1998 [anexo] art. 125 n.º 4, 5 (vigor 1900-01-01). The holder may exercise driving iff of the minimum age
required for the corresponding habilitation (n.º 5) and, for the licences of d), e), f), without habitual residence in
Portugal (n.º 4). -/
def mayDriveWithOther (t : OtherTitle) (habitualResidentPT : Bool) (ageYears minAge : Nat) : Bool :=
  decide (minAge ≤ ageYears) && !(residenceRestricted t && habitualResidentPT)

/-- Source: DL 2/1998 [anexo] art. 125 n.º 7 (vigor 1900-01-01). Coima 50000$00 to 250000$00 for driving in breach of
n.º 4 or 5. -/
def sanction125 (t : OtherTitle) (habitualResidentPT : Bool) (ageYears minAge : Nat) : Option Frame :=
  if mayDriveWithOther t habitualResidentPT ageYears minAge then none else some ⟨50000, 250000⟩

/-- A resident in Portugal may use an EEA licence or a Macau carta (a, b, c are not restricted), but not an
international licence. -/
theorem resident_eea_ok_international_not :
    mayDriveWithOther .licencaEEE true 30 18 = true ∧ mayDriveWithOther .licencaInternacional true 30 18 = false := by decide

/-- The age requirement applies to every title. -/
theorem underage_never_may (t : OtherTitle) (r : Bool) (a m : Nat) (h : a < m) :
    mayDriveWithOther t r a m = false := by
  simp [mayDriveWithOther]; omega

/-! ## Art. 126 — Requisitos para a obtenção de títulos de condução -/

/-- A candidate for a driving title. -/
structure Candidate where
  ageYears : Nat
  physicallyMentallyPsychologicallyFit : Bool
  residentInPortugal : Bool
  serving : Bool            -- proibição, inibição or interdição de concessão in force
  passedExam : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 126 n.º 1 (vigor 1900-01-01). The cumulative requirements a) to e), with `minAge` the
minimum age of the habilitation sought. -/
def satisfiesN1 (c : Candidate) (minAge : Nat) : Bool :=
  decide (minAge ≤ c.ageYears) && c.physicallyMentallyPsychologicallyFit && c.residentInPortugal &&
    !c.serving && c.passedExam

/-- Source: DL 2/1998 [anexo] art. 126 n.º 2 (vigor 1900-01-01). Minimum age for a carta: A1 16; A, B, B+E 18; C and C+E
21, or 18 with the professional certificate; D and D+E 21. -/
def minAgeCarta (c : Cat) (hasCAP : Bool) : Nat :=
  match c with
  | .A1 => 16
  | .A | .B | .BE => 18
  | .C | .CE => if hasCAP then 18 else 21
  | .D | .DE => 21

/-- Source: DL 2/1998 [anexo] art. 126 n.º 3 (vigor 1900-01-01). Minimum age for a licença: ciclomotor 16; motociclo
≤ 50 cm3 16; agricultural categories I and II 16; III 18. -/
def minAgeLic : LicHab → Nat
  | .agriIII => 18
  | _ => 16

/-- Source: DL 2/1998 [anexo] art. 126 n.º 4, 5 (vigor 1900-01-01). Prerequisite habilitation: C and D need B; B+E, C+E, D+E
need B, C, D respectively. -/
def prerequisite : Cat → Option Cat
  | .C | .D | .BE => some .B
  | .CE => some .C
  | .DE => some .D
  | _ => none

/-- Source: DL 2/1998 [anexo] art. 126 n.º 1, 2, 4, 5 (vigor 1900-01-01). A candidate may obtain a carta of category `c` iff
n.º 1 holds with the age of n.º 2 and the prerequisite habilitation (through `entitles`) is held. -/
def canObtainCarta (c : Cat) (cand : Candidate) (hasCAP : Bool) (held : Hab → Bool) : Bool :=
  satisfiesN1 cand (minAgeCarta c hasCAP) &&
    (match prerequisite c with
     | none => true
     | some p => entitles held (.cat p))

/-- Source: DL 2/1998 [anexo] art. 126 n.º 1, 3, 6 (vigor 1900-01-01). A candidate may obtain a licence iff n.º 1 holds with the
age of n.º 3, and, when under 18, with the written consent of whoever exercises parental authority (n.º 6). -/
def canObtainLicence (l : LicHab) (cand : Candidate) (parentalConsent : Bool) : Bool :=
  satisfiesN1 cand (minAgeLic l) && (decide (18 ≤ cand.ageYears) || parentalConsent)

/-- The professional certificate lowers the age for C and C+E to 18 and never raises it. -/
theorem cap_lowers_age (c : Cat) : minAgeCarta c true ≤ minAgeCarta c false := by
  cases c <;> simp [minAgeCarta]

/-- Chain of prerequisites: whoever may obtain C+E held C, and holding C gives B (art. 123 n.º 5 a). -/
theorem CE_chain (cand : Candidate) (cap : Bool) (held : Hab → Bool)
    (h : canObtainCarta .CE cand cap held = true) : entitles held (.cat .C) = true := by
  simp [canObtainCarta, prerequisite] at h
  exact h.2

theorem CE_chain_B (cand : Candidate) (cap : Bool) (held : Hab → Bool)
    (h : canObtainCarta .CE cand cap held = true) : entitles held (.cat .B) = true := by
  have := CE_chain cand cap held h
  simp [entitles] at this ⊢
  exact Or.inr this

/-- The consent of n.º 6 is irrelevant for licence III (18 years): no candidate under 18 can satisfy n.º 1 for it. -/
theorem consent_irrelevant_agriIII (cand : Candidate) (p q : Bool)
    (h : canObtainLicence .agriIII cand p = true) : canObtainLicence .agriIII cand q = true := by
  have h18 : 18 ≤ cand.ageYears := by
    simp [canObtainLicence, satisfiesN1, minAgeLic] at h; omega
  simp [canObtainLicence, h18] at h ⊢
  exact h

/-- The consent of n.º 6 matters only for 16- and 17-year-olds: 16 is the only age below 18 for any licence. -/
theorem consent_needed_example :
    canObtainLicence .ciclomotor ⟨16, true, true, false, true⟩ false = false ∧
    canObtainLicence .ciclomotor ⟨16, true, true, false, true⟩ true = true := by decide

/-- Whoever may obtain a carta must be at least 16 (the lowest age). -/
theorem carta_min_16 (c : Cat) (cand : Candidate) (cap : Bool) (held : Hab → Bool)
    (h : canObtainCarta c cand cap held = true) : 16 ≤ cand.ageYears := by
  have h1 : satisfiesN1 cand (minAgeCarta c cap) = true := by
    simp [canObtainCarta] at h; exact h.1
  have h2 : minAgeCarta c cap ≤ cand.ageYears := by
    simp [satisfiesN1] at h1; exact h1.1.1.1.1
  have h3 : 16 ≤ minAgeCarta c cap := by cases c <;> simp [minAgeCarta] <;> split <;> omega
  omega

/-! ## Art. 127 — Restrições ao exercício da condução -/

/-- `birth` plus `n` years is strictly before `today`: the person is strictly older than `n` years. -/
def olderThan (birth today : Date) (n : Nat) : Bool :=
  decide (Date.mk (birth.y + n) birth.m birth.d < today)

/-- Source: DL 2/1998 [anexo] art. 127 n.º 1 (vigor 1900-01-01). Only drivers not older than 65 years may drive automóveis of
categories D and D+E, and of C+E when the gross weight exceeds 20000 kg. -/
def maxAgeApplies (c : Cat) (grossKg : Nat) : Bool :=
  match c with
  | .D | .DE => true
  | .CE => decide (20000 < grossKg)
  | _ => false

def mayDriveByAge (c : Cat) (grossKg : Nat) (birth today : Date) : Bool :=
  !maxAgeApplies c grossKg || !olderThan birth today 65

/-- A motorcycle for art. 127 n.º 2: power in W, weight in kg, with or without sidecar. -/
structure Moto where
  powerW : Nat
  weightKg : Nat
  sidecar : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 127 n.º 2 (vigor 1900-01-01). The motorcycles subject to the restriction: power above
25 kW with a ratio above 0,16 kW/kg, or, with sidecar, a ratio above 0,16 kW/kg (power ratio compared as W > 160 · kg). -/
def restrictedMoto (m : Moto) : Bool :=
  let ratio := decide (160 * m.weightKg < m.powerW)
  (decide (25000 < m.powerW) && ratio) || (m.sidecar && ratio)

/-- Facts of a rider for n.º 2 a) and b). -/
structure Rider where
  monthsHabilitatedA : Nat
  monthsBannedSince : Nat
  birth : Date
  passedPracticalOnMotoNoSidecarAtLeast35kW : Bool
  deriving Repr

/-- Source: DL 2/1998 [anexo] art. 127 n.º 2 a), b) (vigor 1900-01-01). Who may ride a restricted motorcycle: a) habilitated
in category A for at least two years, not counting the time banned (the subtraction is saturating); or b) older than 21 and
having passed a practical test on a motorcycle without sidecar of at least 35 kW. -/
def mayRideRestricted (r : Rider) (today : Date) : Bool :=
  decide (24 ≤ r.monthsHabilitatedA - r.monthsBannedSince) ||
    (olderThan r.birth today 21 && r.passedPracticalOnMotoNoSidecarAtLeast35kW)

def mayRide (m : Moto) (r : Rider) (today : Date) : Bool :=
  !restrictedMoto m || mayRideRestricted r today

/-- Source: DL 2/1998 [anexo] art. 127 n.º 4, 5, 6 (vigor 1900-01-01). Coima for driving without the imposed restrictions
(n.º 4, unless a more severe sanction applies) or without the imposed adaptations (n.º 5): 10000$00 to 50000$00; for
breach of n.º 1 and 2: 25000$00 to 125000$00 (n.º 6). -/
def frame127 (breachN1N2 breachRestriction breachAdaptation moreSevere : Bool) : List Frame :=
  (if breachN1N2 then [⟨25000, 125000⟩] else []) ++
  (if breachRestriction && !moreSevere then [⟨10000, 50000⟩] else []) ++
  (if breachAdaptation then [⟨10000, 50000⟩] else [])

/-- A sidecar motorcycle of low power but ratio above 0,16 is restricted; one without sidecar of the same power is not. -/
theorem sidecar_restricts_low_power :
    restrictedMoto ⟨20000, 100, true⟩ = true ∧ restrictedMoto ⟨20000, 100, false⟩ = false := by decide

/-- At exactly 25 kW without sidecar the motorcycle is not restricted ("superior a 25 kW"). -/
theorem exactly_25kW_free : restrictedMoto ⟨25000, 10, false⟩ = false := by decide

/-- Route b) is open on the day after the 21st birthday and not on the birthday itself. -/
theorem older_than_21_strict :
    olderThan ⟨2000, 5, 10⟩ ⟨2021, 5, 10⟩ 21 = false ∧ olderThan ⟨2000, 5, 10⟩ ⟨2021, 5, 11⟩ 21 = true := by decide

/-- A driver who is exactly 65 on the day may still drive a bus; one day later may not. -/
theorem age65_boundary :
    mayDriveByAge .D 0 ⟨1950, 3, 3⟩ ⟨2015, 3, 3⟩ = true ∧ mayDriveByAge .D 0 ⟨1950, 3, 3⟩ ⟨2015, 3, 4⟩ = false := by decide

/-- A heavy C+E set up to 20000 kg is not subject to the age limit. -/
theorem CE_20000_no_age_limit : maxAgeApplies .CE 20000 = false ∧ maxAgeApplies .CE 20001 = true := by decide

/-! ## Art. 129 — Novos exames -/

/-- Source: DL 2/1998 [anexo] art. 129 n.º 1, 2 (vigor 1900-01-01). The authority may order medical inspection, psychological
exam and a new driving exam when there are well-founded doubts (input `doubts`); n.º 2 says that three contra-ordenações
sanctionable with inibição (grave or muito grave) in a period of three years, or two if muito graves, are one such ground. -/
def doubtGround129 (gravesOrMuitoGravesIn3y muitoGravesIn3y : Nat) : Bool :=
  decide (3 ≤ gravesOrMuitoGravesIn3y) || decide (2 ≤ muitoGravesIn3y)

def mayOrderNewExam (doubts : Bool) (gravesOrMuitoGravesIn3y muitoGravesIn3y : Nat) : Bool :=
  doubts || doubtGround129 gravesOrMuitoGravesIn3y muitoGravesIn3y

/-- Source: DL 2/1998 [anexo] art. 129 n.º 3 (vigor 1900-01-01). The court must order the exams when it tries an offence
carrying proibição or inibição and there are well-founded reasons to presume it came from dangerous inaptitude. -/
def courtMustOrderExams (offenceCarriesBan wellFoundedReasons : Bool) : Bool := offenceCarriesBan && wellFoundedReasons

/-- Source: DL 2/1998 [anexo] art. 129 n.º 4 (vigor 1900-01-01). The exchange of a foreign title may be conditioned on a new
exam when the residence requirement of art. 128 n.º 1 c) cannot be proved or the title's authenticity is in doubt. -/
def exchangeMayRequireExam (cannotProveResidence authenticityDoubts : Bool) : Bool := cannotProveResidence || authenticityDoubts

/-- The two muito graves threshold is reachable with fewer offences than the general one: two muito graves are enough, but
two graves are not. Muito graves are themselves graves-or-muito-graves, so two muito graves plus nothing else is two. -/
theorem two_muito_graves_enough : doubtGround129 2 2 = true ∧ doubtGround129 2 0 = false := by decide

/-! ## Art. 130 — Caducidade do título de condução -/

/-- Facts for the lapse of a driving title. -/
structure Lapse where
  provisionalTitle : Bool
  effectiveBanOrInibicao : Bool
  notRevalidated : Bool
  failedOrRefusedExam : Bool
  skippedAgeBands : Nat
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 130 n.º 1 (vigor 1900-01-01). The title lapses when a) it is provisional and an effective
ban or inibição is applied; b) it is not revalidated as regulated (only for the categories requiring revalidation); c) the
holder does not submit to, or fails, an exam of art. 129 n.º 1 to 3. -/
def lapsed (l : Lapse) : Bool :=
  (l.provisionalTitle && l.effectiveBanOrInibicao) || l.notRevalidated || l.failedOrRefusedExam

/-- Source: DL 2/1998 [anexo] art. 130 n.º 2 (vigor 1900-01-01). A driver who lets two successive age bands for revalidation
pass may revalidate only by passing the exam of art. 126 n.º 1 e), unless he proves having held an identical valid
document in the period. -/
def revalidationNeedsExam (l : Lapse) (provedValidDocument : Bool) : Bool :=
  decide (2 ≤ l.skippedAgeBands) && !provedValidDocument

/-- Source: DL 2/1998 [anexo] art. 130 n.º 3 (vigor 1900-01-01). After a lapse under n.º 1 a) a new identical title is obtained
only after a new exam. -/
def newTitleNeedsExam (l : Lapse) : Bool := l.provisionalTitle && l.effectiveBanOrInibicao

/-- Outcome of driving with a lapsed title. -/
inductive LapsedDriving
  | habilitated
  | coima (f : Frame)
  | notHabilitated
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 130 n.º 4, 5 (vigor 1900-01-01). The holder of a lapsed title is not habilitated for all legal
purposes, except that driving with a title lapsed under n.º 1 b) before the two age bands of n.º 2 have passed is a
coima of 20000$00 to 100000$00. -/
def drivingLapsed (l : Lapse) : LapsedDriving :=
  if !lapsed l then .habilitated
  else if l.notRevalidated && !(l.provisionalTitle && l.effectiveBanOrInibicao) && !l.failedOrRefusedExam &&
      decide (l.skippedAgeBands < 2) then .coima ⟨20000, 100000⟩
  else .notHabilitated

/-- Two skipped bands turn the mild coima into non-habilitation (art. 130 n.º 4, i.e. the crime of art. 3 of the decree). -/
theorem two_bands_cliff :
    drivingLapsed ⟨false, false, true, false, 1⟩ = .coima ⟨20000, 100000⟩ ∧
    drivingLapsed ⟨false, false, true, false, 2⟩ = .notHabilitated := by decide

/-- A lapse by n.º 1 a) is never mild, whatever the age bands. -/
theorem lapse_a_never_mild (n : Nat) :
    drivingLapsed ⟨true, true, false, false, n⟩ = .notHabilitated := by
  simp [drivingLapsed, lapsed]

/-- A title that lapsed for failing an exam is never mild. -/
theorem lapse_c_never_mild (p b : Bool) (n : Nat) :
    drivingLapsed ⟨p, b, false, true, n⟩ = .notHabilitated := by
  simp [drivingLapsed, lapsed]

/-! ## Art. 131 — Obrigação de seguro -/

/-- Source: DL 2/1998 [anexo] art. 131 n.º 1, 2 (vigor 1900-01-01). A motor vehicle or trailer circulating on a public way
must have civil liability insurance (n.º 1); the coima is 50000$00 to 250000$00 for a motociclo or automóvel and 30000$00 to
150000$00 for another motor vehicle (n.º 2); a trailer has no frame of its own. -/
def frame131 (k : VKind) : Option Frame :=
  match k with
  | .motociclo | .automovel => some ⟨50000, 250000⟩
  | .reboque => none
  | _ => some ⟨30000, 150000⟩

def sanction131 (k : VKind) (insured : Bool) : Option Frame := if insured then none else frame131 k

theorem uninsured_trailer_no_frame : sanction131 .reboque false = none := by decide

/-- The frame for other motor vehicles is three fifths of the one for automóveis, at both ends. -/
theorem frame131_other_is_three_fifths :
    ((frame131 .ciclomotor).map (·.lo * 5)) = some (3 * 50000) ∧ ((frame131 .ciclomotor).map (·.hi * 5)) = some (3 * 250000) := by
  decide

/-! ## Art. 139 — Inibição de conduzir -/

/-- Source: DL 2/1998 [anexo] art. 139 n.º 1, 2 (vigor 1900-01-01). Grave and muito grave contra-ordenações carry the
accessory sanction of inibição; its duration is 1 to 12 months (grave) or 2 to 24 months (muito grave). -/
def inibicao (g : Gravity) : Option MFrame :=
  match g with
  | .leve => none
  | .grave => some ⟨1, 12⟩
  | .muitoGrave => some ⟨2, 24⟩

/-- Source: DL 2/1998 [anexo] art. 139 n.º 3 (vigor 1900-01-01). The inibição is served on consecutive days and covers all
motor vehicles (so there is no category-specific inibição). -/
def inibicaoCoversAllMotorVehicles : Bool := true

/-- Source: DL 2/1998 [anexo] art. 139 n.º 4 (vigor 1900-01-01). Driving while barred by a final decision is punished as
qualified disobedience. -/
def qualifiedDisobedience (barredByFinalDecision driving : Bool) : Bool := barredByFinalDecision && driving

/-- The muito grave frame has exactly twice the limits of the grave one. -/
theorem muitoGrave_double_grave :
    (inibicao .grave).map (fun f => (f.lo * 2, f.hi * 2)) = (inibicao .muitoGrave).map (fun f => (f.lo, f.hi)) := by decide

/-! ## Art. 141 — Dispensa e atenuação especial -/

/-- Source: DL 2/1998 [anexo] art. 141 n.º 1, 2 (vigor 1900-01-01). With no grave or muito grave contra-ordenação practised in
the last five years, the inibição of a grave contra-ordenação may be waived (court's choice `waive`) and the limits of the
inibição of a muito grave one may be halved (court's choice `halve`). `none` means no inibição. -/
def inibicao141 (g : Gravity) (noGraveInFiveYears waive halve : Bool) : Option MFrame :=
  match g with
  | .leve => none
  | .grave => if noGraveInFiveYears && waive then none else inibicao .grave
  | .muitoGrave =>
      if noGraveInFiveYears && halve then some ⟨1, 12⟩ else inibicao .muitoGrave

/-- Halving the muito grave frame gives exactly the grave frame. -/
theorem halved_muitoGrave_is_grave : inibicao141 .muitoGrave true false true = inibicao .grave := by decide

/-- Without the five-year clean record nothing changes. -/
theorem no_attenuation_without_clean_record (g : Gravity) (w h : Bool) :
    inibicao141 g false w h = inibicao g := by
  cases g <;> simp [inibicao141, inibicao]

/-! ## Art. 142 — Suspensão da execução e caução -/

/-- Source: DL 2/1998 [anexo] art. 142 n.º 1, 2, 3 (vigor 1900-01-01). The inibição may be suspended when the general penal
law's presuppositions for suspension are met (input), for a period between 6 months and 2 years, and the suspension may be
conditioned on a good-conduct deposit. -/
def mayBeSuspended (penalPresuppositions : Bool) (periodMonths : Nat) : Bool :=
  penalPresuppositions && decide (6 ≤ periodMonths) && decide (periodMonths ≤ 24)

/-- Source: DL 2/1998 [anexo] art. 142 n.º 4 (vigor 1900-01-01). The good-conduct deposit lies between 25000$00 and 250000$00
(its amount within that frame depends on the duration of the inibição and the offender's economic situation). -/
def cautionFrame : Frame := ⟨25000, 250000⟩

theorem caution_is_ten_fold : cautionFrame.hi = 10 * cautionFrame.lo := by decide

/-! ## Art. 144 — Reincidência -/

/-- A prior grave or muito grave contra-ordenação practised by the driver. -/
structure Prior where
  sanctioned : Bool
  monthsAgoPractised : Nat
  monthsServedInInterval : Nat  -- inibição, proibição or interdição served in the interval
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 144 n.º 1, 2 (vigor 1900-01-01). A prior sanctioned offence practised less than three years
(36 months) ago, not counting the time during which the offender served inibição, proibição or interdição, makes the driver
reincident. -/
def priorMakesReincident (p : Prior) : Bool :=
  p.sanctioned && decide (p.monthsAgoPractised - p.monthsServedInInterval < 36)

def reincident (ps : List Prior) : Bool := ps.any priorMakesReincident

/-- Source: DL 2/1998 [anexo] art. 144 n.º 3 (vigor 1900-01-01). In case of reincidência the minimum limits of art. 139 n.º 2 are
doubled (the maxima stay). -/
def inibicao144 (g : Gravity) (isReincident : Bool) : Option MFrame :=
  (inibicao g).map fun f => if isReincident then ⟨2 * f.lo, f.hi⟩ else f

/-- Source: DL 2/1998 [anexo] art. 141 n.º 1 (vigor 1900-01-01). The clean-record condition: no prior grave or muito grave
practised in the last 60 months (the time served is not discounted here). -/
def cleanFiveYears (ps : List Prior) : Bool := ps.all fun p => decide (60 ≤ p.monthsAgoPractised)

/-- The doubled minimum never exceeds the maximum: the reincident frame is well formed. -/
theorem reincident_frame_wellformed (g : Gravity) (r : Bool) (f : MFrame) (h : inibicao144 g r = some f) :
    f.lo ≤ f.hi := by
  cases g <;> cases r <;> simp [inibicao144, inibicao] at h <;> subst h <;> decide

/-- Without discounting the time served, a driver cannot be both reincident and have the clean record of art. 141. -/
theorem reincident_excludes_clean_if_nothing_served (ps : List Prior)
    (hs : ∀ p ∈ ps, p.monthsServedInInterval = 0) (hr : reincident ps = true) : cleanFiveYears ps = false := by
  simp only [reincident, List.any_eq_true, priorMakesReincident, Bool.and_eq_true, decide_eq_true_eq] at hr
  obtain ⟨p, hp, _, hlt⟩ := hr
  have := hs p hp
  cases hc : cleanFiveYears ps
  · rfl
  · exfalso
    simp only [cleanFiveYears, List.all_eq_true, decide_eq_true_eq] at hc
    have := hc p hp
    omega

/-- Interaction (reading: the five years of art. 141 are not discounted by art. 144 n.º 2): a prior practised 62 months ago, with
30 months served in the interval, makes the driver reincident (62 - 30 = 32 < 36) and also leaves the five-year record clean
(62 ≥ 60); the statute does not say how doubling of the minimum (art. 144 n.º 3) and halving or waiver (art. 141) combine. -/
theorem reincident_and_clean_possible :
    reincident [⟨true, 62, 30⟩] = true ∧ cleanFiveYears [⟨true, 62, 30⟩] = true := by decide

/-! ## Art. 146 and 147 — Classification -/

/-- Where the act took place. -/
inductive Place | inLocality | outsideLocality | motorway
  deriving DecidableEq, Repr

/-- The acts listed in art. 146 and 147 (alíneas in the comments). -/
inductive Kind
  | wrongWay                                -- 146 a)
  | speedOverLimit (lightOrMoto : Bool) (excess : Nat) -- 146 b), 147 h)
  | speedOverDriverLimit (excess : Nat)     -- 146 c), 147 h)
  | speedInappropriate                      -- 146 d)
  | rightOfWayAndManeuvers                  -- 146 e)
  | stopOnMotorwayShoulder                  -- 146 f)
  | heavyVehicleMotorwayRules               -- 146 g)
  | pedestrianRules                         -- 146 h)
  | failToStop                              -- 146 i)
  | continuousLine                          -- 146 j)
  | noLights                                -- 146 l)
  | alcohol (bloodMgPerL : Nat)             -- 146 m), 147 i)
  | noWarningSign                           -- 146 n), 147 c)
  | stopOnRoadwayNearHazard (within50m : Bool) -- 147 a)
  | nightParkingOnRoadway                   -- 147 b)
  | highBeamGlare                           -- 147 d)
  | motorwayWrongAccess                     -- 147 e)
  | motorwaySeparators                      -- 147 f)
  | drugs                                   -- 147 j)
  deriving DecidableEq, Repr

/-- An act and its place. -/
structure Act where
  kind : Kind
  place : Place
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 147 (vigor 1900-01-01). The muito grave acts: a) stopping or parking on the roadway outside
localities within 50 m of crossings, bends or hills with insufficient visibility, and on motorway roadways; b) parking at night
on the roadway outside localities; c) no warning sign on motorways; d) glaring high beams; e) wrong entry or exit of motorways;
f) use of the separators; g) 146 a), e), l) on motorways; h) speed excess above 60 (light vehicles or motorcycles) or 40 (other
motor vehicles) over the limits, or above 40 over the driver's limit; i) alcohol above 0,8 g/l; j) drugs. -/
def isMuitoGrave (a : Act) : Bool :=
  match a.kind with
  | .stopOnRoadwayNearHazard w => (decide (a.place = .outsideLocality) && w) || decide (a.place = .motorway)
  | .nightParkingOnRoadway => decide (a.place = .outsideLocality)
  | .noWarningSign => decide (a.place = .motorway)
  | .highBeamGlare => true
  | .motorwayWrongAccess => true
  | .motorwaySeparators => true
  | .wrongWay | .rightOfWayAndManeuvers | .noLights => decide (a.place = .motorway)
  | .speedOverLimit light e => decide ((if light then 60 else 40) < e)
  | .speedOverDriverLimit e => decide (40 < e)
  | .alcohol bac => decide (800 < bac)
  | .drugs => true
  | _ => false

/-- Source: DL 2/1998 [anexo] art. 146 (vigor 1900-01-01). The grave acts: a) wrong way; b) speed excess above 30 km/h
(light vehicles or motorcycles) or 20 km/h (other motor vehicles); c) excess above 20 km/h over the driver's limit; d) speed
excessive for the vehicle, road, weather or traffic; e) right of way, overtaking, turning, reversing and level crossing rules;
f) stopping or parking on motorway shoulders; g) heavy vehicles on motorways; h) pedestrians; i) failure to stop; j) continuous
line; l) no lights; m) alcohol; n) no warning sign outside localities. -/
def isGraveOrMore (a : Act) : Bool :=
  match a.kind with
  | .wrongWay | .speedInappropriate | .rightOfWayAndManeuvers | .stopOnMotorwayShoulder | .heavyVehicleMotorwayRules
  | .pedestrianRules | .failToStop | .continuousLine | .noLights | .alcohol _ => true
  | .speedOverLimit light e => decide ((if light then 30 else 20) < e)
  | .speedOverDriverLimit e => decide (20 < e)
  | .noWarningSign => decide (a.place = .outsideLocality) || decide (a.place = .motorway)
  | _ => isMuitoGrave a

/-- Gravity of an act according to art. 146 and 147 (`leve` stands for "not listed there"). -/
def gravity (a : Act) : Gravity :=
  if isMuitoGrave a then .muitoGrave else if isGraveOrMore a then .grave else .leve

/-- Speed excess for a light vehicle or motorcycle: ≤ 30 not listed, 31 to 60 grave, above 60 muito grave. -/
theorem speed_light_bands (e : Nat) (p : Place) :
    gravity ⟨.speedOverLimit true e, p⟩ =
      (if 60 < e then .muitoGrave else if 30 < e then .grave else .leve) := by
  simp only [gravity, isMuitoGrave, isGraveOrMore]
  by_cases h1 : 60 < e <;> by_cases h2 : 30 < e <;> simp [h1, h2] <;> omega

/-- Speed excess for other motor vehicles: ≤ 20 not listed, 21 to 40 grave, above 40 muito grave. -/
theorem speed_other_bands (e : Nat) (p : Place) :
    gravity ⟨.speedOverLimit false e, p⟩ =
      (if 40 < e then .muitoGrave else if 20 < e then .grave else .leve) := by
  simp only [gravity, isMuitoGrave, isGraveOrMore]
  by_cases h1 : 40 < e <;> by_cases h2 : 20 < e <;> simp [h1, h2] <;> omega

/-- Excess over the driver's limit: ≤ 20 not listed, 21 to 40 grave, above 40 muito grave. -/
theorem speed_driver_bands (e : Nat) (p : Place) :
    gravity ⟨.speedOverDriverLimit e, p⟩ =
      (if 40 < e then .muitoGrave else if 20 < e then .grave else .leve) := by
  simp only [gravity, isMuitoGrave, isGraveOrMore]
  by_cases h1 : 40 < e <;> by_cases h2 : 20 < e <;> simp [h1, h2] <;> omega

/-- Order of gravity. -/
def Gravity.rank : Gravity → Nat
  | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Gravity is monotone in the speed excess for each of the three speed tests. -/
theorem speed_gravity_mono (light : Bool) (p : Place) (e e' : Nat) (h : e ≤ e') :
    (gravity ⟨.speedOverLimit light e, p⟩).rank ≤ (gravity ⟨.speedOverLimit light e', p⟩).rank := by
  cases light
  · rw [speed_other_bands, speed_other_bands]
    by_cases a : 40 < e <;> by_cases b : 20 < e <;> by_cases c : 40 < e' <;> by_cases d : 20 < e' <;>
      simp [a, b, c, d, Gravity.rank] <;> omega
  · rw [speed_light_bands, speed_light_bands]
    by_cases a : 60 < e <;> by_cases b : 30 < e <;> by_cases c : 60 < e' <;> by_cases d : 30 < e' <;>
      simp [a, b, c, d, Gravity.rank] <;> omega

/-- 147 g): the acts of 146 a), e), l) are grave in general and muito grave on motorways. -/
theorem motorway_upgrade (k : Kind) (hk : k = .wrongWay ∨ k = .rightOfWayAndManeuvers ∨ k = .noLights) :
    gravity ⟨k, .motorway⟩ = .muitoGrave ∧ gravity ⟨k, .inLocality⟩ = .grave ∧ gravity ⟨k, .outsideLocality⟩ = .grave := by
  rcases hk with rfl | rfl | rfl <;> decide

/-- Alcohol: any alcohol act is grave, and muito grave only above 0,8 g/l (800 mg/l). -/
theorem alcohol_bands (bac : Nat) (p : Place) :
    gravity ⟨.alcohol bac, p⟩ = (if 800 < bac then .muitoGrave else .grave) := by
  simp only [gravity, isMuitoGrave, isGraveOrMore]
  by_cases h : 800 < bac <;> simp [h]

/-- The warning sign is grave outside localities and muito grave on motorways (147 c)); inside localities it is not listed. -/
theorem warning_sign_bands :
    gravity ⟨.noWarningSign, .inLocality⟩ = .leve ∧ gravity ⟨.noWarningSign, .outsideLocality⟩ = .grave ∧
    gravity ⟨.noWarningSign, .motorway⟩ = .muitoGrave := by decide

/-- Stopping on the shoulder of a motorway (146 f) stays grave, while stopping on its roadway (147 a) is muito grave. -/
theorem motorway_shoulder_vs_roadway :
    gravity ⟨.stopOnMotorwayShoulder, .motorway⟩ = .grave ∧
    gravity ⟨.stopOnRoadwayNearHazard false, .motorway⟩ = .muitoGrave := by decide

/-! ## Art. 148 — Cassação -/

/-- Source: DL 2/1998 [anexo] art. 148 n.º 2 (vigor 1900-01-01). Within five years, three muito graves, or five graves or muito
graves (counting both kinds) are liable to reveal unsuitability for driving. -/
def inidoneityIndicated (muitoGravesIn5y gravesOrMuitoGravesIn5y : Nat) : Bool :=
  decide (3 ≤ muitoGravesIn5y) || decide (5 ≤ gravesOrMuitoGravesIn5y)

/-- Source: DL 2/1998 [anexo] art. 148 n.º 4 (vigor 1900-01-01). Within five years, three crimes or contra-ordenações of driving
under the influence of alcohol or drugs are liable to reveal a tendency to abuse. -/
def abuseTendencyIndicated (influenceOffencesIn5y : Nat) : Bool := decide (3 ≤ influenceOffencesIn5y)

/-- Source: DL 2/1998 [anexo] art. 148 n.º 1, 3 (vigor 1900-01-01). The court may order cassação when the driver is judged
unsuitable given the gravity and his personality (input `judgedUnsuitable`), or is found dependent or prone to abuse (input
`dependentByExpertExam`, ordered where there was driving under influence). -/
def mayOrderCassacao (judgedUnsuitable dependentByExpertExam : Bool) : Bool := judgedUnsuitable || dependentByExpertExam

/-- The expert exam of n.º 3 may be ordered only in case of driving under influence. -/
def expertExamMayBeOrdered (drivingUnderInfluence : Bool) : Bool := drivingUnderInfluence

theorem three_muito_graves_indicate : inidoneityIndicated 3 3 = true ∧ inidoneityIndicated 2 4 = false := by decide

/-! ## Art. 149 — Interdição da concessão -/

/-- Source: DL 2/1998 [anexo] art. 149 n.º 1 (vigor 1900-01-01). The court bars any new carta or licence for a motor vehicle of
any category for one to five years. -/
def interdictionYearsOk (y : Nat) : Bool := decide (1 ≤ y) && decide (y ≤ 5)

/-- Source: DL 2/1998 [anexo] art. 149 n.º 2 (vigor 1900-01-01). When the cassação was ordered for dependence or tendency to
abuse (art. 148 n.º 1 b)), the barred period may be extended by one to three years if the situation persists at its end. -/
def prorogationYearsOk (groundIsDependence situationPersists : Bool) (y : Nat) : Bool :=
  groundIsDependence && situationPersists && decide (1 ≤ y) && decide (y ≤ 3)

/-- With one extension the total bar is at most eight years and at least two; without the dependence ground it is at most five. -/
theorem total_bar_bounds (a b : Nat) (ha : interdictionYearsOk a = true)
    (hb : prorogationYearsOk true true b = true) : 2 ≤ a + b ∧ a + b ≤ 8 := by
  simp [interdictionYearsOk, prorogationYearsOk] at ha hb; omega

theorem no_prorogation_without_dependence (s : Bool) (y : Nat) : prorogationYearsOk false s y = false := by
  simp [prorogationYearsOk]

/-! ## Art. 152 — Identificação do condutor -/

/-- Source: DL 2/1998 [anexo] art. 152 n.º 1, 2 (vigor 1900-01-01). When the author cannot be identified, the owner (or
equivalent) is summoned to identify him within 15 days; his liability is removed only by proof of abusive use of the vehicle or
by identifying a third party as the offender (within the 15 days). -/
def ownerDischarged (abusiveUseProved thirdPartyIdentified : Bool) (daysToIdentify : Nat) : Bool :=
  abusiveUseProved || (thirdPartyIdentified && decide (daysToIdentify ≤ 15))

/-- Source: DL 2/1998 [anexo] art. 152 n.º 3 (vigor 1900-01-01). When the liability falls on a natural person without a carta or
licence, or on a legal person, the inibição is replaced by seizure of the vehicle for 1 to 12 months (grave) or 2 to 24 months
(muito grave). -/
def seizureInsteadOfInibicao (g : Gravity) (naturalWithoutTitle legalPerson : Bool) : Option MFrame :=
  if naturalWithoutTitle || legalPerson then inibicao g else none

theorem seizure_same_frames (g : Gravity) : seizureInsteadOfInibicao g true false = inibicao g := by
  simp [seizureInsteadOfInibicao]

/-- The deadline is the 15th day inclusive. -/
theorem identify_day15 : ownerDischarged false true 15 = true ∧ ownerDischarged false true 16 = false := by decide

/-! ## Art. 153 — Cumprimento voluntário -/

/-- The terms of a voluntary payment. -/
structure Payment where
  amountIsMinimum : Bool
  costsDue : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 153 n.º 1, 2, 3 (vigor 1900-01-01). Voluntary payment is at the minimum of the coima; within 20
days of the notification it is without extra costs (n.º 2); after that and until the decision it is still allowed, but with the
costs due (n.º 3); after the decision it is not allowed. -/
def voluntaryPayment (daysSinceNotification : Nat) (beforeDecision : Bool) : Option Payment :=
  if daysSinceNotification ≤ 20 then some ⟨true, false⟩
  else if beforeDecision then some ⟨true, true⟩
  else none

/-- Result of voluntary payment on the procedure: archived, unless grave or muito grave, in which case it goes on, restricted to
the inibição. -/
inductive Procedure | archived | continuesForInibicao
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 153 n.º 4 (vigor 1900-01-01). Effect of the voluntary payment on the procedure. -/
def afterPayment (g : Gravity) : Procedure :=
  match g with
  | .leve => .archived
  | _ => .continuesForInibicao

theorem payment_window_cliff :
    voluntaryPayment 20 true = some ⟨true, false⟩ ∧ voluntaryPayment 21 true = some ⟨true, true⟩ ∧
    voluntaryPayment 21 false = none := by decide

/-- Voluntary payment is always at the minimum of the frame; only the costs depend on timing. -/
theorem payment_always_minimum (d : Nat) (b : Bool) (p : Payment) (h : voluntaryPayment d b = some p) :
    p.amountIsMinimum = true := by
  unfold voluntaryPayment at h
  by_cases h1 : d ≤ 20
  · simp [h1] at h; subst h; rfl
  · by_cases h2 : b = true
    · simp [h1, h2] at h; subst h; rfl
    · simp [h1, h2] at h

/-! ## Art. 154 — Infractores não domiciliados em Portugal -/

/-- Facts at the moment the offence is verified. -/
structure NonResident where
  domiciledInPortugal : Bool
  paidOrDepositedAtVerification : Bool
  declaredWillingButUnable : Bool
  deriving DecidableEq, Repr

/-- Measure taken at verification. -/
inductive Measure154 | none | documentsSeized | vehicleSeized
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 154 n.º 1 (vigor 1900-01-01). The offender not domiciled in Portugal who does not wish to pay
voluntarily deposits the maximum of the coima provided for the offence. -/
def depositRequired (maxCoima : Esc) : Esc := maxCoima

/-- Source: DL 2/1998 [anexo] art. 154 n.º 2, 3, 5 (vigor 1900-01-01). Payment or deposit is made at verification; if the offender
declares he wishes to pay or deposit but cannot, the carta, livrete and title of ownership are seized until payment (n.º 3); if
nothing is paid or deposited, the vehicle is seized (n.º 5). A domiciled offender is not subject to this article. -/
def measure154 (f : NonResident) : Measure154 :=
  if f.domiciledInPortugal || f.paidOrDepositedAtVerification then .none
  else if f.declaredWillingButUnable then .documentsSeized
  else .vehicleSeized

/-- Source: DL 2/1998 [anexo] art. 154 n.º 4 (vigor 1900-01-01). The substitute guides for the seized documents are valid until
the first business day after the day of the offence; `isBusinessDay` is an input calendar and the search looks at most 14 days
ahead. -/
def guideValidUntil (isBusinessDay : Date → Bool) (offenceDay : Date) : Option Date :=
  ((List.range 14).map fun k => Date.addDays offenceDay (k + 1)).find? isBusinessDay

theorem guide_after_offence (isB : Date → Bool) (d e : Date) (h : guideValidUntil isB d = some e) :
    ∃ k, k < 14 ∧ e = Date.addDays d (k + 1) := by
  unfold guideValidUntil at h
  have hm := List.mem_of_find?_eq_some h
  simp only [List.mem_map, List.mem_range] at hm
  obtain ⟨k, hk, rfl⟩ := hm
  exact ⟨k, hk, rfl⟩

theorem nothing_paid_vehicle_seized : measure154 ⟨false, false, false⟩ = .vehicleSeized := by decide
theorem domiciled_untouched (a b : Bool) : measure154 ⟨true, a, b⟩ = .none := by simp [measure154]

/-! ## Art. 155 — Procedimento para aplicação das sanções -/

/-- Contents of the notification before the decision. -/
structure Notification where
  factsOfInfraction : Bool
  applicableSanctions : Bool
  defencePeriodAndPlace : Bool
  voluntaryPaymentPossibilityTermsAndConsequences : Bool
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [anexo] art. 155 n.º 1 (vigor 1900-01-01). The notification must contain all of a) to d). -/
def notificationComplete (n : Notification) : Bool :=
  n.factsOfInfraction && n.applicableSanctions && n.defencePeriodAndPlace &&
    n.voluntaryPaymentPossibilityTermsAndConsequences

/-- Source: DL 2/1998 [anexo] art. 155 n.º 2 (vigor 1900-01-01). The defence is written, within 20 days of the notification, naming
at most three witnesses. -/
def defenceValid (daysSinceNotification witnesses : Nat) : Bool :=
  decide (daysSinceNotification ≤ 20) && decide (witnesses ≤ 3)

/-- Source: DL 2/1998 [anexo] art. 155 n.º 3 (vigor 1900-01-01). Whoever pays voluntarily may still defend himself, but only on
the gravity of the infraction and the inibição applicable. -/
inductive DefenceScope | full | gravityAndInibicaoOnly
  deriving DecidableEq, Repr

def defenceScope (paidVoluntarily : Bool) : DefenceScope :=
  if paidVoluntarily then .gravityAndInibicaoOnly else .full

/-- The windows of art. 155 n.º 2 and 153 n.º 2 coincide: the defence is in time exactly when the payment without costs is
possible. -/
theorem defence_and_payment_windows (d : Nat) :
    (defenceValid d 0 = true) ↔ ((voluntaryPayment d true).map (·.costsDue) = some false) := by
  unfold defenceValid voluntaryPayment
  by_cases h : d ≤ 20 <;> simp [h]

end Law.Acts.DL_2_1998.P005
