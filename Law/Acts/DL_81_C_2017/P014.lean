import Law.Common
import Law.Coimas.Frames

/-!
# DL 81-C/2017, anexo II (regime jurídico dos intermediários de crédito), part 14: arts. 74, 75, 77

## Articles formalized
* **Art. 74** (vigor 1900-01-01): coima frames for the offences of the entities that use credit intermediaries
  (alíneas a) to p)): € 1 000 to € 500 000 for "pessoas singulares", € 3 000 to € 1 500 000 for "pessoas coletivas"
  ("respetivamente").
* **Art. 75** (vigor 1900-01-01): accessory sanctions for the offences of art. 74 and their duration bounds.
* **Art. 77** (vigor 1900-01-01): attempt and negligence are always punishable.

## Modelling choices and readings
* Money in whole cents (`Nat`). Which alínea of art. 74 a conduct falls under does not change the frame, so the
  conduct is an input of type `Art74Conduct` (16 letters, p) being the residual clause) and the frame depends only on
  the kind of agent.
* Art. 77 n.º 1: "especialmente atenuada" is not defined in this title. Art. 79 sends what is not provided for to the
  RGICSF regime, which in turn applies the RGCO; the special attenuation used is RGCO art. 18 n.º 3 (both limits
  halved), reused as `Law.Coimas.attenAllows`. This dependence is a reading.
* Art. 77 n.º 2: negligence halves the maximum only; the minimum is unchanged. Halving is expressed as `2c ≤ max` so
  no rounding is invented. A negligent attempt (unusual, since attempt normally requires intent) is modelled by
  applying both rules (`lo ≤ 2c ∧ 4c ≤ hi`); this is a reading.
* Art. 76 (raising of the maximum to double the benefit) belongs to another batch and is not applied here.
* Art. 75: all sanctions are optional ("podem"); whether gravity and guilt justify one is a `Bool` input. They are
  applied only "conjuntamente com a coima". Durations in months: alínea c) 6 to 36 months and only when the
  defendant is a natural person; alínea d) 12 to 120 months.
  Art. 75 n.º 2 (form and place of publication, "o que ... se afigure mais adequado") is a judgment and is not modelled,
  except that publication is at the infractor's expense (`publicationAtInfractorExpense`).

## Findings
None.

## Left out
The content of each duty referred to in art. 74 a) to p) (they live in other articles), art. 76.
-/

namespace Law.Acts.DL_81_C_2017.P014

/-! ## Art. 74 -/

/-- Kind of agent. -/
inductive Agent | singular | coletiva
  deriving DecidableEq, Repr

/-- The alíneas of art. 74; p) is the residual clause (other duties of the regime or of Banco de Portugal regulations). -/
inductive Art74Conduct | alA | alB | alC | alD | alE | alF | alG | alH | alI | alJ | alK | alL | alM | alN | alO | alP
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 74 (vigor 1900-01-01). Frame for any conduct of alíneas a) to p): € 1 000 to € 500 000 (pessoa singular), € 3 000 to € 1 500 000 (pessoa coletiva). -/
def art74Frame (_ : Art74Conduct) : Agent → Frame
  | .singular => ⟨100000, 50000000⟩
  | .coletiva => ⟨300000, 150000000⟩

/-- Intent or negligence. -/
inductive Culpa | dolo | negligencia
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 77 n.ºs 1-2 (vigor 1900-01-01). A concrete coima `c` (cents) is admissible for an art. 74 offence: attempt is punished with the consummated frame specially attenuated (both limits halved, RGCO art. 18 n.º 3 via art. 79); negligence halves the maximum only. -/
def admissible (conduct : Art74Conduct) (agent : Agent) (culpa : Culpa) (attempted : Bool) (c : Nat) : Prop :=
  let f := art74Frame conduct agent
  match culpa, attempted with
  | .dolo, false => f.lo ≤ c ∧ c ≤ f.hi
  | .negligencia, false => f.lo ≤ c ∧ 2 * c ≤ f.hi
  | .dolo, true => Law.Coimas.attenAllows f.lo f.hi c
  | .negligencia, true => f.lo ≤ 2 * c ∧ 4 * c ≤ f.hi

instance (k : Art74Conduct) (a : Agent) (u : Culpa) (t : Bool) (c : Nat) : Decidable (admissible k a u t c) := by
  unfold admissible; cases u <;> cases t <;> simp only [Law.Coimas.attenAllows] <;> infer_instance

