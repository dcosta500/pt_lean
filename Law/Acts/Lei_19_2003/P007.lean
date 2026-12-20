import Law.Common
import Law.Prazos.Counting

/-!
# Lei 19/2003 (financing of political parties and electoral campaigns), batch 007

## Articles formalized
* art. 3 (own revenue of parties; banking of cash receipts and the small-cash exception: < 25 % IAS each,
  ≤ 50 IAS a year; in-kind contributions at market value).
* art. 5 (annual public subsidy: 1/135 IAS per vote; eligibility by seat or > 50 000 votes; coalition split by
  deputies; subsidy to parliamentary groups; monthly payment in twelfths).
* art. 7 (individual donations: 25 IAS per donor per year, cheque or transfer only; in-kind at market value;
  overpriced purchases from a party count as donations).
* art. 9 (party expenses paid by bank; cash exception: < 1 IAS each and ≤ 2 % of the annual State subsidy a year).
* art. 11 (suspension of the art. 10 tax benefits).
* art. 16 (allowed sources of campaign revenue; party advances counted only for the shortfall; 60 IAS per donor;
  deposit by the third business day after the last campaign day).
* art. 17 (campaign subsidy: who qualifies, total amounts, request / advance / interest deadlines).
* art. 18 (split of the campaign subsidy: 20 %/80 % or 25 %/75 % local; cap at actual expenses; 25 % cap on
  outdoor material; regional split by deputies).
* art. 19 (campaign expenses: six-month window, election-day reaction expenses, cash exception).
* art. 20 (spending limits per election; municipal brackets; parish-only lists).
* art. 21 n.º 4 (publication of the list of financial agents within 30 days).
* art. 24 n.ºs 5–6 (ECFP indicative price list by the day of the election decree; online the next day).
* art. 26 (annual accounts by the end of May; ECFP decision within one year, suspended during regularisation).
* art. 27 (campaign accounts 90 / 60 days after full payment of the subsidy; ECFP one year; 90 / 30 days).
* art. 28 (prison 1–3 years: who and for what).
* arts. 29–32 (coima frames, forfeiture, suspension of the subsidy).

## Modelling choices and readings
* Money in cents, IAS a parameter `ias`. "IAS anual" (art. 5 n.º 4) is not defined in the article: parameter
  `iasAnual`. Divisions (1/135, 1/3, twelfths, proportional shares) use integer division; the law does not say
  how to round.
* Day periods are calendar days (`Date.addDays`), start day excluded; Código Civil art. 279 rolling is not applied.
  Art. 16 n.º 5 ("terceiro dia útil") uses the business-day calendar of `Law.Prazos` (any `Cal`).
* Art. 3 n.º 3 / 9 n.º 2 / 19 n.º 3: the annual (or campaign) cash total includes the payment in question.
* Art. 5 n.º 4 "quatro vezes o IAS anual, mais metade do valor do mesmo, por Deputado" is ambiguous: R1 (used)
  4 × IAS anual + ½ IAS anual per deputy; R2 4½ × IAS anual per deputy. `art5n4_readings_agree_iff`: they agree
  exactly for a single deputy.
* Art. 7 n.º 4: an overpriced purchase "considera-se donativo"; literal reading counts the whole price, the
  alternative counts only the excess over market value (`art7_purchase_readings`). Both are given.
* Art. 7 n.º 3: personal acts of militancy are excluded from the in-kind count (flag per item).
* Art. 16 n.º 1 b): a party contribution is allowed to any candidacy the party presents or supports (input).
* Art. 17 n.º 2: whether "e que obtenham representação" also governs the European Parliament branch is
  ambiguous (`art17n2_ep_readings_differ`); both readings are given.
* Art. 17 n.º 3 "2 % dos votos em cada sufrágio": 2 % in each of the two municipal organs' elections.
* Art. 18: the proportional part is computed over the votes of the qualifying candidacies (input total).
* Art. 19 n.º 1: window = [election date − 6 months, election date), month subtraction clamped to month end;
  n.º 5 adds election-day reaction expenses (`art19_election_day_only_by_n5`).
* Judgement facts ("com intuito ou benefício eleitoral", "manifestamente superior", "pessoalmente participem")
  are `Bool` inputs.

## Findings
* `art29n3_misses_art7_donors`: depends on the reading. Art. 29 n.º 3 punishes «As pessoas
  singulares que violem o disposto nos artigos 4.º e 5.º», on public financing and the State
  subsidy. The cap on donations, «limite anual de 25 vezes o valor do IAS por doador», is in art. 7
  n.º 1.
  - the reference is only to arts. 4 and 5: an individual who exceeds the cap of art. 7, or donates
    in cash, has no coima in art. 29, while a donor who breaches the campaign cap of art. 16 has one
    (art. 30 n.º 2);
  - the reference means art. 7, on the donations of individuals, as art. 28 n.º 1 makes those who
    breach the rules of chapter II liable to the sanctions of the articles that follow: the donor
    has the coima of n.º 3. No defect.
  It is not claimed that n.º 3, as printed, punishes nobody: art. 5 n.º 4 gives a subsidy to the
  «Deputado único representante de um partido» and to the «Deputado não inscrito em grupo
  parlamentar», who are natural persons. Art. 28 n.º 2 (prison) covers individuals only for
  «financiamento proibidos» (art. 8), which does not list over-cap donations.

