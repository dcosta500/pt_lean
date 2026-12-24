import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 115/2009 (Código da Execução das Penas e Medidas Privativas da Liberdade), batch 018

## Articles formalized
* anexo art. 231 (after the evidence is produced, the Ministério Público gives its opinion within five days).
* anexo art. 242 (compulsory appeal by the Ministério Público: grounds, who may prompt it, 30-day deadline,
  suspension of the ordinary appeal and of pending appeals, suspensive effect on the decision).

## Modelling choices and readings
* Days are calendar days (`Date.addDays`), except in art. 242 n.º 4.
* Art. 242 n.º 4: the appeal is a procedural act, so the 30 days follow the Código de Processo Civil
  (art. 152 n.º 2), and an end on a day on which the courts are closed passes (`cpcEnd`). The
  judicial holidays suspend them, except in the processes that run during them (art. 151): whether
  the process is one of these is an input. The other reading: the exception does not reach the
  appeal from a decision that is already final.
* Art. 231: the five days run from the moment the process is sent to the Ministério Público ("com vista"); that
  date is an input.
* Art. 242 n.º 1 b): the three conditions of the opposition (same legislation, identical question of law, court of
  the same kind) and the fact that the decision was given in a "processo especial de impugnação" are `Bool` inputs.
  Whether the decision runs against case law fixed by the Supremo Tribunal de Justiça (a)) is an input.
* Art. 242 n.ºs 2 and 3: a request by the losing party or a communication by the prison / social reintegration
  services is not a condition of the appeal; the duty in n.º 1 does not depend on them (`compulsory_without_request`).
* Art. 242 n.º 6: whether the ordinary appeal to the Relação would have suspensive effect "em concreto" is an
  input (`relacaoAppealSuspensive`); it is decided by other provisions, not imported here.
* Art. 242 n.º 5 applies only to a decision "ainda não transitada em julgado"; n.º 6 is read as confined to that
  case ("Na hipótese prevista no número anterior"), so an appeal from a final decision never suspends it.

## Notes
* Art. 242 n.º 1 ends its list at b) with a semicolon; no further paragraph follows in the DB text. Read as a
  two-item list (drafting/DB artefact, changes nothing).

## Findings
None.

## Left out
Nothing in arts. 231 and 242.
-/

namespace Law.Acts.Lei_115_2009.P018

open Law

/-! ## Art. 231 -/

/-- Source: Lei 115/2009 [anexo] art. 231 (vigor 1900-01-01). Last day for the Ministério Público's opinion:
five days after the process is sent to it once the evidence has been produced. -/
def art231OpinionDeadline (vistaDate : Date) : Date := vistaDate.addDays 5

/-! ## Art. 242 -/

/-- Facts about the decision relevant to art. 242. -/
structure Decision where
  /-- n.º 1 a): given against case law fixed by the Supremo Tribunal de Justiça. -/
  againstFixedCaseLaw : Bool
  /-- n.º 1 b): given in a "processo especial de impugnação". -/
  inSpecialImpugnacao : Bool
  /-- n.º 1 b): another decision exists, under the same legislation ... -/
  sameLegislation : Bool
  /-- ... on an identical question of law ... -/
  identicalQuestionOfLaw : Bool
  /-- ... given by a court of the same kind ... -/
  courtOfSameKind : Bool
  /-- ... and in opposition to this one. -/
  inOpposition : Bool
  /-- n.º 5: already res judicata. -/
  final : Bool
  /-- n.º 6: suspensive effect legally attributed, in concreto, to an appeal to the Relação. -/
  relacaoAppealSuspensive : Bool
  deriving Repr

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 1 b) (vigor 1900-01-01). Opposition of decisions in a special
impugnação process: same legislation, identical question of law, court of the same kind. -/
def art242Opposition (d : Decision) : Bool :=
  d.inSpecialImpugnacao && d.sameLegislation && d.identicalQuestionOfLaw && d.courtOfSameKind && d.inOpposition

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 1 (vigor 1900-01-01). The Ministério Público must appeal
(a) decisions against fixed STJ case law, (b) decisions in opposition under n.º 1 b). -/
def art242Compulsory (d : Decision) : Bool :=
  d.againstFixedCaseLaw || art242Opposition d

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 1 (vigor 1900-01-01). "sendo o recurso sempre admissível": the
compulsory appeal is admissible whenever the duty arises, with no further admissibility condition. -/
def art242Admissible (d : Decision) : Bool := art242Compulsory d

