import Law.Common

/-!
# Electoral law — the D'Hondt method (AR, autarquias) and related electoral deadlines

## What is formalized (text read from `data/dre.sqlite3`)
* `Lei 14/1979` [decreto] (Lei eleitoral da Assembleia da República):
  - art. 16.º a)–d) (vigor 1900-01-01): conversion of votes into mandates by the Hondt method —
    quotients v/1, v/2, v/3, … "alinhados pela ordem decrescente da sua grandeza numa série de tantos
    termos quantos os mandatos"; tie rule d): "No caso de restar um só mandato para distribuir e de os
    termos seguintes da série serem iguais e de listas diferentes, o mandato cabe à lista que tiver
    obtido menor número de votos." → `better`, `best`, `hondt`, `Series`, `MaxMin`.
  - art. 13.º n.ºs 1–3 (vigor 1999-06-27): 230 deputies, 226 distributed among the national circles
    by Hondt "de harmonia com o critério fixado no artigo 16.º" on the number of electors, 2 per
    emigration circle → `mapa`.
  - art. 13.º n.ºs 4–5 + art. 19.º n.º 1 (vigor 1999-06-27): publication window of the CNE map vs.
    the minimum antecedence of the election decree → `mapOk`.
  - art. 15.º n.º 1 (vigor 1900-01-01): number of substitute candidates (≥ 2, ≤ effective, ≤ 5) →
    `suplentesOkAR`.
  - art. 19.º n.º 2 (vigor 1999-06-27) + art. 20.º n.º 1 (vigor 2018-08-18): legislature elections
    between 14 September and 14 October, on a Sunday (or national holiday).
* `LO 1/2001` [anexo] (eleição dos órgãos das autarquias locais):
  - art. 13.º a)–d) (vigor 1900-01-01): the *same* Hondt rule with the same tie rule d) (the text
    differs only in "o menor número de votos" and "mandatos que estiverem em causa").
  - art. 23.º n.º 9 (vigor 2021-06-05): substitutes "em número não inferior a um terço, arredondado
    por excesso" → `suplentesOkAut`.
  - art. 15.º n.ºs 2, 4 (vigor 2011-12-01): general local elections between 22 September and
    14 October, on a Sunday or national holiday.
* `DL 319-A/1976` [decreto] (eleição do Presidente da República): art. 11.º n.º 2 (vigor 2005-09-09),
  art. 29.º n.ºs 3–4 (vigor 2011-12-01), art. 113.º-A n.º 2 (vigor 2018-08-18): the run-off timeline
  (the majority rule of art. 10.º / CRP art. 126.º is formalized in `Law/CRP/Presidente.lean`).
* CRP [corpo] art. 148.º (vigor 1997-10-05): 180–230 deputies.

Model: `n` lists indexed `0 … n-1`, votes `v : ℕ → ℕ`, an allocation `s : ℕ → ℕ`. Quotients are
compared exactly by cross-multiplication (`v i / (s i + 1)` vs `v j / (s j + 1)`), no rounding.
`hondt v n M` is the sequential (one mandate at a time) execution of art. 16.º b)–d).

## FINDINGS
* `series_iff_maxmin`: the statute's "series" reading of art. 16.º b)–c) (every term of the series
  of `M` largest quotients beats every term left out) is *equivalent* to the two-list condition
  `v j · s i ≤ v i · (s j + 1)` (`MaxMin`); `hondt_maxmin` + `hondt_sum`: the sequential algorithm
  produces such an allocation with exactly `M` mandates. `hondt_house_mono`: for the sequential
  algorithm (rule d) applied seat by seat, lowest-index fallback) one more mandate in the circle never
  takes a mandate from any list (no "Alabama paradox"). This is a property of that tie resolution, not
  of the statute alone: `house_mono_statute_gap` (votes 6/4/2) shows rule d) forcing `[2,1,1]` with
  4 mandates while `[3,2,0]` satisfies art. 16.º b)–c) with 5 mandates (d) silent: two seats left),
  so a statute-compliant outcome can take list C's mandate away when the circle grows.
* `maxmin_tie_of_ne`, `hondt_unique`: the series reading determines the allocation *uniquely except
  at a boundary tie*: two different allocations satisfying art. 16.º b)–c) force an exact equality
  between a last-elected and a first-excluded quotient (in *both* allocations). Rule d) is needed
  precisely there and nowhere else.
* `tie_fewer_votes_iff_fewer_seats`: at a tie of the series, "a lista que tiver obtido menor número
  de votos" (rule d) is exactly the list that already holds *fewer* mandates (smaller divisor); with
  `best_tie` the algorithm implements rule d).
* `rule_d_gap_equal_votes`: rule d) does not decide between tied lists with *equal* votes
  (100/100 votes, 1 mandate: both outcomes satisfy art. 16.º) — the statute is silent (no lot drawing
  in art. 16.º); our `best` falls back to the lowest index, which is *not* statutory.
* `rule_d_gap_two_seats`: rule d) speaks only of "restar um só mandato"; with votes 6/4/2 and 5
  mandates, three terms tie for the last two seats and three different allocations satisfy
  art. 16.º b)–c). Applying d) seat by seat (our `hondt`) gives `[2,2,1]`, the same as giving both
  seats to the two lists with fewest votes.
* `maxmin_vote_mono`, `hondt_vote_mono`: strictly more votes for a list (others weakly fewer) never
  costs it a mandate — under *any* tie resolution (no tie-break assumption needed).
* `maxmin_order`, `maxmin_equal_votes`, `maxmin_zero_votes`: more votes ⇒ at least as many mandates;
  equal positive votes ⇒ mandates differ by at most 1; a list with 0 votes gets nothing unless all lists have 0.
* `maxmin_lower`, `threshold_k_seats`: `v i · (M + 1) ≤ V · (s i + 1)`; hence a share strictly above
  `k/(M+1)` guarantees `k` mandates. `threshold_tight`: the bound is attained even with rule d)
  deciding the tie (2 of 3 votes, 2 mandates → only 1).
* `lower_quota`: Hondt always respects the lower quota `⌊M·v i / V⌋ ≤ s i`.
* `maxmin_upper`: `s i · V + v i ≤ v i · (M + n)`, i.e. a list exceeds its exact quota `M·v i/V` by at most `n − 1`;
  `upper_quota_violated`: the upper quota *can* be exceeded (votes 1/1/4, 3 mandates: quota 2, gets 3).
* `majority_half`, `majority_odd`: an absolute majority of votes in a circle guarantees at least half
  of the circle's mandates, and an absolute majority when `M` is odd; `majority_even_counterexample`:
  not when `M` is even (51/49 with 2 mandates → 1/1); `majority_not_aggregated`: across circles a
  national majority of votes (4 of 7) can yield a minority of mandates (1 of 3) — that example uses a
  0-vote list and a rule-d) tie; `majority_not_aggregated_strict` gives a tie-free one (7 of 13 → 1 of 3).
* `maxmin_merge`: a coalition of two lists never gets fewer mandates than the two lists running
  separately, unless there is an exact boundary tie; `merge_tie_example`: with a tie (and the
  statute silent between equal-vote lists) the coalition can do worse (1/1/1 votes, 2 mandates).
