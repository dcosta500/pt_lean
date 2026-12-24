import Law.Common

/-!
# Código Civil — ausência, pessoas colectivas, invalidade, responsabilidade civil, privilégios
# creditórios, sociedade civil, locação (resto), preferência e condomínio

## What is formalized (all `DL 47344/1966 [anexo]`, consolidated text read from `data/dre.sqlite3`)
Only articles **not** already cited by `Law/Civil/*.lean` (or other `Law/` modules) are transcribed;
where a theorem needs an already-formalized rule (art. 114.º, 309.º) it is re-stated locally with
its Source line.
* **Ausência**: arts. 99.º (2 / 5 years), 111.º (fruição: ⅓ reserved), 112.º–113.º (termination),
  re-stated 114.º n.ºs 1–2.
* **Pessoas colectivas / associações**: arts. 162.º (odd boards), 164.º n.º 2 (no abstention),
  171.º (quorum, casting vote), 173.º n.º 2 (⅕ requisition), 175.º n.ºs 1–5 (quorum and the three
  majorities), 176.º (conflict of interest, "voto essencial"), 178.º (6 months; standing),
  183.º n.º 1 (30 days), 188.º n.º 1 (180 days), 197.º n.º 1 (1 year), 198.º n.º 2 (pro rata).
* **Invalidade**: arts. 287.º n.ºs 1–2, 291.º n.ºs 1–3.
* **Responsabilidade civil**: art. 498.º n.ºs 1–3 (with art. 309.º re-stated).
* **Privilégios creditórios**: arts. 734.º, 736.º, 737.º, 739.º–744.º, 745.º, 746.º, 747.º, 748.º,
  749.º, 750.º, 751.º.
* **Compra e venda / doação**: arts. 877.º n.º 2, 890.º n.º 1, 891.º n.º 2, 930.º–931.º, 976.º.
* **Sociedade**: arts. 985.º n.º 4, 992.º n.ºs 1, 2, 4, 994.º, 1001.º n.º 2, 1002.º n.ºs 1, 3,
  1005.º n.ºs 1, 3, 1007.º d), 1018.º n.ºs 1–2, 1021.º n.º 3.
* **Locação (rest)**: arts. 1062.º, 1072.º, 1081.º n.º 4, 1084.º n.ºs 3–5, 1087.º, 1091.º n.ºs 1 a),
  3–4, 1106.º n.º 5, 1107.º n.º 1, 1113.º n.º 1, 1053.º.
* **Preferência**: arts. 1409.º n.ºs 1, 3, 1410.º n.º 1 (with 1091.º n.º 3).
* **Condomínio**: arts. 1431.º n.ºs 1, 4, 1432.º n.ºs 9–11, 1433.º n.ºs 1–4, 1435.º n.º 4,
  1436.º q).

Units: money in cents (`Nat`), time in days (`Nat`). Periods the Code states in months/years are
converted by a calendar parameter `Cal` whose admissible ranges (`Cal.ok`) are the minimal/maximal
lengths of such spans under art. 279.º c) in the proleptic Gregorian calendar (computed outside Lean
over a full 400-year cycle: 1 m ∈ [28,31], 3 m ∈ [89,92], 6 m ∈ [181,184], 1 a ∈ [365,366],
2 a ∈ [730,731], 3 a ∈ [1095,1096], 5 a ∈ [1825,1827], 20 a ∈ [7304,7305]); every theorem about
them holds for *all* calendars in these ranges. With no dates, the end of the periods to sue (178.º,
287.º, 291.º, 877.º, 976.º, 1410.º and 1433.º n.º 4) is the nominal one: 279.º e) and 296.º, which
pass it from a Sunday, a holiday or the judicial holidays, are not applied.

## FINDINGS
Ausência
* `declare_implies_justify`, `same_threshold_iff`: whenever presumed death may be declared (114.º)
  the absence could already be justified (99.º); the two thresholds coincide for every elapsed time
  **iff** the absent left a representative, had completed 80 and is past majority + 5 years — then
  the curadoria definitiva phase can be skipped entirely (consistent with 114.º n.º 3).
Associações
* `casting_vote_needed_iff`: with 164.º n.º 2 (no abstention) a tie in a quorate board (171.º) is
  possible iff the board has ≥ 2 members; `full_odd_board_no_tie`: with the odd boards of 162.º and
  full attendance a tie never occurs, so the president's casting vote only matters with absences.
* `dissolve_imp_amend`, `amend_imp_ordinary`, `dissolve_imp_quorum`: the majorities of 175.º form a
  chain n.º 4 ⇒ n.º 3 ⇒ n.º 2, and a dissolution majority guarantees the first-call quorum.
  `ordinaryA_imp_B`, `readings_differ`: "maioria absoluta de votos dos associados presentes" read
  as "> ½ of those present" is strictly stronger than "> ½ of votes cast" (abstentions count against).
* `first_call_ordinary_gt_quarter`, `first_call_ordinary_tight`: at a first call an ordinary
  deliberation needs > ¼ of *all* associates, and that bound is attained up to rounding
  (4·yes ≤ total + 5);
  `first_call_amend_ge_3_8`, `first_call_amend_tight`: a statute amendment needs ≥ ⅜ of all.
* `essB_imp_essA`, `ess_readings_differ`: art. 176.º n.º 2 "voto essencial": removing the
  impeded vote but keeping its holder in the count of those present (A) makes strictly more
  deliberations anuláveis than removing the holder too (B).
* `standing178_literal_incoherent`: reading "associado que não tenha votado a deliberação" as "did
  not take part in the vote" denies standing to an associate who voted *against* but grants it to an
  abstainer; of the two readings only "did not vote in favour" (= 1433.º n.º 1, `standing1433_eq_A`)
  is monotone in the degree of opposition.
Invalidade
* `annul_window_meets_291_iff`, `third_protected_when_late`: a party who can only act once the vice
  ceases (287.º n.º 1) can still defeat registered good-faith third parties (291.º n.º 2) iff the vice
  ceases within 3 years of the contract; otherwise the 287.º action is alive but useless against them.
Responsabilidade civil (498.º)
* `end498_le_ordinary`; `readingA_never_shortens`; `readingB_shortens_iff`: for n.º 3 ("prazo mais
  longo" of a crime), counting the criminal period from knowledge never shortens the civil period,
  whereas counting it from the fact shortens it exactly when knowledge came later than
  (P − 3 years) after the fact — so the "longer" period can be shorter; only reading A is coherent.
Privilégios creditórios
* `mobRank_injective`, `prefersMob_trans`, `prefersMob_total`, `mob747_sorted`: 746.º + 747.º
  (with 737.º's internal order) define a strict total order on the 11 mobiliary privilege classes;
  `trabalho_last`: *within the Civil Code* workers' credits (737.º n.º 1 d)) rank last (Código do
  Trabalho art. 333.º n.º 2 overrides this; not modelled); same for immobiliary (746.º, 748.º).
* `waterfall_sum`, `waterfall_append`, `waterfall_priority`, `waterfall_full`, `waterfall_mono`:
  the 745.º payment procedure pays exactly min(assets, claims), a lower class gets anything only if
  every higher class is paid in full, and every class's payment is monotone in the assets.
* `shares_sum_le`, `shares_deficit`: the 745.º n.º 2 rateio (also 198.º n.º 2, 1409.º n.º 3) with
  floored cents never pays more than the amount and loses < 1 cent per creditor.
* `tax_window_shift`: postponing the penhora by one year loses exactly the oldest inscription year
  (736.º n.º 1 / 744.º n.º 1).
* `third750_order_sensitive`, `imob751_date_free`, `geral749_never`: against third-party rights, a
  special mobiliary privilege depends on dates (746.º justice privileges excepted, not modelled), a
  special immobiliary one never does, a general one never prevails.
Sociedade
* `partilha_sum`: 1018.º n.º 2 distributes exactly the remaining assets; `partilha_continuous`: no
  cliff between the deficit and surplus branches; `partilha_mono`: monotone in assets;
  `partilha_nonneg_of_prop`: under the default rule of 992.º n.º 1 (loss shares ∝ entries) nobody
  gets a negative share, but `partilha_negative_example`: with equal loss shares and unequal entries
  1018.º n.º 2 assigns a *negative* amount of "activo existente" — 1018.º is incomplete for
  non-proportional loss clauses (the gap is filled only by 1016.º n.º 2-style calls).
* `exit_cliff`: 1002.º n.º 1 — a partner in a company fixed for 31 years may exit ad nutum, one in a
  30-year company may not. `exit1002_bounds`, `exit1002_mono`: effective date is max(end of social
  year, communication + 3 months).
* `single_vote_excludes_iff`: under 1005.º n.º 1 (with n ≥ 2 partners) a single vote excludes a
  partner iff there are exactly 2 partners — n.º 3 (court for 2-partner companies) covers exactly the unilateral case.
* `dissent976_min_redundant`: in 976.º n.º 1 "desde o facto … ou desde que o doador teve
  conhecimento" the knowledge clause is dead under the "earliest" reading; only "latest" gives it
  effect (immediate from `f ≤ k`; recorded as an interpretive remark, not a deep result).
Locação
* `cures_le_one`: 1084.º n.ºs 3–4 — over any sequence of resolutions, at most one is neutralized
  by payment (a sanity check: the once-only rule is built into `cureEffective`).
* `n5_condition_redundant`: 1106.º n.º 5's "nos seis meses anteriores" is implied by the rule
  "remain ≥ 6 months from death": the result is max(end, death + 6 m) for every death before the end.
* `showing_week`: 1081.º n.º 4 imposes exactly 18 hours of showings in *every* 7-day window.
* `sublet_total_le`: 1062.º caps the total sub-rent of any partition of the premises at 120 %.
* `military_extends`: 1072.º n.º 2 b) moves the non-use limit from 1 to 2 years, not beyond.
Condomínio (1433.º)
* `present_EA_shortens`: for a present condómino, asking for the extraordinary assembly (n.º 2)
  makes the action deadline ≤ 50 days < 60 — using the remedy *shortens* the period;
  `absent_EA_longer_iff`: for an absent one it can lengthen it beyond 60 days iff the communication
  arrived after day 10.
