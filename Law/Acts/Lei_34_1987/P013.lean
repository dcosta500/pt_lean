import Law.Common
import Law.Penal.Frames

/-!
# Lei 34/1987 (crimes of holders of political office) — arts. 5, 7–27, 27-A

## Articles formalized (text from `data/dre.sqlite3`, ctx `corpo`)
* art. 5 (vigor 2022-03-21): general-law crimes qualified as "crimes de responsabilidade" (art. 2)
  — limits aggravated by 1/4, unless the general-law aggravation is heavier.
* arts. 7, 8, 9 (vigor 1900-01-01): treason (10–15 y), attack on the Constitution (5–15 y; 2–8 y
  "se o efeito se não tiver seguido"), attack on the rule of law (2–8 y; 1–4 y).
* art. 10 n.ºs 1–4 (vigor 2015-04-27): non-violent coercion of constitutional organs and of their
  members (three tiers).
* arts. 11–15 (vigor 1900-01-01): prevaricação, denegação de justiça, refusal to execute a final
  judgment, violation of budget-execution rules (alíneas a)–d)), unlawful suspension of rights.
* arts. 16, 17, 18 (vigor 2022-03-21), 18-A (vigor 2011-03-02): undue advantage, passive and active
  corruption, urban-planning violations.
* art. 19 n.ºs 1–4 (vigor 2011-03-02): aggravation by value of the advantage (CP art. 202 a)/b),
  read from the DB: > 50 UC / > 200 UC) and for acting on behalf of another (CP art. 12).
* arts. 20, 21 (vigor 2015-04-27), 22 (vigor 1900-01-01), 23 (vigor 2022-03-21), 24, 25, 26
  (vigor 1900-01-01), 27 (vigor 2022-03-21): peculato (three forms), economic participation,
  use of public force, refusal of cooperation, abuse of powers, breach of secrecy.
* art. 27-A n.ºs 1–4 (vigor 1900-01-01): accessory ban on political office for 2–10 years; time
  deprived of liberty not counted; communication of the decision.

## Modelling choices
* Durations in days with the `Law.Penal.Frames` convention (1 month = 30, 1 year = 360). A frame
  "até X" has the CP art. 41 n.º 1 general minimum (`effLo`); a fine "até N dias" or "multa"
  without limits has the CP art. 47 n.º 1 general minimum (10 days), and art. 18-A's "ou multa"
  without any limit is given the art. 47 "regra" maximum (360 days).
