import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DLR 27/2009/M (SIADAP-RAM, Madeira): definitions, distinctions, dirigentes, workers, procedure

## Articles formalized
4 (decidable definitions: ranks of dirigentes, "trabalhadores"), 18 (20 % of services distinguished, "em regra"),
21 (30-day opinion of the inspection body), 24 (effects of the distinction of merit), 25 (periodicity and the six-month
requirement for dirigentes), 26 (reporting dates 31 May / 15 May), 30 (excellence prize of dirigentes superiores, cessation),
33 (scores and weights of dirigentes intermédios), 36 (cessation grounds and prizes of dirigentes intermédios), 39 and 39-A
(who is evaluated; year of entry), 40 (curricular evaluation: three years, 31 December, first fortnight of December),
47 (weights and bands of workers), 49 (three-year and eight-point rewards), 54 (composition of the conselho coordenador and the
fallback cascade), 55 (composition and elections of the comissão paritária), 61-A, 66, 67, 68 (procedural deadlines),
74 (QUAR calendar), 79 (transitional survival of the repealed regime for performances up to 2011).

## Modelling choices and readings
* Scores are in thousandths (`4000` = 4,000), because art. 33 n.º 12 and art. 47 n.º 6 say scores
  are expressed "até às centésimas e, quando possível, milésimas". Rounding is not stated; we
  truncate. The bands of art. 47 n.º 5 then cover `[1000, 5000]` with no gap (`mention_total`),
  and by their limits they do not overlap.
* Weights are percentages adding to 100; the minimum for "Resultados" is a parameter, because art. 33 n.º 13 and art. 47 n.º 4
  allow other limits by despacho.
* Prizes (art. 30 n.º 3, art. 36 n.os 11 to 13, art. 49 n.os 5 to 7): "um vencimento base majorado em X % deste" = base × (100 + X) / 100,
  kept exact in units of cent/100. Art. 36 n.º 14 (budget allocation) is an input.
* Art. 18 n.º 1: "em regra, a 20 %" has no rounding rule; read as a floor (k × 100 ≤ 20 × n), with a `Bool` for a justified
  departure from the rule. Under this reading a department with fewer than 5 services has a cap of 0 (`art18_small_department`).
* Art. 24 a) raises "para 35 % e 10 %" the maximum percentages of art. 34 n.º 5 and art. 71 n.º 1. Both of those numbers read
  "(Revogado.)" in the DB (read this session). We model a) as replacing an existing cap; with no cap it has no effect
  (`art24a_void_without_cap`). This is a dead clause after the repeal, not a finding: reading it as creating a cap would make the
  distinguished services the only ones with a quota, which no text supports.
* Art. 25 n.º 3, art. 4 h), art. 39: "seis meses" counted in whole months, an input. In art. 39-A
  n.º 2 only the period until the end of the cycle is. Art. 39-A n.º 2 needs "inferior a seis
  meses" and "mais de seis meses"; exactly six months of service falls outside n.º 2 (it is covered by art. 39 n.º 2 "pelo menos seis
  meses" for the following cycle); see `art39A_six_month_edge`. Note only.
  In art. 39-A n.º 2 the service is an input in months and days: six months and a day are more
  than six months.
* Business days ("dias úteis") and elapsed days are `Nat` inputs; calendar deadlines are `Law.Date` values.
* Periods: the DLR has no counting rule of its own. The 30 days of art. 21 n.º 3 and the 10 days of
  art. 39-A n.º 1 are periods of an administrative procedure and count in working days (DL 4/2015
  art. 87). The other reading, consecutive days, has an argument: arts. 61-A, 66, 67 and 68 write
  "dias úteis" and these two do not.
* The fixed dates of arts. 40, 67 and 74 pass to the first working day when the service is closed
  (DL 4/2015 art. 87 f)); those of art. 26, reporting duties, pass a Sunday or holiday (Código Civil
  art. 279 e)). So the request of art. 40 n.º 2 may end in January. The other reading stops it on 31
  December, the last day of the year before the evaluation. The calendar has only national holidays.
* Art. 49 n.º 6, "desempenho muito bom em três anos consecutivos": an "excelente" is a recognition granted on a muito bom mention
  (art. 48 n.º 1, read this session), so we count it as muito bom (inclusive reading). The strict reading is also defined;
  `art49_readings_differ` shows a worker with MB, EX, MB gets nothing under the strict reading but n.º 6 under the inclusive one.
* Art. 49 n.º 7 ("Sem prejuízo do disposto nos n.os 5 e 6") is cumulative with n.os 5 and 6. The text does not say whether points are
  consumed once used; the caller supplies the evaluations that count. `art49_three_excellent_also_eight_points` shows that three
  excellent years also give 9 points, so under the non-consumption reading both n.º 5 and n.º 7 apply. Note only.
  The DB notes say n.os 5 to 7 apply from the start of the next Madeira budget after DLR 23/2024/M; this is the input `inForce`.
* Art. 68 n.º 3 "suspende-se, recomeçando a contar-se": two readings, suspension (remaining days) and restart (full 10 days);
  both are defined and `art68_readings_differ` shows where they differ. Note only.
