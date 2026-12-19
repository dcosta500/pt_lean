import Law.Common

/-!
# Varios, batch 2015 — Portaria 242/2018 (entry course, Finance Ministry) and the PROF regulations of 2019

## Articles formalized
* Portaria 242/2018 [decreto] art. 1 and [anexo] art. 3: one-year entry course inside the probationary period,
  150 hours of theory, remainder in on-the-job training.
* Portaria 242/2018 [anexo] art. 7: final grade = 30 % theory + 70 % practice, on 0–20 in hundredths, pass mark
  9,5, tie-break ladder, 8-day notification and 10-day homologation deadlines.
* Portarias 53/2019 (PROF Algarve), 52/2019 (PROF LVT), 58/2019 (PROF EDM), 57/2019 (PROF TMAD), [anexo]:
  - art. 3 (definitions): the numeric definitions — «áreas contíguas» (gap ≤ 2 m), «manchas contínuas demasiado
    extensas» (≥ 350 ha), «povoamentos florestais» (cover ≥ 10 %, height > 5 m, area ≥ 0,5 ha, width ≥ 20 m);
  - explorações sujeitas a PGF (art. 24 / 41 / 44 / 36): public and community holdings always; private holdings
    from 50 ha (ALG), 25 ha or 100 ha by municipality/parish (LVT), 20 ha (EDM, TMAD); ZIF-PGF exclusion;
  - vigência (art. 30 / 47 / 50 / 42): at most 20 years from publication (DR of 2019-02-11 in every case);
  - elaboração dos PGF (art. 32 / 49 / 52 / 44): unrevised PGF keep effect at most 3 years after approval.

## Modelling choices and readings
* Grades in hundredths of a valor (0..2000). The theory and practice classifications are taken as inputs on the
  same scale. Art. 7 n.º 2 ("valoração até às centésimas") does not say how to round; we round half up.
* Art. 7 n.º 4: ties not resolved by a legal preference are broken by practice, then theory, then the rank in the
  recruitment procedure (lower position = better). The legal preference itself is a `Bool` input.
* Art. 7 n.º 5 has no stated trigger and neither n.º 5 nor n.º 6 says whether days are working days: the days
  elapsed are inputs.
* Art. 3 (242/2018): the number of working hours in the course year is an input; practice gets the remainder.
* PROF art. 3: lengths in centimetres, heights in decimetres, areas in ares (1 ha = 100 a). Only the numeric
  limbs are encoded; "Inventário Florestal Nacional" criteria and the qualitative definitions are left out.
* PGF obligation: the ZIF exclusion (n.º 3) is read as applying to every exploração, public ones included.
  LVT: municipality and parish are strings matched against the lists of art. 41 n.º 2; Abrantes is split by
  parish exactly as listed.
* Vigência: "20 anos contados a partir da data da sua publicação" read as expiring on the 20th anniversary
  (2039-02-11); an earlier revision is a `Bool` input. Approval date (elaboração dos PGF) is a parameter: the DB
  does not give it, and it is distinct from the publication date used for vigência.

## Notes (not findings)
* Art. 7 n.º 4 b) (theory as second tie-breaker) is unreachable with the exact weighted mean: equal final grade
  and equal practice force equal theory (`tiebreak_theory_dead_exact`). It only bites because of the rounding to
  hundredths of n.º 2 (`tiebreak_theory_live_rounded`).
* No component minimum: a worker passes with 0 in theory if practice is ≥ 13,57 (`pass_with_zero_theory`).
* The four PROF definitions are textually identical in their numeric limbs; only the PGF thresholds differ, so
  the same 30 ha private holding needs a PGF in EDM / TMAD / LVT-25 but not in Algarve or LVT-100
  (`pgf_30ha_regional_split`).
* LVT art. 41 n.º 2: an Abrantes parish missing from both lists, or a region municipality in neither list, would
  have no private-holding PGF duty; the region's composition is not in the batch, so this is not checked.
* «Indicadores» articles: targets live in the Documento Estratégico (not in the DB): triaged.

## Findings
None.

## Left out
Art. 7 n.º 7-8 (publicity, reference to LTFP art. 46 and Portaria 233/2022), art. 3 n.º 2 (organisation by each
Entidade), qualitative definitions of PROF art. 3.
-/

namespace Law.Acts.Varios.P2015

open Law

