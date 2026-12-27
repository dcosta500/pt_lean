import Law.Common
import Law.Prazos.Counting

/-!
# Associações públicas profissionais — OROC, OSAE, Ordem dos Advogados (and the Lei 2/2013 frame)

## What is formalized (all text read from `data/dre.sqlite3`, latest `vigor` of each article)
* **Framework** `Lei 2/2013 [corpo]` (vigor 2023-04-27): art. 8.º n.º 2 a) (stage ≤ 12 / ≤ 18 months,
  EU-law exception), 8.º-A n.º 1, 15.º n.ºs 5, 9, 13 (mandates ≤ 4 years renewable once; direct
  election of the president under the CRP rule; 40 % / 20 % gender rule), 15.º-A n.º 3 (supervisory
  organ: odd size, 40 / 40 / 20 %), 16.º n.º 2 (seniority conditions ≤ 5 / ≤ 10 years), 18.º n.ºs
  3–5 (suspension for unpaid fees only if culpable and > 12 months), 21.º n.º 5 (binding referendum).
  `CRP [corpo]` art. 126.º n.º 1 re-stated for the "PR regime" of 15.º n.º 9.
* **OROC** `Lei 140/2015 [anexo]` (Estatuto da Ordem dos Revisores Oficiais de Contas): arts. 15.º n.º 1,
  17.º n.ºs 2 and 4 (quorum, proxies), 20.º n.ºs 3, 4, 6 (seniority, November elections, second
  assembly), 22.º n.ºs 1, 2, 5, 7 (4-year mandates, renewal once, gender rule, election rule), 25.º-A
  n.º 2, 36.º n.ºs 1–2 (conselho fiscal 3 + 1 suplente), 54.º n.ºs 2–3 (partner rotation 7 / 3 years;
  EIP mandate 2–10 years), 93.º n.ºs 1–4 and 7 (sanctions, inhibition, special fine), 103.º n.º 1
  (preventive suspension ≤ 90 days), 105.º n.ºs 1–3 (2-year prescription), 106.º (prescription of
  sanctions), 111.º n.º 1 (re-inscription 5 years after expulsion), 157.º n.º 2 (stage ≥ 3
  years, ≥ 2/3 with patrono), 158.º n.º 4 (interruptions), 159.º n.º 9 (RMMG + 25 %).
* **OA** `Lei 145/2015 [anexo]` (Estatuto da Ordem dos Advogados): arts. 10.º n.ºs 1–6 (3-year
  mandates, no third consecutive, < 1 year exception, cooling-off, election of bastonário + runoff),
  11.º n.º 2 (seniority), 12.º n.º 1, 13.º n.º 1 (calendar), 26.º n.º 3 (referendum), 30.º n.º 2
  (congress delegates), 47.º-A n.º 2, 117.º n.ºs 1, 5, 118.º n.º 2, 119.º (prescription),
  130.º n.º 1 (sanctions), 133.º g) (damage threshold), 134.º (reincidence), 135.º n.º 1, 136.º n.º 2
  (single sanction for concurrence), 138.º n.º 1, 140.º n.ºs 1, 4, 154.º n.ºs 2–4 (preventive
  suspension), 175.º (record cancellation), 176.º n.º 1 a) (rehabilitation > 15 years), 195.º
  n.ºs 2, 7, 8 (stage ≤ 18 months, suspension, extension).
* **OSAE** `Lei 154/2015 [anexo]` (Estatuto da Ordem dos Solicitadores e dos Agentes de Execução):
  arts. 15.º n.º 5, 34.º-A n.º 2, 59.º n.ºs 2–3 (85 % seniors; < 7 members exception), 61.º n.º 2,
  62.º n.º 1, 71.º n.ºs 1–4, 81.º n.º 1, 83.º n.º 1 (fees as % RMMG), 110.º n.º 1 d), 156.º n.ºs 4, 9,
  163.º n.º 4, 174.º n.ºs 1–3 (agente de execução bond), 184.º n.ºs 1, 6, 9 (prescription), 190.º n.º 1
  (sanctions), 191.º n.º 3 c), d), f), 195.º n.º 2, 200.º (prescription of sanctions), 201.º n.º 4
  (record), 205.º n.º 3 (preventive suspension), 209.º n.º 1 a) (rehabilitation).

Units: durations in **months** (ℕ) unless stated (calendar days via `Law.Date.toDays`); money in
cents (ℤ); the "alçadas" (LOSJ) of the comarca / Relação, the RMMG and the UC are parameters.
OROC's "30 dias" minimum suspension is taken as 1 month.
The default in the fees is the exception: it is counted between two dates (`lappQuotaSusp`).

## FINDINGS
* `oroc_single_inclusive_iff`, `oroc_inclusive_spoiler_free`, `oroc_exclusive_spoiler`: in OROC art. 22.º
  n.º 7 a) ("maioria absoluta dos votos expressos") the only coherent reading counts blank and null
  ballots as *expressos*: then a) is exactly the test of b) (votes > null + blank) and adding a
  zero-vote competing list never changes the outcome. Under the narrow reading a single list is
  elected with 1 vote against any number of blank ballots, but adding an empty rival list makes it lose.
* `oroc_minority_winner`, `oa_not_imp_oroc`, `oa_imp_plurality`: OROC 22.º n.º 7 b) (plurality >
  null + blank, no runoff) can elect a bastonário list with < 50 % of valid votes — unlike the
  CRP-126.º rule that Lei 2/2013 15.º n.º 9 imposes for direct elections, which OA 10.º n.º 5 and
  OSAE 62.º n.º 1 reproduce; conversely a list with an absolute majority of valid votes can fail
  OROC's test when blanks are numerous. `oroc_b_may_elect_nobody`: OROC b) can leave an organ unelected.
* `oa_tenure_unbounded`, `osae_three_mandates_violate_lapp`: OA 10.º n.º 3 / OSAE 71.º n.º 3 (a mandate
  shorter than one year is not counted) allow three (and, with repeated short mandates, unboundedly
  many) consecutive mandates in the same office, contrary to "renováveis apenas por uma vez" of Lei
  2/2013 15.º n.º 5. `oa_full_mandates_bound`, `osae_full_mandates_bound`: with full mandates the
  caps are 72 / 96 months. `n4_literal_makes_n2_n3_idle`: read literally, OA 10.º n.º 4 / OSAE
  71.º n.º 4 (cooling-off before *any* re-election) forbid every second consecutive mandate, so n.ºs 2–3
  would never bind (`n4_literal_makes_n2_n3_idle_osae` for OSAE) — n.º 4 must be read as applying only after the limit is reached.
* `oroc_seniority_unauthorized`, `oa_regional_president_reading`: the legality of both statutes turns
  on one reading of "presidente" in Lei 2/2013 16.º n.º 2. Narrow reading (only the president /
  bastonário of the association): OROC 20.º n.º 3 (5 years for the presidents of the assembleia
  representativa and of the conselho fiscal) imposes a condition the law does not authorise, and OA
  11.º n.º 2 (10 years for presidents of regional councils, members of an executive organ, cap 5)
  exceeds the cap. Broad reading (president of any organ): both comply.
* `osae59_n3_threshold`: OSAE 59.º n.º 3 ("inferior a sete") is exactly the complement of n.º 2: for
  every n ≥ 1, the 85 % rule alone admits one junior member iff n ≥ 7.
* `gender_feasible_iff`, `oroc_cf_effectives_infeasible`: the 40 % rule (Lei 2/2013 15.º n.º 13, OROC
  22.º n.º 5, OA 12.º n.º 2, OSAE 15.º n.º 5) is satisfiable for a list of n names iff n ∉ {1, 3}; the
  OROC conselho fiscal (3 effective members) can only comply if its suplente counts as part of the list.
* `supervision_split_iff`: an odd supervisory organ with an exact 40/40/20 split exists iff
  n ≡ 5 (mod 10); all three councils (15, 15, 5) satisfy it (`councils_split`).
* `binding_yes_monotone`, `binding_no_nonmonotone`, `route2_needs_yes_share`: the binding-referendum
  rule (Lei 2/2013 21.º n.º 5 = OA 26.º n.º 3 = OSAE 81.º n.º 1) is monotone in "yes" votes but not
  in "no" votes: with 100 members, 30 yes, going from 15 to 18 "no" votes removes the binding force and
  21 "no" votes restore it. Via the second route, yes votes must exceed 26,4 % of all members.
* `oroc_inhibition_nonmonotone`, `oroc_inhibition_exceeds_cap`: OROC 93.º n.º 2 — a fine may carry a
  5-year inhibition while a suspension of m < 30 months carries only 2m; suspensions > 30 months carry
  an inhibition above the 5-year cap of the other sanctions.
* `oroc_special_fine_overlap_iff`: the 93.º n.º 4 fine (2–5 × the amounts received) overlaps the
  generic 1 000–10 000 € frame of 93.º n.º 1 c) iff the amount is between 200 € and 5 000 €.