* Comparison with the national SIADAP (Lei 66-B/2007 art. 34 n.º 3, read this session): the national excellence prize is a fixed
  4000 € for 1.º grau and 85 % of that for 2.º grau; the regional prize is the base salary + 30 % for both grades
  (`regional_superior_prize_same_for_grades`).

## Notes (not findings)
* Art. 55 n.º 3 cites the "secções autónomas previstas no n.º 4 do artigo anterior"; the secções autónomas are in art. 54 n.º 3
  (n.º 4 is about small services). The words "secções autónomas" identify them, so the rule is unchanged: wrong cross-reference only.
* Art. 30 n.º 3 a) and b) give the same prize to both grades; art. 36 n.os 11 to 13 give the same prize to all three grades.

## Findings
None.

## Left out
Art. 4 a), e), f), g), i), j), l), m) (open-textured or organisational definitions); art. 18 n.º 2 (justification, judgment);
art. 21 n.os 1, 2, 4; art. 24 b), c) (discretionary budget reinforcements); art. 25 n.º 2; art. 26 n.os 1, 2, 6, 7 (judgment; gestor público
regime); art. 30 n.os 1, 2; art. 33 n.os 1, 6, 7 (choice of competences); art. 36 n.º 1; art. 39 n.º 6 (which evaluation counts);
art. 40 n.os 1, 3 to 6 (criteria); art. 47 n.º 3; art. 49 n.º 1; art. 54 n.os 1, 5, 6, 8, 9; art. 55 n.os 1, 6 a), c) to f), 8, 10;
art. 66 n.os 2, 3, 6; art. 68 n.º 4; art. 74 n.º 2; art. 79 n.os 1, 2 (identity of the repealed acts; effect tied to application).
Arts. 29 and 35 (who evaluates whom) are triaged as organisational.
-/

namespace Law.Acts.DLR_27_2009_M.P007

open Law
open Law.Prazos (calendario cpaEnd passaFim roll)

/-! ### Counting of the periods -/

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- A fixed date of the procedure, passed to the first working day when the service is closed.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def diaAberto (d : Date) : Date := Date.ofDays (roll calendario.opn d.toDays)

/-! ### Art. 4: ranks and "trabalhadores" -/

/-- Positions held by a person in a regional service. -/
inductive Post where
  | superior1
  | otherHeadOfService
  | collegialPresident
  | superior2
  | collegialMember
  | intermediate
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 4 b) (vigor 2015-12-22). "Dirigentes máximos do serviço". -/
def Post.isHeadOfService : Post → Bool
  | .superior1 | .otherHeadOfService | .collegialPresident => true
  | _ => false

/-- Source: DLR 27/2009/M [corpo] art. 4 c) (vigor 2015-12-22). "Dirigentes superiores": heads of service, 2.º grau, vice-presidents and vogais of collegial bodies. -/
def Post.isSuperior : Post → Bool
  | .superior1 | .otherHeadOfService | .collegialPresident | .superior2 | .collegialMember => true
  | _ => false

/-- Source: DLR 27/2009/M [corpo] art. 4 d) (vigor 2015-12-22). "Dirigentes intermédios". -/
def Post.isIntermediate : Post → Bool
  | .intermediate => true
  | _ => false

/-- Source: DLR 27/2009/M [corpo] art. 4 h) (vigor 2015-12-22). A "trabalhador": no dirigente post or equivalent (career staff whose
direction functions are inherent to the career count as `Post.none`), any legal title, link of six months or more. -/
def isWorker (post : Post) (linkMonths : Nat) : Prop := post = .none ∧ 6 ≤ linkMonths

instance (p : Post) (m : Nat) : Decidable (isWorker p m) := by unfold isWorker; infer_instance

theorem head_is_superior (p : Post) (h : p.isHeadOfService = true) : p.isSuperior = true := by
  cases p <;> simp_all [Post.isHeadOfService, Post.isSuperior]

/-! ### Art. 18: services distinguished -/

/-- Source: DLR 27/2009/M [corpo] art. 18 n.º 1 (vigor 1900-01-01). `k` of the `n` services of a department may be recognised as
"Desempenho excelente": "em regra" at most 20 % (no rounding rule, so exact), unless a departure from the rule is justified. -/
def art18Allowed (k n : Nat) (justifiedDeparture : Bool) : Prop :=
  k ≤ n ∧ (k * 100 ≤ 20 * n ∨ justifiedDeparture = true)

instance (k n : Nat) (b : Bool) : Decidable (art18Allowed k n b) := by unfold art18Allowed; infer_instance

/-- Under the rule, a department with fewer than five services can distinguish none of them. -/
theorem art18_small_department (n : Nat) (h : n < 5) : ¬ art18Allowed 1 n false := by
  unfold art18Allowed; simp only [Bool.false_eq_true, or_false]; omega

/-! ### Art. 21: opinion of the inspection body -/

/-- Source: DLR 27/2009/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). Last day for the opinion on the hetero-evaluation reports:
30 working days after the evaluated service pronounced itself. -/
def art21OpinionDeadline (pronouncement : Date) : Date := fimDiasUteis pronouncement 30

