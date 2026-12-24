import Law.Common

/-!
# Código de Processo do Trabalho — deadlines, pleadings, dismissal litigation, back pay,
# work-accident procedure, collective-dismissal challenge, appeals

## What is formalized (text read from `data/dre.sqlite3`; `DL 480/1999 [anexo]` unless stated)
* **Calendar machinery** (re-stated locally): férias judiciais (`Lei 62/2013 [decreto]` art. 28),
  mandatory holidays (`Lei 7/2009 [anexo]` art. 234 n.º 1), CPC art. 138 n.ºs 1–2 (continuity,
  suspension in férias except urgent processes, roll-forward to the next open day), Código Civil
  art. 279 b), e) (`DL 47344/1966 [anexo]`, end on Sunday/holiday — and férias for acts in court —
  moves to the next business day).
* **Urgency** art. 26 n.º 1; **appeals** arts. 79, 79-A, 80, 81 n.ºs 3, 5, 82 n.º 1, 83 n.ºs 1–2, 4,
  with CPC art. 629 n.º 1 and the alçadas of `Lei 62/2013` art. 44 n.º 1.
* **Common action**: arts. 54 n.º 2, 56 a), 58 n.ºs 1–2, 60 n.ºs 1–2, 60-A n.º 2, 62 n.º 2, 63 n.º 2,
  64, 65, 72 n.º 3, 73 n.º 1.
* **Suspension of dismissal** (procedimento cautelar): CT art. 386, arts. 33-B n.º 1, 34 n.ºs 1–2,
  35 n.º 1, 36 n.º 3, 37, 38, 40 n.º 3, 40-A n.º 1 a).
* **Action contesting individual dismissal**: CT arts. 387 n.º 2, 390 n.ºs 1–2, 391 n.ºs 1, 3;
  CPT arts. 98-F n.º 1, 98-G, 98-H, 98-I n.º 4, 98-J n.ºs 2–3, 98-L n.ºs 1, 4, 98-N n.º 1,
  98-O, 98-P.
* **Work-accident procedure**: arts. 100 n.º 5, 102 n.º 1, 106 n.º 2, 108 n.ºs 2, 4–5, 119 n.ºs 1–2, 4,
  120, 121 n.º 3, 122 n.º 2, 128, 129 n.ºs 1 b), 3, 131 n.º 1, 133, 138 n.º 2, 139 n.ºs 1–2,
  143, 145 n.º 5, 146 n.ºs 1–2, 148 n.º 2.
* **Collective dismissal challenge**: CT art. 388 n.º 2; CPT arts. 31 n.º 2, 156 n.ºs 1, 5, 157,
  158 n.ºs 2–3.

Units: days are `Nat` day numbers (`Date.toDays`); money in integer cents; indemnities in units of
the monthly base pay (30 days of pay = 1 month, as in CT 391/392 "dias de retribuição base").

## FINDINGS
* `urgente_le_naoUrgente`, `recurso_despedimento_verao`: the dismissal action and the accident
  procedure are urgent (26 n.º 1 a), e)), so the 15-day appeal period of 80 n.º 2 runs during the
  férias judiciais, whereas the 30-day period of a common labour action is suspended (CPC 138 n.º 1):
  a judgment notified on 20 July 2026 must be appealed by 4 August 2026 in a dismissal case but only
  by 30 September 2026 in a professional-category case — though **both** are "sempre recorríveis"
  under the same alínea a) of art. 79 (`art79a_split_urgency`). Modelling choice: `Acao.despedimento`
  is the special action of 26 n.º 1 a) / 98-B ff.; a dismissal litigated in the common action (e.g.
  verbal dismissal) is also covered by 79 a) but is not urgent (save 26 n.º 1 b), c)), and the
  notification day is taken as given (CPC 248's presumed-notification dilation is not modelled).
* `relacao_dismissal_value_independent`, `relacao_admissivel_iff`: for dismissal cases appeal to the
  Relação never depends on the value — consistent with 98-P n.º 2/3 (the value is only fixed at the
  end, or in the dispatch admitting the appeal) — the theorem itself is definitional and 98-P is not
  formalized; for other matters the **value-based** test of CPC 629 n.º 1 is exactly
  "value > 5000 € and sucumbência > 2500 €" and is monotone (`relacao_mono`). Not modelled: the
  value-independent cases of CPC 629 n.ºs 2–3 (competence, caso julgado, uniform jurisprudence,
  indeferimento liminar, …), which 79 preserves ("Sem prejuízo do disposto no artigo 629.º"), and the
  "fundada dúvida" proviso of 629 n.º 1; `admissivelRelacao` is thus a lower bound on admissibility.
* `contestacao_max_30`: stacking 58 n.º 1 (MP declares patronage on the last day; the 10 days restart)
  and 58 n.º 2 (≤ 10 days' extension), the labour defendant's longest possible window is exactly the
  CPC's *ordinary* 30 days (569 n.º 1), never more.
* `testemunhas_le_3_factos` (**historical only**): art. 65 was revoked by Lei 107/2019 art. 7 with
  effect from 2019-10-09 (the DB marks it `revoked = 1`); under the pre-2019 text a party could use
  n witnesses only if it had ≥ ⌈n/3⌉ facts to prove (n ≤ 3·facts). The model also ignores 65's
  proviso that witnesses who declared they knew nothing are not counted.
* `deferimento_readings`: 36 n.º 3 (decision deferred 8 days "se não tiverem decorrido mais de 30
  dias") is **redundant** whenever 34 n.º 1 (hearing within 15 days) is respected, under both readings
  (condition checked at the hearing or at the decision), **provided** the 34 n.º 1 despacho that
  schedules the hearing is given within 7 days of the requerimento's entry (the 15 days run from that
  despacho, not from the entry); with a despacho on day 8 reading (ii) can already fail. The two
  readings differ exactly for hearings held on days 23–30.
* `r37_conflitos_iff`, `r37_ambas_redundante`, `r37_literal_conflict`, `r37_priority_sound`: art. 37
  n.ºs 1–3 overlap. Under the distributive reading of n.º 1 ("falta de comparência injustificada do
  requerente, ou de ambas as partes") the "ambas as partes" clause is idle (it is implied by the
  requerente's unjustified absence), and conflicts arise exactly when the requerente is unjustifiably
  absent and the requerido absent at all (refuse vs grant / decide on the record), or the requerente
  is justifiably absent and the requerido unjustifiably absent without the 34 n.º 3/4 documents
  (grant vs decide on the record). Under the literal reading ("ambas" absent for any reason) the
  clause is not idle but conflicts with n.º 3 when both are justifiably absent. A priority reading
  (unjustified absence of the requerente first) is a function that agrees with the numbers wherever
  they prescribe a single outcome and always picks a prescribed outcome.
* `perverse_incentive_98GH`: in the audiência de partes of the dismissal action, an unjustified
  **first** absence only leads to the next phase (98-G/98-H n.º 1), whereas a justified first absence
  followed by an unjustified second one is **terminal** (illicitude for the employer, absolution for
  the worker, 98-G n.º 4 b), 98-H n.º 3 b)). This concerns the absence of **one** party only: by
  98-H n.º 4 (n.º 3 b) applied to "ambas as partes") a joint unjustified first absence may already end
  the case, which is not modelled. `ambas_faltam_trabalhador_perde`: if both, having justifiably missed
  the first date, miss the second date unjustifiably, the worker loses (98-H n.º 4).
* `inicio_eq_max`, `intercalares_antitone`, `atraso_custa_um_dia`, `deducao_b_le_30`,
  `deducao_b_ferias_example`: the 390 n.º 2 b) deduction makes back pay start at
  max(dismissal, filing − 30); each day of delay beyond 30 costs exactly one day of pay; with the
  60-day limit of 387 n.º 2 counted in plain days the deduction is ≤ 30 days of pay, **but** under
  CC 279 e) (end falling in férias judiciais moves to the next business day) a dismissal on 20 June 2026
  can be challenged until 1 September 2026, so the deduction can reach 43 days.
* `estadoB_le_estadoA`, `estadoA_le`, `estadoA_noExcl`, `estado_ferias_example`: 98-N/98-O (State pays
  back pay "após o decurso de 12 meses" not counting the excluded periods) — the two readings (State
  pays every day after the clock reaches 12 months vs. only non-excluded days) are ordered; State days
  ≤ elapsed − 12 months, with equality when nothing is excluded; with only the férias judiciais
  excluded (98-O c)), although the action itself is urgent and runs in férias, a formulário filed on
  12 January 2026 only reaches the State's 365 counted days on 31 March 2027 (State pays from
  1 April 2027). Modelling choice: "12 meses" of counted time = 365 counted days.
* `ind98J_floor_iff`, `ind98J_ge_mid391`: the 98-J n.º 3 a) default sanction "no mínimo 30 dias por
  ano ou fração" is absorbed by the 3-month floor of CT 391 n.º 3 for seniority ≤ 3 years (fractions)
  and binds from the 4th year; it always equals at least the midpoint of the 15–45 range of 391 n.º 1
  (by definition: the 98-J minimum *is* 30 days per year). `ind98J` is the statutory **minimum**, not
  the award. `default_no_exclusion` (definitional): an employer that filed no articulado can never
  obtain exclusion of reinstatement (CT 392), because 98-J n.º 2 requires the request in that
  articulado. The other default of 98-J n.º 3 (articulado filed without the disciplinary procedure)
  is not covered by the theorem.
* `cautelar_deadline_readings`: CT 386 "cinco dias úteis": received on 14 July 2026 the period ends
  21 July 2026 if only weekends/holidays are skipped, but 1 September 2026 if CC 279 e) (férias for
  acts in court) is applied to the end day.
* `prazo128_mono`, `prazo128_unbounded`: 128 + 129 n.º 1 b): the defence deadline runs from the last
  citation and each defendant may indicate a further responsible entity, so the common deadline is
  monotone in later citations and has **no statutory upper bound**. Both theorems are near-definitional
  (`prazo128` is `max + 15`); the unbounded quantity is the end of the pleading phase (the deadline of
  the last-cited defendant), since an indicating defendant has already contested.
* `junta_distributive_infeasible`, `junta_collective_feasible`: 139 n.ºs 1–2: with a three-member
  junta, "pelo menos dois médicos das mesmas especialidades" read per specialty is unsatisfiable as
  soon as two specialties were involved; only the collective reading is coherent.
