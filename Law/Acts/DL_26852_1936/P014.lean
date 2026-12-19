import Law.Common

/-!
# DL 26852/1936 — Regulamento de licenças para instalações eléctricas, Capítulo VI (coimas), batch 014

## Articles formalized ([corpo])
61 (missing project / communication under arts. 27.º n.º 3 and 28.º n.º 3; late filing under art. 27.º n.º 4),
62 (private 1st-category installation started before art. 38.º; in operation; art. 59.º n.os 4-6 escalation),
63 (300 € per unfulfilled art. 18.º n.º 1 clause), 64 (installation not executed per approved project; incomplete
project), 65 (operation before vistoria / after refused provisional authorisation; up to 5× on non-suspension),
67 (distributor connecting a 2nd/3rd category installation without authorisation), 68 (per-clause fines with floors
and ceilings, two reincidence stages, coercive execution after 15 days, halving for private installations),
69 (concessionaire breaching the caderno de encargos; displaced by a larger contractual penalty), 70 (non-compliance
with an intimação), 72 (information not supplied after three ofícios ≥ 15 days apart).

## Modelling choices and readings
* Money in cents (`Law.Common`). A frame "até X" has floor 0 (the article states none; no other act is consulted).
* Art. 61 n.º 2 deadline is taken from art. 27.º n.º 4 (read in this session): end of June of the year after the
  works; filing on 30 June itself is on time.
* Art. 62 n.º 3 imports art. 59.º n.os 4-6 (read in this session): first non-compliance with the intimação is a
  reincidence with a new fine of twice the original, the second one five times the original. Defined locally.
* Art. 65 n.º 3 "pode ser elevada até ao quíntuplo da primeira": a ceiling of 5× the first fine, no floor.
* Art. 68: fine = clamp(rate × clauses, floor, ceiling). N.º 6 halves only "os limites mínimo e máximo"; main
  reading keeps the per-clause rate (25/75/300 €) and halves the floor and ceiling. The alternative (halve the rate
  too) is encoded; `art68_private_readings_differ` shows they part (e.g. 4 clauses at stage 1: 100 € vs 50 €).
* Art. 68 n.º 4: "15 dias depois" counted as calendar days from the date of the last fine.
* Art. 69 n.º 2 "penalidade maior": compared with the ceiling that would apply under n.º 1 (150 € or 1500 €).
* Art. 72: intervals "não inferiores a 15 dias" = at least 15 calendar days between consecutive ofícios.
* Judgment elements ("importância da instalação", "modo sensível", "interessar à segurança") are Bool inputs; the
  grading within each frame is left to the authority and not modelled.

## Notes (not findings)
* Art. 62 n.º 2 frame (300-3000 €) is exactly twice n.º 1 (150-1500 €), mirroring art. 59.º n.º 3's doubling for
  public installations (`art62_operating_is_double`).
* Art. 65 n.º 1 cites "a autorização provisória ... a que se refere o n.º 3 do artigo 45.º"; provisional authorisation
  is granted under art. 45.º n.º 2 and refused under n.º 3. Read as the refusal of n.º 3; changes nothing.
* A private installation lawfully established but operating before vistoria (art. 65, 150-1500 €) is punished less
  than one established without licence and found operating (art. 62 n.º 2, 300-3000 €): `art65_below_art62`.
* Art. 63 (clauses at establishment) has no ceiling, unlike art. 68 (clauses after vistoria): different stages.
* Art. 68 n.º 5 (crime de desobediência qualificada, art. 348.º CP) is recorded as a Bool outcome only.

## Findings
None.

## Left out
The procedure of intimações and embargo beyond the fine amounts; the content of the caderno de encargos.
-/

namespace Law.Acts.DL_26852_1936.P014

open Law

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.contains (f : Frame) (x : Cents) : Prop := f.lo ≤ x ∧ x ≤ f.hi

instance (f : Frame) (x : Cents) : Decidable (f.contains x) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Scale both bounds. -/
def Frame.scale (f : Frame) (k : Int) : Frame := ⟨f.lo * k, f.hi * k⟩