/-! ## Portaria 242/2018 — entry course -/

/-- Source: Portaria 242/2018 [decreto] art. 1 (vigor 1900-01-01). The course runs inside the probationary period and lasts
one year: it starts no earlier than the probation and ends on the first anniversary of its start. -/
def courseEnd (start : Date) : Date := ⟨start.y + 1, start.m, start.d⟩

/-- Course plan: dates and hours. -/
structure CoursePlan where
  probationStart : Date
  courseStart : Date
  courseEndDate : Date
  yearHours : Nat
  theoryHours : Nat
  practiceHours : Nat
  deriving Repr

/-- Source: Portaria 242/2018 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Practical phase = the hours of the course year
left after the 150 hours of theory. -/
def practiceHoursDue (yearHours : Nat) : Nat := yearHours - 150

/-- Source: Portaria 242/2018 [anexo] art. 3 n.º 1 (vigor 1900-01-01). A plan complies when it lies inside the probation,
lasts one year, has exactly 150 h of theory and gives the remainder to practice. -/
def planCompliant (p : CoursePlan) : Prop :=
  p.probationStart ≤ p.courseStart ∧ p.courseEndDate = courseEnd p.courseStart ∧
  p.theoryHours = 150 ∧ p.practiceHours = practiceHoursDue p.yearHours ∧ 150 ≤ p.yearHours

/-- Grades of one worker, in hundredths of a valor (0..2000). -/
structure Grades where
  theory : Nat
  practice : Nat
  legalPreference : Bool
  concursoRank : Nat   -- position in the recruitment list, 1 = first
  deriving Repr

/-- Exact weighted mean, in ten-thousandths of a valor (30 % theory + 70 % practice). -/
def finalExact (g : Grades) : Nat := 30 * g.theory + 70 * g.practice

/-- Source: Portaria 242/2018 [anexo] art. 7 n.º 1 (vigor 2026-02-26). Final grade = 30 % theory + 70 % practice,
expressed in hundredths of a valor (n.º 2), rounded half up. -/
def finalGrade (g : Grades) : Nat := (finalExact g + 50) / 100

/-- Source: Portaria 242/2018 [anexo] art. 7 n.º 3 (vigor 2026-02-26). Passed iff the final grade is ≥ 9,5 valores. -/
def passed (g : Grades) : Bool := decide (950 ≤ finalGrade g)

/-- Source: Portaria 242/2018 [anexo] art. 7 n.º 4 (vigor 2026-02-26). `ranksAbove a b`: a is placed before b —
higher final grade; on a tie, legal preference; then higher practice, higher theory, better recruitment rank. -/
def ranksAbove (a b : Grades) : Bool :=
  if finalGrade a ≠ finalGrade b then finalGrade a > finalGrade b
  else if a.legalPreference ≠ b.legalPreference then a.legalPreference
  else if a.practice ≠ b.practice then a.practice > b.practice
  else if a.theory ≠ b.theory then a.theory > b.theory
  else a.concursoRank < b.concursoRank

/-- Source: Portaria 242/2018 [anexo] art. 7 n.º 5 (vigor 2026-02-26). The final list must be notified within eight days
(days elapsed is an input: trigger and day type are not stated). -/
def notifiedInTime (daysElapsed : Nat) : Bool := daysElapsed ≤ 8

/-- Source: Portaria 242/2018 [anexo] art. 7 n.º 6 (vigor 2026-02-26). Submission to homologation at most 10 days after the
hearing of the interested parties. -/
def homologationSubmittedInTime (daysAfterHearing : Nat) : Bool := daysAfterHearing ≤ 10

theorem finalGrade_le_20 (g : Grades) (ht : g.theory ≤ 2000) (hp : g.practice ≤ 2000) :
    finalGrade g ≤ 2000 := by
  unfold finalGrade finalExact; omega

/-- With exact arithmetic, the theory tie-breaker (n.º 4 b) can never be reached. -/
theorem tiebreak_theory_dead_exact (a b : Grades)
    (hf : finalExact a = finalExact b) (hp : a.practice = b.practice) : a.theory = b.theory := by
  unfold finalExact at hf; omega

/-- With rounding to hundredths it can. -/
theorem tiebreak_theory_live_rounded :
    let a : Grades := ⟨1000, 1000, false, 1⟩
    let b : Grades := ⟨1001, 1000, false, 2⟩
    finalGrade a = finalGrade b ∧ a.practice = b.practice ∧ a.theory ≠ b.theory ∧ ranksAbove b a = true := by
  decide

