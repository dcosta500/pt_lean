import Law.Common
import Law.Coimas.Frames

/-!
# DL 181/2015, batch 007: resin extraction from pine trees (resinagem)

## Articles formalized
* art. 3 n.º 1 f)–g), n.º 2 (definitions): the four-year window of "resinagem à morte"; baldios equated to operators.
* art. 4 (execution requirements): the per-tree requirements of n.º 1 (all modalities), n.º 2 (à vida), n.º 3 (à
  morte), n.º 5 (declining trees), and the n.º 4 tolerance at parcel level (two readings).
* art. 8 (circulation of resin): declaration must accompany circulation/holding; transmission of the declaration and of
  the earlier copies until export or first transformation; three-year retention by the receiver.
* art. 9 (operator register): who must register, registration before the first activity, 30-day notice of changes.
* art. 13 (contraordenações): the seven frames, the n.º 2 tolerance exemption, the n.º 3 tenfold rule for legal persons
  with the 44 000 € maximum for b) and d), n.º 4 negligence halving, n.º 5 attempt (special attenuation).
* art. 14 (accessory sanctions): available only for 13 n.º 1 b) and d); 60 days – 1 year, 2 years for those convicted
  under this DL less than three years before; 5-day communication by ICNF of sanction d).
* art. 16 (destination of coimas): 60 % / 25 % / 15 %, exact.
* art. 19 (entry into force): 30 days after publication (2015-08-28), arts. 6–9 effective from 2016-01-01.

## Modelling choices and readings
* Lengths are in millimetres (`Nat`): 1 cm = 10 mm, 63 cm = 630, 78,50 cm = 785, 2 m = 2000.
* Money in cents (`Nat`, as in `Law.Coimas`). All frame limits are even, so negligence halving is exact.
* Art. 4 n.º 2 b) and n.ºs 2 e)/3: `fiadas` is the number of fiadas explored on the tree; the presa requirement only
  bites when there are at least two. n.º 3 forbids "exploração simultânea de várias fiadas" with presas < 8 cm.
* Art. 4 n.º 2 c): "primeiro, segundo e terceiro anos" / "a partir do quarto ano" by exploration year (1-based).
* Art. 4 n.º 4 tolerance "até 10 % superior ou inferior aos limites previstos, relativamente ao número total de pinheiros
  em resinagem na mesma parcela": reading B (primary) = at most 10 % of the trees of the parcel breach the toleranced
  limits (n.º 1 b), n.º 2, n.º 3); reading A = each measured value may deviate up to 10 % of the limit. They differ
  in both directions (`tolerance_readings_differ`). The exemption of art. 13 n.º 2 is modelled with reading B.
* Art. 13 n.º 3: the tenfold rule applies to both limits; for b) and d) only the maximum is replaced by 44 000 €
  (the minimum is still tenfold, 10 000 €). n.º 4 halves both limits, applied after n.º 3.
* Art. 13 e)–g) punish breaches of arts. 6–9, which only produce effects from 2016-01-01 (art. 19 n.º 2), so those
  offences are modelled as unavailable before that date (`offenceAvailable`).
* Art. 3 f): "período dos quatro anos que antecede o corte" — extraction on day `e` with cut on day `c` is allowed iff
  `e ≤ c` and `c` is no later than the same calendar day four years after `e`.
* Day periods (art. 9 n.º 4, art. 14 n.º 3, art. 19 n.º 1) are counted as consecutive calendar days (`Date.addDays`);
  the DL states no counting rule. Year periods add to the calendar year (29 February maps to an invalid date, harmless
  under the lexicographic order).
* Art. 9 n.º 2 "previamente à primeira atividade": registration on or before the day of the first activity.
* Judgment inputs (art. 4 n.º 5 compatibility with pest control, art. 14 n.º 1 b) owner contribution) are `Bool`s.

## Findings
None.

## Notes (not findings)
* Art. 4 n.º 2 a)/b) give the perimeters "correspondente a diâmetro de 20 cm / 25 cm". 63 cm is slightly more than
  20π cm (62,83) and 78,50 cm slightly less than 25π (78,54): a tree of exactly 20 cm diameter fails a), and one of
  exactly 25 cm is outside b)'s one-fiada band. The perimeter governs; harmless (`perimeter_vs_diameter`).
* Art. 13 n.º 3: for b) and d) the 44 000 € cap is above the tenfold maximum (37 000 €), so the "exceto" raises the
  legal-person maximum rather than capping it (`legal_bd_max_raised`); it stays within RGCO art. 17 n.º 2.
  All frames, also when halved for negligence, lie within the RGCO maxima (`frames_within_rgco`).