* `oroc_prescription_gap`, `osae_prescription_monotone`, `osae_ge_oroc`: OROC 106.º gives no prescription
  term for plain *advertência* (and names a "censura" that 93.º n.º 1 no longer lists); OSAE 200.º is
  monotone in severity and never shorter than OROC.
* `oa_concurso_range_nonempty`, `oa_concurso_dead_branch`, `oa_concurso_multa_empty_legal`: OA 136.º
  n.º 2 — for natural persons the single-sanction frame is never empty; the branch "mais de uma sanção
  concreta de suspensão com duração superior a 15 anos", read per sanction, can never be triggered
  (130.º e) caps suspension at 10 years) — read as the combined duration it is live
  (`oa_concurso_sum_reading_live`); for legal
  persons (fines up to 3 × alçada da Relação, 130.º d)) the cap "dobro do valor da alçada" makes the
  frame empty whenever a maximal fine is in concurrence.
* `reinc_oa_imp_osae`, `reinc_osae_not_oa`, `osae_double_counting`: OA 134.º counts the 5 years from the
  end of the previous infraction, OSAE 191.º n.º 3 c) from the final conviction: OA-reincidence implies
  OSAE-reincidence, not conversely; under OSAE an infraction committed before the earlier conviction is
  both "reincidência" and "acumulação" (191.º n.º 3 d)).
* `damage_threshold_diverge`: OA 133.º g) ("igual ou superior a metade") and OSAE 191.º n.º 3 f)
  ("excedam metade") of the alçada da Relação differ exactly at the half.
* `osae_majority_imp_oa`, `oa_majority_not_osae`: two-thirds "dos votos" (OA 140.º) vs "dos membros"
  (OSAE 195.º n.º 2).
* `osae_preventive_unbounded`: OSAE 205.º n.º 3 allows renewable 3-month preventive suspension without
  cap — 40 renewals (123 months; `osae_preventive_40_renewals`) already exceed the 10-year maximum
  suspension (OA 154.º: ≤ 12 months; OROC 103.º: ≤ 90 days ≈ 3 months).
* `osae_proc_bound`, `osae_proc_bound_attained`, `oa_proc_bound_r1`, `oa_proc_bound_r2`: with the two
  interruptions (instauração, acusação) and maximal suspension, OSAE proceedings can run up to 202
  months after the facts; OA's "prazo normal acrescido de metade" (117.º n.º 5) caps them at 108 months
  (reading "início" = start of the term) or 167 months (reading "início" = instauração).
* `osae_record_monotone`, `record_divergence`: OSAE cadastro removal (201.º n.º 4) is monotone; a
  suspension is erased from the OA register after 10 years but never from the OSAE cadastro.
* `oa_stage_counted_max`, `oa_prorrogacao_breaches_lapp`, `oroc_stage_needs_eu_exception`,
  `oroc_interruptions_at_most_four`: OA's stage (18 months + up to 6 months extension) exceeds the
  18-month exceptional ceiling of Lei 2/2013 8.º n.º 2 a) whenever extended; OROC's 3-year stage is
  only lawful through the EU-law exception; OROC interruptions (≥ 6 months each, ≤ 24 total) are at
  most four.
* `oa_candidacy_gap`, `oa_runoff_before_new_term`, `oroc_second_assembly_spill`: for every year, OA
  candidacies close 46–61 days before the election and the runoff ends before 1 January; in OROC the
  second electoral assembly (results ≤ 3 days, new assembly ≤ 30 days) can fall on or after the
  1 January start of the new mandate iff the November election is held on the 29th or 30th (strictly
  after only for the 30th).
* `rotationB_share`, `rotationA_circumvention`: OROC 54.º n.º 2 — if the 3-year cooling-off applied only
  after a full 7-year run, a 6-on/1-off pattern keeps a key partner on an EIP for 6/7 of the time
  indefinitely; under the reading "7 years counted from the first designation, reset only by a 3-year
  break" the long-run share is ≤ 7/10.
* `proxy_quorum_iff`: OROC 17.º n.ºs 2 and 4 — if represented members count for the quorum, 6 of the
  45 members (13 %) suffice; physically present, 23.
* `caucao_trigger_iff`, `caucao_readings_differ`, `society_pooling_avoids_caucao`: OSAE 174.º — the
  "processos que ultrapasse algum dos limites" has a max- and a sum-reading that differ when both limits
  are exceeded; per-partner averaging lets a society avoid the bond although one partner alone would
  exceed the limit.
* `oroc_quota_stricter`, `oa_osae_quota_match`: unpaid fees — OROC 93.º n.º 3 never allows suspension;
  OA 140.º n.º 4 and OSAE 110.º n.º 1 d) coincide with Lei 2/2013 18.º n.º 4.

## Deliberately left out
Procedural steps without numeric content (instruction, hearing, appeals), professional duties and
incompatibilities, company-law chapters (sociedades de profissionais), the EIP audit-content
articles of OROC (41.º–48.º, 62.º–81.º), regional organisation, the OSAE tariffs (portaria) and the
statutory amounts that live outside these acts (alçadas, RMMG, UC, insurance minima).
-/

namespace Law.Profissoes.Ordens

/-! ## 0. Small list helpers -/

def sumL : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumL xs

def maxL : List Nat → Nat
  | [] => 0
  | x :: xs => max x (maxL xs)

def countGe (k : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => (if k ≤ x then 1 else 0) + countGe k xs

theorem maxL_le_sumL : ∀ l : List Nat, maxL l ≤ sumL l
  | [] => by simp [maxL, sumL]
  | x :: xs => by
    have := maxL_le_sumL xs
    simp only [maxL, sumL]; omega

theorem maxL_le_of_all {c : Nat} : ∀ l : List Nat, (∀ x ∈ l, x ≤ c) → maxL l ≤ c
  | [] => by simp [maxL]
  | x :: xs => by
    intro h
    have h1 := h x (by simp)
    have h2 := maxL_le_of_all xs (fun y hy => h y (by simp [hy]))
    simp only [maxL]; omega

theorem le_maxL_of_mem {a : Nat} : ∀ l : List Nat, a ∈ l → a ≤ maxL l
  | [] => by simp
  | x :: xs => by
    intro h
    simp only [List.mem_cons] at h
    simp only [maxL]
    rcases h with h | h
    · subst h; omega
    · have := le_maxL_of_mem xs h; omega

theorem le_sumL_of_mem {a : Nat} : ∀ l : List Nat, a ∈ l → a ≤ sumL l
  | [] => by simp
  | x :: xs => by
    intro h
    simp only [List.mem_cons] at h
    simp only [sumL]
    rcases h with h | h
    · omega
    · have := le_sumL_of_mem xs h; omega

/-! ## 1. Elections -/

/-- Source: CRP [corpo] art. 126 n.º 1 (vigor 1997-10-05) — elected iff more than half of the validly
expressed votes, blanks not counting; applied to direct elections of a president by
Lei 2/2013 [corpo] art. 15 n.º 9 (vigor 2023-04-27). `w` = winner, `others` = rival lists. -/
def crp126 (w : Nat) (others : List Nat) : Prop := 2 * w > w + sumL others

/-- Source: Lei 145/2015 [anexo] art. 10 n.º 5 (vigor 2024-04-01) "eleita a lista que obtiver mais de
metade dos votos validamente expressos, não se considerando como tal os votos nulos ou em branco". -/
def oaElected (w : Nat) (others : List Nat) : Prop := 2 * w > w + sumL others

/-- Source: Lei 154/2015 [anexo] art. 62 n.º 1 (vigor 1900-01-01) "mais de metade dos votos validamente
expressos, não se considerando como tal os votos em branco" (null ballots are not valid anyway). -/
def osaeElected (w : Nat) (others : List Nat) : Prop := 2 * w > w + sumL others

/-- Source: Lei 140/2015 [anexo] art. 22 n.º 7 b) (vigor 2024-03-01) "Não sendo única, obtiver o maior
número de votos, desde que seja superior à soma dos votos nulos e brancos." -/
def orocPlural (w : Nat) (others : List Nat) (blank null : Nat) : Prop :=
  (∀ x ∈ others, x < w) ∧ w > blank + null

/-- Source: Lei 140/2015 [anexo] art. 22 n.º 7 a) (vigor 2024-03-01) "Sendo única, obtiver a maioria
absoluta dos votos expressos" — reading I: blank and null ballots are *expressos*. -/
def orocSingleIncl (v blank null : Nat) : Prop := 2 * v > v + blank + null

/-- Same text, reading E: *votos expressos* = valid votes only (blank and null excluded). -/
def orocSingleExcl (v : Nat) : Prop := 2 * v > v