## Notes (not findings)
* `edge_50000_votes`: with exactly 50 000 votes and no seat a party gets no art. 5 subsidy (n.º 7 "superior a
  50000") and keeps its art. 10 tax benefits (art. 11 b) "inferior a 50000"); different benefits, no conflict.
* `art9_no_cash_without_subsidy`: a party without State subsidy can pay nothing in cash (2 % of 0).
* `art3_exemption_inert_for_donations`: art. 3 n.º 3 exempts small cash receipts, but art. 7 n.º 1 requires every
  pecuniary donation to be by cheque or transfer; the special rule prevails (art. 3 n.º 1 h) sends to art. 7).
* Cross-references: art. 3 n.º 4 sends in-kind contributions to the list of art. 12 n.º 7 b) (fund-raising
  revenue) while art. 7 n.º 3 sends them to art. 12 n.º 3 b) (discrimination of revenue); art. 27 n.º 4 says
  "contas referidas no número anterior" (n.º 3 is about coalition expense imputation). Neither changes a rule.
* `art27_no_deadline_without_subsidy`: art. 27 n.º 1 runs from full payment of the public subsidy; for a
  candidacy that receives none, this article starts no period (other acts, e.g. LO 2/2005, were not checked).
* Art. 29 n.º 7 and art. 32 n.º 3 both suspend the subsidy until the accounts are presented (overlap, harmless).

## Left out (triaged)
arts. 12 (accounting requirements), 23 (Constitutional Court competence), 33 (competence to apply coimas).
-/

namespace Law.Acts.Lei_19_2003.P007

open Law

/-! ## Art. 3 — own revenue -/

/-- Source: Lei 19/2003 [corpo] art. 3 n.º 1 (vigor 2009-01-01). The kinds of own revenue of parties, a)–h). -/
inductive OwnRevenue
  | quotas | contribEleitos | subvencoes | angariacao | rendimentos | emprestimos | herancas | donativos
  deriving DecidableEq, Repr

/-- Source: Lei 19/2003 [corpo] art. 3 n.º 3 (vigor 2009-01-01). Small-cash exception: the amount is below
25 % of the IAS and the cash total of the year (this amount included) does not exceed 50 IAS. -/
def art3CashExempt (ias amount yearCashTotal : Cents) : Bool :=
  decide (4 * amount < ias) && decide (yearCashTotal ≤ 50 * ias)

/-- Source: Lei 19/2003 [corpo] art. 3 n.º 2 (vigor 2009-01-01). A cash receipt must be titled by cheque or
another bank means and deposited in a dedicated account, unless exempted by n.º 3. -/
def art3MustBeBanked (ias amount yearCashTotal : Cents) (inCash : Bool) : Bool :=
  inCash && !art3CashExempt ias amount yearCashTotal

/-- Source: Lei 19/2003 [corpo] art. 3 n.º 4 (vigor 2009-01-01). In-kind contributions and lent goods are
allowed and counted at current market value. -/
def art3InKindValue (marketValue : Cents) : Cents := marketValue

/-! ## Art. 7 — individual donations -/

/-- A purchase of goods from the party (art. 7 n.º 4). -/
structure Purchase where
  price : Cents
  market : Cents
  manifestlyAbove : Bool

/-- An in-kind donation or lent good (art. 7 n.º 3). -/
structure InKind where
  marketValue : Cents
  militantPersonalAct : Bool

/-- Source: Lei 19/2003 [corpo] art. 7 n.º 4 (vigor 2009-01-01). Literal reading: the whole price of a purchase
manifestly above market value is a donation. -/
def purchaseDonationLiteral (p : Purchase) : Cents := if p.manifestlyAbove then p.price else 0

/-- Source: Lei 19/2003 [corpo] art. 7 n.º 4 (vigor 2009-01-01). Alternative reading: only the excess over market
value is a donation. -/
def purchaseDonationExcess (p : Purchase) : Cents := if p.manifestlyAbove then p.price - p.market else 0

/-- Source: Lei 19/2003 [corpo] art. 7 n.ºs 1, 3, 4 (vigor 2009-01-01). Amount of one donor's year counted
against the cap: pecuniary donations, in-kind at market value (militant acts excluded), overpriced purchases. -/
def art7Counted (literal : Bool) (pecuniary : Cents) (inKind : List InKind) (ps : List Purchase) : Cents :=
  pecuniary
  + (inKind.map (fun i => if i.militantPersonalAct then 0 else i.marketValue)).foldl (· + ·) 0
  + (ps.map (fun p => if literal then purchaseDonationLiteral p else purchaseDonationExcess p)).foldl (· + ·) 0