/-- Pronouncement on Monday, 1 March 2027: until 13 April, and not 31 March. -/
example : art21OpinionDeadline ⟨2027, 3, 1⟩ = ⟨2027, 4, 13⟩ := by decide +kernel

/-- Source: DLR 27/2009/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). The opinion is in time. -/
def art21OpinionInTime (pronouncement opinion : Date) : Prop :=
  pronouncement ≤ opinion ∧ opinion ≤ art21OpinionDeadline pronouncement

instance (a b : Date) : Decidable (art21OpinionInTime a b) := by unfold art21OpinionInTime; infer_instance

/-! ### Art. 24: effects of the distinction of merit -/

/-- Source: DLR 27/2009/M [corpo] art. 24 (vigor 1900-01-01). The effects last one year from the distinction (year `y` → years `y` to `y`). -/
def art24EffectYear (distinctionYear year : Nat) : Prop := year = distinctionYear

/-- Source: DLR 27/2009/M [corpo] art. 24 a) (vigor 1900-01-01). New maximum percentage (milli-percent) of relevante and excelente
for a distinguished service: 35 % and 10 % replace an existing maximum of art. 34 n.º 5 / art. 71 n.º 1. `none` = no maximum. -/
def art24aCaps (existing : Option (Rate × Rate)) : Option (Rate × Rate) :=
  existing.map (fun _ => (35000, 10000))

/-- Art. 34 n.º 5 and art. 71 n.º 1 are both "(Revogado.)" in the DB: with no cap to raise, a) has no effect. -/
theorem art24a_void_without_cap : art24aCaps none = none := rfl

/-! ### Art. 25: periodicity -/

/-- Source: DLR 27/2009/M [corpo] art. 25 n.º 1 (vigor 2025-01-01). The evaluation of dirigentes done in year `y` covers the civil year `y - 1`. -/
def art25AssessedYear (y : Nat) : Nat := y - 1

/-- Source: DLR 27/2009/M [corpo] art. 25 n.º 3 (vigor 2025-01-01). Annual evaluation requires at least six months (seguidos ou
interpolados, summed) as dirigente. -/
def art25Evaluable (monthsAsDirigente : List Nat) : Prop := 6 ≤ monthsAsDirigente.sum

instance (l : List Nat) : Decidable (art25Evaluable l) := by unfold art25Evaluable; infer_instance

/-- How the career evaluation of a worker in direction functions is done. -/
inductive CareerEvalRoute where
  /-- Art. 39 n.os 5 to 7 and art. 40 (last evaluation or curricular evaluation). -/
  | art39_40
  /-- SIADAP-RAM 3, annually. -/
  | siadap3
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 25 n.os 5, 6 (vigor 2025-01-01). Career staff exercising direction functions inherent to the
career, not in comissão de serviço, are evaluated under SIADAP-RAM 3 (n.º 5 does not apply); other dirigentes follow n.º 5. -/
def art25CareerRoute (inherentToCareer inCommission : Bool) : CareerEvalRoute :=
  if inherentToCareer && !inCommission then .siadap3 else .art39_40

/-! ### Art. 26: reporting dates -/

/-- Source: DLR 27/2009/M [corpo] art. 26 n.º 4 (vigor 2025-01-01). The dirigente máximo sends the reports to the member of the Government by 31 May. -/
def art26HeadDeadline (y : Nat) : Date := passaFim ⟨y, 5, 31⟩

/-- Source: DLR 27/2009/M [corpo] art. 26 n.º 5 (vigor 2025-01-01). Dirigentes superiores of 2.º grau hand their report to the dirigente máximo by 15 May. -/
def art26SecondGradeDeadline (y : Nat) : Date := passaFim ⟨y, 5, 15⟩

/-- Sunday, 31 May 2026: the reports may be sent on Monday, 1 June. -/
example : art26HeadDeadline 2026 = ⟨2026, 6, 1⟩ := by decide +kernel

/-- The 2.º grau reports are due before the head's report, so they can feed it. -/
theorem art26_order :
    ∀ y ∈ List.range' 2025 50, art26SecondGradeDeadline y < art26HeadDeadline y := by
  decide +kernel

/-! ### Prizes -/

/-- Source: DLR 27/2009/M [corpo] art. 30 n.º 3, art. 36 n.os 11 to 13, art. 49 n.os 5 to 7 (vigor 2025-01-01). "Um vencimento base
majorado em `pct` % deste", in hundredths of a cent (exact). -/
def prizeOf (base : Cents) (pct : Nat) : Int := base * (100 + pct)

inductive SuperiorGrade where | first | second
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 30 n.os 2, 3 (vigor 2025-01-01). Excellence prize of a dirigente superior: base + 30 % for
1.º and 2.º grau; nothing without the recognition. -/
def art30Prize (g : SuperiorGrade) (base : Cents) (excellent : Bool) : Int :=
  if excellent then (match g with | .first => prizeOf base 30 | .second => prizeOf base 30) else 0