* `valorTI_vs_vencidas`: 120 n.º 2's two valuation rules for temporary incapacity coincide in
  ordering with the 5-year mark (sum of overdue daily payments ≤ 5 × annual iff ≤ 1825 days).
* `tecnico_majority_wins`, `tecnico_absolute_gap`: 157 n.º 4 under the plurality reading always picks
  the absolute-majority designee when there is one; under the absolute-majority reading the rule has
  a gap (no majority and no top tie, e.g. 2–1–1–1).
* `relatorio_literal_earlier_iff`, `relatorio_max_ge`: 158 n.º 2 read literally makes the report due
  30 days after the nomination of the extra assessors, which is **earlier** than the default
  (30 days after the technicians' designation period) iff the extra assessors are nominated before
  that period ends; the reading "30 days after the later event" dominates both.
* `cadeia98_max`: the pleading chain of the dismissal action (98-F → 98-I → 98-L → 98-L n.º 4) takes
  at most 60 days of statutory time, a sixth of the 12-month State-payment clock of 98-N.

## Deliberately left out
* Judicial discretion (39 n.º 1 "probabilidade séria", 109, 114 conformity), evidence weighing.
* Tolerância de ponto (CPC 138 n.º 3), municipal holidays, Corpo de Deus moving with Easter is
  included; the six-month exception of CPC 138 n.º 1 is not needed (all CPT periods are shorter).
* CPC 139 n.º 5 late-payment days (formalized in `Law/Processo/Civil.lean`), CT 391/392 ranges in
  full (`Law/Trabalho/Compensacao.lean`); here only the floors needed for 98-J are re-stated.
* Execution (88–98-A), contencioso of associations (162–186-S), contraordenações (186-K ff.).
* Arts. 84–86 ("agravos") are still present in the DB with vigor 1900-01-01 although the agravo no
  longer exists alongside 79-A/83-A; they are not formalized.
-/

namespace Law.Processo.Trabalho

open Law

/-! ## §0 Calendar machinery (re-stated locally) -/

/-- Day number of a calendar date. -/
def dia (y m d : Nat) : Nat := Date.toDays ⟨y, m, d⟩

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

/-- Férias judiciais.
Source: Lei 62/2013 [decreto] art. 28 (vigor 1900-01-01) "As férias judiciais decorrem de 22 de
dezembro a 3 de janeiro, do Domingo de Ramos à Segunda-Feira de Páscoa e de 16 de julho a 31 de
agosto." -/
def ferias (n : Nat) : Bool :=
  let t := Date.ofDays n
  let e := (pascoa t.y).toDays
  (t.m == 12 && t.d ≥ 22) || (t.m == 1 && t.d ≤ 3) || (t.m == 7 && t.d ≥ 16) || t.m == 8 ||
  (e - 7 ≤ n && n ≤ e + 1)

/-- Mandatory holidays (Corpo de Deus = Easter + 60).
Source: Lei 7/2009 [anexo] art. 234 n.º 1 (vigor 2016-04-02) "1 de janeiro, de Sexta-Feira Santa, de
Domingo de Páscoa, 25 de abril, 1 de maio, de Corpo de Deus, 10 de junho, 15 de agosto, 5 de outubro,
1 de novembro, 1, 8 e 25 de dezembro". -/
def feriado (n : Nat) : Bool :=
  let t := Date.ofDays n
  let e := (pascoa t.y).toDays
  [(1, 1), (4, 25), (5, 1), (6, 10), (8, 15), (10, 5), (11, 1), (12, 1), (12, 8), (12, 25)].contains
    (t.m, t.d) || n + 2 == e || n == e || n == e + 60

def fimDeSemana (n : Nat) : Bool := (n + 2) % 7 ≥ 5
def domingo (n : Nat) : Bool := (n + 2) % 7 == 6

/-- Courts closed (CPC 138 n.º 2): weekends and holidays. -/
def encerrado (n : Nat) : Bool := fimDeSemana n || feriado n

/-- Counting `k` days after day `d`, skipping days with `susp`; `fuel` bounds the walk. -/
def walk (susp : Nat → Bool) : (fuel d k : Nat) → Nat
  | 0, d, _ => d
  | _ + 1, d, 0 => d
  | f + 1, d, k + 1 => if susp (d + 1) then walk susp f (d + 1) (k + 1) else walk susp f (d + 1) k

/-- Move to the first day `≥ x` that is not `closed`. -/
def roll (closed : Nat → Bool) : (fuel x : Nat) → Nat
  | 0, x => x
  | f + 1, x => if closed x then roll closed f (x + 1) else x

/-- Last day of a `k`-day procedural period starting at event day `d`.
Source: Lei 41/2013 [anexo] art. 138 n.ºs 1–2 (vigor 1900-01-01) "O prazo processual … é contínuo,
suspendendo-se, no entanto, durante as férias judiciais, salvo se … se tratar de atos a praticar em
processos que a lei considere urgentes"; "terminar em dia em que os tribunais estiverem encerrados,
transfere-se o seu termo para o 1.º dia útil seguinte". -/
def termoProc (urgente : Bool) (d k : Nat) : Nat :=
  roll encerrado 30 (walk (fun n => !urgente && ferias n) 600 d k)

/-- Substantive period of `k` days ending under CC 279 e): end on Sunday/holiday — and, for acts to
be practised in court, in férias judiciais — moves to the first business day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01) "aos domingos e dias feriados são
equiparadas as férias judiciais, se o acto sujeito a prazo tiver de ser praticado em juízo". -/
def termoCC (emJuizo : Bool) (d k : Nat) : Nat :=
  if domingo (d + k) || feriado (d + k) || (emJuizo && ferias (d + k)) then
    -- "transfere-se para o primeiro dia útil": skip Saturdays too once the end has to move
    roll (fun n => fimDeSemana n || feriado n || (emJuizo && ferias n)) 60 (d + k)
  else d + k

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

theorem walk_noSusp (f d k : Nat) (h : k ≤ f) : walk (fun _ => false) f d k = d + k := by
  induction f generalizing d k with
  | zero => simp [walk]; omega
  | succ f ih =>
    cases k with
    | zero => simp [walk]
    | succ k => simp only [walk]; simp; rw [ih (d + 1) k (by omega)]; omega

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

/-- **Urgent periods never end later**: for any start day, an urgent `k`-day period ends no later
than a non-urgent `k'`-day period with `k ≤ k'` (CPC 138 n.º 1 suspension only delays). -/
theorem urgente_le_naoUrgente (d k k' : Nat) (hk : k ≤ k') (hk' : k' ≤ 600) :
    termoProc true d k ≤ termoProc false d k' := by
  unfold termoProc
  apply roll_mono
  have e : (fun n => !true && ferias n) = fun _ => false := by funext n; simp
  rw [e, walk_noSusp 600 d k (by omega)]
  have := walk_ge (fun n => !false && ferias n) 600 d k'
  omega

/-! ## §1 Urgency and appeals (arts. 26, 79, 79-A, 80, 81, 83) -/

/-- Kinds of action relevant to arts. 26 and 79. -/
inductive Acao
  | categoria          -- determinação da categoria profissional
  | despedimento       -- impugnação da regularidade e licitude do despedimento
  | despedimentoColetivo
  | reintegracao
  | validadeContrato
  | acidente
  | doencaProfissional
  | previdencia        -- contencioso das instituições de previdência / associações
  | reconhecimentoContrato
  | comum
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 26 n.º 1 a), d), e), i) (vigor 2019-10-09) "Têm natureza urgente:
a) A acção de impugnação da regularidade e licitude do despedimento; … d) A acção de impugnação de
despedimento colectivo; e) As acções emergentes de acidente de trabalho e de doença profissional; …
i) A ação de reconhecimento da existência de contrato de trabalho." -/
def urgente : Acao → Bool
  | .despedimento | .despedimentoColetivo | .acidente | .doencaProfissional
  | .reconhecimentoContrato => true
  | _ => false

/-- Source: DL 480/1999 [anexo] art. 79 a)–c) (vigor 1900-01-01) "independentemente do valor da causa
e da sucumbência, é sempre admissível recurso para a Relação: a) Nas ações em que esteja em causa a
determinação da categoria profissional, o despedimento do trabalhador …, a reintegração … e a
validade ou subsistência do contrato de trabalho; b) … acidente de trabalho ou de doença profissional;
c) … contencioso das instituições de previdência …". -/
def sempreRecorrivel : Acao → Bool
  | .categoria | .despedimento | .despedimentoColetivo | .reintegracao | .validadeContrato
  | .acidente | .doencaProfissional | .previdencia => true
  | _ => false

/-- Alçada of the first instance (cents).
Source: Lei 62/2013 [decreto] art. 44 n.º 1 (vigor 1900-01-01) "a dos tribunais de primeira
instância é de (euro) 5000". -/
def alcada1 : Int := 500000
/-- Source: Lei 62/2013 [decreto] art. 44 n.º 1 (vigor 1900-01-01) "a alçada dos tribunais da Relação
é de (euro) 30 000". -/
def alcadaRel : Int := 3000000

/-- Source: Lei 41/2013 [anexo] art. 629 n.º 1 (vigor 1900-01-01) "só é admissível quando a causa
tenha valor superior à alçada do tribunal de que se recorre e a decisão impugnada seja desfavorável
ao recorrente em valor superior a metade da alçada desse tribunal". -/
def admissivelValor (alcada valor sucumb : Int) : Bool := valor > alcada && 2 * sucumb > alcada

/-- Appeal to the Relação from a first-instance labour court (79 + CPC 629 n.º 1). Only the art. 79 and
value/sucumbência grounds are modelled; the value-independent grounds of CPC 629 n.ºs 2–3 and the
"fundada dúvida" proviso of 629 n.º 1 are not, so `true` is sufficient but not necessary. -/
def admissivelRelacao (a : Acao) (valor sucumb : Int) : Bool :=
  sempreRecorrivel a || admissivelValor alcada1 valor sucumb

/-- Decisions with the short (15-day) period of 80 n.º 2 apart from urgency. -/
inductive Decisao
  | final
  | interlocutoria79A2   -- 79-A n.º 2
  | interlocutoria79A5   -- 79-A n.º 5 (recurso único após trânsito)
  | revista671_2_4       -- CPC 671 n.ºs 2 e 4
  deriving DecidableEq, Repr

