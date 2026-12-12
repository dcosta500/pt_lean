import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes

/-!
# Código do Trabalho — issue of a portaria de condições de trabalho; coimas for breach of a collective instrument

## Articles formalized (`Lei 7/2009 [anexo]`)
* 518: who issues the portaria, the technical committee, the 60-day period for its preparatory studies and its
  extension, and the publication of the draft and opposition period brought in by n.º 6.
* 521: breach of an instrumento de regulamentação colectiva de trabalho (IRCT): grave when it concerns a generality of
  workers (n.º 1), leve for each worker affected (n.º 2), and the test that sets n.º 1 aside (n.º 3).

## Modelling choices and readings
* Days are day numbers (`Law.Date.toDays`). Art. 518 n.º 6 makes 516 n.º 4 applicable, and through it the Código do
  Procedimento Administrativo, so periods in days are counted by `Law.Prazos.cpaEnd` (start day excluded, Saturdays,
  Sundays and holidays skipped, end moved to a day the service is open). The calendar is a parameter.
* 518 n.º 5 gives no length for the extension and no limit: it is an input, in days. Whether the situation is
  "excepcional", whether appointing advisers is possible, whether an opposition is reasoned and whether the opponent may
  be affected are `Bool` inputs. The statute attaches no consequence to late studies; none is invented.
* 521: "generalidade de trabalhadores" is a `Bool` input: the law gives no number. Coima frames are those of
  `Law.Trabalho.Contraordenacoes.frameOf` (arts. 554 and 555), in half-UC, with the same culpa for all the workers.
  n.º 3 speaks of coimas applicable "ao empregador", so it does not operate for an offender who is not the employer.
* While n.º 1 is not set aside, the text does not say whether the grave and the leves are added. Both readings are
  given: `absorbed` (only the grave is punished) and `added` (grave plus one leve per worker).
* Sums of frames are the sums of the per-worker limits, as n.º 3 itself adds the minima. The effect of the single coima
  of art. 558 n.º 3 (at most twice the maximum) is studied separately (`leveCeilingWithCap`).

## Findings
* `ceiling_drops_at_threshold_iff`: n.º 3 compares only minima. When one more affected worker brings the sum of the leve
  minima up to the grave minimum, n.º 1 stops applying and the highest possible total coima can fall, even on the reading
  most favourable to the employer before that point. It falls in exactly 6 of the 12 cells (first instance: turnover from
  500 000 to 2 500 000 euros, dolo: 40 UC with two workers, 27 UC with three, `ceiling_drop_example`).
* `capped_leves_below_grave_max`, `capped_leves_below_grave_min_iff`: if the single coima of 558 n.º 3 also governs the
  leves of 521 n.º 2, then once n.º 1 is set aside the ceiling is always below the grave maximum, however many workers
  are affected, and in 4 cells it is below the grave *minimum* (turnover of 10 000 000 euros or more, dolo: at most 30 UC
  against a grave minimum of 55 UC).
* `added_range_drops`: on the `added` reading both limits fall, in every cell, when the threshold is crossed.
  `absorbed_floor_mono`: on the `absorbed` reading the lower limit never falls.

## Left out
* Admissibility of the portaria (517), its publication and entry into force (519), and the raised frames of a repeat
  offender (561 n.º 2); `n3Excludes` takes any list of minima, so raised or unequal ones can be supplied.
-/

namespace Law.Acts.Lei_7_2009.P006

open Law.Prazos Law.Trabalho.Contraordenacoes

/-! ## Art. 518 — portaria de condições de trabalho -/

/-- Source: Lei 7/2009 [anexo] art. 518 n.º 1 (vigor 1900-01-01). The portaria is issued by the minister responsible for
labour and the minister responsible for the sector of activity, both of them: "o ministro responsável pela área laboral e
o ministro responsável pelo sector de actividade". -/
def competentlyIssued (byLabourMinister bySectorMinister : Bool) : Bool :=
  byLabourMinister && bySectorMinister

/-- Advisers of one side (workers or employers) on the technical committee. -/
structure Advisers where
  /-- designating them is possible ("sempre que possível") -/
  possible : Bool
  /-- number set by the despacho that constitutes the committee -/
  setByDespacho : Nat
  /-- number designated by the representatives of that side -/
  designated : Nat

