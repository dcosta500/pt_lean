import Law.Common

/-!
# Azores forest-resources regime (DLR 6/1998/A), batch 007

## Articles formalized
4 (licence, 30-day deadline, tacit approval), 8 (reincidence raises the minimum coima by one third),
9 (trees, shrubs, stool shoots: per-unit frame, negligence punished), 10 (recreation woods, parks, gardens: per-unit
frame, negligence punished), 11 (rare / public-interest specimens: frames of arts. 9-10 raised by one half),
12 (clearing / conversion of land: frame per are or fraction), 14 (charcoal), 15 (turf extraction),
16 (obstruction, even when licensed), 23 (60-day regulation deadline from publication).

## Modelling choices and readings
* Amounts are kept in escudos (`Nat`), as the DB text gives them ("5000$00"); no euro conversion is in the text.
* The fractional bounds (one third, one half) are checked by cross-multiplication, so no rounding is introduced:
  a coima `c` respects the lower bound iff `6c ≥ min · (rare ? 3 : 2) · (reinc ? 4 : 3)` and the upper bound iff
  `2c ≤ max · (rare ? 3 : 2)`.
* Art. 11 "previstas nos artigos anteriores" is read as the frames of arts. 9 and 10 (the only amounts before it in
  Secção II; art. 8 has none). Art. 8 raises only the minimum, applied after art. 11 (the order is irrelevant:
  both are multiplicative, `rare_reinc_min_doubles`).
* "Por unidade" / "por are ou fracção" multiply both bounds; the area is given in m² and rounded up to whole ares
  (1 are = 100 m²).
* Negligence: art. 7 (read from the DB) punishes negligence only "nos casos expressamente previstos"; arts. 9 n.º 2 and
  10 n.º 2 are the only such cases in this batch, so negligent conduct under arts. 12, 14, 15, 16 is not punishable
  (`negligencePunishable`). Art. 11 inherits the n.º 2 of the article whose frame it raises.
* Art. 4: the 30 days are counted as calendar days from the entry of the application (the text gives no other
  counting rule); with no express decision by then the licence is deemed granted exactly as requested.
* Art. 23: 60 days from publication; the publication date 1998-04-13 is the DR date shown in the DB header
  (DR n.º 86/1998, Série I-A), giving 1998-06-12. Calendar-day reading.

## Notes (not findings)
* Art. 9 covers any tree, shrub or stool shoot, while the scope in art. 2 n.º 1 a) is limited to trees or formations
  "que apresentem especial interesse"; art. 3 n.º 2 excludes traditional pasture-cleaning cuts of shrubs. The
  coima of art. 9 thus only bites within that scope; the scope conditions are a `Bool` input of the caller.
* The rare-specimen frame of art. 9 (7500-75000) and the ordinary frame of art. 10 (10000-100000) overlap; this is
  ordinary frame layering, not an inconsistency.
* Every frame stays non-empty under reincidence (`reinc_frames_nonempty`), the tightest being art. 14 (max = 5·min).

## Findings
None.

## Left out
Art. 4 n.º 1 competence (Secretaria Regional / Direcção Regional) is organisational; the licence is a `Bool` input.
-/

namespace Law.Acts.DLR_6_1998_A.P007

open Law

/-! ## Art. 4 — licence and tacit approval -/

/-- Source: DLR 6/1998/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). The DRRF must decide within 30 days of the entry of the application. -/
def licenceDecisionDays : Nat := 30

/-- Source: DLR 6/1998/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). Last day for the express decision (calendar days from entry). -/
def licenceDeadline (entry : Date) : Date := entry.addDays licenceDecisionDays

/-- Outcome of a licence application. -/
inductive LicenceStatus
  | granted      -- express grant
  | refused      -- express refusal
  | pending      -- deadline still running, no decision
  | tacitGrant   -- deemed granted "nos precisos termos em que foram requeridas"
  deriving DecidableEq, Repr

/-- Source: DLR 6/1998/A [corpo] art. 4 n.º 3 (vigor 1900-01-01). Without an express decision by the deadline the licence is deemed granted as requested. `decision = some true/false` is an express grant/refusal issued by the deadline. -/
def licenceStatus (entry today : Date) (decision : Option Bool) : LicenceStatus :=
  match decision with
  | some true => .granted
  | some false => .refused
  | none => if today ≤ licenceDeadline entry then .pending else .tacitGrant