/-- Source: DL 480/1999 [anexo] art. 80 n.ºs 1–3 (vigor 1900-01-01) "O prazo de interposição do
recurso de apelação ou de revista é de 30 dias." / "Nos processos com natureza urgente, bem como nos
casos previstos nos n.os 2 e 5 do artigo 79.º-A … e … n.os 2 e 4 do artigo 671.º …, o prazo … é de
15 dias." / "Se o recurso tiver por objecto a reapreciação da prova gravada, … acrescem 10 dias." -/
def prazoRecurso (urg : Bool) (d : Decisao) (provaGravada : Bool) : Nat :=
  (if urg || d != .final then 15 else 30) + (if provaGravada then 10 else 0)

/-- Source: DL 480/1999 [anexo] art. 81 n.ºs 3, 5 (vigor 1900-01-01) "Em prazo idêntico ao da
interposição do recurso, pode o recorrido responder" / "Havendo recurso subordinado, deve ser
interposto no mesmo prazo da alegação do recorrido". Last day for the respondent's alegação and for a
subordinate appeal, counted from the day `n` on which the appeal is notified to the respondent. -/
def termoResposta (urg : Bool) (d : Decisao) (pg : Bool) (n : Nat) : Nat :=
  termoProc urg n (prazoRecurso urg d pg)

/-- Source: Lei 41/2013 [anexo] art. 638 n.ºs 1, 7 (vigor 1900-01-01) "O prazo para a interposição
do recurso é de 30 dias …, reduzindo-se para 15 dias nos processos urgentes …" / "acrescem 10 dias".
The CPC counterpart for final decisions. -/
def prazoRecursoCPC (urg pg : Bool) : Nat := (if urg then 15 else 30) + (if pg then 10 else 0)

/-- Source: DL 480/1999 [anexo] art. 83 n.ºs 1–2, 4 (vigor 1900-01-01) "A apelação tem efeito
meramente devolutivo" / "pode obter o efeito suspensivo se … requerer a prestação de caução da
importância em que foi condenado" / "prazo, não excedente a 10 dias, para a prestação de caução". -/
def efeitoSuspensivo83 (requereuCaucao : Bool) (diaCaucao prazoFixado : Nat) : Bool :=
  requereuCaucao && prazoFixado ≤ 10 && diaCaucao ≤ prazoFixado

/-- Source: DL 480/1999 [anexo] art. 40 n.º 3 (vigor 1900-01-01) "efeito suspensivo se, no ato de
interposição, o recorrente depositar … a quantia correspondente a seis meses de retribuição do
recorrido, acrescida das correspondentes contribuições para a segurança social". Deposit in units of
10⁻⁵ cent (`taxaSS` in milli-percent). -/
def deposito40 (retribMensal taxaSS : Int) : Int := 6 * retribMensal * (100000 + taxaSS)

/-- 80 agrees with CPC 638 for final decisions, for every combination of urgency/recorded evidence. -/
theorem art80_eq_cpc638 (u pg : Bool) : prazoRecurso u .final pg = prazoRecursoCPC u pg := by
  cases u <;> cases pg <;> rfl

/-- **Art. 79 a) is split by art. 26**: both the professional-category action and the dismissal
action are always appealable, but only the latter is urgent, so the final-decision appeal periods
are 30 vs 15 days. -/
theorem art79a_split_urgency :
    sempreRecorrivel .categoria = true ∧ sempreRecorrivel .despedimento = true ∧
    prazoRecurso (urgente .categoria) .final false = 30 ∧
    prazoRecurso (urgente .despedimento) .final false = 15 := by decide

/-- Every urgent action except the "reconhecimento de contrato" one is always appealable: the urgent
actions of art. 26 n.º 1 a), d), e) all fall under art. 79 a)/b). -/
theorem urgente_sempreRecorrivel (a : Acao) (h : urgente a = true) (h' : a ≠ .reconhecimentoContrato) :
    sempreRecorrivel a = true := by
  cases a <;> simp_all [urgente, sempreRecorrivel]

/-- The appeal period depends only on urgency, kind and recorded evidence, and is 15–40 days. -/
theorem prazoRecurso_bounds (u : Bool) (d : Decisao) (pg : Bool) :
    15 ≤ prazoRecurso u d pg ∧ prazoRecurso u d pg ≤ 40 := by
  cases u <;> cases d <;> cases pg <;> decide

/-- **Summer example**: notified on 20 July 2026, the final decision in a dismissal action must be
appealed by 4 August 2026 (urgent, runs in férias); in a professional-category action, by
30 September 2026 (30 days suspended until 31 August). -/
theorem recurso_despedimento_verao :
    Date.ofDays (termoProc (urgente .despedimento) (dia 2026 7 20)
      (prazoRecurso (urgente .despedimento) .final false)) = ⟨2026, 8, 4⟩ ∧
    Date.ofDays (termoProc (urgente .categoria) (dia 2026 7 20)
      (prazoRecurso (urgente .categoria) .final false)) = ⟨2026, 9, 30⟩ := by decide +kernel

/-- For dismissal-type matters admissibility to the Relação is independent of value and
sucumbência (so the late fixing of the value under 98-P n.ºs 2–3 can never affect it). -/
theorem relacao_dismissal_value_independent (a : Acao) (h : sempreRecorrivel a = true)
    (v s v' s' : Int) : admissivelRelacao a v s = admissivelRelacao a v' s' := by
  simp [admissivelRelacao, h]

/-- For the other matters, the value-based ground (CPC 629 n.º 1) holds iff value > 5000 € and
sucumbência > 2500 € (CPC 629 n.ºs 2–3 not modelled). -/
theorem relacao_admissivel_iff (a : Acao) (h : sempreRecorrivel a = false) (v s : Int) :
    admissivelRelacao a v s = true ↔ v > 500000 ∧ s > 250000 := by
  simp [admissivelRelacao, admissivelValor, h, alcada1]; omega

/-- Monotonicity of admissibility in value and sucumbência. -/
theorem relacao_mono (a : Acao) (v s v' s' : Int) (hv : v ≤ v') (hs : s ≤ s')
    (h : admissivelRelacao a v s = true) : admissivelRelacao a v' s' = true := by
  simp [admissivelRelacao, admissivelValor, alcada1] at *
  rcases h with h | ⟨h1, h2⟩
  · exact Or.inl h
  · exact Or.inr ⟨by omega, by omega⟩

/-! ## §2 Common declarative action: pleadings and trial (arts. 54–73) -/

/-- Source: DL 480/1999 [anexo] art. 54 n.º 2 (vigor 1900-01-01) "o juiz designa uma audiência de
partes, a realizar no prazo de 15 dias". -/
def prazoAudienciaPartes : Nat := 15
/-- Source: DL 480/1999 [anexo] art. 56 a) (vigor 1900-01-01) "Ordenar a notificação imediata do réu
para contestar no prazo de 10 dias". -/
def prazoContestacao : Nat := 10
/-- Source: DL 480/1999 [anexo] art. 58 n.º 2 (vigor 1900-01-01) "pode ser prorrogado, até 10 dias, o
prazo para apresentar a contestação". -/
def maxProrrogacao58 : Nat := 10
/-- Source: Lei 41/2013 [anexo] art. 569 n.º 1 (vigor 1900-01-01) "O réu pode contestar no prazo de
30 dias a contar da citação". -/
def prazoContestacaoCPC : Nat := 30

/-- Effective last day (counted from the audiência de partes) of the labour contestação.
Source: DL 480/1999 [anexo] art. 58 n.º 1 (vigor 1900-01-01) "deve, dentro do prazo inicial para
oferecimento da contestação, declarar no processo que assumiu esse patrocínio, contando-se o prazo
para contestar a partir dessa declaração"; n.º 2 (extension ≤ 10). `decl = none` if MP does not act. -/
def fimContestacao (decl : Option Nat) (prorr : Nat) : Nat :=
  (match decl with | none => 0 | some δ => δ) + prazoContestacao + prorr

/-- **58 n.ºs 1 + 2 stacked reach exactly the CPC's 30 days**: for every valid declaration day
(within the initial 10) and every extension (≤ 10), the window is ≤ 30 days, and 30 is attained. -/
theorem contestacao_max_30 :
    (∀ (decl : Option Nat) (p : Nat), (∀ δ, decl = some δ → δ ≤ prazoContestacao) →
      p ≤ maxProrrogacao58 → fimContestacao decl p ≤ prazoContestacaoCPC) ∧
    fimContestacao (some 10) 10 = prazoContestacaoCPC := by
  refine ⟨?_, rfl⟩
  intro decl p hd hp
  cases decl with
  | none => simp [fimContestacao, prazoContestacao, prazoContestacaoCPC, maxProrrogacao58] at *; omega
  | some δ =>
    have := hd δ rfl
    simp [fimContestacao, prazoContestacao, prazoContestacaoCPC, maxProrrogacao58] at *; omega

/-- Reply periods.
Source: DL 480/1999 [anexo] art. 60 n.ºs 1–2 (vigor 1900-01-01) "Se o valor da causa exceder a alçada
do tribunal e tiver havido reconvenção, pode o autor responder … no prazo de 15 dias." / "pode,
igualmente, o autor responder à contestação, no prazo de 10 dias, se o réu tiver usado da faculdade
prevista no n.º 4 do artigo 398.º"; art. 60-A n.º 2 (vigor 1900-01-01) "Tendo havido oposição à
reintegração, o autor pode sempre responder à contestação no prazo de 10 dias." -/
def prazoResposta (valor : Int) (reconvencao uso398 oposicaoReint : Bool) : Option Nat :=
  if valor > alcada1 && reconvencao then some 15
  else if uso398 || oposicaoReint then some 10
  else none

/-- A reply is available for a reconvention only above the alçada (60 n.º 1); below it, absent the
398 n.º 4 / 60-A cases, there is no reply at all. -/
theorem resposta_reconv_iff (v : Int) :
    prazoResposta v true false false = some 15 ↔ v > 500000 := by
  simp [prazoResposta, alcada1]

/-- Source: DL 480/1999 [anexo] art. 62 n.º 2 (vigor 1900-01-01) "A audiência prévia deve realizar-se
no prazo de 20 dias". -/
def prazoAudienciaPrevia : Nat := 20