/-- Who may prompt the Ministério Público under art. 242 n.ºs 2 and 3. -/
inductive Prompter where
  | losingParty          -- n.º 2: "o sujeito contra o qual foi proferida a decisão recorrida" (requerimento)
  | prisonServices       -- n.º 3: serviços prisionais (comunicação)
  | reinsertionServices  -- n.º 3: serviços de reinserção social (comunicação)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 242 n.ºs 2 e 3 (vigor 1900-01-01). The losing party may request the appeal
(on any ground of n.º 1); the prison and reinsertion services must communicate an opposition of decisions
(n.º 1 b)) as soon as they learn of it. -/
def art242MayPrompt (p : Prompter) (d : Decision) : Bool :=
  match p with
  | .losingParty => art242Compulsory d
  | .prisonServices | .reinsertionServices => art242Opposition d
  | .other => false

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 4, art. 151 n.ºs 1 e 2 (vigor 1900-01-01). Last day to
lodge the appeal: 30 days after the decision is delivered; lodged by the Ministério Público at the
court that gave it. `correEmFerias`: the process runs during the judicial holidays. -/
def art242AppealDeadline (correEmFerias : Bool) (decisionDate : Date) : Date :=
  Date.ofDays (Prazos.cpcEnd Prazos.calendario correEmFerias decisionDate.toDays 30)

/-- Eight of the 30 days run until 15 July 2025, and the other 22 from 1 September. -/
example : art242AppealDeadline false ⟨2025, 7, 7⟩ = ⟨2025, 9, 22⟩ := by decide +kernel

/-- In a process of liberdade condicional the 30 days are not suspended. -/
example : art242AppealDeadline true ⟨2025, 7, 7⟩ = ⟨2025, 8, 6⟩ := by decide +kernel

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 4 (vigor 1900-01-01). Appeal lodged in time (day keys compared). -/
def art242InTime (correEmFerias : Bool) (decisionDate lodged : Date) : Bool :=
  lodged.toDays ≤ (art242AppealDeadline correEmFerias decisionDate).toDays

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 5 a) e b) (vigor 1900-01-01). An appeal from a decision not yet
final suspends, until it is judged, the deadline for appeal to the Relação and the subsequent steps of an appeal
already pending on the disputed question of law. -/
def art242SuspendsOrdinaryAppeal (d : Decision) : Bool :=
  art242Compulsory d && !d.final

/-- Source: Lei 115/2009 [anexo] art. 242 n.º 6 (vigor 1900-01-01). In the case of n.º 5 the appeal suspends the
decision only if an appeal to the Relação would, in concreto, have that effect. -/
def art242SuspendsDecision (d : Decision) : Bool :=
  art242SuspendsOrdinaryAppeal d && d.relacaoAppealSuspensive

/-! ## Theorems -/

/-- The duty to appeal does not depend on a request or communication (n.ºs 2 and 3 are only ways of
prompting it): a decision against fixed case law is always to be appealed. -/
theorem compulsory_without_request (d : Decision) (h : d.againstFixedCaseLaw = true) :
    art242Compulsory d = true := by
  simp [art242Compulsory, h]

/-- Ground b) needs all five elements; an opposition outside a special impugnação process is not covered
(unless ground a) applies). -/
theorem opposition_outside_impugnacao_not_compulsory (d : Decision)
    (ha : d.againstFixedCaseLaw = false) (hi : d.inSpecialImpugnacao = false) :
    art242Compulsory d = false := by
  simp [art242Compulsory, art242Opposition, ha, hi]

/-- An appeal from a final decision never suspends it nor the ordinary appeal (n.ºs 5 and 6). -/
theorem final_never_suspended (d : Decision) (h : d.final = true) :
    art242SuspendsOrdinaryAppeal d = false ∧ art242SuspendsDecision d = false := by
  simp [art242SuspendsOrdinaryAppeal, art242SuspendsDecision, h]

/-- The suspension of the decision is strictly narrower than the suspension of the ordinary appeal: the
latter can hold while the decision itself remains enforceable. -/
theorem decision_suspension_implies_ordinary (d : Decision) :
    art242SuspendsDecision d = true → art242SuspendsOrdinaryAppeal d = true := by
  simp only [art242SuspendsDecision, Bool.and_eq_true]; exact fun h => h.1

theorem ordinary_without_decision_suspension :
    ∃ d : Decision, art242SuspendsOrdinaryAppeal d = true ∧ art242SuspendsDecision d = false :=
  ⟨⟨true, false, false, false, false, false, false, false⟩, rfl, rfl⟩

end Law.Acts.Lei_115_2009.P018