* `suplentesAR_feasible_iff`: art. 15.º n.º 1 (≥ 2 substitutes but ≤ number of effective
  candidates) is unsatisfiable for a circle with fewer than 2 mandates; art. 13.º n.º 2 allocates by
  Hondt on electors and nothing guarantees ≥ 2 (`mapa_one_seat_possible` in a toy map), so the two
  provisions can conflict. The local-election rule (art. 23.º n.º 9) is always satisfiable.
* `map_window_feasible_iff`, `map_window_at_dissolution`: the CNE map windows of art. 13.º n.ºs 4–5
  are feasible iff the antecedence is ≥ 53 days; the 55-day dissolution minimum of art. 19.º n.º 1
  leaves exactly a 3-day window (55, 54, 53 days before) starting on the day of the decree itself.
* `ar_window_four_sundays`, `aut_window_three_sundays`: for every year, the AR window
  (14 Sep–14 Oct) contains ≥ 4 Sundays and the local window (22 Sep–14 Oct) ≥ 3 Sundays, so the
  "domingo" requirement never makes the windows empty.

## Left out
* The actual electors per circle (not in the DB), hence the real 226-seat map; the vote counting
  and nullity rules; distribution inside lists (art. 17.º) beyond the trivial order; vacancies
  (art. 18.º); the number of members of each local organ (Lei 169/99); the PR majority rule (covered
  in `Law/CRP/Presidente.lean`); national holidays (Código do Trabalho).
-/

namespace Law.Eleicoes.Hondt

/-! ## Finite sums over list indices -/

/-- `sumTo f n = f 0 + … + f (n-1)`. -/
def sumTo (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo f n + f n

theorem sumTo_le {f g : Nat → Nat} : ∀ {n : Nat}, (∀ j, j < n → f j ≤ g j) → sumTo f n ≤ sumTo g n
  | 0, _ => Nat.le_refl _
  | n + 1, h => by
    have h1 := sumTo_le (n := n) (fun j hj => h j (by omega))
    have h2 := h n (by omega)
    simp only [sumTo]; omega

theorem sumTo_lt {f g : Nat → Nat} : ∀ {n i : Nat}, (∀ j, j < n → f j ≤ g j) → i < n → f i < g i →
    sumTo f n < sumTo g n
  | 0, _, _, hi, _ => absurd hi (Nat.not_lt_zero _)
  | n + 1, i, h, hi, hfi => by
    simp only [sumTo]
    by_cases hin : i = n
    · subst hin
      have := sumTo_le (n := i) (fun j hj => h j (by omega)); omega
    · have := sumTo_lt (n := n) (fun j hj => h j (by omega)) (by omega) hfi
      have := h n (by omega); omega

theorem sumTo_add (f g : Nat → Nat) : ∀ n, sumTo (fun j => f j + g j) n = sumTo f n + sumTo g n
  | 0 => rfl
  | n + 1 => by simp only [sumTo, sumTo_add f g n]; omega

theorem sumTo_mul (c : Nat) (f : Nat → Nat) : ∀ n, sumTo (fun j => c * f j) n = c * sumTo f n
  | 0 => by simp [sumTo]
  | n + 1 => by simp only [sumTo, sumTo_mul c f n, Nat.mul_add]

theorem sumTo_mul_right (c : Nat) (f : Nat → Nat) (n : Nat) :
    sumTo (fun j => f j * c) n = sumTo f n * c := by
  rw [Nat.mul_comm, ← sumTo_mul c f n]
  congr 1; funext j; exact Nat.mul_comm _ _

theorem sumTo_zero : ∀ n, sumTo (fun _ => 0) n = 0
  | 0 => rfl
  | n + 1 => by simp [sumTo, sumTo_zero n]

theorem sumTo_one : ∀ n, sumTo (fun _ => 1) n = n
  | 0 => rfl
  | n + 1 => by simp [sumTo, sumTo_one n]

theorem sumTo_ind_out (i c : Nat) : ∀ n, n ≤ i → sumTo (fun j => if j = i then c else 0) n = 0
  | 0, _ => rfl
  | n + 1, h => by
    simp only [sumTo, sumTo_ind_out i c n (by omega)]
    rw [if_neg (by omega)]

theorem sumTo_ind (i c : Nat) : ∀ n, i < n → sumTo (fun j => if j = i then c else 0) n = c
  | 0, h => absurd h (Nat.not_lt_zero _)
  | n + 1, h => by
    simp only [sumTo]
    by_cases hin : n = i
    · subst hin; rw [sumTo_ind_out n c n (Nat.le_refl _), if_pos rfl]; omega
    · rw [sumTo_ind i c n (by omega), if_neg hin]; omega

/-- If two allocations have the same total and one list has strictly more in `s`, some list has
strictly more in `t`. -/
theorem exists_gt_of_sum_eq {s t : Nat → Nat} {n i : Nat} (hsum : sumTo s n = sumTo t n)
    (hi : i < n) (hlt : t i < s i) : ∃ j, j < n ∧ s j < t j := by
  apply Classical.byContradiction
  intro hc
  have hle : ∀ j, j < n → t j ≤ s j := fun j hj => Nat.not_lt.mp (fun h => hc ⟨j, hj, h⟩)
  have := sumTo_lt hle hi hlt
  omega

/-! ## Cross-multiplied quotient comparison -/

/-- `a/b ≥ c/d ≥ e/f ⇒ a/b ≥ e/f` (cross-multiplied, `d > 0`). -/
theorem cross_trans {a b c d e f : Nat} (hd : 0 < d) (h1 : c * b ≤ a * d) (h2 : e * d ≤ c * f) :
    e * b ≤ a * f := by
  apply Nat.le_of_mul_le_mul_right (c := d) _ hd
  calc e * b * d = (e * d) * b := by rw [Nat.mul_right_comm]
    _ ≤ (c * f) * b := Nat.mul_le_mul_right _ h2
    _ = (c * b) * f := by rw [Nat.mul_right_comm]
    _ ≤ (a * d) * f := Nat.mul_le_mul_right _ h1
    _ = a * f * d := by rw [Nat.mul_right_comm]

/-- Strict variant: `a/b > c/d ≥ e/f ⇒ a/b > e/f`. -/
theorem cross_trans_lt {a b c d e f : Nat} (_hd : 0 < d) (hf : 0 < f) (h1 : c * b < a * d)
    (h2 : e * d ≤ c * f) : e * b < a * f := by
  apply Nat.lt_of_mul_lt_mul_right (a := d)
  calc e * b * d = (e * d) * b := by rw [Nat.mul_right_comm]
    _ ≤ (c * f) * b := Nat.mul_le_mul_right _ h2
    _ = (c * b) * f := by rw [Nat.mul_right_comm]
    _ < (a * d) * f := Nat.mul_lt_mul_of_pos_right h1 hf
    _ = a * f * d := by rw [Nat.mul_right_comm]

/-! ## Art. 16.º — the Hondt rule -/

/-- List `i`'s next term of the series beats list `j`'s next term: a strictly larger quotient
`v i / (s i + 1) > v j / (s j + 1)`, or an equal quotient and fewer votes (rule d).
Source: Lei 14/1979 [decreto] art. 16 b), d) (vigor 1900-01-01); LO 1/2001 [anexo] art. 13 b), d)
(vigor 1900-01-01). -/
def better (v s : Nat → Nat) (i j : Nat) : Bool :=
  decide (v j * (s i + 1) < v i * (s j + 1)) ||
    (decide (v i * (s j + 1) = v j * (s i + 1)) && decide (v i < v j))