theorem oroc_single_inclusive_iff (v b n : Nat) : orocSingleIncl v b n ↔ v > b + n := by
  unfold orocSingleIncl; omega

theorem oroc_single_exclusive_trivial (v : Nat) : orocSingleExcl v ↔ v > 0 := by
  unfold orocSingleExcl; omega

/-- Under reading I, a single list wins exactly when it would win against an empty rival list. -/
theorem oroc_inclusive_spoiler_free (v b n : Nat) : orocSingleIncl v b n ↔ orocPlural v [0] b n := by
  unfold orocSingleIncl orocPlural; simp; omega

/-- Under reading E, adding an empty rival list flips the result. -/
theorem oroc_exclusive_spoiler : ∃ v b n, orocSingleExcl v ∧ ¬ orocPlural v [0] b n :=
  ⟨1, 1000, 0, by unfold orocSingleExcl orocPlural; simp⟩

theorem oroc_minority_winner :
    ∃ w others, orocPlural w others 0 0 ∧ ¬ crp126 w others ∧ ¬ oaElected w others :=
  ⟨40, [35, 25], by unfold orocPlural crp126 oaElected; simp [sumL]⟩

theorem oa_not_imp_oroc : ∃ w others b n, oaElected w others ∧ ¬ orocPlural w others b n :=
  ⟨60, [40], 100, 0, by unfold oaElected orocPlural; simp [sumL]⟩

/-- An absolute majority of valid votes is always also a strict plurality. -/
theorem oa_imp_plurality (w : Nat) (others : List Nat) (h : oaElected w others) :
    ∀ x ∈ others, x < w := by
  intro x hx
  have := le_sumL_of_mem others hx
  unfold oaElected at h; omega

/-- OROC b) has no runoff: with a tie or with too many blanks nobody is elected (cf. art. 20 n.º 6). -/
theorem oroc_b_may_elect_nobody :
    ∃ a c b n, ¬ orocPlural a [c] b n ∧ ¬ orocPlural c [a] b n ∧ a + c > 0 :=
  ⟨10, 10, 0, 0, by unfold orocPlural; simp⟩

/-- Source: Lei 145/2015 [anexo] art. 10 n.º 6 (vigor 2024-04-01) — runoff between the two most voted
lists: absent a tie it always produces a winner under n.º 5. -/
theorem oa_runoff_decisive (a c : Nat) (h : a ≠ c) : oaElected a [c] ∨ oaElected c [a] := by
  unfold oaElected; simp [sumL]; omega

/-! ## 2. Mandates and term limits

A *career* is the list of durations (months) of consecutive mandates in the same office. -/

/-- Source: Lei 2/2013 [corpo] art. 15 n.º 5 (vigor 2023-04-27) "não podem ser superiores a quatro
anos, sendo renováveis apenas por uma vez". -/
def lappMandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Source: Lei 140/2015 [anexo] art. 22 n.ºs 1–2 (vigor 2024-03-01) — four years, renewable once. -/
def orocMandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Source: Lei 145/2015 [anexo] art. 10 n.ºs 1–3 (vigor 2024-04-01) — three civil years; no third
consecutive mandate; a mandate shorter than one year does not count. -/
def oaMandateOk (c : List Nat) : Prop := countGe 12 c ≤ 2 ∧ ∀ d ∈ c, d ≤ 36

/-- Source: Lei 154/2015 [anexo] art. 71 n.ºs 1–3 (vigor 1900-01-01) — four years; same rule. The
n.º 1 exception ("salvo atraso na realização do ato eleitoral", mandate ends with the new members'
posse) is not modelled: with an electoral delay a mandate may exceed 48 months. -/
def osaeMandateOk (c : List Nat) : Prop := countGe 12 c ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Literal reading of Lei 145/2015 [anexo] art. 10 n.º 4 / Lei 154/2015 [anexo] art. 71 n.º 4: after
any mandate in an organ, a full mandate must elapse before re-election to it. -/
def n4Literal (c : List Nat) : Prop := c.length ≤ 1

theorem countGe_replicate_lt (k m : Nat) (h : m < k) : ∀ n, countGe k (List.replicate n m) = 0
  | 0 => rfl
  | n + 1 => by
    simp only [List.replicate_succ, countGe]
    rw [countGe_replicate_lt k m h n]; simp; omega

theorem countGe_append (k : Nat) : ∀ a b : List Nat, countGe k (a ++ b) = countGe k a + countGe k b
  | [], b => by simp [countGe]
  | x :: xs, b => by simp only [List.cons_append, countGe]; rw [countGe_append k xs b]; omega

theorem sumL_append : ∀ a b : List Nat, sumL (a ++ b) = sumL a + sumL b
  | [], b => by simp [sumL]
  | x :: xs, b => by simp only [List.cons_append, sumL]; rw [sumL_append xs b]; omega

theorem sumL_replicate (m : Nat) : ∀ n, sumL (List.replicate n m) = n * m
  | 0 => by simp [sumL]
  | n + 1 => by simp only [List.replicate_succ, sumL]; rw [sumL_replicate m n]; rw [Nat.succ_mul]; omega

/-- OA: k short (11-month) mandates followed by two full ones are all admissible — tenure 11k + 72
months, unbounded in k, and ≥ 3 mandates as soon as k ≥ 1 (contrary to Lei 2/2013 15.º n.º 5). -/
theorem oa_tenure_unbounded (k : Nat) :
    oaMandateOk (List.replicate k 11 ++ [36, 36]) ∧
    sumL (List.replicate k 11 ++ [36, 36]) = 11 * k + 72 ∧
    (1 ≤ k → ¬ lappMandateOk (List.replicate k 11 ++ [36, 36])) := by
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · rw [countGe_append, countGe_replicate_lt 12 11 (by omega)]; simp [countGe]
  · intro d hd
    simp only [List.mem_append, List.mem_replicate, List.mem_cons] at hd
    rcases hd with ⟨_, h⟩ | h | h <;> simp_all
  · rw [sumL_append, sumL_replicate]; simp [sumL]; omega
  · intro hk ⟨hl, _⟩
    simp at hl; omega

theorem osae_three_mandates_violate_lapp :
    osaeMandateOk [11, 48, 48] ∧ ¬ lappMandateOk [11, 48, 48] := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro ⟨h, _⟩; simp at h

theorem countGe_all (k : Nat) : ∀ c : List Nat, (∀ d ∈ c, k ≤ d) → countGe k c = c.length
  | [] => by simp [countGe]
  | x :: xs => by
    intro h
    have hx := h x (by simp)
    simp only [countGe, List.length_cons]
    rw [countGe_all k xs (fun d hd => h d (by simp [hd]))]; simp [hx]; omega

theorem sumL_le_len_mul (c : List Nat) (m : Nat) : (∀ d ∈ c, d ≤ m) → sumL c ≤ c.length * m := by
  induction c with
  | nil => simp [sumL]
  | cons x xs ih =>
    intro h
    have hx := h x (by simp)
    have := ih (fun d hd => h d (by simp [hd]))
    simp only [sumL, List.length_cons, Nat.succ_mul]; omega

/-- With only full (≥ 1 year) mandates, OA tenure in one office is at most 72 months. -/
theorem oa_full_mandates_bound (c : List Nat) (h : oaMandateOk c) (hf : ∀ d ∈ c, 12 ≤ d) :
    sumL c ≤ 72 := by
  obtain ⟨h1, h2⟩ := h
  rw [countGe_all 12 c hf] at h1
  have := sumL_le_len_mul c 36 h2
  have : c.length * 36 ≤ 2 * 36 := Nat.mul_le_mul_right 36 h1
  omega

theorem osae_full_mandates_bound (c : List Nat) (h : osaeMandateOk c) (hf : ∀ d ∈ c, 12 ≤ d) :
    sumL c ≤ 96 := by
  obtain ⟨h1, h2⟩ := h
  rw [countGe_all 12 c hf] at h1
  have := sumL_le_len_mul c 48 h2
  have : c.length * 48 ≤ 2 * 48 := Nat.mul_le_mul_right 48 h1
  omega

theorem countGe_le_length (k : Nat) : ∀ c : List Nat, countGe k c ≤ c.length
  | [] => by simp [countGe]
  | x :: xs => by
    have := countGe_le_length k xs
    simp only [countGe, List.length_cons]; split <;> omega

/-- Under the literal reading of n.º 4, n.ºs 2–3 never restrict anything. -/
theorem n4_literal_makes_n2_n3_idle (c : List Nat) (h : n4Literal c) :
    oaMandateOk c ↔ ∀ d ∈ c, d ≤ 36 := by
  unfold oaMandateOk n4Literal at *
  have := countGe_le_length 12 c
  constructor
  · exact fun h => h.2
  · intro h2; exact ⟨by omega, h2⟩