* Each crime is a function of `Bool` facts returning `Option PFrame` (`none` = not punishable under
  that provision). Judgment elements ("flagrante desvio", "conscientemente", "socialmente
  adequadas", "valor apreciável", "motivo legítimo") are `Bool` inputs. Subsidiarity clauses ("se
  pena mais grave lhe não couber por força de outra disposição legal") are an input
  `otherHeavier`; when true the provision yields `none` (displaced).
* Aggravations by a fraction of the limits are kept exact by scaling all limits by 12
  (`PFrame.agg`: ×15 = +1/4, ×16 = +1/3, ×12 = none).
* Art. 5 "salvo se a medida da agravação prevista na lei geral for mais gravosa": the general-law
  aggravation is modelled as a uniform fraction `p/q` of the limits (the usual CP form, e.g.
  "agravados de um terço"); then "mais gravosa" is unambiguous (`4p > 5q`). A general-law
  aggravation given as a new frame (not a fraction) is not modelled.
* Art. 19: the text does not say whether n.º 4 stacks with n.ºs 1–2. Both readings are defined
  (`factor19Max`: heaviest applies; `factor19Stack144`: multiplicative) and `art19_readings_differ`
  gives the exact difference. Neither is chosen.
* Art. 27-A n.º 1 "crime punido com pena de prisão superior a 3 anos" is read in two ways: the
  concrete penalty imposed (`banConcrete`) or the abstract frame maximum (`banAbstract`).

## Theorems
* `art5_at_least_quarter`, `art5_over_cap41_iff`: art. 5 always raises the limits by ≥ 1/4; the
  aggravated maximum exceeds the absolute 25-year limit of CP art. 41 n.º 3 exactly for general-law
  frames with maximum > 20 years (resolved by art. 41 n.º 3 "Em caso algum" — a note, not a finding).
* `art8_9_no_effect_lighter`, `art10_member_lighter`: lighter frames for the non-consummated effect
  and for members (each tier).
* `art10_provedor_double`: note — the Provedor de Justiça appears both as an organ (n.º 2, 1–5 y)
  and, through n.º 4, as an organ whose "membro" is coerced (6 m–3 y). If the Provedor is coerced
  personally both apply with different frames. Whether the Provedor is a one-member organ is a fact
  outside this batch, so this is recorded only as a note.
* `art17_ordering`, `art18_3_eq_17`: gradation of corruption frames.
* `art19_mono`, `art19_readings_differ`.
* `ban_abstract_triggers`, `ban_abstract_dispensation_redundant`, **`ban_concrete_anomaly`**
  (see Findings: only under the concrete reading).

## Findings
* Art. 27-A n.º 1 (depends on the reading): «crime punido com pena de prisão superior a 3 anos, ou
  cuja pena seja dispensada se se tratar de crime de recebimento ou oferta indevidos de vantagem ou
  de corrupção». If «punido» means the penalty imposed, a holder whose penalty for corruption or
  undue advantage is dispensed (art. 19-A) is banned for 2 to 10 years, while one convicted of the
  same crime with e.g. 2 years of prison (the minimum of art. 17 n.º 2) is not
  (`ban_concrete_anomaly`). If it means the frame of the crime, the anomaly disappears: every frame
  of arts. 16–18 has a maximum above 3 years. The words on the dispensed penalty then add nothing
  (`ban_abstract_dispensation_redundant`), but they may just make clear that the ban does not need
  a penalty to be applied. No provision chooses; art. 66 n.º 1 of the Código Penal (DL 48/1995) has
  the same words for public officials.

## Notes / left out
* Art. 27 n.º 3 is "(Revogado.)". Art. 27-A n.º 2 (without prejudice to Lei 27/96 art. 13) has no
  computable content beyond "the ban is cumulative"; n.º 4 is encoded as the recipient list.
* Art. 17 n.º 1 "ainda que anteriores àquela solicitação ou aceitação": timing of the act is
  irrelevant, so no input for it.
* Pena dispensation itself (other articles of the law) is an input to art. 27-A.
-/

namespace Law.Acts.Lei_34_1987.P013

open Law Law.Penal.Frames

/-! ## Frames -/

/-- How prison and fine combine. -/
inductive Conj
  | prisonOnly   -- only prison
  | alt          -- "prisão … ou multa …"
  | cum          -- "prisão … e multa …"
  deriving DecidableEq, Repr

/-- A penalty frame: prison limits in days (`pMin = 0` = "até", CP art. 41 general minimum);
fine limits in days (`fMin = 0` = CP art. 47 general minimum; `fMax = 0` = no fine). -/
structure PFrame where
  pMin : Nat
  pMax : Nat
  fMin : Nat := 0
  fMax : Nat := 0
  conj : Conj := .prisonOnly
  deriving DecidableEq, Repr

/-- Effective fine minimum (CP art. 47 n.º 1 general minimum for "até"). -/
def effFLo (f : Nat) : Nat := if f = 0 then fineMin else f

/-- A concrete sentence (prison days, fine days) admissible in the frame. -/
def PFrame.admits (f : PFrame) (prison fine : Nat) : Prop :=
  let pOk := effLo f.pMin ≤ prison ∧ prison ≤ f.pMax
  let fOk := effFLo f.fMin ≤ fine ∧ fine ≤ f.fMax
  match f.conj with
  | .prisonOnly => pOk ∧ fine = 0
  | .alt => (pOk ∧ fine = 0) ∨ (prison = 0 ∧ fOk)
  | .cum => pOk ∧ fOk

/-- Limits ×12 after aggravation by factor `k/12` (12: none, 15: +1/4, 16: +1/3):
(prison min, prison max, fine min, fine max). -/
def PFrame.agg (f : PFrame) (k : Nat) : Nat × Nat × Nat × Nat :=
  (k * effLo f.pMin, k * f.pMax, if f.fMax = 0 then 0 else k * effFLo f.fMin, k * f.fMax)

/-- Maximum of an optional frame (0 if not punishable). -/
def maxOf (o : Option PFrame) : Nat := (o.map PFrame.pMax).getD 0
/-- Effective minimum of an optional frame (0 if not punishable). -/
def minOf (o : Option PFrame) : Nat := (o.map fun f => effLo f.pMin).getD 0

/-! ## Art. 5 — special aggravation of general-law crimes -/

/-- Source: Lei 34/1987 [corpo] art. 2 (vigor 1900-01-01) as used by art. 5: a general-law crime
is a "crime de responsabilidade" if the general law expressly refers to the exercise of office, or
it was committed "com flagrante desvio ou abuso da função ou com grave violação dos inerentes
deveres". -/
def qualifiedArt2 (expressReference flagrantAbuse : Bool) : Bool := expressReference || flagrantAbuse

/-- Source: Lei 34/1987 [corpo] art. 5 (vigor 2022-03-21). Art. 5 applies to a crime of the general
penal law committed by a holder of political office in the exercise of functions and qualified
under art. 2. -/
def art5Applies (generalLawCrime politicalHolder inOffice expressReference flagrantAbuse : Bool) :
    Bool :=
  generalLawCrime && politicalHolder && inOffice && qualifiedArt2 expressReference flagrantAbuse

/-- Source: Lei 34/1987 [corpo] art. 5 (vigor 2022-03-21). "agravada em um quarto nos seus limites
mínimo e máximo, salvo se a medida da agravação prevista na lei geral for mais gravosa": a limit
`lim` with a general-law aggravation of `p/q` (`p = q` if none) becomes `art5Limit lim p q / (4q)`. -/
def art5Limit (lim p q : Nat) : Nat := max (5 * q) (4 * p) * lim

/-- Source: Lei 34/1987 [corpo] art. 5 (vigor 2022-03-21). The general-law aggravation is applied
instead iff it is more severe than +1/4. -/
def art5UsesGeneral (p q : Nat) : Bool := decide (5 * q < 4 * p)

theorem art5_at_least_quarter (lim p q : Nat) : 5 * q * lim ≤ art5Limit lim p q := by
  unfold art5Limit; exact Nat.mul_le_mul_right _ (Nat.le_max_left _ _)

/-- Without a heavier general-law aggravation, the +1/4 aggravation pushes a maximum above the
absolute 25-year limit of CP art. 41 n.º 3 exactly when the maximum exceeds 20 years. -/
theorem art5_over_cap41_iff (hi : Nat) :
    4 * prisonMaxAbs < art5Limit hi 1 1 ↔ prisonMaxRegra < hi := by
  unfold art5Limit prisonMaxAbs prisonMaxRegra year
  rw [show max (5 * 1) (4 * 1) = 5 from rfl]; omega

/-! ## Arts. 7–9 -/

/-- Source: Lei 34/1987 [corpo] art. 7 (vigor 1900-01-01). Treason: flagrant deviation / abuse or
grave breach of duties, and an attempt to separate, hand over or subject national territory, or to
offend or endanger independence (violence not required) — prison 10 to 15 years. -/
def crime7 (politicalHolder flagrantAbuse attemptAgainstTerritoryOrIndependence : Bool) :
    Option PFrame :=
  if politicalHolder && flagrantAbuse && attemptAgainstTerritoryOrIndependence then
    some { pMin := 10 * year, pMax := 15 * year } else none

/-- Source: Lei 34/1987 [corpo] art. 8 (vigor 1900-01-01). Attack on the Constitution aiming to
alter or suspend it by violence or non-democratic means — 5 to 15 years, or 2 to 8 years "se o
efeito se não tiver seguido". -/
def crime8 (politicalHolder inOffice attack nonDemocraticMeans effectFollowed : Bool) :
    Option PFrame :=
  if politicalHolder && inOffice && attack && nonDemocraticMeans then
    some (if effectFollowed then { pMin := 5 * year, pMax := 15 * year }
          else { pMin := 2 * year, pMax := 8 * year })
  else none

/-- Source: Lei 34/1987 [corpo] art. 9 (vigor 1900-01-01). Attack on the rule of law (flagrant
abuse; attempt to destroy, alter or subvert it) — 2 to 8 years, or 1 to 4 years if the effect did
not follow. -/
def crime9 (politicalHolder flagrantAbuse attempt effectFollowed : Bool) : Option PFrame :=
  if politicalHolder && flagrantAbuse && attempt then
    some (if effectFollowed then { pMin := 2 * year, pMax := 8 * year }
          else { pMin := 1 * year, pMax := 4 * year })
  else none

theorem art8_9_no_effect_lighter :
    maxOf (crime8 true true true true false) < maxOf (crime8 true true true true true) ∧
    maxOf (crime9 true true true false) < maxOf (crime9 true true true true) ∧
    minOf (crime8 true true true true false) < minOf (crime8 true true true true true) ∧
    minOf (crime9 true true true false) < minOf (crime9 true true true true) := by
  decide

/-! ## Art. 10 — coercion of constitutional organs -/

/-- Targets of art. 10. -/
inductive Target10
  | sovereignOrRegionalOrgan | provedor | localOrgan
  | memberSovereignOrRegional | memberProvedor | memberLocal
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 10 n.ºs 1–4 (vigor 2015-04-27). Non-violent coercion
(n.º 1: 2–8 y, subsidiary; n.º 2 Provedor de Justiça: 1–5 y; n.º 3 local-authority organ:
3 months–2 years; n.º 4 a member of those organs: 1–5 y, 6 months–3 y, up to 1 y respectively).
`otherHeavier` is the n.º 1 subsidiarity clause. -/
def crime10 (politicalHolder nonViolentCoercion otherHeavier : Bool) (t : Target10) :
    Option PFrame :=
  if !(politicalHolder && nonViolentCoercion) then none else
  match t with
  | .sovereignOrRegionalOrgan =>
      if otherHeavier then none else some { pMin := 2 * year, pMax := 8 * year }
  | .provedor => some { pMin := 1 * year, pMax := 5 * year }
  | .localOrgan => some { pMin := 3 * month, pMax := 2 * year }
  | .memberSovereignOrRegional => some { pMin := 1 * year, pMax := 5 * year }
  | .memberProvedor => some { pMin := 6 * month, pMax := 3 * year }
  | .memberLocal => some { pMin := 0, pMax := 1 * year }

/-- In each tier, coercing a member is punished less than coercing the organ (both limits). -/
theorem art10_member_lighter :
    minOf (crime10 true true false .memberSovereignOrRegional) <
      minOf (crime10 true true false .sovereignOrRegionalOrgan) ∧
    maxOf (crime10 true true false .memberSovereignOrRegional) <
      maxOf (crime10 true true false .sovereignOrRegionalOrgan) ∧
    minOf (crime10 true true false .memberProvedor) < minOf (crime10 true true false .provedor) ∧
    maxOf (crime10 true true false .memberProvedor) < maxOf (crime10 true true false .provedor) ∧
    minOf (crime10 true true false .memberLocal) < minOf (crime10 true true false .localOrgan) ∧
    maxOf (crime10 true true false .memberLocal) < maxOf (crime10 true true false .localOrgan) := by
  decide

/-- Note: if the Provedor de Justiça (the person) is coerced, n.º 2 and n.º 4 (member of the organ
of n.º 2) give different frames. -/
theorem art10_provedor_double :
    crime10 true true false .provedor ≠ crime10 true true false .memberProvedor := by decide

/-! ## Arts. 11–15 -/

/-- Source: Lei 34/1987 [corpo] art. 11 (vigor 1900-01-01). Prevaricação: consciously conducting or
deciding a case against the law, intending to harm or benefit someone — 2 to 8 years. -/
def crime11 (politicalHolder inOffice consciouslyAgainstLaw intentHarmOrBenefit : Bool) :
    Option PFrame :=
  if politicalHolder && inOffice && consciouslyAgainstLaw && intentHarmOrBenefit then
    some { pMin := 2 * year, pMax := 8 * year } else none

/-- Source: Lei 34/1987 [corpo] art. 12 (vigor 1900-01-01). Denial of justice requested and within
competence — prison up to 18 months and fine up to 50 days (cumulative). -/
def crime12 (politicalHolder inOffice withinCompetence requested refused : Bool) : Option PFrame :=
  if politicalHolder && inOffice && withinCompetence && requested && refused then
    some { pMin := 0, pMax := 18 * month, fMax := 50, conj := .cum } else none

/-- Source: Lei 34/1987 [corpo] art. 13 (vigor 1900-01-01). Refusing compliance or execution, owed
by duty of office, of a final ("transitada em julgado") court decision — prison up to 1 year. -/
def crime13 (politicalHolder inOffice dutyOfOffice decisionFinal refused : Bool) : Option PFrame :=
  if politicalHolder && inOffice && dutyOfOffice && decisionFinal && refused then
    some { pMin := 0, pMax := 1 * year } else none

/-- The violations listed in art. 14 a)–d). -/
inductive Viol14
  | chargesNotPermitted        -- a) encargos não permitidos por lei
  | paymentWithoutVisa         -- b) pagamentos sem o visto do Tribunal de Contas exigido
  | forbiddenTreasuryOrChange  -- c) operações de tesouraria / alterações orçamentais proibidas
  | secretFunds                -- d) dotações ou fundos secretos violando universalidade/especificação
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 14 (vigor 1900-01-01). Holder charged by duty of office with
budget-execution rules who consciously violates them by one of a)–d) — prison up to 1 year. -/
def crime14 (politicalHolder dutyBudgetExecution conscious : Bool) (v : Option Viol14) :
    Option PFrame :=
  if politicalHolder && dutyBudgetExecution && conscious && v.isSome then
    some { pMin := 0, pMax := 1 * year } else none

