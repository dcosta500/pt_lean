import Law.Common

/-!
# DL 335/1998 — transformation of the Administração dos Portos do Douro e Leixões into APDL, S. A., batch 007

## Articles formalized
[decreto] 10 (capital adjusted by valuation + IGF report, 180-day valuation deadline with ministerial extension,
joint approval of the valuation), 13 (documents to the Ministers ≥ 30 days before the annual AG, quarterly
reports of the fiscal único), 14 (first AG within 30 days of entry into force; interim mandate of the old
organs until the election), 24 (statutes approved; effect on third parties without registration, fee-free
registration within 90 days; later amendments effective on deed + registration), 25 (entry into force 30 days
after publication).
[anexo] 7 (AG meeting triggers, 5 % requisition threshold, 3-year mesa term, 30-day notice by registered letter,
51 % quorum for elections), 8 (AG competences; authorisation above 10 % of share capital), 9 (board of a chair and
1–3 members, finance-designated member's veto above 1 % of net assets, 3-year term, ≤ 3 consecutive renewals,
substitution of the chair), 14 (weekly meetings, extraordinary meetings, majority quorum, absolute majority with
casting vote, > 2 unjustified absences a year = definitive absence), 15 (supervisory board 1+2+1 and an outside
ROC, 3-year term), 20 (≥ 10 % to legal reserve until the legal amount, dividend by majority, profit-sharing ≤ 10 %).

## Modelling choices and readings
* Dates use `Law.Date`; "N dias após" = `addDays N` (calendar days). Entry into force (art. 25) is computed from
  the publication date 1998-11-03 shown in the DB header: 1998-12-03.
* "pelo menos 30 dias antes" / "antecedência mínima de 30 dias": the sending day plus 30 days must not be after
  the meeting day (`toDays` arithmetic).
* Percentages are kept exact by cross-multiplication; shareholdings are given in `Rate` (milli-percent).
* "exceda o correspondente a 10 %" / "superior a 1 %": strict inequality.
* Anexo art. 9 n.º 1 "um presidente e até três vogais, sendo um destes designado … pelo membro do Governo
  responsável pela área das finanças": since one of the vogais must exist to be so designated, we read the
  number of vogais as 1–3 (board of 2–4).
* Anexo art. 14 n.º 3 "voto de qualidade": on a tie among votes cast, the side the chair (or substitute) voted
  for wins.
* Anexo art. 14 n.º 5 "mais de duas reuniões … por ano": three or more unjustified absences in a year.
* Anexo art. 20 n.º 1 a): the reserve contribution must be at least 10 % of the profit unless a smaller amount
  already brings the reserve to the legally required amount (that amount is an input: it is set by commercial law,
  not by this article).
* Judgment calls (ministerial justification of an extension, "julgarem necessário", "volume dos resultados o
  justifique", "justificação aceite") are `Bool` inputs.

## Notes (not findings)
* Decreto arts. 10 n.º 2, 14 n.º 1 and 24 n.º 2 are transitional deadlines running from 1998-12-03; all expired
  in 1999. They are still encoded because each is a dated rule.
* Anexo art. 7 n.º 1 in the DB reads "reúne uma vez por ano … quando a sua convocação for requerida": a
  connective ("e") is evidently missing; we read the triggers disjunctively (annual accounts meeting, or
  requisition, or board / fiscal council). Drafting slip, no change of rule.
* Decreto art. 13 n.º 1 names "Ministros das Finanças e do Equipamento, do Planeamento da Administração do
  Território" (missing "e"), same ministers as n.º 2. Slip only.
* Anexo art. 14 n.º 1: with a board of chair + one vogal, "solicitação de dois dos restantes membros" cannot be
  met (`extraordinary_request_unreachable_small_board`); harmless since the board meets weekly anyway.
* Anexo art. 14 n.º 3 with a two-member board: the casting vote lets the chair carry any contested matter alone
  (`two_member_board_chair_decides`). A consequence of the design, not a contradiction.

## Findings
None.

## Left out
Anexo art. 8 a)–f), h), i) and n.º 1 are bare allocations of competence (only g) carries a threshold).
Anexo art. 9 n.º 3 (substitute named by the chair) is encoded only as an input. The content of the IGF report
(decreto art. 10 n.º 1) and the CSC rules referred to are not modelled.
-/

namespace Law.Acts.DL_335_1998.P007

open Law

/-! ## Decreto -/

/-- Publication date of DL 335/98 (DR n.º 254/1998, Série I-A, 1998-11-03), from the DB header. -/
def publication : Date := ⟨1998, 11, 3⟩

/-- Source: DL 335/1998 [decreto] art. 25 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨1998, 12, 3⟩ := by decide +kernel

