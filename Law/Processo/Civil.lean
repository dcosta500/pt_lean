import Law.Common

/-!
# Código de Processo Civil and LOSJ: alçadas, appeals, value of the cause, fines, deadlines

## (1) What is formalized (text read from `data/dre.sqlite3`)
Sources: `Lei 41/2013 [anexo]` (Código de Processo Civil), `Lei 62/2013 [decreto]` (Lei da
Organização do Sistema Judiciário, LOSJ), and `Lei 7/2009 [anexo]` art. 234 (holidays, only to
build the court calendar). Most CPC articles carry the DB's original-text vigor `1900-01-01`.
* **Alçadas and hierarchy**: LOSJ 44 n.ºs 1, 3 (5 000 € / 30 000 €, law at filing), 42 n.º 2.
* **Admissibility of appeals**: CPC 629 n.ºs 1–3 (value + sucumbência test, "fundada dúvida"
  fallback, "sempre admissível" grounds, Relação-only grounds), 542 n.º 3, 633 n.º 5 (subordinate
  appeal), 671 n.ºs 1–3 and 672 n.º 1 (revista, dupla conforme, revista excecional), 678 n.º 1
  (per saltum).
* **Value of the cause**: CPC 297 n.ºs 2–3 (cumulative / alternative / subsidiary claims, interest),
  299 n.º 2 (counterclaim), 300 n.º 2 (periodic prestações, ×20 and the "alçada da Relação + 0,01 €"
  fiction), 303 (state of persons, diffuse interests), 304 n.º 3 a).
* **Value-tiered regimes**: CPC 40 n.º 1 a), 58, 468 n.º 5, 511 n.º 1, 550 n.ºs 2 d)–3, 597,
  604 n.º 5, 722 n.º 1 e)–f), 751 n.º 4; LOSJ 117 n.º 1 a) (juízos centrais cíveis > 50 000 €).
* **Fines**: CPC 139 n.ºs 3–6 (late acts: 10/25/40 % of the taxa de justiça capped at ½/3/7 UC, +25 %
  penalty), 570 n.ºs 3, 5 and 642 n.º 1 (unpaid taxa), 858 and 866 (exequente). UC is a parameter.
* **Deadline lengths**: CPC 141 n.º 2, 142, 149 n.º 1, 156 n.ºs 1, 3, 245 n.ºs 1–3, 5 (dilação),
  569 n.ºs 1, 4–5, 585, 586, 638 n.ºs 1, 5, 7, 671 n.º 4, 678 n.º 2, 689 n.º 1.
* **Deadline computation on the calendar**: CPC 138 n.ºs 1–2 (continuity, suspension in the férias
  judiciais unless ≥ 6 months or urgent, roll-forward on closed days), 139 n.º 5 grace days,
  LOSJ 28 (férias: 22 Dec–3 Jan, Palm Sunday–Easter Monday, 16 Jul–31 Aug, with a Gregorian Easter
  computus), CT 234 n.º 1 (mandatory holidays; with weekends = days the courts are closed).

## (2) FINDINGS
* `admissivel_mono_valor`, `admissivel_mono_sucumb`, `admissivel_duvida_widens`,
  `admissivel_requires_valor`: the 629 admissibility predicate is monotone in value and in
  sucumbência; the "fundada dúvida" fallback only widens it; absent a 629 n.º 2/3 ground the value
  must exceed the alçada.
* `cliff_alcada`, `cliff_sucumbencia`: two one-cent cliffs (at the alçada and at half of it), for
  both courts; `conditions_independent`: neither condition implies the other even with
  sucumbência ≤ value; `sucumb_gt_alcada_suffices`: when sucumbência > alçada (and ≤ value) the
  value condition is redundant.
* `revista_valor_implies_apelacao_valor`: the two-tier alçada table is consistent — every cause
  value-admissible to the STJ was value-admissible to the Relação. `perSaltum_valor_eq_revista`:
  678 n.º 1 a)–b) are *exactly* the 629 n.º 1 test for the Relação (no doubt fallback), and
  `perSaltum_implies_apelacao`.
* `admSubordinado_iff`: when the independent appeal is value-based, 633 n.º 5 waives only the
  sucumbência test of the subordinate appellant (borrowing the main appellant's), not the value
  test; `subordinado_tiny`. But `subordinado_value_waived_by_ground`: if the independent appeal
  rests on a 629 n.º 2 ground, the literal text admits the subordinate appeal whatever the value.
* `arrendamento_one_level`, `n3_grounds_not_revista`: the 629 n.º 3 grounds give exactly one level;
  `dupla_conforme_not_sempre`, `revista_requires_valor`: the dupla conforme never blocks a "sempre
  admissível" ground and the revista excecional (672) does not dispense with the value test.
* `admValorCom_antitone` (LOSJ 44 n.º 3): raising the alçadas can only remove appeals.
* `cumulacao_crosses_alcada`, `cumulacao_mono`: cumulating two unappealable 5 000 € claims (297 n.º 2)
  makes the cause appealable; `alternativos_le_cumulados`, `subsidiarios_le_alternativos`.
* `periodico_unknown_vs_known`: the 300 n.º 2 "undetermined duration" value (30 000,01 €) is not a
  neutral default — it is lower than the 20-year value iff the annual amount exceeds 1 500 €, so
  knowing the duration can raise or lower the value; `periodico_revista_threshold`,
  `periodico_le_20x`, `periodico_mono_anos`, `periodico_saturates`.
* `estado_pessoas_exceeds_alcadas`, `estado_pessoas_revista_duvida`, `fiction_never_central`: the
  "alçada da Relação + 0,01 €" fiction (300 n.º 2, 303 n.ºs 1–2) puts such causes above both alçadas
  (revista always value-admissible under doubt) but *never* in the juízos centrais cíveis (LOSJ 117:
  > 50 000 €), whereas diffuse-interest causes (cap 60 000 €, `difusos_le_cap`) can get there.
* `alimentos_provisorios_thresholds`: the value of a provisional-maintenance procedure exceeds the
  first-instance alçada iff ≥ 416,67 €/month (necessary, not sufficient, for an appeal) and the
  Relação's iff ≥ 2 500,01 €/month — but `alimentos_provisorios_no_revista`: 370 n.º 2 bars the
  revista in cautelares anyway, so the second threshold never opens the STJ.
* `testemunhas_iff_inapelavel`, `alegacoes_iff_testemunhas`: the 511 witness halving and the 604 n.º 5
  time halving use exactly the first-instance appeal threshold (5 witnesses ⇔ no appeal on value).
  `habitacao_iff_sumaria`: 751 n.º 4 and 550 n.º 2 d) share the 10 000 € breakpoint;
  `regime597_not_revistavel`.
* `regimes_eq_tabela`, `regimes_by_banda`, `every_boundary_is_cliff`: ten value-dependent rules
  (511, 597, 550, 751, 722 e)/f), 58, LOSJ 117, appeal to Relação/STJ) depend on the value only
  through six bands with boundaries 5 000 / 10 000 / 15 000 / 30 000 / 50 000 €, and each boundary
  is a real one-cent cliff; `habitacao_cliff`: home protection in enforcement drops from 30 to
  12 months at 10 000,01 €.
* `patrocinio_iff`, `patrocinio_mono`: 58 requires some professional representation exactly above
  5 000 €, monotonically. `advogado_readingB_not_ex_ante`, `advogado_B_implies_A`: in 40 n.º 1 a)
  "em que seja admissível recurso ordinário" only the abstract (value) reading is decidable when
  the action is filed; the concrete (sucumbência) reading is strictly narrower.
* `multa_mono_dia`, `multa_mono_taxa`, `multa_caps_bind`, `multa_bounds`: the 139 n.º 5 schedule is
  monotone; caps bind from 5 UC, 12 UC and 17,5 UC of taxa; never above 40 % of the taxa nor 7 UC.
* `penalizado_lt_dia_seguinte`: incentive consistency of 139 n.ºs 5–6 — acting on day d and paying
  late with the 25 % penalty is always strictly cheaper than acting on day d+1 (any taxa, UC > 0);
  `penalizacao_exact`.
* `multa139_vs_570`: a 3rd-day late act costs more than the 570 n.º 3 fine for an unpaid taxa iff
  the taxa exceeds 12,5 UC; `multa570_readings_agree`, `multa570_escalates` (n.º 5 ≥ n.º 3).
* `multaExequente_coherent_iff`: in 858/866 the frame "≥ 10 UC, ≤ 2 × max taxa de justiça" is
  coherent (both clamp orders agree for every value) iff 10 UC ≤ 2 × max taxa; otherwise the text is
  contradictory and the result depends on which bound prevails.
* `contestacao_range`, `contestacao_values`, `contestacao_max_with_extension`: with the 245 dilações
  the defence period takes the values 30, 35, 40, 45, 50, 60, 65 days (95 with extension).
  `replica_limit_redundant`: the 586 in-fine limit is redundant (the imported 569 cap equals the
  30-day réplica period).
* `suspensao_only_delays`, `walk_mono_susp`: suspension in the férias never shortens a deadline.
  `cliff_seis_meses`: but the "≥ 6 months" exception of 138 n.º 1 inverts deadlines — notified on
  15 Jul 2026, a 179-day deadline ends 11 Mar 2027 while a 184-day (six-month) one ends
  15 Jan 2027, 55 days earlier. `contestacao_verao`.
* `art142_one_le_separate`: counting dilação + peremptory period as one (142) never ends later than
  counting separately (any closure calendar, no suspension); `art142_example`: with suspension the
  difference is two weeks (21 Dec 2026 vs 5 Jan 2027 for service on 16 Nov 2026).
* `multa_grace_readings`, `diaUtil_readings_le`, `multa_grace_agree_outside`: "três primeiros dias
  úteis" in 139 n.º 5 is ambiguous around férias: for a deadline ending 21 Dec 2026 the grace ends
  24 Dec 2026 (only closed days skipped) or 6 Jan 2027 (férias also skipped); the second reading is
  never earlier (`diaUtil_readings_le`, general); `multa_grace_agree_outside` only checks one date
  outside the férias (14 Dec 2026).