/-- The list receiving the next mandate among lists `0 … n-1`. Ties not resolved by rule d) (equal
votes) go to the lowest index — this fallback is NOT in the statute (see `rule_d_gap_equal_votes`).
Source: Lei 14/1979 [decreto] art. 16 b)–d) (vigor 1900-01-01). -/
def best (v s : Nat → Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => if better v s k (best v s k) then k else best v s k

/-- Give one more mandate to list `w`. -/
def bump (s : Nat → Nat) (w : Nat) : Nat → Nat := fun i => if i = w then s i + 1 else s i

/-- Mandates of each list after distributing `M` mandates term by term (art. 16.º c): each list gets
as many mandates as its terms in the series).
Source: Lei 14/1979 [decreto] art. 16 a)–d) (vigor 1900-01-01); LO 1/2001 [anexo] art. 13 a)–d). -/
def hondt (v : Nat → Nat) (n : Nat) : Nat → Nat → Nat
  | 0 => fun _ => 0
  | M + 1 => bump (hondt v n M) (best v (hondt v n M) n)

/-- Votes / allocation given as a list. -/
def ofList (l : List Nat) : Nat → Nat := fun i => l.getD i 0

/-- Hondt on a list of vote totals, result as a list. -/
def seatsL (l : List Nat) (M : Nat) : List Nat :=
  (List.range l.length).map (hondt (ofList l) l.length M)

/-- The statute's literal reading of art. 16.º b)–c): every term `v i / k` that is in the series
(`1 ≤ k ≤ s i`) is at least every term `v j / k'` left out (`k' > s j`).
Source: Lei 14/1979 [decreto] art. 16 b)–c) (vigor 1900-01-01). -/
def Series (v : Nat → Nat) (n : Nat) (s : Nat → Nat) : Prop :=
  ∀ i, i < n → ∀ j, j < n → ∀ k k', 1 ≤ k → k ≤ s i → s j < k' → v j * k ≤ v i * k'

/-- Two-list form: the last term of list `i` (`v i / s i`) is ≥ the first excluded term of list `j`. -/
def MaxMin (v : Nat → Nat) (n : Nat) (s : Nat → Nat) : Prop :=
  ∀ i, i < n → ∀ j, j < n → v j * s i ≤ v i * (s j + 1)

instance (v : Nat → Nat) (n : Nat) (s : Nat → Nat) : Decidable (MaxMin v n s) := by
  unfold MaxMin; exact inferInstance

/-- There is an exact equality between a last-elected and a first-excluded quotient. -/
def BoundaryTie (v : Nat → Nat) (n : Nat) (s : Nat → Nat) : Prop :=
  ∃ i j, i < n ∧ j < n ∧ i ≠ j ∧ 0 < s i ∧ v i * (s j + 1) = v j * s i

theorem series_iff_maxmin (v : Nat → Nat) (n : Nat) (s : Nat → Nat) :
    Series v n s ↔ MaxMin v n s := by
  constructor
  · intro h i hi j hj
    by_cases h0 : s i = 0
    · rw [h0, Nat.mul_zero]; exact Nat.zero_le _
    · exact h i hi j hj (s i) (s j + 1) (by omega) (Nat.le_refl _) (by omega)
  · intro h i hi j hj k k' hk hks hk'
    have hsi : 0 < s i := by omega
    have hm := h i hi j hj
    apply Nat.le_of_mul_le_mul_right (c := s i) _ hsi
    calc v j * k * s i = k * (v j * s i) := by ac_rfl
      _ ≤ k * (v i * (s j + 1)) := Nat.mul_le_mul_left _ hm
      _ ≤ s i * (v i * (s j + 1)) := Nat.mul_le_mul_right _ hks
      _ ≤ s i * (v i * k') := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (by omega))
      _ = v i * k' * s i := by ac_rfl

theorem best_le (v s : Nat → Nat) : ∀ k, best v s (k + 1) ≤ k
  | 0 => by simp [best]
  | k + 1 => by
    have ih := best_le v s k
    show (if better v s (k + 1) (best v s (k + 1)) = true then k + 1 else best v s (k + 1)) ≤ k + 1
    split <;> omega

theorem best_lt (v s : Nat → Nat) {n : Nat} (hn : 0 < n) : best v s n < n := by
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
  have := best_le v s k; omega

/-- The chosen list has a maximal next quotient. -/
theorem best_max (v s : Nat → Nat) : ∀ n, ∀ j, j < n →
    v j * (s (best v s n) + 1) ≤ v (best v s n) * (s j + 1)
  | 0, j, hj => absurd hj (Nat.not_lt_zero _)
  | n + 1, j, hj => by
    have ih := best_max v s n
    simp only [best]
    split
    · rename_i hb
      have hb' : v (best v s n) * (s n + 1) ≤ v n * (s (best v s n) + 1) := by
        simp only [better, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hb
        rcases hb with h | ⟨h, _⟩ <;> omega
      by_cases hjn : j = n
      · subst hjn; exact Nat.le_refl _
      · exact cross_trans (Nat.succ_pos _) hb' (ih j (by omega))
    · rename_i hb
      by_cases hjn : j = n
      · subst hjn
        simp only [better, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, not_or] at hb
        omega
      · exact ih j (by omega)

/-- Rule d) is implemented: among lists whose next quotient ties with the chosen one, the chosen
list has the fewest votes. -/
theorem best_tie (v s : Nat → Nat) : ∀ n, ∀ j, j < n →
    v j * (s (best v s n) + 1) = v (best v s n) * (s j + 1) → v (best v s n) ≤ v j
  | 0, j, hj, _ => absurd hj (Nat.not_lt_zero _)
  | n + 1, j, hj, heq => by
    have ih := best_tie v s n
    have imax := best_max v s n
    simp only [best] at heq ⊢
    split at heq
    · rename_i hb
      rw [if_pos hb]
      by_cases hjn : j = n
      · subst hjn; exact Nat.le_refl _
      · simp only [better, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hb
        rcases hb with hlt | ⟨htie, hv⟩
        · -- strict: contradiction with maximality of the old best
          have h3 : v j * (s n + 1) < v n * (s j + 1) :=
            cross_trans_lt (Nat.succ_pos _) (Nat.succ_pos _) hlt (imax j (by omega))
          omega
        · -- j ties with n, n ties with best: j ties with best
          have e1 : v j * (s (best v s n) + 1) ≤ v (best v s n) * (s j + 1) := imax j (by omega)
          have e2 : v (best v s n) * (s j + 1) ≤ v j * (s (best v s n) + 1) :=
            cross_trans (c := v n) (d := s n + 1) (Nat.succ_pos _) (by omega) (by omega)
          have := ih j (by omega) (Nat.le_antisymm e1 e2)
          omega
    · rename_i hb
      rw [if_neg hb]
      by_cases hjn : j = n
      · subst hjn
        simp only [better, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, not_or,
          not_and] at hb
        exact Nat.not_lt.mp (hb.2 (by omega))
      · exact ih j (by omega) heq

theorem sumTo_bump (s : Nat → Nat) {w n : Nat} (hw : w < n) :
    sumTo (bump s w) n = sumTo s n + 1 := by
  have : bump s w = fun i => s i + (if i = w then 1 else 0) := by
    funext i; simp only [bump]; split <;> omega
  rw [this, sumTo_add, sumTo_ind w 1 n hw]

/-- Art. 16.º b): the series has exactly `M` terms — total mandates = magnitude. -/
theorem hondt_sum (v : Nat → Nat) {n : Nat} (hn : 0 < n) : ∀ M, sumTo (hondt v n M) n = M
  | 0 => sumTo_zero n
  | M + 1 => by
    simp only [hondt]
    rw [sumTo_bump _ (best_lt v _ hn), hondt_sum v hn M]

/-- The sequential algorithm produces an allocation satisfying the series reading. -/
theorem hondt_maxmin (v : Nat → Nat) (n : Nat) : ∀ M, MaxMin v n (hondt v n M)
  | 0 => by intro i _ j _; simp [hondt]
  | M + 1 => by
    have ih := hondt_maxmin v n M
    intro i hi j hj
    simp only [hondt, bump]
    generalize hw : best v (hondt v n M) n = w
    have bm := best_max v (hondt v n M) n
    rw [hw] at bm
    by_cases hiw : i = w <;> by_cases hjw : j = w
    · subst hiw; subst hjw; simp only [if_true]
      exact Nat.mul_le_mul_left _ (by omega)
    · subst hiw; rw [if_pos rfl, if_neg hjw]; exact bm j hj
    · subst hjw; rw [if_neg hiw, if_pos rfl]
      exact Nat.le_trans (ih i hi j hj) (Nat.mul_le_mul_left _ (by omega))
    · rw [if_neg hiw, if_neg hjw]; exact ih i hi j hj

theorem hondt_series (v : Nat → Nat) (n M : Nat) : Series v n (hondt v n M) :=
  (series_iff_maxmin v n _).mpr (hondt_maxmin v n M)

/-- No Alabama paradox *for the sequential algorithm* (rule d) seat by seat, lowest-index fallback):
one more mandate in the circle never takes a mandate from a list. Not a consequence of art. 16.º
b)–c) alone — see `house_mono_statute_gap`. -/
theorem hondt_house_mono (v : Nat → Nat) (n M i : Nat) : hondt v n M i ≤ hondt v n (M + 1) i := by
  simp only [hondt, bump]; split <;> omega