/-- Source: DLR 27/2009/M [corpo] art. 30 n.º 4 (vigor 2025-01-01). SIADAP-RAM not applied for reasons attributable to the head
of service (including members of the board of an institute): his functions cease. -/
def art30Cessation (notApplied attributableToHead : Bool) : Bool := notApplied && attributableToHead

/-- Source: Lei 66-B/2007 [corpo] art. 34 n.º 3 (vigor 2025-01-01). National excellence prize of a dirigente superior, cents:
4000 € (1.º grau) and 85 % of it (2.º grau). Used only for comparison. -/
def nationalSuperiorPrize : SuperiorGrade → Cents
  | .first => 400000
  | .second => 400000 * 85 / 100

/-- Regionally both grades get the same prize; nationally the 2.º grau gets 600 € less. -/
theorem regional_superior_prize_same_for_grades (base : Cents) :
    art30Prize .first base true = art30Prize .second base true ∧
    nationalSuperiorPrize .first - nationalSuperiorPrize .second = 60000 := by
  exact ⟨rfl, by decide⟩

/-! ### Scores, weights, mentions (art. 33, 47) -/

inductive Level where | high | mid | low
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 33 n.os 3, 8 (vigor 2025-01-01). Points on the three-level scales: 5, 3, 1. -/
def Level.points : Level → Nat
  | .high => 5
  | .mid => 3
  | .low => 1

/-- Source: DLR 27/2009/M [corpo] art. 33 n.os 4, 9, 12 (vigor 2025-01-01). Arithmetic mean in thousandths, truncated (0 for an empty list). -/
def meanMilli (ps : List Nat) : Nat := ps.sum * 1000 / ps.length

structure Weights where
  results : Nat
  competences : Nat

/-- Source: DLR 27/2009/M [corpo] art. 33 n.os 10, 13 (vigor 2025-01-01). Valid weights: add to 100, "Resultados" at least
`minResults` % (75 under n.º 10; other by despacho under n.º 13). Same shape for art. 47 n.os 2, 4 (60). -/
def Weights.valid (w : Weights) (minResults : Nat) : Prop :=
  w.results + w.competences = 100 ∧ minResults ≤ w.results

instance (w : Weights) (a : Nat) : Decidable (w.valid a) := by unfold Weights.valid; infer_instance

/-- Source: DLR 27/2009/M [corpo] art. 33 n.os 11, 12 (vigor 2025-01-01). Weighted mean of the two parameter scores, truncated
(also art. 47 n.os 1, 6). -/
def weightedMilli (w : Weights) (r c : Nat) : Nat := (w.results * r + w.competences * c) / 100

/-- Source: DLR 27/2009/M [corpo] art. 33 n.os 2 to 11 (vigor 2025-01-01). Final score of a dirigente intermédio: at least three
objectives and five competences, else `none`. -/
def art33Score (w : Weights) (objectives competences : List Level) : Option Nat :=
  if 3 ≤ objectives.length ∧ 5 ≤ competences.length then
    some (weightedMilli w (meanMilli (objectives.map Level.points)) (meanMilli (competences.map Level.points)))
  else none

inductive Mention where | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 47 n.º 5 (vigor 2025-01-01). Mention of a final score in thousandths: muito bom 4 to 5,
bom 3,500 to 3,999, regular 2 to 3,499, inadequado 1 to 1,999; `none` outside. -/
def mentionOfMilli (s : Nat) : Option Mention :=
  if 4000 ≤ s ∧ s ≤ 5000 then some .muitoBom
  else if 3500 ≤ s ∧ s ≤ 3999 then some .bom
  else if 2000 ≤ s ∧ s ≤ 3499 then some .regular
  else if 1000 ≤ s ∧ s ≤ 1999 then some .inadequado
  else none

/-- At thousandths, the four bands cover [1, 5] with no gap. -/
theorem mention_total (s : Nat) (h : 1000 ≤ s ∧ s ≤ 5000) : (mentionOfMilli s).isSome = true := by
  unfold mentionOfMilli
  split <;> try rfl
  split <;> try rfl
  split <;> try rfl
  split <;> try rfl
  omega

/-- Every weighting valid for dirigentes intermédios (75) is valid for workers (60), not conversely. -/
theorem weights33_within_47 (w : Weights) (h : w.valid 75) : w.valid 60 := by
  unfold Weights.valid at *; omega

/-- Best results and worst competences: muito bom for a dirigente intermédio at 75/25, only regular for a worker at 60/40. -/
theorem best_results_worst_competences :
    mentionOfMilli (weightedMilli ⟨75, 25⟩ 5000 1000) = some .muitoBom ∧
    mentionOfMilli (weightedMilli ⟨60, 40⟩ 5000 1000) = some .regular := by decide

/-! ### Art. 36: dirigentes intermédios -/

