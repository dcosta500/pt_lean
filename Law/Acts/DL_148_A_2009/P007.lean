import Law.Common

/-!
# Decreto-Lei n.º 148-A/2009 (Metropolitano de Lisboa, E. P. E., and its Estatutos) — batch 007

Articles formalized:
* `decreto` art. 17 (entry into force 30 days after publication);
* `anexo` (Estatutos) art. 5 (board mandate, renewals, holdover, substitute's term), art. 7 n.º 2 c), 3, 5 and 6
  (budget deadlines, delegation to the executive commission, reserved matters, liability of other directors),
  art. 10 (meetings, quorum, representation, majority and casting vote, definitive absence), art. 13 (fiscal council and
  statutory auditor: composition, mandates, renewals, cooling-off), art. 15 (advisory council: composition, mandate,
  meetings, notice, majority, allowances), art. 18 (economic and financial tutela: matters needing approval, the 30 %
  loan threshold).
Triaged: `anexo` art. 16 (organisational). See `results/triage/DL_148_A_2009_007.jsonl`.

Out-of-batch constant: board size (art. 4 n.º 1, five members) and the three-member executive commission (art. 4 n.º 2),
read from the DB, used only to instantiate the quorum readings of art. 10.

## Modelling choices and readings
* Art. 17: "30 dias após a sua publicação" read as `addDays publication 30`; publication date 2009-06-26 is the DR date
  shown in the DB header. Whether the 30th day itself or the next day is the first day in force is not settled by the
  text; we give the date reached by adding 30 days.
* Art. 5 n.º 1 / art. 13 n.º 3 / n.º 4: renewals are counted as consecutive terms after the first. A renewal is allowed
  while the number of renewals already made is below the cap.
* Art. 5 n.º 2: holdover — a director whose term ended stays in office until a successor is designated, unless dissolution,
  dismissal or resignation intervened (one `Bool`).
* Art. 7 n.º 5 + art. 18 d): a matter is "sujeita a autorização ou aprovação tutelar" when it falls under an item of
  art. 18 d); we derive non-delegability for the loan case of art. 18 d) vii) (`loan_needing_tutela_not_delegable`).
* Art. 10 n.º 3 ("presença da maioria") vs n.º 6 ("presentes ou representados"): two readings of whether a
  represented director counts for quorum; `quorum_readings_differ` gives a 5-member board case where they diverge.
  We do not claim a finding: n.º 4 (representation "numa reunião") supports counting the represented director.
* Art. 10 n.º 6/7: majority of votes cast (abstentions do not count); on a tie the president's vote decides.
* Art. 10 n.º 8: the absences in one year counted from designation are a list of meetings (`true` = absent without an
  accepted justification); declaring the absence definitive is a power ("pode"), so we only encode when it is open.
* Art. 13 n.º 5: after the auditor's renewal term ends, re-designation needs at least two full years since that end. A
  re-designation after a single term with a gap is not addressed by the text; we allow it.
* Art. 15 n.º 5: notice of at least five days = meeting date ≥ convocation date + 5 days.
* Art. 18 d) vii): "superior a 30 %" is strict; amount is the individual or cumulative value (caller chooses the larger),
  money in cents, rate in milli-percent.

## Notes (not findings)
* Art. 13 n.º 6 applies art. 4 n.º 3 to fiscal-council meetings; in the DB, art. 4 n.º 3 (vigor 2025-11-26) is the
  substitution of the board chairman by the vice-president, an office the fiscal council lacks. The reference only adds
  to the convening rule and removes nothing, so it is a note.
* Art. 13 n.º 8 points to art. 6 n.º 2 (remuneration under the estatuto do gestor público); not modelled.

## Findings
None.

## Left out
Art. 7 n.º 1, 2 (other than c)), 4; art. 13 n.º 6 (reference), 8; art. 15 n.º 2, 6 (signature by all present encoded
only as a Bool); art. 18 a) to c) — competences with no decidable condition.
-/

namespace Law.Acts.DL_148_A_2009.P007

open Law

/-! ## Decreto art. 17 — entry into force -/

/-- Source: DL 148-A/2009 [decreto] art. 17 (vigor 1900-01-01). Publication date of the decree (DR n.º 122/2009, 1.º supl., 2009-06-26). -/
def publication : Date := ⟨2009, 6, 26⟩

/-- Source: DL 148-A/2009 [decreto] art. 17 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entryIntoForce (pub : Date) : Date := pub.addDays 30