## (3) Deliberately left out
* The taxa de justiça itself, the UC and the "máximo da taxa de justiça" (Regulamento das Custas
  Processuais): parameters. Rounding of fines: exact values (139 fines in units of 1/80 cent).
* 296 (general principle), 301–302, 304 n.ºs 1–2 and 3 b)–f), 305–310 (procedure to fix the
  value): no formal content beyond "value = some given amount". 548 ("forma única") is trivial.
* The non-value conditions of the appeal grounds (what is "competência", "contradição", etc.):
  modelled as given flags; 630 (non-appealable orders) and 644/647/676 (types and effects of appeals).
* Tolerância de ponto (138 n.º 3), the optional local Good Friday (CT 234 n.º 2), and month-based
  deadlines (CC 279): deadlines are in days; the six-month length is given in days.
* Fuel bounds: `walk` (500 days) and `roll` (30 days) are bounded for totality; all concrete dates
  are kernel-checked and the general theorems hold for every fuel.
-/

namespace Law.Processo.Civil

/-! ## 1. Alçadas (LOSJ art. 44) and the hierarchy of appeals (LOSJ art. 42) -/

/-- Courts that have an alçada in civil matters. -/
inductive Tribunal
  | primeira  -- tribunais judiciais de primeira instância
  | relacao   -- tribunais da Relação
  deriving DecidableEq, Repr

/-- Alçadas, in cents.
Source: Lei 62/2013 [decreto] art. 44 n.º 1 (vigor 1900-01-01)
"Em matéria cível, a alçada dos tribunais da Relação é de (euro) 30 000 e a dos tribunais de
primeira instância é de (euro) 5000." -/
def alcada : Tribunal → Nat
  | .primeira => 500000
  | .relacao  => 3000000

abbrev alcada1 : Nat := alcada .primeira
abbrev alcadaR : Nat := alcada .relacao

/-- Source: Lei 62/2013 [decreto] art. 42 n.º 2 (vigor 1900-01-01)
"Em regra, o Supremo Tribunal de Justiça conhece, em recurso, das causas cujo valor exceda a alçada
dos tribunais da Relação e estes das causas cujo valor exceda a alçada dos tribunais judiciais de
primeira instância." -/
def hierarquiaRegra (t : Tribunal) (valor : Nat) : Bool := decide (valor > alcada t)

/-! ## 2. Decisions that admit appeal (CPC art. 629, 633 n.º 5, 678, 542 n.º 3) -/

/-- Grounds on which appeal is "sempre admissível", independently of value and sucumbência.
Source: Lei 41/2013 [anexo] art. 629 n.ºs 2–3 (vigor 1900-01-01); art. 542 n.º 3 (vigor 1900-01-01). -/
inductive Fundamento
  | nenhum
  /-- 629 n.º 2 a): competência internacional, matéria, hierarquia, caso julgado. -/
  | competencia
  /-- 629 n.º 2 b): decisions on the value of the cause / incidents, on the ground that it exceeds
  the alçada. -/
  | valorExcede
  /-- 629 n.º 2 c): against uniformized case law of the STJ. -/
  | contraJurisprudencia
  /-- 629 n.º 2 d): Relação decision in contradiction with another Relação decision. -/
  | contradicaoRelacao
  /-- 629 n.º 3 a): validity/subsistence/termination of leases (to the Relação only). -/
  | arrendamento
  /-- 629 n.º 3 b): value in procedimentos cautelares (to the Relação only). -/
  | valorCautelar
  /-- 629 n.º 3 c): indeferimento liminar (to the Relação only). -/
  | indeferimentoLiminar
  /-- 542 n.º 3: condemnation for litigância de má-fé, "em um grau". -/
  | maFe
  deriving DecidableEq, Repr

/-- Does the ground make appeal "sempre admissível" from a decision of court `t`?
629 n.º 2 a)–c) apply to every appeal, 629 n.º 2 d) only to an "acórdão da Relação" (its further
conditions — no ordinary appeal for a reason other than the alçada, no conforming uniformization —
are folded into the flag); 629 n.º 3 only to the appeal "para a Relação", i.e. from a
first-instance decision; 542 n.º 3 grants one degree (we read it as the appeal from the first court
that condemns, here modelled as the first instance).
Source: Lei 41/2013 [anexo] art. 629 n.ºs 2, 3 (vigor 1900-01-01); art. 542 n.º 3 (vigor 1900-01-01) -/
def sempreAdmissivel (t : Tribunal) : Fundamento → Bool
  | .nenhum => false
  | .competencia | .valorExcede | .contraJurisprudencia => true
  | .contradicaoRelacao => t == .relacao  -- 629 n.º 2 d) concerns only "acórdão da Relação"
  | .arrendamento | .valorCautelar | .indeferimentoLiminar | .maFe => t == .primeira

/-- The value test of 629 n.º 1: value of the cause above the alçada of the court appealed from
**and** sucumbência above half that alçada; "em caso de fundada dúvida acerca do valor da
sucumbência, somente ao valor da causa". `2 * s > a` is the exact form of `s > a/2`.
Source: Lei 41/2013 [anexo] art. 629 n.º 1 (vigor 1900-01-01) -/
def admValor (t : Tribunal) (valor sucumb : Nat) (duvida : Bool) : Bool :=
  decide (valor > alcada t) && (duvida || decide (2 * sucumb > alcada t))

/-- Admissibility of the ordinary appeal: value test or a "sempre admissível" ground.
Source: Lei 41/2013 [anexo] art. 629 n.ºs 1–3 (vigor 1900-01-01) -/
def admissivel (t : Tribunal) (valor sucumb : Nat) (duvida : Bool) (f : Fundamento) : Bool :=
  sempreAdmissivel t f || admValor t valor sucumb duvida

theorem admValor_iff (t : Tribunal) (v s : Nat) (d : Bool) :
    admValor t v s d = true ↔ v > alcada t ∧ (d = true ∨ 2 * s > alcada t) := by
  cases d <;> simp [admValor]

