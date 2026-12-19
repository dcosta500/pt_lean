import Law.Common

/-!
# DL 28/2018 (Fundo para a Inovação Social, FIS), batch 007: coinvestment, capital, resources, governance,
# entidade gestora deadlines, budget control

## Articles formalized
DL 28/2018 arts. 3 (coinvestment conditions), 5 (capital), 6 (resources, 85 %/15 % split), 8 (conselho geral:
composition, mandate), 9 (conselho geral: meetings, notice, quorum, majority, casting vote, proxies), 10 (competences:
2 500 000 € approval threshold, prior Government authorisation, non-voting members), 11 (comité de investimento:
composition, mandate, pay), 13 (comité: notice, simple majority), 15 (entidade gestora: reporting deadlines, semestral
valuation, dossier retention, subcontracting), 23 (10-day analysis deadline, budget-control exemptions).

## Modelling choices and readings
* Money in cents (`Law.Cents`), shares in milli-percent (`Law.Rate`, 1 % = 1000).
* Art. 3 n.º 2: "montante igual ou superior a 30 % da operação total" read as coinvestor amount × 100 000 ≥
  30 000 × total; "metade ou mais de metade" excluded, i.e. the joint holding must be strictly below 50 %, separately
  for capital and for voting rights. The type of coinvestor (al. a)) and the absence of other public/FEEI instruments
  (al. d)) are `Bool` inputs.
* Art. 9 n.º 5: quorum counts members present or represented (proxies, n.º 6); "maioria absoluta de votos expressos"
  read as votes for > votes against (abstentions not counted as votes cast); on a tie the president's casting vote
  decides. Art. 13 n.º 2 "maioria simples" read the same way, without a casting vote (none is given).
* Notice periods (art. 9 n.º 3, art. 13 n.º 1) are counted in working days supplied as an input (no holiday calendar).
* Art. 10 n.º 1 g): approval needed if the FIS participation is "superior a" 2 500 000 € or if the cumulative FIS
  participation in the company "perfaçam esse valor" (reaches it). Since a first investment of exactly 2 500 000 €
  already reaches that value cumulatively, the effective threshold is ≥ 2 500 000 € (`art10_g_effective_threshold`).
  Drafting note, harmless.
* Art. 10 n.º 3: on al. g) only 4 of the 6 conselho members vote, while the quorum of art. 9 n.º 5 is still a majority
  of all 6 members; a quorate meeting can therefore have as few as 2 voting members present
  (`art10_g_quorum_two_voters`). Note only (the text is coherent, just permissive).
* Art. 15 deadlines are day-of-year dates of the year after the financial year; art. 9 n.º 1 (approval by 15 July)
  follows the art. 15 s)/t) chain (31 May → 30 June → 15 July), and the u) presentation is at most 30 days after
  approval (`art15_chain_ordered`, `art15_u_latest`).
* Art. 23 n.º 1: "10 dias" counted as calendar days with `Date.addDays` (the text does not say "úteis").

## Findings
None.

## Left out
Art. 3 n.º 3 (competition formats, discretionary), art. 5 n.º 1 cross-reference to Lei 4/2007 art. 90 n.º 3 and
art. 6 n.º 3 to DL 137/2014 art. 67 n.º 3 (not read; the 85/15 split is taken from art. 6 itself), art. 5 n.º 4 and
art. 6 n.os 1 c)-d), 2 (patrimonial autonomy, treasury unity: no decidable condition), the descriptive competences
of art. 10 n.º 1 a)-f) and art. 15 n.º 1 (only those with a deadline, threshold or condition are encoded),
art. 13 n.os 3-4 (who may attend).
-/

namespace Law.Acts.DL_28_2018.P007

open Law

/-! ## Art. 3 — coinvestment -/

/-- One proposed capital / quasi-capital operation in a company. Shares in milli-percent. -/
structure CoinvestOp where
  isCommercialCompany : Bool
  isSME : Bool
  implementsIIES : Bool
  fisAmount : Cents
  coinvestorAmount : Cents
  totalAmount : Cents
  /-- joint FIS + coinvestor share of capital after the operation -/
  jointCapitalShare : Rate
  /-- joint FIS + coinvestor share of voting rights after the operation -/
  jointVotingShare : Rate
  /-- al. a): coinvestor is an entity of art. 1 RJCR (Lei 18/2015) or another person able to hold capital -/
  coinvestorEligibleType : Bool
  /-- al. d): coinvestor uses other public or FEEI-funded instruments -/
  coinvestorUsesPublicInstruments : Bool

