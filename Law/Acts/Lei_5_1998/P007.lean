import Law.Common

/-!
# Lei n.º 5/98 (Lei Orgânica do Banco de Portugal, annex) — batch 007

## Articles formalized
Context `anexo2`: 5 (legal reserve), 10 (coima frames), 19 (exceptions to the ban on State
financing), 27 (designation of the board: blackout periods, gender balance, cooling-off, incompatibilities, mid-term
designation as governor), 30 (governor's emergency competence), 33 (board composition, term, removal, cessation),
36 (board meetings, quorum, majority), 42 (audit council term), 44 (audit council meetings, quorum, pay),
47 (consultative council composition and term), 52 (budget deadline), 53 (result and its distribution),
54 (annual accounts deadlines, tacit approval, publication).
Triaged: art. 65 (superseded, spent on 2002-02-28). See `results/triage/Lei_5_1998_007.jsonl`.

## Modelling choices and readings
* Money in cents; shares in milli-percent (`Law.Rate`), amounts as `Law.scaled` (units of 10⁻⁵ cent), never rounded,
  because the statute does not say how to round.
* Art. 5 / 53: the result may be negative (a loss); "transferência de 10% do resultado" is only applied to a positive
  result (`legalReserveTransfer` is 0 for a loss). This is a reading; the text does not address losses.
* Art. 10 n.º 1: the offences are identified only by the provision infringed (art. 8 n.º 1, art. 8 n.º 2,
  art. 9 n.º 1 to 3); "quando não integrem infracção criminal" is a `Bool` input.
* Art. 19 c): "na parte em que o seu montante não exceda 10%" is read as a partial exemption: the part of the holding up
  to 10% of the coins in circulation is exempt; the excess stays under art. 18.
* Art. 27 n.º 5 and 8: "seis meses anteriores" / "três anos anteriores" are computed by calendar subtraction (same day,
  clamped to the month's last day). Window ends: the six-month window runs up to the end of the legislature
  (exclusive); the election window runs from the convocation/dismissal to the investiture (both inclusive).
* Art. 27 n.º 6: "40 % ... arredondada ... à unidade mais próxima" is `(4n + 5) / 10`; a tie (x,5) never occurs
  (`gender_quota_never_tie`), so the rounding rule is unambiguous.
* Art. 27 n.º 10 / art. 33 n.º 2: mandates are counted in months (60 = five years); any finer unit gives the same result.
* Art. 36 / 44: "maioria de votos dos membros presentes, não sendo permitidas abstenções": every present member votes,
  and a proposal passes when votes for exceed votes against. Ties are not resolved by art. 36 itself (not modelled).
* Art. 54 n.º 2: tacit approval on the 30th day after receipt, unless a ministerial decision came earlier.

## Findings
* `governor_midterm_impossible`: depends on the reading. By art. 27 n.º 10 a member of the board may
  be designated governor «pelo período remanescente do mandato inicial, não podendo, no caso da
  designação para as funções de governador, este período ser inferior a cinco anos». The mandate is
  of five years (art. 33 n.º 2).
  - «este período» is the remaining one: as soon as any time of the mandate has elapsed it is under
    five years, and the designation «No decurso dos respetivos mandatos» is never possible;
  - the final part is the special rule for the governor, whose period is extended to at least five
    years: the designation is possible. No defect.

## Left out
Art. 5 n.º 2, 33 n.º 4 and 5, 44 n.º 4, 47 n.º 3 and 4, 54 n.º 4 to 7 (competence, procedure, non-subjection to other
regimes); art. 27 n.º 1 to 4 and 7 (qualities, procedure, independence) are encoded only as `Bool` inputs where they
condition a designation. Art. 10 n.º 4 and 5 (competence, subsidiary RGCO).
-/

namespace Law.Acts.Lei_5_1998.P007

open Law

/-! ## Calendar helpers -/

/-- Same day `n` months earlier, clamped to the last day of that month. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - n
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years earlier, clamped to the last day of that month. -/
def subYears (t : Date) (n : Nat) : Date := subMonths t (12 * n)

/-! ## Art. 5 and 53 — result of the year and its distribution -/

/-- Source: Lei 5/1998 [anexo2] art. 53 n.º 1 (vigor 2004-03-11). Result of the year: income and other profits minus
operating costs, provisions/special gold reserve, special pension-fund allocations and extraordinary losses. -/
def yearResult (income operating provisions pensionFund extraordinary : Cents) : Cents :=
  income - (operating + provisions + pensionFund + extraordinary)

/-- Source: Lei 5/1998 [anexo2] art. 5 n.º 1 (vigor 1900-01-01). The legal reserve (no ceiling) receives 10% of each
year's result computed under art. 53 (applied only to a positive result; units 10⁻⁵ cent). -/
def legalReserveTransfer (result : Cents) : Int :=
  if result > 0 then scaled result 10000 else 0

/-- Distribution of a positive result. -/
structure Distribution where
  legalReserve : Int
  otherReserves : Int
  remainder : Int
  deriving Repr

/-- Source: Lei 5/1998 [anexo2] art. 53 n.º 2 (vigor 2004-03-11). 10% to the legal reserve, 10% to other reserves
the board decides, the rest to the State as dividends or to other reserves (approved by the Finance Minister on the
board's proposal). Units 10⁻⁵ cent. -/
def distribute (result : Cents) : Distribution :=
  { legalReserve := scaled result 10000
    otherReserves := scaled result 10000
    remainder := scaled result 100000 - 2 * scaled result 10000 }

/-- Art. 53 n.º 2 c) "remanescente" is the remainder: the three parts add up to the whole result. -/
theorem distribute_total (r : Cents) :
    (distribute r).legalReserve + (distribute r).otherReserves + (distribute r).remainder = scaled r 100000 := by
  simp only [distribute]; omega

/-- The remainder is exactly 80% of the result. -/
theorem distribute_remainder (r : Cents) : (distribute r).remainder = scaled r 80000 := by
  simp only [distribute, scaled]; omega

/-- Art. 5 n.º 1 and art. 53 n.º 2 a) agree on the legal reserve share for every positive result. -/
theorem art5_agrees_art53 (r : Cents) (h : r > 0) : legalReserveTransfer r = (distribute r).legalReserve := by
  simp [legalReserveTransfer, distribute, h]

