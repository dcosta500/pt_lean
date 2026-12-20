import Law.Common

/-!
# Código Penal, parte especial — penalty frames, qualifying/privileging relations, value tiers

## What is formalized (sources: `DL 48/1995 [corpo]`, the Código Penal as consolidated in
`data/dre.sqlite3`; vigor dates per article in each docstring)

The limits of arts. 41 and 47, the attempt, the aggravations, the attenuation and the corruption are
in `Law.Penal.EspecialRegras`, with the same namespace. This header covers both files.

* General-part rules the special part is measured against:
  art. 41.º n.ºs 1–3 (prison 1 month … 20 years, absolute cap 25 years), art. 47.º n.º 1 (fine
  10–360 days "em regra"), art. 23.º n.ºs 1–2 (attempt punishable only if the consummated crime's
  maximum exceeds 3 years "salvo disposição em contrário"; attempted frame = special attenuation),
  art. 73.º n.º 1 a)–c) (special attenuation: max − ⅓; min → ⅕ if ≥ 3 years, else legal minimum).
* Penalty frames (prison min/max, optional alternative fine) of 198 numbers in 96 articles:
  life 131–138; physical integrity 143–148, 152, 152-A, 152-B; freedom 153–155, 158, 161, 162;
  sexual 163–177; property 202–226, 231, 234; falsification and currency 256–266; State and public
  functions 308, 325–328, 335, 367, 372–375, 379.
* Generic aggravation operators "agravada de um terço / um quarto / metade nos seus limites mínimo e
  máximo" (arts. 141, 144-B n.º 5, 147, 160 n.º 4, 177, 229-A, 234, 327 n.º 2, 374-A).
* Art. 202.º a)–c) value classes (in UC, a parameter `u`), and the value-tiered frames they induce
  in furto (203/204), abuso de confiança (205), dano (212/213), burla (217/218), 219, 221, 225,
  roubo (210), extorsão (223), dano com violência (214) and corruption (374-A n.ºs 1–3).

Time unit: a *tick* = 1/60 month (so a year is 720 ticks); this makes ⅓, ¼, ½ and ⅕ of every
statutory limit (whole months) exact. Fines in days. Money in cents; the UC `u` is a parameter.

## FINDINGS (all proved below)
* `qualified_dominate`, `qualified_strict`, `privileged_dominated`: across 122 qualified→base pairs
  (incl. the computed 147, 144-B n.º 5, 160 n.º 4, 229-A aggravations) and 22 privileged→base pairs,
  every qualified frame dominates its base (min ≥, max ≥, fine alternative no milder) and differs
  from it (`qualified_strict` is frame inequality, not strictness in every component: e.g. 223 n.º 2
  and 374-A n.º 5 a) keep their base's maximum), and every privileged one is dominated.
  **No qualified < base inversion exists among the listed pairs** (the list is hand-curated, not an
  exhaustive enumeration of every article family).
* `inversion_147_vs_137`: cross-family inversion. Intentional simple assault from which death
  results (147 n.º 1 on 143 n.º 1: max 4 years) is capped below homicide by gross negligence
  (137 n.º 2: 5 years); `inversion_147_146_vs_137`: privileged assault + death (147 n.º 1 on 146 a),
  max 2 y 8 m) is below even simple negligent homicide (137 n.º 1, 3 years). Adding an intentional
  assault to a negligent killing *lowers* the ceiling unless 137 is applied in concurrence.
* `pr_homicide_exceeds_cap`, `pr_homicide_capped`, `agg3_exceeds_cap_iff`: art. 327 n.º 2 (+⅓)
  applied to qualified homicide 132 (12–25) gives 16 – 33 y 4 m, beyond the absolute cap of art. 41
  n.º 3, so the +⅓ is void on the maximum; in general +⅓ breaches 25 years iff the base maximum
  exceeds 18 y 9 m, which in the catalogue happens only for 132 and 308 (`only_132_breaches`).
  `pr_simple_homicide`: on 131 it yields 21 y 4 m, above the "em regra" 20 years of art. 41 n.º 1.
* `attempt_not_punishable` (34 numbers, e.g. 143 n.º 1, 158 n.º 1, 372 n.º 2, 375 n.º 2),
  `attempt_clause_needed` (36 numbers that are punishable *only* thanks to an explicit clause) and
  `attempt_clause_redundant` (30 numbers covered by a clause although art. 23 n.º 1 already applies,
  e.g. 171 n.ºs 1–2, 205 n.º 4, 256 n.ºs 3–4, 264 on 262, 374 n.º 1). Reading the two lists
  together, every explicit clause is needed for at least one number of its article.
* `attempt_flips_by_qualification`: qualification flips attempt punishability in the 9 listed
  base→qualified pairs (143→145 a), 144-A n.º 2→145 b), 158 n.º 1→n.º 2/161, 135 n.º 1→n.º 2,
  372 n.º 2→374-A n.º 6 a), 375 n.º 2→n.º 1, 379 n.º 1→n.º 2, 265 n.º 2 a)→n.º 1 a)).
  `attempt_372_2_iff` (∀ u v): attempted undue offer (372 n.º 2) is punishable iff the advantage
  exceeds 50 UC (374-A lifts the max from 3 years to 3 y 9 m / 4 years).
* `clause_234_needed_iff`: art. 234 n.º 2's explicit attempt clause matters only when the base
  maximum is ≤ 2 y 3 m (redundant for furto/abuso de confiança, `clause_234_examples`).
* `valueFrame_mono`, `furtoFrame_mono`, `furtoFrame_mono_circ` (∀ UC, value, circumstance): the
  art. 202/204 value-tiered frames are monotone for all seven value families (`families_chain`),
  both with the 204 n.º 4 diminuto exclusion (`qualTier`) and without it (`valueFrameNoDim_mono`,
  the literal reading for 205, 218, 219, 221, 225, which do not import 204 n.º 4). Given that each
  family's three tiers form a dominance chain, this is a structural consequence of the tier map.
  Cliffs (∀ u ≥ 1): `furto_cliff_50` (one cent above 50 UC: max 3 → 5 years), `furto_cliff_200`
  (one cent above 200 UC: min 1 month → 2 years, ×24, fine alternative lost),
  `furto_cliff_diminuto` (∀ u; with a 204 n.º 2 circumstance, 1 UC → 1 UC + 1 cent jumps from
  "até 3 anos ou multa" to 2–8 years).
* `burla_no_diminuto_exclusion`: burla has no 204 n.º 4-style exclusion: a 1-cent fraud by a
  professional fraudster (218 n.º 2 b)) is 2–8 years, a 1-cent theft "modo de vida" is simple theft.
* `abuso_t2_lighter`: the "consideravelmente elevado" tier has min 2 years in 204, 213, 218, 219,
  221, 225 but 1 year in 205 n.º 4 b) — the single outlier of the 202-value families.
* `roubo_ge_furto`, `extorsao_ge_burla`, `danoViol_ge_dano` (∀ u v): the violent variant dominates
  the non-violent one at every value; `extorsao_gap`: between 50 and 200 UC extortion stays at
  "até 5 anos" while robbery is 3–15 (210 n.º 2 b) refers to 204 n.ºs 1 *and* 2, 223 n.º 3 a) only to
  204 n.º 2 a), f), g) — its only value criterion is n.º 2 a), never n.º 1 a)).
* `tie_204_206`: 204 n.º 3 ("só é considerado … o que tiver efeito agravante mais forte") has ties
  (n.º 2 a) value vs n.º 2 e) break-in); with 206 n.º 1 (restitution extinguishes liability only for
  204 n.º 1 a), b), e) and n.º 2 a)) the "chosen circumstance" reading is order-dependent, i.e. not a
  function of the facts, and the order-free readings ("any"/"all") disagree. They agree whenever
  there is a single circumstance (`readings_agree_single`).
* `agg_order` (∀ frames): ½ ≥ ⅓ ≥ ¼, so "efeito agravante mais forte" (177 n.º 10) is always well
  defined among proportional aggravations; `agg_dominates`, `agg_mono`, `agg_exact`.
* `att_mono`, `att_shrinks`, `att_nonempty` (∀ frames): art. 73 special attenuation preserves
  dominance and never raises a limit; `att_nonempty_iff_small`: below a 3-year minimum the attenuated
  frame is non-empty iff the max is ≥ 89 ticks (≈1½ months) — true for every catalogued frame;
  `att_cliff`: min 3 y − 1 tick ↦ 1 month but 3 y ↦ 7 m 6 d. `attempt131_vs_133`: attempted simple
  homicide has a higher minimum (1 y 7 m 6 d) than consummated privileged homicide (1 y).
* `corr_highoffice_incomparable`: for high-office passive corruption with a "consideravelmente
  elevado" advantage, the 374-A n.º 5 b) frame (2–8) and the n.º 2 frame (373 n.º 1 + ⅓ =
  1 y 4 m – 10 y 8 m) are incomparable, so the "sem prejuízo" clause must be read as combining them:
  the cumulative reading (n.º 2's +⅓ on n.º 5 b)) and the limit-wise maximum (2 – 10 y 8 m) both
  dominate both frames, but they differ from each other.
* `fine_ratio_deviations`: in the catalogue the fine max is 120 days per year of max prison except
  146 a), 231 n.º 2 and 265 n.º 2 a); `privileged_146_same_fine`: privileged assault keeps the full
  360-day fine of simple assault while its prison max drops to 2 years.
* `catalogue_wellformed`, `above_20_only_132`: every frame satisfies 1 month ≤ min ≤ max ≤ 25 years
  (art. 41) and 10 ≤ fine min ≤ fine max (art. 47); only 132 exceeds 20 years.

## Left out
* Accessory penalties, queixa/acusação particular, dispensa de pena, prescription.
* Concrete sentencing (art. 71), concurso (77), crime continuado; "se pena mais grave lhe não couber"
  subsidiarity is recorded only in comments.
* Fine amounts per day (art. 47 n.º 2), and the aggravation of fines is computed with floor rounding
  (the code does not say how fractional days round).
* Revoked arts. 300–301, 309–315 (flagged revoked in the DB); crimes of common danger (272 ff.),
  honour/privacy (180–201) and justice (359 ff.) except 367; fine-only frames (265 n.º 2 b)).
* Modelling choices: an article's "a tentativa é punível" clause is taken to cover all its numbers
  (and 374 n.º 3 to cover the 374-A n.º 6 b)–c) aggravations of 374); negligent crimes (137, 148,
  152-B n.ºs 2/3 b)/4 b), 228) have no attempt (art. 22 n.º 1). Value-tier families model value
  plus one abstract "other circumstance" tier, not every alínea.
-/

namespace Law.Penal.Especial

/-! ## Units and frames -/

/-- Months in ticks (1 tick = 1/60 month). -/
def mo (n : Nat) : Nat := 60 * n
/-- Years in ticks. -/
def yr (n : Nat) : Nat := 720 * n

/-- A penalty frame: prison min/max (ticks) and an optional alternative fine (days min, max).
`fine = none` means prison only. -/
structure Frame where
  lo : Nat
  hi : Nat
  fine : Option (Nat × Nat) := none
  deriving DecidableEq, Repr

/-- General minimum of prison.
Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15)
"A pena de prisão tem, em regra, a duração mínima de 1 mês e a duração máxima de 20 anos." -/
def minPrison : Nat := mo 1
/-- Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15). -/
def maxPrisonRule : Nat := yr 20
/-- Source: DL 48/1995 [corpo] art. 41 n.ºs 2–3 (vigor 2007-09-15)
"O limite máximo da pena de prisão é de 25 anos nos casos previstos na lei."
"Em caso algum pode ser excedido o limite máximo referido no número anterior." -/
def absCap : Nat := yr 25
/-- Source: DL 48/1995 [corpo] art. 47 n.º 1 (vigor 2007-09-15)
"sendo, em regra, o limite mínimo de 10 dias e o máximo de 360." -/
def fineMin : Nat := 10
/-- Source: DL 48/1995 [corpo] art. 47 n.º 1 (vigor 2007-09-15). -/
def fineMaxRule : Nat := 360