/-- Source: DL 28/2018 [corpo] art. 3 n.º 2 b) (vigor 1900-01-01). Coinvestor must contribute at least 30 % of the total. -/
def art3_minCoinvestorShare : Rate := 30000

/-- Source: DL 28/2018 [corpo] art. 3 n.º 2 c) (vigor 1900-01-01). Joint holding must stay below one half. -/
def art3_jointHoldingCap : Rate := 50000

/-- Source: DL 28/2018 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Target company: commercial company, SME, implementing IIES. -/
def art3_eligibleTarget (o : CoinvestOp) : Bool :=
  o.isCommercialCompany && o.isSME && o.implementsIIES

/-- Source: DL 28/2018 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The four cumulative coinvestment conditions a)-d). -/
def art3_coinvestmentConditions (o : CoinvestOp) : Prop :=
  o.coinvestorEligibleType = true ∧
  0 < o.coinvestorAmount ∧
  o.coinvestorAmount * 100000 ≥ art3_minCoinvestorShare * o.totalAmount ∧
  o.jointCapitalShare < art3_jointHoldingCap ∧
  o.jointVotingShare < art3_jointHoldingCap ∧
  o.coinvestorUsesPublicInstruments = false

/-- Source: DL 28/2018 [corpo] art. 3 n.º 1 (vigor 1900-01-01). An admissible FIS capital operation. -/
def art3_admissible (o : CoinvestOp) : Prop :=
  art3_eligibleTarget o = true ∧ art3_coinvestmentConditions o

/-- If FIS and coinvestor make up the whole operation, the FIS can fund at most 70 % of it. -/
theorem art3_fis_at_most_70 (o : CoinvestOp) (h : art3_coinvestmentConditions o)
    (hsum : o.fisAmount + o.coinvestorAmount = o.totalAmount) :
    o.fisAmount * 100000 ≤ 70000 * o.totalAmount := by
  obtain ⟨_, _, hb, _⟩ := h
  unfold art3_minCoinvestorShare at hb
  unfold Cents at *
  omega

/-- Exactly one half of the capital is already excluded (al. c) "metade ou mais de metade"). -/
theorem art3_half_excluded (o : CoinvestOp) (h : o.jointCapitalShare = 50000) :
    ¬ art3_coinvestmentConditions o := by
  intro ⟨_, _, _, hc, _⟩
  unfold art3_jointHoldingCap at hc
  unfold Rate at *
  omega

/-! ## Art. 5 — capital -/

/-- Source: DL 28/2018 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Initial capital: 55 000 000 €. -/
def art5_initialCapital : Cents := 55000000 * 100

/-- Source: DL 28/2018 [corpo] art. 5 n.º 1 (vigor 1900-01-01). 55 million participation units. -/
def art5_units : Nat := 55000000

/-- Initial unit value is exactly 1 €. -/
theorem art5_unit_value_one_euro : art5_initialCapital = (art5_units : Int) * 100 := by decide

/-- Who may initiate a capital change (art. 5 n.º 2 / art. 10 n.º 1 d)). -/
inductive CapitalInitiative
  | majorityOfMembers
  | managingEntity
  /-- art. 5 n.º 3: losses (guarantee lines, bonifications, project reductions); reduction only -/
  | losses
  deriving DecidableEq, Repr

/-- Source: DL 28/2018 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A capital increase/reduction is valid on a conselho geral deliberation on a lawful initiative; loss-driven changes (n.º 3) can only reduce. Also requires the art. 10 n.º 2 prior Government authorisation. -/
def art5_capitalChangeValid (init : CapitalInitiative) (isReduction : Bool)
    (councilDeliberated govAuthorised : Bool) : Bool :=
  councilDeliberated && govAuthorised &&
    (match init with
     | .losses => isReduction
     | _ => true)

/-- Losses can never justify an increase. -/
theorem art5_losses_only_reduce (c g : Bool) :
    art5_capitalChangeValid .losses false c g = false := by
  cases c <;> cases g <;> rfl

/-! ## Art. 6 — resources -/

/-- Source: DL 28/2018 [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). EU (FEEI) contribution: 85 % of the funds. -/
def art6_euShare : Rate := 85000

/-- Source: DL 28/2018 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). National public counterpart: 15 % of the funds. -/
def art6_nationalShare : Rate := 15000

/-- The two shares exhaust the funds. -/
theorem art6_shares_sum : art6_euShare + art6_nationalShare = 100000 := by decide

/-- Applied to the art. 5 initial capital: 46 750 000 € EU and 8 250 000 € national (exact). -/
theorem art6_split_initialCapital :
    scaled art5_initialCapital art6_euShare = 4675000000 * 100000 ∧
    scaled art5_initialCapital art6_nationalShare = 825000000 * 100000 := by decide