/-- Source: Lei 34/1987 [corpo] art. 15 (vigor 1900-01-01). Unlawful suspension or restriction of
rights, freedoms and guarantees (flagrant deviation or grave breach) — 2 to 8 years, subsidiary. -/
def crime15 (politicalHolder flagrantAbuse unlawfulSuspensionOrRestriction otherHeavier : Bool) :
    Option PFrame :=
  if politicalHolder && flagrantAbuse && unlawfulSuspensionOrRestriction && !otherHeavier then
    some { pMin := 2 * year, pMax := 8 * year } else none

/-! ## Arts. 16–18-A — undue advantage, corruption, urban planning -/

/-- Source: Lei 34/1987 [corpo] art. 16 n.ºs 1–4 (vigor 2022-03-21). Who acts and in which role:
n.º 1 holder solicits/accepts (1–5 y); n.º 2 anyone gives/promises to a holder (up to 5 y or fine up
to 600 days); n.º 3 holder gives/promises to another holder, high public office holder or official
(n.º 2 penalties); n.º 4 socially adequate conduct excluded. -/
inductive Role16 | holderReceives | anyoneGivesToHolder | holderGivesToOfficial
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 16 n.ºs 1–4 (vigor 2022-03-21). -/
def crime16 (r : Role16) (inOrBecauseOfOffice undue sociallyAdequate : Bool) : Option PFrame :=
  if !(inOrBecauseOfOffice && undue) || sociallyAdequate then none else
  match r with
  | .holderReceives => some { pMin := 1 * year, pMax := 5 * year }
  | .anyoneGivesToHolder | .holderGivesToOfficial =>
      some { pMin := 0, pMax := 5 * year, fMax := 600, conj := .alt }