/-! ### Art. 61 -/

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 4 (vigor 2006-08-10). Filing deadline: end of June of the year after
the year in which the works were carried out. -/
def art27Deadline (worksYear : Nat) : Date := ⟨worksYear + 1, 6, 30⟩

/-- Source: DL 26852/1936 [corpo] art. 61 n.º 2 (vigor 2006-08-10). The filing is late iff made after the art. 27
n.º 4 deadline. -/
def art61Late (worksYear : Nat) (filed : Date) : Bool := decide (art27Deadline worksYear < filed)

inductive Art61Offence
  | noProject27_3       -- project of art. 27 n.º 3 not sent
  | noCommunication28_3 -- communication of art. 28 n.º 3 not made
  | lateFiling27_4      -- art. 27 n.º 4 elements not filed in time
  deriving DecidableEq, Repr

/-- Source: DL 26852/1936 [corpo] art. 61 n.º 1 (vigor 2006-08-10). Up to 75 €, up to 750 € on reincidence (n.º 1);
up to 150 €, 1500 € on reincidence for late filing (n.º 2). -/
def art61Frame : Art61Offence → Bool → Frame
  | .lateFiling27_4, false => ⟨0, 15000⟩
  | .lateFiling27_4, true  => ⟨0, 150000⟩
  | _, false => ⟨0, 7500⟩
  | _, true  => ⟨0, 75000⟩

/-- Late filing is punished with twice the ceilings of the missing project/communication offences. -/
theorem art61_late_is_double (o : Art61Offence) (h : o ≠ .lateFiling27_4) (r : Bool) :
    (art61Frame .lateFiling27_4 r).hi = 2 * (art61Frame o r).hi := by
  cases o <;> cases r <;> simp_all [art61Frame]

/-! ### Art. 62 -/

/-- Source: DL 26852/1936 [corpo] art. 62 n.º 1 (vigor 2006-08-10). Private 1st-category installation started before
art. 38: 150-1500 €; n.º 2: if also found in operation, 300-3000 €. -/
def art62Frame (inOperation : Bool) : Frame :=
  if inOperation then ⟨30000, 300000⟩ else ⟨15000, 150000⟩

theorem art62_operating_is_double : art62Frame true = (art62Frame false).scale 2 := by decide

/-- Source: DL 26852/1936 [corpo] art. 59 n.º 5 (vigor 2006-08-10). Escalation (applied by art. 62 n.º 3, art. 64
n.º 3): stage 0 = original fine, stage 1 (intimação not complied) = 2×, stage 2 (second reincidence) = 5×. -/
def art59Escalated (original : Cents) : Nat → Cents
  | 0 => original
  | 1 => 2 * original
  | _ => 5 * original

/-- Source: DL 26852/1936 [corpo] art. 62 n.º 3 (vigor 2006-08-10). Fine at each escalation stage for the art. 62
offence, given the original fine. -/
def art62Fine (original : Cents) (stage : Nat) : Cents := art59Escalated original stage

/-- Worst case under art. 62: an operating installation at second reincidence reaches 15 000 €. -/
theorem art62_max (orig : Cents) (h : (art62Frame true).contains orig) (s : Nat) :
    art62Fine orig s ≤ 1500000 := by
  simp [art62Frame, Frame.contains] at h
  unfold art62Fine art59Escalated
  unfold Cents at *
  split <;> omega

/-! ### Art. 63 -/

/-- Source: DL 26852/1936 [corpo] art. 63 (vigor 2006-08-10). 300 € per unfulfilled clause imposed under art. 18
n.º 1 (no ceiling). -/
def art63Fine (unfulfilled : Nat) : Cents := 30000 * unfulfilled

/-! ### Art. 64 -/

/-- Source: DL 26852/1936 [corpo] art. 64 n.º 1 (vigor 2006-08-10). Frame 750-7500 € for not executing per the
approved project. -/
def art64Frame : Frame := ⟨75000, 750000⟩