/-- "pena de prisão de a a b anos". -/
def rng (a b : Nat) : Frame := ⟨a, b, none⟩
/-- "pena de prisão até h" (minimum from art. 41 n.º 1). -/
def upTo (h : Nat) : Frame := ⟨minPrison, h, none⟩
/-- "pena de prisão até h ou com pena de multa até f dias". -/
def upToF (h f : Nat) : Frame := ⟨minPrison, h, some (fineMin, f)⟩
/-- "pena de prisão até h ou com pena de multa" (fine limits from art. 47 n.º 1). -/
def upToM (h : Nat) : Frame := upToF h fineMaxRule

/-- `q` is at least as severe as `b` in the fine alternative: no fine at all is most severe. -/
def fineGe : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | none, _ => true
  | some _, none => false
  | some (a1, b1), some (a2, b2) => a2 ≤ a1 && b2 ≤ b1

/-- `q` dominates `b`: both prison limits at least as high, fine alternative no milder. -/
def dominates (q b : Frame) : Bool := b.lo ≤ q.lo && b.hi ≤ q.hi && fineGe q.fine b.fine

/-! ## Aggravation and attenuation operators -/

/-- "agravada de um terço nos seus limites mínimo e máximo" (fines floored).
Source: DL 48/1995 [corpo] art. 147 n.º 1 (vigor 1900-01-01); same wording in arts. 144-B n.º 5,
160 n.º 4, 177 n.ºs 1, 3, 4, 7, 229-A, 234 n.º 1, 327 n.º 2, 374-A n.ºs 2, 4. -/
def agg3 (f : Frame) : Frame :=
  ⟨f.lo * 4 / 3, f.hi * 4 / 3, f.fine.map fun p => (p.1 * 4 / 3, p.2 * 4 / 3)⟩
/-- "agravada de um quarto". Source: DL 48/1995 [corpo] art. 147 n.º 2 (vigor 1900-01-01);
art. 177 n.º 6 (vigor 2024-03-01); art. 374-A n.º 1 (vigor 2022-03-21). -/
def agg4 (f : Frame) : Frame :=
  ⟨f.lo * 5 / 4, f.hi * 5 / 4, f.fine.map fun p => (p.1 * 5 / 4, p.2 * 5 / 4)⟩
/-- "agravadas de metade". Source: DL 48/1995 [corpo] art. 177 n.ºs 5, 8 (vigor 2024-03-01). -/
def agg2 (f : Frame) : Frame :=
  ⟨f.lo * 3 / 2, f.hi * 3 / 2, f.fine.map fun p => (p.1 * 3 / 2, p.2 * 3 / 2)⟩

/-- Absolute cap of art. 41 n.º 3 applied to a frame. -/
def cap (f : Frame) : Frame := ⟨min f.lo absCap, min f.hi absCap, f.fine⟩

/-- Special attenuation.
Source: DL 48/1995 [corpo] art. 73 n.º 1 a)–c) (vigor 2017-11-21)
"a) O limite máximo da pena de prisão é reduzido de um terço;
b) O limite mínimo da pena de prisão é reduzido a um quinto se for igual ou superior a 3 anos e ao
mínimo legal se for inferior; c) O limite máximo da pena de multa é reduzido de um terço e o limite
mínimo reduzido ao mínimo legal". -/
def att (f : Frame) : Frame :=
  ⟨if f.lo ≥ yr 3 then f.lo / 5 else minPrison, f.hi - f.hi / 3,
   f.fine.map fun p => (fineMin, p.2 - p.2 / 3)⟩

/-- Attempt threshold. Source: DL 48/1995 [corpo] art. 23 n.º 1 (vigor 1900-01-01)
"Salvo disposição em contrário, a tentativa só é punível se ao crime consumado respectivo
corresponder pena superior a 3 anos de prisão." -/
def attemptThreshold : Nat := yr 3

/-- Attempted-crime frame. Source: DL 48/1995 [corpo] art. 23 n.º 2 (vigor 1900-01-01)
"A tentativa é punível com a pena aplicável ao crime consumado, especialmente atenuada." -/
def attemptFrame (f : Frame) : Frame := att f


/-! ## Catalogue of provisions -/

/-- A penalty provision: reference, frame, whether its article has an explicit
"a tentativa é punível" clause, and whether it is an intentional (dolo) crime (attempt presupposes
a decision to commit the crime, art. 22 n.º 1). -/
structure Prov where
  ref : String
  f : Frame
  clause : Bool := false
  dolo : Bool := true
  deriving Repr

/-- Art. 131: "de 8 a 16 anos".
Source: DL 48/1995 [corpo] art. 131 (vigor 1900-01-01) -/
def p131 : Prov := { ref := "131", f := rng (yr 8) (yr 16) }

/-- Art. 132 n.º 1: "de 12 a 25 anos".
Source: DL 48/1995 [corpo] art. 132 n.º 1 (vigor 2025-04-18) -/
def p132 : Prov := { ref := "132 n.º 1", f := rng (yr 12) (yr 25) }

/-- Art. 133: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 133 (vigor 1900-01-01) -/
def p133 : Prov := { ref := "133", f := rng (yr 1) (yr 5) }

/-- Art. 134 n.º 1: "até 3 anos; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 134 n.º 1 (vigor 1900-01-01) -/
def p134 : Prov := { ref := "134 n.º 1", f := upTo (yr 3), clause := true }

/-- Art. 135 n.º 1: "até 3 anos".
Source: DL 48/1995 [corpo] art. 135 n.º 1 (vigor 1900-01-01) -/
def p135_1 : Prov := { ref := "135 n.º 1", f := upTo (yr 3) }

/-- Art. 135 n.º 2: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 135 n.º 2 (vigor 1900-01-01) -/
def p135_2 : Prov := { ref := "135 n.º 2", f := rng (yr 1) (yr 5) }

/-- Art. 136: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 136 (vigor 1900-01-01) -/
def p136 : Prov := { ref := "136", f := rng (yr 1) (yr 5) }

/-- Art. 137 n.º 1: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 137 n.º 1 (vigor 1900-01-01) -/
def p137_1 : Prov := { ref := "137 n.º 1", f := upToM (yr 3), dolo := false }

/-- Art. 137 n.º 2: "até 5 anos".
Source: DL 48/1995 [corpo] art. 137 n.º 2 (vigor 1900-01-01) -/
def p137_2 : Prov := { ref := "137 n.º 2", f := upTo (yr 5), dolo := false }

/-- Art. 138 n.º 1: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 138 n.º 1 (vigor 1998-09-07) -/
def p138_1 : Prov := { ref := "138 n.º 1", f := rng (yr 1) (yr 5) }

/-- Art. 138 n.º 2: "de 2 a 5 anos".
Source: DL 48/1995 [corpo] art. 138 n.º 2 (vigor 1998-09-07) -/
def p138_2 : Prov := { ref := "138 n.º 2", f := rng (yr 2) (yr 5) }

/-- Art. 138 n.º 3 a): "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 138 n.º 3 a) (vigor 1998-09-07) -/
def p138_3a : Prov := { ref := "138 n.º 3 a)", f := rng (yr 2) (yr 8) }

/-- Art. 138 n.º 3 b): "de 3 a 10 anos".
Source: DL 48/1995 [corpo] art. 138 n.º 3 b) (vigor 1998-09-07) -/
def p138_3b : Prov := { ref := "138 n.º 3 b)", f := rng (yr 3) (yr 10) }

/-- Art. 143 n.º 1: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 143 n.º 1 (vigor 2025-04-18) -/
def p143_1 : Prov := { ref := "143 n.º 1", f := upToM (yr 3) }

/-- Art. 143 n.º 2: "de 1 a 4 anos".
Source: DL 48/1995 [corpo] art. 143 n.º 2 (vigor 2025-04-18) -/
def p143_2 : Prov := { ref := "143 n.º 2", f := rng (yr 1) (yr 4) }

/-- Art. 144: "de dois a dez anos".
Source: DL 48/1995 [corpo] art. 144 (vigor 2007-09-15) -/
def p144 : Prov := { ref := "144", f := rng (yr 2) (yr 10) }

/-- Art. 144-A n.º 1: "de 2 a 10 anos".
Source: DL 48/1995 [corpo] art. 144-A n.º 1 (vigor 2015-09-04) -/
def p144A_1 : Prov := { ref := "144-A n.º 1", f := rng (yr 2) (yr 10) }

/-- Art. 144-A n.º 2: "atos preparatórios … até 3 anos".
Source: DL 48/1995 [corpo] art. 144-A n.º 2 (vigor 2015-09-04) -/
def p144A_2 : Prov := { ref := "144-A n.º 2", f := upTo (yr 3) }

/-- Art. 144-B n.º 1: "de 3 a 10 anos".
Source: DL 48/1995 [corpo] art. 144-B n.º 1 (vigor 2019-09-07) -/
def p144B_1 : Prov := { ref := "144-B n.º 1", f := rng (yr 3) (yr 10) }

/-- Art. 144-B n.º 4: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 144-B n.º 4 (vigor 2019-09-07) -/
def p144B_4 : Prov := { ref := "144-B n.º 4", f := rng (yr 1) (yr 5) }

/-- Art. 145 n.º 1 a): "até 4 anos no caso do n.º 1 do artigo 143.º".
Source: DL 48/1995 [corpo] art. 145 n.º 1 a) (vigor 2025-04-18) -/
def p145a : Prov := { ref := "145 n.º 1 a)", f := upTo (yr 4) }

/-- Art. 145 n.º 1 b): "de 1 a 5 anos no caso do n.º 2 do artigo 143.º e do n.º 2 do artigo 144.º-A".
Source: DL 48/1995 [corpo] art. 145 n.º 1 b) (vigor 2025-04-18) -/
def p145b : Prov := { ref := "145 n.º 1 b)", f := rng (yr 1) (yr 5) }

/-- Art. 145 n.º 1 c): "de 3 a 12 anos no caso do artigo 144.º e do n.º 1 do artigo 144.º-A".
Source: DL 48/1995 [corpo] art. 145 n.º 1 c) (vigor 2025-04-18) -/
def p145c : Prov := { ref := "145 n.º 1 c)", f := rng (yr 3) (yr 12) }

/-- Art. 146 a): "até dois anos ou com pena de multa no caso do artigo 143.º".
Source: DL 48/1995 [corpo] art. 146 a) (vigor 1900-01-01) -/
def p146a : Prov := { ref := "146 a)", f := upToM (yr 2) }

/-- Art. 146 b): "de seis meses a quatro anos no caso do artigo 144.º".
Source: DL 48/1995 [corpo] art. 146 b) (vigor 1900-01-01) -/
def p146b : Prov := { ref := "146 b)", f := rng (mo 6) (yr 4) }

/-- Art. 148 n.º 1: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 148 n.º 1 (vigor 1900-01-01) -/
def p148_1 : Prov := { ref := "148 n.º 1", f := upToF (yr 1) 120, dolo := false }

/-- Art. 148 n.º 3: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 148 n.º 3 (vigor 1900-01-01) -/
def p148_3 : Prov := { ref := "148 n.º 3", f := upToF (yr 2) 240, dolo := false }

/-- Art. 152 n.º 1: "de um a cinco anos".
Source: DL 48/1995 [corpo] art. 152 n.º 1 (vigor 2021-08-17) -/
def p152_1 : Prov := { ref := "152 n.º 1", f := rng (yr 1) (yr 5) }

/-- Art. 152 n.º 2: "de dois a cinco anos".
Source: DL 48/1995 [corpo] art. 152 n.º 2 (vigor 2021-08-17) -/
def p152_2 : Prov := { ref := "152 n.º 2", f := rng (yr 2) (yr 5) }

/-- Art. 152 n.º 3 a): "de dois a oito anos".
Source: DL 48/1995 [corpo] art. 152 n.º 3 a) (vigor 2021-08-17) -/
def p152_3a : Prov := { ref := "152 n.º 3 a)", f := rng (yr 2) (yr 8) }

/-- Art. 152 n.º 3 b): "de três a dez anos".
Source: DL 48/1995 [corpo] art. 152 n.º 3 b) (vigor 2021-08-17) -/
def p152_3b : Prov := { ref := "152 n.º 3 b)", f := rng (yr 3) (yr 10) }

/-- Art. 152-A n.º 1: "de um a cinco anos".
Source: DL 48/1995 [corpo] art. 152-A n.º 1 (vigor 1900-01-01) -/
def p152A_1 : Prov := { ref := "152-A n.º 1", f := rng (yr 1) (yr 5) }