/-- Statutory upper bound on the pleading phase of the common action, from the despacho liminar:
audiência de partes (≤ 15), contestação (≤ 30 with 58), reply (≤ 15), audiência prévia (≤ 20). -/
def cadeiaComum (aud contest resp prev : Nat) : Nat := aud + contest + resp + prev

theorem cadeiaComum_max (aud c r p : Nat) (h1 : aud ≤ prazoAudienciaPartes) (h2 : c ≤ prazoContestacaoCPC)
    (h3 : r ≤ 15) (h4 : p ≤ prazoAudienciaPrevia) : cadeiaComum aud c r p ≤ 80 := by
  simp [cadeiaComum, prazoAudienciaPartes, prazoContestacaoCPC, prazoAudienciaPrevia] at *; omega

/-- Source: DL 480/1999 [anexo] art. 63 n.º 2 (vigor 1900-01-01) "O rol de testemunhas pode ser
alterado ou aditado até 20 dias antes da data em que se realize a audiência final, sendo a parte
contrária notificada para usar, querendo, de igual faculdade no prazo de 5 dias." -/
def rolAlteravel (diaAlteracao diaAudiencia : Nat) : Bool := diaAlteracao + 20 ≤ diaAudiencia

/-- The counter-party's 5-day window (from the notification on day `n ≥ a`) — if notified by the day
after the alteration — always closes at least 14 days before the hearing. -/
theorem rol_contraparte_antes (a n t : Nat) (h : rolAlteravel a t = true) (hn : n ≤ a + 1) :
    n + 5 + 14 ≤ t := by
  simp [rolAlteravel] at h; omega

/-- Source: DL 480/1999 [anexo] art. 64 n.ºs 1–2 (vigor 1900-01-01) "não podem oferecer mais de 10
testemunhas …; nas ações de valor não superior à alçada … reduzido para metade." / "No caso de
reconvenção, as partes podem oferecer ainda 10 testemunhas". -/
def maxTestemunhas (valor : Int) (reconv : Bool) : Nat :=
  (if valor ≤ alcada1 then 10 / 2 else 10) + (if reconv then 10 else 0)

/-- **Revoked**: art. 65 was revoked by Lei 107/2019 art. 7, in force from 2019-10-09 (DB `revoked = 1`);
kept only as a historical model of the pre-2019 rule.
Source: DL 480/1999 [anexo] art. 65 (vigor 1900-01-01, revoked) "Sobre cada facto que se propõe provar não
pode a parte produzir mais de três testemunhas". `a` lists, for each witness heard, the fact (index)
on which (s)he testifies first. -/
def porFactoOk (a : List Nat) : Prop := ∀ f, a.count f ≤ 3

theorem count_split (a : List Nat) (f : Nat) :
    a.length = a.count f + (a.filter (fun x => x != f)).length := by
  induction a with
  | nil => simp
  | cons x xs ih =>
    by_cases h : x = f
    · subst h; simp; omega
    · simp [h]; omega

/-- **(Historical, pre-2019-10-09) 65 forced enough facts**: n witnesses (each on some fact `< facts`) need `n ≤ 3·facts`. -/
theorem testemunhas_le_3_factos (facts : Nat) : ∀ (a : List Nat), (∀ x ∈ a, x < facts) →
    porFactoOk a → a.length ≤ 3 * facts := by
  induction facts with
  | zero => intro a ha _; cases a with
    | nil => simp
    | cons x xs => have := ha x (by simp); omega
  | succ k ih =>
    intro a ha hc
    have hsplit := count_split a k
    have h1 := hc k
    have h2 := ih (a.filter (fun x => x != k))
      (by intro x hx; simp at hx; have := ha x hx.1; omega)
      (by intro f; have := hc f; exact Nat.le_trans ((List.filter_sublist).count_le f) this)
    omega

/-- Source: DL 480/1999 [anexo] art. 72 n.º 3 (vigor 1900-01-01) "é dada a palavra, por uma só vez e
por tempo não excedente a uma hora, primeiro ao advogado do autor e depois ao advogado do réu";
art. 73 n.º 1 (vigor 1900-01-01) "A sentença é proferida no prazo de 30 dias." (minutes, days) -/
def maxAlegacoesMin : Nat := 60
def prazoSentenca : Nat := 30

/-! ## §3 Suspension of dismissal (CT 386; CPT 33-B, 34–40-A) -/

/-- Last day to request suspension, reading A: five business days (weekends/holidays skipped).
Source: Lei 7/2009 [anexo] art. 386 (vigor 1900-01-01) "no prazo de cinco dias úteis a contar da data
da recepção da comunicação de despedimento". -/
def termo386A (rececao : Nat) : Nat := walk encerrado 60 rececao 5

/-- Reading B: as A, plus CC 279 e) (the request is an act in court, so an end falling in férias
judiciais moves to the first business day after them). -/
def termo386B (rececao : Nat) : Nat :=
  roll (fun n => encerrado n || ferias n) 60 (termo386A rececao)

/-- **Two readings, six weeks apart**: dismissal received on Tuesday 14 July 2026. -/
theorem cautelar_deadline_readings :
    Date.ofDays (termo386A (dia 2026 7 14)) = ⟨2026, 7, 21⟩ ∧
    Date.ofDays (termo386B (dia 2026 7 14)) = ⟨2026, 9, 1⟩ := by decide +kernel

/-- Reading B never ends before reading A. -/
theorem termo386_B_ge_A (r : Nat) : termo386A r ≤ termo386B r := roll_ge _ _ _

/-- Source: DL 480/1999 [anexo] art. 33-B n.º 1 (vigor 2023-05-01) "o Ministério Público dispõe de
20 dias para instaurar o procedimento cautelar"; art. 34 n.ºs 1–2 (vigor 2023-05-01) "audiência
final, que deve realizar-se no prazo de 15 dias" / "pode, no prazo de cinco dias, aderir aos factos";
art. 35 n.º 1 (vigor 1900-01-01) "limitado a três o número de testemunhas por parte". -/
def prazoMP33B : Nat := 20
def prazoAudienciaCautelar : Nat := 15
def prazoAdesao34 : Nat := 5
def maxTestemunhasCautelar : Nat := 3

/-- Art. 36 n.º 3, reading (i): the 30-day condition is checked on the hearing day `h` (days since the
requerimento entered). Note that 34 n.º 1's 15 days run from the scheduling despacho, not from the
entry; `deferimento_readings` makes the despacho day `s` explicit.
Source: DL 480/1999 [anexo] art. 36 n.º 3 (vigor 1900-01-01) "a decisão pode ser proferida no prazo
de 8 dias, se não tiverem decorrido mais de 30 dias a contar da entrada do requerimento inicial". -/
def deferimentoI (h : Nat) : Bool := h ≤ 30
/-- Reading (ii): no more than 30 days have elapsed when the (deferred) decision is given. -/
def deferimentoII (h : Nat) : Bool := h + 8 ≤ 30

/-- **The 30-day proviso of 36 n.º 3 is redundant under 34 n.º 1**, under both readings, when the
scheduling despacho (day `s`) comes within 7 days of the entry; with a despacho on day 8 and the
hearing on the 15th day after it, reading (ii) fails. The readings differ exactly for hearings held
on days 23–30. -/
theorem deferimento_readings :
    (∀ s h, s ≤ 7 → h ≤ s + prazoAudienciaCautelar →
      deferimentoI h = true ∧ deferimentoII h = true) ∧
    deferimentoII (8 + prazoAudienciaCautelar) = false ∧
    (∀ h, deferimentoI h ≠ deferimentoII h ↔ 22 < h ∧ h ≤ 30) := by
  refine ⟨?_, by decide, ?_⟩
  · intro s h hs hh; simp [deferimentoI, deferimentoII, prazoAudienciaCautelar] at *; omega
  · intro h; simp [deferimentoI, deferimentoII]; omega

/-- Attendance at the final hearing of the procedimento cautelar. -/
inductive Comp
  | presente        -- comparece pessoalmente
  | representado    -- mandatário com poderes especiais
  | faltaJ          -- falta justificada, não representado
  | faltaI          -- falta injustificada, não representado
  deriving DecidableEq, Repr

def faltou : Comp → Bool
  | .faltaJ | .faltaI => true
  | _ => false

inductive Res37
  | indeferida | procedente | decideAutos | prossegue
  deriving DecidableEq, Repr

/-- Outcomes prescribed by art. 37 n.ºs 1–3 (all numbers that apply). `literal = true` reads n.º 1's
"ou de ambas as partes" as *any* absence of both; `false` distributes "injustificada".
Source: DL 480/1999 [anexo] art. 37 n.ºs 1–3 (vigor 2023-05-01) "Na falta de comparência injustificada
do requerente, ou de ambas as partes, … a providência é logo indeferida." / "Se o requerido não
comparecer nem justificar a falta no próprio ato …, a providência é julgada procedente, salvo se tiver
havido cumprimento do disposto nos n.os 3 e 4 do artigo 34.º, caso em que o juiz decide com base nos
elementos constantes dos autos" / "Se alguma ou ambas as partes faltarem justificadamente …, o juiz
decide nos termos da segunda parte do número anterior."; art. 38 n.º 1 (vigor 2023-05-01) "Se o
requerido não cumprir injustificadamente o disposto nos n.os 3 e 4 do artigo 34.º, a providência é
decretada." -/
def prescreve37 (literal : Bool) (req rqdo : Comp) (cumpriu34 : Bool) : List Res37 :=
  (if req == .faltaI || (if literal then faltou req && faltou rqdo
                         else req == .faltaI && rqdo == .faltaI) then [.indeferida] else []) ++
  (if rqdo == .faltaI then [if cumpriu34 then .decideAutos else .procedente] else []) ++
  (if req == .faltaJ || rqdo == .faltaJ then [.decideAutos] else [])

/-- A profile is conflicting if two different outcomes are prescribed. -/
def conflito (l : List Res37) : Bool := l.any (fun x => l.any (fun y => x != y))

/-- **Conflicting profiles** (distributive reading): the requerente is unjustifiably absent and the
requerido absent at all (n.º 1 vs n.º 2 or n.º 3), or the requerente justifiably absent and the
requerido unjustifiably absent without having filed the 34 n.º 3/4 documents (n.º 2 vs n.º 3). -/
theorem r37_conflitos_iff (req rqdo : Comp) (c : Bool) :
    conflito (prescreve37 false req rqdo c) = true ↔
      ((req = .faltaI ∧ faltou rqdo = true) ∨ (req = .faltaJ ∧ rqdo = .faltaI ∧ c = false)) := by
  cases req <;> cases rqdo <;> cases c <;> decide