* Art. 13 n.º 2 exempts a) and b) wholesale "dentro do limiar de tolerância", but a) also covers art. 4 n.º 1 a)
  (riscagem) and b) covers n.º 5, to which the n.º 4 tolerance does not apply; those breaches stay punishable.
* Art. 13 n.º 1 a)/b) together cover every requirement of art. 4 except n.º 4 (the tolerance itself).
* Art. 3 n.º 1 a)–e), h) are plain definitions used in the vocabulary of art. 4; art. 8 n.º 1/2 and art. 9 n.ºs 3, 5
  carry no decidable condition beyond what is modelled as `Bool` inputs.
* Art. 13 n.º 6 (RGCO subsidiary) is a reference only.
-/

namespace Law.Acts.DL_181_2015.P007

open Law Law.Coimas

/-! ## Art. 3 — definitions -/

/-- Source: DL 181/2015 [corpo] art. 3 n.º 1 f) (vigor 1900-01-01). "Resinagem à vida" / "à morte". -/
inductive Modality | vida | morte
  deriving DecidableEq, Repr

/-- Source: DL 181/2015 [corpo] art. 3 n.º 1 f) (vigor 1900-01-01). Length of the à-morte window in years. -/
def morteWindowYears : Nat := 4

/-- Source: DL 181/2015 [corpo] art. 3 n.º 1 f) (vigor 1900-01-01). Extraction on `e` falls within "o período dos quatro
anos que antecede o corte" of the tree cut on `cut`. À vida (g) has "sem qualquer limitação temporal". -/
def timingOk : Modality → (e : Date) → (cut : Option Date) → Bool
  | .vida, _, _ => true
  | .morte, _, none => false
  | .morte, e, some c => decide (e ≤ c) && decide (c ≤ { e with y := e.y + morteWindowYears })

/-- Source: DL 181/2015 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Kinds of person; baldios act through their organs. -/
inductive Entity | singular | coletiva | baldio
  deriving DecidableEq, Repr

/-- Source: DL 181/2015 [corpo] art. 3 n.º 1 c) (vigor 1900-01-01). Operator: anyone carrying out resin extraction,
import, export, transport, storage, first transformation or placing on the market; n.º 2 equates baldios to operators. -/
def isOperator (e : Entity) (doesResinActivity : Bool) : Bool :=
  doesResinActivity || e == .baldio

/-! ## Art. 4 — execution requirements (per tree) -/

/-- One pine tree under resinagem, lengths in mm. -/
structure Tree where
  modality : Modality
  riscagemPrior : Bool          -- n.º 1 a)
  depthMm : Nat                 -- n.º 1 b)
  equipmentCollected : Bool     -- n.º 1 c)
  perimeterMm : Nat             -- over the bark at 1,30 m
  fiadas : Nat                  -- number of fiadas explored
  explorationYear : Nat         -- 1-based year of exploration
  widthMm : Nat                 -- width of the ferida
  startHeightMm : Nat           -- height of the first ferida above the base
  topHeightMm : Nat             -- height reached by the fiada
  presaMm : Nat                 -- minimum distance between fiadas
  declining : Bool              -- n.º 5 symptoms of decline
  compatibleWithControl : Bool  -- n.º 5 judgment input
  deriving Repr

/-- Source: DL 181/2015 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Prior marking of fiadas by riscagem. -/
def okN1a (t : Tree) : Bool := t.riscagemPrior

/-- Source: DL 181/2015 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). Ferida depth ≤ 1 cm. -/
def okN1b (t : Tree) : Bool := t.depthMm ≤ 10

/-- Source: DL 181/2015 [corpo] art. 4 n.º 1 c) (vigor 1900-01-01). Equipment and material collected after use. -/
def okN1c (t : Tree) : Bool := t.equipmentCollected

/-- Source: DL 181/2015 [corpo] art. 4 n.º 2 c) (vigor 1900-01-01). Maximum ferida width: 12 cm in years 1–3, 11 cm
from year 4. -/
def maxWidthMm (year : Nat) : Nat := if year ≤ 3 then 120 else 110