Orderings
* `caducidade_chain`: for every admissible calendar, 1433.º (60 d) < 188.º (180 d) < 178.º (6 m) <
  287.º (1 a) < 498.º (3 a) < 309.º (20 a); `d180_lt_six_months`: 188.º's 180 days is always shorter
  than "seis meses".

## Left out
Purely qualitative provisions (157.º–161.º, 163.º, 165.º–170.º, 172.º, 174.º, 177.º, 179.º–182.º,
184.º–187.º, 189.º–196.º, 199.º–201.º; 288.º–290.º; 733.º, 735.º, 738.º, 752.º–753.º; most of
874.º–1021.º and 1022.º–1063.º), revoked 971.º–973.º, the procedural parts of 1433.º n.ºs 5–6 and
1437.º–1438.º. The criminal prescription periods (CP art. 118.º) enter 498.º n.º 3 only as a
parameter `P`.
-/

namespace Law.Civil.Obrigacoes2

/-! ## 0. Calendar parameter and generic helpers -/

/-- Lengths in days of the month/year spans used by the Code (art. 279.º c) counting). -/
structure Cal where
  m1 : Nat
  m3 : Nat
  m6 : Nat
  y1 : Nat
  y2 : Nat
  y3 : Nat
  y5 : Nat
  y20 : Nat

/-- Admissible Gregorian ranges (min/max over a 400-year cycle, computed outside Lean). -/
def Cal.ok (c : Cal) : Prop :=
  28 ≤ c.m1 ∧ c.m1 ≤ 31 ∧ 89 ≤ c.m3 ∧ c.m3 ≤ 92 ∧ 181 ≤ c.m6 ∧ c.m6 ≤ 184 ∧
  365 ≤ c.y1 ∧ c.y1 ≤ 366 ∧ 730 ≤ c.y2 ∧ c.y2 ≤ 731 ∧ 1095 ≤ c.y3 ∧ c.y3 ≤ 1096 ∧
  1825 ≤ c.y5 ∧ c.y5 ≤ 1827 ∧ 7304 ≤ c.y20 ∧ c.y20 ≤ 7305

/-- Plain recursive sum (easier induction than `List.sum`). -/
def sumN : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumN xs

/-! ## 1. Ausência (arts. 99.º–121.º) -/

/-- Months without news after which justificação da ausência may be requested.
Source: DL 47344/1966 [anexo] art. 99 (vigor 1900-01-01) "Decorridos dois anos sem se saber do
ausente, se este não tiver deixado representante legal nem procurador bastante, ou cinco anos, no
caso contrário". -/
def justif99 (hasRep : Bool) : Nat := if hasRep then 60 else 24

def canJustify (hasRep : Bool) (monthsNoNews : Nat) : Prop := justif99 hasRep ≤ monthsNoNews

/-- Re-stated (formalized in `Law/Idades/Ages.lean`).
Source: DL 47344/1966 [anexo] art. 114 n.ºs 1–2 (vigor 1900-01-01) "Decorridos dez anos …, ou
passados cinco anos, se entretanto o ausente houver completado oitenta anos" ; "não será proferida
antes de haverem decorrido cinco anos sobre a data em que o ausente … atingiria a maioridade".
`ageMonths` is the age the absent would now have. -/
def canDeclare (completed80 : Bool) (monthsNoNews ageMonths : Nat) : Prop :=
  (if completed80 then 60 else 120) ≤ monthsNoNews ∧ (18 + 5) * 12 ≤ ageMonths

theorem declare_implies_justify (rep c80 : Bool) (m a : Nat) :
    canDeclare c80 m a → canJustify rep m := by
  unfold canDeclare canJustify justif99
  cases rep <;> cases c80 <;> simp <;> omega

/-- The two thresholds coincide for every elapsed time iff representative + 80 years + past
majority + 5: only then is there no window for a curadoria definitiva. -/
theorem same_threshold_iff (rep c80 : Bool) (a : Nat) :
    (∀ m, canJustify rep m ↔ canDeclare c80 m a) ↔ (rep = true ∧ c80 = true ∧ 276 ≤ a) := by
  constructor
  · intro h
    have h1 := (h 200).1
    have h2 := (h 24).1
    have h3 := (h 60).1
    unfold canJustify canDeclare justif99 at *
    cases rep <;> cases c80 <;> simp at * <;> omega
  · rintro ⟨rfl, rfl, ha⟩ m
    unfold canJustify canDeclare justif99
    simp; omega

/-- Share of the net income (in thirds of a cent) kept by a definitive curator.
Source: DL 47344/1966 [anexo] art. 111 n.ºs 1–2 (vigor 1900-01-01) "Os ascendentes, os
descendentes e o cônjuge … têm direito … à totalidade dos frutos" ; "Os curadores definitivos não
abrangidos … devem reservar para o ausente um terço dos rendimentos líquidos". -/
def curatorKeeps3 (family : Bool) (net : Nat) : Nat := if family then 3 * net else 2 * net
def absentReserve3 (family : Bool) (net : Nat) : Nat := if family then 0 else net

theorem fruits_partition (f : Bool) (net : Nat) :
    curatorKeeps3 f net + absentReserve3 f net = 3 * net := by
  cases f <;> simp [curatorKeeps3, absentReserve3] <;> omega

/-- Causes of termination of the curadoria definitiva.
Source: DL 47344/1966 [anexo] art. 112 a)-d) (vigor 1900-01-01). -/
inductive Termo112 | regresso | noticia | morteCerta | mortePresumida
  deriving DecidableEq, Repr

/-- Restitution to the absent on request only in a) and b).
Source: DL 47344/1966 [anexo] art. 113 n.º 1 (vigor 1900-01-01) "Nos casos previstos nas alíneas
a) e b) do artigo anterior, os bens do ausente ser-lhe-ão entregues logo que ele o requeira". -/
def restituteToAbsent : Termo112 → Bool
  | .regresso | .noticia => true
  | _ => false

/-! ## 2. Pessoas colectivas (arts. 157.º–201.º) -/

/-- Source: DL 47344/1966 [anexo] art. 162 (vigor 2012-07-14) "um órgão colegial de administração
constituído por um número ímpar de titulares". -/
def boardOk (n : Nat) : Prop := n % 2 = 1

/-- Quorum of the board / conselho fiscal.
Source: DL 47344/1966 [anexo] art. 171 n.º 1 (vigor 1900-01-01) "só podem deliberar com a presença
da maioria dos seus titulares". -/
def quorum171 (n present : Nat) : Prop := n < 2 * present ∧ present ≤ n

/-- Decision with casting vote; abstention is forbidden (164.º n.º 2), so `yes + no = present`.
Source: DL 47344/1966 [anexo] art. 171 n.º 2 (vigor 1900-01-01) "maioria de votos dos titulares
presentes, tendo o presidente, além do seu voto, direito a voto de desempate";
art. 164 n.º 2 (vigor 1900-01-01) "não podem abster-se de votar". -/
def passes171 (yes no : Nat) (presidentYes : Bool) : Prop :=
  no < yes ∨ (yes = no ∧ presidentYes = true)