/-- Consequence of art. 36 n.os 6, 7 for the comissão de serviço. -/
inductive CommissionEffect where
  /-- Ends ("determina a cessação"). -/
  | ends
  /-- Ground for ending ("constitui fundamento"), at the discretion of the competent body. -/
  | groundForEnding
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 36 n.os 6, 7 (vigor 2025-01-01). Not applying SIADAP-RAM 3 for a reason attributable to the
dirigente ends the commission; an "inadequado" is a ground for ending it. -/
def art36CommissionEffect (m : Mention) (notAppliedByOwnFault : Bool) : CommissionEffect :=
  if notAppliedByOwnFault then .ends
  else if m = .inadequado then .groundForEnding
  else .none

/-- Performance recognised for the prizes of art. 36 n.os 11 to 13. -/
inductive Recognition where | excelente | muitoBom | bom | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 36 n.os 11 to 14 (vigor 2025-01-01). Prize of a dirigente intermédio of any grade (1.º to 3.º):
base + 30 % (excelente), + 25 % (muito bom), + 20 % (bom); only with budget allocation (n.º 14). -/
def art36Prize (r : Recognition) (base : Cents) (budgetAllocated : Bool) : Int :=
  if !budgetAllocated then 0 else
  match r with
  | .excelente => prizeOf base 30
  | .muitoBom => prizeOf base 25
  | .bom => prizeOf base 20
  | .other => 0

/-- The prizes rise strictly with the recognition, for any positive base. -/
theorem art36_prize_monotone (base : Cents) (h : 0 < base) :
    art36Prize .bom base true < art36Prize .muitoBom base true ∧
    art36Prize .muitoBom base true < art36Prize .excelente base true := by
  simp only [art36Prize, prizeOf, Bool.not_true]
  simp only [Cents] at *
  constructor <;> (apply Int.mul_lt_mul_of_pos_left _ h; decide)

/-! ### Art. 39, 39-A: who is evaluated -/

/-- Outcome of art. 39 for a worker, by the facts of the previous civil year. -/
inductive Art39Outcome where
  /-- n.º 1: evaluated together with the next cycle. -/
  | jointWithNext
  /-- n.º 2: evaluated. -/
  | evaluated
  /-- n.os 5 to 7: no evaluation; the last evaluation counts, or curricular evaluation on request. -/
  | lastOrCurricular
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 39 n.os 1, 2, 3, 5 (vigor 2025-01-01). `linkMonths`: months of public employment link in the
previous year; `effectiveService`: the corresponding serviço efetivo; `contact`: in functional contact with the evaluator;
`ccaFavourable`: favourable decision of the conselho coordenador where contact was missing. -/
def art39Outcome (linkMonths : Nat) (effectiveService contact ccaFavourable : Bool) : Art39Outcome :=
  if linkMonths < 6 then .jointWithNext
  else if effectiveService && (contact || ccaFavourable) then .evaluated
  else .lastOrCurricular

/-- Source: DLR 27/2009/M [corpo] art. 39 n.os 6, 7 (vigor 2025-01-01). In the n.º 5 case, curricular evaluation is requested when
there is no countable evaluation or the worker wants it changed. -/
def art39NeedsCurricular (hasCountableEval wantsChange : Bool) : Bool := !hasCountableEval || wantsChange

/-- Source: DLR 27/2009/M [corpo] art. 39-A n.º 1 (vigor 2025-01-01). Parameters agreed at most 10 days after successful probation. -/
def art39AContractInTime (probationEnd contracted : Date) : Prop :=
  contracted ≤ fimDiasUteis probationEnd 10

instance (a b : Date) : Decidable (art39AContractInTime a b) := by
  unfold art39AContractInTime; infer_instance

/-- Probation ended on Friday, 5 March 2027: in time until the 19th. -/
example : art39AContractInTime ⟨2027, 3, 5⟩ ⟨2027, 3, 19⟩ ∧
    ¬ art39AContractInTime ⟨2027, 3, 5⟩ ⟨2027, 3, 20⟩ := by decide +kernel

/-- Source: DLR 27/2009/M [corpo] art. 39-A n.º 2 (vigor 2025-01-01). Fewer than six months between the end of probation and the end
of the cycle and more than six months of service: the worker gets "regular"
(for LTFP art. 156 n.º 7). The service is given in whole months and the days left over. -/
def art39ARegular (monthsProbationEndToCycleEnd serviceMonths serviceDays : Nat) : Bool :=
  monthsProbationEndToCycleEnd < 6 &&
    (decide (6 < serviceMonths) || (serviceMonths == 6 && decide (0 < serviceDays)))

/-- Six months and twenty days are more than six months. -/
example : art39ARegular 3 6 20 = true := by decide

/-- Exactly six months of service does not trigger art. 39-A n.º 2, although it satisfies art. 39 n.º 2's "pelo menos seis meses". -/
theorem art39A_six_month_edge :
    art39ARegular 3 6 0 = false ∧ art39Outcome 6 true true false = .evaluated := by decide

/-! ### Art. 40: curricular evaluation -/

/-- Source: DLR 27/2009/M [corpo] art. 40 n.º 1 (vigor 2025-01-01). The curriculum covers the last three years before evaluation year `y`. -/
def art40Years (y : Nat) : List Nat := [y - 3, y - 2, y - 1]

