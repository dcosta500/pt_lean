import Law.Common

/-!
# Portaria 223-A/2018 (basic education: curriculum and assessment), batch 007

## Articles formalized
art. 8 (management of the weekly load per curriculum component: redistribution of 0 % to 25 % of the component
total, no discipline suppressed, exception for specialized artistic training, annual time = weekly load × school
weeks, leftover fractions reused), 12 (PLNM: eligibility, proficiency levels, who attends PLNM instead of Português,
groups of at least 8 (levels zero / A1) or 10 (A1, A2, B1), otherwise in class; progressive integration window;
minutes per cycle 480 / 450 / 350; descriptive assessment; staying up to two school years in A1, A2, B1),
14 (bilingual education: LGP replaces Português, English exemption up to the end of the 2.º ciclo unless the school
decides otherwise), 24 (self-proposed candidates to provas de equivalência à frequência, alíneas a) to j) and n.º 3;
no such prova where a prova final exists; compulsory oral component; weighted average on 0–100),
26 (ModA tests: 4.º and 6.º anos, compulsory, director exemptions of n.os 8 to 10, artistic courses restricted to
the disciplines attended), 32 (transition and approval: Não Aprovado conditions of n.º 6, n.º 7 provas finais,
excluded disciplines of n.º 8, retention only after follow-up, no retention in the 1.º ano except n.º 4),
33 (faster progression: 1.º ciclo concluded at 9, one early transition in 2.º/3.º ciclos, approvals required),
34 (special classification: 2.º-period reference, PEA obligation, CAF = (CF + PEA)/2, 9.º ano CFD and the
"below level 3" replacement of n.º 10, parental options of n.º 11), 35 n.º 6 (new meeting within 48 hours),
37 (review requests: 3 working days from the next working day, liminar rejection, 5-day meeting, 30-day reply,
5-day hierarchical appeal only for vício de forma), 39 (artistic training: progression independent of school-year
retention, level < 3 blocks only that discipline), 41 (provas globais: weight ≤ 50 %, compulsory in the listed
disciplines, information posted by the end of December), 42 (certification: artistic course completion needs
level ≥ 3 in every artistic discipline; supletivo diploma; basic certification independent of artistic completion).

Triaged: none.

## Modelling choices and readings
* School years are `Nat` (1..9); cycles are 1..3. Grades of the 2.º/3.º ciclos are levels 1..5; 1.º ciclo
  grades are reduced to "Insuficiente or not" (`Bool`).
* Working days in art. 37 are counted as indices on a working-day calendar (holidays are outside the DB text).
* Judgement calls ("adequado", "considere", pedagogical decisions, deliberations) are `Bool` inputs.
* Art. 30 n.º 1 (outside the batch, read from the DB in this session) gives CFD = (7CIF + 3CP)/10 "com
  arredondamento às unidades"; we round half up (`cfdArt30`).
* Art. 34 n.º 7 CAF = (CF + PEA)/2 states no rounding: we keep `2 × CAF` exact (`cafTimesTwo`).
* Art. 24 n.º 9: the weights are in annexes ix to xii (not used); we keep the weighted sum and the weight total.
* Art. 33 n.º 3: "depois de obtida a concordância do encarregado de educação" is read as applying to both n.º 1
  and n.º 2 (the EMAEI parecer only to n.º 1).

## Findings
* `n34_cfd_not_monotone`, `n34_lower_cf_better` (depends on the reading): art. 34 n.os 9–10 with
  art. 30 n.º 1. In the 9.º ano, for a student who attended only one period, a period grade below
  level 3 «não é considerada para o cálculo da classificação final de disciplina» and the final
  grade becomes the prova final grade, while a grade ≥ 3 is averaged 70/30 with it. So a lower
  period grade can give a strictly higher final grade: CF 2 and CP 5 gives 5, CF 4 and CP 5 gives 4.
  If n.º 10 was not meant to put a student with a better period grade behind, this is a slip of the
  rule. If it is a choice to protect the student whose only period grade is negative, the difference
  is the price of that choice and the defect disappears.

## Notes (not findings)
* Art. 37 n.º 3 speaks of "o prazo fixado no número anterior" but the deadline is in n.º 1; n.º 2 itself refers to
  the requests of n.º 1, so the rule is unaffected.