/-- Monotone in the value of the cause. -/
theorem admissivel_mono_valor (t : Tribunal) (v v' s : Nat) (d : Bool) (f : Fundamento)
    (h : v ≤ v') (ha : admissivel t v s d f = true) : admissivel t v' s d f = true := by
  simp only [admissivel, Bool.or_eq_true, admValor_iff] at *
  rcases ha with ha | ⟨h1, h2⟩
  · exact Or.inl ha
  · exact Or.inr ⟨by omega, h2⟩

/-- Monotone in the sucumbência. -/
theorem admissivel_mono_sucumb (t : Tribunal) (v s s' : Nat) (d : Bool) (f : Fundamento)
    (h : s ≤ s') (ha : admissivel t v s d f = true) : admissivel t v s' d f = true := by
  simp only [admissivel, Bool.or_eq_true, admValor_iff] at *
  rcases ha with ha | ⟨h1, h2 | h2⟩
  · exact Or.inl ha
  · exact Or.inr ⟨h1, Or.inl h2⟩
  · exact Or.inr ⟨h1, Or.inr (by omega)⟩

/-- The "fundada dúvida" fallback only ever widens admissibility. -/
theorem admissivel_duvida_widens (t : Tribunal) (v s : Nat) (f : Fundamento)
    (ha : admissivel t v s false f = true) : admissivel t v s true f = true := by
  simp only [admissivel, Bool.or_eq_true, admValor_iff] at *
  rcases ha with ha | ⟨h1, _⟩
  · exact Or.inl ha
  · exact Or.inr ⟨h1, Or.inl trivial⟩

/-- Without a "sempre admissível" ground, the value must exceed the alçada (whatever the
sucumbência or doubt). -/
theorem admissivel_requires_valor (t : Tribunal) (v s : Nat) (d : Bool)
    (ha : admissivel t v s d .nenhum = true) : v > alcada t := by
  simp only [admissivel, sempreAdmissivel, Bool.false_or, admValor_iff] at ha
  exact ha.1

/-- **Cliff at the alçada**: one cent above the alçada (with a sucumbência above half of it) the
appeal is admissible; at exactly the alçada it is not, for any sucumbência and even under doubt. -/
theorem cliff_alcada (t : Tribunal) (s : Nat) (d : Bool) (hs : 2 * s > alcada t) :
    admissivel t (alcada t + 1) s d .nenhum = true ∧
    admissivel t (alcada t) s d .nenhum = false := by
  constructor
  · simp [admissivel, sempreAdmissivel, admValor_iff]; omega
  · simp [admissivel, sempreAdmissivel, admValor]

/-- Second cliff, in the sucumbência: at exactly half the alçada the appeal is refused, one cent
more admits it (value above alçada, no doubt). -/
theorem cliff_sucumbencia (t : Tribunal) (v : Nat) (hv : v > alcada t) :
    admissivel t v (alcada t / 2) false .nenhum = false ∧
    admissivel t v (alcada t / 2 + 1) false .nenhum = true := by
  cases t <;> simp [admissivel, sempreAdmissivel, admValor, alcada] at * <;> omega

/-- The two conditions of 629 n.º 1 are independent: neither implies the other, even when the
sucumbência cannot exceed the value (sucumb ≤ valor). -/
theorem conditions_independent (t : Tribunal) :
    (∃ v s, s ≤ v ∧ v > alcada t ∧ ¬ 2 * s > alcada t) ∧
    (∃ v s, s ≤ v ∧ 2 * s > alcada t ∧ ¬ v > alcada t) := by
  refine ⟨⟨alcada t + 1, 0, by omega, by omega, by omega⟩,
          ⟨alcada t, alcada t, Nat.le_refl _, ?_, by omega⟩⟩
  cases t <;> simp [alcada]

/-- When the sucumbência itself exceeds the alçada and is at most the value, the value condition
is redundant: admissibility follows. -/
theorem sucumb_gt_alcada_suffices (t : Tribunal) (v s : Nat) (d : Bool) (f : Fundamento)
    (hsv : s ≤ v) (hs : s > alcada t) : admissivel t v s d f = true := by
  simp only [admissivel, Bool.or_eq_true, admValor_iff]
  exact Or.inr ⟨by omega, Or.inr (by omega)⟩

/-- **Two-tier consistency**: whenever the value test for an appeal from the Relação (revista)
is met, the value test for the appeal from the first instance (apelação) was met too, for the same
value and sucumbência. Requires 30 000 ≥ 5 000 and 15 000 ≥ 2 500. -/
theorem revista_valor_implies_apelacao_valor (v s : Nat) (d : Bool)
    (h : admValor .relacao v s d = true) : admValor .primeira v s d = true := by
  rw [admValor_iff] at *
  simp only [alcada] at *
  rcases h with ⟨h1, h2 | h2⟩
  · exact ⟨by omega, Or.inl h2⟩
  · exact ⟨by omega, Or.inr (by omega)⟩

/-- The 629 n.º 1 value condition coincides with the LOSJ art. 42 n.º 2 "regra" (both say "valor
superior à alçada"); the CPC adds only the sucumbência requirement. -/
theorem admValor_refines_hierarquia (t : Tribunal) (v s : Nat) (d : Bool) :
    admValor t v s d = true → hierarquiaRegra t v = true := by
  rw [admValor_iff]; intro h; simp [hierarquiaRegra]; exact h.1

/-- The 629 n.º 3 grounds are lost at the second level: an appeal on a lease (arrendamento) is
always admissible to the Relação but subject to the value test for the revista. -/
theorem arrendamento_one_level :
    admissivel .primeira 0 0 false .arrendamento = true ∧
    admissivel .relacao 2999999 2999999 false .arrendamento = false := by decide

/-- Per saltum appeal: cumulative conditions of 678 n.º 1.
Source: Lei 41/2013 [anexo] art. 678 n.º 1 a)–d) (vigor 1900-01-01) -/
def perSaltum (valor sucumb : Nat) (soDireito semInterlocutorias : Bool) : Bool :=
  decide (valor > alcadaR) && decide (2 * sucumb > alcadaR) && soDireito && semInterlocutorias

/-- 678 n.º 1 a)–b) are *exactly* the 629 n.º 1 value test for the Relação without doubt, i.e. the
per saltum is open precisely when the revista would have been value-admissible. -/
theorem perSaltum_valor_eq_revista (v s : Nat) :
    perSaltum v s true true = admValor .relacao v s false := by
  simp [perSaltum, admValor, alcadaR]

/-- And hence the per saltum value conditions imply the apelação value test. -/
theorem perSaltum_implies_apelacao (v s : Nat) (a b : Bool) (h : perSaltum v s a b = true) :
    admValor .primeira v s false = true := by
  apply revista_valor_implies_apelacao_valor
  simp only [perSaltum, Bool.and_eq_true, decide_eq_true_eq, alcadaR, alcada] at h
  simp [admValor, alcada]; omega

/-- Subordinate appeal: if the independent appeal is admissible, so is the subordinate one, even
with sucumbência ≤ half the alçada.
Source: Lei 41/2013 [anexo] art. 633 n.º 5 (vigor 1900-01-01) -/
def admSubordinado (t : Tribunal) (valor sucumbIndep sucumbSub : Nat) (d : Bool) : Bool :=
  admValor t valor sucumbSub d || admValor t valor sucumbIndep d

/-- When the independent appeal is admissible *on value*, 633 n.º 5 waives only the sucumbência
test: the subordinate appeal is admissible iff the value exceeds the alçada and *either* party's
sucumbência exceeds half the alçada. (This is close to the definition of `admSubordinado`; see
`subordinado_value_waived_by_ground` for an independent appeal resting on a 629 n.º 2 ground.) -/
theorem admSubordinado_iff (t : Tribunal) (v si ss : Nat) :
    admSubordinado t v si ss false = true ↔
      v > alcada t ∧ (2 * ss > alcada t ∨ 2 * si > alcada t) := by
  simp only [admSubordinado, Bool.or_eq_true, admValor_iff]
  constructor
  · rintro (⟨h1, h2 | h2⟩ | ⟨h1, h2 | h2⟩) <;> simp_all
  · rintro ⟨h1, h2 | h2⟩
    · exact Or.inl ⟨h1, Or.inr h2⟩
    · exact Or.inr ⟨h1, Or.inr h2⟩

/-- 633 n.º 5 with the independent appeal admissible on *any* ground (value test or a "sempre
admissível" ground `fIndep`). `admSubordinado` above is the special case where the independent appeal
rests on the value test. -/
def admSubordinadoF (t : Tribunal) (valor sucumbIndep sucumbSub : Nat) (d : Bool)
    (fIndep : Fundamento) : Bool :=
  admValor t valor sucumbSub d || admissivel t valor sucumbIndep d fIndep

theorem admSubordinadoF_nenhum (t : Tribunal) (v si ss : Nat) (d : Bool) :
    admSubordinadoF t v si ss d .nenhum = admSubordinado t v si ss d := by
  simp [admSubordinadoF, admSubordinado, admissivel, sempreAdmissivel]

/-- Read literally ("Se o recurso independente for admissível, o recurso subordinado também o
será"), 633 n.º 5 *does* waive the value test when the independent appeal rests on a 629 n.º 2
ground: value 0, sucumbência 0 for both, independent appeal on competência. So `admSubordinado_iff`
("the value test is never waived") holds only when the main appeal is value-based. -/
theorem subordinado_value_waived_by_ground :
    admValor .primeira 0 0 false = false ∧ admSubordinadoF .primeira 0 0 0 false .competencia = true := by
  decide

/-- Subordinate appeal with a tiny sucumbência (1 cent) is admitted when the main appeal is. -/
theorem subordinado_tiny :
    admValor .primeira 600000 1 false = false ∧ admSubordinado .primeira 600000 300000 1 false = true := by
  decide

/-- The value test under an arbitrary table of alçadas `alc` (LOSJ 44 n.º 3: admissibility "é
regulada pela lei em vigor ao tempo em que foi instaurada a ação", so older tables may apply).
Source: Lei 62/2013 [decreto] art. 44 n.º 3 (vigor 1900-01-01) -/
def admValorCom (alc : Tribunal → Nat) (t : Tribunal) (valor sucumb : Nat) (duvida : Bool) : Bool :=
  decide (valor > alc t) && (duvida || decide (2 * sucumb > alc t))

theorem admValorCom_current : admValorCom alcada = admValor := rfl

/-- Raising the alçadas can only remove appeals: under a higher table every admissible appeal was
admissible under the lower one. So an action filed before an increase of the alçadas keeps (at
least) the appeals it would have under the new table. -/
theorem admValorCom_antitone (alc alc' : Tribunal → Nat) (h : ∀ t, alc t ≤ alc' t)
    (t : Tribunal) (v s : Nat) (d : Bool) (ha : admValorCom alc' t v s d = true) :
    admValorCom alc t v s d = true := by
  have := h t
  cases d <;> simp [admValorCom] at * <;> omega

/-- Revista from the Relação (671): value test (or "sempre admissível"), blocked by the dupla
conforme of n.º 3 unless the revista excecional of 672 applies; interlocutory decisions on the
procedural relationship only in the cases of n.º 2.
Source: Lei 41/2013 [anexo] art. 671 n.ºs 1–3 (vigor 1900-01-01); art. 672 n.º 1 (vigor 1900-01-01) -/
def revistaAdmissivel (v s : Nat) (d : Bool) (f : Fundamento) (interlocutoria contradicaoSTJ
    duplaConforme excecional : Bool) : Bool :=
  if interlocutoria then sempreAdmissivel .relacao f || contradicaoSTJ
  else sempreAdmissivel .relacao f || (admValor .relacao v s d && (!duplaConforme || excecional))

/-- The dupla conforme never blocks a "sempre admissível" ground (671 n.º 3 "Sem prejuízo dos casos
em que o recurso é sempre admissível"). -/
theorem dupla_conforme_not_sempre (v s : Nat) (d : Bool) (f : Fundamento) (i c e : Bool)
    (h : sempreAdmissivel .relacao f = true) : revistaAdmissivel v s d f i c true e = true := by
  cases i <;> simp [revistaAdmissivel, h]

/-- Outside interlocutory decisions, every admissible revista either passes the 629 n.º 1 value
test for the Relação or rests on a "sempre admissível" ground: the revista excecional (672) does not
dispense with the value test. -/
theorem revista_requires_valor (v s : Nat) (d : Bool) (f : Fundamento) (c dc e : Bool)
    (h : revistaAdmissivel v s d f false c dc e = true) :
    sempreAdmissivel .relacao f = true ∨ admValor .relacao v s d = true := by
  simp only [revistaAdmissivel, Bool.false_eq_true, ↓reduceIte, Bool.or_eq_true,
    Bool.and_eq_true] at h
  rcases h with h | ⟨h, _⟩
  · exact Or.inl h
  · exact Or.inr h

/-- 629 n.º 3 grounds (lease, cautelar value, indeferimento liminar) do not reach the STJ: with
those grounds the revista is subject to the value test like any other. -/
theorem n3_grounds_not_revista (v s : Nat) (d : Bool) (c dc e : Bool) :
    revistaAdmissivel v s d .arrendamento false c dc e =
    revistaAdmissivel v s d .nenhum false c dc e := by
  simp [revistaAdmissivel, sempreAdmissivel]

/-! ## 3. Valor da causa (CPC arts. 296–310) -/

/-- Cumulated claims: the value is the sum; alternative claims: the larger; subsidiary claims: the
first one.
Source: Lei 41/2013 [anexo] art. 297 n.ºs 2–3 (vigor 1900-01-01) -/
def valorCumulados (ps : List Nat) : Nat := ps.foldr (· + ·) 0

/-- Source: Lei 41/2013 [anexo] art. 297 n.º 3 (vigor 1900-01-01) "no caso de pedidos alternativos,
atende-se unicamente ao pedido de maior valor" -/
def valorAlternativos (ps : List Nat) : Nat := ps.foldr max 0

/-- Source: Lei 41/2013 [anexo] art. 297 n.º 3 (vigor 1900-01-01) "no caso de pedidos subsidiários,
ao pedido formulado em primeiro lugar" -/
def valorSubsidiarios : List Nat → Nat
  | [] => 0
  | p :: _ => p

/-- Accessory interest: only interest already due counts.
Source: Lei 41/2013 [anexo] art. 297 n.º 2 (vigor 1900-01-01) -/
def valorComJuros (principal jurosVencidos _jurosVincendos : Nat) : Nat := principal + jurosVencidos

theorem alternativos_le_cumulados (ps : List Nat) : valorAlternativos ps ≤ valorCumulados ps := by
  induction ps with
  | nil => simp [valorAlternativos, valorCumulados]
  | cons p ps ih => simp only [valorAlternativos, valorCumulados, List.foldr] at *; omega

theorem subsidiarios_le_alternativos (ps : List Nat) :
    valorSubsidiarios ps ≤ valorAlternativos ps := by
  cases ps with
  | nil => simp [valorSubsidiarios, valorAlternativos]
  | cons p ps => simp only [valorSubsidiarios, valorAlternativos, List.foldr]; omega

/-- Cumulation is monotone for admissibility: adding claims can only make an appeal value-
admissible (never inadmissible). -/
theorem cumulacao_mono (t : Tribunal) (p : Nat) (ps : List Nat) (s : Nat) (d : Bool)
    (h : admValor t (valorCumulados ps) s d = true) :
    admValor t (valorCumulados (p :: ps)) s d = true := by
  rw [admValor_iff] at *
  simp only [valorCumulados, List.foldr] at *
  exact ⟨by omega, h.2⟩

/-- **Splitting finding**: two claims of 5 000 € each are separately unappealable but cumulated
(297 n.º 2) give a cause above the first-instance alçada. -/
theorem cumulacao_crosses_alcada :
    admValor .primeira 500000 500000 false = false ∧
    admValor .primeira (valorCumulados [500000, 500000]) 500000 false = true := by decide

/-- Periodic prestações: one year's value × 20, or × the number of years the decision covers if
lower; if the number of years cannot be determined, "o valor é o da alçada da Relação e mais
(euro) 0,01". Not applicable to "ações de alimentos ou contribuição para despesas domésticas"
(excluded by the text; the caller must not use it for those).
Source: Lei 41/2013 [anexo] art. 300 n.º 2 (vigor 1900-01-01) -/
def valorPeriodico (anual : Nat) : Option Nat → Nat
  | some anos => anual * min 20 anos
  | none => alcadaR + 1

/-- Actions on the state of persons / immaterial interests (and family home, lease constitution).
Source: Lei 41/2013 [anexo] art. 303 n.ºs 1–2 (vigor 1900-01-01) -/
def valorEstadoPessoas : Nat := alcadaR + 1

/-- Diffuse interests: the alleged damage, capped at twice the Relação's alçada.
Source: Lei 41/2013 [anexo] art. 303 n.º 3 (vigor 1900-01-01) -/
def valorDifusos (dano : Nat) : Nat := min dano (2 * alcadaR)

/-- Alimentos provisórios / reparação provisória: monthly amount × 12.
Source: Lei 41/2013 [anexo] art. 304 n.º 3 a) (vigor 1900-01-01) -/
def valorAlimentosProvisorios (mensal : Nat) : Nat := 12 * mensal

/-- Reconvenção / intervenção: the counterclaim is added only when the claims are distinct.
Source: Lei 41/2013 [anexo] art. 299 n.º 2 (vigor 1900-01-01) -/
def valorComReconvencao (autor reu : Nat) (distintos : Bool) : Nat :=
  if distintos then autor + reu else autor

theorem periodico_le_20x (a n : Nat) : valorPeriodico a (some n) ≤ 20 * a := by
  simp only [valorPeriodico]
  have := Nat.mul_le_mul_left a (Nat.min_le_left 20 n)
  rw [Nat.mul_comm 20 a]; exact this

theorem periodico_mono_anos (a n n' : Nat) (h : n ≤ n') :
    valorPeriodico a (some n) ≤ valorPeriodico a (some n') := by
  simp only [valorPeriodico]
  apply Nat.mul_le_mul_left; omega

theorem periodico_saturates (a n : Nat) (h : 20 ≤ n) : valorPeriodico a (some n) = 20 * a := by
  simp only [valorPeriodico]; rw [Nat.min_eq_left h, Nat.mul_comm]

/-- **Indeterminacy is not a neutral default**: with an annual amount above 1 500,00 € the
undetermined-duration value (30 000,01 €) is *below* the value for a known duration of 20 years;
below that it is *above*. Knowing the duration can raise or lower the value. -/
theorem periodico_unknown_vs_known (a : Nat) :
    (valorPeriodico a none < valorPeriodico a (some 20) ↔ a > 150000) := by
  simp [valorPeriodico, alcada]; omega

/-- The undetermined-duration value, the state-of-persons value, and any diffuse-interest value
with damage above 30 000 € all exceed **both** alçadas: such causes are value-appealable up to the
STJ (subject to sucumbência or doubt). -/
theorem estado_pessoas_exceeds_alcadas :
    valorEstadoPessoas > alcadaR ∧ valorEstadoPessoas > alcada1 ∧
    valorPeriodico 0 none > alcadaR := by decide

/-- ... and under doubt about the sucumbência (629 n.º 1 in fine) revista is always value-
admissible in such causes. -/
theorem estado_pessoas_revista_duvida (s : Nat) :
    admValor .relacao valorEstadoPessoas s true = true := by
  simp [admValor, valorEstadoPessoas, alcada]

/-- Provisional maintenance (304 n.º 3 a)) is above the first-instance alçada iff the monthly
amount is at least 416,67 €; above the Relação alçada iff at least 2 500,01 €. (Value condition
only: sucumbência is separate, and 370 n.º 2 bars the revista anyway — `alimentos_provisorios_no_revista`.) -/
theorem alimentos_provisorios_thresholds (m : Nat) :
    (valorAlimentosProvisorios m > alcada1 ↔ m ≥ 41667) ∧
    (valorAlimentosProvisorios m > alcadaR ↔ m ≥ 250001) := by
  simp only [valorAlimentosProvisorios, alcada1, alcadaR, alcada]; omega

/-- No revista in procedimentos cautelares except on a "sempre admissível" ground.
Source: Lei 41/2013 [anexo] art. 370 n.º 2 (vigor 1900-01-01) -/
def revistaCautelarAdmissivel (f : Fundamento) : Bool := sempreAdmissivel .relacao f

/-- **The 304 n.º 3 a) value does not open the STJ**: provisional maintenance of 2 500,01 €/month
gives a value above the Relação's alçada (and the revista value test passes), yet by 370 n.º 2 there
is no revista without a 629 n.º 2 ground. The second threshold of `alimentos_provisorios_thresholds`
is therefore inert for appeals. -/
theorem alimentos_provisorios_no_revista :
    admValor .relacao (valorAlimentosProvisorios 250001) (valorAlimentosProvisorios 250001) false = true ∧
    revistaCautelarAdmissivel .nenhum = false := by decide

/-- A periodic prestação with known duration ≥ 20 years is value-appealable to the STJ iff the
annual amount exceeds 1 500 €. -/
theorem periodico_revista_threshold (a n : Nat) (h : 20 ≤ n) :
    valorPeriodico a (some n) > alcadaR ↔ a > 150000 := by
  rw [periodico_saturates a n h]; simp [alcadaR, alcada]; omega

theorem difusos_le_cap (d : Nat) : valorDifusos d ≤ 6000000 := by
  simp [valorDifusos, alcada]; omega

theorem difusos_mono (d d' : Nat) (h : d ≤ d') : valorDifusos d ≤ valorDifusos d' := by
  simp [valorDifusos]; omega

theorem reconvencao_ge (a r : Nat) (b : Bool) : a ≤ valorComReconvencao a r b := by
  cases b <;> simp [valorComReconvencao]

/-! ## 4. Value-tiered procedural regimes -/

/-- Witness limit for the plaintiff (and single-contestation defendant): 10, halved in actions of
value not above the first-instance alçada.
Source: Lei 41/2013 [anexo] art. 511 n.º 1 (vigor 1900-01-01) -/
def limiteTestemunhas (valor : Nat) : Nat := if valor ≤ alcada1 then 5 else 10

/-- Oral pleadings: 60 / 30 minutes; halved in actions ≤ first-instance alçada.
Source: Lei 41/2013 [anexo] art. 604 n.º 5 (vigor 2013-09-01) -/
def minutosAlegacoes (valor : Nat) : Nat × Nat :=
  if valor ≤ alcada1 then (30, 15) else (60, 30)

/-- Simplified post-pleading terms in actions ≤ half the Relação alçada.
Source: Lei 41/2013 [anexo] art. 597 (vigor 1900-01-01) -/
def regime597 (valor : Nat) : Bool := decide (2 * valor ≤ alcadaR)

/-- Single expert in actions ≤ half the Relação alçada.
Source: Lei 41/2013 [anexo] art. 468 n.º 5 (vigor 1900-01-01) -/
def periciaSingularObrigatoria (valor : Nat) : Bool := decide (2 * valor ≤ alcadaR)

/-- Summary enforcement for extrajudicial titles of due pecuniary obligations up to twice the
first-instance alçada (other heads of 550 n.º 2 a)–c) and the exclusions of n.º 3 are flags).
Source: Lei 41/2013 [anexo] art. 550 n.º 2 d), n.º 3 (vigor 1900-01-01) -/
def execSumaria (valor : Nat) (outraAlinea excluida : Bool) : Bool :=
  !excluida && (outraAlinea || decide (valor ≤ 2 * alcada1))

/-- Months of protection for the debtor's permanent home in enforcement.
Source: Lei 41/2013 [anexo] art. 751 n.º 4 (vigor 2020-01-01) -/
def mesesProtecaoHabitacao (valor : Nat) : Nat := if valor ≤ 2 * alcada1 then 30 else 12

/-- Oficial de justiça instead of agente de execução: natural persons, non-commercial credit,
≤ twice the first-instance alçada (e)); labour credit ≤ Relação alçada (f)).
Source: Lei 41/2013 [anexo] art. 722 n.º 1 e)–f) (vigor 1900-01-01) -/
def oficialJustica (valor : Nat) (singularNaoComercial laboral : Bool) : Bool :=
  (singularNaoComercial && decide (valor ≤ 2 * alcada1)) || (laboral && decide (valor ≤ alcadaR))