/-- Source: Lei 19/2003 [corpo] art. 7 n.º 1 (vigor 2009-01-01). Annual cap of 25 IAS per donor, and every
pecuniary donation by cheque or bank transfer. -/
def art7Lawful (ias counted : Cents) (allPecuniaryByBank : Bool) : Bool :=
  decide (counted ≤ 25 * ias) && allPecuniaryByBank

/-- Source: Lei 19/2003 [corpo] art. 7 n.º 2 (vigor 2009-01-01). Pecuniary donations go to a dedicated account
receiving only deposits of that origin. -/
def art7DepositOk (inDedicatedAccount accountOnlyDonations : Bool) : Bool :=
  inDedicatedAccount && accountOnlyDonations

/-- The literal reading of art. 7 n.º 4 never counts less than the excess reading, and counts strictly more
whenever the market value is positive. -/
theorem art7_purchase_readings (p : Purchase) (h : 0 ≤ p.market) :
    purchaseDonationExcess p ≤ purchaseDonationLiteral p ∧
    (p.manifestlyAbove = true → 0 < p.market → purchaseDonationExcess p < purchaseDonationLiteral p) := by
  unfold purchaseDonationExcess purchaseDonationLiteral
  unfold Cents at *
  cases hm : p.manifestlyAbove <;> simp <;> omega

/-- Art. 3 n.º 3 exempts a small cash receipt from banking, but a pecuniary donation paid in cash still fails
art. 7 n.º 1: the exemption never helps a donation. -/
theorem art3_exemption_inert_for_donations (ias counted : Cents) :
    art7Lawful ias counted false = false := by
  simp [art7Lawful]

/-! ## Art. 5 — annual public subsidy -/

/-- Source: Lei 19/2003 [corpo] art. 5 n.ºs 1, 7 (vigor 2017-01-01). Eligibility: the party ran (alone or in
coalition), requested it from the President of the AR, and either won a seat in the AR or (n.º 7) obtained more
than 50 000 votes. -/
def art5Eligible (requested ran seatAR : Bool) (votes : Nat) : Bool :=
  requested && ran && (seatAR || decide (votes > 50000))

/-- Source: Lei 19/2003 [corpo] art. 5 n.ºs 2, 7 (vigor 2017-01-01). Annual subsidy: 1/135 of the IAS per vote in
the latest AR election, if eligible. -/
def art5Subsidy (ias : Cents) (requested ran seatAR : Bool) (votes : Nat) : Cents :=
  if art5Eligible requested ran seatAR votes then (votes : Int) * ias / 135 else 0

/-- Source: Lei 19/2003 [corpo] art. 5 n.º 3 (vigor 2017-01-01). A coalition partner's share: the coalition's
subsidy split in proportion to deputies elected per party, unless the coalition agreement says otherwise. -/
def art5CoalitionShare (coalitionSubsidy : Cents) (depsParty depsCoalition : Nat)
    (agreement : Option Cents) : Cents :=
  match agreement with
  | some a => a
  | none => if depsCoalition = 0 then 0 else coalitionSubsidy * depsParty / depsCoalition

/-- Source: Lei 19/2003 [corpo] art. 5 n.ºs 4, 5 (vigor 2017-01-01). Annual subsidy to a parliamentary group,
single-party deputy or non-registered deputy, reading R1: 4 × IAS anual plus half an IAS anual per deputy
(groups from one coalition count as one group). -/
def art5GroupSubsidy (iasAnual : Cents) (deputies : Nat) : Cents :=
  4 * iasAnual + (deputies : Int) * iasAnual / 2

/-- Source: Lei 19/2003 [corpo] art. 5 n.º 4 (vigor 2017-01-01). Reading R2: 4½ × IAS anual per deputy
(kept doubled to stay exact). -/
def art5GroupSubsidyR2Doubled (iasAnual : Cents) (deputies : Nat) : Cents :=
  9 * (deputies : Int) * iasAnual

/-- Source: Lei 19/2003 [corpo] art. 5 n.º 6 (vigor 2017-01-01). Paid in twelfths. -/
def art5Monthly (annual : Cents) : Cents := annual / 12

/-- The two readings of art. 5 n.º 4 (compared exactly, doubled) agree iff there is a single deputy. -/
theorem art5n4_readings_agree_iff (A : Int) (hA : 0 < A) (d : Nat) :
    2 * (4 * A) + (d : Int) * A = art5GroupSubsidyR2Doubled A d ↔ d = 1 := by
  unfold art5GroupSubsidyR2Doubled
  constructor
  · intro h
    have h2 : (8 : Int) * A = 8 * ((d : Int) * A) := by
      have : (9 : Int) * (d : Int) * A = 9 * ((d : Int) * A) := by rw [Int.mul_assoc]
      omega
    have h3 : A = (d : Int) * A := by omega
    have h4 : (1 : Int) * A = (d : Int) * A := by omega
    have h5 := Int.eq_of_mul_eq_mul_right (Int.ne_of_gt hA) h4
    omega
  · intro h; subst h; simp; omega