/-- Source: DLR 27/2009/M [corpo] art. 40 n.º 2 (vigor 2025-01-01). Request by 31 December of the year before the evaluation year `y`. -/
def art40RequestDeadline (y : Nat) : Date := diaAberto ⟨y - 1, 12, 31⟩

/-- Sunday, 31 December 2028, and the day after is a holiday: until Tuesday, 2 January 2029. -/
example : art40RequestDeadline 2029 = ⟨2029, 1, 2⟩ := by decide +kernel

/-- Source: DLR 27/2009/M [corpo] art. 40 n.º 7 (vigor 2025-01-01). Last day of the first fortnight
of December of the year before `y`. -/
def art40InformDeadline (y : Nat) : Date := diaAberto ⟨y - 1, 12, 15⟩

/-- Source: DLR 27/2009/M [corpo] art. 40 n.º 7 (vigor 2025-01-01). Services inform the workers in the first fortnight of December of the year before `y`. -/
def art40InformWindow (y : Nat) (d : Date) : Prop :=
  ⟨y - 1, 12, 1⟩ ≤ d ∧ d ≤ art40InformDeadline y

/-- The last day to inform leaves at least 14 days before the request deadline. -/
theorem art40_inform_before_request :
    ∀ y ∈ List.range' 2025 50,
      (art40InformDeadline y).toDays + 14 ≤ (art40RequestDeadline y).toDays := by
  decide +kernel

/-! ### Art. 49: three-year and eight-point rewards -/

/-- Yearly outcome of a worker. -/
inductive Grade where | excelente | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Inclusive reading: an excelente is a muito bom with recognition (art. 48 n.º 1). -/
def Grade.isMuitoBomIncl : Grade → Bool
  | .excelente | .muitoBom => true
  | _ => false

/-- Strict reading: only a muito bom without recognition. -/
def Grade.isMuitoBomStrict : Grade → Bool
  | .muitoBom => true
  | _ => false

/-- Source: DLR 27/2009/M [corpo] art. 49 n.º 7 (vigor 2025-01-01). Points: 3 per excelente, 2 per muito bom. -/
def Grade.points : Grade → Nat
  | .excelente => 3
  | .muitoBom => 2
  | _ => 0

/-- A reward: days of holidays and the prize uplift percentage. -/
structure Reward where
  days : Nat
  pct : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 49 n.os 5, 6, 7 (vigor 2025-01-01). Rewards for the following year. `last3`: the three most recent
years; `counted`: the evaluations whose points count for n.º 7; `strict` selects the strict reading of "muito bom" in n.º 6;
`inForce`: n.os 5 to 7 apply (from the next regional budget, per the DB note). n.º 5: 5 days + 30 %; n.º 6: 3 days + 25 %;
n.º 7 (cumulative, "sem prejuízo"): 3 days + 25 % at 8 points. -/
def art49Rewards (last3 counted : List Grade) (strict inForce : Bool) : List Reward :=
  if !inForce then [] else
  let three := last3.length = 3
  let n5 := three && last3.all (· == .excelente)
  let n6 := three && !n5 && last3.all (fun g => if strict then g.isMuitoBomStrict else g.isMuitoBomIncl)
  let n7 := 8 ≤ (counted.map Grade.points).sum
  (if n5 then [⟨5, 30⟩] else []) ++ (if n6 then [⟨3, 25⟩] else []) ++ (if n7 then [⟨3, 25⟩] else [])

/-- MB, EX, MB (7 points): nothing under the strict reading, n.º 6 under the inclusive reading. -/
theorem art49_readings_differ :
    art49Rewards [.muitoBom, .excelente, .muitoBom] [.muitoBom, .excelente, .muitoBom] true true = [] ∧
    art49Rewards [.muitoBom, .excelente, .muitoBom] [.muitoBom, .excelente, .muitoBom] false true = [⟨3, 25⟩] := by decide

/-- Three excelente years are also 9 points: without consumption of points, n.º 5 and n.º 7 both apply (8 days, two prizes). -/
theorem art49_three_excellent_also_eight_points :
    art49Rewards [.excelente, .excelente, .excelente] [.excelente, .excelente, .excelente] false true = [⟨5, 30⟩, ⟨3, 25⟩] := by decide

/-- Three muito bom years are only 6 points: n.º 6 applies, n.º 7 does not. -/
theorem art49_three_very_good :
    art49Rewards [.muitoBom, .muitoBom, .muitoBom] [.muitoBom, .muitoBom, .muitoBom] false true = [⟨3, 25⟩] := by decide

/-! ### Art. 54: conselho coordenador da avaliação -/

/-- Source: DLR 27/2009/M [corpo] art. 54 n.º 2 (vigor 2025-01-01). Members: the dirigente máximo (president), the dirigentes superiores
of 2.º grau, the head of human resources and one dirigente per organic unit, at most 10 of these. -/
def art54Members (secondGrade units : Nat) : Nat := 1 + secondGrade + 1 + min units 10