/-- Mandatory representation in enforcement: 0 = none required, 1 = advogado, advogado estagiário
or solicitador, 2 = advogado.
Source: Lei 41/2013 [anexo] art. 58 n.ºs 1, 3 (vigor 1900-01-01) -/
def patrocinioExecucao (valor : Nat) (procDeclarativo : Bool) : Nat :=
  if valor > alcadaR then 2
  else if valor > alcada1 then (if procDeclarativo then 2 else 1)
  else 0

/-- Competence of the juízos centrais cíveis: common declarative actions above 50 000 €.
Source: Lei 62/2013 [decreto] art. 117 n.º 1 a) (vigor 2017-01-01) -/
def juizoCentral (valor : Nat) : Bool := decide (valor > 5000000)

/-- Two readings of CPC art. 40 n.º 1 a) "causas ... em que seja admissível recurso ordinário":
(A) abstractly, by the value of the cause; (B) concretely, with the 629 n.º 1 sucumbência test.
Source: Lei 41/2013 [anexo] art. 40 n.º 1 a) (vigor 1900-01-01) -/
def advogadoObrigatorioA (valor : Nat) : Bool := decide (valor > alcada1)
def advogadoObrigatorioB (valor sucumb : Nat) : Bool := admValor .primeira valor sucumb false