/-- No component minimum: zero in theory still passes with 13,57 in practice (exact mean 9,499, rounded to 9,50). -/
theorem pass_with_zero_theory : passed ⟨0, 1357, false, 1⟩ = true := by decide

/-- …and 13,56 is not enough. -/
theorem fail_with_zero_theory : passed ⟨0, 1356, false, 1⟩ = false := by decide

/-- Passing is monotone in each component. -/
theorem passed_mono (a b : Grades) (ht : a.theory ≤ b.theory) (hp : a.practice ≤ b.practice)
    (h : passed a = true) : passed b = true := by
  unfold passed finalGrade finalExact at *
  simp only [decide_eq_true_eq] at *
  omega

/-! ## PROF regulations of 2019 — shared definitions -/

/-- Numeric limbs common to the four PROF definitions articles. -/
def contiguousGeneric (gapWidthCm : Nat) : Bool := gapWidthCm ≤ 200

/-- «Manchas contínuas demasiado extensas»: continuous/contiguous eucalyptus and/or maritime pine ≥ 350 ha. -/
def excessivePatchGeneric (areaAres : Nat) : Bool := areaAres ≥ 350 * 100

/-- «Povoamentos florestais» numeric test (cover %, height at maturity in dm, area in ares, width in m). -/
def povoamentoGeneric (coverPct heightDm areaAres widthM : Nat) : Bool :=
  coverPct ≥ 10 && heightDm > 50 && areaAres ≥ 50 && widthM ≥ 20

/-- Numeric definitions of one PROF. -/
structure ProfDefs where
  contiguous : Nat → Bool
  excessivePatch : Nat → Bool
  povoamento : Nat → Nat → Nat → Nat → Bool

/-- Source: Portaria 53/2019 [anexo] art. 3 (vigor 1900-01-01). PROF Algarve: contiguity (gap ≤ 2 m), excessive patch
(≥ 350 ha), povoamento (cover ≥ 10 %, height > 5 m, area ≥ 0,5 ha, width ≥ 20 m). -/
def algDefs : ProfDefs := ⟨contiguousGeneric, excessivePatchGeneric, povoamentoGeneric⟩

/-- Source: Portaria 52/2019 [anexo] art. 3 (vigor 1900-01-01). PROF LVT: same numeric definitions (2 m, 350 ha,
10 % / 5 m / 0,5 ha / 20 m). -/
def lvtDefs : ProfDefs := ⟨contiguousGeneric, excessivePatchGeneric, povoamentoGeneric⟩

/-- Source: Portaria 58/2019 [anexo] art. 3 (vigor 1900-01-01). PROF EDM: same numeric definitions (2 m, 350 ha,
10 % / 5 m / 0,5 ha / 20 m). -/
def edmDefs : ProfDefs := ⟨contiguousGeneric, excessivePatchGeneric, povoamentoGeneric⟩

/-- Source: Portaria 57/2019 [anexo] art. 3 (vigor 1900-01-01). PROF TMAD: same numeric definitions (2 m, 350 ha,
10 % / 5 m / 0,50 ha / 20 m). -/
def tmadDefs : ProfDefs := ⟨contiguousGeneric, excessivePatchGeneric, povoamentoGeneric⟩

/-! ## PGF obligation -/

inductive Ownership | publico | comunitario | privado
  deriving DecidableEq, Repr

structure Exploracao where
  ownership : Ownership
  areaAres : Nat
  coveredByZifPgf : Bool
  deriving Repr

/-- Generic rule: public/community always; private from `thresholdHa` (none if `none`); ZIF-PGF exclusion. -/
def pgfRequiredGeneric (thresholdHa : Option Nat) (e : Exploracao) : Bool :=
  !e.coveredByZifPgf &&
  match e.ownership with
  | .publico | .comunitario => true
  | .privado => match thresholdHa with
    | some t => decide (e.areaAres ≥ t * 100)
    | none => false

/-- Source: Portaria 53/2019 [anexo] art. 24 (vigor 1900-01-01). PROF Algarve: public/community holdings, private ≥ 50 ha,
unless bound by the ZIF's PGF. -/
def algPgfRequired (e : Exploracao) : Bool := pgfRequiredGeneric (some 50) e

