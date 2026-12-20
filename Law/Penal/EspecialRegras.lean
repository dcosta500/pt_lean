import Law.Penal.Especial

/-!
# Código Penal, parte especial — the general-part rules applied to the catalogue

The last part of `Law.Penal.Especial`, with the same namespace.

## Formalized
* The limits of arts. 41 and 47 on every frame of `catalogue`, and the attempt of art. 23 n.º 1.
* Art. 374-A n.ºs 1–3: the aggravation by value of arts. 372–374.

## Findings
* On attempt, aggravation, the 25-year cap, special attenuation, corruption and the fine ratio.
  They are described in the header of `Law.Penal.Especial`.

## Other properties
* `catalogue_wellformed`, `agg_dominates`, `agg_mono`, `agg_exact`, `att_shrinks`, `corrAgg_mono`.

## Triaged out
* Listed in the header of `Law.Penal.Especial`.
-/

namespace Law.Penal.Especial

/-! ## Well-formedness of the catalogue against arts. 41 and 47 -/

def wellFormed (f : Frame) : Bool :=
  minPrison ≤ f.lo && f.lo ≤ f.hi && f.hi ≤ absCap &&
  (match f.fine with | none => true | some (a, b) => fineMin ≤ a && a ≤ b)

theorem catalogue_wellformed : catalogue.all (fun p => wellFormed p.f) = true := by decide

/-- Only qualified homicide (132) reaches beyond the general 20-year maximum of art. 41 n.º 1. -/
theorem above_20_only_132 :
    (catalogue.filter (fun p => p.f.hi > maxPrisonRule)).map (·.ref) = ["132 n.º 1"] := by decide

/-! ## Attempt (art. 23 n.º 1) -/

/-- Attempt is punishable: intentional crime, and either the article says so or max > 3 years. -/
def attemptPunishable (p : Prov) : Bool :=
  p.dolo && (p.clause || decide (p.f.hi > attemptThreshold))
/-- The explicit clause is what makes the attempt punishable. -/
def clauseNeeded (p : Prov) : Bool := p.dolo && p.clause && decide (p.f.hi ≤ attemptThreshold)
/-- The explicit clause adds nothing for this number (art. 23 n.º 1 already covers it). -/
def clauseRedundant (p : Prov) : Bool := p.clause && decide (p.f.hi > attemptThreshold)

/-- Fine maximum is 120 days per year of maximum prison (6 ticks per day). -/
def fineRatioOk (f : Frame) : Bool :=
  match f.fine with
  | none => true
  | some (_, b) => b * 6 == f.hi

/-- **Finding.** Catalogued intentional provisions whose attempt is *not* punishable
(max ≤ 3 years and no special clause). -/
theorem attempt_not_punishable :
    (catalogue.filter (fun p => p.dolo && !attemptPunishable p)).map (·.ref) =
    ["135 n.º 1", "143 n.º 1", "144-A n.º 2", "146 a)", "153 n.º 1", "154-C",
     "155 n.º 1 (153.º, 154.º-C)", "158 n.º 1", "167 n.º 1", "167 n.º 2", "170", "176-A n.º 1",
     "176-A n.º 2", "209 n.º 1", "216 n.º 1", "220 n.º 1", "223 n.º 4", "227-A n.º 1", "229 n.º 1",
     "231 n.º 2", "232 n.º 1", "260 n.º 1", "260 n.º 5", "261 n.º 1", "265 n.º 1 b)",
     "265 n.º 2 a)", "328 n.º 1", "328 n.º 2", "372 n.º 2", "375 n.º 2", "375 n.º 3",
     "376 n.º 1", "377 n.º 2", "379 n.º 1"] := by decide

/-- **Finding.** Numbers for which an explicit "a tentativa é punível" clause is indispensable. -/
theorem attempt_clause_needed :
    (catalogue.filter clauseNeeded).map (·.ref) =
    ["134 n.º 1", "154 n.º 1", "154-A n.º 1", "171 n.º 3", "172 n.º 2", "173 n.º 1", "173 n.º 2",
     "174 n.º 1", "174 n.º 2", "176 n.º 4", "176 n.º 5", "176 n.º 6", "176-C n.º 1", "203 n.º 1",
     "205 n.º 1", "208 n.º 1", "212 n.º 1", "215 n.º 1", "215 n.º 2", "217 n.º 1", "219 n.º 1",
     "221 n.º 1", "224 n.º 1", "225 n.º 1", "226 n.º 1", "256 n.º 1", "258 n.º 1", "259 n.º 1",
     "263 n.º 1", "264 n.º 1 (263.º)", "266 n.º 1 b)", "335 n.º 1 b)", "335 n.º 2 a)",
     "335 n.º 2 b)", "367 n.º 1", "374 n.º 2"] := by decide