theorem n4_literal_makes_n2_n3_idle_osae (c : List Nat) (h : n4Literal c) :
    osaeMandateOk c ↔ ∀ d ∈ c, d ≤ 48 := by
  unfold osaeMandateOk n4Literal at *
  have := countGe_le_length 12 c
  constructor
  · exact fun h => h.2
  · intro h2; exact ⟨by omega, h2⟩

/-! ## 3. Seniority conditions for eligibility -/

inductive Office
  | bastonario | execMember | regionalPresident | disciplinary | supervision
  | fiscalPresident | assemblyPresident
  deriving DecidableEq, Repr

/-- Source: Lei 2/2013 [corpo] art. 16 n.º 2 (vigor 2023-04-27) — at most 5 years for members of
executive organs, at most 10 for "presidente", bastonário, disciplinary and supervisory organs; no
condition (0) otherwise (n.º 1). `anyPresident` selects the reading of "presidente": `true` = the
president of *any* organ (regional councils, assembleia representativa, conselho fiscal), `false` =
only the president of the association (15.º n.º 3); under `false` a president of a regional
executive council is a member of an executive organ (cap 5), and the presidents of the assembly and
of the fiscal organ (not a "supervision" organ: 15.º n.º 2 c) vs d)) get no seniority condition. -/
def lappCap (anyPresident : Bool) : Office → Nat
  | .bastonario => 10
  | .execMember => 5
  | .regionalPresident => if anyPresident then 10 else 5
  | .disciplinary => 10
  | .supervision => 10
  | .fiscalPresident => if anyPresident then 10 else 0
  | .assemblyPresident => if anyPresident then 10 else 0

/-- Source: Lei 140/2015 [anexo] art. 20 n.º 3 (vigor 2024-03-01) — 5 years for bastonário, president of
the assembleia representativa and president of the conselho fiscal. -/
def orocReq : Office → Nat
  | .bastonario => 5
  | .fiscalPresident => 5
  | .assemblyPresident => 5
  | _ => 0

/-- Source: Lei 145/2015 [anexo] art. 11 n.º 2 (vigor 2024-04-01) — 10 years for bastonário, conselho
superior, conselho de supervisão, presidents of regional councils, conselhos de deontologia; 5 years
for conselho geral and regional councils. -/
def oaReq : Office → Nat
  | .bastonario => 10
  | .execMember => 5
  | .regionalPresident => 10
  | .disciplinary => 10
  | .supervision => 10
  | _ => 0

/-- Source: Lei 154/2015 [anexo] art. 61 n.º 2 (vigor 1900-01-01) (bastonário, 10 years) and art. 59
n.º 2 (vigor 2024-04-01) (executive / disciplinary members, 5 years). -/
def osaeReq : Office → Nat
  | .bastonario => 10
  | .execMember => 5
  | .disciplinary => 5
  | _ => 0

def allOffices : List Office :=
  [.bastonario, .execMember, .regionalPresident, .disciplinary, .supervision, .fiscalPresident,
   .assemblyPresident]

def violations (req : Office → Nat) (r : Bool) : List Office :=
  allOffices.filter (fun o => decide (req o > lappCap r o))

/-- OROC 20.º n.º 3 exceeds Lei 2/2013 16.º n.º 2 exactly under the narrow reading of "presidente"
(the same reading under which OA 11.º n.º 2 fails, `oa_regional_president_reading`). -/
theorem oroc_seniority_unauthorized :
    violations orocReq false = [.fiscalPresident, .assemblyPresident] ∧ violations orocReq true = [] := by
  decide

theorem oa_regional_president_reading :
    violations oaReq true = [] ∧ violations oaReq false = [.regionalPresident] := by decide

theorem osae_seniority_ok (r : Bool) : violations osaeReq r = [] := by cases r <;> decide

/-- Source: Lei 154/2015 [anexo] art. 59 n.º 2 (vigor 2024-04-01) — at least 85 % of the members with
≥ 5 years of practice (`s` seniors among `n`). -/
def osae59n2 (n s : Nat) : Prop := 100 * s ≥ 85 * n

/-- n.º 3 of the same article ("inferior a sete") is exactly the set of sizes where n.º 2 alone would
not admit a single junior member. -/
theorem osae59_n3_threshold (n : Nat) (h : 1 ≤ n) : osae59n2 n (n - 1) ↔ 7 ≤ n := by
  unfold osae59n2; omega

/-! ## 4. Gender balance of lists -/

/-- Source: Lei 2/2013 [corpo] art. 15 n.º 13 (vigor 2023-04-27); Lei 140/2015 [anexo] art. 22 n.º 5
(vigor 2024-03-01); Lei 145/2015 [anexo] art. 12 n.º 2 (vigor 2024-04-01); Lei 154/2015 [anexo]
art. 15 n.º 5 (vigor 2024-04-01) — "a proporção de pessoas de cada sexo não seja inferior a 40 %".
The exception (less-represented sex below 20 % of the electorate) is not modelled. -/
def genderOk (n w : Nat) : Prop := w ≤ n ∧ 5 * w ≥ 2 * n ∧ 5 * (n - w) ≥ 2 * n

def genderFeasible (n : Nat) : Prop := ∃ w, genderOk n w

theorem gender_feasible_iff (n : Nat) : genderFeasible n ↔ n ≠ 1 ∧ n ≠ 3 := by
  constructor
  · intro ⟨w, h1, h2, h3⟩; omega
  · intro h
    refine ⟨n / 2, ?_, ?_, ?_⟩ <;> omega

/-- Source: Lei 140/2015 [anexo] art. 36 n.ºs 1–2 (vigor 1900-01-01) — conselho fiscal: presidente + 2
vogais, plus one suplente. -/
def orocCFEffectives : Nat := 3
def orocCFWithSuplente : Nat := 4

theorem oroc_cf_effectives_infeasible :
    ¬ genderFeasible orocCFEffectives ∧ genderFeasible orocCFWithSuplente := by
  rw [gender_feasible_iff, gender_feasible_iff]; decide

/-! ## 5. Supervisory organs -/

/-- Source: Lei 2/2013 [corpo] art. 15-A n.º 3 (vigor 2023-04-27) — odd size, 40 % members of the
profession, 40 % academics, 20 % co-opted. -/
def splitOk (n a b c : Nat) : Prop := a + b + c = n ∧ 10 * a = 4 * n ∧ 10 * b = 4 * n ∧ 10 * c = 2 * n

theorem supervision_split_iff (n : Nat) (hodd : n % 2 = 1) :
    (∃ a b c, splitOk n a b c) ↔ n % 10 = 5 := by
  constructor
  · intro ⟨a, b, c, h1, h2, h3, h4⟩; omega
  · intro h
    exact ⟨2 * (n / 5), 2 * (n / 5), n / 5, by unfold splitOk; omega⟩

/-- Source: Lei 140/2015 [anexo] art. 25-A n.º 2 (vigor 1900-01-01) 6/6/3; Lei 145/2015 [anexo]
art. 47-A n.º 2 (vigor 1900-01-01) 6/6/3; Lei 154/2015 [anexo] art. 34-A n.º 2 (vigor 1900-01-01) 2/2/1. -/
theorem councils_split : splitOk 15 6 6 3 ∧ splitOk 5 2 2 1 := by unfold splitOk; decide

/-! ## 6. Internal referendum -/

/-- Source: Lei 2/2013 [corpo] art. 21 n.º 5 (vigor 2023-04-27) = Lei 145/2015 [anexo] art. 26 n.º 3
(vigor 2024-04-01) = Lei 154/2015 [anexo] art. 81 n.º 1 (vigor 2024-04-01): binding if more than half
of the members vote, or if the proposal obtains more than 66 % with participation above 40 %.
`m` members, `v` voters, `y` yes votes. -/
def binding (m v y : Nat) : Prop := 2 * v > m ∨ (100 * y > 66 * v ∧ 100 * v > 40 * m)

theorem binding_yes_monotone (m v y : Nat) (h : binding m v y) : binding m (v + 1) (y + 1) := by
  unfold binding at *; omega

theorem binding_no_nonmonotone :
    binding 100 45 30 ∧ ¬ binding 100 48 30 ∧ binding 100 51 30 := by
  unfold binding; omega

/-- Through the second route, yes votes exceed 26,4 % of all members. -/
theorem route2_needs_yes_share (m v y : Nat) (h : binding m v y) (h1 : ¬ 2 * v > m) :
    10000 * y > 2640 * m := by
  unfold binding at h; omega

/-! ## 7. Disciplinary sanctions -/

/-- Source: Lei 140/2015 [anexo] art. 93 n.º 1 (vigor 2024-03-01): a) advertência; b) advertência
registada; c) multa 1 000–10 000 €; e) suspensão 30 dias–5 anos; f) expulsão. -/
inductive OrocSanction
  | adv | advReg | multa (c : Int) | susp (m : Nat) | expulsao