* Art. 32 n.º 6 a) ii) names only "Português" while a) i) names "Português ou PLNM ou PL2"; art. 12 n.º 6 makes PLNM
  equivalent to Português, so we treat them as one discipline kind.
* Art. 34 n.º 3 covers the 2.º and 3.º anos and n.º 4 the 4.º ano onwards; the 1.º ano is not covered, which is
  harmless because art. 32 n.º 9 excludes retention in the 1.º ano.
* Art. 12 n.º 6 b) does not list level zero, so a group mixing level zero with A2 or B1 never qualifies as a
  separate group (`n12_zero_with_A2_in_class`); this is a design choice, not an inconsistency.
* In the 1.º ciclo three Insuficientes outside Português and Matemática do not cause Não Aprovado, while in the
  2.º/3.º ciclos three negative levels anywhere do (`n32_cycle_asymmetry`).

## Left out
Annex tables (curricular matrices, prova components and weights), the content of DGE guidance and despachos.
-/

namespace Law.Acts.Portaria_223_A_2018.P007

def sumL (l : List Nat) : Nat := l.foldr (· + ·) 0

/-! ## Art. 8 — weekly load management -/

/-- Source: Portaria 223-A/2018 [decreto] art. 8 n.º 3 (vigor 2025-02-08). Minutes moved into disciplines (sum of the increases over the base). -/
def movedMinutes : List Nat → List Nat → Nat
  | b :: bs, n :: ns => (n - b) + movedMinutes bs ns
  | _, _ => 0

/-- Source: Portaria 223-A/2018 [decreto] art. 8 n.º 3 (vigor 2025-02-08). A redistribution within one curriculum component (n.º 4): same disciplines and same total, at most 25 % of the component total moved; n.º 6 no discipline suppressed; n.º 7 no redistribution in specialized artistic training of the Cursos Básicos. -/
def validRedistribution (specializedArtistic : Bool) (base new : List Nat) : Bool :=
  base.length == new.length && sumL new == sumL base &&
  ((base.zip new).all fun p => p.1 == 0 || p.2 > 0) &&
  (if specializedArtistic then base == new
   else decide (movedMinutes base new * 100 ≤ 25 * sumL base))

/-- Source: Portaria 223-A/2018 [decreto] art. 8 n.º 8 (vigor 2025-02-08). Annual time per component = total weekly load of the component × number of school weeks. -/
def annualTime (weeklyMinutes schoolWeeks : Nat) : Nat := weeklyMinutes * schoolWeeks

/-- Source: Portaria 223-A/2018 [decreto] art. 8 n.º 8 (vigor 2025-02-08). Compliance: the scheduled annual time of the component (including leftover fractions reused under n.º 9) covers the required annual time. -/
def annualCompliant (scheduledAnnual weeklyMinutes schoolWeeks : Nat) : Bool :=
  decide (annualTime weeklyMinutes schoolWeeks ≤ scheduledAnnual)

/-- A valid redistribution preserves the weekly component total, hence the annual time of n.º 8. -/
theorem n8_redistribution_keeps_annual (art : Bool) (base new : List Nat) (w : Nat)
    (h : validRedistribution art base new = true) :
    annualTime (sumL new) w = annualTime (sumL base) w := by
  simp only [validRedistribution, Bool.and_eq_true, beq_iff_eq] at h
  rw [h.1.1.2]

/-! ## Art. 12 — Português Língua Não Materna -/

inductive PLNMLevel | zero | A1 | A2 | B1 | B2 | C1
  deriving DecidableEq, Repr

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 1 (vigor 2025-02-08). Eligibility for PLNM: Portuguese is not the mother tongue, or it was not the language of schooling and the school considers PLNM the most adequate offer. -/
def plnmEligible (motherTongueNotPT notSchooledInPT schoolConsidersAdequate : Bool) : Bool :=
  motherTongueNotPT || (notSchooledInPT && schoolConsidersAdequate)

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 6 (vigor 2025-02-08). Levels zero, A1, A2 and B1 attend PLNM as equivalent to Português; n.º 7 B2 and C1 attend Português. -/
def attendsPLNM : PLNMLevel → Bool
  | .B2 | .C1 => false
  | _ => true