/-- **The distributive reading makes "ou de ambas as partes" idle**: n.º 1 then fires exactly when
the requerente is unjustifiably absent, whatever the requerido does. -/
theorem r37_ambas_redundante (req rqdo : Comp) (c : Bool) :
    (Res37.indeferida ∈ prescreve37 false req rqdo c ↔ req = .faltaI) ∧
    (req == .faltaI || (req == .faltaI && rqdo == .faltaI)) = (req == .faltaI) := by
  cases req <;> cases rqdo <;> cases c <;> decide

/-- Under the literal reading the both-justified profile also conflicts (n.º 1 vs n.º 3). -/
theorem r37_literal_conflict :
    conflito (prescreve37 true .faltaJ .faltaJ false) = true ∧
    conflito (prescreve37 false .faltaJ .faltaJ false) = false := by decide

/-- Priority reading: unjustified absence of the requerente first, then of the requerido, then
justified absences. -/
def decide37 (req rqdo : Comp) (cumpriu34 : Bool) : Res37 :=
  if req == .faltaI then .indeferida
  else if rqdo == .faltaI then (if cumpriu34 then .decideAutos else .procedente)
  else if req == .faltaJ || rqdo == .faltaJ then .decideAutos
  else .prossegue

/-- The priority reading is sound: whenever the numbers prescribe a single outcome it agrees, and it
always picks one of the prescribed outcomes when any is prescribed. -/
theorem r37_priority_sound (req rqdo : Comp) (c : Bool) :
    (conflito (prescreve37 false req rqdo c) = false → prescreve37 false req rqdo c ≠ [] →
      (prescreve37 false req rqdo c).head? = some (decide37 req rqdo c)) ∧
    (prescreve37 false req rqdo c ≠ [] → decide37 req rqdo c ∈ prescreve37 false req rqdo c) := by
  cases req <;> cases rqdo <;> cases c <;> decide

/-- Source: DL 480/1999 [anexo] art. 40-A n.º 1 a) (vigor 2023-05-01) "Se o trabalhador não propuser
a ação de impugnação … dentro de 30 dias, contados da data em que lhe tiver sido notificado o trânsito
em julgado"; n.º 2: not applicable when impugnation was requested under 34 n.º 5 / 98-C.

To bring the action is an act in court, so the end passes the férias judiciais (CC 279 e)). The
other reading: they do not move it, because the action is urgent (26 n.º 1 a) and d)). -/
def caduca40A (impugnacaoRequerida : Bool) (notifTransito propositura : Option Nat) : Bool :=
  !impugnacaoRequerida &&
  match notifTransito with
  | none => false
  | some n => match propositura with
    | none => true
    | some p => p > termoCC true n 30

/-- The 30 days end on 6 August 2025, in the férias judiciais: the last day is 1 September. -/
example : [dia 2025 9 1, dia 2025 9 2].map
    (fun p => caduca40A false (some (dia 2025 7 7)) (some p)) = [false, true] := by
  decide +kernel

/-! ## §4 Action contesting individual dismissal (98-B … 98-P; CT 387, 390–392) -/

/-- Source: Lei 7/2009 [anexo] art. 387 n.º 2 (vigor 1900-01-01) "no prazo de 60 dias, contados a
partir da recepção da comunicação de despedimento ou da data de cessação do contrato, se posterior".
`emJuizo` selects whether CC 279 e) equates férias judiciais to holidays. -/
def termo387 (emJuizo : Bool) (rececao cessacao : Nat) : Nat :=
  termoCC emJuizo (max rececao cessacao) 60

/-- First day of the back-pay period.
Source: Lei 7/2009 [anexo] art. 390 n.º 1 (vigor 1900-01-01) "as retribuições que deixar de auferir
desde o despedimento até ao trânsito em julgado"; n.º 2 b) "A retribuição relativa ao período decorrido
desde o despedimento até 30 dias antes da propositura da acção, se esta não for proposta nos 30 dias
subsequentes ao despedimento". -/
def inicioIntercalares (desp prop : Nat) : Nat := if prop ≤ desp + 30 then desp else prop - 30

/-- Days of back pay (before deductions a) and c)). -/
def diasIntercalares (desp prop transito : Nat) : Nat := transito - inicioIntercalares desp prop

/-- Days deducted under 390 n.º 2 b). -/
def deducaoB (desp prop : Nat) : Nat := inicioIntercalares desp prop - desp

/-- Back pay in cents (daily pay `w`), net of deductions a) (`a`) and c) (`c`, unemployment
benefit). Source: Lei 7/2009 [anexo] art. 390 n.º 2 a), c) (vigor 1900-01-01). -/
def intercalares (w : Int) (desp prop transito : Nat) (a c : Int) : Int :=
  w * (diasIntercalares desp prop transito : Int) - a - c

theorem inicio_eq_max (desp prop : Nat) : inicioIntercalares desp prop = max desp (prop - 30) := by
  simp [inicioIntercalares]; split <;> omega

/-- Filing later never increases back pay days. -/
theorem intercalares_antitone (desp p p' t : Nat) (h : p ≤ p') :
    diasIntercalares desp p' t ≤ diasIntercalares desp p t := by
  simp [diasIntercalares, inicioIntercalares]; split <;> split <;> omega

/-- **Each day of delay beyond 30 days costs exactly one day of pay** (while the trânsito is later). -/
theorem atraso_custa_um_dia (desp p t : Nat) (h : desp + 30 ≤ p) (ht : p + 1 ≤ t + 30) :
    diasIntercalares desp (p + 1) t + 1 = diasIntercalares desp p t := by
  simp [diasIntercalares, inicioIntercalares]; split <;> split <;> omega

/-- **With the 60 days of 387 n.º 2 counted as plain days, deduction b) is at most 30 days**
(dismissal = cessation, communication received no later). -/
theorem deducao_b_le_30 (desp rec prop : Nat) (hr : rec ≤ desp) (hp : prop ≤ max rec desp + 60) :
    deducaoB desp prop ≤ 30 := by
  simp [deducaoB, inicioIntercalares]; split <;> omega

/-- **…but not under CC 279 e)**: dismissal (and receipt) on Saturday 20 June 2026; the 60th day,
19 August, falls in férias judiciais, so the action can be filed on 1 September 2026 and deduction b)
reaches 43 days. -/
theorem deducao_b_ferias_example :
    Date.ofDays (termo387 true (dia 2026 6 20) (dia 2026 6 20)) = ⟨2026, 9, 1⟩ ∧
    Date.ofDays (termo387 false (dia 2026 6 20) (dia 2026 6 20)) = ⟨2026, 8, 19⟩ ∧
    deducaoB (dia 2026 6 20) (termo387 true (dia 2026 6 20) (dia 2026 6 20)) = 43 := by
  decide +kernel

/-- Back pay is monotone in the daily pay and antitone in the deductions. -/
theorem intercalares_mono (w w' : Int) (d p t : Nat) (a c : Int) (h : w ≤ w') :
    intercalares w d p t a c ≤ intercalares w' d p t a c := by
  simp only [intercalares]
  have : (0 : Int) ≤ (diasIntercalares d p t : Int) := Int.natCast_nonneg _
  have := Int.mul_le_mul_of_nonneg_right h this
  omega

/-- Number of days counted by the 12-month clock in the first `l` days after the formulário (day `F`).
Source: DL 480/1999 [anexo] art. 98-O n.º 1 a)–d) (vigor 2019-10-09) "No período de 12 meses referido
no artigo anterior não se incluem: a) Os períodos de suspensão da instância …; b) O período
correspondente à mediação, tentativa de conciliação e ao aperfeiçoamento dos articulados; c) Os
períodos correspondentes a férias judiciais; d) Os períodos em que a causa esteve a aguardar o impulso
processual das partes …". -/
def contados (excl : Nat → Bool) (F : Nat) : Nat → Nat
  | 0 => 0
  | l + 1 => contados excl F l + (if excl (F + l) then 0 else 1)

/-- Reading A of 98-N n.º 1: the State pays every day after the clock has counted `L` days, up to the
notification of the first-instance decision (`l` = days from formulário to notification).
Source: DL 480/1999 [anexo] art. 98-N n.º 1 (vigor 2010-01-01) "o pagamento das retribuições devidas
ao trabalhador após o decurso de 12 meses desde a apresentação do formulário referido no artigo
98.º-C até à notificação da decisão de 1.ª instância seja efectuado pela entidade competente da área
da segurança social". -/
def estadoA (excl : Nat → Bool) (F L : Nat) : Nat → Nat
  | 0 => 0
  | l + 1 => estadoA excl F L l + (if contados excl F l ≥ L then 1 else 0)

/-- Reading B: the State pays only the non-excluded days after the clock has run. -/
def estadoB (excl : Nat → Bool) (F L : Nat) : Nat → Nat
  | 0 => 0
  | l + 1 => estadoB excl F L l + (if contados excl F l ≥ L && !excl (F + l) then 1 else 0)

theorem contados_le (excl : Nat → Bool) (F : Nat) : ∀ l, contados excl F l ≤ l
  | 0 => by simp [contados]
  | l + 1 => by have := contados_le excl F l; simp only [contados]; split <;> omega

theorem estadoB_le_estadoA (excl : Nat → Bool) (F L : Nat) :
    ∀ l, estadoB excl F L l ≤ estadoA excl F L l
  | 0 => by simp [estadoA, estadoB]
  | l + 1 => by
    have := estadoB_le_estadoA excl F L l
    simp only [estadoA, estadoB]
    by_cases h1 : contados excl F l ≥ L <;> by_cases h2 : excl (F + l) = true <;> simp [h1, h2] <;> omega

/-- **The State never pays more than the time elapsed beyond the 12 months.** -/
theorem estadoA_le (excl : Nat → Bool) (F L : Nat) : ∀ l, estadoA excl F L l ≤ l - L
  | 0 => by simp [estadoA]
  | l + 1 => by
    have ih := estadoA_le excl F L l
    have hc := contados_le excl F l
    simp only [estadoA]; split <;> omega