theorem hondt_house_mono' (v : Nat → Nat) (n i : Nat) {M M' : Nat} (h : M ≤ M') :
    hondt v n M i ≤ hondt v n M' i := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (hondt_house_mono v n _ i)

/-! ## Uniqueness up to boundary ties -/

/-- Two allocations satisfying art. 16.º b)–c) with the same number of mandates that differ force an
exact tie between a last-elected and a first-excluded quotient, in both allocations. -/
theorem maxmin_tie_of_ne {v s t : Nat → Nat} {n : Nat} (hs : MaxMin v n s) (ht : MaxMin v n t)
    (hsum : sumTo s n = sumTo t n) {i : Nat} (hi : i < n) (hlt : t i < s i) :
    ∃ j, j < n ∧ j ≠ i ∧ 0 < s i ∧ 0 < t j ∧
      v i * (s j + 1) = v j * s i ∧ v j * (t i + 1) = v i * t j := by
  obtain ⟨j, hj, hsj⟩ := exists_gt_of_sum_eq hsum hi hlt
  have A := hs i hi j hj
  have B := ht j hj i hi
  have C : v i * (s j + 1) ≤ v i * t j := Nat.mul_le_mul_left _ (by omega)
  have D : v j * (t i + 1) ≤ v j * s i := Nat.mul_le_mul_left _ (by omega)
  refine ⟨j, hj, ?_, by omega, by omega, ?_, ?_⟩
  · intro h; subst h; omega
  · exact Nat.le_antisymm (Nat.le_trans C (Nat.le_trans B D)) A
  · exact Nat.le_antisymm (Nat.le_trans D (Nat.le_trans A C)) B

/-- Without a boundary tie in the Hondt result, it is the *only* allocation of `M` mandates
satisfying art. 16.º b)–c): rule d) and our index fallback are irrelevant. -/
theorem hondt_unique {v : Nat → Nat} {n M : Nat} (hn : 0 < n)
    (hnt : ¬ BoundaryTie v n (hondt v n M)) {s : Nat → Nat} (hs : Series v n s)
    (hsum : sumTo s n = M) : ∀ i, i < n → s i = hondt v n M i := by
  intro i hi
  have hs' := (series_iff_maxmin v n s).mp hs
  have hh := hondt_maxmin v n M
  have hhs := hondt_sum v hn M
  apply Classical.byContradiction
  intro hne
  rcases Nat.lt_or_gt_of_ne hne with h | h
  · obtain ⟨j, hj, hji, hpos, _, e1, _⟩ := maxmin_tie_of_ne hh hs' (by omega) hi h
    exact hnt ⟨i, j, hi, hj, fun e => hji e.symm, hpos, e1⟩
  · obtain ⟨j, hj, hji, _, hpos, _, e2⟩ := maxmin_tie_of_ne hs' hh (by omega) hi h
    exact hnt ⟨j, i, hj, hi, hji, hpos, e2⟩

