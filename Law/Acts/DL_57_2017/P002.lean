import Law.Common

/-!
# DL 57/2017 (radio equipment) - distributors' infractions (art. 46) and transitional rule (art. 51)

## Articles formalized (`DL 57/2017 [decreto]`)
46 (the whole article: classification of each infraction by gravity, the fine frames by size of the offender, the
accessory sanction), 51 (the whole article).

## Modelling choices and readings
* Money is in cents (1 EUR = 100).
* Each alinea of n.º 1, 2 and 3 is one constructor of `Infraction`; the gravity is the number it is listed under
  (`Infraction.gravity`). The text of alinea 2 d) ("qualquer das obrigacoes previstas na alinea c) do n.º 2 do artigo 14.º,
  exceto a prevista na alinea b) do numero seguinte") is one constructor `g2d` for the breach of the other limbs of that
  duty; the limb carved out is `m3b`, which is classified as very serious.
* The size of the offender is `Size`; the statute names natural person, micro, small, medium and large enterprise and does
  not define the categories here, so which one applies is an input.
* Art. 46 n.º 7: the accessory sanction (forfeiture of the equipment) is available for 2 a) to f) and for 3 a), b), c), d),
  e), h) and j) only; `accessoryAllowed`.
* Art. 51 n.º 2: "ate 13 de junho de 2017" is read as inclusive of that day. Conformity with DL 192/2000 is an input.
  The rule says such equipment "podem ser disponibilizados"; whether other requirements of the DL still bind is left out.

## Findings
None. Observations: `frame_max_ten_times_min` (every frame has maximum = 10 x minimum), `frames_overlap_across_gravity`
(the frames of different gravity overlap, so the gravity does not determine an ordering of the fines).

## Left out
* The substance of the duties cited (arts. 4-A, 10, 14, 15, 35, 37, 40), which are other articles.
* The general rules on fining (negligence halving the frames, attempt, etc.), which are in other acts.
-/

namespace Law.Acts.DL_57_2017.P002

open Law

/-- Gravity of an infraction (art. 46 n.º 1, 2, 3). -/
inductive Gravity
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The offender classes of art. 46 n.º 4 to 6. -/
inductive Size
  | singular | micro | pequena | media | grande
  deriving DecidableEq, Repr

/-- The infractions of art. 46, named by the number and alinea under which they are listed. -/
inductive Infraction
  /-- n.º 1 a): missing notice on radio equipment shown in a demonstration (art. 10 n.º 2). -/
  | l1a
  /-- n.º 2 a): charger bundled without the option to buy without it (art. 4-A). -/
  | g2a
  /-- n.º 2 b): no visible, legible, indelible CE marking (art. 14 n.º 2 a)). -/
  | g2b
  /-- n.º 2 c): no safety instructions in Portuguese (art. 14 n.º 2 b)). -/
  | g2c
  /-- n.º 2 d): other breaches of art. 14 n.º 2 c), except the one in n.º 3 b). -/
  | g2d
  /-- n.º 2 e): no label with the information of art. 11 n.º 1 u) (art. 14 n.º 2 k)). -/
  | g2e
  /-- n.º 2 f): no pictogram on whether a charger is included (art. 14 n.º 2 l)). -/
  | g2f
  /-- n.º 3 a): demonstration without the measures prescribed by ANACOM (art. 10 n.º 3). -/
  | m3a
  /-- n.º 3 b): no certification that the equipment can be used in a Member State (art. 14 n.º 2 c)). -/
  | m3b
  /-- n.º 3 c): equipment not conforming to the essential requirements (art. 14 n.º 2 d)). -/
  | m3c
  /-- n.º 3 d): no information on a risk to manufacturer, importer, authorities (art. 14 n.º 2 e)). -/
  | m3d
  /-- n.º 3 e): storage or transport conditions harm conformity (art. 14 n.º 2 f)). -/
  | m3e
  /-- n.º 3 f): no immediate corrective measures (art. 14 n.º 2 g), art. 35 n.º 7). -/
  | m3f
  /-- n.º 3 g): no information to market surveillance authorities on a risk (art. 14 n.º 2 h)). -/
  | m3g
  /-- n.º 3 h): documentation not supplied on reasoned request in time (art. 14 n.º 2 i)). -/
  | m3h
  /-- n.º 3 i): no cooperation in risk elimination (art. 14 n.º 2 j), art. 35 n.º 7, art. 37 n.º 2). -/
  | m3i
  /-- n.º 3 j): breach of art. 15 n.º 1 and 2 or art. 40 n.º 6. -/
  | m3j
  deriving DecidableEq, Repr