/-! ## Arts. 8-10 — conselho geral -/

/-- Seats of the conselho geral (art. 8 n.º 1 a)-f)). -/
inductive CouncilSeat
  | president | investmentCommitteeChair | participant | operationalProgramme | empis | managingEntity
  deriving DecidableEq, Repr

/-- Source: DL 28/2018 [corpo] art. 8 n.º 1 (vigor 2019-06-29). The six seats of the conselho geral. -/
def art8_seats : List CouncilSeat :=
  [.president, .investmentCommitteeChair, .participant, .operationalProgramme, .empis, .managingEntity]

/-- Source: DL 28/2018 [corpo] art. 8 n.º 2 (vigor 2019-06-29). Three-year mandate, renewable once for an equal period. -/
def art8_mandateYears : Nat := 3

/-- Source: DL 28/2018 [corpo] art. 8 n.º 2 (vigor 2019-06-29). A mandate sequence is lawful if it is at most an initial term plus one renewal. -/
def art8_termsAllowed (terms : Nat) : Bool := terms ≤ 2

/-- Source: DL 28/2018 [corpo] art. 8 n.º 3 (vigor 2019-06-29). Members are unpaid. -/
def art8_remuneration : Cents := 0

theorem art8_max_service : ∀ t, art8_termsAllowed t = true → t * art8_mandateYears ≤ 6 := by
  intro t h; simp [art8_termsAllowed] at h; unfold art8_mandateYears; omega

/-- Source: DL 28/2018 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Minimum notice: five working days, written, with agenda. -/
def art9_minNoticeWorkingDays : Nat := 5

/-- Source: DL 28/2018 [corpo] art. 9 n.º 3 (vigor 1900-01-01). A convocation is regular if written (incl. electronic), with agenda, ≥ 5 working days ahead. -/
def art9_convocationValid (written withAgenda : Bool) (workingDaysAhead : Nat) : Bool :=
  written && withAgenda && decide (art9_minNoticeWorkingDays ≤ workingDaysAhead)

/-- Source: DL 28/2018 [corpo] art. 9 n.º 2 (vigor 1900-01-01). An extraordinary meeting is convened by the president or at the request of at least three members. -/
def art9_extraordinaryConvened (byPresident : Bool) (requestingMembers : Nat) : Bool :=
  byPresident || decide (3 ≤ requestingMembers)

/-- Source: DL 28/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Meetings required: at least one per quarter, and the accounts meeting by 15 July (day, month). -/
def art9_minMeetingsPerYear : Nat := 4
/-- Source: DL 28/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Deadline (month, day) for approving reports and accounts. -/
def art9_accountsApprovalBy : Nat × Nat := (7, 15)

/-- Source: DL 28/2018 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Quorum: majority of members present or represented (proxies per n.º 6). -/
def art9_quorum (members presentOrRepresented : Nat) : Bool :=
  decide (2 * presentOrRepresented > members)

/-- Source: DL 28/2018 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Outcome: absolute majority of votes cast; on a tie, the president's (or substitute's) casting vote. -/
def art9_passes (members presentOrRepresented votesFor votesAgainst : Nat) (presidentVotesFor : Bool) : Bool :=
  art9_quorum members presentOrRepresented &&
    (decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && presidentVotesFor))

/-- Source: DL 28/2018 [corpo] art. 9 n.º 6 (vigor 1900-01-01). A proxy is valid if given to another member, by letter to the president, for that meeting only. -/
def art9_proxyValid (toAnotherMember letterToPresident sameMeeting : Bool) : Bool :=
  toAnotherMember && letterToPresident && sameMeeting

/-- With the 6 seats of art. 8, the quorum is 4. -/
theorem art9_quorum_six : art9_quorum art8_seats.length 4 = true ∧ art9_quorum art8_seats.length 3 = false := by
  decide

/-- Without quorum nothing passes, whatever the votes. -/
theorem art9_no_quorum_no_decision (m p f a : Nat) (b : Bool) (h : art9_quorum m p = false) :
    art9_passes m p f a b = false := by
  simp [art9_passes, h]

/-- Source: DL 28/2018 [corpo] art. 10 n.º 1 g) (vigor 2019-06-29). Threshold of FIS participation per company: 2 500 000 €. -/
def art10_threshold : Cents := 2500000 * 100

/-- Source: DL 28/2018 [corpo] art. 10 n.º 1 g) (vigor 2019-06-29). Conselho geral approval needed if this participation exceeds 2 500 000 € or the cumulative FIS participation in the company reaches it. -/
def art10_needsCouncilApproval (thisInvestment previousInCompany : Cents) : Bool :=
  decide (thisInvestment > art10_threshold) || decide (previousInCompany + thisInvestment ≥ art10_threshold)