/-- Source: Lei 34/1987 [corpo] art. 17 n.ºs 1–2 (vigor 2022-03-21). Passive corruption: for an act
or omission contrary to the duties of office (even if earlier) — 2 to 8 years; not contrary and
the advantage undue — 2 to 5 years. -/
def crime17 (inOrBecauseOfOffice advantageSolicitedOrAccepted contraryToDuties undue : Bool) :
    Option PFrame :=
  if !(inOrBecauseOfOffice && advantageSolicitedOrAccepted) then none
  else if contraryToDuties then some { pMin := 2 * year, pMax := 8 * year }
  else if undue then some { pMin := 2 * year, pMax := 5 * year }
  else none

/-- Source: Lei 34/1987 [corpo] art. 18 n.ºs 1–3 (vigor 2022-03-21). Active corruption: anyone
giving/promising for the end of art. 17 n.º 1 — 2 to 5 years; of art. 17 n.º 2 — up to 5 years;
n.º 3 a holder giving to an official / high public office holder / another holder for the ends of
art. 17 — the art. 17 penalties. -/
def crime18 (giverIsHolderToOfficial contraryToDuties undue : Bool) : Option PFrame :=
  if giverIsHolderToOfficial then crime17 true true contraryToDuties undue
  else if contraryToDuties then some { pMin := 2 * year, pMax := 5 * year }
  else if undue then some { pMin := 0, pMax := 5 * year }
  else none