/-- Source: DL 57/2017 [decreto] art. 46 n.º 1 a), 2 a)-f), 3 a)-j) (vigor 2024-04-06). Gravity of each infraction:
leve under n.º 1, grave under n.º 2, muito grave under n.º 3. -/
def Infraction.gravity : Infraction → Gravity
  | .l1a => .leve
  | .g2a | .g2b | .g2c | .g2d | .g2e | .g2f => .grave
  | .m3a | .m3b | .m3c | .m3d | .m3e | .m3f | .m3g | .m3h | .m3i | .m3j => .muitoGrave

/-- Source: DL 57/2017 [decreto] art. 46 n.º 4 a)-e), 5 a)-e), 6 a)-e) (vigor 2024-04-06). Fine frame (minimum, maximum),
in cents, by gravity and size of the offender. -/
def frame : Gravity → Size → Cents × Cents
  | .leve, .singular => (10000, 100000)
  | .leve, .micro => (20000, 200000)
  | .leve, .pequena => (50000, 500000)
  | .leve, .media => (100000, 1000000)
  | .leve, .grande => (250000, 2500000)
  | .grave, .singular => (37500, 375000)
  | .grave, .micro => (50000, 500000)
  | .grave, .pequena => (125000, 1250000)
  | .grave, .media => (250000, 2500000)
  | .grave, .grande => (650000, 6500000)
  | .muitoGrave, .singular => (75000, 750000)
  | .muitoGrave, .micro => (100000, 1000000)
  | .muitoGrave, .pequena => (250000, 2500000)
  | .muitoGrave, .media => (500000, 5000000)
  | .muitoGrave, .grande => (1250000, 12500000)

/-- Source: DL 57/2017 [decreto] art. 46 n.º 4, 5, 6 (vigor 2024-04-06). The fine `c` is within the legal frame for the
infraction `i` committed by an offender of size `s`. -/
def fineInFrame (i : Infraction) (s : Size) (c : Cents) : Prop :=
  (frame i.gravity s).1 ≤ c ∧ c ≤ (frame i.gravity s).2

instance (i : Infraction) (s : Size) (c : Cents) : Decidable (fineInFrame i s c) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DL 57/2017 [decreto] art. 46 n.º 7 (vigor 2024-04-06). The accessory sanction of forfeiture of the equipment
to the State may be applied to 2 a) to f) and to 3 a), b), c), d), e), h) and j). -/
def accessoryAllowed : Infraction → Bool
  | .l1a => false
  | .g2a | .g2b | .g2c | .g2d | .g2e | .g2f => true
  | .m3a | .m3b | .m3c | .m3d | .m3e => true
  | .m3f | .m3g => false
  | .m3h => true
  | .m3i => false
  | .m3j => true

/-- Source: DL 57/2017 [decreto] art. 46 n.º 7 (vigor 2024-04-06). Whether forfeiture may be ordered: the infraction is one
listed in n.º 7. -/
def mayOrderForfeiture (i : Infraction) : Prop := accessoryAllowed i = true

/-! ## Art. 51 -/

/-- Source: DL 57/2017 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Art. 6 n.º 1 applies from 12 June 2018 (inclusive). -/
def art6n1Applies (today : Date) : Prop := (⟨2018, 6, 12⟩ : Date) ≤ today

instance (t : Date) : Decidable (art6n1Applies t) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DL 57/2017 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Radio equipment conforming to DL 192/2000 and placed on
the market up to 13 June 2017 (inclusive) may be made available on the market or put into service. -/
def mayBeMadeAvailable (conformsDL192_2000 : Prop) (placedOnMarket : Date) : Prop :=
  conformsDL192_2000 ∧ placedOnMarket ≤ (⟨2017, 6, 13⟩ : Date)