/-- "superior a" is absorbed by "perfaçam": the effective trigger is cumulative ≥ 2 500 000 €. -/
theorem art10_g_effective_threshold (x prev : Cents) (hp : 0 ≤ prev) :
    art10_needsCouncilApproval x prev = decide (prev + x ≥ art10_threshold) := by
  unfold art10_needsCouncilApproval
  by_cases h1 : x > art10_threshold
  · have : prev + x ≥ art10_threshold := by unfold Cents at *; omega
    simp [h1, this]
  · simp [h1]

/-- A first investment of exactly 2 500 000 € needs approval (via the cumulative clause). -/
theorem art10_g_exact_threshold : art10_needsCouncilApproval art10_threshold 0 = true := by decide

/-- Deliberation types of art. 10 n.º 1. -/
inductive CouncilMatter
  | a_activityPlans | b_budgets | c_accounts | d_capital | e_regulations | f_auditor | g_investment
  deriving DecidableEq, Repr

/-- Source: DL 28/2018 [corpo] art. 10 n.º 2 (vigor 2019-06-29). Matters a)-d) need prior Government authorisation. -/
def art10_needsGovAuthorisation : CouncilMatter → Bool
  | .a_activityPlans | .b_budgets | .c_accounts | .d_capital => true
  | _ => false

/-- Source: DL 28/2018 [corpo] art. 10 n.º 3 (vigor 2019-06-29). Seats with a vote on a matter: the operational-programme and EMPIS representatives do not vote on g). -/
def art10_votes (m : CouncilMatter) : CouncilSeat → Bool
  | .operationalProgramme | .empis => m != .g_investment
  | _ => true

/-- On al. g) only 4 of the 6 members vote. -/
theorem art10_g_voters : (art8_seats.filter (art10_votes .g_investment)).length = 4 := by decide

/-- A quorate meeting on al. g) may contain only two voting members (quorum counts all six seats). -/
theorem art10_g_quorum_two_voters :
    let present := [CouncilSeat.president, .participant, .operationalProgramme, .empis]
    art9_quorum art8_seats.length present.length = true ∧
      (present.filter (art10_votes .g_investment)).length = 2 := by decide

/-! ## Arts. 11, 13 — comité de investimento -/

/-- Source: DL 28/2018 [corpo] art. 11 n.º 1 (vigor 2019-06-29). Three Government-designated personalities (one presides) and two managing-entity representatives. -/
def art11_govDesignated : Nat := 3
/-- Source: DL 28/2018 [corpo] art. 11 n.º 1 b) (vigor 2019-06-29). Two representatives of the entidade gestora. -/
def art11_managingReps : Nat := 2

/-- Source: DL 28/2018 [corpo] art. 11 n.º 2 (vigor 2019-06-29). Three-year mandate, renewable once. -/
def art11_termsAllowed (terms : Nat) : Bool := terms ≤ 2

/-- Source: DL 28/2018 [corpo] art. 11 n.º 3 (vigor 2019-06-29). Only al. a) members are paid (attendance fee fixed by the conselho geral, plus travel costs). -/
def art11_paid (govDesignated : Bool) : Bool := govDesignated

/-- The Government designees hold a majority of the committee. -/
theorem art11_gov_majority : 2 * art11_govDesignated > art11_govDesignated + art11_managingReps := by decide

/-- Source: DL 28/2018 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Convocation by the managing entity, written, with agenda, ≥ 5 working days ahead. -/
def art13_convocationValid (byManagingEntity written withAgenda : Bool) (workingDaysAhead : Nat) : Bool :=
  byManagingEntity && written && withAgenda && decide (5 ≤ workingDaysAhead)

/-- Source: DL 28/2018 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Simple majority, each member's vote recorded in writing. -/
def art13_passes (votesFor votesAgainst : Nat) (votesRecorded : Bool) : Bool :=
  votesRecorded && decide (votesFor > votesAgainst)

/-- The committee has no casting vote: a tie fails. -/
theorem art13_tie_fails (n : Nat) (r : Bool) : art13_passes n n r = false := by
  simp [art13_passes]

/-! ## Art. 15 — entidade gestora -/

