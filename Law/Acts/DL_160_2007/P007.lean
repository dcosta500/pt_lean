import Law.Common

/-!
# DL 160/2007 (OPART, E. P. E.), decreto arts. 12, 14; Estatutos (anexo) arts. 7, 8, 10, 14, 16, 18

## Articles formalized
* decreto 12: the board sends the regulamento interno for approval within 90 days of the decree's entry into force.
* decreto 14: contrato-programa lasts three years (n.º 1); the first one is concluded within 120 days of entry into
  force, lasts two years and covers 2008-2009 (n.º 2); the State budget balances of TNSC and CNB support running
  costs until 2007-12-31 (n.º 3).
* anexo 7: board of president + two vogais; three-year mandate renewable without limit; holdover until replacement.
* anexo 8: n.º 1 c) loans / financial operations above 25 % of the statutory capital need approval of the finance and
  culture ministers; n.º 2 delegation only on the president's proposal, to members or management staff, with limits
  recorded in the minutes.
* anexo 10: ordinary meetings at least fortnightly; extraordinary convocation (president, two members, fiscal
  único); quorum = majority of members; no abstention, no vote by correspondence or proxy; casting vote of the
  president; artistic directors attend without vote.
* anexo 14: fiscal único chosen among ROC / SROC, three-year term renewable only once; a substitute who is also ROC;
  holdover until the successor takes office.
* anexo 16: jury of 3 or 5 chaired by the board president (+ one vogal when 5); four-year mandate renewable without
  concurso at most twice, on a proposal made at least nine months before the term ends; mandates start on 1 January
  save exceptional cases; interim designation without concurso for at most 12 months after a resignation/vacancy;
  adjunct falls with the director; at most two productions per year with author rights owed to the director.
* anexo 18: the five mandatory forecasting instruments, plans with a three-year horizon.

## Modelling choices and readings
* Entry into force: decreto art. 16 ("1.º dia do mês seguinte ao da sua publicação") with publication 2007-04-27
  (DR header shown by the DB) gives 2007-05-01. Day periods are added as calendar days with the start day excluded.
* "quinzenalmente" is read as a maximum gap of 15 days between ordinary meetings (a "quinzena"); a parameter
  `fortnightDays` makes the reading explicit.
* "superior a 25 %" is strict: an operation of exactly 25 % of the capital does not need ministerial approval.
* Months in anexo 16 are modelled as calendar months on `Date` (same day number), the interim cap as
  vacancy date + 12 months.
* Judgment facts ("casos excecionais, devidamente fundamentados", the ministerial authorization of n.º 7) are
  `Bool` inputs.

## Theorems
* `tie_needs_two_present`: with three members and no abstention, a tie (where the casting vote matters) is only
  possible with exactly two members present, which still meets the quorum.
* `fiscal_max_six_years` vs `board_mandates_unbounded`: the fiscal único is capped at 6 years, board members are not.
* `director_max_twelve_years`: initial mandate + two renewals = 12 years.
* `interim_window_contains_jan1`: any 12-month interim window contains a 1 January, so n.º 10 (12-month cap) and
  n.º 9 (start on 1 January) are always jointly satisfiable — no conflict.
* `big_jury_has_two_board_members`, `loan_threshold_strict`.

## Findings
None.

## Notes
* decreto 14 n.º 1 refers to "o n.º 4 do artigo 2.º dos Estatutos" for the contrato-programa; in the current
  consolidated anexo art. 2 (vigor 2023-10-18) n.º 4 describes the CNB's public service and the contrato-programa
  appears in n.º 6 (after insertion of the EVC paragraph). Stale cross-reference; the duration rule is unaffected.
* decreto 12 and 14 n.ºs 2-3 are spent transitional rules (deadlines in 2007, contract for 2008-2009); formalized
  as written.
* anexo 8 n.º 1 h) speaks of "homologação" of the regulamento interno by the culture minister, decreto 12 of
  "aprovação": terminology only.

