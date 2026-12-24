import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 61/2025 (special higher-technician careers of MF, INE and transversal coordination;
supplements for critical and transversal State activities), batch 007

## Articles formalized
Decreto arts. 2 and 4 (automatic transition to the MF and INE special careers, 60-day right to oppose), arts. 3 and 5
(repositioning: next remuneration level, +1 position when the gain is below 52 EUR), art. 6 (technical supplement:
careers × bodies, maximum 25 %, guaranteed minimum 10 %, 75 % indicator condition, 12 payments, opt-in/opt-out with
effect on the first day of the next month, non-cumulation, PR exclusion, indicator and report deadlines), art. 7
(directors' supplement: 20/17/15/10 % maxima by grade, 75 % indicator condition, substitutes and team heads, SGPR
exclusion), art. 15 (indicators deemed met until 31-12-2026). Anexo I arts. 3 (ingress by one-year course during
probation; 60-day deadline for the regulating portaria), 5 (three-year stay, indemnity of training costs), 7 and 8
(automatic transition to the transversal-coordination career, right to oppose), 9 (repositioning).
Decreto art. 16 is read (outside the batch) for the effects date (2025-04-01) and entry into force (day after
publication on 2025-04-02).

## Modelling choices and readings
* Money in cents (`Nat`), rates in milli-percent (`Rate`, 1 % = 1000).
* Repositioning (arts. 3, 5, anexo 9): the new career's positions are a list of monthly amounts (quadro values are
  not in this batch, so they are a parameter). "posição remuneratória correspondente ao nível remuneratório
  imediatamente seguinte" is read as the first position of the list strictly above the current base pay; the n.º 2
  bump is to the next position after that one ("se a mesma existir"). When no position lies above the base pay the
  statute gives no position (`none`).
* Opposition windows: "nos 60 dias seguintes à data" = the days `trigger+1 … trigger+60`. The trigger is the effects
  date (2025-04-01), or, for workers who join the bodies through the reallocation of the fusion (arts. 2 and anexo 8),
  the publication date of the definitive nominal lists. Addressing the request to the right head (n.º 3) is a `Bool`.
* Art. 6 n.º 5: when the 75 % condition fails the supplement is not "attributed" but the minimum is guaranteed, so the
  rate is exactly 10 %; when it holds the rate is any value in [10 %, 25 %] (who fixes it is not in the article).
  Art. 7 has no minimum: failure gives 0.
* Art. 15 «Até 31 de dezembro de 2026, consideram-se cumpridos os indicadores» is read as covering indicators of the
  years up to 2026 (`deemedMet`), so the attribution of 2027 (which looks at 2026, art. 6 n.º 5 / art. 7 n.º 5) is
  still covered. The other reading (attributions up to 2026 only, `deemedMetAlt`) differs exactly for 2027
  (`art15_readings_differ_only_2027`).
* Art. 6 n.º 7 (deemed effective exercise when representing the body elsewhere) and n.º 11 (no other supplement of
  identical nature) are `Bool` inputs; "idêntica natureza" is a judgment.
* Art. 7 n.º 6: substitutes and team heads use the grade (alínea of n.º 2) they hold or are equated to; the grade is an
  input.
* Anexo 5: the three years are counted to the same calendar day (`y+3`); a course ending on 29 February would need a
  convention the text does not give.