/-- Source: DL 26852/1936 [corpo] art. 64 n.º 4 (vigor 2006-08-10). Liability: (n.º 1) deviation from the approved
project that may harm safety or sensibly alters characteristics/purpose, or (n.º 4) project found lacking required
elements, the gap mattering to public safety or to pre-existing telecom lines. -/
def art64Liable (deviated harmsSafety altersSensibly projectIncomplete gapMattersSafety : Bool) : Bool :=
  (deviated && (harmsSafety || altersSensibly)) || (projectIncomplete && gapMattersSafety)

/-- Source: DL 26852/1936 [corpo] art. 64 n.º 3 (vigor 2006-08-10). Non-compliance with the intimação: treated as
installed without licence; art. 59 n.º 5 doubles the original fine. -/
def art64AfterIntimacao (original : Cents) : Cents := art59Escalated original 1

/-! ### Art. 65 -/

/-- Source: DL 26852/1936 [corpo] art. 65 n.º 1 (vigor 2006-08-10). Applies to a lawfully established public or
private 1st/2nd/3rd category installation in operation before vistoria or after refusal of provisional
authorisation. -/
def art65Applies (lawfullyEstablished operatingBeforeVistoria provisionalRefused : Bool) : Bool :=
  lawfullyEstablished && (operatingBeforeVistoria || provisionalRefused)

/-- Source: DL 26852/1936 [corpo] art. 65 n.º 1 (vigor 2006-08-10). Public service 300-3000 €; private 150-1500 €. -/
def art65Frame (publicService : Bool) : Frame :=
  if publicService then ⟨30000, 300000⟩ else ⟨15000, 150000⟩

/-- Source: DL 26852/1936 [corpo] art. 65 n.º 3 (vigor 2006-08-10). New fine for not suspending operation: up to
five times the first fine. -/
def art65SecondOk (first second : Cents) : Prop := 0 ≤ second ∧ second ≤ 5 * first

/-- A lawfully established private installation running before vistoria is never fined more than the floor-to-
ceiling range of an unlicensed private installation found running (art. 62 n.º 2): its ceiling equals the art. 62
n.º 2 floor ×5 and its floor is half. -/
theorem art65_below_art62 :
    (art65Frame false).hi < (art62Frame true).hi ∧ (art65Frame false).lo < (art62Frame true).lo := by decide

/-! ### Art. 67 -/

/-- Source: DL 26852/1936 [corpo] art. 67 (vigor 2006-08-10). Distributor connecting a 2nd or 3rd category
installation without prior authorisation: up to 300 €. `none` = not punishable under art. 67. -/
def art67Frame (category : Nat) (authorised : Bool) : Option Frame :=
  if (category = 2 ∨ category = 3) ∧ authorised = false then some ⟨0, 30000⟩ else none

/-! ### Art. 68 -/

def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

theorem clamp_bounds (lo hi x : Int) (h : lo ≤ hi) : lo ≤ clamp lo hi x ∧ clamp lo hi x ≤ hi := by
  unfold clamp; split <;> (try split) <;> omega

theorem clamp_le_clamp (lo hi x lo' hi' y : Int) (h1 : lo ≤ lo') (h2 : hi ≤ hi') (h3 : x ≤ y)
    (h5 : lo' ≤ hi') : clamp lo hi x ≤ clamp lo' hi' y := by
  unfold clamp; repeat (first | split | omega)

/-- Stage: 0 = first failure (n.º 1), 1 = first reincidence (n.º 2), 2 = second reincidence (n.º 3). -/
structure Art68Params where
  rate : Cents
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 26852/1936 [corpo] art. 68 n.º 3 (vigor 2006-08-10). Public-service parameters per stage: 25 €/clause
(75-750 €), 75 €/clause (150-1500 €), 300 €/clause (750-7500 €). -/
def art68Public : Fin 3 → Art68Params
  | 0 => ⟨2500, 7500, 75000⟩
  | 1 => ⟨7500, 15000, 150000⟩
  | 2 => ⟨30000, 75000, 750000⟩