/-- The legal-person frame is exactly three times the natural-person frame, at both ends. -/
theorem coletiva_triple (k : Art74Conduct) :
    (art74Frame k .coletiva).lo = 3 * (art74Frame k .singular).lo ∧
    (art74Frame k .coletiva).hi = 3 * (art74Frame k .singular).hi := by
  cases k <;> decide

/-- Every combination of agent, culpa and attempt leaves a non-empty frame: its own minimum (halved under attempt) is admissible. -/
theorem frames_nonempty (k : Art74Conduct) (a : Agent) (u : Culpa) (t : Bool) :
    admissible k a u t (if t then (art74Frame k a).lo / 2 else (art74Frame k a).lo) := by
  cases k <;> cases a <;> cases u <;> cases t <;> decide

/-- A negligent legal person can receive more (up to € 750 000) than any intentional natural person (at most € 500 000). -/
theorem neg_coletiva_exceeds_dolo_singular (k : Art74Conduct) :
    admissible k .coletiva .negligencia false 75000000 ∧ ¬ admissible k .singular .dolo false 75000000 := by
  cases k <;> decide

/-- Negligence never lowers the minimum: below € 1 000 / € 3 000 a consummated offence cannot be punished, intentional or not. -/
theorem neg_keeps_minimum (k : Art74Conduct) (a : Agent) (c : Nat) (h : c < (art74Frame k a).lo) :
    ¬ admissible k a .negligencia false c ∧ ¬ admissible k a .dolo false c := by
  unfold admissible; simp only; omega

/-! ## Art. 75 -/

/-- Accessory sanctions of art. 75 n.º 1; durations in months. -/
inductive Accessory
  | lossOfBenefit                 -- a)
  | lossOfObjects                 -- b)
  | inhibitionOfOffices (months : Nat) -- c)
  | votingSuspension (months : Nat)    -- d)
  | publication                   -- e)
  deriving DecidableEq, Repr

/-- Source: DL 81-C/2017 [anexo2] art. 75 n.º 1 (vigor 1900-01-01). An accessory sanction may be applied only together with a coima for an art. 74 offence, when gravity and guilt justify it; c) only to a natural person and for 6 months to 3 years; d) for 1 to 10 years. -/
def accessoryAllowed (agent : Agent) (coimaImposed justifiedByGravityAndGuilt : Bool) : Accessory → Bool
  | .lossOfBenefit => coimaImposed && justifiedByGravityAndGuilt
  | .lossOfObjects => coimaImposed && justifiedByGravityAndGuilt
  | .inhibitionOfOffices m =>
      coimaImposed && justifiedByGravityAndGuilt && agent == .singular && decide (6 ≤ m ∧ m ≤ 36)
  | .votingSuspension m => coimaImposed && justifiedByGravityAndGuilt && decide (12 ≤ m ∧ m ≤ 120)
  | .publication => coimaImposed && justifiedByGravityAndGuilt

/-- Source: DL 81-C/2017 [anexo2] art. 75 n.º 2 (vigor 1900-01-01). The publication of alínea e) is paid by the infractor (in full or by extract; the place is a judgment of adequacy). -/
def publicationAtInfractorExpense : Bool := true

/-- No accessory sanction stands alone: without a coima none is allowed. -/
theorem no_accessory_without_coima (a : Agent) (j : Bool) (s : Accessory) :
    accessoryAllowed a false j s = false := by
  cases s <;> simp [accessoryAllowed]

/-- The inhibition of alínea c) is never available against a legal person, whatever its length. -/
theorem inhibition_not_for_coletiva (j b : Bool) (m : Nat) :
    accessoryAllowed .coletiva b j (.inhibitionOfOffices m) = false := by
  simp [accessoryAllowed]

/-- The voting suspension of alínea d) can last up to 120 months, beyond the 36-month cap of alínea c). -/
theorem voting_outlasts_inhibition :
    accessoryAllowed .singular true true (.votingSuspension 120) = true ∧
    ∀ m, 36 < m → accessoryAllowed .singular true true (.inhibitionOfOffices m) = false := by
  refine ⟨by decide, fun m hm => ?_⟩
  simp [accessoryAllowed]; omega

end Law.Acts.DL_81_C_2017.P014