/-- Art. 152-A n.º 2 a): "de dois a oito anos".
Source: DL 48/1995 [corpo] art. 152-A n.º 2 a) (vigor 1900-01-01) -/
def p152A_2a : Prov := { ref := "152-A n.º 2 a)", f := rng (yr 2) (yr 8) }

/-- Art. 152-A n.º 2 b): "de três a dez anos".
Source: DL 48/1995 [corpo] art. 152-A n.º 2 b) (vigor 1900-01-01) -/
def p152A_2b : Prov := { ref := "152-A n.º 2 b)", f := rng (yr 3) (yr 10) }

/-- Art. 152-B n.º 1: "de um a cinco anos".
Source: DL 48/1995 [corpo] art. 152-B n.º 1 (vigor 1900-01-01) -/
def p152B_1 : Prov := { ref := "152-B n.º 1", f := rng (yr 1) (yr 5) }

/-- Art. 152-B n.º 2: "por negligência … até três anos".
Source: DL 48/1995 [corpo] art. 152-B n.º 2 (vigor 1900-01-01) -/
def p152B_2 : Prov := { ref := "152-B n.º 2", f := upTo (yr 3), dolo := false }

/-- Art. 152-B n.º 3 a): "de dois a oito anos no caso do n.º 1".
Source: DL 48/1995 [corpo] art. 152-B n.º 3 a) (vigor 1900-01-01) -/
def p152B_3a : Prov := { ref := "152-B n.º 3 a)", f := rng (yr 2) (yr 8) }

/-- Art. 152-B n.º 3 b): "de um a cinco anos no caso do n.º 2".
Source: DL 48/1995 [corpo] art. 152-B n.º 3 b) (vigor 1900-01-01) -/
def p152B_3b : Prov := { ref := "152-B n.º 3 b)", f := rng (yr 1) (yr 5), dolo := false }

/-- Art. 152-B n.º 4 a): "de três a dez anos no caso do n.º 1".
Source: DL 48/1995 [corpo] art. 152-B n.º 4 a) (vigor 1900-01-01) -/
def p152B_4a : Prov := { ref := "152-B n.º 4 a)", f := rng (yr 3) (yr 10) }

/-- Art. 152-B n.º 4 b): "de dois a oito anos no caso do n.º 2".
Source: DL 48/1995 [corpo] art. 152-B n.º 4 b) (vigor 1900-01-01) -/
def p152B_4b : Prov := { ref := "152-B n.º 4 b)", f := rng (yr 2) (yr 8), dolo := false }

/-- Art. 153 n.º 1: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 153 n.º 1 (vigor 2007-09-15) -/
def p153 : Prov := { ref := "153 n.º 1", f := upToF (yr 1) 120 }

/-- Art. 154 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 154 n.º 1 (vigor 2007-09-15) -/
def p154 : Prov := { ref := "154 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 154-A n.º 1: "até 3 anos ou pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 154-A n.º 1 (vigor 2015-09-04) -/
def p154A : Prov := { ref := "154-A n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 154-B: "até 5 anos".
Source: DL 48/1995 [corpo] art. 154-B (vigor 2015-09-04) -/
def p154B : Prov := { ref := "154-B", f := upTo (yr 5) }

/-- Art. 154-C: "até 1 ano ou pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 154-C (vigor 2015-09-04) -/
def p154C : Prov := { ref := "154-C", f := upToF (yr 1) 120 }

/-- Art. 155 n.º 1 (153.º, 154.º-C): "até 2 anos ou com pena de multa até 240 dias, nos casos dos artigos 153.º e 154.º-C".
Source: DL 48/1995 [corpo] art. 155 n.º 1 (153.º, 154.º-C) (vigor 2015-09-04) -/
def p155_153 : Prov := { ref := "155 n.º 1 (153.º, 154.º-C)", f := upToF (yr 2) 240 }

/-- Art. 155 n.º 1 (154.º n.º 1, 154.º-A): "de 1 a 5 anos, nos casos dos n.º 1 do artigo 154.º e do artigo 154.º-A".
Source: DL 48/1995 [corpo] art. 155 n.º 1 (154.º n.º 1, 154.º-A) (vigor 2015-09-04) -/
def p155_154 : Prov := { ref := "155 n.º 1 (154.º n.º 1, 154.º-A)", f := rng (yr 1) (yr 5) }

/-- Art. 155 n.º 1 (154.º-B): "de 1 a 8 anos, no caso do artigo 154.º-B".
Source: DL 48/1995 [corpo] art. 155 n.º 1 (154.º-B) (vigor 2015-09-04) -/
def p155_154B : Prov := { ref := "155 n.º 1 (154.º-B)", f := rng (yr 1) (yr 8) }

/-- Art. 158 n.º 1: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 158 n.º 1 (vigor 1900-01-01) -/
def p158_1 : Prov := { ref := "158 n.º 1", f := upToM (yr 3) }

/-- Art. 158 n.º 2: "de 2 a 10 anos".
Source: DL 48/1995 [corpo] art. 158 n.º 2 (vigor 1900-01-01) -/
def p158_2 : Prov := { ref := "158 n.º 2", f := rng (yr 2) (yr 10) }

/-- Art. 158 n.º 3: "de 3 a 15 anos".
Source: DL 48/1995 [corpo] art. 158 n.º 3 (vigor 1900-01-01) -/
def p158_3 : Prov := { ref := "158 n.º 3", f := rng (yr 3) (yr 15) }

/-- Art. 161 n.º 1: "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 161 n.º 1 (vigor 2007-09-15) -/
def p161_1 : Prov := { ref := "161 n.º 1", f := rng (yr 2) (yr 8) }

/-- Art. 161 n.º 2 a): "de 3 a 15 anos".
Source: DL 48/1995 [corpo] art. 161 n.º 2 a) (vigor 2007-09-15) -/
def p161_2a : Prov := { ref := "161 n.º 2 a)", f := rng (yr 3) (yr 15) }

/-- Art. 161 n.º 2 b): "de 8 a 16 anos".
Source: DL 48/1995 [corpo] art. 161 n.º 2 b) (vigor 2007-09-15) -/
def p161_2b : Prov := { ref := "161 n.º 2 b)", f := rng (yr 8) (yr 16) }

/-- Art. 162 n.º 1: "de 2 a 10 anos".
Source: DL 48/1995 [corpo] art. 162 n.º 1 (vigor 1900-01-01) -/
def p162 : Prov := { ref := "162 n.º 1", f := rng (yr 2) (yr 10) }

/-- Art. 163 n.º 1: "até 5 anos".
Source: DL 48/1995 [corpo] art. 163 n.º 1 (vigor 2023-10-01) -/
def p163_1 : Prov := { ref := "163 n.º 1", f := upTo (yr 5) }

/-- Art. 163 n.º 2: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 163 n.º 2 (vigor 2023-10-01) -/
def p163_2 : Prov := { ref := "163 n.º 2", f := rng (yr 1) (yr 8) }

/-- Art. 164 n.º 1: "de um a seis anos".
Source: DL 48/1995 [corpo] art. 164 n.º 1 (vigor 2023-10-01) -/
def p164_1 : Prov := { ref := "164 n.º 1", f := rng (yr 1) (yr 6) }

/-- Art. 164 n.º 2: "de três a dez anos".
Source: DL 48/1995 [corpo] art. 164 n.º 2 (vigor 2023-10-01) -/
def p164_2 : Prov := { ref := "164 n.º 2", f := rng (yr 3) (yr 10) }

/-- Art. 165 n.º 1: "de 6 meses a 8 anos".
Source: DL 48/1995 [corpo] art. 165 n.º 1 (vigor 2007-09-15) -/
def p165_1 : Prov := { ref := "165 n.º 1", f := rng (mo 6) (yr 8) }

/-- Art. 165 n.º 2: "de dois a dez anos".
Source: DL 48/1995 [corpo] art. 165 n.º 2 (vigor 2007-09-15) -/
def p165_2 : Prov := { ref := "165 n.º 2", f := rng (yr 2) (yr 10) }

/-- Art. 166 n.º 1: "de seis meses a cinco anos".
Source: DL 48/1995 [corpo] art. 166 n.º 1 (vigor 2010-10-01) -/
def p166_1 : Prov := { ref := "166 n.º 1", f := rng (mo 6) (yr 5) }

/-- Art. 166 n.º 2: "de um a oito anos".
Source: DL 48/1995 [corpo] art. 166 n.º 2 (vigor 2010-10-01) -/
def p166_2 : Prov := { ref := "166 n.º 2", f := rng (yr 1) (yr 8) }

/-- Art. 167 n.º 1: "até 1 ano".
Source: DL 48/1995 [corpo] art. 167 n.º 1 (vigor 2007-09-15) -/
def p167_1 : Prov := { ref := "167 n.º 1", f := upTo (yr 1) }

/-- Art. 167 n.º 2: "até dois anos".
Source: DL 48/1995 [corpo] art. 167 n.º 2 (vigor 2007-09-15) -/
def p167_2 : Prov := { ref := "167 n.º 2", f := upTo (yr 2) }

/-- Art. 168: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 168 (vigor 1900-01-01) -/
def p168 : Prov := { ref := "168", f := rng (yr 1) (yr 8) }

/-- Art. 169 n.º 1: "de seis meses a cinco anos".
Source: DL 48/1995 [corpo] art. 169 n.º 1 (vigor 2007-09-15) -/
def p169_1 : Prov := { ref := "169 n.º 1", f := rng (mo 6) (yr 5) }

/-- Art. 169 n.º 2: "de um a oito anos".
Source: DL 48/1995 [corpo] art. 169 n.º 2 (vigor 2007-09-15) -/
def p169_2 : Prov := { ref := "169 n.º 2", f := rng (yr 1) (yr 8) }

/-- Art. 170: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 170 (vigor 2015-09-04) -/
def p170 : Prov := { ref := "170", f := upToF (yr 1) 120 }