inductive PLNMSetting | groupMin8 | groupMin10 | inClass
  deriving DecidableEq, Repr

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 6 a) (vigor 2025-02-08). Group of at least eight students, all of level zero and/or A1. -/
def groupA (g : List PLNMLevel) : Bool :=
  decide (8 ≤ g.length) && g.all fun l => l == .zero || l == .A1

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 6 b) (vigor 2025-02-08). Group of at least ten students, levels A1, A2, B1 possibly mixed. -/
def groupB (g : List PLNMLevel) : Bool :=
  decide (10 ≤ g.length) && g.all fun l => l == .A1 || l == .A2 || l == .B1

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 6 c) (vigor 2025-02-08). Setting of a proposed PLNM group: a), else b), else in the class during Português lessons. -/
def plnmSetting (g : List PLNMLevel) : PLNMSetting :=
  if groupA g then .groupMin8 else if groupB g then .groupMin10 else .inClass

/-- A level-zero student grouped with any A2 or B1 student never forms a separate group. -/
theorem n12_zero_with_A2_in_class (g : List PLNMLevel) (hz : PLNMLevel.zero ∈ g)
    (h2 : PLNMLevel.A2 ∈ g ∨ PLNMLevel.B1 ∈ g) : plnmSetting g = .inClass := by
  have hA : groupA g = false := by
    cases h : groupA g with
    | false => rfl
    | true =>
      simp only [groupA, Bool.and_eq_true, List.all_eq_true] at h
      rcases h2 with h2 | h2 <;> have := h.2 _ h2 <;> simp at this
  have hB : groupB g = false := by
    cases h : groupB g with
    | false => rfl
    | true =>
      simp only [groupB, Bool.and_eq_true, List.all_eq_true] at h
      have := h.2 _ hz; simp at this
  simp [plnmSetting, hA, hB]

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 11 (vigor 2025-02-08). Progressive integration applies in the school year of entry, and in the following one if entry was in the last six months of the previous school year. -/
def progressiveIntegrationApplies (entryYear year : Nat) (enteredInLastSixMonths : Bool) : Bool :=
  year == entryYear || (enteredInLastSixMonths && year == entryYear + 1)

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 12 (vigor 2025-02-08). Minutes of the disciplines attended during progressive integration, per cycle. -/
def integrationMinutes : Nat → Option Nat
  | 1 => some 480
  | 2 => some 450
  | 3 => some 350
  | _ => none

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 9 (vigor 2025-02-08). Newly arrived students at level zero, A1 or A2 may get access responses (support measures, adapted internal/external assessment); n.º 15 descriptive assessment for the same levels. -/
def newcomerResponsesAvailable (newlyArrived : Bool) (l : PLNMLevel) : Bool :=
  newlyArrived && (l == .zero || l == .A1 || l == .A2)

/-- Source: Portaria 223-A/2018 [decreto] art. 12 n.º 17 (vigor 2025-02-08). A positive grade does not force level transition: a student may stay up to two school years in A1, A2 or B1. -/
def mayRemainAtLevel (l : PLNMLevel) (yearsAtLevel : Nat) : Bool :=
  (l == .A1 || l == .A2 || l == .B1) && decide (yearsAtLevel < 2)

/-! ## Art. 14 — bilingual education -/

/-- Source: Portaria 223-A/2018 [decreto] art. 14 n.º 3 (vigor 1900-01-01). In reference schools for bilingual education LGP replaces Português (n.º 4: plus Português Língua Segunda). -/
def attendsPortugues (lgpFirstLanguage : Bool) : Bool := !lgpFirstLanguage

/-- Source: Portaria 223-A/2018 [decreto] art. 14 n.º 4 (vigor 1900-01-01). LGP-L1 students are exempt from English up to the end of the 2.º ciclo; n.º 5 the school, with the parents, may decide they start it. -/
def attendsEnglish (lgpFirstLanguage : Bool) (cycle : Nat) (schoolDecidesStart : Bool) : Bool :=
  if lgpFirstLanguage && cycle ≤ 2 then schoolDecidesStart else true

/-! ## Art. 24 — provas de equivalência à frequência -/

structure PEFCandidate where
  schoolYear : Nat
  ageAtEndOfSchoolYear : Nat
  outsideCompulsory : Bool
  attendingSchool : Bool
  annulledBy5thWorkingDayOf3rdTerm : Bool
  approvedFinalSummative : Bool
  admissibleInternalPF1 : Bool          -- e)
  satPF1AsInternalNotApproved : Bool    -- f)
  retainedAbsencesAB : Bool             -- g): art. 21 n.º 4 a) or b) Estatuto do Aluno
  retainedAbsencesB : Bool              -- h): art. 21 n.º 4 b)
  artisticTerminalWithoutApproval : Bool  -- i)
  artisticNeverEnrolledWantsToConclude : Bool -- j)
  individualOrHomeSchooling : Bool      -- n.º 3