/-- **Finding.** Numbers covered by an explicit clause although art. 23 n.º 1 already makes their
attempt punishable (max > 3 years). -/
theorem attempt_clause_redundant :
    (catalogue.filter clauseRedundant).map (·.ref) =
    ["171 n.º 1", "171 n.º 2", "171 n.º 4", "172 n.º 1", "172 n.º 3", "176 n.º 1", "176 n.º 2",
     "176 n.º 3", "176 n.º 7", "176-C n.º 3", "205 n.º 4 a)", "205 n.º 4 b)", "205 n.º 5",
     "215 n.º 3", "219 n.º 4 a)", "219 n.º 4 b)", "221 n.º 5 a)", "221 n.º 5 b)", "225 n.º 5 a)",
     "225 n.º 5 b)", "226 n.º 4", "256 n.º 3", "256 n.º 4", "264 n.º 1 (262.º n.º 1)",
     "264 n.º 1 (262.º n.º 2)", "266 n.º 1 a)", "335 n.º 1 a)", "374 n.º 1", "374-A n.º 6 b)",
     "374-A n.º 6 c)"] := by decide

/-- **Finding.** Qualification flips attempt punishability (base: not punishable; qualified:
punishable by art. 23 n.º 1), in each of these (qualified, base) pairs — each qualified frame is
stated by the code as applying to the base conduct (145 a)/b) on 143 n.º 1 / 144-A n.º 2; 158 n.º 2
and 161 n.º 1 on 158 n.º 1; 135 n.º 2; 374-A n.º 6 a) on 372 n.º 2; 375 n.º 1 vs n.º 2; 379 n.º 2;
265 n.º 1 a) vs its privileged n.º 2 a)). -/
theorem attempt_flips_by_qualification :
    [(p145a, p143_1), (p145b, p144A_2), (p158_2, p158_1), (p161_1, p158_1), (p135_2, p135_1),
     (p374A_6a, p372_2), (p375_1, p375_2), (p379_2, p379_1), (p265_1a, p265_2a)].all
      (fun r => attemptPunishable r.1 && !attemptPunishable r.2) = true := by decide

/-- The aggravation of 155 n.º 1 on 154-C (atos preparatórios) is the 2-year frame, not the 154-B
one, so it does *not* flip attempt punishability. -/
theorem no_flip_155_on_154C :
    attemptPunishable p155_153 = false ∧ attemptPunishable p154C = false := by decide

/-! ## Aggravation operators: ∀-properties -/

theorem agg_dominates (f : Frame) :
    f.lo ≤ (agg3 f).lo ∧ f.hi ≤ (agg3 f).hi ∧ f.lo ≤ (agg4 f).lo ∧ f.hi ≤ (agg4 f).hi ∧
    f.lo ≤ (agg2 f).lo ∧ f.hi ≤ (agg2 f).hi := by
  simp only [agg3, agg4, agg2]; omega

/-- **Finding.** ½ ≥ ⅓ ≥ ¼ on every frame: "efeito agravante mais forte" (177 n.º 10, 204 n.º 3)
is always well defined among proportional aggravations. -/
theorem agg_order (f : Frame) :
    (agg4 f).lo ≤ (agg3 f).lo ∧ (agg3 f).lo ≤ (agg2 f).lo ∧
    (agg4 f).hi ≤ (agg3 f).hi ∧ (agg3 f).hi ≤ (agg2 f).hi := by
  simp only [agg3, agg4, agg2]; omega

theorem agg_mono (f g : Frame) (h1 : f.lo ≤ g.lo) (h2 : f.hi ≤ g.hi) :
    (agg3 f).lo ≤ (agg3 g).lo ∧ (agg3 f).hi ≤ (agg3 g).hi ∧
    (agg4 f).lo ≤ (agg4 g).lo ∧ (agg4 f).hi ≤ (agg4 g).hi ∧
    (agg2 f).lo ≤ (agg2 g).lo ∧ (agg2 f).hi ≤ (agg2 g).hi := by
  simp only [agg3, agg4, agg2]; omega

/-- Aggravation is exact (no rounding) on every limit expressed in whole months. -/
theorem agg_exact (m : Nat) : mo m * 4 / 3 * 3 = mo m * 4 ∧ mo m * 5 / 4 * 4 = mo m * 5 ∧
    mo m * 3 / 2 * 2 = mo m * 3 := by
  simp only [mo]; omega

/-! ## Cross-family inversions (art. 147 vs art. 137) -/

/-- **Finding (inversion).** Assault (143 n.º 1) from which death results (147 n.º 1) is punished
with at most 4 years, less than homicide by gross negligence (137 n.º 2, 5 years). -/
theorem inversion_147_vs_137 :
    (death147 p143_1).hi = yr 4 ∧ (death147 p143_1).hi < p137_2.f.hi := by decide