/-- Art. 171 n.º 1: "de um a oito anos; n.º 5 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 171 n.º 1 (vigor 2015-09-23) -/
def p171_1 : Prov := { ref := "171 n.º 1", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 171 n.º 2: "de três a dez anos".
Source: DL 48/1995 [corpo] art. 171 n.º 2 (vigor 2015-09-23) -/
def p171_2 : Prov := { ref := "171 n.º 2", f := rng (yr 3) (yr 10), clause := true }

/-- Art. 171 n.º 3: "até três anos".
Source: DL 48/1995 [corpo] art. 171 n.º 3 (vigor 2015-09-23) -/
def p171_3 : Prov := { ref := "171 n.º 3", f := upTo (yr 3), clause := true }

/-- Art. 171 n.º 4: "de seis meses a cinco anos".
Source: DL 48/1995 [corpo] art. 171 n.º 4 (vigor 2015-09-23) -/
def p171_4 : Prov := { ref := "171 n.º 4", f := rng (mo 6) (yr 5), clause := true }

/-- Art. 172 n.º 1: "de 1 a 8 anos; n.º 4 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 172 n.º 1 (vigor 2020-09-01) -/
def p172_1 : Prov := { ref := "172 n.º 1", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 172 n.º 2: "até um ano".
Source: DL 48/1995 [corpo] art. 172 n.º 2 (vigor 2020-09-01) -/
def p172_2 : Prov := { ref := "172 n.º 2", f := upTo (yr 1), clause := true }

/-- Art. 172 n.º 3: "até 5 anos".
Source: DL 48/1995 [corpo] art. 172 n.º 3 (vigor 2020-09-01) -/
def p172_3 : Prov := { ref := "172 n.º 3", f := upTo (yr 5), clause := true }

/-- Art. 173 n.º 1: "até 2 anos; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 173 n.º 1 (vigor 2015-09-23) -/
def p173_1 : Prov := { ref := "173 n.º 1", f := upTo (yr 2), clause := true }

/-- Art. 173 n.º 2: "até 3 anos".
Source: DL 48/1995 [corpo] art. 173 n.º 2 (vigor 2015-09-23) -/
def p173_2 : Prov := { ref := "173 n.º 2", f := upTo (yr 3), clause := true }

/-- Art. 174 n.º 1: "até 2 anos; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 174 n.º 1 (vigor 2015-09-23) -/
def p174_1 : Prov := { ref := "174 n.º 1", f := upTo (yr 2), clause := true }

/-- Art. 174 n.º 2: "até 3 anos".
Source: DL 48/1995 [corpo] art. 174 n.º 2 (vigor 2015-09-23) -/
def p174_2 : Prov := { ref := "174 n.º 2", f := upTo (yr 3), clause := true }

/-- Art. 175 n.º 1: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 175 n.º 1 (vigor 2015-09-23) -/
def p175_1 : Prov := { ref := "175 n.º 1", f := rng (yr 1) (yr 8) }

/-- Art. 175 n.º 2: "de dois a dez anos".
Source: DL 48/1995 [corpo] art. 175 n.º 2 (vigor 2015-09-23) -/
def p175_2 : Prov := { ref := "175 n.º 2", f := rng (yr 2) (yr 10) }

/-- Art. 176 n.º 1: "de um a cinco anos; n.º 9 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 176 n.º 1 (vigor 2024-02-14) -/
def p176_1 : Prov := { ref := "176 n.º 1", f := rng (yr 1) (yr 5), clause := true }

/-- Art. 176 n.º 2: "de um a oito anos".
Source: DL 48/1995 [corpo] art. 176 n.º 2 (vigor 2024-02-14) -/
def p176_2 : Prov := { ref := "176 n.º 2", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 176 n.º 3: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 176 n.º 3 (vigor 2024-02-14) -/
def p176_3 : Prov := { ref := "176 n.º 3", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 176 n.º 4: "até dois anos".
Source: DL 48/1995 [corpo] art. 176 n.º 4 (vigor 2024-02-14) -/
def p176_4 : Prov := { ref := "176 n.º 4", f := upTo (yr 2), clause := true }

/-- Art. 176 n.º 5: "até 2 anos".
Source: DL 48/1995 [corpo] art. 176 n.º 5 (vigor 2024-02-14) -/
def p176_5 : Prov := { ref := "176 n.º 5", f := upTo (yr 2), clause := true }

/-- Art. 176 n.º 6: "até 3 anos".
Source: DL 48/1995 [corpo] art. 176 n.º 6 (vigor 2024-02-14) -/
def p176_6 : Prov := { ref := "176 n.º 6", f := upTo (yr 3), clause := true }

/-- Art. 176 n.º 7: "até 5 anos".
Source: DL 48/1995 [corpo] art. 176 n.º 7 (vigor 2024-02-14) -/
def p176_7 : Prov := { ref := "176 n.º 7", f := upTo (yr 5), clause := true }

/-- Art. 176-A n.º 1: "até 1 ano".
Source: DL 48/1995 [corpo] art. 176-A n.º 1 (vigor 2015-09-23) -/
def p176A_1 : Prov := { ref := "176-A n.º 1", f := upTo (yr 1) }

/-- Art. 176-A n.º 2: "até 2 anos".
Source: DL 48/1995 [corpo] art. 176-A n.º 2 (vigor 2015-09-23) -/
def p176A_2 : Prov := { ref := "176-A n.º 2", f := upTo (yr 2) }

/-- Art. 176-C n.º 1: "até 3 anos ou com pena de multa; n.º 4 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 176-C n.º 1 (vigor 2024-03-01) -/
def p176C_1 : Prov := { ref := "176-C n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 176-C n.º 3: "até 5 anos".
Source: DL 48/1995 [corpo] art. 176-C n.º 3 (vigor 2024-03-01) -/
def p176C_3 : Prov := { ref := "176-C n.º 3", f := upTo (yr 5), clause := true }

/-- Art. 203 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 203 n.º 1 (vigor 2017-05-01) -/
def p203 : Prov := { ref := "203 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 204 n.º 1: "até cinco anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 204 n.º 1 (vigor 2017-05-01) -/
def p204_1 : Prov := { ref := "204 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 204 n.º 2: "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 204 n.º 2 (vigor 2017-05-01) -/
def p204_2 : Prov := { ref := "204 n.º 2", f := rng (yr 2) (yr 8) }

/-- Art. 205 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 205 n.º 1 (vigor 2017-05-01) -/
def p205_1 : Prov := { ref := "205 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 205 n.º 4 a): "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 205 n.º 4 a) (vigor 2017-05-01) -/
def p205_4a : Prov := { ref := "205 n.º 4 a)", f := upToF (yr 5) 600, clause := true }

/-- Art. 205 n.º 4 b): "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 205 n.º 4 b) (vigor 2017-05-01) -/
def p205_4b : Prov := { ref := "205 n.º 4 b)", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 205 n.º 5: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 205 n.º 5 (vigor 2017-05-01) -/
def p205_5 : Prov := { ref := "205 n.º 5", f := rng (yr 1) (yr 8), clause := true }

/-- Art. 208 n.º 1: "até 2 anos ou com pena de multa até 240 dias; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 208 n.º 1 (vigor 1900-01-01) -/
def p208 : Prov := { ref := "208 n.º 1", f := upToF (yr 2) 240, clause := true }

/-- Art. 209 n.º 1: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 209 n.º 1 (vigor 2017-05-01) -/
def p209 : Prov := { ref := "209 n.º 1", f := upToF (yr 1) 120 }

/-- Art. 210 n.º 1: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 210 n.º 1 (vigor 2017-05-01) -/
def p210_1 : Prov := { ref := "210 n.º 1", f := rng (yr 1) (yr 8) }

/-- Art. 210 n.º 2: "de 3 a 15 anos".
Source: DL 48/1995 [corpo] art. 210 n.º 2 (vigor 2017-05-01) -/
def p210_2 : Prov := { ref := "210 n.º 2", f := rng (yr 3) (yr 15) }

/-- Art. 210 n.º 3: "de 8 a 16 anos".
Source: DL 48/1995 [corpo] art. 210 n.º 3 (vigor 2017-05-01) -/
def p210_3 : Prov := { ref := "210 n.º 3", f := rng (yr 8) (yr 16) }

/-- Art. 212 n.º 1: "até três anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 212 n.º 1 (vigor 2017-05-01) -/
def p212 : Prov := { ref := "212 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 213 n.º 1: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 213 n.º 1 (vigor 2017-05-01) -/
def p213_1 : Prov := { ref := "213 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 213 n.º 2: "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 213 n.º 2 (vigor 2017-05-01) -/
def p213_2 : Prov := { ref := "213 n.º 2", f := rng (yr 2) (yr 8) }

/-- Art. 214 n.º 1 a): "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 214 n.º 1 a) (vigor 1900-01-01) -/
def p214a : Prov := { ref := "214 n.º 1 a)", f := rng (yr 1) (yr 8) }

/-- Art. 214 n.º 1 b): "de 3 a 15 anos".
Source: DL 48/1995 [corpo] art. 214 n.º 1 b) (vigor 1900-01-01) -/
def p214b : Prov := { ref := "214 n.º 1 b)", f := rng (yr 3) (yr 15) }

/-- Art. 214 n.º 1 c): "de 8 a 16 anos".
Source: DL 48/1995 [corpo] art. 214 n.º 1 c) (vigor 1900-01-01) -/
def p214c : Prov := { ref := "214 n.º 1 c)", f := rng (yr 8) (yr 16) }

/-- Art. 215 n.º 1: "até 2 anos ou com pena de multa até 240 dias; n.º 5 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 215 n.º 1 (vigor 2025-11-25) -/
def p215_1 : Prov := { ref := "215 n.º 1", f := upToF (yr 2) 240, clause := true }

/-- Art. 215 n.º 2: "até 3 anos ou pena de multa".
Source: DL 48/1995 [corpo] art. 215 n.º 2 (vigor 2025-11-25) -/
def p215_2 : Prov := { ref := "215 n.º 2", f := upToM (yr 3), clause := true }

/-- Art. 215 n.º 3: "de 1 a 4 anos".
Source: DL 48/1995 [corpo] art. 215 n.º 3 (vigor 2025-11-25) -/
def p215_3 : Prov := { ref := "215 n.º 3", f := rng (yr 1) (yr 4), clause := true }

/-- Art. 216 n.º 1: "até 6 meses ou com pena de multa até 60 dias".
Source: DL 48/1995 [corpo] art. 216 n.º 1 (vigor 2007-09-15) -/
def p216 : Prov := { ref := "216 n.º 1", f := upToF (mo 6) 60 }

/-- Art. 217 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 217 n.º 1 (vigor 2007-09-15) -/
def p217 : Prov := { ref := "217 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 218 n.º 1: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 218 n.º 1 (vigor 2007-09-15) -/
def p218_1 : Prov := { ref := "218 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 218 n.º 2: "de dois a oito anos".
Source: DL 48/1995 [corpo] art. 218 n.º 2 (vigor 2007-09-15) -/
def p218_2 : Prov := { ref := "218 n.º 2", f := rng (yr 2) (yr 8) }

/-- Art. 219 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 219 n.º 1 (vigor 1900-01-01) -/
def p219_1 : Prov := { ref := "219 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 219 n.º 4 a): "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 219 n.º 4 a) (vigor 1900-01-01) -/
def p219_4a : Prov := { ref := "219 n.º 4 a)", f := upToF (yr 5) 600, clause := true }

/-- Art. 219 n.º 4 b): "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 219 n.º 4 b) (vigor 1900-01-01) -/
def p219_4b : Prov := { ref := "219 n.º 4 b)", f := rng (yr 2) (yr 8), clause := true }

/-- Art. 220 n.º 1: "até 6 meses ou com pena de multa até 60 dias".
Source: DL 48/1995 [corpo] art. 220 n.º 1 (vigor 1900-01-01) -/
def p220 : Prov := { ref := "220 n.º 1", f := upToF (mo 6) 60 }

/-- Art. 221 n.º 1: "até 3 anos ou com pena de multa; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 221 n.º 1 (vigor 2021-12-24) -/
def p221_1 : Prov := { ref := "221 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 221 n.º 5 a): "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 221 n.º 5 a) (vigor 2021-12-24) -/
def p221_5a : Prov := { ref := "221 n.º 5 a)", f := upToF (yr 5) 600, clause := true }

/-- Art. 221 n.º 5 b): "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 221 n.º 5 b) (vigor 2021-12-24) -/
def p221_5b : Prov := { ref := "221 n.º 5 b)", f := rng (yr 2) (yr 8), clause := true }

/-- Art. 222 n.º 1: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 222 n.º 1 (vigor 2007-09-15) -/
def p222 : Prov := { ref := "222 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 223 n.º 1: "até 5 anos".
Source: DL 48/1995 [corpo] art. 223 n.º 1 (vigor 1900-01-01) -/
def p223_1 : Prov := { ref := "223 n.º 1", f := upTo (yr 5) }

/-- Art. 223 n.º 2: "de 6 meses a 5 anos".
Source: DL 48/1995 [corpo] art. 223 n.º 2 (vigor 1900-01-01) -/
def p223_2 : Prov := { ref := "223 n.º 2", f := rng (mo 6) (yr 5) }

/-- Art. 223 n.º 3 a): "de 3 a 15 anos".
Source: DL 48/1995 [corpo] art. 223 n.º 3 a) (vigor 1900-01-01) -/
def p223_3a : Prov := { ref := "223 n.º 3 a)", f := rng (yr 3) (yr 15) }

/-- Art. 223 n.º 3 b): "de 8 a 16 anos".
Source: DL 48/1995 [corpo] art. 223 n.º 3 b) (vigor 1900-01-01) -/
def p223_3b : Prov := { ref := "223 n.º 3 b)", f := rng (yr 8) (yr 16) }

/-- Art. 223 n.º 4: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 223 n.º 4 (vigor 1900-01-01) -/
def p223_4 : Prov := { ref := "223 n.º 4", f := upToF (yr 2) 240 }

/-- Art. 224 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 224 n.º 1 (vigor 2013-03-23) -/
def p224 : Prov := { ref := "224 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 225 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 225 n.º 1 (vigor 2021-12-24) -/
def p225_1 : Prov := { ref := "225 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 225 n.º 5 a): "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 225 n.º 5 a) (vigor 2021-12-24) -/
def p225_5a : Prov := { ref := "225 n.º 5 a)", f := upToF (yr 5) 600, clause := true }

/-- Art. 225 n.º 5 b): "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 225 n.º 5 b) (vigor 2021-12-24) -/
def p225_5b : Prov := { ref := "225 n.º 5 b)", f := rng (yr 2) (yr 8), clause := true }

/-- Art. 226 n.º 1: "até 2 anos ou com pena de multa até 240 dias; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 226 n.º 1 (vigor 1900-01-01) -/
def p226_1 : Prov := { ref := "226 n.º 1", f := upToF (yr 2) 240, clause := true }

/-- Art. 226 n.º 4: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 226 n.º 4 (vigor 1900-01-01) -/
def p226_4 : Prov := { ref := "226 n.º 4", f := upToF (yr 5) 600, clause := true }

/-- Art. 227 n.º 1: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 227 n.º 1 (vigor 2017-05-01) -/
def p227 : Prov := { ref := "227 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 227-A n.º 1: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 227-A n.º 1 (vigor 2004-09-14) -/
def p227A : Prov := { ref := "227-A n.º 1", f := upToM (yr 3) }

/-- Art. 228 n.º 1: "até um ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 228 n.º 1 (vigor 2004-09-14) -/
def p228 : Prov := { ref := "228 n.º 1", f := upToF (yr 1) 120, dolo := false }

/-- Art. 229 n.º 1: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 229 n.º 1 (vigor 2004-09-14) -/
def p229 : Prov := { ref := "229 n.º 1", f := upToF (yr 2) 240 }

/-- Art. 231 n.º 1: "até 5 anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 231 n.º 1 (vigor 2017-05-01) -/
def p231_1 : Prov := { ref := "231 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 231 n.º 2: "até 6 meses ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 231 n.º 2 (vigor 2017-05-01) -/
def p231_2 : Prov := { ref := "231 n.º 2", f := upToF (mo 6) 120 }

/-- Art. 231 n.º 4: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 231 n.º 4 (vigor 2017-05-01) -/
def p231_4 : Prov := { ref := "231 n.º 4", f := rng (yr 1) (yr 8) }

/-- Art. 232 n.º 1: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 232 n.º 1 (vigor 2017-05-01) -/
def p232 : Prov := { ref := "232 n.º 1", f := upToF (yr 2) 240 }

/-- Art. 256 n.º 1: "até três anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 256 n.º 1 (vigor 2007-09-15) -/
def p256_1 : Prov := { ref := "256 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 256 n.º 3: "de 6 meses a 5 anos ou com pena de multa de 60 a 600 dias".
Source: DL 48/1995 [corpo] art. 256 n.º 3 (vigor 2007-09-15) -/
def p256_3 : Prov := { ref := "256 n.º 3", f := ⟨mo 6, yr 5, some (60, 600)⟩, clause := true }

/-- Art. 256 n.º 4: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 256 n.º 4 (vigor 2007-09-15) -/
def p256_4 : Prov := { ref := "256 n.º 4", f := rng (yr 1) (yr 5), clause := true }

/-- Art. 257: "de 1 a 5 anos".
Source: DL 48/1995 [corpo] art. 257 (vigor 1900-01-01) -/
def p257 : Prov := { ref := "257", f := rng (yr 1) (yr 5) }

/-- Art. 258 n.º 1: "até 3 anos ou com pena de multa; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 258 n.º 1 (vigor 1900-01-01) -/
def p258 : Prov := { ref := "258 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 259 n.º 1: "até 3 anos ou com pena de multa; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 259 n.º 1 (vigor 1900-01-01) -/
def p259 : Prov := { ref := "259 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 260 n.º 1: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 260 n.º 1 (vigor 2007-09-15) -/
def p260_1 : Prov := { ref := "260 n.º 1", f := upToF (yr 2) 240 }

/-- Art. 260 n.º 5: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 260 n.º 5 (vigor 2007-09-15) -/
def p260_5 : Prov := { ref := "260 n.º 5", f := upToF (yr 1) 120 }

/-- Art. 261 n.º 1: "até dois anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 261 n.º 1 (vigor 2007-09-15) -/
def p261 : Prov := { ref := "261 n.º 1", f := upToF (yr 2) 240 }

/-- Art. 262 n.º 1: "de 3 a 12 anos".
Source: DL 48/1995 [corpo] art. 262 n.º 1 (vigor 2001-08-30) -/
def p262_1 : Prov := { ref := "262 n.º 1", f := rng (yr 3) (yr 12) }

/-- Art. 262 n.º 2: "de 2 a 8 anos".
Source: DL 48/1995 [corpo] art. 262 n.º 2 (vigor 2001-08-30) -/
def p262_2 : Prov := { ref := "262 n.º 2", f := rng (yr 2) (yr 8) }

/-- Art. 263 n.º 1: "até 2 anos ou com pena de multa até 240 dias; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 263 n.º 1 (vigor 1900-01-01) -/
def p263 : Prov := { ref := "263 n.º 1", f := upToF (yr 2) 240, clause := true }

/-- Art. 264 n.º 1 (262.º n.º 1): "Nas penas indicadas nos artigos 262.º e 263.º; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 264 n.º 1 (262.º n.º 1) (vigor 1900-01-01) -/
def p264_262_1 : Prov := { ref := "264 n.º 1 (262.º n.º 1)", f := rng (yr 3) (yr 12), clause := true }

/-- Art. 264 n.º 1 (262.º n.º 2): "Nas penas indicadas nos artigos 262.º e 263.º".
Source: DL 48/1995 [corpo] art. 264 n.º 1 (262.º n.º 2) (vigor 1900-01-01) -/
def p264_262_2 : Prov := { ref := "264 n.º 1 (262.º n.º 2)", f := rng (yr 2) (yr 8), clause := true }

/-- Art. 264 n.º 1 (263.º): "Nas penas indicadas nos artigos 262.º e 263.º".
Source: DL 48/1995 [corpo] art. 264 n.º 1 (263.º) (vigor 1900-01-01) -/
def p264_263 : Prov := { ref := "264 n.º 1 (263.º)", f := upToF (yr 2) 240, clause := true }

/-- Art. 265 n.º 1 a): "no caso da alínea a), com pena de prisão até 5 anos".
Source: DL 48/1995 [corpo] art. 265 n.º 1 a) (vigor 2021-12-24) -/
def p265_1a : Prov := { ref := "265 n.º 1 a)", f := upTo (yr 5) }

/-- Art. 265 n.º 1 b): "no caso da alínea b), com pena de prisão até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 265 n.º 1 b) (vigor 2021-12-24) -/
def p265_1b : Prov := { ref := "265 n.º 1 b)", f := upToF (yr 1) 120 }

/-- Art. 265 n.º 2 a): "com prisão até 1 ano ou multa até 240 dias".
Source: DL 48/1995 [corpo] art. 265 n.º 2 a) (vigor 2021-12-24) -/
def p265_2a : Prov := { ref := "265 n.º 2 a)", f := upToF (yr 1) 240 }

/-- Art. 266 n.º 1 a): "no caso da alínea a), com pena de prisão até 5 anos; n.º 2 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 266 n.º 1 a) (vigor 2016-12-24) -/
def p266_a : Prov := { ref := "266 n.º 1 a)", f := upTo (yr 5), clause := true }