/-- Source: Portaria 223-A/2018 [decreto] art. 24 n.º 2 (vigor 2022-02-06). Self-proposed candidates, alíneas a) to j), and n.º 3 individual and home schooling. -/
def autoproposto (c : PEFCandidate) : Bool :=
  (c.outsideCompulsory && !c.attendingSchool) ||                                        -- a)
  (c.outsideCompulsory && (5 ≤ c.schoolYear && c.schoolYear ≤ 9) &&
     c.annulledBy5thWorkingDayOf3rdTerm) ||                                              -- b)
  (c.schoolYear == 4 && decide (14 ≤ c.ageAtEndOfSchoolYear) && !c.approvedFinalSummative) || -- c)
  (c.schoolYear == 6 && decide (16 ≤ c.ageAtEndOfSchoolYear) && !c.approvedFinalSummative) || -- d)
  (c.schoolYear == 9 && !c.admissibleInternalPF1) ||                                     -- e)
  c.satPF1AsInternalNotApproved ||                                                       -- f)
  (((c.schoolYear == 4 && decide (14 ≤ c.ageAtEndOfSchoolYear)) ||
    (c.schoolYear == 6 && decide (16 ≤ c.ageAtEndOfSchoolYear))) && c.retainedAbsencesAB) || -- g)
  (c.schoolYear == 9 && c.retainedAbsencesB) ||                                          -- h)
  c.artisticTerminalWithoutApproval || c.artisticNeverEnrolledWantsToConclude ||        -- i), j)
  c.individualOrHomeSchooling                                                            -- n.º 3

/-- Source: Portaria 223-A/2018 [decreto] art. 24 n.º 4 (vigor 2022-02-06). A prova de equivalência exists only in terminal years of a cycle (n.º 1) and only where there is no prova final. -/
def pefHeld (schoolYear : Nat) (disciplineHasProvaFinal : Bool) : Bool :=
  (schoolYear == 4 || schoolYear == 6 || schoolYear == 9) && !disciplineHasProvaFinal

/-- Source: Portaria 223-A/2018 [decreto] art. 24 n.º 7 (vigor 2022-02-06). Português, PLNM and foreign languages must include an oral component. -/
def oralRequired (isPortuguesOrPLNMOrForeignLanguage : Bool) : Bool := isPortuguesOrPLNMOrForeignLanguage

/-- Source: Portaria 223-A/2018 [decreto] art. 24 n.º 9 (vigor 2022-02-06). Multi-component prova: weighted sum of component scores (0–100); the classification is this sum divided by the total weight (n.º 10: it is the final grade). -/
def weightedSum : List (Nat × Nat) → Nat
  | [] => 0
  | (score, w) :: cs => score * w + weightedSum cs

def totalWeight : List (Nat × Nat) → Nat
  | [] => 0
  | (_, w) :: cs => w + totalWeight cs

/-- The weighted average stays on the 0–100 scale. -/
theorem n24_average_bounded (cs : List (Nat × Nat)) (h : ∀ c ∈ cs, c.1 ≤ 100) :
    weightedSum cs ≤ 100 * totalWeight cs := by
  induction cs with
  | nil => simp [weightedSum, totalWeight]
  | cons c cs ih =>
    obtain ⟨s, w⟩ := c
    have hs : s ≤ 100 := h _ (List.mem_cons_self ..)
    have ih' := ih (fun c hc => h c (List.mem_cons_of_mem _ hc))
    simp only [weightedSum, totalWeight]
    have : s * w ≤ 100 * w := Nat.mul_le_mul_right w hs
    rw [Nat.mul_add]; omega

/-! ## Art. 26 — ModA -/

inductive Offer | geral | artistico | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 223-A/2018 [decreto] art. 26 n.º 4 (vigor 2025-02-08). ModA in the 4.º and 6.º anos, compulsory for all (n.º 5 also individual/home schooling), unless the director decides otherwise under n.º 8 (other offers), n.º 9 (PLNM zero/initiation) or n.º 10 (significant curricular adaptations, parents heard), always on a CP parecer. -/
def sitsModA (schoolYear : Nat) (offer : Offer) (plnmZeroOrInitiation significantAdaptations : Bool)
    (directorExempts cpParecer parentsHeard : Bool) : Bool :=
  let exemptionGround :=
    offer == .outra || plnmZeroOrInitiation || (significantAdaptations && parentsHeard)
  (schoolYear == 4 || schoolYear == 6) && !(exemptionGround && directorExempts && cpParecer)

