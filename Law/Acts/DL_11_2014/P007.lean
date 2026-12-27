import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 11/2014 (Lei Orgânica do Ministério da Economia), batch 007

## Articles formalized
* 14.º n.º 2 b): the IAPMEI investment-project competence test (national origin, value below 25 M EUR, excluding
  projects promoted by a company with consolidated annual turnover above 75 M EUR or by a non-business entity with
  an annual budget above 40 M EUR). n.º 3: composition of the conselho diretivo (president + two vogais, optional
  non-executive, non-remunerated vogal for cross-representation with AICEP).
* 34.º n.º 1: the 60-day period for the merger of the Comissão de Planeamento de Emergência das Comunicações into
  ICP-ANACOM, counted from the entry into force of the decree-law.
* 36.º: the 60-day period for approving the organic diplomas of art. 31.º (n.º 1) and the transitional rule that
  services keep their previous rules until those diplomas enter into force (n.º 2).

## Modelling choices and readings
* Money in cents (`Cents`). "inferior a 25 milhões" is strict (< 25 M); "superior a 75 / 40 milhões" is strict
  (> 75 M / > 40 M), so a promoter at exactly 75 M (or 40 M) is not excluded.
* Whether the project is "de origem nacional" and whether the promoter is a company or a non-business entity are
  inputs. The exception wording ("de iniciativa de uma empresa ... ou de uma entidade não empresarial") is applied
  to the promoter's own figure (turnover for companies, budget for non-business entities).
* Entry into force: art. 38.º ("dia seguinte ao da sua publicação"); publication date 2014-01-22 is the DR date in
  the DB header of the act. Periods "a contar da data da entrada em vigor": start day excluded (CC 279 b) style),
  so the last day is entry + 60 days, passed from a Sunday or holiday of the national calendar (CC
  279 e)). Here it is Monday 24 March 2014 and does not move.
* Art. 14 n.º 3: the optional vogal is a `Bool` (whether it is appointed); "não executivo e não remunerado" is
  recorded as fields that must hold when it exists.

## Findings
none.

## Notes (not findings)
* Art. 11 n.º 2 (DB text, vigor 2014-05-21) has two alíneas labelled "c)"; a drafting slip with no effect.
* Art. 14 n.º 2 h) is "(Revogada)" and art. 14 n.º 2 i) refers back to the scope of b); no separate rule.

## Left out
* Art. 34 n.º 2 (DGAE follow-up of defence offset contracts), a competence rule.
* Arts. 9, 10, 11, 12, 13 (missions/attributions and directorate composition), triaged as
  organisational.
-/

namespace Law.Acts.DL_11_2014.P007

open Law
open Law.Prazos (passaFim)

/-! ## Art. 14 n.º 2 b): IAPMEI investment-project competence -/

/-- Source: DL 11/2014 [decreto] art. 14 n.º 2 b) (vigor 2014-05-21). Project value ceiling: 25 M EUR in cents. -/
def projectCeiling : Cents := 2500000000

/-- Source: DL 11/2014 [decreto] art. 14 n.º 2 b) (vigor 2014-05-21). Company consolidated turnover limit: 75 M EUR. -/
def companyTurnoverLimit : Cents := 7500000000

/-- Source: DL 11/2014 [decreto] art. 14 n.º 2 b) (vigor 2014-05-21). Non-business entity budget limit: 40 M EUR. -/
def entityBudgetLimit : Cents := 4000000000

/-- Promoter of an investment project: a company (with consolidated annual turnover) or a non-business entity
(with annual budget). -/
inductive Promoter where
  | company (consolidatedTurnover : Cents)
  | nonBusiness (annualBudget : Cents)
  deriving Repr

structure Project where
  nationalOrigin : Bool
  value : Cents
  promoter : Promoter
  deriving Repr

/-- Source: DL 11/2014 [decreto] art. 14 n.º 2 b) (vigor 2014-05-21). Promoter-based exception: company turnover
above 75 M EUR or non-business budget above 40 M EUR. -/
def promoterExcluded : Promoter → Bool
  | .company t => decide (t > companyTurnoverLimit)
  | .nonBusiness b => decide (b > entityBudgetLimit)

/-- Source: DL 11/2014 [decreto] art. 14 n.º 2 b) (vigor 2014-05-21). IAPMEI competence: national origin,
value < 25 M EUR, and promoter not excluded (whatever the legal nature of the investor). -/
def iapmeiCompetent (p : Project) : Bool :=
  p.nationalOrigin && decide (p.value < projectCeiling) && !promoterExcluded p.promoter

/-- A project of exactly 25 M EUR is outside IAPMEI's scope ("inferior a"). -/
theorem exactly_ceiling_not_covered (o : Promoter) :
    iapmeiCompetent ⟨true, projectCeiling, o⟩ = false := by
  simp [iapmeiCompetent]