/-! ## Art. 9 — party expenses -/

/-- Source: Lei 19/2003 [corpo] art. 9 n.ºs 1, 2 (vigor 1900-01-01). A payment may be made in cash only if it is
below 1 IAS and the year's cash payments (this one included) do not exceed 2 % of the annual State subsidy;
otherwise by cheque or another bank means identifying amount and payee. -/
def art9CashAllowed (ias payment yearCashTotal annualSubsidy : Cents) : Bool :=
  decide (payment < ias) && decide (100 * yearCashTotal ≤ 2 * annualSubsidy)

/-- A party with no State subsidy (e.g. no seat and at most 50 000 votes) can make no positive cash payment. -/
theorem art9_no_cash_without_subsidy (ias p tot : Cents) (votes : Nat) (req ran : Bool)
    (hv : votes ≤ 50000) (ht : 0 < tot) :
    art9CashAllowed ias p tot (art5Subsidy ias req ran false votes) = false := by
  unfold Cents at *
  have : art5Eligible req ran false votes = false := by
    simp [art5Eligible]; omega
  simp [art9CashAllowed, art5Subsidy, this]; omega

/-! ## Art. 11 — suspension of tax benefits -/

/-- Source: Lei 19/2003 [corpo] art. 11 n.ºs 1, 2 (vigor 1900-01-01). The art. 10 benefits are suspended while the
party abstains from general elections, its lists got fewer than 50 000 votes without a seat, or it fails to
present accounts; the suspension ends when the situation changes (the predicate is evaluated on the current
situation). -/
def art11Suspended (abstained : Bool) (votes : Nat) (seat : Bool) (accountsMissing : Bool) : Bool :=
  abstained || (decide (votes < 50000) && !seat) || accountsMissing

/-- Exactly 50 000 votes, no seat: no art. 5 subsidy, yet the art. 10 benefits are not suspended. -/
theorem edge_50000_votes (ias : Cents) (req ran : Bool) :
    art5Subsidy ias req ran false 50000 = 0 ∧ art11Suspended false 50000 false false = false := by
  simp [art5Subsidy, art5Eligible, art11Suspended]

/-! ## Arts. 16–21 — campaigns -/

/-- Elections covered by chapter III. -/
inductive Election | ar | pe | alr | autarquicas | pr
  deriving DecidableEq, Repr

/-- Kinds of candidacy. -/
inductive Candidacy | party | prCandidate | citizenGroup
  deriving DecidableEq, Repr

/-- Sources listed in art. 16 n.º 1. -/
inductive CampaignSource | subvencao | partido | donativo | angariacao
  deriving DecidableEq, Repr

/-- Source: Lei 19/2003 [corpo] art. 16 n.º 1 (vigor 2018-04-20). Campaigns may be financed only by the State
subsidy, contributions of a party presenting or supporting the candidacy, donations of individuals (only to
presidential candidates and local citizen groups) and fund-raising. -/
def art16Allowed (c : Candidacy) (presentedOrSupportedByParty : Bool) : CampaignSource → Bool
  | .subvencao => true
  | .partido => presentedOrSupportedByParty
  | .donativo => c == .prCandidate || c == .citizenGroup
  | .angariacao => true

/-- Source: Lei 19/2003 [corpo] art. 16 n.ºs 2, 3 (vigor 2018-04-20). Part of a party advance counted as campaign
revenue (party contribution): only what covers expenses not met by subsidy, donations and fund-raising. -/
def art16CountedAdvance (advance expenses otherRevenue : Cents) : Cents :=
  min advance (max 0 (expenses - otherRevenue))

/-- Source: Lei 19/2003 [corpo] art. 16 n.º 4 (vigor 2018-04-20). Donations and fund-raising: at most 60 IAS per
donor, titled by cheque or another bank means identifying amount and origin. -/
def art16DonorOk (ias donorTotal : Cents) (byBank : Bool) : Bool :=
  decide (donorTotal ≤ 60 * ias) && byBank

/-- Source: Lei 19/2003 [corpo] art. 16 n.º 5 (vigor 2018-04-20). Revenue of the last campaign day is deposited
by the third business day after it (day numbers as in `Law.Prazos`). -/
def art16DepositDeadline (C : Prazos.Cal) (lastCampaignDay : Nat) : Nat :=
  Prazos.addC C.biz lastCampaignDay 3

/-- Party campaigns cannot take individual donations at all (art. 16 n.º 1 c)). -/
theorem art16_party_no_donations (s : Bool) : art16Allowed .party s .donativo = false := by
  rfl

/-- The counted advance never exceeds the advance nor the uncovered expenses, and is never negative. -/
theorem art16_counted_bounds (a e o : Cents) (ha : 0 ≤ a) :
    0 ≤ art16CountedAdvance a e o ∧ art16CountedAdvance a e o ≤ a ∧
    art16CountedAdvance a e o ≤ max 0 (e - o) := by
  unfold art16CountedAdvance; unfold Cents at *; omega