/-- Reading B is not a function of what is known when the action is filed: the same value gives
different answers depending on the (future) sucumbência. Reading A is. Hence only A is
operable at filing time. -/
theorem advogado_readingB_not_ex_ante :
    ∃ v s s', advogadoObrigatorioB v s ≠ advogadoObrigatorioB v s' := ⟨600000, 0, 600000, by decide⟩

/-- Reading B implies reading A (B is the stricter rule). -/
theorem advogado_B_implies_A (v s : Nat) (h : advogadoObrigatorioB v s = true) :
    advogadoObrigatorioA v = true := by
  simp [advogadoObrigatorioB, admValor, advogadoObrigatorioA, alcada1, alcada] at *; omega

/-- **Aligned breakpoints**: the witness-halving threshold (511) and the oral-pleading halving
(604 n.º 5) coincide exactly with the first-instance appeal threshold: an action has 5 witnesses
iff no ordinary appeal on value is possible. -/
theorem testemunhas_iff_inapelavel (v : Nat) :
    limiteTestemunhas v = 5 ↔ ∀ s d, admValor .primeira v s d = false := by
  simp only [limiteTestemunhas, alcada1, alcada]
  constructor
  · intro h s d
    by_cases hv : v ≤ 500000
    · simp [admValor, alcada]; omega
    · simp [hv] at h
  · intro h; have := h v true
    simp [admValor, alcada] at this; simp [this]

theorem alegacoes_iff_testemunhas (v : Nat) :
    minutosAlegacoes v = (30, 15) ↔ limiteTestemunhas v = 5 := by
  simp only [minutosAlegacoes, limiteTestemunhas]; split <;> simp

/-- 597 and 468 n.º 5 use the same breakpoint (15 000 €). -/
theorem regime597_eq_pericia (v : Nat) : regime597 v = periciaSingularObrigatoria v := rfl

/-- The 597 simplified regime never applies to a cause of state of persons or of undetermined
periodic duration (30 000,01 €), nor to causes appealable to the STJ on value. -/
theorem regime597_not_revistavel (v s : Nat) (d : Bool) (h : admValor .relacao v s d = true) :
    regime597 v = false := by
  simp [admValor, regime597, alcada] at *; omega

theorem regime597_not_fiction :
    regime597 valorEstadoPessoas = false ∧ regime597 (valorPeriodico 0 none) = false := by decide

/-- **Cliff in home protection** (751 n.º 4): one cent above 10 000 € the protection period of the
debtor's permanent home drops from 30 to 12 months. -/
theorem habitacao_cliff : mesesProtecaoHabitacao 1000000 = 30 ∧ mesesProtecaoHabitacao 1000001 = 12 := by
  decide

/-- 751 n.º 4 and 550 n.º 2 d) share the 10 000 € breakpoint: protection is 30 months exactly in
the value band where the extrajudicial pecuniary execution is summary. -/
theorem habitacao_iff_sumaria (v : Nat) :
    mesesProtecaoHabitacao v = 30 ↔ execSumaria v false false = true := by
  simp only [mesesProtecaoHabitacao, execSumaria]; split <;> simp_all

/-- 58: above the first-instance alçada some professional representation is always required, and
never below. -/
theorem patrocinio_iff (v : Nat) (pd : Bool) : patrocinioExecucao v pd > 0 ↔ v > alcada1 := by
  simp only [patrocinioExecucao]
  split
  · simp [alcada] at *; omega
  · split
    · split <;> simp_all
    · simp_all

theorem patrocinio_mono (v v' : Nat) (pd : Bool) (h : v ≤ v') :
    patrocinioExecucao v pd ≤ patrocinioExecucao v' pd := by
  simp only [patrocinioExecucao, alcada]
  repeat (first | split | omega)

/-- **LOSJ 117 vs CPC 300/303**: causes valued by the "alçada da Relação + 0,01 €" fiction never
reach the juízos centrais cíveis by value, whereas diffuse-interest causes can (cap 60 000 €). -/
theorem fiction_never_central :
    juizoCentral valorEstadoPessoas = false ∧ juizoCentral (valorPeriodico 0 none) = false ∧
    juizoCentral (valorDifusos 10000000) = true := by decide

/-- The value bands. The regime vector of every value-dependent rule above is determined by the
band; the bands' boundaries are 5 000, 10 000, 15 000, 30 000, 50 000 €. -/
def banda (v : Nat) : Nat :=
  if v ≤ 500000 then 0 else if v ≤ 1000000 then 1 else if v ≤ 1500000 then 2
  else if v ≤ 3000000 then 3 else if v ≤ 5000000 then 4 else 5

/-- The tuple of all value-tiered regimes (witnesses, 597, summary execution, home-protection
months, 722 e), 722 f), 58 representation without declarative procedure, central court, appeal
to Relação and to STJ on value with doubt). -/
def regimes (v : Nat) : Nat × Bool × Bool × Nat × Bool × Bool × Nat × Bool × Bool × Bool :=
  (limiteTestemunhas v, regime597 v, execSumaria v false false, mesesProtecaoHabitacao v,
   oficialJustica v true false, oficialJustica v false true, patrocinioExecucao v false,
   juizoCentral v, admValor .primeira v 0 true, admValor .relacao v 0 true)

/-- The regime vector of each band (read off the statutes). -/
def tabela : Nat → Nat × Bool × Bool × Nat × Bool × Bool × Nat × Bool × Bool × Bool
  | 0 => (5, true, true, 30, true, true, 0, false, false, false)
  | 1 => (10, true, true, 30, true, true, 1, false, true, false)
  | 2 => (10, true, false, 12, false, true, 1, false, true, false)
  | 3 => (10, false, false, 12, false, true, 1, false, true, false)
  | 4 => (10, false, false, 12, false, false, 2, false, true, true)
  | _ => (10, false, false, 12, false, false, 2, true, true, true)

/-- The case of `regimes_eq_tabela` above 30 000 €. -/
theorem regimes_eq_tabela_high (v : Nat) (a1 : 3000000 < v) : regimes v = tabela (banda v) := by
  simp only [regimes, banda, limiteTestemunhas, regime597, execSumaria, mesesProtecaoHabitacao,
    oficialJustica, patrocinioExecucao, juizoCentral, admValor, alcada1, alcadaR, alcada]
  have h0 : ¬ v ≤ 500000 := by omega
  have h1 : ¬ v ≤ 1000000 := by omega
  have h2 : ¬ v ≤ 1500000 := by omega
  have h3 : ¬ v ≤ 3000000 := by omega
  have a4 : ¬ 2 * v ≤ 3000000 := by omega
  by_cases h4 : v ≤ 5000000
  · have a3 : ¬ 5000000 < v := by omega
    simp [h0, h1, h2, h3, h4, a1, a3, a4, tabela]
    omega
  · have a3 : 5000000 < v := by omega
    simp [h0, h1, h2, h3, h4, a1, a3, a4, tabela]
    omega

/-- **No hidden breakpoints**: the whole regime vector is the band's row of `tabela`. -/
theorem regimes_eq_tabela (v : Nat) : regimes v = tabela (banda v) := by
  by_cases hv : 3000000 < v
  · exact regimes_eq_tabela_high v hv
  simp only [regimes, banda, limiteTestemunhas, regime597, execSumaria, mesesProtecaoHabitacao,
    oficialJustica, patrocinioExecucao, juizoCentral, admValor, alcada1, alcadaR, alcada]
  by_cases h0 : v ≤ 500000
  · have a2 : ¬ 500000 < v := by omega
    have a3 : ¬ 5000000 < v := by omega
    have a4 : 2 * v ≤ 3000000 := by omega
    have a5 : v ≤ 1000000 := by omega
    have a6 : v ≤ 3000000 := by omega
    simp [h0, hv, a2, a3, a4, a5, a6, tabela]
  by_cases h1 : v ≤ 1000000
  · have a2 : 500000 < v := by omega
    have a3 : ¬ 5000000 < v := by omega
    have a4 : 2 * v ≤ 3000000 := by omega
    have a6 : v ≤ 3000000 := by omega
    simp [h0, h1, hv, a2, a3, a4, a6, tabela]
  by_cases h2 : v ≤ 1500000
  · have a2 : 500000 < v := by omega
    have a3 : ¬ 5000000 < v := by omega
    have a4 : 2 * v ≤ 3000000 := by omega
    have a6 : v ≤ 3000000 := by omega
    simp [h0, h1, h2, hv, a2, a3, a4, a6, tabela]
  have h3 : v ≤ 3000000 := by omega
  have a2 : 500000 < v := by omega
  have a3 : ¬ 5000000 < v := by omega
  have a4 : ¬ 2 * v ≤ 3000000 := by omega
  simp [h0, h1, h2, h3, hv, a2, a3, a4, tabela]