/-- Source: DL 335/1998 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The first AG must meet within 30 days of entry into force. -/
def firstAGDeadline : Date := entryIntoForce.addDays 30

def firstAGTimely (meeting : Date) : Bool := decide (meeting ≤ firstAGDeadline)

theorem firstAGDeadline_eq : firstAGDeadline = ⟨1999, 1, 2⟩ := by decide +kernel

/-- Source: DL 335/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The former board members and the ROC of the
former supervisory committee keep their powers until the new corporate bodies are elected (`none` = no election yet). -/
def interimOrgansInOffice (today : Date) (election : Option Date) : Bool :=
  match election with
  | none => true
  | some e => decide (today < e)

/-- Source: DL 335/1998 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Valuation deadline: 180 days after entry into
force, plus any extension the Minister of Finance considers justified. -/
def valuationDeadline (extensionDays : Nat) (ministerJustifies : Bool) : Date :=
  entryIntoForce.addDays (180 + if ministerJustifies then extensionDays else 0)

theorem valuationDeadline_base : valuationDeadline 0 false = ⟨1999, 6, 1⟩ := by decide +kernel

/-- An unjustified extension never moves the deadline. -/
theorem valuationDeadline_unjustified (k : Nat) : valuationDeadline k false = valuationDeadline 0 false := rfl

/-- Source: DL 335/1998 [decreto] art. 10 n.º 1 e n.º 3 (vigor 1900-01-01). The share capital is altered by the
result of the valuation (made by an entity designated by both Ministers and approved by both) and of the IGF report
on the 1997 accounts, with no formality other than registration. -/
structure CapitalChange where
  valuerDesignatedByBothMinisters : Bool
  approvedByFinance : Bool
  approvedByEquipment : Bool
  registered : Bool

/-- Source: DL 335/1998 [decreto] art. 10 n.º 1 e n.º 3 (vigor 1900-01-01). Conditions for the capital change to take effect. -/
def capitalChangeEffective (c : CapitalChange) : Bool :=
  c.valuerDesignatedByBothMinisters && c.approvedByFinance && c.approvedByEquipment && c.registered

/-- Source: DL 335/1998 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Management report, accounts and supporting
elements must reach the two Ministers at least 30 days before the annual AG. -/
def accountsSentInTime (sent agm : Date) : Bool := decide (sent.toDays + 30 ≤ agm.toDays)

/-- Source: DL 335/1998 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The fiscal único reports to both Ministers every quarter. -/
def fiscalReportsCompliant (reportSentInQuarter : Fin 4 → Bool) : Bool :=
  reportSentInQuarter 0 && reportSentInQuarter 1 && reportSentInQuarter 2 && reportSentInQuarter 3

/-- Source: DL 335/1998 [decreto] art. 24 n.º 2 (vigor 2015-01-01). Registration of the transformation, on request
and free of fees, within 90 days of entry into force. -/
def registrationDeadline : Date := entryIntoForce.addDays 90

/-- Source: DL 335/1998 [decreto] art. 24 n.º 2 (vigor 2015-01-01). Fees and emoluments for that registration (none). -/
def registrationFee : Cents := 0

/-- Source: DL 335/1998 [decreto] art. 24 n.º 2 (vigor 2015-01-01). The transformation and statutes bind third
parties regardless of registration. -/
def effectiveAgainstThirdParties (_registered : Bool) : Bool := true

theorem registrationDeadline_eq : registrationDeadline = ⟨1999, 3, 3⟩ := by decide +kernel

/-- Source: DL 335/1998 [decreto] art. 24 n.º 3 (vigor 2015-01-01). Later amendments to the statutes take full
effect when deliberated per the statutes and commercial law, reduced to public deed and registered. -/
def statuteAmendmentEffective (deliberatedPerStatutes compliesCommercialLaw publicDeed registered : Bool) : Bool :=
  deliberatedPerStatutes && compliesCommercialLaw && publicDeed && registered

/-! ## Anexo (statutes of APDL, S. A.) -/

/-- Source: DL 335/1998 [anexo] art. 7 n.º 1 (vigor 2015-01-01). Shareholders requesting an AG must hold at least 5 % of the capital (milli-percent). -/
def requisitionThresholdMet (holding : Rate) : Bool := decide (holding ≥ 5000)

/-- Source: DL 335/1998 [anexo] art. 7 n.º 1 (vigor 2015-01-01). The AG meets for the annual accounts, on a
qualifying requisition, or when the board or the fiscal council deems it necessary. -/
def agmMustMeet (annualAccounts : Bool) (requisitionHolding : Option Rate)
    (boardDeems fiscalCouncilDeems : Bool) : Bool :=
  annualAccounts || (match requisitionHolding with | some h => requisitionThresholdMet h | none => false)
    || boardDeems || fiscalCouncilDeems