/-- Rule d) "a lista que tiver obtido menor número de votos" = the list with fewer mandates so far:
at a tie of next quotients, fewer votes ⇔ smaller divisor. -/
theorem tie_fewer_votes_iff_fewer_seats {vi vj si sj : Nat} (hpos : 0 < vi + vj)
    (htie : vi * (sj + 1) = vj * (si + 1)) : vi < vj ↔ si < sj := by
  constructor
  · intro h
    have : vi * (si + 1) < vj * (si + 1) := Nat.mul_lt_mul_of_pos_right h (Nat.succ_pos _)
    have : vi * (si + 1) < vi * (sj + 1) := by omega
    have := Nat.lt_of_mul_lt_mul_left this
    omega
  · intro h
    apply Classical.byContradiction
    intro hn
    have hge : vj ≤ vi := Nat.not_lt.mp hn
    have hvj : 0 < vj := by
      apply Classical.byContradiction; intro h0
      have h0' : vj = 0 := by omega
      rw [h0', Nat.zero_mul] at htie
      have : vi = 0 := by
        rcases Nat.mul_eq_zero.mp htie with h1 | h1 <;> omega
      omega
    have e1 : vj * (sj + 1) ≤ vi * (sj + 1) := Nat.mul_le_mul_right _ hge
    have e2 : vj * (si + 1) < vj * (sj + 1) := Nat.mul_lt_mul_of_pos_left (by omega) hvj
    omega

/-! ## Monotonicity and proportionality bounds (valid for every allocation satisfying art. 16.º) -/

/-- Vote monotonicity: if list `i` strictly gains votes and no other list gains, `i` does not lose
mandates — whatever tie rule is used. -/
theorem maxmin_vote_mono {v v' s t : Nat → Nat} {n i : Nat} (hs : MaxMin v n s)
    (ht : MaxMin v' n t) (hsum : sumTo s n = sumTo t n) (hi : i < n) (hup : v i < v' i)
    (hoth : ∀ j, j < n → j ≠ i → v' j ≤ v j) : s i ≤ t i := by
  apply Nat.not_lt.mp
  intro hlt
  obtain ⟨j, hj, hsj⟩ := exists_gt_of_sum_eq hsum hi hlt
  have hji : j ≠ i := by intro h; subst h; omega
  have A := hs i hi j hj                       -- v j * s i ≤ v i * (s j + 1)
  have B := ht j hj i hi                       -- v' i * t j ≤ v' j * (t i + 1)
  have C : v i * (s j + 1) ≤ v i * t j := Nat.mul_le_mul_left _ (by omega)
  have D : v i * t j < v' i * t j := Nat.mul_lt_mul_of_pos_right hup (by omega)
  have E : v' j * (t i + 1) ≤ v j * (t i + 1) := Nat.mul_le_mul_right _ (hoth j hj hji)
  have F : v j * (t i + 1) ≤ v j * s i := Nat.mul_le_mul_left _ (by omega)
  omega

theorem hondt_vote_mono {v v' : Nat → Nat} {n M i : Nat} (hi : i < n) (hup : v i < v' i)
    (hoth : ∀ j, j < n → j ≠ i → v' j ≤ v j) : hondt v n M i ≤ hondt v' n M i := by
  have hn : 0 < n := by omega
  exact maxmin_vote_mono (hondt_maxmin v n M) (hondt_maxmin v' n M)
    (by rw [hondt_sum v hn, hondt_sum v' hn]) hi hup hoth

/-- More votes ⇒ at least as many mandates. -/
theorem maxmin_order {v s : Nat → Nat} {n i j : Nat} (hs : MaxMin v n s) (hi : i < n) (hj : j < n)
    (hv : v j < v i) : s j ≤ s i := by
  apply Nat.not_lt.mp
  intro h
  have A := hs j hj i hi   -- v i * s j ≤ v j * (s i + 1)
  have B : v j * (s i + 1) ≤ v j * s j := Nat.mul_le_mul_left _ (by omega)
  have C : v j * s j < v i * s j := Nat.mul_lt_mul_of_pos_right hv (by omega)
  omega

/-- Equal votes ⇒ mandates differ by at most one. -/
theorem maxmin_equal_votes {v s : Nat → Nat} {n i j : Nat} (hs : MaxMin v n s) (hi : i < n)
    (hj : j < n) (hv : v i = v j) (hpos : 0 < v i) : s j ≤ s i + 1 := by
  apply Nat.not_lt.mp
  intro h
  have A := hs j hj i hi   -- v i * s j ≤ v j * (s i + 1)
  rw [← hv] at A
  have : v i * (s i + 1) < v i * s j := Nat.mul_lt_mul_of_pos_left (by omega) hpos
  omega

/-- A list with no votes gets no mandate unless every list has no votes. -/
theorem maxmin_zero_votes {v s : Nat → Nat} {n i j : Nat} (hs : MaxMin v n s) (hi : i < n)
    (hj : j < n) (hv0 : v i = 0) (hvj : 0 < v j) : s i = 0 := by
  apply Classical.byContradiction
  intro h
  have A := hs i hi j hj
  rw [hv0, Nat.zero_mul] at A
  have : 0 < v j * s i := Nat.mul_pos hvj (by omega)
  omega

/-- Key inequality: `v i · (M + 1) ≤ V · (s i + 1)`. -/
theorem maxmin_lower {v s : Nat → Nat} {n i : Nat} (hs : MaxMin v n s) (hi : i < n) :
    v i * (sumTo s n + 1) ≤ sumTo v n * (s i + 1) := by
  have hpt : ∀ j, j < n → v i * s j + (if j = i then v i else 0) ≤ v j * (s i + 1) := by
    intro j hj
    by_cases hji : j = i
    · subst hji; rw [if_pos rfl, Nat.mul_succ]; exact Nat.le_refl _
    · rw [if_neg hji, Nat.add_zero]; exact hs j hj i hi
  have := sumTo_le hpt
  rw [sumTo_add, sumTo_mul, sumTo_ind i _ n hi, sumTo_mul_right] at this
  rw [Nat.mul_succ]; exact this

/-- A share strictly above `k/(M+1)` guarantees `k` mandates. -/
theorem threshold_k_seats {v s : Nat → Nat} {n i k : Nat} (hs : MaxMin v n s) (hi : i < n)
    (h : k * sumTo v n < v i * (sumTo s n + 1)) : k ≤ s i := by
  apply Nat.not_lt.mp
  intro hlt
  have A := maxmin_lower hs hi
  have B : sumTo v n * (s i + 1) ≤ sumTo v n * k := Nat.mul_le_mul_left _ hlt
  rw [Nat.mul_comm k] at h
  omega

/-- Lower quota: `⌊M · v i / V⌋ ≤ s i`. -/
theorem lower_quota {v s : Nat → Nat} {n i : Nat} (hs : MaxMin v n s) (hi : i < n)
    (hV : 0 < sumTo v n) : sumTo s n * v i / sumTo v n ≤ s i := by
  have A := maxmin_lower hs hi
  by_cases h0 : v i = 0
  · rw [h0, Nat.mul_zero, Nat.zero_div]; exact Nat.zero_le _
  · have : sumTo s n * v i < (s i + 1) * sumTo v n := by
      rw [Nat.mul_comm (s i + 1), Nat.mul_comm (sumTo s n)]
      have : v i * sumTo s n < v i * (sumTo s n + 1) :=
        Nat.mul_lt_mul_of_pos_left (Nat.lt_succ_self _) (by omega)
      omega
    have := (Nat.div_lt_iff_lt_mul hV).mpr this
    omega

/-- Upper bound: `s i · V + v i ≤ v i · (M + n)`; a list exceeds its exact quota by at most `n − 1`. -/
theorem maxmin_upper {v s : Nat → Nat} {n i : Nat} (hs : MaxMin v n s) (hi : i < n) :
    s i * sumTo v n + v i ≤ v i * (sumTo s n + n) := by
  have hpt : ∀ j, j < n → s i * v j + (if j = i then v i else 0) ≤ v i * (s j + 1) := by
    intro j hj
    by_cases hji : j = i
    · subst hji; rw [if_pos rfl, Nat.mul_succ, Nat.mul_comm]; exact Nat.le_refl _
    · rw [if_neg hji, Nat.add_zero, Nat.mul_comm]; exact hs i hi j hj
  have := sumTo_le hpt
  rw [sumTo_add, sumTo_mul, sumTo_ind i _ n hi, sumTo_mul, sumTo_add, sumTo_one] at this
  exact this

/-- An absolute majority of votes in a circle guarantees at least half of its mandates. -/
theorem majority_half {v s : Nat → Nat} {n i : Nat} (hs : MaxMin v n s) (hi : i < n)
    (h : sumTo v n < 2 * v i) : sumTo s n ≤ 2 * s i := by
  have hk : (sumTo s n + 1) / 2 * sumTo v n < v i * (sumTo s n + 1) := by
    have e1 : 2 * ((sumTo s n + 1) / 2) * sumTo v n ≤ (sumTo s n + 1) * sumTo v n :=
      Nat.mul_le_mul_right _ (by omega)
    have e2 : (sumTo s n + 1) * sumTo v n < (sumTo s n + 1) * (2 * v i) :=
      Nat.mul_lt_mul_of_pos_left h (Nat.succ_pos _)
    have e3 : 2 * ((sumTo s n + 1) / 2) * sumTo v n = 2 * ((sumTo s n + 1) / 2 * sumTo v n) := by
      rw [Nat.mul_assoc]
    have e4 : (sumTo s n + 1) * (2 * v i) = 2 * (v i * (sumTo s n + 1)) := by ac_rfl
    omega
  have := threshold_k_seats hs hi hk
  omega

theorem majority_odd {v s : Nat → Nat} {n i : Nat} (hs : MaxMin v n s) (hi : i < n)
    (h : sumTo v n < 2 * v i) (hodd : sumTo s n % 2 = 1) : sumTo s n < 2 * s i := by
  have := majority_half hs hi h; omega

/-! ## Coalitions: merging two lists -/

/-- Votes after lists `0` and `n` run as one coalition list (index `0`), on lists `0 … n-1`. -/
def mergeVotes (v : Nat → Nat) (n : Nat) : Nat → Nat := fun j => if j = 0 then v 0 + v n else v j

/-- Hondt rewards coalitions: a coalition never gets fewer mandates than its two members running
separately, except through an exact boundary tie (in both elections). -/
theorem maxmin_merge {v s t : Nat → Nat} {n : Nat} (hn : 0 < n) (hs : MaxMin v (n + 1) s)
    (ht : MaxMin (mergeVotes v n) n t) (hsum : sumTo s (n + 1) = sumTo t n) :
    s 0 + s n ≤ t 0 ∨ ∃ j, 0 < j ∧ j < n ∧ v j * s 0 = v 0 * (s j + 1) ∧
      v j * s n = v n * (s j + 1) ∧ (v 0 + v n) * t j = v j * (t 0 + 1) := by
  by_cases h : s 0 + s n ≤ t 0
  · exact Or.inl h
  · right
    let s' : Nat → Nat := fun j => s j + (if j = 0 then s n else 0)
    have hs' : sumTo s' n = sumTo t n := by
      show sumTo (fun j => s j + (if j = 0 then s n else 0)) n = sumTo t n
      rw [sumTo_add, sumTo_ind 0 _ n hn, ← hsum]; rfl
    have e0 : s' 0 = s 0 + s n := by simp [s']
    have h0 : t 0 < s' 0 := by omega
    obtain ⟨j, hj, hsj⟩ := exists_gt_of_sum_eq hs' hn h0
    have hj0 : j ≠ 0 := by
      intro e; subst e; omega
    have hsj' : s j < t j := by simp only [s', if_neg hj0] at hsj; omega
    have A0 := hs 0 (by omega) j (by omega)
    have An := hs n (by omega) j (by omega)
    have Bt := ht j hj 0 hn
    simp only [mergeVotes, if_neg hj0, if_true] at Bt
    have C : (v 0 + v n) * (s j + 1) ≤ (v 0 + v n) * t j := Nat.mul_le_mul_left _ (by omega)
    have D : v j * (t 0 + 1) ≤ v j * s 0 + v j * s n := by
      rw [← Nat.mul_add]; exact Nat.mul_le_mul_left _ (by omega)
    rw [Nat.add_mul] at C
    refine ⟨j, by omega, hj, ?_⟩
    generalize v j * s 0 = X0 at *
    generalize v j * s n = Xn at *
    generalize v 0 * (s j + 1) = Y0 at *
    generalize v n * (s j + 1) = Yn at *
    generalize (v 0 + v n) * t j = Q at *
    generalize v j * (t 0 + 1) = R at *
    omega

/-- The tie exception is real: votes 1/1/1 (lists 0, 1, 2) and 2 mandates — "lists 0 and 2 elected"
satisfies art. 16.º (three equal-vote lists: rule d) is silent), while the coalition of lists 0 and 2
(`mergeVotes _ 2`: 2 votes, index 0) against list 1 gets only 1 (the tie 2/2 = 1/1 goes to list 1 by
rule d). -/
theorem merge_tie_example :
    MaxMin (ofList [1, 1, 1]) 3 (ofList [1, 0, 1]) ∧ seatsL [2, 1] 2 = [1, 1] ∧
      hondt (mergeVotes (ofList [1, 1, 1]) 2) 2 2 0 = 1 := by
  decide +kernel

/-! ## Concrete counterexamples and gaps (statute-determined unless said otherwise) -/

/-- Majority of votes with an even magnitude: 51 / 49 votes, 2 mandates → 1 / 1. -/
theorem majority_even_counterexample : seatsL [51, 49] 2 = [1, 1] := by decide +kernel

/-- Threshold is tight even with rule d) deciding: 2 of 3 votes (= 2/(M+1)) and 2 mandates → only
1 mandate (the tie 2/2 = 1/1 goes to the list with fewer votes). -/
theorem threshold_tight : seatsL [2, 1] 2 = [1, 1] := by decide +kernel

/-- Upper quota can be exceeded: votes 1/1/4, 3 mandates; list 3's quota is 3·4/6 = 2, it gets 3. -/
theorem upper_quota_violated : seatsL [1, 1, 4] 3 = [0, 0, 3] ∧ 3 * 4 / 6 < 3 := by decide +kernel

/-- Across two circles (1 and 2 mandates), list A has 4 of 7 votes but 1 of 3 mandates. -/
theorem majority_not_aggregated :
    seatsL [0, 1] 1 = [0, 1] ∧ seatsL [4, 2] 2 = [1, 1] ∧ 2 * (0 + 4) > (0 + 1) + (4 + 2) ∧
      2 * (0 + 1) < 1 + 2 := by decide +kernel

/-- Tie-free variant: circle 1 (1 mandate) A 1 / B 2, circle 2 (2 mandates) A 6 / B 4 (terms 6, 4, 3:
no tie). A has 7 of 13 votes but 1 of 3 mandates. -/
theorem majority_not_aggregated_strict :
    seatsL [1, 2] 1 = [0, 1] ∧ seatsL [6, 4] 2 = [1, 1] ∧
      ¬ BoundaryTie (ofList [1, 2]) 2 (ofList [0, 1]) ∧ ¬ BoundaryTie (ofList [6, 4]) 2 (ofList [1, 1]) ∧
      2 * (1 + 6) > (1 + 2) + (6 + 4) ∧ 2 * (0 + 1) < 1 + 2 := by
  refine ⟨by decide +kernel, by decide +kernel, ?_, ?_, by decide, by decide⟩ <;>
  · rintro ⟨i, j, hi, hj, hij, _, h⟩
    have : i < 2 := hi; have : j < 2 := hj
    rcases (by omega : i = 0 ∨ i = 1) with rfl | rfl <;>
    rcases (by omega : j = 0 ∨ j = 1) with rfl | rfl <;> simp_all [ofList]

/-- Rule d) is silent for tied lists with equal votes: 100 / 100 votes, 1 mandate — both outcomes
satisfy art. 16.º b)–c), and d) ("menor número de votos") picks neither. -/
theorem rule_d_gap_equal_votes :
    MaxMin (ofList [100, 100]) 2 (ofList [1, 0]) ∧ MaxMin (ofList [100, 100]) 2 (ofList [0, 1]) := by
  decide +kernel