/-- Source: Portaria 58/2019 [anexo] art. 44 (vigor 1900-01-01). PROF EDM: public/community holdings, private ≥ 20 ha,
unless bound by the ZIF's PGF. -/
def edmPgfRequired (e : Exploracao) : Bool := pgfRequiredGeneric (some 20) e

/-- Source: Portaria 57/2019 [anexo] art. 36 (vigor 1900-01-01). PROF TMAD: public/community holdings, private ≥ 20 ha,
unless bound by the ZIF's PGF. -/
def tmadPgfRequired (e : Exploracao) : Bool := pgfRequiredGeneric (some 20) e

def lvt25Municipalities : List String :=
  ["Alcanena", "Alcobaça", "Alenquer", "Amadora", "Arruda dos Vinhos", "Bombarral", "Cadaval",
   "Caldas da Rainha", "Cascais", "Entroncamento", "Ferreira do Zêzere", "Lisboa", "Loures", "Lourinhã", "Mação",
   "Mafra", "Nazaré", "Odivelas", "Óbidos", "Oeiras", "Ourém", "Peniche", "Rio Maior", "Santarém", "Sardoal",
   "Sintra", "Sobral de Monte Agraço", "Tomar", "Torres Novas", "Torres Vedras", "Vila Franca de Xira",
   "Vila Nova da Barquinha"]

def lvt25AbrantesParishes : List String :=
  ["Carvalhal", "Fontes", "Martinchel", "Mouriscas", "Rio de Moinhos",
   "União das Freguesias de Abrantes - São Vicente e São João - Alferrarede",
   "União das Freguesias de Aldeia do Mato e Souto"]

def lvt100Municipalities : List String :=
  ["Alcochete", "Almada", "Almeirim", "Alpiarça", "Azambuja", "Barreiro", "Benavente", "Cartaxo", "Chamusca",
   "Constância", "Coruche", "Golegã", "Moita", "Montijo", "Palmela", "Salvaterra de Magos", "Seixal", "Sesimbra",
   "Setúbal"]

def lvt100AbrantesParishes : List String :=
  ["Bemposta", "Pego", "Tramagal", "União das Freguesias de Alvega e Concavada",
   "União das Freguesias de São Facundo e Vale das Mós",
   "União das Freguesias de São Miguel do Rio Torto e Rossio ao Sul do Tejo"]

/-- Source: Portaria 52/2019 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Private-holding threshold in LVT: 25 ha or 100 ha
by municipality (Abrantes by parish); `none` outside both lists. -/
def lvtThreshold (municipio freguesia : String) : Option Nat :=
  if municipio = "Abrantes" then
    if freguesia ∈ lvt25AbrantesParishes then some 25
    else if freguesia ∈ lvt100AbrantesParishes then some 100 else none
  else if municipio ∈ lvt25Municipalities then some 25
  else if municipio ∈ lvt100Municipalities then some 100 else none

/-- Source: Portaria 52/2019 [anexo] art. 41 (vigor 1900-01-01). PROF LVT: public/community holdings, private holdings
above the local threshold, unless bound by the ZIF's PGF. -/
def lvtPgfRequired (municipio freguesia : String) (e : Exploracao) : Bool :=
  pgfRequiredGeneric (lvtThreshold municipio freguesia) e

theorem lists_disjoint :
    (lvt25Municipalities.all fun m => !(lvt100Municipalities.contains m)) = true ∧
    (lvt25AbrantesParishes.all fun m => !(lvt100AbrantesParishes.contains m)) = true := by decide

/-- A ZIF-bound holding never needs its own PGF, even if public. -/
theorem zif_excludes (t : Option Nat) (e : Exploracao) (h : e.coveredByZifPgf = true) :
    pgfRequiredGeneric t e = false := by
  simp [pgfRequiredGeneric, h]

/-- Monotone in area. -/
theorem pgf_mono_area (t : Option Nat) (e : Exploracao) (a : Nat) (ha : e.areaAres ≤ a)
    (h : pgfRequiredGeneric t e = true) : pgfRequiredGeneric t { e with areaAres := a } = true := by
  unfold pgfRequiredGeneric at *
  cases hz : e.coveredByZifPgf <;> simp_all
  cases ho : e.ownership <;> simp_all
  cases t <;> simp_all
  omega