/-- Without one of the grounds of n.os 8 to 10, the director cannot exempt. -/
theorem n26_no_ground_must_sit (y : Nat) (hy : y = 4 ∨ y = 6) (o : Offer) (ho : o ≠ .outra)
    (d c p : Bool) : sitsModA y o false false d c p = true := by
  cases o <;> simp_all [sitsModA] <;> omega

/-- Source: Portaria 223-A/2018 [decreto] art. 26 n.º 6 d) (vigor 2025-02-08). Global and per-dimension ModA scores lie on 0–100. -/
def modaScoreValid (s : Nat) : Bool := decide (s ≤ 100)

/-! ## Art. 32 — transition and approval -/

inductive DiscKind
  | portugues   -- Português, PLNM or PL2
  | matematica
  | other
  | excluded    -- n.º 8: EMR, Oferta Complementar, Apoio ao Estudo (1.º ciclo)
  deriving DecidableEq, Repr

/-- A discipline with a negative result (Insuficiente in the 1.º ciclo, level < 3 in the 2.º/3.º ciclos). -/
abbrev Result := DiscKind × Bool

def failedIn (k : DiscKind) (rs : List Result) : Bool := rs.any fun r => r.1 == k && r.2

def countFailed (p : DiscKind → Bool) (rs : List Result) : Nat := (rs.filter fun r => p r.1 && r.2).length

/-- Source: Portaria 223-A/2018 [decreto] art. 32 n.º 6 a) (vigor 1900-01-01). 1.º ciclo Não Aprovado: Insuficiente in Português and Matemática, or in one of them plus two of the remaining disciplines (n.º 8 excluded). -/
def naoAprovado1 (rs : List Result) : Bool :=
  (failedIn .portugues rs && failedIn .matematica rs) ||
  ((failedIn .portugues rs || failedIn .matematica rs) && decide (2 ≤ countFailed (· == .other) rs))

/-- Source: Portaria 223-A/2018 [decreto] art. 32 n.º 6 b) (vigor 1900-01-01). 2.º/3.º ciclos Não Aprovado: below level 3 in Português and Matemática, or in three or more disciplines (n.º 8 excluded). -/
def naoAprovado23 (rs : List Result) : Bool :=
  (failedIn .portugues rs && failedIn .matematica rs) ||
  decide (3 ≤ countFailed (· != .excluded) rs)

/-- Source: Portaria 223-A/2018 [decreto] art. 32 n.º 6 (vigor 1900-01-01). End of cycle (4.º, 6.º, 9.º anos): approval, with n.º 7 (no provas finais in the 9.º ano means not approved) and n.º 4 (retention for absences, art. 21 n.º 4 a)/b) Lei 51/2012). -/
def aprovadoFimCiclo (schoolYear : Nat) (rs : List Result) (satProvasFinais retainedForAbsences : Bool) : Bool :=
  !retainedForAbsences &&
  (if schoolYear == 4 then !naoAprovado1 rs
   else !naoAprovado23 rs && (schoolYear != 9 || satProvasFinais))

/-- Source: Portaria 223-A/2018 [decreto] art. 32 n.º 9 (vigor 1900-01-01). Non-terminal years: transition unless retention under n.º 4, or a pedagogical retention decision (n.º 5) taken after follow-up with support measures (n.º 3); none in the 1.º ano except n.º 4. -/
def transita (schoolYear : Nat) (retainedForAbsences retentionDecision followUpWithSupport : Bool) : Bool :=
  if retainedForAbsences then false
  else if schoolYear == 1 then true
  else !(retentionDecision && followUpWithSupport)

/-- Excluded disciplines (n.º 8) never count. -/
theorem n32_excluded_irrelevant (rs : List Result) :
    naoAprovado23 ((.excluded, true) :: rs) = naoAprovado23 rs ∧
    naoAprovado1 ((.excluded, true) :: rs) = naoAprovado1 rs := by
  have h1 : (DiscKind.excluded == DiscKind.portugues) = false := rfl
  have h2 : (DiscKind.excluded == DiscKind.matematica) = false := rfl
  have h3 : (DiscKind.excluded == DiscKind.other) = false := rfl
  simp [naoAprovado23, naoAprovado1, failedIn, countFailed, h1, h2, h3]