/-- Source: DL 26852/1936 [corpo] art. 68 n.º 6 (vigor 2006-08-10). Private service: floor and ceiling halved, rate
kept (main reading). -/
def art68Private (s : Fin 3) : Art68Params :=
  let p := art68Public s
  ⟨p.rate, p.lo / 2, p.hi / 2⟩

/-- Alternative reading of n.º 6: the per-clause rate is halved too. -/
def art68PrivateAlt (s : Fin 3) : Art68Params :=
  let p := art68Public s
  ⟨p.rate / 2, p.lo / 2, p.hi / 2⟩

/-- Source: DL 26852/1936 [corpo] art. 68 n.º 1 (vigor 2006-08-10). Fine = rate × unfulfilled clauses, kept within
the floor and ceiling (n.os 1-3, 6). Applies only if at least one clause is unfulfilled. -/
def art68Fine (publicService : Bool) (s : Fin 3) (clauses : Nat) : Cents :=
  let p := if publicService then art68Public s else art68Private s
  if clauses = 0 then 0 else clamp p.lo p.hi (p.rate * clauses)

def art68FineAlt (s : Fin 3) (clauses : Nat) : Cents :=
  let p := art68PrivateAlt s
  if clauses = 0 then 0 else clamp p.lo p.hi (p.rate * clauses)

/-- Source: DL 26852/1936 [corpo] art. 68 n.º 4 (vigor 2006-08-10). Coercive execution at the infractor's cost may
be ordered from 15 days after the last (stage 2) fine if the works are not fully and satisfactorily done. -/
def art68CoerciveAllowed (lastFine today : Date) (worksDone : Bool) : Bool :=
  decide (lastFine.toDays + 15 ≤ today.toDays) && !worksDone

/-- Source: DL 26852/1936 [corpo] art. 68 n.º 5 (vigor 2006-08-10). Missing the third deadline is qualified
disobedience, whether or not n.º 4 is applied. -/
def art68Disobedience (thirdDeadlineMissed : Bool) : Bool := thirdDeadlineMissed

theorem art68_public_bounds (s : Fin 3) (n : Nat) (h : n ≠ 0) :
    (art68Public s).lo ≤ art68Fine true s n ∧ art68Fine true s n ≤ (art68Public s).hi := by
  simp only [art68Fine, h, if_false, if_true]
  apply clamp_bounds
  match s with
  | 0 | 1 | 2 => decide

/-- The fine never decreases with the number of unfulfilled clauses (public or private). -/
theorem art68_monotone (pub : Bool) (s : Fin 3) (m n : Nat) (hm : m ≠ 0) (hmn : m ≤ n) :
    art68Fine pub s m ≤ art68Fine pub s n := by
  have hn : n ≠ 0 := by omega
  simp only [art68Fine, hm, hn, if_false]
  apply clamp_le_clamp _ _ _ _ _ _ (Int.le_refl _) (Int.le_refl _)
  · apply Int.mul_le_mul_of_nonneg_left (by omega)
    match s with
    | 0 | 1 | 2 => cases pub <;> decide
  all_goals (match s with
    | 0 | 1 | 2 => cases pub <;> decide)

/-- Each reincidence stage costs at least as much as the previous one, for the same clauses. -/
theorem art68_escalates (pub : Bool) (n : Nat) :
    art68Fine pub 0 n ≤ art68Fine pub 1 n ∧ art68Fine pub 1 n ≤ art68Fine pub 2 n := by
  by_cases hn : n = 0
  · simp [art68Fine, hn]
  · simp only [art68Fine, hn, if_false]
    have hn0 : (0 : Int) ≤ n := by omega
    constructor <;> apply clamp_le_clamp <;> cases pub <;>
      simp [art68Public, art68Private] <;> omega

/-- With one to three unfulfilled clauses at stage 1 of a public installation, the 75 € floor, not the
25 €/clause rate, sets the fine (3 clauses × 25 € = 75 €). -/
theorem art68_floor_dominates (n : Nat) (h1 : 1 ≤ n) (h3 : n ≤ 3) : art68Fine true 0 n = 7500 := by
  have : n ≠ 0 := by omega
  simp [art68Fine, art68Public, this, clamp]
  unfold Cents at *
  repeat (first | rfl | split | omega)