## Left out
The remaining competences of anexo 8 n.º 1 (no decidable condition), anexo 10 n.ºs 3 and 6 (rules set by the board
itself, minutes), anexo 14 n.ºs 1 and 3, anexo 16 n.ºs 2, 4, 6, 13 (content of despachos, exclusivity as such).
-/

namespace Law.Acts.DL_160_2007.P007

open Law

/-! ## Entry into force and transitional deadlines -/

/-- Source: DL 160/2007 [decreto] art. 16 (vigor 2013-03-12). Entry into force: 1st day of the month after
publication (2007-04-27), i.e. 2007-05-01. -/
def entryIntoForce : Date := ⟨2007, 5, 1⟩

/-- Source: DL 160/2007 [decreto] art. 12 (vigor 2013-03-12). The board must send the regulamento interno to the
culture minister within 90 days of entry into force. -/
def regulamentoInternoDays : Nat := 90

/-- Source: DL 160/2007 [decreto] art. 12 (vigor 2013-03-12). Last day to send the regulamento interno. -/
def regulamentoInternoDeadline : Date := entryIntoForce.addDays regulamentoInternoDays

/-- Source: DL 160/2007 [decreto] art. 12 (vigor 2013-03-12). Sending on date `t` is timely. -/
def regulamentoInternoTimely (t : Date) : Bool := t ≤ regulamentoInternoDeadline

example : regulamentoInternoDeadline = ⟨2007, 7, 30⟩ := by decide +kernel

/-- Source: DL 160/2007 [decreto] art. 14 n.º 1 e 2 (vigor 2013-03-12). Duration in years of a contrato-programa:
three years, except the first one, which lasts two. -/
def contratoProgramaYears (isFirst : Bool) : Nat := if isFirst then 2 else 3

/-- Source: DL 160/2007 [decreto] art. 14 n.º 2 (vigor 2013-03-12). Years covered by the first contrato-programa. -/
def firstContractYears : List Nat := [2008, 2009]

/-- Source: DL 160/2007 [decreto] art. 14 n.º 2 (vigor 2013-03-12). The first contrato-programa is concluded
within 120 days of entry into force. -/
def firstContractDeadline : Date := entryIntoForce.addDays 120

/-- Source: DL 160/2007 [decreto] art. 14 n.º 3 (vigor 2013-03-12). Converted budget balances support running costs
up to and including 2007-12-31. -/
def balancesCoverDate (t : Date) : Bool := t ≤ ⟨2007, 12, 31⟩

example : firstContractDeadline = ⟨2007, 8, 29⟩ := by decide +kernel

theorem first_contract_length_matches_years :
    firstContractYears.length = contratoProgramaYears true := rfl

/-- The first contract starts right after the year covered by the converted balances (n.º 2 vs n.º 3). -/
theorem first_contract_follows_balances :
    balancesCoverDate ⟨2007, 12, 31⟩ = true ∧ balancesCoverDate ⟨2008, 1, 1⟩ = false := by decide

/-! ## Anexo art. 7 — board -/

/-- Source: DL 160/2007 [anexo] art. 7 n.º 1 (vigor 2013-03-12). Board size: president + two vogais. -/
def boardVogais : Nat := 2

/-- Source: DL 160/2007 [anexo] art. 7 n.º 1 (vigor 2013-03-12). Number of board members. -/
def boardSize : Nat := 1 + boardVogais

/-- Source: DL 160/2007 [anexo] art. 7 n.º 3 (vigor 2013-03-12). Board mandate of three years, renewable for equal
periods without limit: total years served after `renewals` renewals. -/
def boardYears (renewals : Nat) : Nat := 3 * (1 + renewals)

/-- Source: DL 160/2007 [anexo] art. 7 n.º 3 (vigor 2013-03-12). A member stays in office after the term ends until
effectively replaced. -/
def boardInOffice (termEnded replaced : Bool) : Bool := !termEnded || !replaced

theorem board_mandates_unbounded (n : Nat) : ∃ r, boardYears r > n :=
  ⟨n, by unfold boardYears; omega⟩