/-- Art. 266 n.º 1 b): "até 6 meses ou com pena de multa até 60 dias".
Source: DL 48/1995 [corpo] art. 266 n.º 1 b) (vigor 2016-12-24) -/
def p266_b : Prov := { ref := "266 n.º 1 b)", f := upToF (mo 6) 60, clause := true }

/-- Art. 308: "de 10 a 20 anos".
Source: DL 48/1995 [corpo] art. 308 (vigor 1900-01-01) -/
def p308 : Prov := { ref := "308", f := rng (yr 10) (yr 20) }

/-- Art. 325 n.º 1: "de 3 a 12 anos".
Source: DL 48/1995 [corpo] art. 325 n.º 1 (vigor 1900-01-01) -/
def p325_1 : Prov := { ref := "325 n.º 1", f := rng (yr 3) (yr 12) }

/-- Art. 325 n.º 2: "de 5 a 15 anos".
Source: DL 48/1995 [corpo] art. 325 n.º 2 (vigor 1900-01-01) -/
def p325_2 : Prov := { ref := "325 n.º 2", f := rng (yr 5) (yr 15) }

/-- Art. 326 n.º 1: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 326 n.º 1 (vigor 1900-01-01) -/
def p326_1 : Prov := { ref := "326 n.º 1", f := rng (yr 1) (yr 8) }

/-- Art. 326 n.º 2: "de 5 a 15 anos".
Source: DL 48/1995 [corpo] art. 326 n.º 2 (vigor 1900-01-01) -/
def p326_2 : Prov := { ref := "326 n.º 2", f := rng (yr 5) (yr 15) }

/-- Art. 327 n.º 1: "de 5 a 15 anos".
Source: DL 48/1995 [corpo] art. 327 n.º 1 (vigor 1900-01-01) -/
def p327_1 : Prov := { ref := "327 n.º 1", f := rng (yr 5) (yr 15) }

/-- Art. 328 n.º 1: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 328 n.º 1 (vigor 1900-01-01) -/
def p328_1 : Prov := { ref := "328 n.º 1", f := upToM (yr 3) }

/-- Art. 328 n.º 2: "de 6 meses a 3 anos ou com pena de multa não inferior a 60 dias".
Source: DL 48/1995 [corpo] art. 328 n.º 2 (vigor 1900-01-01) -/
def p328_2 : Prov := { ref := "328 n.º 2", f := ⟨mo 6, yr 3, some (60, fineMaxRule)⟩ }

/-- Art. 335 n.º 1 a): "de 1 a 5 anos; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 335 n.º 1 a) (vigor 2022-03-21) -/
def p335_1a : Prov := { ref := "335 n.º 1 a)", f := rng (yr 1) (yr 5), clause := true }

/-- Art. 335 n.º 1 b): "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 335 n.º 1 b) (vigor 2022-03-21) -/
def p335_1b : Prov := { ref := "335 n.º 1 b)", f := upToM (yr 3), clause := true }

/-- Art. 335 n.º 2 a): "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 335 n.º 2 a) (vigor 2022-03-21) -/
def p335_2a : Prov := { ref := "335 n.º 2 a)", f := upToM (yr 3), clause := true }

/-- Art. 335 n.º 2 b): "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 335 n.º 2 b) (vigor 2022-03-21) -/
def p335_2b : Prov := { ref := "335 n.º 2 b)", f := upToF (yr 2) 240, clause := true }

/-- Art. 367 n.º 1: "até 3 anos ou com pena de multa; n.º 4 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 367 n.º 1 (vigor 2007-09-15) -/
def p367 : Prov := { ref := "367 n.º 1", f := upToM (yr 3), clause := true }

/-- Art. 372 n.º 1: "até cinco anos ou com pena de multa até 600 dias".
Source: DL 48/1995 [corpo] art. 372 n.º 1 (vigor 2022-03-21) -/
def p372_1 : Prov := { ref := "372 n.º 1", f := upToF (yr 5) 600 }

/-- Art. 372 n.º 2: "até três anos ou com pena de multa até 360 dias".
Source: DL 48/1995 [corpo] art. 372 n.º 2 (vigor 2022-03-21) -/
def p372_2 : Prov := { ref := "372 n.º 2", f := upToF (yr 3) 360 }

/-- Art. 373 n.º 1: "de um a oito anos".
Source: DL 48/1995 [corpo] art. 373 n.º 1 (vigor 2011-03-01) -/
def p373_1 : Prov := { ref := "373 n.º 1", f := rng (yr 1) (yr 8) }

/-- Art. 373 n.º 2: "de um a cinco anos".
Source: DL 48/1995 [corpo] art. 373 n.º 2 (vigor 2011-03-01) -/
def p373_2 : Prov := { ref := "373 n.º 2", f := rng (yr 1) (yr 5) }

/-- Art. 374 n.º 1: "de um a cinco anos; n.º 3 "A tentativa é punível."".
Source: DL 48/1995 [corpo] art. 374 n.º 1 (vigor 2015-04-27) -/
def p374_1 : Prov := { ref := "374 n.º 1", f := rng (yr 1) (yr 5), clause := true }

/-- Art. 374 n.º 2: "até três anos ou com pena de multa até 360 dias".
Source: DL 48/1995 [corpo] art. 374 n.º 2 (vigor 2015-04-27) -/
def p374_2 : Prov := { ref := "374 n.º 2", f := upToF (yr 3) 360, clause := true }