/-- Source: DLR 6/1998/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). An action of art. 2 may be carried out only with a licence (express or tacit). -/
def actionAuthorised (entry today : Date) (decision : Option Bool) : Bool :=
  match licenceStatus entry today decision with
  | .granted | .tacitGrant => true
  | _ => false

/-- Silence never leaves the applicant without an answer once the deadline is past. -/
theorem silence_after_deadline_authorises (entry today : Date)
    (h : licenceDeadline entry < today) : actionAuthorised entry today none = true := by
  have : ¬ (today ≤ licenceDeadline entry) := by
    intro h2; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h2)
  simp [actionAuthorised, licenceStatus, this]

/-! ## Coima frames (escudos) -/

/-- A coima frame in escudos. -/
structure Frame where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 6/1998/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Cutting, uprooting, transplanting, destroying or damaging trees, shrubs or stool shoots: 5000$00 to 50000$00 per unit. -/
def frameArt9 : Frame := ⟨5000, 50000⟩

/-- Source: DLR 6/1998/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Same infractions in recreation woods, parks or gardens: 10000$00 to 100000$00 per unit. -/
def frameArt10 : Frame := ⟨10000, 100000⟩

/-- Source: DLR 6/1998/A [corpo] art. 12 (vigor 1900-01-01). Clearing uncultivated land or converting forest land: 20000$00 to 200000$00 per are or fraction. -/
def frameArt12 : Frame := ⟨20000, 200000⟩

/-- Source: DLR 6/1998/A [corpo] art. 14 (vigor 1900-01-01). Making charcoal on uncultivated or forest land: 10000$00 to 50000$00. -/
def frameArt14 : Frame := ⟨10000, 50000⟩

/-- Source: DLR 6/1998/A [corpo] art. 15 (vigor 1900-01-01). Extracting turf from uncultivated or forest land: 50000$00 to 500000$00. -/
def frameArt15 : Frame := ⟨50000, 500000⟩

/-- Source: DLR 6/1998/A [corpo] art. 16 (vigor 1900-01-01). Actions of the decree, even licensed, that obstruct public ways, streams, water lines or safety-relevant places: 50000$00 to 500000$00. -/
def frameArt16 : Frame := ⟨50000, 500000⟩

/-- The infractions of this batch. -/
inductive Infraction
  | trees         -- art. 9
  | parkTrees     -- art. 10
  | landClearing  -- art. 12
  | charcoal      -- art. 14
  | turf          -- art. 15
  | obstruction   -- art. 16
  deriving DecidableEq, Repr

/-- Source: DLR 6/1998/A [corpo] art. 12 (vigor 1900-01-01). Ares or fraction: area in m² rounded up to whole ares. -/
def aresOrFraction (m2 : Nat) : Nat := (m2 + 99) / 100

/-- Base frame of each infraction, before multiplying by units/ares. -/
def baseFrame : Infraction → Frame
  | .trees => frameArt9
  | .parkTrees => frameArt10
  | .landClearing => frameArt12
  | .charcoal => frameArt14
  | .turf => frameArt15
  | .obstruction => frameArt16

/-- Source: DLR 6/1998/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Multiplier: units for arts. 9-10, ares or fraction for art. 12 (m² input), 1 otherwise. -/
def multiplier (i : Infraction) (units m2 : Nat) : Nat :=
  match i with
  | .trees | .parkTrees => units
  | .landClearing => aresOrFraction m2
  | _ => 1

/-- Source: DLR 6/1998/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Rare or public-interest specimens raise min and max by one half; only the frames of arts. 9 and 10 ("artigos anteriores"). -/
def rareApplies (i : Infraction) (rare : Bool) : Bool :=
  rare && (i == .trees || i == .parkTrees)