/-! ## Art. 10 — coimas -/

/-- The offences of art. 10 n.º 1, by the provision infringed. -/
inductive Offence
  | art8n1   -- retention of counterfeit notes/coins by credit institutions
  | art8n2   -- same, other entities doing manual exchange
  | art9n1to3
  deriving DecidableEq, Repr

/-- Kind of agent. -/
inductive Agent
  | natural
  | legal
  deriving DecidableEq, Repr

/-- Coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: Lei 5/1998 [anexo2] art. 10 n.º 1 a) b) c) (vigor 2004-03-11). Coima frames by offence and agent
(natural / legal person), in cents. -/
def frame : Offence → Agent → Frame
  | .art8n1, .natural => ⟨150000, 350000⟩
  | .art8n1, .legal => ⟨300000, 3500000⟩
  | .art8n2, .natural => ⟨100000, 300000⟩
  | .art8n2, .legal => ⟨250000, 2500000⟩
  | .art9n1to3, .natural => ⟨200000, 350000⟩
  | .art9n1to3, .legal => ⟨300000, 3000000⟩

/-- Source: Lei 5/1998 [anexo2] art. 10 n.º 1 and 3 (vigor 2004-03-11). The conduct is a contra-ordenação only when it
is not a criminal offence; attempt and negligence are punishable, so neither excludes it. -/
def isContraordenacao (_offence : Offence) (isCrime _attempt _negligent : Bool) : Bool := !isCrime

/-- Source: Lei 5/1998 [anexo2] art. 10 n.º 1 (vigor 2004-03-11). A coima is lawful when within the frame. -/
def coimaLawful (o : Offence) (a : Agent) (amount : Cents) : Bool :=
  (frame o a).min ≤ amount && amount ≤ (frame o a).max

/-- Source: Lei 5/1998 [anexo2] art. 10 n.º 2 (vigor 2004-03-11). When a natural person commits the offence as an
employee, organ member or representative, the employer / legal person / principal may be held liable cumulatively. -/
def principalMayBeLiable (agent : Agent) (actedAsEmployeeOrganOrRepresentative : Bool) : Bool :=
  agent == .natural && actedAsEmployeeOrganOrRepresentative