/-- Body that exercises the conselho's powers. -/
inductive EvalBody where | conselho | comissao | dirigenteMaximo
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 54 n.º 4 (vigor 2025-01-01). In small services, if the conselho cannot be formed, its powers go,
in order, to a comissão of two to five workers and/or dirigentes, else to the dirigente máximo. -/
def art54Body (conselhoPossible : Bool) (comissaoCandidates : Nat) : EvalBody :=
  if conselhoPossible then .conselho
  else if 2 ≤ comissaoCandidates then .comissao
  else .dirigenteMaximo

/-- Source: DLR 27/2009/M [corpo] art. 54 n.º 4 a) (vigor 2025-01-01). Size of a valid comissão de avaliação. -/
def art54ComissaoSizeOk (n : Nat) : Prop := 2 ≤ n ∧ n ≤ 5

instance (n : Nat) : Decidable (art54ComissaoSizeOk n) := by unfold art54ComissaoSizeOk; infer_instance

/-- Source: DLR 27/2009/M [corpo] art. 54 n.º 7 (vigor 2025-01-01). For a dirigente intermédio of level `evaluatedLevel`, no member may be
a dirigente intermédio or a worker below that level (levels: higher = more senior). -/
def art54MemberAllowed (memberIsSuperior : Bool) (memberLevel evaluatedLevel : Nat) : Prop :=
  memberIsSuperior = true ∨ evaluatedLevel ≤ memberLevel

/-! ### Art. 55: comissão paritária -/

structure Paritaria where
  adminEffective : Nat
  adminSubstitutes : Nat
  workerEffective : Nat
  workerSubstitutes : Nat
  termYears : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 55 n.os 2, 4, 5 (vigor 2015-12-22). Four effective vogais (2 + 2); administration: 4 designated
(2 effective, 2 substitutes); workers: 6 elected (2 effective, 4 substitutes); four-year term. -/
def Paritaria.valid (p : Paritaria) : Prop :=
  p.adminEffective = 2 ∧ p.adminSubstitutes = 2 ∧ p.workerEffective = 2 ∧ p.workerSubstitutes = 4 ∧ p.termYears = 4

instance (p : Paritaria) : Decidable p.valid := by unfold Paritaria.valid; infer_instance

/-- n.os 4 and 5 are consistent with n.º 2: the effective members add to four. -/
theorem art55_effective_four (p : Paritaria) (h : p.valid) : p.adminEffective + p.workerEffective = 4 := by
  unfold Paritaria.valid at h; omega

/-- Source: DLR 27/2009/M [corpo] art. 55 n.º 6 a), b) (vigor 2015-12-22). The election is in December; a polling table has at most five
members (substitutes included); absent nomination, members are designated at least 48 hours before the vote. -/
def art55ElectionOk (electionMonth tableMembers hoursBeforeVoteDesignated : Nat) : Prop :=
  electionMonth = 12 ∧ tableMembers ≤ 5 ∧ 48 ≤ hoursBeforeVoteDesignated

instance (a b c : Nat) : Decidable (art55ElectionOk a b c) := by unfold art55ElectionOk; infer_instance

/-- Source: DLR 27/2009/M [corpo] art. 55 n.º 7 (vigor 2015-12-22). Without worker participation there is no comissão, the evaluation goes on,
and requests for its opinion are irrelevant. -/
def art55Constituted (workersParticipated : Bool) : Bool := workersParticipated

/-- Source: DLR 27/2009/M [corpo] art. 55 n.os 9, 11 (vigor 2015-12-22). The designation/election of one side may be repeated once, within five
days, when at least half of that side's vogais (effective + substitutes: 4 or 6) interrupted their term. -/
def art55MayRepeat (sideTotal interrupted timesRepeated daysUsed : Nat) : Prop :=
  sideTotal ≤ 2 * interrupted ∧ timesRepeated = 0 ∧ daysUsed ≤ 5

instance (a b c d : Nat) : Decidable (art55MayRepeat a b c d) := by unfold art55MayRepeat; infer_instance

/-- Two of the four administration vogais, or three of the six workers' vogais, suffice. -/
theorem art55_half_thresholds : art55MayRepeat 4 2 0 5 ∧ ¬ art55MayRepeat 4 1 0 0 ∧ art55MayRepeat 6 3 0 0 ∧ ¬ art55MayRepeat 6 2 0 0 := by
  decide

/-! ### Procedural deadlines (art. 61-A, 66, 67, 68, 74) -/

/-- Source: DLR 27/2009/M [corpo] art. 61-A n.os 1, 2 (vigor 2025-01-01). Who fixes missing parameters: the evaluator within 10 business days of
the conselho's order; afterwards the evaluator's immediate superior, or, in his absence, the conselho. -/
inductive ParamSetter where | evaluator | superior | conselho
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 61-A n.os 1, 2 (vigor 2025-01-01). Body that may set the parameters on business day `d` after the order. -/
def art61ASetter (d : Nat) (superiorPresent : Bool) : ParamSetter :=
  if d ≤ 10 then .evaluator else if superiorPresent then .superior else .conselho