theorem entryIntoForce_2009 : entryIntoForce publication = ⟨2009, 7, 26⟩ := by decide +kernel

/-! ## Estatutos art. 5 — board mandate -/

/-- Source: DL 148-A/2009 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Board term length in years. -/
def boardTermYears : Nat := 3

/-- Source: DL 148-A/2009 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Maximum number of renewals of a board mandate. -/
def boardMaxRenewals : Nat := 3

/-- Source: DL 148-A/2009 [anexo] art. 5 n.º 1 (vigor 1900-01-01). A board mandate may be renewed when fewer than three renewals have been made. -/
def boardCanRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < boardMaxRenewals

/-- Source: DL 148-A/2009 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Holdover: after the term ends, a director stays until a successor is designated, unless dissolution, dismissal or resignation. -/
def directorInOffice (termEnded successorDesignated dissolvedDismissedOrResigned : Bool) : Bool :=
  !dissolvedDismissedOrResigned && (!termEnded || !successorDesignated)

/-- Source: DL 148-A/2009 [anexo] art. 5 n.º 3 (vigor 1900-01-01). A substitute director serves until the end of the current members' term (not a fresh three-year term). -/
def substituteTermEnd (currentBoardTermEnd _substituteStart : Date) : Date := currentBoardTermEnd

/-- Maximum designated tenure (first term + renewals) is 12 years; holdover (n.º 2) can extend actual tenure beyond it. -/
theorem board_max_designated_tenure :
    ∀ r, boardCanRenew r = true → boardTermYears * (r + 2) ≤ 12 := by
  intro r h; simp [boardCanRenew, boardMaxRenewals, boardTermYears] at *; omega

theorem holdover_after_term :
    directorInOffice true false false = true ∧ directorInOffice true true false = false := by decide

/-! ## Estatutos art. 7 — budget deadlines, delegation, liability -/

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 2 c) (vigor 1900-01-01). Deadline (year `y`) to send next year's budget to the fiscal council: 15 September. -/
def budgetToFiscalCouncilDeadline (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 2 c) (vigor 1900-01-01). Deadline (year `y`) to send the budget with the fiscal council's opinion to the ministers: 31 October. -/
def budgetToMinistersDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 2 c) (vigor 1900-01-01). Both budget steps done on time. -/
def budgetOnTime (y : Nat) (sentToCouncil sentToMinisters : Date) (withCouncilOpinion : Bool) : Bool :=
  decide (sentToCouncil ≤ budgetToFiscalCouncilDeadline y) &&
  decide (sentToMinisters ≤ budgetToMinistersDeadline y) && withCouncilOpinion

/-- If the board uses its full time, the fiscal council still has 46 days to give its opinion. -/
theorem fiscal_council_window (y : Nat) :
    (budgetToMinistersDeadline y).toDays - (budgetToFiscalCouncilDeadline y).toDays = 46 := by
  simp [budgetToMinistersDeadline, budgetToFiscalCouncilDeadline, Date.toDays]

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Current management must be delegated to the executive commission when it exists. -/
def mustDelegateCurrentManagement (executiveCommissionExists : Bool) : Bool := executiveCommissionExists

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 5 (vigor 1900-01-01). A matter may be delegated only if it is not subject to tutela authorization/approval and no other legal restriction applies. -/
def delegable (subjectToTutela otherLegalRestriction : Bool) : Bool :=
  !subjectToTutela && !otherLegalRestriction

/-- Source: DL 148-A/2009 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Other directors are liable for acts/omissions of the delegate when they knew of them (or of the purpose) and did not prompt board intervention. -/
def otherDirectorLiable (knewOfActOrPurpose provokedBoardIntervention : Bool) : Bool :=
  knewOfActOrPurpose && !provokedBoardIntervention

/-! ## Estatutos art. 4 (out of batch) and art. 10 — functioning -/

/-- Source: DL 148-A/2009 [anexo] art. 4 n.º 1 (vigor 2025-11-26). Board size: president, vice-president and three members. -/
def boardSize : Nat := 5

/-- Source: DL 148-A/2009 [anexo] art. 4 n.º 2 (vigor 2025-11-26). Executive commission size: three executive members. -/
def execCommissionSize : Nat := 3

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Ordinary meetings at least monthly (≥ 12 per year). -/
def boardScheduleOk (ordinaryMeetingsPerYear : Nat) : Bool := 12 ≤ ordinaryMeetingsPerYear

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Extraordinary meeting validly convened by the president or by two directors. -/
def extraordinaryConvened (byPresident : Bool) (convokingDirectors : Nat) : Bool :=
  byPresident || 2 ≤ convokingDirectors

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Executive commission meets at least every 15 days. -/
def execMeetingGapOk (prev next : Date) : Bool := next.toDays ≤ prev.toDays + 15

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Quorum, strict reading: majority of members physically present. -/
def quorumStrict (members present : Nat) : Bool := members < 2 * present

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Quorum, broad reading: represented directors (n.º 4) also count. -/
def quorumBroad (members present represented : Nat) : Bool := members < 2 * (present + represented)