/-- Every frame is well formed; the legal-person frame never starts below, and always ends above, the natural-person
frame. -/
theorem frames_ordered : ∀ o : Offence,
    (frame o .natural).min < (frame o .natural).max ∧ (frame o .legal).min < (frame o .legal).max ∧
    (frame o .natural).min ≤ (frame o .legal).min ∧ (frame o .natural).max < (frame o .legal).max := by
  intro o; cases o <;> decide

/-- The natural- and legal-person frames overlap for every offence: the same amount can be lawful for both. -/
theorem frames_overlap : ∀ o : Offence, coimaLawful o .natural (frame o .natural).max = true ∧
    coimaLawful o .legal (frame o .natural).max = true := by
  intro o; cases o <;> decide

/-! ## Art. 19 — exceptions to the ban on State financing (art. 18) -/

/-- Source: Lei 5/1998 [anexo2] art. 19 a) b) (vigor 1900-01-01). Art. 18 does not apply to credit institutions and
financial companies (even if publicly owned) nor to financing the State's obligations to the IMF. -/
def wholeExempt (beneficiaryIsCreditOrFinancialInstitution financesImfObligations : Bool) : Bool :=
  beneficiaryIsCreditOrFinancialInstitution || financesImfObligations

/-- Source: Lei 5/1998 [anexo2] art. 19 c) (vigor 1900-01-01). Part of the Bank's holding of State coins credited to
the State that is exempt: up to 10% of the coins in circulation (units 10⁻⁵ cent). -/
def exemptCoinHolding (holding circulation : Cents) : Int :=
  min (holding * 100000) (scaled circulation 10000)

/-- The part of the coin holding that remains under art. 18 (units 10⁻⁵ cent). -/
def coinHoldingUnderArt18 (holding circulation : Cents) : Int :=
  holding * 100000 - exemptCoinHolding holding circulation

/-- A holding up to 10% of circulation is wholly exempt; above it, exactly the excess is caught. -/
theorem coin_excess (h c : Cents) :
    coinHoldingUnderArt18 h c = max 0 (h * 100000 - c * 10000) := by
  simp only [coinHoldingUnderArt18, exemptCoinHolding, scaled]; omega

/-! ## Art. 27 — designation of the board of directors -/

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 5 (vigor 2021-01-01). A designation or proposal is barred in the six months
before the end of the legislature, and between the calling of elections (or the Government's dismissal) and the
parliamentary investiture of the new Government. `electionWindow` is that interval, if any. -/
def designationBarred (date legislatureEnd : Date) (electionWindow : Option (Date × Date)) : Bool :=
  (decide (subMonths legislatureEnd 6 ≤ date) && decide (date < legislatureEnd)) ||
  match electionWindow with
  | some (start, investiture) => decide (start ≤ date) && decide (date ≤ investiture)
  | none => false

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 6 (vigor 2021-01-01). Minimum number of board members of each sex: 40% of
the board, rounded to the nearest unit. -/
def minPerSex (boardSize : Nat) : Nat := (4 * boardSize + 5) / 10

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 6 (vigor 2021-01-01). The designation respects the 40% minimum for each
sex. -/
def genderBalanced (women men : Nat) : Bool :=
  decide (minPerSex (women + men) ≤ women) && decide (minPerSex (women + men) ≤ men)

/-- 40% of a whole number of members never ends in exactly ,5, so "à unidade mais próxima" never needs a tie rule. -/
theorem gender_quota_never_tie (n : Nat) : (4 * n) % 10 ≠ 5 := by omega

/-- The quota is always satisfiable: twice the minimum never exceeds the board size. -/
theorem gender_quota_feasible (n : Nat) : 2 * minPerSex n ≤ n := by
  simp only [minPerSex]; omega

/-- For the board sizes allowed by art. 33 n.º 1 (5 to 8 members) the minimum is 2, 2, 3, 3. -/
theorem gender_quota_board_sizes :
    minPerSex 5 = 2 ∧ minPerSex 6 = 2 ∧ minPerSex 7 = 3 ∧ minPerSex 8 = 3 := by decide

/-- Sector of a prior link, for art. 27 n.º 8. -/
inductive Sector
  | supervised       -- supervised by BdP, or in whose supervision BdP takes part in the SSM, or their group
  | auditConsulting  -- audit or consulting firm
  | other
  deriving DecidableEq, Repr

/-- Kind of prior link. -/
inductive LinkKind
  | organMember
  | activity
  | services
  | shareholding (share : Rate)  -- share of the share capital, milli-percent
  deriving DecidableEq, Repr

/-- A prior link of a candidate, with its last day (or still current). -/
structure Link where
  sector : Sector
  kind : LinkKind
  lastDay : Date
  deriving Repr

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 8 a) b) (vigor 2021-01-01). A link disqualifies when it is with a
supervised entity (or its group) or an audit/consulting firm, is an organ seat, an activity, services (paid or not) or
a shareholding of at least 2%, and existed in the three years before the designation or at the designation. -/
def linkDisqualifies (designation : Date) (l : Link) : Bool :=
  l.sector != .other &&
  (match l.kind with
   | .shareholding s => decide (2000 ≤ s)
   | _ => true) &&
  decide (subYears designation 3 ≤ l.lastDay)

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 8 (vigor 2021-01-01). The candidate may be designated only if no link
disqualifies. -/
def eligible (designation : Date) (links : List Link) : Bool :=
  !links.any (linkDisqualifies designation)

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 9 (vigor 2021-01-01). A former member may be designated again to the board
once the time since cessation is at least the time of effective exercise (days). -/
def redesignationAllowed (effectiveServiceDays daysSinceCessation : Nat) : Bool :=
  decide (effectiveServiceDays ≤ daysSinceCessation)

