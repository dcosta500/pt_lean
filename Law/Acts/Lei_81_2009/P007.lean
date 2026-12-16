import Law.Common

/-!
# Lei n.º 81/2009 (sistema de vigilância em saúde pública) — batch 007

Articles formalized (context `corpo`): 4, 5, 7, 21, 23, 25, 26.
Triaged: 14 (open-textured), 22 (organisational).

## Modelling choices and readings
* Art. 4: the CNSP's size is an input; "um máximo de 20 membros" = members ≤ 20. The chair (the health minister,
  possibly delegating in the director-general of Health) is modelled as a choice; n.º 4 (unpaid office) is a
  constant remuneration of 0. N.º 2 lists exactly two specialised commissions (CCVE, CCE).
* Art. 5 n.º 4: annual activity reports and an evaluation of the information network "de cinco em cinco anos": a
  year `y` is an evaluation year when `(y - firstYear) % 5 = 0`, with the first evaluation year an input (the
  statute does not fix it). N.º 5: the CCVE membership is an enumeration of six seats.
* Art. 7 n.º 2 a): "no prazo de 48 horas" is counted in hours from the reception of the communication; an assessment
  at hour `h` after reception is timely iff `h ≤ 48`. N.º 5: the CCE seats, with b) revoked (no constructor).
  N.º 1: the CCE intervenes only by determination of the CNSP chair and when there is an occurrence or imminent
  threat whose characteristics may cause grave consequences (judgment, Bool input).
* Art. 21: coimas in cents; a coima is lawful iff within the frame for the offender type.
* Art. 23: split of a coima, exact in units of 10⁻⁵ cent (`scaled` with milli-percent rates); no rounding rule.
* Art. 26: "30 dias após a sua publicação" read as publication date + 30 calendar days (publication 2009-08-21,
  from the DB header); art. 25: regulation deadline = entry into force + 90 days. Both are readings of how the
  period is counted.

## Notes (not findings)
* `coima_frames_touch_at_10000`: the maximum for natural persons equals the minimum for legal persons (10 000 €);
  the frames meet but do not overlap except at that point.
* Art. 21 a) cites "o dever de transmissão imediato de alerta, previsto no n.º 1 do artigo 10.º"; art. 10 n.º 1 (read
  from the DB) only defines "entidades sentinela" by reference to protocols "para o efeito de transmissão imediata de
  alertas" and states no duty in terms. Art. 21 b) cites art. 16 n.º 3, which obliges the regulation to impose the
  notification duty; the duty itself lives in that regulation. Both are drafting notes: the offences remain
  identifiable.
* Art. 25's 90-day deadline is spent (it fell in 2009); encoded because it is a dated rule.

## Findings
None.

## Left out
Art. 5 n.º 1–3 and 6, art. 7 n.º 3, 4 and 6 (functions and definitions without a decidable condition beyond those
encoded). Art. 14 (response procedures, judgment), art. 22 (competences; n.º 4 says only that a "reclamação
graciosa" has no suspensive effect).
-/

namespace Law.Acts.Lei_81_2009.P007

open Law

/-! ## Art. 4 — CNSP -/

/-- Who chairs the CNSP (or the CCE): the health minister, or the director-general of Health by delegation. -/
inductive Chair where
  | healthMinister
  | dgSaudeByDelegation
  deriving DecidableEq, Repr

/-- Source: Lei 81/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Maximum number of CNSP members. -/
def cnspMaxMembers : Nat := 20

/-- Source: Lei 81/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). A CNSP composition is lawful iff it has at most 20
members; the chair is the health minister or, by delegation, the director-general of Health (both allowed). -/
def cnspCompositionLawful (members : Nat) (_chair : Chair) : Bool := members ≤ cnspMaxMembers

/-- The CNSP's two specialised commissions. -/
inductive Commission where
  | ccve  -- Comissão Coordenadora da Vigilância Epidemiológica
  | cce   -- Comissão Coordenadora de Emergência
  deriving DecidableEq, Repr

/-- Source: Lei 81/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The CNSP's specialised commissions. -/
def cnspCommissions : List Commission := [.ccve, .cce]

/-- Source: Lei 81/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). CNSP members are unpaid (remuneration in cents). -/
def cnspMemberRemuneration : Cents := 0

/-! ## Art. 5 — CCVE -/

/-- Source: Lei 81/2009 [corpo] art. 5 n.º 4 (vigor 2024-10-01). The CCVE evaluates the information network every
five years: `y` is an evaluation year iff it is `firstYear` or a multiple of 5 years later. -/
def ccveEvaluationYear (firstYear y : Nat) : Bool := firstYear ≤ y && (y - firstYear) % 5 == 0

/-- Source: Lei 81/2009 [corpo] art. 5 n.º 4 (vigor 2024-10-01). An annual activity report is due every year. -/
def ccveAnnualReportDue (_y : Nat) : Bool := true

/-- Source: Lei 81/2009 [corpo] art. 5 n.º 5 (vigor 2024-10-01). Seats on the CCVE. -/
inductive CcveSeat where
  | dgSaude                 -- a) presides
  | insaPresident           -- b)
  | regionalAutonomousHA    -- c)
  | regionalHA              -- d)
  | dgAlimentacaoVeterinaria -- e)
  | lnivPresident           -- f)
  deriving DecidableEq, Repr

/-- Source: Lei 81/2009 [corpo] art. 5 n.º 5 a) (vigor 2024-10-01). The CCVE is chaired by the director-general of
Health. -/
def ccveChair : CcveSeat := .dgSaude