/-- With no exclusions the clock is plain time and the State pays exactly `l − L` days. -/
theorem contados_noExcl (F : Nat) : ∀ l, contados (fun _ => false) F l = l
  | 0 => rfl
  | l + 1 => by simp only [contados, contados_noExcl F l]; simp

theorem estadoA_noExcl (F L : Nat) : ∀ l, estadoA (fun _ => false) F L l = l - L
  | 0 => by simp [estadoA]
  | l + 1 => by
    have ih := estadoA_noExcl F L l
    simp only [estadoA, contados_noExcl F l]; split <;> omega

/-- Partition: days of back pay up to the first-instance notification borne by employer + State. -/
theorem partilha (excl : Nat → Bool) (F L l : Nat) :
    (l - estadoA excl F L l) + estadoA excl F L l = l := by
  have := estadoA_le excl F L l; omega

/-- Day counter for the clock from `F`, running while fewer than `L` days are counted. -/
def relogio (excl : Nat → Bool) (L : Nat) : (fuel d c : Nat) → Nat
  | 0, d, _ => d
  | f + 1, d, c => if c ≥ L then d else relogio excl L f (d + 1) (c + if excl d then 0 else 1)

/-- **Férias still stop the State clock in an urgent action**: formulário on 12 January 2026 (the
period starts the next day, CC 279 b)); excluding only the férias judiciais (98-O n.º 1 c)) — 78 days
in that window (9 + 47 + 13 + 9, the last being the 2027 Easter férias, Palm Sunday 21 March to Easter
Monday 29 March) — the 365th counted day is completed on 31 March 2027, so the State pays only from
1 April 2027, more than 14 ½ months after the filing, even though the urgent action itself runs through the férias. -/
theorem estado_ferias_example :
    Date.ofDays (relogio ferias 365 500 (dia 2026 1 12 + 1) 0) = ⟨2027, 4, 1⟩ := by decide +kernel

/-- Source: DL 480/1999 [anexo] art. 98-F n.º 1 (vigor 2019-10-09) "a audiência de partes, a realizar
no prazo de 15 dias"; art. 98-I n.º 4 a) (vigor 2010-01-01) "no prazo de 15 dias, apresentar
articulado para motivar o despedimento"; art. 98-L n.ºs 1, 4 (vigor 2019-10-09) "o trabalhador é
notificado para, no prazo de 15 dias, contestar" / "pode o empregador responder à respetiva matéria
no prazo de 15 dias". -/
def prazo98F : Nat := 15
def prazo98I : Nat := 15
def prazo98L : Nat := 15
def prazo98L4 : Nat := 15
/-- Source: DL 480/1999 [anexo] art. 98-G n.º 1 (vigor 2019-10-09) "nem justificar a sua falta nos 10
dias subsequentes à data marcada para a audiência". -/
def prazoJustificacao98G : Nat := 10

/-- **The pleading chain of the dismissal action is ≤ 60 days**, one sixth of 98-N's clock. -/
theorem cadeia98_max (a b c d : Nat) (h1 : a ≤ prazo98F) (h2 : b ≤ prazo98I) (h3 : c ≤ prazo98L)
    (h4 : d ≤ prazo98L4) : a + b + c + d ≤ 60 ∧ 6 * (a + b + c + d) ≤ 365 := by
  simp [prazo98F, prazo98I, prazo98L, prazo98L4] at *; omega

/-- The party concerned in 98-G / 98-H. -/
inductive Parte | empregador | trabalhador
  deriving DecidableEq, Repr

inductive Fase
  | articulado   -- notificação do empregador para apresentar articulado + data da audiência final
  | novaData     -- nova audiência de partes
  | ilicitude    -- declaração de ilicitude do despedimento (98-G n.º 4 b))
  | absolvicao   -- absolvição do pedido (98-H n.º 3 b))
  deriving DecidableEq, Repr

/-- Outcome of the audiência de partes for an absent party: first absence `p1`, and (if the first
was justified) attendance `p2` at the new date.
Source: DL 480/1999 [anexo] art. 98-G n.ºs 1, 3, 4 (vigor 2019-10-09) and art. 98-H n.ºs 1–3 (vigor
2019-10-09) "nem justificar a sua falta nos 10 dias subsequentes … o juiz: a) Ordena a notificação do
empregador para … apresentar articulado …" / "Caso a falta seja considerada justificada, procede-se à
marcação de nova data" / "b) O juiz declara a ilicitude do despedimento …, caso a falta seja
considerada injustificada" / "b) O juiz determina a absolvição do pedido, caso a falta seja
considerada injustificada." -/
def fase98 (parte : Parte) (p1 p2 : Comp) : Fase :=
  match p1 with
  | .faltaI => .articulado
  | .faltaJ =>
    match p2 with
    | .faltaI => if parte == .empregador then .ilicitude else .absolvicao
    | _ => .articulado
  | _ => .articulado

def terminal : Fase → Bool
  | .ilicitude | .absolvicao => true
  | _ => false

/-- **Perverse incentive**: when only one party is absent, an unjustified first absence is never
terminal, whereas a justified first absence followed by an unjustified one always is — for either
party. (A joint absence of both parties, 98-H n.º 4, is not covered by `fase98`.) -/
theorem perverse_incentive_98GH (parte : Parte) (p2 : Comp) :
    terminal (fase98 parte .faltaI p2) = false ∧ terminal (fase98 parte .faltaJ .faltaI) = true := by
  cases parte <;> cases p2 <;> decide

/-- Both absent (justifiably) at the first date and unjustifiably at the second.
Source: DL 480/1999 [anexo] art. 98-H n.º 4 (vigor 2019-10-09) "O disposto no n.º 2 e na alínea b) do
número anterior é aplicável … no caso de ambas as partes faltarem à audiência de partes." -/
def faseAmbas (p2emp p2trab : Comp) : Fase :=
  if p2trab == .faltaI then .absolvicao
  else fase98 .empregador .faltaJ p2emp

/-- **The worker bears the risk of a double unjustified absence**: if both parties fail the second
date unjustifiably, the employer is absolved, though alone the employer's absence would have meant
illicitude. -/
theorem ambas_faltam_trabalhador_perde :
    faseAmbas .faltaI .faltaI = .absolvicao ∧ fase98 .empregador .faltaJ .faltaI = .ilicitude := by
  decide

/-- **Minimum** indemnity under the default sanction of 98-J n.º 3 a), in monthly base pay `M` (cents), for
`anos` years or fractions of seniority: at least 30 days per year, never below three months
(CT 391 n.º 3).
Source: DL 480/1999 [anexo] art. 98-J n.º 3 a) (vigor 2019-10-09) "a pagar-lhe, no mínimo, uma
indemnização correspondente a 30 dias de retribuição base e diuturnidades por cada ano completo ou
fração de antiguidade, sem prejuízo do disposto nos n.os 2 e 3 do artigo 391.º"; Lei 7/2009 [anexo]
art. 391 n.º 3 (vigor 1900-01-01) "não pode ser inferior a três meses de retribuição base e
diuturnidades". -/
def ind98J (M : Int) (anos : Nat) : Int := max ((anos : Int) * M) (3 * M)

/-- Source: Lei 7/2009 [anexo] art. 391 n.º 1 (vigor 1900-01-01) "entre 15 e 45 dias de retribuição
base e diuturnidades por cada ano completo ou fracção de antiguidade" — midpoint, scaled by 30. -/
def mid391x30 (M : Int) (anos : Nat) : Int := 30 * ((anos : Int) * M)

/-- Years "completo ou fração" from days of seniority. -/
def anosOuFracao (dias : Nat) : Nat := (dias + 364) / 365

/-- **The 98-J minimum only bites from the 4th year (or fraction)**: for positive pay, the 3-month
floor equals the indemnity iff seniority ≤ 3 years-or-fractions. -/
theorem ind98J_floor_iff (M : Int) (hM : 0 < M) (anos : Nat) :
    ind98J M anos = 3 * M ↔ anos ≤ 3 := by
  simp only [ind98J]
  constructor
  · intro h
    rcases Nat.lt_or_ge anos 4 with hl | hl
    · omega
    · have : (anos : Int) * M ≥ 4 * M :=
        Int.mul_le_mul_of_nonneg_right (by omega) (Int.le_of_lt hM)
      omega
  · intro h
    have : (anos : Int) * M ≤ 3 * M :=
      Int.mul_le_mul_of_nonneg_right (by omega) (Int.le_of_lt hM)
    omega

/-- In days: 2 years and 1 day of seniority already count as 3 years. -/
theorem anos_fracao_example : anosOuFracao (2 * 365 + 1) = 3 ∧ anosOuFracao (3 * 365 + 1) = 4 := by
  decide