def OrocSanction.valid : OrocSanction → Prop
  | .multa c => 100000 ≤ c ∧ c ≤ 1000000
  | .susp m => 1 ≤ m ∧ m ≤ 60
  | _ => True

/-- Source: Lei 140/2015 [anexo] art. 93 n.º 2 (vigor 2024-03-01) — maximum inhibition (months) for
office-holding: up to 5 years for advertência registada / multa; always twice the suspension. -/
def orocInhibitionMax : OrocSanction → Nat
  | .advReg => 60
  | .multa _ => 60
  | .susp m => 2 * m
  | _ => 0

theorem oroc_inhibition_nonmonotone (c : Int) (m : Nat) (hm : m < 30) :
    orocInhibitionMax (.susp m) < orocInhibitionMax (.multa c) := by
  simp [orocInhibitionMax]; omega

theorem oroc_inhibition_exceeds_cap (m : Nat) (hm : 30 < m) (hv : (OrocSanction.susp m).valid) :
    orocInhibitionMax (.susp m) > 60 := by
  simp [orocInhibitionMax]; omega

/-- Source: Lei 140/2015 [anexo] art. 93 n.º 4 (vigor 2024-03-01) — fine of two to five times the amounts
received (`a`, cents). Overlap with the generic frame of n.º 1 c). -/
def orocSpecialFine (a c : Int) : Prop := 2 * a ≤ c ∧ c ≤ 5 * a

theorem oroc_special_fine_overlap_iff (a : Int) (ha : 0 ≤ a) :
    (∃ c, orocSpecialFine a c ∧ (OrocSanction.multa c).valid) ↔ 20000 ≤ a ∧ a ≤ 500000 := by
  simp only [orocSpecialFine, OrocSanction.valid]
  constructor
  · intro ⟨c, ⟨h1, h2⟩, h3, h4⟩; omega
  · intro h
    exact Exists.intro (max (2 * a) 100000) (by omega)

/-- Source: Lei 140/2015 [anexo] art. 93 n.º 7 (vigor 2024-03-01) — insurance breach: suspension ≥ 1
year, ≥ 3 years in reincidence; both fit in the 5-year frame of n.º 1 e). -/
theorem oroc_insurance_frames_fit (recid : Bool) :
    ∃ m, (OrocSanction.susp m).valid ∧ (if recid then 36 else 12) ≤ m := by
  refine Exists.intro 60 (And.intro ?_ ?_)
  · simp [OrocSanction.valid]
  · cases recid <;> simp

/-- Severity rank on the OROC ladder. -/
def OrocSanction.rank : OrocSanction → Nat
  | .adv => 0 | .advReg => 1 | .multa _ => 2 | .susp _ => 3 | .expulsao => 4

/-- Source: Lei 140/2015 [anexo] art. 106 (vigor 1900-01-01) — 6 months (advertência registada, multa,
censura), 3 years (suspensão), 5 years (expulsão); plain advertência not listed (`none`). -/
def orocSanctionPrescription : OrocSanction → Option Nat
  | .adv => none
  | .advReg => some 6
  | .multa _ => some 6
  | .susp _ => some 36
  | .expulsao => some 60

theorem oroc_prescription_gap :
    orocSanctionPrescription .adv = none ∧
    ∀ s : OrocSanction, 0 < s.rank → (orocSanctionPrescription s).isSome := by
  refine ⟨rfl, ?_⟩
  intro s h; cases s <;> simp_all [OrocSanction.rank, orocSanctionPrescription]

/-- Source: Lei 154/2015 [anexo] art. 190 n.º 1 (vigor 1900-01-01): advertência; repreensão registada;
multa até à alçada da Relação (triplo para pessoas coletivas); suspensão até 10 anos; interdição
definitiva. -/
inductive OsaeSanction
  | adv | repreensao | multa (c : Int) | susp (m : Nat) | interdicao

def OsaeSanction.valid (alcadaRel : Int) (coletiva : Bool) : OsaeSanction → Prop
  | .multa c => 0 < c ∧ c ≤ (if coletiva then 3 * alcadaRel else alcadaRel)
  | .susp m => 1 ≤ m ∧ m ≤ 120
  | _ => True

def OsaeSanction.rank : OsaeSanction → Nat
  | .adv => 0 | .repreensao => 1 | .multa _ => 2 | .susp _ => 3 | .interdicao => 4

/-- Source: Lei 154/2015 [anexo] art. 200 n.º 1 (vigor 1900-01-01) — 1, 1, 2, 3, 5 years. -/
def osaeSanctionPrescription : OsaeSanction → Nat
  | .adv => 12 | .repreensao => 12 | .multa _ => 24 | .susp _ => 36 | .interdicao => 60

theorem osae_prescription_monotone (s t : OsaeSanction) (h : s.rank ≤ t.rank) :
    osaeSanctionPrescription s ≤ osaeSanctionPrescription t := by
  cases s <;> cases t <;> simp_all [OsaeSanction.rank, osaeSanctionPrescription]

/-- Map OROC sanctions to their OSAE analogues (advertência registada ↦ repreensão registada,
expulsão ↦ interdição definitiva). -/
def toOsae : OrocSanction → OsaeSanction
  | .adv => .adv | .advReg => .repreensao | .multa c => .multa c | .susp m => .susp m
  | .expulsao => .interdicao

theorem osae_ge_oroc (s : OrocSanction) (p : Nat) (h : orocSanctionPrescription s = some p) :
    p ≤ osaeSanctionPrescription (toOsae s) := by
  cases s <;> simp_all [orocSanctionPrescription, osaeSanctionPrescription, toOsae] <;> omega

/-- Source: Lei 145/2015 [anexo] art. 130 n.º 1 c)–d) (vigor 1900-01-01) — two fine tiers: up to the
alçada of the comarca courts; between it and the alçada of the Relação (triple for legal persons). -/
def oaFineTier1 (ac c : Int) : Prop := 0 < c ∧ c ≤ ac
def oaFineTier2 (ac ar : Int) (coletiva : Bool) (c : Int) : Prop :=
  ac < c ∧ c ≤ (if coletiva then 3 * ar else ar)

theorem oa_fine_tiers_partition (ac ar c : Int) (h0 : 0 < ac) (h1 : ac < ar) (hc : 0 < c)
    (hc2 : c ≤ ar) : (oaFineTier1 ac c ∨ oaFineTier2 ac ar false c) ∧
      ¬ (oaFineTier1 ac c ∧ oaFineTier2 ac ar false c) := by
  unfold oaFineTier1 oaFineTier2; simp; omega

/-- Source: Lei 145/2015 [anexo] art. 136 n.º 2 a)–b) (vigor 1900-01-01) — single suspension for
concurrent infractions: at least the highest concrete one, at most their sum capped at 15 years. -/
def oaConcursoSuspLo (ss : List Nat) : Nat := maxL ss
def oaConcursoSuspHi (ss : List Nat) : Nat := min (sumL ss) 180

theorem oa_concurso_range_nonempty (ss : List Nat) (h : ∀ s ∈ ss, s ≤ 120) :
    oaConcursoSuspLo ss ≤ oaConcursoSuspHi ss := by
  unfold oaConcursoSuspLo oaConcursoSuspHi
  have := maxL_le_sumL ss
  have := maxL_le_of_all ss h
  omega

/-- Reading P (per sanction) of the expulsion trigger "mais de uma sanção concreta de suspensão com
duração superior a 15 anos": it can never fire for suspensions valid under art. 130 n.º 1 e)
(≤ 10 years). -/
theorem oa_concurso_dead_branch (ss : List Nat) (h : ∀ s ∈ ss, s ≤ 120) :
    ¬ ∃ s ∈ ss, s > 180 := by
  intro ⟨s, hs, h2⟩; have := h s hs; omega

/-- Reading S (the clause qualifies the *combined* duration of more than one suspension): the trigger
is live, e.g. two maximal 10-year suspensions. Only reading P makes the branch dead. -/
theorem oa_concurso_sum_reading_live :
    ∃ ss : List Nat, (∀ s ∈ ss, s ≤ 120) ∧ 2 ≤ ss.length ∧ sumL ss > 180 :=
  ⟨[120, 120], by decide, by decide, by decide⟩

theorem oa_concurso_exceeds_single_max : oaConcursoSuspHi [120, 120] > 120 := by decide

/-- Fines in concurrence: frame [max, min(sum, 2 × alçada da Relação)]. Non-empty for natural persons,
empty for a legal person whenever a maximal fine (3 × alçada) is in concurrence. -/
def oaConcursoFineHi (ar : Nat) (ms : List Nat) : Nat := min (sumL ms) (2 * ar)

theorem oa_concurso_multa_nonempty_natural (ar : Nat) (ms : List Nat) (h : ∀ m ∈ ms, m ≤ ar) :
    maxL ms ≤ oaConcursoFineHi ar ms := by
  unfold oaConcursoFineHi
  have := maxL_le_sumL ms; have := maxL_le_of_all ms h; omega