/-- A technical committee as set up. -/
structure Committee where
  /-- constituted by despacho of the minister responsible for labour -/
  byLabourDespacho : Bool
  /-- its members were designated by the ministers competent to issue the portaria -/
  membersByCompetentMinisters : Bool
  workers : Advisers
  employers : Advisers

/-- Source: Lei 7/2009 [anexo] art. 518 n.º 3 (vigor 1900-01-01). Where it is possible, a side's advisers are included, in
the number set by the constituting despacho; where it is not, their absence is no defect. -/
def Advisers.regular (a : Advisers) : Bool := !a.possible || a.designated == a.setByDespacho

/-- Source: Lei 7/2009 [anexo] art. 518 n.ºs 2 e 3 (vigor 1900-01-01). The committee is constituted by despacho of the
labour minister, its members are designated by the ministers competent for the portaria, and it includes, whenever
possible, advisers designated by the representatives of the workers and of the employers concerned. -/
def Committee.regular (c : Committee) : Bool :=
  c.byLabourDespacho && c.membersByCompetentMinisters && c.workers.regular && c.employers.regular

/-- An extension of the period for the studies. -/
structure Extension where
  byLabourMinister : Bool
  /-- "em situações excepcionais" (a judgment) -/
  exceptional : Bool
  /-- length in days; the statute sets no limit -/
  days : Nat

/-- Source: Lei 7/2009 [anexo] art. 518 n.ºs 4 e 5 (vigor 1900-01-01). The studies are due 60 days from the despacho that
constitutes the committee; only the labour minister, and only in exceptional situations, may extend that period. An
extension without those conditions adds nothing. -/
def studyDays : Option Extension → Nat
  | some e => if e.byLabourMinister && e.exceptional then 60 + e.days else 60
  | none => 60

/-- Source: Lei 7/2009 [anexo] art. 518 n.ºs 4 a 6 (vigor 1900-01-01). Last day for the preparatory studies: the period
runs from the day `despacho` of the constituting despacho, counted under the Código do Procedimento Administrativo. -/
def studyDeadline (C : Cal) (despacho : Nat) (e : Option Extension) : Nat :=
  cpaEnd C false despacho (studyDays e)

/-- Source: Lei 7/2009 [anexo] art. 518 n.º 4 (vigor 1900-01-01). The studies are delivered in time when delivered by the
last day of the period. -/
def studiesInTime (C : Cal) (despacho : Nat) (e : Option Extension) (delivered : Nat) : Prop :=
  delivered ≤ studyDeadline C despacho e

/-- An opposition to the draft portaria. Days are day numbers. -/
structure Opposition where
  /-- the opponent, a natural or legal person, may be affected by the portaria, even indirectly -/
  mayBeAffected : Bool
  reasoned : Bool
  inWriting : Bool
  filed : Nat

/-- Source: Lei 7/2009 [anexo] art. 518 n.º 6 (vigor 1900-01-01), applying 516.º n.ºs 2 a 4 to the portaria de condições
de trabalho. The draft is published in the Boletim do Trabalho e Emprego by order of the labour minister (516.º n.º 2);
any person who may be affected, even indirectly, may oppose it, with reasons and in writing, in the 10 days following the
publication on day `published` (516.º n.º 3), counted under the Código do Procedimento Administrativo (516.º n.º 4).
`draftPublished` says that the publication was so made; without it no opposition period has run. -/
def oppositionAdmissible (C : Cal) (draftPublished : Bool) (published : Nat) (o : Opposition) : Prop :=
  draftPublished = true ∧ o.mayBeAffected = true ∧ o.reasoned = true ∧ o.inWriting = true ∧
    published ≤ o.filed ∧ o.filed ≤ cpaEnd C false published 10

/-- The "60 dias" never end earlier than 82 calendar days after the despacho, whatever the holidays and with or without
an extension. -/
theorem studyDeadline_ge (C : Cal) (d : Nat) (e : Option Extension) : d + 82 ≤ studyDeadline C d e := by
  have h60 : 60 ≤ studyDays e := by
    unfold studyDays
    split
    · split <;> omega
    · omega
  have := cpa_weekend_floor C d (studyDays e) (by omega)
  unfold studyDeadline
  omega

/-! ## Art. 521 — breach of a collective instrument -/

/-- A breach of a provision of an IRCT. -/
structure Breach where
  /-- the provision breached concerns "uma generalidade de trabalhadores" (a judgment: no number is given) -/
  generality : Bool
  /-- number of workers in relation to whom the infraction occurs -/
  affected : Nat
  /-- the offender is the employer (n.º 3 speaks of coimas applicable "ao empregador") -/
  byEmployer : Bool