/-! ## Theorems -/

/-- Every frame has maximum equal to ten times the minimum. -/
theorem frame_max_ten_times_min (g : Gravity) (s : Size) :
    (frame g s).2 = 10 * (frame g s).1 := by
  cases g <;> cases s <;> decide

/-- Every frame is a proper interval of positive amounts. -/
theorem frame_pos_lt (g : Gravity) (s : Size) :
    0 < (frame g s).1 ∧ (frame g s).1 < (frame g s).2 := by
  cases g <;> cases s <;> decide

/-- For each gravity, minimum and maximum grow with the size of the offender. -/
theorem frame_mono_size (g : Gravity) :
    (frame g .singular).1 ≤ (frame g .micro).1 ∧ (frame g .micro).1 ≤ (frame g .pequena).1 ∧
    (frame g .pequena).1 ≤ (frame g .media).1 ∧ (frame g .media).1 ≤ (frame g .grande).1 ∧
    (frame g .singular).2 ≤ (frame g .micro).2 ∧ (frame g .micro).2 ≤ (frame g .pequena).2 ∧
    (frame g .pequena).2 ≤ (frame g .media).2 ∧ (frame g .media).2 ≤ (frame g .grande).2 := by
  cases g <;> decide

/-- For each size, minimum and maximum grow with the gravity. -/
theorem frame_mono_gravity (s : Size) :
    (frame .leve s).1 < (frame .grave s).1 ∧ (frame .grave s).1 < (frame .muitoGrave s).1 ∧
    (frame .leve s).2 < (frame .grave s).2 ∧ (frame .grave s).2 < (frame .muitoGrave s).2 := by
  cases s <;> decide

/-- The frames of different gravity overlap: a 1 000 EUR fine is legal both for a leve infraction and for a very serious
one when committed by a natural person; so gravity is not recoverable from the amount of the fine. -/
theorem frames_overlap_across_gravity :
    fineInFrame .l1a .singular 100000 ∧ fineInFrame .g2a .singular 100000 ∧ fineInFrame .m3a .singular 100000 := by
  decide

/-- The very serious frame of a natural person (750-7 500) lies inside the grave frame of a medium enterprise
(2 500-25 000) only in part: the minimum is below it. -/
theorem singular_muito_grave_vs_media_grave :
    (frame .muitoGrave .singular).1 < (frame .grave .media).1 ∧
    (frame .grave .media).1 < (frame .muitoGrave .singular).2 := by
  decide

/-- Forfeiture is excluded exactly for 1 a), 3 f), 3 g) and 3 i). -/
theorem accessory_excluded_iff (i : Infraction) :
    accessoryAllowed i = false ↔ i = .l1a ∨ i = .m3f ∨ i = .m3g ∨ i = .m3i := by
  cases i <;> decide

/-- The only leve infraction cannot attract forfeiture. -/
theorem leve_no_forfeiture (i : Infraction) (h : i.gravity = .leve) : ¬ mayOrderForfeiture i := by
  cases i <;> simp_all [Infraction.gravity, mayOrderForfeiture, accessoryAllowed]

/-- All grave infractions may attract forfeiture. -/
theorem grave_forfeiture (i : Infraction) (h : i.gravity = .grave) : mayOrderForfeiture i := by
  cases i <;> simp_all [Infraction.gravity, mayOrderForfeiture, accessoryAllowed]

/-- Art. 51 n.º 1: the date 11 June 2018 is before, 12 June 2018 is within. -/
theorem art6n1_cliff :
    ¬ art6n1Applies ⟨2018, 6, 11⟩ ∧ art6n1Applies ⟨2018, 6, 12⟩ := by
  decide

/-- Art. 51 n.º 2: equipment placed on 13 June 2017 is covered, on 14 June 2017 it is not. -/
theorem transitional_cliff :
    mayBeMadeAvailable True ⟨2017, 6, 13⟩ ∧ ¬ mayBeMadeAvailable True ⟨2017, 6, 14⟩ := by
  unfold mayBeMadeAvailable
  exact ⟨⟨trivial, by decide⟩, fun h => absurd h.2 (by decide)⟩

end Law.Acts.DL_57_2017.P002