/-- Rule d) speaks only of "restar um só mandato". Votes 6/4/2, 5 mandates: after 3 mandates
(A, B, A) the terms 6/3 = 4/2 = 2/1 tie for the last 2 mandates. Three allocations satisfy
art. 16.º b)–c); seat-by-seat application of d) gives `[2,2,1]` (C, then B). -/
theorem rule_d_gap_two_seats :
    MaxMin (ofList [6, 4, 2]) 3 (ofList [3, 2, 0]) ∧ MaxMin (ofList [6, 4, 2]) 3 (ofList [3, 1, 1]) ∧
    MaxMin (ofList [6, 4, 2]) 3 (ofList [2, 2, 1]) ∧ seatsL [6, 4, 2] 5 = [2, 2, 1] ∧
    seatsL [6, 4, 2] 4 = [2, 1, 1] := by
  decide +kernel

/-- House monotonicity is not a theorem of the statute: votes 6/4/2. With 4 mandates three terms
(6/3 = 4/2 = 2/1) tie for one remaining mandate: `[3,1,0]`, `[2,2,0]`, `[2,1,1]` all satisfy
art. 16.º b)–c) and rule d) ("restar um só mandato") gives it to C → `[2,1,1]`. With 5 mandates two
remain, d) is silent, and `[3,2,0]` satisfies art. 16.º b)–c): C goes from 1 mandate to 0. -/
theorem house_mono_statute_gap :
    MaxMin (ofList [6, 4, 2]) 3 (ofList [3, 1, 0]) ∧ MaxMin (ofList [6, 4, 2]) 3 (ofList [2, 2, 0]) ∧
    MaxMin (ofList [6, 4, 2]) 3 (ofList [2, 1, 1]) ∧ seatsL [6, 4, 2] 4 = [2, 1, 1] ∧
    MaxMin (ofList [6, 4, 2]) 3 (ofList [3, 2, 0]) ∧ 3 + 2 + 0 = 5 ∧ ofList [3, 2, 0] 2 < ofList [2, 1, 1] 2 := by
  decide +kernel