/-- Who the coima table is read for: `small` = agent of art. 555 (no workers at its service, or a natural person without
a profit-making activity), otherwise the turnover band of art. 554; and the degree of culpa. -/
structure Cell where
  small : Bool
  band : Band
  culpa : Culpa

/-- Coima frame of the cell for a given severity, in half-UC. -/
def Cell.frame (k : Cell) (g : Grav) : Frame := frameOf k.small g k.band k.culpa

/-- Source: Lei 7/2009 [anexo] art. 521 n.º 2 (vigor 1900-01-01). One contra-ordenação leve "por cada trabalhador em
relação ao qual se verifica a infracção": the frames, one per affected worker. -/
def leves (k : Cell) (b : Breach) : List Frame := List.replicate b.affected (k.frame .leve)

/-- Source: Lei 7/2009 [anexo] art. 521 n.º 3 (vigor 1900-01-01). The test that sets n.º 1 aside: "o somatório dos valores
mínimos seja igual ou superior ao quantitativo mínimo da coima aplicável de acordo com o n.º 1". -/
def n3Excludes (leveMinima : List Nat) (graveMinimum : Nat) : Bool := decide (graveMinimum ≤ leveMinima.sum)

/-- Source: Lei 7/2009 [anexo] art. 521 n.ºs 1 e 3 (vigor 1900-01-01). There is a contra-ordenação grave when the breach
concerns a generality of workers, unless the coimas applicable to the employer under n.º 2 have minima adding up to at
least the minimum of the grave. -/
def graveApplies (k : Cell) (b : Breach) : Bool :=
  b.generality && !(b.byEmployer && n3Excludes ((leves k b).map Frame.lo) (k.frame .grave).lo)

/-- Sum of the per-worker leve frames: lowest and highest total. -/
def levesTotal (k : Cell) (b : Breach) : Frame :=
  ⟨b.affected * (k.frame .leve).lo, b.affected * (k.frame .leve).hi⟩

/-- Source: Lei 7/2009 [anexo] art. 521 n.ºs 1 a 3 (vigor 1900-01-01). Total coima exposure, first reading: while the
grave applies it alone is punished; otherwise the leves are. -/
def absorbed (k : Cell) (b : Breach) : Frame :=
  if graveApplies k b then k.frame .grave else levesTotal k b

/-- Source: Lei 7/2009 [anexo] art. 521 n.ºs 1 a 3 (vigor 1900-01-01). Total coima exposure, second reading: n.º 3 sets
aside only n.º 1, so while the grave applies it is added to the leves. -/
def added (k : Cell) (b : Breach) : Frame :=
  if graveApplies k b then
    ⟨(k.frame .grave).lo + (levesTotal k b).lo, (k.frame .grave).hi + (levesTotal k b).hi⟩
  else levesTotal k b

/-- `levesTotal` is the sum of the frames listed by n.º 2. -/
theorem levesTotal_eq_sum (k : Cell) (b : Breach) :
    (levesTotal k b).lo = ((leves k b).map Frame.lo).sum ∧
    (levesTotal k b).hi = ((leves k b).map Frame.hi).sum := by
  simp [levesTotal, leves]

/-- A breach by the employer concerning a generality of workers, `n` of them affected. -/
def general (n : Nat) : Breach := ⟨true, n, true⟩

/-- Smallest number of affected workers for which n.º 3 sets the grave aside. -/
def threshold (k : Cell) : Nat :=
  ((k.frame .grave).lo + (k.frame .leve).lo - 1) / (k.frame .leve).lo

theorem leve_lo_pos (k : Cell) : 0 < (k.frame .leve).lo := by
  obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide

/-- For an employer, n.º 1 survives n.º 3 exactly below the threshold. -/
theorem grave_iff_below_threshold (k : Cell) (n : Nat) :
    graveApplies k (general n) = true ↔ n < threshold k := by
  have h := leve_lo_pos k
  have hsum := (levesTotal_eq_sum k (general n)).1
  have e : graveApplies k (general n) = true ↔ n * (k.frame .leve).lo < (k.frame .grave).lo := by
    unfold graveApplies n3Excludes
    rw [← hsum]
    simp [general, levesTotal]
  rw [e]
  unfold threshold
  rw [← Nat.succ_le_iff (m := n), Nat.le_div_iff_mul_le h, Nat.succ_mul]
  omega