/-- Art. 374-A n.º 5 a): "de 1 a 5 anos, quando o crime for o previsto no n.º 1 do artigo 372.º".
Source: DL 48/1995 [corpo] art. 374-A n.º 5 a) (vigor 2022-03-21) -/
def p374A_5a : Prov := { ref := "374-A n.º 5 a)", f := rng (yr 1) (yr 5) }

/-- Art. 374-A n.º 5 b): "de 2 a 8 anos, quando o crime for o previsto no n.º 1 do artigo 373.º".
Source: DL 48/1995 [corpo] art. 374-A n.º 5 b) (vigor 2022-03-21) -/
def p374A_5b : Prov := { ref := "374-A n.º 5 b)", f := rng (yr 2) (yr 8) }

/-- Art. 374-A n.º 5 c): "de 2 a 5 anos, quando o crime for o previsto no n.º 2 do artigo 373.º".
Source: DL 48/1995 [corpo] art. 374-A n.º 5 c) (vigor 2022-03-21) -/
def p374A_5c : Prov := { ref := "374-A n.º 5 c)", f := rng (yr 2) (yr 5) }

/-- Art. 374-A n.º 6 a): "até 5 anos ou com pena de multa até 600 dias (372.º n.º 2)".
Source: DL 48/1995 [corpo] art. 374-A n.º 6 a) (vigor 2022-03-21) -/
def p374A_6a : Prov := { ref := "374-A n.º 6 a)", f := upToF (yr 5) 600 }

/-- Art. 374-A n.º 6 b): "de 2 a 5 anos (374.º n.º 1)".
Source: DL 48/1995 [corpo] art. 374-A n.º 6 b) (vigor 2022-03-21) -/
def p374A_6b : Prov := { ref := "374-A n.º 6 b)", f := rng (yr 2) (yr 5), clause := true }

/-- Art. 374-A n.º 6 c): "até 5 anos (374.º n.º 2)".
Source: DL 48/1995 [corpo] art. 374-A n.º 6 c) (vigor 2022-03-21) -/
def p374A_6c : Prov := { ref := "374-A n.º 6 c)", f := upTo (yr 5), clause := true }

/-- Art. 375 n.º 1: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 375 n.º 1 (vigor 2017-05-01) -/
def p375_1 : Prov := { ref := "375 n.º 1", f := rng (yr 1) (yr 8) }

/-- Art. 375 n.º 2: "diminuto valor … até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 375 n.º 2 (vigor 2017-05-01) -/
def p375_2 : Prov := { ref := "375 n.º 2", f := upToM (yr 3) }

/-- Art. 375 n.º 3: "até 3 anos ou com pena de multa".
Source: DL 48/1995 [corpo] art. 375 n.º 3 (vigor 2017-05-01) -/
def p375_3 : Prov := { ref := "375 n.º 3", f := upToM (yr 3) }

/-- Art. 376 n.º 1: "até 1 ano ou com pena de multa até 120 dias".
Source: DL 48/1995 [corpo] art. 376 n.º 1 (vigor 2017-05-01) -/
def p376 : Prov := { ref := "376 n.º 1", f := upToF (yr 1) 120 }

/-- Art. 377 n.º 1: "até 5 anos".
Source: DL 48/1995 [corpo] art. 377 n.º 1 (vigor 1900-01-01) -/
def p377_1 : Prov := { ref := "377 n.º 1", f := upTo (yr 5) }

/-- Art. 377 n.º 2: "até 6 meses ou com pena de multa até 60 dias".
Source: DL 48/1995 [corpo] art. 377 n.º 2 (vigor 1900-01-01) -/
def p377_2 : Prov := { ref := "377 n.º 2", f := upToF (mo 6) 60 }

/-- Art. 379 n.º 1: "até 2 anos ou com pena de multa até 240 dias".
Source: DL 48/1995 [corpo] art. 379 n.º 1 (vigor 1900-01-01) -/
def p379_1 : Prov := { ref := "379 n.º 1", f := upToF (yr 2) 240 }

/-- Art. 379 n.º 2: "de 1 a 8 anos".
Source: DL 48/1995 [corpo] art. 379 n.º 2 (vigor 1900-01-01) -/
def p379_2 : Prov := { ref := "379 n.º 2", f := rng (yr 1) (yr 8) }

/-- The whole catalogue. -/
def catalogue : List Prov :=
  [p131, p132, p133, p134, p135_1, p135_2, p136, p137_1,
   p137_2, p138_1, p138_2, p138_3a, p138_3b, p143_1, p143_2, p144,
   p144A_1, p144A_2, p144B_1, p144B_4, p145a, p145b, p145c, p146a,
   p146b, p148_1, p148_3, p152_1, p152_2, p152_3a, p152_3b, p152A_1,
   p152A_2a, p152A_2b, p152B_1, p152B_2, p152B_3a, p152B_3b, p152B_4a, p152B_4b,
   p153, p154, p154A, p154B, p154C, p155_153, p155_154, p155_154B,
   p158_1, p158_2, p158_3, p161_1, p161_2a, p161_2b, p162, p163_1,
   p163_2, p164_1, p164_2, p165_1, p165_2, p166_1, p166_2, p167_1,
   p167_2, p168, p169_1, p169_2, p170, p171_1, p171_2, p171_3,
   p171_4, p172_1, p172_2, p172_3, p173_1, p173_2, p174_1, p174_2,
   p175_1, p175_2, p176_1, p176_2, p176_3, p176_4, p176_5, p176_6,
   p176_7, p176A_1, p176A_2, p176C_1, p176C_3, p203, p204_1, p204_2,
   p205_1, p205_4a, p205_4b, p205_5, p208, p209, p210_1, p210_2,
   p210_3, p212, p213_1, p213_2, p214a, p214b, p214c, p215_1,
   p215_2, p215_3, p216, p217, p218_1, p218_2, p219_1, p219_4a,
   p219_4b, p220, p221_1, p221_5a, p221_5b, p222, p223_1, p223_2,
   p223_3a, p223_3b, p223_4, p224, p225_1, p225_5a, p225_5b, p226_1,
   p226_4, p227, p227A, p228, p229, p231_1, p231_2, p231_4,
   p232, p256_1, p256_3, p256_4, p257, p258, p259, p260_1,
   p260_5, p261, p262_1, p262_2, p263, p264_262_1, p264_262_2, p264_263,
   p265_1a, p265_1b, p265_2a, p266_a, p266_b, p308, p325_1, p325_2,
   p326_1, p326_2, p327_1, p328_1, p328_2, p335_1a, p335_1b, p335_2a,
   p335_2b, p367, p372_1, p372_2, p373_1, p373_2, p374_1, p374_2,
   p374A_5a, p374A_5b, p374A_5c, p374A_6a, p374A_6b, p374A_6c, p375_1, p375_2,
   p375_3, p376, p377_1, p377_2, p379_1, p379_2]
/-! ## Derived (computed) frames -/

/-- Death resulting from an assault: the base assault frame + ⅓.
Source: DL 48/1995 [corpo] art. 147 n.º 1 (vigor 1900-01-01)
"Se das ofensas previstas nos artigos 143.º a 146.º resultar a morte da vítima, o agente é punido
com a pena aplicável ao crime respectivo agravada de um terço nos seus limites mínimo e máximo." -/
def death147 (b : Prov) : Frame := agg3 b.f
/-- Grave injury resulting from a simple assault: + ¼.
Source: DL 48/1995 [corpo] art. 147 n.º 2 (vigor 1900-01-01)
"Se das ofensas previstas no artigo 143.º, na alínea a) do n.º 1 do artigo 145.º e na alínea a) do
artigo 146.º resultarem as ofensas previstas no artigo 144.º, … agravada de um quarto". -/
def grave147 (b : Prov) : Frame := agg4 b.f
/-- Source: DL 48/1995 [corpo] art. 144-B n.º 5 (vigor 2019-09-07) "agravadas de um terço, nos seus
limites mínimo e máximo, se a conduta tiver sido praticada de forma organizada". -/
def p144B_5 : Frame := agg3 p144B_1.f
/-- Source: DL 48/1995 [corpo] art. 229-A (vigor 2004-09-14) "As penas previstas no n.º 1 do artigo
227.º, no n.º 1 do artigo 227.º-A, no n.º 1 do artigo 228.º e no n.º 1 do artigo 229.º são agravadas
de um terço … se … resultarem frustrados créditos de natureza laboral". -/
def labour229A (b : Prov) : Frame := agg3 b.f
/-- Art. 160 n.º 3: "de três a doze anos".
Source: DL 48/1995 [corpo] art. 160 n.º 3 (vigor 2026-08-24) -/
def p160_3 : Frame := rng (yr 3) (yr 12)
/-- Source: DL 48/1995 [corpo] art. 160 n.º 4 (vigor 2026-08-24) "As penas previstas nos números
anteriores são agravadas de um terço, nos seus limites mínimo e máximo". -/
def p160_4 : Frame := agg3 p160_3
/-- Attack on the President's life consummated: the penalty of the crime committed + ⅓.
Source: DL 48/1995 [corpo] art. 327 n.º 2 (vigor 1900-01-01) "Em caso de consumação do crime contra a
vida, a integridade física ou a liberdade, o agente é punido com a pena correspondente ao crime
praticado agravada de um terço nos seus limites mínimo e máximo." -/
def pr327 (b : Prov) : Frame := agg3 b.f

/-! ## Qualified and privileged relations -/

/-- The pairs of `qualified` of arts. 131 to 162. -/
def qualifiedPessoas : List (String × Frame × Frame) :=
  [("132/131", p132.f, p131.f), ("135.2/135.1", p135_2.f, p135_1.f),
   ("137.2/137.1", p137_2.f, p137_1.f), ("138.2/138.1", p138_2.f, p138_1.f),
   ("138.3a/138.1", p138_3a.f, p138_1.f), ("138.3b/138.3a", p138_3b.f, p138_3a.f),
   ("143.2/143.1", p143_2.f, p143_1.f), ("145a/143.1", p145a.f, p143_1.f),
   ("145b/143.2", p145b.f, p143_2.f), ("145b/144A.2", p145b.f, p144A_2.f),
   ("145c/144", p145c.f, p144.f), ("145c/144A.1", p145c.f, p144A_1.f),
   ("144B.5/144B.1", p144B_5, p144B_1.f), ("148.3/148.1", p148_3.f, p148_1.f),
   ("152.2/152.1", p152_2.f, p152_1.f), ("152.3a/152.1", p152_3a.f, p152_1.f),
   ("152.3b/152.3a", p152_3b.f, p152_3a.f), ("152A.2a/152A.1", p152A_2a.f, p152A_1.f),
   ("152A.2b/152A.2a", p152A_2b.f, p152A_2a.f), ("152B.3a/152B.1", p152B_3a.f, p152B_1.f),
   ("152B.3b/152B.2", p152B_3b.f, p152B_2.f), ("152B.4a/152B.3a", p152B_4a.f, p152B_3a.f),
   ("152B.4b/152B.3b", p152B_4b.f, p152B_3b.f),
   ("155/153", p155_153.f, p153.f), ("155/154C", p155_153.f, p154C.f),
   ("155/154", p155_154.f, p154.f), ("155/154A", p155_154.f, p154A.f),
   ("155/154B", p155_154B.f, p154B.f),
   ("158.2/158.1", p158_2.f, p158_1.f), ("158.3/158.2", p158_3.f, p158_2.f),
   ("161.1/158.1", p161_1.f, p158_1.f), ("161.2a/161.1", p161_2a.f, p161_1.f),
   ("161.2a/158.2", p161_2a.f, p158_2.f), ("161.2b/161.2a", p161_2b.f, p161_2a.f),
   ("161.2b/158.3", p161_2b.f, p158_3.f), ("162+161.2a/162", p161_2a.f, p162.f),
   ("160.4/160.3", p160_4, p160_3)]