/-! ## Anexo art. 8 — competences with a decidable condition -/

/-- Source: DL 160/2007 [anexo] art. 8 n.º 1 c) (vigor 2013-03-12). Threshold: 25 % of the statutory capital
(milli-percent). -/
def loanThreshold : Rate := 25000

/-- Source: DL 160/2007 [anexo] art. 8 n.º 1 c) (vigor 2013-03-12). A loan or financial operation of `value`
needs approval of the finance and culture ministers when it exceeds 25 % of the statutory capital. -/
def loanNeedsMinisterialApproval (value capital : Cents) : Bool :=
  decide (value * 100000 > scaled capital loanThreshold)

/-- The 25 % threshold is strict: approval is needed exactly when four times the value exceeds the capital, so an
operation of exactly a quarter of the capital is outside c). -/
theorem loan_threshold_strict (value capital : Cents) :
    loanNeedsMinisterialApproval value capital = true ↔ 4 * value > capital := by
  unfold loanNeedsMinisterialApproval scaled loanThreshold
  simp only [decide_eq_true_eq]
  unfold Cents at *
  omega

/-- Source: DL 160/2007 [anexo] art. 8 n.º 2 (vigor 2013-03-12). Delegation of board competences is valid only on
the president's proposal, to board members or management staff, with limits and conditions recorded in the minutes. -/
def delegationValid (proposedByPresident delegateIsMemberOrManager limitsInMinutes : Bool) : Bool :=
  proposedByPresident && delegateIsMemberOrManager && limitsInMinutes

/-! ## Anexo art. 10 — board meetings and voting -/

/-- Source: DL 160/2007 [anexo] art. 10 n.º 1 (vigor 2023-10-18). "quinzenalmente", read as at most 15 days between
ordinary meetings. -/
def fortnightDays : Nat := 15

/-- Source: DL 160/2007 [anexo] art. 10 n.º 1 (vigor 2023-10-18). Meeting frequency respected for gap `g` (days)
between consecutive ordinary meetings. -/
def meetingGapOk (g : Nat) : Bool := g ≤ fortnightDays

/-- Source: DL 160/2007 [anexo] art. 10 n.º 1 (vigor 2023-10-18). An extraordinary meeting is due when convoked by the
president, or requested by two board members, or by the fiscal único. -/
def extraordinaryMeetingDue (byPresident : Bool) (membersRequesting : Nat) (byFiscal : Bool) : Bool :=
  byPresident || decide (2 ≤ membersRequesting) || byFiscal

/-- Source: DL 160/2007 [anexo] art. 10 n.º 4 (vigor 2023-10-18). Quorum: majority of the board members present. -/
def quorum (present : Nat) : Bool := decide (2 * present > boardSize)

/-- A vote among the members present: `yes` and `no` counts, presence of the president, president's vote. -/
structure Vote where
  present : Nat
  yes : Nat
  no : Nat
  remoteOrProxy : Bool
  presidentPresent : Bool
  presidentYes : Bool

/-- Source: DL 160/2007 [anexo] art. 10 n.º 4 e 5 (vigor 2023-10-18). Outcome of a deliberation: `none` if invalid
(no quorum, abstention, vote by correspondence or proxy), else approval by majority with the president's casting vote
on a tie. -/
def deliberation (v : Vote) : Option Bool :=
  if !quorum v.present || v.yes + v.no ≠ v.present || v.remoteOrProxy || v.present > boardSize then none
  else if v.yes > v.no then some true
  else if v.no > v.yes then some false
  else if v.presidentPresent then some v.presidentYes
  else none

/-- Source: DL 160/2007 [anexo] art. 10 n.º 2 (vigor 2023-10-18). Artistic directors and the EVC director may attend
meetings on matters of their competence, without vote. -/
def directorMayAttend (matterInCompetence : Bool) : Bool × Bool := (matterInCompetence, false)

