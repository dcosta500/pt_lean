import Law.Common
import Law.Prazos.Counting

/-!
# RJIES — Regime Jurídico das Instituições de Ensino Superior (`Lei 62/2007`)

## What is formalized (all text read from `data/dre.sqlite3`, act key `Lei 62/2007`, ctx `corpo`;
consolidated text, most articles with `vigor 2026-08-01`, i.e. after the 2026 revision)
* **Conselho geral** — art. 81.º n.ºs 1, 3, 4 b), 5 b), 6 b), 7 a)–b), 8, 10 (odd size 15–35;
  a)–c) total odd; bands 40–45 % / 20–25 % / 10–15 % / 15–20 %; rounding to the nearest integer,
  minimum two members per body; cooptation by absolute majority on proposals of ≥ ⅓; 5-year mandates
  renewable once); art. 82.º n.º 1 a), n.º 2 i), n.º 5 (absolute / simple majorities);
  art. 84.º n.º 1 (extraordinary meeting at request of ⅓); art. 89.º n.º 1 (suspension / destitution
  of the rector by ⅔ of members; convocation by ⅓).
* **Estatutos** — art. 68.º n.ºs 2–3 (revision after 4 years or at any time by ⅔ of the members *in
  effective office*; amendment by ⅔ of the members); art. 13.º n.ºs 6–7 (change of nature, ⅔ of
  members in office); art. 69.º n.º 1 (60-day homologation).
* **Reitor** — art. 86.º n.ºs 3, 4, 10, 11 (weighted direct election: body weights, 40 % equal /
  60 % proportional split by organic unit, majority of valid votes, second ballot within 21 days);
  art. 87.º n.º 1 (4 years, renewable once); art. 91.º n.ºs 2–3 (90 / 8 days).
* **Conselho científico / pedagógico** — art. 102.º n.ºs 1 b) ii), 2, 6 (research-unit
  representatives 20–40 %, ≤ 25 members, majority of elected members from career staff);
  art. 104.º n.º 1 (parity teachers / students).
* **Incompatibilities** — art. 106.º n.º 3 with the exceptions referring to arts. 102.º n.º 8 and
  104.º n.º 2.
* **Mandates and caps** — art. 25.º-A n.º 5 (provedor 4 years, once), art. 101.º (unit directors ≤ 8
  consecutive years), art. 123.º n.º 4 and art. 128.º n.º 4 (10 years), art. 131.º n.ºs 1, 4, 5
  (5 curators, 5-year mandates renewable once, two initial 3-year mandates).
* **Fiscal único pay cap** — art. 117.º n.ºs 2–3 (20 % of the rector's base pay, + 7 % per organic
  unit with AAF when ≥ 3, never above the rector's pay), with art. 128.º n.º 2 a).
* **Fundações** — art. 129.º n.º 1 (absolute majority of the conselho geral), art. 136.º n.º 1
  (contracts ≥ 3 years), transitional arts. 172.º n.ºs 2, 6 and 177.º n.º 1 (21-member assembly,
  absolute majority).

## FINDINGS
* `cg_exact_only_21`: read literally (exact percentages, no rounding) art. 81.º n.ºs 1, 3, 4–7 are
  jointly satisfiable for **only one** council size, 21 (composition 9/5/3/4).
  `cg_exact_infeasible_15`: even without the parity rule of n.º 3 the exact bands have no solution for
  15 members — so the rounding clause of n.º 8 is indispensable, not a convenience.
* `cg_rounded_feasible`, `cg17_infeasible`: with n.º 8 rounding (to the nearest integer), every odd
  size 15–35 **except 17** admits a composition. For 17 the rounded bands force exactly 3 externals
  (`cg17_bands_force_d3`), so the a)–c) total is 14, even, against n.º 3; this is precisely the case
  in which n.º 8's "o critério dos números ímpares prevalece sobre as percentagens" bites
  (`cg17_parity_prevails_one_seat`: 8/4/3/2 and 7/4/2/4 miss one band by one seat).
  `cg15_unique`: for 15 members the composition is forced (7/4/2/2).
  *Scope caveat*: `CompRounded` enforces every rounded band strictly, i.e. it does not model the
  "prevalece" override. Since it is unsatisfiable for 17, every universal statement below over
  `CompRounded` says nothing about 17-member councils (where some band must be broken; the two
  one-seat-off compositions of `cg17_parity_prevails_one_seat` happen to satisfy all of them, but no
  theorem quantifies over a "prevailing" composition set). The rounding is applied to the band
  endpoints, which equals rounding `p·N` for a real `p` in the band; ties are rounded half up.
* `cg_min_two_redundant`: the "mínimo de dois membros por corpo" of n.º 8 is implied by the rounded
  bands for every allowed size (redundant). `cg_externals_even`: the number of external members is
  always even (2, 4 or 6).
* Power analysis over **every** admissible composition (rounded reading):
  `cg_teachers_block_two_thirds` (teachers alone block any ⅔ decision: art. 68.º n.º 3 statute
  amendments, art. 89.º destitution); `cg_teachers_no_absolute_majority` (but never form an absolute
  majority alone); `cg_internals_two_thirds` (elected internal members alone reach ⅔: externals can
  never block a destitution, `cg_externals_cannot_block`); `cg_teachers_externals_majority`,
  `cg_teachers_staff_majority` (teachers + externals, or teachers + staff, always hold an absolute
  majority); `cg_students_staff_block` (students + staff block ⅔ decisions in every composition
  except 19 = 9/4/2/4).
* `cg_teachers_control_cooptation`: in the cooptation college of art. 81.º n.º 7 a) (members a)–c),
  absolute majority), the teachers alone hold an absolute majority in every admissible composition
  except the single one 31 = 12/8/5/6 — the external members are in practice chosen by the teachers.
  `odd_college_decisive`: the odd total of n.º 3 guarantees that a full vote of the college is never
  tied (`even_college_tie` shows the parity rule is what prevents ties).
* `transitional_teachers_majority` vs `cg_teachers_no_absolute_majority`: in the 21-member statutory
  assembly of art. 172.º n.º 2 the 12 teachers alone form the absolute majority required by art. 172.º
  n.º 6 and art. 177.º n.º 1 (request to become a foundation), whereas in the permanent conselho geral
  (art. 129.º n.º 1) they never do.
* `revision_opening_without_amendment`: because art. 68.º n.º 2 b) counts ⅔ of the members "em
  exercício efectivo de funções" while n.º 3 counts ⅔ of the members, with ≥ 2 vacancies there is
  always a vote that opens an extraordinary revision but could not approve any amendment;
  `amendment_implies_opening`: the converse never happens.
