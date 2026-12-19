import Law.Common

/-!
# Varios batch 2022 — DL 176/2009, DL 103/2009, DL 17/2014, DL 226/2015, DL 235/2015, DL 29/2016, DL 49/2016

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 176/2009 [corpo] art. 17-A` (medical career, management posts): eligibility by category
  (assistente graduado sénior, or assistente graduado when duly justified), three-year renewable
  commission, prevalence of management over clinical work.
* `DL 103/2009 [corpo] arts. 1, 2, 3, 4, 5, 11` (extraordinary credit line for the home loan of
  unemployed borrowers): access conditions (contract up to 2009-03-19, unemployment of ≥ 3 months),
  request deadline 2010-12-31 and the single refusal ground, monthly financing 50 % of the
  instalment capped at 500 € for at most 24 months, utilisation conditional on paying the
  borrower's share, interest Euribor 6m − 0,5 %, late interest + 1 %, restitution on false
  declarations at + 2 %, repayment window and the two-year extension.
* `DL 17/2014 [decreto] art. 26`: 60-day deadline for the organic diplomas and the transitional rule.
* `DL 226/2015 [corpo] arts. 8, 9, 21` (FD&G): council mandate (3 years renewable), competence split
  at 25 000 000 € and for operations benefiting the management company, the annual meeting and
  reporting deadlines (31 May IGF, 30 June council, 15 July approval, 30 days to the Government),
  the 5-day transitional meeting and the first-year dispensation.
* `DL 235/2015 [corpo] art. 6`: 90-day deadline for the new INCM statutes.
* `DL 29/2016 [decreto] arts. 4, 5, 8`, `[anexo2] arts. 2, 3`, `[anexo3] art. 1` (Navy class
  councils): ≥ 50 % elected members, two-year mandate starting the following calendar year,
  transitional composition while there are no cabos-mores, merit quota (mean of complementary
  scores + FAM, hundredths), ordering with ties by seniority, simple majority, voting order from the
  most junior, kinship impediments, and the electoral universes of anexo III art. 1 n.º 3.
* `DL 49/2016 [corpo] arts. 5, 6` (Conselho Nacional de Saúde): composition (32 members, 30
  alternates), absolute majority of deputies in office for the six user representatives, four-year
  non-renewable mandate and the special end for members under n.º 1 b)–d).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Euribor is a parameter (it can be any
  integer, including negative).
* Entry-into-force dates of DL 17/2014, DL 226/2015, DL 235/2015 and DL 103/2009 were not read; they
  are parameters. Day periods are counted as consecutive calendar days (`Date.addDays`), the
  statutes give no other counting rule here.
* DL 103/2009 art. 4: monthly financing `min(P/2, 500 €)` with integer division on cents (the text
  does not say how an odd cent is rounded).
* DL 29/2016 anexo II art. 2: scores in hundredths; the mean is rounded half-up to the hundredth
  (the text says only "arredondados até às centésimas").
* Judgement inputs are named `Bool`s: "casos devidamente fundamentados", "manifestamente evidente
  que ... não tem condições", "conveniência de serviço".

## Theorems
* `fin_cap_binds`, `fin_le_half`: the 500 € cap binds exactly for instalments above 1 000 €.
* `share_gap` (finding 1): above 1 000 € the borrower who pays the literal n.º 3 share (50 %) leaves
  part of the instalment uncovered while the utilisation condition is met.
* `rate_negative_iff`: the line's interest rate is negative iff Euribor 6m < 0,5 % (no floor);
  `rate_order`: base < late < false-declaration rate.
* `access_deadline_after_cutoff`, `unemployment_self_stricter`.
* `fdg_threshold_strict`: a 25 000 000 € participation stays with the management company.
* `fdg_reporting_chain`: 31 May < 30 June < 15 July, and the latest presentation to the Government
  is 14 August.
* `cc_order_total`: the merit ordering is total and antisymmetric for distinct seniorities;
  `cota_bound`: the quota never exceeds FAM + the dispatch maximum.
* `cousins_not_impeded`.
* `double_vote_sargento_chefe`, `double_vote_cabo`, `officers_single_vote` (finding 2).
* `election_then_mandate`: an ordinary election (last quarter of year e) starts the mandate in
  e + 1, as art. 5 requires.
* `cns_members`, `cns_alternates`, `cns_n5_exceeds_four_years`.

## Notes (not findings)
* DL 103/2009 art. 3 n.º 1 "sem prejuízo do disposto no n.º 3 do artigo anterior" points to the
  proof of unemployment by the lender via IEFP; it does not change the deadline.
* DL 103/2009 art. 5 n.º 1 computes interest "nos termos do artigo 4.º do Decreto-Lei n.º 51/2007";
  that article was not read, so the day-count convention is left out (only the rate is encoded).
* DL 49/2016 art. 5 n.º 5 ("mandado" for "mandato") ends the mandate of members under n.º 1 b)–d)
  with that of the represented entity, which may differ from art. 6's four years
  (`cns_n5_exceeds_four_years`); read as lex specialis. For n.º 1 b) (users' representatives
  elected by the AR) "entidades representadas" has no obvious mandate; left as a parameter.
  "vii) Ordem dos Psicólogos." ends with a full stop before viii): DB/drafting artefact.
* DL 29/2016 anexo III art. 1 n.º 1 allows an anticipated election "para assunção imediata de
  funções", a special case to art. 5's start in the following calendar year.
* DL 226/2015 art. 8 n.º 1 a) gives the president a casting vote but the batch does not state the
  council's ordinary majority; not encoded.

## Findings
1. DL 103/2009 art. 4 n.º 3 «a parcela que é da sua responsabilidade, a qual corresponde a 50 % da
   prestação vencida» vs n.º 4 «limite máximo de (euro) 500 de redução mensal»: for an instalment
   above 1 000 € the line pays only 500 €, yet the utilisation condition read literally is met by
   paying 50 %, leaving `P/2 − 500 €` per month uncovered (`share_gap`). Depends on reading n.º 3's
   "50 %" literally rather than as "the remainder after the financing".
2. DL 29/2016 anexo III art. 1 n.º 3 e)/f) and i)/j): «Os sargentos-mores e os sargentos-chefes
   votam num sargento-mor» and «Os sargentos-chefes votam num sargento-chefe e num sargento-mor»;
   «Os cabos-mores e os cabos votam num cabo-mor» and «Os cabos e os primeiros marinheiros votam
   num cabo-mor». With n.º 4 (two members of the same post elected in separate ballots, each by its
   universe) a sargento-chefe votes in both sargento-mor ballots and a cabo in both cabo-mor
   ballots, whereas every officer votes at most once per post (`double_vote_sargento_chefe`,
   `double_vote_cabo`, `officers_single_vote`). Depends on reading each alínea as a separate
   universe (n.º 4) and not as a drafting slip for "Os sargentos-mores" / "Os cabos-mores".

## Left out
* DL 17/2014 arts. 9–12 (triaged, organisational); the attributions lists of DL 226/2015 art. 9
  other than the deadlines and competence split; anexo III n.º 3 k) is encoded only as its trigger.
-/

namespace Law.Acts.Varios.P2022

open Law

/-! ## DL 176/2009 art. 17-A -/

inductive MedCategory | assistente | assistenteGraduado | assistenteGraduadoSenior
  deriving DecidableEq, Repr

/-- Source: DL 176/2009 [corpo] art. 17-A n.º 1 (vigor 2013-01-05). Management posts: assistente
graduado sénior, or assistente graduado in duly justified cases. -/
def mayDirect (c : MedCategory) (justified : Bool) : Bool :=
  c == .assistenteGraduadoSenior || (c == .assistenteGraduado && justified)

/-- Source: DL 176/2009 [corpo] art. 17-A n.º 2 (vigor 2013-01-05). Commission of three years,
renewable for equal periods: total years after `k` renewals. -/
def commissionYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Source: DL 176/2009 [corpo] art. 17-A n.º 3 (vigor 2013-01-05). Management functions prevail
over clinical activity when the two conflict. -/
inductive Activity | management | clinical deriving DecidableEq, Repr
def prevailing (_a _b : Activity) (bothRequired : Bool) : Option Activity :=
  if bothRequired then some .management else none

theorem assistente_never_directs (j : Bool) : mayDirect .assistente j = false := by
  cases j <;> rfl

/-! ## DL 103/2009 — extraordinary credit line -/

/-- Source: DL 103/2009 [corpo] art. 2 n.º 1 b) (vigor 1900-01-01). Contract cut-off date. -/
def contractCutoff : Date := ⟨2009, 3, 19⟩

/-- Source: DL 103/2009 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Unemployment: a former employee
registered at the job centre for ≥ 3 months; a former self-employed person registered on the same
terms who also proves cessation of activity ≥ 3 months ago. -/
def unemployed (selfEmployed : Bool) (monthsRegistered monthsCeased : Nat) : Bool :=
  if selfEmployed then 3 ≤ monthsRegistered && 3 ≤ monthsCeased else 3 ≤ monthsRegistered

/-- Source: DL 103/2009 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Cumulative access conditions:
home loan for acquisition/construction/works on permanent own home, signed by 2009-03-19, and at
least one borrower unemployed. n.º 4: borrowers already in default may access it. -/
def eligible (hppPurpose : Bool) (contract : Date) (someBorrowerUnemployed : Bool) : Bool :=
  hppPurpose && decide (contract ≤ contractCutoff) && someBorrowerUnemployed

/-- Source: DL 103/2009 [corpo] art. 3 n.º 1 (vigor 2010-03-10). Request to the lender by
2010-12-31. -/
def requestDeadline : Date := ⟨2010, 12, 31⟩

/-- Source: DL 103/2009 [corpo] art. 3 (vigor 2010-03-10). The request is timely, and may be
refused only if it is manifestly evident that the borrower cannot service the debt. -/
def accessGranted (eligibleB : Bool) (request : Date) (manifestlyUnable : Bool) : Bool :=
  eligibleB && decide (request ≤ requestDeadline) && !manifestlyUnable

/-- Source: DL 103/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Cap of 500 € on the monthly
reduction. -/
def monthlyCap : Cents := 50000

/-- Source: DL 103/2009 [corpo] art. 1 n.º 3 (vigor 1900-01-01). Maximum period of 24 months. -/
def maxMonths : Nat := 24

/-- Source: DL 103/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Monthly financing: 50 % of the
contractual instalment `P`, capped at 500 € (n.º 4). Also art. 1 n.º 3 (50 % reduction). -/
def financing (P : Cents) : Cents := min (P / 2) monthlyCap

/-- Source: DL 103/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Month `k` (0-based, counted from
the first overdue instalment covered) can still be financed iff `k < 24`; n.º 3: only if the
borrower actually paid their share, literally "50 % da prestação vencida". -/
def financedThisMonth (k : Nat) (P borrowerPaid : Cents) : Cents :=
  if k < maxMonths ∧ P / 2 ≤ borrowerPaid then financing P else 0

theorem fin_le_half (P : Cents) : financing P ≤ P / 2 := by
  unfold financing monthlyCap Cents at *; omega

theorem fin_cap_binds (P : Cents) : financing P < P / 2 ↔ 100002 ≤ P := by
  unfold financing monthlyCap Cents at *; omega

/-- Finding 1: for an instalment above 1 000 €, paying the literal n.º 3 share keeps the line in
use but leaves part of the instalment unpaid. -/
theorem share_gap (P : Cents) (k : Nat) (hk : k < 24) (hP : 100002 ≤ P) :
    financedThisMonth k P (P / 2) = monthlyCap ∧ P / 2 + financedThisMonth k P (P / 2) < P := by
  unfold financedThisMonth maxMonths financing monthlyCap
  have h2 : P / 2 ≤ P / 2 := Int.le_refl _
  rw [if_pos ⟨hk, h2⟩]
  unfold Cents at *; omega

/-- Source: DL 103/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Interest rate: Euribor 6 months
minus 0,5 % (milli-percent). -/
def lineRate (euribor6m : Rate) : Rate := euribor6m - 500

/-- Source: DL 103/2009 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Late-payment interest: the n.º 1
rate plus 1 %. -/
def lateRate (euribor6m : Rate) : Rate := lineRate euribor6m + 1000

/-- Source: DL 103/2009 [corpo] art. 11 (vigor 1900-01-01). Proven false declarations: full
restitution of the benefit at the art. 5 n.º 1 rate plus 2 %. -/
def falseDeclRate (euribor6m : Rate) : Rate := lineRate euribor6m + 2000

theorem rate_negative_iff (e : Rate) : lineRate e < 0 ↔ e < 500 := by
  unfold lineRate Rate at *; omega

theorem rate_order (e : Rate) : lineRate e < lateRate e ∧ lateRate e < falseDeclRate e := by
  unfold lateRate falseDeclRate lineRate Rate at *; omega

/-- Source: DL 103/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Repayment window in months from
loan start: must start by the month after the last utilisation month and end by the loan term;
n.º 3: at the borrower's request up to 24 months after that term. -/
def repaymentOk (lastUse start finish loanEnd : Nat) (extensionRequested : Bool) : Bool :=
  start ≤ lastUse + 1 && finish ≤ loanEnd + (if extensionRequested then 24 else 0)

theorem access_deadline_after_cutoff : contractCutoff < requestDeadline := by decide

theorem unemployment_self_stricter (r c : Nat) :
    unemployed true r c = true → unemployed false r c = true := by
  unfold unemployed; simp; omega

/-! ## DL 17/2014 art. 26 -/

/-- Source: DL 17/2014 [decreto] art. 26 (vigor 1900-01-01). Organic diplomas of the MAOTE services
due within 60 days of the entry into force (`eif`, a parameter); until they are in force (n.º 2) the
services keep their existing rules, reporting to the environment minister. -/
def organicDeadline (eif : Date) : Date := eif.addDays 60

def oldRulesApply (organicInForce : Bool) : Bool := !organicInForce

/-! ## DL 226/2015 — FD&G -/

/-- Source: DL 226/2015 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Council size: one per financing
programme, one per other participant, plus the two heads of the management company (n.º 2 adds
optional Government representatives). n.º 3: three-year mandate, renewable. -/
def councilSize (programmes others optional : Nat) : Nat := programmes + others + 2 + optional
def councilMandateYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Source: DL 226/2015 [corpo] art. 8 n.º 7 g), h) (vigor 1900-01-01). Council decides
participations above 25 000 000 € and operations benefiting the management company. -/
def fdgThreshold : Cents := 2500000000

inductive FdgBody | council | managementCompany deriving DecidableEq, Repr

/-- Source: DL 226/2015 [corpo] art. 9 n.º 2 f) (vigor 2018-06-21). The management company approves
the operations not reserved to the council (art. 8 n.º 7). -/
def approver (amount : Cents) (sgBeneficiary : Bool) : FdgBody :=
  if fdgThreshold < amount ∨ sgBeneficiary = true then .council else .managementCompany

theorem fdg_threshold_strict : approver fdgThreshold false = .managementCompany := by decide

/-- Source: DL 226/2015 [corpo] art. 9 n.º 2 r) (vigor 2018-06-21). Accounts to the IGF by 31 May. -/
def toIGF (y : Nat) : Date := ⟨y, 5, 31⟩
/-- Source: DL 226/2015 [corpo] art. 9 n.º 2 s) (vigor 2018-06-21). To the council, with the IGF
opinion, by 30 June. -/
def toCouncil (y : Nat) : Date := ⟨y, 6, 30⟩
/-- Source: DL 226/2015 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Ordinary meetings: by 15 July
(final accounts) and by 31 December (plans and budgets). -/
def accountsMeeting (y : Nat) : Date := ⟨y, 7, 15⟩
def plansMeeting (y : Nat) : Date := ⟨y, 12, 31⟩
/-- Source: DL 226/2015 [corpo] art. 9 n.º 2 t) (vigor 2018-06-21). Approved accounts to the
Government within 30 days of approval. -/
def toGovernment (approval : Date) : Date := approval.addDays 30

theorem fdg_reporting_chain :
    toIGF 2025 < toCouncil 2025 ∧ toCouncil 2025 < accountsMeeting 2025 ∧
      toGovernment (accountsMeeting 2025) = ⟨2025, 8, 14⟩ := by decide +kernel

/-- Source: DL 226/2015 [corpo] art. 21 (vigor 1900-01-01). Council meeting on the management
regulation within 5 days of entry into force; plans, financial plan, budget and strategic lines are
not required for the first exercise (calendar year of entry into force). -/
def regulationMeetingDeadline (eif : Date) : Date := eif.addDays 5
def plansRequired (exerciseYear : Nat) (eif : Date) : Bool := exerciseYear != eif.y

/-! ## DL 235/2015 art. 6 -/

/-- Source: DL 235/2015 [corpo] art. 6 (vigor 1900-01-01). New INCM statutes submitted to the
general meeting within 90 days of entry into force. -/
def incmStatutesDeadline (eif : Date) : Date := eif.addDays 90

/-! ## DL 29/2016 — Navy class councils -/

/-- Source: DL 29/2016 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Elected members are at least 50 %
of the council. -/
def compositionOk (exOfficio elected : Nat) : Bool := exOfficio + elected ≤ 2 * elected

/-- Source: DL 29/2016 [decreto] art. 5 (vigor 1900-01-01). Two-year mandate starting the calendar
year after the election: (first year, last year). -/
def mandateYears (electionYear : Nat) : Nat × Nat := (electionYear + 1, electionYear + 2)

/-- Source: DL 29/2016 [anexo3] art. 1 n.º 1 (vigor 1900-01-01). Ordinary election in the last
quarter of the year before entry into office (anticipated elections are a separate case). -/
def ordinaryElectionOk (election : Date) (officeYear : Nat) : Bool :=
  election.y + 1 == officeYear && 10 ≤ election.m && election.m ≤ 12

theorem election_then_mandate (e : Date) (h : ordinaryElectionOk e (mandateYears e.y).1 = true) :
    10 ≤ e.m := by
  unfold ordinaryElectionOk mandateYears at h; simp at h; omega

inductive Post
  | cmg | cf | ct | pTen | sTen | gMar | subTen
  | sMor | sChefe | sAj | pSarg | sSarg | subSarg
  | caboMor | cabo | pMar
  deriving DecidableEq, Repr

/-- Source: DL 29/2016 [decreto] art. 8 n.º 3 a) (vigor 1900-01-01). While no cabo-mor exists, the
promotion committee's elected members are five cabos drawn from every class except that of the
cabos to be promoted; n.º 1: in classes still being filled the most senior member takes the
ex officio seat. -/
def drawEligible (noCaboMor : Bool) (p : Post) (cls promotedCls : Nat) : Bool :=
  noCaboMor && p == .cabo && cls != promotedCls
def drawSize : Nat := 5

/-- A ballot of anexo III art. 1 n.º 3: the post to elect and who votes in that urn (n.º 4). -/
structure Ballot where
  cand : Post
  voters : List Post

/-- Source: DL 29/2016 [anexo3] art. 1 n.º 3 a)–j) (vigor 1900-01-01). The electoral universes,
one ballot per (alínea, post), voting separately (n.º 4). -/
def ballots : List Ballot :=
  [ ⟨.cmg, [.cmg]⟩,                       -- a)
    ⟨.cf, [.cf]⟩, ⟨.cmg, [.cf]⟩,           -- b)
    ⟨.ct, [.ct]⟩, ⟨.cf, [.ct]⟩,            -- c)
    ⟨.ct, [.subTen, .gMar, .sTen, .pTen]⟩, -- d)
    ⟨.sMor, [.sMor, .sChefe]⟩,             -- e)
    ⟨.sChefe, [.sChefe]⟩, ⟨.sMor, [.sChefe]⟩, -- f)
    ⟨.sAj, [.sAj]⟩, ⟨.sChefe, [.sAj]⟩,     -- g)
    ⟨.sAj, [.subSarg, .sSarg, .pSarg]⟩,    -- h)
    ⟨.caboMor, [.caboMor, .cabo]⟩,         -- i)
    ⟨.caboMor, [.cabo, .pMar]⟩ ]           -- j)

/-- Source: DL 29/2016 [anexo3] art. 1 n.º 3 k) (vigor 1900-01-01). If eligibles or electors of the
class number fewer than 6, the next lower post also votes. -/
def lowerPostVotes (eligibles electors : Nat) : Bool := eligibles < 6 || electors < 6

/-- Number of ballots for candidate post `c` in which post `v` votes. -/
def votesFor (v c : Post) : Nat :=
  (ballots.filter (fun b => b.cand == c && b.voters.contains v)).length

theorem double_vote_sargento_chefe : votesFor .sChefe .sMor = 2 ∧ votesFor .sMor .sMor = 1 := by
  decide
theorem double_vote_cabo : votesFor .cabo .caboMor = 2 := by decide
theorem officers_single_vote :
    ∀ v ∈ [Post.cmg, .cf, .ct, .pTen, .sTen, .gMar, .subTen],
      ∀ c ∈ [Post.cmg, .cf, .ct], votesFor v c ≤ 1 := by decide

/-- Source: DL 29/2016 [anexo2] art. 2 n.º 5 a), b) (vigor 2019-09-07). Merit quota in hundredths:
mean of the complementary scores (each ≤ the dispatch maximum `maxAC`), rounded half-up to the
hundredth, plus the FAM classification. -/
def meanRounded (scores : List Nat) : Nat :=
  (2 * scores.sum + scores.length) / (2 * scores.length)
def cota (fam : Nat) (scores : List Nat) : Nat := fam + meanRounded scores
def scoresValid (maxAC : Nat) (scores : List Nat) : Bool := scores.all (· ≤ maxAC)

theorem sum_le_of_all (M : Nat) : ∀ l : List Nat, scoresValid M l = true → l.sum ≤ l.length * M
  | [], _ => by simp
  | x :: xs, h => by
    simp [scoresValid] at h
    have ih := sum_le_of_all M xs (by simp [scoresValid]; exact h.2)
    simp [List.sum_cons, List.length_cons, Nat.succ_mul]; omega

theorem cota_bound (M fam : Nat) (l : List Nat) (hv : scoresValid M l = true) :
    cota fam l ≤ fam + M := by
  unfold cota meanRounded
  have hs := sum_le_of_all M l hv
  have : (2 * l.sum + l.length) / (2 * l.length) ≤ M := by
    cases hn : l.length with
    | zero => simp
    | succ n =>
      rw [hn] at hs
      apply Nat.le_of_lt_succ
      rw [Nat.div_lt_iff_lt_mul (by omega)]
      have h1 : (M + 1) * (2 * (n + 1)) = 2 * ((n + 1) * M) + 2 * (n + 1) := by
        rw [Nat.mul_comm (M+1), Nat.mul_add, Nat.mul_one, Nat.mul_assoc]
      rw [h1]; omega
  omega

/-- Source: DL 29/2016 [anexo2] art. 2 n.º 5 c), d) (vigor 2019-09-07). Descending quota; equal
quotas ordered by seniority (`seniority` smaller = more senior). -/
def ranksBefore (cotaA senA cotaB senB : Nat) : Bool :=
  cotaB < cotaA || (cotaA == cotaB && senA < senB)

theorem cc_order_total (ca sa cb sb : Nat) (h : sa ≠ sb) :
    (ranksBefore ca sa cb sb || ranksBefore cb sb ca sa) = true ∧
      ¬ (ranksBefore ca sa cb sb = true ∧ ranksBefore cb sb ca sa = true) := by
  unfold ranksBefore; simp; omega

/-- Source: DL 29/2016 [anexo2] art. 2 n.º 6 (vigor 2019-09-07). Opinions on general promotion
conditions by simple majority; n.º 7: voting starts with the most junior member. -/
def simpleMajority (yes no : Nat) : Bool := no < yes
def votingOrder (seniorities : List Nat) : List Nat := (seniorities.mergeSort (· ≤ ·)).reverse

inductive Relation
  | spouse | deFacto
  | kinDirect (degree : Nat) | kinCollateral (degree : Nat)
  | affDirect (degree : Nat) | affCollateral (degree : Nat)
  | none

/-- Source: DL 29/2016 [anexo2] art. 3 (vigor 1900-01-01). A member may not assess a spouse, de
facto partner, or relative/affine in the direct line or up to the 3rd collateral degree (they vote
in the n.º 5 ranking only after that person's position is set). -/
def impeded : Relation → Bool
  | .spouse | .deFacto => true
  | .kinDirect _ | .affDirect _ => true
  | .kinCollateral d | .affCollateral d => d ≤ 3
  | .none => false

theorem cousins_not_impeded : impeded (.kinCollateral 4) = false := rfl

/-! ## DL 49/2016 — Conselho Nacional de Saúde -/

/-- Source: DL 49/2016 [corpo] art. 5 n.º 1 (vigor 2024-08-01). Seats per alínea a)–k). -/
def cnsSeats : List (Char × Nat) :=
  [('a', 2), ('b', 6), ('c', 9), ('d', 2), ('e', 2), ('f', 2), ('g', 1), ('h', 1), ('i', 5),
   ('j', 1), ('k', 1)]

/-- Source: DL 49/2016 [corpo] art. 5 n.º 2 (vigor 2024-08-01). An alternate for every member under
b)–k). -/
def cnsAlternates : Nat := ((cnsSeats.filter (·.1 != 'a')).map (·.2)).sum

theorem cns_members : (cnsSeats.map (·.2)).sum = 32 := by decide
theorem cns_alternates : cnsAlternates = 30 := by decide

/-- Source: DL 49/2016 [corpo] art. 5 n.º 1 b) (vigor 2024-08-01). Users' representatives elected
by an absolute majority of the deputies in office. -/
def arElected (votes deputiesInOffice : Nat) : Bool := deputiesInOffice < 2 * votes

/-- Source: DL 49/2016 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Four-year, non-renewable mandate;
art. 5 n.º 5: for members under n.º 1 b), c), d) it ends with the represented entity's mandate. -/
def cnsMandateEnd (alinea : Char) (startYear entityEnd : Nat) : Nat :=
  if alinea = 'b' ∨ alinea = 'c' ∨ alinea = 'd' then entityEnd else startYear + 4
def cnsMayRenew : Bool := false

theorem cns_n5_exceeds_four_years :
    cnsMandateEnd 'c' 2024 2030 > 2024 + 4 ∧ cnsMandateEnd 'e' 2024 2030 = 2028 := by decide

end Law.Acts.Varios.P2022