/-- Source: Lei 5/1998 [anexo2] art. 33 n.º 2 (vigor 2007-02-21). Mandate of a board member, in months (five years). -/
def boardMandateMonths : Nat := 60

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 10 (vigor 2021-01-01). A member designated governor during the mandate
serves the remaining period of the initial mandate, which, for the governor, may not be under five years. Returns
whether the designation is possible after `elapsed` months of the initial mandate. -/
def governorMidtermAllowed (elapsed : Nat) : Bool :=
  decide (elapsed < boardMandateMonths) && decide (60 ≤ boardMandateMonths - elapsed)

/-- Source: Lei 5/1998 [anexo2] art. 27 n.º 10 (vigor 2021-01-01). A director designated vice-governor during the
mandate serves the remaining period; no minimum applies. -/
def viceGovernorMidtermAllowed (elapsed : Nat) : Bool := decide (elapsed < boardMandateMonths)

/-- Finding that depends on the reading: if «este período» in art. 27 n.º 10 is the remaining one,
once any time of the five-year mandate has elapsed it is under five years, so nobody can be
designated governor during a mandate. No defect if the governor's period is extended to at least
five years. -/
theorem governor_midterm_impossible (elapsed : Nat) (h : 0 < elapsed) :
    governorMidtermAllowed elapsed = false := by
  simp only [governorMidtermAllowed, boardMandateMonths]
  cases h1 : decide (elapsed < 60) <;> cases h2 : decide (60 ≤ 60 - elapsed) <;> simp_all <;> omega

/-- By contrast, the vice-governor branch is usable at every point of the mandate. -/
theorem vice_midterm_possible (elapsed : Nat) (h : elapsed < 60) : viceGovernorMidtermAllowed elapsed = true := by
  simp [viceGovernorMidtermAllowed, boardMandateMonths, h]

/-! ## Art. 30 — governor's emergency competence -/

/-- Source: Lei 5/1998 [anexo2] art. 30 n.º 1 (vigor 1900-01-01). The governor may alone perform an act of the
board's competence when serious interests of the country or the Bank are at risk and the board cannot meet (urgency,
lack of quorum or other justified reason). -/
def governorMayActAlone (seriousInterestsAtRisk boardCannotMeet actInBoardCompetence : Bool) : Bool :=
  seriousInterestsAtRisk && boardCannotMeet && actInBoardCompetence

/-- Source: Lei 5/1998 [anexo2] art. 30 n.º 2 (vigor 1900-01-01). Towards third parties, the governor's signature
invoking n.º 1 creates a presumption that the board could not meet. -/
def presumedBoardCannotMeet (signedByGovernorInvokingArt30 : Bool) : Bool := signedByGovernorInvokingArt30

/-! ## Art. 33 — board composition and mandate -/