* Rector election (art. 86.º n.º 3): `rector_weights_without_alumni` — if there are no alumni with a
  vote (n.º 1 d) "desde que existam"), the weights of a)–c) sum to at most 85 %, so the statutory
  bands can never add up to 100 %; `rector_renormalized_teachers_half` — if they are renormalized, the
  teachers' share is always ≥ 50 % (and can exceed it, `rector_renormalized_teachers_can_win`),
  whereas with alumni (sum 100) `rector_no_single_body_elects`, `rector_teachers_outvotable`: no
  single body can elect and the other three together always outweigh the teachers (≥ 55 %).
* Unit weighting (art. 86.º n.º 4): `unit_weights_total` (40 % equal + 60 % proportional shares add up
  exactly to the body's weight), `unit_weight_degressive` (a voter in a smaller unit weighs strictly
  more), `empty_unit_weight_lost` — if some organic unit has no voters in a body, the 40 % equal share
  allotted to it is attributed to nobody and the body's effective weight falls below its statutory
  weight (the text does not say how to redistribute it).
* Mandate limits: `consecutive_total_le` and its instances (`rector_max_eight_years`,
  `cg_member_max_ten_years`, `provedor_max_eight_years`, `curator_max_ten_years`); `director_rule_differs`
  (art. 101.º counts years, so four 2-year mandates are allowed for a unit director, not for a rector).
  `curators_never_renew_together`, `curators_majority_turnover`: the 3-year initial mandates of
  art. 131.º n.º 5 stagger the board permanently, but the larger group (3 of 5, a majority) still
  turns over simultaneously.
* Fiscal único (art. 117.º n.ºs 2–3): `fiscal_capX_cliff` — reading the "três ou mais unidades
  orgânicas" as excluding central services and social-action services, the cap jumps from 20 % to
  41 % between 2 and 3 units; `fiscal_capY_lipschitz` — counting them in the threshold (both have AAF,
  art. 128.º n.º 2 a)), the cap moves by at most 7 points per unit (no cliff); both readings are
  monotone (`fiscal_capX_mono`, `fiscal_capY_mono`) and saturate at the rector's pay.
* Scientific council (art. 102.º): `cc_research_share_feasible` (a 20–40 % share is possible for
  every size ≥ 3, up to the 25-member cap), `cc_research_share_infeasible_small` (impossible for 1–2
  members), `cc_career_minority_possible` (n.º 2 guarantees a career-staff majority only among the
  elected members — career staff may be a minority of the whole council).
* Incompatibilities (art. 106.º n.º 3): `incompat_pairwise_rejects_double_presidency` — if the
  exceptions in d) and e) only free the *pair* director/president, a unit director who presides both
  councils (allowed by 102.º n.º 8 and 104.º n.º 2 together) is in breach; under the reading that the
  exception removes the office from the list (`incompat_delisting_accepts_double_presidency`) it is
  lawful, and `incompat_delisting_weaker` shows the delisting reading is never stricter.

## Deliberately left out
Art. 164.º (coimas) is formalized in `Law/Coimas/Frames.lean`. Purely procedural or qualitative
provisions (missions, requirements of arts. 40.º–45.º, autonomy, accreditation, budgeting rules
whose limits are fixed by each year's State Budget, private institutions' organs) have no
quantitative content. Parameters such as the rector's or the "direção superior de 1.º grau" pay
are kept abstract (percentages only). The periods for a decision, 60 days to homologate the
statutes (art. 69.º n.º 1) and eight days to open an election (art. 91.º n.º 3), count in working
days (CPA art. 87.º, `Law.Prazos.cpaEnd`), because the act has no rule of its own. The 21 days of
art. 86.º n.º 11 and the 90 days of incapacity of art. 91.º n.º 2 are counted continuously. The
fiscal único cap is read as 20 % + 7 % per unit (the increment added to the n.º 2 base), one of
the possible readings of n.º 3.
-/

namespace Law.Educacao.RJIES

/-! ## 1. Conselho geral — art. 81.º -/

/-- Rounding of `p % · N` to the nearest integer (halves up).
Source: Lei 62/2007 [corpo] art. 81 n.º 8 (vigor 2026-08-01) — "o resultado das percentagens ser
arredondado para o número inteiro mais próximo". -/
def pctRound (p N : Nat) : Nat := (2 * p * N + 100) / 200

/-- Admissible composition (rounded reading): `N` total, `a` docentes/investigadores, `b` estudantes,
`c` pessoal técnico, especialista e de gestão, `d` personalidades externas.
Source: Lei 62/2007 [corpo] art. 81 n.º 1 (vigor 2026-08-01) — "número ímpar de membros, entre 15 e 35".
Source: Lei 62/2007 [corpo] art. 81 n.º 3 (vigor 2026-08-01) — "O total de membros a que se referem
as alíneas a) a c) do n.º 2 deve ser ímpar."
Source: Lei 62/2007 [corpo] art. 81 n.º 4 b) (vigor 2026-08-01) — "entre 40 % a 45 %".
Source: Lei 62/2007 [corpo] art. 81 n.º 5 b) (vigor 2026-08-01) — "entre 20 % a 25 %".
Source: Lei 62/2007 [corpo] art. 81 n.º 6 b) (vigor 2026-08-01) — "entre 10 % a 15 %".
Source: Lei 62/2007 [corpo] art. 81 n.º 7 b) (vigor 2026-08-01) — "entre 15 % a 20 %".
Source: Lei 62/2007 [corpo] art. 81 n.º 8 (vigor 2026-08-01) — "assegurando um mínimo de dois membros
por corpo". -/
def CompRounded (N a b c d : Nat) : Prop :=
  15 ≤ N ∧ N ≤ 35 ∧ N % 2 = 1 ∧ a + b + c + d = N ∧ (a + b + c) % 2 = 1 ∧
  2 ≤ a ∧ 2 ≤ b ∧ 2 ≤ c ∧ 2 ≤ d ∧
  pctRound 40 N ≤ a ∧ a ≤ pctRound 45 N ∧ pctRound 20 N ≤ b ∧ b ≤ pctRound 25 N ∧
  pctRound 10 N ≤ c ∧ c ≤ pctRound 15 N ∧ pctRound 15 N ≤ d ∧ d ≤ pctRound 20 N

instance (N a b c d : Nat) : Decidable (CompRounded N a b c d) := by
  unfold CompRounded; infer_instance

/-- Literal (unrounded) reading of the same bands: `40 % · N ≤ a ≤ 45 % · N`, etc.
Source: Lei 62/2007 [corpo] art. 81 n.ºs 1, 3, 4 b)–7 b) (vigor 2026-08-01). -/
def CompExact (N a b c d : Nat) : Prop :=
  15 ≤ N ∧ N ≤ 35 ∧ N % 2 = 1 ∧ a + b + c + d = N ∧ (a + b + c) % 2 = 1 ∧
  40 * N ≤ 100 * a ∧ 100 * a ≤ 45 * N ∧ 20 * N ≤ 100 * b ∧ 100 * b ≤ 25 * N ∧
  10 * N ≤ 100 * c ∧ 100 * c ≤ 15 * N ∧ 15 * N ≤ 100 * d ∧ 100 * d ≤ 20 * N