/-- Source: DLR 6/1998/A [corpo] art. 8 (vigor 1900-01-01). Reincidence raises the minimum by one third. Combined with art. 11: `c` is admissible iff `6c ≥ min·(rare?3:2)·(reinc?4:3)` and `2c ≤ max·(rare?3:2)` (bounds already multiplied by units/ares). -/
def coimaAdmissible (i : Infraction) (units m2 : Nat) (rare reinc : Bool) (c : Nat) : Bool :=
  let f := baseFrame i
  let k := multiplier i units m2
  let r := if rareApplies i rare then 3 else 2
  let s := if reinc then 4 else 3
  6 * c ≥ f.min * k * r * s && 2 * c ≤ f.max * k * r

/-- Source: DLR 6/1998/A [corpo] art. 9 n.º 2 (vigor 1900-01-01). Negligence is punished for arts. 9 and 10 (n.º 2 of each); under art. 7 it is not punishable for the other infractions of this batch. -/
def negligencePunishable : Infraction → Bool
  | .trees | .parkTrees => true
  | _ => false

/-- Source: DLR 6/1998/A [corpo] art. 10 n.º 2 (vigor 1900-01-01). Whether a conduct of the given infraction is punishable at all (intent always; negligence only where expressly provided). -/
def punishable (i : Infraction) (negligent : Bool) : Bool :=
  !negligent || negligencePunishable i

/-! ## Theorems -/

/-- With one unit and no aggravation, `c` is admissible exactly within the printed frame. -/
theorem plain_frame (i : Infraction) (c : Nat) (hi : i ≠ .landClearing) :
    coimaAdmissible i 1 0 false false c = true ↔ (baseFrame i).min ≤ c ∧ c ≤ (baseFrame i).max := by
  cases i <;> simp_all [coimaAdmissible, baseFrame, multiplier, rareApplies, frameArt9, frameArt10,
    frameArt14, frameArt15, frameArt16] <;> omega

/-- Arts. 8 + 11 together: the minimum for a rare specimen by a reincident is exactly double the base minimum. -/
theorem rare_reinc_min_doubles (c units : Nat) :
    (6 * c ≥ frameArt9.min * units * 3 * 4) ↔ c ≥ 2 * (frameArt9.min * units) := by
  simp [frameArt9]; omega

/-- Under reincidence (and with or without art. 11) every frame of the batch stays non-empty: the raised minimum never exceeds the maximum. -/
theorem reinc_frames_nonempty (i : Infraction) (units m2 : Nat) (rare : Bool) :
    ∃ c, coimaAdmissible i units m2 rare true c = true := by
  refine ⟨(baseFrame i).max * multiplier i units m2 *
      (if rareApplies i rare then 3 else 2) / 2, ?_⟩
  cases i <;> cases rare <;>
    simp [coimaAdmissible, baseFrame, rareApplies, frameArt9, frameArt10, frameArt12,
      frameArt14, frameArt15, frameArt16] <;> omega

/-- Art. 10 frame (parks) is exactly twice the art. 9 frame, at both ends. -/
theorem park_double_ordinary : frameArt10.min = 2 * frameArt9.min ∧ frameArt10.max = 2 * frameArt9.max := by
  decide

/-- Art. 12 charges per started are: 1 m² over a whole number of ares adds a full are of minimum. -/
theorem are_fraction_cliff (n : Nat) : aresOrFraction (100 * n + 1) = n + 1 := by
  unfold aresOrFraction; omega

/-- Obstruction (art. 16) is punishable even with a licence, but negligent obstruction is not (art. 7). -/
theorem negligent_obstruction_not_punishable : punishable .obstruction true = false := by decide

/-! ## Art. 23 — regulation deadline -/

/-- Source: DLR 6/1998/A [corpo] art. 23 (vigor 1900-01-01). Publication date of the decree (DR n.º 86/1998, Série I-A, 1998-04-13, as in the DB header). -/
def publication : Date := ⟨1998, 4, 13⟩

/-- Source: DLR 6/1998/A [corpo] art. 23 (vigor 1900-01-01). The Regional Government must regulate within 60 days of publication. -/
def regulationDeadline : Date := publication.addDays 60

theorem regulationDeadline_value : regulationDeadline = ⟨1998, 6, 12⟩ := by decide +kernel

end Law.Acts.DLR_6_1998_A.P007
