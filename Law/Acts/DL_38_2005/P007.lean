import Law.Common

/-!
# DL 38/2005 (statutes of the Fundação Museu Nacional Ferroviário, anexo): mandates, meetings, quorums,
# majorities, opinion deadlines, first mandate

## Articles formalized
11 (five-year mandate, renewable once), 16 (conselho diretivo: weekly meetings, extraordinary convocation, quorum of
three, absolute majority of votes cast, casting vote), 20 (conselho de fundadores: opinion on budget and plan by the end
of July, 15-day deadline for opinions), 22 (conselho de fundadores: two ordinary meetings, extraordinary convocation,
majority of those present, quorum of half or any number at second call), 24 (conselho consultivo: 15-day deadline),
25 (conselho consultivo: at least two ordinary meetings, convocation, majority of those present, quorum, no
remuneration), 27 (fiscal único: 15-day deadline for its opinions), 32 (first mandate: 30-day and 15-day deadlines).

## Modelling choices and readings
* Day periods are counted in calendar days from receipt (`Date.addDays`); the deadline is the last day. The general
  counting rules of administrative procedure are not applied here (not read this session).
* Art. 11 "renovável uma vez por igual período": a person may hold at most two consecutive mandates (`mandateNo ≤ 2`),
  each of five years; the end date shifts the year by five (a 29 February start would need the calendar rule of the
  general law, left out).
* Art. 16 n.º 2 "maioria absoluta de votos expressos": `2 * yes > yes + no` (abstentions do not count). Art. 16 n.º 3
  "voto de qualidade": on a tie the side the president voted for prevails; if the president is absent or abstains, a tie
  is not adopted. The conselho diretivo has four members (art. 13 n.º 1, read this session: president, vice-president
  and two vogais).
* Art. 22 n.º 2 and art. 25 n.º 2 "maioria dos membros presentes": `2 * yes > present` (abstentions count against).
  `art16_vs_art22_majority_differ` shows the two formulas differ.
* Art. 22 n.º 4 / art. 25 n.º 3 "pelo menos, metade dos seus membros": `2 * present ≥ members` at first call; any number
  at second call.
* Art. 22 n.º 1 / art. 25 n.º 1 "de um terço dos membros": at least one third, `3 * requesters ≥ members`.
  Art. 16 n.º 1 "solicitação de dois membros": at least two members.
* Art. 20 n.º 1 a) and n.º 2 both bind the budget/plan opinion: due at the earlier of 31 July and receipt + 15 days
  (`art20a_deadline`). The two limits differ when documents arrive after 16 July (`art20_july_cuts_15_days`).
* Art. 32: publication date 2005-02-17 (DB header). The rule is spent (first mandate in 2005); encoded for completeness.

## Notes (not findings)
* Art. 20: the DB text has no introductory words for n.º 1 (it starts at alínea a)); art. 20 n.º 3 and art. 19 show the
  organ is the conselho de fundadores. DB artefact.
* Art. 32 n.º 1 cites "alínea a) do n.º 1 do artigo 13.º"; art. 13 n.º 1 (read this session) no longer has alíneas,
  and the president's designation is now in art. 13 n.º 3. Stale cross-reference in a spent rule; changes nothing.
* Art. 16: with the quorum of three and votes cast as the base, a deliberation can pass with a single vote in favour
  (`art16_single_vote_can_pass`). Art. 22 / 25: at second call a single member can deliberate
  (`art22_second_call_single_member`). Both follow from the express wording.
* Art. 20 i): the annual report comes to the conselho de fundadores with the fiscal único's opinion; chaining art. 27
  n.º 4 and art. 20 n.º 2 gives up to 15 + 15 days from the board's dispatch.

## Findings
None.

## Left out
Competence lists in art. 20 n.º 1, art. 24 n.º 1–2 and art. 27 n.º 1 and n.º 5 (no decidable condition beyond the
deadline), art. 16 n.º 4 (minutes), art. 20 n.º 3 (recommendations), art. 22 n.º 5 / art. 25 n.º 4 (non-voting
attendance), art. 32 n.º 3 (diligences, only its period is encoded).
-/

namespace Law.Acts.DL_38_2005.P007

open Law

/-! ### Art. 11: mandates -/

/-- Source: DL 38/2005 [anexo] art. 11 (vigor 2023-01-03). Mandates of the conselho diretivo and fiscal único last five
years. -/
def art11_mandateYears : Nat := 5