/-- Every evaluation year after the first is at least 5 years after the previous one. -/
theorem ccve_evaluations_five_apart (f y : Nat) (h1 : ccveEvaluationYear f y = true) (h2 : f < y) :
    f + 5 ≤ y := by
  simp [ccveEvaluationYear] at h1
  omega

/-! ## Art. 7 — CCE -/

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 1 (vigor 2024-10-01). The CCE intervenes iff the CNSP chair so determines
and there is an occurrence or imminent threat whose characteristics may cause grave public-health consequences. -/
def cceIntervenes (determinedByCnspChair occurrenceOrImminentThreat mayCauseGraveConsequences : Bool) : Bool :=
  determinedByCnspChair && occurrenceOrImminentThreat && mayCauseGraveConsequences

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 2 a) (vigor 2024-10-01). Deadline (hours) to assess an emergency
communication. -/
def cceAssessmentHours : Nat := 48

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 2 a) (vigor 2024-10-01). An assessment made `h` hours after the
communication is timely iff `h ≤ 48`. -/
def cceAssessmentTimely (h : Nat) : Bool := h ≤ cceAssessmentHours

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 2 b) (vigor 2024-10-01). The CCE must submit an analysis report to the
CNSP iff there is a public calamity justifying a declaration of the state of emergency. -/
def cceReportDue (calamityJustifyingEmergency : Bool) : Bool := calamityJustifyingEmergency

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 5 (vigor 2024-10-01). Seats on the CCE (b) revoked, so absent). -/
inductive CceSeat where
  | chair                  -- a) health minister, may delegate in the DG Saúde
  | regionalAutonomousHA   -- c)
  | inemPresident          -- d)
  | insaPresident          -- e)
  | infarmedPresident      -- f)
  | anepcPresident         -- g)
  | deSnsExecutiveDirector -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 81/2009 [corpo] art. 7 n.º 5 a) (vigor 2024-10-01). Who may chair the CCE. -/
def cceChairAllowed (_c : Chair) : Bool := true

/-- No intervention of the CCE without determination by the CNSP chair. -/
theorem cce_needs_determination (a b : Bool) : cceIntervenes false a b = false := by
  simp [cceIntervenes]

/-! ## Art. 21 — coimas -/

/-- Offender type. -/
inductive Offender where
  | natural
  | legal
  deriving DecidableEq, Repr

/-- The two contra-ordenações muito graves of art. 21. -/
inductive Offence where
  | noImmediateAlert       -- a) art. 10 n.º 1
  | noMandatoryNotification -- b) art. 16 n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 81/2009 [corpo] art. 21 (vigor 1900-01-01). Coima frame (min, max) in cents, same for both
offences: natural persons 100 € to 10 000 €, legal persons 10 000 € to 25 000 €. -/
def coimaFrame (_o : Offence) : Offender → Cents × Cents
  | .natural => (10000, 1000000)
  | .legal   => (1000000, 2500000)

/-- Source: Lei 81/2009 [corpo] art. 21 (vigor 1900-01-01). A coima `c` is within the legal frame. -/
def coimaLawful (o : Offence) (who : Offender) (c : Cents) : Bool :=
  (coimaFrame o who).1 ≤ c && c ≤ (coimaFrame o who).2

/-- The only amount lawful for both a natural and a legal person is exactly 10 000 €. -/
theorem coima_frames_touch_at_10000 (o : Offence) (c : Cents) :
    (coimaLawful o .natural c = true ∧ coimaLawful o .legal c = true) ↔ c = 1000000 := by
  simp only [coimaLawful, coimaFrame, Bool.and_eq_true, decide_eq_true_eq]
  unfold Cents at *
  omega

/-! ## Art. 23 — destination of coimas -/

/-- Source: Lei 81/2009 [corpo] art. 23 a) (vigor 1900-01-01). Share for the State: 60 % (milli-percent). -/
def shareState : Rate := 60000

/-- Source: Lei 81/2009 [corpo] art. 23 b) (vigor 1900-01-01). Share for the DGS: 40 % (milli-percent). -/
def shareDGS : Rate := 40000

/-- The two shares exhaust the coima exactly (units of 10⁻⁵ cent). -/
theorem shares_exhaust (c : Cents) : scaled c shareState + scaled c shareDGS = c * 100000 := by
  simp only [scaled, shareState, shareDGS]
  omega

/-! ## Arts. 25 and 26 — entry into force and regulation deadline -/

/-- Publication date of Lei 81/2009 (DR n.º 162/2009, Série I, 2009-08-21, from the DB header). -/
def publication : Date := ⟨2009, 8, 21⟩

/-- Source: Lei 81/2009 [corpo] art. 26 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: Lei 81/2009 [corpo] art. 25 (vigor 1900-01-01). The regulation must be approved and published within 90
days after entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 90

/-- Source: Lei 81/2009 [corpo] art. 25 (vigor 1900-01-01). A regulation published on `d` is on time. -/
def regulationOnTime (d : Date) : Bool := decide (d ≤ regulationDeadline)

/-- Concretely: in force on 2009-09-20; regulation deadline 2009-12-19. -/
theorem dates_concrete :
    entryIntoForce = ⟨2009, 9, 20⟩ ∧ regulationDeadline = ⟨2009, 12, 19⟩ := by
  decide +kernel

end Law.Acts.Lei_81_2009.P007