* Arts. 6 and 7, n.os 3 and 4: a last day on a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`).

## Notes (not findings)
* The effects date (2025-04-01) is the day before publication (2025-04-02), so the 60-day window of arts. 2, 4 and
  anexo 7-8 opened before the decree was published; it closes on 2025-05-31 (`opposition_deadline`).
* A technician whose bodies miss the 75 % threshold keeps 10 %, a director gets nothing (`indicator_failure_cliff`);
  the technician maximum (25 %) exceeds every director maximum and the 2nd-grade intermediate director's maximum equals
  the technician's guaranteed minimum (`tech_vs_director_maxima`). Explicit policy, not a contradiction.
* Art. 6 n.º 13 (PR staff) and art. 7 n.º 8 (SGPR directors) exclude bodies that are not in the lists of n.º 1 anyway:
  redundant safeguards. Art. 7 does not list INE or the Agência, so their directors have no art. 7 supplement.
* Art. 6 n.º 4 / art. 7 n.º 4: the report proving compliance is due on 31 December of the year itself.
* Arts. 3 n.º 1 and 5 n.º 1 repeat «carreira de carreira»: drafting slip.
* Repositioning always ends strictly above the old base pay (`reposition_gt`). The n.º 2 bump is one position only:
  where two positions differ by little the gain may still be below 52 EUR (`reposition_single_bump`); whether this
  happens depends on the quadro amounts, not in this batch.

## Findings
None.

## Left out
Anexo 3 n.º 4 (PR course approved by its Conselho Administrativo: organisational); the content of the course
portaria; the quadro I amounts (anexo art. 4, not in this batch); art. 6 n.º 14 / art. 7 n.º 9 (performance bonuses
under Lei 66-B/2007 not prejudiced: reference only); the probation length into which the one-year course must fit
(not in this batch).
-/

namespace Law.Acts.DL_61_2025.P007

open Law
open Law.Prazos (passaFim)

/-! ## Dates (art. 16, outside the batch) -/

/-- Source: DL 61/2025 [decreto] art. 16 (vigor 1900-01-01). «produz efeitos a 1 de abril de 2025». -/
def effectsDate : Date := ⟨2025, 4, 1⟩

/-- Source: DL 61/2025 [decreto] art. 16 (vigor 1900-01-01). Entry into force the day after publication
(DR of 2025-04-02). -/
def entryIntoForce : Date := Date.addDays ⟨2025, 4, 2⟩ 1

/-! ## Transition and right to oppose (arts. 2, 4; anexo 7, 8) -/

/-- An opposition filed on `d` is timely: within the 60 days following `trigger`, addressed to the right head. -/
def opposes (trigger : Date) (opp : Option Date) (toRightHead : Bool) : Bool :=
  match opp with
  | some d => toRightHead && decide (trigger < d) && decide (d ≤ trigger.addDays 60)
  | none => false

/-- A worker of the general higher-technician career facing a transition. -/
structure TransitionCase where
  /-- belongs to the carreira geral de técnico superior -/
  generalTS : Bool
  /-- is in the mapa de pessoal of one of the listed bodies -/
  inMap : Bool
  /-- joins the map through the fusion reallocation: publication date of the definitive nominal lists -/
  listsPublished : Option Date
  /-- date of the opposition request, if any -/
  opposition : Option Date
  /-- request sent to the dirigente máximo of the right body -/
  toRightHead : Bool

/-- Transition with the two possible triggers (effects date; list publication for reallocated staff). -/
def transitionsTwoTriggers (c : TransitionCase) : Bool :=
  c.generalTS &&
    (if c.inMap then !opposes effectsDate c.opposition c.toRightHead
     else match c.listsPublished with
       | some l => !opposes l c.opposition c.toRightHead
       | none => false)

/-- Transition with the effects date as only trigger. -/
def transitionsOneTrigger (c : TransitionCase) : Bool :=
  c.generalTS && c.inMap && !opposes effectsDate c.opposition c.toRightHead

/-- Source: DL 61/2025 [decreto] art. 2 n.os 1 a 3 (vigor 1900-01-01). GPEARI/DGO/DGTF technicians (and those
reallocated in the MF fusion) move to the MF budget and public finance career unless they oppose in 60 days. -/
def transitionsMF (c : TransitionCase) : Bool := transitionsTwoTriggers c

/-- Source: DL 61/2025 [decreto] art. 4 n.os 1 a 3 (vigor 1900-01-01). INE technicians move to the INE statistics
career unless they oppose within 60 days of the effects date. -/
def transitionsINE (c : TransitionCase) : Bool := transitionsOneTrigger c

/-- Source: DL 61/2025 [anexo] art. 7 n.os 1 a 3 (vigor 1900-01-01). DGAEP, SSAP, INA and Agência technicians move to
the transversal-coordination career unless they oppose within 60 days of the effects date. -/
def transitionsCTAPP_7 (c : TransitionCase) : Bool := transitionsOneTrigger c

/-- Source: DL 61/2025 [anexo] art. 8 n.os 1 a 3 (vigor 1900-01-01). SG-Gov, PR, PLANAPP, CEJURE technicians (and those
reallocated in the secretariats' fusion) move to the transversal-coordination career unless they oppose in 60 days. -/
def transitionsCTAPP_8 (c : TransitionCase) : Bool := transitionsTwoTriggers c

/-- The window for staff already in the map closes on 2025-05-31. -/
theorem opposition_deadline : effectsDate.addDays 60 = ⟨2025, 5, 31⟩ := by decide +kernel

/-- Concretely: opposing on 2025-05-31 stops the transition, on 2025-06-01 it does not. -/
theorem opposition_last_day :
    transitionsINE ⟨true, true, none, some ⟨2025, 5, 31⟩, true⟩ = false ∧
    transitionsINE ⟨true, true, none, some ⟨2025, 6, 1⟩, true⟩ = true := by decide +kernel

/-- An opposition sent to the wrong head never prevents the transition. -/
theorem wrong_head_no_effect (c : TransitionCase) (h : c.toRightHead = false) :
    transitionsTwoTriggers c = (c.generalTS && (c.inMap || c.listsPublished.isSome)) := by
  have : ∀ t, opposes t c.opposition c.toRightHead = false := by
    intro t; unfold opposes; split <;> simp [h]
  unfold transitionsTwoTriggers
  cases c.generalTS <;> cases c.inMap <;> cases hl : c.listsPublished <;> simp [this]

/-! ## Repositioning (arts. 3, 5; anexo 9) -/

/-- Generic repositioning on a career whose positions pay `ps` (cents, increasing). First position strictly above
the base pay `b`; if the gain is below 52 EUR, the following position if it exists. -/
def reposition (ps : List Nat) (b : Nat) : Option Nat :=
  match ps.find? (fun p => decide (b < p)) with
  | none => none
  | some p =>
    if p - b < 5200 then
      match ps.find? (fun q => decide (p < q)) with
      | some q => some q
      | none => some p
    else some p

/-- Source: DL 61/2025 [decreto] art. 3 n.os 1 e 2 (vigor 1900-01-01). Repositioning in the MF career. -/
def repositionMF (ps : List Nat) (b : Nat) : Option Nat := reposition ps b

/-- Source: DL 61/2025 [decreto] art. 5 n.os 1 e 2 (vigor 1900-01-01). Repositioning in the INE career. -/
def repositionINE (ps : List Nat) (b : Nat) : Option Nat := reposition ps b

/-- Source: DL 61/2025 [anexo] art. 9 n.os 1 e 2 (vigor 1900-01-01). Repositioning in the transversal-coordination
career (transitions of anexo arts. 7 and 8). -/
def repositionCTAPP (ps : List Nat) (b : Nat) : Option Nat := reposition ps b

/-- Repositioning always ends strictly above the old base pay. -/
theorem reposition_gt (ps : List Nat) (b r : Nat) (h : reposition ps b = some r) : b < r := by
  unfold reposition at h
  split at h
  · cases h
  · rename_i p hp
    have hbp : b < p := by simpa using List.find?_some hp
    split at h
    · split at h
      · rename_i q hq
        have hpq : p < q := by simpa using List.find?_some hq
        cases h; omega
      · cases h; exact hbp
    · cases h; exact hbp

/-- The n.º 2 bump is a single step: if two consecutive positions are close, the gain can stay below 52 EUR although
higher positions exist (hypothetical positions 1000/1010/1100 EUR, base 995 EUR: 1000 → 1010, gain 15 EUR). -/
theorem reposition_single_bump :
    reposition [100000, 101000, 110000] 99500 = some 101000 := by decide

/-- If the first position above already brings at least 52 EUR, it is the result (n.º 2 does not apply). -/
theorem reposition_no_bump (ps : List Nat) (b p : Nat) (hp : ps.find? (fun x => decide (b < x)) = some p)
    (hg : 5200 ≤ p - b) : reposition ps b = some p := by
  unfold reposition
  rw [hp]
  have : ¬ p - b < 5200 := by omega
  simp [this]

/-- Illustration (positions 1000/1040/1200 EUR are hypothetical): 990 EUR → 1000 (+10) → 1040; 1001 EUR → 1040
(+39) → 1200; 1150 EUR → 1200 (+50) with no next position, so the gain stays at 50 EUR. -/
example : reposition [100000, 104000, 120000] 99000 = some 104000 ∧
    reposition [100000, 104000, 120000] 100100 = some 120000 ∧
    reposition [100000, 104000, 120000] 115000 = some 120000 := by decide

/-! ## Performance indicators (art. 6 n.os 3-5, art. 7 n.os 3-5, art. 15) -/

/-- Source: DL 61/2025 [decreto] art. 6 n.º 5 (vigor 1900-01-01). At least 75 % of the fixed indicators met
(same threshold in art. 7 n.º 5). -/
def indicatorsMet (met fixed : Nat) : Bool := decide (75 * fixed ≤ 100 * met)

/-- Source: DL 61/2025 [decreto] art. 15 (vigor 1900-01-01). Indicators of years up to 2026 are deemed met
(main reading). -/
def deemedMet (indicatorYear : Nat) : Bool := decide (indicatorYear ≤ 2026)

/-- Alternative reading of art. 15: the deeming covers attributions up to 2026 only. -/
def deemedMetAlt (attributionYear : Nat) : Bool := decide (attributionYear ≤ 2026)

/-- Source: DL 61/2025 [decreto] art. 6 n.º 5 (vigor 1900-01-01). The attribution in year `y` looks at the
indicators of year `y − 1`, with the art. 15 deeming. -/
def conditionHolds (y met fixed : Nat) : Bool := deemedMet (y - 1) || indicatorsMet met fixed

def conditionHoldsAlt (y met fixed : Nat) : Bool := deemedMetAlt y || indicatorsMet met fixed

/-- The two readings of art. 15 differ only for the 2027 attribution (when the 2026 indicators actually fail). -/
theorem art15_readings_differ_only_2027 (y : Nat) (hy : 1 ≤ y) :
    (deemedMet (y - 1) ≠ deemedMetAlt y) ↔ y = 2027 := by
  unfold deemedMet deemedMetAlt
  by_cases h1 : y - 1 ≤ 2026 <;> by_cases h2 : y ≤ 2026 <;> simp [h1, h2] <;> omega

/-- Source: DL 61/2025 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Indicators for year `y` are fixed by 30 November
of `y − 1` (same in art. 7 n.º 3). -/
def indicatorsDeadline (y : Nat) : Date := passaFim ⟨y - 1, 11, 30⟩

/-- 30 November 2025 is a Sunday, and 1 December a holiday. -/
example : indicatorsDeadline 2026 = ⟨2025, 12, 2⟩ := by decide +kernel

/-- Source: DL 61/2025 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Compliance report due by 31 December of each
year (same in art. 7 n.º 4). -/
def reportDeadline (y : Nat) : Date := passaFim ⟨y, 12, 31⟩

/-- 31 December 2028 is a Sunday. -/
example : reportDeadline 2028 = ⟨2029, 1, 2⟩ := by decide +kernel

/-! ## Technical supplement (art. 6) -/

inductive Career | orcamentoFinancas | estatisticasINE | coordenacaoTransversal | sistemasTI | other
  deriving DecidableEq, Repr

inductive Body | sgGov | eo | etf | cepap | gpeari | planapp | cejure | ine | agencia | pr | other
  deriving DecidableEq, Repr

/-- Source: DL 61/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The four careers covered. -/
def techCareer : Career → Bool
  | .other => false
  | _ => true

/-- Source: DL 61/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The nine bodies of the technical supplement. -/
def techBody : Body → Bool
  | .pr | .other => false
  | _ => true

/-- Source: DL 61/2025 [decreto] art. 6 n.º 9 (vigor 1900-01-01). A declaration takes effect on the first day of
the month after its presentation (n.º 10: same for leaving). -/
def firstOfNextMonth (d : Date) : Date :=
  if d.m = 12 then ⟨d.y + 1, 1, 1⟩ else ⟨d.y, d.m + 1, 1⟩

/-- Source: DL 61/2025 [decreto] art. 6 n.os 8 a 10 (vigor 1900-01-01). In the regime on `t`: adhered with effect by
`t`, and no exit declaration with effect by `t` (exit presented after adhesion). -/
def inRegime (adhesion exit : Option Date) (t : Date) : Bool :=
  match adhesion with
  | none => false
  | some a => decide (firstOfNextMonth a ≤ t) &&
      match exit with
      | none => true
      | some e => decide (t < firstOfNextMonth e)

/-- A worker's situation for the technical supplement. -/
structure TechWorker where
  career : Career
  body : Body
  /-- exercício efetivo in the body (n.º 6 c)) -/
  effective : Bool
  /-- represents the body elsewhere with origin pay or origin-status option (n.º 7) -/
  representing : Bool
  adhesion : Option Date
  exit : Option Date
  /-- receives another supplement of identical nature, e.g. DL 187/2015 art. 13 (n.º 11) -/
  otherIdentical : Bool
  /-- works in the organs and services of the PR (n.º 13) -/
  prStaff : Bool

/-- Source: DL 61/2025 [decreto] art. 6 n.os 1, 6 c), 7, 8, 11 e 13 (vigor 1900-01-01). Eligibility on date `t`. -/
def techEligible (w : TechWorker) (t : Date) : Bool :=
  techCareer w.career && techBody w.body && (w.effective || w.representing) &&
    inRegime w.adhesion w.exit t && !w.otherIdentical && !w.prStaff

/-- Source: DL 61/2025 [decreto] art. 6 n.os 2 e 5 (vigor 1900-01-01). Admissible rate (milli-percent): in
[10 %, 25 %] when the indicator condition holds, exactly the 10 % minimum otherwise. -/
def techRateAdmissible (condition : Bool) (r : Rate) : Prop :=
  if condition then 10000 ≤ r ∧ r ≤ 25000 else r = 10000

/-- Source: DL 61/2025 [decreto] art. 6 n.º 6 a) (vigor 1900-01-01). Monthly amount (10⁻⁵ cent) and the 12 payments
a year; it already includes the IHT supplement (n.º 6 b)). -/
def techAnnual (base : Cents) (r : Rate) : Int := 12 * scaled base r

/-! ## Directors' supplement (art. 7) -/

inductive Grade | superior1 | superior2 | intermedio1 | intermedio2
  deriving DecidableEq, Repr

/-- Source: DL 61/2025 [decreto] art. 7 n.º 2 a) a d) (vigor 1900-01-01). Maximum rate by grade (milli-percent);
by n.º 6 it also applies to substitutes and to team heads at their equated grade. -/
def directorMax : Grade → Rate
  | .superior1 => 20000
  | .superior2 => 17000
  | .intermedio1 => 15000
  | .intermedio2 => 10000

/-- Source: DL 61/2025 [decreto] art. 7 n.os 1 e 8 (vigor 1900-01-01). The seven bodies (no INE, no Agência);
SGPR excluded. -/
def directorBody : Body → Bool
  | .ine | .agencia | .pr | .other => false
  | _ => true

/-- Source: DL 61/2025 [decreto] art. 7 n.os 2, 5 e 7 (vigor 1900-01-01). Admissible rate: up to the grade maximum
when the indicator condition holds and the director effectively serves in a listed body; otherwise 0. -/
def directorRateAdmissible (b : Body) (effective condition : Bool) (g : Grade) (r : Rate) : Prop :=
  if directorBody b && effective && condition then 0 ≤ r ∧ r ≤ directorMax g else r = 0

/-- Source: DL 61/2025 [decreto] art. 7 n.º 7 a) (vigor 1900-01-01). Paid 12 months a year. -/
def directorAnnual (base : Cents) (r : Rate) : Int := 12 * scaled base r

/-- Failing the 75 % threshold: technicians keep 10 %, directors drop to 0. -/
theorem indicator_failure_cliff (rt rd : Rate) (b : Body) (e : Bool) (g : Grade)
    (ht : techRateAdmissible false rt) (hd : directorRateAdmissible b e false g rd) :
    rt = 10000 ∧ rd = 0 := by
  unfold techRateAdmissible at ht
  unfold directorRateAdmissible at hd
  simp at ht hd
  exact ⟨ht, hd⟩

/-- The technician maximum exceeds every director maximum; the 2nd-grade intermediate maximum equals the technician
minimum. -/
theorem tech_vs_director_maxima :
    (∀ g, directorMax g < 25000) ∧ directorMax .intermedio2 = 10000 := by
  refine ⟨fun g => ?_, rfl⟩
  cases g <;> decide

/-- Under the main reading of art. 15 the condition holds for every attribution up to 2027. -/
theorem condition_until_2027 (y met fixed : Nat) (h : y ≤ 2027) : conditionHolds y met fixed = true := by
  unfold conditionHolds deemedMet
  have : y - 1 ≤ 2026 := by omega
  simp [this]

/-! ## Anexo I: ingress course and compulsory stay -/

/-- Source: DL 61/2025 [anexo] art. 3 n.os 1 e 2 (vigor 1900-01-01). Ingress requires passing the specific course,
held during the probation, lasting one year (12 months) with a theoretical and a practical phase. -/
def admitted (passedCourse courseDuringProbation hadTheory hadPractice : Bool) (courseMonths : Nat) : Bool :=
  passedCourse && courseDuringProbation && hadTheory && hadPractice && courseMonths == 12

/-- Source: DL 61/2025 [anexo] art. 3 n.º 3 (vigor 1900-01-01). The course portaria is due within 60 days after entry
into force. -/
def portariaDeadline : Date := entryIntoForce.addDays 60

theorem portaria_deadline_value : portariaDeadline = ⟨2025, 6, 2⟩ := by decide +kernel

/-- Source: DL 61/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). End of the three-year stay counted from the end,
with approval, of the course. -/
def stayEnd (courseEnd : Date) : Date := ⟨courseEnd.y + 3, courseEnd.m, courseEnd.d⟩

/-- Source: DL 61/2025 [anexo] art. 5 n.os 1 e 2 (vigor 1900-01-01). Indemnity owed (cents): the training costs
imputable to the worker during the course, when a worker recruited by concurso leaves the bodies before the
three-year stay ends; 0 otherwise (workers who transitioned under anexo arts. 7-8 were not so recruited). -/
def stayIndemnity (recruitedByConcurso : Bool) (courseEnd : Date) (leftOn : Option Date) (costs : Nat) : Nat :=
  match leftOn with
  | some l => if recruitedByConcurso && decide (l < stayEnd courseEnd) then costs else 0
  | none => 0

/-- Leaving on the last day before the third anniversary costs the full training costs; on the anniversary, nothing. -/
example : stayIndemnity true ⟨2026, 7, 15⟩ (some ⟨2029, 7, 14⟩) 500000 = 500000 ∧
    stayIndemnity true ⟨2026, 7, 15⟩ (some ⟨2029, 7, 15⟩) 500000 = 0 := by decide

end Law.Acts.DL_61_2025.P007