/-- **Finding (inversion).** Privileged assault + death (147 n.º 1 on 146 a)) has a maximum of
2 years 8 months, below even simple negligent homicide (137 n.º 1, 3 years). -/
theorem inversion_147_146_vs_137 :
    (death147 p146a).hi = yr 2 + mo 8 ∧ (death147 p146a).hi < p137_1.f.hi := by decide

/-- Contrast: the qualified assault (145 a)) + death reaches 5 y 4 m, above 137 n.º 2; and 147 n.º 1
on the grave assault (144) gives 2 y 8 m – 13 y 4 m. -/
theorem death147_other :
    (death147 p145a).hi = yr 5 + mo 4 ∧ p137_2.f.hi < (death147 p145a).hi ∧
    death147 p144 = rng (yr 2 + mo 8) (yr 13 + mo 4) := by decide

/-! ## The 25-year cap (art. 41 n.º 3) and art. 327 n.º 2 -/

/-- **Finding.** +⅓ breaches the absolute cap exactly when the base maximum exceeds 18 y 9 m. -/
theorem agg3_exceeds_cap_iff (h : Nat) : h * 4 / 3 > absCap ↔ h > yr 18 + mo 9 := by
  simp only [absCap, yr, mo]; omega

/-- **Finding.** Attack on the President consummated as qualified homicide: 16 – 33 y 4 m. -/
theorem pr_homicide_exceeds_cap : pr327 p132 = rng (yr 16) (yr 33 + mo 4) ∧
    (pr327 p132).hi > absCap := by decide

/-- After the cap, the aggravation has no effect on the maximum (only on the minimum). -/
theorem pr_homicide_capped : cap (pr327 p132) = rng (yr 16) (yr 25) ∧
    (cap (pr327 p132)).hi = p132.f.hi := by decide

/-- On simple homicide 327 n.º 2 gives 10 y 8 m – 21 y 4 m: above the "em regra" 20 years of
art. 41 n.º 1 but within the 25-year cap. -/
theorem pr_simple_homicide : pr327 p131 = rng (yr 10 + mo 8) (yr 21 + mo 4) ∧
    (pr327 p131).hi > maxPrisonRule ∧ (pr327 p131).hi ≤ absCap := by decide

/-- In the whole catalogue only 132 (and 308, outside 327's scope) would breach the cap with +⅓. -/
theorem only_132_breaches :
    (catalogue.filter (fun p => (agg3 p.f).hi > absCap)).map (·.ref) = ["132 n.º 1", "308"] := by
  decide

/-- The strongest sexual-crime aggravation (177 n.º 5/8, +½) applied to the heaviest frame it can
reach (164 n.º 2) stays at 15 years — never near the cap. -/
theorem sexual_agg_max : agg2 p164_2.f = rng (yr 4 + mo 6) (yr 15) := by decide

/-! ## Special attenuation (art. 73) and the attempted frame -/

theorem att_shrinks (f : Frame) (h : minPrison ≤ f.lo) :
    (att f).hi ≤ f.hi ∧ (att f).lo ≤ f.lo := by
  simp only [att, minPrison, mo] at *; split <;> omega

/-- **Finding.** Special attenuation is monotone (dominance is preserved), despite its cliff. -/
theorem att_mono (f g : Frame) (h1 : f.lo ≤ g.lo) (h2 : f.hi ≤ g.hi) :
    (att f).lo ≤ (att g).lo ∧ (att f).hi ≤ (att g).hi := by
  simp only [att, minPrison, mo, yr]; split <;> split <;> omega

/-- **Finding.** The attenuated frame is non-empty iff (below a 3-year minimum) the maximum is at
least 89 ticks (≈ 1½ months, floor rounding); every catalogued frame qualifies. -/
theorem att_nonempty (f : Frame) (h : f.lo ≤ f.hi) (hhi : 89 ≤ f.hi) :
    (att f).lo ≤ (att f).hi := by
  simp only [att, minPrison, mo, yr]; split <;> omega

theorem att_nonempty_iff_small (f : Frame) (h : f.lo < yr 3) :
    (att f).lo ≤ (att f).hi ↔ 89 ≤ f.hi := by
  simp only [att, minPrison, mo, yr] at *; rw [if_neg (by omega)]; omega

theorem catalogue_att_nonempty :
    catalogue.all (fun p => decide ((att p.f).lo ≤ (att p.f).hi)) = true := by decide

/-- **Finding.** The cliff of 73 n.º 1 b): one tick below 3 years the attenuated minimum is the
legal minimum (1 month); at 3 years it is 7 m 6 d (432 ticks). -/
theorem att_cliff (h : Nat) :
    (att ⟨yr 3 - 1, h, none⟩).lo = mo 1 ∧ (att ⟨yr 3, h, none⟩).lo = 432 := by
  simp [att, minPrison, mo, yr]