/-- A tie in a quorate board is possible iff the board has at least two members. -/
theorem casting_vote_needed_iff (n : Nat) :
    (∃ p y, quorum171 n p ∧ 0 < p ∧ y + y = p) ↔ 2 ≤ n := by
  unfold quorum171
  constructor
  · rintro ⟨p, y, ⟨h1, h2⟩, h3, h4⟩; omega
  · intro h
    by_cases he : n % 2 = 0
    · exact ⟨n, n / 2, ⟨by omega, by omega⟩, by omega, by omega⟩
    · exact ⟨n - 1, (n - 1) / 2, ⟨by omega, by omega⟩, by omega, by omega⟩

theorem full_odd_board_no_tie (n yes no : Nat) (hb : boardOk n) (h : yes + no = n) :
    yes ≠ no := by unfold boardOk at hb; omega

/-- Source: DL 47344/1966 [anexo] art. 173 n.º 2 (vigor 1900-01-01) "requerida … por um conjunto de
associados não inferior à quinta parte da sua totalidade". -/
def requisition173 (group total : Nat) : Prop := total ≤ 5 * group

/-- Source: DL 47344/1966 [anexo] art. 175 n.º 1 (vigor 1900-01-01) "não pode deliberar, em primeira
convocação, sem a presença de metade, pelo menos, dos seus associados". -/
def quorum175 (present total : Nat) : Prop := total ≤ 2 * present

/-- Reading A of n.º 2: more than half of the associates present.
Source: DL 47344/1966 [anexo] art. 175 n.º 2 (vigor 1900-01-01) "maioria absoluta de votos dos
associados presentes". -/
def ordinaryA (yes present : Nat) : Prop := present < 2 * yes

/-- Reading B of n.º 2: more votes for than against (abstentions neutral). -/
def ordinaryB (yes no : Nat) : Prop := no < yes

/-- Source: DL 47344/1966 [anexo] art. 175 n.º 3 (vigor 1900-01-01) "três quartos do número dos
associados presentes". -/
def amend175 (yes present : Nat) : Prop := 3 * present ≤ 4 * yes

/-- Source: DL 47344/1966 [anexo] art. 175 n.º 4 (vigor 1900-01-01) "dissolução ou prorrogação …
três quartos do número de todos os associados". -/
def dissolve175 (yes total : Nat) : Prop := 3 * total ≤ 4 * yes

theorem dissolve_imp_amend (yes present total : Nat) (h1 : present ≤ total) :
    dissolve175 yes total → amend175 yes present := by
  unfold dissolve175 amend175; omega

theorem amend_imp_ordinary (yes present : Nat) (hp : 0 < present) :
    amend175 yes present → ordinaryA yes present := by
  unfold amend175 ordinaryA; omega

theorem dissolve_imp_quorum (yes present total : Nat) (hy : yes ≤ present) :
    dissolve175 yes total → quorum175 present total := by
  unfold dissolve175 quorum175; omega

theorem ordinaryA_imp_B (yes no present : Nat) (h : yes + no ≤ present) :
    ordinaryA yes present → ordinaryB yes no := by
  unfold ordinaryA ordinaryB; omega

/-- One meeting: 10 present, 4 for, 3 against, 3 abstentions. -/
theorem readings_differ : 4 + 3 ≤ 10 ∧ ordinaryB 4 3 ∧ ¬ ordinaryA 4 10 := by
  unfold ordinaryA ordinaryB; omega

/-- n.º 5: statutes may only *raise* the number of votes: any raised rule implies the legal one. -/
theorem statutes_raise (yes present k : Nat) (hk : present < 2 * k) (h : k ≤ yes) :
    ordinaryA yes present := by unfold ordinaryA; omega

theorem first_call_ordinary_gt_quarter (yes present total : Nat)
    (hq : quorum175 present total) (ho : ordinaryA yes present) : total < 4 * yes := by
  unfold quorum175 ordinaryA at *; omega

theorem first_call_ordinary_tight (total : Nat) (ht : 0 < total) :
    ∃ yes present, yes ≤ present ∧ present ≤ total ∧ quorum175 present total ∧
      ordinaryA yes present ∧ 4 * yes ≤ total + 5 := by
  refine ⟨(total + 1) / 2 / 2 + 1, (total + 1) / 2, by omega, by omega, ?_, ?_, by omega⟩
  · unfold quorum175; omega
  · unfold ordinaryA; omega

theorem first_call_amend_ge_3_8 (yes present total : Nat)
    (hq : quorum175 present total) (ha : amend175 yes present) : 3 * total ≤ 8 * yes := by
  unfold quorum175 amend175 at *; omega

theorem first_call_amend_tight (k : Nat) :
    ∃ yes present, yes ≤ present ∧ present ≤ 8 * k ∧ quorum175 present (8 * k) ∧
      amend175 yes present ∧ 8 * yes = 3 * (8 * k) := by
  exact ⟨3 * k, 4 * k, by omega, by omega, by unfold quorum175; omega, by unfold amend175; omega,
    by omega⟩

/-- Art. 176.º n.º 2, reading A: the impeded vote is removed but its holder still counts as
present. Source: DL 47344/1966 [anexo] art. 176 n.ºs 1–2 (vigor 1900-01-01) "anuláveis, se o voto
do associado impedido for essencial à existência da maioria necessária". -/
def essentialA (yes present : Nat) : Prop := ordinaryA yes present ∧ ¬ ordinaryA (yes - 1) present

/-- Reading B: the impeded associate is removed altogether. -/
def essentialB (yes present : Nat) : Prop :=
  ordinaryA yes present ∧ ¬ ordinaryA (yes - 1) (present - 1)

theorem essB_imp_essA (yes present : Nat) : essentialB yes present → essentialA yes present := by
  unfold essentialA essentialB ordinaryA; omega

theorem ess_readings_differ : essentialA 4 6 ∧ ¬ essentialB 4 6 := by
  unfold essentialA essentialB ordinaryA; omega

/-- Vote of an associate on a deliberation. -/
inductive Vote | favor | contra | abst | ausente
  deriving DecidableEq, Repr

/-- Standing to challenge, reading A ("não tenha votado [a favor d]a deliberação").
Source: DL 47344/1966 [anexo] art. 178 n.º 1 (vigor 1900-01-01) "dentro do prazo de seis meses,
pelo órgão da administração ou por qualquer associado que não tenha votado a deliberação". -/
def standingA (v : Vote) : Bool := v != .favor

/-- Reading B (literal "did not take part in the vote"). -/
def standingB (v : Vote) : Bool := v == .abst || v == .ausente

/-- Opposition degree: favor < abst/ausente < contra. -/
def opposition : Vote → Nat
  | .favor => 0 | .abst => 1 | .ausente => 1 | .contra => 2

theorem standing178_literal_incoherent :
    standingB .abst = true ∧ standingB .contra = false ∧ opposition .abst < opposition .contra ∧
    (∀ v w, opposition v ≤ opposition w → standingA v = true → standingA w = true) := by
  refine ⟨rfl, rfl, by decide, ?_⟩
  intro v w; cases v <;> cases w <;> decide

/-- Challenge deadline: 6 months from the deliberation, or from knowledge for a non-convoked
associate. Source: DL 47344/1966 [anexo] art. 178 n.ºs 1–2 (vigor 1900-01-01). -/
def deadline178 (c : Cal) (delib : Nat) (knowledge : Option Nat) : Nat :=
  match knowledge with
  | none => delib + c.m6
  | some k => k + c.m6

/-- Source: DL 47344/1966 [anexo] art. 183 n.º 1 (vigor 1978-04-01) "nos trinta dias subsequentes". -/
def prorog183Days : Nat := 30
/-- Source: DL 47344/1966 [anexo] art. 188 n.º 1 (vigor 1900-01-01) "no prazo máximo de 180 dias". -/
def recog188Days : Nat := 180
/-- Source: DL 47344/1966 [anexo] art. 197 n.º 1 (vigor 1900-01-01) "dentro do prazo de um ano". -/
def liberal197 (c : Cal) : Nat := c.y1

/-! ## 3. Rateio (745.º n.º 2, 198.º n.º 2, 1409.º n.º 3) -/

/-- Floored pro rata share of amount `A` for a claim / quota `c` out of total `T`.
Source: DL 47344/1966 [anexo] art. 745 n.º 2 (vigor 1900-01-01) "dar-se-á rateio entre eles, na
proporção dos respectivos montantes"; art. 198 n.º 2 (vigor 1900-01-01) "respondem
proporcionalmente à sua entrada"; art. 1409 n.º 3 (vigor 1900-01-01) "na proporção das suas
quotas". -/
def share (A T c : Nat) : Nat := A * c / T

def shares (A T : Nat) (cs : List Nat) : List Nat := cs.map (share A T)