/-- A larger sanity check (6 lists, 48 mandates). -/
example : seatsL [350000, 300000, 180000, 90000, 60000, 50000] 48 = [17, 14, 8, 4, 3, 2] := by
  decide +kernel

/-! ## Art. 13.º — number and distribution of deputies; art. 15.º — substitutes -/

/-- Source: Lei 14/1979 [decreto] art. 13 n.ºs 1–3 (vigor 1999-06-27): 230 = 226 + 2 × 2. -/
def totalDeputados : Nat := 230
def deputadosTerritorio : Nat := 226
def deputadosPorCirculoEstrangeiro : Nat := 2

/-- Art. 13.º n.ºs 1–3 are mutually consistent and within CRP art. 148.º (180–230). -/
theorem ar_numbers_consistent :
    deputadosTerritorio + 2 * deputadosPorCirculoEstrangeiro = totalDeputados ∧
      180 ≤ totalDeputados ∧ totalDeputados ≤ 230 := by decide

/-- The map of art. 13.º n.º 2: Hondt over the electors of each national circle.
Source: Lei 14/1979 [decreto] art. 13 n.º 2 (vigor 1999-06-27). -/
def mapa (eleitores : Nat → Nat) (nCirculos : Nat) : Nat → Nat :=
  hondt eleitores nCirculos deputadosTerritorio

/-- Every circle whose share of electors exceeds `k/227` gets at least `k` deputies. -/
theorem mapa_threshold (e : Nat → Nat) {nc c k : Nat} (hc : c < nc)
    (h : k * sumTo e nc < e c * 227) : k ≤ mapa e nc c := by
  have hn : 0 < nc := by omega
  apply threshold_k_seats (hondt_maxmin e nc _) hc
  rw [hondt_sum e hn]; exact h

/-- Art. 15.º n.º 1: substitutes "em número não inferior a dois nem superior ao dos efectivos, não
podendo exceder cinco". Source: Lei 14/1979 [decreto] art. 15 n.º 1 (vigor 1900-01-01). -/
def suplentesOkAR (mandatos x : Nat) : Prop := 2 ≤ x ∧ x ≤ mandatos ∧ x ≤ 5

/-- Art. 23.º n.º 9: substitutes "em número não inferior a um terço, arredondado por excesso".
Source: LO 1/2001 [anexo] art. 23 n.º 9 (vigor 2021-06-05). -/
def suplentesOkAut (mandatos x : Nat) : Prop := (mandatos + 2) / 3 ≤ x

theorem suplentesAR_feasible_iff (M : Nat) : (∃ x, suplentesOkAR M x) ↔ 2 ≤ M := by
  constructor
  · rintro ⟨x, h1, h2, _⟩; omega
  · intro h; exact ⟨2, by unfold suplentesOkAR; omega⟩

theorem suplentesAut_feasible (M : Nat) : ∃ x, suplentesOkAut M x := ⟨(M + 2) / 3, Nat.le_refl _⟩

/-- Nothing in art. 13.º n.º 2 prevents a 1-deputy circle (toy map with 2 circles and electors in
ratio 300 : 2 — then 226 is split 225 / 1), where art. 15.º n.º 1 is unsatisfiable. -/
theorem mapa_one_seat_possible :
    mapa (ofList [300, 2]) 2 1 = 1 ∧ ¬ ∃ x, suplentesOkAR 1 x := by
  refine ⟨by decide +kernel, ?_⟩
  rw [suplentesAR_feasible_iff]; decide

/-! ## Art. 13.º n.ºs 4–5 vs art. 19.º n.º 1 — the CNE map window -/

/-- `a` = antecedence (days) of the decree marking the election, `m` = days before the election on
which the map is published. n.º 4: between 60 and 55 days; n.º 5: when marked with antecedence
"inferior a 60 dias", between 55 and 53. The map cannot precede the decree (`m ≤ a`).
Source: Lei 14/1979 [decreto] art. 13 n.ºs 4–5 (vigor 1999-06-27). -/
def mapOk (a m : Nat) : Prop :=
  m ≤ a ∧ (if 60 ≤ a then 55 ≤ m ∧ m ≤ 60 else 53 ≤ m ∧ m ≤ 55)