theorem oa_concurso_multa_empty_legal (ar : Nat) (har : 0 < ar) (ms : List Nat)
    (h : 3 * ar ∈ ms) : maxL ms > oaConcursoFineHi ar ms := by
  unfold oaConcursoFineHi
  have := le_maxL_of_mem ms h; omega

/-! ### Reincidence, accumulation, damage threshold (times in months) -/

/-- Source: Lei 145/2015 [anexo] art. 134 (vigor 1900-01-01) — new infraction before 5 years after the
end of the previous one. -/
def oaReinc (end1 t2 : Nat) : Prop := end1 < t2 ∧ t2 < end1 + 60

/-- Source: Lei 154/2015 [anexo] art. 191 n.º 3 c) (vigor 1900-01-01) — infraction before 5 years after
the previous conviction became final. -/
def osaeReinc (end1 conv1 t2 : Nat) : Prop := end1 < t2 ∧ t2 < conv1 + 60

/-- Source: Lei 154/2015 [anexo] art. 191 n.º 3 d) (vigor 1900-01-01) — another infraction committed
before the previous one was punished. -/
def osaeAcum (end1 conv1 t2 : Nat) : Prop := end1 < t2 ∧ t2 < conv1

theorem reinc_oa_imp_osae (end1 conv1 t2 : Nat) (hc : end1 ≤ conv1) (h : oaReinc end1 t2) :
    osaeReinc end1 conv1 t2 := by
  unfold oaReinc osaeReinc at *; omega

theorem reinc_osae_not_oa : ∃ end1 conv1 t2, end1 ≤ conv1 ∧ osaeReinc end1 conv1 t2 ∧ ¬ oaReinc end1 t2 :=
  ⟨0, 24, 70, by unfold osaeReinc oaReinc; omega⟩

theorem osae_double_counting (end1 conv1 t2 : Nat) (h1 : end1 < t2) (h2 : t2 < conv1) :
    osaeReinc end1 conv1 t2 ∧ osaeAcum end1 conv1 t2 := by
  unfold osaeReinc osaeAcum; omega

/-- Source: Lei 145/2015 [anexo] art. 133 g) (vigor 1900-01-01) "igual ou superior a metade da alçada
dos tribunais de Relação". -/
def oaDamageAggr (ar x : Nat) : Prop := 2 * x ≥ ar
/-- Source: Lei 154/2015 [anexo] art. 191 n.º 3 f) (vigor 1900-01-01) "excedam o valor de metade da
alçada dos tribunais da Relação". -/
def osaeDamageAggr (ar x : Nat) : Prop := 2 * x > ar

theorem damage_threshold_diverge (ar x : Nat) :
    (osaeDamageAggr ar x → oaDamageAggr ar x) ∧
    (oaDamageAggr ar x ∧ ¬ osaeDamageAggr ar x ↔ 2 * x = ar) := by
  unfold oaDamageAggr osaeDamageAggr; omega

/-! ### Qualified majorities -/

/-- Source: Lei 145/2015 [anexo] art. 140 n.º 1 (vigor 1900-01-01) — two thirds of the votes. -/
def oaTwoThirds (fav votes : Nat) : Prop := 3 * fav ≥ 2 * votes
/-- Source: Lei 154/2015 [anexo] art. 195 n.º 2 (vigor 1900-01-01) — two thirds of the members. -/
def osaeTwoThirds (fav members : Nat) : Prop := 3 * fav ≥ 2 * members

theorem osae_majority_imp_oa (fav votes members : Nat) (h : votes ≤ members)
    (h2 : osaeTwoThirds fav members) : oaTwoThirds fav votes := by
  unfold osaeTwoThirds oaTwoThirds at *; omega

theorem oa_majority_not_osae : ∃ fav votes members, votes ≤ members ∧ oaTwoThirds fav votes ∧
    ¬ osaeTwoThirds fav members := ⟨4, 6, 9, by unfold oaTwoThirds osaeTwoThirds; omega⟩

/-! ### Preventive suspension (months) -/

/-- Source: Lei 154/2015 [anexo] art. 205 n.º 3 (vigor 1900-01-01) — up to three months, renewable by
equal periods until the final decision. -/
def osaePreventiveOk (p : Nat) : Prop := ∃ k, p ≤ 3 * (k + 1)

/-- Source: Lei 145/2015 [anexo] art. 154 n.ºs 2–3 (vigor 1900-01-01) — six months plus six. -/
def oaPreventiveOk (p : Nat) : Prop := p ≤ 12

/-- Source: Lei 140/2015 [anexo] art. 103 n.º 1 (vigor 1900-01-01) — not more than 90 days. -/
def orocPreventiveOk (p : Nat) : Prop := p ≤ 3

theorem osae_preventive_unbounded (p : Nat) : osaePreventiveOk p ∧ (p > 120 → ¬ oaPreventiveOk p) :=
  ⟨⟨p, by omega⟩, by unfold oaPreventiveOk; omega⟩

/-- The initial 3-month period plus 40 renewals (123 months) already exceeds the 10-year maximum
suspension of 190.º n.º 1 d); 39 renewals (120 months) do not. (The only practical bound is the length
of the proceedings themselves, cf. `osae_proc_bound`.) -/
theorem osae_preventive_40_renewals :
    osaePreventiveOk (3 * (40 + 1)) ∧ 3 * (40 + 1) > 120 ∧ 3 * (39 + 1) ≤ 120 ∧
    ¬ oaPreventiveOk (3 * (40 + 1)) ∧ ¬ orocPreventiveOk (3 * (40 + 1)) := by
  unfold osaePreventiveOk oaPreventiveOk orocPreventiveOk; exact ⟨⟨40, by omega⟩, by decide⟩

/-! ### Prescription of the disciplinary procedure (months from the facts) -/

/-- Valid interruption schedule: instauração notified at `a`, acusação at `b`, each before the running
term (60 months) expired; suspension `s` ≤ `cap`.
Source: Lei 154/2015 [anexo] art. 184 n.ºs 1, 6, 7, 9 (vigor 1900-01-01) (cap 24);
Lei 145/2015 [anexo] art. 117 n.º 1, 118 n.º 2, 119 (vigor 1900-01-01) (cap 18). -/
def schedOk (cap a b s : Nat) : Prop := a < 60 ∧ a ≤ b ∧ b < a + 60 ∧ s ≤ cap

def plainDeadline (b s : Nat) : Nat := b + 60 + s

/-- Source: Lei 145/2015 [anexo] art. 117 n.º 5 (vigor 1900-01-01) — prescription always occurs when,
"desde o seu início", the normal term plus half (90 months) plus suspension elapsed.
Reading R1: início = start of the term (the facts, time 0). Reading R2: início = instauração (`a`). -/
def oaDeadlineR1 (b s : Nat) : Nat := min (plainDeadline b s) (90 + s)
def oaDeadlineR2 (a b s : Nat) : Nat := min (plainDeadline b s) (a + 90 + s)

theorem osae_proc_bound (a b s : Nat) (h : schedOk 24 a b s) : plainDeadline b s ≤ 202 := by
  unfold schedOk plainDeadline at *; omega

theorem osae_proc_bound_attained : schedOk 24 59 118 24 ∧ plainDeadline 118 24 = 202 := by
  unfold schedOk plainDeadline; decide

theorem oa_proc_bound_r1 (a b s : Nat) (h : schedOk 18 a b s) : oaDeadlineR1 b s ≤ 108 := by
  unfold schedOk oaDeadlineR1 plainDeadline at *; omega

theorem oa_proc_bound_r2 (a b s : Nat) (h : schedOk 18 a b s) : oaDeadlineR2 a b s ≤ 167 := by
  unfold schedOk oaDeadlineR2 plainDeadline at *; omega

theorem oa_r1_cap_binds : schedOk 18 59 118 18 ∧ oaDeadlineR1 118 18 < plainDeadline 118 18 := by
  unfold schedOk oaDeadlineR1 plainDeadline; decide

/-- Source: Lei 140/2015 [anexo] art. 105 n.ºs 1, 3 (vigor 1900-01-01) — two years, or the criminal
term if longer; Lei 145/2015 [anexo] art. 117 n.º 2 / Lei 154/2015 [anexo] art. 184 n.º 2: the same
rule with a five-year base. -/
def procTerm (base crime : Nat) : Nat := max base crime

theorem procTerm_oroc_le_oa (crime : Nat) : procTerm 24 crime ≤ procTerm 60 crime := by
  unfold procTerm; omega

/-! ### Return after exclusion; registers -/