/-- Source: Lei 34/1987 [corpo] art. 18-A n.ºs 1–2 (vigor 2011-03-02). Favourable information or
decision, or false information, aware of breaching urban-planning rules — up to 3 years or fine;
on public road, REN, RAN, public domain or specially protected land — 1 to 5 years or fine
(fine limits unstated: CP art. 47 general 10–360 days). -/
def crime18A (favourableOrFalseInfo awareOfNonconformity protectedLand : Bool) : Option PFrame :=
  if !(favourableOrFalseInfo && awareOfNonconformity) then none
  else if protectedLand then some { pMin := 1 * year, pMax := 5 * year, fMax := fineMax, conj := .alt }
  else some { pMin := 0, pMax := 3 * year, fMax := fineMax, conj := .alt }

/-- Corruption for an act contrary to duties is punished more than for a lawful act, which is not
below plain receipt of an undue advantage (art. 16 n.º 1). -/
theorem art17_ordering :
    maxOf (crime16 .holderReceives true true false) ≤
      maxOf (crime17 true true false true) ∧
    maxOf (crime17 true true false true) < maxOf (crime17 true true true true) ∧
    minOf (crime16 .holderReceives true true false) <
      minOf (crime17 true true false true) := by decide

/-- Art. 18 n.º 3: a corrupting holder gets the passive-corruption frame, heavier than a private
corrupter's (art. 18 n.º 1 maximum 5 y vs 8 y). -/
theorem art18_3_eq_17 (c u : Bool) :
    crime18 true c u = crime17 true true c u ∧
    maxOf (crime18 false true u) < maxOf (crime18 true true u) := by
  cases c <;> cases u <;> decide