theorem shares_sum_mul_le (A T : Nat) (cs : List Nat) :
    T * sumN (shares A T cs) ≤ A * sumN cs := by
  induction cs with
  | nil => simp [shares, sumN]
  | cons c cs ih =>
    simp only [shares, List.map, sumN] at *
    have : T * share A T c ≤ A * c := Nat.mul_div_le (A * c) T
    rw [Nat.mul_add, Nat.mul_add]
    omega

theorem shares_sum_le (A T : Nat) (cs : List Nat) (hT : 0 < T) (hs : sumN cs = T) :
    sumN (shares A T cs) ≤ A := by
  have h := shares_sum_mul_le A T cs
  rw [hs, Nat.mul_comm A T] at h
  exact Nat.le_of_mul_le_mul_left h hT

theorem shares_deficit (A T : Nat) (cs : List Nat) (hT : 0 < T) :
    A * sumN cs + cs.length ≤ T * (sumN (shares A T cs) + cs.length) := by
  induction cs with
  | nil => simp [shares, sumN]
  | cons c cs ih =>
    simp only [shares, List.map, sumN, List.length] at *
    have : A * c < T * (share A T c + 1) := Nat.lt_mul_div_succ (A * c) hT
    rw [Nat.mul_add] at this
    have e1 : T * (share A T c + sumN (List.map (share A T) cs) + (cs.length + 1)) =
        T * share A T c + (T * (sumN (List.map (share A T) cs) + cs.length) + T) := by
      rw [Nat.mul_add, Nat.mul_add, Nat.mul_add, Nat.mul_add, Nat.mul_one]; omega
    rw [e1, Nat.mul_add]
    omega

theorem share_mono (A T c c' : Nat) (h : c ≤ c') : share A T c ≤ share A T c' :=
  Nat.div_le_div_right (Nat.mul_le_mul_left A h)

/-! ## 4. Invalidade (287.º, 291.º) -/

/-- Source: DL 47344/1966 [anexo] art. 287 n.ºs 1–2 (vigor 1900-01-01) "só dentro do ano
subsequente à cessação do vício" ; "Enquanto … o negócio não estiver cumprido, pode a anulabilidade
ser arguida, sem dependência de prazo". -/
def canArgue287 (c : Cal) (fulfilled : Bool) (cess t : Nat) : Prop :=
  fulfilled = false ∨ t ≤ cess + c.y1

/-- Source: DL 47344/1966 [anexo] art. 291 n.ºs 1–3 (vigor 1900-01-01) third party protected if in
good faith, onerous, acquisition registered before the action, "não são, todavia, reconhecidos, se
a acção for proposta e registada dentro dos três anos posteriores à conclusão do negócio". -/
def thirdProtected (c : Cal) (gf onerous : Bool) (regAcq regAction concl : Nat) : Prop :=
  gf = true ∧ onerous = true ∧ regAcq < regAction ∧ concl + c.y3 < regAction

/-- For a fulfilled contract (287.º n.º 1 time limit applies) and a party who can act only from the
cessation of the vice, some admissible filing date `t` defeats every registered good-faith onerous
third party iff the vice ceases within 3 years of the conclusion. -/
theorem annul_window_meets_291_iff (c : Cal) (cess concl : Nat) :
    (∃ t, cess ≤ t ∧ canArgue287 c true cess t ∧
        ∀ regAcq, ¬ thirdProtected c true true regAcq t concl) ↔ cess ≤ concl + c.y3 := by
  unfold canArgue287 thirdProtected
  constructor
  · rintro ⟨t, h1, -, h3⟩
    by_cases ht : t = 0
    · omega
    · have := h3 0; simp at this; omega
  · intro h
    refine ⟨cess, by omega, Or.inr (by omega), ?_⟩
    intro r; simp; omega

theorem third_protected_when_late (c : Cal) (cess concl regAcq t : Nat)
    (hlate : concl + c.y3 < cess) (ht : cess ≤ t) (hreg : regAcq < t) :
    thirdProtected c true true regAcq t concl := by
  exact ⟨rfl, rfl, by omega, by omega⟩

/-! ## 5. Responsabilidade civil — prescrição (498.º) -/

/-- Re-stated. Source: DL 47344/1966 [anexo] art. 309 (vigor 1900-01-01) "O prazo ordinário da
prescrição é de vinte anos." -/
def ordinary309 (c : Cal) : Nat := c.y20

/-- End of the indemnity right (days): 3 years from knowledge, capped by the ordinary period from
the damaging fact. Source: DL 47344/1966 [anexo] art. 498 n.º 1 (vigor 1900-01-01) "prescreve no
prazo de três anos, a contar da data em que o lesado teve conhecimento …, sem prejuízo da prescrição
ordinária se tiver decorrido o respectivo prazo a contar do facto danoso". -/
def end498 (c : Cal) (fact know : Nat) : Nat := min (know + c.y3) (fact + ordinary309 c)

/-- n.º 3, reading A: the longer criminal period `P` replaces the 3 years (counted from knowledge).
Source: DL 47344/1966 [anexo] art. 498 n.º 3 (vigor 1900-01-01) "Se o facto ilícito constituir
crime para o qual a lei estabeleça prescrição sujeita a prazo mais longo, é este o prazo
aplicável." -/
def end498A (c : Cal) (P fact know : Nat) : Nat := min (know + P) (fact + ordinary309 c)

/-- n.º 3, reading B: `P` counted from the fact (as criminal prescription runs). -/
def end498B (P fact : Nat) : Nat := fact + P

theorem end498_le_ordinary (c : Cal) (f k : Nat) : end498 c f k ≤ f + c.y20 := by
  unfold end498 ordinary309; omega

theorem readingA_never_shortens (c : Cal) (P f k : Nat) (hP : c.y3 < P) :
    end498 c f k ≤ end498A c P f k := by
  unfold end498 end498A; omega

/-- Under reading B the "longer" period ends *earlier* exactly when knowledge came more than
`P − 3 years` after the fact (for criminal periods below 20 years). -/
theorem readingB_shortens_iff (c : Cal) (P f k : Nat) (_hP : c.y3 < P) (hP20 : P < c.y20) :
    end498B P f < end498 c f k ↔ f + P < k + c.y3 := by
  unfold end498B end498 ordinary309; omega

/-- Source: DL 47344/1966 [anexo] art. 498 n.º 2 (vigor 1900-01-01) "no prazo de três anos, a
contar do cumprimento, o direito de regresso". -/
def regress498 (c : Cal) (payment : Nat) : Nat := payment + c.y3

/-! ## 6. Privilégios creditórios (733.º–753.º) -/

/-- Interest covered by a privilege, in years of interest.
Source: DL 47344/1966 [anexo] art. 734 (vigor 1900-01-01) "abrange os juros relativos aos últimos
dois anos, se forem devidos". -/
def interestYears734 (yearsOwed : Nat) : Nat := min yearsOwed 2

theorem interest734_cap (n : Nat) : interestYears734 n ≤ 2 ∧ interestYears734 n ≤ n := by
  unfold interestYears734; omega

/-- Direct-tax (and contribuição predial) inscription years covered.
Source: DL 47344/1966 [anexo] art. 736 n.º 1 (vigor 1900-01-01) "impostos directos inscritos para
cobrança no ano corrente na data da penhora, ou acto equivalente, e nos dois anos anteriores";
art. 744 n.º 1 (vigor 1900-01-01) (same window). -/
def taxCovered (inscr penhora : Nat) : Prop := inscr ≤ penhora ∧ penhora ≤ inscr + 2

theorem tax_window_shift (i Y : Nat) :
    (taxCovered i Y ∧ ¬ taxCovered i (Y + 1)) ↔ (2 ≤ Y ∧ i = Y - 2) := by
  unfold taxCovered; omega

/-- Six-month window of 737.º n.º 1 b)–d), counted from death or payment request.
Source: DL 47344/1966 [anexo] art. 737 n.º 2 (vigor 1900-01-01). -/
def window737 (c : Cal) (ref t : Nat) : Prop := t ≤ ref ∧ ref ≤ t + c.m6

/-- Mobiliary privilege classes.
Source: DL 47344/1966 [anexo] arts. 736 n.º 1, 737 n.º 1 a)-d), 738, 739 a)-b), 740, 741, 742
(vigor 1900-01-01). -/
inductive MobPriv
  | justica       -- 738 n.º 1 / 746
  | impEstado     -- 736, 738 n.º 2 (Estado)
  | impAutarquia  -- 736 (autarquias)
  | agricola      -- 739 a)
  | foros         -- 739 b), 740
  | vitima        -- 741
  | autor         -- 742
  | funeral       -- 737 n.º 1 a)
  | doenca        -- 737 n.º 1 b)
  | sustento      -- 737 n.º 1 c)
  | trabalho      -- 737 n.º 1 d)
  deriving DecidableEq, Repr