/-- Three negative results outside Português and Matemática: approved in the 1.º ciclo, not in the 2.º/3.º. -/
theorem n32_cycle_asymmetry :
    let rs : List Result := [(.portugues, false), (.matematica, false), (.other, true), (.other, true), (.other, true)]
    naoAprovado1 rs = false ∧ naoAprovado23 rs = true := by decide

/-- No retention in the 1.º ano without the absence ground of n.º 4. -/
theorem n32_first_year (d f : Bool) : transita 1 false d f = true := by simp [transita]

/-! ## Art. 33 — faster progression -/

/-- Source: Portaria 223-A/2018 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Approvals for faster progression: CP deliberation on proposal of the class teacher/council, parents' agreement, and for n.º 1 also the EMAEI parecer and exceptional capacity with adequate maturity. -/
def fastProgressionAuthorized (underN1 exceptionalCapacity adequateMaturity cpDeliberation proposal
    emaeiParecer parentsAgree : Bool) : Bool :=
  cpDeliberation && proposal && parentsAgree &&
  (!underN1 || (exceptionalCapacity && adequateMaturity && emaeiParecer))

/-- Source: Portaria 223-A/2018 [decreto] art. 33 n.º 1 a) (vigor 1900-01-01). Concluding the 1.º ciclo at 9: the student turns 9 by 31 December of the calendar year of conclusion. -/
def mayConclude1stCycleAt9 (birthYear conclusionCalendarYear : Nat) : Bool :=
  decide (birthYear + 9 ≤ conclusionCalendarYear)

/-- Source: Portaria 223-A/2018 [decreto] art. 33 n.º 1 b) (vigor 1900-01-01). Early transition within the school year: only once over the 2.º and 3.º ciclos. -/
def mayTransitEarly (cycle earlyTransitionsUsed : Nat) : Bool :=
  (cycle == 2 || cycle == 3) && earlyTransitionsUsed == 0

/-- Source: Portaria 223-A/2018 [decreto] art. 33 n.º 2 (vigor 1900-01-01). A student retained in a non-terminal year who shows end-of-cycle learnings may still conclude the cycle in its normal number of years (n.º 4: other cycle requirements remain). -/
def mayRecoverRetention (retainedInNonTerminalYear showsEndOfCycleLearnings authorized : Bool) : Bool :=
  retainedInNonTerminalYear && showsEndOfCycleLearnings && authorized

/-! ## Art. 34 — special classification situations -/

/-- Source: Portaria 223-A/2018 [decreto] art. 30 n.º 1 (vigor 1900-01-01). CFD = (7 CIF + 3 CP)/10 rounded to units (half up). -/
def cfdArt30 (cif cp : Nat) : Nat := (7 * cif + 3 * cp + 5) / 10

/-- Source: Portaria 223-A/2018 [decreto] art. 34 n.º 10 (vigor 2025-05-08). 9.º ano, one period attended, discipline with prova final: the period grade is the CIF (n.º 9), but if below level 3 the CFD is the prova final grade. -/
def cfdOnePeriod (cf cp : Nat) : Nat := if cf < 3 then cp else cfdArt30 cf cp

/-- Finding (depends on the reading): a lower period grade can give a strictly higher final grade.
It is a slip if n.º 10 was not meant to have that effect, and not a defect if it is a choice to
protect the student with a negative period grade. -/
theorem n34_cfd_not_monotone : cfdOnePeriod 2 5 = 5 ∧ cfdOnePeriod 4 5 = 4 := by decide

/-- Finding (depends on the reading, as `n34_cfd_not_monotone`): for every prova final grade of 4 or
5, a period grade of 2 beats a period grade of 3. -/
theorem n34_lower_cf_better : ∀ cp, 4 ≤ cp → cp ≤ 5 → cfdOnePeriod 3 cp < cfdOnePeriod 2 cp := by
  intro cp h1 h2
  have : cp = 4 ∨ cp = 5 := by omega
  rcases this with rfl | rfl <;> decide