theorem regimes_by_banda (v w : Nat) (h : banda v = banda w) : regimes v = regimes w := by
  rw [regimes_eq_tabela, regimes_eq_tabela, h]

/-- **Every band boundary is a real cliff**: the regime vector changes at each of the five
breakpoints (one cent apart). -/
theorem every_boundary_is_cliff :
    regimes 500000 ≠ regimes 500001 ∧ regimes 1000000 ≠ regimes 1000001 ∧
    regimes 1500000 ≠ regimes 1500001 ∧ regimes 3000000 ≠ regimes 3000001 ∧
    regimes 5000000 ≠ regimes 5000001 := by
  simp only [regimes_eq_tabela]; simp [banda, tabela]

/-! ## 5. Fines for late acts and for unpaid court fees (CPC 139 n.ºs 5–6, 570, 642, 858, 866)

Money: `t` = taxa de justiça in cents, `u` = the unidade de conta (UC) in cents (a parameter; it is
fixed outside the CPC). The 139 fines are exact, in units of **1/80 cent** (the smallest unit in
which 10 %, 25 %, 40 %, ½ UC and the 25 % penalty of n.º 6 are all integral): 10 % of `t` is
`8 * t`, ½ UC is `40 * u`. (Using the project's 10⁻⁵-cent unit makes `omega` time out on the
large coefficients; the two units differ by the constant factor 1250.) -/

/-- 1.º dia: 10 % da taxa de justiça, máximo 1/2 UC.
Source: Lei 41/2013 [anexo] art. 139 n.º 5 a) (vigor 1900-01-01) -/
def multaDia1 (t u : Nat) : Nat := min (8 * t) (40 * u)
/-- 2.º dia: 25 %, máximo 3 UC.
Source: Lei 41/2013 [anexo] art. 139 n.º 5 b) (vigor 1900-01-01) -/
def multaDia2 (t u : Nat) : Nat := min (20 * t) (240 * u)
/-- 3.º dia: 40 %, máximo 7 UC.
Source: Lei 41/2013 [anexo] art. 139 n.º 5 c) (vigor 1900-01-01) -/
def multaDia3 (t u : Nat) : Nat := min (32 * t) (560 * u)

/-- The 139 n.º 5 schedule by business day after the end of the deadline (`none` = the act can no
longer be practised without justo impedimento, n.º 3–4).
Source: Lei 41/2013 [anexo] art. 139 n.ºs 3–5 (vigor 1900-01-01) -/
def multa139 (dia t u : Nat) : Option Nat :=
  match dia with
  | 0 => some 0
  | 1 => some (multaDia1 t u)
  | 2 => some (multaDia2 t u)
  | 3 => some (multaDia3 t u)
  | _ => none

/-- Late payment by a lawyer: fine plus a 25 % penalty.
Source: Lei 41/2013 [anexo] art. 139 n.º 6 (vigor 1900-01-01) -/
def comPenalizacao (m : Nat) : Nat := m + m / 4

theorem multa139_window (d t u : Nat) : (multa139 d t u).isSome ↔ d ≤ 3 := by
  match d with
  | 0 | 1 | 2 | 3 => simp [multa139]
  | n + 4 => simp [multa139]

/-- Monotone in the day. -/
theorem multa_mono_dia (t u : Nat) :
    multaDia1 t u ≤ multaDia2 t u ∧ multaDia2 t u ≤ multaDia3 t u := by
  simp only [multaDia1, multaDia2, multaDia3]; omega

/-- Monotone in the taxa de justiça. -/
theorem multa_mono_taxa (t t' u : Nat) (h : t ≤ t') :
    multaDia1 t u ≤ multaDia1 t' u ∧ multaDia2 t u ≤ multaDia2 t' u ∧
    multaDia3 t u ≤ multaDia3 t' u := by
  simp only [multaDia1, multaDia2, multaDia3]; omega

/-- Where each cap starts to bind: 5 UC, 12 UC and 17,5 UC of taxa de justiça respectively. -/
theorem multa_caps_bind (t u : Nat) :
    (multaDia1 t u = 40 * u ↔ t ≥ 5 * u) ∧
    (multaDia2 t u = 240 * u ↔ t ≥ 12 * u) ∧
    (multaDia3 t u = 560 * u ↔ 2 * t ≥ 35 * u) := by
  simp only [multaDia1, multaDia2, multaDia3]
  refine ⟨?_, ?_, ?_⟩
  · constructor <;> intro h <;> omega
  · constructor <;> intro h <;> omega
  · constructor <;> intro h <;> omega

/-- The fine never exceeds 40 % of the taxa nor 7 UC. -/
theorem multa_bounds (d t u m : Nat) (h : multa139 d t u = some m) :
    m ≤ 32 * t ∧ m ≤ 560 * u := by
  match d with
  | 0 => simp [multa139] at h; omega
  | 1 => simp [multa139, multaDia1] at h; omega
  | 2 => simp [multa139, multaDia2] at h; omega
  | 3 => simp [multa139, multaDia3] at h; omega
  | n + 4 => simp [multa139] at h

/-- All fines are multiples of 4 (in 1/80 cent), so the 25 % penalty of n.º 6 is exact. -/
theorem penalizacao_exact (t u : Nat) :
    4 * comPenalizacao (multaDia1 t u) = 5 * multaDia1 t u ∧
    4 * comPenalizacao (multaDia2 t u) = 5 * multaDia2 t u ∧
    4 * comPenalizacao (multaDia3 t u) = 5 * multaDia3 t u := by
  simp only [comPenalizacao, multaDia1, multaDia2, multaDia3]; omega

/-- **Incentive consistency of n.ºs 5–6**: acting on day *d* and paying the fine late (with the
25 % penalty) is still strictly cheaper than acting on day *d+1* and paying at once, for every
positive taxa and UC. (Uncapped: 12,5 % < 25 %, 31,25 % < 40 %; capped: 0,625 UC < 1,25 UC,
3,75 UC < 4,8 UC.) -/
theorem penalizado_lt_dia_seguinte (t u : Nat) (ht : 0 < t) (hu : 0 < u) :
    comPenalizacao (multaDia1 t u) < multaDia2 t u ∧
    comPenalizacao (multaDia2 t u) < multaDia3 t u := by
  simp only [comPenalizacao, multaDia1, multaDia2, multaDia3]; omega

/-- Fine for the unpaid taxa de justiça: same amount as the taxa, at least 1 UC and at most
5 UC (two readings of the clamp: floor-then-cap and cap-then-floor).
Source: Lei 41/2013 [anexo] art. 570 n.º 3 (vigor 2019-09-16); art. 642 n.º 1 (vigor 2019-09-16) -/
def multa570A (t u : Nat) : Nat := min (max t u) (5 * u)
def multa570B (t u : Nat) : Nat := max (min t (5 * u)) u

/-- Second-round fine (570 n.º 5): equal to the initial taxa, at least 5 UC and at most 15 UC.
Source: Lei 41/2013 [anexo] art. 570 n.º 5 (vigor 2019-09-16) -/
def multa570n5 (t u : Nat) : Nat := min (max t (5 * u)) (15 * u)

theorem multa570_readings_agree (t u : Nat) : multa570A t u = multa570B t u := by
  simp only [multa570A, multa570B]; omega

/-- The escalation of 570 n.º 5 is never cheaper than n.º 3. -/
theorem multa570_escalates (t u : Nat) : multa570A t u ≤ multa570n5 t u := by
  simp only [multa570A, multa570n5]; omega

/-- **Cross-provision comparison**: filing the contestação on the 3rd business day late (139 n.º 5 c))
costs more than failing to prove payment of the taxa (570 n.º 3) exactly when the taxa exceeds
12,5 UC. Below that, not paying the taxa on time is the more expensive default. -/
theorem multa139_vs_570 (t u : Nat) (hu : 0 < u) :
    multaDia3 t u > 80 * multa570A t u ↔ 2 * t > 25 * u := by
  simp only [multaDia3, multa570A]; omega

/-- Fine on the exequente (858 / 866): 10 % of the value of the enforcement, at least 10 UC, at most
twice the maximum taxa de justiça `M`. Values ×10 to stay integral; two readings of the frame.
Source: Lei 41/2013 [anexo] art. 858 (vigor 1900-01-01); art. 866 (vigor 1900-01-01) -/
def multaExequente10A (v u M : Nat) : Nat := max (min v (20 * M)) (100 * u)  -- floor prevails
def multaExequente10B (v u M : Nat) : Nat := min (max v (100 * u)) (20 * M)  -- cap prevails

/-- **Frame coherence**: the two readings of "não inferior a 10 UC, nem superior ao dobro do máximo
da taxa de justiça" agree for every value of the enforcement iff 10 UC ≤ 2 × max taxa; otherwise
the frame is empty and the text is contradictory. -/
theorem multaExequente_coherent_iff (u M : Nat) :
    (∀ v, multaExequente10A v u M = multaExequente10B v u M) ↔ 100 * u ≤ 20 * M := by
  constructor
  · intro h; have := h 0; simp only [multaExequente10A, multaExequente10B] at this; omega
  · intro h v; simp only [multaExequente10A, multaExequente10B]; omega

theorem multaExequente_mono (v v' u M : Nat) (h : v ≤ v') :
    multaExequente10A v u M ≤ multaExequente10A v' u M ∧
    multaExequente10B v u M ≤ multaExequente10B v' u M := by
  simp only [multaExequente10A, multaExequente10B]; omega