/-- Rank (0 = paid first).
Source: DL 47344/1966 [anexo] art. 746 (vigor 1900-01-01) "Os privilégios por despesas de justiça …
têm preferência não só sobre os demais privilégios"; art. 747 n.º 1 a)-f) (vigor 1900-01-01) "a) Os
créditos por impostos, pagando-se em primeiro lugar o Estado e só depois as autarquias locais; b) …
produção agrícola; c) … foros; d) … vítima …; e) … autor de obra intelectual; f) Os créditos com
privilégio mobiliário geral, pela ordem segundo a qual são enumerados no artigo 737.º";
art. 745 n.º 1 (vigor 1900-01-01). -/
def mobRank : MobPriv → Nat
  | .justica => 0 | .impEstado => 1 | .impAutarquia => 2 | .agricola => 3 | .foros => 4
  | .vitima => 5 | .autor => 6 | .funeral => 7 | .doenca => 8 | .sustento => 9 | .trabalho => 10

def prefersMob (a b : MobPriv) : Prop := mobRank a < mobRank b

theorem mobRank_injective : ∀ a b : MobPriv, mobRank a = mobRank b → a = b := by
  intro a b; cases a <;> cases b <;> simp [mobRank]

theorem prefersMob_irrefl (a : MobPriv) : ¬ prefersMob a a := by unfold prefersMob; omega

theorem prefersMob_trans (a b c : MobPriv) : prefersMob a b → prefersMob b c → prefersMob a c := by
  unfold prefersMob; omega

theorem prefersMob_total (a b : MobPriv) (h : a ≠ b) : prefersMob a b ∨ prefersMob b a := by
  unfold prefersMob
  have := mobRank_injective a b
  by_cases e : mobRank a = mobRank b
  · exact absurd (this e) h
  · omega

/-- The order of 747.º as a list. -/
def mob747 : List MobPriv :=
  [.justica, .impEstado, .impAutarquia, .agricola, .foros, .vitima, .autor, .funeral, .doenca,
   .sustento, .trabalho]

theorem mob747_sorted : mob747.Pairwise prefersMob ∧ mob747.length = 11 := by
  unfold prefersMob; decide

/-- CC-only result: Lei 7/2009 [anexo] (Código do Trabalho) art. 333.º n.º 2 a) grades the
worker's general movable privilege *before* the credits of CC art. 747.º n.º 1, so outside the Civil
Code this ranking does not hold for labour credits. -/
theorem trabalho_last (a : MobPriv) (h : a ≠ .trabalho) : prefersMob a .trabalho := by
  cases a <;> simp_all [prefersMob, mobRank]

/-- Immobiliary privilege classes (Civil Code only; the worker's special immovable privilege of
Lei 7/2009 [anexo] art. 333.º, graded before 748.º, is not modelled).
Source: DL 47344/1966 [anexo] arts. 743, 744 n.ºs 1-2 (vigor 1900-01-01). -/
inductive ImobPriv | justica | estado | autarquia
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 746 (vigor 1900-01-01); art. 748 n.º 1 a)-b) (vigor
1900-01-01) "a) Os créditos do Estado, pela contribuição predial, pela sisa e pelo imposto sobre as
sucessões e doações; b) Os créditos das autarquias locais, pela contribuição predial." -/
def imobRank : ImobPriv → Nat
  | .justica => 0 | .estado => 1 | .autarquia => 2

theorem imobRank_strict_total :
    ∀ a b : ImobPriv, a ≠ b → imobRank a < imobRank b ∨ imobRank b < imobRank a := by
  intro a b; cases a <;> cases b <;> simp [imobRank]

/-- Kind of privilege w.r.t. third-party rights. -/
inductive PrivKind | geral | mobEspecial | imobEspecial
  deriving DecidableEq, Repr