/-! ## Art. 19 — aggravation -/

/-- Value of the advantage under CP art. 202 a)–b). -/
inductive Value19 | ordinary | high | veryHigh
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 202 a)–b) (vigor 1900-01-01), applied by Lei 34/1987 [corpo]
art. 19 n.º 3 (vigor 2011-03-02): "valor elevado" exceeds 50 UC, "consideravelmente elevado" exceeds
200 UC at the time of the facts (`uc` in cents is a parameter). -/
def value19 (v uc : Nat) : Value19 :=
  if 200 * uc < v then .veryHigh else if 50 * uc < v then .high else .ordinary

/-- Source: Lei 34/1987 [corpo] art. 19 n.ºs 1, 2, 4 (vigor 2011-03-02). Factor ×12 of each
aggravation: +1/4 for high value, +1/3 for very high value, +1/3 for acting under CP art. 12. -/
def valueFactor (c : Value19) : Nat :=
  match c with | .ordinary => 12 | .high => 15 | .veryHigh => 16

/-- Source: Lei 34/1987 [corpo] art. 19 n.º 4 (vigor 2011-03-02). -/
def art12Factor (onBehalfOfOther : Bool) : Nat := if onBehalfOfOther then 16 else 12

/-- Reading M (no stacking): the heaviest applicable aggravation, ×12. -/
def factor19Max (c : Value19) (b : Bool) : Nat := max (valueFactor c) (art12Factor b)

/-- Reading S (stacking): both aggravations multiply, ×144. -/
def factor19Stack144 (c : Value19) (b : Bool) : Nat := valueFactor c * art12Factor b

/-- Source: Lei 34/1987 [corpo] art. 19 n.ºs 1–4 (vigor 2011-03-02). Aggravated frame (limits ×12,
reading M) of a crime of arts. 16–18 for an advantage of value `v`. -/
def aggravated19 (f : PFrame) (v uc : Nat) (onBehalf : Bool) : Nat × Nat × Nat × Nat :=
  f.agg (factor19Max (value19 v uc) onBehalf)