/-- Under the main reading a private installation reaches its stage-1 ceiling at 15 clauses (public: 30). -/
theorem art68_private_cap_at_15 (n : Nat) (h : 15 ≤ n) : art68Fine false 0 n = 37500 := by
  have : n ≠ 0 := by omega
  simp [art68Fine, art68Private, art68Public, this, clamp]
  rw [if_neg (by omega)]
  by_cases h2 : 15 = n
  · subst h2; decide
  · rw [if_pos (by omega)]

/-- The two readings of n.º 6 differ: 4 clauses at stage 1 give 100 € (rate kept) vs 50 € (rate halved). -/
theorem art68_private_readings_differ : art68Fine false 0 4 = 10000 ∧ art68FineAlt 0 4 = 5000 := by decide

/-- Private fines never exceed public fines for the same stage and clauses (main reading). -/
theorem art68_private_le_public (s : Fin 3) (n : Nat) : art68Fine false s n ≤ art68Fine true s n := by
  by_cases hn : n = 0
  · simp [art68Fine, hn]
  · simp only [art68Fine, hn, if_false]
    apply clamp_le_clamp <;>
    match s with
    | 0 | 1 | 2 => simp [art68Private, art68Public]

/-! ### Art. 69 -/

/-- Source: DL 26852/1936 [corpo] art. 69 n.º 1 (vigor 2006-08-10). Concessionaire breaching the caderno de encargos
or distributing for other purposes: up to 150 €, up to 1500 € on reincidence. -/
def art69Frame (reincidence : Bool) : Frame := if reincidence then ⟨0, 150000⟩ else ⟨0, 15000⟩

/-- Source: DL 26852/1936 [corpo] art. 69 n.º 2 (vigor 2006-08-10). The art. 69 coima does not apply when the
caderno de encargos provides a larger penalty for the same infraction (compared with the applicable ceiling). -/
def art69Applies (reincidence : Bool) (cadernoPenalty : Option Cents) : Bool :=
  match cadernoPenalty with
  | none => true
  | some c => decide (c ≤ (art69Frame reincidence).hi)

/-- A contractual penalty of, say, 1000 € displaces the first-offence coima but not the reincidence one. -/
theorem art69_displacement_depends_on_stage :
    art69Applies false (some 100000) = false ∧ art69Applies true (some 100000) = true := by decide

/-! ### Art. 70 -/

/-- Source: DL 26852/1936 [corpo] art. 70 (vigor 2006-08-10). Non-compliance with a lawful intimação: up to 150 €,
up to 1500 € on reincidence, followed by a new intimação. -/
def art70Frame (reincidence : Bool) : Frame := if reincidence then ⟨0, 150000⟩ else ⟨0, 15000⟩

/-! ### Art. 72 -/

/-- Source: DL 26852/1936 [corpo] art. 72 (vigor 2006-08-10). Punishable only after three successive ofícios sent
at intervals of at least 15 days, without the information/formality being supplied. -/
def art72Punishable (o1 o2 o3 : Date) (complied : Bool) : Bool :=
  decide (o1.toDays + 15 ≤ o2.toDays) && decide (o2.toDays + 15 ≤ o3.toDays) && !complied

/-- Source: DL 26852/1936 [corpo] art. 72 (vigor 2006-08-10). Up to 75 €, up to 750 € on reincidence. -/
def art72Frame (reincidence : Bool) : Frame := if reincidence then ⟨0, 75000⟩ else ⟨0, 7500⟩

/-- No art. 72 coima can arise less than 30 days after the first ofício. -/
theorem art72_min_30_days (o1 o2 o3 : Date) (c : Bool) (h : art72Punishable o1 o2 o3 c = true) :
    o1.toDays + 30 ≤ o3.toDays := by
  simp [art72Punishable] at h
  omega

end Law.Acts.DL_26852_1936.P014