/-- Does the privilege prevail over a conflicting third-party right?
Source: DL 47344/1966 [anexo] art. 749 n.º 1 (vigor 2003-09-15) "O privilégio geral não vale contra
terceiros"; art. 750 (vigor 1900-01-01) "prevalece o que mais cedo se houver adquirido";
art. 751 (vigor 2003-09-15) "preferem à consignação de rendimentos, à hipoteca ou ao direito de
retenção, ainda que estas garantias sejam anteriores". Ties under 750 are resolved against the
privilege (the text does not say). Not modelled: the 746.º exception ("Salvo disposição em
contrário" in 750.º) under which special movable privileges for despesas de justiça (738.º n.º 1)
prevail over third-party rights regardless of dates. -/
def prevails (k : PrivKind) (privDate thirdDate : Nat) : Bool :=
  match k with
  | .geral => false
  | .mobEspecial => decide (privDate < thirdDate)
  | .imobEspecial => true

theorem imob751_date_free (p t p' t' : Nat) :
    prevails .imobEspecial p t = prevails .imobEspecial p' t' := rfl

theorem third750_order_sensitive (p t : Nat) (h : p ≠ t) :
    prevails .mobEspecial p t ≠ prevails .mobEspecial t p := by
  simp [prevails]; omega

theorem geral749_never (p t : Nat) : prevails .geral p t = false := rfl

/-- Payment by classes in rank order (745.º n.º 1). -/
def waterfall : Nat → List Nat → List Nat
  | _, [] => []
  | a, c :: cs => min a c :: waterfall (a - min a c) cs

theorem waterfall_sum (a : Nat) (cs : List Nat) : sumN (waterfall a cs) = min a (sumN cs) := by
  induction cs generalizing a with
  | nil => simp [waterfall, sumN]
  | cons c cs ih => simp only [waterfall, sumN, ih]; omega

theorem waterfall_append (a : Nat) (hs ls : List Nat) :
    waterfall a (hs ++ ls) = waterfall a hs ++ waterfall (a - min a (sumN hs)) ls := by
  induction hs generalizing a with
  | nil => simp [waterfall, sumN]
  | cons c hs ih =>
    simp only [List.cons_append, waterfall, sumN, ih, List.cons.injEq, true_and]
    congr 2; omega

theorem waterfall_full (a : Nat) (cs : List Nat) (h : sumN cs ≤ a) : waterfall a cs = cs := by
  induction cs generalizing a with
  | nil => rfl
  | cons c cs ih =>
    simp only [sumN] at h
    simp only [waterfall]
    rw [ih (a - min a c) (by omega)]
    congr 1; omega

/-- A lower group of classes gets anything only if every higher class is paid in full. -/
theorem waterfall_priority (a : Nat) (hs ls : List Nat)
    (hpos : 0 < sumN (waterfall (a - min a (sumN hs)) ls)) : waterfall a hs = hs := by
  apply waterfall_full
  rw [waterfall_sum] at hpos
  omega

def lePw : List Nat → List Nat → Prop
  | [], [] => True
  | x :: xs, y :: ys => x ≤ y ∧ lePw xs ys
  | _, _ => False

theorem waterfall_mono (a b : Nat) (cs : List Nat) (h : a ≤ b) :
    lePw (waterfall a cs) (waterfall b cs) := by
  induction cs generalizing a b with
  | nil => simp [waterfall, lePw]
  | cons c cs ih =>
    simp only [waterfall, lePw]
    exact ⟨by omega, ih _ _ (by omega)⟩

/-! ## 7. Compra e venda, doação -/

/-- Source: DL 47344/1966 [anexo] art. 877 n.º 2 (vigor 1900-01-01) "dentro do prazo de um ano a
contar do conhecimento da celebração do contrato, ou do termo da incapacidade, se forem incapazes". -/
def deadline877 (c : Cal) (knowledge : Nat) (incapEnd : Option Nat) : Nat :=
  match incapEnd with
  | none => knowledge + c.y1
  | some e => e + c.y1

/-- Source: DL 47344/1966 [anexo] art. 890 n.º 1 (vigor 1900-01-01) "caduca dentro de seis meses ou
um ano após a entrega da coisa, consoante esta for móvel ou imóvel". -/
def period890 (c : Cal) (immovable : Bool) : Nat := if immovable then c.y1 else c.m6

/-- Source: DL 47344/1966 [anexo] art. 891 n.º 2 (vigor 1900-01-01) "caduca no prazo de três
meses". -/
def period891 (c : Cal) : Nat := c.m3

/-- Source: DL 47344/1966 [anexo] art. 930 (vigor 2008-07-21) "nos 15 dias imediatos"; art. 931
(vigor 1900-01-01) "dentro do mesmo prazo de quinze dias". -/
def retro930Days : Nat := 15

theorem price_diff_shorter_than_resolution (c : Cal) (hc : c.ok) (imm : Bool) :
    period891 c < period890 c imm := by
  unfold Cal.ok at hc
  unfold period891 period890; split <;> omega

/-- Ingratitude action start, reading `latest` vs `earliest`.
Source: DL 47344/1966 [anexo] art. 976 n.º 1 (vigor 1900-01-01) "caduca ao cabo de um ano, contado
desde o facto que lhe deu causa ou desde que o doador teve conhecimento desse facto". -/
def start976Latest (fact know : Nat) : Nat := max fact know
def start976Earliest (fact know : Nat) : Nat := min fact know

/-- Knowledge never precedes the fact, so under the "earliest" reading the knowledge clause has no
effect; only the "latest" reading gives it one. -/
theorem dissent976_min_redundant (f k : Nat) (h : f ≤ k) :
    start976Earliest f k = f ∧ start976Latest f k = k := by
  unfold start976Earliest start976Latest; omega

/-! ## 8. Sociedade (980.º–1021.º) -/

/-- Source: DL 47344/1966 [anexo] art. 985 n.º 4 (vigor 1900-01-01) "a deliberação que reúna os
sufrágios de mais de metade dos administradores". -/
def adm985 (n yes : Nat) : Prop := n < 2 * yes

/-- An 985.º majority (of all administrators) also wins among those present in the 171.º sense. -/
theorem adm985_imp_171 (n yes no : Nat) (h : yes + no ≤ n) : adm985 n yes → passes171 yes no false := by
  unfold adm985 passes171; omega

/-- Partner record: entry (cents), profit share, loss share (weights). -/
structure Partner where
  e : Int
  p : Int
  l : Int

def sumE : List Partner → Int | [] => 0 | x :: xs => x.e + sumE xs
def sumP : List Partner → Int | [] => 0 | x :: xs => x.p + sumP xs
def sumL : List Partner → Int | [] => 0 | x :: xs => x.l + sumL xs

/-- Liquidation share of partner `x`, scaled by `P·L`: entries first, then surplus by profit share
or deficit by loss share.
Source: DL 47344/1966 [anexo] art. 1018 n.ºs 1-2 (vigor 1900-01-01) "o activo restante é destinado
em primeiro lugar ao reembolso das entradas efectivamente realizadas …"; "Se não puder ser feito o
reembolso integral, … a diferença para menos recaia em cada um deles na proporção da parte que lhe
competir nas perdas …; se houver saldo …, será repartido … na proporção da parte que lhes caiba nos
lucros"; art. 992 n.ºs 1, 4 (vigor 1900-01-01) (defaults: shares ∝ entries; losses = profits). -/
def partilha (E P L A : Int) (x : Partner) : Int :=
  if E ≤ A then x.e * P * L + (A - E) * x.p * L else x.e * P * L - (E - A) * x.l * P

def sumPartilha (E P L A : Int) : List Partner → Int
  | [] => 0
  | x :: xs => partilha E P L A x + sumPartilha E P L A xs

theorem sumPartilha_eq (E P L A : Int) (xs : List Partner) :
    sumPartilha E P L A xs =
      if E ≤ A then sumE xs * P * L + (A - E) * sumP xs * L
      else sumE xs * P * L - (E - A) * sumL xs * P := by
  induction xs with
  | nil => simp [sumPartilha, sumE, sumP, sumL]
  | cons x xs ih =>
    simp only [sumPartilha, sumE, sumP, sumL, ih, partilha]
    split <;> grind

theorem partilha_sum (A : Int) (xs : List Partner) :
    sumPartilha (sumE xs) (sumP xs) (sumL xs) A xs = A * sumP xs * sumL xs := by
  rw [sumPartilha_eq]; split <;> grind

theorem partilha_continuous (E P L : Int) (x : Partner) :
    partilha E P L E x = x.e * P * L ∧
    x.e * P * L - (E - E) * x.l * P = x.e * P * L := by
  unfold partilha; constructor <;> simp

theorem partilha_mono (E P L A B : Int) (x : Partner) (hp : 0 ≤ x.p) (hl : 0 ≤ x.l)
    (hP : 0 ≤ P) (hL : 0 ≤ L) (h : A ≤ B) : partilha E P L A x ≤ partilha E P L B x := by
  unfold partilha
  have k1 : 0 ≤ x.p * L := Int.mul_nonneg hp hL
  have k2 : 0 ≤ x.l * P := Int.mul_nonneg hl hP
  have m1 : (A - E) * (x.p * L) ≤ (B - E) * (x.p * L) := Int.mul_le_mul_of_nonneg_right (by omega) k1
  have m2 : (E - B) * (x.l * P) ≤ (E - A) * (x.l * P) := Int.mul_le_mul_of_nonneg_right (by omega) k2
  have m3 : (0 : Int) * (x.p * L) ≤ (B - E) * (x.p * L) ∨ B < E := by
    by_cases hb : E ≤ B
    · exact Or.inl (Int.mul_le_mul_of_nonneg_right (by omega) k1)
    · exact Or.inr (by omega)
  have m4 : (E - A) * (x.l * P) ≥ 0 ∨ E ≤ A := by
    by_cases ha : E ≤ A
    · exact Or.inr ha
    · exact Or.inl (Int.mul_nonneg (by omega) k2)
  have r1 : (A - E) * x.p * L = (A - E) * (x.p * L) := by grind
  have r2 : (B - E) * x.p * L = (B - E) * (x.p * L) := by grind
  have r3 : (E - A) * x.l * P = (E - A) * (x.l * P) := by grind
  have r4 : (E - B) * x.l * P = (E - B) * (x.l * P) := by grind
  rw [r1, r2, r3, r4]
  simp only [Int.zero_mul] at m3
  split <;> split <;> omega

/-- Under the default rule (loss share ∝ entry) the deficit branch never yields a negative share. -/
theorem partilha_nonneg_of_prop (E P L A : Int) (x : Partner) (hE : 0 < E) (hA : 0 ≤ A)
    (he : 0 ≤ x.e) (hP : 0 ≤ P) (hL : 0 ≤ L) (hp : 0 ≤ x.p) (hprop : x.l * E = x.e * L) :
    0 ≤ partilha E P L A x := by
  unfold partilha
  split
  · have := Int.mul_nonneg (Int.mul_nonneg he hP) hL
    have := Int.mul_nonneg (Int.mul_nonneg (show (0:Int) ≤ A - E by omega) hp) hL
    omega
  · have key : (x.e * P * L - (E - A) * x.l * P) * E = x.e * P * L * A := by
      have : (E - A) * x.l * P * E = (E - A) * P * (x.l * E) := by grind
      rw [Int.sub_mul, this, hprop]; grind
    have hr : 0 ≤ x.e * P * L * A := Int.mul_nonneg (Int.mul_nonneg (Int.mul_nonneg he hP) hL) hA
    rw [← key] at hr
    rcases Int.lt_or_le (x.e * P * L - (E - A) * x.l * P) 0 with hneg | hok
    · have : (x.e * P * L - (E - A) * x.l * P) * E < 0 := Int.mul_neg_of_neg_of_pos hneg hE
      omega
    · exact hok

/-- Equal loss shares (contractual) with entries 100/0 and assets 50: the second partner is
assigned −25 (scaled ×P·L = ×4 here: −50). -/
theorem partilha_negative_example :
    let xs := [Partner.mk 100 1 1, Partner.mk 0 1 1]
    partilha (sumE xs) (sumP xs) (sumL xs) 50 (Partner.mk 0 1 1) < 0 := by decide

/-- Leonine clause (nullity), with the industry-partner exception.
Source: DL 47344/1966 [anexo] art. 994 (vigor 1900-01-01) "É nula a cláusula que exclui um sócio
da comunhão nos lucros ou que o isenta de participar nas perdas da sociedade, salvo o disposto no
n.º 2 do artigo 992.º"; art. 992 n.º 2 (vigor 1900-01-01). -/
def leonine (p l : Nat) (industry : Bool) : Bool := p == 0 || (l == 0 && !industry)

/-- With the 992.º n.º 4 default (loss share = profit share) a clause is leonine iff it excludes
the partner from profits. -/
theorem leonine_default (p : Nat) (ind : Bool) : leonine p p ind = (p == 0) := by
  unfold leonine; cases h : (p == 0) <;> simp_all

/-- Right of exit ad nutum. `dur = none`: duration not fixed.
Source: DL 47344/1966 [anexo] art. 1002 n.º 1 (vigor 1900-01-01) "se a duração desta não tiver sido
fixada no contrato; não se considera … fixada … se esta tiver sido constituída por toda a vida de um
sócio ou por período superior a trinta anos". -/
def exitAdNutum (dur : Option Nat) (forLife : Bool) : Bool :=
  forLife || match dur with
    | none => true
    | some y => decide (30 < y)

theorem exit_cliff (y y' : Nat) (h : y ≤ 30) (h' : 30 < y') :
    exitAdNutum (some y) false = false ∧ exitAdNutum (some y') false = true := by
  simp [exitAdNutum]; omega

/-- Effective date of the exit (days).
Source: DL 47344/1966 [anexo] art. 1002 n.º 3 (vigor 1900-01-01) "só se torna efectiva no fim do
ano social em que é feita a comunicação respectiva, mas nunca antes de decorridos três meses sobre
esta comunicação". -/
def exit1002 (c : Cal) (yearEnd comm : Nat) : Nat := max yearEnd (comm + c.m3)

theorem exit1002_bounds (c : Cal) (Y t : Nat) (h : t ≤ Y) :
    Y ≤ exit1002 c Y t ∧ t + c.m3 ≤ exit1002 c Y t ∧ exit1002 c Y t - t ≤ max (Y - t) c.m3 := by
  unfold exit1002; omega

theorem exit1002_mono (c : Cal) (Y t t' : Nat) (h : t ≤ t') : exit1002 c Y t ≤ exit1002 c Y t' := by
  unfold exit1002; omega

/-- Exclusion vote: majority of the partners other than the one concerned (`n` partners).
Source: DL 47344/1966 [anexo] art. 1005 n.º 1 (vigor 1900-01-01) "depende do voto da maioria dos
sócios, não incluindo no número destes o sócio em causa, e produz efeitos decorridos trinta dias";
n.º 3 "Se a sociedade tiver apenas dois sócios, a exclusão … só pode ser pronunciada pelo
tribunal". -/
def exclVote (n yes : Nat) : Prop := n - 1 < 2 * yes ∧ yes ≤ n - 1

def exclByVoteAllowed (n : Nat) : Prop := n ≠ 2

theorem single_vote_excludes_iff (n : Nat) (hn : 2 ≤ n) : exclVote n 1 ↔ n = 2 := by
  unfold exclVote; omega

/-- Hence n.º 3 removes exactly the unilateral case. -/
theorem n3_blocks_unilateral (n : Nat) (hn : 2 ≤ n) :
    (exclVote n 1 ∧ exclByVoteAllowed n) ↔ False := by
  unfold exclVote exclByVoteAllowed
  simp only [iff_false, not_and]; intro h; omega

/-- Source: DL 47344/1966 [anexo] art. 1001 n.º 2 (vigor 1900-01-01) "dentro de sessenta dias". -/
def dissol1001Days : Nat := 60
/-- Source: DL 47344/1966 [anexo] art. 1005 n.º 1 (vigor 1900-01-01) "decorridos trinta dias". -/
def excl1005Days : Nat := 30
/-- Source: DL 47344/1966 [anexo] art. 1007 d) (vigor 1900-01-01) "se no prazo de seis meses não
for reconstituída". -/
def plural1007 (c : Cal) : Nat := c.m6
/-- Source: DL 47344/1966 [anexo] art. 1021 n.º 3 (vigor 1900-01-01) "dentro do prazo de seis
meses". -/
def pay1021 (c : Cal) : Nat := c.m6

/-! ## 9. Locação — remaining provisions -/

/-- Sub-rent cap for a sublet of area `a` out of `T`: `sub·T·100 ≤ rent·120·a`.
Source: DL 47344/1966 [anexo] art. 1062 (vigor 1900-01-01) "não pode cobrar do sublocatário renda
… superior ou proporcionalmente superior ao que é devido pelo contrato de locação, aumentado de vinte
por cento". -/
def subletOk (rent T a sub : Nat) : Prop := sub * T * 100 ≤ rent * 120 * a

def subletsOk (rent T : Nat) : List (Nat × Nat) → Prop
  | [] => True
  | (a, s) :: xs => subletOk rent T a s ∧ subletsOk rent T xs

def sumFst : List (Nat × Nat) → Nat | [] => 0 | x :: xs => x.1 + sumFst xs
def sumSnd : List (Nat × Nat) → Nat | [] => 0 | x :: xs => x.2 + sumSnd xs

theorem sublets_scaled (rent T : Nat) (xs : List (Nat × Nat)) (h : subletsOk rent T xs) :
    sumSnd xs * T * 100 ≤ rent * 120 * sumFst xs := by
  induction xs with
  | nil => simp [sumSnd, sumFst]
  | cons x xs ih =>
    obtain ⟨a, s⟩ := x
    simp only [subletsOk, subletOk, sumSnd, sumFst] at *
    have := ih h.2
    have h1 := h.1
    rw [Nat.add_mul, Nat.add_mul, Nat.mul_add]
    omega

theorem sublet_total_le (rent T : Nat) (xs : List (Nat × Nat)) (hT : 0 < T)
    (h : subletsOk rent T xs) (harea : sumFst xs ≤ T) : sumSnd xs * 100 ≤ rent * 120 := by
  have h1 := sublets_scaled rent T xs h
  have h2 : rent * 120 * sumFst xs ≤ rent * 120 * T := Nat.mul_le_mul_left _ harea
  have h3 : T * (sumSnd xs * 100) ≤ T * (rent * 120) := by
    rw [Nat.mul_comm T, Nat.mul_comm T (rent * 120), Nat.mul_right_comm]; omega
  exact Nat.le_of_mul_le_mul_left h3 hT

/-- Non-use (months) that is lawful.
Source: DL 47344/1966 [anexo] art. 1072 n.ºs 1-2 (vigor 2015-01-18) "não deixando de a utilizar por
mais de um ano"; "b) Se a ausência, não perdurando há mais de dois anos, for devida ao cumprimento
de deveres militares ou profissionais". (Other excuses a), c), d) are not time-bounded.) -/
def nonUseLawful (months : Nat) (military : Bool) : Prop :=
  months ≤ 12 ∨ (military = true ∧ months ≤ 24)

theorem military_extends (m : Nat) :
    (nonUseLawful m true ∧ ¬ nonUseLawful m false ↔ 12 < m ∧ m ≤ 24) ∧
    (24 < m → ¬ nonUseLawful m true) := by
  unfold nonUseLawful
  refine ⟨⟨fun h => ?_, fun h => ?_⟩, fun h => ?_⟩ <;> simp at * <;> omega

/-- Minutes of showings per weekday (0 = Monday … 6 = Sunday).
Source: DL 47344/1966 [anexo] art. 1081 n.º 4 (vigor 2006-06-27) "nos dias úteis, das 17 horas e
30 minutos às 19 horas e 30 minutos e, aos sábados e domingos, das 15 às 19 horas". (Public holidays
falling on weekdays are ignored.) -/
def showMinutes (wd : Nat) : Nat := if wd % 7 < 5 then 120 else 240