/-- Source: Lei 5/1998 [anexo2] art. 33 n.º 1 (vigor 2007-02-21). The board is the governor, one or two
vice-governors and three to five directors. -/
def boardCompositionValid (viceGovernors directors : Nat) : Bool :=
  decide (1 ≤ viceGovernors ∧ viceGovernors ≤ 2) && decide (3 ≤ directors ∧ directors ≤ 5)

/-- Board size (governor included). -/
def boardSize (viceGovernors directors : Nat) : Nat := 1 + viceGovernors + directors

theorem board_size_range (v d : Nat) (h : boardCompositionValid v d = true) :
    5 ≤ boardSize v d ∧ boardSize v d ≤ 8 := by
  simp [boardCompositionValid, boardSize] at *; omega

/-- Source: Lei 5/1998 [anexo2] art. 33 n.º 2 (vigor 2007-02-21). Five-year mandate, renewable once for an equal
period by Council of Ministers resolution: a renewal is allowed only for a first mandate. -/
def boardRenewalAllowed (mandatesServed : Nat) (resolutionOfCouncilOfMinisters : Bool) : Bool :=
  mandatesServed == 1 && resolutionOfCouncilOfMinisters

/-- Maximum consecutive service under art. 33 n.º 2 (months): two mandates. -/
def boardMaxConsecutiveMonths : Nat := 2 * boardMandateMonths

/-- Source: Lei 5/1998 [anexo2] art. 33 n.º 3 (vigor 2007-02-21). Members cannot be removed unless one of the
circumstances of art. 14(2) of the ESCB/ECB Statute occurs. -/
def removalLawful (escbArt14n2Ground : Bool) : Bool := escbArt14n2Ground

/-- Source: Lei 5/1998 [anexo2] art. 33 n.º 6 (vigor 2007-02-21). Other causes of cessation. -/
inductive CessationCause
  | endOfMandate
  | permanentIncapacity
  | resignation
  | incompatibility
  | removal  -- n.º 3 and 4
  deriving DecidableEq, Repr

/-! ## Art. 36 — board meetings and deliberations -/

/-- Source: Lei 5/1998 [anexo2] art. 36 n.º 3 (vigor 1900-01-01). Members impeded by service outside the seat or by
illness are not counted as in office. -/
def membersInOffice (members impededByServiceOrIllness : Nat) : Nat := members - impededByServiceOrIllness

/-- Source: Lei 5/1998 [anexo2] art. 36 n.º 2 (vigor 1900-01-01). Quorum: absolute majority of the members in office
(more than half). -/
def boardQuorum (inOffice present : Nat) : Bool := decide (inOffice < 2 * present)

/-- Source: Lei 5/1998 [anexo2] art. 36 n.º 4 (vigor 1900-01-01). A deliberation passes by majority of the votes of
those present, abstentions not allowed (every present member votes for or against). -/
def boardPasses (present votesFor votesAgainst : Nat) : Bool :=
  votesFor + votesAgainst == present && decide (votesAgainst < votesFor)

/-- Source: Lei 5/1998 [anexo2] art. 36 n.º 1 a) (vigor 1900-01-01). Ordinary meetings at least weekly, unless a
contrary deliberation proposed by the governor is accepted unanimously by the members in office. -/
def weeklyMeetingRequired (governorProposedOtherwise : Bool) (inOffice votesForProposal : Nat) : Bool :=
  !(governorProposedOtherwise && votesForProposal == inOffice)

/-- With no abstentions, passing needs strictly more than half of those present. -/
theorem board_passes_majority (p f a : Nat) (h : boardPasses p f a = true) : p < 2 * f := by
  simp [boardPasses] at h; omega

/-! ## Art. 41, 42, 44 — audit council -/

/-- Source: Lei 5/1998 [anexo2] art. 41 n.º 1 (vigor 2007-02-21). The audit council has three members. -/
def auditCouncilSize : Nat := 3

/-- Source: Lei 5/1998 [anexo2] art. 42 n.º 1 (vigor 2007-02-21). Three-year mandate (months), renewable once for an
equal period by decision of the Finance Minister. -/
def auditMandateMonths : Nat := 36