/-- Source: DL 28/2018 [corpo] art. 15 n.º 1 s) (vigor 2019-06-29). Reports and accounts of year `y` to the IGF by 31 May of `y+1`. -/
def art15_s_igfDeadline (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 28/2018 [corpo] art. 15 n.º 1 t) (vigor 2019-06-29). Submission to the conselho geral, with IGF opinion and ROC report, by 30 June of `y+1`. -/
def art15_t_councilDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: DL 28/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Conselho geral approves the accounts of year `y` by 15 July of `y+1`. -/
def art9_approvalDeadline (y : Nat) : Date := ⟨y + 1, 7, 15⟩

/-- Source: DL 28/2018 [corpo] art. 15 n.º 1 u) (vigor 2019-06-29). Approved accounts presented to the Government within 30 days of approval. -/
def art15_u_presentationDeadline (approval : Date) : Date := approval.addDays 30

/-- Source: DL 28/2018 [corpo] art. 15 n.º 1 o) (vigor 2019-06-29). FIS value computed every six months: two valuations per year. -/
def art15_o_valuationsPerYear : Nat := 2

/-- Source: DL 28/2018 [corpo] art. 15 n.º 2 (vigor 2019-06-29). Dossier kept until three years after closure of the financing programmes. -/
def art15_n2_retentionUntil (programmeClosure : Date) : Date := ⟨programmeClosure.y + 3, programmeClosure.m, programmeClosure.d⟩

/-- Source: DL 28/2018 [corpo] art. 15 n.º 1 f) (vigor 2019-06-29). The gestora may propose an art. 3 investment only with a positive EMPIS opinion on its IIES framing. -/
def art15_f_mayPropose (empisPositive : Bool) : Bool := empisPositive

/-- Source: DL 28/2018 [corpo] art. 15 n.º 3 (vigor 2019-06-29). Technical subcontracting requires conselho geral authorisation. -/
def art15_n3_maySubcontract (councilAuthorised : Bool) : Bool := councilAuthorised

/-- The reporting chain is ordered: IGF (31 May) < conselho (30 June) < approval (15 July). -/
theorem art15_chain_ordered (y : Nat) :
    art15_s_igfDeadline y < art15_t_councilDeadline y ∧ art15_t_councilDeadline y < art9_approvalDeadline y := by
  show (y + 1) * 10000 + 5 * 100 + 31 < (y + 1) * 10000 + 6 * 100 + 30 ∧
    (y + 1) * 10000 + 6 * 100 + 30 < (y + 1) * 10000 + 7 * 100 + 15
  omega

/-- If approval comes on the last day (15 July 2025), the Government must have the accounts by 14 August 2025. -/
theorem art15_u_latest : art15_u_presentationDeadline (art9_approvalDeadline 2024) = ⟨2025, 8, 14⟩ := by
  decide +kernel

/-! ## Art. 23 — budget management -/

/-- Source: DL 28/2018 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Finance-minister analysis within 10 days of the request. -/
def art23_analysisDeadline (request : Date) : Date := request.addDays 10

/-- Budget-control rules of art. 23 n.º 2. -/
inductive BudgetRule
  | cabimentacao | alteracoes | transicaoSaldos | encargosPlurianuais
  | fundosManeio | sncAP | prazosPagamento | previsoesMensais | registoFundosDisponiveis
  deriving DecidableEq, Repr

/-- Kind of budget alteration (only relevant for `alteracoes`). -/
structure Alteration where
  reducesGlobalBalance : Bool
  touchesFinancialAssetsOrLiabilities : Bool
  descativacaoOrProvisionalOrCentralised : Bool

/-- Source: DL 28/2018 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Is the FIS subject to `r`? a) exempts only financial-asset spending on its EU-funded part (with the alteration exceptions of a) ii)); b) exempts unconditionally (b) iv) except the initial forecast). -/
def art23_subject (r : BudgetRule) (financialAssetEUFunded : Bool) (alt : Alteration) (initialForecast : Bool) : Bool :=
  match r with
  | .cabimentacao | .transicaoSaldos | .encargosPlurianuais => !financialAssetEUFunded
  | .alteracoes =>
      !financialAssetEUFunded || alt.reducesGlobalBalance || alt.touchesFinancialAssetsOrLiabilities ||
        alt.descativacaoOrProvisionalOrCentralised
  | .previsoesMensais => initialForecast
  | .fundosManeio | .sncAP | .prazosPagamento | .registoFundosDisponiveis => false

/-- An alteration reinforcing financial-asset appropriations stays subject to control even for EU-funded financial-asset spending. -/
theorem art23_financial_alteration_controlled (a : Alteration) (i : Bool)
    (h : a.touchesFinancialAssetsOrLiabilities = true) :
    art23_subject .alteracoes true a i = true := by
  simp [art23_subject, h]

end Law.Acts.DL_28_2018.P007