/-- The admissible sizes are the eleven odd numbers 15…35. -/
theorem odd_sizes (N : Nat) (h1 : 15 ≤ N) (h2 : N ≤ 35) (h3 : N % 2 = 1) :
    N = 15 ∨ N = 17 ∨ N = 19 ∨ N = 21 ∨ N = 23 ∨ N = 25 ∨ N = 27 ∨ N = 29 ∨ N = 31 ∨
    N = 33 ∨ N = 35 := by omega

set_option hygiene false in
/-- Case split on the council size, then linear arithmetic (Lean's `omega` lacks the dark shadow,
so the split is needed for completeness). -/
macro "cg_split" : tactic => `(tactic| (
  simp only [CompRounded, CompExact, pctRound, Nat.reduceMul] at *
  rcases odd_sizes N (by omega) (by omega) (by omega) with
    rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> omega))

/-- FINDING: the literal reading is satisfiable only for 21 members (9/5/3/4). -/
theorem cg_exact_only_21 (N a b c d : Nat) (h : CompExact N a b c d) :
    N = 21 ∧ a = 9 ∧ b = 5 ∧ c = 3 ∧ d = 4 := by cg_split

/-- …and 21 = 9/5/3/4 really is a literal solution (the reading is not vacuous). -/
theorem cg_exact_21 : CompExact 21 9 5 3 4 := by unfold CompExact; decide

/-- FINDING: even dropping the parity rule, the exact bands have no solution for 15 members. -/
theorem cg_exact_infeasible_15 (a b c d : Nat) (hs : a + b + c + d = 15)
    (ha : 40 * 15 ≤ 100 * a) (ha' : 100 * a ≤ 45 * 15) (hb : 20 * 15 ≤ 100 * b)
    (hb' : 100 * b ≤ 25 * 15) (hc : 10 * 15 ≤ 100 * c) (hc' : 100 * c ≤ 15 * 15)
    (_hd : 15 * 15 ≤ 100 * d) (hd' : 100 * d ≤ 20 * 15) : False := by omega

/-- FINDING (feasibility): every allowed size except 17 has an admissible composition. -/
theorem cg_rounded_feasible (N : Nat) (h1 : 15 ≤ N) (h2 : N ≤ 35) (h3 : N % 2 = 1) (h17 : N ≠ 17) :
    ∃ a b c d, CompRounded N a b c d := by
  rcases odd_sizes N h1 h2 h3 with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact ⟨7, 4, 2, 2, by decide⟩
  · exact absurd rfl h17
  · exact ⟨8, 4, 3, 4, by decide⟩
  · exact ⟨9, 5, 3, 4, by decide⟩
  · exact ⟨10, 6, 3, 4, by decide⟩
  · exact ⟨11, 6, 4, 4, by decide⟩
  · exact ⟨12, 7, 4, 4, by decide⟩
  · exact ⟨12, 7, 4, 6, by decide⟩
  · exact ⟨13, 7, 5, 6, by decide⟩
  · exact ⟨14, 8, 5, 6, by decide⟩
  · exact ⟨15, 9, 5, 6, by decide⟩

/-- FINDING: 17 members is infeasible under the rounded reading. -/
theorem cg17_infeasible : ¬ ∃ a b c d, CompRounded 17 a b c d := by
  rintro ⟨a, b, c, d, h⟩; simp only [CompRounded, pctRound, Nat.reduceMul] at h; omega

/-- Why: for 17 the rounded bands alone force `d = 3`, hence `a + b + c = 14` (even). -/
theorem cg17_bands_force_d3 (d : Nat) (hd : pctRound 15 17 ≤ d) (hd' : d ≤ pctRound 20 17) :
    d = 3 := by simp only [pctRound, Nat.reduceMul] at *; omega

/-- n.º 8 "o critério dos números ímpares … prevalece": the parity-respecting compositions 8/4/3/2 and
7/4/2/4 satisfy every band except the externals' one, which they miss by a single seat. -/
theorem cg17_parity_prevails_one_seat :
    (8 + 4 + 3 + 2 = 17 ∧ (8 + 4 + 3) % 2 = 1 ∧ pctRound 40 17 ≤ 8 ∧ 8 ≤ pctRound 45 17 ∧
      pctRound 20 17 ≤ 4 ∧ 4 ≤ pctRound 25 17 ∧ pctRound 10 17 ≤ 3 ∧ 3 ≤ pctRound 15 17 ∧
      2 + 1 = pctRound 15 17) ∧
    (7 + 4 + 2 + 4 = 17 ∧ (7 + 4 + 2) % 2 = 1 ∧ pctRound 40 17 ≤ 7 ∧ 7 ≤ pctRound 45 17 ∧
      pctRound 20 17 ≤ 4 ∧ 4 ≤ pctRound 25 17 ∧ pctRound 10 17 ≤ 2 ∧ 2 ≤ pctRound 15 17 ∧
      4 = pctRound 20 17 + 1) := by decide

/-- FINDING: for 15 members the composition is forced. -/
theorem cg15_unique (a b c d : Nat) (h : CompRounded 15 a b c d) :
    a = 7 ∧ b = 4 ∧ c = 2 ∧ d = 2 := by
  simp only [CompRounded, pctRound, Nat.reduceMul] at h; omega

/-- FINDING (redundancy): the rounded bands already give ≥ 2 members per body for every size 15–35,
so the "mínimo de dois membros por corpo" of n.º 8 never binds. -/
theorem cg_min_two_redundant (N a b c d : Nat) (h1 : 15 ≤ N) (h2 : N ≤ 35)
    (ha : pctRound 40 N ≤ a) (hb : pctRound 20 N ≤ b) (hc : pctRound 10 N ≤ c)
    (hd : pctRound 15 N ≤ d) : 2 ≤ a ∧ 2 ≤ b ∧ 2 ≤ c ∧ 2 ≤ d := by
  simp only [pctRound, Nat.reduceMul] at *; omega

/-- The external members are always an even number, 2, 4 or 6. -/
theorem cg_externals_even (N a b c d : Nat) (h : CompRounded N a b c d) :
    d % 2 = 0 ∧ (d = 2 ∨ d = 4 ∨ d = 6) := by cg_split

/-- ⅔ of the members (arts. 68.º n.º 3, 89.º n.º 1, 13.º n.ºs 6–7). -/
def twoThirds (votes base : Nat) : Prop := 2 * base ≤ 3 * votes

/-- Absolute majority of the members (arts. 81.º n.º 7 a), 82.º n.º 1 a), 129.º n.º 1). -/
def absMajority (votes base : Nat) : Prop := base < 2 * votes

/-- FINDING: the teachers alone can always block a ⅔ decision (their complement is < ⅔). -/
theorem cg_teachers_block_two_thirds (N a b c d : Nat) (h : CompRounded N a b c d) :
    ¬ twoThirds (N - a) N := by unfold twoThirds; cg_split

/-- FINDING: the teachers never hold an absolute majority alone. -/
theorem cg_teachers_no_absolute_majority (N a b c d : Nat) (h : CompRounded N a b c d) :
    ¬ absMajority a N := by unfold absMajority; cg_split

/-- FINDING: the elected internal members (a)–c)) always reach ⅔ by themselves. -/
theorem cg_internals_two_thirds (N a b c d : Nat) (h : CompRounded N a b c d) :
    twoThirds (a + b + c) N := by unfold twoThirds; cg_split

/-- Consequently the externals can never block a ⅔ decision (e.g. destitution of the rector). -/
theorem cg_externals_cannot_block (N a b c d : Nat) (h : CompRounded N a b c d) :
    twoThirds (N - d) N := by unfold twoThirds; cg_split

/-- FINDING: teachers + externals always form an absolute majority. -/
theorem cg_teachers_externals_majority (N a b c d : Nat) (h : CompRounded N a b c d) :
    absMajority (a + d) N := by unfold absMajority; cg_split

/-- FINDING: teachers + staff always form an absolute majority. -/
theorem cg_teachers_staff_majority (N a b c d : Nat) (h : CompRounded N a b c d) :
    absMajority (a + c) N := by unfold absMajority; cg_split

/-- FINDING: students + staff block every ⅔ decision, except in the composition 19 = 9/4/2/4. -/
theorem cg_students_staff_block (N a b c d : Nat) (h : CompRounded N a b c d) :
    ¬ twoThirds (N - (b + c)) N ∨ (N = 19 ∧ a = 9 ∧ b = 4 ∧ c = 2 ∧ d = 4) := by
  unfold twoThirds; cg_split

/-- The exception really occurs: 19 = 9/4/2/4 is admissible and the other members reach ⅔. -/
theorem cg19_exception : CompRounded 19 9 4 2 4 ∧ twoThirds (19 - (4 + 2)) 19 := by
  unfold twoThirds; decide

/-- ⅓ of the members may request an extraordinary meeting / convene the destitution meeting.
Source: Lei 62/2007 [corpo] art. 84 n.º 1 (vigor 2026-08-01) — "a pedido do reitor da instituição ou
de um terço dos seus membros".
Source: Lei 62/2007 [corpo] art. 89 n.º 1 (vigor 2026-08-01) — "convocado pelo presidente ou por um
terço dos seus membros". -/
def oneThird (votes base : Nat) : Prop := base ≤ 3 * votes

/-- The teachers alone can always convene; the externals never can. -/
theorem cg_convocation (N a b c d : Nat) (h : CompRounded N a b c d) :
    oneThird a N ∧ ¬ oneThird d N := by unfold oneThird; cg_split

/-- FINDING: in the cooptation college (members a)–c), art. 81.º n.º 7 a): "cooptados pelo conjunto
dos membros referidos nas alíneas a) a c) … por maioria absoluta") the teachers alone hold the
absolute majority in every admissible composition except 31 = 12/8/5/6.
Source: Lei 62/2007 [corpo] art. 81 n.º 7 a) (vigor 2026-08-01). -/
theorem cg_teachers_control_cooptation (N a b c d : Nat) (h : CompRounded N a b c d) :
    absMajority a (a + b + c) ∨ (N = 31 ∧ a = 12 ∧ b = 8 ∧ c = 5 ∧ d = 6) := by
  unfold absMajority; cg_split

/-- The exception really occurs. -/
theorem cg31_exception : CompRounded 31 12 8 5 6 ∧ ¬ absMajority 12 (12 + 8 + 5) := by
  unfold absMajority; decide

/-- Proposals for cooptation need ≥ ⅓ of the college: students + staff can always propose together
(students alone cannot in general: 15 = 7/4/2/2).
Source: Lei 62/2007 [corpo] art. 81 n.º 7 a) (vigor 2026-08-01) — "propostas fundamentadas subscritas
por, pelo menos, um terço daqueles membros". -/
theorem cg_students_staff_can_propose (N a b c d : Nat) (h : CompRounded N a b c d) :
    oneThird (b + c) (a + b + c) := by unfold oneThird; cg_split

theorem cg15_students_cannot_propose_alone : ¬ oneThird 4 (7 + 4 + 2) := by
  unfold oneThird; decide

/-- FINDING (purpose of n.º 3): a full vote of an odd college always produces an absolute majority. -/
theorem odd_college_decisive (m yes no : Nat) (h : yes + no = m) (hodd : m % 2 = 1) :
    absMajority yes m ∨ absMajority no m := by unfold absMajority; omega

/-- …which fails for any even college. -/
theorem even_college_tie (m : Nat) (h : m % 2 = 0) :
    ∃ yes no, yes + no = m ∧ ¬ absMajority yes m ∧ ¬ absMajority no m :=
  ⟨m / 2, m / 2, by omega, by unfold absMajority; omega, by unfold absMajority; omega⟩

/-! ## 2. Transitional statutory assembly — arts. 172.º, 177.º -/

/-- Source: Lei 62/2007 [corpo] art. 172 n.º 2 (vigor 1900-01-01) — reitor (1) + "Doze
representantes dos professores" + "Três representantes dos estudantes" + "Cinco personalidades
externas". -/
def assemblyRector : Nat := 1
def assemblyTeachers : Nat := 12
def assemblyStudents : Nat := 3
def assemblyExternals : Nat := 5
def assemblySize : Nat := assemblyRector + assemblyTeachers + assemblyStudents + assemblyExternals

/-- FINDING (with `cg_teachers_no_absolute_majority`): in the transitional assembly the teachers
alone hold the absolute majority required by art. 172.º n.º 6 ("maioria absoluta dos membros da
assembleia") and art. 177.º n.º 1 (request for the foundation regime), and everybody else together
cannot reach it; in the permanent conselho geral (art. 129.º n.º 1) they never do.
Source: Lei 62/2007 [corpo] art. 172 n.º 6 (vigor 1900-01-01).
Source: Lei 62/2007 [corpo] art. 177 n.º 1 (vigor 1900-01-01). -/
theorem transitional_teachers_majority :
    absMajority assemblyTeachers assemblySize ∧
    ¬ absMajority (assemblyRector + assemblyStudents + assemblyExternals) assemblySize := by
  unfold absMajority assemblySize assemblyRector assemblyTeachers assemblyStudents assemblyExternals
  decide

/-! ## 3. Statutes — art. 68.º -/

/-- Source: Lei 62/2007 [corpo] art. 68 n.º 2 b) (vigor 2026-08-01) — "por decisão de dois terços
dos membros do conselho geral em exercício efectivo de funções". `v` = vacancies. -/
def opensRevision (yes N v : Nat) : Prop := yes ≤ N - v ∧ twoThirds yes (N - v)

/-- Source: Lei 62/2007 [corpo] art. 68 n.º 3 (vigor 2026-08-01) — "carece de aprovação por maioria
de dois terços dos membros do conselho geral". -/
def approvesAmendment (yes N v : Nat) : Prop := yes ≤ N - v ∧ twoThirds yes N

/-- Any vote approving an amendment would also open a revision. -/
theorem amendment_implies_opening (yes N v : Nat) (h : approvesAmendment yes N v) :
    opensRevision yes N v := by
  unfold approvesAmendment opensRevision twoThirds at *; omega

/-- FINDING: with ≥ 2 vacancies there is a vote that opens an extraordinary revision but could not
approve any amendment (the two ⅔ rules have different bases). -/
theorem revision_opening_without_amendment (N v : Nat) (hv : 2 ≤ v) (hN : v < N) :
    ∃ yes, opensRevision yes N v ∧ ¬ approvesAmendment yes N v := by
  refine ⟨(2 * (N - v) + 2) / 3, ?_, ?_⟩
  · unfold opensRevision twoThirds; omega
  · unfold approvesAmendment twoThirds; omega

/-- With a single vacancy the gap depends on the size: present for 17, absent for 15. -/
theorem revision_gap_one_vacancy :
    (∃ yes, yes ≤ 16 ∧ twoThirds yes 16 ∧ ¬ twoThirds yes 17) ∧
    (∀ yes, twoThirds yes 14 → twoThirds yes 15) := by
  unfold twoThirds; exact ⟨⟨11, by omega, by omega, by omega⟩, fun _ h => by omega⟩

/-- Source: Lei 62/2007 [corpo] art. 68 n.º 2 a) (vigor 2026-08-01) — "Quatro anos após a data de
publicação da última revisão" (same calendar day four years later, via the sortable key). -/
def revisableByTime (lastPub t : Law.Date) : Bool := lastPub.key + 40000 ≤ t.key

/-- Source: Lei 62/2007 [corpo] art. 69 n.º 1 (vigor 2026-08-01) — homologation "no prazo de 60
dias".
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count, in working days. -/
def homologationDeadline (C : Law.Prazos.Cal) (submitted : Law.Date) : Law.Date :=
  Law.Date.ofDays (Law.Prazos.cpaEnd C false submitted.toDays 60)

/-- Statutes submitted on 5 January 2026: the last day is 30 March. -/
example : homologationDeadline Law.Prazos.pt ⟨2026, 1, 5⟩ = ⟨2026, 3, 30⟩ := by decide +kernel

/-! ## 4. Election of the rector — art. 86.º -/

/-- Body weights (percent) of art. 86.º n.º 3.
Source: Lei 62/2007 [corpo] art. 86 n.º 3 a)–d) (vigor 2026-08-01) — "40 % a 45 %", "20 % a 25 %",
"10 % a 15 %", "15 % a 20 %". -/
def WeightsABC (wa wb wc : Nat) : Prop :=
  40 ≤ wa ∧ wa ≤ 45 ∧ 20 ≤ wb ∧ wb ≤ 25 ∧ 10 ≤ wc ∧ wc ≤ 15

def WeightsAlumni (wa wb wc wd : Nat) : Prop := WeightsABC wa wb wc ∧ 15 ≤ wd ∧ wd ≤ 20

/-- FINDING: without an alumni body (art. 86.º n.º 1 d) "desde que existam"), the weights of the
other three bodies add up to at most 85 %, so the bands can never sum to 100 %. -/
theorem rector_weights_without_alumni (wa wb wc : Nat) (h : WeightsABC wa wb wc) :
    wa + wb + wc ≤ 85 ∧ wa + wb + wc ≠ 100 := by unfold WeightsABC at h; omega

/-- With alumni, totals of exactly 100 % are possible (e.g. 45/25/15/15 and 40/25/15/20). -/
theorem rector_weights_with_alumni_feasible :
    WeightsAlumni 45 25 15 15 ∧ WeightsAlumni 40 25 15 20 := by
  unfold WeightsAlumni WeightsABC; decide

/-- FINDING: if the a)–c) weights are renormalized (no alumni), the teachers' share is always at
least one half. -/
theorem rector_renormalized_teachers_half (wa wb wc : Nat) (h : WeightsABC wa wb wc) :
    wa + wb + wc ≤ 2 * wa := by unfold WeightsABC at h; omega

/-- …and can exceed one half (45 of 75): the teachers alone would elect. -/
theorem rector_renormalized_teachers_can_win :
    WeightsABC 45 20 10 ∧ 45 + 20 + 10 < 2 * 45 := by unfold WeightsABC; decide

/-- Weighted result: `s_x` is the percentage (0–100) of the valid votes of body `x` obtained by a
candidate; the result is `Σ w_x · s_x` (in 1/100 of a percent).
Source: Lei 62/2007 [corpo] art. 86 n.º 3 (vigor 2026-08-01) — "são ponderados em … no resultado da
eleição". -/
def weightedScore (wa wb wc wd sa sb sc sd : Nat) : Nat := wa * sa + wb * sb + wc * sc + wd * sd

/-- Source: Lei 62/2007 [corpo] art. 86 n.º 10 (vigor 2026-08-01) — "É eleito reitor o candidato que
obtiver mais de metade dos votos validamente expressos". Weights sum to 100, shares are percent. -/
def electedFirstRound (score : Nat) : Prop := 5000 < score

/-- FINDING: with alumni and weights summing to 100 %, no single body can elect the rector, even
unanimously. (`electedFirstRound` uses the fixed threshold 5000, which is "half" only when the
weights sum to 100; the bands alone allow totals 85–105, hence the explicit `_h100`.) -/
theorem rector_no_single_body_elects (wa wb wc wd s : Nat) (h : WeightsAlumni wa wb wc wd)
    (_h100 : wa + wb + wc + wd = 100) (hs : s ≤ 100) :
    ¬ electedFirstRound (weightedScore wa wb wc wd s 0 0 0) ∧
    ¬ electedFirstRound (weightedScore wa wb wc wd 0 s 0 0) ∧
    ¬ electedFirstRound (weightedScore wa wb wc wd 0 0 s 0) ∧
    ¬ electedFirstRound (weightedScore wa wb wc wd 0 0 0 s) := by
  unfold WeightsAlumni WeightsABC at h
  unfold electedFirstRound weightedScore
  have h1 := Nat.mul_le_mul (show wa ≤ 45 by omega) hs
  have h2 := Nat.mul_le_mul (show wb ≤ 25 by omega) hs
  have h3 := Nat.mul_le_mul (show wc ≤ 15 by omega) hs
  have h4 := Nat.mul_le_mul (show wd ≤ 20 by omega) hs
  simp only [Nat.mul_zero, Nat.add_zero, Nat.zero_add]
  omega

/-- FINDING: with weights summing to 100 %, a candidate supported unanimously by students, staff and
alumni is elected even against a unanimous teaching body (the others weigh ≥ 55 %). -/
theorem rector_teachers_outvotable (wa wb wc wd : Nat) (h : WeightsAlumni wa wb wc wd)
    (h100 : wa + wb + wc + wd = 100) :
    electedFirstRound (weightedScore wa wb wc wd 0 100 100 100) := by
  unfold WeightsAlumni WeightsABC at h; unfold electedFirstRound weightedScore; omega

/-- At most one candidate can obtain more than half of the valid votes (n.º 10), so the second
ballot of n.º 11 is needed exactly when nobody does. -/
theorem at_most_one_winner (v1 v2 valid : Nat) (h : v1 + v2 ≤ valid) :
    ¬ (valid < 2 * v1 ∧ valid < 2 * v2) := by omega

/-- Source: Lei 62/2007 [corpo] art. 86 n.º 11 (vigor 2026-08-01) — "segundo sufrágio até ao
vigésimo primeiro dia subsequente à primeira votação". -/
def secondBallotInTime (first second : Law.Date) : Bool :=
  first.toDays < second.toDays && second.toDays ≤ first.toDays + 21

example : secondBallotInTime ⟨2026, 12, 15⟩ ⟨2027, 1, 5⟩ = true := by decide
example : secondBallotInTime ⟨2026, 12, 15⟩ ⟨2027, 1, 6⟩ = false := by decide

/-- Scaled weight of an organic unit with `ni` voters of a body with weight `W`, in a body of `n`
voters spread over `k` units: `W · (40 %/k + 60 % · ni/n)`, multiplied by `100·k·n`.
Source: Lei 62/2007 [corpo] art. 86 n.º 4 a) (vigor 2026-08-01) — "40 % do peso total de cada corpo
… é dividido em partes iguais por todas as unidades orgânicas".
Source: Lei 62/2007 [corpo] art. 86 n.º 4 b) (vigor 2026-08-01) — "60 % … é distribuído
proporcionalmente pelas diferentes unidades orgânicas". -/
def unitScaled (W n k ni : Nat) : Nat := W * (40 * n + 60 * k * ni)

theorem sum_map_unitScaled (W n k : Nat) (l : List Nat) :
    (l.map (unitScaled W n k)).sum = W * (40 * n * l.length + 60 * k * l.sum) := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, ih, List.length_cons, unitScaled]; grind

/-- FINDING (consistency of n.º 4): the unit shares add up exactly to the body's weight. -/
theorem unit_weights_total (W : Nat) (units : List Nat) :
    (units.map (unitScaled W units.sum units.length)).sum = 100 * units.length * units.sum * W := by
  rw [sum_map_unitScaled]; grind

/-- FINDING: degressive representation — a voter of a smaller unit weighs strictly more than a voter
of a larger one (`w_j/n_j < w_i/n_i`, cross-multiplied). -/
theorem unit_weight_degressive (W n k ni nj : Nat) (hW : 0 < W) (hn : 0 < n) (h : ni < nj) :
    unitScaled W n k nj * ni < unitScaled W n k ni * nj := by
  unfold unitScaled
  have : W * (40 * n) * ni < W * (40 * n) * nj :=
    Nat.mul_lt_mul_of_pos_left h (Nat.mul_pos hW (by omega))
  grind

/-- FINDING (gap): if some unit has no voter of the body, the weight actually carried by voters
(units with ≥ 1 voter) is strictly below the body's statutory weight — the 40 % equal share of the
empty unit is assigned to nobody. -/
theorem empty_unit_weight_lost (W : Nat) (units : List Nat) (hW : 0 < W) (hn : 0 < units.sum)
    (h0 : 0 ∈ units) :
    ((units.filter (fun x => decide (0 < x))).map (unitScaled W units.sum units.length)).sum <
      100 * units.length * units.sum * W := by
  rw [sum_map_unitScaled]
  have hs : (units.filter (fun x => decide (0 < x))).sum = units.sum := by
    clear h0 hn
    induction units with
    | nil => rfl
    | cons x xs ih =>
      by_cases hx : 0 < x
      · simp [hx, ih]
      · have : x = 0 := by omega
        subst this; simp [ih]
  have hl : (units.filter (fun x => decide (0 < x))).length < units.length := by
    exact (List.length_filter_lt_length_iff_exists (p := fun x => decide (0 < x))).mpr
      ⟨0, h0, by simp⟩
  rw [hs]
  have : 40 * units.sum * (units.filter (fun x => decide (0 < x))).length <
      40 * units.sum * units.length := Nat.mul_lt_mul_of_pos_left hl (by omega)
  have h2 : W * (40 * units.sum * (units.filter (fun x => decide (0 < x))).length) <
      W * (40 * units.sum * units.length) := Nat.mul_lt_mul_of_pos_left this hW
  grind

/-! ## 5. Mandates -/

/-- A sequence of consecutive mandates (durations in years) admissible under "mandato de `len` anos,
renovável `maxCount - 1` vez(es)". -/
def ConsecutiveOk (len maxCount : Nat) (terms : List Nat) : Prop :=
  terms.length ≤ maxCount ∧ ∀ t ∈ terms, t ≤ len

theorem sum_le_length_mul (len : Nat) (terms : List Nat) (h : ∀ t ∈ terms, t ≤ len) :
    terms.sum ≤ terms.length * len := by
  induction terms with
  | nil => simp
  | cons x xs ih =>
    simp only [List.sum_cons, List.length_cons, Nat.succ_mul]
    have hx := h x (by simp)
    have := ih (fun t ht => h t (by simp [ht]))
    omega

theorem consecutive_total_le (len maxCount : Nat) (terms : List Nat)
    (h : ConsecutiveOk len maxCount terms) : terms.sum ≤ maxCount * len := by
  have := sum_le_length_mul len terms h.2
  exact Nat.le_trans this (Nat.mul_le_mul_right _ h.1)

/-- Source: Lei 62/2007 [corpo] art. 87 n.º 1 (vigor 2026-08-01) — "duração de quatro anos, podendo
ser renovado por uma vez". -/
theorem rector_max_eight_years (terms : List Nat) (h : ConsecutiveOk 4 2 terms) : terms.sum ≤ 8 :=
  consecutive_total_le 4 2 terms h

/-- Source: Lei 62/2007 [corpo] art. 81 n.º 10 (vigor 2026-08-01) — "O mandato dos membros eleitos ou
designados é de cinco anos, renovável por uma vez". Non-student members only: the same number gives
students a two-year mandate ("exceto no caso dos estudantes, em que o mandato é de dois anos"),
whose renewal is not modelled. -/
theorem cg_member_max_ten_years (terms : List Nat) (h : ConsecutiveOk 5 2 terms) : terms.sum ≤ 10 :=
  consecutive_total_le 5 2 terms h

/-- Source: Lei 62/2007 [corpo] art. 25-A n.º 5 (vigor 1900-01-01) — provedor do estudante, "quatro
anos, podendo ser renovado por uma vez". -/
theorem provedor_max_eight_years (terms : List Nat) (h : ConsecutiveOk 4 2 terms) : terms.sum ≤ 8 :=
  consecutive_total_le 4 2 terms h

/-- Source: Lei 62/2007 [corpo] art. 131 n.º 4 (vigor 1900-01-01) — curadores, "mandato de cinco
anos, renovável uma única vez". -/
theorem curator_max_ten_years (terms : List Nat) (h : ConsecutiveOk 5 2 terms) : terms.sum ≤ 10 :=
  consecutive_total_le 5 2 terms h

/-- Source: Lei 62/2007 [corpo] art. 101 (vigor 1900-01-01) — "Os mandatos consecutivos do director
ou presidente da unidade orgânica não podem exceder oito anos." -/
def DirectorOk (terms : List Nat) : Prop := terms.sum ≤ 8

/-- FINDING: art. 101.º caps years, art. 87.º caps mandates: both cap the total at 8 years, but four
2-year mandates are lawful for a unit director and not for a rector. (Mostly definitional: the
rector's mandate is fixed at 4 years, so 2-year rector mandates do not arise; `ConsecutiveOk` only
bounds each term by `len`.) -/
theorem director_rule_differs :
    DirectorOk [2, 2, 2, 2] ∧ ¬ ConsecutiveOk 4 2 [2, 2, 2, 2] ∧
    (∀ terms, ConsecutiveOk 4 2 terms → DirectorOk terms) := by
  refine ⟨by unfold DirectorOk; decide, ?_, fun t h => rector_max_eight_years t h⟩
  unfold ConsecutiveOk; simp

/-- Source: Lei 62/2007 [corpo] art. 123 n.º 4 (vigor 2026-08-01) — administrador, "não pode exceder
10 anos"; Source: Lei 62/2007 [corpo] art. 128 n.º 4 (vigor 2026-08-01) — dirigente dos serviços de
ação social, "não pode exceder 10 anos". -/
def maxYearsAdministrator : Nat := 10
def maxYearsSASDirector : Nat := 10

/-- Curator seats (art. 131.º n.ºs 1, 5): two seats whose first mandate ends after 3 years, three after
5; each later mandate lasts 5 years. End years: `3 + 5j` vs `5k`. Modelling assumption: every seat is
refilled exactly at mandate end with a full 5-year mandate (no early removal under n.º 4, no
resignation, no partial mandate for a replacement).
Source: Lei 62/2007 [corpo] art. 131 n.º 5 (vigor 1900-01-01) — "o mandato de dois deles, a escolher
por sorteio, é de apenas três anos". -/
def shortSeatEnd (j : Nat) : Nat := 3 + 5 * j
def longSeatEnd (k : Nat) : Nat := 5 * k

/-- FINDING: the stagger is permanent — the two groups never renew in the same year. -/
theorem curators_never_renew_together (j k : Nat) : shortSeatEnd j ≠ longSeatEnd k := by
  unfold shortSeatEnd longSeatEnd; omega

/-- FINDING: but the larger group is 3 of 5 seats, an absolute majority of the board, so the
majority still turns over simultaneously every 5 years. (Only the arithmetic `3 > 5/2` is checked;
the simultaneity is `longSeatEnd` being common to those three seats by construction.) -/
theorem curators_majority_turnover : absMajority (5 - 2) 5 := by unfold absMajority; decide

/-! ## 6. Fiscal único pay cap — art. 117.º n.ºs 2–3 -/

/-- Reading X: `u` = organic units with AAF *other than* central services and social-action services,
for both the threshold and the increment. Percent of the rector's base pay.
Source: Lei 62/2007 [corpo] art. 117 n.º 2 (vigor 2026-08-01) — "não podendo … ultrapassar 20 %".
Source: Lei 62/2007 [corpo] art. 117 n.º 3 (vigor 2026-08-01) — "três ou mais unidades orgânicas …
por cada uma das unidades orgânicas além dos serviços centrais e dos serviços de ação social,
aumentar … em até 7 % … não podendo, em qualquer caso, ultrapassar a remuneração destes cargos". -/
def fiscalCapX (u : Nat) : Nat := if 3 ≤ u then min 100 (20 + 7 * u) else 20

/-- Reading Y: `t` = all entities with AAF, counting central services and the social-action services
(which always have AAF, art. 128.º n.º 2 a)) for the threshold; the increment counts `t - 2`.
Source: Lei 62/2007 [corpo] art. 128 n.º 2 a) (vigor 2026-08-01) — "Gozam de autonomia administrativa
e financeira". -/
def fiscalCapY (t : Nat) : Nat := if 3 ≤ t then min 100 (20 + 7 * (t - 2)) else 20

/-- FINDING: reading X has a 21-point cliff between 2 and 3 units. -/
theorem fiscal_capX_cliff : fiscalCapX 2 = 20 ∧ fiscalCapX 3 = 41 := by decide

/-- FINDING: reading Y moves by at most 7 points per additional unit (no cliff). -/
theorem fiscal_capY_lipschitz (t : Nat) : fiscalCapY (t + 1) ≤ fiscalCapY t + 7 := by
  unfold fiscalCapY; split <;> split <;> omega

theorem fiscal_capX_mono (u v : Nat) (h : u ≤ v) : fiscalCapX u ≤ fiscalCapX v := by
  unfold fiscalCapX; split <;> split <;> omega

theorem fiscal_capY_mono (u v : Nat) (h : u ≤ v) : fiscalCapY u ≤ fiscalCapY v := by
  unfold fiscalCapY; split <;> split <;> omega

/-- Both caps saturate at the rector's pay (12 units under X, 14 entities under Y) and never exceed
it. -/
theorem fiscal_caps_saturate (u : Nat) :
    fiscalCapX u ≤ 100 ∧ fiscalCapY u ≤ 100 ∧ (12 ≤ u → fiscalCapX u = 100) ∧
    (14 ≤ u → fiscalCapY u = 100) ∧ fiscalCapX 11 < 100 ∧ fiscalCapY 13 < 100 := by
  unfold fiscalCapX fiscalCapY
  refine ⟨by split <;> omega, by split <;> omega, fun h => by split <;> omega,
    fun h => by split <;> omega, by decide, by decide⟩

/-! ## 7. Scientific and pedagogical councils — arts. 102.º, 104.º -/

/-- Source: Lei 62/2007 [corpo] art. 102 n.º 1 b) ii) (vigor 2026-08-01) — "não inferior a 20 % nem
superior a 40 % do total do conselho".
Source: Lei 62/2007 [corpo] art. 102 n.º 6 (vigor 2026-08-01) — "máximo de 25 membros". -/
def ResearchShareOk (M r : Nat) : Prop := M ≤ 25 ∧ 20 * M ≤ 100 * r ∧ 100 * r ≤ 40 * M

/-- FINDING (feasibility): every council size from 3 to 25 admits a 20–40 % research share. -/
theorem cc_research_share_feasible (M : Nat) (h1 : 3 ≤ M) (h2 : M ≤ 25) :
    ∃ r, ResearchShareOk M r := by
  by_cases h : M = 3
  · subst h; exact ⟨1, by unfold ResearchShareOk; omega⟩
  · exact ⟨(M + 4) / 5, by unfold ResearchShareOk; omega⟩

/-- …but none of size 1 or 2 (the "podendo ser inferior a 20 %" escape is then needed). -/
theorem cc_research_share_infeasible_small (M r : Nat) (h1 : 1 ≤ M) (h2 : M ≤ 2) :
    ¬ ResearchShareOk M r := by unfold ResearchShareOk; omega

/-- Source: Lei 62/2007 [corpo] art. 102 n.º 2 (vigor 2026-08-01) — "A maioria dos membros a que se
refere a alínea a) do número anterior é escolhida de entre docentes e investigadores de carreira." -/
def CareerMajorityOk (elected career : Nat) : Prop := career ≤ elected ∧ elected < 2 * career

/-- FINDING: n.º 2 protects career staff only among the elected members: with 25 members, 10 research
representatives and 15 elected of whom 8 career, career staff are 8 of 25. -/
theorem cc_career_minority_possible :
    ResearchShareOk 25 10 ∧ CareerMajorityOk 15 8 ∧ ¬ absMajority 8 25 := by
  unfold ResearchShareOk CareerMajorityOk absMajority; decide

/-- Source: Lei 62/2007 [corpo] art. 104 n.º 1 (vigor 1900-01-01) — "igual número de representantes
do corpo docente e dos estudantes". -/
def PedagogicalOk (teachers students : Nat) : Prop := teachers = students

/-- Under the parity of art. 104.º n.º 1, neither body alone ever has a majority of the elected
representatives, and these are always even in number. (Definitional; the council as a whole may be
odd, e.g. if the statutes give the presidency to the unit director under n.º 2 as an extra member.) -/
theorem pedagogical_parity (t s : Nat) (h : PedagogicalOk t s) :
    ¬ absMajority t (t + s) ∧ ¬ absMajority s (t + s) ∧ (t + s) % 2 = 0 := by
  unfold PedagogicalOk at h; unfold absMajority; omega

/-! ## 8. Incompatibilities — art. 106.º n.º 3 -/

/-- Offices listed in art. 106.º n.º 3 a)–g).
Source: Lei 62/2007 [corpo] art. 106 n.º 3 (vigor 2026-08-01). -/
inductive Office
  | reitor | viceReitor | proReitor | diretorUO | viceDiretorUO | membroCG
  | presCC | presCP | provedor | fiscal
  deriving DecidableEq, Repr

open Office

/-- Reading P (pairwise): the exceptions of d) / e) only free the pair director–president of the
council the statutes attach to the director (102.º n.º 8 / 104.º n.º 2). -/
def incompatP (cc cp : Bool) (x y : Office) : Bool :=
  x != y &&
  !((cc && ((x == diretorUO && y == presCC) || (x == presCC && y == diretorUO))) ||
    (cp && ((x == diretorUO && y == presCP) || (x == presCP && y == diretorUO))))

/-- Reading D (delisting): in the excepted case the presidency is simply not in the list.
Source: Lei 62/2007 [corpo] art. 106 n.º 3 d)–e) (vigor 2026-08-01) — "exceto no caso previsto no n.º 8
do artigo 102.º" / "exceto no caso previsto no n.º 2 do artigo 104.º". -/
def listed (cc cp : Bool) (x : Office) : Bool :=
  !((cc && x == presCC) || (cp && x == presCP))

def incompatD (cc cp : Bool) (x y : Office) : Bool := x != y && listed cc cp x && listed cc cp y

def holdingOk (inc : Office → Office → Bool) (S : List Office) : Bool :=
  S.all fun x => S.all fun y => !inc x y

/-- FINDING: under the pairwise reading, a unit director whom the statutes make president of both
councils (102.º n.º 8 and 104.º n.º 2 used together) is in breach (presCC–presCP). -/
theorem incompat_pairwise_rejects_double_presidency :
    holdingOk (incompatP true true) [diretorUO, presCC, presCP] = false := by decide

/-- …while the delisting reading allows it. -/
theorem incompat_delisting_accepts_double_presidency :
    holdingOk (incompatD true true) [diretorUO, presCC, presCP] = true := by decide

/-- The delisting reading is never stricter than the pairwise one. -/
theorem incompat_delisting_weaker (cc cp : Bool) (x y : Office) :
    incompatD cc cp x y = true → incompatP cc cp x y = true := by
  cases x <;> cases y <;> cases cc <;> cases cp <;> decide

/-- Without the exceptions both readings coincide: any two distinct listed offices clash. -/
theorem incompat_readings_agree_without_exceptions (x y : Office) :
    incompatD false false x y = incompatP false false x y := by
  cases x <;> cases y <;> decide

/-! ## 9. Foundations — arts. 129.º, 136.º -/

/-- Source: Lei 62/2007 [corpo] art. 129 n.º 1 (vigor 2026-08-01) — "aprovada pelo conselho geral por
maioria absoluta dos seus membros". -/
def foundationApproved (yes N : Nat) : Prop := absMajority yes N

/-- The teachers can never carry the foundation proposal alone, but teachers + externals always can. -/
theorem foundation_needs_coalition (N a b c d : Nat) (h : CompRounded N a b c d) :
    ¬ foundationApproved a N ∧ foundationApproved (a + d) N :=
  ⟨cg_teachers_no_absolute_majority N a b c d h, cg_teachers_externals_majority N a b c d h⟩

/-- Source: Lei 62/2007 [corpo] art. 136 n.º 1 (vigor 2026-08-01) — "contratos plurianuais, de duração
não inferior a três anos". -/
def fundingContractOk (years : Nat) : Prop := 3 ≤ years

/-- Source: Lei 62/2007 [corpo] art. 91 n.º 3 (vigor 2026-08-01) — "no prazo máximo de oito dias".
Source: DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01): the count, in working days.

Other reading: by the Código Civil eight days are one week (art. 279 d)). For a vacancy of 5 January
2026 the period ends on the 12th, and here on the 15th. -/
def electionOpeningInTime (C : Law.Prazos.Cal) (vacancy opening : Law.Date) : Bool :=
  vacancy.toDays ≤ opening.toDays &&
    opening.toDays ≤ Law.Prazos.cpaEnd C false vacancy.toDays 8

/-- Source: Lei 62/2007 [corpo] art. 91 n.º 2 (vigor 2026-08-01) — "por mais de 90 dias". -/
def incapacityTriggersCG (start today : Law.Date) : Bool := start.toDays + 90 < today.toDays

end Law.Educacao.RJIES