/-- Source: DL 181/2015 [corpo] art. 4 n.º 2 (vigor 1900-01-01). À-vida requirements a)–e): perimeter ≥ 63 cm; one
fiada only up to 78,50 cm; width; start ≤ 20 cm and top ≤ 2 m; presas ≥ 10 cm. Vacuous for à morte. -/
def okN2 (t : Tree) : Bool :=
  match t.modality with
  | .morte => true
  | .vida =>
      decide (630 ≤ t.perimeterMm)
      && (decide (t.perimeterMm ≤ 785) → decide (t.fiadas ≤ 1))
      && decide (t.widthMm ≤ maxWidthMm t.explorationYear)
      && decide (t.startHeightMm ≤ 200) && decide (t.topHeightMm ≤ 2000)
      && (decide (2 ≤ t.fiadas) → decide (100 ≤ t.presaMm))

/-- Source: DL 181/2015 [corpo] art. 4 n.º 3 (vigor 1900-01-01). À morte: no simultaneous fiadas with presas < 8 cm. -/
def okN3 (t : Tree) : Bool :=
  match t.modality with
  | .vida => true
  | .morte => decide (2 ≤ t.fiadas) → decide (80 ≤ t.presaMm)

/-- Source: DL 181/2015 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Declining trees only if compatible with control. -/
def okN5 (t : Tree) : Bool := !t.declining || t.compatibleWithControl

/-- Source: DL 181/2015 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The limits to which the tolerance applies
(n.º 1 b), n.ºs 2 and 3). -/
def okToleranced (t : Tree) : Bool := okN1b t && okN2 t && okN3 t

/-- Source: DL 181/2015 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Reading B: the parcel is within tolerance if at most
10 % of its trees breach a toleranced limit. -/
def withinToleranceB (parcel : List Tree) : Bool :=
  decide (10 * (parcel.filter (fun t => !okToleranced t)).length ≤ parcel.length)

/-- Source: DL 181/2015 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Reading A for one maximum limit: value up to 10 % above
the limit is tolerated. -/
def tolMaxA (limit v : Nat) : Bool := decide (10 * v ≤ 11 * limit)

/-- Source: DL 181/2015 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Reading B for one maximum limit on a parcel of
depths. -/
def tolMaxB (limit : Nat) (vs : List Nat) : Bool :=
  decide (10 * (vs.filter (fun v => !decide (v ≤ limit))).length ≤ vs.length)

/-- The two readings of the n.º 4 tolerance differ in both directions on the 1 cm (10 mm) depth limit: ten trees cut
11 mm deep are tolerated under A only; nine trees at 10 mm plus one at 50 mm are tolerated under B only. -/
theorem tolerance_readings_differ :
    ((List.replicate 10 11).all (fun v => tolMaxA 10 v) = true ∧ tolMaxB 10 (List.replicate 10 11) = false) ∧
    ((50 :: List.replicate 9 10).all (fun v => tolMaxA 10 v) = false ∧ tolMaxB 10 (50 :: List.replicate 9 10) = true) := by
  decide

/-- Perimeter thresholds vs. the stated diameters, with 3,1415 < π < 3,1416 (lengths in 1/10000 mm):
20 cm × π < 63 cm, and 25 cm × π > 78,50 cm. -/
theorem perimeter_vs_diameter :
    200 * 31416 < 630 * 10000 ∧ 785 * 10000 < 250 * 31415 := by decide

/-- À vida: a tree below 63 cm of perimeter can never be lawfully resinated, whatever else holds. -/
theorem vida_thin_tree_fails (t : Tree) (hv : t.modality = .vida) (hp : t.perimeterMm < 630) :
    okN2 t = false := by
  unfold okN2; rw [hv]; simp; omega

/-- À vida, a tree of at most 78,50 cm with two fiadas fails n.º 2 b) even with ample presas. -/
theorem vida_two_fiadas_thin (t : Tree) (hv : t.modality = .vida) (hp : t.perimeterMm ≤ 785)
    (hf : 2 ≤ t.fiadas) : okN2 t = false := by
  unfold okN2; rw [hv]; simp; omega

