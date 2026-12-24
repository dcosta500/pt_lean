import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 66-B/2007 (SIADAP): quotas, scores, bands, prizes, deadlines

## Articles formalized
4 (definitions that are decidable: ranks of dirigentes, "trabalhadores"), 18-A and 19 (cap on services recognised as excellent),
24 (30-day opinion), 26-A and 75 (quotas for SIADAP 3), 29 (periodicity and eligibility of dirigentes), 30 (reporting dates),
34 and 39 (prizes), 36, 37, 49, 50 (scores, weights, bands, quotas for dirigentes intermédios), 42, 42-A, 43 (who is evaluated,
curricular evaluation), 58 and 59 (composition rules of the conselho coordenador and of the comissão paritária),
65-A, 70, 71, 72 (deadlines of the evaluation procedure), 81 (deadlines of the QUAR cycle).

## Modelling choices and readings
* Scores are kept in thousandths (`4000` = 4,000), because art. 36 n.º 12 and art. 50 n.º 7 say that parameter scores and the
  final score are expressed "até às centésimas e, quando possível, milésimas". The statute does not say whether the
  last digit is rounded or cut; we TRUNCATE (integer division), first each parameter mean and then the weighted mean, as the
  text says that both are "expressas" to that precision. For the bands this makes the mentions a partition of `[1000, 5000]`.
* Weights are percentages that add to 100 ("média ponderada"); then "mínimo 75 % / máximo 25 %" (art. 36 n.º 10) and
  "mínimo 60 % / máximo 40 %" (art. 50 n.os 2, 3) each say the same thing twice (`maximum_redundant`).
  The despacho powers (art. 36 n.º 13, art. 50 n.os 4, 5) are modelled by letting the minimum be a parameter.
* Art. 49 n.º 3, "majorada em 1 nível": read as one step on the three-level scale (1 → 3 → 5); the other reading
  (+1 point, capped at 5) is also defined, and `bump_readings_differ` shows where they differ.
* Quotas: art. 75 n.º 2 says "com aproximação por excesso" (ceiling). It is applied to art. 26-A's percentages too, because
  art. 26-A b) fixes percentages "em sede de SIADAP 3" in place of those of art. 75 n.º 1; and "percentagem" is read as a maximum
  (art. 37 n.º 7 says "máxima" for the dirigentes). Art. 37 n.º 7 and 8 (dirigentes intermédios) carry no rounding rule: the
  caps are cut (floor).
* Art. 37 n.º 8, "podendo haver, pelo menos, um dirigente com tal reconhecimento": the excellent
  ones are "de entre" the muito bom ones, whose 15 % is 0 for 1 to 6 dirigentes. The main reading
  (`dirRespectsQuotas`) gives effect to the minimum: the one recognised as excellent may have the
  muito bom it needs. In the other reading (`dirRespectsQuotasStrict`) the minimum is only of the
  recognition, the 15 % still binds, and n.º 8 has no effect up to 6 dirigentes
  (`strict_reading_voids_minimum`).
* Periods: the Lei has no counting rule of its own. The 30 days of art. 24 n.º 3 and the 10 days of
  art. 42-A n.º 1 are periods of an administrative procedure and count in working days (DL 4/2015
  art. 87). The other reading, consecutive days, has an argument: arts. 65-A, 70, 71 and 72 write
  "dias úteis" and these two do not.
* The fixed dates of arts. 43, 71 and 81 n.os 1, 3 pass to the first working day when the service is
  closed (DL 4/2015 art. 87 f)); those of art. 30, reporting duties, pass a Sunday or holiday
  (Código Civil art. 279 e)). So the request of art. 43 n.º 2 may end in January. The other reading
  stops it on 31 December, because the text ties the date to the "ano civil que antecede a
  avaliação".
* Art. 42-A n.º 2 "mais de seis meses": the effective service is an input in months and days.
* Art. 18-A and art. 19 both cap the services recognised as excellent at 20 %, art. 18-A with a ceiling, art. 19 without any rounding
  (read as a floor); art. 18-A per "área governativa", art. 19 per "ministério". We encode each on its own group size.
* Art. 29 n.º 3 "seis meses": counted in whole months, an input. Business days ("dias úteis") and elapsed days are inputs;
  calendar deadlines are `Law.Date` values.
* Art. 58 n.º 2 "até ao limite de 10, sem prejuízo do disposto no número seguinte, quando superior": read as a cap of 10 unit
  directors; the "quando superior" clause is not encoded.
* Art. 81 n.º 4: the entry-into-force date of the Lei is not in the articles of this batch and is an input.
  The 21 and 30 days of 2008 are spent transitional law: they are added as consecutive days and
  their end is not passed.

## Findings
None. (Art. 18-A and 19 overlap; see `art19_cap_le_art18A_cap` for the difference in rounding.)

## Left out
Art. 4 alíneas a), e), f), g), i), j), l), m) (open-textured or organisational definitions); art. 18-A n.os 2 to 5 (matrix,
opinions, homologation: judgment and competence); art. 19 n.os 2, 3; art. 24 n.os 1, 2, 4;
art. 29 n.º 2 (done only as a flag);
art. 30 n.os 1, 3, 7 (parameters, outcome levels, gestor público); art. 34 n.º 1; art. 36 n.os 2, 6, 7; art. 37 n.os 6; art. 42
n.º 3 art. 42-B interplay (input); art. 43 n.os 1, 3 to 6; art. 58 n.os 1, 5, 6; art. 59 n.º 6 contents of the electoral despacho
(only the 5-member table cap and the December month);
art. 59 n.º 9 the five days to repeat the procedure (the text does not say from when they run);
art. 70 n.os 2, 4, 6; art. 72 n.º 2; art. 75 n.os 3 to 7 (proportional
distribution is "em regra"); art. 81 n.os 2.
-/

namespace Law.Acts.Lei_66_B_2007.P001

open Law
open Law.Prazos (calendario cpaEnd passaFim roll)