/-- Source: Lei 5/1998 [anexo2] art. 42 n.º 1 (vigor 2007-02-21). Renewal allowed only for a first mandate. -/
def auditRenewalAllowed (mandatesServed : Nat) (ministerDecision : Bool) : Bool :=
  mandatesServed == 1 && ministerDecision

/-- Source: Lei 5/1998 [anexo2] art. 44 n.º 2 (vigor 2007-02-21). Quorum: absolute majority of members in office. -/
def auditQuorum (inOffice present : Nat) : Bool := decide (inOffice < 2 * present)

/-- Source: Lei 5/1998 [anexo2] art. 44 n.º 3 (vigor 2007-02-21). Majority of votes of those present, no abstentions. -/
def auditPasses (present votesFor votesAgainst : Nat) : Bool :=
  votesFor + votesAgainst == present && decide (votesAgainst < votesFor)

/-- Source: Lei 5/1998 [anexo2] art. 44 n.º 5 (vigor 2007-02-21). Monthly pay fixed by the Finance Minister, with no
variable component. -/
def auditPayLawful (fixedByFinanceMinister hasVariableComponent : Bool) : Bool :=
  fixedByFinanceMinister && !hasVariableComponent

/-- With the full three-member council in office, two present members make a quorum and one does not. -/
theorem audit_quorum_two : auditQuorum auditCouncilSize 2 = true ∧ auditQuorum auditCouncilSize 1 = false := by
  decide

/-! ## Art. 47 — consultative council -/

/-- Source: Lei 5/1998 [anexo2] art. 47 n.º 1 (vigor 2007-02-21). Members: the governor (chair), the vice-governors,
the former governors, four personalities, the APB president, the IGCP president, one representative of each
Autonomous Region (two) and the audit council president. -/
def consultativeCouncilSize (viceGovernors formerGovernors : Nat) : Nat :=
  1 + viceGovernors + formerGovernors + 4 + 1 + 1 + 2 + 1

/-- Source: Lei 5/1998 [anexo2] art. 47 n.º 2 (vigor 2007-02-21). The four personalities serve three years (months),
renewable once for an equal period. -/
def consultativeMandateMonths : Nat := 36

/-- Source: Lei 5/1998 [anexo2] art. 47 n.º 2 (vigor 2007-02-21). Renewal allowed only for a first mandate. -/
def consultativeRenewalAllowed (mandatesServed : Nat) : Bool := mandatesServed == 1

/-! ## Art. 52 and 54 — budget and annual accounts -/

/-- Source: Lei 5/1998 [anexo2] art. 52 n.º 2 (vigor 1900-01-01). The operating budget for year `y` must reach the
Finance Minister by 30 November of the previous year. -/
def budgetDeadline (y : Nat) : Date := ⟨y - 1, 11, 30⟩

def budgetOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ budgetDeadline y)

/-- Source: Lei 5/1998 [anexo2] art. 54 n.º 1 (vigor 1900-01-01). Report, balance sheet and accounts for year `y`
(as at its last day) are sent to the Finance Minister by 31 March of year `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Lei 5/1998 [anexo2] art. 54 n.º 2 (vigor 1900-01-01). Approval date: the minister's decision, if it came
before the 30th day after receipt; otherwise tacit approval on that day. A refusal is `some (d, false)`. -/
def approvalDate (received : Date) (decision : Option (Date × Bool)) : Option Date :=
  let tacit := received.addDays 30
  match decision with
  | some (d, approved) => if d < tacit then (if approved then some d else none) else some tacit
  | none => some tacit

/-- Source: Lei 5/1998 [anexo2] art. 54 n.º 3 (vigor 1900-01-01). Publication in the Diário da República within 30
days of approval. -/
def publicationDeadline (approved : Date) : Date := approved.addDays 30

/-- A ministerial decision given on or after the 30th day comes too late: the accounts are already tacitly approved
on that day, whatever the decision says. -/
theorem late_decision_irrelevant (r d : Date) (b : Bool) (h : ¬ d < r.addDays 30) :
    approvalDate r (some (d, b)) = approvalDate r none := by
  simp [approvalDate, h]

/-- Example: accounts received on 31 March 2025 with no decision must be published by 30 May 2025. -/
example : (approvalDate ⟨2025, 3, 31⟩ none).map publicationDeadline = some ⟨2025, 5, 30⟩ := by decide +kernel

end Law.Acts.Lei_5_1998.P007