/-- The threshold is between 3 and 6 workers in every cell: from the sixth affected worker on, the employer's breach is
never a contra-ordenação grave, however general it is, and with one or two workers n.º 3 never operates. -/
theorem threshold_bounds (k : Cell) : 3 ≤ threshold k ∧ threshold k ≤ 6 := by
  obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide

/-- **Finding**: n.º 3 looks only at minima, so the worker that brings the sum up to the grave minimum can lower the
highest total coima, even if before that worker only the grave was punished. This happens in exactly these cells. -/
theorem ceiling_drops_at_threshold_iff (k : Cell) :
    (absorbed k (general (threshold k))).hi < (absorbed k (general (threshold k - 1))).hi ↔
      (k.small = true ∧ k.culpa = .neg) ∨
      (k.small = false ∧ k.culpa = .dolo ∧ k.band ≠ .b0) ∨
      (k.small = false ∧ k.culpa = .neg ∧ k.band = .b4) := by
  obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide

/-- Turnover from 500 000 to 2 500 000 euros, dolo: with two affected workers the total may reach 40 UC, with three it
cannot exceed 27 UC (half-UC: 80 and 54). -/
theorem ceiling_drop_example :
    (absorbed ⟨false, .b1, .dolo⟩ (general 2)).hi = 80 ∧ (absorbed ⟨false, .b1, .dolo⟩ (general 3)).hi = 54 := by
  decide

/-- On the `absorbed` reading the lowest total never falls when more workers are affected. -/
theorem absorbed_floor_mono (k : Cell) {m n : Nat} (h : m ≤ n) :
    (absorbed k (general m)).lo ≤ (absorbed k (general n)).lo := by
  have key : ∀ j, (graveApplies k (general j) = true ↔ j * (k.frame .leve).lo < (k.frame .grave).lo) := by
    intro j
    unfold graveApplies n3Excludes
    rw [← (levesTotal_eq_sum k (general j)).1]
    simp [general, levesTotal]
  have hm := key m
  have hn := key n
  have hmul : m * (k.frame .leve).lo ≤ n * (k.frame .leve).lo := Nat.mul_le_mul_right _ h
  have tl : ∀ j, (levesTotal k (general j)).lo = j * (k.frame .leve).lo := fun _ => rfl
  unfold absorbed
  split <;> split <;> simp_all <;> omega

/-- On the `added` reading the worker that reaches the threshold lowers both limits of the total, in every cell. -/
theorem added_range_drops (k : Cell) :
    (added k (general (threshold k))).lo < (added k (general (threshold k - 1))).lo ∧
    (added k (general (threshold k))).hi < (added k (general (threshold k - 1))).hi := by
  obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide

/-- Highest total for `n` leves if the single coima of 558 n.º 3 ("não pode exceder o dobro da coima máxima aplicável em
concreto", `cap558`) also governs the per-worker leves of 521 n.º 2. -/
def leveCeilingWithCap (k : Cell) (n : Nat) : Nat :=
  min (n * (k.frame .leve).hi) (cap558 (k.frame .leve))

/-- **Finding** (reading: 558 n.º 3 governs the leves of 521 n.º 2): for any number of workers the ceiling of the leves
is below the maximum of the grave that n.º 3 sets aside. -/
theorem capped_leves_below_grave_max (k : Cell) (n : Nat) :
    leveCeilingWithCap k n < (k.frame .grave).hi := by
  have h : cap558 (k.frame .leve) < (k.frame .grave).hi := by
    obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide
  unfold leveCeilingWithCap
  omega

/-- **Finding** (same reading): in exactly four cells the ceiling of the leves is even below the *minimum* of the grave
set aside, so the sum of minima that n.º 3 requires can never be imposed. -/
theorem capped_leves_below_grave_min_iff (k : Cell) :
    cap558 (k.frame .leve) < (k.frame .grave).lo ↔
      k.small = false ∧ ((k.culpa = .dolo ∧ (k.band = .b2 ∨ k.band = .b3 ∨ k.band = .b4)) ∨
        (k.culpa = .neg ∧ k.band = .b3)) := by
  obtain ⟨s, b, c⟩ := k; cases s <;> cases b <;> cases c <;> decide

end Law.Acts.Lei_7_2009.P006