theorem showing_week (n : Nat) :
    (List.range 7).foldr (fun i acc => showMinutes (n + i) + acc) 0 = 18 * 60 := by
  have key : ∀ r, r < 7 → (List.range 7).foldr (fun i acc => showMinutes (r + i) + acc) 0 = 1080 := by
    decide
  have hs : ∀ i, showMinutes (n + i) = showMinutes (n % 7 + i) := by
    intro i; unfold showMinutes
    have : (n + i) % 7 = (n % 7 + i) % 7 := by omega
    rw [this]
  simp only [hs]
  exact key _ (Nat.mod_lt _ (by decide))

/-- Cure of a resolution for arrears: only once per contract.
Source: DL 47344/1966 [anexo] art. 1084 n.ºs 3-4 (vigor 2017-06-15) "fica sem efeito se o
arrendatário puser fim à mora no prazo de um mês" ; "só pode fazer uso da faculdade … uma única
vez, com referência a cada contrato". -/
def cureEffective (c : Cal) (priorCures : Nat) (resol paid : Nat) : Bool :=
  priorCures == 0 && decide (paid ≤ resol + c.m1)

/-- Count cures over a sequence of (resolution, payment) events. -/
def countCures (c : Cal) : Nat → List (Nat × Nat) → Nat
  | k, [] => k
  | k, (r, p) :: xs => countCures c (if cureEffective c k r p then k + 1 else k) xs

theorem cures_le_one (c : Cal) (xs : List (Nat × Nat)) (k : Nat) (hk : k ≤ 1) :
    countCures c k xs ≤ 1 := by
  induction xs generalizing k with
  | nil => simpa [countCures]
  | cons x xs ih =>
    obtain ⟨r, p⟩ := x
    simp only [countCures]
    apply ih
    split
    · rename_i h; simp [cureEffective] at h; omega
    · exact hk