theorem quorum_readings_differ :
    quorumStrict boardSize 2 = false ∧ quorumBroad boardSize 2 1 = true := by decide

theorem exec_commission_quorum : quorumStrict execCommissionSize 2 = true ∧ quorumStrict execCommissionSize 1 = false := by
  decide

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 4, 5 (vigor 1900-01-01). Representation valid: letter to the president, instrument not used before, and (with an executive commission) an executive not represented by a non-executive. -/
def representationValid (letterToPresident instrumentUsedBefore execCommissionExists
    representedIsExecutive representativeIsExecutive : Bool) : Bool :=
  letterToPresident && !instrumentUsedBefore &&
  !(execCommissionExists && representedIsExecutive && !representativeIsExecutive)

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 6, 7 (vigor 1900-01-01). Resolution passes by majority of votes cast; on a tie the president's casting vote decides. -/
def resolutionPasses (votesFor votesAgainst : Nat) (presidentVotesFor : Bool) : Bool :=
  votesAgainst < votesFor || (votesFor == votesAgainst && presidentVotesFor)

/-- Abstentions are not part of the inputs: with the casting vote, a single vote for and none against carries. -/
theorem single_vote_carries (p : Bool) : resolutionPasses 1 0 p = true := by cases p <;> decide

/-- Two consecutive unjustified absences in the list. -/
def hasTwoConsecutive : List Bool → Bool
  | a :: b :: rest => (a && b) || hasTwoConsecutive (b :: rest)
  | _ => false

/-- Source: DL 148-A/2009 [anexo] art. 10 n.º 8 (vigor 1900-01-01). The board may declare a definitive absence after two consecutive or four interpolated unjustified absences within one year from designation. -/
def mayDeclareDefinitiveAbsence (absencesInYear : List Bool) : Bool :=
  hasTwoConsecutive absencesInYear || 4 ≤ absencesInYear.count true

theorem three_scattered_not_enough :
    mayDeclareDefinitiveAbsence [true, false, true, false, true, false] = false ∧
    mayDeclareDefinitiveAbsence [false, true, true] = true := by decide

/-! ## Estatutos art. 13 — fiscal council and statutory auditor -/

/-- Source: DL 148-A/2009 [anexo] art. 13 n.º 1, 2 (vigor 1900-01-01). Fiscal council: three effective members and one alternate; auditor not a member of the council. -/
def fiscalBodiesValid (effective alternates : Nat) (auditorIsCouncilMember : Bool) : Bool :=
  effective == 3 && alternates == 1 && !auditorIsCouncilMember

/-- Source: DL 148-A/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Fiscal council members: three-year term, renewable up to three times. -/
def councilCanRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < 3

/-- Source: DL 148-A/2009 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Statutory auditor: three-year term, renewable once. -/
def auditorCanRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < 1

/-- Source: DL 148-A/2009 [anexo] art. 13 n.º 5 (vigor 1900-01-01). After the renewal term ends, the same auditor may be designated again once at least two years have passed. -/
def auditorRedesignable (renewalTermEnd newDesignation : Date) : Bool :=
  decide ({ renewalTermEnd with y := renewalTermEnd.y + 2 } ≤ newDesignation)

/-- Source: DL 148-A/2009 [anexo] art. 13 n.º 7 (vigor 1900-01-01). Fiscal council resolution with the president's casting vote. -/
def councilResolution (votesFor votesAgainst : Nat) (presidentVotesFor : Bool) : Bool :=
  resolutionPasses votesFor votesAgainst presidentVotesFor

/-- Maximum continuous designated tenure: 12 years for council members, 6 for the auditor. -/
theorem fiscal_tenures :
    (∀ r, councilCanRenew r = true → 3 * (r + 2) ≤ 12) ∧
    (∀ r, auditorCanRenew r = true → 3 * (r + 2) ≤ 6) := by
  constructor <;> intro r h <;> simp [councilCanRenew, auditorCanRenew] at h <;> omega