/-- The pairs of `qualified` of arts. 163 to 176-C. -/
def qualifiedSexuais : List (String × Frame × Frame) :=
  [("163.2/163.1", p163_2.f, p163_1.f), ("164.1/163.1", p164_1.f, p163_1.f),
   ("164.2/164.1", p164_2.f, p164_1.f), ("164.2/163.2", p164_2.f, p163_2.f),
   ("165.2/165.1", p165_2.f, p165_1.f), ("166.2/166.1", p166_2.f, p166_1.f),
   ("167.2/167.1", p167_2.f, p167_1.f), ("169.2/169.1", p169_2.f, p169_1.f),
   ("171.2/171.1", p171_2.f, p171_1.f), ("171.4/171.3", p171_4.f, p171_3.f),
   ("172.3/172.2", p172_3.f, p172_2.f), ("173.2/173.1", p173_2.f, p173_1.f),
   ("174.2/174.1", p174_2.f, p174_1.f), ("175.1/169.1", p175_1.f, p169_1.f),
   ("175.2/175.1", p175_2.f, p175_1.f), ("176.2/176.1", p176_2.f, p176_1.f),
   ("176.3/176.1", p176_3.f, p176_1.f), ("176.7/176.5", p176_7.f, p176_5.f),
   ("176.7/176.6", p176_7.f, p176_6.f), ("176A.2/176A.1", p176A_2.f, p176A_1.f),
   ("176C.3/176C.1", p176C_3.f, p176C_1.f)]

/-- The pairs of `qualified` of arts. 204 to 231. -/
def qualifiedPatrimonio : List (String × Frame × Frame) :=
  [("204.1/203", p204_1.f, p203.f), ("204.2/204.1", p204_2.f, p204_1.f),
   ("205.4a/205.1", p205_4a.f, p205_1.f), ("205.4b/205.4a", p205_4b.f, p205_4a.f),
   ("205.5/205.1", p205_5.f, p205_1.f), ("210.1/203", p210_1.f, p203.f),
   ("210.2/210.1", p210_2.f, p210_1.f), ("210.2/204.2", p210_2.f, p204_2.f),
   ("210.3/210.2", p210_3.f, p210_2.f), ("213.1/212", p213_1.f, p212.f),
   ("213.2/213.1", p213_2.f, p213_1.f), ("214a/212", p214a.f, p212.f),
   ("214b/213.2", p214b.f, p213_2.f), ("214b/214a", p214b.f, p214a.f),
   ("214c/214b", p214c.f, p214b.f), ("215.2/215.1", p215_2.f, p215_1.f),
   ("215.3/215.2", p215_3.f, p215_2.f), ("218.1/217", p218_1.f, p217.f),
   ("218.2/218.1", p218_2.f, p218_1.f), ("219.4a/219.1", p219_4a.f, p219_1.f),
   ("219.4b/219.4a", p219_4b.f, p219_4a.f), ("221.5a/221.1", p221_5a.f, p221_1.f),
   ("221.5b/221.5a", p221_5b.f, p221_5a.f), ("225.5a/225.1", p225_5a.f, p225_1.f),
   ("225.5b/225.5a", p225_5b.f, p225_5a.f), ("223.2/223.1", p223_2.f, p223_1.f),
   ("223.3a/223.1", p223_3a.f, p223_1.f), ("223.3a/218.2", p223_3a.f, p218_2.f),
   ("223.3b/223.3a", p223_3b.f, p223_3a.f), ("226.4/226.1", p226_4.f, p226_1.f),
   ("229A/227", labour229A p227, p227.f), ("229A/227A", labour229A p227A, p227A.f),
   ("229A/228", labour229A p228, p228.f), ("229A/229", labour229A p229, p229.f),
   ("231.4/231.1", p231_4.f, p231_1.f)]

/-- The pairs of `qualified` of arts. 256 to 379, and of art. 147. -/
def qualifiedOutras : List (String × Frame × Frame) :=
  [("256.3/256.1", p256_3.f, p256_1.f), ("256.4/256.3", p256_4.f, p256_3.f),
   ("325.2/325.1", p325_2.f, p325_1.f), ("326.2/326.1", p326_2.f, p326_1.f),
   ("328.2/328.1", p328_2.f, p328_1.f), ("335.1a/335.1b", p335_1a.f, p335_1b.f),
   ("335.2a/335.2b", p335_2a.f, p335_2b.f), ("373.1/373.2", p373_1.f, p373_2.f),
   ("373.2/372.1", p373_2.f, p372_1.f), ("374.1/374.2", p374_1.f, p374_2.f),
   ("374A.5a/372.1", p374A_5a.f, p372_1.f), ("374A.5b/373.1", p374A_5b.f, p373_1.f),
   ("374A.5c/373.2", p374A_5c.f, p373_2.f), ("374A.6a/372.2", p374A_6a.f, p372_2.f),
   ("374A.6b/374.1", p374A_6b.f, p374_1.f), ("374A.6c/374.2", p374A_6c.f, p374_2.f),
   ("375.1/375.2", p375_1.f, p375_2.f), ("379.2/379.1", p379_2.f, p379_1.f),
   ("147.1/143.1", death147 p143_1, p143_1.f), ("147.1/143.2", death147 p143_2, p143_2.f),
   ("147.1/144", death147 p144, p144.f), ("147.1/145a", death147 p145a, p145a.f),
   ("147.1/145b", death147 p145b, p145b.f), ("147.1/145c", death147 p145c, p145c.f),
   ("147.1/146a", death147 p146a, p146a.f), ("147.1/146b", death147 p146b, p146b.f),
   ("147.2/143.1", grave147 p143_1, p143_1.f), ("147.2/145a", grave147 p145a, p145a.f),
   ("147.2/146a", grave147 p146a, p146a.f)]

/-- (label, qualified variant, base) pairs as stated or implied by the code. -/
def qualified : List (String × Frame × Frame) :=
  qualifiedPessoas ++ qualifiedSexuais ++ qualifiedPatrimonio ++ qualifiedOutras

/-- (label, privileged variant, base) pairs. Some are lighter *related* offences rather than
privileged forms stricto sensu (e.g. 144-B n.º 4, a distinct allocation offence; 137 n.º 1 and
148, negligent counterparts; 167 fraude sexual vs 163/164). -/
def privileged : List (String × Frame × Frame) :=
  [("133/131", p133.f, p131.f), ("134/131", p134.f, p131.f), ("136/131", p136.f, p131.f),
   ("137.1/131", p137_1.f, p131.f), ("146a/143.1", p146a.f, p143_1.f),
   ("146a/143.2", p146a.f, p143_2.f), ("146b/144", p146b.f, p144.f),
   ("148.1/143.1", p148_1.f, p143_1.f), ("148.3/144", p148_3.f, p144.f),
   ("144B.4/144B.1", p144B_4.f, p144B_1.f), ("152B.2/152B.1", p152B_2.f, p152B_1.f),
   ("167.1/163.1", p167_1.f, p163_1.f), ("167.2/164.1", p167_2.f, p164_1.f),
   ("176.4/176.1", p176_4.f, p176_1.f), ("231.2/231.1", p231_2.f, p231_1.f),
   ("260.5/260.1", p260_5.f, p260_1.f), ("265.2a/265.1a", p265_2a.f, p265_1a.f),
   ("266b/266a", p266_b.f, p266_a.f), ("375.2/375.1", p375_2.f, p375_1.f),
   ("377.2/377.1", p377_2.f, p377_1.f), ("223.4/223.1", p223_4.f, p223_1.f),
   ("209/203", p209.f, p203.f)]

/-- **Finding.** Every qualified variant dominates its base (min, max, fine): no inversion. -/
theorem qualified_dominate : qualified.all (fun r => dominates r.2.1 r.2.2) = true := by decide

/-- **Finding.** Every qualification is strict (the frames differ). -/
theorem qualified_strict : qualified.all (fun r => r.2.1 != r.2.2) = true := by decide

/-- **Finding.** Every privileged variant is dominated by its base. -/
theorem privileged_dominated : privileged.all (fun r => dominates r.2.2 r.2.1) = true := by decide

theorem qualified_count : qualified.length = 122 ∧ privileged.length = 22 := by decide

/-! ## Art. 202 value classes and value-tiered frames -/

/-- Source: DL 48/1995 [corpo] art. 202 a) (vigor 1900-01-01) "Valor elevado: aquele que exceder 50
unidades de conta avaliadas no momento da prática do facto". `u` = UC in cents, `v` = value. -/
def elevado (u v : Nat) : Bool := decide (v > 50 * u)
/-- Source: DL 48/1995 [corpo] art. 202 b) (vigor 1900-01-01) "Valor consideravelmente elevado:
aquele que exceder 200 unidades de conta". -/
def consElevado (u v : Nat) : Bool := decide (v > 200 * u)
/-- Source: DL 48/1995 [corpo] art. 202 c) (vigor 1900-01-01) "Valor diminuto: aquele que não exceder
uma unidade de conta". -/
def diminuto (u v : Nat) : Bool := decide (v ≤ u)

/-- The three classes are nested and, for `u ≥ 1`, diminuto excludes elevado. -/
theorem classes_nested (u v : Nat) :
    (consElevado u v = true → elevado u v = true) ∧
    (1 ≤ u → diminuto u v = true → elevado u v = false) := by
  simp [consElevado, elevado, diminuto]; omega

inductive Tier | base | t1 | t2
  deriving DecidableEq, Repr

def Tier.rank : Tier → Nat
  | .base => 0 | .t1 => 1 | .t2 => 2

def Tier.max (a b : Tier) : Tier := if a.rank ≤ b.rank then b else a

theorem Tier.rank_max (a b : Tier) : (Tier.max a b).rank = Nat.max a.rank b.rank := by
  cases a <;> cases b <;> decide

/-- Tier induced by the value alone (202 a)/b)). -/
def valueTier (u v : Nat) : Tier :=
  if v > 200 * u then .t2 else if v > 50 * u then .t1 else .base

/-- Tier of a qualified theft given the value and the strongest other circumstance `c`.
Source: DL 48/1995 [corpo] art. 204 n.º 3 (vigor 2017-05-01) "só é considerado … o que tiver efeito
agravante mais forte"; n.º 4 "Não há lugar à qualificação se a coisa ou o animal furtados forem de
diminuto valor." -/
def qualTier (u v : Nat) (c : Tier) : Tier :=
  if v ≤ u then .base else Tier.max (valueTier u v) c

/-- Same without the diminuto exclusion (burla 218 has none). -/
def qualTierNoDim (u v : Nat) (c : Tier) : Tier := Tier.max (valueTier u v) c

theorem valueTier_mono (u v w : Nat) (h : v ≤ w) :
    (valueTier u v).rank ≤ (valueTier u w).rank := by
  unfold valueTier; split <;> split <;> (try split) <;> (try split) <;> simp [Tier.rank] <;> omega

theorem qualTier_mono (u v w : Nat) (c : Tier) (h : v ≤ w) :
    (qualTier u v c).rank ≤ (qualTier u w c).rank := by
  unfold qualTier
  split
  · simp [Tier.rank]
  · rw [if_neg (by omega), Tier.rank_max, Tier.rank_max]
    have := valueTier_mono u v w h
    simp only [Nat.max_def]; split <;> split <;> omega

/-- A family of three value tiers (base / elevado / consideravelmente elevado). -/
structure Family where
  b : Frame
  t1 : Frame
  t2 : Frame

def Family.at (F : Family) : Tier → Frame
  | .base => F.b | .t1 => F.t1 | .t2 => F.t2

def Family.chain (F : Family) : Bool :=
  dominates F.t1 F.b && dominates F.t2 F.t1 && dominates F.t2 F.b

/-- Furto 203 / 204 n.º 1 / 204 n.º 2. -/
def furtoF : Family := ⟨p203.f, p204_1.f, p204_2.f⟩
/-- Abuso de confiança 205 n.º 1 / n.º 4 a) / n.º 4 b). -/
def abusoF : Family := ⟨p205_1.f, p205_4a.f, p205_4b.f⟩
/-- Dano 212 / 213 n.º 1 / 213 n.º 2 (213 n.º 3 imports 204 n.ºs 3–4). -/
def danoF : Family := ⟨p212.f, p213_1.f, p213_2.f⟩
/-- Burla 217 / 218 n.º 1 / 218 n.º 2. -/
def burlaF : Family := ⟨p217.f, p218_1.f, p218_2.f⟩
/-- Burla relativa a seguros 219 n.º 1 / n.º 4 a) / n.º 4 b). -/
def seguroF : Family := ⟨p219_1.f, p219_4a.f, p219_4b.f⟩
/-- Burla informática 221 n.º 1 / n.º 5 a) / n.º 5 b). -/
def informF : Family := ⟨p221_1.f, p221_5a.f, p221_5b.f⟩
/-- Abuso de cartão 225 n.º 1 / n.º 5 a) / n.º 5 b). -/
def cartaoF : Family := ⟨p225_1.f, p225_5a.f, p225_5b.f⟩