/-! ## 6. Deadlines: lengths (CPC 141, 142, 149, 156, 245, 569, 585–586, 638, 671, 678, 689) -/

/-- Default deadline for parties' acts and answers.
Source: Lei 41/2013 [anexo] art. 149 n.º 1 (vigor 1900-01-01) -/
def prazoSupletivo : Nat := 10

/-- Default deadline for judicial orders; urgent / mere-expediente orders: 2 days.
Source: Lei 41/2013 [anexo] art. 156 n.ºs 1, 3 (vigor 1900-01-01) -/
def prazoDespacho (urgenteOuExpediente : Bool) : Nat := if urgenteOuExpediente then 2 else 10

/-- Where the defendant was served, for the dilação of art. 245. -/
inductive LocalCitacao
  | comarca        -- within the comarca where the action is pending
  | foraComarca    -- 245 n.º 1 b)
  | regioes        -- 245 n.º 2: Regiões Autónomas ↔ continent / other island
  | estrangeiro    -- 245 n.º 3: abroad, edital, 229 n.º 5, 246 n.º 11
  deriving DecidableEq, Repr

/-- Dilação; the 5 days of n.º 1 a) (service on a person other than the defendant) accumulate with
those of b), n.º 2 and n.º 3 (n.º 5).
Source: Lei 41/2013 [anexo] art. 245 n.ºs 1, 2, 3, 5 (vigor 2024-11-10) -/
def dilacao (pessoaDiversa : Bool) (l : LocalCitacao) : Nat :=
  (if pessoaDiversa then 5 else 0) +
  match l with
  | .comarca => 0 | .foraComarca => 5 | .regioes => 15 | .estrangeiro => 30

/-- Contestação: 30 days from service, running from the end of the dilação; by art. 142 the
dilatory and the peremptory periods are counted as one.
Source: Lei 41/2013 [anexo] art. 569 n.º 1 (vigor 1900-01-01); art. 142 (vigor 1900-01-01) -/
def prazoContestacao (pd : Bool) (l : LocalCitacao) : Nat := dilacao pd l + 30

/-- Extension of the contestação deadline: at most 30 days.
Source: Lei 41/2013 [anexo] art. 569 n.ºs 4–5 (vigor 1900-01-01) -/
def maxProrrogacao569 : Nat := 30

/-- Réplica: 30 days. Source: Lei 41/2013 [anexo] art. 585 (vigor 1900-01-01) -/
def prazoReplica : Nat := 30

/-- Extension of the réplica: 569 n.ºs 4–6 apply, "não podendo a prorrogação ir além do prazo
previsto para a sua apresentação". Source: Lei 41/2013 [anexo] art. 586 (vigor 1900-01-01) -/
def maxProrrogacaoReplica : Nat := min maxProrrogacao569 prazoReplica

/-- Agreed extension: once, by an equal period.
Source: Lei 41/2013 [anexo] art. 141 n.º 2 (vigor 1900-01-01) -/
def prazoProrrogadoAcordo (n : Nat) : Nat := n + n

/-- Appeal: 30 days, 15 in urgent proceedings and in the cases of 644 n.º 2 and 677; +10 days
when the appeal concerns recorded evidence. The respondent has an identical period (n.º 5).
Source: Lei 41/2013 [anexo] art. 638 n.ºs 1, 5, 7 (vigor 1900-01-01) -/
def prazoRecurso (reduzido gravada : Bool) : Nat :=
  (if reduzido then 15 else 30) + (if gravada then 10 else 0)

/-- Other appeal-related periods. Source: Lei 41/2013 [anexo] art. 671 n.º 4, 678 n.º 2, 689 n.º 1
(vigor 1900-01-01) -/
def prazoRecursoUnico671 : Nat := 15
def prazoRespostaPerSaltum : Nat := 10
def prazoUniformizacao : Nat := 30

/-- The contestação period ranges over 30..65 days, the maximum being service on a third person
abroad / by edict (5 + 30 + 30). -/
theorem contestacao_range (pd : Bool) (l : LocalCitacao) :
    30 ≤ prazoContestacao pd l ∧ prazoContestacao pd l ≤ 65 := by
  cases pd <;> cases l <;> decide

theorem contestacao_values :
    (List.map (fun x : Bool × LocalCitacao => prazoContestacao x.1 x.2)
      [(false, .comarca), (false, .foraComarca), (false, .regioes), (false, .estrangeiro),
       (true, .comarca), (true, .foraComarca), (true, .regioes), (true, .estrangeiro)])
      = [30, 35, 45, 60, 35, 40, 50, 65] := by decide

/-- With the maximum judicial extension, the defence period can reach 95 days. -/
theorem contestacao_max_with_extension :
    prazoContestacao true .estrangeiro + maxProrrogacao569 = 95 := by decide

/-- **Redundancy (586 in fine)**: the réplica-specific limit "não podendo a prorrogação ir além do
prazo previsto para a sua apresentação" adds nothing: the 569 n.ºs 4–5 cap it imports is 30 days,
equal to the réplica period of art. 585. -/
theorem replica_limit_redundant : maxProrrogacaoReplica = maxProrrogacao569 := by decide

/-- The appeal periods take exactly the values 15, 25, 30, 40, and the reduced period with
recorded evidence (25) is still shorter than the ordinary one without it (30). -/
theorem recurso_values :
    prazoRecurso true false = 15 ∧ prazoRecurso true true = 25 ∧
    prazoRecurso false false = 30 ∧ prazoRecurso false true = 40 := by decide

theorem recurso_reduzido_lt (g g' : Bool) : prazoRecurso true g < prazoRecurso false g' := by
  cases g <;> cases g' <;> decide

/-- Agreed extension at most doubles any period, and two agreements are not allowed ("por uma
vez"), so 141 n.º 2 can never yield more than 2n. -/
theorem prorrogacao_acordo (n : Nat) : prazoProrrogadoAcordo n = 2 * n := by
  simp [prazoProrrogadoAcordo]; omega

/-! ## 7. Deadlines: computation on the calendar (CPC 138, 139 n.º 5; LOSJ 28; CT 234)

Days are day numbers (`Date.toDays`). The day of the event is not counted (the first counted day
is the next one). A deadline of `k` days is the `k`-th counted day; during the férias judiciais the
deadline is suspended (not counted) unless it lasts ≥ 6 months or the case is urgent
(138 n.º 1). If the last day is a day on which courts are closed it moves to the next day on which
they are open (138 n.º 2). Closed days: Saturdays, Sundays and the mandatory holidays of CT 234 n.º 1
(tolerância de ponto, 138 n.º 3, is not predictable and is left out). -/

/-- Gregorian Easter Sunday (anonymous Gregorian algorithm). -/
def pascoa (y : Nat) : Date :=
  let a := y % 19
  let b := y / 100
  let c := y % 100
  let d := b / 4
  let e := b % 4
  let f := (b + 8) / 25
  let g := (b - f + 1) / 3
  let h := (19 * a + b + 15 - d - g) % 30
  let i := c / 4
  let k := c % 4
  let l := (32 + 2 * e + 2 * i - h - k) % 7
  let m := (a + 11 * h + 22 * l) / 451
  let mo := (h + l + 114 - 7 * m) / 31
  let dy := (h + l + 114 - 7 * m) % 31 + 1
  ⟨y, mo, dy⟩

example : pascoa 2026 = ⟨2026, 4, 5⟩ := by decide
example : pascoa 2027 = ⟨2027, 3, 28⟩ := by decide
example : pascoa 2024 = ⟨2024, 3, 31⟩ := by decide

/-- Férias judiciais.
Source: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01)
"As férias judiciais decorrem de 22 de dezembro a 3 de janeiro, do Domingo de Ramos à Segunda-Feira
de Páscoa e de 16 de julho a 31 de agosto." -/
def ferias (n : Nat) : Bool :=
  let t := Date.ofDays n
  let e := (pascoa t.y).toDays
  (t.m == 12 && t.d ≥ 22) || (t.m == 1 && t.d ≤ 3) || (t.m == 7 && t.d ≥ 16) || t.m == 8 ||
  (e - 7 ≤ n && n ≤ e + 1)

/-- Mandatory holidays.
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) -/
def feriado (n : Nat) : Bool :=
  let t := Date.ofDays n
  let e := (pascoa t.y).toDays
  [(1, 1), (4, 25), (5, 1), (6, 10), (8, 15), (10, 5), (11, 1), (12, 1), (12, 8), (12, 25)].contains
    (t.m, t.d) || n + 2 == e || n == e || n == e + 60

def fimDeSemana (n : Nat) : Bool := (n + 2) % 7 ≥ 5

/-- Days on which the courts are closed (138 n.º 2). -/
def encerrado (n : Nat) : Bool := fimDeSemana n || feriado n

/-- Counting `k` days after day `d`, skipping days with `susp`; `fuel` bounds the walk. -/
def walk (susp : Nat → Bool) : (fuel d k : Nat) → Nat
  | 0, d, _ => d
  | _ + 1, d, 0 => d
  | f + 1, d, k + 1 => if susp (d + 1) then walk susp f (d + 1) (k + 1) else walk susp f (d + 1) k

/-- Move to the next day on which the courts are open. -/
def roll (closed : Nat → Bool) : (fuel x : Nat) → Nat
  | 0, x => x
  | f + 1, x => if closed x then roll closed f (x + 1) else x

/-- Suspension rule of 138 n.º 1. -/
def suspende (urgente seisMesesOuMais : Bool) (n : Nat) : Bool :=
  !urgente && !seisMesesOuMais && ferias n

/-- Last day of a `k`-day deadline starting on day `d` (event day).
Source: Lei 41/2013 [anexo] art. 138 n.ºs 1–2 (vigor 1900-01-01) -/
def termo (urgente seisMeses : Bool) (d k : Nat) : Nat :=
  roll encerrado 30 (walk (suspende urgente seisMeses) 500 d k)