theorem art19_mono (v w uc : Nat) (b : Bool) (h : v ≤ w) :
    factor19Max (value19 v uc) b ≤ factor19Max (value19 w uc) b := by
  unfold factor19Max value19
  by_cases h1 : 200 * uc < v
  · have h2 : 200 * uc < w := by omega
    simp [h1, h2]
  · by_cases h3 : 50 * uc < v
    · have h4 : 50 * uc < w := by omega
      simp only [h1, h3, h4, if_false, if_true]
      split <;> cases b <;> decide
    · simp only [h1, h3, if_false]
      (repeat' split) <;> cases b <;> decide

/-- The readings differ exactly when n.º 4 applies together with a value aggravation. -/
theorem art19_readings_differ (c : Value19) (b : Bool) :
    12 * factor19Max c b ≠ factor19Stack144 c b ↔ (b = true ∧ c ≠ .ordinary) := by
  cases c <;> cases b <;> decide

/-! ## Arts. 20–27 -/

/-- Source: Lei 34/1987 [corpo] art. 20 n.ºs 1–2 (vigor 2015-04-27). Peculato: appropriation —
3 to 8 years and fine up to 150 days (subsidiary); lending, pledging or encumbering, aware of
(possible) harm — 1 to 4 years and fine up to 80 days. -/
def crime20 (inOffice entrustedOrAccessible appropriated encumberedAwareOfHarm otherHeavier : Bool) :
    Option PFrame :=
  if !(inOffice && entrustedOrAccessible) then none
  else if appropriated then
    (if otherHeavier then none else
      some { pMin := 3 * year, pMax := 8 * year, fMax := 150, conj := .cum })
  else if encumberedAwareOfHarm then
    some { pMin := 1 * year, pMax := 4 * year, fMax := 80, conj := .cum }
  else none

/-- Source: Lei 34/1987 [corpo] art. 21 n.ºs 1–2 (vigor 2015-04-27). Peculato de uso: use for other
ends of immovables, vehicles or movables "de valor apreciável" accessible by office, or diverting
public money to a different public use — up to 2 years or fine up to 240 days. -/
def crime21 (useOfThingOfAppreciableValue diversionOfPublicMoney : Bool) : Option PFrame :=
  if useOfThingOfAppreciableValue || diversionOfPublicMoney then
    some { pMin := 0, pMax := 2 * year, fMax := 240, conj := .alt } else none

/-- Source: Lei 34/1987 [corpo] art. 22 (vigor 1900-01-01). Peculato por erro de outrem: receiving
undue or excessive fees, taking advantage of another's error — up to 3 years or fine up to 150 days. -/
def crime22 (inOffice othersError undueOrExcessive : Bool) : Option PFrame :=
  if inOffice && othersError && undueOrExcessive then
    some { pMin := 0, pMax := 3 * year, fMax := 150, conj := .alt } else none

/-- Forms of art. 23. -/
inductive Form23
  | harmInBusiness        -- n.º 1
  | civilActAdvantage     -- n.º 2 (even without harm)
  | collectionAdvantage   -- n.º 3 (even without loss to the Fazenda Pública)
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 23 n.ºs 1–3 (vigor 2022-03-21). Economic participation in
business: n.º 1 (intent of illicit participation, harm) — up to 5 years; n.ºs 2–3 — up to 6 months
or fine up to 150 days. -/
def crime23 (f : Form23) : PFrame :=
  match f with
  | .harmInBusiness => { pMin := 0, pMax := 5 * year }
  | .civilActAdvantage | .collectionAdvantage =>
      { pMin := 0, pMax := 6 * month, fMax := 150, conj := .alt }

/-- Source: Lei 34/1987 [corpo] art. 24 (vigor 1900-01-01). Competent holder requisitioning public
force to prevent execution of a law, court mandate or lawful order — up to 3 years and fine 20 to
50 days. -/
def crime24 (competent requisitioned toPreventExecution : Bool) : Option PFrame :=
  if competent && requisitioned && toPreventExecution then
    some { pMin := 0, pMax := 3 * year, fMin := 20, fMax := 50, conj := .cum } else none

/-- Source: Lei 34/1987 [corpo] art. 25 (vigor 1900-01-01). Refusing, or failing without legitimate
reason, legally requisitioned cooperation possible by reason of office — 3 months to 1 year or
fine 50 to 100 days. -/
def crime25 (legalRequisition possible refused failed legitimateReason : Bool) : Option PFrame :=
  if legalRequisition && possible && (refused || (failed && !legitimateReason)) then
    some { pMin := 3 * month, pMax := 1 * year, fMin := 50, fMax := 100, conj := .alt } else none

/-- Source: Lei 34/1987 [corpo] art. 26 n.ºs 1–2 (vigor 1900-01-01). Abuse of powers with intent of
illegitimate benefit or harm, or fraudulent concessions / contracts — 6 months to 3 years or fine
50 to 100 days, subsidiary. -/
def crime26 (abuseWithIntent fraudulentConcessionOrContract otherHeavier : Bool) : Option PFrame :=
  if (abuseWithIntent || fraudulentConcessionOrContract) && !otherHeavier then
    some { pMin := 6 * month, pMax := 3 * year, fMin := 50, fMax := 100, conj := .alt } else none

/-- Source: Lei 34/1987 [corpo] art. 27 n.ºs 1–2 (vigor 2022-03-21). Unauthorised disclosure of a
secret learned in office, with intent of benefit or harm — up to 3 years or fine 100 to 200 days,
also after leaving office (`stillInOffice` is irrelevant). -/
def crime27 (authorised secretFromOffice intentBenefitOrHarm _stillInOffice : Bool) : Option PFrame :=
  if !authorised && secretFromOffice && intentBenefitOrHarm then
    some { pMin := 0, pMax := 3 * year, fMin := 100, fMax := 200, conj := .alt } else none

/-! ## Art. 27-A — ban on political office -/

/-- Crime kind relevant to the dispensation clause of art. 27-A n.º 1. -/
inductive Kind27A | undueAdvantageOrCorruption | other
  deriving DecidableEq, Repr

/-- The qualifying circumstances a)–c) of art. 27-A n.º 1. -/
def circ27A (flagrantAbuse indignity lossOfConfidence : Bool) : Bool :=
  flagrantAbuse || indignity || lossOfConfidence

/-- Source: Lei 34/1987 [corpo] art. 27-A n.º 1 (vigor 1900-01-01), concrete reading: the prison
*imposed* exceeds 3 years, or the penalty was dispensed for undue advantage / corruption; and one
of a)–c). -/
def banConcrete (inOrBecauseOfOffice : Bool) (k : Kind27A) (imposedPrison : Nat) (dispensed : Bool)
    (a b c : Bool) : Bool :=
  inOrBecauseOfOffice && circ27A a b c &&
    (decide (3 * year < imposedPrison) || (dispensed && k == .undueAdvantageOrCorruption))