/-- Source: DL 38/2005 [anexo] art. 11 (vigor 2023-01-03). Renewable once: the `mandateNo`-th consecutive mandate
(1-based) is allowed iff it is the first or the single renewal. -/
def art11_mandateAllowed (mandateNo : Nat) : Bool := 1 ≤ mandateNo && mandateNo ≤ 2

/-- Source: DL 38/2005 [anexo] art. 11 (vigor 2023-01-03). End of a mandate starting at `start`. -/
def art11_mandateEnd (start : Date) : Date := ⟨start.y + art11_mandateYears, start.m, start.d⟩

/-- Total consecutive service is at most ten years. -/
theorem art11_max_ten_years (n : Nat) (h : art11_mandateAllowed n = true) :
    n * art11_mandateYears ≤ 10 := by
  simp [art11_mandateAllowed, art11_mandateYears] at h ⊢; omega

/-! ### Art. 16: conselho diretivo -/

/-- Members of the conselho diretivo. Source: DL 38/2005 [anexo] art. 13 n.º 1 (vigor 2023-01-03): president,
vice-president and two vogais (context for art. 16). -/
def cdMembers : Nat := 4

/-- How the president took part in a vote. -/
inductive PresVote where
  | absent | abstained | yes | no
  deriving DecidableEq, Repr

/-- Source: DL 38/2005 [anexo] art. 16 n.º 1 (vigor 2023-01-03). An extraordinary meeting is validly called when the
president convenes it on his own initiative or at the request of (at least) two members. -/
def art16_extraordinaryCall (presidentConvenes ownInitiative : Bool) (requesters : Nat) : Bool :=
  presidentConvenes && (ownInitiative || decide (2 ≤ requesters))

/-- Source: DL 38/2005 [anexo] art. 16 n.º 1 (vigor 2023-01-03). Ordinary meetings: once a week. -/
def art16_ordinaryPerWeek : Nat := 1

/-- Source: DL 38/2005 [anexo] art. 16 n.º 2 (vigor 2023-01-03). Quorum of three members. -/
def art16_quorum (present : Nat) : Bool := decide (3 ≤ present)

/-- Source: DL 38/2005 [anexo] art. 16 n.º 2 n.º 3 (vigor 2023-01-03). Adopted iff quorum and an absolute majority of
votes cast, or a tie decided by the president's casting vote. `yes`/`no` include the president's vote. -/
def art16_adopted (present yes no : Nat) (p : PresVote) : Bool :=
  art16_quorum present &&
    (decide (2 * yes > yes + no) || (decide (yes = no) && decide (p = .yes)))

/-- On a tie, with quorum, the president's vote decides. -/
theorem art16_tie_casting_vote (present k : Nat) (p : PresVote) (hq : 3 ≤ present) :
    art16_adopted present k k p = true ↔ p = .yes := by
  simp [art16_adopted, art16_quorum, hq]; omega

/-- Without the president's vote in favour, a tie is not adopted (e.g. president absent). -/
theorem art16_tie_absent (present k : Nat) : art16_adopted present k k .absent = false := by
  simp [art16_adopted]; omega

/-- Two members alone cannot deliberate. -/
theorem art16_two_no_quorum (yes no : Nat) (p : PresVote) : art16_adopted 2 yes no p = false := by
  simp [art16_adopted, art16_quorum]

/-- One vote in favour, none against, two abstentions: adopted. -/
theorem art16_single_vote_can_pass : art16_adopted 3 1 0 .abstained = true := by decide

/-! ### Opinion deadlines (art. 20, 24, 27) -/

/-- Source: DL 38/2005 [anexo] art. 20 n.º 2 (vigor 2023-01-03). Opinions of the conselho de fundadores: 15 days from
receipt of the documents. -/
def art20_deadline (receipt : Date) : Date := receipt.addDays 15

/-- Source: DL 38/2005 [anexo] art. 20 n.º 1 a) (vigor 2023-01-03). Opinion on the budget and plan for year `y + 1`:
by the end of July of year `y`. -/
def art20a_julyLimit (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: DL 38/2005 [anexo] art. 20 n.º 1 a) n.º 2 (vigor 2023-01-03). Both limits apply: the earlier one. -/
def art20a_deadline (y : Nat) (receipt : Date) : Date :=
  if art20_deadline receipt ≤ art20a_julyLimit y then art20_deadline receipt else art20a_julyLimit y

/-- Source: DL 38/2005 [anexo] art. 24 n.º 3 (vigor 2023-01-03). Opinions of the conselho consultivo: 15 days from
receipt. -/
def art24_deadline (receipt : Date) : Date := receipt.addDays 15