/-- The same private 30 ha holding: PGF in EDM, TMAD and LVT-25 municipalities, not in Algarve nor LVT-100. -/
theorem pgf_30ha_regional_split :
    let e : Exploracao := ⟨.privado, 3000, false⟩
    edmPgfRequired e = true ∧ tmadPgfRequired e = true ∧ lvtPgfRequired "Sintra" "" e = true ∧
    algPgfRequired e = false ∧ lvtPgfRequired "Setúbal" "" e = false ∧
    lvtPgfRequired "Abrantes" "Pego" e = false ∧ lvtPgfRequired "Abrantes" "Fontes" e = true := by
  decide

/-! ## Vigência and transitional effect of existing PGF -/

/-- Publication date of the four PROF portarias (DR n.º 29/2019, Série I, 2019-02-11). -/
def profPublication : Date := ⟨2019, 2, 11⟩

def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- PROF in force on `d`: published, not yet replaced, before the 20th anniversary of publication. -/
def profInForceGeneric (replaced : Bool) (d : Date) : Bool :=
  !replaced && decide (profPublication ≤ d) && decide (d < addYears profPublication 20)

/-- Source: Portaria 53/2019 [anexo] art. 30 (vigor 1900-01-01). PROF Algarve: at most 20 years from publication. -/
def algInForce (replaced : Bool) (d : Date) : Bool := profInForceGeneric replaced d
/-- Source: Portaria 52/2019 [anexo] art. 47 (vigor 1900-01-01). PROF LVT: at most 20 years from publication. -/
def lvtInForce (replaced : Bool) (d : Date) : Bool := profInForceGeneric replaced d
/-- Source: Portaria 58/2019 [anexo] art. 50 (vigor 1900-01-01). PROF EDM: at most 20 years from publication. -/
def edmInForce (replaced : Bool) (d : Date) : Bool := profInForceGeneric replaced d
/-- Source: Portaria 57/2019 [anexo] art. 42 (vigor 1900-01-01). PROF TMAD: at most 20 years from publication. -/
def tmadInForce (replaced : Bool) (d : Date) : Bool := profInForceGeneric replaced d

/-- An existing PGF not yet revised keeps effect only before the 3rd anniversary of the PROF's approval;
a revised one (n.º 1) is unaffected by this limit. -/
def pgfEffectiveGeneric (approval : Date) (revised : Bool) (d : Date) : Bool :=
  revised || decide (d < addYears approval 3)

/-- Source: Portaria 53/2019 [anexo] art. 32 (vigor 1900-01-01). Unrevised PGF effects last at most 3 years after approval
of the PROF Algarve. -/
def algPgfEffective (approval : Date) (revised : Bool) (d : Date) : Bool := pgfEffectiveGeneric approval revised d
/-- Source: Portaria 52/2019 [anexo] art. 49 (vigor 1900-01-01). Unrevised PGF effects last at most 3 years after approval
of the PROF LVT. -/
def lvtPgfEffective (approval : Date) (revised : Bool) (d : Date) : Bool := pgfEffectiveGeneric approval revised d
/-- Source: Portaria 58/2019 [anexo] art. 52 (vigor 1900-01-01). Unrevised PGF effects last at most 3 years after approval
of the PROF EDM. -/
def edmPgfEffective (approval : Date) (revised : Bool) (d : Date) : Bool := pgfEffectiveGeneric approval revised d
/-- Source: Portaria 57/2019 [anexo] art. 44 (vigor 1900-01-01). Unrevised PGF effects last at most 3 years after approval
of the PROF TMAD. -/
def tmadPgfEffective (approval : Date) (revised : Bool) (d : Date) : Bool := pgfEffectiveGeneric approval revised d

theorem prof_expires_2039 :
    profInForceGeneric false ⟨2039, 2, 10⟩ = true ∧ profInForceGeneric false ⟨2039, 2, 11⟩ = false := by decide

/-- If the PROF was approved no later than its publication year, the 3-year window for unrevised PGF closes
well inside the PROF's maximum life. -/
theorem pgf_window_inside_prof (approval : Date) (hy : approval.y ≤ 2019) (hm : approval.m ≤ 12)
    (hd : approval.d ≤ 31) : addYears approval 3 < addYears profPublication 20 := by
  show (addYears approval 3).key < (addYears profPublication 20).key
  simp only [addYears, Date.key, profPublication]
  omega

end Law.Acts.Varios.P2015