/-- Attempted homicide: 1 y 7 m 6 d – 10 y 8 m; attempted qualified homicide: 2 y 4 m 24 d –
16 y 8 m. -/
theorem attempted_homicides :
    attemptFrame p131.f = rng 1152 (yr 10 + mo 8) ∧
    attemptFrame p132.f = rng 1728 (yr 16 + mo 8) := by decide

/-- Attempted simple homicide has a higher minimum than consummated privileged homicide. -/
theorem attempt131_vs_133 : (attemptFrame p131.f).lo > p133.f.lo := by decide

/-! ## Corruption: art. 374-A -/

/-- Value aggravation of 372–374. Source: DL 48/1995 [corpo] art. 374-A n.ºs 1–3 (vigor 2022-03-21)
"for de valor elevado, … agravada em um quarto"; "for de valor consideravelmente elevado, …
agravada em um terço"; "é correspondentemente aplicável o disposto nas alíneas a) e b) do
artigo 202.º". -/
def corrAgg (u v : Nat) (f : Frame) : Frame :=
  if v > 200 * u then agg3 f else if v > 50 * u then agg4 f else f

theorem corrAgg_mono (u v w : Nat) (f : Frame) (h : v ≤ w) :
    (corrAgg u v f).lo ≤ (corrAgg u w f).lo ∧ (corrAgg u v f).hi ≤ (corrAgg u w f).hi := by
  unfold corrAgg
  by_cases h1 : v > 200 * u <;> by_cases h2 : v > 50 * u <;>
    by_cases h3 : w > 200 * u <;> by_cases h4 : w > 50 * u <;>
    simp only [h1, h2, h3, h4, ↓reduceIte, agg3, agg4] <;> omega

/-- **Finding.** Attempted undue offer (372 n.º 2) is punishable iff the advantage exceeds 50 UC
(∀ UC): value aggravation lifts the max from 3 to 3 y 9 m / 4 years. -/
theorem attempt_372_2_iff (u v : Nat) :
    (corrAgg u v p372_2.f).hi > attemptThreshold ↔ v > 50 * u := by
  unfold corrAgg
  by_cases h1 : v > 200 * u <;> by_cases h2 : v > 50 * u <;>
    simp only [h1, h2, ↓reduceIte] <;> first | decide | (exfalso; omega)

/-- **Finding.** High-office passive corruption with a considerably-high advantage: the n.º 5 b)
frame and the n.º 2 frame are incomparable. The cumulative reading of "sem prejuízo" (+⅓ on
n.º 5 b)) and the limit-wise maximum (2 – 10 y 8 m) both dominate both, and they differ. -/
theorem corr_highoffice_incomparable :
    dominates p374A_5b.f (agg3 p373_1.f) = false ∧ dominates (agg3 p373_1.f) p374A_5b.f = false ∧
    dominates (agg3 p374A_5b.f) p374A_5b.f = true ∧
    dominates (agg3 p374A_5b.f) (agg3 p373_1.f) = true ∧
    dominates (rng (yr 2) (yr 10 + mo 8)) p374A_5b.f = true ∧
    dominates (rng (yr 2) (yr 10 + mo 8)) (agg3 p373_1.f) = true ∧
    agg3 p374A_5b.f ≠ rng (yr 2) (yr 10 + mo 8) := by decide

/-- Art. 234 (+⅓ on the base crime): its explicit attempt clause (n.º 2) is needed iff the base
maximum is ≤ 2 y 3 m. -/
theorem clause_234_needed_iff (h : Nat) : h * 4 / 3 > attemptThreshold ↔ h > yr 2 + mo 3 := by
  simp only [attemptThreshold, yr, mo]; omega

theorem clause_234_examples :
    (agg3 p203.f).hi > attemptThreshold ∧ (agg3 p205_1.f).hi > attemptThreshold ∧
    (agg3 p209.f).hi ≤ attemptThreshold ∧ (agg3 p208.f).hi ≤ attemptThreshold := by decide

/-! ## Fine/prison ratio -/

/-- **Finding.** Within the catalogue the fine maximum is 120 days per year of maximum prison,
except in three provisions. -/
theorem fine_ratio_deviations :
    (catalogue.filter (fun p => !fineRatioOk p.f)).map (·.ref) =
      ["146 a)", "231 n.º 2", "265 n.º 2 a)"] := by decide

/-- Privileged assault keeps exactly the fine alternative of simple assault. -/
theorem privileged_146_same_fine : p146a.f.fine = p143_1.f.fine ∧ p146a.f.hi < p143_1.f.hi := by
  decide

end Law.Penal.Especial