def families : List Family := [furtoF, abusoF, danoF, burlaF, seguroF, informF, cartaoF]

theorem families_chain : families.all Family.chain = true := by decide

theorem dominates_refl (f : Frame) : dominates f f = true := by
  rcases f with ⟨lo, hi, fine⟩
  cases fine with
  | none => simp [dominates, fineGe]
  | some p => simp [dominates, fineGe]

theorem Family.at_mono (F : Family) (hF : F.chain = true) (a b : Tier) (h : a.rank ≤ b.rank) :
    dominates (F.at b) (F.at a) = true := by
  simp only [Family.chain, Bool.and_eq_true] at hF
  obtain ⟨⟨h1, h2⟩, h3⟩ := hF
  cases a <;> cases b <;> simp_all [Family.at, Tier.rank, dominates_refl]

/-- **Finding.** ∀ UC, ∀ circumstance, the 204-style frame is monotone in the value, for every
value family whose tiers form a chain (all seven do). `qualTier` applies the 204 n.º 4 diminuto
exclusion, which literally holds only for 204 and (via 213 n.º 3) 213; see
`valueFrameNoDim_mono` for the families without it. -/
theorem valueFrame_mono (F : Family) (hF : F.chain = true) (u v w : Nat) (c : Tier) (h : v ≤ w) :
    dominates (F.at (qualTier u w c)) (F.at (qualTier u v c)) = true :=
  F.at_mono hF _ _ (qualTier_mono u v w c h)

/-- Same, without the diminuto exclusion (205, 218, 219, 221, 225 do not import 204 n.º 4). -/
theorem valueFrameNoDim_mono (F : Family) (hF : F.chain = true) (u v w : Nat) (c : Tier)
    (h : v ≤ w) :
    dominates (F.at (qualTierNoDim u w c)) (F.at (qualTierNoDim u v c)) = true := by
  apply F.at_mono hF
  unfold qualTierNoDim
  rw [Tier.rank_max, Tier.rank_max]
  have := valueTier_mono u v w h
  simp only [Nat.max_def]; split <;> split <;> omega

theorem furtoFrame_mono (u v w : Nat) (c : Tier) (h : v ≤ w) :
    dominates (furtoF.at (qualTier u w c)) (furtoF.at (qualTier u v c)) = true :=
  valueFrame_mono furtoF (by decide) u v w c h

/-- Monotone also in the circumstance tier. -/
theorem furtoFrame_mono_circ (u v : Nat) (c d : Tier) (h : c.rank ≤ d.rank) :
    dominates (furtoF.at (qualTier u v d)) (furtoF.at (qualTier u v c)) = true := by
  apply furtoF.at_mono (by decide)
  unfold qualTier; split
  · simp [Tier.rank]
  · rw [Tier.rank_max, Tier.rank_max]; simp only [Nat.max_def]; split <;> split <;> omega

/-- **Finding (cliff at 50 UC).** One cent above 50 UC raises the maximum from 3 to 5 years. -/
theorem furto_cliff_50 (u : Nat) (hu : 1 ≤ u) :
    furtoF.at (qualTier u (50 * u) .base) = p203.f ∧
    furtoF.at (qualTier u (50 * u + 1) .base) = p204_1.f := by
  unfold qualTier valueTier
  refine ⟨?_, ?_⟩
  · rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]; rfl
  · rw [if_neg (by omega), if_neg (by omega), if_pos (by omega)]; rfl

/-- **Finding (cliff at 200 UC).** One cent above 200 UC multiplies the minimum by 24 (1 month →
2 years) and removes the fine alternative. -/
theorem furto_cliff_200 (u : Nat) (hu : 1 ≤ u) :
    furtoF.at (qualTier u (200 * u) .base) = p204_1.f ∧
    furtoF.at (qualTier u (200 * u + 1) .base) = p204_2.f ∧
    p204_2.f.lo = 24 * p204_1.f.lo := by
  unfold qualTier valueTier
  refine ⟨?_, ?_, by decide⟩
  · rw [if_neg (by omega), if_neg (by omega), if_pos (by omega)]; rfl
  · rw [if_neg (by omega), if_pos (by omega)]; rfl

/-- **Finding (diminuto cliff).** With an n.º 2 circumstance (e.g. break-in), a theft of exactly
1 UC is simple theft (204 n.º 4), one cent more is 2–8 years (∀ UC). -/
theorem furto_cliff_diminuto (u : Nat) :
    furtoF.at (qualTier u u .t2) = p203.f ∧ furtoF.at (qualTier u (u + 1) .t2) = p204_2.f := by
  unfold qualTier
  refine ⟨?_, ?_⟩
  · rw [if_pos (Nat.le_refl u)]; rfl
  · rw [if_neg (by omega)]
    unfold valueTier; split <;> (try split) <;> rfl

/-- **Finding (asymmetry).** Burla has no diminuto exclusion: a 1-cent fraud by someone who makes
fraud a way of life (218 n.º 2 b)) is 2–8 years, while a 1-cent theft "fazendo da prática de furtos
modo de vida" (204 n.º 1 h)) is simple theft. -/
theorem burla_no_diminuto_exclusion (u : Nat) (hu : 1 ≤ u) :
    burlaF.at (qualTierNoDim u 1 .t2) = p218_2.f ∧ furtoF.at (qualTier u 1 .t1) = p203.f := by
  unfold qualTierNoDim qualTier valueTier
  refine ⟨?_, ?_⟩
  · rw [if_neg (by omega), if_neg (by omega)]; rfl
  · rw [if_pos hu]; rfl

/-- **Finding.** The 200-UC tier has minimum 2 years in 204, 213, 218, 219, 221, 225 but only
1 year in 205 n.º 4 b) (abuso de confiança). -/
theorem abuso_t2_lighter :
    [furtoF, danoF, burlaF, seguroF, informF, cartaoF].all (fun F => F.t2 == rng (yr 2) (yr 8))
      = true ∧ abusoF.t2 = rng (yr 1) (yr 8) ∧ abusoF.b = furtoF.b ∧ abusoF.t1 = furtoF.t1 := by
  decide

/-! ## Violent variants by value: roubo 210, extorsão 223, dano com violência 214 -/

/-- Robbery frame by value alone. Source: DL 48/1995 [corpo] art. 210 n.º 2 b) (vigor 2017-05-01)
"Se verificarem, singular ou cumulativamente, quaisquer requisitos referidos nos n.os 1 e 2 do artigo
204.º, sendo correspondentemente aplicável o disposto no n.º 4 do mesmo artigo." -/
def rouboFrame (u v : Nat) : Frame := if v > u ∧ v > 50 * u then p210_2.f else p210_1.f
/-- Extortion by value. Source: DL 48/1995 [corpo] art. 223 n.º 3 a) (vigor 1900-01-01)
"Nas alíneas a), f) ou g) do n.º 2 do artigo 204.º … de 3 a 15 anos". -/
def extorsaoFrame (u v : Nat) : Frame := if v > 200 * u then p223_3a.f else p223_1.f
/-- Damage with violence by value. Source: DL 48/1995 [corpo] art. 214 n.º 1 a)–b) (vigor
1900-01-01) "No caso do artigo 212.º, … de 1 a 8 anos; No caso do artigo 213.º, … de 3 a 15 anos";
213 n.º 1 a) "valor elevado", n.º 3 → 204 n.º 4. -/
def danoViolFrame (u v : Nat) : Frame := if v > u ∧ v > 50 * u then p214b.f else p214a.f

/-- **Finding.** ∀ UC, ∀ value: robbery dominates theft. -/
theorem roubo_ge_furto (u v : Nat) :
    dominates (rouboFrame u v) (furtoF.at (qualTier u v .base)) = true := by
  unfold rouboFrame qualTier valueTier
  split <;> split <;> (try split) <;> (try split) <;> first | decide | (exfalso; omega)

/-- **Finding.** ∀ UC, ∀ value: extortion dominates fraud. -/
theorem extorsao_ge_burla (u v : Nat) :
    dominates (extorsaoFrame u v) (burlaF.at (valueTier u v)) = true := by
  unfold extorsaoFrame valueTier
  by_cases h1 : v > 200 * u <;> by_cases h2 : v > 50 * u <;>
    simp only [h1, h2, ↓reduceIte] <;> first | decide | (exfalso; omega)

/-- **Finding.** ∀ UC, ∀ value: damage with violence dominates damage. -/
theorem danoViol_ge_dano (u v : Nat) :
    dominates (danoViolFrame u v) (danoF.at (qualTier u v .base)) = true := by
  unfold danoViolFrame qualTier valueTier
  split <;> split <;> (try split) <;> (try split) <;> first | decide | (exfalso; omega)

/-- **Finding.** Between 50 and 200 UC robbery is 3–15 years but extortion stays "até 5 anos"
(223 n.º 3 a) refers only to 204 n.º 2 a), not to 204 n.º 1 a)). -/
theorem extorsao_gap (u v : Nat) (h1 : 50 * u < v) (h2 : v ≤ 200 * u) :
    extorsaoFrame u v = p223_1.f ∧ rouboFrame u v = p210_2.f ∧
    p223_1.f.hi < p210_2.f.hi := by
  unfold extorsaoFrame rouboFrame
  rw [if_neg (by omega), if_pos (by omega)]
  exact ⟨rfl, rfl, by decide⟩

/-! ## Art. 204 n.º 3 ties and art. 206 n.º 1 -/

/-- Qualifying circumstances of art. 204, by tier and by whether art. 206 n.º 1 lets restitution
extinguish liability ("Nos casos previstos nas alíneas a), b) e e) do n.º 1, na alínea a) do n.º 2
do artigo 204.º"). Source: DL 48/1995 [corpo] art. 206 n.º 1 (vigor 2017-05-01). -/
inductive Circ | n1a | n1b | n1e | n1other | n2a | n2e | n2other
  deriving DecidableEq, Repr

def Circ.tier : Circ → Tier
  | .n1a | .n1b | .n1e | .n1other => .t1
  | .n2a | .n2e | .n2other => .t2

def Circ.ext : Circ → Bool
  | .n1a | .n1b | .n1e | .n2a => true
  | _ => false

/-- Reading R1: the "chosen" circumstance is the first one of maximal tier in the order the facts
are listed; extinction iff that one is in 206 n.º 1. -/
def chosen : List Circ → Option Circ
  | [] => none
  | c :: cs => match chosen cs with
    | none => some c
    | some d => if c.tier.rank ≥ d.tier.rank then some c else some d

def extChosen (cs : List Circ) : Bool := match chosen cs with
  | some c => c.ext | none => false

def maxRank (cs : List Circ) : Nat := cs.foldr (fun c m => Nat.max c.tier.rank m) 0

/-- Reading R2: extinction iff *some* circumstance of maximal tier is listed in 206 n.º 1. -/
def extAny (cs : List Circ) : Bool := cs.any (fun c => c.tier.rank == maxRank cs && c.ext)
/-- Reading R3: extinction iff *every* circumstance of maximal tier is listed in 206 n.º 1. -/
def extAll (cs : List Circ) : Bool :=
  !cs.isEmpty && cs.all (fun c => c.tier.rank != maxRank cs || c.ext)

/-- **Finding.** R1 is order-dependent (not a function of the facts), and R2/R3 disagree on the
tie between considerably-high value (n.º 2 a)) and break-in (n.º 2 e)). -/
theorem tie_204_206 :
    extChosen [.n2a, .n2e] = true ∧ extChosen [.n2e, .n2a] = false ∧
    extAny [.n2a, .n2e] = true ∧ extAll [.n2a, .n2e] = false := by decide

/-- Without ties of maximal tier the readings coincide (single circumstance). -/
theorem readings_agree_single (c : Circ) :
    extChosen [c] = c.ext ∧ extAny [c] = c.ext ∧ extAll [c] = c.ext := by
  cases c <;> decide

/-- A lower-tier listed circumstance does not rescue a higher unlisted one under any reading. -/
theorem lower_tier_irrelevant :
    extChosen [.n1a, .n2e] = false ∧ extAny [.n1a, .n2e] = false ∧
    extAll [.n1a, .n2e] = false := by decide

end Law.Penal.Especial