/-- Source: Lei 14/1979 [decreto] art. 19 n.º 1 (vigor 1999-06-27): antecedence ≥ 60 days, or ≥ 55
in case of dissolution. -/
def antecedenciaOk (dissolucao : Bool) (a : Nat) : Prop := if dissolucao then 55 ≤ a else 60 ≤ a

theorem map_window_feasible_iff (a : Nat) : (∃ m, mapOk a m) ↔ 53 ≤ a := by
  constructor
  · rintro ⟨m, hm, h⟩; split at h <;> omega
  · intro h
    by_cases h60 : 60 ≤ a
    · exact ⟨55, by unfold mapOk; rw [if_pos h60]; omega⟩
    · exact ⟨53, by unfold mapOk; rw [if_neg h60]; omega⟩

/-- Every antecedence allowed by art. 19.º leaves a feasible map date. -/
theorem map_window_always_feasible (d : Bool) (a : Nat) (h : antecedenciaOk d a) : ∃ m, mapOk a m := by
  rw [map_window_feasible_iff]; unfold antecedenciaOk at h; split at h <;> omega

/-- At the dissolution minimum (55 days) the map must come out 55, 54 or 53 days before — the first
admissible day is the day of the decree itself. -/
theorem map_window_at_dissolution (m : Nat) : mapOk 55 m ↔ (m = 53 ∨ m = 54 ∨ m = 55) := by
  unfold mapOk; rw [if_neg (by decide)]; omega

/-! ## Election windows contain Sundays (art. 19.º n.º 2 / 20.º n.º 1; LO art. 15.º n.ºs 2, 4) -/

/-- `k` days after 14 September (valid for `k ≤ 30`, i.e. up to 14 October). -/
def daySep14 (y k : Nat) : Date := if k ≤ 16 then ⟨y, 9, 14 + k⟩ else ⟨y, 10, k - 16⟩

theorem toDays_daySep14 (y k : Nat) (hk : k ≤ 30) :
    (daySep14 y k).toDays = Date.toDays ⟨y, 9, 14⟩ + k := by
  unfold daySep14
  split <;> simp [Date.toDays] <;> omega

theorem daySep14_valid (y k : Nat) (hk : k ≤ 30) : (daySep14 y k).valid = true := by
  unfold daySep14
  split <;> simp [Date.valid, Date.daysInMonth] <;> omega

/-- Source: Lei 14/1979 [decreto] art. 19 n.º 2 (vigor 1999-06-27): 14 Sep – 14 Oct (k = 0 … 30). -/
def inARWindow (k : Nat) : Prop := k ≤ 30

/-- Source: LO 1/2001 [anexo] art. 15 n.º 2 (vigor 2011-12-01): 22 Sep – 14 Oct (k = 8 … 30). -/
def inAutWindow (k : Nat) : Prop := 8 ≤ k ∧ k ≤ 30

theorem sunday_in_week (y a : Nat) (ha : a + 6 ≤ 30) :
    ∃ k, a ≤ k ∧ k ≤ a + 6 ∧ (daySep14 y k).weekday = 6 := by
  have hk : ∀ k, k ≤ 30 → (daySep14 y k).weekday = (Date.toDays ⟨y, 9, 14⟩ + k + 2) % 7 := by
    intro k hk; unfold Date.weekday; rw [toDays_daySep14 y k hk]
  let r := (Date.toDays ⟨y, 9, 14⟩ + a + 2) % 7
  refine ⟨a + (6 + 7 - r) % 7, by omega, by omega, ?_⟩
  rw [hk _ (by omega)]
  omega

/-- For every year, the AR legislature window contains at least 4 Sundays. -/
theorem ar_window_four_sundays (y : Nat) : ∃ k1 k2 k3 k4,
    k1 < k2 ∧ k2 < k3 ∧ k3 < k4 ∧ inARWindow k4 ∧
    (daySep14 y k1).weekday = 6 ∧ (daySep14 y k2).weekday = 6 ∧
    (daySep14 y k3).weekday = 6 ∧ (daySep14 y k4).weekday = 6 := by
  obtain ⟨k1, _, _, h1⟩ := sunday_in_week y 0 (by omega)
  obtain ⟨k2, _, _, h2⟩ := sunday_in_week y 7 (by omega)
  obtain ⟨k3, _, _, h3⟩ := sunday_in_week y 14 (by omega)
  obtain ⟨k4, _, _, h4⟩ := sunday_in_week y 21 (by omega)
  exact ⟨k1, k2, k3, k4, by omega, by omega, by omega, by unfold inARWindow; omega, h1, h2, h3, h4⟩

/-- For every year, the local-elections window contains at least 3 Sundays. -/
theorem aut_window_three_sundays (y : Nat) : ∃ k1 k2 k3,
    k1 < k2 ∧ k2 < k3 ∧ inAutWindow k1 ∧ inAutWindow k3 ∧
    (daySep14 y k1).weekday = 6 ∧ (daySep14 y k2).weekday = 6 ∧ (daySep14 y k3).weekday = 6 := by
  obtain ⟨k1, _, _, h1⟩ := sunday_in_week y 8 (by omega)
  obtain ⟨k2, _, _, h2⟩ := sunday_in_week y 15 (by omega)
  obtain ⟨k3, _, _, h3⟩ := sunday_in_week y 22 (by omega)
  exact ⟨k1, k2, k3, by omega, by omega, by unfold inAutWindow; omega,
    by unfold inAutWindow; omega, h1, h2, h3⟩

/-- 3 Sundays is the best guarantee for the local window: in 2024 (Sep 22 is a Sunday) there are 4,
in 2025 (Sep 22 is a Monday) only 3 (Sep 28, Oct 5, Oct 12). -/
example : (daySep14 2025 14).weekday = 6 ∧ (daySep14 2025 21).weekday = 6 ∧
    (daySep14 2025 28).weekday = 6 ∧ (daySep14 2025 7).weekday = 6 := by decide

/-! ## PR run-off timeline (DL 319-A/76 arts. 11.º n.º 2, 29.º n.ºs 3–4, 113.º-A n.º 2) -/

/-- Hours after 0h of the first-round day. Sources: DL 319-A/1976 [decreto] art. 29 n.º 3 (vigor
2011-12-01) "até às 18 horas do segundo dia posterior"; n.º 4 "até às 12 horas do terceiro dia
posterior"; art. 113-A n.º 2 (vigor 2018-08-18) "até às 18 horas do terceiro dia seguinte";
art. 11 n.º 2 (vigor 2005-09-09) second round on the 21st day. -/
def hDesistTop2 : Nat := 2 * 24 + 18
def hDesistOthers : Nat := 3 * 24 + 12
def hEditalTC : Nat := 3 * 24 + 18
def hSegundo : Nat := 21 * 24

/-- The withdrawal cascade closes before the TC edital, which precedes the run-off by 17+ days. -/
theorem pr_timeline_ordered :
    hDesistTop2 < hDesistOthers ∧ hDesistOthers < hEditalTC ∧ hEditalTC < hSegundo ∧
      hEditalTC - hDesistOthers = 6 := by decide

end Law.Eleicoes.Hondt