/-- The 139 n.º 5 grace period: the act may still be practised on the first three business days
after the deadline. -/
def nextOpen (n : Nat) : Nat := roll encerrado 30 (n + 1)
def diaUtilApos (n : Nat) : Nat → Nat
  | 0 => n
  | j + 1 => nextOpen (diaUtilApos n j)

theorem walk_ge (p : Nat → Bool) (f d k : Nat) : d + min k f ≤ walk p f d k := by
  induction f generalizing d k with
  | zero => simp [walk]
  | succ f ih =>
    cases k with
    | zero => simp [walk]
    | succ k =>
      simp only [walk]
      split
      · have := ih (d + 1) (k + 1); omega
      · have := ih (d + 1) k; omega

theorem walk_ge_start (p : Nat → Bool) (f d k : Nat) : d ≤ walk p f d k := by
  have := walk_ge p f d k; omega

/-- Without suspension, a `k`-day period ends on day `d + k`. -/
theorem walk_noSusp (f d k : Nat) (h : k ≤ f) : walk (fun _ => false) f d k = d + k := by
  induction f generalizing d k with
  | zero => simp [walk]; omega
  | succ f ih =>
    cases k with
    | zero => simp [walk]
    | succ k => simp only [walk]; simp; rw [ih (d + 1) k (by omega)]; omega

theorem walk_mono_k (p : Nat → Bool) (f d k : Nat) : walk p f d k ≤ walk p f d (k + 1) := by
  induction f generalizing d k with
  | zero => simp [walk]
  | succ f ih =>
    cases k with
    | zero =>
      rw [show walk p (f + 1) d 0 = d from rfl]; exact walk_ge_start p (f + 1) d 1
    | succ k =>
      simp only [walk]
      split
      · exact ih (d + 1) (k + 1)
      · exact ih (d + 1) k

/-- **More suspension never shortens a deadline** (pointwise inclusion of suspended days). -/
theorem walk_mono_susp (p q : Nat → Bool) (hpq : ∀ n, p n = true → q n = true) (f d k : Nat) :
    walk p f d k ≤ walk q f d k := by
  induction f generalizing d k with
  | zero => simp [walk]
  | succ f ih =>
    cases k with
    | zero => simp [walk]
    | succ k =>
      simp only [walk]
      cases hp : p (d + 1) <;> cases hq : q (d + 1)
      · simp; exact ih (d + 1) k
      · simp; exact Nat.le_trans (ih (d + 1) k) (walk_mono_k q f (d + 1) k)
      · have := hpq _ hp; rw [hq] at this; contradiction
      · simp; exact ih (d + 1) (k + 1)

theorem roll_ge (c : Nat → Bool) (f x : Nat) : x ≤ roll c f x := by
  induction f generalizing x with
  | zero => simp [roll]
  | succ f ih => simp only [roll]; split
                 · have := ih (x + 1); omega
                 · exact Nat.le_refl _

theorem roll_fuel (c : Nat → Bool) (f x : Nat) : roll c f x ≤ roll c (f + 1) x := by
  induction f generalizing x with
  | zero => simp only [roll]; split <;> omega
  | succ f ih => simp only [roll] at *; split
                 · exact ih (x + 1)
                 · exact Nat.le_refl _

theorem roll_mono (c : Nat → Bool) (f x y : Nat) (h : x ≤ y) : roll c f x ≤ roll c f y := by
  induction f generalizing x y with
  | zero => simp [roll]; omega
  | succ f ih =>
    simp only [roll]
    by_cases hx : c x = true
    · rw [if_pos hx]
      by_cases hxy : x = y
      · subst hxy; rw [if_pos hx]; exact Nat.le_refl _
      · have h1 := ih (x + 1) y (by omega)
        have h2 := roll_fuel c f y
        simp only [roll] at h2
        exact Nat.le_trans h1 h2
    · rw [if_neg hx]
      have := roll_ge c (f + 1) y
      simp only [roll] at this
      omega

/-- **138 n.º 1 only delays**: a suspended deadline never ends before the same deadline run
continuously (for every start and length; the closure calendar is the fixed `encerrado`, though
the proof via `roll_mono` / `walk_mono_susp` works for any). -/
theorem suspensao_only_delays (u s : Bool) (d k : Nat) :
    termo true false d k ≤ termo u s d k := by
  unfold termo
  apply roll_mono
  apply walk_mono_susp
  intro n h; simp [suspende] at h

/-- **Art. 142 (count as one) vs counting separately**: without suspension, counting the dilatory
and the peremptory period as one never ends later than counting them separately (applying the
138 n.º 2 roll-forward to the end of the dilação), for any closure calendar. -/
theorem art142_one_le_separate (c : Nat → Bool) (f d a b : Nat) :
    roll c f (d + a + b) ≤ roll c f (roll c f (d + a) + b) := by
  apply roll_mono; have := roll_ge c f (d + a); omega

/-- Second reading of the 139 n.º 5 "três primeiros dias úteis": the grace days are themselves
counted under 138 n.º 1, so days of férias judiciais are skipped as well as closed days. -/
def nextOpenSusp (n : Nat) : Nat := roll (fun x => encerrado x || ferias x) 60 (n + 1)
def diaUtilAposSusp (n : Nat) : Nat → Nat
  | 0 => n
  | j + 1 => nextOpenSusp (diaUtilAposSusp n j)

/-- Day number of a calendar date. -/
def dia (y m d : Nat) : Nat := Date.toDays ⟨y, m, d⟩

/-- **The six-month cliff of 138 n.º 1**: notified on 15 July 2026, a 179-day deadline (shorter
than six months under any reading) is suspended during the summer and Christmas férias and ends on
11 March 2027, whereas a 184-day deadline (= six months, so not suspended) ends on 15 January 2027:
the *longer* deadline expires 55 days *earlier*. -/
theorem cliff_seis_meses :
    Date.ofDays (termo false false (dia 2026 7 15) 179) = ⟨2027, 3, 11⟩ ∧
    Date.ofDays (termo false true (dia 2026 7 15) 184) = ⟨2027, 1, 15⟩ := by decide +kernel

/-- Contestação served on 10 July 2026: 25 September 2026 (suspended in the summer férias) versus
10 August 2026 in an urgent case (9 August is a Sunday, 138 n.º 2). -/
theorem contestacao_verao :
    Date.ofDays (termo false false (dia 2026 7 10) 30) = ⟨2026, 9, 25⟩ ∧
    Date.ofDays (termo true false (dia 2026 7 10) 30) = ⟨2026, 8, 10⟩ := by decide +kernel

/-- **Art. 142 matters, by two weeks**: served on 16 November 2026 on a third person (dilação 5 days,
245 n.º 1 a)), counting dilação + contestação as one period (142) the deadline ends on Monday
21 December 2026 (last day before the Christmas férias); counting them separately, the dilação
ends on Saturday 21 November, moves to Monday 23 November (138 n.º 2), and the 30 days then run
into the férias and end on 5 January 2027. -/
theorem art142_example :
    Date.ofDays (termo false false (dia 2026 11 16) (prazoContestacao true .comarca)) =
      ⟨2026, 12, 21⟩ ∧
    Date.ofDays (termo false false (termo false false (dia 2026 11 16) 5) 30) = ⟨2027, 1, 5⟩ := by
  decide +kernel

/-- **Ambiguity of "dias úteis" in 139 n.º 5**: for a deadline ending on 21 December 2026, the
three grace days end on 24 December 2026 if only closed days are skipped, but on 6 January 2027
if the férias judiciais also suspend the grace period. -/
theorem multa_grace_readings :
    Date.ofDays (diaUtilApos (dia 2026 12 21) 3) = ⟨2026, 12, 24⟩ ∧
    Date.ofDays (diaUtilAposSusp (dia 2026 12 21) 3) = ⟨2027, 1, 6⟩ := by decide +kernel

/-- The two readings of 139 n.º 5 agree outside the férias: e.g. a deadline ending Monday
14 December 2026 gives Thursday 17 December under both. -/
theorem multa_grace_agree_outside :
    diaUtilApos (dia 2026 12 14) 3 = diaUtilAposSusp (dia 2026 12 14) 3 := by decide +kernel

theorem roll_mono_closed (c c' : Nat → Bool) (h : ∀ x, c x = true → c' x = true) (f x : Nat) :
    roll c f x ≤ roll c' f x := by
  induction f generalizing x with
  | zero => simp [roll]
  | succ f ih =>
    simp only [roll]
    by_cases hx : c x = true
    · rw [if_pos hx, if_pos (h x hx)]; exact ih (x + 1)
    · rw [if_neg hx]; have := roll_ge c' (f + 1) x; simp only [roll] at this; exact this

theorem roll_fuel_le (c : Nat → Bool) (f g x : Nat) : roll c f x ≤ roll c (f + g) x := by
  induction g with
  | zero => exact Nat.le_refl _
  | succ g ih => exact Nat.le_trans ih (roll_fuel c (f + g) x)

theorem nextOpen_le_susp (n : Nat) : nextOpen n ≤ nextOpenSusp n := by
  unfold nextOpen nextOpenSusp
  refine Nat.le_trans (roll_fuel_le encerrado 30 30 (n + 1)) ?_
  apply roll_mono_closed; intro x hx; simp [hx]

/-- Reading B of 139 n.º 5 never ends before reading A, for every deadline day and every number
of grace days. -/
theorem diaUtil_readings_le (n j : Nat) : diaUtilApos n j ≤ diaUtilAposSusp n j := by
  induction j with
  | zero => exact Nat.le_refl _
  | succ j ih =>
    simp only [diaUtilApos, diaUtilAposSusp]
    refine Nat.le_trans (nextOpen_le_susp _) ?_
    unfold nextOpenSusp; apply roll_mono; omega

/-- Each grace day is strictly after the previous one (so the three days are distinct). -/
theorem diaUtil_strict (n j : Nat) : diaUtilApos n j < diaUtilApos n (j + 1) := by
  simp only [diaUtilApos, nextOpen]; have := roll_ge encerrado 30 (diaUtilApos n j + 1); omega

end Law.Processo.Civil