/-- The per-donor campaign cap (60 IAS) exceeds the annual party cap (25 IAS): a donation lawful for a campaign
can be unlawful for a party. -/
theorem art16_cap_exceeds_art7 (ias : Cents) (h : 0 < ias) :
    art16DonorOk ias (60 * ias) true = true ∧ art7Lawful ias (60 * ias) true = false := by
  unfold Cents at *; simp [art16DonorOk, art7Lawful]; omega

/-- Result of a party in an AR / ALR / EP election (art. 17 n.º 2). -/
structure PartyResult where
  seatsContested : Nat
  seatsTotal : Nat
  gotSeat : Bool

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 2 (vigor 2011-01-01). Party entitled to the campaign subsidy: AR / ALR
— ran for at least 51 % of the seats and won representation; EP — ran (and, if `epNeedsSeat`, won a seat). -/
def art17PartyEntitled (e : Election) (r : PartyResult) (epNeedsSeat : Bool) : Bool :=
  match e with
  | .pe => !epNeedsSeat || r.gotSeat
  | .ar | .alr => decide (51 * r.seatsTotal ≤ 100 * r.seatsContested) && r.gotSeat
  | _ => false

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 2 (vigor 2011-01-01). Presidential candidate: at least 5 % of the
votes. -/
def art17PrEntitled (votes valid : Nat) : Bool := decide (5 * valid ≤ 100 * votes)

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 3 (vigor 2011-01-01). Local elections: ran for both municipal organs
and won at least one directly elected member or at least 2 % of the votes in each of the two elections. -/
def art17LocalEntitled (bothOrgans : Bool) (directlyElected : Nat)
    (votesCM validCM votesAM validAM : Nat) : Bool :=
  bothOrgans && (decide (1 ≤ directlyElected) ||
    (decide (2 * validCM ≤ 100 * votesCM) && decide (2 * validAM ≤ 100 * votesAM)))

/-- The two readings of art. 17 n.º 2 differ exactly for an EP list without a seat. -/
theorem art17n2_ep_readings_differ (r : PartyResult) :
    art17PartyEntitled .pe r false ≠ art17PartyEntitled .pe r true ↔ r.gotSeat = false := by
  cases h : r.gotSeat <;> simp [art17PartyEntitled, h]

/-- Municipalities for art. 20 n.º 2. -/
inductive Municipality | lisboaPorto | other (electors : Nat)

/-- Source: Lei 19/2003 [corpo] art. 20 n.º 2 (vigor 2018-04-20). Local spending limit: Lisboa and Porto 1350
IAS; ≥ 100 000 electors 900; > 50 000 and < 100 000: 450; > 10 000 and ≤ 50 000: 300; ≤ 10 000: 150. -/
def art20LocalLimit (ias : Cents) : Municipality → Cents
  | .lisboaPorto => 1350 * ias
  | .other n =>
    if 100000 ≤ n then 900 * ias
    else if 50000 < n then 450 * ias
    else if 10000 < n then 300 * ias
    else 150 * ias

/-- Source: Lei 19/2003 [corpo] art. 20 n.ºs 1, 4, 5 (vigor 2018-04-20). National / regional spending limits:
PR 10 000 IAS (+2 500 with a second round); per candidate presented: AR 60, ALR 100, EP 300 IAS (number of
candidates as declared to the ECFP). -/
def art20Limit (ias : Cents) (e : Election) (candidates : Nat) (secondRound : Bool) : Option Cents :=
  match e with
  | .pr => some (10000 * ias + (if secondRound then 2500 * ias else 0))
  | .ar => some (60 * ias * candidates)
  | .alr => some (100 * ias * candidates)
  | .pe => some (300 * ias * candidates)
  | .autarquicas => none

/-- Source: Lei 19/2003 [corpo] art. 20 n.º 3 (vigor 2018-04-20). Lists only for parish assemblies: one third of
the IAS per candidate. -/
def art20ParishLimit (ias : Cents) (candidates : Nat) : Cents := (candidates : Int) * ias / 3

/-- The literal brackets b)–e) of art. 20 n.º 2 are exhaustive and pairwise disjoint (no gap at 10 000, 50 000
or 100 000 electors). -/
theorem art20_brackets_partition (n : Nat) :
    let b := 100000 ≤ n
    let c := 50000 < n ∧ n < 100000
    let d := 10000 < n ∧ n ≤ 50000
    let e := n ≤ 10000
    (b ∨ c ∨ d ∨ e) ∧ ¬(b ∧ c) ∧ ¬(b ∧ d) ∧ ¬(b ∧ e) ∧ ¬(c ∧ d) ∧ ¬(c ∧ e) ∧ ¬(d ∧ e) := by
  intro b c d e; simp only [b, c, d, e]; omega