/-- Source: Lei 34/1987 [corpo] art. 27-A n.º 1 (vigor 1900-01-01), abstract reading: the frame
maximum exceeds 3 years (or dispensation as above). -/
def banAbstract (inOrBecauseOfOffice : Bool) (k : Kind27A) (frameMax : Nat) (dispensed : Bool)
    (a b c : Bool) : Bool :=
  inOrBecauseOfOffice && circ27A a b c &&
    (decide (3 * year < frameMax) || (dispensed && k == .undueAdvantageOrCorruption))

/-- Source: Lei 34/1987 [corpo] art. 27-A n.º 1 (vigor 1900-01-01). Ban period 2 to 10 years. -/
def banPeriodOk (p : Nat) : Prop := 2 * year ≤ p ∧ p ≤ 10 * year

/-- Source: Lei 34/1987 [corpo] art. 27-A n.º 3 (vigor 1900-01-01). Time deprived of liberty
(coercive measure, penalty or security measure) does not count: the ban ends `p + deprived` days
after it starts. -/
def banEnd (start : Date) (p deprived : Nat) : Date := start.addDays (p + deprived)

/-- Recipients of the communication of art. 27-A n.º 4. -/
inductive Recipient | tribunalConstitucional | cne | nominatingBody
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 27-A n.º 4 (vigor 1900-01-01). The court communicates the
decision to the Tribunal Constitucional and to the CNE (elected holder) or to the nominating body. -/
def recipients27A (elected : Bool) : List Recipient :=
  if elected then [.tribunalConstitucional, .cne] else [.tribunalConstitucional, .nominatingBody]

/-- Under the abstract reading every frame of arts. 16–18 triggers the ban (maximum > 3 y), while
art. 18-A n.º 1, 13, 14 and 21 (maximum ≤ 3 y) never do. -/
theorem ban_abstract_triggers :
    (∀ r : Role16, ∀ f, crime16 r true true false = some f → 3 * year < f.pMax) ∧
    (∀ c u : Bool, ∀ f, crime17 true true c u = some f → 3 * year < f.pMax) ∧
    (∀ g c u : Bool, ∀ f, crime18 g c u = some f → 3 * year < f.pMax) ∧
    (∀ f, crime18A true true false = some f → ¬ 3 * year < f.pMax) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r f h; cases r <;> simp [crime16] at h <;> subst h <;> decide
  · intro c u f h; cases c <;> cases u <;> simp [crime17] at h <;> subst h <;> decide
  · intro g c u f h; cases g <;> cases c <;> cases u <;> simp [crime18, crime17] at h <;>
      subst h <;> decide
  · intro f h; simp [crime18A] at h; subst h; decide

/-- Under the abstract reading the dispensation clause is redundant for every frame with
maximum > 3 years (which, by `ban_abstract_triggers`, covers all of arts. 16–18). -/
theorem ban_abstract_dispensation_redundant (o : Bool) (m : Nat) (d a b c : Bool)
    (h : 3 * year < m) :
    banAbstract o .undueAdvantageOrCorruption m d a b c =
      banAbstract o .undueAdvantageOrCorruption m false a b c := by
  unfold banAbstract; simp [h]

/-- **Finding, only under the concrete reading** (under the abstract one both are banned). A holder
convicted of passive corruption for a lawful act (art. 17 n.º 2) at the frame minimum of 2 years is
not banned, while a holder whose penalty for the same crime is dispensed is banned (same
circumstances a)). -/
theorem ban_concrete_anomaly :
    (∃ f, crime17 true true false true = some f ∧ f.admits (2 * year) 0) ∧
    banConcrete true .undueAdvantageOrCorruption (2 * year) false true false false = false ∧
    banConcrete true .undueAdvantageOrCorruption 0 true true false false = true := by
  refine ⟨⟨{ pMin := 2 * year, pMax := 5 * year }, rfl, ?_⟩, by decide, by decide⟩
  simp [PFrame.admits, effLo, year]

/-- Art. 27-A n.º 3: each day deprived of liberty postpones the end of the ban by one day. -/
theorem banEnd_shift (s : Date) (p d : Nat) : banEnd s p (d + 1) = s.addDays (p + d + 1) := by
  unfold banEnd; rw [Nat.add_assoc]

end Law.Acts.Lei_34_1987.P013