/-- Source: DL 38/2005 [anexo] art. 27 n.º 4 (vigor 2023-01-03). Opinions of the fiscal único under n.º 1: 15 days from
receipt. -/
def art27_deadline (receipt : Date) : Date := receipt.addDays 15

/-- In July 2025, the July limit cuts the 15-day period exactly for receipts after 16 July. -/
theorem art20_july_cuts_15_days :
    ∀ d : Fin 32, 1 ≤ d.val →
      (art20a_deadline 2025 ⟨2025, 7, d.val⟩ = art20_deadline ⟨2025, 7, d.val⟩ ↔ d.val ≤ 16) := by
  decide

/-! ### Art. 22 and 25: conselho de fundadores and conselho consultivo -/

/-- Source: DL 38/2005 [anexo] art. 22 n.º 1 (vigor 2023-01-03). Two ordinary meetings a year. -/
def art22_ordinaryPerYear : Nat := 2

/-- Source: DL 38/2005 [anexo] art. 22 n.º 1 (vigor 2023-01-03). Extraordinary meeting convened by the president of the
conselho diretivo on his own initiative, by at least one third of the members, or at the fiscal único's request. -/
def art22_extraordinaryCall (members requesters : Nat) (presidentInitiative fiscalRequest : Bool) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters) || fiscalRequest

/-- Source: DL 38/2005 [anexo] art. 22 n.º 4 (vigor 2023-01-03). Quorum: at least half the members at first call, any
number at second call. -/
def art22_quorum (members present : Nat) (secondCall : Bool) : Bool :=
  secondCall || decide (members ≤ 2 * present)

/-- Source: DL 38/2005 [anexo] art. 22 n.º 2 n.º 4 (vigor 2023-01-03). Adopted by majority of members present. -/
def art22_adopted (members present yes : Nat) (secondCall : Bool) : Bool :=
  art22_quorum members present secondCall && decide (present < 2 * yes)

/-- Source: DL 38/2005 [anexo] art. 25 n.º 1 (vigor 2023-01-03). At least two ordinary meetings a year. -/
def art25_minOrdinaryPerYear : Nat := 2

/-- Source: DL 38/2005 [anexo] art. 25 n.º 1 (vigor 2023-01-03). Extraordinary meeting convened by its president on his
own initiative, at the conselho diretivo's request, or at the request of at least one third of the members. -/
def art25_extraordinaryCall (members requesters : Nat) (presidentInitiative cdRequest : Bool) : Bool :=
  presidentInitiative || cdRequest || decide (members ≤ 3 * requesters)

/-- Source: DL 38/2005 [anexo] art. 25 n.º 2 n.º 3 (vigor 2023-01-03). Majority of those present; quorum half the
members at first call, any number at second call (same rule as art. 22). -/
def art25_adopted (members present yes : Nat) (secondCall : Bool) : Bool :=
  art22_adopted members present yes secondCall

/-- Source: DL 38/2005 [anexo] art. 25 n.º 5 (vigor 2023-01-03). Membership of the conselho consultivo is not
remunerated. -/
def art25_remuneration : Cents := 0

/-- At second call one member can adopt a deliberation. -/
theorem art22_second_call_single_member (members : Nat) : art22_adopted members 1 1 true = true := by
  simp [art22_adopted, art22_quorum]

/-- Art. 16 (votes cast) and art. 22 (members present) differ: 1 for, 0 against, 2 abstentions. -/
theorem art16_vs_art22_majority_differ :
    art16_adopted 3 1 0 .abstained = true ∧ art22_adopted 4 3 1 false = false := by decide

/-! ### Art. 32: first mandate (spent) -/

/-- Publication of DL 38/2005 (DB header: Diário da República n.º 34/2005, 2005-02-17). -/
def publication : Date := ⟨2005, 2, 17⟩

/-- Source: DL 38/2005 [anexo] art. 32 n.º 1 (vigor 2023-01-03). The president is designated within 30 days of
publication. -/
def art32_designationDeadline : Date := publication.addDays 30

/-- Source: DL 38/2005 [anexo] art. 32 n.º 2 n.º 3 (vigor 2023-01-03). First meeting of the conselho de fundadores (and
diligences for the other designations) within 15 days of the president's appointment dispatch. -/
def art32_firstMeetingDeadline (dispatch : Date) : Date := dispatch.addDays 15

/-- If the president was designated on the last day, the first meeting was due by 2005-04-03. -/
theorem art32_latest_first_meeting :
    art32_designationDeadline = ⟨2005, 3, 19⟩ ∧
    art32_firstMeetingDeadline art32_designationDeadline = ⟨2005, 4, 3⟩ := by decide +kernel

end Law.Acts.DL_38_2005.P007