/-- The municipal limit never decreases with the number of electors. -/
theorem art20_local_mono (ias : Cents) (h : 0 ≤ ias) (n m : Nat) (hnm : n ≤ m) :
    art20LocalLimit ias (.other n) ≤ art20LocalLimit ias (.other m) := by
  unfold Cents at *
  simp only [art20LocalLimit]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: Lei 19/2003 [corpo] art. 17 n.ºs 4, 5 (vigor 2011-01-01). Total campaign subsidy: AR 20 000 IAS; PR
and EP 10 000; ALR 4 000; local elections 150 % of the municipal spending limit of art. 20 n.º 2. -/
def art17Total (ias : Cents) (e : Election) (m : Municipality) : Cents :=
  match e with
  | .ar => 20000 * ias
  | .pr | .pe => 10000 * ias
  | .alr => 4000 * ias
  | .autarquicas => 3 * art20LocalLimit ias m / 2

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 6 (vigor 2011-01-01). The subsidy is requested within 15 days of the
official declaration of results. -/
def art17RequestDeadline (declaration : Date) : Date := declaration.addDays 15

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 7 (vigor 2011-01-01). The AR advances 50 % of the estimated subsidy
within 15 days of the request. -/
def art17Advance (estimated : Cents) (request : Date) : Cents × Date := (estimated / 2, request.addDays 15)

/-- Source: Lei 19/2003 [corpo] art. 17 n.º 8 (vigor 2011-01-01). The remainder bears default interest (State
debts rate) if not paid within 60 days of the request. -/
def art17InterestRuns (request payment : Date) : Bool := decide (request.addDays 60 < payment)

/-- Source: Lei 19/2003 [corpo] art. 18 n.ºs 1, 3, 4 (vigor 2013-03-08). Share of one qualifying candidacy: 20 %
(local: 25 %) split equally among the qualifying ones, 80 % (75 %) in proportion to votes (local: assembleia
municipal votes), capped at the expenses actually incurred. -/
def art18Share (pool : Cents) (isLocal : Bool) (nQualifying votes votesQualifying : Nat) (expenses : Cents) :
    Cents :=
  let eqPct : Int := if isLocal then 25 else 20
  let eqPart := if nQualifying = 0 then 0 else pool * eqPct / 100 / nQualifying
  let propPart := if votesQualifying = 0 then 0
    else pool * (100 - eqPct) * votes / (100 * (votesQualifying : Int))
  min (eqPart + propPart) expenses

/-- Source: Lei 19/2003 [corpo] art. 18 n.º 2 (vigor 2013-03-08). Regional elections: the subsidy is split between
the two autonomous regions in proportion to the deputies of their assemblies. -/
def art18RegionPool (pool : Cents) (depsRegion depsOther : Nat) : Cents :=
  if depsRegion + depsOther = 0 then 0 else pool * depsRegion / ((depsRegion + depsOther : Nat) : Int)

/-- Source: Lei 19/2003 [corpo] art. 18 n.º 6 (vigor 2013-03-08). At most 25 % of the subsidy may go to structures,
posters and banners for the public road. -/
def art18OutdoorOk (subsidy outdoor : Cents) : Bool := decide (100 * outdoor ≤ 25 * subsidy)

/-- Art. 18 n.º 4: the share never exceeds the expenses incurred. -/
theorem art18_share_le_expenses (pool : Cents) (l : Bool) (n v V : Nat) (e : Cents) :
    art18Share pool l n v V e ≤ e := by
  unfold art18Share; exact Int.min_le_right _ _

/-- Source: Lei 19/2003 [corpo] art. 19 n.º 1 (vigor 2018-04-20). Start of the six-month window before the
election date (month end clamped). -/
def sixMonthsBefore (t : Date) : Date :=
  if 6 < t.m then ⟨t.y, t.m - 6, min t.d (Date.daysInMonth t.y (t.m - 6))⟩
  else ⟨t.y - 1, t.m + 6, min t.d (Date.daysInMonth (t.y - 1) (t.m + 6))⟩

/-- Source: Lei 19/2003 [corpo] art. 19 n.ºs 1, 5 (vigor 2018-04-20). Campaign expense: made by the candidacy with
electoral intent or benefit within the six months before the election date, or on election day for presenting
the political reaction to the results. -/
def art19IsCampaignExpense (election spent : Date) (electoralPurpose electionDayReaction : Bool) : Bool :=
  (electoralPurpose && decide (sixMonthsBefore election ≤ spent) && decide (spent < election))
  || (decide (spent = election) && electionDayReaction)

/-- Election-day expenses fall outside the n.º 1 window; only n.º 5 makes them campaign expenses. -/
theorem art19_election_day_only_by_n5 (t : Date) (p : Bool) :
    art19IsCampaignExpense t t p false = false ∧ art19IsCampaignExpense t t p true = true := by
  have : ¬ t < t := Nat.lt_irrefl _
  simp [art19IsCampaignExpense, this]

/-- Source: Lei 19/2003 [corpo] art. 19 n.ºs 3, 4 (vigor 2018-04-20). Cash allowed (also advanced by an individual
and reimbursed by bank) only for expenses below 1 IAS while campaign cash expenses stay within 2 % of the
spending limit; otherwise by bank instrument. -/
def art19CashAllowed (ias expense campaignCashTotal limit : Cents) : Bool :=
  decide (expense < ias) && decide (100 * campaignCashTotal ≤ 2 * limit)