/-- The presa minimum is stricter à vida (10 cm) than à morte (8 cm): presas of 8–9,9 cm satisfy n.º 3 but would
breach n.º 2 e). -/
theorem presa_gap (t : Tree) (hf : 2 ≤ t.fiadas) (hp : 80 ≤ t.presaMm) (hp' : t.presaMm < 100) :
    okN3 { t with modality := .morte } = true ∧ okN2 { t with modality := .vida } = false := by
  constructor
  · simp [okN3]; omega
  · simp [okN2]; omega

/-! ## Art. 8 — circulation of resin -/

/-- Source: DL 181/2015 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Circulation or holding of pine resin requires the
declaração de resina to accompany it. -/
def holdingDocumented (hasDeclaration : Bool) : Bool := hasDeclaration

/-- Source: DL 181/2015 [corpo] art. 8 n.º 2 (vigor 1900-01-01). On transfer within the circuit (until export or entry
into first industrial transformation) the operator hands over a copy of the declaration and copies of the earlier
transmission declarations. -/
def transferCompliant (circuitEnded handsDeclaration handsEarlierCopies : Bool) : Bool :=
  circuitEnded || (handsDeclaration && handsEarlierCopies)

/-- Source: DL 181/2015 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Receivers that transport, store, transform or export
must keep the declarations for three years from reception. -/
def retentionEnd (reception : Date) : Date := { reception with y := reception.y + 3 }

/-- Source: DL 181/2015 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Reception compliance: declarations required on
reception, and not discarded before the end of the retention period (`none` = still kept). -/
def receiverCompliant (receiverActivity requiredAll : Bool) (reception : Date) (discarded : Option Date) : Bool :=
  !receiverActivity ||
    (requiredAll && match discarded with
      | none => true
      | some d => decide (retentionEnd reception ≤ d))

/-! ## Art. 9 — operator register -/

/-- Source: DL 181/2015 [corpo] art. 9 n.ºs 1–2 (vigor 1900-01-01). Operators carrying out activities subject to prior
communication under art. 6 must register via SiResin on or before their first such activity; the registration then
stays valid until cancelled. `registered = none` means no registration. -/
def registrationOk (subjectToArt6 : Bool) (firstActivity : Date) (registered : Option Date) : Bool :=
  !subjectToArt6 || match registered with
    | none => false
    | some r => decide (r ≤ firstActivity)

/-- Source: DL 181/2015 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Changes to the registered data are notified to ICNF
within 30 days of their occurrence. -/
def changeNoticeDeadline (change : Date) : Date := change.addDays 30

/-! ## Art. 19 — entry into force -/

/-- Source: DL 181/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Publication date (DR n.º 168/2015, 2015-08-28) and
entry into force 30 days after it. -/
def publication : Date := ⟨2015, 8, 28⟩

/-- Source: DL 181/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 181/2015 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Arts. 6–9 produce effects from 2016-01-01. -/
def arts6to9Effective : Date := ⟨2016, 1, 1⟩

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 9, 27⟩ := by decide +kernel

theorem arts6to9_after_entry : entryIntoForce < arts6to9Effective := by decide +kernel

/-! ## Art. 13 — contraordenações -/

/-- Source: DL 181/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The alíneas a)–g). -/
inductive Offence | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 181/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Which tree requirements each of a)–c) punishes:
a) art. 4 n.º 1 a) and n.º 3; b) n.º 1 b), n.ºs 2 and 5; c) n.º 1 c). -/
def treeOffences (t : Tree) : List Offence :=
  (if !okN1a t || !okN3 t then [.a] else []) ++
  (if !okN1b t || !okN2 t || !okN5 t then [.b] else []) ++
  (if !okN1c t then [.c] else [])

/-- Source: DL 181/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Natural-person frame (min, max) in cents. -/
def baseFrame : Offence → Nat × Nat
  | .a => (5000, 50000)
  | .b => (100000, 370000)
  | .c => (25000, 250000)
  | .d => (100000, 370000)
  | .e => (25000, 250000)
  | .f => (25000, 250000)
  | .g => (5000, 50000)

/-- Source: DL 181/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Offences e)–g) punish arts. 6–9, effective only
from 2016-01-01 (art. 19 n.º 2); a)–d) from entry into force. -/
def offenceAvailable (o : Offence) (day : Date) : Bool :=
  match o with
  | .e | .f | .g => decide (arts6to9Effective ≤ day)
  | _ => decide (entryIntoForce ≤ day)

/-- Source: DL 181/2015 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Legal persons: both limits tenfold, except that for
b) and d) the maximum is 44 000 €. -/
def legalFrame (o : Offence) : Nat × Nat :=
  let (lo, hi) := baseFrame o
  (10 * lo, if o = .b ∨ o = .d then 4400000 else 10 * hi)

/-- Source: DL 181/2015 [corpo] art. 13 n.ºs 3–4 (vigor 1900-01-01). Applicable frame by person and negligence
(negligence halves both limits). -/
def frame (o : Offence) (legalPerson negligent : Bool) : Nat × Nat :=
  let (lo, hi) := if legalPerson then legalFrame o else baseFrame o
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: DL 181/2015 [corpo] art. 13 n.º 2 (vigor 1900-01-01). a) and b) breaches within the art. 4 n.º 4
tolerance (reading B) are not punishable, provided they arise only from toleranced limits. -/
def exemptByTolerance (o : Offence) (parcel : List Tree) (t : Tree) : Bool :=
  match o with
  | .a => withinToleranceB parcel && okN1a t
  | .b => withinToleranceB parcel && okN5 t
  | _ => false