/-- With three members and no abstention, a valid tie (where the casting vote decides) needs exactly two present. -/
theorem tie_needs_two_present (v : Vote) (hq : quorum v.present = true) (hall : v.yes + v.no = v.present)
    (hmax : v.present ≤ boardSize) (htie : v.yes = v.no) : v.present = 2 := by
  unfold quorum boardSize boardVogais at *
  simp at hq
  omega

/-! ## Anexo art. 14 — fiscal único -/

/-- Source: DL 160/2007 [anexo] art. 14 n.º 2 e 4 (vigor 2013-03-12). Eligible for fiscal único or substitute: a ROC
or a SROC. -/
def fiscalEligible (isROC isSROC : Bool) : Bool := isROC || isSROC

/-- Source: DL 160/2007 [anexo] art. 14 n.º 2 (vigor 2013-03-12). Three-year term, renewable only once. -/
def fiscalRenewalAllowed (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < 1)

/-- Source: DL 160/2007 [anexo] art. 14 n.º 2 (vigor 2013-03-12). Years served after `renewals` renewals (at most one). -/
def fiscalYears (renewals : Nat) : Nat := 3 * (1 + min renewals 1)

/-- Source: DL 160/2007 [anexo] art. 14 n.º 5 (vigor 2013-03-12). Holdover until the successor takes office. -/
def fiscalInOffice (termEnded successorInOffice : Bool) : Bool := !termEnded || !successorInOffice

theorem fiscal_max_six_years (r : Nat) : fiscalYears r ≤ 6 := by
  unfold fiscalYears; omega

/-! ## Anexo art. 16 — artistic directors -/

/-- Selection jury for an artistic director. -/
structure Jury where
  size : Nat
  boardPresidentPresides : Bool
  includesBoardVogal : Bool

/-- Source: DL 160/2007 [anexo] art. 16 n.º 5 (vigor 2023-10-18). The jury has 3 or 5 members, is chaired by the
board president and, when it has 5, includes a board vogal. -/
def juryValid (j : Jury) : Bool :=
  (j.size == 3 || j.size == 5) && j.boardPresidentPresides && (j.size != 5 || j.includesBoardVogal)

/-- Board members on a valid jury (lower bound). -/
def boardMembersOnJury (j : Jury) : Nat :=
  (if j.boardPresidentPresides then 1 else 0) + (if j.includesBoardVogal then 1 else 0)

theorem big_jury_has_two_board_members (j : Jury) (h : juryValid j = true) (h5 : j.size = 5) :
    boardMembersOnJury j = 2 := by
  cases j with
  | mk s p v =>
    simp only at h5; subst h5
    cases p <;> cases v <;> simp [juryValid, boardMembersOnJury] at h ⊢

/-- Source: DL 160/2007 [anexo] art. 16 n.º 8 (vigor 2023-10-18). Mandate of four years. -/
def directorMandateYears : Nat := 4

/-- Source: DL 160/2007 [anexo] art. 16 n.º 8 (vigor 2023-10-18). Renewal without concurso: allowed while fewer than
two renewals have occurred, on a reasoned board proposal issued at least nine months before the term ends
(`monthsBeforeEnd`). -/
def directorRenewalAllowed (renewalsSoFar monthsBeforeEnd : Nat) (reasonedProposal : Bool) : Bool :=
  decide (renewalsSoFar < 2) && decide (9 ≤ monthsBeforeEnd) && reasonedProposal

/-- Source: DL 160/2007 [anexo] art. 16 n.º 8 (vigor 2023-10-18). Total years after `r` renewals (at most two). -/
def directorYears (r : Nat) : Nat := directorMandateYears * (1 + min r 2)

theorem director_max_twelve_years (r : Nat) : directorYears r ≤ 12 := by
  unfold directorYears directorMandateYears; omega

/-- Source: DL 160/2007 [anexo] art. 16 n.º 9 (vigor 2023-10-18). The mandate starts on 1 January, unless an
exceptional, reasoned case. -/
def mandateStartOk (start : Date) (exceptionalReasoned : Bool) : Bool :=
  (start.m == 1 && start.d == 1) || exceptionalReasoned