/-- Earliest return to practice (months) after expulsion: Source: Lei 140/2015 [anexo] art. 111 n.º 1
(vigor 1900-01-01) (5 years); Lei 145/2015 [anexo] art. 176 n.º 1 a) (vigor 1900-01-01) and
Lei 154/2015 [anexo] art. 209 n.º 1 a) (vigor 1900-01-01) ("mais de 15 anos"). -/
def orocReturnAfterExpulsion : Nat := 60
def oaReturnAfterExpulsion : Nat := 181

/-- In OROC every valid suspension excludes for at most as long as an expulsion does — the maximal
suspension excludes exactly as long; in OA/OSAE every suspension is strictly shorter. -/
theorem exclusion_ladder (m : Nat) :
    ((OrocSanction.susp m).valid → m ≤ orocReturnAfterExpulsion) ∧
    (m ≤ 120 → m < oaReturnAfterExpulsion) ∧ (OrocSanction.susp 60).valid := by
  simp [OrocSanction.valid, orocReturnAfterExpulsion, oaReturnAfterExpulsion]; omega

/-- Source: Lei 154/2015 [anexo] art. 201 n.ºs 1, 4 (vigor 1900-01-01) — advertência not recorded
(`some 0`), repreensão and multa erased 5 years after compliance, suspension / interdiction never
(`none`). -/
def osaeRecord : OsaeSanction → Option Nat
  | .adv => some 0 | .repreensao => some 60 | .multa _ => some 60 | .susp _ => none
  | .interdicao => none

/-- `none` = permanent = +∞. -/
def leInf : Option Nat → Option Nat → Prop
  | _, none => True
  | none, some _ => False
  | some a, some b => a ≤ b

theorem osae_record_monotone (s t : OsaeSanction) (h : s.rank ≤ t.rank) :
    leInf (osaeRecord s) (osaeRecord t) := by
  cases s <;> cases t <;> simp_all [OsaeSanction.rank, osaeRecord, leInf]

/-- Source: Lei 145/2015 [anexo] art. 175 (vigor 1900-01-01) — every sanction except expulsion is
cancelled 10 years after its extinction. -/
def oaRecordSusp : Option Nat := some 120

theorem record_divergence (m : Nat) : osaeRecord (.susp m) = none ∧ oaRecordSusp = some 120 := ⟨rfl, rfl⟩

/-! ### Unpaid fees -/

/-- Source: Lei 2/2013 [corpo] art. 18 n.º 4 (vigor 2023-04-27) — suspension for unpaid fees only if
culpable and lasting more than 12 months. The fees are unpaid since the day `since`, and the 12
months end on the corresponding day: more than 12 from the next one on. Same text: Lei 145/2015
[anexo] art. 140 n.º 4 (vigor 1900-01-01); Lei 154/2015 [anexo] art. 110 n.º 1 d) (vigor
1900-01-01). -/
def lappQuotaSusp (culpable : Bool) (since today : Date) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths since 12 < today
def oaQuotaSusp (culpable : Bool) (since today : Date) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths since 12 < today
def osaeQuotaSusp (culpable : Bool) (since today : Date) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths since 12 < today

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : ¬ lappQuotaSusp true ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ ∧
    lappQuotaSusp true ⟨2025, 1, 10⟩ ⟨2026, 1, 11⟩ := by
  unfold lappQuotaSusp
  decide

/-- Source: Lei 140/2015 [anexo] art. 93 n.º 3 (vigor 2024-03-01) — breach of art. 68 (fees): sanction
not above a fine. -/
def orocQuotaSusp (_culpable : Bool) (_since _today : Date) : Prop := False

theorem oroc_quota_stricter (c : Bool) (s t : Date) (h : Law.Prazos.addMonths s 12 < t) :
    (orocQuotaSusp c s t → lappQuotaSusp c s t) ∧
      (lappQuotaSusp true s t ∧ ¬ orocQuotaSusp true s t) :=
  ⟨fun h => h.elim, ⟨rfl, h⟩, id⟩

theorem oa_osae_quota_match (c : Bool) (s t : Date) :
    (oaQuotaSusp c s t ↔ lappQuotaSusp c s t) ∧ (osaeQuotaSusp c s t ↔ lappQuotaSusp c s t) :=
  ⟨Iff.rfl, Iff.rfl⟩

/-! ## 8. Professional stages (months) -/

/-- Source: Lei 2/2013 [corpo] art. 8 n.º 2 a) (vigor 2023-04-27) — at most 12 months, 18 in exceptional
cases, unless a longer term results from EU law. -/
def lappStageOk (exceptional euLaw : Bool) (d : Nat) : Prop :=
  euLaw = true ∨ d ≤ (if exceptional then 18 else 12)

/-- Source: Lei 145/2015 [anexo] art. 195 n.ºs 2, 7, 8 (vigor 1900-01-01) — 18 months from inscription
to the aggregation exam; suspension up to 6 months (time not counted); extension up to 6 months. -/
def oaStageCounted (ext : Nat) : Nat := 18 + ext

theorem oa_stage_counted_max (ext susp : Nat) (he : ext ≤ 6) (hs : susp ≤ 6) :
    oaStageCounted ext ≤ 24 ∧ oaStageCounted ext + susp ≤ 30 := by
  unfold oaStageCounted; omega

theorem oa_prorrogacao_breaches_lapp (ext : Nat) (h : 0 < ext) (b : Bool) :
    ¬ lappStageOk b false (oaStageCounted ext) := by
  unfold lappStageOk oaStageCounted; cases b <;> simp <;> omega

/-- Source: Lei 154/2015 [anexo] art. 156 n.º 4 (vigor 2024-04-01) and art. 163 n.º 4 (vigor 2024-04-01)
— maximum 12 months (solicitador and agente de execução). -/
theorem osae_stage_ok (d : Nat) (h : d ≤ 12) : lappStageOk false false d := by
  unfold lappStageOk; simp; omega

/-- Source: Lei 140/2015 [anexo] art. 157 n.º 2 (vigor 1900-01-01) — at least three years, ≥ 700 h a
year, at least two thirds with a patrono. The reduction to 1–2 years of n.º 4 (experienced trainees)
and the dispensation of n.º 5 are not modelled: a reduced 12-month stage would satisfy Lei 2/2013. -/
def orocStageOk (d patrono : Nat) : Prop := 36 ≤ d ∧ 3 * patrono ≥ 2 * d ∧ patrono ≤ d

theorem oroc_stage_needs_eu_exception (d p : Nat) (h : orocStageOk d p) (b : Bool) :
    ¬ lappStageOk b false d ∧ lappStageOk b true d ∧ 24 ≤ p := by
  unfold orocStageOk lappStageOk at *
  refine ⟨?_, by simp, by omega⟩
  cases b <;> simp <;> omega

/-- Source: Lei 140/2015 [anexo] art. 158 n.º 4 (vigor 1900-01-01) — interruptions of at least six months
each, at most two years in total. -/
def orocInterruptionsOk (l : List Nat) : Prop := (∀ x ∈ l, 6 ≤ x) ∧ sumL l ≤ 24

theorem sumL_ge_len_mul (l : List Nat) (k : Nat) (h : ∀ x ∈ l, k ≤ x) : l.length * k ≤ sumL l := by
  induction l with
  | nil => simp [sumL]
  | cons x xs ih =>
    have hx := h x (by simp)
    have := ih (fun y hy => h y (by simp [hy]))
    simp only [sumL, List.length_cons, Nat.succ_mul]; omega

theorem oroc_interruptions_at_most_four (l : List Nat) (h : orocInterruptionsOk l) : l.length ≤ 4 := by
  obtain ⟨h1, h2⟩ := h
  have := sumL_ge_len_mul l 6 h1
  omega

/-- Source: Lei 140/2015 [anexo] art. 159 n.º 9 (vigor 2024-03-01); Lei 154/2015 [anexo] art. 156 n.º 9
and art. 163 n.º 12 (vigor 2024-04-01) — pay not below RMMG + 25 % (exact: 4 × pay ≥ 5 × RMMG). -/
def stagePayOk (rmmg pay : Int) : Prop := 4 * pay ≥ 5 * rmmg

/-- Source: Lei 154/2015 [anexo] art. 83 n.º 1 (vigor 2024-04-01) — monthly fee 5 % RMMG + 1 % per
professional activity (`k` colleges), in milli-percent units (`Law.scaled`). -/
def osaeQuota (rmmg : Int) (k : Nat) : Int := Law.scaled rmmg (5000 + 1000 * (k : Int))

/-- A member's fee never exceeds 7 % of any lawful OSAE stage pay when enrolled in at most two
colleges (fee(2) = 7 % RMMG ≤ 7 % of pay, since pay ≥ 1,25 RMMG ≥ RMMG). -/
theorem osae_quota_vs_stage_pay (rmmg pay : Int) (k : Nat) (hk : k ≤ 2) (hr : 0 ≤ rmmg)
    (hp : stagePayOk rmmg pay) : osaeQuota rmmg k ≤ Law.scaled pay 7000 := by
  unfold osaeQuota stagePayOk Law.scaled at *
  have hk' : (k : Int) ≤ 2 := by omega
  have : rmmg * (5000 + 1000 * (k : Int)) ≤ rmmg * 7000 := by
    apply Int.mul_le_mul_of_nonneg_left _ hr; omega
  omega