/-- Source: DL 335/1998 [anexo] art. 7 n.º 2 (vigor 2015-01-01). Term of the mesa (chair and secretary), in years. -/
def mesaTermYears : Nat := 3

/-- Source: DL 335/1998 [anexo] art. 7 n.º 3 (vigor 2015-01-01). Valid convocation: registered letter, agenda
stated, at least 30 days in advance. -/
def convocationValid (sent meeting : Date) (registeredLetter agendaStated : Bool) : Bool :=
  registeredLetter && agendaStated && decide (sent.toDays + 30 ≤ meeting.toDays)

/-- Source: DL 335/1998 [anexo] art. 7 n.º 4 (vigor 2015-01-01). An electoral AG needs shareholders with at least 51 % of the capital present or represented. -/
def electionQuorum (present : Rate) : Bool := decide (present ≥ 51000)

/-- A shareholder able to requisition alone may still be unable to block the election quorum: the two thresholds
leave a band (5 %–49 %) where a holder can call an AG but its absence does not defeat the quorum. -/
theorem requisition_without_blocking :
    requisitionThresholdMet 5000 = true ∧ electionQuorum (100000 - 5000) = true := by decide

/-- Source: DL 335/1998 [anexo] art. 8 n.º 2 g) (vigor 2015-01-01). Acquisition/disposal of real estate or
investments needs AG authorisation when the value exceeds 10 % of the share capital. -/
def needsAGAuthorisation (value shareCapital : Cents) : Bool := decide (value * 10 > shareCapital)

theorem needsAGAuthorisation_mono (v w c : Cents) (h : v ≤ w) :
    needsAGAuthorisation v c = true → needsAGAuthorisation w c = true := by
  unfold needsAGAuthorisation Cents at *; simp only [decide_eq_true_eq]; omega

/-- Source: DL 335/1998 [anexo] art. 9 n.º 1 (vigor 2015-01-01). Board: a chair and one to three vogais (one of them designated by the Finance member of Government). -/
def boardCompositionValid (vogais : Nat) : Bool := 1 ≤ vogais && vogais ≤ 3

/-- Source: DL 335/1998 [anexo] art. 9 n.º 1 (vigor 2015-01-01). Matters whose financial impact exceeds 1 % of net
assets require express approval of the finance-designated member. -/
def needsFinanceMemberApproval (impact netAssets : Cents) : Bool := decide (impact * 100 > netAssets)

/-- Source: DL 335/1998 [anexo] art. 9 n.º 2 (vigor 2015-01-01). Three-year term, renewable up to three consecutive times. -/
def boardTermYears : Nat := 3

def renewalAllowed (consecutiveRenewalsSoFar : Nat) : Bool := decide (consecutiveRenewalsSoFar < 3)

/-- Longest consecutive tenure: 1 + 3 terms of 3 years. -/
def maxConsecutiveTenureYears : Nat := boardTermYears * (1 + 3)

theorem maxConsecutiveTenure_twelve : maxConsecutiveTenureYears = 12 ∧
    renewalAllowed 2 = true ∧ renewalAllowed 3 = false := by decide

/-- Source: DL 335/1998 [anexo] art. 9 n.º 3 (vigor 2015-01-01). Acting chair: the chair himself, or in absence the vogal he designated. -/
def actingChair (chair : Nat) (designatedVogal : Nat) (chairAbsent : Bool) : Nat :=
  if chairAbsent then designatedVogal else chair

/-- Source: DL 335/1998 [anexo] art. 14 n.º 1 (vigor 2015-01-01). An extraordinary meeting is convened by the chair,
on his own initiative or at the request of two of the other members. -/
def extraordinaryMeetingConvened (chairInitiative : Bool) (requestsFromOthers : Nat) : Bool :=
  chairInitiative || decide (requestsFromOthers ≥ 2)

/-- Source: DL 335/1998 [anexo] art. 14 n.º 1 (vigor 2015-01-01). Ordinary meetings per week. -/
def ordinaryMeetingsPerWeek : Nat := 1

/-- With a chair and a single vogal, the request route can never be used. -/
theorem extraordinary_request_unreachable_small_board (r : Nat) (hr : r ≤ 1) :
    extraordinaryMeetingConvened false r = false := by
  unfold extraordinaryMeetingConvened; simp; omega

/-- Source: DL 335/1998 [anexo] art. 14 n.º 2 (vigor 2015-01-01). Quorum: a majority of the members present. -/
def boardQuorum (members present : Nat) : Bool := decide (2 * present > members)

/-- Source: DL 335/1998 [anexo] art. 14 n.º 3 (vigor 2015-01-01). Absolute majority of votes cast; on a tie the chair's (or substitute's) side prevails. -/
def boardResolutionPasses (yes no : Nat) (chairVotedYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && chairVotedYes)