/-- Source: DL 160/2007 [anexo] art. 16 n.º 10 (vigor 2023-10-18). Interim designation without concurso after a
resignation or vacancy before the term: lasts at most 12 months from the vacancy date `v`. -/
def interimEnd (v : Date) : Date := ⟨v.y + 1, v.m, v.d⟩

/-- Source: DL 160/2007 [anexo] art. 16 n.º 10 (vigor 2023-10-18). Interim service up to date `t` is lawful. -/
def interimLawful (earlyVacancy : Bool) (v t : Date) : Bool := earlyVacancy && (t ≤ interimEnd v)

/-- n.º 9 and n.º 10 are compatible: the next 1 January after any vacancy falls inside the 12-month interim window. -/
theorem interim_window_contains_jan1 (v : Date) (hv : v.valid = true) :
    v < ⟨v.y + 1, 1, 1⟩ ∧ (⟨v.y + 1, 1, 1⟩ : Date) ≤ interimEnd v := by
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  have h31 : Date.daysInMonth v.y v.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  show v.key < Date.key ⟨v.y + 1, 1, 1⟩ ∧ Date.key ⟨v.y + 1, 1, 1⟩ ≤ (interimEnd v).key
  unfold Date.key interimEnd
  simp only
  omega

/-- Source: DL 160/2007 [anexo] art. 16 n.º 11 e 12 (vigor 2023-10-18). The adjunct serves for the director's
mandate and ceases when the director ceases early: end of the adjunct's functions. -/
def adjunctEnd (directorPlannedEnd : Date) (directorEarlyCessation : Option Date) : Date :=
  match directorEarlyCessation with
  | some c => if c < directorPlannedEnd then c else directorPlannedEnd
  | none => directorPlannedEnd

/-- Source: DL 160/2007 [anexo] art. 16 n.º 6 e 7 (vigor 2023-10-18). Exclusivity: outside artistic projects only
exceptionally, transitorily and occasionally, with authorization of the culture minister. -/
def outsideProjectAllowed (ministerAuthorized transitoryOccasional : Bool) : Bool :=
  ministerAuthorized && transitoryOccasional

/-- Source: DL 160/2007 [anexo] art. 16 n.º 14 (vigor 2023-10-18). At most two productions per year for which author
rights are owed to the artistic director. -/
def authorRightsProductionsOk (n : Nat) : Bool := n ≤ 2

/-- Source: DL 160/2007 [anexo] art. 16 n.º 1 (vigor 2023-10-18). One artistic director each for TNSC and CNB. -/
def artisticDirectors : Nat := 2

/-! ## Anexo art. 18 — forecasting instruments -/

/-- The mandatory forecasting instruments. -/
inductive Instrument
  | plans | investmentBudget | operatingBudget | treasuryBudget | forecastBalanceSheet
  deriving DecidableEq, Repr

/-- Source: DL 160/2007 [anexo] art. 18 (vigor 2013-03-12). Instruments a)-e) that must exist. -/
def requiredInstruments : List Instrument :=
  [.plans, .investmentBudget, .operatingBudget, .treasuryBudget, .forecastBalanceSheet]

/-- Source: DL 160/2007 [anexo] art. 18 a) (vigor 2013-03-12). Activity, investment and financial plans have a
three-year horizon. -/
def planHorizonYears : Nat := 3

/-- Source: DL 160/2007 [anexo] art. 18 (vigor 2013-03-12). A set of instruments is complete when it contains a)-e),
the operating budget is split into revenue and cost budgets (c)) and the plans cover three years (a)). -/
def instrumentsComplete (have_ : List Instrument) (operatingSplit : Bool) (horizon : Nat) : Bool :=
  requiredInstruments.all (fun i => have_.contains i) && operatingSplit && horizon == planHorizonYears

end Law.Acts.DL_160_2007.P007