/-- The default sanction is never below 30 × (midpoint of 391 n.º 1's range)/30, i.e. it equals at
least the midpoint 30 days per year. -/
theorem ind98J_ge_mid391 (M : Int) (anos : Nat) :
    30 * ind98J M anos ≥ mid391x30 M anos := by
  simp [ind98J, mid391x30]; omega

/-- Exclusion of reinstatement at the employer's request.
Source: DL 480/1999 [anexo] art. 98-J n.º 2 (vigor 2019-10-09) "o empregador deve requerê-lo desde
logo no mesmo articulado"; Lei 7/2009 [anexo] art. 392 n.ºs 1–2 (vigor 1900-01-01) "Em caso de
microempresa ou de trabalhador que ocupe cargo de administração ou de direcção" / "não se aplica …
motivo político, ideológico, étnico ou religioso". -/
def exclusaoPossivel (articulado pedidoNoArticulado micro direcao motivoDiscriminatorio : Bool) : Bool :=
  articulado && pedidoNoArticulado && (micro || direcao) && !motivoDiscriminatorio

/-- **The defaulting employer can never exclude reinstatement.** -/
theorem default_no_exclusion (p m d x : Bool) : exclusaoPossivel false p m d x = false := by
  simp [exclusaoPossivel]

/-! ## §5 Work-accident procedure (arts. 99–150) -/

/-- Source: DL 480/1999 [anexo] art. 100 n.º 5 (vigor 2019-10-09) "O arquivamento … é provisório
durante um ano"; art. 102 n.º 1 (vigor 2010-01-01) "ou ainda se esta se prolongar por mais de 12
meses"; art. 106 n.º 2 (vigor 2010-01-01) "se a perícia não se efectuar dentro de 20 dias"; art. 108
n.º 2 (vigor 2010-01-01) "nova tentativa, a realizar num dos 15 dias seguintes". -/
def arquivoProvisorioMeses : Nat := 12
def tiLongaMeses : Nat := 12
def prazoPericia106 : Nat := 20
def prazoNovaTentativa108 : Nat := 15

/-- Source: DL 480/1999 [anexo] art. 119 n.ºs 1–2, 4 (vigor 1900-01-01) "apresentando, no prazo de
20 dias, a petição inicial" / "requer que o prazo seja prorrogado por igual período" / "Findo o prazo
… ou a sua prorrogação …, o processo é concluso ao juiz, que declara suspensa a instância". -/
def prazoPeticao119 (prorrogado : Bool) : Nat := if prorrogado then 20 + 20 else 20

/-- Instance suspended (119 n.º 4) when the petition is not filed by day `p` after the non-agreement. -/
def suspensa119 (prorrogado : Bool) (p : Nat) : Bool := p > prazoPeticao119 prorrogado

theorem suspensa119_mono (b : Bool) (p q : Nat) (h : p ≤ q) (hs : suspensa119 b p = true) :
    suspensa119 b q = true := by
  simp [suspensa119] at *; omega

/-- Responsible entity absent at the conciliation attempt.
Source: DL 480/1999 [anexo] art. 108 n.ºs 4–5 (vigor 2010-01-01) "designando-se logo data para nova
tentativa de conciliação" / "Faltando de novo … é dispensada a tentativa de conciliação, presumindo-se
verdadeiros, até prova em contrário, os factos declarados … se a ausência for devida a falta
injustificada e a entidade responsável residir ou tiver sede no continente ou na ilha onde se realiza
a diligência." -/
def presuncao108 (faltas : Nat) (injustificada mesmoTerritorio : Bool) : Bool :=
  faltas ≥ 2 && injustificada && mesmoTerritorio

theorem presuncao108_needs_two (j t : Bool) : presuncao108 1 j t = false := by
  simp [presuncao108]

/-- Value of the cause for pensions: each annual pension times its remição table rate (rate in
thousandths), plus other prestations; scaled ×1000.
Source: DL 480/1999 [anexo] art. 120 n.º 1 (vigor 2010-01-01) "o valor da causa é igual ao do
resultado da multiplicação de cada pensão pela respectiva taxa constante das tabelas práticas
aplicáveis ao cálculo do capital da remição, acrescido das demais prestações". -/
def valorPensoes (ps : List (Int × Int)) (outras : Int) : Int :=
  (ps.map (fun p => p.1 * p.2)).foldr (· + ·) 0 + 1000 * outras

/-- Source: DL 480/1999 [anexo] art. 120 n.º 2 (vigor 2010-01-01) "tratando-se de indemnizações por
incapacidade temporária, o valor é igual a cinco vezes o valor anual da indemnização; tratando-se de
indemnizações vencidas, o valor da causa é igual ao da soma de todas as prestações." -/
def valorTI (diaria : Int) : Int := 5 * (365 * diaria)
def valorVencidas (diaria : Int) (dias : Nat) : Int := diaria * dias

/-- The two valuation rules of 120 n.º 2 are ordered by the 5-year mark (positive daily rate). -/
theorem valorTI_vs_vencidas (r : Int) (hr : 0 < r) (n : Nat) :
    valorVencidas r n ≤ valorTI r ↔ n ≤ 1825 := by
  simp only [valorVencidas, valorTI]
  constructor
  · intro h
    rcases Nat.lt_or_ge n 1826 with hl | hl
    · omega
    · have : r * (n : Int) ≥ r * 1826 := Int.mul_le_mul_of_nonneg_left (by omega) (Int.le_of_lt hr)
      omega
  · intro h
    have : r * (n : Int) ≤ r * 1825 := Int.mul_le_mul_of_nonneg_left (by omega) (Int.le_of_lt hr)
    omega

/-- 120 n.º 1 is monotone in the other prestations and in adding a pension with nonneg. product. -/
theorem valorPensoes_cons (p : Int × Int) (ps : List (Int × Int)) (o : Int) (h : 0 ≤ p.1 * p.2) :
    valorPensoes ps o ≤ valorPensoes (p :: ps) o := by
  simp [valorPensoes]; omega

/-- Who pays the provisional pension.
Source: DL 480/1999 [anexo] art. 121 n.º 3 (vigor 2019-10-09) "a pensão ou indemnização fica a cargo
do segurador cuja apólice abranja a data do acidente; se não tiver sido junta a apólice, … é paga pela
entidade empregadora, salvo se esta ainda não estiver determinada ou se encontrar em qualquer das
situações previstas no n.º 1 do artigo 82.º da Lei n.º 98/2009 …, caso em que se aplica o disposto nos
n.os 2 e 3 do artigo seguinte"; art. 122 n.º 2 (vigor 2019-10-09) "são adiantados ou garantidos pelo
fundo a que se refere o n.º 1 do artigo 82.º". -/
inductive Pagador | segurador | empregador | fundo
  deriving DecidableEq, Repr

def pagadorProvisorio (apoliceJunta empregadorDeterminado situacao82 : Bool) : Pagador :=
  if apoliceJunta then .segurador
  else if empregadorDeterminado && !situacao82 then .empregador
  else .fundo

/-- The fund intervenes iff there is no policy and no solvent determined employer. -/
theorem fundo_iff (a e s : Bool) :
    pagadorProvisorio a e s = .fundo ↔ a = false ∧ (e = false ∨ s = true) := by
  cases a <;> cases e <;> cases s <;> decide

/-- Defence deadline from the last citation (several defendants).
Source: DL 480/1999 [anexo] art. 128 (vigor 1900-01-01) "O réu é citado para contestar no prazo de
15 dias a contar da citação, ou da última citação, havendo vários réus"; art. 129 n.º 1 b)
(vigor 1900-01-01) "Indicar outra entidade como eventual responsável, que é citada para contestar nos
termos do artigo anterior." -/
def prazo128 (citacoes : List Nat) : Nat := citacoes.foldr max 0 + 15

theorem prazo128_mono (cs : List Nat) (c : Nat) : prazo128 cs ≤ prazo128 (c :: cs) := by
  simp [prazo128]; omega

/-- A chain of citations is admissible under 129 n.º 1 b) if each new entity is indicated (and
cited) within the then-running defence deadline. -/
def cadeiaValida : List Nat → Bool
  | [] => true
  | [_] => true
  | c :: d :: rest => c ≤ d + 15 && d ≤ c && cadeiaValida (d :: rest)

/-- Chain of `n + 1` citations, each on the last day of the previous deadline. -/
def cadeia (c0 : Nat) : Nat → List Nat
  | 0 => [c0]
  | n + 1 => (c0 + 15 * (n + 1)) :: cadeia c0 n

theorem cadeia_head (c0 n : Nat) : (cadeia c0 n).foldr max 0 = c0 + 15 * n := by
  induction n with
  | zero => simp [cadeia]
  | succ n ih => simp [cadeia] at *; rw [ih]; omega

theorem cadeia_valida (c0 : Nat) : ∀ n, cadeiaValida (cadeia c0 n) = true
  | 0 => by simp [cadeia, cadeiaValida]
  | 1 => by simp [cadeia, cadeiaValida]
  | n + 2 => by
    have ih := cadeia_valida c0 (n + 1)
    simp only [cadeia] at *
    simp [cadeiaValida, ih]; omega

/-- **No statutory upper bound on the defence deadline** in the accident procedure. -/
theorem prazo128_unbounded (c0 B : Nat) :
    ∃ cs, cadeiaValida cs = true ∧ cs ≠ [] ∧ prazo128 cs > B :=
  ⟨cadeia c0 B, cadeia_valida c0 B, by cases B <;> simp [cadeia],
   by simp [prazo128, cadeia_head]; omega⟩

/-- Source: DL 480/1999 [anexo] art. 129 n.º 3 (vigor 1900-01-01) "podendo cada um responder no prazo
de cinco dias"; art. 131 n.º 1 (vigor 2019-10-09) "o juiz profere, no prazo de 15 dias, despacho
saneador"; art. 133 (vigor 1900-01-01) "O rol de testemunhas pode ser apresentado no prazo de 10 dias
a contar da notificação do despacho saneador"; art. 138 n.º 2 (vigor 2010-01-01) junta médica request
"no prazo a que se refere o n.º 1 do artigo 119.º"; art. 145 n.º 5 (vigor 2010-01-01) "pode requerer,
no prazo de 10 dias, perícia por junta médica"; art. 146 n.ºs 1–2 (vigor 2019-10-09) "apresentará
dentro de 10 dias a sua alegação" / "pode responder … no prazo de 10 dias"; art. 143 (vigor
2019-10-09; **revoked** by Lei 107/2019 art. 7 — `interrupcao143Meses` is historical) "Se a suspensão …
durar mais de um ano, interrompe-se a instância"; art. 148 n.º 2 (vigor
2019-10-09) "só pode ser pedida de novo passado um ano". -/
def prazoResposta129 : Nat := 5
def prazoSaneador131 : Nat := 15
def prazoRol133 : Nat := 10
def prazoJunta138 : Nat := 20
def prazoJunta145 : Nat := 10
def prazoAlegacao146 : Nat := 10
def prazoResposta146 : Nat := 10
def interrupcao143Meses : Nat := 12
def novaRemicao148Meses : Nat := 12

/-- Statutory chain in the revision incident (145 n.º 5 → 146 n.ºs 1–2): ≤ 30 days after the
notification of the perícia (no junta requested). -/
theorem revisao_cadeia (a b c : Nat) (h1 : a ≤ prazoJunta145) (h2 : b ≤ prazoAlegacao146)
    (h3 : c ≤ prazoResposta146) : a + b + c ≤ 30 := by
  simp [prazoJunta145, prazoAlegacao146, prazoResposta146] at *; omega

/-- Composition of the junta médica (3 doctors; `d i` the specialty of doctor `i`).
Source: DL 480/1999 [anexo] art. 139 n.ºs 1–2 (vigor 2019-10-09) "A perícia por junta médica,
constituída por três peritos" / "Se na fase conciliatória a perícia tiver exigido pareceres
especializados, intervêm na junta médica, pelo menos, dois médicos das mesmas especialidades." -/
def cnt (d : Fin 3 → Nat) (s : Nat) : Nat :=
  (if d 0 = s then 1 else 0) + (if d 1 = s then 1 else 0) + (if d 2 = s then 1 else 0)