/-- `omega` after unfolding the `Cents`/`Rate` abbreviations. -/
local macro "omega'" : tactic => `(tactic| (first | omega | (simp only [Cents, Rate] at *; omega)))

/-- Ceiling of `a / b`. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-! ### Counting of the periods -/

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- A fixed date of the procedure, passed to the first working day when the service is closed.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def diaAberto (d : Date) : Date := Date.ofDays (roll calendario.opn d.toDays)

/-! ### Art. 4: ranks and "trabalhadores" -/

/-- Positions held by a person in a service. -/
inductive Post where
  /-- Direcção superior de 1.º grau (or equivalent). -/
  | superior1
  /-- Other dirigente responsible for a service dependent on a member of the Government. -/
  | otherHeadOfService
  /-- President of a collegial body under the supervision of a member of the Government. -/
  | collegialPresident
  /-- Direcção superior de 2.º grau (or equivalent). -/
  | superior2
  /-- Vice-president or vogal of a collegial direction body. -/
  | collegialMember
  /-- Direcção intermédia (any degree) or equivalent. -/
  | intermediate
  /-- No dirigente post. -/
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 4 b) (vigor 2013-01-01). "Dirigentes máximos do serviço". -/
def Post.isHeadOfService : Post → Bool
  | .superior1 | .otherHeadOfService | .collegialPresident => true
  | _ => false

/-- Source: Lei 66-B/2007 [corpo] art. 4 c) (vigor 2013-01-01). "Dirigentes superiores": heads of service, 2.º grau and collegial members. -/
def Post.isSuperior : Post → Bool
  | .superior1 | .otherHeadOfService | .collegialPresident | .superior2 | .collegialMember => true
  | _ => false

/-- Source: Lei 66-B/2007 [corpo] art. 4 d) (vigor 2013-01-01). "Dirigentes intermédios". -/
def Post.isIntermediate : Post → Bool
  | .intermediate => true
  | _ => false

/-- Source: Lei 66-B/2007 [corpo] art. 4 h) (vigor 2013-01-01). A "trabalhador": a public-administration worker who holds no
dirigente post (or equivalent) and whose link lasts at least six months. -/
def isWorker (post : Post) (linkMonths : Nat) : Prop :=
  post.isSuperior = false ∧ post.isIntermediate = false ∧ 6 ≤ linkMonths

instance (p : Post) (m : Nat) : Decidable (isWorker p m) := by unfold isWorker; infer_instance

/-- Every head of service is a dirigente superior, and no dirigente superior is intermediate. -/
theorem head_is_superior (p : Post) (h : p.isHeadOfService = true) : p.isSuperior = true := by
  cases p <;> simp_all [Post.isHeadOfService, Post.isSuperior]

theorem superior_not_intermediate (p : Post) (h : p.isSuperior = true) : p.isIntermediate = false := by
  cases p <;> simp_all [Post.isSuperior, Post.isIntermediate]

/-! ### Art. 18-A and 19: services recognised as excellent -/

/-- Source: Lei 66-B/2007 [corpo] art. 18-A n.º 1 (vigor 2025-01-01). Largest number of services of an "área governativa" with
`services` services that may be recognised as excellent: 20 %, rounded up. -/
def maxExcellentServices18A (services : Nat) : Nat := ceilDiv (services * 20) 100

/-- Source: Lei 66-B/2007 [corpo] art. 18-A n.º 1 (vigor 2025-01-01). `k` services may be selected among `services`. -/
def within18A (k services : Nat) : Prop := k ≤ maxExcellentServices18A services

instance (k n : Nat) : Decidable (within18A k n) := by unfold within18A; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 19 n.º 1 (vigor 1900-01-01). `k` services of a ministry with `services` services recognised as
excellent: "até 20 %", no rounding rule, so `k` is at most 20 % exactly. -/
def within19 (k services : Nat) : Prop := k * 100 ≤ 20 * services

instance (k n : Nat) : Decidable (within19 k n) := by unfold within19; infer_instance

/-- Same group size: art. 19 never allows more than art. 18-A, and strictly fewer when 20 % is not a whole number. -/
theorem art19_cap_le_art18A_cap (n k : Nat) (h : within19 k n) : within18A k n := by
  unfold within19 at h; unfold within18A maxExcellentServices18A ceilDiv
  apply (Nat.le_div_iff_mul_le (by decide)).2
  omega

theorem art18A_strictly_wider (n : Nat) (h : n % 5 ≠ 0) :
    within18A (n / 5 + 1) n ∧ ¬ within19 (n / 5 + 1) n := by
  unfold within18A within19 maxExcellentServices18A ceilDiv
  constructor
  · apply (Nat.le_div_iff_mul_le (by decide)).2; omega
  · omega

/-! ### Art. 24: opinion of the conselho -/

/-- Source: Lei 66-B/2007 [corpo] art. 24 n.º 3 (vigor 2025-01-01). Last day for the opinion: 30
working days after the evaluated service pronounced itself on the draft report. -/
def opinionDeadline (pronouncement : Date) : Date := fimDiasUteis pronouncement 30

/-- Pronouncement on Monday, 1 March 2027: Good Friday does not count, and the 30 days end on 13
April. In consecutive days they would end on 31 March. -/
example : opinionDeadline ⟨2027, 3, 1⟩ = ⟨2027, 4, 13⟩ := by decide +kernel

/-- Source: Lei 66-B/2007 [corpo] art. 24 n.º 3 (vigor 2025-01-01). The opinion is issued in time. -/
def opinionInTime (pronouncement opinion : Date) : Prop := opinion ≤ opinionDeadline pronouncement

instance (a b : Date) : Decidable (opinionInTime a b) := by unfold opinionInTime; infer_instance

/-! ### Art. 26-A and 75: quotas for SIADAP 3 -/

/-- Quotas of the differentiation of performances, in percent of the evaluated workers. -/
structure Quotas where
  /-- Maximum share of "muito bom". -/
  veryGood : Nat
  /-- Maximum share of the total recognised as excellent (counted among the muito bom). -/
  excellent : Nat
  /-- Maximum share of "bom", if limited. -/
  good : Option Nat

/-- Source: Lei 66-B/2007 [corpo] art. 75 n.º 1 (vigor 2025-01-01). 30 % muito bom, of which 10 % of the total excellent; 30 % bom. -/
def quotas75 : Quotas := ⟨30, 10, some 30⟩

/-- Source: Lei 66-B/2007 [corpo] art. 26-A b) (vigor 2025-01-01). For the cycle after the recognition of the service as excellent: 50 % muito bom,
of which 15 % of the total excellent; "bom" is not limited by art. 75 n.º 1 b). -/
def quotas26A : Quotas := ⟨50, 15, none⟩

/-- Source: Lei 66-B/2007 [corpo] art. 75 n.º 2 (vigor 2025-01-01). Number allowed by a percentage of `n` evaluated workers, rounded up. -/
def quotaCap (n pct : Nat) : Nat := ceilDiv (n * pct) 100

/-- Source: Lei 66-B/2007 [corpo] art. 75 n.º 2 (vigor 2025-01-01). Base on which the percentages fall: workers evaluated, without
those of art. 42 n.º 6 (kept at their last evaluation). -/
def quotaBase (evaluated art42n6 : Nat) : Nat := evaluated - art42n6

/-- Source: Lei 66-B/2007 [corpo] art. 75 n.os 1, 2 (vigor 2025-01-01). `vg` muito bom (of which `ex` excellent) and `g` bom
mentions respect the quotas for a base of `n` workers. Also covers art. 26-A b) i) and ii). -/
def respectsQuotas (q : Quotas) (n vg ex g : Nat) : Prop :=
  ex ≤ vg ∧ vg ≤ quotaCap n q.veryGood ∧ ex ≤ quotaCap n q.excellent ∧
    (match q.good with | some p => g ≤ quotaCap n p | none => True)

theorem quotaCap_mono (n pct pct' : Nat) (h : pct ≤ pct') : quotaCap n pct ≤ quotaCap n pct' := by
  unfold quotaCap ceilDiv
  apply Nat.div_le_div_right
  have := Nat.mul_le_mul_left n h
  omega

/-- In both regimes the excellence cap is within the muito bom cap, so the nesting "de entre estas" is always satisfiable. -/
theorem excellent_cap_le_very_good_cap (n : Nat) :
    quotaCap n quotas75.excellent ≤ quotaCap n quotas75.veryGood ∧
    quotaCap n quotas26A.excellent ≤ quotaCap n quotas26A.veryGood :=
  ⟨quotaCap_mono n _ _ (by decide), quotaCap_mono n _ _ (by decide)⟩

/-- Recognition as excellent raises every cap of art. 75 (and lifts the limit on "bom"). -/
theorem reward_widens_quotas (n : Nat) :
    quotaCap n quotas75.veryGood ≤ quotaCap n quotas26A.veryGood ∧
    quotaCap n quotas75.excellent ≤ quotaCap n quotas26A.excellent :=
  ⟨quotaCap_mono n _ _ (by decide), quotaCap_mono n _ _ (by decide)⟩

/-- Rounding up guarantees at least one excellent recognition in any non-empty base. -/
theorem some_excellent_possible (n : Nat) (h : 1 ≤ n) :
    1 ≤ quotaCap n quotas75.excellent := by
  show 1 ≤ (n * 10 + 100 - 1) / 100
  apply (Nat.le_div_iff_mul_le (by decide)).2
  omega

/-! ### Art. 29: periodicity and eligibility of dirigentes -/

/-- Source: Lei 66-B/2007 [corpo] art. 29 n.os 1, 3 (vigor 2025-01-01). A dirigente is evaluated in a year (of the performance of the previous civil year)
only after at least six months in the post, consecutive or not. -/
def dirigenteEvaluable (monthsInPost : Nat) : Prop := 6 ≤ monthsInPost

instance (m : Nat) : Decidable (dirigenteEvaluable m) := by unfold dirigenteEvaluable; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 29 n.º 1 (vigor 2025-01-01). The civil year whose performance is assessed in the evaluation of year `y`. -/
def evaluatedYear (y : Nat) : Nat := y - 1

/-- Source: Lei 66-B/2007 [corpo] art. 29 n.º 4 (vigor 2025-01-01). An evaluation of a dirigente under Título III has no effect on the career of origin. -/
def titleIIIAffectsCareerOfOrigin : Bool := false

/-- Regimes under which a person who holds a dirigente post is evaluated for the career. -/
inductive CareerRegime where
  /-- Art. 42 n.os 5 to 7 and art. 43 (Título IV, career effects). -/
  | art42and43
  /-- SIADAP 3 yearly, art. 29 n.º 6. -/
  | siadap3
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 29 n.os 5, 6 (vigor 2025-01-01). Career evaluation of a worker who exercises dirigente or equivalent functions:
if under a comissão de serviço, in the form of art. 42 n.os 5 to 7 and art. 43; if the exercise is not titled by a comissão de serviço, SIADAP 3
(and then n.os 4 and 5 do not apply). -/
def careerRegime (underCommission : Bool) : CareerRegime :=
  if underCommission then .art42and43 else .siadap3

/-! ### Art. 30: reporting dates for the evaluation of dirigentes superiores -/

/-- Source: Lei 66-B/2007 [corpo] art. 30 n.º 4 (vigor 2025-01-01). The dirigente máximo sends the monitoring elements to the member of the Government by 31 May. -/
def monitoringDeadline (year : Nat) : Date := passaFim ⟨year, 5, 31⟩

/-- Source: Lei 66-B/2007 [corpo] art. 30 n.º 4 (vigor 2025-01-01). Elements sent in time. -/
def monitoringInTime (year : Nat) (sent : Date) : Prop := sent ≤ monitoringDeadline year

/-- Source: Lei 66-B/2007 [corpo] art. 30 n.º 5 (vigor 2025-01-01). Dirigentes superiores of 2.º grau hand their brief report to the dirigente máximo by 15 May. -/
def secondDegreeReportDeadline (year : Nat) : Date := passaFim ⟨year, 5, 15⟩

/-- Source: Lei 66-B/2007 [corpo] art. 30 n.º 5 (vigor 2025-01-01). Report handed in time. -/
def secondDegreeReportInTime (year : Nat) (handed : Date) : Prop := handed ≤ secondDegreeReportDeadline year

instance (y : Nat) (d : Date) : Decidable (monitoringInTime y d) := by unfold monitoringInTime; infer_instance
instance (y : Nat) (d : Date) : Decidable (secondDegreeReportInTime y d) := by unfold secondDegreeReportInTime; infer_instance

/-- Sunday, 31 May 2026: the elements may be sent on Monday, 1 June. -/
example : monitoringDeadline 2026 = ⟨2026, 6, 1⟩ := by decide +kernel

/-- The 2.º grau reports, which travel with the n.º 4 elements, are due before them, also when a
date passes to the next working day. -/
theorem second_degree_report_due_before_elements :
    ∀ y ∈ List.range' 2025 50, secondDegreeReportDeadline y < monitoringDeadline y := by
  decide +kernel

/-! ### Art. 34 and 39: prizes -/

/-- Source: Lei 66-B/2007 [corpo] art. 34 n.º 3 a) (vigor 2025-01-01). Prize for a dirigente superior of 1.º grau recognised as excellent: 4000 €. -/
def baseExcellencePrize : Cents := 400000

/-- Grades of direcção superior. -/
inductive SuperiorGrade where | g1 | g2
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 34 n.º 3 (vigor 2025-01-01). Excellence prize of a dirigente superior: 4000 € (1.º grau), 85 % of that (2.º grau).
No prize without the recognition (n.º 2: "pode ser atribuído"). -/
def superiorPrize (recognisedExcellent : Bool) : SuperiorGrade → Cents
  | .g1 => if recognisedExcellent then baseExcellencePrize else 0
  | .g2 => if recognisedExcellent then baseExcellencePrize * 85 / 100 else 0

/-- Source: Lei 66-B/2007 [corpo] art. 34 n.º 4 (vigor 2025-01-01). Not applying SIADAP for reasons attributable to the head of service ends his functions. -/
def headCeasesForNonApplication (attributable : Bool) : Bool := attributable

/-- Grades of direcção intermédia. -/
inductive IntermediateGrade where | g1 | g2 | g3OrLower
  deriving DecidableEq, Repr

/-- Qualitative mentions of the final evaluation. -/
inductive Mention where | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 39 n.º 13 (vigor 2025-01-01). Prize of a dirigente intermédio recognised as excellent: 80 %, 70 %, 60 % of the art. 34 n.º 3 a) prize. -/
def excellentIntermediatePrize : IntermediateGrade → Cents
  | .g1 => baseExcellencePrize * 80 / 100
  | .g2 => baseExcellencePrize * 70 / 100
  | .g3OrLower => baseExcellencePrize * 60 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 39 n.º 14 (vigor 2025-01-01). Prize for muito bom: 75 % of the n.º 13 prize of the same grade. -/
def veryGoodIntermediatePrize (g : IntermediateGrade) : Cents := excellentIntermediatePrize g * 75 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 39 n.º 15 (vigor 2025-01-01). Prize for bom: 50 % of the n.º 13 prize of the same grade. -/
def goodIntermediatePrize (g : IntermediateGrade) : Cents := excellentIntermediatePrize g * 50 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 39 n.os 13 to 15 (vigor 2025-01-01). Prize of a dirigente intermédio by mention; `excellent` says whether muito bom
was also recognised as excellent. Regular and inadequado carry no prize. -/
def intermediatePrize (m : Mention) (excellent : Bool) (g : IntermediateGrade) : Cents :=
  match m with
  | .muitoBom => if excellent then excellentIntermediatePrize g else veryGoodIntermediatePrize g
  | .bom => goodIntermediatePrize g
  | _ => 0

/-- Source: Lei 66-B/2007 [corpo] art. 39 n.os 6, 11 (vigor 2025-01-01). Inadequado is ground for ending the commission; not applying SIADAP 3 for a reason
attributable to the dirigente intermédio ends it. -/
def commissionMayEnd (m : Mention) : Bool := m == .inadequado
def commissionEnds (notAppliedByDirigente : Bool) : Bool := notAppliedByDirigente

/-- Prizes fall with the mention, in every grade, and with the grade within a mention. -/
theorem intermediate_prizes_ordered (g : IntermediateGrade) :
    0 < goodIntermediatePrize g ∧ goodIntermediatePrize g < veryGoodIntermediatePrize g ∧
      veryGoodIntermediatePrize g < excellentIntermediatePrize g := by
  cases g <;> decide

theorem intermediate_prizes_by_grade :
    excellentIntermediatePrize .g3OrLower < excellentIntermediatePrize .g2 ∧
    excellentIntermediatePrize .g2 < excellentIntermediatePrize .g1 := by decide

/-- A 2.º grau superior's prize (85 %) is above the best intermediate prize (80 %). -/
theorem superior_prize_above_intermediate (g : IntermediateGrade) :
    excellentIntermediatePrize g < superiorPrize true .g2 := by
  cases g <;> decide

/-- With the 4000 € base all the percentages of arts. 34 and 39 are exact (no rounding is ever needed). -/
theorem prizes_exact (p : Nat) : baseExcellencePrize * p / 100 * 100 = baseExcellencePrize * p := by
  unfold baseExcellencePrize; omega'

/-! ### Art. 36, 37, 49, 50: scores, weights, mentions -/

/-- The three-level scale of art. 36 n.os 3 and 8 (objectives: superado / atingido / não atingido; competences: elevado / demonstrada / não demonstrada). -/
inductive Level where | high | mid | low
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 36 n.os 3, 8 (vigor 2025-01-01). Points: 5, 3, 1. (Art. 49 n.º 1 has the same table for the competences of workers.) -/
def Level.points : Level → Nat
  | .high => 5
  | .mid => 3
  | .low => 1

/-- Source: Lei 66-B/2007 [corpo] art. 36 n.os 4, 9 (vigor 2025-01-01). Arithmetic mean of the points, in thousandths, truncated
(art. 49 n.º 2 for the competences of workers). Defined as 0 for an empty list, which no valid evaluation has. -/
def meanMilli (ps : List Nat) : Nat := ps.sum * 1000 / ps.length

/-- Percentages of the two parameters. -/
structure Weights where
  results : Nat
  competences : Nat

/-- Source: Lei 66-B/2007 [corpo] art. 36 n.º 10 (vigor 2025-01-01). Weights are valid when they add to 100, "Resultados" has at least `minResults` % and
"Competências" at most `maxCompetences` %. Art. 36 n.º 10 is (75, 25) and art. 50 n.os 2, 3 is (60, 40); n.º 13 of art. 36 and n.os 4, 5 of art. 50 allow other limits by despacho. -/
def Weights.valid (w : Weights) (minResults maxCompetences : Nat) : Prop :=
  w.results + w.competences = 100 ∧ minResults ≤ w.results ∧ w.competences ≤ maxCompetences

instance (w : Weights) (a b : Nat) : Decidable (w.valid a b) := by unfold Weights.valid; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 36 n.os 10, 11, 12 (vigor 2025-01-01). Final score (thousandths): weighted mean of the two parameter scores, truncated.
Also art. 50 n.os 1, 7 for workers. -/
def weightedMilli (w : Weights) (resultsMilli competencesMilli : Nat) : Nat :=
  (w.results * resultsMilli + w.competences * competencesMilli) / 100

/-- Source: Lei 66-B/2007 [corpo] art. 36 n.os 1 to 9 (vigor 2025-01-01). Final score of a dirigente intermédio from the levels on each objective and each
competence, with the minimum numbers of n.os 2 (three objectives) and 5 (five competences). `none` if those minimums are not met. -/
def dirigenteIntermedioScore (w : Weights) (objectives competences : List Level) : Option Nat :=
  if 3 ≤ objectives.length ∧ 5 ≤ competences.length then
    some (weightedMilli w (meanMilli (objectives.map Level.points)) (meanMilli (competences.map Level.points)))
  else none

/-- Source: Lei 66-B/2007 [corpo] art. 37 n.º 1 (vigor 2025-01-01). Mention of a final score in thousandths: muito bom 4 to 5, bom 3,500 to 3,999, regular 2 to 3,499,
inadequado 1 to 1,999; `none` outside [1, 5]. Same table in art. 50 n.º 6. -/
def mentionOfMilli (s : Nat) : Option Mention :=
  if 4000 ≤ s ∧ s ≤ 5000 then some .muitoBom
  else if 3500 ≤ s ∧ s ≤ 3999 then some .bom
  else if 2000 ≤ s ∧ s ≤ 3499 then some .regular
  else if 1000 ≤ s ∧ s ≤ 1999 then some .inadequado
  else none

/-- Source: Lei 66-B/2007 [corpo] art. 50 n.º 6 (vigor 2025-01-01). Mention of a worker's final score; the same table as art. 37 n.º 1 (art. 50 n.º 6 d) adds only a description of "inadequado"). -/
def workerMention (s : Nat) : Option Mention := mentionOfMilli s

/-- Source: Lei 66-B/2007 [corpo] art. 49 n.º 3 (vigor 1900-01-01). One level up on the three-level scale, capped at "high". -/
def Level.bump : Level → Level
  | .low => .mid
  | .mid => .high
  | .high => .high

/-- Source: Lei 66-B/2007 [corpo] art. 49 n.º 3 (vigor 1900-01-01). The other reading: one point up, capped at 5. -/
def pointsBumpedByOnePoint (l : Level) : Nat := min 5 (l.points + 1)

/-- Source: Lei 66-B/2007 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Points of the competence chosen for training (art. 48 n.º 5): majorada if its training evaluation is positive. -/
def trainedCompetencePoints (l : Level) (trainingPositive : Bool) : Nat :=
  if trainingPositive then l.bump.points else l.points

/-- Source: Lei 66-B/2007 [corpo] art. 49 n.os 1, 2 (vigor 1900-01-01). Competences score of a worker: simple mean of the points. -/
def workerCompetencesMilli (comps : List Level) : Nat := meanMilli (comps.map Level.points)

/-- The two readings of "majorada em 1 nível" differ for "não demonstrada" and "demonstrada". -/
theorem bump_readings_differ :
    (Level.low.bump.points ≠ pointsBumpedByOnePoint .low) ∧ (Level.mid.bump.points ≠ pointsBumpedByOnePoint .mid) ∧
    (Level.high.bump.points = pointsBumpedByOnePoint .high) := by decide

theorem sum_bounds : ∀ ps : List Nat, (∀ p ∈ ps, 1 ≤ p ∧ p ≤ 5) → ps.length ≤ ps.sum ∧ ps.sum ≤ 5 * ps.length := by
  intro ps
  induction ps with
  | nil => intro _; simp
  | cons a t ih =>
    intro h
    have ha := h a (by simp)
    have ht := ih (fun p hp => h p (by simp [hp]))
    simp only [List.length_cons, List.sum_cons]
    omega

/-- The mean of a non-empty list of scores in [1, 5] lies in [1000, 5000] thousandths. -/
theorem meanMilli_bounds (ps : List Nat) (hne : ps ≠ []) (h : ∀ p ∈ ps, 1 ≤ p ∧ p ≤ 5) :
    1000 ≤ meanMilli ps ∧ meanMilli ps ≤ 5000 := by
  have hlen : 0 < ps.length := List.length_pos_iff.2 hne
  obtain ⟨h1, h2⟩ := sum_bounds ps h
  unfold meanMilli
  constructor
  · apply (Nat.le_div_iff_mul_le hlen).2; omega
  · have : ps.sum * 1000 / ps.length < 5001 := (Nat.div_lt_iff_lt_mul hlen).2 (by omega)
    omega

/-- With weights adding to 100, the final score stays in [1000, 5000] and the weighted mean is monotone. -/
theorem weighted_bounds (w : Weights) (hw : w.results + w.competences = 100) (r c : Nat)
    (hr : 1000 ≤ r ∧ r ≤ 5000) (hc : 1000 ≤ c ∧ c ≤ 5000) :
    1000 ≤ weightedMilli w r c ∧ weightedMilli w r c ≤ 5000 := by
  obtain ⟨hr1, hr2⟩ := hr
  obtain ⟨hc1, hc2⟩ := hc
  have h1 := Nat.mul_le_mul_left w.results hr1
  have h2 := Nat.mul_le_mul_left w.competences hc1
  have h3 := Nat.mul_le_mul_left w.results hr2
  have h4 := Nat.mul_le_mul_left w.competences hc2
  have e1 : w.results * 1000 + w.competences * 1000 = 100000 := by omega
  have e2 : w.results * 5000 + w.competences * 5000 = 500000 := by omega
  unfold weightedMilli
  constructor
  · apply (Nat.le_div_iff_mul_le (by decide)).2; omega
  · have : (w.results * r + w.competences * c) / 100 < 5001 := (Nat.div_lt_iff_lt_mul (by decide)).2 (by omega)
    omega

theorem weighted_mono (w : Weights) {r r' c c' : Nat} (hr : r ≤ r') (hc : c ≤ c') :
    weightedMilli w r c ≤ weightedMilli w r' c' := by
  unfold weightedMilli
  apply Nat.div_le_div_right
  exact Nat.add_le_add (Nat.mul_le_mul_left _ hr) (Nat.mul_le_mul_left _ hc)

/-- Every final score in [1, 5] has exactly one mention: the bands of art. 37 n.º 1 and art. 50 n.º 6 leave no gaps at this precision. -/
theorem mention_total (s : Nat) (h : 1000 ≤ s ∧ s ≤ 5000) : (mentionOfMilli s).isSome = true := by
  unfold mentionOfMilli
  split <;> try rfl
  split <;> try rfl
  split <;> try rfl
  split <;> try rfl
  omega

/-- With the maximum on "Resultados" and the minimum on "Competências", art. 36's 75/25 weights reach exactly the "muito bom" threshold of 4,000
(competences all "não demonstrada"), whereas art. 50's 60/40 weights give only 3,400 ("regular"). -/
theorem best_results_worst_competences :
    mentionOfMilli (weightedMilli ⟨75, 25⟩ 5000 1000) = some .muitoBom ∧
    mentionOfMilli (weightedMilli ⟨60, 40⟩ 5000 1000) = some .regular := by decide

/-- The "máximo" clause is implied by the "mínimo" clause once the weights add to 100 and the two limits add to 100. -/
theorem maximum_redundant (w : Weights) (a b : Nat) (hab : a + b = 100) (h : w.results + w.competences = 100) :
    (a ≤ w.results ↔ w.competences ≤ b) := by omega

/-- Every weighting valid under art. 36 n.º 10 (75/25) is valid under art. 50 n.os 2, 3 (60/40). -/
theorem weights36_valid_for_50 (w : Weights) (h : w.valid 75 25) : w.valid 60 40 := by
  unfold Weights.valid at *; omega

/-- Source: Lei 66-B/2007 [corpo] art. 37 n.º 7 b) (vigor 2025-01-01). Largest number of "bom" among `n` dirigentes intermédios: 15 %, cut (no rounding rule). -/
def dirGoodCap (n : Nat) : Nat := n * 15 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 37 n.º 7 a) (vigor 2025-01-01). Largest number of "muito bom" among `n` dirigentes intermédios: 15 %, cut. -/
def dirVeryGoodCap (n : Nat) : Nat := n * 15 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 37 n.os 7 a), 8 (vigor 2025-01-01). Largest number of excellent recognitions among `n` dirigentes intermédios: 5 % of the total, cut,
but at least one when the percentage gives less than one unit (and there is at least one dirigente). -/
def dirExcellentCap (n : Nat) : Nat := if 1 ≤ n ∧ n * 5 < 100 then 1 else n * 5 / 100

/-- Source: Lei 66-B/2007 [corpo] art. 37 n.os 7, 8 (vigor 2025-01-01). Mentions awarded among `n`
dirigentes intermédios respect the quotas (excellent counted among the muito bom). The muito bom
recognised as excellent under the minimum of n.º 8 fits even when the 15 % is 0. -/
def dirRespectsQuotas (n vg ex g : Nat) : Prop :=
  ex ≤ vg ∧ vg ≤ max (dirVeryGoodCap n) ex ∧ ex ≤ dirExcellentCap n ∧ g ≤ dirGoodCap n

/-- The other reading of n.º 8: the minimum of one is only of the recognition, and the 15 % of the
muito bom always binds. Source: Lei 66-B/2007 [corpo] art. 37 n.os 7, 8 (vigor 2025-01-01). -/
def dirRespectsQuotasStrict (n vg ex g : Nat) : Prop :=
  ex ≤ vg ∧ vg ≤ dirVeryGoodCap n ∧ ex ≤ dirExcellentCap n ∧ g ≤ dirGoodCap n

instance (n vg ex g : Nat) : Decidable (dirRespectsQuotas n vg ex g) := by
  unfold dirRespectsQuotas; infer_instance

instance (n vg ex g : Nat) : Decidable (dirRespectsQuotasStrict n vg ex g) := by
  unfold dirRespectsQuotasStrict; infer_instance

/-- Four dirigentes: one muito bom recognised as excellent respects the quotas. A muito bom without
the recognition does not. -/
example : dirRespectsQuotas 4 1 1 0 ∧ ¬ dirRespectsQuotas 4 1 0 0 ∧
    ¬ dirRespectsQuotasStrict 4 1 1 0 := by decide

/-- In the main reading, every service with a dirigente intermédio may have one excellent. -/
theorem one_excellent_always_possible (n : Nat) (h : 1 ≤ n) : dirRespectsQuotas n 1 1 0 := by
  unfold dirRespectsQuotas dirExcellentCap
  refine ⟨by omega, by omega, ?_, by omega⟩
  split <;> omega

/-- In the strict reading, for 1 to 6 dirigentes the muito bom cap is 0 and nobody can be
recognised as excellent, although n.º 8 allows one. -/
theorem strict_reading_voids_minimum (n : Nat) (h1 : 1 ≤ n) (h2 : n ≤ 6) :
    dirVeryGoodCap n = 0 ∧ dirExcellentCap n = 1 ∧
      ¬ ∃ vg ex g, dirRespectsQuotasStrict n vg ex g ∧ 1 ≤ ex := by
  unfold dirVeryGoodCap dirExcellentCap dirRespectsQuotasStrict
  refine ⟨by omega, by simp; omega, ?_⟩
  rintro ⟨vg, ex, g, ⟨a, b, c, d⟩, e⟩
  simp only [dirVeryGoodCap, dirExcellentCap] at *
  omega

/-- From 7 dirigentes on, the minimum-one rule is never needed for muito bom and the nesting is satisfiable (cap of excellent ≤ cap of muito bom). -/
theorem dir_excellent_cap_le_very_good_cap (n : Nat) (h : 7 ≤ n) : dirExcellentCap n ≤ dirVeryGoodCap n := by
  unfold dirExcellentCap dirVeryGoodCap
  split <;> omega

/-- So from 7 dirigentes on the two readings of n.º 8 agree. -/
theorem quota_readings_agree_from_seven (n vg ex g : Nat) (h : 7 ≤ n) :
    dirRespectsQuotas n vg ex g ↔ dirRespectsQuotasStrict n vg ex g := by
  have hc := dir_excellent_cap_le_very_good_cap n h
  unfold dirRespectsQuotas dirRespectsQuotasStrict
  omega

/-! ### Art. 42, 42-A, 43: who is evaluated, and curricular evaluation -/

/-- Outcome of the eligibility tests of art. 42. -/
inductive EvalOutcome where
  /-- Evaluated in this cycle (n.os 2, 3). -/
  | evaluated
  /-- Performance of the period evaluated jointly with the next cycle (n.º 1). -/
  | jointWithNext
  /-- No evaluation under this title (n.º 5). -/
  | notEvaluated
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 42 n.os 1, 2, 3, 5 (vigor 2025-01-01). Eligibility of a worker for evaluation, from the previous civil year: link of public employment
for less than six months gives a joint evaluation with the next cycle; at least six months of link and of effective service (art. 4 f)) give evaluation if the
service was in functional contact with the evaluator, or the conselho coordenador decided favourably, or art. 42-B dispenses the contact (input); otherwise no evaluation. -/
def evaluationOutcome (linkMonths effectiveServiceMonths : Nat) (functionalContact favourableDecision art42BDispenses : Bool) : EvalOutcome :=
  if linkMonths < 6 then .jointWithNext
  else if 6 ≤ effectiveServiceMonths ∧ (functionalContact = true ∨ favourableDecision = true ∨ art42BDispenses = true) then .evaluated
  else .notEvaluated

/-- Source: Lei 66-B/2007 [corpo] art. 42 n.os 6, 7 (vigor 2025-01-01). Worker not evaluated (n.º 5) who keeps the last evaluation for the career and is outside the quotas of art. 75. -/
def keepsLastEvaluation (o : EvalOutcome) (hasRelevantPriorEvaluation : Bool) : Prop :=
  o = .notEvaluated ∧ hasRelevantPriorEvaluation = true

/-- Source: Lei 66-B/2007 [corpo] art. 42 n.º 7 (vigor 2025-01-01). Worker not evaluated who may ask for curricular evaluation: one with no relevant prior evaluation, or who wants it changed. -/
def mayRequestCurricular (o : EvalOutcome) (hasRelevantPriorEvaluation wantsChange : Bool) : Prop :=
  o = .notEvaluated ∧ (hasRelevantPriorEvaluation = false ∨ wantsChange = true)

instance (o : EvalOutcome) (a : Bool) : Decidable (keepsLastEvaluation o a) := by unfold keepsLastEvaluation; infer_instance
instance (o : EvalOutcome) (a b : Bool) : Decidable (mayRequestCurricular o a b) := by unfold mayRequestCurricular; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 42-A n.º 1 (vigor 2025-01-01). Last day to contract the
parameters: 10 working days after the end of the trial period. -/
def contractingDeadline (trialPeriodEnd : Date) : Date := fimDiasUteis trialPeriodEnd 10

/-- Trial period ended on Friday, 5 March 2027: until the 19th, and not the 15th. -/
example : contractingDeadline ⟨2027, 3, 5⟩ = ⟨2027, 3, 19⟩ := by decide +kernel

/-- Source: Lei 66-B/2007 [corpo] art. 42-A n.º 2 (vigor 2025-01-01). A worker who entered or changed career gets "regular" when less than six months separate the end of the trial
period from the end of the cycle and the worker has more than six months of effective service,
given in whole months and the days left over. -/
def regularAttributed (monthsTrialEndToCycleEnd serviceMonths serviceDays : Nat) : Prop :=
  monthsTrialEndToCycleEnd < 6 ∧ (6 < serviceMonths ∨ serviceMonths = 6 ∧ 0 < serviceDays)

instance (a b c : Nat) : Decidable (regularAttributed a b c) := by
  unfold regularAttributed; infer_instance

/-- Six months and twenty days are more than six months; exactly six months are not. -/
example : regularAttributed 3 6 20 ∧ ¬ regularAttributed 3 6 0 := by decide

/-- Source: Lei 66-B/2007 [corpo] art. 43 n.º 2 (vigor 2025-01-01). Last day to request curricular evaluation for an evaluation in year `evalYear`: 31 December of the preceding year. -/
def curricularRequestDeadline (evalYear : Nat) : Date := diaAberto ⟨evalYear - 1, 12, 31⟩

/-- Source: Lei 66-B/2007 [corpo] art. 43 n.º 7 (vigor 2025-01-01). Last day of the "primeira quinzena de dezembro" by which services inform the workers concerned. -/
def curricularNoticeDeadline (evalYear : Nat) : Date := diaAberto ⟨evalYear - 1, 12, 15⟩

/-- Source: Lei 66-B/2007 [corpo] art. 43 n.os 2, 7 (vigor 2025-01-01). Request in time. -/
def curricularRequestInTime (evalYear : Nat) (requested : Date) : Prop := requested ≤ curricularRequestDeadline evalYear

instance (y : Nat) (d : Date) : Decidable (curricularRequestInTime y d) := by unfold curricularRequestInTime; infer_instance

/-- Who carries out the curricular evaluation. -/
inductive Evaluator where | immediateSuperior | designatedByHead
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 43 n.º 6 (vigor 2025-01-01). The immediate superior evaluates; if absent or impeded, an evaluator designated by the dirigente máximo. -/
def curricularEvaluator (superiorAvailable : Bool) : Evaluator :=
  if superiorAvailable then .immediateSuperior else .designatedByHead

/-- Sunday, 31 December 2028, and the day after is a holiday: the worker may ask until Tuesday, 2
January 2029. -/
example : curricularRequestDeadline 2029 = ⟨2029, 1, 2⟩ := by decide +kernel

/-- The last day to give notice always leaves at least 14 days to make the request. -/
theorem notice_precedes_request_by_14_days :
    ∀ y ∈ List.range' 2025 50,
      (curricularNoticeDeadline y).toDays + 14 ≤ (curricularRequestDeadline y).toDays := by
  decide +kernel

/-! ### Art. 58 and 59: composition rules -/

/-- Source: Lei 66-B/2007 [corpo] art. 58 n.º 2 (vigor 1900-01-01). Size of the conselho coordenador: the dirigente máximo (president), the dirigentes superiores of 2.º grau,
the HR manager and one dirigente of each organic unit up to 10 (art. 58 n.º 2; the "quando superior" clause is not encoded). -/
def councilSize (secondDegreeSuperiors organicUnits : Nat) (hrManager : Bool) : Nat :=
  1 + secondDegreeSuperiors + (if hrManager then 1 else 0) + min organicUnits 10

/-- Source: Lei 66-B/2007 [corpo] art. 58 n.º 7 (vigor 1900-01-01). Size of the restricted council for evaluating dirigentes intermédios: only dirigentes superiores and the HR manager. -/
def restrictedCouncilSize (secondDegreeSuperiors : Nat) (hrManager : Bool) : Nat :=
  1 + secondDegreeSuperiors + (if hrManager then 1 else 0)

/-- Holders of the competences of the council. -/
inductive CouncilHolder where | council | commission | headOfService
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 58 n.º 4 (vigor 1900-01-01). In small services, where the council cannot be formed, a commission of two to five workers and/or dirigentes designated by the head;
if the commission cannot be formed either, the dirigente máximo. -/
def councilHolder (councilFormable : Bool) (commissionMembers : Nat) : CouncilHolder :=
  if councilFormable then .council
  else if 2 ≤ commissionMembers ∧ commissionMembers ≤ 5 then .commission
  else .headOfService

/-- The restricted council is never larger than the full one. -/
theorem restricted_le_full (s u : Nat) (hr : Bool) : restrictedCouncilSize s hr ≤ councilSize s u hr := by
  unfold restrictedCouncilSize councilSize; omega

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 2, 4, 5 (vigor 2013-01-01). Shape of a comissão paritária: two effective Administration members (n.º 2; n.º 4 adds two alternates) and two effective
workers' representatives (n.º 2; n.º 5 elects six, two effective and four alternates). -/
structure Paritaria where
  adminEffective : Nat
  adminAlternates : Nat
  workersEffective : Nat
  workersAlternates : Nat

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 2, 4, 5 (vigor 2013-01-01). The composition matches the statute: four vogais in all and 4 + 6 designated or elected. -/
def Paritaria.valid (p : Paritaria) : Prop :=
  p.adminEffective = 2 ∧ p.adminAlternates = 2 ∧ p.workersEffective = 2 ∧ p.workersAlternates = 4

instance (p : Paritaria) : Decidable p.valid := by unfold Paritaria.valid; infer_instance

/-- Which side. -/
inductive Side where | administration | workers
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 4, 5 (vigor 2013-01-01). Effective plus alternate seats of a side. -/
def totalSeats : Side → Nat
  | .administration => 4
  | .workers => 6

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 4, 5 (vigor 2013-01-01). Mandate of four years: last year it covers. -/
def mandateEndYear (startYear : Nat) : Nat := startYear + 4

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.º 6 b) (vigor 2013-01-01). A polling station has at most five members, alternates included. -/
def pollingStationSizeOk (members : Nat) : Prop := members ≤ 5

instance (m : Nat) : Decidable (pollingStationSizeOk m) := by unfold pollingStationSizeOk; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.º 8 (vigor 2013-01-01). An effective member is replaced by an alternate when his mandate is interrupted or when the case involves him as evaluated or evaluator. -/
def mustBeReplaced (mandateInterrupted involvedInCase : Bool) : Bool := mandateInterrupted || involvedInCase

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 9, 10 (vigor 2013-01-01). The designation or
election of a side may be repeated once when at least half of its effective and alternate members
have interrupted the mandate. -/
def mayRepeatProcedure (s : Side) (interrupted repetitionsDone : Nat) : Prop :=
  totalSeats s ≤ 2 * interrupted ∧ repetitionsDone = 0

instance (s : Side) (a b : Nat) : Decidable (mayRepeatProcedure s a b) := by unfold mayRepeatProcedure; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 59 n.os 7, 11 (vigor 2013-01-01). The comissão paritária is constituted only if workers took part in the election; and a request for its appreciation
is irrelevant when it is not constituted or when the repetition of n.º 9 proved impossible. The evaluation proceeds in either case. -/
def requestsRelevant (workersTookPart repetitionImpossible : Bool) : Bool := workersTookPart && !repetitionImpossible

/-- For the workers' side the threshold of n.º 9 is three of six; for the Administration two of four. -/
theorem repeat_thresholds :
    (∀ k, mayRepeatProcedure .administration k 0 ↔ 2 ≤ k) ∧ (∀ k, mayRepeatProcedure .workers k 0 ↔ 3 ≤ k) := by
  constructor <;> intro k <;> simp [mayRepeatProcedure, totalSeats] <;> omega

/-! ### Art. 65-A, 70, 71, 72: procedure deadlines -/

/-- Source: Lei 66-B/2007 [corpo] art. 65-A n.º 1 (vigor 2025-01-01). The conselho coordenador gives at most 10 business days to fix the parameters. -/
def contractualizationBusinessDays : Nat := 10

/-- Who contracts the missing parameters. -/
inductive Contractor where | superiorOfEvaluator | council
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2007 [corpo] art. 65-A n.º 2 (vigor 2025-01-01). After the period without contractualization, the evaluator's immediate superior contracts, or, in his absence, the council. -/
def fallbackContractor (superiorPresent : Bool) : Contractor :=
  if superiorPresent then .superiorOfEvaluator else .council

/-- Source: Lei 66-B/2007 [corpo] art. 65-A n.os 1, 2 (vigor 2025-01-01). The fallback applies once the period has elapsed and the parameters are still not contracted. -/
def fallbackApplies (businessDaysElapsed : Nat) (contracted : Bool) : Prop :=
  contracted = false ∧ contractualizationBusinessDays < businessDaysElapsed

instance (n : Nat) (b : Bool) : Decidable (fallbackApplies n b) := by unfold fallbackApplies; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 70 n.º 1 (vigor 1900-01-01). The worker asks for the comissão paritária within 10 business days of knowing the proposal. -/
def paritariaRequestInTime (businessDaysSinceKnowledge : Nat) : Prop := businessDaysSinceKnowledge ≤ 10

/-- Source: Lei 66-B/2007 [corpo] art. 70 n.os 3, 5 (vigor 1900-01-01). A timely request must be heard (never refused); its appreciation is due within 10 business days of the request. -/
def paritariaMustHear (businessDaysSinceKnowledge : Nat) : Prop := paritariaRequestInTime businessDaysSinceKnowledge

/-- Source: Lei 66-B/2007 [corpo] art. 70 n.º 5 (vigor 1900-01-01). Appreciation in time. -/
def paritariaAppreciationInTime (businessDaysSinceRequest : Nat) : Prop := businessDaysSinceRequest ≤ 10

/-- Source: Lei 66-B/2007 [corpo] art. 70 n.º 4 (vigor 1900-01-01). A hearing of evaluator or evaluated is held once and lasts at most thirty minutes. -/
def hearingOk (minutes hearingsHeld : Nat) : Prop := minutes ≤ 30 ∧ hearingsHeld ≤ 1

instance (n : Nat) : Decidable (paritariaRequestInTime n) := by unfold paritariaRequestInTime; infer_instance
instance (n : Nat) : Decidable (paritariaMustHear n) := by unfold paritariaMustHear; infer_instance
instance (n : Nat) : Decidable (paritariaAppreciationInTime n) := by unfold paritariaAppreciationInTime; infer_instance
instance (a b : Nat) : Decidable (hearingOk a b) := by unfold hearingOk; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 71 (vigor 1900-01-01). Homologation "em regra" by 30
April. -/
def homologationDeadline (year : Nat) : Date := diaAberto ⟨year, 4, 30⟩

/-- Source: Lei 66-B/2007 [corpo] art. 71 (vigor 1900-01-01). `exceptional` records a justified
departure from the rule. -/
def homologationInTime (year : Nat) (homologated : Date) (exceptional : Bool) : Prop :=
  homologated ≤ homologationDeadline year ∨ exceptional = true

/-- Sunday, 30 April 2028, and the day after is a holiday: until Tuesday, 2 May. -/
example : homologationDeadline 2028 = ⟨2028, 5, 2⟩ := by decide +kernel

/-- Source: Lei 66-B/2007 [corpo] art. 71 (vigor 1900-01-01). The evaluated is told of the homologation within five business days. -/
def homologationNoticeInTime (businessDays : Nat) : Prop := businessDays ≤ 5

instance (y : Nat) (d : Date) (e : Bool) : Decidable (homologationInTime y d e) := by unfold homologationInTime; infer_instance
instance (n : Nat) : Decidable (homologationNoticeInTime n) := by unfold homologationNoticeInTime; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 72 n.º 1 (vigor 2025-01-01). Complaint against the homologation within 10 business days of knowing it. -/
def complaintInTime (businessDaysSinceKnowledge : Nat) : Prop := businessDaysSinceKnowledge ≤ 10

/-- Source: Lei 66-B/2007 [corpo] art. 72 n.º 1 (vigor 2025-01-01). Decision on the complaint within 10 business days (counted here from the complaint). -/
def complaintDecisionInTime (businessDaysSinceComplaint : Nat) : Prop := businessDaysSinceComplaint ≤ 10

instance (n : Nat) : Decidable (complaintInTime n) := by unfold complaintInTime; infer_instance
instance (n : Nat) : Decidable (complaintDecisionInTime n) := by unfold complaintDecisionInTime; infer_instance

/-! ### Art. 81: QUAR cycle -/

/-- Source: Lei 66-B/2007 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Services build the QUAR and propose next year's objectives by 30 November. -/
def quarProposalDeadline (year : Nat) : Date := diaAberto ⟨year, 11, 30⟩

/-- Source: Lei 66-B/2007 [corpo] art. 81 n.º 3 (vigor 1900-01-01). Members of the Government approve the annual objectives by 15 December. -/
def objectivesApprovalDeadline (year : Nat) : Date := diaAberto ⟨year, 12, 15⟩

/-- Source: Lei 66-B/2007 [corpo] art. 81 n.os 1, 3 (vigor 1900-01-01). Both steps of a year done in time. -/
def quarCycleInTime (year : Nat) (proposed approved : Date) : Prop :=
  proposed ≤ quarProposalDeadline year ∧ approved ≤ objectivesApprovalDeadline year

instance (y : Nat) (a b : Date) : Decidable (quarCycleInTime y a b) := by unfold quarCycleInTime; infer_instance

/-- Source: Lei 66-B/2007 [corpo] art. 81 n.º 4 a) (vigor 1900-01-01). For the performance of 2008 the n.º 1 actions are due 21 days, and the n.º 3 decisions 30 days, after the Lei entered into force (input date). -/
def transitionalProposalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 21
def transitionalApprovalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: Lei 66-B/2007 [corpo] art. 81 n.º 4 b) (vigor 1900-01-01). Missing cartas de missão of dirigentes superiores are signed within 30 days of the entry into force. -/
def transitionalMissionLetterDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- The last day to approve comes at least 13 days after the last day to propose; in the 2008
transition, 9 days after. -/
theorem approval_gap_at_least_13_days :
    ∀ y ∈ List.range' 2025 50,
      (quarProposalDeadline y).toDays + 13 ≤ (objectivesApprovalDeadline y).toDays := by
  decide +kernel

/-- Illustration (the real entry-into-force date is an input): from 2008-01-01 the two transitional deadlines are 2008-01-22 and 2008-01-31. -/
example : transitionalProposalDeadline ⟨2008, 1, 1⟩ = ⟨2008, 1, 22⟩ ∧
    transitionalApprovalDeadline ⟨2008, 1, 1⟩ = ⟨2008, 1, 31⟩ := by decide

end Law.Acts.Lei_66_B_2007.P001