/-- Source: Portaria 223-A/2018 [decreto] art. 34 n.º 7 (vigor 2025-05-08). CAF = (CF + PEA)/2, kept doubled because no rounding is stated. -/
def cafTimesTwo (cf pea : Nat) : Nat := cf + pea

/-- Source: Portaria 223-A/2018 [decreto] art. 34 n.º 4 (vigor 2025-05-08). PEA required: 4.º ano or 2.º/3.º ciclos (years 4..9), only one period attended for proven prolonged illness or legal impediment, except disciplines with a 9.º-ano prova final; n.º 5 the teacher may still produce a classification that dispenses it. n.º 3: in the 2.º and 3.º anos the class teacher decides instead. -/
def peaRequired (schoolYear : Nat) (onlyOnePeriodJustified disciplineHasProvaFinal teacherDispenses : Bool) : Bool :=
  (4 ≤ schoolYear && schoolYear ≤ 9) && onlyOnePeriodJustified &&
  !(schoolYear == 9 && disciplineHasProvaFinal) && !teacherDispenses

/-- Source: Portaria 223-A/2018 [decreto] art. 34 n.º 1 (vigor 2025-05-08). No 3.º-period elements because of the school alone or justified absence (prolonged illness / legal impediment): the 2.º-period grade is the reference. -/
def referenceGrade (noThirdPeriodElements schoolFaultOrJustified : Bool) (second third : Nat) : Nat :=
  if noThirdPeriodElements && schoolFaultOrJustified then second else third

inductive N11Option | periodGrade | noCAF | sitPEA
  deriving DecidableEq, Repr

/-- Source: Portaria 223-A/2018 [decreto] art. 34 n.º 11 (vigor 2025-05-08). 2.º/3.º ciclos, discipline without prova final, elements of one period only by the school's fault: the parent chooses between that period's grade, no CAF, or the PEA (CAF by n.º 7). Returns 2 × CAF, or none. -/
def n11Outcome (opt : N11Option) (periodGrade pea : Nat) : Option Nat :=
  match opt with
  | .periodGrade => some (2 * periodGrade)
  | .noCAF => none
  | .sitPEA => some (cafTimesTwo periodGrade pea)

/-! ## Art. 35 — assessment councils -/

/-- Source: Portaria 223-A/2018 [decreto] art. 35 n.º 6 (vigor 1900-01-01). When the meeting cannot be held (no quorum or no assessment elements), a new one is called within at most 48 hours. -/
def reconvenedInTime (hoursAfterFailedMeeting : Nat) : Bool := decide (hoursAfterFailedMeeting ≤ 48)

/-! ## Art. 37 — review of decisions (working-day indices) -/

/-- Source: Portaria 223-A/2018 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Request filed within three working days counted from the working day after delivery of the record (1.º ciclo) or posting of the lists (2.º/3.º). -/
def requestTimely (deliveryWD requestWD : Nat) : Bool := decide (requestWD ≤ deliveryWD + 3)

/-- Source: Portaria 223-A/2018 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Liminar rejection: late, or without any grounds (n.º 2: technical, pedagogical or legal). -/
def liminarlyRejected (deliveryWD requestWD : Nat) (founded : Bool) : Bool :=
  !requestTimely deliveryWD requestWD || !founded

/-- Source: Portaria 223-A/2018 [decreto] art. 37 n.º 4 (vigor 1900-01-01). The director convenes the meeting (n.º 6 extraordinary class council) within five working days of acceptance. -/
def meetingInTime (acceptanceWD meetingWD : Nat) : Bool := decide (meetingWD ≤ acceptanceWD + 5)

/-- Source: Portaria 223-A/2018 [decreto] art. 37 n.º 8 (vigor 1900-01-01). The decision is notified by registered letter within at most 30 working days of reception of the request. -/
def replyDeadline (receptionWD : Nat) : Nat := receptionWD + 30

/-- Source: Portaria 223-A/2018 [decreto] art. 37 n.º 9 (vigor 1900-01-01). Hierarchical appeal to the DGEstE within five working days of receiving the answer, only on a formal defect (n.º 10: no further administrative challenge). -/
def appealAdmissible (answerReceivedWD appealWD : Nat) (formalDefect : Bool) : Bool :=
  formalDefect && decide (appealWD ≤ answerReceivedWD + 5)

/-- For a timely request the decision is due at most 33 working days after delivery of the results. -/
theorem n37_reply_bound (d r : Nat) (h : requestTimely d r = true) : replyDeadline r ≤ d + 33 := by
  simp [requestTimely, replyDeadline] at *; omega