/-- Source: DLR 27/2009/M [corpo] art. 66 n.os 1, 4, 5 (vigor 1900-01-01). Request for the comissão paritária within 10 business days of knowledge of
the proposal; a hearing of at most 30 minutes, once; the report within 10 business days of the request. -/
def art66InTime (requestDay hearingMinutes hearings reportDay : Nat) : Prop :=
  requestDay ≤ 10 ∧ hearingMinutes ≤ 30 ∧ hearings ≤ 1 ∧ reportDay ≤ 10

instance (a b c d : Nat) : Decidable (art66InTime a b c d) := by unfold art66InTime; infer_instance

/-- Source: DLR 27/2009/M [corpo] art. 67 (vigor 1900-01-01). Homologation "em regra" by 30 April of year `y`; notice to the evaluated within five business days. -/
def art67HomologationDeadline (y : Nat) : Date := diaAberto ⟨y, 4, 30⟩

/-- Sunday, 30 April 2028, and the day after is a holiday: until Tuesday, 2 May. -/
example : art67HomologationDeadline 2028 = ⟨2028, 5, 2⟩ := by decide +kernel

/-- Source: DLR 27/2009/M [corpo] art. 67 (vigor 1900-01-01). Homologation in time (or a justified departure from the rule) and notice within five business days. -/
def art67Ok (y : Nat) (homologation : Date) (justifiedLate : Bool) (noticeBusinessDays : Nat) : Prop :=
  (homologation ≤ art67HomologationDeadline y ∨ justifiedLate = true) ∧ noticeBusinessDays ≤ 5

instance (y : Nat) (h : Date) (b : Bool) (n : Nat) : Decidable (art67Ok y h b n) := by unfold art67Ok; infer_instance

/-- Source: DLR 27/2009/M [corpo] art. 68 n.os 1, 3 (vigor 1900-01-01). Last business day (counted from knowledge) for the complaint, suspension reading:
if documents were requested on day `r` and delivered on day `g`, the days already run (`r`) count and the rest runs from `g`. -/
def art68DeadlineSuspension (docs : Option (Nat × Nat)) : Nat :=
  match docs with
  | none => 10
  | some (r, g) => g + (10 - r)

/-- Source: DLR 27/2009/M [corpo] art. 68 n.os 1, 3 (vigor 1900-01-01). Restart reading of "recomeçando a contar-se": the full 10 days run again from delivery `g`. -/
def art68DeadlineRestart (docs : Option (Nat × Nat)) : Nat :=
  match docs with
  | none => 10
  | some (_, g) => g + 10

/-- The readings coincide when documents are asked on day 0 and differ by `r` days otherwise. -/
theorem art68_readings_differ (r g : Nat) (hr : r ≤ 10) :
    art68DeadlineRestart (some (r, g)) = art68DeadlineSuspension (some (r, g)) + r := by
  simp only [art68DeadlineRestart, art68DeadlineSuspension]; omega

/-- Outcome of a complaint. -/
inductive ComplaintOutcome where | decided | tacitlyRejected | pending
  deriving DecidableEq, Repr

/-- Source: DLR 27/2009/M [corpo] art. 68 n.os 1, 5 (vigor 1900-01-01). Decision within 15 business days; with no answer by then, the complaint is deemed rejected. -/
def art68Outcome (decisionDay : Option Nat) (today : Nat) : ComplaintOutcome :=
  match decisionDay with
  | some d => if d ≤ 15 then .decided else if today > 15 then .tacitlyRejected else .pending
  | none => if today > 15 then .tacitlyRejected else .pending

/-- Source: DLR 27/2009/M [corpo] art. 68 n.º 2 (vigor 1900-01-01). Free access; copies given within five business days. -/
def art68CopiesInTime (businessDays : Nat) (charged : Bool) : Prop := businessDays ≤ 5 ∧ charged = false

/-- Source: DLR 27/2009/M [corpo] art. 74 n.º 1 (vigor 2015-12-22). Services propose next year's objectives by 30 November of year `y`. -/
def art74ProposalDeadline (y : Nat) : Date := diaAberto ⟨y, 11, 30⟩

/-- Source: DLR 27/2009/M [corpo] art. 74 n.º 3 (vigor 2015-12-22). The members of the Government approve the annual objectives by 15 December. -/
def art74ApprovalDeadline (y : Nat) : Date := diaAberto ⟨y, 12, 15⟩

/-- The approval deadline leaves at least 13 days after the proposal deadline. -/
theorem art74_order :
    ∀ y ∈ List.range' 2025 50,
      (art74ProposalDeadline y).toDays + 13 ≤ (art74ApprovalDeadline y).toDays := by
  decide +kernel

/-! ### Art. 79: transitional rule -/

/-- Source: DLR 27/2009/M [corpo] art. 79 n.º 3 (vigor 1900-01-01). The repealed DLR 11/2005/M and Portaria 54/2006 still govern a performance of year `y`
in a service with a specific system derived from that DLR, if `y ≤ 2011`. -/
def art79OldRegimeApplies (y : Nat) (specificSystem : Bool) : Bool := specificSystem && decide (y ≤ 2011)

end Law.Acts.DLR_27_2009_M.P007