/-! ## 9. Electoral calendars -/

/-- Source: Lei 145/2015 [anexo] art. 12 n.º 1 (vigor 2024-04-01) (candidacies until 30 September) and
art. 13 n.º 1 (vigor 2024-04-01) (election between 15 and 30 November). -/
theorem oa_candidacy_gap (y d : Nat) (h1 : 15 ≤ d) (h2 : d ≤ 30) :
    Date.toDays ⟨y, 11, d⟩ - Date.toDays ⟨y, 9, 30⟩ = d + 31 ∧
    46 ≤ d + 31 ∧ d + 31 ≤ 61 := by
  refine ⟨?_, by omega, by omega⟩
  simp [Date.toDays]; omega

/-- Source: Lei 145/2015 [anexo] art. 10 n.º 6 (vigor 2024-04-01) — runoff until the 20th day after the
first vote; with art. 10 n.º 1 (three civil years) the runoff always precedes 1 January. -/
theorem oa_runoff_before_new_term (y d : Nat) (h1 : 15 ≤ d) (h2 : d ≤ 30) :
    Date.toDays ⟨y, 11, d⟩ + 20 < Date.toDays ⟨y + 1, 1, 1⟩ := by
  simp [Date.toDays]; omega

/-- Source: Lei 140/2015 [anexo] art. 20 n.ºs 4, 6 (vigor 2024-03-01) — November election, mandate from
1 January; results within 3 days, new assembly for unelected organs within 30 days. -/
theorem oroc_second_assembly_spill (y d : Nat) (h1 : 1 ≤ d) (h2 : d ≤ 30) :
    Date.toDays ⟨y, 11, d⟩ + 3 + 30 ≥ Date.toDays ⟨y + 1, 1, 1⟩ ↔ 29 ≤ d := by
  simp [Date.toDays]; omega

/-! ## 10. OROC art. 54 — partner rotation in public-interest entities (years) -/

/-- A block: `on` years of service as key partner, then `off` years away. -/
structure Block where
  on : Nat
  off : Nat

def served : List Block → Nat
  | [] => 0
  | b :: bs => b.on + served bs

def span : List Block → Nat
  | [] => 0
  | b :: bs => b.on + b.off + span bs

/-- Source: Lei 140/2015 [anexo] art. 54 n.º 2 (vigor 2022-01-30) — reading A: runs ≤ 7 years and
the 3-year cooling-off only after a run that reached 7 years. -/
def rotationA (l : List Block) : Prop := ∀ b ∈ l, b.on ≤ 7 ∧ 1 ≤ b.off ∧ (b.on = 7 → 3 ≤ b.off)

/-- Reading B: "sete anos, a contar da sua primeira designação" — a re-designation before a 3-year
break continues the same count, so each episode (span from first designation, gaps included) is
≤ 7 years and episodes are separated by ≥ 3 years. -/
def rotationB (l : List Block) : Prop := ∀ b ∈ l, b.on ≤ 7 ∧ 3 ≤ b.off

theorem rotationB_share (l : List Block) (h : rotationB l) : 10 * served l ≤ 7 * span l := by
  induction l with
  | nil => simp [served, span]
  | cons b bs ih =>
    have hb := h b (by simp)
    have := ih (fun x hx => h x (by simp [hx]))
    simp only [served, span]; omega

theorem rotationA_circumvention (k : Nat) :
    rotationA (List.replicate k ⟨6, 1⟩) ∧ served (List.replicate k ⟨6, 1⟩) = 6 * k ∧
    span (List.replicate k ⟨6, 1⟩) = 7 * k ∧ (1 ≤ k → 10 * (6 * k) > 7 * (7 * k)) := by
  refine ⟨?_, ?_, ?_, by omega⟩
  · intro b hb; simp [List.mem_replicate] at hb; rw [hb.2]; simp
  · induction k with
    | zero => rfl
    | succ n ih => simp only [List.replicate_succ, served]; rw [ih]; omega
  · induction k with
    | zero => rfl
    | succ n ih => simp only [List.replicate_succ, span]; rw [ih]; omega

/-- Source: Lei 140/2015 [anexo] art. 54 n.º 3 (vigor 2022-01-30) — initial EIP mandate ≥ 2 years,
total ≤ 10 years. Any engagement longer than 7 years forces a key-partner change (n.º 2). -/
def eipEngagementOk (initial total : Nat) : Prop := 2 ≤ initial ∧ initial ≤ total ∧ total ≤ 10

theorem eip_partner_change (initial total : Nat) (h : eipEngagementOk initial total)
    (hp : 7 < total) : ∀ partnerYears, partnerYears ≤ 7 → partnerYears < total := by
  intro p hp'; omega

/-! ## 11. OROC art. 17 — quorum with proxies -/

/-- Source: Lei 140/2015 [anexo] art. 15 n.º 1 (vigor 1900-01-01) (45 members) and art. 17 n.ºs 2, 4
(vigor 2024-03-01) — more than half present; each member may represent at most three others.
Reading "represented members count": `p` present, `r` represented. -/
def proxyQuorum (p : Nat) : Prop := ∃ r, r ≤ 3 * p ∧ p + r ≤ 45 ∧ 2 * (p + r) > 45

theorem proxy_quorum_iff (p : Nat) (hp : p ≤ 45) : proxyQuorum p ↔ 6 ≤ p := by
  constructor
  · intro ⟨r, h1, h2, h3⟩; omega
  · intro h; exact ⟨min (3 * p) (45 - p), by omega, by omega, by omega⟩

def physicalQuorum (p : Nat) : Prop := 2 * p > 45

theorem physical_quorum_iff (p : Nat) : physicalQuorum p ↔ 23 ≤ p := by
  unfold physicalQuorum; omega

/-! ## 12. OSAE art. 174 — bond of the agentes de execução -/

/-- Source: Lei 154/2015 [anexo] art. 174 n.º 1 (vigor 1900-01-01) — more than 1 000 cases received a
year or more than 2 000 pending. -/
def caucaoDue (e p : Nat) : Prop := e > 1000 ∨ p > 2000

/-- n.º 3 "número de processos que ultrapasse algum dos limites": max-reading and sum-reading. -/
def excessMax (e p : Nat) : Nat := max (e - 1000) (p - 2000)
def excessSum (e p : Nat) : Nat := (e - 1000) + (p - 2000)

theorem caucao_trigger_iff (e p : Nat) : caucaoDue e p ↔ excessMax e p > 0 := by
  unfold caucaoDue excessMax; omega

theorem caucao_readings_differ (e p : Nat) :
    excessMax e p ≤ excessSum e p ∧ (excessMax e p < excessSum e p ↔ e > 1000 ∧ p > 2000) := by
  unfold excessMax excessSum; omega

theorem excessMax_monotone (e e' p p' : Nat) (he : e ≤ e') (hp : p ≤ p') :
    excessMax e p ≤ excessMax e' p' := by
  unfold excessMax; omega

/-- Bond in cents: excess × factor (hundredths of UC, between 15 and 50) × UC.
Source: Lei 154/2015 [anexo] art. 174 n.º 3 (vigor 1900-01-01). -/
def caucao (excess factor uc : Nat) : Nat := excess * factor * uc / 100

/-- Source: Lei 154/2015 [anexo] art. 174 n.º 2 (vigor 1900-01-01) — a society: cases divided by the
number of partners above either limit (exact-quotient reading: total > limit × partners). -/
def societyDue (n e p : Nat) : Prop := e > 1000 * n ∨ p > 2000 * n

theorem society_pooling_avoids_caucao :
    ∃ n e1 e2, n = 2 ∧ caucaoDue e1 0 ∧ ¬ societyDue n (e1 + e2) 0 :=
  ⟨2, 1500, 400, rfl, by unfold caucaoDue; omega, by unfold societyDue; omega⟩

/-! ## 13. OA art. 30 — congress delegates -/

/-- Source: Lei 145/2015 [anexo] art. 30 n.º 2 (vigor 1900-01-01) "pelo menos, um delegado por cada
100 advogados" — floor reading vs ceiling reading of the minimum number of delegates. -/
def delegatesFloor (n : Nat) : Nat := n / 100
def delegatesCeil (n : Nat) : Nat := (n + 99) / 100

theorem delegates_readings (n : Nat) :
    (delegatesFloor n = delegatesCeil n ↔ n % 100 = 0) ∧ (0 < n → n < 100 → delegatesFloor n = 0) := by
  unfold delegatesFloor delegatesCeil; omega

end Law.Profissoes.Ordens