/-- On a 2-member board, whatever the other member votes, the chair's vote decides. -/
theorem two_member_board_chair_decides (otherYes : Bool) (chairYes : Bool) :
    boardResolutionPasses ((if chairYes then 1 else 0) + (if otherYes then 1 else 0))
      ((if chairYes then 0 else 1) + (if otherYes then 0 else 1)) chairYes = chairYes := by
  cases otherYes <;> cases chairYes <;> decide

/-- Quorum always requires at least two members for any valid board (2–4 members). -/
theorem quorum_needs_two (vogais present : Nat) (h : boardCompositionValid vogais = true)
    (hq : boardQuorum (vogais + 1) present = true) : present ≥ 2 := by
  unfold boardCompositionValid at h; unfold boardQuorum at hq; simp at h hq; omega

/-- Source: DL 335/1998 [anexo] art. 14 n.º 5 (vigor 2015-01-01). More than two unjustified absences in a year mean
definitive absence of the director (to be replaced under the CSC). -/
def definitiveAbsence (unjustifiedAbsencesInYear : Nat) : Bool := decide (unjustifiedAbsencesInYear > 2)

theorem definitiveAbsence_cliff : definitiveAbsence 2 = false ∧ definitiveAbsence 3 = true := by decide

/-- Source: DL 335/1998 [anexo] art. 15 n.º 1 e n.º 2 (vigor 2015-01-01). Supervision: fiscal council (chair, two
effective members, one alternate) plus a ROC/SROC who is not a member; all elected for three years. -/
structure Supervision where
  councilEffective : Nat
  councilAlternates : Nat
  rocIsCouncilMember : Bool
  termYears : Nat

def supervisionValid (s : Supervision) : Bool :=
  s.councilEffective == 3 && s.councilAlternates == 1 && !s.rocIsCouncilMember && s.termYears == 3

/-- Source: DL 335/1998 [anexo] art. 20 (vigor 2015-01-01). Proposed application of a positive result. -/
structure Allocation where
  legalReserve : Cents
  otherLegal : Cents
  dividend : Cents
  otherPurposes : Cents
  profitSharing : Cents

/-- Source: DL 335/1998 [anexo] art. 20 n.º 1 a) (vigor 2015-01-01). At least 10 % to the legal reserve, unless less
suffices to reach the legally required amount. -/
def reserveRuleMet (profit reserveBalance requiredReserve contribution : Cents) : Bool :=
  decide (contribution * 10 ≥ profit) || decide (reserveBalance + contribution ≥ requiredReserve)

/-- Source: DL 335/1998 [anexo] art. 20 n.º 2 (vigor 2015-01-01). Profit-sharing to workers and directors, only if
the AG finds the results justify it, and at most 10 % of the results. -/
def profitSharingAllowed (profit share : Cents) (resultsJustify : Bool) : Bool :=
  share == 0 || (resultsJustify && decide (share * 10 ≤ profit))

/-- Source: DL 335/1998 [anexo] art. 20 n.º 1 c) (vigor 2015-01-01). The dividend is set by a majority of votes cast. -/
def dividendApproved (votesFor votesAgainst : Nat) : Bool := decide (votesFor > votesAgainst)

/-- Source: DL 335/1998 [anexo] art. 20 (vigor 2015-01-01). Whole allocation valid: non-negative parts, reserve rule,
profit-sharing cap, and nothing allocated beyond the result. -/
def allocationValid (profit reserveBalance requiredReserve : Cents) (resultsJustify : Bool) (a : Allocation) : Bool :=
  decide (profit > 0) && decide (0 ≤ a.legalReserve ∧ 0 ≤ a.otherLegal ∧ 0 ≤ a.dividend ∧ 0 ≤ a.otherPurposes
    ∧ 0 ≤ a.profitSharing)
  && reserveRuleMet profit reserveBalance requiredReserve a.legalReserve
  && profitSharingAllowed profit a.profitSharing resultsJustify
  && decide (a.legalReserve + a.otherLegal + a.dividend + a.otherPurposes + a.profitSharing ≤ profit)

/-- The two 10 % rules never collide: the minimum reserve (rounded up) plus the maximum profit-sharing (rounded
down) always fit inside the result. -/
theorem reserve_and_sharing_compatible (p : Cents) (hp : 0 < p) (bal req : Cents) :
    allocationValid p bal req true ⟨(p + 9) / 10, 0, 0, 0, p / 10⟩ = true := by
  unfold allocationValid reserveRuleMet profitSharingAllowed Cents at *
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq, true_and]
  omega

end Law.Acts.DL_335_1998.P007