theorem auditor_cooling_off :
    auditorRedesignable ⟨2020, 6, 30⟩ ⟨2022, 6, 29⟩ = false ∧
    auditorRedesignable ⟨2020, 6, 30⟩ ⟨2022, 6, 30⟩ = true := by decide

/-! ## Estatutos art. 15 — advisory council -/

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Size of the advisory council: nine fixed members (a: 2; b, c, d, f, g, h, i: 1 each) plus one per municipality served (e). -/
def advisoryCouncilSize (municipalitiesServed : Nat) : Nat := 2 + 1 + 1 + 1 + municipalitiesServed + 1 + 1 + 1 + 1

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Advisory council term in years. -/
def advisoryTermYears : Nat := 3

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 4 (vigor 1900-01-01). At least two meetings a year. -/
def advisoryScheduleOk (meetingsInYear : Nat) : Bool := 2 ≤ meetingsInYear

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Simple majority, president's casting vote. -/
def advisoryResolution (votesFor votesAgainst : Nat) (presidentVotesFor : Bool) : Bool :=
  resolutionPasses votesFor votesAgainst presidentVotesFor

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Convocation by the president at least five days ahead, stating date, time, place and agenda. -/
def advisoryConvocationValid (byPresident : Bool) (convocation meeting : Date)
    (statesDate statesTime statesPlace statesAgenda : Bool) : Bool :=
  byPresident && decide (convocation.toDays + 5 ≤ meeting.toDays) &&
  statesDate && statesTime && statesPlace && statesAgenda

/-- Who bears the travel allowances of an advisory-council member. -/
inductive AllowancePayer | designatingPublicEntity | metro
  deriving DecidableEq, Repr

/-- Source: DL 148-A/2009 [anexo] art. 15 n.º 7 (vigor 1900-01-01). Office unpaid; allowances (if due) borne by the designating public entity, otherwise by ML, E. P. E. -/
def allowancePayer (designatedByPublicEntity : Bool) : AllowancePayer :=
  if designatedByPublicEntity then .designatingPublicEntity else .metro

theorem advisory_size_min (m : Nat) : 9 + m = advisoryCouncilSize m := by
  simp [advisoryCouncilSize]; omega

theorem notice_five_days :
    advisoryConvocationValid true ⟨2024, 3, 1⟩ ⟨2024, 3, 5⟩ true true true true = false ∧
    advisoryConvocationValid true ⟨2024, 3, 1⟩ ⟨2024, 3, 6⟩ true true true true = true := by decide

/-! ## Estatutos art. 18 — tutela -/

/-- Source: DL 148-A/2009 [anexo] art. 18 d) vii) (vigor 1900-01-01). Loan threshold: 30 % of statutory capital (milli-percent). -/
def loanThreshold : Rate := 30000

/-- Source: DL 148-A/2009 [anexo] art. 18 d) vii) (vigor 1900-01-01). A loan (individual or cumulative value) needs tutela authorization when above 30 % of statutory capital and not foreseen in the approved budget or plan. -/
def loanNeedsTutela (amount capital : Cents) (foreseenInApprovedPlan : Bool) : Bool :=
  !foreseenInApprovedPlan && decide (scaled capital loanThreshold < amount * 100000)

/-- Source: DL 148-A/2009 [anexo] art. 18 d) ii) (vigor 1900-01-01). A budget update needs approval when it reduces forecast results or raises investment expenditure or financing needs. -/
def budgetUpdateNeedsApproval (reducesResults raisesInvestment raisesFinancing : Bool) : Bool :=
  reducesResults || raisesInvestment || raisesFinancing

/-- Source: DL 148-A/2009 [anexo] art. 18 d) viii) (vigor 1900-01-01). Buying/selling real estate needs approval when the global amounts are not foreseen in approved budgets. -/
def realEstateNeedsTutela (foreseenInApprovedBudget : Bool) : Bool := !foreseenInApprovedBudget

/-- Exactly 30 % does not need authorization ("superior a"); one cent more does. -/
theorem loan_exact_30pct : loanNeedsTutela 3000 10000 false = false ∧ loanNeedsTutela 3001 10000 false = true := by
  decide

/-- Art. 7 n.º 5 + art. 18 d) vii): a loan needing tutela authorization can never be delegated to the executive commission. -/
theorem loan_needing_tutela_not_delegable (amount capital : Cents) (plan other : Bool)
    (h : loanNeedsTutela amount capital plan = true) :
    delegable (loanNeedsTutela amount capital plan) other = false := by
  simp [delegable, h]

end Law.Acts.DL_148_A_2009.P007