/-- Boundary of the exception: a company at exactly 75 M EUR turnover is not excluded; one cent more is. -/
theorem company_turnover_boundary :
    promoterExcluded (.company companyTurnoverLimit) = false ∧
    promoterExcluded (.company (companyTurnoverLimit + 1)) = true := by
  decide

/-- The exception thresholds differ by promoter type: a promoter with 50 M EUR is excluded if it is a
non-business entity but not if it is a company. -/
theorem threshold_depends_on_type :
    promoterExcluded (.company 5000000000) = false ∧
    promoterExcluded (.nonBusiness 5000000000) = true := by
  decide

/-- Monotone in project value: lowering the value never removes competence. -/
theorem competence_antitone_in_value (o : Bool) (pr : Promoter) (v w : Cents) (h : w ≤ v)
    (hc : iapmeiCompetent ⟨o, v, pr⟩ = true) : iapmeiCompetent ⟨o, w, pr⟩ = true := by
  simp only [iapmeiCompetent, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at *
  refine ⟨⟨hc.1.1, ?_⟩, hc.2⟩
  have := hc.1.2
  unfold Cents at *
  omega

/-! ## Art. 14 n.º 3: conselho diretivo -/

structure Board where
  president : Nat
  executiveVogais : Nat
  extraVogal : Bool
  extraNonExecutive : Bool
  extraUnpaid : Bool
  deriving Repr

/-- Source: DL 11/2014 [decreto] art. 14 n.º 3 (vigor 2014-05-21). Valid composition: one president, two vogais,
optionally one non-executive and non-remunerated vogal. -/
def validBoard (b : Board) : Bool :=
  b.president == 1 && b.executiveVogais == 2 &&
    (!b.extraVogal || (b.extraNonExecutive && b.extraUnpaid))

def boardSize (b : Board) : Nat := b.president + b.executiveVogais + (if b.extraVogal then 1 else 0)

/-- A valid board has 3 or 4 members. -/
theorem valid_board_size (b : Board) (h : validBoard b = true) : boardSize b = 3 ∨ boardSize b = 4 := by
  obtain ⟨p, e, x, n, u⟩ := b
  simp only [validBoard, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨hp, he⟩, _⟩ := h
  subst hp; subst he
  cases x <;> simp [boardSize]

/-! ## Entry into force and the 60-day periods (arts. 34, 36) -/

/-- Source: DL 11/2014 [decreto] art. 38 (vigor 1900-01-01). Entry into force on the day after publication;
publication 2014-01-22 (DR n.º 15/2014, DB header). -/
def publication : Date := ⟨2014, 1, 22⟩

/-- Source: DL 11/2014 [decreto] art. 38 (vigor 1900-01-01). Entry into force: day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DL 11/2014 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Merger of the CPEC into ICP-ANACOM within 60
days from entry into force. -/
def mergerPeriodDays : Nat := 60

/-- Source: DL 11/2014 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Last day for the CPEC merger (start day
excluded). -/
def mergerDeadline : Date := passaFim (entryIntoForce.addDays mergerPeriodDays)

/-- Source: DL 11/2014 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Whether a merger completed on `d` is timely. -/
def mergerTimely (d : Date) : Bool := decide (d.toDays ≤ mergerDeadline.toDays)

/-- Source: DL 11/2014 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Organic diplomas of art. 31 approved within 60
days after entry into force. -/
def organicPeriodDays : Nat := 60

/-- Source: DL 11/2014 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Last day for approving the organic diplomas. -/
def organicDeadline : Date := passaFim (entryIntoForce.addDays organicPeriodDays)

/-- Source: DL 11/2014 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Whether approval on `d` is timely. -/
def organicTimely (d : Date) : Bool := decide (d.toDays ≤ organicDeadline.toDays)

/-- Which normative regime governs a service of the ministry. -/
inductive Regime where
  | previousRules
  | newOrganicDiploma
  deriving DecidableEq, Repr

/-- Source: DL 11/2014 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Until the organic diploma enters into force the
service keeps its previous rules; the 60-day deadline of n.º 1 does not end the transitional regime. -/
def applicableRegime (diplomaInForce : Option Date) (today : Date) : Regime :=
  match diplomaInForce with
  | some d => if d.toDays ≤ today.toDays then .newOrganicDiploma else .previousRules
  | none => .previousRules

/-- Both 60-day periods end on 2014-03-24. -/
theorem deadlines_2014_03_24 : mergerDeadline = ⟨2014, 3, 24⟩ ∧ organicDeadline = ⟨2014, 3, 24⟩ := by
  decide +kernel

/-- The 60th day is a Monday, so passing the end moves nothing. -/
example : mergerDeadline = entryIntoForce.addDays mergerPeriodDays ∧
    mergerDeadline.weekday = 0 := by
  decide +kernel

/-- Missing the art. 36 n.º 1 deadline has no effect on the applicable regime: without a diploma in force, the
previous rules apply on any date, however late. -/
theorem missed_deadline_keeps_old_rules (today : Date) :
    applicableRegime none today = .previousRules := rfl

end Law.Acts.DL_11_2014.P007