/-- Source: DL 181/2015 [corpo] art. 13 n.ºs 1, 3–5 (vigor 1900-01-01). Is coima `c` admissible? Attempt is punished
with the consummated frame specially attenuated (RGCO art. 18 n.º 3 via `attenAllows`). -/
def coimaAdmissible (o : Offence) (legalPerson negligent attempt : Bool) (c : Nat) : Prop :=
  let (lo, hi) := frame o legalPerson negligent
  if attempt then attenAllows lo hi c else lo ≤ c ∧ c ≤ hi

/-- Every frame is non-empty, and halving is exact (all limits even). -/
theorem frames_coherent : ∀ o : Offence, ∀ lp n : Bool,
    (frame o lp n).1 ≤ (frame o lp n).2 ∧ (frame o lp false).1 % 2 = 0 ∧ (frame o lp false).2 % 2 = 0 := by
  intro o; cases o <;> decide

/-- For b) and d) the 44 000 € legal-person maximum exceeds the tenfold maximum (37 000 €). -/
theorem legal_bd_max_raised : ∀ o, o = Offence.b ∨ o = Offence.d →
    10 * (baseFrame o).2 < (legalFrame o).2 := by
  intro o h; rcases h with rfl | rfl <;> decide

/-- All frames lie within the RGCO art. 17 maxima (natural / legal, and the negligence maxima). -/
theorem frames_within_rgco : ∀ o : Offence,
    (frame o false false).2 ≤ rgcoMaxNat ∧ (frame o true false).2 ≤ rgcoMaxLeg ∧
    (frame o false true).2 ≤ rgcoNegMaxNat ∧ (frame o true true).2 ≤ rgcoNegMaxLeg := by
  intro o; cases o <;> decide

/-- Toleranced breaches on a compliant parcel are exempt, but a missing riscagem is never exempt. -/
theorem riscagem_never_exempt (parcel : List Tree) (t : Tree) (h : okN1a t = false) :
    exemptByTolerance .a parcel t = false := by
  simp [exemptByTolerance, h]

/-! ## Art. 14 — accessory sanctions -/

/-- Source: DL 181/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Accessory sanctions only for 13 n.º 1 b) and d). -/
def accessoryAvailable (o : Offence) : Bool := o == .b || o == .d

/-- Source: DL 181/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Accessory sanctions a)–e). -/
inductive Accessory | lossInstruments | lossProceeds | interdiction | subsidyPrivation | authSuspension
  deriving DecidableEq, Repr

/-- Source: DL 181/2015 [corpo] art. 14 n.º 1 b) (vigor 1900-01-01). Loss of proceeds, unless the owners in nothing
contributed to the offence. -/
def lossOfProceedsAllowed (ownersContributed : Bool) : Bool := ownersContributed

/-- Source: DL 181/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Recidivism: earlier conviction under this DL less than
three years before the new one. -/
def recidivist (prior : Option Date) (now : Date) : Bool :=
  match prior with
  | none => false
  | some p => decide (now < { p with y := p.y + 3 })

/-- Source: DL 181/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Sanctions c), d), e) last at least 60 days and at
most one year (two years for recidivists); a), b) have no duration. -/
def durationOk (s : Accessory) (rec : Bool) (start stop : Date) : Bool :=
  match s with
  | .lossInstruments | .lossProceeds => true
  | _ => decide (start.addDays 60 ≤ stop) && decide (stop ≤ { start with y := start.y + (if rec then 2 else 1) })

/-- Source: DL 181/2015 [corpo] art. 14 n.º 3 (vigor 1900-01-01). ICNF communicates sanction d) to the funding entities
within five days of the decision becoming final. -/
def communicationDeadline (final : Date) : Date := final.addDays 5

/-! ## Art. 16 — destination of coimas -/

/-- Source: DL 181/2015 [corpo] art. 16 (vigor 1900-01-01). Shares (State, ICNF, entity that drew up the auto) of a coima
of `x` cents, exact in units of 1/100 cent. -/
def split (x : Nat) : Nat × Nat × Nat := (60 * x, 25 * x, 15 * x)

theorem split_total (x : Nat) : (split x).1 + (split x).2.1 + (split x).2.2 = 100 * x := by
  simp [split]; omega

end Law.Acts.DL_181_2015.P007