/-- Source: Lei 19/2003 [corpo] art. 21 n.º 4 (vigor 2011-01-01). The full list of financial agents is published
in a national newspaper within 30 days after the end of the period for lodging lists or candidacies. -/
def art21PublicationDeadline (listsDeadline : Date) : Date := listsDeadline.addDays 30

/-! ## Art. 24 — ECFP indicative price list -/

/-- Source: Lei 19/2003 [corpo] art. 24 n.ºs 5, 6 (vigor 2018-04-20). The indicative list of campaign prices is
published by the day of publication of the election decree, and is online on the TC site the day after its
presentation. Returns (publication deadline, online date). -/
def art24ListDates (decreePublication presentation : Date) : Date × Date :=
  (decreePublication, presentation.addDays 1)

/-! ## Arts. 26–27 — appraisal of accounts -/

/-- Source: Lei 19/2003 [corpo] art. 26 n.º 1 (vigor 2018-04-20). Accounts of year `y` are sent to the ECFP by the
end of May of `y + 1`. -/
def art26SubmissionDeadline (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: Lei 19/2003 [corpo] art. 26 n.ºs 2, 4 (vigor 2018-04-20). ECFP decision within one year of receipt,
the period suspended from the notification to regularise until the end of the period fixed for it. -/
def art26EcfpDeadline (receipt notified regularisationEnd : Date) (regularisation : Bool) : Date :=
  (Prazos.addMonths receipt 12).addDays
    (if regularisation then regularisationEnd.toDays - notified.toDays else 0)

/-- Source: Lei 19/2003 [corpo] art. 29 n.º 7 (vigor 2018-04-20). Accounts not presented within the art. 26 n.º 1
period suspend payment of the State subsidy until they are presented. -/
def art29n7Suspended (y : Nat) (presented : Option Date) (today : Date) : Bool :=
  decide (art26SubmissionDeadline y < today) &&
    (match presented with
     | none => true
     | some p => decide (today < p))

/-- Source: Lei 19/2003 [corpo] art. 27 n.º 1 (vigor 2018-04-20). Campaign accounts are due 90 days (local
elections) or 60 days (others) after the full payment of the public subsidy; no payment, no period. -/
def art27AccountsDeadline (autarquicas : Bool) (fullPayment : Option Date) : Option Date :=
  fullPayment.map (fun d => d.addDays (if autarquicas then 90 else 60))

/-- Source: Lei 19/2003 [corpo] art. 27 n.ºs 4, 5, 6 (vigor 2018-04-20). ECFP appraisal within one year; local
account within 90 days of notification; regularised accounts within 30 days of notification. -/
def art27EcfpDeadline (receipt : Date) : Date := Prazos.addMonths receipt 12
def art27LocalAccountDeadline (notified : Date) : Date := notified.addDays 90
def art27RegularisationDeadline (notified : Date) : Date := notified.addDays 30

/-- Art. 27 n.º 1 starts no period for a candidacy that never receives the public subsidy. -/
theorem art27_no_deadline_without_subsidy (a : Bool) : art27AccountsDeadline a none = none := rfl

/-- After the end of May, an absent account keeps the subsidy suspended. -/
theorem art29n7_suspended_until_presented (y : Nat) (today : Date) (h : art26SubmissionDeadline y < today) :
    art29n7Suspended y none today = true := by
  simp [art29n7Suspended, h]

/-! ## Arts. 28–32 — sanctions -/

/-- A penalty frame `[lo, hi]` (coimas in cents; prison in months). -/
structure Frame where
  lo : Int
  hi : Int
  deriving Repr, DecidableEq

/-- Roles in art. 28. -/
inductive Role28 | partyLeader | individual | legalPersonAdmin | financialAgent | prCandidate | firstProponent
  deriving DecidableEq, Repr

/-- Source: Lei 19/2003 [corpo] art. 28 n.ºs 2, 3, 4 (vigor 2011-01-01). Prison 1 to 3 years (12–36 months) for:
(n.º 2) party leaders, individuals and administrators of legal persons personally taking part in prohibited
financing; (n.º 3) financial agents, presidential candidates and first proponents of citizen groups who breach
the art. 20 limits or obtain prohibited campaign revenue; (n.º 4) party leaders, individuals and
administrators personally taking part in the n.º 3 offences. -/
def art28Prison (r : Role28) (prohibitedFinancing campaignOffence personallyParticipated : Bool) :
    Option Frame :=
  let n2group := r == .partyLeader || r == .individual || r == .legalPersonAdmin
  let n3group := r == .financialAgent || r == .prCandidate || r == .firstProponent
  if (n2group && personallyParticipated && (prohibitedFinancing || campaignOffence))
     || (n3group && campaignOffence)
  then some ⟨12, 36⟩ else none

/-- Source: Lei 19/2003 [corpo] art. 29 n.ºs 1, 2 (vigor 2018-04-20). Parties breaching chapter II: 10–400 IAS
plus forfeiture of what was unlawfully received; leaders personally participating: 5–200 IAS. -/
def art29Party (ias : Cents) : Frame := ⟨10 * ias, 400 * ias⟩
def art29Leader (ias : Cents) : Frame := ⟨5 * ias, 200 * ias⟩

/-- Source: Lei 19/2003 [corpo] art. 29 n.º 3 (vigor 2018-04-20). Natural persons breaching arts. 4 and 5:
5–200 IAS (literal reference; `article` is the article breached). -/
def art29Individual (ias : Cents) (article : Nat) : Option Frame :=
  if article = 4 ∨ article = 5 then some ⟨5 * ias, 200 * ias⟩ else none

/-- Source: Lei 19/2003 [corpo] art. 29 n.ºs 4, 5, 6 (vigor 2018-04-20). Legal persons breaching chapter II: twice
to five times the prohibited donation; breaching art. 8-A: 10–200 IAS; their administrators: 5–200 IAS. -/
def art29LegalPerson (donation : Cents) : Frame := ⟨2 * donation, 5 * donation⟩
def art29LegalPerson8A (ias : Cents) : Frame := ⟨10 * ias, 200 * ias⟩
def art29Admin (ias : Cents) : Frame := ⟨5 * ias, 200 * ias⟩

/-- Source: Lei 19/2003 [corpo] art. 30 n.ºs 1–4 (vigor 2009-01-01). Campaign revenue / limits: parties 20–400 IAS
plus forfeiture; individuals breaching art. 16: 10–50 IAS; legal persons: three to six times the donation;
their administrators: 10–200 IAS. -/
def art30Party (ias : Cents) : Frame := ⟨20 * ias, 400 * ias⟩
def art30Individual (ias : Cents) : Frame := ⟨10 * ias, 50 * ias⟩
def art30LegalPerson (donation : Cents) : Frame := ⟨3 * donation, 6 * donation⟩
def art30Admin (ias : Cents) : Frame := ⟨10 * ias, 200 * ias⟩

/-- Source: Lei 19/2003 [corpo] art. 31 n.ºs 1, 2 (vigor 2009-01-01). Not itemising / proving campaign revenue and
expenses: agents, presidential candidates, list heads, first proponents 1–80 IAS; parties 10–200 IAS. -/
def art31Agent (ias : Cents) : Frame := ⟨ias, 80 * ias⟩
def art31Party (ias : Cents) : Frame := ⟨10 * ias, 200 * ias⟩

/-- Source: Lei 19/2003 [corpo] art. 32 n.ºs 1–3 (vigor 2009-01-01). Not rendering campaign accounts (art. 27):
agents etc. 5–80 IAS; parties 15–200 IAS, and the State subsidy is suspended until the accounts are presented. -/
def art32Agent (ias : Cents) : Frame := ⟨5 * ias, 80 * ias⟩
def art32Party (ias : Cents) : Frame := ⟨15 * ias, 200 * ias⟩
def art32SubsidySuspended (accountsPresented : Bool) : Bool := !accountsPresented

/-- Finding that depends on the reading: if art. 29 n.º 3 reaches only breaches of arts. 4 and 5, an
individual breaching art. 7 (over-cap or cash donation to a party) has no coima in art. 29, while
one breaching the campaign rules of art. 16 has a non-empty 10–50 IAS frame (art. 30 n.º 2). No
defect if the reference means art. 7. -/
theorem art29n3_misses_art7_donors (ias : Cents) (h : 0 < ias) :
    art29Individual ias 7 = none ∧ (art30Individual ias).lo ≤ (art30Individual ias).hi ∧
    0 < (art30Individual ias).lo := by
  unfold Cents at *
  simp [art29Individual, art30Individual]; omega

/-- For the same prohibited donation, legal persons are punished more heavily in campaigns (art. 30 n.º 3) than
for party financing (art. 29 n.º 4), at both ends of the frame. -/
theorem legal_person_campaign_harsher (d : Cents) (h : 0 < d) :
    (art29LegalPerson d).lo < (art30LegalPerson d).lo ∧ (art29LegalPerson d).hi < (art30LegalPerson d).hi := by
  unfold Cents at *
  simp [art29LegalPerson, art30LegalPerson]; omega

/-- Not rendering accounts (art. 32) has a strictly higher minimum than not itemising them (art. 31), with the
same maximum, for both agents and parties. -/
theorem art32_min_above_art31 (ias : Cents) (h : 0 < ias) :
    (art31Agent ias).lo < (art32Agent ias).lo ∧ (art31Agent ias).hi = (art32Agent ias).hi ∧
    (art31Party ias).lo < (art32Party ias).lo ∧ (art31Party ias).hi = (art32Party ias).hi := by
  unfold Cents at *
  simp [art31Agent, art32Agent, art31Party, art32Party]; omega

end Law.Acts.Lei_19_2003.P007