/-! ## Art. 39 — specialized artistic courses -/

/-- Source: Portaria 223-A/2018 [decreto] art. 39 n.º 6 (vigor 2022-02-06). Progression in one artistic discipline: blocked only by a level below 3 at the end of the last period of that discipline; n.os 3 and 5 school-year retention is irrelevant. -/
def progressesInArtisticDiscipline (level : Nat) (_retainedInSchoolYear : Bool) : Bool := decide (3 ≤ level)

/-- Source: Portaria 223-A/2018 [decreto] art. 39 n.º 4 (vigor 2022-02-06). Artistic results are not counted for school-year retention: only the general disciplines enter `naoAprovado23`. -/
def retentionInputs (general _artistic : List Result) : List Result := general

theorem n39_retention_independent (y : Nat) (g a : List Result) (s r : Bool) :
    aprovadoFimCiclo y (retentionInputs g a) s r = aprovadoFimCiclo y g s r := rfl

/-! ## Art. 41 — provas globais -/

/-- Source: Portaria 223-A/2018 [decreto] art. 41 n.º 1 (vigor 2022-02-06). In the 6.º ano / 2.º grau and 9.º ano / 5.º grau a prova global may weigh at most 50 %; it is compulsory in Técnicas de Dança, Instrumento, Iniciação à Prática Vocal, Prática Vocal and Interpretação. -/
def provaGlobalValid (terminalYear compulsoryDiscipline held : Bool) (weightPct : Nat) : Bool :=
  (!held || (terminalYear && decide (weightPct ≤ 50))) && (!(terminalYear && compulsoryDiscipline) || held)

/-- Source: Portaria 223-A/2018 [decreto] art. 41 n.º 1 (vigor 2022-02-06). Final discipline grade × 100 with prova-global weight `w` %. -/
def finalWithGlobalTimes100 (internal global w : Nat) : Nat := (100 - w) * internal + w * global

/-- With weight ≤ 50 %, an internal level 5 can never be pulled below level 3 by the prova global. -/
theorem n41_internal5_safe : ∀ w, w < 51 → ∀ g, g < 6 → 1 ≤ g → 300 ≤ finalWithGlobalTimes100 5 g w := by
  decide

/-- Source: Portaria 223-A/2018 [decreto] art. 41 n.º 4 (vigor 2022-02-06). The approved information on the provas globais is posted by the end of December. -/
def infoPostedInTime (schoolYearStartYear : Nat) (posted : Law.Date) : Bool :=
  decide (posted.key ≤ (Law.Date.mk schoolYearStartYear 12 31).key)

/-! ## Art. 42 — completion and certification -/

/-- Source: Portaria 223-A/2018 [decreto] art. 42 n.º 6 (vigor 2022-02-06). A Curso Básico de Dança, Música, Canto Gregoriano or Teatro is concluded with level ≥ 3 in every artistic discipline. -/
def artisticCourseCompleted (artisticLevels : List Nat) : Bool := artisticLevels.all fun l => decide (3 ≤ l)

/-- Source: Portaria 223-A/2018 [decreto] art. 42 n.º 4 (vigor 2022-02-06). Supletivo Música / Canto Gregoriano: diploma and certificate with success in all artistic disciplines and proof of 9.º-ano certification. -/
def supletivoDiploma (allArtisticPassed ninthYearCertified : Bool) : Bool := allArtisticPassed && ninthYearCertified

/-- Source: Portaria 223-A/2018 [decreto] art. 42 n.º 5 (vigor 2022-02-06). Integrated / articulated regimes: basic-education certification does not depend on the artistic disciplines. -/
def basicCertified (basicApproved _artisticCompleted : Bool) : Bool := basicApproved

/-- Consistency of art. 42 n.º 6 with art. 39 n.º 6: a completed course has no discipline blocked by a level below 3. -/
theorem n42_consistent_with_39 (ls : List Nat) (h : artisticCourseCompleted ls = true) (r : Bool) :
    ∀ l ∈ ls, progressesInArtisticDiscipline l r = true := by
  intro l hl
  simp only [artisticCourseCompleted, List.all_eq_true] at h
  simpa [progressesInArtisticDiscipline] using h l hl

end Law.Acts.Portaria_223_A_2018.P007