/-- Source: DL 47344/1966 [anexo] art. 1084 n.º 5 (vigor 2017-06-15) "no prazo de 60 dias";
art. 1087 (vigor 2012-11-12) "após o decurso de um mês a contar da resolução". -/
def obra1084Days : Nat := 60
def vacate1087 (c : Cal) (resol : Nat) : Nat := resol + c.m1

/-- Remain-after-death rule, literal (with the six-month condition).
Source: DL 47344/1966 [anexo] art. 1106 n.º 5 (vigor 2019-02-13) "A morte do arrendatário nos seis
meses anteriores à data da cessação do contrato dá ao transmissário o direito de permanecer no
local por período não inferior a seis meses a contar do decesso." -/
def stay1106 (c : Cal) (endD death : Nat) : Nat :=
  if death < endD ∧ endD < death + c.m6 then max endD (death + c.m6) else endD

/-- For every death before the end of the contract the six-month condition can be dropped. -/
theorem n5_condition_redundant (c : Cal) (endD death : Nat) (h : death < endD) :
    stay1106 c endD death = max endD (death + c.m6) := by
  unfold stay1106; split <;> omega

/-- Source: DL 47344/1966 [anexo] art. 1107 n.º 1 (vigor 2006-06-27) "no prazo de três meses";
art. 1113 n.º 1 (vigor 1900-01-01) "no prazo de três meses"; art. 1053 (vigor 2006-06-27)
"passados seis meses". -/
def comm1107 (c : Cal) : Nat := c.m3
def renounce1113 (c : Cal) : Nat := c.m3
def restit1053 (c : Cal) : Nat := c.m6

/-- Tenant preference on sale: leased for more than two years.
Source: DL 47344/1966 [anexo] art. 1091 n.º 1 a) (vigor 2018-10-30) "local arrendado há mais de
dois anos"; n.º 4 "sendo o prazo de resposta de 30 dias". -/
def tenantPref1091 (c : Cal) (leaseStart sale : Nat) : Prop := leaseStart + c.y2 < sale
def answer1091Days : Nat := 30

/-! ## 10. Preferência legal (1409.º–1410.º, 1091.º n.º 3) -/

/-- Legal preferents. `solo`: soil owner under art. 1535.º. -/
inductive Preferente | comproprietario | arrendatario | solo
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 1409 n.º 1 (vigor 1900-01-01) "tem o primeiro lugar entre os
preferentes legais"; art. 1091 n.º 3 (vigor 2018-10-30) "graduado imediatamente acima do direito de
preferência conferido ao proprietário do solo pelo artigo 1535.º". -/
def prefRank : Preferente → Nat
  | .comproprietario => 0 | .arrendatario => 1 | .solo => 2

theorem prefRank_strict_total :
    ∀ a b : Preferente, a ≠ b → prefRank a < prefRank b ∨ prefRank b < prefRank a := by
  intro a b; cases a <;> cases b <;> simp [prefRank]

/-- Source: DL 47344/1966 [anexo] art. 1410 n.º 1 (vigor 1996-03-01) "dentro do prazo de seis
meses, a contar da data em que teve conhecimento …, e deposite o preço devido nos 15 dias seguintes à
propositura da acção". -/
def action1410Ok (c : Cal) (know file deposit : Nat) : Prop :=
  file ≤ know + c.m6 ∧ file ≤ deposit ∧ deposit ≤ file + 15

theorem deposit1410_latest (c : Cal) (hc : c.ok) (k f d : Nat) (h : action1410Ok c k f d) :
    d ≤ k + 199 := by
  unfold Cal.ok at hc
  unfold action1410Ok at h; omega

/-! ## 11. Condomínio (1431.º–1438.º) -/

/-- Source: DL 47344/1966 [anexo] art. 1431 n.ºs 1, 4 (vigor 2022-04-10) "reúne-se na primeira
quinzena de Janeiro" ; "excecionalmente, no primeiro trimestre de cada ano". -/
def annualOk (exceptional : Bool) (d : Law.Date) : Prop :=
  if exceptional then d.m ≤ 3 else d.m = 1 ∧ d.d ≤ 15

theorem annual_window_mono (d : Law.Date) : annualOk false d → annualOk true d := by
  simp [annualOk]; omega

/-- Day (relative to the deliberation) by which an absent condómino's answer is due.
Source: DL 47344/1966 [anexo] art. 1432 n.ºs 9-11 (vigor 2022-04-10) "comunicadas a todos os
condóminos ausentes, no prazo de 30 dias" ; "têm 90 dias após a recepção" ; "O silêncio … é
considerado como aprovação". -/
def answerDue1432 (receipt : Nat) : Nat := receipt + 90

/-- Deadline of the annulment action (days after the deliberation).
Source: DL 47344/1966 [anexo] art. 1433 n.º 4 (vigor 1995-01-01) "caduca no prazo de 20 dias contados
sobre a deliberação da assembleia extraordinária ou, caso esta não tenha sido solicitada, no prazo de
60 dias sobre a data da deliberação". -/
def actionDeadline1433 (eaDate : Option Nat) : Nat :=
  match eaDate with
  | none => 60
  | some e => e + 20

/-- Admissible EA route: request within 10 days of the deliberation (present) or of the
communication `comm` (absent), EA within 20 days of the request.
Source: DL 47344/1966 [anexo] art. 1433 n.º 2 (vigor 1995-01-01) "No prazo de 10 dias contado da
deliberação, para os condóminos presentes, ou contado da sua comunicação, para os condóminos
ausentes, … assembleia extraordinária, a ter lugar no prazo de 20 dias". -/
def eaRoute (start req ea : Nat) : Prop := start ≤ req ∧ req ≤ start + 10 ∧ req ≤ ea ∧ ea ≤ req + 20

theorem present_EA_shortens (req ea : Nat) (h : eaRoute 0 req ea) :
    actionDeadline1433 (some ea) ≤ 50 ∧ actionDeadline1433 (some ea) < actionDeadline1433 none := by
  unfold eaRoute at h; simp [actionDeadline1433]; omega

theorem absent_EA_longer_iff (comm : Nat) :
    (∃ req ea, eaRoute comm req ea ∧ actionDeadline1433 none < actionDeadline1433 (some ea)) ↔
      10 < comm := by
  constructor
  · rintro ⟨req, ea, h, h2⟩; unfold eaRoute at h; simp [actionDeadline1433] at h2; omega
  · intro h
    exact ⟨comm + 10, comm + 30, by unfold eaRoute; omega, by simp [actionDeadline1433]; omega⟩

/-- Standing: any condómino who did not approve.
Source: DL 47344/1966 [anexo] art. 1433 n.º 1 (vigor 1995-01-01) "a requerimento de qualquer
condómino que as não tenha aprovado"; n.º 3 "No prazo de 30 dias … centro de arbitragem". -/
def standing1433 (v : Vote) : Bool := v != .favor
def arbitration1433Days : Nat := 30

/-- The condomínio rule coincides with reading A of 178.º. -/
theorem standing1433_eq_A : standing1433 = standingA := rfl

/-- Source: DL 47344/1966 [anexo] art. 1435 n.º 4 (vigor 1995-01-01) "o período de funções é, salvo
disposição em contrário, de um ano"; art. 1436 q) (vigor 2022-04-10) "no prazo máximo de 10
dias". -/
def adminTerm1435 (c : Cal) : Nat := c.y1
def debtDecl1436Days : Nat := 10

/-! ## 12. Ordering of caducidade / prescrição periods -/

theorem d180_lt_six_months (c : Cal) (hc : c.ok) : recog188Days < c.m6 := by
  unfold Cal.ok at hc; unfold recog188Days; omega

theorem caducidade_chain (c : Cal) (hc : c.ok) :
    actionDeadline1433 none < recog188Days ∧ recog188Days < deadline178 c 0 none ∧
    deadline178 c 0 none < c.y1 ∧ c.y1 < c.y3 ∧ c.y3 < ordinary309 c := by
  unfold Cal.ok at hc
  simp [actionDeadline1433, recog188Days, deadline178, ordinary309]; omega

/-- The 1-year anulação of 287.º outlasts every deliberation challenge (178.º, 1433.º) and the
sale-specific periods (890.º, 891.º), and is outlasted by the 3 years of 498.º and 291.º n.º 2. -/
theorem p287_between (c : Cal) (hc : c.ok) (imm : Bool) :
    period890 c imm ≤ c.y1 ∧ period891 c < c.y1 ∧ c.m6 < c.y1 ∧ c.y1 < c.y3 := by
  unfold Cal.ok at hc
  unfold period890 period891; split <;> omega

end Law.Civil.Obrigacoes2