/-- Distributive reading: at least two doctors **of each** of the `k` specialties `0 … k-1`. -/
def distributiva (d : Fin 3 → Nat) (k : Nat) : Prop := ∀ s, s < k → cnt d s ≥ 2
/-- Collective reading: at least two doctors whose specialty is among the `k` specialties. -/
def coletiva (d : Fin 3 → Nat) (k : Nat) : Prop :=
  (if d 0 < k then 1 else 0) + (if d 1 < k then 1 else 0) + (if d 2 < k then 1 else 0) ≥ 2

/-- **Per-specialty reading is unsatisfiable with ≥ 2 specialties.** -/
theorem junta_distributive_infeasible (d : Fin 3 → Nat) (k : Nat) (hk : 2 ≤ k) :
    ¬ distributiva d k := by
  intro h
  have h0 := h 0 (by omega)
  have h1 := h 1 (by omega)
  simp only [cnt] at h0 h1
  split at h0 <;> split at h0 <;> split at h0 <;> split at h1 <;> split at h1 <;> split at h1 <;>
    omega

/-- The collective reading is satisfiable for every `k ≥ 1`. -/
theorem junta_collective_feasible (k : Nat) (hk : 1 ≤ k) : ∃ d, coletiva d k :=
  ⟨fun _ => 0, by simp [coletiva, show 0 < k by omega]⟩

/-! ## §6 Collective dismissal challenge (CT 388; CPT 31, 156–161) -/

/-- Add `n` months to a date (CC 279 c): same day of the month, or the last day of a shorter month). -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 7/2009 [anexo] art. 388 n.º 2 (vigor 1900-01-01) "A acção de impugnação do
despedimento colectivo deve ser intentada no prazo de seis meses contados da data da cessação do
contrato."

The action is an act in court, so an end on a Sunday, a holiday or in the férias judiciais passes to
the next business day (CC 279 e)). The other reading: the férias do not move it, because the action
is urgent (CPT 26 n.º 1 d)). -/
def termo388 (cessacao : Date) : Date :=
  Date.ofDays (termoCC true (addMonths cessacao 6).toDays 0)

/-- Contrast with 387 n.º 2: a 31 August cessation gives 28 February (CC 279 c)); 28 February 2027 is
a Sunday, so the end passes to 1 March. The six months from 10 February 2025 end on 10 August, in
the férias judiciais, and pass to 1 September. -/
theorem termo388_example : addMonths ⟨2026, 8, 31⟩ 6 = ⟨2027, 2, 28⟩ ∧
    termo388 ⟨2026, 8, 31⟩ = ⟨2027, 3, 1⟩ ∧ termo388 ⟨2025, 2, 10⟩ = ⟨2025, 9, 1⟩ := by
  decide +kernel

/-- Source: DL 480/1999 [anexo] art. 156 n.º 1 (vigor 2019-10-09) "o réu é citado para, no prazo de 15
dias, contestar"; n.º 5 a)–c): the same default sanction as 98-J n.º 3. -/
def prazoContestacao156 : Nat := 15

/-- The collective default sanction equals the individual one (156 n.º 5 a) = 98-J n.º 3 a)). -/
def ind156 (M : Int) (anos : Nat) : Int := ind98J M anos

/-- Number of assessors.
Source: DL 480/1999 [anexo] art. 157 n.ºs 1–2 (vigor 1900-01-01) "o juiz nomeia um assessor" / "A
requerimento de qualquer das partes, no prazo de 10 dias …, o juiz nomeia mais dois assessores". -/
def numAssessores (requerido : Bool) : Nat := if requerido then 1 + 2 else 1

theorem numAssessores_odd (b : Bool) : numAssessores b % 2 = 1 := by cases b <;> rfl

/-- First-presented argmax: scans the designations in order of presentation, a later designee
replacing the current one only with strictly more votes.
Source: DL 480/1999 [anexo] art. 157 n.º 4 (vigor 1900-01-01) "Se da parte dos trabalhadores não
houver acordo na designação do técnico, considera-se o que for designado pela maioria, prevalecendo,
em caso de empate, a designação apresentada em primeiro lugar." -/
def argmaxFirst (c : Nat → Nat) : List Nat → Option Nat
  | [] => none
  | x :: xs => match argmaxFirst c xs with
    | none => some x
    | some b => if c b > c x then some b else some x

/-- Plurality reading of 157 n.º 4. -/
def tecnicoPluralidade (l : List Nat) : Option Nat := argmaxFirst l.count l

/-- Absolute-majority reading: the designee with more than half the votes; otherwise, on a tie at the
top, the first presented; otherwise no rule applies. -/
def tecnicoAbsoluta (l : List Nat) : Option Nat :=
  match l.find? (fun x => 2 * l.count x > l.length) with
  | some w => some w
  | none =>
    match tecnicoPluralidade l with
    | none => none
    | some b => if (l.filter (fun x => x != b)).any (fun x => l.count x == l.count b) then some b
                else none

theorem argmaxFirst_none (c : Nat → Nat) : ∀ l, argmaxFirst c l = none → l = []
  | [], _ => rfl
  | x :: xs, h => by
    simp only [argmaxFirst] at h
    split at h
    · cases h
    · split at h <;> cases h

theorem argmaxFirst_spec (c : Nat → Nat) : ∀ (l : List Nat) (b : Nat), argmaxFirst c l = some b →
    b ∈ l ∧ ∀ y ∈ l, c y ≤ c b
  | [], b, h => by simp [argmaxFirst] at h
  | x :: xs, b, h => by
    simp only [argmaxFirst] at h
    split at h
    · rename_i hn
      cases h
      constructor
      · simp
      · intro y hy
        simp at hy
        rcases hy with rfl | hy
        · exact Nat.le_refl _
        · have := argmaxFirst_none c xs hn; subst this; simp at hy
    · rename_i b' hb'
      have ih := argmaxFirst_spec c xs b' hb'
      split at h
      · cases h
        refine ⟨by simp [ih.1], ?_⟩
        intro y hy; simp at hy
        rcases hy with rfl | hy
        · omega
        · exact ih.2 y hy
      · cases h
        refine ⟨by simp, ?_⟩
        intro y hy; simp at hy
        rcases hy with rfl | hy
        · exact Nat.le_refl _
        · have := ih.2 y hy; omega

theorem argmaxFirst_some (c : Nat → Nat) : ∀ (l : List Nat), l ≠ [] → ∃ b, argmaxFirst c l = some b
  | [], h => absurd rfl h
  | x :: xs, _ => by
    simp only [argmaxFirst]
    split
    · exact ⟨x, rfl⟩
    · split <;> exact ⟨_, rfl⟩

theorem count_add_count_le (a b : Nat) (hab : a ≠ b) : ∀ l : List Nat,
    l.count a + l.count b ≤ l.length
  | [] => by simp
  | x :: xs => by
    have := count_add_count_le a b hab xs
    simp [List.count_cons]
    by_cases h1 : x = a <;> by_cases h2 : x = b <;> simp_all <;> omega

/-- **Under the plurality reading, an absolute-majority designee always wins.** -/
theorem tecnico_majority_wins (l : List Nat) (w : Nat) (h : 2 * l.count w > l.length) :
    tecnicoPluralidade l = some w := by
  have hne : l ≠ [] := by intro h'; subst h'; simp at h
  obtain ⟨b, hb⟩ := argmaxFirst_some l.count l hne
  have hs := argmaxFirst_spec l.count l b hb
  have hw : w ∈ l := by
    rcases List.count_pos_iff.mp (by omega : 0 < l.count w) with h; exact h
  have h1 : l.count w ≤ l.count b := hs.2 w hw
  by_cases hbw : b = w
  · subst hbw; exact hb
  · have := count_add_count_le b w hbw l; omega

/-- **The absolute-majority reading has a gap**: votes 1,1,2,3,4 — no absolute majority, no tie at
the top; the plurality reading designates 1. -/
theorem tecnico_absolute_gap :
    tecnicoAbsoluta [1, 1, 2, 3, 4] = none ∧ tecnicoPluralidade [1, 1, 2, 3, 4] = some 1 ∧
    tecnicoPluralidade [2, 1, 1, 2] = some 2 := by decide

/-- Report deadline, literal reading (days since notification of the first assessor's nomination; the
technicians' designation period ends at day 10; `extra = some e` if the two extra assessors were
nominated on day `e`).
Source: DL 480/1999 [anexo] art. 157 n.º 3 (vigor 1900-01-01) "no prazo de 10 dias, designar um técnico";
art. 158 n.º 2 (vigor 1900-01-01) "O relatório … é junto nos 30 dias posteriores ao termo do prazo para a
designação dos técnicos ou, no caso referido no n.º 2 do artigo anterior, da nomeação dos assessores aí
previstos." -/
def relatorioLiteral (extra : Option Nat) : Nat :=
  match extra with
  | none => 10 + 30
  | some e => e + 30

/-- Reading "30 days after the later of the two events". -/
def relatorioMax (extra : Option Nat) : Nat :=
  match extra with
  | none => 10 + 30
  | some e => max 10 e + 30

/-- Source: DL 480/1999 [anexo] art. 158 n.º 3 (vigor 1900-01-01) "podem apresentar nos cinco dias
seguintes declaração fundamentada". -/
def prazoDiscordancia158 : Nat := 5

/-- **Literal 158 n.º 2 can shorten the report period** when the extra assessors are nominated before
the technicians' designation period ends. -/
theorem relatorio_literal_earlier_iff (e : Nat) :
    relatorioLiteral (some e) < relatorioLiteral none ↔ e < 10 := by
  simp [relatorioLiteral]; omega

theorem relatorio_max_ge (x : Option Nat) :
    relatorioLiteral x ≤ relatorioMax x ∧ relatorioLiteral none ≤ relatorioMax x := by
  cases x <;> simp [relatorioLiteral, relatorioMax] <;> omega

/-- Source: DL 480/1999 [anexo] art. 31 n.º 2 (vigor 2019-10-09) "A apensação de acções emergentes de
despedimento colectivo é obrigatória até ao despacho saneador". -/
def apensacaoObrigatoria (coletivo : Bool) (antesSaneador : Bool) : Bool := coletivo && antesSaneador

end Law.Processo.Trabalho
